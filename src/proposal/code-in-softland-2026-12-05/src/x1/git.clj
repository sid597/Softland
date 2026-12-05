(ns x1.git
  "Everything that the program reads of the subject comes from git at a
  commit, never from the working tree."
  (:require [clojure.java.io :as io]
            [clojure.string :as str])
  (:import [java.io BufferedInputStream BufferedOutputStream ByteArrayOutputStream]
           [java.nio ByteBuffer]
           [java.nio.charset CharacterCodingException CodingErrorAction StandardCharsets]
           [java.security MessageDigest]))

(def subject "26937a0e45e2f46101955666d952ac00f79e4eb6")

(def repo (or (System/getenv "X1_REPO") "/home/user/Softland"))

(defn sh
  "Runs git with args in the repository; gives stdout as a String."
  [& args]
  (let [pb (ProcessBuilder. ^java.util.List (into ["git" "-C" repo] args))
        p (.start pb)
        out (future (slurp (.getInputStream p) :encoding "UTF-8"))
        err (future (slurp (.getErrorStream p)))
        code (.waitFor p)]
    (when-not (zero? code) (throw (ex-info "git failed" {:args args :err @err})))
    @out))

(defn ls-tree
  "Every blob of the commit, as {:path :blob :mode}; gitlinks are left out
  and given apart under :gitlinks in the meta."
  ([commit] (ls-tree commit []))
  ([commit paths]
   (let [entries (for [rec (str/split (apply sh "ls-tree" "-r" "-z" "--full-tree" commit "--" paths) #"\u0000")
                       :when (seq rec)
                       :let [[meta path] (str/split rec #"\t" 2)
                             [mode type sha] (str/split meta #" ")]]
                   {:path path :blob sha :mode mode :type type})]
     (with-meta (vec (sort-by :path (filter #(= "blob" (:type %)) entries)))
       {:gitlinks (vec (remove #(= "blob" (:type %)) entries))}))))

(defn blob-reader
  "A `git cat-file --batch` process. Gives a function of a sha to its bytes;
  (f :close) ends it."
  []
  (let [p (.start (ProcessBuilder. ^java.util.List ["git" "-C" repo "cat-file" "--batch"]))
        in (BufferedInputStream. (.getInputStream p) 65536)
        out (BufferedOutputStream. (.getOutputStream p))
        read-line (fn []
                    (let [b (ByteArrayOutputStream.)]
                      (loop []
                        (let [c (.read in)]
                          (if (or (= c -1) (= c 10)) (String. (.toByteArray b) "UTF-8")
                              (do (.write b c) (recur)))))))]
    (fn [sha]
      (if (= sha :close)
        (do (.close out) (.destroy p))
        (locking p
          (.write out (.getBytes (str sha "\n") "UTF-8"))
          (.flush out)
          (let [header (read-line)
                [_ _ size] (str/split header #" ")
                n (Long/parseLong size)
                buf (byte-array n)]
            (loop [off 0]
              (when (< off n)
                (let [r (.read in buf off (- n off))]
                  (recur (+ off r)))))
            (.read in) ; the newline after the bytes
            buf))))))

(defn utf8-text
  "The text of the bytes when they are UTF-8 with no NUL byte; else nil."
  [^bytes bs]
  (when-not (some zero? bs)
    (try (str (.decode (-> StandardCharsets/UTF_8 (.newDecoder)
                           (.onMalformedInput CodingErrorAction/REPORT)
                           (.onUnmappableCharacter CodingErrorAction/REPORT))
                       (ByteBuffer/wrap bs)))
         (catch CharacterCodingException _ nil))))

(defn blob-id
  "Git's id of bytes: SHA-1 of `blob <n>\\0` and the bytes."
  [^bytes bs]
  (let [md (MessageDigest/getInstance "SHA-1")]
    (.update md (.getBytes (str "blob " (alength bs) "\u0000") "UTF-8"))
    (.update md bs)
    (apply str (map #(format "%02x" (bit-and % 0xff)) (.digest md)))))

(def scopes
  {:kept ["src-store" "src-auth" "src-wire" "src-runtime" "src-command"
          "test-store" "test-auth" "test-wire" "test-runtime" "deps.edn"]
   :kept-source ["src-store" "src-auth" "src-wire" "src-runtime" "src-command"]})

(defn files
  "The files of a scope at a commit, each {:path :blob :mode :bytes :text}.
  `scope` is :all, :text, :kept, :kept-source, or a vector of paths. `:text`
  keeps only the files that are UTF-8 with no NUL."
  [commit scope]
  (let [paths (cond (vector? scope) scope (contains? scopes scope) (scopes scope) :else [])
        entries (ls-tree commit paths)
        rd (blob-reader)]
    (try
      (let [fs (mapv (fn [{:keys [blob] :as e}]
                       (let [bs (rd blob)]
                         (assoc e :bytes (alength ^bytes bs) :text (utf8-text bs))))
                     entries)]
        (if (= :text scope) (filterv :text fs) fs))
      (finally (rd :close)))))

(defn first-parent-commits
  "The commits of the first-parent line from `from` (included) to `to`
  that touch `paths`, oldest first."
  [from to paths]
  (let [out (apply sh "rev-list" "--first-parent" "--reverse" (str from "^.." to) "--" paths)]
    (vec (remove str/blank? (str/split-lines out)))))

(defn subject-of [sha] (str/trim (sh "log" "-1" "--format=%s" sha)))

(defn first-parent [sha]
  (let [ps (str/split (str/trim (sh "log" "-1" "--format=%P" sha)) #" ")]
    (first (remove str/blank? ps))))

(defn changes
  "What the commit changed against its first parent in `paths`, with
  rename detection: [{:status \"M\"|\"A\"|\"D\"|\"R100\"... :path :from}]."
  [parent sha paths]
  (let [out (apply sh "diff-tree" "-r" "-M" "--name-status" "-z" "--no-commit-id" parent sha "--" paths)
        toks (vec (str/split out #"\u0000"))]
    (loop [i 0 acc []]
      (if (>= i (count toks))
        acc
        (let [st (toks i)]
          (cond
            (str/blank? st) (recur (inc i) acc)
            (#{\R \C} (first st)) (recur (+ i 3) (conj acc {:status st :from (toks (inc i)) :path (toks (+ i 2))}))
            :else (recur (+ i 2) (conj acc {:status st :path (toks (inc i))}))))))))

(defn numstat
  "Git's own count of lines added and removed, and of files, for the commit
  in `paths`."
  [parent sha paths]
  (let [out (apply sh "diff-tree" "-r" "-M" "--numstat" "--no-commit-id" parent sha "--" paths)
        rows (for [l (str/split-lines out) :when (seq l) :let [[a d] (str/split l #"\t")]]
               [(parse-long a) (parse-long d)])]
    {:files (count rows) :added (reduce + 0 (keep first rows)) :removed (reduce + 0 (keep second rows))}))

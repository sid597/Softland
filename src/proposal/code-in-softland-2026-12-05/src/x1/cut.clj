(ns x1.cut
  "Cuts A and B, the two ways of ids, the order numbers, and the facts of a
  file. The Clojure cutter is builder 2's (`x1.cut.clojure/parts`); the
  cutters of markdown and of any other text are here.

  A part, as a cutter gives it: {:kind :name :text} (and :level for a
  markdown section, :row where the cutter says it). The texts of a file's
  parts, joined in order, are the file."
  (:require [clojure.string :as str]
            [x1.line :as line])
  (:import [java.util Random UUID]))

;; ------------------------------------------------------------------ lines

(defn lines
  "The lines of a text, each with its end of line."
  [^String s]
  (let [n (.length s)]
    (loop [i 0 start 0 out (transient [])]
      (cond
        (= i n) (persistent! (cond-> out (< start n) (conj! (subs s start n))))
        (= \newline (.charAt s i)) (recur (inc i) (inc i) (conj! out (subs s start (inc i))))
        :else (recur (inc i) start out)))))

(defn- with-rows
  "Adds :row, the 1-based line where each part begins."
  [parts]
  (loop [ps parts row 1 out []]
    (if-let [[p & more] (seq ps)]
      (recur more (+ row (count (filter #(= \newline %) (:text p))))
             (conj out (if (:row p) p (assoc p :row row))))
      out)))

;; ------------------------------------------------------------------ cutters

(def lines-of-a-run
  "How many lines a part of \"any other text\" holds: a session's choice."
  64)

(defn other-text-parts
  [text]
  (with-rows (mapv (fn [ls] {:kind :lines :name nil :text (apply str ls)})
                   (partition-all lines-of-a-run (lines text)))))

(defn markdown-parts
  "What is before the first heading, then one part for each heading with the
  text under it up to the next heading of any level. A heading is a line of
  one to six `#` and a space, outside a fenced block."
  [text]
  (let [ls (lines text)
        fence-re #"^ {0,3}(`{3,}|~{3,})"
        heading-re #"^(#{1,6}) (.*?)\s*$"]
    (loop [ls ls fence nil cur {:kind :preamble :name nil :lines []} out []]
      (if-let [[l & more] (seq ls)]
        (let [fm (re-find fence-re l)
              fence' (cond
                       (and (nil? fence) fm) (second fm)
                       (and fence fm (= (first fence) (first (second fm))) (>= (count (second fm)) (count fence))
                            (str/blank? (subs (str/trim l) (count (second fm))))) nil
                       :else fence)
              hm (when (and (nil? fence) (nil? fm)) (re-find heading-re (str/replace l #"\r?\n$" "")))]
          (if hm
            (recur more fence' {:kind :section :name (nth hm 2) :level (count (second hm)) :lines [l]}
                   (cond-> out (seq (:lines cur)) (conj cur)))
            (recur more fence' (update cur :lines conj l) out)))
        (with-rows
          (mapv (fn [{:keys [lines] :as p}] (-> p (dissoc :lines) (assoc :text (apply str lines))))
                (cond-> out (seq (:lines cur)) (conj cur))))))))

(def clojure-exts #{"clj" "cljc" "cljs" "edn"})

(defn ext [path] (let [i (str/last-index-of path ".")] (when i (str/lower-case (subs path (inc i))))))

(defn kind-of-file [path]
  (let [e (ext path)]
    (cond (clojure-exts e) :clojure
          (#{"md" "markdown"} e) :markdown
          :else :other)))

(defn clojure-cutter
  "Builder 2's cutter, when it has landed."
  []
  (try (requiring-resolve 'x1.cut.clojure/parts) (catch Throwable _ nil)))

;; ------------------------------------------------------------------ the limit

(defn- text-bytes
  "The bytes of a string as a value, less its two quotes."
  [s]
  (- (line/value-bytes s) 2))

(def chunk-bound
  "A chunk's text, as a value, is held under this many bytes."
  (- line/max-value-bytes 64))

(defn- split-long-line
  "A line whose text alone is over the bound, cut into pieces by characters,
  never inside a surrogate pair."
  [^String l]
  (loop [start 0 out []]
    (if (>= start (.length l))
      out
      (let [end (loop [end start bytes 0]
                  (if (>= end (.length l))
                    end
                    (let [step (if (and (Character/isHighSurrogate (.charAt l end)) (< (inc end) (.length l))) 2 1)
                          b (text-bytes (subs l end (+ end step)))]
                      (if (> (+ bytes b) chunk-bound) end (recur (+ end step) (+ bytes b))))))]
        (recur end (conj out (subs l start end)))))))

(defn chunked
  "A part whose text would be over the store's limit on one value becomes
  parts of kind :chunk, cut at lines; each keeps the name of nothing."
  [part]
  (if (<= (line/value-bytes (:text part)) line/max-value-bytes)
    [part]
    (let [ls (mapcat (fn [l] (if (> (text-bytes l) chunk-bound) (split-long-line l) [l])) (lines (:text part)))
          pieces (loop [ls ls cur [] cur-bytes 0 out []]
                   (if-let [[l & more] (seq ls)]
                     (let [b (text-bytes l)]
                       (if (and (seq cur) (> (+ cur-bytes b) chunk-bound))
                         (recur more [l] b (conj out cur))
                         (recur more (conj cur l) (+ cur-bytes b) out)))
                     (cond-> out (seq cur) (conj cur))))]
      (mapv (fn [ls] {:kind :chunk :name nil :text (apply str ls) :chunk-of (select-keys part [:kind :name])}) pieces))))

(defn parts
  "Cut B of one file's text. Gives {:parts [...] :cutter kw :fell-back? bool
  :over-limit [parts that were chunked]}."
  [path text]
  (let [k (kind-of-file path)
        clj (when (= k :clojure) (clojure-cutter))
        from-clj (when clj (try (clj text) (catch Throwable _ nil)))
        clj-ok? (and from-clj (= text (apply str (map :text from-clj))))
        [cutter raw] (cond
                       clj-ok? [:clojure from-clj]
                       (= k :markdown) [:markdown (markdown-parts text)]
                       :else [:other (other-text-parts text)])
        over (filterv #(> (line/value-bytes (:text %)) line/max-value-bytes) raw)
        ps (vec (mapcat chunked raw))]
    (assert (= text (apply str (map :text ps))) (str "parts do not tile " path))
    {:parts ps :cutter cutter
     :fell-back? (and (= k :clojure) (not clj-ok?))
     :clojure-cutter? (some? clj)
     :over-limit over}))

;; ------------------------------------------------------------------ ids

(defn name-uuid [^String s] (UUID/nameUUIDFromBytes (.getBytes s "UTF-8")))

(defn kind-text [k] (subs (str k) 1))

(defn file-id-n [path] (name-uuid (str "x1|file|" path)))

(defn part-ids-n
  "Arm N: each id made from the name, as the brief says."
  [path parts]
  (let [named (fn [p] (or (:name p) (line/sha256-hex (:text p))))
        ;; ids of the parts that are no gap, counting kind and name in the file
        non-gap (loop [ps (map-indexed vector parts) seen {} out {}]
                  (if-let [[[i p] & more] (seq ps)]
                    (if (= :gap (:kind p))
                      (recur more seen out)
                      (let [kn [(:kind p) (named p)] n (get seen kn 0)]
                        (recur more (assoc seen kn (inc n))
                               (assoc out i (name-uuid (str "x1|part|" path "|" (kind-text (:kind p)) "|" (named p) "|" n))))))
                    out))
        n (count parts)]
    (mapv (fn [i]
            (or (non-gap i)
                (let [nxt (some non-gap (range (inc i) n))]
                  (name-uuid (if nxt (str "x1|gap|" path "|before|" nxt) (str "x1|gap|" path "|end"))))))
          (range n))))

(defn arm-k-ids
  "Arm K: ids of their own, drawn from one Random in one fixed order: files
  by path, then the parts of each in order. `files` is [[path n-parts] ...].
  Gives {path {:file id :parts [ids]}}."
  [files]
  (let [r (Random. 20261205)
        draw (fn [] (UUID. (.nextLong r) (.nextLong r)))]
    (into {} (for [[path n] (sort-by first files)]
               (let [f (draw)] [path {:file f :parts (vec (repeatedly (or n 0) draw))}])))))

(defn draw-k
  "A Random for arm K drawn on as things are first seen (pass C)."
  []
  (let [r (Random. 20261205)] (fn [] (UUID. (.nextLong r) (.nextLong r)))))

;; ------------------------------------------------------------------ order

(defn order-of [i] (* (inc i) 1024))

;; ------------------------------------------------------------------ facts

(defn file-facts-a
  "Cut A: one thing for the file."
  [fid {:keys [path blob bytes text]}]
  (cond-> [{:e fid :k :file/path :v path}
           {:e fid :k :file/blob :v blob}
           {:e fid :k :file/bytes :v bytes}]
    text (conj {:e fid :k :file/text :v text})))

(defn part-facts
  [fid pid order p]
  (cond-> [{:e pid :k :part/of :v fid}
           {:e pid :k :part/order :v order}
           {:e pid :k :part/kind :v (:kind p)}]
    (:name p) (conj {:e pid :k :part/name :v (:name p)})
    (:level p) (conj {:e pid :k :part/level :v (:level p)})
    true (conj {:e pid :k :part/text :v (:text p)})))

(defn file-facts-b
  "Cut B: one thing for the file and one for each part. Gives groups of
  facts: the file's own, then each part's."
  [fid pids {:keys [path blob bytes]} parts]
  (into [[{:e fid :k :file/path :v path}
          {:e fid :k :file/blob :v blob}
          {:e fid :k :file/bytes :v bytes}
          {:e fid :k :file/parts :v (count parts)}]]
        (map-indexed (fn [i p] (part-facts fid (pids i) (order-of i) p)) parts)))

(def marks
  {:a [:file/path]
   :b [:file/path :part/of :part/name]
   :c [:ref/from :ref/to]
   :pass-c [:file/path :part/of :part/name :commit/sha]})

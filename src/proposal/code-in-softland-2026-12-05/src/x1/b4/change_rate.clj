(ns x1.b4.change-rate
  "Builder 4: where the changes go. Every commit of the first-parent line to
  the subject that changes a Clojure file of \"kept source\" is held against
  its first parent; each file's text before and after is cut into parts
  (`x1.cut.clojure/parts`), the parts that are no gap are paired by kind,
  name and their count among parts of that kind and name in the file, and
  each paired part whose text differs, each part with no pair, is a row.

  No store is reached; git is read, never the working tree. What a changed
  part's change is (docstring only, comments and blank space only, code) is
  decided on rewrite-clj's nodes; no form is read into values."
  (:require [clojure.pprint :as pp]
            [clojure.string :as str]
            [rewrite-clj.node :as n]
            [rewrite-clj.parser :as p]
            [x1.b2.sort :as sort]
            [x1.cut.clojure :as cut]
            [x1.git :as git]))

(def out-dir "src/proposal/code-in-softland-2026-12-05/runs/change-rate")

(def scratch "/tmp/claude-0/s/224808294213/scratchpad/b4")

(def scope ["src-store" "src-auth" "src-wire" "src-runtime" "src-command"])

(def clojure-file #"\.(clj|cljc|cljs)$")

(def empty-tree "4b825dc642cb6eb9a060e54bf8d69288fbee4904")

(defn utf8-len [^String s] (alength (.getBytes s "UTF-8")))

;; ---------------------------------------------------------------- git

(defn commit-info [sha]
  (let [[full parents date subject] (str/split (str/trim-newline (git/sh "log" "-1" "--format=%H%x00%P%x00%aI%x00%s" sha)) #"\u0000" 4)]
    {:sha full
     :parent (first (remove str/blank? (str/split (or parents "") #" ")))
     :date date
     :subject subject}))

(defn parent-present? [sha]
  (try (git/sh "cat-file" "-e" (str sha "^{commit}")) true
       (catch Throwable _ false)))

(defn text-at [commit path]
  (git/sh "show" (str commit ":" path)))

;; ---------------------------------------------------------------- nodes

(def ^:private blank-tags #{:whitespace :newline :comma})
(def ^:private gap-tags #{:whitespace :newline :comma :comment :uneval})

(defn- kids [node] (remove #(gap-tags (n/tag %)) (n/children node)))

(defn- string-node? [node]
  (and node
   (or (= :multi-line (n/tag node))
      (and (= :token (n/tag node))
           (string? (try (n/sexpr node) (catch Throwable _ nil)))))))

(defn- form-node [text]
  (first (kids (p/parse-string-all text))))

(defn docstring-node
  "The docstring node of a list form, by the rule of `x1.b2.sort`: for `def`
  and `defonce`, a text before the value when two things follow the name;
  for any other named form, a text right after the name with more after it."
  [form kind]
  (when (= :list (n/tag form))
    (let [[_ _ & more] (kids form)]
      (if (#{:def :defonce} kind)
        (when (and (>= (count more) 2) (string-node? (first more))) (first more))
        (when (and (string-node? (first more)) (next more)) (first more))))))

(defn- name-node [form]
  (when (= :list (n/tag form)) (second (kids form))))

(defn without-doc
  "The text of the form with its docstring, and the blank space right after
  it, taken out; else the text."
  [form doc]
  (if-not doc
    (n/string form)
    (let [cs (n/children form)
          i (first (keep-indexed #(when (identical? %2 doc) %1) cs))
          after (drop (inc i) cs)
          after (drop-while #(blank-tags (n/tag %)) after)]
      (str "(" (apply str (map n/string (take i cs))) (apply str (map n/string after)) ")"))))

(defn skeleton
  "The form as nested tags and leaf texts, with comments, discarded forms,
  blank space and the nodes in `drop` taken out."
  [node drop]
  (cond
    (some #(identical? % node) drop) nil
    (gap-tags (n/tag node)) nil
    (n/inner? node) (str "<" (name (n/tag node)) " "
                         (str/join " " (keep #(skeleton % drop) (n/children node))) ">")
    :else (n/string node)))

(defn shapes
  "For one form part: the texts by which the three tests are made."
  [{:keys [kind text]}]
  (let [form (form-node text)
        doc (docstring-node form kind)
        nm (name-node form)
        drop-doc (if doc [doc] [])]
    {:no-doc (without-doc form doc)
     :no-prose (skeleton form drop-doc)
     :no-name (skeleton form (cond-> drop-doc nm (conj nm)))
     :doc-bytes (if doc (utf8-len (n/string doc)) 0)}))

(defn which-change [before after]
  (let [a (shapes before) b (shapes after)]
    (cond
      (= (:no-doc a) (:no-doc b)) :docstring-only
      (= (:no-prose a) (:no-prose b)) :comments-only
      :else :code)))

(defn class-of [part]
  (try (:class (sort/classify part))
       (catch Throwable _ :classify-threw)))

;; ---------------------------------------------------------------- pairing

(defn keyed
  "The parts that are no gap, keyed by [kind name nth]."
  [parts]
  (second
   (reduce (fn [[seen acc] part]
             (let [k [(:kind part) (:name part)]
                   i (get seen k 0)]
               [(assoc seen k (inc i)) (assoc acc (conj k i) part)]))
           [{} {}]
           (remove #(= :gap (:kind %)) parts))))

(defn gap-comments [parts]
  (reduce + 0 (for [pt parts :when (= :gap (:kind pt))] (:comment-bytes (sort/gap-measure (:text pt))))))

(defn row [commit path what with-file before after]
  (let [pt (or after before)]
    {:commit (subs (:sha commit) 0 8)
     :date (:date commit)
     :path path
     :tree (first (str/split path #"/"))
     :kind (:kind pt)
     :name (:name pt)
     :what what
     :with-file with-file
     :class-before (some-> before class-of)
     :class-after (some-> after class-of)
     :which (when (and before after) (which-change before after))
     :bytes-before (some-> before :text utf8-len)
     :bytes-after (some-> after :text utf8-len)
     :doc-before (some-> before shapes :doc-bytes)
     :doc-after (some-> after shapes :doc-bytes)}))

(defn file-rows
  "Rows and the gap measure for one changed file of one commit."
  [commit base {:keys [status path from]}]
  (let [st (first status)
        old-path (case st \A nil (\R \C) from path)
        new-path (when-not (= st \D) path)
        before-text (when old-path (text-at base old-path))
        after-text (when new-path (text-at (:sha commit) new-path))
        before (when before-text (cut/parts before-text))
        after (when after-text (cut/parts after-text))
        nil-cut (cond-> []
                  (and before-text (nil? before)) (conj {:side :before :path old-path})
                  (and after-text (nil? after)) (conj {:side :after :path new-path}))]
    (if (seq nil-cut)
      {:left-out (mapv #(assoc % :commit (subs (:sha commit) 0 8) :status status) nil-cut)}
      (let [kb (keyed before) ka (keyed after)
            with-file (boolean (#{\A \D} st))
            shown (or new-path old-path)
            rows (concat
                  (for [[k a] ka
                        :let [b (get kb k)]
                        :when (or (nil? b) (not= (:text a) (:text b)))]
                    (row commit shown (if b :changed :added) with-file b a))
                  (for [[k b] kb :when (nil? (get ka k))]
                    (row commit shown :removed with-file b nil)))]
        {:rows (vec rows)
         :gap {:commit (subs (:sha commit) 0 8) :date (:date commit) :path shown :status status
               :comment-bytes-before (if before (gap-comments before) 0)
               :comment-bytes-after (if after (gap-comments after) 0)
               :file-bytes-before (if before-text (utf8-len before-text) 0)
               :file-bytes-after (if after-text (utf8-len after-text) 0)}
         ;; parts removed and added in this file, kept for the rename count
         :loose (concat (for [[k a] ka :when (nil? (get kb k))] [:added a])
                        (for [[k b] kb :when (nil? (get ka k))] [:removed b]))}))))

(defn renames
  "Within one commit: pairs of a removed and an added part (across its
  files) of one kind whose code, with the name, docstring, comments and
  blank space taken out, is equal; and of those, how many keep the name."
  [loose]
  (let [sk (fn [pt] [(:kind pt) (:no-name (shapes pt))])
        removed (frequencies (map (comp sk second) (filter #(= :removed (first %)) loose)))
        added (filter #(= :added (first %)) loose)]
    (loop [[[_ a] & more] added rem removed acc []]
      (if-not a
        acc
        (let [k (sk a)]
          (if (pos? (get rem k 0))
            (recur more (update rem k dec) (conj acc {:kind (:kind a) :name-after (:name a)}))
            (recur more rem acc)))))))

;; ---------------------------------------------------------------- the run

(defn commits []
  (let [shas (str/split-lines (str/trim (git/sh "rev-list" "--first-parent" "--reverse" git/subject)))]
    shas))

(defn changed-files [base sha]
  (->> (git/changes base sha scope)
       (filter #(or (re-find clojure-file (:path %))
                    (some->> (:from %) (re-find clojure-file))))))

(defn run []
  (let [all (commits)
        out (atom {:rows [] :gaps [] :left-out [] :commits [] :renames []})]
    (doseq [sha all
            :let [c (commit-info sha)
                  boundary (or (nil? (:parent c)) (not (parent-present? (:parent c))))
                  base (if boundary empty-tree (:parent c))
                  files (changed-files base sha)]
            :when (seq files)]
      (let [res (mapv #(file-rows c base %) files)
            rows (vec (mapcat :rows res))
            rn (renames (mapcat :loose res))]
        (swap! out (fn [o]
                     (-> o
                         (update :rows into rows)
                         (update :gaps into (keep :gap res))
                         (update :left-out into (mapcat :left-out res))
                         (update :renames into (map #(assoc % :commit (subs sha 0 8)) rn))
                         (update :commits conj {:commit (subs sha 0 8) :date (:date c) :subject (:subject c)
                                                :boundary boundary :files (count files)
                                                :rows (count rows)}))))
        (binding [*out* *err*] (println (subs sha 0 8) (count files) "files" (count rows) "rows"))))
    (assoc @out :first-parent-commits (count all))))

(defn stock
  "Parts at the subject by class, from the same cutter and sort."
  []
  (let [paths (filter #(re-find clojure-file %)
                      (map :path (git/ls-tree git/subject scope)))]
    (frequencies (for [path paths
                       pt (cut/parts (text-at git/subject path))
                       :when (not= :gap (:kind pt))]
                   (class-of pt)))))

(def row-keys [:commit :date :path :tree :kind :name :what :with-file :class-before :class-after
               :which :bytes-before :bytes-after :doc-before :doc-after])

(defn -main [& _]
  (let [{:keys [rows gaps left-out commits renames first-parent-commits]} (run)
        st (stock)]
    (.mkdirs (java.io.File. out-dir))
    (spit (str out-dir "/changes.edn")
          (with-out-str
            (println ";; one row for each changed, added or removed part of kept source; made by x1.b4.change-rate")
            (println "[")
            (doseq [r rows] (prn (select-keys r row-keys)))
            (println "]")))
    (spit (str scratch "/changes.tsv")
          (str (str/join "\t" (map name row-keys)) "\n"
               (apply str (for [r rows]
                            (str (str/join "\t" (map #(let [v (get r %)]
                                                        (cond (nil? v) "" (keyword? v) (name v) :else (str v)))
                                                     row-keys)) "\n")))))
    (spit (str scratch "/files.tsv")
          (str "commit\tdate\tpath\tstatus\tfile-bytes-before\tfile-bytes-after\tcomment-bytes-before\tcomment-bytes-after\n"
               (apply str (for [g gaps]
                            (str (str/join "\t" (map g [:commit :date :path :status :file-bytes-before :file-bytes-after
                                                        :comment-bytes-before :comment-bytes-after])) "\n")))))
    (spit (str out-dir "/gaps.edn") (with-out-str (pp/pprint gaps)))
    (spit (str out-dir "/run.edn")
          (with-out-str
            (pp/pprint {:first-parent-commits first-parent-commits
                        :commits-taken (count commits)
                        :commits commits
                        :left-out left-out
                        :renames renames
                        :stock-at-subject (into (sorted-map) st)})))
    (println "first-parent commits" first-parent-commits "taken" (count commits)
             "rows" (count rows) "left out" (count left-out) "renames" (count renames))
    (println "stock" (into (sorted-map) st))
    (shutdown-agents)))

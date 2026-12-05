(ns x1.b6.other-repos
  "Builder 6: builder 4's count of where the changes go, run over another
  repository's clone. It calls builder 4's functions (`x1.b4.change-rate`,
  `x1.b4.written`) unchanged; what differs is said here and only here:

  - the repository is a clone given on the command line; `x1.git/repo` is
    pointed at it, so every read is `git -C <clone> ...`;
  - the scope is every `.clj`, `.cljc`, `.cljs` file with no folder in its
    path named `test`, `tests`, `dev`, `examples`, `docs` or `resources`
    (plus any folder names given after `--also-out`);
  - the history is the first-parent line of the clone's HEAD (its default
    branch), newest first, the most recent `limit` commits that change a
    file of the scope, each against its first parent; a commit whose first
    parent is not in the clone (the shallow boundary) is not taken;
  - the stock is the scope at HEAD.

  A rename across the scope's edge (from a file out of scope to one in, or
  back) is counted as an add or a delete, as git's own pathspec would show
  it. Nothing in the clone is run: git is read, and texts are parsed by
  rewrite-clj into nodes, never evaluated."
  (:require [clojure.pprint :as pp]
            [clojure.string :as str]
            [x1.b4.change-rate :as cr]
            [x1.b4.written :as wr]
            [x1.cut.clojure :as cut]
            [x1.git :as git]))

(def results "src/proposal/code-in-softland-2026-12-05/runs/other-repos")
(def scratch "/tmp/claude-0/s/224808294213/scratchpad/b6/out")

(def default-out #{"test" "tests" "dev" "examples" "docs" "resources"})

(defn in-scope-fn [out-names]
  (fn [path]
    (and path
         (re-find cr/clojure-file path)
         (not-any? out-names (butlast (str/split path #"/"))))))

(defn changed-files
  "The commit's changes against base, kept to the scope."
  [in? base sha]
  (keep (fn [{:keys [status path from] :as c}]
          (if (#{\R \C} (first status))
            (cond (and (in? from) (in? path)) c
                  (in? path) {:status "A" :path path}
                  (and (in? from) (= \R (first status))) {:status "D" :path from}
                  :else nil)
            (when (in? path) c)))
        (git/changes base sha [])))

(defn diff-added [base sha {:keys [status path from]}]
  (wr/diff-added-bytes base sha (if (and from (#{\R \C} (first status))) [from path] [path])))

(defn written-row
  "Section 9's grains for one commit, as `x1.b4.written/commit-row`, on the
  files given."
  [sha date base files]
  (reduce
   (fn [acc {:keys [status path from] :as f}]
     (let [st (first status)
           diff (diff-added base sha f)]
       (case st
         \A (-> acc (update :added-files inc) (update :added-diff + diff)
                (update :added-bytes + (cr/utf8-len (cr/text-at sha path))))
         \D (-> acc (update :files inc) (update :diff + diff))
         (let [bt (cr/text-at base (or from path))
               at (cr/text-at sha path)
               pb (cut/parts bt) pa (cut/parts at)]
           (if (and pb pa)
             (let [g (wr/grains pb pa)]
               (-> acc (update :files inc) (update :diff + diff)
                   (update :whole-files + (cr/utf8-len at))
                   (update :parts + (:parts g))
                   (update :parts-doc-apart + (:parts-doc-apart g))))
             (update acc :nil-cut-files inc))))))
   {:commit (subs sha 0 8) :date date :files 0 :diff 0 :whole-files 0 :parts 0 :parts-doc-apart 0
    :added-files 0 :added-diff 0 :added-bytes 0 :nil-cut-files 0}
   files))

(defn run [in? limit]
  (let [shas (remove str/blank? (str/split-lines (git/sh "rev-list" "--first-parent" "HEAD")))
        out (atom {:rows [] :gaps [] :left-out [] :commits [] :renames [] :written [] :boundary nil})]
    (loop [[sha & more] shas taken 0 seen 0]
      (when (and sha (< taken limit))
        (let [c (cr/commit-info sha)]
          (if (or (nil? (:parent c)) (not (cr/parent-present? (:parent c))))
            (do (swap! out assoc :boundary {:commit (subs sha 0 8) :date (:date c)
                                            :first-parent-commits-walked (inc seen)})
                nil)
            (let [files (vec (changed-files in? (:parent c) sha))]
              (if (empty? files)
                (recur more taken (inc seen))
                (let [res (mapv #(cr/file-rows c (:parent c) %) files)
                      rows (vec (mapcat :rows res))
                      rn (cr/renames (mapcat :loose res))
                      w (written-row sha (:date c) (:parent c) files)]
                  (swap! out (fn [o]
                               (-> o
                                   (update :rows into rows)
                                   (update :gaps into (keep :gap res))
                                   (update :left-out into (mapcat :left-out res))
                                   (update :renames into (map #(assoc % :commit (subs sha 0 8)) rn))
                                   (update :written conj w)
                                   (update :commits conj {:commit (subs sha 0 8) :date (:date c)
                                                          :merge (boolean (re-find #" " (str/trim (git/sh "log" "-1" "--format=%P" sha))))
                                                          :files (count files) :rows (count rows)}))))
                  (binding [*out* *err*] (println (subs sha 0 8) (count files) "files" (count rows) "rows"))
                  (recur more (inc taken) (inc seen)))))))))
    @out))

(defn stock [in?]
  (let [paths (filter in? (map :path (git/ls-tree "HEAD")))
        cut-paths (for [p paths] [p (cut/parts (cr/text-at "HEAD" p))])]
    {:files (count paths)
     :nil-cut (vec (for [[p ps] cut-paths :when (nil? ps)] p))
     :folders (into (sorted-map) (frequencies (for [p paths] (str/join "/" (butlast (str/split p #"/"))))))
     :by-class (into (sorted-map)
                     (frequencies (for [[_ ps] cut-paths pt ps :when (not= :gap (:kind pt))]
                                    (cr/class-of pt))))
     :bytes (reduce + (for [p paths] (cr/utf8-len (cr/text-at "HEAD" p))))}))

(defn out-folders
  "Every folder name met in the tree at HEAD that put a Clojure file out."
  [out-names]
  (->> (git/ls-tree "HEAD")
       (map :path)
       (filter #(re-find cr/clojure-file %))
       (keep (fn [p] (let [segs (butlast (str/split p #"/"))
                           i (first (keep-indexed #(when (out-names %2) %1) segs))]
                       (when i (str/join "/" (take (inc i) segs))))))
       frequencies
       (into (sorted-map))))

(defn tsv [ks rows]
  (str (str/join "\t" (map name ks)) "\n"
       (apply str (for [r rows]
                    (str (str/join "\t" (map #(let [v (get r %)]
                                                ;; a name can hold a newline or a tab (a defmethod's
                                                ;; dispatch value is its second word): written as \n, \t
                                                (-> (cond (nil? v) "" (keyword? v) (name v) :else (str v))
                                                    (str/replace "\\" "\\\\")
                                                    (str/replace "\t" "\\t")
                                                    (str/replace "\n" "\\n")
                                                    (str/replace "\r" "\\r")))
                                             ks)) "\n")))))

(defn -main
  "name clone-path [limit] [--also-out a,b] [--tag variant]"
  [nm clone & more]
  (let [opts (apply hash-map (drop-while #(not (str/starts-with? % "--")) more))
        limit (if (and (seq more) (not (str/starts-with? (first more) "--"))) (parse-long (first more)) 300)
        also (set (remove str/blank? (str/split (get opts "--also-out" "") #",")))
        out-names (into default-out also)
        tag (str nm (when-let [t (get opts "--tag")] (str "-" t)))
        in? (in-scope-fn out-names)]
    (alter-var-root #'git/repo (constantly clone))
    (let [head (str/trim (git/sh "rev-parse" "HEAD"))
          branch (str/trim (git/sh "rev-parse" "--abbrev-ref" "HEAD"))
          {:keys [rows gaps left-out commits renames written boundary]} (run in? limit)
          st (stock in?)
          sdir (str scratch "/" tag)
          rdir (str results "/" tag)]
      (.mkdirs (java.io.File. sdir))
      (.mkdirs (java.io.File. rdir))
      (spit (str sdir "/changes.tsv") (tsv cr/row-keys rows))
      (spit (str sdir "/files.tsv")
            (tsv [:commit :date :path :status :file-bytes-before :file-bytes-after :comment-bytes-before :comment-bytes-after] gaps))
      (spit (str sdir "/written.tsv")
            (tsv [:commit :date :files :diff :whole-files :parts :parts-doc-apart :added-files :added-diff :added-bytes :nil-cut-files] written))
      (spit (str rdir "/run.edn")
            (with-out-str
              (pp/pprint {:repository nm :branch branch :head head
                          :scope-out (vec (sort out-names))
                          :out-folders-at-head (out-folders out-names)
                          :limit limit
                          :commits-taken (count commits)
                          :boundary-reached boundary
                          :commits commits
                          :left-out left-out
                          :renames (count renames)
                          :stock st})))
      (println tag "head" (subs head 0 8) "commits" (count commits) "rows" (count rows)
               "left-out" (count left-out) "boundary" boundary)
      (println "stock" (:by-class st) "files" (:files st) "nil-cut" (count (:nil-cut st)))
      (shutdown-agents))))

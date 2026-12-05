(ns x1.b4.merges
  "Builder 4, section 10: this repository's own merges. For each merge of the
  fetched history whose two sides both changed a Clojure or EDN file since
  their merge base: the files both changed, the parts each side changed,
  added or removed (cut B and the pairing of x1.b4.change-rate), which
  two-writer case each file is, and what `git merge-tree --write-tree` does
  when the merge is made again.

  merge-tree writes its trees into an object directory in builder 4's
  scratch (the repository's objects are read as alternates), so the
  repository is not written to."
  (:require [clojure.pprint :as pp]
            [clojure.string :as str]
            [x1.b4.change-rate :as cr]
            [x1.cut.clojure :as cut]
            [x1.git :as git]))

(def clj-or-edn #"\.(clj|cljc|cljs|edn)$")

(def objects (str cr/scratch "/merge-objects"))

(defn merge-tree
  "{:exit :clean :conflicted-files :messages}; exit 0 is clean, 1 conflicts."
  [a b]
  (.mkdirs (java.io.File. objects))
  (let [pb (ProcessBuilder. ^java.util.List ["git" "-C" git/repo "merge-tree" "--write-tree" "--name-only" a b])
        env (.environment pb)]
    (.put env "GIT_OBJECT_DIRECTORY" objects)
    (.put env "GIT_ALTERNATE_OBJECT_DIRECTORIES" (str git/repo "/.git/objects"))
    (let [p (.start pb)
          out (future (slurp (.getInputStream p)))
          err (future (slurp (.getErrorStream p)))
          code (.waitFor p)
          [head & more] (str/split-lines @out)
          [files msgs] (split-with (complement str/blank?) more)]
      {:exit code :clean (zero? code) :conflicted-files (vec (distinct files))
       :messages (vec (remove str/blank? msgs)) :stderr (str/trim @err)})))

(defn side-files
  "Clojure/EDN files a side changed against the base: base path -> change."
  [base tip]
  (into {}
        (for [{:keys [status path from]} (git/changes base tip [])
              :when (or (re-find clj-or-edn path) (and from (re-find clj-or-edn from)))]
          [(or from path) {:status status :path path}])))

(defn text-or-nil [commit path]
  (try (cr/text-at commit path) (catch Throwable _ nil)))

(defn base-order
  "Keys of the base's forms, in order."
  [parts]
  (second (reduce (fn [[seen acc] p]
                    (if (= :gap (:kind p))
                      [seen acc]
                      (let [k [(:kind p) (:name p)] i (get seen k 0)]
                        [(assoc seen k (inc i)) (conj acc (conj k i))])))
                  [{} []] parts)))

(defn side-change
  "What one side did to a file's forms against the base."
  [base-parts side-parts]
  (let [kb (cr/keyed base-parts) ks (cr/keyed side-parts)
        order (base-order base-parts)
        idx (zipmap order (range))
        side-order (base-order side-parts)
        changed (into {} (for [[k s] ks :let [b (get kb k)] :when (and b (not= (:text b) (:text s)))]
                           [k (cr/which-change b s)]))
        removed (set (for [k (keys kb) :when (nil? (get ks k))] k))
        added (vec (for [k side-order :when (nil? (get kb k))] k))
        ;; the slot of an added form: the index in the base of the nearest
        ;; base form before it on this side (-1 at the start)
        slot (fn [k] (let [before (take-while #(not= % k) side-order)]
                       (or (some idx (reverse before)) -1)))
        gaps-changed (not= (map :text (filter #(= :gap (:kind %)) base-parts))
                           (map :text (filter #(= :gap (:kind %)) side-parts)))]
    {:changed changed :removed removed :added (into {} (map (fn [k] [k (slot k)]) added))
     :touched (set (concat (map idx (keys changed)) (map idx removed)))
     :gaps-changed gaps-changed}))

(defn file-case [a b]
  (let [same (filter #(or (contains? (:changed b) %) (contains? (:removed b) %))
                     (concat (keys (:changed a)) (:removed a)))
        same-added (filter #(contains? (:added b) %) (keys (:added a)))
        slots-a (set (vals (:added a))) slots-b (set (vals (:added b)))
        same-slot (seq (clojure.set/intersection slots-a slots-b))
        ta (:touched a) tb (:touched b)
        ;; a slot s lies between base forms s and s+1
        near (fn [t slots] (some (fn [s] (or (t s) (t (inc s)))) slots))
        follow (or (some (fn [i] (or (tb (dec i)) (tb (inc i)))) ta)
                   (near ta slots-b) (near tb slots-a))
        flags (cond-> #{}
                (or (seq same) (seq same-added)) (conj :case-2-same-part)
                same-slot (conj :case-3-added-at-same-spot)
                follow (conj :case-4-parts-follow)
                (and (or (seq ta) (seq slots-a)) (or (seq tb) (seq slots-b))) (conj :both-touched-forms))]
    {:case (cond (:case-2-same-part flags) 2 (:case-3-added-at-same-spot flags) 3
                 (:case-4-parts-follow flags) 4
                 (:both-touched-forms flags) 1
                 :else :gaps-only-on-a-side)
     :flags flags
     :same-parts (vec (concat same same-added))}))

(defn look [m]
  (let [[a b] (str/split (str/trim (git/sh "log" "-1" "--format=%P" m)) #" ")
        base (str/trim (git/sh "merge-base" a b))
        fa (side-files base a) fb (side-files base b)
        both (sort (filter fb (keys fa)))
        info (str/split (str/trim-newline (git/sh "log" "-1" "--format=%aI%x00%s" m)) #"\u0000" 2)
        files (vec (for [p both
                         :let [sa (fa p) sb (fb p)
                               bt (text-or-nil base p)
                               at (text-or-nil a (:path sa))
                               btt (text-or-nil b (:path sb))
                               [bp ap bbp] (map #(some-> % cut/parts) [bt at btt])]]
                     (if (or (nil? bp) (nil? ap) (nil? bbp))
                       {:path p :status-a (:status sa) :status-b (:status sb) :case :file-level
                        :why (cond (some nil? [bt at btt]) :deleted-or-added-on-a-side :else :cutter-gave-nil)}
                       (let [ca (side-change bp ap) cb (side-change bp bbp)
                             fc (file-case ca cb)]
                         (merge {:path p :status-a (:status sa) :status-b (:status sb)}
                                fc
                                {:a {:changed (:changed ca) :added (vec (keys (:added ca))) :removed (vec (:removed ca))
                                     :gaps-changed (:gaps-changed ca)}
                                 :b {:changed (:changed cb) :added (vec (keys (:added cb))) :removed (vec (:removed cb))
                                     :gaps-changed (:gaps-changed cb)}
                                 :same-part-changes (vec (for [k (:same-parts fc)]
                                                           {:part k
                                                            :a (or (get-in ca [:changed k]) (when ((:removed ca) k) :removed)
                                                                   (when (get-in ca [:added k]) :added))
                                                            :b (or (get-in cb [:changed k]) (when ((:removed cb) k) :removed)
                                                                   (when (get-in cb [:added k]) :added))}))})))))]
    {:merge (subs m 0 8) :date (first info) :subject (second info)
     :a (subs a 0 8) :b (subs b 0 8) :base (subs base 0 8)
     :first-parent-of-subject (boolean (some #{m} (str/split-lines (git/sh "rev-list" "--first-parent" git/subject))))
     :clj-files-a (count fa) :clj-files-b (count fb)
     :both-changed (count both)
     :files files
     :merge-tree (when (seq both) (merge-tree a b))}))

(defn -main [& _]
  (let [ms (str/split-lines (str/trim (git/sh "rev-list" "--merges" "--all")))
        looked (mapv look ms)]
    (spit (str cr/out-dir "/merges.edn")
          (with-out-str
            (println ";; every merge of the fetched history (rev-list --merges --all); made by x1.b4.merges")
            (pp/pprint {:merges-in-all (count ms) :merges looked})))
    (doseq [m looked]
      (println (:merge m) (subs (:date m) 0 10) "a" (:clj-files-a m) "b" (:clj-files-b m) "both" (:both-changed m)
               "cases" (frequencies (map :case (:files m)))
               "merge-tree" (some-> (:merge-tree m) (select-keys [:clean :conflicted-files]))))
    (shutdown-agents)))

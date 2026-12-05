(ns x1.main
  "The program's commands. Each pass writes what it saw under runs/<pass>/;
  large output goes under the scratch folder (X1_SCRATCH)."
  (:require [clojure.edn :as edn]
            [clojure.java.io :as io]
            [clojure.pprint :as pp]
            [clojure.string :as str]
            [x1.core :as core]
            [x1.cut :as cut]
            [x1.git :as git]
            [x1.line :as line])
  (:gen-class))

(def here "src/proposal/code-in-softland-2026-12-05")
(def scratch (or (System/getenv "X1_SCRATCH") "/tmp/claude-0/s/224808294213/scratchpad/b1"))
(def url (or (System/getenv "X1_URL") "http://localhost:8500"))

(defn runs-file [& parts] (let [f (apply io/file here "runs" parts)] (io/make-parents f) f))
(defn scratch-file [& parts] (let [f (apply io/file scratch parts)] (io/make-parents f) f))

(defn spit-edn [f x] (spit f (with-out-str (pp/pprint x))))
(defn note [& xs] (binding [*out* *err*] (println (str "[" (java.time.Instant/now) "] " (str/join " " xs)))))

(defn ctx! [] (core/open! {:url url :home (str scratch "/home")}))

;; ------------------------------------------------------------------ pass A

(defn top-of [path] (if (str/includes? path "/") (first (str/split path #"/")) "(root)"))

(defn group-of [{:keys [path text]}]
  (let [k (cut/kind-of-file path)]
    (cond (nil? text) :not-text
          (= k :clojure) (if (= "edn" (cut/ext path)) :edn :clojure)
          :else k)))

(defn census []
  (let [fs (git/files git/subject :all)
        rows (mapv (fn [{:keys [path bytes text] :as f}]
                     {:path path :bytes bytes :text? (some? text) :group (group-of f) :top (top-of path)
                      :value-bytes (when text (line/value-bytes text))
                      :fits? (boolean (and text (<= (line/value-bytes text) line/max-value-bytes)))})
                   fs)
        tally (fn [rs] {:files (count rs) :bytes (reduce + 0 (map :bytes rs))
                        :text-files (count (filter :text? rs))
                        :fit-files (count (filter :fits? rs)) :fit-bytes (reduce + 0 (map :bytes (filter :fits? rs)))})
        all (tally rows)
        out {:commit git/subject
             :all (assoc all :fit-pct-files (* 100.0 (/ (:fit-files all) (:files all)))
                         :fit-pct-bytes (* 100.0 (/ (:fit-bytes all) (:bytes all))))
             :by-group (into (sorted-map) (map (fn [[g rs]] [g (tally rs)]) (group-by :group rows)))
             :by-top (into (sorted-map) (map (fn [[g rs]] [g (tally rs)]) (group-by :top rows)))
             :clojure-over-limit (->> rows (filter #(and (#{:clojure :edn} (:group %)) (:text? %) (not (:fits? %))))
                                      (sort-by :bytes >) (mapv #(select-keys % [:path :bytes :value-bytes])))
             :gitlinks (count (:gitlinks (meta (git/ls-tree git/subject))))}]
    (spit-edn (runs-file "pass-a" "census.edn") out)
    (with-open [w (io/writer (runs-file "pass-a" "files.tsv"))]
      (.write w "path\tbytes\ttext\tvalue_bytes\tfits\n")
      (doseq [r rows] (.write w (str (:path r) "\t" (:bytes r) "\t" (:text? r) "\t" (:value-bytes r) "\t" (:fits? r) "\n"))))
    (pp/pprint (dissoc out :by-top))))

;; ------------------------------------------------------------------ pass B

(defn tally-import
  "Counts by group of file: offered, taken, refused by reason, checked and
  not sent."
  [{:keys [files logs checked-not-sent path-of]}]
  (let [file-group (into {} (map (fn [{:keys [file]}] [(:path file) (group-of file)]) files))
        ;; an act's facts are of files; an act is counted for each file it touched
        act-files (fn [l] l)
        by-reason (frequencies (map (fn [l] [(line/verdict l) (line/reason l)]) logs))]
    {:files-offered (frequencies (vals file-group))
     :bytes-offered (reduce (fn [m {:keys [file]}] (update m (group-of file) (fnil + 0) (:bytes file))) {} files)
     :acts-sent (count logs)
     :acts-by-answer by-reason
     :facts-sent (reduce + 0 (map :facts logs))
     :facts-taken (reduce + 0 (map :facts (filter #(= :accepted (line/verdict %)) logs)))
     :checked-not-sent (mapv #(assoc % :group (file-group (:path %))) checked-not-sent)}))

(defn refused-files
  "Which files' facts were in refused acts, from the acts whole (by entity)."
  [imp acts-facts]
  (let [p (:path-of imp)]
    (->> (map vector acts-facts (:logs imp))
         (remove #(= :accepted (line/verdict (second %))))
         (mapv (fn [[facts l]] {:paths (vec (distinct (keep #(p (:e %)) facts)))
                                :keys (vec (distinct (map :k facts)))
                                :answer (get-in l [:answer :answer])})))))

(defn compare-by-group
  [cmp files]
  (let [g (into {} (map (juxt :path group-of) files))
        b (into {} (map (juxt :path :bytes) files))
        count-of (fn [ps] (frequencies (map g ps)))]
    {:same (count-of (:same cmp)) :same-bytes (reduce (fn [m p] (update m (g p) (fnil + 0) (b p))) {} (:same cmp))
     :differ (count-of (:differ cmp)) :missing (count-of (:missing cmp)) :extra (count (:extra cmp))
     :differ-paths (vec (take 50 (:differ cmp))) :missing-paths (vec (take 50 (:missing cmp)))}))

(defn run-import
  "Import, project, compare one scope under one cut. Gives a summary."
  [ctx {:keys [scope cut name keep-acts] :as opts}]
  (note "import" name)
  (let [files (git/files git/subject scope)
        imp (core/import! ctx (assoc opts :files files
                                     :log-file (str (scratch-file "pass-b" (str name "-acts.log.edn")))))
        lane (:lane imp)
        dir (str (scratch-file "pass-b" "trees" name "x"))
        dir (subs dir 0 (- (count dir) 2))
        _ (note "project" name)
        proj (core/project! ctx [(:lane lane)] dir)
        _ (note "compare" name)
        cmp (core/compare-tree dir (map #(select-keys % [:path :blob]) files))
        summary {:name name :scope scope :cut cut :arm (:arm opts :k) :lane (:lane lane)
                 :commit git/subject
                 :import (tally-import imp)
                 :cutters (when (= cut :b) (frequencies (map #(get-in % [:cut-info :cutter]) (:files imp))))
                 :clojure-fell-back (when (= cut :b) (vec (keep #(when (get-in % [:cut-info :fell-back?]) (get-in % [:file :path])) (:files imp))))
                 :clojure-cutter-present? (some? (cut/clojure-cutter))
                 :parts-over-limit (when (= cut :b) (vec (for [f (:files imp) p (get-in f [:cut-info :over-limit])]
                                                           {:path (get-in f [:file :path]) :kind (:kind p) :name (:name p)
                                                            :value-bytes (line/value-bytes (:text p))})))
                 :parts (when (= cut :b) (reduce + 0 (map #(count (:parts %)) (:files imp))))
                 :refused (refused-files imp (:sent-acts imp))
                 :project (dissoc proj :made :not-made)
                 :not-made (frequencies (map :why (:not-made proj)))
                 :compare (compare-by-group cmp files)
                 :ms (assoc (:ms imp) :project (:ms proj))
                 :dir dir}]
    (spit-edn (runs-file "pass-b" (str name ".edn")) summary)
    (assoc summary :imp imp :proj proj :cmp cmp)))

(defn pass-b-kept []
  (let [ctx (ctx!)
        s (run-import ctx {:scope :kept :cut :b :name "kept-cut-b"})]
    (pp/pprint (dissoc s :imp :proj :cmp))))

(defn facts-sha
  "The SHA-256 of the one text of all facts that a cut gives for the files."
  [files cut]
  (let [cf (core/cut-files files cut)
        ids (core/ids-for cf :k)]
    (line/sha256-hex (x1.line/text-of (core/facts-for cut cf ids)))))

(defn one-file [ctx]
  (let [path "src-store/softland/store/gate/stamp.clj"
        files (git/files git/subject [path])
        f (first files)
        for-cut (fn [cut]
                  (let [imp (core/import! ctx {:files files :scope [path] :cut cut})
                        lanes [(:lane (:lane imp))]
                        ids (first (:ids imp))
                        things (into [(:file ids)] (:parts ids))]
                    {:lane (first lanes)
                     :facts (vec (mapcat identity (core/facts-for cut (:files imp) (:ids imp))))
                     :answers (mapv #(get-in % [:answer :answer]) (:logs imp))
                     :reads (mapv (fn [e] {:entity e :read (core/read-entity ctx lanes e)}) things)}))]
    (spit-edn (runs-file "pass-b" "one-file.edn")
              {:path path :commit git/subject :blob (:blob f) :text (:text f)
               :cut-a (for-cut :a) :cut-b (for-cut :b)})))

(defn control-byte [ctx text-run]
  (let [base (:lane (:imp text-run))
        imp (:imp text-run)
        i (first (keep-indexed (fn [i {:keys [file]}] (when (= "src-store/softland/store/gate/stamp.clj" (:path file)) i)) (:files imp)))
        part-i 2
        pid (get-in imp [:ids i :parts part-i])
        old (get-in imp [:files i :parts part-i :text])
        ;; one byte changed: the first letter a..z after the first char becomes the next letter
        j (first (keep-indexed (fn [j c] (when (and (pos? j) (<= (int \a) (int c) (int \y))) j)) old))
        new (str (subs old 0 j) (char (inc (int (.charAt ^String old j)))) (subs old (inc j)))
        lane2 (core/lane! ctx {:builds-on [(:lane base)] :marked-keys (cut/marks :b)})
        logs (core/send! ctx lane2 [[{:e pid :k :part/text :v new}]])
        dir (str (scratch-file "pass-b" "trees" "control-byte" "x"))
        dir (subs dir 0 (- (count dir) 2))
        proj (core/project! ctx [(:lane lane2) (:lane base)] dir)
        cmp (core/compare-tree dir (map #(select-keys % [:path :blob]) (map :file (:files imp))))]
    {:lane (:lane lane2) :builds-on (:lane base) :part pid :file "src-store/softland/store/gate/stamp.clj"
     :byte-at j :was (subs old j (inc j)) :now (subs new j (inc j))
     :answer (get-in (first logs) [:answer :answer])
     :same (count (:same cmp)) :differ (:differ cmp) :missing (count (:missing cmp)) :extra (count (:extra cmp))}))

(defn pass-b []
  (let [ctx (ctx!)
        t (fn [] (line/now-ms))
        a (run-import ctx {:scope :all :cut :a :name "all-cut-a"})
        _ (note "cut A done")
        b (run-import ctx {:scope :text :cut :b :name "text-cut-b"})
        _ (note "cut B done")
        ss (run-import ctx {:scope ["src-store"] :cut :b :name "src-store-cut-b"
                            :keep-acts (str (runs-file "pass-b" "acts-src-store-cut-b.edn.gz"))})
        _ (note "src-store kept")
        text-files (git/files git/subject :text)
        c1 {:sha-1st (facts-sha text-files :b) :sha-2nd (facts-sha text-files :b)}
        c1 (assoc c1 :same? (= (:sha-1st c1) (:sha-2nd c1)))
        _ (note "control 1" c1)
        c2 (control-byte ctx b)
        _ (note "control 2" (dissoc c2 :differ))
        _ (one-file ctx)]
    (spit-edn (runs-file "pass-b" "controls.edn") {:cutter-twice c1 :one-byte c2})
    (pp/pprint {:a (dissoc a :imp :proj :cmp) :b (dissoc b :imp :proj :cmp) :c1 c1 :c2 c2})))

(defn pass-c [arms]
  (let [ctx (ctx!)
        cs ((requiring-resolve 'x1.passc/commits))
        dir (str scratch "/pass-c/trees")]
    (note "pass C:" (count cs) "commits, arms" arms)
    (doseq [arm arms]
      (let [w (io/writer (runs-file "pass-c" (str "arm-" (name arm) "-commits.edn")))
            out (fn [r] (.write w (str (pr-str r) "\n")) (.flush w)
                  (note (name arm) (or (some-> (:sha r) (subs 0 8)) (some-> (:lane r) str) (str "check " (get-in r [:check :sha]) " same " (get-in r [:check :same]) " differ " (count (get-in r [:check :differ])))) (:facts r) (:acts r)))
            t0 (line/now-ms)
            res (try (if (= arm :h)
                       ((requiring-resolve 'x1.passc/run-h) ctx cs dir out)
                       ((requiring-resolve 'x1.passc/run-arm) ctx arm cs dir out))
                     (finally (.close w)))
            _ (spit-edn (runs-file "pass-c" (str "arm-" (name arm) "-summary.edn"))
                        {:arm arm :lane (:lane res) :commits (count (:commits res)) :checks (:checks res) :ms (- (line/now-ms) t0)})
            fold (when (not= arm :h)
                   (let [c (first (:checks res))
                         fd (str dir "/fold-" (name arm))
                         f ((requiring-resolve 'x1.passc/fold-tree) ctx (:lane res) (:last-stamp c) fd)
                         cmp (core/compare-tree fd (git/ls-tree (:sha c) ["src-store" "test-store"]))]
                     (assoc f :sha (:sha c) :stamp (:last-stamp c) :same (count (:same cmp)) :differ (:differ cmp)
                            :missing (count (:missing cmp)) :extra (count (:extra cmp)))))]
        (spit-edn (runs-file "pass-c" (str "arm-" (name arm) "-summary.edn"))
                  {:arm arm :lane (:lane res) :commits (count (:commits res)) :checks (:checks res) :fold fold
                   :ms (- (line/now-ms) t0)})))))

(defn read-lines [f]
  (with-open [r (io/reader f)] (mapv edn/read-string (remove str/blank? (line-seq r)))))

(defn median [xs] (let [v (vec (sort xs)) n (count v)] (when (pos? n) (if (odd? n) (v (quot n 2)) (/ (+ (v (dec (quot n 2))) (v (quot n 2))) 2.0)))))

(defn pass-c-report []
  (let [arms (filter #(.isFile (runs-file "pass-c" (str "arm-" % "-commits.edn"))) ["k" "n" "h"])
        data (into {} (for [a arms] [a (filterv :sha (read-lines (runs-file "pass-c" (str "arm-" a "-commits.edn"))))]))
        per-arm (into {} (for [[a rs] data]
                           [a {:commits (count rs)
                               :facts (reduce + 0 (map :facts rs)) :median-facts (median (map :facts rs))
                               :acts (reduce + 0 (map :acts rs))
                               :reads (reduce + 0 (map :reads rs)) :median-reads (median (map :reads rs))
                               :more-than-one-act (count (filter #(> (:acts %) 1) rs))
                               :refused (vec (mapcat :refused rs))
                               :facts-by (apply merge-with + (keep :facts-by rs))
                               :rungs (apply merge-with + (keep :rungs rs))
                               :born (reduce + 0 (keep :born rs)) :ended (reduce + 0 (keep :ended rs))
                               :changed (reduce + 0 (keep :changed rs)) :parts-moved (reduce + 0 (keep :parts-moved rs))
                               :files-moved (reduce + 0 (keep :files-moved rs)) :renumbered (reduce + 0 (keep :renumbered rs))
                               :h (when (= a "h") (select-keys (apply merge-with + (map #(select-keys % [:parts-new :parts-met-again :parts-repeated-in-commit :manifests-new :manifests-met-again :manifest-split]) rs))
                                                               [:parts-new :parts-met-again :parts-repeated-in-commit :manifests-new :manifests-met-again :manifest-split]))
                               :ms (reduce + 0 (map #(+ (get-in % [:ms :read-and-cut]) (get-in % [:ms :send])) rs))}]))
        shas (map :sha (data (first arms)))
        by (into {} (for [[a rs] data] [a (into {} (map (juxt :sha identity) rs))]))]
    (with-open [w (io/writer (runs-file "pass-c" "commits.tsv"))]
      (.write w (str "sha\tgit_files\tgit_added\tgit_removed"
                     (apply str (for [a arms] (str "\t" a "_facts\t" a "_acts\t" a "_reads"))) "\n"))
      (doseq [sha shas]
        (let [g (:git (get-in by [(first arms) sha]))]
          (.write w (str (subs sha 0 8) "\t" (:files g) "\t" (:added g) "\t" (:removed g)
                         (apply str (for [a arms :let [r (get-in by [a sha])]] (str "\t" (:facts r) "\t" (:acts r) "\t" (:reads r))))
                         "\n")))))
    (let [named (into {} (for [p ["085bca4a" "c296a459"]]
                           [p (into {} (for [a arms] [a (some #(when (str/starts-with? (:sha %) p) (dissoc % :commit-id)) (data a))]))]))
          ratio (when (and (data "n") (data "k"))
                  (vec (for [sha shas :let [n (get-in by ["n" sha]) k (get-in by ["k" sha])] :when (and n k)]
                         [(subs sha 0 8) (:facts n) (:facts k) (double (/ (:facts n) (max 1 (:facts k)))) (:files-moved k)])))
          out {:per-arm per-arm :named named
               :n-over-k ratio
               :within-10pct (when ratio (count (filter #(<= 0.9 (nth % 3) 1.1) ratio)))}]
      (spit-edn (runs-file "pass-c" "summary.edn") out)
      (pp/pprint (dissoc out :n-over-k)))))

(defn -main [& [cmd & args]]
  (case cmd
    "census" (census)
    "pass-b-kept" (pass-b-kept)
    "pass-b" (pass-b)
    "pass-b-rest" (let [ctx (ctx!)
                        b (run-import ctx {:scope :text :cut :b :name "text-cut-b-again"})
                        c2 (control-byte ctx b)]
                    (note "control 2" (dissoc c2 :differ))
                    (one-file ctx)
                    (spit-edn (runs-file "pass-b" "control-one-byte.edn") c2)
                    (pp/pprint c2))
    "pass-c" (pass-c (mapv keyword args))
    "pass-c-report" (pass-c-report)
    "keep-log" (let [l (line/open-line url (str scratch "/home") "experimenter")
                     dir (doto (io/file here "runs" "log" "1") (.mkdirs))
                     u parse-uuid
                     specs [{:name "pass-b-kept-cut-b" :lane (u "d54bd64d-ca09-8395-aa41-75c163d27d3d") :form :index :run "bin/x1 pass-b-kept"}
                            {:name "pass-b-all-cut-a" :lane (u "420822db-cd9a-8711-a1b4-a15c85757c23") :form :index :run "bin/x1 pass-b"}
                            {:name "pass-b-text-cut-b" :lane (u "0af724f7-41a3-8d7c-b16e-08bab5c2b9b1") :form :index :run "bin/x1 pass-b"}
                            {:name "pass-b-src-store-cut-b" :lane (u "998b7a53-f843-8d98-a834-960fe70d543c") :form :index :run "bin/x1 pass-b (its acts whole also in runs/pass-b/acts-src-store-cut-b.edn.gz)"}
                            {:name "pass-b-text-cut-b-again" :lane (u "aeaa8b3e-8255-8267-9d8f-462feec786e4") :form :index :run "bin/x1 pass-b-rest"}
                            {:name "pass-b-control-one-byte" :lane (u "0f6b552c-ef84-823c-8532-4ca44879b144") :form :whole :run "bin/x1 pass-b-rest"}
                            {:name "pass-b-one-file-cut-a" :lane (u "3a7e1d7f-fa5c-8c45-bf87-1772c25a33ca") :form :whole :run "bin/x1 pass-b-rest"}
                            {:name "pass-b-one-file-cut-b" :lane (u "700a9c9d-e58c-8c4f-b9ef-1688fb335e8a") :form :whole :run "bin/x1 pass-b-rest"}
                            {:name "cut-c-1-kept" :lane (u "0b92fcdc-0156-8f9e-b4b3-d6dfb8863834") :form :index :run "bin/x1 cut-c, first run 19:57"}
                            {:name "cut-c-1-edges" :lane (u "0439fb01-534a-8252-b5f4-9c112322f2c2") :form :index :run "bin/x1 cut-c, first run 19:57"}
                            {:name "cut-c-2-kept" :lane (u "21f7761c-c652-87a4-8391-3d7ea64bf3e6") :form :index :run "bin/x1 cut-c, second run 20:00"}
                            {:name "cut-c-2-edges" :lane (u "7bfde3b1-38ae-85c0-9361-ae84dc239661") :form :index :run "bin/x1 cut-c, second run 20:00"}
                            {:name "pass-c-arm-n" :lane (u "d32fdc2d-5ffd-8cbe-b423-530a933fb699") :form :whole :run "bin/x1 pass-c n"}
                            {:name "pass-c-arm-k-2" :lane (u "80fcd64c-0ae8-8403-8a0e-16bfaee767aa") :form :whole :run "bin/x1 pass-c k, second run"}
                            {:name "pass-c-arm-h" :lane (u "d5a5c453-578e-82b5-a7c5-2ea03d8d57b0") :form :whole :run "bin/x1 pass-c h"}
                            {:name "probe-1a" :lane (u "2ea23e3a-fcf3-84eb-ab9e-ab04135c0120") :form :whole :run "scratch b1/probe/p.clj, first run"}
                            {:name "probe-1b" :lane (u "28f5953e-5efb-8efa-ba7b-48585387b353") :form :whole :run "scratch b1/probe/p.clj, second run"}
                            {:name "probe-2-base" :lane (u "c3f8a3bd-ac4b-8913-a20d-ec5c586695d9") :form :whole :run "scratch b1/probe/p2.clj"}
                            {:name "probe-2-work" :lane (u "4ca1aefa-4ab4-8e01-9c32-024251e02f43") :form :whole :run "scratch b1/probe/p2.clj"}
                            {:name "probe-6-arm-h-four-commits" :lane (u "209ccf5d-e617-82fd-8cf1-459e3aef3ef4") :form :whole :run "scratch b1/probe/p6.clj"}]
                     out (mapv (fn [sp] (note "keep" (:name sp)) ((requiring-resolve 'x1.keeplog/keep-lane!) l dir sp)) specs)]
                 (spit-edn (io/file dir "lanes.edn") out)
                 (pp/pprint (mapv #(select-keys % [:name :acts :refused :words :files :acts-holding-a-secret-like-word]) out)))
    "fold" (let [[arm lane sha stamp] args
                 ctx (ctx!)
                 lane (parse-uuid lane)
                 _ (core/adopt-lane! ctx lane)
                 fd (str scratch "/pass-c/trees/fold-" arm "-again")
                 f ((requiring-resolve 'x1.passc/fold-tree) ctx lane (parse-long stamp) fd)
                 cmp (core/compare-tree fd (git/ls-tree sha ["src-store" "test-store"]))
                 r (assoc f :arm arm :lane lane :sha sha :stamp (parse-long stamp) :page line/acts-page
                          :same (count (:same cmp)) :differ (:differ cmp) :missing (count (:missing cmp)) :extra (count (:extra cmp)))]
             (spit-edn (runs-file "pass-c" (str "fold-" arm ".edn")) r)
             (pp/pprint r))
    "matcher-sample" (let [cs ((requiring-resolve 'x1.passc/commits))
                           {:keys [records facts-per-commit]} ((requiring-resolve 'x1.passc/matcher-again) cs)
                           [rows rungs] ((requiring-resolve 'x1.passc/sample) records)
                           k (into {} (map (juxt :sha :facts) (filter :sha (read-lines (runs-file "pass-c" "arm-k-commits.edn")))))
                           agree (count (filter (fn [[sha n]] (= n (k sha))) facts-per-commit))
                           _ (spit-edn (runs-file "pass-c" "arm-k-replaced-by-key.edn")
                                       {:what "Arm K, from the matcher run again with nothing sent: the facts that replace a value, by key, over all commits; and the parts matched to an old part of equal text, by [rung kind same-path?]"
                                        :replacing-by-key (apply merge-with + (map #(nth % 2) facts-per-commit))
                                        :equal-text-matches (apply merge-with + (map #(nth % 3) facts-per-commit))})]
                       (spit-edn (runs-file "pass-c" "matcher-sample.edn")
                                 {:what "Arm K's matcher, run once more over the 97 commits with nothing sent (the state kept in that run); for each row: the commit, the part before (what it was matched to, if anything) and after; for a part called new, the parts of the same commit that were removed with no match (at most 30, texts cut at 4,000 characters). The rung of each row is in matcher-sample-rungs.edn."
                                  :rows rows})
                       (spit-edn (runs-file "pass-c" "matcher-sample-rungs.edn") {:rungs rungs :counts-in-all (frequencies (map :rung records))
                                                                                  :commits-whose-fact-count-equals-the-store-replay [agree (count facts-per-commit)]})
                       (pp/pprint {:records (count records) :rows (count rows) :rungs (frequencies (map :rung records)) :agree [agree (count facts-per-commit)]}))
    "cut-c" (let [r ((requiring-resolve 'x1.cutc/run-cut-c!) (ctx!) nil)]
              (spit-edn (runs-file "cut-c" "cut-c.edn") r)
              (pp/pprint (-> r (update-in [:q3] dissoc :unused :unused-from-edges-file))))
    (println "commands: census pass-b-kept pass-b"))
  (shutdown-agents)
  (System/exit 0))

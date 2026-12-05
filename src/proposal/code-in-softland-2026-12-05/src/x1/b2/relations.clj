(ns x1.b2.relations
  "Cut C's relations, without the store: clj-kondo's analysis over the
  Clojure of \"kept\" brought out of git at the subject commit, made into one
  edge for each distinct (definition that uses, thing used) and one for each
  (namespace, namespace it requires)."
  (:require [clj-kondo.core :as kondo]
            [clojure.java.shell :as sh]
            [clojure.pprint :as pp]
            [clojure.string :as str]
            [x1.b2.git :as g]))

(def scratch "/tmp/claude-0/s/224808294213/scratchpad/b2/kept-git")
(def shared "/tmp/claude-0/s/224808294213/scratchpad/shared")
(def out-dir "src/proposal/code-in-softland-2026-12-05/runs/relations")

(defn bring-out! []
  (sh/sh "rm" "-rf" scratch)
  (.mkdirs (java.io.File. scratch))
  (let [{:keys [exit err]}
        (sh/sh "bash" "-c" (str "git -C " g/repo " archive " g/subject " "
                                (str/join " " (conj g/kept-trees "deps.edn"))
                                " | tar -x -C " scratch))]
    (when-not (zero? exit) (throw (ex-info "archive failed" {:err err})))))

(defn rel [filename]
  (let [p (str (.getCanonicalPath (java.io.File. ^String filename)))]
    (subs p (inc (count scratch)))))

(defn outside-class [ns-sym]
  (let [s (str ns-sym)]
    (cond
      (= s "clojure.core") :clojure.core
      (str/starts-with? s "clojure.") :clojure-other
      (str/starts-with? s "com.rpl.") :rama
      (str/starts-with? s "softland.") :softland-outside-kept
      (= s "clj-kondo/unknown-namespace") :unresolved
      :else :other-library)))

(defn -main [& _]
  (bring-out!)
  (let [lint (vec (for [t g/kept-trees :let [f (java.io.File. (str scratch "/" t))] :when (.exists f)]
                    (.getPath f)))
        res (kondo/run! {:lint lint
                         :parallel true
                         :config {:output {:format :edn}
                                  :analysis {:var-definitions true :var-usages true
                                             :namespace-usages true :java-class-usages true}}})
        {:keys [var-definitions var-usages namespace-usages java-class-usages]} (:analysis res)
        clj-file? (fn [f] (re-find #"\.(clj|cljc|cljs)$" (str f)))
        defs (->> var-definitions
                  (filter (comp clj-file? :filename))
                  (map (fn [d] [[(:ns d) (:name d)] {:path (rel (:filename d)) :row (:row d)}]))
                  (reduce (fn [m [k v]] (if (contains? m k) m (assoc m k v))) {}))
        ns-files (->> var-definitions (filter (comp clj-file? :filename))
                      (map (fn [d] [(:ns d) (rel (:filename d))])) (into {}))
        ns-files (merge ns-files
                        (into {} (for [u namespace-usages] [(:from u) (rel (:filename u))])))
        use-edges (->> var-usages
                       (filter (comp clj-file? :filename))
                       (map (fn [u]
                              (let [fv (:from-var u)
                                    from (cond-> {:path (rel (:filename u)) :ns (:from u)}
                                           fv (assoc :var fv
                                                     :row (:row (get defs [(:from u) fv]))))
                                    to (merge {:ns (:to u) :name (:name u)}
                                              (get defs [(:to u) (:name u)]))]
                                [from to])))
                       frequencies
                       (map (fn [[[from to] c]] {:as :uses :from from :to to :count c}))
                       (sort-by (juxt (comp :path :from) (comp str :var :from) (comp str :ns :to) (comp str :name :to)))
                       vec)
        req-edges (->> namespace-usages
                       (filter (comp clj-file? :filename))
                       (map (fn [u]
                              {:as :requires
                               :from {:path (rel (:filename u)) :ns (:from u)}
                               :to (cond-> {:ns (:to u)}
                                     (ns-files (:to u)) (assoc :path (ns-files (:to u))))}))
                       distinct
                       (sort-by (juxt (comp :path :from) (comp str :ns :to)))
                       vec)
        inside? (fn [e] (boolean (get-in e [:to :path])))
        source? (fn [path] (g/kept-source? path))
        tally (fn [es] {:edges (count es) :uses (reduce + (map :count es))})
        by-where (fn [es] (into (sorted-map)
                                (for [[k xs] (group-by #(if (inside? %) :inside-kept (outside-class (get-in % [:to :ns]))) es)]
                                  [k (tally xs)])))
        java (->> java-class-usages (filter (comp clj-file? :filename)))
        top20 (->> use-edges
                   (filter #(and (inside? %) (source? (get-in % [:to :path])) (get-in % [:from :var])))
                   (group-by (juxt (comp :ns :to) (comp :name :to)))
                   (map (fn [[[n nm] es]]
                          {:ns n :name nm :path (get-in (first es) [:to :path])
                           :used-by-definitions (count (distinct (map (juxt (comp :ns :from) (comp :var :from)) es)))
                           :uses (reduce + (map :count es))}))
                   (sort-by (comp - :used-by-definitions))
                   (take 20) vec)
        summary {:commit g/subject
                 :clj-kondo "2025.06.05"
                 :findings-of-kondo (count (:findings res))
                 :var-definitions (count var-definitions)
                 :uses (tally use-edges)
                 :uses-at-top-level (tally (remove #(get-in % [:from :var]) use-edges))
                 :uses-by-where (by-where use-edges)
                 :uses-from-kept-source-by-where (by-where (filter #(source? (get-in % [:from :path])) use-edges))
                 :requires {:edges (count req-edges)
                            :inside-kept (count (filter inside? req-edges))}
                 :java-class-usages (count java)
                 :java-classes-distinct (count (distinct (map :class java)))
                 :top-20-most-used-definitions-of-kept-source top20}]
    (.mkdirs (java.io.File. out-dir))
    (.mkdirs (java.io.File. shared))
    (spit (str shared "/edges.edn")
          (with-out-str
            (println ";; cut C relations of \"kept\" at" g/subject "- made by x1.b2.relations (builder 2)")
            (println "[")
            (doseq [e (concat req-edges use-edges)] (prn e))
            (println "]")))
    (spit (str out-dir "/summary.edn") (with-out-str (pp/pprint summary)))
    (pp/pprint summary)
    (shutdown-agents)))

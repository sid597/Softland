(ns x1.b2.cutter-check
  "Runs x1.cut.clojure/parts on every Clojure and EDN file of the subject
  commit, read from git, and writes runs/cutter/."
  (:require [clojure.pprint :as pp]
            [clojure.string :as str]
            [softland.store.door.text :as text]
            [x1.b2.git :as g]
            [x1.cut.clojure :as cut]))

(def out-dir "src/proposal/code-in-softland-2026-12-05/runs/cutter")

(defn value-bytes [s] (alength (.getBytes ^String (text/text s) "UTF-8")))

(defn -main [& _]
  (let [paths (filter #(re-find g/clojure-ext %) (g/paths))
        rows (vec (for [p paths]
                    (let [b (g/file-bytes g/subject p)
                          t (String. ^bytes b "UTF-8")
                          utf8? (java.util.Arrays/equals ^bytes b (.getBytes t "UTF-8"))
                          ps (cut/parts t)
                          ps2 (cut/parts t)]
                      {:path p :bytes (alength ^bytes b) :utf8 utf8?
                       :parts ps :same-twice (= ps ps2)})))
        nil-rows (filter (comp nil? :parts) rows)
        all-parts (for [r rows, part (:parts r)] (assoc part :path (:path r)))
        forms (remove #(= :gap (:kind %)) all-parts)
        by-kind (into (sorted-map) (frequencies (map :kind forms)))
        no-name (filter (comp nil? :name) forms)
        weighed (map #(assoc % :value-bytes (value-bytes (:text %))) all-parts)
        largest (take 10 (sort-by (comp - :value-bytes) weighed))
        over (filter #(> (:value-bytes %) 65536) weighed)
        summary {:commit g/subject
                 :files (count rows)
                 :files-cut (count (remove (comp nil? :parts) rows))
                 :files-nil (mapv #(select-keys % [:path :bytes :utf8]) nil-rows)
                 :not-same-twice (mapv :path (remove :same-twice rows))
                 :parts (count all-parts)
                 :gaps (count (filter #(= :gap (:kind %)) all-parts))
                 :forms (count forms)
                 :forms-by-kind by-kind
                 :forms-no-name (count no-name)
                 :forms-no-name-by-kind (into (sorted-map) (frequencies (map :kind no-name)))
                 :parts-over-65536 (mapv #(select-keys % [:path :kind :name :row :value-bytes]) over)
                 :largest-parts (mapv #(select-keys % [:path :kind :name :row :value-bytes]) largest)}]
    (.mkdirs (java.io.File. out-dir))
    (spit (str out-dir "/summary.edn") (with-out-str (pp/pprint summary)))
    (pp/pprint (dissoc summary :forms-by-kind))
    (println "kinds:" (count by-kind))
    (shutdown-agents)))

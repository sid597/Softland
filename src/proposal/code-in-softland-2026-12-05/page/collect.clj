;; Turns the runs' EDN files that the page shows into one JSON file.
;; Run from the repository root:
;;   clojure -Sdeps '{:deps {org.clojure/data.json {:mvn/version "2.5.0"}}}' -M src/proposal/code-in-softland-2026-12-05/page/collect.clj
(require '[clojure.edn :as edn] '[clojure.data.json :as json] '[clojure.java.io :as io] '[clojure.walk :as walk])
(def here "src/proposal/code-in-softland-2026-12-05")
(defn read-edn [p]
  (let [f (io/file here p)]
    (when (.exists f)
      (edn/read-string {:default (fn [t v] (str v))} (slurp f)))))
(defn plain [x]
  (walk/postwalk (fn [v] (cond (uuid? v) (str v)
                               (keyword? v) (str v)
                               (map? v) (into {} (map (fn [[k w]] [(if (or (string? k) (keyword? k)) (if (keyword? k) (subs (str k) 1) k) (pr-str k)) w])) v)
                               (set? v) (vec v)
                               :else v)) x))
(let [one (read-edn "runs/pass-b/one-file.edn")
      out {:one-file one
           :pass-c-k (read-edn "runs/pass-c/arm-k-summary.edn")
           :pass-c-n (read-edn "runs/pass-c/arm-n-summary.edn")
           :pass-c-h (read-edn "runs/pass-c/arm-h-summary.edn")
           :sort-summary (read-edn "runs/pass-e/summary.edn")}]
  (spit (io/file here "page/collected.json") (json/write-str (plain out)))
  (println "one-file keys:" (keys one))
  (println "cut-b keys:" (keys (:cut-b one)))
  (println "cut-b first read:" (pr-str (first (:reads (:cut-b one)))))
  (println "k summary keys:" (keys (read-edn "runs/pass-c/arm-k-summary.edn"))))

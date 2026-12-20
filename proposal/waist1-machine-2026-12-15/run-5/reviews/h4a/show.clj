(require '[softland.store.step-conform :as sc] '[softland.compare.conform.text :as t] '[softland.compare.conform.l2 :as l2] '[softland.compare.conform.machine :as machine])
(defn show [seed acts nm]
  (let [hc (first (filter #(= nm (:name %)) (mapcat second (sc/sets seed acts))))
        [[hc] lean] (sc/ask [hc])
        r (sc/compare-history hc (get lean nm))]
    (doseq [l (t/case-lines hc)] (println l))
    (doseq [s (:steps r)] (println (:n s) "lean" (:lean s) "build" (:build s) (:shapes s) (:notes s)))
    (println (dissoc (:first r) :record-before :thing :act))))
(let [[seed acts & nms] *command-line-args*] (doseq [n nms] (show (parse-long seed) (parse-long acts) n)))
(shutdown-agents)

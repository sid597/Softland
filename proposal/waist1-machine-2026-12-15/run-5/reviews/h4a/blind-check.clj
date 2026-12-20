;; Is the harness blind to a digest that leaves something out? The store and
;; the harness both make their digests by `digest/content-hex`; here it drops
;; the value of every row, so two acts that say different things read alike.
(require '[softland.store.door.digest :as digest] 'softland.store.step-conform)
(alter-var-root #'digest/content-hex
                (fn [f] (fn [x] (f (update x :facts (fn [fs] (mapv #(if (contains? % :v) (assoc % :v 0) %) fs)))))))
(apply softland.store.step-conform/-main *command-line-args*)

(ns pin-check
  "H4m: whether the pin of edition 1 moved only by what a change adds. The
  digest of the fixture is made again with `drop?` taken out of every table;
  it must be the digest the fixture keeps."
  (:require [softland.store.pins-proof :as pins]
            [softland.store.gate.rules :as rules]
            [softland.store.hand :as hand]))

(defn check [label drop?]
  (let [kept (#'pins/fixture 1)
        as-built hand/tables-of
        now (pins/digest-of rules/editions kept)
        without (with-redefs [hand/tables-of (fn [r] (into {} (for [[t m] (as-built r)] [t (into {} (remove (fn [[k _]] (drop? k)) m))])))]
                  (pins/digest-of rules/editions kept))]
    (println label)
    (println "  the fixture keeps" (:digest kept))
    (println "  as built now     " now)
    (println "  with it taken out" without (if (= without (:digest kept)) "= the pin: nothing else moved" "!= the pin"))))

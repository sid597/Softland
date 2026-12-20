(ns rh2-pure-attack2
  (:require [softland.store.door.ids :as ids]
            [softland.store.gate.join :as join]
            [softland.store.gate.rules :as rules]
            [softland.store.gate.seam :as seam]
            [softland.store.hand :as hand]
            [softland.store.record.in-memory :as mem]
            [softland.store.record.keys :as keys]))

(def base-gate (rules/gate rules/editions-name true))
(def lanes-gate (rules/gate rules/editions-name false))

(defn run-sends [rec gate sends]
  (reduce (fn [[r outs] s]
            (let [th (hand/stamped s {:time (count outs) :base (mem/copy-whole-to r)})
                  res (seam/step r gate th)]
              [(:record res) (conj outs res)]))
          [rec []] sends))

(defn fresh-base []
  (let [[rec outs] (run-sends mem/empty-record base-gate
                              (concat hand/first-acts
                                      (mapcat #(hand/her (hand/came-in %)) [2 3])
                                      (hand/her (:record (hand/agent-of 2)))))]
    (assert (every? #(= [:judged :taken] (:answer %)) outs))
    rec))

(defn attack-5-makers-dead-lend-lockout []
  (println "\n=== ATTACK 5 (fixed place): [:policy [:makers agent]] dead-lend leak -> permanent lockout at 256 ===")
  (let [base0 (fresh-base)
        p2 (hand/person 2)
        ag2 (:agent (hand/agent-of 2))
        [base1 res]
        (reduce (fn [[r cnt] i]
                  (let [mk (hand/by 1 (hand/act hand/first-owner hand/base [:mk i] [:person p2]
                                                {:stands-on [hand/base-own]
                                                 :facts [{:softland.store/right-to-make-lanes {:holder p2}}]}))
                        [r1 [res1]] (run-sends r base-gate (hand/her mk))]
                    (if (not= [:judged :taken] (:answer res1))
                      (reduced [r {:stopped-at i :step :mk :ans (:answer res1) :notes (:notes res1)}])
                      (let [mk-id (hand/item mk 0)
                            ld (hand/by 2 (hand/act p2 hand/base [:ld i] [:person p2]
                                                    {:stands-on [mk-id]
                                                     :facts [{:softland.store/right-to-make-lanes {:holder ag2 :from mk-id}}]}))
                            end-mk (hand/by 1 (hand/act hand/first-owner hand/base [:emk i] [:person p2]
                                                        {:stands-on [hand/base-own] :ends [mk-id]}))
                            [r2 [res2 res3]] (run-sends r1 base-gate (hand/her ld end-mk))]
                        (if (and (= [:judged :taken] (:answer res2)) (= [:judged :taken] (:answer res3)))
                          [r2 (inc cnt)]
                          (reduced [r2 {:stopped-at i :step :ld-or-end :ans [(:answer res2) (:answer res3)] :notes [(:notes res2) (:notes res3)]}]))))))
                [base0 0] (range 257))
        stored-ag (mem/entry base1 hand/base [:policy [:makers ag2]])
        stored-p2 (mem/entry base1 hand/base [:policy [:makers p2]])]
    (println "  result:" res)
    (println "  stored [:policy [:makers p2]] count:" (count stored-p2) "(live)")
    (println "  stored [:policy [:makers ag2]] count:" (count stored-ag) "(ALL DEAD!)")
    (when (and (map? res) (= :a-list-of-the-policy-over-its-ceiling (:why (first (:notes res)))))
      (println "  >>> BREAK CONFIRMED: Agent ag2 has 0 live maker rights, yet [:policy [:makers ag2]] holds 256 dead lends and permanently locks ag2 out on cycle 256!"))))

(defn attack-6b-folds-flip-after-taken []
  (println "\n=== ATTACK 6b: Lawful act judged :taken, then flipped to [:refused :code] in :folds ===")
  (let [base0 (fresh-base)
        l (hand/lane 2 :atk6b)
        A hand/part-a
        p2 (:who l)
        r0 (assoc mem/empty-record :copy (:copy base0))
        [r1 [m-res]] (run-sends r0 lanes-gate (hand/her (:make l)))
        _ (assert (= [:judged :taken] (:answer m-res)))
        ;; Put 40 cells in part A, each with 210 distinct writers in :held (total 8,400 distinct writers!)
        ;; Each cell has a latest row ID so p2 can replace all 40 cells in ONE act (only 40 facts!).
        cell-puts (for [c (range 40)]
                    (let [row-id (hand/uuid-of [:old-row c])
                          held (into {} (for [w (range 210)] [(keyword (str "person.u" (+ (* c 210) w))) 1]))]
                      [:entry (:lane l) [:cell A [(hand/uuid-of [:e c]) :k]] {:latest row-id :held held}]))
        r2 (mem/apply-puts r1 cell-puts)
        ;; p2 sends ONE lawful act replacing those 40 cells (40 facts, 1 stands-on!)
        rep-act (hand/act p2 (:lane l) :rep-40 A
                          {:stands-on [(:own l)]
                           :facts (mapv (fn [c] (hand/row [:e c] :k "new" {:replaces (hand/uuid-of [:old-row c])})) (range 40))})
        [_ [res]] (run-sends r2 lanes-gate (hand/her rep-act))]
    (println "  40-cell replacing act answer:" (:answer res) "notes:" (select-keys (:notes res) [:why :reads :rounds]))
    (when (= :reads-over-a-ceiling (:why (:notes res)))
      (println "  >>> BREAK CONFIRMED: Lawful 40-row act passed :judge as :taken, then flipped to [:refused :code] :reads-over-a-ceiling inside :folds!"))))

(defn attack-7-keys-edge-cases []
  (println "\n=== ATTACK 7: keys.clj edge cases ===")
  (let [l (hand/uuid-of :l1)
        samples [[:cell [:part l] ["a b" :k]]
                 [:cell [:part l] ["a" "b"]]
                 [:cell [:part l] ["a\nb" :k]]
                 [:cell [:part l] [:a :b]]
                 [:form (hand/uuid-of :a1)]
                 [:started (hand/uuid-of :a1)]
                 [:policy [:ways]]
                 [:policy [:agent :agent.1]]
                 [:clock :person.1 :here]]
        ks (mapv #(keys/under-lane l %) samples)]
    (println "  all under-lane distinct?" (apply distinct? ks))
    (println "  Long vs Int equal?" (= (keys/under-lane l [:cell [:part l] [(long 1) :k]])
                                     (keys/under-lane l [:cell [:part l] [(int 1) :k]])))
    (println "  stray-key vs under-lane distinct?" (not (some #(= (keys/stray-key :no-lane) %) ks)))))

(defn -main [& _]
  (attack-5-makers-dead-lend-lockout)
  (attack-6b-folds-flip-after-taken)
  (attack-7-keys-edge-cases)
  (shutdown-agents))

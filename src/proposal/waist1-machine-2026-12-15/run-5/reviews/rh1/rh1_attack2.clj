(ns rh1-attack2
  (:require [softland.store.door.digest :as digest]
            [softland.store.door.ids :as ids]
            [softland.store.gate.join :as join]
            [softland.store.gate.seam :as seam]
            [softland.store.record.in-memory :as mem]
            [softland.store.seam-proof :as sp]
            [rh1-attack :as a]))

(defn run-followups []
  (println "\n=== FOLLOW-UP 4a-2: Narrowing #1 to :exact D, then Narrowing #2 to :part P -> WIPES :exact D! ===")
  (let [rec0 (sp/first-state nil)
        row-D (a/mk-thing {:who a/p2 :lane sp/lane :pick :rD :place sp/part :verifier sp/way :stands-on [sp/g2]
                           :facts [{:e (a/u :e1) :k :k1 :v "allowed-D"}]})
        row-EVIL (a/mk-thing {:who a/p2 :lane sp/lane :pick :rEvil :place sp/part :verifier sp/way :stands-on [sp/g2]
                              :facts [{:e (a/u :e9) :k :k9 :v "FORBIDDEN-ACT"}]})
        hex-D (digest/content-hex row-D)
        ;; Narrowing 1: restrict g2 to ONLY exact act D!
        n1 (a/mk-thing {:who a/p1 :lane sp/lane :pick :n1 :place sp/part :verifier sp/way :stands-on [sp/o1]
                        :facts [{:softland.store/narrowing {:of sp/g2 :to {:covers [:exact (second sp/part) hex-D] :see false :write true :give false}}}]})
        ;; Narrowing 2: another narrowing on g2 (e.g. holder p2 herself narrows g2 to part-wide {:see false :write true}!)
        ;; Law 26: a holder may narrow her own permission — and a later narrowing MUST NEVER widen an earlier narrowing!
        n2-by-p2 (a/mk-thing {:who a/p2 :lane sp/lane :pick :n2 :place sp/part :verifier sp/way :stands-on []
                              :facts [{:softland.store/narrowing {:of sp/g2 :to {:covers sp/part :see false :write true :give false}}}]})
        row-D-2 (a/mk-thing {:who a/p2 :lane sp/lane :pick :rD2 :place sp/part :verifier sp/way :stands-on [sp/g2]
                             :facts [{:e (a/u :e1) :k :k1 :v "allowed-D"}]})
        [rec1 ans] (a/step-all rec0 sp/gate [n1 n2-by-p2 row-EVIL row-D row-D-2])]
    (println "  [n1(p1->exact D), n2(p2->part-wide), p2 writes EVIL!, p2 writes D #1, p2 writes D #2]:")
    (println "  answers:" (mapv :answer ans))
    (println "  stored [:narrowed g2]:" (mem/entry rec1 sp/lane [:narrowed sp/g2]))
    (println "  g2 ended after D #1 & D #2?:" (some? (mem/entry rec1 sp/lane [:ended sp/g2]))))

  (println "\n=== FOLLOW-UP 4a-3: Two narrowings to TWO DIFFERENT exact acts D1 and D2 -> should leave NO rights, instead allows D2! ===")
  (let [rec0 (sp/first-state nil)
        row-D1 (a/mk-thing {:who a/p2 :lane sp/lane :pick :rD1 :place sp/part :verifier sp/way :stands-on [sp/g2]
                            :facts [{:e (a/u :e1) :k :k1 :v "D1"}]})
        row-D2 (a/mk-thing {:who a/p2 :lane sp/lane :pick :rD2 :place sp/part :verifier sp/way :stands-on [sp/g2]
                            :facts [{:e (a/u :e2) :k :k2 :v "D2"}]})
        hex-D1 (digest/content-hex row-D1)
        hex-D2 (digest/content-hex row-D2)
        n1 (a/mk-thing {:who a/p1 :lane sp/lane :pick :nd1 :place sp/part :verifier sp/way :stands-on [sp/o1]
                        :facts [{:softland.store/narrowing {:of sp/g2 :to {:covers [:exact (second sp/part) hex-D1] :see false :write true :give false}}}]})
        ;; Now p2 (the holder!) narrows g2 to D2 (HER OWN CHOSEN EXACT ACT!)
        n2 (a/mk-thing {:who a/p2 :lane sp/lane :pick :nd2 :place sp/part :verifier sp/way :stands-on []
                        :facts [{:softland.store/narrowing {:of sp/g2 :to {:covers [:exact (second sp/part) hex-D2] :see false :write true :give false}}}]})
        [_ ans] (a/step-all rec0 sp/gate [n1 n2 row-D2])]
    (println "  p1 narrows g2 to D1, then p2 narrows g2 to D2, then p2 writes D2!:" (mapv :answer ans)))

  (println "\n=== FOLLOW-UP 5a-2: 31 lawful owner-state updates PERMANENTLY BRICK ENTIRE LANE (and BASE)! ===")
  (let [rec0 (sp/timed-state) ; T=3, p1 w=2, p2 w=2 (lawful!)
        [rec-after cur-s ok-count first-fail]
        (loop [rec rec0 cur sp/state i 1]
          (if (> i 35)
            [rec cur (dec i) nil]
            (let [facts [{:softland.store/owner-state (assoc sp/timed :timer i)}]
                  os-shape (sp/fixed-act a/p1 [:os i] (+ 10 (* 3 i)) [] facts)
                  v1 (sp/fixed-act a/p1 [:v1 i] (+ 8 (* 3 i)) [sp/o1]
                                   [{:softland.store/voice {:agrees-to (digest/content-hex os-shape) :under cur}}])
                  v2 (sp/fixed-act a/p2 [:v2 i] (+ 9 (* 3 i)) [sp/o2]
                                   [{:softland.store/voice {:agrees-to (digest/content-hex os-shape) :under cur}}])
                  rv1 (seam/step rec sp/gate v1)
                  rv2 (seam/step (:record rv1) sp/gate v2)]
              (if (or (not= [:judged :taken] (:answer rv1)) (not= [:judged :taken] (:answer rv2)))
                [(:record rv2) cur (dec i) {:at i :step :voice :v1 (:answer rv1) :n1 (:notes rv1) :v2 (:answer rv2) :n2 (:notes rv2)}]
                (let [a-os (sp/fixed-act a/p1 [:os i] (+ 10 (* 3 i))
                                         [cur (ids/item-id (:act-id v1) 0) (ids/item-id (:act-id v2) 0)] facts)
                      ra (seam/step (:record rv2) sp/gate a-os)]
                  (if (not= [:judged :taken] (:answer ra))
                    [(:record ra) cur (dec i) {:at i :step :owner-act :answer (:answer ra) :notes (:notes ra)}]
                    (recur (:record ra) (ids/item-id (:act-id a-os) 0) (inc i))))))))
        here-p1 (seam/step rec-after sp/gate (sp/here a/p1 sp/o1 999))
        here-p2 (seam/step rec-after sp/gate (sp/here a/p2 sp/o2 999))
        row-p1 (seam/step rec-after sp/gate (a/mk-thing {:who a/p1 :lane sp/lane :pick :row-after :place sp/part :verifier sp/way
                                                        :stands-on [sp/o1] :facts [{:e (a/u :e) :k :a :v 1}]}))]
    (println "  lawful owner-state updates succeeded before brick:" ok-count)
    (println "  first failure:" first-fail)
    (println "  p1 'I am here' after brick:" (:answer here-p1) (:notes here-p1))
    (println "  p2 'I am here' after brick:" (:answer here-p2) (:notes here-p2))
    (println "  p1 row write in a part after brick:" (:answer row-p1) (:notes row-p1)))

  (println "\n=== FOLLOW-UP 5d-2: 31 :replaces writes by p1 on one cell -> p2's :replaces hits 32-round ceiling! ===")
  (let [rec0 (sp/first-state nil)
        r0 (a/mk-thing {:who a/p1 :lane sp/lane :pick [:p1r 0] :place sp/part :verifier sp/way :stands-on [sp/o1]
                        :facts [{:e (a/u :c1) :k :k :v 0}]})
        rec1 (:record (seam/step rec0 sp/gate r0))
        [rec-chain last-id depth]
        (loop [rec rec1 prev (ids/item-id (:act-id r0) 0) i 1]
          (if (> i 33)
            [rec prev (dec i)]
            (let [th (a/mk-thing {:who a/p1 :lane sp/lane :pick [:p1r i] :place sp/part :verifier sp/way :stands-on [sp/o1]
                                  :facts [{:e (a/u :c1) :k :k :v i :replaces prev}]})
                  r (seam/step rec sp/gate th)]
              (if (= [:judged :taken] (:answer r))
                (recur (:record r) (ids/item-id (:act-id th) 0) (inc i))
                [rec prev (dec i)]))))
        ;; Now p2 (who has 0 counted items in part!) tries a single valid :replaces write on that cell!
        p2-rep (a/mk-thing {:who a/p2 :lane sp/lane :pick :p2rep :place sp/part :verifier sp/way :stands-on [sp/g2]
                            :facts [{:e (a/u :c1) :k :k :v 999 :replaces last-id}]})
        r-p2 (seam/step rec-chain sp/gate p2-rep)]
    (println "  p1 replaced cell" depth "times; now p2 (0 prior writes!) tries 1 :replaces write:"
             (:answer r-p2) (:notes r-p2)))

  (println "\n=== FOLLOW-UP 5b-2: Agent bricks OWNER p1 from part P permanently! ===")
  (let [rec0 (sp/first-state nil)
        ag-pk (a/u :ag-p1)
        ag (ids/party :agent (ids/agent-id a/p1 ag-pk))
        rec1 (mem/apply-puts rec0 [[:copy [:agent ag] 0 [[a/p1 (a/u :rec-ag)]]]])
        lend-ag (a/mk-thing {:who a/p1 :lane sp/lane :pick :lag :place sp/part :verifier sp/way :stands-on [sp/o1]
                             :facts [{:softland.store/lent {:holder ag :covers sp/part :see true :write true :give false :from sp/o1}}]})
        l-id (ids/item-id (:act-id lend-ag) 0)
        rec2 (:record (seam/step rec1 sp/gate lend-ag))
        ;; Agent writes 197 rows in part (counted to p1!)
        rec3 (reduce (fn [r i]
                       (let [th (a/mk-thing {:who ag :lane sp/lane :pick [:agw i] :place sp/part :verifier sp/way :stands-on [l-id]
                                             :facts [{:e (a/u [:ae i]) :k :k :v i}]})]
                         (:record (seam/step r sp/gate th))))
                     rec2 (range 197))
        ;; Now OWNER p1 tries to END ag's lend l-id (level 0!) in part!
        p1-revoke (a/mk-thing {:who a/p1 :lane sp/lane :pick :revoke-ag :place sp/part :verifier sp/way :stands-on [sp/o1]
                               :ends [l-id]})
        r-rev (seam/step rec3 sp/gate p1-revoke)]
    (println "  After p1's agent writes 197 rows in part, OWNER p1 tries to revoke agent's lend:"
             (:answer r-rev) (:notes r-rev)))

  (println "\n=== FOLLOW-UP 2f: :piece-not-of-its-name with valid T voices on real deployed base ===")
  (let [{:keys [rec gate k1 o1 s1 w1]} (a/deploy-base)
        bad-cap (a/mk-thing {:who a/p1 :lane ids/base-lane :pick :badcap :place [:policy] :verifier w1
                             :facts [{:softland.store/piece {:piece :cap :value "not-a-map"}}]})
        v (a/mk-thing {:who a/p1 :lane ids/base-lane :pick :vbc :place [:fixed-path] :verifier w1
                       :stands-on [o1] :sig-p a/p1 :sig-n 1 :sig-key-id k1
                       :facts [{:softland.store/voice {:agrees-to (digest/content-hex bad-cap) :under s1}}]})
        bad-cap-full (a/mk-thing {:who a/p1 :lane ids/base-lane :pick :badcap :place [:policy] :verifier w1
                                  :stands-on [s1 (ids/item-id (:act-id v) 0)] :sig-p a/p1 :sig-n 1 :sig-key-id k1
                                  :facts [{:softland.store/piece {:piece :cap :value "not-a-map"}}]})
        [rec2 ans] (a/step-all rec gate [v bad-cap-full])]
    (println "  [voice, broken :piece :cap 'not-a-map']:" (mapv :answer ans)
             "voice consumed?" (some? (mem/entry rec2 ids/base-lane [:ended (ids/item-id (:act-id v) 0)]))))

  (println "\n=== FOLLOW-UP 4h: Valid :pace-of-making-lanes & :door-distances in base -> never written to :policy / :copy! ===")
  (let [{:keys [rec gate k1 o1 s1 w1]} (a/deploy-base)
        pace (a/mk-thing {:who a/p1 :lane ids/base-lane :pick :pace :place [:policy] :verifier w1
                          :facts [{:softland.store/piece {:piece :pace-of-making-lanes :value {:at-most 5 :per-ms 1000}}}
                                  {:softland.store/piece {:piece :door-distances :value {:time-behind-ms 100 :time-ahead-ms 100 :base-points-behind 2}}}]})
        v (a/mk-thing {:who a/p1 :lane ids/base-lane :pick :vpace :place [:fixed-path] :verifier w1
                       :stands-on [o1] :sig-p a/p1 :sig-n 1 :sig-key-id k1
                       :facts [{:softland.store/voice {:agrees-to (digest/content-hex pace) :under s1}}]})
        pace-full (assoc pace :stands-on [s1 (ids/item-id (:act-id v) 0)]
                         :signature {:key k1 :bytes (a/sign-bytes a/p1 1 (assoc pace :stands-on [s1 (ids/item-id (:act-id v) 0)]))})
        ;; wait: sign-bytes needs exact thing with stands-on; rebuild via mk-thing:
        pace-full (a/mk-thing {:who a/p1 :lane ids/base-lane :pick :pace :place [:policy] :verifier w1
                               :stands-on [s1 (ids/item-id (:act-id v) 0)] :sig-p a/p1 :sig-n 1 :sig-key-id k1
                               :facts [{:softland.store/piece {:piece :pace-of-making-lanes :value {:at-most 5 :per-ms 1000}}}
                                       {:softland.store/piece {:piece :door-distances :value {:time-behind-ms 100 :time-ahead-ms 100 :base-points-behind 2}}}]})
        [rec2 ans] (a/step-all rec gate [v pace-full])]
    (println "  [voice, pace+distances]:" (mapv :answer ans)
             "copy puts:" (filter #(= :copy (first %)) (:puts (second ans)))))

  (println "\n=== FOLLOW-UP 3d-2: 2-start [owner-state, i-am-here] removal-by-silence IN A CLOSED LANE! ===")
  (let [rec0 (sp/timed-state)
        c1 (sp/challenge 5)
        ;; Close the lane first (T=3: p1 w=2 + p2 w=2 -> need both voices; actually close at t=1 BEFORE challenge at t=5!)
        cl-shape (sp/fixed-act a/p1 :cl 1 [] [] [sp/open-id])
        vc1 (sp/fixed-act a/p1 :vc1 1 [sp/o1] [{:softland.store/voice {:agrees-to (digest/content-hex cl-shape) :under sp/state}}])
        vc2 (sp/fixed-act a/p2 :vc2 1 [sp/o2] [{:softland.store/voice {:agrees-to (digest/content-hex cl-shape) :under sp/state}}])
        cl (sp/fixed-act a/p1 :cl 1 [(ids/item-id (:act-id vc1) 0) (ids/item-id (:act-id vc2) 0)] [] [sp/open-id])
        ;; Now closed! Challenge p2 at t=5, then at t=16 remove p2 with [owner-state, i-am-here]
        facts-2 [{:softland.store/owner-state (assoc sp/timed :seats [(first (:seats sp/timed))] :T 2)}
                 {:softland.store/i-am-here {}}]
        act-shape (sp/fixed-act a/p1 :rem-cl-2s 16 [] facts-2 [sp/o2])
        v1 (sp/fixed-act a/p1 :v-cl-2s 15 [sp/o1] [{:softland.store/voice {:agrees-to (digest/content-hex act-shape) :under sp/state}}])
        a2 (sp/fixed-act a/p1 :rem-cl-2s 16 [sp/state sp/o1 (ids/item-id (:act-id v1) 0)] facts-2 [sp/o2])
        [_ ans] (a/step-all rec0 sp/gate [vc1 vc2 cl c1 v1 a2])]
    (println "  [vc1, vc2, close, challenge(5), voice(15), 2-start removal(16) in CLOSED lane]:" (mapv :answer ans))))

(defn -main [& _]
  (run-followups)
  (shutdown-agents))

(ns rh1-attack
  (:require [softland.store.act :as act]
            [softland.store.door.declaration :as decl]
            [softland.store.door.digest :as digest]
            [softland.store.door.ids :as ids]
            [softland.store.door.signature :as signature]
            [softland.store.gate.join :as join]
            [softland.store.gate.seam :as seam]
            [softland.store.record.in-memory :as mem]
            [softland.store.seam-proof :as sp])
  (:import [java.security KeyPairGenerator SecureRandom Signature]
           [java.security.spec NamedParameterSpec]
           [java.util UUID]))

(defn u [x] (UUID/nameUUIDFromBytes (.getBytes (pr-str x) "UTF-8")))

(def kps (atom {}))
(defn kp [p n]
  (or (get @kps [p n])
      (let [rnd (doto (SecureRandom/getInstance "SHA1PRNG") (.setSeed (.getBytes (pr-str [:kp p n]) "UTF-8")))
            kpg (doto (KeyPairGenerator/getInstance "Ed25519") (.initialize (NamedParameterSpec. "Ed25519") rnd))
            pair (.generateKeyPair kpg)]
        (swap! kps assoc [p n] pair)
        pair)))
(defn pub [p n] (signature/public-hex (.getPublic (kp p n))))
(defn sign-bytes [p n th]
  (let [s (doto (Signature/getInstance "Ed25519") (.initSign (.getPrivate (kp p n))) (.update ^bytes (digest/digest th)))]
    (apply str (map #(format "%02x" (bit-and % 0xff)) (.sign s)))))

(def editions (into {} (for [e (range 1 8)] [e join/edition])))
(def p1 :person.1)
(def p2 :person.2)
(def p3 :person.3)
(def part1 [:part (u :part1)])
(def part2 [:part (u :part2)])

(defn mk-thing [{:keys [who lane pick place stands-on facts ends time base-point rules-edition verifier sig-p sig-n sig-key-id act-id-override]
                 :or {time 1 base-point 0 rules-edition 1 stands-on [] facts [] ends []}}]
  (let [pk (if (uuid? pick) pick (u [:pick pick]))
        aid (or act-id-override (ids/act-id who lane pk))
        base {:version 1 :who who :lane lane :pick pk :place place
              :stands-on (vec stands-on) :facts (vec facts) :ends (vec ends)
              :act-id aid :door-time time :rules-edition rules-edition :base-point base-point
              :signed-in {:who who :verifier verifier :at 0}}]
    (if sig-key-id
      (assoc base :signature {:key sig-key-id :bytes (sign-bytes sig-p sig-n base)})
      base)))

(defn step-all [rec gate things]
  (reduce (fn [[r ans] th]
            (let [res (seam/step r gate th)]
              [(:record res) (conj ans (select-keys res [:answer :notes :puts]))]))
          [rec []] things))

(defn deploy-base []
  ;; Full base deploy from empty record: k1 -> firstSeat -> voice(w1) -> w1
  (let [base-gate {:lane ids/base-lane :base? true :editions editions}
        a1 (mk-thing {:who p1 :lane ids/base-lane :pick :b1 :place [:person p1] :verifier :deploy
                      :facts [{:softland.store/key {:scheme :ed25519 :public (pub p1 1)}}]})
        k1 (ids/item-id (:act-id a1) 0)
        a2-pre (mk-thing {:who p1 :lane ids/base-lane :pick :b2 :place [:fixed-path] :verifier :deploy})
        o1 (ids/item-id (:act-id a2-pre) 0)
        s1 (ids/item-id (:act-id a2-pre) 1)
        a2 (mk-thing {:who p1 :lane ids/base-lane :pick :b2 :place [:fixed-path] :verifier :deploy
                      :sig-p p1 :sig-n 1 :sig-key-id k1
                      :facts [{:softland.store/ownership {:person p1}}
                              {:softland.store/owner-state {:seats [{:ownership o1 :person p1 :weight 1}]
                                                            :T 1 :counting :weights :signatures true
                                                            :voice {:dies-with-state true :taken-back true :lent false}
                                                            :stops-clock :any-taken-act-on-the-fixed-path}}]})
        a4-shape (mk-thing {:who p1 :lane ids/base-lane :pick :b4 :place [:policy] :verifier :deploy
                            :facts [{:softland.store/piece {:piece :sign-in-way :value :way1}}]})
        a3 (mk-thing {:who p1 :lane ids/base-lane :pick :b3 :place [:fixed-path] :verifier :deploy
                      :stands-on [o1] :sig-p p1 :sig-n 1 :sig-key-id k1
                      :facts [{:softland.store/voice {:agrees-to (digest/content-hex a4-shape) :under s1}}]})
        v1 (ids/item-id (:act-id a3) 0)
        a4 (mk-thing {:who p1 :lane ids/base-lane :pick :b4 :place [:policy] :verifier :deploy
                      :stands-on [s1 v1] :sig-p p1 :sig-n 1 :sig-key-id k1
                      :facts [{:softland.store/piece {:piece :sign-in-way :value :way1}}]})
        w1 (ids/item-id (:act-id a4) 0)
        [rec ans] (step-all mem/empty-record base-gate [a1 a2 a3 a4])]
    {:rec rec :gate base-gate :ans (mapv :answer ans) :k1 k1 :o1 o1 :s1 s1 :w1 w1 :a1 a1 :a2 a2}))

(defn attack-1 []
  (println "\n=== SURFACE 1: :deploy lock (Law 23) & lane/base identity ===")
  (let [{:keys [rec gate ans k1 o1 s1 w1 a1 a2]} (deploy-base)]
    (println "1.0 deploy sequence (k1, firstSeat, voice, way1):" ans)
    ;; 1a: end way1, then try to re-open :deploy
    (let [end-shape (mk-thing {:who p1 :lane ids/base-lane :pick :endw :place [:policy] :verifier w1 :ends [w1]})
          v-end (mk-thing {:who p1 :lane ids/base-lane :pick :vend :place [:fixed-path] :verifier w1
                           :stands-on [o1] :sig-p p1 :sig-n 1 :sig-key-id k1
                           :facts [{:softland.store/voice {:agrees-to (digest/content-hex end-shape) :under s1}}]})
          end-w1 (mk-thing {:who p1 :lane ids/base-lane :pick :endw :place [:policy] :verifier w1
                            :stands-on [s1 (ids/item-id (:act-id v-end) 0)] :sig-p p1 :sig-n 1 :sig-key-id k1
                            :ends [w1]})
          try-deploy (mk-thing {:who p1 :lane ids/base-lane :pick :reopen :place [:fixed-path] :verifier :deploy
                                :stands-on [o1] :sig-p p1 :sig-n 1 :sig-key-id k1
                                :facts [{:softland.store/i-am-here {}}]})
          [rec2 ans2] (step-all rec gate [v-end end-w1 try-deploy])]
      (println "1a end way1 + try :deploy after all ways ended:" (mapv :answer ans2)
               "ways-now:" (mem/entry rec2 ids/base-lane [:policy [:ways]])
               "ways-ever:" (mem/entry rec2 ids/base-lane [:ways-ever])))
    ;; 1b: non-first-owner uses :deploy while deploy is open (after k1, before way1)
    (let [rec-open (:record (seam/step mem/empty-record gate a1))
          p2-key (mk-thing {:who p2 :lane ids/base-lane :pick :p2k :place [:person p2] :verifier :deploy
                            :facts [{:softland.store/key {:scheme :ed25519 :public (pub p2 1)}}]})
          r-p2 (seam/step rec-open gate p2-key)]
      (println "1b p2 uses :deploy while lock open (after p1 k1):" (:answer r-p2)))
    ;; 1c: :deploy in non-base lane
    (let [rec-lane (sp/first-state nil)
          th (assoc (sp/row-act 99) :signed-in {:who p2 :verifier :deploy :at 0})
          r-lane (seam/step rec-lane sp/gate th)]
      (println "1c :deploy in non-base lane:" (:answer r-lane)))
    ;; 1d: replay base's first key/seat acts (same pick and different pick)
    (let [r-same-k1 (seam/step rec gate a1)
          r-same-s1 (seam/step rec gate a2)
          a1-newpick (mk-thing {:who p1 :lane ids/base-lane :pick :b1-new :place [:person p1] :verifier :deploy
                                :facts [{:softland.store/key {:scheme :ed25519 :public (pub p1 2)}}]})
          rec-before-way (:record (seam/step (:record (seam/step mem/empty-record gate a1)) gate a2))
          r-new-k1-open (seam/step rec-before-way gate a1-newpick)
          a2-newpick-pre (mk-thing {:who p1 :lane ids/base-lane :pick :b2-new :place [:fixed-path] :verifier :deploy})
          o1b (ids/item-id (:act-id a2-newpick-pre) 0)
          a2-newpick (mk-thing {:who p1 :lane ids/base-lane :pick :b2-new :place [:fixed-path] :verifier :deploy
                                :sig-p p1 :sig-n 1 :sig-key-id k1
                                :facts [{:softland.store/ownership {:person p1}}
                                        {:softland.store/owner-state {:seats [{:ownership o1b :person p1 :weight 1}]
                                                                      :T 1 :counting :weights :signatures true
                                                                      :voice {:dies-with-state true :taken-back true :lent false}
                                                                      :stops-clock :any-taken-act-on-the-fixed-path}}]})
          r-new-s1-open (seam/step rec-before-way gate a2-newpick)]
      (println "1d replay k1 (same pick):" (:answer r-same-k1)
               "| replay firstSeat (same pick):" (:answer r-same-s1)
               "| 2nd unsigned key while open:" (:answer r-new-k1-open)
               "| 2nd firstSeat while open:" (:answer r-new-s1-open)))
    ;; 1e: CROSS-LANE REPLAY! Valid act built for lane-M fed into gate for lane-L!
    (let [lane-M (u :lane-M)
          th-for-M (mk-thing {:who p2 :lane lane-M :pick :cross1 :place sp/part :verifier sp/way
                              :stands-on [sp/g2] :facts [{:e (u :e) :k :title :v "stolen-to-L"}]})
          r-cross (seam/step (sp/first-state nil) sp/gate th-for-M)
          ;; And making act for lane-M initializing an UNRELATED lane-L!
          pick-m (u :pick-m)
          lane-M-id (ids/lane-id p3 pick-m)
          lane-L-id (u :totally-different-lane-L)
          mk-for-M (mk-thing {:who p3 :lane lane-M-id :pick pick-m :place [:fixed-path] :verifier sp/way
                              :facts [{:softland.store/open {}}
                                      {:softland.store/ownership {:person p3}}
                                      {:softland.store/owner-state
                                       {:seats [{:ownership (ids/item-id (ids/act-id p3 lane-M-id pick-m) 1)
                                                 :person p3 :weight 1}]
                                        :T 1 :counting :weights :signatures false
                                        :voice {:dies-with-state true :taken-back true :lent false}
                                        :stops-clock :any-taken-act-on-the-fixed-path}}]})
          r-cross-make (seam/step (sp/empty-lane lane-L-id) {:lane lane-L-id :base? false :editions editions} mk-for-M)
          ;; And base act with :lane = lane-M (not base-lane!) on :fixed-path with :deploy!
          rec-before-way (:record (seam/step (:record (seam/step mem/empty-record gate a1)) gate a2))
          th-base-wrong-lane (mk-thing {:who p1 :lane lane-M :pick :wrong-base :place [:fixed-path] :verifier :deploy
                                        :stands-on [o1] :sig-p p1 :sig-n 1 :sig-key-id k1
                                        :facts [{:softland.store/i-am-here {}}]})
          r-base-wrong-lane (seam/step rec-before-way gate th-base-wrong-lane)]
      (println "1e BREAK cross-lane act for lane-M accepted by gate for lane-L:" (:answer r-cross)
               "arrived :lane=" (:lane th-for-M) "gate :lane=" (:lane sp/gate))
      (println "1e BREAK making act for lane-M initializes unrelated lane-L:" (:answer r-cross-make)
               "arrived :lane=" lane-M-id "gate :lane=" lane-L-id)
      (println "1e BREAK non-base-lane act accepted by base gate with :deploy:" (:answer r-base-wrong-lane)))
    ;; 1f: Real base deploy -> can p1 or p2 make a lane or seat p2? (V1 :signed-in gap)
    (let [p2-k2 (mk-thing {:who p2 :lane ids/base-lane :pick :p2k2 :place [:person p2] :verifier w1
                           :facts [{:softland.store/key {:scheme :ed25519 :public (pub p2 1)}}]})
          rec-p2 (:record (seam/step rec gate p2-k2))
          ;; p1 tries to make a new lane using the base's real copy!
          pk-ln (u :p1-lane-pick)
          ln-id (ids/lane-id p1 pk-ln)
          mk-p1 (mk-thing {:who p1 :lane ln-id :pick pk-ln :place [:fixed-path] :verifier w1
                           :base-point (mem/copy-whole-to rec-p2)
                           :facts [{:softland.store/open {}}
                                   {:softland.store/ownership {:person p1}}
                                   {:softland.store/owner-state
                                    {:seats [{:ownership (ids/item-id (ids/act-id p1 ln-id pk-ln) 1)
                                              :person p1 :weight 1}]
                                     :T 1 :counting :weights :signatures false
                                     :voice {:dies-with-state true :taken-back true :lent false}
                                     :stops-clock :any-taken-act-on-the-fixed-path}}]})
          r-make-real (seam/step rec-p2 {:lane ln-id :base? false :editions editions} mk-p1)]
      (println "1f real deployed base: p2 first key:" (:answer (seam/step rec gate p2-k2))
               "| p1 tries to make lane from base's real copy:" (:answer r-make-real)
               "| [:signed-in p1] in copy:" (mem/copy-at rec-p2 [:signed-in p1] (mem/copy-whole-to rec-p2))))))

(defn attack-2 []
  (println "\n=== SURFACE 2: seam/arrive & :broken rule-check path & door-refused ===")
  (let [rec (sp/first-state nil)
        ;; 2a: All 10 broken rules tested through seam/step
        broken-cases
        [[:place-only-in-the-base (mk-thing {:who p2 :lane sp/lane :pick :br1 :place [:policy] :verifier sp/way :stands-on [sp/g2] :facts [{:softland.store/piece {:piece :cap :value {:counts :items-started :at-most 5}}}]})]
         [:stands-on-names-an-id-twice (mk-thing {:who p2 :lane sp/lane :pick :br2 :place sp/part :verifier sp/way :stands-on [sp/g2 sp/g2] :facts [{:e (u :e1) :k :a :v 1}]})]
         [:ends-names-an-id-twice (mk-thing {:who p2 :lane sp/lane :pick :br3 :place sp/part :verifier sp/way :ends [sp/g2 sp/g2]})]
         [:empty-act (mk-thing {:who p2 :lane sp/lane :pick :br4 :place sp/part :verifier sp/way})]
         [:row-says-no-state-missing (mk-thing {:who p2 :lane sp/lane :pick :br5a :place sp/part :verifier sp/way :stands-on [sp/g2] :facts [{:e (u :e1) :k :a}]})]
         [:row-says-no-state-nil (mk-thing {:who p2 :lane sp/lane :pick :br5b :place sp/part :verifier sp/way :stands-on [sp/g2] :facts [{:e (u :e1) :k :a :v nil}]})]
         [:row-says-two-states (mk-thing {:who p2 :lane sp/lane :pick :br6 :place sp/part :verifier sp/way :stands-on [sp/g2] :facts [{:e (u :e1) :k :a :v "x" :is :hide}]})]
         [:cell-named-twice (mk-thing {:who p2 :lane sp/lane :pick :br7 :place sp/part :verifier sp/way :stands-on [sp/g2] :facts [{:e (u :e1) :k :a :v 1} {:e (u :e1) :k :a :v 2}]})]
         [:replaces-own-item (let [pk (u [:pick :br8]) aid (ids/act-id p2 sp/lane pk)]
                               (mk-thing {:who p2 :lane sp/lane :pick pk :place sp/part :verifier sp/way :stands-on [sp/g2] :facts [{:e (u :e1) :k :a :v 1 :replaces (ids/item-id aid 0)}]}))]
         [:setting-not-of-its-name (mk-thing {:who p1 :lane sp/lane :pick :br9 :place sp/part :verifier sp/way :stands-on [sp/o1] :facts [{:softland.store/setting {:name :depot :value "not-enum"}}]})]
         [:piece-not-of-its-name (mk-thing {:who p1 :lane ids/base-lane :pick :br10 :place [:policy] :verifier sp/way :stands-on [sp/o1] :facts [{:softland.store/piece {:piece :cap :value "not-a-map"}}]})]]]
    (doseq [[label th] broken-cases]
      (let [g (if (= label :piece-not-of-its-name) {:lane ids/base-lane :base? true :editions editions} sp/gate)
            r0 (if (= label :piece-not-of-its-name)
                 (mem/apply-puts mem/empty-record [[:entry ids/base-lane [:policy [:ways]] [sp/way]]])
                 rec)
            res (seam/step r0 g th)
            res-again (seam/step (:record res) g th)
            th-diff (assoc th :facts [{:e (u :e9) :k :z :v 99}])
            res-used (seam/step (:record res) g th-diff)
            tables (set (map first (:puts res)))]
        (println (format "2a %-28s ans=%s again=%s used=%s tables=%s broken=%s"
                         (name label) (:answer res) (:answer res-again) (:answer res-used) tables
                         (:broken (get-in (:record res) [:line (:lane g) 0]))))))
    ;; 2b: :broken act + voice/exact cover/clock — check none consumed or moved
    (let [hex-empty-broken (digest/content-hex (mk-thing {:who p2 :lane sp/lane :pick :bx :place sp/part :verifier sp/way
                                                          :facts [{:e (u :e1) :k :a :v 1} {:e (u :e1) :k :a :v 2}]}))
          rec-ex (sp/first-state hex-empty-broken)
          th-ex (mk-thing {:who p2 :lane sp/lane :pick :bx :place sp/part :verifier sp/way :stands-on [sp/g2]
                           :facts [{:e (u :e1) :k :a :v 1} {:e (u :e1) :k :a :v 2}]})
          res-ex (seam/step rec-ex sp/gate th-ex)]
      (println "2b broken act with matching exact cover: ans=" (:answer res-ex)
               "g2 ended?" (some? (mem/entry (:record res-ex) sp/lane [:ended sp/g2]))))
    ;; 2c: broken rule + oversized value (> 1 MiB :value-bytes, < 24 MiB :thing-bytes) -> wrong refusal word & unheld
    (let [big (apply str (repeat 1100000 "a"))
          th-big (mk-thing {:who p2 :lane sp/lane :pick :bigbr :place sp/part :verifier sp/way :stands-on [sp/g2]
                            :facts [{:e (u :e1) :k :a :v big} {:e (u :e1) :k :a :v "x"}]})
          arr (seam/arrive th-big)
          res (seam/step rec sp/gate th-big)]
      (println "2c BREAK broken rule + >1MiB value: arrive=" arr "step=" (:answer res) "held=" (mem/held (:record res) sp/lane (:act-id th-big))))
    ;; 2d: door-refused lend-to-:system idempotency vs Lean!
    ;; (i) lend-to-:system sent twice -> appends 2 rows, never holds id; then valid act under SAME act-id is TAKEN!
    ;; (ii) valid act TAKEN under id X, then lend-to-:system under SAME id X -> appends new row instead of [:used]!
    (let [pk (u :sys-id)
          lend-sys (mk-thing {:who p1 :lane sp/lane :pick pk :place sp/part :verifier sp/way :stands-on [sp/o1]
                              :facts [{:softland.store/lent {:holder :system :covers sp/part :see true :write false :give false :from sp/o1}}]})
          valid-same-id (mk-thing {:who p1 :lane sp/lane :pick pk :place sp/part :verifier sp/way :stands-on [sp/o1]
                                   :facts [{:e (u :e1) :k :a :v "valid-after-sys"}]})
          [r1 a1] (step-all rec sp/gate [lend-sys lend-sys valid-same-id])
          [r2 a2] (step-all rec sp/gate [valid-same-id lend-sys])]
      (println "2d(i) BREAK lend-to-:system x2 then valid under SAME act-id:"
               (mapv :answer a1) "line-length:" (mem/line-length r1 sp/lane))
      (println "2d(ii) BREAK valid TAKEN then lend-to-:system under SAME act-id:"
               (mapv :answer a2) "line-length:" (mem/line-length r2 sp/lane) "(puts on 2nd:" (count (:puts (second a2))) ")"))
    ;; 2e: malformed thing with raw huge/unvalidated :who written straight to :line
    (let [bad-thing {:act-id "not-a-uuid" :who {:nested-garbage (vec (range 100))}}
          res (seam/step rec sp/gate bad-thing)]
      (println "2e BREAK stray raw :who/:act-id written unvalidated to :line:"
               (:answer res) "row-keys:" (get-in (:record res) [:line sp/lane 0])))))

(defn attack-3 []
  (println "\n=== SURFACE 3: Law 21 silence clock ===")
  ;; 3a: owner challenged -> removed -> re-seated in same lane
  (let [rec0 (sp/timed-state)
        ch1 (sp/challenge 5)
        [v-rem a-rem] (sp/removal 14) ; t=15 removes p2 by silence
        [rec1 ans1] (step-all rec0 sp/gate [ch1 v-rem a-rem])
        s2 (ids/item-id (:act-id a-rem) 0)
        ;; Re-seat p2 with new ownership o2b at t=20
        reseat-pre (sp/fixed-act p1 :reseat 21 [] [])
        o2b (ids/item-id (:act-id reseat-pre) 0)
        s3-facts [{:softland.store/ownership {:person p2}}
                  {:softland.store/owner-state (assoc sp/timed :seats [{:ownership sp/o1 :person p1 :weight 2}
                                                                       {:ownership o2b :person p2 :weight 2}] :T 3)}]
        reseat-shape (sp/fixed-act p1 :reseat 21 [] s3-facts)
        v-reseat (sp/fixed-act p1 :v-reseat 20 [sp/o1] [{:softland.store/voice {:agrees-to (digest/content-hex reseat-shape) :under s2}}])
        a-reseat (sp/fixed-act p1 :reseat 21 [s2 (ids/item-id (:act-id v-reseat) 0)] s3-facts)
        [rec2 ans2] (step-all rec1 sp/gate [v-reseat a-reseat])
        s3 (ids/item-id (:act-id a-reseat) 1)
        ;; Now try to remove p2 by silence WITHOUT any new challenge at t=50!
        rem2-facts [{:softland.store/owner-state (assoc sp/timed :seats [{:ownership sp/o1 :person p1 :weight 2}] :T 2)}]
        rem2-shape (sp/fixed-act p1 :rem2 51 [] rem2-facts [o2b])
        v-rem2 (sp/fixed-act p1 :vrem2 50 [sp/o1] [{:softland.store/voice {:agrees-to (digest/content-hex rem2-shape) :under s3}}])
        a-rem2 (sp/fixed-act p1 :rem2 51 [s3 (ids/item-id (:act-id v-rem2) 0)] rem2-facts [o2b])
        [rec3 ans3] (step-all rec2 sp/gate [v-rem2 a-rem2])]
    (println "3a challenge->remove:" (mapv :answer ans1)
             "| reseat p2:" (mapv :answer ans2)
             "| try silent removal after reseat without new challenge:" (mapv :answer ans3)
             "| p2 clocks after reseat:" (into {} (for [k seam/clock-kinds] [k (mem/entry rec2 sp/lane [:clock p2 k])]))))
  ;; 3b: mutual challenges p1 <-> p2
  (let [rec0 (sp/timed-state)
        c-p1->p2 (sp/fixed-act p1 :c1 5 [sp/o1] [{:softland.store/challenge {:against sp/o2}}])
        c-p2->p1 (sp/fixed-act p2 :c2 5 [sp/o2] [{:softland.store/challenge {:against sp/o1}}])
        ;; At t=20, can p1 remove p2? (NO, p2's challenge stopped p2's clock!)
        ;; Can p2 remove p1? (YES, p1 was challenged at 5 and never acted after!)
        [rec1 ans1] (step-all rec0 sp/gate [c-p1->p2 c-p2->p1])
        [_ ans-p1-rem-p2] (step-all rec1 sp/gate (sp/removal 20))
        rem-p1-facts [{:softland.store/owner-state (assoc sp/timed :seats [{:ownership sp/o2 :person p2 :weight 2}] :T 2)}]
        rem-p1-shape (sp/fixed-act p2 :remp1 21 [] rem-p1-facts [sp/o1])
        v-p2 (sp/fixed-act p2 :vp2 20 [sp/o2] [{:softland.store/voice {:agrees-to (digest/content-hex rem-p1-shape) :under sp/state}}])
        a-p2 (sp/fixed-act p2 :remp1 21 [sp/state (ids/item-id (:act-id v-p2) 0)] rem-p1-facts [sp/o1])
        [_ ans-p2-rem-p1] (step-all rec1 sp/gate [v-p2 a-p2])]
    (println "3b mutual challenges:" (mapv :answer ans1)
             "| p1 removes p2 (should refuse):" (mapv :answer ans-p1-rem-p2)
             "| p2 removes p1 (should take):" (mapv :answer ans-p2-rem-p1)))
  ;; 3c: refused fixed-path act must NOT stop clock or move reached time
  (let [rec0 (sp/timed-state)
        c1 (sp/challenge 5)
        bad-here-future (sp/fixed-act p2 :badh 1000 [sp/o1] [{:softland.store/i-am-here {}}]) ; wrong ownership -> refused
        [rec1 ans1] (step-all rec0 sp/gate [c1 bad-here-future])
        ;; removal at t=13 should STILL be refused (reached time did NOT jump to 1000!), at t=14 (act at 15) taken!
        [_ ans-early] (step-all rec1 sp/gate (sp/removal 13))
        [_ ans-ontime] (step-all rec1 sp/gate (sp/removal 14))]
    (println "3c refused fixed act at t=1000:" (mapv :answer ans1)
             "reached:" (mem/entry rec1 sp/lane [:reached [:fixed-path]])
             "| removal at t=14 (refused?):" (mapv :answer ans-early)
             "| removal at t=15 (taken?):" (mapv :answer ans-ontime)))
  ;; 3d: BREAK! 2-start removal by silence [owner-state, i-am-here] or [owner-state, challenge]
  ;; Lean Core.lean:1218 requires a.starts.length == 1 for bySilence!
  (let [rec0 (sp/timed-state)
        c1 (sp/challenge 5)
        facts-2 [{:softland.store/owner-state (assoc sp/timed :seats [(first (:seats sp/timed))] :T 2)}
                 {:softland.store/i-am-here {}}]
        act-shape (sp/fixed-act p1 :rem-2starts 16 [] facts-2 [sp/o2])
        v1 (sp/fixed-act p1 :v-2starts 15 [sp/o1]
                         [{:softland.store/voice {:agrees-to (digest/content-hex act-shape) :under sp/state}}])
        a-2starts (sp/fixed-act p1 :rem-2starts 16 [sp/state (ids/item-id (:act-id v1) 0)] facts-2 [sp/o2])
        ;; Wait: i-am-here needs o1 in stands-on too!
        a-2starts-with-o1 (sp/fixed-act p1 :rem-2starts 16 [sp/state sp/o1 (ids/item-id (:act-id v1) 0)] facts-2 [sp/o2])
        [_ ans-2s] (step-all rec0 sp/gate [c1 v1 a-2starts-with-o1])
        ;; Reverse order: [i-am-here, owner-state]
        facts-rev [{:softland.store/i-am-here {}}
                   {:softland.store/owner-state (assoc sp/timed :seats [(first (:seats sp/timed))] :T 2)}]
        act-rev-shape (sp/fixed-act p1 :rem-rev 16 [] facts-rev [sp/o2])
        v-rev (sp/fixed-act p1 :v-rev 15 [sp/o1]
                            [{:softland.store/voice {:agrees-to (digest/content-hex act-rev-shape) :under sp/state}}])
        a-rev (sp/fixed-act p1 :rem-rev 16 [sp/state sp/o1 (ids/item-id (:act-id v-rev) 0)] facts-rev [sp/o2])
        [_ ans-rev] (step-all rec0 sp/gate [c1 v-rev a-rev])]
    (println "3d BREAK 2-start removal-by-silence [owner-state, i-am-here] (Lean refuses :backed):" (mapv :answer ans-2s))
    (println "3d BREAK 2-start removal-by-silence [i-am-here, owner-state] (order-dependent!):" (mapv :answer ans-rev))))

(defn attack-4 []
  (println "\n=== SURFACE 4: Law 59, voices, exact covers, narrowings, agents & makers ===")
  ;; 4a: BREAK! Narrowing a part-wide permission to an EXACT COVER drops :exact in seam/b-right!
  (let [rec0 (sp/first-state nil)
        row-D (mk-thing {:who p2 :lane sp/lane :pick :rD :place sp/part :verifier sp/way :stands-on [sp/g2]
                         :facts [{:e (u :e1) :k :k1 :v "allowed-D"}]})
        row-EVIL (mk-thing {:who p2 :lane sp/lane :pick :rEvil :place sp/part :verifier sp/way :stands-on [sp/g2]
                            :facts [{:e (u :e9) :k :k9 :v "FORBIDDEN-ACT"}]})
        hex-D (digest/content-hex row-D)
        narrow-to-exact (mk-thing {:who p1 :lane sp/lane :pick :n-ex :place sp/part :verifier sp/way :stands-on [sp/o1]
                                   :facts [{:softland.store/narrowing {:of sp/g2 :to {:covers [:exact (second sp/part) hex-D] :see false :write true :give false}}}]})
        row-D-again (mk-thing {:who p2 :lane sp/lane :pick :rD2 :place sp/part :verifier sp/way :stands-on [sp/g2]
                               :facts [{:e (u :e1) :k :k1 :v "allowed-D"}]})
        [rec1 ans] (step-all rec0 sp/gate [narrow-to-exact row-EVIL row-D row-D-again])]
    (println "4a BREAK narrowing to :exact cover drops :exact!"
             "\n   narrow, write EVIL (wrong digest!), write D #1, write D #2 (not consumed!):" (mapv :answer ans)
             "\n   stored [:narrowed g2]:" (mem/entry rec1 sp/lane [:narrowed sp/g2])))
  ;; 4b: BREAK! TWO narrowings of the SAME permission in ONE act -> 2nd overwrites 1st!
  (let [rec0 (sp/first-state nil)
        ;; g2 starts as {:see true :write true :give false}
        ;; Act narrows g2 to {:see false :write false} AND {:see true :write true} in ONE act!
        ;; Law 26: result MUST be {:see false :write false} (neither see nor write!)
        two-narrow (mk-thing {:who p1 :lane sp/lane :pick :n2 :place sp/part :verifier sp/way :stands-on [sp/o1]
                              :facts [{:softland.store/narrowing {:of sp/g2 :to {:covers sp/part :see false :write false :give false}}}
                                      {:softland.store/narrowing {:of sp/g2 :to {:covers sp/part :see true :write true :give false}}}]})
        write-after (sp/row-act 42)
        [rec1 ans] (step-all rec0 sp/gate [two-narrow write-after])]
    (println "4b BREAK two narrowings of same perm in one act (1st strips all, 2nd restores!):"
             (mapv :answer ans) "stored [:narrowed g2]:" (mem/entry rec1 sp/lane [:narrowed sp/g2])))
  ;; 4c: BREAK! Narrowing a permission on part1 with :covers [:part part2] leaves rights on part1 intact!
  (let [rec0 (sp/first-state nil)
        narrow-wrong-part (mk-thing {:who p1 :lane sp/lane :pick :nwp :place sp/part :verifier sp/way :stands-on [sp/o1]
                                     :facts [{:softland.store/narrowing {:of sp/g2 :to {:covers part2 :see true :write true :give false}}}]})
        write-part1 (sp/row-act 43)
        [rec1 ans] (step-all rec0 sp/gate [narrow-wrong-part write-part1])]
    (println "4c BREAK narrowing perm on part1 to :covers part2 still allows writing part1 (Lean leaves no rights!):"
             (mapv :answer ans) "stored [:narrowed g2]:" (mem/entry rec1 sp/lane [:narrowed sp/g2])))
  ;; 4d: BREAK! Giving person p2 a 2nd :right-to-make-lanes in the base OVERWRITES p2's 1st :maker right!
  (let [{:keys [rec gate k1 o1 s1 w1]} (deploy-base)
        ;; Give p2 maker right m1
        give-m1 (mk-thing {:who p1 :lane ids/base-lane :pick :gm1 :place [:person p2] :verifier w1 :stands-on [o1]
                           :facts [{:softland.store/right-to-make-lanes {:holder p2}}]})
        m1 (ids/item-id (:act-id give-m1) 0)
        ;; p2 records agent ag and lends m1 to ag
        ag-pick (u :ag-p2)
        ag (ids/party :agent (ids/agent-id p2 ag-pick))
        rec-ag (mk-thing {:who p2 :lane ids/base-lane :pick :rag :place [:person p2] :verifier w1
                          :facts [{:softland.store/whose-agent {:agent ag :pick ag-pick}}]})
        lend-m1 (mk-thing {:who p2 :lane ids/base-lane :pick :lm1 :place [:person p2] :verifier w1 :stands-on [m1]
                           :facts [{:softland.store/right-to-make-lanes {:holder ag :from m1}}]})
        ;; Now p1 gives p2 a SECOND maker right m2!
        give-m2 (mk-thing {:who p1 :lane ids/base-lane :pick :gm2 :place [:person p2] :verifier w1 :stands-on [o1]
                           :facts [{:softland.store/right-to-make-lanes {:holder p2}}]})
        m2 (ids/item-id (:act-id give-m2) 0)
        ;; Now p1 ends m2! m1 was NEVER ended!
        end-m2 (mk-thing {:who p1 :lane ids/base-lane :pick :em2 :place [:person p2] :verifier w1 :stands-on [o1]
                          :ends [m2]})
        [rec-after-m1 a-m1] (step-all rec gate [give-m1 rec-ag lend-m1])
        [rec-after-m2 a-m2] (step-all rec-after-m1 gate [give-m2])
        [rec-after-em2 a-em2] (step-all rec-after-m2 gate [end-m2])]
    (println "4d BREAK 2nd :maker right given to p2 overwrites 1st :maker right m1!"
             "\n   setup [give-m1, rec-ag, lend-m1]:" (mapv :answer a-m1)
             "\n   [:policy [:makers p2]] after m1:" (mem/entry rec-after-m1 ids/base-lane [:policy [:makers p2]])
             "\n   give-m2:" (mapv :answer a-m2)
             "\n   [:policy [:makers p2]] after m2 (m1 WIPED OUT!):" (mem/entry rec-after-m2 ids/base-lane [:policy [:makers p2]])
             "\n   end-m2:" (mapv :answer a-em2)
             "\n   [:policy [:makers p2]] after ending m2 (EMPTY even though m1 is LIVE!):" (mem/entry rec-after-em2 ids/base-lane [:policy [:makers p2]])))
  ;; 4e: Exact cover on multi-row act (check consumption)
  (let [r2-act (mk-thing {:who p2 :lane sp/lane :pick :mr1 :place sp/part :verifier sp/way :stands-on [sp/g2]
                          :facts [{:e (u :e1) :k :k1 :v "a"} {:e (u :e2) :k :k2 :v "b"}]})
        r2-act2 (mk-thing {:who p2 :lane sp/lane :pick :mr2 :place sp/part :verifier sp/way :stands-on [sp/g2]
                           :facts [{:e (u :e1) :k :k1 :v "a"} {:e (u :e2) :k :k2 :v "b"}]})
        rec-ex (sp/first-state (digest/content-hex r2-act))
        [_ ans] (step-all rec-ex sp/gate [r2-act r2-act2])]
    (println "4e multi-row exact cover (1st taken, 2nd refused?):" (mapv :answer ans)))
  ;; 4f: Ending/narrowing permission given from :everyone
  (let [rec0 (sp/first-state nil)
        ;; p1 gives g-all to :anyone with :give true
        g-all-act (mk-thing {:who p1 :lane sp/lane :pick :gall :place sp/part :verifier sp/way :stands-on [sp/o1]
                             :facts [{:softland.store/given {:holder :anyone :covers sp/part :see true :write true :give true :from sp/o1}}]})
        g-all (ids/item-id (:act-id g-all-act) 0)
        ;; p2 gives g-p3 to p3 FROM g-all
        g-p3-act (mk-thing {:who p2 :lane sp/lane :pick :gp3 :place sp/part :verifier sp/way :stands-on [g-all]
                            :facts [{:softland.store/given {:holder p3 :covers sp/part :see true :write false :give false :from g-all}}]})
        g-p3 (ids/item-id (:act-id g-p3-act) 0)
        ;; Non-owner p3 tries to end g-all standing on g-all (should refuse :backed)
        p3-end-all (mk-thing {:who p3 :lane sp/lane :pick :p3ea :place sp/part :verifier sp/way :stands-on [g-all] :ends [g-all]})
        ;; Non-owner p3 tries to narrow g-all standing on g-all (should refuse :backed)
        p3-nar-all (mk-thing {:who p3 :lane sp/lane :pick :p3na :place sp/part :verifier sp/way :stands-on [g-all]
                              :facts [{:softland.store/narrowing {:of g-all :to {:covers sp/part :see false :write false :give false}}}]})
        ;; p2 narrows g-p3 standing on g-all (giver from :everyone)
        p2-nar-gp3 (mk-thing {:who p2 :lane sp/lane :pick :p2ng :place sp/part :verifier sp/way :stands-on [g-all]
                              :facts [{:softland.store/narrowing {:of g-p3 :to {:covers sp/part :see false :write false :give false}}}]})
        ;; p2 ends g-p3 standing on g-all
        p2-end-gp3 (mk-thing {:who p2 :lane sp/lane :pick :p2eg :place sp/part :verifier sp/way :stands-on [g-all] :ends [g-p3]})
        [_ ans] (step-all rec0 sp/gate [g-all-act g-p3-act p3-end-all p3-nar-all p2-nar-gp3 p2-end-gp3])]
    (println "4f :everyone perms [give-all, p2-gives-p3, p3-end-all, p3-nar-all, p2-nar-gp3, p2-end-gp3]:" (mapv :answer ans)))
  ;; 4g: BREAK! Voice with dies-with-state=false cast under s1 (where p2 wasn't owner) while p2 IS owner in s2!
  (let [rec0 (sp/first-state nil)
        ;; Replace state s1 with s2 that adds p3 AND sets dies-with-state = false
        os-pre (sp/fixed-act p1 :s2pre 2 [] [])
        o3 (ids/item-id (:act-id os-pre) 0)
        s2-id (ids/item-id (:act-id os-pre) 1)
        s2-facts [{:softland.store/ownership {:person p3}}
                  {:softland.store/owner-state {:seats [{:ownership sp/o1 :person p1 :weight 1}
                                                        {:ownership sp/o2 :person p2 :weight 1}
                                                        {:ownership o3 :person p3 :weight 2}]
                                                :T 3 :counting :weights :signatures false
                                                :voice {:dies-with-state false :taken-back true :lent false}
                                                :stops-clock :any-taken-act-on-the-fixed-path}}]
        s2-shape (sp/fixed-act p1 :s2pre 2 [] s2-facts)
        v1-s2 (sp/fixed-act p1 :v1s2 1 [sp/o1] [{:softland.store/voice {:agrees-to (digest/content-hex s2-shape) :under sp/state}}])
        a-s2 (sp/fixed-act p1 :s2pre 2 [sp/state (ids/item-id (:act-id v1-s2) 0)] s2-facts)
        ;; Now p3 (weight 2 in s2, NOT in s1!) casts a voice under s1 (dies-with-state=false in s2!) + p1 casts under s2 to close lane (T=3: p3(2)+p1(1)=3!)
        close-shape (sp/fixed-act p1 :cl 5 [] [] [sp/open-id])
        v-p3 (sp/fixed-act p3 :vp3 3 [o3] [{:softland.store/voice {:agrees-to (digest/content-hex close-shape) :under sp/state}}])
        v-p1 (sp/fixed-act p1 :vp1 4 [sp/o1] [{:softland.store/voice {:agrees-to (digest/content-hex close-shape) :under s2-id}}])
        a-cl (sp/fixed-act p1 :cl 5 [(ids/item-id (:act-id v-p3) 0) (ids/item-id (:act-id v-p1) 0)] [] [sp/open-id])
        [_ ans] (step-all rec0 sp/gate [v1-s2 a-s2 v-p3 v-p1 a-cl])]
    (println "4g BREAK voice with dies-with-state=false under s1 by owner seated in s2 (Lean takes, join refuses!):"
             (mapv :answer ans))))

(defn attack-5 []
  (println "\n=== SURFACE 5: Read ceilings & copy-lag barrier ===")
  ;; 5a: BREAK! 31 owner-state changes PERMANENTLY BRICK the entire lane (even "I am here"!) via 32-round :replaces walk!
  (let [rec0 (sp/first-state nil) ; T=1, p1 weight 1, p2 weight 1
        [rec-after cur-s ok-count first-fail]
        (loop [rec rec0 cur sp/state i 1]
          (if (> i 35)
            [rec cur (dec i) nil]
            (let [facts [{:softland.store/owner-state
                          {:seats [{:ownership sp/o1 :person p1 :weight 1} {:ownership sp/o2 :person p2 :weight 1}]
                           :T 1 :timer i :counting :weights :signatures false
                           :voice {:dies-with-state true :taken-back true :lent false}
                           :stops-clock :any-taken-act-on-the-fixed-path}}]
                  os-shape (sp/fixed-act p1 [:os i] (+ 10 (* 2 i)) [] facts)
                  v (sp/fixed-act p1 [:vos i] (+ 9 (* 2 i)) [sp/o1]
                                  [{:softland.store/voice {:agrees-to (digest/content-hex os-shape) :under cur}}])
                  rv (seam/step rec sp/gate v)]
              (if (not= [:judged :taken] (:answer rv))
                [(:record rv) cur (dec i) {:at i :step :voice :answer (:answer rv) :notes (:notes rv)}]
                (let [a (sp/fixed-act p1 [:os i] (+ 10 (* 2 i)) [cur (ids/item-id (:act-id v) 0)] facts)
                      ra (seam/step (:record rv) sp/gate a)]
                  (if (not= [:judged :taken] (:answer ra))
                    [(:record ra) cur (dec i) {:at i :step :owner-act :answer (:answer ra) :notes (:notes ra)}]
                    (recur (:record ra) (ids/item-id (:act-id a) 0) (inc i))))))))
        here-after (seam/step rec-after sp/gate (sp/here p2 sp/o2 999))
        row-after (seam/step rec-after sp/gate (sp/row-act 999))]
    (println "5a BREAK 32-round ceiling PERMANENTLY BRICKS ENTIRE LANE after" ok-count "owner-state updates!"
             "\n   first failure:" first-fail
             "\n   p2 'I am here' after:" (:answer here-after) (:notes here-after)
             "\n   p2 ordinary row write after:" (:answer row-after) (:notes row-after)))
  ;; 5b: BREAK! Writing ~250 rows in a part PERMANENTLY BRICKS that user in that part (even level-0 END of own perm!)
  ;; AND limit bypass via 256-item window!
  (let [rec0 (sp/first-state nil)
        [rec-250 last-ok fail-at]
        (loop [rec rec0 i 1]
          (if (> i 260)
            [rec (dec i) nil]
            (let [th (mk-thing {:who p2 :lane sp/lane :pick [:w i] :place sp/part :verifier sp/way :stands-on [sp/g2]
                                :facts [{:e (u [:e i]) :k :v :v i}]})
                  r (seam/step rec sp/gate th)]
              (if (= [:judged :taken] (:answer r))
                (recur (:record r) (inc i))
                [rec (dec i) {:at i :answer (:answer r) :notes (:notes r)}]))))
        ;; Now p2 tries to END her own permission g2 (level 0!) in that part!
        end-own (mk-thing {:who p2 :lane sp/lane :pick :end-own :place sp/part :verifier sp/way :ends [sp/g2]})
        r-end (seam/step rec-250 sp/gate end-own)]
    (println "5b BREAK after" last-ok "rows in part, p2 is PERMANENTLY BRICKED from part!"
             "\n   failure on next write:" fail-at
             "\n   failure on level-0 END of own permission g2:" (:answer r-end) (:notes r-end)))
  ;; 5c: BREAK! 32-hop chain of :given permissions (NOT lends - Law 44 does not cap gives!) hits 32-round ceiling!
  (let [rec0 (sp/first-state nil)
        [rec-g depth fail-g]
        (loop [rec rec0 prev-id sp/o1 holder p1 i 1]
          (if (> i 35)
            [rec (dec i) nil]
            (let [next-p (keyword (str "person." (+ 100 i)))
                  th (mk-thing {:who holder :lane sp/lane :pick [:g i] :place sp/part :verifier sp/way :stands-on [prev-id]
                                :facts [{:softland.store/given {:holder next-p :covers sp/part :see true :write true :give true :from prev-id}}]})
                  r (seam/step rec sp/gate th)]
              (if (= [:judged :taken] (:answer r))
                (recur (:record r) (ids/item-id (:act-id th) 0) next-p (inc i))
                [rec (dec i) {:at i :answer (:answer r) :notes (:notes r)}]))))]
    (println "5c BREAK :given chain (non-hanging!) hits 32-round ceiling at depth" depth ":" fail-g))
  ;; 5d: BREAK! 31 :replaces writes to one cell hits 32-round ceiling!
  (let [rec0 (sp/first-state nil)
        r0-act (mk-thing {:who p2 :lane sp/lane :pick [:rep 0] :place sp/part :verifier sp/way :stands-on [sp/g2]
                          :facts [{:e (u :cell) :k :k :v 0}]})
        rec1 (:record (seam/step rec0 sp/gate r0-act))
        [depth fail-rep]
        (loop [rec rec1 prev (ids/item-id (:act-id r0-act) 0) i 1]
          (if (> i 35)
            [(dec i) nil]
            (let [th (mk-thing {:who p2 :lane sp/lane :pick [:rep i] :place sp/part :verifier sp/way :stands-on [sp/g2]
                                :facts [{:e (u :cell) :k :k :v i :replaces prev}]})
                  r (seam/step rec sp/gate th)]
              (if (= [:judged :taken] (:answer r))
                (recur (:record r) (ids/item-id (:act-id th) 0) (inc i))
                [(dec i) {:at i :answer (:answer r) :notes (:notes r)}]))))]
    (println "5d BREAK :replaces chain on one cell hits 32-round ceiling at depth" depth ":" fail-rep))
  ;; 5e: Copy-lag barrier on brand-new task with EMPTY copy (:copy :point is nil -> copy-whole-to returns 0!)
  (let [th (assoc (sp/row-act 77) :base-point 0)
        res (seam/step mem/empty-record sp/gate th)]
    (println "5e BREAK empty copy (:copy :point nil) lets :base-point 0 through instead of :ahead-of-the-copy:"
             (:answer res) "copy-whole-to=" (mem/copy-whole-to mem/empty-record)
             "wrote ids?" (some? (mem/held (:record res) sp/lane (:act-id th)))))
  ;; 5f: Verify :ahead-of-the-copy and :edition-not-held write zero state
  (let [rec (sp/first-state nil)
        r-ahead (seam/step rec sp/gate (assoc (sp/row-act 88) :base-point 1))
        r-ed (seam/step rec sp/gate (assoc (sp/row-act 89) :rules-edition 99))]
    (println "5f zero-write check:"
             "\n   ahead-of-copy:" (:answer r-ahead) "identical?" (= rec (:record r-ahead)) "puts:" (:puts r-ahead)
             "\n   edition-not-held:" (:answer r-ed) "identical?" (= rec (:record r-ed)) "puts:" (:puts r-ed)))
  ;; 5g: 256-voice act on fixed-path hits 1,024-read ceiling
  (let [rec0 (sp/first-state nil)
        [rec-v vids]
        (reduce (fn [[r vs] i]
                  (let [v (sp/fixed-act p1 [:vv i] 1 [sp/o1]
                                        [{:softland.store/voice {:agrees-to (apply str (repeat 64 "a")) :under sp/state}}])
                        res (seam/step r sp/gate v)]
                    [(:record res) (conj vs (ids/item-id (:act-id v) 0))]))
                [rec0 []] (range 255))
        big-act (sp/fixed-act p1 :use-255 2 (into [sp/state] vids) [{:softland.store/i-am-here {}}])
        res-big (seam/step rec-v sp/gate big-act)]
    (println "5g 255 voices in :stands-on:" (:answer res-big) (:notes res-big))))

(defn -main [& _]
  (attack-1)
  (attack-2)
  (attack-3)
  (attack-4)
  (attack-5)
  (shutdown-agents))

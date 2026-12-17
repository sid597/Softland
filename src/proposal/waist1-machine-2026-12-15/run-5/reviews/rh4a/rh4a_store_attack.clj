(ns rh4a-store-attack
  "Adversarial probes against H4a (1546126a) pure store paths:
   A1-A3: :keep-base-signed-T? (read-amplification DoS, O(M) tax on non-owner
          key revokes, and functional/edge-case probes)
   B1:    :live-way-counts-as-signed-in? and deploy :came-in probes
   C1:    stands/used-by destroying :write-false / :give-true / emptied exact-cover
          permissions (and killing newly lent children) + sight stale :exact
   C2:    RH1 mend edge cases (multi-narrowing, lend-then-lender narrowing,
          removal-by-silence with 2 ends, seam/arrive with broken rule + bounds,
          direct voices/speaks-for bogus :src)
   D1:    H4a :chain-ceiling 16 triggering live RH2 #2 1-item level-0 revoke lockout
   E1:    edition_1.edn digest diff breakdown"
  (:require [clojure.set :as set]
            [softland.store.door.declaration :as declaration]
            [softland.store.door.digest :as digest]
            [softland.store.door.ids :as ids]
            [softland.store.gate.join :as join]
            [softland.store.gate.rules :as rules]
            [softland.store.gate.seam :as seam]
            [softland.store.gate.sight :as sight]
            [softland.store.gate.stands :as stands]
            [softland.store.gate.voices :as voices]
            [softland.store.hand :as hand]
            [softland.store.pins-proof :as pins]
            [softland.store.record.in-memory :as mem]))

(defn gate-of [base? inputs-override]
  {:base? base? :editions {1 (join/edition-of (merge join/deployed inputs-override))}})

(def base-gate (gate-of true {}))
(def lanes-gate (gate-of false {}))

(defn run-sends
  "Runs [act signed-in] sends sequentially through seam/step, stamping with
  monotonic time and latest base-point."
  ([rec gate sends] (run-sends rec gate sends 0))
  ([rec gate sends t0]
   (reduce (fn [[r outs t] s]
             (let [bp (if (:base? gate) 0 (or (mem/copy-whole-to r) 0))
                   th (hand/stamped s {:time t :base bp :edition 1})
                   res (seam/step r gate th)]
               [(:record res) (conj outs res) (inc t)]))
           [rec [] t0]
           sends)))

(defn setup-base
  "Base after deploy (first-acts) plus persons 2..n came-in with keys."
  [n]
  (let [[r1 outs1 t1] (run-sends mem/empty-record base-gate hand/first-acts 0)
        _ (assert (every? #(= [:judged :taken] (:answer %)) outs1) "deploy failed")
        [r2 outs2 t2] (run-sends r1 base-gate (apply hand/her (map hand/came-in (range 2 (inc n)))) t1)
        _ (assert (every? #(= [:judged :taken] (:answer %)) outs2) "came-in failed")]
    [r2 t2]))

;; ============================================================================
;; A1. :keep-base-signed-T? zero-standing ~8,000-read amplification DoS
;; ============================================================================

(defn test-a1-zero-standing-dos []
  (println "\n=== A1. :keep-base-signed-T? zero-standing read amplification on base task ===")
  (let [[base-rec t] (setup-base 2)
        make-attack (fn [n-seats reuse-oid?]
                      (let [attacker (hand/person 999999) ;; unrecorded, zero standing, unsigned!
                            same-oid (hand/uuid-of :reused-fake-own)
                            seats (mapv (fn [i]
                                          [(if reuse-oid? same-oid (hand/uuid-of [:fake-own i]))
                                           (hand/person (+ 100000 i))
                                           1])
                                        (range n-seats))
                            a (hand/act attacker hand/base [:dos n-seats reuse-oid?] [:fixed-path]
                                        {:facts [(hand/owner-state seats 1)]})
                            th (hand/stamped (hand/sent a hand/way) {:time t :base 0 :edition 1})]
                        th))]
    (doseq [[n reuse?] [[1000 false] [4000 false] [8100 true] [8180 true]]]
      (let [th (make-attack n reuse?)
            chk (declaration/check th)
            res-on (seam/step base-rec base-gate th)
            res-off (seam/step base-rec (gate-of true {:keep-base-signed-T? false}) th)]
        (println (format "  fake seats=%4d reuse-oid=%-5s | decl-ok?=%s | deployed: ans=%s why=%s reads=%d rounds=%d | flag-off: ans=%s reads=%d rounds=%d"
                         n reuse? (boolean (:ok chk))
                         (pr-str (:answer res-on)) (pr-str (:why (:notes res-on)))
                         (:reads (:notes res-on)) (:rounds (:notes res-on))
                         (pr-str (:answer res-off)) (:reads (:notes res-off)) (:rounds (:notes res-off))))))))

;; ============================================================================
;; A2. :keep-base-signed-T? O(M_owners) tax on EVERY non-owner key revoke & spam
;; ============================================================================

(defn seat-m-base-owners
  "Sets up a base with M owners (person.1 .. person.M), each with a live key, T=2 (or 1 if M=1)."
  [m]
  (let [[r0 t0] (setup-base (max m 2))
        ;; Also bring in a non-owner person.9000 with 2 keys (k1 live, k2 ended)
        p-non (hand/person 9000)
        k1-act (hand/act p-non hand/base :non-k1 [:person p-non] {:facts [(hand/new-key :non-k1)]})
        k1-id (hand/item k1-act 0)
        k2-act (hand/signed (hand/act p-non hand/base :non-k2 [:person p-non] {:facts [(hand/new-key :non-k2)]}) k1-id :non-k1)
        k2-id (hand/item k2-act 0)
        end-k2 (hand/signed (hand/act p-non hand/base :non-end-k2 [:person p-non] {:ends [k2-id]}) k1-id :non-k1)
        [r1 outs1 t1] (run-sends r0 base-gate (hand/her k1-act k2-act end-k2) t0)
        _ (assert (every? #(= [:judged :taken] (:answer %)) outs1) "non-owner keys failed")]
    (if (= m 1)
      {:rec r1 :t t1 :k1 k1-id :k2 k2-id :p-non p-non}
      (let [shape (hand/act hand/first-owner hand/base [:seat-m m] [:fixed-path])
            new-owns (mapv (fn [i] {:softland.store/ownership {:person (hand/person (+ 2 i))}}) (range (dec m)))
            seats (into [[hand/base-own hand/first-owner 1]]
                        (map-indexed (fn [i _] [(hand/item shape i) (hand/person (+ 2 i)) 1]) new-owns))
            os (hand/owner-state seats (min 2 m) {:signatures true})
            a (assoc shape :facts (conj new-owns os))
            v (hand/voice hand/first-owner [:voice-seat-m m] a hand/base-own hand/base-state)
            [r2 outs2 t2] (run-sends r1 base-gate
                                     (hand/her (hand/by-base-owner v)
                                               (hand/by-base-owner (hand/stands a hand/base-state (hand/item v 0))))
                                     t1)]
        (assert (every? #(= [:judged :taken] (:answer %)) outs2) (str "seat-m failed: " (mapv :answer outs2)))
        {:rec r2 :t t2 :k1 k1-id :k2 k2-id :p-non p-non}))))

(defn test-a2-non-owner-revoke-tax []
  (println "\n=== A2. :keep-base-signed-T? O(M_owners) read tax on non-owner key revoke & unsigned ended-key spam ===")
  (doseq [m [1 50 200 500]]
    (let [{:keys [rec t k1 k2 p-non]} (seat-m-base-owners m)
          ;; 1. Lawful non-owner revoking her own key k1
          revoke-own (hand/stamped (first (hand/her (hand/signed (hand/act p-non hand/base [:rev-own m] [:person p-non] {:ends [k1]}) k1 :non-k1)))
                                   {:time t :base 0 :edition 1})
          ;; 2. Zero-standing unsigned attacker spamming revocation of ALREADY-ENDED key k2!
          spam-ended (hand/stamped (hand/sent (hand/act (hand/person 888888) hand/base [:spam-ended m] [:person (hand/person 888888)] {:ends [k2]}) hand/way)
                                   {:time t :base 0 :edition 1})
          r-own-on (seam/step rec base-gate revoke-own)
          r-own-off (seam/step rec (gate-of true {:keep-base-signed-T? false}) revoke-own)
          r-spam-on (seam/step rec base-gate spam-ended)
          r-spam-off (seam/step rec (gate-of true {:keep-base-signed-T? false}) spam-ended)]
      (println (format "  M=%3d base owners:" m))
      (println (format "    lawful non-owner revoke | deployed: ans=%s reads=%d rounds=%d | flag-off: ans=%s reads=%d rounds=%d"
                       (pr-str (:answer r-own-on)) (:reads (:notes r-own-on)) (:rounds (:notes r-own-on))
                       (pr-str (:answer r-own-off)) (:reads (:notes r-own-off)) (:rounds (:notes r-own-off))))
      (println (format "    unsigned ended-key spam | deployed: ans=%s reads=%d rounds=%d | flag-off: ans=%s reads=%d rounds=%d"
                       (pr-str (:answer r-spam-on)) (:reads (:notes r-spam-on)) (:rounds (:notes r-spam-on))
                       (pr-str (:answer r-spam-off)) (:reads (:notes r-spam-off)) (:rounds (:notes r-spam-off)))))))

;; ============================================================================
;; A3. :keep-base-signed-T? edge-case correctness probes
;; ============================================================================

(defn test-a3-keep-base-edges []
  (println "\n=== A3. :keep-base-signed-T? edge-case correctness probes ===")
  (let [[r0 t0] (setup-base 3)
        p1 hand/first-owner p2 (hand/person 2) p3 (hand/person 3)
        ;; 1. Key rotation in ONE act for sole owner (weight 1, T=1): start k2 + end k1
        rot-1act (hand/by-base-owner (hand/act p1 hand/base :rot-1act [:person p1]
                                               {:facts [(hand/new-key :p1-rot)] :ends [(hand/key-of 1)]}))
        [r-rot [res-rot] _] (run-sends r0 base-gate (hand/her rot-1act) t0)
        ;; Verify p1 can still sign with new key after 1-act rotation, and cannot end new key
        new-k (hand/item rot-1act 0)
        end-new-k (hand/signed (hand/act p1 hand/base :end-new-k [:person p1] {:ends [new-k]}) new-k :p1-rot)
        [_ [res-end-new] _] (run-sends r-rot base-gate (hand/her end-new-k) (inc t0))
        ;; 2. Set up 3 owners (p1, p2, p3, each weight 1, T=2, timer=10, signatures=true)
        shape (hand/act p1 hand/base :three-os [:fixed-path])
        o1 hand/base-own o2 (hand/item shape 0) o3 (hand/item shape 1)
        os3 (hand/owner-state [[o1 p1 1] [o2 p2 1] [o3 p3 1]] 2 {:signatures true :timer 10})
        seat3 (assoc shape :facts [{:softland.store/ownership {:person p2}} {:softland.store/ownership {:person p3}} os3])
        v-seat3 (hand/voice p1 :v-seat3 seat3 o1 hand/base-state)
        st3 (hand/item seat3 2)
        [r3 outs3 t3] (run-sends r0 base-gate (hand/her (hand/by-base-owner v-seat3)
                                                        (hand/by-base-owner (hand/stands seat3 hand/base-state (hand/item v-seat3 0)))) t0)
        _ (assert (every? #(= [:judged :taken] (:answer %)) outs3))
        ;; p3 ends her own key (allowed since p1+p2 = 2 >= T=2)
        p3-end-k (hand/by 3 (hand/act p3 hand/base :p3-end-k [:person p3] {:ends [(hand/key-of 3)]}))
        [r3-nok [res-p3-end] t3b] (run-sends r3 base-gate (hand/her p3-end-k) t3)
        ;; 3. Owners revoking p2's key by T (p1 + p2 voice) when p3 has NO key -> remaining keyed weight = 1 < T=2!
        rev-p2-act (hand/act p1 hand/base :rev-p2-by-T [:person p2] {:ends [(hand/key-of 2)]})
        v1-rev (hand/by 1 (hand/voice p1 :v1-rev rev-p2-act o1 st3))
        v2-rev (hand/by 2 (hand/voice p2 :v2-rev rev-p2-act o2 st3))
        [_ outs-rev-T _] (run-sends r3-nok base-gate
                                    (hand/her v1-rev v2-rev (hand/by 1 (hand/stands rev-p2-act st3 (hand/item v1-rev 0) (hand/item v2-rev 0))))
                                    t3b)
        ;; 4. Removal by silence of p2 in base when p3 has NO key -> remaining owners [p1(key), p3(no key)] with T=2 -> keyed weight=1 < 2!
        chal-p2 (hand/by 1 (hand/act p1 hand/base :chal-p2 [:fixed-path] {:stands-on [o1] :facts [{:softland.store/challenge {:against o2}}]}))
        rem-sil (hand/act p1 hand/base :rem-sil [:fixed-path]
                          {:facts [(hand/owner-state [[o1 p1 1] [o3 p3 1]] 2 {:signatures true :timer 10})] :ends [o2]})
        v1-sil (hand/by 1 (hand/voice p1 :v1-sil rem-sil o1 st3))
        v3-sil (hand/act p3 hand/base :v3-sil [:fixed-path] {:stands-on [o3] :facts [{:softland.store/voice {:agrees-to (digest/content-hex rem-sil) :under st3}}]})
        ;; Note: p3 can't even sign v3-sil (no key!), so instead test raising T=3 with p1+p2 voices while p3 has no key!
        raise-T (hand/act p1 hand/base :raise-T [:fixed-path]
                          {:facts [(hand/owner-state [[o1 p1 1] [o2 p2 1] [o3 p3 1]] 3 {:signatures true :timer 10})]})
        v1-rT (hand/by 1 (hand/voice p1 :v1-rT raise-T o1 st3))
        v2-rT (hand/by 2 (hand/voice p2 :v2-rT raise-T o2 st3))
        [_ outs-rT _] (run-sends r3-nok base-gate
                                 (hand/her v1-rT v2-rT (hand/by 1 (hand/stands raise-T st3 (hand/item v1-rT 0) (hand/item v2-rT 0))))
                                 t3b)
        ;; 4b. Actual removal by silence in base: 2 owners [p1(w=1, key), p2(w=1, no key)], T=1 (wait: lawful needs w < T for >=2 owners!)
        ;; Use 3 owners [p1(w=2, key), p2(w=2, key), p3(w=1, no key)], T=3 -> p1+p2=4>=3!
        ;; Challenge p2 (weight 2). After silence, remaining are p1(w=2,key)+p3(w=1,no key), T=3 (wait: silence needs remaining to win! p1 alone is 2 < 3!).
        ;; Better: [p1(w=1,key), p2(w=1,key), p3(w=1,key), p4(w=1,no key)], T=2!
        ;; p1+p2 challenge p3 and remove p3 -> remaining [p1(key), p2(key), p4(no key)] T=2 (keyed=2>=2 -> taken!)
        ;; vs [p1(w=2,key), p2(w=2,key), p3(w=1,no key), p4(w=2,no key)], T=4 -> p1+p2=4>=4! Challenge p1: p2+p3+p4 can't sign because p3,p4 have no key.
        ;; What if p1(key) and p2(key) remove p2 by silence? No, p2 is silent.
        ;; What if 3 owners [p1(w=1,key), p2(w=1,key), p3(w=1,no key)], T=2; p1+p2 vote to remove p2 with new state [p1(w=1,key), p3(w=1,no key)] T=2:
        ;; Wait: removal by silence drops p2 when ONLY remaining (p1+p3) agree — which requires p3 to sign, impossible without a key.
        ;; What if base owner state sets :signatures false, then sole owner p1 tries to end her last key?
        set-sig-false (hand/act p1 hand/base :sig-false [:fixed-path]
                                {:facts [(hand/owner-state [[o1 p1 1]] 1 {:signatures false})]})
        v-sf (hand/by 1 (hand/voice p1 :v-sf set-sig-false o1 hand/base-state))
        [r-sf outs-sf t-sf] (run-sends r0 base-gate
                                       (hand/her v-sf (hand/by 1 (hand/stands set-sig-false hand/base-state (hand/item v-sf 0))))
                                       t0)
        end-p1-sf (hand/by 1 (hand/act p1 hand/base :end-p1-sf [:person p1] {:ends [(hand/key-of 1)]}))
        [_ [res-end-sf] _] (run-sends r-sf base-gate (hand/her end-p1-sf) t-sf)
        ;; 5. Changing weights so keyed owners weigh < T: [p1(w=1,key), p2(w=1,key), p3(w=2,no key)] T=3 -> keyed=2 < 3!
        reweight (hand/act p1 hand/base :reweight [:fixed-path]
                           {:facts [(hand/owner-state [[o1 p1 1] [o2 p2 1] [o3 p3 2]] 3 {:signatures true :timer 10})]})
        v1-rw (hand/by 1 (hand/voice p1 :v1-rw reweight o1 st3))
        v2-rw (hand/by 2 (hand/voice p2 :v2-rw reweight o2 st3))
        [_ outs-rw _] (run-sends r3-nok base-gate
                                 (hand/her v1-rw v2-rw (hand/by 1 (hand/stands reweight st3 (hand/item v1-rw 0) (hand/item v2-rw 0))))
                                 t3b)
        ;; 6. Duplicate :owner-state facts in 1 act (first valid, second locks or vice versa)
        dup-os (hand/act p1 hand/base :dup-os [:fixed-path]
                         {:facts [(hand/owner-state [[o1 p1 1] [o2 p2 1] [o3 p3 1]] 2 {:signatures true})
                                  (hand/owner-state [[o1 p1 1] [o2 p2 1] [o3 p3 1]] 2 {:signatures true})]})
        v1-dup (hand/by 1 (hand/voice p1 :v1-dup dup-os o1 st3))
        v2-dup (hand/by 2 (hand/voice p2 :v2-dup dup-os o2 st3))
        [_ outs-dup _] (run-sends r3-nok base-gate
                                  (hand/her v1-dup v2-dup (hand/by 1 (hand/stands dup-os st3 (hand/item v1-dup 0) (hand/item v2-dup 0))))
                                  t3b)
        ;; 7. Non-base lane with :signatures false where sole owner has no key (should be unaffected!)
        l-nosig (hand/lane 4 :no-sig-lane {:signatures false})
        [_ [res-nosig] _] (run-sends (assoc mem/empty-record :copy (:copy r0)) lanes-gate (hand/her (:make l-nosig)) t0)]
    (println "  1-act key rotation (sole base owner):     " (:answer res-rot) "| then ending new key:" (:answer res-end-new))
    (println "  p3 ends own key (p1+p2=2 >= T=2):         " (:answer res-p3-end))
    (println "  T-revoke of p2 key (p3 keyless, T=2):     " (mapv :answer outs-rev-T))
    (println "  raise T to 3 (p1+p2 keyed=2 < 3):         " (mapv :answer outs-rT))
    (println "  reweight p3(keyless)=2, T=3 (keyed=2<3):  " (mapv :answer outs-rw))
    (println "  base :signatures false -> end last key:   " (mapv :answer outs-sf) "->" (:answer res-end-sf))
    (println "  duplicate :owner-state in 1 act:          " (mapv :answer outs-dup))
    (println "  non-base lane, unrecorded keyless maker:  " (:answer res-nosig))))

;; ============================================================================
;; B1. :live-way-counts-as-signed-in? and deploy :came-in probes
;; ============================================================================

(defn test-b1-live-way-and-deploy []
  (println "\n=== B1. :live-way-counts-as-signed-in? and deploy :came-in probes ===")
  (let [[r-dep outs-dep t-dep] (run-sends mem/empty-record base-gate hand/first-acts 0)
        _ (assert (every? #(= [:judged :taken] (:answer %)) outs-dep))
        l-copy (assoc mem/empty-record :copy (:copy r-dep))
        p4 (hand/person 4) p5 (hand/person 5)
        ;; 1. Verify deploy :came-in p1 IS in :copy at base-point 1 (and p4 is NOT)
        came-in-p1 (mem/copy-at l-copy [:came-in hand/first-owner] 1)
        came-in-p4 (mem/copy-at l-copy [:came-in p4] (mem/copy-whole-to l-copy))
        ;; 2. Agent, run (:reaction), :system trying to make a lane through live way
        ag (ids/party :agent (ids/agent-id hand/first-owner (hand/uuid-of :ag-b1)))
        run-p (ids/party :run (ids/run-id hand/first-owner (hand/uuid-of :run-b1)))
        make-as (fn [who pk]
                  (let [pick (hand/uuid-of [:pick pk])
                        lid (ids/lane-id who pick)
                        a (hand/act who lid pk [:fixed-path])]
                    (assoc a :facts [{:softland.store/open {}}
                                     {:softland.store/ownership {:person hand/first-owner}}
                                     (hand/owner-state [[(hand/item a 1) hand/first-owner 1]] 1)])))
        [_ [ans-ag] _] (run-sends l-copy lanes-gate (hand/her (make-as ag :ag-make)) 10)
        [_ [ans-run] _] (run-sends l-copy lanes-gate (hand/her (make-as run-p :run-make)) 11)
        [_ [ans-sys] _] (run-sends l-copy lanes-gate (hand/her (make-as :system :sys-make)) 12)
        ;; 3. Unrecorded p4 makes unsigned lane -> taken; p1 makes lane, p4 HERSELF sends owner act seating p4 (with p1's voice)
        l1 (hand/lane 1 :b1-unsigned)
        [r-l1 [ans-l1] t1] (run-sends l-copy lanes-gate (hand/her (:make l1)) 20)
        seat-p4-by-p4 (let [a (hand/act p4 (:lane l1) :seat-p4 [:fixed-path])
                            own4 (hand/item a 0)
                            a (assoc a :facts [{:softland.store/ownership {:person p4}}
                                               (hand/owner-state [[(:own l1) (:who l1) 1] [own4 p4 1]] 2)])
                            v1 (hand/voice (:who l1) :v1-p4 a (:own l1) (:state l1))]
                        [v1 (hand/stands a (:state l1) (hand/item v1 0))])
        [_ outs-p4-self _] (run-sends r-l1 lanes-gate (apply hand/her seat-p4-by-p4) t1)
        ;; 3b. Same self-seating by p4, PLUS also seating unrecorded p5 in same act -> must be refused :code!
        seat-p4-p5 (let [a (hand/act p4 (:lane l1) :seat-p4-p5 [:fixed-path])
                         own4 (hand/item a 0) own5 (hand/item a 1)
                         a (assoc a :facts [{:softland.store/ownership {:person p4}}
                                            {:softland.store/ownership {:person p5}}
                                            (hand/owner-state [[(:own l1) (:who l1) 1] [own4 p4 1] [own5 p5 1]] 2)])
                         v1 (hand/voice (:who l1) :v1-p4p5 a (:own l1) (:state l1))]
                     [v1 (hand/stands a (:state l1) (hand/item v1 0))])
        [_ outs-p4-p5 _] (run-sends r-l1 lanes-gate (apply hand/her seat-p4-p5) t1)
        ;; 3c. Same self-seating by p4 in a SIGNED lane (:signatures true) -> must be refused :code (no key, and unsigned)!
        l1-sig (hand/lane 1 :b1-signed {:signatures true})
        [r-l1s [ans-l1s] t1s] (run-sends l-copy lanes-gate (hand/her (hand/by-base-owner (:make l1-sig))) 30)
        seat-p4-sig (let [a (hand/act p4 (:lane l1-sig) :seat-p4-s [:fixed-path])
                          own4 (hand/item a 0)
                          a (assoc a :facts [{:softland.store/ownership {:person p4}}
                                             (hand/owner-state [[(:own l1-sig) (:who l1-sig) 1] [own4 p4 1]] 2 {:signatures true})])
                          v1 (hand/by-base-owner (hand/voice (:who l1-sig) :v1-p4s a (:own l1-sig) (:state l1-sig)))]
                      [v1 (hand/stands a (:state l1-sig) (hand/item v1 0))])
        [_ outs-p4-sig _] (run-sends r-l1s lanes-gate (apply hand/her seat-p4-sig) t1s)
        ;; 4. Way revoked between door stamp (:base-point) and judging point (place's :reached :base ahead of :base-point)
        ;; Add way2, advance lane fixed-path :reached to point after way1 ended, then send p4 act stamped at old base-point through way1!
        [r-w2 outs-w2 t-w2] (run-sends r-dep base-gate (apply hand/her (hand/policy-acts :add-w2 [(hand/piece :sign-in-way :w2)])) t-dep)
        w2-id (hand/item (second (hand/policy-acts :add-w2 [(hand/piece :sign-in-way :w2)])) 0)
        bp-with-w1 (mem/copy-whole-to r-w2)
        [r-now1 outs-now1 t-now1] (run-sends r-w2 base-gate (apply hand/her (hand/policy-acts :end-w1 [] [hand/way])) t-w2)
        _ (assert (every? #(= [:judged :taken] (:answer %)) (concat outs-w2 outs-now1)))
        bp-no-w1 (mem/copy-whole-to r-now1)
        l-rev-copy (assoc mem/empty-record :copy (:copy r-now1))
        ;; Make lane l1 at bp-no-w1 (using w2) so l1's [:fixed-path] :reached :base = bp-no-w1
        [r-l1-rev [ans-l1-rev] _] (run-sends l-rev-copy lanes-gate [(hand/sent (:make l1) w2-id)] 40)
        ;; Now p4 sends self-seat stamped at bp-with-w1 (when way1 WAS live) using revoked hand/way!
        [v1-r a-r] seat-p4-by-p4
        v1-r-th (hand/stamped (hand/sent v1-r w2-id) {:time 41 :base bp-no-w1 :edition 1})
        r-l1-rev2 (:record (seam/step r-l1-rev lanes-gate v1-r-th))
        a-r-th (hand/stamped (hand/sent a-r hand/way) {:time 42 :base bp-with-w1 :edition 1})
        res-revoked-way (seam/step r-l1-rev2 lanes-gate a-r-th)
        ;; 5. :deploy after lock closed (way added) AND after all ways ended!
        dep-after-way (hand/stamped (hand/sent (hand/came-in 4) :deploy) {:time t-now1 :base 0 :edition 1})
        res-dep-after-way (seam/step r-dep base-gate dep-after-way)
        [r-all-ended outs-ae t-ae] (run-sends r-now1 base-gate
                                              [(hand/sent (hand/by-base-owner (first (hand/policy-acts :end-w2 [] [w2-id]))) w2-id)
                                               (hand/sent (hand/by-base-owner (second (hand/policy-acts :end-w2 [] [w2-id]))) w2-id)]
                                              t-now1)
        ;; Wait: hand/policy-acts already returns signed acts! Use directly:
        [r-all-ended outs-ae t-ae] (run-sends r-now1 base-gate (mapv #(hand/sent % w2-id) (hand/policy-acts :end-w2 [] [w2-id])) t-now1)
        res-dep-all-ended (seam/step r-all-ended base-gate (hand/stamped (hand/sent (hand/came-in 4) :deploy) {:time t-ae :base 0 :edition 1}))
        ;; 6. p2 tries :deploy key right after p1 Act 1 (while deploy lock is still open!)
        [r-after-k1 [ans-k1] _] (run-sends mem/empty-record base-gate [(first hand/first-acts)] 0)
        res-p2-deploy (seam/step r-after-k1 base-gate (hand/stamped (hand/sent (hand/came-in 2) :deploy) {:time 1 :base 0 :edition 1}))]
    (println "  deploy :came-in in :copy -> p1=" came-in-p1 "p4=" came-in-p4)
    (println "  non-person via live way -> agent:" (:answer ans-ag) "| run:" (:answer ans-run) "| system:" (:answer ans-sys))
    (println "  unrecorded p4 self-seats in unsigned lane:             " (mapv :answer outs-p4-self))
    (println "  unrecorded p4 self-seats + unrecorded p5:              " (mapv :answer outs-p4-p5))
    (println "  unrecorded p4 self-seats in signed lane:               " (mapv :answer outs-p4-sig) "(lane make:" (:answer ans-l1s) ")")
    (println "  way revoked between stamp (" bp-with-w1 ") and judging (" bp-no-w1 "):" (:answer res-revoked-way))
    (println "  :deploy after lock closed (way live):                  " (:answer res-dep-after-way))
    (println "  :deploy after all ways ended (ways-ever=true):         " (:answer res-dep-all-ended) "(end-w2:" (mapv :answer outs-ae) ")")
    (println "  p2 :deploy key after p1 Act 1 (lock open):             " (:answer res-p2-deploy))))

;; ============================================================================
;; C1. stands/used-by P1 BUG: destroys :write false / :give true / emptied exact covers
;; ============================================================================

(defn test-c1-used-by-destroys-non-write []
  (println "\n=== C1. stands/used-by destroys :write false / :give true / emptied exact-cover permissions ===")
  (let [[base-rec _] (setup-base 3)
        l-copy (assoc mem/empty-record :copy (:copy base-rec))
        l (hand/lane 1 :c1-exact)
        p1 (:who l) p2 (hand/person 2) p3 (hand/person 3)
        part hand/part-a
        ;; Case 1: g_write = part A {:see true :write true :give false}
        ;;         g_give  = exact A D1 {:see false :write false :give true}
        ;; Act D1: p2 writes a row under g_write AND lends l1 from g_give to p3!
        ;; Wait: content-hex depends on facts & ends (NOT stands-on, NOT picks). Let's build D1 first!
        g-write-act (hand/act p1 (:lane l) :gw part {:stands-on [(:own l)]
                                                     :facts [(hand/given p2 (:own l) (hand/right part true true false))]})
        gw (hand/item g-write-act 0)
        ;; To make g_give cover exact act D1, compute D1's content-hex!
        ;; Wait: D1 references g_give in :from of :lent! Circular?
        ;; No! g_give's ID depends ONLY on (act-id p1 lane :gg) = independent of g_give's content!
        gg-id (ids/item-id (ids/act-id p1 (:lane l) (hand/uuid-of [:pick :gg])) 0)
        ;; Build D1: writes a row AND lends from gg-id to p3 (standing on [gw gg-id])
        d1-act (hand/act p2 (:lane l) :d1 part
                         {:stands-on [gw gg-id]
                          :facts [(hand/row :e1 :k "val")
                                  (hand/lent p3 gg-id {:covers [:exact (second part) (apply str (repeat 64 "0"))] :see false :write false :give false})]})
        ;; Wait: the lend's cover must be within g_give's cover = [:exact part D1]!
        ;; Let's avoid circular digest inside the lend's own cover by doing TWO scenarios:
        ;; Scenario 1A: D1 writes row under gw AND gives/lends? Wait: a lend from an exact cover MUST have the same exact digest, which can't equal its own digest (SHA-256 preimage!).
        ;; What CAN D1 do while standing on gg-id?
        ;; (i) Simply stand on [gw gg-id] while writing row D1 (where gg-id is {:exact D1 :see false :write false :give true} or {:see true :write false :give false})!
        ;; (ii) Even MORE realistic: BEFORE D1, p2 already lent l1 from gg-id to p3 (covering :exact D1 :see false :write false :give false),
        ;;      AND in D1, p2 stands on [gw gg-id] to write row D1 (or narrows/ends something from gg-id)!
        ;;      Then D1 WRONGLY ENDS gg-id, which KILLS l1 (since l1 hangs on gg-id)!!
        d1-row (hand/act p2 (:lane l) :d1-row part
                         {:stands-on [gw gg-id]
                          :facts [(hand/row :e1 :k "hello")]})
        d1-hex (digest/content-hex d1-row)
        ;; Give gg-id with {:covers [:exact part d1-hex] :see false :write false :give true}
        g-give-act (hand/act p1 (:lane l) :gg part
                             {:stands-on [(:own l)]
                              :facts [(hand/given p2 (:own l) {:covers [:exact (second part) d1-hex] :see false :write false :give true})]})
        _ (assert (= gg-id (hand/item g-give-act 0)))
        ;; p2 lends l1 from gg-id to p3 (hanging on gg-id!)
        l1-act (hand/act p2 (:lane l) :l1 part
                         {:stands-on [gg-id]
                          :facts [(hand/lent p3 gg-id {:covers [:exact (second part) d1-hex] :see false :write false :give true})]})
        l1-id (hand/item l1-act 0)
        [r1 outs1 t1] (run-sends l-copy lanes-gate (hand/her (:make l) g-write-act g-give-act l1-act) 10)
        _ (assert (every? #(= [:judged :taken] (:answer %)) outs1) (str "C1 setup failed: " (mapv :answer outs1)))
        ;; Before D1: verify gg-id is NOT ended and p3 CAN still give from l1!
        gg-ended-before (mem/entry r1 (:lane l) [:ended gg-id])
        ;; Now p2 runs D1 standing on [gw gg-id]!
        [r2 [res-d1] t2] (run-sends r1 lanes-gate (hand/her d1-row) t1)
        gg-ended-after (mem/entry r2 (:lane l) [:ended gg-id])
        ;; Now p3 tries to use l1 (which hung on gg-id!) to give to p1 -> FAILS :live because gg-id was wrongly ended!
        p3-use-l1 (hand/act p3 (:lane l) :p3-l1 part
                            {:stands-on [l1-id]
                             :facts [(hand/lent p2 l1-id {:covers [:exact (second part) d1-hex] :see false :write false :give false})]})
        [_ [res-p3-l1] _] (run-sends r2 lanes-gate (hand/her p3-use-l1) t2)

        ;; Scenario 1B: Permission narrowed to :exact D1, then narrowed to :exact D2 (or :part B) -> empty rights!
        ;; Then p2 writes D1 standing on [gw gn-id] -> gn-id is WRONGLY ENDED AND sight/held reports stale :exact D1!
        gn-id (ids/item-id (ids/act-id p1 (:lane l) (hand/uuid-of [:pick :gn])) 0)
        d1b-row (hand/act p2 (:lane l) :d1b-row part {:stands-on [gw gn-id] :facts [(hand/row :e2 :k "world")]})
        d1b-hex (digest/content-hex d1b-row)
        d2-hex (apply str (repeat 64 "b"))
        g-nar-act (hand/act p1 (:lane l) :gn part {:stands-on [(:own l)] :facts [(hand/given p2 (:own l) (hand/right part true true false))]})
        _ (assert (= gn-id (hand/item g-nar-act 0)))
        n1-act (hand/act p1 (:lane l) :n1 part {:stands-on [(:own l)]
                                                :facts [{:softland.store/narrowing {:of gn-id :to {:covers [:exact (second part) d1b-hex] :see true :write true :give false}}}]})
        n2-act (hand/act p1 (:lane l) :n2 part {:stands-on [(:own l)]
                                                :facts [{:softland.store/narrowing {:of gn-id :to {:covers [:exact (second part) d2-hex] :see true :write true :give false}}}]})
        [r-n outs-n t-n] (run-sends r1 lanes-gate (hand/her g-nar-act n1-act n2-act) 30)
        _ (assert (every? #(= [:judged :taken] (:answer %)) outs-n))
        ;; Check sight/held on gn-id BEFORE d1b-row (shows stale :exact d1b-hex on empty permission!)
        rd (fn [k] (case (if (vector? k) (first k) k)
                     :waits? false
                     :entry (mem/entry r-n (:lane l) (second k))
                     :last (mem/last-n (mem/run-of r-n (:lane l) (second k)) (nth k 2))
                     nil))
        held-gn (first (filter #(= gn-id (:id %)) (:held (sight/held rd p2 p2 50))))
        ;; Check stored [:narrowed gn-id]
        narrowed-entry (mem/entry r-n (:lane l) [:narrowed gn-id])
        ;; Now p2 runs d1b-row standing on [gw gn-id]!
        [r-n2 [res-d1b] _] (run-sends r-n lanes-gate (hand/her d1b-row) t-n)
        gn-ended-after (mem/entry r-n2 (:lane l) [:ended gn-id])

        ;; Scenario 1C: Read-only exact cover {:exact D1 :see true :write false :give false}
        gro-id (ids/item-id (ids/act-id p1 (:lane l) (hand/uuid-of [:pick :gro])) 0)
        d1c-row (hand/act p2 (:lane l) :d1c-row part {:stands-on [gw gro-id] :facts [(hand/row :e3 :k "ro")]})
        d1c-hex (digest/content-hex d1c-row)
        g-ro-act (hand/act p1 (:lane l) :gro part {:stands-on [(:own l)]
                                                   :facts [(hand/given p2 (:own l) {:covers [:exact (second part) d1c-hex] :see true :write false :give false})]})
        [r-ro [res-gro] t-ro] (run-sends r1 lanes-gate (hand/her g-ro-act) 50)
        [r-ro2 [res-d1c] _] (run-sends r-ro lanes-gate (hand/her d1c-row) t-ro)
        gro-ended-after (mem/entry r-ro2 (:lane l) [:ended gro-id])]
    (println "  Case 1A (:write false :give true exact cover + hung lend l1):")
    (println "    gg ended before D1=" gg-ended-before "| D1 answer=" (:answer res-d1) "| gg ended AFTER D1=" gg-ended-after)
    (println "    p3 acting on hung lend l1 after D1 ->" (:answer res-p3-l1) "(expected :taken, killed because gg was wrongly ended!)")
    (println "  Case 1B (exact D1 then narrowed to exact D2 -> empty right):")
    (println "    stored [:narrowed gn] :right=" (pr-str (:right narrowed-entry)))
    (println "    sight/held for gn=" (pr-str (select-keys held-gn [:see :write :give :exact])))
    (println "    d1b answer=" (:answer res-d1b) "| emptied gn ended AFTER d1b=" gn-ended-after)
    (println "  Case 1C (read-only exact cover {:see true :write false :give false}):")
    (println "    d1c answer=" (:answer res-d1c) "| read-only gro ended AFTER d1c=" gro-ended-after)))

;; ============================================================================
;; C2. Other RH1 mend edge cases
;; ============================================================================

(defn test-c2-rh1-mend-edges []
  (println "\n=== C2. Other RH1 mend edge cases ===")
  (let [[base-rec _] (setup-base 3)
        l-copy (assoc mem/empty-record :copy (:copy base-rec))
        l (hand/lane 1 :c2-edges)
        p1 (:who l) p2 (hand/person 2) p3 (hand/person 3)
        part hand/part-a part-b hand/part-b
        ;; 1. 3 narrowings in 1 act (including conflicting exact/part), narrowing + ending in 1 act, narrowing lend then lender
        g2-act (hand/act p1 (:lane l) :g2 part {:stands-on [(:own l)] :facts [(hand/given p2 (:own l) (hand/right part true true true))]})
        g2 (hand/item g2-act 0)
        l2-act (hand/act p2 (:lane l) :l2 part {:stands-on [g2] :facts [(hand/lent p3 g2 (hand/right part true true false))]})
        l2 (hand/item l2-act 0)
        [r1 outs1 t1] (run-sends l-copy lanes-gate (hand/her (:make l) g2-act l2-act) 10)
        _ (assert (every? #(= [:judged :taken] (:answer %)) outs1))
        ;; 3 narrowings in 1 act on g2: [part(w=T), part-b(w=T), part(w=T)] -> must leave write=false!
        n3-act (hand/act p1 (:lane l) :n3 part {:stands-on [(:own l)]
                                                :facts [{:softland.store/narrowing {:of g2 :to (hand/right part true true true)}}
                                                        {:softland.store/narrowing {:of g2 :to (hand/right part-b true true true)}}
                                                        {:softland.store/narrowing {:of g2 :to (hand/right part true true true)}}]})
        [r-n3 [ans-n3] t2] (run-sends r1 lanes-gate (hand/her n3-act) t1)
        [_ [ans-p2-w] _] (run-sends r-n3 lanes-gate (hand/her (hand/act p2 (:lane l) :p2w part {:stands-on [g2] :facts [(hand/row :e1 :k "x")]})) t2)
        [_ [ans-p3-w] _] (run-sends r-n3 lanes-gate (hand/her (hand/act p3 (:lane l) :p3w part {:stands-on [l2] :facts [(hand/row :e2 :k "x")]})) t2)
        ;; Narrowing + ending same permission in 1 act
        n-and-e (hand/act p1 (:lane l) :ne part {:stands-on [(:own l)]
                                                 :facts [{:softland.store/narrowing {:of g2 :to (hand/right part true false false)}}]
                                                 :ends [g2]})
        [r-ne [ans-ne] t-ne] (run-sends r1 lanes-gate (hand/her n-and-e) t1)
        [_ [ans-after-ne] _] (run-sends r-ne lanes-gate (hand/her (hand/act p2 (:lane l) :p2ne part {:stands-on [g2] :facts [(hand/row :e3 :k "x")]})) t-ne)
        ;; Narrow lend l2 to exact D1, then narrow lender g2 to exact D2, then narrow g2 back to part -> l2 must fail!
        p3-row1 (hand/act p3 (:lane l) :p3r1 part {:stands-on [l2] :facts [(hand/row :e4 :k "r1")]})
        p3-r1-hex (digest/content-hex p3-row1)
        nl-1 (hand/act p2 (:lane l) :nl1 part {:stands-on [g2] :facts [{:softland.store/narrowing {:of l2 :to {:covers [:exact (second part) p3-r1-hex] :see true :write true :give false}}}]})
        ng-2 (hand/act p1 (:lane l) :ng2 part {:stands-on [(:own l)] :facts [{:softland.store/narrowing {:of g2 :to {:covers [:exact (second part) (apply str (repeat 64 "c"))] :see true :write true :give true}}}]})
        ng-3 (hand/act p1 (:lane l) :ng3 part {:stands-on [(:own l)] :facts [{:softland.store/narrowing {:of g2 :to (hand/right part true true true)}}]})
        [r-ll outs-ll t-ll] (run-sends r1 lanes-gate (hand/her nl-1 ng-2 ng-3 p3-row1) t1)

        ;; 2. Removal by silence with 1 start + 2 ends ([o2, v_old]) in open and closed lane!
        l-sil (hand/lane 1 :c2-sil {:timer 10})
        a-seat2 (hand/act p1 (:lane l-sil) :seat2 [:fixed-path])
        o2 (hand/item a-seat2 0)
        os-sil (hand/owner-state [[(:own l-sil) p1 1] [o2 p2 1]] 2 {:timer 10})
        a-seat2 (assoc a-seat2 :facts [{:softland.store/ownership {:person p2}} os-sil])
        v-seat2 (hand/voice p1 :v-s2 a-seat2 (:own l-sil) (:state l-sil))
        st-sil (hand/item a-seat2 1)
        ;; Cast an extra voice v-old by p1 so p1 can try to end [o2 v-old] in the removal act
        v-old (hand/voice p1 :v-old (hand/act p1 (:lane l-sil) :dummy [:fixed-path]) (:own l-sil) st-sil)
        v-old-id (hand/item v-old 0)
        chal (hand/act p1 (:lane l-sil) :chal [:fixed-path] {:stands-on [(:own l-sil)] :facts [{:softland.store/challenge {:against o2}}]})
        [r-sil outs-sil t-sil] (run-sends l-copy lanes-gate (hand/her (:make l-sil) v-seat2 (hand/stands a-seat2 (:state l-sil) (hand/item v-seat2 0)) v-old chal) 10)
        _ (assert (every? #(= [:judged :taken] (:answer %)) outs-sil))
        ;; Removal by silence (at time 30, well after timer=10): 1 start (owner-state), 2 ends ([o2 v-old-id])!
        rem-2ends (hand/act p1 (:lane l-sil) :rem-2ends [:fixed-path]
                            {:facts [(hand/owner-state [[(:own l-sil) p1 1]] 1 {:timer 10})]
                             :ends [o2 v-old-id]})
        v-rem2 (hand/voice p1 :v-rem2 rem-2ends (:own l-sil) st-sil)
        ;; Run in open lane (t=30)
        [_ outs-rem2-open _] (run-sends r-sil lanes-gate (hand/her v-rem2 (hand/stands rem-2ends st-sil (hand/item v-rem2 0))) 30)
        ;; Run in closed lane (mark :open ended)
        r-sil-closed (mem/apply-puts r-sil [[:entry (:lane l-sil) [:ended (:open l-sil)] 0]])
        [_ outs-rem2-closed _] (run-sends r-sil-closed lanes-gate (hand/her v-rem2 (hand/stands rem-2ends st-sil (hand/item v-rem2 0))) 30)
        ;; Also [owner-state(timer=10), i-am-here] and [owner-state(timer=10), challenge] in closed lane!
        rem-chal (hand/act p1 (:lane l-sil) :rem-chal [:fixed-path]
                           {:stands-on [(:own l-sil)]
                            :facts [(hand/owner-state [[(:own l-sil) p1 1]] 1 {:timer 10})
                                    {:softland.store/challenge {:against o2}}]
                            :ends [o2]})
        v-rc (hand/voice p1 :v-rc rem-chal (:own l-sil) st-sil)
        [_ outs-rc-open _] (run-sends r-sil lanes-gate (hand/her v-rc (hand/stands rem-chal st-sil (hand/item v-rc 0))) 30)
        [_ outs-rc-closed _] (run-sends r-sil-closed lanes-gate (hand/her v-rc (hand/stands rem-chal st-sil (hand/item v-rc 0))) 30)

        ;; 3. seam/arrive: broken rule + >1MiB value, >18MiB act-bytes, AND :number-or-keyword-too-long
        mk-broken (fn [v1 v2]
                    (hand/stamped
                     (first (hand/her (hand/act p2 (:lane l) :brk part
                                                {:stands-on [g2]
                                                 :facts [(hand/row :e9 :k v1) (hand/row :e9 :k v2)]})))
                     {:time 50 :base 0 :edition 1}))
        arr-1mib (seam/arrive (mk-broken (apply str (repeat 1100000 "a")) "y"))
        arr-kw (seam/arrive (mk-broken (keyword (apply str (repeat 65537 "a"))) "y"))
        res-kw (seam/step r1 lanes-gate (mk-broken (keyword (apply str (repeat 65537 "a"))) "y"))
        ;; 18 MiB act-bytes with broken rule (two rows on same cell + 19 rows of 1,000,000 bytes)
        big-facts (into [(hand/row :e9 :k "a") (hand/row :e9 :k "b")]
                        (for [i (range 19)] (hand/row [:big i] :k (apply str (repeat 1000000 "x")))))
        th-18mib (hand/stamped (first (hand/her (hand/act p2 (:lane l) :brk18 part {:stands-on [g2] :facts big-facts})))
                               {:time 51 :base 0 :edition 1})
        arr-18mib (seam/arrive th-18mib)

        ;; 4. Direct voices/speaks-for trusting bogus :src (skipping holder/counts-for check!)
        opts {:voice-dies-with-its-state? false :voice-can-be-lent? false :voice-can-be-taken-back? true
              :wins? (fn [os ids] (<= (:T os) (count ids))) :signed-in? (constantly true) :holds-a-key? (constantly true)}
        s1 {:id :s1 :kind :owner-state :holder :person.1 :holds {:seats [{:ownership :oa :person :person.1 :weight 1}
                                                                         {:ownership :ob :person :person.2 :weight 1}] :T 2}}
        bogus-voice {:id :v1 :kind :voice :holder :person.99 :src :oa :holds {:agrees-to :c1 :given-under :s1}}
        sp (voices/speaks-for opts {:started [s1 bogus-voice] :ended #{}} :c1 bogus-voice)]
    (println "  3 narrowings in 1 act (part -> part-b -> part): ans=" (:answer ans-n3) "| p2 write=" (:answer ans-p2-w) "| p3(lend) write=" (:answer ans-p3-w))
    (println "  narrow + end same perm in 1 act:               ans=" (:answer ans-ne) "| p2 write after=" (:answer ans-after-ne))
    (println "  narrow lend->D1, lender->D2, lender->part:     " (mapv :answer outs-ll))
    (println "  silence removal 1 start + 2 ends ([o2 v-old]): open=" (mapv :answer outs-rem2-open) "| closed=" (mapv :answer outs-rem2-closed))
    (println "  silence removal [os, challenge]:               open=" (mapv :answer outs-rc-open) "| closed=" (mapv :answer outs-rc-closed))
    (println "  seam/arrive broken rule + >1MiB value:         " (pr-str arr-1mib))
    (println "  seam/arrive broken rule + >18MiB act-bytes:    " (pr-str arr-18mib))
    (println "  seam/arrive broken rule + 65537-char keyword:  " (pr-str arr-kw) "| step ans=" (:answer res-kw))
    (println "  direct voices/speaks-for bogus :src (p99->oa): " (pr-str sp))))

;; ============================================================================
;; D1. H4a :chain-ceiling 16 triggers LIVE RH2 #2 1-item level-0 revoke lockout
;; ============================================================================

(defn test-d1-chain-ceiling-lockout []
  (println "\n=== D1. H4a :chain-ceiling 16 triggers LIVE 1-item level-0 revoke lockout (RH2 #2 worsened) ===")
  (let [[r0 t0] (setup-base 4)
        ;; Set base policy :longest-chain-of-lends 12 (allowed now because H4a raised :chain-ceiling 8 -> 16!)
        [r1 outs1 _] (run-sends r0 base-gate (apply hand/her (hand/policy-acts :max12 [(hand/piece :longest-chain-of-lends 12)])) t0)
        _ (assert (every? #(= [:judged :taken] (:answer %)) outs1))
        l-copy (assoc mem/empty-record :copy (:copy r1))
        l (hand/lane 1 :d1-lockout)
        p1 (:who l) p2 (hand/person 2) p3 (hand/person 3) p4 (hand/person 4)
        part hand/part-a
        all-r (hand/right part true true true)
        ;; Give p3 an own permission g-own (what p3 will try to revoke at level 0!) + set limit 10000 on part
        g-own-act (hand/act p1 (:lane l) :g-own part {:stands-on [(:own l)] :facts [(hand/given p3 (:own l) all-r)]})
        g-own (hand/item g-own-act 0)
        lim-act (hand/act p1 (:lane l) :lim part {:stands-on [(:own l)] :facts [(hand/limit 10000)]})
        ;; Build 256 DISJOINT depth-11 lend chains rooted at p3 (each chain: g-own -> l_j_1 -> ... -> l_j_11).
        ;; Depth 11 <= 12 (now legal under H4a's :chain-ceiling 16!).
        ;; Batch by depth (1 act per depth with 256 lends? No, 1 lend per chain at depth 1..11 = 11 acts of 256 lends = only 11 acts!).
        ;; Even cleaner: 256 gives? No, all from g-own (root=p3) -> depth 1 act starts 256 lends from g-own (all 256 in 1 act!),
        ;; depth 2 act stands on those 256 and starts 256 lends (1 from each), ..., depth 11 act starts 256 depth-11 lends!
        ;; Only 11 acts total!
        [chain-acts]
        (loop [d 1 prevs (vec (repeat 256 g-own)) holder p3 acts []]
          (if (> d 11)
            [acts]
            (let [next-holder (if (= holder p3) p4 p3)
                  a (hand/act holder (:lane l) [:depth d] part
                              {:stands-on (vec (distinct prevs))
                               :facts (mapv (fn [src] (hand/lent next-holder src all-r)) prevs)})
                  next-ids (mapv #(hand/item a %) (range 256))]
              (recur (inc d) next-ids next-holder (conj acts a)))))
        [r2 outs2 t2] (run-sends l-copy lanes-gate (apply hand/her (concat [(:make l) g-own-act lim-act] chain-acts)) 10)
        _ (assert (every? #(= [:judged :taken] (:answer %)) outs2)
                  (str "chain setup failed: " (mapv :answer outs2)))
        ;; Now p3 attempts a 1-ITEM LEVEL-0 REVOKE (ending g-own, starts=[], ends=[g-own])!
        revoke-1 (hand/stamped (first (hand/her (hand/act p3 (:lane l) :rev1 part {:stands-on [g-own] :ends [g-own]})))
                               {:time t2 :base (mem/copy-whole-to r2) :edition 1})
        res-dep (seam/step r2 lanes-gate revoke-1)
        ;; Compare pre-H4a (:chain-ceiling 8): depth-9+ chains were refused before H4a!
        [_ outs-c8 _] (run-sends l-copy (gate-of false {:chain-ceiling 8})
                                 (apply hand/her (concat [(:make l) g-own-act lim-act] chain-acts)) 10)]
    (println "  256 disjoint depth-11 lend chains setup (deployed :chain-ceiling 16): all" (count outs2) "acts TAKEN")
    (println "  1-ITEM level-0 revoke ({:facts [] :ends [g-own]}) on deployed 1546126a:")
    (println "    answer=" (pr-str (:answer res-dep)) "why=" (pr-str (:why (:notes res-dep)))
             "reads=" (:reads (:notes res-dep)) "rounds=" (:rounds (:notes res-dep)))
    (println "  pre-H4a (:chain-ceiling 8) chain setup answers:" (frequencies (map :answer outs-c8)))))

;; ============================================================================
;; E1. edition_1.edn digest breakdown
;; ============================================================================

(defn run-ed1 [inputs-override drop-deploy-came-in?]
  (let [{:keys [base lanes]} (pins/fixture 1)
        ed {1 (join/edition-of (merge join/deployed inputs-override))}
        f (fn []
            (let [run-t (fn [rec gate ths]
                          (reduce (fn [[r as] th]
                                    (let [res (seam/step r gate th)] [(:record res) (conj as (:answer res))]))
                                  [rec []] ths))
                  [br ba] (run-t mem/empty-record {:base? true :editions ed} base)
                  [lr la] (run-t (assoc mem/empty-record :copy (:copy br)) {:base? false :editions ed} lanes)]
              {:digest (pins/digest-of ed {:base base :lanes lanes})
               :base-ans ba :lanes-ans la :base-rec br :lanes-rec lr}))]
    (if drop-deploy-came-in?
      (with-redefs [seam/writes (let [orig seam/writes]
                                  (fn [lane pos pt eff have]
                                    (orig lane pos pt (cond-> eff (= :deploy (:way eff)) (dissoc :way)) have)))]
        (f))
      (f))))

(defn test-e1-edition1-pin []
  (println "\n=== E1. edition_1.edn digest breakdown ===")
  (let [fix (pins/fixture 1)
        cur (run-ed1 {} false)
        no-live (run-ed1 {:live-way-counts-as-signed-in? false} false)
        no-dep (run-ed1 {} true)
        both-off (run-ed1 {:live-way-counts-as-signed-in? false} true)
        no-keep (run-ed1 {:keep-base-signed-T? false} false)
        c8 (run-ed1 {:chain-ceiling 8} false)
        base-diffs (keep-indexed (fn [i [a b]] (when (not= a b) [i a b])) (map vector (:base-ans both-off) (:base-ans cur)))
        lane-diffs (keep-indexed (fn [i [a b]] (when (not= a b) [i a b])) (map vector (:lanes-ans both-off) (:lanes-ans cur)))]
    (println "  fixture digest:                      " (:digest fix))
    (println "  1546126a deployed:                   " (:digest cur) "(matches fixture?" (= (:digest fix) (:digest cur)) ")")
    (println "  - :keep-base-signed-T? false:        " (:digest no-keep) "(unchanged?" (= (:digest cur) (:digest no-keep)) ")")
    (println "  - :chain-ceiling 8:                  " (:digest c8) "(unchanged?" (= (:digest cur) (:digest c8)) ")")
    (println "  - :live-way-counts-as-signed-in? F:  " (:digest no-live) "(unchanged?" (= (:digest cur) (:digest no-live)) ")")
    (println "  - deploy :came-in off only:          " (:digest no-dep))
    (println "  - BOTH live-way F + deploy came-in F:" (:digest both-off) "(matches b19682b1 c342a931...?" (= "c342a93188925cfdd742fd92d3c05aea1dadc24e00f750cfd3c36796061c0581" (:digest both-off)) ")")
    (println "  answer diffs (both-off -> deployed): base=" (count base-diffs) "lanes=" (count lane-diffs))
    (when (seq lane-diffs)
      (println "  first 5 lane answer diffs:" (pr-str (take 5 lane-diffs))))
    (let [k-before (set (keys (:entries (:base-rec both-off))))
          k-after (set (keys (:entries (:base-rec cur))))]
      (println "  new base :entries keys added in deployed:" (pr-str (set/difference k-after k-before))))))

(defn -main [& _]
  (test-a1-zero-standing-dos)
  (test-a2-non-owner-revoke-tax)
  (test-a3-keep-base-edges)
  (test-b1-live-way-and-deploy)
  (test-c1-used-by-destroys-non-write)
  (test-c2-rh1-mend-edges)
  (test-d1-chain-ceiling-lockout)
  (test-e1-edition1-pin))

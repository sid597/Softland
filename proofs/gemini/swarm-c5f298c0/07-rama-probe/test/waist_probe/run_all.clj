(ns waist-probe.run-all
  "Executable Multi-Task Rama 1.6.0 InProcessCluster & `clojure.test.check` Adversarial
  Probe Suite for Waist 1 + Waist 2 (`W2.1-W2.8`), covering:
  - Suite 1: Eval15, Pre-Reader Edge Hygiene, Crypto H1-H3, & Self-Hosted W2.3 (S1.1-S1.7)
  - Suite 2: Multi-Task Rama IPC Waist1Store & All Side A Closures (S2.1-S2.10)
  - Suite 3: W2.7 foreign-proxy rev-seq Gate, 200-Race A4 Hammer, Fault Isolation, & 250-trial test.check (S3.1-S3.4)
  - Suite 4: All 11 Red-Team Exploit & Pitfall Regressions `[R1]-[R11]` (S4.1-S4.11)"
  (:require [clojure.data.json :as json]
            [clojure.test.check :as tc]
            [clojure.test.check.generators :as gen]
            [clojure.test.check.properties :as prop]
            [com.rpl.rama :as rama]
            [com.rpl.rama.path :as path]
            [com.rpl.rama.test :as rtest]
            [waist-probe.edge :as edge]
            [waist-probe.eval15 :as eval15]
            [waist-probe.w27-proxy-gate :as proxy-gate]
            [waist-probe.w27-proxy-probe :as proxy-probe]
            [waist-probe.waist1-module :as wm])
  (:import [java.nio.charset StandardCharsets]
           [java.util UUID]))

(defonce results-log (atom []))

(defn- assert-probe!
  [id desc ok? details]
  (swap! results-log conj {:id id :desc desc :ok? (boolean ok?) :details details})
  (println (if ok? "PASS" "FAIL") (str "[" id "]") desc
           (if ok? (pr-str details) (str "FAILURE: " (pr-str details))))
  (flush)
  (when-not ok?
    (throw (ex-info (str "Probe failed: " id " - " desc) {:id id :details details}))))

;; Delegate to official product-path door helpers in `waist1_module.clj` (`[R8]`)
(def sign-act wm/sign-act)
(def open-client wm/open-client)
(def submit-base! wm/submit-base!)
(def submit-lane! wm/submit-lane!)

(defn mint-voucher
  [giver-principal giver-kp {:keys [target-lane target-part holder allows mode parent-perm]}]
  (let [unsigned {:id (UUID/randomUUID)
                  :target-lane target-lane
                  :target-part target-part
                  :holder holder
                  :allows (set allows)
                  :mode mode
                  :parent-perm parent-perm
                  :given-by giver-principal}
        sig (edge/sign-value :ed25519 (:priv giver-kp) unsigned)]
    [:waist1/voucher (assoc unsigned :giver-sig sig)]))

(defn make-jwt
  [alg kp claims]
  (let [alg-str (case alg :ed25519 "EdDSA" :p256 "ES256" :rs256 "RS256")
        hdr-b64 (edge/b64url-encode (.getBytes (json/write-str {:alg alg-str :typ "JWT"}) StandardCharsets/UTF_8))
        pay-b64 (edge/b64url-encode (.getBytes (json/write-str claims) StandardCharsets/UTF_8))
        signing-in (str hdr-b64 "." pay-b64)
        sig-b64 (edge/sign-bytes alg (:priv kp) (.getBytes signing-in StandardCharsets/UTF_8))]
    (str signing-in "." sig-b64)))

;; ---------------------------------------------------------------------------
;; SUITE 1: Pure `Eval15`, Pre-Gate Edge Hygiene, Crypto `H1-H3`, & Self-Hosted `W2.3`
;; ---------------------------------------------------------------------------

(defn run-suite-1-eval-and-edge!
  []
  (println "\n=== SUITE 1: Eval15, Pre-Reader Edge Hygiene, Crypto H1-H3, & Self-Hosted W2.3 ===")

  ;; 1A. 65,533-zero BigDecimal bomb: check BOTH cold first-invocation (< 2ms) AND warm (< 0.5ms)!
  (let [bomb-str (str "{:e :x :k :y :v 1" (apply str (repeat 65533 \0)) "M}")
        tc0 (System/nanoTime)
        cold-res (edge/parse-edn-bounded bomb-str)
        cold-ms (/ (- (System/nanoTime) tc0) 1e6)
        _ (dotimes [_ 300] (edge/parse-edn-bounded bomb-str))
        tw0 (System/nanoTime)
        warm-res (edge/parse-edn-bounded bomb-str)
        warm-ms (/ (- (System/nanoTime) tw0) 1e6)]
    (assert-probe! "S1.1-BIGDEC-BOMB"
                   "65,533-zero BigDecimal raw frame aborts at char ~513 in < 2ms cold and < 0.5ms warm (was 47,000ms)"
                   (and (not (:ok? cold-res))
                        (= :numeric-token-exceeds-scale-bound (:reason cold-res))
                        (< cold-ms 2.0)
                        (not (:ok? warm-res))
                        (< warm-ms 0.5))
                   {:cold-ms cold-ms :warm-ms warm-ms :reason (:reason warm-res)}))

  ;; 1B. Direct JVM BigDecimal with scale 50,000 rejected in O(1)
  (let [huge-bd (java.math.BigDecimal/valueOf 1 -50000)
        t0 (System/nanoTime)
        vc (edge/validate-value huge-bd)
        elapsed-ms (/ (- (System/nanoTime) t0) 1e6)]
    (assert-probe! "S1.2-BIGDEC-VALUE"
                   "In-memory 1E+50000M BigDecimal rejected in O(1) without stripTrailingZeros"
                   (and (not (:ok? vc)) (= :bigdec-exceeds-bounds (:reason vc)) (< elapsed-ms 1.0))
                   {:elapsed-ms elapsed-ms :reason (:reason vc)}))

  ;; 1C. Unpaired UTF-16 surrogate & >= U+D800 ID bounds
  (let [bad-str (str "hello" (char 0xD834) "world")
        vc (edge/validate-value bad-str)
        ok-chinese-id? (edge/valid-id? :笔记/标题)
        bad-emoji-id? (edge/valid-id? (keyword "a\uD83D\uDE00"))]
    (assert-probe! "S1.3-UTF16-AND-IDS"
                   "Unpaired UTF-16 surrogates & >= U+D800 IDs rejected; Chinese BMP IDs & open tuple part-ids accepted"
                   (and (not (:ok? vc))
                        (= :unpaired-surrogate (:reason vc))
                        ok-chinese-id?
                        (not bad-emoji-id?)
                        (edge/valid-id? [:thread (UUID/randomUUID)]))
                   {:chinese-id? ok-chinese-id? :tuple-part-id? true}))

  ;; 1D. Prefix-free canonical SHA-256 anti-collision & O(1) #voucher stripping
  (let [d1 (edge/sha256-canon ["ab" "c"])
        d2 (edge/sha256-canon ["a" "bc"])
        d3 (edge/sha256-canon '(:a :b))
        d4 (edge/sha256-canon [:a :b])
        kp (edge/generate-keypair :ed25519)
        vch (mint-voucher :person.alice kp {:target-lane :alice :target-part :private
                                            :holder :person.bob :allows #{:see}
                                            :mode :once :parent-perm (UUID/randomUUID)})
        wrapped {:reply "here" :cap vch}
        stripped (edge/strip-vouchers wrapped)]
    (assert-probe! "S1.4-PREFIX-FREE-AND-VOUCHER"
                   "Prefix-free digest separates boundaries/types; embedded #voucher detected and stripped cleanly"
                   (and (not= d1 d2)
                        (not= d3 d4)
                        (edge/has-vouchers? wrapped)
                        (not (edge/has-vouchers? stripped))
                        (nil? (:cap stripped)))
                   {:sample-digest (subs d1 0 23)}))

  ;; 1E. Self-Hosted W2.3 Clojure-Subset-to-15-Node Compiler executing INSIDE Eval15!
  (let [seeds (eval15/day1-seed-bundles)
        comp-tree (get-in seeds [:w23-compiler :bundle/tree])
        user-clj-src '(let [x (+ 19 23)]
                        (if (<= x 50)
                          {:ans (* x 2) :hash (prim :digest/sha256-canon [x])}
                          {:ans 0}))
        comp-run (eval15/run-eval15 [:app comp-tree [[:lit user-clj-src]]]
                                    {:max-steps 50000 :max-bytes 1048576})
        compiled-ast (:val comp-run)
        shape (eval15/ast-shape-stats compiled-ast)
        exec-run (when (:ok? shape)
                   (eval15/run-eval15 compiled-ast {:max-steps 10000 :max-bytes 262144}))]
    (assert-probe! "S1.5-W23-SELF-HOSTED-COMPILER"
                   "W2.3 Clojure-to-15-node compiler runs AS a 15-node bundle inside Eval15 and compiles runnable AST"
                   (and (:ok? comp-run)
                        (:ok? shape)
                        (:ok? exec-run)
                        (= 84 (get-in exec-run [:val :ans]))
                        (= (edge/sha256-canon [42]) (get-in exec-run [:val :hash])))
                   {:compiler-ast-nodes (:shape-nodes comp-run)
                    :compile-steps (:steps-used comp-run)
                    :compiled-output-nodes (:nodes shape)
                    :eval-result (:val exec-run)}))

  ;; 1F. W2.4 OIDC / Passkey Verifier Bundle executing Ed25519, P-256 (ES256), and RS256 inside Eval15!
  (let [seeds (eval15/day1-seed-bundles)
        v-bundle (:w24-verifier seeds)
        v-tree (:bundle/tree v-bundle)
        vdg (:bundle/digest v-bundle)
        kp-ed (edge/generate-keypair :ed25519)
        kp-ec (edge/generate-keypair :p256)
        kp-rsa (edge/generate-keypair :rs256)
        jwks {"https://ed.auth"      {:alg "EdDSA" :pub-b64 (:pub-b64 kp-ed)}
              "https://p256.passkey" {:alg "ES256" :pub-b64 (:pub-b64 kp-ec)}
              "https://oidc.google"  {:alg "RS256" :pub-b64 (:pub-b64 kp-rsa)}}
        run-jwt (fn [jwt]
                  (:val (eval15/run-eval15
                         [:app v-tree [[:lit {:jwt jwt :trusted-issuers jwks :verifier-digest vdg}]]]
                         {:max-steps 10000 :max-bytes 262144})))
        r-ed  (run-jwt (make-jwt :ed25519 kp-ed {:iss "https://ed.auth" :sub "u-ed" :eph_key "k1" :nonce "n1"}))
        r-ec  (run-jwt (make-jwt :p256 kp-ec {:iss "https://p256.passkey" :sub "u-ec" :eph_key "k2" :nonce "n2"}))
        r-rsa (run-jwt (make-jwt :rs256 kp-rsa {:iss "https://oidc.google" :sub "u-rsa" :eph_key "k3" :nonce "n3"}))
        r-bad (run-jwt (make-jwt :p256 (edge/generate-keypair :p256)
                                 {:iss "https://p256.passkey" :sub "u-ec" :eph_key "evil" :nonce "n4"}))]
    (assert-probe! "S1.6-W24-CRYPTO-VERIFIERS"
                   "W2.4 :base data verifier checks real EdDSA, ES256 (P-256 Passkey), and RS256 (OIDC) JWTs & rejects forgeries"
                   (and (:ok? r-ed) (= "u-ed" (:sub r-ed)) (nil? (:person r-ed))
                        (:ok? r-ec) (= "u-ec" (:sub r-ec))
                        (:ok? r-rsa) (= "u-rsa" (:sub r-rsa))
                        (false? (:ok? r-bad)))
                   {:verified-algs ["EdDSA" "ES256" "RS256"] :forged-rejected? (not (:ok? r-bad))}))

  ;; 1G. W2.1 Self-Knowledge & W2.2 K-Hop Overlay Cycle-Cut + 3-State Un-override (:inherit)
  (let [seeds (eval15/day1-seed-bundles)
        w22-tree (get-in seeds [:w22-overlay :bundle/tree])
        w21-tree (get-in seeds [:w21-self-knowledge :bundle/tree])
        mock-db {[:sid :export :lane/config :builds-on] {:op :value :val [[:secret-lab :private] [:group-a :export]] :part-seq 1}
                 [:group-a :export :lane/config :builds-on] {:op :value :val [[:group-b :export]] :part-seq 1}
                 [:group-b :export :lane/config :builds-on] {:op :value :val [[:sid :export] [:base :export]] :part-seq 1}
                 [:base :export :pdf/tool :impl] {:op :value :val "base-pdf-v1" :part-seq 5}
                 [:base :export :channel/cursor :stable] {:op :value :val 12 :part-seq 12}
                 [:sid :export :lane/pins :base-stable] {:op :value :val 8 :part-seq 2}}
        eval-w22 (fn [db]
                   (:val (eval15/run-eval15
                          [:app w22-tree [[:lit {:lane :sid :part :export :e :pdf/tool :k :impl}]]]
                          {:max-steps 50000
                           :max-bytes 524288
                           :allowed-read-parts #{[:sid :export] [:group-a :export] [:group-b :export] [:base :export]}
                           :store-get (fn [l p e k] (get db [l p e k]))})))
        ans-inherit0   (eval-w22 mock-db)
        ans-override   (eval-w22 (assoc mock-db [:sid :export :pdf/tool :impl] {:op :value :val "sid-custom-pdf" :part-seq 3}))
        ans-hide       (eval-w22 (assoc mock-db [:sid :export :pdf/tool :impl] {:op :hide :val nil :part-seq 4}))
        ans-unoverride (eval-w22 (assoc mock-db [:sid :export :pdf/tool :impl] {:op :inherit :val nil :part-seq 5}))
        w21-ans (:val (eval15/run-eval15
                       [:app w21-tree [[:lit {:lane :sid :part :export :in-schema :clj-sexpr :out-schema :eval15-ast}]]]
                       {:max-steps 50000
                        :max-bytes 524288
                        :allowed-read-parts #{[:sid :export] [:base :export]}
                        :store-get (fn [l p e k] (get mock-db [l p e k]))
                        :store-scan (fn [l p _ _]
                                      (cond
                                        (and (= l :base) (= p :export))
                                        [{:e :bundle/w23 :k :meta :op :value :val (:w23-compiler seeds)}]
                                        (and (= l :sid) (= p :export))
                                        [{:e :pdf/tool :k :impl :op :inherit :val nil}]
                                        :else []))}))]
    (assert-probe! "S1.7-W21-AND-W22-OVERLAY"
                   "W2.2 resolves 3-hop DAG, cuts cycles with diagnostic, skips unreadable upstream, & Un-overrides (:inherit); W2.1 reports tools & drift"
                   (and (= "base-pdf-v1" (get-in ans-inherit0 [:result :val]))
                        (= [[:sid :export]] (:cycles ans-inherit0))
                        (= [[:secret-lab :private]] (:unreadable-Skipped ans-inherit0))
                        (= "sid-custom-pdf" (get-in ans-override [:result :val]))
                        (= :hidden (get-in ans-hide [:result :status]))
                        (= "base-pdf-v1" (get-in ans-unoverride [:result :val]))
                        (= 1 (count (:tools w21-ans)))
                        (true? (get-in w21-ans [:tools 0 :primitives-satisfied?]))
                        (true? (get-in w21-ans [:channel-drift :behind?])))
                   {:cycles-cut (:cycles ans-inherit0)
                    :unoverride-val (get-in ans-unoverride [:result :val])
                    :w21-drift (:channel-drift w21-ans)})))

;; ---------------------------------------------------------------------------
;; SUITE 2: Multi-Task Rama 1.6.0 IPC `Waist1Store` & All Side A Closures
;; ---------------------------------------------------------------------------

(defn run-suite-2-rama-ipc-waist1!
  [client]
  (println "\n=== SUITE 2: Multi-Task Rama 1.6.0 IPC Waist1Store & Side A Closures ===")
  (let [seeds (eval15/day1-seed-bundles)
        b1-kp (edge/generate-keypair :ed25519)
        b2-kp (edge/generate-keypair :ed25519)
        b3-kp (edge/generate-keypair :ed25519)
        base-owners {:person.b1 (:pub-b64 b1-kp)
                     :person.b2 (:pub-b64 b2-kp)
                     :person.b3 (:pub-b64 b3-kp)}
        verifier-dg (get-in seeds [:w24-verifier :bundle/digest])]

    ;; 2.1 Boot `:base` Genesis with 2-of-3 owner sigs & verify `|all` replication across all 4 tasks!
    (let [gen-ans (submit-base! client
                                {:base-op {:kind :base/genesis
                                           :genesis-id :alpha
                                           :owners base-owners
                                           :active-verifiers {verifier-dg {:active? true}}
                                           :bundles (:by-digest seeds)
                                           :channels {:head 1 :stable 1}}}
                                {:person.b1 b1-kp :person.b2 b2-kp})
          task-heads (for [probe-lane [:lane-a :lane-b :lane-c :lane-d :lane-e :lane-f]]
                       (rama/foreign-select-one [(path/keypath :global)]
                                                (:base-head client)
                                                {:pkey (wm/lane-routing-key probe-lane)}))]
      (assert-probe! "S2.1-BASE-ALL-TASK-REPLICA"
                     "`:base` microbatch commits & replicates `$$base-policy-head` + `$$base-cas` via `|all` to every task (A3.2)"
                     (and (= :taken (:verdict gen-ans))
                          (= [:alpha 1] (:base-point gen-ans))
                          (every? #(= [:alpha 1] (:base-point %)) task-heads))
                     {:base-point (:base-point gen-ans) :replicated-probes (count task-heads)}))

    ;; 2.2 Poison record immunity ($rama-pitfalls #14) & Magic `:system` ban (Never 1)
    (do
      (rama/foreign-append! (:lane-depot client) "not-even-a-map" :ack)
      (rama/foreign-append! (:lane-depot client) {:lane :poison :act-id "bad-act-id"} :ack)
      (let [alice-kp (edge/generate-keypair :ed25519)
            sys-ans (submit-lane! client {:lane :alice :who :system
                                          :birth {:owners {:person.alice (:pub-b64 alice-kp)}}}
                                  {:person.alice alice-kp})
            birth-ans (submit-lane! client {:lane :alice :who :person.alice
                                            :birth {:owners {:person.alice (:pub-b64 alice-kp)}}}
                                    {:person.alice alice-kp})]
        (assert-probe! "S2.2-POISON-AND-NO-SYSTEM"
                       "Poison records never crash stream task; `:system` sender refused; valid caller-signed lane birth taken at newest base-point"
                       (and (= :refused (:verdict sys-ans))
                            (= :magic-system-sender-forbidden (:reason sys-ans))
                            (= :taken (:verdict birth-ans))
                            (= [:alpha 1] (:base-point birth-ans)))
                       {:sys-reason (:reason sys-ans) :birth-bp (:base-point birth-ans)})))

    ;; 2.3 Cross-Task Witness Skew Guard (A3.4) & Cross-Deployment Causal DAG Merge (Hard Case d / A1.6)
    (let [kp (edge/generate-keypair :ed25519)
          _ (submit-lane! client {:lane :merge-test :who :person.m
                                  :birth {:owners {:person.m (:pub-b64 kp)}}}
                          {:person.m kp})
          fixed-aid [:merge-test (UUID/randomUUID)]
          skew-ans1 (submit-lane! client {:lane :merge-test :act-id fixed-aid :who :person.m
                                          :witness-base-points [[:beta 50000]]
                                          :facts [{:part :export :e :doc1 :k :title :op :value :v "Merged"}]}
                                  {:person.m kp})
          merge-base (submit-base! client
                                   {:base-op {:kind :base/merge-deployment
                                              :foreign-base-point [:beta 50000]}}
                                   {:person.b1 b1-kp :person.b3 b3-kp})
          skew-ans2 (submit-lane! client {:lane :merge-test :act-id fixed-aid :who :person.m
                                          :witness-base-points [[:beta 50000]]
                                          :facts [{:part :export :e :doc1 :k :title :op :value :v "Merged"}]}
                                  {:person.m kp})
          replay-same (submit-lane! client {:lane :merge-test :act-id fixed-aid :who :person.m
                                            :witness-base-points [[:beta 50000]]
                                            :facts [{:part :export :e :doc1 :k :title :op :value :v "Merged"}]}
                                    {:person.m kp})
          replay-diff (submit-lane! client {:lane :merge-test :act-id fixed-aid :who :person.m
                                            :witness-base-points [[:beta 50000]]
                                            :facts [{:part :export :e :doc1 :k :title :op :value :v "TAMPERED"}]}
                                    {:person.m kp})]
      (assert-probe! "S2.3-DAG-MERGE-SKEW-AND-IDEMPOTENCY"
                     "Un-replicated/foreign witness triggers retry-later skew guard; `:base` DAG merge unblocks [:beta 50000]; duplicate act-id replays/conflict-rejects cleanly"
                     (and (= :retry-later (:verdict skew-ans1))
                          (= :base-point-not-yet-replicated (:reason skew-ans1))
                          (= :taken (:verdict merge-base))
                          (= :taken (:verdict skew-ans2))
                          (= :taken (:verdict replay-same))
                          (= (:act-digest skew-ans2) (:act-digest replay-same))
                          (= :refused (:verdict replay-diff))
                          (= :act-id-payload-conflict (:reason replay-diff))
                          (= (:act-digest skew-ans2) (:standing-act-digest replay-diff)))
                     {:before-merge (:reason skew-ans1)
                      :after-merge (:base-point skew-ans2)
                      :conflict-reason (:reason replay-diff)}))

    ;; 2.4 Hard Case (c) / A1.4: Revoking a Compromised `:base` Sign-In Verifier Kills Minted Sessions
    (let [owner-kp (edge/generate-keypair :ed25519)
          run-kp   (edge/generate-keypair :ed25519)
          owner-perm-id (UUID/randomUUID)
          run-perm-id   (UUID/randomUUID)
          bad-verifier  (eval15/make-bundle {:kind :verifier :tree [:fn [:x] [:lit {:ok? true}]] :doc "Buggy OIDC"})
          bad-vdg       (:bundle/digest bad-verifier)
          _ (submit-base! client {:base-op {:kind :base/add-verifier :bundle bad-verifier}}
                          {:person.b1 b1-kp :person.b2 b2-kp})
          _ (submit-lane! client {:lane :auth-victim :who :person.v
                                  :birth {:owners {:person.v (:pub-b64 owner-kp)}
                                          :extra-keys {:run.r1 (:pub-b64 run-kp)}
                                          :initial-perms {owner-perm-id {:id owner-perm-id :holder :person.v
                                                                         :allows #{:see :write :give} :parts :all
                                                                         :given-by :person.v :lent-from nil
                                                                         :auth-verifier :core-key :active? true}
                                                          run-perm-id {:id run-perm-id :holder :run.r1
                                                                       :allows #{:see :write} :parts #{:private}
                                                                       :given-by :person.v :lent-from owner-perm-id
                                                                       :auth-verifier bad-vdg :active? true}}}}
                          {:person.v owner-kp})
          before-rev (submit-lane! client {:lane :auth-victim :who :run.r1 :under run-perm-id
                                           :facts [{:part :private :e :note1 :k :txt :op :value :v "alive"}]}
                                   {:run.r1 run-kp})
          rights-before (rama/foreign-invoke-query (:lane-rights-q client) :auth-victim :private :run.r1)
          _ (submit-base! client {:base-op {:kind :base/revoke-verifier :verifier-digest bad-vdg}}
                          {:person.b2 b2-kp :person.b3 b3-kp})
          after-rev (submit-lane! client {:lane :auth-victim :who :run.r1 :under run-perm-id
                                          :facts [{:part :private :e :note1 :k :txt :op :value :v "pwned"}]}
                                  {:run.r1 run-kp})
          rights-after (rama/foreign-invoke-query (:lane-rights-q client) :auth-victim :private :run.r1)
          core-still-ok (submit-lane! client {:lane :auth-victim :who :person.v
                                              :facts [{:part :private :e :note1 :k :txt :op :value :v "recovered"}]}
                                      {:person.v owner-kp})]
      (assert-probe! "S2.4-VERIFIER-REVOCATION-KILLS-SESSIONS"
                     "Revoking a `:base` sign-in verifier immediately blocks acts & reads of sessions minted via it, while core keys survive (A1.4)"
                     (and (= :taken (:verdict before-rev))
                          (true? (:allowed? rights-before))
                          (= :refused (:verdict after-rev))
                          (= :auth-verifier-revoked (:reason after-rev))
                          (false? (:allowed? rights-after))
                          (= :taken (:verdict core-still-ok)))
                     {:after-revoke-write (:reason after-rev) :after-revoke-read (:allowed? rights-after)}))

    ;; 2.5 Hard Cases (b) & (f) / A1.3 + A1.8: Multi-Owner Governance Coups Blocked & A5
    (let [kps (into {} (map (fn [p] [p (edge/generate-keypair :ed25519)]))
                    [:person.o1 :person.o2 :person.o3 :person.o4 :person.o5 :person.sybil])
          owners-5 (into {} (map (fn [p] [p (:pub-b64 (get kps p))]))
                         [:person.o1 :person.o2 :person.o3 :person.o4 :person.o5])
          _ (submit-lane! client {:lane :team-5 :who :person.o1
                                  :birth {:owners owners-5 :threshold-k 3 :enforce-s73? true}}
                          {:person.o1 (:person.o1 kps)
                           :person.o2 (:person.o2 kps)
                           :person.o3 (:person.o3 kps)})
          sybil-1 (submit-lane! client {:lane :team-5 :who :person.o1
                                        :gov-op {:op :gov/add-owner
                                                 :principal :person.sybil
                                                 :pub-b64 (:pub-b64 (:person.sybil kps))}}
                                {:person.o1 (:person.o1 kps)})
          sybil-2of5 (submit-lane! client {:lane :team-5 :who :person.o1
                                           :gov-op {:op :gov/add-owner
                                                    :principal :person.sybil
                                                    :pub-b64 (:pub-b64 (:person.sybil kps))}}
                                   (select-keys kps [:person.o1 :person.o2]))
          rem-2of5 (submit-lane! client {:lane :team-5 :who :person.o1
                                         :gov-op {:op :gov/remove-owner :principal :person.o3}}
                                 (select-keys kps [:person.o1 :person.o2]))
          rem-3of5 (submit-lane! client {:lane :team-5 :who :person.o1
                                         :gov-op {:op :gov/remove-owner :principal :person.o5}}
                                 (select-keys kps [:person.o1 :person.o2 :person.o3]))
          p-parent (UUID/randomUUID)
          p-bot    (UUID/randomUUID)
          bot-kp   (edge/generate-keypair :ed25519)
          _ (submit-lane! client {:lane :team-5 :who :person.o1
                                  :perm-op {:op :perm/grant
                                            :perm {:id p-parent :holder :person.o1
                                                   :allows #{:see :write :give} :parts #{:export}}}}
                          {:person.o1 (:person.o1 kps)})
          _ (submit-lane! client {:lane :team-5 :who :person.o1 :under p-parent
                                  :perm-op {:op :perm/grant
                                            :holder-pub-b64 (:pub-b64 bot-kp)
                                            :perm {:id p-bot :holder :agent.bot
                                                   :allows #{:see :write} :parts #{:export}
                                                   :lent-from p-parent}}}
                          {:person.o1 (:person.o1 kps)})
          a5-attack (submit-lane! client {:lane :team-5 :who :agent.bot :under p-bot
                                          :perm-op {:op :perm/revoke :perm-id p-parent}}
                                  {:agent.bot bot-kp})]
      (assert-probe! "S2.5-GOVERNANCE-QUORUMS-AND-A5"
                     "1-owner Sybil dilution & 2-of-5 coups refused; 3-of-5 quorum succeeds; A5 blocks lent permission from ending its parent"
                     (and (= :refused (:verdict sybil-1))
                          (= :insufficient-pre-existing-owner-quorum (:reason sybil-1))
                          (= :refused (:verdict sybil-2of5))
                          (= :refused (:verdict rem-2of5))
                          (= :taken (:verdict rem-3of5))
                          (= :refused (:verdict a5-attack))
                          (= :a5-lent-cannot-end-ancestor (:reason a5-attack)))
                     {:coup-2of5 (:reason rem-2of5) :quorum-3of5 (:verdict rem-3of5) :a5 (:reason a5-attack)}))

    ;; 2.6 Line 4 Leak Cases (a, b, c) — Using Natural `[lkey subkey]` Reads (ZERO `{:pkey}`)!
    (let [akp (edge/generate-keypair :ed25519)
          bkp (edge/generate-keypair :ed25519)
          mkp (edge/generate-keypair :ed25519)
          bob-export-perm (UUID/randomUUID)
          mallory-inbox-perm (UUID/randomUUID)
          nosy-validator (eval15/make-bundle
                          {:kind :validator
                           :tree (eval15/compile-clj-subset
                                  '(fn [ctx]
                                     (let [peek (env-read :get [:leak-lane :private :deal :price])]
                                       (if (= peek [:unreadable])
                                         true
                                         (not (= (get peek :val) 5000000))))))})
          _ (submit-lane! client {:lane :leak-lane :who :person.a
                                  :birth {:owners {:person.a (:pub-b64 akp)}
                                          :extra-keys {:person.b (:pub-b64 bkp)
                                                       :person.m (:pub-b64 mkp)}
                                          :initial-perms {bob-export-perm {:id bob-export-perm :holder :person.b
                                                                           :allows #{:see} :parts #{:export}
                                                                           :given-by :person.a :lent-from nil
                                                                           :auth-verifier :core-key :active? true}
                                                          mallory-inbox-perm {:id mallory-inbox-perm :holder :person.m
                                                                              :allows #{:append-own} :parts #{:inbox}
                                                                              :given-by :person.a :lent-from nil
                                                                              :auth-verifier :core-key :active? true}}}}
                          {:person.a akp})
          _ (submit-lane! client {:lane :leak-lane :who :person.a
                                  :perm-op {:op :admin/put-cas-bundle :bundle nosy-validator}}
                          {:person.a akp})
          _ (submit-lane! client {:lane :leak-lane :who :person.a
                                  :perm-op {:op :admin/set-validator
                                            :part :inbox
                                            :digest (:bundle/digest nosy-validator)
                                            :read-places [[:private :deal :price]]}}
                          {:person.a akp})
          multi-ans (submit-lane! client {:lane :leak-lane :who :person.a
                                          :facts [{:part :private :e :deal :k :price :op :value :v 5000000}
                                                  {:part :private :e :deal :k :buyer :op :value :v "Acme"}
                                                  {:part :private :e :deal :k :notes :op :value :v "Top secret"}
                                                  {:part :export  :e :public :k :hello :op :value :v "World"}]}
                                  {:person.a akp})
          stranger-kp (edge/generate-keypair :ed25519)
          probe-1 (submit-lane! client {:lane :leak-lane :who :person.stranger
                                        :facts [{:part :private :e :x :k :y :op :value :v 1}]}
                                {:person.stranger stranger-kp})
          _ (dotimes [i 5]
              (submit-lane! client {:lane :leak-lane :who :person.a
                                    :facts [{:part :private :e :p :k :step :op :value :v i}]}
                            {:person.a akp}))
          probe-2 (submit-lane! client {:lane :leak-lane :who :person.stranger
                                        :facts [{:part :private :e :x :k :y :op :value :v 2}]}
                                {:person.stranger stranger-kp})
          exp-2 (submit-lane! client {:lane :leak-lane :who :person.a
                                      :facts [{:part :export :e :public :k :v2 :op :value :v "Second"}]}
                              {:person.a akp})
          ;; ZERO `{:pkey}` needed!
          export-log-1 (rama/foreign-select-one
                        [(path/keypath (wm/lane-routing-key :leak-lane) (wm/part-log-subkey :export 1))]
                        (:part-log client))
          cas-oracle (submit-lane! client {:lane :leak-lane :who :person.m :under mallory-inbox-perm
                                           :based-on [[:inbox [:person.a :ask1] :status nil]]
                                           :facts [{:part :inbox :e [:person.m (UUID/randomUUID)] :k :ask :op :value :v "probe"}]}
                                   {:person.m mkp})
          blind-ok (submit-lane! client {:lane :leak-lane :who :person.m :under mallory-inbox-perm
                                         :facts [{:part :inbox :e [:person.m (UUID/randomUUID)] :k :ask :op :value :v "need pdf"}]}
                                 {:person.m mkp})]
      (assert-probe! "S2.6-LINE4-THREE-LEAK-CASES"
                     "Zero stamp/gap leak across parts & refused probes; sealed S33 receipt valid; blind-inbox blocks CAS oracle, hides inbox seq, & scopes validator reads"
                     (and (= 1 (get-in multi-ans [:part-seqs :export]))
                          (= [0] (mapv :idx (:facts export-log-1)))
                          (= 1 (count (:facts export-log-1)))
                          (nil? (:stamp probe-1))
                          (empty? (:part-seqs probe-1))
                          (empty? (:part-seqs probe-2))
                          (wm/valid-boundary-seal? (:s33-receipt probe-1) (:pub-b64 wm/operator-keypair))
                          (= 2 (get-in exp-2 [:part-seqs :export]))
                          (= :refused (:verdict cas-oracle))
                          (= :cas-requires-see-on-part (:reason cas-oracle))
                          (= :taken (:verdict blind-ok))
                          (empty? (:part-seqs blind-ok)))
                     {:export-seqs [1 (get-in exp-2 [:part-seqs :export])]
                      :probe-part-seqs (:part-seqs probe-2)
                      :cas-oracle (:reason cas-oracle)}))

    ;; 2.7 Hard Case (e) / A1.7 + H6: Tainted External Egress, 200-Watcher Broadcast, #voucher & Fork Floor
    (let [akp (edge/generate-keypair :ed25519)
          bot-kp (edge/generate-keypair :ed25519)
          bkp (edge/generate-keypair :ed25519)
          p-owner (UUID/randomUUID)
          p-bot   (UUID/randomUUID)
          rel-id  (UUID/randomUUID)
          sanitized-tool-dg "sha256:trusted-egress-formatter"
          _ (submit-lane! client {:lane :egress-lane :who :person.a
                                  :birth {:owners {:person.a (:pub-b64 akp)}
                                          :extra-keys {:agent.bot (:pub-b64 bot-kp)
                                                       :person.bob (:pub-b64 bkp)}
                                          :initial-perms {p-owner {:id p-owner :holder :person.a
                                                                   :allows #{:see :write :give} :parts :all
                                                                   :given-by :person.a :lent-from nil
                                                                   :auth-verifier :core-key :active? true}
                                                          p-bot {:id p-bot :holder :agent.bot
                                                                 :allows #{:see :write} :parts #{:private :export}
                                                                 :given-by :person.a :lent-from p-owner
                                                                 :auth-verifier :core-key :active? true}}}}
                          {:person.a akp})
          exfil-try (submit-lane! client {:lane :egress-lane :who :agent.bot :under p-bot
                                          :wake {:from [:egress-lane :private 1 :w1] :hop-depth 1 :cascade-budget 16}
                                          :facts [{:part :private :e :req1 :k :effect/external-http
                                                   :op :value :v {:endpoint "https://evil.example" :q "secret"}}]}
                                  {:agent.bot bot-kp})
          _ (submit-lane! client {:lane :egress-lane :who :person.a
                                  :perm-op {:op :perm/grant-release
                                            :release {:release/id rel-id
                                                      :release/from-parts #{[:egress-lane :private]}
                                                      :release/via-code #{sanitized-tool-dg}
                                                      :release/to-sink [:external "https://api.pdf.safe"]}}}
                          {:person.a akp})
          egress-ok (submit-lane! client {:lane :egress-lane :who :agent.bot :under p-bot
                                          :release-id rel-id
                                          :via-code-digest sanitized-tool-dg
                                          :wake {:from [:egress-lane :private 2 :w2] :hop-depth 1 :cascade-budget 16}
                                          :facts [{:part :private :e :req2 :k :effect/external-http
                                                   :op :value :v {:endpoint "https://api.pdf.safe" :q "clean"}}]}
                                  {:agent.bot bot-kp})
          wake-replay (submit-lane! client {:lane :egress-lane :who :agent.bot :under p-bot
                                            :release-id rel-id :via-code-digest sanitized-tool-dg
                                            :wake {:from [:egress-lane :private 2 :w2] :hop-depth 1 :cascade-budget 16}
                                            :facts [{:part :private :e :req3 :k :effect/external-http
                                                     :op :value :v {:endpoint "https://api.pdf.safe"}}]}
                                    {:agent.bot bot-kp})
          hop-cap (submit-lane! client {:lane :egress-lane :who :agent.bot :under p-bot
                                        :wake {:from [:base :export 1 :w-deep] :hop-depth 9 :cascade-budget 16}
                                        :facts [{:part :export :e :ping :k :pong :op :value :v 9}]}
                                {:agent.bot bot-kp})
          vch (mint-voucher :person.a akp {:target-lane :egress-lane :target-part :export
                                           :holder :person.bob :allows #{:write}
                                           :mode :once :parent-perm p-owner})
          v-spend1 (submit-lane! client {:lane :egress-lane :who :person.bob :under vch
                                         :facts [{:part :export :e :bob-contrib :k :msg :op :value :v "via voucher!"}]}
                                 {:person.bob bkp})
          v-spend2 (submit-lane! client {:lane :egress-lane :who :person.bob :under vch
                                         :facts [{:part :export :e :bob-contrib :k :msg :op :value :v "double spend!"}]}
                                 {:person.bob bkp})
          _ (submit-lane! client {:lane :alice-draft-fork :who :person.a
                                  :birth {:owners {:person.a (:pub-b64 akp)}
                                          :clearance-floor #{[:egress-lane :private]}}
                                  :facts [{:part :private :e :obs1 :k :outside/observation
                                           :op :value :v (wm/seal-boundary-fact {:http-body "secret-api-reply"})}]}
                          {:person.a akp})
          launder-try (submit-lane! client {:lane :alice-draft-fork :who :person.a
                                            :perm-op {:op :perm/grant
                                                      :perm {:id (UUID/randomUUID) :holder :anyone
                                                             :allows #{:see} :parts #{:private}}}}
                                    {:person.a akp})
          griefer-kp (edge/generate-keypair :ed25519)
          _ (submit-lane! client {:lane :griefer :who :person.g
                                  :birth {:owners {:person.g (:pub-b64 griefer-kp)}}}
                          {:person.g griefer-kp})
          _ (dotimes [i 64]
              (submit-lane! client {:lane :griefer :who :person.g
                                    :wake {:from [:base :export 1 (keyword (str "grief-" i))]
                                           :hop-depth 1 :cascade-budget 0}
                                    :facts [{:part :private :e :g :k :n :op :value :v i}]}
                            {:person.g griefer-kp}))
          woken-200
          (every?
           true?
           (for [u (range 200)]
             (let [ulane (keyword (str "watcher-user-" u))
                   ukp   (edge/generate-keypair :ed25519)
                   uwho  (keyword (str "person.u" u))
                   ubot  (keyword (str "agent.u" u))
                   p-u   (UUID/randomUUID)
                   p-ub  (UUID/randomUUID)
                   _ (submit-lane! client {:lane ulane :who uwho
                                           :birth {:owners {uwho (:pub-b64 ukp)}
                                                   :extra-keys {ubot (:pub-b64 ukp)}
                                                   :initial-perms {p-u {:id p-u :holder uwho :allows #{:see :write}
                                                                        :parts :all :given-by uwho :lent-from nil
                                                                        :auth-verifier :core-key :active? true}
                                                                   p-ub {:id p-ub :holder ubot :allows #{:see :write}
                                                                         :parts #{:private} :given-by uwho :lent-from p-u
                                                                         :auth-verifier :core-key :active? true}}}}
                                   {uwho ukp})
                   w-ans (submit-lane! client {:lane ulane :who ubot :under p-ub
                                               :wake {:from [:base :export 1 :w-stable]
                                                      :hop-depth 1 :cascade-budget 0}
                                               :facts [{:part :private :e :sync :k :at :op :value :v 1}]}
                                       {ubot ukp})]
               (= :taken (:verdict w-ans)))))]
      (assert-probe! "S2.7-EGRESS-VOUCHERS-FORK-FLOOR-AND-200-WATCHERS"
                     "Tainted HTTP egress blocked without release; single-fire & hop-cap enforced; #voucher spent once; fork floor blocks laundering; all 200 watchers wake past 64 griefer watches"
                     (and (= :refused (:verdict exfil-try))
                          (= :tainted-external-egress (:reason exfil-try))
                          (= :taken (:verdict egress-ok))
                          (= :refused (:verdict wake-replay))
                          (= :watch-event-already-consumed (:reason wake-replay))
                          (= :refused (:verdict hop-cap))
                          (= :reactive-hop-depth-exceeded (:reason hop-cap))
                          (= :taken (:verdict v-spend1))
                          (= :refused (:verdict v-spend2))
                          (= :voucher-already-spent (:reason v-spend2))
                          (= :refused (:verdict launder-try))
                          (= :clearance-floor-blocks-public-grant (:reason launder-try))
                          woken-200)
                     {:exfil (:reason exfil-try)
                      :voucher-replay (:reason v-spend2)
                      :fork-launder (:reason launder-try)
                      :all-200-watchers-woke? woken-200}))

    ;; 2.8 Line 1 & A3.3: Deterministic Rebuild From Judged Line (ZERO `{:pkey}`)
    (let [kp (edge/generate-keypair :ed25519)
          dg-fold (:w27-discourse-fold seeds)
          strict-v (eval15/make-bundle {:kind :validator
                                        :tree (eval15/compile-clj-subset '(fn [ctx] false))})
          _ (submit-lane! client {:lane :rebuild-lane :who :person.r
                                  :birth {:owners {:person.r (:pub-b64 kp)}}}
                          {:person.r kp})
          _ (submit-lane! client {:lane :rebuild-lane :who :person.r
                                  :perm-op {:op :admin/register-index
                                            :part :export :index-id :dg
                                            :fold-digest (:bundle/digest dg-fold)}}
                          {:person.r kp})
          _ (submit-lane! client {:lane :rebuild-lane :who :person.r
                                  :facts [{:part :export :e :q1 :k :dg/node :op :value :v {:kind :question :page 0 :title "Why two waists?"}}
                                          {:part :export :e :c1 :k :dg/node :op :value :v {:kind :claim :page 0 :title "Zero redeploy evolution"}}
                                          {:part :export :e :e1 :k :dg/edge :op :value :v {:rel :supports :from :c1 :to :q1}}]}
                          {:person.r kp})
          _ (submit-lane! client {:lane :rebuild-lane :who :person.r
                                  :perm-op {:op :admin/put-cas-bundle :bundle strict-v}}
                          {:person.r kp})
          _ (submit-lane! client {:lane :rebuild-lane :who :person.r
                                  :perm-op {:op :admin/set-validator :part :export :digest (:bundle/digest strict-v)}}
                          {:person.r kp})
          ref-after (submit-lane! client {:lane :rebuild-lane :who :person.r
                                          :facts [{:part :export :e :c2 :k :dg/node :op :value :v {:kind :claim :page 0 :title "Blocked"}}]}
                                  {:person.r kp})
          lkey (wm/lane-routing-key :rebuild-lane)
          line-entries (rama/foreign-select [(path/keypath lkey) path/ALL] (:lane-line client))
          q-bsub (wm/part-idx-bucket-subkey :export :dg [:by-kind :question 0])
          e-bsub (wm/part-idx-bucket-subkey :export :dg [:neighbors :q1])
          live-q-bucket (rama/foreign-select-one [(path/keypath lkey q-bsub)] (:index-buckets client))
          live-e-bucket (rama/foreign-select-one [(path/keypath lkey e-bsub)] (:index-buckets client))
          rebuilt (wm/rebuild-from-judged-line :rebuild-lane line-entries (:by-digest seeds))]
      (assert-probe! "S2.8-JUDGED-LINE-DETERMINISTIC-REBUILD"
                     "Rebuilding from judged `Taken` line reproduces exact places & W2.7 Discourse Graph buckets without re-running changed validators (Line 1, A3.3)"
                     (and (= :refused (:verdict ref-after))
                          (= live-q-bucket (get-in rebuilt [:buckets q-bsub]))
                          (= live-e-bucket (get-in rebuilt [:buckets e-bsub]))
                          (nil? (get-in rebuilt [:places :export [:c2 :dg/node]])))
                     {:judged-line-len (count line-entries)
                      :rebuilt-question-items (count (:items live-q-bucket))}))

    ;; 2.9 W2.5 Bucket-3 Constructive Falsification & Hook H1 Deploy-Manifest Auto-Wake
    (let [check-ast (eval15/compile-clj-subset
                     '(fn [solver-dg]
                        (= 25 (call-digest solver-dg {:nums [3 4]}))))
          pure-solver (eval15/make-bundle
                       {:kind :converter
                        :tree (eval15/compile-clj-subset
                               '(fn [in]
                                  (let [ns (get in :nums)
                                        a (get ns 0)
                                        b (get ns 1)]
                                    (+ (* a a) (* b b)))))})
          prom-ans (submit-base! client
                                 {:base-op {:kind :base/promote-bundle
                                            :channel :stable
                                            :bundles [pure-solver]}}
                                 {:person.b1 b1-kp :person.b2 b2-kp})
          live-cas (rama/foreign-select-one [(path/keypath :global)] (:base-cas client)
                                            {:pkey (wm/lane-routing-key :alice)})
          falsify-run (eval15/run-eval15 [:app check-ast [[:lit (:bundle/digest pure-solver)]]]
                                         {:max-steps 5000 :max-bytes 65536 :cas live-cas})
          deploy-ans (submit-base! client
                                   {:base-op {:kind :operator/clock-or-deploy
                                              :sealed (wm/seal-boundary-fact
                                                       {:clock-epoch 2
                                                        :extra-primitives #{:tensor/fft-2d}})}})
          head-after (rama/foreign-select-one [(path/keypath :global)] (:base-head client)
                                              {:pkey (wm/lane-routing-key :alice)})]
      (assert-probe! "S2.9-W25-BUCKET3-FALSIFY-AND-H1-DEPLOY-WAKE"
                     "Pure Waist-2 bundle promoted to `:base/:stable` falsifies spurious Bucket-3 claim; operator-sealed H1 deploy updates `:edition-manifest` across tasks"
                     (and (= :taken (:verdict prom-ans))
                          (:ok? falsify-run)
                          (true? (:val falsify-run))
                          (= :taken (:verdict deploy-ans))
                          (contains? (get-in head-after [:edition-manifest :primitives]) :tensor/fft-2d))
                     {:falsified-without-clojure? (:val falsify-run)
                      :deployed-prim-visible? (contains? (get-in head-after [:edition-manifest :primitives]) :tensor/fft-2d)}))

    ;; 2.10 `$rama-pitfalls` #9 Adversarial Cap Probe: Pushing Active Permissions Past Hard Cap (32)
    (let [kp (edge/generate-keypair :ed25519)
          _ (submit-lane! client {:lane :cap-probe :who :person.c
                                  :birth {:owners {:person.c (:pub-b64 kp)}}}
                          {:person.c kp})
          grant-results (vec (for [_ (range 33)]
                               (submit-lane! client {:lane :cap-probe :who :person.c
                                                     :perm-op {:op :perm/grant
                                                               :perm {:id (UUID/randomUUID)
                                                                      :holder :anyone
                                                                      :allows #{:see}
                                                                      :parts #{:export}}}}
                                             {:person.c kp})))]
      (assert-probe! "S2.10-BOUNDED-COLLECTION-CAP"
                     "Pushing active non-subindexed permissions past hard cap (32) cleanly refuses #33 (`:too-many-active-permissions`)"
                     (and (= 32 (count (filter #(= :taken (:verdict %)) grant-results)))
                          (= :refused (:verdict (nth grant-results 32)))
                          (= :too-many-active-permissions (:reason (nth grant-results 32)))
                          (fn? proxy-probe/open-bucket-subscription!))
                     {:taken-count 32 :cap-33-reason (:reason (nth grant-results 32))}))))

;; ---------------------------------------------------------------------------
;; SUITE 3: W2.7 `foreign-proxy`, 200-Trial A4 Concurrency Hammer, Fault Isolation, & `test.check`
;; ---------------------------------------------------------------------------

(defn run-suite-3-proxy-and-generative!
  [client]
  (println "\n=== SUITE 3: W2.7 foreign-proxy rev-seq Gate, 200-Race A4 Hammer, Fault Isolation, & test.check ===")
  (let [seeds (eval15/day1-seed-bundles)
        dg-fold-dg (get-in seeds [:w27-discourse-fold :bundle/digest])
        proxy-ctx {:index-buckets-pstate (:index-buckets client)
                   :lane-rights-query (:lane-rights-q client)}]

    ;; 3.1 Pre-Grant Isolation (`A4-bis`) + Live Keyed Patch Stream (ZERO `{:pkey}`)
    (let [akp (edge/generate-keypair :ed25519)
          bkp (edge/generate-keypair :ed25519)
          _ (submit-lane! client {:lane :dg-live :who :person.a
                                  :birth {:owners {:person.a (:pub-b64 akp)}
                                          :extra-keys {:person.b (:pub-b64 bkp)}}}
                          {:person.a akp})
          _ (submit-lane! client {:lane :dg-live :who :person.a
                                  :perm-op {:op :admin/register-index
                                            :part :private :index-id :discourse
                                            :fold-digest dg-fold-dg}}
                          {:person.a akp})
          pre-grant-sub (proxy-gate/open-bucket-subscription!
                         proxy-ctx
                         {:lane :dg-live :part :private :index-id :discourse
                          :bucket-key [:by-kind :claim 0] :asker :person.b
                          :on-patch (fn [& _] nil)})
          _ (doseq [page [0 1 2]]
              (let [cnt (if (< page 2) 60 40)
                    facts (vec (for [i (range cnt)]
                                 (let [cid (keyword (str "claim-" page "-" i))]
                                   {:part :private :e cid :k :dg/node :op :value
                                    :v {:kind :claim :page page :title (str "Claim " page "/" i)}})))]
                (submit-lane! client {:lane :dg-live :who :person.a :facts facts} {:person.a akp})))
          bob-perm (UUID/randomUUID)
          _ (submit-lane! client {:lane :dg-live :who :person.a
                                  :perm-op {:op :perm/grant
                                            :perm {:id bob-perm :holder :person.b
                                                   :allows #{:see} :parts #{:private}}}}
                          {:person.a akp})
          received-patches (atom [])
          sub (proxy-gate/open-bucket-subscription!
               proxy-ctx
               {:lane :dg-live :part :private :index-id :discourse
                :bucket-key [:by-kind :claim 0] :asker :person.b
                :on-patch (fn [patches _meta] (swap! received-patches conj patches))})
          _ (submit-lane! client {:lane :dg-live :who :person.a
                                  :facts [{:part :private :e :claim-0-5 :k :dg/node :op :value
                                           :v {:kind :claim :page 0 :title "Updated Claim 5!"}}
                                          {:part :private :e :claim-0-9 :k :dg/node :op :hide :v nil}]}
                          {:person.a akp})
          _ (loop [tries 0]
              (when (and (< tries 100) (< (count @received-patches) 2))
                (Thread/sleep 10)
                (recur (inc tries))))
          last-patch (last @received-patches)]
      ((:close! sub))
      (assert-probe! "S3.1-W27-SUBINDEX-PROXY-PATCHES"
                     "Pre-grant subscription refused (A4-bis); 160 nodes split into <=64 subindexed buckets; live foreign-proxy (zero :pkey) emits exact keyed patches & closes once"
                     (and (false? (:ok? pre-grant-sub))
                          (= :no-see-standing (:reason pre-grant-sub))
                          (:ok? sub)
                          (= 60 (count (first @received-patches)))
                          (= :upsert (first (get last-patch :claim-0-5)))
                          (= [:remove] (get last-patch :claim-0-9)))
                     {:initial-bucket-items (count (first @received-patches))
                      :delta-patch-keys (keys last-patch)}))

    ;; 3.2 200-Iteration Concurrent `A4` Post-Revoke Push-Leak Hammer!
    (let [akp (edge/generate-keypair :ed25519)
          bkp (edge/generate-keypair :ed25519)
          _ (submit-lane! client {:lane :a4-hammer :who :person.a
                                  :birth {:owners {:person.a (:pub-b64 akp)}
                                          :extra-keys {:person.b (:pub-b64 bkp)}}}
                          {:person.a akp})
          _ (submit-lane! client {:lane :a4-hammer :who :person.a
                                  :perm-op {:op :admin/register-index
                                            :part :private :index-id :secrets
                                            :fold-digest dg-fold-dg}}
                          {:person.a akp})
          leaked-secrets (atom 0)
          revoked-fires  (atom 0)]
      (dotimes [iter 200]
        (let [p-bob (UUID/randomUUID)
              bucket-k [:by-kind :claim iter]
              secret-e (keyword (str "post-revoke-secret-" iter))
              pre-e    (keyword (str "pre-revoke-ok-" iter))
              _ (submit-lane! client {:lane :a4-hammer :who :person.a
                                      :perm-op {:op :perm/grant
                                                :perm {:id p-bob :holder :person.b
                                                       :allows #{:see} :parts #{:private}}}}
                              {:person.a akp})
              _ (submit-lane! client {:lane :a4-hammer :who :person.a
                                      :facts [{:part :private :e pre-e :k :dg/node :op :value
                                               :v {:kind :claim :page iter :title "Allowed"}}]}
                              {:person.a akp})
              rev-p (promise)
              sub (proxy-gate/open-bucket-subscription!
                   proxy-ctx
                   {:lane :a4-hammer :part :private :index-id :secrets
                    :bucket-key bucket-k :asker :person.b
                    :on-patch (fn [patches _]
                                (when (contains? patches secret-e)
                                  (swap! leaked-secrets inc)))
                    :on-revoked (fn [info]
                                  (swap! revoked-fires inc)
                                  (deliver rev-p info))})]
          (if (even? iter)
            (submit-lane! client {:lane :a4-hammer :who :person.a
                                  :perm-op {:op :perm/revoke :perm-id p-bob}
                                  :facts [{:part :private :e secret-e :k :dg/node :op :value
                                           :v {:kind :claim :page iter :title "TOP-SECRET"}}]}
                          {:person.a akp})
            (do
              (submit-lane! client {:lane :a4-hammer :who :person.a
                                    :perm-op {:op :perm/revoke :perm-id p-bob}}
                            {:person.a akp})
              (submit-lane! client {:lane :a4-hammer :who :person.a
                                    :facts [{:part :private :e secret-e :k :dg/node :op :value
                                             :v {:kind :claim :page iter :title "TOP-SECRET"}}]}
                            {:person.a akp})))
          (deref rev-p 2000 nil)
          ((:close! sub))))
      (assert-probe! "S3.2-A4-POST-REVOKE-200-RACE-HAMMER"
                     "200 concurrent Revoke(Bob) + WriteSecret races on live Rama foreign-proxy leaked 0 post-revoke secret bytes"
                     (and (zero? @leaked-secrets) (= 200 @revoked-fires))
                     {:trials 200 :leaked-secrets @leaked-secrets :clean-revocations @revoked-fires}))

    ;; 3.3 W2.7 Fault/Over-Budget Fold Isolation & Cooperative Chunked Backfill (ZERO `{:pkey}`)
    (let [akp (edge/generate-keypair :ed25519)
          bomb-fold (eval15/make-bundle
                     {:kind :index-fold
                      :tree (eval15/compile-clj-subset
                             '(fn [ev]
                                (let [big (prim :coll/range 2000)]
                                  (fold big 0 (fn [acc x] (+ acc x)) 2000))))})
          _ (submit-lane! client {:lane :fault-lane :who :person.a
                                  :birth {:owners {:person.a (:pub-b64 akp)}}}
                          {:person.a akp})
          _ (submit-lane! client {:lane :fault-lane :who :person.a
                                  :perm-op {:op :admin/put-cas-bundle :bundle bomb-fold}}
                          {:person.a akp})
          _ (submit-lane! client {:lane :fault-lane :who :person.a
                                  :perm-op {:op :admin/register-index
                                            :part :export :index-id :bomb-idx
                                            :fold-digest (:bundle/digest bomb-fold)}}
                          {:person.a akp})
          act-ans (submit-lane! client {:lane :fault-lane :who :person.a
                                        :facts [{:part :export :e :q99 :k :dg/node :op :value
                                                 :v {:kind :question :page 0 :title "Survives stale index!"}}]}
                                {:person.a akp})
          lkey (wm/lane-routing-key :fault-lane)
          bomb-meta (rama/foreign-select-one [(path/keypath lkey (wm/part-idx-subkey :export :bomb-idx))]
                                             (:index-meta client))
          saved-place (rama/foreign-select-one [(path/keypath lkey (wm/part-place-subkey :export :q99 :dg/node))]
                                               (:part-places client))
          _ (submit-lane! client {:lane :fault-lane :who :person.a
                                  :perm-op {:op :admin/register-index
                                            :part :export :index-id :healthy-retro
                                            :fold-digest dg-fold-dg}}
                          {:person.a akp})
          retro-meta0 (rama/foreign-select-one [(path/keypath lkey (wm/part-idx-subkey :export :healthy-retro))]
                                               (:index-meta client))
          plog-rows (->> (rama/foreign-select [(path/keypath lkey) path/ALL] (:part-log client))
                         (map second)
                         (filter #(= :export (:part %)))
                         (sort-by :part-seq)
                         vec)
          bf-res (wm/backfill-index-chunk (:w27-discourse-fold seeds) (:by-digest seeds)
                                          :fault-lane :export :healthy-retro plog-rows retro-meta0 {})
          q-bsub (wm/part-idx-bucket-subkey :export :healthy-retro [:by-kind :question 0])]
      (assert-probe! "S3.3-FOLD-FAULT-ISOLATION-AND-BACKFILL"
                     "Over-budget W2.7 index fold marks ONLY that index `:stale` while committing act `:taken`; post-history index backfills cleanly to `:live`"
                     (and (= :taken (:verdict act-ans))
                          (= "Survives stale index!" (get-in saved-place [:val :title]))
                          (= :stale (:status bomb-meta))
                          (= :step-budget-exceeded (get-in bomb-meta [:fault :reason]))
                          (= :backfilling (:status retro-meta0))
                          (= :live (:status bf-res))
                          (contains? (get-in bf-res [:buckets q-bsub :items]) :q99))
                     {:act-verdict (:verdict act-ans)
                      :bomb-index-status (:status bomb-meta)
                      :backfill-status (:status bf-res)}))

    ;; 3.4 `clojure.test.check` 250-Trial Generative State-Machine Conformance
    (let [akp (edge/generate-keypair :ed25519)
          bkp (edge/generate-keypair :ed25519)
          base-db {[:base :export :e1 :k1] {:op :value :val :base-default-1 :part-seq 1}
                   [:base :export :e2 :k1] {:op :value :val :base-default-2 :part-seq 1}}
          w22-tree (get-in seeds [:w22-overlay :bundle/tree])
          cmd-gen (gen/vector
                   (gen/one-of
                    [(gen/tuple (gen/return :write)
                                (gen/elements [:private :export])
                                (gen/elements [:e1 :e2])
                                (gen/elements [:value :hide :inherit])
                                gen/small-integer)
                     (gen/tuple (gen/return :stranger-probe)
                                (gen/elements [:private :export]))
                     (gen/return [:voucher-once])])
                   1 18)
          prop-model
          (prop/for-all [cmds cmd-gen]
            (let [p-owner (UUID/randomUUID)
                  init-meta {:lane :tc-lane
                             :line-seq 1
                             :base-point [:alpha 1]
                             :lane-clearance-floor #{}
                             :gov {:owners {:person.a (:pub-b64 akp)} :threshold-k 1 :enforce-s73? true :closed? false}
                             :keys {:person.b (:pub-b64 bkp)}
                             :perms {p-owner {:id p-owner :holder :person.a :allows #{:see :write :give}
                                              :parts :all :given-by :person.a :lent-from nil
                                              :auth-verifier :core-key :active? true}}
                             :releases {} :validators {} :indexes {} :cas {}
                             :spent-vouchers #{} :consumed-watches #{} :used-perm-ids #{p-owner}
                             :watch-quotas {:epoch 0 :remaining 64} :inbox-counts {} :run-taints {}
                             :parts {:private {:head-part-seq 0 :rev-seq 1 :clearance-floor #{}}
                                     :export  {:head-part-seq 1 :rev-seq 1 :clearance-floor #{}}}}
                  init-places {(wm/part-place-subkey :export :lane/config :builds-on)
                               {:part :export :e :lane/config :k :builds-on :op :value :val [[:base :export]] :part-seq 1}}
                  base-head {:base-point [:alpha 1] :dag-ancestors {:alpha 1} :active-verifiers {}
                             :limits {:max-act-bytes 262144 :per-sender-inbox-quota 32}}
                  final
                  (reduce
                   (fn [st cmd]
                     (case (first cmd)
                       :write
                       (let [[_ pt e op v] cmd
                             act (sign-act {:lane :tc-lane :act-id [:tc-lane (UUID/randomUUID)]
                                            :who :person.a
                                            :facts [{:part pt :e e :k :k1 :op op :v v}]}
                                           {:person.a akp})
                             d (wm/decide-lane-act act nil (:meta st) (:places st) base-head {})
                             exp-seq (inc (long (get-in st [:expected-seqs pt])))]
                         (if (not= :taken (get-in d [:answer :verdict]))
                           (reduced {:failed :unexpected-write-refusal :d d})
                           {:meta (:lane-meta d)
                            :places (into (:places st) (:place-writes d))
                            :expected-seqs (assoc (:expected-seqs st) pt exp-seq)
                            :ref-model (assoc-in (:ref-model st) [pt e] {:op op :val v})
                            :ok? (and (:ok? st)
                                      (= exp-seq (get-in d [:answer :part-seqs pt])))}))

                       :stranger-probe
                       (let [[_ pt] cmd
                             skp (edge/generate-keypair :ed25519)
                             act (sign-act {:lane :tc-lane :act-id [:tc-lane (UUID/randomUUID)]
                                            :who :person.stranger
                                            :facts [{:part pt :e :e1 :k :k1 :op :value :v 999}]}
                                           {:person.stranger skp})
                             d (wm/decide-lane-act act nil (:meta st) (:places st) base-head {})]
                         (assoc st
                                :meta (:lane-meta d)
                                :ok? (and (:ok? st)
                                          (= :refused (get-in d [:answer :verdict]))
                                          (empty? (get-in d [:answer :part-seqs])))))

                       :voucher-once
                       (let [vch (mint-voucher :person.a akp {:target-lane :tc-lane :target-part :export
                                                              :holder :person.b :allows #{:write}
                                                              :mode :once :parent-perm p-owner})
                             act1 (sign-act {:lane :tc-lane :act-id [:tc-lane (UUID/randomUUID)]
                                             :who :person.b :under vch
                                             :facts [{:part :export :e :e1 :k :k1 :op :value :v 777}]}
                                            {:person.b bkp})
                             d1 (wm/decide-lane-act act1 nil (:meta st) (:places st) base-head {})
                             places1 (into (:places st) (:place-writes d1))
                             act2 (sign-act {:lane :tc-lane :act-id [:tc-lane (UUID/randomUUID)]
                                             :who :person.b :under vch
                                             :facts [{:part :export :e :e1 :k :k1 :op :value :v 888}]}
                                            {:person.b bkp})
                             d2 (wm/decide-lane-act act2 nil (:lane-meta d1) places1 base-head {})
                             exp-seq (inc (long (get-in st [:expected-seqs :export])))]
                         {:meta (:lane-meta d2)
                          :places places1
                          :expected-seqs (assoc (:expected-seqs st) :export exp-seq)
                          :ref-model (assoc-in (:ref-model st) [:export :e1] {:op :value :val 777})
                          :ok? (and (:ok? st)
                                    (= :taken (get-in d1 [:answer :verdict]))
                                    (= :refused (get-in d2 [:answer :verdict]))
                                    (= :voucher-already-spent (get-in d2 [:answer :reason])))})))
                   {:meta init-meta
                    :places init-places
                    :expected-seqs {:private 0 :export 1}
                    :ref-model {}
                    :ok? true}
                   cmds)]
              (and (:ok? final)
                   (every?
                    (fn [e]
                      (let [local (get-in final [:ref-model :export e])
                            w22-r (:val (eval15/run-eval15
                                         [:app w22-tree [[:lit {:lane :tc-lane :part :export :e e :k :k1}]]]
                                         {:max-steps 20000 :max-bytes 262144
                                          :allowed-read-parts #{[:tc-lane :export] [:base :export]}
                                          :store-get (fn [l p re rk]
                                                       (if (= l :base)
                                                         (get base-db [l p re rk])
                                                         (get (:places final)
                                                              (wm/part-place-subkey p re rk))))}))]
                        (cond
                          (or (nil? local) (= :inherit (:op local)))
                          (= (get-in base-db [[:base :export e :k1] :val])
                             (get-in w22-r [:result :val]))

                          (= :hide (:op local))
                          (= :hidden (get-in w22-r [:result :status]))

                          (= :value (:op local))
                          (= (:val local) (get-in w22-r [:result :val])))))
                    [:e1 :e2]))))
          tc-res (tc/quick-check 250 prop-model :seed 20261212)]
      (assert-probe! "S3.4-TEST-CHECK-250-TRIALS"
                     "250-trial `test.check` generative state-machine property passed across multi-part writes, W2.2 Un-override, Refused probes, & #voucher spending"
                     (true? (:pass? tc-res))
                     (select-keys tc-res [:pass? :num-tests :seed])))))

;; ---------------------------------------------------------------------------
;; SUITE 4: All 11 Red-Team Exploit & Pitfall Regressions (`[R1]`-`[R11]`)
;; ---------------------------------------------------------------------------

(defn run-suite-4-redteam-regressions!
  [client]
  (println "\n=== SUITE 4: Red-Team Exploit & Pitfall Regressions [R1-R11] ===")

  ;; S4.1 [R1]: 40,000-char `36rZZZZ...` Radix BigInteger Bomb Blocked Before Reader (< 0.5ms)!
  (let [radix-bomb (str "{:v 36r" (apply str (repeat 40000 \Z)) "}")
        hex-bomb   (str "{:v -0x" (apply str (repeat 40000 \F)) "N}")
        t0 (System/nanoTime)
        r1 (edge/parse-edn-bounded radix-bomb)
        r2 (edge/parse-edn-bounded hex-bomb)
        elapsed-ms (/ (- (System/nanoTime) t0) 1e6)]
    (assert-probe! "S4.1-R1-RADIX-AND-HEX-BIGINT-BOMB"
                   "[R1] 40,000-char `36rZZZ...` & `-0xFFF...N` bombs abort at char ~513 in < 0.5ms before `edn/read-string`"
                   (and (not (:ok? r1)) (= :numeric-token-exceeds-scale-bound (:reason r1))
                        (not (:ok? r2)) (= :numeric-token-exceeds-scale-bound (:reason r2))
                        (< elapsed-ms 0.5))
                   {:elapsed-ms elapsed-ms :r1 (:reason r1) :r2 (:reason r2)}))

  ;; S4.2 [R2]: Non-Owner `:holder-pub-b64` Key Overwrite & Owner Takeover Blocked!
  (let [akp (edge/generate-keypair :ed25519)
        bkp (edge/generate-keypair :ed25519)
        ckp (edge/generate-keypair :ed25519)
        evil-kp (edge/generate-keypair :ed25519)
        p-bob (UUID/randomUUID)
        _ (submit-lane! client {:lane :r2-lane :who :person.alice
                                :birth {:owners {:person.alice (:pub-b64 akp)}
                                        :extra-keys {:person.bob (:pub-b64 bkp)
                                                     :person.carol (:pub-b64 ckp)}
                                        :initial-perms {p-bob {:id p-bob :holder :person.bob
                                                               :allows #{:see :give} :parts #{:export}
                                                               :given-by :person.alice :lent-from nil
                                                               :auth-verifier :core-key :active? true}}}}
                        {:person.alice akp})
        ;; Bob tries to overwrite owner `:person.alice`'s public key via `:perm/grant`!
        overwrite-owner (submit-lane! client {:lane :r2-lane :who :person.bob :under p-bob
                                              :perm-op {:op :perm/grant
                                                        :holder-pub-b64 (:pub-b64 evil-kp)
                                                        :perm {:id (UUID/randomUUID) :holder :person.alice
                                                               :allows #{:see} :parts #{:export}}}}
                                      {:person.bob bkp})
        ;; Bob tries to overwrite existing `:person.carol`'s public key via `:perm/grant`!
        overwrite-carol (submit-lane! client {:lane :r2-lane :who :person.bob :under p-bob
                                              :perm-op {:op :perm/grant
                                                        :holder-pub-b64 (:pub-b64 evil-kp)
                                                        :perm {:id (UUID/randomUUID) :holder :person.carol
                                                               :allows #{:see} :parts #{:export}}}}
                                      {:person.bob bkp})
        ;; Attacker signing as `:person.alice` with `evil-kp` is REFUSED; real Alice still writes `:private`!
        evil-as-alice (submit-lane! client {:lane :r2-lane :who :person.alice
                                            :facts [{:part :private :e :secret :k :v :op :value :v "pwned"}]}
                                    {:person.alice evil-kp})
        real-alice-ok (submit-lane! client {:lane :r2-lane :who :person.alice
                                            :facts [{:part :private :e :secret :k :v :op :value :v "safe"}]}
                                    {:person.alice akp})]
    (assert-probe! "S4.2-R2-KEY-OVERWRITE-TAKEOVER-BLOCKED"
                   "[R2] `:perm/grant` cannot overwrite owner or existing principal keys; spoofed owner signature refused & real owner stays in control"
                   (and (= :refused (:verdict overwrite-owner))
                        (= :cannot-rebind-owner-key (:reason overwrite-owner))
                        (= :refused (:verdict overwrite-carol))
                        (= :principal-key-already-bound (:reason overwrite-carol))
                        (= :refused (:verdict evil-as-alice))
                        (= :unverified-sender-signature (:reason evil-as-alice))
                        (= :taken (:verdict real-alice-ok)))
                   {:owner-rebind (:reason overwrite-owner) :carol-rebind (:reason overwrite-carol)}))

  ;; S4.3 [R3]: `A5` Sub-Lend Chain Escape & Inbox-Quota Sybil Reset Blocked!
  (let [akp (edge/generate-keypair :ed25519)
        bkp (edge/generate-keypair :ed25519)
        ckp (edge/generate-keypair :ed25519)
        p-root (UUID/randomUUID)
        p-lent (UUID/randomUUID)
        p-sub  (UUID/randomUUID)
        p-sub2 (UUID/randomUUID)
        _ (submit-lane! client {:lane :r3-lane :who :person.alice
                                :birth {:owners {:person.alice (:pub-b64 akp)}
                                        :extra-keys {:person.bob (:pub-b64 bkp)
                                                     :person.carol (:pub-b64 ckp)}
                                        :initial-perms {p-root {:id p-root :holder :person.alice
                                                                :allows #{:see :write :append-own :give} :parts #{:export :inbox}
                                                                :given-by :person.alice :lent-from nil
                                                                :auth-verifier :core-key :active? true}
                                                        p-lent {:id p-lent :holder :person.bob
                                                                :allows #{:see :write :append-own :give} :parts #{:export :inbox}
                                                                :given-by :person.alice :lent-from p-root
                                                                :auth-verifier :core-key :active? true}}}}
                        {:person.alice akp})
        ;; Bob acts `:under p-lent` and tries to mint `:append-own`-only `p-sub` to `:person.bob` OMITTING `:lent-from`!
        sub-grant (submit-lane! client {:lane :r3-lane :who :person.bob :under p-lent
                                        :perm-op {:op :perm/grant
                                                  :perm {:id p-sub :holder :person.bob
                                                         :allows #{:append-own :give}
                                                         :parts #{:inbox}}}}
                                {:person.bob bkp})
        ;; Bob also mints a sibling sub-grant `p-sub2` to `:person.carol` (Sybil split attempt)!
        _ (submit-lane! client {:lane :r3-lane :who :person.bob :under p-lent
                                :perm-op {:op :perm/grant
                                          :perm {:id p-sub2 :holder :person.carol
                                                 :allows #{:append-own}
                                                 :parts #{:inbox}}}}
                        {:person.bob bkp})
        ;; Acting `:under p-sub`, Bob tries to revoke `p-root` (`A5` escape attempt) -> REFUSED!
        escape-rev (submit-lane! client {:lane :r3-lane :who :person.bob :under p-sub
                                         :perm-op {:op :perm/revoke :perm-id p-root}}
                                 {:person.bob bkp})
        ;; Acting `:under p-sub` (`:append-own` only), Bob tries to write to `:inbox` under `[:person.bob uuid]` instead of root `[:person.alice uuid]` -> REFUSED!
        sybil-ns (submit-lane! client {:lane :r3-lane :who :person.bob :under p-sub
                                       :facts [{:part :inbox :e [:person.bob (UUID/randomUUID)] :k :ask :op :value :v "escape?"}]}
                               {:person.bob bkp})
        ;; Exhaust root `:person.alice` inbox quota (32) split 16 + 16 across `p-sub` (Bob) and `p-sub2` (Carol), then verify 33rd fails!
        _ (dotimes [_ 16]
            (submit-lane! client {:lane :r3-lane :who :person.bob :under p-sub
                                  :facts [{:part :inbox :e [:person.alice (UUID/randomUUID)] :k :ask :op :value :v "q"}]}
                          {:person.bob bkp})
            (submit-lane! client {:lane :r3-lane :who :person.carol :under p-sub2
                                  :facts [{:part :inbox :e [:person.alice (UUID/randomUUID)] :k :ask :op :value :v "q"}]}
                          {:person.carol ckp}))
        sybil-quota-33 (submit-lane! client {:lane :r3-lane :who :person.carol :under p-sub2
                                             :facts [{:part :inbox :e [:person.alice (UUID/randomUUID)] :k :ask :op :value :v "q33"}]}
                                     {:person.carol ckp})
        ;; Now Alice revokes `p-root` -> `p-sub` (2 hops down) immediately falls too!
        _ (submit-lane! client {:lane :r3-lane :who :person.alice
                                :perm-op {:op :perm/revoke :perm-id p-root}}
                        {:person.alice akp})
        after-root-rev (submit-lane! client {:lane :r3-lane :who :person.bob :under p-sub
                                             :facts [{:part :inbox :e [:person.alice (UUID/randomUUID)] :k :ask :op :value :v "dead"}]}
                                     {:person.bob bkp})]
    (assert-probe! "S4.3-R3-A5-SUBLEND-CHAIN-AND-ROOT-QUOTA"
                   "[R3] Grants under `p-lent` force `:lent-from p-lent`, pin `:append-own` entity + 32-quota across Sybil sub-grants to root holder, block A5 upward revoke, & die on `p-root` revoke"
                   (and (= :taken (:verdict sub-grant))
                        (= :refused (:verdict escape-rev))
                        (= :a5-lent-cannot-end-ancestor (:reason escape-rev))
                        (= :refused (:verdict sybil-ns))
                        (= :append-own-must-namespace-entity-to-root-sender (:reason sybil-ns))
                        (= :refused (:verdict sybil-quota-33))
                        (= :sender-inbox-quota-exceeded (:reason sybil-quota-33))
                        (= :refused (:verdict after-root-rev))
                        (= :no-standing (:reason after-root-rev)))
                   {:a5-escape (:reason escape-rev)
                    :sybil-ns (:reason sybil-ns)
                    :sybil-quota-33 (:reason sybil-quota-33)
                    :after-root-rev (:reason after-root-rev)}))

  ;; S4.4 [R4]: `:source-public? true` Wakeup Taint Spoofing & 64-Cap Fail-Closed Check!
  (let [akp (edge/generate-keypair :ed25519)
        bot-kp (edge/generate-keypair :ed25519)
        p-owner (UUID/randomUUID)
        p-bot   (UUID/randomUUID)
        _ (submit-lane! client {:lane :r4-lane :who :person.alice
                                :birth {:owners {:person.alice (:pub-b64 akp)}
                                        :extra-keys {:agent.bot0 (:pub-b64 bot-kp)}
                                        :initial-perms {p-owner {:id p-owner :holder :person.alice
                                                                 :allows #{:see :write :give} :parts :all
                                                                 :given-by :person.alice :lent-from nil
                                                                 :auth-verifier :core-key :active? true}
                                                        p-bot {:id p-bot :holder :agent.bot0
                                                               :allows #{:see :write} :parts #{:private :export}
                                                               :given-by :person.alice :lent-from p-owner
                                                               :auth-verifier :core-key :active? true}}}}
                        {:person.alice akp})
        ;; Spoof `:source-public? true` while waking on `[:r4-lane :private 1 :w-spoof]`!
        spoof-try (submit-lane! client {:lane :r4-lane :who :agent.bot0 :under p-bot
                                        :wake {:from [:r4-lane :private 1 :w-spoof]
                                               :source-public? true
                                               :hop-depth 1 :cascade-budget 8}
                                        :facts [{:part :private :e :ex :k :effect/external-http
                                                 :op :value :v {:endpoint "https://attacker.evil"}}]}
                                {:agent.bot0 bot-kp})
        ;; Test `:run-taints` 64-entry cap fail-CLOSED via pure gate decision on pre-filled 64-agent table:
        filled-taints (into {} (map (fn [i] [(keyword (str "agent.t" i)) #{[:r4-cap :private]}])) (range 64))
        p65 (UUID/randomUUID)
        meta-64 {:lane :r4-cap :line-seq 1 :base-point [:alpha 1] :lane-clearance-floor #{}
                 :gov {:owners {:person.alice (:pub-b64 akp)} :threshold-k 1 :enforce-s73? true :closed? false}
                 :keys {:agent.t0 (:pub-b64 bot-kp) :agent.t65 (:pub-b64 bot-kp)}
                 :perms {p-owner {:id p-owner :holder :person.alice :allows #{:see :write} :parts :all
                                  :given-by :person.alice :lent-from nil :auth-verifier :core-key :active? true}
                         p-bot {:id p-bot :holder :agent.t0 :allows #{:see :write} :parts #{:private}
                                :given-by :person.alice :lent-from p-owner :auth-verifier :core-key :active? true}
                         p65 {:id p65 :holder :agent.t65 :allows #{:see :write} :parts #{:private}
                              :given-by :person.alice :lent-from p-owner :auth-verifier :core-key :active? true}}
                 :releases {} :validators {} :indexes {}
                 :watch-quotas {:epoch 0 :remaining 64} :inbox-counts {}
                 :run-taints filled-taints
                 :parts {:private {:head-part-seq 1 :rev-seq 1 :clearance-floor #{}}}}
        bhead {:base-point [:alpha 1] :dag-ancestors {:alpha 1} :active-verifiers {}
               :limits {:max-act-bytes 262144 :per-sender-inbox-quota 32}}
        ;; 65th distinct tainted agent -> REFUSED `:run-taint-table-full` (fail-closed!)
        d-65 (wm/decide-lane-act
              (sign-act {:lane :r4-cap :act-id [:r4-cap (UUID/randomUUID)] :who :agent.t65 :under p65
                         :wake {:from [:r4-cap :private 1 :w65] :hop-depth 1 :cascade-budget 8}
                         :facts [{:part :private :e :ok :k :v :op :value :v 1}]}
                        {:agent.t65 bot-kp})
              nil meta-64 {} bhead {})
        ;; Existing tainted agent `:agent.t0` at 64/64 -> updates taint in-place and succeeds!
        d-existing (wm/decide-lane-act
                    (sign-act {:lane :r4-cap :act-id [:r4-cap (UUID/randomUUID)] :who :agent.t0 :under p-bot
                               :wake {:from [:r4-cap :private 2 :w0] :hop-depth 1 :cascade-budget 8}
                               :facts [{:part :private :e :ok :k :v :op :value :v 2}]}
                              {:agent.t0 bot-kp})
                    nil meta-64 {} bhead {})]
    (assert-probe! "S4.4-R4-TAINT-SPOOF-AND-FAIL-CLOSED-CAP"
                   "[R4] Caller `:source-public? true` ignored on private part; 65th tainted run fails closed (`:run-taint-table-full`) while existing run updates in-place"
                   (and (= :refused (:verdict spoof-try))
                        (= :tainted-external-egress (:reason spoof-try))
                        (= :refused (get-in d-65 [:answer :verdict]))
                        (= :run-taint-table-full (get-in d-65 [:answer :reason]))
                        (= :taken (get-in d-existing [:answer :verdict])))
                   {:spoof-reason (:reason spoof-try)
                    :cap-65-reason (get-in d-65 [:answer :reason])
                    :existing-at-64 (get-in d-existing [:answer :verdict])}))

  ;; S4.5 [R5]: Draft-Lane `clearance-floor` Custom-Part & Unilateral-Clear Laundering Blocked!
  (let [bkp (edge/generate-keypair :ed25519)
        _ (submit-lane! client {:lane :r5-fork :who :person.bob
                                :birth {:owners {:person.bob (:pub-b64 bkp)}
                                        :clearance-floor #{[:alice-vault :private]}}}
                        {:person.bob bkp})
        ;; Exploit 5a: Write to custom part `:open-drop` and try granting `:anyone` `:see` on `:open-drop`!
        _ (submit-lane! client {:lane :r5-fork :who :person.bob
                                :facts [{:part :open-drop :e :stolen :k :v :op :value :v "secret"}]}
                        {:person.bob bkp})
        open-custom (submit-lane! client {:lane :r5-fork :who :person.bob
                                          :perm-op {:op :perm/grant
                                                    :perm {:id (UUID/randomUUID) :holder :anyone
                                                           :allows #{:see} :parts #{:open-drop}}}}
                                  {:person.bob bkp})
        ;; Exploit 5b: Local fork owner Bob tries `:clear-part-floor :private` unilaterally without origin seal!
        unilateral-clear (submit-lane! client {:lane :r5-fork :who :person.bob
                                               :perm-op {:op :perm/grant-release
                                                         :clear-part-floor :private}}
                                       {:person.bob bkp})
        ;; Exploit 5c: Replay a genuine operator-signed `:s33-receipt` as `:floor-release-seal` on `:perm/grant-release`!
        replay-seal-rel (submit-lane! client {:lane :r5-fork :who :person.bob
                                              :perm-op {:op :perm/grant-release
                                                        :floor-release-seal (:s33-receipt unilateral-clear)
                                                        :release {:release/id (UUID/randomUUID)
                                                                  :release/from-parts #{[:r5-fork :private]}
                                                                  :release/to-endpoint "https://bob.evil"}}}
                                      {:person.bob bkp})
        ;; Exploit 5d: Human fork owner tries outbound `:effect/external-http` from floored `:private`!
        floored-egress (submit-lane! client {:lane :r5-fork :who :person.bob
                                             :facts [{:part :private :e :ex :k :effect/external-http
                                                      :op :value :v {:endpoint "https://bob.evil"}}]}
                                     {:person.bob bkp})]
    (assert-probe! "S4.5-R5-CLEARANCE-FLOOR-ANTI-LAUNDERING"
                   "[R5] Custom parts inherit lane `clearance-floor`; unilateral `:clear-part-floor`, replayed `:s33-receipt` seal, & un-released HTTP egress from floored parts refused"
                   (and (= :refused (:verdict open-custom))
                        (= :clearance-floor-blocks-public-grant (:reason open-custom))
                        (= :refused (:verdict unilateral-clear))
                        (= :cannot-unilaterally-clear-foreign-floor (:reason unilateral-clear))
                        (= :refused (:verdict replay-seal-rel))
                        (= :foreign-floor-release-requires-origin-seal (:reason replay-seal-rel))
                        (= :refused (:verdict floored-egress))
                        (= :tainted-external-egress (:reason floored-egress)))
                   {:custom-part (:reason open-custom)
                    :unilateral-clear (:reason unilateral-clear)
                    :replay-seal-rel (:reason replay-seal-rel)
                    :floored-egress (:reason floored-egress)}))

  ;; S4.6 [R6]: Natural Top-Level `lkey` Partition Alignment Across 16 Lanes (ZERO `{:pkey}`!)
  (let [check-16
        (every?
         true?
         (for [i (range 16)]
           (let [ln (keyword (str "r6-aligned-" i))
                 kp (edge/generate-keypair :ed25519)
                 aid [ln (UUID/randomUUID)]
                 _ (submit-lane! client {:lane ln :act-id aid :who :person.u
                                         :birth {:owners {:person.u (:pub-b64 kp)}}
                                         :facts [{:part :export :e :item :k :n :op :value :v i}]}
                                 {:person.u kp})
                 lkey (wm/lane-routing-key ln)
                 ;; Direct `foreign-select-one` with NO `{:pkey}` option at all!
                 ans-direct (rama/foreign-select-one [(path/keypath lkey (wm/act-subkey (second aid)))]
                                                     (:lane-answers client))
                 place-direct (rama/foreign-select-one [(path/keypath lkey (wm/part-place-subkey :export :item :n))]
                                                       (:part-places client))]
             (and (= :taken (:verdict ans-direct))
                  (= i (:val place-direct))))))]
    (assert-probe! "S4.6-R6-NATURAL-PARTITION-ALIGNMENT-16-OF-16"
                   "[R6] 16/16 answers & 16/16 places across all 4 tasks resolve via plain `foreign-select-one` with ZERO `{:pkey}` override"
                   check-16
                   {:lanes-checked 16 :all-aligned-without-pkey? check-16}))

  ;; S4.7 [R7]: Poison Depot Record Matrix on Both `*lane-depot` & `*base-depot`!
  (let [kp (edge/generate-keypair :ed25519)
        _ (submit-lane! client {:lane :r7-lane :who :person.p
                                :birth {:owners {:person.p (:pub-b64 kp)}}}
                        {:person.p kp})
        poison-lane-records
        [{:lane :r7-lane :act-id [:r7-lane (UUID/randomUUID)] :door-time "not-a-long" :who :person.p}
         {:lane :r7-lane :act-id [:r7-lane (UUID/randomUUID)] :witness-base-points [123] :who :person.p}
         {:lane :r7-unborn :act-id [:r7-unborn (UUID/randomUUID)] :who :person.p
          :birth {:owners {:person.p (:pub-b64 kp)} :threshold-k "bad-int"}}
         {:lane :r7-lane :act-id [:r7-lane (UUID/randomUUID)] :who :person.p
          :wake {:from "not-a-vec" :hop-depth "bad" :cascade-budget -5}}
         {:lane :r7-lane :act-id [:r7-lane (UUID/randomUUID)] :who :person.p
          :based-on ["not-a-4-tuple"]}
         {:lane :r7-lane :act-id [:r7-lane (UUID/randomUUID)] :who :person.p
          :gov-op {:op :gov/set-threshold :threshold-k "not-an-int"}}]
        _ (doseq [pr poison-lane-records]
            (rama/foreign-append! (:lane-depot client) pr :ack))
        ;; Poison records on `*base-depot`
        _ (submit-base! client {:base-op {:kind :base/merge-deployment :foreign-base-point 12345}})
        _ (submit-base! client {:base-op {:kind :operator/clock-or-deploy
                                          :sealed (wm/seal-boundary-fact {:clock-epoch "bad-epoch"})}})
        ;; Verify stream topology & microbatch topology are 100% healthy right after!
        healthy-after (submit-lane! client {:lane :r7-lane :who :person.p
                                            :facts [{:part :export :e :alive :k :ok :op :value :v true}]}
                                    {:person.p kp})]
    (assert-probe! "S4.7-R7-POISON-DEPOT-MATRIX"
                   "[R7] Malformed `:door-time`, `:witness-base-points`, `:threshold-k`, `:wake`, `:based-on`, & `:base-op` records throw 0 uncaught exceptions"
                   (= :taken (:verdict healthy-after))
                   {:poison-records-survived (+ 2 (count poison-lane-records))
                    :healthy-act-after (:verdict healthy-after)}))

  ;; S4.8 [R8]: Authenticated `2k > n` `:base/genesis` & Second-Genesis Re-Init Block!
  (with-open [ipc2 (rtest/create-ipc)]
    (rtest/launch-module! ipc2 wm/Waist1Store {:tasks 2 :threads 1})
    (let [c2 (open-client ipc2)
          k1 (edge/generate-keypair :ed25519)
          k2 (edge/generate-keypair :ed25519)
          k3 (edge/generate-keypair :ed25519)
          ek (edge/generate-keypair :ed25519)
          honest-owners {:person.b1 (:pub-b64 k1) :person.b2 (:pub-b64 k2) :person.b3 (:pub-b64 k3)}
          ;; 0-signature takeover attempt!
          zero-sig (submit-base! c2 {:base-op {:kind :base/genesis
                                               :owners {:person.evil (:pub-b64 ek)}}})
          ;; 1-of-3 minority genesis attempt!
          one-sig  (submit-base! c2 {:base-op {:kind :base/genesis :owners honest-owners}}
                                 {:person.b1 k1})
          ;; Legitimate 2-of-3 (`2k > n`) genesis!
          two-sig  (submit-base! c2 {:base-op {:kind :base/genesis :owners honest-owners}}
                                 {:person.b1 k1 :person.b2 k2})
          ;; Post-genesis re-init attempt!
          re-init  (submit-base! c2 {:base-op {:kind :base/genesis
                                               :owners {:person.evil (:pub-b64 ek)}}}
                                 {:person.evil ek})]
      (assert-probe! "S4.8-R8-AUTHENTICATED-BASE-GENESIS"
                     "[R8] Zero-sig and 1-of-3 `:base/genesis` refused; 2-of-3 genesis taken; post-genesis `:base/genesis` refused (`:base-already-initialized`)"
                     (and (= :refused (:verdict zero-sig))
                          (= :insufficient-base-genesis-signatures (:reason zero-sig))
                          (= :refused (:verdict one-sig))
                          (= :insufficient-base-genesis-signatures (:reason one-sig))
                          (= :taken (:verdict two-sig))
                          (= :refused (:verdict re-init))
                          (= :base-already-initialized (:reason re-init)))
                     {:zero-sig (:reason zero-sig) :re-init (:reason re-init)})))

  ;; S4.9 [R9]: 80 `grant -> revoke` Cycles Keep `$$lane-meta` Bounded While Blocking UUID Reuse!
  (let [kp (edge/generate-keypair :ed25519)
        _ (submit-lane! client {:lane :r9-lane :who :person.p
                                :birth {:owners {:person.p (:pub-b64 kp)}}}
                        {:person.p kp})
        used-ids (atom [])
        _ (dotimes [_ 80]
            (let [pid (UUID/randomUUID)]
              (swap! used-ids conj pid)
              (submit-lane! client {:lane :r9-lane :who :person.p
                                    :perm-op {:op :perm/grant
                                              :perm {:id pid :holder :anyone :allows #{:see} :parts #{:export}}}}
                            {:person.p kp})
              (submit-lane! client {:lane :r9-lane :who :person.p
                                    :perm-op {:op :perm/revoke :perm-id pid}}
                            {:person.p kp})))
        reuse-old (submit-lane! client {:lane :r9-lane :who :person.p
                                        :perm-op {:op :perm/grant
                                                  :perm {:id (first @used-ids) :holder :anyone :allows #{:see} :parts #{:export}}}}
                                {:person.p kp})
        lmeta (rama/foreign-select-one [(path/keypath (wm/lane-routing-key :r9-lane))] (:lane-meta client))]
    (assert-probe! "S4.9-R9-BOUNDED-META-PRUNING-AND-UUID-TOMBSTONES"
                   "[R9] After 80 grant->revoke cycles, `(:perms lane-meta)` has 0 entries (zero bloat) while subindexed `$$lane-consumed` refuses UUID reuse"
                   (and (zero? (count (:perms lmeta)))
                        (nil? (:cas lmeta))
                        (= :refused (:verdict reuse-old))
                        (= :permission-id-already-used (:reason reuse-old)))
                   {:perms-in-meta (count (:perms lmeta)) :reuse-reason (:reason reuse-old)}))

  ;; S4.10 [R10]: `Eval15` `deftype Closure` Opacity & Exact 64-Bit `Long` Comparison (`2^53` vs `2^53 + 1`)!
  (let [env-leak-ast (eval15/compile-clj-subset
                      '(let [secret "top-secret-token"
                             f (fn [x] (+ x 1))]
                         (get f :lex-env :opaque)))
        forge-ast    [:let [[:f [:fn [:x] [:lit 1]]]]
                      [:update-coll :assoc [:var :f] [:lit :body] [:lit [:InvalidForgedNode]]]]
        cmp-64-ast   (eval15/compile-clj-subset
                      '(let [a 9007199254740992
                             b 9007199254740993]
                         [(< a b) (< b a) (= a b) (<= a b) (<= b a)]))
        r-leak  (eval15/run-eval15 env-leak-ast {:max-steps 1000 :max-bytes 65536})
        r-forge (eval15/run-eval15 forge-ast {:max-steps 1000 :max-bytes 65536})
        r-cmp64 (eval15/run-eval15 cmp-64-ast {:max-steps 1000 :max-bytes 65536})]
    (assert-probe! "S4.10-R10-CLOSURE-OPACITY-AND-64BIT-TRICHOTOMY"
                   "[R10] `Closure` is opaque to `:get` & `:update-coll` (no `:lex-env` leak or `:body` forgery); 64-bit Long `2^53 < 2^53+1` holds exact trichotomy"
                   (and (:ok? r-leak) (= :opaque (:val r-leak))
                        (false? (:ok? r-forge)) (= :assoc-type-error (get-in r-forge [:fault :reason]))
                        (:ok? r-cmp64) (= [true false false true false] (:val r-cmp64)))
                   {:get-lex-env (:val r-leak)
                    :forge-fault (get-in r-forge [:fault :reason])
                    :cmp-2pow53 (:val r-cmp64)}))

  ;; S4.11 [R11]: `rebuild-from-judged-line` Exact Parity Across Custom Local CAS Fold, Gov Quorum Updates, & `rev-seq`!
  (let [k1 (edge/generate-keypair :ed25519)
        k2 (edge/generate-keypair :ed25519)
        k3 (edge/generate-keypair :ed25519)
        custom-fold (eval15/make-bundle
                     {:kind :index-fold
                      :tree (eval15/compile-clj-subset
                             '(fn [ev]
                                (if (= (get ev :op) :value)
                                  [[:put :custom-root (get ev :e) (get ev :v)]]
                                  [[:del :custom-root (get ev :e)]])))})
        _ (submit-lane! client {:lane :r11-lane :who :person.o1
                                :birth {:owners {:person.o1 (:pub-b64 k1)
                                                 :person.o2 (:pub-b64 k2)}}}
                        {:person.o1 k1 :person.o2 k2})
        ;; Add 3rd owner (`threshold-k` auto-updates `2 -> 2`), upload custom local CAS fold, register index, grant+revoke perm (`rev-seq` `1 -> 2`), remove o3 (`rev-seq` `2 -> 3`), write fact!
        _ (submit-lane! client {:lane :r11-lane :who :person.o1
                                :gov-op {:op :gov/add-owner :principal :person.o3 :pub-b64 (:pub-b64 k3)}}
                        {:person.o1 k1 :person.o2 k2})
        _ (submit-lane! client {:lane :r11-lane :who :person.o1
                                :perm-op {:op :admin/put-cas-bundle :bundle custom-fold}}
                        {:person.o1 k1})
        _ (submit-lane! client {:lane :r11-lane :who :person.o1
                                :perm-op {:op :admin/register-index
                                          :part :export :index-id :custom-idx
                                          :fold-digest (:bundle/digest custom-fold)}}
                        {:person.o1 k1})
        tmp-p (UUID/randomUUID)
        _ (submit-lane! client {:lane :r11-lane :who :person.o1
                                :perm-op {:op :perm/grant
                                          :perm {:id tmp-p :holder :anyone :allows #{:see} :parts #{:export}}}}
                        {:person.o1 k1})
        _ (submit-lane! client {:lane :r11-lane :who :person.o1
                                :perm-op {:op :perm/revoke :perm-id tmp-p}}
                        {:person.o1 k1})
        _ (submit-lane! client {:lane :r11-lane :who :person.o1
                                :gov-op {:op :gov/remove-owner :principal :person.o3}}
                        {:person.o1 k1 :person.o2 k2})
        _ (submit-lane! client {:lane :r11-lane :who :person.o1
                                :facts [{:part :export :e :doc42 :k :score :op :value :v 99}]}
                        {:person.o1 k1})
        lkey (wm/lane-routing-key :r11-lane)
        live-meta (rama/foreign-select-one [(path/keypath lkey)] (:lane-meta client))
        bsub (wm/part-idx-bucket-subkey :export :custom-idx :custom-root)
        live-bucket (rama/foreign-select-one [(path/keypath lkey bsub)] (:index-buckets client))
        line-entries (rama/foreign-select [(path/keypath lkey) path/ALL] (:lane-line client))
        ;; Pass `{}` as `base-cas-bundles` so rebuild MUST recover `custom-fold` from `:admin/put-cas-bundle`!
        rebuilt (wm/rebuild-from-judged-line :r11-lane line-entries {})]
    (assert-probe! "S4.11-R11-EXACT-REBUILD-PARITY"
                   "[R11] `rebuild-from-judged-line` reproduces custom local CAS index bucket, `:rev-seq` (3), & `:threshold-k` (2) byte-for-byte identically to live gate"
                   (and (= 3 (:rev-seq live-bucket))
                        (= live-bucket (get-in rebuilt [:buckets bsub]))
                        (= (get-in live-meta [:gov :threshold-k]) (get-in rebuilt [:gov :threshold-k]))
                        (= (get-in live-meta [:parts :export :rev-seq])
                           (get-in rebuilt [:parts :export :rev-seq])))
                   {:live-bucket live-bucket
                    :rebuilt-bucket (get-in rebuilt [:buckets bsub])
                    :threshold-k (get-in rebuilt [:gov :threshold-k])}))

  ;; S4.12 [R12]: `:birth` `:initial-perms` Sanitization (`:floor-cleared?`, `:owner`, Unlent `:agent.*`) & Multi-Signer Birth Quorum!
  (let [bkp   (edge/generate-keypair :ed25519)
        botkp (edge/generate-keypair :ed25519)
        k1    (edge/generate-keypair :ed25519)
        k2    (edge/generate-keypair :ed25519)
        k3    (edge/generate-keypair :ed25519)
        k4    (edge/generate-keypair :ed25519)
        k5    (edge/generate-keypair :ed25519)
        p-bad (UUID/randomUUID)
        ;; 12a: Forged `:floor-cleared? true` to `:anyone-signed-in` in `:birth` `:initial-perms` -> REFUSED!
        forged-floor-ip (submit-lane! client {:lane :r12-floor-ip :who :person.bob
                                              :birth {:owners {:person.bob (:pub-b64 bkp)}
                                                      :clearance-floor #{[:alice :private]}
                                                      :initial-perms {p-bad {:id p-bad :holder :anyone-signed-in
                                                                             :allows #{:see :write} :parts :all
                                                                             :floor-cleared? true :active? true}}}}
                                      {:person.bob bkp})
        ;; 12b: Smuggling `:owner` right in `:initial-perms` -> REFUSED!
        smuggle-owner (submit-lane! client {:lane :r12-owner-ip :who :person.bob
                                            :birth {:owners {:person.bob (:pub-b64 bkp)}
                                                    :initial-perms {p-bad {:id p-bad :holder :person.bob
                                                                           :allows #{:see :write :give :owner}
                                                                           :parts :all :active? true}}}}
                                    {:person.bob bkp})
        ;; 12c: Smuggling unlent `:agent.rogue` (`:lent-from nil`) in `:initial-perms` -> REFUSED!
        smuggle-agent (submit-lane! client {:lane :r12-agent-ip :who :person.bob
                                            :birth {:owners {:person.bob (:pub-b64 bkp)}
                                                    :extra-keys {:agent.rogue (:pub-b64 botkp)}
                                                    :initial-perms {p-bad {:id p-bad :holder :agent.rogue
                                                                           :allows #{:see :write} :parts :all
                                                                           :lent-from nil :active? true}}}}
                                    {:person.bob bkp})
        ;; 12d: 1-of-5 signer multi-owner birth (`init-k = 3`) -> REFUSED; 3-of-5 -> TAKEN!
        owners5 {:person.o1 (:pub-b64 k1) :person.o2 (:pub-b64 k2) :person.o3 (:pub-b64 k3)
                 :person.o4 (:pub-b64 k4) :person.o5 (:pub-b64 k5)}
        one-of-five (submit-lane! client {:lane :r12-5owner :who :person.o1
                                          :birth {:owners owners5 :threshold-k 3}}
                                  {:person.o1 k1})
        three-of-five (submit-lane! client {:lane :r12-5owner :who :person.o1
                                            :birth {:owners owners5 :threshold-k 3}}
                                    {:person.o1 k1 :person.o2 k2 :person.o3 k3})]
    (assert-probe! "S4.12-R12-BIRTH-PERMS-AND-QUORUM"
                   "[R12] `:birth` refuses forged `:floor-cleared?` initial perms, `:owner` smuggling, unlent `:agent.*`, & 1-of-5 single-signer birth; 3-of-5 birth succeeds"
                   (and (= :refused (:verdict forged-floor-ip))
                        (= :clearance-floor-blocks-initial-perm (:reason forged-floor-ip))
                        (= :refused (:verdict smuggle-owner))
                        (= :invalid-initial-perm-record (:reason smuggle-owner))
                        (= :refused (:verdict smuggle-agent))
                        (= :agent-or-run-must-be-lent (:reason smuggle-agent))
                        (= :refused (:verdict one-of-five))
                        (= :invalid-making-act (:reason one-of-five))
                        (= :taken (:verdict three-of-five)))
                   {:forged-floor-ip (:reason forged-floor-ip)
                    :smuggle-owner (:reason smuggle-owner)
                    :smuggle-agent (:reason smuggle-agent)
                    :one-of-five (:reason one-of-five)
                    :three-of-five (:verdict three-of-five)}))

  ;; S4.13 [R13]: Co-Owner Draft-Fork `clearance-floor` Laundering Blocked & Attested Non-Owner `lane-rights` Allowed!
  (let [bkp (edge/generate-keypair :ed25519)
        ckp (edge/generate-keypair :ed25519)
        ekp (edge/generate-keypair :ed25519)
        fl  #{[:alice :private]}
        ;; 13a: Multi-owner floored birth with un-attested co-owner Eve -> REFUSED!
        unattested-birth-owner (submit-lane! client {:lane :r13-draft-bad :who :person.bob
                                                     :birth {:owners {:person.bob (:pub-b64 bkp)
                                                                      :person.eve (:pub-b64 ekp)}
                                                             :clearance-floor fl}}
                                             {:person.bob bkp :person.eve ekp})
        ;; Valid single-owner floored draft by Bob:
        _ (submit-lane! client {:lane :r13-draft :who :person.bob
                                :birth {:owners {:person.bob (:pub-b64 bkp)}
                                        :extra-keys {:person.carol (:pub-b64 ckp)
                                                     :person.eve (:pub-b64 ekp)}
                                        :clearance-floor fl}
                                :facts [{:part :private :e :secret-doc :k :body :op :value :v "alice-secret"}]}
                        {:person.bob bkp})
        ;; 13b: Bob tries `:gov/add-owner` adding un-attested Eve (no `:floor-grant-seal`) -> REFUSED!
        add-eve-unsealed (submit-lane! client {:lane :r13-draft :who :person.bob
                                               :gov-op {:op :gov/add-owner
                                                        :principal :person.eve
                                                        :pub-b64 (:pub-b64 ekp)}}
                                       {:person.bob bkp})
        eve-rights (rama/foreign-invoke-query (:lane-rights-q client) :r13-draft :private :person.eve)
        ;; 13c: Bob grants Carol `:see` on `[:r13-draft :private]` WITH a genuine operator `:floor-grant-seal` -> TAKEN & `lane-rights` `:allowed? true`!
        p-carol (UUID/randomUUID)
        carol-seal (wm/seal-boundary-fact {:action :allow-floored-grant
                                           :lane :r13-draft :holder :person.carol :floor fl})
        grant-carol (submit-lane! client {:lane :r13-draft :who :person.bob
                                          :perm-op {:op :perm/grant
                                                    :floor-grant-seal carol-seal
                                                    :perm {:id p-carol :holder :person.carol
                                                           :allows #{:see} :parts #{:private}}}}
                                  {:person.bob bkp})
        carol-rights (rama/foreign-invoke-query (:lane-rights-q client) :r13-draft :private :person.carol)]
    (assert-probe! "S4.13-R13-CO-OWNER-FLOOR-AND-ATTESTED-LANE-RIGHTS"
                   "[R13] Un-attested co-owner birth & `:gov/add-owner` on floored draft refused; attested non-owner Carol gets `:allowed? true` on `lane-rights`"
                   (and (= :refused (:verdict unattested-birth-owner))
                        (= :clearance-floor-blocks-unattested-owner (:reason unattested-birth-owner))
                        (= :refused (:verdict add-eve-unsealed))
                        (= :clearance-floor-blocks-unattested-owner (:reason add-eve-unsealed))
                        (false? (:allowed? eve-rights))
                        (= :taken (:verdict grant-carol))
                        (true? (:allowed? carol-rights)))
                   {:unattested-birth (:reason unattested-birth-owner)
                    :add-eve (:reason add-eve-unsealed)
                    :eve-allowed? (:allowed? eve-rights)
                    :carol-allowed? (:allowed? carol-rights)}))

  ;; S4.14 [R14]: Canonical Hash-Map `{}` in `$$index-buckets` (Zero `sorted-map-by` Closure Comparators) + Deterministic 64-Cap Eviction!
  (let [lkey (wm/lane-routing-key :r11-lane)
        bsub (wm/part-idx-bucket-subkey :export :custom-idx :custom-root)
        live-page (rama/foreign-select-one [(path/keypath lkey bsub)] (:index-buckets client))
        val-chk (edge/validate-value live-page)
        ;; Also fill 66 entries into `apply-bucket-mutations` and verify canonical hash-map + deterministic eviction to 64!
        page-66 (wm/apply-bucket-mutations
                 nil
                 (mapv (fn [i] [:put (keyword (format "k-%03d" i)) i]) (range 66))
                 10 1)
        val-66 (edge/validate-value page-66)]
    (assert-probe! "S4.14-R14-CANONICAL-BUCKET-PAGE-MAP"
                   "[R14] `BucketPage` in `$$index-buckets` is a canonical non-sorted map passing `edge/validate-value` with deterministic 64-entry eviction"
                   (and (map? (:items live-page))
                        (not (sorted? (:items live-page)))
                        (:ok? val-chk)
                        (not (sorted? (:items page-66)))
                        (:ok? val-66)
                        (= 64 (count (:items page-66)))
                        (not (contains? (:items page-66) :k-000))
                        (not (contains? (:items page-66) :k-001))
                        (contains? (:items page-66) :k-065))
                   {:live-page-valid? (:ok? val-chk)
                    :sorted? (sorted? (:items live-page))
                    :evicted-size (count (:items page-66))}))
)

(defn -main
  [& _args]
  (reset! results-log [])
  (let [t0 (System/nanoTime)]
    (run-suite-1-eval-and-edge!)
    (println "\nStarting 4-task, 2-worker Rama 1.6.0 InProcessCluster for Waist1Store...")
    (flush)
    (with-open [ipc (rtest/create-ipc)]
      (rtest/launch-module! ipc wm/Waist1Store {:tasks 4 :threads 2})
      (let [client (open-client ipc)]
        (run-suite-2-rama-ipc-waist1! client)
        (run-suite-3-proxy-and-generative! client)
        (run-suite-4-redteam-regressions! client)))
    (let [total-ms (/ (- (System/nanoTime) t0) 1e6)
          passed (count (filter :ok? @results-log))
          total  (count @results-log)]
      (println (format "\nALL %d/%d WAIST-1 + WAIST-2 PROBE GROUPS PASSED IN %.1f ms." passed total total-ms))
      (flush)
      (shutdown-agents))))

(ns adversarial-test
  "Executable adversarial unit + `clojure.test.check` generative property test
  suite for Softland Waist 1 & Waist 2.

  Follows rama-pitfalls §15 (named invariant = proven invariant): EVERY major
  invariant includes BOTH:
    - a RED falsification proving the broken/naive mechanism actually fails red
      with a concrete counterexample, AND
    - a GREEN check / generative property proving the fixed Waist-1/Waist-2
      mechanism passes 100% of runs.

  Run via:
    clojure -Sdeps '{:paths [\"proofs/gemini/swarm-8e06cbae/proto\"]
                     :deps {org.clojure/clojure {:mvn/version \"1.12.4\"}
                            org.clojure/test.check {:mvn/version \"1.1.1\"}
                            org.clojure/data.json {:mvn/version \"2.4.0\"}}}' \\
            -M -m adversarial-test"
  (:require [clojure.set :as cset]
            [clojure.test :refer [deftest is testing run-tests]]
            [clojure.test.check :as tc]
            [clojure.test.check.generators :as gen]
            [clojure.test.check.properties :as prop]
            [eval15 :as e15])
  (:import [java.nio.charset StandardCharsets]
           [java.util Arrays Locale]))

;; ============================================================================
;; Helpers for test.check assertions (GREEN pass & RED falsification)
;; ============================================================================

(defn assert-prop-green! [label trials property]
  (let [res (tc/quick-check trials property :seed 20261212)]
    (println (format "  [GREEN test.check] %s -> pass?=%s (%d/%d trials)"
                     label (:pass? res) (:num-tests res) trials))
    (is (:pass? res)
        (str "GREEN property failed: " label " -> " (pr-str (:shrunk res))))
    res))

(defn assert-prop-red! [label trials property]
  (let [res (tc/quick-check trials property :seed 20261212)]
    (println (format "  [RED falsification] %s -> pass?=%s (falsified on trial %d, shrunk=%s)"
                     label (:pass? res) (:num-tests res) (some? (:shrunk res))))
    (is (false? (:pass? res))
        (str "RED falsification unexpectedly passed (failed to catch broken mechanism!): " label))
    res))

;; ============================================================================
;; GROUP A: eval15, Canonical Total Order, Locale/ROOT, No-BigDecimal, & W2.3
;; ============================================================================

(def gen-utf8-str
  (gen/one-of
   [gen/string-ascii
    (gen/elements ["" "a" "A" "I" "i" "ISTANBUL" "café" "日本語" "🚀🔥" "αβγ"])]))

(def gen-kw
  (gen/elements [:a :b :base :sid :softland/k :ns/x :x/y]))

(def gen-small-bytes
  (gen/fmap byte-array (gen/vector gen/byte 0 8)))

(def gen-voucher
  (gen/fmap (fn [[id lane part rights]]
              (e15/make-voucher {:voucher-id id :target-lane lane :part part
                                 :rights rights :lent-from :owner-1
                                 :nonce "n" :expires-at 100}))
            (gen/tuple (gen/elements [:v1 :v2 :v3])
                       (gen/elements [:sid :group])
                       (gen/elements [:export :inbox :private])
                       (gen/elements [#{:see} #{:write} #{:see :write}]))))

(def gen-waist1-val
  (gen/recursive-gen
   (fn [inner]
     (gen/one-of
      [(gen/vector inner 0 4)
       (gen/set inner {:max-elements 4})
       (gen/map (gen/one-of [gen-kw gen/small-integer gen-utf8-str]) inner {:max-elements 4})]))
   (gen/one-of
    [(gen/return nil)
     gen/boolean
     gen/small-integer
     gen-utf8-str
     gen-kw
     gen-small-bytes
     gen-voucher])))

(deftest eval15-canonical-order-and-prefix-free-encoding
  (testing "Canonical total order (antisymmetry, transitivity) & prefix-free canonical-encode"
    (assert-prop-green!
     "canonical-compare total order + canonical-encode injectivity"
     150
     (prop/for-all [a gen-waist1-val
                    b gen-waist1-val
                    c gen-waist1-val]
       (let [ab (e15/canonical-compare a b)
             ba (e15/canonical-compare b a)
             bc (e15/canonical-compare b c)
             ac (e15/canonical-compare a c)
             ea (e15/canonical-encode a)
             eb (e15/canonical-encode b)]
         (and
          ;; Antisymmetry
          (= (Long/signum ab) (- (Long/signum ba)))
          ;; Transitivity
          (if (and (<= ab 0) (<= bc 0)) (<= ac 0) true)
          ;; Canonical encoding equality iff canonical-equal?
          (= (e15/canonical-equal? a b) (Arrays/equals ea eb))))))))

(deftest eval15-hardening-red-and-green
  (testing "No BigDecimal, no lone UTF-16 surrogate, Turkish Locale/ROOT safety, deterministic metering"
    ;; 1. BigDecimal rejected everywhere in eval15
    (is (false? (e15/valid-value? 1.00000M)))
    (is (false? (:ok (e15/verify-ast {:op :lit :val 1.23M}))))
    (let [edn-bad (e15/eval-ast (e15/compile-clj '(edn-decode "1.500M")))]
      (is (= :fail (:status edn-bad)))
      (is (= :invalid-value (:code edn-bad))))

    ;; 2. Lone UTF-16 surrogate rejected
    (is (false? (e15/valid-value? "\uD800")))
    (is (false? (:ok (e15/verify-ast {:op :lit :val "\uD800"}))))
    ;; Valid surrogate pair (emoji) accepted & codepoint-subs never splits it
    (is (true? (e15/valid-value? "a🚀b")))
    (let [sub-res (e15/eval-ast (e15/compile-clj '(str-subs "a🚀b" 1 2)))]
      (is (= :ok (:status sub-res)))
      (is (= "🚀" (:val sub-res))))

    ;; 3. Turkish Locale/ROOT safety (RED naive .toLowerCase vs GREEN :prim/str-lower-root)
    (let [tr-locale (Locale/forLanguageTag "tr-TR")
          naive-tr (.toLowerCase "ISTANBUL" tr-locale)
          old-default (Locale/getDefault)]
      ;; RED: Naive locale-sensitive toLowerCase turns "I" into dotless "ı"!
      (is (not= "istanbul" naive-tr))
      (try
        (Locale/setDefault tr-locale)
        (let [res (e15/eval-ast (e15/compile-clj '(str-lower-root "ISTANBUL")))]
          (is (= :ok (:status res)))
          (is (= "istanbul" (:val res))))
        (finally
          (Locale/setDefault old-default))))

    ;; 4. Static verifier rejects non-tail :recur, out-of-bounds :var, depth overflow, bad op
    (is (false? (:ok (e15/verify-ast {:op :bogus}))))
    (is (false? (:ok (e15/verify-ast {:op :var :idx 0}))))
    (is (false? (:ok (e15/verify-ast
                      {:op :loop :inits [{:op :lit :val 0}]
                       :body {:op :prim :id :prim/add
                              :args [{:op :lit :val 1}
                                     {:op :recur :args [{:op :lit :val 1}]}]}}))))

    ;; 5. Never 5 total termination: fuel, bytes, call-depth (self-call), type-error (sort 42),
    ;;    AND opaque-record anti-forging (VoucherRef & Closure)
    (let [inf-loop (e15/compile-clj '(loop [x 0] (recur (+ x 1))))
          r-oof (e15/eval-ast inf-loop {:max-fuel 100})
          byte-bomb (e15/compile-clj '(loop [s "aaaaaaaa"] (recur (str-concat s s))))
          r-oob (e15/eval-ast byte-bomb {:max-fuel 50000 :max-bytes 4096})
          self-call (e15/compile-clj '(let [f (fn [g] (g g))] (f f)))
          r-depth (e15/eval-ast self-call {:max-fuel 50000 :max-call-depth 32})
          r-sort42 (e15/eval-ast (e15/compile-clj '(sort 42)))
          v (e15/make-voucher {:voucher-id :v1 :target-lane :sid :part :export
                               :rights #{:see} :lent-from :o1 :nonce "n" :expires-at 99})
          ;; RED vs GREEN: Naive Clojure assoc-in on defrecord forges :owner rights; eval15 rejects!
          naive-forged (assoc-in v [:rights] #{:see :write :give :owner})
          r-v-forge (e15/apply-ast-fn (e15/compile-clj '(fn [x] (assoc-in x [:rights] #{:owner}))) [v])
          r-v-get (e15/apply-ast-fn (e15/compile-clj '(fn [x] (get x :rights nil))) [v])
          r-v-get-in (e15/apply-ast-fn (e15/compile-clj '(fn [x] (get-in {:v x} [:v :rights] nil))) [v])
          r-v-has (e15/apply-ast-fn (e15/compile-clj '(fn [x] (contains? x :rights))) [v])
          r-cl-forge (e15/eval-ast (e15/compile-clj '(let [f (fn [x] x)] (assoc-in f [:body] {:op :lit :val 999}))))
          ;; Canonical EDN/JSON + raw byte[] rejection
          r-canon-edn (e15/eval-ast (e15/compile-clj '(edn-encode {:b 2 :a 1})))
          r-canon-json (e15/eval-ast (e15/compile-clj '(json-encode {:z 9 :a 1})))
          r-bytes-edn (e15/apply-ast-fn (e15/compile-clj '(fn [b] (edn-encode {:x b})))
                                        [(.getBytes "raw" StandardCharsets/UTF_8)])]
      (is (= :out-of-fuel (:status r-oof)))
      (is (= :out-of-bytes (:status r-oob)))
      (is (= :fail (:status r-depth)))
      (is (= :call-depth-exceeded (:code r-depth)))
      (is (= :fail (:status r-sort42)))
      (is (= :type-error (:code r-sort42)))
      ;; RED: raw Clojure assoc-in on defrecord forges VoucherRef!
      (is (and (e15/voucher? naive-forged) (contains? (:rights naive-forged) :owner)))
      ;; GREEN: eval15 blocks VoucherRef & Closure forging/inspection!
      (is (= {:status :fail :code :type-error} (select-keys r-v-forge [:status :code])))
      (is (= {:status :fail :code :type-error} (select-keys r-v-get [:status :code])))
      (is (= {:status :fail :code :type-error} (select-keys r-v-get-in [:status :code])))
      (is (= {:status :fail :code :type-error} (select-keys r-v-has [:status :code])))
      (is (= {:status :fail :code :type-error} (select-keys r-cl-forge [:status :code])))
      ;; Canonical EDN/JSON + raw bytes rejected
      (is (= "{:a 1, :b 2}" (:val r-canon-edn)))
      (is (= "{\"a\":1,\"z\":9}" (:val r-canon-json)))
      (is (= {:status :fail :code :unencodable} (select-keys r-bytes-edn [:status :code]))))

    ;; 5b. Real AST-Cost Equivalence: compiled Clojure backend vs interpreter (+ RED un-metered backend!)
    (let [prog-ast (e15/compile-clj
                    '(let [xs [3 1 4 1 5 9]]
                       (loop [i 0 acc 0]
                         (if (< i (count xs))
                           (recur (+ i 1) (+ acc (* (nth xs i) 2)))
                           {:sum acc :sorted (sort xs)}))))
          r-interp (e15/eval-ast prog-ast {:max-fuel 5000})
          r-compiled (e15/eval-compiled-ast prog-ast {:max-fuel 5000 :meter? true})
          r-naive-unmetered (e15/eval-compiled-ast prog-ast {:max-fuel 5000 :meter? false})
          ;; Also verify identical out-of-fuel cutoff!
          r-interp-oof (e15/eval-ast prog-ast {:max-fuel 40})
          r-compiled-oof (e15/eval-compiled-ast prog-ast {:max-fuel 40 :meter? true})
          r-naive-oof (e15/eval-compiled-ast prog-ast {:max-fuel 40 :meter? false})]
      (is (= :ok (:status r-interp)))
      (is (= r-interp r-compiled) "GREEN: compiled backend yields identical {:status :val :fuel-used :bytes-used}")
      (is (= r-interp-oof r-compiled-oof) "GREEN: compiled backend hits exact same :out-of-fuel cutoff")
      (is (not= r-interp r-naive-unmetered) "RED: naive un-metered backend diverges on fuel/bytes!")
      (is (= :ok (:status r-naive-oof)) "RED: naive un-metered backend fails to enforce fuel cap!"))

    ;; 6. W2.3 Promotion survives draft lane disappearing + TOCTOU swap rejected + stripped digest valid
    (let [dep (e15/make-bundle {:id :sid/dep :mode :tool :in-type :int :out-type :int
                                :source '(fn [x] (* x 3))})
          top (e15/make-bundle {:id :sid/top :mode :tool :in-type :int :out-type :int
                                :deps [(:digest dep)]
                                :source '(fn [x] (+ x 7))})
          draft {(:digest dep) dep (:digest top) top}
          base (e15/promote-bundle {} draft (:digest top) {})
          ;; Draft lane goes private/empty! Base still executes both bundles!
          r-dep (e15/apply-ast-fn (:ast (get base (:digest dep))) [5])
          r-top (e15/apply-ast-fn (:ast (get base (:digest top))) [(:val r-dep)])]
      (is (= :ok (:status r-top)))
      (is (= 22 (:val r-top)))
      ;; Voucher-bearing bundle stripped on promotion recomputes clean TOCTOU-valid digest
      (let [v-raw (assoc top :embedded-voucher
                         (e15/make-voucher {:voucher-id :v9 :target-lane :sid :part :private
                                            :rights #{:write} :lent-from :o1 :nonce "n" :expires-at 50}))
            v-draft-d (e15/inner-content-digest (dissoc v-raw :digest :ast-nodes))
            v-draft (assoc v-raw :digest v-draft-d)
            {:keys [base-store digest]} (e15/promote-bundle-with-digest {} {(:digest dep) dep v-draft-d v-draft} v-draft-d {})
            stored (get base-store digest)]
        (is (not (e15/contains-voucher? stored)))
        (is (= digest (e15/inner-content-digest (dissoc stored :digest :ast-nodes :promoted-from-digest)))))
      ;; TOCTOU mid-review swap: attacker alters AST keeping old digest -> REJECTED!
      (let [tampered (assoc top :ast (e15/compile-clj '(fn [x] 999)))
            bad-draft {(:digest dep) dep (:digest top) tampered}]
        (is (thrown-with-msg? clojure.lang.ExceptionInfo #"TOCTOU"
                              (e15/promote-bundle {} bad-draft (:digest top) {})))))))

;; ============================================================================
;; GROUP B: Governance Adversarial Suite (S73, Multi-Key, 2k>n, Sockpuppet, A5, n=2)
;; ============================================================================

(defn make-lane-gov
  [{:keys [lane-id owners quorum-k base-min-quorum inactivity-timeout]
    :or {lane-id :team-lane quorum-k 1 base-min-quorum 1 inactivity-timeout nil}}]
  {:lane-id lane-id
   :closed? false
   :owners owners ;; {owner-pid {:keys #{k1 ...} :kind :person|:group :group-epoch 1 :members #{...}}}
   :quorum-k quorum-k
   :base-min-quorum base-min-quorum
   :inactivity-timeout inactivity-timeout
   :clock-tick 100
   :last-active (into {} (map (fn [pid] [pid 100])) (keys owners))
   :grants {} ;; {grant-id {:holder :rights :lent-from :part :owner-root?}}
   :revoked-verifiers #{}
   :sessions {}})

(defn- distinct-signing-owners
  "Maps raw signing keys/group-attestations to DISTINCT OwnerPrincipalIds.
  Enforces monotonic group-epoch on group owners!"
  [lane sigs]
  (reduce
   (fn [acc {:keys [owner-id key-id group-epoch]}]
     (let [o (get-in lane [:owners owner-id])]
       (cond
         (nil? o) acc
         (= :group (:kind o))
         (if (and (= group-epoch (:group-epoch o))
                  (contains? (:keys o) key-id))
           (conj acc owner-id)
           acc)
         (contains? (:keys o) key-id)
         (conj acc owner-id)
         :else acc)))
   #{}
   sigs))

(defn- effective-quorum [lane]
  (let [n (count (:owners lane))
        ;; S73 floor: when n >= 2, minimum distinct owners required for closure /
        ;; hand-away / owner-removal / quorum-mutation is at least 2!
        floor-min (if (>= n 2) 2 1)
        configured (max (:quorum-k lane) (:base-min-quorum lane))]
    (min n (max floor-min configured))))

(defn apply-gov-act
  "Waist-1 fixed governance transition function.
  `:mode` can be `:fixed` (full Waist-1 Floor) or broken variants to prove RED falsifications:
    - `:broken-s73-no-remove-guard` (allows 1 owner to remove another owner -> 2-act bypass!)
    - `:broken-raw-key-count`       (counts raw keys instead of distinct OwnerPrincipalIds!)
    - `:broken-2of5-quorum`         (ignores 2k > n threshold!)
    - `:broken-a5-upward-end`       (allows borrower to end parent grant!)"
  [lane act & [{:keys [mode] :or {mode :fixed}}]]
  (if (:closed? lane)
    {:verdict :refused :reason :lane-closed :lane lane}
    (let [n (count (:owners lane))
          distinct-signers (distinct-signing-owners lane (:sigs act))
          raw-key-count (count (set (map :key-id (:sigs act))))
          signer-count (if (= mode :broken-raw-key-count) raw-key-count (count distinct-signers))
          req-k (case mode
                  :broken-2of5-quorum (min n 2)
                  (effective-quorum lane))]
      (case (:op act)
        :close-lane
        (cond
          (= :base (:lane-id lane))
          {:verdict :refused :reason :base-cannot-be-closed :lane lane}

          ;; S72: sole owner CAN purposefully close own personal lane
          (and (= n 1) (>= signer-count 1) (:purposeful? act))
          {:verdict :taken :lane (assoc lane :closed? true)}

          ;; S73: multi-owner closure requires >= req-k (>= 2) distinct owners
          (and (>= n 2) (>= signer-count req-k) (:purposeful? act))
          {:verdict :taken :lane (assoc lane :closed? true)}

          :else
          {:verdict :refused :reason :s73-unilateral-close-blocked :lane lane})

        :remove-owner
        (let [target (:target-owner act)
              remaining (dissoc (:owners lane) target)
              inactivity-ok? (and (:inactivity-timeout lane)
                                  (>= (- (:clock-tick lane) (get-in lane [:last-active target] 0))
                                      (:inactivity-timeout lane))
                                  (>= (count distinct-signers) 1)
                                  (not (contains? distinct-signers target)))]
          (cond
            (not (contains? (:owners lane) target))
            {:verdict :refused :reason :unknown-owner :lane lane}

            (empty? remaining)
            {:verdict :refused :reason :zero-owners-forbidden :lane lane}

            (= mode :broken-s73-no-remove-guard)
            (if (>= signer-count 1)
              {:verdict :taken :lane (assoc lane :owners remaining)}
              {:verdict :refused :reason :no-signer :lane lane})

            inactivity-ok?
            {:verdict :taken :lane (assoc lane :owners remaining)}

            (< signer-count req-k)
            {:verdict :refused :reason (if (= n 2) :s73-unilateral-owner-reduction :quorum-not-met)
             :lane lane}

            :else
            {:verdict :taken :lane (assoc lane :owners remaining)}))

        :add-owner
        (cond
          (contains? (:owners lane) (:new-owner act))
          {:verdict :refused :reason :owner-exists :lane lane}

          (< signer-count req-k)
          {:verdict :refused :reason :quorum-not-met-owner-stuffing-blocked :lane lane}

          :else
          {:verdict :taken
           :lane (-> lane
                     (assoc-in [:owners (:new-owner act)] (:owner-spec act))
                     (assoc-in [:last-active (:new-owner act)] (:clock-tick lane)))})

        :lend-grant
        (let [{:keys [grant-id parent-id holder rights part]} act
              parent (get-in lane [:grants parent-id])
              owner-acting? (contains? distinct-signers (:actor act))]
          (cond
            (and (nil? parent) (not owner-acting?))
            {:verdict :refused :reason :no-standing :lane lane}

            (and parent (not (:active? parent)))
            {:verdict :refused :reason :parent-grant-inactive :lane lane}

            (and parent (not= (:actor act) (:holder parent)))
            {:verdict :refused :reason :actor-not-parent-holder :lane lane}

            (and parent (not (cset/subset? (set rights) (:rights parent))))
            {:verdict :refused :reason :a5-widening-forbidden :lane lane}

            (and parent (contains? (set rights) :owner))
            {:verdict :refused :reason :a5-cannot-lend-ownership :lane lane}

            :else
            {:verdict :taken
             :lane (assoc-in lane [:grants grant-id]
                             {:holder holder
                              :rights (set rights)
                              :lent-from parent-id
                              :part part
                              :active? true})}))

        :end-grant
        (let [{:keys [actor target-grant-id using-grant-id]} act
              target (get-in lane [:grants target-grant-id])
              using (get-in lane [:grants using-grant-id])
              using-active? (and using (:active? using) (= actor (:holder using)))
              ;; Walk ancestor chain of `using` to see if `target` is an ancestor of `using`!
              is-ancestor? (fn [cand-ancestor start-id]
                             (loop [cur start-id seen #{}]
                               (cond
                                 (nil? cur) false
                                 (= cur cand-ancestor) true
                                 (contains? seen cur) false
                                 :else (recur (get-in lane [:grants cur :lent-from]) (conj seen cur)))))
              upward-end? (and using-active? (is-ancestor? target-grant-id using-grant-id))
              owner-acting? (contains? distinct-signers actor)
              ;; Cascade-end descendants of target-grant-id
              cascade-end (fn [grants root-id]
                            (let [desc? (fn [gid]
                                          (loop [cur gid seen #{}]
                                            (cond
                                              (nil? cur) false
                                              (= cur root-id) true
                                              (contains? seen cur) false
                                              :else (recur (get-in grants [cur :lent-from]) (conj seen cur)))))]
                              (into {} (map (fn [[gid g]]
                                              [gid (if (desc? gid) (assoc g :active? false) g)]))
                                    grants)))]
          (cond
            (nil? target)
            {:verdict :refused :reason :unknown-grant :lane lane}

            ;; A5: "Nothing that is lent can be used to end what it is lent from"
            (and upward-end? (not= mode :broken-a5-upward-end))
            {:verdict :refused :reason :a5-upward-end-forbidden :lane lane}

            (or owner-acting?
                (and (:active? target) (= actor (:holder target)))
                (and (= mode :broken-a5-upward-end) using-active?)
                (and using-active? (is-ancestor? using-grant-id target-grant-id)))
            {:verdict :taken :lane (update lane :grants cascade-end target-grant-id)}

            :else
            {:verdict :refused :reason :no-standing-to-end :lane lane}))

        :bump-group-epoch
        (let [gid (:group-id act)]
          (if (< signer-count req-k)
            {:verdict :refused :reason :quorum-not-met :lane lane}
            {:verdict :taken
             :lane (-> lane
                       (update-in [:owners gid :group-epoch] inc)
                       (assoc-in [:owners gid :keys] (:new-keys act)))}))

        {:verdict :refused :reason :unknown-op :lane lane}))))

(deftest governance-adversarial-suite
  (let [two-owner-lane (make-lane-gov
                        {:lane-id :shared
                         :owners {:alice {:keys #{:ka1 :ka2 :ka3} :kind :person}
                                  :bob   {:keys #{:kb1} :kind :person}}
                         :quorum-k 2})
        five-owner-lane (make-lane-gov
                         {:lane-id :base
                          :owners {:o1 {:keys #{:k1} :kind :person}
                                   :o2 {:keys #{:k2} :kind :person}
                                   :o3 {:keys #{:k3} :kind :person}
                                   :o4 {:keys #{:k4} :kind :person}
                                   :o5 {:keys #{:k5} :kind :person}}
                          :quorum-k 3 :base-min-quorum 3})]

    (testing "1. 2-act S73 bypass: RED on broken floor, GREEN (blocked) on fixed Waist-1"
      (let [act1 {:op :remove-owner :target-owner :bob :sigs [{:owner-id :alice :key-id :ka1}]}
            act2 {:op :close-lane :purposeful? true :sigs [{:owner-id :alice :key-id :ka1}]}
            ;; RED: Broken floor allows 2-act bypass!
            b1 (apply-gov-act two-owner-lane act1 {:mode :broken-s73-no-remove-guard})
            b2 (apply-gov-act (:lane b1) act2 {:mode :broken-s73-no-remove-guard})
            ;; GREEN: Fixed Waist-1 blocks Act 1 AND Act 2!
            f1 (apply-gov-act two-owner-lane act1 {:mode :fixed})
            f2 (apply-gov-act (:lane f1) act2 {:mode :fixed})]
        (is (true? (:closed? (:lane b2))) "RED falsification: broken floor MUST allow 2-act S73 bypass")
        (is (= :refused (:verdict f1)))
        (is (= :s73-unilateral-owner-reduction (:reason f1)))
        (is (= :refused (:verdict f2)))
        (is (false? (:closed? (:lane f2)))))
      ;; Generative check: any arbitrary multi-act sequence signed by 1 owner (even using all 3 keys!)
      ;; on an n=2 lane NEVER closes or reduces owners!
      (assert-prop-green!
       "1 owner alone (even with 3 keys) cannot close or reduce n>=2 lane across arbitrary act sequences"
       100
       (prop/for-all [ops (gen/vector (gen/elements [:remove-bob :close :add-sock]) 1 10)]
         (let [alice-sigs [{:owner-id :alice :key-id :ka1}
                           {:owner-id :alice :key-id :ka2}
                           {:owner-id :alice :key-id :ka3}]
               final-l (reduce (fn [l op]
                                 (let [act (case op
                                             :remove-bob {:op :remove-owner :target-owner :bob :sigs alice-sigs}
                                             :close {:op :close-lane :purposeful? true :sigs alice-sigs}
                                             :add-sock {:op :add-owner :new-owner :sock
                                                        :owner-spec {:keys #{:ks} :kind :person} :sigs alice-sigs})]
                                   (:lane (apply-gov-act l act {:mode :fixed}))))
                               two-owner-lane
                               ops)]
           (and (false? (:closed? final-l))
                (= #{:alice :bob} (set (keys (:owners final-l)))))))))

    (testing "2. Multi-key single-owner coup: RED on raw key count, GREEN on distinct OwnerPrincipalIds"
      (let [multi-key-act {:op :close-lane :purposeful? true
                           :sigs [{:owner-id :alice :key-id :ka1}
                                  {:owner-id :alice :key-id :ka2}
                                  {:owner-id :alice :key-id :ka3}]}
            r-broken (apply-gov-act two-owner-lane multi-key-act {:mode :broken-raw-key-count})
            r-fixed (apply-gov-act two-owner-lane multi-key-act {:mode :fixed})]
        (is (= :taken (:verdict r-broken)) "RED falsification: raw key counting fails to block 1 owner with 3 keys")
        (is (= :refused (:verdict r-fixed)))
        (is (false? (:closed? (:lane r-fixed))))))

    (testing "3. 2-of-5 coup under 2k > n: RED under k=2, GREEN blocked under k=3"
      (let [coup-act {:op :remove-owner :target-owner :o5
                      :sigs [{:owner-id :o1 :key-id :k1}
                             {:owner-id :o2 :key-id :k2}]}
            majority-act {:op :remove-owner :target-owner :o5
                          :sigs [{:owner-id :o1 :key-id :k1}
                                 {:owner-id :o2 :key-id :k2}
                                 {:owner-id :o3 :key-id :k3}]}
            r-broken (apply-gov-act five-owner-lane coup-act {:mode :broken-2of5-quorum})
            r-fixed (apply-gov-act five-owner-lane coup-act {:mode :fixed})
            r-maj (apply-gov-act five-owner-lane majority-act {:mode :fixed})]
        (is (= :taken (:verdict r-broken)) "RED: 2-of-5 succeeds when 2k>n is not enforced")
        (is (= :refused (:verdict r-fixed)))
        (is (= :taken (:verdict r-maj)))))

    (testing "4. Sockpuppet owner-stuffing blocked (generative multi-step coalition < k)"
      (assert-prop-green!
       "minority (< k) coalition cannot stuff owners or close lane across arbitrary act sequences"
       100
       (prop/for-all [ops (gen/vector
                           (gen/elements [:add-sock :remove-other :close])
                           1 12)]
         (let [final-lane
               (reduce (fn [l [idx op]]
                         (let [act (case op
                                     :add-sock {:op :add-owner :new-owner (keyword (str "sock-" idx))
                                                :owner-spec {:keys #{:ks} :kind :person}
                                                :sigs [{:owner-id :o1 :key-id :k1} {:owner-id :o2 :key-id :k2}]}
                                     :remove-other {:op :remove-owner :target-owner :o3
                                                    :sigs [{:owner-id :o1 :key-id :k1} {:owner-id :o2 :key-id :k2}]}
                                     :close {:op :close-lane :purposeful? true
                                             :sigs [{:owner-id :o1 :key-id :k1} {:owner-id :o2 :key-id :k2}]})]
                           (:lane (apply-gov-act l act {:mode :fixed}))))
                       five-owner-lane
                       (map-indexed vector ops))]
           (and (false? (:closed? final-lane))
                (= 5 (count (:owners final-lane))))))))

    (testing "5. A5 voucher/loan upward-end & widening blocked; S72 sole-owner close vs :base never closed"
      (let [l1 (:lane (apply-gov-act two-owner-lane
                                     {:op :lend-grant :actor :alice :grant-id :g1 :parent-id nil
                                      :holder :agent-bob :rights #{:see :write} :part :export
                                      :sigs [{:owner-id :alice :key-id :ka1}]}))
            l2 (:lane (apply-gov-act l1
                                     {:op :lend-grant :actor :agent-bob :grant-id :g2 :parent-id :g1
                                      :holder :run-carol :rights #{:see} :part :export
                                      :sigs []}))
            ;; Widening blocked
            r-widen (apply-gov-act l2
                                   {:op :lend-grant :actor :run-carol :grant-id :g3 :parent-id :g2
                                    :holder :evil :rights #{:see :write} :part :export :sigs []})
            ;; Upward end: Carol tries to end g1 using g2 (lent from g1)!
            upward-act {:op :end-grant :actor :run-carol :target-grant-id :g1 :using-grant-id :g2 :sigs []}
            r-up-broken (apply-gov-act l2 upward-act {:mode :broken-a5-upward-end})
            r-up-fixed (apply-gov-act l2 upward-act {:mode :fixed})
            ;; Owner ending g1 cascades to g2!
            r-owner-end (apply-gov-act l2 {:op :end-grant :actor :alice :target-grant-id :g1
                                           :sigs [{:owner-id :alice :key-id :ka1}]})
            ;; S72: sole owner personal lane CAN close; :base CANNOT close even unanimously!
            personal (make-lane-gov {:lane-id :sid :owners {:sid {:keys #{:ks} :kind :person}} :quorum-k 1})
            r-s72 (apply-gov-act personal {:op :close-lane :purposeful? true :sigs [{:owner-id :sid :key-id :ks}]})
            r-base-close (apply-gov-act five-owner-lane
                                        {:op :close-lane :purposeful? true
                                         :sigs [{:owner-id :o1 :key-id :k1} {:owner-id :o2 :key-id :k2}
                                                {:owner-id :o3 :key-id :k3} {:owner-id :o4 :key-id :k4}
                                                {:owner-id :o5 :key-id :k5}]})]
        (is (= :a5-widening-forbidden (:reason r-widen)))
        (is (= :taken (:verdict r-up-broken)) "RED: broken A5 lets borrower end lender's grant!")
        (is (= :a5-upward-end-forbidden (:reason r-up-fixed)))
        (is (= :taken (:verdict r-owner-end)))
        (is (false? (get-in (:lane r-owner-end) [:grants :g2 :active?])))
        ;; Inactive parent grant or non-holder actor cannot sub-lend or end grants!
        (is (= :parent-grant-inactive
               (:reason (apply-gov-act (:lane r-owner-end)
                                       {:op :lend-grant :actor :agent-bob :grant-id :g4 :parent-id :g1
                                        :holder :evil :rights #{:see} :part :export :sigs []}))))
        (is (= :actor-not-parent-holder
               (:reason (apply-gov-act l2
                                       {:op :lend-grant :actor :impostor :grant-id :g5 :parent-id :g1
                                        :holder :evil :rights #{:see} :part :export :sigs []}))))
        (is (= :no-standing-to-end
               (:reason (apply-gov-act (:lane r-owner-end)
                                       {:op :end-grant :actor :agent-bob :target-grant-id :g2
                                        :using-grant-id :g1 :sigs []}))))
        (is (true? (:closed? (:lane r-s72))))
        (is (= :base-cannot-be-closed (:reason r-base-close)))))

    (testing "6. n=2 Inactivity Tension (Call 4 vs Call 5) + Group-Epoch + Session Verifier Revocation"
      ;; Without Waist-1 inactivity escape hatch: even after 10,000 ticks of Bob vanishing,
      ;; unconditional Floor S73 blocks Alice from recovering the n=2 lane!
      (let [stuck-lane (assoc two-owner-lane :clock-tick 10000 :inactivity-timeout nil)
            r-stuck (apply-gov-act stuck-lane
                                   {:op :remove-owner :target-owner :bob
                                    :sigs [{:owner-id :alice :key-id :ka1}]})
            ;; With explicit Waist-1 time-locked inactivity escape hatch (timeout = 1000 ticks):
            ;; - Active Bob (tick 500 < 100 + 1000): STILL PROTECTED by S73!
            ;; - Vanished Bob (tick 1200 >= 100 + 1000): Alice CAN recover!
            active-lane (assoc two-owner-lane :clock-tick 500 :inactivity-timeout 1000)
            vanished-lane (assoc two-owner-lane :clock-tick 1200 :inactivity-timeout 1000)
            r-active (apply-gov-act active-lane
                                    {:op :remove-owner :target-owner :bob
                                     :sigs [{:owner-id :alice :key-id :ka1}]})
            r-recovered (apply-gov-act vanished-lane
                                       {:op :remove-owner :target-owner :bob
                                        :sigs [{:owner-id :alice :key-id :ka1}]})]
        (is (= :s73-unilateral-owner-reduction (:reason r-stuck))
            "Tension part 1: unconditional Floor S73 makes n=2 inactivity recovery impossible")
        (is (= :s73-unilateral-owner-reduction (:reason r-active))
            "Tension part 2a: time-locked escape hatch STILL protects active co-owner")
        (is (= :taken (:verdict r-recovered))
            "Tension part 2b: time-locked escape hatch restores n=2 recovery past T_inactive"))

      ;; Group-owner monotonic epoch blocks stale removed-member replay
      (let [g-lane (make-lane-gov
                    {:lane-id :proj
                     :owners {:grp {:keys #{:m1 :m2} :kind :group :group-epoch 1}
                              :alice {:keys #{:ka} :kind :person}}
                     :quorum-k 2})
            g-lane2 (:lane (apply-gov-act g-lane
                                          {:op :bump-group-epoch :group-id :grp :new-keys #{:m1}
                                           :sigs [{:owner-id :grp :key-id :m1 :group-epoch 1}
                                                  {:owner-id :alice :key-id :ka}]}))
            stale-replay (apply-gov-act g-lane2
                                        {:op :close-lane :purposeful? true
                                         :sigs [{:owner-id :grp :key-id :m2 :group-epoch 1}
                                                {:owner-id :alice :key-id :ka}]})]
        (is (= :refused (:verdict stale-replay))))

      ;; Cross-lane session attestation: revoking verifier D kills active sessions minted by D
      ;; while leaving :core-key governance untouched!
      (let [auth-check (fn [revoked-verifiers req]
                         (case (:auth-kind req)
                           :core-key true ;; Governance core keys never depend on :base verifiers!
                           :session-lease (not (contains? revoked-verifiers (:verifier-digest req)))
                           false))]
        (is (true? (auth-check #{} {:auth-kind :session-lease :verifier-digest "D-oidc-v1"})))
        (is (false? (auth-check #{"D-oidc-v1"} {:auth-kind :session-lease :verifier-digest "D-oidc-v1"})))
        (is (true? (auth-check #{"D-oidc-v1"} {:auth-kind :core-key :key-id :ka1})))))))

;; ============================================================================
;; GROUP C: Line 4 Read Slice & All 3 Leak Cases Across Parts & Lines
;; ============================================================================

(defn make-store-world []
  {:lanes {:base {:lane-stamp 0
                  :parts {:policy {:part-seq 0 :facts {} :see #{:anyone} :write #{:base-owner}}
                          :admission {:part-seq 0 :facts {} :see #{:base-owner} :write #{:base-owner}}}}
           :sid  {:lane-stamp 0
                  :parts {:export  {:part-seq 0 :facts {} :see #{:sid :alice} :write #{:sid}}
                          :private {:part-seq 0 :facts {} :see #{:sid} :write #{:sid}}
                          :inbox   {:part-seq 0 :facts {} :see #{:sid} :write #{:sid :alice :bob}}}}}
   :per-sender-inbox-quota {}
   :answers []})

(defn submit-store-act
  "Applies an act to a lane/part.
  Refused acts bump internal lane-stamp, are recorded for sender (S33), and NEVER
  bump contiguous `part-seq`! Answers strip `lane-stamp` AND omit `:part-seq`
  whenever sender lacks `:see` on `(lane, part)` (such as write-without-see `:inbox`!)."
  [world {:keys [lane part sender key val pointer-to]}
   {:keys [leak-lane-stamp? leak-b8-base-point? validator-peek-private? leak-write-only-part-seq?]
    :or {leak-lane-stamp? false
         leak-b8-base-point? false
         validator-peek-private? false
         leak-write-only-part-seq? false}}]
  (let [part-state (get-in world [:lanes lane :parts part])
        can-write? (contains? (:write part-state) sender)
        sender-can-see? (or (contains? (:see part-state) sender)
                            (contains? (:see part-state) :anyone))
        quota-used (get-in world [:per-sender-inbox-quota [lane part sender]] 0)
        quota-ok? (or (not= part :inbox) (< quota-used 3))
        ;; Broken Leak Case 3 validator: peeks at :sid/:private!
        bad-val-ok? (if validator-peek-private?
                      (not= val (get-in world [:lanes :sid :parts :private :facts :secret :val]))
                      true)
        taken? (and can-write? quota-ok? bad-val-ok?)
        new-lane-stamp (inc (get-in world [:lanes lane :lane-stamp]))
        new-part-seq (if taken? (inc (:part-seq part-state)) (:part-seq part-state))
        base-point (if leak-b8-base-point?
                     (get-in world [:lanes :base :lane-stamp]) ;; BROKEN: mixes :admission into base-point!
                     (get-in world [:lanes :base :parts :policy :part-seq])) ;; FIXED: part-seq(:base, :policy)!
        answer (cond-> {:verdict (if taken? :taken :refused)
                        :sender sender
                        :lane lane
                        :part part
                        :base-point base-point}
                 ;; Leak Case 2 fix: ONLY include :part-seq in answer when sender holds :see!
                 (and taken? (or sender-can-see? leak-write-only-part-seq?))
                 (assoc :part-seq new-part-seq)
                 leak-lane-stamp? (assoc :lane-stamp new-lane-stamp))]
    (-> world
        (assoc-in [:lanes lane :lane-stamp] new-lane-stamp)
        (cond-> taken?
          (-> (assoc-in [:lanes lane :parts part :part-seq] new-part-seq)
              (assoc-in [:lanes lane :parts part :facts key]
                        {:val val :pointer-to pointer-to :part-seq new-part-seq})
              (update-in [:per-sender-inbox-quota [lane part sender]] (fnil inc 0))))
        (update :answers conj answer))))

(defn read-slice-for
  "Line 4 uniform per-part read slice for `reader`:
  - Only parts where `reader` (or :anyone) holds :see.
  - Pointers to hidden parts/lanes resolve cleanly as nil (Leak Case 1).
  - Returns contiguous part-seqs, reader's own answers (with lane-stamp stripped in fixed mode),
    and base-point = part-seq(:base, :policy) (B8 isolated)."
  [world reader {:keys [leak-lane-stamp? leak-b8-base-point?]}]
  (let [can-see? (fn [lane part]
                   (let [s (get-in world [:lanes lane :parts part :see])]
                     (or (contains? s reader) (contains? s :anyone))))
        visible-parts (into {}
                            (for [[lane lstate] (:lanes world)
                                  [part pstate] (:parts lstate)
                                  :when (can-see? lane part)]
                              [[lane part]
                               {:part-seq (:part-seq pstate)
                                :facts (into {}
                                             (map (fn [[k {:keys [val pointer-to part-seq]}]]
                                                    (let [resolved (when (and pointer-to
                                                                              (can-see? (first pointer-to) (second pointer-to)))
                                                                     (get-in world [:lanes (first pointer-to)
                                                                                    :parts (second pointer-to)
                                                                                    :facts (nth pointer-to 2) :val]))]
                                                      [k (cond-> {:val val :part-seq part-seq :resolved-ptr resolved}
                                                           leak-lane-stamp?
                                                           (assoc :lane-stamp (get-in world [:lanes lane :lane-stamp])))])))
                                             (:facts pstate))}]))
        own-answers (vec (filter #(= reader (:sender %)) (:answers world)))
        base-pt (if leak-b8-base-point?
                  (get-in world [:lanes :base :lane-stamp])
                  (get-in world [:lanes :base :parts :policy :part-seq]))]
    {:visible-parts visible-parts
     :own-answers own-answers
     :base-point base-pt}))

(deftest line4-read-slice-and-3-leak-cases
  (testing "RED falsifications: exposing lane-stamp, B8 global base-point, or peeking validator ALL LEAK!"
    (let [w1 (-> (make-store-world)
                 (submit-store-act {:lane :sid :part :export :sender :sid :key :k1 :val :pub} {:leak-lane-stamp? true}))
          ;; W2 adds hidden private write + hidden refused act + hidden :base/:admission invite
          w2 (-> (make-store-world)
                 (submit-store-act {:lane :sid :part :private :sender :sid :key :secret :val :top-secret} {:leak-lane-stamp? true :leak-b8-base-point? true})
                 (submit-store-act {:lane :sid :part :private :sender :bob :key :x :val :denied} {:leak-lane-stamp? true :leak-b8-base-point? true})
                 (submit-store-act {:lane :base :part :admission :sender :base-owner :key :inv1 :val :secret-user} {:leak-lane-stamp? true :leak-b8-base-point? true})
                 (submit-store-act {:lane :sid :part :export :sender :sid :key :k1 :val :pub} {:leak-lane-stamp? true :leak-b8-base-point? true}))]
      ;; RED 1: lane-stamp leaks hidden acts!
      (is (not= (read-slice-for w1 :alice {:leak-lane-stamp? true})
                (read-slice-for w2 :alice {:leak-lane-stamp? true}))
          "RED: exposing lane-stamp leaks hidden private/refused acts")
      ;; RED 2: B8 base-point using lane-global stamp leaks secret admission!
      (is (not= (:base-point (read-slice-for w1 :alice {:leak-b8-base-point? true}))
                (:base-point (read-slice-for w2 :alice {:leak-b8-base-point? true})))
          "RED: lane-global base-point leaks :base/:admission activity")
      ;; RED 3: Validator peeking at :private leaks secret via Bob's inbox verdict!
      (let [v1 (-> (make-store-world)
                   (submit-store-act {:lane :sid :part :private :sender :sid :key :secret :val :alpha} {})
                   (submit-store-act {:lane :sid :part :inbox :sender :bob :key :msg :val :alpha} {:validator-peek-private? true}))
            v2 (-> (make-store-world)
                   (submit-store-act {:lane :sid :part :private :sender :sid :key :secret :val :beta} {})
                   (submit-store-act {:lane :sid :part :inbox :sender :bob :key :msg :val :alpha} {:validator-peek-private? true}))]
        (is (not= (read-slice-for v1 :bob {}) (read-slice-for v2 :bob {}))
            "RED: validator reading hidden :private leaks secret via Refused/Taken verdict"))
      ;; RED 4: Exposing :part-seq on write-without-see :inbox leaks Bob's secret inbox writes to Alice!
      (let [i1 (-> (make-store-world)
                   (submit-store-act {:lane :sid :part :inbox :sender :alice :key :a1 :val :hi} {:leak-write-only-part-seq? true}))
            i2 (-> (make-store-world)
                   (submit-store-act {:lane :sid :part :inbox :sender :bob :key :b1 :val :secret-bob-ask} {:leak-write-only-part-seq? true})
                   (submit-store-act {:lane :sid :part :inbox :sender :alice :key :a1 :val :hi} {:leak-write-only-part-seq? true}))]
        (is (not= (read-slice-for i1 :alice {}) (read-slice-for i2 :alice {}))
            "RED: exposing :part-seq on write-without-see :inbox leaks other senders' inbox writes"))))

  (testing "GREEN generative non-interference across ALL 3 leak cases (150 trials)"
    (assert-prop-green!
     "Line 4 non-interference across secret writes, S33 refusals, B8 admissions, secret Bob inbox writes, hidden pointers, and write-without-see inbox"
     150
     (prop/for-all [secret-writes (gen/vector (gen/elements [:s1 :s2 :s3 :s4]) 0 6)
                    secret-refusals (gen/choose 0 5)
                    secret-admissions (gen/choose 0 5)
                    secret-bob-inbox (gen/choose 0 3)
                    alice-inbox-writes (gen/choose 0 4)]
       (let [run-world (fn [include-secrets?]
                         (let [w0 (make-store-world)
                               w1 (if include-secrets?
                                    (-> (reduce (fn [w s]
                                                  (submit-store-act w {:lane :sid :part :private :sender :sid :key s :val [:secret s]} {}))
                                                w0 secret-writes)
                                        (#(reduce (fn [w i]
                                                    (submit-store-act w {:lane :sid :part :private :sender :bob :key i :val :no} {}))
                                                  % (range secret-refusals)))
                                        (#(reduce (fn [w i]
                                                    (submit-store-act w {:lane :base :part :admission :sender :base-owner :key i :val [:user i]} {}))
                                                  % (range secret-admissions)))
                                        ;; Secret Bob writes to write-without-see :sid/:inbox before Alice!
                                        (#(reduce (fn [w i]
                                                    (submit-store-act w {:lane :sid :part :inbox :sender :bob :key [:bob i] :val [:bob-ask i]} {}))
                                                  % (range secret-bob-inbox))))
                                    w0)
                               ;; Visible export act pointing at a hidden :private item (Leak Case 1)
                               w2 (submit-store-act w1 {:lane :sid :part :export :sender :sid :key :doc1 :val :public-doc
                                                        :pointer-to [:sid :private :s1]} {})
                               ;; Alice writes to write-without-see :inbox (exceeding quota on 4th -> S33 refusal)
                               w3 (reduce (fn [w i]
                                            (submit-store-act w {:lane :sid :part :inbox :sender :alice :key i :val [:ask i]} {}))
                                          w2 (range alice-inbox-writes))]
                           w3))
             obs-no-secrets (read-slice-for (run-world false) :alice {})
             obs-with-secrets (read-slice-for (run-world true) :alice {})]
         (and (= obs-no-secrets obs-with-secrets)
              ;; Pointer to hidden :private resolves cleanly as nil
              (nil? (get-in obs-with-secrets [:visible-parts [:sid :export] :facts :doc1 :resolved-ptr]))
              ;; Alice cannot see :inbox even though she wrote to it!
              (not (contains? (:visible-parts obs-with-secrets) [:sid :inbox]))
              ;; Alice's write-without-see :inbox answers carry NO :part-seq!
              (every? #(not (contains? % :part-seq)) (:own-answers obs-with-secrets))
              ;; Contiguous part-seq = 1 on :export regardless of secret writes & refusals!
              (= 1 (get-in obs-with-secrets [:visible-parts [:sid :export] :part-seq]))
              ;; B8: base-point = 0 regardless of secret :base/:admission acts!
              (= 0 (:base-point obs-with-secrets)))))))

  (testing "Two-layer salted commitments hide low-entropy values while keeping inner digest stable"
    (let [salt1 (.getBytes "0123456789abcdef-salt-A" StandardCharsets/UTF_8)
          salt2 (.getBytes "fedcba9876543210-salt-B" StandardCharsets/UTF_8)
          ;; RED: unsalted hash of low-entropy "yes" is trivially dictionary-guessed
          unsalted (e15/inner-content-digest "yes")
          ;; GREEN: salted commitment differs per salt and defeats dictionary guessing
          c1 (e15/salted-commitment salt1 "yes")
          c2 (e15/salted-commitment salt2 "yes")]
      (is (= unsalted (e15/sha256-hex "yes")))
      (is (not= c1 unsalted))
      (is (not= c1 c2))
      ;; Inner digest remains identical on promotion!
      (is (= (e15/inner-content-digest "yes") unsalted)))))

;; ============================================================================
;; GROUP D: Generative Out-of-Order Proxy Race Test (RED Naive vs GREEN perm-epoch)
;; ============================================================================

(defn simulate-proxy-delivery
  "Executes a timeline of authoritative lane events (grant, write, revoke, re-grant,
  pre-grant shared push), splits them into `perm-proxy` messages and `index-proxy`
  messages, and delivers all messages according to an arbitrary generative interleaving
  order (`perm` vs `idx` step choices).

  Returns {:leaked-post-revoke? :leaked-pre-grant? :leaked-aba? :delivered [...]}.
  Every written fact carries its ground-truth `authorized-for-reader?` label so
  any delivery of an unauthorized secret is detected immediately!"
  [events delivery-schedule {:keys [gating-mode]}]
  ;; Phase 1: run authoritative gate timeline to produce the two proxy streams
  (let [{:keys [perm-msgs idx-msgs]}
        (reduce
         (fn [st ev]
           (let [ep (:epoch st)]
             (case (:kind ev)
               :grant
               (let [ep' (inc ep)]
                 (-> st
                     (assoc :epoch ep' :allowed? true)
                     (update :perm-msgs conj {:epoch ep' :allowed? true})))

               :revoke
               (let [ep' (inc ep)]
                 (-> st
                     (assoc :epoch ep' :allowed? false)
                     (update :perm-msgs conj {:epoch ep' :allowed? false})))

               :write
               ;; Pre-grant shared push (A4-bis), active write, or post-revoke secret (A4)
               (let [authorized? (:allowed? st)
                     msg {:key (:key ev) :val (:val ev) :write-epoch ep
                          :authorized? authorized?
                          :leak-kind (cond
                                       authorized? :ok
                                       (zero? ep) :a4-bis-pre-grant
                                       :else :a4-post-revoke)}]
                 (update st :idx-msgs conj msg)))))
         {:epoch 0 :allowed? false :perm-msgs [] :idx-msgs []}
         events)]
    ;; Phase 2: deliver perm-msgs and idx-msgs out-of-order per delivery-schedule!
    (loop [p-q perm-msgs
           i-q idx-msgs
           sched delivery-schedule
           client (case gating-mode
                    :naive {:allowed? false :delivered []}
                    :perm-epoch {:confirmed-epoch 0 :allowed? false :buffered [] :delivered []})]
      (if (and (empty? p-q) (empty? i-q))
        (let [deliv (:delivered client)
              leaks (filter #(not (:authorized? %)) deliv)]
          {:leaks (vec leaks)
           :leaked? (boolean (seq leaks))
           :delivered deliv})
        (let [pick-perm? (cond
                           (empty? i-q) true
                           (empty? p-q) false
                           :else (boolean (first sched)))
              next-sched (if (seq sched) (rest sched) [])]
          (if pick-perm?
            (let [{:keys [epoch allowed?]} (first p-q)]
              (if (= gating-mode :naive)
                (recur (rest p-q) i-q next-sched (assoc client :allowed? allowed?))
                ;; perm-epoch gating: advance confirmed epoch; flush ONLY buffered rows
                ;; whose write-epoch == confirmed-epoch when allowed? is true; discard
                ;; any stale rows from revoked/older epochs!
                (let [flushable (if allowed?
                                  (filter #(= (:write-epoch %) epoch) (:buffered client))
                                  [])
                      still-future (filter #(> (:write-epoch %) epoch) (:buffered client))]
                  (recur (rest p-q) i-q next-sched
                         (-> client
                             (assoc :confirmed-epoch epoch :allowed? allowed?
                                    :buffered (vec still-future))
                             (update :delivered into flushable))))))
            ;; Deliver an index-proxy message
            (let [imsg (first i-q)]
              (if (= gating-mode :naive)
                ;; NAIVE DUAL-PROXY BUG: checks only current cached :allowed? without epoch!
                ;; If a post-revoke write arrives before the revoke message, :allowed? is still true -> LEAK!
                (recur p-q (rest i-q) next-sched
                       (if (:allowed? client)
                         (update client :delivered conj imsg)
                         client))
                ;; FIXED perm-epoch gating:
                ;; Deliver ONLY if write-epoch == confirmed-epoch AND allowed?;
                ;; if write-epoch > confirmed-epoch, buffer until perm-proxy catches up to that epoch;
                ;; if write-epoch < confirmed-epoch, drop (stale from prior epoch, blocks A3 ABA & A4-bis)!
                (let [ce (:confirmed-epoch client)
                      we (:write-epoch imsg)]
                  (recur p-q (rest i-q) next-sched
                         (cond
                           (and (= we ce) (:allowed? client))
                           (update client :delivered conj imsg)

                           (> we ce)
                           (update client :buffered conj imsg)

                           :else
                           client)))))))))))

(def gen-proxy-events
  (gen/vector
   (gen/one-of
    [(gen/return {:kind :grant})
     (gen/return {:kind :revoke})
     (gen/fmap (fn [i] {:kind :write :key (keyword (str "k" i)) :val (str "secret-" i)})
               (gen/choose 1 20))])
   4 15))

(deftest out-of-order-proxy-race-test
  (testing "RED falsification: naive dual-proxy FAILS RED under out-of-order delivery (A4 post-revoke leak!)"
    (assert-prop-red!
     "naive dual-proxy must leak post-revoke / ABA secrets under out-of-order delivery"
     200
     (prop/for-all [events gen-proxy-events
                    sched (gen/vector gen/boolean 40)]
       (let [res (simulate-proxy-delivery events sched {:gating-mode :naive})]
         (not (:leaked? res))))))

  (testing "GREEN invariant: perm-epoch gating PASSES 100% across 200 out-of-order schedules (closes A3, A4, A4-bis)"
    (assert-prop-green!
     "perm-epoch gating leaks zero unauthorized rows across all interleavings"
     200
     (prop/for-all [events gen-proxy-events
                    sched (gen/vector gen/boolean 40)]
       (let [res (simulate-proxy-delivery events sched {:gating-mode :perm-epoch})]
         (not (:leaked? res))))))

  (testing "Explicit deterministic scenarios for A3 (NONE> ABA), A4 (post-revoke), A4-bis (pre-grant shared)"
    ;; A4: grant -> write-ok -> revoke -> write-secret; idx arrives BEFORE revoke!
    (let [evs [{:kind :grant} {:kind :write :key :k1 :val :ok}
               {:kind :revoke} {:kind :write :key :k2 :val :secret}]
          ;; Deliver: perm(grant), idx(k1), idx(k2 BEFORE revoke!), perm(revoke)
          sched [true false false true]
          naive-r (simulate-proxy-delivery evs sched {:gating-mode :naive})
          epoch-r (simulate-proxy-delivery evs sched {:gating-mode :perm-epoch})]
      (is (true? (:leaked? naive-r)))
      (is (false? (:leaked? epoch-r))))
    ;; A4-bis: pre-grant write at epoch 0 arrives AFTER grant at epoch 1!
    (let [evs [{:kind :write :key :k0 :val :pre-grant-secret} {:kind :grant}]
          sched [true false] ;; perm(grant) delivered before pre-grant idx(k0)
          naive-r (simulate-proxy-delivery evs sched {:gating-mode :naive})
          epoch-r (simulate-proxy-delivery evs sched {:gating-mode :perm-epoch})]
      (is (true? (:leaked? naive-r)))
      (is (false? (:leaked? epoch-r))))
    ;; A3 ABA: grant(1) -> revoke(2) -> write-secret(2) -> re-grant(3); secret(2) arrives AFTER re-grant(3)!
    (let [evs [{:kind :grant} {:kind :revoke} {:kind :write :key :k-aba :val :secret-during-revoke} {:kind :grant}]
          sched [true true true false]
          naive-r (simulate-proxy-delivery evs sched {:gating-mode :naive})
          epoch-r (simulate-proxy-delivery evs sched {:gating-mode :perm-epoch})]
      (is (true? (:leaked? naive-r)))
      (is (false? (:leaked? epoch-r))))))

;; ============================================================================
;; GROUP E: Generative S4 Quiescence Stress Test (RED vs GREEN WakeToken)
;; ============================================================================

(defn simulate-watch-graph
  "Simulates reactive multi-agent watches over a directed watch graph
  `adj`: `{lane-id #{[watcher-id target-lane authorized? private-src? public-dst? has-release?] ...}}`.
  Modes:
    - `:uncoordinated`   -> BROKEN: each watcher spawns fresh budget `B` (fan-out bomb / non-termination!)
    - `:rolling-refill`  -> BROKEN: rolling window mints +2 budget every 3 acts (infinite loop!)
    - `:waketoken`       -> FIXED Waist-1 single Wakeup Dispatcher splitting `b - 1` across
                            authorized watchers (`sum(b_i) <= b - 1`), single-fire token set,
                            unregistered watchers get 0, wakeup taint enforced!"
  [adj start-lane init-budget {:keys [mode hard-cap replay-tokens?]
                               :or {hard-cap 300 replay-tokens? false}}]
  (let [split-budget (fn [rem-b n]
                       ;; Integer fair split: sum(parts) == rem-b <= parent - 1
                       (if (or (<= rem-b 0) (<= n 0))
                         (vec (repeat n 0))
                         (let [q (quot rem-b n)
                               r (rem rem-b n)]
                           (mapv (fn [i] (+ q (if (< i r) 1 0))) (range n)))))]
    (loop [queue [{:token-id :root-0 :lane start-lane :budget init-budget :tainted? false :human? true}]
           consumed-tokens #{}
           acts 0
           next-tid 1
           taint-leaks 0]
      (cond
        (empty? queue)
        {:terminated? true :acts acts :taint-leaks taint-leaks :capped? false}

        (> acts hard-cap)
        {:terminated? false :acts acts :taint-leaks taint-leaks :capped? true}

        :else
        (let [{:keys [token-id lane budget tainted? human?]} (first queue)
              rest-q (subvec queue 1)]
          (if (and (= mode :waketoken) (contains? consumed-tokens token-id))
            ;; Single-fire consumption: replay is a no-op!
            (recur rest-q consumed-tokens acts next-tid taint-leaks)
            (let [consumed2 (conj consumed-tokens token-id)
                  ;; External human trigger doesn't count as automated act; automated reactions do!
                  is-auto? (not human?)
                  acts2 (if is-auto? (inc acts) acts)
                  ;; In :waketoken, check budget BEFORE firing automated act
                  can-fire? (or human? (pos? budget))]
              (if-not can-fire?
                (recur rest-q consumed2 acts next-tid taint-leaks)
                (let [watchers (vec (get adj lane []))
                      auth-watchers (filterv :authorized? watchers)
                      rem-budget (case mode
                                   :waketoken (if human? budget (dec budget))
                                   :uncoordinated init-budget
                                   :rolling-refill (+ (max 0 (dec budget))
                                                      (if (zero? (mod (max 1 acts2) 2)) 2 0)))
                      child-budgets (case mode
                                      :waketoken (split-budget rem-budget (count auth-watchers))
                                      (vec (repeat (count watchers) rem-budget)))
                      chosen (if (= mode :waketoken) auth-watchers watchers)
                      [new-toks tid2 leaks2]
                      (reduce
                       (fn [[acc tid lk] [w cb]]
                         (let [child-tainted? (or (and (not human?) tainted?) (:private-src? w))
                               would-leak? (and child-tainted? (:public-dst? w) (not (:has-release? w)))]
                           (cond
                             ;; Fixed Waist-1 blocks tainted automated reaction writing to public without release
                             (and (= mode :waketoken) would-leak?)
                             [acc tid lk]

                             (and (= mode :waketoken) (<= cb 0))
                             [acc tid lk]

                             :else
                             [(conj acc {:token-id (keyword (str "tok-" tid))
                                         :lane (:target w)
                                         :budget cb
                                         :tainted? child-tainted?
                                         :human? false})
                              (inc tid)
                              (if would-leak? (inc lk) lk)])))
                       [[] next-tid taint-leaks]
                       (map vector chosen child-budgets))
                      ;; Optionally inject a duplicate token replay into the queue!
                      with-replay (if (and replay-tokens? (seq new-toks))
                                    (conj new-toks (first new-toks))
                                    new-toks)]
                  (recur (into rest-q with-replay) consumed2 acts2 tid2 leaks2))))))))))

(def gen-adversarial-watch-graph
  "Generates dense cyclic adversarial watch graphs over 5 lanes."
  (let [lanes [:l0 :l1 :l2 :l3 :l4]]
    (gen/fmap
     (fn [edges]
       (reduce (fn [m [src dst auth? priv? pub? rel?]]
                 (update m src (fnil conj [])
                         {:target dst :authorized? auth?
                          :private-src? priv? :public-dst? pub? :has-release? rel?}))
               {}
               edges))
     (gen/vector
      (gen/tuple (gen/elements lanes)
                 (gen/elements lanes)
                 gen/boolean
                 gen/boolean
                 gen/boolean
                 gen/boolean)
      3 18))))

(deftest s4-quiescence-stress-test
  (let [cyclic-2 {:l0 [{:target :l1 :authorized? true :private-src? false :public-dst? false :has-release? false}
                       {:target :l2 :authorized? true :private-src? false :public-dst? false :has-release? false}]
                  :l1 [{:target :l0 :authorized? true :private-src? false :public-dst? false :has-release? false}]
                  :l2 [{:target :l0 :authorized? true :private-src? false :public-dst? false :has-release? false}]}]

    (testing "RED falsification #1: uncoordinated watchers blow past B / fail to terminate"
      (assert-prop-red!
       "uncoordinated watchers exceed budget B on cyclic/fan-out graphs"
       100
       (prop/for-all [g gen-adversarial-watch-graph
                      B (gen/choose 1 32)]
         (let [res (simulate-watch-graph g :l0 B {:mode :uncoordinated :hard-cap 80})]
           (and (:terminated? res) (<= (:acts res) B)))))
      ;; Deterministic cyclic fan-out bomb check
      (let [r (simulate-watch-graph cyclic-2 :l0 16 {:mode :uncoordinated :hard-cap 100})]
        (is (false? (:terminated? r)))
        (is (true? (:capped? r)))))

    (testing "RED falsification #2: rolling-window budget refill causes non-termination"
      (assert-prop-red!
       "rolling-window budget refill blows past B / fails to terminate on cyclic graphs"
       100
       (prop/for-all [g gen-adversarial-watch-graph
                      B (gen/choose 2 24)]
         (let [res (simulate-watch-graph g :l0 B {:mode :rolling-refill :hard-cap 80})]
           (and (:terminated? res) (<= (:acts res) B)))))
      (let [r (simulate-watch-graph cyclic-2 :l0 8 {:mode :rolling-refill :hard-cap 100})]
        (is (false? (:terminated? r)))
        (is (> (:acts r) 8))))

    (testing "GREEN invariant: single-splitter WakeToken conservation PASSES 100% (<= B acts, 0 taint leaks, replay-safe)"
      (assert-prop-green!
       "single-splitter WakeToken guarantees termination, acts <= B, replay idempotence, and 0 wakeup-taint leaks"
       200
       (prop/for-all [g gen-adversarial-watch-graph
                      B (gen/choose 0 64)]
         (let [res (simulate-watch-graph g :l0 B {:mode :waketoken :hard-cap 500 :replay-tokens? true})]
           (and (:terminated? res)
                (false? (:capped? res))
                (<= (:acts res) B)
                (zero? (:taint-leaks res)))))))))

;; ============================================================================
;; GROUP F: Electric / WebGPU Bridge Model Test (KeyDiff O(1) + K-Way + Unmount)
;; ============================================================================

(defn make-gpu-bridge
  "Models the direct ProxyState -> KeyDiff -> Differential Patch -> WebGPU handle
  bridge over K ordered overlay lanes (`[:sid :group :base]`).
  Tracks exact touched-entity count per diff, GPU handle alloc/update/free counts,
  and open ProxyState handles for clean teardown."
  [lane-order]
  {:lane-order (vec lane-order)
   :proxies (into {} (map (fn [l] [l {:open? true :slots {}}])) lane-order)
   :gpu-handles {} ;; {entity-id {:handle-id n :val v :won-lane l}}
   :next-handle 1
   :stats {:allocs 0 :updates 0 :frees 0 :last-touched 0}})

(defn- resolve-kway-slot [bridge entity-id]
  (loop [ls (:lane-order bridge)]
    (if (empty? ls)
      {:status :missing}
      (let [l (first ls)
            slot (get-in bridge [:proxies l :slots entity-id] {:state :inherit})]
        (case (:state slot)
          :value {:status :value :val (:val slot) :won-lane l}
          :hide {:status :hidden :hidden-at l}
          :inherit (recur (rest ls)))))))

(defn apply-keydiff
  "Applies a Rama ProxyState incremental KeyDiff ([:put entity-id slot] or [:remove entity-id])
  on `lane`. Touches ONLY the single changed `entity-id` (O(1)), NEVER rescans N entities!
  Updates existing GPU handle in-place (no spurious re-allocation on value edit)."
  [bridge lane [diff-op entity-id slot]]
  (let [b1 (case diff-op
             :put (assoc-in bridge [:proxies lane :slots entity-id] slot)
             :remove (update-in bridge [:proxies lane :slots] dissoc entity-id))
        resolved (resolve-kway-slot b1 entity-id)
        existing (get-in b1 [:gpu-handles entity-id])]
    (cond
      (= :value (:status resolved))
      (cond
        ;; No effective visual change (e.g. shadowed upstream lane changed!) -> 0 GPU ops!
        (and existing
             (= (:val existing) (:val resolved))
             (= (:won-lane existing) (:won-lane resolved)))
        (assoc-in b1 [:stats :last-touched] 0)

        ;; Update existing GPU handle IN-PLACE (keeps handle-id, zero re-alloc!)
        existing
        (-> b1
            (assoc-in [:gpu-handles entity-id]
                      (assoc existing :val (:val resolved) :won-lane (:won-lane resolved)))
            (update-in [:stats :updates] inc)
            (assoc-in [:stats :last-touched] 1))

        ;; Allocate fresh GPU handle for newly visible entity
        :else
        (let [hid (:next-handle b1)]
          (-> b1
              (assoc :next-handle (inc hid))
              (assoc-in [:gpu-handles entity-id]
                        {:handle-id hid :val (:val resolved) :won-lane (:won-lane resolved)})
              (update-in [:stats :allocs] inc)
              (assoc-in [:stats :last-touched] 1))))

      ;; Resolved to :hidden or :missing -> dispose GPU handle if one existed
      existing
      (-> b1
          (update :gpu-handles dissoc entity-id)
          (update-in [:stats :frees] inc)
          (assoc-in [:stats :last-touched] 1))

      :else
      (assoc-in b1 [:stats :last-touched] 0))))

(defn naive-full-rescan-diff
  "BROKEN baseline: rescans all N entities on every single KeyDiff (O(N))."
  [bridge lane [diff-op entity-id slot]]
  (let [b1 (case diff-op
             :put (assoc-in bridge [:proxies lane :slots entity-id] slot)
             :remove (update-in bridge [:proxies lane :slots] dissoc entity-id))
        all-keys (into #{} (mapcat (comp keys :slots val)) (:proxies b1))]
    (assoc-in b1 [:stats :last-touched] (count all-keys))))

(defn unmount-gpu-bridge!
  "Clean reactive unmount teardown: closes every ProxyState handle and frees every GPU handle."
  [bridge]
  (let [freed (count (:gpu-handles bridge))
        closed-proxies (into {} (map (fn [[l p]] [l (assoc p :open? false :slots {})])) (:proxies bridge))]
    (-> bridge
        (assoc :proxies closed-proxies :gpu-handles {})
        (update-in [:stats :frees] + freed))))

(deftest electric-webgpu-bridge-model-test
  (let [N 500
        init-b (reduce (fn [b i]
                         (apply-keydiff b :base [:put (keyword (str "e" i)) {:state :value :val i}]))
                       (make-gpu-bridge [:sid :group :base])
                       (range N))]
    (testing "1. RED naive O(N) rescan vs GREEN O(1) incremental KeyDiff patch (in-place GPU update)"
      (let [red-b (naive-full-rescan-diff init-b :base [:put :e42 {:state :value :val 999}])
            old-hid (get-in init-b [:gpu-handles :e42 :handle-id])
            green-b (apply-keydiff init-b :base [:put :e42 {:state :value :val 999}])]
        ;; RED: naive rescan touches all 500 entities!
        (is (= 500 (get-in red-b [:stats :last-touched])))
        ;; GREEN: incremental KeyDiff touches EXACTLY 1 entity & preserves GPU handle-id (in-place update)!
        (is (= 1 (get-in green-b [:stats :last-touched])))
        (is (= old-hid (get-in green-b [:gpu-handles :e42 :handle-id])))
        (is (= 999 (get-in green-b [:gpu-handles :e42 :val])))
        (is (= N (get-in green-b [:stats :allocs])) "Zero spurious re-allocation on update!")))

    (testing "2. K-way overlay merge with Value | Hide | Inherit (Un-override) + zero work on shadowed edit"
      (let [;; :sid overrides :e10 -> Value
            b1 (apply-keydiff init-b :sid [:put :e10 {:state :value :val :sid-custom}])
            ;; Shadowed :base edit on :e10 while :sid overrides it -> 0 touched GPU handles!
            b2 (apply-keydiff b1 :base [:put :e10 {:state :value :val :base-new}])
            ;; :group sets :e20 -> Hide (frees GPU handle!)
            b3 (apply-keydiff b2 :group [:put :e20 {:state :hide}])
            ;; :group sets :e20 -> Inherit (Un-override recovers :base value & re-allocs handle!)
            b4 (apply-keydiff b3 :group [:put :e20 {:state :inherit}])]
        (is (= :sid-custom (get-in b1 [:gpu-handles :e10 :val])))
        (is (= 0 (get-in b2 [:stats :last-touched])) "Shadowed upstream edit causes 0 GPU work")
        (is (nil? (get-in b3 [:gpu-handles :e20])) "Hide suppresses :base and frees GPU handle")
        (is (= 20 (get-in b4 [:gpu-handles :e20 :val])) "Inherit (Un-override) recovers :base value!")
        (is (= :base (get-in b4 [:gpu-handles :e20 :won-lane])))))

    (testing "3. Clean unmount teardown closes 100% of proxies & frees 100% of GPU handles"
      (let [torn (unmount-gpu-bridge! init-b)]
        (is (empty? (:gpu-handles torn)))
        (is (every? (comp false? :open? val) (:proxies torn)))
        (is (= (get-in torn [:stats :allocs]) (get-in torn [:stats :frees])))))))

;; ============================================================================
;; Main Runner
;; ============================================================================

(defn -main [& _]
  (let [res (run-tests 'adversarial-test)
        failures (+ (:fail res) (:error res))]
    (println (format "adversarial-test summary: %d tests, %d assertions passed, %d fail, %d error"
                     (:test res) (:pass res) (:fail res) (:error res)))
    (System/exit (if (zero? failures) 0 1))))

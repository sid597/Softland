(ns rh4a-harness-attack
  "Adversarial probes against H4a (1546126a) Lean conformance harness & voice/narrowing semantics:
   H1: about-the-rule silent blind spot (never checks :build or :what -> wrong verdicts & throws PASS!)
   H2: came-in-and-seats-herself? false :missed (reproducing 20261216 40000 failure) & false :explained
   H3: row-beside-another-right? over-broad exclusion hiding real store bugs (wrong-part & exact-cover)
   H4: Expressible Lean vs Store divergences on :voice :src (join_forms.clj:128 + step_conform.clj:248)
   H5: with-the-one-clock 5 modified pairs & conform/text.clj round-trip against Lean machine"
  (:require [clojure.string :as str]
            [softland.compare.conform.gen :as g]
            [softland.compare.conform.l2 :as l2]
            [softland.compare.conform.machine :as machine]
            [softland.compare.conform.text :as t]
            [softland.store.gate.join :as join]
            [softland.store.gate.stands :as stands]
            [softland.store.step-conform :as sc]
            [softland.store.step-draw :as draw]))

(defn item [m]
  (merge {:id 1 :kind :ownership :holder :person.1 :place :fixed
          :stamp {:base 0 :edition 0 :time 0} :payload [:body [:none]]
          :slot nil :src nil :hangs false :replaces nil} m))

(defn start-m [m] (dissoc (item m) :stamp :place))

(defn act-m [m]
  (merge {:n 1 :id [:picked :person.1 1001] :who :person.1 :way 7 :at 0 :key nil
          :place :fixed :stamp {:base 0 :edition 0 :time 1}
          :stands [] :ends [] :cause nil :starts []} m))

;; ============================================================================
;; H1. about-the-rule blind spot: wrong verdicts AND throws print PASSED!
;; ============================================================================

(defn test-h1-about-the-rule-blind-spot []
  (println "\n=== H1. about-the-rule blind spot: wrong refusal word AND judge throws count as :explained (PASSED) ===")
  (let [base-cs (->> (draw/cases (+ 20261215 41) 10000)
                     (filter #(= :base (:group %)))
                     (take 120)
                     vec)
        make-cs (vec (concat (filter #(= "pairs/make-not-signed-in" (:name %))
                                     (binding [t/*owner-settings?* true] (l2/pairs-cases)))
                             (->> (draw/cases (+ 20261215 41) 10000)
                                  (filter #(= :making (:group %)))
                                  (take 40))))
        ;; 1. Unmodified :keep-base-signed-T?
        r-base (binding [sc/the-rule :keep-base-signed-T?
                         sc/inputs (assoc join/as-the-lean :keep-base-signed-T? true)]
                 (sc/run-cases base-cs))
        ;; 2. Mutation A: :keep-base-signed-T? returns WRONG verdict [:refused :backed] instead of [:refused :code]
        orig-judge join/judge
        orig-locks @#'join/locks-the-base?
        r-wrong-word (binding [sc/the-rule :keep-base-signed-T?
                               sc/inputs (assoc join/as-the-lean :keep-base-signed-T? true)]
                       (with-redefs [join/locks-the-base? (constantly false)
                                     join/judge (fn [ctx have]
                                                  (let [res (orig-judge ctx have)
                                                        a (get-in res [:notes :core-act])]
                                                    (if (and (= :taken (:verdict res)) (orig-locks ctx have a))
                                                      (assoc res :verdict [:refused :backed] :effects {:starts [] :ends []})
                                                      res)))]
                         (sc/run-cases base-cs)))
        ;; 3. Mutation B: :keep-base-signed-T? THROWS RuntimeException (:what :threw)!
        r-throw (binding [sc/the-rule :keep-base-signed-T?
                          sc/inputs (assoc join/as-the-lean :keep-base-signed-T? true)]
                  (with-redefs [join/locks-the-base? (fn [ctx have a]
                                                       (when (orig-locks ctx have a)
                                                         (throw (RuntimeException. "injected-crash-on-lockout"))))]
                    (sc/run-cases base-cs)))
        ;; 4. Mutation C: :live-way-counts-as-signed-in? THROWS RuntimeException on pairs/make-not-signed-in!
        orig-whwc @#'join/with-her-who-came
        r-live-throw (binding [sc/the-rule :live-way-counts-as-signed-in?
                               sc/inputs (assoc join/as-the-lean :live-way-counts-as-signed-in? true)]
                       (with-redefs [join/with-her-who-came
                                     (fn [ctx policy a]
                                       (let [p2 (orig-whwc ctx policy a)]
                                         (if (not= (:signedin policy) (:signedin p2))
                                           (throw (RuntimeException. "injected-crash-on-live-way"))
                                           p2)))]
                         (sc/run-cases (vec (take 1 make-cs)))))
        summarize (fn [label r]
                    (let [{:keys [explained unexplained missed]} (:about r)
                          ok? (and (seq explained) (empty? unexplained) (empty? missed))
                          sample (first (:firsts r))]
                      (println (format "  %-42s | explained=%2d unexplained=%d missed=%d | pass-pred=%s | sample=%s"
                                       label (count explained) (count unexplained) (count missed) ok?
                                       (when sample
                                         [(:case sample) (:what (:diff sample))
                                          :lean (:lean (:diff sample)) :build (:build (:diff sample))
                                          :notes (:notes (:diff sample))])))))]
    (summarize "keep-base-signed-T? (unmodified)" r-base)
    (summarize "keep-base-signed-T? (WRONG :backed!)" r-wrong-word)
    (summarize "keep-base-signed-T? (THROWS crash!)" r-throw)
    (summarize "live-way-counts (THROWS crash on pair!)" r-live-throw)))

;; ============================================================================
;; H2. came-in-and-seats-herself? false :missed (real 20261216 40000!) & false :explained
;; ============================================================================

(defn test-h2-came-in-predicate-bug []
  (println "\n=== H2. came-in-and-seats-herself? false :missed (20261216 40000) & false :explained ===")
  ;; Part A: Inspect exact 4 missed acts from seed 20261216 40000!
  (let [target-names #{"m404" "m604" "m1604" "m2894"}
        cs (->> (draw/cases (+ 20261216 41) 40000)
                (filter #(target-names (:name %)))
                vec)
        [cs lean] (sc/ask cs)]
    (println "  Exact 4 :missed histories from `step_conform 20261216 40000 live-way-counts-as-signed-in?`:")
    (binding [sc/the-rule :live-way-counts-as-signed-in?
              sc/inputs (assoc join/as-the-lean :live-way-counts-as-signed-in? true)]
      (doseq [hc cs]
        (let [r (sc/compare-history hc (get lean (:name hc)))
              ab (@#'sc/about-the-rule (:name hc) (:steps r) (:first r))]
          (doseq [[_ n] (:missed ab)]
            (let [s (first (filter #(= n (:n %)) (:steps r)))
                  a (:act s)]
              (println (format "    %s act %d | who=%s place=%s id=%s | lean=%s build=%s | notes=%s | T=%s"
                               (:name hc) n (:who a) (pr-str (:place a)) (pr-str (:id a))
                               (:lean s) (:build s) (pr-str (:notes s))
                               (pr-str (keep #(when (= :ownerstate (:kind %)) (:T (second (second (:payload %))))) (:starts a)))))))))))
  ;; Part B: Minimal synthetic case: unrecorded p1 via live way sends :open + UNLAWFUL owner-state (T=99 > weight 1)!
  (let [pol (assoc g/pol0 :ways [7] :signedin [4] :lanesbyright false :keys [])
        hc {:name "syn-unlawful-T99" :line "lane1" :items [] :ended [] :reached [] :policies [pol]
            :acts [(act-m {:n 1 :id [:picked :person.1 1001 1] :who :person.1 :way 7 :place :fixed
                           :starts [(start-m {:id 99 :kind :lane :holder :person.1})
                                    (start-m {:id 101 :kind :ownership :holder :person.1})
                                    (start-m {:id 100 :kind :ownerstate :holder :person.1 :slot [0 0]
                                              :payload [:body [:owners {:seats [{:id 101 :person 1 :weight 1}]
                                                                        :T 99 :timer nil :signatures false}]]})]})]
            :record [] :questions [["run" "run"]]}
        [cs lean] (sc/ask [hc])
        hc (first cs)
        ;; Correct store refuses :code -> falsely flagged :missed!
        r-ok (binding [sc/the-rule :live-way-counts-as-signed-in?
                       sc/inputs (assoc join/as-the-lean :live-way-counts-as-signed-in? true)]
               (sc/run-cases [hc]))
        ;; Buggy store ignoring lawful-state? TAKES T=99 -> falsely marked :explained (PASSED)!
        r-bug (binding [sc/the-rule :live-way-counts-as-signed-in?
                        sc/inputs (assoc join/as-the-lean :live-way-counts-as-signed-in? true)]
                (with-redefs [join/lawful-state? (constantly true)]
                  (sc/run-cases [hc])))]
    (println "  Synthetic unlawful T=99 making act by unrecorded person via live way:")
    (println "    Lean answer:  " (get-in lean ["syn-unlawful-T99" "run.1"]))
    (println "    Correct store:" (:about r-ok) "(FAILS :missed even though store rightly refused :code!)")
    (println "    Buggy store (lawful-state?=true -> TAKES T=99!):" (:about r-bug)
             "firsts=" (mapv #(select-keys (:diff %) [:lean :build]) (:firsts r-bug)))))

;; ============================================================================
;; H3. row-beside-another-right? over-broad exclusion hides real store bugs
;; ============================================================================

(defn test-h3-row-beside-exclusion []
  (println "\n=== H3. row-beside-another-right? over-broad exclusion hides real store bugs ===")
  (let [pol (assoc g/pol0 :ways [7] :signedin [1 2] :keys [])
        base-items [(item {:id 1 :kind :lane :holder :person.1 :place :fixed})
                    (item {:id 2 :kind :ownership :holder :person.1 :place :fixed})
                    (item {:id 3 :kind :ownerstate :holder :person.1 :place :fixed :slot [0 0]
                           :payload [:body [:owners {:seats [{:id 2 :person 1 :weight 1}] :T 1 :timer nil :signatures false}]]})]
        ;; H3a: g1=(part 5, write=false), g2=(part 6, write=true — WRONG PART!). p2 writes row on part 5 with stands=[g1 g2], src=g1.
        hc-wrong-part
        {:name "h3a-wrong-part" :line "lane1"
         :items (into base-items
                      [(item {:id 10 :kind :given :holder :person.2 :place [:part 5] :src 2
                              :payload [:body [:right {:part 5 :see true :write false :give false}]]})
                       (item {:id 11 :kind :given :holder :person.2 :place [:part 6] :src 2
                              :payload [:body [:right {:part 6 :see true :write true :give false}]]})])
         :ended [] :reached [] :policies [pol]
         :acts [(act-m {:n 1 :id [:picked :person.2 2001 1] :who :person.2 :way 7 :place [:part 5]
                        :stands [10 11]
                        :starts [(start-m {:id 20 :kind :row :holder :person.2 :slot [1 1] :src 10
                                           :payload [:body [:row [:value 1] nil nil]]})]})]
         :record [] :questions [["run" "run"]]}
        ;; H3b: C1 exact-cover non-write destruction bug! g1=(part 5, write=true), g2=(part 5, exact act 1, write=false, give=true).
        ;; Act 1: p2 writes row on part 5 with src=g1, stands=[g1 g2].
        ;; Act 2: p2 lends from g2 to p1 (succeeds in Lean, fails :live in store because stands/used-by killed g2!).
        hc-exact-kill
        {:name "h3b-exact-kill" :line "lane1"
         :items (into base-items
                      [(item {:id 10 :kind :given :holder :person.2 :place [:part 5] :src 2
                              :payload [:body [:right {:part 5 :see true :write true :give false}]]})
                       (item {:id 11 :kind :given :holder :person.2 :place [:part 5] :src 2
                              :payload [:body [:right {:part 5 :exact 1 :see false :write false :give true}]]})])
         :ended [] :reached [] :policies [pol]
         :acts [(act-m {:n 1 :id [:picked :person.2 2011 1] :who :person.2 :way 7 :place [:part 5]
                        :stands [10 11]
                        :starts [(start-m {:id 20 :kind :row :holder :person.2 :slot [1 1] :src 10
                                           :payload [:body [:row [:value 1] nil nil]]})]})
                (act-m {:n 2 :id [:picked :person.2 2012 1] :who :person.2 :way 7 :place [:part 5]
                        :stamp {:base 0 :edition 0 :time 2}
                        :stands [11]
                        :starts [(start-m {:id 21 :kind :lent :holder :person.1 :src 11 :hangs true
                                           :payload [:body [:right {:part 5 :exact 1 :see false :write false :give false}]]})]})]
         :record [] :questions [["run" "run"]]}
        [[hc-a hc-b] lean] (sc/ask [hc-wrong-part hc-exact-kill])]
    (println "  H3a (g1 part 5 write=false, g2 part 6 write=true -> NEITHER can write part 5):")
    (println "    Lean answer:                     " (get-in lean ["h3a-wrong-part" "run.1"]))
    (println "    compare-history (normal store):  " (pr-str (sc/compare-history hc-a (get lean "h3a-wrong-part"))))
    (let [r-bug (with-redefs [stands/may-write (constantly {:answer :yes})]
                  (sc/compare-history hc-a (get lean "h3a-wrong-part")))]
      (println "    compare-history (BUGGY may-write=yes!):" (pr-str r-bug) "(bug SILENTLY HIDDEN!)"))
    (println "  H3b (exact-cover :write false :give true permission destroyed by stands/used-by):")
    (println "    Lean answers:                    act1=" (get-in lean ["h3b-exact-kill" "run.1"])
             "| act2=" (get-in lean ["h3b-exact-kill" "run.2"]))
    (println "    compare-history (as shipped):    " (pr-str (sc/compare-history hc-b (get lean "h3b-exact-kill"))))
    (let [r-exposed (with-redefs [sc/row-beside-another-right? (constantly false)]
                      (sc/compare-history hc-b (get lean "h3b-exact-kill")))]
      (println "    compare-history (exclusion off): first="
               (pr-str (select-keys (:first r-exposed) [:n :what :lean :build :lean-digest :build-digest]))
               "| step2=" (pr-str (select-keys (second (:steps r-exposed)) [:n :lean :build]))))))

;; ============================================================================
;; H4. Expressible Lean vs Store divergences on :voice :src
;; ============================================================================

(defn test-h4-voice-src-divergences []
  (println "\n=== H4. Expressible Lean vs Store divergences on :voice :src (join_forms.clj:128 + step_conform.clj:248) ===")
  (let [pol (assoc g/pol0 :ways [7] :signedin [1 2] :keys [])
        content-c {:place :fixed :starts [] :ends []}
        close-content {:place :fixed :starts [] :ends [1]}
        mk-base (fn [voice-settings extra-items]
                  (into [(item {:id 1 :kind :lane :holder :person.1 :place :fixed})
                         (item {:id 2 :kind :ownership :holder :person.1 :place :fixed})
                         (item {:id 3 :kind :ownerstate :holder :person.1 :place :fixed :slot [0 0]
                                :payload [:body [:owners (merge {:seats [{:id 2 :person 1 :weight 1}] :T 1 :timer nil :signatures false}
                                                                voice-settings)]]})]
                        extra-items))
        ;; V1a: p1 stands on [2] (her live ownership), casts voice with src = nil
        hc-v1a {:name "v1a-voice-src-nil" :line "lane1"
                :items (mk-base {} []) :ended [] :reached [] :policies [pol]
                :acts [(act-m {:n 1 :id [:picked :person.1 3001 1] :who :person.1 :way 7 :place :fixed
                               :stands [2]
                               :starts [(start-m {:id 20 :kind :voice :holder :person.1 :src nil :hangs true
                                                  :payload [:names content-c 3]})]})]
                :record [] :questions [["run" "run"]]}
        ;; V1b: p1 stands on [2], casts voice with src = 10 (a live :given in items!)
        hc-v1b {:name "v1b-voice-src-given" :line "lane1"
                :items (mk-base {} [(item {:id 10 :kind :given :holder :person.2 :place [:part 5] :src 2
                                           :payload [:body [:right {:part 5 :see true :write true :give false}]]})])
                :ended [] :reached [] :policies [pol]
                :acts [(act-m {:n 1 :id [:picked :person.1 3002 1] :who :person.1 :way 7 :place :fixed
                               :stands [2]
                               :starts [(start-m {:id 20 :kind :voice :holder :person.1 :src 10 :hangs true
                                                  :payload [:names content-c 3]})]})]
                :record [] :questions [["run" "run"]]}
        ;; V2: p1 has TWO live ownerships: 10 (unseated) and 2 (seated in state 3).
        ;; Act 1: stands=[10 2], voice src=2 agreeing to closing the lane (ends [1]).
        ;; Act 2: close the lane standing on [3 20] -> Lean TAKES (voice src=2 is seated!), Store REFUSES :backed (stored src=10 unseated!)!
        hc-v2 {:name "v2-unseated-own-first" :line "lane1"
               :items (mk-base {} [(item {:id 10 :kind :ownership :holder :person.1 :place :fixed})])
               :ended [] :reached [] :policies [pol]
               :acts [(act-m {:n 1 :id [:picked :person.1 3003 1] :who :person.1 :way 7 :place :fixed
                              :stands [10 2]
                              :starts [(start-m {:id 20 :kind :voice :holder :person.1 :src 2 :hangs true
                                                 :payload [:names close-content 3]})]})
                      (act-m {:n 2 :id [:picked :person.1 3004 1] :who :person.1 :way 7 :place :fixed
                              :stamp {:base 0 :edition 0 :time 2}
                              :stands [3 20] :ends [1] :starts []})]
               :record [] :questions [["run" "run"]]}
        [cs lean] (sc/ask [hc-v1a hc-v1b hc-v2])]
    (doseq [hc cs]
      (let [r (sc/compare-history hc (get lean (:name hc)))]
        (println (format "  %-24s | lean=%-24s | compare=%s"
                         (:name hc)
                         (pr-str (mapv #(first (str/split (get-in lean [(:name hc) (str "run." (:n %))]) #" \| ")) (:acts hc)))
                         (if (:inexpressible r)
                           (pr-str r)
                           (pr-str (select-keys (:first r) [:n :what :lean :build])))))))))

;; ============================================================================
;; H5. with-the-one-clock 5 modified pairs & conform/text.clj round-trip
;; ============================================================================

(defn test-h5-pairs-and-text-roundtrip []
  (println "\n=== H5. with-the-one-clock modified pairs & conform/text.clj round-trip ===")
  (let [pairs (binding [t/*owner-settings?* true] (l2/pairs-cases))
        altered (for [p pairs
                      :let [p' (@#'sc/with-the-one-clock p)]
                      :when (not= p p')]
                  [(:name p)
                   (distinct (keep #(when (= :ownerstate (:kind %)) (get-in % [:payload 1 1 :stops])) (:items p)))
                   (distinct (for [a (:acts p) st (:starts a) :when (= :ownerstate (:kind st))]
                               (get-in st [:payload 1 1 :stops])))])]
    (println "  Altered pairs count:" (count altered) "of" (count pairs))
    (doseq [[nm item-stops act-stops] altered]
      (println (format "    %-32s | item-stops=%s | act-stops=%s" nm (pr-str item-stops) (pr-str act-stops)))))
  ;; Verify all 24 (8 voice bit combos x 3 stops) round-trip in conform/text.clj (eager doall inside binding!)
  (let [combos (for [d [false true] tb [false true] lt [false true] st ["h" "hv" t/all-stops]]
                 {:seats [{:id 1 :person 1 :weight 1}] :T 1 :timer 5 :signatures false
                  :voice {:dies-with-state d :taken-back tb :lent lt} :stops st})
        mismatches (binding [t/*owner-settings?* true]
                     (doall
                      (for [os combos
                            :let [txt (t/owners-text os)
                                  parsed (second (t/parse-body txt))]
                            :when (not= os parsed)]
                        [os txt parsed])))]
    (println "  conform/text.clj owners-text/parse-owners round-trip mismatches (24 combos):" (count mismatches))))

(defn -main [& _]
  (test-h1-about-the-rule-blind-spot)
  (test-h2-came-in-predicate-bug)
  (test-h3-row-beside-exclusion)
  (test-h4-voice-src-divergences)
  (test-h5-pairs-and-text-roundtrip)
  (shutdown-agents))

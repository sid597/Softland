(ns break-runtime-sends
  (:require [com.rpl.rama :as rama]
            [softland.runtime.seam :as seam]
            [softland.runtime.sign-in :as sign-in]
            [softland.store.act :as act]
            [softland.store.door :as door]
            [softland.store.door.additions :as additions]
            [softland.store.door.declaration :as declaration]
            [softland.store.door.digest :as digest]
            [softland.store.door.ids :as ids]
            [softland.wire.acts :as acts]
            [softland.wire.words :as words])
  (:import [java.util HashMap UUID]))

(def asha-uuid (UUID/fromString "00000000-0000-4000-8000-0000000000a1"))
(def asha      :person.00000000-0000-4000-8000-0000000000a1)
(def ben       :person.00000000-0000-4000-8000-0000000000b2)
(def sitting   (UUID/fromString "00000000-0000-4000-8000-000000000051"))
(def lane-1    (UUID/fromString "00000000-0000-4000-8000-000000000011"))
(def a-perm    (UUID/fromString "00000000-0000-4000-8000-000000000099"))

(defn run-on-seam [f]
  (let [calls (atom [])
        asked (atom [])
        appended (atom [])
        answers (atom {})
        query (fn [_q & args]
                (if (= 1 (count args))
                  (do (swap! calls conj [:depot-read (first args)]) nil)
                  (do (swap! calls conj [:answer-read (second args)])
                      (get @answers (second args)))))
        append (fn [_depot thing _ack]
                 (swap! calls conj [:append (:lane thing) (:act-id thing)])
                 (swap! appended conj thing)
                 (let [act-id (:act-id thing)
                       hex (digest/readable-hex-of thing)
                       parsed (act/parse (apply dissoc thing declaration/stamp-parts))]
                   ;; First act under act-id wins (Law 54)!
                   (swap! answers (fn [m]
                                    (if (contains? m act-id)
                                      m
                                      (assoc m act-id {:verdict (if (:ok parsed) :accepted :refused)
                                                       :reason (:refuse parsed)
                                                       :stamp 0 :time 1 :digest hex})))))
                 nil)
        a-door (#'door/->Door "test" :streaming :microbatch :answer-q :depot-q {:read-every-ms 1} (fn [_] 0))
        a-seam (#'seam/->Seam a-door nil nil nil nil {} nil nil nil
                              (fn [who] (swap! asked conj who) {:who who :verifier :deploy :at 0}))
        caller (#'seam/->Caller asha asha-uuid asha-uuid (UUID/randomUUID) sitting :browser (atom "h") 999999999999 nil nil nil)]
    (with-redefs [rama/foreign-invoke-query query
                  rama/foreign-append! append]
      (let [res (f a-seam caller)]
        {:res res :calls @calls :asked @asked :appended @appended}))))

(defn -main []
  (println "=== 1. BREAKING seam/send-her-making VIA CLOJURE = EQUALITY ===")
  (let [pick (UUID/randomUUID)
        canon (acts/making {:maker asha :person asha :pick pick :stands-on []})
        canon-digest (digest/readable-hex-of canon)
        variants
        [["canonical" canon]
         [":version 1N (BigInt)" (assoc canon :version 1N)]
         [":T 1N (BigInt)" (assoc-in canon [:facts 2 :softland.store/owner-state :T] 1N)]
         [":weight 1N (BigInt)" (assoc-in canon [:facts 2 :softland.store/owner-state :seats 0 :weight] 1N)]
         [":version (int 1)" (assoc canon :version (int 1))]
         [":place list '(:fixed-path)" (assoc canon :place '(:fixed-path))]
         [":stands-on list '()" (assoc canon :stands-on '())]
         [":facts list" (update canon :facts sequence)]
         [":seats list" (update-in canon [:facts 2 :softland.store/owner-state :seats] sequence)]
         ["java.util.HashMap" (HashMap. canon)]
         ["sorted-map" (into (sorted-map) canon)]
         ["metadata {:evil true}" (with-meta canon {:evil true})]
         ["subvec :facts" (assoc canon :facts (subvec (conj (:facts canon) :extra) 0 3))]]]
    (doseq [[label v] variants]
      (let [eq? (= v canon)
            parsed (act/parse v)
            dig (digest/readable-hex-of v)
            run (run-on-seam (fn [s _] (seam/send-her-making s v 0)))]
        (printf "  %-28s eq=%-5s parse=%-14s same-dig=%-5s appended=%d asked=%s res=%s\n"
                label eq? (or (:refuse parsed) :ok) (= dig canon-digest)
                (count (:appended run)) (:asked run)
                (or (:could-not (:res run)) (get-in (:res run) [:answer :answer]))))))

  ;; Show concrete bricking attack: send :place '(:fixed-path) first, then send real canonical act!
  (println "\n  --- Concrete bricking sequence through send-her-making ---")
  (let [pick (UUID/randomUUID)
        canon (acts/making {:maker asha :person asha :pick pick :stands-on []})
        bad (assoc canon :place '(:fixed-path))
        run (run-on-seam (fn [s _]
                           [(seam/send-her-making s bad 0)
                            (seam/send-her-making s canon 0)]))]
    (println "  1st call (bad :place list):" (select-keys (first (:res run)) [:act-id :digest :answer :could-not]))
    (println "  2nd call (real canonical): " (select-keys (second (:res run)) [:act-id :digest :answer :could-not])))

  (println "\n=== 2. seam/send-all-now EDGE CASES ===")
  (let [mk (fn [& {:as m}]
             (merge (acts/rows {:who asha :lane lane-1 :pick (UUID/randomUUID) :stands-on [a-perm]
                                :facts [{:e :n :k :v :v 1}]})
                    m))
        a1 (mk)
        a2 (mk)
        a1-same-pick-diff-val (assoc a1 :facts [{:e :n :k :v :v 2}])
        over-ceiling (mk :facts (vec (repeat 1025 {:e :n :k :v :v 1})))
        bad-based-on (mk :based-on {:not-a-uuid "bad"})
        has-act-id (assoc (mk) :act-id (UUID/randomUUID))
        cases
        [["empty []" []]
         ["nil" nil]
         ["non-map alone [7]" [7]]
         ["valid then non-map [a1 7]" [a1 7]]
         ["same act repeated [a1 a1]" [a1 a1]]
         ["same pick, diff body [a1 a1']" [a1 a1-same-pick-diff-val]]
         ["door refuses middle: over-ceiling [a1 over a2]" [a1 over-ceiling a2]]
         ["door refuses middle: bad based-on [a1 bad-bo a2]" [a1 bad-based-on a2]]
         ["door refuses middle: :act-id [a1 has-act-id a2]" [a1 has-act-id a2]]
         ["door refuses first: over-ceiling [over a2]" [over-ceiling a2]]
         ["gate refuses middle (bad form): [a1 {:who asha :lane lane-1 :pick uuid} a2]"
          [a1 {:who asha :lane lane-1 :pick (UUID/randomUUID)} a2]]
         ["missing :who [{:lane lane-1 :pick uuid}]" [{:lane lane-1 :pick (UUID/randomUUID)}]]]]
    (doseq [[label acts-vec] cases]
      (let [run (run-on-seam (fn [s c] (#'seam/send-all-now s c {:acts acts-vec :wait-ms 0})))]
        (printf "  %-60s\n    appended=%d asked=%s results=%s\n"
                label (count (:appended run)) (:asked run)
                (mapv (fn [r] (if (:could-not r)
                                (select-keys r [:could-not :why :at :ceiling])
                                [:receipt (get-in r [:answer :answer]) (get-in r [:answer :reason])]))
                      (:results (:res run)))))))

  (println "\n=== 3. words/check ON :send-all AND :send EDGE CASES ===")
  (let [good-act (acts/rows {:who asha :lane lane-1 :pick (UUID/randomUUID) :stands-on [a-perm]
                             :facts [{:e :act :k :act-id :v {:act 1 :act-id 2}}]})
        uuid (UUID/randomUUID)
        cases
        [["lawful act with :act/:act-id inside :facts" {:word :send-all :acts [good-act]}]
         ["lawful max 1024 acts" {:word :send-all :acts (vec (repeat 1024 good-act))}]
         ["1025 acts" {:word :send-all :acts (vec (repeat 1025 good-act))}]
         ["empty acts []" {:word :send-all :acts []}]
         ["legacy {:act a :act-id u}" {:word :send-all :acts [{:act good-act :act-id uuid}]}]
         ["top-level {:act nil}" {:word :send-all :acts [(assoc good-act :act nil)]}]
         ["top-level {:act-id nil}" {:word :send-all :acts [(assoc good-act :act-id nil)]}]
         [":send (singular!) with {:act-id u}" {:word :send :act (assoc good-act :act-id uuid)}]
         [":send (singular!) with {:act a :act-id u}" {:word :send :act {:act good-act :act-id uuid}}]]]
    (doseq [[label w] cases]
      (let [r (words/check w)]
        (printf "  %-46s -> %s\n" label (if (:ok r) :ok r))))))

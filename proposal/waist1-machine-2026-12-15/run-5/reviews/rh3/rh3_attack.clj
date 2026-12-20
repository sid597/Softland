(ns rh3-attack
  "Adversarial attack script for RH3 (review of Brief H, Part H3, commit b19682b1)."
  (:require [softland.store.door.additions :as additions]
            [softland.store.door.ids :as ids]
            [softland.store.door.signature :as signature]
            [softland.store.gate.rules :as rules]
            [softland.store.gate.seam :as seam]
            [softland.store.gate.sight :as sight]
            [softland.store.hand :as hand]
            [softland.store.read-path.lanes :as lanes]
            [softland.store.read-path.live :as live]
            [softland.store.read-path.query :as query]
            [softland.store.record.in-memory :as mem]
            [softland.store.record.rows :as rows])
  (:import [java.util UUID]))

(def ^:private ns-uuid (UUID/fromString "11111111-1111-1111-1111-111111111111"))
(defn- u [k] (ids/item-id ns-uuid (hash k)))

(def ^:private p1 :person.1)
(def ^:private p2 :person.2)
(def ^:private p3 :person.3)
(def ^:private part-id :secret)
(def ^:private part [:part part-id])

(def ^:private base-lane additions/base-lane)
(def ^:private lane-pick (u :lane-pick))
(def ^:private lane (ids/lane-id p1 lane-pick))

(def ^:private rules-name rules/editions-name)
(def ^:private lane-gate (rules/gate rules-name false))
(def ^:private base-gate (rules/gate rules-name true))

(defn- send-act [rec gate-info who lane-id place pick stands-on facts ends]
  (let [act-id (ids/act-id who lane-id pick)
        thing {:version 1 :who who :lane lane-id :pick pick :place place
               :stands-on (vec stands-on) :facts (vec facts) :ends (vec ends)
               :act-id act-id :door-time 100 :rules-edition 1 :base-point 0
               :signed-in {:who who :verifier (u :way) :at 0}}
        {:keys [record answer]} (seam/step rec gate-info thing)]
    {:record record :answer answer :act-id act-id
     :item-id (fn [i] (ids/item-id act-id i))}))

(defn- setup-lane
  "Creates a lane owned by p1 with a live sign-in way in the copy."
  []
  (let [way-id (u :way)
        rec (-> mem/empty-record
                (mem/put [:copy :point 0 true])
                (mem/put [:copy :ways 0 [way-id]])
                (mem/put [:copy [:came-in p1] 0 true])
                (mem/put [:copy [:came-in p2] 0 true])
                (mem/put [:copy [:came-in p3] 0 true]))
        ;; Make lane owned by p1
        make-pick lane-pick
        make-act-id (ids/act-id p1 lane make-pick)
        own-id (ids/item-id make-act-id 1)
        state-fact {:softland.store/owner-state
                    {:seats [{:ownership own-id :person p1 :weight 1}]
                     :T 1 :counting :weights :timer nil :signatures false
                     :voice {:dies-with-state true :taken-back true :lent false}
                     :stops-clock :any-taken-act-on-the-fixed-path}}
        r (send-act rec lane-gate p1 lane [:fixed-path] make-pick []
                    [{:softland.store/make-lane {:pick lane-pick}}
                     {:softland.store/ownership {:person p1}}
                     state-fact]
                    [])]
    (assert (= [:judged :taken] (:answer r)) (str "setup-lane failed: " (:answer r)))
    {:record (:record r) :own-id own-id}))

(defn attack-1a-dead-lend-blinding []
  (println "\n=== ATTACK 1A: Dead-parent lend flood blinds p2 on sight/sees AND occludes sight/held ===")
  (let [{:keys [record own-id]} (setup-lane)
        ;; 1. p1 gives p2 a VALID :see permission on part
        r1 (send-act record lane-gate p1 lane part (u :give-p2) [own-id]
                     [{:softland.store/give {:holder p2 :see true :write false :give #{}}}] [])
        _ (assert (= [:judged :taken] (:answer r1)) (str "give p2 failed: " (:answer r1)))
        p2-valid-id ((:item-id r1) 0)
        ;; 2. p1 writes a fact in part
        r2 (send-act (:record r1) lane-gate p1 lane part (u :write-1) [own-id]
                     [{:e :e1 :k :k1 :v "hello-p2"}] [])
        _ (assert (= [:judged :taken] (:answer r2)))
        ;; Verify p2 can see part NOW
        before-rows (lanes/ask (:record r2) rules-name lane {:ask :rows :asker p2 :part part-id :from "[" :to "\\" :most 10 :chars 100000})
        ;; 3. p1 gives p3 a permission g_att with :see + :give #{:see}
        r3 (send-act (:record r2) lane-gate p1 lane part (u :give-p3) [own-id]
                     [{:softland.store/give {:holder p3 :see true :write false :give #{:see}}}] [])
        _ (assert (= [:judged :taken] (:answer r3)) (str "give p3 failed: " (:answer r3)))
        g-att ((:item-id r3) 0)
        ;; 4. Attacker p3 lends 256 permissions from g_att to p2 (1 act with 256 lends!)
        lends (vec (repeat 256 {:softland.store/lend {:holder p2 :from g-att :see true :write false :give #{}}}))
        r4 (send-act (:record r3) lane-gate p3 lane part (u :flood-lends) [g-att] lends [])
        _ (assert (= [:judged :taken] (:answer r4)) (str "flood lends failed: " (:answer r4)))
        ;; 5. Attacker p3 ENDS g_att! All 256 lends fall, leaving p2 with ONLY 1 standing permission (p2-valid-id).
        r5 (send-act (:record r4) lane-gate p3 lane part (u :end-g-att) [g-att] [] [g-att])
        _ (assert (= [:judged :taken] (:answer r5)) (str "end g_att failed: " (:answer r5)))
        ;; 6. Now p2 tries to read part!
        after-rows (lanes/ask (:record r5) rules-name lane {:ask :rows :asker p2 :part part-id :from "[" :to "\\" :most 10 :chars 100000})
        ;; 7. And p2 tries to list her own held permissions with MAX :most 255!
        after-held (lanes/ask (:record r5) rules-name lane {:ask :held :asker p2 :holder p2 :most 255})]
    (println "  Before flood, p2 sees?:" (:sees before-rows) "rows:" (count (:rows before-rows)))
    (println "  After 256 dead-parent lends, p2 sees?:" (:sees after-rows))
    (println "  After 256 dead-parent lends, p2 :held (most 255):" after-held)
    (println "  BROKEN (blinded)?:" (= :too-many-permissions (:sees after-rows)))
    (println "  BROKEN (:held occluded)?:" (and (empty? (:held after-held)) (:more after-held)))))

(defn attack-1b-narrowed-blinding []
  (println "\n=== ATTACK 1B: Narrowed-to-no-see permissions stay in [:sees] and blind p2 ===")
  (let [{:keys [record own-id]} (setup-lane)
        r1 (send-act record lane-gate p1 lane part (u :give-p2-b) [own-id]
                     [{:softland.store/give {:holder p2 :see true :write false :give #{}}}] [])
        _ (assert (= [:judged :taken] (:answer r1)))
        ;; p1 gives p2 256 permissions with :see true, then narrows all 256 to :see false!
        gives (vec (repeat 256 {:softland.store/give {:holder p2 :see true :write true :give #{}}}))
        r2 (send-act (:record r1) lane-gate p1 lane part (u :give-256) [own-id] gives [])
        _ (assert (= [:judged :taken] (:answer r2)) (str "give 256 failed: " (:answer r2)))
        ids-256 (mapv (:item-id r2) (range 256))
        narrows (mapv (fn [id] {:softland.store/narrow {:permission id :see false :write true :give #{}}}) ids-256)
        r3 (send-act (:record r2) lane-gate p1 lane part (u :narrow-256) (into [own-id] ids-256) narrows [])
        _ (assert (= [:judged :taken] (:answer r3)) (str "narrow 256 failed: " (:answer r3)))
        after-rows (lanes/ask (:record r3) rules-name lane {:ask :rows :asker p2 :part part-id :from "[" :to "\\" :most 10 :chars 100000})]
    (println "  After 256 narrowed-to-no-see permissions, p2 sees?:" (:sees after-rows))
    (println "  BROKEN (narrowed permissions stay in [:sees] and blind p2)?:" (= :too-many-permissions (:sees after-rows)))))

(defn attack-2-law14-index-refuses-write []
  (println "\n=== ATTACK 2: Law 14 violation — index-writes read demand refuses a valid write ===")
  (let [{:keys [record own-id]} (setup-lane)
        ;; Find exact reads used by a simple 1-row write when seam/ceilings :reads is tightened
        ;; so that judge + writes fit, but index-writes pushes it over!
        r-normal (send-act record lane-gate p1 lane part (u :row-l14-base) [own-id]
                           [{:e :e1 :k :k1 :v "v1"}] [])
        _ (assert (= [:judged :taken] (:answer r-normal)))
        ;; Trace how many reads judge + writes take vs judge + writes + index-writes
        ;; by stepping manually with seam/begin + seam/resume
        act-id (ids/act-id p1 lane (u :row-l14))
        thing {:version 1 :who p1 :lane lane :pick (u :row-l14) :place part
               :stands-on [own-id] :facts [{:e :e2 :k :k2 :v "v2"}] :ends []
               :act-id act-id :door-time 100 :rules-edition 1 :base-point 0
               :signed-in {:who p1 :verifier (u :way) :at 0}}
        ;; Count total reads in normal run
        total-asked (loop [st (seam/begin lane-gate thing)]
                      (if (empty? (seam/reads st))
                        (:asked st)
                        (recur (seam/resume st (mapv #(seam/read-one (:record r-normal) lane %) (seam/reads st))))))
        ;; Now run with :reads set to (dec total-asked), where writes would succeed without index-writes' extra reads
        res-tight (with-redefs [seam/ceilings (assoc seam/ceilings :reads (dec total-asked))]
                    (seam/step (:record r-normal) lane-gate thing))
        ;; Verify that with index-writes returning [] (no index reads), the exact same act is TAKEN at (dec total-asked)!
        res-no-idx (with-redefs [seam/ceilings (assoc seam/ceilings :reads (dec total-asked))
                                 seam/index-writes (fn [& _] [])]
                     (seam/step (:record r-normal) lane-gate thing))]
    (println "  Total reads with index-writes:" total-asked)
    (println "  At ceiling" (dec total-asked) "WITH index-writes:" (:answer res-tight))
    (println "  At ceiling" (dec total-asked) "WITHOUT index-writes:" (:answer res-no-idx))
    (println "  BROKEN (Law 14: index-writes read demand turned :taken into :refused)?:"
             (and (= [:judged :taken] (:answer res-no-idx))
                  (= :refused (first (second (:answer res-tight))))))))

(defn attack-3-unvalidated-task-query []
  (println "\n=== ATTACK 3: ask-a-lane / lanes/begin does NOT validate *question on the task ===")
  (let [{:keys [record]} (setup-lane)
        st-held (lanes/begin rules-name lane {:ask :held :asker :not-signed-in :holder p1 :most 1000000})
        st-sees (lanes/begin rules-name lane {:ask :sees :askers (vec (repeat 500 :not-signed-in)) :part part-id})]
    (println "  Direct :held with :most 1000000 -> requested reads:" (:wanted st-held))
    (println "  Direct :sees with 500 askers -> wanted count:" (count (:wanted st-sees)))
    (println "  BROKEN (no task-side cap on :most 1000000)?:"
             (boolean (some #(= [:last [:holds p1] 1000001] %) (:wanted st-held))))))

(defn attack-4-not-signed-in-leaks-and-amplification []
  (println "\n=== ATTACK 4A: :not-signed-in :more leak on :held :anyone-signed-in ===")
  (let [{:keys [record own-id]} (setup-lane)
        ;; Give 2 permissions to :anyone-signed-in
        r1 (send-act record lane-gate p1 lane part (u :give-signed-in) [own-id]
                     [{:softland.store/give {:holder :anyone-signed-in :see true :write false :give #{}}}
                      {:softland.store/give {:holder :anyone-signed-in :see true :write false :give #{}}}] [])
        _ (assert (= [:judged :taken] (:answer r1)))
        ans (lanes/ask (:record r1) rules-name lane {:ask :held :asker :not-signed-in :holder :anyone-signed-in :most 1})]
    (println "  :not-signed-in asks [:held :anyone-signed-in] (most 1):" ans)
    (println "  BROKEN (:more true leaks existence of :anyone-signed-in permissions)?:"
             (and (empty? (:held ans)) (true? (:more ans)))))

  (println "\n=== ATTACK 4B: :not-signed-in read amplification on :held <victim> ===")
  (let [{:keys [record own-id]} (setup-lane)
        ;; Give p2 64 permissions
        gives (vec (repeat 64 {:softland.store/give {:holder p2 :see true :write false :give #{}}}))
        r1 (send-act record lane-gate p1 lane part (u :give-64-p2) [own-id] gives [])
        _ (assert (= [:judged :taken] (:answer r1)))
        ;; Count total PState reads performed for :not-signed-in asking [:held p2]
        reads-count (loop [st (lanes/begin rules-name lane {:ask :held :asker :not-signed-in :holder p2 :most 64}) n 0]
                      (if (empty? (:wanted st))
                        {:reads n :rounds (:rounds st) :answer (lanes/answer st)}
                        (recur (lanes/resume st (mapv #(#'lanes/read-one (:record r1) lane %) (:wanted st)))
                               (+ n (count (:wanted st))))))]
    (println "  :not-signed-in asking [:held p2] (most 64) ->" reads-count)))

(defn attack-5-as-told-give-collapse []
  (println "\n=== ATTACK 5: sight/as-told collapses :give set to boolean ===")
  (let [{:keys [record own-id]} (setup-lane)
        r1 (send-act record lane-gate p1 lane part (u :give-narrow-give) [own-id]
                     [{:softland.store/give {:holder p2 :see true :write false :give #{:see}}}] [])
        _ (assert (= [:judged :taken] (:answer r1)))
        ans (lanes/ask (:record r1) rules-name lane {:ask :held :asker p2 :holder p2 :most 10})]
    (println "  Permission given with :give #{:see}, read back via :held:" (:held ans))
    (println "  :give value:" (:give (first (:held ans))) "(boolean instead of #{:see})")))

(defn attack-6-agent-and-run-vs-everyone []
  (println "\n=== ATTACK 6: Agent & Run sight on :anyone-signed-in vs :anyone ===")
  (let [{:keys [record own-id]} (setup-lane)
        agent1 (ids/agent-id p2 (u :ag1))
        run1 (keyword (str "run." (u :run1)))
        r1 (send-act record lane-gate p1 lane part (u :give-asi) [own-id]
                     [{:softland.store/give {:holder :anyone-signed-in :see true :write false :give #{}}}] [])
        _ (assert (= [:judged :taken] (:answer r1)))
        ag-sees (lanes/ask (:record r1) rules-name lane {:ask :rows :asker agent1 :part part-id :from "[" :to "\\" :most 10 :chars 100000})
        run-sees (lanes/ask (:record r1) rules-name lane {:ask :rows :asker run1 :part part-id :from "[" :to "\\" :most 10 :chars 100000})
        nsi-sees (lanes/ask (:record r1) rules-name lane {:ask :rows :asker :not-signed-in :part part-id :from "[" :to "\\" :most 10 :chars 100000})]
    (println "  On part given to :anyone-signed-in:")
    (println "    agent sees?:" (:sees ag-sees))
    (println "    run sees?:" (:sees run-sees))
    (println "    :not-signed-in sees?:" (:sees nsi-sees))))

(defn -main [& _]
  (attack-1a-dead-lend-blinding)
  (attack-1b-narrowed-blinding)
  (attack-2-law14-index-refuses-write)
  (attack-3-unvalidated-task-query)
  (attack-4-not-signed-in-leaks-and-amplification)
  (attack-5-as-told-give-collapse)
  (attack-6-agent-and-run-vs-everyone))

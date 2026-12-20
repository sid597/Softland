(ns rh3-attack-pure
  "Runnable adversarial attacks against H3 pure code (b19682b1).
  Run from /mnt/data/projects/research/softland/reviews/rh3:
    clojure -M:store -e '(load-file \"rh3_attack_pure.clj\")'"
  (:require [softland.store.act :as act]
            [softland.store.door.ids :as ids]
            [softland.store.door.text :as text]
            [softland.store.gate.rules :as rules]
            [softland.store.gate.seam :as seam]
            [softland.store.gate.sight :as sight]
            [softland.store.gate.stands :as stands]
            [softland.store.hand :as hand]
            [softland.store.read-path.answer :as answer]
            [softland.store.read-path.lanes :as lanes]
            [softland.store.read-path.live :as live]
            [softland.store.read-path.query :as query]
            [softland.store.record.in-memory :as mem]
            [softland.store.record.rows :as rows]))

(defn banner [title]
  (println "\n======================================================================")
  (println title)
  (println "======================================================================"))

(def base-rec
  (hand/made-of (rules/gate rules/editions-name true)
                (map #(hand/stamped % {})
                     (concat hand/first-acts
                             (hand/her (hand/came-in 2) (hand/came-in 3) (hand/came-in 4)
                                       (hand/came-in 5) (hand/came-in 6)
                                       (:record (hand/agent-of 2)) (:record (hand/agent-of 3)))))))

(def bp (mem/copy-whole-to base-rec))
(def lane-gate (rules/gate rules/editions-name false))
(def base-gate (rules/gate rules/editions-name true))
(def empty-lanes (assoc mem/empty-record :copy (:copy base-rec)))

(defn run-lane [rec acts]
  (hand/made-of rec lane-gate (map #(hand/stamped % {:base bp}) (apply hand/her acts))))

(defn step-lane [rec act]
  (seam/step rec lane-gate (hand/stamped (first (hand/her act)) {:base bp})))

(defn step-base [rec act]
  (seam/step rec base-gate (hand/stamped (first (hand/her act)) {})))

(defn ask [rec lane q]
  (lanes/ask rec rules/editions-name lane q))

(def L (hand/lane 2 :rh3))
(def lid (:lane L))
(def owner (:who L))
(def own (:own L))
(def P hand/part-a)
(def pa (second P))
(def PB hand/part-b)
(def pb (second PB))
(def p3 (hand/person 3))
(def p4 (hand/person 4))
(def p5 (hand/person 5))
(def ag3 (:agent (hand/agent-of 3)))
(def run3 (ids/party :run (hand/uuid-of :run-3)))

(def base-L (run-lane empty-lanes [(:make L)]))

;; ============================================================================
;; ATTACK 1: Law 14 — index-writes's extra reads flip a taken act to :refused!
;; ============================================================================
(banner "ATTACK 1: Law 14 — index-writes extra reads flip a taken act to :refused")
(let [rec base-L
      act (hand/write L :law14-w P 1 :k "val")
      stamped (hand/stamped (first (hand/her act)) {:base bp})
      ;; First count exactly how many reads this act takes WITH vs WITHOUT index-writes
      res-normal (seam/step rec lane-gate stamped)
      res-no-idx (with-redefs [seam/index-writes (fn [& _] [])]
                   (seam/step rec lane-gate stamped))
      reads-normal (:reads (:notes res-normal))
      reads-no-idx (:reads (:notes res-no-idx))
      ;; Set seam/ceilings :reads to EXACTLY reads-no-idx (just enough for judge + writes,
      ;; NOT enough for index-writes's 2 extra reads [:rights-point pl] and [:rights-point :owners])
      tight (assoc seam/ceilings :reads reads-no-idx)
      verdict-without-index (with-redefs [seam/ceilings tight
                                          seam/index-writes (fn [& _] [])]
                              (select-keys (seam/step rec lane-gate stamped) [:answer :notes]))
      verdict-with-index (with-redefs [seam/ceilings tight]
                           (select-keys (seam/step rec lane-gate stamped) [:answer :notes]))]
  (println "Reads without index-writes:" reads-no-idx "| Reads with index-writes:" reads-normal)
  (println "At :reads ceiling =" reads-no-idx ":")
  (println "  WITHOUT index-writes:" (:answer verdict-without-index) "reads=" (:reads (:notes verdict-without-index)))
  (println "  WITH    index-writes:" (:answer verdict-with-index) "why=" (:why (:notes verdict-with-index)) "reads=" (:reads (:notes verdict-with-index)))
  ;; Now also demonstrate at the REAL 8192 ceiling without touching seam/ceilings!
  ;; Build an act that stands on many gives/lends + writes 1 row so judge+writes sits at 8191 or 8192 reads.
  (let [g0-act (hand/act owner lid :g0 P {:stands-on [own] :facts [(hand/given p3 own (hand/right P true true true))]})
        g0 (hand/item g0-act 0)
        ;; Each chain of depth 7 lent to p3 adds 7 items; we can also stand on many gives in one act.
        ;; Even simpler: in one act, give 1000 permissions from own to p3, then p3 stands on ~1023 of them?
        ;; Each stood-on permission costs 3 reads (:started, :ended, :narrowed) + if depth 2, +3 more.
        ;; Wait: let's build chains of depth 2 (give -> lend -> lend) = 3 items * 3 reads = 9 reads per stood-on id!
        ;; 900 stood-on ids * 9 reads = 8,100 reads! Let's find the exact count N that hits 8191/8192!
        rec1 (run-lane rec [g0-act])
        ;; Build 910 distinct depth-2 lends to p3 (each lend1 from g0, lend2 from lend1)
        ;; Actually, g0 is shared! To make each chain disjoint, give 920 gives from own to p3 (in 1 act!),
        ;; then p3 lends from each give to p3 (1 act of 920 lends), then p3 lends from each lend to p3 (1 act of 920 lends)!
        gives-act (hand/act owner lid :many-g P {:stands-on [own] :facts (vec (repeat 920 (hand/given p3 own (hand/right P true true true))))})
        g-ids (mapv #(hand/item gives-act %) (range 920))
        l1-act (hand/act p3 lid :many-l1 P {:stands-on g-ids :facts (mapv #(hand/lent p3 % (hand/right P true true true)) g-ids)})
        l1-ids (mapv #(hand/item l1-act %) (range 920))
        l2-act (hand/act p3 lid :many-l2 P {:stands-on l1-ids :facts (mapv #(hand/lent p3 % (hand/right P true true true)) l1-ids)})
        l2-ids (mapv #(hand/item l2-act %) (range 920))
        rec2 (run-lane rec1 [gives-act l1-act l2-act])
        probe (fn [k]
                (let [a (hand/act p3 lid [:probe k] P {:stands-on (subvec l2-ids 0 k) :facts [(hand/row 1 :k "v")]})
                      st (hand/stamped (first (hand/her a)) {:base bp})
                      no-idx (with-redefs [seam/index-writes (fn [& _] [])] (seam/step rec2 lane-gate st))
                      with-idx (seam/step rec2 lane-gate st)]
                  {:k k :no-idx-ans (:answer no-idx) :no-idx-reads (:reads (:notes no-idx))
                   :with-idx-ans (:answer with-idx) :with-idx-why (:why (:notes with-idx)) :with-idx-reads (:reads (:notes with-idx))}))
        ;; Each stood-on id in l2-ids adds 9 reads (3 items * 3 entries). Let's find k near 8192/9 ≈ 909!
        ;; Wait: we can fine-tune by mixing l2-ids (9 reads), l1-ids (6 reads), g-ids (3 reads), and extra rows (1 read each for :cell)!
        base-p (probe 908)
        ;; Let's scan k=905..912 and row counts 1..10 to hit the EXACT 8192 boundary with REAL default ceilings!
        hit (first
             (for [k (range 905 913)
                   nrows (range 1 12)
                   :let [a (hand/act p3 lid [:exact k nrows] P
                                     {:stands-on (subvec l2-ids 0 k)
                                      :facts (mapv #(hand/row % :k "v") (range nrows))})
                         st (hand/stamped (first (hand/her a)) {:base bp})
                         no-idx (with-redefs [seam/index-writes (fn [& _] [])] (seam/step rec2 lane-gate st))
                         with-idx (seam/step rec2 lane-gate st)]
                   :when (and (= [:judged :taken] (:answer no-idx))
                              (not= [:judged :taken] (:answer with-idx)))]
               {:k k :nrows nrows
                :no-idx-ans (:answer no-idx) :no-idx-reads (:reads (:notes no-idx))
                :with-idx-ans (:answer with-idx) :with-idx-why (:why (:notes with-idx)) :with-idx-reads (:reads (:notes with-idx))}))]
    (println "REAL default seam/ceilings (8192) probe at k=908:" base-p)
    (println "REAL default seam/ceilings (8192) EXACT HIT:" hit)))

;; ============================================================================
;; ATTACK 2: Permanent :too-many-permissions DoS + Law 36 Info Leak
;; ============================================================================
(banner "ATTACK 2: Permanent :too-many-permissions DoS + Law 36 Existence Leak")
(let [;; 2a: Owner gives valid :see to p4 (victim) and :give to p3 (collaborator/attacker)
      g-victim-act (hand/act owner lid :g-victim P {:stands-on [own] :facts [(hand/given p4 own (hand/right P true false false))]})
      g-collab-act (hand/act owner lid :g-collab P {:stands-on [own] :facts [(hand/given p3 own (hand/right P true false true))]})
      g-collab (hand/item g-collab-act 0)
      ;; p3 lends 1 parent to herself, then lends 256 permissions from that parent to p4, then ends parent!
      l-parent-act (hand/act p3 lid :l-parent P {:stands-on [g-collab] :facts [(hand/lent p3 g-collab (hand/right P true false true))]})
      l-parent (hand/item l-parent-act 0)
      spam-act (hand/act p3 lid :spam-p4 P {:stands-on [l-parent] :facts (vec (repeat 256 (hand/lent p4 l-parent (hand/right P true false false))))})
      end-parent-act (hand/act p3 lid :end-parent P {:stands-on [l-parent] :ends [l-parent]})
      rec-before (run-lane base-L [g-victim-act g-collab-act (hand/write L :secret-row P 1 :t "visible")])
      rec-after (run-lane rec-before [l-parent-act spam-act end-parent-act])
      q-p4 {:ask :rows :asker p4 :part pa :from "[" :to "\\" :most 10 :chars 100000}]
  (println "2a. Victim p4 BEFORE attacker p3's dead-lend spam:" (:sees (ask rec-before lid q-p4)) "rows=" (count (:rows (ask rec-before lid q-p4))))
  (println "2a. Victim p4 AFTER  attacker p3's 256 dead lends:" (ask rec-after lid q-p4))
  (println "    (p4 STILL holds valid standing g-victim:"
           (some #(= (hand/item g-victim-act 0) (:id %))
                 (vals (:entries rec-after)))
           "and (:ended g-victim)=" (mem/entry rec-after lid [:ended (hand/item g-victim-act 0)]) ")")

  ;; 2b: Public :anyone part blinded for :not-signed-in by 256 :anyone-signed-in gives!
  (let [g-pub (hand/act owner lid :g-pub P {:stands-on [own] :facts [(hand/given :anyone own (hand/right P true false false))]})
        g-signed-256 (hand/act owner lid :g-signed-256 P {:stands-on [own] :facts (vec (repeat 256 (hand/given :anyone-signed-in own (hand/right P true false false))))})
        rec-pub (run-lane base-L [g-pub (hand/write L :pub-row P 1 :t "public")])
        rec-pub-after (run-lane rec-pub [g-signed-256])
        q-anon {:ask :rows :asker :not-signed-in :part pa :from "[" :to "\\" :most 10 :chars 100000}]
    (println "2b. :not-signed-in on public :anyone part BEFORE 256 :anyone-signed-in gives:" (:sees (ask rec-pub lid q-anon)))
    (println "2b. :not-signed-in on public :anyone part AFTER  256 :anyone-signed-in gives:" (ask rec-pub-after lid q-anon)))

  ;; 2c: Law 36 leak — stranger p5 distinguishes existing part P from non-existent part :ghost!
  (let [;; Spam :everyone with 256 gives narrowed to {:see false}, OR spam stranger p5 with 256 dead lends!
        ;; Even simpler: p3 spams stranger p5 (who NEVER had access to P!) with 256 dead lends,
        ;; OR owner narrows 256 :everyone gives to {:see false}.
        ;; Let's test BOTH: narrowing 256 :everyone gives to {:see false} leaks to EVERY stranger AND :not-signed-in!
        g-256 (hand/act owner lid :e-256 P {:stands-on [own] :facts (vec (repeat 256 (hand/given :anyone own (hand/right P true false false))))})
        n-256 (hand/act owner lid :n-256 P {:stands-on [own]
                                            :facts (mapv #(hash-map :softland.store/narrowing
                                                                    {:of (hand/item g-256 %) :to (hand/right P false false false)})
                                                         (range 256))})
        rec-narrowed (run-lane base-L [g-256 n-256])
        ans-existing (ask rec-narrowed lid {:ask :rows :asker p5 :part pa :from "[" :to "\\" :most 10 :chars 100000})
        ans-ghost    (ask rec-narrowed lid {:ask :rows :asker p5 :part :ghost :from "[" :to "\\" :most 10 :chars 100000})
        ans-anon-ex  (ask rec-narrowed lid {:ask :rows :asker :not-signed-in :part pa :from "[" :to "\\" :most 10 :chars 100000})
        ans-anon-gh  (ask rec-narrowed lid {:ask :rows :asker :not-signed-in :part :ghost :from "[" :to "\\" :most 10 :chars 100000})]
    (println "2c. Law 36 existence leak (256 narrowed :everyone gives stay in [:sees :everyone P]):")
    (println "    stranger p5 on existing part P:" ans-existing "| on non-existent :ghost:" ans-ghost)
    (println "    :not-signed-in on existing P:  " ans-anon-ex  "| on non-existent :ghost:" ans-anon-gh)))

;; ============================================================================
;; ATTACK 3: Multi-tenant live-read kill switch — 32-asker :sees batch exceeds most-reads (8192)
;; ============================================================================
(banner "ATTACK 3: Multi-tenant live-read kill switch (batch :sees hits most-reads 8192)")
(let [;; Create 20 distinct persons (we don't need them signed in to receive gives/lends!)
      victims (mapv #(hand/person (+ 100 %)) (range 25))
      ;; For each of 20 users, build 16 disjoint lend chains of depth 8 (each chain = 1 give + 8 lends = 9 items, 27 reads -> 432 reads/user!)
      ;; Wait: to keep acts small, build 16 gives to p3, then p3 lends depth 7, then lends to each victim...
      ;; Even faster: each victim gets 16 disjoint chains of depth 6 (7 items * 3 = 21 reads * 16 = 336 reads/victim).
      ;; 25 victims * 336 = 8,400 > 8,192!
      rec-chains
      (reduce
       (fn [rec [vi victim]]
         (let [;; 16 gives from owner to p3 (distinct!)
               g-act (hand/act owner lid [:k3-g vi] P {:stands-on [own] :facts (vec (repeat 16 (hand/given p3 own (hand/right P true false true))))})
               g-ids (mapv #(hand/item g-act %) (range 16))
               ;; 5 levels of lends p3 -> p3, then 6th lend p3 -> victim
               [rec' cur-ids]
               (reduce (fn [[r ids] lvl]
                         (let [la (hand/act p3 lid [:k3-l vi lvl] P {:stands-on ids :facts (mapv #(hand/lent p3 % (hand/right P true false true)) ids)})]
                           [(run-lane r [la]) (mapv #(hand/item la %) (range 16))]))
                       [(run-lane rec [g-act]) g-ids]
                       (range 5))
               ;; Final lend to victim (with :see true) — make them all DEAD by ending g-ids?
               ;; Wait: even ALIVE or DEAD, sight/sees calls items-up-from on ALL 16 permissions!
               ;; So ALL 25 victims can be 100% legitimate readers with standing permissions!
               final-act (hand/act p3 lid [:k3-fin vi] P {:stands-on cur-ids :facts (mapv #(hand/lent victim % (hand/right P true false false)) cur-ids)})]
           (run-lane rec' [final-act])))
       base-L
       (map-indexed vector victims))
      ;; Now ask :sees for owner + 25 legitimate readers (total 26 <= :askers-of-one-check 32!)
      batch-askers (into [owner] victims)
      solo-owner (ask rec-chains lid {:ask :sees :askers [owner] :part pa})
      batch-ans  (ask rec-chains lid {:ask :sees :askers batch-askers :part pa})]
  (println "Solo owner :sees ->" solo-owner)
  (println "Batch of" (count batch-askers) "(<= 32) legitimate readers + owner :sees ->" batch-ans))

;; ============================================================================
;; ATTACK 4: Law 23 & Law 25 — :system, :agent, :run see :anyone-signed-in & :anyone
;; ============================================================================
(banner "ATTACK 4: Law 23 / Law 25 — :system, :agent, :run see :anyone-signed-in (contradicts stands/holds)")
(let [g-si (hand/act owner lid :g-si P {:stands-on [own] :facts [(hand/given :anyone-signed-in own (hand/right P true false false))]})
      g-any (hand/act owner lid :g-any PB {:stands-on [own] :facts [(hand/given :anyone own (hand/right PB true false false))]})
      rec (run-lane base-L [g-si g-any (hand/write L :w-si P 1 :secret "signed-in-only") (hand/write L :w-any PB 1 :pub "public")])
      ;; Build seen for stands/holds comparison
      started (for [[[l k] it] (:entries rec) :when (and (= l lid) (vector? k) (= :started (first k)))] it)
      have (into {} (mapcat (fn [{:keys [id] :as it}] [[[:entry [:started id]] it] [[:entry [:ended id]] (mem/entry rec lid [:ended id])]]) started))
      seen (:seen (softland.store.gate.join/view have))]
  (doseq [who [p4 ag3 run3 :system :not-signed-in]]
    (let [q-check (query/check (if (= :not-signed-in who)
                                 {:asks [:range :first :last] :not-signed-in true :through [[lid pa]]}
                                 {:asks [:range :first :last] :asker who :through [[lid pa]]}))
          sees-si  (ask rec lid {:ask :rows :asker who :part pa :from "[" :to "\\" :most 10 :chars 10000})
          sees-any (ask rec lid {:ask :rows :asker who :part pb :from "[" :to "\\" :most 10 :chars 10000})
          held-si  (ask rec lid {:ask :held :asker who :holder :anyone-signed-in :most 10})
          b-holds  (when (not= :not-signed-in who) (stands/holds seen who pa))]
      (println (format "  %-14s | query/check=%-4s | :anyone-signed-in sees=%-3s | :anyone sees=%-3s | [:held :anyone-signed-in]=%d | stands/holds :see=%s"
                       (str who) (boolean (:ok q-check)) (:sees sees-si) (:sees sees-any) (count (:held held-si)) (pr-str (:see b-holds)))))))

;; ============================================================================
;; ATTACK 5: [:held] leaks :more to :not-signed-in, unpaginatable blinding, hides :maker
;; ============================================================================
(banner "ATTACK 5: [:held] :more leak to :not-signed-in, unpaginatable blinding, hides :maker")
(let [;; 5a: 2 :anyone-signed-in permissions, 0 :anyone permissions -> :not-signed-in asks [:held :anyone-signed-in] and [:held :anyone] with :most 1
      g2 (hand/act owner lid :g-si-2 P {:stands-on [own] :facts (vec (repeat 2 (hand/given :anyone-signed-in own (hand/right P true false false))))})
      rec (run-lane base-L [g2])
      h-si  (ask rec lid {:ask :held :asker :not-signed-in :holder :anyone-signed-in :most 1})
      h-any (ask rec lid {:ask :held :asker :not-signed-in :holder :anyone :most 1})
      h-p4-any (ask rec lid {:ask :held :asker p4 :holder :anyone :most 1})]
  (println "5a. With 2 :anyone-signed-in perms and 0 :anyone perms (:most 1):")
  (println "    :not-signed-in asking [:held :anyone-signed-in] ->" h-si)
  (println "    :not-signed-in asking [:held :anyone]           ->" h-any)
  (println "    p4             asking [:held :anyone]           ->" h-p4-any)

  ;; 5b: Permanent hiding of standing permissions in [:held] (max :held-of-one-read = 255, NO :next cursor)
  (let [g-good (hand/act owner lid :g-good P {:stands-on [own] :facts [(hand/given p4 own (hand/right P true false false))]})
        g-col  (hand/act owner lid :g-col P {:stands-on [own] :facts [(hand/given p3 own (hand/right P true false true))]})
        gc (hand/item g-col 0)
        lp-act (hand/act p3 lid :lp P {:stands-on [gc] :facts [(hand/lent p3 gc (hand/right P true false true))]})
        lp (hand/item lp-act 0)
        sp (hand/act p3 lid :sp P {:stands-on [lp] :facts (vec (repeat 255 (hand/lent p4 lp (hand/right P true false false))))})
        ep (hand/act p3 lid :ep P {:stands-on [lp] :ends [lp]})
        rec-h (run-lane base-L [g-good g-col lp-act sp ep])
        owner-sees (ask rec-h lid {:ask :held :asker owner :holder p4 :most 255})
        p4-sees    (ask rec-h lid {:ask :held :asker p4 :holder p4 :most 255})]
    (println "5b. Owner asking [:held p4] at max :most 255 (p4 has valid g-good):" owner-sees)
    (println "    p4    asking [:held p4] at max :most 255 (NO :next cursor):    " p4-sees))

  ;; 5c: Base :right-to-make-lanes (:maker) invisible in [:held person], while lent version IS visible in [:held agent]
  (let [mk-act (hand/by-base-owner (hand/act hand/first-owner hand/base :mk-p3 [:person p3]
                                             {:stands-on [hand/base-own] :facts [{:softland.store/right-to-make-lanes {:holder p3}}]}))
        mk-id (hand/item mk-act 0)
        {r1 :record a1 :answer} (step-base base-rec mk-act)
        mk-lend (hand/act p3 hand/base :mk-lend [:person p3]
                          {:stands-on [mk-id] :facts [{:softland.store/right-to-make-lanes {:holder ag3 :from mk-id}}]})
        {r2 :record a2 :answer} (step-base r1 mk-lend)]
    (println "5c. Base :right-to-make-lanes taken:" a1 "lend to agent taken:" a2)
    (println "    [:held p3]  in base ->" (ask r2 hand/base {:ask :held :asker hand/first-owner :holder p3 :most 10}))
    (println "    [:held ag3] in base ->" (ask r2 hand/base {:ask :held :asker hand/first-owner :holder ag3 :most 10}))))

;; ============================================================================
;; ATTACK 6: Key ordering corruption in record/rows.clj (closing `]` = ASCII 93)
;; ============================================================================
(banner "ATTACK 6: record/rows.clj key ordering corruption (closing `]` = ASCII 93)")
(let [e :e
      ks [:user :user/a :user-1 :user1 :userA :user_ :usera]
      rec (run-lane base-L [(hand/act owner lid :keys-w P
                                      {:stands-on [own]
                                       :facts (mapv #(hash-map :e e :k % :v (name %)) ks)})])
      r-all (ask rec lid {:ask :rows :asker owner :part pa :from "[" :to "\\" :most 100 :chars 100000})
      ordered-ks (mapv :k (:rows r-all))]
  (println "Index order of keys under :e ->" ordered-ks)
  (println "Expected text/text order     ->" (vec (sort-by text/text ks)))
  (doseq [q [[:range [:e :user] [:e :user/a]]
             [:range [:e :user] [:e :user-1]]
             [:range [:e :user] [:e :user1]]
             [:range [:e :user] [:e :userA]]
             [:range [:user] [:user/a]]
             [:range [:user] [:user-1]]]]
    (println "  query/check" q "->" (if (:ok (query/check {:asks q :asker owner :through [[lid pa]]})) :ACCEPTED (:refuse (query/check {:asks q :asker owner :through [[lid pa]]})))))
  (let [[f1 t1] (rows/ends-of [:range [:e :user] [:e]])
        [f2 t2] (rows/ends-of [:range [:e] [:e :user]])
        got1 (mapv :k (:rows (ask rec lid {:ask :rows :asker owner :part pa :from f1 :to t1 :most 100 :chars 100000})))
        got2 (mapv :k (:rows (ask rec lid {:ask :rows :asker owner :part pa :from f2 :to t2 :most 100 :chars 100000})))]
    (println "  [:range [:e :user] [:e]]  returns keys:" got1 "(OMITS :user/a, :user-1, :user1, :userA!)")
    (println "  [:range [:e] [:e :user]]  returns keys:" got2 "(INCLUDES :user/a, :user-1, :user1, :userA!)"))
  ;; Also test tricky id-keywords through rows/cell-text -> edn/read-string -> rows/value-of
  (println "Tricky id-keyword roundtrip check:")
  (doseq [kw [:-1 :+1 :.5 :.. :a#b :a'b :a/b :α :a! :a$b :a%b :a&b]]
    (let [ok-id (act/id-keyword? kw)
          ct (when ok-id (rows/cell-text [kw kw]))
          rt (when ct (try (rows/place-of-cell ct) (catch Throwable t {:threw (.getName (class t)) :msg (.getMessage t)})))]
      (when (and ok-id (not= [kw kw] rt))
        (println "  MISMATCH for" kw "ct=" ct "rt=" rt)))))

;; ============================================================================
;; ATTACK 7: page-of-cells `chars` bypass (< (count some) n) & fits? returning true > 16 MiB
;; ============================================================================
(banner "ATTACK 7: page-of-cells chars bypass & fits? false-positive (> 16 MiB)")
(let [big50k (apply str (repeat 50000 "a")) ; <= 65536, stored inline in :live!
      ;; 50 rows * 50,000 = 2.5 MB; ask with :chars 10000 (10 KB)!
      rec50 (run-lane base-L [(hand/act owner lid :w50 P {:stands-on [own] :facts (mapv #(hand/row % :k big50k) (range 50))})])
      ans50 (ask rec50 lid {:ask :rows :asker owner :part pa :from "[" :to "\\" :most 1000 :chars 10000})
      total-chars50 (reduce + (map #(count (:text %)) (:rows ans50)))
      ;; Now 340 rows * 55,000 = 18.7 MB (> 16 MiB texts-of-one-answer = 16,777,216!)
      ;; Wait: 1 act can carry at most 18 MiB (:act-bytes), so write in 2 acts of 170 rows each (9.35 MB each)!
      big55k (apply str (repeat 55000 "b"))
      rec340 (run-lane base-L [(hand/act owner lid :w340-1 P {:stands-on [own] :facts (mapv #(hand/row % :k big55k) (range 170))})
                               (hand/act owner lid :w340-2 P {:stands-on [own] :facts (mapv #(hand/row (+ 170 %) :k big55k) (range 170))})])
      ans340 (ask rec340 lid {:ask :rows :asker owner :part pa :from "[" :to "\\" :most 1000 :chars lanes/texts-of-one-answer})
      total-chars340 (reduce + (map #(count (:text %)) (:rows ans340)))
      fits340 (ask rec340 lid {:ask :sees :askers [owner] :part pa :fits ["[" "\\" 4096]})]
  (println "50 rows x 50k chars with :chars 10,000 -> returned" (count (:rows ans50)) "rows," total-chars50 "chars, :next=" (:next ans50))
  (println "340 rows x 55k chars (18.7 MB > 16 MiB cap) ->")
  (println "  read-once :rows returned:" (count (:rows ans340)) "rows," total-chars340 "chars, :next=" (:next ans340))
  (println "  live-read :sees :fits ->" (:fits fits340) "(TRUE even though 18.7 MB > 16,777,216!)"))

;; ============================================================================
;; ATTACK 8: live/told misses :stale transition; lanes/begin unvalidated :most
;; ============================================================================
(banner "ATTACK 8: live/told misses :stale transition & lanes/begin unvalidated bounds")
(let [q {:asks [:range :first :last] :asker owner :through [{:lane lid :part pa :at nil}] :past-what-is-not-shown false}
      s0 (live/begin q)
      p0 (live/pushed live/nothing-pushed {} :all)
      s1 (-> s0
             (update-in [:layers 0] live/checked {:point 0 :at 0 :stale false :sees :yes})
             (update-in [:layers 0] live/rows-pushed p0))
      ;; Now part becomes stale (:stale true) and a new check arrives with :stale true!
      s2 (update-in s1 [:layers 0] live/checked {:point 1 :at 0 :stale true :sees :yes})
      told-diff (live/told s1 s2)]
  (println "8a. live/whole s1 :not-whole ->" (:not-whole (live/whole s1)))
  (println "    live/whole s2 :not-whole ->" (:not-whole (live/whole s2)))
  (println "    live/told s1 s2          ->" told-diff "(NIL — live reader NEVER notified of :not-whole!)")

  ;; 8b: Unvalidated direct ask-a-lane question (falsifies H-report Rama-pitfalls #14)
  (let [st-neg (lanes/begin rules/editions-name lid {:ask :held :asker owner :holder owner :most -5})
        st-big (lanes/begin rules/editions-name lid {:ask :held :asker owner :holder owner :most 100000000})
        st-ref-big (lanes/begin rules/editions-name lid {:ask :refused :asker owner :most 100000000})]
    (println "8b. lanes/begin with :most -5 on :held -> wanted addresses:" (lanes/addresses st-neg) "answer:" (lanes/answer st-neg))
    (println "    lanes/begin with :most 100M on :held -> wanted addresses:" (lanes/addresses st-big))
    (println "    lanes/begin with :most 100M on :refused -> wanted addresses:" (lanes/addresses st-ref-big))))

;; ============================================================================
;; ATTACK 9: act-answer reads current :cap instead of :judged-at :base, & runs sight/sees needlessly
;; ============================================================================
(banner "ATTACK 9: act-answer reads current :cap (not judged-at) & runs sight/sees unnecessarily")
(let [base-voice (fn [a]
                   (hand/by-base-owner
                    (hand/voice hand/first-owner [:v (:pick a)] a hand/base-own hand/base-state)))
      cap1-bare (hand/act hand/first-owner hand/base :cap1 [:policy]
                          {:facts [{:softland.store/piece {:piece :cap :value {:counts :items-started :at-most 1}}}]})
      v1 (base-voice cap1-bare)
      cap1 (hand/by-base-owner (hand/stands cap1-bare hand/base-state (hand/item v1 0)))
      {b0 :record a-v1 :answer} (step-base base-rec v1)
      {b1 :record a-c1 :answer} (step-base b0 cap1)
      bp1 (mem/copy-whole-to b1)
      ;; p4 gets write on P (no see!), writes 1 row (taken), then writes 2nd row (REFUSED :limit under cap=1!)
      rec0 (assoc mem/empty-record :copy (:copy b1))
      gp4 (hand/act owner lid :gp4 P {:stands-on [own] :facts [(hand/given p4 own (hand/right P false true false))]})
      gp4-id (hand/item gp4 0)
      w1 (hand/act p4 lid :w1 P {:stands-on [gp4-id] :facts [(hand/row 1 :k "one")]})
      l-rec (hand/made-of rec0 lane-gate (map #(hand/stamped % {:base bp1}) (hand/her (:make L) gp4 w1)))
      refused-act (hand/act p4 lid :w2 P {:stands-on [gp4-id] :facts [(hand/row 2 :k "two")]})
      {l-rec2 :record ref-ans :answer} (seam/step l-rec lane-gate (hand/stamped (first (hand/her refused-act)) {:base bp1}))
      ;; Now base raises cap to 500 at bp2!
      cap500-bare (hand/act hand/first-owner hand/base :cap500 [:policy]
                            {:facts [{:softland.store/piece {:piece :cap :value {:counts :items-started :at-most 500}}}]})
      v2 (base-voice cap500-bare)
      cap500 (hand/by-base-owner (hand/stands cap500-bare hand/base-state (hand/item v2 0)))
      {b1b :record} (step-base b1 v2)
      {b2 :record a-c500 :answer} (step-base b1b cap500)
      l-rec3 (assoc l-rec2 :copy (:copy b2))
      act-ans (ask l-rec3 lid {:ask :act :asker p4 :act-id (hand/id-of refused-act)})]
  (println "9a. Base cap=1 taken:" a-v1 a-c1 "| Refused act verdict at bp1 (cap=1):" ref-ans "| cap=500 taken:" a-c500)
  (println "    Stored in $$ids:" (select-keys (mem/held l-rec3 lid (hand/id-of refused-act)) [:verdict :point :limit]))
  (println "    [:act id] after base raises cap to 500 ->" act-ans)
  ;; 9b: Count reads spent by [:act id] on unused sight/sees!
  (let [g-col (hand/act owner lid :g9b P {:stands-on [own] :facts [(hand/given p3 own (hand/right P true false true))]})
        gc (hand/item g-col 0)
        lp-act (hand/act p3 lid :lp9b P {:stands-on [gc] :facts [(hand/lent p3 gc (hand/right P true false true))]})
        lp (hand/item lp-act 0)
        sp (hand/act p3 lid :sp9b P {:stands-on [lp] :facts (vec (repeat 256 (hand/lent p4 lp (hand/right P true false false))))})
        ep (hand/act p3 lid :ep9b P {:stands-on [lp] :ends [lp]})
        l-rec4 (hand/made-of l-rec3 lane-gate (map #(hand/stamped % {:base (mem/copy-whole-to b2)}) (hand/her g-col lp-act sp ep)))
        reads-cnt (atom 0)
        st-final (loop [st (lanes/begin rules/editions-name lid {:ask :act :asker p4 :act-id (hand/id-of refused-act)})]
                   (let [w (:wanted st)]
                     (if (empty? w)
                       st
                       (do (swap! reads-cnt + (count w))
                           (recur (lanes/resume st (mapv #(#'lanes/read-one l-rec4 lid %) w)))))))]
    (println "9b. [:act id] on p4's own refused act with 256 dead lends spent" @reads-cnt "reads (on unused sight/sees!) ->" (some? (:act (lanes/answer st-final))))))

;; ============================================================================
;; ATTACK 10: query/check runs act/value-fault + normal-value on unbounded :asks before checking word
;; ============================================================================
(banner "ATTACK 10: query/check CPU/memory cost on large bogus :asks")
(let [big-asks (vec (range 500000))
      t0 (System/nanoTime)
      res (query/check {:asks big-asks :not-signed-in true :lane lid})
      ms (/ (- (System/nanoTime) t0) 1e6)]
  (println (format "query/check on 500,000-element bogus :asks took %.1f ms -> %s" ms (pr-str res))))

;; ============================================================================
;; VERIFY HELD CHECKS: D12 (run refusal), Law 29/35 (:exact no see), Law 37 (past-point needs current see)
;; ============================================================================
(banner "VERIFY HELD: D12 (:run refusal), Law 29/35 (:exact no see), Law 37 (revoked reader past-point)")
(let [;; D12: p3 lends to run3 (see-only), run3 attempts a write (REFUSED). p3 (root of lend, non-owner) must NOT see run3's refusal!
      g3 (hand/act owner lid :d12-g3 P {:stands-on [own] :facts [(hand/given p3 own (hand/right P true false true))]})
      g3-id (hand/item g3 0)
      l-run (hand/act p3 lid :d12-lrun P {:stands-on [g3-id] :facts [(hand/lent run3 g3-id (hand/right P true false false))]})
      l-run-id (hand/item l-run 0)
      run-ref (hand/act run3 lid :d12-w P {:stands-on [l-run-id] :facts [(hand/row 1 :k "nope")]})
      ;; Law 29/35: exact cover with :see true must NOT grant see of the part!
      target-act (hand/write L :d29-t P 1 :k "target")
      dig (softland.store.door.digest/content-hex target-act)
      g-exact (hand/act owner lid :d29-ex P {:stands-on [own] :facts [(hand/given p5 own {:covers [:exact pa dig] :see true :write true :give false})]})
      rec (run-lane base-L [g3 l-run run-ref target-act g-exact])
      ;; Law 37: p3 had see at at=1, then g3 is ended; p3 must NOT read past point at=1!
      rec-revoked (run-lane rec [(hand/act owner lid :d37-end P {:stands-on [own] :ends [g3-id]})])]
  (println "D12: run3 refusal read by run3:" (some? (:act (ask rec lid {:ask :act :asker run3 :act-id (hand/id-of run-ref)})))
           "| by owner:" (some? (:act (ask rec lid {:ask :act :asker owner :act-id (hand/id-of run-ref)})))
           "| by p3 (root of lend, MUST be false):" (some? (:act (ask rec lid {:ask :act :asker p3 :act-id (hand/id-of run-ref)})))
           "| [:refused run3] by p3:" (:refused (ask rec lid {:ask :refused :asker p3 :of run3 :most 10})))
  (println "Law 29/35: p5 with :exact :see cover -> :sees:" (ask rec lid {:ask :rows :asker p5 :part pa :from "[" :to "\\" :most 10 :chars 10000})
           "| [:sees p5 P] run entries:" (mem/last-n (mem/run-of rec lid [:sees p5 P]) 10))
  (println "Law 37: p3 BEFORE revoke at past point 1:" (:sees (ask rec lid {:ask :rows :asker p3 :part pa :from "[" :to "\\" :at 1 :most 10 :chars 10000}))
           "| AFTER revoke at past point 1:" (ask rec-revoked lid {:ask :rows :asker p3 :part pa :from "[" :to "\\" :at 1 :most 10 :chars 10000})))

(println "\nDONE rh3_attack_pure.clj")

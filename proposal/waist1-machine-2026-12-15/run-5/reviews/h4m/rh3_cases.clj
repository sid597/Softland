(ns rh3-cases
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


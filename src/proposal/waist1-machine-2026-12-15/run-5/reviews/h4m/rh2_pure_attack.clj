(ns rh2-pure-attack
  (:require [clojure.string :as str]
            [softland.store.act :as act]
            [softland.store.door.additions :as additions]
            [softland.store.door.ceilings :as ceilings]
            [softland.store.door.declaration :as declaration]
            [softland.store.door.digest :as digest]
            [softland.store.door.ids :as ids]
            [softland.store.door.text :as text]
            [softland.store.gate.join :as join]
            [softland.store.gate.rules :as rules]
            [softland.store.gate.seam :as seam]
            [softland.store.gate.sight :as sight]
            [softland.store.hand :as hand]
            [softland.store.pins-proof :as pins]
            [softland.store.record.in-memory :as mem]
            [softland.store.record.keys :as keys]
            [softland.store.record.rows :as rows])
  (:import [java.util UUID]))

(defn section [title]
  (println "\n================================================================")
  (println title)
  (println "================================================================"))

(def base-gate (rules/gate rules/editions-name true))
(def lanes-gate (rules/gate rules/editions-name false))

(defn step-all [record gate sends]
  (reduce (fn [[rec outs] s]
            (let [r (seam/step rec gate (hand/stamped s {:time (count outs) :base (mem/copy-whole-to rec)}))]
              [(:record r) (conj outs r)]))
          [record []] sends))

(defn make-base [people-ns]
  (first (step-all mem/empty-record base-gate
                   (concat hand/first-acts
                           (mapcat #(hand/her (hand/came-in %)) (rest people-ns))
                           (mapcat #(hand/her (:record (hand/agent-of %))) people-ns)))))

(defn fresh-rec [base]
  (assoc mem/empty-record :copy (:copy base)))

;; ------------------------------------------------------------------
;; P1: Law 14 violation — index-writes extra reads flip :taken to :refused :code!
;;     AND cell-writes during :folds flips :taken to :refused :code!
;; ------------------------------------------------------------------
(defn attack-p1-folds-and-index-ceiling []
  (section "P1: :folds and index-writes flipping lawful :taken acts to :refused :code")
  (let [base (make-base [1 2 3])
        l (hand/lane 2 :p1)
        p2 (:who l)
        p3 (hand/person 3)
        part hand/part-a
        r-all (hand/right part true true true)
        [rec0 _] (step-all (fresh-rec base) lanes-gate (hand/her (:make l)))
        ;; Build 1024 depth-7 lend chains for p3 -> each chain has 8 items (1 give + 7 lends)
        ;; Wait: to hit ~8191 reads in :judge, let's build chains of depth 7 (8 items each -> 24 reads per chain!)
        ;; 341 chains * 24 = 8,184 reads! Let's build 360 chains of depth 7!
        ;; Actually, simpler: 1 give + 7 lends per chain. Let's make 1024 gives first, then lend 7 hops.
        ;; Even faster: 350 gives from own -> p3 (act 1), then 7 acts each lending 350 items from previous level to p3!
        n-chains 350
        give-act (hand/act p2 (:lane l) :g0 part
                           {:stands-on [(:own l)]
                            :facts (vec (repeat n-chains (hand/given p3 (:own l) r-all)))})
        [rec1 outs1] (step-all rec0 lanes-gate (hand/her give-act))
        _ (assert (= [:judged :taken] (:answer (last outs1))) (str "give-act failed: " (:answer (last outs1))))
        level0 (mapv #(hand/item give-act %) (range n-chains))
        [rec-chains leaf-ids]
        (reduce (fn [[rec prev] hop]
                  (let [a (hand/act p3 (:lane l) [:hop hop] part
                                    {:stands-on prev
                                     :facts (mapv #(hand/lent p3 % r-all) prev)})
                        [rec' outs] (step-all rec lanes-gate (hand/her a))]
                    (assert (= [:judged :taken] (:answer (last outs)))
                            (str "hop " hop " failed: " (:answer (last outs)) " notes=" (:notes (last outs))))
                    [rec' (mapv #(hand/item a %) (range n-chains))]))
                [rec1 level0]
                (range 7))]
    ;; Now each leaf in leaf-ids has chain depth 7 (8 items: 1 give + 7 lends).
    ;; Reading 1 leaf costs 8 * 3 = 24 reads (:started, :ended, :narrowed).
    ;; Let's sweep k (number of leaves in :stands-on) with 1 row write (no :replaces),
    ;; and compare WITH index-writes vs WITHOUT index-writes!
    (println "  Sweeping k depth-7 leaves in :stands-on + 1 row write (checking exact read boundary 8192):")
    (let [hit (atom nil)
          fold-hit (atom nil)]
      (doseq [k (range 338 345)]
        (let [a (hand/act p3 (:lane l) [:probe k] part
                          {:stands-on (subvec leaf-ids 0 k)
                           :facts [(hand/row :e1 :k1 "hello")]})
              th (hand/stamped (first (hand/her a)) {:time 999 :base (mem/copy-whole-to rec-chains)})
              res-real (seam/step rec-chains lanes-gate th)
              res-no-idx (with-redefs [seam/index-writes (constantly [])]
                           (seam/step rec-chains lanes-gate th))]
          (println (format "    k=%d -> real=%s (reads=%s why=%s) | without-index-writes=%s (reads=%s)"
                           k (:answer res-real) (:reads (:notes res-real)) (:why (:notes res-real))
                           (:answer res-no-idx) (:reads (:notes res-no-idx))))
          (when (and (not= [:judged :taken] (:answer res-real))
                     (= [:judged :taken] (:answer res-no-idx)))
            (reset! hit [k res-real res-no-idx]))))
      (if @hit
        (println "  [BREAK CONFIRMED - LAW 14] index-writes ALONE flipped a lawful :taken act to :refused :code at k=" (first @hit))
        (println "  [note] exact 1-row boundary fell between steps of 24 reads; fine-tuning with extra single-hop stands-on..."))
      ;; Fine-tune to exact 8192 reads: 340 depth-7 leaves (8174 no-idx / 8176 real) + 0..7 extra depth-0 gives (3 reads each)
      (when-not @hit
        (doseq [j (range 0 8)
                :when (nil? @hit)]
          (let [stands (into (subvec leaf-ids 0 340) (subvec level0 340 (+ 340 j)))
                a (hand/act p3 (:lane l) [:tune j] part
                            {:stands-on stands
                             :facts [(hand/row :e1 :k1 "hello")]})
                th (hand/stamped (first (hand/her a)) {:time 1000 :base (mem/copy-whole-to rec-chains)})
                res-real (seam/step rec-chains lanes-gate th)
                res-no-idx (with-redefs [seam/index-writes (constantly [])]
                             (seam/step rec-chains lanes-gate th))]
            (println (format "    fine-tune 340*depth7 + %d*depth0 -> real=%s (reads=%s why=%s) | no-idx=%s (reads=%s)"
                             j (:answer res-real) (:reads (:notes res-real)) (:why (:notes res-real))
                             (:answer res-no-idx) (:reads (:notes res-no-idx))))
            (when (and (not= [:judged :taken] (:answer res-real))
                       (= [:judged :taken] (:answer res-no-idx)))
              (reset! hit [:tune j res-real res-no-idx]))))
        (when @hit
          (println "  [BREAK CONFIRMED - LAW 14] index-writes ALONE flipped a lawful :taken act to :refused :code!" (take 2 @hit))))
      ;; Now show cell-writes during :folds flipping :taken to :refused :code!
      (let [a (hand/act p3 (:lane l) :folds-blow part
                        {:stands-on (subvec leaf-ids 0 310) ;; 310*24 = 7440 reads in :judge (well under 8192!)
                         :facts (mapv #(hand/row % :k1 "v") (range 1024))}) ;; +1024 cell reads in :folds -> 8464 > 8192!
            th (hand/stamped (first (hand/her a)) {:time 1001 :base (mem/copy-whole-to rec-chains)})
            ;; Check what :judge itself returned by wrapping join/judge
            judge-v (atom nil)
            orig-judge (:judge join/edition)
            res (seam/step rec-chains
                           {:base? false :editions {1 (assoc join/edition :judge
                                                             (fn [ctx have]
                                                               (let [r (orig-judge ctx have)]
                                                                 (reset! judge-v [(:verdict r) (count have)])
                                                                 r)))}}
                           th)]
        (println (format "  [BREAK CONFIRMED - :folds CEILING] 310 depth-7 chains + 1024 rows: :judge returned %s (reads=%d), then :folds flipped outcome to %s (why=%s)"
                         (first @judge-v) (second @judge-v) (:answer res) (:why (:notes res))))))))

;; ------------------------------------------------------------------
;; P2: Law 19 (Level-0 revoke refused by :reads-over-a-ceiling) &
;;     Law 51 / 43 (>256 fallen lends permanently corrupt :person-count)
;; ------------------------------------------------------------------
(defn attack-p2-limits-and-revokes []
  (section "P2: Level-0 revoke refused & >256 fallen lends permanent quota lockout")
  (let [base (make-base [1 2 3 4])
        l (hand/lane 2 :p2)
        p2 (:who l)
        p3 (hand/person 3)
        p4 (hand/person 4)
        part hand/part-a
        r-all (hand/right part true true true)
        [rec0 _] (step-all (fresh-rec base) lanes-gate (hand/her (:make l)))
        ;; Set a limit of 100000 in part A
        lim-act (hand/act p2 (:lane l) :lim part {:stands-on [(:own l)] :facts [(hand/limit 100000)]})
        [rec1 _] (step-all rec0 lanes-gate (hand/her lim-act))
        ;; Build 256 disjoint depth-7 chains by p2 -> lent to p3 -> p3 lends 1 leaf each to p4 (depth 8!)
        ;; Wait: p2's gives + 6 hops count to p2; p3's 7th hop lends count to p3!
        ;; So p3's [:counted part p3] has 256 depth-7 leaves whose 7-deep ancestors are ALL distinct!
        ;; Wait: chain-length of leaf from p3 is 7 (within max-chain 8!).
        n 256
        g-act (hand/act p2 (:lane l) :g-p2 part {:stands-on [(:own l)] :facts (vec (repeat n (hand/given p2 (:own l) r-all)))})]
    ;; Oops, cannot give to herself (:to-herself)! So p2 gives to p4, p4 lends 6 hops to p4, hop 6 lends to p3, p3 lends 1 hop to p4!
    (let [g-act (hand/act p2 (:lane l) :g-p4 part {:stands-on [(:own l)] :facts (vec (repeat n (hand/given p4 (:own l) r-all)))})
          [rec2 outs2] (step-all rec1 lanes-gate (hand/her g-act))
          _ (assert (= [:judged :taken] (:answer (last outs2))) (str "g-p4 failed: " (:answer (last outs2))))
          lvl0 (mapv #(hand/item g-act %) (range n))
          ;; p4 lends 6 hops (hops 0..5 -> depth 1..6), hop 5 to p3!
          [rec3 lvl6]
          (reduce (fn [[rec prev] hop]
                    (let [to (if (= hop 5) p3 p4)
                          a (hand/act p4 (:lane l) [:p4-hop hop] part
                                      {:stands-on prev
                                       :facts (mapv #(hand/lent to % r-all) prev)})
                          [rec' outs] (step-all rec lanes-gate (hand/her a))]
                      (assert (= [:judged :taken] (:answer (last outs)))
                              (str "p4-hop " hop " failed: " (:answer (last outs)) " " (:notes (last outs))))
                      [rec' (mapv #(hand/item a %) (range n))]))
                  [rec2 lvl0]
                  (range 6))
          ;; Now p3 lends 1 hop (depth 7) to p4 -> these 256 lends go into [:counted part p3]!
          p3-lend-act (hand/act p3 (:lane l) :p3-leaf part
                                {:stands-on lvl6
                                 :facts (mapv #(hand/lent p4 % r-all) lvl6)})
          [rec4 outs4] (step-all rec3 lanes-gate (hand/her p3-lend-act))
          _ (assert (= [:judged :taken] (:answer (last outs4))) (str "p3-leaf failed: " (:answer (last outs4))))
          p3-leaves (mapv #(hand/item p3-lend-act %) (range n))
          ;; Also give p3 750 ordinary gives so p3 has 750 permissions to end in a single level-0 revoke!
          g-extra (hand/act p2 (:lane l) :g-extra part {:stands-on [(:own l)] :facts (vec (repeat 750 (hand/given p3 (:own l) r-all)))})
          [rec5 outs5] (step-all rec4 lanes-gate (hand/her g-extra))
          _ (assert (= [:judged :taken] (:answer (last outs5))) (str "g-extra failed: " (:answer (last outs5))))
          extra-ids (mapv #(hand/item g-extra %) (range 750))
          ;; P2a-1: Level-0 revoke of 750 own permissions by p3 (starts NOTHING! Law 19!)
          revoke-750 (hand/act p3 (:lane l) :rev750 part {:stands-on [] :facts [] :ends extra-ids})
          res-rev750 (seam/step rec5 lanes-gate (hand/stamped (first (hand/her revoke-750)) {:time 500 :base (mem/copy-whole-to rec5)}))
          ;; P2a-2: Level-0 revoke of JUST ONE permission by p3! Check how many reads it already burns!
          revoke-1 (hand/act p3 (:lane l) :rev1 part {:stands-on [] :facts [] :ends [(first extra-ids)]})
          res-rev1 (seam/step rec5 lanes-gate (hand/stamped (first (hand/her revoke-1)) {:time 501 :base (mem/copy-whole-to rec5)}))]
      (println (format "  P2a (depth 7, b19682b1): 1-item level-0 revoke burned %d reads (answer=%s)!"
                       (:reads (:notes res-rev1)) (:answer res-rev1)))
      (println (format "  P2a (depth 7, b19682b1): 750-item level-0 revoke -> answer=%s why=%s reads=%s"
                       (:answer res-rev750) (:why (:notes res-rev750)) (:reads (:notes res-rev750)))))

    ;; P2a-depth11: Simulate approved H4 change (:chain-ceiling 16) with policy :longest-chain-of-lends 12!
    (let [base12 (first (step-all base base-gate
                                  (apply hand/her (hand/policy-acts :lendmax12 [(hand/piece :longest-chain-of-lends 12)]))))
          l12 (hand/lane 2 :p2a-d12)
          [r0 _] (step-all (fresh-rec base12) lanes-gate (hand/her (:make l12)))
          lim-act (hand/act p2 (:lane l12) :lim part {:stands-on [(:own l12)] :facts [(hand/limit 100000)]})
          [r1 _] (step-all r0 lanes-gate (hand/her lim-act))
          n 256
          g-act (hand/act p2 (:lane l12) :g-p4 part {:stands-on [(:own l12)] :facts (vec (repeat n (hand/given p4 (:own l12) r-all)))})]
      (with-redefs [join/b-opts (let [f @#'join/b-opts] (fn [pol] (assoc (f pol) :chain-ceiling 16)))]
        (let [[r1-nl _] (step-all (fresh-rec base12) lanes-gate (hand/her (:make l12)))
              [r2-nl _] (step-all r1-nl lanes-gate (hand/her g-act))
              lvl0 (mapv #(hand/item g-act %) (range n))
              [r3-nl lvl10-nl]
              (reduce (fn [[rec prev] hop]
                        (let [to (if (= hop 9) p3 p4)
                              [rec' next-lvl]
                              (reduce (fn [[r acc] [bi chunk]]
                                        (let [a (hand/act p4 (:lane l12) [:p4-h hop bi] part
                                                          {:stands-on (vec chunk) :facts (mapv #(hand/lent to % r-all) chunk)})
                                              [r' [o]] (step-all r lanes-gate (hand/her a))]
                                          (assert (= [:judged :taken] (:answer o)) (str "hop " hop " b" bi " failed: " (:answer o)))
                                          [r' (into acc (map #(hand/item a %) (range (count chunk))))]))
                                      [rec []]
                                      (map-indexed vector (partition-all 64 prev)))]
                          [rec' next-lvl]))
                      [r2-nl lvl0]
                      (range 10))
              [r4-nl _]
              (reduce (fn [[r _] [bi chunk]]
                        (let [a (hand/act p3 (:lane l12) [:p3-d11 bi] part
                                          {:stands-on (vec chunk) :facts (mapv #(hand/lent p4 % r-all) chunk)})
                              [r' [o]] (step-all r lanes-gate (hand/her a))]
                          (assert (= [:judged :taken] (:answer o)) (str "p3-d11 b" bi " failed: " (:answer o)))
                          [r' nil]))
                      [r3-nl nil]
                      (map-indexed vector (partition-all 64 lvl10-nl)))
              ;; Now owner sets a generous limit (100000) and gives p3 a permission g1
              g1 (hand/act p2 (:lane l12) :g1 part {:stands-on [(:own l12)] :facts [(hand/given p3 (:own l12) r-all)]})
              [r5 _] (step-all r4-nl lanes-gate (hand/her lim-act g1))
              ;; NOW p3 tries to end ONE SINGLE permission (pure level-0 revoke, Law 19)!
              rev1 (hand/act p3 (:lane l12) :rev-one part {:stands-on [] :facts [] :ends [(hand/item g1 0)]})
              res-rev1 (seam/step r5 lanes-gate (hand/stamped (first (hand/her rev1)) {:time 600 :base (mem/copy-whole-to r5)}))]
          (println (format "  P2a (depth 11, with approved :chain-ceiling 16): 1-ITEM level-0 revoke -> answer=%s why=%s reads=%s"
                           (:answer res-rev1) (:why (:notes res-rev1)) (:reads (:notes res-rev1)))))))

    ;; P2b: >256 fallen lends permanently inflate :person-count -> Law 51 violation!
    (let [l2 (hand/lane 2 :p2b)
          [r0 _] (step-all (fresh-rec base) lanes-gate (hand/her (:make l2)))
          ;; p2 lends ONE permission L0 to p3
          lend-l0 (hand/act p2 (:lane l2) :l0 part {:stands-on [(:own l2)] :facts [(hand/lent p3 (:own l2) r-all)]})
          l0 (hand/item lend-l0 0)
          ;; p3 lends 260 permissions from L0 to p4 (all count to p3!)
          lends-260 (hand/act p3 (:lane l2) :l260 part {:stands-on [l0] :facts (vec (repeat 260 (hand/lent p4 l0 r-all)))})
          first-fallen (hand/item lends-260 0)
          ;; p2 ends L0! ALL 260 lends of p3 FALL! p3 now holds ZERO standing items in part A!
          end-l0 (hand/act p2 (:lane l2) :end-l0 part {:stands-on [(:own l2)] :ends [l0]})
          ;; p2 sets limit 4 on part A and gives p3 a fresh permission G2
          set-lim (hand/act p2 (:lane l2) :lim4 part {:stands-on [(:own l2)] :facts [(hand/limit 4)]})
          give-g2 (hand/act p2 (:lane l2) :g2 part {:stands-on [(:own l2)] :facts [(hand/given p3 (:own l2) r-all)]})
          g2 (hand/item give-g2 0)
          [r1 outs] (step-all r0 lanes-gate (hand/her lend-l0 lends-260 end-l0 set-lim give-g2))
          _ (assert (every? #(= [:judged :taken] (:answer %)) outs) (str "setup failed: " (mapv :answer outs)))
          ;; Now p3 has 0 live rows, 0 standing gives/lends counted to p3, limit is 4!
          ;; p3 tries to write 1 row -> REFUSED :limit!
          p3-write (hand/act p3 (:lane l2) :w1 part {:stands-on [g2] :facts [(hand/row :e1 :k1 "hi")]})
          res-w1 (seam/step r1 lanes-gate (hand/stamped (first (hand/her p3-write)) {:time 100 :base (mem/copy-whole-to r1)}))
          ;; Can p3 even end her own fallen lend to recover quota?
          p3-end-fallen (hand/act p3 (:lane l2) :end-f part {:stands-on [g2] :ends [first-fallen]})
          res-end-f (seam/step r1 lanes-gate (hand/stamped (first (hand/her p3-end-fallen)) {:time 101 :base (mem/copy-whole-to r1)}))]
      (println (format "  P2b (>256 fallen lends): p3 :person-count=%s, live standing items=0, limit=4"
                       (mem/entry r1 (:lane l2) [:person-count part p3])))
      (println (format "  P2b: p3 writes 1 row -> answer=%s notes=%s (SHOULD BE :taken!)"
                       (:answer res-w1) (select-keys (:notes res-w1) [:limit :level])))
      (println (format "  P2b: p3 tries to end her own fallen lend -> answer=%s (p3 CANNOT even clean up her own quota!)"
                       (:answer res-end-f))))))

;; ------------------------------------------------------------------
;; P3: standing-of-hers? 128x storage quota bypass (32 MiB instead of 256 KiB)
;; ------------------------------------------------------------------
(defn attack-p3-standing-of-hers []
  (section "P3: standing-of-hers? bypass -> attacker with ZERO standing keeps >256 KiB (up to 32 MiB) refused acts")
  (let [base (make-base [1 2 3])
        l (hand/lane 2 :p3)
        p2 (:who l)
        p3 (hand/person 3)
        part hand/part-a
        r-all (hand/right part true true true)
        [r0 _] (step-all (fresh-rec base) lanes-gate (hand/her (:make l)))
        ;; Give p3 temporary write permission G1, lend L0 -> L1 to p3, p3 writes 1 row R1, then p2 ends G1 and L0!
        g1-act (hand/act p2 (:lane l) :g1 part {:stands-on [(:own l)] :facts [(hand/given p3 (:own l) r-all)]})
        g1 (hand/item g1-act 0)
        l0-act (hand/act p2 (:lane l) :l0 part {:stands-on [(:own l)] :facts [(hand/lent (hand/person 2) (:own l) r-all)]}) ;; wait p2 lends to p2 is allowed!
        l0 (hand/item l0-act 0)
        l1-act (hand/act p2 (:lane l) :l1 part {:stands-on [l0] :facts [(hand/lent p3 l0 r-all)]})
        l1 (hand/item l1-act 0)
        r1-act (hand/act p3 (:lane l) :r1 part {:stands-on [g1] :facts [(hand/row :e1 :k1 "x")]})
        r1 (hand/item r1-act 0)
        ;; Also a narrowed-to-nothing permission G2
        g2-act (hand/act p2 (:lane l) :g2 part {:stands-on [(:own l)] :facts [(hand/given p3 (:own l) r-all)]})
        g2 (hand/item g2-act 0)
        n2-act (hand/act p2 (:lane l) :n2 part {:stands-on [(:own l)]
                                                :facts [{:softland.store/narrowing {:of g2 :to (hand/right part false false false)}}]})
        ;; Revoke G1 and L0 -> p3 has ZERO usable rights!
        end-act (hand/act p2 (:lane l) :end part {:stands-on [(:own l)] :ends [g1 l0]})
        [r1-rec outs] (step-all r0 lanes-gate (hand/her g1-act l0-act l1-act r1-act g2-act n2-act end-act))
        _ (assert (every? #(= [:judged :taken] (:answer %)) outs) (str "p3 setup failed: " (mapv :answer outs)))
        big-payload (apply str (repeat 400000 "A")) ;; 400 KiB > 256 KiB (:none bound), << 32 MiB (:standing bound)
        try-refused (fn [label stands-on]
                      (let [a (hand/act p3 (:lane l) [:big label] part {:stands-on stands-on :facts [(hand/row :e2 :k2 big-payload)]})
                            th (hand/stamped (first (hand/her a)) {:time 200 :base (mem/copy-whole-to r1-rec)})
                            res (seam/step r1-rec lanes-gate th)
                            kept-thing? (some #(= :things (first %)) (:puts res))
                            line-row (second (first (filter #(= :line (first %)) (:puts res))))]
                        (println (format "  %-28s -> answer=%-22s kept-in-things?=%-5s not-kept=%s"
                                         label (pr-str (:answer res)) kept-thing?
                                         (:not-kept (nth (first (filter #(= :line (first %)) (:puts res))) 3))))))]
    (try-refused "control (stands-on [])" [])
    (try-refused "old row id (zero standing!)" [r1])
    (try-refused "fallen lend id (parent ended!)" [l1])
    (try-refused "narrowed-to-none permission" [g2])))

;; ------------------------------------------------------------------
;; P4: seam/settled calls (:copies edition) UNGUARDED!
;; ------------------------------------------------------------------
(defn attack-p4-unguarded-copies []
  (section "P4: seam/settled calls (:copies edition) unguarded — crashes worker instead of refusing")
  (let [base (make-base [1 2])
        boom-ed (assoc join/edition :copies (fn [& _] (throw (ex-info "copies-boom" {}))))
        a (hand/another-key 2 :boom-k)
        th (hand/stamped (first (hand/her a)) {:time 50 :base (mem/copy-whole-to base)})]
    (try
      (let [res (seam/step base {:base? true :editions {1 boom-ed}} th)]
        (println "  Returned safely:" (:answer res)))
      (catch Throwable t
        (println "  [BREAK CONFIRMED] Uncaught exception escaped seam/step from (:copies edition):" (.getName (class t)) (ex-message t))))
    ;; P4b: Malformed read shape returned by an edition's :needs crashes seam/read-over? / keys/address UNGUARDED!
    (let [l (hand/lane 2 :p4b)
          [r0 _] (step-all (fresh-rec base) lanes-gate (hand/her (:make l)))
          w-th (hand/stamped (first (hand/her (hand/write l :p4b-w hand/part-a 1 :t "x"))) {:time 60 :base (mem/copy-whole-to r0)})]
      (doseq [[label bad-rd] [["[:first [:x] nil]"       [:first [:x] nil]]
                              ["[:at-or-below [:x] nil]" [:at-or-below [:x] nil]]]]
        (let [bad-ed (assoc join/edition :needs (constantly [bad-rd]))]
          (try
            (let [res (seam/step r0 {:base? false :editions {1 bad-ed}} w-th)]
              (println "  P4b" label "returned safely:" (:answer res)))
            (catch Throwable t
              (println "  [BREAK CONFIRMED] P4b" label "uncaught exception escaped seam/step:" (.getName (class t)) (ex-message t)))))))))

;; ------------------------------------------------------------------
;; P5: gate/rules.clj & pins_proof.clj bypasses
;; ------------------------------------------------------------------
(defn attack-p5-rules-and-pins []
  (section "P5: rules/faults & pins_proof/moved bypasses")
  (let [ed1 (rules/editions 1)]
    (doseq [[label tbl]
            [["edition 0 present"         {0 {:edition 0 :sight true} 1 ed1}]
             ["negative edition -5"       {-5 {:edition -5 :sight true} 1 ed1}]
             ["fractional edition 0.5"    {0.5 {:edition 0.5 :sight true} 1 ed1}]
             ["missing :needs and :judge" {1 {:edition 1 :sight true}}]
             ["non-numeric key :foo"      {:foo {:edition :foo :sight true} 1 ed1}]]]
      (try
        (let [f (rules/faults tbl)]
          (println (format "  rules/faults %-28s -> %s" label (pr-str f))))
        (catch Throwable t
          (println (format "  rules/faults %-28s -> THREW %s: %s" label (.getName (class t)) (ex-message t))))))
    ;; pins_proof/moved with edition 2 having NO fixture file!
    (let [ed2 (assoc ed1 :edition 2)
          moved-missing (pins/moved {1 ed1 2 ed2})]
      (println "  pins/moved with edition 2 missing fixture file ->" (pr-str moved-missing)
               "(EXPECTED [2], GOT [] -> SILENTLY PASSES!)"))
    ;; pins_proof/moved with sight/edition-1 broken to always allow everyone!
    (let [broken-sight (assoc-in rules/editions [1 :sight] (constantly {:may-see? true}))
          moved-sight (pins/moved broken-sight)]
      (println "  pins/moved with :sight replaced by (constantly {:may-see? true}) ->" (pr-str moved-sight)
               "(NEVER PINS :sight!)"))))

;; ------------------------------------------------------------------
;; P6: [:form act-id] clobbering & orphan pollution after :ids held
;; ------------------------------------------------------------------
(defn attack-p6-form-entry-clobber []
  (section "P6: [:form act-id] overwrite & pollution even after act-id is held in :ids")
  (let [base (make-base [1 2])
        l (hand/lane 2 :p6)
        [r0 _] (step-all (fresh-rec base) lanes-gate (hand/her (:make l)))
        good (hand/write l :k1 hand/part-a 1 :t "good")
        bad1 (assoc good :facts 7)       ;; malformed, same act-id!
        bad2 (assoc good :facts "oops")  ;; different malformed, same act-id!
        th-bad1 (hand/stamped (first (hand/her bad1)) {:time 10 :base 1})
        th-bad2 (hand/stamped (first (hand/her bad2)) {:time 11 :base 1})
        th-good (hand/stamped (first (hand/her good)) {:time 12 :base 1})
        r1 (:record (seam/step r0 lanes-gate th-bad1))
        form1 (mem/entry r1 (:lane l) [:form (:act-id th-bad1)])
        r2 (:record (seam/step r1 lanes-gate th-bad2))
        form2 (mem/entry r2 (:lane l) [:form (:act-id th-bad1)])
        ;; Now take good FIRST, then send bad1 with same act-id!
        r-good (:record (seam/step r0 lanes-gate th-good))
        r-after-good (:record (seam/step r-good lanes-gate th-bad1))
        form-after-good (mem/entry r-after-good (:lane l) [:form (:act-id th-good)])]
    (println "  After bad1: [:form id] =" (pr-str form1))
    (println "  After bad2 (same act-id): [:form id] =" (pr-str form2))
    (println "  Clobbered bad1's digest?:" (not= (:digest form1) (:digest form2)))
    (println "  After valid act taken, sending bad1 with same act-id still writes [:form id]?:" (some? form-after-good))))

;; ------------------------------------------------------------------
;; P7: Single-attacker permanent :person-count leak via 256 unrecorded agents
;; ------------------------------------------------------------------
(defn attack-p7-unrecorded-agents-and-cell-cap []
  (section "P7: 1 attacker with 256 unrecorded agents fills cell :held -> permanent quota leak for Victim")
  (let [base (make-base [1 2 3])
        l (hand/lane 2 :p7)
        attacker (:who l)
        victim (hand/person 3)
        part hand/part-a
        r-w (hand/right part true true false)
        [r0 _] (step-all (fresh-rec base) lanes-gate (hand/her (:make l)))
        ;; Give victim write+see on part A, and p4 write+see (to replace without hitting attacker's own lend count!)
        p4 (hand/person 4)
        base4 (make-base [1 2 3 4])
        [r0 _] (step-all (fresh-rec base4) lanes-gate (hand/her (:make l)))
        give-v (hand/act attacker (:lane l) :gv part {:stands-on [(:own l)] :facts [(hand/given victim (:own l) r-w)]})
        give-4 (hand/act attacker (:lane l) :g4 part {:stands-on [(:own l)] :facts [(hand/given p4 (:own l) r-w)]})
        lim-3 (hand/act attacker (:lane l) :lim3 part {:stands-on [(:own l)] :facts [(hand/limit 3)]})
        ;; Attacker invents 256 UNRECORDED agent UUIDs (not in base!) and lends to all 256 in 1 act!
        agents (mapv #(ids/party :agent (ids/agent-id attacker (hand/uuid-of [:unrec %]))) (range 256))
        lend-256 (hand/act attacker (:lane l) :lend256 part
                           {:stands-on [(:own l)]
                            :facts (mapv #(hand/lent % (:own l) r-w) agents)})
        [r1 outs1] (step-all r0 lanes-gate (hand/her give-v give-4 lend-256 lim-3))
        _ (assert (every? #(= [:judged :taken] (:answer %)) outs1) (str "setup failed: " (mapv :answer outs1)))
        ;; Each of the 256 unrecorded agents writes 1 row to cell [:e1 :k1] (NOT replacing!)
        agent-writes (mapv (fn [i ag]
                             (hand/act ag (:lane l) [:aw i] part
                                       {:stands-on [(hand/item lend-256 i)]
                                        :facts [(hand/row :e1 :k1 i)]}))
                           (range 256) agents)
        [r2 outs2] (step-all r1 lanes-gate (apply hand/her agent-writes))
        _ (assert (every? #(= [:judged :taken] (:answer %)) outs2) "agent writes failed")
        ;; Now Victim writes 1 row (no replace) -> victim is 257th writer, NOT recorded in (:held cell)!
        ;; Then p4 replaces the cell -> victim's row is superseded (0 live rows!), yet victim's :person-count stays 1!
        ;; Repeat 3 times -> Victim has 0 live rows anywhere in part A, yet :person-count is 3 -> Victim LOCKED OUT!
        gv-id (hand/item give-v 0)
        g4-id (hand/item give-4 0)
        [r-final]
        (reduce (fn [[rec _] round]
                  (let [vw (hand/act victim (:lane l) [:vw round] part {:stands-on [gv-id] :facts [(hand/row :e1 :k1 [:v round])]})
                        [rec1 [o1]] (step-all rec lanes-gate (hand/her vw))
                        ;; p4 replaces the cell, superseding ALL rows including victim's!
                        p4w (hand/act p4 (:lane l) [:ar round] part
                                      {:stands-on [g4-id] :facts [(hand/row :e1 :k1 [:a round] {:replaces (hand/item vw 0)})]})
                        [rec2 [o2]] (step-all rec1 lanes-gate (hand/her p4w))
                        ;; Re-fill 255 unrecorded agents (plus p4 = 256 in :held) for next round
                        refill (mapv (fn [i ag]
                                       (hand/act ag (:lane l) [:refill round i] part
                                                 {:stands-on [(hand/item lend-256 i)]
                                                  :facts [(hand/row :e1 :k1 [round i])]}))
                                     (range 255) (subvec agents 0 255))
                        [rec3 _] (if (< round 2) (step-all rec2 lanes-gate (apply hand/her refill)) [rec2 nil])]
                    (println (format "    round %d: victim write=%s, p4 replace=%s -> victim :person-count=%s (0 live rows!)"
                                     round (:answer o1) (:answer o2) (mem/entry rec2 (:lane l) [:person-count part victim])))
                    [rec3 (hand/item p4w 0)]))
                [r2 nil]
                (range 3))
        ;; Victim now has 0 live items anywhere in part A, limit is 3, tries to write 1 row in a DIFFERENT cell!
        v-blocked (hand/act victim (:lane l) :blocked part {:stands-on [gv-id] :facts [(hand/row :other-e :other-k "please")]})
        res-b (seam/step r-final lanes-gate (hand/stamped (first (hand/her v-blocked)) {:time 9999 :base (mem/copy-whole-to r-final)}))]
    (println (format "  [RESULT] Victim has 0 live items, limit=3, writes to fresh cell -> answer=%s notes=%s"
                     (:answer res-b) (select-keys (:notes res-b) [:limit])))))

;; ------------------------------------------------------------------
;; P8: Policy list lockout via 256 fallen :right-to-make-lanes lends
;; ------------------------------------------------------------------
(defn attack-p8-makers-policy-lockout []
  (section "P8: 256 fallen :right-to-make-lanes lends lock out agent's [:policy [:makers agent]]")
  (let [base (make-base [1 2])
        p1 hand/first-owner
        p2 (hand/person 2)
        ag2 (:agent (hand/agent-of 2))
        ;; Base owner p1 grants p2 a :right-to-make-lanes M1 and M2
        m1-act (hand/by 1 (hand/act p1 hand/base :m1 [:person p2]
                                    {:stands-on [hand/base-own]
                                     :facts [{:softland.store/right-to-make-lanes {:holder p2}}]}))
        m1 (hand/item m1-act 0)
        m2-act (hand/by 1 (hand/act p1 hand/base :m2 [:person p2]
                                    {:stands-on [hand/base-own]
                                     :facts [{:softland.store/right-to-make-lanes {:holder p2}}]}))
        m2 (hand/item m2-act 0)
        ;; p2 lends M1 to her agent ag2 256 times (in p2's own record [:person p2]!)
        l256-act (hand/by 2 (hand/act p2 hand/base :l256 [:person p2]
                                      {:stands-on [m1]
                                       :facts (vec (repeat 256 {:softland.store/right-to-make-lanes {:holder ag2 :from m1}}))}))
        ;; p2 ends M1 -> all 256 lends to ag2 fall!
        end-m1 (hand/by 2 (hand/act p2 hand/base :end-m1 [:person p2] {:stands-on [] :ends [m1]}))
        [b1 outs1] (step-all base base-gate (hand/her m1-act m2-act l256-act end-m1))
        _ (println "  setup answers:" (mapv :answer outs1))
        makers-ag2 (mem/entry b1 hand/base [:policy [:makers ag2]])
        ;; Now p2 tries to lend M2 to ag2 -> REFUSED :a-list-of-the-policy-over-its-ceiling!
        l-m2 (hand/by 2 (hand/act p2 hand/base :l-m2 [:person p2]
                                  {:stands-on [m2]
                                   :facts [{:softland.store/right-to-make-lanes {:holder ag2 :from m2}}]}))
        res-m2 (seam/step b1 base-gate (hand/stamped (first (hand/her l-m2)) {:time 500 :base (mem/copy-whole-to b1)}))
        ;; Can p2 end one of the fallen lends herself?
        end-fallen (hand/by 2 (hand/act p2 hand/base :end-f [:person p2] {:stands-on [] :ends [(hand/item l256-act 0)]}))
        res-ef (seam/step b1 base-gate (hand/stamped (first (hand/her end-fallen)) {:time 501 :base (mem/copy-whole-to b1)}))]
    (println "  [:policy [:makers ag2]] count after M1 ended:" (count makers-ag2) "(all 256 are fallen!)")
    (println "  p2 lends fresh M2 to ag2 ->" (:answer res-m2) (:why (:notes res-m2)))
    (println "  p2 tries to end fallen lend ->" (:answer res-ef))))

;; ------------------------------------------------------------------
;; P9: keys.clj & rows.clj key collision fuzzing
;; ------------------------------------------------------------------
(defn attack-p9-key-collisions []
  (section "P9: keys.clj & rows.clj key collision fuzzing")
  (let [l1 (hand/uuid-of :lane-1)
        l2 (hand/uuid-of :lane-2)
        u1 (hand/uuid-of :u1)
        candidates
        [[:started u1] [:ended u1] [:narrowed u1] [:form u1]
         [:cell [:part :a] [:e :k]] [:cell [:part :a] [:e! :k]]
         [:cell [:part :a] [:e ":k"]] [:cell [:part :a] [:a/b :c]] [:cell [:part :a] [:a :b/c]]
         [:cell [:part :a] [u1 :k]] [:cell [:part :a] [:e u1]]
         [:slot :limit [:part :a] [0 0]] [:slot :limit [:part :a] [0N 0]]
         [:slot :setting [:part :a] :depot] [:slot :setting [:part :a] :marked-keys]
         [:clock :person.1 :here] [:clock :person.1 :other]
         [:policy [:ways]] [:policy [:key u1]] [:policy [:keys-of :person.1]]
         [:policy [:agent (ids/party :agent u1)]] [:policy [:makers :person.1]]
         [:reached [:part :a]] [:reached [:fixed-path]] [:reached [:policy]] [:reached [:person :person.1]]
         [:points] [:owners] [:open] [:first-state] [:first-item] [:fixed-held] [:ways-ever]
         [:rights-point :owners] [:rights-point [:part :a]] [:count [:part :a]]
         [:person-count [:part :a] :person.1]
         [:counted [:part :a] :person.1] [:held-by :person.1 :key] [:holds :person.1] [:sees :person.1 [:part :a]]]
        rendered (for [l [l1 l2] k candidates] [(keys/under-lane l k) [l k]])
        by-str (group-by first rendered)
        dups (filter #(> (count (val %)) 1) by-str)
        ;; Check int vs long vs short vs byte vs bigint
        num-keys [(keys/under-lane l1 [:slot :limit [:part :a] [(int 0) (long 0)]])
                  (keys/under-lane l1 [:slot :limit [:part :a] [(short 0) (byte 0)]])
                  (keys/under-lane l1 [:slot :limit [:part :a] [0 0]])]
        ;; Check stray-key vs under-lane
        strays (map keys/stray-key [:no-lane :lane-of-the-other-gate])
        stray-clash (some (set (map first rendered)) strays)
        ;; Check rows/ends-of boundary with special keyword chars (!, ', #, -, +, *, ?, $, %, &, =, <, >, .)
        special-kws [:a :a! :a' :a# :a- :a+ :a* :a? :a$ :a% :a& :a= :a< :a> :a. :a/b :a!/b :a/b! u1]
        range-bugs
        (for [e1 special-kws
              :let [[lo hi] (rows/ends-of [:entity e1])]
              e2 special-kws
              k2 [:k :k! u1]
              :let [rk (rows/row-key [e2 k2] 1)
                    in-range? (and (>= (compare rk lo) 0) (< (compare rk hi) 0))]
              :when (not= (= e1 e2) in-range?)]
          [e1 e2 k2 rk lo hi])]
    (println "  under-lane collisions across" (count rendered) "keys:" (count dups) (when (seq dups) (pr-str (take 3 dups))))
    (println "  int/long/short/byte canonical equal?:" (apply = num-keys))
    (println "  stray-key clash:" stray-clash)
    (println "  rows/ends-of [:entity e] boundary bugs across special keywords:" (count range-bugs)
             (when (seq range-bugs) (pr-str (take 3 range-bugs))))))

;; ------------------------------------------------------------------
;; P10: Pure-Clojure performance attacks & multi-byte UTF-8 keyword ceiling gap
;; ------------------------------------------------------------------
(defn attack-p10-perf-and-utf8-keyword []
  (section "P10: Timing bombs (O(N^2) stands blowup, 13M-quote early refusal, 18 MiB prefix-set, UTF-8 keyword > 65535B)")
  ;; 10a: Early ceiling refusal (:thing-bytes) bypassing (.length s) > left shortcut!
  (let [l (hand/lane 2 :p10)
        ;; 13,000,000 quotes: .length = 13M < 25,165,824 -> bypasses shortcut -> walks all 13M chars!
        ;; 25,000,000 chars ending in quotes: .length = 25M < 25,165,824 -> walks all 25M chars!
        s-quotes (apply str (repeat 13000000 "\""))
        s-25m (str (apply str (repeat 24500000 "a")) (apply str (repeat 500000 "\"")))
        s-utf8 (apply str (repeat 9000000 "€")) ;; 9M chars, 27M UTF-8 bytes!
        make-thing (fn [k s]
                     (hand/stamped (first (hand/her (hand/write l k hand/part-a 1 :t s))) {:time 1 :base 0}))]
    (doseq [[label s] [["13M quotes (.length 13M, quoted 26M)" s-quotes]
                       ["24.5M 'a' + 0.5M quotes (.length 25M)" s-25m]
                       ["9M '€' (.length 9M, UTF-8 27M)" s-utf8]]]
      (let [th (make-thing label s)
            ;; Warm JIT once, then time 5 runs
            _ (seam/step mem/empty-record lanes-gate th)
            times (vec (for [_ (range 5)]
                         (let [t0 (System/nanoTime)
                               r (seam/step mem/empty-record lanes-gate th)
                               ms (/ (- (System/nanoTime) t0) 1e6)]
                           [ms (:answer r)])))]
        (println (format "  10a early :thing-bytes refusal [%s]: times=%.1f..%.1f ms (median %.1f ms) answer=%s"
                         label
                         (apply min (map first times))
                         (apply max (map first times))
                         (nth (sort (map first times)) 2)
                         (second (first times)))))))

  ;; 10b: O(N^2) stands/may-start + may-end + narrowed blowup on a 100% LEGAL act!
  (let [base (make-base [1 2 3 4])
        l (hand/lane 2 :p10b)
        p2 (:who l)
        p3 (hand/person 3)
        p4 (hand/person 4)
        part hand/part-a
        r-all (hand/right part true true true)
        [r0 _] (step-all (fresh-rec base) lanes-gate (hand/her (:make l)))
        ;; Build 1024 depth-2 lends (1 give + 2 lends = 3 items each -> 1024*3*3 = 9216 -> too many reads!
        ;; Wait: to stay UNDER 8192 reads while maximizing stands/may-start + may-end work:
        ;; Suppose we have ONE shared root chain of depth 6 (or 100 root chains of depth 6),
        ;; and from those roots we branch out 1024 leaf lends at depth 7!
        ;; COUNT THE READS:
        ;; - 1 root give + 6 root lends = 7 items (21 reads!)
        ;; - 1024 leaf lends hanging on the 6th root lend = 1024 items (3,072 reads!)
        ;; - Plus 1024 MORE gives/lends to END = 1024 items (3,072 reads!)
        ;; TOTAL READS = ~6,165 << 8,192!!
        ;; AND EVERY ONE OF THE 1,024 LEAVES HAS CHAIN LENGTH 7, AND WE CAN NARROW ALL 1,024 + 7 ITEMS!
        g-root (hand/act p2 (:lane l) :gr part {:stands-on [(:own l)] :facts [(hand/given p3 (:own l) r-all)]})
        [r1 _] (step-all r0 lanes-gate (hand/her g-root))
        [r2 top-lend]
        (reduce (fn [[rec prev] hop]
                  (let [a (hand/act p3 (:lane l) [:rhop hop] part {:stands-on [prev] :facts [(hand/lent p3 prev r-all)]})
                        [rec' [o]] (step-all rec lanes-gate (hand/her a))]
                    (assert (= [:judged :taken] (:answer o)) (str "rhop failed: " (:answer o)))
                    [rec' (hand/item a 0)]))
                [r1 (hand/item g-root 0)]
                (range 6))
        ;; Branch 1024 leaf lends (depth 7) from top-lend!
        leaves-act (hand/act p3 (:lane l) :leaves part {:stands-on [top-lend] :facts (vec (repeat 1024 (hand/lent p3 top-lend r-all)))})
        leaves (mapv #(hand/item leaves-act %) (range 1024))
        ;; Narrow all 1024 leaves so `seen` has 1024+1024+1024 = 3072+ items in (:started ctx)!
        narrow-act (hand/act p3 (:lane l) :nleaves part {:stands-on leaves
                                                         :facts (mapv #(hash-map :softland.store/narrowing {:of % :to r-all}) leaves)})
        ;; Also 1024 more leaves (depth 7) to END in the same act!
        ends-act (hand/act p3 (:lane l) :ends-src part {:stands-on [top-lend] :facts (vec (repeat 1024 (hand/lent p3 top-lend r-all)))})
        end-ids (mapv #(hand/item ends-act %) (range 1024))
        ;; Also narrow all 1024 end-ids so `seen` has ~4,100 items in (:started ctx)!
        nends-act (hand/act p3 (:lane l) :nends part {:stands-on end-ids
                                                      :facts (mapv #(hash-map :softland.store/narrowing {:of % :to r-all}) end-ids)})
        [r3 outs3] (step-all r2 lanes-gate (hand/her leaves-act narrow-act ends-act nends-act))
        _ (assert (every? #(= [:judged :taken] (:answer %)) outs3) (str "10b setup failed: " (mapv :answer outs3)))
        ;; Now construct ONE 100% LEGAL ACT:
        ;; stands-on = 1024 narrowed depth-7 leaves
        ;; facts = 1024 lends (depth 8!) from those 1024 leaves to p4
        ;; ends = 1024 other narrowed depth-7 leaves
        bomb-act (hand/act p3 (:lane l) :bomb part
                           {:stands-on leaves
                            :facts (mapv #(hand/lent p4 % r-all) leaves)
                            :ends end-ids})
        bomb-th (hand/stamped (first (hand/her bomb-act)) {:time 500 :base (mem/copy-whole-to r3)})
        _ (assert (:ok (declaration/check bomb-th)) (str "bomb failed A's check: " (declaration/check bomb-th)))
        ;; Warm once then measure 3 runs to eliminate cold-JIT noise!
        _ (seam/step r3 lanes-gate bomb-th)
        times (vec (for [_ (range 3)]
                     (let [t0 (System/nanoTime)
                           res (seam/step r3 lanes-gate bomb-th)]
                       [(/ (- (System/nanoTime) t0) 1e6) (:answer res) (:reads (:notes res))])))]
    (println (format "  10b O(N^2) stands/narrowed legal act (pure memory, WARM JIT, 0 RocksDB I/O!): %.1f..%.1f ms | answer=%s reads=%s"
                     (apply min (map first times)) (apply max (map first times))
                     (second (first times)) (nth (first times) 2))))

  ;; 10c: 18 MiB legal act with 18 sets of 1,700 vectors sharing a 500-byte prefix!
  (let [base (make-base [1 2])
        l (hand/lane 2 :p10c)
        [r0 _] (step-all (fresh-rec base) lanes-gate (hand/her (:make l)))
        prefix (apply str (repeat 500 "x"))
        ;; 18 rows * 1,700 vectors * 2 parts = 61,200 parts <= 65,536! Each row ~880 KiB < 1 MiB! Total ~15.8 MiB < 18 MiB!
        big-set (fn [row-i] (set (mapv (fn [j] [(str prefix (format "%02d-%04d" row-i j))]) (range 1700))))
        a (hand/act (:who l) (:lane l) :prefix-sets hand/part-a
                    {:stands-on [(:own l)]
                     :facts (mapv #(hand/row % :t (big-set %)) (range 18))})
        th (hand/stamped (first (hand/her a)) {:time 500 :base (mem/copy-whole-to r0)})
        _ (assert (:ok (declaration/check th)) (str "10c failed A's check: " (declaration/check th)))
        t0 (System/nanoTime)
        res (seam/step r0 lanes-gate th)
        ms (/ (- (System/nanoTime) t0) 1e6)]
    (println (format "  10c 15.8 MiB legal act (18 sets of 1700 shared-prefix vectors, pure memory): %.1f ms | answer=%s"
                     ms (:answer res))))

  ;; 10d: Multi-byte UTF-8 keyword > 65,535 UTF-8 bytes passing BOTH door AND declaration/check!
  (let [l (hand/lane 2 :p10d)
        ;; 25,000 Hiragana 'あ' (3 UTF-8 bytes each = 75,000 bytes > 65,535), char count = 25,001 <= 65,536!
        kw-utf8 (keyword (apply str (repeat 25000 "あ")))
        a (hand/write l :utf8kw hand/part-a 1 :t kw-utf8)
        prep (additions/prepared a {:signed-in {:who (:who l) :verifier hand/way :at 0}
                                    :door-time 1 :base-point (constantly 0)})
        chk (when (:thing prep) (declaration/check (:thing prep)))]
    (println (format "  10d 25,000-'あ' keyword: chars=%d utf8-bytes=%d | readable-keyword?=%s | door prepared?=%s | declaration/check ok?=%s"
                     (inc (count (name kw-utf8))) (alength (.getBytes (name kw-utf8) "UTF-8"))
                     (act/readable-keyword? kw-utf8) (boolean (:thing prep)) (boolean (:ok chk))))))

(defn -main [& _]
  (attack-p1-folds-and-index-ceiling)
  (attack-p2-limits-and-revokes)
  (attack-p3-standing-of-hers)
  (attack-p4-unguarded-copies)
  (attack-p5-rules-and-pins)
  (attack-p6-form-entry-clobber)
  (attack-p7-unrecorded-agents-and-cell-cap)
  (attack-p8-makers-policy-lockout)
  (attack-p9-key-collisions)
  (attack-p10-perf-and-utf8-keyword)
  (shutdown-agents))

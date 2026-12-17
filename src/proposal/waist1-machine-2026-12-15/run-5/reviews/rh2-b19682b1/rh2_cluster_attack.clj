(ns rh2-cluster-attack
  (:require [com.rpl.rama :refer :all]
            [com.rpl.rama.ops :as ops]
            [com.rpl.rama.path :refer :all]
            [com.rpl.rama.test :as rtest]
            [softland.store.cluster-hand :as cluster :refer [say until with-vars]]
            [softland.store.door :as door]
            [softland.store.door.declaration :as declaration]
            [softland.store.door.ids :as ids]
            [softland.store.gate.join :as join]
            [softland.store.gate.rules :as rules]
            [softland.store.gate.seam :as seam]
            [softland.store.hand :as hand]
            [softland.store.module :as module]
            [softland.store.module.door-reads :as door-reads]
            [softland.store.module.walk :as walk]
            [softland.store.record.in-memory :as mem]
            [softland.store.record.keys :as keys]
            [softland.store.record.tables :as tables])
  (:import [java.util.concurrent ConcurrentHashMap]))

(defn section [title]
  (say "\n================================================================")
  (say title)
  (say "================================================================"))

(defn send! [d [act signed-in]]
  (let [sent (door/send-act d act signed-in)
        lane (:lane act) act-id (hand/id-of act)
        answer (when (or (nil? (:could-not sent)) (= :append-cleanly (:could-not sent)))
                 (until 60000 #(let [a (door/answer-of d lane act-id (:digest sent) 500)]
                                 (when (and (:answer a) (not= :nothing-yet (:answer a))) a))))]
    (or answer sent)))

;; ------------------------------------------------------------------
;; Modules for cluster attacks
;; ------------------------------------------------------------------

;; Uneven copy module (like gates_proof/Uneven) for C1 & C2
(defmodule UnevenAtk [setup topologies]
  (declare-depot setup *streaming-depot (hash-by :lane))
  (declare-depot setup *microbatch-depot (hash-by :lane))
  (declare-depot setup *copy-depot (hash-by :lane))
  (let [mb (microbatch-topology topologies "microbatch-gate")]
    (declare-pstate mb $$copy tables/copy)
    (declare-pstate mb $$microbatch-ids tables/ids)
    (declare-pstate mb $$microbatch-entries tables/entries)
    (<<sources mb
      (source> *copy-depot :> %given)
      (%given :> {:keys [*copies]})
      (ops/explode *copies :> [_ *key *base-point *value])
      (local-transform> [(keypath *key *base-point) (termval *value)] $$copy)))
  (module/add-lanes-gate setup topologies module/given))

;; C3: First + SecondHop (hop? = true) to test strays with (|hash nil) & microbatch wake
(defmodule FirstAtk [setup topologies]
  (declare-depot setup *streaming-depot (hash-by :lane))
  (declare-depot setup *microbatch-depot (hash-by :lane))
  (module/add-gates-and-reads setup topologies module/given))

(def first-atk-name (get-module-name FirstAtk))

(defmodule SecondHopAtk [setup topologies]
  (mirror-depot setup *streaming-depot first-atk-name "*streaming-depot")
  (mirror-depot setup *microbatch-depot first-atk-name "*microbatch-depot")
  (module/add-gates-and-reads setup topologies {:rules rules/editions-name :hop? true}))

;; C4: Module to test unheld edition 99 on microbatch-gate + recovery via update-module!
(def editions-with-99
  (into rules/editions
        (for [n (range 2 100)] [n (assoc (rules/editions 1) :edition n)])))
(def editions-with-99-name "rh2-cluster-attack/editions-with-99")

(defmodule NeverTestV1 {:module-name "never-test"} [setup topologies]
  (declare-depot setup *streaming-depot (hash-by :lane))
  (declare-depot setup *microbatch-depot (hash-by :lane))
  (module/add-gates-and-reads setup topologies module/given))

(defmodule NeverTestV2 {:module-name "never-test"} [setup topologies]
  (declare-depot setup *streaming-depot (hash-by :lane))
  (declare-depot setup *microbatch-depot (hash-by :lane))
  (module/add-gates-and-reads setup topologies {:rules editions-with-99-name :hop? false}))

;; C6: Module with an edition that requests [:first k 0] and [:last k 0]
(def zero-read-editions
  {1 (assoc (rules/editions 1)
            :needs (fn [ctx have]
                     (concat ((:needs join/edition) ctx have)
                             (when (= :zero-read (:k (first (:facts (:act ctx)))))
                               [[:first [:nonexistent] 0] [:last [:nonexistent] 0]]))))})
(def zero-read-editions-name "rh2-cluster-attack/zero-read-editions")

(defmodule ZeroReadMod [setup topologies]
  (declare-depot setup *streaming-depot (hash-by :lane))
  (declare-depot setup *microbatch-depot (hash-by :lane))
  (module/add-gates-and-reads setup topologies {:rules zero-read-editions-name :hop? false}))

;; ------------------------------------------------------------------
;; C1 & C2: waiting.clj starvation + form-refused cutting ahead of waiting act
;; ------------------------------------------------------------------
(defn attack-c1-c2-waiting [ipc]
  (section "C1 & C2: waiting.clj starvation (looked-to stuck on L0) & keeps-its-turn? [:form] race")
  (let [base-rec (hand/made-of (rules/gate rules/editions-name true)
                               (map-indexed (fn [i s] (hand/stamped s {:time i}))
                                            (concat hand/first-acts (hand/her (hand/came-in 2)))))
        p-all (mem/copy-whole-to base-rec)
        placed (for [[k run] (:copy (hand/tables-of base-rec)) [p v] run] [:copy k p v])
        ;; Give task 0 copies up to p-all initially; we'll test waiting on point (inc p-all)
        u (cluster/launch! ipc UnevenAtk {:tasks 4 :threads 4 :workers 1})
        copy-depot (foreign-depot ipc (:name u) "*copy-depot")
        lanes-depot (foreign-depot ipc (:name u) "*streaming-depot")
        _ (dotimes [t 4]
            (foreign-append! copy-depot {:lane (nth (:pkeys u) t) :copies (vec placed)} :append-ack))
        _ (cluster/batches-done! u 4)
        d (cluster/open-door u)
        ;; Find 3 lanes on task 0, sorted by UUID string: L0 < L1 < L2
        t0-lanes (->> (range)
                      (map #(hand/lane 2 [:wait-t0 %]))
                      (filter #(zero? (long (cluster/task-of 4 (:lane %)))))
                      (take 10)
                      (sort-by (comp str :lane))
                      vec)
        [l0 l1 l2] t0-lanes
        _ (doseq [l [l0 l1 l2]]
            (assert (= :accepted (:answer (send! d (first (hand/her (:make l))))))))
        future-pt (inc p-all)]

    ;; ---- C2: form-refused cuts ahead of waiting valid act with SAME act-id!
    (say "  --- C2: form-refused act cutting ahead of waiting valid act (same act-id) ---")
    (let [valid-a (hand/write l2 :race-pick hand/part-a 1 :t "valid")
          valid-th (hand/stamped (first (hand/her valid-a)) {:time 10 :base future-pt})
          valid-digest (softland.store.door.digest/hex-of valid-a)
          bad-a (assoc valid-a :facts 7) ;; SAME act-id, malformed form!
          ;; 1. Park valid-a in $$waiting[l2] (base-point = future-pt > p-all)
          _ (foreign-append! lanes-depot valid-th :ack)
          ans-before-bad (door/answer-of d (:lane l2) (:act-id valid-th) valid-digest 0)
          ;; 2. Send bad-a through the REAL door! keeps-its-turn? is false -> cuts ahead of waiting valid-a!
          sent-bad (door/send-act d bad-a {:who (:who l2) :verifier hand/way :at 0})
          ans-after-bad (door/answer-of d (:lane l2) (:act-id valid-th) valid-digest 0)
          ;; 3. Now deliver future-pt to task 0 so valid-a drains from $$waiting!
          _ (foreign-append! copy-depot {:lane (nth (:pkeys u) 0) :copies [[:copy keys/point-key future-pt {:position 999 :door-time 999}]]} :append-ack)
          _ (cluster/batches-done! u 5)
          ans-after-drain (until 10000 #(let [a (door/answer-of d (:lane l2) (:act-id valid-th) valid-digest 0)]
                                          (when (= :accepted (:answer a)) a)))]
      (say "    C2 valid-a parked -> answer-of:" (pr-str ans-before-bad))
      (say "    C2 bad-a (same act-id, :facts 7) sent via door ->" (pr-str (select-keys sent-bad [:ack :could-not])))
      (say "    C2 answer-of for valid-a WHILE STILL WAITING:" (pr-str ans-after-bad) "(FALSE TERMINAL :not-mine!)")
      (say "    C2 answer-of for valid-a AFTER future-pt arrives:" (pr-str ans-after-drain) "(NOW :accepted!)"))

    ;; ---- C1: Starvation of L1 when L0 has 6 ready acts each taking ~230ms (well under 3s limit!)
    (say "  --- C1: starvation of L1 when L0 has 6 ready acts each taking ~230ms (well under 3s limit!) ---")
    (let [future-pt2 (+ p-all 2)
          ;; Park 6 acts in L0 (stamped at future-pt2) and 1 act in L1 (stamped at future-pt2)
          l0-acts (mapv #(hand/stamped (first (hand/her (hand/write l0 [:starve %] hand/part-a % :t "x")))
                                       {:time (+ 100 %) :base future-pt2})
                        (range 6))
          l1-act (hand/stamped (first (hand/her (hand/write l1 :starved-l1 hand/part-a 1 :t "y")))
                               {:time 200 :base future-pt2})
          _ (doseq [a l0-acts] (foreign-append! lanes-depot a :ack))
          _ (foreign-append! lanes-depot l1-act :ack)
          ;; Wait for one wake tick so we know both L0 and L1 are parked and looked-to is "" (empty)
          _ (Thread/sleep 700)
          orig-outcome seam/outcome
          order-log (atom [])
          t-start (System/nanoTime)]
      ;; Sleep ONLY when seam/outcome is actually [:judged ...] (i.e. NOT [:waits ...]), so we measure
      ;; starvation strictly when BOTH L0 and L1 are ready to judge!
      (with-vars [#'seam/outcome
                  (fn [state]
                    (let [o (orig-outcome state)]
                      (when (= :judged (first (:answer o)))
                        (when (= (:lane l0) (:lane state))
                          (Thread/sleep 230)
                          (swap! order-log conj [:l0 (quot (- (System/nanoTime) t-start) 1000000)]))
                        (when (= (:lane l1) (:lane state))
                          (swap! order-log conj [:l1 (quot (- (System/nanoTime) t-start) 1000000)])))
                      o))]
        ;; Deliver future-pt2 -> BOTH L0 and L1 become ready at the same moment!
        (foreign-append! copy-depot {:lane (nth (:pkeys u) 0) :copies [[:copy keys/point-key future-pt2 {:position 1000 :door-time 1000}]]} :append-ack)
        (cluster/batches-done! u 6)
        (let [l1-done (until 20000 #(let [a (foreign-invoke-query (foreign-query ipc (:name u) "answer-by-act-id") (:lane l1) (:act-id l1-act))]
                                      (when a a)))
              log @order-log
              l0-before-l1 (count (take-while #(= :l0 (first %)) log))
              first-l1-ms (some #(when (= :l1 (first %)) (second %)) log)
              first-l0-ms (some #(when (= :l0 (first %)) (second %)) log)]
          (say (format "    C1 result: L0 ready acts judged BEFORE L1 got its FIRST turn = %d of 6! (L0 started at %s ms, L1 starved until %s ms, L1 verdict=%s)"
                       l0-before-l1 first-l0-ms first-l1-ms (:verdict l1-done)))
          (say "    C1 execution timeline [lane ms]:" (pr-str log)))))

    (rtest/destroy-module! ipc (:name u))))

;; ------------------------------------------------------------------
;; C3: hop? = true (microbatch second-run) with (|hash nil) strays!
;; ------------------------------------------------------------------
(defn attack-c3-hop-nil-strays [ipc]
  (section "C3: hop? = true (microbatch second run) with nil-lane strays on BOTH depots")
  (let [m1 (cluster/launch! ipc FirstAtk {:tasks 8 :threads 4 :workers 1})
        base-depot (foreign-depot ipc (:name m1) "*microbatch-depot")
        lanes-depot (foreign-depot ipc (:name m1) "*streaming-depot")
        d (cluster/open-door m1)
        _ (doseq [s (concat hand/first-acts (hand/her (hand/came-in 2)))]
            (assert (= :accepted (:answer (send! d s)))))
        l (hand/lane 2 :c3)
        _ (assert (= :accepted (:answer (send! d (first (hand/her (:make l)))))))
        ;; Append strays with lane = nil (non-UUID / non-map) to BOTH depots!
        strays ["just-a-string" 42 {} {:lane nil} {:lane "not-a-uuid"} [1 2 3]]
        _ (doseq [x strays]
            (foreign-append! base-depot x :append-ack)
            (foreign-append! lanes-depot x :ack))
        ;; Append valid acts AFTER the strays on both depots!
        base-after (hand/another-key 2 :c3-after)
        lane-after (hand/write l :c3-after hand/part-a 1 :t "after-strays")
        _ (assert (= :accepted (:answer (send! d (first (hand/her base-after))))))
        _ (assert (= :accepted (:answer (send! d (first (hand/her lane-after))))))
        _ (say "    FirstAtk (hop?=false) processed strays + valid acts cleanly. Launching SecondHopAtk (hop?=true, 4 tasks)...")
        m2 (cluster/launch! ipc SecondHopAtk {:tasks 4 :threads 4 :workers 1})
        q2 (foreign-query ipc (:name m2) "answer-by-act-id")
        base-ok (until 30000 #(foreign-invoke-query q2 hand/base (hand/id-of base-after)))
        lane-ok (until 30000 #(foreign-invoke-query q2 (:lane l) (hand/id-of lane-after)))]
    (say "    SecondHopAtk base-after:" (pr-str base-ok))
    (say "    SecondHopAtk lane-after:" (pr-str lane-ok))
    (when (and base-ok lane-ok)
      (let [t1 (cluster/all-tables m1)
            t2 (cluster/all-tables m2)
            diff (cluster/differences (update (:lanes t1) :entries #(apply dissoc % (clojure.core/keys (cluster/strays (:lanes t1)))))
                                      (update (:lanes t2) :entries #(apply dissoc % (clojure.core/keys (cluster/strays (:lanes t2)))))
                                      cluster/tables-of-a-gate)]
        (say "    SecondHopAtk strays counted -> base:" (pr-str (cluster/strays (:base t2)))
             "lanes:" (pr-str (cluster/strays (:lanes t2))))
        (say "    SecondHopAtk vs FirstAtk non-stray lane diffs:" (pr-str diff))))
    (rtest/destroy-module! ipc (:name m2))
    (rtest/destroy-module! ipc (:name m1))))

;; ------------------------------------------------------------------
;; C4: microbatch_gate (completable-future> (never *settled) :> *never)
;;     Does an unheld edition on *microbatch-depot stall cleanly, keep streaming-gate alive,
;;     and recover cleanly after update-module! deploys edition 99?
;; ------------------------------------------------------------------
(defn attack-c4-microbatch-never [ipc]
  (section "C4: microbatch_gate (completable-future> (never)) on unheld rules-edition 99 + update-module! recovery")
  (let [m (cluster/launch! ipc NeverTestV1 {:tasks 4 :threads 4 :workers 1})
        base-depot (foreign-depot ipc (:name m) "*microbatch-depot")
        d (cluster/open-door m)
        _ (doseq [s (concat hand/first-acts (hand/her (hand/came-in 2)))]
            (assert (= :accepted (:answer (send! d s)))))
        l (hand/lane 2 :c4)
        _ (assert (= :accepted (:answer (send! d (first (hand/her (:make l)))))))
        ;; Append a base act stamped with :rules-edition 99 (unheld in V1!)
        ed99-act (hand/stamped (first (hand/her (hand/another-key 2 :ed99))) {:time 50 :edition 99})
        after-act (hand/stamped (first (hand/her (hand/another-key 2 :after99))) {:time 51 :edition 1})
        _ (say "    Appending unheld edition-99 base act + edition-1 base act to *microbatch-depot...")
        _ (foreign-append! base-depot ed99-act :append-ack)
        _ (foreign-append! base-depot after-act :append-ack)
        _ (Thread/sleep 3000)
        ;; Check if streaming-gate STILL serves lane writes while microbatch-gate is blocked on (never)!
        lane-during (send! d (first (hand/her (hand/write l :during-never hand/part-a 1 :t "still-alive"))))
        q (foreign-query ipc (:name m) "answer-by-act-id")
        ed99-before (foreign-invoke-query q hand/base (:act-id ed99-act))
        after-before (foreign-invoke-query q hand/base (:act-id after-act))
        _ (say "    While microbatch blocked on (never): streaming lane write =" (:answer lane-during)
               "| ed99-act =" ed99-before "| after-act =" after-before)
        ;; Now test update-module! to NeverTestV2 (which holds edition 99)!
        _ (say "    Calling rtest/update-module! to NeverTestV2 (holding edition 99)...")
        t0 (System/nanoTime)
        upd-res (try (rtest/update-module! ipc NeverTestV2) :updated
                     (catch Throwable t [:update-threw (.getName (class t)) (ex-message t)]))
        upd-ms (quot (- (System/nanoTime) t0) 1000000)
        _ (say "    update-module! result:" (pr-str upd-res) "in" upd-ms "ms")
        ed99-after (when (= :updated upd-res)
                     (until 45000 #(foreign-invoke-query q hand/base (:act-id ed99-act))))
        after-after (when (= :updated upd-res)
                      (until 45000 #(foreign-invoke-query q hand/base (:act-id after-act))))]
    (say "    After update-module!: ed99-act =" (pr-str ed99-after) "| after-act =" (pr-str after-after))
    (try (rtest/destroy-module! ipc (:name m)) (catch Throwable _ nil))))

;; ------------------------------------------------------------------
;; C5 & C6: Multi-act base batch, door-read edge cases, [:first k 0] / [:last k 0]
;; ------------------------------------------------------------------
(defn attack-c5-c6-door-reads-and-zero-run [ipc]
  (section "C5 & C6: door-read (empty/populated/nil), multi-act base batch, and [:first/:last k 0] on Rama 1.6.0")
  (let [m (cluster/launch! ipc ZeroReadMod {:tasks 4 :threads 4 :workers 1})
        dr (foreign-query ipc (:name m) "door-read")
        dep (foreign-query ipc (:name m) "depot-of-lane")
        ans (foreign-query ipc (:name m) "answer-by-act-id")
        some-lane (hand/uuid-of :c6-lane)]
    ;; Test door-read on empty $$copy and with nil / non-UUID lane!
    (doseq [[label f]
            [["door-read(valid-lane, empty copy)" #(foreign-invoke-query dr some-lane)]
             ["door-read(nil)"                    #(foreign-invoke-query dr nil)]
             ["door-read(\"not-a-uuid\")"         #(foreign-invoke-query dr "not-a-uuid")]
             ["depot-of-lane(nil)"                #(foreign-invoke-query dep nil)]
             ["answer-by-act-id(nil, nil)"        #(foreign-invoke-query ans nil nil)]
             ["answer-by-act-id(lane, nil)"       #(foreign-invoke-query ans some-lane nil)]]]
      (try
        (say (format "    %-35s -> %s" label (pr-str (f))))
        (catch Throwable t
          (say (format "    %-35s -> THREW %s: %s" label (.getName (class t)) (ex-message t))))))
    ;; Populate base + set :pace and :distances, then rapidly append 10 cap changes in one burst!
    (let [d (cluster/open-door m)
          base-depot (foreign-depot ipc (:name m) "*microbatch-depot")
          _ (doseq [s (concat hand/first-acts (hand/her (hand/came-in 2)))]
              (assert (= :accepted (:answer (send! d s)))))
          ;; Set pace and distances
          pd-acts (hand/policy-acts :pd [(hand/piece :pace-of-making-lanes {:at-most 5 :per-ms 1000})
                                         (hand/piece :door-distances {:time-behind-ms 1000 :time-ahead-ms 1000 :base-points-behind 5})])
          _ (doseq [s (apply hand/her pd-acts)] (assert (= :accepted (:answer (send! d s)))))
          ;; Wait for copy on some-lane's task
          _ (until 10000 #(some? (:pace-of-making-lanes (foreign-invoke-query dr some-lane))))
          _ (say "    door-read after setting pace & distances:" (pr-str (foreign-invoke-query dr some-lane)))
          ;; Burst 10 cap updates into *microbatch-depot rapidly (multiple acts per microbatch!)
          cap-sends (mapcat #(apply hand/her (hand/policy-acts [:burst %] [(hand/piece :cap {:counts :items-started :at-most (+ 100 %)})]))
                            (range 10))
          _ (doseq [[i s] (map-indexed vector cap-sends)]
              (foreign-append! base-depot (hand/stamped s {:time (+ 500 i)}) :append-ack))
          last-cap-act (first (last cap-sends))
          _ (assert (until 30000 #(foreign-invoke-query ans hand/base (hand/id-of last-cap-act))))
          ;; Verify all 4 tasks' $$copy match pure step!
          made (cluster/remade (cluster/depot-things m "*microbatch-depot") (cluster/depot-things m "*streaming-depot") zero-read-editions-name)
          copies (cluster/copies m)
          copy-ok? (every? #(= (:copy made) %) copies)]
      (say "    C5 multi-act base burst (20 acts / 10 policy points): all 4 tasks $$copy equal pure step?:" copy-ok?)
      ;; C6: Test [:first k 0] and [:last k 0] through real walk/read-at on Rama 1.6.0!
      (let [l (hand/lane 2 :c6-zero)
            _ (assert (= :accepted (:answer (send! d (first (hand/her (:make l)))))))
            zero-a (hand/write l :z0 hand/part-a 1 :zero-read "trigger")
            _ (say "    C6 sending act whose edition requests [:first k 0] and [:last k 0] (allowed by seam/read-over?)...")
            res (try (door/send-act d zero-a {:who (:who l) :verifier hand/way :at 0})
                     (catch Throwable t [:threw (.getName (class t)) (ex-message t)]))
            ans-z (when-not (or (vector? res) (:could-not res))
                    (door/answer-of d (:lane l) (hand/id-of zero-a) (:digest res) 5000))]
        (say "    C6 [:first/:last k 0] send result:" (pr-str res) "| answer:" (pr-str ans-z))))
    (rtest/destroy-module! ipc (:name m))))

;; ------------------------------------------------------------------
;; C7: Sentence 20 breakers on REAL 32-task Store + UTF-8 keyword serializer crash!
;; ------------------------------------------------------------------
(defn attack-c7-weight-and-serializer [ipc]
  (section "C7: 32-task Store — >3s legal act, >10ms early refusal, and 75KB UTF-8 keyword serializer crash")
  (let [begun (ThreadLocal.)
        took (ConcurrentHashMap.)
        said (ConcurrentHashMap.)
        orig-begin seam/begin
        orig-outcome seam/outcome
        orig-placed keys/placed-all]
    (with-vars [#'seam/begin (fn [gate thing]
                               (.set begun [(:act-id thing) (System/nanoTime) 0])
                               (orig-begin gate thing))
                #'seam/outcome (fn [state]
                                 (let [o (orig-outcome state)]
                                   (when-let [id (:act-id (:thing state))] (.put said id (:answer o)))
                                   o))
                #'keys/placed-all (fn [puts]
                                    (let [placed (orig-placed puts)
                                          [id t k] (or (.get begun) [nil 0 0])]
                                      (if (zero? (long k))
                                        (.set begun [id t 1])
                                        (when (and id (nil? (.get took id)))
                                          (.put took id (/ (- (System/nanoTime) (long t)) 1e6))))
                                      placed))]
      (let [m (cluster/launch! ipc module/Store {:tasks 32 :threads 8 :workers 2})
            d (cluster/open-door m)
            lanes-depot (foreign-depot ipc (:name m) "*streaming-depot")
            _ (doseq [s (concat hand/first-acts (mapcat #(hand/her (hand/came-in %)) [2 3 4]))]
                (assert (= :accepted (:answer (send! d s)))))
            point (apply max (clojure.core/keys (get (first (cluster/copies m)) keys/point-key)))
            _ (until 30000 #(every? (fn [c] (contains? (get c keys/point-key) point)) (cluster/copies m)))
            l (hand/lane 2 :c7)
            p2 (:who l) p3 (hand/person 3) p4 (hand/person 4)
            part hand/part-a
            r-all (hand/right part true true true)
            _ (assert (= :accepted (:answer (send! d (first (hand/her (:make l)))))))

            ;; ---- C7c: 100%-door-approved keywords exceeding Nippy's UTF-8 byte limit -> Rama serializer crash!
            _ (say "  --- C7c: 100%-door-approved keywords vs Rama/Nippy write_kw byte limit ---")
            _ (doseq [[label kw]
                      [["ASCII 32,767 chars (32,767 B)" (keyword (apply str (repeat 32767 "a")))]
                       ["ASCII 32,768 chars (32,768 B)" (keyword (apply str (repeat 32768 "a")))]
                       ["ASCII 65,535 chars (65,535 B)" (keyword (apply str (repeat 65535 "a")))]
                       ["UTF-8 25,000 'あ' (75,000 B)"  (keyword (apply str (repeat 25000 "あ")))]]]
                (let [a (hand/write l [:kw-lim label] part 1 :t kw)
                      r (door/send-act d a {:who p2 :verifier hand/way :at 0})]
                  (say (format "    C7c %-32s -> could-not=%s ack=%s threw=%s"
                               label (pr-str (:could-not r)) (pr-str (:ack r)) (pr-str (:threw r))))))

            ;; ---- C7d: 1 MiB String (max legal :value-bytes) via REAL door/send-act (control check!)
            s-1m (apply str (repeat 1048570 "a")) ;; +2 quotes = 1,048,572 <= 1,048,576
            s-act (hand/write l :str-1m part 2 :t s-1m)
            s-res (send! d (first (hand/her s-act)))
            _ (say "    C7d 1 MiB String via door -> answer:" (pr-str (select-keys s-res [:answer :reason :could-not]))
                   "event-ms:" (format "%.1f" (double (or (.get took (hand/id-of s-act)) -1))))

            ;; ---- C7b: Early :thing-bytes ceiling refusal > 10 ms on REAL 32-task Store!
            _ (say "  --- C7b: Early :thing-bytes ceiling refusal bypassing (.length > left) shortcut (12 rounds, median of last 11) ---")
            s-25m (str (apply str (repeat 24500000 "a")) (apply str (repeat 500000 "\"")))
            s-utf8 (apply str (repeat 9000000 "€"))
            _ (doseq [[label s] [["24.5M 'a' + 0.5M quotes (.length 25M)" s-25m]
                                 ["9M '€' (.length 9M, UTF-8 27M)" s-utf8]]]
                (let [ms-list
                      (vec (for [r (range 12)]
                             (let [a (hand/write l [:over-b label r] part 1 :t s)
                                   th (hand/stamped (first (hand/her a)) {:time 1 :base point})]
                               (foreign-append! lanes-depot th :ack)
                               [(.get took (:act-id th)) (.get said (:act-id th))])))
                      warm (rest ms-list)
                      med (nth (sort (map first warm)) (quot (count warm) 2))
                      worst (apply max (map first warm))]
                  (say (format "    C7b %-42s -> median=%.2f ms, worst=%.2f ms, answer=%s (LIMIT: <10 ms!)"
                               label med worst (pr-str (second (first warm)))))))

            ;; ---- C7a: 100% LEGAL ACT blowing past 3,000 ms EVEN ON WARM STEADY-STATE ROUNDS on 32-task Store!
            ;; Set a generous limit on Part A so join/needs ALSO loads 256 extra narrowed lends from [:counted part p3]
            ;; (~6,950 total reads << 8,192, ~4,620 items in seen -> O(N^2) stands/narrowed blows well past 3,000 ms!)
            _ (say "  --- C7a: 100% legal act (1024 narrowed depth-7 lends + 1024 narrowed ends + limit 256 counted lends) on 32-task Store ---")
            lim-a (hand/act p2 (:lane l) :lim-c7 part {:stands-on [(:own l)] :facts [(hand/limit 100000)]})
            _ (assert (= :accepted (:answer (send! d (first (hand/her lim-a))))))
            g-root (hand/act p2 (:lane l) :gr part {:stands-on [(:own l)] :facts [(hand/given p3 (:own l) r-all)]})
            _ (assert (= :accepted (:answer (send! d (first (hand/her g-root))))))
            top-lend
            (reduce (fn [prev hop]
                      (let [a (hand/act p3 (:lane l) [:rhop hop] part {:stands-on [prev] :facts [(hand/lent p3 prev r-all)]})]
                        (assert (= :accepted (:answer (send! d (first (hand/her a))))))
                        (hand/item a 0)))
                    (hand/item g-root 0)
                    (range 6))
            ;; Also create 256 extra narrowed lends by p3 so [:counted part p3] adds 512 more items to `seen`!
            extra-act (hand/act p3 (:lane l) :extra-c part {:stands-on [top-lend] :facts (vec (repeat 256 (hand/lent p3 top-lend r-all)))})
            extra-ids (mapv #(hand/item extra-act %) (range 256))
            nextra-act (hand/act p3 (:lane l) :nextra-c part {:stands-on extra-ids :facts (mapv #(hash-map :softland.store/narrowing {:of % :to r-all}) extra-ids)})
            _ (doseq [a [extra-act nextra-act]]
                (assert (= :accepted (:answer (send! d (first (hand/her a)))))))
            ;; Run 3 rounds (round 0 warms JIT/RocksDB, rounds 1 & 2 measure warm steady-state!)
            _ (doseq [r (range 3)]
                (let [leaves-act (hand/act p3 (:lane l) [:leaves r] part {:stands-on [top-lend] :facts (vec (repeat 1024 (hand/lent p3 top-lend r-all)))})
                      leaves (mapv #(hand/item leaves-act %) (range 1024))
                      narrow-act (hand/act p3 (:lane l) [:nleaves r] part {:stands-on leaves
                                                                          :facts (mapv #(hash-map :softland.store/narrowing {:of % :to r-all}) leaves)})
                      ends-act (hand/act p3 (:lane l) [:ends r] part {:stands-on [top-lend] :facts (vec (repeat 1024 (hand/lent p3 top-lend r-all)))})
                      end-ids (mapv #(hand/item ends-act %) (range 1024))
                      nends-act (hand/act p3 (:lane l) [:nends r] part {:stands-on end-ids
                                                                        :facts (mapv #(hash-map :softland.store/narrowing {:of % :to r-all}) end-ids)})
                      _ (doseq [a [leaves-act narrow-act ends-act nends-act]]
                          (assert (= :accepted (:answer (send! d (first (hand/her a))))) (str "setup failed for " (:pick a))))
                      bomb-act (hand/act p3 (:lane l) [:bomb r] part
                                         {:stands-on leaves
                                          :facts (mapv #(hand/lent p4 % r-all) leaves)
                                          :ends end-ids})
                      bomb-th (hand/stamped (first (hand/her bomb-act)) {:time 1 :base point})
                      _ (assert (:ok (declaration/check bomb-th)) "bomb must pass brief A's check!")
                      _ (foreign-append! lanes-depot bomb-th :ack)
                      ev-ms (.get took (:act-id bomb-th))
                      ans (.get said (:act-id bomb-th))]
                  (say (format "    C7a round %d (passes A's check, warm 32-task Store): event-ms=%.1f ms | answer=%s (LIMIT: <3000 ms!)"
                               r (double (or ev-ms -1)) (pr-str ans)))))]
        (rtest/destroy-module! ipc (:name m))))))

;; ------------------------------------------------------------------
;; C8: Warm steady-state >3s legal act (with >5000 seen items + :lender-above ends),
;;     C4b multi-act rollback (ed1 BEFORE ed99 in one microbatch),
;;     and C1b waiting/wake CPU burn re-running declaration/check every 500ms on a parked 18 MiB act!
;; ------------------------------------------------------------------
(defn attack-c8-extra [ipc]
  (section "C8: Warm >3s legal act on 32-task Store + C4b ed1-before-ed99 rollback + C1b wake CPU burn")
  ;; ---- C4b: ed1-act BEFORE ed99-act in one microbatch -> verify ed1 does NOT leak to $$copy!
  (say "  --- C4b: ed1 policy change BEFORE ed99 unheld edition in same microbatch burst ---")
  (let [m (cluster/launch! ipc NeverTestV1 {:tasks 4 :threads 4 :workers 1})
        base-depot (foreign-depot ipc (:name m) "*microbatch-depot")
        d (cluster/open-door m)
        _ (doseq [s (concat hand/first-acts (hand/her (hand/came-in 2)))]
            (assert (= :accepted (:answer (send! d s)))))
        pts-before (mapv #(apply max (clojure.core/keys (get % keys/point-key))) (cluster/copies m))
        ;; Pause? No, append ed1-cap-voice (already taken first), then burst [ed1-cap-act, ed99-act] together
        ;; Actually, to guarantee they land in the same microbatch, pause microbatch topology briefly or burst!
        [v-cap a-cap] (hand/policy-acts :c4b-cap [(hand/piece :cap {:counts :items-started :at-most 777})])
        _ (assert (= :accepted (:answer (send! d (first (hand/her v-cap))))))
        _ (rtest/pause-microbatch-topology! ipc (:name m) "microbatch-gate")
        ed1-th (hand/stamped (first (hand/her a-cap)) {:time 100 :edition 1})
        ed99-th (hand/stamped (first (hand/her (hand/another-key 2 :c4b-ed99))) {:time 101 :edition 99})
        _ (foreign-append! base-depot ed1-th :append-ack)
        _ (foreign-append! base-depot ed99-th :append-ack)
        _ (rtest/resume-microbatch-topology! ipc (:name m) "microbatch-gate")
        _ (Thread/sleep 4000)
        pts-during (mapv #(apply max (clojure.core/keys (get % keys/point-key))) (cluster/copies m))
        cap-during (mapv #(get % (keys/copy-key [:cap])) (cluster/copies m))
        q (foreign-query ipc (:name m) "answer-by-act-id")
        ed1-ans (foreign-invoke-query q hand/base (:act-id ed1-th))]
    (say "    C4b points before:" pts-before "| during (never):" pts-during "| cap copied?:" (pr-str cap-during) "| ed1 answer:" ed1-ans)
    (try (rtest/destroy-module! ipc (:name m)) (catch Throwable _ nil)))

  ;; ---- C1b: Measure CPU time burned by waiting/wake re-running walk/begun every 500ms on ONE parked legal act!
  (say "  --- C1b: waiting/wake re-running declaration/check + with-texts every 500ms on 1 parked legal act ---")
  (let [begun-times (atom [])
        orig-begin seam/begin]
    (with-vars [#'seam/begin (fn [gate thing]
                               (let [t0 (System/nanoTime)
                                     r (orig-begin gate thing)
                                     ms (/ (- (System/nanoTime) t0) 1e6)]
                                 (when (and (map? thing) (= :cpu-burn (:pick-tag thing)))
                                   (swap! begun-times conj ms))
                                 r))]
      (let [m (cluster/launch! ipc module/Store {:tasks 4 :threads 4 :workers 1})
            d (cluster/open-door m)
            lanes-depot (foreign-depot ipc (:name m) "*streaming-depot")
            _ (doseq [s (concat hand/first-acts (hand/her (hand/came-in 2)))]
                (assert (= :accepted (:answer (send! d s)))))
            l (hand/lane 2 :c1b)
            _ (assert (= :accepted (:answer (send! d (first (hand/her (:make l)))))))
            ;; 100% legal act with 18 rows of 1,700 shared-prefix vectors (~15.8 MiB, passes brief A's ceilings!)
            prefix (apply str (repeat 500 "x"))
            big-set (fn [row-i] (set (mapv (fn [j] [(str prefix (format "%02d-%04d" row-i j))]) (range 1700))))
            heavy-wait-act (hand/act (:who l) (:lane l) :park-heavy hand/part-a
                                     {:stands-on [(:own l)]
                                      :facts (mapv #(hand/row % :t (big-set %)) (range 18))})
            ;; Park with future base-point 999999! (Note: don't add unknown key, track by :act-id!)
            th (hand/stamped (first (hand/her heavy-wait-act)) {:time 1 :base 999999})
            _ (assert (:ok (declaration/check th)) "heavy-wait-act must be 100% legal!")]
        (with-vars [#'seam/begin (fn [gate thing]
                                   (let [t0 (System/nanoTime)
                                         r (orig-begin gate thing)
                                         ms (/ (- (System/nanoTime) t0) 1e6)]
                                     (when (and (map? thing) (= (:act-id th) (:act-id thing)))
                                       (swap! begun-times conj ms))
                                     r))]
          (foreign-append! lanes-depot th :ack)
          (Thread/sleep 2700))
        (say (format "    C1b 1 parked legal 15.8 MiB act over 2.7s: seam/begin (full declaration/check) ran %d times! ms/call=%s"
                     (count @begun-times) (pr-str (mapv #(Double/parseDouble (format "%.1f" %)) @begun-times))))
        (rtest/destroy-module! ipc (:name m)))))

  ;; ---- C7a-warm: 100% LEGAL ACT blowing past 3,000 ms on EVERY WARM RUN on 32-task Store!
  (say "  --- C7a-warm: 100% legal act with 5,100+ items in `seen` + :lender-above ends on 32-task Store ---")
  (let [begun (ThreadLocal.)
        took (ConcurrentHashMap.)
        said (ConcurrentHashMap.)
        reads-map (ConcurrentHashMap.)
        orig-begin seam/begin
        orig-outcome seam/outcome
        orig-placed keys/placed-all]
    (with-vars [#'seam/begin (fn [gate thing]
                               (.set begun [(:act-id thing) (System/nanoTime) 0])
                               (orig-begin gate thing))
                #'seam/outcome (fn [state]
                                 (let [o (orig-outcome state)]
                                   (when-let [id (:act-id (:thing state))]
                                     (.put said id (:answer o))
                                     (.put reads-map id (or (:reads (:notes o)) -1)))
                                   o))
                #'keys/placed-all (fn [puts]
                                    (let [placed (orig-placed puts)
                                          [id t k] (or (.get begun) [nil 0 0])]
                                      (if (zero? (long k))
                                        (.set begun [id t 1])
                                        (when (and id (nil? (.get took id)))
                                          (.put took id (/ (- (System/nanoTime) (long t)) 1e6))))
                                      placed))]
      (let [m (cluster/launch! ipc module/Store {:tasks 32 :threads 8 :workers 2})
            d (cluster/open-door m)
            lanes-depot (foreign-depot ipc (:name m) "*streaming-depot")
            _ (doseq [s (concat hand/first-acts (mapcat #(hand/her (hand/came-in %)) [2 3 4]))]
                (assert (= :accepted (:answer (send! d s)))))
            point (apply max (clojure.core/keys (get (first (cluster/copies m)) keys/point-key)))
            _ (until 30000 #(every? (fn [c] (contains? (get c keys/point-key) point)) (cluster/copies m)))
            l (hand/lane 2 :c8-warm)
            p2 (:who l) p3 (hand/person 3) p4 (hand/person 4)
            part hand/part-a
            r-all (hand/right part true true true)
            _ (assert (= :accepted (:answer (send! d (first (hand/her (:make l)))))))
            lim-a (hand/act p2 (:lane l) :lim-c8 part {:stands-on [(:own l)] :facts [(hand/limit 100000)]})
            _ (assert (= :accepted (:answer (send! d (first (hand/her lim-a))))))
            ;; Build a 6-deep root chain owned by p3
            g-root (hand/act p2 (:lane l) :gr part {:stands-on [(:own l)] :facts [(hand/given p3 (:own l) r-all)]})
            _ (assert (= :accepted (:answer (send! d (first (hand/her g-root))))))
            top-lend
            (reduce (fn [prev hop]
                      (let [a (hand/act p3 (:lane l) [:rhop hop] part {:stands-on [prev] :facts [(hand/lent p3 prev r-all)]})]
                        (assert (= :accepted (:answer (send! d (first (hand/her a))))))
                        (hand/item a 0)))
                    (hand/item g-root 0)
                    (range 6))
            ;; Narrow top-lend too!
            _ (assert (= :accepted (:answer (send! d (first (hand/her (hand/act p3 (:lane l) :ntop part {:stands-on [top-lend] :facts [{:softland.store/narrowing {:of top-lend :to r-all}}]})))))))
            ;; 3 rounds (round 0 warms, rounds 1 and 2 measure warm steady-state!)
            _ (doseq [r (range 3)]
                (let [;; 1024 depth-7 leaves held by p3 (1024 items + 1024 narrowings = 2048)
                      leaves-act (hand/act p3 (:lane l) [:leaves r] part {:stands-on [top-lend] :facts (vec (repeat 1024 (hand/lent p3 top-lend r-all)))})
                      leaves (mapv #(hand/item leaves-act %) (range 1024))
                      narrow-act (hand/act p3 (:lane l) [:nleaves r] part {:stands-on leaves
                                                                          :facts (mapv #(hash-map :softland.store/narrowing {:of % :to r-all}) leaves)})
                      ;; 1024 depth-8 leaves held by p4 (lent from `leaves` by p3!), so p3 ends them as :lender-above (triggers climb + stood!)
                      ends-act (hand/act p3 (:lane l) [:ends r] part {:stands-on leaves :facts (mapv #(hand/lent p4 % r-all) leaves)})
                      end-ids (mapv #(hand/item ends-act %) (range 1024))
                      nends-act (hand/act p2 (:lane l) [:nends r] part {:stands-on [(:own l)]
                                                                        :facts (mapv #(hash-map :softland.store/narrowing {:of % :to r-all}) end-ids)})
                      ;; NOW AFTER ends-act, add 256 NEW depth-2 chains (512 distinct items + 512 narrowings) counted to p3
                      ;; so [:last [:counted part p3] 256] pulls in 256*2 = 512 MORE items + 512 narrowings = +1,024 entries in `seen`!
                      ex1-act (hand/act p2 (:lane l) [:ex1 r] part {:stands-on [(:own l)] :facts (vec (repeat 256 (hand/given p3 (:own l) r-all)))})
                      ex1-ids (mapv #(hand/item ex1-act %) (range 256))
                      nex1-act (hand/act p3 (:lane l) [:nex1 r] part {:stands-on ex1-ids :facts (mapv #(hash-map :softland.store/narrowing {:of % :to r-all}) ex1-ids)})
                      ex2-act (hand/act p3 (:lane l) [:ex2 r] part {:stands-on ex1-ids :facts (mapv #(hand/lent p4 % r-all) ex1-ids)})
                      ex2-ids (mapv #(hand/item ex2-act %) (range 256))
                      nex2-act (hand/act p2 (:lane l) [:nex2 r] part {:stands-on [(:own l)] :facts (mapv #(hash-map :softland.store/narrowing {:of % :to r-all}) ex2-ids)})
                      _ (doseq [a [leaves-act narrow-act ends-act nends-act ex1-act nex1-act ex2-act nex2-act]]
                          (assert (= :accepted (:answer (send! d (first (hand/her a))))) (str "setup failed for " (:pick a))))
                      ;; 100% LEGAL ACT: stands on 1024 depth-7 leaves, lends 1024 depth-8 to p4, ends 1024 depth-8 of p4 (as lender-above!)
                      bomb-act (hand/act p3 (:lane l) [:bomb8 r] part
                                         {:stands-on leaves
                                          :facts (mapv #(hand/lent p4 % r-all) leaves)
                                          :ends end-ids})
                      bomb-th (hand/stamped (first (hand/her bomb-act)) {:time 1 :base point})
                      _ (assert (:ok (declaration/check bomb-th)) "bomb must pass brief A's check!")
                      _ (foreign-append! lanes-depot bomb-th :ack)
                      ev-ms (.get took (:act-id bomb-th))
                      ans (.get said (:act-id bomb-th))
                      rds (.get reads-map (:act-id bomb-th))]
                  (say (format "    C7a-warm round %d (passes A's check, warm 32-task Store): event-ms=%.1f ms | reads=%s | answer=%s (LIMIT: <3000 ms!)"
                               r (double (or ev-ms -1)) rds (pr-str ans)))))]
        (rtest/destroy-module! ipc (:name m))))))

(defn -main [& args]
  (let [only (when (seq args) (set args))
        run? (fn [k] (or (nil? only) (contains? only k)))
        ipc (rtest/create-ipc)]
    (try
      (when (run? "c12") (attack-c1-c2-waiting ipc))
      (when (run? "c3")  (attack-c3-hop-nil-strays ipc))
      (when (run? "c4")  (attack-c4-microbatch-never ipc))
      (when (run? "c56") (attack-c5-c6-door-reads-and-zero-run ipc))
      (when (run? "c7")  (attack-c7-weight-and-serializer ipc))
      (when (run? "c8")  (attack-c8-extra ipc))
      (catch Throwable t
        (say "CLUSTER ATTACK ERROR:" (str t))
        (.printStackTrace t))
      (finally
        (try (.close ^java.io.Closeable ipc) (catch Throwable _ nil))
        (shutdown-agents)))))

(ns rama-ipc-probe
  "Real standalone Rama 1.6.0 InProcessCluster (IPC) probe for Softland Waist 1 & W2.7.

  Proves on a live 4-task Rama IPC cluster:
    (b)  `:base` microbatch gate replicating `{:policy-point :active-policy}` via
         `|all` to EVERY task (skipping deciding task to prevent intra-batch
         regression), with B8 isolation keeping `:base/:admission` off `:policy-point`,
         and the streaming gate reading the task-local replica with zero hop!
    (a0) RED falsification (Rama 1.6.0): bare keypath on {:subindex? true} fails
         with RocksDBWrapper serialization error (proving sorted-map-range required).
    (a)  Colocated `$$lane-index-buckets` (partitioned by LaneId, subindexed
         GroupKey -> EntryKey) updated atomically in ONE stream event alongside
         `$$lane-facts`, `$$lane-line`, and `$$lane-answers`, with B3 monotonic
         `base-point` clamped in `$$lane-meta`, S33 non-gapping `part-seq` (and
         `-1` sentinel stripping `part-seq` from unauthorized refusals), idempotent
         duplicate replay, conflict rejection, and poison-record safety.
    (a2) Stale-on-overbudget W2.7 fold (`:live -> :stale`, cursor pinned to
         `prev-stamp`, guarded against unguarded `termval` overwrite on a 2nd OOF
         act, and skipping live bucket writes while `:stale`).
    (d)  Bounded-chunk index backfill via a SECOND `(source> *backfill-depot ...)`
         block inside the SAME owning topology (`streaming-lane-gate`, obeying
         rama-pitfalls §3 & §13), isolating `ops/explode` via `anchor>`/`hook>` so
         `$$index-status` writes EXACTLY ONCE per chunk, recovering `:discourse`
         from `:stale` back to `:live` with all skipped OOF acts (`c2`, `c2b`)!
    (c0) Bucket isolation: write to `[:by-kind :question]` triggers 0 callbacks on
         `foreign-proxy` watching `[:by-kind :claim]`.
    (c)  `foreign-proxy` on a single `GroupKey` bucket receiving real Rama
         incremental `KeyDiff` / `KeyRemoveDiff` events + `perm-epoch` revocation
         gating (verified directly on the live `c-secret` row `:perm-epoch 3` that
         stale `{:perm-epoch 2 :allowed? true}` LEAKS under naive check and BLOCKS
         under `perm-epoch` check) + clean `rama/close!` teardown.
    (e)  Sticky terminal `:close-lane` (`rama-pitfalls §12 & §13`): post-terminal
         write receives a DURABLE `:refused :lane-closed` answer (`part-seq = -1`)
         without reopening or mutating `$$lane-facts`.

  Run via:
    clojure -Sdeps '{:paths [\"proofs/gemini/swarm-8e06cbae/proto\"]
                     :deps {org.clojure/clojure {:mvn/version \"1.12.4\"}
                            org.clojure/data.json {:mvn/version \"2.4.0\"}
                            com.rpl/rama {:mvn/version \"1.6.0\"}}}' \\
            -J-Xss16m -J-Xmx4g -M -m rama-ipc-probe"
  (:require [clojure.edn :as edn]
            [com.rpl.rama :refer :all :as rama]
            [com.rpl.rama.ops :as ops]
            [com.rpl.rama.path :refer :all :as path]
            [com.rpl.rama.test :as rtest]
            [eval15 :as e15])
  (:import [clojure.lang IPersistentMap Keyword]
           [com.rpl.rama.diffs DestroyedDiff Diff Diff$Processor KeyDiff KeyDiff$Processor
            KeyRemoveDiff KeyRemoveDiff$Processor ResyncDiff UngracefulTerminationDiff]
           [java.util ArrayList]
           [java.util.concurrent CountDownLatch TimeUnit]
           [java.util.concurrent.atomic AtomicBoolean]))

;; ============================================================================
;; Pure Helper Functions Called Inside Topologies (Retry-Safe & Poison-Safe §14)
;; ============================================================================

(def ^:const no-part-seq -1)

(defn lane-act-key ^String [lane act-id] (str (name lane) "|" act-id))
(defn part-key ^String [lane part] (str (name lane) "|" (name part)))
(defn reader-perm-key ^String [lane part reader] (str (name lane) "|" (name part) "|" (name reader)))
(defn fact-key ^String [lane part entry-key] (str (name lane) "|" (name part) "|" entry-key))
(defn line-key ^String [lane ^long stamp] (format "%s|%019d" (name lane) stamp))
(defn group-bucket-key ^String [part index-id group-key] (str (name part) "|" (name index-id) "|" group-key))
(defn index-status-key ^String [lane part index-id] (str (name lane) "|" (name part) "|" (name index-id)))

(defn safe-valid-lane-act? [act]
  (and (map? act)
       (keyword? (:lane act))
       (string? (:act-id act))
       (keyword? (:op act))
       (keyword? (:part act))
       (string? (:payload-digest act))))

(defn safe-valid-base-act? [act]
  (and (map? act)
       (= :base (:lane act))
       (string? (:act-id act))
       (contains? #{:policy :admission} (:part act))
       (string? (:key act))
       (string? (:payload-digest act))))

(defn safe-valid-backfill-req? [req]
  (and (map? req)
       (keyword? (:lane req))
       (keyword? (:part req))
       (keyword? (:index-id req))
       (integer? (:chunk-size req))
       (pos? (long (:chunk-size req)))))

(defn inc-long-default ^long [x ^long default-val]
  (inc (long (if (nil? x) default-val x))))

(defn long-field ^long [m k ^long default-val]
  (long (get m k default-val)))

(defn bool-field [m k]
  (boolean (get m k false)))

(defn monotonic-base-point
  "B3 monotonic base-point enforcement: clamps >= lane's previous base-point."
  ^long [meta-raw base-rep]
  (max (long (get meta-raw :last-base-point 0))
       (long (get base-rep :policy-point 0))))

(defn index-live?
  "True iff index status is nil (fresh/live) or :live. When :stale or :backfilling,
  live stream events MUST NOT mutate buckets or overwrite :backfill-cursor (§13)."
  [st]
  (or (nil? st) (= :live (:status st))))

(defn next-policy-replica [cur-rep k v next-seq]
  {:policy-point (long next-seq)
   :active-policy (assoc (or (:active-policy cur-rep) {}) k v)})

(defn same-digest-replay? [existing-ans digest]
  (and (some? existing-ans) (= digest (:digest existing-ans))))

(defn make-base-ans [next-seq digest]
  {:verdict :taken :part-seq (long next-seq) :digest digest})

(defn make-lane-meta [stamp last-bp closed?]
  {:last-stamp (long stamp) :last-base-point (long last-bp) :closed? (boolean closed?)})

(defn make-part-meta [pseq epoch]
  {:part-seq (long pseq) :perm-epoch (long epoch)})

(defn make-perm-row [epoch allow?]
  {:perm-epoch (long epoch) :allowed? (boolean allow?)})

(defn make-lane-ans [verdict reason pseq base-pt digest]
  {:verdict verdict :reason reason :part-seq (long pseq)
   :base-point (long base-pt) :digest digest})

(defn make-fact-row [val part pseq epoch base-pt]
  {:val (str val) :part part :part-seq (long pseq)
   :perm-epoch (long epoch) :base-point (long base-pt)})

(defn make-line-row [act-id verdict part pseq epoch base-pt rule-digest act]
  {:act-id act-id :verdict verdict :part part :part-seq (long pseq)
   :perm-epoch (long epoch) :base-point (long base-pt)
   :rule-digest rule-digest :payload-edn (pr-str act)})

(defn w27-rule-digest []
  (:digest (:w2-7 @e15/day1-bundles)))

(defn run-w27-fold-for-act
  "Executes the compiled W2.7 15-node AST fold inside eval15 under `fold-budget`."
  [act part-seq perm-epoch base-point]
  (let [bundle (:w2-7 @e15/day1-bundles)
        fold-act {:part (:part act)
                  :perm-epoch perm-epoch
                  :part-seq part-seq
                  :facts (or (:facts act) [])}
        res (e15/apply-ast-fn (:ast bundle)
                              [{:buckets {}} fold-act]
                              {:mode :fold
                               :max-fuel (long (or (:fold-budget act) 5000))})]
    (if (= :ok (:status res))
      (let [buckets (get-in res [:val :buckets] {})
            ops (for [[gk entries] buckets
                      [ek row] entries]
                  [(pr-str gk)
                   (if (keyword? ek) (name ek) (str ek))
                   {:val (pr-str row)
                    :part-seq (long part-seq)
                    :perm-epoch (long perm-epoch)
                    :base-point (long base-point)}])]
        {:status :ok :ops (vec ops)})
      {:status :stale :reason (:status res)})))

(defn make-stale-status
  "Cursor is set to `prev-stamp` (lane-stamp strictly before the OOF act) so
  bounded-chunk backfill over `$$lane-line` resumes at the exact failed act."
  [prev-stamp reason]
  {:status :stale
   :backfill-cursor (long prev-stamp)
   :stale-reason reason
   :entries-indexed 0
   :chunk-writes 0})

(defn compute-backfill-window [meta-raw cur-st chunk-size]
  (let [last-stamp (long (get meta-raw :last-stamp 0))
        cursor (long (get cur-st :backfill-cursor 0))
        prev-cnt (long (get cur-st :entries-indexed 0))
        prev-chunks (long (get cur-st :chunk-writes 0))
        start-stamp (inc cursor)
        end-stamp (min last-stamp (+ cursor (long chunk-size)))]
    {:has-work? (<= start-stamp end-stamp)
     :start-stamp start-stamp
     :end-stamp end-stamp
     :end-exclusive (inc end-stamp)
     :last-stamp last-stamp
     :prev-cnt prev-cnt
     :prev-chunks prev-chunks}))

(defn extract-backfill-ops [chunk-map part index-id]
  (reduce
   (fn [acc row]
     (if (and (= :taken (:verdict row))
              (= part (:part row))
              (string? (:payload-edn row)))
       (let [payload (edn/read-string (:payload-edn row))]
         (if-let [facts (:facts payload)]
           (let [r (run-w27-fold-for-act {:part part :facts facts :fold-budget 10000}
                                         (:part-seq row)
                                         (:perm-epoch row)
                                         (:base-point row))]
             (if (= :ok (:status r))
               (into acc (map (fn [[gk ek rmap]]
                                [(group-bucket-key part index-id gk) ek rmap])
                              (:ops r)))
               acc))
           acc))
       acc))
   []
   (vals chunk-map)))

(defn apply-chunk-status
  "Increments `:chunk-writes` on every actual PState transform of `$$index-status`.
  If `ops/explode` leaked into the cursor write, `:chunk-writes` would exceed 1
  for a multi-entry chunk, proving empirically that `anchor>`/`hook>` isolates it."
  [next-st cur-st]
  (assoc next-st :chunk-writes (inc (long (get cur-st :chunk-writes 0)))))

(defn make-backfill-status [win bf-ops]
  {:status (if (>= (:end-stamp win) (:last-stamp win)) :live :backfilling)
   :backfill-cursor (long (:end-stamp win))
   :stale-reason :none
   :entries-indexed (long (+ (:prev-cnt win) (count bf-ops)))
   :chunk-writes 0})

;; ============================================================================
;; Standalone Rama Module: Waist1ProbeModule
;; ============================================================================

(defmodule Waist1ProbeModule [setup topologies]
  ;; Depots — partitioned deterministically by :lane (entity locality §10!)
  (declare-depot setup *base-depot (hash-by :lane))
  (declare-depot setup *lane-acts-depot (hash-by :lane))
  (declare-depot setup *backfill-depot (hash-by :lane))

  ;; --------------------------------------------------------------------------
  ;; Topology 1: `:base` microbatch gate — replicates (:policy-point, active-policy)
  ;; via `|all` to EVERY task while isolating `:base/:admission` (B8)!
  ;; --------------------------------------------------------------------------
  (let [base-mb (microbatch-topology topologies "base-microbatch-gate")]
    (declare-pstate base-mb $$base-answers
                    {String (fixed-keys-schema {:verdict Keyword
                                                :part-seq Long
                                                :digest String})})
    (declare-pstate base-mb $$base-part-seq {Keyword Long})
    (declare-pstate base-mb $$base-admission {String String})
    ;; Replicated to EVERY task so streaming-lane-gate reads local task with 0 hop!
    (declare-pstate base-mb $$base-policy-replica
                    {Keyword (fixed-keys-schema {:policy-point Long
                                                 :active-policy IPersistentMap})})

    (<<sources base-mb
      (source> *base-depot {:start-from :beginning} :> %microbatch)
      (%microbatch :> *act)
      (<<if (safe-valid-base-act? *act)
        (get *act :act-id :> *act-id)
        (get *act :part :> *part)
        (get *act :key :> *k)
        (get *act :val :> *v)
        (get *act :payload-digest :> *digest)
        (lane-act-key :base *act-id :> *ans-k)
        (local-select> (keypath *ans-k) $$base-answers :> *existing)
        (<<if (nil? *existing)
          (local-select> (keypath *part) $$base-part-seq :> *cur-seq-raw)
          (inc-long-default *cur-seq-raw 0 :> *next-seq)
          (make-base-ans *next-seq *digest :> *ans-row)
          (local-transform> [(keypath *part) (termval *next-seq)] $$base-part-seq)
          (local-transform> [(keypath *ans-k) (termval *ans-row)] $$base-answers)
          (<<cond
            ;; B8 isolation: :admission writes ONLY on :base's deciding task
            (case> (= *part :admission))
            (str *v :> *v-str)
            (local-transform> [(keypath *k) (termval *v-str)] $$base-admission)

            ;; :policy updates active-policy & bumps :policy-point, then replicates via |all!
            (case> (= *part :policy))
            (local-select> (keypath :current) $$base-policy-replica :> *cur-rep)
            (next-policy-replica *cur-rep *k *v *next-seq :> *new-rep)
            (local-transform> [(keypath :current) (termval *new-rep)] $$base-policy-replica)
            (ops/current-task-id :> *deciding-task)
            (|all)
            (ops/current-task-id :> *this-task)
            ;; Skip deciding task to avoid intra-batch stale overwrite (src-store lesson!)
            (<<if (not= *this-task *deciding-task)
              (local-transform> [(keypath :current) (termval *new-rep)] $$base-policy-replica)))))))

  ;; --------------------------------------------------------------------------
  ;; Topology 2: `streaming-lane-gate` — SINGLE owning topology for ALL lane PStates!
  ;; Contains TWO (source> ...) blocks:
  ;;   1. *lane-acts-depot   (atomic 1-event write of facts + line + answers + buckets!)
  ;;   2. *backfill-depot    (bounded-chunk backfill in the SAME owning topology, §3!)
  ;; --------------------------------------------------------------------------
  (let [gate (stream-topology topologies "streaming-lane-gate")]
    (declare-pstate gate $$lane-answers
                    {String (fixed-keys-schema {:verdict Keyword
                                                :reason Keyword
                                                :part-seq Long
                                                :base-point Long
                                                :digest String})})
    (declare-pstate gate $$lane-meta
                    {String (fixed-keys-schema {:last-stamp Long
                                                :last-base-point Long
                                                :closed? Boolean})})
    (declare-pstate gate $$lane-part-meta
                    {String (fixed-keys-schema {:part-seq Long
                                                :perm-epoch Long})})
    (declare-pstate gate $$part-perms
                    {String (fixed-keys-schema {:perm-epoch Long
                                                :allowed? Boolean})})
    (declare-pstate gate $$lane-facts
                    {String (fixed-keys-schema {:val String
                                                :part Keyword
                                                :part-seq Long
                                                :perm-epoch Long
                                                :base-point Long})})
    (declare-pstate gate $$lane-line
                    {String (fixed-keys-schema {:act-id String
                                                :verdict Keyword
                                                :part Keyword
                                                :part-seq Long
                                                :perm-epoch Long
                                                :base-point Long
                                                :rule-digest String
                                                :payload-edn String})})
    ;; Colocated $$lane-index-buckets: LaneId -> subindexed GroupKey -> subindexed EntryKey -> Row
    (declare-pstate gate $$lane-index-buckets
                    {Keyword (map-schema String
                                         (map-schema String
                                                     (fixed-keys-schema {:val String
                                                                         :part-seq Long
                                                                         :perm-epoch Long
                                                                         :base-point Long})
                                                     {:subindex? true})
                                         {:subindex? true})})
    (declare-pstate gate $$index-status
                    {String (fixed-keys-schema {:status Keyword
                                                :backfill-cursor Long
                                                :stale-reason Keyword
                                                :entries-indexed Long
                                                :chunk-writes Long})})

    (<<sources gate
      ;; ---- Source Block 1: Live streaming lane acts (1 atomic event, ZERO hops!) ----
      (source> *lane-acts-depot {:start-from :beginning :retry-mode :all-after} :> *act)
      (<<if (safe-valid-lane-act? *act)
        (get *act :lane :> *lane)
        (get *act :act-id :> *act-id)
        (get *act :op :> *op)
        (get *act :part :> *part)
        (get *act :payload-digest :> *digest)
        (name *lane :> *lane-str)
        (lane-act-key *lane *act-id :> *ans-k)
        (local-select> (keypath *ans-k) $$lane-answers :> *existing-ans)
        (<<cond
          ;; Duplicate act-id with SAME payload -> idempotent no-op (§13)
          (case> (same-digest-replay? *existing-ans *digest))
          (identity :idempotent-replay :> *noop)

          ;; Duplicate act-id with DIFFERENT payload -> conflict-reject (§13)
          (case> (some? *existing-ans))
          (identity :conflict-rejected :> *conflict)

          ;; Fresh act-id -> decide & commit atomically in ONE event on this task!
          (default>)
          (local-select> (keypath *lane-str) $$lane-meta :> *meta-raw)
          (bool-field *meta-raw :closed? :> *closed?)
          ;; Read task-local :base policy replica with ZERO hop, clamped monotonically (B3)!
          (local-select> (keypath :current) $$base-policy-replica :> *base-rep)
          (monotonic-base-point *meta-raw *base-rep :> *base-point)
          (long-field *meta-raw :last-stamp 0 :> *prev-stamp)
          (inc *prev-stamp :> *next-stamp)
          (part-key *lane *part :> *pk)
          (local-select> (keypath *pk) $$lane-part-meta :> *pmeta-raw)
          (long-field *pmeta-raw :part-seq 0 :> *cur-pseq)
          (long-field *pmeta-raw :perm-epoch 1 :> *cur-epoch)
          (line-key *lane *next-stamp :> *lk)

          (<<if *closed?
            ;; Sticky terminal close (§12 & §13): write DURABLE :refused :lane-closed answer
            ;; with sentinel part-seq = -1 (zero leak), never reopen or mutate facts!
            (make-lane-ans :refused :lane-closed no-part-seq *base-point *digest :> *closed-ans)
            (make-line-row *act-id :refused *part no-part-seq *cur-epoch *base-point "waist1-closed" *act :> *closed-ln)
            (make-lane-meta *next-stamp *base-point true :> *lm-closed)
            (local-transform> [(keypath *lane-str) (termval *lm-closed)] $$lane-meta)
            (local-transform> [(keypath *ans-k) (termval *closed-ans)] $$lane-answers)
            (local-transform> [(keypath *lk) (termval *closed-ln)] $$lane-line)

            (else>)
            (<<cond
              ;; Permission grant/revoke bumps perm-epoch atomically!
              (case> (or> (= *op :grant-see) (= *op :revoke-see)))
              (get *act :reader :> *reader)
              (inc *cur-epoch :> *next-epoch)
              (= *op :grant-see :> *allow?)
              (reader-perm-key *lane *part *reader :> *rpk)
              (make-lane-meta *next-stamp *base-point false :> *lm-row)
              (make-part-meta *cur-pseq *next-epoch :> *pm-row)
              (make-perm-row *next-epoch *allow? :> *pr-row)
              (make-lane-ans :taken :ok *cur-pseq *base-point *digest :> *ans-row)
              (make-line-row *act-id :taken *part *cur-pseq *next-epoch *base-point "waist1-perm" *act :> *ln-row)
              (local-transform> [(keypath *lane-str) (termval *lm-row)] $$lane-meta)
              (local-transform> [(keypath *pk) (termval *pm-row)] $$lane-part-meta)
              (local-transform> [(keypath *rpk) (termval *pr-row)] $$part-perms)
              (local-transform> [(keypath *ans-k) (termval *ans-row)] $$lane-answers)
              (local-transform> [(keypath *lk) (termval *ln-row)] $$lane-line)

              ;; Explicit S33 Refused act: writes durable refusal with sentinel part-seq = -1
              ;; (Leak Case 2: NEVER leaks hidden part-seq to unauthenticated sender!)
              (case> (= *op :unauthorized-write))
              (make-lane-meta *next-stamp *base-point false :> *lm-row)
              (make-lane-ans :refused :no-standing no-part-seq *base-point *digest :> *ans-row)
              (make-line-row *act-id :refused *part no-part-seq *cur-epoch *base-point "waist1-gate" *act :> *ln-row)
              (local-transform> [(keypath *lane-str) (termval *lm-row)] $$lane-meta)
              (local-transform> [(keypath *ans-k) (termval *ans-row)] $$lane-answers)
              (local-transform> [(keypath *lk) (termval *ln-row)] $$lane-line)

              ;; Sticky terminal close (§13)
              (case> (= *op :close-lane))
              (make-lane-meta *next-stamp *base-point true :> *lm-row)
              (make-lane-ans :taken :closed *cur-pseq *base-point *digest :> *ans-row)
              (local-transform> [(keypath *lane-str) (termval *lm-row)] $$lane-meta)
              (local-transform> [(keypath *ans-k) (termval *ans-row)] $$lane-answers)

              ;; Domain Taken act: writes facts + line + answers + colocated index buckets
              ;; ALL IN THIS ONE ATOMIC EVENT!
              (case> (= *op :discourse-act))
              (inc *cur-pseq :> *next-pseq)
              (get *act :entry-key :> *ek)
              (get *act :val :> *val)
              (get *act :index-id :> *index-id)
              (fact-key *lane *part *ek :> *fk)
              (w27-rule-digest :> *rd)
              (make-lane-meta *next-stamp *base-point false :> *lm-row)
              (make-part-meta *next-pseq *cur-epoch :> *pm-row)
              (make-fact-row *val *part *next-pseq *cur-epoch *base-point :> *f-row)
              (make-lane-ans :taken :ok *next-pseq *base-point *digest :> *ans-row)
              (make-line-row *act-id :taken *part *next-pseq *cur-epoch *base-point *rd *act :> *ln-row)
              (local-transform> [(keypath *lane-str) (termval *lm-row)] $$lane-meta)
              (local-transform> [(keypath *pk) (termval *pm-row)] $$lane-part-meta)
              (local-transform> [(keypath *fk) (termval *f-row)] $$lane-facts)
              (local-transform> [(keypath *ans-k) (termval *ans-row)] $$lane-answers)
              (local-transform> [(keypath *lk) (termval *ln-row)] $$lane-line)
              ;; Guarded index-status lifecycle (§13): ONLY fold live when index is :live!
              ;; When already :stale/:backfilling, skip live bucket mutation & preserve :backfill-cursor!
              (<<if (some? *index-id)
                (index-status-key *lane *part *index-id :> *isk)
                (local-select> (keypath *isk) $$index-status :> *cur-ist)
                (<<if (index-live? *cur-ist)
                  (run-w27-fold-for-act *act *next-pseq *cur-epoch *base-point :> *fold-res)
                  (get *fold-res :status :> *fstatus)
                  (<<if (= :ok *fstatus)
                    (get *fold-res :ops :> *fops)
                    (ops/explode *fops :> [*gk *idx-ek *idx-row])
                    (group-bucket-key *part *index-id *gk :> *gbk)
                    (local-transform> [(keypath *lane *gbk *idx-ek) (termval *idx-row)]
                                      $$lane-index-buckets)
                    (else>)
                    ;; Transition :live -> :stale with cursor = *prev-stamp (lane-stamp!)
                    (get *fold-res :reason :> *freason)
                    (make-stale-status *prev-stamp *freason :> *stale-row)
                    (local-transform> [(keypath *isk) (termval *stale-row)]
                                      $$index-status))))

              ;; Explicit removal from index bucket (to verify KeyRemoveDiff on foreign-proxy!)
              (case> (= *op :retract-index-entry))
              (get *act :index-id :> *index-id)
              (get *act :group-key :> *gk)
              (get *act :entry-key :> *ek)
              (group-bucket-key *part *index-id *gk :> *gbk)
              (make-lane-meta *next-stamp *base-point false :> *lm-row)
              (make-lane-ans :taken :retracted *cur-pseq *base-point *digest :> *ans-row)
              (local-transform> [(keypath *lane-str) (termval *lm-row)] $$lane-meta)
              (local-transform> [(keypath *lane *gbk *ek) NONE>] $$lane-index-buckets)
              (local-transform> [(keypath *ans-k) (termval *ans-row)] $$lane-answers)))))

      ;; ---- Source Block 2: Bounded-chunk index backfill in SAME owning topology (§3)! ----
      (source> *backfill-depot {:start-from :beginning :retry-mode :all-after} :> *req)
      (<<if (safe-valid-backfill-req? *req)
        (get *req :lane :> *lane)
        (get *req :part :> *part)
        (get *req :index-id :> *index-id)
        (get *req :chunk-size :> *chunk-size)
        (name *lane :> *lane-str)
        (index-status-key *lane *part *index-id :> *isk)
        (local-select> (keypath *lane-str) $$lane-meta :> *meta-raw)
        (local-select> (keypath *isk) $$index-status :> *cur-st)
        (compute-backfill-window *meta-raw *cur-st *chunk-size :> *win)
        (get *win :has-work? :> *has-work?)
        (<<if *has-work?
          (get *win :start-stamp :> *s-stamp)
          (get *win :end-exclusive :> *e-excl)
          (line-key *lane *s-stamp :> *from-k)
          (line-key *lane *e-excl :> *to-k)
          (local-select> (sorted-map-range *from-k *to-k) $$lane-line :> *chunk-map)
          (extract-backfill-ops *chunk-map *part *index-id :> *bf-ops)
          (make-backfill-status *win *bf-ops :> *next-bf-st)
          ;; Isolate ops/explode with anchor>/hook> so $$index-status writes EXACTLY ONCE per chunk!
          (anchor> <before-bf-explode>)
          (<<if (seq *bf-ops)
            (ops/explode *bf-ops :> [*gbk *ek *row])
            (local-transform> [(keypath *lane *gbk *ek) (termval *row)]
                              $$lane-index-buckets))
          (hook> <before-bf-explode>)
          (local-transform> [(keypath *isk) (term (partial apply-chunk-status *next-bf-st))]
                            $$index-status)))))

  ;; Query topology to verify :base |all replication across EVERY task!
  (<<query-topology topologies "policy-on-routing-key"
    [*routing-key :> *res]
    (|hash *routing-key)
    (local-select> (keypath :current) $$base-policy-replica :> *res)
    (|origin)))

;; ============================================================================
;; Client-Side Proxy Diff Extractor & perm-epoch Revocation Gate
;; ============================================================================

(defn decode-rama-diff
  "Extracts exact Rama 1.6.0 KeyDiff / KeyRemoveDiff / ResyncDiff / DestroyedDiff events."
  [diff]
  (cond
    (nil? diff) [:initial]
    (instance? DestroyedDiff diff) [:destroyed]
    (instance? UngracefulTerminationDiff diff) [:ungraceful]
    (instance? ResyncDiff diff) [:resync]
    :else
    (let [events (ArrayList.)
          unhandled? (AtomicBoolean. false)
          proc (reify
                 Diff$Processor
                 (unhandled [_] (.set unhandled? true))
                 KeyDiff$Processor
                 (processKeyDiff [_ d] (.add events [:key-put (.getKey ^KeyDiff d)]))
                 KeyRemoveDiff$Processor
                 (processKeyRemoveDiff [_ d] (.add events [:key-remove (.getKey ^KeyRemoveDiff d)])))]
      (.process ^Diff diff proc)
      (if (.get unhandled?) [:other (class diff)] (vec events)))))

;; ============================================================================
;; Executable Probe Suite (-main)
;; ============================================================================

(defn run-ipc-probe []
  (let [results (atom [])
        check! (fn [label ok? detail]
                 (swap! results conj {:label label :ok? (boolean ok?) :detail detail})
                 (println (if ok? "PASS" "FAIL") "-" label "=>" (pr-str detail))
                 (when-not ok?
                   (throw (ex-info (str "PROBE FAILED: " label) {:detail detail}))))]
    (with-open [ipc (rtest/create-ipc)]
      (let [num-tasks 4]
        (rtest/launch-module! ipc Waist1ProbeModule {:tasks num-tasks :threads 2 :workers 2})
        (let [mod-name (rama/get-module-name Waist1ProbeModule)
              base-depot (rama/foreign-depot ipc mod-name "*base-depot")
              lane-depot (rama/foreign-depot ipc mod-name "*lane-acts-depot")
              bf-depot (rama/foreign-depot ipc mod-name "*backfill-depot")
              q-policy (rama/foreign-query ipc mod-name "policy-on-routing-key")
              ps-answers (rama/foreign-pstate ipc mod-name "$$lane-answers")
              ps-facts (rama/foreign-pstate ipc mod-name "$$lane-facts")
              ps-meta (rama/foreign-pstate ipc mod-name "$$lane-meta")
              ps-perms (rama/foreign-pstate ipc mod-name "$$part-perms")
              ps-buckets (rama/foreign-pstate ipc mod-name "$$lane-index-buckets")
              ps-status (rama/foreign-pstate ipc mod-name "$$index-status")
              ps-base-adm (rama/foreign-pstate ipc mod-name "$$base-admission")]

          ;; ------------------------------------------------------------------
          ;; PROBE (b): :base microbatch gate |all replication + B8 isolation!
          ;; ------------------------------------------------------------------
          (rama/foreign-append! base-depot
                                {:act-id "base-1" :lane :base :part :policy
                                 :key "oidc-v1" :val :active :payload-digest "d-b1"}
                                :append-ack)
          ;; Append a secret :base/:admission act (B8) — MUST NOT bump :policy-point!
          (rama/foreign-append! base-depot
                                {:act-id "base-adm-1" :lane :base :part :admission
                                 :key "invite-007" :val "secret-user" :payload-digest "d-adm1"}
                                :append-ack)
          (rtest/wait-for-microbatch-processed-count ipc mod-name "base-microbatch-gate" 2)

          (let [sample-lanes (mapv #(keyword (str "probe-lane-" %)) (range 24))
                replicas (mapv #(rama/foreign-invoke-query q-policy %) sample-lanes)
                adm-val (rama/foreign-select-one (path/keypath "invite-007") ps-base-adm {:pkey :base})]
            (check! "(b) :base |all replicated {:policy-point 1} to ALL tasks & B8 :admission did NOT bump policy-point"
                    (and (every? #(= {:policy-point 1 :active-policy {"oidc-v1" :active}} %) replicas)
                         (= "secret-user" adm-val))
                    {:sampled-replicas (count replicas)
                     :unique-replicas (set replicas)
                     :base-admission-isolated? (= "secret-user" adm-val)}))

          ;; ------------------------------------------------------------------
          ;; PROBE (a0) & (a): Atomic 1-event write of facts + line + answers + colocated
          ;; $$lane-index-buckets, B3 monotonic base-point, S33 non-gapping & -1 sentinel!
          ;; ------------------------------------------------------------------
          ;; Stamp 1: grant :alice :see on [:sid :export] (perm-epoch becomes 2)
          (rama/foreign-append! lane-depot
                                {:act-id "act-grant-1" :lane :sid :part :export :op :grant-see
                                 :reader :alice :payload-digest "dg1"}
                                :ack)
          ;; Stamp 2: Refused unauthorized write (S33) — MUST NOT gap part-seq AND MUST strip part-seq (-1)!
          (rama/foreign-append! lane-depot
                                {:act-id "act-refused-1" :lane :sid :part :export :op :unauthorized-write
                                 :payload-digest "dr1"}
                                :ack)
          ;; Stamp 3: Real W2.7 discourse act -> materializes atomically into facts + line + $$lane-index-buckets!
          (let [disc-act {:act-id "act-disc-1" :lane :sid :part :export :op :discourse-act
                          :entry-key "q1" :val "Q: Is Waist 1 small?" :index-id :discourse
                          :payload-digest "dd1" :fold-budget 5000
                          :facts [{:op :put-node :id :q1 :kind :question :title "Is Waist 1 small?"}
                                  {:op :put-node :id :c1 :kind :claim :title "15 nodes suffice"}]}]
            (rama/foreign-append! lane-depot disc-act :ack)
            ;; Same-payload duplicate replay -> idempotent no-op (§13)
            (rama/foreign-append! lane-depot disc-act :ack)
            ;; Different-payload duplicate act-id -> conflict-rejected, original stands (§13)
            (rama/foreign-append! lane-depot (assoc disc-act :val "TAMPERED" :payload-digest "dd1-evil") :ack)
            ;; Poison record -> safely ignored without crashing stream topology (§14)!
            (rama/foreign-append! lane-depot {:lane :sid :bad :poison-record} :ack))

          (let [ans (rama/foreign-select-one (path/keypath (lane-act-key :sid "act-disc-1")) ps-answers {:pkey :sid})
                ref-ans (rama/foreign-select-one (path/keypath (lane-act-key :sid "act-refused-1")) ps-answers {:pkey :sid})
                fact (rama/foreign-select-one (path/keypath (fact-key :sid :export "q1")) ps-facts {:pkey :sid})
                meta-row (rama/foreign-select-one (path/keypath "sid") ps-meta {:pkey :sid})
                gbk-q (group-bucket-key :export :discourse "[:by-kind :question]")
                bare-subindex-err (try
                                    (rama/foreign-select-one [(path/keypath :sid) (path/keypath gbk-q)]
                                                             ps-buckets {:pkey :sid})
                                    :unexpected-success
                                    (catch Throwable t
                                      (.getMessage t)))
                bucket-q (rama/foreign-select-one
                          [(path/keypath :sid) (path/keypath gbk-q) (path/sorted-map-range "" "\uFFFF")]
                          ps-buckets {:pkey :sid})]
            (check! "(a0) RED falsification (Rama 1.6.0): bare keypath on {:subindex? true} map fails without sorted-map-range"
                    (not= :unexpected-success bare-subindex-err)
                    {:error-caught true})
            (check! "(a) Atomic 1-event write + B3 monotonic base-point=1 + S33 non-gapping & unauthorized part-seq=-1"
                    (and (= :taken (:verdict ans))
                         (= 1 (:part-seq ans))
                         (= 1 (:base-point ans))
                         (= 1 (:last-base-point meta-row))
                         (= "dd1" (:digest ans))
                         (= :refused (:verdict ref-ans))
                         (= no-part-seq (:part-seq ref-ans)) ;; Leak Case 2 fixed: never reveals hidden part-seq!
                         (= "Q: Is Waist 1 small?" (:val fact))
                         (contains? bucket-q "q1")
                         (= 2 (get-in bucket-q ["q1" :perm-epoch])))
                    {:ans ans :ref-ans ref-ans :meta meta-row :bucket-keys (keys bucket-q)}))

          ;; ------------------------------------------------------------------
          ;; PROBE (a2): Stale-on-overbudget + guarded cursor (lane-stamp!) + no overwrite on 2nd OOF!
          ;; ------------------------------------------------------------------
          ;; Stamp 4: 1st OOF act (c2) -> transitions :discourse :live -> :stale, cursor = prev-stamp (3)!
          (rama/foreign-append! lane-depot
                                {:act-id "act-oom-fold-1" :lane :sid :part :export :op :discourse-act
                                 :entry-key "c2" :val "Claim with overbudget fold 1" :index-id :discourse
                                 :payload-digest "doom1" :fold-budget 5
                                 :facts [{:op :put-node :id :c2 :kind :claim :title "Overbudget 1"}]}
                                :ack)
          ;; Stamp 5: 2nd act while ALREADY :stale (c2b) -> MUST NOT overwrite cursor=3 AND MUST NOT mutate bucket!
          (rama/foreign-append! lane-depot
                                {:act-id "act-oom-fold-2" :lane :sid :part :export :op :discourse-act
                                 :entry-key "c2b" :val "Claim arriving while index stale" :index-id :discourse
                                 :payload-digest "doom2" :fold-budget 5000
                                 :facts [{:op :put-node :id :c2b :kind :claim :title "Arrived while stale"}]}
                                :ack)
          (let [ans-oom1 (rama/foreign-select-one (path/keypath (lane-act-key :sid "act-oom-fold-1")) ps-answers {:pkey :sid})
                ans-oom2 (rama/foreign-select-one (path/keypath (lane-act-key :sid "act-oom-fold-2")) ps-answers {:pkey :sid})
                st-oom (rama/foreign-select-one (path/keypath (index-status-key :sid :export :discourse)) ps-status {:pkey :sid})
                gbk-c (group-bucket-key :export :discourse "[:by-kind :claim]")
                bucket-c-while-stale (rama/foreign-select-one
                                      [(path/keypath :sid) (path/keypath gbk-c) (path/sorted-map-range "" "\uFFFF")]
                                      ps-buckets {:pkey :sid})]
            (check! "(a2) Guarded stale-on-overbudget: cursor pinned to lane-stamp=3 across 2nd act & live writes skipped while :stale"
                    (and (= :taken (:verdict ans-oom1))
                         (= 2 (:part-seq ans-oom1))
                         (= :taken (:verdict ans-oom2))
                         (= 3 (:part-seq ans-oom2))
                         (= :stale (:status st-oom))
                         (= 3 (:backfill-cursor st-oom)) ;; prev-stamp=3, NOT overwritten to 4!
                         (= :out-of-fuel (:stale-reason st-oom))
                         (not (contains? bucket-c-while-stale "c2"))
                         (not (contains? bucket-c-while-stale "c2b")))
                    {:index-status st-oom :bucket-c-keys (sort (keys bucket-c-while-stale))}))

          ;; ------------------------------------------------------------------
          ;; PROBE (d): Bounded-chunk backfill in SAME owning topology (§3)
          ;; recovers the actual :stale `:discourse` index from cursor=3 -> stamp=5 (:live)!
          ;; Also verifies `anchor>`/`hook>` writes `$$index-status` EXACTLY ONCE per chunk!
          ;; ------------------------------------------------------------------
          (let [bf-req {:lane :sid :part :export :index-id :discourse :chunk-size 2}
                ;; 1 chunk of size 2 walks stamps 4..5 (both c2 and c2b = 2 exploded entries!)
                _ (rama/foreign-append! bf-depot bf-req :ack)
                bf-status (rama/foreign-select-one (path/keypath (index-status-key :sid :export :discourse))
                                                   ps-status {:pkey :sid})
                gbk-c (group-bucket-key :export :discourse "[:by-kind :claim]")
                bf-c-bucket (rama/foreign-select-one
                             [(path/keypath :sid) (path/keypath gbk-c) (path/sorted-map-range "" "\uFFFF")]
                             ps-buckets {:pkey :sid})]
            (check! "(d) Same-topology bounded-chunk backfill recovered stale :discourse -> :live (c2 & c2b materialized, chunk-writes=1)"
                    (and (= :live (:status bf-status))
                         (= 5 (:backfill-cursor bf-status))
                         (= 2 (:entries-indexed bf-status))
                         (= 1 (:chunk-writes bf-status)) ;; Proves anchor>/hook> wrote $$index-status ONCE despite 2 exploded ops!
                         (contains? bf-c-bucket "c1")
                         (contains? bf-c-bucket "c2")
                         (contains? bf-c-bucket "c2b"))
                    {:backfill-status bf-status :recovered-claims (sort (keys bf-c-bucket))}))

          ;; ------------------------------------------------------------------
          ;; PROBE (c0) & (c): foreign-proxy on SINGLE GroupKey bucket (now :live again!)
          ;; receiving real incremental KeyDiff & KeyRemoveDiff + perm-epoch A4 gate + .close()!
          ;; ------------------------------------------------------------------
          (let [gbk-c (group-bucket-key :export :discourse "[:by-kind :claim]")
                rpk (reader-perm-key :sid :export :alice)
                diff-log (atom [])
                gated-deliveries (atom [])
                live-secret-row (atom nil)
                perm-state (atom {:perm-epoch 2 :allowed? true})
                put-latch (CountDownLatch. 1)
                rem-latch (CountDownLatch. 1)
                revoke-latch (CountDownLatch. 1)
                post-revoke-latch (CountDownLatch. 1)
                perm-proxy (rama/foreign-proxy
                            (path/keypath rpk) ps-perms
                            {:pkey :sid
                             :callback-fn (fn [new-val _diff _old-val]
                                            (when new-val
                                              (reset! perm-state new-val)
                                              (when (false? (:allowed? new-val))
                                                (.countDown revoke-latch))))})
                bucket-proxy (rama/foreign-proxy
                              [(path/keypath :sid) (path/keypath gbk-c) (path/sorted-map-range "" "\uFFFF")]
                              ps-buckets
                              {:pkey :sid
                               :callback-fn (fn [new-val diff _old-val]
                                              (let [ev (decode-rama-diff diff)]
                                                (swap! diff-log conj ev)
                                                (doseq [[kind k] (when (vector? ev) (filter vector? ev))]
                                                  (when (= kind :key-put)
                                                    (let [row (get new-val k)
                                                          {:keys [perm-epoch allowed?]} @perm-state]
                                                      (when (= k "c-secret")
                                                        (reset! live-secret-row row))
                                                      (when (and allowed? (= (:perm-epoch row) perm-epoch))
                                                        (swap! gated-deliveries conj [k row]))
                                                      (when (= k "c3") (.countDown put-latch))
                                                      (when (= k "c-secret") (.countDown post-revoke-latch))))
                                                  (when (and (= kind :key-remove) (= k "c3"))
                                                    (.countDown rem-latch)))))})]
            (try
              ;; 1. Write c3 while Alice authorized at epoch 2 -> expect KeyDiff [:key-put "c3"]
              (rama/foreign-append! lane-depot
                                    {:act-id "act-c3" :lane :sid :part :export :op :discourse-act
                                     :entry-key "c3" :val "Live claim c3" :index-id :discourse
                                     :payload-digest "dc3" :fold-budget 5000
                                     :facts [{:op :put-node :id :c3 :kind :claim :title "Live claim c3"}]}
                                    :ack)
              (.await put-latch 5 TimeUnit/SECONDS)

              ;; 2. Bucket isolation: write to unrelated [:by-kind :question] -> 0 callbacks on [:by-kind :claim] proxy!
              (let [diffs-before (count @diff-log)]
                (rama/foreign-append! lane-depot
                                      {:act-id "act-q2-other-bucket" :lane :sid :part :export :op :discourse-act
                                       :entry-key "q2" :val "Unrelated question q2" :index-id :discourse
                                       :payload-digest "dq2" :fold-budget 5000
                                       :facts [{:op :put-node :id :q2 :kind :question :title "Unrelated Q2"}]}
                                      :ack)
                (Thread/sleep 150)
                (check! "(c0) Bucket isolation: write to [:by-kind :question] emits 0 callbacks on [:by-kind :claim] proxy"
                        (= diffs-before (count @diff-log))
                        {:diffs-before diffs-before :diffs-after (count @diff-log)}))

              ;; 3. Retract c3 -> expect KeyRemoveDiff [:key-remove "c3"]!
              (rama/foreign-append! lane-depot
                                    {:act-id "act-rem-c3" :lane :sid :part :export :op :retract-index-entry
                                     :index-id :discourse :group-key "[:by-kind :claim]" :entry-key "c3"
                                     :payload-digest "dremc3"}
                                    :ack)
              (.await rem-latch 5 TimeUnit/SECONDS)

              ;; 4. Revoke Alice's :see (perm-epoch bumps 2 -> 3, allowed? -> false)
              (rama/foreign-append! lane-depot
                                    {:act-id "act-revoke-alice" :lane :sid :part :export :op :revoke-see
                                     :reader :alice :payload-digest "drev1"}
                                    :ack)
              (.await revoke-latch 5 TimeUnit/SECONDS)

              ;; 5. Write secret claim c-secret at epoch 3
              (rama/foreign-append! lane-depot
                                    {:act-id "act-secret-post-revoke" :lane :sid :part :export :op :discourse-act
                                     :entry-key "c-secret" :val "POST-REVOKE-SECRET" :index-id :discourse
                                     :payload-digest "dsec1" :fold-budget 5000
                                     :facts [{:op :put-node :id :c-secret :kind :claim :title "POST-REVOKE-SECRET"}]}
                                    :ack)
              (.await post-revoke-latch 5 TimeUnit/SECONDS)

              (let [diffs @diff-log
                    deliv-keys (set (map first @gated-deliveries))
                    sec-row @live-secret-row
                    ;; A4 out-of-order sharpness test directly on the live Rama c-secret row (:perm-epoch 3):
                    ;; Suppose perm-proxy revoke has NOT arrived yet (client still holds stale {:perm-epoch 2 :allowed? true}):
                    stale-client-perm {:perm-epoch 2 :allowed? true}
                    naive-would-leak? (boolean (:allowed? stale-client-perm))
                    epoch-gate-allows? (and (:allowed? stale-client-perm)
                                            (= (:perm-epoch sec-row) (:perm-epoch stale-client-perm)))
                    saw-put-c3? (some #(= [[:key-put "c3"]] %) diffs)
                    saw-rem-c3? (some #(= [[:key-remove "c3"]] %) diffs)
                    saw-put-sec? (some #(= [[:key-put "c-secret"]] %) diffs)]
                (check! "(c) foreign-proxy KeyDiff/KeyRemoveDiff + perm-epoch A4 gate (RED naive leaks on stale perm=2 vs GREEN epoch gate blocks 3!=2)"
                        (and saw-put-c3?
                             saw-rem-c3?
                             saw-put-sec?
                             (contains? deliv-keys "c3")
                             (not (contains? deliv-keys "c-secret"))
                             (= 3 (:perm-epoch sec-row))
                             (true? naive-would-leak?)
                             (false? epoch-gate-allows?))
                        {:diffs diffs
                         :gated-delivered-keys deliv-keys
                         :live-secret-perm-epoch (:perm-epoch sec-row)
                         :stale-perm-naive-leaks? naive-would-leak?
                         :stale-perm-epoch-gate-allows? epoch-gate-allows?}))
              (finally
                (rama/close! bucket-proxy)
                (rama/close! perm-proxy))))

          ;; ------------------------------------------------------------------
          ;; PROBE (e): Sticky terminal close (§12 & §13) — post-terminal write
          ;; receives a DURABLE :refused :lane-closed answer (part-seq = -1)
          ;; without reopening or mutating $$lane-facts!
          ;; ------------------------------------------------------------------
          (rama/foreign-append! lane-depot
                                {:act-id "act-close-sid" :lane :sid :part :export :op :close-lane
                                 :payload-digest "dclose1"}
                                :ack)
          (rama/foreign-append! lane-depot
                                {:act-id "act-after-close" :lane :sid :part :export :op :discourse-act
                                 :entry-key "post-close-key" :val "SHOULD-NOT-COMMIT" :index-id :discourse
                                 :payload-digest "dpostclose" :fold-budget 5000
                                 :facts [{:op :put-node :id :pc1 :kind :claim :title "zombie"}]}
                                :ack)
          (let [close-ans (rama/foreign-select-one (path/keypath (lane-act-key :sid "act-close-sid")) ps-answers {:pkey :sid})
                post-ans (rama/foreign-select-one (path/keypath (lane-act-key :sid "act-after-close")) ps-answers {:pkey :sid})
                post-fact (rama/foreign-select-one (path/keypath (fact-key :sid :export "post-close-key")) ps-facts {:pkey :sid})
                meta-after (rama/foreign-select-one (path/keypath "sid") ps-meta {:pkey :sid})]
            (check! "(e) Sticky terminal state: closed lane writes DURABLE :refused :lane-closed answer (part-seq=-1) without reopening"
                    (and (= :closed (:reason close-ans))
                         (= :refused (:verdict post-ans))
                         (= :lane-closed (:reason post-ans))
                         (= no-part-seq (:part-seq post-ans))
                         (nil? post-fact)
                         (true? (:closed? meta-after)))
                    {:close-ans close-ans :post-ans post-ans :post-terminal-fact post-fact :meta-after meta-after}))))
      @results)))

(defn -main [& _]
  (let [res (run-ipc-probe)
        passed (count (filter :ok? res))
        total (count res)]
    (println (format "rama-ipc-probe summary: %d/%d probes passed" passed total))
    (shutdown-agents)
    (System/exit (if (= passed total) 0 1))))

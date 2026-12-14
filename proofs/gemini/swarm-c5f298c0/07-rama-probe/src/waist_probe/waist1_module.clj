(ns waist-probe.waist1-module
  "Repaired & Red-Team-Hardened Waist-1 + Day-1 Waist-2 Rama 1.6.0 Module (`Waist1Store`):
  - Natural top-level `*lkey` PState partition alignment across all lane PStates (`[R6]`),
    requiring zero `{:pkey}` overrides on `foreign-select` or `foreign-proxy` and surviving task rescaling.
  - Subindexed `$$lane-cas`, `$$lane-consumed` (vouchers, watches, & permission-UUID tombstones),
    `$$lane-answers`, `$$lane-line`, `$$part-places`, `$$part-log`, `$$index-meta`, and
    `$$index-buckets` (`<= 64` items/page), plus hard caps on all `$$lane-meta` maps (`[R9]`).
  - Blocks `:holder-pub-b64` key overwrite (`[R2]`), `A5` sub-lend chain escape (`[R3]`),
    `:source-public?` wakeup taint spoofing & fail-open taint cap (`[R4]`), draft `clearance-floor`
    custom-part & unilateral-clear laundering (`[R5]`), poison-record uncaught throws (`[R7]`),
    zero-signature `:base/genesis` (`[R8]`), and rebuild divergence (`[R11]`)."
  (:require [clojure.set :as set]
            [com.rpl.rama :as rama :refer [defmodule declare-depot declare-pstate
                                           microbatch-topology stream-topology
                                           <<sources <<query-topology source>
                                           local-select> local-transform>
                                           <<if <<cond case> default> else>
                                           loop<- continue> |all |hash |origin
                                           hash-by map-schema set-schema
                                           set-launch-module-dynamic-option!]]
            [com.rpl.rama.ops :as ops]
            [com.rpl.rama.path :as path]
            [com.rpl.rama.test :as rtest]
            [waist-probe.edge :as edge]
            [waist-probe.eval15 :as eval15])
  (:import [clojure.lang IPersistentMap Keyword]
           [java.util UUID]))

;; ---------------------------------------------------------------------------
;; Hard Collection Bounds on Non-Subindexed `$$lane-meta` Maps (`[R9]`)
;; ---------------------------------------------------------------------------

(def ^:const max-lane-owners 32)
(def ^:const max-active-perms 32)
(def ^:const max-lane-keys 64)
(def ^:const max-lane-releases 32)
(def ^:const max-lane-validators 16)
(def ^:const max-lane-indexes 16)
(def ^:const max-lane-parts 64)
(def ^:const max-run-taints 64)
(def ^:const max-inbox-senders 128)
(def ^:const max-bucket-entries 64)

;; ---------------------------------------------------------------------------
;; Deterministic Operator Boundary Key (Never 1, H1, H4, `[R4]`, `[R5]`)
;; ---------------------------------------------------------------------------

(defonce operator-keypair (edge/generate-keypair :ed25519))

(defn seal-boundary-fact
  [payload]
  {:payload payload
   :op-pub (:pub-b64 operator-keypair)
   :op-sig (edge/sign-value :ed25519 (:priv operator-keypair) payload)})

(defn valid-boundary-seal?
  [sealed expected-pub-b64]
  (and (map? sealed)
       (string? expected-pub-b64)
       (= expected-pub-b64 (:op-pub sealed))
       (string? (:op-sig sealed))
       (edge/verify-value-sig? :ed25519 expected-pub-b64 (:payload sealed) (:op-sig sealed))))

;; ---------------------------------------------------------------------------
;; Naturally Partition-Aligned Keys (`[R6]`: Top-Level Key Is ALWAYS `lkey`)
;; ---------------------------------------------------------------------------

(defn lane-routing-key
  "Deterministic non-nil String hash key for depot partitioning and ALL top-level PState keys."
  ^String [lane]
  (if (edge/valid-id? lane)
    (pr-str lane)
    "__stray__"))

(defn extract-lane-key
  "Top-level depot partitioner extractor ($rama-pitfalls #10)."
  ^String [record]
  (if (and (map? record) (not (sorted? record)))
    (lane-routing-key (:lane record))
    "__stray__"))

(defn act-subkey
  "Subindex key under top-level `lkey` in `$$lane-answers` / `$$base-answers`."
  ^String [act-uuid]
  (str act-uuid))

(defn part-place-subkey
  "Subindex key under top-level `lkey` in `$$part-places`."
  ^String [part e k]
  (str (pr-str part) "|" (pr-str e) "|" (pr-str k)))

(defn part-log-subkey
  "Lexicographically ordered subindex key under top-level `lkey` in `$$part-log`."
  ^String [part ^long part-seq]
  (format "%s|%019d" (pr-str part) part-seq))

(defn part-idx-subkey
  "Subindex key under top-level `lkey` in `$$index-meta`."
  ^String [part index-id]
  (str (pr-str part) "|" (pr-str index-id)))

(defn part-idx-bucket-subkey
  "Subindex key under top-level `lkey` in `$$index-buckets` (`[R6]` + `$rama-pitfalls` #8)."
  ^String [part index-id bucket-key]
  (str (pr-str part) "|" (pr-str index-id) "|" (pr-str bucket-key)))

(defn consumed-voucher-key ^String [vid] (str "v|" (str vid)))
(defn consumed-watch-key   ^String [w4]  (str "w|" (pr-str w4)))
(defn consumed-perm-key    ^String [pid] (str "p|" (str pid)))

;; ---------------------------------------------------------------------------
;; Total Schema & Poison-Record Type Predicates (`[R7]`)
;; ---------------------------------------------------------------------------

(defn valid-bp?
  "True iff `bp` is a well-typed `[genesis-keyword non-neg-int]` base-point."
  [bp]
  (and (vector? bp)
       (= 2 (count bp))
       (keyword? (first bp))
       (int? (second bp))
       (>= (long (second bp)) 0)))

(defn bp-leq?
  "Total, exception-free causal DAG check `bp-a <= bp-b` (`[R7]`, `A1.6`, `A3.4`)."
  [bp-a bp-b bp-b-ancestors]
  (cond
    (nil? bp-a) true
    (not (and (valid-bp? bp-a) (valid-bp? bp-b))) false
    (= bp-a bp-b) true
    :else
    (let [[ga sa] bp-a
          [gb sb] bp-b]
      (if (= ga gb)
        (<= (long sa) (long sb))
        (let [merged-s (when (map? bp-b-ancestors) (get bp-b-ancestors ga))]
          (and (int? merged-s) (<= (long sa) (long merged-s))))))))

(defn valid-owners-map?
  [owners]
  (and (map? owners)
       (not (sorted? owners))
       (pos? (count owners))
       (<= (count owners) max-lane-owners)
       (every? (fn [[p pub]]
                 (and (keyword? p) (string? pub) (pos? (.length ^String pub))))
               owners)))

;; ---------------------------------------------------------------------------
;; Permission Chain, Transitive Ancestry, Clearance, & Signature Helpers
;; ---------------------------------------------------------------------------

(defn- party-kind
  [p]
  (when (keyword? p)
    (let [nm (name p)]
      (cond
        (= p :anyone) :anyone
        (= p :anyone-signed-in) :anyone-signed-in
        (.startsWith nm "person.") :person
        (.startsWith nm "agent.")  :agent
        (.startsWith nm "run.")    :run
        :else :other))))

(defn raw-perm-ancestors
  "Returns set of all ancestor permission UUIDs above `perm-id` (including `perm-id`),
  bounded to 32 hops."
  [perms-map perm-id]
  (loop [curr perm-id
         depth 0
         acc #{}]
    (if (or (nil? curr) (> depth 32) (contains? acc curr))
      acc
      (if-let [p (get perms-map curr)]
        (recur (:lent-from p) (inc depth) (conj acc curr))
        (conj acc curr)))))

(defn prune-revoked-tree
  "Deactivates `target-pid` and every transitive `:lent-from` descendant (`[R3]`), then
  prunes all inactive permissions from `perms-map` so `$$lane-meta` stays bounded (`[R9]`),
  returning `[clean-perms-map affected-parts-set pruned-uuids-vec]`."
  [perms-map target-pid all-lane-parts]
  (let [[active-m affected pruned]
        (reduce-kv
         (fn [[am aff pr] pid p]
           (let [anc (raw-perm-ancestors perms-map pid)]
             (if (or (not (:active? p)) (contains? anc target-pid))
               (let [pts (if (= :all (:parts p)) (set all-lane-parts) (set (:parts p)))]
                 [am (into aff pts) (conj pr pid)])
               [(assoc am pid p) aff pr])))
         [{} #{} []]
         perms-map)]
    [active-m affected pruned]))

(defn effective-perm-rights
  [perms-map perm-id active-verifiers]
  (loop [curr-id perm-id
         depth 0
         allows nil
         parts nil
         chain-ids #{}]
    (cond
      (> depth 32)
      {:ok? false :reason :lend-chain-too-deep}

      (contains? chain-ids curr-id)
      {:ok? false :reason :lend-chain-cycle}

      :else
      (let [p (get perms-map curr-id)]
        (cond
          (nil? p)
          {:ok? false :reason :permission-not-found}

          (not (:active? p))
          {:ok? false :reason :permission-ended}

          (and (some? (:auth-verifier p))
               (not= :core-key (:auth-verifier p))
               (not (contains? active-verifiers (:auth-verifier p))))
          {:ok? false :reason :auth-verifier-revoked}

          :else
          (let [allows' (if (nil? allows) (:allows p) (set/intersection allows (:allows p)))
                parts'  (cond
                          (nil? parts) (:parts p)
                          (= :all parts) (:parts p)
                          (= :all (:parts p)) parts
                          :else (set/intersection parts (:parts p)))
                chain'  (conj chain-ids curr-id)]
            (if-let [parent (:lent-from p)]
              (recur parent (inc depth) allows' parts' chain')
              {:ok? true
               :allows allows'
               :parts parts'
               :root-holder (:holder p)
               :chain-ids chain'})))))))

(defn part-covered?
  [parts-spec part]
  (or (= :all parts-spec)
      (and (set? parts-spec) (contains? parts-spec part))))

(def ^:private allowed-perm-rights #{:see :write :append-own :give})

(defn effective-part-floor
  "Returns the effective `clearance-floor` of `part` on `lane-meta` (`[R5]`):
  any uninitialized/custom part inherits `(:lane-clearance-floor lane-meta #{})`!"
  [lane-meta part]
  (let [lane-floor (set (:lane-clearance-floor lane-meta #{}))]
    (if-let [pm (get-in lane-meta [:parts part])]
      (set (:clearance-floor pm lane-floor))
      lane-floor)))

(defn all-lane-floors
  "Returns the union of `:lane-clearance-floor` and all part `:clearance-floor`s on `lane-meta` (`[R13]`)."
  [lane-meta]
  (reduce (fn [acc [pt _]]
            (into acc (effective-part-floor lane-meta pt)))
          (set (:lane-clearance-floor lane-meta #{}))
          (:parts lane-meta)))

(defn validate-and-sanitize-initial-perms
  "`[R12]`: Validates every entry of `:birth` `:initial-perms` with the exact `:perm/grant`
  rules (no `:owner` right, lent `:agent`/`:run` chains `<= 32` hops acyclic & non-widening,
  never trusts caller `:floor-cleared?`, and enforces `clearance-floor` attestation)."
  [init-perms lane who owners floor active-verifiers]
  (if-not (and (map? init-perms)
               (not (sorted? init-perms))
               (<= (count init-perms) max-active-perms))
    {:ok? false :reason :malformed-initial-perms}
    (let [pass1
          (reduce-kv
           (fn [acc pid p]
             (if-not (and (uuid? pid)
                          (map? p)
                          (not (sorted? p))
                          (= pid (:id p))
                          (keyword? (:holder p))
                          (not= :system (:holder p))
                          (set? (:allows p))
                          (pos? (count (:allows p)))
                          (set/subset? (:allows p) allowed-perm-rights)
                          (or (= :all (:parts p))
                              (and (set? (:parts p))
                                   (pos? (count (:parts p)))
                                   (every? edge/valid-id? (:parts p)))))
               (reduced {:ok? false :reason :invalid-initial-perm-record})
               (let [target-h (:holder p)
                     lf (:lent-from p)
                     av (:auth-verifier p :core-key)
                     floor-ok?
                     (or (empty? floor)
                         (and (not (contains? #{:anyone :anyone-signed-in} target-h))
                              (or (contains? owners target-h)
                                  (and (valid-boundary-seal? (:floor-grant-seal p) (:pub-b64 operator-keypair))
                                       (= {:action :allow-floored-grant
                                           :lane lane :holder target-h :floor floor}
                                          (get-in p [:floor-grant-seal :payload]))))))]
                 (cond
                   (and (some? lf) (or (not (uuid? lf)) (= lf pid) (not (contains? init-perms lf))))
                   (reduced {:ok? false :reason :invalid-initial-perm-lent-from})

                   (and (contains? #{:agent :run} (party-kind target-h)) (nil? lf))
                   (reduced {:ok? false :reason :agent-or-run-must-be-lent})

                   (not (or (= :core-key av) (string? av)))
                   (reduced {:ok? false :reason :invalid-initial-perm-verifier})

                   (not floor-ok?)
                   (reduced {:ok? false :reason :clearance-floor-blocks-initial-perm})

                   :else
                   (assoc acc pid {:id pid
                                   :holder target-h
                                   :allows (:allows p)
                                   :parts (:parts p)
                                   :given-by who
                                   :lent-from lf
                                   :floor-cleared? (boolean (seq floor))
                                   :auth-verifier av
                                   :active? true})))))
           {}
           init-perms)]
      (if (false? (:ok? pass1))
        pass1
        (let [chain-err
              (some (fn [[pid p]]
                      (let [eff (effective-perm-rights pass1 pid active-verifiers)]
                        (cond
                          (not (:ok? eff))
                          (:reason eff)

                          (some? (:lent-from p))
                          (let [parent (get pass1 (:lent-from p))]
                            (when-not (and (set/subset? (:allows p) (:allows parent))
                                           (or (= :all (:parts parent))
                                               (and (set? (:parts p))
                                                    (set/subset? (:parts p) (:parts parent)))))
                              :initial-perm-widens-parent))

                          :else nil)))
                    pass1)]
          (if chain-err
            {:ok? false :reason chain-err}
            {:ok? true :perms pass1}))))))

(defn holder-see-parts
  [lane-meta asker active-verifiers]
  (if (or (nil? lane-meta) (get-in lane-meta [:gov :closed?]))
    #{}
    (let [owners (get-in lane-meta [:gov :owners] {})
          is-owner? (contains? owners asker)]
      (if is-owner?
        (let [all-pts (into #{:private :export :inbox} (keys (:parts lane-meta)))
              cleared-owners (get-in lane-meta [:gov :floor-cleared-owners] (set (keys owners)))]
          (if (contains? cleared-owners asker)
            all-pts
            (into #{} (remove #(seq (effective-part-floor lane-meta %))) all-pts)))
        (let [perms (:perms lane-meta {})]
          (reduce-kv
           (fn [acc pid p]
             (if (and (:active? p)
                      (or (= asker (:holder p))
                          (= :anyone (:holder p))
                          (and (= :anyone-signed-in (:holder p))
                               (contains? #{:person :agent :run} (party-kind asker)))))
               (let [eff (effective-perm-rights perms pid active-verifiers)]
                 (if (and (:ok? eff) (contains? (:allows eff) :see))
                   (let [cand-parts (if (= :all (:parts eff))
                                      (into #{:private :export :inbox} (keys (:parts lane-meta)))
                                      (set (:parts eff)))
                         chain-cleared? (and (seq (:chain-ids eff))
                                             (every? #(:floor-cleared? (get perms %)) (:chain-ids eff)))
                         ;; `[R5]`, `[R12]`, `[R13]`: Non-owner holders cannot see floored parts
                         ;; unless every hop in the grant chain was floor-attested (`:floor-cleared? true`)!
                         usable-parts (if chain-cleared?
                                        cand-parts
                                        (into #{}
                                              (remove #(seq (effective-part-floor lane-meta %)))
                                              cand-parts))]
                     (into acc usable-parts))
                   acc))
               acc))
           #{}
           perms))))))

(defn public-part?
  [lane-meta part active-verifiers]
  (and (empty? (effective-part-floor lane-meta part))
       (contains? (holder-see-parts lane-meta :anyone active-verifiers) part)))

(defn effective-key-registry
  "`[R2]`: Owner keys in `[:gov :owners]` ALWAYS take precedence over `:keys` and can
  never be shadowed or overwritten by `:perm/grant`."
  [lane-meta]
  (merge (:keys lane-meta {}) (get-in lane-meta [:gov :owners] {})))

(defn verify-act-signatures
  [act key-registry]
  (let [unsigned (dissoc act :signers :door-time)
        sigs (:signers act)]
    (if-not (and (map? sigs) (not (sorted? sigs)) (map? key-registry))
      #{}
      (reduce-kv
       (fn [acc principal sig-b64]
         (let [pub (get key-registry principal)]
           (if (and (keyword? principal)
                    (string? pub)
                    (string? sig-b64)
                    (edge/verify-value-sig? :ed25519 pub unsigned sig-b64))
             (conj acc principal)
             acc)))
       #{}
       sigs))))

;; ---------------------------------------------------------------------------
;; Bucket Page & Topology Helpers
;; ---------------------------------------------------------------------------

(defn apply-bucket-mutations
  "`[R14]`: Stores plain canonical hash-maps `{}` in `$$index-buckets` (zero closure
  comparators / `PersistentTreeMap`s) with deterministic `pr-str` eviction at 64 entries."
  [old-page mutations ^long part-seq ^long rev-seq]
  (let [raw-items (:items old-page)
        base-items (if (and (map? raw-items) (not (sorted? raw-items)))
                     raw-items
                     (into {} raw-items))
        updated (reduce (fn [m [op ek ev]]
                          (case op
                            :put (if (and (not (contains? m ek)) (>= (count m) max-bucket-entries))
                                   (let [evict-k (first (sort-by pr-str (keys m)))]
                                     (-> (dissoc m evict-k)
                                         (assoc ek ev)))
                                   (assoc m ek ev))
                            :del (dissoc m ek)
                            m))
                        base-items
                        mutations)]
    {:at-part-seq part-seq
     :rev-seq rev-seq
     :items updated}))

(defn apply-bucket-spec
  [bspec old-page]
  (apply-bucket-mutations old-page (:ops bspec) (:part-seq bspec) (:rev-seq bspec)))

(defn make-bucket-updater
  [bspec]
  (fn [old-page]
    (apply-bucket-spec bspec old-page)))

(defn compute-lane-rights
  "`[R5]`, `[R13]`: Single-task `lane-rights` check honoring `effective-part-floor` for both
  floor-attested owners and floor-attested non-owner grants (`:floor-cleared? true`)."
  [part asker lmeta bhead]
  (let [active-v (:active-verifiers bhead {})
        see-set  (holder-see-parts lmeta asker active-v)
        floor    (effective-part-floor lmeta part)
        is-owner? (contains? (get-in lmeta [:gov :owners] {}) asker)
        rev-seq  (long (get-in lmeta [:parts part :rev-seq] 1))]
    {:allowed? (contains? see-set part)
     :is-owner? is-owner?
     :clearance-floor floor
     :verified-rev-seq rev-seq
     :base-point (:base-point bhead)}))

(defn not-skipped-decision? [d] (not (or (:replay? d) (:conflict? d) (:transient? d))))
(defn not-skipped-base? [res] (not (or (:stray? res) (:replay? res) (:conflict? res))))
(defn stray-tag [raw] (pr-str (class raw)))

(defn assoc-if-some
  [acc subk val]
  (if (some? val) (assoc acc subk val) acc))

(defn conj-if-some
  [s k hit]
  (if (some? hit) (conj s k) s))

(defn preflight-record
  "Safely inspects an untrusted depot record (`[R6]`, `[R7]`). Never throws.
  Returns `[stray? lane-key act-subkey place-subkeys]`."
  [raw]
  (if-not (and (map? raw) (not (sorted? raw)))
    [true "__stray__" "__stray__" []]
    (let [lane (:lane raw)
          act-id (:act-id raw)]
      (if-not (and (edge/valid-id? lane)
                   (vector? act-id)
                   (= 2 (count act-id))
                   (= lane (first act-id))
                   (uuid? (second act-id)))
        [true (lane-routing-key lane) "__stray__" []]
        (let [lkey (lane-routing-key lane)
              asub (act-subkey (second act-id))
              facts (if (vector? (:facts raw)) (:facts raw) [])
              based (if (vector? (:based-on raw)) (:based-on raw) [])
              fact-places (for [f facts
                                :when (and (map? f)
                                           (edge/valid-id? (:part f))
                                           (edge/valid-id? (:e f))
                                           (edge/valid-id? (:k f)))]
                            (part-place-subkey (:part f) (:e f) (:k f)))
              cas-places  (for [b based
                                :when (and (vector? b)
                                           (= 4 (count b))
                                           (edge/valid-id? (nth b 0))
                                           (edge/valid-id? (nth b 1))
                                           (edge/valid-id? (nth b 2)))]
                            (part-place-subkey (nth b 0) (nth b 1) (nth b 2)))
              all-places (vec (take 512 (distinct (concat fact-places cas-places))))]
          [false lkey asub all-places])))))

(defn merge-validator-places
  [needed-subkeys meta0]
  (if (nil? meta0)
    needed-subkeys
    (let [vplaces (for [[_ vcfg] (:validators meta0)
                        [vp ve vk] (:read-places vcfg [])
                        :when (and (edge/valid-id? vp) (edge/valid-id? ve) (edge/valid-id? vk))]
                    (part-place-subkey vp ve vk))]
      (vec (take 512 (distinct (concat needed-subkeys vplaces)))))))

(defn extract-needed-cas-digests
  "Extracts CAS digests needed from subindexed `$$lane-cas` (`[R9]`):
  registered part validators and live part index folds."
  [meta0]
  (if (nil? meta0)
    []
    (let [v-dgs (keep :digest (vals (:validators meta0)))
          i-dgs (keep :fold-digest (vals (:indexes meta0)))]
      (vec (distinct (filter string? (concat v-dgs i-dgs)))))))

(defn extract-consumed-probes
  "Extracts candidate single-use keys (`v|...`, `w|...`, `p|...`) to check in subindexed
  `$$lane-consumed` (`[R3]`, `[R4]`, `[R9]`). Never throws on malformed fields."
  [raw]
  (if-not (map? raw)
    []
    (let [u (:under raw)
          w (:wake raw)
          po (:perm-op raw)
          vk (when (and (edge/voucher-node? u) (uuid? (:id (second u))))
               (consumed-voucher-key (:id (second u))))
          wk (when (and (map? w)
                        (vector? (:from w))
                        (= 4 (count (:from w)))
                        (int? (nth (:from w) 2)))
               (let [[wl wp wseq wid] (:from w)]
                 (consumed-watch-key [wl wp (long wseq) wid])))
          pk (when (and (map? po)
                        (= :perm/grant (:op po))
                        (map? (:perm po))
                        (uuid? (get-in po [:perm :id])))
               (consumed-perm-key (get-in po [:perm :id])))]
      (vec (keep identity [vk wk pk])))))

;; ---------------------------------------------------------------------------
;; Sanitized Answer & Sealed S33 Refusal Receipt Builder (A2.3, Hook H4)
;; ---------------------------------------------------------------------------

(defn- make-answer
  [lane act-id act-digest verdict reason rule-digest base-point door-time part-seqs visible-parts]
  (let [filtered-seqs (into {}
                            (filter (fn [[p _]] (contains? visible-parts p)))
                            part-seqs)
        base-ans {:act-id act-id
                  :act-digest act-digest
                  :verdict verdict
                  :reason reason
                  :rule-digest rule-digest
                  :base-point base-point
                  :time (long door-time)
                  :part-seqs filtered-seqs}]
    (if (= :refused verdict)
      (let [s33-payload {:lane lane
                         :act-id act-id
                         :act-digest act-digest
                         :verdict :refused
                         :reason reason
                         :rule-digest rule-digest
                         :base-point base-point}]
        (assoc base-ans :s33-receipt (seal-boundary-fact s33-payload)))
      base-ans)))

;; ---------------------------------------------------------------------------
;; Core Waist-1 Gate Decision Engine (`[R2]-[R9]`)
;; ---------------------------------------------------------------------------

(defn- decide-lane-act-inner
  [raw-act existing-answer lane-meta current-places base-head base-cas lane-cas consumed-set]
  (let [use-subindex-consumed? (set? consumed-set)
        lane (:lane raw-act)
        act-id (:act-id raw-act)
        raw-dt (:door-time raw-act)
        bad-dt? (and (some? raw-dt) (not (int? raw-dt)))
        door-time (if (int? raw-dt) (long raw-dt) 0)
        val-chk (edge/validate-value (dissoc raw-act :door-time))
        colocated-bp (if (valid-bp? (:base-point base-head))
                       (:base-point base-head)
                       [:genesis 0])
        active-verifiers (if (map? (:active-verifiers base-head))
                           (:active-verifiers base-head)
                           {})]
    (cond
      (or bad-dt? (not (:ok? val-chk)))
      (let [rsn (if bad-dt? :malformed-door-time (:reason val-chk))
            safe-dg (edge/sha256-canon [:malformed (str act-id) rsn])
            line-seq (inc (long (:line-seq lane-meta 0)))
            ans (make-answer lane act-id safe-dg :refused rsn eval15/edition-id colocated-bp door-time {} #{})]
        {:answer ans
         :lane-meta (when lane-meta (assoc lane-meta :line-seq line-seq))
         :line-entry [line-seq {:act-id act-id :verdict :refused :reason rsn
                                :rule-digest eval15/edition-id :base-point colocated-bp :part-seqs {}}]})

      :else
      (let [act-digest (edge/sha256-canon (dissoc raw-act :door-time))]
        (if existing-answer
          (if (= act-digest (:act-digest existing-answer))
            {:replay? true :answer existing-answer}
            {:conflict? true :answer existing-answer})
          (let [ancestors (:dag-ancestors base-head {})
                prev-bp (:base-point lane-meta)
                wbps-raw (:witness-base-points raw-act [])
                bad-wbps? (not (and (vector? wbps-raw)
                                    (<= (count wbps-raw) 32)
                                    (every? valid-bp? wbps-raw)))
                max-act-bytes (long (get-in base-head [:limits :max-act-bytes] 262144))
                vis-init (holder-see-parts lane-meta (:who raw-act) active-verifiers)
                quick-refuse! (fn [rsn]
                                (let [lseq (inc (long (:line-seq lane-meta 0)))
                                      ans (make-answer lane act-id act-digest :refused rsn
                                                       eval15/edition-id colocated-bp door-time {} vis-init)]
                                  {:answer ans
                                   :lane-meta (when lane-meta (assoc lane-meta :line-seq lseq :base-point colocated-bp))
                                   :line-entry [lseq {:act-id act-id :verdict :refused :reason rsn
                                                      :rule-digest eval15/edition-id :base-point colocated-bp
                                                      :part-seqs {}}]}))]
            (cond
              bad-wbps?
              (quick-refuse! :malformed-witness-base-points)

              (not (keyword? (:who raw-act)))
              (quick-refuse! :who-not-a-party)

              ;; Cross-task witness skew guard (A3.4)
              (or (not (bp-leq? prev-bp colocated-bp ancestors))
                  (some #(not (bp-leq? % colocated-bp ancestors)) wbps-raw))
              {:transient? true
               :answer {:act-id act-id
                        :act-digest act-digest
                        :verdict :retry-later
                        :reason :base-point-not-yet-replicated
                        :colocated-base-point colocated-bp}}

              ;; Never 1: No magic :system sender!
              (= :system (:who raw-act))
              (quick-refuse! :magic-system-sender-forbidden)

              (> (long (:bytes val-chk)) max-act-bytes)
              (quick-refuse! :act-bytes-exceed-base-limit)

              ;; ---------------------------------------------------------------
              ;; Case 1: Brand-New Lane Birth (`lane-meta == nil`)
              ;; ---------------------------------------------------------------
              (nil? lane-meta)
              (let [birth (:birth raw-act)
                    who (:who raw-act)
                    owners (when (map? birth) (:owners birth))
                    tk-raw (when (map? birth) (:threshold-k birth))
                    bad-tk? (and (some? tk-raw) (not (int? tk-raw)))
                    init-k (if (and (not bad-tk?) (int? tk-raw))
                             (long tk-raw)
                             (if (valid-owners-map? owners) (inc (quot (count owners) 2)) 1))
                    enforce-s73? (boolean (if (map? birth) (:enforce-s73? birth true) true))
                    floor-raw (when (map? birth) (:clearance-floor birth #{}))
                    bad-floor? (not (and (set? floor-raw)
                                         (<= (count floor-raw) 16)
                                         (every? #(and (vector? %) (= 2 (count %))
                                                       (edge/valid-id? (first %))
                                                       (edge/valid-id? (second %)))
                                                 floor-raw)))
                    extra-keys (when (map? birth) (:extra-keys birth {}))
                    bad-ek? (not (and (map? extra-keys)
                                      (<= (count extra-keys) max-lane-keys)
                                      (every? (fn [[k v]] (and (keyword? k) (string? v) (not (contains? owners k))))
                                              extra-keys)))
                    init-perms-raw (when (map? birth) (or (:initial-perms birth) {}))
                    verified-sigs (if (valid-owners-map? owners) (verify-act-signatures raw-act owners) #{})]
                (if (or (not (map? birth))
                        (not (valid-owners-map? owners))
                        bad-tk? bad-floor? bad-ek?
                        (not (contains? owners who))
                        (not (contains? verified-sigs who))
                        (not (<= 1 init-k (count owners)))
                        (and enforce-s73? (>= (count owners) 2) (< init-k 2))
                        ;; `[R12b]`: Multi-owner `:birth` requires `>= init-k` verified owner signatures!
                        (< (count verified-sigs) init-k))
                  {:answer (make-answer lane act-id act-digest :refused :invalid-making-act
                                        eval15/edition-id colocated-bp door-time {} #{})}
                  (let [floor (set floor-raw)
                        ;; `[R13a]`: On a floored `:birth`, any co-owner beyond `who` requires an operator `:floor-owner-seals` attestation!
                        co-owners-floor-ok?
                        (or (empty? floor)
                            (every? (fn [co]
                                      (or (= co who)
                                          (let [s (get (:floor-owner-seals birth) co)]
                                            (and (valid-boundary-seal? s (:pub-b64 operator-keypair))
                                                 (= {:action :allow-floored-grant
                                                     :lane lane :holder co :floor floor}
                                                    (:payload s))))))
                                    (keys owners)))
                        ip-res (validate-and-sanitize-initial-perms
                                init-perms-raw lane who owners floor active-verifiers)]
                    (cond
                      (not co-owners-floor-ok?)
                      {:answer (make-answer lane act-id act-digest :refused :clearance-floor-blocks-unattested-owner
                                            eval15/edition-id colocated-bp door-time {} #{})}

                      (not (:ok? ip-res))
                      {:answer (make-answer lane act-id act-digest :refused (:reason ip-res)
                                            eval15/edition-id colocated-bp door-time {} #{})}

                      :else
                      (let [init-perms (:perms ip-res)
                            facts (if (vector? (:facts raw-act)) (:facts raw-act) [])
                            bad-birth-fact? (or (not (vector? (:facts raw-act [])))
                                                (some (fn [f]
                                                        (or (not (map? f))
                                                            (not (edge/valid-id? (:part f)))
                                                            (not (edge/valid-id? (:e f)))
                                                            (not (edge/valid-id? (:k f)))
                                                            (not (contains? #{:value :hide :inherit nil} (:op f)))
                                                            (and (= :outside/observation (:k f))
                                                                 (not (valid-boundary-seal? (:v f) (:pub-b64 operator-keypair))))))
                                                      facts))]
                        (if bad-birth-fact?
                          {:answer (make-answer lane act-id act-digest :refused :malformed-or-unsealed-birth-fact
                                                eval15/edition-id colocated-bp door-time {} #{})}
                          (let [init-meta {:lane lane
                                           :line-seq 1
                                           :base-point colocated-bp
                                           :lane-clearance-floor floor
                                           :gov {:owners owners
                                                 :floor-cleared-owners (set (keys owners))
                                                 :threshold-k init-k
                                                 :enforce-s73? enforce-s73?
                                                 :closed? false}
                                           :keys extra-keys
                                           :perms init-perms
                                           :releases {}
                                           :validators {}
                                           :indexes {}
                                           :spent-vouchers #{}
                                           :consumed-watches #{}
                                           :used-perm-ids (set (keys init-perms))
                                           :watch-quotas {:epoch (long (:clock-epoch base-head 0))
                                                          :remaining 64}
                                           :inbox-counts {}
                                           :run-taints {}
                                           :parts {:private {:head-part-seq 0 :rev-seq 1 :clearance-floor floor}
                                                   :export  {:head-part-seq 0 :rev-seq 1 :clearance-floor floor}
                                                   :inbox   {:head-part-seq 0 :rev-seq 1 :clearance-floor floor}}}
                                by-part (group-by :part facts)
                                [meta' place-writes part-logs part-seqs]
                                (reduce-kv
                                 (fn [[m pw pl ps] part pfacts]
                                   (let [pseq (inc (long (get-in m [:parts part :head-part-seq] 0)))
                                         rseq (long (get-in m [:parts part :rev-seq] 1))
                                         indexed (vec (map-indexed
                                                       (fn [idx f]
                                                         {:idx idx :e (:e f) :k (:k f)
                                                          :op (or (:op f) :value) :val (:v f)})
                                                       pfacts))
                                         pw' (into pw
                                                   (map (fn [f]
                                                          [(part-place-subkey part (:e f) (:k f))
                                                           {:part part :e (:e f) :k (:k f)
                                                            :part-seq pseq :rev-seq rseq
                                                            :op (:op f) :val (:val f) :who who}]))
                                                   indexed)]
                                     [(-> m
                                          (assoc-in [:parts part]
                                                    {:head-part-seq pseq :rev-seq rseq :clearance-floor floor}))
                                      pw'
                                      (conj pl [(part-log-subkey part pseq)
                                                {:part part :part-seq pseq :rev-seq rseq :who who
                                                 :based-on [] :facts indexed}])
                                      (assoc ps part pseq)]))
                                 [init-meta [] [] {}]
                                 by-part)
                                vis (holder-see-parts meta' who active-verifiers)
                                ans (make-answer lane act-id act-digest :taken nil
                                                 eval15/edition-id colocated-bp door-time part-seqs vis)]
                            {:answer ans
                             :lane-meta (if use-subindex-consumed?
                                          (dissoc meta' :spent-vouchers :consumed-watches :used-perm-ids)
                                          meta')
                             :new-consumed (mapv consumed-perm-key (keys init-perms))
                             :place-writes place-writes
                             :part-logs part-logs
                             :line-entry [1 {:act-id act-id :verdict :taken :reason nil
                                             :rule-digest eval15/edition-id :base-point colocated-bp
                                             :part-seqs part-seqs :raw-act raw-act}]})))))))

              ;; ---------------------------------------------------------------
              ;; Case 2: Closed Lane (`S72`)
              ;; ---------------------------------------------------------------
              (get-in lane-meta [:gov :closed?])
              (quick-refuse! :lane-closed-for-good)

              ;; ---------------------------------------------------------------
              ;; Case 3: Fixed Governance Path Act (`:gov-op`)
              ;; ---------------------------------------------------------------
              (some? (:gov-op raw-act))
              (let [lseq (inc (long (:line-seq lane-meta)))
                    gov (:gov lane-meta)
                    pre-owners (:owners gov)
                    k (long (:threshold-k gov))
                    s73? (boolean (:enforce-s73? gov true))
                    ;; `[R2]`: Verify strictly against `pre-owners` (`[:gov :owners]`), NEVER `:keys`!
                    verified-owner-sigs (verify-act-signatures raw-act pre-owners)
                    sig-cnt (count verified-owner-sigs)
                    needed-k (if (and s73? (>= (count pre-owners) 2)) (max 2 k) k)
                    gop (:gov-op raw-act)
                    refuse! (fn [rsn]
                              (let [ans (make-answer lane act-id act-digest :refused rsn
                                                     eval15/edition-id colocated-bp door-time {} vis-init)]
                                {:answer ans
                                 :lane-meta (assoc lane-meta :line-seq lseq :base-point colocated-bp)
                                 :line-entry [lseq {:act-id act-id :verdict :refused :reason rsn
                                                    :rule-digest eval15/edition-id :base-point colocated-bp
                                                    :part-seqs {}}]}))]
                (cond
                  (not (map? gop))
                  (refuse! :malformed-gov-op)

                  (< sig-cnt needed-k)
                  (refuse! :insufficient-pre-existing-owner-quorum)

                  :else
                  (case (:op gop)
                    :gov/add-owner
                    (let [new-p (:principal gop)
                          new-pub (:pub-b64 gop)
                          tk-raw (:new-threshold-k gop)
                          bad-tk? (and (some? tk-raw) (not (int? tk-raw)))
                          lfloors (all-lane-floors lane-meta)
                          floor-owner-ok?
                          (or (empty? lfloors)
                              (contains? pre-owners new-p)
                              (and (valid-boundary-seal? (:floor-grant-seal gop) (:pub-b64 operator-keypair))
                                   (= {:action :allow-floored-grant
                                       :lane lane :holder new-p :floor lfloors}
                                      (get-in gop [:floor-grant-seal :payload]))))]
                      (cond
                        (or (not (keyword? new-p))
                            (not (and (string? new-pub) (pos? (.length ^String new-pub))))
                            (>= (count pre-owners) max-lane-owners)
                            bad-tk?)
                        (refuse! :invalid-owner-addition)

                        ;; `[R13a]`: Cannot launder a foreign `clearance-floor` by adding an un-attested co-owner!
                        (not floor-owner-ok?)
                        (refuse! :clearance-floor-blocks-unattested-owner)

                        :else
                        (let [owners' (assoc pre-owners new-p new-pub)
                              new-k (if (int? tk-raw)
                                      (long tk-raw)
                                      (max needed-k (inc (quot (count owners') 2))))]
                          (if (or (not (<= 1 new-k (count owners')))
                                  (and s73? (>= (count owners') 2) (< new-k 2)))
                            (refuse! :invalid-owner-addition)
                            (let [meta' (-> lane-meta
                                            (assoc :line-seq lseq :base-point colocated-bp)
                                            (assoc-in [:gov :owners] owners')
                                            (update-in [:gov :floor-cleared-owners]
                                                       (fnil conj (set (keys pre-owners)))
                                                       new-p)
                                            (assoc-in [:gov :threshold-k] new-k)
                                            (update :keys dissoc new-p))
                                  vis (holder-see-parts meta' (:who raw-act) active-verifiers)]
                              {:answer (make-answer lane act-id act-digest :taken nil
                                                    eval15/edition-id colocated-bp door-time {} vis)
                               :lane-meta meta'
                               :line-entry [lseq {:act-id act-id :verdict :taken :reason nil
                                                  :rule-digest eval15/edition-id :base-point colocated-bp
                                                  :part-seqs {} :raw-act raw-act}]})))))

                    :gov/remove-owner
                    (let [rem-p (:principal gop)
                          tk-raw (:new-threshold-k gop)
                          bad-tk? (and (some? tk-raw) (not (int? tk-raw)))
                          owners' (dissoc pre-owners rem-p)
                          new-k (if (and (not bad-tk?) (int? tk-raw))
                                  (long tk-raw)
                                  (min k (count owners')))]
                      (if (or (not (keyword? rem-p))
                              bad-tk?
                              (empty? owners')
                              (not (<= 1 new-k (count owners')))
                              (and s73? (>= (count owners') 2) (< new-k 2)))
                        (refuse! :dead-end-or-s73-governance-violation)
                        (let [parts' (into {}
                                           (map (fn [[p pm]] [p (update pm :rev-seq inc)]))
                                           (:parts lane-meta))
                              im-writes (vec (for [[[ipt iidx] im] (:indexes lane-meta)]
                                               (let [rseq (long (get-in parts' [ipt :rev-seq] 2))]
                                                 [(part-idx-subkey ipt iidx) (assoc im :rev-seq rseq)])))
                              idxs' (reduce (fn [m [[ipt iidx] im]]
                                              (assoc m [ipt iidx] (assoc im :rev-seq (get-in parts' [ipt :rev-seq] 2))))
                                            (:indexes lane-meta)
                                            (:indexes lane-meta))
                              meta' (-> lane-meta
                                        (assoc :line-seq lseq :base-point colocated-bp :parts parts' :indexes idxs')
                                        (assoc-in [:gov :owners] owners')
                                        (assoc-in [:gov :threshold-k] new-k))
                              vis (holder-see-parts meta' (:who raw-act) active-verifiers)]
                          {:answer (make-answer lane act-id act-digest :taken nil
                                                eval15/edition-id colocated-bp door-time {} vis)
                           :lane-meta meta'
                           :index-meta-writes im-writes
                           :line-entry [lseq {:act-id act-id :verdict :taken :reason nil
                                              :rule-digest eval15/edition-id :base-point colocated-bp
                                              :part-seqs {} :raw-act raw-act}]})))

                    :gov/set-threshold
                    (let [tk-raw (:threshold-k gop)]
                      (if-not (int? tk-raw)
                        (refuse! :invalid-governance-threshold)
                        (let [new-k (long tk-raw)]
                          (if (or (not (<= 1 new-k (count pre-owners)))
                                  (and s73? (>= (count pre-owners) 2) (< new-k 2)))
                            (refuse! :invalid-governance-threshold)
                            (let [meta' (-> lane-meta
                                            (assoc :line-seq lseq :base-point colocated-bp)
                                            (assoc-in [:gov :threshold-k] new-k))
                                  vis (holder-see-parts meta' (:who raw-act) active-verifiers)]
                              {:answer (make-answer lane act-id act-digest :taken nil
                                                    eval15/edition-id colocated-bp door-time {} vis)
                               :lane-meta meta'
                               :line-entry [lseq {:act-id act-id :verdict :taken :reason nil
                                                  :rule-digest eval15/edition-id :base-point colocated-bp
                                                  :part-seqs {} :raw-act raw-act}]})))))

                    :gov/close-lane
                    (if (= :base lane)
                      (refuse! :base-never-closes)
                      (let [parts' (into {} (map (fn [[p pm]] [p (update pm :rev-seq inc)])) (:parts lane-meta))
                            meta' (-> lane-meta
                                      (assoc :line-seq lseq :base-point colocated-bp :parts parts')
                                      (assoc-in [:gov :closed?] true))]
                        {:answer (make-answer lane act-id act-digest :taken nil
                                              eval15/edition-id colocated-bp door-time {} #{})
                         :lane-meta meta'
                         :line-entry [lseq {:act-id act-id :verdict :taken :reason nil
                                            :rule-digest eval15/edition-id :base-point colocated-bp
                                            :part-seqs {} :raw-act raw-act}]}))

                    (refuse! :unknown-gov-op))))

              ;; ---------------------------------------------------------------
              ;; Case 4: Ordinary / Permission / Watch / Voucher / Domain Act
              ;; ---------------------------------------------------------------
              :else
              (let [lseq (inc (long (:line-seq lane-meta)))
                    who (:who raw-act)
                    owners (get-in lane-meta [:gov :owners] {})
                    key-reg (effective-key-registry lane-meta)
                    verified-sigs (verify-act-signatures raw-act key-reg)
                    refuse! (fn [rsn rule-dg]
                              (let [ans (make-answer lane act-id act-digest :refused rsn
                                                     (or rule-dg eval15/edition-id) colocated-bp door-time {} vis-init)]
                                {:answer ans
                                 :lane-meta (assoc lane-meta :line-seq lseq :base-point colocated-bp)
                                 :line-entry [lseq {:act-id act-id :verdict :refused :reason rsn
                                                    :rule-digest (or rule-dg eval15/edition-id)
                                                    :base-point colocated-bp :part-seqs {}}]}))]
                ;; `[R2]`: If `who` is an owner, signature MUST verify against `owners[who]`!
                (if-not (if (contains? owners who)
                          (contains? (verify-act-signatures raw-act owners) who)
                          (contains? verified-sigs who))
                  (refuse! :unverified-sender-signature nil)
                  (let [under (:under raw-act)
                        ;; `[R3]`: Direct owner privileges apply ONLY when acting as owner (`under == nil`)!
                        ;; If even an owner acts `:under` a restricted permission/voucher, she is bound by `under`!
                        direct-owner? (and (contains? owners who) (nil? under))
                        perms (:perms lane-meta {})
                        clock-tick (if (int? (:clock-epoch base-head)) (long (:clock-epoch base-head)) 0)
                        auth-res
                        (cond
                          direct-owner?
                          {:ok? true
                           :allows #{:see :write :append-own :give :owner}
                           :parts :all
                           :root-holder who
                           :chain-ids #{}}

                          (uuid? under)
                          (let [p (get perms under)]
                            (if (or (nil? p)
                                    (not (or (= who (:holder p))
                                             (and (= :anyone-signed-in (:holder p))
                                                  (contains? #{:person :agent :run} (party-kind who))))))
                              {:ok? false :reason :no-standing}
                              (effective-perm-rights perms under active-verifiers)))

                          (edge/voucher-node? under)
                          (let [vm (second under)
                                vid (:id vm)
                                parent-id (:parent-perm vm)
                                parent-perm (get perms parent-id)
                                giver (:given-by vm)
                                giver-pub (get key-reg giver)
                                mode (:mode vm)
                                bad-mode? (not (or (= :once mode)
                                                   (and (vector? mode)
                                                        (= 2 (count mode))
                                                        (= :until-tick (first mode))
                                                        (int? (second mode)))))
                                unsigned-v (dissoc vm :giver-sig)]
                            (cond
                              bad-mode?
                              {:ok? false :reason :malformed-voucher-mode}

                              (not= lane (:target-lane vm))
                              {:ok? false :reason :voucher-wrong-target-lane}

                              (or (contains? (:spent-vouchers lane-meta #{}) vid)
                                  (and use-subindex-consumed?
                                       (contains? consumed-set (consumed-voucher-key vid))))
                              {:ok? false :reason :voucher-already-spent}

                              (and (not= :bearer (:holder vm)) (not= who (:holder vm)))
                              {:ok? false :reason :voucher-holder-mismatch}

                              (and (vector? mode) (> clock-tick (long (second mode))))
                              {:ok? false :reason :voucher-expired}

                              (or (nil? parent-perm)
                                  (not= giver (:holder parent-perm))
                                  (not (string? giver-pub))
                                  (not (string? (:giver-sig vm)))
                                  (not (edge/verify-value-sig? :ed25519 giver-pub unsigned-v (:giver-sig vm))))
                              {:ok? false :reason :invalid-voucher-signature}

                              :else
                              (let [peff (effective-perm-rights perms parent-id active-verifiers)]
                                (if-not (:ok? peff)
                                  peff
                                  (if-not (and (set? (:allows vm))
                                               (set/subset? (:allows vm) (:allows peff))
                                               (part-covered? (:parts peff) (:target-part vm)))
                                    {:ok? false :reason :voucher-widens-parent-rights}
                                    {:ok? true
                                     :allows (:allows vm)
                                     :parts #{(:target-part vm)}
                                     :root-holder (:root-holder peff)
                                     :chain-ids (:chain-ids peff)
                                     :is-voucher? true
                                     :spend-voucher-id (when (= :once mode) vid)})))))

                          :else
                          {:ok? false :reason :no-standing})]
                    (if-not (:ok? auth-res)
                      (refuse! (:reason auth-res) nil)
                      ;; `[R4]` & `[R7]`: Unspoofable Wakeup Taint + Fail-Closed Taint Table Cap!
                      (let [wake (:wake raw-act)
                            is-human? (= :person (party-kind who))
                            prior-run-taint (if is-human? #{} (get-in lane-meta [:run-taints who] #{}))
                            wake-chk
                            (if (nil? wake)
                              {:ok? true :taint prior-run-taint :meta lane-meta}
                              (let [from-v (when (map? wake) (:from wake))
                                    hd-raw (when (map? wake) (:hop-depth wake 1))
                                    cb-raw (when (map? wake) (:cascade-budget wake 0))
                                    ch-raw (:child-budgets raw-act [])]
                                (if-not (and (map? wake)
                                             (vector? from-v) (= 4 (count from-v))
                                             (edge/valid-id? (nth from-v 0))
                                             (edge/valid-id? (nth from-v 1))
                                             (int? (nth from-v 2)) (>= (long (nth from-v 2)) 0)
                                             (edge/valid-id? (nth from-v 3))
                                             (int? hd-raw) (>= (long hd-raw) 1)
                                             (int? cb-raw) (>= (long cb-raw) 0)
                                             (vector? ch-raw)
                                             (every? #(and (int? %) (>= (long %) 0)) ch-raw))
                                  {:ok? false :reason :malformed-wake-envelope}
                                  (let [[wl wp wseq-i wid] from-v
                                        wseq (long wseq-i)
                                        hop-d (long hd-raw)
                                        c-bud (long cb-raw)
                                        child-buds (map long ch-raw)
                                        wkey4 [wl wp wseq wid]
                                        cur-ep clock-tick
                                        wq (:watch-quotas lane-meta {:epoch cur-ep :remaining 64})
                                        rem-q (long (if (= cur-ep (:epoch wq)) (:remaining wq) 64))
                                        cross-lane? (not= wl lane)
                                        ;; `[R4]`: NEVER trust caller `:source-public?`!
                                        verified-public-source?
                                        (cond
                                          (= wl lane)
                                          (public-part? lane-meta wp active-verifiers)

                                          (and (= wl :base) (= wp :export))
                                          true

                                          :else
                                          (and (valid-boundary-seal? (:public-seal wake) (:pub-b64 operator-keypair))
                                               (= {:public-part [wl wp] :part-seq wseq}
                                                  (get-in wake [:public-seal :payload]))))
                                        src-floor (if (= wl lane) (effective-part-floor lane-meta wp) #{})
                                        src-taint (if verified-public-source?
                                                    #{}
                                                    (into #{[wl wp]} src-floor))
                                        taint' (if is-human? #{} (into prior-run-taint src-taint))
                                        existing-taint-slot? (contains? (:run-taints lane-meta) who)
                                        taint-table-full? (and (not is-human?)
                                                               (seq taint')
                                                               (not existing-taint-slot?)
                                                               (>= (count (:run-taints lane-meta)) max-run-taints))]
                                    (cond
                                      (or (contains? (:consumed-watches lane-meta #{}) wkey4)
                                          (and use-subindex-consumed?
                                               (contains? consumed-set (consumed-watch-key wkey4))))
                                      {:ok? false :reason :watch-event-already-consumed}

                                      (> hop-d 8)
                                      {:ok? false :reason :reactive-hop-depth-exceeded}

                                      (and (not cross-lane?) (<= c-bud 0))
                                      {:ok? false :reason :cascade-budget-exhausted}

                                      (and (seq child-buds) (> (reduce + 0 child-buds) (dec c-bud)))
                                      {:ok? false :reason :conserved-branching-budget-violated}

                                      (and cross-lane? (<= rem-q 0))
                                      {:ok? false :reason :subscriber-epoch-watch-quota-exhausted}

                                      ;; `[R4]`: Fail-CLOSED on `:run-taints` cap!
                                      taint-table-full?
                                      {:ok? false :reason :run-taint-table-full}

                                      :else
                                      (let [meta-w (-> lane-meta
                                                       (cond-> (not use-subindex-consumed?)
                                                         (update :consumed-watches (fnil conj #{}) wkey4))
                                                       (assoc :watch-quotas {:epoch cur-ep
                                                                             :remaining (if cross-lane? (dec rem-q) rem-q)})
                                                       (cond-> (and (not is-human?) (seq taint'))
                                                         (assoc-in [:run-taints who] taint')))]
                                        {:ok? true
                                         :taint taint'
                                         :consumed-watch-str (consumed-watch-key wkey4)
                                         :meta meta-w}))))))]
                        (if-not (:ok? wake-chk)
                          (refuse! (:reason wake-chk) nil)
                          ;; Check Permission / Release / Admin Sub-ops (`[R2]`, `[R3]`, `[R5]`, `[R9]`)
                          (let [meta0 (cond-> (:meta wake-chk)
                                        (and (:spend-voucher-id auth-res) (not use-subindex-consumed?))
                                        (update :spent-vouchers (fnil conj #{}) (:spend-voucher-id auth-res)))
                                base-consumed (vec (keep identity
                                                         [(when (:spend-voucher-id auth-res)
                                                            (consumed-voucher-key (:spend-voucher-id auth-res)))
                                                          (:consumed-watch-str wake-chk)]))
                                perm-op (:perm-op raw-act)
                                perm-res
                                (if (nil? perm-op)
                                  {:ok? true :meta meta0 :revoked-parts #{} :extra-consumed [] :cas-writes []}
                                  (if-not (map? perm-op)
                                    {:ok? false :reason :malformed-perm-op}
                                    (case (:op perm-op)
                                      :perm/grant
                                      (let [p (:perm perm-op)]
                                        (if-not (and (map? p)
                                                     (uuid? (:id p))
                                                     (keyword? (:holder p))
                                                     (set? (:allows p))
                                                     (or (= :all (:parts p))
                                                         (and (set? (:parts p))
                                                              (pos? (count (:parts p)))
                                                              (every? edge/valid-id? (:parts p)))))
                                          {:ok? false :reason :malformed-permission-grant}
                                          (let [pid (:id p)
                                                target-h (:holder p)
                                                req-allows (:allows p)
                                                req-parts (:parts p)
                                                caller-lf (:lent-from p)
                                                ;; `[R3]`: ANY grant made `:under u` (`u != nil`) MUST force `:lent-from u`!
                                                forced-lf (if (uuid? under) under caller-lf)
                                                is-lend? (some? forced-lf)
                                                hpub (:holder-pub-b64 perm-op)
                                                active-perm-cnt (count (filter :active? (vals (:perms meta0))))
                                                cov-parts (if (= :all req-parts)
                                                            (into #{:private :export :inbox} (keys (:parts meta0)))
                                                            req-parts)
                                                cov-floors (reduce (fn [acc pt]
                                                                     (into acc (effective-part-floor meta0 pt)))
                                                                   #{}
                                                                   cov-parts)
                                                floor-grant-ok?
                                                (or (empty? cov-floors)
                                                    (and (not (contains? #{:anyone :anyone-signed-in} target-h))
                                                         (or (contains? owners target-h)
                                                             (and (valid-boundary-seal? (:floor-grant-seal perm-op)
                                                                                        (:pub-b64 operator-keypair))
                                                                  (= {:action :allow-floored-grant
                                                                      :lane lane :holder target-h :floor cov-floors}
                                                                     (get-in perm-op [:floor-grant-seal :payload]))))))]
                                            (cond
                                              (:is-voucher? auth-res)
                                              {:ok? false :reason :voucher-cannot-subgrant-standing-permission}

                                              (>= active-perm-cnt max-active-perms)
                                              {:ok? false :reason :too-many-active-permissions}

                                              (contains? req-allows :owner)
                                              {:ok? false :reason :owner-grant-requires-fixed-gov-path}

                                              ;; `[R9]`: Check both active perms and historical subindexed tombstones!
                                              (or (contains? (:perms meta0) pid)
                                                  (contains? (:used-perm-ids meta0 #{}) pid)
                                                  (and use-subindex-consumed?
                                                       (contains? consumed-set (consumed-perm-key pid))))
                                              {:ok? false :reason :permission-id-already-used}

                                              ;; `[R3]`: Forged `:lent-from` mismatch when acting `:under`!
                                              (and (uuid? under) (some? caller-lf) (not= under caller-lf))
                                              {:ok? false :reason :forged-lent-from-mismatch}

                                              ;; `[R3]`: Owner supplying explicit `:lent-from` must name own active perm!
                                              (and (nil? under) (some? caller-lf)
                                                   (let [lp (get (:perms meta0) caller-lf)]
                                                     (or (nil? lp) (not (:active? lp)) (not= who (:holder lp)))))
                                              {:ok? false :reason :invalid-lent-from-parent}

                                              (and (contains? #{:agent :run} (party-kind target-h)) (not is-lend?))
                                              {:ok? false :reason :agent-or-run-must-be-lent}

                                              ;; Standing non-lent grant to a person/anyone requires `:give` (and `under == nil` or owner)!
                                              (and (not is-lend?) (not (contains? (:allows auth-res) :give)))
                                              {:ok? false :reason :missing-give-right}

                                              ;; If sub-granting while lent to a ANOTHER person (not own agent/run), require `:give`!
                                              (and is-lend?
                                                   (contains? #{:person :anyone :anyone-signed-in} (party-kind target-h))
                                                   (not (contains? (:allows auth-res) :give)))
                                              {:ok? false :reason :missing-give-right}

                                              (not (set/subset? req-allows (:allows auth-res)))
                                              {:ok? false :reason :cannot-widen-rights-beyond-giver}

                                              (not (or (= :all (:parts auth-res))
                                                       (and (set? req-parts) (set/subset? req-parts (:parts auth-res)))))
                                              {:ok? false :reason :cannot-widen-parts-beyond-giver}

                                              ;; `[R5]`: Block public or un-attested grant on floored parts!
                                              (not floor-grant-ok?)
                                              {:ok? false :reason :clearance-floor-blocks-public-grant}

                                              ;; `[R2]` & `[R9]`: NEVER overwrite an owner key or existing principal key!
                                              (and (some? hpub) (not (string? hpub)))
                                              {:ok? false :reason :malformed-holder-pub-key}

                                              (and (string? hpub) (contains? owners target-h)
                                                   (not= (get owners target-h) hpub))
                                              {:ok? false :reason :cannot-rebind-owner-key}

                                              (and (string? hpub) (contains? (:keys meta0) target-h)
                                                   (not= (get (:keys meta0) target-h) hpub))
                                              {:ok? false :reason :principal-key-already-bound}

                                              (and (string? hpub)
                                                   (not (contains? owners target-h))
                                                   (not (contains? (:keys meta0) target-h))
                                                   (>= (count (:keys meta0)) max-lane-keys))
                                              {:ok? false :reason :lane-key-table-full}

                                              :else
                                              (let [meta-p (-> meta0
                                                               (assoc-in [:perms pid]
                                                                         {:id pid :holder target-h :allows req-allows
                                                                          :parts req-parts :given-by who
                                                                          :lent-from forced-lf
                                                                          :floor-cleared? (boolean (seq cov-floors))
                                                                          :auth-verifier (:auth-verifier p :core-key)
                                                                          :active? true})
                                                               (cond-> (not use-subindex-consumed?)
                                                                 (update :used-perm-ids (fnil conj #{}) pid))
                                                               (cond-> (and (string? hpub) (not (contains? owners target-h)))
                                                                 (assoc-in [:keys target-h] hpub)))]
                                                {:ok? true
                                                 :meta meta-p
                                                 :revoked-parts #{}
                                                 :extra-consumed [(consumed-perm-key pid)]
                                                 :cas-writes []})))))

                                      :perm/revoke
                                      (let [target-pid (:perm-id perm-op)
                                            tp (when (uuid? target-pid) (get-in meta0 [:perms target-pid]))]
                                        (if (nil? tp)
                                          {:ok? false :reason :permission-not-found}
                                          (let [target-anc (raw-perm-ancestors (:perms meta0) target-pid)]
                                            (cond
                                              ;; `[R3]` / A5: Acting under `under`, `target-pid` is in `under`'s own ancestor chain!
                                              (contains? (:chain-ids auth-res) target-pid)
                                              (if (and (uuid? under) (= under target-pid) (= who (:holder tp)))
                                                (let [[clean-perms rparts pruned]
                                                      (prune-revoked-tree (:perms meta0) target-pid (keys (:parts meta0)))]
                                                  {:ok? true
                                                   :meta (assoc meta0 :perms clean-perms)
                                                   :revoked-parts rparts
                                                   :extra-consumed (mapv consumed-perm-key pruned)
                                                   :cas-writes []})
                                                {:ok? false :reason :a5-lent-cannot-end-ancestor})

                                              ;; Authorized revokers: direct owner, target holder, giver (if not sub-lent below target),
                                              ;; or transitive lender ancestor (`under ∈ target-anc`)!
                                              (or direct-owner?
                                                  (= who (:holder tp))
                                                  (and (= who (:given-by tp)) (nil? under))
                                                  (and (uuid? under) (contains? target-anc under)))
                                              (let [[clean-perms rparts pruned]
                                                    (prune-revoked-tree (:perms meta0) target-pid (keys (:parts meta0)))]
                                                {:ok? true
                                                 :meta (assoc meta0 :perms clean-perms)
                                                 :revoked-parts rparts
                                                 :extra-consumed (mapv consumed-perm-key pruned)
                                                 :cas-writes []})

                                              :else
                                              {:ok? false :reason :not-authorized-to-end-permission}))))

                                      :perm/grant-release
                                      (if-not (and is-human? direct-owner?)
                                        {:ok? false :reason :only-human-owner-authorizes-release}
                                        (let [rel (:release perm-op)
                                              clr-pt (:clear-part-floor perm-op)
                                              cur-fl (when clr-pt (effective-part-floor meta0 clr-pt))]
                                          (cond
                                            (and (some? rel)
                                                 (or (not (map? rel))
                                                     (not (uuid? (:release/id rel)))
                                                     (and (not (contains? (:releases meta0) (:release/id rel)))
                                                          (>= (count (:releases meta0)) max-lane-releases))))
                                            {:ok? false :reason :invalid-or-excess-release}

                                            ;; `[R5]`: Cannot unilaterally clear a foreign `clearance-floor` without origin seal!
                                            (and (some? clr-pt)
                                                 (seq cur-fl)
                                                 (not (and (valid-boundary-seal? (:floor-release-seal perm-op)
                                                                                 (:pub-b64 operator-keypair))
                                                           (= {:action :clear-floor
                                                               :lane lane :part clr-pt :floor cur-fl}
                                                              (get-in perm-op [:floor-release-seal :payload])))))
                                            {:ok? false :reason :cannot-unilaterally-clear-foreign-floor}

                                            ;; Also block local `Release` from releasing a part carrying a foreign `clearance-floor`
                                            ;; without an action-bound origin `:floor-release-seal` (prevents `:s33-receipt` seal replay)!
                                            (and (map? rel)
                                                 (some (fn [[fl fp]]
                                                         (or (not= fl lane)
                                                             (seq (effective-part-floor meta0 fp))))
                                                       (:release/from-parts rel #{}))
                                                 (not (and (valid-boundary-seal? (:floor-release-seal perm-op)
                                                                                 (:pub-b64 operator-keypair))
                                                           (= {:action :allow-floored-release
                                                               :lane lane
                                                               :from-parts (:release/from-parts rel)}
                                                              (get-in perm-op [:floor-release-seal :payload])))))
                                            {:ok? false :reason :foreign-floor-release-requires-origin-seal}

                                            :else
                                            {:ok? true
                                             :meta (cond-> meta0
                                                     (map? rel)
                                                     (assoc-in [:releases (:release/id rel)] rel)
                                                     (some? clr-pt)
                                                     (-> (assoc-in [:parts clr-pt :clearance-floor] #{})
                                                         (update-in [:parts clr-pt :head-part-seq] #(or % 0))
                                                         (update-in [:parts clr-pt :rev-seq] #(or % 1))))
                                             :revoked-parts #{}
                                             :extra-consumed []
                                             :cas-writes []})))

                                      :perm/end-release
                                      (if-not (and is-human? direct-owner?)
                                        {:ok? false :reason :only-human-owner-ends-release}
                                        (let [rid (:release-id perm-op)
                                              existing-rel (when (uuid? rid) (get-in meta0 [:releases rid]))]
                                          (if (nil? existing-rel)
                                            {:ok? false :reason :release-not-found}
                                            (let [rparts (into #{}
                                                               (keep (fn [[fl fp]] (when (= fl lane) fp)))
                                                               (:release/from-parts existing-rel #{}))]
                                              {:ok? true
                                               :meta (update meta0 :releases dissoc rid)
                                               :revoked-parts rparts
                                               :extra-consumed []
                                               :cas-writes []}))))

                                      :admin/set-validator
                                      (if-not direct-owner?
                                        {:ok? false :reason :only-owner-sets-validator}
                                        (let [pt (:part perm-op)
                                              dg (:digest perm-op)]
                                          (if (or (not (edge/valid-id? pt))
                                                  (not (string? dg))
                                                  (and (not (contains? (:validators meta0) pt))
                                                       (>= (count (:validators meta0)) max-lane-validators)))
                                            {:ok? false :reason :invalid-or-excess-validator}
                                            {:ok? true
                                             :meta (assoc-in meta0 [:validators pt]
                                                             {:digest dg
                                                              :release-id (:release-id perm-op)
                                                              :read-places (vec (:read-places perm-op []))})
                                             :revoked-parts #{}
                                             :extra-consumed []
                                             :cas-writes []})))

                                      :admin/register-index
                                      (if-not direct-owner?
                                        {:ok? false :reason :only-owner-registers-index}
                                        (let [pt (:part perm-op)
                                              idx (:index-id perm-op)
                                              fdg (:fold-digest perm-op)]
                                          (if (or (not (edge/valid-id? pt))
                                                  (not (edge/valid-id? idx))
                                                  (not (string? fdg))
                                                  (and (not (contains? (:indexes meta0) [pt idx]))
                                                       (>= (count (:indexes meta0)) max-lane-indexes)))
                                            {:ok? false :reason :invalid-or-excess-index}
                                            (let [head-s (long (get-in meta0 [:parts pt :head-part-seq] 0))
                                                  rseq (long (get-in meta0 [:parts pt :rev-seq] 1))
                                                  st (if (zero? head-s) :live :backfilling)
                                                  im-row {:fold-digest fdg
                                                          :edition eval15/edition-id
                                                          :status st
                                                          :fault nil
                                                          :at-part-seq 0
                                                          :rev-seq rseq}]
                                              {:ok? true
                                               :meta (assoc-in meta0 [:indexes [pt idx]] im-row)
                                               :index-meta-writes [[(part-idx-subkey pt idx) im-row]]
                                               :revoked-parts #{}
                                               :extra-consumed []
                                               :cas-writes []}))))

                                      :admin/put-cas-bundle
                                      (if-not (contains? (:allows auth-res) :write)
                                        {:ok? false :reason :no-write-standing}
                                        (let [b (:bundle perm-op)]
                                          (if-not (and (map? b) (string? (:bundle/digest b)))
                                            {:ok? false :reason :malformed-bundle}
                                            (let [expected-dg (edge/sha256-canon (dissoc b :bundle/digest))]
                                              (cond
                                                (not= expected-dg (:bundle/digest b))
                                                {:ok? false :reason :bundle-digest-mismatch}

                                                (edge/has-vouchers? (:bundle/tree b))
                                                {:ok? false :reason :bundle-contains-live-voucher}

                                                :else
                                                {:ok? true
                                                 ;; `[R9]`: Write CAS bundle to subindexed `$$lane-cas` (not `$$lane-meta`)!
                                                 :meta (cond-> meta0
                                                         (not use-subindex-consumed?)
                                                         (assoc-in [:cas expected-dg] b))
                                                 :revoked-parts #{}
                                                 :extra-consumed []
                                                 :cas-writes [[expected-dg b]]})))))

                                      {:ok? false :reason :unknown-perm-op})))]
                            (if-not (:ok? perm-res)
                              (refuse! (:reason perm-res) nil)
                              (let [meta1 (reduce (fn [m pt]
                                                    (update-in m [:parts pt :rev-seq] (fnil inc 1)))
                                                  (:meta perm-res)
                                                  (:revoked-parts perm-res))
                                    facts-raw (:facts raw-act [])
                                    based-raw (:based-on raw-act [])]
                                (if-not (and (vector? facts-raw) (vector? based-raw))
                                  (refuse! :malformed-facts-or-based-on nil)
                                  (let [facts facts-raw
                                        based-on based-raw
                                        touched-parts (set (keep :part facts))
                                        new-part-cnt (count (remove #(contains? (:parts meta1) %) touched-parts))
                                        see-parts (holder-see-parts meta1 who active-verifiers)
                                        taint (:taint wake-chk)
                                        rel-id (:release-id raw-act)
                                        rel (when (uuid? rel-id) (get-in meta1 [:releases rel-id]))
                                        via-dg (:via-code-digest raw-act)
                                        part-rights-err
                                        (or
                                         (when (> (+ (count (:parts meta1)) new-part-cnt) max-lane-parts)
                                           :too-many-lane-parts)
                                         ;; 1. Validate every fact & part write/append-own right
                                         (some (fn [f]
                                                 (if-not (map? f)
                                                   :malformed-fact
                                                   (let [pt (:part f)]
                                                     (cond
                                                       (not (and (edge/valid-id? pt)
                                                                 (edge/valid-id? (:e f))
                                                                 (edge/valid-id? (:k f))
                                                                 (contains? #{:value :hide :inherit nil} (:op f))))
                                                       :malformed-fact

                                                       (not (part-covered? (:parts auth-res) pt))
                                                       :part-not-covered-by-permission

                                                       (contains? (:allows auth-res) :write)
                                                       nil

                                                       (contains? (:allows auth-res) :append-own)
                                                       (if (and (vector? (:e f))
                                                                (= 2 (count (:e f)))
                                                                (= (:root-holder auth-res) (first (:e f)))
                                                                (uuid? (second (:e f))))
                                                         nil
                                                         :append-own-must-namespace-entity-to-root-sender)

                                                       :else :no-write-right-on-part))))
                                               facts)
                                         ;; 2. Per-root-lender isolated blind-inbox quota + bounded sender table (`[R3]`, `[R9]`)
                                         (let [inbox-writes (count (filter #(= :inbox (:part %)) facts))
                                               root-h (:root-holder auth-res)
                                               max-q (long (get-in base-head [:limits :per-sender-inbox-quota] 32))
                                               known-sender? (contains? (:inbox-counts meta1) root-h)
                                               used (long (get-in meta1 [:inbox-counts root-h] 0))]
                                           (cond
                                             (and (pos? inbox-writes) (not direct-owner?)
                                                  (not known-sender?) (>= (count (:inbox-counts meta1)) max-inbox-senders))
                                             :inbox-sender-table-full

                                             (and (pos? inbox-writes) (not direct-owner?) (> (+ used inbox-writes) max-q))
                                             :sender-inbox-quota-exceeded

                                             :else nil))
                                         ;; 3. CAS (`:based-on`) type check + `:see` requirement (`[R7]`, Leak Case c1)
                                         (some (fn [b]
                                                 (if-not (and (vector? b)
                                                              (= 4 (count b))
                                                              (edge/valid-id? (nth b 0))
                                                              (edge/valid-id? (nth b 1))
                                                              (edge/valid-id? (nth b 2))
                                                              (or (nil? (nth b 3)) (int? (nth b 3))))
                                                   :malformed-based-on-entry
                                                   (let [[bpart be bk expected-seq] b]
                                                     (if-not (contains? see-parts bpart)
                                                       :cas-requires-see-on-part
                                                       (let [cur (get current-places (part-place-subkey bpart be bk))
                                                             cur-seq (:part-seq cur)]
                                                         (when (not= expected-seq cur-seq)
                                                           :cas-conflict))))))
                                               based-on)
                                         ;; 4. Sealed outside observation check
                                         (some (fn [f]
                                                 (when (= :outside/observation (:k f))
                                                   (when-not (valid-boundary-seal? (:v f) (:pub-b64 operator-keypair))
                                                     :unsealed-outside-observation)))
                                               facts)
                                         ;; 5. Taint, External Egress `∅`, & Foreign `clearance-floor` Egress Check (`A1.7`, `[R5]`)
                                         (some (fn [f]
                                                 (let [pt (:part f)
                                                       pt-floor (effective-part-floor meta1 pt)
                                                       is-egress? (= :effect/external-http (:k f))
                                                       eff-taint (if is-egress? (into taint pt-floor) taint)]
                                                   (when (seq eff-taint)
                                                     (let [sink (if is-egress?
                                                                  [:external (when (map? (:v f)) (get (:v f) :endpoint "*"))]
                                                                  [:part lane pt])
                                                           needs-release? (or is-egress?
                                                                              (not (set/subset? eff-taint
                                                                                                (conj pt-floor [lane pt]))))]
                                                       (when needs-release?
                                                         (if (and (some? rel)
                                                                  (set/subset? eff-taint (set (:release/from-parts rel)))
                                                                  (= sink (:release/to-sink rel))
                                                                  (or (empty? (:release/via-code rel))
                                                                      (contains? (:release/via-code rel) via-dg)))
                                                           nil
                                                           (if is-egress?
                                                             :tainted-external-egress
                                                             :unreleased-taint-flow)))))))
                                               facts))]
                                    (if part-rights-err
                                      (refuse! part-rights-err nil)
                                      ;; 6. Run Part Validators (`Eval15`)
                                      (let [new-cas-map (into {} (:cas-writes perm-res))
                                            cas-all (merge (or base-cas {})
                                                           (or lane-cas {})
                                                           (:cas meta1 {})
                                                           new-cas-map)
                                            store-get-fn (fn [rl rpart re rk]
                                                           (when (= rl lane)
                                                             (get current-places (part-place-subkey rpart re rk))))
                                            val-outcome
                                            (reduce
                                             (fn [acc pt]
                                               (if-let [vcfg (get-in meta1 [:validators pt])]
                                                 (let [vdg (:digest vcfg)
                                                       vrel (when (:release-id vcfg)
                                                              (get-in meta1 [:releases (:release-id vcfg)]))
                                                       allowed- (into #{} (map (fn [p] [lane p])) see-parts)
                                                       allowed' (if (and vrel (contains? (:release/via-code vrel) vdg))
                                                                  (into allowed- (:release/from-parts vrel))
                                                                  allowed-)
                                                       bundle (get cas-all vdg)]
                                                   (if-not bundle
                                                     (reduced {:ok? false :reason :validator-bundle-missing :rule-digest vdg})
                                                     (let [fn-res (eval15/run-eval15
                                                                   [:app (:bundle/tree bundle)
                                                                    [[:lit {:who who
                                                                            :part pt
                                                                            :facts (vec (filter #(= pt (:part %)) facts))}]]]
                                                                   {:max-steps 10000
                                                                    :max-bytes 262144
                                                                    :cas cas-all
                                                                    :allowed-read-parts allowed'
                                                                    :store-get store-get-fn})]
                                                       (if (and (:ok? fn-res) (true? (:val fn-res)))
                                                         (assoc acc :rule-digest vdg)
                                                         (reduced {:ok? false
                                                                   :reason (if (:ok? fn-res)
                                                                             :domain-validator-refused
                                                                             (get-in fn-res [:fault :reason] :validator-fault))
                                                                   :rule-digest vdg})))))
                                                 acc))
                                             {:ok? true :rule-digest eval15/edition-id}
                                             touched-parts)]
                                        (if-not (:ok? val-outcome)
                                          (refuse! (:reason val-outcome) (:rule-digest val-outcome))
                                          ;; ---------------------------------------------------
                                          ;; Act is TAKEN!
                                          ;; ---------------------------------------------------
                                          (let [rule-dg (:rule-digest val-outcome)
                                                by-part (group-by :part facts)
                                                inbox-cnt (count (filter #(= :inbox (:part %)) facts))
                                                meta2 (cond-> (assoc meta1 :line-seq lseq :base-point colocated-bp)
                                                        (and (pos? inbox-cnt) (not direct-owner?))
                                                        (update-in [:inbox-counts (:root-holder auth-res)]
                                                                   (fnil + 0) inbox-cnt))
                                                rev-idx-meta-writes
                                                (for [[[ipt iidx] im] (:indexes meta2)
                                                      :when (contains? (:revoked-parts perm-res) ipt)]
                                                  (let [rseq (long (get-in meta2 [:parts ipt :rev-seq] 1))]
                                                    [[ipt iidx] (assoc im :rev-seq rseq)]))
                                                meta3 (reduce (fn [m [k im']] (assoc-in m [:indexes k] im'))
                                                              meta2
                                                              rev-idx-meta-writes)
                                                default-floor (:lane-clearance-floor meta3 #{})
                                                [meta4 place-writes part-logs part-seqs idx-meta-writes bucket-ops]
                                                (reduce-kv
                                                 (fn [[m pw pl ps imw bops] part pfacts]
                                                   ;; `[R5]`: New custom parts inherit `default-floor`!
                                                   (let [pm0 (get-in m [:parts part]
                                                                     {:head-part-seq 0 :rev-seq 1 :clearance-floor default-floor})
                                                         pseq (inc (long (:head-part-seq pm0 0)))
                                                         rseq (long (:rev-seq pm0 1))
                                                         pfloor (:clearance-floor pm0 default-floor)
                                                         part-based (vec (for [[bp be bk bseq] based-on
                                                                               :when (= bp part)]
                                                                           [be bk bseq]))
                                                         indexed (vec (map-indexed
                                                                       (fn [idx f]
                                                                         {:idx idx :e (:e f) :k (:k f)
                                                                          :op (or (:op f) :value) :val (:v f)})
                                                                       pfacts))
                                                         part-idxs (filter (fn [[[ipt _] im]]
                                                                             (and (= ipt part) (= :live (:status im))))
                                                                           (:indexes m))
                                                         [m-idx imw' bops']
                                                         (reduce
                                                          (fn [[mi imw-acc bop-acc] [[_ idx-id] im]]
                                                            (let [fdg (:fold-digest im)
                                                                  fbundle (get cas-all fdg)
                                                                  pisub (part-idx-subkey part idx-id)]
                                                              (if-not fbundle
                                                                (let [im-stale (assoc im :status :stale :fault :missing-fold-bundle)]
                                                                  [(assoc-in mi [:indexes [part idx-id]] im-stale)
                                                                   (conj imw-acc [pisub im-stale])
                                                                   bop-acc])
                                                                (let [fold-res
                                                                      (reduce
                                                                       (fn [facc f]
                                                                         (let [psub (part-place-subkey part (:e f) (:k f))
                                                                               prev (get facc [:cur (:e f) (:k f)]
                                                                                         (get current-places psub))
                                                                               ev {:e (:e f) :k (:k f) :op (:op f)
                                                                                   :v (:val f) :prev prev :part-seq pseq}
                                                                               r (eval15/run-eval15
                                                                                  [:app (:bundle/tree fbundle) [[:lit ev]]]
                                                                                  {:max-steps 4000
                                                                                   :max-bytes 131072
                                                                                   :cas cas-all
                                                                                   :allowed-read-parts #{[lane part]}})]
                                                                           (if (and (:ok? r) (vector? (:val r)))
                                                                             (-> facc
                                                                                 (update :ops into (:val r))
                                                                                 (assoc [:cur (:e f) (:k f)]
                                                                                        {:op (:op f) :val (:val f) :part-seq pseq}))
                                                                             (reduced {:stale? true
                                                                                       :fault (or (:fault r) {:reason :bad-fold-return})}))))
                                                                       {:ops []}
                                                                       indexed)]
                                                                  (if (:stale? fold-res)
                                                                    (let [im-stale (assoc im :status :stale
                                                                                          :fault (:fault fold-res)
                                                                                          :rev-seq rseq)]
                                                                      [(assoc-in mi [:indexes [part idx-id]] im-stale)
                                                                       (conj imw-acc [pisub im-stale])
                                                                       bop-acc])
                                                                    (let [im-live (assoc im :at-part-seq pseq :rev-seq rseq)
                                                                          grouped-b (group-by second (:ops fold-res))
                                                                          b-entries (for [[bk raw-ops] grouped-b]
                                                                                      [(part-idx-bucket-subkey part idx-id bk)
                                                                                       {:bucket-key bk
                                                                                        :part-seq pseq
                                                                                        :rev-seq rseq
                                                                                        :ops (mapv (fn [[op _ ek ev]] [op ek ev]) raw-ops)}])]
                                                                      [(assoc-in mi [:indexes [part idx-id]] im-live)
                                                                       (conj imw-acc [pisub im-live])
                                                                       (into bop-acc b-entries)]))))))
                                                          [m imw bops]
                                                          part-idxs)
                                                         pw' (into pw
                                                                   (map (fn [f]
                                                                          [(part-place-subkey part (:e f) (:k f))
                                                                           {:part part :e (:e f) :k (:k f)
                                                                            :part-seq pseq :rev-seq rseq
                                                                            :op (:op f) :val (:val f) :who who}]))
                                                                   indexed)
                                                         m-next (assoc-in m-idx [:parts part]
                                                                          {:head-part-seq pseq
                                                                           :rev-seq rseq
                                                                           :clearance-floor pfloor})]
                                                     [m-next
                                                      pw'
                                                      (conj pl [(part-log-subkey part pseq)
                                                                {:part part :part-seq pseq :rev-seq rseq :who who
                                                                 :based-on part-based :facts indexed}])
                                                      (assoc ps part pseq)
                                                      imw'
                                                      bops']))
                                                 [meta3
                                                  []
                                                  []
                                                  {}
                                                  (into (vec (:index-meta-writes perm-res))
                                                        (map (fn [[[ipt iidx] im']]
                                                               [(part-idx-subkey ipt iidx) im'])
                                                             rev-idx-meta-writes))
                                                  []]
                                                 by-part)
                                                vis-after (holder-see-parts meta4 who active-verifiers)
                                                ans (make-answer lane act-id act-digest :taken nil
                                                                 rule-dg colocated-bp door-time part-seqs vis-after)]
                                            {:answer ans
                                             :lane-meta (if use-subindex-consumed?
                                                          (dissoc meta4 :spent-vouchers :consumed-watches :used-perm-ids :cas)
                                                          meta4)
                                             :new-consumed (into base-consumed (:extra-consumed perm-res))
                                             :cas-writes (:cas-writes perm-res)
                                             :place-writes place-writes
                                             :part-logs part-logs
                                             :index-meta-writes idx-meta-writes
                                             :bucket-ops bucket-ops
                                             :line-entry [lseq {:act-id act-id :verdict :taken :reason nil
                                                                :rule-digest rule-dg :base-point colocated-bp
                                                                :part-seqs part-seqs :raw-act raw-act}]}))))))))))))))))))))))

(defn decide-lane-act
  "Total, fail-safe Waist-1 gate decision (`[R7]`): never throws uncaught exceptions on
  arbitrary malformed depot records."
  ([raw-act existing-answer lane-meta current-places base-head base-cas]
   (decide-lane-act raw-act existing-answer lane-meta current-places base-head base-cas nil nil))
  ([raw-act existing-answer lane-meta current-places base-head base-cas lane-cas consumed-set]
   (try
     (decide-lane-act-inner raw-act existing-answer lane-meta current-places base-head base-cas lane-cas consumed-set)
     (catch Throwable _
       (let [lane (:lane raw-act)
             act-id (:act-id raw-act)
             bp (if (valid-bp? (:base-point base-head)) (:base-point base-head) [:genesis 0])
             lseq (inc (long (:line-seq lane-meta 0)))
             safe-dg (edge/sha256-canon [:malformed-structure (str act-id)])
             ans (make-answer lane act-id safe-dg :refused :malformed-act-structure
                              eval15/edition-id bp 0 {} #{})]
         {:answer ans
          :lane-meta (when lane-meta (assoc lane-meta :line-seq lseq))
          :line-entry [lseq {:act-id act-id :verdict :refused :reason :malformed-act-structure
                             :rule-digest eval15/edition-id :base-point bp :part-seqs {}}]})))))

;; ---------------------------------------------------------------------------
;; `:base` Microbatch Decision Function (`[R7]`, `[R8]`)
;; ---------------------------------------------------------------------------

(defn- decide-base-act-inner
  [raw-act existing-answer base-head base-cas]
  (if (or (not (and (map? raw-act) (not (sorted? raw-act))))
          (not= :base (:lane raw-act))
          (not (and (vector? (:act-id raw-act))
                    (= 2 (count (:act-id raw-act)))
                    (= :base (first (:act-id raw-act)))
                    (uuid? (second (:act-id raw-act))))))
    {:stray? true}
    (let [act-id (:act-id raw-act)
          raw-dt (:door-time raw-act)
          bad-dt? (and (some? raw-dt) (not (int? raw-dt)))
          val-chk (edge/validate-value (dissoc raw-act :door-time))]
      (if (or bad-dt? (not (:ok? val-chk)))
        {:answer {:act-id act-id
                  :act-digest (edge/sha256-canon [:malformed (str act-id)])
                  :verdict :refused
                  :reason (if bad-dt? :malformed-door-time (:reason val-chk))}}
        (let [dg (edge/sha256-canon (dissoc raw-act :door-time))]
          (if existing-answer
            (if (= dg (:act-digest existing-answer))
              {:replay? true :answer existing-answer}
              {:conflict? true :answer existing-answer})
            (let [head0 (or base-head
                            {:genesis-id :alpha
                             :stamp 0
                             :base-point [:alpha 0]
                             :dag-ancestors {:alpha 0}
                             :owners {}
                             :threshold-k 1
                             :active-verifiers {}
                             :limits {:max-act-bytes 262144
                                      :per-sender-inbox-quota 32}
                             :channels {:head 0 :stable 0}
                             :clock-epoch 0
                             :edition-manifest (eval15/edition-manifest-value)})
                  cas0 (or base-cas (:by-digest (eval15/day1-seed-bundles)))
                  cur-stamp (long (:stamp head0 0))
                  stamp' (inc cur-stamp)
                  gen-id (:genesis-id head0 :alpha)
                  bp' [gen-id stamp']
                  op (:base-op raw-act)]
              (cond
                (not (map? op))
                {:answer {:act-id act-id :act-digest dg :verdict :refused
                          :reason :malformed-base-op :base-point (:base-point head0)}}

                ;; `[R8]`: `:base/genesis` allowed ONLY at `stamp == 0` AND requires `2k > n`
                ;; verified signatures from the proposed `:owners` map!
                (= :base/genesis (:kind op))
                (let [owners (:owners op)
                      g-id (or (:genesis-id op) :alpha)]
                  (cond
                    (pos? cur-stamp)
                    {:answer {:act-id act-id :act-digest dg :verdict :refused
                              :reason :base-already-initialized :base-point (:base-point head0)}}

                    (or (not (valid-owners-map? owners)) (not (keyword? g-id)))
                    {:answer {:act-id act-id :act-digest dg :verdict :refused
                              :reason :invalid-base-genesis-owners :base-point (:base-point head0)}}

                    (< (count (verify-act-signatures raw-act owners))
                       (inc (quot (count owners) 2)))
                    {:answer {:act-id act-id :act-digest dg :verdict :refused
                              :reason :insufficient-base-genesis-signatures :base-point (:base-point head0)}}

                    :else
                    (let [k (inc (quot (count owners) 2))
                          head' (-> head0
                                    (assoc :genesis-id g-id)
                                    (assoc :stamp 1 :base-point [g-id 1])
                                    (assoc :dag-ancestors {g-id 1})
                                    (assoc :owners owners :threshold-k k)
                                    (cond-> (map? (:active-verifiers op))
                                      (assoc :active-verifiers (:active-verifiers op)))
                                    (cond-> (map? (:limits op))
                                      (assoc :limits (:limits op)))
                                    (cond-> (map? (:channels op))
                                      (assoc :channels (:channels op))))]
                      {:taken? true
                       :answer {:act-id act-id :act-digest dg :verdict :taken :base-point (:base-point head')}
                       :base-head head'
                       :base-cas (merge cas0 (if (map? (:bundles op)) (:bundles op) {}))})))

                ;; Non-genesis `:base` ops require `:base` already initialized!
                (zero? cur-stamp)
                {:answer {:act-id act-id :act-digest dg :verdict :refused
                          :reason :base-not-yet-initialized :base-point (:base-point head0)}}

                (and (not= :operator/clock-or-deploy (:kind op))
                     (< (count (verify-act-signatures raw-act (:owners head0)))
                        (long (:threshold-k head0 1))))
                {:answer {:act-id act-id :act-digest dg :verdict :refused
                          :reason :insufficient-base-owner-quorum :base-point (:base-point head0)}}

                :else
                (case (:kind op)
                  :base/add-verifier
                  (let [b (:bundle op)
                        vdg (when (map? b) (:bundle/digest b))]
                    (if-not (and (map? b) (string? vdg))
                      {:answer {:act-id act-id :act-digest dg :verdict :refused
                                :reason :malformed-verifier-bundle :base-point (:base-point head0)}}
                      (let [head' (-> head0
                                      (assoc :stamp stamp' :base-point bp')
                                      (assoc-in [:dag-ancestors gen-id] stamp')
                                      (assoc-in [:active-verifiers vdg] (:meta op {:active? true})))]
                        {:taken? true
                         :answer {:act-id act-id :act-digest dg :verdict :taken :base-point bp'}
                         :base-head head'
                         :base-cas (assoc cas0 vdg b)})))

                  :base/revoke-verifier
                  (let [vdg (:verifier-digest op)]
                    (if-not (string? vdg)
                      {:answer {:act-id act-id :act-digest dg :verdict :refused
                                :reason :malformed-verifier-digest :base-point (:base-point head0)}}
                      (let [head' (-> head0
                                      (assoc :stamp stamp' :base-point bp')
                                      (assoc-in [:dag-ancestors gen-id] stamp')
                                      (update :active-verifiers dissoc vdg))]
                        {:taken? true
                         :answer {:act-id act-id :act-digest dg :verdict :taken :base-point bp'}
                         :base-head head'
                         :base-cas cas0})))

                  :base/promote-bundle
                  (let [bundles (:bundles op)]
                    (if-not (and (vector? bundles) (every? map? bundles))
                      {:answer {:act-id act-id :act-digest dg :verdict :refused
                                :reason :malformed-promotion-bundles :base-point (:base-point head0)}}
                      (let [cas' (reduce (fn [c b] (assoc c (:bundle/digest b) b)) cas0 bundles)
                            bad? (some (fn [b]
                                         (or (not (string? (:bundle/digest b)))
                                             (not= (:bundle/digest b)
                                                   (edge/sha256-canon (dissoc b :bundle/digest)))
                                             (edge/has-vouchers? (:bundle/tree b))
                                             (not (set? (:bundle/deps b #{})))
                                             (not-every? #(contains? cas' %) (:bundle/deps b #{}))))
                                       bundles)]
                        (if bad?
                          {:answer {:act-id act-id :act-digest dg :verdict :refused
                                    :reason :promotion-integrity-or-voucher-check-failed
                                    :base-point (:base-point head0)}}
                          (let [ch (if (keyword? (:channel op)) (:channel op) :head)
                                head' (-> head0
                                          (assoc :stamp stamp' :base-point bp')
                                          (assoc-in [:dag-ancestors gen-id] stamp')
                                          (assoc-in [:channels ch] stamp')
                                          (assoc-in [:channels :head] stamp'))]
                            {:taken? true
                             :answer {:act-id act-id :act-digest dg :verdict :taken :base-point bp'}
                             :base-head head'
                             :base-cas cas'})))))

                  :base/merge-deployment
                  (let [fbp (:foreign-base-point op)]
                    (if-not (valid-bp? fbp)
                      {:answer {:act-id act-id :act-digest dg :verdict :refused
                                :reason :malformed-foreign-base-point :base-point (:base-point head0)}}
                      (let [[foreign-gen foreign-stamp] fbp
                            head' (-> head0
                                      (assoc :stamp stamp' :base-point bp')
                                      (assoc-in [:dag-ancestors gen-id] stamp')
                                      (update-in [:dag-ancestors foreign-gen]
                                                 #(max (long (or % 0)) (long foreign-stamp))))]
                        {:taken? true
                         :answer {:act-id act-id :act-digest dg :verdict :taken :base-point bp'}
                         :base-head head'
                         :base-cas (merge cas0 (if (map? (:foreign-cas op)) (:foreign-cas op) {}))})))

                  :operator/clock-or-deploy
                  (if-not (valid-boundary-seal? (:sealed op) (:pub-b64 operator-keypair))
                    {:answer {:act-id act-id :act-digest dg :verdict :refused
                              :reason :unsealed-operator-fact :base-point (:base-point head0)}}
                    (let [pay (get-in op [:sealed :payload])
                          ce  (when (map? pay) (:clock-epoch pay))
                          ep  (when (map? pay) (:extra-primitives pay))]
                      (if (or (not (map? pay))
                              (and (some? ce) (not (int? ce)))
                              (and (some? ep) (not (and (coll? ep) (every? keyword? ep)))))
                        {:answer {:act-id act-id :act-digest dg :verdict :refused
                                  :reason :malformed-operator-payload :base-point (:base-point head0)}}
                        (let [head' (-> head0
                                        (assoc :stamp stamp' :base-point bp')
                                        (assoc-in [:dag-ancestors gen-id] stamp')
                                        (cond-> (int? ce)
                                          (assoc :clock-epoch (long ce)))
                                        (cond-> (some? ep)
                                          (assoc :edition-manifest
                                                 (eval15/edition-manifest-value (set ep)))))]
                          {:taken? true
                           :answer {:act-id act-id :act-digest dg :verdict :taken :base-point bp'}
                           :base-head head'
                           :base-cas cas0}))))

                  {:answer {:act-id act-id :act-digest dg :verdict :refused
                            :reason :unknown-base-op :base-point (:base-point head0)}})))))))))

(defn decide-base-act
  "Fail-safe `:base` microbatch decision (`[R7]`)."
  [raw-act existing-answer base-head base-cas]
  (try
    (decide-base-act-inner raw-act existing-answer base-head base-cas)
    (catch Throwable _
      {:answer {:act-id (:act-id raw-act)
                :act-digest (edge/sha256-canon [:malformed-base (str (:act-id raw-act))])
                :verdict :refused
                :reason :malformed-base-act-structure}})))

;; ---------------------------------------------------------------------------
;; Cooperative Chunked Backfill & Exact Deterministic Judged-Line Rebuild (`[R11]`)
;; ---------------------------------------------------------------------------

(defn backfill-index-chunk
  [fold-bundle cas lane part index-id part-log-entries current-meta buckets-map]
  (loop [entries (seq part-log-entries)
         places-acc {}
         bmap buckets-map
         last-seq (long (:at-part-seq current-meta 0))]
    (if-not entries
      {:status :live
       :at-part-seq last-seq
       :buckets bmap}
      (let [entry (first entries)
            pseq (long (:part-seq entry))
            rseq (long (:rev-seq entry))
            step-res
            (reduce
             (fn [[pa bm] f]
               (let [prev (get pa [(:e f) (:k f)])
                     ev {:e (:e f) :k (:k f) :op (:op f) :v (:val f) :prev prev :part-seq pseq}
                     r (eval15/run-eval15
                        [:app (:bundle/tree fold-bundle) [[:lit ev]]]
                        {:max-steps 4000 :max-bytes 131072 :cas cas :allowed-read-parts #{[lane part]}})]
                 (if (and (:ok? r) (vector? (:val r)))
                   (let [grouped (group-by second (:val r))
                         bm' (reduce-kv
                              (fn [m bk raw-ops]
                                (let [bsub (part-idx-bucket-subkey part index-id bk)
                                      ops (mapv (fn [[op _ ek ev']] [op ek ev']) raw-ops)]
                                  (assoc m bsub (apply-bucket-mutations (get m bsub) ops pseq rseq))))
                              bm
                              grouped)]
                     [(assoc pa [(:e f) (:k f)] {:op (:op f) :val (:val f) :part-seq pseq}) bm'])
                   (reduced [:stale (or (:fault r) {:reason :bad-fold-return})]))))
             [places-acc bmap]
             (:facts entry))]
        (if (= :stale (first step-res))
          {:status :stale :fault (second step-res) :at-part-seq last-seq :buckets bmap}
          (recur (next entries) (first step-res) (second step-res) pseq))))))

(defn rebuild-from-judged-line
  "`[R11]` Exact Deterministic Rebuild From Judged Line:
  Reconstructs domain places, permissions, `threshold-k`, per-part `rev-seq`, local CAS
  bundles (`:admin/put-cas-bundle`), and W2.7 `BucketPage`s purely from judged `Taken`
  entries — zero live clocks, zero `$$base-policy-head`, zero historical validator re-runs!"
  [lane judged-line-entries base-cas-bundles]
  (reduce
   (fn [state [_ entry]]
     (if (not= :taken (:verdict entry))
       state
       (let [raw (:raw-act entry)
             who (:who raw)]
         (cond
           ;; Making act
           (some? (:birth raw))
           (let [b (:birth raw)
                 owners (:owners b)
                 s73? (boolean (:enforce-s73? b true))
                 init-k (long (or (:threshold-k b) (inc (quot (count owners) 2))))
                 floor (set (:clearance-floor b #{}))
                 sanitized-ip (into {}
                                    (map (fn [[pid p]]
                                           [pid {:id pid
                                                 :holder (:holder p)
                                                 :allows (:allows p)
                                                 :parts (:parts p)
                                                 :given-by who
                                                 :lent-from (:lent-from p)
                                                 :floor-cleared? (boolean (seq floor))
                                                 :auth-verifier (:auth-verifier p :core-key)
                                                 :active? true}]))
                                    (or (:initial-perms b) {}))
                 init-parts {:private {:head-part-seq 0 :rev-seq 1 :clearance-floor floor}
                             :export  {:head-part-seq 0 :rev-seq 1 :clearance-floor floor}
                             :inbox   {:head-part-seq 0 :rev-seq 1 :clearance-floor floor}}
                 facts (vec (:facts raw []))
                 by-part (group-by :part facts)]
             (reduce-kv
              (fn [st part pfacts]
                (let [pseq 1
                      rseq 1]
                  (reduce (fn [s f]
                            (assoc-in s [:places part [(:e f) (:k f)]]
                                      {:part part :e (:e f) :k (:k f)
                                       :part-seq pseq :rev-seq rseq
                                       :op (or (:op f) :value) :val (:v f) :who who}))
                          (assoc-in st [:parts part]
                                    {:head-part-seq pseq :rev-seq rseq :clearance-floor floor})
                          pfacts)))
              {:lane-clearance-floor floor
               :gov {:owners owners
                     :floor-cleared-owners (set (keys owners))
                     :threshold-k init-k
                     :enforce-s73? s73?
                     :closed? false}
               :perms sanitized-ip
               :cas (or base-cas-bundles {})
               :indexes {}
               :places {}
               :buckets {}
               :parts init-parts}
              by-part))

           ;; Governance act (`[R11]`: exact `threshold-k` & `rev-seq` parity!)
           (some? (:gov-op raw))
           (let [gop (:gov-op raw)
                 gov (:gov state)
                 pre-owners (:owners gov)
                 k (long (:threshold-k gov))
                 s73? (boolean (:enforce-s73? gov true))
                 needed-k (if (and s73? (>= (count pre-owners) 2)) (max 2 k) k)]
             (case (:op gop)
               :gov/add-owner
               (let [owners' (assoc pre-owners (:principal gop) (:pub-b64 gop))
                     new-k (if (int? (:new-threshold-k gop))
                             (long (:new-threshold-k gop))
                             (max needed-k (inc (quot (count owners') 2))))]
                 (-> state
                     (assoc-in [:gov :owners] owners')
                     (assoc-in [:gov :threshold-k] new-k)))

               :gov/remove-owner
               (let [owners' (dissoc pre-owners (:principal gop))
                     new-k (if (int? (:new-threshold-k gop))
                             (long (:new-threshold-k gop))
                             (min k (count owners')))
                     parts' (into {} (map (fn [[p pm]] [p (update pm :rev-seq inc)])) (:parts state))
                     idxs' (into {} (map (fn [[[ipt iidx] im]]
                                           [[ipt iidx] (assoc im :rev-seq (get-in parts' [ipt :rev-seq] 2))]))
                                 (:indexes state))]
                 (-> state
                     (assoc :parts parts' :indexes idxs')
                     (assoc-in [:gov :owners] owners')
                     (assoc-in [:gov :threshold-k] new-k)))

               :gov/set-threshold
               (assoc-in state [:gov :threshold-k] (long (:threshold-k gop)))

               :gov/close-lane
               (let [parts' (into {} (map (fn [[p pm]] [p (update pm :rev-seq inc)])) (:parts state))]
                 (-> state
                     (assoc :parts parts')
                     (assoc-in [:gov :closed?] true)))

               state))

           ;; Ordinary / Permission / CAS / Index / Fact act (`[R11]`)
           :else
           (let [po (:perm-op raw)
                 under (:under raw)
                 st1
                 (if-not po
                   state
                   (case (:op po)
                     :perm/grant
                     (let [p (:perm po)
                           forced-lf (if (uuid? under) under (:lent-from p))]
                       (assoc-in state [:perms (:id p)]
                                 (assoc p :lent-from forced-lf :active? true :given-by who)))

                     :perm/revoke
                     (let [[clean-perms rparts _]
                           (prune-revoked-tree (:perms state) (:perm-id po) (keys (:parts state)))
                           parts' (reduce (fn [pm pt] (update-in pm [pt :rev-seq] (fnil inc 1)))
                                          (:parts state)
                                          rparts)
                           idxs' (reduce (fn [im [k row]]
                                           (if (contains? rparts (first k))
                                             (assoc im k (assoc row :rev-seq (get-in parts' [(first k) :rev-seq] 1)))
                                             im))
                                         (:indexes state)
                                         (:indexes state))]
                       (assoc state :perms clean-perms :parts parts' :indexes idxs'))

                     :perm/grant-release
                     (let [rel (:release po)
                           clr (:clear-part-floor po)]
                       (cond-> state
                         (map? rel) (assoc-in [:releases (:release/id rel)] rel)
                         (some? clr) (assoc-in [:parts clr :clearance-floor] #{})))

                     :perm/end-release
                     (let [rid (:release-id po)
                           existing-rel (get-in state [:releases rid])
                           rparts (into #{}
                                        (keep (fn [[fl fp]] (when (= fl lane) fp)))
                                        (:release/from-parts existing-rel #{}))
                           parts' (reduce (fn [pm pt] (update-in pm [pt :rev-seq] (fnil inc 1)))
                                          (:parts state)
                                          rparts)
                           idxs' (reduce (fn [im [k row]]
                                           (if (contains? rparts (first k))
                                             (assoc im k (assoc row :rev-seq (get-in parts' [(first k) :rev-seq] 1)))
                                             im))
                                         (:indexes state)
                                         (:indexes state))]
                       (-> state
                           (update :releases dissoc rid)
                           (assoc :parts parts' :indexes idxs')))

                     :admin/register-index
                     (let [pt (:part po)
                           idx (:index-id po)
                           head-s (long (get-in state [:parts pt :head-part-seq] 0))
                           rseq (long (get-in state [:parts pt :rev-seq] 1))]
                       (assoc-in state [:indexes [pt idx]]
                                 {:fold-digest (:fold-digest po)
                                  :status (if (zero? head-s) :live :backfilling)
                                  :at-part-seq 0
                                  :rev-seq rseq}))

                     ;; `[R11]`: Track `:admin/put-cas-bundle` so custom local index folds rebuild!
                     :admin/put-cas-bundle
                     (let [b (:bundle po)]
                       (assoc-in state [:cas (:bundle/digest b)] b))

                     state))
                 facts (vec (:facts raw []))
                 by-part (group-by :part facts)
                 default-floor (:lane-clearance-floor st1 #{})]
             (reduce-kv
              (fn [st part pfacts]
                (let [pm0 (get-in st [:parts part] {:head-part-seq 0 :rev-seq 1 :clearance-floor default-floor})
                      pseq (long (get (:part-seqs entry) part (inc (long (:head-part-seq pm0 0)))))
                      rseq (long (:rev-seq pm0 1))
                      st-part (assoc-in st [:parts part]
                                        (assoc pm0 :head-part-seq pseq :rev-seq rseq))]
                  (reduce
                   (fn [s f]
                     (let [prev (get-in s [:places part [(:e f) (:k f)]])
                           op (or (:op f) :value)
                           s' (assoc-in s [:places part [(:e f) (:k f)]]
                                        {:part part :e (:e f) :k (:k f)
                                         :part-seq pseq :rev-seq rseq
                                         :op op :val (:v f) :who who})
                           cas-now (:cas s')]
                       (reduce-kv
                        (fn [si [ipt idx-id] im]
                          (if (and (= ipt part) (= :live (:status im)))
                            (let [fb (get cas-now (:fold-digest im))
                                  ev {:e (:e f) :k (:k f) :op op :v (:v f) :prev prev :part-seq pseq}
                                  r (when fb
                                      (eval15/run-eval15
                                       [:app (:bundle/tree fb) [[:lit ev]]]
                                       {:max-steps 4000 :max-bytes 131072
                                        :cas cas-now :allowed-read-parts #{[lane part]}}))]
                              (if (and r (:ok? r) (vector? (:val r)))
                                (let [grouped (group-by second (:val r))]
                                  (reduce-kv
                                   (fn [sib bk raw-ops]
                                     (let [bsub (part-idx-bucket-subkey part idx-id bk)
                                           ops (mapv (fn [[bop _ ek ev']] [bop ek ev']) raw-ops)
                                           old-p (get-in sib [:buckets bsub])]
                                       (-> sib
                                           (assoc-in [:indexes [part idx-id] :at-part-seq] pseq)
                                           (assoc-in [:indexes [part idx-id] :rev-seq] rseq)
                                           (assoc-in [:buckets bsub]
                                                     (apply-bucket-mutations old-p ops pseq rseq)))))
                                   si
                                   grouped))
                                (assoc-in si [:indexes [part idx-id] :status] :stale)))
                            si))
                        s'
                        (:indexes s'))))
                   st-part
                   pfacts)))
              st1
              by-part))))))
   {}
   (sort-by first judged-line-entries)))

;; ---------------------------------------------------------------------------
;; Rama 1.6.0 Module Definition (`Waist1Store` — All PStates Naturally Aligned `[R6]`)
;; ---------------------------------------------------------------------------

(defmodule Waist1Store [setup topologies]
  (set-launch-module-dynamic-option! setup "pstate.proxy.limit" 20000)

  (declare-depot setup *base-depot (hash-by extract-lane-key))
  (declare-depot setup *lane-depot (hash-by extract-lane-key))

  (let [mb (microbatch-topology topologies "microbatch-base-gate")
        st (stream-topology topologies "streaming-lane-gate")]

    ;; `:base` PStates: `$$base-answers` keyed by `lkey` (`":base"`) + subindexed `act-subkey` (`[R6]`)
    (declare-pstate mb $$base-answers {String (map-schema String IPersistentMap {:subindex? true})})
    (declare-pstate mb $$base-policy-head {Keyword IPersistentMap})
    (declare-pstate mb $$base-cas {Keyword IPersistentMap})

    (<<sources mb
      (source> *base-depot {:start-from :beginning} :> %records)
      (%records :> *raw)
      (preflight-record *raw :> [*stray? *lkey *asub _])
      (<<if (not *stray?)
        (local-select> [(path/keypath *lkey *asub)] $$base-answers :> *existing)
        (local-select> [(path/keypath :global)] $$base-policy-head :> *head0)
        (local-select> [(path/keypath :global)] $$base-cas :> *cas0)
        (decide-base-act *raw *existing *head0 *cas0 :> *res)
        (<<if (not-skipped-base? *res)
          (get *res :answer :> *ans)
          (local-transform> [(path/keypath *lkey *asub) (path/termval *ans)] $$base-answers)
          (<<if (get *res :taken?)
            (get *res :base-head :> *new-head)
            (get *res :base-cas :> *new-cas)
            (local-transform> [(path/keypath :global) (path/termval *new-head)] $$base-policy-head)
            (local-transform> [(path/keypath :global) (path/termval *new-cas)] $$base-cas)
            (ops/current-task-id :> *deciding-task)
            (|all)
            (ops/current-task-id :> *this-task)
            (<<if (not= *this-task *deciding-task)
              (local-transform> [(path/keypath :global) (path/termval *new-head)] $$base-policy-head)
              (local-transform> [(path/keypath :global) (path/termval *new-cas)] $$base-cas))))))

    ;; User/Group Lane PStates: EVERY top-level key is `*lkey` (`[R6]`, `[R9]`)!
    (declare-pstate st $$lane-answers {String (map-schema String IPersistentMap {:subindex? true})})
    (declare-pstate st $$lane-meta {String IPersistentMap})
    (declare-pstate st $$lane-cas {String (map-schema String IPersistentMap {:subindex? true})})
    (declare-pstate st $$lane-consumed {String (map-schema String Boolean {:subindex? true})})
    (declare-pstate st $$lane-line {String (map-schema Long IPersistentMap {:subindex? true})})
    (declare-pstate st $$part-places {String (map-schema String IPersistentMap {:subindex? true})})
    (declare-pstate st $$part-log {String (map-schema String IPersistentMap {:subindex? true})})
    (declare-pstate st $$index-meta {String (map-schema String IPersistentMap {:subindex? true})})
    (declare-pstate st $$index-buckets {String (map-schema String IPersistentMap {:subindex? true})})
    (declare-pstate st $$lane-transient-skews {String (map-schema String IPersistentMap {:subindex? true})})
    (declare-pstate st $$lane-strays {String (set-schema String {:subindex? true})})

    (<<sources st
      (source> *lane-depot {:start-from :beginning :retry-mode :all-after} :> *raw)
      (preflight-record *raw :> [*stray? *lkey *asub *needed-places])
      (<<cond
        (case> *stray?)
        (stray-tag *raw :> *s-tag)
        (local-transform> [(path/keypath *lkey) path/NONE-ELEM (path/termval *s-tag)]
                          $$lane-strays)

        (default>)
        (local-select> [(path/keypath *lkey *asub)] $$lane-answers :> *existing-ans)
        (local-select> [(path/keypath *lkey)] $$lane-meta :> *meta0)
        (local-select> [(path/keypath :global)] $$base-policy-head :> *base-head)
        (local-select> [(path/keypath :global)] $$base-cas :> *base-cas)

        ;; Pre-fetch candidate single-use voucher/watch/perm keys from subindexed `$$lane-consumed`
        (extract-consumed-probes *raw :> *c-probes)
        (loop<- [*ctodo *c-probes
                 *cset #{} :> *consumed-set]
          (<<if (empty? *ctodo)
            (:> *cset)
            (else>)
            (first *ctodo :> *ck)
            (local-select> [(path/keypath *lkey *ck)] $$lane-consumed :> *hit)
            (conj-if-some *cset *ck *hit :> *next-cset)
            (continue> (rest *ctodo) *next-cset)))

        ;; Pre-fetch needed local CAS bundles from subindexed `$$lane-cas` (`[R9]`)
        (extract-needed-cas-digests *meta0 :> *cas-dgs)
        (loop<- [*dtodo *cas-dgs
                 *lcas {} :> *lane-cas]
          (<<if (empty? *dtodo)
            (:> *lcas)
            (else>)
            (first *dtodo :> *dg)
            (local-select> [(path/keypath *lkey *dg)] $$lane-cas :> *bval)
            (assoc-if-some *lcas *dg *bval :> *next-lcas)
            (continue> (rest *dtodo) *next-lcas)))

        ;; Pre-fetch touched / CAS / validator places from subindexed `$$part-places`
        (merge-validator-places *needed-places *meta0 :> *all-needed)
        (loop<- [*todo *all-needed
                 *acc {} :> *current-places]
          (<<if (empty? *todo)
            (:> *acc)
            (else>)
            (first *todo :> *psub)
            (local-select> [(path/keypath *lkey *psub)] $$part-places :> *fval)
            (assoc-if-some *acc *psub *fval :> *next-acc)
            (continue> (rest *todo) *next-acc)))

        (decide-lane-act *raw *existing-ans *meta0 *current-places *base-head *base-cas *lane-cas *consumed-set :> *d)

        (<<if (get *d :transient?)
          (get *d :answer :> *t-ans)
          (local-transform> [(path/keypath *lkey *asub) (path/termval *t-ans)] $$lane-transient-skews))

        (<<if (not-skipped-decision? *d)
          (get *d :answer :> *ans)
          (local-transform> [(path/keypath *lkey *asub) (path/termval *ans)] $$lane-answers)

          (get *d :lane-meta :> *meta1)
          (<<if (some? *meta1)
            (local-transform> [(path/keypath *lkey) (path/termval *meta1)] $$lane-meta))

          (get *d :new-consumed [] :> *nc-init)
          (loop<- [*nc-todo *nc-init :> *nc-done]
            (<<if (empty? *nc-todo)
              (:> true)
              (else>)
              (first *nc-todo :> *nck)
              (local-transform> [(path/keypath *lkey *nck) (path/termval true)] $$lane-consumed)
              (continue> (rest *nc-todo))))

          (get *d :cas-writes [] :> *cw-init)
          (loop<- [*cw-todo *cw-init :> *cw-done]
            (<<if (empty? *cw-todo)
              (:> true)
              (else>)
              (first *cw-todo :> [*cdg *cbundle])
              (local-transform> [(path/keypath *lkey *cdg) (path/termval *cbundle)] $$lane-cas)
              (continue> (rest *cw-todo))))

          (get *d :line-entry :> *le)
          (<<if (some? *le)
            (nth *le 0 :> *lseq)
            (nth *le 1 :> *lrow)
            (local-transform> [(path/keypath *lkey *lseq) (path/termval *lrow)] $$lane-line))

          (get *d :place-writes [] :> *pw-init)
          (loop<- [*pw-todo *pw-init :> *pw-done]
            (<<if (empty? *pw-todo)
              (:> true)
              (else>)
              (first *pw-todo :> [*wpsub *wprow])
              (local-transform> [(path/keypath *lkey *wpsub) (path/termval *wprow)] $$part-places)
              (continue> (rest *pw-todo))))

          (get *d :part-logs [] :> *pl-init)
          (loop<- [*pl-todo *pl-init :> *pl-done]
            (<<if (empty? *pl-todo)
              (:> true)
              (else>)
              (first *pl-todo :> [*plsub *plrow])
              (local-transform> [(path/keypath *lkey *plsub) (path/termval *plrow)] $$part-log)
              (continue> (rest *pl-todo))))

          (get *d :index-meta-writes [] :> *im-init)
          (loop<- [*im-todo *im-init :> *im-done]
            (<<if (empty? *im-todo)
              (:> true)
              (else>)
              (first *im-todo :> [*imsub *imrow])
              (local-transform> [(path/keypath *lkey *imsub) (path/termval *imrow)] $$index-meta)
              (continue> (rest *im-todo))))

          (get *d :bucket-ops [] :> *bo-init)
          (loop<- [*bo-todo *bo-init :> *bo-done]
            (<<if (empty? *bo-todo)
              (:> true)
              (else>)
              (first *bo-todo :> [*bbsub *bspec])
              (make-bucket-updater *bspec :> *bupdater)
              (local-transform> [(path/keypath *lkey *bbsub) (path/term *bupdater)] $$index-buckets)
              (continue> (rest *bo-todo)))))))

    (<<query-topology topologies "lane-rights"
      [*lane *part *asker :> *rights]
      (lane-routing-key *lane :> *lkey)
      (|hash *lkey)
      (local-select> [(path/keypath *lkey)] $$lane-meta :> *lmeta)
      (local-select> [(path/keypath :global)] $$base-policy-head :> *bhead)
      (compute-lane-rights *part *asker *lmeta *bhead :> *rights)
      (|origin))))

;; ---------------------------------------------------------------------------
;; Product-Path Door Client Helpers (`[R6]`, `[R8]`, `$rama-pitfalls` #12/#13/#15)
;; Notice: ZERO `{:pkey}` overrides on any `$$lane-*` / `$$part-*` / `$$index-*` PState!
;; ---------------------------------------------------------------------------

(defn sign-act
  "Signs an act map (excluding `:signers` and `:door-time`) with `{principal-id keypair-map}`."
  [act signers-kps]
  (let [unsigned (dissoc act :signers :door-time)
        sigs (into {}
                   (map (fn [[principal kp]]
                          [principal (edge/sign-value :ed25519 (:priv kp) unsigned)]))
                   signers-kps)]
    (assoc act :signers sigs)))

(defn open-client
  [ipc]
  (let [mname (rama/get-module-name Waist1Store)]
    {:ipc ipc
     :module-name mname
     :base-count (atom 0)
     :base-depot (rama/foreign-depot ipc mname "*base-depot")
     :lane-depot (rama/foreign-depot ipc mname "*lane-depot")
     :base-answers (rama/foreign-pstate ipc mname "$$base-answers")
     :base-head (rama/foreign-pstate ipc mname "$$base-policy-head")
     :base-cas (rama/foreign-pstate ipc mname "$$base-cas")
     :lane-answers (rama/foreign-pstate ipc mname "$$lane-answers")
     :lane-meta (rama/foreign-pstate ipc mname "$$lane-meta")
     :lane-cas (rama/foreign-pstate ipc mname "$$lane-cas")
     :lane-consumed (rama/foreign-pstate ipc mname "$$lane-consumed")
     :lane-line (rama/foreign-pstate ipc mname "$$lane-line")
     :part-places (rama/foreign-pstate ipc mname "$$part-places")
     :part-log (rama/foreign-pstate ipc mname "$$part-log")
     :index-meta (rama/foreign-pstate ipc mname "$$index-meta")
     :index-buckets (rama/foreign-pstate ipc mname "$$index-buckets")
     :lane-strays (rama/foreign-pstate ipc mname "$$lane-strays")
     :lane-skews (rama/foreign-pstate ipc mname "$$lane-transient-skews")
     :lane-rights-q (rama/foreign-query ipc mname "lane-rights")}))

(defn submit-base!
  "Submits a `:base` act via the official product-path door with digest conflict detection."
  ([client act] (submit-base! client act {}))
  ([client act signers-kps]
   (let [aid (or (:act-id act) [:base (UUID/randomUUID)])
         prepared (assoc act :lane :base :act-id aid)
         signed (if (seq signers-kps) (sign-act prepared signers-kps) prepared)
         vc (edge/validate-value (dissoc signed :door-time))
         sent-dg (when (:ok? vc) (edge/sha256-canon (dissoc signed :door-time)))
         act' (assoc signed :door-time (System/currentTimeMillis))
         cnt (swap! (:base-count client) inc)
         bkey (lane-routing-key :base)
         asub (act-subkey (second aid))]
     (rama/foreign-append! (:base-depot client) act' :append-ack)
     (rtest/wait-for-microbatch-processed-count (:ipc client) (:module-name client) "microbatch-base-gate" cnt)
     ;; Natural top-level key alignment (`[R6]`): ZERO `{:pkey}` needed!
     (let [ans (rama/foreign-select-one [(path/keypath bkey asub)] (:base-answers client))]
       (if (and ans sent-dg (:act-digest ans) (not= sent-dg (:act-digest ans)))
         {:verdict :refused :reason :act-id-payload-conflict :standing-act-digest (:act-digest ans)}
         ans)))))

(defn submit-lane!
  "Submits a lane act via the official product-path door with digest conflict detection.
  Uses natural `[lkey asub]` top-level key routing with ZERO `{:pkey}` override (`[R6]`)."
  [client act signers-kps]
  (let [lane (:lane act)
        aid (or (:act-id act) [lane (UUID/randomUUID)])
        prepared (assoc act :act-id aid)
        signed (if (seq signers-kps) (sign-act prepared signers-kps) prepared)
        vc (edge/validate-value (dissoc signed :door-time))
        sent-dg (when (:ok? vc) (edge/sha256-canon (dissoc signed :door-time)))
        act' (assoc signed :door-time (System/currentTimeMillis))
        lkey (lane-routing-key lane)
        asub (act-subkey (second aid))]
    (rama/foreign-append! (:lane-depot client) act' :ack)
    (if-let [ans (rama/foreign-select-one [(path/keypath lkey asub)] (:lane-answers client))]
      (if (and sent-dg (:act-digest ans) (not= sent-dg (:act-digest ans)))
        {:verdict :refused :reason :act-id-payload-conflict :standing-act-digest (:act-digest ans)}
        ans)
      (rama/foreign-select-one [(path/keypath lkey asub)] (:lane-skews client)))))

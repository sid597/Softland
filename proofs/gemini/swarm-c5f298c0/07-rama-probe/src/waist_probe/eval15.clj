(ns waist-probe.eval15
  "Waist-1 15-Node Tagged Tree Metered Evaluator (`Eval15`), deterministic zero-I/O
  host primitives (Hooks H1-H3, H6), clearance-gated `:env-read`, and constructive
  Day-1 Waist-2 15-node bundles (including the self-hosted W2.3 Clojure-to-Tree compiler,
  W2.1 self-knowledge, W2.2 K-hop overlays, W2.4 OIDC/Passkey verifier, and W2.7
  Discourse Graph incremental index fold)."
  (:require [clojure.data.json :as json]
            [clojure.string :as str]
            [waist-probe.edge :as edge])
  (:import [java.nio.charset StandardCharsets]))

;; ---------------------------------------------------------------------------
;; Exact 15 Tagged AST Nodes & Edition Manifest (Hook H1)
;; ---------------------------------------------------------------------------

(def ^:const edition-id "waist1-eval15-2026-12-12-v1")

(def valid-node-tags
  #{:lit :var :let :if :do :fn :app :call-digest :fold
    :coll :get :update-coll :cmp :prim :env-read})

(def host-primitive-manifest
  {:sys/edition-manifest        {:in [] :out :map :base-cost 2}
   :math/add                    {:in [:int :int] :out :int :base-cost 1}
   :math/sub                    {:in [:int :int] :out :int :base-cost 1}
   :math/mul                    {:in [:int :int] :out :int :base-cost 2}
   :math/quot                   {:in [:int :int] :out :int :base-cost 2}
   :math/rem                    {:in [:int :int] :out :int :base-cost 2}
   :math/bit-and                {:in [:int :int] :out :int :base-cost 1}
   :math/bit-or                 {:in [:int :int] :out :int :base-cost 1}
   :math/bit-xor                {:in [:int :int] :out :int :base-cost 1}
   :str/concat                  {:in [:str :str] :out :str :base-cost 2}
   :str/slice                   {:in [:str :int :int] :out :str :base-cost 2}
   :str/utf8-len                {:in [:str] :out :int :base-cost 1}
   :str/lower-root              {:in [:str] :out :str :base-cost 2}
   :str/split-dot               {:in [:str] :out :vec :base-cost 3}
   :coll/count                  {:in [:any] :out :int :base-cost 1}
   :coll/seq-vec                {:in [:any] :out :vec :base-cost 2}
   :coll/range                  {:in [:int] :out :vec :base-cost 2}
   :coll/reduced                {:in [:any] :out :reduced :base-cost 1}
   :edn/read-bounded            {:in [:str] :out :any :base-cost 10}
   :json/parse-bounded          {:in [:str] :out :any :base-cost 10}
   :bytes/b64url-decode-utf8    {:in [:str] :out :str :base-cost 5}
   :digest/sha256-canon         {:in [:any] :out :str :base-cost 15}
   :digest/salted-commitment    {:in [:str :any] :out :str :base-cost 16}
   :crypto/hmac-sha256          {:in [:str :str] :out :str :base-cost 15}
   :crypto/ed25519-verify       {:in [:str :str :str] :out :bool :base-cost 40}
   :crypto/p256-sha256-verify   {:in [:str :str :str] :out :bool :base-cost 50}
   :crypto/rs256-verify         {:in [:str :str :str] :out :bool :base-cost 50}
   :crypto/verify-boundary-seal {:in [:str :any :str] :out :bool :base-cost 40}
   :voucher/has?                {:in [:any] :out :bool :base-cost 2}
   :voucher/inspect             {:in [:any] :out :vec :base-cost 4}
   :voucher/strip               {:in [:any] :out :any :base-cost 4}})

(defn edition-manifest-value
  ([] (edition-manifest-value #{}))
  ([extra-prims]
   {:edition-id edition-id
    :node-tags (vec (sort valid-node-tags))
    :node-count (count valid-node-tags)
    :primitives (into (sorted-map)
                      (merge host-primitive-manifest
                             (into {} (map (fn [p] [p {:in [:any] :out :any :base-cost 5}])) extra-prims)))}))

;; ---------------------------------------------------------------------------
;; Static Tree-Shape Cost & Validation (Line 6)
;; ---------------------------------------------------------------------------

(defn ast-shape-stats
  "Computes static node count and maximum AST depth of a 15-node tree.
  Rejects any unknown tag or malformed node structure."
  ([node] (ast-shape-stats node 0))
  ([node ^long depth]
   (cond
     (> depth 96)
     {:ok? false :reason :ast-too-deep}

     (not (and (vector? node) (pos? (count node))))
     {:ok? false :reason :ast-node-not-vector :node node}

     (not (contains? valid-node-tags (first node)))
     {:ok? false :reason :unknown-ast-tag :tag (first node)}

     :else
     (let [tag (first node)]
       (case tag
         :lit
         (if (= 2 (count node))
           (let [vc (edge/validate-value (second node))]
             (if (:ok? vc)
               {:ok? true :nodes 1 :max-depth (inc depth) :lit-bytes (:bytes vc)}
               vc))
           {:ok? false :reason :bad-lit-arity})

         :var
         (if (and (= 2 (count node)) (or (keyword? (second node)) (symbol? (second node))))
           {:ok? true :nodes 1 :max-depth (inc depth) :lit-bytes 0}
           {:ok? false :reason :bad-var-node})

         :let
         (if (and (= 3 (count node)) (vector? (second node)))
           (loop [bs (seq (second node))
                  nodes 1
                  md (inc depth)
                  lb 0]
             (if-not bs
               (let [rb (ast-shape-stats (nth node 2) (inc depth))]
                 (if-not (:ok? rb)
                   rb
                   {:ok? true
                    :nodes (+ nodes (long (:nodes rb)))
                    :max-depth (max md (long (:max-depth rb)))
                    :lit-bytes (+ lb (long (:lit-bytes rb)))}))
               (let [b (first bs)]
                 (if-not (and (vector? b) (= 2 (count b)) (or (keyword? (first b)) (symbol? (first b))))
                   {:ok? false :reason :bad-let-binding}
                   (let [re (ast-shape-stats (second b) (inc depth))]
                     (if-not (:ok? re)
                       re
                       (recur (next bs)
                              (+ nodes (long (:nodes re)))
                              (max md (long (:max-depth re)))
                              (+ lb (long (:lit-bytes re))))))))))
           {:ok? false :reason :bad-let-arity})

         :if
         (if (= 4 (count node))
           (let [rc (ast-shape-stats (nth node 1) (inc depth))
                 rt (when (:ok? rc) (ast-shape-stats (nth node 2) (inc depth)))
                 rf (when (:ok? rt) (ast-shape-stats (nth node 3) (inc depth)))]
             (cond
               (not (:ok? rc)) rc
               (not (:ok? rt)) rt
               (not (:ok? rf)) rf
               :else {:ok? true
                      :nodes (+ 1 (long (:nodes rc)) (long (:nodes rt)) (long (:nodes rf)))
                      :max-depth (max (long (:max-depth rc)) (long (:max-depth rt)) (long (:max-depth rf)))
                      :lit-bytes (+ (long (:lit-bytes rc)) (long (:lit-bytes rt)) (long (:lit-bytes rf)))}))
           {:ok? false :reason :bad-if-arity})

         :do
         (if (and (= 2 (count node)) (vector? (second node)) (pos? (count (second node))))
           (reduce (fn [acc sub]
                     (if-not (:ok? acc)
                       (reduced acc)
                       (let [r (ast-shape-stats sub (inc depth))]
                         (if-not (:ok? r)
                           (reduced r)
                           {:ok? true
                            :nodes (+ (long (:nodes acc)) (long (:nodes r)))
                            :max-depth (max (long (:max-depth acc)) (long (:max-depth r)))
                            :lit-bytes (+ (long (:lit-bytes acc)) (long (:lit-bytes r)))}))))
                   {:ok? true :nodes 1 :max-depth (inc depth) :lit-bytes 0}
                   (second node))
           {:ok? false :reason :bad-do-node})

         :fn
         (if (and (= 3 (count node))
                  (vector? (second node))
                  (every? #(or (keyword? %) (symbol? %)) (second node)))
           (let [rb (ast-shape-stats (nth node 2) (inc depth))]
             (if-not (:ok? rb)
               rb
               {:ok? true
                :nodes (inc (long (:nodes rb)))
                :max-depth (:max-depth rb)
                :lit-bytes (:lit-bytes rb)}))
           {:ok? false :reason :bad-fn-node})

         :app
         (if (and (= 3 (count node)) (vector? (nth node 2)))
           (reduce (fn [acc sub]
                     (if-not (:ok? acc)
                       (reduced acc)
                       (let [r (ast-shape-stats sub (inc depth))]
                         (if-not (:ok? r)
                           (reduced r)
                           {:ok? true
                            :nodes (+ (long (:nodes acc)) (long (:nodes r)))
                            :max-depth (max (long (:max-depth acc)) (long (:max-depth r)))
                            :lit-bytes (+ (long (:lit-bytes acc)) (long (:lit-bytes r)))}))))
                   (let [rf (ast-shape-stats (second node) (inc depth))]
                     (if-not (:ok? rf)
                       rf
                       (update rf :nodes inc)))
                   (nth node 2))
           {:ok? false :reason :bad-app-node})

         :call-digest
         (if (and (= 3 (count node)) (vector? (nth node 2)))
           (reduce (fn [acc sub]
                     (if-not (:ok? acc)
                       (reduced acc)
                       (let [r (ast-shape-stats sub (inc depth))]
                         (if-not (:ok? r)
                           (reduced r)
                           {:ok? true
                            :nodes (+ (long (:nodes acc)) (long (:nodes r)))
                            :max-depth (max (long (:max-depth acc)) (long (:max-depth r)))
                            :lit-bytes (+ (long (:lit-bytes acc)) (long (:lit-bytes r)))}))))
                   (let [rd (ast-shape-stats (second node) (inc depth))]
                     (if-not (:ok? rd)
                       rd
                       (update rd :nodes inc)))
                   (nth node 2))
           {:ok? false :reason :bad-call-digest-node})

         :fold
         (if (and (= 5 (count node)) (int? (nth node 4)) (pos? (long (nth node 4))))
           (let [r1 (ast-shape-stats (nth node 1) (inc depth))
                 r2 (when (:ok? r1) (ast-shape-stats (nth node 2) (inc depth)))
                 r3 (when (:ok? r2) (ast-shape-stats (nth node 3) (inc depth)))]
             (cond
               (not (:ok? r1)) r1
               (not (:ok? r2)) r2
               (not (:ok? r3)) r3
               :else {:ok? true
                      :nodes (+ 1 (long (:nodes r1)) (long (:nodes r2)) (long (:nodes r3)))
                      :max-depth (max (long (:max-depth r1)) (long (:max-depth r2)) (long (:max-depth r3)))
                      :lit-bytes (+ (long (:lit-bytes r1)) (long (:lit-bytes r2)) (long (:lit-bytes r3)))}))
           {:ok? false :reason :bad-fold-node})

         :coll
         (if (and (= 3 (count node))
                  (contains? #{:vec :map :set :tuple :list} (second node))
                  (vector? (nth node 2))
                  (or (not= :map (second node)) (even? (count (nth node 2)))))
           (reduce (fn [acc sub]
                     (if-not (:ok? acc)
                       (reduced acc)
                       (let [r (ast-shape-stats sub (inc depth))]
                         (if-not (:ok? r)
                           (reduced r)
                           {:ok? true
                            :nodes (+ (long (:nodes acc)) (long (:nodes r)))
                            :max-depth (max (long (:max-depth acc)) (long (:max-depth r)))
                            :lit-bytes (+ (long (:lit-bytes acc)) (long (:lit-bytes r)))}))))
                   {:ok? true :nodes 1 :max-depth (inc depth) :lit-bytes 0}
                   (nth node 2))
           {:ok? false :reason :bad-coll-node})

         :get
         (if (= 4 (count node))
           (let [r1 (ast-shape-stats (nth node 1) (inc depth))
                 r2 (when (:ok? r1) (ast-shape-stats (nth node 2) (inc depth)))
                 r3 (when (:ok? r2) (ast-shape-stats (nth node 3) (inc depth)))]
             (cond
               (not (:ok? r1)) r1
               (not (:ok? r2)) r2
               (not (:ok? r3)) r3
               :else {:ok? true
                      :nodes (+ 1 (long (:nodes r1)) (long (:nodes r2)) (long (:nodes r3)))
                      :max-depth (max (long (:max-depth r1)) (long (:max-depth r2)) (long (:max-depth r3)))
                      :lit-bytes (+ (long (:lit-bytes r1)) (long (:lit-bytes r2)) (long (:lit-bytes r3)))}))
           {:ok? false :reason :bad-get-node})

         :update-coll
         (if (and (= 5 (count node))
                  (contains? #{:assoc :dissoc :conj} (second node)))
           (let [r1 (ast-shape-stats (nth node 2) (inc depth))
                 r2 (when (:ok? r1) (ast-shape-stats (nth node 3) (inc depth)))
                 r3 (when (:ok? r2) (ast-shape-stats (nth node 4) (inc depth)))]
             (cond
               (not (:ok? r1)) r1
               (not (:ok? r2)) r2
               (not (:ok? r3)) r3
               :else {:ok? true
                      :nodes (+ 1 (long (:nodes r1)) (long (:nodes r2)) (long (:nodes r3)))
                      :max-depth (max (long (:max-depth r1)) (long (:max-depth r2)) (long (:max-depth r3)))
                      :lit-bytes (+ (long (:lit-bytes r1)) (long (:lit-bytes r2)) (long (:lit-bytes r3)))}))
           {:ok? false :reason :bad-update-coll-node})

         :cmp
         (if (and (= 4 (count node))
                  (contains? #{:eq :lt :lte :type} (second node)))
           (let [r1 (ast-shape-stats (nth node 2) (inc depth))
                 r2 (when (:ok? r1) (ast-shape-stats (nth node 3) (inc depth)))]
             (cond
               (not (:ok? r1)) r1
               (not (:ok? r2)) r2
               :else {:ok? true
                      :nodes (+ 1 (long (:nodes r1)) (long (:nodes r2)))
                      :max-depth (max (long (:max-depth r1)) (long (:max-depth r2)))
                      :lit-bytes (+ (long (:lit-bytes r1)) (long (:lit-bytes r2)))}))
           {:ok? false :reason :bad-cmp-node})

         :prim
         (if (and (= 3 (count node))
                  (keyword? (second node))
                  (vector? (nth node 2)))
           (reduce (fn [acc sub]
                     (if-not (:ok? acc)
                       (reduced acc)
                       (let [r (ast-shape-stats sub (inc depth))]
                         (if-not (:ok? r)
                           (reduced r)
                           {:ok? true
                            :nodes (+ (long (:nodes acc)) (long (:nodes r)))
                            :max-depth (max (long (:max-depth acc)) (long (:max-depth r)))
                            :lit-bytes (+ (long (:lit-bytes acc)) (long (:lit-bytes r)))}))))
                   {:ok? true :nodes 1 :max-depth (inc depth) :lit-bytes 0}
                   (nth node 2))
           {:ok? false :reason :bad-prim-node})

         :env-read
         (if (and (= 3 (count node))
                  (contains? #{:ctx-input :get :scan-range :index-get :part-meta} (second node)))
           (let [r (ast-shape-stats (nth node 2) (inc depth))]
             (if-not (:ok? r)
               r
               (update r :nodes inc)))
           {:ok? false :reason :bad-env-read-node}))))))

;; ---------------------------------------------------------------------------
;; Metered Runtime State & Deterministic Host Execution
;; ---------------------------------------------------------------------------

;; Opaque `deftype` boxes (`[R10]`): `(map? cl)` is FALSE, so `:get`, `:update-coll`,
;; `:fold`, `:coll/*`, and `edge/validate-value` can NEVER inspect `:lex-env` or forge `:body`!
(deftype Closure [params body lex-env])
(deftype ReducedBox [val])

(defn- fault!
  [reason details]
  (throw (ex-info "eval15-fault" (assoc details :eval15/fault true :reason reason))))

(defn- charge-step!
  [meter ^long n]
  (let [s (+ (long (:steps @meter)) n)]
    (when (> s (long (:max-steps @meter)))
      (fault! :step-budget-exceeded {:steps-used s :max-steps (:max-steps @meter)}))
    (swap! meter assoc :steps s)))

(defn- charge-bytes!
  [meter ^long b]
  (let [tot (+ (long (:bytes @meter)) (max 0 b))]
    (when (> tot (long (:max-bytes @meter)))
      (fault! :byte-budget-exceeded {:bytes-used tot :max-bytes (:max-bytes @meter)}))
    (swap! meter assoc :bytes tot)))

(defn- value-type-tag
  [v]
  (cond
    (nil? v)                  :nil
    (instance? Closure v)     :fn
    (instance? ReducedBox v)  :reduced
    (boolean? v)              :bool
    (int? v)                  :int
    (decimal? v)              :decimal
    (float? v)                :float
    (string? v)               :str
    (keyword? v)              :keyword
    (symbol? v)               :symbol
    (uuid? v)                 :uuid
    (edge/voucher-node? v)    :voucher
    (vector? v)               :vec
    (seq? v)                  :list
    (set? v)                  :set
    (map? v)                  :map
    :else                     :other))

(defn- approx-alloc-bytes
  [v]
  (cond
    (instance? Closure v) 64
    (instance? ReducedBox v) 16
    :else (let [vc (edge/validate-value v)]
            (if (:ok? vc) (long (:bytes vc)) 32))))

(defn- exec-prim
  [meter runtime-ctx prim-kw args]
  (let [extra (:extra-primitives runtime-ctx #{})
        spec (or (get host-primitive-manifest prim-kw)
                 (when (contains? extra prim-kw) {:base-cost 5}))]
    (when-not spec
      (fault! :unknown-primitive {:primitive prim-kw}))
    (charge-step! meter (long (:base-cost spec)))
    (case prim-kw
      :sys/edition-manifest
      (edition-manifest-value extra)

      :math/add (if (and (= 2 (count args)) (int? (first args)) (int? (second args)))
                  (Math/addExact (long (first args)) (long (second args)))
                  (fault! :prim-type-error {:prim prim-kw}))
      :math/sub (if (and (= 2 (count args)) (int? (first args)) (int? (second args)))
                  (Math/subtractExact (long (first args)) (long (second args)))
                  (fault! :prim-type-error {:prim prim-kw}))
      :math/mul (if (and (= 2 (count args)) (int? (first args)) (int? (second args)))
                  (Math/multiplyExact (long (first args)) (long (second args)))
                  (fault! :prim-type-error {:prim prim-kw}))
      :math/quot (if (and (= 2 (count args)) (int? (first args)) (int? (second args)))
                   (if (zero? (long (second args)))
                     (fault! :division-by-zero {:prim prim-kw})
                     (quot (long (first args)) (long (second args))))
                   (fault! :prim-type-error {:prim prim-kw}))
      :math/rem (if (and (= 2 (count args)) (int? (first args)) (int? (second args)))
                  (if (zero? (long (second args)))
                    (fault! :division-by-zero {:prim prim-kw})
                    (rem (long (first args)) (long (second args))))
                  (fault! :prim-type-error {:prim prim-kw}))
      :math/bit-and (if (and (= 2 (count args)) (int? (first args)) (int? (second args)))
                      (bit-and (long (first args)) (long (second args)))
                      (fault! :prim-type-error {:prim prim-kw}))
      :math/bit-or  (if (and (= 2 (count args)) (int? (first args)) (int? (second args)))
                      (bit-or (long (first args)) (long (second args)))
                      (fault! :prim-type-error {:prim prim-kw}))
      :math/bit-xor (if (and (= 2 (count args)) (int? (first args)) (int? (second args)))
                      (bit-xor (long (first args)) (long (second args)))
                      (fault! :prim-type-error {:prim prim-kw}))

      :str/concat
      (if (and (= 2 (count args)) (string? (first args)) (string? (second args)))
        (let [s (str (first args) (second args))]
          (charge-bytes! meter (+ 4 (.length s)))
          s)
        (fault! :prim-type-error {:prim prim-kw}))

      :str/slice
      (if (and (= 3 (count args)) (string? (first args)) (int? (second args)) (int? (nth args 2)))
        (let [^String s (first args)
              n (.length s)
              a (max 0 (min n (long (second args))))
              b (max a (min n (long (nth args 2))))]
          (subs s a b))
        (fault! :prim-type-error {:prim prim-kw}))

      :str/utf8-len
      (if (and (= 1 (count args)) (string? (first args)))
        (alength (.getBytes ^String (first args) StandardCharsets/UTF_8))
        (fault! :prim-type-error {:prim prim-kw}))

      :str/lower-root
      (if (and (= 1 (count args)) (string? (first args)))
        (edge/lower-root (first args))
        (fault! :prim-type-error {:prim prim-kw}))

      :str/split-dot
      (if (and (= 1 (count args)) (string? (first args)))
        (vec (str/split (first args) #"\." -1))
        (fault! :prim-type-error {:prim prim-kw}))

      :coll/count
      (let [x (first args)]
        (cond
          (nil? x) 0
          (or (vector? x) (seq? x) (map? x) (set? x) (string? x)) (count x)
          :else (fault! :prim-type-error {:prim prim-kw})))

      :coll/seq-vec
      (let [x (first args)]
        (cond
          (nil? x) []
          (vector? x) x
          (seq? x) (vec x)
          (set? x) (vec (sort-by pr-str x))
          (map? x) (mapv (fn [[k v]] [k v]) (sort-by (comp pr-str key) x))
          :else (fault! :prim-type-error {:prim prim-kw})))

      :coll/range
      (if (and (= 1 (count args)) (int? (first args)))
        (let [n (long (first args))]
          (if (and (>= n 0) (<= n 4096))
            (do (charge-bytes! meter (* 8 n))
                (vec (range n)))
            (fault! :range-out-of-bounds {:n n})))
        (fault! :prim-type-error {:prim prim-kw}))

      :coll/reduced
      (->ReducedBox (first args))

      :edn/read-bounded
      (if (and (= 1 (count args)) (string? (first args)))
        (let [s ^String (first args)
              _ (charge-step! meter (quot (.length s) 16))
              res (edge/parse-edn-bounded s)]
          (if (:ok? res)
            (let [vc (edge/validate-value (:val res))]
              (if (:ok? vc)
                (do (charge-bytes! meter (:bytes vc))
                    (:val res))
                (fault! (:reason vc) {})))
            (fault! (:reason res) {})))
        (fault! :prim-type-error {:prim prim-kw}))

      :json/parse-bounded
      (if (and (= 1 (count args)) (string? (first args)))
        (let [^String s (first args)]
          (when (> (.length s) 65536)
            (fault! :json-too-large {:len (.length s)}))
          (charge-step! meter (quot (.length s) 16))
          (let [parsed (try (json/read-str s :key-fn keyword)
                            (catch Exception _ (fault! :malformed-json {})))
                vc (edge/validate-value parsed)]
            (if (:ok? vc)
              (do (charge-bytes! meter (:bytes vc))
                  parsed)
              (fault! (:reason vc) {}))))
        (fault! :prim-type-error {:prim prim-kw}))

      :bytes/b64url-decode-utf8
      (if (and (= 1 (count args)) (string? (first args)))
        (let [bs (try (edge/b64url-decode (first args))
                      (catch Exception _ (fault! :malformed-b64url {})))
              s (String. bs StandardCharsets/UTF_8)]
          (when-not (edge/well-formed-utf16? s)
            (fault! :unpaired-surrogate {}))
          (charge-bytes! meter (alength bs))
          s)
        (fault! :prim-type-error {:prim prim-kw}))

      :digest/sha256-canon
      (let [v (first args)
            vc (edge/validate-value v)]
        (when-not (:ok? vc) (fault! (:reason vc) {}))
        (charge-step! meter (quot (long (:bytes vc)) 32))
        (edge/sha256-canon v))

      :digest/salted-commitment
      (if (and (= 2 (count args)) (string? (first args)))
        (edge/salted-commitment (first args) (second args))
        (fault! :prim-type-error {:prim prim-kw}))

      :crypto/hmac-sha256
      (if (and (= 2 (count args)) (string? (first args)) (string? (second args)))
        (edge/hmac-sha256-hex (first args) (second args))
        (fault! :prim-type-error {:prim prim-kw}))

      :crypto/ed25519-verify
      (if (and (= 3 (count args)) (every? string? args))
        (let [[pub-b64 msg sig-b64] args]
          (edge/verify-sig? :ed25519 pub-b64 (.getBytes ^String msg StandardCharsets/UTF_8) sig-b64))
        (fault! :prim-type-error {:prim prim-kw}))

      :crypto/p256-sha256-verify
      (if (and (= 3 (count args)) (every? string? args))
        (let [[pub-b64 msg sig-b64] args]
          (edge/verify-sig? :p256 pub-b64 (.getBytes ^String msg StandardCharsets/UTF_8) sig-b64))
        (fault! :prim-type-error {:prim prim-kw}))

      :crypto/rs256-verify
      (if (and (= 3 (count args)) (every? string? args))
        (let [[pub-b64 msg sig-b64] args]
          (edge/verify-sig? :rs256 pub-b64 (.getBytes ^String msg StandardCharsets/UTF_8) sig-b64))
        (fault! :prim-type-error {:prim prim-kw}))

      :crypto/verify-boundary-seal
      (if (and (= 3 (count args)) (string? (first args)) (string? (nth args 2)))
        (edge/verify-value-sig? :ed25519 (first args) (second args) (nth args 2))
        (fault! :prim-type-error {:prim prim-kw}))

      :voucher/has?
      (edge/has-vouchers? (first args))

      :voucher/inspect
      (edge/inspect-vouchers (first args))

      :voucher/strip
      (edge/strip-vouchers (first args))

      ;; Dynamic test/extension primitive in extra-primitives
      (if-let [f (get-in runtime-ctx [:extra-prim-fns prim-kw])]
        (f args)
        (fault! :unknown-primitive {:primitive prim-kw})))))

(defn- exec-env-read
  "Node #15: Clearance-gated read strictly over `allowed-read-parts`.
  Reading any `[lane part]` outside `allowed-read-parts` returns `[:unreadable]`."
  [meter runtime-ctx op spec]
  (charge-step! meter 3)
  (swap! meter update :reads conj [op spec])
  (case op
    :ctx-input
    (:input runtime-ctx)

    :get
    (if (and (vector? spec) (= 4 (count spec)))
      (let [[lane part e k] spec
            allowed (:allowed-read-parts runtime-ctx #{})]
        (if (or (= :all allowed) (contains? allowed [lane part]))
          (let [read-fn (:store-get runtime-ctx (constantly nil))
                res (read-fn lane part e k)]
            (charge-bytes! meter (approx-alloc-bytes res))
            res)
          [:unreadable]))
      (fault! :bad-env-read-spec {:op op :spec spec}))

    :scan-range
    (if (and (vector? spec) (= 4 (count spec)))
      (let [[lane part start-e limit] spec
            lim (if (int? limit) (max 0 (min 256 (long limit))) 64)
            allowed (:allowed-read-parts runtime-ctx #{})]
        (if (or (= :all allowed) (contains? allowed [lane part]))
          (let [scan-fn (:store-scan runtime-ctx (constantly []))
                rows (vec (take lim (scan-fn lane part start-e lim)))]
            (charge-step! meter (count rows))
            (charge-bytes! meter (approx-alloc-bytes rows))
            rows)
          [:unreadable]))
      (fault! :bad-env-read-spec {:op op :spec spec}))

    :index-get
    (if (and (vector? spec) (= 5 (count spec)))
      (let [[lane part idx-id bucket-k entry-k] spec
            allowed (:allowed-read-parts runtime-ctx #{})]
        (if (or (= :all allowed) (contains? allowed [lane part]))
          (let [idx-fn (:store-index-get runtime-ctx (constantly nil))
                res (idx-fn lane part idx-id bucket-k entry-k)]
            (charge-bytes! meter (approx-alloc-bytes res))
            res)
          [:unreadable]))
      (fault! :bad-env-read-spec {:op op :spec spec}))

    :part-meta
    (if (and (vector? spec) (= 2 (count spec)))
      (let [[lane part] spec
            allowed (:allowed-read-parts runtime-ctx #{})]
        (if (or (= :all allowed) (contains? allowed [lane part]))
          (let [meta-fn (:store-part-meta runtime-ctx (constantly nil))]
            (meta-fn lane part))
          [:unreadable]))
      (fault! :bad-env-read-spec {:op op :spec spec}))

    (fault! :unknown-env-read-op {:op op})))

(declare eval-node)

(defn- apply-closure
  [meter runtime-ctx cl arg-vals call-depth]
  (let [call-depth (long call-depth)]
    (when (> call-depth 32)
      (fault! :call-depth-exceeded {:depth call-depth}))
    (when-not (instance? Closure cl)
      (fault! :not-a-function {:got (value-type-tag cl)}))
    (let [^Closure c cl
          params (.-params c)]
      (when (not= (count params) (count arg-vals))
        (fault! :arity-mismatch {:expected (count params) :got (count arg-vals)}))
      (charge-step! meter 1)
      (charge-bytes! meter (* 16 (count params)))
      (let [env' (into (.-lex-env c) (map vector params arg-vals))]
        (eval-node meter runtime-ctx env' (.-body c) (inc call-depth))))))

(defn- eval-node
  [meter runtime-ctx env node call-depth]
  (let [call-depth (long call-depth)]
    (charge-step! meter 1)
  (when-not (and (vector? node) (pos? (count node)))
    (fault! :malformed-ast-node {:node node}))
  (let [tag (first node)]
    (case tag
      :lit
      (second node)

      :var
      (let [k (second node)]
        (if (contains? env k)
          (get env k)
          (fault! :unbound-var {:var k})))

      :let
      (let [bindings (second node)
            body (nth node 2)
            env' (reduce (fn [e [sym expr]]
                           (assoc e sym (eval-node meter runtime-ctx e expr call-depth)))
                         env
                         bindings)]
        (eval-node meter runtime-ctx env' body call-depth))

      :if
      (let [c (eval-node meter runtime-ctx env (nth node 1) call-depth)]
        (if c
          (eval-node meter runtime-ctx env (nth node 2) call-depth)
          (eval-node meter runtime-ctx env (nth node 3) call-depth)))

      :do
      (loop [xs (seq (second node))
             last-v nil]
        (if-not xs
          last-v
          (recur (next xs) (eval-node meter runtime-ctx env (first xs) call-depth))))

      :fn
      (let [cl (->Closure (second node) (nth node 2) env)]
        (charge-bytes! meter 64)
        cl)

      :app
      (let [f (eval-node meter runtime-ctx env (second node) call-depth)
            args (mapv #(eval-node meter runtime-ctx env % call-depth) (nth node 2))]
        (apply-closure meter runtime-ctx f args call-depth))

      :call-digest
      (do
        (when (> call-depth 32)
          (fault! :call-depth-exceeded {:depth call-depth}))
        (let [dg (eval-node meter runtime-ctx env (second node) call-depth)
              args (mapv #(eval-node meter runtime-ctx env % call-depth) (nth node 2))
              cas (:cas runtime-ctx {})
              bundle (get cas dg)]
          (when-not bundle
            (fault! :bundle-digest-not-found {:digest dg}))
          (let [tree (:bundle/tree bundle)
                entry-fn (eval-node meter runtime-ctx {} tree (inc call-depth))]
            (apply-closure meter runtime-ctx entry-fn args (inc call-depth)))))

      :fold
      (let [coll (eval-node meter runtime-ctx env (nth node 1) call-depth)
            init (eval-node meter runtime-ctx env (nth node 2) call-depth)
            step-fn (eval-node meter runtime-ctx env (nth node 3) call-depth)
            max-items (long (nth node 4))
            items (cond
                    (nil? coll) []
                    (or (vector? coll) (seq? coll)) coll
                    (set? coll) (sort-by pr-str coll)
                    (map? coll) (sort-by (comp pr-str key) coll)
                    :else (fault! :fold-target-not-collection {:got (value-type-tag coll)}))]
        (loop [xs (seq items)
               acc init
               i 0]
          (cond
            (nil? xs) acc
            (>= i max-items) acc
            :else
            (let [nxt (apply-closure meter runtime-ctx step-fn [acc (first xs)] call-depth)]
              (if (instance? ReducedBox nxt)
                (.-val ^ReducedBox nxt)
                (recur (next xs) nxt (inc i)))))))

      :coll
      (let [kind (second node)
            vals (mapv #(eval-node meter runtime-ctx env % call-depth) (nth node 2))
            res (case kind
                  (:vec :tuple) vals
                  :list (apply list vals)
                  :set (set vals)
                  :map (apply hash-map vals)
                  (fault! :bad-coll-kind {:kind kind}))]
        (charge-bytes! meter (approx-alloc-bytes res))
        res)

      :get
      (let [c (eval-node meter runtime-ctx env (nth node 1) call-depth)
            k (eval-node meter runtime-ctx env (nth node 2) call-depth)
            d (eval-node meter runtime-ctx env (nth node 3) call-depth)]
        (cond
          (nil? c) d
          (or (map? c) (vector? c) (set? c)) (get c k d)
          (seq? c) (if (and (int? k) (<= 0 (long k) (dec (count c))))
                     (nth c (long k))
                     d)
          :else d))

      :update-coll
      (let [op (second node)
            c (eval-node meter runtime-ctx env (nth node 2) call-depth)
            k (eval-node meter runtime-ctx env (nth node 3) call-depth)
            v (eval-node meter runtime-ctx env (nth node 4) call-depth)
            res (case op
                  :assoc (cond
                           (or (nil? c) (map? c)) (assoc (or c {}) k v)
                           (and (vector? c) (int? k) (<= 0 (long k) (count c))) (assoc c (long k) v)
                           :else (fault! :assoc-type-error {:target (value-type-tag c)}))
                  :dissoc (if (or (nil? c) (map? c) (set? c))
                            (if (set? c) (disj c k) (dissoc (or c {}) k))
                            (fault! :dissoc-type-error {:target (value-type-tag c)}))
                  :conj (cond
                          (nil? c) [k]
                          (vector? c) (conj c k)
                          (set? c) (conj c k)
                          (seq? c) (cons k c)
                          :else (fault! :conj-type-error {:target (value-type-tag c)}))
                  (fault! :bad-update-op {:op op}))]
        (charge-bytes! meter (approx-alloc-bytes res))
        res)

      :cmp
      (let [op (second node)
            a (eval-node meter runtime-ctx env (nth node 2) call-depth)
            b (eval-node meter runtime-ctx env (nth node 3) call-depth)]
        (case op
          :eq (= a b)
          :type (= (value-type-tag a) b)
          (:lt :lte)
          (do
            (when (or (instance? Closure a) (instance? Closure b)
                      (instance? ReducedBox a) (instance? ReducedBox b))
              (fault! :unorderable-runtime-box {}))
            (let [exact-num? (fn [x]
                               (or (int? x)
                                   (decimal? x)
                                   (instance? clojure.lang.BigInt x)
                                   (instance? java.math.BigInteger x)))
                  cmp (cond
                        ;; `[R10]`: Exact 64-bit signed Long comparison (no double precision loss!)
                        (and (int? a) (int? b))
                        (Long/compare (long a) (long b))

                        ;; Exact BigInt / BigDecimal numeric comparison
                        (and (exact-num? a) (exact-num? b))
                        (.compareTo ^java.math.BigDecimal (bigdec a)
                                    ^java.math.BigDecimal (bigdec b))

                        (and (number? a) (number? b))
                        (Double/compare (double a) (double b))

                        (and (string? a) (string? b))
                        (compare a b)

                        (and (keyword? a) (keyword? b))
                        (compare a b)

                        :else
                        (java.util.Arrays/compareUnsigned
                         (edge/canon-bytes a)
                         (edge/canon-bytes b)))]
              (if (= op :lt) (neg? cmp) (<= cmp 0))))
          (fault! :bad-cmp-op {:op op})))

      :prim
      (let [pkw (second node)
            args (mapv #(eval-node meter runtime-ctx env % call-depth) (nth node 2))]
        (exec-prim meter runtime-ctx pkw args))

      :env-read
      (let [op (second node)
            spec (eval-node meter runtime-ctx env (nth node 2) call-depth)]
        (exec-env-read meter runtime-ctx op spec))

      (fault! :unknown-ast-tag {:tag tag})))))

(defn run-eval15
  "Evaluates a 15-node tagged AST `tree` under `opts`:
  {:max-steps 50000, :max-bytes 1048576, :input val, :allowed-read-parts #{[lane part]...},
   :cas {digest -> bundle}, :store-get fn, :store-scan fn, :store-index-get fn, :store-part-meta fn}.
  Never throws uncaught exceptions: returns {:ok? true :val v :steps-used s :bytes-used b :shape-nodes n}
  or {:ok? false :fault {:reason kw ...} :steps-used s :bytes-used b}."
  [tree opts]
  (let [shape (ast-shape-stats tree)]
    (if-not (:ok? shape)
      {:ok? false :fault shape :steps-used 0 :bytes-used 0}
      (let [meter (atom {:steps 0
                         :bytes (long (:lit-bytes shape))
                         :max-steps (long (:max-steps opts 50000))
                         :max-bytes (long (:max-bytes opts 1048576))
                         :reads []})]
        (try
          (charge-bytes! meter 0)
          (let [v (eval-node meter opts {} tree 0)]
            (if (instance? Closure v)
              {:ok? true
               :val v
               :steps-used (:steps @meter)
               :bytes-used (:bytes @meter)
               :reads (:reads @meter)
               :shape-nodes (:nodes shape)}
              (let [vc (edge/validate-value v)]
                (if (:ok? vc)
                  {:ok? true
                   :val v
                   :steps-used (:steps @meter)
                   :bytes-used (:bytes @meter)
                   :reads (:reads @meter)
                   :shape-nodes (:nodes shape)}
                  {:ok? false
                   :fault vc
                   :steps-used (:steps @meter)
                   :bytes-used (:bytes @meter)}))))
          (catch clojure.lang.ExceptionInfo ex
            (let [d (ex-data ex)]
              (if (:eval15/fault d)
                {:ok? false
                 :fault (dissoc d :eval15/fault)
                 :steps-used (:steps @meter)
                 :bytes-used (:bytes @meter)}
                {:ok? false
                 :fault {:reason :runtime-exception :msg (.getMessage ex)}
                 :steps-used (:steps @meter)
                 :bytes-used (:bytes @meter)})))
          (catch ArithmeticException _
            {:ok? false
             :fault {:reason :arithmetic-overflow}
             :steps-used (:steps @meter)
             :bytes-used (:bytes @meter)})
          (catch Exception ex
            {:ok? false
             :fault {:reason :unexpected-error :msg (.getMessage ex)}
             :steps-used (:steps @meter)
             :bytes-used (:bytes @meter)}))))))

;; ---------------------------------------------------------------------------
;; Bootstrap Clojure-Subset -> 15-Node Compiler & Self-Hosted W2.3 Bundle!
;; ---------------------------------------------------------------------------

(defn compile-clj-subset
  "Reference host compiler translating pleasant Clojure code-as-data S-expressions into
  Waist 1's 15-node tagged AST (used once at genesis to produce the self-hosted W2.3
  compiler bundle AND Day-1 Waist-2 seed bundles, which then run inside `eval15`!)."
  [form]
  (cond
    ;; Literals
    (or (nil? form) (boolean? form) (number? form) (string? form) (keyword? form) (uuid? form))
    [:lit form]

    ;; Variable reference
    (symbol? form)
    [:var (keyword (name form))]

    ;; Vector literal [a b c]
    (vector? form)
    [:coll :vec (mapv compile-clj-subset form)]

    ;; Map literal {:a b}
    (map? form)
    [:coll :map (vec (mapcat (fn [[k v]] [(compile-clj-subset k) (compile-clj-subset v)]) form))]

    ;; Set literal #{a b}
    (set? form)
    [:coll :set (mapv compile-clj-subset form)]

    ;; S-expression special forms & calls
    (seq? form)
    (let [[op & args] form]
      (case op
        quote [:lit (first args)]

        let (let [[bindings & body] args
                  pairs (mapv (fn [[sym expr]]
                                [(keyword (name sym)) (compile-clj-subset expr)])
                              (partition 2 bindings))
                  body-ast (if (= 1 (count body))
                             (compile-clj-subset (first body))
                             [:do (mapv compile-clj-subset body)])]
              [:let pairs body-ast])

        if (let [[c t f] args]
             [:if (compile-clj-subset c) (compile-clj-subset t) (compile-clj-subset f)])

        cond (let [pairs (partition 2 args)]
               (reduce (fn [else-ast [test-f then-f]]
                         (if (= test-f :else)
                           (compile-clj-subset then-f)
                           [:if (compile-clj-subset test-f)
                            (compile-clj-subset then-f)
                            else-ast]))
                       [:lit nil]
                       (reverse pairs)))

        and (if (empty? args)
              [:lit true]
              (reduce (fn [acc x]
                        [:if acc x [:lit false]])
                      (compile-clj-subset (first args))
                      (map compile-clj-subset (rest args))))

        or (if (empty? args)
             [:lit nil]
             (reduce (fn [acc x]
                       (let [tmp :__or_tmp]
                         [:let [[tmp acc]] [:if [:var tmp] [:var tmp] x]]))
                     (compile-clj-subset (first args))
                     (map compile-clj-subset (rest args))))

        not [:if (compile-clj-subset (first args)) [:lit false] [:lit true]]

        do [:do (mapv compile-clj-subset args)]

        fn (let [[params & body] args
                 p-kws (mapv #(keyword (name %)) params)
                 body-ast (if (= 1 (count body))
                            (compile-clj-subset (first body))
                            [:do (mapv compile-clj-subset body)])]
             [:fn p-kws body-ast])

        fold (let [[coll init step-fn max-items] args]
               [:fold (compile-clj-subset coll)
                (compile-clj-subset init)
                (compile-clj-subset step-fn)
                (long (or max-items 256))])

        call-digest (let [[dg & call-args] args]
                      [:call-digest (compile-clj-subset dg)
                       (mapv compile-clj-subset call-args)])

        get [:get
             (compile-clj-subset (first args))
             (compile-clj-subset (second args))
             (if (= 3 (count args)) (compile-clj-subset (nth args 2)) [:lit nil])]

        assoc [:update-coll :assoc
               (compile-clj-subset (first args))
               (compile-clj-subset (second args))
               (compile-clj-subset (nth args 2))]

        dissoc [:update-coll :dissoc
                (compile-clj-subset (first args))
                (compile-clj-subset (second args))
                [:lit nil]]

        conj [:update-coll :conj
              (compile-clj-subset (first args))
              (compile-clj-subset (second args))
              [:lit nil]]

        (= ==) [:cmp :eq (compile-clj-subset (first args)) (compile-clj-subset (second args))]
        <      [:cmp :lt (compile-clj-subset (first args)) (compile-clj-subset (second args))]
        <=     [:cmp :lte (compile-clj-subset (first args)) (compile-clj-subset (second args))]
        type?  [:cmp :type (compile-clj-subset (first args)) (compile-clj-subset (second args))]

        +      [:prim :math/add [(compile-clj-subset (first args)) (compile-clj-subset (second args))]]
        -      [:prim :math/sub [(compile-clj-subset (first args)) (compile-clj-subset (second args))]]
        *      [:prim :math/mul [(compile-clj-subset (first args)) (compile-clj-subset (second args))]]
        quot   [:prim :math/quot [(compile-clj-subset (first args)) (compile-clj-subset (second args))]]
        rem    [:prim :math/rem [(compile-clj-subset (first args)) (compile-clj-subset (second args))]]

        str2   [:prim :str/concat [(compile-clj-subset (first args)) (compile-clj-subset (second args))]]
        count  [:prim :coll/count [(compile-clj-subset (first args))]]
        seq-vec [:prim :coll/seq-vec [(compile-clj-subset (first args))]]
        reduced [:prim :coll/reduced [(compile-clj-subset (first args))]]

        prim (let [[pkw & pargs] args]
               [:prim pkw (mapv compile-clj-subset pargs)])

        env-read (let [[eop espec] args]
                   [:env-read eop (compile-clj-subset espec)])

        ;; General closure application
        [:app (compile-clj-subset op) (mapv compile-clj-subset args)]))

    :else
    (throw (ex-info "Unsupported Clojure subset form" {:form form}))))

(defn make-bundle
  "Packages a 15-node AST tree into a self-describing content-addressed W2.3 bundle
  whose prefix-free SHA-256 digest covers tree + kind + schemas + deps + primitives."
  [{:keys [kind in-schema out-schema deps primitives tree doc]}]
  (when (edge/has-vouchers? tree)
    (throw (ex-info "W2.3 bundle cannot embed live capability vouchers" {})))
  (let [core {:bundle/kind kind
              :bundle/in-schema (or in-schema :any)
              :bundle/out-schema (or out-schema :any)
              :bundle/deps (set (or deps #{}))
              :bundle/primitives (set (or primitives #{}))
              :bundle/doc (or doc "")
              :bundle/tree tree}
        dg (edge/sha256-canon core)]
    (assoc core :bundle/digest dg)))

;; ---------------------------------------------------------------------------
;; Day-1 Waist-2 Seed Bundles Expressed Purely in the 15-Node Tree (W2.1-W2.7)
;; ---------------------------------------------------------------------------

(def w23-self-hosted-compiler-source
  "W2.3 Self-Hosted Clojure-to-15-Node Compiler expressed in the Clojure subset itself!
  Uses bounded `:fold` over a 16-level fuel vector `(prim :coll/range 16)` to construct
  a total 16-deep structural recursive compiler closure with ZERO unbounded recursion!"
  '(fn [src-form]
     (let [sym->kw (fn [s]
                     ;; Convert symbol `x` to keyword `:x` via EDN or table
                     (prim :edn/read-bounded (str2 ":" (get {:let "let" :if "if" :fn "fn"
                                                             :x "x" :y "y" :z "z" :a "a" :b "b"
                                                             :acc "acc" :item "item" :m "m" :k "k" :v "v"}
                                                            s
                                                            "sym"))))
           fuel (prim :coll/range 16)
           base-comp (fn [f] [:lit :depth-exceeded])
           comp16
           (fold fuel base-comp
                 (fn [rec _]
                   (fn [f]
                     (cond
                       (or (= f nil) (type? f :bool) (type? f :int) (type? f :str) (type? f :keyword) (type? f :uuid))
                       [:lit f]

                       (type? f :symbol)
                       [:var f]

                       (type? f :vec)
                       [:coll :vec (fold f [] (fn [acc e] (conj acc (rec e))) 64)]

                       (type? f :map)
                       [:coll :map (fold (seq-vec f) []
                                         (fn [acc kv]
                                           (conj (conj acc (rec (get kv 0)))
                                                 (rec (get kv 1))))
                                         64)]

                       (type? f :list)
                       (let [items (seq-vec f)
                             head (get items 0)]
                         (cond
                           (= head 'quote) [:lit (get items 1)]
                           (= head 'if)    [:if (rec (get items 1)) (rec (get items 2)) (rec (get items 3))]
                           (= head '+)     [:prim :math/add [(rec (get items 1)) (rec (get items 2))]]
                           (= head '-)     [:prim :math/sub [(rec (get items 1)) (rec (get items 2))]]
                           (= head '*)     [:prim :math/mul [(rec (get items 1)) (rec (get items 2))]]
                           (= head '=)     [:cmp :eq (rec (get items 1)) (rec (get items 2))]
                           (= head '<)     [:cmp :lt (rec (get items 1)) (rec (get items 2))]
                           (= head '<=)    [:cmp :lte (rec (get items 1)) (rec (get items 2))]
                           (= head 'get)   [:get (rec (get items 1)) (rec (get items 2)) (rec (get items 3 nil))]
                           (= head 'assoc) [:update-coll :assoc (rec (get items 1)) (rec (get items 2)) (rec (get items 3))]
                           (= head 'prim)  (let [pkw (get items 1)
                                                 pargs (fold items [] (fn [acc x]
                                                                        (if (<= (count acc) 1)
                                                                          (conj acc x)
                                                                          (conj acc (rec x))))
                                                             16)]
                                             ;; drop first 2 via index rebuild
                                             [:prim pkw (if (= (count items) 3)
                                                          [(rec (get items 2))]
                                                          (if (= (count items) 4)
                                                            [(rec (get items 2)) (rec (get items 3))]
                                                            []))])
                           (= head 'let)   (let [bs (get items 1)
                                                 body (get items 2)]
                                             [:let [[(get bs 0) (rec (get bs 1))]] (rec body)])
                           (= head 'fn)    [:fn (get items 1) (rec (get items 2))]
                           :else           (let [fn-ast (rec head)
                                                 n (count items)
                                                 idxs (prim :coll/range n)
                                                 args-ast (fold idxs []
                                                                (fn [acc idx]
                                                                  (if (= idx 0)
                                                                    acc
                                                                    (conj acc (rec (get items idx)))))
                                                                16)]
                                             [:app fn-ast args-ast])))
                       :else [:lit f])))
                 16)]
       ;; Normalize symbol vars to match input symbol bindings
       (comp16 src-form))))

(def w21-self-knowledge-source
  "W2.1 Queryable Self-Knowledge View Bundle:
  Answers (a) matching X -> Y bundles & whether their required primitives exist in Waist 1's
  edition manifest, (b) local Value | Hide | Inherit overrides in `(lane, part)`, and
  (c) upstream channel drift (`upstream-head > pinned-seq`)."
  '(fn [query]
     (let [lane (get query :lane)
           part (get query :part)
           in-s (get query :in-schema)
           out-s (get query :out-schema)
           manifest (prim :sys/edition-manifest)
           avail-prims (get manifest :primitives)
           catalog (env-read :scan-range [:base :export :bundle 128])
           matching (if (= catalog [:unreadable])
                      []
                      (fold catalog []
                            (fn [acc row]
                              (let [b (get row :val)]
                                (if (and (= (get row :op) :value)
                                         (or (= in-s :any) (= (get b :bundle/in-schema) in-s))
                                         (or (= out-s :any) (= (get b :bundle/out-schema) out-s)))
                                  (let [reqs (seq-vec (get b :bundle/primitives))
                                        all-ok (fold reqs true
                                                     (fn [ok p] (and ok (not (= (get avail-prims p nil) nil))))
                                                     32)]
                                    (conj acc {:digest (get b :bundle/digest)
                                               :kind (get b :bundle/kind)
                                               :primitives-satisfied? all-ok}))
                                  acc)))
                            128))
           local-rows (env-read :scan-range [lane part nil 128])
           overrides (if (= local-rows [:unreadable])
                       [:unreadable]
                       (fold local-rows {:values [] :hidden [] :inherited []}
                             (fn [acc row]
                               (let [op (get row :op)
                                     place [(get row :e) (get row :k)]]
                                 (cond
                                   (= op :value)   (assoc acc :values (conj (get acc :values) place))
                                   (= op :hide)    (assoc acc :hidden (conj (get acc :hidden) place))
                                   (= op :inherit) (assoc acc :inherited (conj (get acc :inherited) place))
                                   :else acc)))
                             128))
           pin-row (env-read :get [lane part :lane/pins :base-stable])
           up-row  (env-read :get [:base :export :channel/cursor :stable])
           pinned-seq (if (or (= pin-row nil) (= pin-row [:unreadable])) 0 (get pin-row :val 0))
           upstream-seq (if (or (= up-row nil) (= up-row [:unreadable])) 0 (get up-row :val 0))]
       {:edition (get manifest :edition-id)
        :tools matching
        :local-state overrides
        :channel-drift {:pinned pinned-seq
                        :upstream-stable upstream-seq
                        :behind? (< pinned-seq upstream-seq)}})))

(def w22-overlay-resolver-source
  "W2.2 K-Deep Named-Channel Overlay Resolver with Cycle Diagnostics & 3-State Value | Hide | Inherit.
  Walks up to K=16 hops across `builds-on` edges; cuts cycles deterministically with `:cycle-cut`;
  treats unreadable upstream parts cleanly as skipped/unreadable; implements Un-override (`:inherit`)."
  '(fn [req]
     (let [start-lane (get req :lane)
           start-part (get req :part)
           entity     (get req :e)
           attr       (get req :k)
           hops       (prim :coll/range 16)
           init-st    {:queue [[start-lane start-part]]
                       :visited #{}
                       :cycles []
                       :unreadable []
                       :found nil}
           final-st
           (fold hops init-st
                 (fn [st _]
                   (let [q (get st :queue)]
                     (if (= (count q) 0)
                       (reduced st)
                       (let [curr (get q 0)
                             rest-q (fold (prim :coll/range (count q)) []
                                          (fn [acc i] (if (= i 0) acc (conj acc (get q i))))
                                          32)
                             clane (get curr 0)
                             cpart (get curr 1)
                             vis (get st :visited)]
                         (if (get vis curr false)
                           (assoc (assoc st :queue rest-q)
                                  :cycles (conj (get st :cycles) curr))
                           (let [vis' (conj vis curr)
                                 row (env-read :get [clane cpart entity attr])]
                             (cond
                               (= row [:unreadable])
                               (assoc (assoc (assoc st :queue rest-q) :visited vis')
                                      :unreadable (conj (get st :unreadable) curr))

                               (and (not (= row nil)) (= (get row :op) :value))
                               (reduced (assoc (assoc st :visited vis')
                                               :found {:status :value
                                                       :val (get row :val)
                                                       :from curr
                                                       :part-seq (get row :part-seq)}))

                               (and (not (= row nil)) (= (get row :op) :hide))
                               (reduced (assoc (assoc st :visited vis')
                                               :found {:status :hidden
                                                       :hidden-by curr}))

                               ;; nil or (:op == :inherit) -> Un-override! Fall through to builds-on parents!
                               :else
                               (let [parents-row (env-read :get [clane cpart :lane/config :builds-on])
                                     parents (if (and (not (= parents-row nil))
                                                      (not (= parents-row [:unreadable]))
                                                      (= (get parents-row :op) :value))
                                               (get parents-row :val)
                                               [])
                                     next-q (fold parents rest-q (fn [acc p] (conj acc p)) 16)]
                                 (assoc (assoc st :visited vis') :queue next-q)))))))))
                 16)]
       {:result (get final-st :found {:status :not-found})
        :cycles (get final-st :cycles)
        :unreadable-Skipped (get final-st :unreadable)})))

(def w24-oidc-verifier-source
  "W2.4 :base Sign-In Verifier Bundle (supports Ed25519, P-256 Passkey/ES256, and RS256 OIDC JWTs).
  Outputs ONLY {:ok? true :verifier-digest D :issuer Y :sub Z :ephemeral-key K :nonce N}
  — never naming a Softland person so :base owners cannot impersonate personal lanes!"
  '(fn [auth-input]
     (let [jwt (get auth-input :jwt)
           jwks (get auth-input :trusted-issuers)
           self-digest (get auth-input :verifier-digest)
           parts (prim :str/split-dot jwt)]
       (if (not (= (count parts) 3))
         {:ok? false :reason :malformed-jwt}
         (let [hdr-b64 (get parts 0)
               pay-b64 (get parts 1)
               sig-b64 (get parts 2)
               signing-input (str2 (str2 hdr-b64 ".") pay-b64)
               hdr (prim :json/parse-bounded (prim :bytes/b64url-decode-utf8 hdr-b64))
               pay (prim :json/parse-bounded (prim :bytes/b64url-decode-utf8 pay-b64))
               alg (get hdr :alg)
               iss (get pay :iss)
               sub (get pay :sub)
               eph (get pay :eph_key)
               nonce (get pay :nonce)
               iss-cfg (get jwks iss nil)]
           (if (= iss-cfg nil)
             {:ok? false :reason :untrusted-issuer}
             (let [pub (get iss-cfg :pub-b64)
                   expected-alg (get iss-cfg :alg)
                   sig-ok? (and (= alg expected-alg)
                                (cond
                                  (= alg "EdDSA") (prim :crypto/ed25519-verify pub signing-input sig-b64)
                                  (= alg "ES256") (prim :crypto/p256-sha256-verify pub signing-input sig-b64)
                                  (= alg "RS256") (prim :crypto/rs256-verify pub signing-input sig-b64)
                                  :else false))]
               (if (and sig-ok? (not (= sub nil)) (not (= eph nil)) (not (= nonce nil)))
                 {:ok? true
                  :verifier-digest self-digest
                  :issuer iss
                  :sub sub
                  :ephemeral-key eph
                  :nonce nonce}
                 {:ok? false :reason :invalid-signature-or-claims}))))))))

(def w27-discourse-index-step-source
  "W2.7 Incremental Discourse-Graph Index Fold Bundle:
  Indexes canonical Discourse Graph nodes (`:question | :claim | :evidence | :source`)
  and epistemic edges (`:informs | :supports | :opposes | :grounds-in`) into subindexed
  BucketKeys (`[:by-kind kind page]` and `[:neighbors target-id]`) with <= 64 entries per bucket."
  '(fn [event]
     (let [e (get event :e)
           k (get event :k)
           op (get event :op)
           v (get event :v)
           prev (get event :prev)]
       (cond
         (= k :dg/node)
         (let [old-ops (if (and (not (= prev nil)) (= (get prev :op) :value))
                         (let [old-v (get prev :val)
                               old-kind (get old-v :kind :unknown)
                               old-page (get old-v :page 0)]
                           [[:del [:by-kind old-kind old-page] e]])
                         [])]
           (if (= op :value)
             (let [kind (get v :kind :unknown)
                   page (get v :page 0)]
               (conj old-ops [:put [:by-kind kind page] e {:kind kind
                                                           :title (get v :title "")
                                                           :part-seq (get event :part-seq)}]))
             old-ops))

         (= k :dg/edge)
         (let [old-ops (if (and (not (= prev nil)) (= (get prev :op) :value))
                         (let [old-v (get prev :val)]
                           [[:del [:neighbors (get old-v :to)] e]])
                         [])]
           (if (= op :value)
             (let [rel (get v :rel :informs)
                   from-id (get v :from)
                   to-id (get v :to)]
               (conj old-ops [:put [:neighbors to-id] e {:rel rel :from from-id :to to-id}]))
             old-ops))

         :else []))))

(defn day1-seed-bundles
  "Compiles and content-addresses all Day-1 Waist-2 seed bundles for `:base` genesis."
  []
  (let [b-w23 (make-bundle {:kind :compiler
                            :in-schema :clj-sexpr
                            :out-schema :eval15-ast
                            :primitives #{:coll/range :coll/seq-vec :coll/count :str/concat :edn/read-bounded}
                            :doc "W2.3 Self-hosted Clojure-subset to 15-node AST compiler"
                            :tree (compile-clj-subset w23-self-hosted-compiler-source)})
        b-w21 (make-bundle {:kind :view
                            :in-schema :self-knowledge-query
                            :out-schema :self-knowledge-report
                            :primitives #{:sys/edition-manifest :coll/seq-vec}
                            :doc "W2.1 Queryable self-knowledge view"
                            :tree (compile-clj-subset w21-self-knowledge-source)})
        b-w22 (make-bundle {:kind :view
                            :in-schema :overlay-lookup
                            :out-schema :overlay-answer
                            :primitives #{:coll/range :coll/count :coll/reduced}
                            :doc "W2.2 K-hop named-channel overlay resolver with cycle cut & Un-override"
                            :tree (compile-clj-subset w22-overlay-resolver-source)})
        b-w24 (make-bundle {:kind :verifier
                            :in-schema :oidc-jwt-envelope
                            :out-schema :verified-ephemeral-binding
                            :primitives #{:str/split-dot :str/concat :bytes/b64url-decode-utf8
                                          :json/parse-bounded :crypto/ed25519-verify
                                          :crypto/p256-sha256-verify :crypto/rs256-verify}
                            :doc "W2.4 :base OIDC / Passkey / EdDSA stateless claim verifier"
                            :tree (compile-clj-subset w24-oidc-verifier-source)})
        b-w27 (make-bundle {:kind :index-fold
                            :in-schema :fact-delta
                            :out-schema :bucket-ops
                            :primitives #{}
                            :doc "W2.7 Discourse Graph (Question/Claim/Evidence/Source) incremental index fold"
                            :tree (compile-clj-subset w27-discourse-index-step-source)})]
    {:w23-compiler b-w23
     :w21-self-knowledge b-w21
     :w22-overlay b-w22
     :w24-verifier b-w24
     :w27-discourse-fold b-w27
     :by-digest {(:bundle/digest b-w23) b-w23
                 (:bundle/digest b-w21) b-w21
                 (:bundle/digest b-w22) b-w22
                 (:bundle/digest b-w24) b-w24
                 (:bundle/digest b-w27) b-w27}}))

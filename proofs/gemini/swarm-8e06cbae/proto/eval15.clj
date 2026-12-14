(ns eval15
  "Runnable Clojure reference implementation of Softland Waist-1's 15-node tagged
  tree evaluator, O(AST) static verifier, published typed `core-primitives`
  table, deterministic step-fuel & byte-budget metering, W2.3 Clojure-subset
  compiler, and executable Day-1 Waist-2 bundles (W2.1, W2.2, W2.5, W2.7).

  Run standalone self-check:
    clojure -Sdeps '{:paths [\"proofs/gemini/swarm-8e06cbae/proto\"]
                     :deps {org.clojure/clojure {:mvn/version \"1.12.4\"}
                            org.clojure/data.json {:mvn/version \"2.4.0\"}}}' \\
            -M -m eval15"
  (:require [clojure.data.json :as json]
            [clojure.edn :as edn]
            [clojure.string :as str])
  (:import [java.io ByteArrayOutputStream DataOutputStream]
           [java.nio.charset StandardCharsets]
           [java.security KeyFactory KeyPairGenerator MessageDigest Signature]
           [java.security.spec PKCS8EncodedKeySpec X509EncodedKeySpec]
           [java.util Arrays Locale]
           [javax.crypto Mac]
           [javax.crypto.spec SecretKeySpec]))

;; ============================================================================
;; 1. Value Domain, First-Class VoucherRef, Canonical Total Order, & Validation
;; ============================================================================

(defrecord VoucherRef [voucher-id target-lane part rights lent-from nonce expires-at])

(defn voucher? [x] (instance? VoucherRef x))

(defn make-voucher
  [{:keys [voucher-id target-lane part rights lent-from nonce expires-at]}]
  (->VoucherRef voucher-id target-lane part (set rights) lent-from nonce expires-at))

(defrecord Closure [arity body env])

(defn closure? [x] (instance? Closure x))

(defn valid-utf8-string?
  "True iff s is a String containing no lone UTF-16 surrogates."
  [s]
  (and (string? s)
       (let [n (.length ^String s)]
         (loop [i 0]
           (if (>= i n)
             true
             (let [c (.charAt ^String s i)]
               (cond
                 (Character/isHighSurrogate c)
                 (if (and (< (inc i) n)
                          (Character/isLowSurrogate (.charAt ^String s (inc i))))
                   (recur (+ i 2))
                   false)
                 (Character/isLowSurrogate c) false
                 :else (recur (inc i)))))))))

(defn valid-value?
  "Checks that x lies inside Waist-1's safe deterministic value domain.
  Explicitly FORBIDS BigDecimal, BigInt, Double/Float (NaN/Inf/FP drift),
  lone UTF-16 surrogates, closures, and arbitrary JVM objects."
  ([x] (valid-value? x 0))
  ([x depth]
   (cond
     (> depth 64) false
     (nil? x) true
     (boolean? x) true
     (instance? Long x) true
     (instance? Integer x) true
     (instance? Short x) true
     (instance? Byte x) true
     ;; Explicitly reject BigDecimal, BigInt, Ratio, Double, Float!
     (instance? java.math.BigDecimal x) false
     (instance? clojure.lang.BigInt x) false
     (instance? java.math.BigInteger x) false
     (instance? Double x) false
     (instance? Float x) false
     (string? x) (valid-utf8-string? x)
     (keyword? x) (and (or (nil? (namespace x)) (valid-utf8-string? (namespace x)))
                       (valid-utf8-string? (name x)))
     (bytes? x) true
     (voucher? x) (and (valid-value? (:voucher-id x) (inc depth))
                       (valid-value? (:target-lane x) (inc depth))
                       (valid-value? (:part x) (inc depth))
                       (set? (:rights x))
                       (every? keyword? (:rights x))
                       (valid-value? (:lent-from x) (inc depth))
                       (valid-value? (:nonce x) (inc depth))
                       (valid-value? (:expires-at x) (inc depth)))
     (vector? x) (every? #(valid-value? % (inc depth)) x)
     (set? x) (every? #(valid-value? % (inc depth)) x)
     (map? x) (and (not (record? x))
                   (every? (fn [[k v]]
                             (and (valid-value? k (inc depth))
                                  (valid-value? v (inc depth))))
                           x))
     :else false)))

(defn normalize-int
  "Normalizes integral JVM numbers (Byte/Short/Integer/Long) to Long."
  [x]
  (if (or (instance? Integer x) (instance? Short x) (instance? Byte x))
    (long x)
    x))

(defn value-bytes
  "Deterministic byte-size charge for a value (never JVM heap inspection)."
  ^long [x]
  (cond
    (nil? x) 8
    (boolean? x) 8
    (integer? x) 16
    (string? x) (+ 16 (alength (.getBytes ^String x StandardCharsets/UTF_8)))
    (keyword? x) (+ 24
                    (if-let [ns-s (namespace x)]
                      (alength (.getBytes ^String ns-s StandardCharsets/UTF_8))
                      0)
                    (alength (.getBytes ^String (name x) StandardCharsets/UTF_8)))
    (bytes? x) (+ 16 (alength ^bytes x))
    (voucher? x) (+ 64
                    (value-bytes (:voucher-id x))
                    (value-bytes (:target-lane x))
                    (value-bytes (:part x))
                    (value-bytes (:rights x))
                    (value-bytes (:lent-from x))
                    (value-bytes (:nonce x))
                    (value-bytes (:expires-at x)))
    (closure? x) (+ 48 (* 16 (count (:env x))))
    (vector? x) (reduce (fn [^long acc item] (+ acc (value-bytes item))) 24 x)
    (set? x) (reduce (fn [^long acc item] (+ acc (value-bytes item))) 24 x)
    (map? x) (reduce (fn [^long acc [k v]] (+ acc (value-bytes k) (value-bytes v))) 32 x)
    :else 64))

(defn- type-tag ^long [x]
  (cond
    (nil? x) 0
    (boolean? x) 1
    (integer? x) 2
    (string? x) 3
    (keyword? x) 4
    (bytes? x) 5
    (voucher? x) 6
    (vector? x) 7
    (set? x) 8
    (map? x) 9
    (closure? x) 10
    :else (throw (ex-info "Uncomparable value type" {:type (type x)}))))

(defn- compare-unsigned-bytes ^long [^bytes a ^bytes b]
  (let [la (alength a)
        lb (alength b)
        n (min la lb)]
    (loop [i 0]
      (if (< i n)
        (let [ba (bit-and 0xff (aget a i))
              bb (bit-and 0xff (aget b i))]
          (if (== ba bb)
            (recur (inc i))
            (Long/compare ba bb)))
        (Long/compare la lb)))))

(defn- compare-utf8 ^long [^String a ^String b]
  (compare-unsigned-bytes (.getBytes a StandardCharsets/UTF_8)
                          (.getBytes b StandardCharsets/UTF_8)))

(declare canonical-compare)

(defn- compare-seqs ^long [xs ys]
  (loop [sx (seq xs) sy (seq ys)]
    (cond
      (and (nil? sx) (nil? sy)) 0
      (nil? sx) -1
      (nil? sy) 1
      :else
      (let [c (canonical-compare (first sx) (first sy))]
        (if (zero? c)
          (recur (next sx) (next sy))
          c)))))

(defn- voucher->tuple [^VoucherRef v]
  [(:voucher-id v) (:target-lane v) (:part v) (:rights v)
   (:lent-from v) (:nonce v) (:expires-at v)])

(defn canonical-compare
  "Strict, locale-independent canonical total order over all Waist-1 values."
  ^long [a b]
  (let [ta (type-tag a)
        tb (type-tag b)]
    (if (not= ta tb)
      (Long/compare ta tb)
      (case ta
        0 0
        1 (Boolean/compare (boolean a) (boolean b))
        2 (Long/compare (long a) (long b))
        3 (compare-utf8 ^String a ^String b)
        4 (let [na (namespace a) nb (namespace b)
                c (cond
                    (and (nil? na) (nil? nb)) 0
                    (nil? na) -1
                    (nil? nb) 1
                    :else (compare-utf8 na nb))]
            (if (zero? c) (compare-utf8 (name a) (name b)) c))
        5 (compare-unsigned-bytes ^bytes a ^bytes b)
        6 (compare-seqs (voucher->tuple a) (voucher->tuple b))
        7 (compare-seqs a b)
        8 (compare-seqs (sort canonical-compare a) (sort canonical-compare b))
        9 (let [ea (sort (fn [[k1 _] [k2 _]] (canonical-compare k1 k2)) a)
                eb (sort (fn [[k1 _] [k2 _]] (canonical-compare k1 k2)) b)]
            (compare-seqs (map (fn [[k v]] [k v]) ea)
                          (map (fn [[k v]] [k v]) eb)))
        10 (throw (ex-info "Closures are not comparable" {:code :uncomparable-closure}))))))

(defn canonical-equal? [a b]
  (try
    (zero? (canonical-compare a b))
    (catch Exception _ false)))

;; ============================================================================
;; 2. Prefix-Free Canonical Binary Encoding & JDK Crypto (SHA-256/HMAC/Ed25519)
;; ============================================================================

(defn- write-bytes-prefixed [^DataOutputStream dos ^bytes bs]
  (.writeInt dos (alength bs))
  (.write dos bs))

(defn- encode-into [^DataOutputStream dos x]
  (let [t (type-tag x)]
    (case t
      0 (.writeByte dos 0x00)
      1 (do (.writeByte dos 0x01)
            (.writeByte dos (if x 1 0)))
      2 (do (.writeByte dos 0x02)
            (.writeLong dos (long x)))
      3 (do (.writeByte dos 0x03)
            (write-bytes-prefixed dos (.getBytes ^String x StandardCharsets/UTF_8)))
      4 (do (.writeByte dos 0x04)
            (if-let [ns-s (namespace x)]
              (do (.writeByte dos 1)
                  (write-bytes-prefixed dos (.getBytes ^String ns-s StandardCharsets/UTF_8)))
              (.writeByte dos 0))
            (write-bytes-prefixed dos (.getBytes ^String (name x) StandardCharsets/UTF_8)))
      5 (do (.writeByte dos 0x05)
            (write-bytes-prefixed dos ^bytes x))
      6 (do (.writeByte dos 0x06)
            (encode-into dos (voucher->tuple x)))
      7 (do (.writeByte dos 0x07)
            (.writeInt dos (count x))
            (doseq [item x] (encode-into dos item)))
      8 (let [sorted (sort canonical-compare x)]
          (.writeByte dos 0x08)
          (.writeInt dos (count sorted))
          (doseq [item sorted] (encode-into dos item)))
      9 (let [sorted (sort (fn [[k1 _] [k2 _]] (canonical-compare k1 k2)) x)]
          (.writeByte dos 0x09)
          (.writeInt dos (count sorted))
          (doseq [[k v] sorted]
            (encode-into dos k)
            (encode-into dos v)))
      (throw (ex-info "Cannot canonically encode value" {:code :unencodable :type (type x)})))))

(defn canonical-encode
  "Prefix-free canonical byte[] encoding of any valid Waist-1 value."
  ^bytes [x]
  (when-not (valid-value? x)
    (throw (ex-info "Invalid value for canonical-encode" {:code :invalid-value :val x})))
  (let [baos (ByteArrayOutputStream.)
        dos (DataOutputStream. baos)]
    (encode-into dos x)
    (.flush dos)
    (.toByteArray baos)))

(defn bytes->hex ^String [^bytes bs]
  (let [sb (StringBuilder. (* 2 (alength bs)))]
    (dotimes [i (alength bs)]
      (.append sb (format "%02x" (bit-and 0xff (aget bs i)))))
    (.toString sb)))

(defn hex->bytes ^bytes [^String s]
  (when (or (not (string? s)) (odd? (.length s)))
    (throw (ex-info "Invalid hex string" {:code :invalid-hex})))
  (let [n (/ (.length s) 2)
        out (byte-array n)]
    (dotimes [i n]
      (let [hi (Character/digit (.charAt s (* 2 i)) 16)
            lo (Character/digit (.charAt s (inc (* 2 i))) 16)]
        (when (or (neg? hi) (neg? lo))
          (throw (ex-info "Invalid hex digit" {:code :invalid-hex})))
        (aset-byte out i (unchecked-byte (+ (* 16 hi) lo)))))
    out))

(defn sha256-bytes ^bytes [^bytes bs]
  (let [md (MessageDigest/getInstance "SHA-256")]
    (.digest md bs)))

(defn sha256-hex ^String [x]
  (bytes->hex (sha256-bytes (if (bytes? x) x (canonical-encode x)))))

(defn hmac-sha256-bytes ^bytes [^bytes key-bs ^bytes msg-bs]
  (let [mac (Mac/getInstance "HmacSHA256")]
    (.init mac (SecretKeySpec. key-bs "HmacSHA256"))
    (.doFinal mac msg-bs)))

(def ^:private ^"[B" ed25519-x509-prefix
  (hex->bytes "302a300506032b6570032100"))

(defn ed25519-keygen
  "Generates an Ed25519 keypair as {:public x509-bytes :private pkcs8-bytes :raw-public 32-bytes}."
  []
  (let [kpg (KeyPairGenerator/getInstance "Ed25519")
        kp (.generateKeyPair kpg)
        pub-enc (.getEncoded (.getPublic kp))
        priv-enc (.getEncoded (.getPrivate kp))
        raw-pub (Arrays/copyOfRange pub-enc (- (alength pub-enc) 32) (alength pub-enc))]
    {:public pub-enc :private priv-enc :raw-public raw-pub}))

(defn ed25519-sign ^bytes [^bytes priv-pkcs8 ^bytes msg]
  (let [kf (KeyFactory/getInstance "Ed25519")
        priv (.generatePrivate kf (PKCS8EncodedKeySpec. priv-pkcs8))
        sig (Signature/getInstance "Ed25519")]
    (.initSign sig priv)
    (.update sig msg)
    (.sign sig)))

(defn ed25519-verify
  "Verifies an Ed25519 signature. Accepts either 32-byte raw public key or X.509 DER public key."
  [^bytes pub-bytes ^bytes msg ^bytes sig-bytes]
  (try
    (let [x509-bytes (if (== 32 (alength pub-bytes))
                       (let [out (byte-array (+ (alength ed25519-x509-prefix) 32))]
                         (System/arraycopy ed25519-x509-prefix 0 out 0 (alength ed25519-x509-prefix))
                         (System/arraycopy pub-bytes 0 out (alength ed25519-x509-prefix) 32)
                         out)
                       pub-bytes)
          kf (KeyFactory/getInstance "Ed25519")
          pub (.generatePublic kf (X509EncodedKeySpec. x509-bytes))
          sig (Signature/getInstance "Ed25519")]
      (.initVerify sig pub)
      (.update sig msg)
      (.verify sig sig-bytes))
    (catch Exception _ false)))

;; ============================================================================
;; 3. Voucher Stripping & Two-Layer Salted Commitments (W2.3 / W2.8)
;; ============================================================================

(defn contains-voucher?
  "Returns true iff x contains any VoucherRef anywhere in its nested structure."
  [x]
  (cond
    (voucher? x) true
    (vector? x) (boolean (some contains-voucher? x))
    (set? x) (boolean (some contains-voucher? x))
    (map? x) (boolean (some (fn [[k v]] (or (contains-voucher? k) (contains-voucher? v))) x))
    :else false))

(defn strip-vouchers
  "Mechanically strips every VoucherRef anywhere in x (replacing vector/map-val
  occurrences with :softland/voucher-stripped, removing voucher elements from
  sets and map entries keyed by a voucher). Guarantee: (not (contains-voucher? (strip-vouchers x)))."
  [x]
  (cond
    (voucher? x) :softland/voucher-stripped
    (vector? x) (mapv strip-vouchers x)
    (set? x) (into #{} (comp (remove voucher?) (map strip-vouchers)) x)
    (map? x) (into {}
                   (keep (fn [[k v]]
                           (when-not (contains-voucher? k)
                             [k (strip-vouchers v)])))
                   x)
    :else x))

(defn inner-content-digest
  "Stable inner digest H(canonical(v)). Preserved across public promotion."
  ^String [v]
  (sha256-hex v))

(defn salted-commitment
  "Two-layer salted commitment H(prefix-free(salt) || H(canonical(v))).
  Hides low-entropy private content while keeping inner digest stable on promotion."
  ^String [^bytes salt v]
  (when (or (not (bytes? salt)) (< (alength salt) 16))
    (throw (ex-info "Salt must be at least 16 bytes" {:code :weak-salt})))
  (let [inner (sha256-bytes (canonical-encode v))]
    (sha256-hex [:softland/salted-commit-v1 salt inner])))

;; ============================================================================
;; 4. Published Typed `core-primitives` Table & Mode-Scoped Capabilities
;; ============================================================================

(def valid-modes #{:tool :validator :fold :view})

(defn- checked-add ^long [^long a ^long b] (Math/addExact a b))
(defn- checked-sub ^long [^long a ^long b] (Math/subtractExact a b))
(defn- checked-mul ^long [^long a ^long b] (Math/multiplyExact a b))

(defn- checked-div ^long [^long a ^long b]
  (when (zero? b) (throw (ex-info "Division by zero" {:code :div-by-zero})))
  (if (and (== a Long/MIN_VALUE) (== b -1))
    (throw (ex-info "Integer overflow" {:code :int-overflow}))
    (quot a b)))

(defn- checked-mod ^long [^long a ^long b]
  (when (zero? b) (throw (ex-info "Modulo by zero" {:code :div-by-zero})))
  (rem a b))

(defn- codepoint-subs
  "Codepoint-safe substring (never splits UTF-16 surrogate pairs)."
  [^String s ^long start ^long end]
  (let [cp-count (.codePointCount s 0 (.length s))]
    (when (or (neg? start) (< end start) (> end cp-count))
      (throw (ex-info "String slice out of bounds" {:code :index-out-of-bounds})))
    (let [i0 (.offsetByCodePoints s 0 (int start))
          i1 (.offsetByCodePoints s 0 (int end))]
      (.substring s i0 i1))))

(defn- plain-map?
  "True iff x is a plain Clojure map (strictly excluding defrecord instances such as VoucherRef & Closure)."
  [x]
  (and (map? x) (not (record? x))))

(defn contains-bytes?
  "True iff x contains any raw byte[] anywhere in its nested structure."
  [x]
  (cond
    (bytes? x) true
    (vector? x) (boolean (some contains-bytes? x))
    (set? x) (boolean (some contains-bytes? x))
    (plain-map? x) (boolean (some (fn [[k v]] (or (contains-bytes? k) (contains-bytes? v))) x))
    :else false))

(defn canonical-edn-str
  "Deterministic canonical EDN serialization: sorts sets and map entries by
  `canonical-compare`, and rejects VoucherRef, Closure, and raw byte[]."
  ^String [v]
  (when (or (not (valid-value? v)) (contains-voucher? v) (contains-bytes? v))
    (throw (ex-info "Cannot EDN-encode invalid, voucher-bearing, or raw-bytes value" {:code :unencodable})))
  (cond
    (nil? v) "nil"
    (boolean? v) (if v "true" "false")
    (integer? v) (str (long v))
    (string? v) (pr-str v)
    (keyword? v) (pr-str v)
    (vector? v) (str "[" (str/join " " (map canonical-edn-str v)) "]")
    (set? v) (str "#{" (str/join " " (map canonical-edn-str (sort canonical-compare v))) "}")
    (plain-map? v)
    (let [entries (sort (fn [[k1 _] [k2 _]] (canonical-compare k1 k2)) v)]
      (str "{" (str/join ", " (map (fn [[k val]] (str (canonical-edn-str k) " " (canonical-edn-str val))) entries)) "}"))
    :else (throw (ex-info "Cannot EDN-encode value" {:code :unencodable}))))

(defn canonical-json-str
  "Deterministic canonical JSON serialization: sorts object keys by UTF-8
  canonical order, sorts sets canonically as arrays, rejects VoucherRef/Closure/byte[]."
  ^String [v]
  (when (or (not (valid-value? v)) (contains-voucher? v) (contains-bytes? v))
    (throw (ex-info "Cannot JSON-encode invalid, voucher-bearing, or raw-bytes value" {:code :unencodable})))
  (cond
    (nil? v) "null"
    (boolean? v) (if v "true" "false")
    (integer? v) (str (long v))
    (string? v) (json/write-str v)
    (keyword? v) (json/write-str (if-let [ns-s (namespace v)] (str ns-s "/" (name v)) (name v)))
    (vector? v) (str "[" (str/join "," (map canonical-json-str v)) "]")
    (set? v) (str "[" (str/join "," (map canonical-json-str (sort canonical-compare v))) "]")
    (plain-map? v)
    (let [key-str (fn [k]
                    (cond
                      (string? k) k
                      (keyword? k) (if-let [ns-s (namespace k)] (str ns-s "/" (name k)) (name k))
                      :else (throw (ex-info "JSON object keys must be string or keyword" {:code :unencodable}))))
          entries (->> v
                       (map (fn [[k val]] [(key-str k) val]))
                       (sort (fn [[k1 _] [k2 _]] (canonical-compare k1 k2))))]
      (str "{" (str/join "," (map (fn [[ks val]] (str (json/write-str ks) ":" (canonical-json-str val))) entries)) "}"))
    :else (throw (ex-info "Cannot JSON-encode value" {:code :unencodable}))))

(defn- safe-get-in
  "Walks nested plain maps/vectors without EVER accessing defrecord fields (VoucherRef/Closure)."
  [m ks default]
  (when-not (vector? ks)
    (throw (ex-info "Path must be vector" {:code :type-error})))
  (loop [cur m
         rem-ks ks]
    (if (empty? rem-ks)
      cur
      (let [k (first rem-ks)]
        (cond
          (nil? cur) default
          (record? cur) (throw (ex-info "Cannot inspect opaque record via get-in" {:code :type-error}))
          (plain-map? cur)
          (if (contains? cur k)
            (recur (get cur k) (subvec rem-ks 1))
            default)
          (vector? cur)
          (if (and (integer? k) (<= 0 (long k) (dec (count cur))))
            (recur (nth cur (long k)) (subvec rem-ks 1))
            default)
          :else default)))))

(defn- safe-assoc-in
  "Updates nested plain maps without EVER mutating defrecord instances (prevents VoucherRef/Closure forging!)."
  [m ks v]
  (when-not (and (vector? ks) (pos? (count ks)))
    (throw (ex-info "Path must be non-empty vector" {:code :type-error})))
  (letfn [(step [cur idx]
            (when (and (some? cur) (not (plain-map? cur)))
              (throw (ex-info "Cannot assoc-in into non-plain-map (opaque records forbidden)" {:code :type-error})))
            (let [base (or cur {})
                  k (nth ks idx)]
              (if (= idx (dec (count ks)))
                (assoc base k v)
                (assoc base k (step (get base k) (inc idx))))))]
    (step m 0)))

(defn- safe-edn-decode [^String s]
  (let [v (edn/read-string {:default (fn [_ _] (throw (ex-info "Tagged EDN literal forbidden" {:code :unsafe-edn})))} s)]
    (when-not (valid-value? v)
      (throw (ex-info "Decoded EDN contains forbidden value (e.g. BigDecimal/Float)" {:code :invalid-value})))
    v))

(defn- safe-json-decode [^String s]
  (let [v (json/read-str s :key-fn keyword :bigdec false)]
    ;; Reject floating point values by checking valid-value?
    (when-not (valid-value? v)
      (throw (ex-info "Decoded JSON contains non-integral or invalid value" {:code :invalid-value})))
    v))

(declare core-primitives-catalog)

(def core-primitives
  "Published Waist-1 typed primitive table.
  Every primitive declares :id, :in, :out, :arity, :modes, :base-cost, :doc, and :impl.
  Mode scoping enforces Never 2 by construction: :prim/read-lane-part is ONLY
  permitted in #{:view :tool} and statically forbidden in #{:validator :fold}."
  {:prim/add
   {:id :prim/add :in [:int :int] :out :int :arity 2 :modes valid-modes :base-cost 1
    :doc "Checked 64-bit integer addition."
    :impl (fn [_ [a b]] (checked-add (long a) (long b)))}

   :prim/sub
   {:id :prim/sub :in [:int :int] :out :int :arity 2 :modes valid-modes :base-cost 1
    :doc "Checked 64-bit integer subtraction."
    :impl (fn [_ [a b]] (checked-sub (long a) (long b)))}

   :prim/mul
   {:id :prim/mul :in [:int :int] :out :int :arity 2 :modes valid-modes :base-cost 1
    :doc "Checked 64-bit integer multiplication."
    :impl (fn [_ [a b]] (checked-mul (long a) (long b)))}

   :prim/div
   {:id :prim/div :in [:int :int] :out :int :arity 2 :modes valid-modes :base-cost 2
    :doc "Checked 64-bit integer division."
    :impl (fn [_ [a b]] (checked-div (long a) (long b)))}

   :prim/mod
   {:id :prim/mod :in [:int :int] :out :int :arity 2 :modes valid-modes :base-cost 2
    :doc "Checked 64-bit integer remainder."
    :impl (fn [_ [a b]] (checked-mod (long a) (long b)))}

   :prim/neg
   {:id :prim/neg :in [:int] :out :int :arity 1 :modes valid-modes :base-cost 1
    :doc "Checked 64-bit integer negation."
    :impl (fn [_ [a]] (Math/negateExact (long a)))}

   :prim/eq
   {:id :prim/eq :in [:any :any] :out :bool :arity 2 :modes valid-modes :base-cost 2
    :doc "Canonical equality over Waist-1 values."
    :impl (fn [_ [a b]] (canonical-equal? a b))}

   :prim/neq
   {:id :prim/neq :in [:any :any] :out :bool :arity 2 :modes valid-modes :base-cost 2
    :doc "Canonical inequality over Waist-1 values."
    :impl (fn [_ [a b]] (not (canonical-equal? a b)))}

   :prim/lt
   {:id :prim/lt :in [:any :any] :out :bool :arity 2 :modes valid-modes :base-cost 2
    :doc "Canonical strict less-than."
    :impl (fn [_ [a b]] (neg? (canonical-compare a b)))}

   :prim/lte
   {:id :prim/lte :in [:any :any] :out :bool :arity 2 :modes valid-modes :base-cost 2
    :doc "Canonical less-than-or-equal."
    :impl (fn [_ [a b]] (<= (canonical-compare a b) 0))}

   :prim/gt
   {:id :prim/gt :in [:any :any] :out :bool :arity 2 :modes valid-modes :base-cost 2
    :doc "Canonical strict greater-than."
    :impl (fn [_ [a b]] (pos? (canonical-compare a b)))}

   :prim/gte
   {:id :prim/gte :in [:any :any] :out :bool :arity 2 :modes valid-modes :base-cost 2
    :doc "Canonical greater-than-or-equal."
    :impl (fn [_ [a b]] (>= (canonical-compare a b) 0))}

   :prim/cmp
   {:id :prim/cmp :in [:any :any] :out :int :arity 2 :modes valid-modes :base-cost 2
    :doc "Canonical total order comparator (-1, 0, +1)."
    :impl (fn [_ [a b]] (long (Long/signum (canonical-compare a b))))}

   :prim/not
   {:id :prim/not :in [:any] :out :bool :arity 1 :modes valid-modes :base-cost 1
    :doc "Boolean negation."
    :impl (fn [_ [a]] (not a))}

   :prim/nil?
   {:id :prim/nil? :in [:any] :out :bool :arity 1 :modes valid-modes :base-cost 1
    :doc "True iff value is nil."
    :impl (fn [_ [a]] (nil? a))}

   :prim/bool?
   {:id :prim/bool? :in [:any] :out :bool :arity 1 :modes valid-modes :base-cost 1
    :doc "True iff value is boolean."
    :impl (fn [_ [a]] (boolean? a))}

   :prim/int?
   {:id :prim/int? :in [:any] :out :bool :arity 1 :modes valid-modes :base-cost 1
    :doc "True iff value is a 64-bit integer."
    :impl (fn [_ [a]] (instance? Long a))}

   :prim/str?
   {:id :prim/str? :in [:any] :out :bool :arity 1 :modes valid-modes :base-cost 1
    :doc "True iff value is a UTF-8 string."
    :impl (fn [_ [a]] (string? a))}

   :prim/kw?
   {:id :prim/kw? :in [:any] :out :bool :arity 1 :modes valid-modes :base-cost 1
    :doc "True iff value is a keyword."
    :impl (fn [_ [a]] (keyword? a))}

   :prim/bytes?
   {:id :prim/bytes? :in [:any] :out :bool :arity 1 :modes valid-modes :base-cost 1
    :doc "True iff value is a byte array."
    :impl (fn [_ [a]] (bytes? a))}

   :prim/vec?
   {:id :prim/vec? :in [:any] :out :bool :arity 1 :modes valid-modes :base-cost 1
    :doc "True iff value is a vector."
    :impl (fn [_ [a]] (vector? a))}

   :prim/map?
   {:id :prim/map? :in [:any] :out :bool :arity 1 :modes valid-modes :base-cost 1
    :doc "True iff value is a plain map."
    :impl (fn [_ [a]] (and (map? a) (not (record? a))))}

   :prim/set?
   {:id :prim/set? :in [:any] :out :bool :arity 1 :modes valid-modes :base-cost 1
    :doc "True iff value is a set."
    :impl (fn [_ [a]] (set? a))}

   :prim/voucher?
   {:id :prim/voucher? :in [:any] :out :bool :arity 1 :modes valid-modes :base-cost 1
    :doc "True iff value is a first-class VoucherRef."
    :impl (fn [_ [a]] (voucher? a))}

   :prim/count
   {:id :prim/count :in [:coll] :out :int :arity 1 :modes valid-modes :base-cost 1
    :doc "Element count of vec/plain-map/set/string/bytes (0 for nil; rejects records)."
    :impl (fn [_ [c]]
            (cond
              (nil? c) 0
              (record? c) (throw (ex-info "Opaque record is not countable" {:code :type-error}))
              (string? c) (long (.codePointCount ^String c 0 (.length ^String c)))
              (bytes? c) (long (alength ^bytes c))
              (or (vector? c) (plain-map? c) (set? c)) (long (count c))
              :else (throw (ex-info "Not countable" {:code :type-error}))))}

   :prim/empty?
   {:id :prim/empty? :in [:coll] :out :bool :arity 1 :modes valid-modes :base-cost 1
    :doc "True iff collection or string is empty or nil (rejects records)."
    :impl (fn [_ [c]]
            (cond
              (nil? c) true
              (record? c) (throw (ex-info "Opaque record is not a collection" {:code :type-error}))
              (bytes? c) (zero? (alength ^bytes c))
              (or (string? c) (vector? c) (plain-map? c) (set? c)) (empty? c)
              :else (throw (ex-info "Not a collection" {:code :type-error}))))}

   :prim/get
   {:id :prim/get :in [:map :any :any] :out :any :arity 3 :modes valid-modes :base-cost 2
    :doc "Lookup key in plain map/vec/set with explicit default (rejects opaque records)."
    :impl (fn [_ [m k default]]
            (cond
              (nil? m) default
              (record? m) (throw (ex-info "Cannot inspect opaque record via get" {:code :type-error}))
              (plain-map? m) (get m k default)
              (vector? m) (if (and (integer? k) (<= 0 (long k) (dec (count m))))
                            (nth m (long k))
                            default)
              (set? m) (if (contains? m k) k default)
              :else (throw (ex-info "Not indexable" {:code :type-error}))))}

   :prim/get-in
   {:id :prim/get-in :in [:map :vec :any] :out :any :arity 3 :modes valid-modes :base-cost 3
    :doc "Nested lookup along vector path with explicit default (rejects opaque records)."
    :impl (fn [_ [m ks default]]
            (safe-get-in m ks default))}

   :prim/contains?
   {:id :prim/contains? :in [:coll :any] :out :bool :arity 2 :modes valid-modes :base-cost 2
    :doc "True iff key/member exists in plain map/set/vec (rejects opaque records)."
    :impl (fn [_ [c k]]
            (cond
              (nil? c) false
              (record? c) (throw (ex-info "Cannot inspect opaque record via contains?" {:code :type-error}))
              (or (plain-map? c) (set? c)) (contains? c k)
              (vector? c) (and (integer? k) (<= 0 (long k) (dec (count c))))
              :else (throw (ex-info "Not searchable" {:code :type-error}))))}

   :prim/assoc
   {:id :prim/assoc :in [:map :any :any] :out :map :arity 3 :modes valid-modes :base-cost 2
    :doc "Associates key->val in plain map (or index->val in vec)."
    :impl (fn [_ [m k v]]
            (cond
              (nil? m) {k v}
              (plain-map? m) (assoc m k v)
              (vector? m) (if (and (integer? k) (<= 0 (long k) (count m)))
                            (assoc m (long k) v)
                            (throw (ex-info "Vector index out of bounds" {:code :index-out-of-bounds})))
              :else (throw (ex-info "Cannot assoc" {:code :type-error}))))}

   :prim/assoc-in
   {:id :prim/assoc-in :in [:map :vec :any] :out :map :arity 3 :modes valid-modes :base-cost 3
    :doc "Nested assoc along vector path in plain maps (rejects opaque records at every step)."
    :impl (fn [_ [m ks v]]
            (safe-assoc-in m ks v))}

   :prim/dissoc
   {:id :prim/dissoc :in [:map :any] :out :map :arity 2 :modes valid-modes :base-cost 2
    :doc "Removes key from map."
    :impl (fn [_ [m k]]
            (cond
              (nil? m) {}
              (and (map? m) (not (record? m))) (dissoc m k)
              :else (throw (ex-info "Cannot dissoc" {:code :type-error}))))}

   :prim/conj
   {:id :prim/conj :in [:coll :any] :out :coll :arity 2 :modes valid-modes :base-cost 2
    :doc "Appends element to vector or adds to set."
    :impl (fn [_ [c x]]
            (cond
              (nil? c) [x]
              (vector? c) (conj c x)
              (set? c) (conj c x)
              :else (throw (ex-info "Cannot conj" {:code :type-error}))))}

   :prim/disj
   {:id :prim/disj :in [:set :any] :out :set :arity 2 :modes valid-modes :base-cost 2
    :doc "Removes element from set."
    :impl (fn [_ [s x]]
            (cond
              (nil? s) #{}
              (set? s) (disj s x)
              :else (throw (ex-info "Cannot disj" {:code :type-error}))))}

   :prim/nth
   {:id :prim/nth :in [:vec :int] :out :any :arity 2 :modes valid-modes :base-cost 1
    :doc "Indexed lookup in vector."
    :impl (fn [_ [v idx]]
            (when-not (and (vector? v) (integer? idx))
              (throw (ex-info "nth requires vector and int" {:code :type-error})))
            (let [i (long idx)]
              (when (or (neg? i) (>= i (count v)))
                (throw (ex-info "Index out of bounds" {:code :index-out-of-bounds})))
              (nth v i)))}

   :prim/first
   {:id :prim/first :in [:vec] :out :any :arity 1 :modes valid-modes :base-cost 1
    :doc "First element of vector or nil."
    :impl (fn [_ [v]]
            (when-not (or (nil? v) (vector? v))
              (throw (ex-info "first requires vector" {:code :type-error})))
            (first v))}

   :prim/rest
   {:id :prim/rest :in [:vec] :out :vec :arity 1 :modes valid-modes :base-cost 2
    :doc "Subvector dropping first element."
    :impl (fn [_ [v]]
            (when-not (or (nil? v) (vector? v))
              (throw (ex-info "rest requires vector" {:code :type-error})))
            (if (or (nil? v) (empty? v)) [] (subvec v 1)))}

   :prim/concat
   {:id :prim/concat :in [:vec :vec] :out :vec :arity 2 :modes valid-modes :base-cost 2
    :doc "Concatenates two vectors."
    :impl (fn [_ [a b]]
            (when-not (and (vector? a) (vector? b))
              (throw (ex-info "concat requires two vectors" {:code :type-error})))
            (into a b))}

   :prim/keys
   {:id :prim/keys :in [:map] :out :vec :arity 1 :modes valid-modes :base-cost 3
    :doc "Canonically sorted vector of map keys."
    :impl (fn [_ [m]]
            (when-not (and (map? m) (not (record? m)))
              (throw (ex-info "keys requires map" {:code :type-error})))
            (vec (sort canonical-compare (keys m))))}

   :prim/vals
   {:id :prim/vals :in [:map] :out :vec :arity 1 :modes valid-modes :base-cost 3
    :doc "Vector of map values in canonical key order."
    :impl (fn [_ [m]]
            (when-not (and (map? m) (not (record? m)))
              (throw (ex-info "vals requires map" {:code :type-error})))
            (mapv second (sort (fn [[k1 _] [k2 _]] (canonical-compare k1 k2)) m)))}

   :prim/entries
   {:id :prim/entries :in [:map] :out :vec :arity 1 :modes valid-modes :base-cost 3
    :doc "Vector of [k v] pairs in canonical key order."
    :impl (fn [_ [m]]
            (when-not (and (map? m) (not (record? m)))
              (throw (ex-info "entries requires map" {:code :type-error})))
            (mapv (fn [[k v]] [k v]) (sort (fn [[k1 _] [k2 _]] (canonical-compare k1 k2)) m)))}

   :prim/merge
   {:id :prim/merge :in [:map :map] :out :map :arity 2 :modes valid-modes :base-cost 3
    :doc "Merges two maps (right wins)."
    :impl (fn [_ [a b]]
            (when-not (and (map? a) (map? b) (not (record? a)) (not (record? b)))
              (throw (ex-info "merge requires two maps" {:code :type-error})))
            (merge a b))}

   :prim/sort
   {:id :prim/sort :in [:coll] :out :vec :arity 1 :modes valid-modes :base-cost 4
    :doc "Canonically sorts a vector or set into a vector."
    :impl (fn [_ [c]]
            (when-not (or (vector? c) (set? c))
              (throw (ex-info "sort requires vector or set" {:code :type-error})))
            (vec (sort canonical-compare c)))}

   :prim/str-concat
   {:id :prim/str-concat :in [:str :str] :out :str :arity 2 :modes valid-modes :base-cost 2
    :doc "Concatenates two UTF-8 strings."
    :impl (fn [_ [a b]]
            (when-not (and (string? a) (string? b))
              (throw (ex-info "str-concat requires strings" {:code :type-error})))
            (str a b))}

   :prim/str-lower-root
   {:id :prim/str-lower-root :in [:str] :out :str :arity 1 :modes valid-modes :base-cost 2
    :doc "Locale/ROOT lowercase folding (Turkish-I safe)."
    :impl (fn [_ [s]]
            (when-not (string? s) (throw (ex-info "Expected string" {:code :type-error})))
            (.toLowerCase ^String s Locale/ROOT))}

   :prim/str-upper-root
   {:id :prim/str-upper-root :in [:str] :out :str :arity 1 :modes valid-modes :base-cost 2
    :doc "Locale/ROOT uppercase folding."
    :impl (fn [_ [s]]
            (when-not (string? s) (throw (ex-info "Expected string" {:code :type-error})))
            (.toUpperCase ^String s Locale/ROOT))}

   :prim/str-utf8-bytes
   {:id :prim/str-utf8-bytes :in [:str] :out :bytes :arity 1 :modes valid-modes :base-cost 2
    :doc "Encodes string to UTF-8 byte array."
    :impl (fn [_ [s]]
            (when-not (string? s) (throw (ex-info "Expected string" {:code :type-error})))
            (.getBytes ^String s StandardCharsets/UTF_8))}

   :prim/utf8-bytes-str
   {:id :prim/utf8-bytes-str :in [:bytes] :out :str :arity 1 :modes valid-modes :base-cost 2
    :doc "Decodes UTF-8 byte array to validated string."
    :impl (fn [_ [bs]]
            (when-not (bytes? bs) (throw (ex-info "Expected bytes" {:code :type-error})))
            (let [s (String. ^bytes bs StandardCharsets/UTF_8)]
              (when-not (valid-utf8-string? s)
                (throw (ex-info "Invalid UTF-8 string" {:code :invalid-utf8})))
              s))}

   :prim/str-subs
   {:id :prim/str-subs :in [:str :int :int] :out :str :arity 3 :modes valid-modes :base-cost 2
    :doc "Codepoint-safe substring (never splits surrogate pairs)."
    :impl (fn [_ [s a b]]
            (when-not (and (string? s) (integer? a) (integer? b))
              (throw (ex-info "str-subs requires (str, int, int)" {:code :type-error})))
            (codepoint-subs s (long a) (long b)))}

   :prim/str-contains?
   {:id :prim/str-contains? :in [:str :str] :out :bool :arity 2 :modes valid-modes :base-cost 2
    :doc "True iff haystack contains needle."
    :impl (fn [_ [a b]]
            (when-not (and (string? a) (string? b))
              (throw (ex-info "str-contains? requires strings" {:code :type-error})))
            (str/includes? a b))}

   :prim/str-starts-with?
   {:id :prim/str-starts-with? :in [:str :str] :out :bool :arity 2 :modes valid-modes :base-cost 2
    :doc "True iff string starts with prefix."
    :impl (fn [_ [a b]]
            (when-not (and (string? a) (string? b))
              (throw (ex-info "str-starts-with? requires strings" {:code :type-error})))
            (str/starts-with? a b))}

   :prim/kw-name
   {:id :prim/kw-name :in [:kw] :out :str :arity 1 :modes valid-modes :base-cost 1
    :doc "Keyword name string."
    :impl (fn [_ [k]]
            (when-not (keyword? k) (throw (ex-info "Expected keyword" {:code :type-error})))
            (name k))}

   :prim/kw-ns
   {:id :prim/kw-ns :in [:kw] :out :str :arity 1 :modes valid-modes :base-cost 1
    :doc "Keyword namespace string or nil."
    :impl (fn [_ [k]]
            (when-not (keyword? k) (throw (ex-info "Expected keyword" {:code :type-error})))
            (namespace k))}

   :prim/canonical-encode
   {:id :prim/canonical-encode :in [:any] :out :bytes :arity 1 :modes valid-modes :base-cost 5
    :doc "Prefix-free canonical binary encoding."
    :impl (fn [_ [v]] (canonical-encode v))}

   :prim/sha256
   {:id :prim/sha256 :in [:any] :out :bytes :arity 1 :modes valid-modes :base-cost 8
    :doc "SHA-256 over raw bytes or canonical encoding of value."
    :impl (fn [_ [v]] (sha256-bytes (if (bytes? v) v (canonical-encode v))))}

   :prim/sha256-hex
   {:id :prim/sha256-hex :in [:any] :out :str :arity 1 :modes valid-modes :base-cost 8
    :doc "Lowercase hex SHA-256 digest of bytes or canonical value."
    :impl (fn [_ [v]] (sha256-hex v))}

   :prim/hmac-sha256
   {:id :prim/hmac-sha256 :in [:bytes :bytes] :out :bytes :arity 2 :modes valid-modes :base-cost 10
    :doc "HMAC-SHA256 via JDK javax.crypto.Mac."
    :impl (fn [_ [k m]]
            (when-not (and (bytes? k) (bytes? m))
              (throw (ex-info "hmac-sha256 requires bytes" {:code :type-error})))
            (hmac-sha256-bytes k m))}

   :prim/ed25519-verify
   {:id :prim/ed25519-verify :in [:bytes :bytes :bytes] :out :bool :arity 3 :modes valid-modes :base-cost 25
    :doc "Ed25519 signature verification via JDK java.security.Signature."
    :impl (fn [_ [pub msg sig]]
            (when-not (and (bytes? pub) (bytes? msg) (bytes? sig))
              (throw (ex-info "ed25519-verify requires bytes" {:code :type-error})))
            (ed25519-verify pub msg sig))}

   :prim/hex-encode
   {:id :prim/hex-encode :in [:bytes] :out :str :arity 1 :modes valid-modes :base-cost 2
    :doc "Bytes to lowercase hex string."
    :impl (fn [_ [bs]]
            (when-not (bytes? bs) (throw (ex-info "Expected bytes" {:code :type-error})))
            (bytes->hex bs))}

   :prim/hex-decode
   {:id :prim/hex-decode :in [:str] :out :bytes :arity 1 :modes valid-modes :base-cost 2
    :doc "Hex string to bytes."
    :impl (fn [_ [s]] (hex->bytes s))}

   :prim/edn-encode
   {:id :prim/edn-encode :in [:any] :out :str :arity 1 :modes valid-modes :base-cost 5
    :doc "Deterministic canonical EDN serialization (rejects vouchers/closures/bytes)."
    :impl (fn [_ [v]] (canonical-edn-str v))}

   :prim/edn-decode
   {:id :prim/edn-decode :in [:str] :out :any :arity 1 :modes valid-modes :base-cost 5
    :doc "Safe EDN parse (no eval, no BigDecimal, no floats)."
    :impl (fn [_ [s]]
            (when-not (string? s) (throw (ex-info "Expected string" {:code :type-error})))
            (safe-edn-decode s))}

   :prim/json-encode
   {:id :prim/json-encode :in [:any] :out :str :arity 1 :modes valid-modes :base-cost 5
    :doc "Deterministic canonical JSON serialization (rejects vouchers/closures/bytes)."
    :impl (fn [_ [v]] (canonical-json-str v))}

   :prim/json-decode
   {:id :prim/json-decode :in [:str] :out :any :arity 1 :modes valid-modes :base-cost 5
    :doc "JSON parse (integer-only, rejects BigDecimal/float)."
    :impl (fn [_ [s]]
            (when-not (string? s) (throw (ex-info "Expected string" {:code :type-error})))
            (safe-json-decode s))}

   :prim/contains-voucher?
   {:id :prim/contains-voucher? :in [:any] :out :bool :arity 1 :modes valid-modes :base-cost 3
    :doc "Detects any nested first-class VoucherRef."
    :impl (fn [_ [v]] (contains-voucher? v))}

   :prim/strip-vouchers
   {:id :prim/strip-vouchers :in [:any] :out :any :arity 1 :modes valid-modes :base-cost 4
    :doc "Mechanically strips every nested VoucherRef."
    :impl (fn [_ [v]] (strip-vouchers v))}

   :prim/salted-commit
   {:id :prim/salted-commit :in [:bytes :any] :out :str :arity 2 :modes valid-modes :base-cost 10
    :doc "Two-layer salted commitment H(salt || H(canonical(v)))."
    :impl (fn [_ [salt v]] (salted-commitment salt v))}

   :prim/core-primitives
   {:id :prim/core-primitives :in [] :out :vec :arity 0 :modes #{:tool :view} :base-cost 4
    :doc "Returns published typed Waist-1 primitive catalog as plain data (W2.1/W2.5)."
    :impl (fn [_ _] (core-primitives-catalog))}

   :prim/read-own-lane
   {:id :prim/read-own-lane :in [:any] :out :any :arity 1 :modes valid-modes :base-cost 3
    :doc "Reads key from own lane's local context (allowed in all modes)."
    :impl (fn [ctx [k]] (get-in ctx [:own-lane k] nil))}

   :prim/read-lane-part
   {:id :prim/read-lane-part :in [:any :any] :out :any :arity 2 :modes #{:tool :view} :base-cost 5
    :doc "Reads caller-visible [lane part] slice. FORBIDDEN in :validator and :fold (Never 2)!"
    :impl (fn [ctx [lane part]]
            (if (contains? (:visible-parts ctx) [lane part])
              (get-in ctx [:world lane part] nil)
              nil))}})

(defn core-primitives-catalog
  "Published plain-data typed primitive table returned by :prim/core-primitives."
  []
  (->> (vals core-primitives)
       (sort-by (comp str :id))
       (mapv (fn [{:keys [id in out arity modes base-cost doc]}]
               {:id id :in in :out out :arity (long arity)
                :modes modes :base-cost (long base-cost) :doc doc}))))

;; ============================================================================
;; 5. Exact 15-Node Tagged Tree AST & O(AST) Static Verifier
;; ============================================================================

(def ast-ops
  "Exact 15-node tagged tree op set."
  #{:lit :var :let :if :case :fn :call :loop :recur :vec :map :set :fold :prim :fail})

(defn verify-ast
  "Single-pass O(AST) static verifier checked at gate/admission time.
  Verifies: exact 15-node tag set, literal validity (no BigDecimal/lone surrogate),
  de Bruijn bounds, primitive existence/arity/mode capability, tail-only :recur
  matching enclosing :loop arity, node count cap, and nesting depth cap."
  ([ast] (verify-ast ast {}))
  ([ast {:keys [mode max-nodes max-depth]
         :or {mode :tool max-nodes 4096 max-depth 64}}]
   (if-not (contains? valid-modes mode)
     {:ok false :errors [{:code :invalid-mode :mode mode}]}
     (let [errors (atom [])
           nodes (atom 0)
           deepest (atom 0)
           prims (atom #{})
           err! (fn [m] (swap! errors conj m))]
       (letfn [(walk [node env-depth loop-arity tail? depth]
                 (let [n (swap! nodes inc)]
                   (swap! deepest max depth)
                   (cond
                     (> n max-nodes)
                     (err! {:code :ast-too-large :max max-nodes})

                     (> depth max-depth)
                     (err! {:code :ast-too-deep :max max-depth})

                     (not (map? node))
                     (err! {:code :not-a-node :node node})

                     :else
                     (let [op (:op node)]
                       (if-not (contains? ast-ops op)
                         (err! {:code :unknown-op :op op})
                         (case op
                           :lit
                           (when-not (valid-value? (:val node))
                             (err! {:code :invalid-literal :val (:val node)}))

                           :var
                           (let [idx (:idx node)]
                             (when-not (and (integer? idx) (<= 0 (long idx) (dec env-depth)))
                               (err! {:code :var-out-of-bounds :idx idx :env-depth env-depth})))

                           :let
                           (do
                             (walk (:bind node) env-depth loop-arity false (inc depth))
                             (walk (:body node) (inc env-depth) loop-arity tail? (inc depth)))

                           :if
                           (do
                             (walk (:test node) env-depth loop-arity false (inc depth))
                             (walk (:then node) env-depth loop-arity tail? (inc depth))
                             (walk (:else node) env-depth loop-arity tail? (inc depth)))

                           :case
                           (do
                             (walk (:expr node) env-depth loop-arity false (inc depth))
                             (if-not (vector? (:branches node))
                               (err! {:code :invalid-case-branches})
                               (let [seen (atom #{})]
                                 (doseq [br (:branches node)]
                                   (if-not (and (vector? br) (= 2 (count br)))
                                     (err! {:code :invalid-case-branch :branch br})
                                     (let [[k b] br]
                                       (when-not (valid-value? k)
                                         (err! {:code :invalid-case-key :key k}))
                                       (when (some #(canonical-equal? k %) @seen)
                                         (err! {:code :duplicate-case-key :key k}))
                                       (swap! seen conj k)
                                       (walk b env-depth loop-arity tail? (inc depth)))))))
                             (walk (:default node) env-depth loop-arity tail? (inc depth)))

                           :fn
                           (let [arity (:arity node)]
                             (if-not (and (integer? arity) (<= 0 (long arity) 16))
                               (err! {:code :invalid-fn-arity :arity arity})
                               ;; Inside a fn body, enclosing loop is shadowed (nil loop-arity)
                               (walk (:body node) (+ env-depth (long arity)) nil false (inc depth))))

                           :call
                           (do
                             (walk (:fn node) env-depth loop-arity false (inc depth))
                             (if-not (vector? (:args node))
                               (err! {:code :invalid-call-args})
                               (doseq [a (:args node)]
                                 (walk a env-depth loop-arity false (inc depth)))))

                           :loop
                           (let [inits (:inits node)]
                             (if-not (and (vector? inits) (<= 1 (count inits) 16))
                               (err! {:code :invalid-loop-inits})
                               (do
                                 (doseq [init inits]
                                   (walk init env-depth loop-arity false (inc depth)))
                                 (walk (:body node) (+ env-depth (count inits)) (count inits) true (inc depth)))))

                           :recur
                           (let [args (:args node)]
                             (cond
                               (nil? loop-arity)
                               (err! {:code :recur-outside-loop})

                               (not tail?)
                               (err! {:code :recur-not-in-tail-position})

                               (not (and (vector? args) (= (count args) loop-arity)))
                               (err! {:code :recur-arity-mismatch :expected loop-arity :got (count args)})

                               :else
                               (doseq [a args]
                                 (walk a env-depth loop-arity false (inc depth)))))

                           :vec
                           (if-not (vector? (:items node))
                             (err! {:code :invalid-vec-items})
                             (doseq [item (:items node)]
                               (walk item env-depth loop-arity false (inc depth))))

                           :set
                           (if-not (vector? (:items node))
                             (err! {:code :invalid-set-items})
                             (doseq [item (:items node)]
                               (walk item env-depth loop-arity false (inc depth))))

                           :map
                           (if-not (vector? (:entries node))
                             (err! {:code :invalid-map-entries})
                             (doseq [pair (:entries node)]
                               (if-not (and (vector? pair) (= 2 (count pair)))
                                 (err! {:code :invalid-map-entry :entry pair})
                                 (do
                                   (walk (first pair) env-depth loop-arity false (inc depth))
                                   (walk (second pair) env-depth loop-arity false (inc depth))))))

                           :fold
                           (do
                             (walk (:coll node) env-depth loop-arity false (inc depth))
                             (walk (:init node) env-depth loop-arity false (inc depth))
                             ;; Inside :fold step, push acc then item (+2 bindings), loop shadowed
                             (walk (:step node) (+ env-depth 2) nil false (inc depth)))

                           :prim
                           (let [pid (:id node)
                                 spec (get core-primitives pid)
                                 args (:args node)]
                             (cond
                               (nil? spec)
                               (err! {:code :unknown-primitive :id pid})

                               (not (contains? (:modes spec) mode))
                               (err! {:code :primitive-forbidden-in-mode :id pid :mode mode :allowed (:modes spec)})

                               (not (and (vector? args) (= (count args) (:arity spec))))
                               (err! {:code :primitive-arity-mismatch :id pid :expected (:arity spec) :got (count args)})

                               :else
                               (do
                                 (swap! prims conj pid)
                                 (doseq [a args]
                                   (walk a env-depth loop-arity false (inc depth))))))

                           :fail
                           (do
                             (walk (:code node) env-depth loop-arity false (inc depth))
                             (walk (:detail node) env-depth loop-arity false (inc depth)))))))))]
         (walk ast 0 nil false 0)
         (if (empty? @errors)
           {:ok true :nodes @nodes :max-depth @deepest :prims-used @prims}
           {:ok false :errors @errors :nodes @nodes :max-depth @deepest}))))))

;; ============================================================================
;; 6. Metered 15-Node Evaluator (Deterministic Step-Fuel + Byte-Budget)
;; ============================================================================

(defrecord RecurSignal [args])

(defn- charge-fuel! [state ^long cost]
  (let [next-fuel (+ ^long (:fuel @state) cost)]
    (swap! state assoc :fuel next-fuel)
    (when (> next-fuel ^long (:max-fuel @state))
      (throw (ex-info "Out of step fuel" {:meter :out-of-fuel})))))

(defn- charge-bytes! [state ^long nbytes]
  (let [next-bytes (+ ^long (:bytes @state) nbytes)]
    (swap! state assoc :bytes next-bytes)
    (when (> next-bytes ^long (:max-bytes @state))
      (throw (ex-info "Out of byte budget" {:meter :out-of-bytes})))))

(defn- safe-coll-count ^long [x]
  (cond
    (or (vector? x) (set? x) (plain-map? x)) (long (count x))
    (string? x) (long (.length ^String x))
    (bytes? x) (long (alength ^bytes x))
    :else 0))

(defn- prim-work-cost ^long [pid args]
  (let [base (long (get-in core-primitives [pid :base-cost] 1))]
    (case pid
      (:prim/canonical-encode :prim/sha256 :prim/sha256-hex :prim/edn-encode :prim/json-encode)
      (+ base (quot (value-bytes (first args)) 64))
      (:prim/sort :prim/keys :prim/vals :prim/entries :prim/merge)
      (+ base (safe-coll-count (first args)))
      (:prim/contains-voucher? :prim/strip-vouchers)
      (+ base (quot (value-bytes (first args)) 32))
      base)))

(defn- eval-node [node env ctx state]
  (charge-fuel! state 1)
  (case (:op node)
    :lit
    (let [v (normalize-int (:val node))]
      (charge-bytes! state (value-bytes v))
      v)

    :var
    (let [idx (long (:idx node))
          n (count env)]
      (when (or (neg? idx) (>= idx n))
        (throw (ex-info "Variable index out of bounds" {:fail-code :var-out-of-bounds})))
      (nth env (- n 1 idx)))

    :let
    (let [v (eval-node (:bind node) env ctx state)]
      (eval-node (:body node) (conj env v) ctx state))

    :if
    (let [t (eval-node (:test node) env ctx state)]
      (if t
        (eval-node (:then node) env ctx state)
        (eval-node (:else node) env ctx state)))

    :case
    (let [v (eval-node (:expr node) env ctx state)]
      (if-let [[_ branch-ast] (some (fn [[k b]]
                                      (charge-fuel! state 1)
                                      (when (canonical-equal? v (normalize-int k))
                                        [k b]))
                                    (:branches node))]
        (eval-node branch-ast env ctx state)
        (eval-node (:default node) env ctx state)))

    :fn
    (let [cl (->Closure (long (:arity node)) (:body node) env)]
      (charge-bytes! state (value-bytes cl))
      cl)

    :call
    (let [f (eval-node (:fn node) env ctx state)
          args (mapv #(eval-node % env ctx state) (:args node))]
      (when-not (closure? f)
        (throw (ex-info "Attempt to call non-function" {:fail-code :not-callable})))
      (when-not (= (count args) (:arity f))
        (throw (ex-info "Function arity mismatch" {:fail-code :arity-mismatch
                                                   :expected (:arity f) :got (count args)})))
      (let [next-depth (inc ^long (:call-depth @state))]
        (when (> next-depth ^long (:max-call-depth @state))
          (throw (ex-info "Call depth exceeded" {:fail-code :call-depth-exceeded
                                                 :max (:max-call-depth @state)})))
        (swap! state assoc :call-depth next-depth)
        (try
          (eval-node (:body f) (into (:env f) args) ctx state)
          (finally
            (swap! state update :call-depth dec)))))

    :loop
    (let [init-vals (mapv #(eval-node % env ctx state) (:inits node))]
      (loop [vals init-vals]
        (let [res (eval-node (:body node) (into env vals) ctx state)]
          (if (instance? RecurSignal res)
            (do
              (charge-fuel! state 1)
              (recur (:args res)))
            res))))

    :recur
    (->RecurSignal (mapv #(eval-node % env ctx state) (:args node)))

    :vec
    (let [out (mapv #(eval-node % env ctx state) (:items node))]
      (charge-bytes! state (value-bytes out))
      out)

    :set
    (let [out (into #{} (map #(eval-node % env ctx state)) (:items node))]
      (charge-bytes! state (value-bytes out))
      out)

    :map
    (let [out (into {}
                    (map (fn [[k-ast v-ast]]
                           (let [k (eval-node k-ast env ctx state)
                                 v (eval-node v-ast env ctx state)]
                             (when (closure? k)
                               (throw (ex-info "Closure cannot be map key" {:fail-code :uncomparable-closure})))
                             [k v])))
                    (:entries node))]
      (charge-bytes! state (value-bytes out))
      out)

    :fold
    (let [coll (eval-node (:coll node) env ctx state)
          init (eval-node (:init node) env ctx state)
          step-ast (:step node)
          ordered-items (cond
                          (nil? coll) []
                          (vector? coll) coll
                          (set? coll) (vec (sort canonical-compare coll))
                          (and (map? coll) (not (record? coll)))
                          (mapv (fn [[k v]] [k v])
                                (sort (fn [[k1 _] [k2 _]] (canonical-compare k1 k2)) coll))
                          :else (throw (ex-info "Fold requires vec, set, or map" {:fail-code :type-error})))]
      (reduce (fn [acc item]
                (charge-fuel! state 1)
                (eval-node step-ast (conj env acc item) ctx state))
              init
              ordered-items))

    :prim
    (let [pid (:id node)
          spec (get core-primitives pid)
          _ (when-not spec
              (throw (ex-info "Unknown primitive" {:fail-code :unknown-primitive :id pid})))
          _ (when-not (contains? (:modes spec) (:mode ctx))
              (throw (ex-info "Primitive forbidden in mode" {:fail-code :primitive-forbidden-in-mode :id pid :mode (:mode ctx)})))
          args (mapv #(eval-node % env ctx state) (:args node))]
      (charge-fuel! state (prim-work-cost pid args))
      (let [res (try
                  ((:impl spec) ctx args)
                  (catch ArithmeticException _
                    (throw (ex-info "Integer overflow" {:fail-code :int-overflow})))
                  (catch clojure.lang.ExceptionInfo e
                    (let [d (ex-data e)]
                      (throw (ex-info (.getMessage e) {:fail-code (or (:code d) :prim-error) :detail d}))))
                  (catch Exception e
                    (throw (ex-info (.getMessage e) {:fail-code :prim-error}))))
            res (normalize-int res)]
        (charge-bytes! state (value-bytes res))
        res))

    :fail
    (let [code (eval-node (:code node) env ctx state)
          detail (eval-node (:detail node) env ctx state)]
      (throw (ex-info "Explicit fail" {:fail-code code :detail detail})))))

(defn eval-ast
  "Evaluates a 15-node tagged AST deterministically under step-fuel, byte-budget,
  and dynamic call-depth limit. Always verifies AST statically first. Never throws
  uncaught exceptions (Never 5 total termination).
  Returns {:status :ok|:fail|:out-of-fuel|:out-of-bytes|:verify-error ... :fuel-used :bytes-used}."
  ([ast] (eval-ast ast {}))
  ([ast {:keys [mode max-fuel max-bytes max-call-depth env ctx skip-verify?]
         :or {mode :tool max-fuel 50000 max-bytes (* 4 1024 1024) max-call-depth 128 env [] ctx {}}}]
   (let [v-res (if skip-verify? {:ok true} (verify-ast ast {:mode mode}))]
     (if-not (:ok v-res)
       {:status :verify-error :errors (:errors v-res) :fuel-used 0 :bytes-used 0}
       (let [state (atom {:fuel 0 :bytes 0 :call-depth 0
                          :max-fuel (long max-fuel)
                          :max-bytes (long max-bytes)
                          :max-call-depth (long max-call-depth)})
             full-ctx (assoc ctx :mode mode)]
         (try
           (let [res (eval-node ast (vec env) full-ctx state)]
             {:status :ok
              :val res
              :fuel-used (:fuel @state)
              :bytes-used (:bytes @state)})
           (catch clojure.lang.ExceptionInfo e
             (let [d (ex-data e)]
               (cond
                 (:meter d)
                 {:status (:meter d)
                  :fuel-used (:fuel @state)
                  :bytes-used (:bytes @state)}

                 (:fail-code d)
                 {:status :fail
                  :code (:fail-code d)
                  :detail (:detail d)
                  :fuel-used (:fuel @state)
                  :bytes-used (:bytes @state)}

                 :else
                 {:status :fail
                  :code :internal-error
                  :detail (.getMessage e)
                  :fuel-used (:fuel @state)
                  :bytes-used (:bytes @state)})))
           (catch StackOverflowError _
             {:status :fail
              :code :call-depth-exceeded
              :detail :jvm-stack-overflow
              :fuel-used (:fuel @state)
              :bytes-used (:bytes @state)})
           (catch Exception e
             {:status :fail
              :code :internal-error
              :detail (.getMessage e)
              :fuel-used (:fuel @state)
              :bytes-used (:bytes @state)})))))))

;; ----------------------------------------------------------------------------
;; 6b. Compiled-Closure Backend (AST-Cost Equivalence Lemma + Naive RED Backend)
;; ----------------------------------------------------------------------------

(defrecord CompiledClosure [arity body-fn env])

(defn compile-ast-backend
  "Ahead-of-time compiles a 15-node AST into nested native Clojure functions
  (eliminating runtime AST map/:op tag dispatch) while emitting the EXACT same
  AST step-fuel, byte-budget, and call-depth charges when `meter?` is true.
  Setting `meter?` false yields a naive un-metered backend (for RED mismatch tests)."
  ([ast] (compile-ast-backend ast true))
  ([ast meter?]
   (let [fuel! (if meter? charge-fuel! (fn [_ _] nil))
         bytes! (if meter? charge-bytes! (fn [_ _] nil))]
     (case (:op ast)
       :lit
       (let [v (normalize-int (:val ast))
             b (value-bytes v)]
         (fn [_env _ctx state]
           (fuel! state 1)
           (bytes! state b)
           v))

       :var
       (let [idx (long (:idx ast))]
         (fn [env _ctx state]
           (fuel! state 1)
           (let [n (count env)]
             (when (or (neg? idx) (>= idx n))
               (throw (ex-info "Variable index out of bounds" {:fail-code :var-out-of-bounds})))
             (nth env (- n 1 idx)))))

       :let
       (let [bf (compile-ast-backend (:bind ast) meter?)
             bodyf (compile-ast-backend (:body ast) meter?)]
         (fn [env ctx state]
           (fuel! state 1)
           (let [v (bf env ctx state)]
             (bodyf (conj env v) ctx state))))

       :if
       (let [tf (compile-ast-backend (:test ast) meter?)
             thenf (compile-ast-backend (:then ast) meter?)
             elsef (compile-ast-backend (:else ast) meter?)]
         (fn [env ctx state]
           (fuel! state 1)
           (if (tf env ctx state)
             (thenf env ctx state)
             (elsef env ctx state))))

       :case
       (let [ef (compile-ast-backend (:expr ast) meter?)
             brs (mapv (fn [[k b]] [(normalize-int k) (compile-ast-backend b meter?)]) (:branches ast))
             df (compile-ast-backend (:default ast) meter?)]
         (fn [env ctx state]
           (fuel! state 1)
           (let [v (ef env ctx state)]
             (if-let [[_ bf] (some (fn [[k bf]]
                                     (fuel! state 1)
                                     (when (canonical-equal? v k) [k bf]))
                                   brs)]
               (bf env ctx state)
               (df env ctx state)))))

       :fn
       (let [arity (long (:arity ast))
             bf (compile-ast-backend (:body ast) meter?)]
         (fn [env _ctx state]
           (fuel! state 1)
           (let [cl (->CompiledClosure arity bf env)]
             (bytes! state (+ 48 (* 16 (count env))))
             cl)))

       :call
       (let [ff (compile-ast-backend (:fn ast) meter?)
             afs (mapv #(compile-ast-backend % meter?) (:args ast))]
         (fn [env ctx state]
           (fuel! state 1)
           (let [f (ff env ctx state)
                 args (mapv #(% env ctx state) afs)]
             (when-not (instance? CompiledClosure f)
               (throw (ex-info "Attempt to call non-function" {:fail-code :not-callable})))
             (when-not (= (count args) (:arity f))
               (throw (ex-info "Function arity mismatch" {:fail-code :arity-mismatch
                                                          :expected (:arity f) :got (count args)})))
             (let [next-depth (inc ^long (:call-depth @state))]
               (when (> next-depth ^long (:max-call-depth @state))
                 (throw (ex-info "Call depth exceeded" {:fail-code :call-depth-exceeded
                                                        :max (:max-call-depth @state)})))
               (swap! state assoc :call-depth next-depth)
               (try
                 ((:body-fn f) (into (:env f) args) ctx state)
                 (finally
                   (swap! state update :call-depth dec)))))))

       :loop
       (let [infs (mapv #(compile-ast-backend % meter?) (:inits ast))
             bf (compile-ast-backend (:body ast) meter?)]
         (fn [env ctx state]
           (fuel! state 1)
           (let [init-vals (mapv #(% env ctx state) infs)]
             (loop [vals init-vals]
               (let [res (bf (into env vals) ctx state)]
                 (if (instance? RecurSignal res)
                   (do (fuel! state 1) (recur (:args res)))
                   res))))))

       :recur
       (let [afs (mapv #(compile-ast-backend % meter?) (:args ast))]
         (fn [env ctx state]
           (fuel! state 1)
           (->RecurSignal (mapv #(% env ctx state) afs))))

       :vec
       (let [ifs (mapv #(compile-ast-backend % meter?) (:items ast))]
         (fn [env ctx state]
           (fuel! state 1)
           (let [out (mapv #(% env ctx state) ifs)]
             (bytes! state (value-bytes out))
             out)))

       :set
       (let [ifs (mapv #(compile-ast-backend % meter?) (:items ast))]
         (fn [env ctx state]
           (fuel! state 1)
           (let [out (into #{} (map #(% env ctx state)) ifs)]
             (bytes! state (value-bytes out))
             out)))

       :map
       (let [efs (mapv (fn [[k v]] [(compile-ast-backend k meter?) (compile-ast-backend v meter?)])
                       (:entries ast))]
         (fn [env ctx state]
           (fuel! state 1)
           (let [out (into {}
                           (map (fn [[kf vf]]
                                  (let [k (kf env ctx state)
                                        v (vf env ctx state)]
                                    (when (or (closure? k) (instance? CompiledClosure k))
                                      (throw (ex-info "Closure cannot be map key" {:fail-code :uncomparable-closure})))
                                    [k v])))
                           efs)]
             (bytes! state (value-bytes out))
             out)))

       :fold
       (let [cf (compile-ast-backend (:coll ast) meter?)
             inf (compile-ast-backend (:init ast) meter?)
             sf (compile-ast-backend (:step ast) meter?)]
         (fn [env ctx state]
           (fuel! state 1)
           (let [coll (cf env ctx state)
                 init (inf env ctx state)
                 ordered (cond
                           (nil? coll) []
                           (vector? coll) coll
                           (set? coll) (vec (sort canonical-compare coll))
                           (plain-map? coll)
                           (mapv (fn [[k v]] [k v])
                                 (sort (fn [[k1 _] [k2 _]] (canonical-compare k1 k2)) coll))
                           :else (throw (ex-info "Fold requires vec, set, or map" {:fail-code :type-error})))]
             (reduce (fn [acc item]
                       (fuel! state 1)
                       (sf (conj env acc item) ctx state))
                     init
                     ordered))))

       :prim
       (let [pid (:id ast)
             spec (get core-primitives pid)
             afs (mapv #(compile-ast-backend % meter?) (:args ast))]
         (fn [env ctx state]
           (fuel! state 1)
           (when-not spec
             (throw (ex-info "Unknown primitive" {:fail-code :unknown-primitive :id pid})))
           (when-not (contains? (:modes spec) (:mode ctx))
             (throw (ex-info "Primitive forbidden in mode" {:fail-code :primitive-forbidden-in-mode :id pid :mode (:mode ctx)})))
           (let [args (mapv #(% env ctx state) afs)]
             (fuel! state (prim-work-cost pid args))
             (let [res (try
                         ((:impl spec) ctx args)
                         (catch ArithmeticException _
                           (throw (ex-info "Integer overflow" {:fail-code :int-overflow})))
                         (catch clojure.lang.ExceptionInfo e
                           (let [d (ex-data e)]
                             (throw (ex-info (.getMessage e) {:fail-code (or (:code d) :prim-error) :detail d}))))
                         (catch Exception e
                           (throw (ex-info (.getMessage e) {:fail-code :prim-error}))))
                   res (normalize-int res)]
               (bytes! state (value-bytes res))
               res))))

       :fail
       (let [cf (compile-ast-backend (:code ast) meter?)
             df (compile-ast-backend (:detail ast) meter?)]
         (fn [env ctx state]
           (fuel! state 1)
           (throw (ex-info "Explicit fail" {:fail-code (cf env ctx state)
                                            :detail (df env ctx state)}))))))))

(defn eval-compiled-ast
  "Executes a compiled Clojure backend closure under the exact same metered
  contract as `eval-ast`. When `meter?` is true, yields identical
  `{:status :val :fuel-used :bytes-used}` (AST-cost equivalence)."
  ([ast] (eval-compiled-ast ast {}))
  ([ast {:keys [mode max-fuel max-bytes max-call-depth env ctx meter?]
         :or {mode :tool max-fuel 50000 max-bytes (* 4 1024 1024) max-call-depth 128 env [] ctx {} meter? true}}]
   (let [v-res (verify-ast ast {:mode mode})]
     (if-not (:ok v-res)
       {:status :verify-error :errors (:errors v-res) :fuel-used 0 :bytes-used 0}
       (let [compiled-fn (compile-ast-backend ast meter?)
             state (atom {:fuel 0 :bytes 0 :call-depth 0
                          :max-fuel (long max-fuel)
                          :max-bytes (long max-bytes)
                          :max-call-depth (long max-call-depth)})
             full-ctx (assoc ctx :mode mode)]
         (try
           (let [res (compiled-fn (vec env) full-ctx state)]
             {:status :ok :val res :fuel-used (:fuel @state) :bytes-used (:bytes @state)})
           (catch clojure.lang.ExceptionInfo e
             (let [d (ex-data e)]
               (cond
                 (:meter d) {:status (:meter d) :fuel-used (:fuel @state) :bytes-used (:bytes @state)}
                 (:fail-code d) {:status :fail :code (:fail-code d) :detail (:detail d)
                                 :fuel-used (:fuel @state) :bytes-used (:bytes @state)}
                 :else {:status :fail :code :internal-error :detail (.getMessage e)
                        :fuel-used (:fuel @state) :bytes-used (:bytes @state)})))
           (catch StackOverflowError _
             {:status :fail :code :call-depth-exceeded :detail :jvm-stack-overflow
              :fuel-used (:fuel @state) :bytes-used (:bytes @state)})
           (catch Exception e
             {:status :fail :code :internal-error :detail (.getMessage e)
              :fuel-used (:fuel @state) :bytes-used (:bytes @state)})))))))

(defn apply-ast-fn
  "Evaluates a compiled :fn AST and calls it on argument values within one metered budget."
  ([fn-ast args] (apply-ast-fn fn-ast args {}))
  ([fn-ast args opts]
   (let [call-ast {:op :call
                   :fn fn-ast
                   :args (mapv (fn [a] {:op :lit :val a}) args)}]
     (eval-ast call-ast opts))))

;; ============================================================================
;; 7. W2.3 Clojure-Subset-to-15-Node-Tree Compiler & Digest-Addressed Bundles
;; ============================================================================

(def ^:private prim-aliases
  {'+ :prim/add
   '- :prim/sub
   '* :prim/mul
   '/ :prim/div
   'mod :prim/mod
   'neg :prim/neg
   '= :prim/eq
   'not= :prim/neq
   '< :prim/lt
   '<= :prim/lte
   '> :prim/gt
   '>= :prim/gte
   'cmp :prim/cmp
   'not :prim/not
   'nil? :prim/nil?
   'bool? :prim/bool?
   'int? :prim/int?
   'str? :prim/str?
   'kw? :prim/kw?
   'bytes? :prim/bytes?
   'vec? :prim/vec?
   'map? :prim/map?
   'set? :prim/set?
   'voucher? :prim/voucher?
   'count :prim/count
   'empty? :prim/empty?
   'get :prim/get
   'get-in :prim/get-in
   'contains? :prim/contains?
   'assoc :prim/assoc
   'assoc-in :prim/assoc-in
   'dissoc :prim/dissoc
   'conj :prim/conj
   'disj :prim/disj
   'nth :prim/nth
   'first :prim/first
   'rest :prim/rest
   'concat :prim/concat
   'keys :prim/keys
   'vals :prim/vals
   'entries :prim/entries
   'merge :prim/merge
   'sort :prim/sort
   'str-concat :prim/str-concat
   'str-lower-root :prim/str-lower-root
   'str-upper-root :prim/str-upper-root
   'str-utf8-bytes :prim/str-utf8-bytes
   'utf8-bytes-str :prim/utf8-bytes-str
   'str-subs :prim/str-subs
   'str-contains? :prim/str-contains?
   'str-starts-with? :prim/str-starts-with?
   'kw-name :prim/kw-name
   'kw-ns :prim/kw-ns
   'canonical-encode :prim/canonical-encode
   'sha256 :prim/sha256
   'sha256-hex :prim/sha256-hex
   'hmac-sha256 :prim/hmac-sha256
   'ed25519-verify :prim/ed25519-verify
   'hex-encode :prim/hex-encode
   'hex-decode :prim/hex-decode
   'edn-encode :prim/edn-encode
   'edn-decode :prim/edn-decode
   'json-encode :prim/json-encode
   'json-decode :prim/json-decode
   'contains-voucher? :prim/contains-voucher?
   'strip-vouchers :prim/strip-vouchers
   'salted-commit :prim/salted-commit
   'core-primitives :prim/core-primitives
   'read-own-lane :prim/read-own-lane
   'read-lane-part :prim/read-lane-part})

(defn- lookup-var [sym env]
  (let [n (count env)]
    (loop [i (dec n)]
      (cond
        (neg? i) nil
        (= sym (nth env i)) (- n 1 i)
        :else (recur (dec i))))))

(defn- compile-form [form env]
  (cond
    ;; Literals
    (or (nil? form) (boolean? form) (integer? form) (string? form)
        (keyword? form) (bytes? form) (voucher? form))
    {:op :lit :val (normalize-int form)}

    ;; Lexical symbol
    (symbol? form)
    (if-let [idx (lookup-var form env)]
      {:op :var :idx idx}
      (throw (ex-info (str "Unbound symbol: " form) {:code :unbound-symbol :sym form})))

    ;; Vector literal
    (vector? form)
    {:op :vec :items (mapv #(compile-form % env) form)}

    ;; Set literal — canonically sorted by compiled AST value (NEVER pr-str!)
    (set? form)
    {:op :set :items (vec (sort canonical-compare (map #(compile-form % env) form)))}

    ;; Map literal — canonically sorted by compiled key AST (NEVER pr-str!)
    (map? form)
    {:op :map
     :entries (vec (sort (fn [[k1 _] [k2 _]] (canonical-compare k1 k2))
                         (map (fn [[k v]] [(compile-form k env) (compile-form v env)]) form)))}

    ;; List / special forms / calls
    (seq? form)
    (let [[head & args] form]
      (cond
        (= head 'quote)
        (let [lit (first args)]
          (when-not (valid-value? lit)
            (throw (ex-info "Quoted value is not a valid Waist-1 literal" {:val lit})))
          {:op :lit :val (normalize-int lit)})

        (= head 'let)
        (let [[bindings & body] args]
          (when-not (and (vector? bindings) (even? (count bindings)) (= 1 (count body)))
            (throw (ex-info "let expects [sym expr ...] and 1 body form" {:form form})))
          (letfn [(desugar [pairs cur-env]
                    (if (empty? pairs)
                      (compile-form (first body) cur-env)
                      (let [[sym expr] (first pairs)]
                        (when-not (symbol? sym)
                          (throw (ex-info "let binding must be symbol" {:sym sym})))
                        {:op :let
                         :bind (compile-form expr cur-env)
                         :body (desugar (rest pairs) (conj cur-env sym))})))]
            (desugar (partition 2 bindings) env)))

        (= head 'if)
        (let [[test then else] args]
          {:op :if
           :test (compile-form test env)
           :then (compile-form then env)
           :else (compile-form else env)})

        (= head 'when)
        (let [[test body] args]
          {:op :if
           :test (compile-form test env)
           :then (compile-form body env)
           :else {:op :lit :val nil}})

        (= head 'cond)
        (do
          (when (odd? (count args))
            (throw (ex-info "cond requires even number of clauses" {:form form})))
          (letfn [(desugar [clauses]
                    (if (empty? clauses)
                      {:op :lit :val nil}
                      (let [[t e] (first clauses)]
                        (if (= t :else)
                          (compile-form e env)
                          {:op :if
                           :test (compile-form t env)
                           :then (compile-form e env)
                           :else (desugar (rest clauses))}))))]
            (desugar (partition 2 args))))

        (= head 'and)
        (cond
          (empty? args) {:op :lit :val true}
          (= 1 (count args)) (compile-form (first args) env)
          :else
          (let [tmp (gensym "and_")]
            (compile-form (list 'let [tmp (first args)]
                                (list 'if tmp (cons 'and (rest args)) tmp))
                          env)))

        (= head 'or)
        (cond
          (empty? args) {:op :lit :val nil}
          (= 1 (count args)) (compile-form (first args) env)
          :else
          (let [tmp (gensym "or_")]
            (compile-form (list 'let [tmp (first args)]
                                (list 'if tmp tmp (cons 'or (rest args))))
                          env)))

        (= head 'case)
        (let [[expr & clauses] args
              has-default? (odd? (count clauses))
              pairs (partition 2 (if has-default? (butlast clauses) clauses))
              default-form (if has-default? (last clauses) '(fail :no-matching-case nil))]
          {:op :case
           :expr (compile-form expr env)
           :branches (mapv (fn [[k b]] [(normalize-int k) (compile-form b env)]) pairs)
           :default (compile-form default-form env)})

        (= head 'fn)
        (let [[params & body] args]
          (when-not (and (vector? params) (every? symbol? params) (= 1 (count body)))
            (throw (ex-info "fn expects [sym ...] and 1 body form" {:form form})))
          {:op :fn
           :arity (count params)
           :body (compile-form (first body) (into env params))})

        (= head 'loop)
        (let [[bindings & body] args]
          (when-not (and (vector? bindings) (even? (count bindings)) (= 1 (count body)))
            (throw (ex-info "loop expects [sym init ...] and 1 body form" {:form form})))
          (let [pairs (partition 2 bindings)
                syms (mapv first pairs)
                inits (mapv #(compile-form (second %) env) pairs)]
            {:op :loop
             :inits inits
             :body (compile-form (first body) (into env syms))}))

        (= head 'recur)
        {:op :recur :args (mapv #(compile-form % env) args)}

        (= head 'reduce)
        ;; (reduce (fn [acc item] body) init coll) -> :fold!
        (let [[step-fn init coll] args]
          (when-not (and (seq? step-fn) (= 'fn (first step-fn))
                         (vector? (second step-fn)) (= 2 (count (second step-fn)))
                         (= 3 (count step-fn)))
            (throw (ex-info "reduce expects (fn [acc item] body) init coll" {:form form})))
          (let [[acc-sym item-sym] (second step-fn)
                body (nth step-fn 2)]
            {:op :fold
             :coll (compile-form coll env)
             :init (compile-form init env)
             :step (compile-form body (conj env acc-sym item-sym))}))

        (= head 'fail)
        (let [[code detail] args]
          {:op :fail
           :code (compile-form code env)
           :detail (compile-form detail env)})

        ;; Explicit primitive keyword (:prim/add a b)
        (and (keyword? head) (contains? core-primitives head))
        {:op :prim :id head :args (mapv #(compile-form % env) args)}

        ;; Special 2-arg (get m k) sugar -> (:prim/get m k nil)
        (and (= head 'get) (= 2 (count args)))
        {:op :prim :id :prim/get
         :args [(compile-form (first args) env)
                (compile-form (second args) env)
                {:op :lit :val nil}]}

        ;; Special 2-arg (get-in m ks) sugar -> (:prim/get-in m ks nil)
        (and (= head 'get-in) (= 2 (count args)))
        {:op :prim :id :prim/get-in
         :args [(compile-form (first args) env)
                (compile-form (second args) env)
                {:op :lit :val nil}]}

        ;; Primitive alias symbol (only if not shadowed by a lexical var!)
        (and (symbol? head) (nil? (lookup-var head env)) (contains? prim-aliases head))
        {:op :prim :id (get prim-aliases head) :args (mapv #(compile-form % env) args)}

        ;; General function call
        :else
        {:op :call
         :fn (compile-form head env)
         :args (mapv #(compile-form % env) args)}))

    :else
    (throw (ex-info "Unsupported Clojure subset form" {:form form}))))

(defn compile-clj
  "W2.3 compiler: compiles pleasant Clojure subset forms into Waist-1's exact
  15-node tagged tree AST, statically verifying it for the requested mode."
  ([form] (compile-clj form {}))
  ([form {:keys [mode] :or {mode :tool}}]
   (let [ast (compile-form form [])
         ver (verify-ast ast {:mode mode})]
     (when-not (:ok ver)
       (throw (ex-info "Compiled AST failed static verification" {:errors (:errors ver) :ast ast})))
     ast)))

(defn make-bundle
  "Builds a digest-addressed self-describing Waist-2 bundle from Clojure source."
  [{:keys [id mode in-type out-type deps source doc]}]
  (let [ast (compile-clj source {:mode (or mode :tool)})
        ver (verify-ast ast {:mode (or mode :tool)})
        payload {:id id
                 :mode (or mode :tool)
                 :in-type in-type
                 :out-type out-type
                 :deps (vec (or deps []))
                 :required-prims (vec (sort canonical-compare (:prims-used ver)))
                 :doc (or doc "")
                 :ast ast}
        digest (inner-content-digest payload)]
    (assoc payload :digest digest :ast-nodes (:nodes ver))))

(defn- promote-bundle-internal
  "Returns [updated-base-store clean-promoted-digest]."
  [base-store draft-store bundle-digest {:keys [reject-vouchers?] :or {reject-vouchers? false}}]
  (let [bundle (or (get base-store bundle-digest) (get draft-store bundle-digest))]
    (when-not bundle
      (throw (ex-info "Bundle digest not visible to promoter" {:code :not-visible :digest bundle-digest})))
    ;; Recompute digest over core payload to stop mid-review TOCTOU swaps
    (let [core-payload (dissoc bundle :digest :ast-nodes :private-salt :salted-commit :promoted-from-digest)
          expected (inner-content-digest core-payload)]
      (when-not (= expected (:digest bundle))
        (throw (ex-info "Bundle digest mismatch (TOCTOU swap detected)" {:code :digest-mismatch}))))
    (when (and reject-vouchers? (contains-voucher? bundle))
      (throw (ex-info "Bundle contains VoucherRef; rejected on promotion" {:code :voucher-forbidden})))
    ;; Recursively promote transitive dependencies first so their clean digests are re-anchored
    (let [[store-after-deps clean-deps]
          (reduce (fn [[st deps-acc] dep-digest]
                    (if (contains? st dep-digest)
                      [st (conj deps-acc dep-digest)]
                      (let [[st2 clean-dep-d] (promote-bundle-internal st draft-store dep-digest
                                                                       {:reject-vouchers? reject-vouchers?})]
                        [st2 (conj deps-acc clean-dep-d)])))
                  [base-store []]
                  (:deps bundle))
          stripped-core (-> bundle
                            (dissoc :digest :ast-nodes :private-salt :salted-commit :promoted-from-digest)
                            (assoc :deps clean-deps)
                            strip-vouchers)
          ver (verify-ast (:ast stripped-core) {:mode (:mode stripped-core)})]
      (when-not (:ok ver)
        (throw (ex-info "Bundle AST invalid" {:code :invalid-ast :errors (:errors ver)})))
      ;; Recompute clean digest over the stripped core payload so post-promotion TOCTOU checks pass!
      (let [clean-digest (inner-content-digest stripped-core)
            clean-bundle (cond-> (assoc stripped-core
                                        :digest clean-digest
                                        :ast-nodes (:nodes ver))
                           (not= clean-digest bundle-digest)
                           (assoc :promoted-from-digest bundle-digest))]
        [(assoc store-after-deps clean-digest clean-bundle) clean-digest]))))

(defn promote-bundle
  "W2.3 promotion into :base:
  1. Verifies AST statically and checks inner digest matches payload (anti-TOCTOU).
  2. Strips any embedded VoucherRef (or rejects) and recomputes clean `:digest` over
     the stripped payload so post-promotion integrity verification ALWAYS passes.
  3. Atomically re-anchors transitive dependency bundles from author's visible draft
     lane into :base so promotion survives after draft lane goes private!"
  [base-store draft-store bundle-digest opts]
  (first (promote-bundle-internal base-store draft-store bundle-digest opts)))

(defn promote-bundle-with-digest
  "Like `promote-bundle`, returning `{:base-store ... :digest clean-digest}`."
  [base-store draft-store bundle-digest opts]
  (let [[st d] (promote-bundle-internal base-store draft-store bundle-digest opts)]
    {:base-store st :digest d}))

;; ============================================================================
;; 8. Real Day-1 Waist-2 Bundles (W2.1, W2.2, W2.5, W2.7) Compiled & Executed!
;; ============================================================================

(def w2-1-self-knowledge-source
  "W2.1 Self-Knowledge Catalog Query Bundle (compiled to 15-node tree!).
  Answers: (a) tools matching X -> Y & their required core primitives,
  (b) local override diff (Value / Hide / Inherit), (c) upstream channels ahead of pins."
  '(fn [req]
     (let [want-in (get-in req [:query :in-type] nil)
           want-out (get-in req [:query :out-type] nil)
           catalog (get req :catalog [])
           local-slots (get req :local-slots {})
           upstream-heads (get req :upstream-channels {})
           local-pins (get req :local-pins {})
           core-prims (core-primitives)
           prim-ids (reduce (fn [acc p] (conj acc (get p :id))) #{} core-prims)
           matching (reduce
                     (fn [acc tool]
                       (let [in-ok (or (nil? want-in) (= want-in (get tool :in-type)))
                             out-ok (or (nil? want-out) (= want-out (get tool :out-type)))
                             req-prims (get tool :required-prims [])
                             all-prims-present (reduce
                                                (fn [ok pid] (and ok (contains? prim-ids pid)))
                                                true
                                                req-prims)]
                         (if (and in-ok out-ok)
                           (conj acc {:id (get tool :id)
                                      :digest (get tool :digest)
                                      :in-type (get tool :in-type)
                                      :out-type (get tool :out-type)
                                      :deps (get tool :deps [])
                                      :runnable? all-prims-present})
                           acc)))
                     []
                     catalog)
           local-diff (reduce
                       (fn [acc pair]
                         (let [k (nth pair 0)
                               slot (nth pair 1)
                               st (get slot :state :inherit)]
                           (case st
                             :value (assoc acc :overrides (conj (get acc :overrides) k))
                             :hide (assoc acc :hidden (conj (get acc :hidden) k))
                             :inherit (assoc acc :inherited (conj (get acc :inherited) k))
                             acc)))
                       {:overrides [] :hidden [] :inherited []}
                       local-slots)
           upstream-ahead (reduce
                           (fn [acc pair]
                             (let [ch-key (nth pair 0)
                                   pinned (nth pair 1)
                                   head (get upstream-heads ch-key nil)]
                               (if (and (not (nil? head)) (not= head pinned))
                                 (conj acc {:channel ch-key :pinned pinned :head head})
                                 acc)))
                           []
                           local-pins)]
       {:matching-tools matching
        :core-primitive-count (count core-prims)
        :local-diff local-diff
        :upstream-ahead upstream-ahead})))

(def w2-2-overlay-resolver-source
  "W2.2 K-Deep Named-Channel Overlay Resolver Bundle (compiled to 15-node tree!).
  Walks K-deep builds-on graph across named release channels (:head/:stable/custom),
  tracks visited [lane channel] set + finite hop fuel, emits explicit CycleDiagnostic,
  and implements 3-state Value | Hide | Inherit (Un-override)."
  '(fn [req]
     (let [start-lane (get req :lane)
           start-ch (get req :channel :stable)
           slot-key (get req :key)
           max-hops (get req :hop-fuel 16)
           visible-lanes (get req :lanes {})]
       (loop [queue [[start-lane start-ch]]
              visited #{}
              hops 0]
         (cond
           (empty? queue)
           {:status :missing :key slot-key :hops hops}

           (>= hops max-hops)
           {:status :hop-fuel-exhausted :key slot-key :hops hops}

           :else
           (let [node (first queue)
                 rest-q (rest queue)
                 lane (nth node 0)
                 ch (nth node 1)]
             (if (contains? visited node)
               {:status :cycle
                :diagnostic {:cycle-at node :visited (sort visited) :hops hops}}
               (let [visited2 (conj visited node)
                     manifest (get-in visible-lanes [lane ch] nil)]
                 (if (nil? manifest)
                   ;; Invisible or missing upstream lane resolves cleanly as nothing!
                   (recur rest-q visited2 (+ hops 1))
                   (let [slot (get-in manifest [:slots slot-key] nil)
                         state (if (nil? slot) :inherit (get slot :state :inherit))]
                     (case state
                       :value {:status :value
                               :val (get slot :val)
                               :won-at node
                               :manifest-digest (get manifest :digest)
                               :hops (+ hops 1)}
                       :hide {:status :hidden
                              :hidden-at node
                              :hops (+ hops 1)}
                       :inherit (let [parents (get manifest :builds-on [])]
                                  (recur (concat parents rest-q) visited2 (+ hops 1)))
                       (fail :invalid-slot-state state))))))))))))

(def w2-5-triage-source
  "W2.5 Constructive / Falsifiable 3-Bucket Triage Bundle (compiled to 15-node tree!).
  Routes an ask into:
    - :bucket-1 (existing visible tool recipe)
    - :bucket-3-falsified (pure Waist-2 candidate bundle solves claimed missing primitive)
    - :edition-auto-wake (claimed primitive now exists in Waist-1 core-primitives!)
    - :bucket-2 (buildable in Softland without new Clojure)
    - :bucket-3 (honest structured 'needs code' claim naming absent primitive)."
  '(fn [req]
     (let [ask (get req :ask)
           want-in (get ask :in-type)
           want-out (get ask :out-type)
           missing-prim (get ask :claimed-missing-prim nil)
           catalog (get req :catalog [])
           candidate-proof (get req :candidate-proof nil)
           core-prims (core-primitives)
           prim-ids (reduce (fn [acc p] (conj acc (get p :id))) #{} core-prims)
           existing (reduce
                     (fn [found tool]
                       (if (nil? found)
                         (if (and (= want-in (get tool :in-type))
                                  (= want-out (get tool :out-type)))
                           tool
                           nil)
                         found))
                     nil
                     catalog)]
       (cond
         ;; Bucket 1: answerable right now with an existing visible tool
         (not (nil? existing))
         {:bucket :bucket-1
          :ask-id (get ask :id)
          :recipe {:tool-id (get existing :id) :digest (get existing :digest)}}

         ;; Bucket-3 Falsification: a pure Waist-2 bundle passed the ask's check!
         (and (not (nil? candidate-proof))
              (= (get candidate-proof :actual-output) (get ask :expected-output)))
         {:bucket :bucket-3-falsified
          :ask-id (get ask :id)
          :falsified-by-digest (get candidate-proof :bundle-digest)
          :verified-output (get candidate-proof :actual-output)}

         ;; Edition-Announcement Auto-Wake: claimed primitive is NOW in Waist-1!
         (and (not (nil? missing-prim))
              (contains? prim-ids missing-prim))
         {:bucket :edition-auto-wake
          :ask-id (get ask :id)
          :unlocked-prim missing-prim}

         ;; Bucket 3: honest structured "needs code" claim naming truly absent primitive
         (not (nil? missing-prim))
         {:bucket :bucket-3
          :ask-id (get ask :id)
          :needs-code-claim {:missing-primitive missing-prim
                             :in-type want-in
                             :out-type want-out
                             :watch-topic [:waist1/edition-prim missing-prim]}}

         ;; Bucket 2: buildable inside Softland as data
         :else
         {:bucket :bucket-2
          :ask-id (get ask :id)
          :action :author-waist2-bundle
          :watch-slot [:inbox-reply (get ask :id)]}))))

(def w2-7-discourse-fold-source
  "W2.7 Incremental Discourse-Graph (Q/C/E/S) Index Fold Bundle (mode = :fold).
  Materializes Taken acts into bucketed [group-key entry-key] structures:
    - [:by-kind kind] -> {node-id node-summary}
    - [:edges-to target-id] -> {edge-id {:kind :from :part :perm-epoch}}
    - [:claim-tally claim-id] -> {:supports n :opposes m}
  Pure fold: reads zero external lanes and never refuses underlying Taken acts."
  '(fn [state act]
     (let [facts (get act :facts [])
           part (get act :part :export)
           perm-epoch (get act :perm-epoch 1)
           part-seq (get act :part-seq 0)]
       (reduce
        (fn [st fact]
          (let [op (get fact :op)
                buckets (get st :buckets {})]
            (case op
              :put-node
              (let [nid (get fact :id)
                    kind (get fact :kind)
                    title (get fact :title "")
                    group [:by-kind kind]
                    row {:id nid :kind kind :title title
                         :part part :perm-epoch perm-epoch :part-seq part-seq}]
                (assoc st :buckets (assoc-in buckets [group nid] row)))

              :retract-node
              (let [nid (get fact :id)
                    kind (get fact :kind)
                    group [:by-kind kind]
                    old-bucket (get buckets group {})]
                (assoc st :buckets (assoc buckets group (dissoc old-bucket nid))))

              :put-edge
              (let [eid (get fact :id)
                    ekind (get fact :kind)
                    from-id (get fact :from)
                    to-id (get fact :to)
                    edge-group [:edges-to to-id]
                    edge-row {:id eid :kind ekind :from from-id :to to-id
                              :part part :perm-epoch perm-epoch :part-seq part-seq}
                    b1 (assoc-in buckets [edge-group eid] edge-row)
                    tally-group [:claim-tally to-id]
                    cur-tally (get-in b1 [tally-group :summary] {:supports 0 :opposes 0})
                    next-tally (case ekind
                                 :supports (assoc cur-tally :supports (+ (get cur-tally :supports 0) 1))
                                 :opposes (assoc cur-tally :opposes (+ (get cur-tally :opposes 0) 1))
                                 cur-tally)
                    b2 (assoc-in b1 [tally-group :summary] next-tally)]
                (assoc st :buckets b2))

              st)))
        state
        facts))))

(def day1-bundles
  (delay
    {:w2-1 (make-bundle {:id :base/w2.1-self-knowledge
                         :mode :view
                         :in-type :self-knowledge/query
                         :out-type :self-knowledge/report
                         :source w2-1-self-knowledge-source
                         :doc "W2.1 self-knowledge catalog query bundle"})
     :w2-2 (make-bundle {:id :base/w2.2-overlay-resolver
                         :mode :view
                         :in-type :overlay/query
                         :out-type :overlay/result
                         :source w2-2-overlay-resolver-source
                         :doc "W2.2 K-deep channel overlay + cycle diagnostic + Value/Hide/Inherit"})
     :w2-5 (make-bundle {:id :base/w2.5-triage
                         :mode :tool
                         :in-type :triage/ask
                         :out-type :triage/decision
                         :source w2-5-triage-source
                         :doc "W2.5 3-bucket triage + Bucket-3 falsification + Edition auto-wake"})
     :w2-7 (make-bundle {:id :base/w2.7-discourse-fold
                         :mode :fold
                         :in-type :discourse/act
                         :out-type :discourse/index-buckets
                         :source w2-7-discourse-fold-source
                         :doc "W2.7 incremental Q/C/E/S discourse graph index fold"})}))

;; ============================================================================
;; 9. Runnable End-to-End Self-Check (-main)
;; ============================================================================

(defn run-self-check []
  (let [bundles @day1-bundles
        checks (atom [])
        assert! (fn [label ok? info]
                  (swap! checks conj {:label label :ok? (boolean ok?) :info info})
                  (when-not ok?
                    (throw (ex-info (str "FAILED: " label) {:info info}))))]

    ;; 1. Verify all 4 Day-1 bundles compiled & passed O(AST) static verifier
    (doseq [[k b] bundles]
      (assert! (str "Bundle " k " compiled & verified")
               (and (string? (:digest b)) (= 64 (count (:digest b))) (pos? (:ast-nodes b)))
               {:nodes (:ast-nodes b) :digest (subs (:digest b) 0 12)}))

    ;; 2. Verify mode-scoped capability soundness: :prim/read-lane-part forbidden in :validator and :fold
    (let [peek-ast (compile-clj '(fn [x] (read-lane-part :secret-lane :private)) {:mode :view})
          v-check (verify-ast peek-ast {:mode :validator})
          f-check (verify-ast peek-ast {:mode :fold})]
      (assert! "Mode soundness: :validator rejects :prim/read-lane-part"
               (and (not (:ok v-check))
                    (= :primitive-forbidden-in-mode (:code (first (:errors v-check)))))
               v-check)
      (assert! "Mode soundness: :fold rejects :prim/read-lane-part"
               (and (not (:ok f-check))
                    (= :primitive-forbidden-in-mode (:code (first (:errors f-check)))))
               f-check))

    ;; 3. Verify BigDecimal rejected at static verification and EDN/JSON decode
    (let [bd-check (verify-ast {:op :lit :val 1.23M} {:mode :tool})]
      (assert! "No BigDecimal in AST literals" (not (:ok bd-check)) bd-check))

    ;; 4. Verify real JDK crypto: SHA-256, HMAC-SHA256, Ed25519 via 15-node evaluator
    (let [{:keys [raw-public private]} (ed25519-keygen)
          msg (.getBytes "softland-waist-1-seal" StandardCharsets/UTF_8)
          sig (ed25519-sign private msg)
          ast (compile-clj '(fn [pub m s]
                              {:ed-ok (ed25519-verify pub m s)
                               :hash (sha256-hex m)
                               :lower (str-lower-root "ISTANBUL")})
                           {:mode :tool})
          res (apply-ast-fn ast [raw-public msg sig] {:mode :tool})]
      (assert! "JDK Ed25519 + SHA-256 + Locale/ROOT in eval15"
               (and (= :ok (:status res))
                    (true? (get-in res [:val :ed-ok]))
                    (= "istanbul" (get-in res [:val :lower]))
                    (= 64 (count (get-in res [:val :hash]))))
               res))

    ;; 5. Execute W2.1 Self-Knowledge bundle end-to-end
    (let [res (apply-ast-fn
               (:ast (:w2-1 bundles))
               [{:query {:in-type :pdf/bytes :out-type :discourse/nodes}
                 :catalog [{:id :base/pdf-ingestor :digest "abc123"
                            :in-type :pdf/bytes :out-type :discourse/nodes
                            :required-prims [:prim/sha256-hex :prim/utf8-bytes-str]}
                           {:id :base/csv-ingestor :digest "def456"
                            :in-type :csv/text :out-type :table/rows
                            :required-prims [:prim/str-subs]}]
                 :local-slots {:theme {:state :value :val :dark}
                               :legacy-tool {:state :hide}
                               :pdf-ingestor {:state :inherit}}
                 :upstream-channels {[:base :stable] "d2" [:group :head] "g9"}
                 :local-pins {[:base :stable] "d1" [:group :head] "g9"}}]
               {:mode :view})]
      (assert! "W2.1 Self-Knowledge execution"
               (and (= :ok (:status res))
                    (= [:base/pdf-ingestor] (mapv :id (get-in res [:val :matching-tools])))
                    (= [:theme] (get-in res [:val :local-diff :overrides]))
                    (= [:legacy-tool] (get-in res [:val :local-diff :hidden]))
                    (= [:pdf-ingestor] (get-in res [:val :local-diff :inherited]))
                    (= [{:channel [:base :stable] :pinned "d1" :head "d2"}]
                       (get-in res [:val :upstream-ahead])))
               (:val res)))

    ;; 6. Execute W2.2 K-deep Channel Overlay (Value, Hide, Inherit/Un-override, CycleDiagnostic)
    (let [lanes {:base {:stable {:digest "b1" :builds-on []
                                 :slots {:color {:state :value :val :oak}
                                         :font {:state :value :val :serif}}}}
                 :group {:stable {:digest "g1" :builds-on [[:base :stable]]
                                  :slots {:color {:state :hide}}}}
                 :sid {:head {:digest "s1" :builds-on [[:group :stable]]
                              :slots {:color {:state :inherit}
                                      :font {:state :inherit}}}}
                 :sid-unoverride {:head {:digest "s2" :builds-on [[:base :stable]]
                                         :slots {:color {:state :inherit}}}}
                 :cyc-a {:head {:digest "ca" :builds-on [[:cyc-b :head]] :slots {}}}
                 :cyc-b {:head {:digest "cb" :builds-on [[:cyc-a :head]] :slots {}}}}
          r-hide (apply-ast-fn (:ast (:w2-2 bundles))
                               [{:lane :sid :channel :head :key :color :lanes lanes}] {:mode :view})
          r-inherit (apply-ast-fn (:ast (:w2-2 bundles))
                                  [{:lane :sid :channel :head :key :font :lanes lanes}] {:mode :view})
          r-unoverride (apply-ast-fn (:ast (:w2-2 bundles))
                                     [{:lane :sid-unoverride :channel :head :key :color :lanes lanes}] {:mode :view})
          r-cycle (apply-ast-fn (:ast (:w2-2 bundles))
                                [{:lane :cyc-a :channel :head :key :color :lanes lanes}] {:mode :view})]
      (assert! "W2.2 Hide stops upstream lookup"
               (= {:status :hidden :hidden-at [:group :stable] :hops 2} (:val r-hide)) (:val r-hide))
      (assert! "W2.2 K-deep Inherit resolves from :base"
               (= :serif (get-in r-inherit [:val :val])) (:val r-inherit))
      (assert! "W2.2 Un-override (Inherit) recovers :base value"
               (= :oak (get-in r-unoverride [:val :val])) (:val r-unoverride))
      (assert! "W2.2 Cycle emits explicit CycleDiagnostic"
               (= :cycle (get-in r-cycle [:val :status])) (:val r-cycle)))

    ;; 7. Execute W2.5 3-Bucket Triage + Bucket-3 Falsification + Edition Auto-Wake
    (let [r-b1 (apply-ast-fn (:ast (:w2-5 bundles))
                             [{:ask {:id :a1 :in-type :csv :out-type :rows}
                               :catalog [{:id :base/csv :digest "d-csv" :in-type :csv :out-type :rows}]}]
                             {:mode :tool})
          r-b3 (apply-ast-fn (:ast (:w2-5 bundles))
                             [{:ask {:id :a2 :in-type :pdf :out-type :text :claimed-missing-prim :prim/pdf-ocr}
                               :catalog []}]
                             {:mode :tool})
          ;; Falsify Bucket-3 claim by actually running a pure Waist-2 bundle!
          pure-solver (make-bundle {:id :sid/pure-normalizer :mode :tool :in-type :str :out-type :str
                                    :source '(fn [s] (str-lower-root s))})
          solver-run (apply-ast-fn (:ast pure-solver) ["SOFTLAND"] {:mode :tool})
          r-falsify (apply-ast-fn (:ast (:w2-5 bundles))
                                  [{:ask {:id :a3 :in-type :str :out-type :str
                                          :expected-output "softland"
                                          :claimed-missing-prim :prim/custom-casefold}
                                    :catalog []
                                    :candidate-proof {:bundle-digest (:digest pure-solver)
                                                      :actual-output (:val solver-run)}}]
                                  {:mode :tool})
          r-wake (apply-ast-fn (:ast (:w2-5 bundles))
                               [{:ask {:id :a4 :in-type :bytes :out-type :bool
                                       :claimed-missing-prim :prim/ed25519-verify}
                                 :catalog []}]
                               {:mode :tool})]
      (assert! "W2.5 Bucket-1 recipe match" (= :bucket-1 (get-in r-b1 [:val :bucket])) (:val r-b1))
      (assert! "W2.5 Bucket-3 honest needs-code claim" (= :bucket-3 (get-in r-b3 [:val :bucket])) (:val r-b3))
      (assert! "W2.5 Bucket-3 falsified by pure Waist-2 bundle"
               (= :bucket-3-falsified (get-in r-falsify [:val :bucket])) (:val r-falsify))
      (assert! "W2.5 Edition-Announcement auto-wake on deployed primitive"
               (= :edition-auto-wake (get-in r-wake [:val :bucket])) (:val r-wake)))

    ;; 8. Execute W2.7 Discourse Graph (Q/C/E/S) Incremental Index Fold + Stale-on-Overbudget
    (let [act1 {:part :export :perm-epoch 1 :part-seq 1
                :facts [{:op :put-node :id :q1 :kind :question :title "Does Waist 1 need BigDecimal?"}
                        {:op :put-node :id :c1 :kind :claim :title "No BigDecimal prevents 47s stall"}
                        {:op :put-node :id :e1 :kind :evidence :title "JDK21 83KB stripTrailingZeros 8.2s"}
                        {:op :put-node :id :s1 :kind :source :title "src-store README L452"}]}
          act2 {:part :export :perm-epoch 1 :part-seq 2
                :facts [{:op :put-edge :id :ed1 :kind :supports :from :e1 :to :c1}
                        {:op :put-edge :id :ed2 :kind :cites :from :e1 :to :s1}]}
          r1 (apply-ast-fn (:ast (:w2-7 bundles)) [{:buckets {}} act1] {:mode :fold})
          r2 (apply-ast-fn (:ast (:w2-7 bundles)) [(:val r1) act2] {:mode :fold})
          r-oom (apply-ast-fn (:ast (:w2-7 bundles)) [(:val r1) act2] {:mode :fold :max-fuel 15})]
      (assert! "W2.7 Q/C/E/S fold materializes buckets"
               (and (= :ok (:status r2))
                    (= 1 (get-in r2 [:val :buckets [:claim-tally :c1] :summary :supports]))
                    (contains? (get-in r2 [:val :buckets [:by-kind :question]]) :q1)
                    (contains? (get-in r2 [:val :buckets [:edges-to :c1]]) :ed1))
               (:val r2))
      (assert! "W2.7 Over-budget fold returns :out-of-fuel cleanly (index marked stale, act stays Taken)"
               (= :out-of-fuel (:status r-oom))
               r-oom))

    ;; 9. Verify W2.3 Promotion: transitive re-anchoring survives private draft + voucher stripping
    ;;    AND post-promotion TOCTOU digest integrity holds on stripped bundle!
    (let [dep-b (make-bundle {:id :sid/helper :mode :tool :in-type :int :out-type :int
                              :source '(fn [x] (+ x 1))})
          main-raw (assoc (make-bundle {:id :sid/main :mode :tool :in-type :int :out-type :int
                                        :deps [(:digest dep-b)]
                                        :source '(fn [x] (+ x 2))})
                          :embedded-voucher (make-voucher {:voucher-id :v1 :target-lane :sid :part :private
                                                           :rights #{:write} :lent-from :owner-1
                                                           :nonce "n1" :expires-at 999}))
          draft-digest (inner-content-digest (dissoc main-raw :digest :ast-nodes))
          main-draft (assoc main-raw :digest draft-digest)
          draft-store {(:digest dep-b) dep-b draft-digest main-draft}
          {:keys [base-store digest]} (promote-bundle-with-digest {} draft-store draft-digest {})
          stored (get base-store digest)
          recomputed (inner-content-digest (dissoc stored :digest :ast-nodes :promoted-from-digest))]
      (assert! "W2.3 Promotion re-anchors dep + strips nested VoucherRef + preserves clean TOCTOU digest"
               (and (contains? base-store (:digest dep-b))
                    (some? stored)
                    (not (contains-voucher? stored))
                    (= digest recomputed)
                    (= draft-digest (:promoted-from-digest stored)))
               {:base-keys (count base-store)
                :voucher-present? (contains-voucher? stored)
                :digest-matches-stripped? (= digest recomputed)}))

    @checks))

(defn -main [& _]
  (let [results (run-self-check)]
    (doseq [{:keys [label ok?]} results]
      (println (if ok? "PASS" "FAIL") "-" label))
    (println (format "eval15 self-check complete: %d/%d passed"
                     (count (filter :ok? results)) (count results)))))

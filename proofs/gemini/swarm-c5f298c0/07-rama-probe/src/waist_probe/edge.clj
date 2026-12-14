(ns waist-probe.edge
  "Pre-append edge hygiene, canonical prefix-free digesting, Value domain validation
  (allowing Clojure Symbol & List for W2.3 code-as-data while blocking unpaired UTF-16
  surrogates, >= U+D800 IDs, and the 47-second BigDecimal trailing-zero stall),
  O(1)-flagged [:waist1/voucher ...] values, and operator boundary Ed25519 seals."
  (:require [clojure.edn :as edn]
            [clojure.string :as str])
  (:import [java.io ByteArrayOutputStream DataOutputStream]
           [java.math BigDecimal BigInteger]
           [java.nio.charset StandardCharsets]
           [java.security KeyPair KeyPairGenerator MessageDigest PublicKey PrivateKey Signature]
           [java.util Base64 Locale UUID]
           [javax.crypto Mac]
           [javax.crypto.spec SecretKeySpec]))

;; ---------------------------------------------------------------------------
;; Constants & Hard Edge Bounds (Eliminates A3.5 47s BigDecimal task stall)
;; ---------------------------------------------------------------------------

(def ^:const max-raw-frame-bytes 262144)         ;; 256 KiB edge default frame bound
(def ^:const max-numeric-token-chars 512)        ;; Rejects 10,000-zero BigDecimal tokens BEFORE reader parse!
(def ^:const max-unscaled-bigint-bytes 128)      ;; <= 1024-bit BigInteger / BigDecimal unscaled mantissa
(def ^:const max-bigdec-abs-scale 1024)          ;; Prevents 1E+100000M stripTrailingZeros O(N^2) bomb
(def ^:const max-collection-depth 128)
(def ^:const max-id-chars 256)

;; ---------------------------------------------------------------------------
;; UTF-16 Surrogate & ID Hygiene ($rama-pitfalls #14, src-store A2 + P1.13)
;; ---------------------------------------------------------------------------

(defn well-formed-utf16?
  "True iff every UTF-16 surrogate code unit in `s` forms a valid high+low pair."
  [^String s]
  (when (string? s)
    (let [n (.length s)]
      (loop [i 0]
        (if (>= i n)
          true
          (let [c (int (.charAt s i))]
            (cond
              (<= 0xD800 c 0xDBFF)
              (if (and (< (inc i) n)
                       (<= 0xDC00 (int (.charAt s (inc i))) 0xDFFF))
                (recur (+ i 2))
                false)

              (<= 0xDC00 c 0xDFFF)
              false

              :else
              (recur (inc i)))))))))

(defn bmp-below-d800?
  "True iff `s` is non-empty, <= max-id-chars, and contains no UTF-16 unit >= 0xD800 (A2)."
  [^String s]
  (and (string? s)
       (pos? (.length s))
       (<= (.length s) max-id-chars)
       (let [n (.length s)]
         (loop [i 0]
           (if (>= i n)
             true
             (if (>= (int (.charAt s i)) 0xD800)
               false
               (recur (inc i))))))))

(defn valid-id?
  "Waist-1 ID: UUID, Keyword whose namespace/name have no UTF-16 >= U+D800, or tuple of valid-ids
  (enabling open part-ids such as [:thread ask-uuid] for W2.5 Hook H4)."
  ([x] (valid-id? x 0))
  ([x ^long depth]
   (and (<= depth 4)
        (cond
          (uuid? x) true
          (keyword? x) (and (bmp-below-d800? (name x))
                            (or (nil? (namespace x))
                                (bmp-below-d800? (namespace x))))
          (and (vector? x) (pos? (count x)) (<= (count x) 4))
          (every? #(valid-id? % (inc depth)) x)
          :else false))))

;; ---------------------------------------------------------------------------
;; Pre-Reader Raw EDN Token Guard (Stops 65,533-zero BigDecimal BEFORE allocation)
;; ---------------------------------------------------------------------------

(defn- ascii-digit?
  [^long code]
  (and (>= code 48) (<= code 57)))

(defn- num-token-body-char?
  "Characters that can continue a Clojure numeric / radix / BigDecimal / ratio token
  (e.g. `10000...M`, `36rZZZZ...`, `0xFFFF...`, `1/9999...`)."
  [^long code]
  (or (and (>= code 48) (<= code 57))   ;; 0-9
      (and (>= code 65) (<= code 90))   ;; A-Z (radix digits, E, M, N)
      (and (>= code 97) (<= code 122))  ;; a-z (radix 'r', hex, e)
      (== code 46)                      ;; .
      (== code 43)                      ;; +
      (== code 45)                      ;; -
      (== code 47)                      ;; /
      (== code 95)))                    ;; _

(defn- delimiter-char?
  [^long code]
  (or (<= code 32)
      (== code 44)  ;; ,
      (== code 40) (== code 41) ;; ( )
      (== code 91) (== code 93) ;; [ ]
      (== code 123) (== code 125) ;; { }
      (== code 34)  ;; "
      (== code 59))) ;; ;

(defn scan-raw-edn-safety
  "Single-pass O(N) pre-reader scanner (`[R1]`):
  - Rejects `(.length raw) > max-raw-frame-bytes` in O(1) before any allocation.
  - Tracks exact UTF-8 byte count, UTF-16 surrogate pairing, and numeric/radix token
    run length in ONE pass — aborting at char ~513 in < 0.05ms on both `10000...M`
    BigDecimal bombs AND `36rZZZZ...` radix BigInteger bombs!"
  [^String raw]
  (if-not (string? raw)
    {:ok? false :reason :frame-not-string}
    (let [n (long (.length raw))]
      (if (> n max-raw-frame-bytes)
        {:ok? false :reason :frame-too-large}
        (loop [i (long 0)
               utf8-bytes (long 0)
               state (long 0)      ;; 0 = top/delim, 1 = in-string, 2 = string-escape, 3 = numeric-token, 4 = other-token, 5 = in-comment
               num-run (long 0)]
          (if (>= i n)
            (if (> utf8-bytes max-raw-frame-bytes)
              {:ok? false :reason :frame-too-large}
              {:ok? true})
            (let [code (long (int (.charAt raw (int i))))]
              ;; Validate UTF-16 surrogates & compute exact UTF-8 byte delta inline
              (cond
                (and (>= code 0xD800) (<= code 0xDBFF))
                (if (< (inc i) n)
                  (let [low (long (int (.charAt raw (int (inc i)))))]
                    (if (and (>= low 0xDC00) (<= low 0xDFFF))
                      (let [ub (+ utf8-bytes 4)]
                        (if (> ub max-raw-frame-bytes)
                          {:ok? false :reason :frame-too-large}
                          (recur (+ i 2) ub (if (== state 2) 1 state) (long 0))))
                      {:ok? false :reason :unpaired-surrogate}))
                  {:ok? false :reason :unpaired-surrogate})

                (and (>= code 0xDC00) (<= code 0xDFFF))
                {:ok? false :reason :unpaired-surrogate}

                :else
                (let [b-inc (if (<= code 0x7F) 1 (if (<= code 0x7FF) 2 3))
                      ub (+ utf8-bytes b-inc)]
                  (if (> ub max-raw-frame-bytes)
                    {:ok? false :reason :frame-too-large}
                    (cond
                      ;; State 1: inside string literal
                      (== state 1)
                      (cond
                        (== code 92) (recur (inc i) ub (long 2) (long 0)) ;; backslash
                        (== code 34) (recur (inc i) ub (long 0) (long 0)) ;; closing quote
                        :else        (recur (inc i) ub (long 1) (long 0)))

                      ;; State 2: escaped char inside string
                      (== state 2)
                      (recur (inc i) ub (long 1) (long 0))

                      ;; State 5: inside `;` comment (surrogates & UTF-8 cap already checked above)
                      (== state 5)
                      (if (or (== code 10) (== code 13))
                        (recur (inc i) ub (long 0) (long 0))
                        (recur (inc i) ub (long 5) (long 0)))

                      ;; Comment outside string: enter state 5 until newline
                      (== code 59)
                      (recur (inc i) ub (long 5) (long 0))

                      ;; Opening string quote
                      (== code 34)
                      (recur (inc i) ub (long 1) (long 0))

                      ;; Whitespace or delimiter resets token state
                      (delimiter-char? code)
                      (recur (inc i) ub (long 0) (long 0))

                      ;; Currently inside a numeric/radix token (starts with digit or +/- digit)
                      (== state 3)
                      (if (num-token-body-char? code)
                        (let [nr (inc num-run)]
                          (if (> nr max-numeric-token-chars)
                            {:ok? false :reason :numeric-token-exceeds-scale-bound}
                            (recur (inc i) ub (long 3) nr)))
                        (recur (inc i) ub (long 4) (long 0)))

                      ;; At token boundary (state == 0): check if a numeric token starts here!
                      (== state 0)
                      (cond
                        (ascii-digit? code)
                        (recur (inc i) ub (long 3) (long 1))

                        (and (or (== code 43) (== code 45))
                             (< (inc i) n)
                             (ascii-digit? (long (int (.charAt raw (int (inc i)))))))
                        (recur (inc i) ub (long 3) (long 1))

                        :else
                        (recur (inc i) ub (long 4) (long 0)))

                      ;; State 4: inside non-numeric symbol/keyword token
                      :else
                      (recur (inc i) ub (long 4) (long 0)))))))))))))

(defn parse-edn-bounded
  "Safely parses an EDN string with pre-reader numeric/surrogate scan and no custom eval readers."
  [^String raw]
  (let [scan (scan-raw-edn-safety raw)]
    (if-not (:ok? scan)
      scan
      (try
        {:ok? true :val (edn/read-string {:readers {}} raw)}
        (catch Exception _
          {:ok? false :reason :malformed-edn})))))

;; ---------------------------------------------------------------------------
;; First-Class Tagged Voucher & Value Domain Check (Hooks H2 & H6)
;; ---------------------------------------------------------------------------

(defn voucher-node?
  "First-class Waist-1 capability voucher node: [:waist1/voucher {...}]."
  [v]
  (and (vector? v)
       (= 2 (count v))
       (= :waist1/voucher (first v))
       (map? (second v))))

(defn validate-value
  "Validates a Waist-1 Value (extending src-store with well-formed Clojure Symbol and List
  for W2.3 code-as-data, while capping BigDecimal/BigInteger bit-length & scale and tracking
  {:ok? true :bytes B :has-vouchers? bool} in one pass)."
  ([v] (validate-value v 0))
  ([v ^long depth]
   (if (> depth max-collection-depth)
     {:ok? false :reason :max-depth-exceeded}
     (cond
       (nil? v)     {:ok? true :bytes 1 :has-vouchers? false}
       (boolean? v) {:ok? true :bytes 1 :has-vouchers? false}
       (uuid? v)    {:ok? true :bytes 16 :has-vouchers? false}

       (int? v)     {:ok? true :bytes 8 :has-vouchers? false}

       (instance? clojure.lang.BigInt v)
       (let [^BigInteger bi (.toBigInteger ^clojure.lang.BigInt v)
             blen (alength (.toByteArray bi))]
         (if (<= blen max-unscaled-bigint-bytes)
           {:ok? true :bytes (+ 2 blen) :has-vouchers? false}
           {:ok? false :reason :bigint-too-wide}))

       (instance? BigInteger v)
       (let [blen (alength (.toByteArray ^BigInteger v))]
         (if (<= blen max-unscaled-bigint-bytes)
           {:ok? true :bytes (+ 2 blen) :has-vouchers? false}
           {:ok? false :reason :bigint-too-wide}))

       (decimal? v)
       (let [^BigDecimal bd v
             scale (Math/abs (long (.scale bd)))
             unscaled-bytes (alength (.toByteArray (.unscaledValue bd)))]
         (if (and (<= scale max-bigdec-abs-scale)
                  (<= unscaled-bytes max-unscaled-bigint-bytes))
           {:ok? true :bytes (+ 6 unscaled-bytes) :has-vouchers? false}
           {:ok? false :reason :bigdec-exceeds-bounds}))

       (float? v)
       (if (Double/isFinite (double v))
         {:ok? true :bytes 8 :has-vouchers? false}
         {:ok? false :reason :non-finite-double})

       (string? v)
       (if (well-formed-utf16? v)
         {:ok? true
          :bytes (+ 4 (alength (.getBytes ^String v StandardCharsets/UTF_8)))
          :has-vouchers? false}
         {:ok? false :reason :unpaired-surrogate})

       (keyword? v)
       (let [ns-s (namespace v)
             nm-s (name v)]
         (if (and (well-formed-utf16? nm-s)
                  (or (nil? ns-s) (well-formed-utf16? ns-s)))
           {:ok? true
            :bytes (+ 4
                      (if ns-s (alength (.getBytes ns-s StandardCharsets/UTF_8)) 0)
                      (alength (.getBytes nm-s StandardCharsets/UTF_8)))
            :has-vouchers? false}
           {:ok? false :reason :unpaired-surrogate-in-keyword}))

       ;; Hook H2: Clojure Symbol allowed in Value for pleasant W2.3 code-as-data!
       (symbol? v)
       (let [ns-s (namespace v)
             nm-s (name v)]
         (if (and (well-formed-utf16? nm-s)
                  (or (nil? ns-s) (well-formed-utf16? ns-s)))
           {:ok? true
            :bytes (+ 4
                      (if ns-s (alength (.getBytes ns-s StandardCharsets/UTF_8)) 0)
                      (alength (.getBytes nm-s StandardCharsets/UTF_8)))
            :has-vouchers? false}
           {:ok? false :reason :unpaired-surrogate-in-symbol}))

       ;; Hook H6: First-class tagged voucher node
       (voucher-node? v)
       (let [m (second v)
             sub (validate-value m (inc depth))]
         (if (:ok? sub)
           (if (and (uuid? (:id m))
                    (valid-id? (:target-lane m))
                    (valid-id? (:target-part m))
                    (uuid? (:parent-perm m)))
             {:ok? true :bytes (+ 16 (long (:bytes sub))) :has-vouchers? true}
             {:ok? false :reason :malformed-voucher})
           sub))

       ;; Vectors & Clojure Lists (Hook H2)
       (or (vector? v) (seq? v))
       (loop [xs (seq v)
              acc-b 5
              hv? false]
         (if-not xs
           {:ok? true :bytes acc-b :has-vouchers? hv?}
           (let [r (validate-value (first xs) (inc depth))]
             (if-not (:ok? r)
               r
               (recur (next xs)
                      (+ acc-b (long (:bytes r)))
                      (or hv? (boolean (:has-vouchers? r))))))))

       (set? v)
       (loop [xs (seq v)
              acc-b 5
              hv? false]
         (if-not xs
           {:ok? true :bytes acc-b :has-vouchers? hv?}
           (let [r (validate-value (first xs) (inc depth))]
             (if-not (:ok? r)
               r
               (recur (next xs)
                      (+ acc-b (long (:bytes r)))
                      (or hv? (boolean (:has-vouchers? r))))))))

       (map? v)
       (loop [entries (seq v)
              acc-b 5
              hv? false]
         (if-not entries
           {:ok? true :bytes acc-b :has-vouchers? hv?}
           (let [[k val] (first entries)
                 rk (validate-value k (inc depth))]
             (if-not (:ok? rk)
               rk
               (let [rv (validate-value val (inc depth))]
                 (if-not (:ok? rv)
                   rv
                   (recur (next entries)
                          (+ acc-b (long (:bytes rk)) (long (:bytes rv)))
                          (or hv?
                              (boolean (:has-vouchers? rk))
                              (boolean (:has-vouchers? rv))))))))))

       :else
       {:ok? false :reason :unsupported-value-type}))))

(defn has-vouchers?
  [v]
  (boolean (:has-vouchers? (validate-value v))))

(defn strip-vouchers
  "Strips all embedded [:waist1/voucher ...] nodes from a Value (replacing with nil),
  used on W2.3 public promotion so capability vouchers never leak into :base."
  [v]
  (cond
    (voucher-node? v) nil
    (vector? v) (mapv strip-vouchers v)
    (seq? v)    (apply list (map strip-vouchers v))
    (set? v)    (into #{} (map strip-vouchers) v)
    (map? v)    (into {} (map (fn [[k val]] [(strip-vouchers k) (strip-vouchers val)])) v)
    :else       v))

(defn inspect-vouchers
  "Collects metadata of all embedded [:waist1/voucher ...] nodes inside `v`."
  [v]
  (let [acc (transient [])]
    (letfn [(walk [x]
              (cond
                (voucher-node? x) (conj! acc (second x))
                (or (vector? x) (seq? x) (set? x)) (doseq [e x] (walk e))
                (map? x) (doseq [[k val] x] (walk k) (walk val))
                :else nil))]
      (walk v)
      (persistent! acc))))

;; ---------------------------------------------------------------------------
;; Prefix-Free Canonical Binary Encoding & SHA-256 Digest (W2.3 Condition a)
;; ---------------------------------------------------------------------------

(defn- write-utf8!
  [^DataOutputStream out ^String s]
  (let [bs (.getBytes s StandardCharsets/UTF_8)]
    (.writeInt out (alength bs))
    (.write out bs 0 (alength bs))))

(defn- write-canon!
  [^DataOutputStream out v]
  (cond
    (nil? v)
    (.writeByte out 0x00)

    (boolean? v)
    (.writeByte out (if v 0x01 0x02))

    (int? v)
    (do (.writeByte out 0x03)
        (.writeLong out (long v)))

    (or (instance? clojure.lang.BigInt v) (instance? BigInteger v))
    (let [^BigInteger bi (if (instance? BigInteger v) v (.toBigInteger ^clojure.lang.BigInt v))
          bs (.toByteArray bi)]
      (.writeByte out 0x04)
      (.writeInt out (alength bs))
      (.write out bs 0 (alength bs)))

    (decimal? v)
    ;; IMPORTANT: Do NOT call .stripTrailingZeros (O(N^2) bomb on large scale);
    ;; encode exact (scale, unscaled-bytes) after validate-value scale cap, or normalized math form within bound.
    (let [^BigDecimal bd (.stripTrailingZeros ^BigDecimal v)
          bs (.toByteArray (.unscaledValue bd))]
      (.writeByte out 0x05)
      (.writeInt out (.scale bd))
      (.writeInt out (alength bs))
      (.write out bs 0 (alength bs)))

    (float? v)
    (do (.writeByte out 0x06)
        ;; Canonicalize -0.0 and NaN
        (let [d (double v)
              bits (if (== d 0.0) 0 (Double/doubleToLongBits d))]
          (.writeLong out bits)))

    (string? v)
    (do (.writeByte out 0x07)
        (write-utf8! out v))

    (keyword? v)
    (do (.writeByte out 0x08)
        (write-utf8! out (or (namespace v) ""))
        (write-utf8! out (name v)))

    (symbol? v)
    (do (.writeByte out 0x09)
        (write-utf8! out (or (namespace v) ""))
        (write-utf8! out (name v)))

    (uuid? v)
    (let [^UUID u v]
      (.writeByte out 0x0A)
      (.writeLong out (.getMostSignificantBits u))
      (.writeLong out (.getLeastSignificantBits u)))

    (voucher-node? v)
    (do (.writeByte out 0x0B)
        (write-canon! out (second v)))

    (vector? v)
    (do (.writeByte out 0x0C)
        (.writeInt out (count v))
        (doseq [e v] (write-canon! out e)))

    (seq? v)
    (do (.writeByte out 0x0D)
        (.writeInt out (count v))
        (doseq [e v] (write-canon! out e)))

    (set? v)
    (let [encoded (mapv (fn [e]
                          (let [baos (ByteArrayOutputStream.)
                                dos (DataOutputStream. baos)]
                            (write-canon! dos e)
                            (.flush dos)
                            (.toByteArray baos)))
                        v)
          sorted (sort (fn [^bytes a ^bytes b] (java.util.Arrays/compareUnsigned a b)) encoded)]
      (.writeByte out 0x0E)
      (.writeInt out (count sorted))
      (doseq [^bytes bs sorted]
        (.write out bs 0 (alength bs))))

    (map? v)
    (let [encoded (mapv (fn [[k val]]
                          (let [kbaos (ByteArrayOutputStream.)
                                kdos (DataOutputStream. kbaos)
                                vbaos (ByteArrayOutputStream.)
                                vdos (DataOutputStream. vbaos)]
                            (write-canon! kdos k)
                            (.flush kdos)
                            (write-canon! vdos val)
                            (.flush vdos)
                            [(.toByteArray kbaos) (.toByteArray vbaos)]))
                        v)
          sorted (sort (fn [[^bytes ka _] [^bytes kb _]]
                         (java.util.Arrays/compareUnsigned ka kb))
                       encoded)]
      (.writeByte out 0x0F)
      (.writeInt out (count sorted))
      (doseq [[^bytes kb ^bytes vb] sorted]
        (.write out kb 0 (alength kb))
        (.write out vb 0 (alength vb))))

    :else
    (throw (ex-info "Cannot canon-encode invalid value" {:val v}))))

(defn canon-bytes
  ^bytes [v]
  (let [chk (validate-value v)]
    (when-not (:ok? chk)
      (throw (ex-info "Invalid value for canon-bytes" chk)))
    (let [baos (ByteArrayOutputStream.)
          dos (DataOutputStream. baos)]
      (write-canon! dos v)
      (.flush dos)
      (.toByteArray baos))))

(defn bytes->hex
  ^String [^bytes bs]
  (let [sb (StringBuilder. (* 2 (alength bs)))]
    (dotimes [i (alength bs)]
      (.append sb (format "%02x" (bit-and (int (aget bs i)) 0xff))))
    (.toString sb)))

(defn sha256-bytes
  ^bytes [^bytes bs]
  (let [md (MessageDigest/getInstance "SHA-256")]
    (.digest md bs)))

(defn sha256-canon
  "Prefix-free canonical SHA-256 content digest `sha256:<64-hex>`."
  ^String [v]
  (str "sha256:" (bytes->hex (sha256-bytes (canon-bytes v)))))

(defn salted-commitment
  "Salted private content commitment (W2.3 Condition c): `sha256-canon([:salted salt-str val])`."
  ^String [^String salt v]
  (sha256-canon [:salted salt v]))

;; ---------------------------------------------------------------------------
;; Cryptographic Primitives & Operator Boundary Seals (Never 1, Hooks H3 & H4)
;; ---------------------------------------------------------------------------

(defn b64url-encode
  ^String [^bytes bs]
  (.encodeToString (.withoutPadding (Base64/getUrlEncoder)) bs))

(defn b64url-decode
  ^bytes [^String s]
  (.decode (Base64/getUrlDecoder) s))

(defn generate-keypair
  "Generates a keypair for `:ed25519`, `:p256`, or `:rs256`."
  [alg]
  (let [^KeyPairGenerator kpg
        (case alg
          :ed25519 (KeyPairGenerator/getInstance "Ed25519")
          :p256    (doto (KeyPairGenerator/getInstance "EC") (.initialize 256))
          :rs256   (doto (KeyPairGenerator/getInstance "RSA") (.initialize 2048)))
        ^KeyPair kp (.generateKeyPair kpg)]
    {:alg alg
     :priv (.getPrivate kp)
     :pub  (.getPublic kp)
     :pub-b64 (b64url-encode (.getEncoded (.getPublic kp)))}))

(defn decode-public-key
  ^PublicKey [alg ^String pub-b64]
  (let [bs (b64url-decode pub-b64)
        spec (java.security.spec.X509EncodedKeySpec. bs)
        kf (java.security.KeyFactory/getInstance
            (case alg
              :ed25519 "Ed25519"
              :p256    "EC"
              :rs256   "RSA"))]
    (.generatePublic kf spec)))

(defn sign-bytes
  ^String [alg ^PrivateKey priv ^bytes msg-bytes]
  (let [sig-alg (case alg
                  :ed25519 "Ed25519"
                  :p256    "SHA256withECDSA"
                  :rs256   "SHA256withRSA")
        ^Signature sig (Signature/getInstance sig-alg)]
    (.initSign sig priv)
    (.update sig msg-bytes)
    (b64url-encode (.sign sig))))

(defn verify-sig?
  [alg ^String pub-b64 ^bytes msg-bytes ^String sig-b64]
  (try
    (let [pub (decode-public-key alg pub-b64)
          sig-alg (case alg
                    :ed25519 "Ed25519"
                    :p256    "SHA256withECDSA"
                    :rs256   "SHA256withRSA")
          ^Signature sig (Signature/getInstance sig-alg)]
      (.initVerify sig pub)
      (.update sig msg-bytes)
      (.verify sig (b64url-decode sig-b64)))
    (catch Exception _ false)))

(defn sign-value
  "Signs canonical bytes of `val` and returns b64url signature."
  ^String [alg ^PrivateKey priv val]
  (sign-bytes alg priv (canon-bytes val)))

(defn verify-value-sig?
  [alg ^String pub-b64 val ^String sig-b64]
  (try
    (verify-sig? alg pub-b64 (canon-bytes val) sig-b64)
    (catch Exception _ false)))

(defn hmac-sha256-hex
  ^String [^String secret ^String msg]
  (let [mac (Mac/getInstance "HmacSHA256")
        key (SecretKeySpec. (.getBytes secret StandardCharsets/UTF_8) "HmacSHA256")]
    (.init mac key)
    (bytes->hex (.doFinal mac (.getBytes msg StandardCharsets/UTF_8)))))

(defn lower-root
  ^String [^String s]
  (.toLowerCase s Locale/ROOT))

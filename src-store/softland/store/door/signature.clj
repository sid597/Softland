(ns softland.store.door.signature
  "The check of a signature, as fixed code (laws 32, 33; Q10). Pure code.

  Where signatures are on, her signature rides beside her act and says
  which key: `{:key <key id> :bytes <hex>}`. It signs law 54's digest of the
  act (`softland.store.door.digest/digest`), the 32 bytes. The scheme is a
  value of the key, `{:scheme :ed25519 :public <hex>}` (a key of a person's
  record, `softland.store.act`), and not of the signature, so a later
  edition adds a scheme and every kept signature stays checkable.

  Edition 1 knows one scheme, Ed25519 (RFC 8032), which the JDK has: a
  public key of 32 bytes and a signature of 64. That it is the one scheme
  is a session's line, Sid's to stop (`R4/shapes.md`, line 10).

  The door does not call it. The gate does, with the key that the base
  holds at the point the act is judged at, never on a door's word
  (law 32). Several keys are one voice (law 33): which key signed is the
  signature's `:key`, and the gate finds that key in her record."
  (:import [java.security KeyFactory PublicKey Signature]
           [java.security.spec X509EncodedKeySpec]
           [java.util Arrays HexFormat]))

(def schemes
  "The schemes that edition 1 knows, each with the bytes of its public key
  and of its signature."
  {:ed25519 {:public-bytes 32 :signature-bytes 64}})

(def ^:private x509-head
  "What the JDK writes before the 32 bytes of an Ed25519 public key in its
  X.509 form: the algorithm's id, 1.3.101.112 (RFC 8410)."
  (.parseHex (HexFormat/of) "302a300506032b6570032100"))

(defn- bytes-of
  "The bytes of a lower-case hex text of the length given, or nil."
  [x n]
  (when (and (string? x) (= (* 2 (long n)) (count x)) (re-matches #"[0-9a-f]*" x))
    (.parseHex (HexFormat/of) ^String x)))

(def ^:private small-order-ys
  "The y of each point of Ed25519 of small order, 32 bytes little-endian
  with the sign bit clear: 0, 1, the prime p less one, the two y of the
  points of order 8, and p and p + 1, which name 0 and 1 past the prime
  (libsodium's list, `has_small_order`). The eight points of small order
  have these y and no others.

  Why. With a public key of small order, a signature can be made without
  the private key: for the key 01 and 31 zero bytes, the identity, the key's
  own 32 bytes and 32 zero bytes are a signature that holds for every
  digest, and the JDK takes the key (B7 of `R4/night/act-door-review.md`). No key that a
  key generator makes is of small order."
  (mapv #(.parseHex (HexFormat/of) ^String %)
        ["0000000000000000000000000000000000000000000000000000000000000000"
         "0100000000000000000000000000000000000000000000000000000000000000"
         "ecffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f"
         "26e8958fc2b227b045c3f489f2ef98f0d5dfac05d3c63339b13802886d53fc05"
         "c7176a703d4dd84fba3c0b760d10670f2a2053fa2c39ccc64ec7fd7792ac037a"
         "edffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f"
         "eeffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f"]))

(defn- small-order?
  "True for the 32 bytes of an Ed25519 public key whose y, with the sign bit
  left out, is one of `small-order-ys`."
  [^bytes public]
  (let [y (Arrays/copyOf public 32)]
    (aset-byte y 31 (unchecked-byte (bit-and 0x7f (aget y 31))))
    (boolean (some #(Arrays/equals y ^bytes %) small-order-ys))))

(defn ed25519-public-key?
  "True for a lower-case hex text of 32 bytes that is no public key of small
  order: the form of an Ed25519 key's `:public`
  (`softland.store.act`, `:key-hex`). It does not decode the point, so a
  text of 32 bytes that names no point of the curve is taken: no signature
  holds for such a key. It never throws."
  [x]
  (boolean (when-let [b (try (bytes-of x 32) (catch Throwable _ nil))]
             (not (small-order? b)))))

(defn- ed25519-key
  ^PublicKey [^bytes public]
  (.generatePublic (KeyFactory/getInstance "Ed25519")
                   (X509EncodedKeySpec. (let [out (Arrays/copyOf ^bytes x509-head (+ 12 32))]
                                          (System/arraycopy public 0 out 12 32)
                                          out))))

(defn fault
  "nil when `signature` is a signature over `digest` by `key`; or the word of
  what is wrong: `:scheme-not-known` for a key of a scheme that edition 1
  does not know, `:key-malformed` for a public key that is not one of its
  scheme or is of small order (`ed25519-public-key?`),
  `:signature-does-not-hold` for any other key, any other digest or bytes
  that are no signature.

  `key` is the key's payload, `{:scheme :public}`. `digest` is law 54's, 32
  bytes. `signature` is her signature, `{:key :bytes}`; its `:key` is the
  caller's to match with the key it gives. It never throws."
  [key digest signature]
  (try
    (let [{:keys [scheme public]} key
          sizes (get schemes scheme)]
      (cond
        (nil? sizes) :scheme-not-known
        :else
        (let [public-bytes (bytes-of public (:public-bytes sizes))
              signature-bytes (bytes-of (:bytes signature) (:signature-bytes sizes))]
          (cond
            (or (nil? public-bytes) (small-order? public-bytes)) :key-malformed
            (not (and (bytes? digest) (= 32 (alength ^bytes digest)) signature-bytes))
            :signature-does-not-hold
            :else
            (let [verifier (doto (Signature/getInstance "Ed25519")
                             (.initVerify (ed25519-key public-bytes))
                             (.update ^bytes digest))]
              (when-not (.verify verifier ^bytes signature-bytes)
                :signature-does-not-hold))))))
    (catch Throwable _ :signature-does-not-hold)))

(defn public-hex
  "The 32 bytes of an Ed25519 public key of the JDK as hex, the form that a
  key's `:public` holds; nil for any other key. For her tool, when it
  records a key."
  [^PublicKey k]
  (try
    (let [encoded (.getEncoded k)]
      (when (and (contains? #{"Ed25519" "EdDSA"} (.getAlgorithm k)) (= 44 (alength encoded))
                 (Arrays/equals (Arrays/copyOf encoded 12) ^bytes x509-head))
        (.formatHex (HexFormat/of) (Arrays/copyOfRange encoded 12 44))))
    (catch Throwable _ nil)))

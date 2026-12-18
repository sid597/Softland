(ns softland.runtime.first-acts
  "The base's first acts, which its first owner sends herself at deploy
  (road (b): Sid, sitting 3, answer B; laws 16, 23, 31, 56), and the keys
  she signs them with. Pure code but for the file of her keys.

  Five acts, in the order she sends them, each in the base and each sent
  with the sign-in outcome `{:who her :verifier :deploy :at point}`, which
  the gate takes only from her and only until the base's policy has ever
  held a sign-in way:

    1. her first key, in her own record, unsigned: nobody holds a key of
       hers before it;
    2. her spare key, in her own record, signed with the first, so that
       she starts with a live key beside the one she signs with;
    3. her seat: her ownership of the base and its first owner state, one
       seat of weight 1, T 1, with signatures on, signed;
    4. her voice for the act that adds the first sign-in way, signed;
    5. that act, on the policy, standing on the owner state and her voice,
       signed: one piece of the policy, `:sign-in-way`, whose value is the
       way's word, the word by which the runtime finds the way's id among
       the base's live ways when it stamps a sign-in.

  Each act's pick is made from her person id and the step's name, and an
  Ed25519 signature is the same for the same key and text, so the same
  person and the same keys make the same five acts: a run that was cut off
  sends them again, and the store takes each once.

  Her keys. The active key's private half is written only to the file that
  `setup` is told, `--key-out`, made new and readable by its owner alone;
  never to a default path, never to the store, never to a log or an
  argument. The spare's private half is given back once, to be put away
  apart, and kept nowhere. The file holds the person id, the active key and
  the spare's public half, so a run again with the same file makes the same
  acts."
  (:require [clojure.edn :as edn]
            [clojure.java.io :as io]
            [softland.store.act :as act]
            [softland.store.door.ceilings :as ceilings]
            [softland.store.door.digest :as digest]
            [softland.store.door.ids :as ids]
            [softland.store.door.signature :as signature]
            [softland.wire.acts :as acts])
  (:import [java.io IOException]
           [java.nio ByteBuffer]
           [java.nio.channels FileChannel]
           [java.nio.charset StandardCharsets]
           [java.nio.file AtomicMoveNotSupportedException CopyOption FileAlreadyExistsException
            Files LinkOption Path StandardCopyOption StandardOpenOption]
           [java.nio.file.attribute FileAttribute PosixFilePermission PosixFilePermissions]
           [java.security KeyFactory KeyPairGenerator PrivateKey Signature]
           [java.security.spec PKCS8EncodedKeySpec]
           [java.util HexFormat UUID]))

(defn valid-way?
  "True when `way` is a valid store id keyword (`softland.store.act/id-keyword?`)
  within the door's `:keyword-bytes` ceiling."
  [way]
  (boolean (and (act/id-keyword? way)
                (<= (alength (.getBytes (str way) StandardCharsets/UTF_8))
                    (long (:keyword-bytes ceilings/ceilings))))))

(defn person-party
  "The store's party of a person id: `:person.<id>`."
  [person]
  (keyword (str "person." person)))

(defn- hex [^bytes b] (.formatHex (HexFormat/of) b))

;; ------------------------------------------------------------------ her keys

(defn new-keys
  "Her two keys, made here: `{:active {:private :public} :spare {:private
  :public}}`, each `:private` a key of the JDK and each `:public` the hex
  that a key's fact holds."
  []
  (let [gen (KeyPairGenerator/getInstance "Ed25519")
        one (fn [] (let [pair (.generateKeyPair gen)]
                     {:private (.getPrivate pair) :public (signature/public-hex (.getPublic pair))}))]
    {:active (one) :spare (one)}))

(defn private-text
  "A private key as hex of its PKCS#8 bytes."
  [^PrivateKey k]
  (hex (.getEncoded k)))

(defn- private-of
  [text]
  (try (.generatePrivate (KeyFactory/getInstance "Ed25519") (PKCS8EncodedKeySpec. (.parseHex (HexFormat/of) text)))
       (catch Throwable _ nil)))

(defn kept-form
  "What the file of her keys holds: her person id, the active key whole,
  the spare's public half, and the way's word."
  [person {:keys [active spare]} way]
  {:softland/first-owner 1
   :person person
   :active {:private (private-text (:private active)) :public (:public active)}
   :spare {:public (:public spare)}
   :way way})

(defn- owner-only-attrs
  "POSIX `rw-------` file attributes when supported; empty array otherwise."
  []
  (try (into-array FileAttribute [(PosixFilePermissions/asFileAttribute
                                   (PosixFilePermissions/fromString "rw-------"))])
       (catch Throwable _ (make-array FileAttribute 0))))

(defn- write-new-durable!
  "Creates `path` exclusively (0600 on POSIX), writes `bytes` through that
  one open handle, and forces both data and metadata to disk."
  [^Path path ^bytes bytes]
  (let [opts #{StandardOpenOption/CREATE_NEW StandardOpenOption/WRITE}
        attrs (owner-only-attrs)
        open-ch (fn []
                  (try
                    (FileChannel/open path opts attrs)
                    (catch UnsupportedOperationException _
                      (FileChannel/open path opts (make-array FileAttribute 0)))))]
    (with-open [ch ^FileChannel (open-ch)]
      (let [buf (ByteBuffer/wrap bytes)]
        (while (.hasRemaining buf) (.write ch buf)))
      (.force ch true))))

(defn- hold-names!
  "Forces the parent directory so a newly published entry survives power
  loss. No-op on file systems that do not open directories."
  [^Path directory]
  (when directory
    (try
      (with-open [ch (FileChannel/open directory (into-array java.nio.file.OpenOption [StandardOpenOption/READ]))]
        (.force ch true))
      (catch IOException _ nil))))

(defn- publish-without-overwrite!
  "Atomically publishes `tmp` at `target` without ever overwriting an
  existing file or symlink. Uses kernel-atomic hard-link + unlink on POSIX
  file systems, falling back to `ATOMIC_MOVE` (without `REPLACE_EXISTING`)
  on file systems that do not support hard links (e.g. FAT32 USB sticks)."
  [^Path tmp ^Path target]
  (try
    (Files/createLink target tmp)
    (try (Files/deleteIfExists tmp) (catch Throwable _ nil))
    (catch FileAlreadyExistsException e (throw e))
    (catch UnsupportedOperationException _
      (try
        (Files/move tmp target (into-array CopyOption [StandardCopyOption/ATOMIC_MOVE]))
        (catch AtomicMoveNotSupportedException _
          (Files/move tmp target (make-array CopyOption 0)))))
    (catch IOException _
      (try
        (Files/move tmp target (into-array CopyOption [StandardCopyOption/ATOMIC_MOVE]))
        (catch AtomicMoveNotSupportedException _
          (Files/move tmp target (make-array CopyOption 0)))))))

(def ^:private group-or-other-perms
  #{PosixFilePermission/GROUP_READ PosixFilePermission/GROUP_WRITE PosixFilePermission/GROUP_EXECUTE
    PosixFilePermission/OTHERS_READ PosixFilePermission/OTHERS_WRITE PosixFilePermission/OTHERS_EXECUTE})

(defn- unsafe-permissions?
  "True on POSIX file systems when `path` has any group or other permission
  bit set (e.g. 0644). False on non-POSIX file systems."
  [^Path path]
  (try
    (let [perms (Files/getPosixFilePermissions path (make-array LinkOption 0))]
      (boolean (some group-or-other-perms perms)))
    (catch UnsupportedOperationException _ false)))

(defn write-keys!
  "Writes `kept-form` durably to a new file at `path`, readable and writable
  by its owner alone (`0600` on POSIX). Writes through a single handle to a
  temp file in the target directory, calls `FileChannel/force`, atomically
  publishes it without overwriting an existing target, and forces the parent
  directory. Gives `[:ok]` or `[:no why]`: `:bad-way` when `way` is not a
  valid id keyword (`valid-way?`), `:file-is-there` when a file or symlink
  is already at `path` (never overwritten), or `:could-not-write` with what
  threw."
  [path person keys way]
  (if-not (valid-way? way)
    [:no :bad-way]
    (let [target (.toPath (.getAbsoluteFile (io/file path)))
          parent (.getParent target)]
      (if (Files/exists target (into-array LinkOption [LinkOption/NOFOLLOW_LINKS]))
        [:no :file-is-there]
        (let [tmp (.resolve parent (str ".softland-keys-" (UUID/randomUUID) ".tmp"))
              bytes (.getBytes (str (pr-str (kept-form person keys way)) "\n") StandardCharsets/UTF_8)]
          (try
            (write-new-durable! tmp bytes)
            (publish-without-overwrite! tmp target)
            (hold-names! parent)
            [:ok]
            (catch FileAlreadyExistsException _
              (try (Files/deleteIfExists tmp) (catch Throwable _ nil))
              [:no :file-is-there])
            (catch Throwable t
              (try (Files/deleteIfExists tmp) (catch Throwable _ nil))
              [:no :could-not-write (.getName (class t))])))))))

(defn read-keys
  "The file of her keys at `path`: [:ok {:person :keys :way}], `:keys`
  holding the active key whole and the spare's public half; or [:no why]:
  `:no-file`, `:unsafe-file-permissions` (group or other permission bits set
  on POSIX), or `:not-a-file-of-her-keys`."
  [path]
  (let [f (.getAbsoluteFile (io/file path))
        p (.toPath f)]
    (cond
      (not (Files/exists p (make-array LinkOption 0))) [:no :no-file]
      (not (Files/isRegularFile p (make-array LinkOption 0))) [:no :not-a-file-of-her-keys]
      (unsafe-permissions? p) [:no :unsafe-file-permissions]
      :else
      (let [held (try (edn/read-string (slurp f)) (catch Throwable _ nil))
            k (some-> held :active :private private-of)]
        (if (and (map? held) (= 1 (:softland/first-owner held)) (uuid? (:person held)) k
                 (string? (get-in held [:active :public])) (string? (get-in held [:spare :public]))
                 (valid-way? (:way held)))
          [:ok {:person (:person held)
                :keys {:active {:private k :public (get-in held [:active :public])}
                       :spare {:public (get-in held [:spare :public])}}
                :way (:way held)}]
          [:no :not-a-file-of-her-keys])))))

;; ------------------------------------------------------------------ her acts

(defn pick-of
  "The pick of the step `step` of her first acts: made from her person id
  and the step's name, so that a run again makes the same act."
  [person step]
  (UUID/nameUUIDFromBytes (.getBytes (str "softland/first-acts/" person "/" (name step)) StandardCharsets/UTF_8)))

(defn item
  "The id of the item at index n of an act."
  [act n]
  (ids/item-id (ids/act-id (:who act) (:lane act) (:pick act)) n))

(defn signed
  "The act with her signature by the private key `k`, which the base holds
  as `key-item`: Ed25519 over law 54's digest of the act."
  [act key-item ^PrivateKey k]
  (let [s (doto (Signature/getInstance "Ed25519") (.initSign k) (.update ^bytes (digest/digest act)))]
    (assoc act :signature {:key key-item :bytes (hex (.sign s))})))

(defn acts
  "Her first acts, in the order she sends them (this namespace's doc).
  `keys` holds the active key whole and the spare's public half; `way` is
  the word of the first sign-in way."
  [person {:keys [active spare]} way]
  (let [her (person-party person)
        base-act (fn [step place facts & [stands-on]]
                   {:version 1 :who her :lane ids/base-lane :pick (pick-of person step) :place place
                    :stands-on (vec stands-on) :facts (vec facts) :ends []})
        a-key (fn [public] {:softland.store/key {:scheme :ed25519 :public public}})
        first-key (base-act :first-key [:person her] [(a-key (:public active))])
        by-her #(signed % (item first-key 0) (:private active))
        spare-key (base-act :spare-key [:person her] [(a-key (:public spare))])
        seat (base-act :first-seat [:fixed-path] [])
        own (item seat 0)
        seat (assoc seat :facts [{:softland.store/ownership {:person her}}
                                 {:softland.store/owner-state (acts/owner-state-of-one own her true)}])
        state (item seat 1)
        way-act (base-act :first-way [:policy] [{:softland.store/piece {:piece :sign-in-way :value way}}])
        voice (base-act :first-way-voice [:fixed-path]
                        [{:softland.store/voice {:agrees-to (digest/content-hex way-act) :under state}}]
                        [own])
        way-act (assoc way-act :stands-on [state (item voice 0)])]
    [first-key (by-her spare-key) (by-her seat) (by-her voice) (by-her way-act)]))

(defn way-id
  "The id that the base gives the first sign-in way: the item of the act
  that adds it."
  [person keys way]
  (item (peek (acts person keys way)) 0))

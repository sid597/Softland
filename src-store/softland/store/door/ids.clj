(ns softland.store.door.ids
  "The ids that are hashes: an act's, a lane's, an agent's, a run's and an
  item's (laws 54, 55, 60; R1, R2). Pure code. It requires nothing of the
  store, so the act's form can name the base's id.

  Each id is one hash of a word for its kind and its inputs, and nothing
  else: the first 16 bytes of the SHA-256 of the input below, written as a
  UUID with its version (8) and its variant set, which keeps 122 bits of
  the hash. So an id shows no sender and no position (law 54), the same
  inputs give the same id in every process, and an id of one kind is never
  an id of another made from the same inputs: a lane's and an agent's take
  the same two, a maker and a pick. The kind word in the hash, and the
  UUID as the way an id is written, are a session's lines, Sid's to stop
  (`R4/shapes.md`, the third list at the top, lines 1 and 11).

  The input that is hashed. The UTF-8 of `softland/id/` and the kind's
  word, then for each input a space, the count of the bytes of its text,
  a colon and that text: a keyword's text is as `str` prints it, with its
  colon; a UUID's is its 36 characters; a whole number's is its digits. So
  `[act :person.a #uuid \"…\" #uuid \"…\"]` is
  `softland/id/act 9::person.a 36:… 36:…`. The counts keep the inputs
  apart whatever they hold. A text that has no UTF-8 (half of a surrogate
  pair alone) has no id: each function gives nil for it, and for an input
  of any other class.

  These bytes are kept for good from the first kept act on: an id that
  another act cites can never be changed."
  (:import [java.nio ByteBuffer CharBuffer]
           [java.nio.charset CharacterCodingException CodingErrorAction StandardCharsets]
           [java.security MessageDigest]
           [java.util UUID]))

(def ^:private kind-words
  "The word of each kind of id, as it is hashed. A run's id is made as an
  agent's is, from its person and her pick (`R4/shapes.md`, line 9), under a
  word of its own, so that an agent and a run are never one id."
  {:act   "act"
   :lane  "lane"
   :agent "agent"
   :run   "run"
   :item  "item"})

(defn- strict-utf8
  "The UTF-8 of a string, or nil when it holds half of a surrogate pair
  alone. Java's `getBytes` writes `?` for such a half, so two texts would
  have one input."
  ^bytes [^String s]
  (try
    (let [encoder (doto (.newEncoder StandardCharsets/UTF_8)
                    (.onMalformedInput CodingErrorAction/REPORT)
                    (.onUnmappableCharacter CodingErrorAction/REPORT))
          ^ByteBuffer buffer (.encode encoder (CharBuffer/wrap s))
          out (byte-array (.remaining buffer))]
      (.get buffer out)
      out)
    (catch CharacterCodingException _ nil)))

(defn- input-text
  "The text of one input, or nil for a class that no id is made from."
  [x]
  (cond
    (keyword? x) (str x)
    (uuid? x) (str x)
    (int? x) (Long/toString (long x))
    :else nil))

(defn- uuid-of-hash
  "The first 16 bytes of the hash as a UUID of version 8 with its variant
  set, as `softland.store.gate.first-act` makes the ids that a lane starts
  with."
  [^bytes hash]
  (let [buffer (ByteBuffer/wrap hash 0 16)
        high (.getLong buffer)
        low (.getLong buffer)]
    (UUID. (bit-or (bit-and high (bit-not 0xF000)) 0x8000)
           (bit-or (bit-and low 0x3FFFFFFFFFFFFFFF) Long/MIN_VALUE))))

(defn id-of
  "The id of a kind, made from its inputs: a UUID, or nil when the kind is
  not one of `kind-words` or an input has no text. It never throws.

  The inputs of each kind, in this order:
  - `:act`   its sender, its lane, her pick (law 54);
  - `:lane`  its maker, the making act's pick (law 55; `R4/shapes.md`, line 7);
  - `:agent` its person, her pick (law 60, R1);
  - `:run`   its person, her pick (line 9);
  - `:item`  its act's id, its index in the act's `:facts` (R2)."
  [kind & inputs]
  (when-let [word (get kind-words kind)]
    (let [md (MessageDigest/getInstance "SHA-256")]
      (when (reduce (fn [_ x]
                      (if-let [b (some-> (input-text x) strict-utf8)]
                        (do (.update md (.getBytes (str " " (alength ^bytes b) ":") StandardCharsets/UTF_8))
                            (.update md ^bytes b)
                            true)
                        (reduced false)))
                    (do (.update md (.getBytes (str "softland/id/" word) StandardCharsets/UTF_8)) true)
                    inputs)
        (uuid-of-hash (.digest md))))))

(defn act-id
  "An act's id: of its sender, its lane and her pick. Her tool makes it
  before she sends, and the door stamps the same."
  [who lane pick]
  (id-of :act who lane pick))

(defn lane-id
  "A lane's id: of its maker, the sender of the making act, and that act's
  own pick."
  [maker pick]
  (id-of :lane maker pick))

(defn agent-id
  [person pick]
  (id-of :agent person pick))

(defn run-id
  [person pick]
  (id-of :run person pick))

(defn item-id
  "The id of the item at `index` of an act's `:facts`: a row or any other
  kind. Made, never sent (R2; `R4/shapes.md`, line 2). The pair of the two
  is never written as the id."
  [act-id index]
  (id-of :item act-id index))

(defn item-ids
  "The ids of the first n items of an act, in the order of its `:facts`."
  [act-id n]
  (mapv #(item-id act-id %) (range n)))

(defn made-from?
  "True when `id` is the id of the kind made from the inputs; false for
  any other sender, lane, pick, person, act id or index, and for inputs
  that make no id. The gate calls it. It never throws."
  [kind id & inputs]
  (let [made (apply id-of kind inputs)]
    (boolean (and (some? made) (= id made)))))

;; -------------------------------------------------- an agent's and a run's party

(def ^:private party-words
  {:agent "agent." :run "run."})

(defn party
  "The party under which an agent or a run acts: `:agent.<id>` or
  `:run.<id>`, its id written in its 36 characters. A party's id says what
  it is, so that a gate tells a person from an agent or a run with no read
  (`softland.store.act/party-kind`). nil for another kind or no UUID."
  [kind id]
  (when-let [word (get party-words kind)]
    (when (uuid? id)
      (keyword (str word id)))))

(defn party-uuid
  "The id inside an agent's or a run's party, or nil. It never throws."
  [x]
  (try
    (when (and (keyword? x) (nil? (namespace x)))
      (let [n (name x)
            rest-of (some (fn [w] (when (.startsWith n ^String w) (subs n (count w)))) (vals party-words))]
        (when (and rest-of (re-matches #"[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}" rest-of))
          (UUID/fromString rest-of))))
    (catch Throwable _ nil)))

;; ------------------------------------------------------------------- the base

(def base-pick
  "The pick from which the base's id is made: the UUID of all zeros. A
  session's line, Sid's to stop (`R4/shapes.md`, F1: the base's id is a
  fixed id of the code, made like a lane's from `:system`'s name and a
  fixed pick, so that every gate knows the base without a read). How the
  base's first owner enters its line is not built here: it is the gate's
  and a wording of the laws (F1)."
  (UUID. 0 0))

(def base-lane
  "The base's id: the lane function of `:system` and `base-pick`."
  (lane-id :system base-pick))

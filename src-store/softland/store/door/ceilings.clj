(ns softland.store.door.ceilings
  "The ceilings of the code on one thing (law 49; K019), and `over`, the
  one check of them. Pure code. The door calls it before anything else
  that reads the thing, and a gate can call it first, for a thing that
  reached a depot without a door (`softland.store.door.declaration/check`
  does). A thing over a ceiling is turned away: nothing is appended, no
  digest is taken, and it is not an act. No lane and no base changes a
  ceiling; numbers under them are the base's policy (law 9).

  The cheapest check comes first. The counts of the four lists are read
  first, each with a count that stops one past its ceiling, so no list is
  walked for them. Then one walk of the whole thing, which stops at the
  first part over a ceiling: how deep its collections go, the length of
  each id and of each keyword of a value, the bits of each number, the
  trailing zeros of each decimal, and its bytes. The walk also stops at a
  keyword that does not read back as itself (`over`). Each part that the
  walk meets counts one byte at least, so the walk is bounded by the bytes
  ceiling whatever the thing holds, a thing with no end too. The walk keeps
  a stack of its own, hashes no part and makes no text: a number is read
  from the length of its bits, and a decimal's zeros from its lowest bit
  set before any division.

  What it does not check: the form. A thing within every ceiling can still
  be refused for its form, or for its sender, by a gate."
  (:require [softland.store.act :as act]
            [softland.store.door.text :as text]
            [softland.store.door.weight :as weight])
  (:import [clojure.lang BigInt]
           [java.math BigDecimal BigInteger]
           [java.util ArrayList]))

(def ceilings
  "The numbers. Today's where the list before had one; the others are new
  with this list of fields, and each is a session's, Sid's to stop.

  `:facts` 1,024 and `:based-on` 4,096 entries: the store's ceilings of the
  list before (`softland.store.door.declaration`, the grounds there).
  `:stands-on` and `:ends` 1,024 ids each, new: an act ends at most as many
  items as it may start, and stands on no more than it names; each id is a
  read of the gate's, as each fact is a write.

  `:depth` 260 collections: `softland.store.act/max-depth`, at which Rama's
  serializer was measured to write a value on a task's thread of 1 MiB, and
  the four collections that a value sits in at most (the thing, `:facts`,
  an entry, a kind's payload). So every value that the form takes passes,
  and a value 600 sets deep is turned away before Rama is asked to write
  it.

  `:id-text` 256 characters, today's (`max-id-text`): the text of a keyword
  outside a value, an id or a word of the form. `:token-text` 65,536
  characters, today's (`max-token-text`): a keyword inside a value. Inside
  a value is under a row's `:v`. The act's `:based-on` is not: it holds ids
  and whole numbers (sitting 3, line 2). Nor is a setting's or a piece's
  `:value`: in edition 1 each holds ids, words of the form and numbers
  (`softland.store.act/setting-values`, `piece-values`), so a marked key
  there is held to the length of a row's key.

  `:number-bits` 217,706, the branch's bound
  (`softland.store.act/max-number-bits`).

  `:trailing-zeros` 64, new: the most zeros at the end of a decimal's
  digits. Clojure's hash of a decimal strips its zeros with the JDK, in
  time that grows with their square, and Rama's read of a depot's record
  builds each set and map again: 0.9 s for one decimal of 65,533 zeros in a
  set (`R4/review-fix-branches.md`, S-1). The same number in its normal
  form, `1E+10000M` for a 1 and 10,000 zeros, has none and passes, so
  nothing that can be said is turned away.

  `:thing-bytes` 25,165,824, new: 18 MiB, the store's ceiling on the text
  of an act's values (`:act-bytes`), and 6 MiB for the form around them, as
  the wire's frame counts it (`softland.wire.words/max-frame-bytes`). The
  bytes are counted as the thing's one text has them or fewer, so a thing
  in its normal form that passes today's other ceilings passes this one."
  {:facts          1024
   :stands-on      1024
   :ends           1024
   :based-on       4096
   :depth          (+ act/max-depth 4)
   :id-text        256
   :token-text     65536
   :number-bits    act/max-number-bits
   :trailing-zeros 64
   :thing-bytes    (+ 18874368 (* 6 1024 1024))})

(def ceiling-order
  "The order of the checks, which is the order of `ceilings` above: the
  four counts, then what the walk meets."
  [:facts :stands-on :ends :based-on :depth :id-text :token-text :number-bits :trailing-zeros :thing-bytes])

(def refusal-words
  "The word of each ceiling when a gate meets a thing over it that reached
  its depot without a door (`softland.store.door.declaration/check`). The
  door says none of them: it appends nothing and says
  `:fit-the-ceilings`, with the ceiling's name (`softland.store.door.words`).
  The words of the list before stay where they meant the same."
  {:facts          :too-many-facts-for-the-store
   :stands-on      :stands-on-too-long-for-the-store
   :ends           :ends-too-long-for-the-store
   :based-on       :too-many-based-on-for-the-store
   :depth          :too-deep-for-the-store
   :id-text        :id-too-long
   :token-text     :number-or-keyword-too-long
   :number-bits    :number-or-keyword-too-long
   :trailing-zeros :decimal-with-too-many-zeros
   :thing-bytes    :thing-too-large-for-the-store
   :unreadable     :malformed})

(def ^:private value-slots
  "The keys under which a value sits: a keyword inside is a value's token,
  held to `:token-text`; any other keyword is an id or a word of the form,
  held to `:id-text`. The act's `:based-on`, a setting's `:value` and a
  piece's `:value` are not among them (`ceilings`, `:id-text`)."
  #{:v})

;; ------------------------------------------------------------------ the counts

(defn- entries
  "How many entries x holds, counted to one past `most` at most; 0 for
  anything that is no collection."
  [x most]
  (if (or (coll? x) (instance? java.util.Collection x))
    (bounded-count (inc (long most)) x)
    0))

(defn- over-a-count
  [thing]
  (some (fn [part]
          (let [most (long (get ceilings part))]
            (when (< most (long (entries (get thing part) most)))
              part)))
        [:facts :stands-on :ends :based-on]))

;; ------------------------------------------------------------------- the walk

(def ^:private ten-to-the-most-zeros
  (.pow BigInteger/TEN (inc (long (:trailing-zeros ceilings)))))

(defn- too-many-zeros?
  "True for a decimal whose digits end in more than `:trailing-zeros` zeros.
  Such a number has as many twos among its factors, so its lowest bit set is
  read first, and only a number whose lowest bit allows it is divided, once.
  What must hold: x is within `:number-bits`."
  [^BigDecimal x]
  (let [u (.unscaledValue x)]
    (and (not (zero? (.signum u)))
         (< (long (:trailing-zeros ceilings)) (.getLowestSetBit u))
         (zero? (.signum ^BigInteger (aget (.divideAndRemainder u ^BigInteger ten-to-the-most-zeros) 1))))))

(def ^:private digits-in-a-bit 0.30102999566398120)

(defn- fewest-digits
  "The fewest decimal digits that a whole number of these bits has."
  ^long [^long bits]
  (if (<= bits 1) 1 (max 1 (long (Math/floor (* (dec bits) digits-in-a-bit))))))

(defn- text-bytes
  "The bytes of a string's UTF-8, or one more than what is left when its
  length alone passes that."
  ^long [^String s ^long left]
  (if (> (.length s) left)
    (inc left)
    (long (text/utf8-count s))))

(defn- scalar-bytes
  "As many bytes as the one text writes for a part that is no collection, or
  fewer; nil for a part of a class that the text does not know, which is
  weighed (`softland.store.door.weight`)."
  [x ^long left]
  (cond
    (nil? x) 3
    (boolean? x) 4
    (string? x) (+ 2 (text-bytes x left))
    (keyword? x) (+ 1 (count (name x)) (if-let [n (namespace x)] (inc (count n)) 0))
    (uuid? x) 44
    (int? x) (count (Long/toString (long x)))
    (instance? Double x) 3
    (instance? BigInt x) (inc (fewest-digits (.bitLength (.toBigInteger ^BigInt x))))
    (instance? BigInteger x) (inc (fewest-digits (.bitLength ^BigInteger x)))
    (decimal? x) (inc (max 1 (- (fewest-digits (.bitLength (.unscaledValue ^BigDecimal x)))
                                (long (:trailing-zeros ceilings)))))
    :else nil))

(defn- keyword-fault
  "The characters of a keyword's printed text, its colon among them, as
  `softland.store.door.declaration/id-text` counts an id's."
  [k in-value?]
  (let [chars (+ 1 (count (name k)) (if-let [n (namespace k)] (inc (count n)) 0))]
    (if in-value?
      (when (< (long (:token-text ceilings)) chars) :token-text)
      (when (< (long (:id-text ceilings)) chars) :id-text))))

(defn- number-fault
  [x]
  (cond
    (act/too-long-a-number? x) :number-bits
    (and (decimal? x) (too-many-zeros? x)) :trailing-zeros
    :else nil))

(deftype ^:private Part [x ^long depth in-value?])
;; A part still to be read: its depth, and whether it is inside a value.

(deftype ^:private Rest [^java.util.Iterator it ^long depth in-value? map?])
;; The parts of a collection still to come, read one at a time from its
;; iterator, so no collection is copied onto the stack whole.

(defn- walk
  "The first ceiling that a part breaks, in the order in which the walk
  meets it, or `:unreadable` for a keyword that does not read back as
  itself (`over`), or nil. A collection counts two bytes and each of its
  parts one more, besides its own."
  [thing]
  (let [most-bytes (long (:thing-bytes ceilings))
        most-depth (long (:depth ceilings))
        stack (ArrayList.)]
    (.add stack (Part. thing 0 false))
    (loop [total 0]
      (cond
        (< most-bytes total) :thing-bytes
        (.isEmpty stack) nil
        :else
        (let [top (.remove stack (int (dec (.size stack))))]
          (if (instance? Rest top)
            (let [^Rest r top
                  ^java.util.Iterator it (.-it r)]
              (if (.hasNext it)
                (let [e (.next it)
                      depth (.-depth r)
                      in-value? (.-in-value? r)]
                  (.add stack r)
                  (if (.-map? r)
                    (let [k (key e)]
                      (.add stack (Part. (val e) depth (or in-value? (and (keyword? k) (contains? value-slots k)))))
                      (.add stack (Part. k depth in-value?)))
                    (.add stack (Part. e depth in-value?)))
                  (recur (inc total)))
                (recur total)))
            (let [^Part p top
                  x (.-x p)
                  depth (.-depth p)
                  in-value? (.-in-value? p)
                  left (- most-bytes total)]
              (cond
                (or (map? x) (vector? x) (set? x) (sequential? x))
                (if (<= most-depth depth)
                  :depth
                  (do (.add stack (Rest. (.iterator ^Iterable x) (inc depth) in-value? (map? x)))
                      (recur (+ total 2))))

                (keyword? x)
                (or (keyword-fault x in-value?)
                    (when-not (act/readable-keyword? x) :unreadable)
                    (recur (+ total (long (scalar-bytes x left)))))

                (number? x)
                (or (number-fault x) (recur (+ total (long (or (scalar-bytes x left) (weight/weight-of x left))))))

                :else
                (let [b (or (scalar-bytes x left) (weight/weight-of x left))]
                  (if (keyword? b)
                    :thing-bytes
                    (recur (+ total (max 1 (long b))))))))))))))

(defn over
  "nil for a thing within every ceiling, or the name of the first ceiling
  that it is over (`ceiling-order`); `:unreadable` for a thing that throws
  while it is read, or that holds a keyword whose printed form does not
  read back as the same keyword (`softland.store.act/readable-keyword?`).
  It never throws.

  Why the keyword, which is no ceiling. Rama's serializer writes a keyword
  as its text and makes it again from that text, so such a keyword can come
  off a depot as another: `(keyword nil \"a/b\")` comes back as `:a/b`,
  which the form takes where it refuses the one she sent, under another
  digest (B8 of `R4/night/act-door-review.md`). A gate refuses every such
  keyword wherever it sits, so the door appends none. This walk is the one
  walk of the door that meets each keyword before the digest.

  A thing that is no map has no lists to count and is walked whole: its
  form is a gate's to refuse."
  [thing]
  (try
    (or (when (map? thing) (over-a-count thing))
        (walk thing))
    (catch Throwable _ :unreadable)))

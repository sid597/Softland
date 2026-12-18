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
  trailing zeros of each decimal, its parts and its bytes. The walk also
  stops at a keyword that does not read back as itself (`over`). Each part
  that the walk meets counts one in `:parts`, so the walk stops after 65,536
  parts whatever the thing holds, a thing with no end too. The walk keeps a
  stack of its own, hashes no part and makes no text: a number is read from
  the length of its bits, and a decimal's zeros from its lowest bit set
  before any division.

  What it does not check: the form. A thing within every ceiling can still
  be refused for its form, or for its sender, by a gate."
  (:require [softland.store.act :as act]
            [softland.store.door.text :as text]
            [softland.store.door.weight :as weight])
  (:import [clojure.lang BigInt]
           [java.math BigDecimal BigInteger]
           [java.util ArrayList]))

(def keyword-bytes
  "The most bytes of the UTF-8 of a keyword's printed text inside a value:
  its colon, its namespace, the slash and its name. A session's number,
  1,024, put to Sid twice and not typed by him (`R5/ACT-1-CUT.md`); his to
  change, here alone.

  Why bytes, and why under 32,768. Rama 1.6.0 writes a record with Nippy
  3.2.0, which writes a keyword's namespace, slash and name with their
  count of UTF-8 bytes in 16 bits, and throws `Keyword too long` from
  32,768 (RH2 4: a keyword of 32,768 letters, or of 25,000 `あ`, passed
  the door and ended its append in an error). Its writer has no other
  bound on what the door lets in: strings, numbers and collections are
  counted in 32 bits, and how deep a value goes is `:depth` (H4m's report,
  `R4/builds/H-report.md`). The ceiling before counted 65,536 characters,
  which is the bound on a token's text (`softland.store.door.declaration/
  max-token-text`): that bound is the reader's, and a number keeps it."
  1024)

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
  outside a value, an id or a word of the form. `:keyword-bytes`
  (`keyword-bytes`): a keyword inside a value, by the bytes of the UTF-8
  of its printed text, its colon, namespace and name. Inside a value is
  under a row's `:v`. The act's `:based-on` is not: it holds ids and whole
  numbers (sitting 3, line 2). Nor is a setting's or a piece's `:value`: in
  edition 1 each holds ids, words of the form and numbers
  (`softland.store.act/setting-values`, `piece-values`), so a marked key
  there is held to the length of a row's key.

  `:number-bits` 256, new with A2 (sitting 3, N3): the most bits of a whole
  number, or of a decimal's digits before its zeros go; 77 digits, so a
  hash of 256 bits, an amount of money and a measurement each fit. It was
  217,706, the act's form's bound (`softland.store.act/max-number-bits`),
  which stays the form's: a release can raise this ceiling up to it and
  change no form. The door writes the digits of each number in the thing's
  text, and sorts a set by them, so the bits and the parts together set its
  time: at 65,536 parts a set of numbers of 256 bits took the door 86 to 92
  ms on 16 December, and the time grows faster than the bits (A2's report,
  part 2).

  `:trailing-zeros` 64, new: the most zeros at the end of a decimal's
  digits. Clojure's hash of a decimal strips its zeros with the JDK, in
  time that grows with their square, and Rama's read of a depot's record
  builds each set and map again: 0.9 s for one decimal of 65,533 zeros in a
  set (`R4/review-fix-branches.md`, S-1). The same number in its normal
  form, `1E+10000M` for a 1 and 10,000 zeros, has none and passes, so
  nothing that can be said is turned away.

  `:parts` 65,536, new with A2 (sitting 3, N3): each collection of the
  thing and each part that is no collection counts one, and a map's entry
  its key and its value. The door's time grows with the parts more than
  with the bytes: a set's parts are sorted by their texts, and a number's
  digits are made one by one. At 131,072 a set of as many decimals took the
  door 206 to 210 ms on 16 December; at 65,536, 100 to 118 ms (A2's report,
  part 2). That is 64 parts for each fact at the count of facts' ceiling.
  Before this count, a frame's worth of one-digit numbers, 14.9 million,
  took the door some 260 ms to turn away; now some 10 ms.

  `:thing-bytes` 25,165,824, new: 18 MiB, the store's ceiling on the text
  of an act's values (`:act-bytes`), and 6 MiB for the form around them, as
  the wire's frame counts it (`softland.wire.words/max-frame-bytes`). The
  bytes are counted as the thing's one text will cost them, or more, and
  never fewer (sitting 3, N3): a double counts 24, the most that its text
  has; a string its quotes, and each character that its text escapes as
  two; a number the most digits of its bits; a map's entry two, for the
  spaces around its value. So the text of a thing that passes
  is within the ceiling, and the time of the step that writes it with it."
  {:facts          1024
   :stands-on      1024
   :ends           1024
   :based-on       4096
   :depth          (+ act/max-depth 4)
   :id-text        256
   :keyword-bytes  keyword-bytes
   :number-bits    256
   :trailing-zeros 64
   :parts          65536
   :thing-bytes    (+ 18874368 (* 6 1024 1024))})

(def ceiling-order
  "The order of the checks, which is the order of `ceilings` above: the
  four counts, then what the walk meets."
  [:facts :stands-on :ends :based-on :depth :id-text :keyword-bytes :number-bits :trailing-zeros :parts :thing-bytes])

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
   :keyword-bytes  :number-or-keyword-too-long
   :number-bits    :number-or-keyword-too-long
   :trailing-zeros :decimal-with-too-many-zeros
   :parts          :too-many-parts-for-the-store
   :thing-bytes    :thing-too-large-for-the-store
   :unreadable     :malformed})

(def ^:private value-slots
  "The keys under which a value sits: a keyword inside is a value's token,
  held to `:keyword-bytes`; any other keyword is an id or a word of the form,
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

(defn- most-digits
  "The most decimal digits that a whole number of these bits has, and one
  more."
  ^long [^long bits]
  (+ 2 (long (Math/floor (* bits digits-in-a-bit)))))

(defn- bits-of
  "The bits of a big whole number, or of a decimal's unscaled value, read
  from their length; 0 for anything else."
  ^long [x]
  (cond
    (instance? BigInt x) (.bitLength (.toBigInteger ^BigInt x))
    (instance? BigInteger x) (.bitLength ^BigInteger x)
    (instance? BigDecimal x) (.bitLength (.unscaledValue ^BigDecimal x))
    :else 0))

(defn- utf8-bytes
  "The bytes of a string's UTF-8, or one more than what is left when its
  length alone passes that."
  ^long [^String s ^long left]
  (if (> (.length s) left)
    (inc left)
    (long (text/utf8-count s))))

(defn- scalar-bytes
  "As many bytes as the one text writes for a part that is no collection, or
  more: never fewer. nil for a part of a class that the text does not know.
  A string counts its quotes and each character that is escaped as two; a
  double counts 24, the longest text of a double; a big whole number counts
  the most digits of its bits, a sign and N; a decimal the most digits of
  its unscaled value, before its zeros go, and 16 for a sign, a point, an
  exponent and M (A2, N3)."
  [x ^long left]
  (cond
    (nil? x) 3
    (boolean? x) (if x 4 5)
    (string? x) (if (> (.length ^String x) left) (inc left) (long (text/quoted-count x)))
    (keyword? x) (+ 1 (utf8-bytes (name x) left) (if-let [n (namespace x)] (inc (utf8-bytes n left)) 0))
    (uuid? x) 44
    (int? x) (count (Long/toString (long x)))
    (instance? Double x) 24
    (or (instance? BigInt x) (instance? BigInteger x)) (+ 2 (most-digits (bits-of x)))
    (decimal? x) (+ 16 (most-digits (bits-of x)))
    (bytes? x) (+ 30 (* 2 (alength ^bytes x)))
    :else nil))

(defn- other-bytes
  "A part of a class that the text does not know: the text writes it
  `#other` and the name of its class, and what it holds is weighed
  (`softland.store.door.weight`); the larger of the two, or the weight's
  word."
  [x ^long left]
  (let [w (weight/weight-of x left)]
    (if (keyword? w)
      w
      (max (long w) (+ 7 (count (.getName (class x))))))))

(defn- keyword-fault
  "Outside a value, the characters of a keyword's printed text, its colon
  among them, as `softland.store.door.declaration/id-text` counts an id's.
  Inside one, the bytes of the UTF-8 of that text. A character is one byte
  at least, so a text of more characters than the ceiling is over it
  before its bytes are counted."
  [k in-value?]
  (let [nm (name k)
        ns (namespace k)
        chars (+ 1 (count nm) (if ns (inc (count ns)) 0))]
    (if in-value?
      (let [most (long (:keyword-bytes ceilings))]
        (when (or (< most chars)
                  (< most (+ 1 (long (text/utf8-count nm)) (if ns (inc (long (text/utf8-count ns))) 0))))
          :keyword-bytes))
      (when (< (long (:id-text ceilings)) chars) :id-text))))

(defn- number-fault
  [x]
  (cond
    (< (long (:number-bits ceilings)) (bits-of x)) :number-bits
    (and (decimal? x) (too-many-zeros? x)) :trailing-zeros
    :else nil))

(deftype ^:private Part [x ^long depth in-value?])
;; A part still to be read: its depth, and whether it is inside a value.

(deftype ^:private Rest [^java.util.Iterator it ^long depth in-value? map?])
;; The parts of a collection still to come, read one at a time from its
;; iterator, so no collection is copied onto the stack whole.

(defn- open-bytes
  "What a collection's text writes around its parts: `#{` and `}` at most,
  and for a record the name of its class, which the text writes in its
  place."
  ^long [x]
  (if (record? x) (+ 10 (count (.getName (class x)))) 3))

(defn- walk
  "The first ceiling that a part breaks, in the order in which the walk
  meets it, or `:unreadable` for a keyword that does not read back as
  itself (`over`), or nil. Each part counts one in `:parts`, a collection
  and each key and value of a map among them. A collection counts the
  bytes of its brackets, and one more for each of its parts, two for each
  entry of a map: the spaces between them. `most-bytes` stands for the
  bytes ceiling: `over` gives it, and `small?` a smaller number."
  [thing ^long most-bytes]
  (let [most-parts (long (:parts ceilings))
        most-depth (long (:depth ceilings))
        stack (ArrayList.)]
    (.add stack (Part. thing 0 false))
    (loop [total 0 parts 0]
      (cond
        (< most-parts parts) :parts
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
                      (.add stack (Part. k depth in-value?))
                      (recur (+ total 2) parts))
                    (do (.add stack (Part. e depth in-value?))
                        (recur (inc total) parts))))
                (recur total parts)))
            (let [^Part p top
                  x (.-x p)
                  depth (.-depth p)
                  in-value? (.-in-value? p)
                  left (- most-bytes total)
                  parts (inc parts)]
              (cond
                (or (map? x) (vector? x) (set? x) (sequential? x))
                (if (<= most-depth depth)
                  :depth
                  (do (.add stack (Rest. (.iterator ^Iterable x) (inc depth) in-value? (map? x)))
                      (recur (+ total (open-bytes x)) parts)))

                (keyword? x)
                (or (keyword-fault x in-value?)
                    (when-not (act/readable-keyword? x) :unreadable)
                    (recur (+ total (long (scalar-bytes x left))) parts))

                (number? x)
                (or (number-fault x)
                    (let [b (or (scalar-bytes x left) (other-bytes x left))]
                      (if (keyword? b) :thing-bytes (recur (+ total (long b)) parts))))

                :else
                (let [b (or (scalar-bytes x left) (other-bytes x left))]
                  (if (keyword? b)
                    :thing-bytes
                    (recur (+ total (max 1 (long b))) parts)))))))))))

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
        (walk thing (long (:thing-bytes ceilings))))
    (catch Throwable _ :unreadable)))

(defn small?
  "True for a thing within every ceiling whose bytes, counted as `over`
  counts them, are `most` at most: the pacing's test of a thing that is
  small (`softland.store.door.pacing`). The walk stops as soon as its
  count passes `most`, so a thing of any size costs no more than a small
  one. It never throws."
  [thing most]
  (try
    (nil? (or (when (map? thing) (over-a-count thing))
              (walk thing (min (long most) (long (:thing-bytes ceilings))))))
    (catch Throwable _ false)))

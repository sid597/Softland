(ns softland.store.door.text
  "The one text of a thing: one function from anything to a string, the same
  in every process. Pure code.

  The digests of an act are taken over this text
  (`softland.store.door.digest`), so that the door, a gate and a maker get
  one digest for one thing. A row holds the text of its value, and the
  order by value is kept by the digest of the UTF-8 bytes of this text.

  Two properties. The same thing has the same text everywhere: nothing in
  the text follows the order of a hash map, the identity of an object or the
  process. Two things that a check of the act or of the door's declaration
  can tell apart have two texts. Where no check can tell two things apart
  the text may be the same, on purpose: an Integer and a Long of one value,
  -0.0 and 0.0, a subvector and a vector, two objects of a class that the
  form does not know. A serialiser may change exactly those, and a text that
  kept them apart would give the door and the gate two digests for one
  thing.

  For a value that a fact can hold (`softland.store.act/value?`) the text is
  EDN, and `clojure.edn` reads it back.

  What a text does not hold. The text of a part that is written as #other,
  #too-deep or #number-too-long is a few bytes, whatever the part holds,
  and the text of a decimal leaves out its trailing zeros, whatever its
  digits hold. #number-too-long is a big whole number or a decimal over
  `softland.store.act/max-number-bits`: no check takes one, so two of them
  have one text, and neither its digits nor its zeros are read. Two things
  that differ only in such a number would have one digest, so the door and
  the declaration turn such a thing away before any digest is taken
  (`softland.store.door.ceilings`, `:number-bits`). `feed`
  hands each such part, with its text, to a third function, so that one walk
  that feeds a digest can also weigh the thing
  (`softland.store.door.digest/weighed`); `text` hands them to none.

  What a text costs. A map is written in the order of the texts of its keys,
  and of its values where two keys have one text, and a set in the order of
  the texts of its parts; so the text of a part can be needed before it is
  written. The walk makes the text of such a part once, as a tree of its
  pieces that nothing copies, and writes and compares that tree. A part that
  no order needs is written as the walk meets it, and its text is never
  kept. So no part's text is made twice, whatever the depth; sorting
  compares texts, as a sort of strings does. Each walk keeps a stack of its
  own and calls itself nowhere, so no depth of a thing overflows a thread's
  stack. The text of a number within `softland.store.act/max-number-bits`
  is made by the JVM, 6 ms for one of 65,535 digits, and the zeros of a
  decimal go out in 4 ms for 65,533 of them (`softland.store.act/stripped`;
  JDK 21, Sid's desktop, 13 December 2026).

  Limit. A sequence with no end does not come back from it. A thing that
  came off a depot has an end."
  (:require [softland.store.act :as act])
  (:import [clojure.lang BigInt]
           [java.math BigDecimal BigInteger]
           [java.nio.charset StandardCharsets]
           [java.util ArrayList Arrays Comparator]))

(def max-depth
  "A part inside more collections is written as #too-deep. A value of the
  form is inside `softland.store.act/max-depth` collections at most, and it
  sits in four at most: a kind's payload, an entry, the act's `:facts`, the
  act. So each thing that a check accepts is written out whole, and so is
  each thing within the door's ceiling on depth
  (`softland.store.door.ceilings`)."
  (+ act/max-depth 4))

(def ^:private hex-digits
  "0123456789abcdef")

(defn hex
  "Two lower-case digits for each byte. What must hold: x is a byte array."
  [x]
  (let [^bytes b x
        sb (StringBuilder. (* 2 (alength b)))]
    (dotimes [i (alength b)]
      (let [v (bit-and 0xff (aget b i))]
        (.append sb (.charAt ^String hex-digits (bit-shift-right v 4)))
        (.append sb (.charAt ^String hex-digits (bit-and v 0xf)))))
    (.toString sb)))

(defn escape-of
  "The text that stands for a character in a string as Clojure prints it to
  be read back, `clojure.core/char-escape-string`: seven characters, each
  of them ASCII, are written as two; nil for every other. A test of the
  character's code, so that a string is read with no lookup for each of its
  characters (the door's proof holds it to `char-escape-string` for every
  UTF-16 unit)."
  ^String [^long c]
  (cond
    (== c 34) "\\\""
    (== c 92) "\\\\"
    (>= c 32) nil
    (== c 10) "\\n"
    (== c 9) "\\t"
    (== c 13) "\\r"
    (== c 12) "\\f"
    (== c 8) "\\b"
    :else nil))

(defn- quoted
  "In double quotes, escaped as Clojure prints a string that is to be read
  back. It does not use the printer, so no binding of a print var changes
  the text. The runs between two characters that are escaped are copied
  whole: the text of a string of 24 MiB is made in some tens of
  milliseconds, where a lookup for each character took 400 (A2, N3)."
  [x]
  (let [^String s x
        n (.length s)
        sb (StringBuilder. (+ 2 n))]
    (.append sb \")
    (loop [i 0 from 0]
      (if (< i n)
        (if-let [escaped (escape-of (int (.charAt s i)))]
          (do (.append sb s (int from) (int i))
              (.append sb escaped)
              (recur (inc i) (inc i)))
          (recur (inc i) from))
        (.append sb s (int from) (int n))))
    (.append sb \")
    (.toString sb)))

(defn- double-text
  "The JDK's `Double/toString`, which since JDK 19 is the shortest text
  that reads back as the same double: the store requires JDK 21 or later
  (`src-store/README.md`), this namespace does not load where 2e23 is
  written otherwise (`check-double-text!`), and the door's proof pins the
  texts of fifteen doubles, 2e23 among them. Zero of either sign is `0.0`."
  [x]
  (let [d (double x)]
    (cond
      (Double/isNaN d) "#double \"NaN\""
      (Double/isInfinite d) (if (pos? d) "#double \"Infinity\"" "#double \"-Infinity\"")
      (zero? d) "0.0"
      :else (Double/toString d))))

(defn check-double-text!
  "Throws unless `write`, given 2e23, writes `2.0E23`, as `Double/toString`
  has since JDK 19; nil when it does. A JDK before 19 writes it
  `1.9999999999999998E23`, another text of the same double, so a store on
  such a JVM would sign and keep other digests than one on JDK 21. JDK 17
  and 18 load these files, so this namespace asks the JVM as it loads, and
  a store on such a JVM does not start (RA2, Break 7). It tests what the
  JVM writes, not its version's number."
  [write]
  (let [written (write 2.0E23)]
    (when-not (= "2.0E23" written)
      (throw (ex-info (str "This JVM writes the double 2e23 as " written ", not 2.0E23: the store's one text of "
                           "a double is the JVM's Double/toString as JDK 19 and later write it, and the store "
                           "requires JDK 21 or later (src-store/README.md).")
                      {:written written :java-version (System/getProperty "java.version")})))))

(check-double-text! (fn [d] (Double/toString (double d))))

(defn- scalar-text
  "What must hold: x is no collection and no run of bytes."
  [x]
  (cond
    (nil? x) "nil"
    (true? x) "true"
    (false? x) "false"
    (string? x) (quoted x)
    (keyword? x) (if (act/readable-keyword? x)
                   (str x)
                   (str "#keyword " (if-let [n (namespace x)] (quoted n) "nil") " " (quoted (name x))))
    (uuid? x) (str "#uuid \"" x "\"")
    (int? x) (Long/toString (long x))
    (act/too-long-a-number? x) "#number-too-long"
    (instance? BigInt x) (str (.toBigInteger ^BigInt x) "N")
    (instance? BigInteger x) (str x "N")
    (instance? Double x) (double-text x)
    (decimal? x) (str (act/stripped x) "M")
    :else (str "#other " (.getName (class x)))))

(defn- written-whole?
  "True when the text of x holds what x holds. A decimal is not, since its
  text leaves out its trailing zeros; nor is a number that is written as
  #number-too-long, or a thing of any class that the text writes as #other.
  What must hold: x is no collection and no run of bytes."
  [x]
  (boolean (or (nil? x) (boolean? x) (string? x) (keyword? x) (uuid? x) (int? x)
               (instance? Double x)
               (and (or (instance? BigInt x) (instance? BigInteger x))
                    (not (act/too-long-a-number? x))))))

(defn- none
  "The third function of `feed` that takes nothing: what `text` hands."
  [_ _]
  nil)

;; ------------------------------------------------- a text made, in its pieces
;;
;; The text of a part, made once, is one of four. A String: the whole text
;; of a part that is no collection and whose text holds what it holds. A
;; `Held`: a part whose text does not (#too-deep, a record, #other, a
;; decimal). A `Run`: a run of bytes. A `Made`: a collection, with the texts
;; of its parts in the order of its own text.

(deftype ^:private Held [x ^String text])

(deftype ^:private Run [^bytes b ^objects hex-text])
;; `hex-text` keeps the text of the bytes once it is made, and its prefix.

(deftype ^:private Made [kind ^String open ^objects parts ^String close ^objects first-held
                         ^String prefix whole held runs])
;; `kind` is :seq for a vector and a list, :map or :set. `parts` are the
;; texts of the parts in the order of the text; of a map, key, value, key,
;; value. `first-held` gives the order of the walk where it is not the order
;; of the text: of a map, its keys as the map gives them, whose held parts
;; come before the map's text and before those of its values; of a set, its
;; parts as the set gives them; nil for a :seq. `prefix` is the beginning
;; of the text, `prefix-length` characters at most, and `whole` is true
;; when it is the whole text. `held` is true when a part inside it is a
;; `Held`, and `runs` when one is a `Run`. A collection whose whole text is
;; its prefix and holds neither is made as a String, its text.

(defn- run-head
  ^String [^Run r]
  (str "#bytes " (alength ^bytes (.-b r)) " "))

(defn- run-text
  "The bytes as hex in double quotes, as the text as a string has them; made
  once for each run."
  ^String [^Run r]
  (let [^objects cache (.-hex-text r)]
    (or (aget cache 0)
        (let [s (quoted (hex (.-b r)))]
          (aset cache 0 s)
          s))))

(def ^:private prefix-length
  "How much of the beginning of a text that is made is kept beside it, so
  that most comparisons of two such texts read no more than that."
  64)

(defn- prefix-of
  "The beginning of a made text: the whole text of a String and of a `Held`,
  `prefix-length` characters at most of another."
  ^String [t]
  (cond
    (string? t) t
    (instance? Held t) (.-text ^Held t)
    (instance? Made t) (.-prefix ^Made t)
    :else (let [^objects cache (.-hex-text ^Run t)]
            (or (aget cache 1)
                (let [whole (str (run-head t) (run-text t))
                      p (if (<= (.length whole) (long prefix-length)) whole (subs whole 0 prefix-length))]
                  (aset cache 1 p)
                  p)))))

(defn- whole?
  "True when `prefix-of` gives the whole text."
  [t]
  (cond
    (string? t) true
    (instance? Held t) true
    (instance? Made t) (boolean (.-whole ^Made t))
    :else (< (+ (.length (run-head t)) (.length (run-text t))) (inc (long prefix-length)))))

(defn- append-prefix!
  "Appends to a prefix in the making as much of s as it has room for."
  [^StringBuilder sb ^String s]
  (let [room (- (long prefix-length) (.length sb))]
    (when (pos? room)
      (.append sb s 0 (int (min room (.length s)))))))

(defn- held-inside?
  [t]
  (or (instance? Held t) (and (instance? Made t) (boolean (.-held ^Made t)))))

(defn- runs-inside?
  [t]
  (or (instance? Run t) (and (instance? Made t) (boolean (.-runs ^Made t)))))

(defn- made-text
  "A collection's made text, with its prefix; a String, its text, for one
  whose text is no longer than the prefix and holds no `Held` and no
  `Run`."
  [kind ^String open ^objects parts ^String close first-held]
  (let [sb (StringBuilder.)
        n (alength parts)
        any? (fn [inside?] (loop [i 0]
                             (cond
                               (== i n) false
                               (inside? (aget parts i)) true
                               :else (recur (inc i)))))
        held (any? held-inside?)
        runs (any? runs-inside?)]
    (append-prefix! sb open)
    (loop [i 0 total (.length open) whole true]
      (if (and (< i n) (or whole (< (.length sb) (long prefix-length))))
        (let [t (aget parts i)
              p (prefix-of t)
              total (+ total (if (pos? i) 1 0) (.length p))]
          (when (pos? i) (append-prefix! sb " "))
          (append-prefix! sb p)
          (recur (inc i) total (and whole (whole? t) (<= total (long prefix-length)))))
        (let [whole (and whole (== i n) (<= (+ total (.length close)) (long prefix-length)))]
          (when (== i n) (append-prefix! sb close))
          (if (and whole (not held) (not runs))
            (.toString sb)
            (Made. kind open parts close first-held (.toString sb) whole held runs)))))))

(defn- leaf
  "The text of x, a part inside `depth` collections, when x is a leaf of the
  walk: a String, a `Held` or a `Run`. nil for a collection whose parts the
  walk takes."
  [x depth]
  (cond
    (> (long depth) (long max-depth)) (Held. x "#too-deep")
    (bytes? x) (Run. x (object-array 2))
    (vector? x) nil
    (record? x) (Held. x (scalar-text x))
    (map? x) nil
    (set? x) nil
    (sequential? x) nil
    (written-whole? x) (scalar-text x)
    :else (Held. x (scalar-text x))))

(defn- kind-of
  "What must hold: `leaf` gave nil for x."
  [x]
  (cond
    (vector? x) :vector
    (map? x) :map
    (set? x) :set
    :else :list))

;; --------------------------------------------------------- reading a made text

(deftype ^:private At [^Made made ^ints at])
;; A collection's text half read: `at` holds the next part, and 1 when a
;; space comes before it.

(defn- next-piece!
  "The next piece of the text that `stack` holds, or nil at its end. The
  stack holds texts made and `At`s."
  [^ArrayList stack]
  (loop []
    (if (.isEmpty stack)
      nil
      (let [top-index (dec (.size stack))
            top (.get stack top-index)]
        (cond
          (instance? At top)
          (let [^At a top
                ^Made made (.-made a)
                ^ints at (.-at a)
                ^objects parts (.-parts made)
                i (aget at 0)]
            (cond
              (== i (alength parts)) (do (.remove stack (int top-index)) (.-close made))
              (== 1 (aget at 1)) (do (aset at 1 (int 0)) " ")
              :else (do (aset at 0 (int (inc i)))
                        (aset at 1 (int 1))
                        (.add stack (aget parts i))
                        (recur))))

          (instance? Made top)
          (do (.set stack (int top-index) (At. top (int-array 2)))
              (.-open ^Made top))

          (instance? Held top)
          (do (.remove stack (int top-index)) (.-text ^Held top))

          (instance? Run top)
          (do (.set stack (int top-index) (run-text top))
              (run-head top))

          :else
          (do (.remove stack (int top-index)) top))))))

(defn- compare-by-pieces
  "The two texts compared as `compare-texts` says, walked piece by piece.
  Where a piece of each meets, the run of UTF-16 units that both still
  hold is compared at once by the JDK, and the walk goes past it when the
  two are alike; where they differ, the JDK's `String.compareTo` of the two
  runs, which are of one length, gives the order of the first unit that
  differs. A substring that is a whole piece is that piece, and is not
  copied. So two texts alike for a long run cost a few calls of the JDK for
  each piece, not a step of this loop for each unit: a set of 32,718
  vectors of one string alike but for the last six of 761 letters took the
  door 0.67 s with a step for each unit, and 0.15 to 0.18 s with this (RA2, Break 1;
  A2's report, part 3)."
  [a b]
  (let [sa (doto (ArrayList.) (.add a))
        sb (doto (ArrayList.) (.add b))]
    (loop [^String pa (next-piece! sa) ia 0
           ^String pb (next-piece! sb) ib 0]
      (cond
        (and pa (== ia (.length pa))) (recur (next-piece! sa) 0 pb ib)
        (and pb (== ib (.length pb))) (recur pa ia (next-piece! sb) 0)
        (nil? pa) (if (nil? pb) 0 -1)
        (nil? pb) 1
        :else (let [n (min (- (.length pa) ia) (- (.length pb) ib))]
                (if (.regionMatches pa (int ia) pb (int ib) (int n))
                  (recur pa (+ ia n) pb (+ ib n))
                  (.compareTo (.substring pa (int ia) (int (+ ia n)))
                              (.substring pb (int ib) (int (+ ib n))))))))))

(defn- compare-texts
  "The texts of two made texts compared as two strings are: by their UTF-16
  units, and a text before every longer text that it begins. It reads the
  two prefixes, and walks the two texts from their beginning only where
  both go on past prefixes that are one."
  [a b]
  (let [pa (prefix-of a)
        pb (prefix-of b)
        wa (whole? a)
        wb (whole? b)]
    (if (and wa wb)
      (.compareTo pa pb)
      (let [la (.length pa)
            lb (.length pb)
            n (min la lb)]
        (cond
          (not (.regionMatches pa 0 pb 0 n)) (.compareTo pa pb)
          (and wa (== la n)) -1
          (and wb (== lb n)) 1
          :else (compare-by-pieces a b))))))

(def ^:private by-text
  (reify Comparator
    (compare [_ a b] (compare-texts a b))))

(def ^:private by-key-text
  "Of two entries, each an array whose first item is the text of the key."
  (reify Comparator
    (compare [_ a b] (compare-texts (aget ^objects a 0) (aget ^objects b 0)))))

(def ^:private by-value-text
  "Of two entries whose values have their texts made, in the third item."
  (reify Comparator
    (compare [_ a b] (compare-texts (aget ^objects a 2) (aget ^objects b 2)))))

(def ^:private by-key-then-value-text
  "Of two entries whose keys and values have their texts made, in the first
  and third items."
  (reify Comparator
    (compare [_ a b] (let [by-key (compare-texts (aget ^objects a 0) (aget ^objects b 0))]
                       (if (zero? by-key)
                         (compare-texts (aget ^objects a 2) (aget ^objects b 2))
                         by-key)))))

;; ------------------------------------------------------------ making a text

(def ^:private no-value
  "In the frame of a map: no value waits after the key that came."
  (Object.))

(defn- frame
  "What `made` keeps of a collection that it is inside: its kind, what is
  left of its parts (of a map, of its entries), the texts made of the parts
  that came, the depth of its parts, and in a map the value that comes after
  the key that came."
  [x depth]
  (object-array [(kind-of x) (seq x) (ArrayList.) (inc (long depth)) no-value]))

(defn- made-of
  "The made text of a collection, from the made texts of its parts in the
  order in which it gives them."
  [kind ^ArrayList done]
  (case kind
    :vector (made-text :seq "[" (.toArray done) "]" nil)
    :list (made-text :seq "(" (.toArray done) ")" nil)
    :set (let [in-order (.toArray done)
               sorted (aclone in-order)]
           (Arrays/sort sorted ^Comparator by-text)
           (made-text :set "#{" sorted "}" in-order))
    :map (let [n (quot (.size done) 2)
               keys-in-order (object-array n)
               entries (object-array n)]
           (dotimes [i n]
             (let [k (.get done (* 2 i))
                   v (.get done (inc (* 2 i)))]
               (aset keys-in-order i k)
               (aset entries i (object-array [k nil v]))))
           (Arrays/sort entries ^Comparator by-key-then-value-text)
           (let [parts (object-array (* 2 n))]
             (dotimes [i n]
               (let [^objects e (aget entries i)]
                 (aset parts (* 2 i) (aget e 0))
                 (aset parts (inc (* 2 i)) (aget e 2))))
             (made-text :map "{" parts "}" keys-in-order)))))

(defn- made
  "The text of x, a part inside `depth` collections, made once. A walk that
  keeps its own stack: a frame for each collection that it is inside."
  [x depth]
  (or (leaf x depth)
      (let [stack (ArrayList.)]
        (.add stack (frame x depth))
        (loop []
          (let [^objects top (.get stack (dec (.size stack)))
                waiting (aget top 4)
                s (aget top 1)]
            (if (or (not (identical? waiting no-value)) s)
              (let [part (cond
                           (not (identical? waiting no-value)) (do (aset top 4 no-value) waiting)
                           (identical? :map (aget top 0)) (let [e (first s)]
                                                            (aset top 1 (next s))
                                                            (aset top 4 (val e))
                                                            (key e))
                           :else (do (aset top 1 (next s)) (first s)))
                    depth (aget top 3)]
                (if-let [t (leaf part depth)]
                  (.add ^ArrayList (aget top 2) t)
                  (.add stack (frame part depth)))
                (recur))
              (let [t (made-of (aget top 0) (aget top 2))]
                (.remove stack (int (dec (.size stack))))
                (if (.isEmpty stack)
                  t
                  (do (.add ^ArrayList (aget ^objects (.get stack (dec (.size stack))) 2) t)
                      (recur))))))))))

;; ------------------------------------------------------ handing a made text

(defn- hand-text!
  "Hands the text of a made text to `take-text`, piece by piece. A run of
  bytes is in it as hex, and no part is handed to `take-held`."
  [t take-text]
  (if (or (string? t) (instance? Held t) (and (instance? Made t) (.-whole ^Made t)))
    (take-text (prefix-of t))
    (let [stack (doto (ArrayList.) (.add t))]
      (loop []
        (when-let [piece (next-piece! stack)]
          (take-text piece)
          (recur))))))

(defn- hand-held!
  "Hands each part of a made text whose text does not hold it, with its
  text, to `take-held`, in the order of the walk, and nothing else."
  [t take-held]
  (when (held-inside? t)
    (let [stack (doto (ArrayList.) (.add t))]
      (loop []
        (when-not (.isEmpty stack)
          (let [t (.remove stack (int (dec (.size stack))))]
            (cond
              (instance? Held t) (take-held (.-x ^Held t) (.-text ^Held t))
              (instance? Made t)
              (let [^Made m t
                    ^objects parts (.-parts m)]
                (case (.-kind m)
                  :seq (loop [i (dec (alength parts))]
                         (when (>= i 0) (.add stack (aget parts i)) (recur (dec i))))
                  :set (let [^objects in-order (.-first-held m)]
                         (loop [i (dec (alength in-order))]
                           (when (>= i 0) (.add stack (aget in-order i)) (recur (dec i)))))
                  :map (let [^objects keys-in-order (.-first-held m)]
                         (loop [i (dec (alength parts))]
                           (when (>= i 0) (.add stack (aget parts i)) (recur (- i 2))))
                         (loop [i (dec (alength keys-in-order))]
                           (when (>= i 0) (.add stack (aget keys-in-order i)) (recur (dec i)))))))
              :else nil)
            (recur)))))))

;; ------------------------------------------------------------------ the walk

(deftype ^:private Part [x depth])
;; A part of the thing, inside `depth` collections, whose text is not made.

(deftype ^:private Rest [s depth opening])
;; The parts of a vector or a list that are still to come, and whether the
;; next is its first.

(deftype ^:private Text [t])
;; A made text to hand as text alone: a key's, or a part of a set's.

(defn- push-entries!
  "Pushes the entries of a map, given in the order of its text as [text of
  the key, what feeds the value], so that the walk takes them in that order."
  [^ArrayList stack ^objects entries value-of]
  (.add stack "}")
  (loop [i (dec (alength entries))]
    (when (>= i 0)
      (let [^objects e (aget entries i)]
        (.add stack (value-of e))
        (.add stack " ")
        (.add stack (Text. (aget e 0)))
        (when (pos? i) (.add stack " ")))
      (recur (dec i)))))

(defn- push-texts!
  [^ArrayList stack ^objects texts close]
  (.add stack close)
  (loop [i (dec (alength texts))]
    (when (>= i 0)
      (.add stack (Text. (aget texts i)))
      (when (pos? i) (.add stack " "))
      (recur (dec i)))))

(defn- map-entries
  "The entries of a map whose parts are inside `depth` collections, in the
  order of its text: by the text of the key, and by the text of the value
  where two keys have one text. Each entry is [text of the key, the value,
  text of the value]; the text of a value is made only where its key's text
  is tied, and is nil elsewhere. Also the texts of the keys in the order in
  which the map gives them."
  [m depth]
  (let [entries (into [] (map (fn [e] (object-array [(made (key e) depth) (val e) nil]))) (seq m))
        keys-in-order (object-array (map (fn [^objects e] (aget e 0)) entries))
        ^objects sorted (to-array entries)
        n (alength sorted)]
    (Arrays/sort sorted ^Comparator by-key-text)
    (loop [i 0]
      (when (< i n)
        (let [j (long (loop [j (inc i)]
                        (if (and (< j n) (zero? (long (compare-texts (aget ^objects (aget sorted i) 0)
                                                                     (aget ^objects (aget sorted j) 0)))))
                          (recur (inc j))
                          j)))]
          (when (< 1 (- j i))
            (loop [k i]
              (when (< k j)
                (let [^objects e (aget sorted k)]
                  (aset e 2 (made (aget e 1) depth)))
                (recur (inc k))))
            (Arrays/sort sorted (int i) (int j) ^Comparator by-value-text))
          (recur j))))
    [keys-in-order sorted]))

(defn- feed-leaf!
  "Hands a part of the thing, inside `depth` collections, when it is a leaf
  of the walk, as `leaf` knows one, and gives true; gives false for a
  collection whose parts the walk takes."
  [x depth take-text take-bytes take-held]
  (cond
    (> (long depth) (long max-depth)) (do (take-held x "#too-deep") (take-text "#too-deep") true)
    (bytes? x) (do (take-text (str "#bytes " (alength ^bytes x) " "))
                   (take-bytes x)
                   true)
    (vector? x) false
    (record? x) (let [t (scalar-text x)] (take-held x t) (take-text t) true)
    (map? x) false
    (set? x) false
    (sequential? x) false
    :else (let [t (scalar-text x)]
            (when-not (written-whole? x) (take-held x t))
            (take-text t)
            true)))

(defn- feed-part!
  "One part of the thing whose text is not made, inside `depth`
  collections."
  [x depth ^ArrayList stack take-text take-bytes take-held]
  (when-not (feed-leaf! x depth take-text take-bytes take-held)
    (let [depth (long depth)]
      (cond
        (vector? x) (do (take-text "[")
                        (.add stack "]")
                        (.add stack (Rest. x (inc depth) true)))
        (map? x) (let [[keys-in-order entries] (map-entries x (inc depth))]
                   (dotimes [i (alength ^objects keys-in-order)]
                     (hand-held! (aget ^objects keys-in-order i) take-held))
                   (take-text "{")
                   (push-entries! stack entries
                                  (fn [^objects e] (or (aget e 2) (Part. (aget e 1) (inc depth))))))
        (set? x) (do (take-text "#{")
                     (let [^objects in-order (object-array (map #(made % (inc depth)) x))
                           sorted (aclone in-order)]
                       (dotimes [i (alength in-order)]
                         (hand-held! (aget in-order i) take-held))
                       (Arrays/sort sorted ^Comparator by-text)
                       (push-texts! stack sorted "}")))
        :else (do (take-text "(")
                  (.add stack ")")
                  (.add stack (Rest. x (inc depth) true)))))))

(defn- feed-made!
  "A made text, handed whole: as `feed-part!` hands the part whose text it
  is."
  [t ^ArrayList stack take-text take-bytes take-held]
  (cond
    (string? t) (take-text t)
    (instance? Held t) (do (take-held (.-x ^Held t) (.-text ^Held t)) (take-text (.-text ^Held t)))
    (instance? Run t) (do (take-text (run-head t)) (take-bytes (.-b ^Run t)))
    :else
    (let [^Made m t
          ^objects parts (.-parts m)]
      (case (.-kind m)
        :seq (do (take-text (.-open m))
                 (.add stack (.-close m))
                 (loop [i (dec (alength parts))]
                   (when (>= i 0)
                     (.add stack (aget parts i))
                     (when (pos? i) (.add stack " "))
                     (recur (dec i)))))
        :set (do (take-text "#{")
                 (let [^objects in-order (.-first-held m)]
                   (dotimes [i (alength in-order)]
                     (hand-held! (aget in-order i) take-held)))
                 (push-texts! stack parts "}"))
        :map (let [^objects keys-in-order (.-first-held m)
                   n (quot (alength parts) 2)
                   entries (object-array n)]
               (dotimes [i (alength keys-in-order)]
                 (hand-held! (aget keys-in-order i) take-held))
               (take-text "{")
               (dotimes [i n]
                 (aset entries i (object-array [(aget parts (* 2 i)) (aget parts (inc (* 2 i)))])))
               (push-entries! stack entries (fn [^objects e] (aget e 1))))))))

(defn- feed*
  "The walk. It keeps a stack of its own. It can throw, for a thing that
  throws when it is read."
  [x depth take-text take-bytes take-held]
  (let [stack (ArrayList.)]
    (.add stack (Part. x depth))
    (loop []
      (when-not (.isEmpty stack)
        (let [task (.remove stack (int (dec (.size stack))))]
          (cond
            (instance? Part task)
            (feed-part! (.-x ^Part task) (.-depth ^Part task) stack take-text take-bytes take-held)

            (instance? Rest task)
            (let [^Rest r task
                  depth (.-depth r)]
              (loop [s (seq (.-s r))
                     opening (.-opening r)]
                (when s
                  (let [x (first s)]
                    (when-not opening (take-text " "))
                    (if (feed-leaf! x depth take-text take-bytes take-held)
                      (recur (next s) false)
                      (do (.add stack (Rest. (rest s) depth false))
                          (.add stack (Part. x depth))))))))

            (instance? Text task)
            (hand-text! (.-t ^Text task) take-text)

            :else
            (feed-made! task stack take-text take-bytes take-held))
          (recur))))))

(defn feed
  "Gives the one text of a thing piece by piece, in order. `take-text` is
  called with each piece that is text; `take-bytes` with each run of bytes
  that the thing holds, the array itself, right after the piece `#bytes n `.
  The text as a string has the bytes as hex in double quotes at that point;
  a digest takes the bytes as they are. One walk feeds both, so the two
  cannot drift apart. A piece is never a part of the text of a string, a
  keyword or another part that is no collection: that text is in one piece.
  The text of a key of a map, and of a part of a set, has a run of bytes in
  it as hex, as the text as a string has it.

  `take-held`, when it is given, is called with each part whose text does
  not hold what the part holds, and with that part's text, as the one text
  writes it there, before the text is handed: a part inside more than
  `max-depth` collections, a record, a thing of a class that the text
  writes as #other, a decimal. It is called once for each such part, in
  the order of the walk, and with no part inside one that it was called
  with: the text does not walk into it. The order of the walk:
  the parts of a map's keys, in the order in which the map gives its keys,
  before the map's text, and then the parts of its values in the order of
  the text; the parts of a set's parts in the order in which the set gives
  them, after `#{`.

  It can throw, for a thing that throws when it is read. `text` and
  `softland.store.door.digest/digest` turn a throw into #unreadable."
  ([x take-text take-bytes]
   (feed x take-text take-bytes none))
  ([x take-text take-bytes take-held]
   (feed* x 0 take-text take-bytes take-held)
   nil))

(defn feed-part
  "The walk of `feed` for one part of a thing. `depth` is the number of
  collections around the part in the thing, so the pieces are the part's
  text inside the thing's one text: a part deeper than `max-depth`
  collections is written #too-deep as it is there. It can throw, as `feed`
  can."
  [x depth take-text take-bytes take-held]
  (feed* x depth take-text take-bytes take-held)
  nil)

(defn text
  "It never throws: a thing that throws while it is read has the text
  #unreadable."
  [x]
  (try (let [sb (StringBuilder.)]
         (feed* x 0
                (fn [^String s] (.append sb s))
                (fn [b] (.append sb (quoted (hex b))))
                none)
         (.toString sb))
       (catch Throwable _ "#unreadable")))

(defn utf8
  [x]
  (.getBytes ^String (text x) StandardCharsets/UTF_8))

(defn- utf8-count*
  "The bytes of the UTF-8 of s, and one more for each character that
  `escape-of` writes as two when `escapes?`."
  ^long [^String s escapes?]
  (let [n (.length s)]
    (loop [i 0 total 0]
      (if (>= i n)
        total
        (let [c (.charAt s i)
              code (int c)]
          (cond
            (< code 0x80) (recur (inc i) (if (and escapes? (escape-of code)) (+ total 2) (inc total)))
            (< code 0x800) (recur (inc i) (+ total 2))
            (Character/isHighSurrogate c)
            (if (and (< (inc i) n) (Character/isLowSurrogate (.charAt s (inc i))))
              (recur (+ i 2) (+ total 4))
              (recur (inc i) (inc total)))
            (Character/isLowSurrogate c) (recur (inc i) (inc total))
            :else (recur (inc i) (+ total 3))))))))

(defn utf8-count
  "How many bytes the UTF-8 of a string has, the length of what
  `String.getBytes` gives for UTF-8, with no array made. Half of a surrogate
  pair that stands alone counts 1: the JVM writes it as `?`. What must
  hold: x is a String."
  [x]
  (utf8-count* x false))

(defn quoted-count
  "How many bytes the UTF-8 of a string's text has, in its quotes and with
  each character that is escaped written as two, with no text made: the
  door's ceilings count a string by it (`softland.store.door.ceilings`).
  What must hold: x is a String."
  [x]
  (+ 2 (utf8-count* x true)))

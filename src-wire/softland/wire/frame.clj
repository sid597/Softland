(ns softland.wire.frame
  "One frame of the wire: the text of one EDN form, read and written. Pure
  code. Neither `read-one` nor `write` throws.

  The values of the store are keywords, UUIDs, sets and numbers of any
  width (src-store/MODEL.md, \"The words\"), so the wire carries EDN, as
  text. A client that speaks JSON, an agent's harness among them, carries
  that text inside its own form.

  What is read. A frame is a text that `write` could have written. Of the
  forms that begin with `#`, `write` makes two of the values that the door
  takes, `#uuid` and `#{` (`written-hash-forms`), and it makes no metadata;
  so a text that holds any other form that begins with `#`, or a `^`, is no
  frame: `#:`, `#_`, `##`, `#inst` and every tag but `uuid` among them.
  This turns the scan round (RC1b, the first break): it used to pass what
  EDN's reader reads and refuse each costly case of it in turn; now it
  passes what the writer makes and refuses the rest, so a quirk of the
  reader that nobody has found yet is turned away with the ones found
  (`#:`, whose namespace the reader puts on every key of a map, held a
  thread for 8 s). The text is then read by `clojure.edn` and nothing
  else: no code is evaluated. A text holds exactly one form; anything after
  it but blank space is turned away, so that a frame cannot carry a second
  thing past the check. A text that is nested so deep that the reader runs
  out of stack is turned away as no EDN.

  A text that a person typed by hand is not a frame: a tool may read it
  more freely, and then writes it as the wire does, and holds what it
  wrote to the rules of a frame (`softland.command.main`, `send`).

  A form that holds a string, a keyword, a symbol or a character with
  half of a surrogate pair alone is no frame. EDN's reader makes one from a
  `\\u` escape inside a text that is itself whole UTF-8; such a text has
  no UTF-8 of its own, so no frame that held it could be written to the
  line (the JDK's client refuses to send one), Auth does not take it, and a
  depot would keep `?` in its place.

  What a read may cost. The bytes of a frame do not bound the time that
  reading it takes. EDN reads a run of digits as one number, and the JVM
  makes a number of n digits in time that grows with n times n; a decimal
  whose digits end in many zeros costs the same again when a set or a map
  hashes it; and a ratio is reduced as it is read. So one pass over the text
  (`token-fault`) comes before the reader, and a text that breaks one of
  these is no frame:

  - a token outside a string has at most `max-token-chars` characters;
  - a number has at most `max-number-chars`, whatever its form: a whole
    number, a decimal, one in hex, in octal or in another base;
  - a decimal's digits end in at most `max-decimal-zeros` zeros;
  - a number holds no `/`: a ratio is no value of the store's.

  Each turns away only what the door or the act's form does, so no act that
  a gate takes, and no query that finds a thing, is turned away by one. A string is held to
  none of them: EDN reads a string in time that grows with its length
  alone, and a string is as long as a value can be.

  The pass takes a text apart as EDN's reader does (`scan`), so that
  nothing hides a number or a form from it: a number ends at a `#` and a
  symbol does not, and a `#` inside a keyword or a symbol begins no form.

  What is not bounded here. The size: a face tests the bytes of a frame
  against the bounds of `softland.wire.words` before it reads one. And how
  many tokens a frame holds: a `:send-all` of many acts holds more than one
  act can, small tokens are read in time that grows with the bytes alone,
  and the bytes are bounded."
  (:require [clojure.edn :as edn]
            [softland.store.act :as act]
            [softland.store.door.ceilings :as ceilings]
            [softland.store.door.declaration :as declaration])
  (:import [java.io PushbackReader StringReader]))

(def max-token-chars
  "How many characters one token of a frame can have outside a string: the
  store's bound on the text of one token of a value
  (`softland.store.door.declaration/max-token-text`). A keyword can be as
  long as that; a number is held to `max-number-chars`."
  declaration/max-token-text)

(def max-number-chars
  "How many characters a number of a frame can have, its sign, its base, its
  point, its exponent and its `N` or `M` among them. The door takes a whole
  number, or a decimal's digits, of 256 bits at most
  (`softland.store.door.ceilings`, `:number-bits`). The longest way to
  write 256 bits is in base 2, `-2r` and 256 digits, 259 characters and one
  for the sign; in base 10 they are 78. So a longer number is over the
  door's ceiling, or is padded with zeros that its writer can leave out, as
  `write` does. Before this bound one frame of 64 KiB, with no credential,
  held a thread for 110 ms with one number in base 36, and a frame of 50
  such numbers for 5.3 s (RC1; `run-5/callers-report.md`)."
  300)

(def max-decimal-zeros
  "How many zeros the digits of a decimal can end in: the door's ceiling
  (`softland.store.door.ceilings`, `:trailing-zeros`), read from it, so
  that the wire and the door agree. Clojure hashes a decimal by its digits
  with the zeros at their end stripped, and the JDK strips them in time
  that grows with their square: 0.9 s for one decimal of 65,533 zeros
  (`R4/review-fix-branches.md`, S-1). EDN's reader builds each set and each
  map of a frame as it reads it, and hashes each part as it puts it in, so
  such a decimal costs that time before any check of the store. The door
  turns away a decimal over this ceiling (law 49), so no act that a gate
  takes, and no query that finds a thing, holds one. The same number in
  its normal form, `1E+10000M` for a 1 and 10,000 zeros, ends in none."
  (:trailing-zeros ceilings/ceilings))

(def written-hash-forms
  "The forms that begin with `#` that `write` makes of a value that the door
  takes (`softland.store.act/value?`), each as its head: `#uuid`, which a
  UUID prints as before its text in a string, and `#{`, a set. Every other
  value of the store prints with no `#` in front of a form: nil, a yes or a
  no, a string, a keyword, a whole number, a decimal, a double that is a
  number, a vector and a map. What else prints with one is no value of the
  store: a double that is no number (`##NaN`, `##Inf`), an instant
  (`#inst`), a pattern, a record, a var and any other object. `write` binds
  `*print-namespace-maps*` and `*print-meta*` off, so it makes no `#:` and
  no `^`. The wire's pure proof holds this set to what `write` makes of
  values at random."
  #{"#uuid" "#{"})

(def ^:private enders
  "For each ASCII code, whether EDN's reader ends every token at it: blank
  space, a comma, and each character that begins a form of its own. `#` is
  not among them, since a symbol goes on through it (`token-end`), and `'`
  begins no form in EDN."
  (let [t (boolean-array 128)]
    (dotimes [c 128]
      (aset t c (or (Character/isWhitespace (int c)) (<= 0 (.indexOf ",\";^()[]{}\\" (int c))))))
    t))

(defn- ends-a-token?
  [^long ch]
  (if (< ch 128)
    (aget ^booleans enders ch)
    (Character/isWhitespace (int ch))))

(defn- begins-a-number?
  "Whether EDN's reader reads a number from `i`: at a digit, or at a sign
  with a digit right after it. A digit is what Java calls one, as the
  reader asks."
  [^String text ^long i]
  (let [ch (int (.charAt text i))]
    (or (Character/isDigit ch)
        (and (or (== 43 ch) (== 45 ch))
             (< (inc i) (.length text))
             (Character/isDigit (int (.charAt text (inc i))))))))

(defn- token-end
  "Where the token that goes on at `i` ends. A number ends at a `#`; a
  symbol, a keyword and a character go on through it."
  ^long [^String text ^long i number?]
  (let [n (.length text)]
    (loop [i i]
      (if (< i n)
        (let [ch (long (int (.charAt text i)))]
          (if (or (ends-a-token? ch) (and number? (== 35 ch)))
            i
            (recur (inc i))))
        i))))

(defn- string-end
  "The index of the `\"` that ends the string that goes on at `i`, the next
  one that no `\\` escapes; the length of the text when none does."
  ^long [^String text ^long i]
  (let [n (.length text)]
    (loop [i i]
      (if (< i n)
        (let [ch (int (.charAt text i))]
          (cond
            (== 34 ch) i
            (== 92 ch) (recur (+ i 2))
            :else (recur (inc i))))
        n))))

(defn- comment-end
  "Where the comment that goes on at `i` ends: at the end of its line."
  ^long [^String text ^long i]
  (let [n (.length text)]
    (loop [i i]
      (if (< i n)
        (let [ch (int (.charAt text i))]
          (if (or (== 10 ch) (== 13 ch)) i (recur (inc i))))
        i))))

(defn- scan
  "One pass over a text, which takes it apart as EDN's reader does, and
  hands each token to `seen` as `(seen start end number?)`: the token is
  `[start, end)` of the text, and `number?` says whether the reader reads
  it as a number. Each form that begins with a `#` or a `^` where a token
  could begin is handed on too, before what follows it, as
  `(seen start end :dispatch)`: `[start, end)` is its head, the `#` and
  the tag after it, or the `#` and the one character after it, or the `^`.
  Gives the first value of `seen` that is not nil, and stops there; nil
  when it gives none.

  - A string is passed over, and so is a comment. The rest of a string that
    does not end is handed on as one token that is no number.
  - The character after a `\\` outside a string begins a token, whatever it
    is: `\\\"` begins no string, and `\\1` no number.
  - After a `#`, the reader reads a form from its start, but for a tag,
    which is a symbol. The second character of `#_`, of `#:` and of `##`
    belongs to the `#`: in `#_1` and in `#:1` the reader reads the number 1.

  A text that the reader gives up on, it can go on with: so it hands on
  what the reader reads, and then perhaps more."
  [^String text seen]
  (let [n (.length text)]
    (loop [i 0]
      (when (< i n)
        (let [ch (long (int (.charAt text i)))]
          (cond
            (== 34 ch)
            (let [end (string-end text (inc i))]
              (if (< end n)
                (recur (inc end))
                (seen (min n (inc i)) n false)))

            (== 59 ch) (recur (comment-end text i))

            (== 92 ch)
            (when (< (inc i) n)
              (let [end (token-end text (+ i 2) false)]
                (or (seen (inc i) end false) (recur end))))

            (== 35 ch)
            (let [after (if (< (inc i) n) (long (int (.charAt text (inc i)))) -1)]
              (cond
                (Character/isLetter (int after))
                (let [end (token-end text (inc i) false)]
                  (or (seen i end :dispatch) (seen (inc i) end false) (recur end)))
                :else
                (or (seen i (min n (+ i 2)) :dispatch)
                    (if (or (== 95 after) (== 58 after) (== 35 after)) (recur (+ i 2)) (recur (inc i))))))

            (== 94 ch) (or (seen i (inc i) :dispatch) (recur (inc i)))

            (ends-a-token? ch) (recur (inc i))

            :else
            (let [number? (begins-a-number? text i)
                  end (token-end text (inc i) number?)]
              (or (seen i end number?) (recur end)))))))))

(defn longest-token
  "The length of the longest token of a text that EDN's reader can read
  outside a string (`scan`)."
  [^String text]
  (let [longest (long-array 1)]
    (scan text (fn [start end kind]
                 (when-not (= :dispatch kind)
                   (aset longest 0 (max (aget longest 0) (- (long end) (long start)))))
                 nil))
    (aget longest 0)))

(defn decimal-zeros
  "How many zeros the digits of a decimal end in, when the token
  `[start, end)` of the text is one that EDN's reader reads as a decimal:
  an optional sign, digits, an optional point and digits, an optional
  exponent, and `M`. Nil for any other token, and for a decimal whose
  digits are all zeros: its value is zero, which Clojure hashes with no
  strip, and which the door lets through. The point is passed over:
  `100.00M` ends in four, as its unscaled value 10000 does. The exponent
  moves no digit: `1E+10000M` ends in none. It reads the token once at
  most, and one that does not begin as a number not at all."
  [^String text start end]
  (let [start (long start)
        end (long end)
        at (fn ^long [^long i] (if (< i end) (long (int (.charAt text i))) -1))
        sign? (fn [^long c] (or (== c 43) (== c 45)))
        digit? (fn [^long c] (and (<= 48 c) (<= c 57)))
        first-digit (if (sign? (at start)) (inc start) start)]
    (when (digit? (at first-digit))
      (let [digits-from (fn ^long [^long i] (loop [i i] (if (digit? (at i)) (recur (inc i)) i)))
            whole-end (digits-from first-digit)
            mantissa-end (if (== 46 (at whole-end)) (digits-from (inc whole-end)) whole-end)
            after (if (or (== 101 (at mantissa-end)) (== 69 (at mantissa-end)))
                    (let [sign-end (if (sign? (at (inc mantissa-end))) (+ 2 mantissa-end) (inc mantissa-end))
                          exponent-end (digits-from sign-end)]
                      (when (< sign-end exponent-end) exponent-end))
                    mantissa-end)]
        (when (and after (== 77 (at (long after))) (== (inc (long after)) end))
          (loop [i (dec mantissa-end) zeros 0]
            (when (<= first-digit i)
              (case (.charAt text i)
                \0 (recur (dec i) (inc zeros))
                \. (recur (dec i) zeros)
                zeros))))))))

(defn- number-fault
  "The zeros are asked for before the length, so that a decimal with too
  many is told the word that the door's ceiling has too. A scan stops at
  the first fault, so one long number at most is read for it; and a number
  too short to hold that many zeros is not asked for them."
  [^String text ^long start ^long end]
  (cond
    (and (< (long max-decimal-zeros) (- end start))
         (when-let [zeros (decimal-zeros text start end)]
           (< (long max-decimal-zeros) (long zeros))))
    :a-decimal-with-too-many-zeros

    (< (long max-number-chars) (- end start)) :a-number-too-long

    (loop [i start] (and (< i end) (or (== 47 (int (.charAt text i))) (recur (inc i))))) :a-ratio))

(defn- written-head?
  "Whether `[start, end)` of the text is the head of a form of
  `written-hash-forms`."
  [^String text ^long start ^long end]
  (and (<= (- end start) 5) (contains? written-hash-forms (subs text start end))))

(def faults
  "Why `read-one` and `read-each` turn a text away. The first five are
  `token-fault`'s, said before the text is read."
  #{:a-form-the-wire-does-not-write :a-token-too-long :a-number-too-long :a-decimal-with-too-many-zeros :a-ratio
    :not-edn :empty :more-than-one-form :an-unpaired-surrogate})

(defn token-fault
  "Why a text is no frame before it is read, or nil. One pass, which stops
  at the first:

    :a-form-the-wire-does-not-write
                        a form that begins with `#` and is not one of
                        `written-hash-forms`, or metadata, `^`: `write`
                        makes neither of a value that the door takes
    :a-token-too-long   a token outside a string of more than
                        `max-token-chars` characters, a number too
    :a-decimal-with-too-many-zeros
                        a decimal whose digits end in more than
                        `max-decimal-zeros` zeros
    :a-number-too-long  another number of more than `max-number-chars`
    :a-ratio            a number with a `/` in it. `4/2`, which EDN reads
                        as 2, is one too: nothing prints a 2 so"
  [^String text]
  (scan text (fn [start end kind]
               (cond
                 (= :dispatch kind) (when-not (written-head? text start end) :a-form-the-wire-does-not-write)
                 (< (long max-token-chars) (- (long end) (long start))) :a-token-too-long
                 kind (number-fault text (long start) (long end))))))

(defn- carried-whole?
  "True when no string, keyword, symbol or character of the form, or of the
  metadata of a part of it, holds half of a surrogate pair alone. The walk
  keeps its own stack, so a form as deep as the reader took is walked
  whole."
  [form]
  (let [whole? (fn [s] (or (nil? s) (act/well-formed-string? s)))]
    (loop [stack (list form)]
      (if-let [[x & more] (seq stack)]
        (let [more (if-let [m (meta x)] (conj more m) more)]
          (cond
            (string? x) (and (act/well-formed-string? x) (recur more))
            (or (keyword? x) (symbol? x)) (and (whole? (namespace x)) (whole? (name x)) (recur more))
            (char? x) (and (not (Character/isSurrogate (char x))) (recur more))
            (map? x) (recur (into more (mapcat identity) x))
            (coll? x) (recur (into more x))
            :else (recur more)))
        true))))

(defn- forms-of
  "Every form of a text, at most `most-forms`: [:ok [form ...]] or
  [:no why]."
  [text most-forms]
  (if-let [fault (if (string? text) (token-fault text) :not-edn)]
    [:no fault]
    (try
      (let [reader (PushbackReader. (StringReader. text))
            end (Object.)]
        (loop [forms []]
          (let [form (edn/read {:eof end} reader)]
            (cond
              (identical? end form) (if (carried-whole? forms) [:ok forms] [:no :an-unpaired-surrogate])
              (= most-forms (count forms)) [:no :more-than-one-form]
              :else (recur (conj forms form))))))
      (catch Throwable _ [:no :not-edn]))))

(defn read-one
  "Gives [:ok form], or [:no why] with why one of `faults`."
  [text]
  (let [[outcome got] (forms-of text 1)]
    (cond
      (= :no outcome) [:no got]
      (empty? got) [:no :empty]
      :else [:ok (first got)])))

(defn read-each
  "Gives [:ok [form ...]], every form of a text that holds any number of
  them one after another, in their order, or [:no why]. Each is read under
  the rules of a frame, so a form that no frame could carry is found here."
  [text]
  (forms-of text Long/MAX_VALUE))

(defn write
  "Gives the text on one line: Clojure prints a line end inside a string as
  two characters, so a stream of frames is one frame on each line. Maps
  print whole, with no shared namespace in front, so that a reader that is
  no Clojure reads them."
  [thing]
  (binding [*print-length* nil
            *print-level* nil
            *print-namespace-maps* false
            *print-meta* false
            *print-readably* true]
    (pr-str thing)))

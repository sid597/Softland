(ns softland.wire.frame
  "One frame of the wire: the text of one EDN form, read and written. Pure
  code. Neither `read-one` nor `write` throws.

  The values of the store are keywords, UUIDs, sets and numbers of any
  width (src-store/MODEL.md, \"The words\"), so the wire carries EDN, as
  text. A client that speaks JSON, an agent's harness among them, carries
  that text inside its own form.

  What is read. `clojure.edn` and nothing else: no code is evaluated, and a
  tag that EDN does not know is no form. `#uuid` and `#inst` are EDN's own.
  A text holds exactly one form; anything after it but blank space is
  turned away, so that a frame cannot carry a second thing past the check.
  A text that is nested so deep that the reader runs out of stack is turned
  away as no EDN.

  A form that holds a string, a keyword, a symbol or a character with
  half of a surrogate pair alone is no frame. EDN's reader makes one from a
  `\\u` escape inside a text that is itself whole UTF-8; such a text has
  no UTF-8 of its own, so no frame that held it could be written to the
  line (the JDK's client refuses to send one), Auth does not take it, and a
  depot would keep `?` in its place.

  What a read may cost. The bytes of a frame do not bound the time that
  reading it takes: EDN reads a long run of digits as one number, and the
  JVM makes a number of n digits in time that grows with n times n. One
  request of 1.6 million digits, with no credential, held a thread of the
  server of 20 November 2026 for 22 seconds (its review ran it). So before
  a text is read, its longest token outside a string is held to
  `max-token-chars`: a text with a longer one is no frame. The number is the
  store's own bound on the text of one token of a value, in every lane, so
  no act that a gate takes, and no query that finds a thing, is turned away
  by it. A string is not held to it: EDN reads a string in time that grows
  with its length alone, and a string is as long as a value can be. So the
  scan follows the reader where a string begins and ends (`longest-token`).
  The same scan turns away a decimal whose digits end in more zeros than
  the door lets through (`max-decimal-zeros`, `token-fault`): a token
  within the bound can still cost a second once the reader puts it in a
  set or a map.

  What is not bounded here. The size: a face tests the bytes of a frame
  against the bounds of `softland.wire.words` before it reads one."
  (:require [clojure.edn :as edn]
            [softland.store.act :as act]
            [softland.store.door.ceilings :as ceilings]
            [softland.store.door.declaration :as declaration])
  (:import [java.io PushbackReader StringReader]))

(def max-token-chars
  "How many characters one token of a frame can have outside a string: the
  store's bound on the text of one token of a value
  (`softland.store.door.declaration/max-token-text`). On the container of
  7 December 2026, EDN read a number of that many digits in 59 ms, one of
  four times as many in a second, and a string of four times as many in
  8 ms."
  declaration/max-token-text)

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

(defn- ends-a-run?
  "True for a character at which EDN's reader ends a token: blank space, a
  comma, and each character at which it ends a symbol. `#` and `'` are not
  among them: EDN reads them inside a symbol. A number ends at `#` too; the
  scan counts on past it, which only counts more."
  [ch]
  (case ch
    (\" \; \^ \( \) \[ \] \{ \} \\ \,) true
    (Character/isWhitespace (char ch))))

(defn- scan
  "One pass over a text, which follows EDN's reader where it begins and
  ends a string, a comment and a character, and hands each run of
  characters that the reader can take as one token to `seen`, as
  `(seen start end where)`: the run is `[start, end)` of the text, and
  `where` is `:outside`, `:in-a-comment`, or `:in-a-string` for the rest
  of a string that does not end. Gives the first value that `seen` gives
  that is not nil, and stops there; nil when it gives none.

  - a string, from a `\"` outside one to the next `\"` that no `\\`
    escapes, is passed over;
  - the character after a `\\` outside a string begins a run, whatever it
    is, as the reader takes it: `\\\"` begins no string;
  - a comment, from a `;` outside a string to the end of its line, begins
    no string, and its runs are handed on as if outside one.

  Where the scan could part from the reader, it hands on more: the rest of
  a string that does not end is one run."
  [^String text seen]
  (let [n (long (.length text))
        close (fn [start end where] (when (<= 0 (long start)) (seen start end where)))]
    ;; in: 0 outside a string and a comment, 1 in a string, 2 in a comment.
    ;; start: where the run under way began, or -1 when none is.
    (loop [i 0 in 0 start -1 opened 0]
      (if (== i n)
        (case (long in)
          1 (seen opened n :in-a-string)
          2 (close start n :in-a-comment)
          (close start n :outside))
        (let [ch (.charAt text i)]
          (case (long in)
            0 (if (ends-a-run? ch)
                (or (close start i :outside)
                    (case ch
                      \" (recur (inc i) 1 -1 (inc i))
                      \; (recur (inc i) 2 -1 opened)
                      \\ (if (< (inc i) n)
                            (recur (+ i 2) 0 (inc i) opened)
                            (recur (inc i) 0 -1 opened))
                      (recur (inc i) 0 -1 opened)))
                (recur (inc i) 0 (if (neg? start) i start) opened))
            1 (case ch
                \\ (recur (min n (+ i 2)) 1 -1 opened)
                \" (recur (inc i) 0 -1 opened)
                (recur (inc i) 1 -1 opened))
            (cond
              (or (= \newline ch) (= \return ch)) (or (close start i :in-a-comment) (recur (inc i) 0 -1 opened))
              (ends-a-run? ch) (or (close start i :in-a-comment) (recur (inc i) 2 -1 opened))
              :else (recur (inc i) 2 (if (neg? start) i start) opened))))))))

(defn longest-token
  "The length of the longest run of characters that EDN's reader can take
  as one token outside a string (`scan`). Where the scan could part from
  the reader, it counts: the rest of a string that does not end is one run."
  [^String text]
  (let [longest (long-array 1)]
    (scan text (fn [start end _]
                 (aset longest 0 (max (aget longest 0) (- (long end) (long start))))
                 nil))
    (aget longest 0)))

(defn decimal-zeros
  "How many zeros the digits of a decimal token end in, when the run
  `[start, end)` of the text begins a token that EDN's reader reads as a
  decimal: an optional sign, digits, an optional point and digits, an
  optional exponent, and `M`. The reader ends a number at `#`, so the
  token is the run up to its first `#`. Nil for any other run, and for a
  decimal whose digits are all zeros: its value is zero, which Clojure
  hashes with no strip, and which the door lets through. The point is
  passed over: `100.00M` ends in four, as its unscaled value 10000 does.
  The exponent moves no digit: `1E+10000M` ends in none. It reads the run
  once at most, and a run that does not begin as a number not at all."
  [^String text start end]
  (let [start (long start)
        end (long end)
        at (fn ^long [^long i] (if (< i end) (long (int (.charAt text i))) -1))
        sign? (fn [^long c] (or (== c 43) (== c 45)))
        digit? (fn [^long c] (and (<= 48 c) (<= c 57)))
        first-digit (if (sign? (at start)) (inc start) start)]
    (when (digit? (at first-digit))
      (let [end (loop [i first-digit] (cond (== i end) end (== 35 (at i)) i :else (recur (inc i))))
            digits-from (fn ^long [^long i] (loop [i i] (if (digit? (at i)) (recur (inc i)) i)))
            whole-end (digits-from first-digit)
            mantissa-end (if (== 46 (at whole-end)) (digits-from (inc whole-end)) whole-end)
            after (if (or (== 101 (at mantissa-end)) (== 69 (at mantissa-end)))
                    (let [sign-end (if (sign? (at (inc mantissa-end))) (+ 2 mantissa-end) (inc mantissa-end))
                          exponent-end (digits-from sign-end)]
                      (when (< sign-end exponent-end) exponent-end))
                    mantissa-end)]
        (when (and after (== 77 (at (long after))) (== (inc (long after)) (long end)))
          (loop [i (dec mantissa-end) zeros 0]
            (when (<= first-digit i)
              (case (.charAt text i)
                \0 (recur (dec i) (inc zeros))
                \. (recur (dec i) zeros)
                zeros))))))))

(defn token-fault
  "Why a text is no frame before it is read, or nil: `:a-token-too-long`
  for a run outside a string of more than `max-token-chars` characters
  (`longest-token`), and `:a-decimal-with-too-many-zeros` for a decimal
  token outside a string and a comment whose digits end in more than
  `max-decimal-zeros` zeros. One pass, which stops at the first."
  [^String text]
  (scan text (fn [start end where]
               (cond
                 (< (long max-token-chars) (- (long end) (long start))) :a-token-too-long
                 (and (= :outside where)
                      (when-let [zeros (decimal-zeros text start end)]
                        (< (long max-decimal-zeros) (long zeros))))
                 :a-decimal-with-too-many-zeros))))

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

(defn read-one
  "Gives [:ok form], or [:no why] with why one of `:not-edn`, `:empty`,
  `:more-than-one-form`, `:an-unpaired-surrogate` and the two of
  `token-fault`, which are said before the text is read."
  [text]
  (cond
    (not (string? text)) [:no :not-edn]
    :else
    (if-let [fault (token-fault text)]
      [:no fault]
      (try
        (let [reader (PushbackReader. (StringReader. text))
              end (Object.)
              form (edn/read {:eof end} reader)]
          (cond
            (identical? end form) [:no :empty]
            (not (identical? end (edn/read {:eof end} reader))) [:no :more-than-one-form]
            (not (carried-whole? form)) [:no :an-unpaired-surrogate]
            :else [:ok form]))
        (catch Throwable _ [:no :not-edn])))))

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

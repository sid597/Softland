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

  What is not bounded here. The size: a face tests the bytes of a frame
  against the bounds of `softland.wire.words` before it reads one."
  (:require [clojure.edn :as edn]
            [softland.store.act :as act]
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

(defn- ends-a-run?
  "True for a character at which EDN's reader ends a token: blank space, a
  comma, and each character at which it ends a symbol. `#` and `'` are not
  among them: EDN reads them inside a symbol. A number ends at `#` too; the
  scan counts on past it, which only counts more."
  [ch]
  (case ch
    (\" \; \^ \( \) \[ \] \{ \} \\ \,) true
    (Character/isWhitespace (char ch))))

(defn longest-token
  "The length of the longest run of characters that EDN's reader can take
  as one token outside a string. One pass, which follows the reader where
  it begins and ends a string, a comment and a character:

  - a string, from a `\"` outside one to the next `\"` that no `\\`
    escapes, is passed over;
  - the character after a `\\` outside a string begins a run, whatever it
    is, as the reader takes it: `\\\"` begins no string;
  - a comment, from a `;` outside a string to the end of its line, begins
    no string, and its runs count as if they were outside one.

  Where the scan could part from the reader, it counts: the rest of a
  string that does not end is one run."
  [^String text]
  (let [n (long (.length text))]
    ;; in: 0 outside a string and a comment, 1 in a string, 2 in a comment.
    (loop [i 0 in 0 run 0 longest 0 opened 0]
      (if (== i n)
        (if (== in 1) (max longest (- n opened)) (max longest run))
        (let [ch (.charAt text i)]
          (case in
            0 (if (ends-a-run? ch)
                (let [longest (max longest run)]
                  (case ch
                    \" (recur (inc i) 1 0 longest (inc i))
                    \; (recur (inc i) 2 0 longest opened)
                    \\ (if (< (inc i) n)
                         (recur (+ i 2) 0 1 longest opened)
                         (recur (inc i) 0 0 longest opened))
                    (recur (inc i) 0 0 longest opened)))
                (recur (inc i) 0 (inc run) longest opened))
            1 (case ch
                \\ (recur (min n (+ i 2)) 1 0 longest opened)
                \" (recur (inc i) 0 0 longest opened)
                (recur (inc i) 1 0 longest opened))
            (cond
              (or (= \newline ch) (= \return ch)) (recur (inc i) 0 0 (max longest run) opened)
              (ends-a-run? ch) (recur (inc i) 2 0 (max longest run) opened)
              :else (recur (inc i) 2 (inc run) longest opened))))))))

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
  [text]
  (cond
    (not (string? text)) [:no :not-edn]
    (< max-token-chars (longest-token text)) [:no :a-token-too-long]
    :else
    (try
      (let [reader (PushbackReader. (StringReader. text))
            end (Object.)
            form (edn/read {:eof end} reader)]
        (cond
          (identical? end form) [:no :empty]
          (not (identical? end (edn/read {:eof end} reader))) [:no :more-than-one-form]
          (not (carried-whole? form)) [:no :an-unpaired-surrogate]
          :else [:ok form]))
      (catch Throwable _ [:no :not-edn]))))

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

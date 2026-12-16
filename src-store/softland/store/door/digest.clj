(ns softland.store.door.digest
  "The two digests of an act (laws 29, 53, 54; `R4/shapes.md` §5). Pure
  code. The door, both gates and a maker share them, and no function
  throws. Each is SHA-256 over the UTF-8 of the one text of a thing
  (`softland.store.door.text`), and each is the whole 32 bytes.

  Law 54's digest, `digest` and `hex-of`, is of what she sent: every part
  of the thing as it arrived but the five stamps of the door and her
  signature (`softland.store.door.declaration/beside-parts`), in her own
  syntax, in no normal form. It tells a resend from another thing under
  the same act id, and is kept beside the id. So the same act sent through
  two doors, at two times, at two base points, and signed by two of her
  keys has one digest (`R4/shapes.md`, line 6), and a changed field or a
  changed pick has another. The signature signs this digest (Q10), so it
  cannot be inside it. Only the top-level parts of a plain map are taken
  out; a part of the same name deeper in a thing stays.

  The content digest, `content-digest` and `content-hex`, is of what an
  act does: its version, its place, what it starts and what it ends, in
  their one form, with an item that the act itself starts named by its
  place in the act (`softland.store.act/content`). Not its sender, her
  pick, its lane, what it stands on or what she had seen (`R4/shapes.md`,
  line 4). It is what a voice agrees to (law 53) and what a permission for
  one exact act covers (law 29), so a voice counts for that act whoever
  sends it (Q13). 32 bytes and not 16: its proposer chooses the content, and could
  look for two contents of one digest, at about 2^64 tries for 16 bytes and
  2^128 for 32 (line 5).

  The one text of the thing is fed to the hash piece by piece as the thing
  is walked, so no whole text of a large thing is built. One difference
  from the text as a string, for speed: a run of bytes is fed as `#bytes`,
  its count, and the bytes themselves, not as hex.

  `weighed` counts the weight in the walk that feeds law 54's digest: it
  walks the thing once, where a digest and a weight apart would walk it
  twice."
  (:require [softland.store.act :as act]
            [softland.store.door.declaration :as declaration]
            [softland.store.door.text :as text]
            [softland.store.door.weight :as weight])
  (:import [java.math BigDecimal]
           [java.nio.charset StandardCharsets]
           [java.security MessageDigest]))

(defn- sha-256
  "Every JVM has the algorithm."
  ^MessageDigest []
  (MessageDigest/getInstance "SHA-256"))

(defn what-was-sent
  "What law 54's digest is taken of: a plain map without the door's stamps
  and her signature; anything else as it is. It never throws. A map that
  throws when a part is taken out of it comes back as it is: a sorted map
  whose keys cannot be compared with a keyword is one, and such a map
  cannot hold the parts."
  [x]
  (if (and (map? x) (not (record? x)))
    (try (apply dissoc x declaration/beside-parts)
         (catch Throwable _ x))
    x))

(defn digest
  "Law 54's digest of x: 32 bytes, the same in every process for the same
  thing sent. It never throws: a thing that throws while it is read has the
  digest of the text #unreadable, as `softland.store.door.text/text` gives
  that thing."
  [x]
  (let [md (sha-256)]
    (try
      (text/feed (what-was-sent x)
                 (fn [^String s] (.update md (.getBytes s StandardCharsets/UTF_8)))
                 (fn [b] (.update md ^bytes b)))
      (.digest md)
      (catch Throwable _
        (.digest (sha-256) (.getBytes "#unreadable" StandardCharsets/UTF_8))))))

(defn hex-of
  "Law 54's digest as hex text: 64 lower-case characters."
  [x]
  (text/hex (digest x)))

(defn content-digest
  "The content digest of x, 32 bytes, or nil when its version, place,
  facts and ends are no act's (`softland.store.act/content`). It never
  throws."
  [x]
  (when-let [content (act/content x)]
    (let [md (sha-256)]
      (try
        (text/feed content
                   (fn [^String s] (.update md (.getBytes s StandardCharsets/UTF_8)))
                   (fn [b] (.update md ^bytes b)))
        (.digest md)
        (catch Throwable _ nil)))))

(defn content-hex
  "The content digest as hex text, as a voice's `:agrees-to` and a cover of
  one exact act hold it; nil where `content-digest` is. A maker makes it
  before the act is sent, with any sender, lane and pick in place of the
  ones that will send it; the gate makes the same of the act that arrives,
  whoever sends it."
  [x]
  (some-> (content-digest x) text/hex))

;; --------------------------------------------------------------- the weight

(defn- beside-entries
  "The entries of a plain map that law 54's digest leaves out, and how many
  entries are left; nil for anything else. It never throws."
  [x]
  (try (when (and (map? x) (not (record? x)))
         (let [beside (into [] (keep (fn [part] (when (contains? x part) [part (get x part)])))
                            declaration/beside-parts)]
           (when (seq beside)
             [beside (- (count x) (count beside))])))
       (catch Throwable _ nil)))

(def ^:private past-the-bound
  "What the walk of a part's text throws to stop, once the weight has its
  word. `weigh-part!` alone catches it."
  (ex-info "the weight has its word" {}))

(defn- weigh-part!
  "Adds the bytes of a part's own text to a weight in the making, as the
  thing's one text writes it, one collection deep. `word` is the array that
  holds the weight's word. The walk stops as soon as the weight has a word,
  so it is bounded by the bound, but for a set, whose text is made whole
  before it is given. A part that throws while it is read is
  `:not-weighed`. It never throws."
  [t add! held! ^objects word]
  (let [stop! (fn [] (when (some? (aget word 0)) (throw past-the-bound)))]
    (try
      (text/feed-part t 1
                      (fn [^String s] (add! (text/utf8-count s)) (stop!))
                      (fn [b] (add! (+ 2 (* 2 (alength ^bytes b)))) (stop!))
                      (fn [part part-text] (held! part part-text) (stop!)))
      (catch Throwable e
        (when-not (identical? e past-the-bound)
          (aset word 0 :not-weighed))))))

(defn weighed
  "Law 54's digest of a thing and its weight, in one walk: {:digest
  :weight}. `bound` is a whole number not below zero. `taken?` is true for
  a thing that the declaration took, and false when none is given.

  The weight is the number of bytes of the UTF-8 of the one text of the
  whole thing as it arrived, the stamps and the signature among it; a run of
  bytes counts as its text does, two hex digits for each byte and two
  quotes. For each part that the text does not write out whole, more is
  added. In a thing that the declaration took, a decimal weighs the larger
  of its one text and the bytes of its unscaled value
  (`softland.store.door.weight/big-integer-bytes`), read from the length of
  its bits: what its text leaves out is weighed with no strip of its zeros,
  and a decimal holds no more than that. Every other such part, and a
  decimal of a thing that the declaration refused, adds what it holds
  (`softland.store.door.weight`). The digest's walk leaves out the parts
  that are not what she sent, so each of their entries is added after it:
  its name, a space, the bytes of its value's own text, and the space that
  parts it from an entry beside it.

  `:weight` is a long when it is not over the bound; `:too-heavy` when it
  passes the bound; `:not-weighed` when the thing holds a part of a class
  that the weight does not know, or throws while it is read. The word that
  the walk finds first is the one given. Once the weight passes the bound
  no part is weighed further, so the work of the weight beyond the digest's
  own walk is bounded by the bound, but for a set in a stamp. The digest's
  walk goes to its end whatever the weight: the digest is of the whole
  thing sent.

  It never throws: a thing that throws while it is read has the digest of
  #unreadable and is not weighed."
  ([x bound] (weighed x bound false))
  ([x bound taken?]
   (let [bound (long bound)
         md (sha-256)
         total (long-array 1)
         word (object-array 1)
         add! (fn [^long n]
                (aset total 0 (+ (aget total 0) n))
                (when (and (nil? (aget word 0)) (> (aget total 0) bound))
                  (aset word 0 :too-heavy)))
         held! (fn [part ^String part-text]
                 (when (nil? (aget word 0))
                   (if (and taken? (instance? BigDecimal part))
                     (add! (max 0 (- (weight/big-integer-bytes (.unscaledValue ^BigDecimal part))
                                     (text/utf8-count part-text))))
                     (let [w (weight/weight-of part (- bound (aget total 0)))]
                       (if (keyword? w) (aset word 0 w) (add! w))))))]
     (try
       (text/feed (what-was-sent x)
                  (fn [^String s] (let [b (.getBytes s StandardCharsets/UTF_8)]
                                    (.update md b)
                                    (add! (alength b))))
                  (fn [b] (.update md ^bytes b)
                    (add! (+ 2 (* 2 (alength ^bytes b)))))
                  held!)
       (let [d (.digest md)]
         (when-let [[beside sent-count] (beside-entries x)]
           (add! (- (count beside) (if (zero? (long sent-count)) 1 0)))
           (doseq [[part v] beside]
             (add! (inc (text/utf8-count (str part))))
             (weigh-part! v add! held! word)))
         {:digest d :weight (or (aget word 0) (aget total 0))})
       (catch Throwable _
         {:digest (.digest (sha-256) (.getBytes "#unreadable" StandardCharsets/UTF_8))
          :weight :not-weighed})))))

(defn is-digest-of?
  "The comparison of a sender that still holds its thing. The door does not
  call it: it holds no thing after a send, and compares two hex texts
  (`softland.store.door.words/answer`)."
  [hex thing]
  (= hex (hex-of thing)))

(def ^:private no-utf-8
  "What the walk of `readable-hex-of` throws at a piece of text that has no
  UTF-8. `readable-hex-of` alone catches it."
  (ex-info "a text that holds half of a surrogate pair alone has no UTF-8" {}))

(defn readable-hex-of
  "Law 54's digest that tells a throw: nil for a thing that throws while it
  is read, where `hex-of` gives the digest of #unreadable. Nil too for a
  thing whose one text holds half of a surrogate pair alone, in a string or
  a keyword (`softland.store.act/well-formed-string?`): such a text has no
  UTF-8. `hex-of` takes the bytes that Java writes for it, with `?` in the
  place of the half, and Rama's writing of a record makes the same change,
  so a depot would keep another thing than the maker's, and a gate would
  decide that one. The door takes the digest of the thing that it is about
  to append with this, so that it appends no thing that it could not read
  to its end, and none that a depot would not keep as given. A keyword
  that does not read back as itself, which a depot could give back as
  another, is turned away before, by the walk of the ceilings
  (`softland.store.door.ceilings/over`). Its stamps and her signature are
  read too, though the digest leaves them out. The door calls it only for
  a thing within its ceilings (`softland.store.door.ceilings`), which has
  an end.

  It never throws."
  [x]
  (let [md (sha-256)
        take! (fn [^String s]
                (when-not (act/well-formed-string? s) (throw no-utf-8))
                (.update md (.getBytes s StandardCharsets/UTF_8)))]
    (try
      (text/feed (what-was-sent x) take! (fn [b] (.update md ^bytes b)))
      (when-let [[beside] (beside-entries x)]
        (doseq [[part v] beside]
          (text/feed v (fn [^String s] (when-not (act/well-formed-string? s) (throw no-utf-8))) (fn [_]))))
      (text/hex (.digest md))
      (catch Throwable _ nil))))

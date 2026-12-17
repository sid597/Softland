(ns softland.store.door.declaration
  "The door's declaration: what arrives on a depot, declared as data in
  `shapes`, the test for a stray, and `check`, the check of what arrived.
  Pure code.

  What arrives is the act as she sent it (`softland.store.act`), her
  signature beside it where signatures are on (law 32, Q10), and the five
  stamps of the door (law 5, Q8): `:act-id`, `:door-time`,
  `:rules-edition`, `:base-point` and `:signed-in`. Nothing else, and
  nothing she sent is changed (`R4/shapes.md` §§2, 3, 7).

  Anything can append to a depot without the door, so a gate checks each
  thing that arrives against this declaration, and the gate is the
  authority. `stray-reason` and `check` never throw: a throw in a gate
  would stop its partition (a finding of the rig on Rama).

  The check has five steps: the test for a stray (`stray-reason`), the
  code's ceilings, the shape, the act's rules (`softland.store.act/rules`),
  and the values. A stray gets its own word, apart from a refusal, so a
  gate that calls the check alone takes none (RA2, Break 4). The ceilings
  are the door's own check (`softland.store.door.ceilings`), of what the
  door walked, so a thing that reached a depot without a door meets them
  here as it would at the door. The last step makes the one text of each
  value, once, and holds the two bounds on the bytes of those texts. It is
  the last because it is the most costly.

  It reads no record: whether what an act stands on is hers, what it lets
  her do, where each kind may sit, whether a signature is needed and with
  which key, and whether a replaced row is current, are the gate's."
  (:require [softland.store.act :as act]
            [softland.store.door.ceilings :as ceilings]
            [softland.store.door.ids :as ids]
            [softland.store.door.text :as text]))

;; ------------------------------------------------------------- the limits

(def max-id-text
  "How many characters the printed text of an id, or of a row's key, can
  have. A readable keyword has no greatest length in the form, and a row's
  key is made of two or three of these texts; so without this limit a key
  had none. No lane changes it. The door's ceilings hold it
  (`softland.store.door.ceilings`, `:id-text`)."
  (:id-text ceilings/ceilings))

(def max-token-text
  "How many characters the text of a part of a value can have where EDN
  writes it as one token outside a string: a keyword and a number. The text
  is the one text of the value in its normal form
  (`softland.store.door.text`). No lane changes it, as `max-id-text`: a
  string is held by `:value-bytes` alone, and a token by this, in every
  lane, so a lane that takes values of 1 MiB takes no token of 1 MiB. The
  wire holds each token of a frame to the same number
  (`softland.wire.frame`): EDN reads a run of digits as one number, and the
  JVM makes a number of n digits in time that grows faster than n.

  A number is held as it arrived too, before any text of it is made: a
  thing that holds a big whole number or a decimal of more bits than the
  door's `:number-bits`, 256, is over that ceiling. The form's own bound,
  `softland.store.act/max-number-bits`, the bits of a number of this many
  digits, is higher, and a release can raise the door's up to it.

  A keyword in a value is held tighter by the door, to the bytes that Rama
  can write (`softland.store.door.ceilings/keyword-bytes`). This number was
  that ceiling until H4m; it stays the bound on a token's text, so a number
  can still be raised to it."
  65536)

(def text-ceilings
  "The store's ceilings on the texts of what an act starts, held in the last
  step of the check, with the grounds of the list before (7 December 2026,
  Sid: \"we should not be making decisions on the loosing case but on the
  winning case\"). One act is one event on one task, and the other lanes on
  that task wait while a gate decides it, so the bound of one act is the
  bound of one event: about 100 ms of a gate's work, on a core about three
  times as fast as the container of the first measures (D4 of
  `softland.store.gate-measures`), and good to a factor of two.

  `:value-bytes` 1 MiB: the UTF-8 bytes of the one text of one row's value.
  One value cannot be split across acts, and an act of 256 strings of 64
  KiB took a gate 1.3 s and 2.9 s, about 80 to 180 ms for each MiB.

  `:act-bytes` 18 MiB: for each entry of `:facts`, the bytes of the text of
  a row's value or of an item's payload, and of the act's `:who`, which
  each row holds."
  {:value-bytes 1048576
   :act-bytes   18874368})

;; ------------------------------------------------------- the door's stamps

(def stamp-parts
  "The five stamps of the door, in the order of the checks (law 5, Q8). The
  door adds each, and nothing else (`softland.store.door.additions`)."
  [:act-id :door-time :rules-edition :base-point :signed-in])

(def time-part
  "The part of an arrived thing that holds the time on the act: the clock of
  the door's server, in milliseconds since 1970 (13 October, entry 1). No
  digest covers it. One rule of the laws reads it, the silence clock of law
  21: the fixed path's clock moves forward by the taken acts, a challenge
  starts at the later of that clock and its own door time, and a removal
  counts the later of the two as now. That rule is the gate's (brief H);
  law 58 bounds how far a door's time stands from the time the act reaches
  the depot, by distances that are data."
  :door-time)

(def beside-parts
  "The parts of an arrived thing that are not what she sent: the stamps and
  her signature. Law 54's digest leaves them out
  (`softland.store.door.digest`)."
  (conj stamp-parts :signature))

(defn- plain-map?
  [x]
  (and (map? x) (not (record? x))))

(defn usable-time
  "The time on a thing as it arrived, when it is a whole number not below
  zero; nil for anything else. It gives the time also for a thing that
  `check` refuses for another fault. It never throws."
  [thing]
  (let [t (try (when (plain-map? thing) (get thing time-part))
               (catch Throwable _ nil))]
    (when (and (int? t) (<= 0 (long t)))
      (long t))))

(declare usable-id?)

(defn usable-who
  "The who that a thing names, when it is an id that a row's key can be made
  of; nil for anything else. It gives the who also for a thing that `check`
  refuses for another fault. It never throws."
  [thing]
  (let [w (try (when (plain-map? thing) (get thing :who))
               (catch Throwable _ nil))]
    (when (usable-id? w) w)))

;; ------------------------------------------------------- the declared shape

(def store-namespace
  "The store's own namespace (`softland.store.act/store-namespace`)."
  act/store-namespace)

(def shapes
  "The door's map of shapes: each entry of `softland.store.act/shapes`, and
  more in the same language. `:arrived` is the door's five stamps, her
  signature, and then the parts of the maker's `:act`, read from `act.clj`'s
  map in its order and with its options.

  The order of the parts is the order of the checks. `:act-id` names no
  word: a thing whose act-id is wrong is a stray and never reaches `check`.

  `:signed-in` is the outcome of her sign-in (laws 30, 31; Q8): who signed
  in, the id of the sign-in way, a piece of the base's policy, and the base
  point it is as of. It names the party who signed in, and no person behind
  an agent (`R4/shapes.md`, F3 and line 8). It holds no token and no email:
  no part of this declaration can. In the place of the sign-in way's id it
  may hold the word `:deploy`, which the base's first acts carry, as they
  are made before any sign-in way is (sitting 3, answer B). The form takes
  it on any record: whether the deploy may say an act is a gate's rule.

  `:signature` is hers, beside the act: the id of the key and the bytes of
  the signature as hex. The scheme is the key's (Q10)."
  (assoc act/shapes
         :arrived
         (into [:parts
                [:act-id        :uuid]
                [:door-time     [:int {:min 0}] {:reason :no-door-time}]
                [:rules-edition [:int {:min 1}] {:reason :no-rules-edition}]
                [:base-point    [:int {:min 0}] {:reason :no-base-point}]
                [:signed-in     :signed-in      {:reason :no-sign-in}]
                [:signature     :signature      {:optional true :left-out true :reason :signature-malformed}]]
               (rest (get act/shapes :act)))

         :signed-in
         [:parts [:who :author-party] [:verifier [:or :uuid [:enum :deploy]]] [:at [:int {:min 0}]]]

         :signature
         [:parts [:key :uuid] [:bytes :hex]]))

(def stray-reasons
  "In the order in which they are tested: the first four by `stray-reason`,
  from the thing alone, and the last by a gate's walk, which reads its own
  record for it. A stray is a thing that gets no answer; a gate keeps its
  digest under its word. The set is closed.

  An act-id that is not made from the act's sender, lane and pick (law 54)
  would let one sender take another's id before she sends: such a thing is
  answered under no id. So is a thing whose sign-in names another party
  than its `:who`. The two are written by two writers, she and the door
  (`R4/shapes.md`, line 8), and the act id is made from the `:who` she
  wrote: were such a thing answered under its id, anyone signed in could
  send a thing under another's `:who`, lane and pick and use her id up
  before she sends (B5 of `R4/night/act-door-review.md`). The sender is
  the party who signed in, as the core has one sender (`Act.idOk`)."
  [:no-act-id
   :act-id-malformed
   :sender-not-who-signed-in
   :act-id-not-made-from-the-act
   :lane-of-the-other-gate])

(def reasons
  "Every word with which `check` refuses."
  (into (into act/reasons #{:value-too-large-for-the-store :act-too-large-for-the-store})
        (concat (vals ceilings/refusal-words)
                (for [shape (vals shapes)
                      :when (and (vector? shape) (= :parts (first shape)))
                      [_ _ opts] (rest shape)
                      word (keep #(get opts %) [:reason :absent :empty])]
                  word))))

;; ------------------------------------------------------------ the text of an id

(defn id-text
  "The printed text of an id or of a row's key. It holds no space, and a
  keyword and a UUID never print alike. A row's key is made of these texts,
  and `max-id-text` counts them."
  [id]
  (str id))

(defn id-within-the-limit?
  [id]
  (<= (count (id-text id)) max-id-text))

(defn usable-id?
  "True for an id that a row's key can be made of. It never throws."
  [x]
  (boolean (and (or (act/id-keyword? x) (uuid? x))
                (id-within-the-limit? x))))

;; ------------------------------------------------------ the values' tokens

(def ^:private digits-in-a-bit
  "log10 of 2: a whole number of n bits has about n times this many digits."
  0.30102999566398120)

(defn- digits-between
  "Two bounds on the count of the decimal digits of the magnitude of b, from
  its bits alone: no digit is made."
  [^java.math.BigInteger b]
  (let [bits (.bitLength (.abs b))]
    (if (zero? bits)
      [1 1]
      [(long (Math/floor (* (dec bits) digits-in-a-bit)))
       (+ 2 (long (Math/floor (* bits digits-in-a-bit))))])))

(defn- token-within-the-limit?
  "True when the one text of x, a part of a value in its normal form that is
  no collection, is no token longer than `max-token-text`. A long and a
  double are written in 25 characters at most, and a string, a UUID, nil
  and a boolean in no token of their own that is long. For a large number
  the count of its digits is bounded from its bits; only a number within
  a few digits of the limit has its text made, which a gate makes anyway
  when the act is taken."
  [x]
  (let [most (long max-token-text)
        within? (fn [[least greatest] text-of]
                  (cond
                    (<= (long greatest) most) true
                    (< most (long least)) false
                    :else (<= (.length ^String (text-of)) most)))]
    (cond
      (keyword? x) (<= (+ 1 (count (name x)) (if-let [n (namespace x)] (inc (count n)) 0)) most)
      ;; Its text: a sign, the digits, and N.
      (instance? clojure.lang.BigInt x) (let [b (.toBigInteger ^clojure.lang.BigInt x)
                                              [least greatest] (digits-between b)]
                                          (within? [(+ 1 (long least)) (+ 2 (long greatest))] #(str b "N")))
      (instance? java.math.BigInteger x) (let [[least greatest] (digits-between x)]
                                           (within? [(+ 1 (long least)) (+ 2 (long greatest))] #(str x "N")))
      ;; Its text: its digits, with a sign, a point, "0." and five zeros,
      ;; or an exponent of an int, which add 16 characters at most, and M.
      (decimal? x) (let [[least greatest] (digits-between (.unscaledValue ^java.math.BigDecimal x))]
                     (within? [(+ 1 (long least)) (+ 17 (long greatest))]
                              #(str (act/stripped x) "M")))
      :else true)))

(defn- tokens-within-the-limit?
  "True when no part of v writes a token longer than `max-token-text`. The
  walk keeps a stack of its own."
  [v]
  (let [stack (java.util.ArrayList.)]
    (.add stack v)
    (loop []
      (if (.isEmpty stack)
        true
        (let [x (.remove stack (int (dec (.size stack))))]
          (cond
            (map? x) (do (doseq [e x] (.add stack (key e)) (.add stack (val e))) (recur))
            (coll? x) (do (doseq [part x] (.add stack part)) (recur))
            (token-within-the-limit? x) (recur)
            :else false))))))

;; -------------------------------------------------------- the test for a stray

(defn- signed-in-party
  "The party that the sign-in stamp of a thing names, or nil."
  [thing]
  (let [signed-in (get thing :signed-in)]
    (when (plain-map? signed-in) (get signed-in :who))))

(defn stray-reason
  "nil for a thing that the gate can answer under its act-id, or the word of
  a stray. A thing passes when its sign-in names its `:who`, and its act-id
  is the one made from its `:who`, `:lane` and `:pick`
  (`softland.store.door.ids/act-id`), each of which must be usable: a who
  that is an id within `max-id-text`, a lane and a pick that are UUIDs. So
  the id of a thing that passes is the id of the party who signed in, and
  the thing is on the task of its lane, on either depot, which is where its
  gate writes its answer and where a read by its lane and act-id looks.

  The sign-in is tested before the act-id is held to the `:who`: the act-id
  is made from the `:who` she wrote, so that test alone would take any
  `:who` (`stray-reasons`). A thing with no sign-in stamp names nobody who
  signed in, and is a stray too.

  It asks for no depot: an act-id says none, so the test is one for both
  gates. A thing for a lane of the other gate passes it: that it is a
  stray is a gate's to tell, with a read of its own record.

  It reads no time, and no stamp but the act-id and the party of the
  sign-in. It never throws: a thing that throws while it is tested gives
  :no-act-id."
  [thing]
  (try
    (let [act-id (when (plain-map? thing) (get thing :act-id))]
      (cond
        (nil? act-id) :no-act-id
        (not (uuid? act-id)) :act-id-malformed
        (let [who (get thing :who)]
          (not (and (some? who) (= who (signed-in-party thing)))))
        :sender-not-who-signed-in
        (let [{:keys [who lane pick]} thing]
          (not (and (usable-id? who) (uuid? lane) (uuid? pick)
                    (ids/made-from? :act act-id who lane pick))))
        :act-id-not-made-from-the-act
        :else nil))
    (catch Throwable _ :no-act-id)))

;; ------------------------------------------------------------------ the check

(defn- entry-text
  "The value of a row, or the payload of an item, whose text the step
  makes; nil for a row that holds the slot."
  [entry]
  (if (act/row? entry) (:v entry) (val (first entry))))

(defn- with-texts
  "The last step of the check: the values. What must hold: the act is the
  engine's one form and kept each rule, so each value is in its normal
  form.

  A row with a value gets `:text`, the one text of its value, and its `:v`
  goes: a gate reads nothing of a tool's value. A row that holds the slot
  gets no text. An item keeps its payload, which the gate reads.

  The step goes entry by entry, and ends at the first value that holds a
  token longer than `max-token-text`, `:number-or-keyword-too-long`, or a
  row whose value's text is over `:value-bytes`: no text of a later value
  is made. `text-ceilings` says what the sum of `:act-bytes` counts. The
  count of a text makes no array."
  [arrived]
  (let [most-of-one (long (:value-bytes text-ceilings))
        who-bytes (long (text/utf8-count (id-text (:who arrived))))
        texted (reduce (fn [[facts total] entry]
                         (let [v (entry-text entry)
                               row? (act/row? entry)]
                           (cond
                             (and row? (not (contains? entry :v)))
                             [(conj facts entry) (+ (long total) who-bytes)]

                             (not (tokens-within-the-limit? v))
                             (reduced :number-or-keyword-too-long)

                             :else
                             (let [^String value-text (text/text v)
                                   size (long (text/utf8-count value-text))]
                               (if (and row? (< most-of-one size))
                                 (reduced :over-the-ceiling)
                                 [(conj facts (if row? (-> entry (dissoc :v) (assoc :text value-text)) entry))
                                  (+ (long total) size who-bytes)])))))
                       [[] 0]
                       (:facts arrived))]
    (cond
      (identical? :over-the-ceiling texted) {:refuse :value-too-large-for-the-store}
      (identical? :number-or-keyword-too-long texted) {:refuse :number-or-keyword-too-long}
      :else
      (let [[facts total] texted]
        (if (< (long (:act-bytes text-ceilings)) (long total))
          {:refuse :act-too-large-for-the-store}
          {:ok (assoc arrived :facts facts)})))))

(defn- check-of-no-stray
  "The check of a thing that is no stray. The ceilings walk what the door
  walked: the thing without the door's five stamps (RA2, Break 5). The
  stray test has held the act id to a UUID and the sign-in's party to the
  act's `:who`, which the walk holds to the length of an id, and the shape
  holds the other stamps to their form next: a whole number, or a sign-in
  of three parts."
  [thing]
  (if-let [over (ceilings/over (apply dissoc thing stamp-parts))]
    {:refuse (get ceilings/refusal-words over)}
    (let [[verdict got] (act/as-shape shapes :arrived thing)]
      (if (= :no verdict)
        {:refuse (or got :malformed)}
        (if-let [reason (act/rules-fault got)]
          {:refuse reason}
          (with-texts got))))))

(defn- check*
  [thing]
  (if-let [stray (stray-reason thing)]
    {:stray stray}
    (check-of-no-stray thing)))

(defn check
  "The check of what arrived. It never throws: each throw becomes
  :malformed. It gives {:ok arrived}, the thing in its one form;
  {:refuse reason}, with one of `reasons`; or {:stray word}, with one of
  the first four `stray-reasons`, for a thing that gets no answer.

  The stray test, then the ceilings, then the shape, then the rules, then
  the values. So a stray gets its word and nothing more of it is read, a
  thing over a ceiling gets that ceiling's word (`ceilings/refusal-words`)
  and nothing more of it is read, a fault of the maker's form comes out
  with `act.clj`'s own word, and of a thing with a fault that a rule names
  and a value over the bound, the rule's word is the one given. Whether a
  thing for a lane of the other gate is a stray is the gate's, with a read
  of its own record (`stray-reasons`).

  The one form on arrival: the act's one form (`softland.store.act/parse`),
  its five stamps, her signature when she gave one, and each row with a
  value holding `:text` and no `:v` (`with-texts`).

  Limits. It reads no record and checks no signature: whether one is
  needed, and with which key, is the gate's, against the key that the base
  holds (law 32; `softland.store.door.signature`)."
  [thing]
  (try (check* thing)
       (catch Throwable _ {:refuse :malformed})))

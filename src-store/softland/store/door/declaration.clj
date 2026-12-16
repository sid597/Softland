(ns softland.store.door.declaration
  "The door's declaration: what arrives on a depot, declared as data in
  `shapes` and `rules`, and `check`, the check of it. Pure code.

  Anything can append to a depot without the door, so a gate checks each
  thing that arrives against this declaration, and the gate is the
  authority. `stray-reason` and `check` never throw: a throw in a gate would
  stop its partition (a finding of the rig on Rama).

  The maker's shapes are `act.clj`'s own, read from its map and not written
  a second time, and the engine is `softland.store.act/as-shape`. The order
  of the declarations is the order of the reasons.

  The check has three steps: the shape, the rules, and the values. The last
  makes the one text of each value, once, and holds the two bounds on the
  bytes of those texts. It is the last because it is the most costly: a
  thing that the shape or a rule refuses has no text made.

  The check holds each count to the store's `ceiling` and keeps it; a gate
  holds what it kept to the lane's own numbers once it has read them,
  after the standing of the sender (`held-to`). So the text of a value is
  made once for both.

  It reads no record: whether a permission stands, what it lets its holder
  do, and whether a replaced fact is current, are
  `softland.store.gate.decision`'s. A grammar check is not built."
  (:require [softland.store.act :as act]
            [softland.store.door.text :as text])
  (:import [clojure.lang BigInt]
           [java.math BigDecimal BigInteger]))

;; ------------------------------------------------------------- the limits

(def default-limits
  "The numbers that a gate holds an act to in a lane whose limits do not
  name them (`:softland.store/limits`): a lane with no such fact holds its
  acts to all six. Each is by its name in a lane's limits.

  `:facts`: it bounds the rows that one event writes.

  `:value-bytes`: for one fact under a plain key, the UTF-8 bytes of the
  one text of the value in its normal form, which are the bytes that the
  fact's row holds for the value. A value under a store key keeps the
  limits of its own key.

  `:act-bytes`: how many bytes of text an accept of one act can write into
  the rows of its facts. Counted for each fact: the UTF-8 bytes of the one
  text of its value, under a plain key or a store key; and the UTF-8 bytes
  of the text of the act's `:who` and of the id of its permission, which
  each fact's row holds. The number is 18 times 2^20, which is 256 facts
  times (65,536 + 8,192): 256 values at the bound of one value, and 8,192
  bytes more for each fact. The who and the id of the permission are 294
  bytes at most, for a who at the limit of an id whose letters are of one
  byte each, so an act that is full passes. Not counted: the rows of the
  facts by value hold who and permission once more for each fact under a
  marked key, and which keys are marked is read from the record, after
  this check. Nor the use of a permission for one exact act, the one row
  more that an accept under it writes (`softland.store.gate.decision`,
  `use-of-its-permission`).

  `:builds-on`: with each id at its limit the row of the fact under
  `:softland.store/builds-on` is about 16.5 KB at 64 lanes.

  `:marked-keys`: a gate reads the row of the fact under
  `:softland.store/marked-keys` for each act with a fact under a plain key,
  so the number bounds a row that is read often: about 8.3 KB of keys and
  9 KB of stamps at 32 keys."
  {:facts       256
   :based-on    1024
   :value-bytes 65536
   :act-bytes   18874368
   :builds-on   64
   :marked-keys 32})

(def ceiling
  "The most that a lane's limits can name, and so the most that an act holds
  in any lane. The check refuses an act over it, before a gate reads a row
  of the act's lane; and a limits fact that names a number over it.

  The ceiling is sized for the machine that Softland runs on when it
  succeeds, and not for the first small one, and its numbers are decided by
  heuristics now (Sid, in the review of 7 December 2026: \"we should not be
  making decisions on the loosing case but on the winning case\"). What
  each rests on is the sessions' grounds, not his words. One act is
  one event on one task, and the other lanes on that task wait while a
  gate decides it; growth adds tasks, and no speed for one act. So the
  bound of one act is the bound of one event: about 100 ms of a gate's
  work, on a core about three times as fast as the container of the first
  measures (D4 of `softland.store.gate-measures`: 4 vCPU Intel Xeon at
  2.10 GHz, OpenJDK 21, Rama's in-process cluster of 4 tasks, which shows an
  order of size and no more), and good to a factor of two.

  `:facts` 1,024: that container took 149 and 209 ms for 1,024 small facts.
  `:based-on` 4,096: an act's guards cannot be split across acts, and 4,096
  keeps the defaults' four for each fact; 2,048 took 106 and 114 ms.
  `:value-bytes` 1 MiB: one value cannot be split across acts, and an act
  of 256 strings of 64 KiB took a gate 1.3 s and 2.9 s, about 80 to 180 ms
  for each MiB. A number or a keyword inside a value is held to
  `max-token-text` in every lane, whatever this number is. No read is yet
  bounded in bytes: a read of a lane raised to 1 MiB can give sixteen times
  what the largest read at the defaults gives. `:act-bytes` stays 18 MiB:
  how big one change can be is another question, which a larger act does
  not answer. `:builds-on` 1,024 and `:marked-keys` 512: their cost is paid
  after the act that writes them, by each read through the lane and by
  each later act in it."
  {:facts       1024
   :based-on    4096
   :value-bytes 1048576
   :act-bytes   18874368
   :builds-on   1024
   :marked-keys 512})

(def floor
  "The least that a lane's limits can name. So the system can always write
  a lane's limits again: its act of one fact under `:softland.store/limits`
  fits a lane whose limits are all at the floor."
  {:facts       1
   :based-on    0
   :value-bytes 0
   :act-bytes   1024
   :builds-on   0
   :marked-keys 0})

(def size-words
  "For each limit, the word of a refusal at the lane's number, which is what
  its limits name or the default, and the word at the store's ceiling. An
  act over the ceiling gets the store's word in every lane, before its
  lane's limits are read: where the two numbers are one, no lane takes
  more."
  {:facts       {:lane :too-many-facts           :store :too-many-facts-for-the-store}
   :based-on    {:lane :too-many-based-on        :store :too-many-based-on-for-the-store}
   :builds-on   {:lane :builds-on-too-many-lanes :store :builds-on-too-many-lanes-for-the-store}
   :marked-keys {:lane :too-many-marked-keys     :store :too-many-marked-keys-for-the-store}
   :value-bytes {:lane :value-too-large          :store :value-too-large-for-the-store}
   :act-bytes   {:lane :act-too-large            :store :act-too-large-for-the-store}})

(def max-id-text
  "How many characters the printed text of an id, or of a fact's key, can
  have. A readable keyword has no greatest length in the form, and a row's
  key is made of two or three of these texts; so without this limit a key
  had none. No lane changes it."
  256)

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
  value that holds a big whole number or a decimal over
  `softland.store.act/max-number-bits`, the bits of a number of this many
  digits, is no value, and the shape gives this limit's word for it
  (`softland.store.act/value-fault`). So `1` and a million zeros with an
  `M`, whose text in its normal form has eleven characters, is refused
  from the length of its bits."
  65536)

;; ------------------------------------------------------- the time on the act

(def time-part
  "The part of an arrived thing that holds the time on the act. This def is
  the one place where the name is made; the reason word `:no-door-time` is
  a word of its own and is not read from here.

  The door writes the clock of its server there, in milliseconds since
  1970. Anything else that appends a thing writes there what it will: a
  gate knows that the part holds a whole number not below zero, and not who
  wrote it. The time is a label: no rule reads it, no stamp holds it, and
  the digest of a thing leaves it out."
  :door-time)

(defn usable-time
  "The time on a thing as it arrived, when it is one that the shape
  `:arrived-act` takes; nil for anything else. It gives the time also for a
  thing that `check` refuses for another fault: the time is the thing's own
  whatever else is wrong with it. It never throws.

  No bound above. The time is a label that no rule reads and no sum takes,
  so a time far ahead of every clock is a wrong label and harms nothing
  else. Order never uses the time."
  [thing]
  (let [t (try (when (and (map? thing) (not (record? thing))) (get thing time-part))
               (catch Throwable _ nil))]
    (when (and (int? t) (<= 0 (long t)))
      (long t))))

(declare usable-id?)

(defn usable-who
  "The who that a thing names, when it is an id that a row's key can be made
  of; nil for anything else. It gives the who also for a thing that `check`
  refuses for another fault. No gate holds it against a sender: it is what
  the sending program wrote. A gate keeps it in the lane's line
  (`softland.store.gate.decision/line-writes`), so that a read gives a
  thing whole to the who that it names. It never throws."
  [thing]
  (let [w (try (when (and (map? thing) (not (record? thing))) (get thing :who))
               (catch Throwable _ nil))]
    (when (usable-id? w) w)))

;; --------------------------------------------------------- the store keys

(def store-namespace
  "The store owns the whole of it: a fact whose key has this namespace is
  under one of `store-keys`, or a gate refuses it (the rule
  `:store-key-is-known`). A key with another namespace, a key with none,
  and a key that is a UUID, is a plain key and a tool's own."
  "softland.store")

(def store-keys
  "The keys that the store itself reads. `:value` is a name of `shapes`.
  `:sits-on` is a word for the reader of this table; a rule of the
  declaration and the gate's check of a setting hold what it says.

  A fact under a store key keeps its value in the one form on arrival,
  beside the value's text, for the rules and a gate's checks to read. A
  setting is a key whose fact a gate takes only on the lane's own entity.
  A key that is `:written-again` takes a second write on its place, and a
  third: a lane's limits by the system, each other setting by an owner of
  the lane, a permission by one who may change it
  (`softland.store.gate.decision`). A lane's depot takes one write. A
  retract under any key but a permission's is refused.

  A permission sits on an id of its own, a UUID that its giver makes, and
  its value says everything else: who holds it, what it allows, what it
  covers, who gave it, under which permission, and what it is lent from
  (`:permission-value`). So a holder can have more than one permission in
  a lane, each stands or ends by itself, and an end names the one
  permission that it ends. How many over the lane's default group is a
  gate's bound (`softland.store.record.rows/max-holder-permissions`). A fact with a value at an id that holds a permission
  changes what that permission allows; a fact with no value there ends it,
  and the id takes no permission again.

  What the settings say. What a lane builds on: the lanes that a read looks
  through after it, in the writer's order; an empty vector says
  \"nothing\". The keys that a lane marks: for each of them a gate keeps
  every fact in one more order, by value; the empty set says \"none\",
  and a mark is taken off by writing the set again without it. Who may read
  the lane's acts whole: `:members`, its holders and the who that a thing
  names, or `:everyone`, whoever may see the lane
  (`softland.store.read-path.acts`). The numbers that a gate holds the
  lane's acts to (`default-limits`): a map that names some of them, each
  within the floor and the ceiling; a number that it does not name is the
  default, and the empty map gives back every default. An act is held to
  the limits that stood before it, so the act that writes them is held to
  the ones before. What each reads as when no fact says it is
  `softland.store.gate.first-act/starts-with`. Who may see a lane is no
  setting: it is the permissions that stand in it, a permission to
  everyone among them.

  A bare word is no store key. A fact of a tool under `:depot` or
  `:permission` is a fact under a plain key, and the store reads nothing
  from it."
  {:softland.store/depot
   {:why           "a gate must read which gate a lane belongs to"
    :value         :depot-word
    :sits-on       :the-lane
    :setting       true
    :written-again false}
   :softland.store/permission
   {:why           "a gate and a read must find what a permission says and whether it stands"
    :value         :permission-value
    :sits-on       :the-permissions-own-id
    :setting       false
    :written-again true}
   :softland.store/who-may-read-acts
   {:why           "a read must find who may read a lane's acts whole"
    :value         :who-may-read-acts-word
    :sits-on       :the-lane
    :setting       true
    :written-again true}
   :softland.store/builds-on
   {:why           "a read must find the lanes that a lane builds on, in order"
    :value         :lane-list
    :sits-on       :the-lane
    :setting       true
    :written-again true}
   :softland.store/marked-keys
   {:why           "a gate must read for which keys it keeps the facts by value"
    :value         :key-set
    :sits-on       :the-lane
    :setting       true
    :written-again true}
   :softland.store/limits
   {:why           "a gate must read the numbers that it holds the lane's acts to"
    :value         :limits
    :sits-on       :the-lane
    :setting       true
    :written-again true}})

(def limits-key
  :softland.store/limits)

(def permission-key
  :softland.store/permission)

(def setting-keys
  (into #{} (keep (fn [[k entry]] (when (:setting entry) k))) store-keys))

(def second-write-settings
  "The settings that take a second write: the system writes the lane's
  limits, and an owner of the lane each of the others."
  (into #{} (keep (fn [[k entry]] (when (and (:setting entry) (:written-again entry)) k))) store-keys))

(defn store-key?
  [k]
  (contains? store-keys k))

(defn- in-store-namespace?
  "The namespace is taken exactly: a key with no namespace is not in it, and
  `softland.store.x` is another namespace. A key that is a UUID has none."
  [k]
  (and (keyword? k) (= store-namespace (namespace k))))

;; ------------------------------------------------------- the declared shape

(def shapes
  "The door's map of shapes: each entry of `softland.store.act/shapes`, and
  more in the same language. `:arrived-act` is the two parts that the
  door adds and then the six parts of the maker's `:act`, read from
  `act.clj`'s map in its order and with its options. `:lane-list`,
  `:key-set` and `:limits` say no limit: a rule holds each, with a word of
  its own. A value is never a list, so what fits `:lane-list` is a vector.

  The order of the parts is the order of the checks. A time that is absent,
  nil, no fixed-width integer, or below zero gives `:no-door-time`: one word
  for each of them. `:act-id` names no word: a thing whose act-id does not
  fit is a stray and never reaches `check`.

  A record that arrives with no time is refused, and the refusal is
  recorded under its act-id: such a thing has a usable act-id, so it is no
  stray and a gate can answer it.

  `:permission-value` is what a permission says. `:allows` holds some of
  four rights, each there or absent: `:see`; `:write`, whose one value
  today is `:all`; `:give`, the rights that its holder may pass on to
  another, `:give` itself among them when she may pass the right to give,
  and `:everyone` when she may give or raise a permission held by everyone;
  and `:owner`. `:covers` is the default group of a lane, or one exact act
  by the digest of the act as its maker made it
  (`softland.store.door.digest/hex-for-a-yes`). `:given-by` is the author
  of the act that gave it and `:under`
  the permission that that act named; both stay as they are when the
  permission is changed. `:lent-from`, when it is there, is the permission
  that this one falls with and never allows more than; without it the
  permission stands on its own. A part that is absent and a part that is
  nil are one: the one form holds neither (`permission-value`)."
  (assoc act/shapes
         :arrived-act  (into [:parts
                              [:act-id :act-id]
                              [time-part [:int {:min 0}] {:reason :no-door-time}]]
                             (rest (get act/shapes :act)))
         :depot-word   [:enum :streaming :microbatch]
         :who-may-read-acts-word [:enum :members :everyone]
         :lane-list   [:seq-of :id]
         :key-set      [:set-of :id]
         :limits
         [:parts
          [:facts       [:int {:min 0}] {:optional true :left-out true}]
          [:based-on    [:int {:min 0}] {:optional true :left-out true}]
          [:value-bytes [:int {:min 0}] {:optional true :left-out true}]
          [:act-bytes   [:int {:min 0}] {:optional true :left-out true}]
          [:builds-on   [:int {:min 0}] {:optional true :left-out true}]
          [:marked-keys [:int {:min 0}] {:optional true :left-out true}]]
         :permission-value
         [:parts
          [:holder    :holder-party]
          [:allows    :allows]
          [:covers    :covers]
          [:given-by  :author-party]
          [:under     :uuid          {:optional true :left-out true}]
          [:lent-from :uuid          {:optional true :left-out true}]]
          :allows
          [:parts
           [:see   [:enum true]                                         {:optional true :left-out true}]
           [:write [:enum :all]                                         {:optional true :left-out true}]
           [:give  [:set-of [:enum :see :write :give :owner :everyone]] {:optional true :left-out true :empty :malformed}]
           [:owner [:enum true]                                         {:optional true :left-out true}]]
          :covers
          [:or [:tuple [:enum :default-group] :id]
               [:tuple [:enum :exact-act] :digest-hex]]))

(def owner-allows
  "What an owner's permission allows: everything over a lane. Seeing,
  writing, giving each right on, to named parties and to everyone, the
  right to give and owning among them, and with `:owner` its settings and
  the end of any permission over it."
  {:see true :write :all :give #{:see :write :give :owner :everyone} :owner true})

(defn permission-value
  "The one form of what a permission says, or nil for a thing that is no
  such value: one that does not fit `:permission-value`, that allows
  nothing, or that allows owning and not everything (`owner-allows`). A
  lane always has an owner, and an owner that could not see, write or give
  owning on would hold a lane that nobody can hand over. A part that was
  given as nil is absent from the one form, so two values that say the same
  have one text. It never throws."
  [v]
  (try (let [[verdict one-form] (act/as-shape shapes :permission-value v)
             allows (:allows one-form)]
         (when (and (= :ok verdict)
                    (seq allows)
                    (or (not (:owner allows)) (= owner-allows allows)))
           one-form))
       (catch Throwable _ nil)))

(def rules
  "What a thing that has the shape `:arrived-act` must also keep, each with
  its reason, in the order of the checks. `rule-checks` holds the code, and
  `measures` the count of each rule of a limit; the reason of such a rule
  is its word at the lane's number (`size-words`). No rule reads the value
  of a fact under a plain key: the last step of the check holds the bytes
  of such a value (`with-texts`).

  No marked key is in the store's namespace, so the store's own facts are
  never kept by value. Each rule of a store key keeps a fact with no value;
  a gate refuses the retract, but for a permission's, which is its end.

  The three rules of a lane's limits come first: no lane's number can come
  before them, so a fact that names a limit over the ceiling is refused
  before a gate reads a row (`check`). They read only a fact under the
  limits key. `:store-key-is-known` comes before the rules of the other
  store keys. So a fact whose key is in `softland.store` and is not one of
  `store-keys` gets `:store-key-not-known` and none of their words,
  whether it has a value or none.

  `:place-named-once` holds a permission too: an act names the id of a
  permission in one fact at most, so no permission is changed twice, or
  given and ended, in one act."
  (into (vec act/rules)
        [[:limits-fact-holds-limits            :limits-fact-not-limits]
         [:limits-not-over-the-ceiling         :limit-over-the-ceiling]
         [:limits-not-below-the-floor          :limit-below-the-floor]
         [:facts-within-the-limit              :too-many-facts]
         [:based-on-within-the-limit           :too-many-based-on]
         [:store-key-is-known                  :store-key-not-known]
         [:depot-fact-holds-a-depot-word       :depot-fact-not-a-depot-word]
         [:permission-fact-sits-on-an-id       :permission-fact-not-on-an-id]
         [:permission-fact-holds-a-permission  :permission-fact-not-a-permission]
         [:who-may-read-acts-fact-holds-its-word :who-may-read-acts-fact-not-members-or-everyone]
         [:builds-on-fact-holds-lanes         :builds-on-fact-not-a-list-of-lanes]
         [:builds-on-within-the-limit          :builds-on-too-many-lanes]
         [:marked-keys-fact-holds-keys         :marked-keys-fact-not-a-set-of-keys]
         [:marked-keys-within-the-limit        :too-many-marked-keys]
         [:marked-keys-are-plain-keys          :marked-key-in-the-stores-namespace]
         [:place-named-once                    :place-named-twice]
         [:no-fact-replaces-a-fact-of-its-act  :replaces-own-fact]
         [:ids-within-the-limit                :id-too-long]]))

(def stray-reasons
  "In the order in which they are tested: the first four by `stray-reason`,
  from the thing alone, and the last by a gate's walk, which reads its own
  record for it (`softland.store.gate.walk/begin`). A stray is a thing that
  gets no answer; a gate keeps its digest under its word. The set is
  closed: a gate's map of strays has these keys and no other."
  [:no-act-id
   :act-id-malformed
   :id-too-long
   :act-id-of-another-lane
   :lane-of-the-other-gate])

(def reasons
  "Every word with which `check` refuses."
  (into #{:malformed :unknown-part :value-too-large :act-too-large :number-or-keyword-too-long}
        (concat (map second rules)
                (map :store (vals size-words))
                (for [shape (vals shapes)
                      :when (= :parts (first shape))
                      [_ _ opts] (rest shape)
                      word (keep #(get opts %) [:reason :absent :empty])]
                  word))))

;; ------------------------------------------------------------ the text of an id

(defn id-text
  "The printed text of an id or of a fact's key. It holds no space, and a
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

(defn act-id-in-lane?
  "It never throws, whatever x is."
  [lane x]
  (try (and (= :ok (first (act/as-shape shapes :act-id x)))
            (= lane (nth x 0)))
       (catch Throwable _ false)))

;; ------------------------------------------------------ the code of the rules

(def ^:private digits-in-a-bit
  "log10 of 2: a whole number of n bits has about n times this many digits."
  0.30102999566398120)

(defn- digits-between
  "Two bounds on the count of the decimal digits of the magnitude of b, from
  its bits alone: no digit is made."
  [^BigInteger b]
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
      (instance? BigInt x) (let [b (.toBigInteger ^BigInt x)
                                 [least greatest] (digits-between b)]
                             (within? [(+ 1 (long least)) (+ 2 (long greatest))] #(str b "N")))
      (instance? BigInteger x) (let [[least greatest] (digits-between x)]
                                 (within? [(+ 1 (long least)) (+ 2 (long greatest))] #(str x "N")))
      ;; Its text: its digits, with a sign, a point, "0." and five zeros,
      ;; or an exponent of an int, which add 16 characters at most, and M.
      (decimal? x) (let [[least greatest] (digits-between (.unscaledValue ^BigDecimal x))]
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

(defn- plain-map?
  [x]
  (and (map? x) (not (record? x))))

(defn- each-fact?
  [fact-ok? act]
  (every? fact-ok? (:facts act)))

(defn- value-fits-its-key?
  "A fact with no value keeps the rule; a gate refuses it by its own step."
  [k act]
  (let [shape (get-in store-keys [k :value])]
    (each-fact? (fn [fact]
                  (or (not= k (:k fact))
                      (nil? (:v fact))
                      (= :ok (first (act/as-shape shapes shape (:v fact))))))
                act)))

(defn- most-held
  "The most entries that one fact under the key holds; 0 when no fact of the
  act is under it with a value. What must hold: the rule of the value's
  shape passed, so the value is a vector or a set."
  [k act]
  (transduce (keep (fn [fact] (when (and (= k (:k fact)) (some? (:v fact))) (count (:v fact)))))
             max 0 (:facts act)))

(defn limits-value
  "The one form of a lane's limits: a map of each number that v names, or
  nil for a thing that is no such value. The floor and the ceiling are
  rules of their own. It never throws."
  [v]
  (try (let [[verdict one-form] (act/as-shape shapes :limits v)]
         (when (= :ok verdict) one-form))
       (catch Throwable _ nil)))

(defn lane-limits
  "The numbers that a lane holds its acts to, when its limits fact holds v:
  each that v names, and the default of each other. nil, which is no fact,
  gives every default. It never throws."
  [v]
  (merge default-limits (limits-value v)))

(defn- each-limits-value?
  "What must hold: the rule of the limits' shape passed."
  [ok? act]
  (each-fact? (fn [fact] (or (not= limits-key (:k fact))
                             (nil? (:v fact))
                             (ok? (limits-value (:v fact)))))
              act))

(defn- permission-value-ids
  "Each id that what a permission says holds, of which a key of a row is
  made: its holder, its giver, and the lane whose default group it
  covers. A UUID prints to 36 characters and is not among them."
  [v]
  (when (map? v)
    (let [[kind what] (:covers v)]
      (remove nil? [(:holder v) (:given-by v)
                    (when (= :default-group kind) what)]))))

(defn- ids-of
  "Each id that an act holds, wherever it sits, and each fact's key. A key
  of a row is built from each lane that a builds-on fact names and each key
  that a marked-keys fact holds, so they are held to the limit with the
  rest. The uuid of an act-id is not among them: it prints to 36
  characters. What must hold: the rules of the store keys' values passed."
  [act]
  (let [lane-of (fn [act-id] (when act-id [(nth act-id 0)]))]
    (concat [(:who act) (:lane act)]
            (lane-of (:act-id act))
            (mapcat (fn [[act-id _]] (lane-of act-id)) (keys (:based-on act)))
            (mapcat (fn [fact]
                      (concat [(:e fact) (:k fact)]
                              (lane-of (first (:replaces fact)))
                              (when (= permission-key (:k fact))
                                (permission-value-ids (:v fact)))
                              (when (contains? #{:softland.store/builds-on :softland.store/marked-keys}
                                               (:k fact))
                                (:v fact))))
                    (:facts act)))))

(def ^:private measures
  "For each rule of a limit: the limit's name, and what the rule counts of
  an act that has the shape `:arrived-act`. `check` holds the count to the
  ceiling and keeps it, so that `held-to` can hold it to a lane's number."
  {:facts-within-the-limit       [:facts (fn [act] (count (:facts act)))]
   :based-on-within-the-limit    [:based-on (fn [act] (count (:based-on act)))]
   :builds-on-within-the-limit   [:builds-on (fn [act] (most-held :softland.store/builds-on act))]
   :marked-keys-within-the-limit [:marked-keys (fn [act] (most-held :softland.store/marked-keys act))]})

(def ^:private rule-checks
  "The code of each rule of `rules` that is not one of `measures`. Each
  takes an act that has the shape `:arrived-act`, in the one form that the
  engine gave, and may rest on the rules before it: `check` stops at the
  first that is broken."
  {:store-key-is-known
   (fn [act] (each-fact? (fn [fact] (or (not (in-store-namespace? (:k fact)))
                                        (store-key? (:k fact))))
                         act))

   :depot-fact-holds-a-depot-word
   (fn [act] (value-fits-its-key? :softland.store/depot act))

   ;; A permission's id is a UUID: a holder and a lane are named by ids of
   ;; other kinds, so no permission lands on the place of one.
   :permission-fact-sits-on-an-id
   (fn [act] (each-fact? (fn [fact] (or (not= permission-key (:k fact))
                                        (uuid? (:e fact))))
                         act))

   ;; A permission fact with no value says nothing: it is an end, and a
   ;; gate holds it to the permission at its place.
   :permission-fact-holds-a-permission
   (fn [act] (each-fact? (fn [fact] (or (not= permission-key (:k fact))
                                        (nil? (:v fact))
                                        (some? (permission-value (:v fact)))))
                         act))

   :who-may-read-acts-fact-holds-its-word
   (fn [act] (value-fits-its-key? :softland.store/who-may-read-acts act))

   :builds-on-fact-holds-lanes
   (fn [act] (value-fits-its-key? :softland.store/builds-on act))

   :marked-keys-fact-holds-keys
   (fn [act] (value-fits-its-key? :softland.store/marked-keys act))

   ;; A mark of one of the store's own keys is refused: a permission and a
   ;; setting are never kept in the order by value.
   :marked-keys-are-plain-keys
   (fn [act] (each-fact? (fn [fact] (or (not= :softland.store/marked-keys (:k fact))
                                        (nil? (:v fact))
                                        (not-any? in-store-namespace? (:v fact))))
                         act))

   :limits-fact-holds-limits
   (fn [act] (value-fits-its-key? limits-key act))

   :limits-not-over-the-ceiling
   (fn [act] (each-limits-value? (fn [limits] (every? (fn [[limit n]] (<= n (get ceiling limit))) limits)) act))

   :limits-not-below-the-floor
   (fn [act] (each-limits-value? (fn [limits] (every? (fn [[limit n]] (<= (get floor limit) n)) limits)) act))

   :place-named-once
   (fn [act] (apply distinct? (map (juxt :e :k) (:facts act))))

   :no-fact-replaces-a-fact-of-its-act
   (fn [act] (each-fact? (fn [fact] (not= (:act-id act) (first (:replaces fact))))
                         act))

   :ids-within-the-limit
   (fn [act] (every? id-within-the-limit? (ids-of act)))})

;; -------------------------------------------------------- the test for a stray

(defn stray-reason
  "nil for a thing that the gate can answer under its act-id, or the word of
  a stray. `:id-too-long`: an answer's key holds the lane of the act-id, so
  such a thing can have no answer. `:act-id-of-another-lane` covers a thing
  with no `:lane`.

  A thing that passes names one lane in its act-id and in its `:lane`. On
  either depot, when a client appended it, it is on the task of that lane,
  which is where its gate writes its answer and where a read by its act-id
  looks.

  It asks for no depot: an act-id says none, so the test is one for both
  gates. A thing for a lane of the other gate passes it: that it is a
  stray is a gate's to tell, with a read of its own record
  (`softland.store.gate.walk/begin`).

  It reads no time. A thing with a usable act-id and no usable time is no
  stray: `check` refuses it, and the refusal is recorded under its act-id.

  It never throws: a thing that throws while it is tested gives :no-act-id."
  [thing]
  (try
    (let [act-id (when (plain-map? thing) (get thing :act-id))]
      (cond
        (nil? act-id) :no-act-id
        (not= :ok (first (act/as-shape shapes :act-id act-id))) :act-id-malformed
        (not (id-within-the-limit? (nth act-id 0))) :id-too-long
        (not= (nth act-id 0) (get thing :lane)) :act-id-of-another-lane
        :else nil))
    (catch Throwable _ :no-act-id)))

;; ------------------------------------------------------------------ the check

(defn- in-its-one-form
  "What a permission says and a lane's limits, each in its one form; any
  other value as it is."
  [k v]
  (cond
    (nil? v) nil
    (= permission-key k) (permission-value v)
    (= limits-key k) (limits-value v)
    :else v))

(defn- with-texts
  "The last step of the check: the values. What must hold: the act is the
  engine's one form and kept each rule, so each value is in its normal
  form. `measured` is what the rules counted.

  Under a plain key the fact's `:v` becomes nil: a gate reads nothing of a
  tool's value. Under a store key `:v` stays beside the text, for a gate's
  checks. What a permission says, and a lane's limits, are put in the one
  form first (`in-its-one-form`), so the row's text is the text of that
  form.

  The step goes fact by fact, and ends at the first value that holds a
  token longer than `max-token-text`, `:number-or-keyword-too-long`, or whose text is
  over the ceiling's `:value-bytes`: no text of a later value is made. So
  of an act with such a value and too many bytes the word is the one of the
  value. `default-limits` says what the sum of `:act-bytes` counts. It
  keeps the bytes of the largest value under a plain key, and the sum.

  The text of each value is made once, and of the act's who and of its
  permission once. The count of a text makes no array."
  [act measured]
  (let [most-of-one (long (:value-bytes ceiling))
        texted (reduce (fn [[facts total largest] fact]
                         (let [v (in-its-one-form (:k fact) (:v fact))]
                           (cond
                             (nil? v)
                             [(conj facts (assoc fact :text nil)) total largest]

                             (not (tokens-within-the-limit? v))
                             (reduced :number-or-keyword-too-long)

                             :else
                             (let [^String value-text (text/text v)
                                   size (long (text/utf8-count value-text))
                                   plain? (not (store-key? (:k fact)))]
                               (if (and plain? (< most-of-one size))
                                 (reduced :over-the-ceiling)
                                 [(conj facts (cond-> (assoc fact :v v :text value-text)
                                                plain? (assoc :v nil)))
                                  (+ (long total) size)
                                  (if plain? (max (long largest) size) largest)])))))
                       [[] 0 0]
                       (:facts act))]
    (cond
      (identical? :over-the-ceiling texted) {:refuse (get-in size-words [:value-bytes :store])}
      (identical? :number-or-keyword-too-long texted) {:refuse :number-or-keyword-too-long}
      :else
      (let [[facts values-total largest] texted
            for-each-fact (+ (long (text/utf8-count (id-text (:who act))))
                             (long (if-let [permission (:permission act)]
                                     (text/utf8-count (id-text permission))
                                     0)))
            total (+ (long values-total) (* (count facts) for-each-fact))]
        (if (< (long (:act-bytes ceiling)) total)
          {:refuse (get-in size-words [:act-bytes :store])}
          {:ok (assoc act :facts facts)
           :measured (conj measured [:value-bytes largest] [:act-bytes total])})))))

(defn- check*
  [thing]
  (let [[verdict got] (act/as-shape shapes :arrived-act thing)]
    (if (= :no verdict)
      {:refuse (or got :malformed)}
      (loop [left rules
             measured []]
        (if-let [[rule reason] (first left)]
          (if-let [[limit counted] (get measures rule)]
            (let [n (long (counted got))]
              (if (< (long (get ceiling limit)) n)
                {:refuse (get-in size-words [limit :store])}
                (recur (rest left) (conj measured [limit n]))))
            (if ((get rule-checks rule) got)
              (recur (rest left) measured)
              {:refuse reason}))
          (with-texts got measured))))))

(defn check
  "The check of what arrived, held to the store's ceiling. What must hold:
  the thing is no stray (`stray-reason` gave nil for it). It never throws:
  each throw becomes :malformed. It gives one of two:

    {:ok act :measured counts}
        it is within the ceiling; what a lane's numbers say of it is
        `held-to`'s, once a gate has read them, after the standing of its
        sender
    {:refuse reason}
        no lane's numbers change it: a fault of the shape, of a rule or of
        a value, or a count over the ceiling, with the store's word for
        that limit (`size-words`)

  `counts` is `[limit n]` for each limit, in the order of the check.

  The shape, then the rules, then the values. So a fault of the maker's
  form comes out with `act.clj`'s own word, and of a thing with a fault that
  a rule names and a value over the bound, the rule's word is the one
  given.

  The one form on arrival. Each fact holds `:e`, `:k`, `:v`, `:replaces`
  and `:text`. `:text` is the one text of the fact's value in its normal
  form, a String: the fact's row takes it as it is. `:v` is the value for a
  fact under a store key, and nil for a fact under a plain key. A fact with
  no value holds nil for both. So a fact has a value exactly when its
  `:text` is not nil.

  Limits. It reads no record. It reads a thing over a limit once before its
  rule refuses it, and it makes the text of a value over the bound before
  it refuses the value."
  [thing]
  (try (check* thing)
       (catch Throwable _ {:refuse :malformed})))

(defn held-to
  "What `check` took, `{:ok act :measured counts}`, held to a lane's
  numbers, `limits`, each within the ceiling: {:ok act} or {:refuse
  reason}. The first count that the check kept, in its order, that is over
  the lane's number gives the lane's word for that limit (`size-words`).

  A fault that the check found is its word whatever the counts are, since
  no row of the lane is read for it: of an act with a count over the lane's
  number and a later fault at the ceiling, the word is the ceiling's, and
  of one with a later fault of a rule, the rule's. So the answer to a thing
  that the check refused says nothing of the lane's numbers, nor does the
  answer to one whose sender has no standing: a gate reads the numbers only
  after the standing (`softland.store.gate.walk`)."
  [checked limits]
  (if-let [limit (some (fn [[limit n]] (when (< (long (get limits limit)) (long n)) limit))
                       (:measured checked))]
    {:refuse (get-in size-words [limit :lane])}
    (dissoc checked :measured)))

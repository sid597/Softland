(ns softland.store.act
  "The act: its one form, edition 1 made again, declared as data in
  `shapes`, `kinds` and `rules`, and `parse`, the check of that form. Pure
  code.

  The form is what she sends: nine fields, and nothing else (laws 5, 34,
  38, 39, 42, 54, 57, 59; `R4/shapes.md` §1). Her signature rides beside
  it where signatures are on, and the door stamps five things on it; both
  are the door's declaration (`softland.store.door.declaration`). A gate
  accepts the whole act or refuses the whole act.

  The shape is code and not a fact in the store. Each shape that a tool
  gives enters the store as a fact, inside an act, so the shape of the act
  is the floor: it must hold when each fact is wrong. It is declared as data
  so that it can be read in one place, printed and shown. What is kept from
  the first kept act on is kept for good: a kind that this edition refuses
  is added later by a new list of fields, with this one still read (law 6).

  Who acts is a party, and a party's id says what it is: `:person.<id>`,
  `:agent.<id>`, `:run.<id>`, or `:system`. A person's id is the runtime's,
  opaque (9 October). An agent's and a run's id is a hash of its person and
  her pick (law 60, R1; `softland.store.door.ids`), written in its 36
  characters. A permission is held by a party or by everyone: `:anyone`,
  which is anyone at all, and `:anyone-signed-in`. Those two hold and never
  act: an act needs an author.

  What an act stands on is a list of item ids, `:stands-on` (law 59, Q1);
  whether each is hers is the gate's. What it starts is one list, `:facts`:
  rows, and items of the store's own kinds. What it ends is a list of item
  ids, `:ends`. An item's id is a hash of the act's id and its index in
  `:facts` (R2), made and never sent."
  (:require [softland.store.door.ids :as ids]
            [softland.store.door.signature :as signature])
  (:import [clojure.lang BigInt]
           [java.math BigDecimal BigInteger]
           [java.util ArrayList]))

;; ------------------------------------------------- the words and the limits

(def version
  "The number of the list of fields: 1, made again (law 5, Q11 row 6). The
  list that carried this number before 15 December 2026 is not read: an
  act in it is refused `:old-list-of-fields`."
  1)

(def old-list
  "The six fields of the list that carried the number 1 before it was made
  again. An act whose fields are all among them, and that carries none of
  the fields that only the new list has, is in the old list."
  #{:version :who :lane :permission :based-on :facts})

(def ^:private only-in-the-new-list
  #{:pick :place :stands-on :ends})

(def store-namespace
  "The store owns the whole of it: an entry of `:facts` under a key with this
  namespace is an item of one of `kinds`, or it is refused. A row's key is
  never in it (28 November, entry 1)."
  "softland.store")

(def max-depth
  "How many collections a value can be inside. The store's own walks of a
  value keep a stack of their own: each ran whole at every depth that D5
  of `softland.store.gate-measures` tried, to 200,000, on a thread of
  1 MiB with the interpreter alone. The bound is for the walks that are
  not the store's (D5, cloud machine of 4 vCPU, OpenJDK 21, 7 December
  2026, each on a thread of 1 MiB with the interpreter alone).

  On a worker, Rama's serializer, Nippy, freezes the thing that a gate
  keeps, on the task's thread, and thaws the record of a depot there. Its
  freeze ran whole to 449 collections of sets, 472 of maps and 622 of
  vectors, and its thaw to 740. So at 256 the freeze takes about 584 KiB,
  and leaves about 440 KiB of a stack of 1 MiB to the frames above it: less
  than the half that this bound first kept for them. A stack of 2 MiB keeps
  more than half. A worker's task threads take the JVM's default stack,
  1 MiB on a 64-bit Linux, unless `-Xss` names another: Rama 1.6.0 makes
  its threads with no size of their own (read from its classes; Rama's docs
  do not say which stack a task's thread gets). A deployment names it in
  `worker.child.opts`, the options of each worker's JVM (Rama's default
  `-Xmx4096m`), which it gives with `--configOverrides` at each deploy and
  each update of a module.

  The wire's printer and reader run in the runtime's process, whose own
  options set its stack: they ran whole to 759 and 2,218 collections.

  A value sits four collections deep in a thing at most (the thing, its
  `:facts`, an entry, a kind's payload), so the door's ceiling on how deep a
  thing goes is this and four (`softland.store.door.ceilings`)."
  256)

;; ---------------------------------------------------------------- the leaves

(def ^:private token-pattern
  "The name, and the namespace, of a keyword whose printed form reads back as
  the same keyword: letters, digits and a few signs. It takes no mark, so a
  keyword in a script that is written with marks, as Devanagari is, does not
  pass, though EDN's reader reads it back (archive-2026-12-20:src-store/README.md, 7 December
  2026, entry 2)."
  #"[\p{L}*+!_?$%&=<>.\-][\p{L}\p{N}*+!_?$%&=<>.\-'#]*")

(defn- ascii-table
  "For each of the 128 ASCII codes, whether `token-pattern` takes s-of the
  code: made by the pattern itself, so the two cannot differ below U+0080."
  ^booleans [s-of]
  (let [t (boolean-array 128)]
    (dotimes [c 128] (aset t c (boolean (re-matches token-pattern (s-of (char c))))))
    t))

(def ^:private token-first
  "Whether the pattern takes an ASCII character first in a name."
  (ascii-table str))

(def ^:private token-rest
  "Whether the pattern takes an ASCII character after the first: an `a`, which
  it takes first, then that character."
  (ascii-table #(str "a" %)))

(defn- token?
  "True when s fits `token-pattern`. A name of ASCII characters alone is
  read against `token-first` and `token-rest`, which the pattern made; a
  name with any other character is read by the pattern. The act's proof
  holds the two to one answer. The tables are some five times as fast as
  the pattern, and a keyword is read at the door three times: as the act is
  read, as the ceilings count it and as its text is written (A2, N3)."
  [^String s]
  (let [n (.length s)
        ^booleans first-t token-first
        ^booleans rest-t token-rest]
    (if (zero? n)
      false
      (let [c (int (.charAt s 0))]
        (cond
          (>= c 128) (boolean (re-matches token-pattern s))
          (not (aget first-t c)) false
          :else (loop [i 1]
                  (if (== i n)
                    true
                    (let [c (int (.charAt s i))]
                      (cond
                        (>= c 128) (boolean (re-matches token-pattern s))
                        (aget rest-t c) (recur (inc i))
                        :else false)))))))))

(defn readable-keyword?
  "True for a keyword whose printed form reads back as the same keyword."
  [x]
  (boolean (and (keyword? x)
                (token? (name x))
                (let [ns (namespace x)] (or (nil? ns) (token? ns))))))

(defn- below-u+d800?
  [^String s]
  (let [n (.length s)]
    (loop [i 0]
      (cond
        (>= i n) true
        (< (int (.charAt s i)) 0xD800) (recur (inc i))
        :else false))))

(defn id-keyword?
  "True for a keyword that can be an id: it reads back, and no UTF-16 unit
  of its namespace or of its name is from U+D800 on. Such a unit is half of
  a letter outside the first plane, or a letter from U+E000 on.

  Why. A table keeps its String keys by code point, and a key is made of
  the printed texts of ids (`softland.store.record.rows`). Rama was seen to
  cut a range of keys by Java's order of Strings, which compares UTF-16
  units, and the two orders differ only where a text holds such a unit.
  So every id can be an end of a range, as it can be written and read
  (archive-2026-12-20:src-store/README.md, 7 December 2026). A keyword in a value is held to
  `readable-keyword?` alone: no key is made of a value."
  [x]
  (boolean (and (readable-keyword? x)
                (below-u+d800? (name x))
                (let [ns (namespace x)] (or (nil? ns) (below-u+d800? ns))))))

(defn well-formed-string?
  "True for a string in which each surrogate is half of a pair: a high one,
  U+D800 to U+DBFF, with a low one, U+DC00 to U+DFFF, right after it. Only
  such a string has UTF-8. Java writes `?` in the place of a half that
  stands alone, and Rama's writing of a record does the same, so the store
  would keep another string than its maker's, and take a digest of that
  other one. What must hold: x is a String."
  [x]
  (let [^String s x
        n (.length s)]
    (loop [i 0]
      (if (>= i n)
        true
        (let [c (int (.charAt s i))]
          (cond
            (< c 0xD800) (recur (inc i))
            (< c 0xDC00) (if (and (< (inc i) n)
                                  (<= 0xDC00 (int (.charAt s (inc i))) 0xDFFF))
                           (recur (+ i 2))
                           false)
            (< c 0xE000) false
            :else (recur (inc i))))))))

(defn- fits-long?
  [x]
  (<= Long/MIN_VALUE x Long/MAX_VALUE))

(def max-number-bits
  "How many bits a big whole number, or the unscaled value of a decimal, can
  have as it arrives: 217,706, the most that a number of 65,536 decimal
  digits has, which is the most characters that the text of a number can
  have (`softland.store.door.declaration/max-token-text`). So no number
  that the wire carries is over it, and none in its normal form that the
  declaration takes.

  Why a bound on the number as it arrived, beside the bound on its text. A
  decimal's text leaves out its trailing zeros, so `1` and a million zeros
  has a text of eleven characters, and every walk that makes that text, or
  the decimal's normal form, pays for the million. With this bound a walk
  reads the length of a number's bits first, which costs nothing, and makes
  no text and no normal form of a number over it."
  217706)

(defn too-long-a-number?
  "True for a big whole number or a decimal over `max-number-bits`, read
  from the length of its bits: no digit is made and no zero is stripped.
  False for anything else. It never throws."
  [x]
  (cond
    (instance? BigInt x) (< (long max-number-bits) (.bitLength ^BigInt x))
    (instance? BigInteger x) (< (long max-number-bits) (.bitLength ^BigInteger x))
    (instance? BigDecimal x) (< (long max-number-bits) (.bitLength (.unscaledValue ^BigDecimal x)))
    :else false))

(def ^:private powers-of-ten
  "10 to the power 2^k, for k from 0 to 15, each the square of the one
  before. A number within `max-number-bits` ends in 65,535 zeros at most,
  which is the sum of their sixteen exponents."
  (delay (vec (take 16 (iterate (fn [^BigInteger p] (.multiply p p)) BigInteger/TEN)))))

(defn- power-of-ten
  "10 to the power 2^k. Beyond the sixteen that are kept it is made by
  squaring, for a number over `max-number-bits`, which no caller of this
  namespace strips."
  ^BigInteger [k]
  (let [kept @powers-of-ten]
    (if (< (long k) (count kept))
      (nth kept k)
      (loop [^BigInteger p (peek kept)
             at (dec (count kept))]
        (if (= at (long k)) p (recur (.multiply p p) (inc at)))))))

(defn stripped
  "A decimal without its trailing zeros: what `stripTrailingZeros` gives,
  the same unscaled value and the same scale, and its throw where the scale
  would pass below an int.

  Why not the JDK's own. It divides by ten once for each zero, each time
  the whole number: time that grows with the square of the zeros, 949 ms
  for 65,533 of them where this takes 4 ms (JDK 21, Sid's desktop, 13
  December 2026). Here the zeros go out by powers of ten that double, up
  while the number divides and then down, so a number is divided some
  thirty times at most, and a number that ends in no zero once, by ten.

  A number whose lowest bit set is below the eighth ends in fewer than
  eight zeros, since each zero is a factor of two too: it is the JDK's,
  which divides it eight times at most; so is zero. Every other number
  takes the powers, whatever its size: for a 1 and 64 zeros the JDK's 65
  divisions took 2.0 µs, the powers 0.43 µs (A2, N3; JDK 21, 16 December
  2026). The two give one unscaled value and one scale, which the act's
  proof holds."
  ^BigDecimal [^BigDecimal x]
  (let [u (.unscaledValue x)]
    (if (< (.getLowestSetBit u) 8)
      (.stripTrailingZeros x)
      (let [divided (fn [^BigInteger u k]
                      (let [p (power-of-ten k)]
                        (when (<= (.bitLength p) (.bitLength u))
                          (let [qr (.divideAndRemainder u p)]
                            (when (zero? (.signum ^BigInteger (aget qr 1)))
                              (aget qr 0))))))
            [^BigInteger up-u up-zeros stopped-at]
            (loop [k 0 u u zeros 0]
              (if-let [q (divided u k)]
                (recur (inc k) q (+ zeros (bit-shift-left 1 k)))
                [u zeros k]))
            [^BigInteger left zeros]
            (loop [k (dec (long stopped-at)) u up-u zeros (long up-zeros)]
              (if (neg? k)
                [u zeros]
                (if-let [q (divided u k)]
                  (recur (dec k) q (+ zeros (bit-shift-left 1 k)))
                  (recur (dec k) u zeros))))
            scale (- (long (.scale x)) (long zeros))]
        (cond
          (zero? (long zeros)) x
          (<= Integer/MIN_VALUE scale Integer/MAX_VALUE) (BigDecimal. left (int scale))
          :else (throw (ArithmeticException. "Underflow")))))))

(defn- scalar-value?
  "true or false for a thing that is no map, vector or set; nil for one,
  whose parts are to be walked; `:too-long` for a number over
  `max-number-bits`."
  [x]
  (cond
    (nil? x) true
    (boolean? x) true
    (string? x) (well-formed-string? x)
    (keyword? x) (readable-keyword? x)
    (uuid? x) true
    (int? x) true
    (instance? BigInt x) (if (too-long-a-number? x) :too-long true)
    (instance? BigInteger x) (if (too-long-a-number? x) :too-long true)
    (instance? Double x) (not (or (Double/isNaN x) (Double/isInfinite x)))
    (decimal? x) (if (too-long-a-number? x) :too-long true)
    (map? x) (if (record? x) false nil)
    (vector? x) nil
    (set? x) nil
    :else false))

(defn value-fault
  "nil for a value that the store can hold, or the word of what is wrong
  with it. `:malformed`: a part of it is no value, or sits inside more than
  `max-depth` collections; a ratio, a Java float, a list, a record and a
  string with half of a surrogate pair alone are no values.
  `:number-or-keyword-too-long`: each part is one, and a number among them
  is over `max-number-bits`. So `:malformed` is the word whenever both
  hold, whatever the order in which the walk meets them.

  `depth` is the number of collections already around x; a caller gives
  none. The walk keeps a stack of its own, so no depth of x overflows a
  thread's stack. It reads the bits of a number and no more: no text, no
  normal form and no hash of a part is made."
  ([x] (value-fault x 0))
  ([x depth]
   (let [things (ArrayList.)
         depths (ArrayList.)]
     (.add things x)
     (.add depths (long depth))
     (loop [too-long? false]
       (if (.isEmpty things)
         (when too-long? :number-or-keyword-too-long)
         (let [last-one (int (dec (.size things)))
               x (.remove things last-one)
               depth (long (.remove depths last-one))
               verdict (scalar-value? x)]
           (cond
             (= :too-long verdict) (recur true)
             (some? verdict) (if verdict (recur too-long?) :malformed)
             (>= depth max-depth) :malformed
             :else (let [inside (inc depth)]
                     (if (map? x)
                       (doseq [e x]
                         (.add things (key e)) (.add depths inside)
                         (.add things (val e)) (.add depths inside))
                       (doseq [part x]
                         (.add things part) (.add depths inside)))
                     (recur too-long?)))))))))

(defn value?
  "True for a value that the store can hold: one with no `value-fault`."
  ([x] (value? x 0))
  ([x depth] (nil? (value-fault x depth))))

(defn- normal-scalar
  [x]
  (cond
    (int? x) (long x)
    (instance? BigInt x) (if (fits-long? x) (long x) x)
    (instance? BigInteger x) (let [b (bigint x)] (if (fits-long? b) (long b) b))
    (instance? Double x) (if (zero? (double x)) 0.0 x)
    (decimal? x) (stripped x)
    :else x))

(defn- rebuilt?
  "True for a collection that `normal-value` builds again."
  [x]
  (or (map? x) (vector? x) (set? x)))

(defn- built
  "A collection of the kind of x, from the normal forms of its parts in the
  order in which x gives them: of a map, key, value, key, value."
  [x ^ArrayList parts]
  (cond
    (map? x) (loop [i 0 m (transient {})]
               (if (< i (.size parts))
                 (recur (+ i 2) (assoc! m (.get parts i) (.get parts (inc i))))
                 (persistent! m)))
    (vector? x) (vec parts)
    :else (into #{} parts)))

(defn normal-value
  "The one normal form of a value. It is = to the value given, so a value
  reads back as its maker gave it, however the maker built it. A vector
  comes back plain, never a subvector. What must hold: x is a value, as
  `value?` knows one. It does not examine x, and it goes as deep as x
  goes, with a stack of its own."
  [x]
  (if-not (rebuilt? x)
    (normal-scalar x)
    (let [stack (ArrayList.)
          frame (fn [x] (object-array [x (seq (if (map? x) (mapcat (fn [e] [(key e) (val e)]) x) x)) (ArrayList.)]))]
      (.add stack (frame x))
      (loop []
        (let [^objects top (.get stack (dec (.size stack)))]
          (if-let [s (aget top 1)]
            (let [part (first s)]
              (aset top 1 (next s))
              (if (rebuilt? part)
                (.add stack (frame part))
                (.add ^ArrayList (aget top 2) (normal-scalar part)))
              (recur))
            (let [made (built (aget top 0) (aget top 2))]
              (.remove stack (int (dec (.size stack))))
              (if (.isEmpty stack)
                made
                (do (.add ^ArrayList (aget ^objects (.get stack (dec (.size stack))) 2) made)
                    (recur))))))))))


(def everyone
  "The two holders that are everyone: anyone at all, and anyone signed in.
  They hold a permission and never act or ask."
  #{:anyone :anyone-signed-in})

(def ^:private party-pattern
  "The name of a party's id: its kind, a dot, and the id that the kind's
  namer gave it."
  #"(person|agent|run)\..+")

(defn party-kind
  "What a party is, read from its id: `:person`, `:agent`, `:run`,
  `:system`, or `:everyone` for one of `everyone`; nil for anything else.
  The kind is in the id so that a gate tells a person from an agent or a
  run with no read. An agent's and a run's id is a hash (law 60, R1), so
  after its dot it holds a UUID in its 36 characters
  (`softland.store.door.ids/party`); a person's id is the runtime's. It
  never throws."
  [x]
  (cond
    (= :system x) :system
    (contains? everyone x) :everyone
    (and (id-keyword? x) (nil? (namespace x)))
    (when-let [[_ kind] (re-matches party-pattern (name x))]
      (let [kind (keyword kind)]
        (if (= :person kind)
          kind
          (when (ids/party-uuid x) kind))))
    :else nil))

(defn author-party?
  "True for a party that can act, give and ask: a person, an agent, a run or
  the system."
  [x]
  (contains? #{:person :agent :run :system} (party-kind x)))

(defn holder-party?
  "True for what can hold a permission: a party that can act, or everyone."
  [x]
  (some? (party-kind x)))

(defn borrower?
  "True for an agent or a run: a party that holds only what is lent."
  [x]
  (contains? #{:agent :run} (party-kind x)))

(defn store-key?
  "True for a keyword of the store's namespace, taken exactly: a keyword with
  no namespace is not in it, and `softland.store.x` is another."
  [k]
  (and (keyword? k) (= store-namespace (namespace k))))

;; ------------------------------------------------------- the declared shape

(def setting-values
  "The settings of edition 1, by name, each with the shape of its value. A
  setting is a slot by name (law 36); the store keys of the list before it
  was made again become these four (`R4/shapes.md` §6). Who may read a
  lane's acts whole is carried only as a setting, which law 40 bounds and
  the gate holds there. The two counts are the store's ceilings of the list
  before (1,024 lanes and 512 keys)."
  {:depot             [:enum :streaming :microbatch]
   :builds-on         [:seq-of :uuid {:max 1024}]
   :marked-keys       [:set-of :plain-key {:max 512}]
   :who-may-read-acts [:enum :members :everyone]})

(def piece-values
  "The pieces of the base's policy in edition 1, by name, each with the
  shape of its value (laws 9, 22, 30, 44, 50, 55, 58; `R4/shapes.md` §6).
  A cap is a limit's form: what it counts, and at most how many. The pace
  of making lanes is at most so many in a window of so many milliseconds.
  The door's distances are law 58's three. A sign-in way names a way that
  the runtime holds, until ways are stored code (law 30). Each shape is a
  session's, Sid's to stop."
  {:cap                    :limit
   :longest-chain-of-lends [:int {:min 1}]
   :who-may-make-a-lane    [:enum :anyone-signed-in :holders-of-a-right]
   :pace-of-making-lanes   [:parts
                            [:at-most [:int {:min 0}]]
                            [:per-ms  [:int {:min 1}]]]
   :door-distances         [:parts
                            [:time-behind-ms     [:int {:min 0}]]
                            [:time-ahead-ms      [:int {:min 0}]]
                            [:base-points-behind [:int {:min 0}]]]
   :sign-in-way            :word})

(def kinds
  "The kinds that an act starts in edition 1, besides a row: each is an
  entry of `:facts` under one of these store keys, whose value is its
  payload, a name of `shapes`. `:sits` is where the core's `Table.v3` puts
  it, for the reader: the gate holds it (law 57), and this check does not.
  What starts and ends each is the gate's too."
  {:softland.store/given               {:payload :permission          :sits :part}
   :softland.store/lent                {:payload :permission          :sits :part}
   :softland.store/narrowing           {:payload :narrowing           :sits :part}
   :softland.store/ownership           {:payload :ownership           :sits :fixed-path}
   :softland.store/owner-state         {:payload :owner-state         :sits :fixed-path}
   :softland.store/open                {:payload :open                :sits :fixed-path}
   :softland.store/voice               {:payload :voice               :sits :fixed-path}
   :softland.store/challenge           {:payload :challenge           :sits :fixed-path}
   :softland.store/i-am-here           {:payload :i-am-here           :sits :fixed-path}
   :softland.store/setting             {:payload :setting             :sits #{:part :fixed-path}}
   :softland.store/limit               {:payload :limit               :sits :part}
   :softland.store/piece               {:payload :piece               :sits :policy}
   :softland.store/hand                {:payload :hand                :sits :policy}
   :softland.store/key                 {:payload :key                 :sits :person}
   :softland.store/leave               {:payload :leave               :sits :person}
   :softland.store/whose-agent         {:payload :whose-agent         :sits :person}
   :softland.store/right-to-make-lanes {:payload :right-to-make-lanes :sits :person}})

(def waiting-kinds
  "Kinds that wait for a later edition (`R4/shapes.md`, \"Forms that wait
  by their nature\"): a stored rule and a global rule (laws 9, 13), a
  release (law 45), a hold on bytes (law 46). An entry under one of them
  is refused `:waits-for-a-later-edition`; so are a row that names bytes
  and an act that carries a cause (law 42)."
  #{:softland.store/rule :softland.store/global-rule
    :softland.store/release :softland.store/hold})

(def ^:private rights
  "A permission's three rights, each true or false, false when left out.
  `:give` passes the holder's rights to a named party: a person, an agent
  or a run. Giving to everyone is apart from it, and only an owner gives to
  everyone: that is a gate's rule (law 24; sitting 3, line 7), and this
  list of fields holds no place that lets a holder who is no owner do it."
  [[:see   [:enum true false] {:optional true :default false}]
   [:write [:enum true false] {:optional true :default false}]
   [:give  [:enum true false] {:optional true :default false}]])

(def shapes
  "The shape of an act, and of each thing that an act holds. Plain data. A
  shape is a leaf that code checks (`leaves`), another name of this map, or
  a form that `conform` reads.

  The order of the parts is the order of the checks: when a thing has two
  faults, the part that is declared first gives the reason. Before any
  part is read, a thing that holds a part that the list does not name is
  refused `:unknown-part`; but the part marked `:edition`, which says which
  list of fields the thing was made by, is read before that word is said. A
  thing of another edition is then refused with the edition's reason: the
  list of another edition can name the part.

  An `:optional` part can be absent or nil; the one form then holds nil for
  it, or its `:default`, or, when it is `:left-out`, nothing. A part that
  is also `:nil-kept` and that she gave as nil holds nil in the one form,
  so that a rule can tell it from a part she left out. A part with no
  `:reason` is refused `:malformed`. `:never` in place of a shape is a
  part that the thing does not carry at all: its reason says why.

  `[:entry kinds waits row]` is an entry of `:facts`: a map of one entry
  under a store key is an item of that kind, its value conformed to the
  kind's payload; under a key of `waits` it is refused
  `:waits-for-a-later-edition`; under another store key
  `:store-key-not-known`. Any other map is a row.

  A part marked `:names-an-item` holds the id of an item, or an id that the
  sender chooses and that can be an item's: a row's entity and key, a
  part's id in the place and in a cover. `content` writes the id of an item
  of the act's own there as its place in the act, and nowhere else: not in
  a pick, which is no item, and not inside a value (RA2, Break 6)."
  {:act
   [:parts
    [:version    [:enum version]                    {:reason :unknown-version :edition true}]
    [:who        :author-party                      {:reason :who-not-a-party}]
    [:lane       :uuid                              {:reason :lane-not-16-bytes}]
    [:pick       :uuid                              {:reason :pick-not-16-bytes}]
    [:place      :place                             {:reason :place-not-one-of-four :names-an-item true}]
    [:stands-on  [:seq-of :uuid]                    {:reason :stands-on-not-a-list-of-ids}]
    [:based-on   :based-on                          {:optional true :default {} :reason :based-on-not-ids-to-whole-numbers}]
    [:facts      [:seq-of :start]]
    [:ends       [:seq-of :uuid]                    {:optional true :default [] :reason :ends-not-a-list-of-ids :names-an-item true}]
    [:cause      :never                             {:reason :waits-for-a-later-edition}]
    [:because-of :never                             {:reason :waits-for-a-later-edition}]]

   ;; What she had seen (law 39; sitting 3, line 2): a map from a 16-byte id
   ;; to a whole number, and nothing else. What an id names and what a
   ;; number counts is the tool's; the code checks this form and holds it
   ;; against nothing. A tool with nothing to count writes 0. The count of
   ;; its entries is the door's ceiling (`softland.store.door.ceilings`).
   :based-on
   [:map-of :uuid [:int {:min 0 :below 4611686018427387904}]]

   ;; One place of four kinds (law 57, Q2). A part's id is an id as an
   ;; entity's is. The policy and a person's record are places of the base
   ;; alone (the rule `:place-in-its-lane`).
   :place
   [:or [:tuple [:enum :part] :id]
        [:tuple [:enum :fixed-path]]
        [:tuple [:enum :policy]]
        [:tuple [:enum :person] :person-party]]

   :start
   [:entry kinds waiting-kinds :row]

   ;; A row's three states (law 38, Q11 row 1): a value, or the slot `:is`,
   ;; never both and never neither (the rules). `:replaces` names a row by
   ;; its 16-byte id (law 39). A nil `:v` is no value; a row that gives
   ;; `:v` nil and the slot says two states, and is not read as the slot
   ;; alone (B9 of `R4/night/act-door-review.md`).
   :row
   [:parts
    [:e        :id                       {:names-an-item true}]
    [:k        :plain-key                {:reason :row-key-in-the-stores-namespace :names-an-item true}]
    [:v        :value                    {:optional true :left-out true :nil-kept true}]
    [:is       [:enum :hide :inherit]    {:optional true :left-out true :reason :row-slot-not-hide-or-inherit}]
    [:replaces :uuid                     {:optional true :left-out true :reason :replaces-not-16-bytes :names-an-item true}]
    [:digest   :never                    {:reason :waits-for-a-later-edition}]]

   ;; A cover is one value (law 29, Q11 row 4): a part by default, or one
   ;; exact act of a part, by its content digest.
   :covers
   [:or [:tuple [:enum :part] :id]
        [:tuple [:enum :exact] :id :digest-hex]]

   ;; Given or lent is the kind. `:from` is the permission it is given or
   ;; lent from; the gate writes who gave it.
   :permission
   (into [:parts [:holder :holder] [:covers :covers {:names-an-item true}]] (conj rights [:from :uuid {:names-an-item true}]))

   ;; The right left (law 26, Q11 row 5); the permission keeps its id.
   :narrowing
   [:parts [:of :uuid {:names-an-item true}] [:to :right]]

   :right
   (into [:parts [:covers :covers {:names-an-item true}]] rights)

   :ownership
   [:parts [:person :person-party]]

   ;; The owner state (laws 17, 21, 53; Q11 row 3, Q4, Q16 line 6). The
   ;; state it was written against is named in `:stands-on` (law 59).
   :owner-state
   [:parts
    [:seats       [:seq-of :seat]                               {:empty :payload-not-of-its-kind}]
    [:T           [:int {:min 1}]]
    [:counting    [:enum :weights]]
    [:timer       [:int {:min 1}]                               {:optional true}]
    [:signatures  [:enum true false]]
    [:voice       :voice-defaults]
    [:stops-clock [:enum :any-taken-act-on-the-fixed-path]]]

   :seat
   [:parts [:ownership :uuid {:names-an-item true}] [:person :person-party] [:weight [:int {:min 1}]]]

   :voice-defaults
   [:parts
    [:dies-with-state [:enum true false]]
    [:taken-back      [:enum true false]]
    [:lent            [:enum true false]]]

   :open        [:parts]
   :voice       [:parts [:agrees-to :digest-hex] [:under :uuid {:names-an-item true}]]
   :challenge   [:parts [:against :uuid {:names-an-item true}]]
   :i-am-here   [:parts]

   :setting
   [:parts [:name (into [:enum] (keys setting-values)) {:reason :setting-not-known}] [:value :value]]

   ;; By default a limit counts the items started (K218).
   :limit
   [:parts [:counts [:enum :items-started] {:optional true :default :items-started}] [:at-most [:int {:min 0}]]]

   :piece
   [:parts [:piece :piece-name {:reason :piece-not-known}] [:value :value]]

   :hand
   [:parts [:holder :holder] [:piece :piece-name {:reason :piece-not-known}]]

   :piece-name
   (into [:enum] (keys piece-values))

   ;; The scheme is read first: it says what the public key's bytes are.
   :key
   [:parts [:scheme [:enum :ed25519] {:reason :scheme-not-known}] [:public :key-hex]]

   :leave       [:parts]
   :whose-agent [:parts [:agent :borrower-party] [:pick :uuid]]

   :right-to-make-lanes
   [:parts [:holder :holder] [:from :uuid {:optional true :left-out true :names-an-item true}]]})

(def ^:private nesting
  "For a named shape, how many times it can be around one place, the place's
  own counted. A name that is not here has the number 1, so no shape goes
  round. No shape of this declaration is inside itself."
  {})

(def rules
  "What a shape cannot say: a rule relates two places of the act. Each entry
  is a rule and its reason, in the order of the checks; `rule-checks` holds
  the code."
  [[:place-in-its-lane             :place-only-in-the-base]
   [:stands-on-names-each-once     :stands-on-names-an-id-twice]
   [:ends-names-each-once          :ends-names-an-id-twice]
   [:does-something                :empty-act]
   [:each-row-says-a-state         :row-says-no-state]
   [:each-row-says-one-state       :row-says-two-states]
   [:one-row-for-a-cell            :cell-named-twice]
   [:no-row-replaces-its-own-act   :replaces-own-item]
   [:each-setting-fits-its-name    :setting-not-of-its-name]
   [:each-piece-fits-its-name      :piece-not-of-its-name]])

;; ------------------------------------------ what the declaration says, as sets

(defn- parts-of
  "The parts that a thing of the shape can carry: not those it never does."
  [shape-name]
  (into #{} (comp (remove (fn [[_ shape]] (= :never shape))) (map first)) (rest (get shapes shape-name))))

(def act-parts
  "`parse` refuses a part that is not one of them: a tool adds facts, never
  a part."
  (parts-of :act))

(def row-parts
  (parts-of :row))

(def content-parts
  "What an act does: the parts that its content digest covers (laws 29, 53;
  `R4/shapes.md` §5, lines 4 and 5). Not its sender, her pick, its lane,
  what it stands on or what she had seen."
  [:version :place :facts :ends])

(def ^:private entry-words
  #{:store-key-not-known :waits-for-a-later-edition :payload-not-of-its-kind})

(def reasons
  "Every word with which `parse` refuses."
  (into (into #{:malformed :unknown-part :number-or-keyword-too-long :old-list-of-fields} entry-words)
        (concat (map second rules)
                (for [shape (vals shapes)
                      :when (and (vector? shape) (= :parts (first shape)))
                      [_ _ opts] (rest shape)
                      word (keep #(get opts %) [:reason :absent :empty])]
                  word))))

;; ---------------------------------------------------------------- the leaves

(def ^:private hex-pattern #"(?:[0-9a-f]{2})+")

(def ^:private leaves
  "The shapes that code checks, by name: the only places where the check of
  a shape is code and not data. Each takes a thing and gives [:ok, its
  normal form], or nil when the thing does not fit."
  {:id    (fn [x] (when (or (id-keyword? x) (uuid? x)) [:ok x]))
   :uuid  (fn [x] (when (uuid? x) [:ok x]))
   :int   (fn [x] (when (int? x) [:ok (long x)]))
   :word  (fn [x] (when (id-keyword? x) [:ok x]))
   :value (fn [x] (let [fault (value-fault x)]
                    (cond (nil? fault) [:ok (normal-value x)]
                          (not= :malformed fault) [:no fault])))
   :plain-key      (fn [x] (when (and (or (id-keyword? x) (uuid? x)) (not (store-key? x))) [:ok x]))
   :author-party   (fn [x] (when (author-party? x) [:ok x]))
   :holder-party   (fn [x] (when (holder-party? x) [:ok x]))
   ;; `:system` holds nothing (law 23).
   :holder         (fn [x] (when (contains? #{:person :agent :run :everyone} (party-kind x)) [:ok x]))
   :person-party   (fn [x] (when (= :person (party-kind x)) [:ok x]))
   :borrower-party (fn [x] (when (borrower? x) [:ok x]))
   ;; 32 bytes as 64 lower-case hex digits: a content digest.
   :digest-hex (fn [x] (when (and (string? x) (= 64 (count x)) (re-matches hex-pattern x)) [:ok x]))
   ;; An Ed25519 public key: 32 bytes, 64 hex digits (RFC 8032), and no
   ;; key of small order, for which a signature can be made without the
   ;; private key (`softland.store.door.signature/ed25519-public-key?`).
   :key-hex    (fn [x] (when (signature/ed25519-public-key? x) [:ok x]))
   ;; A run of bytes of any scheme, up to 512 of them: a signature.
   :hex        (fn [x] (when (and (string? x) (<= 2 (count x) 1024) (re-matches hex-pattern x)) [:ok x]))})

;; ---------------------------------------------------------------- the engine

(declare conform)

(defn- conform-all
  [declared pairs seen]
  (reduce (fn [[_ out] [shape x]]
            (let [[verdict normal :as got] (conform declared shape x seen)]
              (if (= :ok verdict) [:ok (conj out normal)] (reduced got))))
          [:ok []]
          pairs))

(defn- plain-map?
  [x]
  (and (map? x) (not (record? x))))

(defn- conform-parts
  [declared entries x seen]
  (let [in-order
        (fn [entries]
          (reduce
           (fn [[_ out] [part shape opts]]
             (let [reason (:reason opts :malformed)
                   given (get x part)]
               (cond
                 (= :never shape)
                 (if (contains? x part) (reduced [:no reason]) [:ok out])

                 (nil? given)
                 (cond
                   (not (:optional opts)) (reduced [:no (:absent opts reason)])
                   (and (:nil-kept opts) (contains? x part)) [:ok (assoc out part nil)]
                   (:left-out opts) [:ok out]
                   :else [:ok (assoc out part (:default opts))])

                 :else
                 (let [declared (if (contains? declared ::own-items)
                                  (assoc declared ::names-an-item (boolean (:names-an-item opts)))
                                  declared)
                       [verdict normal] (conform declared shape given seen)]
                   (cond
                     (= :no verdict) (reduced [:no (or normal reason)])
                     (and (:empty opts) (empty? normal)) (reduced [:no (:empty opts)])
                     :else [:ok (assoc out part normal)])))))
           [:ok {}]
           entries))]
    (cond
      (not (plain-map? x)) [:no :malformed]

      ;; A key that is no keyword is no part, and is not looked up: the
      ;; lookup would hash it, and Clojure's hash of a decimal strips its
      ;; zeros with the JDK (`stripped`).
      (let [named (into #{} (map first) entries)]
        (not-every? #(and (keyword? %) (contains? named %)) (keys x)))
      (let [edition (in-order (filter (fn [[_ _ opts]] (:edition opts)) entries))]
        (if (= :no (first edition)) edition [:no :unknown-part]))

      :else (in-order entries))))

(defn- conform-entry
  "An entry of `:facts`. A payload that is wrong with no word of its own is
  `:payload-not-of-its-kind`."
  [declared kinds waits row x seen]
  (if-not (plain-map? x)
    [:no :malformed]
    (let [k (when (= 1 (count x)) (key (first x)))]
      (if (store-key? k)
        (cond
          (contains? kinds k)
          (let [[verdict normal] (conform declared (get-in kinds [k :payload]) (val (first x)) seen)]
            (if (= :ok verdict)
              [:ok {k normal}]
              [:no (if (contains? #{nil :malformed} normal) :payload-not-of-its-kind normal)]))

          (contains? waits k) [:no :waits-for-a-later-edition]
          :else [:no :store-key-not-known])
        (conform declared row x seen)))))

(def ^:private id-leaves
  "The leaves that can hold an id of an item, inside a part marked
  `:names-an-item`: a 16-byte id, an id, and a row's key."
  #{:uuid :id :plain-key})

(defn- conform
  "The engine. `seen` is the count of each named shape that is around this
  place. The leaves and the nesting limits are this namespace's own,
  whatever map is given. The reason of a [:no reason] is nil when the shape
  names none; the part that holds the place then gives its own. A shape
  that the engine does not know fits nothing.

  When the map holds `::own-items`, a map from an id to a whole number, an
  id that fits a leaf of `id-leaves`, inside a part that the form marks
  `:names-an-item`, and is a key of it comes out as that number
  (`content`). Each part says it again for what is inside it. A `:value`
  is a leaf of its own, so nothing inside a value is renamed.

  It can throw, for a thing that throws when it is read. `parse` and
  `has-shape?` turn each throw into a refusal."
  [declared shape x seen]
  (if (keyword? shape)
    (if-let [leaf (get leaves shape)]
      (let [[verdict normal :as got] (or (leaf x) [:no nil])
            own (get declared ::own-items)]
        (if (and own (= :ok verdict) (get declared ::names-an-item) (contains? id-leaves shape) (contains? own normal))
          [:ok (get own normal)]
          got))
      (let [times (inc (get seen shape 0))]
        (if (and (contains? declared shape) (<= times (get nesting shape 1)))
          (conform declared (get declared shape) x (assoc seen shape times))
          [:no nil])))
    (let [[form & args] shape]
      (case form
        :enum
        (let [hits (filter #(= % x) args)]
          (if (seq hits) [:ok (first hits)] [:no nil]))

        :int
        (let [{lowest :min below :below} (first args)]
          (if (and (int? x)
                   (or (nil? lowest) (<= lowest x))
                   (or (nil? below) (< x below)))
            [:ok (long x)]
            [:no nil]))

        :tuple
        (if (and (vector? x) (= (count args) (count x)))
          (conform-all declared (map vector args x) seen)
          [:no nil])

        :seq-of
        (let [[of opts] args
              most (:max opts)]
          (if (and (sequential? x) (or (nil? most) (<= (bounded-count (inc most) x) most)))
            (conform-all declared (map (fn [v] [of v]) x) seen)
            [:no nil]))

        :set-of
        (let [[of opts] args
              most (:max opts)]
          (if (and (set? x) (or (nil? most) (<= (count x) most)))
            (let [[verdict normal :as got] (conform-all declared (map (fn [v] [of v]) x) seen)]
              (if (= :ok verdict) [:ok (into #{} normal)] got))
            [:no nil]))

        :map-of
        (let [[ks vs] args]
          (if (plain-map? x)
            (let [[verdict normal :as got] (conform-all declared (mapcat (fn [[k v]] [[ks k] [vs v]]) x) seen)]
              (if (= :ok verdict) [:ok (into {} (map vec) (partition 2 normal))] got))
            [:no nil]))

        :or
        (or (some (fn [alternative]
                    (let [got (conform declared alternative x seen)]
                      (when (= :ok (first got)) got)))
                  args)
            [:no nil])

        :parts
        (conform-parts declared args x seen)

        :entry
        (let [[kinds waits row] args]
          (conform-entry declared kinds waits row x seen))

        [:no nil]))))

(defn has-shape?
  "It never throws. For :act it examines the shape only, not the rules;
  `parse` examines both."
  [shape-name x]
  (try (= :ok (first (conform shapes shape-name x {})))
       (catch Throwable _ false)))

(defn based-on?
  "True for what an act's `:based-on` may hold: nil, which the one form
  makes {}, or a map of its form (`shapes`, `:based-on`). The door asks it,
  so that it appends no other (sitting 3, line 2). It never throws."
  [x]
  (or (nil? x) (has-shape? :based-on x)))

(defn as-shape
  "Gives the engine to another namespace, for a map of shapes in the
  language of `shapes`. The map may hold the entries of `shapes` and add its
  own. The reason is the word of the first part that is wrong, or nil when
  that part names none.

  The leaves and the nesting limits stay this namespace's, so a named shape
  of the caller's can be inside itself no times. It can throw, for a thing
  that throws when it is read; the caller turns a throw into a refusal, as
  `parse` does."
  [declared shape-name x]
  (conform declared shape-name x {}))

;; ---------------------------------------------------------------- the check

(defn row?
  "True for an entry of `:facts` in its one form that is a row: an item of
  a kind is a map of one entry under a store key."
  [entry]
  (contains? entry :e))

(defn kind-of
  "The store key of an entry that is an item of a kind, or nil for a row."
  [entry]
  (when-not (row? entry) (key (first entry))))

(defn- each-once?
  [xs]
  (= (count xs) (count (set xs))))

(defn- of-kind
  [k act]
  (keep #(get % k) (:facts act)))

(defn- value-fits?
  [shape v]
  (= :ok (first (conform shapes shape v {}))))

(def ^:private rule-checks
  "The code of each rule of `rules`. Each takes an act in its one form, which
  has the shape."
  {:place-in-its-lane
   (fn [act] (or (contains? #{:part :fixed-path} (first (:place act)))
                 (= ids/base-lane (:lane act))))

   :stands-on-names-each-once (fn [act] (each-once? (:stands-on act)))
   :ends-names-each-once      (fn [act] (each-once? (:ends act)))

   ;; An act starts something or ends something: one that only takes away
   ;; starts nothing.
   :does-something
   (fn [act] (or (seq (:facts act)) (seq (:ends act))))

   ;; A nil `:v` is no value, though it is there (`:nil-kept`).
   :each-row-says-a-state
   (fn [act] (every? (fn [r] (or (some? (:v r)) (contains? r :is))) (filter row? (:facts act))))

   :each-row-says-one-state
   (fn [act] (not-any? (fn [r] (and (contains? r :v) (contains? r :is))) (filter row? (:facts act))))

   ;; One cell, one row, in one act.
   :one-row-for-a-cell
   (fn [act] (each-once? (map (juxt :e :k) (filter row? (:facts act)))))

   ;; An act's own items have ids that its sender knows before she sends
   ;; (`R4/shapes.md` §4), so a row of hers could name one; it replaces
   ;; nothing that stood before the act.
   :no-row-replaces-its-own-act
   (fn [act]
     (let [replaced (keep :replaces (filter row? (:facts act)))]
       (or (empty? replaced)
           (let [own (set (ids/item-ids (ids/act-id (:who act) (:lane act) (:pick act)) (count (:facts act))))]
             (not-any? own replaced)))))

   :each-setting-fits-its-name
   (fn [act] (every? (fn [{:keys [name value]}] (value-fits? (get setting-values name) value))
                     (of-kind :softland.store/setting act)))

   :each-piece-fits-its-name
   (fn [act] (every? (fn [{:keys [piece value]}] (value-fits? (get piece-values piece) value))
                     (of-kind :softland.store/piece act)))})

(defn old-list?
  "True for a thing in the list of fields that carried the number 1 before
  it was made again (`old-list`): its version is 1, each of its fields is
  one of the old six, and it carries none that only the new list has. It
  looks up no key that is no keyword. It never throws."
  [x]
  (try
    (boolean
     (and (plain-map? x)
          (every? #(and (keyword? %) (contains? old-list %)) (keys x))
          (not-any? #(contains? x %) only-in-the-new-list)
          (= version (get x :version))))
    (catch Throwable _ false)))

(defn rules-fault
  "The reason of the first rule of `rules` that an act in its one form
  breaks, or nil. It reads the act's own parts alone, so the door's
  declaration holds an arrived thing to the same rules. What must hold: the
  act has the shape."
  [act]
  (some (fn [[rule reason]] (when-not ((get rule-checks rule) act) reason)) rules))

(defn- parse*
  [x]
  (if (old-list? x)
    {:refuse :old-list-of-fields}
    (let [[verdict got] (conform shapes :act x {})]
      (if (= :no verdict)
        {:refuse (or got :malformed)}
        (if-let [reason (rules-fault got)]
          {:refuse reason}
          {:ok got})))))

(defn parse
  "The check of the form: {:ok act}, with the act in its one form, or
  {:refuse reason}, with one of `reasons`. It never throws, whatever x is:
  a throw in a gate would stop the worker (a finding of the rig on Rama).
  Each throw is `:malformed`.

  An act in the old list of fields is refused `:old-list-of-fields` before
  anything else is read but its version. Then the shape, then the rules.
  The first part or rule that is wrong, in the declared order, gives the
  reason. An act with a part that the form does not name is refused
  `:unknown-part` before any part is read, unless its version is another:
  then `:unknown-version`.

  The one form. Each part of the declaration is there: `:based-on` is `{}`
  and `:ends` is `[]` when she left them out. Each vector, map and set is
  plain, and each fixed-width integer is a long. A row holds `:v` or `:is`,
  and `:replaces` only when she gave one. An item holds its payload in its
  one form, each right of a permission true or false. To parse the :ok of
  a parse gives the same :ok.

  An act that carries its signature, an act-id or a stamp is refused
  `:unknown-part`: the first is beside the act, the rest are the door's.

  Limits. It reads no clock and no record. Of what the act stands on and
  ends it examines that each is an id, once; whether each is hers is the
  gate's. Of `:based-on` it examines its form, ids to whole numbers, and
  nothing more: what an id names, and whether the record holds it, is held
  against nothing (law 39). Facts that are a sequence with no end do not
  come back from it: the door's ceilings come first
  (`softland.store.door.ceilings`)."
  [x]
  (try (parse* x)
       (catch Throwable _ {:refuse :malformed})))

(defn- own-item-places
  "The id of each item of x's own, made from its `:who`, `:lane` and
  `:pick`, to its place in `:facts`; nil when those three make no act id or
  `:facts` is no list."
  [x]
  (let [facts (get x :facts)]
    (when (sequential? facts)
      (when-let [act-id (ids/act-id (get x :who) (get x :lane) (get x :pick))]
        (into {} (map-indexed (fn [i id] [id i])) (ids/item-ids act-id (count facts)))))))

(defn content
  "What an act does, in its one form: its version, its place, what it
  starts and what it ends (`content-parts`), as `parse` gives them, with
  each id of an item that the act itself starts written as its place in
  `:facts`, a whole number; nil when those four are no act's. A voice
  agrees to it, and a cover of one exact act names it (laws 29, 53).

  Why the place (sitting 3, line 4; B1 of `R4/night/act-door-review.md`).
  An item's id is made from the act's id, which is made from its sender,
  its lane and her pick (R2). A voice agrees to an act whoever sends it
  (law 53, Q13), and a refused act uses up its id, so a content that held
  those ids would fit one sender with one pick, and a refusal of that one
  act would end every voice given for it. So `content` reads `:who`,
  `:lane` and `:pick` only to know the ids of the act's own items, and
  holds none of the three: a proposer makes it with any sender, lane and
  pick in place of the ones that will send it, and gets the digest that the
  act will have whoever sends it. The act as she sends it keeps the ids
  (R2). The core names an own item by its place too (`Id.inAct`).

  Where the form marks a part `:names-an-item` (`shapes`), an own item's id
  is renamed: a seat, a permission's `:from`, a narrowing's `:of`, a
  voice's `:under`, a challenge's `:against`, a row's `:replaces`, a row's
  entity and key, the place, a cover and `:ends`. A number stands where the
  form takes only an id, so a content that names a place is never one that
  names an id. A pick is no item, and is kept as she wrote it. Inside a
  value nothing is renamed: the store reads nothing of a tool's value. It
  holds no rule that reads another part. It never throws."
  [x]
  (try
    (when (plain-map? x)
      (let [parts (into [:parts] (filter (fn [[part]] (some #{part} content-parts))) (rest (get shapes :act)))
            declared (assoc shapes ::content parts ::own-items (or (own-item-places x) {}))
            [verdict got] (conform declared ::content (select-keys x content-parts) {})]
        (when (= :ok verdict) got)))
    (catch Throwable _ nil)))

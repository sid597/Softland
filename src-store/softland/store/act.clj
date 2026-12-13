(ns softland.store.act
  "The act: its one form, declared as data in `shapes` and `rules`, and
  `parse`, the check of that form. Pure code.

  The form is the maker's act: what a maker gives, with plain values, before
  the door adds an act-id and a time. A gate accepts the whole act or
  refuses the whole act.

  The shape is code and not a fact in the store. Each shape that a tool
  gives enters the store as a fact, inside an act, so the shape of the act
  is the floor: it must hold when each fact is wrong. It is declared as data
  so that it can be read in one place, printed and shown.

  Who acts is a party, and a party's id says what it is: `:person.<id>`,
  `:agent.<id>`, `:run.<id>`, or `:system`. A run acts as itself: it is
  the act's who, and what it may do is what was given to it. A permission
  is held by a party or by everyone: `:anyone`, which is anyone at all,
  and `:anyone-signed-in`. Those two hold and never act: an act needs an
  author.

  An act names the permission that it acts under by that permission's id, a
  UUID that its giver made. It names none when it makes its lane, and when
  all it does is end permissions that its author holds. What a permission
  says is a fact's value, and the door's declaration holds its shape
  (`softland.store.door.declaration`, `:permission-value`)."
  (:import [clojure.lang BigInt]
           [java.math BigDecimal BigInteger]
           [java.util ArrayList]))

;; ------------------------------------------------- the words and the limits

(def version
  "The edition of the list of parts. This code knows this one version only."
  1)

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
  options set its stack: they ran whole to 759 and 2,218 collections."
  256)

;; ------------------------------------------------------- the declared shape

(def shapes
  "The shape of an act, and of each thing that an act holds. Plain data. A
  shape is a leaf that code checks (`leaves`), another name of this map, or
  a form that `conform` reads.

  The order of the parts is the order of the checks: when a thing has two
  faults, the part that is declared first gives the reason. Before any
  part is read, a thing that holds a part that the list does not name is
  refused `:unknown-part`; but the part marked `:edition`, which says which
  list of parts the thing was made by, is read before that word is said. A
  thing of another edition is then refused with the edition's reason: the
  list of another edition can name the part.

  An `:optional` part can be absent or nil; the one form then holds nil for
  it, or its `:default`. A part with no `:reason` is refused `:malformed`.
  The engine also knows `:never` in place of a shape, for a part that the
  thing does not carry at all, not even as nil, and `:left-out`, for an
  absent part that is absent from the one form too. No shape of this
  declaration uses those two."
  {:act
   [:parts
    [:version      [:enum version]                    {:reason :unknown-version :edition true}]
    [:who          :author-party                      {:reason :who-not-a-party}]
    [:lane        :id]
    [:permission   :uuid                              {:optional true :reason :permission-not-an-id}]
    [:based-on     [:map-of :fact-id :carried-stamp]  {:optional true :default {}}]
    [:facts        [:seq-of :fact]                    {:empty :empty-act}]]

   ;; A fact with no value is a retract. Its key is an id, as its entity
   ;; is: a keyword (`id-keyword?`), or a UUID, for a key that is a thing
   ;; of its maker's with a name of its own.
   :fact
   [:parts
    [:e        :id]
    [:k        :id]
    [:v        :value   {:optional true}]
    [:replaces :fact-id {:optional true}]]

   ;; [lane uuid]. The door makes it. The lane is there so that the act can
   ;; be routed and the door can find its answer on the lane's task. Which
   ;; depot a lane is on is the lane's to say, in a fact of its own
   ;; (`:softland.store/depot`), and no id holds it.
   :act-id
   [:tuple :id :uuid]

   ;; [act-id index]: one fact of one act.
   :fact-id
   [:tuple :act-id [:int {:min 0}]]

   ;; The stamp of a fact that the act is based on, as its maker saw it. A
   ;; label: no gate reads it, and the act's own stamp is not raised above
   ;; it (`softland.store.gate.stamp`). So it has no bound but its form.
   :carried-stamp
   [:int {:min 0}]})

(def ^:private nesting
  "For a named shape, how many times it can be around one place, the place's
  own counted. A name that is not here has the number 1, so no shape goes
  round. No shape of this declaration is inside itself."
  {})

(def rules
  "What a shape cannot say: a rule relates two places of the act. Each entry
  is a rule and its reason, in the order of the checks; `rule-checks` holds
  the code. The maker's act has none: the permission that it names is an id,
  and what that id holds is a gate's question."
  [])

;; ------------------------------------------ what the declaration says, as sets

(defn- parts-of
  [shape-name]
  (into #{} (map first) (rest (get shapes shape-name))))

(def act-parts
  "`parse` refuses a part that is not one of them: a tool adds facts, never
  a part."
  (parts-of :act))

(def fact-parts
  (parts-of :fact))

(def reasons
  "Every word with which `parse` refuses."
  (into #{:malformed :unknown-part :number-or-keyword-too-long}
        (concat (map second rules)
                (for [shape (vals shapes)
                      :when (= :parts (first shape))
                      [_ _ opts] (rest shape)
                      word (keep #(get opts %) [:reason :absent :empty])]
                  word))))

;; ---------------------------------------------------------------- the leaves

(def ^:private token-pattern
  "The name, and the namespace, of a keyword whose printed form reads back as
  the same keyword: letters, digits and a few signs. It takes no mark, so a
  keyword in a script that is written with marks, as Devanagari is, does not
  pass, though EDN's reader reads it back (src-store/README.md, 7 December
  2026, entry 2)."
  #"[\p{L}*+!_?$%&=<>.\-][\p{L}\p{N}*+!_?$%&=<>.\-'#]*")

(defn readable-keyword?
  "True for a keyword whose printed form reads back as the same keyword."
  [x]
  (boolean (and (keyword? x)
                (re-matches token-pattern (name x))
                (let [ns (namespace x)] (or (nil? ns) (re-matches token-pattern ns))))))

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
  (src-store/README.md, 7 December 2026). A keyword in a value is held to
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
  thirty times at most, and a number that ends in no zero once, by ten. A
  small number is the JDK's."
  ^BigDecimal [^BigDecimal x]
  (let [u (.unscaledValue x)]
    (if (< (.bitLength u) 256)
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
  run with no read. It never throws."
  [x]
  (cond
    (= :system x) :system
    (contains? everyone x) :everyone
    (and (id-keyword? x) (nil? (namespace x)))
    (when-let [[_ kind] (re-matches party-pattern (name x))]
      (keyword kind))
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

(def ^:private leaves
  "The shapes that code checks, by name: the only places where the check of
  a shape is code and not data. Each takes a thing and gives [:ok, its
  normal form], or nil when the thing does not fit."
  {:id    (fn [x] (when (or (id-keyword? x) (uuid? x)) [:ok x]))
   :uuid  (fn [x] (when (uuid? x) [:ok x]))
   :int   (fn [x] (when (int? x) [:ok (long x)]))
   :value (fn [x] (let [fault (value-fault x)]
                    (cond (nil? fault) [:ok (normal-value x)]
                          (not= :malformed fault) [:no fault])))
   :author-party (fn [x] (when (author-party? x) [:ok x]))
   :holder-party (fn [x] (when (holder-party? x) [:ok x]))
   :digest-hex (fn [x] (when (and (string? x) (re-matches #"[0-9a-f]{64}" x)) [:ok x]))})

;; ---------------------------------------------------------------- the engine

(declare conform)

(defn- conform-all
  [declared pairs seen]
  (reduce (fn [[_ out] [shape x]]
            (let [[verdict normal :as got] (conform declared shape x seen)]
              (if (= :ok verdict) [:ok (conj out normal)] (reduced got))))
          [:ok []]
          pairs))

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
                   (:left-out opts) [:ok out]
                   :else [:ok (assoc out part (:default opts))])

                 :else
                 (let [[verdict normal] (conform declared shape given seen)]
                   (cond
                     (= :no verdict) (reduced [:no (or normal reason)])
                     (and (:empty opts) (empty? normal)) (reduced [:no (:empty opts)])
                     :else [:ok (assoc out part normal)])))))
           [:ok {}]
           entries))]
    (cond
      (not (and (map? x) (not (record? x)))) [:no :malformed]

      ;; A key that is no keyword is no part, and is not looked up: the
      ;; lookup would hash it, and Clojure's hash of a decimal strips its
      ;; zeros with the JDK (`stripped`).
      (let [named (into #{} (map first) entries)]
        (not-every? #(and (keyword? %) (contains? named %)) (keys x)))
      (let [edition (in-order (filter (fn [[_ _ opts]] (:edition opts)) entries))]
        (if (= :no (first edition)) edition [:no :unknown-part]))

      :else (in-order entries))))

(defn- conform
  "The engine. `seen` is the count of each named shape that is around this
  place. The leaves and the nesting limits are this namespace's own,
  whatever map is given. The reason of a [:no reason] is nil when the shape
  names none; the part that holds the place then gives its own. A shape
  that the engine does not know fits nothing.

  It can throw, for a thing that throws when it is read. `parse` and
  `has-shape?` turn each throw into a refusal."
  [declared shape x seen]
  (if (keyword? shape)
    (if-let [leaf (get leaves shape)]
      (or (leaf x) [:no nil])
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
        (if (sequential? x)
          (conform-all declared (map (fn [v] [(first args) v]) x) seen)
          [:no nil])

        :set-of
        (let [[of opts] args
              most (:max opts)]
          (if (and (set? x) (or (nil? most) (<= (count x) most)))
            (let [[verdict normal :as got] (conform-all declared (map (fn [v] [of v]) x) seen)]
              (if (= :ok verdict) [:ok (into #{} normal)] got))
            [:no nil]))

        :map-of
        (let [[ks vs] args]
          (if (and (map? x) (not (record? x)))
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

        [:no nil]))))

(defn has-shape?
  "It never throws. For :act it examines the shape only, not the rules;
  `parse` examines both."
  [shape-name x]
  (try (= :ok (first (conform shapes shape-name x {})))
       (catch Throwable _ false)))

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

(def ^:private rule-checks
  "The code of each rule of `rules`. Each takes an act in its one form, which
  has the shape."
  {})

(defn- parse*
  [x]
  (let [[verdict got] (conform shapes :act x {})]
    (if (= :no verdict)
      {:refuse (or got :malformed)}
      (if-let [reason (some (fn [[rule reason]] (when-not ((get rule-checks rule) got) reason)) rules)]
        {:refuse reason}
        {:ok got}))))

(defn parse
  "The check of the form: {:ok act}, with the act in its one form, or
  {:refuse reason}, with one of `reasons`. It never throws, whatever x is:
  a throw in a gate would stop the worker (a finding of the rig on Rama).
  Each throw is `:malformed`.

  The shape first, then the rules. The first part or rule that is wrong, in
  the declared order, gives the reason. An act with a part that the form
  does not name is refused `:unknown-part` before any part is read, unless
  its version is another: then `:unknown-version`.

  The one form. Each part of the declaration is there. Each vector, map and
  set is plain, and each fixed-width integer is a long. A part that the act
  left out holds nil, or the default that the declaration gives. A fact
  that gave no `:v`, or a nil one, holds `:v nil` and is a retract. To parse
  the :ok of a parse gives the same :ok.

  An act that carries an act-id or a time is refused `:unknown-part`: those
  two are the door's.

  Limits. It reads no clock. Of the permission that the act names it
  examines that it is an id, and nothing of what that id holds.
  Facts that are a sequence with no end do not come back from it."
  [x]
  (try (parse* x)
       (catch Throwable _ {:refuse :malformed})))

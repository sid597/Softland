(ns softland.store.gate.allowed
  "Allowed, the third of the gate's verdict functions (`proofs/MACHINE.md`
  §5, §6): an act whose ids are live and whose sender has the standing can
  still be refused by a ceiling of the code, the lane being closed, a limit
  or a stored rule, and the making of a lane by the base's policy. Each
  reaches only some levels. Pure code; nothing here is wired into the
  module, and Live and Backed are not here.

  The forms are in memory and are not stored forms. A place is
  `:fixed-path`, `[:part p]`, or in the base `:the-policy` or
  `[:record person]`. An act is {:sender :place :based-on :starts [{:kind
  :slot :replaces :holds :names}] :ends [id]}: `:based-on` is once per act,
  a map from an id to a whole number (law 39, K348; edition 4's
  `Act.basedOn`); `:names` is the act a voice names. A rule is {:refuses? (fn [act rows])}, where `rows` is a
  function of no arguments; it refuses when it gives a truthy value. A row,
  as `rows` gives it, is {:id :slot :replaces}, in the line's order."
  (:require [softland.store.gate.kinds :as kinds]))

;; ------------------------------------------------------------- the inputs

(def ceilings
  "The code's ceilings on one act (law 49), which names no number. Copied on
  15 December 2026 from `softland.store.door.declaration/ceiling`, where
  each number has its grounds. `:facts` here bounds the items an act starts
  and the ids it ends together, `:based-on` the entries of the act's
  `:based-on` (one per act, a map from an id to a whole number; law 39, K348),
  `:value-bytes` the printed `:holds` of one start, and `:act-bytes` their
  sum. `:builds-on` and `:marked-keys` are kept as data and bound nothing:
  this act form has no field for them."
  {:facts       1024
   :based-on    4096
   :value-bytes 1048576
   :act-bytes   18874368
   :builds-on   1024
   :marked-keys 512})

(def defaults
  "The inputs that no law decides, each with its default. `:kind-of` gives
  the kind of an id the act ends."
  {:table               kinds/table
   :ceilings            ceilings
   ;; L23: what a closed lane takes so that removal by silence works. A
   ;; voice is not here: it is at level 0, under close (law 20, D4)
   :close-takes         #{:challenge :here :removal-by-silence
                          ;; law 20, `closedTakesTimerOn`: the owner act that
                          ;; only switches the silence timer on
                          :timer-on}
   ;; law 39: :latest, :not-replaced, :all-live, or :never (Core.lean's
   ;; fourth). A part's own value comes in `given`
   :stale               :latest
   ;; law 55: :anyone-signed-in or :holders-of-the-right
   :who-may-make-a-lane :anyone-signed-in
   :holds-the-right?    (constantly false)
   ;; laws 55, 59, 25: a sender that is not the lane's one owner makes it only
   ;; on a lend it holds in the base of a right to make lanes, at whose root
   ;; that owner stands: (fn [sender person]). With no such lend known, none
   :lent-the-right?     (constantly false)
   ;; law 16: whether a person has signed in, for the one owner of a new lane
   :signed-in?          (constantly true)
   ;; the party of a seat's person
   :person-of           (fn [n] (keyword (str "person." n)))
   :kind-of             (constantly nil)})

(defn inputs
  "Takes the inputs a caller gives. Gives them over the defaults, and
  throws when the table is refused (`softland.store.gate.kinds/checked`)."
  [m]
  (let [in (merge defaults m)]
    (kinds/checked (:table in))
    in))

;; ------------------------------------------------------------------ levels

(defn level
  "The level of an act: the highest level of what it starts and ends, 0 for
  an act that does neither (edition 4's `Act.level`). A voice is at its own
  level in the table, 0, whatever act it names: \"a closed lane takes any
  voice: a voice by itself changes nothing, and the act it is for is what is
  judged when it lands\" (law 20, D4). The level of an end is the end level
  of the kind it ends. A kind the table does not hold starts at 3 and ends
  at 0, as in Core.lean; Live refuses an end of an id it does not know.
  `given` is read for nothing; the arity is kept for callers."
  ([in act] (level in {} act))
  ([{:keys [table kind-of]} _given act]
   (reduce max 0
           (concat
            (for [st (:starts act)] (get-in table [(:kind st) :level] 3))
            (for [id (:ends act)] (get-in table [(kind-of id) :end-level] 0))))))

(defn only-takes-away?
  "An act that starts nothing and ends ids, at level 0 (law 19)."
  [in act]
  (and (empty? (:starts act)) (boolean (seq (:ends act))) (zero? (level in act))))

(defn part? [place] (and (vector? place) (= :part (first place))))

;; ---------------------------------------------------------------- ceilings

(defn- text-bytes [x] (alength (.getBytes (pr-str x) "UTF-8")))

(defn over-a-ceiling
  "Takes the ceilings and the act, and reads nothing else (L21). Gives the
  name of the first ceiling the act is over, or nil. Counts come before
  bytes, and a count is bounded, so that refusing a large act costs little."
  [ceilings act]
  (let [starts (:starts act)
        items (+ (bounded-count (inc (:facts ceilings)) starts)
                 (bounded-count (inc (:facts ceilings)) (:ends act)))]
    (cond
      (< (:facts ceilings) items) :facts
      (< (:based-on ceilings) (bounded-count (inc (:based-on ceilings)) (:based-on act))) :based-on
      :else (loop [sts (seq starts) total 0]
              (when sts
                (let [n (text-bytes (:holds (first sts)))
                      total (+ total n)]
                  (cond (< (:value-bytes ceilings) n) :value-bytes
                        (< (:act-bytes ceilings) total) :act-bytes
                        :else (recur (next sts) total))))))))

;; --------------------------------------------------------------- refusers

(defn code-objects
  "The code's ceilings, at every level, with nothing read but the act."
  [in _given act]
  (when-let [c (over-a-ceiling (:ceilings in) act)] {:over c}))

(defn seat-persons
  "The persons of the seats of each owner state the act starts, as parties.
  An owner state is {:seats :T}, or that map wrapped as `[:owners os]`; a
  seat is a party, or a seat record {:id :person :weight} whose person
  `:person-of` makes a party."
  [in act]
  (for [st (:starts act)
        :when (= :owner-state (:kind st))
        :let [h (:holds st)
              os (if (and (vector? h) (= :owners (first h))) (second h) h)]
        :when (map? os)
        s (:seats os)]
    (if (map? s) ((:person-of in) (:person s)) s)))

(defn policy-objects
  "The base's policy judges the making of a lane, and nothing else on a
  fixed path (laws 19, 55). The lane is born with one owner: its maker, or
  the person whose agent made it (`:root` of `given`, the base's record, law
  60). An agent stands in its draft on its lend in the base (law 55), and
  only borrows (law 25), so it makes a lane for her only on a lend it holds
  of a right to make lanes with her at the root (`:lent-the-right?`, laws 55,
  59), whatever the base's policy says of persons. The owner has signed in
  (law 16); where the base's owners narrowed the making, she holds the right.
  An act that starts no owner state is judged on `:root`, or the sender."
  [in given act]
  (when (some #(= :lane (:kind %)) (:starts act))
    (let [sender (:sender act)
          root (get given :root sender)
          seats (seat-persons in act)
          maker? (fn [p] (or (= p sender)
                             (and (= p root) (boolean ((:lent-the-right? in) sender p)))))]
      (or (some (fn [p]
                  (cond
                    (not (maker? p)) {:one-owner p :not-the-maker true}
                    (not ((:signed-in? in) p)) {:one-owner p :signed-in false}))
                seats)
          (some (fn [p]
                  (when (and (= :holders-of-the-right (:who-may-make-a-lane in))
                             (not ((:holds-the-right? in) p)))
                    {:who-may-make-a-lane :holders-of-the-right}))
                (or (seq seats) [root]))))))

(defn close-word
  "Which of the things a closed lane may take the act is, or nil (law 20,
  L23). Whether an owner act rests on silence is known only in Backed, so it
  comes in `given` as `:rests-on-silence?`, and whether it only switches the
  silence timer on as `:timer-on?`. A voice is no word here: it is at level
  0, which close does not reach (law 20, D4)."
  [_in given act]
  (let [sts (:starts act)
        only (fn [k] (and (seq sts) (empty? (:ends act)) (every? #(= k (:kind %)) sts)))]
    (cond
      (:rests-on-silence? given) :removal-by-silence
      (:timer-on? given) :timer-on
      (only :challenge) :challenge
      (only :here) :here)))

(defn close-objects
  "Close reaches levels 1 to 3, and lets through what `:close-takes`
  names."
  [in given act]
  (when (and (false? (get given :open? true))
             (<= 1 (:level given))
             (not (contains? (:close-takes in) (close-word in given act))))
    {:closed true}))

(defn limit-in-force
  "The lower of the lane's limit and the base's cap (law 50). A setting
  above the cap is kept; it is only not in force."
  [limit cap]
  (if (and limit cap) (min limit cap) (or limit cap)))

(defn limit-objects
  "Limits reach levels 2 and 3, in a part: ordinary writes and the giving
  of permissions (law 19). A limit counts items, the finest grain (laws 43,
  44, 50; the code's default until what a limit counts is the lane's, as
  data). `:count` is what the party the act is counted to (`count-root`,
  law 43) holds now in the part (`count-for`): a person herself; an agent,
  the person whose agent it is by the base's record, not the root of a lend
  it uses (law 60; K176, K255); a run or a stored reaction, the person at
  the root of its lend; releases count (K273). The act is refused when that
  count and the items the act itself starts of a kind the table counts
  (`:counted`: rows, gives, lends, releases; law 19, K340, edition 4's
  `Kind.counted` in `refuser`) are over the limit in force. A hold, a
  narrowing or a control the act starts is not counted."
  [in given act]
  (let [n (limit-in-force (:limit given) (:cap given))
        had (get given :count 0)
        starting (count (filter #(true? (get-in (:table in) [(:kind %) :counted]))
                                (:starts act)))]
    (when (and (<= 2 (:level given)) (part? (:place act))
               n (< n (+ had starting)))
      {:limit n :count had :starting starting})))

(defn count-root
  "The party an act is counted to (law 43; Core.lean's `actRoot`, C12):
  \"For an agent she is the person whose agent it is (law 60), not the person
  at the root of a lend it uses; for a run or a stored reaction, the person at
  the root of its lend.\" Takes the sender, `:person?` and `:agent?` of a
  party, `:person-of` (an agent's person by the base's record, or nil) and
  `:lend-root` (the holder at the root of the first right the act stands on
  that the sender holds, or nil). A sender with neither is counted to itself."
  [sender {:keys [person? agent? person-of lend-root]}]
  (cond (person? sender) sender
        (agent? sender) (or (person-of sender) sender)
        :else (or lend-root sender)))

(declare live-rows)

(defn- live-row-ids
  "The ids of the live rows of each cell of `rows`, a cell being a place
  and a slot (`live-rows`)."
  [rows]
  (set (for [[_ cell] (group-by (juxt :place :slot) rows)
             r (live-rows cell)]
         (:id r))))

(defn count-for
  "Takes the items started on a line in its order, one entry for each item
  (an act that starts three items gives three), each with `:root`, `:place`
  and `:kind`, and for a row its `:id`, `:slot` and `:replaces`; `stands?`,
  whether an item of another kind stands now (not ended, its chain live:
  Live's to know, so it is given); a person and a place. Gives how many
  items that person, at the root, holds there now whose kind the table
  counts (`:counted`: rows, gives, lends and releases, law 19; Core.lean's
  `Kind.counted`), whatever the level of the act that started them, as
  edition 4's `countFor` with `countHeld` (law 51, \"the code holds no
  lifetime total for a lane\"; K334, D11). A row counts while it is a live
  row of its cell (`live-rows`): without `:replaces` both writes are kept
  (law 39), so another's write into the cell does not move her count (laws
  36, 43). Any other counted item counts while it stands, so its end frees
  room. With no `stands?`, every one stands. An entry that names no `:kind`
  (the older form) is counted when its `:level` is 2 or 3."
  ([started root place] (count-for started (constantly true) root place))
  ([started stands? root place]
   (let [live (live-row-ids (filter #(= :row (:kind %)) started))]
     (count (filter #(and (= root (:root %)) (= place (:place %))
                          (if-let [k (:kind %)]
                            (and (true? (get-in kinds/table [k :counted]))
                                 (if (= :row k) (contains? live (:id %)) (boolean (stands? %))))
                            (<= 2 (get % :level 0))))
                    started)))))

(defn- reads-outside []
  (throw (ex-info "a rule read its part outside what the sender may see"
                  {::reads-outside true})))

(defn rows-for
  "The rows a part's rule is given: the part's rows when the sender may see
  it; otherwise a function that refuses the act when it is called (law 13)."
  [given]
  (if (:may-see? given) (get given :rows (constantly [])) reads-outside))

(defn objects?
  "Runs one rule. It can only refuse: a truthy answer, a read outside what
  the sender may see, or a throw refuses."
  [rule act rows]
  (try (boolean ((:refuses? rule) act rows))
       (catch Throwable _ true)))

(defn live-rows
  "The rows of a cell since its last replacing write, that write among them
  (§7)."
  [cell]
  (let [rv (reverse cell)]
    (concat (reverse (take-while (comp nil? :replaces) rv))
            (take 1 (drop-while (comp nil? :replaces) rv)))))

(defn stale?
  "Whether a write that names the row `x` of its cell is stale under the
  meaning `m` (law 39; Core.lean, `staleUnder`)."
  [m cell x]
  (case m
    :latest (not= x (:id (last cell)))
    :not-replaced (boolean (some #(= x (:replaces %)) cell))
    :all-live (not= [x] (map :id (live-rows cell)))
    :never false))

(defn stale-rule
  "The rule of a part on a write with `:replaces`, for the meaning `m`. It
  reads the part on every such write and only there, whatever `m` and
  whatever the cell holds, so a sender who may not see the part is refused
  on it: `:replaces` needs see (law 39, K282)."
  [m]
  {:refuses? (fn [act rows]
               (some (fn [st]
                       (when-let [x (and (= :row (:kind st)) (:replaces st))]
                         (let [cell (filterv #(= (:slot st) (:slot %)) (rows))]
                           (stale? m cell x))))
                     (:starts act)))})

(defn part-rules
  "The part's stored rules, and the code's rule on a stale write for the
  part's meaning of stale. The code holds that rule only until stored rules
  run (law 39)."
  [in given]
  (conj (vec (:rules given)) (stale-rule (get given :stale (:stale in)))))

(defn rule-objects
  "Rules reach level 3: an ordinary write of a row into its own part. The
  part's rules run on what the sender may see; a global rule is given the
  act alone (laws 9, 13)."
  [in given act]
  (when (and (<= 3 (:level given)) (part? (:place act))
             (some #(= :row (:kind %)) (:starts act)))
    (cond
      (some #(objects? % act (rows-for given)) (part-rules in given)) {:rule :the-part's}
      (some #(objects? % act nil) (:global given)) {:rule :global})))

(def steps
  "The refusers in the order they are asked. The ceilings come first."
  [[:code code-objects]
   [:policy policy-objects]
   [:close close-objects]
   [:limit limit-objects]
   [:rule rule-objects]])

(defn refuser-by
  "The first of `steps` that objects, as {:refused-by :why}, or nil."
  [steps in given act]
  (some (fn [[who f]] (when-let [why (f in given act)] {:refused-by who :why why})) steps))

(defn refuser
  "Takes the inputs (`inputs`), what the gate gives beside the act, and the
  act. `given` is {:level :open? :limit :cap :count :rules :global :rows
  :may-see?} and, where they apply, :root, :stale, :rests-on-silence? and
  :silent-shape?. Gives the first refuser that objects, or nil."
  [in given act]
  (refuser-by steps in given act))

(defn allowed?
  "No refuser that reaches the act's level objects."
  [in given act]
  (nil? (refuser in given act)))

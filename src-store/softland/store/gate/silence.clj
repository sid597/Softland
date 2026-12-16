(ns softland.store.gate.silence
  "Removal by silence (law 21): who may challenge, what answers a
  challenge, when an owner's time has run out, and what a removal by
  silence may change and how many voices it needs. Pure code over the
  in-memory forms of `softland.store.gate.voices`, which judges with it. It
  reads no clock: now is the judging point that the caller gives.

  The number of voices a removal needs is written twice: as the sets that
  won and lie inside those who remain, with all who remain added
  (`silence-wins?`, which the gate uses, for any way of counting voices),
  and as law 21's lower of T and the weight of those who remain
  (`law-21-wins?`, for weights). The proof checks that they pass the same
  acts."
  (:require [clojure.set :as set]))

(defn weight-of
  "The weight of the ownerships in `ownerships`, read from `seats`. Each
  member of `ownerships` counts once for each time it is there, so a set
  counts each owner once. An ownership with no seat weighs nothing."
  [seats ownerships]
  (let [weight (into {} (map (juxt :ownership :weight)) seats)]
    (reduce + 0 (keep weight ownerships))))

(defn ownerships
  "The ownership ids of an owner state's seats, as a set."
  [holds]
  (into #{} (map :ownership) (:seats holds)))

(defn seat
  "The seat of `ownership` in an owner state, or nil."
  [holds ownership]
  (some #(when (= ownership (:ownership %)) %) (:seats holds)))

(defn seat-of-person
  "The seat that `party` holds in an owner state, or nil. A person holds one
  ownership in a lane at a time (law 18), so this is her only one."
  [holds party]
  (some #(when (= party (:person %)) %) (:seats holds)))

(defn stands-on-her-ownership?
  "Whether `act` stands on an ownership of its sender's own: an id it names
  in `:stands` is the ownership of a seat of the owner state `holds` whose
  person sent it. Her standing is read only from the ids the act names (law
  59), not from her seat: a seat of hers that the act does not name stands
  for nothing. An ownership is no item of its own here; it is live while
  the current owner state seats it, so `holds` is the current one."
  [holds act]
  (boolean (some #(= (:sender act) (:person (seat holds %))) (:stands act))))

;; ---------------------------------------------------------- the challenge

(defn- the-start [act] (first (:starts act)))

(def challenge-checks
  "The checks of a challenge (law 21), each with the word of its refusal,
  over the context that `softland.store.gate.voices/judge` makes. Any one
  owner may challenge another, and nobody else may: the challenge stands on
  her ownership (`stands-on-her-ownership?`). A challenge against an
  owner already challenged is taken and changes nothing: `timed-out?` reads
  every open challenge, so the first one keeps her clock."
  [[:not-an-owner
    (fn [{:keys [act holds]}] (stands-on-her-ownership? holds act))]
   [:not-her-challenge
    (fn [{:keys [act]}] (= (:sender act) (:holder (the-start act))))]
   [:not-another-owner
    (fn [{:keys [act holds]}]
      (let [target (seat holds (get-in (the-start act) [:holds :against]))]
        (and (some? target) (not= (:sender act) (:person target)))))]])

(def here-checks
  "The checks of an \"I am here\" (law 21): she sends it for herself while
  she is an owner, standing on her ownership (`stands-on-her-ownership?`),
  whether the timer is on or off. Nothing else refuses it
  but the checks every act on the fixed path has."
  [[:not-an-owner
    (fn [{:keys [act holds]}] (stands-on-her-ownership? holds act))]
   [:not-her-mark
    (fn [{:keys [act]}] (= (:sender act) (:holder (the-start act))))]])

;; ------------------------------------------------------------- answering

(defn answers?
  "Whether a taken item answers a challenge against `person`, by the input
  `:answers`: `:any-taken-act-on-the-fixed-path` (the default, law 21 at
  its fourth pass: any taken act of hers on the fixed path stops the clock)
  takes any item of hers on the fixed path, her own challenge of another
  among them; `:here-or-voice` takes only an \"I am here\" of hers or a voice
  of hers.

  An answer counts once it is taken: `started` keeps an item after it is
  ended, and this reads `started` only, so taking a voice back later does
  not open the challenge again.

  Limit: an owner act or a close that she sends starts no item that she
  holds, so under the second value neither is counted (a missing shape:
  the judge's form keeps no sender for them)."
  [opts person item]
  (and (= person (:holder item))
       (case (:answers opts)
         :here-or-voice (contains? #{:here :voice} (:kind item))
         :any-taken-act-on-the-fixed-path (= :fixed-path (:place item)))))

(defn open-challenges
  "The challenges in `started` against `ownership`, held by `person`, that
  no later item of hers answers, in the order they were taken."
  [opts started ownership person]
  (let [items (vec started)]
    (for [i (range (count items))
          :let [c (items i)]
          :when (and (= :challenge (:kind c))
                     (= ownership (get-in c [:holds :against])))
          :when (not-any? #(answers? opts person %) (subvec items (inc i)))]
      c)))

(defn timed-out?
  "Whether the time of the owner of `ownership` has run out at `now`: the
  timer of `holds` is on, and a challenge against her has been open for at
  least its set time and the input `:margin` (0 by default: the law as
  written). A challenge starts at the point it was judged at, the later of
  the fixed path's clock and its own door time."
  [opts started holds ownership now]
  (let [timer (:timer holds)
        person (:person (seat holds ownership))]
    (boolean
     (and timer person
          (some #(<= (+ (get-in % [:judged-at :time]) (:set-time timer) (:margin opts 0))
                     (:time now))
                (open-challenges opts started ownership person))))))

;; --------------------------------------------------------------- removal

(defn lower-number
  "Law 21's number for a removal of `removed`: the lower of T and the weight
  of the owners who remain."
  [holds removed]
  (let [remaining (remove #(contains? removed (:ownership %)) (:seats holds))]
    (min (:T holds) (weight-of remaining (map :ownership remaining)))))

(defn after-removal
  "The owner state that a removal by silence of `removed` leaves: their seats
  go, T becomes the lower number, and nothing else changes."
  [holds removed]
  (-> holds
      (update :seats (fn [seats] (filterv #(not (contains? removed (:ownership %))) seats)))
      (assoc :T (lower-number holds removed))))

(def removal-rules
  "What a removal by silence may change (law 21), each as a test of the
  state before, the state proposed and the ownerships it ends."
  [[:removes-someone (fn [_ _ removed] (boolean (seq removed)))]
   [:removes-only-owners (fn [holds _ removed] (set/subset? removed (ownerships holds)))]
   [:keeps-every-other-seat-as-it-was
    (fn [holds holds' removed]
      (let [kept (:seats (after-removal holds removed))]
        (and (= (count kept) (count (:seats holds')))
             (= (set kept) (set (:seats holds'))))))]
   [:sets-T-to-the-lower-number
    (fn [holds holds' removed] (= (:T holds') (lower-number holds removed)))]
   [:changes-no-setting
    (fn [holds holds' _] (= (dissoc holds' :seats :T) (dissoc holds :seats :T)))]])

(defn removal-shape?
  "Whether an owner act from `holds` to `holds'` that ends `removed` has the
  shape of a removal by silence. Whether their time has run out is known
  only at the judging point: `removal-by-silence?`."
  [holds holds' removed]
  (every? (fn [[_ holds?]] (holds? holds holds' removed)) removal-rules))

(defn removal-by-silence?
  "Whether the owner act is a removal by silence at `now`: it has the shape,
  and it removes only owners whose time has run out."
  [opts started holds holds' removed now]
  (and (removal-shape? holds holds' removed)
       (every? #(timed-out? opts started holds % now) removed)))

(defn silence-wins?
  "The voices a removal by silence needs, for any way of counting voices
  (`wins?`, of an owner state and a set of ownerships): the voters inside
  those who remain win in the state before, or they are all who remain."
  [wins? holds removed voters]
  (let [remaining (set/difference (ownerships holds) removed)
        voters (set voters)]
    (or (boolean (wins? holds (set/intersection voters remaining)))
        (set/subset? remaining voters))))

(defn law-21-wins?
  "Law 21's own rule, for weights: the weight of the voters who remain
  reaches the lower of T and the weight of those who remain."
  [holds removed voters]
  (<= (lower-number holds removed)
      (weight-of (:seats (after-removal holds removed)) (set voters))))

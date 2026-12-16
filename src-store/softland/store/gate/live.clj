(ns softland.store.gate.live
  "Live, the first of the gate's three verdict functions (`MACHINE.md` §5):
  every id the act touches is at the stage the act needs. It reads the act,
  started and ended, and nothing else of the line. Pure code.")

(defn item-of [line id]
  (some #(when (= id (:id %)) %) (:started line)))

(defn started-and-not-ended?
  "The default of `:stands?`. Whether an id stands up its chain of lends is
  not asked here."
  [line id]
  (and (some? (item-of line id)) (not (contains? (:ended line) id))))

(defn latest-of-slot?
  "A slot holds one value at a time: its latest item (`MACHINE.md` §7). A slot
  is a kind, a place and the item's `:slot`."
  [line item]
  (= (:id item)
     (:id (last (filter #(and (= (:kind item) (:kind %))
                              (= (:place item) (:place %))
                              (= (:slot item) (:slot %)))
                        (:started line))))))

(defn starts-new?
  "Each id the act starts is new in the line, and the act starts no id twice."
  [line act]
  (let [ids (map :id (:starts act))]
    (and (every? #(nil? (item-of line %)) ids)
         (= (count ids) (count (set ids))))))

(defn ends-live?
  "Each id the act ends by name is started and not ended."
  [line act]
  (every? #(started-and-not-ended? line %) (:ends act)))

(def stood-on-by-anyone
  "The default of `:anyones-kinds`: the kinds an act stands on whoever holds them (law 59, the core's C4): an
  owner state and a voice. `:ownerstate` is the machine table's name of the
  owner state, `:owner-state` this code's own."
  #{:owner-state :ownerstate :voice})

(def everyone
  "The party that is everyone (law 24, edition 4's D6): an item it holds, a
  give to everyone, is stood on by any sender (the machine's `liveWith`)."
  :everyone)

(defn stood-on-live?
  "Each id the act stands on stands, and is not a row: an act stands on a
  right, a hand, a voice, an ownership or the owner state, never on a row
  (law 59). One that sits in a slot is the latest of its slot. An item of
  the line it stands on is the sender's, an owner state or a voice apart
  (law 59: an act that names a right she does not hold is refused as one
  that names an item that is not there). An id of `outside`, which the line
  has not started, is one of the base that the sender stands on in a draft
  (law 55): the base's record answers for it, not the line."
  [line act stands? outside anyones]
  (every? (fn [id]
            (or (and (contains? outside id) (nil? (item-of line id)))
                (and (stands? line id)
                     (let [it (item-of line id)]
                       (and (not= :row (:kind it))
                            (or (nil? (:slot it)) (latest-of-slot? line it))
                            (or (= (:sender act) (:holder it))
                                (= everyone (:holder it))
                                (contains? anyones (:kind it))))))))
          (:stands-on act)))

(defn named-latest?
  "A start that names the item it replaces names an item of its own slot.
  Where the kind must name it (an owner state), that item is still the latest
  of the slot. Where naming is optional (a row, law 39), whether a named row
  that is no longer the latest makes the write stale is a rule of its part,
  which the refusers ask; Live asks it only when `stale-in-live?`."
  [line act kinds stale-in-live?]
  (every? (fn [{:keys [replaces kind slot]}]
            (or (nil? replaces)
                (let [it (item-of line replaces)]
                  (and (some? it)
                       (some? slot)
                       (= kind (:kind it)) (= (:place act) (:place it)) (= slot (:slot it))
                       (or (and (= :may (get-in kinds [kind :naming])) (not stale-in-live?))
                           (latest-of-slot? line it))))))
          (:starts act)))

(defn live
  "`:taken` or `[:refused :live]`. `:outside-ids` is the set of ids of the
  base the sender stands on in a draft (law 55), as the frame reads them
  (its input `:outside`) at the act's judging point; with none, Live is the
  machine's `Live`."
  [line act {:keys [stands? kinds stale-in-live? outside-ids anyones-kinds]
             :or {stands? started-and-not-ended? stale-in-live? false
                  outside-ids #{} anyones-kinds stood-on-by-anyone}}]
  (if (and (starts-new? line act)
           (ends-live? line act)
           (stood-on-live? line act stands? (set outside-ids) anyones-kinds)
           (named-latest? line act kinds stale-in-live?))
    :taken
    [:refused :live]))

(ns softland.store.door.pacing
  "The door's pacing of one person, as a pure function (laws 55, 58). Pure
  code. Whoever paces at the door counts what she has sent in its own
  window and asks `room?`; the runtime's own pacing, and where its counts
  are kept, are outside this namespace, and the door does not call it.

  Two kinds have a number of their own in the window, which her other acts
  do not use up: an act that only takes away (law 19: it starts nothing and
  ends what it names) and an \"I am here\" (law 21). So a flood of her other
  acts never stops her from ending a permission, revoking a key or
  answering a challenge (law 58). A thing is of one of the two only when it
  is small and holds nothing else: it is an act of the form, it carries no
  `:based-on`, an \"I am here\" says nothing but that, her signature beside
  it is of its form, and its bytes are `free-bytes` at most. Any other thing
  that looks like one is paced as any act, so the two numbers are no way
  around the others (B6 of `R4/night/act-door-review.md`). The number of
  its own is room, not a ceiling: when it is used up, a thing of either
  kind is paced as any act (RA2, Break 3). And the making of lanes is paced
  by its own number, the base's policy's `:pace-of-making-lanes` (law 55),
  since no count of lanes per person is part of a verdict (law 3)."
  (:require [softland.store.act :as act]
            [softland.store.door.ceilings :as ceilings]
            [softland.store.door.declaration :as declaration]))

(def free-pace
  "How many of each of the two kinds have room in the window whatever her
  other acts have used, when the pace that the caller gives leaves the kind
  out: 64 each. A default of code (A2, N6; Sid said yes on 16 December
  2026, R5/A2-read.md question 3); a pace that names the kind gives its own
  number. At `free-bytes` each, the two let one person write 1 MiB in a
  window beyond what the pace of her other acts lets her."
  {:takes-away 64
   :i-am-here  64})

(def free-bytes
  "The most bytes of a thing of either kind, as the ceilings count them
  (`softland.store.door.ceilings/small?`): 8,192. An act that takes away
  with her signature beside it, and some 170 ids in `:ends` and
  `:stands-on` together, fits. A taking away that ends more is paced as any
  act, and can be sent as several. A session's number (A2, N6); Sid said
  yes on 16 December 2026 (R5/A2-read.md question 3)."
  8192)

(defn- of-its-kind?
  "True when the thing is small and an act of the form with nothing else:
  her signature beside it is hers, not the act's, so the act's form is read
  without it, and the signature, when it is there, to its own form, the id
  of a key and the bytes as hex (`softland.store.door.declaration/shapes`)."
  [thing]
  (and (ceilings/small? thing free-bytes)
       (empty? (get thing :based-on))
       (or (nil? (get thing :signature))
           (= :ok (first (act/as-shape declaration/shapes :signature (get thing :signature)))))
       (contains? (act/parse (dissoc thing :signature)) :ok)))

(defn kind-of-act
  "What the pacing tells apart: `:takes-away`, an act that starts nothing
  and ends something; `:i-am-here`, an act whose one start is an \"I am
  here\" that says nothing else, `{}`, and that ends nothing; each of these
  only when it is small and holds nothing else (`of-its-kind?`).
  `:makes-a-lane`, an act that starts a lane's open; or `:other`. It never
  throws: a thing whose parts are not lists is `:other`."
  [act]
  (try
    (let [facts (:facts act)
          ends (:ends act)]
      (cond
        (not (and (sequential? facts) (or (nil? ends) (sequential? ends)))) :other
        (and (empty? facts) (seq ends))
        (if (of-its-kind? act) :takes-away :other)
        (and (empty? ends) (= [{:softland.store/i-am-here {}}] (vec (take 2 facts))))
        (if (of-its-kind? act) :i-am-here :other)
        (some #(and (map? %) (= 1 (count %)) (contains? % :softland.store/open)) facts) :makes-a-lane
        :else :other))
    (catch Throwable _ :other)))

(def ^:private counted
  "The four counts of `sent` and the four numbers of `pace`."
  [:acts :lanes-made :takes-away :i-am-here])

(defn- readable?
  "True for a map in which each of the four that is there is a whole number
  of fixed width not below zero: a long, an int, a short or a byte."
  [m]
  (and (map? m)
       (every? (fn [k] (or (not (contains? m k))
                           (let [v (get m k)] (and (int? v) (<= 0 (long v))))))
               counted)))

(defn room-under
  "The counts that this act takes up when she sends it, at this pace, or nil
  when she has no room: the caller adds one to each. `sent` is what she has
  sent in the caller's window, each act under the count it took up:
  `{:acts n :lanes-made m :takes-away t :i-am-here h}`. `pace` is what the
  window allows: `{:acts a :lanes-made l :takes-away T :i-am-here H}`, `l`
  from the base's policy (`:pace-of-making-lanes`). Either of the two kinds
  left out of the pace is `free-pace`'s.

  An act that only takes away, and an \"I am here\", have room under their
  own number, `[:takes-away]` or `[:i-am-here]`, at any pace of her other
  acts; when it is used up, under `:acts`, as any act, `[:acts]` (RA2,
  Break 3). A making act needs room under `:acts` and `:lanes-made`, and
  takes up both; any other act under `:acts`.

  Read, or no room. A pace or a sent that is no map, or that holds one of
  the four that is no whole number of fixed width not below zero (`64.0`,
  `64N`, a text, nil), gives no room; so does a count or a number that the
  test reads and that is not there. A pace that bounds nothing gives a
  number that bounds nothing, as `Long/MAX_VALUE`. It never throws."
  [act sent pace]
  (try
    (when (and (readable? sent) (readable? pace))
      (let [under? (fn [k most]
                     (let [n (get sent k)]
                       (and (some? n) (some? most) (< (long n) (long most)))))
            kind (kind-of-act act)]
        (case kind
          (:takes-away :i-am-here) (cond
                                     (under? kind (get pace kind (get free-pace kind))) [kind]
                                     (under? :acts (get pace :acts)) [:acts]
                                     :else nil)
          :makes-a-lane (when (and (under? :acts (get pace :acts)) (under? :lanes-made (get pace :lanes-made)))
                          [:acts :lanes-made])
          (when (under? :acts (get pace :acts)) [:acts]))))
    (catch Throwable _ nil)))

(defn room?
  "True when the person has room for this act, at this pace (`room-under`).
  It never throws."
  [act sent pace]
  (some? (room-under act sent pace)))

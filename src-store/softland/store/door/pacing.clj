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
  `:based-on`, an \"I am here\" says nothing but that, and its bytes are
  `free-bytes` at most. Any other thing that looks like one is paced as any
  act, so the two numbers are no way around the others (B6 of
  `R4/night/act-door-review.md`). And the making of lanes is paced by its
  own number, the base's policy's `:pace-of-making-lanes` (law 55), since
  no count of lanes per person is part of a verdict (law 3)."
  (:require [softland.store.act :as act]
            [softland.store.door.ceilings :as ceilings]))

(def free-pace
  "How many of each of the two kinds she may send in the window, when the
  pace that the caller gives leaves the kind out: 64 each. A default of
  code, a session's (A2, N6), Sid's to stop; a pace that names the kind
  gives its own number. At `free-bytes` each, the two let one person write
  1 MiB in a window at most, whatever she sends besides."
  {:takes-away 64
   :i-am-here  64})

(def free-bytes
  "The most bytes of a thing of either kind, as the ceilings count them
  (`softland.store.door.ceilings/small?`): 8,192. An act that takes away
  with her signature beside it, and some 170 ids in `:ends` and
  `:stands-on` together, fits. A taking away that ends more is paced as any
  act, and can be sent as several. A session's number (A2, N6), Sid's to
  stop."
  8192)

(defn- of-its-kind?
  "True when the thing is small and an act of the form with nothing else:
  her signature beside it is hers, not the act's, so the form is read
  without it."
  [thing]
  (and (ceilings/small? thing free-bytes)
       (empty? (get thing :based-on))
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

(defn room?
  "True when the person has room for this act, at this pace. `sent` is what
  she has sent in the caller's window, each act under its kind:
  `{:acts n :lanes-made m :takes-away t :i-am-here h}`. `pace` is what the
  window allows: `{:acts a :lanes-made l :takes-away T :i-am-here H}`, `l`
  from the base's policy (`:pace-of-making-lanes`). `:acts` or
  `:lanes-made` left out bounds nothing; either of the two kinds left out
  is `free-pace`'s.

  An act that only takes away, and an \"I am here\", need room under their
  own number, and under no other: a pace of zero for her acts leaves it. A
  making act needs room under `:acts` and `:lanes-made`; any other act
  under `:acts`. It never throws: when its counts cannot be read, there is
  no room."
  [act sent pace]
  (try
    (let [kind (kind-of-act act)
          under? (fn [k most]
                   (or (not (int? most))
                       (< (long (or (get sent k) 0)) (long most))))]
      (case kind
        (:takes-away :i-am-here) (under? kind (or (get pace kind) (get free-pace kind)))
        :makes-a-lane (and (under? :acts (get pace :acts)) (under? :lanes-made (get pace :lanes-made)))
        (under? :acts (get pace :acts))))
    (catch Throwable _ false)))

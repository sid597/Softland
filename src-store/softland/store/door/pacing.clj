(ns softland.store.door.pacing
  "The door's pacing of one person, as a pure function (laws 55, 58). Pure
  code. Whoever paces at the door counts what she has sent in its own
  window and asks `room?`; the runtime's own pacing, and where its counts
  are kept, are outside this namespace, and the door does not call it.

  Two things hold at every pace. An act that only takes away (law 19: it
  starts nothing and ends what it names) and an \"I am here\" (law 21) always
  have room: a flood of her other acts never stops her from ending a
  permission, revoking a key or answering a challenge (law 58). And the
  making of lanes is paced by its own number, the base's policy's
  `:pace-of-making-lanes` (law 55), since no count of lanes per person is
  part of a verdict (law 3).")

(defn kind-of-act
  "What the pacing tells apart: `:takes-away`, an act that starts nothing
  and ends something; `:i-am-here`, an act whose one start is an \"I am
  here\" and that ends nothing; `:makes-a-lane`, an act that starts a
  lane's open; or `:other`. It reads `:facts` and `:ends` and nothing else,
  and never throws: a thing whose parts are not lists is `:other`."
  [act]
  (try
    (let [facts (:facts act)
          ends (:ends act)
          starts (when (sequential? facts) (vec facts))]
      (cond
        (not (and (sequential? facts) (or (nil? ends) (sequential? ends)))) :other
        (and (empty? starts) (seq ends)) :takes-away
        (and (= 1 (count starts)) (empty? ends)
             (= [:softland.store/i-am-here] (keys (first starts)))) :i-am-here
        (some #(and (map? %) (= 1 (count %)) (contains? % :softland.store/open)) starts) :makes-a-lane
        :else :other))
    (catch Throwable _ :other)))

(defn room?
  "True when the person has room for this act, at this pace. `sent` is what
  she has sent in the caller's window: `{:acts n :lanes-made m}`. `pace` is
  what the window allows: `{:acts a :lanes-made l}`, `l` from the base's
  policy (`:pace-of-making-lanes`). A number left out bounds nothing.

  An act that only takes away and an \"I am here\" have room at every pace,
  a pace of zero too. A making act needs room under both numbers; any other
  act under `:acts`. It never throws."
  [act sent pace]
  (try
    (let [kind (kind-of-act act)
          under? (fn [k] (let [most (get pace k)]
                           (or (not (int? most))
                               (< (long (or (get sent k) 0)) (long most)))))]
      (case kind
        (:takes-away :i-am-here) true
        :makes-a-lane (and (under? :acts) (under? :lanes-made))
        (under? :acts)))
    (catch Throwable _ (contains? #{:takes-away :i-am-here} (kind-of-act act)))))

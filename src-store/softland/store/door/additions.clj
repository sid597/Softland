(ns softland.store.door.additions
  "What the door does to one thing before the depot, as a pure function of
  the thing and what the door is given: the ceilings, the act id, the five
  stamps, and law 54's digest (laws 5, 49, 54; Q8). Pure code. It reads no
  clock and no record: the door hands it the time, the sign-in outcome and
  the function that gives the base point.

  The door checks nothing of standing: an act from a sender who may not act
  is appended and refused by a gate (12 October, entry 7). Of the act's
  form it checks one part, `:based-on`, which no gate reads and a depot
  keeps for good: what it holds is ids to whole numbers, or nothing is
  appended (law 39; sitting 3, line 2). What else it checks is what its own
  stamps need and the code's ceilings (law 49), which come before anything
  else that reads the thing. A thing that fails gets a word of the door's,
  and nothing is appended for it.

  The order. The reading (a plain map); the parts the door stamps, of which
  it holds none; the ceilings, before any walk whose cost grows with the
  thing; the form of `:based-on`, whose count the ceilings bound; the act
  id, from her `:who`, `:lane` and `:pick`; the sign-in outcome's form; law
  54's digest, which reads the thing to its end; and last the base point,
  the one step that can ask the cluster. So a thing over a ceiling has no
  digest taken, and a thing that ends in a word costs no round trip.

  What the door adds is the five stamps and nothing else, and what she sent
  is on the record unchanged: her pick and her signature with it.

  No function throws for what a maker gave: a thing that throws while it is
  read ends in a word."
  (:require [softland.store.act :as act]
            [softland.store.door.ceilings :as ceilings]
            [softland.store.door.declaration :as declaration]
            [softland.store.door.digest :as digest]
            [softland.store.door.ids :as ids]
            [softland.store.door.words :as words]))

(def rules-edition
  "The edition of the rules that the door stamps: the one that this code
  holds, which every gate of a deployment of it holds (K030). Brief H keeps
  the editions; until it adds one this is the only one."
  1)

(defn- plain-map?
  [x]
  (and (map? x) (not (record? x))))

(defn- own-parts-word
  "A part that is there with nil counts: the door writes over nothing."
  [thing]
  (when-let [part (some (fn [part] (when (contains? thing part) part)) declaration/stamp-parts)]
    (words/word :add-its-parts {:at part})))

(defn- ceilings-word
  [thing]
  (when-let [over (ceilings/over thing)]
    (if (= :unreadable over)
      (words/word :read-the-act nil)
      (words/word :fit-the-ceilings {:ceiling over}))))

(defn- based-on-word
  [thing]
  (when-not (act/based-on? (get thing :based-on))
    (words/word :take-its-based-on nil)))

(defn- act-id-of
  "[:ok act-id lane] or a word. Her `:who` is an id within the ceiling, her
  `:lane` and `:pick` are UUIDs: else no act id is made."
  [thing]
  (let [{:keys [who lane pick]} thing]
    (cond
      (not (declaration/usable-id? who)) (words/word :make-an-act-id {:at :who})
      (not (uuid? lane)) (words/word :make-an-act-id {:at :lane})
      (not (uuid? pick)) (words/word :make-an-act-id {:at :pick})
      :else [:ok (ids/act-id who lane pick) lane])))

(defn- sign-in-of
  [signed-in]
  (let [[verdict one-form] (try (act/as-shape declaration/shapes :signed-in signed-in)
                                (catch Throwable _ [:no nil]))]
    (if (= :ok verdict)
      [:ok one-form]
      (words/word :stamp-the-sign-in nil))))

(defn- base-point-of
  "The base point as the function gave it, for the act's lane: a whole
  number not below zero, which the door stamps as it is, so it is never
  ahead of what the function gave."
  [base-point lane]
  (let [p (try (when (fn? base-point) (base-point lane))
               (catch Throwable _ nil))]
    (if (and (int? p) (<= 0 (long p)))
      [:ok (long p)]
      (words/word :stamp-the-base-point {:lane lane}))))

(defn- prepared*
  [thing {:keys [signed-in door-time base-point]}]
  (if-not (plain-map? thing)
    (words/word :read-the-act nil)
    (or (own-parts-word thing)
        (ceilings-word thing)
        (based-on-word thing)
        (let [made (act-id-of thing)]
          (if (:could-not made)
            made
            (let [[_ act-id lane] made
                  sign-in (sign-in-of signed-in)]
              (if (:could-not sign-in)
                sign-in
                (let [hex (digest/readable-hex-of thing)]
                  (if (nil? hex)
                    (words/word :read-the-act nil)
                    (let [point (base-point-of base-point lane)]
                      (if (:could-not point)
                        point
                        {:thing (assoc thing
                                       :act-id act-id
                                       declaration/time-part door-time
                                       :rules-edition rules-edition
                                       :base-point (second point)
                                       :signed-in (second sign-in))
                         :lane lane
                         :act-id act-id
                         :digest hex})))))))))))

(defn prepared
  "The thing that the door appends, or one of its words. `given` holds
  `:signed-in`, the outcome of her sign-in as the runtime and Auth give it
  (`{:who :verifier :at}`, where `:verifier` is the id of the sign-in way
  or, for the base's first acts, `:deploy`); `:door-time`, the door's clock
  in milliseconds since 1970, as the door read it; and `:base-point`, a
  function from a lane to the base point that the lane's own task holds.

  Gives {:thing :lane :act-id :digest}: the thing to append, which is her
  thing with the five stamps added; its lane; its act id; law 54's digest
  as hex. Or a word, with nothing to append. The first test that fails
  gives the word, in the order of this namespace's docstring.

  It never throws."
  [thing given]
  (try (prepared* thing given)
       (catch Throwable _ (words/word :read-the-act nil))))

(defn depot-at-making
  "The depot that a lane starts with, from its id alone: the base on the
  microbatch depot, every other lane on the streaming depot (7 October,
  entry 4). The base's id is `softland.store.door.ids/base-lane`."
  [lane]
  (if (= ids/base-lane lane) :microbatch :streaming))

(defn depot-as-said
  "The depot that a lane is on: `said`, the value of the lane's own depot
  setting as a read gave it, when it is a depot's word, or else the depot
  that it starts with. In this build no act changes a lane's depot; asking
  is what leaves room for a lane whose depot can change."
  [lane said]
  (if (contains? #{:streaming :microbatch} said) said (depot-at-making lane)))

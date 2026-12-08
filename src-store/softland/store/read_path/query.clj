(ns softland.store.read-path.query
  "A query written as data: its one form, declared, and the check of that
  form; and the read path's numbers. Pure code.

  Once or live is no part of the data: it is the call that the caller makes,
  so one query can be asked both ways and two askers of one thing hold equal
  data.

  `:lanes` is nearest first; `:from-lane` takes the list from the lane.
  `:asker` is a party that can act (`:person.<id>`, `:agent.<id>`,
  `:run.<id>` or `:system`), when the asker is signed in: who asks is what
  the caller says. A run asks as itself, `:run.<id>`, as it acts.

  A range is every place of one lane from one end to the other, both ends
  in the range, in the order in which the table keeps its keys: the printed
  text of the entity, then the printed text of the key. So two entities are
  neighbours only if their ids print as neighbours. An id is a keyword or a
  UUID, and the two kinds are not apart in that order: a keyword prints
  with a colon first, which stands after the digits and before the
  letters, so a UUID whose text begins with a digit comes before every
  keyword and one that begins with a letter, a to f, comes after them all.
  That holds of the entities of a lane, and of the keys of one entity. An end is `[entity]`,
  `[entity key]`, `:first` (from the lane's first place) or `:last` (to the
  lane's last place). The same two ends are read in each lane of the list.
  The word is not \"run\": a run is a party (`softland.store.act`), and
  inside the read path a run is the neighbouring rows of one table that a
  source reads, which an `:entity` asks for too.

  The thing of a `:points-at` is a value as a maker gives it: for a thing
  whose id is a UUID, the UUID itself.

  A query of `:acts` names one lane and is read once. Its `:with` and its
  `:stores-own-facts` say what of a fact's row a read gives, and it gives
  none. So does a query of `:held`, which asks what one holder holds in
  the lane: its permissions there that stand.

  `check` never throws."
  (:require [softland.store.act :as act]
            [softland.store.door.declaration :as declaration]
            [softland.store.record.rows :as rows]))

;; ------------------------------------------------------------- the numbers

(def max-lanes-of-one-read
  "The lanes that a read may name in its own `:lanes`: the start lane and as
  many as a builds-on fact names at the default (the `:builds-on` of
  `softland.store.door.declaration/default-limits`). A read through
  `:from-lane` is not held to it: it takes that lane and each lane that the
  lane's builds-on fact names, which a gate holds to the store's ceiling."
  (inc (:builds-on declaration/default-limits)))

(def default-numbers
  "The read path's numbers. An opener can give another at
  `softland.store.read-path/open`.

    :run-start-places        the places that the first read of a run takes.
                             One act holds 256 facts at most in a lane at
                             the default limits, so an entity that such an
                             act wrote is whole in one call; one that a
                             lane's higher limit let in can take a second
    :max-places-of-one-run   in one lane, on one task. The largest run that
                             the push probe opened as one push
    :max-checks-of-one-read  the checks of nearer lanes that one read of
                             what points at a thing may need when it is
                             asked once: places times nearer lanes. Each
                             check is one row of one call
    :max-checks-of-one-live-read
                             the same kept live, where each check is one
                             push. Far fewer, since Rama bounds the pushes
                             on one table on one task: 72 such reads are
                             open at once under the next number
    :max-pushes-on-one-table
                             the pushes that the read path holds at one time
                             on one table, every routing id of it together.
                             Rama bounds the pushes on one table on one
                             task, and its client does not say which task a
                             routing id is on, so every routing id of a
                             table is counted as if it were on one task
                             (`counted-under` in `softland.store.read-path`).
                             It stands under the 20,000 to which the module
                             sets Rama's option `pstate.proxy.limit`
                             (`softland.store.module/pushes-on-one-table`),
                             as 900 stood under its default of 1,000 until
                             8 December 2026. A read asked once opens no
                             push and is not held to it
    :max-paths-in-one-call   of one call of Rama's client
    :wait-ms                 how long a call of the read path waits for
                             Rama, in all
    :max-acts-of-one-read    the `most` of a query is cut to it. A page of
                             1,000 line rows is about 250 KB
    :max-thing-weight-of-one-read
                             the weight of the things that one read of a
                             lane's acts fetches and gives, in all: 32 MiB,
                             the heaviest thing that a gate keeps
                             (`softland.store.gate.decision/max-kept-weight`),
                             so that each kept thing can be read. The number
                             is written here a second time, so that the
                             wire and the command line, which load this
                             namespace, load no code of a gate; the read
                             path's pure proof holds the two as one. A
                             thing that alone weighs more is given with no
                             thing, and one that does not fit in what is
                             left ends the read before it

  None of the first seven bounds the bytes of a run: no table gives the size
  of a run's values before it is read. Each row of the line holds its
  thing's weight, so a read of acts is bounded in bytes by the last."
  {:run-start-places                256
   :max-places-of-one-run           20000
   :max-checks-of-one-read          40000
   :max-checks-of-one-live-read     250
   :max-pushes-on-one-table         18000
   :max-paths-in-one-call           2000
   :wait-ms                         10000
   :max-acts-of-one-read            1000
   :max-thing-weight-of-one-read    33554432})

(defn numbers
  "It never throws: a thing that is no map gives the defaults."
  [given]
  (let [given (if (map? given) given {})]
    (into {}
          (map (fn [[k default]]
                 (let [x (get given k)]
                   [k (if (and (int? x) (pos? x)) (long x) default)])))
          default-numbers)))

;; ------------------------------------------------------ the declared form

(def words
  "What can be asked, each word with the shape of the whole of `:asks`, in
  the language of `softland.store.act/shapes`, and its reason word.
  `:points-at` gives the places under one key whose value is the thing.
  `:acts` reads a lane's line and no facts. `:held` reads the permissions
  that one holder holds in a lane, and no facts: its thing is the holder,
  a party or one of everyone (`softland.store.act/holder-party?`).

  A new word of facts, such as finding by text or looking back, is one entry
  here and one in each of `softland.store.read-path.sources/of-word` and
  `softland.store.read-path.answer/of-word`. The read path's pure proof
  holds that the three have the same keys, but for `:acts` and `:held`."
  {:place     {:shape [:tuple [:enum :place] :id :id]         :reason :place-not-named}
   :entity    {:shape [:tuple [:enum :entity] :id]            :reason :entity-not-named}
   :range     {:shape [:tuple [:enum :range] :range-end :range-end] :reason :range-not-named}
   :points-at {:shape [:tuple [:enum :points-at] :id :value]  :reason :points-at-not-named}
   :acts      {:shape [:tuple [:enum :acts] [:int {:min 0}] [:int {:min 1}]] :reason :acts-not-named}
   :held      {:shape [:tuple [:enum :held] :holder-party]    :reason :held-not-named}})

(def shapes
  "`softland.store.act/shapes` with the query's two. The shape holds `:asks`
  only to being there and to being a value: `check` then holds the whole of
  it to the shape of its word, so that a word that is not known and a known
  word with a wrong part get two different reasons."
  (assoc act/shapes
         :query   [:parts
                   [:asks             :value          {:absent :asks-no-word-known :reason :asks-no-word-known}]
                   [:asker            :author-party   {:optional true :reason :asker-not-a-party}]
                   [:not-signed-in    [:enum true]    {:optional true :reason :no-one-asker}]
                   [:lanes           [:seq-of :id]   {:optional true :reason :lanes-not-a-list-of-lanes}]
                   [:from-lane       :id             {:optional true :reason :from-lane-is-no-lane}]
                   [:with             [:set-of [:enum :writer :permission :time] {:max 3}]
                    {:optional true :default #{} :reason :part-of-a-row-not-known}]
                   [:stores-own-facts [:enum true false] {:optional true :default false}]]
         :range-end [:or [:enum :first :last] [:tuple :id] [:tuple :id :id]]))

(def rules
  "What a query must also keep, with the reason word for each, in the order
  in which they are examined.

  `:acts-of-one-lane`: two lines
  have no order between them. `:held-of-one-lane`: what a holder holds is
  read on one lane's task, in one turn. `:store-key-is-asked-for`: a `:points-at`
  under one of the store's own keys is turned away either way, since no lane
  can mark it.

  No rule holds the letters of a range's ends: an end is made of ids, and
  no id holds a UTF-16 unit from U+D800 on (`softland.store.act/id-keyword?`),
  where the table's order and Java's could part."
  [[:lanes-within-the-limit  :too-many-lanes]
   [:names-one-asker          :no-one-asker]
   [:names-its-lanes-one-way :lanes-not-named-one-way]
   [:acts-of-one-lane        :acts-not-of-one-lane]
   [:held-of-one-lane        :held-not-of-one-lane]
   [:ids-within-the-limit     :id-over-the-limit]
   [:range-ends-in-order      :range-ends-out-of-order]
   [:points-at-names-a-thing  :points-at-not-named]
   [:store-key-is-asked-for   :store-key-not-asked-for]])

(def rules-before-the-shape
  "The engine walks a whole list, so a list of ten thousand lanes is counted
  with a bound, and turned away, before any lane of it is read."
  #{:lanes-within-the-limit})

(def reasons
  "The words with which `check` turns a thing away. Two are named by no
  part: `:not-a-query` (the thing is no plain map, it threw while it was
  read, or a part that names no word of its own does not fit) and
  `:part-not-known` (a part that the form does not hold)."
  (into #{:not-a-query :part-not-known}
        (concat (map second rules)
                (map :reason (vals words))
                (for [[_ _ opts] (rest (get shapes :query))
                      word (keep #(get opts %) [:reason :absent :empty])]
                  word))))

;; ------------------------------------------------------ the code of the rules

(defn- end-usable?
  [end]
  (or (keyword? end)
      (and (declaration/usable-id? (nth end 0))
           (or (= 1 (count end)) (declaration/usable-id? (nth end 1))))))

(defn- asks-usable?
  "The thing of a `:points-at` is held to no size: a thing that is larger
  than any value that a gate keeps passes, and the read finds no row."
  [[word a b]]
  (case word
    :place     (and (declaration/usable-id? a) (declaration/usable-id? b))
    :entity    (declaration/usable-id? a)
    :range     (and (end-usable? a) (end-usable? b))
    :points-at (declaration/usable-id? a)
    :acts      true
    :held      (declaration/usable-id? a)
    false))

(def ^:private rule-checks
  "Each gives nil, or the part of the query at which its rule is broken.
  Each takes the query in its one form, with `:asks` in the shape of its
  word, and may rest on the rules before it; but `:lanes-within-the-limit`
  takes the thing as it was given and reads no lane of it."
  {:lanes-within-the-limit
   (fn [thing]
     (let [lanes (get thing :lanes)]
       (when (and (sequential? lanes)
                  (< max-lanes-of-one-read (bounded-count (inc max-lanes-of-one-read) lanes)))
         :lanes)))

   :names-one-asker
   (fn [q] (when (= (some? (:asker q)) (some? (:not-signed-in q))) :asker))

   :names-its-lanes-one-way
   (fn [q] (when (or (= (some? (:lanes q)) (some? (:from-lane q)))
                     (and (some? (:lanes q)) (empty? (:lanes q))))
             :lanes))

   :acts-of-one-lane
   (fn [q] (when (and (= :acts (first (:asks q))) (some? (:lanes q)) (not= 1 (count (:lanes q))))
             :lanes))

   :held-of-one-lane
   (fn [q] (when (and (= :held (first (:asks q))) (some? (:lanes q)) (not= 1 (count (:lanes q))))
             :lanes))

   :ids-within-the-limit
   (fn [q]
     (cond
       (and (some? (:asker q)) (not (declaration/usable-id? (:asker q)))) :asker
       (not-every? declaration/usable-id? (:lanes q)) :lanes
       (and (some? (:from-lane q)) (not (declaration/usable-id? (:from-lane q)))) :from-lane
       (not (asks-usable? (:asks q))) :asks
       :else nil))

   ;; The order of the two ends is the same in every lane, since each text
   ;; begins with the lane's own; so it is asked with one lane id, which
   ;; names no lane of the store.
   :range-ends-in-order
   (fn [q]
     (let [[word first-end last-end] (:asks q)]
       (when (and (= :range word)
                  (or (= :last first-end)
                      (= :first last-end)
                      (nil? (rows/run-of-ends :any-lane first-end last-end))))
         :asks)))

   :points-at-names-a-thing
   (fn [q] (let [[word _ thing] (:asks q)]
             (when (and (= :points-at word) (nil? thing)) :asks)))

   :store-key-is-asked-for
   (fn [q]
     (let [[word a b] (:asks q)]
       (when (or (and (= :place word) (declaration/store-key? b) (not (:stores-own-facts q)))
                 (and (= :points-at word) (declaration/store-key? a)))
         :asks)))})

;; ------------------------------------------------------------------ the check

(defn- plain-map?
  [x]
  (and (map? x) (not (record? x))))

(defn- part-at-fault
  [thing]
  (let [entries (rest (get shapes :query))
        declared (into #{} (map first) entries)]
    (or (first (remove declared (keys thing)))
        (some (fn [[part :as entry]]
                (when (= :no (first (act/as-shape shapes [:parts entry] (select-keys thing [part]))))
                  part))
              entries))))

(defn- broken-rule
  [rule-names thing]
  (some (fn [[rule word]]
          (when (contains? rule-names rule)
            (when-let [at ((get rule-checks rule) thing)]
              {:refuse word :at at})))
        rules))

(defn- check*
  "It can throw; `check` turns each throw into `:not-a-query`."
  [thing]
  (or (when-not (plain-map? thing) {:refuse :not-a-query :at nil})
      (broken-rule rules-before-the-shape thing)
      (let [[verdict got] (act/as-shape shapes :query thing)]
        (if (= :no verdict)
          {:refuse (case got
                     :unknown-part :part-not-known
                     (nil :malformed) :not-a-query
                     got)
           :at (part-at-fault thing)}
          (let [asks (:asks got)
                entry (when (vector? asks) (get words (first asks)))]
            (if-not entry
              {:refuse :asks-no-word-known :at :asks}
              (let [[fits normal] (act/as-shape shapes (:shape entry) asks)]
                (if (= :no fits)
                  {:refuse (:reason entry) :at :asks}
                  (let [query (assoc got :asks normal)]
                    (or (broken-rule (into #{} (comp (map first) (remove rules-before-the-shape)) rules)
                                     query)
                        {:ok query}))))))))))

(defn check
  "Gives {:ok query}, with the query in its one form, or {:refuse word :at
  part}, with one of `reasons`; the part is nil for a thing that is no map.
  It never throws.

  The one form. Each part is there: one that was left out holds nil, or the
  default that its shape gives. `:asks` is a plain vector in the shape of
  its word, its thing in its one normal form. `:asker` is nil for a person
  who is not signed in. One of `:lanes`, a plain vector, and `:from-lane`
  is nil.

  It is the test that must come before any key is made
  (`softland.store.record.rows`): after it, each id that a caller gave is an
  id within the limit, a key among them, and the thing of a `:points-at` is
  a value.

  Limits. A part that has no end, other than `:lanes`, does not come back. A
  thing of a `:points-at` that lies inside as many collections as a value
  can is turned away as `:asks-no-word-known`, since `:asks` as a whole is
  then no value. It reads no table: whether a lane is made, and whether the
  asker may see it, are `softland.store.read-path.lanes`'s."
  [thing]
  (try (check* thing)
       (catch Throwable _ {:refuse :not-a-query :at nil})))

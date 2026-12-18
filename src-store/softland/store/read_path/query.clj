(ns softland.store.read-path.query
  "A query written as data: its one form, declared, and the check of that
  form; and the read path's numbers. Pure code.

  Once or live is no part of the data: it is the call that the caller makes,
  so one query can be asked both ways and two askers of one thing hold equal
  data.

  Who asks is a party, `:asker`, or nobody who has signed in, `:not-signed-in
  true`: a query names one of the two, so that a caller who forgot the asker
  is told and is not answered as a stranger.

  Facts are asked through layers, `:through`, the topmost first. A layer is
  `[lane part]`, read now, or `[lane part at]`, read as it was when the part
  had taken `at` acts with rows in them. No layer is taken for her: a tool
  that has a part of its own in mind names it. Where she may not see one, the
  read stops there and she is told where; `:past-what-is-not-shown true` goes
  past it (K092). What one lane alone answers names that lane, `:lane`.

  A range is every place from one end to the other, both in it, in the order
  in which the index keeps its keys (`softland.store.record.rows`): the one
  text of the entity, then that of the key, an id before every other whose
  text begins with its own. So two entities are neighbours only if their ids
  print as neighbours; a keyword prints with a colon first, which stands
  after the digits and before the letters. An end is `[entity]`,
  `[entity key]`, `:first` or `:last`.

  `:most` is how many rows, receipts or permissions she wants at once; it is
  cut to the read path's number. An answer that did not give all has `:next`,
  the `:asks` with which the same query goes on."
  (:require [softland.store.act :as act]
            [softland.store.door.declaration :as declaration]
            [softland.store.record.rows :as rows]))

;; ------------------------------------------------------------- the numbers

(def max-layers-of-one-read
  "Each layer is a question to a lane's task, and three pushes when it is kept
  live."
  65)

(def default-numbers
  "The read path's numbers. An opener can give another at
  `softland.store.read-path/open`.

    :rows-of-one-read        of one layer, in one answer
    :rows-of-one-live-read   of one layer. Each change of a live read is one
                             entry of a push, but its first value is all of
                             them, held by the process and by the task's
                             worker while the read is open
    :acts-of-one-read        the receipts of one page
    :held-of-one-read        the permissions of one answer. Each costs the
                             lane's task a walk up what it hangs on
    :pushes-on-one-table     that the read path holds at one time, on every
                             task together. Rama bounds the pushes on one
                             table on one task, and its client does not say
                             which task a lane is on. It stands under what the
                             module sets (`softland.store.module/
                             pushes-on-one-table`)
    :askers-of-one-check     whose rights in a part are looked at in one turn
                             of its task: up to some hundred reads for each
    :wait-ms                 how long a call of the read path waits for Rama,
                             in all, and a live read for a check of her rights"
  {:rows-of-one-read      1000
   :rows-of-one-live-read 4096
   :acts-of-one-read      256
   :held-of-one-read      64
   :pushes-on-one-table   18000
   :askers-of-one-check   32
   :wait-ms               10000})

(def ^:private greatest
  "What no opener can pass: a read of the judge's runs is held to it
  (`softland.store.gate.seam/ceilings`)."
  {:held-of-one-read 255})

(defn numbers
  "It never throws: a thing that is no map gives the defaults."
  [given]
  (let [given (if (map? given) given {})]
    (into {}
          (map (fn [[k default]]
                 (let [x (get given k)]
                   [k (min (long (get greatest k Long/MAX_VALUE)) (long (if (and (int? x) (pos? (long x))) x default)))])))
          default-numbers)))

;; ------------------------------------------------------ the declared form

(def words
  "What can be asked, each word with the shape of the whole of `:asks`, in the
  language of `softland.store.act/shapes`, its reason word, and whether it
  asks for facts `:through` layers or what one `:lane` answers.

    [:place entity key]   [:entity entity]   [:range end end]
    [:said part]          every row that the part ever had, replaced ones
                          too, in the order of the places (law 35)
    [:held holder]        what a party holds in the lane (law 28): its
                          permissions, and the ownerships of a person
    [:act act-id]         what came of an act
    [:refused]            the refused acts she may read: her own, or of an
                          owner all of the lane's; `[:refused party]`, one
                          party's (law 40)
    [:lane]               whether the lane is made and closed, and who owns it"
  {:place   {:shape [:tuple [:enum :place] :id :plain-key]               :reason :place-not-named   :of :facts}
   :entity  {:shape [:tuple [:enum :entity] :id]                         :reason :entity-not-named  :of :facts}
   :range   {:shape [:tuple [:enum :range] :range-end :range-end]        :reason :range-not-named   :of :facts}
   :said    {:shape [:or [:tuple [:enum :said] :id] [:tuple [:enum :said] :id :row-at]]
             :reason :said-not-named :of :lane}
   :held    {:shape [:tuple [:enum :held] :holder]                       :reason :held-not-named    :of :lane}
   :act     {:shape [:tuple [:enum :act] :uuid]                          :reason :act-not-named     :of :lane}
   :refused {:shape [:or [:tuple [:enum :refused]] [:tuple [:enum :refused] :whose] [:tuple [:enum :refused] :whose :uuid]]
             :reason :refused-not-named :of :lane}
   :lane    {:shape [:tuple [:enum :lane]]                               :reason :lane-not-asked    :of :lane}})

(def shapes
  "`softland.store.act/shapes` with the query's. The shape holds `:asks` only
  to being there and to being a value: `check` then holds the whole of it to
  the shape of its word, so that a word that is not known and a known word
  with a wrong part get two reasons."
  (assoc act/shapes
         :query     [:parts
                     [:asks          :value            {:absent :asks-no-word-known :reason :asks-no-word-known}]
                     [:asker         :author-party     {:optional true :reason :asker-not-a-party}]
                     [:not-signed-in [:enum true]      {:optional true :reason :no-one-asker}]
                     [:through       [:seq-of :layer]  {:optional true :reason :through-not-a-list-of-layers}]
                     [:lane          :uuid             {:optional true :reason :lane-not-16-bytes}]
                     [:past-what-is-not-shown [:enum true false] {:optional true :default false :reason :past-what-is-not-shown-says-true}]
                     [:most          [:int {:min 1}]   {:optional true :reason :most-not-a-number}]]
         :layer     [:or [:tuple :uuid :id] [:tuple :uuid :id [:int {:min 0}]]]
         :range-end [:or [:enum :first :last] [:tuple :id] [:tuple :id :plain-key]]
         :row-at    [:tuple [:tuple :id :plain-key] [:int {:min 0}]]
         :whose     [:or [:enum :any] :author-party]))

(def rules
  "What a query must also keep, with the reason word for each, in the order in
  which they are examined. The first stands before the shape: the engine walks
  a whole list, so a list of ten thousand layers is counted with a bound, and
  turned away, before any of it is read."
  [[:layers-within-the-limit :too-many-layers]
   [:names-one-asker         :no-one-asker]
   [:facts-through-layers    :through-not-named]
   [:a-lane-for-the-rest     :lane-not-named]
   [:no-layer-twice          :layer-named-twice]
   [:ids-within-the-limit    :id-over-the-limit]
   [:range-ends-in-order     :range-ends-out-of-order]])

(def reasons
  "The words with which `check` turns a thing away. Two are named by no part:
  `:not-a-query` (the thing is no plain map, or it threw while it was read)
  and `:part-not-known` (a part that the form does not hold)."
  (into #{:not-a-query :part-not-known}
        (concat (map second rules)
                (map :reason (vals words))
                (for [[_ _ opts] (rest (get shapes :query))
                      word (keep #(get opts %) [:reason :absent :empty])]
                  word))))

(defn- ids-of
  "Every id that `:asks` names, for the test of their size."
  [[word a b :as asks]]
  (case word
    :place [a b]
    :range (mapcat #(when (vector? %) %) [a b])
    :said (cons a (first b))
    :refused (remove #{:any} (rest asks))
    (rest asks)))

(defn- of-facts? [q] (= :facts (:of (get words (first (:asks q))))))

(def ^:private rule-checks
  "Each gives nil, or the part of the query at which its rule is broken. Each
  takes the query in its one form and may rest on the rules before it; the
  first takes the thing as it was given and reads no layer of it."
  {:layers-within-the-limit
   (fn [thing]
     (let [through (get thing :through)]
       (when (and (sequential? through) (< (long max-layers-of-one-read) (bounded-count (inc (long max-layers-of-one-read)) through)))
         :through)))

   :names-one-asker      (fn [q] (when (= (some? (:asker q)) (some? (:not-signed-in q))) :asker))
   :facts-through-layers (fn [q] (when (if (of-facts? q) (empty? (:through q)) (some? (:through q))) :through))
   :a-lane-for-the-rest  (fn [q] (when (= (of-facts? q) (some? (:lane q))) :lane))

   :no-layer-twice
   (fn [q] (when (seq (:through q)) (when-not (apply distinct? (map #(subvec % 0 2) (:through q))) :through)))

   :ids-within-the-limit
   (fn [q]
     (cond (and (some? (:asker q)) (not (declaration/usable-id? (:asker q)))) :asker
           (not-every? declaration/usable-id? (map second (:through q))) :through
           (not-every? declaration/usable-id? (ids-of (:asks q))) :asks
           :else nil))

   :range-ends-in-order
   (fn [q] (let [[word a b] (:asks q)]
             (when (and (= :range word)
                        (or (= :last a) (= :first b)
                            (let [[from to] (rows/ends-of (:asks q))] (not (neg? (compare from to))))))
               :asks)))})

;; ------------------------------------------------------------------ the check

(defn- plain-map? [x] (and (map? x) (not (record? x))))

(defn- part-at-fault [thing]
  (let [entries (rest (get shapes :query))
        declared (into #{} (map first) entries)]
    (or (first (remove declared (keys thing)))
        (some (fn [[part :as entry]]
                (when (= :no (first (act/as-shape shapes [:parts entry] (select-keys thing [part])))) part))
              entries))))

(defn- broken-rule [among thing]
  (some (fn [[rule word]] (when-let [at ((get rule-checks rule) thing)] {:refuse word :at at})) among))

(defn- in-its-form
  "The parts that the rest of the read path reads, each there: `:asker` a party
  or `:not-signed-in`, `:through` a vector of `{:lane :part :at}`."
  [{:keys [asks asker through lane past-what-is-not-shown most]}]
  (if (= :facts (:of (get words (first asks))))
    {:asks asks :asker (or asker :not-signed-in) :most most
     :through (mapv (fn [[lane part at]] {:lane lane :part part :at at}) through)
     :past-what-is-not-shown (boolean past-what-is-not-shown)}
    {:asks asks :asker (or asker :not-signed-in) :most most :lane lane}))

(defn- check* [thing]
  (or (when-not (plain-map? thing) {:refuse :not-a-query :at nil})
      (broken-rule (take 1 rules) thing)
      (let [[verdict got] (act/as-shape shapes :query thing)]
        (if (= :no verdict)
          {:refuse (case got :unknown-part :part-not-known (nil :malformed) :not-a-query got) :at (part-at-fault thing)}
          (let [asks (:asks got)
                entry (when (vector? asks) (get words (first asks)))]
            (if-not entry
              {:refuse :asks-no-word-known :at :asks}
              (let [[fits normal] (act/as-shape shapes (:shape entry) asks)]
                (if (= :no fits)
                  {:refuse (:reason entry) :at :asks}
                  (let [q (assoc got :asks normal)]
                    (or (broken-rule (rest rules) q) {:ok (in-its-form q)}))))))))))

(defn check
  "Gives {:ok query}, the query in its one form, or {:refuse word :at part},
  with one of `reasons`; the part is nil for a thing that is no map. It never
  throws. After it each id that a caller gave is an id within the limit, so a
  key can be made of it. It reads no table."
  [thing]
  (try (check* thing)
       (catch Throwable _ {:refuse :not-a-query :at nil})))

(defn facts? "Whether a checked query asks for facts through layers." [query] (contains? query :through))

(defn can-be-live? "Facts as they are now can be kept live." [query] (and (facts? query) (every? (comp nil? :at) (:through query))))

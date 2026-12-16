(ns softland.store.intents
  "What is left of the outbox under law 15: the gate makes no calls out. A
  call out is an intent, a row on a line; a worker outside performs it and
  writes the result back as an act. So an intent is open while no taken row
  of its part names it as its result, and a result's act id is made from
  the intent's id, so that a result sent twice is one act (law 54). Beside
  them, the fold of an index, which never refuses or delays a write
  (law 14). Pure code; nothing here is wired into the module.

  The forms are in memory. A line is a vector of judged entries {:verdict
  :taken|:refused :act act}; an act's place is `[:part p]`; a row is a
  start of kind `:row` with its `:id` and `:holds`. Which rows are intents
  and which row answers which are data of the part, and no law names a
  form: `:intent?` and `:result-of` are inputs, as is `:id-from`, the bytes
  of an act id (`run-2/shapes.md`, section 14, open)."
  (:import [java.util UUID]))

(defn- id-from
  "A placeholder for the bytes of an act id: equal ids for equal inputs and,
  but for a collision of the hash, no others."
  [sender lane pick]
  (UUID/nameUUIDFromBytes (.getBytes (pr-str ["softland act" sender lane pick]) "UTF-8")))

(def defaults
  {:intent?   (fn [row] (contains? (:holds row) :intent))
   :result-of (fn [row] (get-in row [:holds :result-of]))
   :id-from   id-from})

(defn rows-of [act] (filter #(= :row (:kind %)) (:starts act)))

(defn fold-intents
  "The fold of a part's intents, as an index: it reads only the taken rows
  of its own part. Its value is {:intents [row] :answered #{intent-id}}."
  [opts part]
  (let [{:keys [intent? result-of]} (merge defaults opts)]
    (fn [acc entry]
      (if (and (= :taken (:verdict entry)) (= part (:place (:act entry))))
        (reduce (fn [acc row]
                  (let [answers (result-of row)]
                    (cond-> acc
                      (intent? row) (update :intents conj row)
                      (some? answers) (update :answered conj answers))))
                acc (rows-of (:act entry)))
        acc))))

(def no-intents {:intents [] :answered #{}})

(defn open-intents
  "The intents of a part that no taken row of that part names as its
  result, in the line's order."
  [opts line part]
  (let [{:keys [intents answered]} (reduce (fold-intents opts part) no-intents line)]
    (filterv #(not (contains? answered (:id %))) intents)))

(defn result-pick
  "The pick of a result's act id: made from the intent's id alone."
  [intent-id]
  [:result-of intent-id])

(defn result-act-id
  "The act id of the result of an intent, sent by `worker` into `lane`. The
  same worker gets the same id for the same intent, so a result sent again
  is the same act, and the line answers it and does not judge it twice."
  [opts worker lane intent-id]
  ((:id-from (merge defaults opts)) worker lane (result-pick intent-id)))

;; ----------------------------------------------------------- index folds

(defn fold-indexes
  "Takes indexes {name {:fold f :value v :stale? b}} and a taken entry.
  Folds the entry into each index that is not stale. A fold that throws
  marks its own index stale and keeps its value; no other index changes."
  [indexes entry]
  (reduce-kv (fn [m k {:keys [fold value stale?] :as ix}]
               (assoc m k (if stale?
                            ix
                            (try (assoc ix :value (fold value entry))
                                 (catch Throwable _ (assoc ix :stale? true))))))
             {} indexes))

(defn take-entry
  "The line takes a judged entry: it is appended first, at the step it is
  judged at, and only then do the indexes fold it. Nothing a fold does
  changes the entry or whether it is appended."
  [{:keys [line indexes]} entry]
  {:line (conj line entry)
   :indexes (if (= :taken (:verdict entry)) (fold-indexes indexes entry) indexes)})

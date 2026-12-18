(ns softland.store.record.in-memory
  "The record of the store as maps in the memory of one process: the tables
  of brief H's design (`R4/H-design.md`, sections 2.2 and 2.3), each a map,
  and the three reads and one write the topology knows (section 3.1). Pure
  code: a proof and the seam's step (`softland.store.gate.seam`) run
  against it with no cluster, and the gates of the module answer the same
  reads from their tables and apply the same puts to them.

  The tables, each keyed by the lane first, as a gate keeps them on the
  lane's task:

    :ids      [lane act-id]           -> the act's entry in the record of ids
    :line     lane -> position        -> one row for each act judged
    :things   lane -> position        -> the act as it arrived, a taken one whole
    :entries  [lane key]              -> the judge's value under one key
    :runs     [lane key] -> number    -> the judge's values in a run
    :index    [lane key] -> text      -> what a reader is served from (law 14)
    :copy     key -> base point       -> the base's copy on this task (2.3)

  A run is a sorted map from a whole number to a value, in the index from a
  text. No read takes a
  whole run: `at-or-below` takes one entry, `first-n` and `last-n` take at
  most n, and n is the caller's, under a ceiling of the code.")

(def empty-record
  {:ids {} :line {} :things {} :entries {} :runs {} :index {} :copy {}})

;; ---------------------------------------------------------------- the reads

(defn entry
  "The value under one key, or nil."
  [record lane key]
  (get-in record [:entries [lane key]]))

(defn at-or-below
  "The entry of a run at the greatest number not above `n`: [number value],
  or nil."
  [run n]
  (when (and run (some? n))
    (first (rsubseq run <= n))))

(defn first-n
  "The first `n` entries of a run, as [number value] pairs."
  [run n]
  (vec (take n (seq run))))

(defn last-n
  "The last `n` entries of a run, the last first, as [number value] pairs."
  [run n]
  (vec (take n (rseq (or run (sorted-map))))))

(defn run-of [record lane key] (get-in record [:runs [lane key]]))

(defn index-from
  "The first `n` entries of a run of the index from `from` on and before
  `to`, as `[text value]` pairs."
  [record lane key from to n]
  (vec (take n (some-> (get-in record [:index [lane key]]) (subseq >= from < to)))))

(defn index-back
  "The last `n` of them, the last first."
  [record lane key from to n]
  (vec (take n (some-> (get-in record [:index [lane key]]) (rsubseq >= from < to)))))

(defn copy-at
  "The base's copy under `key` as of base point `p`: the value at the
  greatest point not above p, or nil. \"gone\" is the value `:gone`."
  [record key p]
  (some-> (at-or-below (get-in record [:copy key]) p) second))

(defn copy-whole-to
  "How far this task's copy of the base is whole: the last point it holds."
  [record]
  (or (some-> (get-in record [:copy :point]) rseq first first) 0))

(defn held
  "The entry of the record of ids for an act id, or nil."
  [record lane act-id]
  (get-in record [:ids [lane act-id]]))

(defn line-length [record lane] (count (get-in record [:line lane])))

;; ---------------------------------------------------------------- the write

(defn put
  "One put. Its first element names the table:

    [:ids lane act-id value]
    [:line lane position row]
    [:things lane position thing]
    [:entry lane key value]
    [:run lane key number value]
    [:index lane key text value]
    [:copy key point value]
    [:stray word]                 one more of them on this task

  A nil under a key or a number of a run takes it out, as the gates' tables
  do."
  [record [table & args]]
  (case table
    :stray (let [[word] args] (update-in record [:strays word] (fnil inc 0)))
    :ids (let [[lane id v] args] (assoc-in record [:ids [lane id]] v))
    :line (let [[lane pos row] args] (update-in record [:line lane] (fnil assoc (sorted-map)) pos row))
    :things (let [[lane pos x] args] (update-in record [:things lane] (fnil assoc (sorted-map)) pos x))
    :entry (let [[lane k v] args] (if (nil? v) (update record :entries dissoc [lane k]) (assoc-in record [:entries [lane k]] v)))
    :run (let [[lane k n v] args]
           (if (nil? v)
             (update-in record [:runs [lane k]] (fnil dissoc (sorted-map)) n)
             (update-in record [:runs [lane k]] (fnil assoc (sorted-map)) n v)))
    :index (let [[lane k at v] args]
             (if (nil? v)
               (update-in record [:index [lane k]] (fnil dissoc (sorted-map)) at)
               (update-in record [:index [lane k]] (fnil assoc (sorted-map)) at v)))
    :copy (let [[k p v] args] (update-in record [:copy k] (fnil assoc (sorted-map)) p v))))

(defn apply-puts [record puts] (reduce put record puts))

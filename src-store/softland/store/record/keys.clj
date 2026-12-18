(ns softland.store.record.keys
  "Where each read and each put of the seam lands in a gate's tables. Pure
  code: the one place that knows both the seam's forms
  (`softland.store.gate.seam`, `reads` and `outcome`) and the tables' keys
  (`softland.store.record.tables`). It knows none of the judge's keys.

  A key is one text. Rama keeps a table's top-level keys by their bytes as
  serialized, and two forms of one number (a Long and an Integer) are then two
  keys; the one text of a thing (`softland.store.door.text`) is the same for
  both, and differs for any two things that a check can tell apart, a vector
  and a list among them: the judge's keys are vectors. The lane comes first,
  always 36 characters, so no two lanes share a key and a lane's keys lie
  together on disk.

  A number is a Long: a range read with an Integer finds nothing (probe 1 of
  15 December)."
  (:require [softland.store.door.text :as text]
            [softland.store.gate.seam :as seam]))

(defn lane-text [lane] (str lane))

(defn under-lane
  "The key of one of a lane's own values."
  [lane k]
  (str (lane-text lane) " " (text/text k)))

(defn act-key [lane act-id] (str (lane-text lane) " " act-id))

(defn copy-key [k] (text/text k))

(def point-key (copy-key :point))

(defn stray-key
  "The count of strays of one word on a task. No lane is in it, and no
  lane's key has its form."
  [word]
  (str "strays " (name word)))

;; --------------------------------------------------------------- the reads

(defn address
  "`[table key number]` of one read of the seam. It checks nothing and
  relies on the seam: a read of an edition reaches it only once the seam's
  `read-over?` let it through, so it is a vector of a known shape whose
  number, where it has one, is a whole number that a long holds (RH2 10)."
  [lane [shape k n]]
  (case shape
    :held [:ids (act-key lane k) nil]
    :line-end [:line-end (lane-text lane) nil]
    :whole [:whole point-key nil]
    :copy [:copy (copy-key k) (long n)]
    :entry [:entry (under-lane lane k) nil]
    :at-or-below [:at-or-below (under-lane lane k) (long n)]
    :first [:first (under-lane lane k) (long n)]
    :last [:last (under-lane lane k) (long n)]))

(defn address-of-a-question
  "The same of a read that a question of a reader makes
  (`softland.store.read-path.lanes`), which has three shapes more: a page of
  a run of the index, forward from its first key or back from the key behind
  its last, and one row of the line. No gate has them, so no gate can read the
  index."
  [lane [shape k & args :as rd]]
  (case shape
    :index-from (let [[from _ n] args] [:index-from (under-lane lane k) [from (long n)]])
    :index-back (let [[_ to n] args] [:index-back (under-lane lane k) [to (long n)]])
    :row [:row (lane-text lane) (long k)]
    (address lane rd)))

(defn addresses
  "The addresses of the reads that an arrival wants now."
  [state]
  (mapv #(address (:lane state) %) (seam/reads state)))

;; What a select of some entries of a run gives is a sorted map, or nil.

(defn pairs-first [m] (mapv (fn [e] [(long (key e)) (val e)]) (sort-by key (or m {}))))
(defn pairs-last [m] (vec (rseq (pairs-first m))))
(defn one-pair [m] (first (pairs-first m)))
(defn one-value [m] (second (one-pair m)))
(defn texts-first [m] (mapv (fn [e] [(key e) (val e)]) (sort-by key (or m {}))))
(defn texts-back [m] (vec (rseq (texts-first m))))
(defn last-number [m] (or (first (one-pair m)) 0))
(defn number-after [m] (if-let [[n] (one-pair m)] (inc (long n)) 0))

;; ---------------------------------------------------------------- the puts

(defn placed
  "`[table key number value]` of one put; of a put of the index the third is a
  text. A nil value takes the key out."
  [[table & args]]
  (case table
    :ids (let [[lane id v] args] [:ids (act-key lane id) nil v])
    :line (let [[lane pos row] args] [:line (lane-text lane) (long pos) row])
    :things (let [[lane pos x] args] [:things (lane-text lane) (long pos) x])
    :entry (let [[lane k v] args] [:entry (under-lane lane k) nil v])
    :run (let [[lane k n v] args] [:run (under-lane lane k) (long n) v])
    :index (let [[lane k at v] args] [:index (under-lane lane k) at v])
    :copy (let [[k p v] args] [:copy (copy-key k) (long p) v])
    :stray (let [[word] args] [:stray (stray-key word) nil nil])))

(defn placed-all [puts] (mapv placed puts))

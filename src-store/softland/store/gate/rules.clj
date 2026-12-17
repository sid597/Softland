(ns softland.store.gate.rules
  "The table of rules editions (laws 4, 6; `R4/H-design.md`, section 3.4): a
  number to an edition (`softland.store.gate.seam`). Pure code.

  Once an act has been judged by an edition and kept for good, its entry is
  never changed: a new rule is a new entry. A gate that meets an edition
  which the table does not hold fails the record, so a table with a gap, or
  one that dropped an edition, would stop every lane with an act of it at a
  second run. `checked` refuses such a table, and the module calls it where
  it is defined, so a deploy of one ends before a task runs.

  A module takes its table by the name of the var that holds it, a text: a
  topology's constants are written with it, and an edition is functions."
  (:require [softland.store.gate.join :as join]))

(def editions {1 join/edition})

(def editions-name "softland.store.gate.rules/editions")

(defn table
  "The table under a name. The default's namespace is loaded with this one."
  [named]
  (if (= named editions-name) editions @(requiring-resolve (symbol named))))

(defn newest [table] (reduce max 0 (keys table)))

(defn faults
  "The words of what is wrong with a table, none for one that can run: it
  holds every edition from 1 to its newest, each under its own number."
  [table]
  (vec (concat (when (empty? table) [:no-edition])
               (for [n (range 1 (inc (newest table))) :when (not (contains? table n))] [:gap n])
               (for [[n e] (sort-by key table) :when (not= n (:edition e))] [:another-number n (:edition e)]))))

(defn checked
  "The name, when its table can run; else it throws."
  [named]
  (let [wrong (faults (table named))]
    (when (seq wrong)
      (throw (ex-info "the table of rules editions cannot run" {:table named :faults wrong})))
    named))

(defn gate
  "The gate that the seam is given (`softland.store.gate.seam/begin`)."
  [named base?]
  {:base? base? :editions (table named)})

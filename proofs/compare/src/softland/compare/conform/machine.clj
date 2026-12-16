(ns softland.compare.conform.machine
  "The Lean side, as a program: `proofs/.lake/build/bin/machine`. The harness
  gives it the text of cases on its standard input and reads the text of its
  answers. It loads nothing of the Lean and reads no Lean file."
  (:require [clojure.java.io :as io]
            [clojure.string :as str]
            [softland.compare.conform.text :as t]))

(def bin "proofs/.lake/build/bin/machine")

(defn run-machine
  "Runs `machine` with `args` and `input` on its standard input; its standard
  output as text. Throws when it fails."
  [args input]
  (when-not (.exists (io/file bin))
    (throw (ex-info (str bin " is not built: run `lake build machine` in proofs/") {})))
  (let [pb (ProcessBuilder. ^java.util.List (into [bin] args))
        p (.start pb)
        out (future (slurp (.getInputStream p)))
        err (future (slurp (.getErrorStream p)))]
    (with-open [w (io/writer (.getOutputStream p))]
      (.write w ^String (or input "")))
    (let [code (.waitFor p)]
      (when-not (zero? code)
        (throw (ex-info (str "machine " (str/join " " args) " failed: " @err) {:code code})))
      @out)))

(def ^:dynamic *table*
  "The table the machine is asked on (run 5, change 7): nil for `Table.v3`,
  \"v5\" for `Table.v5`, the table the statements are proved of."
  nil)

(defn ask
  "The machine's answers to some cases: case name -> tag -> answer text."
  [cases]
  (t/parse-answers (run-machine (cond-> ["ask"] *table* (conj *table*)) (t/cases-text cases))))

(defn table-lines [] (str/split-lines (run-machine (cond-> ["table"] *table* (conj *table*)) "")))

(defn pairs-text [] (run-machine ["pairs"] ""))

(ns x1.stock-bytes
  "The bytes that each class of definition holds at a clone's HEAD.

    clojure <the classpath of bin/x1> -m x1.stock-bytes <name> <clone> [<name> <clone> ...]

  Builder 6's count over other repositories kept how many parts each class
  has in the stock, and not how many bytes. The examiner found that in
  Softland 'tables change three times as often as computation' is mostly
  size, and the report then said of the other repositories that this 'was
  not counted there'. This counts it: the same scope (`x1.b6.other-repos`),
  the same cutter and the same sort (`x1.b4.change-rate/class-of`), at the
  same HEAD, and for each class the count of its forms and the sum of their
  bytes, docstrings included. Writes runs/other-repos/<name>/stock-bytes.edn.
  Nothing in a clone is run: git is read and texts are parsed."
  (:require [clojure.pprint :as pp]
            [clojure.string :as str]
            [x1.b4.change-rate :as cr]
            [x1.b6.other-repos :as o]
            [x1.cut.clojure :as cut]
            [x1.git :as git]))

(defn stock-bytes [in?]
  (reduce (fn [m [cls size]]
            (-> m
                (update-in [cls :forms] (fnil inc 0))
                (update-in [cls :bytes] (fnil + 0) size)))
          (sorted-map)
          (for [path (filter in? (map :path (git/ls-tree "HEAD")))
                part (cut/parts (cr/text-at "HEAD" path))
                :when (not= :gap (:kind part))]
            [(cr/class-of part) (cr/utf8-len (:text part))])))

(defn -main [& pairs]
  (doseq [[nm clone] (partition 2 pairs)]
    (alter-var-root #'git/repo (constantly clone))
    (let [head (str/trim (git/sh "rev-parse" "HEAD"))
          by (stock-bytes (o/in-scope-fn o/default-out))]
      (spit (str o/results "/" nm "/stock-bytes.edn")
            (with-out-str (pp/pprint {:repository nm :head head :by-class by})))
      (println nm (subs head 0 8) by)))
  (shutdown-agents))

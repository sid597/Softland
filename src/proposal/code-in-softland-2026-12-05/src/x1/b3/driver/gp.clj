(require 'x1.b3.git-parts :reload)
(in-ns 'x1.b3.git-parts)
(def gp (vec (for [n (range 1 7) l [:names :order]] (case! n l))))
(doseq [r gp] (prn (dissoc r :merge-said)) (println "   " (pr-str (last (str/split-lines (:merge-said r))))))

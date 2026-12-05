(in-ns 'x1.b3.two-writers)
(let [r (first (filter #(and (= 2 (:case %)) (= :l (:setting %))) @results))
      pid (:e (first (:facts (:r1 r))))]
  (prn (core/read-place (ctx) [(:l1 r) (:l2 r) (:base r)] pid :part/text)))

(in-ns 'x1.b3.two-writers)
(let [r (first (filter #(and (= 3 (:case %)) (= :s-fresh (:setting %))) @results))
      lanes [(:shared r) (:lane (:base @state))]]
  (println (core/project-file! (ctx) lanes the-file (str scratch "/trees/case-3-s-fresh-one-file")))
  (let [t (slurp (str scratch "/trees/case-3-s-fresh-one-file/" the-file))]
    (println "project-file!: r1-added at" (str/index-of t "r1-added") "r2-added at" (str/index-of t "r2-added")))
  (println "ids" (mapv (fn [f] [(:e f) (:k f) (:v f)]) (filter #(#{:part/name :part/order} (:k %)) (concat (:facts (:r1 r)) (:facts (:r2 r)))))))

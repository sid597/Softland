(in-ns 'x1.b3.two-writers)
(doseq [r @results :when (= :l (:setting r))]
  (let [nm (fn [l] (condp = l (:base r) :base (:l1 r) :l1 (:l2 r) :l2 l))
        sf (fn [x] (let [f (:fact x)] (when f [(nm (ffirst f)) (second f)])))]
    (println "==== case" (:case r))
    (doseq [{:keys [place lanes said]} (:raised r)]
      (println " place" (second place) (mapv nm lanes) "->"
               (if (:could-not said) (pr-str said)
                   (pr-str (mapv (fn [x] (cond-> {:lane (nm (:lane x)) :holds (:holds x) :fact (sf x) :stamp (:stamp x)}
                                           (contains? x :based-on) (assoc :based-on (if (map? (:based-on x)) (mapv (fn [[[[l _] i] s]] [(nm l) i s]) (:based-on x)) (:based-on x)))
                                           (contains? x :stale?) (assoc :stale? (:stale? x))
                                           (:left-out x) (assoc :left-out (:left-out x))))
                                 (:lanes said))))))))
(doseq [r @results :when (= 3 (:case r))]
  (doseq [t (if (= :l (:setting r)) [(:file-text-12 r) (:file-text-21 r)] [(:file-text r)])]
    (println (:setting r) "r1-added at" (str/index-of t "r1-added") "r2-added at" (str/index-of t "r2-added"))))
(println (pr-str (keys (:said (first (:raised (last @results)))))))

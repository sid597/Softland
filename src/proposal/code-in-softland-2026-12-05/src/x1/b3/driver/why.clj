(in-ns 'x1.b3.two-writers)
(let [r (nth other 2) base (:lane (:base @state)) lanes [(:shared r) base]
      fid (core/file-id (ctx) lanes the-file)
      got (core/read-points-at (ctx) lanes :part/of fid)
      ks (keys (:places got))
      ids (set (map :e (filter #(= :part/name (:k %)) (concat (:facts (:r1 r)) (:facts (:r2 r))))))]
  (println "type of :places" (type (:places got)) "count" (count ks))
  (println "new ids in points-at key order" (filterv #(ids (first %)) ks))
  (println "position in key order" (keep-indexed (fn [i k] (when (ids (first k)) i)) ks))
  (let [{:keys [places]} (core/read-lanes (ctx) lanes) es (core/entities places)]
    (println "type es" (type es) "new ids in es key order" (filterv ids (keys es)))
    (println "places vector order of new ids' :part/order" (keep-indexed (fn [i p] (let [[[e k] _] (if (map-entry? p) [(key p) (val p)] p)] (when (and (ids e) (= k :part/order)) [i e]))) places)))
  (println "hashes" (map (fn [e] [e (hash e) (hash [e :part/of])]) ids)))

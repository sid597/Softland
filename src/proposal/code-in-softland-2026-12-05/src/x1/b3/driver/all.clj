(in-ns 'x1.b3.two-writers)
(defn edits-in [n text]
  (let [ins (fn [chs] (every? #(str/includes? text %) (keep (fn [c] (or (:to c) (get-in c [:new :text]))) chs)))]
    {:r1-in? (ins (:r1 (cases n))) :r2-in? (ins (:r2 (cases n)))}))
(def results (atom []))
(def git-by (into {} (map (juxt :case identity) git-results)))
(doseq [n (range 1 7)]
  (doseq [held? (if (= n 3) [false] [false true])]
    (let [r (run-s n held?)] (swap! results conj (assoc r :edits (edits-in n (:file-text r)) :equals-git-merge? (= (:file-text r) (:merged-text (git-by n)))))))
  (let [r (run-l n)] (swap! results conj (assoc r :edits-12 (edits-in n (:file-text-12 r)) :edits-21 (edits-in n (:file-text-21 r))
                                               :equals-git-merge-12? (= (:file-text-12 r) (:merged-text (git-by n)))
                                               :equals-git-merge-21? (= (:file-text-21 r) (:merged-text (git-by n))))))
  (println "case" n "done" (java.util.Date.)) (flush))
(def once (replace-base-fact-once!))
(println (pr-str (dissoc once :said)))
(println (pr-str (:said once)))

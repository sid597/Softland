(require 'x1.b3.two-writers :reload)
(in-ns 'x1.b3.two-writers)
(println (setup!))
(defn edits-in [n text]
  (let [ins (fn [chs] (every? #(str/includes? text %) (keep (fn [c] (or (:to c) (get-in c [:new :text]))) chs)))]
    {:r1-in? (ins (:r1 (cases n))) :r2-in? (ins (:r2 (cases n)))}))
(def other (vec (for [[n held?] [[2 false] [2 true] [3 false] [6 false] [6 true]]]
                  (let [r (run-s n held? true)] (assoc r :edits (edits-in n (:file-text r)))))))
(doseq [r other]
  (println "----" (:case r) (:setting r) "r2-first")
  (println " R1" (:verdict (:r1 r)) (:reason (:r1 r)) (:stamp (:r1 r)) "replaces?" (boolean (some :replaces (:facts (:r1 r))))
           "| R2" (:verdict (:r2 r)) (:reason (:r2 r)) (:stamp (:r2 r)) "replaces?" (boolean (some :replaces (:facts (:r2 r)))))
  (println " edits" (:edits r) (:reads-as-clojure r) "tied" (:orders-tied (:parts r)))
  (when (= 3 (:case r))
    (let [t (:file-text r)
          lanes [(:shared r) (:lane (:base @state))]
          pf (core/project-file! (ctx) lanes the-file (str scratch "/trees/case-3-oo-one-file"))
          t2 (slurp (str scratch "/trees/case-3-oo-one-file/" the-file))]
      (println " project!: r1 at" (str/index-of t "r1-added") "r2 at" (str/index-of t "r2-added")
               "| project-file!: r1 at" (str/index-of t2 "r1-added") "r2 at" (str/index-of t2 "r2-added"))
      (println " new ids" (mapv (fn [f] [(:e f) (:v f)]) (filter #(= :part/name (:k %)) (concat (:facts (:r1 r)) (:facts (:r2 r)))))))))
(binding [*print-length* nil] (spit "/home/user/Softland/src/proposal/code-in-softland-2026-12-05/runs/two-writers/runs-r2-first.edn" (with-out-str (doseq [r other] (prn (dissoc r :file-text))))))

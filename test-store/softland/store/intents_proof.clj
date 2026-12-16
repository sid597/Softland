(ns softland.store.intents-proof
  "Proof of intents and of index folds, with no cluster
  (`softland.store.intents`). Each sentence is printed after PASSED or
  FAILED, then shown red once: the same check runs on a copy of the
  function under check with that one rule taken out, and must fail.

  Sentence 16 runs a stand-in worker against a stand-in line. The line
  keeps law 54's record of act ids before its judge: an id it holds answers
  the same act again and gives another thing a word, and changes nothing;
  a new id is judged, and here every result is taken. The call out is not
  deterministic: a worker that performs an intent twice gets two values."
  (:require [softland.store.intents :as intents]))

(def ^:private results (atom []))

(defn- holds? [check impl]
  (try (boolean (check impl))
       (catch Throwable t
         (println "   threw:" (.getName (class t)) (.getMessage t))
         false)))

(defn- sentence! [n text check red]
  (let [real {:open-intents intents/open-intents :result-act-id intents/result-act-id
              :take-entry intents/take-entry}
        ok (holds? check real)
        _ (println (if ok "PASSED" "FAILED") (str n ".") text)
        shown (binding [*out* (java.io.StringWriter.)] (not (holds? check (merge real red))))]
    (println (if shown "RED   " "FAILED") (str n ".")
             (if shown text (str "(the copy with the rule taken out passed) " text)))
    (swap! results conj (and ok shown))))

(def ^:private jobs [:part :jobs])
(def ^:private elsewhere [:part :other])
(def ^:private worker :agent.worker)
(def ^:private lane :lab)

(defn- intent-act [id place] {:sender :person.ann :place place
                              :starts [{:kind :row :id id :holds {:intent {:call :fetch :n id}}}]})
(defn- result-act [id intent-id place] {:sender worker :place place
                                        :starts [{:kind :row :id id :holds {:result-of intent-id}}]})

;; --------------------------------------------------------- 14. open intents

(defn- random-line [^java.util.Random r]
  (let [n (inc (.nextInt r 30))]
    (vec (for [i (range n)]
           {:verdict (if (< (.nextInt r 4) 3) :taken :refused)
            :act (if (.nextBoolean r)
                   (intent-act i (if (< (.nextInt r 4) 3) jobs elsewhere))
                   (result-act (+ 1000 i) (.nextInt r n) (if (< (.nextInt r 4) 3) jobs elsewhere)))}))))

(defn- spec-open
  "Open, said directly: a taken intent of the part that no taken row of the
  part names as its result."
  [line part]
  (let [taken-rows (for [e line :when (and (= :taken (:verdict e)) (= part (:place (:act e))))
                         row (:starts (:act e))]
                     row)]
    (vec (for [row taken-rows
               :when (contains? (:holds row) :intent)
               :when (not-any? #(= (:id row) (get-in % [:holds :result-of])) taken-rows)]
           row))))

(defn- check-14 [{:keys [open-intents]}]
  (let [r (java.util.Random. 14)]
    (every? (fn [_]
              (let [line (random-line r)
                    seen (atom #{})
                    opts {:intent? (fn [row] (swap! seen conj row) (contains? (:holds row) :intent))
                          :result-of (fn [row] (swap! seen conj row) (get-in row [:holds :result-of]))}
                    own-taken (set (for [e line :when (and (= :taken (:verdict e)) (= jobs (:place (:act e))))
                                         row (:starts (:act e))]
                                     row))]
                (and (= (spec-open line jobs) (open-intents opts line jobs))
                     (every? own-taken @seen))))
          (range 1000))))

(defn- fold-reading-every-verdict
  "Copy: the fold of intents without its reading only taken rows."
  [opts part]
  (let [{:keys [intent? result-of]} (merge intents/defaults opts)]
    (fn [acc entry]
      (if (= part (:place (:act entry)))
        (reduce (fn [acc row]
                  (cond-> acc
                    (intent? row) (update :intents conj row)
                    (some? (result-of row)) (update :answered conj (result-of row))))
                acc (intents/rows-of (:act entry)))
        acc))))

(defn- open-intents-by [fold]
  (fn [opts line part]
    (let [{:keys [intents answered]} (reduce (fold opts part) intents/no-intents line)]
      (filterv #(not (contains? answered (:id %))) intents))))

;; ------------------------------------------------------------ 15. result id

(defn- check-15 [{:keys [result-act-id]}]
  (let [ids (range 300)
        once (mapv #(result-act-id {} worker lane %) ids)
        again (mapv #(result-act-id {} worker lane %) ids)]
    (and (= once again)
         (= (count ids) (count (set once)))
         (not= (result-act-id {} worker lane 1) (result-act-id {} worker :another-lane 1))
         (not= (result-act-id {} worker lane 1) (result-act-id {} :agent.other lane 1)))))

(defn- result-id-from-a-fresh-pick
  "Copy: the result's id made from a pick of its own, not from the intent."
  [opts w l _intent-id]
  ((:id-from (merge intents/defaults opts)) w l (random-uuid)))

;; --------------------------------------------------------------- 16. worker

(defn- line-take
  "Law 54 before the judge, then a judge that takes every result. The line
  counts what it answered."
  [line id act]
  (let [kept (get-in line [:ids id])
        word (cond (nil? kept) :judged (= kept act) :again :else :used)]
    (cond-> (update-in line [:answers word] (fnil inc 0))
      (= :judged word) (-> (update :entries conj {:verdict :taken :act act})
                           (assoc-in [:ids id] act)))))

(defn- worker-step
  "One step of the worker. Its memory is nil after a start: it reads the
  open intents; then for each it performs the call and sends the result,
  sometimes twice. Gives [memory sent], `sent` the [id act] put in flight."
  [{:keys [open-intents result-act-id]} ^java.util.Random r line memory]
  (cond
    (nil? memory)
    [{:todo (open-intents {} (:entries line) jobs)} []]

    (empty? (:todo memory))
    [(assoc memory :done true) []]

    (nil? (:value memory))
    [(assoc memory :value (.nextInt r 1000000)) []]       ; the call out, not deterministic

    :else
    (let [intent (first (:todo memory))
          id (result-act-id {} worker lane (:id intent))
          act {:sender worker :place jobs
               :starts [{:kind :row :id id :holds {:result-of (:id intent) :value (:value memory)}}]}]
      [{:todo (rest (:todo memory))} (vec (repeat (if (< (.nextInt r 10) 3) 2 1) [id act]))])))

(defn- result-counts [line]
  (frequencies (for [e (:entries line) :when (= :taken (:verdict e))
                     row (:starts (:act e))
                     :let [i (get-in row [:holds :result-of])] :when (some? i)]
                 i)))

(defn- one-run
  "Intents arrive, results are in flight and land in any order, and the
  worker is stopped and started again at random steps, so it can read the
  line before its own result has landed and perform the call again. Gives
  the line once every intent has arrived, nothing is in flight and the
  worker has finished a pass that read the line after the last arrival; or
  nil if that never came."
  [impl ^java.util.Random r]
  (let [arriving (vec (for [i (range (inc (.nextInt r 6)))] (intent-act (+ 100 i) jobs)))]
    (loop [line {:entries [] :ids {}} arriving arriving flight [] memory nil ticks 0]
      (cond
        (< 20000 ticks) nil
        (and (empty? arriving) (empty? flight) (:done memory) (not (:late memory))) line
        (and (seq arriving) (zero? (.nextInt r 3)))
        (let [act (first arriving) id [:intent (get-in act [:starts 0 :id])]]
          (recur (line-take line id act) (rest arriving) flight (some-> memory (assoc :late true))
                 (inc ticks)))
        (and (seq flight) (zero? (.nextInt r 3)))
        (let [i (.nextInt r (count flight)) [id act] (nth flight i)]
          (recur (line-take line id act) arriving (into (subvec flight 0 i) (subvec flight (inc i)))
                 memory (inc ticks)))
        (< (.nextInt r 10) 3) (recur line arriving flight nil (inc ticks))  ; stopped and started again
        :else (let [[memory sent] (worker-step impl r line (when-not (or (:done memory) (:late memory))
                                                             memory))]
                (recur line arriving (into flight sent) memory (inc ticks)))))))

(defn- second-run-sends
  "A worker that is never stopped makes one pass over the line, and what it
  sends lands at once. Gives how many acts it sent."
  [impl ^java.util.Random r line]
  (loop [line line memory nil sends 0 ticks 0]
    (if (or (:done memory) (< 10000 ticks))
      sends
      (let [[memory sent] (worker-step impl r line memory)]
        (recur (reduce (fn [l [id act]] (line-take l id act)) line sent)
               memory (+ sends (count sent)) (inc ticks))))))

(defn- check-16 [impl]
  (let [answers (atom {})]
    (and (every? (fn [seed]
                   (let [r (java.util.Random. (long seed))
                         line (one-run impl r)
                         intent-ids (for [e (:entries line) row (:starts (:act e))
                                          :when (contains? (:holds row) :intent)]
                                      (:id row))]
                     (swap! answers #(merge-with + % (:answers line)))
                     (and line
                          (= (zipmap intent-ids (repeat 1)) (result-counts line))
                          (zero? (second-run-sends impl r line)))))
                 (range 1000))
         ;; the runs did send a result twice, the same and with another value
         (do (println "   what the line answered over the runs:" (pr-str @answers)) true)
         (pos? (get @answers :again 0))
         (pos? (get @answers :used 0)))))

;; ------------------------------------------------------------ 17. index folds

(defn- indexes []
  {:intents {:fold (intents/fold-intents {} jobs) :value intents/no-intents}
   :count   {:fold (fn [n _] (inc n)) :value 0}
   :boom    {:fold (fn [n _] (if (= 3 n) (throw (Exception. "a fold that throws")) (inc n)))
             :value 0}})

(defn- check-17 [{:keys [take-entry]}]
  (let [r (java.util.Random. 17)
        line (first (filter (fn [l] (< 4 (count (filter #(= :taken (:verdict %)) l))))
                            (repeatedly #(random-line r))))
        values (fn [ixs] (update-vals ixs #(dissoc % :fold)))
        run (fn [ixs] (reductions take-entry {:line [] :indexes ixs} line))
        with (vec (run (indexes)))
        without (vec (run (dissoc (indexes) :boom)))
        last-with (peek with)]
    (and ;; every write is in the line at the step it is taken, in both runs
         (every? true? (map (fn [a b i] (and (= (:line a) (:line b)) (= i (count (:line a)))))
                            with without (range)))
         (= line (:line last-with))
         ;; the thrower alone is stale, and it keeps the value it had
         (true? (get-in last-with [:indexes :boom :stale?]))
         (= 3 (get-in last-with [:indexes :boom :value]))
         (= (values (:indexes (peek without))) (values (dissoc (:indexes last-with) :boom)))
         (not-any? :stale? (vals (dissoc (:indexes last-with) :boom))))))

(defn- fold-indexes-that-throw
  "Copy: the folds without their catching a fold that throws."
  [indexes entry]
  (reduce-kv (fn [m k {:keys [fold value stale?] :as ix}]
               (assoc m k (if stale? ix (assoc ix :value (fold value entry)))))
             {} indexes))

(defn- take-entry-that-throws [{:keys [line indexes]} entry]
  {:line (conj line entry)
   :indexes (if (= :taken (:verdict entry)) (fold-indexes-that-throw indexes entry) indexes)})

(defn -main [& _]
  (sentence! 14 "An intent is open exactly when no taken row names it as its result, and the fold reads only taken rows of its own part."
             check-14 {:open-intents (open-intents-by fold-reading-every-verdict)})
  (sentence! 15 "A result's id is made from its intent's id: the same intent gives the same id, another intent another one."
             check-15 {:result-act-id result-id-from-a-fresh-pick})
  (sentence! 16 "A stand-in worker that is stopped and started again at every step, over 1,000 random runs, leaves exactly one taken result for each intent, and a second run over the same line sends nothing for an intent that has a taken result."
             check-16 {:open-intents (fn [opts line part]
                                       ((open-intents-by (fn [o p]
                                                           (let [f (intents/fold-intents o p)]
                                                             (fn [acc e] (assoc (f acc e) :answered #{})))))
                                        opts line part))})
  (sentence! 17 "An index fold that throws marks its own index stale, changes no other index, and neither refuses nor delays the write."
             check-17 {:take-entry take-entry-that-throws})
  (let [failed (count (remove true? @results))]
    (println (format "%d of %d sentences hold, each shown red" (- (count @results) failed) (count @results)))
    (shutdown-agents)
    (System/exit (if (zero? failed) 0 1))))

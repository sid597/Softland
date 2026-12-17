(ns softland.store.node-hand
  "The proofs' hand on a store that runs on a real node: a client process on
  the node's machine that sends acts through the door, for as long as told,
  and holds every table on every task to what the pure step makes of the two
  depots. It requires Rama, and launches nothing (`bin/store-node` does).

    ... -m softland.store.node-hand first-acts
    ... -m softland.store.node-hand acts <label> <acts of lanes>
    ... -m softland.store.node-hand traffic <label> <file> <pause in ms>
    ... -m softland.store.node-hand hold [<module name>]
    ... -m softland.store.node-hand answers
    ... -m softland.store.node-hand ahead <folder of a copy>
    ... -m softland.store.node-hand copy-in-the-wrong-order <new folder>

  `traffic` goes on until the file is there. Each label is lanes of its own,
  two on every task, so that each run's acts are new. `hold` ends with status 1
  when a table differs or an act waits. `answers` waits until every task
  answers a door's read. `copy-in-the-wrong-order` copies the base's depot and,
  5 seconds later, the lanes'."
  (:require [clojure.java.io :as io]
            [clojure.string :as str]
            [com.rpl.rama :as rama]
            [softland.store.cluster-hand :as cluster :refer [say]]
            [softland.store.depots-copy :as depots-copy]
            [softland.store.door :as door]
            [softland.store.gate.rules :as rules]
            [softland.store.hand :as hand]
            [softland.store.record.keys :as keys])
  (:import [java.time LocalTime]
           [java.util.concurrent ConcurrentLinkedQueue]))

(def store "softland.store.module/Store")
(def people (range 1 9))

(defn- clock [ms] (str (.truncatedTo (LocalTime/ofInstant (java.time.Instant/ofEpochMilli ms) (java.time.ZoneId/systemDefault)) java.time.temporal.ChronoUnit/MILLIS)))

(defn- open [cluster module-name]
  (cluster/open-module cluster module-name (:num-partitions (rama/foreign-object-info (rama/foreign-pstate cluster module-name "$$copy")))))

;; ------------------------------------------------------------ what she sends

(def ^:private base-sends
  "The base's first acts, then her people: their keys and their agents."
  (concat hand/first-acts
          (mapcat #(hand/her (hand/came-in %)) (rest people))
          (mapcat #(hand/her (hand/another-key % [% :phone]) (:record (hand/agent-of %))) people)))

(defn- lanes-of
  "Two lanes on every task, by people in turn."
  [tasks label]
  (loop [j 0 held {} out []]
    (if (= (* 2 tasks) (count out))
      out
      (let [l (hand/lane (inc (mod j 8)) [:node label j]) t (cluster/task-of tasks (:lane l))]
        (if (< (get held t 0) 2) (recur (inc j) (update held t (fnil inc 0)) (conj out l)) (recur (inc j) held out))))))

(defn- sender
  "Sends one act until its append is acked, the same act each time, and writes
  down `[began acked depot words]`."
  [m sent]
  (let [door (atom nil)
        the-door (fn [] (or @door (let [d (cluster/open-door m)] (if (:could-not d) d (reset! door d)))))]
    (fn [[act signed-in]]
      (let [began (System/currentTimeMillis)]
        (loop [words []]
          (let [d (the-door) r (if (:could-not d) d (door/send-act d act signed-in))]
            (if (:could-not r)
              (if (#{:find-the-module :append-cleanly :stamp-the-base-point :read-the-lanes-depot} (:could-not r))
                (do (Thread/sleep 50) (recur (conj words [(:could-not r) (:threw r)])))
                (throw (ex-info "the door turned an act away" r)))
              (do (.add ^ConcurrentLinkedQueue sent [began (System/currentTimeMillis) (if (= hand/base (:lane act)) :base :lanes) words]) r))))))))

(defn- answered!
  "Waits until each act has an answer, and gives how long it waited, in ms."
  [m acts]
  (let [q (rama/foreign-query (:ipc m) (:name m) "answer-by-act-id") began (System/currentTimeMillis)]
    (doseq [[lane id] acts]
      (or (cluster/until 900000 #(rama/foreign-invoke-query q lane id))
          (throw (ex-info "an act has no answer after 15 minutes" {:lane lane :act-id id}))))
    (- (System/currentTimeMillis) began)))

(defn- longest-still
  "The longest time in which no append was acked: `[ms from to]`."
  [acked]
  (reduce (fn [[ms _ _ :as most] [a b]] (if (< ms (- b a)) [(- b a) a b] most)) [0 0 0] (partition 2 1 (sort acked))))

(defn- said-of-sends [sent]
  (let [sent (vec sent) began (reduce min (map first sent)) ended (reduce max (map second sent))]
    (say "  " (count sent) "acts acked from" (clock began) "to" (clock ended) "=" (format "%.0f" (/ (count sent) (max 0.001 (/ (- ended began) 1000.0)))) "a second")
    (doseq [[depot xs] (group-by #(nth % 2) sent)
            :let [took (vec (sort (map (fn [[b a]] (- a b)) xs))) [ms from to] (longest-still (map second xs))]]
      (say "  " (name depot) ":" (count xs) "acts; one waited" (nth took (quot (count took) 2)) "ms at the median," (nth took (quot (* 99 (count took)) 100)) "ms for 99 in 100," (peek took) "ms at most;"
           "no append acked for" ms "ms at most, from" (clock from) "to" (clock to)))
    (when-let [words (seq (frequencies (mapcat #(nth % 3) sent)))] (say "   sends that the door could not do and that were sent again:" (pr-str (into {} words))))))

(defn- send-lanes!
  "Acts in this label's lanes from 8 threads, each with its own lanes, and
  changes of the base beside them, until `more?` says no of a round."
  [m label pause-ms more?]
  (let [lanes (lanes-of (:tasks m) label)
        sent (ConcurrentLinkedQueue.)
        send! (sender m sent)
        over? (atom false)
        changing (future
                   (loop [i 0]
                     (let [last? @over?]
                       (run! send! (apply hand/her (if (and (not last?) (= 9 (mod i 10)))
                                                     [(hand/another-key (inc (mod i 8)) [label i])]
                                                     (hand/policy-acts [:cap label i] [(hand/piece :cap {:counts :items-started :at-most (if (or last? (odd? i)) 100000 5)})]))))
                       (when (pos? pause-ms) (Thread/sleep (long pause-ms)))
                       (if last? (hand/id-of (second (hand/policy-acts [:cap label i] []))) (recur (inc i))))))
        lasts (doall (for [mine (partition-all (max 1 (quot (count lanes) 8)) lanes)]
                       (future
                         (doseq [l mine] (send! (first (hand/her (:make l)))))
                         (loop [i 0]
                           (when (more? i)
                             (doseq [l mine] (send! (first (hand/her (hand/traffic l i)))))
                             (when (pos? pause-ms) (Thread/sleep (long pause-ms)))
                             (recur (inc i))))
                         (mapv (fn [l] (let [a (hand/write l :last hand/part-b 1 :t label)] (send! (first (hand/her a))) [(:lane l) (hand/id-of a)])) mine))))
        last-acts (vec (mapcat deref lasts))]
    (reset! over? true)
    (let [last-of-the-base @changing]
      (said-of-sends sent)
      (say "   every lane's last act and the base's last were answered" (answered! m (conj last-acts [hand/base last-of-the-base])) "ms after the last append"))))

;; --------------------------------------------------------------- held to it

(defn- acts-of [depot-things] (filter :act-id (filter map? (apply concat depot-things))))

(defn- ahead
  "The lanes' things that name a base point later than the last that the
  base's things make."
  [base-things lanes-things]
  (let [made (cluster/remade base-things [] rules/editions-name)
        last-point (reduce max 0 (clojure.core/keys (get (:copy made) keys/point-key)))]
    [last-point (filterv #(< last-point (:base-point %)) (acts-of lanes-things))]))

(defn- said-of-ahead [[last-point acts]]
  (say "   the base's depot makes" last-point "base points; acts of lanes that name a later one:" (count acts)
       (if (seq acts) (str "in " (count (set (map :lane acts))) " lanes, up to point " (reduce max (map :base-point acts))) "")))

(defn- hold! [cluster module-name]
  (let [of-the-store (open cluster store)
        m (open cluster module-name)
        base-things (cluster/depot-things of-the-store "*microbatch-depot")
        lanes-things (cluster/depot-things of-the-store "*streaming-depot")
        lasts (for [things [base-things lanes-things] [_ xs] (group-by :lane (acts-of things)) :let [x (last xs)]] [(:lane x) (:act-id x)])
        [_ waits :as late] (ahead base-things lanes-things)
        never (set (map :lane waits))]
    (said-of-ahead late)
    (answered! m (remove (comp never first) lasts))
    (let [began (System/currentTimeMillis)
          tables (cluster/all-tables m)
          read (System/currentTimeMillis)
          made (cluster/remade base-things lanes-things rules/editions-name)
          differs (cluster/differ-from-remade tables made)
          off (concat (cluster/off-their-task (:tasks m) (:lanes tables)) (cluster/off-their-task (:tasks m) (:base tables)))
          on-tasks (map count lanes-things)]
      (say "  " (:tasks m) "tasks;" (reduce + on-tasks) "things in the lanes' depot," (apply min on-tasks) "to" (apply max on-tasks) "on a task;"
           (count (group-by :lane (acts-of lanes-things))) "lanes;" (reduce + (map count base-things)) "things in the base's")
      (say "   verdicts in the lanes:" (pr-str (frequencies (for [[_ rows] (:line (:lanes tables)) [_ r] rows] (let [v (:verdict r)] (if (= :taken v) v (second v)))))))
      (say "   rows read:" (pr-str (into {} (for [g [:lanes :base]] [g (into {} (for [t cluster/tables-of-a-gate] [t (reduce + (map #(if (and (map? %) (#{:line :things :runs :index} t)) (count %) 1) (vals (t (g tables)))))]))])))
           "in" (- read began) "ms; the pure step took" (- (System/currentTimeMillis) read) "ms")
      (say (if (and (empty? differs) (empty? off)) "HELD" "DIFFERS") (:name m) "- every table on every task against the pure step over the two depots:"
           (if (empty? differs) "no difference" (str (count differs) " differences: " (pr-str (take 12 differs)))))
      (when (seq off) (say "   lanes with a key on another task than their own:" (pr-str (take 5 off))))
      (and (empty? differs) (empty? off)))))

(defn -main [what & args]
  (say (str "== " what " " (str/join " " args) " at " (clock (System/currentTimeMillis))))
  (let [ok (try
             (if (= "ahead" what)
               (do (said-of-ahead (apply ahead (map #(depots-copy/copied (first args) %) ["*microbatch-depot" "*streaming-depot"]))) true)
               (with-open [cluster (rama/open-cluster-manager {"conductor.host" "localhost"})]
                 (case what
                   "first-acts" (let [m (open cluster store) sent (ConcurrentLinkedQueue.)]
                                  (run! (sender m sent) base-sends)
                                  (said-of-sends sent)
                                  (say "   answered after" (answered! m [[hand/base (hand/id-of (first (last base-sends)))]]) "ms") true)
                   "acts" (let [m (open cluster store) rounds (quot (parse-long (second args)) (* 2 (:tasks m)))]
                            (send-lanes! m (first args) 0 #(< % rounds)) true)
                   "traffic" (let [[label file pause] args]
                               (send-lanes! (open cluster store) label (parse-long pause) (fn [_] (not (.exists (io/file file))))) true)
                   "answers" (or (cluster/until 300000 #(let [m (open cluster store) q (rama/foreign-query cluster store "door-read")]
                                                        (every? (fn [l] (:base-point (rama/foreign-invoke-query q (:lane l)))) (lanes-of (:tasks m) "answers"))))
                                 (throw (ex-info "the store does not answer after 5 minutes" {})))
                   "copy-in-the-wrong-order" (let [[lanes base] depots-copy/depots]
                                                 ;; longer than a base point takes to reach the lanes' tasks (0.7 s)
                                                 (say (pr-str (depots-copy/copy! cluster store (first args)
                                                                                 {:in-order [base lanes]
                                                                                  :between-depots #(Thread/sleep 5000)}))) true)
                   "hold" (hold! cluster (or (first args) store)))))
             (catch Throwable t (say "THE RUN DID NOT REACH ITS END:" (str t) (pr-str (ex-data t))) (.printStackTrace t) false))]
    (shutdown-agents)
    (System/exit (if ok 0 1))))

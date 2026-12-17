(ns softland.store.cluster-hand
  "What the cluster proofs of the gates share: the launch of a module with
  the store's gates, its tables read task by task, its depots read back, the
  same things put through the pure step, and the two held together. It
  requires Rama. No check is in it.

  A table is read with Rama's client on each task, round the door's reads,
  so every key that is there is seen."
  (:require [clojure.set :as set]
            [com.rpl.rama :as rama]
            [com.rpl.rama.path :as path]
            [com.rpl.rama.test :as rtest]
            [softland.store.door :as door]
            [softland.store.gate.rules :as rules]
            [softland.store.hand :as hand]
            [softland.store.module.door-reads :as door-reads]
            [softland.store.record.in-memory :as mem]
            [softland.store.record.keys :as keys]))

(def ^:private started (System/currentTimeMillis))

(defn say [& xs] (apply println xs) (flush))
(defn at-second "Seconds since this process began its proof." [] (quot (- (System/currentTimeMillis) (long started)) 1000))

(defn until
  "Polls `f` until it gives a truth or the time is up: the truth, or nil. A
  throw counts as no."
  [timeout-ms f]
  (let [end (+ (System/currentTimeMillis) (long timeout-ms))]
    (loop []
      (or (try (f) (catch Throwable _ nil))
          (when (< (System/currentTimeMillis) end) (Thread/sleep 20) (recur))))))

(defmacro with-vars
  "`body` with the root of each var altered, on every thread of the process,
  the module's among them; set back after. `[var value ...]`."
  [bindings & body]
  (let [pairs (partition 2 bindings) was (map (fn [_] (gensym "was")) pairs)]
    `(let [~@(mapcat (fn [[v _] w] [w `(var-get ~v)]) pairs was)]
       (try
         ~@(map (fn [[v x]] `(alter-var-root ~v (constantly ~x))) pairs)
         ~@body
         (finally ~@(map (fn [[v _] w] `(alter-var-root ~v (constantly ~w))) pairs was))))))

;; ------------------------------------------------------------- the module

(defn task-of "The task of a lane." [tasks lane] (mod (hash lane) tasks))

(defn open-module
  "What the proofs hold of a launched module: its name, its tasks, and for
  each task a key that Rama sends to it."
  [ipc module-name tasks]
  {:ipc ipc :name module-name :tasks tasks :pkeys (vec (rtest/gen-hashing-index-keys tasks))})

(defn launch! [ipc module config]
  (rtest/launch-module! ipc module config)
  (open-module ipc (rama/get-module-name module) (:tasks config)))

(defn open-door [{:keys [ipc name]} & [given]]
  (door/open ipc name (merge {:base-point (door-reads/base-point-reader ipc name) :read-every-ms 5} given)))

(defn batches-done!
  "Waits until the base's gate has read `n` things."
  [{:keys [ipc name]} n]
  (rtest/wait-for-microbatch-processed-count ipc name "microbatch-gate" n 600000))

;; ------------------------------------------------------------- the depots

(defn depot-things
  "Every thing of a depot, one vector for each partition, in its order."
  [{:keys [ipc name]} depot-name]
  (let [depot (rama/foreign-depot ipc name depot-name)]
    (mapv (fn [p]
            (let [{:keys [start-offset end-offset]} (rama/foreign-depot-partition-info depot p)]
              (loop [from start-offset out []]
                (if (< from end-offset)
                  (let [to (min end-offset (+ from 500))]
                    (recur to (into out (rama/foreign-depot-read depot p from to))))
                  out))))
          (range (:num-partitions (rama/foreign-object-info depot))))))

(defn depot-ends [{:keys [ipc name]} depot-name]
  (let [depot (rama/foreign-depot ipc name depot-name)]
    (mapv #(:end-offset (rama/foreign-depot-partition-info depot %)) (range (:num-partitions (rama/foreign-object-info depot))))))

;; ------------------------------------------------------------- the tables

(def tables-of-a-gate [:ids :line :things :entries :runs :index])

(def ^:private how-deep {:ids 0 :entries 0 :line 1 :things 1 :runs 1 :copy 1 :waiting 1 :waiting-lanes 1 :index 2})

(defn table-on
  "Everything one table holds on one task: a map from its top-level key."
  [{:keys [ipc name pkeys]} table-name table task]
  (let [ps (rama/foreign-pstate ipc name table-name)
        at {:pkey (nth pkeys task)}]
    (case (long (how-deep table))
      0 (into {} (rama/foreign-select [path/ALL] ps at))
      1 (reduce (fn [m [k [n v]]] (assoc-in m [k n] v)) {}
                (rama/foreign-select [path/ALL (path/collect-one path/FIRST) path/LAST path/ALL] ps at))
      2 (reduce (fn [m [k cell [n v]]] (assoc-in m [k cell n] v)) {}
                (rama/foreign-select [path/ALL (path/collect-one path/FIRST) path/LAST path/ALL (path/collect-one path/FIRST) path/LAST path/ALL] ps at)))))

(defn- stray-key? [k] (.startsWith ^String k "strays "))

(defn gate-tables
  "The six tables of a gate (\"streaming\" or \"microbatch\"), every task
  together, and under `:on` the tasks that hold each lane's keys. A count of
  strays is summed over the tasks."
  [{:keys [tasks] :as m} gate]
  (let [got (doall (pmap (fn [[table task]] [table task (table-on m (str "$$" gate "-" (name table)) table task)])
                         (for [table tables-of-a-gate task (range tasks)] [table task])))]
    (assoc (into {} (for [table tables-of-a-gate]
                      [table (apply merge-with (fn [a b] (if (number? a) (+ a b) (merge a b))) {} (keep (fn [[t _ x]] (when (= t table) x)) got))]))
           :on (reduce (fn [m [_ task x]]
                         (reduce (fn [m k] (if (stray-key? k) m (update m (subs k 0 36) (fnil conj #{}) task))) m (keys x)))
                       {} got))))

(defn copies "The copy of the base on each task." [{:keys [tasks] :as m}]
  (vec (pmap #(table-on m "$$copy" :copy %) (range tasks))))

(defn waiting
  "What waits at the lanes' gate, on every task: the things of each lane that
  has some, and the lanes that the gate would look at."
  [{:keys [tasks] :as m}]
  (reduce (fn [got task] (-> got (update :things merge (table-on m "$$streaming-waiting" :waiting task))
                             (update :lanes into (clojure.core/keys (get (table-on m "$$streaming-waiting-lanes" :waiting-lanes task) "lanes")))))
          {:things {} :lanes #{}} (range tasks)))

(defn all-tables [m]
  {:lanes (gate-tables m "streaming") :base (gate-tables m "microbatch") :copies (copies m) :waiting (waiting m)})

;; ------------------------------------------- what the pure step makes of them

(defn remade
  "The same tables as the pure step makes them of the same things: the
  base's things in their order, then each partition of the lanes' depot
  against the base's whole copy."
  [base-things lanes-things rules-named]
  (let [base (hand/made-of (rules/gate rules-named true) (apply concat base-things))
        lanes (hand/made-of (assoc mem/empty-record :copy (:copy base)) (rules/gate rules-named false) (apply concat lanes-things))
        tables (fn [r] (dissoc (hand/tables-of r) :copy))]
    {:lanes (tables lanes) :base (tables base) :copy (:copy (hand/tables-of base))}))

(defn differences
  "Where two maps of tables differ: `[table key]`, the first few."
  [a b tables]
  (vec (for [t tables
             :let [x (get a t) y (get b t)]
             :when (not= x y)
             k (take 3 (filter #(not= (get x %) (get y %)) (set/union (set (keys x)) (set (keys y)))))]
         [t k])))

(defn strays
  "The counts of things with no line, by their keys."
  [tables]
  (into {} (filter #(stray-key? (key %)) (:entries tables))))

(defn- no-strays [tables] (update tables :entries (fn [es] (into {} (remove #(stray-key? (key %))) es))))

(defn differ-from-remade
  "Where the module's tables are not what the pure step makes, and the lanes
  in which an act still waits. The count of
  strays is \"at least\" (`softland.store.module`), so it is held to that."
  [tables made]
  (vec (concat (map #(into [:lanes] %) (differences (no-strays (:lanes tables)) (no-strays (:lanes made)) tables-of-a-gate))
               (map #(into [:base] %) (differences (no-strays (:base tables)) (no-strays (:base made)) tables-of-a-gate))
               (for [gate [:lanes :base] [k n] (strays (gate made)) :when (< (get (strays (gate tables)) k 0) n)] [gate :strays k])
               (for [[task copy] (map-indexed vector (:copies tables)) :when (not= copy (:copy made))
                     d (take 2 (differences {:copy copy} {:copy (:copy made)} [:copy]))]
                 (into [:copy-on task] d))
               (for [lane (set (concat (clojure.core/keys (:things (:waiting tables))) (:lanes (:waiting tables))))] [:waits lane]))))

(defn off-their-task
  "The lanes of a gate with a key on another task than their own."
  [tasks gate-tables]
  (vec (remove (fn [[lane on]] (= on #{(task-of tasks (parse-uuid lane))})) (:on gate-tables))))

(defn line-rows "The rows of one lane's line, in order." [gate-tables lane]
  (mapv val (sort-by key (get-in gate-tables [:line (keys/lane-text lane)]))))

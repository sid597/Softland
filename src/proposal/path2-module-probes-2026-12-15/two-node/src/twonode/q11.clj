(ns twonode.q11
  "Question 11 of `src-store/OPEN-QUESTIONS-rama.md`, on a cluster with two
  copies of each task: can a batch of a stream topology fail with no restart
  of its worker, and what then happens to the order of a lane's acts.

  One run is one launch of the stand-in `Q11` (the lanes' gate with a line
  written to a file of its worker for every attempt of an act), one fault,
  and the reading afterwards:

    clojure -M:q11 <tasks> <scenario> <seconds> <label> [<module options>]

  Scenarios. The fault always falls on the second node (n3-sup2):

    none   no fault
    fp     every leader moved to the first node first (`rama disallowLeaders`),
           then the second node's worker process stopped (SIGSTOP) for
           <seconds> and continued: the followers stop answering and no
           leader is touched. A supervisor kills a worker that has not
           reported for 10 s, so a longer stop ends as a kill
    fk     every leader on the first node, then the second node's worker
           killed (kill -9): the followers die, the supervisor starts them again
    np     leaders as Rama balanced them (one task group led on each node),
           then the second node's worker stopped for <seconds>: one group
           loses its follower and the other's leader stands still
    nk     leaders balanced, then the second node's worker killed: one group
           loses its follower, the other its leader

  Two lanes on every task. One sender for each lane appends acts one after
  the other, each with `:append-ack`, so that the depot's order of a lane's
  acts is the sender's and many acts are in flight in the lanes' gate. An
  append that throws is sent again with the same id.

  What is read afterwards, for each lane: the depot's partition (the order
  that counts), every answer (the number the gate gave the act), and the
  workers' files of attempts. The order is KEPT when the k-th act of the
  lane in the depot's order, repeats left out, holds the number k."
  (:require [clojure.java.io :as io]
            [clojure.java.shell :as shell]
            [clojure.string :as str]
            [com.rpl.rama :refer :all]
            [com.rpl.rama.path :refer :all]
            [twonode.hand :as h]
            [twonode.module :as mod]))

(def nodes-dir "/mnt/data/projects/research/softland/path2-module/two-node/nodes/")
(def node-1 "n3-sup1")
(def node-2 "n3-sup2")
;; the supervisors' ids, as the conductor's log names them; `-main` reads
;; them again from the conductor's log so that a new cluster needs no edit
(defn supervisor-id
  "The id of the supervisor in a node's container: its log names the first
  eight characters, the conductor's log the whole."
  [node]
  (let [short (second (re-find #"\[Supervisor ([0-9a-f]{8})-" (slurp (str nodes-dir node "/logs/supervisor.log"))))
        whole (re-find (re-pattern (str short "-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}"))
                       (slurp (str nodes-dir "n3-conductor/logs/conductor.log")))]
    (or whole (throw (ex-info "no supervisor id found" {:node node :short short})))))

;; ---- the workers' files -----------------------------------------------------------

(defn attempts
  "Every line of every worker's file of attempts whose lane begins with
  `prefix`, as maps, in each file's order."
  [prefix]
  (vec
   (for [node h/nodes
         ^java.io.File f (.listFiles (io/file (str nodes-dir node "/logs")))
         :when (str/starts-with? (.getName f) "q11-attempts-")
         :let [pid (re-find #"\d+" (.getName f))]
         line (str/split-lines (slurp f))
         :let [[ns ms task lane id kind n] (str/split line #" ")]
         :when (and lane (str/starts-with? lane prefix))]
     {:node node :pid pid :ns (Long/parseLong ns) :ms (Long/parseLong ms) :task (Long/parseLong task)
      :lane lane :id id :new? (= kind "new") :n (Long/parseLong n)})))

(defn log-sizes []
  (into {} (for [node h/nodes
                 ^java.io.File f (.listFiles (io/file (str nodes-dir node "/logs")))
                 :when (re-find #"^worker-\d+\.log$" (.getName f))]
             [(.getPath f) (.length f)])))

(defn new-warnings
  "The WARN and ERROR lines that the workers' logs gained since `before`,
  as [node, logger and the start of the message] -> how many."
  [before]
  (frequencies
   (for [[path size] (log-sizes)
         :let [from (get before path 0)
               text (with-open [r (java.io.RandomAccessFile. ^String path "r")]
                      (.seek r from)
                      (let [b (byte-array (- size from))] (.readFully r b) (String. b "UTF-8")))
               node (second (re-find #"nodes/([^/]+)/logs" path))]
         line (str/split-lines text)
         :let [[_ level logger msg] (re-find #"^\d\d-\d\d [\d:.]+ (WARN|ERROR)\s+\[[^\]]*\] (\S+) - (.*)$" line)]
         :when level]
     [node level (str logger " - " (subs msg 0 (min 110 (count msg))))])))

;; ---- the lanes and their senders ---------------------------------------------------

(defn lanes-by-task
  "Gives task -> `per-task` lane names that begin with `prefix` and land on it."
  [m prefix per-task]
  (let [want (count (h/tasks-of m))]
    (loop [i 0 got (sorted-map)]
      (if (and (= want (count got)) (every? #(= per-task (count %)) (vals got)))
        got
        (let [lane (str prefix i)
              t (long (foreign-select-one (keypath "task") (:here m) {:pkey lane}))]
          (recur (inc i) (if (< (count (get got t [])) per-task) (update got t (fnil conj []) lane) got)))))))

(defn sender
  "A thread that appends the lane's acts one after the other, each with
  :append-ack, until `stop` holds true. An append that throws is sent again
  with the same id after 100 ms. Gives what it saw."
  [m lane stop]
  (future
    (loop [s 1 threw 0 kinds {} slowest 0.0 slow []]
      (if @stop
        {:lane lane :acked (dec s) :threw threw :kinds kinds :slowest slowest :slow slow}
        (let [rec {:lane lane :id (str lane "/" s) :stamp 0 :key "k-00"}
              a (System/nanoTime)
              [n-threw kinds] (loop [k 0 kinds kinds]
                                (let [r (try (foreign-append! (:acts m) rec :append-ack) nil
                                             (catch Throwable t (.getName (class t))))]
                                  (if (nil? r)
                                    [k kinds]
                                    (do (Thread/sleep 100)
                                        (if (or @stop (> k 6000))
                                          (throw (ex-info "an append never got through" {:lane lane :s s :kind r}))
                                          (recur (inc k) (update kinds r (fnil inc 0))))))))
              d (h/ms-since a)]
          (recur (inc s) (+ threw n-threw) kinds (max slowest d)
                 (if (> d 500) (conj slow [(System/currentTimeMillis) (long d)]) slow)))))))

(defn leaders
  "Sends one act with :ack to a lane of its own on every task and reads the
  workers' files: task -> the node whose worker ran it. `round` must be a
  name that no earlier run used: the files of earlier runs stay in the
  folders, and a lane's name is all that tells their lines apart (the first
  two runs of 16 December named these lanes alike, and their lines on who
  leads are wrong)."
  [m round]
  (let [prefix (str "who-" round "-")
        lanes (lanes-by-task m prefix 1)]
    (doseq [[_ [lane]] lanes]
      (h/append-act! m {:lane lane :id (str lane "/1") :stamp 0 :key "k-00"} :ack 600))
    (Thread/sleep 300)
    (into (sorted-map) (for [a (attempts prefix) :when (:new? a)] [(:task a) (:node a)]))))

;; ---- the reading -------------------------------------------------------------------

(defn depot-by-lane
  "Reads every partition of the acts' depot. Gives lane -> the ids in the
  depot's order, repeats included, for the lanes that begin with `prefix`."
  [m prefix]
  (let [n (:num-partitions (foreign-object-info (:acts m)))]
    (apply merge-with into
           (for [p (range n)
                 :let [{:keys [start-offset end-offset]} (foreign-depot-partition-info (:acts m) p)]
                 ;; a read may give fewer records than it was asked for:
                 ;; go on from what it gave
                 rec (loop [o start-offset acc []]
                       (if (>= o end-offset)
                         acc
                         (let [recs (vec (foreign-depot-read (:acts m) p o (min end-offset (+ o 1000))))]
                           (when (empty? recs)
                             (throw (ex-info "a read of the depot gave nothing" {:partition p :offset o :end end-offset})))
                           (recur (+ o (count recs)) (into acc recs)))))
                 :when (str/starts-with? (str (:lane rec)) prefix)]
             {(:lane rec) [(:id rec)]}))))

(defn read-lane
  "Holds one lane's answers against the depot's order of its acts."
  [m lane depot-ids atts]
  (let [firsts (vec (distinct depot-ids))
        answers (into {} (for [ids (partition-all 400 firsts)
                               id ids]
                           [id (foreign-select-one (keypath id) (:answers m) {:pkey lane})]))
        ns (mapv #(:n (get answers %)) firsts)
        wrong (first (keep-indexed (fn [k n] (when (not= n (inc k)) [(inc k) (nth firsts k) n])) ns))
        new-by-id (frequencies (map :id (filter :new? atts)))
        index (zipmap firsts (range))
        news (map #(get index (:id %)) (sort-by (juxt :ms :ns) (filter :new? atts)))
        backs (keep (fn [[a b]] (when (and a b (< b a)) (- a b))) (partition 2 1 news))]
    {:lane lane
     :in-depot (count firsts)
     :repeats (- (count depot-ids) (count firsts))
     :answered (count (filter some? ns))
     :kept? (nil? wrong)
     :first-wrong wrong
     :dropped (reduce + (map dec (filter #(> % 1) (vals new-by-id))))
     :ids-dropped (count (filter #(> % 1) (vals new-by-id)))
     :most-attempts (if (seq new-by-id) (apply max (vals new-by-id)) 0)
     :seen-again (count (remove :new? atts))
     :backs (count backs)
     :furthest-back (if (seq backs) (apply max backs) 0)}))

(defn -main [tasks scenario seconds label & [module-options]]
  (let [tasks (Long/parseLong tasks) seconds (Long/parseLong seconds)
        module-name (get-module-name mod/Q11)
        run-id (str label "-" (System/currentTimeMillis))
        prefix (str "q-" run-id "-")
        one-leader? (contains? #{"fp" "fk"} scenario)
        sup2 (supervisor-id node-2)]
    (h/run-probe!
     (str "n3-q11-" label)
     (fn []
       (h/say "QUESTION 11," label ". Rama 1.6.0, two nodes, two copies of each task." tasks "tasks, 2 threads, 1 worker."
              "Scenario" scenario (str "(" seconds " s).") "Module options:" (or module-options "Rama's defaults") ".")
       (when (seq (h/all-workers))
         (throw (ex-info "the cluster holds a module already" {:workers (h/all-workers)})))
       (apply h/launch! "twonode.module/Q11" module-name tasks 2 1
              (if module-options ["--moduleOptions" module-options] []))
       (try
         (let [m (h/open-module module-name)
               _ (when one-leader?
                   (h/say "   rama disallowLeaders" sup2 "(the supervisor of" node-2 "):"
                          (str/trim (last (str/split-lines (h/rama! "disallowLeaders" sup2)))))
                   (or (h/wait-until 120000 2000
                                     (let [round (atom 0)]
                                       #(let [led (leaders m (str run-id "-" (swap! round inc)))]
                                          (and (= tasks (count led)) (every? #{node-1} (vals led))))))
                       (throw (ex-info "the leaders did not all move to the first node" {}))))
               led (leaders m (str run-id "-before"))
               _ (h/say "   Which node leads each task before the fault:" (pr-str (frequencies (vals led))) "; in full:" (pr-str led))
               lanes (lanes-by-task m prefix 2)
               all-lanes (vec (mapcat val lanes))
               pids-before (h/all-workers)
               logs-before (log-sizes)
               stop (atom false)
               senders (mapv #(sender m % stop) all-lanes)
               _ (Thread/sleep 3000)
               _ (h/say-load "the fault")
               t-fault (System/currentTimeMillis)
               _ (case scenario
                   "none" nil
                   ;; SIGSTOP to the worker alone: its supervisor and the
                   ;; node go on, the worker answers nobody
                   ("fp" "np") (let [pids (h/worker-pids node-2)]
                                 (doseq [pid pids] (h/sh! "docker" "exec" node-2 "kill" "-STOP" (str pid)))
                                 (Thread/sleep (* 1000 seconds))
                                 (doseq [pid pids] (shell/sh "docker" "exec" node-2 "kill" "-CONT" (str pid))))
                   ("fk" "nk") (doseq [pid (h/worker-pids node-2)]
                                 (h/sh! "docker" "exec" node-2 "kill" "-9" (str pid))))
               t-healed (System/currentTimeMillis)
               _ (Thread/sleep (if (contains? #{"fk" "nk"} scenario) (* 1000 (max seconds 30)) 10000))
               _ (reset! stop true)
               sent (mapv deref senders)
               acked (into {} (map (juxt :lane :acked) sent))
               settled (h/wait-until 240000 250
                                     #(every? (fn [lane] (>= (or (foreign-select-one (keypath lane) (:last m) {:pkey lane}) 0)
                                                             (get acked lane)))
                                              all-lanes))
               _ (Thread/sleep 1500)
               pids-after (h/all-workers)
               led-after (leaders m (str run-id "-after"))
               depot (depot-by-lane m prefix)
               atts (group-by :lane (attempts prefix))
               rows (mapv #(read-lane m % (get depot % []) (get atts % [])) all-lanes)
               by-leader (fn [node] (filter #(= node (get led (first (keep (fn [[t ls]] (when (some #{(:lane %)} ls) t)) lanes)))) rows))
               slow (sort (mapcat :slow sent))]
           (h/say (format "   The fault began at %d and was over at %d (wall-clock ms); the senders stopped %.1f s after its beginning."
                          t-fault t-healed (/ (- (System/currentTimeMillis) t-fault) 1000.0)))
           (h/say "   The workers before:" (pr-str pids-before) "; after:" (pr-str pids-after)
                  (if (= (set pids-before) (set pids-after)) "(the same processes: no worker was started again)" "(NOT the same processes)") ".")
           (h/say "   Which node leads each task after:" (pr-str (frequencies (vals led-after))) ".")
           (h/say (format "   The senders: %d lanes, %,d acts with their append acknowledged; appends that threw and were sent again: %d %s; the slowest append: %.0f ms; appends slower than 0.5 s: %d%s."
                          (count sent) (reduce + (map :acked sent)) (reduce + (map :threw sent))
                          (pr-str (apply merge-with + (map :kinds sent)))
                          (apply max (map :slowest sent)) (count slow)
                          (if (seq slow) (format " (the first %.1f s after the fault began, the last %.1f s after)"
                                                 (/ (- (- (ffirst slow) (second (first slow))) t-fault) 1000.0)
                                                 (/ (- (first (last slow)) t-fault) 1000.0)) "")))
           (h/say "   Every acknowledged act had its answer within the wait:" (if settled "yes" "NO") ".")
           (doseq [[node rs] [[node-1 (by-leader node-1)] [node-2 (by-leader node-2)]] :when (seq rs)]
             (h/say (format "   Lanes whose task was led on %s before the fault: %d. Acts in the depot: %,d (and %d repeats); with an answer: %,d. ORDER KEPT (the k-th act of the lane in the depot's order holds the number k): %d of %d lanes%s. Attempts whose rows were dropped (an act that ran as new more than once): %d, over %d acts, the most attempts of one act %d; attempts of an act that already had its answer: %d; times the gate stepped back to an earlier act of a lane: %d, the furthest %d acts back."
                            node (count rs) (reduce + (map :in-depot rs)) (reduce + (map :repeats rs)) (reduce + (map :answered rs))
                            (count (filter :kept? rs)) (count rs)
                            (if-let [w (first (keep :first-wrong rs))] (str " (FIRST WRONG: " (pr-str w) ")") "")
                            (reduce + (map :dropped rs)) (reduce + (map :ids-dropped rs)) (apply max (map :most-attempts rs))
                            (reduce + (map :seen-again rs)) (reduce + (map :backs rs)) (apply max (map :furthest-back rs)))))
           (let [warns (sort-by (comp - val) (new-warnings logs-before))]
             (h/say "   WARN and ERROR lines that the workers' logs gained:" (reduce + (map val warns)) ", of" (count warns) "kinds. The most frequent:")
             (doseq [[[node level msg] n] (take 14 warns)]
               (h/say (format "      %5d  %s %s  %s" n node level msg)))))
         (finally
           (when one-leader?
             (h/say "   rama allowLeaders:" (str/trim (last (str/split-lines (h/rama! "allowLeaders" sup2))))))
           (doseq [pid (h/worker-pids node-2)] (shell/sh "docker" "exec" node-2 "kill" "-CONT" (str pid)))
           (h/say (format "   The destroy: %.1f s." (h/destroy! module-name)))))
       (h/say "END of question 11," label ".")))))

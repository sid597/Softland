(ns twonode.hand
  "The hand of the two-node probe: a client process on the host that deploys
  a module to the cluster of ./cluster.sh through the rama CLI in the
  conductor's container, feeds it, reads it, and looks at the worker
  processes in the two supervisors' containers.

  It is `probe.gate`'s hand for a cluster that is not in this process: no
  journal, no test namespace."
  (:require [clojure.java.io :as io]
            [clojure.java.shell :as shell]
            [clojure.string :as str]
            [com.rpl.rama :refer :all]
            [com.rpl.rama.path :refer :all]
            [twonode.module :as mod]))

(def conductor-host "172.30.77.10")
(def conductor-container "n3-conductor")
(def nodes ["n3-sup1" "n3-sup2"])
(def jar "/jars/twonode.jar")
(def logs-dir "/mnt/data/projects/research/softland/path2-module/logs/")
(def worker-class "rpl.rama.distributed.daemon.worker")

;; ---- the log ------------------------------------------------------------------

(defonce log-writer (atom nil))

(defn say [& parts]
  (let [line (str/join " " parts)]
    (println (str "PROBE " line))
    (when-let [^java.io.Writer w @log-writer]
      (locking w (.write w line) (.write w "\n") (.flush w)))))

(defn proc-lines
  "The lines of a file of /proc (`slurp` fails on one)."
  [path]
  (java.nio.file.Files/readAllLines (java.nio.file.Paths/get ^String path (make-array String 0))))

(defn load-now
  "The machine's load: the 1-minute and 5-minute averages and the count of
  runnable threads, as /proc/loadavg gives them."
  []
  (let [[a b _ r] (str/split (first (proc-lines "/proc/loadavg")) #"\s+")]
    (str a " " b " (" r ")")))

(defn say-load [what] (say (format "   [the machine's load at %s: %s, at %s]" what (load-now) (str (java.time.LocalTime/now)))))

(defn run-probe!
  "Takes the name of the log file and a function of no arguments that is the
  probe. Runs it and ends the JVM: status 0 when the probe reached its end,
  1 when something threw."
  [log-name probe]
  (let [path (str logs-dir log-name ".log")]
    (io/make-parents path)
    (reset! log-writer (io/writer path))
    (let [status (try (probe) 0
                      (catch Throwable t
                        (say "THE RUN DID NOT REACH ITS END:" (str t))
                        (.printStackTrace t)
                        1))]
      (when-let [^java.io.Writer w @log-writer] (.close w))
      (shutdown-agents)
      (System/exit status))))

;; ---- numbers ------------------------------------------------------------------

(defn median [xs] (let [v (vec (sort xs))] (if (seq v) (nth v (quot (count v) 2)) 0)))
(defn pct [xs q] (let [v (vec (sort xs))] (if (seq v) (nth v (min (dec (count v)) (long (* q (count v))))) 0)))
(defn ms-since [t0] (/ (- (System/nanoTime) t0) 1e6))
(defn s-since [t0] (/ (- (System/nanoTime) t0) 1e9))

(defn retrying
  "Calls `f` until it does not throw, at most `tries` times, `pause-ms`
  apart."
  [tries pause-ms f]
  (loop [i 1]
    (let [r (try {:ok (f)} (catch Throwable t (when (>= i tries) (throw t)) nil))]
      (if r (:ok r) (do (Thread/sleep (long pause-ms)) (recur (inc i)))))))

(defn wait-until
  "Polls `f` every `pause-ms` until it gives a truth or `timeout-ms` has
  passed. Gives the truth, or nil."
  [timeout-ms pause-ms f]
  (let [end (+ (System/currentTimeMillis) timeout-ms)]
    (loop []
      (or (try (f) (catch Throwable _ nil))
          (when (< (System/currentTimeMillis) end)
            (Thread/sleep (long pause-ms))
            (recur))))))

;; ---- the cluster, from outside ------------------------------------------------

(defn sh! [& args]
  (let [r (apply shell/sh args)]
    (when-not (zero? (:exit r))
      (throw (ex-info (str "command failed: " (str/join " " args)) (select-keys r [:exit :err :out]))))
    (:out r)))

(defn rama!
  "Runs the rama CLI in the conductor's container. Gives its output."
  [& args]
  (apply sh! "docker" "exec" conductor-container "./rama" args))

(defn worker-pids
  "The pids of the worker processes in one supervisor's container."
  [node]
  (let [r (shell/sh "docker" "exec" node "pgrep" "-f" worker-class)]
    (mapv #(Long/parseLong %) (remove str/blank? (str/split-lines (:out r))))))

(defn all-workers [] (vec (for [n nodes, p (worker-pids n)] [n p])))

(defn worker-mem
  "Runs the collector in one worker three times, then gives its resident
  memory and heap in use, in MiB, and its number of threads. When the
  worker runs with native memory tracking, also what the JVM counts as
  `Other`, committed: direct buffers are there, and Rama takes one for each
  partition of a table."
  [node pid]
  (dotimes [_ 3]
    (shell/sh "docker" "exec" node "jcmd" (str pid) "GC.run")
    (Thread/sleep 300))
  (let [status (:out (shell/sh "docker" "exec" node "cat" (str "/proc/" pid "/status")))
        field (fn [k] (some (fn [l] (when (str/starts-with? l k) (Long/parseLong (re-find #"\d+" l)))) (str/split-lines status)))
        heap (:out (shell/sh "docker" "exec" node "jcmd" (str pid) "GC.heap_info"))
        used (some->> (re-find #"used (\d+)K" heap) second Long/parseLong)
        nmt (:out (shell/sh "docker" "exec" node "jcmd" (str pid) "VM.native_memory" "summary"))
        other (some->> (re-find #"Other \(reserved=\d+KB, committed=(\d+)KB" nmt) second Long/parseLong)]
    {:node node :pid pid
     :rss (/ (or (field "VmRSS:") 0) 1024.0)
     :heap (/ (or used 0) 1024.0)
     :direct (when other (/ other 1024.0))
     :threads (field "Threads:")}))

(defn say-mem
  "Says the memory of every worker, and gives what it measured."
  [label]
  (let [ms (mapv (fn [[n p]] (worker-mem n p)) (all-workers))]
    (say (format "   %s: %s. Both workers together: resident %.0f MiB, heap in use %.0f MiB."
                 label
                 (str/join "; " (for [{:keys [node pid rss heap direct threads]} ms]
                                  (format "the worker on %s (pid %d): resident %.0f MiB, heap in use %.0f MiB, outside the heap in buffers %s, threads %d"
                                          node pid rss heap (if direct (format "%.0f MiB" direct) "(not tracked)") threads)))
                 (reduce + (map :rss ms)) (reduce + (map :heap ms))))
    ms))

;; ---- a module, from a client ----------------------------------------------------

(defonce manager (delay (open-cluster-manager {"conductor.host" conductor-host})))

(defn- pkeys-by-task
  "Gives task -> a partitioning key that lands on it, for every task."
  [mgr module-name]
  (let [here (foreign-pstate mgr module-name "$$here")
        tasks (:num-partitions (foreign-object-info here))]
    (loop [i 0 found (sorted-map)]
      (cond
        (= (count found) tasks) found
        (> i 200000) (throw (ex-info "no partitioning key found for every task" {:found (count found) :tasks tasks}))
        :else (let [k (str "pk-" i)
                    t (foreign-select-one (keypath "task") here {:pkey k})]
                (recur (inc i) (if (or (nil? t) (contains? found (long t))) found (assoc found (long t) k))))))))

(defn first-ping!
  "Appends one record to `*ping` with :ack, trying every 100 ms for up to
  `timeout-ms`: the ack says that every task wrote its number and that the
  write is on both copies. Gives true, or throws."
  [module-name timeout-ms]
  (or (wait-until timeout-ms 100
                  #(do (foreign-append! (foreign-depot @manager module-name "*ping") "ping" :ack) true))
      (throw (ex-info "the module took no first record" {:module module-name}))))

(defn open-module
  "Gives what the hand needs of a launched module that has taken a ping."
  [module-name]
  (let [mgr @manager]
    {:mgr mgr
     :name module-name
     :pkeys (pkeys-by-task mgr module-name)
     :base (foreign-depot mgr module-name "*base")
     :acts (foreign-depot mgr module-name "*acts")
     :copy (foreign-pstate mgr module-name "$$copy")
     :answers (foreign-pstate mgr module-name "$$answers")
     :last (foreign-pstate mgr module-name "$$last")
     :here (foreign-pstate mgr module-name "$$here")
     :door (foreign-query mgr module-name "door-read")}))

(defn tasks-of [m] (keys (:pkeys m)))

(defn whole-on
  "How far the copy on one task is whole, read by a client."
  [m task]
  (mod/tail-point (foreign-select-one [(keypath "point") (sorted-map-range-to-end 1)]
                                      (:copy m) {:pkey (get (:pkeys m) task)})))

(defn written-on
  "The run \"point\" of one task's copy from point `from` to `to`
  (inclusive): point -> the millisecond at which the task wrote it."
  [m task from to]
  (into (sorted-map)
        (foreign-select-one [(keypath "point") (sorted-map-range (long from) (inc (long to)))]
                            (:copy m) {:pkey (get (:pkeys m) task)})))

(defn append-act!
  "Appends one act. A throw is tried again up to `tries` times, 200 ms
  apart: the same id, so a second arrival is answered and not judged. Gives
  how many times it threw."
  ([m rec ack] (append-act! m rec ack 50))
  ([m rec ack tries]
   (loop [threw 0]
     (let [ok (try (foreign-append! (:acts m) rec ack) true
                   (catch Throwable t
                     (when (>= threw tries) (throw t))
                     false))]
       (if ok
         threw
         (do (Thread/sleep 200) (recur (inc threw))))))))

(defn door-send!
  "The door: one read, on the lane's task, of how far the copy there is
  whole; then the append with that point as the stamp. Gives the record."
  [m lane id key ack]
  (let [r (foreign-invoke-query (:door m) lane)
        rec {:lane lane :id id :stamp (:whole r) :key key}]
    (append-act! m rec ack)
    rec))

(defn lanes-on-every-task
  "Gives `per-task` lane names for every task of the module, found by asking
  where each candidate lands: task -> [lane ...]."
  [m per-task]
  (let [want (count (tasks-of m))]
    (loop [i 0 got (sorted-map)]
      (if (and (= want (count got)) (every? #(= per-task (count %)) (vals got)))
        got
        (if (> i 400000)
          (throw (ex-info "not enough lanes found" {:got (count got)}))
          (let [lane (format "lane-%06d" i)
                t (long (foreign-select-one (keypath "task") (:here m) {:pkey lane}))]
            (recur (inc i)
                   (if (< (count (get got t [])) per-task) (update got t (fnil conj []) lane) got))))))))

;; ---- launch, update, destroy -----------------------------------------------------

(defn launch!
  "Launches a module with two copies of each task and waits until every
  task has taken a first record. Gives seconds: [the deploy command, from
  the command's start to the first record on every task]."
  [module-var-name module-name tasks threads workers & extra]
  (let [t0 (System/nanoTime)
        _ (apply rama! "deploy" "--action" "launch" "--jar" jar "--module" module-var-name
                 "--tasks" (str tasks) "--threads" (str threads) "--workers" (str workers)
                 "--replicationFactor" "2" extra)
        t-cmd (s-since t0)
        _ (first-ping! module-name 300000)]
    [t-cmd (s-since t0)]))

(defn module-status [module-name]
  (let [out (rama! "moduleStatus" module-name)]
    {:state (second (re-find #"\"moduleState\":\"([^\"]+)\"" out))
     :read-target (second (re-find #"\"readTargetId\":\"([^\"]+)\"" out))}))

(defn destroy!
  "Destroys the module and waits until no worker process is left on either
  node. Gives seconds."
  [module-name]
  (let [t0 (System/nanoTime)]
    ;; the CLI asks for the module's name on its input before it destroys.
    ;; A module in the middle of an update may refuse: tried again every
    ;; 10 s for up to 17 minutes (Rama aborted a stalled update after 13)
    (loop [tries 0]
      (let [r (shell/sh "docker" "exec" "-i" conductor-container "./rama" "destroy" module-name :in (str module-name "\n"))]
        (when-not (zero? (:exit r))
          (when (>= tries 100) (throw (ex-info "the destroy failed" (select-keys r [:exit :out :err]))))
          (Thread/sleep 10000)
          (recur (inc tries)))))
    (or (wait-until 180000 500 #(empty? (all-workers)))
        (throw (ex-info "workers are still running after the destroy" {:workers (all-workers)})))
    (s-since t0)))

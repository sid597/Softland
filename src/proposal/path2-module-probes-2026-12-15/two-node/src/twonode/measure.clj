(ns twonode.measure
  "Probe 4's table on the two-node cluster, for one number of tasks. One
  launch of the stand-in with two copies of each task, then, in this order:

    the launch; memory at rest; how long a change of the base takes to reach
    a task (120 changes one at a time, nothing else running); an act through
    the door (2,000, one sender); 5,000 changes of the base one after the
    other; a start over kept tables (a module update with the same module);
    the destroy.

    clojure -M:measure <tasks> <threads> <workers> <idle tables: 0 or 7> <label> <mode> [<worker options>]

  The mode is `full`, or `quiet`: it stops after the changes of the base
  one at a time. The worker options name a file of ./overrides (without
  .yaml) that is given to the launch and to the update with
  --configOverrides; with none, the workers run with Rama's defaults
  (-Xmx4096m -XX:MaxDirectMemorySize=500m).

  Run it through ./run.sh, which holds the one cluster lock for the whole
  run. The cluster must be up (./cluster.sh up) and hold no module."
  (:require [clojure.string :as str]
            [com.rpl.rama :refer :all]
            [com.rpl.rama.path :refer :all]
            [twonode.hand :as h]
            [twonode.module :as mod]))

(defn quiet-reach!
  "Appends one record of the base and asks ONE task every 2 ms until it
  shows the point. Gives ms from just before the append: to the append's
  return (its ack) and to the point being visible on that task; and the
  wall-clock millisecond just before the append."
  [m i task]
  (let [t0ms (System/currentTimeMillis)
        t0 (System/nanoTime)
        _ (foreign-append! (:base m) (mod/base-record i) :append-ack)
        ack (h/ms-since t0)
        visible (loop [] (if (>= (h/whole-on m task) i) (h/ms-since t0) (do (Thread/sleep 2) (recur))))]
    {:i i :t0ms t0ms :ack ack :visible visible}))

(defn changes-one-at-a-time!
  "20 changes not counted, then 120, 30 ms apart. Says the ack, when every
  task had written its copy (from the times the tasks wrote into the run
  \"point\"), and when the polled task showed the point."
  [m n-tasks]
  (h/say-load "the start of the changes one at a time")
  (let [task0 (first (h/tasks-of m))
        _ (doseq [i (range 1 21)] (quiet-reach! m i task0))
        runs (doall (for [i (range 21 141)] (do (Thread/sleep 30) (quiet-reach! m i task0))))
        _ (h/say-load "their end")
        wrote (into {} (for [t (h/tasks-of m)] [t (h/written-on m t 1 140)]))
        short (for [[t run] wrote :when (not= (count run) 140)] [t (count run)])
        runs (for [{:keys [i t0ms] :as r} runs]
               (let [ws (for [[_ run] wrote] (get run i))]
                 (assoc r
                        :written (- (apply max ws) t0ms)
                        :spread (- (apply max ws) (apply min ws)))))
        col (fn [k] (map k runs))]
    (when (seq short) (h/say "   NOT EVERY TASK HOLDS 140 POINTS:" (pr-str short)))
    (h/say (format "   A change of the base, 120 of them one at a time after 20 not counted, with nothing else running but task %d polled every 2 ms. From just before the append: the depot's ack (the append is on both copies), median %.1f ms, 9 in 10 under %.1f ms. Every task had WRITTEN its copy (its own clock, whole milliseconds, before the commit): median %.0f ms, 9 in 10 under %.0f ms, the slowest %.0f ms; from the first task's write to the last's: median %.0f ms, the most %.0f ms. The point was VISIBLE on the polled task: median %.0f ms, 9 in 10 under %.0f ms, the slowest %.0f ms."
                   task0
                   (h/median (col :ack)) (h/pct (col :ack) 0.9)
                   (double (h/median (col :written))) (double (h/pct (col :written) 0.9)) (double (apply max (col :written)))
                   (double (h/median (col :spread))) (double (apply max (col :spread)))
                   (h/median (col :visible)) (h/pct (col :visible) 0.9) (apply max (col :visible))))))

(defn acts-through-the-door!
  "2,200 acts, one sender, into one lane on each task in turn; the first
  200 are not counted."
  [m]
  (h/say-load "the start of the acts through the door")
  (let [lanes (vec (mapcat val (h/lanes-on-every-task m 1)))
        sent (doall
              (for [i (range 2200)]
                (let [lane (nth lanes (mod i (count lanes)))
                      id (str "s-" i)
                      a (System/nanoTime)
                      r (foreign-invoke-query (:door m) lane)
                      b (System/nanoTime)
                      _ (h/append-act! m {:lane lane :id id :stamp (:whole r) :key (mod/key-name (mod i mod/n-keys))} :ack)
                      c (System/nanoTime)]
                  {:lane lane :id id :read (- b a) :append (- c b) :all (- c a)})))
        _ (h/say-load "their end")
        counted (drop 200 sent)
        answers (for [{:keys [lane id]} sent] (foreign-select-one (keypath id) (:answers m) {:pkey lane}))
        ms (fn [k q] (/ (if q (h/pct (map k counted) q) (h/median (map k counted))) 1e6))]
    (h/say (format "   An act through the door (the read, then the append with :ack), 2,000 one after the other into %d lanes, one on each task: median %.2f ms, 99 in 100 under %.2f ms, the slowest %.2f ms. Of that, the door's read: median %.2f ms, 99 in 100 under %.2f ms; the append with its ack: median %.2f ms, 99 in 100 under %.2f ms. Acts with an answer: %d of 2,200. Stamps ahead: %d."
                   (count lanes) (ms :all nil) (ms :all 0.99) (/ (apply max (map :all counted)) 1e6)
                   (ms :read nil) (ms :read 0.99) (ms :append nil) (ms :append 0.99)
                   (count (filter some? answers)) (count (filter :ahead answers))))))

(defn burst!
  "5,000 more changes of the base, appended one after the other, then the
  wait until every task shows the last."
  [m from n]
  (h/say-load "the start of the 5,000 changes")
  (let [to (+ from n -1)
        tb (System/nanoTime)
        acks (doall (for [i (range from (inc to))]
                      (let [a (System/nanoTime)]
                        (foreign-append! (:base m) (mod/base-record i) :append-ack)
                        (- (System/nanoTime) a))))
        t-appended (h/s-since tb)
        task0 (first (h/tasks-of m))
        _ (or (h/wait-until 1800000 20 #(>= (h/whole-on m task0) to))
              (throw (ex-info "the base's gate did not reach the last change" {:whole (h/whole-on m task0)})))
        _ (doseq [t (h/tasks-of m)]
            (or (h/wait-until 600000 20 #(>= (h/whole-on m t) to))
                (throw (ex-info "a task did not reach the last change" {:task t}))))
        t-all (h/s-since tb)]
    (h/say-load "their end")
    (h/say (format "   %,d more changes of the base, appended one after the other and copied to every task: %.1f s until every task showed the last (%.1f s until the last append had its ack; %,d writes of the copy on each copy of the tasks). The append's wait for its ack during it: median %.1f ms, 99 in 100 under %.1f ms."
                   n t-all t-appended (* 2 n (count (h/tasks-of m)))
                   (/ (h/median acks) 1e6) (/ (h/pct acks 0.99) 1e6)))
    to))

(defn start-over-kept!
  "A module update with the same module, while one sender goes on sending
  acts through the door. Says how long it took until the old workers were
  gone and the module was running again, and the longest that one act
  waited. When the old workers are still there after `give-up-s`, it says
  so and gives up: Rama aborts an update whose new workers cannot start."
  [m module-var-name module-name last-point overrides give-up-s]
  (h/say-load "the start of the update")
  (let [old (set (h/all-workers))
        old-target (:read-target (h/module-status module-name))
        lane (first (val (first (h/lanes-on-every-task m 1))))
        stop (atom false)
        sender (future
                 (loop [i 0 acc []]
                   (if @stop
                     acc
                     (let [a (System/nanoTime)
                           ok (try (let [r (foreign-invoke-query (:door m) lane)]
                                     (h/append-act! m {:lane lane :id (str "u-" i) :stamp (:whole r) :key "k-00"} :ack 3000)
                                     true)
                                   (catch Throwable _ false))
                           b (System/nanoTime)]
                       (Thread/sleep 20)
                       (recur (inc i) (conj acc {:i i :start a :end b :ok ok}))))))
        _ (Thread/sleep 2000)
        tu (System/nanoTime)
        _ (apply h/rama! "deploy" "--action" "update" "--jar" h/jar "--module" module-var-name overrides)
        t-cmd (h/s-since tu)
        most (atom 0)
        gone? (h/wait-until (* 1000 give-up-s) 250
                            #(let [now (set (h/all-workers))]
                               (swap! most max (count now))
                               (and (seq now) (empty? (filter old now)))))
        t-old-gone (h/s-since tu)
        _ (when-not gone?
            (reset! stop true)
            (let [sent @sender
                  during (filter #(> (:end %) tu) sent)]
              (h/say (format "   A start over what is kept (a module update with the unchanged module, two copies): NOT DONE. %.0f s after the deploy command the old workers were still running (%s) and the module's state was %s; the most worker processes seen at once: %d. One sender went on sending acts meanwhile: %d sent, %d answered, the longest wait of one %.1f s."
                             t-old-gone (pr-str (h/all-workers)) (:state (h/module-status module-name)) @most
                             (count during) (count (filter :ok during))
                             (/ (apply max 0 (map #(- (:end %) (:start %)) during)) 1e9))))
            (throw (ex-info "the update was given up" {})))
        st (or (h/wait-until 600000 500 #(let [s (h/module-status module-name)]
                                           (when (and (= "RUNNING" (:state s)) (not= old-target (:read-target s))) s)))
               (throw (ex-info "the module did not come back to RUNNING on a new instance" {})))
        t-running (h/s-since tu)
        wholes (distinct (for [t (h/tasks-of m)] (h/retrying 120 500 #(h/whole-on m t))))
        t-read (h/s-since tu)
        _ (Thread/sleep 2000)
        _ (reset! stop true)
        sent @sender
        during (filter #(> (:end %) tu) sent)
        longest (apply max (map #(- (:end %) (:start %)) during))
        before (remove #(> (:end %) tu) sent)]
    (h/say-load "its end")
    (h/say (format "   A start over what is kept (a module update with the unchanged module, two copies): the deploy command returned after %.1f s; the old workers were gone after %.1f s; the module was RUNNING on its new instance after %.1f s (asked every 0.5 s through the CLI, which itself takes about 2 s); every task had been read once after %.1f s. Whole on every task after it: %s (the last change was %d)."
                   t-cmd t-old-gone t-running t-read (pr-str wholes) last-point))
    (h/say (format "   One sender went on sending acts through the door, 20 ms apart, into one lane: %d acts from the update's start, %d of them answered; the longest that one act waited for its answer: %.1f s (before the update: median %.1f ms of %d)."
                   (count during) (count (filter :ok during)) (/ longest 1e9)
                   (/ (h/median (map #(- (:end %) (:start %)) before)) 1e6) (count before)))))

(defn -main [tasks threads workers idle label & [mode options]]
  (let [tasks (Long/parseLong tasks) threads (Long/parseLong threads) workers (Long/parseLong workers)
        overrides (if options ["--configOverrides" (str "/jars/" options ".yaml")] [])
        module (case idle "0" mod/Sized0 "7" mod/Sized7)
        var-name (case idle "0" "twonode.module/Sized0" "7" "twonode.module/Sized7")
        module-name (get-module-name module)
        tables (+ 6 (Long/parseLong idle))
        quiet? (= mode "quiet")]
    (h/run-probe!
     (str "n3-" label)
     (fn []
       (h/say "TWO NODES," label (if quiet? "(only the changes one at a time)." ".")
              "Rama 1.6.0, a conductor and two supervisors in containers on one machine, two copies of each task."
              tasks "tasks," threads "threads," workers "worker (so one worker process on each node),"
              tables "tables (" (* tables tasks) "table partitions, each on both nodes)."
              "Worker options:" (if options
                (str/join " ; " (remove #(or (str/blank? %) (str/starts-with? % "#")) (str/split-lines (slurp (str "overrides/" options ".yaml")))))
                "Rama's defaults (-Xmx4096m, and 500 MB of direct memory)") ".")
       (when (seq (h/all-workers))
         (throw (ex-info "the cluster holds a module already" {:workers (h/all-workers)})))
       (h/say-load "the launch")
       (let [[t-cmd t-first] (apply h/launch! var-name module-name tasks threads workers overrides)]
         (h/say (format "   The launch: the deploy command returned after %.1f s; a first record was on every task, on both copies, %.1f s after the command's start." t-cmd t-first))
         (try
           (Thread/sleep 10000)
           (h/say-mem "At rest, 10 s after the launch, one record written")
           (h/say-load "rest")
           (let [st (h/module-status module-name)
                 groups (try (h/rama! "taskGroupsStatus" module-name (:read-target st)) (catch Throwable t (str "(not read: " t ")")))]
             (h/say "   The module's state:" (:state st) "; its task groups:" (str/replace (str/trim groups) #"\s+" " ")))
           (let [m (h/open-module module-name)]
             (changes-one-at-a-time! m tasks)
             (when-not quiet?
               (acts-through-the-door! m)
               (let [last-point (burst! m 141 5000)]
                 (h/say-mem "After 5,140 base points and 2,200 acts")
                 (start-over-kept! m var-name module-name last-point overrides 240)
                 (h/say-mem "After that start"))))
           (finally
             (h/say (format "   The destroy: %.1f s until no worker was left on either node." (h/destroy! module-name)))
             (h/say-load "the end"))))
       (h/say "END of two nodes," label ".")))))

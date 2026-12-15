(ns probe.p4-tasks
  "Probe 4. The stand-in module launched with a number of tasks: memory at
  rest, how long a change in the base takes to reach every task, and how
  long a start takes. One launch for each run of the JVM:

    clojure -M:p4 <tasks> <threads> <workers> <idle tables: 0, 7 or 40> <label>
    clojure -M:p4 <tasks> <threads> <workers> <idle tables> <label> quiet

  With `quiet` it measures only a change of the base, with no other load
  on the cluster: the probe's own journal says when every task had written
  its copy, and one task is asked every 2 ms until it shows the point.

  The stand-in has 6 tables. A module `Sized7` has 7 more that nothing
  writes (13 in all: what the design page counts), `Sized40` has 40 more
  (46: about one table for each of the judge's tables, for each gate)."
  (:require [clojure.string :as str]
            [com.rpl.rama :refer :all]
            [com.rpl.rama.path :refer :all]
            [com.rpl.rama.test :as rtest]
            [probe.gate :as g]))

(defmacro declare-idle
  "Declares `n` tables that nothing writes on the topology `topo`: by turns
  a top-level map of plain rows and one of subindexed runs."
  [topo prefix n]
  `(do ~@(for [i (range n)]
           (let [sym (symbol (str "$$" prefix i))]
             (if (even? i)
               `(declare-pstate ~topo ~sym {String Object})
               `(declare-pstate ~topo ~sym {String (map-schema Long Object {:subindex? true})}))))))

(defmacro defsized [name n]
  `(defmodule ~name [~'setup ~'topologies]
     (declare-depot ~'setup ~'*base (hash-by :lane))
     (declare-depot ~'setup ~'*acts (hash-by :lane))
     (g/add-ping ~'setup ~'topologies)
     (g/add-base-gate ~'topologies "sized")
     (g/add-lanes-gate ~'topologies "sized")
     (g/add-door-read ~'topologies)
     (let [~'idle-mb (microbatch-topology ~'topologies "idle-mb")
           ~'idle-s (stream-topology ~'topologies "idle-s")]
       (declare-idle ~'idle-mb "idlemb" ~(quot n 2))
       (declare-idle ~'idle-s "idles" ~(- n (quot n 2)))
       (<<sources ~'idle-s (source> ~'*ping :> ~'*p) (identity ~'*p :> ~'*x))
       (<<sources ~'idle-mb (source> ~'*ping :> ~'%b) (~'%b :> ~'*y)))))

(defsized Sized0 0)
(defsized Sized7 7)
(defsized Sized40 40)

(defn rss-kb []
  (some (fn [l] (when (str/starts-with? l "VmRSS:")
                  (Long/parseLong (second (re-find #"(\d+)\s*kB" l)))))
        ;; `slurp` fails on a file of /proc (FileInputStream.available)
        (java.nio.file.Files/readAllLines (java.nio.file.Paths/get "/proc/self/status" (make-array String 0)))))

(defn threads-now [] (count (Thread/getAllStackTraces)))

(defn mem!
  "Runs the collector three times, then gives the heap in use and the
  process's resident memory, in MiB, and the number of threads."
  []
  (dotimes [_ 3] (System/gc) (Thread/sleep 300))
  (let [rt (Runtime/getRuntime)]
    {:heap (/ (- (.totalMemory rt) (.freeMemory rt)) 1048576.0)
     :rss (/ (rss-kb) 1024.0)
     :threads (threads-now)}))

(defn say-mem [label {:keys [heap rss threads]}]
  (g/say (format "   %s: heap in use %.0f MiB, resident %.0f MiB, threads %d." label heap rss threads)))

(defn reach!
  "Appends one record of the base, then polls every task from 8 threads,
  5 ms between two polls of a task, until each shows the point. Gives ms
  from just before the append: to its return, to the first task that
  shows the point, to the last; and, from the journal, to the moment the
  last task had written its copy (before the commit)."
  [m i]
  (let [tasks (vec (g/tasks-of m))
        seen (atom {})
        t0 (System/nanoTime)
        _ (foreign-append! (:base m) (g/base-record i) :append-ack)
        t-ack (System/nanoTime)
        pollers (doall
                 (for [slice (partition-all (max 1 (quot (+ (count tasks) 7) 8)) tasks)]
                   (future
                     ;; 5 ms between two passes: a poll is an event on the
                     ;; task's thread, and polls without a pause held the
                     ;; base's gate back (first run with 32 tasks)
                     (loop [left (vec slice)]
                       (when (seq left)
                         (let [left' (vec (remove (fn [t]
                                                    (when (>= (g/whole-on m t) i)
                                                      (swap! seen assoc t (System/nanoTime))
                                                      true))
                                                  left))]
                           (when (seq left') (Thread/sleep 5))
                           (recur left')))))))]
    (run! deref pollers)
    (let [times (vals @seen)
          written (for [[_ kind _ id _ _ ns] @g/journal :when (and (= kind :copy) (= id i))] ns)]
      {:ack (/ (- t-ack t0) 1e6)
       :first (/ (- (apply min times) t0) 1e6)
       :all (/ (- (apply max times) t0) 1e6)
       :written (if (seq written) (/ (- (apply max written) t0) 1e6) 0.0)
       :write-spread (if (seq written) (/ (- (apply max written) (apply min written)) 1e6) 0.0)})))

(defn quiet-reach!
  "Appends one record of the base and waits, reading only the probe's own
  journal (which costs the cluster nothing), until every task has written
  its copy; meanwhile ONE task is polled every 2 ms for the moment the
  point is visible there. Gives ms from just before the append."
  [m i n-tasks]
  (reset! g/journal [])
  (let [t0 (System/nanoTime)
        _ (foreign-append! (:base m) (g/base-record i) :append-ack)
        t-ack (System/nanoTime)
        task0 (first (g/tasks-of m))
        visible (future (loop [] (if (>= (g/whole-on m task0) i) (System/nanoTime) (do (Thread/sleep 2) (recur)))))
        written (loop []
                  (let [ws (for [[_ kind _ id _ _ ns] @g/journal :when (and (= kind :copy) (= id i))] ns)]
                    (if (>= (count ws) n-tasks) ws (do (Thread/sleep 1) (recur)))))]
    {:ack (/ (- t-ack t0) 1e6)
     :written (/ (- (apply max written) t0) 1e6)
     :write-spread (/ (- (apply max written) (apply min written)) 1e6)
     :visible (/ (- @visible t0) 1e6)}))

(defn quiet-main
  "The launch, then 120 changes of the base one at a time with no load on
  the cluster but the change itself."
  [tasks threads workers module label tables]
  (g/run-probe!
   (str "p4-" label)
   (fn []
     (g/say "PROBE 4, quiet," label ". Rama 1.6.0, in-process." tasks "tasks," threads "threads," workers "workers," tables "tables.")
     (with-open [ipc (rtest/create-ipc)]
       (let [t2 (System/nanoTime)
             _ (rtest/launch-module! ipc module {:tasks tasks :threads threads :workers workers})
             _ (g/say (format "   The launch of the module: %.1f s." (/ (- (System/nanoTime) t2) 1e9)))
             m (g/open-module ipc (get-module-name module) true)
             _ (Thread/sleep 3000)
             _ (doseq [i (range 1 21)] (quiet-reach! m i tasks))
             runs (doall (for [i (range 21 141)] (do (Thread/sleep 30) (quiet-reach! m i tasks))))
             col (fn [k] (map k runs))]
         (g/say (format "   A change of the base, 120 of them one at a time after 20 not counted, with nothing else running but one task polled every 2 ms. From just before the append: the depot's ack, median %.1f ms. Every task had WRITTEN its copy: median %.0f ms, 9 in 10 under %.0f ms, the slowest %.0f ms; from the first task's write to the last's: median %.2f ms, the most %.2f ms. The point was VISIBLE on the polled task: median %.0f ms, 9 in 10 under %.0f ms, the slowest %.0f ms."
                        (g/median (col :ack))
                        (g/median (col :written)) (g/pct (col :written) 0.9) (apply max (col :written))
                        (g/median (col :write-spread)) (apply max (col :write-spread))
                        (g/median (col :visible)) (g/pct (col :visible) 0.9) (apply max (col :visible))))
         (g/say "END of probe 4, quiet," label "."))))))

(defn -main [tasks threads workers idle label & [mode]]
  (let [tasks (Long/parseLong tasks) threads (Long/parseLong threads) workers (Long/parseLong workers)
        module (case idle "0" Sized0 "7" Sized7 "40" Sized40)
        tables (+ 6 (Long/parseLong idle))]
   (if (= mode "quiet")
    (quiet-main tasks threads workers module label tables)
    (g/run-probe!
     (str "p4-" label)
     (fn []
       (g/say "PROBE 4," label ". Rama 1.6.0, in-process, one JVM (-Xmx12g)." tasks "tasks," threads "threads," workers
              "workers," tables "tables (" (* tables tasks) "table partitions).")
       (let [t0 (System/nanoTime)]
         (with-open [ipc (rtest/create-ipc)]
           (let [t1 (System/nanoTime)
                 before (mem!)
                 _ (g/say (format "   The cluster with no module: made in %.1f s." (/ (- t1 t0) 1e9)))
                 _ (say-mem "With no module" before)
                 t2 (System/nanoTime)
                 _ (rtest/launch-module! ipc module {:tasks tasks :threads threads :workers workers})
                 t3 (System/nanoTime)
                 _ (g/say (format "   The launch of the module: %.1f s." (/ (- t3 t2) 1e9)))
                 _ (Thread/sleep 10000)
                 rest1 (mem!)
                 _ (say-mem "At rest, 10 s after the launch, nothing written" rest1)
                 _ (g/say (format "   The module at rest, over the cluster with no module: heap %.0f MiB, resident %.0f MiB; for one task: resident %.1f MiB; for one table partition: resident %.2f MiB."
                                  (- (:heap rest1) (:heap before)) (- (:rss rest1) (:rss before))
                                  (/ (- (:rss rest1) (:rss before)) tasks)
                                  (/ (- (:rss rest1) (:rss before)) (* tables tasks))))
                 m (g/open-module ipc (get-module-name module) true)
                 _ (swap! g/guard-mode assoc "sized" :count)
                 ;; a change of the base, one at a time
                 warm (doall (for [i (range 1 21)] (reach! m i)))
                 _ (reset! g/journal [])
                 runs (doall (for [i (range 21 221)] (do (Thread/sleep 20) (reach! m i))))
                 all (map :all runs) fst (map :first runs) ack (map :ack runs)
                 _ (g/say (format "   A change of the base, 200 of them one at a time after 20 not counted. From just before the append: the depot's ack, median %.1f ms; the first task shows it, median %.0f ms; EVERY task shows it, median %.0f ms, 9 in 10 under %.0f ms, the slowest %.0f ms. From the first task to the last (a task is polled every 5 ms): median %.0f ms, the most %.0f ms."
                                  (g/median ack) (g/median fst) (g/median all) (g/pct all 0.9) (apply max all)
                                  (g/median (map - all fst)) (apply max (map - all fst))))
                 _ (g/say (format "   The same from the gate's own journal: the last task had WRITTEN its copy (not yet committed) at a median of %.0f ms; from the first task's write to the last's: median %.2f ms, the most %.2f ms."
                                  (g/median (map :written runs)) (g/median (map :write-spread runs)) (apply max (map :write-spread runs))))
                 _ (reset! g/journal [])
                 ;; acts through the door
                 lanes (g/lanes-on-every-task m 1)
                 q (g/door-query m)
                 act-ns (doall (for [i (range 2200)]
                                 (let [a (System/nanoTime)]
                                   (g/door-send! m q (nth lanes (mod i (count lanes))) (str "s-" i) (g/key-name (mod i g/n-keys)) :ack)
                                   (- (System/nanoTime) a))))
                 act-ns (drop 200 act-ns)
                 _ (g/say (format "   An act through the door (the read, then the append with :ack), 2,000 one after the other into %d lanes, one on each task: median %.2f ms, 99 in 100 under %.2f ms. Stamps ahead: %d."
                                  (count lanes) (/ (g/median act-ns) 1e6) (/ (g/pct act-ns 0.99) 1e6) (get @g/guard-fired "sized" 0)))
                 ;; a burst of base changes: every task writes
                 tb (System/nanoTime)
                 _ (do (g/send-base! m 221 5220) (swap! (:base-sent m) + 220) (g/settle-base! m))
                 _ (g/say (format "   5,000 more changes of the base, appended one after the other and copied to every task: %.1f s (%d writes of the copy)."
                                  (/ (- (System/nanoTime) tb) 1e9) (* 2 5000 tasks)))
                 after (mem!)
                 _ (say-mem "After 5,220 base points and 2,200 acts" after)
                 ;; a start with what is kept: a module update with the unchanged module
                 tu (System/nanoTime)
                 _ (rtest/update-module! ipc module)
                 tv (System/nanoTime)
                 wholes (distinct (for [t (g/tasks-of m)] (g/retrying 30 #(g/whole-on m t))))
                 tw (System/nanoTime)]
             (g/say (format "   A start over what is kept (a module update with the unchanged module): %.1f s; then every task read once: %.1f s. Whole on every task after it: %s."
                            (/ (- tv tu) 1e9) (/ (- tw tv) 1e9) (pr-str wholes)))
             (say-mem "After that start" (mem!))
             (g/say "END of probe 4," label ".")))))))))

(ns twonode.load
  "How many acts one task thread carries in a second, on the two-node
  cluster with two copies of each task. The stand-in with 6 tables, 2
  threads in 1 worker, so each node leads one task group: half of the tasks,
  on one thread.

    clojure -M:load <tasks> <label> [<seconds for each step, default 12>]

  A sender is one thread that sends acts through the door one after the
  other into a lane of its own: the door's read, then the append with :ack,
  so it waits for its act's answer before it sends the next. The number of
  senders is raised step by step: 1, 4, 16, 64, 256. First every sender's
  lane is on a task of ONE task group (one thread carries all of it), then
  the lanes are spread over both groups.

  What it gives for each step: acts answered in a second, the wait of one
  act, and how many cores each worker process used meanwhile. The stand-in's
  event is a few reads and two writes: the store's own walk is heavier, so
  these are ceilings."
  (:require [clojure.java.shell :as shell]
            [clojure.string :as str]
            [com.rpl.rama :refer :all]
            [com.rpl.rama.path :refer :all]
            [twonode.hand :as h]
            [twonode.module :as mod]))

(defn cpu-seconds
  "The CPU seconds a worker process has used so far (user and system)."
  [node pid]
  (let [stat (:out (shell/sh "docker" "exec" node "cat" (str "/proc/" pid "/stat")))
        fields (str/split (subs stat (inc (str/last-index-of stat ")"))) #"\s+")]
    ;; after the ")" the fields are: "" state ppid ... ; utime and stime are
    ;; the 14th and 15th of the whole line, so the 12th and 13th here
    (/ (+ (Long/parseLong (nth fields 12)) (Long/parseLong (nth fields 13))) 100.0)))

(defn lanes-on
  "Gives `n` lane names that land on the tasks of `tasks`, spread evenly."
  [m prefix tasks n]
  (let [tasks (vec tasks)
        want (long (Math/ceil (/ n (double (count tasks)))))
        ok (set tasks)]
    (loop [i 0 got (sorted-map)]
      (if (and (= (count ok) (count got)) (every? #(= want (count %)) (vals got)))
        (vec (take n (apply interleave (vals got))))
        (let [lane (str prefix i)
              t (long (foreign-select-one (keypath "task") (:here m) {:pkey lane}))]
          (recur (inc i)
                 (if (and (ok t) (< (count (get got t [])) want)) (update got t (fnil conj []) lane) got)))))))

(defn step!
  "Runs `k` senders for `seconds`, each into its own lane; the first 2 s are
  not counted. Gives what it measured."
  [m lanes k seconds tag]
  (let [stop (atom false)
        t-start (System/nanoTime)
        count-from (+ t-start 2000000000)
        workers (h/all-workers)
        senders (mapv (fn [lane]
                        (future
                          (loop [s 1 lat (transient []) threw 0]
                            (if @stop
                              {:lat (persistent! lat) :threw threw}
                              (let [a (System/nanoTime)
                                    ok (try (let [r (foreign-invoke-query (:door m) lane)]
                                              (foreign-append! (:acts m) {:lane lane :id (str lane "/" tag "/" s) :stamp (:whole r) :key "k-00"} :ack)
                                              true)
                                            (catch Throwable _ false))
                                    b (System/nanoTime)]
                                (recur (if ok (inc s) s)
                                       (if (and ok (>= a count-from)) (conj! lat (- b a)) lat)
                                       (if ok threw (inc threw))))))))
                      (take k lanes))
        _ (Thread/sleep 2000)
        cpu0 (mapv (fn [[n p]] (cpu-seconds n p)) workers)
        t0 (System/nanoTime)
        _ (Thread/sleep (* 1000 seconds))
        cpu1 (mapv (fn [[n p]] (cpu-seconds n p)) workers)
        wall (h/s-since t0)
        _ (reset! stop true)
        done (mapv deref senders)
        lat (mapcat :lat done)
        counted-s (- (h/s-since t-start) 2.0)]
    {:k k
     :rate (/ (count lat) counted-s)
     :median (/ (h/median lat) 1e6) :p99 (/ (h/pct lat 0.99) 1e6)
     :threw (reduce + (map :threw done))
     :cores (mapv (fn [[n _] a b] [n (/ (- b a) wall)]) workers cpu0 cpu1)}))

(defn say-step [{:keys [k rate median p99 threw cores]}]
  (h/say (format "      %3d senders: %,7.0f acts answered in a second; one act waited %.1f ms at the median, 99 in 100 under %.1f ms; sends that threw: %d; cores used: %s."
                 k rate median p99 threw
                 (str/join ", " (for [[n c] cores] (format "the worker on %s %.2f" n c))))))

(defn -main [tasks label & [seconds]]
  (let [tasks (Long/parseLong tasks)
        seconds (if seconds (Long/parseLong seconds) 12)
        module-name (get-module-name mod/Sized0)]
    (h/run-probe!
     (str "n3-load-" label)
     (fn []
       (h/say "THE LOAD OF ONE TASK THREAD," label ". Rama 1.6.0, two nodes, two copies of each task." tasks "tasks, 2 threads, 1 worker, 6 tables."
              "Each step" seconds "s after 2 s not counted.")
       (when (seq (h/all-workers))
         (throw (ex-info "the cluster holds a module already" {:workers (h/all-workers)})))
       (h/launch! "twonode.module/Sized0" module-name tasks 2 1)
       (try
         (let [m (h/open-module module-name)
               st (h/module-status module-name)
               groups (h/rama! "taskGroupsStatus" module-name (:read-target st))
               group-a (mapv #(Long/parseLong %) (str/split (second (re-find #"\"tasks\":\[([\d,]+)\]" groups)) #","))
               ks [1 4 16 64 256]
               one (lanes-on m "one-" group-a 256)
               both (lanes-on m "both-" (h/tasks-of m) 256)]
           (h/say "   The tasks of one task group (one thread, led on one node):" (pr-str group-a) ".")
           (h/say-load "the start")
           (h/say "   Every sender's lane on a task of that ONE group:")
           (doseq [k ks] (say-step (step! m one k seconds (str "o" k))))
           (h/say-load "between the two")
           (h/say "   The senders' lanes spread over BOTH groups (both threads, one led on each node):")
           (doseq [k ks] (say-step (step! m both k seconds (str "b" k))))
           (h/say-load "the end")
           (h/say-mem "After the load"))
         (finally
           (h/say (format "   The destroy: %.1f s." (h/destroy! module-name)))))
       (h/say "END of the load," label ".")))))

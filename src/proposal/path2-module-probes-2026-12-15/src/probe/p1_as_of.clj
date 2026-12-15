(ns probe.p1-as-of
  "Probe 1. A stream topology reads, on its own task, a table that a
  microbatch topology of the same module wrote there, as of a point: one
  select, and only what is committed.

    A. The read is right: for acts with any stamp and key, the entry read is
       the one that the base's records give for that stamp.
    B. The read's time by the depth of the run: a run of 125 entries, of
       2,500 and of 40,000.
    C. Only what is committed: while the base's gate writes batches and
       sleeps on each task after each copy, every event of the lanes' gate
       sees a copy that is whole up to one point and holds nothing above it,
       and that does not move inside the event.
    D. The same while a batch of the base's gate fails once after copies
       were written."
  (:require [com.rpl.rama :refer :all]
            [com.rpl.rama.path :refer :all]
            [com.rpl.rama.test :as rtest]
            [probe.gate :as g]))

(defn expected [key stamp]
  (if (= key "point")
    (when (pos? stamp) [stamp stamp])
    (g/expected-as-of key stamp)))

(defn send-acts!
  "Appends `n` acts with the ids `prefix`-i. `stamp-of` and `key-of` take i."
  [m lanes prefix n stamp-of key-of ack]
  (doseq [i (range n)]
    (g/append-act! m {:lane (nth lanes (mod i (count lanes)))
                      :id (str prefix "-" i) :stamp (stamp-of i) :key (key-of i)}
                   ack)))

(defn answers-of [m prefix]
  (into {} (filter (fn [[id _]] (.startsWith ^String id (str prefix "-")))) (g/union-table m "$$answers")))

(defn wrong-reads [answers]
  (count (filter (fn [[_ a]] (not= (:read a) (expected (:key a) (:stamp a)))) answers)))

(defn committed-view-faults
  "For each answer: the copy did not move inside the event; and the tail of
  the key's run is the entry that a copy whole up to `:whole` holds, and no
  later one."
  [answers]
  {:moved (count (filter (fn [[_ a]] (not= (:whole a) (:whole-after a))) answers))
   :not-whole-prefix (count (filter (fn [[_ a]] (not= (:key-tail a) (expected (:key a) (:whole a)))) answers))})

(defn -main [& _]
  (g/run-probe!
   "p1-as-of"
   (fn []
     (with-open [ipc (rtest/create-ipc)]
       (g/launch! ipc g/Live 4)
       (let [m (g/open-module ipc (get-module-name g/Live) true)
             lanes (g/lanes-on-every-task m 3)
             rnd (java.util.Random. 20261215)]
         (g/say "PROBE 1. Rama 1.6.0, in-process, 4 tasks, 2 threads, 2 workers. 12 lanes, 3 on each task.")

         ;; ---- A
         (g/send-base! m 1 2000)
         (g/settle-base! m)
         (g/say "")
         (g/say "A. 2,000 records of the base decided: 2,000 base points, 16 pieces written in turn.")
         (g/say "   Whole on each task, read by a client:" (pr-str (into (sorted-map) (for [t (g/tasks-of m)] [t (g/whole-on m t)]))))
         (let [stamps (vec (repeatedly 4000 #(long (.nextInt rnd 2001))))
               ks (vec (repeatedly 4000 #(g/key-name (.nextInt rnd g/n-keys))))]
           (send-acts! m lanes "a" 4000 stamps ks :ack)
           (let [as (answers-of m "a")]
             (g/say "   4,000 acts, each with a stamp drawn from 0..2000 and one of the 16 pieces. Answers:" (count as)
                    ". Reads that are not the entry at the greatest point not above the stamp:" (wrong-reads as)
                    ". Reads that gave no entry (the stamp is before the piece's first):" (count (filter #(nil? (:read (val %))) as))
                    ". The guard fired:" (get @g/guard-fired "live" 0) ".")))
         ;; a trap: the stamp as an Integer
         (send-acts! m lanes "ai" 200 (fn [i] (int (+ 100 i))) (fn [i] (g/key-name (mod i g/n-keys))) :ack)
         (let [as (answers-of m "ai")]
           (g/say "   A trap. 200 acts whose stamp is an Integer (100..299) where the run's points are Longs: answers" (count as)
                  ". Reads that gave no entry:" (count (filter #(nil? (:read (val %))) as))
                  ". Reads that gave the right entry:" (- (count as) (wrong-reads as)) "."))

         ;; ---- B
         (g/say "")
         (g/say "B. The time of the one select, inside the event (System/nanoTime before and after), by the depth of the run.")
         (let [time-of (fn [prefix key-of depth-text hi]
                         (send-acts! m lanes prefix 2000 (fn [_] (inc (.nextInt rnd hi))) key-of :ack)
                         (let [as (answers-of m prefix)
                               ns (map #(:read-ns (val %)) as)]
                           (g/say (format "   %s: %d reads, wrong %d. Median %.1f us, 9 in 10 under %.1f us, slowest %.1f us."
                                          depth-text (count as) (wrong-reads as)
                                          (/ (g/median ns) 1e3) (/ (g/pct ns 0.9) 1e3) (/ (apply max ns) 1e3)))))]
           (time-of "b1" (fn [i] (g/key-name (mod i g/n-keys))) "A piece's run of 125 entries (2,000 points)" 2000)
           (time-of "b2" (fn [_] "point") "The run \"point\" of 2,000 entries" 2000)
           (let [t0 (System/nanoTime)]
             (g/send-base! m 2001 40000)
             (g/settle-base! m)
             (g/say (format "   38,000 more records of the base decided and copied to 4 tasks in %.1f s (appended one at a time by one thread, so this is the hand's pace too)."
                            (/ (- (System/nanoTime) t0) 1e9))))
           (time-of "b3" (fn [i] (g/key-name (mod i g/n-keys))) "A piece's run of 2,500 entries (40,000 points)" 40000)
           (time-of "b4" (fn [_] "point") "The run \"point\" of 40,000 entries" 40000)
           (time-of "b5" (fn [_] "point") "The run \"point\" of 40,000 entries, stamps among its first 2,000" 2000))

         ;; ---- C
         (g/say "")
         (g/say "C. Only what is committed. The base's gate now sleeps 2 ms on the task's thread after each copy it writes.")
         (reset! g/journal [])
         (swap! g/copy-sleep assoc "live" 2)
         (let [stop? (atom false)
               sent (atom 0)
               sender (future
                        (loop [i 0]
                          (when-not @stop?
                            (g/append-act! m {:lane (nth lanes (mod i (count lanes)))
                                              :id (str "c-" i) :stamp 1 :key (g/key-name (mod i g/n-keys))}
                                           :ack)
                            (reset! sent (inc i))
                            (recur (inc i)))))]
           (g/send-base! m 40001 40400)
           (g/settle-base! m)
           (reset! stop? true)
           @sender
           (swap! g/copy-sleep assoc "live" 0)
           (g/wait-until 60000 #(>= (count (answers-of m "c")) @sent))
           (let [as (answers-of m "c")
                 faults (committed-view-faults as)
                 wholes (sort (distinct (map #(:whole (val %)) as)))
                 journal @g/journal
                 batches (count (distinct (for [[t kind _ _ p] journal :when (and (= t "live") (= kind :point))] p)))]
             (g/say "   400 records of the base were decided while one thread sent acts with :ack, one after the other:" (count as) "acts answered.")
             (g/say "   Events in which the copy moved between the first read and the last:" (:moved faults)
                    ". Events in which the tail of the piece's run was not the entry of a copy whole up to the point read:" (:not-whole-prefix faults) ".")
             (g/say "   Different values of \"whole\" that the events saw:" (count wholes) "of the" batches
                    "points made (a batch of the base's gate becomes visible on a task at once, so an event sees the end of a batch and no point inside one). The first ten:"
                    (pr-str (take 10 wholes)))))

         ;; ---- D
         (g/say "")
         (g/say "D. A batch of the base's gate fails once, after copies of it were written on other tasks.")
         (reset! g/journal [])
         (let [stop? (atom false)
               sent (atom 0)
               sender (future
                        (loop [i 0]
                          (when-not @stop?
                            (g/append-act! m {:lane (nth lanes (mod i (count lanes)))
                                              :id (str "d-" i) :stamp 1 :key (g/key-name (mod i g/n-keys))}
                                           :append-ack)
                            (reset! sent (inc i))
                            (Thread/sleep 1)
                            (recur (inc i)))))]
           (rtest/pause-microbatch-topology! ipc (:name m) "base-gate")
           (g/send-base! m 40401 40900)
           (swap! g/throw-at assoc "live" {:at 40700 :where :copy})
           (rtest/resume-microbatch-topology! ipc (:name m) "base-gate")
           (g/settle-base! m)
           (Thread/sleep 500)
           (reset! stop? true)
           @sender
           (g/wait-until 120000 #(>= (count (answers-of m "d")) @sent))
           (let [as (answers-of m "d")
                 faults (committed-view-faults as)
                 journal @g/journal
                 thrown (some (fn [[t kind task i where _ ns]] (when (and (= t "live") (= kind :throw)) {:task task :i i :ns ns})) journal)
                 copies-before (count (filter (fn [[t kind _ _ _ _ ns]] (and (= t "live") (= kind :copy) thrown (< ns (:ns thrown)))) journal))
                 seen-above (count (filter (fn [[_ a]] (> (:whole a) 40400)) as))
                 seen-inside (sort (distinct (filter #(and (> % 40400) (< % 40900)) (map #(:whole (val %)) as))))]
             (g/say "   500 records of the base in the depot before the gate ran. The gate threw at record 40700 where its copy arrived, on task"
                    (:task thrown) ", after" copies-before "copies of the attempt had been written on the tasks.")
             (g/say "   Acts sent meanwhile:" @sent ". Answered:" (count as)
                    ". Events in which the copy moved inside the event:" (:moved faults)
                    ". Events whose copy was not whole up to the point read:" (:not-whole-prefix faults) ".")
             (g/say "   Events that saw a point of these 500:" seen-above
                    ". Points inside the 500 that some event saw as \"whole\" (a point where a batch ended):" (pr-str (take 12 seen-inside)) ".")
             (g/say "   Whole on each task at the end:" (pr-str (into (sorted-map) (for [t (g/tasks-of m)] [t (g/whole-on m t)]))) ".")))
         (g/say "")
         (g/say "END of probe 1."))))))

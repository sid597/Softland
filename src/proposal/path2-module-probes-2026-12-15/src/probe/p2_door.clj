(ns probe.p2-door
  "Probe 2. With base changes arriving while acts are sent, the door's read
  of \"how far this task's copy is whole\" and its append never leave a gate
  with a stamp ahead of its task's copy.

    A. 12,000 acts through the door from 8 threads into 32 lanes on 8 tasks,
       while one thread appends records of the base without a pause. The
       guard only counts, so a stamp ahead would show and not stop the run.
    B. A door that reads on another lane's task, so on another task.
    C. Red: a door that stamps one point more than it read. The guard has
       to count."
  (:require [com.rpl.rama :refer :all]
            [com.rpl.rama.path :refer :all]
            [com.rpl.rama.test :as rtest]
            [probe.gate :as g]))

(defn run-doors!
  "Sends `n-acts` acts from `threads` threads, with ids `prefix`-i.
  `read-lane-of` takes the act's lane and gives the lane whose task the
  door reads. `stamp-of` takes the point read and gives the stamp. Gives
  the read's and the send's times in ns."
  [m lanes prefix n-acts threads read-lane-of stamp-of]
  (let [q (g/door-query m)
        per (quot n-acts threads)
        workers (doall
                 (for [w (range threads)]
                   (future
                     (let [rnd (java.util.Random. (+ 7 w))]
                       (loop [i 0 reads [] sends []]
                         (if (= i per)
                           {:reads reads :sends sends}
                           (let [lane (nth lanes (.nextInt rnd (count lanes)))
                                 id (str prefix "-" w "-" i)
                                 t0 (System/nanoTime)
                                 r (foreign-invoke-query q (read-lane-of lane))
                                 t1 (System/nanoTime)
                                 _ (g/append-act! m {:lane lane :id id :stamp (long (stamp-of (:whole r)))
                                                     :key (g/key-name (.nextInt rnd g/n-keys))}
                                                  :ack)
                                 t2 (System/nanoTime)]
                             (recur (inc i) (conj reads (- t1 t0)) (conj sends (- t2 t1))))))))))
        results (mapv deref workers)]
    {:reads (mapcat :reads results) :sends (mapcat :sends results)}))

(defn answers-of [m prefix]
  (into {} (filter (fn [[id _]] (.startsWith ^String id (str prefix "-")))) (g/union-table m "$$answers")))

(defn report! [label as times base-made]
  (let [behind (map (fn [[_ a]] (- (:whole a) (:stamp a))) as)
        ahead (count (filter (fn [[_ a]] (:ahead a)) as))
        wrong (count (filter (fn [[_ a]] (and (not (:ahead a))
                                               (not= (:read a) (g/expected-as-of (:key a) (:stamp a)))))
                             as))]
    (g/say (str "   " label ":") (count as) "acts answered. Base points made in that time:" base-made ".")
    (g/say "   Acts whose stamp was ahead of the copy on their lane's task when the gate ran:" ahead ".")
    (g/say "   Reads as of the stamp that were not the right entry (acts not ahead):" wrong ".")
    (g/say (format "   How far the copy had moved on between the door's read and the gate (whole at the gate minus the stamp): none for %d acts; median %d, 99 in 100 under %d, the most %d points."
                   (count (filter zero? behind)) (g/median behind) (g/pct behind 0.99) (apply max behind)))
    (g/say (format "   The door's read: median %.2f ms, 99 in 100 under %.2f ms. The append with :ack: median %.2f ms, 99 in 100 under %.2f ms."
                   (/ (g/median (:reads times)) 1e6) (/ (g/pct (:reads times) 0.99) 1e6)
                   (/ (g/median (:sends times)) 1e6) (/ (g/pct (:sends times) 0.99) 1e6)))
    ahead))

(defn -main [& _]
  (g/run-probe!
   "p2-door"
   (fn []
     (with-open [ipc (rtest/create-ipc)]
       (g/launch! ipc g/Live 8)
       (swap! g/guard-mode assoc "live" :count)
       (let [m (g/open-module ipc (get-module-name g/Live) true)
             lanes (g/lanes-on-every-task m 4)
             here (g/pstate m "$$here")
             task-of (into {} (for [l lanes] [l (long (foreign-select-one (keypath "task") here {:pkey l}))]))
             ;; for the red run: a lane on the next task
             other-lane (into {} (for [l lanes]
                                   [l (first (filter #(= (task-of %) (mod (inc (task-of l)) 8)) lanes))]))
             stop? (atom false)
             base-i (atom 0)
             base-thread (fn []
                           (future
                             (loop []
                               (when-not @stop?
                                 (let [i (swap! base-i inc)]
                                   (foreign-append! (:base m) (g/base-record i) :append-ack))
                                 (recur)))))]
         (g/say "PROBE 2. Rama 1.6.0, in-process, 8 tasks, 2 threads, 2 workers. 32 lanes, 4 on each task.")
         (g/say "The door: one query on the lane's task gives how far the copy there is whole; the act is appended with that point as its stamp, with :ack.")

         ;; ---- A
         (g/say "")
         (g/say "A. 8 door threads, 12,000 acts, while one thread appends records of the base as fast as the depot takes them.")
         (let [b0 @base-i
               bt (base-thread)
               times (run-doors! m lanes "a" 12000 8 identity identity)
               _ (reset! stop? true)
               _ @bt
               made (- @base-i b0)]
           (swap! (:base-sent m) + made)
           (g/settle-base! m)
           (g/wait-until 60000 #(>= (count (answers-of m "a")) 12000))
           (report! "The door reads on the lane's own task" (answers-of m "a") times made)
           (g/say "   The guard's own count for this module:" (get @g/guard-fired "live" 0) "."))

         ;; ---- B
         (g/say "")
         (g/say "B. The same, 4,000 acts, with a door that reads on the task of ANOTHER lane.")
         (reset! stop? false)
         (let [b0 @base-i
               fired0 (get @g/guard-fired "live" 0)
               bt (base-thread)
               times (run-doors! m lanes "b" 4000 8 other-lane identity)
               _ (reset! stop? true)
               _ @bt
               made (- @base-i b0)]
           (swap! (:base-sent m) + made)
           (g/settle-base! m)
           (g/wait-until 60000 #(>= (count (answers-of m "b")) 4000))
           (let [ahead (report! "The door reads on another task" (answers-of m "b") times made)]
             (g/say "   The guard's own count rose by:" (- (get @g/guard-fired "live" 0) fired0)
                    ". This door was caught:" (if (pos? ahead) "yes" "no, not once in this run") ".")))

         ;; ---- C
         (g/say "")
         (g/say "C. Red. 2,000 acts with a door that reads on the lane's own task and stamps ONE POINT MORE than it read.")
         (reset! stop? false)
         (let [b0 @base-i
               fired0 (get @g/guard-fired "live" 0)
               bt (base-thread)
               times (run-doors! m lanes "c" 2000 8 identity inc)
               _ (reset! stop? true)
               _ @bt
               made (- @base-i b0)]
           (swap! (:base-sent m) + made)
           (g/settle-base! m)
           (g/wait-until 60000 #(>= (count (answers-of m "c")) 2000))
           (let [ahead (report! "The door stamps one point ahead" (answers-of m "c") times made)]
             (g/say "   The guard's own count rose by:" (- (get @g/guard-fired "live" 0) fired0)
                    ". The check can fail:" (g/yes-no (pos? ahead)) ".")))
         (g/say "")
         (g/say "END of probe 2."))))))

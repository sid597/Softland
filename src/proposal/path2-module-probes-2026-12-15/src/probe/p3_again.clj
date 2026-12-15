(ns probe.p3-again
  "Probe 3. A second module over mirrors of the two depots gives the same
  tables when its lanes' gate is started after its base's gate has read the
  base's depot to its end. Started together, the guard fires.

    The first module. 3,000 records of the base and 6,000 acts through the
    door, sent at the same time, so the acts carry stamps all along the
    base's line.

    S. Stepwise. The second module is launched with the base's gate alone.
       When that gate has read the base's depot to its end, a module update
       adds the lanes' gate. Then both modules' tables are held against each
       other. Then the tail: more of both is sent to the first module while
       the second follows.
    T. Together. A second module with both gates from its launch, and the
       guard that throws.
    N. No guard. The same, with a gate that judges at whatever its copy
       holds: what the guard is for."
  (:require [com.rpl.rama :refer :all]
            [com.rpl.rama.path :refer :all]
            [com.rpl.rama.test :as rtest]
            [probe.gate :as g]))

(defn load-live!
  "Sends records `from`..`to` of the base from one thread and `n-acts` acts
  through the door from 4 threads, at the same time."
  [m lanes prefix from to n-acts]
  (let [q (g/door-query m)
        bt (future (g/send-base! m from to))
        per (quot n-acts 4)
        doors (doall (for [w (range 4)]
                       (future
                         (let [rnd (java.util.Random. (+ 100 w from))]
                           (dotimes [i per]
                             (g/door-send! m q (nth lanes (.nextInt rnd (count lanes)))
                                           (str prefix "-" w "-" i)
                                           (g/key-name (.nextInt rnd g/n-keys))
                                           :ack))))))]
    @bt
    (run! deref doors)
    (g/settle-base! m)))

(defn tables-of [m]
  {:answers (into {} (for [[id a] (g/union-table m "$$answers")] [id (g/answer-core a)]))
   :last (g/union-table m "$$last")
   :copy (into (sorted-map) (for [t (g/tasks-of m)] [t (g/copy-on m t)]))
   :points (g/union-table m "$$base-points")})

(defn compare! [label live other]
  (let [d-ans (g/differences (:answers live) (:answers other))
        d-last (g/differences (:last live) (:last other))
        d-copy (reduce + (for [t (keys (:copy live))]
                           (g/differences (get-in live [:copy t]) (get-in other [:copy t]))))
        d-points (g/differences (:points live) (:points other))]
    (g/say (str "   " label ":") "answers in the first module" (count (:answers live)) ", in the second" (count (:answers other))
           ". Answers that differ (the number in the lane, the stamp, the entry read):" d-ans
           ". Lanes whose last number differs:" d-last
           ". Runs of the copy that differ, all tasks:" d-copy
           ". Base points that differ:" d-points ".")
    (+ d-ans d-last d-copy d-points)))

(def stepwise-name (get-module-name g/AgainBaseOnly))

(defn follow!
  "Waits until the second module's lanes' gate has answered `n` acts, or the
  time is up. Gives the ms it took, or nil."
  [m2 n timeout-ms]
  (let [t0 (System/currentTimeMillis)]
    (when (g/wait-until timeout-ms #(try (>= (g/answers-count m2) n) (catch Throwable _ false)))
      (- (System/currentTimeMillis) t0))))

(defn -main [& _]
  (g/run-probe!
   "p3-again"
   (fn []
     (with-open [ipc (rtest/create-ipc)]
       (g/launch! ipc g/Live 4)
       (swap! g/guard-mode assoc "live" :count "stepwise" :throw "together" :throw "noguard" :none)
       (let [m (g/open-module ipc (get-module-name g/Live) true)
             lanes (g/lanes-on-every-task m 4)]
         (g/say "PROBE 3. Rama 1.6.0, in-process. Every module: 4 tasks, 2 threads, 2 workers.")
         (load-live! m lanes "x" 1 3000 6000)
         (g/wait-until 60000 #(>= (g/answers-count m) 6000))
         (let [live (tables-of m)
               stamps (map :stamp (vals (:answers live)))]
           (g/say "")
           (g/say "The first module: 3,000 base points, " (count (:answers live)) "acts answered. Stamps from" (apply min stamps) "to" (apply max stamps)
                  ", " (count (distinct stamps)) "different. Its guard counted:" (get @g/guard-fired "live" 0) ".")

           ;; ---- S
           (g/say "")
           (g/say "S. Stepwise: the base's gate first.")
           (let [t0 (System/currentTimeMillis)]
             (g/launch! ipc g/AgainBaseOnly 4)
             (rtest/wait-for-microbatch-processed-count ipc stepwise-name "base-gate" 3000 900000)
             (let [m2 (g/open-module ipc stepwise-name false)
                   t1 (System/currentTimeMillis)]
               (g/say "   Launched with the base's gate alone; it read the 3,000 records in" (- t1 t0) "ms (launch included). Whole on each task:"
                      (pr-str (into (sorted-map) (for [t (g/tasks-of m2)] [t (g/whole-on m2 t)]))) ".")
               (let [updated (try (rtest/update-module! ipc g/AgainBoth) :ok
                                  (catch Throwable t (g/error-text t)))
                     t2 (System/currentTimeMillis)]
                 (g/say "   The module update that adds the lanes' gate and the door's read:" (str updated) ", in" (- t2 t1) "ms.")
                 (when (= :ok updated)
                   (let [took (follow! m2 6000 300000)]
                     (g/say "   The lanes' gate answered 6,000 acts in" (str took) "ms. The guard fired:" (get @g/guard-fired "stepwise" 0) "times.")
                     (compare! "Stepwise against the first module" live (tables-of m2)))

                   ;; the tail
                   (g/say "   The tail: 500 more records of the base and 2,000 more acts are sent to the first module while the second follows.")
                   (load-live! m lanes "y" 3001 3500 2000)
                   (g/wait-until 60000 #(>= (g/answers-count m) 8000))
                   (rtest/wait-for-microbatch-processed-count ipc stepwise-name "base-gate" 3500 900000)
                   (let [took (follow! m2 8000 600000)
                         live2 (tables-of m)]
                     (g/say "   The second module answered all 8,000:" (if took (str "yes, " took " ms after the first module had") "NO, not in 600 s")
                            ". Its guard fired:" (get @g/guard-fired "stepwise" 0) "times in all.")
                     (compare! "After the tail" live2 (tables-of m2)))))))

           ;; ---- T
           (g/say "")
           (g/say "T. Together: both gates from the launch, the guard throws.")
           (let [live2 (tables-of m)
                 n (count (:answers live2))
                 t0 (System/currentTimeMillis)
                 short (fn [x] (let [x (str x)] (subs x 0 (min 260 (count x)))))
                 launched (try (g/launch! ipc g/AgainTogether 4) :ok
                               (catch Throwable t (short (g/error-text t))))
                 t1 (System/currentTimeMillis)]
             (g/say "   Launched over the same depots (" n "acts, 3,500 records of the base). The launch call:" (str launched) ", after" (- t1 t0) "ms."
                    "The guard had fired:" (get @g/guard-fired "together" 0) "times by then.")
             (let [m3 (try (g/retrying 120 #(g/open-module ipc (get-module-name g/AgainTogether) false))
                           (catch Throwable t (g/say "   The module could not be read in 120 s:" (short (g/error-text t))) nil))]
               (when m3
                 (let [took (follow! m3 n 300000)
                       t2 (System/currentTimeMillis)
                       so-far (try (g/answers-count m3) (catch Throwable _ "not readable"))]
                   (g/say "   All acts answered:" (if took (str "yes, " (- t2 t0) " ms after the launch began") (str "NO, not in 300 s; answered so far: " so-far)) ".")
                   (when took
                     (compare! "Together against the first module" live2 (g/retrying 180 #(tables-of m3))))))
               (g/say "   The guard fired" (get @g/guard-fired "together" 0) "times in all; each firing is a throw in the lanes' gate.")
               (g/say "   The module is destroyed before the next scenario:"
                      (try (rtest/destroy-module! ipc (get-module-name g/AgainTogether)) "done"
                           (catch Throwable t (short (g/error-text t)))))))

           ;; ---- N
           (g/say "")
           (g/say "N. No guard: both gates from the launch, and the gate judges at whatever its copy holds.")
           (let [live2 (tables-of m)
                 n (count (:answers live2))]
             (g/launch! ipc g/AgainNoGuard 4)
             (let [m4 (g/retrying 180 #(g/open-module ipc (get-module-name g/AgainNoGuard) false))
                   took (follow! m4 n 300000)]
               (rtest/wait-for-microbatch-processed-count ipc (get-module-name g/AgainNoGuard) "base-gate" 3500 900000)
               (g/say "   All acts answered:" (if took "yes" "NO") ".")
               (let [d (compare! "No guard against the first module" live2 (g/retrying 60 #(tables-of m4)))]
                 (g/say "   The guard is what keeps the second run the same:" (g/yes-no (pos? d)) "(differences without it:" d ").")))))
         (g/say "")
         (g/say "END of probe 3."))))))

(ns softland.store.second-run-proof
  "A second run of the gates over the two depots, and the rules editions, on
  Rama's in-process cluster (`R4/builds/H.md`, sentences 5, 17, 18 and 19).
  It requires Rama.

  `First` is `Store` with a table of two editions: the shipped first, and a
  second that is this proof's own. The second reads two keys that edition 1
  does not know. `[:frozen]` is the base's: the edition's `:copies` writes
  it, and it reaches every task. `[:last-sender]` is the lane's: the code's
  `writes` is wrapped here, as a later build would change it, to keep who
  sent the lane's last taken act. While the base is frozen nobody writes
  twice in a row. Nothing under `module/` is changed for either key.

  The modules of the second run hold mirrors of `First`'s two depots and
  tables of their own. Each is launched with the base's gate alone; when
  that has read its depot to the end, an update adds the lanes' gate. One has
  First's number of tasks, one another, and to the first of them `First` goes on
  being written while it follows. Two more start both gates at once, so that
  acts wait for the base, and lose a worker twice while they do.

    flock <the cluster's lock> clojure -M:store-module -m softland.store.second-run-proof"
  (:require [clojure.java.io :as io]
            [com.rpl.rama :refer :all]
            [com.rpl.rama.test :as rtest]
            [softland.store.cluster-hand :as cluster :refer [say until with-vars]]
            [softland.store.gate.join :as join]
            [softland.store.gate.rules :as rules]
            [softland.store.gate.seam :as seam]
            [softland.store.hand :as hand]
            [softland.store.module :as module]
            [softland.store.module.walk :as walk]
            [softland.store.pins-proof :as pins]
            [softland.store.record.in-memory :as mem]
            [softland.store.record.keys :as keys]))

;; --------------------------------------------------------- the two editions

(def ^:private freezing "The cap that freezes the base, for edition 2." 1000013)

(def second-edition
  {:edition 2
   :sight (:sight (rules/editions 1))
   :needs (fn [ctx have]
            (concat ((:needs join/edition) ctx have) (when-not (:base? ctx) [[:base [:frozen]] [:entry [:last-sender]]])))
   :judge (fn [ctx have]
            (if (and (get have [:base [:frozen]]) (= (get-in ctx [:act :who]) (get have [:entry [:last-sender]])))
              {:verdict [:refused :code] :effects {:starts [] :ends []} :notes {:why :twice-in-a-row-while-frozen}}
              ((:judge join/edition) ctx have)))
   :copies (fn [_ _ effects]
             (for [it (:starts effects) :when (= :cap (:kind it))] [[:frozen] (= freezing (get-in it [:payload 1 1]))]))})

(def two-editions (assoc rules/editions 2 second-edition))
(def with-a-gap (assoc rules/editions 3 (assoc second-edition :edition 3)))

(def ^:private named "softland.store.second-run-proof/two-editions")
(def ^:private given {:rules named :hop? false})
(def ^:private given-hop {:rules named :hop? true})

(def ^:private writes-as-built seam/writes)
(defn- writes-with-the-new-key [lane position point effects have]
  (conj (writes-as-built lane position point effects have) [:entry lane [:last-sender] (:sender effects)]))

;; ------------------------------------------------------------- the modules

(defmodule First [setup topologies]
  (declare-depot setup *streaming-depot (hash-by :lane))
  (declare-depot setup *microbatch-depot (hash-by :lane))
  (module/add-gates-and-reads setup topologies given))

(def ^:private first-name (get-module-name First))

(defmodule AgainBase {:module-name "a-second-run"} [setup topologies]
  (mirror-depot setup *streaming-depot first-name "*streaming-depot")
  (mirror-depot setup *microbatch-depot first-name "*microbatch-depot")
  (module/add-base-gate setup topologies given))

(defmodule AgainBoth {:module-name "a-second-run"} [setup topologies]
  (mirror-depot setup *streaming-depot first-name "*streaming-depot")
  (mirror-depot setup *microbatch-depot first-name "*microbatch-depot")
  (module/add-gates-and-reads setup topologies given))

(defmodule OtherBase {:module-name "a-second-run-on-other-tasks"} [setup topologies]
  (mirror-depot setup *streaming-depot first-name "*streaming-depot")
  (mirror-depot setup *microbatch-depot first-name "*microbatch-depot")
  (module/add-base-gate setup topologies given-hop))

(defmodule OtherBoth {:module-name "a-second-run-on-other-tasks"} [setup topologies]
  (mirror-depot setup *streaming-depot first-name "*streaming-depot")
  (mirror-depot setup *microbatch-depot first-name "*microbatch-depot")
  (module/add-gates-and-reads setup topologies given-hop))

;; A module's body runs where it is defined, so a table with a gap stops the
;; definition: the form is kept here and evaluated by the check.
(def ^:private gapped
  '(defmodule Gapped [setup topologies]
     (declare-depot setup *streaming-depot (hash-by :lane))
     (declare-depot setup *microbatch-depot (hash-by :lane))
     (module/add-gates-and-reads setup topologies {:rules "softland.store.second-run-proof/with-a-gap" :hop? false})))

;; -------------------------------------------------------------- the things

(def ^:private way-2 (hand/item (second (hand/policy-acts :second-way [(hand/piece :sign-in-way :key)])) 0))
(defn- policy [pick pieces & [ends]] (apply hand/her (hand/policy-acts pick pieces ends)))
(defn- cap [pick n] (policy [:cap pick] [(hand/piece :cap {:counts :items-started :at-most n})]))

(def ^:private people (range 1 9))

(defn- base-things
  "The base's line: its people, then the cap changed over and over, by
  edition 1 and then by 2, a way ended and keys revoked between."
  []
  (let [start (concat hand/first-acts (policy :second-way [(hand/piece :sign-in-way :key)])
                      (mapcat #(hand/her (hand/came-in %)) (rest people))
                      (mapcat #(hand/her (hand/another-key % [% :phone]) (:record (hand/agent-of %))) people))
        by-1 (mapcat #(cap % (if (odd? %) 100000 40)) (range 20))
        ends (concat (policy :end-the-way [] [way-2])
                     (mapcat #(hand/her (hand/by % (hand/act (hand/person %) hand/base [:revoke %] [:person (hand/person %)] {:ends [(hand/item (hand/another-key % [% :phone]) 0)]}))) people))
        by-2 (mapcat #(cap % (nth [freezing 100000 40 freezing 200000] (mod % 5))) (range 20 60))]
    (vec (map-indexed (fn [i [edition s]] (hand/stamped s {:time i :edition edition}))
                      (concat (map vector (repeat 1) (concat start by-1 ends)) (map vector (repeat 2) by-2))))))

(def ^:private lanes
  (for [j (range 48)] (hand/lane (inc (mod j 8)) [:again j])))

(defn- lane-things
  "Sixty acts of one lane and its making, stamped all along the base's line
  from `from` to `to`; the second half by edition 2."
  [j {:keys [who] :as l} from to]
  (let [at (fn [i] (+ from (quot (* i (- to from)) 60)))
        thing (fn [s i edition] (hand/stamped s {:time (+ (* 1000 j) i) :base (at i) :edition edition}))]
    (concat [(thing (first (hand/her (:make l))) 0 1)]
            (for [i (range 60)]
              (thing (hand/sent (first (first (hand/her (hand/traffic l i)))) (if (= 5 (mod (+ i j) 7)) way-2 hand/way)) i (if (< i 30) 1 2)))
            ;; the last of each lane, by which a run knows that it is through
            [(thing (first (hand/her (hand/write l :last hand/part-b 1 :t who))) 60 1)])))

(defn- two-editions-in-one-lane
  "`[thing edition verdict]` for a lane's acts in their order: what each is
  stamped with, which edition judges it, and what that says. `open` and
  `frozen` are base points, each later than the one before."
  [{:keys [open-1 frozen-1 open-2 frozen-2]}]
  (let [l (hand/lane 2 :both-editions)
        w (fn [k part base edition] (hand/stamped (first (hand/her (hand/write l k part 1 :t "x"))) {:time 1 :base base :edition edition}))]
    [[(hand/stamped (first (hand/her (:make l))) {:time 1 :base open-1 :edition 1}) 1 :taken]
     ;; frozen: edition 1 does not know of it, edition 2 refuses her second act in a row
     [(w 1 hand/part-a frozen-1 1) 1 :taken]
     [(w 2 hand/part-b frozen-1 2) 2 [:refused :code]]
     ;; a place that edition 2 has taken an act in judges a later act stamped 1 by edition 2
     [(w 3 hand/part-a open-2 2) 2 :taken]
     [(w 4 hand/part-a frozen-2 1) 2 [:refused :code]]
     ;; another place of the lane has judged by edition 1 alone
     [(w 5 hand/part-b frozen-2 1) 1 :taken]]))

(defn- frozen-points
  "Four points of a base in their order: not frozen, frozen, not frozen,
  frozen."
  [base-record]
  (let [run (get-in base-record [:copy [:frozen]])
        [[f1 _]] (filter val run)
        [[o2 _]] (filter (fn [[p v]] (and (< f1 p) (not v))) run)
        [[f2 _]] (filter (fn [[p v]] (and (< o2 p) v)) run)]
    {:open-1 (dec f1) :frozen-1 f1 :open-2 o2 :frozen-2 f2}))

;; ----------------------------------------------------------------- running

(def ^:private results (atom []))
(defn- check! [sentence ok? red-ok?]
  (swap! results conj (and (true? (boolean ok?)) (not red-ok?)))
  (say (if ok? "PASSED" "FAILED") sentence)
  (say "   shown red:" (if red-ok? "NO, it still passes with its rule broken" "FAILED with its rule broken")))
(defn- noted [& xs] (apply say (str "    " (cluster/at-second) " s:") xs))

(def ^:private fired "How often a gate looked at a record that it could not judge yet." (atom 0))
(def ^:private not-judged-as-built walk/not-judged?)
(defn- counting-not-judged [x] (let [waits? (not-judged-as-built x)] (when waits? (swap! fired inc)) waits?))

(def ^:private placed-all-as-built keys/placed-all)
(defn- crashing-once
  "`keys/placed-all`, which gives the act of each of these ids, the first time
  it is judged, a last write that its table cannot take: its worker goes down
  with the act's other writes made."
  [down ids]
  (fn [puts]
    (let [id (some (fn [[t _ x]] (when (= :ids t) x)) puts)]
      (if (and (ids id) (not (@down id)))
        (do (swap! down conj id) (conj (placed-all-as-built puts) [:line "a crash" 0 "no row"]))
        (placed-all-as-built puts)))))

(defn- append-in-order! [{:keys [ipc name]} depot-name things]
  (let [depot (foreign-depot ipc name depot-name)]
    (doseq [x things] (foreign-append! depot x :append-ack))))

(defn- append-lanes!
  "Each lane's things in their order, the lanes side by side."
  [m by-lane]
  (dorun (pmap #(append-in-order! m "*streaming-depot" %) by-lane)))

(defn- through!
  "Waits until a module has judged each of these things, and gives it."
  [{:keys [ipc name] :as m} things]
  (let [q (foreign-query ipc name "answer-by-act-id")]
    (if (until 240000 #(every? (fn [x] (or (foreign-invoke-query q (:lane x) (:act-id x)) (do (Thread/sleep 200) nil))) things))
      m
      (throw (ex-info "a run did not get through its depots" {:module name})))))

(defn- differ
  "Where two modules' tables are not the same, the base's copy on every task
  among them, and the lanes of the second in which an act still waits."
  [a b]
  (vec (concat (for [gate [:lanes :base] d (cluster/differences (update (gate a) :entries #(apply dissoc % (clojure.core/keys (cluster/strays (gate a)))))
                                                                (update (gate b) :entries #(apply dissoc % (clojure.core/keys (cluster/strays (gate b)))))
                                                                cluster/tables-of-a-gate)]
                 (into [gate] d))
               (for [[task copy] (map-indexed vector (concat (:copies a) (:copies b))) :when (not= copy (first (:copies a)))] [:copy-on task])
               (for [lane (set (concat (clojure.core/keys (:things (:waiting b))) (:lanes (:waiting b))))] [:waits lane]))))

(defn- second-run!
  "Launches a module with the base's gate alone, waits until that has read
  `n` things, adds the lanes' gate, and runs `meanwhile`. Gives the module."
  [ipc base-alone both config n meanwhile]
  (let [m (cluster/launch! ipc base-alone config)]
    (cluster/batches-done! m n)
    (noted (:name m) "has read the base's" n "things with its base's gate alone, on" (:tasks config) "tasks")
    (rtest/update-module! ipc both)
    (meanwhile)
    m))

(defn- starts?
  "Whether the module with a gap in its table can be defined and launched."
  [ipc]
  (binding [*ns* (the-ns 'softland.store.second-run-proof)]
    (try (rtest/launch-module! ipc @(eval gapped) {:tasks 2 :threads 2}) true
         (catch Throwable t
           (noted "the deploy ended with:" (pr-str (some #(when (:faults (ex-data %)) [(ex-message %) (ex-data %)]) (take-while some? (iterate ex-cause t)))))
           false))))

(defn- prove! [ipc]
  (let [base (base-things)
        base-record (hand/made-of (rules/gate named true) base)
        newest (mem/copy-whole-to base-record)
        ;; the second half of the base's line is written while the second run follows
        cut (- (count base) 60)
        [early-base late-base] (split-at cut base)
        early-newest (mem/copy-whole-to (hand/made-of (rules/gate named true) early-base))
        people-in 24
        early-lanes (vec (map-indexed (fn [j l] (lane-things j l people-in early-newest)) (take 40 lanes)))
        late-lanes (vec (map-indexed (fn [j l] (lane-things (+ 40 j) l early-newest newest)) (drop 40 lanes)))
        points (frozen-points (hand/made-of (rules/gate named true) early-base))
        story (two-editions-in-one-lane points)
        both-lane (:lane (ffirst story))
        lasts (fn [by-lane] (mapv last by-lane))

        m (cluster/launch! ipc First {:tasks 32 :threads 8 :workers 2})
        _ (append-in-order! m "*microbatch-depot" early-base)
        _ (through! m [(last early-base)])
        _ (append-lanes! m (conj early-lanes (map first story)))
        _ (through! m (conj (lasts early-lanes) (first (last story))))
        _ (noted "the first module:" (count early-base) "things of the base," early-newest "points;" (reduce + (map count early-lanes)) "things of" (count early-lanes) "lanes")

        tail! (fn []
                (let [fired-before @fired]
                  (append-in-order! m "*microbatch-depot" late-base)
                  (through! m [(last late-base)])
                  (append-lanes! m late-lanes)
                  (through! m (lasts late-lanes))
                  (noted "while the second module followed, the first took" (count late-base) "things of the base more and" (reduce + (map count late-lanes)) "of lanes")
                  (- @fired fired-before)))
        every-last (concat (lasts early-lanes) (lasts late-lanes) [(first (last story)) (last base)])
        again (second-run! ipc AgainBase AgainBoth {:tasks 32 :threads 8 :workers 2} (count early-base) tail!)
        _ (through! again every-last)
        _ (noted "the second module is through; its guard has fired" @fired "times")
        firsts (cluster/all-tables m)
        seconds (cluster/all-tables again)
        made (cluster/remade (cluster/depot-things m "*microbatch-depot") (cluster/depot-things m "*streaming-depot") named)
        off-pure (cluster/differ-from-remade firsts made)
        off-second (differ firsts seconds)
        _ (noted "the first module against the pure step:" (if (empty? off-pure) "no difference" (pr-str (take 5 off-pure)))
                 "; the second against the first:" (if (empty? off-second) "no difference" (pr-str (take 5 off-second))))
        _ (rtest/destroy-module! ipc (:name again))

        fired-before @fired
        other (second-run! ipc OtherBase OtherBoth {:tasks 8 :threads 4 :workers 1} (count base) (fn []))
        _ (through! other every-last)
        others (cluster/all-tables other)
        off-other (differ firsts others)
        _ (noted "on 8 tasks, against the first on 32:" (if (empty? off-other) "no difference" (pr-str (take 5 off-other))) "; its guard fired" (- @fired fired-before) "times")
        _ (rtest/destroy-module! ipc (:name other))

        ;; both gates at once, so that the lanes' gate meets hundreds of acts
        ;; ahead of its copy: on the first's number of tasks, and on another
        ;; in each a worker goes down at the last write of the 31st act of two
        ;; lanes, while most of their acts wait
        at-once (fn [module config]
                  (let [before @fired from (cluster/at-second)
                        down (atom #{})
                        to-crash (set (map #(:act-id (nth % 30)) (take 2 early-lanes)))
                        x (with-vars [#'keys/placed-all (crashing-once down to-crash)]
                            (through! (cluster/launch! ipc module config) every-last))
                        off (cond-> (differ firsts (cluster/all-tables x)) (not= to-crash @down) (conj [:no-worker-went-down]))]
                    (noted "both gates started at once, on" (:tasks config) "tasks:" (if (empty? off) "no difference" (pr-str (take 5 off))) "; the guard fired" (- @fired before) "times; a worker went down in the middle of" (count @down) "acts;" (- (cluster/at-second) from) "s")
                    (rtest/destroy-module! ipc (:name x))
                    off))
        off-together (into (at-once AgainBoth {:tasks 32 :threads 8 :workers 2}) (at-once OtherBoth {:tasks 8 :threads 4 :workers 1}))
        ;; the same with no guard
        off-unguarded (with-vars [#'seam/resume (let [f seam/resume] (fn [state got] (f state (if (and (= :frame (:stage state)) (not (:base? state))) (assoc (vec got) 2 1000000) got))))]
                        (let [x (cluster/launch! ipc OtherBoth {:tasks 8 :threads 4 :workers 1})]
                          (through! x every-last)
                          (differ firsts (cluster/all-tables x))))]
    (noted "the same with no guard:" (if (empty? off-unguarded) "no difference" (pr-str (take 3 off-unguarded))))
    (noted "records of ids in the first module:" (count (:ids (:lanes firsts))) "and" (count (:ids (:base firsts))))
    (check! "5. A second run of the gates over the two depots gives the same tables, with the base read by the lanes' gate, and on another number of tasks."
            (and (empty? off-pure) (empty? off-second) (empty? off-other) (empty? off-together) (< 2500 (count (:ids (:lanes firsts)))))
            (empty? off-unguarded))

    ;; ---------------------------------------------------------- 17
    (let [rows (fn [tables] (mapv (juxt #(get-in % [:point :edition]) :verdict) (cluster/line-rows (:lanes tables) both-lane)))
          expected (mapv (comp vec rest) story)
          by-a-table (fn [editions]
                       (cluster/line-rows {:line (:line (hand/tables-of (hand/made-of (assoc mem/empty-record :copy (:copy base-record)) {:base? false :editions editions} (map first story))))} both-lane))]
      (noted "an act's stamp, the edition that judged it and its verdict:" (pr-str (map (fn [[th] r] [(:rules-edition th) r]) story (rows firsts))))
      (check! "17. Two rules editions are in the table. An act stamped with the first is judged by the first, on a second run too; a place that has judged by the second judges a later act stamped with the first by the second. The fixture of each edition gives its pinned digest, and a change to the first edition's code turns its pin red."
              (and (= expected (rows firsts) (rows seconds) (rows others))
                   (with-vars [#'seam/writes writes-as-built] (empty? (pins/moved rules/editions)))
                   (with-vars [#'seam/writes writes-as-built] (= [1] (pins/moved (assoc rules/editions 1 (join/edition-of (assoc join/deployed :act-size 2)))))))
              ;; edition 1 with the code of edition 2
              (= expected (mapv (juxt #(get-in % [:point :edition]) :verdict) (by-a-table {1 (assoc second-edition :edition 1) 2 second-edition}))))

      ;; ---------------------------------------------------------- 19
      (let [new-keys-at-work? (fn [tables]
                                (and (every? #(contains? % (keys/copy-key [:frozen])) (:copies tables))
                                     (every? #(contains? (:entries (:lanes tables)) (keys/under-lane (:lane %) [:last-sender])) lanes)
                                     (some #(= :twice-in-a-row-while-frozen (:why %)) (mapcat vals (vals (:line (:lanes tables)))))))
            named-there? (some #(re-find #"frozen|last-sender" (slurp %))
                               (cons (io/file "src-store/softland/store/module.clj") (filter #(.endsWith (.getName ^java.io.File %) ".clj") (file-seq (io/file "src-store/softland/store/module")))))]
        (check! "19. The topology names no table of the judge: a new key of the judge is added, read and written with no change under `module/`."
                (and (new-keys-at-work? firsts) (new-keys-at-work? seconds) (not named-there?))
                ;; an edition that does not ask for the keys
                (some #(= :twice-in-a-row-while-frozen (:why %))
                      (by-a-table {1 join/edition 2 (assoc second-edition :needs (:needs join/edition))})))))

    ;; ---------------------------------------------------------- 18
    (check! "18. A module whose table of editions has a gap does not start."
            (not (starts? ipc))
            (with-vars [#'rules/checked identity] (not (starts? ipc))))))

(defn -main [& _]
  (let [ipc (rtest/create-ipc)
        ok (try (with-vars [#'seam/writes writes-with-the-new-key #'walk/not-judged? counting-not-judged] (prove! ipc))
                (every? true? @results)
                (catch Throwable t (say "THE RUN DID NOT REACH ITS END:" (str t) (pr-str (ex-data t))) (.printStackTrace t) false))]
    (try (.close ^java.io.Closeable ipc) (catch Throwable _ nil))
    (say (if ok (str "all " (count @results) " sentences passed, each shown red") "NOT all sentences passed and shown red"))
    (shutdown-agents)
    (System/exit (if ok 0 1))))

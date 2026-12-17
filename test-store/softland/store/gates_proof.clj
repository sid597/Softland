(ns softland.store.gates-proof
  "The two gates on Rama's in-process cluster, through the door
  (`R4/builds/H.md`, sentences 2, 3, 4, 6, 7, 8, 11 to 14, 16, 19 and 21). It
  requires Rama.

  `Store` is launched with 32 tasks and given a base, 96 lanes, 10,000 acts
  while the base changes, things that no door made, and a worker that goes
  down in the middle of an act. Then every table on every task is held to
  what the pure step (`softland.store.gate.seam/step`) makes of the two
  depots, so each sentence that the pure proofs hold of the step is held of
  the module for these acts too.

  Each sentence is then run once with its rule broken, and must fail. A red
  run leaves the tables wrong, so all of them come after that comparison.

  `Uneven` is a module of this proof: the store's lanes' gate and door's
  read over a copy that the proof writes itself, task by task. On `Store`
  the tasks get a batch within milliseconds of each other, and a door that
  reads the wrong task was not caught in 4,000 acts (probe 2 of 15
  December); here one task can be held back.

    flock <the cluster's lock> clojure -M:store-module -m softland.store.gates-proof"
  (:require [clojure.java.io :as io]
            [clojure.string :as str]
            [com.rpl.rama :refer :all]
            [com.rpl.rama.ops :as ops]
            [com.rpl.rama.path :refer :all]
            [com.rpl.rama.test :as rtest]
            [softland.store.cluster-hand :as cluster :refer [say until with-vars]]
            [softland.store.door :as door]
            [softland.store.door.ids :as ids]
            [softland.store.gate.join :as join]
            [softland.store.gate.rules :as rules]
            [softland.store.gate.seam :as seam]
            [softland.store.hand :as hand]
            [softland.store.module :as module]
            [softland.store.module.door-reads :as door-reads]
            [softland.store.module.walk :as walk]
            [softland.store.record.in-memory :as mem]
            [softland.store.record.keys :as keys]
            [softland.store.record.tables :as tables])
  (:import [java.io PushbackReader]
           [java.util.concurrent ConcurrentLinkedQueue]))

(def tasks 32)

;; ------------------------------------------------------------- the checks

(def ^:private results (atom []))

(defn- check!
  "Prints a sentence after its word. `red` is the same check with the rule
  broken: it must not hold."
  [sentence ok? red-ok?]
  (swap! results conj (and (true? (boolean ok?)) (not red-ok?)))
  (say (if ok? "PASSED" "FAILED") sentence)
  (say "   shown red:" (if red-ok? "NO, it still passes with its rule broken" "FAILED with its rule broken")))

(defn- noted [& xs] (apply say (str "    " (cluster/at-second) " s:") xs))

;; -------------------------------------------------------- the uneven module

(defmodule Uneven [setup topologies]
  (declare-depot setup *streaming-depot (hash-by :lane))
  (declare-depot setup *microbatch-depot (hash-by :lane))
  (declare-depot setup *copy-depot (hash-by :lane))
  (let [mb (microbatch-topology topologies "microbatch-gate")]
    (declare-pstate mb $$copy tables/copy)
    (declare-pstate mb $$microbatch-ids tables/ids)
    (declare-pstate mb $$microbatch-entries tables/entries)
    (<<sources mb
      (source> *copy-depot :> %given)
      (%given :> {:keys [*copies]})
      (ops/explode *copies :> [_ *key *base-point *value])
      (local-transform> [(keypath *key *base-point) (termval *value)] $$copy)))
  (module/add-lanes-gate setup topologies module/given))

;; --------------------------------------------------------- what is counted

(def ^:private held-back "How often the lanes' gate looked at an act that it could not judge yet." (atom 0))
(def ^:private steps "[thread :begin|:end nanos] of each walk." (ConcurrentLinkedQueue.))
(def ^:private reads-seen "The shape and key word of a read, to the most entries it gave." (atom {}))

(def ^:private not-judged-as-built walk/not-judged?)
(def ^:private begin-as-built seam/begin)
(def ^:private resume-as-built seam/resume)
(def ^:private placed-all-as-built keys/placed-all)
(def ^:private outcome-as-built seam/outcome)

(defn- counting-not-judged [settled]
  (let [waits? (not-judged-as-built settled)]
    (when waits? (swap! held-back inc))
    waits?))

(defn- counting-begin [gate thing]
  (.add steps [(.getId (Thread/currentThread)) :begin (System/nanoTime)])
  (begin-as-built gate thing))

(defn- counting-resume [state got]
  (doseq [[[shape k] v] (map vector (seam/reads state) got) :when (#{:first :last} shape)]
    (swap! reads-seen update [shape (if (vector? k) (first k) k)] (fnil max 0) (count v)))
  (resume-as-built state got))

(defn- counting-placed-all
  "The walk calls it for the puts and, after its last write, for the
  copies."
  [puts]
  (.add steps [(.getId (Thread/currentThread)) :placed (System/nanoTime)])
  (placed-all-as-built puts))

(defn- walks
  "The walks from `steps`: how many, and how many had another walk begin on
  their thread before their last write was done."
  []
  (let [by-thread (group-by first steps)
        runs (for [[_ xs] by-thread] (map second xs))]
    {:walks (reduce + (map #(count (filter #{:begin} %)) runs))
     :broken (reduce + (for [xs runs]
                         (count (remove #(= [:begin :placed :placed] (vec %)) (partition-all 3 xs)))))
     :nanos (vec (for [[_ xs] by-thread [b _ e] (partition 3 xs)] (- (long (nth e 2)) (long (nth b 2)))))}))

;; --------------------------------------------------------------- the world

(defn- send!
  "Sends through a door and waits for the answer. Through a worker that is
  starting again: the same send until its answer is there."
  [d [act signed-in :as s]]
  (let [sent (door/send-act d act signed-in)
        lane (:lane act) act-id (hand/id-of act)
        answer (when (or (nil? (:could-not sent)) (= :append-cleanly (:could-not sent)))
                 (until 60000 #(let [a (door/answer-of d lane act-id (:digest sent) 1000)]
                                 (when (and (:answer a) (not= :nothing-yet (:answer a))) a))))]
    (or answer sent)))

(defn- by-way [way & acts] (mapv #(hand/sent % way) acts))

(defn- accepted? [a] (= :accepted (:answer a)))
(defn- refused-for [a] (when (= :refused (:answer a)) (:reason a)))

(def ^:private people (range 1 9))
(def ^:private second-way-acts (hand/policy-acts :second-way [(hand/piece :sign-in-way :key)]))
(def ^:private second-way (hand/item (second second-way-acts) 0))
(defn- phone-key [n] (hand/another-key n [n :phone]))


(def ^:private base-sends
  (concat hand/first-acts
          (hand/her (first second-way-acts) (second second-way-acts))
          (mapcat #(hand/her (hand/came-in %)) (rest people))
          (mapcat #(hand/her (phone-key %)) people)
          (mapcat #(hand/her (:record (hand/agent-of %))) people)))

(defn- lanes-on-every-task
  "`each` lanes for each task, by people in turn."
  [kind each more]
  (loop [j 0 held {} out []]
    (if (= (* each tasks) (count out))
      out
      (let [l (hand/lane (inc (mod j 8)) [kind j] more) t (cluster/task-of tasks (:lane l))]
        (if (< (get held t 0) each) (recur (inc j) (update held t (fnil inc 0)) (conj out l)) (recur (inc j) held out))))))

(def ^:private lanes (delay (lanes-on-every-task :plain 2 nil)))
(def ^:private signing (delay (lanes-on-every-task :signing 1 {:signatures true})))
(defn- fresh
  "A lane that nothing was sent to: its making act is the caller's."
  [n name & [more]]
  (hand/lane n [:fresh name] more))

(def ^:private A hand/part-a)
(def ^:private B hand/part-b)
(def ^:private C hand/part-c)

;; ---------------------------------------------------- 10,000 acts in lanes


(defn- change-the-base!
  "Changes of the base without a pause until told to stop: the cap of the
  store, up and down, and now and then a key. The cap ends high."
  [d stop?]
  (loop [i 0 last? false]
    (when-not last?
      (let [last? @stop?
            acts (if (and (not last?) (= 9 (mod i 10)))
                   [(hand/another-key (inc (mod i 8)) [:more i])]
                   (hand/policy-acts [:cap i] [(hand/piece :cap {:counts :items-started :at-most (if (or last? (odd? i)) 100000 5)})]))]
        (doseq [[act s] (apply hand/her acts)] (door/send-act d act s))
        (recur (inc i) last?)))))

(defn- ten-thousand!
  "10,000 acts through doors, from 16 threads, each with its own lanes, so
  that a lane's acts keep their order."
  [d]
  (let [each (quot 10000 (count @lanes)) over (- 10000 (* each (count @lanes)))]
    (run! deref
          (doall (for [mine (partition-all 4 (map-indexed vector @lanes))]
                   (future (dotimes [i (inc each)]
                             (doseq [[j l] mine :when (or (< i each) (< j over))]
                               (let [[act s] (first (hand/her (hand/traffic l i)))
                                     r (door/send-act d act s)]
                                 (when (:could-not r) (throw (ex-info "an act did not go through" r))))))))))))

;; ---------------------------------------------------- things with no door

(defn- too-deep [n] (reduce (fn [x _] [x]) 1 (range n)))

(defn- hostile
  "Things that no door lets into a depot, each `[what thing]`: those a lane
  can be named of, then those of none."
  [{:keys [lane who own] :as l} base-point way]
  (let [good (hand/stamped (hand/sent (hand/write l :hostile A 1 :t "x") way) {:time 1 :base base-point})
        named (fn [k m] (let [a (merge (hand/act who lane [:hostile k] A {:stands-on [own]}) m)]
                          (hand/stamped (hand/sent a way) {:time 1 :base base-point})))]
    {:of-the-lane
     [["a map with a lane and nothing else" {:lane lane}]
      ["no facts" (dissoc good :facts)]
      ["facts that are a number" (assoc good :facts 7)]
      ["a who that is a map" (assoc good :who {:a 1})]
      ["an act id that is a text" (assoc good :act-id "x")]
      ["a base point below zero" (assoc good :base-point -1)]
      ["a base point that is a text" (assoc good :base-point "9")]
      ["a rules edition that is no number" (assoc good :rules-edition nil)]
      ["no time" (dissoc good :door-time)]
      ["the id of another's act" (assoc good :act-id (ids/act-id (hand/person 8) lane (:pick good)))]
      ["a sign-in of another" (assoc-in good [:signed-in :who] (hand/person 8))]
      ["1,025 facts" (named 1 {:facts (mapv #(hand/row % :t 1) (range 1025))})]
      ["1,025 ids to stand on" (named 2 {:stands-on (mapv hand/uuid-of (range 1025))})]
      ["70,000 parts" (named 3 {:facts [(hand/row 1 :t (vec (range 70000)))]})]
      ["300 collections deep" (named 4 {:facts [(hand/row 1 :t (too-deep 300))]})]
      ["a number of 4,000 bits" (named 5 {:facts [(hand/row 1 :t (bigint (.shiftLeft BigInteger/ONE 4000)))]})]
      ["a text of 26 MiB" (named 6 {:facts [(hand/row 1 :t (apply str (repeat (* 26 1024 1024) "x")))]})]]
     :of-no-lane
     [["a text" "a text"] ["a number" 42] ["an empty map" {}] ["a lane that is a text" (assoc good :lane "x")]
      ["a lane that is nil" (assoc good :lane nil)] ["a vector" [1 2 3]]]}))

;; ---------------------------------------------- the source, read as forms

(defn- file-of [ns-sym]
  (io/file "src-store" (str (str/replace (str/replace (name ns-sym) "-" "_") "." "/") ".clj")))

(defn- forms-of
  "The forms of a namespace, as Clojure reads them: no comment is in them."
  [ns-sym]
  (with-open [r (PushbackReader. (io/reader (file-of ns-sym)))]
    (binding [*read-eval* false] (vec (take-while #(not= ::end %) (repeatedly #(read {:eof ::end :read-cond :allow} r)))))))

(defn- parts-of [forms] (tree-seq coll? seq forms))
(defn- calls-of [forms head] (filter #(and (seq? %) (= head (first %))) (parts-of forms)))

(defn- reached-from
  "Every namespace of the store that one requires, with itself."
  [ns-sym]
  (loop [todo [ns-sym] seen #{}]
    (if-let [[n & more] (seq todo)]
      (if (or (seen n) (not (.exists ^java.io.File (file-of n))))
        (recur more seen)
        (recur (into (vec more) (map first (filter vector? (first (calls-of (first (forms-of n)) :require))))) (conj seen n)))
      seen)))

(defn- ends-an-event?
  "A symbol that ends an event, lets another in between, or goes out of the
  task: a partitioner, a yield, a read on another task, an append."
  [x]
  (and (symbol? x)
       (or (str/starts-with? (name x) "|") (str/starts-with? (name x) "foreign-")
           (contains? #{"yield-if-overtime" "select>" "invoke-query" "depot-partition-append!" "completable-future>" "mirror-query-topology"
                        "<<branch" "unify>" "materialize>" "<<batch" "ack-return>"}
                      (name x)))))

(defn- a-clock-or-a-made-id?
  [x]
  (and (symbol? x)
       (or (contains? #{"currentTimeMillis" "nanoTime" "random-uuid" "randomUUID" "rand" "rand-int" "rand-nth" "Date." "shuffle"} (name x))
           ;; `Instant/now`, and no local of that name
           (and (namespace x) (contains? #{"now" "random"} (name x))))))

(defn- behind-a-source
  "The forms behind one source of the last `<<sources` of a gate's file, the
  one with no hop."
  [gate depot]
  (->> (last (calls-of gate '<<sources))
       (drop-while #(not (and (seq? %) (= ['source> depot] (take 2 %)))))
       rest
       (take-while #(not (and (seq? %) (= 'source> (first %)))))))

(defn- one-event-faults
  "`[where word]` for each thing that an event of the lanes' gate must not
  hold: in the walk and what it calls; behind the source of the lanes' depot;
  and in the operations that judge an act that comes or one that waited. The
  look at the waiting lanes is the one place that may let another event in,
  and it calls the judging of an act as one operation that cannot
  (`deframafn`, which Rama does not let wait)."
  [walk gate waiting]
  (let [at-once (remove #(= '(deframaop wake) (take 2 %)) waiting)]
    (concat
     (for [w (parts-of walk) :when (or (ends-an-event? w) (= :allow-yield? w))] ['walk w])
     (for [w (parts-of (behind-a-source gate '*streaming-depot)) :when (ends-an-event? w)] ['streaming-gate w])
     (for [w (parts-of at-once) :when (or (ends-an-event? w) (= :allow-yield? w))] ['waiting w])
     (for [f at-once :when (= 'deframafn (first f)) w (parts-of f) :when ('#{now-ms time-left?} w)] ['waiting w])
     (for [f waiting :when (= 'deframaop (first f)) :when (not= 'wake (second f))] ['waiting (second f)])
     (for [n (reached-from 'softland.store.module.walk) w (parts-of (forms-of n)) :when (a-clock-or-a-made-id? w)] [n w]))))

(def ^:private judges-keys
  "The words of the keys that the code's `writes` and `index-writes` and
  edition 1 use."
  #{:started :ended :slot :owners :first-state :first-item :fixed-held :ways-ever :held-by :holds :sees :rights-point :count
    :live :ever :stale :refused :person-count :counted
    :clock :narrowed :cell :policy :reached :points :keys-of :makers :came-in :ways :cap :maxlends})

(defn- keys-named [forms] (distinct (filter judges-keys (parts-of forms))))

(def ^:private gate-files '[softland.store.module.walk softland.store.module.waiting softland.store.module.streaming-gate softland.store.module.microbatch-gate
                           softland.store.module.lane-reads softland.store.module])

(defn- uncounted-reads
  "Each select that takes more than one entry and names no number of them, or
  that is made of a run by its key alone. `walk` is the forms of the walk and
  of the waiting lanes."
  [walk]
  (remove (fn [[_ path table]]
            (if (vector? path)
              (let [[[to-key] run & more] path
                    [range n opts] (when (seq? run) run)]
                (and (= 'keypath to-key) (empty? more)
                     (or (and (= 'sorted-map-range-to range) (= 1 (:max-amt opts)))
                         (and (= 'sorted-map-range-from range) (= 'lanes-in-a-look (:max-amt opts)))
                         (= 'nil->val range)
                         (and ('#{sorted-map-range-to-end sorted-map-range-from-start} range) (or (= '*n n) (= 1 n))))))
              (and (= 'keypath (first path)) ('#{$$entries $$ids} table))))
          (calls-of walk 'local-select>)))

;; -------------------------------------------------- one sentence at a time

(defn- lane-part
  "What a gate's tables hold of one lane, with nothing of the act's own
  record: no id, no row of the line, no thing, and not the entries by which a
  refused act is found again."
  [m lane]
  (let [task (cluster/task-of tasks lane)
        hers? #(and (str/starts-with? (key %) (str lane)) (not (str/starts-with? (key %) (str lane " [:refused"))))]
    (into {} (for [t [:entries :runs :index]] [t (into {} (filter hers? (cluster/table-on m (str "$$streaming-" (name t)) t task)))]))))

(defn- line-of [m lane]
  (count (get (cluster/table-on m "$$streaming-line" :line (cluster/task-of tasks lane)) (str lane))))

(defn- made! [d l] (send! d (first (hand/her (:make l)))) l)

(defn- once-per-id? [m d name]
  (let [l (made! d (fresh 2 name))
        x (hand/write l 1 A 1 :t "x")
        y (hand/write l 1 A 1 :t "y")
        [a b c] (mapv #(send! d (first (hand/her %))) [x x y])
        row-count (line-of m (:lane l))
        ;; her sign-in names another than the act does: a stray, of no id
        z (hand/write l 2 A 1 :t "z")
        _ (door/send-act d z {:who (hand/person 3) :verifier hand/way :at 0})
        read (door/answer-of d (:lane l) (hand/id-of z) (:digest (door/send-act d z {:who (hand/person 3) :verifier hand/way :at 0})))]
    (and (accepted? a) (= a b) (= {:answer :not-mine} c) (= 2 row-count)
         (= :nothing-yet (:answer read)) (= 2 (line-of m (:lane l)))
         ;; the id is still hers to use
         (accepted? (send! d (first (hand/her z)))))))

(defn- only-taken-acts-move-a-clock? [m d name]
  (let [l (made! d (fresh 2 name))
        ask #(send! d (first (hand/her %)))
        clock #(get-in (lane-part m (:lane l)) [:entries (keys/under-lane (:lane l) [:reached %])])
        on-a (ask (hand/write l 1 A 1 :t "x"))
        before (lane-part m (:lane l))
        [a b f] (map clock [A B [:fixed-path]])
        refused (ask (hand/act (hand/person 5) (:lane l) 2 B {:stands-on [(:own l)] :facts [(hand/row 1 :t "x")]}))
        after (lane-part m (:lane l))
        again (send! d (first (hand/her (hand/act (hand/person 5) (:lane l) 2 B {:facts [(hand/row 1 :t "another")]}))))]
    (and (accepted? on-a) (some? (refused-for refused)) (= before after)
         ;; a part's clock has no time; the fixed path's has the making's; a part nothing was taken in has none
         (= #{:base :edition} (set (clojure.core/keys a))) (nil? b) (= #{:base :edition :time} (set (clojure.core/keys f)))
         ;; its id is used
         (= {:answer :not-mine} again))))

(defn- whole-things?
  "Each act taken in these lines stands in `things` as its depot holds it."
  [tables depot-things]
  (let [;; the first thing to arrive under an id is the one that was judged
        sent (into {} (map (juxt (juxt :lane :act-id) identity)) (reverse (filter map? (apply concat depot-things))))
        taken (for [[lane rows] (:line tables) [pos row] rows :when (= :taken (:verdict row))]
                [(= (get sent [(parse-uuid lane) (:act-id row)]) (get-in tables [:things lane pos]))])]
    (and (seq taken) (every? first taken))))

(defn- ended-for-all?
  "Acts of each lane's owner, in a lane on every task: an \"I am here\", which
  law 32 asks her to sign there, signed by her phone's key; a row sent
  through the second way; an \"I am here\" signed by her first key and sent
  through the first way. What each was answered, over all the lanes."
  [d round]
  (let [answers (vec (pmap (fn [{:keys [n] :as l}]
                             [(send! d [(hand/signed (hand/here l [round :key]) (hand/item (phone-key n) 0) [n :phone]) {:who (hand/person n) :verifier hand/way :at 0}])
                              (send! d [(hand/write l [round :way] A 1 :t "x") {:who (hand/person n) :verifier second-way :at 0}])
                              (send! d [(hand/by n (hand/here l [round :both])) {:who (hand/person n) :verifier hand/way :at 0}])])
                           @signing))]
    {:ended (every? (fn [[k w _]] (and (= :backed (refused-for k)) (= :backed (refused-for w)))) answers)
     :live (every? (fn [[k w b]] (and (accepted? k) (accepted? w) (accepted? b))) answers)
     :others (every? (fn [[_ _ b]] (accepted? b)) answers)
     :answers (frequencies (map (fn [as] (mapv #(or (:reason %) (:could-not %) (:answer %)) as)) answers))}))

(defn- lane-goes-on?
  "The hostile things go straight into the depot; a good act before and one
  after are taken, one position after the other, the lane's `things` hold none
  of the others, and each has a row with a word beside the line."
  [m d depot name]
  (let [l (made! d (fresh 2 name))
        base-point ((.-base_point ^softland.store.door.Door d) (:lane l))
        {:keys [of-the-lane of-no-lane]} (hostile l base-point hand/way)
        _ (doseq [[_ x] (concat of-the-lane of-no-lane)] (foreign-append! depot x :ack))
        ;; a lane of the other gate
        _ (foreign-append! depot (hand/stamped (first hand/first-acts) {:time 1}) :ack)
        good (send! d (first (hand/her (hand/write l :after A 1 :t "x"))))
        task (cluster/task-of tasks (:lane l))
        on-task (fn [t] (cluster/table-on m (str "$$streaming-" (clojure.core/name t)) t task))
        refused (get (on-task :runs) (keys/under-lane (:lane l) [:refused-unheld]))
        ;; the row that the pure step makes of each, one for two that differ in nothing a row holds
        rows (set (for [[_ x] of-the-lane
                        [t _ k _ row] (:puts (seam/step mem/empty-record (rules/gate rules/editions-name false) x)) :when (= [:run [:refused-unheld]] [t k])]
                    row))]
    (and (accepted? good)
         ;; the line holds the two acts, and beside it each other thing has its row and word
         (= {0 :taken 1 :taken} (update-vals (get (on-task :line) (str (:lane l))) :verdict))
         (= rows (set (vals refused))) (= (count rows) (count refused)) (< 12 (count rows)) (every? #(= :refused (first (:verdict %))) (vals refused))
         (= #{0 1} (set (clojure.core/keys (get (on-task :things) (str (:lane l)))))))))

;; ----------------------------------------------- against the pure step

(defn- in-memory
  "Asks the pure step, over the records that the module's acts make."
  [base-record]
  (fn ask
    ([sends] (ask mem/empty-record sends))
    ([record sends]
     (let [base? (= hand/base (:lane (ffirst sends)))
           start (if base? base-record (assoc record :copy (:copy base-record)))
           point (mem/copy-whole-to base-record)]
       (reduce (fn [{:keys [record answers]} s]
                 (let [r (seam/step record (rules/gate rules/editions-name base?) (hand/stamped s {:time 1 :base point}))]
                   {:record (:record r) :answers (conj answers (:answer r))}))
               {:record start :answers []} sends)))))


(defn- all-refused? [ask l]
  (let [record (:record (ask (apply hand/her (:starts l))))]
    (every? (fn [[_ sends]] (#{:refused-unheld :judged} (first (peek (:answers (ask record sends))))) (not= [:judged :taken] (peek (:answers (ask record sends)))))
            (hand/takeovers l))))

(defn- system-refused? [ask l]
  (let [record (:record (ask (apply hand/her (:starts l))))]
    (not-any? #(= [:judged :taken] %) (:answers (ask record (hand/by-the-system l))))))

;; ------------------------------------------------- a task that is behind

(defn- answered [m lane act-id]
  (try (foreign-invoke-query (foreign-query (:ipc m) (:name m) "answer-by-act-id") lane act-id) (catch Throwable _ nil)))

(defn- uneven-run
  "An act of `l`, whose task is one point behind the others, sent through a
  door that reads the task of the lane `other`; then, while it waits, ten
  more acts of `l` and ten of `beside`, a lane on the same task, through a
  door that reads right. What was answered before the point came to that
  task, and, when `late` is given, after it came."
  [m {:keys [l other beside late]}]
  (let [wrong-door (cluster/open-door m {:base-point (let [right (door-reads/base-point-reader (:ipc m) (:name m))] (fn [_] (right other)))})
        right-door (cluster/open-door m)
        task (cluster/task-of (:tasks m) (:lane l))
        before @held-back
        a (hand/write l :late A 1 :t "x")
        of-it (fn [l] (mapv #(hand/write l [:next %] A % :t "x") (range 10)))
        sent (fn [d l a way] (future (door/send-act d a {:who (:who l) :verifier way :at 0})))
        answered? (fn [l a] (some? (answered m (:lane l) (hand/id-of a))))
        first-sent (sent wrong-door l a second-way)
        early (until 1500 #(answered m (:lane l) (hand/id-of a)))
        ;; one after the other, as each is in the depot when the next is sent
        then-sent (vec (for [[x y] (map vector (of-it l) (of-it beside)) [l a] [[l x] [beside y]]]
                         (let [f (sent right-door l a hand/way)] (Thread/sleep 300) f)))
        _ (when late (Thread/sleep 3000))
        failed (- @held-back before)
        meanwhile {:of-the-lane (count (filter #(answered? l %) (of-it l))) :beside (count (filter #(answered? beside %) (of-it beside)))
                   :early early}]
    (when late
      (foreign-append! (foreign-depot (:ipc m) (:name m) "*copy-depot") {:lane (nth (:pkeys m) task) :copies late} :append-ack))
    (let [after (when late (until 60000 #(answered m (:lane l) (hand/id-of a))))
          all? (when late (until 60000 #(every? (fn [[l a]] (answered? l a)) (concat (map vector (repeat l) (of-it l)) (map vector (repeat beside) (of-it beside))))))]
      (run! #(deref % 60000 nil) (cons first-sent then-sent))
      (merge meanwhile {:failed failed :after after :all? all?}))))

(defn- uneven!
  "Sentence 3, and the door of sentence 4 that reads another task, on the
  module `Uneven`: task 0 is one point behind the others, the point at which
  the second sign-in way is ended. The base is the pure step's."
  [ipc]
  (let [base-record (hand/made-of (rules/gate rules/editions-name true)
                                  (map-indexed (fn [i s] (hand/stamped s {:time i}))
                                               (concat base-sends (apply hand/her (hand/policy-acts :end-the-way [] [second-way])))))
        way-ended (mem/copy-whole-to base-record)
        placed (for [[k run] (:copy (hand/tables-of base-record)) [p v] run] [:copy k p v])
        early (filterv (fn [[_ _ p]] (< p way-ended)) placed)
        late (filterv (fn [[_ _ p]] (= p way-ended)) placed)
        u (cluster/launch! ipc Uneven {:tasks 4 :threads 4 :workers 4})
        copy-depot (foreign-depot ipc (:name u) "*copy-depot")
        of-task (group-by #(cluster/task-of 4 (:lane %)) @lanes)
        [l2 l3 l4 & more] (sort-by (comp str :lane) (get of-task 0))
        l1 (last more)
        ;; 300 lanes whose acts name a point that never comes, all looked at before l1: more than one look takes
        for-ever (take 300 (filter #(and (zero? (long (cluster/task-of 4 (:lane %)))) (neg? (compare (str (:lane %)) (str (:lane l1)))))
                                   (map #(hand/lane 1 [:for-ever %]) (range))))
        other (:lane (first (get of-task 1)))
        _ (dotimes [t 4] (foreign-append! copy-depot {:lane (nth (:pkeys u) t) :copies (if (zero? t) early (into early late))} :append-ack))
        _ (cluster/batches-done! u 4)
        ;; the door's read of a lane on the task one point behind, and of one on a task that is not (H4m)
        ways-on (let [q (foreign-query ipc (:name u) "door-read")] (fn [lane] (:ways (foreign-invoke-query q lane))))
        ways {:behind (ways-on (:lane l1)) :ahead (ways-on other)}
        _ (noted "the door's read of a lane on the task one point behind gives the ways" (pr-str (:behind ways)) "; of a lane on another task:" (pr-str (:ahead ways)))
        d (cluster/open-door u)
        made (mapv #(send! d (first (hand/her (:make %)))) [l1 l2 l3 l4])
        right-answer (send! d [(hand/write l2 :in-time A 1 :t "x") {:who (:who l2) :verifier second-way :at 0}])
        _ (noted "the uneven module holds its copies; its lanes:" (pr-str (map :answer made)) "; an act through a door that reads the lane's own task:" (pr-str (:answer right-answer)))
        ;; first with no guard: the gate takes its copy for a whole one, whatever it holds
        broken (with-vars [#'walk/not-judged? counting-not-judged
                           #'seam/resume (fn [state got] (resume-as-built state (if (= :frame (:stage state)) (assoc (vec got) 2 1000000) got)))]
                 (uneven-run u {:l l3 :other other :beside l4}))
        lanes-depot (foreign-depot ipc (:name u) "*streaming-depot")
        _ (dorun (pmap #(foreign-append! lanes-depot (hand/stamped (first (hand/her (:make %))) {:time 1 :base 1000000}) :ack) for-ever))
        wrong (with-vars [#'walk/not-judged? counting-not-judged] (uneven-run u {:l l1 :other other :beside l2 :late late}))
        ;; the same act, had it never been ahead
        s #(hand/stamped [%1 {:who (:who l1) :verifier %2 :at 0}] {:time 1 :base %3})
        never-ahead (:answer (last (reductions (fn [{:keys [record]} t] (seam/step record (rules/gate rules/editions-name false) t))
                                               {:record (assoc mem/empty-record :copy (:copy base-record))}
                                               [(s (:make l1) hand/way (dec way-ended)) (s (hand/write l1 :late A 1 :t "x") second-way way-ended)])))
        verdict-of (fn [a] (when a [:judged (if (= :accepted (:verdict a)) :taken [:refused (:reason a)])]))
        ;; every row of the lanes whose gate kept its guard, against the pure step
        things (cluster/depot-things u "*streaming-depot")
        guarded (set (map (comp str :lane) [l1 l2 l4]))
        theirs (fn [tables] (into {} (for [t cluster/tables-of-a-gate] [t (into {} (filter #(guarded (subs (key %) 0 36)) (get tables t)))])))
        by-the-module (theirs (cluster/gate-tables u "streaming"))
        in-order (theirs (hand/tables-of (hand/made-of (assoc mem/empty-record :copy (:copy base-record)) (rules/gate rules/editions-name false) (apply concat things))))
        differs (cluster/differences by-the-module in-order cluster/tables-of-a-gate)
        still (cluster/waiting u)]
    (noted "a record stamped one point ahead of its task was looked at before the point came, with 300 lanes whose point never comes:" (:failed wrong) "looks in vain; no answer meanwhile:" (nil? (:early wrong)) "; when it had come:" (pr-str (select-keys (:after wrong) [:verdict :reason :stamp])) "; never ahead:" (pr-str never-ahead))
    (noted "meanwhile judged: of ten acts behind it in its lane," (:of-the-lane wrong) "; of ten of another lane on that task," (:beside wrong) "; after the point came, all:" (some? (:all? wrong)))
    (noted "every row of those lanes, held to the pure step over the same depot in its order:" (if (empty? differs) "no difference" (pr-str differs)))
    (noted "with no guard, the same act at once:" (pr-str (select-keys (:early broken) [:verdict :reason :stamp])))
    {:made? (every? accepted? made)
     :right (accepted? right-answer)
     :ways ways
     :failed (:failed wrong)
     :held? (and (pos? (:failed wrong)) (nil? (:early wrong)) (= way-ended (:base (:stamp (:after wrong)))) (= never-ahead (verdict-of (:after wrong))))
     :in-order? (and (zero? (:of-the-lane wrong)) (= 10 (:beside wrong)) (some? (:all? wrong)) (seq (:line by-the-module)) (empty? differs)
                     (= (set (map (comp str :lane) for-ever)) (set (map first (:things still)) ) (:lanes still)))
     :held-with-no-guard? (= never-ahead (verdict-of (:early broken)))}))

;; ---------------------------------------------------------------- the run

(defn- prove! [ipc]
  (let [m (cluster/launch! ipc module/Store {:tasks tasks :threads 8 :workers 2})
        d (cluster/open-door m)
        base-depot (foreign-depot ipc (:name m) "*microbatch-depot")
        lanes-depot (foreign-depot ipc (:name m) "*streaming-depot")
        base-now #((.-base_point ^softland.store.door.Door d) %)
        first-answers (mapv #(send! d %) base-sends)
        _ (when-not (every? accepted? first-answers) (throw (ex-info "the base did not start" {:answers first-answers})))
        made (doall (pmap #(send! d (first (hand/her (cond->> (:make %) (:signatures %) (hand/by (:n %)))))) @lanes))
        made-signing (doall (pmap #(send! d (first (hand/her (hand/by (:n %) (:make %))))) @signing))
        _ (when-not (every? accepted? (concat made made-signing)) (throw (ex-info "a lane was not made" {:answers (frequencies (concat made made-signing))})))

        _ (noted "the base and" (count (concat @lanes @signing)) "lanes are made")

        ;; ---- 10,000 acts while the base changes
        point-before (base-now (:lane (first @lanes)))
        stop? (atom false)
        t0 (System/currentTimeMillis)
        changing (future (change-the-base! d stop?))
        _ (with-vars [#'walk/not-judged? counting-not-judged #'seam/begin counting-begin #'keys/placed-all counting-placed-all]
            (ten-thousand! d)
            (reset! stop? true)
            @changing)
        t1 (System/currentTimeMillis)
        failed-in-traffic @held-back
        traffic-walks (walks)

        _ (noted "the traffic is over")

        ;; ---- a way ended and a key revoked, for every lane
        before-the-ends (ended-for-all? d :before)
        point-of-old (base-now (:lane (first @signing)))
        old-stamped (fn [part k] (for [{:keys [n lane] :as l} @signing]
                                   [lane (hand/stamped [(hand/signed (hand/write l [:old k] part 1 :t "x") (hand/item (phone-key n) 0) [n :phone])
                                                        {:who (hand/person n) :verifier second-way :at 0}]
                                                       {:time 1 :base point-of-old})]))
        ends (concat (apply hand/her (hand/policy-acts :end-the-way [] [second-way]))
                     (mapcat #(hand/her (hand/by % (hand/act (hand/person %) hand/base [:revoke %] [:person (hand/person %)] {:ends [(hand/item (phone-key %) 0)]}))) people))
        ends-answers (mapv #(send! d %) ends)
        _ (until 30000 #(every? (fn [l] (<= (:base (:stamp (peek ends-answers))) (base-now (:lane l)))) @signing))
        after-the-ends (ended-for-all? d :after)
        ;; an act taken in part A since
        moved (doall (pmap #(send! d (first (hand/her (hand/write % :moves A 2 :t "x")))) @signing))
        by-id (foreign-query ipc (:name m) "answer-by-act-id")
        append-old (fn [part k] (mapv (fn [[lane thing]] (foreign-append! lanes-depot thing :ack) (foreign-invoke-query by-id lane (:act-id thing))) (old-stamped part k)))
        old-in-a-new-part (append-old C :c)
        old-in-a-part-that-moved (append-old A :a)

        _ (noted "the way is ended and the keys are revoked")

        ;; ---- things with no door, on both depots
        goes-on (lane-goes-on? m d lanes-depot :hostile)
        {:keys [of-the-lane of-no-lane]} (hostile {:lane hand/base :who hand/first-owner :own hand/base-own} 0 hand/way)
        _ (doseq [[_ x] (concat of-the-lane of-no-lane)] (foreign-append! base-depot x :append-ack))
        _ (foreign-append! base-depot (hand/stamped (first (hand/her (hand/write (first @lanes) :stray A 1 :t "x"))) {:time 1}) :append-ack)
        base-goes-on (send! d (first (hand/her (hand/by 2 (hand/act (hand/person 2) hand/base :after-the-hostile [:person (hand/person 2)] {:facts [(hand/new-key :after)]})))))

        _ (noted "the things with no door are in")

        ;; ---- the limit of a read: 300 lends of one person in a part where a limit is in force, then an act that counts them
        big (made! d (fresh 2 :big))
        lends (hand/act (:who big) (:lane big) :lends C {:stands-on [(:own big)] :facts (vec (repeat 300 (hand/lent (:agent (hand/agent-of 2)) (:own big) (hand/right C true true false))))})
        _ (doseq [a [(hand/act (:who big) (:lane big) :limit C {:stands-on [(:own big)] :facts [(hand/limit 100000)]}) lends]] (send! d (first (hand/her a))))
        _ (dorun (pmap #(send! d (first (hand/her (hand/write big [:cell %] C 1 :t %)))) (range 300)))
        last-row (hand/write big [:cell 300] C 1 :t 300)
        _ (send! d (first (hand/her last-row)))
        reads-all (fn [n was] (hand/write big [:reads n] C 1 :t "replaces" {:replaces (hand/item was 0)}))
        reader (fn [n] (if (= 1 n) (reads-all 1 last-row) (reads-all 2 (reads-all 1 last-row))))
        fills (with-vars [#'seam/resume counting-resume] (send! d (first (hand/her (reader 1)))))
        most-read @reads-seen

        _ (noted "the long runs are read")

        ;; ---- a worker goes down between two writes of one act, at each gate
        crashed (atom #{})
        crash-for (fn [ids] (fn [puts]
                              (let [id (some (fn [[t _ x]] (when (= :ids t) x)) puts)]
                                (if (and (ids id) (not (@crashed id)))
                                  (do (swap! crashed conj id)
                                      ;; the last write of the act: a row that the table cannot take
                                      (conj (placed-all-as-built puts) [:line "a crash" 0 "no row"]))
                                  (placed-all-as-built puts)))))
        hit (made! d (fresh 3 :crash))
        crash-act (hand/write hit :crash A 1 :t "x")
        crash-base (hand/another-key 3 [:crash 3])
        crash-answers (with-vars [#'keys/placed-all (crash-for #{(hand/id-of crash-act) (hand/id-of crash-base)})]
                        [(send! d (first (hand/her crash-act))) (send! d (first (hand/her crash-base)))])

        _ (noted "the two workers that went down are back")

        ;; ---- every table on every task against the pure step
        base-things (cluster/depot-things m "*microbatch-depot")
        lanes-things (cluster/depot-things m "*streaming-depot")
        _ (cluster/batches-done! m (reduce + (map count base-things)))
        module-tables (cluster/all-tables m)
        made-again (cluster/remade base-things lanes-things rules/editions-name)
        differs (cluster/differ-from-remade module-tables made-again)
        off (concat (cluster/off-their-task tasks (:lanes module-tables)) (cluster/off-their-task tasks (:base module-tables)))
        lane-acts (reduce + (map count lanes-things))
        points (mem/copy-whole-to {:copy {:point (into (sorted-map) (get (:copy made-again) keys/point-key))}})
        traffic-lanes (set (map (comp str :lane) @lanes))
        stamps (for [p lanes-things x p :when (and (map? x) (traffic-lanes (str (:lane x))))] (:base-point x))
        base-record (hand/made-of (rules/gate rules/editions-name true) (apply concat base-things))
        ask (in-memory base-record)
        l2 (hand/two-owners :proof)]

    (say "the cluster: Rama 1.6.0 in process," tasks "tasks, 8 threads, 2 workers;" lane-acts "things of lanes," (reduce + (map count base-things)) "of the base," points "base points")
    (noted "every table of both gates on every task, held to the pure step over the same things:" (if (empty? differs) "no difference" (pr-str (take 6 differs))))
    (noted "strays counted by the lanes' gate and by the pure step:" (pr-str (cluster/strays (:lanes module-tables))) (pr-str (cluster/strays (:lanes made-again))))
    (noted "the taken and refused:" (pr-str (frequencies (for [[_ rows] (:line (:lanes module-tables)) [_ r] rows] (:verdict r)))))
    (when (seq off) (noted "lanes with a key on another task than their own:" (pr-str (take 5 off))))

    ;; ---------------------------------------------------------- 2
    (let [walk-forms (forms-of 'softland.store.module.walk) gate-forms (forms-of 'softland.store.module.streaming-gate)
          waiting-forms (forms-of 'softland.store.module.waiting)
          faults (one-event-faults walk-forms gate-forms waiting-forms)]
      (when (seq faults) (noted "what an event must not hold:" (pr-str faults)))
      (noted "walks in the traffic:" (:walks traffic-walks) "; walks with another begun on their thread before their last write:" (:broken traffic-walks))
      (noted "an act's worker went down after its other writes, at the lanes' gate and at the base's:" (count @crashed) "of 2; its answers after:" (pr-str (map :answer crash-answers)))
      (check! "2. A lane's act is judged, and every row it causes is written, in one event on its lane's task, with no partitioner call, no append, no clock and no yield."
              (and (empty? faults) (empty? off) (empty? differs) (zero? (:broken traffic-walks)) (<= 10000 (:walks traffic-walks))
                   (= 2 (count @crashed)) (every? accepted? crash-answers))
              (or (empty? (one-event-faults (conj walk-forms '(|hash *lane)) gate-forms waiting-forms))
                  (empty? (one-event-faults walk-forms gate-forms (conj waiting-forms '(deframafn judge-second [] (yield-if-overtime))))))))

    ;; ---------------------------------------------------------- 3 and 4
    (let [{:keys [made? right failed held? in-order? held-with-no-guard? ways]} (uneven! ipc)
          both [{:id hand/way :word :email} {:id second-way :word :key}]]
      (check! "3. An act is never judged at a base point that its task's copy of the base does not hold; a record stamped ahead waits in its lane and is judged when the point has arrived, with the same verdict as a record that was never ahead."
              (and made? (empty? differs) held? in-order?)
              held-with-no-guard?)
      (noted "10,000 acts in" (- t1 t0) "ms while the base went from point" point-before "to" (apply max stamps) ";" (count (distinct stamps)) "different stamps; acts that had to wait:" failed-in-traffic)
      (noted "a door that reads the task of another lane, where that task is one point further: its act and those behind it were looked at in vain" failed "times; through a door that reads the lane's own nothing waited, and its act was taken:" right)
      (check! "4. The door stamps only a base point and a rules edition that the act's own task holds: in 10,000 acts sent while the base changes, no stamp is ahead. A door that reads another task is shown to fail it."
              (and (zero? failed-in-traffic) (<= 10000 (count stamps)) (< 20 (count (distinct stamps))) right)
              (zero? failed))
      (check! "The door's read gives the base's live sign-in ways as of the base point it gives, in the order they were added, each with the word its piece was given: on a task one point behind, the way ended at the next point is still among them. A read of another task is shown to give other ways (H4m)."
              (and (= both (:behind ways)) (= (take 1 both) (:ahead ways)))
              (= both (:ahead ways))))

    ;; ---------------------------------------------------------- 6 to 8
    (check! "6. The same act sent twice is one row and one answer; another thing under its id gets its own word and changes nothing; a thing whose id is not its sender's is refused and uses no id."
            (and (empty? differs) (once-per-id? m d :once))
            (with-vars [#'seam/resume (fn [state got] (resume-as-built state (if (= :held (:stage state)) [nil] got)))] (once-per-id? m d :once-red)))

    (check! "7. Only a taken act moves a clock, each part and the fixed path have their own, and a refused act changes nothing but that its id is used and that it is found again."
            (and (empty? differs) (only-taken-acts-move-a-clock? m d :clock))
            (with-vars [#'seam/outcome (fn [state]
                                         (let [o (outcome-as-built state) p (get-in state [:checked :ok :place])]
                                           (cond-> o (and (= :judged (first (:answer o))) (not= :taken (second (:answer o)))) (update :puts conj [:entry (:lane state) [:reached p] {:base 0 :edition 1}]))))]
              (only-taken-acts-move-a-clock? m d :clock-red)))

    (let [old-taken? #(every? (fn [a] (= :accepted (:verdict a))) %)]
      (noted "in" (count @signing) "lanes, one on each task, an act signed by the key, one through the way, one by neither: before the ends" (pr-str (:answers before-the-ends)) "; after" (pr-str (:answers after-the-ends)))
      (noted "an act stamped before the ends and judged after them, in a part not judged since:" (pr-str (frequencies (map :verdict old-in-a-new-part))) "; in a part judged since:" (pr-str (frequencies (map (juxt :verdict :reason) old-in-a-part-that-moved))))
      (check! "8. A sign-in way that is ended in the base, and a signing key that is revoked there, stop working in every lane for every act judged at or after that point."
              (and (every? accepted? ends-answers) (every? accepted? moved) (:live before-the-ends) (:ended after-the-ends) (:others after-the-ends)
                   (old-taken? old-in-a-new-part) (every? #(= :refused (:verdict %)) old-in-a-part-that-moved))
              (with-vars [#'seam/point-of (let [f seam/point-of] (fn [& args] (assoc (apply f args) :base point-of-old)))]
                (:ended (ended-for-all? d :red)))))

    ;; ---------------------------------------------------------- 11 to 14
    (let [start (:record (ask (apply hand/her (:starts l2))))]
      (doseq [[what sends] (hand/takeovers l2)] (noted what "->" (pr-str (peek (:answers (ask start sends))))))
      ;; the same on the cluster
      (let [on-cluster (fn [sends] (mapv #(send! d %) sends))
            started (on-cluster (apply hand/her (:starts l2)))
            answers (mapv (fn [[_ sends]] (peek (on-cluster sends))) (hand/takeovers l2))
            system (on-cluster (hand/by-the-system l2))
            alive (send! d (first (hand/her (hand/by 2 (hand/act (hand/person 2) hand/base :still-there [:person (hand/person 2)] {:facts [(hand/new-key :still)]})))))]
        (noted "on the cluster:" (pr-str (map #(or (:reason %) (:could-not %) (:answer %)) answers)))
        (check! "11. The three takeovers of packet A (A3, A4, A5) are refused."
                (and (every? accepted? started) (all-refused? ask l2) (every? refused-for answers) (accepted? alive))
                (with-redefs [join/standing (constantly :taken) join/names-hers? (constantly true)] (all-refused? ask l2)))

        (noted "the lane whose depot got" (count of-the-lane) "things that no door lets through went on:" goes-on "; the base's:" (:answer base-goes-on))
        (check! "12. A malformed record is a refused row and the lane goes on; a thing over a ceiling that reaches a depot without a door stops no gate and is not kept in a table."
                (and (empty? differs) goes-on (accepted? base-goes-on))
                (with-vars [#'seam/outcome (fn [state]
                                             (let [o (outcome-as-built state)]
                                               (cond-> o (= :refused-unheld (first (:answer o)))
                                                       (update :puts conj [:things (:lane state) 99 {:kept "the thing"}]))))]
                  (lane-goes-on? m d lanes-depot :hostile-red)))

        (check! "13. An act sent as `:system` that writes a fact into a part is refused."
                (and (every? refused-for system) (system-refused? ask l2))
                (with-redefs [join/standing (constantly :taken) join/names-hers? (constantly true)] (system-refused? ask l2)))))

    (check! "14. Every act that a gate takes is kept whole."
            (and (whole-things? (:lanes module-tables) lanes-things) (whole-things? (:base module-tables) base-things))
            (let [l (made! d (fresh 4 :whole-red))]
              (with-vars [#'seam/outcome (fn [state] (update (outcome-as-built state) :puts (fn [puts] (mapv (fn [[t l p x :as put]] (if (= :things t) [t l p (dissoc x :facts)] put)) puts))))]
                (send! d (first (hand/her (hand/write l 1 A 1 :t "x")))))
              (let [on (cluster/task-of tasks (:lane l)) mine #(select-keys % [(str (:lane l))])]
                (whole-things? {:line (mine (cluster/table-on m "$$streaming-line" :line on)) :things (mine (cluster/table-on m "$$streaming-things" :things on))}
                               (cluster/depot-things m "*streaming-depot")))))

    ;; ---------------------------------------------------------- 16
    (let [his 32
          launched-with? (fn [m] (= his (:num-partitions (foreign-object-info (foreign-depot ipc (:name m) "*streaming-depot")))
                                    (:num-partitions (foreign-object-info (foreign-depot ipc (:name m) "*microbatch-depot")))))
          numbers (for [n gate-files w (parts-of (forms-of n)) :when (or (= his w) (contains? #{:tasks "topology.num.tasks"} w))] [n w])
          few {:ipc ipc :name (get-module-name Uneven)}]
      (check! "16. The module is launched with the number of tasks that Sid gave."
              (and (launched-with? m) (empty? numbers) (every? #(<= 0 % (dec his)) (mapcat val (:on (:lanes module-tables)))))
              (launched-with? few)))

    ;; ---------------------------------------------------------- 19 and 21
    (let [all (mapv forms-of gate-files)]
      (check! "19. The topology names no table of the judge (that a new key needs no change under `module/` is run in the second run's proof)."
              (empty? (keys-named all))
              (empty? (keys-named (conj all '(local-select> (keypath [:narrowed *id]) $$entries :> *n))))))

    (let [walk-forms (into (forms-of 'softland.store.module.walk) (forms-of 'softland.store.module.waiting))
          under? (fn [seen] (and (seq seen) (every? (fn [[_ n]] (<= n (:run-entries seam/ceilings))) seen)))
          full? (fn [seen] (= #{(:run-entries seam/ceilings)} (set (vals (select-keys seen [[:last :counted]])))))]
      (noted "300 lends of one person in one part, read by one act that counts them (" (:answer fills) "):" (pr-str most-read))
      (check! "21. No read of a gate takes a run without a count, and each count is under its ceiling: a run filled past its ceiling is read to the ceiling and no further."
              (and (empty? (uncounted-reads walk-forms)) (accepted? fills) (under? most-read) (full? most-read))
              (do (reset! reads-seen {})
                  (with-vars [#'seam/resume counting-resume #'join/lends-counted 1000
                              #'seam/ceilings (assoc seam/ceilings :run-entries 1000)]
                    (send! d (first (hand/her (reader 2)))))
                  (or (empty? (uncounted-reads (conj walk-forms '(local-select> [(keypath *key) ALL] $$runs :> *all))))
                      (every? (fn [[_ n]] (<= n 256)) @reads-seen)))))))

(defn -main
  "With `uneven`, only the runs on that module, and no sentence."
  [& [only]]
  (let [ipc (rtest/create-ipc)
        ok (try (if (= "uneven" only) (say (pr-str (uneven! ipc))) (prove! ipc))
                (every? true? @results)
                (catch Throwable t (say "THE RUN DID NOT REACH ITS END:" (str t)) (.printStackTrace t) false))]
    ;; a cluster whose workers went down can throw when it is closed
    (try (.close ^java.io.Closeable ipc) (catch Throwable _ nil))
    (say (if ok (str "all " (count @results) " sentences passed, each shown red") "NOT all sentences passed and shown red"))
    (shutdown-agents)
    (System/exit (if ok 0 1))))

(ns softland.store.weight-proof
  "The heaviest things that pass brief A's ceilings, and things over each of
  them, judged by `Store` on Rama's in-process cluster (`R4/builds/H.md`,
  sentence 20). It requires Rama.

  The time of an act is its event's: from the first call of the seam to
  behind the last write of the walk, on the task's thread. The base's acts are
  timed to the moment their batch is done on all tasks, their copies with
  it. Every table is warm, as the acts are few: on a disk that has to be
  asked for each of an act's reads, each costs a seek more (the report says
  how much that can be).

  A heavy act is held to the limit by its slowest run, a refusal by the
  middle of its runs, as one in some ten runs meets a stop of the JVM.

  Each heavy act is at the ceiling of 1,024 in what it starts, and where it can
  be in what it stands on and ends. Found by timing some thirty forms of act
  against the record in memory; the slowest of them are here.

    flock <the cluster's lock> clojure -M:store-module -m softland.store.weight-proof"
  (:require [com.rpl.rama :refer :all]
            [com.rpl.rama.test :as rtest]
            [softland.store.cluster-hand :as cluster :refer [say until with-vars]]
            [softland.store.door.ceilings :as door-ceilings]
            [softland.store.door.declaration :as declaration]
            [softland.store.gate.rules :as rules]
            [softland.store.gate.seam :as seam]
            [softland.store.hand :as hand]
            [softland.store.module :as module]
            [softland.store.record.in-memory :as mem]
            [softland.store.record.keys :as keys])
  (:import [java.util.concurrent ConcurrentHashMap]))

(def ^:private phase-ms
  "Rama's own limit on a phase of a microbatch
  (`topology.microbatch.phase.timeout.seconds`), which the module leaves as it
  comes."
  30000)
(def ^:private most-ms (quot phase-ms 10))
(def ^:private most-ms-of-a-refusal 10)

(def ^:private n 1024)
(def ^:private people (range 1 9))
(def ^:private A hand/part-a)
(def ^:private C hand/part-c)
(def ^:private rights (hand/right A true true true))

;; ------------------------------------------------------------ the events

(def ^:private begun (ThreadLocal.))
(def ^:private took "act id -> [the event's ms, when it began]." (ConcurrentHashMap.))
(def ^:private said "act id -> what the gate answered." (ConcurrentHashMap.))
(def ^:private begin-as-built seam/begin)
(def ^:private outcome-as-built seam/outcome)
(def ^:private placed-all-as-built keys/placed-all)

(defn- timed-begin [gate thing]
  (.set begun [(:act-id thing) (System/nanoTime) 0])
  (begin-as-built gate thing))

(defn- noted-outcome [state]
  (let [o (outcome-as-built state)]
    (when-let [id (:act-id (:thing state))] (.put said id (:answer o)))
    o))

(defn- timed-placed-all
  "The walk calls it for the puts and, after its last write, for the copies."
  [puts]
  (let [placed (placed-all-as-built puts) [id t k] (.get begun)]
    (if (zero? (long k))
      (.set begun [id t 1])
      (when (and id (nil? (.get took id))) (.put took id [(/ (quot (- (System/nanoTime) (long t)) 10000) 100.0) t])))
    placed))

(defn- ms-of [thing] (first (.get took (:act-id thing))))

;; -------------------------------------------------------------- the things

(def ^:private l (hand/lane 2 :heavy))
(def ^:private q (hand/person 3))
(def ^:private x (:agent (hand/agent-of 2)))
(defn- mk [who pick place more] (hand/act who (:lane l) pick place more))
(defn- ids-of [a] (mapv #(hand/item a %) (range n)))
(defn- own-act [pick place facts & [more]] (mk (:who l) pick place (merge {:stands-on [(:own l)] :facts (vec facts)} more)))

(def ^:private gives (mapv #(own-act [:gives %] A (repeat n (hand/given q (:own l) rights))) (range 8)))
(def ^:private lends (own-act :lends A (repeat n (hand/lent x (:own l) rights))))
(def ^:private rows (own-act :rows C (map #(hand/row % :t "the first") (range n))))

(defn- heavy
  "`[what act]`, the r-th of each, so that each round has ids of its own."
  [r]
  (let [g0 (ids-of (nth gives r)) g1 (ids-of (nth gives (+ 4 r)))
        x3 (:agent (hand/agent-of 3))]
    [["q gives 1,024 on, from as many permissions, and ends 1,024" (mk q [:give-on r] A {:stands-on g0 :ends g1 :facts (mapv #(hand/given (hand/person 4) % rights) g0)})]
     ["q lends 1,024 to her agent, from as many permissions" (mk q [:lend-on r] A {:stands-on g0 :facts (mapv #(hand/lent x3 % rights) g0)})]
     ["q writes 1,024 rows under 1,024 permissions" (mk q [:rows r] A {:stands-on g0 :facts (mapv #(hand/row % :t r) (range n))})]
     ["an agent lends 1,024 on, from as many lends" (mk x [:agent r] A {:stands-on (ids-of lends) :facts (mapv #(hand/lent x % rights) (ids-of lends))})]
     ["an agent writes 1,024 rows on 1,024 lends" (mk x [:agent-rows r] A {:stands-on (ids-of lends) :facts (mapv #(hand/row % :t r) (range n))})]
     ["1,024 rows, each in place of another" (own-act [:replaces r] C (map #(hand/row % :t r {:replaces (hand/item (if (zero? r) rows (own-act [:replaces (dec r)] C nil)) %)}) (range n)))]
     ["18 MiB of text in 1,024 rows" (own-act [:texts r] C (map #(hand/row [:text %] :t (apply str (repeat 18000 "x"))) (range n)))]
     ["1,024 marks" (own-act [:marks r] [:fixed-path] (repeat n {:softland.store/i-am-here {}}))]]))

(defn- heavy-in-the-base [r]
  [["1,024 agents of one person" (hand/by 2 (hand/act (hand/person 2) hand/base [:agents r] [:person (hand/person 2)]
                                                     {:facts (mapv (fn [i] (let [pick (hand/uuid-of [:an-agent r i])]
                                                                             {:softland.store/whose-agent {:agent (softland.store.door.ids/party :agent (softland.store.door.ids/agent-id (hand/person 2) pick)) :pick pick}}))
                                                                   (range n))}))]])

(defn- too-deep [k] (reduce (fn [v _] [v]) 1 (range k)))

(defn- over
  "`[ceiling act]` or `[[ceiling what] act]`: for each of A's ceilings a thing
  just over it and, for the count of parts and the bytes, some far over it."
  [r]
  (let [with-v (fn [k v] [k (own-act [:over k r] A [(hand/row 1 :t v)])])
        own (:own l)]
    (into
     [[:facts (own-act [:over :facts r] A (map #(hand/row % :t 1) (range (inc n))))]
      [:stands-on (mk (:who l) [:over :stands r] A {:stands-on (mapv hand/uuid-of (range (inc n))) :facts [(hand/row 1 :t 1)]})]
      [:ends (mk (:who l) [:over :ends r] A {:stands-on [own] :ends (mapv hand/uuid-of (range (inc n)))})]
      [:based-on (assoc (own-act [:over :based-on r] A [(hand/row 1 :t 1)]) :based-on (into {} (map (fn [i] [(hand/uuid-of [:lane i]) 1]) (range 4097))))]
      [:id-text (own-act [:over :id-text r] A [(hand/row 1 (keyword (apply str (repeat 257 "k"))) 1)])]]
     (map (fn [[k v]] (with-v k v)))
     [[:depth (too-deep 300)]
      [:keyword-bytes (keyword (apply str (repeat 1024 "k")))]
      [:number-bits (bigint (.shiftLeft BigInteger/ONE 257))]
      [:trailing-zeros (BigDecimal. (str "1." (apply str (repeat 65 "0"))))]
      [[:parts "65,537 numbers"] (vec (range 65537))]
      [[:parts "a million numbers"] (vec (range 1000000))]
      [[:parts "a map of 200,000"] (into {} (map (fn [i] [i (str i)]) (range 200000)))]
      [[:thing-bytes "one over"] (apply str (repeat 25165825 "x"))]
      [[:thing-bytes "30 million quotes"] (apply str (repeat 30000000 "\""))]])))

(defn- never-in-a-depot?
  "Rama's serializer, Nippy, throws on a keyword whose namespace, slash and
  name are more than 32,767 bytes of UTF-8 (RH2 4), so the append fails and
  no gate meets one; such a thing is timed against the pure step. The door's
  `:keyword-bytes` is far under it, so no case of this list is one today."
  [a]
  (let [v (:v (first (:facts a)))]
    (and (keyword? v) (< 32767 (alength (.getBytes (subs (str v) 1) "UTF-8"))))))

(defn- over-a-text
  "The two ceilings on the bytes of the texts of an act's values. They are
  not among the eleven of `softland.store.door.ceilings`, which the gate asks
  first: A's check asks them when it has made the text, so a refusal costs
  the making of a text of up to 1 MiB, here the dearest to make."
  [r]
  [[:value-bytes (own-act [:over :value r] A [(hand/row 1 :t (set (map #(BigDecimal. (str % ".12345678901234567890123")) (range 60000))))])]
   [:act-bytes (own-act [:over :act r] A (map #(hand/row % :t (apply str (repeat 18500 "x"))) (range n)))]])

;; ----------------------------------------------------------------- the run

(defn- answered!
  "What the gate said of a thing, when its rows can be read: at once for an
  append acked by the lanes' gate, and when its batch is done for the base's."
  [{:keys [ipc name]} thing]
  (when (= hand/base (:lane thing))
    (let [by-id (foreign-query ipc name "answer-by-act-id")]
      (or (until 60000 #(foreign-invoke-query by-id (:lane thing) (:act-id thing))) (throw (ex-info "the base gave no answer" {})))))
  (.get said (:act-id thing)))

(defn- keys-of-points [copy] (clojure.core/keys (get copy keys/point-key)))

(defn- prove! [ipc]
  (let [m (cluster/launch! ipc module/Store {:tasks 32 :threads 8 :workers 2})
        base-depot (foreign-depot ipc (:name m) "*microbatch-depot")
        lanes-depot (foreign-depot ipc (:name m) "*streaming-depot")
        in-base! (fn [a] (let [t (hand/stamped (first (hand/her a)) {:time 1})] (foreign-append! base-depot t :append-ack) [t (answered! m t)]))
        _ (doseq [[i s] (map-indexed vector (concat hand/first-acts (mapcat #(hand/her (hand/came-in %)) (rest people)) (mapcat #(hand/her (:record (hand/agent-of %))) people)))]
            (foreign-append! base-depot (hand/stamped s {:time i}) :append-ack))
        _ (in-base! (hand/another-key 2 :the-last))
        point (apply max (keys-of-points (first (cluster/copies m))))
        _ (until 30000 #(every? (fn [copy] (contains? (get copy keys/point-key) point)) (cluster/copies m)))
        in-lane! (fn [a]
                   (let [t (hand/stamped (first (hand/her a)) {:time 1 :base point})]
                     (if (never-in-a-depot? a)
                       (do (keys/placed-all (:puts (seam/step mem/empty-record (rules/gate rules/editions-name false) t))) (keys/placed-all []))
                       (foreign-append! lanes-depot t :ack))
                     [t (answered! m t)]))
        started (mapv in-lane! (concat [(:make l)] gives [lends rows]))
        _ (when-not (every? #(= [:judged :taken] (second %)) started) (throw (ex-info "the lane did not start" {:answers (map second started)})))
        rounds-of-refusals 12
        ;; the first round warms the code and is not counted; the refusals, in some hundred rounds without the cluster
        warm-gate (rules/gate rules/editions-name false)
        _ (dotimes [_ 100] (doseq [[ceiling a] (over :warm) :when (not (and (vector? ceiling) (= :thing-bytes (first ceiling))))] (seam/step mem/empty-record warm-gate (hand/stamped (first (hand/her a)) {:time 1 :base point}))))
        by-form (fn [things-of send! & [rounds]] (apply map vector (for [r (range (or rounds 4))] (doall (for [[what a] (things-of r)] (let [[t answer] (send! a)] [what (ms-of t) answer t]))))))
        worst (fn [its] (apply max (map second (rest its))))
        middle (fn [its] (nth (sort (map second (rest its))) (quot (dec (count its)) 2)))
        lane-runs (by-form heavy in-lane!)
        base-runs (by-form heavy-in-the-base
                           (fn [a] (let [[t answer] (in-base! a) done (System/nanoTime) [_ from] (.get took (:act-id t))]
                                     (.put took (:act-id t) [(/ (quot (- done (long from)) 10000) 100.0) from])
                                     [t answer])))
        over-runs (by-form over in-lane! rounds-of-refusals)
        text-runs (by-form over-a-text in-lane! rounds-of-refusals)
        taken? (fn [runs] (every? #(= [:judged :taken] (nth % 2)) (apply concat runs)))
        refused? (fn [runs] (every? #(= :refused-unheld (first (nth % 2))) (apply concat runs)))
        passes-a? (every? (fn [[_ _ _ t]] (:ok (declaration/check t))) (apply concat (concat lane-runs base-runs)))
        of-each-ceiling? (= (set door-ceilings/ceiling-order) (set (map #(let [w (ffirst %)] (if (vector? w) (first w) w)) over-runs)))
        under? (fn [most of-the-runs runs] (every? #(< (double (of-the-runs %)) most) runs))
        show (fn [runs] (doseq [its runs] (say "       " (ffirst its) ": the middle" (middle its) "ms, the slowest" (worst its) "ms" (pr-str (distinct (map #(nth % 2) its))))))]
    (say "    the cluster: Rama 1.6.0 in process, 32 tasks, 8 threads, 2 workers; 3 runs of each heavy act, 11 of each refusal")
    (say "    heavy acts of a lane, from the event's begin to behind its last write:") (show lane-runs)
    (say "    heavy acts of the base, until the batch with its copies on 32 tasks was done:") (show base-runs)
    (say "    things over a ceiling:") (show over-runs)
    (say "    over one of the two ceilings on the bytes of the values' texts, which A's check asks when it has made the text; not held to the 10 ms:") (show text-runs)
    (let [passed? (and passes-a? (taken? lane-runs) (taken? base-runs) (refused? over-runs) (refused? text-runs) of-each-ceiling?
                       (under? most-ms worst lane-runs) (under? most-ms worst base-runs) (under? most-ms-of-a-refusal middle over-runs))
          ;; a gate that makes the whole text and digest of a thing before it looks at the ceilings
          red (with-vars [#'seam/begin (fn [gate thing] (let [state (timed-begin gate thing)] (softland.store.door.digest/weighed thing (* 64 1024 1024) true) state))]
                (by-form #(map (fn [[k a]] [k (update a :pick (fn [p] (hand/uuid-of [:red p])))]) (over (+ 10 (long %)))) in-lane!))]
      (say (if passed? "PASSED" "FAILED") "20. The heaviest thing that passes brief A's ceilings is decided in under a tenth of the microbatch's phase time on this machine, and a thing over a ceiling is refused in under 10 ms.")
      (say "   shown red:" (if (under? most-ms-of-a-refusal middle red) "NO, it still passes with its rule broken" "FAILED with its rule broken"))
      (and passed? (not (under? most-ms-of-a-refusal middle red))))))

(defn -main [& _]
  (let [ipc (rtest/create-ipc)
        ok (try (with-vars [#'seam/begin timed-begin #'seam/outcome noted-outcome #'keys/placed-all timed-placed-all] (prove! ipc))
                (catch Throwable t (say "THE RUN DID NOT REACH ITS END:" (str t) (pr-str (ex-data t))) (.printStackTrace t) false))]
    (try (.close ^java.io.Closeable ipc) (catch Throwable _ nil))
    (say (if ok "all 1 sentences passed, each shown red" "NOT all sentences passed and shown red"))
    (shutdown-agents)
    (System/exit (if ok 0 1))))

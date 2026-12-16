(ns softland.store.cover-fence-proof
  "The proof of `softland.store.read-path.cover` and
  `softland.store.read-path.fence`. Clojure alone, no cluster. From the
  repository root:

    clojure -M:store -m softland.store.cover-fence-proof

  Each sentence is printed after PASSED or FAILED. Each is then shown red: the
  same check runs on a copy of the function under check with one rule taken
  out, put in place of it by `with-redefs-fn`, and the check must fail on it.
  A copy on which the check still passes is printed as FAILED. Sentence 11 is
  the other way round: its check holds on the three-term push, and its copy is
  the two-term push. The run exits non-zero when anything FAILED.

  Every check draws its cases from a `java.util.Random` with a seed of its own,
  so a check and its red run meet the same cases.

  What it does not reach: any stored form, Rama, or the read path that serves
  a reader today. `:may-see?` and `:owner?` are relations the proof makes up;
  whether they are true of the store is briefs B and C."
  (:require [clojure.string :as str]
            [softland.store.read-path.cover :as cover]
            [softland.store.read-path.fence :as fence])
  (:import [java.util Random]))

;; ## Making cases

(def readers [:ann :ben :cy :dee])
(def lanes [:l0 :l1])
(def parts [:p0 :p1 :p2])
(def all-places (vec (for [e [:e0 :e1] k [:k0 :k1]] [e k])))
(def both-inputs [:go-past :stop])

(defn- rand-below [^Random r n] (.nextInt r n))
(defn- chance [^Random r p] (< (.nextDouble r) p))
(defn- pick [r coll] (nth coll (rand-below r (count coll))))
(defn- shuffled [^Random r coll]
  (let [l (java.util.ArrayList. ^java.util.Collection coll)]
    (java.util.Collections/shuffle l r)
    (vec l)))

(defn- next-at [layer] (inc (reduce max 0 (map :at (cover/rows layer)))))

(defn- new-row [r ids part [e k] at cell state]
  (cond-> {:id [(swap! ids inc) 0]
           :part part :e e :k k
           :state state
           :replaces (when (and (seq cell) (chance r 0.25)) (:id (pick r cell)))
           :at at
           :who (pick r readers)
           :based-on nil}
    (= :value state) (assoc :v (rand-below r 5))))

(defn- write
  "The layer with `n` more rows written into it, in its part's order."
  ([r ids layer n] (write r ids layer n [:value :value :hide :inherit :inherit]))
  ([r ids layer n states]
   (reduce (fn [layer _]
             (let [place (pick r all-places)
                   cell (get-in layer [:cells place] [])]
               (assoc-in layer [:cells place]
                         (conj cell (new-row r ids (:part layer) place (next-at layer)
                                             cell (pick r states))))))
           layer
           (range n))))

(defn- new-layer [r ids [lane part]]
  (write r ids {:lane lane :part part :cells {}} (rand-below r 9)))

(defn- new-stack [r ids n]
  (mapv #(new-layer r ids %)
        (take n (shuffled r (for [l lanes p parts] [l p])))))

(defn- new-sees
  "Who may see which layer: a set of `[reader lane part]`. Readers draw their
  clearance from two patterns, so that readers who see the same parts are
  common."
  [r stack]
  (let [pattern (fn [] (set (filter (fn [_] (chance r 0.6)) (map (juxt :lane :part) stack))))
        patterns [(pattern) (pattern)]]
    (set (for [reader readers
               [lane part] (if (chance r 0.8) (pick r patterns) (pattern))]
           [reader lane part]))))

(defn- opts-for [sees & {:as more}]
  (merge {:may-see? (fn [reader lane part] (contains? sees [reader lane part]))
          :owner? (constantly false)}
         more))

(defn- sees-layer? [sees reader {:keys [lane part]}]
  (contains? sees [reader lane part]))

(defn- row-ids [rows] (set (map :id rows)))

(defn- trials [n f] (every? true? (map (fn [_] (boolean (f))) (range n))))

;; ## The checks

(defn- check-1
  "Through a stack, a place shows the topmost row that is not an inherit."
  []
  (let [r (Random. 101)
        ids (atom 0)
        opts (opts-for #{} :may-see? (constantly true))
        row (fn [id state at & {:keys [v]}]
              (cond-> {:id [id 0] :part :p :e :e0 :k :k0 :state state :at at}
                v (assoc :v v)))
        layer (fn [part & rows] {:lane :l0 :part part :cells {[:e0 :k0] (vec rows)}})
        shows (fn [& stack] (get-in (cover/read-stack opts :ann (vec stack)) [:shows [:e0 :k0]]))
        top (layer :a (row 1 :inherit 1))
        hide (layer :b (row 2 :hide 1))
        value (layer :c (row 3 :value 1 :v 7))
        empty-layer {:lane :l0 :part :d :cells {}}]
    (and (= (row 3 :value 1 :v 7) (shows top value))
         (= (row 3 :value 1 :v 7) (shows top empty-layer value))
         (nil? (shows top hide value))
         (nil? (shows hide))
         (= (row 3 :value 1 :v 7) (shows value hide))
         (trials 3000
                 (fn []
                   (let [stack (new-stack r ids (inc (rand-below r 4)))
                         {:keys [shows places]} (cover/read-stack opts :ann stack)]
                     (every? (fn [place]
                               (let [per-layer (keep #(some->> (get-in % [:cells place])
                                                               (cover/shown (cover/with-defaults opts)))
                                                     stack)
                                     stop (first (remove #(= :inherit (:state %)) per-layer))]
                                 (and (= (:row (get places place)) stop)
                                      (= (get shows place)
                                         (when (= :value (:state stop)) stop)))))
                             all-places)))))))

(defn- the-read [read] (select-keys read [:shows :places]))

(defn- check-2
  "Grouping, a layer of inherits, a repeated layer."
  []
  (let [r (Random. 202)
        ids (atom 0)]
    (trials 3000
            (fn []
              (let [stack (new-stack r ids (inc (rand-below r 5)))
                    opts (opts-for #{} :may-see? (constantly true))
                    c #(cover/cover (cover/with-defaults opts) %)
                    i (rand-below r (inc (count stack)))
                    j (+ i (rand-below r (inc (- (count stack) i))))
                    [a b d] [(subvec stack 0 i) (subvec stack i j) (subvec stack j)]
                    grouped (and (= (c stack)
                                    (cover/over (cover/over (c a) (c b)) (c d))
                                    (cover/over (c a) (cover/over (c b) (c d)))))
                    sees (new-sees r stack)
                    inherits (write r ids {:lane :l9 :part :p9 :cells {}}
                                    (inc (rand-below r 6)) [:inherit])
                    sees+ (conj sees [:ann :l9 :p9])
                    with-inherits (vec (concat (take i stack) [inherits] (drop i stack)))
                    ;; A repeat sits below the layer it repeats: one put above it
                    ;; would move that layer over those between, which is a
                    ;; different stack and not a repeat.
                    repeated (when (seq stack)
                               (let [x (rand-below r (count stack))
                                     at (+ x 1 (rand-below r (- (count stack) x)))]
                                 (vec (concat (take at stack) [(nth stack x)] (drop at stack)))))]
                (and grouped
                     (every? (fn [input]
                               (let [o (opts-for sees+ :at-a-layer-she-may-not-see input)
                                     plain (the-read (cover/read-stack o :ann stack))]
                                 (and (= plain (the-read (cover/read-stack o :ann with-inherits)))
                                      (or (nil? repeated)
                                          (= plain (the-read (cover/read-stack o :ann repeated)))))))
                             both-inputs)))))))

(defn- check-3
  "Served by see now, at every layer, at any past point; same clearance, same rows."
  []
  (let [r (Random. 303)
        ids (atom 0)]
    (trials 3000
            (fn []
              (let [stack (new-stack r ids (inc (rand-below r 4)))
                    sees (new-sees r stack)
                    points (into {} (map (fn [l] [[(:lane l) (:part l)]
                                                  (rand-below r (next-at l))]))
                                 stack)
                    seen-ids (fn [reader] (row-ids (mapcat cover/rows (filter #(sees-layer? sees reader %) stack))))
                    clearance (fn [reader] (set (filter #(sees-layer? sees reader %) stack)))
                    some-layer (pick r stack)
                    some-row (first (cover/rows some-layer))
                    bytes (when some-row {(:id some-row) [1 2 3]})]
                (every?
                 (fn [input]
                   (let [o (opts-for sees :at-a-layer-she-may-not-see input)
                         now (into {} (map (fn [x] [x (cover/read-stack o x stack)])) readers)
                         past (into {} (map (fn [x] [x (cover/read-stack o x stack points)])) readers)]
                     (and
                      (every? (fn [x]
                                (and (every? (seen-ids x) (map :id (keys (cover/view (now x)))))
                                     (every? (seen-ids x) (map :id (keys (cover/view (past x)))))))
                              readers)
                      (every? (fn [[x y]]
                                (or (not= (clearance x) (clearance y))
                                    (and (= (the-read (now x)) (the-read (now y)))
                                         (= (the-read (past x)) (the-read (past y))))))
                              (for [x readers y readers] [x y]))
                      (every? (fn [x]
                                (every? (fn [l]
                                          (let [read (cover/read-part o x l)]
                                            (if (sees-layer? sees x l)
                                              (= (vec (cover/rows l)) (:rows read))
                                              (nil? read))))
                                        stack))
                              readers)
                      (or (nil? some-row)
                          (every? (fn [x]
                                    (= (when (sees-layer? sees x some-layer) [1 2 3])
                                       (cover/read-bytes o x some-layer (:id some-row) bytes)))
                                  readers)))))
                 both-inputs))))))

(defn- check-4
  "A layer she may not see tells her no row and no count, under both inputs."
  []
  (let [r (Random. 404)
        ids (atom 0)]
    (trials 3000
            (fn []
              (let [stack (new-stack r ids (inc (rand-below r 4)))
                    sees (new-sees r stack)
                    reader (pick r readers)
                    unseen? #(not (sees-layer? sees reader %))
                    other (mapv #(if (unseen? %) (new-layer r ids [(:lane %) (:part %)]) %) stack)
                    hidden-ids (row-ids (mapcat cover/rows (filter unseen? (concat stack other))))]
                (every? (fn [input]
                          (let [o (opts-for sees :at-a-layer-she-may-not-see input)
                                read (cover/read-stack o reader stack)]
                            (and (= read (cover/read-stack o reader other))
                                 (not-any? hidden-ids (map :id (keys (cover/view read)))))))
                        both-inputs))))))

(defn- check-5
  "A replacing write supersedes every earlier row; a plain write is kept beside."
  []
  (let [r (Random. 505)
        ids (atom 0)
        opts (cover/with-defaults (opts-for #{} :may-see? (constantly true)))]
    (trials 5000
            (fn []
              (let [layer (new-layer r ids [:l0 :p0])]
                (and (= (vec (cover/rows layer)) (:rows (cover/read-part opts :ann layer)))
                     (every? (fn [cell]
                               (let [live (cover/live-rows cell)
                                     last-replacing (last (filter #(some? (:replaces %)) cell))]
                                 (and (if last-replacing
                                        (= (row-ids live)
                                           (row-ids (filter #(<= (:at last-replacing) (:at %)) cell)))
                                        (= live cell))
                                      (some #{(cover/shown opts cell)} live))))
                             (vals (:cells layer)))))))))

(defn- check-6
  "The conflict: rows since the last replacing write, to the part's readers only,
  newest by the given function."
  []
  (let [r (Random. 606)
        ids (atom 0)
        newests [nil first (fn [rows] (apply max-key #(hash (:id %)) rows))]]
    (trials 3000
            (fn []
              (let [layer (new-layer r ids [(pick r lanes) (pick r parts)])
                    sees (new-sees r [layer])
                    newest (pick r newests)
                    reader (pick r readers)
                    o (cond-> (opts-for sees) newest (assoc :newest newest))
                    read (cover/read-part o reader layer)
                    pick-newest (or newest peek)
                    expected (into {} (keep (fn [[place cell]]
                                              (let [live (cover/live-rows cell)]
                                                (when (< 1 (count live)) [place live]))))
                                   (:cells layer))]
                (if (sees-layer? sees reader layer)
                  (and (= expected (:conflicts read))
                       (every? (fn [[place live]]
                                 (= (pick-newest live)
                                    (cover/shown (cover/with-defaults o) (get-in layer [:cells place]))))
                               expected))
                  (and (nil? read)
                       (every? (fn [input]
                                 (empty? (mapcat :conflict
                                                 (vals (:places (cover/read-stack
                                                                 (assoc o :at-a-layer-she-may-not-see input)
                                                                 reader [layer]))))))
                               both-inputs))))))))

(defn- row? [x] (and (map? x) (contains? x :state) (contains? x :at)))

(defn- check-7
  "A writer who cannot see is told limits, act-only rules and her point; no row,
  no count, no rule that reads the part."
  []
  (let [r (Random. 707)
        ids (atom 0)
        reads-part? #(contains? (:reads %) :part)
        new-rules (fn [] (vec (for [i (range (rand-below r 5))]
                                {:rule (swap! ids inc)
                                 :reads (if (chance r 0.5) #{:act} #{:act :part})})))]
    (trials 3000
            (fn []
              (let [layer (new-layer r ids [:l0 :p0])
                    sees (new-sees r [layer])
                    writer (pick r (remove #(sees-layer? sees % layer) (conj readers :eve)))
                    rules (new-rules)
                    controls {:lane :l0 :part :p0 :limits {:acts (rand-below r 50)}
                              :rules rules :count (rand-below r 100)
                              :rows (vec (cover/rows layer))}
                    other (assoc controls
                                 :rules (into (vec (remove reads-part? rules))
                                              (filter reads-part? (new-rules)))
                                 :count (rand-below r 100)
                                 :rows [])
                    judged-at {:base (rand-below r 9) :edition 1}
                    o (opts-for sees :reads-the-part? reads-part?)
                    told (cover/told-to-writer o writer controls judged-at)
                    ;; the base's cap and global rules judge her too (K277)
                    base {:cap (rand-below r 4) :global-rules (new-rules) :keys [(rand-below r 9)]}]
                (and (= told {:limits (:limits controls)
                              :rules (vec (remove reads-part? rules))
                              :judged-at judged-at})
                     (= (cover/told-to-writer o writer (assoc controls :base base) judged-at)
                        (assoc told :base (select-keys base [:cap :global-rules])))
                     (= told (cover/told-to-writer o writer other judged-at))
                     (not-any? row? (tree-seq coll? seq told))
                     (empty? (:rules (cover/told-to-writer (opts-for sees) writer controls judged-at)))))))))

(def agents [:agent.9 :agent.10])

(defn- check-8
  "A refused act is read by its sender, the lane's owners and, for an agent's
  act, the person whose agent it is; by nobody else (law 40)."
  []
  (let [r (Random. 808)]
    (trials 5000
            (fn []
              (let [owners (set (for [x readers l lanes :when (chance r 0.3)] [x l]))
                    sees (set (for [x readers l lanes p parts :when (chance r 0.5)] [x l p]))
                    whose (into {} (for [a agents :when (chance r 0.7)] [a (pick r readers)]))
                    refused {:act (rand-below r 1000) :verdict :refused :word :over-limit
                             :lane (pick r lanes) :place (pick r parts)
                             :judged-at {:base 3 :edition 1} :who (pick r (into readers agents))
                             :position (rand-below r 1000)}
                    o (opts-for sees :owner? (fn [x l] (contains? owners [x l])) :agent-of whose)]
                (and (every? (fn [x]
                               (let [read (cover/read-refused o x refused)]
                                 (if (or (= x (:who refused)) (contains? owners [x (:lane refused)])
                                         (= x (whose (:who refused))))
                                   (= read (dissoc refused :lane :position))
                                   (nil? read))))
                             (into readers agents))
                     ;; she can raise it, with no hidden count; nobody else can (K209)
                     (every? (fn [x]
                               (let [read (cover/read-refused o x refused)
                                     raised (cover/raise-refused o x refused)]
                                 (if read
                                   (= raised {:raise read :by x :to [:owners (:lane refused)]})
                                   (nil? raised))))
                             (into readers agents))
                     ;; without `:agent-of`, sender and owners only
                     (every? (fn [x]
                               (= (some? (cover/read-refused (dissoc o :agent-of) x refused))
                                  (or (= x (:who refused)) (contains? owners [x (:lane refused)]))))
                             (into readers agents))))))))

(defn- check-13
  "Edition 4, D12 (K336): the refusal of a stored reaction's act, or of a
  run's, counted to the person at the root of the lend it stands on, is not
  hers to read unless she is an owner (law 40, \"and by nobody else\"); nobody
  reads a receipt by being the root it carries."
  []
  (let [r (Random. 1313)]
    (trials 5000
            (fn []
              (let [owners (set (for [x readers l lanes :when (chance r 0.3)] [x l]))
                    whose (into {} (for [a agents :when (chance r 0.7)] [a (pick r readers)]))
                    sender (pick r [:reaction.7 :reaction.8 :run.3])
                    root (pick r readers)
                    refused {:act (rand-below r 1000) :verdict :refused :word :over-limit
                             :lane (pick r lanes) :place (pick r parts)
                             :judged-at {:base 3 :edition 1} :who sender :root root
                             :position (rand-below r 1000)}
                    o (opts-for #{} :owner? (fn [x l] (contains? owners [x l])) :agent-of whose)]
                (every? (fn [x]
                          (= (some? (cover/read-refused o x refused))
                             (or (= x sender) (contains? owners [x (:lane refused)]))))
                        (into readers agents)))))))

;; A live read of one part, over random runs.

(defn- next-point
  "One point of a run on one part: writes, a new right, an end, or two at once."
  [r ids {:keys [layer sees?]}]
  (let [move (pick r [:write :grant :end :grant+write :end+write :nothing])
        writes (if (#{:write :grant+write :end+write} move) (inc (rand-below r 2)) 0)]
    {:layer (write r ids layer writes)
     :sees? (case move
              (:grant :grant+write) true
              (:end :end+write) false
              sees?)}))

(defn- observe-point [{:keys [layer sees?]}]
  (fence/observe (opts-for #{} :may-see? (constantly sees?)) :ann layer))

(defn- runs
  "Calls `f` with the live read before and after each move of each run, and
  with what the pushes so far add up to; true when every call is."
  [seed n f]
  (let [r (Random. seed)
        ids (atom 0)]
    (trials n
            (fn []
              (loop [point {:layer {:lane :l0 :part :p0 :cells {}} :sees? false}
                     before fence/unseen
                     sum {}
                     left (inc (rand-below r 12))]
                (if (zero? left)
                  true
                  (let [point' (next-point r ids point)
                        after (observe-point point')
                        p (fence/push before after)
                        sum' (fence/add sum p)]
                    (and (f before after p sum')
                         (recur point' after sum' (dec left))))))))))

(defn- check-9
  "The pushes add up to exactly what she may see."
  []
  (runs 909 10000 (fn [_ {:keys [c v]} _ sum] (= sum (fence/scale c v)))))

(defn- check-10
  "No row while her right does not stand; an end takes back the old view; a new
  right pushes the whole view."
  []
  (runs 1010 10000
        (fn [{c :c v :v} {c' :c v' :v} p _]
          (cond (and (zero? c) (zero? c')) (= {} p)
                (and (= 1 c) (zero? c')) (= p (fence/scale -1 v))
                (and (zero? c) (= 1 c')) (= p v')
                :else true))))

(defn- check-12
  "A read of a stack is fenced at each layer."
  []
  (let [r (Random. 1212)
        ids (atom 0)]
    (trials 2000
            (fn []
              (let [stack0 (new-stack r ids (+ 2 (rand-below r 3)))
                    moves (vec (for [_ (range (inc (rand-below r 10)))]
                                 {:writes (vec (for [_ (range (rand-below r 3))]
                                                 [(rand-below r (count stack0)) (inc (rand-below r 2))]))
                                  :toggle (when (chance r 0.7) (rand-below r (count stack0)))}))]
                (every?
                 (fn [input]
                   (loop [stack stack0
                          sees #{}
                          live (fence/start stack0)
                          moves moves]
                     (if (empty? moves)
                       true
                       (let [{:keys [writes toggle]} (first moves)
                             stack' (reduce (fn [s [i n]] (update s i #(write r ids % n))) stack writes)
                             key-of #(vector :ann (:lane %) (:part %))
                             sees' (if toggle
                                     (let [k (key-of (nth stack toggle))]
                                       (if (sees k) (disj sees k) (conj sees k)))
                                     sees)
                             o (opts-for sees' :at-a-layer-she-may-not-see input)
                             live' (fence/move o :ann live stack')
                             ended (when (and toggle (sees (key-of (nth stack toggle)))) toggle)
                             fresh (cover/view (cover/read-stack o :ann stack'))]
                         (and (= fresh (:view live'))
                              (every? (fn [[{c' :c} p]] (or (= 1 c') (every? neg? (vals p))))
                                      (map vector (:observed live') (:pushes live')))
                              (or (nil? ended)
                                  (let [held (nth (:held live) ended)]
                                    (and (= (nth (:pushes live') ended) (fence/scale -1 held))
                                         (every? #(= -1 (get (:push live') %))
                                                 (filter #(contains? held %) (keys (:view live)))))))
                              (recur stack' sees' live' (rest moves)))))))
                 both-inputs))))))

;; ## The copies, each with one rule taken out

(defn- settle-where-a-hide-falls-through [opts {:keys [lane part cells]}]
  (into {}
        (keep (fn [[place cell]]
                (let [row (cover/shown opts cell)]
                  (when (and row (= :value (:state row)))
                    [place {:row row :layer [lane part]}]))))
        cells))

(defn- settle-where-an-inherit-stops [opts {:keys [lane part cells]}]
  (into {}
        (keep (fn [[place cell]]
                (when-let [row (cover/shown opts cell)]
                  [place (cond-> {:row row :layer [lane part]}
                           (cover/conflict cell) (assoc :conflict (cover/conflict cell)))])))
        cells))

(defn- reached-layers-gated-at-the-top [opts reader stack]
  (let [[top] stack]
    {:layers (if (or (nil? top) ((:may-see? opts) reader (:lane top) (:part top))) (vec stack) [])}))

(defn- read-stack-stopping-where-the-hidden-layer-holds-a-row
  [opts reader stack & _]
  (let [opts (cover/with-defaults opts)
        seen? #((:may-see? opts) reader (:lane %) (:part %))
        places (reduce cover/over {}
                       (map (fn [l]
                              (cond (seen? l) (cover/settle opts l)
                                    (= :stop (:at-a-layer-she-may-not-see opts))
                                    (update-vals (cover/settle opts l) (constantly {:row nil}))
                                    :else {}))
                            stack))
        places (into {} (filter (comp :row val)) places)]
    {:places places
     :shows (into {} (keep (fn [[pl {:keys [row]}]] (when (= :value (:state row)) [pl row]))) places)}))

(defn- live-rows-dropping-only-the-named-row [cell]
  (let [named (set (keep :replaces cell))]
    (filterv #(not (named (:id %))) cell)))

(defn- read-part-raising-the-conflict-to-all [opts reader layer]
  (let [opts (cover/with-defaults opts)]
    (if ((:may-see? opts) reader (:lane layer) (:part layer))
      {:rows (vec (cover/rows layer))
       :conflicts (into {} (keep (fn [[pl cell]] (when-let [c (cover/conflict cell)] [pl c])))
                        (:cells layer))}
      {:conflicts (into {} (keep (fn [[pl cell]] (when-let [c (cover/conflict cell)] [pl c])))
                        (:cells layer))})))

(defn- told-to-writer-with-every-rule [_ _ {:keys [limits rules]} judged-at]
  {:limits limits :rules (vec rules) :judged-at judged-at})

(defn- read-refused-by-the-part-s-readers-too [opts reader {:keys [lane place who] :as refused}]
  (when (or (= reader who) ((:owner? opts) reader lane) ((:may-see? opts) reader lane place))
    (select-keys refused cover/receipt-keys)))

(defn- read-refused-by-the-root-too [opts reader {:keys [root] :as refused}]
  (when (or (= reader (:who refused)) ((:owner? opts) reader (:lane refused)) (= reader root)
            (when-let [agent-of (:agent-of opts)] (= reader (agent-of (:who refused)))))
    (select-keys refused cover/receipt-keys)))

(defn- push-without-the-second-term [{:keys [v]} {c' :c v' :v}]
  (fence/scale c' (fence/minus v' v)))

(defn- push-with-the-old-right-in-front [{:keys [c v]} {c' :c v' :v}]
  (fence/add (fence/scale c (fence/minus v' v)) (fence/scale (- c' c) v)))

(defn- push-with-the-third-term [{:keys [c v]} {c' :c v' :v}]
  (fence/add (fence/add (fence/scale c' (fence/minus v' v)) (fence/scale (- c' c) v))
             (fence/scale (- c' c) (fence/minus v' v))))

(def ^:private two-term-push fence/push)

(defn- move-fenced-at-the-top-only [opts reader live stack]
  (let [now (mapv #(fence/observe opts reader %) stack)
        pushes (vec (map-indexed (fn [i [b n]]
                                   (if (zero? i) (fence/push b n) (fence/minus (:v n) (:v b))))
                                 (map vector (:observed live) now)))
        held (mapv fence/add (:held live) pushes)
        view (cover/view (fence/read-held opts reader stack now held))]
    {:observed now :held held :pushes pushes :view view
     :push (fence/minus view (:view live))}))

;; ## The sentences

(def sentences
  [{:n 1 :check check-1
    :says "Through a stack, a place shows the topmost row that is not an inherit: a value shows, a hide shows nothing and lets nothing beneath show, and an inherit falls through."
    :copy "a hide falls through like an inherit"
    :red {#'cover/settle settle-where-a-hide-falls-through}}
   {:n 2 :check check-2
    :says "Putting layers together does not depend on how they are grouped, a layer of inherits alone changes no read, and a stack with a layer repeated reads the same."
    :copy "an inherit stops the read like a hide"
    :red {#'cover/settle settle-where-an-inherit-stops}}
   {:n 3 :check check-3
    :says "A part is served only to a reader who may see it now, at every layer of a stack and at any past point, and two readers who may see the same parts get the same rows."
    :copy "see is asked at the top layer of a stack only"
    :red {#'cover/reached-layers reached-layers-gated-at-the-top}}
   {:n 4 :check check-4
    :says "A reader who may not see a layer is told no row and no count of it, under both values of the input."
    :copy "under :stop, the read stops only at places where the hidden layer holds a row"
    :red {#'cover/read-stack read-stack-stopping-where-the-hidden-layer-holds-a-row}}
   {:n 5 :check check-5
    :says "A write that replaces supersedes every earlier row of its cell, and a write that does not is kept beside the others."
    :copy "a replacing write supersedes only the row it names"
    :red {#'cover/live-rows live-rows-dropping-only-the-named-row}}
   {:n 6 :check check-6
    :says "The conflict of a cell is its rows since the last write that replaced, when they are more than one; it is given to the part's readers and to nobody else; the row that shows as newest is the one the given function picks."
    :copy "the conflict is raised to every reader, seeing or not"
    :red {#'cover/read-part read-part-raising-the-conflict-to-all}}
   {:n 7 :check check-7
    :says "A writer who cannot see a part is told its limits, its rules that look only at the act and the point she was judged at, and no row, no count and no rule that reads the part."
    :copy "she is told every rule of the part"
    :red {#'cover/told-to-writer told-to-writer-with-every-rule}}
   {:n 8 :check check-8
    :says "A refused act is read by its sender, the lane's owners and, for an agent's act, the person whose agent it is, and by nobody else."
    :copy "the part's readers read it too"
    :red {#'cover/read-refused read-refused-by-the-part-s-readers-too}}
   {:n 9 :check check-9
    :says "Over 10,000 random runs of writes, new rights to see and ends of them, the pushes of a live read add up to exactly what the reader may see at the end."
    :copy "the push without its second term, (c' - c)·v"
    :red {#'fence/push push-without-the-second-term}}
   {:n 10 :check check-10
    :says "While her right to see does not stand no push carries a row; an end pushes exactly the old view, taken back; a new right pushes the whole view."
    :copy "the old right in front, c·(v' - v) + (c' - c)·v"
    :red {#'fence/push push-with-the-old-right-in-front}}
   {:n 11 :check (fn [] (not (check-9)))
    :green {#'fence/push push-with-the-third-term}
    :says "The three-term form fails the check of sentence 9."
    :copy "the two-term form in place of the three-term form"
    :red {#'fence/push two-term-push}}
   {:n 12 :check check-12
    :says "A read of a stack is fenced at each layer: when her right to see one layer ends, the pushes take back every row that came from that layer, and after them her view is exactly what a fresh read without that right gives, under each value of the input."
    :copy "only the topmost layer of a stack is fenced"
    :red {#'fence/move move-fenced-at-the-top-only}}
   {:n 13 :check check-13
    :says "A stored reaction's or a run's refused act is not read by the person at the root of the lend it stands on, unless she is an owner (edition 4, D12)."
    :copy "the receipt follows the count to the root of the lend (edition 3)"
    :red {#'cover/read-refused read-refused-by-the-root-too}}])

(defn- holds? [redefs check]
  (try (boolean (with-redefs-fn redefs check))
       (catch Throwable t
         (println "  threw:" (.getMessage t))
         false)))

(defn -main [& _]
  (let [results
        (doall
         (for [{:keys [n check says copy red green]} sentences]
           (let [passed (holds? (or green {}) check)
                 _ (println (if passed "PASSED" "FAILED") (str n ".") says)
                 red? (not (holds? red check))]
             (if red?
               (println "RED" (str n ".") says (str "\n    the copy: " copy))
               (println "FAILED" (str n ".") "not shown red: the check still holds on the copy:" copy))
             {:passed passed :red red?})))
        passed (count (filter :passed results))
        red (count (filter :red results))]
    (println (str "\n" passed " of " (count results) " PASSED, "
                  red " of " (count results) " shown RED."))
    (shutdown-agents)
    (System/exit (if (= passed red (count results)) 0 1))))

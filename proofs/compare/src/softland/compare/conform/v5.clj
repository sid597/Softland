(ns softland.compare.conform.v5
  "Run 5, change 7 (rows T1 to T3 of `R5/builds-lists.md`): a case as
  `Table.v5` reads it, the table the statements are proved of.

  - **T1, the ids (law 54).** Under `.v5` the gate makes an item's id from the
    act's id and the item's index, whatever number the act wrote. Each act's
    `i`-th start gets the id `<act id>#<i>`, the machine's text of that pair
    (`Text.lean` `idText`). A's door makes its id from the same pair
    (`door/ids.clj` `item-id`, a hash of the act's id and the index), so the
    pair is the map between A's id and the machine's.
  - **T2, the names.** Every later name of a made item is carried to the made
    id, as `toV5` does on the Lean side (`Conform/Main.lean`): an act's stands,
    ends and `based=`; a start's `src` and `replaces`; an owner state's seats; a
    voice's content (its starts, ends) and what it stands under. A history (a
    case that asks `run`) carries each act's names to every later act; any
    other case judges its acts one by one on its state, so each act carries
    only its own names. Ids of the case's state are the deploy's (numbers) and
    are kept.
  - **T3, the agents (law 60).** An agent's id is made from her person: each
    `:agent.N` drawn from no person becomes `:agent.<p>_N`, `p` the person the
    base's record (`agents=`) names first for it, else person 1 (a default:
    the generator's `aN` is claimed by nobody in such a case). The record's
    claims and makers are carried with it.

  The generator still draws numbers (`:fresh`) and this pass carries them
  after the case is drawn: one function of the drawn case, applied before
  the case reaches the machine or a build, so both read the same text."
  (:require [clojure.string :as str]
            [clojure.walk :as walk]
            [softland.compare.conform.text :as t]))

(defn- carry [m x] (get m x x))

(def in-content
  "The text of `ActId.inContent` (Core.lean:1349): how a voice's content names
  the items the act it agrees to starts, by index alone (`Id.inAct`)."
  "C.sys.P.sys.0")

(defn content-names
  "Harness round 4: how the machine's `contentOf` names an act's own starts
  inside a content (`Start.inAct`, `ActId.inContent`): the i-th start of the
  content (its body starts, as `gen/content-of` keeps them) is
  `<inContent>#<i>`, as `carry-payload` writes a voice's content. Only ids
  the table made (`.v5`, text) are named so; under `.v3` a voice's content
  names the drawn numbers, as the act does, and the map is empty."
  [a]
  (into {} (keep-indexed (fn [i st] (when (string? (:id st)) [(:id st) (str in-content "#" i)])))
        (filter #(= :body (first (:payload %))) (:starts a))))

(defn in-content-naming
  "`x`, an act's content or an act's form with `:starts` and `:ends`, with
  every name of the act's own starts (`content-names` of the case act `a`)
  written in the machine's naming."
  [a x]
  (let [m (content-names a)]
    (if (empty? m)
      x
      (cond-> (update x :starts #(walk/postwalk-replace m %))
        (contains? x :ends) (update :ends (fn [es] (into (empty es) (map #(carry m %)) es)))))))

(declare carry-seats)

(defn- carry-payload [m [k & more :as p]]
  (case k
    ;; harness round 2 (build C's round 1): a content's own starts, and every
    ;; name of one of them inside it, are `<inContent>#<i>`, as the machine
    ;; reads a voice's content (`Start.inAct`); before, they kept the drawn
    ;; number, so under `.v5` no voice agreed to an act that starts anything
    :names (let [[content under] more
                 own (reduce (fn [o [i st]] (if (contains? o (:id st)) o (assoc o (:id st) (str in-content "#" i))))
                             {} (map-indexed vector (:starts content)))
                 m' (merge m own)]
             [:names (-> content
                         (update :ends #(mapv (partial carry m) %))
                         (update :starts (fn [ss] (vec (map-indexed
                                                        (fn [i st] (-> st
                                                                       (assoc :id (str in-content "#" i))
                                                                       (update :src (partial carry m'))
                                                                       (update :replaces (partial carry m'))
                                                                       (update :payload (partial carry-seats m'))))
                                                        ss)))))
              (carry m under)])
    :body (let [[b] more]
            (if (= :owners (first b))
              [:body [:owners (update (second b) :seats
                                      (fn [ss] (mapv #(update % :id (partial carry m)) ss)))]]
              p))
    p))

(defn- carry-seats
  "An owner state's seats carried; any other payload as it is."
  [m p]
  (if (and (= :body (first p)) (= :owners (first (second p))))
    [:body [:owners (update (second (second p)) :seats (fn [ss] (mapv #(update % :id (partial carry m)) ss)))]]
    p))

(defn- carry-start [m st]
  (-> st
      (update :src (partial carry m))
      (update :replaces (partial carry m))
      (update :payload (partial carry-payload m))))

(defn- carry-act
  "The act with its own starts made, and every name of an earlier made id
  (`m`) and of its own carried."
  [m a]
  (let [ax (t/act-id-text (:id a))
        ;; a number the act wrote twice names its first start, as `toV5` reads it
        own (reduce (fn [o [i st]] (if (contains? o (:id st)) o (assoc o (:id st) (str ax "#" i))))
                    {} (map-indexed vector (:starts a)))
        m' (merge m own)]
    [own
     (-> a
         (update :stands #(mapv (partial carry m') %))
         (update :ends #(mapv (partial carry m') %))
         (cond-> (seq (:based-on a)) (update :based-on #(mapv (fn [[i k]] [(carry m' i) k]) %)))
         (update :starts (fn [ss] (vec (map-indexed (fn [i st] (assoc (carry-start m' st) :id (str ax "#" i))) ss)))))]))

(defn- history? [c] (some #(= ["run"] (vec (rest %))) (:questions c)))

(defn ids
  "T1 and T2: the case's acts with their made ids and every name carried."
  [c]
  (if (history? c)
    (assoc c :acts (first (reduce (fn [[acc m] a]
                                    (let [[own a'] (carry-act m a)]
                                      [(conj acc a') (merge m own)]))
                                  [[] {}] (:acts c))))
    (assoc c :acts (mapv #(second (carry-act {} %)) (:acts c)))))

(defn- plain-agent-n [x]
  (when (keyword? x)
    (some-> (re-matches #"agent\.(\d+)" (name x)) second parse-long)))

(defn agents
  "T3: each agent drawn from no person is made from one."
  [c]
  (let [claims (mapcat :agents (:policies c))
        whose (fn [n] (or (some (fn [[a p]] (when (= a n) p)) claims) 1))
        rename (fn [x] (if-let [n (plain-agent-n x)] (t/agent (str (whose n) "_" n)) x))]
    (cond-> (walk/postwalk rename c)
      (seq (:policies c))
      (update :policies
              (fn [ps] (mapv (fn [pol]
                               (update pol :agents (fn [as] (mapv (fn [[a p]]
                                                                    [(if (number? a) (str (whose a) "_" a) a) p])
                                                                  as))))
                             ps))))))

(defn case->v5
  "The case as `Table.v5` reads it (T1 to T3)."
  [c]
  (-> c agents ids))

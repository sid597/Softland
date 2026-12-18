(ns softland.store.read-path-pure-proof
  "The read path without a cluster, on the record in memory: what a lane's
  task answers (`softland.store.read-path.lanes`), how the layers are put
  together (`answer`), the form of a query (`query`), and the live read
  (`live`) under every order of its pushes and checks that a seed draws.
  Clojure alone.

    clojure -M:store -m softland.store.read-path-pure-proof

  Each sentence is run as built, then once with its rule broken, and must fail
  there. The histories are acts that the gates' own pure step judges, so what
  is in the index is what a gate would have put there. `reference` is the same
  read worked out from all the acts ever taken, with brief E's cover and with
  brief B's rights asked at one point, and reads no index.

  What it does not reach: Rama, its pushes and the locks of
  `softland.store.read-path`. Those are the read path's proof's, on a
  cluster."
  (:require [clojure.set :as set]
            [softland.store.door.text :as text]
            [softland.store.gate.rules :as rules]
            [softland.store.gate.seam :as seam]
            [softland.store.gate.sight :as sight]
            [softland.store.hand :as hand]
            [softland.store.read-path.answer :as answer]
            [softland.store.read-path.cover :as cover]
            [softland.store.read-path.fence :as fence]
            [softland.store.read-path.lanes :as lanes]
            [softland.store.read-path.live :as live]
            [softland.store.read-path.query :as query]
            [softland.store.read-path.words :as words]
            [softland.store.record.in-memory :as mem]
            [softland.store.record.rows :as rows])
  (:import [java.util Random]))

(defn- below [^Random r n] (.nextInt r (int n)))
(defn- chance [^Random r p] (< (.nextDouble r) (double p)))
(defn- pick [r coll] (nth (vec coll) (below r (count coll))))

;; ------------------------------------------------------------- a history

(def her-agent (:agent (hand/agent-of 3)))
(def lane (hand/lane 2 :read))
(def owner (:who lane))
(def the-parts [hand/part-a hand/part-b])
(def all-cells (for [e [1 2 3] k [:a :b]] [(hand/uuid-of [:entity e]) k]))
(def askers [owner (hand/person 3) (hand/person 4) her-agent :not-signed-in])

(def base-record
  (hand/made-of (rules/gate `rules/editions true)
                (map #(hand/stamped % {})
                     (concat hand/first-acts (hand/her (hand/came-in 2) (hand/came-in 3) (hand/came-in 4) (:record (hand/agent-of 3)))))))

(def base-point (mem/copy-whole-to base-record))
(def gate (rules/gate `rules/editions false))

(def start
  (-> (assoc mem/empty-record :copy (:copy base-record))
      (hand/made-of gate [(hand/stamped (first (hand/her (:make lane))) {:base base-point})])))

(defn- latest-of [record pl slot] (:latest (mem/entry record (:lane lane) [:cell pl slot])))

(defn- drawn
  "One act of the lane: mostly a row of the owner's, in one state or another and
  in place of the latest or beside it; or a permission to see given, lent on,
  narrowed or ended; or a row of one who may not write."
  [r record gives i]
  (let [pl (pick r the-parts)
        by (fn [who stands more] (hand/act who (:lane lane) [:h i] pl (merge {:stands-on stands} more)))
        own [(:own lane)]
        its (fn [k] (filter #(and (= pl (:place %)) (= k (:kind %))) gives))
        [e k :as slot] (pick r all-cells)]
    (case (int (below r 12))
      (0 1 2 3 4 5)
      (let [latest (latest-of record pl slot)]
        (by owner own {:facts [(merge {:e e :k k} (pick r [{:v i} {:v (str "row " i)} {:v i} {:is :hide} {:is :inherit}])
                                      (when (and latest (chance r 0.5)) {:replaces latest}))]}))
      (6 7) (by owner own {:facts [(hand/given (pick r [(hand/person 3) (hand/person 3) (hand/person 4) :anyone :anyone-signed-in]) (:own lane) (hand/right pl true (chance r 0.3) true))]})
      8 (if-let [g (some->> (its :given) (filter #(= (hand/person 3) (:to %))) seq (pick r))]
          (by (hand/person 3) [(:id g)] {:facts [(hand/lent her-agent (:id g) (hand/right pl true false false))]})
          (by owner own {:facts [(hand/row 1 :a i)]}))
      (9 10) (if (seq gives)
               (let [g (pick r gives)]
                 (hand/act owner (:lane lane) [:h i] (:place g) {:stands-on own :ends [(:id g)]}))
               (by owner own {:facts [(hand/row 2 :b i)]}))
      11 (if-let [g (some->> (its :given) seq (pick r))]
           (if (chance r 0.5)
             (by owner own {:facts [{:softland.store/narrowing {:of (:id g) :to (hand/right pl false true false)}}]})
             (by (hand/person 4) [(:id g)] {:facts [{:e e :k k :v i}]}))
           (by (hand/person 4) own {:facts [{:e e :k k :v i}]})))))

(defn- gives-in [act]
  (for [[n f] (map-indexed vector (:facts act)) [k kind] [[:softland.store/given :given] [:softland.store/lent :lent]] :let [p (get f k)] :when p]
    {:id (hand/item act n) :to (:holder p) :place (:place act) :kind kind}))

(defn history
  "`n` drawn acts, one after the other: the record after each, the first the
  lane as made."
  [seed n]
  (let [r (Random. seed)]
    (loop [i 0 records [start] gives []]
      (if (= i n)
        records
        (let [record (peek records)
              act (drawn r record gives i)
              {:keys [record answer]} (seam/step record gate (hand/stamped (first (hand/her act)) {:base base-point}))]
          (recur (inc i) (conj records record)
                 (if (= [:judged :taken] answer) (vec (concat (remove #(contains? (set (:ends act)) (:id %)) gives) (gives-in act))) gives)))))))

;; ------------------------------------------------------------ the reference

(defn may-see?
  "Her right in a part by brief B's rule on all that the lane ever started, with
  no run and no bound."
  [record asker pl]
  (let [started (for [[[l k] it] (:entries record) :when (and (= l (:lane lane)) (vector? k) (= :started (first k)))] it)
        have (into {} (mapcat (fn [{:keys [id] :as it}]
                                [[[:entry [:started id]] it]
                                 [[:entry [:ended id]] (mem/entry record (:lane lane) [:ended id])]
                                 [[:entry [:narrowed id]] (mem/entry record (:lane lane) [:narrowed id])]]))
                   started)]
    (boolean (#'softland.store.gate.stands/may-see-part? (:b-ctx (#'sight/line-for have asker)) asker pl))))

(defn- text-of-item [it] (let [[_ [_ v]] (:payload it)] (when (vector? v) (second v))))

(defn reference-layer
  "A part as brief E reads one: all rows it ever had, from the line and the
  items, the numbers counted here."
  [record pl]
  (let [things (map val (sort-by key (get-in record [:things (:lane lane)])))
        taken (filter #(= :taken (:verdict (mem/held record (:lane lane) (hand/id-of %)))) things)
        rows (loop [[act & more] (filter #(and (= pl (:place %)) (some :e (:facts %))) taken) at 1 out []]
               (if (nil? act)
                 out
                 (recur more (inc at)
                        (into out (for [[n f] (map-indexed vector (:facts act)) :when (:e f)]
                                    (cond-> {:id (hand/item act n) :at at :e (:e f) :k (:k f) :replaces (:replaces f) :who (:who act) :state (or (:is f) :value)}
                                      (nil? (:is f)) (assoc :text (text-of-item (mem/entry record (:lane lane) [:started (hand/item act n)])))))))))]
    {:lane (:lane lane) :part (second pl) :cells (update-vals (group-by (juxt :e :k) rows) vec)}))

(defn- as-compared [row] (select-keys row [:id :at :e :k :replaces :who :state :text]))

(defn- read-all
  "Every page of a question of rows, of `most` each."
  [record question most]
  (loop [from (:from question) out [] pages 0]
    (let [got (lanes/ask record `rules/editions (:lane lane) (assoc question :from from :most most))]
      (cond (not= :yes (:sees got)) got
            (and (:next got) (< pages 200)) (recur (:next got) (into out (:rows got)) (inc pages))
            :else (assoc got :rows (into out (:rows got)) :pages (inc pages))))))

(def whole {:ask :rows :from (first rows/whole-part) :to (second rows/whole-part) :chars lanes/texts-of-one-answer})

;; --------------------------------------------------------------- the checks

(defn s-as-the-reference
  "Now and at past points, for each asker, by pages of any size."
  []
  (every? true?
          (for [seed (range 12)
                :let [records (history seed 60) record (peek records) r (Random. (+ 1000 seed))]
                pl the-parts
                :let [layer (reference-layer record pl) all (cover/rows layer)
                      last-at (reduce max 0 (map :at all))]
                asker askers
                at [nil (inc (below r (max 1 last-at))) last-at]
                :let [question (cond-> (assoc whole :asker asker :part (second pl)) at (assoc :at at))
                      got (read-all record question (pick r [1 2 5 100]))
                      want (mapcat (fn [[_ cell]] (cover/live-rows cell)) (:cells (cover/as-of layer at)))]]
            (if (may-see? record asker pl)
              (and (= :yes (:sees got))
                   (= (set (map as-compared want)) (set (map as-compared (:rows got))))
                   (= (count want) (count (:rows got))))
              (= {:sees :no} got)))))

(defn s-nothing-of-what-is-not-hers
  "What one who may not see a part is answered is the same before and after the
  act that wrote into it, whatever she asks; and it names no row and no count."
  []
  (let [seen-apart (atom 0)]
    (and
     (every? true?
             (for [seed (range 8)
                   :let [records (history seed 50)]
                   [a b] (partition 2 1 records)
                   pl the-parts
                   asker askers
                   :when (and (not (may-see? a asker pl)) (not (may-see? b asker pl))
                              (not= (mem/entry a (:lane lane) [:count pl]) (mem/entry b (:lane lane) [:count pl])))
                   question [(assoc whole :asker asker :part (second pl) :most 5)
                             (assoc whole :asker asker :part (second pl) :most 5 :at 1)
                             {:ask :said :asker asker :part (second pl) :from "[" :most 5 :chars 1000}
                             {:ask :rows :asker asker :part (second pl) :cell (rows/cell-text (first all-cells)) :chars 1000}]
                   :let [said (fn [record] (lanes/ask record `rules/editions (:lane lane) question))]]
               (do (swap! seen-apart inc)
                   (and (= {:sees :no} (said a)) (= (said a) (said b))))))
     (< 200 @seen-apart))))

(defn- through [asker & more] (merge {:asks [:range :first :last] :asker asker :through (mapv (fn [pl] {:lane (:lane lane) :part (second pl) :at nil}) the-parts)} (apply hash-map more)))

(defn- once
  "A read of facts asked once, against a record: as `softland.store.read-path`
  asks each layer and puts them together."
  [record {:keys [asker asks] :as query}]
  (let [[from to] (rows/ends-of asks)
        layers (mapv (fn [{:keys [part at] :as layer}]
                       (let [{:keys [sees rows] :as got} (lanes/ask record `rules/editions (:lane lane)
                                                                   (cond-> {:ask :rows :asker asker :part part :from from :to to :most 1000 :chars lanes/texts-of-one-answer} at (assoc :at at)))]
                         (cond-> (assoc (select-keys layer [:lane :part]) :shown (= :yes sees))
                           (= :yes sees) (assoc :at (:at got) :stale (:stale got) :cells (answer/cells-of-rows rows)))))
                     (:through query))]
    (answer/whole query layers nil)))

(defn s-through-the-layers
  "A read through two parts is brief E's cover of them, stopping where she may
  not see or going past it; it says where it stopped, and never whether a part
  that she may not see is there."
  []
  (every? true?
          (for [seed (range 8)
                :let [record (peek (history seed 60)) stack (mapv #(reference-layer record %) the-parts)]
                asker askers past? [false true]
                :let [got (once record (through asker :past-what-is-not-shown past?))
                      sees (mapv #(may-see? record asker %) the-parts)
                      want (cover/read-stack {:may-see? (fn [a _ part] (may-see? record a [:part part])) :owner? (constantly false)
                                              :at-a-layer-she-may-not-see (if past? :go-past :stop)}
                                             asker stack)
                      whys (into {} (map (juxt :part :why)) (:left-out got))]]
            (and (= (set (keys (:places want))) (set (keys (:places got))))
                 (every? (fn [[place {:keys [row conflict] [_ part] :layer}]]
                           (let [x (get-in got [:places place])]
                             (and (= (:id row) (:fact x)) (= part (:part x))
                                  (= (if (= :value (:state row)) :value (:state row)) (:holds x))
                                  (= (mapv :id conflict) (mapv :fact (:conflict x))))))
                         (:places want))
                 (= whys (into {} (for [[i pl] (map-indexed vector the-parts)
                                        :let [above? (every? true? (take i sees))]
                                        :when (or (not (sees i)) (and (not past?) (not above?)))]
                                    [(second pl) (if (or past? above?) :not-shown :beneath-one-not-shown)])))))))

(defn s-the-states-and-a-conflict []
  (let [[e k] (first all-cells) pl hand/part-a
        row (fn [n more] (merge {:id n :at n :e e :k k :state :value :text (str n) :who owner :beside 1} more))
        one (fn [layers] (answer/whole {:asks [:place e k]} (mapv (fn [[part rows]] {:lane 1 :part part :shown true :at 9 :stale false :cells (answer/cells-of-rows rows)}) layers) nil))]
    (and (= {:holds :value :value 2 :part pl} (select-keys (:place (one [[pl [(row 2 nil)]]])) [:holds :value :part]))
         (= :hide (:holds (:place (one [[:above [(row 2 {:state :hide :text nil})]] [:beneath [(row 1 nil)]]]))))
         (= :beneath (:part (:place (one [[:above [(row 2 {:state :inherit :text nil})]] [:beneath [(row 1 nil)]]]))))
         (= {:holds :no-fact-given} (:place (one [[:above []] [:beneath [(row 1 {:state :inherit :text nil})]]])))
         (= {:holds :value :apart 70000} (select-keys (:place (one [[pl [(row 1 {:text nil :apart 70000})]]])) [:holds :apart :value]))
         (= {:holds :not-a-value} (select-keys (:place (one [[pl [(row 1 {:text "#("})]]])) [:holds :value]))
         (let [x (:place (one [[pl [(row 1 nil) (row 2 {:beside 2}) (row 3 {:beside 30})]]]))]
           (and (= 3 (:fact x)) (= [1 2 3] (map :fact (:conflict x))) (= 30 (:live-rows x)))))))

;; ------------------------------------------------------------- a live read

(defn- run-of-rows [record {:keys [part]} [from to]]
  (into (sorted-map) (mem/index-from record (:lane lane) [:live part] from to Long/MAX_VALUE)))

(defn- keys-apart [a b] (filterv #(not= (get a %) (get b %)) (set/union (set (keys a)) (set (keys b)))))

(defn- sees-answer [record asker part]
  (let [{:keys [sees] :as got} (lanes/ask record `rules/editions (:lane lane) {:ask :sees :askers [asker] :part part})]
    (assoc (select-keys got [:point :at :stale]) :sees (if (contains? sees asker) :yes :no))))

(defn played
  "A live read while a history goes on. Each push has a queue of its own, which
  keeps its order; a check is asked, is answered by the record of a moment
  between, and comes back when the seed says. What is given is looked at after
  each step. `:faults` is every row that she was given though at no moment from
  the act that wrote it on had she the right to see; `:told` is the last whole
  answer with the changes since put into it."
  [seed query]
  (let [r (Random. seed) records (history (+ 500 seed) 50) asker (:asker query) ends (rows/ends-of (:asks query))
        rights (fn [record part] [(or (mem/entry record (:lane lane) [:rights-point [:part part]]) -1) (or (mem/entry record (:lane lane) [:rights-point :owners]) -1)])
        n (count (:through query))
        sees-at (vec (for [record records] (mapv #(may-see? record asker [:part (:part %)]) (:through query))))
        ;; the record after which each row stood, by its number in the part
        wrote (memoize (fn [part at] (first (keep-indexed (fn [i record] (when (<= (long at) (long (or (mem/entry record (:lane lane) [:count [:part part]]) 0))) i)) records))))
        first-events (into {} (for [i (range n)] [[:rights i] [(rights (first records) (:part (nth (:through query) i)))]]))]
    (loop [now 0 state (live/begin query) queues first-events checks {} pushes {} told nil faults [] steps 0]
      (let [record (nth records now)
            settle (fn [state i layer]
                     ;; what `softland.store.read-path/watched` does, with no Rama
                     (let [layer (if (live/sees? layer) (update layer :watch #(or % (Object.))) (dissoc layer :watch))
                           check? (live/wants-a-check? layer)]
                       [(assoc-in state [:layers i] (cond-> layer check? live/asked)) check?]))
            step (fn [i f]
                   (let [was-watch (get-in state [:layers i :watch])
                         [after check?] (settle state i (f (get-in state [:layers i])))
                         watch (get-in after [:layers i :watch])
                         part (:part (nth (:through query) i))
                         opened? (and watch (not (identical? watch was-watch)))
                         left? (and was-watch (nil? watch))
                         change (when told (live/told state after))
                         ready? (and (nil? told) (live/settled? after))]
                     {:state after
                      :queues (cond-> queues opened? (assoc [:rows i] [{:anew (run-of-rows record {:part part} ends)}]) left? (dissoc [:rows i]))
                      :pushes (cond-> pushes (or opened? left?) (dissoc i))
                      :checks (cond-> checks check? (assoc i nil))
                      :told (cond ready? (live/whole after)
                                  (:anew change) (:anew change)
                                  (:changed change) (update told :places (fn [places] (reduce (fn [m [p x]] (if (= answer/no-fact-given x) (dissoc m p) (assoc m p x))) places (:changed change))))
                                  :else told)
                      :faults (into faults (for [[j {:keys [given part]}] (map-indexed vector (:layers after)) :when given
                                                 row (mapcat val (:cells given))
                                                 :let [w (wrote part (:at row))]
                                                 :when (not-any? #(get-in sees-at [% j]) (range w (inc now)))]
                                             [now j (:at row)]))}))
            waiting (vec (concat (for [[q events] queues :when (seq events)] [:event q]) (for [[i a] checks] [(if a :back :look) i])
                                 (when (< now (dec (count records))) [[:act] [:act]])))]
        (cond
          (< 5000 steps) {:faults [:no-rest]}
          (empty? waiting) {:state state :told told :record record :faults faults}
          :else
          (let [[what x] (pick r waiting)]
            (case what
              :act
              (let [after (nth records (inc now))]
                (recur (inc now) state
                       (into {} (for [[[kind i :as q] events] queues
                                      :let [part (:part (nth (:through query) i))]]
                                  [q (if (= :rights kind)
                                       (cond-> events (not= (rights record part) (rights after part)) (conj (rights after part)))
                                       (let [a (run-of-rows record {:part part} ends) b (run-of-rows after {:part part} ends)]
                                         (cond-> events (not= a b) (conj {:named (keys-apart a b) :value b}))))]))
                       checks pushes told faults (inc steps)))
              :look (recur now state queues (assoc checks x (sees-answer record asker (:part (nth (:through query) x)))) pushes told faults (inc steps))
              :back (let [a (get checks x) {:keys [state queues pushes told faults] c :checks} (let [checks (dissoc checks x)] (update (step x #(live/checked % a)) :checks (fn [c] (if (contains? (dissoc c x) x) c (if (nil? (get c x ::none)) c (merge checks (dissoc c x)))))))]
                      (recur now state queues c pushes told faults (inc steps)))
              :event
              (let [[kind i] x event (first (get queues x)) queues-left (update queues x (comp vec rest))]
                (if (= :rights kind)
                  (let [{:keys [state checks pushes told faults] q :queues} (step i #(live/heard % (apply max event)))]
                    (recur now state (update q x (comp vec rest)) checks pushes told faults (inc steps)))
                  (let [push (live/pushed (or (get pushes i) live/nothing-pushed) (or (:anew event) (:value event)) (if (:anew event) :all (:named event)))
                        {:keys [state checks told faults] q :queues} (step i #(live/rows-pushed % push))]
                    (recur now state (assoc q x (get queues-left x)) checks (assoc pushes i push) told faults (inc steps))))))))))))

(defn- plain [answer] (dissoc answer :at :not-whole))

(defn s-the-fence
  "Under every order drawn: no row is ever given that no moment of hers since
  it was written let her see; and at rest she has what a read asked once gives,
  and has been told it."
  []
  (every? true?
          (for [seed (range 60)
                :let [asker (nth [(hand/person 3) (hand/person 4) her-agent :not-signed-in] (mod seed 4))
                      query (through asker :past-what-is-not-shown (even? (quot seed 4))
                                     :asks (nth [[:range :first :last] [:entity (ffirst all-cells)]] (mod (quot seed 8) 2)))
                      {:keys [state told record faults]} (played seed query)]]
            (and (empty? faults)
                 (live/settled? state)
                 (= (plain (once record query)) (plain (live/whole state)) (plain told))))))

(defn s-the-same-as-the-algebra
  "At rest each layer holds what brief E's fence comes to by moving through
  every point of the history."
  []
  (every? true?
          (for [seed (range 24)
                :let [asker (nth [(hand/person 3) (hand/person 4) her-agent] (mod seed 3))
                      records (history (+ 500 seed) 50)
                      opts (fn [record] {:may-see? (fn [a _ part] (may-see? record a [:part part]))})
                      stack (fn [record] (mapv (fn [pl] (update (reference-layer record pl) :cells #(update-vals % (comp vec cover/live-rows)))) the-parts))
                      held (:held (reduce (fn [live record] (fence/move (opts record) asker live (stack record))) (fence/start (stack (first records))) (take-nth 7 records)))
                      at-end (:held (fence/move (opts (peek records)) asker {:observed (mapv (constantly fence/unseen) the-parts) :held [{} {}] :view {}} (stack (peek records))))
                      {:keys [state]} (played seed (through asker))
                      ids (fn [rows] (set (map :id rows)))]]
            (and (some? held)
                 (= (map (comp ids keys) at-end)
                    (map (fn [{:keys [given]}] (ids (mapcat val (:cells given)))) (:layers state)))))))

;; ------------------------------------------------- what a lane alone answers

(def acts-of-three
  (let [pl hand/part-a
        give (hand/act owner (:lane lane) :give pl {:stands-on [(:own lane)] :facts [(hand/given (hand/person 3) (:own lane) (hand/right pl true true true))]})
        lend (hand/act (hand/person 3) (:lane lane) :lend pl {:stands-on [(hand/item give 0)] :facts [(hand/lent her-agent (hand/item give 0) (hand/right pl true false false))]})]
    {:give give :lend lend
     :limit (hand/act owner (:lane lane) :limit pl {:stands-on [(:own lane)] :facts [(hand/limit 7)]})
     :hers (hand/act (hand/person 3) (:lane lane) :hers pl {:stands-on [(hand/item give 0)] :facts [(hand/row 1 :a "hers")]})
     ;; refused: the agent was lent no right to write; a stranger stands on
     ;; nothing of her own
     :agents (hand/act her-agent (:lane lane) :agents pl {:stands-on [(hand/item lend 0)] :facts [(hand/row 1 :a "x")]})
     :strangers (hand/act (hand/person 4) (:lane lane) :strangers pl {:stands-on [(hand/item give 0)] :facts [(hand/row 1 :a "x")]})}))

(defn- run [record acts] (hand/made-of record gate (map #(hand/stamped % {:base base-point}) (apply hand/her acts))))

(def of-three (delay (run start ((juxt :give :lend :limit :hers :agents :strangers) acts-of-three))))

(defn- asked [record question] (lanes/ask record `rules/editions (:lane lane) question))

(defn s40-the-refused
  "The receipt of a refused act is read by its sender, the owners and the
  person whose agent sent it; by nobody else, whatever a setting of the lane
  says; and it says no number of the line."
  []
  (let [{:keys [agents strangers hers]} acts-of-three
        ;; edition 1 takes this setting in a part
        setting (hand/act owner (:lane lane) :all-may-read hand/part-a
                          {:stands-on [(:own lane)] :facts [{:softland.store/setting {:name :who-may-read-acts :value :everyone}}]})
        readers (fn [record act] (set (filter #(:act (asked record {:ask :act :asker % :act-id (hand/id-of act)})) askers)))
        listed (fn [record asker & [more]] (set (map :act (:refused (asked record (merge {:ask :refused :asker asker :most 10} more))))))
        receipt (:act (asked @of-three {:ask :act :asker owner :act-id (hand/id-of strangers)}))]
    (every? true?
            (for [record [@of-three (run @of-three [setting])]]
              (and (= :taken (:verdict (val (last (sort-by key (get-in (run @of-three [setting]) [:line (:lane lane)]))))))
                   (= #{owner her-agent (hand/person 3)} (readers record agents))
                   (= #{owner (hand/person 4)} (readers record strangers))
                   ;; what came of a taken act, its sender reads by its id
                   (= #{(hand/person 3)} (readers record hers))
                   (= #{(hand/id-of agents) (hand/id-of strangers)} (listed record owner))
                   (= #{(hand/id-of agents)} (listed record owner {:of her-agent}) (listed record (hand/person 3) {:of her-agent}) (listed record her-agent))
                   (= #{(hand/id-of strangers)} (listed record (hand/person 4)))
                   (= #{} (listed record (hand/person 3)) (listed record (hand/person 3) {:of (hand/person 4)}) (listed record (hand/person 4) {:of her-agent})
                      (listed record :not-signed-in) (listed record :not-signed-in {:of her-agent}))
                   (= #{:act :verdict :word :place :judged-at :who} (set (keys receipt)))
                   (= #{:base :edition} (set (keys (:judged-at receipt)))))))))

(defn s40-by-pages []
  (let [many (for [i (range 7)] (hand/act (hand/person 4) (:lane lane) [:r i] hand/part-a {:stands-on [(:own lane)] :facts [(hand/row 1 :a i)]}))
        record (run @of-three many)
        all (fn [asker of] (loop [after nil out [] n 0]
                             (let [{:keys [refused next]} (asked record {:ask :refused :asker asker :of of :after after :most 3})]
                               (if (and next (< n 9)) (recur next (into out refused) (inc n)) (map :act (into out refused))))))]
    (and (= (concat [(hand/id-of (:strangers acts-of-three))] (map hand/id-of many)) (all (hand/person 4) nil) (all owner (hand/person 4)))
         (= (count (all owner nil)) 9)
         ;; a cursor that is not hers says nothing
         (= {:refused []} (asked record {:ask :refused :asker (hand/person 3) :of her-agent :after (hand/id-of (first many)) :most 3})))))

(defn s36-what-judged-her
  "A writer who may not see the part is told what judged her and no row and no
  count of it; nobody but the writer is told it."
  []
  (let [{:keys [strangers agents]} acts-of-three
        said (fn [asker act] (:judged-by (:act (asked @of-three {:ask :act :asker asker :act-id (hand/id-of act)}))))]
    (and (= 7 (:limits (said (hand/person 4) strangers)))
         (= #{:limits :rules :judged-at :base} (set (keys (said (hand/person 4) strangers))))
         (some? (said her-agent agents))
         (nil? (said owner strangers)) (nil? (said (hand/person 3) agents)))))

(defn s28-what-she-holds
  "She and the owners are told what she holds; its giver what she gave; another
  nothing; and what ended, or fell with what it hangs on, is not among it."
  []
  (let [{:keys [give lend]} acts-of-three
        g (hand/item give 0) l (hand/item lend 0)
        held (fn [record asker holder] (set (map :id (:held (asked record {:ask :held :asker asker :holder holder :most 10})))))
        ended (run @of-three [(hand/act owner (:lane lane) :end-it hand/part-a {:stands-on [(:own lane)] :ends [g]})])]
    (and (= #{g} (held @of-three (hand/person 3) (hand/person 3)) (held @of-three owner (hand/person 3)))
         (= #{l} (held @of-three her-agent her-agent) (held @of-three (hand/person 3) her-agent) (held @of-three owner her-agent))
         (= #{(:own lane)} (held @of-three owner owner))
         (= #{} (held @of-three (hand/person 4) (hand/person 3)) (held @of-three (hand/person 4) her-agent) (held @of-three :not-signed-in (hand/person 3)))
         (= #{} (held ended (hand/person 3) (hand/person 3)) (held ended her-agent her-agent) (held ended owner her-agent)))))

(defn s-everyone
  "What is given to anyone reaches one who has not signed in; what is given to
  anyone signed in does not, and an agent it does."
  []
  (let [given (fn [to] (run start [(hand/act owner (:lane lane) :all hand/part-a {:stands-on [(:own lane)] :facts [(hand/given to (:own lane) (hand/right hand/part-a true false false))]})]))
        see (fn [record] (:sees (asked record {:ask :sees :askers askers :part (second hand/part-a)})))]
    (and (= #{owner} (see start))
         (= (set askers) (see (given :anyone)))
         (= (disj (set askers) :not-signed-in) (see (given :anyone-signed-in))))))

(defn s29-one-exact-act
  "A permission on one exact act is no see of its part, and one narrowed to it
  is none either, whatever it is narrowed to after that."
  []
  (let [pl hand/part-a
        p3 (hand/person 3)
        exact {:covers [:exact (second pl) (apply str (repeat 64 "a"))] :see true :write true :give false}
        narrow (fn [pick of to] (hand/act owner (:lane lane) pick pl {:stands-on [(:own lane)] :facts [{:softland.store/narrowing {:of of :to to}}]}))
        g (hand/item (:give acts-of-three) 0)
        sees? (fn [& acts] (contains? (:sees (asked (run start (cons (:give acts-of-three) acts)) {:ask :sees :askers [p3] :part (second pl)})) p3))]
    (and (sees?) (sees? (narrow :n1 g (hand/right pl true false false)))
         (not (sees? (narrow :n1 g exact)))
         (not (sees? (narrow :n1 g exact) (narrow :n2 g (hand/right pl true false false)))))))

(defn s-too-many-is-said
  "Where more permissions stand in a run than a read looks at, and none that it
  looked at lets her see, it says so and does not say that she may not."
  []
  (let [pl hand/part-a
        ;; she is lent by one whose own right ends: each lend fell, and is still in the run
        lends (for [i (range 300)] (hand/act (hand/person 3) (:lane lane) [:l i] pl {:stands-on [(hand/item (:give acts-of-three) 0)]
                                                                                     :facts [(hand/lent her-agent (hand/item (:give acts-of-three) 0) (hand/right pl true false false))]}))
        record (run start (concat [(:give acts-of-three)] lends [(hand/act owner (:lane lane) :end-it pl {:stands-on [(:own lane)] :ends [(hand/item (:give acts-of-three) 0)]})]))
        sees (fn [askers] (select-keys (asked record {:ask :sees :askers askers :part (second pl)}) [:sees :too-many :ask-alone]))]
    (and (= {:sees #{} :too-many #{her-agent} :ask-alone #{}} (sees [her-agent]))
         ;; among others she is put off, and they are answered
         (= {:sees #{owner} :too-many #{} :ask-alone #{her-agent}} (sees [her-agent (hand/person 4) owner])))))

(defn s14-a-fold-that-throws
  "A fold of the index that throws refuses no act: the act is taken, the part
  is marked, and a read says that it is not whole."
  []
  (let [act (hand/write lane :w hand/part-a 1 :a "x")
        step (fn [record] (seam/step record gate (hand/stamped (first (hand/her act)) {:base base-point})))
        {:keys [record answer]} (with-redefs [rows/row (fn [& _] (throw (ex-info "a fault of the fold" {})))] (step start))
        read (once record (through owner))]
    (and (= [:judged :taken] answer)
         (some? (mem/entry record (:lane lane) [:started (hand/item act 0)]))
         (= {} (:places read)) (= [[(:lane lane) (second hand/part-a)]] (:not-whole read))
         (nil? (:not-whole (once (:record (step start)) (through owner)))))))

;; ------------------------------------------------------- the form of a query

(def ^:private l (:lane lane))
(def ^:private pa (second hand/part-a))
(def ^:private e1 (ffirst all-cells))

(def turned-away
  [[{} :no-asks] [7 :not-a-query] [{:asks [:place e1 :a] :asker owner :through [[l pa]] :lanes [l]} :part-not-known]
   [{:asks [:nearby e1] :asker owner :through [[l pa]]} :asks-no-word-known]
   [{:asks [:place e1] :asker owner :through [[l pa]]} :place-not-named]
   [{:asks [:place e1 :softland.store/depot] :asker owner :through [[l pa]]} :place-not-named]
   [{:asks [:place e1 :a] :through [[l pa]]} :no-one-asker]
   [{:asks [:place e1 :a] :asker owner :not-signed-in true :through [[l pa]]} :no-one-asker]
   [{:asks [:place e1 :a] :asker :anyone :through [[l pa]]} :asker-not-a-party]
   [{:asks [:place e1 :a] :asker owner :lane l} :through-not-named]
   [{:asks [:place e1 :a] :asker owner :through []} :through-not-named]
   [{:asks [:place e1 :a] :asker owner :through [l]} :through-not-a-list-of-layers]
   [{:asks [:place e1 :a] :asker owner :through [[l pa] [l pa 3]]} :layer-named-twice]
   [{:asks [:place e1 :a] :asker owner :through (repeat [l pa])} :too-many-layers]
   [{:asks [:held owner] :asker owner} :lane-not-named]
   [{:asks [:held owner] :asker owner :lane l :through [[l pa]]} :through-not-named]
   [{:asks [:range :last :first] :asker owner :through [[l pa]]} :range-ends-out-of-order]
   [{:asks [:range [e1 :b] [e1 :a]] :asker owner :through [[l pa]]} :range-ends-out-of-order]
   [{:asks [:entity (keyword (apply str (repeat 5000 "k")))] :asker owner :through [[l pa]]} :id-over-the-limit]
   [{:asks [:lane] :asker owner :lane l :most 0} :most-not-a-number]])

(defn s-the-query []
  (and (every? (fn [[thing word]]
                 (let [{:keys [ok refuse]} (query/check thing)]
                   (and (nil? ok) (contains? query/reasons refuse) (or (= :no-asks word) (= word refuse)))))
               turned-away)
       (every? #(:ok (query/check %))
               [{:asks [:place e1 :a] :asker owner :through [[l pa] [l (second hand/part-b) 4]]} {:asks [:range [e1 :a] [e1]] :not-signed-in true :through [[l pa]]}
                {:asks [:said pa] :asker owner :lane l} {:asks [:said pa [[e1 :a] 3]] :asker owner :lane l} {:asks [:refused] :asker owner :lane l}
                {:asks [:refused :any e1] :asker owner :lane l} {:asks [:act e1] :asker her-agent :lane l} {:asks [:lane] :not-signed-in true :lane l} {:asks [:held :anyone] :not-signed-in true :lane l}])
       ;; a thing that throws when it is read is turned away
       (= :not-a-query (:refuse (query/check (reify clojure.lang.IPersistentMap (valAt [_ _] (throw (ex-info "no" {}))) (valAt [_ _ _] (throw (ex-info "no" {})))))))
       ;; `:next` is a query's `:asks` again
       (let [record (peek (history 3 60))
             layers (fn [[from to]] (let [{:keys [rows next]} (lanes/ask record `rules/editions l {:ask :rows :asker owner :part pa :from from :to to :most 2 :chars 1000})]
                                      [[{:lane l :part pa :shown true :at 1 :cells (answer/cells-of-rows rows)}] next]))
             pages (loop [asks [:range :first :last] out [] n 0]
                     (let [q (:ok (query/check {:asks asks :asker owner :through [[l pa]]}))
                           [ls next] (layers (rows/ends-of (:asks q)))
                           {:keys [places next]} (answer/whole q ls next)]
                       (if (and next (< n 50)) (recur next (into out (keys places)) (inc n)) (into out (keys places)))))]
         (and (<= 3 (count pages)) (apply distinct? pages)
              (= (set pages) (set (keys (:places (once record (through owner :through [{:lane l :part pa :at nil}]))))))))))

(defn s-the-order-of-the-index
  "RH3's case (P1-2): keys of one entity, and entities, of which one's text
  begins with another's."
  []
  (let [ks [:user :user/a :user-1 :user1 :userA :user_ :usera]
        e (ffirst all-cells)
        rows (vec (concat (for [k ks] {:e e :k k :v (name k)}) (for [x ks] {:e x :k :a :v (name x)})))
        rec (hand/made-of start gate [(hand/stamped (first (hand/her (hand/act owner (:lane lane) :the-order hand/part-a {:stands-on [(:own lane)] :facts rows})))
                                                    {:base base-point})])
        read (fn [asks] (let [[from to] (rows/ends-of asks)]
                          (mapv (juxt :e :k) (:rows (lanes/ask rec `rules/editions (:lane lane)
                                                               {:ask :rows :asker owner :part (second hand/part-a) :from from :to to :most 100 :chars 100000})))))
        ;; a text before every other that begins with it
        in-order (vec (sort-by text/text ks))]
    (and (= [:user :user-1 :user/a :user1 :userA :user_ :usera] in-order)
         (= (vec (concat (for [k in-order] [e k]) (for [x in-order] [x :a]))) (read [:range :first :last]))
         (= (mapv #(vector e %) in-order) (read [:range [e :user] [e]]))
         (= [[e :user]] (read [:range [e] [e :user]]))
         (= [[e :user-1] [e :user/a] [e :user1] [e :userA]] (read [:range [e :user-1] [e :userA]]))
         (= [[:user :a] [:user-1 :a] [:user/a :a]] (read [:range [:user] [:user/a]]))
         (= [[:user :a]] (read [:entity :user]))
         (every? #(:ok (query/check {:asks % :asker owner :through [[(:lane lane) (second hand/part-a)]]}))
                 [[:range [e :user] [e :user/a]] [:range [e :user] [e :user-1]] [:range [:user] [:user/a]] [:range [:user] [:user-1]]])
         ;; a cell's text reads back as its place
         (every? #(= % (rows/place-of-cell (rows/cell-text %))) (concat (for [k ks] [e k]) (for [x ks] [x x]))))))

(defn s-the-words []
  (and (nil? (words/word :no-such-word nil))
       (= {:could-not :reach-the-store :threw "x"} (words/word :reach-the-store {:threw "x" :places {1 2} :could-not :nothing}))))

;; ------------------------------------------------------------------ the run

(def sentences
  [["9. What a lane answers of a part is what all acts ever taken say, now and at any past point, by pages of any size; and to one who may not see it, that and nothing else." s-as-the-reference
    #(with-redefs [cover/live-rows (fn [cell] (vec cell))] (s-as-the-reference))]
   ["9. One who may not see a part is given no row and no count of it: her answer is the same before and after an act writes there." s-nothing-of-what-is-not-hers
    #(with-redefs [sight/edition-1 nil rules/sight (fn [_] (assoc sight/edition-1 :sees (constantly :yes)))] (s-nothing-of-what-is-not-hers))]
   ["9. A read through layers is the cover of those that she may see, and stops at the first that she may not see, or goes past it when she asks; it says where." s-through-the-layers
    #(with-redefs [answer/reached (fn [_ layers] (filterv :shown layers))] (s-through-the-layers))]
   ["38, 39. A value, a hide and an inherit are shown as what they are; rows beside each other are a conflict, the newest shown; a text that is no value throws nothing." s-the-states-and-a-conflict
    #(with-redefs [cover/defaults (assoc cover/defaults :newest first)] (s-the-states-and-a-conflict))]
   ["10. Under any order of pushes and checks, a row is given only where, at some moment since it was written, she had the right; and at rest she has been told what a read asked once gives." s-the-fence
    #(with-redefs [live/may-be-given? (fn [layer _] (live/sees? layer))] (s-the-fence))]
   ["10. At rest each layer of a live read holds what the algebra of the fence comes to." s-the-same-as-the-algebra
    #(with-redefs [live/checked (fn [layer a] (assoc layer :checked a :asked? false))] (s-the-same-as-the-algebra))]
   ["40. A refused act is read by its sender, the lane's owners and the person whose agent sent it, and no setting of the lane widens that." s40-the-refused
    #(with-redefs [cover/read-refused (fn [_ _ r] (dissoc r :lane))] (s40-the-refused))]
   ["40. The refused acts come by pages in the order of the line, and no page tells a number of it." s40-by-pages
    #(with-redefs [seam/refused-key (fn [n] (str n))] (s40-by-pages))]
   ["36. A writer is told what judged her, seeing or not, and nobody else is." s36-what-judged-her
    #(with-redefs [cover/told-to-writer (constantly nil)] (s36-what-judged-her))]
   ["28. What a party holds is told to her, to who gave it and to the owners, and is what stands." s28-what-she-holds
    #(with-redefs [softland.store.gate.stands/sees-item? (constantly true)] (s28-what-she-holds))]
   ["24. What is given to anyone reaches one who has not signed in; what is given to anyone signed in reaches only those who have." s-everyone
    #(with-redefs [sight/line-for (fn [have _] (softland.store.gate.join/view have))] (s-everyone))]
   ["29. A permission narrowed to one exact act no longer shows its part, whatever it is narrowed to after that." s29-one-exact-act
    #(with-redefs [seam/b-right (let [f @#'seam/b-right] (fn [r] (dissoc (f r) :exact)))] (s29-one-exact-act))]
   ["A read that stops at its bound on permissions says so, and does not say that she may not see; and one asker's many permissions do not make another's check dear." s-too-many-is-said
    #(with-redefs [sight/permissions-read 400] (with-redefs [seam/ceilings (assoc seam/ceilings :run-entries 1000)] (s-too-many-is-said)))]
   ["14. A fold of the index that throws refuses no act; the part is marked, and a read says so." s14-a-fold-that-throws
    #(with-redefs [seam/stale-index (constantly [])] (s14-a-fold-that-throws))
    ;; it breaks a fold for the whole process while it runs (H4m)
    :alone]
   ["A query that is none is turned away with its word and never throws; and an answer's `:next` goes on to the end, no place twice." s-the-query
    #(with-redefs [answer/goes-on (fn [[_ a b] _] [:range a b])] (s-the-query))]
   ["A range of a part gives every place between its ends and no other, in the order of places, where an id stands before every other whose text begins with its own (RH3 P1-2, H4m)." s-the-order-of-the-index
    #(with-redefs [rows/cell-text (fn [[e k]] (text/text [e k]))] (s-the-order-of-the-index))]
   ["A word that is not declared is not made, and none carries a part of an answer." s-the-words
    #(with-redefs [words/carried (assoc words/carried :places "")] (s-the-words))]])

(defn -main [& _]
  (let [run (fn [[text ok?]] (try [text (boolean (ok?)) nil] (catch Throwable t [text false t])))
        ;; a sentence `:alone` alters what the others stand on while it runs: it
        ;; runs after them, by itself
        together (doall (pmap #(when-not (= :alone (get % 3)) (run %)) sentences))
        results (mapv (fn [sentence got] (or got (run sentence))) sentences together)
        ;; the breaks one by one: each alters what the others stand on
        reds (doall (for [[_ _ red] sentences] (try (boolean (red)) (catch Throwable t (.getName (class t))))))
        ok (every? true? (mapv (fn [[text pass t] broken]
                                 (println (if pass "PASSED" "FAILED") text)
                                 (when t (println "   threw:" (.getName (class t)) (ex-message t)) (.printStackTrace ^Throwable t))
                                 ;; a break that only throws has shown nothing of the sentence
                                 (println "   shown red:" (case broken false "FAILED with its rule broken" true "NO, it still passes with its rule broken" (str "NO, it threw " broken)))
                                 (and pass (false? broken)))
                               results reds))]
    (println (if ok "all sentences passed, each shown red" "NOT all sentences passed and shown red"))
    (shutdown-agents)
    (System/exit (if ok 0 1))))

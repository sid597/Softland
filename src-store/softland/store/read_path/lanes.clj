(ns softland.store.read-path.lanes
  "What a lane's task answers a reader. One question is answered in one turn
  on the task, so who may see and what she is given are read at one point of
  the line, and an act is in the answer whole or not at all. Pure code: the
  module's query `ask-a-lane` (`softland.store.module.lane-reads`) makes the
  reads of it against a gate's tables, `ask` against the record in memory.

  A question names a part by its id and an asker, a party or
  `:not-signed-in`:

    {:ask :sees :askers [asker] :part p :fits [from to most]}
        -> {:point n :at n :stale bool :sees #{asker} :too-many #{asker}
            :ask-alone #{asker} :fits bool}
    {:ask :rows :asker a :part p :cell text | :from text :to text :at n :most n
     :chars n}
        -> {:sees word}, and to one who may see {:point :at :stale :rows :next}
    {:ask :said :asker a :part p :from text :most n :chars n}    the same, of
        every row the part ever had
    {:ask :held :asker a :holder h :most n}                 -> {:held :more}
    {:ask :act :asker a :act-id id}                         -> {:act receipt}
    {:ask :refused :asker a :of party :after id :most n}    -> {:refused :next}
    {:ask :lane}                                 -> {:made :closed :owners}

  Who may see is the rules edition's to say (`softland.store.gate.sight`); it
  is asked first, and nothing of a part is read for one who may not see it.
  `:point` is the part's rights point and a position of the line. It is the
  read path's own, for the fence of a live read, and no caller gets it; what
  `:sees` says of the part is for those in the set alone.

  An answer is worked out as a fold of the seam is: the code below reads by
  asking `rd`, the reads it misses are made, and it is run again. So it may
  read nothing but through `rd`."
  (:require [clojure.set :as set]
            [softland.store.gate.rules :as rules]
            [softland.store.gate.seam :as seam]
            [softland.store.read-path.cover :as cover]
            [softland.store.record.in-memory :as mem]
            [softland.store.record.keys :as keys]
            [softland.store.record.rows :as rows]))

(def texts-of-one-answer
  "How many characters of values one answer holds that its rows do not hold
  themselves, and that a live read may begin with in all. A row whose value
  no longer fits says `:apart` and its length: it is given whole to a read of
  its own place."
  16777216)

(def a-step
  "How many rows one read takes. A read cannot say beforehand how long their
  texts are, so it is so many at a time, up to the characters of an answer.
  Also the most rows of an answer whose values all stand apart, as those of a
  past point do: each costs a read of its item."
  128)

(def ^:private most-rounds
  "A question that wants more rounds of reads than this is ended. The longest
  walks up 32 lends, or counts 32 pages."
  200)

(def ^:private most-reads
  "Or more reads in all: as many as one act may cost a gate, whose task this
  is."
  (:reads seam/ceilings))

;; --------------------------------------------------------- pages of the index

(defn- page
  "The first `n` entries from `from` on and before `to`. The read itself knows
  no end."
  [rd k from to n]
  (filterv (fn [[at _]] (neg? (compare at to))) (rd [:index-from k from to n])))

(defn- page-back [rd k from to n]
  (filterv (fn [[at _]] (not (neg? (compare at from)))) (rd [:index-back k from to n])))

(defn- cell-of [[at _]] (rows/cell-of-key at))

(defn- page-of-cells
  "The rows of whole cells, from the first on: as many as `most` and `chars`
  hold. `{:entries :next}`, `:next` the cell to go on from; or `{:alone cell}`
  when the first cell by itself is over."
  [rd k from to most chars]
  (loop [from from got [] left (long chars)]
    (let [n (min (long a-step) (- (inc (long most)) (count got)))
          some (page rd k from to n)
          got (into got some)
          left (- left (long (reduce (fn [c [_ row]] (+ (long c) (count (:text row)))) 0 some)))]
      (cond (< (count some) n) {:entries got}
            (and (<= (count got) (long most)) (not (neg? left))) (recur (str (first (peek got)) " ") got left)
            :else (let [last-cell (cell-of (peek got)) whole (filterv #(not= last-cell (cell-of %)) got)]
                    (if (seq whole) {:entries whole :next last-cell} {:alone last-cell}))))))

(defn- cell-after "The first cell after one, before `to`." [rd k cell to]
  (some-> (first (page rd k (rows/after-the-cell cell) to 1)) cell-of))

(defn- cell-now [rd part cell]
  (let [[from to] (rows/ends-of-a-cell cell)] (map second (page rd [:live part] from to rows/rows-of-a-cell))))

(defn- cell-as-of
  "The live rows of one cell when its part had come to `at`, the oldest first."
  [rd part cell at]
  (->> (page-back rd [:ever part] (str cell " ") (rows/at-or-before cell at) (inc (long rows/rows-of-a-cell)))
       (map second) reverse cover/live-rows (take-last rows/rows-of-a-cell)))

(defn- rows-of-a-page
  "The live rows of a range, now or when its part had come to `at`: `{:rows
  :next}`."
  [rd part from to most chars at]
  (let [k [(if at :ever :live) part]
        {:keys [entries next alone]} (page-of-cells rd k from to most chars)]
    (cond alone {:rows (if at (cell-as-of rd part alone at) (cell-now rd part alone)) :next (cell-after rd k alone to)}
          at {:rows (mapcat (fn [its] (take-last rows/rows-of-a-cell (cover/live-rows (filter #(<= (long (:at %)) (long at)) (map second its)))))
                            (partition-by cell-of entries))
              :next next}
          :else {:rows (map second entries) :next next})))

(defn- with-texts
  "The rows with the texts that are not in them, as far as `chars` holds them,
  in the order in which they are given here."
  [rd given chars]
  (let [fit (first (reduce (fn [[ids left] {:keys [id apart]}]
                             (if (and apart (<= (long apart) (long left))) [(conj ids id) (- (long left) (long apart))] [ids left]))
                           [#{} chars] given))]
    (mapv (fn [{:keys [id] :as row}]
            (if-let [s (when (fit id) (rows/text-of-item (rd [:entry [:started id]])))] (rows/with-text row s) row))
          given)))

;; ------------------------------------------------------------- the questions

(defn- rights-point [rd part]
  (max (long (or (rd [:entry [:rights-point [:part part]]]) -1)) (long (or (rd [:entry [:rights-point :owners]]) -1))))

(defn- come-to [rd part] (or (rd [:entry [:count [:part part]]]) 0))

(defn- stale? [rd part] (boolean (seq (page rd [:stale part] "" "~" 1))))

(defn- fits?
  "Whether a range holds no more rows and no more text than a live read may
  begin with."
  [rd part [from to most]]
  (let [{:keys [next alone]} (page-of-cells rd [:live part] from to most texts-of-one-answer)] (not (or next alone))))

(defn- sees-answer
  "One asker is looked at as far as a read goes; of several, who needs more
  than the first look is to be asked by herself, under `:ask-alone`."
  [{:keys [sight rd]} {:keys [part askers fits]}]
  (let [by (group-by #((:sees sight) rd part % (when (next askers) :a-first-look)) askers)]
    (cond-> {:point (rights-point rd part) :at (come-to rd part) :stale (stale? rd part)
             :sees (set (:yes by)) :too-many (set (:too-many-permissions by))
             :ask-alone (set (:look-further by))}
      (and fits (seq (:yes by))) (assoc :fits (fits? rd part fits)))))

(defn- for-one-who-sees [{:keys [sight rd]} {:keys [part asker]} answer]
  (let [word ((:sees sight) rd part asker)]
    (if (or (not= :yes word) (rd :waits?))
      {:sees word}
      (merge {:sees :yes :point (rights-point rd part) :at (come-to rd part) :stale (stale? rd part)}
             (answer)))))

(defn- rows-answer [{:keys [rd] :as in} {:keys [part cell from to at most chars] :as question}]
  (for-one-who-sees
   in question
   (fn []
     (let [chars (min (long chars) (long texts-of-one-answer))
           {:keys [rows next]}
           (if cell
             {:rows (if at (cell-as-of rd part cell at) (cell-now rd part cell))}
             (rows-of-a-page rd part from to (if at (min (long most) (long a-step)) most) chars at))
           left (- chars (long (transduce (map #(count (:text %))) + rows)))
           ;; the newest of a place first, so that the one shown has its value
           given (if cell (reverse rows) rows)]
       (cond-> {:rows (vec (sort-by :at (with-texts rd given left)))}
         next (assoc :next next)
         ;; a past point that the part has not come to is now
         at (assoc :at (min (long at) (long (come-to rd part)))))))))

(defn- said-answer [{:keys [rd] :as in} {:keys [part from most chars] :as question}]
  (for-one-who-sees
   in question
   (fn []
     (let [most (min (long most) (long a-step))
           got (page rd [:ever part] from (second rows/whole-part) (inc most))]
       (cond-> {:rows (with-texts rd (map second (take most got)) (min (long chars) (long texts-of-one-answer)))}
         (< most (count got)) (assoc :next (let [row (second (nth got most))] [[(:e row) (:k row)] (:at row)])))))))

(defn- person-of
  "The person whose agent a party is, by the base's record as this task holds
  it now (laws 40, 60)."
  [rd party]
  (ffirst (rd [:copy [:agent party] Long/MAX_VALUE])))

(defn- receipt-of [{:keys [lane]} act-id held row]
  (let [refused? (not= :taken (:verdict held))]
    (cond-> {:lane lane :act act-id :who (:who row) :verdict (if refused? :refused :accepted) :place (:place held) :judged-at (:point held)}
      refused? (assoc :word (second (:verdict held))))))

(defn- receipt-for
  "The receipt of a refused act, to whoever may read it; nil to anyone else."
  [{:keys [sight rd]} asker receipt]
  (cover/read-refused {:owner? (fn [reader _] ((:owner? sight) rd reader)) :agent-of #(person-of rd %)} asker receipt))

(defn- act-answer
  "What came of an act. Its sender reads that of every act of hers, and what
  judged it (law 36); of one that was refused the lane's owners and the
  person of an agent read the receipt too (law 40). To anyone else it is as
  an act that is not there."
  [{:keys [sight rd lane] :as in} {:keys [asker act-id]}]
  (let [held (rd [:held act-id])
        row (when held (rd [:row (:position held)]))
        receipt (when row (receipt-of in act-id held row))
        hers? (and receipt (= asker (:who receipt)))
        given (cond (nil? receipt) nil
                    (= :refused (:verdict receipt)) (receipt-for in asker receipt)
                    hers? (dissoc receipt :lane :word))
        [word part] (:place receipt)]
    (if (nil? given)
      {}
      {:act (cond-> given
              (and hers? (= :part word))
              (assoc :judged-by (cover/told-to-writer {:may-see? (fn [reader _ part] (= :yes ((:sees sight) rd part reader)))}
                                                      asker
                                                      {:lane lane :part part :limits ((:limit sight) rd part) :rules []
                                                       :base {:cap (rd [:copy [:cap] Long/MAX_VALUE]) :global-rules []}}
                                                      (:judged-at receipt))))})))

(defn- refused-answer
  "The refused acts that the asker may read, in the order of the line: her
  own; one agent's, as its person; as an owner any party's, or all. It goes on
  after an act of the list, by its id, so that no number of the line is told."
  [{:keys [sight rd] :as in} {:keys [asker of after most]}]
  (let [owner? ((:owner? sight) rd asker)
        of (or of (when-not owner? asker))
        held (when after (rd [:held after]))
        before (when held (rd [:row (:position held)]))
        known? (or (nil? after)
                   (and before (not= :taken (:verdict held)) (or (nil? of) (= of (:who before)))
                        (some? (receipt-for in asker (receipt-of in after held before)))))]
    (if-not (and known? (or owner? (= of asker) (= asker (person-of rd of))))
      {:refused []}
      (let [got (page rd (if of [:refused of] [:refused]) (seam/refused-key (if held (inc (long (:position held))) 0)) "~" (inc (long most)))
            ids (map second (take most got))]
        (cond-> {:refused (vec (keep (fn [id]
                                       (when-let [held (rd [:held id])]
                                         (when-let [row (rd [:row (:position held)])] (receipt-for in asker (receipt-of in id held row)))))
                                     ids))}
          (< (long most) (count got)) (assoc :next (last ids)))))))

(defn- lane-answer
  "Whether the lane is made and closed, and its owner state: they stand on the
  fixed path, where the machine shows all but a hand to anyone
  (`seesItem`)."
  [{:keys [rd]} _]
  (let [id (rd [:entry [:owners]]) open (rd [:entry [:open]])
        state (when id (second (second (:payload (rd [:entry [:started id]])))))]
    (cond-> {:made (some? id)}
      state (assoc :closed (boolean (and open (rd [:entry [:ended open]])))
                   :owners (-> (select-keys state [:T :timer :signatures]) (assoc :state id :seats (mapv #(set/rename-keys % {:id :ownership}) (:seats state))))))))

(def ^:private answers
  {:sees sees-answer :rows rows-answer :said said-answer :act act-answer :refused refused-answer :lane lane-answer
   :held (fn [{:keys [sight rd]} {:keys [holder asker most]}] ((:held sight) rd holder asker most))})

;; ------------------------------------------------------- one question, in rounds

(defn- reader
  "`rd` against what is at hand, and the reads that it was asked for and that
  nobody has made yet."
  [have]
  (let [missing (volatile! [])]
    [(fn [rd]
       (if (= :waits? rd)
         (boolean (seq @missing))
         (let [v (get have rd ::not-read)]
           (if (identical? ::not-read v) (do (vswap! missing conj rd) nil) v))))
     missing]))

(defn- looked-at
  "A throw is an answer: it comes of what the lane holds, and a second asking
  would meet it again."
  [{:keys [sight lane question have rounds] :as state}]
  (try
    (let [[rd missing] (reader have)
          answer ((get answers (:ask question)) {:sight sight :rd rd :lane lane} question)
          wanted (vec (distinct @missing))]
      (cond (empty? wanted) (assoc state :wanted [] :answer answer)
            (or (<= (long most-rounds) (long rounds)) (< (long most-reads) (+ (count have) (count wanted))))
            (assoc state :wanted [] :answer {:threw "more reads than a question may take"})
            :else (assoc state :wanted wanted)))
    (catch Exception e (assoc state :wanted [] :answer {:threw (.getName (class e)) :said (ex-message e)}))))

(defn begin
  "A question of a lane. `rules` names the table of editions."
  [rules lane question]
  (looked-at {:sight (rules/sight rules) :lane lane :question question :have {} :rounds 0}))

(defn addresses "Where the reads wanted now are; none when it is answered." [{:keys [lane wanted]}]
  (mapv #(keys/address-of-a-question lane %) wanted))

(defn resume "The state after the reads it wanted, `got` being what each gave." [{:keys [wanted] :as state} got]
  (looked-at (-> state (update :have into (map vector wanted got)) (update :rounds inc))))

(defn answer [state] (:answer state))

;; ------------------------------------------------------- against the memory

(defn- read-one [record lane [shape k & args :as rd]]
  (case shape
    :index-from (let [[from to n] args] (mem/index-from record lane k from to n))
    :index-back (let [[from to n] args] (mem/index-back record lane k from to n))
    :row (get-in record [:line lane k])
    (seam/read-one record lane rd)))

(defn ask "The answer of the record in memory." [record rules lane question]
  (loop [state (begin rules lane question)]
    (if (empty? (:wanted state)) (answer state) (recur (resume state (mapv #(read-one record lane %) (:wanted state)))))))

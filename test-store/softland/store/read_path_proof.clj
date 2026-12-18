(ns softland.store.read-path-proof
  "The read path (`softland.store.read-path`) on Rama's in-process cluster,
  over the module `Store`, with acts sent through the door. It requires Rama.
  Sentences 9 and 10 of `R4/builds/H.md` first, then what the calls and the
  pushes are to hold. Each is run as built and then with its rule broken, and
  must fail there.

    flock <the cluster's lock> clojure -M:store-module -m softland.store.read-path-proof

  What a lane answers is held to the same question asked of the record in
  memory that the pure step makes of the depots' things; that the record in
  memory answers right is the pure proof's
  (`softland.store.read-path-pure-proof`)."
  (:require [com.rpl.rama.test :as rtest]
            [softland.store.cluster-hand :as cluster :refer [say until with-vars]]
            [softland.store.door :as door]
            [softland.store.gate.rules :as rules]
            [softland.store.gate.sight :as sight]
            [softland.store.hand :as hand]
            [softland.store.module :as module]
            [softland.store.read-path :as read-path]
            [softland.store.read-path.lanes :as lanes]
            [softland.store.read-path.live :as live]
            [softland.store.record.in-memory :as mem])
  (:import [com.rpl.rama.diffs UngracefulTerminationDiff]
           [java.util.concurrent CompletableFuture]))

(def ^:private results (atom []))

(defn- check! [sentence ok? red-ok?]
  (swap! results conj (and (true? (boolean ok?)) (not red-ok?)))
  (say (if ok? "PASSED" "FAILED") sentence)
  (say "   shown red:" (if red-ok? "NO, it still passes with its rule broken" "FAILED with its rule broken")))

(defn- noted [& xs] (apply say (str "    " (cluster/at-second) " s:") xs))

(def ^:private A hand/part-a)
(def ^:private B hand/part-b)
(def ^:private pa (second A))
(def ^:private pb (second B))
(def ^:private see-only (hand/right A true false false))
(defn- p [n] (hand/person n))
(defn- agent-of [n] (:agent (hand/agent-of n)))

;; --------------------------------------------------------------- the sends

(defn- answer-of [d [act signed-in]]
  (let [sent (door/send-act d act signed-in)]
    (if (:could-not sent)
      sent
      (or (until 30000 #(let [a (door/answer-of d (:lane act) (hand/id-of act) (:digest sent) 1000)] (when (and (:answer a) (not= :nothing-yet (:answer a))) a)))
          {:could-not :no-answer}))))

(defn- taken!
  "Sends one after the other and holds that each is taken."
  [d & acts]
  (doseq [act acts :let [a (answer-of d (hand/sent act hand/way))]]
    (when-not (= :accepted (:answer a)) (throw (ex-info "an act of the proof was not taken" {:answer a :act (dissoc act :signature)})))))

(defn- gives [{:keys [lane who own]} pick to right] (hand/act who lane pick [:part (second (:covers right))] {:stands-on [own] :facts [(hand/given to own right)]}))
(defn- ends [{:keys [lane who own]} pick place id] (hand/act who lane pick place {:stands-on [own] :ends [id]}))

(defn- whole-part [asker {:keys [lane]} & [more]] (merge {:asks [:range :first :last] :asker asker :through [[lane pa]]} more))

;; -------------------------------------------------- the same from the memory

(defn- from-memory
  "What the read path gives when each question is answered by the record in
  memory. `with-vars` alters the var for every thread, so nothing else may
  read meanwhile."
  [rp {:keys [base lanes]} queries]
  (with-vars [#'read-path/asking (fn [_ lane question _]
                                   (CompletableFuture/completedFuture (lanes/ask (if (= hand/base lane) base lanes) rules/editions-name lane question)))]
    (mapv #(read-path/read-once rp %) queries)))

(defn- records-of [m]
  (let [base-things (apply concat (cluster/depot-things m "*microbatch-depot"))
        base (hand/made-of (rules/gate rules/editions-name true) base-things)]
    {:base base
     :lanes (hand/made-of (assoc mem/empty-record :copy (:copy base)) (rules/gate rules/editions-name false) (apply concat (cluster/depot-things m "*streaming-depot")))}))

;; --------------------------------------------------------- sentence 9's lanes

(def ^:private l1 (hand/lane 2 :reads-one))
(def ^:private l2 (hand/lane 3 :reads-two))

(def ^:private base-rows
  (for [i (range 4)]
    (hand/by-base-owner (hand/act hand/first-owner hand/base [:base-row i] A {:stands-on [hand/base-own] :facts [(hand/row (mod i 2) :title (str "base " i))]}))))
(def ^:private base-give
  (hand/by-base-owner (hand/act hand/first-owner hand/base :base-give A {:stands-on [hand/base-own] :facts [(hand/given :anyone-signed-in hand/base-own see-only)]})))

(defn- every-query
  "The queries of sentence 9: every word, by askers who may see all, some or
  none of it, through one layer and several, now and at past points."
  []
  (let [asks-as (fn [who] (if (= :not-signed-in who) {:not-signed-in true} {:asker who}))
        layers [[[(:lane l1) pa]] [[(:lane l1) pb] [(:lane l1) pa]] [[(:lane l1) pa 5] [(:lane l2) pa]] [[(:lane l2) pb] [(:lane l1) pa] [hand/base pa 2]] [[hand/base pa] [(:lane l2) pa]]]
        e (hand/uuid-of [:entity 1])]
    (vec
     (for [who [(p 1) (p 2) (p 3) (p 4) (p 5) (agent-of 2) (agent-of 3) :not-signed-in]
           more (concat
                 (for [through layers past? [true false] asks [[:place e :title] [:place (hand/uuid-of [:entity 7]) :by-q] [:entity e] [:range :first :last]]]
                   {:asks asks :through through :past-what-is-not-shown past?})
                 [{:asks [:range :first :last] :through (first layers) :most 2}]
                 (for [lane [(:lane l1) (:lane l2) hand/base]
                       asks (concat [[:lane] [:said pa] [:said pb] [:refused] [:held who] [:held (p 3)] [:held (agent-of 2)] [:held :anyone-signed-in]]
                                    (when (not= :not-signed-in who) [[:refused who]])
                                    (for [i [2 3 6]] [:act (hand/id-of (hand/traffic l1 i))]))
                       :when (not (some #{:not-signed-in} asks))]
                   {:asks asks :lane lane}))]
       (merge more (asks-as who))))))

(defn- rows-or-counts
  "Whatever of an answer tells of a part's rows."
  [x]
  (some #(get x %) [:at :places :rows :next :not-whole]))

(defn- strangers-answers
  "What one who may not see part a is given, by every word that could tell of
  it."
  [rp]
  (mapv #(read-path/read-once rp %)
        (for [who [{:asker (p 6)} {:not-signed-in true}]
              more [{:asks [:range :first :last] :through [[(:lane l1) pa]]}
                    {:asks [:range :first :last] :through [[(:lane l1) pa 3]]}
                    {:asks [:place (hand/uuid-of [:entity 1]) :title] :through [[(:lane l1) pa]]}
                    {:asks [:range :first :last] :through [[(:lane l1) pa] [hand/base pa]]}
                    {:asks [:said pa] :lane (:lane l1)}]]
          (merge more who))))

(defn- nothing-told?
  "None of the stranger's answers tells of a row or a count, and one through
  a part that she may see beneath it stops above it."
  [answers]
  (every? (fn [a] (and (seq (:left-out a)) (empty? (rows-or-counts (into {} (remove (fn [[k v]] (and (coll? v) (empty? v))) a))))
                       (or (nil? (:place a)) (= {:holds :no-fact-given} (:place a)))))
          answers))

;; -------------------------------------------------------- sentence 10's races

(defn- heard-of
  "A live read whose function keeps what it was told: `[handle-or-word atom]`."
  [rp query]
  (let [told (atom []) got (read-path/read-live rp query #(swap! told conj %))]
    [got told]))

(defn- rows-told
  "Every row that a reader was ever told, by its id."
  [told]
  (into #{} (mapcat (fn [{:keys [anew changed]}] (mapcat (fn [x] (cons (:fact x) (map :fact (:conflict x)))) (concat (vals (:places anew)) (vals changed))))) told))

(defn- act-of-owners
  "An act of the lane's maker that takes the voices of `owners`, each `[person
  ownership]`, under an owner state: those voices, then the act."
  [{:keys [who lane]} pick facts state owners ends]
  (let [bare (hand/act who lane pick [:fixed-path] {:ends ends})
        a (assoc bare :facts (facts bare))
        voices (mapv (fn [[party own]] (hand/voice party [:voice pick party] a own state)) owners)]
    (conj voices (apply hand/stands a state (map #(hand/item % 0) voices)))))

(defn- race!
  "A write by the owner and an end of the reader's right, sent at once, while
  the reader reads live and asks again and again. Her right ends in one of five
  ways. `:given-after` is the rows that she was told though the gate took the
  write after the end."
  [d d2 rp by-position name i]
  (let [l (hand/lane 2 [name i]) kind (mod i 5)
        to-3 (gives l :g (if (= 3 kind) :anyone-signed-in (p 3)) (hand/right A true false (not= 3 kind)))
        g (hand/item to-3 0)
        lend (hand/act (p 3) (:lane l) :lend A {:stands-on [g] :facts [(hand/lent (agent-of 3) g see-only)]})
        ;; the second owner, who sees as an owner, and the act that drops her
        seat (act-of-owners l :seat (fn [a] [{:softland.store/ownership {:person (p 3)}} (hand/owner-state [[(:own l) (:who l) 1] [(hand/item a 0) (p 3) 1]] 2)]) (:state l) [[(:who l) (:own l)]] [])
        her-seat (hand/item (peek seat) 0)
        dropped (act-of-owners l :drop (fn [_] [(hand/owner-state [[(:own l) (:who l) 1]] 1)]) (hand/item (peek seat) 1) [[(:who l) (:own l)] [(p 3) her-seat]] [her-seat])
        ;; her own right; that of an agent, whose person's ends; one narrowed; what everyone holds; an ownership
        reader (if (= 1 kind) (agent-of 3) (p 3))
        end-acts (case (int kind)
                   2 [(hand/act (:who l) (:lane l) :end A {:stands-on [(:own l)] :facts [{:softland.store/narrowing {:of g :to (hand/right A false false false)}}]})]
                   4 dropped
                   [(ends l :end A g)])
        end (peek end-acts)
        before (hand/write l :before A 1 :t "before")
        writes (for [n (range 3)] (hand/write l [:during n] A (+ 2 n) :t "during"))
        _ (apply taken! d (concat [(:make l)] (if (= 4 kind) seat [to-3]) (when (= 1 kind) [lend]) [before]))
        [got told] (heard-of rp (whole-part reader l))
        asking? (atom true)
        asked (future (loop [out #{}] (if @asking?
                                        (recur (into out (map :fact) (vals (:places (read-path/read-once rp (whole-part reader l))))))
                                        out)))
        ended (future (Thread/sleep (long (rem (* 7 i) 12))) (apply taken! d2 end-acts))]
    (apply taken! d writes)
    @ended
    (let [after (hand/write l :after A 9 :t "after")]
      (taken! d after)
      (let [rest? (until 20000 #(= :not-shown (get-in (last (keep :anew @told)) [:left-out 0 :why])))
            _ (reset! asking? false)
            at (by-position (:lane l) (map hand/id-of (concat writes [end after])))
            end-at (at (hand/id-of end))
            late (set (for [w (concat writes [after]) :when (< end-at (at (hand/id-of w)))] (hand/item w 0)))
            all (into (rows-told @told) @asked)]
        (when (:leave-with got) (read-path/leave rp (:leave-with got)))
        {:rest? (and rest? (contains? (rows-told @told) (hand/item before 0)))
         :late (count late) :early (- 4 (count late)) :given-after (count (filter late all))}))))

(defn- races! [d d2 rp by-position name n]
  (vec (mapcat (fn [some] (doall (pmap #(race! d d2 rp by-position name %) some))) (partition-all 8 (range n)))))

(def ^:private callback-as-built @#'read-path/on-callback)

(defn- rights-late
  "The pushes on the rights held back, so that the rows come before the news
  that a right ended: the order in which a read with no fence gives too much."
  [rp source said new diff]
  (when (= :rights (first source)) (Thread/sleep 25))
  (callback-as-built rp source said new diff))

(defn- none-given? [races] (every? #(and (:rest? %) (zero? (:given-after %))) races))

;; ------------------------------------------------------------ the live reads

(defn- played
  "The last whole answer with every change since put into it."
  [told]
  (reduce (fn [now {:keys [anew changed]}]
            (cond anew anew
                  changed (update now :places (fn [places] (reduce (fn [m [place x]] (if (= :no-fact-given (:holds x)) (dissoc m place) (assoc m place x))) places changed)))
                  :else now))
          nil told))

(defn- same-as-once? [rp query told patience]
  (until patience #(= (dissoc (read-path/read-once rp query) :at) (dissoc (played @told) :at))))

(defn- prove! [ipc]
  (let [m (cluster/launch! ipc module/Store {:tasks 8 :threads 4 :workers 2})
        d (cluster/open-door m) d2 (cluster/open-door m)
        _ (doseq [s (concat hand/first-acts (hand/her (hand/came-in 2) (hand/came-in 3) (hand/came-in 4) (hand/came-in 5) (hand/came-in 6)
                                                      (:record (hand/agent-of 2)) (:record (hand/agent-of 3))))]
            (when-not (= :accepted (:answer (answer-of d s))) (throw (ex-info "a first act was not taken" {}))))
        point-there? (fn [] (until 20000 #(every? (fn [task] (= (count (cluster/table-on m "$$copy" :copy task)) (count (cluster/table-on m "$$copy" :copy 0)))) (range 8))))
        _ (point-there?)
        rp (read-path/open ipc (:name m))
        held (atom {})
        by-position (fn [lane ids]
                      (let [ids-table (cluster/table-on m "$$streaming-ids" :ids (cluster/task-of 8 lane))]
                        (into {} (for [id ids] [id (:position (get ids-table (str lane " " id)))]))))]
    (noted "the first acts are in, on 8 tasks")

    ;; ---------------------------------------------------------------- 9
    (doseq [a (concat [(:make l1) (:make l2)] (for [i (range 60)] (hand/traffic l1 i)) (for [i (range 30)] (hand/traffic l2 i))
                      [(hand/write l1 :b1 B 1 :title "in b") (hand/write l1 :b2 B 2 :title {:deep [1 2.5M "x"]})
                       (hand/write l1 :big A 1 :long (apply str (repeat 100000 "x")))
                       (gives l1 :all-b :anyone (hand/right B true false false))])]
      (answer-of d (hand/sent a hand/way)))
    (apply taken! d (concat base-rows [base-give]))
    (let [queries (every-query)
          got (mapv #(read-path/read-once rp %) queries)
          records (records-of m)
          want (from-memory rp records queries)
          differ (filter (fn [[_ a b]] (not= a b)) (map vector queries got want))
          said-of-a-stranger (strangers-answers rp)
          _ (taken! d (hand/write l1 :one-more A 1 :title "one more") (hand/write l1 :and-more A 40 :title "more"))
          after (strangers-answers rp)
          kinds (frequencies (map #(cond (:could-not %) :a-word (seq (:left-out %)) :some-left-out :else :all-given) got))]
      (swap! held assoc :records records)
      (noted (count queries) "queries asked once, the same of the record in memory:" (if (empty? differ) "no difference" (pr-str (take 2 differ))) (pr-str kinds))
      (check! "9. A fact sits at [lane part entity key], and a reader who may not see a part is given no row and no count of it, at any hop and at any past point."
              (and (empty? differ) (nil? (:a-word kinds)) (< 100 (:some-left-out kinds)) (< 100 (:all-given kinds))
                   (nothing-told? said-of-a-stranger) (= said-of-a-stranger after))
              (with-vars [#'rules/sight (constantly (assoc sight/edition-1 :sees (constantly :yes)))]
                (nothing-told? (strangers-answers rp)))))

    ;; --------------------------------------------------------------- 10
    (let [plain (races! d d2 rp by-position :race 100)
          late (with-vars [#'read-path/on-callback rights-late] (races! d d2 rp by-position :late-race 100))
          races (into plain late)
          unfenced (with-vars [#'read-path/on-callback rights-late
                               #'live/may-be-given? (fn [layer _] (live/sees? layer))]
                     (races! d d2 rp by-position :no-fence 24))
          sum (fn [k rs] (reduce + (map k rs)))]
      (noted (count races) "races, in half of them the news of a right's end held back 25 ms; writes that the gate took before the end:" (sum :early races)
             "; after it:" (sum :late races) "; of those, given to the reader:" (sum :given-after races) "; races that came to rest:" (count (filter :rest? races)))
      (noted "with no fence, in 24 races:" (sum :given-after unfenced) "rows given after the end")
      (check! "10. In 200 races of an end of a permission against a write, nothing is given to the reader whose right ended."
              (and (= 200 (count races)) (none-given? races) (< 200 (sum :late races)) (< 100 (sum :early races)))
              (none-given? unfenced)))
    (noted "held after the races:" (pr-str (read-path/open-count rp)))

    ;; ------------------------------------------------------- live reads follow
    (let [l (hand/lane 4 :followed) readers [(p 4) (p 5) (agent-of 3) (p 6)]
          _ (apply taken! d (concat [(:make l) (gives l :g5 (p 5) see-only) (gives l :g3 (p 3) (hand/right A true false true))]
                                    (for [i (range 5)] (hand/write l [:w i] A i :t i))))
          lend (hand/act (p 3) (:lane l) :lend A {:stands-on [(hand/item (gives l :g3 (p 3) (hand/right A true false true)) 0)]
                                                  :facts [(hand/lent (agent-of 3) (hand/item (gives l :g3 (p 3) (hand/right A true false true)) 0) see-only)]})
          _ (taken! d lend)
          queries (vec (for [who readers asks [[:range :first :last] [:entity (hand/uuid-of [:entity 1])] [:place (hand/uuid-of [:entity 2]) :t]]
                             :when (not= :place (first asks))]
                         {:asks asks :asker who :through [[(:lane l) pb] [(:lane l) pa]] :past-what-is-not-shown true}))
          follow! (fn [name patience]
                    (let [reads (mapv #(heard-of rp %) queries)
                          opened (read-path/open-count rp)
                          acts (for [i (range 60)]
                                 (case (int (mod i 10))
                                   3 (gives l [name i] (p 6) see-only)
                                   7 (ends l [name i] A (hand/item (gives l [name (- i 4)] (p 6) see-only) 0))
                                   5 (hand/act (:who l) (:lane l) [name i] B {:stands-on [(:own l)] :facts [(hand/row (mod i 4) :t {:is-above i})]})
                                   8 (hand/act (:who l) (:lane l) [name i] A {:stands-on [(:own l)] :facts [{:e (hand/uuid-of [:entity (mod i 5)]) :k :t :is :hide}]})
                                   (hand/write l [name i] A (mod i 7) :t (str name i))))]
                      ;; the last of them moves a right and writes no row
                      (apply taken! d (concat acts [(gives l [name :last] (p 6) see-only)]))
                      (let [same (mapv (fn [query [_ told]] (boolean (same-as-once? rp query told patience))) queries reads)
                            firsts (every? (fn [[got told]] (= {:anew (:now got)} (first @told))) reads)
                            opened-again (count (filter :anew (mapcat (comp deref second) (take-last 2 reads))))
                            left (mapv (fn [[got _]] (read-path/leave rp (:leave-with got))) reads)]
                        (taken! d (ends l [name :end] A (hand/item (gives l [name :last] (p 6) see-only) 0)))
                        {:same same :firsts firsts :opened opened :anew opened-again
                         :left (and (every? #{:left} left) (= :not-open (read-path/leave rp (:leave-with (ffirst reads)))))
                         :over (read-path/open-count rp)})))
          built (follow! :as-built 10000)]
      (noted (count queries) "live reads through two layers while 60 acts were taken:" (pr-str built))
      (check! "A live read follows: at rest, what it was told, put together, is what a read asked once gives, for those who gain and lose a right meanwhile too; readers of one thing share its pushes, and one who leaves holds nothing."
              (and (every? true? (:same built)) (:firsts built) (< 12 (:anew built)) (:left built)
                   ;; two parts, two runs of each, the rights of each part and of the owners
                   (= {:live-reads 8 :pushes 7} (:opened built)) (= {:live-reads 0 :pushes 0} (:over built)))
              ;; with no word of what moved the rights
              (with-vars [#'live/heard (fn [layer _] layer)] (every? true? (:same (follow! :deaf 1000))))))

    ;; ----------------------------------------------------- the base kept live
    (let [l (hand/lane 4 :over-the-base) owner hand/first-owner
          in-base (fn [pick more] (hand/by-base-owner (hand/act owner hand/base pick B (merge {:stands-on [hand/base-own]} more))))
          writes (fn [name n] (in-base [name n] {:facts [(hand/row (mod n 3) :t (str name n))]}))
          at-once! (fn [acts]
                     ;; with no wait between them, so that one batch holds many
                     (door/send-acts d acts (second (hand/sent (first acts) hand/way)))
                     (apply taken! d acts))
          _ (taken! d (:make l) (gives l :g5 (p 5) see-only) (hand/write l :w A 1 :t "hers"))
          q {:asks [:range :first :last] :asker (p 5) :through [[(:lane l) pa] [hand/base pb]]}
          _ (at-once! (for [n (range 3)] (writes :first n)))
          rounds! (fn [name n]
                    (let [[got told] (heard-of rp q)
                          out (vec (for [i (range n)]
                                     (let [give (in-base [name i :give] {:facts [(hand/given (p 5) hand/base-own (hand/right B true false false))]})
                                           end (in-base [name i :end] {:ends [(hand/item give 0)]})
                                           late (for [k (range 3)] (writes [name i :late] k))
                                           _ (at-once! [give (writes [name i :seen] 0)])
                                           seen? (until 5000 #(contains? (rows-told @told) (hand/item (writes [name i :seen] 0) 0)))
                                           follows? (same-as-once? rp q told 5000)
                                           _ (at-once! (concat [(writes [name i :before] 1) end] late))
                                           gone? (until 5000 #(= [{:lane hand/base :part pb :why :not-shown}] (:left-out (played @told))))]
                                       (Thread/sleep 60)
                                       {:follows (boolean (and seen? follows? gone? (same-as-once? rp q told 5000)))
                                        :given-after (count (filter (rows-told @told) (map #(hand/item % 0) late)))})))]
                      (read-path/leave rp (:leave-with got))
                      out))
          built (with-vars [#'read-path/on-callback rights-late] (rounds! :as-built 12))]
      (noted "the base kept live under a lane, her right given and ended 12 times with writes behind each end:" (pr-str (frequencies built)) (pr-str (read-path/open-count rp)))
      (check! "A live read through a lane and the base follows the base's batches: what is given there comes, and nothing that was written after her right there ended, though it was sent together with the end."
              (and (every? :follows built) (every? (comp zero? :given-after) built) (= {:live-reads 0 :pushes 0} (read-path/open-count rp)))
              (with-vars [#'read-path/on-callback rights-late #'live/may-be-given? (fn [layer _] (live/sees? layer))]
                (every? (comp zero? :given-after) (rounds! :no-fence 6)))))

    ;; --------------------------------------------------- the bounds, and an end
    (let [l (hand/lane 5 :bounds) q (whole-part (p 5) l)
          _ (apply taken! d (cons (:make l) (for [i (range 6)] (hand/write l [:w i] A i :t i))))
          small (fn [numbers] (read-path/open ipc (:name m) numbers))
          word (fn [x] (:could-not x))
          narrow (small {:rows-of-one-live-read 6}) few (small {:pushes-on-one-table 2}) least (small {:rows-of-one-live-read 5})
          [got told] (heard-of narrow q)
          [first-read _] (heard-of few q)
          second-read (read-path/read-live few (whole-part (p 5) l1) (fn [_]))
          same-again (read-path/read-live few q (fn [_]))
          too-large (read-path/read-live least q (fn [_]))
          _ (taken! d (hand/write l :one-over A 99 :t "over"))
          grew (until 5000 #(:ended (last @told)))
          pages (loop [q (assoc q :most 3) out [] n 0] (let [a (read-path/read-once rp q)] (if (and (:next a) (< n 9)) (recur (assoc q :asks (:next a)) (into out (keys (:places a))) (inc n)) (into out (keys (:places a))))))]
      (noted "past the bounds:" (pr-str [(word second-read) (word too-large) grew]))
      (check! "A read that is past a bound says so in a word, opens nothing and holds nothing; one that grows past it is ended; and by pages it is read whole."
              (and (:leave-with got) (:leave-with first-read) (:leave-with same-again)
                   (= :keep-more-reads-live (word second-read)) (= :serve-a-read-that-large (word too-large))
                   (= {:live-reads 2 :pushes 3} (read-path/open-count few)) (= {:live-reads 0 :pushes 0} (read-path/open-count least))
                   (= [:keep-the-read-live :it-grew-too-large] ((juxt :could-not :because) grew)) (= {:live-reads 0 :pushes 0} (read-path/open-count narrow))
                   (= 7 (count pages) (count (distinct pages))))
              ;; neither the lane's task nor the push counts
              (with-vars [#'lanes/page-of-cells (fn [_ _ _ _ _ _] {:entries []})
                          #'live/pushed (let [f live/pushed] (fn [was value named] (assoc (f was value named) :rows 0)))]
                (= :serve-a-read-that-large (word (read-path/read-live least q (fn [_])))))))

    (let [l (hand/lane 5 :ends) q (whole-part (p 5) l)
          _ (taken! d (:make l) (hand/write l :w A 1 :t 1))
          asks-as-built @#'read-path/asking
          failing (fn [rp lane question ms] (if (= :sees (:ask question)) (CompletableFuture/completedFuture {:word {:could-not :reach-the-store :threw "x"}}) (asks-as-built rp lane question ms)))
          ended (fn [told] (until 3000 #(:because (:ended (last @told)))))
          ;; a check that fails while the read is open
          [a told-a] (heard-of rp q)
          _ (with-vars [#'read-path/asking failing] (taken! d (gives l :moves (p 6) see-only)) (ended told-a))
          ;; a push that Rama ends
          [_ told-b] (heard-of rp q)
          source (first (filter #(= :rows (first %)) (keys (:pushes @(.-held ^softland.store.read_path.ReadPath rp)))))
          said (.-said ^softland.store.read_path.Push (get-in @(.-held ^softland.store.read_path.ReadPath rp) [:pushes source :push]))
          _ (callback-as-built rp source said nil (UngracefulTerminationDiff. (ex-info "ended" {})))
          ;; a function that throws, and one that reads
          inner (atom nil)
          [_ told-c] (let [told (atom [])] [(read-path/read-live rp q (fn [x] (swap! told conj x) (when (:changed x) (throw (ex-info "hers" {}))))) told])
          d1 (read-path/read-live rp q (fn [_] (reset! inner [(read-path/read-once rp q) (read-path/read-live rp q identity)])))
          _ (taken! d (hand/write l :w2 A 2 :t 2))
          _ (ended told-c)
          over-before (read-path/open-count rp)
          _ (read-path/leave rp (:leave-with d1))
          ;; no answer in its wait
          slow (with-vars [#'read-path/asking (fn [rp lane question _] (asks-as-built rp lane question 0))] [(read-path/read-once rp q) (read-path/read-live rp q identity)])
          words-of (mapv :could-not (concat slow @inner [(read-path/read-once rp {:asks [:place 1]}) (read-path/read-live rp (assoc q :through [[(:lane l) pa 1]]) identity)
                                                         (read-path/read-live rp {:asks [:held (p 5)] :asker (p 5) :lane (:lane l)} identity)
                                                         (read-path/open ipc "no.such/Module")]))
          ;; before the red, whose read is never ended
          over-after (read-path/open-count rp)
          red (with-vars [#'read-path/asking failing #'read-path/end-read! (fn [_ _ _])]
                (let [[_ told] (heard-of rp q)] (some? (ended told))))]
      (noted "held then and now:" (pr-str [over-before over-after]) "; ended by:" (pr-str [(:because (:ended (last @told-a))) (:because (:ended (last @told-b))) (:because (:ended (last @told-c)))]) "; words:" (pr-str words-of))
      (check! "A live read that could not be told of an end of her right does not stay open: a check that fails, a push that Rama ends and a function that throws each end it, with the reason; and no call throws."
              (and (:leave-with a) (= [:a-check-failed :the-store-ended-a-push :its-function-threw] (mapv #(:because (:ended (last @%))) [told-a told-b told-c]))
                   (= {:live-reads 1 :pushes 3} over-before) (= {:live-reads 0 :pushes 0} over-after)
                   (= [:get-an-answer-within-its-wait :get-an-answer-within-its-wait :read-inside-an-askers-function :read-inside-an-askers-function :read-the-query
                       :keep-that-query-live :keep-that-query-live :find-the-module] words-of))
              red))))

(defn -main [& _]
  (let [ipc (rtest/create-ipc)
        ok (try (prove! ipc) (every? true? @results)
                (catch Throwable t (say "THE RUN DID NOT REACH ITS END:" (str t)) (.printStackTrace t) false))]
    (try (.close ^java.io.Closeable ipc) (catch Throwable _ nil))
    (say (if ok (str "all " (count @results) " sentences passed, each shown red") "NOT all sentences passed and shown red"))
    (shutdown-agents)
    (System/exit (if ok 0 1))))

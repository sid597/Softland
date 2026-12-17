(ns softland.store.read-path
  "The read path: the one piece of code by which a fact comes back out of the
  store to a caller in the server's process, once or kept live. It requires
  Rama's client.

  What is asked of a lane is asked of the module's query `ask-a-lane`
  (`softland.store.read-path.lanes`), in one turn of the lane's task: who may
  see and what she is given are of one point. A live read is kept by Rama's
  push on the rows of each layer, straight from the index, and by a push on
  the two entries that say when the part's rights last moved. What a push
  brought is given only through the fence of `softland.store.read-path.live`,
  which holds no call to Rama; here are the calls, the sharing of the pushes
  and the locks.

  No call throws for what a caller gave or for what Rama did, and a read
  that failed has never said \"no fact\". What must hold: the first thing
  that a call is given is a read path that `open` gave. Who asks is what the
  caller says: that she is who she says is the server's to know.

  State. The read path writes nothing. The opener owns the cluster handle,
  and nothing closes the read path. Its one memory is `held`, an atom of three
  maps in the memory of one process:

    :pushes  a source -> {:entry the push, :readers #{[read's id, layer]}}
    :counts  a table -> how many entries of `:pushes` are on it
    :reads   a live read's id -> {:read its handle, :holds #{[reader source]}}

  Two reads of one source share a push, and the rights of all who look at one
  part are looked at together when they move. A live read's own state is
  behind its lock, in which its function is called too: so each change is told
  in its order, and a function that does not return holds back its own read
  and the thread of Rama's client that came with the change."
  (:require [com.rpl.rama :as rama]
            [com.rpl.rama.path :as path]
            [softland.store.door.additions :as additions]
            [softland.store.read-path.answer :as answer]
            [softland.store.read-path.lanes :as lanes]
            [softland.store.read-path.live :as live]
            [softland.store.read-path.query :as query]
            [softland.store.read-path.words :as words]
            [softland.store.record.keys :as keys]
            [softland.store.record.rows :as rows])
  (:import [com.rpl.rama.diffs DestroyedDiff Diff Diff$Processor KeyDiff KeyDiff$Processor
            KeyRemoveDiff KeyRemoveDiff$Processor ResyncDiff UngracefulTerminationDiff]
           [java.io Writer]
           [java.util ArrayList]
           [java.util.concurrent CompletableFuture CompletionException ExecutionException TimeUnit TimeoutException]
           [java.util.concurrent.atomic AtomicBoolean AtomicLong]
           [java.util.function BiConsumer Consumer Function]))

;; ------------------------------------------------- the read path as a value

(deftype ReadPath [module ask tables numbers held ^AtomicLong next-id]
  Object
  (toString [_] (str "#<read-path " module ">")))

;; A live read: what it asks, whom it tells, its lock, and behind the lock
;; `state`, the value of `softland.store.read-path.live`, whose layers hold the
;; push on their rows too, under `:watch`. `over` is nil until it ends: then the
;; word with which it did, or `:left`.
(deftype LiveRead [held id query tell turn state opened over]
  Object
  (toString [_] (str "#<live-read " id ">")))

(defmethod print-method ReadPath [x ^Writer w] (.write w (str x)))
(defmethod print-dup ReadPath [x ^Writer w] (.write w (str x)))
(defmethod print-method LiveRead [x ^Writer w] (.write w (str x)))
(defmethod print-dup LiveRead [x ^Writer w] (.write w (str x)))

(alter-meta! #'->ReadPath assoc :private true :doc "An opened read path: the query's handle, and the four tables that pushes are opened on.")
(alter-meta! #'->LiveRead assoc :private true :doc "A live read, and the handle that its caller holds.")

;; ------------------------------------------------ the calls of Rama's client

(defn- now-ms "The JVM's steady clock, to bound a wait." [] (quot (System/nanoTime) 1000000))

(defn- what-threw [^Throwable t]
  (when (instance? InterruptedException t) (.interrupt (Thread/currentThread)))
  {:threw (.getName (class t)) :said (.getMessage t)})

(defn- number-of [^ReadPath rp k] (long (get (.-numbers rp) k)))

(defn- why-it-failed
  "The word of what ended a future, or a wait for one."
  [^ReadPath rp ^Throwable t]
  (let [t (if (and (or (instance? CompletionException t) (instance? ExecutionException t)) (.getCause t)) (.getCause t) t)]
    (if (instance? TimeoutException t)
      (words/word :get-an-answer-within-its-wait {:waited-ms (number-of rp :wait-ms)})
      (words/word :reach-the-store (what-threw t)))))

(defn- asking
  "One question to one lane's task: a future of its answer, or of `{:word
  word}`, that ends within `ms`. It never throws."
  ^CompletableFuture [^ReadPath rp lane question ms]
  (try
    (-> ^CompletableFuture (rama/foreign-invoke-query-async (.-ask rp) lane question)
        (.thenApply (reify Function
                      (apply [_ answer]
                        (cond (nil? answer) {:word (words/word :reach-the-store {:said "the lane's task gave nothing" :lane lane})}
                              (:threw answer) {:word (words/word :reach-the-store (assoc (select-keys answer [:threw :said]) :lane lane))}
                              :else answer))))
        (.orTimeout (max 0 (long ms)) TimeUnit/MILLISECONDS)
        (.exceptionally (reify Function (apply [_ t] {:word (why-it-failed rp t)}))))
    (catch Throwable t (CompletableFuture/completedFuture {:word (why-it-failed rp t)}))))

(defn- answers-of
  "The answers of some questions, `[lane question]`, all sent before any is
  waited for: a vector, or `{:word word}`, the first that failed."
  [rp questions]
  (let [ms (number-of rp :wait-ms)
        got (mapv #(.join ^CompletableFuture %) (mapv (fn [[lane question]] (asking rp lane question ms)) questions))]
    (or (some #(when (:word %) %) got) got)))

(defn- close-push! [push] (try (rama/close! push) (catch Throwable _ nil)))

;; ---------------------------------------------------------- a read asked once

(defn- too-many [{:keys [lane part]}]
  (words/word :too-many-permissions {:lane lane :part part}))

(defn- chars-of-a-layer
  "How many characters of values a read takes from each of its layers: a share
  of what one answer holds, but never less than the longest value there is."
  [layers]
  (max 1048576 (quot (long lanes/texts-of-one-answer) (max 1 (count layers)))))

(defn- most-of [^ReadPath rp query k] (min (number-of rp k) (long (or (:most query) Long/MAX_VALUE))))

(defn- facts-once [^ReadPath rp {:keys [asks asker through] :as query}]
  (let [[from to] (rows/ends-of asks)
        cell (when (= :place (first asks)) (rows/cell-text (rest asks)))
        question (fn [{:keys [lane part at]}]
                   [lane (cond-> {:ask :rows :asker asker :part part :chars (chars-of-a-layer through)}
                           cell (assoc :cell cell)
                           (not cell) (assoc :from from :to to :most (most-of rp query :rows-of-one-read))
                           at (assoc :at at))])
        got (answers-of rp (map question through))]
    (or (:word got)
        (some (fn [[layer {:keys [sees]}]] (when (= :too-many-permissions sees) (too-many layer))) (map vector through got))
        (let [layers (mapv (fn [layer {:keys [sees at stale rows]}]
                             (cond-> (assoc (select-keys layer [:lane :part]) :shown (= :yes sees))
                               (= :yes sees) (assoc :at at :stale stale :cells (answer/cells-of-rows rows))))
                           through got)
              ;; a layer that she is not shown, or that lies beneath one, ends
              ;; no page: the cut would say that it holds rows
              read (into #{} (map (juxt :lane :part)) (answer/reached query layers))
              cuts (keep (fn [[{:keys [lane part]} {:keys [next]}]] (when (read [lane part]) next)) (map vector through got))]
          (answer/whole query layers (first (sort cuts)))))))

(defn- said-row [row] (cond-> (assoc (answer/row-answer row) :place [(:e row) (:k row)]) (:replaces row) (assoc :replaces (:replaces row))))

(defn- lane-once
  "What one lane alone answers."
  [^ReadPath rp {:keys [asks asker lane] :as query}]
  (let [[word a b] asks
        question (case word
                   :said {:ask :said :asker asker :part a :from (if b (let [[place at] b] (rows/row-key place at)) (first rows/whole-part))
                          :most (most-of rp query :rows-of-one-read) :chars lanes/texts-of-one-answer}
                   :held {:ask :held :asker asker :holder a :most (most-of rp query :held-of-one-read)}
                   :act {:ask :act :asker asker :act-id a}
                   :refused {:ask :refused :asker asker :of (when-not (= :any a) a) :after b :most (most-of rp query :acts-of-one-read)}
                   :lane {:ask :lane})
        [got :as all] (answers-of rp [[lane question]])]
    (or (:word all)
        (case word
          :said (case (:sees got)
                  :yes (cond-> {:lane lane :part a :at (:at got) :rows (mapv said-row (:rows got))}
                         (:stale got) (assoc :not-whole [[lane a]])
                         (:next got) (assoc :next [:said a (:next got)]))
                  :too-many-permissions (too-many {:lane lane :part a})
                  {:lane lane :part a :left-out [{:lane lane :part a :why :not-shown}]})
          :held (cond-> {:lane lane :holder a :held (:held got)} (:more got) (assoc :more true))
          :act {:act (or (:act got) :no-act-given)}
          :refused (cond-> {:refused (:refused got)} (:next got) (assoc :next [:refused (or a :any) (:next got)]))
          :lane (assoc got :lane lane)))))

;; ------------------------------------------------- the pushes, and their sharing

;; A source is `[:rows lane part from to]`, the live rows of a part between two
;; ends, or `[:rights lane what]`, where a lane keeps the rights point of a
;; part or of its owners.

(defn- rights-sources [{:keys [lane part]}] [[:rights lane [:part part]] [:rights lane :owners]])

(defn- rows-source [{:keys [asks]} {:keys [lane part]}] (let [[from to] (rows/ends-of asks)] [:rows lane part from to]))

(defn- table-of [[kind lane]] [(additions/depot-at-making lane) (case kind :rows :index :rights :entries)])

(defn- path-of [[kind lane what from to]]
  (case kind
    :rows [(path/keypath (keys/under-lane lane [:live what])) (path/sorted-map-range from to)]
    :rights (path/keypath (keys/under-lane lane [:rights-point what]))))

;; One push of Rama's. `said` is an atom: nil before its first callback, then
;; of a push on rows the state of `softland.store.read-path.live/pushed`, of one
;; on rights `[rights point]`. `opening` is a delay of the future of the proxy.
(deftype Push [said opening])

(alter-meta! #'->Push assoc :private true :doc "One push of Rama's, shared by its readers.")

(declare on-callback end-readers!)

(defn- new-push [^ReadPath rp source]
  (let [said (atom nil)]
    (->Push said
            (delay
              (let [out (CompletableFuture.)]
                (try
                  (.whenComplete ^CompletableFuture
                                 (rama/foreign-proxy-async (path-of source) (get (.-tables rp) (table-of source))
                                                           {:pkey (second source) :callback-fn (fn [new diff _] (on-callback rp source said new diff))})
                                 (reify BiConsumer (accept [_ proxy t] (if t (.completeExceptionally out t) (.complete out proxy)))))
                  (catch Throwable t (.completeExceptionally out t)))
                out)))))

(defn- close-when-open! [^Push push]
  (.thenAccept ^CompletableFuture (force (.-opening push)) (reify Consumer (accept [_ proxy] (close-push! proxy)))))

(defn- join!
  "Reader `[id i]` comes to a source: its push, which is opened now when
  nobody holds it; nil for a read that is over; or `:no-room`."
  [^ReadPath rp [id :as reader] source]
  (let [made (new-push rp source)
        table (table-of source)
        after (swap! (.-held rp)
                     (fn [{:keys [pushes counts reads] :as held}]
                       (let [held-by-her #(update-in % [:reads id :holds] conj [reader source])]
                         (cond
                           (not (contains? reads id)) held
                           (contains? pushes source) (held-by-her (update-in held [:pushes source :readers] conj reader))
                           (<= (number-of rp :pushes-on-one-table) (long (get counts table 0))) held
                           :else (held-by-her (-> held (assoc-in [:pushes source] {:push made :readers #{reader}})
                                                  (update-in [:counts table] (fnil inc 0))))))))
        {:keys [push readers]} (get-in after [:pushes source])]
    (cond (not (contains? (:reads after) id)) nil
          (not (contains? readers reader)) :no-room
          :else (do (when (identical? made push)
                      ;; on another thread: this one may hold a read's lock, and
                      ;; the end takes the locks of all who share the push
                      (.whenCompleteAsync ^CompletableFuture (force (.-opening ^Push push))
                                          (reify BiConsumer
                                            (accept [_ _ t] (when t (end-readers! rp source (.-said ^Push push) :a-check-failed (why-it-failed rp t)))))))
                    push))))

(defn- without [held [[id :as reader] source]]
  (let [readers (disj (get-in held [:pushes source :readers] #{}) reader)
        held (update-in held [:reads id :holds] disj [reader source])]
    (cond (not (contains? (:pushes held) source)) held
          (seq readers) (assoc-in held [:pushes source :readers] readers)
          :else (-> held (update :pushes dissoc source) (update-in [:counts (table-of source)] dec)))))

(defn- let-go!
  "A read lets go of what `which` picks of its `[reader source]` pairs, or of
  all and of its own place in `held`; each push that nobody holds now is
  closed."
  [held id which]
  (let [[before after] (swap-vals! held
                                   (fn [held]
                                     (if-not (contains? (:reads held) id)
                                       held
                                       (let [left (reduce without held (filterv (if (= :all which) any? which) (get-in held [:reads id :holds])))]
                                         (if (= :all which) (update left :reads dissoc id) left)))))]
    (doseq [source (distinct (map second (get-in before [:reads id :holds])))
            :let [push (get-in before [:pushes source :push])]
            :when (and push (not (identical? push (get-in after [:pushes source :push]))))]
      (close-when-open! push))))

(defn- readers-of
  "`[read layer]` of each who holds this push now; none for a push that is
  not held any more."
  [^ReadPath rp source said]
  (let [{:keys [pushes reads]} @(.-held rp)
        {:keys [push readers]} (get pushes source)]
    (when (and push (identical? said (.-said ^Push push)))
      (for [[id i] readers :let [read (get-in reads [id :read])] :when read] [read i]))))

;; ----------------------------------------------------- the steps of a live read

(def ^:private ^ThreadLocal telling (ThreadLocal.))

(defn- called?
  "Calls the asker's function; false when it threw."
  [f x]
  (let [before (.get telling)]
    (.set telling Boolean/TRUE)
    (try (f x) true
         (catch Throwable _ false)
         (finally (if before (.set telling before) (.remove telling))))))

(defn- end-read!
  "The read is over. One that was opened is told why under `because`; the
  opener of one that was not gives `word`."
  [^LiveRead read because word]
  (when (compare-and-set! (.-over read) nil word)
    (let-go! (.-held read) (.-id read) :all)
    (locking (.-turn read)
      (when @(.-opened read)
        (called? (.-tell read) {:ended (words/word :keep-the-read-live (assoc (dissoc word :could-not) :because because))}))
      (.notifyAll ^Object (.-turn read)))))

(defn- end-readers! [rp source said because word]
  (doseq [[read] (readers-of rp source said)] (end-read! read because word)))

(defn- watched
  "A layer with the push on its rows open while she may see it, and let go when
  she may not. What the push has said already is hers through the fence."
  [^ReadPath rp ^LiveRead read i {:keys [watch] :as layer}]
  (let [source (rows-source (.-query read) layer) reader [(.-id read) i]]
    (cond (and (live/sees? layer) (nil? watch))
          (let [push (join! rp reader source)]
            (cond (nil? push) layer
                  (= :no-room push) (do (end-read! read :no-room-for-a-push (words/word :keep-more-reads-live {:most (number-of rp :pushes-on-one-table)})) layer)
                  :else (let [said @(.-said ^Push push)] (cond-> (assoc layer :watch push) said (live/rows-pushed said)))))

          (and watch (not (live/sees? layer)))
          (do (let-go! (.-held rp) (.-id read) #{[reader source]}) (dissoc layer :watch))

          :else layer)))

(defn- step!
  "One event of one layer, under the read's lock: `f` takes the layer to what
  it is after it. She is told what it changed for her. Gives the checks of her
  right that it wants, for the caller to ask together with others'."
  [^ReadPath rp ^LiveRead read i f]
  (locking (.-turn read)
    (when (nil? @(.-over read))
      (let [was @(.-state read)
            layer (watched rp read i (f (get-in was [:layers i])))
            check? (live/wants-a-check? layer)
            now (assoc-in was [:layers i] (cond-> layer check? live/asked))]
        (reset! (.-state read) now)
        (when (and @(.-opened read) (nil? @(.-over read)))
          (when-let [change (live/told was now)]
            (when-not (called? (.-tell read) change)
              (end-read! read :its-function-threw (words/word :reach-the-store nil)))))
        (.notifyAll ^Object (.-turn read))
        (when (and check? (nil? @(.-over read)))
          [{:read read :i i :lane (:lane layer) :part (:part layer) :asker (:asker (.-query read))
            ;; before its rows are watched: whether they are few enough
            :fits (when-not (:watch layer) (conj (rows/ends-of (:asks (.-query read))) (number-of rp :rows-of-one-live-read)))}])))))

(declare look-at-rights!)

(defn- looked-at!
  "The answer of one check, for each who waits for it. A check that failed
  ends the read: her right may have ended, and nobody could say so."
  [^ReadPath rp wanted {:keys [word point at stale sees too-many ask-alone fits]}]
  (look-at-rights!
   rp
   (doall
    (mapcat (fn [{:keys [read i asker lane part] :as want}]
              (cond word (end-read! read :a-check-failed word)
                    (contains? ask-alone asker) [(assoc want :alone asker)]
                    (contains? too-many asker) (end-read! read :too-many-permissions (words/word :too-many-permissions {:lane lane :part part}))
                    (and (contains? sees asker) (false? fits))
                    (end-read! read :it-grew-too-large (words/word :serve-a-read-that-large {:lane lane :part part :most (number-of rp :rows-of-one-live-read)}))
                    :else (step! rp read i #(live/checked % {:point point :at at :stale stale :sees (if (contains? sees asker) :yes :no)}))))
            wanted))))

(defn- look-at-rights!
  "Asks the checks that some steps want: of one part all together, some askers
  in each question, but for those whom a first answer said to ask alone."
  [^ReadPath rp wanted]
  (doseq [[[lane part fits] of-a-part] (group-by (juxt :lane :part :fits :alone) wanted)
          some-askers (partition-all (number-of rp :askers-of-one-check) (group-by :asker of-a-part))
          :let [waiting (vec (mapcat val some-askers))]]
    (.whenComplete (asking rp lane {:ask :sees :askers (mapv key some-askers) :part part :fits fits} (number-of rp :wait-ms))
                   (reify BiConsumer
                     (accept [_ answer _]
                       (try (looked-at! rp waiting answer)
                            (catch Throwable t (doseq [{:keys [read]} waiting] (end-read! read :a-check-failed (why-it-failed rp t))))))))))

(defn- keys-of-diff
  "The keys that a diff of a run names, or `:all`."
  [diff]
  (if (instance? ResyncDiff diff)
    :all
    (let [named (ArrayList.) unhandled? (AtomicBoolean. false)]
      (.process ^Diff diff
                (reify
                  Diff$Processor (unhandled [_] (.set unhandled? true))
                  KeyDiff$Processor (processKeyDiff [_ d] (.add named (.getKey ^KeyDiff d)))
                  KeyRemoveDiff$Processor (processKeyRemoveDiff [_ d] (.add named (.getKey ^KeyRemoveDiff d)))))
      (if (.get unhandled?) :all (vec (distinct named))))))

(defn- on-callback
  "What Rama's client calls, one call after the other for one push. The state
  is set before the readers are looked up, and a reader is written in before
  she looks at the state: so one of the two has her see each change."
  [^ReadPath rp [kind lane part :as source] said new diff]
  (try
    (cond
      (instance? DestroyedDiff diff) nil

      (instance? UngracefulTerminationDiff diff)
      (end-readers! rp source said :the-store-ended-a-push (words/word :reach-the-store (what-threw (.getThrowable ^UngracefulTerminationDiff diff))))

      :else
      (let [now (if (= :rights kind)
                  (reset! said [new])
                  (swap! said #(live/pushed (or % live/nothing-pushed) (or new {}) (if % (keys-of-diff diff) :all))))]
        (if (and (= :rows kind) (or (< (number-of rp :rows-of-one-live-read) (long (:rows now))) (< (long lanes/texts-of-one-answer) (long (:chars now)))))
          (end-readers! rp source said :it-grew-too-large (words/word :serve-a-read-that-large {:lane lane :part part :most (number-of rp :rows-of-one-live-read)}))
          (look-at-rights! rp (doall (mapcat (fn [[read i]]
                                               (step! rp read i (if (= :rights kind)
                                                                  #(live/heard % (first @said))
                                                                  ;; a push that she let go of, and opened anew, is another
                                                                  #(if (identical? said (some-> ^Push (:watch %) .-said)) (live/rows-pushed % @said) %))))
                                             (readers-of rp source said)))))))
    (catch Throwable t (end-readers! rp source said :a-check-failed (words/word :reach-the-store (what-threw t))))))

;; ------------------------------------------------------------------ the calls

(defn open
  "Gives a read path, or the word `:find-the-module` when the cluster gave a
  handle not under that name; no read path is then opened. `numbers` are
  `softland.store.read-path.query/default-numbers`, as far as given."
  ([cluster module-name] (open cluster module-name nil))
  ([cluster module-name numbers]
   (try
     (->ReadPath module-name
                 (rama/foreign-query cluster module-name "ask-a-lane")
                 (into {} (for [gate [:streaming :microbatch] table [:index :entries]]
                            [[gate table] (rama/foreign-pstate cluster module-name (str "$$" (name gate) "-" (name table)))]))
                 (query/numbers numbers)
                 (atom {:pushes {} :counts {} :reads {}})
                 (AtomicLong. 0))
     (catch Throwable t (words/word :find-the-module (assoc (what-threw t) :module module-name))))))

(defn- checked
  "`[:ok query]`, or `[:word word]`."
  [thing]
  (if (some? (.get telling))
    [:word (words/word :read-inside-an-askers-function nil)]
    (let [{query :ok why :refuse at :at} (query/check thing)]
      (if why [:word (words/word :read-the-query {:why why :at at})] [:ok query]))))

(defn read-once
  "Gives an answer, or one of the read path's words
  (`softland.store.read-path.words`). Of facts the answer is
  `softland.store.read-path.answer`'s. What one lane alone answers
  (`softland.store.read-path.query/words`) gives

    :said     {:lane :part :at :rows [row-answer with :place and :replaces]}
    :held     {:lane :holder :held [permission ...] :more true}
    :act      {:act receipt}, or {:act :no-act-given}
    :refused  {:refused [receipt ...]}
    :lane     {:lane :made :closed :owners}

  with `:next` where more are to come. It never throws, and it holds nothing
  when it returns."
  [^ReadPath rp query]
  (try
    (let [[outcome query] (checked query)]
      (cond (= :word outcome) query
            (query/facts? query) (facts-once rp query)
            :else (lane-once rp query)))
    (catch Throwable t (words/word :reach-the-store (what-threw t)))))

(defn- opened-within
  "Waits until every layer has said what it was asked, then tells her the whole
  answer, on this thread: `{:now :leave-with}`, or the word with which it
  ended."
  [^ReadPath rp ^LiveRead read deadline]
  (locking (.-turn read)
    (loop []
      (let [left (- (long deadline) (long (now-ms)))]
        (cond (some? @(.-over read)) @(.-over read)

              (live/settled? @(.-state read))
              (let [answer (live/whole @(.-state read))]
                (reset! (.-opened read) true)
                (when-not (called? (.-tell read) {:anew answer})
                  (end-read! read :its-function-threw (words/word :reach-the-store nil)))
                {:now answer :leave-with read})

              (pos? left) (do (.wait ^Object (.-turn read) left) (recur))

              :else (let [late (words/word :get-an-answer-within-its-wait {:waited-ms (number-of rp :wait-ms)})]
                      (end-read! read :a-check-failed late)
                      late))))))

(defn- begin-live [^ReadPath rp query f]
  (let [deadline (+ (long (now-ms)) (number-of rp :wait-ms))
        id (.incrementAndGet ^AtomicLong (.-next-id rp))
        read (->LiveRead (.-held rp) id query f (Object.) (atom (live/begin query)) (atom false) (atom nil))]
    (swap! (.-held rp) assoc-in [:reads id] {:read read :holds #{}})
    (try
      ;; the pushes on the rights first, so that what moves them is heard from
      ;; before her right is looked at
      (doseq [[i layer] (map-indexed vector (:through query)) source (rights-sources layer)]
        (let [push (join! rp [id i] source)]
          (cond (= :no-room push) (end-read! read :no-room-for-a-push (words/word :keep-more-reads-live {:most (number-of rp :pushes-on-one-table)}))
                push (when-let [[point] @(.-said ^Push push)] (look-at-rights! rp (step! rp read i #(live/heard % point)))))))
      (look-at-rights! rp (doall (mapcat #(step! rp read % identity) (range (count (:through query))))))
      (opened-within rp read deadline)
      (catch Throwable t
        (let [word (words/word :reach-the-store (what-threw t))] (end-read! read :a-check-failed word) word)))))

(defn read-live
  "Gives `{:now answer, :leave-with handle}`, or one of the read path's words.
  `f` is called first with `{:anew answer}`, before this returns, and then, on
  a thread of Rama's client and one call after the other, with `{:changed
  {[entity key] place-answer}}`, with `{:anew answer}` when the layers that
  she is given are others, or once with `{:ended word}`. It must return soon
  and may not read. It never throws."
  [^ReadPath rp query f]
  (try
    (let [[outcome query] (checked query)]
      (cond (= :word outcome) query
            (not (query/can-be-live? query)) (words/word :keep-that-query-live nil)
            :else (begin-live rp query f)))
    (catch Throwable t (words/word :reach-the-store (what-threw t)))))

(defn leave
  "Gives `:left`; or `:not-open` for a read that was left or ended before, and
  for a thing that is no handle of this read path. It waits for nothing: one
  change that was on its way to her function can still be told after it
  returned. It never throws."
  [^ReadPath rp handle]
  (if (and (instance? LiveRead handle) (identical? (.-held rp) (.-held ^LiveRead handle))
           (compare-and-set! (.-over ^LiveRead handle) nil :left))
    (do (try (let-go! (.-held rp) (.-id ^LiveRead handle) :all) (catch Throwable _ nil)) :left)
    :not-open))

(defn open-count
  "A caller that never leaves shows here. It makes no call to Rama."
  [^ReadPath rp]
  (let [{:keys [reads pushes]} @(.-held rp)] {:live-reads (count reads) :pushes (count pushes)}))

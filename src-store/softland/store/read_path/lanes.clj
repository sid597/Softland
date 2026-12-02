(ns softland.store.read-path.lanes
  "The lanes of a read: which lanes a read looks through and in what order,
  whether a lane is made, whether an asker may see it, and what a read says
  of a lane that it left out. Pure code.

  Whether an asker may see a lane, or what she is in a read of its acts, is
  her rights in it, read in one turn on the task from the rows of one moment
  (`rights-begin`, `rights-snapshot`): the lane's depot; the permissions by
  holder, bounded at `max-holder-permissions`; and the rows above each that
  is lent, bounded at `softland.store.gate.chain/max-lent-depth`. For `:see`
  it reads `:anyone` first and stops at the first permission that stands,
  allows seeing now, and covers the lane's default group in the sitting
  asked, so public viewers share pushes. For `:acts` it reads the asker's
  own runs first (`:holder`), and then everyone's (`:visitor`), else
  `:outside`. For `[:held holder]` it reads every permission of that
  holder's runs and keeps each that stands, in the same turn; an asker who
  is not the holder is first held to `:see`. Every row and holder run read
  in the turn is returned in `:read-set` with its stamp or stamps; a cut at
  either bound gives `:too-many-permissions` and never a false
  `:may-not-see` or a list with a permission left out.

  Whether a permission stands and what it allows are the gates' own rule,
  read from the same rows (`softland.store.gate.chain`), so a gate and a
  read never differ on either. No setting of a lane and no value in code
  lets anyone see. A permission for one exact act lets nobody see the lane.

  The other functions take a lane's own rows, a map from a row's key to the
  row, nil while they are not known: they are neighbours in the table, so
  one read gives them together
  (`softland.store.record.rows/own-rows-run`).

  No function here throws on a row."
  (:require [softland.store.act :as act]
            [softland.store.door.declaration :as declaration]
            [softland.store.gate.chain :as chain]
            [softland.store.gate.first-act :as first-act]
            [softland.store.record.rows :as rows]))

(def max-holder-permissions
  "The most permissions in one holder run, or distinct candidate permissions
  across an asker's holder runs in one turn, that `lane-rights` examines
  before giving `:too-many-permissions`. A read of what one holder holds
  counts that holder's runs anew after the asker's."
  32)

(defn outside-the-agreed-range?
  "True for a text that holds a UTF-16 unit from U+D800 on: a letter outside
  the first plane, or one from U+E000 on. Only for such a text can Java's
  order of Strings and the order by code point give two answers."
  [^String k]
  (let [n (.length k)]
    (loop [i 0]
      (cond (>= i n) false
            (>= (int (.charAt k i)) 0xD800) true
            :else (recur (inc i))))))

(defn holder-range-agreed?
  "True when both ends of a holder run lie below U+D800, so Rama's two-ended
  `sorted-map-range` cut agrees with the table's code-point order."
  [from to]
  (and (string? from)
       (string? to)
       (not (outside-the-agreed-range? from))
       (not (outside-the-agreed-range? to))))

(defn clean-holder-run
  "A plain `{String Long}` map of the entries of `raw-run` whose keys lie in
  `[from, to)` under the table's code-point order. Iterates `(seq raw-run)`
  directly so a client submap with characters from U+D800 on never misses a
  key by UTF-16 lookup."
  [from to raw-run]
  (if (empty? raw-run)
    {}
    (let [check-bounds? (not (holder-range-agreed? from to))]
      (persistent!
       (reduce (fn [acc [k v]]
                 (if (and (string? k)
                          (int? v)
                          (or (not check-bounds?)
                              (and (not (rows/before? k from))
                                   (rows/before? k to))))
                   (assoc! acc k (long v))
                   acc))
               (transient {})
               raw-run)))))

(defn held-question?
  "True for the question of what one holder holds in a lane,
  `[:held holder]`. It never throws."
  [question]
  (boolean (and (vector? question)
                (= 2 (count question))
                (= :held (nth question 0))
                (act/holder-party? (nth question 1))
                (declaration/id-within-the-limit? (nth question 1)))))

(defn valid-rights-query?
  "The test at the head of the `lane-rights` query topology: nil/false when
  any argument is outside the declared domain or routes a streaming lane to
  another task. It never throws."
  [routing-id lane question asker session]
  (try
    (boolean
     (and (declaration/usable-id? routing-id)
          (declaration/usable-id? lane)
          (or (= :microbatch (first-act/depot-at-making lane))
              (= routing-id lane))
          (or (contains? #{:see :acts} question) (held-question? question))
          (or (nil? asker) (and (act/author-party? asker) (declaration/id-within-the-limit? asker)))
          (or (nil? session) (declaration/usable-id? session))))
    (catch Throwable _ false)))

(defn own-row
  [own-rows lane k]
  (get own-rows (rows/place-key lane lane k)))

(defn made?
  "A lane is made when its own rows hold its depot fact. What must hold: the
  rows are of the record that
  `softland.store.gate.first-act/depot-at-making` names for the lane."
  [own-rows lane]
  (some? (own-row own-rows lane :softland.store/depot)))

(defn who-may-read-acts
  "Who may read the lane's acts whole. A row whose value is neither word
  reads as `:members`, the answer that shows less. Only a read of a lane's
  acts asks it (`softland.store.read-path.acts`): a read of facts reads a
  lane's facts whatever the setting says."
  [own-rows lane]
  (let [row (own-row own-rows lane :softland.store/who-may-read-acts)
        [kind v] (rows/read-value row)]
    (cond
      (nil? row) (first-act/starts-with lane :softland.store/who-may-read-acts)
      (and (= :value kind) (= :everyone v)) :everyone
      :else :members)))

(defn builds-on
  "An id of the list comes from a row and not from a caller, so each is
  tested here (`softland.store.door.declaration/usable-id?`) and one that
  fails is left out: a key is made of each."
  [own-rows lane]
  (let [row (own-row own-rows lane :softland.store/builds-on)
        [kind v] (rows/read-value row)]
    (cond
      (nil? row) (first-act/starts-with lane :softland.store/builds-on)
      (and (= :value kind) (vector? v)) (filterv declaration/usable-id? v)
      :else [])))

(defn marked-since
  [own-rows lane k]
  (get (rows/marked-keys-of (own-row own-rows lane :softland.store/marked-keys)) k))

;; ------------------------------------------------------ an asker's rights

(defn- holder-plan
  "Ordered `[holder sitting match-standing]` triples for one turn of
  `lane-rights`. On `:see`, `:anyone` comes first (with `nil` sitting before
  `session`) so all viewers of an open lane short-circuit on the same shared
  runs; `:anyone-signed-in` comes next for a person, then `asker`. On
  `:acts`, `asker` comes first (`:holder`), then everyone (`:visitor`), so
  a member of an open lane is never mistaken for a visitor.

  On `[:held holder]`, the holder's own runs come last, marked `:held`:
  its run for any sitting, and the run of `session` only when the holder
  is the asker, since a sitting is the asker's. An asker who is not the
  holder has the runs of `:see` before them, so she is told what another
  holds only in a lane that she may see; the holder is told with no test
  of seeing, since what it holds is its own."
  [question asker session]
  (let [sittings (if (and (some? asker) (some? session)) [nil session] [nil])
        runs-of (fn [holders match]
                  (for [h holders
                        s (if (and (= :anyone h) (nil? asker)) [nil] sittings)]
                    [h s match]))]
    (if (held-question? question)
      (let [holder (nth question 1)
            own (vec (for [s (if (= holder asker) sittings [nil])] [holder s :held]))]
        (if (= holder asker)
          own
          (into (holder-plan :see asker session) own)))
      (case question
        :see
        (cond
          (nil? asker) (vec (runs-of [:anyone] :yes))
          (= :person (act/party-kind asker)) (vec (runs-of [:anyone :anyone-signed-in asker] :yes))
          (act/author-party? asker) (vec (runs-of [asker] :yes))
          :else [])

        :acts
        (cond
          (nil? asker) (vec (runs-of [:anyone] :visitor))
          (= :person (act/party-kind asker)) (into (vec (runs-of [asker] :holder))
                                                   (runs-of [:anyone :anyone-signed-in] :visitor))
          (act/author-party? asker) (vec (runs-of [asker] :holder))
          :else [])

        []))))

(defn- depot-read
  [lane]
  [:fact (rows/place-key lane lane :softland.store/depot)])

(defn- acts-setting-read
  [lane]
  [:fact (rows/place-key lane lane :softland.store/who-may-read-acts)])

(defn- sees-under?
  "True when the permission whose chain these values are lets the asker see
  the lane, asked in this sitting. `values` is
  `softland.store.gate.chain/climb`'s, of a chain that is whole."
  [lane asker session values]
  (let [says (first values)]
    (boolean (and (chain/held-by? (:holder says) asker)
                  (= [:default-group lane] (:covers says))
                  (or (nil? (:session says)) (= session (:session says)))
                  (:see (chain/allows-now values))))))

(defn- holds?
  "True when what a permission says is held by this holder itself, covers
  the lane's default group, and is good in any sitting or in `sitting`, the
  one sitting whose run was read. `chain/held-by?` is not asked: a
  permission to everyone is not one that an agent holds."
  [lane holder sitting says]
  (and (= holder (:holder says))
       (= [:default-group lane] (:covers says))
       (or (nil? (:session says)) (= sitting (:session says)))))

(defn- held-entry
  "What a read of what is held says of one permission that stands. `values`
  is `softland.store.gate.chain/climb`'s, of a chain that is whole; `stamp`
  is the stamp of the permission's key in its holder's run, that of its
  give or of its latest change."
  [id values stamp]
  (let [says (first values)]
    (cond-> {:permission id
             :allows (chain/allows-now values)
             :given-by (:given-by says)
             :stamp stamp}
      (some? (:lent-from says)) (assoc :lent-from (:lent-from says))
      (some? (:session says)) (assoc :session (:session says)))))

(defn- finish-rights
  [state made? sees? standing-word]
  (assoc state
         :ids []
         :plan []
         :reads []
         :rights {:made? made? :sees? sees? :standing standing-word}
         :snapshot (cond-> {:standing standing-word :read-set (:read-set state)}
                     (contains? state :who-may-read-acts)
                     (assoc :who-may-read-acts (:who-may-read-acts state)))))

(defn- finish-held
  "The end of a read of what one holder holds: the permissions that stand,
  oldest first by the stamp of their key, and by id within one stamp. Its
  standing is `:held`. `:sees?` says that the asker was found to see the
  lane, which is asked only of an asker who is not the holder."
  [state]
  (let [held (vec (sort-by (juxt :stamp (comp str :permission)) (:held state)))
        holder (nth (:question state) 1)]
    (-> (finish-rights state true (not= holder (:asker state)) :held)
        (assoc-in [:snapshot :held] held))))

(defn- advance-rights
  "Walks candidate permissions and remaining holder runs until a standing
  permission answers the question, a row or holder run must be read next, a
  bound is hit, or nothing is left. In a holder's runs that are marked
  `:held` it does not stop at a permission that stands: it walks every id,
  and keeps each that the holder holds."
  [state]
  (loop [{:keys [lane question asker session ids plan seen-ids cut-chain? rows match-standing] :as st} state]
    (if-let [id (first ids)]
      (cond
        (and (not (contains? seen-ids id))
             (<= max-holder-permissions (count seen-ids)))
        (finish-rights st true false :too-many-permissions)

        :else
        (let [seen-ids (conj seen-ids id)
              st (assoc st :seen-ids seen-ids)
              {:keys [values wants whole?]} (chain/climb lane id rows)
              chain-cut? (and (not wants) (not whole?) (<= chain/max-lent-depth (count values)))]
          (cond
            wants
            (assoc st :ids ids :reads [[:fact wants]])

            (= :held match-standing)
            (let [holder (nth question 1)
                  sitting (when (= holder asker) session)]
              (recur (cond-> (assoc st
                                    :ids (subvec ids 1)
                                    :cut-chain? (or cut-chain? chain-cut?))
                       (and whole? (holds? lane holder sitting (first values)))
                       (update :held conj (held-entry id values (get (:stamps st) id))))))

            ;; She may see the lane: what the holder holds is read next, its
            ;; runs counted anew under the bound.
            (and whole? (sees-under? lane asker session values) (held-question? question))
            (recur (assoc st
                          :ids []
                          :plan (filterv #(= :held (nth % 2)) plan)
                          :match-standing :held
                          :seen-ids #{}
                          :cut-chain? false))

            (and whole? (sees-under? lane asker session values))
            (finish-rights st true true match-standing)

            :else
            (recur (assoc st
                          :ids (subvec ids 1)
                          :cut-chain? (or cut-chain? chain-cut?))))))
      (if-let [[holder sitting next-match] (first plan)]
        (if (and (= :held next-match) (= :yes match-standing))
          ;; The runs of seeing are all read, and none let her see.
          (finish-rights st true false (if cut-chain? :too-many-permissions :may-not-see))
          (let [[from to] (rows/by-holder-run lane holder sitting)]
            (assoc st
                   :match-standing next-match
                   :plan (subvec plan 1)
                   :reads [[:holders from to]])))
        (cond
          cut-chain? (finish-rights st true false :too-many-permissions)
          (= :held match-standing) (finish-held st)
          :else (finish-rights st true false (if (= :acts question) :outside :may-not-see)))))))

(defn rights-begin
  "The read of an asker's rights in a lane, as a walk in steps, like the
  walk of a gate (`softland.store.gate.walk`): `rights-reads` says what it
  wants read now, `rights-resume` takes what those reads gave, and when it
  wants nothing `rights` and `rights-snapshot` say what she holds and which
  rows and holder runs the answer rests on.

  `question` is `:see` (default in the 3-argument form), `:acts`, or
  `[:held holder]`. `asker` is nil for one who is not signed in; `session`
  is the sitting that she asks in, or nil.

  A read is `[:fact key]`, a row of the facts, or `[:holders from to]`, a
  run of the order by holder, `to` not in it, which gives `{key stamp}`."
  ([lane asker session]
   (rights-begin lane :see asker session))
  ([lane question asker session]
   (let [effective-session (when (some? asker) session)]
     (cond-> {:lane lane
              :question question
              :asker asker
              :session effective-session
              :stage :depot
              :reads (if (= :acts question)
                       [(depot-read lane) (acts-setting-read lane)]
                       [(depot-read lane)])
              :plan (holder-plan question asker effective-session)
              :ids []
              :match-standing nil
              :seen-ids #{}
              :cut-chain? false
              :rows {}
              :read-set {}}
       (held-question? question) (assoc :held [] :stamps {})))))

(defn rights-reads
  "What the read of an asker's rights wants read now. Empty when it is
  done."
  [state]
  (:reads state))

(defn rights-resume
  "Takes the state and a map from each read that `rights-reads` named to
  what it gave. Gives the state after."
  [{:keys [lane question] :as state} got]
  (case (:stage state)
    :depot
    (let [read (depot-read lane)
          row (get got read)
          state (assoc state :read-set (assoc (:read-set state) read (:stamp row)))]
      (if (nil? row)
        (finish-rights state false false (cond (= :acts question) :outside
                                               (held-question? question) :not-made
                                               :else :may-not-see))
        (let [state (if (= :acts question)
                      (let [s-read (acts-setting-read lane)
                            s-row (get got s-read)]
                        (-> state
                            (update :read-set assoc s-read (:stamp s-row))
                            (assoc :who-may-read-acts (who-may-read-acts {(second s-read) s-row} lane))))
                      state)]
          (advance-rights (assoc state :stage :walk)))))

    :walk
    (let [[which a b :as read] (first (:reads state))]
      (case which
        :holders
        (let [run-map (clean-holder-run a b (get got read))
              state (assoc state :read-set (assoc (:read-set state) read run-map))]
          (if (< max-holder-permissions (count run-map))
            (finish-rights state true false :too-many-permissions)
            (let [new-ids (into []
                                (comp (keep rows/permission-of-by-holder-key)
                                      (remove (:seen-ids state))
                                      (distinct))
                                (sort (keys run-map)))
                  state (cond-> state
                          (= :held (:match-standing state))
                          (update :stamps into
                                  (keep (fn [[k stamp]]
                                          (when-let [id (rows/permission-of-by-holder-key k)] [id stamp])))
                                  run-map))]
              (advance-rights (assoc state :ids new-ids)))))

        :fact
        (let [raw-row (get got read)
              state (-> state
                        (update :rows assoc a (rows/read-as-a-permission raw-row))
                        (update :read-set assoc read (:stamp raw-row)))]
          (advance-rights state))))))

(defn rights
  "An asker's rights in a lane, `{:made? :sees? :standing}`, for a read that
  is done; nil for one that is not."
  [state]
  (:rights state))

(defn rights-snapshot
  "`{:standing ... :read-set ...}` as returned by the `lane-rights` query
  topology (`CONTRACT.md` §2.4), for a read that is done; nil for one that
  is not. A read of what one holder holds has the standing `:held`, with
  the list under `:held`, or `:may-not-see`, `:not-made` or
  `:too-many-permissions` and no list."
  [state]
  (:snapshot state))

(defn standing
  "Is a lane made, and may this asker see it. The one function of who may
  see a lane. `rights` is `rights`'s, or nil while they are not known.
  `:system` is a party like any other: it sees what it holds."
  [rights]
  (cond
    (nil? rights) :not-known-yet
    (= :too-many-permissions (:standing rights)) :too-many-permissions
    (not (:made? rights)) :not-made
    (:sees? rights) :yes
    :else :may-not-see))

(defn meaning-standing
  "The standing that a meaning of `meaning` holds, as `standing` gives it;
  nil for nil, a source that is no rights source."
  [meant]
  (cond
    (nil? meant) nil
    (= :not-known-yet meant) :not-known-yet
    (not (:made? meant)) :not-made
    (:sees? meant) :yes
    :else :may-not-see))

(defn in-order
  "The lanes that a read looks through, nearest first, each once; nil while
  the list cannot be said yet.

  For `:from-lane` s: s, then the lanes of s's builds-on fact, and no
  further: the lists of those lanes are not read. When she may not see s,
  or s is not made: s alone, since the list is a fact of a lane that she
  may not see, and the read does not use it."
  [query start-own-rows start-standing]
  (if-let [given (:lanes query)]
    (vec (distinct given))
    (let [start (:from-lane query)]
      (case start-standing
        :yes (vec (distinct (cons start (builds-on start-own-rows start))))
        (:may-not-see :not-made) [start]
        nil))))

(defn home
  "The lane that a read starts from. It is read from the query alone, so it
  is the same in every round of a read and for as long as a read is kept
  live, whatever the tables hold: a home that is not made, or that the
  asker may not see, is the home all the same.

  The home says where a microbatch lane is read, and nothing else
  (`softland.store.read-path.sources`)."
  [query]
  (or (:from-lane query) (first (:lanes query))))

(defn left-out
  "What an answer says of a lane that gave nothing. `why` is `:may-not-see`
  or `:not-made` (`softland.store.read-path.words/left-out-words`)."
  [lane why]
  {:lane lane :why why})

(defn held-answer
  "The answer of a read of what one holder holds in `lane`, made of what
  `lane-rights` gave for it; nil for a snapshot that holds no answer, past
  the bound or of another question. A lane that the asker may not see, or
  that is not made, is left out, and nothing is said to be held there."
  [lane snapshot]
  (case (:standing snapshot)
    :held {:lanes [lane] :left-out [] :held (:held snapshot)}
    (:may-not-see :not-made) {:lanes [lane] :left-out [(left-out lane (:standing snapshot))] :held []}
    nil))

(defn meaning
  "What a lane's own rows and the asker's standing in it mean for one query,
  as a value that `=` compares. `rights-or-standing` is `rights`'s map or a
  standing word (`:yes`, `:may-not-see`, `:not-made`, `:not-known-yet`). The
  list that the lane builds on, and the stamp of the asked key's mark, are
  in it only when she may see the lane.

  A reader that is kept live compares the meaning before and after a
  change. A list or a mark that is written in a lane that she may not see
  means the same: not even an answer that says what it said is given,
  which would tell her that something of that lane was written."
  [query lane own-rows rights-or-standing]
  (let [st (if (keyword? rights-or-standing)
             rights-or-standing
             (standing rights-or-standing))]
    (if (or (nil? own-rows) (nil? st) (= :not-known-yet st) (= :too-many-permissions st))
      :not-known-yet
      (let [made? (not= :not-made st)
            seen? (= :yes st)
            [word k] (:asks query)]
        (cond-> {:made? made?
                 :sees? seen?}
          (and seen? (= lane (:from-lane query)))
          (assoc :builds-on (builds-on own-rows lane))

          (and seen? (= :points-at word))
          (assoc :marked-since (marked-since own-rows lane k)))))))

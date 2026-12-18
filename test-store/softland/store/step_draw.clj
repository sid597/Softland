(ns softland.store.step-draw
  "Histories for sentence 15 of brief H (`softland.store.step-conform`),
  drawn so that the store's form can write each of their acts: in the
  harness's own form (`softland.compare.conform.text`), so that the machine
  reads the same text.

  Three groups, each from one seed:

  - `:lane`, a lane already made: rows, permissions given, lent, narrowed
    and ended, limits, voices and the acts they are for, challenges, \"I am
    here\", removals by silence, the close; a cover of one exact act, put on
    a permission at once or by narrowings, one after another or several in
    one act, a narrowing that names another part among them, and then the
    act, another, and the act again (`cover-steps`); a removal by silence
    that starts an \"I am here\" beside its owner state, in either order, in
    an open and in a closed lane (`silence-steps`); voices given under a
    state that another has replaced, where a voice dies with its state and
    where it does not (`old-voice-steps`);
  - `:making`, a lane not made yet: its making act by a person or by her
    agent, and what comes after, the draft's acts among them;
  - `:base`, the base from its first act: the policy's pieces by T and by a
    hand, rights to make lanes, agents, keys, leaves.

  An act is drawn as one that should be taken, on the line as it would be
  if every sound act before it was taken; about one in five then gets one
  flaw. What is drawn decides nothing: both sides judge each act, and only
  the machine's answer is held against the step's."
  (:require [clojure.string :as str]
            [softland.compare.conform.gen :as g]
            [softland.compare.conform.text :as t]
            [softland.store.gate.voices :as voices]))

;; ------------------------------------------------------------- the pieces

(def names-its-holder
  "The harness's kinds whose holder is what the act gives (D9)."
  (into voices/names-its-holder [:key :vault]))

(defn content-of
  "What a voice for `act`, sent by `who`, agrees to, as the machine writes it
  (`contentOf`, D9): a start held by the sender has the one placeholder
  holder, but for a kind whose holder is what the act gives."
  [act who]
  {:place (:place act)
   :starts (mapv (fn [st] (-> st (update :payload second)
                              (cond-> (and (= who (:holder st)) (not (names-its-holder (:kind st)))) (assoc :holder :system))))
                 (:starts act))
   :ends (vec (:ends act))})

(defn- start [m] (dissoc (g/item m) :stamp))

(defn- n-of [p] (t/party-n p))

(defn- her-key [line who] (when (t/person? who) (get (:keys-now line) who)))

(defn- base-act
  "An act with nothing in it. `line` holds the clock, the lane's number and
  the way she comes through."
  [{:keys [clock lane base-points editions way] :as line} r n who place]
  (cond-> {:n n :id [:picked who (+ 5000 n)] :who who :way way :at 0
           :key (when (or (= :fixed place) (g/chance r 0.3)) (her-key line who))
           :place place
           :stamp {:base (g/between r 0 base-points) :edition (g/between r 0 editions) :time clock}
           :stands [] :ends [] :cause nil :starts []}
    (pos? lane) (assoc-in [:id 3] lane)))

(defn- live [line kinds]
  (filter #(and (kinds (:kind %)) (g/standing? (:items line) (:ended line) (:id %))) (:items line)))

(defn- rights-on [line part pred]
  (filter #(let [rt (g/right-of % part)] (and rt (pred rt))) (live line #{:ownership :given :lent})))

(defn- seat-of [line p]
  (let [[_ os] (g/current-state (:items line))]
    (some (fn [s] (when (= p (t/person (:person s))) (g/by-id (:items line) (:id s)))) (:seats os))))

(defn- owners [line]
  (let [[_ os] (g/current-state (:items line))] (keep #(seat-of line (t/person (:person %))) (:seats os))))

(defn- who-holds
  "A sender who can stand on `it`: its holder, or any person for everyone's."
  [r line it]
  (if (= :everyone (:holder it)) (g/pick r (filter t/person? (:parties line))) (:holder it)))

;; --------------------------------------------------- acts that take T, and voices

(defn- some-voice-settings
  "Law 53's settings of an owner state, drawn: in half of them a voice
  outlives the state it was given under."
  [r]
  {:dies-with-state (g/chance r 0.5) :taken-back (g/chance r 0.7) :lent (g/chance r 0.2)})

(defn- owner-target
  "An owner act from the current state, as {:place :starts :ends}, and
  whether it is a removal by silence. `fresh` is the first id it may start;
  `wanted` the kind of change, drawn when nil."
  [r line who fresh & [wanted]]
  (let [[sid os] (g/current-state (:items line))
        seats (:seats os)
        out (map :person seats)
        new-person (g/pick r (remove (set out) (map n-of (filter t/person? (:parties line)))))
        kinds (cond-> {:settings 2 :weights 1}
                (< 1 (count seats)) (assoc :drop 2)
                (and new-person (< (count seats) 4)) (assoc :add 3)
                (and (:timer os) (seq (:challenged line))) (assoc :silence 8))
        kind (if (contains? kinds wanted) wanted (g/weighted r kinds))
        state (fn [os'] (start {:id fresh :kind :ownerstate :holder who :payload [:body [:owners os']] :slot [0 0] :replaces sid}))
        T-for (fn [ss] (or (g/lawful-T r ss) (:T os)))]
    (case kind
      :settings {:place :fixed :ends [] :starts [(state (case (g/between r 0 3)
                                                          0 (assoc os :timer (g/between r 1 9))
                                                          1 (assoc os :T (T-for seats))
                                                          2 (update os :signatures not)
                                                          3 (assoc os :voice (some-voice-settings r))))]}
      :weights (let [ss (mapv #(assoc % :weight (g/between r 1 3)) seats)]
                 {:place :fixed :ends [] :starts [(state (assoc os :seats ss :T (T-for ss)))]})
      :drop (let [d (g/pick r seats) ss (vec (remove #{d} seats))]
              {:place :fixed :ends [(:id d)] :starts [(state (assoc os :seats ss :T (T-for ss)))]})
      :add (let [ss (conj (vec seats) {:id (inc fresh) :person new-person :weight (g/between r 1 2)})]
             {:place :fixed :ends []
              :starts [(start {:id (inc fresh) :kind :ownership :holder (t/person new-person)})
                       (state (assoc os :seats ss :T (T-for ss)))]})
      :silence (let [gone (set (filter (:challenged line) out))
                     gone (if (= (count gone) (count seats)) (disj gone (first gone)) gone)
                     ss (vec (remove #(gone (:person %)) seats))]
                 {:place :fixed :ends (mapv :id (filter #(gone (:person %)) seats)) :silent? true
                  :starts [(state (assoc os :seats ss :T (min (:T os) (reduce + (map :weight ss)))))]}))))

(defn- policy-target
  "An act of the base that takes T beside the owner act, as {:place :starts
  :ends}."
  [r line who fresh]
  (let [piece (fn [k v & [slot]] {:place :policy :ends [] :starts [(start {:id fresh :kind k :holder who :payload [:body [:num v]] :slot slot})]})
        p (g/pick r [2 3])
        ways (live line #{:signinway}) keys (remove #(= who (:holder %)) (live line #{:key})) leaves (live line #{:keyleave})]
    (case (g/weighted r (cond-> {:way 2 :cap 1 :lendmax 1 :lanesby 2 :hand 3 :leave 3}
                          (< 1 (count ways)) (assoc :end-way 2) (seq keys) (assoc :end-key 3) (seq leaves) (assoc :end-leave 1)))
      :way (piece :signinway (+ 20 (count (:items line))))
      :cap (piece :cap (g/between r 1 6) [0 0])
      :lendmax (piece :lendmax (g/between r 1 3) [0 0])
      :lanesby (piece :lanesby (g/between r 0 1) [0 0])
      :hand {:place :policy :ends [] :starts [(start {:id fresh :kind :hand :holder (t/person p)
                                                      :payload [:body [:piece (g/pick r [:signinway :cap :lendmax :lanesby])]]})]}
      :leave {:place [:rec p] :ends [] :starts [(start {:id fresh :kind :keyleave :holder (t/person p)})]}
      :end-way {:place :policy :starts [] :ends [(:id (g/pick r (rest ways)))]}
      :end-key (let [k (g/pick r keys)] {:place (:place k) :starts [] :ends [(:id k)]})
      :end-leave (let [k (g/pick r leaves)] {:place (:place k) :starts [] :ends [(:id k)]}))))

(defn- target [r line who fresh]
  (cond (and (:base? line) (g/chance r 0.75)) (policy-target r line who fresh)
        (and (not (:base? line)) (g/chance r 0.12) (seq (live line #{:lane}))) {:place :fixed :starts [] :ends [(:id (first (live line #{:lane})))]}
        :else (owner-target r line who fresh)))

(defn- states-of-line
  "The ids of the owner states the line has had, the earliest first."
  [line]
  (mapv :id (filter #(= :ownerstate (:kind %)) (:items line))))

(defn- t-steps
  "What an act that takes T needs, as acts not numbered yet: a voice from
  each owner who agrees, and the act by one who may be none of them.
  `:target`, `:sender` and `:agree` say the act, who sends it and the
  ownerships whose owners agree; `:under` the state each voice is given
  under, by default the current one; `:time` how long after the last voice
  the act is sent."
  [r line n & [{:keys [under time] :or {time 0} :as given}]]
  (let [[sid _] (g/current-state (:items line))
        os (owners line)
        fresh (+ 20000 (* 10 n))
        sender (or (:sender given)
                   (if (and (:base? line) (g/chance r 0.4)) (g/pick r (filter t/person? (:parties line))) (:holder (g/pick r os))))
        tg (if-let [f (:target given)] (f sender fresh) (target r line sender fresh))
        content (content-of tg sender)
        agree (cond (:agree given) (:agree given)
                    (:silent? tg) (remove #(some #{(:id %)} (:ends tg)) os)
                    (g/chance r 0.75) os
                    :else (g/some-of r 0.6 os))
        voices (map-indexed (fn [i o]
                              (fn [line n]
                                (assoc (base-act line r n (:holder o) :fixed) :stands [(:id o)]
                                       :starts [(start {:id (+ fresh 100000 i) :kind :voice :holder (:holder o)
                                                        :payload [:names content (if under (under o) sid)] :src (:id o) :hangs true})])))
                            agree)]
    (concat voices
            [(fn [line n]
               (-> (merge (base-act line r n sender (:place tg)) (select-keys tg [:starts :ends])
                          {:stands (into (vec (cons sid (map-indexed (fn [i _] (+ fresh 100000 i)) agree))) (:stands tg))
                           :key (her-key line sender)})
                   (update-in [:stamp :time] + time)))])))

(defn- silence-steps
  "A removal by silence from its challenge on: in some the lane is closed
  first; the voices of those who remain; then the act, which starts the owner
  state alone, or an \"I am here\" of its sender before or after it (law 21,
  the machine's `bySilence`: one start). Nothing where the timer is off."
  [r line _n]
  (let [[sid os] (g/current-state (:items line))
        seats (:seats os)]
    (when (and (:timer os) (< 1 (count seats)) (not (:base? line)))
      (let [gone (g/pick r seats)
            stay (vec (remove #{gone} seats))
            by (t/person (:person (g/pick r stay)))
            own #(some (fn [o] (when (= % (:holder o)) o)) (owners line))
            here (g/pick r [:none :before :after :before :after])
            removal (fn [who fresh]
                      (let [state (start {:id fresh :kind :ownerstate :holder who :slot [0 0] :replaces sid
                                          :payload [:body [:owners (assoc os :seats stay :T (min (:T os) (reduce + (map :weight stay))))]]})
                            mark (start {:id (inc fresh) :kind :here :holder who})]
                        {:place :fixed :ends [(:id gone)]
                         :stands (if (= :none here) [] [(:id (own who))])
                         :starts (case here :none [state] :before [mark state] :after [state mark])}))
            open (first (live line #{:lane}))
            close (fn [line n]
                    (t-steps r line n {:sender by :agree (owners line)
                                       :target (fn [_ _] {:place :fixed :starts [] :ends [(:id open)]})}))
            challenge (fn [line n]
                        (assoc (base-act line r n by :fixed) :stands [(:id (own by))]
                               :starts [(start {:id (+ 30000 (* 10 n)) :kind :challenge :holder by
                                                :payload [:body [:person (:person gone)]]})]))
            remove-her (fn [line n]
                         (t-steps r line n {:sender by :target removal :time (+ (:timer os) (g/between r 0 2))
                                            :agree (filterv #(not= (:id gone) (:id %)) (owners line))}))]
        (when (and (own by) (own (t/person (:person gone))))
          (concat (when (and open (g/chance r 0.5)) [close]) [challenge remove-her]))))))

(defn- old-voice-steps
  "Voices given under a state that another has replaced: an owner act seats
  one more owner; then an act that takes T, for which she and the others
  speak, each voice given under the state before hers or under the current
  one (law 53, `:dies-with-state`)."
  [r line n]
  (let [[sid os] (g/current-state (:items line))]
    (when (and os (< (count (:seats os)) 4))
      (let [by (:holder (g/pick r (owners line)))
            add (fn [line n] (t-steps r line n {:sender by :agree (owners line) :target (fn [who fresh] (owner-target r line who fresh :add))}))
            then (fn [line n]
                   (let [now (owners line)]
                     (when (seq now)
                       (t-steps r line n {:agree (if (g/chance r 0.8) now (g/some-of r 0.7 now))
                                          :under (fn [_] (if (g/chance r 0.7) sid (peek (states-of-line line))))}))))]
        (when by [add then])))))

;; ------------------------------------------------------------ the other acts

(defn- row-step [r {:keys [parts] :as line} n]
  (let [part (g/pick r parts)
        src (or (g/pick r (rights-on line part :write)) (g/pick r (rights-on line part some?)))]
    (when src
      (let [who (who-holds r line src) cell [1 (g/between r 1 2)]
            earlier (filter #(and (= :row (:kind %)) (= [:part part] (:place %)) (= cell (:slot %))) (:items line))
            two? (g/chance r 0.15)
            row (fn [id cell replaces]
                  (start {:id id :kind :row :holder who :slot cell :src (:id src) :replaces replaces
                          :payload [:body [:row (if (g/chance r 0.85) [:value (g/between r 0 9)] (g/pick r [:hide :inherit])) nil nil]]}))]
        (assoc (base-act line r n who [:part part]) :stands [(:id src)]
               :starts (cond-> [(row (+ 30000 (* 10 n)) cell
                                     (when (and (seq earlier) (g/chance r 0.6)) (:id (if (g/chance r 0.7) (last earlier) (g/pick r earlier)))))]
                         two? (conj (row (+ 30001 (* 10 n)) [1 (- 3 (second cell))] nil))))))))

(defn- right-step
  "A permission given, to everyone among them, or lent."
  [r {:keys [parts parties] :as line} n]
  (let [part (g/pick r parts)
        src (or (g/pick r (rights-on line part :give)) (g/pick r (rights-on line part some?)))]
    (when src
      (let [who (who-holds r line src)
            rt (g/right-of src part)
            kind (if (or (:hangs src) (g/chance r 0.5)) :lent :given)
            to (if (= :given kind)
                 (if (and (= :ownership (:kind src)) (g/chance r 0.3)) :everyone (or (g/pick r (remove #{who} (filter t/person? parties))) who))
                 (g/pick r parties))]
        (assoc (base-act line r n who [:part part]) :stands [(:id src)]
               :starts [(start {:id (+ 30000 (* 10 n)) :kind kind :holder to :src (:id src) :hangs (= :lent kind)
                                :payload [:body [:right (if (g/chance r 0.1) (g/wider r rt) (g/narrower r rt))]]})])))))

(defn- own-id
  "The id of the i-th item an act starts, as the machine makes it: two acts
  that say the same then say it in the same words."
  [act i]
  (str (t/act-id-text (:id act)) "#" i))

(defn- with-own-ids
  "`a`, whose id a flaw may have changed from that of `was`, with the items
  it starts named from its own id again: the store names no item from the id
  of another act (law 54)."
  [was a]
  (let [old (str (t/act-id-text (:id was)) "#") new (str (t/act-id-text (:id a)) "#")
        own #(if (and (string? %) (str/starts-with? % old)) (str new (subs % (count old))) %)]
    (update a :starts (fn [ss] (mapv #(update % :id own) ss)))))

(defn- cover-steps
  "A permission and covers of one exact act (laws 26, 29): it is given or
  lent, part-wide or at once on one act to come; then narrowed, by one act
  for each narrowing or by one act for all, to that act, to a second one,
  back to the whole part, to another part, the rights kept, taken or asked
  for again; then its holder sends another act, the act, the second one, and
  the act again, in some order."
  [r {:keys [parts parties] :as line} n]
  (when-let [own (g/pick r (owners line))]
    (let [part (g/pick r parts)
          by (:holder own)
          q (or (g/pick r (remove #{by} (filter t/person? parties))) by)
          all {:see true :write true :give true}
          half {:see (g/chance r 0.8) :write (g/chance r 0.8) :give (g/chance r 0.5)}
          none {:see false :write false :give false}
          first-cover (g/weighted r {:part 5 :act 2})
          covers (g/pick r [[:act] [:act :act] [:act :second] [:act :part] [:act :part] [:act :second :part]
                            [:part :act] [:part :part] [:part :part] [:elsewhere] [:elsewhere] [:elsewhere :part]
                            [:part :elsewhere] [:act :elsewhere] []])
          narrowings (vec (map-indexed (fn [i c] [c (cond (and (zero? i) (< 1 (count covers)) (g/chance r 0.4)) none
                                                          (g/chance r 0.6) all
                                                          :else half)])
                                       covers))
          one-act? (g/chance r 0.5)
          who (g/pick r [:giver :holder])
          writes (g/shuffle-with r (cond-> [:act] (some #{:second} covers) (conj :second)
                                     (g/chance r 0.7) (conj :other) (g/chance r 0.5) (conj :act)))
          plan (vec (concat [[:permission]]
                            (if one-act? (when (seq narrowings) [[:narrow narrowings]]) (map (fn [x] [:narrow [x]]) narrowings))
                            (map (fn [w] [:write w]) writes)))
          number (fn [w] (+ n (.indexOf ^java.util.List plan [:write w])))
          id (+ 30000 (* 10 n))
          kind (g/pick r [:given :lent])
          right (fn [c rights]
                  (merge rights (case c
                                  :part {:part part}
                                  :elsewhere {:part (or (g/pick r (remove #{part} parts)) 77)}
                                  (:act :second) {:part part :exact (number c)})))
          cell {:act [1 1] :second [1 2] :other [1 (g/between r 1 2)]}
          value {:act (g/between r 0 9) :second (g/between r 0 9) :other (+ 10 (g/between r 0 9))}]
      (map-indexed
       (fn [step [what x]]
         (fn [line n]
           (case what
             :permission
             (assoc (base-act line r n by [:part part]) :stands [(:id own)]
                    :starts [(start {:id id :kind kind :holder q :src (:id own) :hangs (= :lent kind)
                                     :payload [:body [:right (right first-cover all)]]})])
             :narrow
             (assoc (base-act line r n (if (= :giver who) by q) [:part part]) :stands (if (= :giver who) [(:id own)] [])
                    :starts (vec (map-indexed (fn [i [c rights]]
                                                (start {:id (+ 30000 (* 10 n) i) :kind :narrowing :holder q :src id
                                                        :payload [:body [:right (right c rights)]]}))
                                              x)))
             :write
             (let [act (base-act line r n q [:part part])]
               (assoc act :stands [id]
                      :starts [(start {:id (own-id act 0) :kind :row :holder q :slot (cell x) :src id
                                       :payload [:body [:row [:value (value x)] nil nil]]})])))))
       plan))))

(defn- takes-away-step
  "A permission narrowed or ended, by its holder, by who gave or lent it, or
  by an owner; a voice taken back."
  [r line n]
  (let [it (g/pick r (live line #{:given :lent :voice}))]
    (when it
      (let [src (g/by-id (:items line) (:src it))
            own (g/pick r (owners line))
            [who stands] (case (if (= :voice (:kind it)) 0 (g/between r 0 2))
                           0 [(who-holds r line it) (if (g/chance r 0.7) [] [(:id it)])]
                           1 [(who-holds r line src) [(:id src)]]
                           2 [(:holder own) [(:id own)]])
            rt (when (not= :voice (:kind it)) (second (second (:payload it))))
            act (assoc (base-act line r n who (:place it)) :stands stands)]
        (if (and rt (g/chance r 0.5))
          (assoc act :starts [(start {:id (+ 30000 (* 10 n)) :kind :narrowing :holder (:holder it) :src (:id it)
                                      :payload [:body [:right (g/narrower r rt)]]})])
          (assoc act :ends [(:id it)]))))))

(defn- mark-step
  "An \"I am here\", a challenge, or both, of one owner."
  [r line n]
  (when-let [o (g/pick r (owners line))]
    (let [others (remove #{o} (owners line))
          here (start {:id (+ 30000 (* 10 n)) :kind :here :holder (:holder o)})
          against (when-let [x (g/pick r others)]
                    (start {:id (+ 30001 (* 10 n)) :kind :challenge :holder (:holder o) :payload [:body [:person (n-of (:holder x))]]}))]
      (assoc (base-act line r n (:holder o) :fixed) :stands [(:id o)]
             :starts (cond (nil? against) [here] (g/chance r 0.7) [against] (g/chance r 0.8) [here] :else [here against])))))

(defn- limit-step [r {:keys [parts] :as line} n]
  (when-let [o (g/pick r (owners line))]
    (assoc (base-act line r n (:holder o) [:part (g/pick r parts)]) :stands [(:id o)]
           :starts [(start {:id (+ 30000 (* 10 n)) :kind :limit :holder (:holder o) :slot [0 0] :payload [:body [:num (g/between r 0 4)]]})])))

(defn- empty-step [r {:keys [parts parties] :as line} n]
  (base-act line r n (g/pick r parties) (if (g/chance r 0.7) [:part (g/pick r parts)] :fixed)))

(defn- again-step
  "An act sent before, the same thing or another under its id."
  [r line n]
  (when-let [a (g/pick r (:sent line))]
    (let [again (assoc a :n n :stamp (:stamp (base-act line r n (:who a) (:place a))) :at (g/between r 0 3))]
      (if (g/chance r 0.6)
        again
        (update again :stands #(if (seq %) (vec (rest %)) (vec (keep :id (take 1 (:items line))))))))))

;; ------------------------------------------------------- the base's own acts

(defn- key-step
  "Keys in a person's record: a first one, a further one, one revoked, one
  put in another's place."
  [r line n]
  (let [p (g/pick r (filter t/person? (:parties line)))
        hers (filter #(= p (:holder %)) (live line #{:key}))
        id (+ 30000 (* 10 n))
        key (start {:id id :kind :key :holder p :payload [:body [:num (+ 1000 n)]]})
        act (assoc (base-act line r n p [:rec (n-of p)]) :key (her-key line p))]
    (cond (empty? hers) (assoc act :starts [key] :key nil)
          (g/chance r 0.4) (assoc act :starts [key])
          (g/chance r 0.6) (assoc act :ends [(:id (g/pick r hers))])
          :else (assoc act :starts [key] :ends [(:id (g/pick r hers))]))))

(defn- maker-step
  "A right to make lanes: given by an owner, lent by its holder to her
  agent, ended."
  [r line n]
  (let [o (first (owners line)) id (+ 30000 (* 10 n))
        makers (live line #{:maker})
        lends (filter #(= [:body [:none]] (:payload %)) (live line #{:lent}))
        p (g/pick r (filter t/person? (:parties line)))
        m (g/pick r makers)]
    (cond (or (nil? m) (g/chance r 0.3))
          (assoc (base-act line r n (:holder o) [:rec (n-of p)]) :stands [(:id o)]
                 :starts [(start {:id id :kind :maker :holder p})])
          (g/chance r 0.6)
          (assoc (base-act line r n (:holder m) (:place m)) :stands [(:id m)]
                 :starts [(start {:id id :kind :lent :holder (or (some (fn [[ag q]] (when (= q (:holder m)) ag)) (:agent-of line)) :agent.9)
                                  :src (:id m) :hangs true})])
          (and (seq lends) (g/chance r 0.5))
          (let [l (g/pick r lends) up (g/by-id (:items line) (:src l))
                [who stands] (g/pick r [[(:holder l) []] [(:holder up) [(:id up)]] [(:holder o) [(:id o)]]])]
            (assoc (base-act line r n who (:place l)) :ends [(:id l)] :stands stands))
          (g/chance r 0.5) (assoc (base-act line r n (:holder m) (:place m)) :ends [(:id m)])
          :else (assoc (base-act line r n (:holder o) (:place m)) :ends [(:id m)] :stands [(:id o)]))))

(defn- agent-step
  "A person records her agent, or ends the record."
  [r line n]
  (let [ag (g/pick r [:agent.9 :agent.10])
        owner (or (get (:agent-of line) ag) (g/pick r (filter t/person? (:parties line))))
        kept (g/pick r (live line #{:agentof}))]
    (if (and kept (g/chance r 0.4))
      (assoc (base-act line r n (t/person (second (:place kept))) (:place kept)) :ends [(:id kept)])
      (assoc (base-act line r n owner [:rec (n-of owner)])
             :starts [(start {:id (+ 30000 (* 10 n)) :kind :agentof :holder ag})]))))

(defn- hand-step
  "A piece of the policy changed by one who holds its hand."
  [r line n]
  (when-let [h (g/pick r (live line #{:hand}))]
    (let [k (second (second (:payload h)))
          way (g/pick r (rest (live line #{:signinway})))
          act (assoc (base-act line r n (:holder h) :policy) :stands [(:id h)])]
      (cond (g/chance r 0.2) (assoc act :ends [(:id h)])
            (and (= :signinway k) way (g/chance r 0.4)) (assoc act :ends [(:id way)])
            :else (assoc act :starts [(start {:id (+ 30000 (* 10 n)) :kind k :holder (:holder h)
                                              :payload [:body [:num (if (= :signinway k) (+ 40 n) (g/between r 1 3))]]
                                              :slot (when (not= :signinway k) [0 0])})])))))

;; ----------------------------------------------------------------- the flaws

(defn- flaw
  "One flaw an act should be refused for."
  [r line a]
  (let [other (g/pick r (remove #{(:who a)} (:parties line)))
        starts? (seq (:starts a))
        ;; the store's form names an id once (`act/rules`)
        unnamed (fn [ids named] (g/pick r (remove (set named) ids)))]
    (case (g/between r 0 11)
      ;; another sends it: what it stands on is not hers
      0 (let [own? #(= (:who a) (:holder %))
              lane (get (:id a) 3)]
          (if (and other (not-any? #(#{:voice :challenge :here :agentof} (:kind %)) (:starts a)))
            (-> a (assoc :who other :id (cond-> [:picked other (nth (:id a) 2)] lane (conj lane)) :key (her-key line other))
                (update :starts (fn [ss] (mapv #(cond-> % (and (own? %) (#{:row :ownerstate :limit :key :signinway :cap :lendmax :lanesby} (:kind %))) (assoc :holder other)) ss))))
            a))
      1 (update a :stands #(vec (rest %)))
      2 (if-let [id (unnamed (map :id (:items line)) (:stands a))] (update a :stands conj id) a)
      3 (update a :stands conj 998)
      4 (update a :ends conj (unnamed (into [999] (map :id (:items line))) (:ends a)))
      5 (assoc a :place (g/pick r (remove #{(:place a)} [:fixed [:part 5] [:part 77] :policy [:rec 1]])))
      6 (assoc a :way 9)
      7 (assoc a :key (when (and (nil? (:key a)) (t/person? (:who a))) 99))
      ;; an id that is not the sender's, or was made for another lane
      8 (if (and other (g/chance r 0.5))
          (assoc-in a [:id 1] other)
          (assoc-in a [:id 3] (+ 2 (:lane line))))
      ;; two items into one slot, or a second mark
      9 (if starts?
          (update a :starts conj (update (last (:starts a)) :id #(if (number? %) (+ 5 %) (own-id a (count (:starts a))))))
          a)
      ;; a right that is not the sender's to pass, an owner state that is not lawful
      10 (update a :starts (fn [ss] (mapv (fn [st]
                                            (let [[k x] (when (= :body (first (:payload st))) (second (:payload st)))]
                                              (cond (= :right k) (assoc-in st [:payload 1 1] (assoc x :give true :write true))
                                                    (= :owners k) (assoc-in st [:payload 1 1] (g/pick r [(assoc x :T 99) (assoc x :T 0)
                                                                                                        (update x :seats (fn [s] (conj (vec s) {:id 997 :person 4 :weight 1})))]))
                                                    :else st)))
                                          ss)))
      11 (assoc a :starts [] :ends []))))

;; ---------------------------------------------------------- the line as it goes

(defn- after
  "The line as it is once `a` is taken."
  [line a]
  (let [used (filter #(= :voice (:kind (g/by-id (:items line) %))) (:stands a))
        kinds (set (map :kind (:starts a)))]
    (-> line
        (update :items into (map #(assoc % :place (:place a) :stamp (:stamp a)) (:starts a)))
        (update :ended into (concat (:ends a) used))
        (update :challenged (fn [c] (cond-> (or c #{})
                                      (= :fixed (:place a)) (disj (n-of (:who a)))
                                      (kinds :challenge) (into (keep #(when (= :challenge (:kind %)) (second (second (:payload %)))) (:starts a))))))
        (cond-> (:base? line)
          (-> (update :keys-now
                      (fn [m] (let [gone (set (concat (:ends a)))
                                    m (into {} (remove (fn [[p k]] (some #(and (gone (:id %)) (= p (:holder %)) (= k (second (second (:payload %))))) (:items line))) m))]
                                (into m (for [st (:starts a) :when (= :key (:kind st))] [(:holder st) (second (second (:payload st)))])))))
              (update :agent-of merge (into {} (for [st (:starts a) :when (= :agentof (:kind st)) :when (not (get (:agent-of line) (:holder st)))]
                                                 [(:holder st) (:who a)]))))))))

(def ^:private plans
  "The steps that give several acts in a row, each made when the line has
  come to it."
  {:t t-steps :cover cover-steps :silence silence-steps :old-voice old-voice-steps})

(defn- acts-of
  "`n` acts or a few more: each step gives one act or several in a row. What
  is in the row is a function of the line and the act's number, and gives an
  act, or more such functions, or nothing."
  [r line n steps weights]
  (loop [line line k (inc (count (:sent line))) queue [] guard 0]
    (if (or (and (< n k) (empty? queue)) (< (* 20 n) guard))
      (:sent line)
      (if-let [[f & more] (seq queue)]
        (let [line (update line :clock + (g/between r 0 3))
              a (f line k)]
          (if-not (map? a)
            (recur line k (into (vec a) more) (inc guard))
            (let [bad (when (g/chance r (:flaws line 0.18)) (with-own-ids a (flaw r line a)))
                  line' (update (if (or bad (= :again (:drawn a))) line (after line a)) :sent conj (dissoc (or bad a) :drawn))]
              (recur line' (inc k) (vec more) (inc guard)))))
        (let [kind (g/weighted r weights)
              fs (if-let [plan (get plans kind)]
                   (plan r line k)
                   (when-let [a ((get steps kind) r line k)]
                     [(fn [line _] (cond-> (assoc-in a [:stamp :time] (:clock line)) (= :again kind) (assoc :drawn :again)))]))]
          (recur line k (vec fs) (inc guard)))))))

(def ^:private steps
  {:row row-step :right right-step :away takes-away-step :mark mark-step :limit limit-step :empty empty-step
   :again again-step :key key-step :maker maker-step :agent agent-step :hand hand-step})

;; ---------------------------------------------------------------- the groups

(defn- policies
  "The base's policy at its points: each a small change of the one before."
  [r persons]
  (let [p0 (cond-> (dissoc g/pol0 :global)
             true (assoc :global [] :agents (if (g/chance r 0.7) [[9 (g/pick r persons)]] []))
             (g/chance r 0.2) (assoc :maxlends (g/between r 1 3))
             (g/chance r 0.2) (assoc :cap (g/between r 1 4)))
        change (fn [p] (case (g/between r 0 5)
                         0 (assoc p :maxlends (g/between r 1 3))
                         1 (assoc p :cap (g/between r 0 3))
                         2 (update p :signedin #(vec (remove #{(g/pick r persons)} %)))
                         3 (update p :keys #(vec (remove (fn [[q _]] (= q (g/pick r persons))) %)))
                         4 (update p :agents #(if (seq %) [] [[9 (g/pick r persons)]]))
                         5 (update p :ways #(if (= [7 8] %) [8] [7 8]))))]
    (vec (take (g/between r 1 3) (iterate change p0)))))

(def ^:private key-numbers {:person.1 11 :person.2 12 :person.3 13 :person.4 14})

(defn- with-voice-settings
  "The items of a lane with law 53's settings in each owner state, and in
  each that a voice names."
  [items settings]
  (let [in-body (fn [b] (if (= :owners (first b)) (update b 1 assoc :voice settings) b))]
    (mapv (fn [it]
            (if (= :names (first (:payload it)))
              (update-in it [:payload 1 :starts] (fn [ss] (mapv #(update % :payload in-body) ss)))
              (update-in it [:payload 1] in-body)))
          items)))

(defn- lane-history [r i]
  (let [persons (vec (take (g/between r 2 4) (g/shuffle-with r [1 2 3 4])))
        parties (into (mapv t/person persons) [:agent.9])
        st (g/lane-state r {:w {:given 3 :lent 2 :row 3 :limit 1 :voice 1 :challenge 1 :here 1 :owners 1}
                            :n (g/between r 5 9) :parts [5 6] :persons persons :others [:agent.9] :time? true})
        sid (first (g/current-state (:items st)))
        items (mapv (fn [it]
                      (cond (= :voice (:kind it))
                            ;; given under a state the lane has had, for an act as the machine writes its content
                            (-> it (update-in [:payload 2] #(if (some #{%} (map :id (filter (fn [x] (= :ownerstate (:kind x))) (:items st)))) % sid))
                                (update-in [:payload 1] #(update % :starts (fn [ss] (mapv (fn [s] (cond-> s (= :ownerstate (:kind s)) (assoc :holder :system))) ss)))))
                            (and (= :given (:kind it)) (= :ownership (:kind (g/by-id (:items st) (:src it)))) (g/chance r 0.25))
                            (assoc it :holder :everyone)
                            :else it))
                    (:items st))
        items (cond-> items (g/chance r 0.4) (with-voice-settings (some-voice-settings r)))
        st (g/end-some r (assoc st :items items) 0.08)
        pols (policies r persons)
        lane (g/between r 0 2)
        line (assoc st :parts [5 6] :parties parties :clock (g/between r 0 4) :lane lane :base-points (dec (count pols)) :editions 1
                    :way (if (= [8] (:ways (last pols))) 8 (g/pick r [7 8])) :keys-now key-numbers :sent []
                    :challenged (set (map #(second (second (:payload %))) (filter #(= :challenge (:kind %)) items))))]
    (cond-> {:name (str "s" i) :items items :ended (:ended st) :reached (g/clocks r items) :policies pols
             :acts (acts-of r line (g/between r 8 14) steps
                            {:row 5 :right 4 :away 3 :t 4 :mark 4 :limit 2 :empty 1 :again 2 :cover 4 :silence 4 :old-voice 3})
             :record [] :questions [["run" "run"]]}
      ;; the line says which lane it is where its ids hold one
      (pos? lane) (assoc :line (str "lane" lane)))))

(defn- making-history
  "A lane from before its making act (law 55)."
  [r i]
  (let [by-agent? (g/chance r 0.5) p (g/between r 1 3) maker (if by-agent? :agent.9 (t/person p))
        claimed (if (g/chance r 0.85) p (inc p))
        right? (g/chance r 0.85) by-right? (g/chance r 0.5)
        pol (assoc g/pol0 :agents [[9 claimed]] :lanesbyright by-right?
                   ;; or the base's record holds nothing of the maker
                   :signedin (if (g/chance r 0.6) [1 2 3 4] [4])
                   :makers (vec (concat (when right? [[(t/person p) p 49] [:agent.9 p 50]]))))
        signatures (g/chance r 0.3)
        line {:items [] :ended [] :parts [5 6] :parties (distinct [maker (t/person p) (t/person (inc p)) :agent.9])
              :clock 0 :lane 1 :base-points 0 :editions 1 :way 7 :keys-now key-numbers :sent [] :flaws 0.12}
        making (fn [line n]
                 (assoc (base-act line r n maker :fixed) :key (her-key line maker)
                        :starts [(start {:id 99 :kind :lane :holder maker})
                                 (start {:id 101 :kind :ownership :holder (t/person p)})
                                 (start {:id 100 :kind :ownerstate :holder maker :slot [0 0]
                                         :payload [:body [:owners {:seats [{:id 101 :person p :weight 1}] :T 1
                                                                   :timer (when (g/chance r 0.4) (g/between r 1 6)) :signatures signatures}]]})]))
        before (if (g/chance r 0.2) [(empty-step r line 1)] [])
        m (making line (inc (count before)))
        bad (when (g/chance r 0.25) (flaw r line m))
        line (-> (if bad line (after line m)) (assoc :sent (conj before (or bad m))))
        ;; the agent's acts in its draft stand on its lend in the base
        draft-row (fn [r line n]
                    (assoc (base-act line r n :agent.9 [:part 5]) :stands [50]
                           :starts [(start {:id (+ 30000 (* 10 n)) :kind :row :holder :agent.9 :slot [1 (g/between r 1 2)] :src 50
                                            :payload [:body [:row [:value (g/between r 0 9)] nil nil]]})]))]
    {:name (str "m" i) :line "lane1" :items [] :ended [] :reached [] :policies [pol]
     :acts (acts-of r line (+ (count (:sent line)) (g/between r 3 7)) (assoc steps :draft draft-row)
                    (if bad {:row 1 :empty 1 :draft 1 :again 1} {:row 4 :right 2 :t 3 :limit 1 :draft (if by-agent? 5 1) :empty 1 :again 1}))
     :record [] :questions [["run" "run"]]}))

(defn- first-acts
  "The base's first acts (law 23): her first key, her seat with the base's
  first owner state, her voice for the first sign-in way, the way."
  []
  (let [p1 :person.1
        act (fn [n place key & [m]]
              (merge {:n n :id [:picked p1 (+ 5000 n)] :who p1 :way 0 :at 0 :deploy true :key key :place place
                      :stamp {:base 0 :edition 0 :time 0} :stands [] :ends [] :cause nil :starts []} m))
        way {:place :policy :starts [(start {:id 5 :kind :signinway :holder p1 :payload [:body [:num 7]]})] :ends []}]
    [(act 1 [:rec 1] nil {:starts [(start {:id 1 :kind :key :holder p1 :payload [:body [:num 11]]})]})
     (act 2 :fixed 11 {:starts [(start {:id 2 :kind :ownership :holder p1})
                                (start {:id 3 :kind :ownerstate :holder p1 :slot [0 0]
                                        :payload [:body [:owners {:seats [{:id 2 :person 1 :weight 1}] :T 1 :timer nil :signatures true}]]})]})
     (act 3 :fixed 11 {:stands [2] :starts [(start {:id 4 :kind :voice :holder p1 :src 2 :hangs true
                                                    :payload [:names (content-of way p1) 3]})]})
     (act 4 :policy 11 {:stands [3 4] :starts (:starts way)})]))

(defn- base-history [r i]
  (let [acts (first-acts)
        line (reduce (fn [line a] (update (after line a) :sent conj a))
                     {:base? true :items [] :ended [] :parts [5 6] :parties [:person.1 :person.2 :person.3 :agent.9]
                      :clock 0 :lane 0 :base-points 0 :editions 1 :way 7 :keys-now {} :agent-of {} :sent [] :flaws 0.15}
                     acts)]
    {:name (str "b" i) :line "base" :items [] :ended [] :reached [] :policies []
     :acts (acts-of r line (+ 4 (g/between r 6 14)) steps
                    {:t 7 :key 6 :maker 4 :agent 3 :hand 4 :row 2 :right 1 :limit 1 :mark 1 :away 1 :empty 1 :again 1 :cover 1 :old-voice 1})
     :record [] :questions [["run" "run"]]}))

(defn cases
  "Histories until they hold `acts` acts, each with its `:group`: of every
  ten, six of a lane already made, one of a lane being made, three of the
  base."
  [seed acts]
  (let [r (g/rng seed)]
    (loop [i 0 total 0 out []]
      (if (<= acts total)
        out
        (let [group (nth [:lane :lane :base :lane :making :lane :base :lane :base :lane] (mod i 10))
              h (assoc (case group :lane (lane-history r i) :making (making-history r i) :base (base-history r i)) :group group)]
          (recur (inc i) (+ total (count (:acts h))) (conj out h)))))))

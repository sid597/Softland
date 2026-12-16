(ns softland.compare.conform.join
  "Level 2: one step put together from the builds, beside the machine's `run`.

  This join is the harness's own, not brief H's. For each act:

  1. D's `arrive`: the record of ids, the act's own form and cause, Live,
     where it sits and what it puts in a slot, each place's clock. D's
     `:stands?` is B's `stands?`, its `:released?` B's `released?`, its
     `:kinds` the `sits` and `naming` of F's table, and the function of every
     rules edition is the rest of this step.
  2. The sender's standing, by F's table: for each kind an act starts, its
     `:started-by`, and for each id it ends, the `:ended-by` of that id's
     kind, say whose rule applies. A give, a lend or a release is B's
     `may-start`; a row is B's `holds` (write on the part); the end of a
     permission is B's `may-end`; the owner act, the close, a voice, a
     challenge, an \"I am here\", the taking back of a voice, a key, the end of
     a hold or a vault entry, and a change of the base's policy by T are C's
     `judge`; a start that one owner makes (a rule, a limit, a setting) asks
     C whether the sender has a seat in the current owner state; an end of a
     kind that the table lets nobody end is refused.
  3. F's `refuser`, given what the builds give: C for a closed lane and for a
     removal by silence, B for whether she may see the part and for the root
     person, D's slots for the latest limit and rules, F's own `count-for`
     over the acts this step has taken, and the base's policy at D's judging
     point.

  Where no build wrote the rule that a kind of act needs, the act is \"not
  built\": an upload, the making of a lane, a vault entry, a change of the
  policy by its hand, the end of a hand or of a right to make lanes. Such an
  act is counted and not compared, and so that the acts after it can still be
  compared, the line takes it exactly when the machine took it. A rule that a
  build did write still applies first: D refuses the making of a lane before
  the step reaches its standing, because the lane's first owner state names
  no state it replaces, and that refusal is compared as D's.

  No build checks a sign-in (laws 30, 31) or a key signature (law 32). The
  step reads a sender's key against the keys of the base's policy, as the
  act's `:signed?` that C takes as given. It checks her sign-in way itself
  (`signed-in?`, run 4 night N2), as a stand-in for the store's gate: the way
  the act came through is one the base's policy holds at the act's judging
  point, as the frozen core's `Backed` asks."
  (:require [clojure.string :as str]
            [softland.compare.conform.b :as b]
            [softland.compare.conform.c :as c]
            [softland.compare.conform.d :as d]
            [softland.compare.conform.f :as f]
            [softland.compare.conform.gen :as g]
            [softland.compare.conform.text :as t]
            [softland.compare.conform.v5 :as v5]
            [softland.store.gate.allowed :as allowed]
            [softland.store.gate.editions :as editions]
            [softland.store.gate.kinds :as kinds]
            [softland.store.gate.live :as live]
            [softland.store.gate.silence :as silence]
            [softland.store.gate.stands :as stands]
            [softland.store.gate.voices :as voices]))

;; ------------------------------------------------- the line, in every form

(defn h-place [pl]
  (cond (= :fixed-path pl) :fixed
        (= :the-policy pl) :policy
        (and (vector? pl) (= :record (first pl))) [:rec (second pl)]
        :else pl))

(defn part-of [pl] (when (and (vector? pl) (= :part (first pl))) (second pl)))

(defn case-of
  "The builds' line as the case's data, for B's, C's and F's forms."
  [line policies]
  {:items (mapv (fn [it] {:id (:id it) :kind (:kind it) :holder (:holder it) :payload (:holds it)
                          :slot (:slot it) :src (:src it) :hangs (:hangs it) :replaces (:replaces it)
                          :place (h-place (:place it)) :stamp (:judged-at it)})
                (:started line))
   :ended (vec (:ended line))
   :reached (mapv (fn [[pl st]] [(h-place pl) st]) (:reached line))
   :policies policies})

(defn policy-at [policies point]
  (if (empty? policies)
    {:ways [] :keys [] :signedin [] :global [] :makers [] :agents []}
    (nth policies (min (or (:base point) 0) (dec (count policies))))))

;; ------------------------------------------- the base's own line (road (b))

(def ^:dynamic *lane*
  "Harness round 3: the lane a case's line says it is (`line lane<n>`, the
  machine's `.lane n`), given to D as `:lane` (D2); nil for the base and for a
  line that does not say."
  nil)

(def ^:dynamic *base-line*
  "Run 5, harness round 2: true while the step runs a case whose line is the
  base (`line base`), from the base the case gives (often the empty one). The
  base's policy is then not given: it is read from the line, as the machine's
  `runBase` reads `policyOf` of its state, one point for each taken act that
  changes it (Table.v3: `pointsOnChange`, `baseAtOwnPosition`)."
  false)

(defn- latest-items
  "Core `isLatest`: of the items of one kind, place and slot, the last."
  [its]
  (vals (into (array-map) (map (fn [it] [[(:kind it) (:place it) (:slot it)] it])) its)))

(defn- body-of
  "A payload `[:body x]` as `x`; any other payload as it is."
  [p]
  (if (and (vector? p) (= :body (first p))) (second p) p))

(defn policy-of
  "Core `policyOf` (Core.lean:2719, edition 4) over the builds' line: the
  base's policy read from what the line has started and ended. The makers
  are the live rights to make lanes only; the core's second half (a lend of
  that right, at the root of its chain) is not read here."
  [line]
  (let [st (:started line)
        en (set (:ended line))
        all (fn [k] (filter #(= k (:kind %)) st))
        live (fn [k] (remove #(en (:id %)) (all k)))
        num (fn [it] (let [[k n] (body-of (:holds it))] (when (= :num k) n)))
        lastnum (fn [k] (some-> (last (all k)) num))
        pn (fn [it] (when (t/person? (:holder it)) (t/party-n (:holder it))))]
    {:ways (vec (keep num (live :signinway)))
     :keys (vec (keep (fn [it] (when-let [p (pn it)] (when-let [n (num it)] [p n]))) (live :key)))
     :maxlends (lastnum :lendmax)
     :signedin (vec (keep pn (all :vault)))
     :cap (lastnum :cap)
     :global (vec (keep (fn [it] (let [[k r] (body-of (:holds it))] (when (= :rule k) r))) (latest-items (all :globalrule))))
     :lanesbyright (boolean (some-> (last (all :lanesby)) num pos?))
     :makers (vec (keep (fn [it] (when-let [p (pn it)] [(:holder it) p (:id it)])) (live :maker)))
     :agents (vec (keep (fn [it] (let [pl (:place it)]
                                   (when (and (vector? pl) (= :record (first pl)))
                                     [(t/parse-id (subs (name (:holder it)) (count "agent."))) (second pl)])))
                        (filter #(and (keyword? (:holder %)) (str/starts-with? (name (:holder %)) "agent."))
                                (live :agentof))))}))

(defn deploy-open?
  "Core `State.deployOpen` (D1, law 23): the base's line has never started a
  sign-in way (an ended one counts)."
  [line]
  (and *base-line* (not-any? #(= :signinway (:kind %)) (:started line))))

(defn first-owner
  "Core `State.firstOwner` (D1): the holder of the first item the base's line
  started, if that item is a key."
  [line]
  (when *base-line*
    (let [it (first (:started line))] (when (= :key (:kind it)) (:holder it)))))

(defn- holds-key? [line who]
  (and (t/person? who)
       (some #(and (= :key (:kind %)) (= who (:holder %)) (not ((set (:ended line)) (:id %)))) (:started line))))

(defn first-key?
  "Core `firstKey` (C8, law 56): one key for herself, in her own record, while
  she holds none; the act ends nothing."
  [line a]
  (and (empty? (:ends a)) (= 1 (count (:starts a)))
       (every? #(and (= :key (:kind %)) (= (:who a) (:holder %))) (:starts a))
       (let [pl (:place a)] (and (vector? pl) (= :rec (first pl)) (= (:who a) (t/person (second pl)))))
       (not (holds-key? line (:who a)))))

(defn first-seat?
  "Core `firstSeat` (D1, laws 16, 23, 56): with the lock open, the base's first
  owner sends one act, on a line with nothing on its fixed path, that ends
  nothing and starts her ownership and one owner state of that one seat. No
  build of B to F holds this exception to the owner act: the step counts such
  an act as not built (`standing`)."
  [line a]
  (and (deploy-open? line) (= (first-owner line) (:who a))
       (not-any? #(= :fixed-path (:place %)) (:started line))
       (empty? (:ends a)) (= 2 (count (:starts a)))
       (let [os (filter #(= :ownership (:kind %)) (:starts a))
             ss (filter #(= :ownerstate (:kind %)) (:starts a))]
         (and (= 1 (count os)) (= 1 (count ss))
              (= (:who a) (:holder (first os)))
              (let [[k v] (body-of (:payload (first ss)))]
                (and (= :owners k) (= [(:id (first os))] (mapv :id (:seats v)))))))))

(def d-kinds
  "Each kind's `sits` and `naming`, from F's table, for D."
  (delay
    (into {}
          (for [[hk fk] (map (fn [k] [k (f/fk k)])
                             [:row :given :lent :hold :rule :limit :setting :ownership :ownerstate :lane :voice
                              :challenge :here :globalrule :key :signinway :cap :vault :release :hand :lendmax
                              :lanesby :maker :narrowing])
                :let [e (get kinds/table fk)]]
            [hk {:sits (:sits e) :naming (:naming e)}]))))

;; ------------------------------------------------------------- standing

(defn signed-in?
  "Laws 30, 31: the sender came through a sign-in way that is live at the
  judging point, the frozen core's `Backed` (Core.lean at af839ec6, `:1910`):
  `(t.causes && a.sender.who.isReaction) || si.ways.contains
  a.sender.verifier`. `policy` is the base's policy at the act's judging point
  (`policy-at`; `Table.v3` has `signInAtJudging` on, and `BaseRecord.at` reads
  the newest point for a later one); the act's `:way` is its verifier (0 when
  the text names none). `Table.v3` has `causes` on, so a stored reaction's act
  needs no way. Nobody else is let through: not `:system`, not an agent.

  Run 5, harness round 2 (D1, laws 23, 31): an act of the deploy's outcome
  (`deploy=1`) comes through no way. It is let through only while the lock is
  open (`deploy-open?`): before the base has a first owner only as her first
  key, then only from that first owner."
  ([policy a] (signed-in? policy a nil))
  ([policy a line]
   (boolean (or (t/reaction? (:who a))
                (if (:deploy a)
                  (and line (deploy-open? line)
                       (let [fo (first-owner line)]
                         (or (and (nil? fo) (first-key? line a)) (= fo (:who a)))))
                  (some #{(or (:way a) 0)} (:ways policy)))))))

(defn- signed? [policy a]
  (boolean (and (:key a) (t/person? (:who a))
                (some #(= [(t/party-n (:who a)) (:key a)] %) (:keys policy)))))

(defn- c-word
  "C's word of refusal, in the machine's words."
  [w]
  (case w
    (:does-nothing :not-one-owner-state :not-on-the-fixed-path :unlawful-owner-state :not-signed-in
     :holds-no-key) :code
    (:id-used :not-live :not-the-current-owner-state-of-an-owner-act) :live
    (:closed :timer-changes-after-close) :close
    :backed))

(defn- c-judge [cs a policy line]
  (let [o (merge voices/defaults (c/opts (assoc cs :policies [policy])))
        ;; harness round 2 (D1, laws 16, 23): an act of the deploy's outcome
        ;; that the step let through (`signed-in?`) is signed in for C, as the
        ;; core's law 16 exception seats the first owner while the lock is open
        o (if (and (:deploy a) (signed-in? policy a line))
            (update o :signed-in? (fn [f] (fn [x] (or (f x) (= x (:who a))))))
            o)
        j (c/judged cs)
        ca (assoc (c/c-act a (:items cs)) :signed? (signed? policy a))
        ;; harness round 2: an act on a person's keys sits, for C, at her
        ;; keys' place (`signing-keys/keys-place`), not at `[:rec n]`
        pl (:place a)
        ca (if (and (vector? pl) (= :rec (first pl)) (seq (:starts a)) (every? #(= :key (:kind %)) (:starts a)))
             (assoc ca :place [:keys (t/person (second pl))])
             ca)
        ca (update ca :starts (fn [sts] (mapv (fn [st] (if (= :voice (:kind st)) (assoc-in st [:holds :signed?] (:signed? ca)) st)) sts)))
        ;; K225: one order of checks, the machine's. The machine asks Backed and
        ;; the code before the close (`judge`, then `refuser`); C asks the close
        ;; first. So C is asked again with the lane open, and a refusal there
        ;; carries its own name ahead of the close.
        close? #{:closed :timer-changes-after-close}
        lanes (set (keep #(when (= :lane (:kind %)) (:id %)) (:items cs)))
        ;; harness round 7: the re-ask with one owner state below goes
        ;; through the same order (h316: one state alone is `:closed` first)
        ask (fn [ca]
              (let [v (voices/judge o j ca)]
                (if (close? v)
                  (let [v2 (voices/judge o (update j :ended #(reduce disj % lanes)) ca)]
                    (if (or (= :taken v2) (close? v2)) v v2))
                  v)))
        v (ask ca)
        ;; harness round 6 (K225): the machine asks Backed (T among it)
        ;; before the code's one-owner-state check; C asks the form first. So
        ;; C is asked again with the first owner state alone, and a refusal
        ;; there in Backed's or Live's name comes first (h316, n497)
        ;; harness round 7: C's act names the kind `:owner-state` (`c/c-act`),
        ;; not the case's `:ownerstate`, so round 6's re-ask kept both states
        v (if (= :not-one-owner-state v)
            (let [os? #(= :owner-state (:kind %))
                  one (fn [sts] (vec (concat (take 1 (filter os? sts)) (remove os? sts))))
                  ca1 (update ca :starts one)
                  ;; the machine asks Backed on the whole act: a voice that
                  ;; agrees to the whole act agrees to it with one state (C's
                  ;; `content` reads the starts; pairs/hZero, pairs/no-key)
                  [full one-c] [(voices/content ca) (voices/content ca1)]
                  j (update j :started (fn [its] (mapv #(if (and (= :voice (:kind %)) (= full (get-in % [:holds :agrees-to])))
                                                          (assoc-in % [:holds :agrees-to] one-c) %)
                                                       its)))
                  v2 (let [v (voices/judge o j ca1)]
                       (if (close? v)
                         (let [v3 (voices/judge o (update j :ended #(reduce disj % lanes)) ca1)]
                           (if (or (= :taken v3) (close? v3)) v v3))
                         v))]
              (if (and (not= :taken v2) (#{:backed :live} (c-word v2))) v2 v))
            v)]
    (if (= :taken v)
      :taken
      ;; the owner act names a state that is no longer current: Live's, in the
      ;; machine. Harness round 6: only when it stands on an owner state that
      ;; is not the current one; an owner state that replaces nothing (a
      ;; fresh slot, Pairs `freshSlot`) is Backed's
      (if (and (= :not-the-current-owner-state v) (some #(= :ownerstate (:kind %)) (:starts a))
               (let [[sid _] (g/current-state (:items cs))]
                 (some #(and (not= sid %) (= :ownerstate (:kind (g/by-id (:items cs) %)))) (:stands a))))
        [:refused :live]
        [:refused (c-word v)]))))

;; ------------------------------------- what the judge's Live reads beside
;; `liveWith` (harness round 4): what she may see of the items the act names
;; (`namesHers`, `hiddenIsMissing`) and what a voice counts for (B6c). No
;; build writes these yet: the step reads B for what she holds and sees, and
;; passes both to D as `:names-hers?` and `:voice-counts?`.

(defn named-rights
  "Write and see on `part` from the items among `stands` that `who` holds and
  that stand (law 59, K221: her standing is read from the ids the act names,
  as B's `may-start` reads it), as narrowed and capped (B's `right-now`)."
  [seen who stands part]
  (let [ctx (#'stands/context seen {})
        rs (for [i stands :let [it (get (:idx ctx) i)] :when it
                 :when (or (= :ownership (:kind it)) (and (#{:given :lent} (:kind it)) (= [:part part] (#'stands/right-place it))))
                 :when (#'stands/holds-it? ctx who it)]
             (#'stands/right-now ctx it [:part part]))]
    {:write (boolean (some :write rs)) :see (boolean (some #'stands/sees-part? rs))}))

(defn- hangs? [it] (not (contains? #{nil false 0} (:hangs it))))

(defn sees-item?
  "The machine's `seesItem`, on B's standing: an owner sees all; a holder her
  own; a permission as its giver while what she gave from stands, or as a
  holder above it while she stands; a row or hold where she may see its part;
  a person's record, that person; a hand, its holder only."
  [cs seen who it]
  (let [items (:items cs) ended (set (:ended cs))
        holds? (fn [j] (let [x (g/by-id items j)] (and x (= who (:holder x)) (stands/stands? seen j {}))))
        above (fn [it] (take-while some? (rest (iterate #(some->> (:src %) (g/by-id items)) it))))]
    (boolean
     (or (some #(and (= :ownership (:kind %)) (= who (:holder %)) (not (ended (:id %)))) items)
         (= who (:holder it))
         (if (#{:given :lent :release} (:kind it))
           (or (and (not (hangs? it)) (some-> (:src it) holds?))
               (some #(holds? (:id %)) (above it)))
           (let [pl (:place it)]
             (cond (part-of pl) (:see (stands/holds seen who (part-of pl) {}))
                   (and (vector? pl) (= :rec (first pl))) (= who (t/person (second pl)))
                   :else (not= :hand (:kind it)))))))))

(defn names-hers?
  "The machine's `namesHers` with the draft's standing `outside`, and its
  `hiddenIsMissing` check of the ids an act ends (law 59, C5, B6a)."
  [cs seen a outside]
  (let [items (:items cs) who (:who a)
        sees (fn [i] (some->> (g/by-id items i) (sees-item? cs seen who)))
        see-part (delay (boolean (some-> (part-of (:place a)) (#(:see (named-rights seen who (:stands a) %))))))]
    (and (every? (fn [st]
                   (and (every? (fn [i] (or (some #(= i (:id %)) (:starts a)) (contains? (set outside) i) (sees i)))
                                (keep identity [(:src st)]))
                        (or (not= :row (:kind st)) (nil? (:replaces st)) @see-part)
                        (or (= :row (:kind st)) (nil? (:replaces st)) (sees (:replaces st)))))
                 (:starts a))
         (every? #(or (nil? (g/by-id items %)) (sees %)) (:ends a)))))

(defn voice-counts?
  "B6c: the item `id`, if a voice of another, names this act's content."
  [cs a id]
  (let [it (g/by-id (:items cs) id)]
    (or (nil? it) (not= :voice (:kind it)) (= (:who a) (:holder it))
        ;; harness round 4: in the machine's naming (`contentOf`), a content
        ;; names the act's own starts `<inContent>#<i>` (`v5/content-names`)
        ;; and a start of the sender's own, of a kind that does not name its
        ;; holder, is held by `:system` (`Start.forContent`, D9, K347; C's
        ;; `for-content`)
        (and (= :names (first (:payload it)))
             (= (update (v5/in-content-naming a (g/content-of a)) :starts
                        (fn [ss] (mapv #(if (and (= (:who a) (:holder %))
                                                 (not (contains? voices/names-its-holder (get c/c-kind (:kind %) (:kind %)))))
                                          (assoc % :holder :system) %)
                                       ss)))
                (second (:payload it)))))))

(defn used-up
  "Harness round 4: the ids a taken act uses up, which the line ends with it
  (the core's `usedBy`, D7), each read from the line before the act: (a) C's
  `used-by`, the voices among the ids it stands on that agree to its content
  (law 53), on `c/judged` and C's act (`c/c-act`, its `:stands` as the act
  names them, its starts in the machine's naming); (b) B's `used-by`, on a
  part, the covers of one exact act its writes stand on (laws 26, 29)."
  [line a policies point]
  (let [cs (case-of line policies)
        policy (policy-at policies point)
        items (:items cs)
        ca (v5/in-content-naming a (c/c-act a items))
        by-c (voices/used-by (c/judged cs) ca)
        part (part-of (:place a))
        writes (filter #(= :write (:started-by (get kinds/table (f/fk (:kind %))))) (:starts a))
        by-b (when part
               (stands/used-by (b/seen cs)
                               {:who (:who a) :stands (:stands a) :ends (:ends a)
                                :digest (b/act-content a) :content (g/content-of a)
                                :srcs (vec (keep :src writes))}
                               part
                               {:max-chain (:maxlends policy) :chain-ceiling 8 :one-owner-may {:give true :end-ordinary true}
                                :outside (g/draft-standing policy items (:who a)) :own-agent? (b/own-agent? policy)}))]
    (vec (distinct (concat by-c by-b)))))

(def ^:private not-built-starts
  {:upload "an upload: a hold on bytes" :the-making "the making of a lane" :the-door "a vault entry"})

(defn standing
  "The sender's standing, by F's table: `:taken`, `[:refused why]` or
  `[:not-built what]`."
  [line a policies point]
  (let [cs (case-of line policies)
        policy (policy-at policies point)
        items (:items cs)
        seen (b/seen cs)
        ;; laws 55 and 60 as in sentence 3: the draft's standing (`outside`)
        ;; and the base's record of agents, any claim (K313)
        bo {:max-chain (:maxlends policy) :chain-ceiling 8 :one-owner-may {:give true :end-ordinary true}
            :outside (g/draft-standing policy items (:who a)) :own-agent? (b/own-agent? policy)}
        entry (fn [k] (get kinds/table (f/fk k)))
        starters (map #(:started-by (entry (:kind %))) (:starts a))
        ended (keep #(g/by-id items %) (:ends a))
        enders (map #(:ended-by (entry (:kind %))) ended)
        cites-hand? (some #(= :hand (:kind (g/by-id items %))) (:stands a))
        c-act? (or (some #{:owners-by-T :owner-act :herself :her-own-key} starters)
                   (some #(= :challenge (:kind %)) (:starts a))
                   (some #(#{:lane :voice :key :hold :vault :ownership} (:kind %)) ended)
                   (and (some #{:owners-by-T-or-handed} starters) (not cites-hand?)))
        parts (concat
               (for [st (:starts a) :let [sb (:started-by (entry (:kind st)))]]
                 (cond
                   (not-built-starts sb) [:not-built (not-built-starts sb)]
                   (and (= :owners-by-T-or-handed sb) cites-hand?) [:not-built "a change of the policy by its hand"]
                   (#{:give :lend} sb) (let [r (stands/may-start seen {:who (:who a) :stands (:stands a)} (b/b-start a st) bo)]
                                         (if (= :yes (:answer r)) :taken [:refused :backed]))
                   ;; K221, law 59: from the ids the act names, as `may-start`
                   ;; reads them; law 55: an id of the draft's standing in the
                   ;; base stands for the lane it made
                   ;; B at fc587a88: `may-write`, from the ids the act names,
                   ;; the row's source, and the draft's base ids (`:outside`)
                   (= :write sb) (if (and (part-of (:place a))
                                          (= :yes (:answer (stands/may-write seen (cond-> {:who (:who a) :stands (:stands a)
                                                                                      :digest (b/act-content a) :content (g/content-of a)}
                                                                                     (:src st) (assoc :src (:src st)))
                                                                             (part-of (:place a)) bo))))
                                   :taken [:refused :backed])
                   ;; law 28 (F's table: a narrowing is started by one who may
                   ;; end the permission it narrows): B's `may-end` on its source
                   (= :one-who-may-end sb)
                   (let [r (stands/may-end seen {:who (:who a) :stands (:stands a)} (:src st) bo)]
                     (if (= :yes (:answer r)) :taken [:refused :backed]))
                   (and (= :one-owner sb) (not= :challenge (:kind st)))
                   ;; harness round 7, the machine's `ownsNow` (Core): an id
                   ;; the act stands on that is an ownership she holds. No
                   ;; seat of the owner state is read (round 4 read the seat
                   ;; and refused 327 the machine takes; the line's seat took
                   ;; the uncited ones, h402, h658)
                   (if (some #(let [it (g/by-id items %)]
                                (and (= :ownership (:kind it)) (= (:who a) (:holder it))))
                             (:stands a))
                     :taken [:refused :backed])
                   :else :c))
               (for [it ended :let [eb (:ended-by (entry (:kind it)))]]
                 (cond
                   (empty? eb) [:refused :backed]
                   (#{:given :lent :release} (:kind it))
                   (let [r (stands/may-end seen {:who (:who a) :stands (:stands a)} (:id it) bo)] (if (= :yes (:answer r)) :taken [:refused :backed]))
                   (#{:hand :maker} (:kind it)) [:not-built (str "the end of a " (name (:kind it)))]
                   (and (contains? eb :handed) cites-hand?) [:not-built "an end by a hand"]
                   :else :c)))
        parts (map #(if (= :c %) (if c-act? (c-judge cs a policy line) [:refused :backed]) %) parts)
        parts (if (and (empty? (:starts a)) (empty? (:ends a))) [:taken] parts)]
    ;; the judge asks these with Live, before Backed (Core `judge`): an id she
    ;; may not see, or a voice of another that does not agree to this act, is
    ;; answered as one that is not there (law 59). D does not read its inputs
    ;; for them yet (df887584), so the step asks them here first.
    (or (when-not (names-hers? cs seen a (:outside bo)) [:refused :live])
        (when-not (every? #(voice-counts? cs a %) (:stands a)) [:refused :live])
        ;; run 4 night N2: the sign-in (laws 30, 31), the first of Backed's
        ;; checks after where the act sits (D's `placed?`, asked before this
        ;; edition), so ahead of every refusal of standing and of the code's
        ;; checks and refusers after it; a refusal here is Backed's
        (when-not (signed-in? policy a line) [:refused :backed])
        ;; harness round 2: the base's first owner state (D1, `firstSeat`).
        ;; No build of B to F holds law 16's exception at deploy (D refuses an
        ;; owner state that replaces none, as for the making of a lane), so it
        ;; is not built: the line takes it exactly when the machine took it
        (when (first-seat? line a) [:not-built "the base's first owner state at deploy"])
        ;; the making of a lane: no build wrote its rule (K231), so it is not
        ;; built, ahead of any refusal a build would give the owner act inside it
        (when (some #{:the-making} starters) [:not-built (not-built-starts :the-making)])
        (first (filter #(= :refused (first %)) (filter vector? parts)))
        (first (filter #(= :not-built (first %)) (filter vector? parts)))
        (if c-act? (c-judge cs a policy line) :taken))))

;; -------------------------------------------------------- what F is given

(defn- root-holder
  "The machine's `rootHolder`: the holder at the root of the chain of lends at
  `id` (an item that hangs goes to its source), nil when there is none."
  [items id]
  (loop [fuel (inc (count items)) id id]
    (when (pos? fuel)
      (when-let [it (g/by-id items id)]
        (if (:hangs it)
          (when (:src it) (recur (dec fuel) (:src it)))
          (:holder it))))))

(defn- root-of
  "Law 43, the frozen core's `actRoot`, by F's `allowed/count-root` (F's round
  3, e62193d3): a person herself; an agent, the person whose agent it is by the
  base's record (`agents=`, first claim, law 60), not the root of a lend it
  uses, else the agent; a run or a stored reaction, the person at the root of
  its lend (`:lend-root`: `rootHolder` of the first id of `:stands` the sender
  holds, the machine's `stood`), else itself."
  [policy items a]
  (let [who (:who a)]
    (allowed/count-root
     who
     {:person? t/person?
      :agent? #(and (keyword? %) (str/starts-with? (name %) "agent."))
      :person-of (fn [ag] (some (fn [[n p]] (when (= n (t/agent-key ag)) (t/person p))) (:agents policy)))
      :lend-root (some->> (:stands a)
                          (filter #(= who (:holder (g/by-id items %))))
                          first
                          (root-holder items))})))

(defn- latest-of [line kind place]
  (filter #(and (= kind (:kind %)) (= place (:place %)) (live/latest-of-slot? line %)) (:started line)))

(defn f-given [line a policies point taken]
  (let [cs (case-of line policies)
        policy (policy-at policies point)
        seen (b/seen cs)
        dpl (d/d-place (:place a))
        j (c/judged cs)
        o (merge voices/defaults (c/opts (assoc cs :policies [policy])))
        ctx (voices/context o j (c/c-act a (:items cs)))
        rules (keep #(let [[_ [k r]] (:holds %)] (when (= :rule k) r)) (latest-of line :rule dpl))
        stale (filter #(= :stale (first %)) rules)
        root (root-of policy (:items cs) a)
        fa (f/f-act a)
        voice-silent? (fn [st] (boolean (#'voices/voice-for-a-removal? ctx (c/c-content (second (:payload st))))))
        silent-of (into {} (keep (fn [[st fst]] (when (= :voice (:kind st)) [(:names fst) (voice-silent? st)]))
                                 (map vector (:starts a) (:starts fa))))
        ;; law 20 (Q15): an owner act that only switches the silence timer on,
        ;; C's `switches-the-timer-on?` (the machine's `timerOnShape`), for the
        ;; act itself and for the act a voice names
        holds (:holds (voices/current-owner-state j))
        timer-on? (fn [content] (boolean (voices/switches-the-timer-on? holds content)))
        timer-on-of (into {} (keep (fn [[st fst]] (when (= :voice (:kind st))
                                                    [(:names fst) (timer-on? (c/c-content (second (:payload st))))]))
                                   (map vector (:starts a) (:starts fa))))]
    {:open? (not (voices/closed? j))
     :limit (some (fn [it] (let [[_ [k n]] (:holds it)] (when (= :num k) n))) (latest-of line :limit dpl))
     :cap (:cap policy)
     ;; harness round 3, F round 1 (K334, D11): what stands now, by B
     :count (allowed/count-for taken (fn [e] (boolean (and (:id e) (stands/stands? seen (:id e) {})))) root (:place a))
     :rules (vec (concat (map f/f-rule (remove #(= :stale (first %)) rules)) (map f/f-rule (rest stale))))
     :stale (if (seq stale) (f/f-stale (second (first stale))) :latest)
     :global (mapv f/f-rule (:global policy))
     :rows (fn [] (mapv (fn [it] {:id (:id it) :slot (:slot it) :replaces (:replaces it)})
                        (filter #(and (= :row (:kind %)) (= dpl (:place %))) (:started line))))
     ;; K221 (C4): a rule is given what a see right the act names shows
     :may-see? (boolean (and (part-of (:place a)) (:see (named-rights seen (:who a) (:stands a) (part-of (:place a))))))
     :root root
     :rests-on-silence? (boolean (and (some #(= :ownerstate (:kind %)) (:starts a)) (voices/removal-by-silence? ctx)))
     :silent-shape? (fn [named] (get silent-of named false))
     :timer-on? (timer-on? (c/c-act a (:items cs)))
     :timer-on-shape? (fn [named] (get timer-on-of named false))}))

(defn f-inputs [line policies point]
  (let [policy (policy-at policies point)
        items (:started line)]
    (allowed/inputs
     {:table kinds/table :ceilings (assoc allowed/ceilings :facts 16) :stale :latest
      :who-may-make-a-lane (if (:lanesbyright policy) :holders-of-the-right :anyone-signed-in)
      :holds-the-right? (fn [x] (boolean (some #(= [x (t/party-n x)] %) (:makers policy))))
      :lent-the-right? (f/lent-the-right? policy)
      :kind-of (fn [id] (some-> (some #(when (= id (:id %)) %) items) :kind f/fk))})))

;; ------------------------------------------------------------- the step

(defn edition
  "The function of every rules edition: standing, then F's refusers. `out`
  gathers what the step needs to know of the act: its level, its root, and
  whether it was not built. `lean-verdict` is the machine's verdict on the
  act, used only for an act that is not built."
  [policies taken out lean-verdict in]
  (fn [line a point]
    ;; harness round 3: the lane is D's own (D2, round 1: `lane-fault?`, asked
    ;; in `arrive` after the record), from `:id-lane` in `opts`
    (let [s (standing line (:harness a) policies point)]
      (cond
        (and (vector? s) (= :not-built (first s)))
        (do (swap! out assoc :not-built (second s)) lean-verdict)
        (vector? s) s
        ;; K225 (ii): the machine asks the code's own checks before the
        ;; refusers; D's `code-fault`, as D's `verdict` asks it (D round 1:
        ;; it takes D's inputs, `:base?` and `:kind-words` for the first seat)
        (editions/code-fault line a in) [:refused (editions/code-fault line a in)]
        :else
        (let [in (f-inputs line policies point)
              fa (f/f-act (:harness a))
              g (f-given line (:harness a) policies point @taken)
              ;; law 20 (F085): level reads the shapes the owner state gives
              lv (allowed/level in g fa)
              r (allowed/refuser in (assoc g :level lv) fa)]
          (swap! out assoc :level lv)
          (if r [:refused (:refused-by r)] :taken))))))

(defn opts [line policies taken out lean-verdict]
  (let [cs (case-of line policies)
        seen (b/seen cs)]
    ;; harness round 6: the lane (K249, C1) is asked in `edition`, after D
    ;; reads its record, as `Line.answer` reads a held id before the lane; so
    ;; an act refused for its lane is kept and answered `again` when resent
    ;; (e3-readNeon10Red)
    (let [o
    {:made-by? (fn [da] (d/id-ok? da))
     ;; harness round 3, D round 1 (D2): the lane a picked id holds; the line's
     ;; own lane is D's default (the first act it took under a picked id; the
     ;; base's constant 0)
     :id-lane d/id-lane :lane *lane*
     :made-from-cause? d/made-from-cause? :reaction? t/reaction? :max-causes 8
     ;; what the judge's Live reads beside `liveWith`, for D's next round:
     ;; `namesHers` (with `hiddenIsMissing`) and B6c, as the step reads them
     ;; D round 3 (a04803cb, C6): whose record a place is
     :record-of d/whose-record
     :names-hers? (fn [line' act outside-ids]
                    (let [cs' (case-of line' policies)]
                      (names-hers? cs' (b/seen cs') (:harness act) outside-ids)))
     :voice-counts? (fn [line' act id] (voice-counts? (case-of line' policies) (:harness act) id))
     ;; law 55 (K309): the draft's standing in the base at the act's judging
     ;; point, the machine's `draftStanding` (`judge`'s `outside`)
     :outside (fn [line' act point]
                (g/draft-standing (policy-at policies point) (:items (case-of line' policies))
                                  (:who (:harness act))))
     :released? (fn [_ act place]
                  (let [parts (if place (keep identity [(part-of place)]) (distinct (keep #(part-of (:place %)) (:items cs))))]
                    ;; B at fc587a88: the act, so only the ids it names are read
                    (boolean (some #(stands/released? seen {:who (:sender act) :stands (:stands-on act)} % {}) parts))))
     :refuse-an-act-that-does-nothing? true
     :kinds @d-kinds
     :stands? (fn [_ id] (stands/stands? seen id {}))
     :stale-in-live? false
     ;; harness round 3, D round 1 (D1, D10): D holds the base itself, its
     ;; deploy's lock and first seat, and its own point (`:points`); the step
     ;; gives the machine's B2a, a taken act that changed the policy
     :base? (boolean *base-line*)
     :changes-the-policy? (fn [before after _] (not= (policy-of after) (policy-of before)))}]
      (assoc o :editions (let [f (edition policies taken out lean-verdict (editions/inputs o))]
                           (into {} (for [e (range 0 32)] [e f])))))))

(defn answer-text
  "The step's answer in the machine's words. An act answered again carries the
  verdict that was kept, in the words it was given when it was judged."
  [line da [k v] said]
  (case k
    :judged (str "judged." (d/verdict-text line da v))
    :again (str "again." (get said (:id da) (t/verdict-text v)))
    :used "used"
    ;; D at df887584 stops a line on an edition it does not hold; every
    ;; edition 0 to 31 is held here, so this is never met
    :stopped (str "stopped." v)))

(defn digest [line]
  (str "started=" (t/nats-text (map :id (:started line)))
       " ended=" (t/nats-text (sort (:ended line)))
       " reached=" (let [rs (sort (map (fn [[pl st]]
                                         (str (t/place-text (h-place pl)) "@" (:base st) "." (:edition st) "."
                                              (if (= :fixed-path pl) (:time st) "-")))
                                       (:reached line)))]
                     (if (empty? rs) "-" (str/join ";" rs)))))

(defn lean-digest
  "The machine's digest, read as the builds' is written: ended as a set, and a
  part's clock on its base point and edition (D keeps no time on a part)."
  [text]
  (let [[_ s e r] (re-matches #"started=(\S+) ended=(\S+) reached=(\S+)" text)]
    (str "started=" s " ended=" (t/nats-text (sort (t/parse-nats e)))
         " reached=" (if (= "-" r) "-"
                         (str/join ";" (sort (map (fn [x] (let [[_ pl b ed tm] (re-matches #"(\S+)@(\d+)\.(\d+)\.(\d+)" x)]
                                                            (str pl "@" b "." ed "." (if (= "fixed" pl) tm "-"))))
                                                  (str/split r #";"))))))))

(defn run-history
  "The builds' step over a case's acts, beside the machine's answers to its
  `run` question. Gives one entry for each act: the builds' answer and digest,
  the machine's, whether the act was not built, and the step's own notes."
  [hc lean]
  (let [policies (:policies hc)
        ;; harness round 5: a right on one exact act carries that act's content;
        ;; round 7: before `line0` is built, so a first-state narrowing
        ;; `<part>@<k>` reaches B with its `:exact-content`
        hc (b/with-exact hc)
        line0 {:record [] :ids {} :started (mapv d/d-item (:items hc)) :ended (set (:ended hc))
               :reached (into {} (map (fn [[pl st]] (let [p (d/d-place pl)] [p (d/d-clock p st)]))) (:reached hc))}
        ;; F counts acts done. The first state was reached by acts that are not
        ;; in the history: one act is taken to have started each of its rows and
        ;; rights in a part, counted to the person at the root of its source.
        seen0 (b/seen hc)
        taken (atom (vec (for [it (:items hc)
                               :when (and (#{:row :given :lent :release} (:kind it)) (part-of (:place it)))]
                           {:id (:id it) :slot (:slot it) :replaces (:replaces it)
                            :root (or (some-> (:src it) (#(stands/root-person seen0 % {}))) (:holder it))
                            :place (:place it) :kind (f/fk (:kind it)) :level (if (= :row (:kind it)) 3 2)})))
        said (atom {})
        ;; harness round 2, road (b): a case on the base's own line gives no
        ;; policy; the step reads it from its line as `runBase` does: one
        ;; point at the start, one more after each taken act on the policy or
        ;; a person's record or that changes the policy, and each act judged
        ;; at the newest point (law 5, D10)
        base? (= "base" (some-> (:line hc) name))]
    (binding [*base-line* base?
              *lane* (some->> (:line hc) name (re-matches #"lane(\d+)") second parse-long)]
     (loop [line line0 [a & more] (sort-by :n (:acts hc)) out []
            policies (if base? [(policy-of line0)] policies)]
      (if (nil? a)
        out
        (let [a (if base? (assoc-in a [:stamp :base] (dec (count policies))) a)
              [_ lans ldig] (re-matches #"(\S+) \| (.*)" (get lean (str "run." (:n a)) "? | ?"))
              lv (let [[k v] (str/split (or lans "") #"\." 2)] (when (= "judged" k) (t/parse-verdict v)))
              note (atom {})
              da (assoc (d/d-act a) :harness a)
              {line' :line ans :answer} (editions/arrive line da (opts line policies taken note (or lv [:refused :code])))
              text (answer-text line da ans @said)
              _ (when (= :judged (first ans)) (swap! said assoc (:id da) (subs text 7)))
              ;; K218, F at bc07c988: one entry for each item a taken act
              ;; starts, with its `:kind`, so that F counts the kinds its table
              ;; counts (law 19, `Kind.counted`); the root by law 43
              _ (when (= [:judged :taken] [(first ans) (second ans)])
                  (let [e {:root (root-of (policy-at policies (:judged-at (last (:record line'))) ) (:items (case-of line policies)) a) :place (:place a)
                           :level (or (:level @note)
                                      (allowed/level (f-inputs line policies {:base 0}) (f/f-act a)))}]
                    (swap! taken into (map #(assoc e :kind (f/fk (:kind %)) :id (:id %) :slot (:slot %) :replaces (:replaces %)) (:starts a)))))
              took? (= [:judged :taken] [(first ans) (second ans)])
              ;; harness round 4: a taken act ends what it uses up (`usedBy`,
              ;; D7): C's voices (law 53) and B's covers of one exact act
              line' (if took?
                      (let [u (used-up line a policies (:judged-at (last (:record line'))))]
                        (if (seq u) (update line' :ended (fnil into #{}) u) line'))
                      line')
              pl (:place a)
              ;; harness round 3: a point is D's (`adds-a-point?`, D10); the
              ;; step keeps the policy of each point D adds
              policies' (if (and base? (> (or (:points line') 0) (or (:points line) 0)))
                          (conj policies (policy-of line'))
                          policies)]
          (recur line' more
                 (conj out {:n (:n a) :act a :build text :lean lans
                            :build-digest (digest line') :lean-digest (some-> ldig lean-digest)
                            :not-built (:not-built @note)})
                 policies')))))))

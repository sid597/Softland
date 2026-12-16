(ns softland.store.gate.join
  "Rules edition 1: the join of builds B, C, D and F, as one value of the
  table of editions (`softland.store.gate.seam`).

  The judge reads only through keys: `needs` says which, in rounds, and
  `view` puts what was read together as a part of the line, the items the
  act can reach and the folds that stand for what no key names one by one
  (a permission's narrowings as the right that is left; the owner state's
  head; the lane's \"open\"; the first item of the line; whether the
  fixed path holds an item; whether the line ever held a sign-in way; the
  count of a person in a part). The builds run on that part as they run on
  a whole line.

  The order is the Lean's `judge` (`proofs/Machine/Core.lean`): Live (with
  `namesHers` and what a voice of another counts for); Backed, where the
  act sits first, then the sign-in, then the sender's standing by the
  table of kinds; then the refusers, the code's own checks first. What
  each build answers comes from the build; where the join holds an answer
  the build does not give, the step says so in its notes.

  What edition 1 cannot judge in the store's form is refused before the
  judge by brief A's check (a cause, a release, a rule, a hold): the form
  holds none."
  (:require [softland.store.act :as act]
            [softland.store.door.digest :as digest]
            [softland.store.door.ids :as ids]
            [softland.store.door.signature :as signature]
            [softland.store.gate.allowed :as allowed]
            [softland.store.gate.editions :as editions]
            [softland.store.gate.join-forms :as jf]
            [softland.store.gate.kinds :as kinds]
            [softland.store.gate.live :as live]
            [softland.store.gate.stands :as stands]
            [softland.store.gate.voices :as voices]))

;; ------------------------------------------------------ the keys it reads

(def policy-names
  "The pieces of the base's policy a judge reads by name."
  [[:ways] [:maxlends] [:cap] [:lanesbyright] [:global]])

(defn- have-entry [have k] (get have [:entry k]))
(defn- have-item [have id] (have-entry have [:started id]))

(defn- policy-read
  "A key of the base's policy: in a lane, the copy at the point; in the
  base, its own entry."
  [base? k]
  (if base? [:entry [:policy k]] [:base k]))

(defn- policy-value [ctx have k]
  (get have (policy-read (:base? ctx) k)))

(defn- items-of-have
  "Every item read, in the order the line started them."
  [have]
  (->> have
       (keep (fn [[[shape k] v]] (when (and (= :entry shape) (vector? k) (= :started (first k)) (map? v)) v)))
       (sort-by (juxt :position :index))
       vec))

(defn- ids-to-read
  "The ids whose items the judge reads: those the act names, each item's
  source up its chain, the narrowings and the slot items folded for it,
  the owner state and its seats, the items a challenge or a voice names."
  [arrived have]
  (let [items (items-of-have have)
        head (have-entry have [:owners])
        open (have-entry have [:open])
        first-item (have-entry have [:first-item])
        first-state (have-entry have [:first-state])
        slots (keep (fn [[[shape k] v]] (when (and (= :entry shape) (vector? k) (= :slot (first k))) v)) have)
        narrowings (keep (fn [[[shape k] v]] (when (and (= :entry shape) (vector? k) (= :narrowed (first k))) (:id v))) have)
        counted (mapcat (fn [[[shape k] v]] (when (and (= :last shape) (vector? k) (= :counted (first k))) (map second v))) have)
        held (mapcat (fn [[[shape k] v]] (when (and (= :last shape) (vector? k) (= :held-by (first k))) (map second v))) have)]
    (distinct
     (concat (jf/named-ids arrived)
             (keep :src items) (keep :replaces items) (keep :against items)
             (mapcat (fn [it] (let [[pk pv] (:payload it)] (when (= :body pk) (when (= :owners (first pv)) (map :id (:seats (second pv))))))) items)
             (keep (fn [it] (let [[pk _ under] (:payload it)] (when (= :names pk) under))) items)
             (keep identity [head open first-item first-state])
             slots narrowings counted held))))

(defn needs
  "The reads still wanted: every key the view below reads, for the act and
  what has been read so far."
  [{:keys [act base? point]} have]
  (let [who (:who act)
        place (jf/core-place (:place act))
        items (items-of-have have)
        ids (ids-to-read act have)
        persons (distinct (concat [who]
                                  (keep #(when (jf/person? (:holder %)) (:holder %)) items)
                                  (keep (fn [f] (when-not (act/row? f) (:person (val (first f))))) (:facts act))))
        root-keys (fn [] (let [r (have-entry have [:root-of who])] (when r [r])))
        slot-reads (for [[i f] (map-indexed vector (:facts act))
                         :let [st (jf/core-start act (ids/item-id (:act-id act) i) f #(have-item have %))]
                         :when (some? (:slot st))]
                     [:entry [:slot (:kind st) place (:slot st)]])]
    (vec
     (concat
      [[:entry [:owners]] [:entry [:open]] [:entry [:first-item]] [:entry [:first-state]] [:entry [:fixed-held]] [:entry [:ways-ever]]
       [:entry [:slot :limit place [0 0]]] [:entry [:count place]]]
      slot-reads
      (for [id ids k [[:started id] [:ended id] [:narrowed id] [:replaced id]]] [:entry k])
      (for [k policy-names] (policy-read base? k))
      (for [p persons k [[:keys-of p] [:signed-in p] [:makers p]]] (policy-read base? k))
      (when (jf/agent? who) [(policy-read base? [:agent who]) (policy-read base? [:makers who])])
      (when-let [kid (get-in act [:signature :key])] [(policy-read base? [:key kid])])
      ;; the rows of each cell the act writes (the stale rule reads them)
      (for [f (:facts act) :when (act/row? f)] [:last [:rows place [(:e f) (:k f)]] 256])
      ;; the person the act is counted to, and what she holds in the part
      (when (= :part (first (:place act)))
        (let [root (or (some (fn [id] (let [it (have-item have id)] (when (= who (:holder it)) (or (:root it) (:holder it)))))
                             (:stands-on act))
                       (when (jf/agent? who) (some-> (policy-value {:base? base?} have [:agent who])))
                       who)]
          [[:last [:counted place root] 256] [:entry [:person-count place root]]]))))))

;; ------------------------------------------------------------- the view

(defn- policy-of
  "The base's policy at the point, in the form the builds' maps read."
  [ctx have persons]
  (let [pv #(policy-value ctx have %)
        keys-of (fn [p] (vec (for [[kid n] (pv [:keys-of p])] [p kid n])))]
    {:ways (vec (or (pv [:ways]) []))
     :keys (vec (mapcat (fn [p] (map (fn [[p kid _]] [p kid]) (keys-of p))) persons))
     :maxlends (pv [:maxlends]) :cap (pv [:cap]) :lanesbyright (boolean (pv [:lanesbyright]))
     :global (vec (or (pv [:global]) []))
     :signedin (vec (filter #(pv [:signed-in %]) persons))
     :makers (vec (mapcat (fn [p] (map (fn [[x pp id]] [x pp id]) (pv [:makers p]))) persons))
     :agents (vec (keep (fn [p] (when-let [q (pv [:agent p])] (when (not= :gone q) [p q]))) persons))}))

(defn view
  "The part of the line the judge reads: {:started :ended :reached}, the
  items in the order they were started, with the folds the code keeps."
  [ctx have]
  (let [items (items-of-have have)
        ended (set (keep (fn [[[shape k] v]] (when (and (= :entry shape) (vector? k) (= :ended (first k)) (some? v)) (second k))) have))]
    {:started items :ended ended}))

(defn- narrowings-of
  "The right left on each permission read, as one narrowing of B's form."
  [have]
  (keep (fn [[[shape k] v]]
          (when (and (= :entry shape) (vector? k) (= :narrowed (first k)) v)
            {:id [:narrowed (second k)] :kind :narrowing :from (second k) :holder (:holder v)
             :holds (:right v) :place (:place v)}))
        have))

(defn b-seen [line have]
  (update (jf/seen line) :started into (narrowings-of have)))

;; ------------------------------------------------------------ standing

(defn- signed?
  "Law 32: her signature holds, by a live key of hers at the point."
  [ctx have]
  (let [{:keys [act]} ctx
        sig (:signature act)
        k (when sig (policy-value ctx have [:key (:key sig)]))]
    (boolean (and k (not= :gone k) (= (:who act) (:holder k))
                  (nil? (signature/fault {:scheme (:scheme k) :public (:public k)} (digest/digest (:sent ctx)) sig))))))

(defn- deploy-open? [ctx have] (and (:base? ctx) (not (have-entry have [:ways-ever]))))

(defn- first-owner [ctx have]
  (when (:base? ctx)
    (let [it (have-item have (have-entry have [:first-item]))] (when (= :key (:kind it)) (:holder it)))))

(defn- holds-key? [line who]
  (and (jf/person? who)
       (some #(and (= :key (:kind %)) (= who (:holder %)) (not ((:ended line) (:id %)))) (:started line))))

(defn- first-key? [line a]
  (and (empty? (:ends a)) (= 1 (count (:starts a)))
       (every? #(and (= :key (:kind %)) (= (:who a) (:holder %))) (:starts a))
       (let [pl (:place a)] (and (vector? pl) (= :rec (first pl)) (= (:who a) (second pl))))
       (not (holds-key? line (:who a)))))

(defn- signed-in?
  "Laws 30, 31, read at the act's judging point: the way she came through
  is one the base's policy holds. An act of the deploy (`:deploy`) only
  while the lock is open: before the base has a first owner only as her
  first key, then only from that first owner (laws 16, 23, 31, 56)."
  [ctx have line policy a]
  (if (:deploy a)
    (and (deploy-open? ctx have)
         (let [fo (first-owner ctx have)]
           (or (and (nil? fo) (first-key? line a)) (= fo (:who a)))))
    (boolean (some #{(:way a)} (:ways policy)))))

(defn- first-seat? [ctx have line a]
  (and (deploy-open? ctx have) (= (first-owner ctx have) (:who a))
       (not (have-entry have [:fixed-held]))
       (empty? (:ends a)) (= 2 (count (:starts a)))
       (let [os (filter #(= :ownership (:kind %)) (:starts a))
             ss (filter #(= :ownerstate (:kind %)) (:starts a))]
         (and (= 1 (count os)) (= 1 (count ss)) (= (:who a) (:holder (first os)))
              (let [[_ [k v]] (:payload (first ss))] (and (= :owners k) (= [(:id (first os))] (mapv :id (:seats v)))))))))

(defn- making?
  "Law 55: the act makes this lane: the line is not made yet (it holds no
  \"open\" and no owner state) and the act starts its \"open\"."
  [ctx have line a]
  (and (not (:base? ctx)) (nil? (have-entry have [:open]))
       (not-any? #(#{:lane :ownerstate} (:kind %)) (:started line))
       (some #(= :lane (:kind %)) (:starts a))))

(defn- birth-standing
  "The standing of an act that makes a lane (law 55), or of the base's first
  owner at deploy (laws 16, 23, 56; road (b)): one owner state, of one
  seat, born with no T (the Lean's `birth`), an ownership for each seat, an
  \"open\" in the making act; signed where the Lean's `mustSign` asks (the
  base; a lane born with signatures on). No build of B to F holds this
  exception, so the join holds it (Sid, sitting 3, answer B)."
  [ctx have line a making?]
  (let [states (filter #(= :ownerstate (:kind %)) (:starts a))
        os (some-> (first states) :payload second second)
        seat-ids (set (map :id (:seats os)))
        owns (filter #(= :ownership (:kind %)) (:starts a))
        must-sign? (if making? (boolean (:signatures os)) true)]
    (cond
      (and must-sign? (not (signed? ctx have))) [:refused :backed]
      (not (and (= 1 (count states)) (= 1 (count (:seats os)))
                (or (not making?) (= 1 (count (filter #(= :lane (:kind %)) (:starts a)))))
                (= [0 0] (:slot (first states)))))
      [:refused :backed]
      (not (every? (fn [o] (some #(and (= (:id o) (:id %)) (= (:holder o) (:person %))) (:seats os))) owns)) [:refused :backed]
      (not (every? (fn [s] (some #(and (= (:id s) (:id %)) (= (:person s) (:holder %))) owns)) (:seats os))) [:refused :backed]
      (not (every? #(#{:lane :ownerstate :ownership} (:kind %)) (:starts a))) [:refused :backed]
      (seq (:ends a)) [:refused :backed]
      :else :taken)))

(defn- c-word [w]
  (case w
    (:does-nothing :not-one-owner-state :not-on-the-fixed-path :unlawful-owner-state :not-signed-in :holds-no-key) :code
    (:id-used :not-live :not-the-current-owner-state-of-an-owner-act) :live
    (:closed :timer-changes-after-close) :close
    :backed))

(defn- c-judge
  "C's judge of the act, in the Lean's order: Backed and the code before the
  close (asked again with the lane open), Backed before C's check of one
  owner state (asked again with the first state alone)."
  [ctx have line a policy]
  (let [o (merge (jf/c-opts policy) {})
        o (if (and (:deploy a) (signed-in? ctx have line policy a))
            (update o :signed-in? (fn [f] (fn [x] (or (f x) (= x (:who a))))))
            o)
        ca0 (jf/c-act-bare a (:started line))
        ca0 (assoc ca0 :signed? (signed? ctx have))
        pl (:place a)
        ca0 (if (and (vector? pl) (= :rec (first pl)) (seq (:starts a)) (every? #(= :key (:kind %)) (:starts a)))
              (assoc ca0 :place [:keys (second pl)])
              ca0)
        content (voices/content ca0)
        j (jf/judged line (:digest a) content)
        ca (update ca0 :starts (fn [sts] (mapv (fn [st] (if (= :voice (:kind st))
                                                          (-> st (assoc-in [:holds :signed?] (:signed? ca0))
                                                              (assoc-in [:holds :agrees-to]
                                                                        (jf/c-agrees-to (second (:payload (jf/by-id (:starts a) (:id st)))) (:digest a) content)))
                                                          st)) sts)))
        close? #{:closed :timer-changes-after-close}
        lanes (set (keep #(when (= :lane (:kind %)) (:id %)) (:started line)))
        ask (fn [ca j]
              (let [v (voices/judge o j ca)]
                (if (close? v)
                  (let [v2 (voices/judge o (update j :ended #(reduce disj % lanes)) ca)]
                    (if (or (= :taken v2) (close? v2)) v v2))
                  v)))
        v (ask ca j)
        v (if (= :not-one-owner-state v)
            (let [os? #(= :owner-state (:kind %))
                  ca1 (update ca :starts (fn [sts] (vec (concat (take 1 (filter os? sts)) (remove os? sts)))))
                  [full one-c] [(voices/content ca) (voices/content ca1)]
                  j1 (update j :started (fn [its] (mapv #(if (and (= :voice (:kind %)) (= full (get-in % [:holds :agrees-to])))
                                                           (assoc-in % [:holds :agrees-to] one-c) %)
                                                        its)))
                  v2 (ask ca1 j1)]
              (if (and (not= :taken v2) (#{:backed :live} (c-word v2))) v2 v))
            v)]
    (if (= :taken v)
      :taken
      (if (and (= :not-the-current-owner-state v) (some #(= :ownerstate (:kind %)) (:starts a))
               (let [[sid _] (jf/current-state (:started line))]
                 (some #(and (not= sid %) (= :ownerstate (:kind (jf/by-id (:started line) %)))) (:stands a))))
        [:refused :live]
        [:refused (c-word v)]))))

(defn t-backed?
  "The Lean's `tBacked`: the act is backed by T of the current owner state
  (C's `owner-act-backed?` for an owner act, `backed?` for any other)."
  [ctx have line a policy]
  (let [o (jf/c-opts policy)
        ca (assoc (jf/c-act-bare a (:started line)) :signed? (signed? ctx have))
        content (voices/content ca)
        j (jf/judged line (:digest a) content)
        vctx (voices/context o j ca)]
    (boolean (if (= :owner-act (:kind vctx)) (voices/owner-act-backed? vctx) (voices/backed? o j ca)))))

(defn- hangs? [it] (boolean (:hangs it)))

(defn- held-by? [it who]
  (or (= who (:holder it)) (and (= :everyone (:holder it)) (jf/person? who))))

(defn- hang-chain
  "The Lean's `ancestors` with hangOnly: the sources up from `it` while
  each item hangs on its source."
  [items it]
  (loop [x it out [] fuel (inc (count items))]
    (if (and x (pos? fuel) (:hangs x) (:src x))
      (recur (jf/by-id items (:src x)) (conj out (:src x)) (dec fuel))
      out)))

(declare named-rights)

(defn names-see?
  "The Lean's `namesSee` (law 59, D13): whether the act may name `it`, read
  only from the ids it stands on: an owner, by her ownership among them;
  her own item or everyone's; a permission, as its giver or a lender above
  it, by an id it stands on that still stands; an item of a part, by a
  right it stands on that sees the part; a person's record, that person; a
  hand only as its holder."
  [line seen a it]
  (let [items (:started line) who (:who a)
        named (set (:stands a))
        mine (filter #(held-by? % who) (keep #(jf/by-id items %) (:stands a)))
        stands-here? (fn [j] (and (named j) (stands/stands? seen j {})))]
    (boolean
     (or (some #(= :ownership (:kind %)) mine)
         (= who (:holder it)) (= :everyone (:holder it))
         (if (#{:given :lent :release} (:kind it))
           (or (and (not (:hangs it)) (some? (:src it)) (stands-here? (:src it))
                    (some-> (jf/by-id items (:src it)) (held-by? who)))
               (some #(and (stands-here? %) (= who (:holder (jf/by-id items %)))) (hang-chain items it)))
           (let [pl (:place it)]
             (cond (and (vector? pl) (= :part (first pl))) (:see (named-rights seen who (:stands a) (second pl)))
                   (and (vector? pl) (= :rec (first pl))) (= who (second pl))
                   :else (not= :hand (:kind it)))))))))

(defn named-rights [seen who stands part]
  (let [ctx (#'stands/context seen {})
        rs (for [i stands :let [it (get (:idx ctx) i)] :when it
                 :when (or (= :ownership (:kind it)) (and (#{:given :lent} (:kind it)) (= [:part part] (#'stands/right-place it))))
                 :when (#'stands/holds-it? ctx who it)]
             (#'stands/right-now ctx it [:part part]))]
    {:write (boolean (some :write rs)) :see (boolean (some #'stands/sees-part? rs))}))

(defn names-hers?
  "The Lean's `namesHers` and its `hiddenIsMissing` check of ends (law 59)."
  [line seen a outside]
  (let [items (:started line) who (:who a)
        sees (fn [i] (some->> (jf/by-id items i) (names-see? line seen a)))
        part (let [pl (:place a)] (when (and (vector? pl) (= :part (first pl))) (second pl)))
        see-part (delay (boolean (some-> part (#(:see (named-rights seen who (:stands a) %))))))]
    (and (every? (fn [st]
                   (and (every? (fn [i] (or (some #(= i (:id %)) (:starts a)) (contains? (set outside) i) (sees i)))
                                (keep identity [(:src st)]))
                        (or (not= :row (:kind st)) (nil? (:replaces st)) @see-part)
                        (or (= :row (:kind st)) (nil? (:replaces st)) (sees (:replaces st)))))
                 (:starts a))
         (every? #(or (nil? (jf/by-id items %)) (sees %)) (:ends a)))))

(defn voice-counts?
  "A voice of another that the act stands on names this act's content."
  [line a id]
  (let [it (jf/by-id (:started line) id)]
    (or (nil? it) (not= :voice (:kind it)) (= (:who a) (:holder it))
        (= [:names [:digest (:digest a)]] (vec (take 2 (:payload it)))))))

(defn draft-standing
  "Law 55, the Lean's `draftPairs`: the ids of the base an agent stands on
  in a lane it made while it is a draft. The lane's first owner state is
  the sender's own, and the policy holds a right to make lanes lent to her
  with a person seated in the current owner state at its end."
  [have line policy who]
  (let [first-os (have-item have (have-entry have [:first-state]))
        [_ os] (jf/current-state (:started line))]
    (if (and first-os os (jf/agent? who) (= who (:holder first-os)))
      (set (keep (fn [[w p id]] (when (and id (= w who) (some #(= p (:person %)) (:seats os))) id)) (:makers policy)))
      #{})))

(def ^:dynamic *outside* #{})

(defn- b-opts [policy]
  {:max-chain (:maxlends policy) :chain-ceiling 8 :one-owner-may {:give true :end-ordinary true}
   :outside *outside* :own-agent? (jf/own-agent? policy)})

(def ^:private not-built-starts
  {:upload "an upload: a hold on bytes" :the-making "the making of a lane" :the-door "a vault entry"})

(defn- part-of [pl] (when (and (vector? pl) (= :part (first pl))) (second pl)))

(defn standing
  "The sender's standing by F's table, after Live and where the act sits:
  `:taken`, `[:refused why]`, or `[:not-built what]`."
  [ctx have line a policy]
  (let [seen (b-seen line have)
        items (:started line)
        bo (b-opts policy)
        entry jf/table-entry
        starters (map #(:started-by (entry (:kind %))) (:starts a))
        ended (keep #(jf/by-id items %) (:ends a))
        cites-hand? (some #(= :hand (:kind (jf/by-id items %))) (:stands a))
        c-act? (or (some #{:owners-by-T :owner-act :herself :her-own-key} starters)
                   (some #(= :challenge (:kind %)) (:starts a))
                   (some #(#{:lane :voice :key :hold :vault :ownership} (:kind %)) ended)
                   (and (some #{:owners-by-T-or-handed} starters) (not cites-hand?)))
        parts (concat
               (for [st (:starts a) :let [sb (:started-by (entry (:kind st)))]]
                 (cond
                   (not-built-starts sb) [:not-built (not-built-starts sb)]
                   (and (= :owners-by-T-or-handed sb) cites-hand?) [:not-built "a change of the policy by its hand"]
                   (#{:give :lend} sb) (let [r (stands/may-start seen {:who (:who a) :stands (:stands a)} (jf/b-start a st) bo)]
                                         (if (= :yes (:answer r)) :taken [:refused :backed]))
                   (= :write sb) (if (and (part-of (:place a))
                                          (= :yes (:answer (stands/may-write seen (cond-> {:who (:who a) :stands (:stands a) :digest (:digest a)}
                                                                                     (:src st) (assoc :src (:src st)))
                                                                             (part-of (:place a)) bo))))
                                   :taken [:refused :backed])
                   (= :one-who-may-end sb)
                   (let [r (stands/may-end seen {:who (:who a) :stands (:stands a)} (:src st) bo)]
                     (if (= :yes (:answer r)) :taken [:refused :backed]))
                   (and (= :one-owner sb) (not= :challenge (:kind st)))
                   (if (some #(let [it (jf/by-id items %)] (and (= :ownership (:kind it)) (= (:who a) (:holder it)))) (:stands a))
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
        parts (map #(if (= :c %) (if c-act? (c-judge ctx have line a policy) [:refused :backed]) %) parts)
        parts (if (and (empty? (:starts a)) (empty? (:ends a))) [:taken] parts)]
    (or (when-not (signed-in? ctx have line policy a) [:refused :backed])
        (when (first-seat? ctx have line a) (birth-standing ctx have line a false))
        (when (making? ctx have line a)
          (if (= (:lane a) (ids/lane-id (:who a) (:pick a)))
            (birth-standing ctx have line a true)
            ;; R2: a lane's id is made from its maker and the making act's pick
            [:refused :code]))
        (when (some #{:the-making} starters) [:refused :backed])
        (first (filter #(= :refused (first %)) (filter vector? parts)))
        (first (filter #(= :not-built (first %)) (filter vector? parts)))
        (if c-act? (c-judge ctx have line a policy) :taken))))

;; ------------------------------------------------------------ the refusers

(defn- latest-of [have kind place]
  (when-let [id (have-entry have [:slot kind place [0 0]])] [(have-item have id)]))

(defn f-given [ctx have line a policy]
  (let [seen (b-seen line have)
        o (jf/c-opts policy)
        ca (jf/c-act-bare a (:started line))
        content (voices/content ca)
        j (jf/judged line (:digest a) content)
        vctx (voices/context o j ca)
        root (jf/count-root policy (:started line) a)
        holds (:holds (voices/current-owner-state j))
        timer-on? (fn [content] (boolean (voices/switches-the-timer-on? holds content)))
        taken (keep (fn [id] (let [it (have-item have id)]
                               (when it (cond-> {:id id :root root :place (:place it) :kind (jf/fk (:kind it))
                                                 :slot (:slot it) :replaces (:replaces it)}
                                          (have-entry have [:replaced id]) (assoc :kind :replaced-row)))))
                    (map second (get have [:last [:counted (:place a) root] 256])))]
    {:open? (not (voices/closed? j))
     :limit (some (fn [it] (let [[_ [k n]] (:payload it)] (when (= :num k) n))) (latest-of have :limit (:place a)))
     :cap (:cap policy)
     :count (allowed/count-for (vec (reverse taken)) (fn [e] (boolean (and (:id e) (stands/stands? seen (:id e) {})))) root (:place a))
     :rules [] :stale :latest
     :global []
     :rows (fn [] (vec (mapcat (fn [st] (when (= :row (:kind st))
                                          (reverse (map second (get have [:last [:rows (:place a) (:slot st)] 256])))))
                               (:starts a))))
     :may-see? (boolean (and (part-of (:place a)) (:see (named-rights seen (:who a) (:stands a) (part-of (:place a))))))
     :root root
     :rests-on-silence? (boolean (and (some #(= :ownerstate (:kind %)) (:starts a)) (voices/removal-by-silence? vctx)))
     :silent-shape? (constantly false)
     :timer-on? (timer-on? ca)
     :timer-on-shape? (constantly false)}))

(defn lawful-state?
  "Laws 17, 18 on a proposed owner state, counted per person (the Lean's
  `lawfulState` with `perPerson`)."
  [os]
  (let [ws (map :weight (:seats os)) T (:T os)]
    (and (some? T) (<= 1 T) (every? #(<= 1 %) ws) (<= T (reduce + 0 ws))
         (or (< (count ws) 2) (every? #(< % T) ws))
         (apply distinct? (or (seq (map :person (:seats os))) [nil])))))

(defn code-refusal
  "The code's own refusers, the first of the refusers at every level, as the
  Lean's `refuser` asks them after Backed: the act's size with what it
  stands on (16), an act that does nothing, one start into a slot, each
  owner state lawful, and each ownership it starts held by a person signed
  in (or the base's first owner while the deploy's lock is open) who holds
  a key where the base or the owner state asks for signatures. D's
  `code-fault` asks the second and third; the join holds the rest."
  [ctx have line a policy dl da in]
  (let [states (keep #(when (= :ownerstate (:kind %)) (second (second (:payload %)))) (:starts a))
        base? (:base? ctx)]
    (cond
      (< 16 (+ (count (:starts a)) (count (:ends a)) (count (:stands a)))) :code
      (editions/code-fault dl da in) :code
      (not (every? lawful-state? states)) :code
      (not (every? (fn [st]
                     (or (not= :ownership (:kind st))
                         (let [p (:holder st)]
                           (and (jf/person? p)
                                (or (some #{p} (:signedin policy))
                                    (and (deploy-open? ctx have) (= p (first-owner ctx have))))
                                (or (not (or base? (some :signatures states)))
                                    (some #(= p (first %)) (:keys policy)))))))
                   (:starts a)))
      :code)))

(defn f-inputs [policy items]
  (allowed/inputs
   {:table kinds/table :ceilings (assoc allowed/ceilings :facts 16) :stale :latest
    :person-of identity
    :signed-in? (fn [p] (boolean (some #{p} (:signedin policy))))
    :who-may-make-a-lane (if (:lanesbyright policy) :holders-of-the-right :anyone-signed-in)
    :holds-the-right? (fn [x] (boolean (some #(= x (first %)) (:makers policy))))
    :lent-the-right? (jf/lent-the-right? policy)
    :kind-of (fn [id] (some-> (jf/by-id items id) :kind jf/fk))}))

;; ------------------------------------------------------------- the judge

(defn- d-in [ctx line a policy seen]
  (editions/inputs
   {:made-by? (constantly true)
    :kinds @jf/d-kinds :record-of jf/whose-record
    :stands? (fn [_ id] (stands/stands? seen id {}))
    :stale-in-live? false
    :refuse-an-act-that-does-nothing? true
    :base? (boolean (:base? ctx))}))

(defn used-up
  "The ids a taken act uses up (the Lean's `usedBy`, D7): C's voices among
  the ids it stands on that agree to it (law 53), and B's covers of one
  exact act its writes stand on (law 29)."
  [ctx have line a policy]
  (let [ca (jf/c-act-bare a (:started line))
        content (voices/content ca)
        by-c (voices/used-by (jf/judged line (:digest a) content) ca)
        part (part-of (:place a))
        writes (filter #(= :write (:started-by (jf/table-entry (:kind %)))) (:starts a))
        by-b (when part
               (stands/used-by (b-seen line have)
                               ;; a row of the store's form names no source: it is
                               ;; written under what the act stands on, so each cover
                               ;; of one exact act it stands on that reaches it is used
                               {:who (:who a) :stands (:stands a) :ends (:ends a) :digest (:digest a)
                                :srcs (vec (distinct (mapcat #(if (:src %) [(:src %)] (:stands a)) writes)))}
                               part (b-opts policy)))]
    (vec (distinct (concat by-c by-b)))))

(defn judge
  "The verdict and effects of edition 1, in the Lean's order."
  [ctx have]
  (let [arrived (:act ctx)
        point (:point ctx)
        line0 (view ctx have)
        a (jf/core-act arrived (:sent ctx) point #(have-item have %))
        persons (distinct (concat [(:who a)] (keep #(when (jf/person? (:holder %)) (:holder %)) (:started line0))
                                  (keep #(when (jf/person? (:holder %)) (:holder %)) (:starts a))
                                  (when (jf/agent? (:who a)) [(:who a)])))
        policy (policy-of ctx have persons)
        line line0
        seen (b-seen line have)
        dl (jf/d-line line)
        da (jf/d-act a)
        in (d-in ctx line a policy seen)
        outside (draft-standing have line policy (:who a))
        lived (live/live dl da (assoc in :outside-ids outside))
        notes (atom {})
        voiced (delay (t-backed? ctx have line a policy))
        verdict
        (binding [*outside* outside]
         (cond
          (not= :taken lived) lived
          ;; the Lean's Live: what she names she may see, unless T backs the act
          (not (or (names-hers? line seen a outside) @voiced)) [:refused :live]
          (not (every? #(voice-counts? line a %) (:stands a))) [:refused :live]
          (not (editions/placed? dl da (:kinds in) (:record-of in))) [:refused :code]
          :else
          (let [s (standing ctx have line a policy)]
            (cond
              (and (vector? s) (= :not-built (first s))) (do (swap! notes assoc :not-built (second s)) [:refused :code])
              (vector? s) s
              (code-refusal ctx have line a policy dl da in) [:refused :code]
              :else
              (let [fin (f-inputs policy (:started line))
                    fa (jf/f-act a)
                    g (f-given ctx have line a policy)
                    lv (allowed/level fin g fa)
                    r (allowed/refuser fin (assoc g :level lv) fa)]
                (swap! notes assoc :level lv)
                (if r [:refused (:refused-by r)] :taken))))))
        taken? (= :taken verdict)
        root (jf/count-root policy (:started line) a)]
    {:verdict verdict
     :effects (if taken?
                {:starts (mapv (fn [st] (assoc st :place (:place a) :stamp (:stamp a) :giver (:who a))) (:starts a))
                 :ends (vec (distinct (concat (:ends a) (binding [*outside* outside] (used-up ctx have line a policy)))))
                 :counted-to root
                 :adds-a-point? (and (:base? ctx)
                                     (or (= :policy (:place a)) (and (vector? (:place a)) (= :rec (first (:place a))))
                                         (some #(#{:signinway :cap :lendmax :lanesby :globalrule :key :vault :maker :agentof} (:kind %)) (:starts a))))}
                {:starts [] :ends []})
     :notes (assoc @notes :have have :place-of-act (:place a) :core-act a)}))

;; ----------------------------------------------------------- the edition

(defn copies
  "What a taken act of the base copies to every task: each piece of the
  policy and each item of a person's record that it changed, as the base's
  own entries now hold them."
  [ctx have effects]
  [])

(def edition
  {:edition 1 :needs needs :judge judge :copies copies :pin nil})

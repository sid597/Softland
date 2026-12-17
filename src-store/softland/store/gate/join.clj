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
  holds none. The rules of that form that an act breaks come with it
  (`:broken`), and are the code's word in the code's place: after Live and
  Backed."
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

(defn- at-keys?
  "The act sits in a person's record in the base, where her keys are."
  [base? act]
  (and base? (= :person (first (:place act)))))

(defn- ids-to-read
  "The ids whose items the judge reads: those the act names, each item's
  source up its chain, the narrowings and the slot items folded for it,
  the owner state and its seats, the items a challenge or a voice names,
  and at a person's keys the key that signs, one key the sender holds now
  and the last she was ever given (laws 32, 56)."
  [arrived base? have]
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
             (when (at-keys? base? arrived)
               (concat (some-> (get-in arrived [:signature :key]) list)
                       (take 1 (sort-by str (keys (policy-value {:base? base?} have [:keys-of (:who arrived)]))))))
             (keep :src items) (keep :replaces items) (keep :against items)
             (mapcat (fn [it] (let [[pk pv] (:payload it)] (when (= :body pk) (when (= :owners (first pv)) (map :id (:seats (second pv))))))) items)
             (keep (fn [it] (let [[pk _ under] (:payload it)] (when (= :names pk) under))) items)
             (keep identity [head open first-item first-state])
             slots narrowings counted held))))

(def ^:private leaves-read
  "How many of the latest leaves for a new first key the judge reads (law
  56). A leave before them is not seen, and the key is then refused."
  8)

(defn- payloads
  "The payloads of the act's `:facts` of one kind."
  [act k]
  (keep #(when-not (act/row? %) (get % k)) (:facts act)))

(defn- clock-persons
  "The persons whose clock of law 21 the act reads or moves beside its
  sender's: the one it challenges, the one it seats, the one it removes."
  [act have]
  (when (= [:fixed-path] (:place act))
    (let [holder #(let [it (have-item have %)] (when (= :ownership (:kind it)) (:holder it)))]
      (distinct (concat (keep #(holder (:against %)) (payloads act :softland.store/challenge))
                        (map :person (payloads act :softland.store/ownership))
                        (keep holder (:ends act)))))))

(defn- counted-to
  "Law 43: the person the act is counted to, from what has been read."
  [act base? have items]
  (let [who (:who act)
        p (when (jf/agent? who) (ffirst (policy-value {:base? base?} have [:agent who])))]
    (jf/count-root {:agents (if p [[who p]] [])} items {:who who :stands (:stands-on act)})))

(defn needs
  "The reads still wanted: every key the view below reads, for the act and
  what has been read so far."
  [{:keys [act base?]} have]
  (let [who (:who act)
        place (jf/core-place (:place act))
        items (items-of-have have)
        ids (ids-to-read act base? have)
        persons (distinct (concat [who]
                                  (keep #(when (jf/person? (:holder %)) (:holder %)) items)
                                  (keep (fn [f] (when-not (act/row? f) (:person (val (first f))))) (:facts act))))
        ;; whose agent each is, and what right to make lanes each is lent: the
        ;; sender, those she gives or lends to and records (laws 24, 55, 60), and
        ;; in the base those whose records the act may end
        agents (distinct (filter jf/agent? (concat [who]
                                                   (mapcat (fn [f] (when-not (act/row? f) ((juxt :holder :agent) (val (first f))))) (:facts act))
                                                   (when base? (map :holder items)))))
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
      ;; an item of a slot stands while it is the latest there
      (for [it items :when (and (some? (:slot it)) (not= :row (:kind it)))] [:entry [:slot (:kind it) (:place it) (:slot it)]])
      (for [k policy-names] (policy-read base? k))
      (for [p persons k [[:keys-of p] [:signed-in p] [:makers p]]] (policy-read base? k))
      (for [x agents k [[:agent x] [:makers x]]] (policy-read base? k))
      ;; a lend of a right to make lanes stands while the right it is lent from does
      (for [x agents [_ p] (policy-value {:base? base?} have [:makers x])] (policy-read base? [:makers p]))
      ;; the clock of law 21 (the keys `softland.store.gate.seam/clock-writes` writes)
      (for [p (clock-persons act have) k jf/fixed-acts] [:entry [:clock p k]])
      (when (at-keys? base? act)
        [[:last [:held-by who :key] 1] [:last [:held-by who :keyleave] leaves-read]])
      (when-let [kid (get-in act [:signature :key])] [(policy-read base? [:key kid])])
      ;; the rows of each cell the act writes (the stale rule reads them)
      (for [f (:facts act) :when (act/row? f)] [:last [:rows place [(:e f) (:k f)]] 256])
      ;; the person the act is counted to, and what she holds in the part
      (when (= :part (first (:place act)))
        (let [root (counted-to act base? have items)]
          (concat
           [[:last [:counted place root] 256] [:entry [:person-count place root]]]
           ;; whether each row counted is live in its cell (law 43)
           (for [[_ id] (get have [:last [:counted place root] 256])
                 :let [it (have-item have id)]
                 :when (= :row (:kind it))]
             [:entry [:replacing place (:slot it)]]))))))))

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
     ;; [holder root id from]: a person's own right, or a lend of one to her
     ;; agent, which stands while the right it is lent from does (laws 25, 55)
     :makers (vec (mapcat (fn [p] (keep (fn [[x pp id from]]
                                          (when (or (nil? from) (some #(= from (nth % 2)) (pv [:makers pp]))) [x pp id]))
                                        (pv [:makers p])))
                          persons))
     :agents (vec (keep (fn [p] (when-let [q (ffirst (pv [:agent p]))] [p q])) persons))}))

(defn open-challenges
  "The challenges that law 21's clock holds open, one for each ownership
  read whose holder has one, in C's form. Each kind of act she may send on
  the fixed path has an entry: her latest of it, and the earliest challenge
  after that. Of the kinds the owner state says stop her clock, the latest
  act's entry holds the earliest challenge that no act of hers answers."
  [have items]
  (let [stops (jf/stops-of (second (jf/current-state items)))]
    (vec (for [it items :when (= :ownership (:kind it))
               :let [entries (keep #(have-entry have [:clock (:holder it) %]) stops)
                     open (:challenge (last (sort-by #(or (:position %) Long/MIN_VALUE) entries)))]
               :when open]
           (jf/open-challenge (:id it) open)))))

(defn view
  "The part of the line the judge reads: {:started :ended :open-challenges},
  the items in the order they were started, with the folds the code keeps."
  [ctx have]
  (let [items (items-of-have have)
        ended (set (keep (fn [[[shape k] v]] (when (and (= :entry shape) (vector? k) (= :ended (first k)) (some? v)) (second k))) have))]
    {:started items :ended ended :open-challenges (open-challenges have items)}))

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

(defn- states-of [a] (keep #(when (= :ownerstate (:kind %)) (second (second (:payload %)))) (:starts a)))

(defn- must-sign?
  "Law 32, the Lean's `mustSign`: an act on the fixed path is signed in the
  base and in a lane that opted in; a making act, when its lane is born with
  signatures on."
  [ctx have line a]
  (boolean
   (and (= :fixed (:place a))
        (if (and (not (:base? ctx)) (nil? (have-entry have [:open])) (nil? (have-entry have [:owners])))
          (some :signatures (states-of a))
          (or (:base? ctx) (:signatures (second (jf/current-state (:started line)))))))))

(defn- on-keys?
  "The Lean's `onKeys`: in a person's record, it starts or ends a key."
  [line a]
  (and (vector? (:place a)) (= :rec (first (:place a)))
       (boolean (or (some #(= :key (:kind %)) (:starts a))
                    (some #(= :key (:kind (jf/by-id (:started line) %))) (:ends a))))))

(defn- leave-for?
  "The Lean's `leaveFor` (law 56): a live leave of the owners for her to add
  a new first key, with no key of hers started after it."
  [line who]
  (let [hers (filter #(= who (:holder %)) (:started line))
        since (reverse (take-while #(not= :key (:kind %)) (reverse hers)))]
    (boolean (some #(and (= :keyleave (:kind %)) (not ((:ended line) (:id %)))) since))))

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
  (let [o (jf/c-opts policy (:base? ctx) (:started line))
        ;; laws 30, 56: she signed in through a live way to send this act, which
        ;; is what a first key asks; law 16 asks of a new owner what the base's
        ;; record says, the first owner at deploy apart
        o (if (or (some #(= :key (:kind %)) (:starts a)) (and (:deploy a) (signed-in? ctx have line policy a)))
            (update o :signed-in? (fn [f] (fn [x] (or (f x) (= x (:who a))))))
            o)
        ;; law 56: on the owners' leave, a new first key while she holds none
        o (if (leave-for? line (:who a)) (assoc o :first-key-means :whenever-she-holds-none) o)
        ca0 (jf/c-act-bare a (:started line))
        ca0 (assoc ca0 :signed? (signed? ctx have))
        pl (:place a)
        ca0 (if (on-keys? line a) (assoc ca0 :place [:keys (second pl)]) ca0)
        content (voices/content ca0)
        j (jf/judged line (:digest a) content)
        ca (update ca0 :starts (fn [sts] (mapv (fn [st]
                                                 (case (:kind st)
                                                   :voice (-> st (assoc-in [:holds :signed?] (:signed? ca0))
                                                              (assoc-in [:holds :agrees-to]
                                                                        (jf/c-agrees-to (second (:payload (jf/by-id (:starts a) (:id st)))) (:digest a) content)))
                                                   ;; a further key is signed by one she holds now (law 56)
                                                   :signing-key (cond-> st (:signed? ca0) (assoc :holds {:signed-by (get-in a [:signature :key])}))
                                                   st))
                                               sts)))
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
  (C's `owner-act-backed?` for an owner act, `backed?` for any other); by
  nothing where the line has none."
  [ctx have line a policy]
  (let [o (jf/c-opts policy (:base? ctx) (:started line))
        ca (assoc (jf/c-act-bare a (:started line)) :signed? (signed? ctx have))
        content (voices/content ca)
        j (jf/judged line (:digest a) content)
        vctx (voices/context o j ca)]
    (boolean (when (:current vctx)
               (if (= :owner-act (:kind vctx)) (voices/owner-act-backed? vctx) (voices/backed? o j ca))))))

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

(defn- part-of [pl] (when (and (vector? pl) (= :part (first pl))) (second pl)))

(defn- owns-now?
  "The Lean's `ownsNow` (law 59): an ownership of hers is among the ids the
  act stands on."
  [line a]
  (boolean (some #(let [it (jf/by-id (:started line) %)] (and (= :ownership (:kind it)) (= (:who a) (:holder it)))) (:stands a))))

(defn- piece? [kind] (and (not= :hand kind) (= :the-policy (:sits (jf/table-entry kind)))))

(defn- handed?
  "Law 22: she stands on a hand of hers of this piece of the policy."
  [line a kind]
  (boolean (some #(let [it (jf/by-id (:started line) %)]
                    (and (= :hand (:kind it)) (= (:who a) (:holder it)) (= [:body [:piece kind]] (:payload it))))
                 (:stands a))))

(defn- lends-the-right?
  "Laws 24, 55, 60: a right to make lanes that she holds and stands on, lent
  to her own agent."
  [line a policy st]
  (let [src (jf/by-id (:started line) (:src st))]
    (boolean (and (= :maker (:kind src)) (= (:who a) (:holder src)) (some #{(:id src)} (:stands a))
                  (jf/agent? (:holder st)) ((jf/own-agent? policy) (:who a) (:holder st))
                  ;; law 44: a chain of one lend, under the policy's number
                  (<= 1 (or (:maxlends policy) 1))))))

(defn seats-account?
  "The Lean's `seatsAccount` (law 17): each seat is a live ownership the act
  keeps or one it starts, held by the seat's person; each live ownership is
  a seat or ended by the act; each ownership it starts is a seat."
  [line a os]
  (let [own (filter #(and (= :ownership (:kind %)) (not ((:ended line) (:id %)))) (:started line))
        new (filter #(= :ownership (:kind %)) (:starts a))
        ends (set (:ends a))
        is? (fn [s it] (and (= (:id s) (:id it)) (= (:person s) (:holder it))))
        seat? (fn [it] (some #(= (:id it) (:id %)) (:seats os)))]
    (boolean (and (every? (fn [s] (or (and (some #(is? s %) own) (not (ends (:id s)))) (some #(is? s %) new))) (:seats os))
                  (every? #(or (seat? %) (ends (:id %))) own)
                  (every? seat? new)
                  (or (empty? (:seats os)) (apply distinct? (map :id (:seats os))))))))

(def ^:private c-starts
  "The kinds whose start C judges, as an act of its own."
  #{:here :challenge :voice :key})

(def ^:private c-ends #{:voice :key})

(defn- c-acts
  "The act as C judges it. C's act is one thing the owners do; the Lean asks
  each start and end by itself, so each mark, voice and key is an act to C,
  and what is left of an owner act or a close is one."
  [line a]
  (let [ended-kind #(:kind (jf/by-id (:started line) %))]
    (concat (for [st (:starts a) :when (c-starts (:kind st))] (assoc a :starts [st] :ends []))
            (for [e (:ends a) :when (c-ends (ended-kind e))] (assoc a :starts [] :ends [e]))
            (when (or (some #(= :ownerstate (:kind %)) (:starts a)) (some #(= :lane (ended-kind %)) (:ends a)))
              [(assoc a :starts (vec (remove #(c-starts (:kind %)) (:starts a)))
                      :ends (vec (remove #(c-ends (ended-kind %)) (:ends a))))]))))

(defn- start-backed?
  "The Lean's `startBacked` for one start, but for what C judges (`c-acts`)."
  [ctx line a policy seen voiced st]
  (let [who (:who a) items (:started line) kind (:kind st)
        yes? #(= :yes (:answer %))
        act {:who who :stands (:stands a)}]
    (boolean
     (and
      ;; law 56: a kind of the base's sits only in the base
      (or (:base? ctx) (not (kinds/base-only (:sits (jf/table-entry kind)))))
      (or (not= :everyone (:holder st)) (#{:given :narrowing} kind))
      (case kind
        :row (and (part-of (:place a))
                  (yes? (stands/may-write seen (cond-> (assoc act :digest (:digest a)) (:src st) (assoc :src (:src st)))
                                          (part-of (:place a)) (b-opts policy))))
        :given (yes? (stands/may-start seen act (jf/b-start a st) (b-opts policy)))
        :lent (if (= [:body [:none]] (:payload st))
                (lends-the-right? line a policy st)
                (yes? (stands/may-start seen act (jf/b-start a st) (b-opts policy))))
        ;; law 26: a narrowing names a permission that stands
        :narrowing (and (stands/stands? seen (:src st) {}) (yes? (stands/may-end seen act (:src st) (b-opts policy))))
        (:limit :setting) (owns-now? line a)
        :maker (and (jf/person? (:holder st)) (owns-now? line a))
        :ownership (some (fn [os] (some #(and (= (:id %) (:id st)) (= (:person %) (:holder st))) (:seats os))) (states-of a))
        ;; C asks whether the state is lawful before whether T backs it; the
        ;; Lean asks the code after Backed
        :ownerstate (and (seats-account? line a (second (second (:payload st)))) @voiced)
        (:hand :keyleave) (and (jf/person? (:holder st)) @voiced)
        ;; law 60: she records her own agent, whose id is made from her (R2)
        :agentof (and (= [:rec who] (:place a)) (jf/agent? (:holder st))
                      (= (ids/party-uuid (:holder st)) (ids/agent-id who (:pick st))))
        ;; law 59: hers by an ownership the act names, whoever had a seat before
        (:here :challenge :voice) (owns-now? line a)
        :key true
        (and (piece? kind) (or @voiced (handed? line a kind))))))))

(defn- end-backed?
  "The Lean's `endBacked` for one end, but for what C judges (`c-acts`)."
  [line a policy seen voiced it]
  (let [who (:who a) kind (:kind it)]
    (boolean
     (case kind
       (:given :lent) (= :yes (:answer (stands/may-end seen {:who who :stands (:stands a)} (:id it) (b-opts policy))))
       (:hand :maker) (or (= who (:holder it)) (owns-now? line a))
       :agentof (and (= [:rec who] (:place a)) (= (:place it) (:place a)))
       :keyleave @voiced
       :ownership (some (fn [os] (not-any? #(= (:id it) (:id %)) (:seats os))) (states-of a))
       :lane @voiced
       (:voice :key) true
       (and (piece? kind) (or @voiced (handed? line a kind)))))))

(defn standing
  "The sender's standing, after Live and where the act sits, as the Lean's
  `Backed` asks it: `:taken` or `[:refused why]`. First what it asks of every
  act (the sign-in, who sends it, its signature, a voice alone), then each
  start and each end. B answers for the permissions, C for what the owners
  do together; the join holds what is only a look at the table and at what
  the act stands on. C's words that come after Backed (the code's, the
  close's) come last."
  [ctx have line a policy]
  (let [items (:started line)
        seen (b-seen line have)
        voiced (delay (t-backed? ctx have line a policy))
        hers? (delay (signed? ctx have))
        ended (keep #(jf/by-id items %) (:ends a))
        making? (making? ctx have line a)
        refused? (fn [ok] (when-not ok [:refused :backed]))]
    (or (refused? (signed-in? ctx have line policy a))
        ;; law 23: `:system` sends only the door's kinds, and the store's form holds none
        (refused? (not (and (= :system (:who a)) (or (seq (:starts a)) (seq (:ends a)) (seq (:stands a))))))
        (refused? (or (not (must-sign? ctx have line a)) @hers?))
        (refused? (or (not (on-keys? line a)) @hers? (first-key? line a)))
        (refused? (or (not-any? #(= :voice (:kind %)) (:starts a)) (and (= 1 (count (:starts a))) (empty? (:ends a)))))
        (if (or making? (first-seat? ctx have line a))
          (let [born (birth-standing ctx have line a making?)]
            ;; R2: a lane's id is made from its maker and the making act's pick
            (if (and (= :taken born) making? (not= (:lane a) (ids/lane-id (:who a) (:pick a))))
              [:refused :code]
              born))
          (or (refused? (every? #(start-backed? ctx line a policy seen voiced %) (:starts a)))
              (refused? (every? #(end-backed? line a policy seen voiced %) ended))
              (let [words (remove #{:taken} (map #(c-judge ctx have line % policy) (c-acts line a)))]
                (some (fn [w] (some #{[:refused w]} words)) [:live :backed :code :close]))
              :taken)))))

;; ------------------------------------------------------------ the refusers

(defn- latest-of [have kind place]
  (when-let [id (have-entry have [:slot kind place [0 0]])] [(have-item have id)]))

(defn f-given [ctx have line a policy]
  (let [seen (b-seen line have)
        o (jf/c-opts policy (:base? ctx) (:started line))
        ca (jf/c-act-bare a (:started line))
        content (voices/content ca)
        j (jf/judged line (:digest a) content)
        vctx (voices/context o j ca)
        root (jf/count-root policy (:started line) a)
        holds (:holds (voices/current-owner-state j))
        timer-on? (fn [content] (boolean (voices/switches-the-timer-on? holds content)))
        taken (keep (fn [[n id]] (let [it (have-item have id)]
                               (when it (cond-> {:id id :root root :place (:place it) :kind (jf/fk (:kind it))
                                                 :slot (:slot it) :replaces (:replaces it)}
                                          ;; a row before the last that replaces in its cell is not live (law 43)
                                          (and (= :row (:kind it)) (< n (or (have-entry have [:replacing (:place it) (:slot it)]) n)))
                                          (assoc :kind :replaced-row)))))
                    (get have [:last [:counted (:place a) root] 256]))]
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
  `code-fault` asks the second and third; the join holds the rest. With
  them, each rule of the act's form that the act breaks (`:broken`, the
  words of `softland.store.act/rules`): the door's own check, in the place
  the Lean gives the code."
  [ctx have line a policy dl da in]
  (let [states (keep #(when (= :ownerstate (:kind %)) (second (second (:payload %)))) (:starts a))
        base? (:base? ctx)]
    (cond
      (seq (:broken ctx)) :code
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
                                  (filter jf/agent? (cons (:who a) (map :holder (:starts a))))))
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
        root (jf/count-root policy (:started line) a)
        used (if taken? (binding [*outside* outside] (used-up ctx have line a policy)) [])]
    {:verdict verdict
     :effects (if taken?
                {:starts (mapv (fn [st] (assoc st :place (:place a) :stamp (:stamp a) :giver (:who a))) (:starts a))
                 :ends (vec (distinct (concat (:ends a) used)))
                 ;; what the act used up, which she did not end (laws 21, 53)
                 :used used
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

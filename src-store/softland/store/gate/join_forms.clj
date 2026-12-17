(ns softland.store.gate.join-forms
  "The forms of the join (`softland.store.gate.join`): the store's act in
  the core's form, and the core's form in each build's.

  The core's form is the Lean's own (`proofs/Machine/Core.lean`, `Item`,
  `Start`, `Payload`), as brief G's harness writes it: an item is {:id
  :kind :holder :payload :slot :src :hangs :replaces :place :stamp}, a
  payload `[:body x]` or `[:names content under]`, a place `[:part p]`,
  `:fixed`, `:policy` or `[:rec person]`. The gate keeps each item it
  starts in this form under the judge's key `[:started id]`, with what the
  code's `writes` adds. Edition 1 reads it; a later edition may read
  another form of its own, from the same act kept whole.

  The maps from the core's form to B's, C's, D's and F's are the ones
  brief G's harness found to hold each build to the machine
  (`proofs/compare/src/softland/compare/conform/{b,c,d,f}.clj`), copied
  here and changed only where the store's form differs from the harness's:
  a person is any `:person.<id>`, an id is the store's, a voice names a
  content digest and not a content."
  (:require [clojure.string :as str]
            [softland.store.act :as act]
            [softland.store.door.digest :as digest]
            [softland.store.door.ids :as ids]
            [softland.store.gate.allowed :as allowed]
            [softland.store.gate.kinds :as kinds]
            [softland.store.gate.voices :as voices]))

;; ------------------------------------------------------------- parties

(defn person? [p] (= :person (act/party-kind p)))
(defn agent? [p] (= :agent (act/party-kind p)))
(defn run? [p] (= :run (act/party-kind p)))

(defn by-id [items id] (some #(when (= id (:id %)) %) items))

;; ------------------------------------------- the store's act, the core's form

(def piece-kind
  "A piece of the policy by its name, as the core's kind."
  {:sign-in-way :signinway :cap :cap :longest-chain-of-lends :lendmax
   :who-may-make-a-lane :lanesby :pace-of-making-lanes :lanespace :door-distances :doordistances})

(defn core-place [pl]
  (case (first pl)
    :part pl
    :fixed-path :fixed
    :policy :policy
    :person [:rec (second pl)]))

(defn store-place [pl]
  (cond (= :fixed pl) [:fixed-path]
        (= :policy pl) [:policy]
        (= :rec (first pl)) [:person (second pl)]
        :else pl))

(defn- right-of
  "A permission's or a narrowing's right in the core's form."
  [{:keys [covers see write give]}]
  (let [[k part digest] covers]
    (cond-> {:part part :see (boolean see) :write (boolean write) :give (boolean give)}
      (= :exact k) (assoc :exact digest :digest digest))))

(defn- store-entry [fact] (first fact))

(def everyone
  "The store's two words for everyone (`softland.store.act`), each the
  core's one holder `:everyone` (law 24). The word she wrote is kept beside
  it, under `:everyone-as`, for a read that tells the two apart."
  #{:anyone :anyone-signed-in})

(defn- held-by-party
  "The holder that a permission names, in the core's form."
  [it holder]
  (if (everyone holder)
    (assoc it :holder :everyone :everyone-as holder)
    (assoc it :holder holder)))

(def owner-defaults
  "What an owner state says beside its seats, T, timer and signatures, at the
  core's defaults (`OwnerState`): how voices are counted, law 53's three
  voice defaults, and what stops a challenged owner's clock (law 21)."
  {:counting :weights
   :voice {:dies-with-state true :taken-back true :lent false}
   :stops-clock :any-taken-act-on-the-fixed-path})

(def fixed-acts
  "The kinds of act on the fixed path that law 21's clock tells apart (the
  core's `FixedAct`): `softland.store.gate.seam/clock-writes` keeps an entry
  for each."
  [:here :voice :challenge :owner-act :close :take-back :other])

(defn stops-of
  "Which of them stop a challenged owner's clock, by her owner state's word."
  [os]
  (case (:stops-clock os (:stops-clock owner-defaults))
    :any-taken-act-on-the-fixed-path fixed-acts))

(defn core-start
  "One entry of the act's `:facts` as the core's start. `item` gives an
  item that the gate holds, by id, in the core's form (or nil), for what
  the store's form leaves to the item it names: a narrowing's holder, a
  voice's ownership, the person a challenge is against."
  [arrived id fact item]
  (let [who (:who arrived)
        base {:id id :holder who :slot nil :src nil :hangs false :replaces nil}]
    (if (act/row? fact)
      (assoc base :kind :row
             :payload [:body [:row (if (contains? fact :is) (:is fact) [:text (:text fact)]) nil nil]]
             :slot [(:e fact) (:k fact)] :replaces (:replaces fact))
      (let [[k v] (store-entry fact)
            kind (keyword (name k))]
        (case kind
          :given (assoc (held-by-party base (:holder v)) :kind :given :payload [:body [:right (right-of v)]] :src (:from v))
          :lent (assoc (held-by-party base (:holder v)) :kind :lent :payload [:body [:right (right-of v)]] :src (:from v) :hangs true)
          :narrowing (assoc base :kind :narrowing :holder (:holder (item (:of v)))
                            :payload [:body [:right (right-of (:to v))]] :src (:of v))
          :ownership (assoc base :kind :ownership :holder (:person v) :payload [:body [:none]])
          :owner-state (assoc base :kind :ownerstate :slot [0 0]
                              :payload [:body [:owners (merge {:seats (mapv (fn [s] {:id (:ownership s) :person (:person s) :weight (:weight s)})
                                                                            (:seats v))
                                                               :T (:T v) :timer (:timer v) :signatures (boolean (:signatures v))}
                                                              (select-keys v (keys owner-defaults)))]]
                              ;; the state it is written against is named in `:stands-on`
                              :replaces (some #(when (= :ownerstate (:kind (item %))) %) (:stands-on arrived)))
          :open (assoc base :kind :lane :payload [:body [:none]])
          :voice (assoc base :kind :voice :payload [:names [:digest (:agrees-to v)] (:under v)] :hangs true
                        ;; the ownership it is given from: one of hers that the act names
                        :src (some #(let [it (item %)] (when (and (= :ownership (:kind it)) (= who (:holder it))) %))
                                   (:stands-on arrived)))
          :challenge (assoc base :kind :challenge :payload [:body [:person (:holder (item (:against v)))]]
                            :against (:against v))
          :i-am-here (assoc base :kind :here :payload [:body [:none]])
          :setting (assoc base :kind :setting :payload [:body [:num (:value v)]] :slot (:name v))
          :limit (assoc base :kind :limit :payload [:body [:num (:at-most v)]] :slot [0 0])
          :piece (let [pk (piece-kind (:piece v))]
                   (assoc base :kind pk :piece-name (:piece v)
                          ;; the number the core reads of a piece: a cap's at-most, whether
                          ;; only holders of a right make lanes, the value as it is
                          :payload [:body [:num (case (:piece v)
                                                  :cap (:at-most (:value v))
                                                  :who-may-make-a-lane (if (= :holders-of-a-right (:value v)) 1 0)
                                                  (:value v))]]
                          ;; a piece that lasts until replaced has the one slot of its place
                          :slot (when (= :until-replaced (:lasts (get kinds/table (get {:lendmax :lend-max :lanesby :lanes-by :lanespace :lanes-pace :doordistances :door-distances} pk pk))))
                                  [0 0])))
          :hand (assoc base :kind :hand :holder (:holder v) :payload [:body [:piece (piece-kind (:piece v))]])
          :key (assoc base :kind :key :payload [:body [:num (:public v)]])
          :leave (assoc base :kind :keyleave :holder (second (:place arrived)) :payload [:body [:none]])
          :whose-agent (assoc base :kind :agentof :holder (:agent v) :payload [:body [:none]] :pick (:pick v))
          :right-to-make-lanes (if (:from v)
                                 (assoc (held-by-party base (:holder v)) :kind :lent :payload [:body [:none]] :src (:from v) :hangs true)
                                 (assoc (held-by-party base (:holder v)) :kind :maker :payload [:body [:none]])))))))

(defn named-ids
  "Every id an arrived act names, besides the ids of its own items."
  [arrived]
  (distinct
   (concat (:stands-on arrived) (:ends arrived)
           (keep (fn [f] (when-not (act/row? f)
                           (let [v (val (first f))]
                             (or (:from v) (:of v) (:under v) (:against v)))))
                 (:facts arrived))
           (keep #(when (act/row? %) (:replaces %)) (:facts arrived))
           (mapcat (fn [f] (when-not (act/row? f) (map :ownership (:seats (val (first f)))))) (:facts arrived)))))

(defn core-act
  "The arrived act in the core's form, at `point`. `sent` is the thing as
  she sent it, of which the content digest is taken (law 53, 29)."
  [arrived sent point item]
  (let [id (:act-id arrived)
        own (into {} (map-indexed (fn [i _] [i (ids/item-id id i)]) (:facts arrived)))
        signed-in (:signed-in arrived)]
    ;; a part's point holds no time (law 7); the act's own time is its door's
    {:id id :who (:who arrived) :place (core-place (:place arrived))
     :stamp (merge {:time (:door-time arrived)} point)
     :way (:verifier signed-in) :deploy (= :deploy (:verifier signed-in))
     :stands (vec (:stands-on arrived)) :ends (vec (:ends arrived))
     :starts (vec (map-indexed (fn [i f] (core-start arrived (own i) f item)) (:facts arrived)))
     :digest (digest/content-hex sent)
     :signature (:signature arrived)
     :lane (:lane arrived) :pick (:pick arrived)}))

;; ----------------------------------------------------------- B's form

(defn b-place [pl] (if (= :fixed pl) :fixed-path pl))
(defn b-holder [h] (if (= :everyone h) :anyone h))

(defn b-holds [it]
  (let [[pk pv] (:payload it)]
    (cond
      (and (= :body pk) (= :right (first pv)))
      (let [r (second pv)]
        (cond-> {:part (:part r) :see (:see r) :write (:write r) :give (if (:give r) #{:see :write :give} #{})}
          (:exact r) (assoc :exact (:exact r))))
      (= :names pk) {:names pv})))

(defn b-item [items it]
  (cond-> {:id (:id it) :kind (:kind it) :holder (b-holder (:holder it)) :place (b-place (:place it))
           :from (:src it) :hangs? (:hangs it)
           :given-by (or (:giver it) (some-> (by-id items (:src it)) :holder))}
    (b-holds it) (assoc :holds (b-holds it))))

(defn seen [line]
  {:started (mapv #(b-item (:started line) %) (:started line)) :ended (set (:ended line))})

(defn b-start [a st]
  (cond-> {:id (:id st) :kind (:kind st) :holder (b-holder (:holder st)) :place (b-place (:place a))
           :from (:src st) :hangs? (:hangs st) :given-by (:who a)}
    (= :right (first (second (:payload st)))) (assoc :holds (b-holds st))))

(defn own-agent?
  "Laws 24, 60: the base's record of agents, any claim (K313)."
  [pol]
  (fn [person agent] (boolean (some (fn [[ag p]] (and (= ag agent) (= p person))) (:agents pol)))))

;; ----------------------------------------------------------- C's form

(defn c-place [pl] (if (= :fixed pl) :fixed-path pl))

(defn c-holds
  "An owner state in C's form, with the settings C does not read beside the
  ones it does: C compares a removal by silence, and the timer switched on,
  with the state before them whole (laws 20, 21)."
  [os]
  (merge {:seats (mapv (fn [s] {:ownership (:id s) :person (:person s) :weight (:weight s)}) (:seats os))
          :T (:T os) :timer (when (:timer os) {:set-time (:timer os)}) :signatures (boolean (:signatures os))}
         owner-defaults
         (select-keys os (keys owner-defaults))))

(def c-kind {:ownerstate :owner-state :lane :open :key :signing-key :vault :vault-entry})

(defn c-body [[k a :as b]] (if (= :owners k) (c-holds a) b))

(defn c-agrees-to
  "What a voice agrees to, in C's form. The store's voice names a content
  digest; C compares contents. The digest of the act being judged stands
  for that act's content in C's form; any other digest for itself."
  [[_ hex] act-hex act-content]
  (if (and act-hex (= hex act-hex)) act-content {:other-digest hex}))

(defn c-start [st act-hex act-content]
  (let [[pk a b] (:payload st)]
    (cond-> {:id (:id st) :kind (get c-kind (:kind st) (:kind st)) :holder (:holder st)
             :slot (:slot st) :src (:src st) :hangs (:hangs st)}
      (:replaces st) (assoc :replaces (:replaces st))
      true (assoc :holds (case pk
                           :names {:given-under b :agrees-to (c-agrees-to a act-hex act-content) :signed? true}
                           :body (c-body a)
                           (c-body (:payload st)))))))

(defn current-state
  "The latest owner state of `items`: [id owners], or nil."
  [items]
  (some->> (filter #(= :ownerstate (:kind %)) items) last
           ((fn [it] [(:id it) (second (second (:payload it)))]))))

(defn c-item [items i it act-hex act-content]
  (let [base {:id (:id it) :kind (get c-kind (:kind it) (:kind it)) :holder (:holder it)
              :place (c-place (:place it)) :judged-at (:stamp it)}]
    (case (:kind it)
      :ownerstate (assoc base :replaces (:replaces it) :holds (c-holds (second (second (:payload it)))))
      :voice (let [[_ content under] (:payload it)]
               ;; the ownership it was given from, which C counts it for
               (assoc base :src (:src it)
                      :holds {:given-under under :agrees-to (c-agrees-to content act-hex act-content) :signed? true}))
      :challenge (assoc base :holds {:against (or (:against it)
                                                  (let [p (second (second (:payload it)))
                                                        [_ os] (current-state (subvec (vec items) 0 i))]
                                                    (or (some #(when (= p (:person %)) (:id %)) (:seats os)) [:no-seat p])))})
      base)))

(defn c-act-bare
  "The act in C's form, with no content of its own yet. `:starts-in-all` is
  how many items the act she sent starts: C's form leaves the ownerships out
  (a seat says them), and the join may hand C a part of the act."
  [a items]
  (let [[_ os] (current-state items)
        against (fn [p] (or (some #(when (= p (:person %)) (:id %)) (:seats os)) [:no-seat p]))]
    {:id (:id a) :sender (:who a) :place (c-place (:place a)) :stamp (:stamp a) :signed? true
     :starts (vec (map (fn [st] (let [x (c-start st nil nil)]
                                  (if (= :challenge (:kind st))
                                    (assoc x :holds {:against (or (:against st) (against (second (second (:payload st)))))})
                                    x)))
                       (remove #(= :ownership (:kind %)) (:starts a))))
     :starts-in-all (:starts-in-all a (count (:starts a)))
     :ends (set (:ends a))
     :stands (set (:stands a))}))

(defn open-challenge
  "A challenge that the clock of law 21 holds open against the holder of
  `ownership`, in C's form. It names no holder: C takes an item of hers for an
  answer, and her own challenge of another, open beside it, is none."
  [ownership {:keys [id time]}]
  {:id id :kind :challenge :place :fixed-path :judged-at {:time time} :holds {:against ownership}})

(defn judged
  "The line in C's form. C reads whether a challenge is open from the items
  after it, by their holder; the machine reads the acts she sent (law 21,
  D14). The clock the code keeps holds the second (`:open-challenges` of the
  line, from `[:clock person kind]`), so no challenge read as an item is
  against anyone here, and the open ones stand last, where nothing answers
  them."
  [line act-hex act-content]
  (let [items (:started line)
        unread #(if (= :challenge (:kind %)) (assoc-in % [:holds :against] nil) %)]
    {:started (-> []
                  (into (keep-indexed (fn [i it] (when-not (= :ownership (:kind it)) (unread (c-item items i it act-hex act-content))))) items)
                  (into (:open-challenges line)))
     :ended (set (:ended line))
     :reached (into {} (map (fn [[pl st]] [(c-place pl) st])) (:reached line))}))

(defn c-opts
  "C's inputs from the base's policy, whether the line is the base, and the
  voice defaults the current owner state holds (law 53). Law 16 asks a key of
  an owner \"when she is seated\", and the join's `code-refusal` asks it there;
  C asks it also of those seated before, when signatures are switched on,
  which the machine does not, so C is told that each holds one."
  [policy base? items]
  (let [{:keys [dies-with-state taken-back]} (merge (:voice owner-defaults) (:voice (second (current-state items))))]
    (merge voices/defaults
           {:signed-in? (fn [x] (boolean (some #{x} (:signedin policy))))
            :holds-a-key? (constantly true)
            :voice-dies-with-its-state? dies-with-state
            :voice-can-be-taken-back? taken-back
            :base? (boolean base?)})))

;; ----------------------------------------------------------- D's form

(defn d-place [pl]
  (cond (= :fixed pl) :fixed-path
        (= :policy pl) :the-policy
        (and (vector? pl) (= :rec (first pl))) [:record (second pl)]
        :else pl))

(defn d-start [st]
  {:id (:id st) :kind (:kind st) :slot (:slot st) :replaces (:replaces st) :src (:src st)
   :hangs (:hangs st) :holder (:holder st) :holds (:payload st)})

(defn d-item [it] (assoc (d-start it) :place (d-place (:place it)) :judged-at (:stamp it)))

(defn d-act [a]
  {:id (:id a) :digest (:digest a) :sender (:who a) :place (d-place (:place a)) :stamp (:stamp a)
   :starts (mapv d-start (:starts a)) :ends (vec (:ends a)) :stands-on (vec (:stands a))
   :based-on nil :cause nil})

(defn d-line [line]
  {:record [] :ids {} :started (mapv d-item (:started line)) :ended (set (:ended line))
   :reached (into {} (map (fn [[pl st]] [(d-place pl) st])) (:reached line))})

(defn whose-record [pl] (when (and (vector? pl) (= :record (first pl))) (second pl)))

;; ----------------------------------------------------------- F's form

(def f-kind {:ownerstate :owner-state :globalrule :global-rule :signinway :sign-in-way
             :lendmax :lend-max :lanesby :lanes-by :lanespace :lanes-pace :doordistances :door-distances})

(defn fk [k] (get f-kind k k))

(defn f-place [pl]
  (cond (= :fixed pl) :fixed-path
        (= :policy pl) :the-policy
        (and (vector? pl) (= :rec (first pl))) [:record (second pl)]
        :else pl))

(defn f-start
  "A row's value is not handed on: F reads what an owner state holds, and
  of a value only its size, which brief A's check held."
  [st]
  (let [[pk pv] (:payload st)]
    (cond-> {:kind (fk (:kind st)) :slot (:slot st) :replaces (:replaces st) :id (:id st)
             :holds (cond (= :row (:kind st)) nil (= :body pk) pv :else (:payload st))}
      (= :names pk) (assoc :names pv))))

(defn f-act [a]
  {:sender (:who a) :place (f-place (:place a)) :starts (mapv f-start (:starts a)) :ends (vec (:ends a))})

(defn lent-the-right?
  "Law 55: a lend of the right to make lanes reaches this agent, from the
  person the base keeps the agent for (law 60; the machine's `mayMake`)."
  [policy]
  (fn [x p]
    (boolean (and (some (fn [[w pp _]] (and (= w x) (= pp p))) (:makers policy))
                  (or (not (agent? x)) ((own-agent? policy) p x))))))

(def d-kinds
  "Each kind's `sits` and `naming`, from F's table, for D."
  (delay
    (into {}
          (for [hk [:row :given :lent :hold :rule :limit :setting :ownership :ownerstate :lane :voice
                    :challenge :here :globalrule :key :signinway :cap :vault :release :hand :lendmax
                    :lanesby :maker :narrowing :keyleave :agentof :lanespace :doordistances]
                :let [e (get kinds/table (fk hk))]
                :when e]
            ;; law 60: "agent n is hers" sits in its sender's record
            [hk (cond-> {:sits (:sits e) :naming (:naming e)} (= :agentof hk) (assoc :whose :sender))]))))

(defn table-entry [k] (get kinds/table (fk k)))

(defn count-root
  "Law 43, F's `count-root`: the person an act is counted to."
  [policy items a]
  (let [who (:who a)]
    (allowed/count-root
     who
     {:person? person?
      :agent? agent?
      :person-of (fn [ag] (some (fn [[x p]] (when (= x ag) p)) (:agents policy)))
      :lend-root (some (fn [id] (let [it (by-id items id)]
                                  (when (= who (:holder it)) (or (:root it) (:holder it)))))
                       (:stands a))})))

(defn ids-text [xs] (str/join "," xs))

(ns softland.store.step-conform
  "Sentence 15 of brief H: brief G's harness agrees with the Lean on every
  history it runs through the module's step.

  Each history of the harness (level 2: the machine's pairs, the drawn
  histories, the base's first acts) and each one drawn inside the store's
  form (`softland.store.step-draw`) is written in that form: each
  act as the thing the door appends (brief A's form, the door's five
  stamps, her signature by a real Ed25519 key), the first state as the
  entries the code's `writes` makes of it, the base's policy at each point
  as the copy on the lane's task. The things go one by one through
  `softland.store.gate.seam/step` with rules edition 1
  (`softland.store.gate.join`), on the record in memory. After each, its
  answer and a digest of the state (the ids started, in order; the ids
  ended; each place's clock) are held to the machine's, as level 2 holds
  G's own join.

  A history that the store's form cannot write is counted apart, by what
  it holds that the form has no place for (a cause, a release, a rule, a
  hold, a vault entry, a stored reaction, ...): brief A's check refuses
  such a thing before any gate judges it. So is one in which the machine
  tells two acts apart that the form writes alike (`store-says`): the
  store's digest of the two is one, and a voice or a cover of one exact act
  that names the one reaches the other. Two acts that the form tells apart
  are never counted so: were their digests one, the history would be a
  difference. And so are three where the form says less, or the store's ids
  say more: a row written under a lowered right with another right beside it
  (`row-beside-another-right?`), a lane that two makers would make under two
  ids (`lane-of-another-maker?`), and an act under an id that the machine
  holds for a thing the door refused. Each is counted by its word. A history
  is compared up to its first difference, as level 2 does.

  The store's owner state has one word for what stops a challenged owner's
  clock, every taken act of hers on the fixed path. The machine's pairs hold
  states with other lists, and each such pair is asked of both sides with
  the store's word in its place, and counted.

  One kind of answer is the store's alone. The door's check comes before any
  verdict: a stray, or a thing of a wrong form, is refused there and holds no
  id, where the machine judges it, refuses it by its own order of checks and
  holds its id. Where the step refuses so and the machine refuses too, the
  history goes on, and each is counted by the two words (`:at-the-door`); a
  thing the machine takes, or a state that differs, is a difference.

  Run with the harness on the class path:
    clojure -Sdeps '{:aliases {:cmp {:extra-paths [\"proofs/compare/src\"]}}}' \\
      -M:store:cmp -m softland.store.step-conform [SEED] [ACTS] [RULE]

  RULE names one rule that `join/deployed` adds to the laws, e.g.
  `keep-base-signed-T?`. The step then runs with the machine's inputs and
  that rule alone, and the run passes when each history's first difference is
  an act that the rule is about (`triggers`), and no such act was answered as
  the machine answers it."
  (:require [clojure.string :as str]
            [clojure.walk :as walk]
            [softland.compare.conform.l2 :as l2]
            [softland.compare.conform.machine :as machine]
            [softland.compare.conform.text :as t]
            [softland.store.door.digest :as digest]
            [softland.store.door.ids :as ids]
            [softland.store.door.signature :as signature]
            [softland.store.gate.join :as join]
            [softland.store.gate.seam :as seam]
            [softland.store.record.in-memory :as mem]
            [softland.store.step-draw :as draw])
  (:import [java.security KeyPairGenerator SecureRandom Signature]
           [java.security.spec NamedParameterSpec]
           [java.util UUID]))

;; ------------------------------------------------------------ the names

(defn uuid-of [x] (UUID/nameUUIDFromBytes (.getBytes (pr-str x) "UTF-8")))

(def ^:dynamic lane-uuid (uuid-of [:lane :case]))

(def ^:dynamic case-lane
  "The number the harness gives the case's own lane: `line lane<n>`, 0 for
  the base, else, as the machine reads a line that does not say
  (`Line.laneOf`), the lane in the id of the first act it took."
  nil)

(def ^:dynamic agent-owners
  "Whose agent each agent of the case is, n to a person: the store makes an
  agent's id from her (law 60, R1), so the store's agent n is made from the
  first who records it, in the case's policy or by an act."
  {})

(defn agent-pick [n] (uuid-of [:pick-of-agent n]))

(defn- inexpressible [why] (throw (ex-info "inexpressible" {:inexpressible why})))

(defn party [p]
  (cond (nil? p) nil
        (= :everyone p) :anyone
        (= :system p) :system
        (t/person? p) p
        (and (keyword? p) (str/starts-with? (name p) "agent."))
        (let [n (parse-long (subs (name p) (count "agent.")))]
          (ids/party :agent (if-let [owner (get agent-owners n)] (ids/agent-id owner (agent-pick n)) (uuid-of [:agent p]))))
        :else (inexpressible :a-stored-reaction)))

(defn core-party
  "A holder in the form the gate keeps an item in: everyone is one holder."
  [p]
  (if (= :everyone p) :everyone (party p)))

(defn person-of-n [n] (keyword (str "person." n)))

(defn place [pl]
  (cond (= :fixed pl) [:fixed-path]
        (= :policy pl) [:policy]
        (= :rec (first pl)) [:person (person-of-n (second pl))]
        (= :part (first pl)) [:part (uuid-of [:part (second pl)])]))

(defn core-place [pl]
  (cond (= :fixed pl) :fixed
        (= :policy pl) :policy
        (= :rec (first pl)) [:rec (person-of-n (second pl))]
        (= :part (first pl)) [:part (uuid-of [:part (second pl)])]))

(def edition-shift 1)

;; ------------------------------------------------------------- the keys

(def keypairs (atom {}))

(defn keypair [p n]
  (or (get @keypairs [p n])
      (let [rnd (doto (SecureRandom/getInstance "SHA1PRNG") (.setSeed (.getBytes (pr-str [:key p n]) "UTF-8")))
            kpg (doto (KeyPairGenerator/getInstance "Ed25519") (.initialize (NamedParameterSpec. "Ed25519") rnd))
            kp (.generateKeyPair kpg)]
        (swap! keypairs assoc [p n] kp)
        kp)))

(defn public-of [p n] (signature/public-hex (.getPublic (keypair p n))))

(defn sign [p n thing]
  (let [s (doto (Signature/getInstance "Ed25519") (.initSign (.getPrivate (keypair p n))) (.update ^bytes (digest/digest thing)))]
    (apply str (map #(format "%02x" (bit-and % 0xff)) (.sign s)))))

;; ------------------------------------------------- one history, the store's form

(defn- body [p] (when (and (vector? p) (= :body (first p))) (second p)))

(def ^:dynamic digest-of-act
  "The store's content digest of the case's act n, as a cover of that one
  exact act names it (law 29)."
  nil)

(defn- no-act-hex
  "A digest that no act of the store's form has."
  [x]
  (str/replace (str (uuid-of [:no-act x]) (uuid-of [:no-act x :more])) "-" ""))

(defn- exact-digest
  "What a right on one exact act names, or nil for a right on its part. A
  right names an act of the case by its number, or a digest the machine
  wrote, which is no act's of the case."
  [r]
  (cond (:exact r) (digest-of-act (:exact r))
        (:digest r) (no-act-hex [:digest (:digest r)])))

(defn- right-fields [r]
  (let [part (uuid-of [:part (:part r)]) hex (exact-digest r)]
    {:covers (if hex [:exact part hex] [:part part])
     :see (boolean (:see r)) :write (boolean (:write r)) :give (boolean (:give r))}))

(defn- owner-settings
  "What an owner state says beside its seats, T, timer and signatures, in the
  store's words."
  [os]
  (when-not (= t/all-stops (:stops os t/all-stops)) (inexpressible :a-clock-that-only-some-acts-stop))
  {:counting :weights
   :voice (merge {:dies-with-state true :taken-back true :lent false} (:voice os))
   :stops-clock :any-taken-act-on-the-fixed-path})

(defn- key-name [k] (keyword (str "k" k)))

(declare content-hex)

(def piece-names
  "The pieces of the policy by the harness's kind, in the store's words."
  {:signinway :sign-in-way :cap :cap :lendmax :longest-chain-of-lends :lanesby :who-may-make-a-lane
   :lanespace :pace-of-making-lanes :doordistances :door-distances})

(defn fact
  "One start of the harness as an entry of the store's `:facts`. `ids` maps
  a harness id to the store's; `who` is the sender."
  [ids who a st model]
  (let [id #(when (some? %) (or (get ids %) (inexpressible :an-id-no-item-has)))
        h (:holder st)
        b (body (:payload st))
        need (fn [ok why] (when-not ok (inexpressible why)))]
    (case (:kind st)
      :row (let [[k v dig] b]
             (need (= :row k) :a-row-of-another-payload)
             (need (nil? dig) :a-row-that-names-bytes)
             (need (= h who) :a-row-held-by-another-than-its-sender)
             ;; a row of the store names no source: it is written under what its act stands on
             (need (if (:src st) (some #{(:src st)} (:stands a)) (empty? (remove nil? (:stands a)))) :a-row-whose-source-its-act-does-not-stand-on)
             (let [[e kk] (:slot st)]
               (cond-> {:e (uuid-of [:e e]) :k (key-name kk)}
                 (#{:hide :inherit} v) (assoc :is v)
                 (and (vector? v) (= :value (first v))) (assoc :v (second v))
                 (:replaces st) (assoc :replaces (id (:replaces st))))))
      (:given :lent)
      (let [[k r] b]
        (cond
          (and (= :lent (:kind st)) (= [:none] b))
          (do (need (:hangs st) :a-lend-that-does-not-hang)
              {:softland.store/right-to-make-lanes {:holder (party h) :from (id (:src st))}})
          (and (= :lent (:kind st)) (= :piece k)) (inexpressible :a-lend-of-a-hand)
          :else
          (do (need (= :right k) :a-permission-of-another-payload)
              (need (= (= :lent (:kind st)) (boolean (:hangs st))) :a-lend-that-does-not-hang-or-a-gift-that-does)
              {(keyword "softland.store" (name (:kind st)))
               (cond-> (assoc (right-fields r) :holder (party h))
                 (:src st) (assoc :from (id (:src st))))})))
      :narrowing (let [[k r] b]
                   (need (= :right k) :a-narrowing-of-another-payload)
                   (let [src (some #(when (= (:src st) (:id %)) %) (:items model))]
                     (need (or (nil? src) (= h (:holder src))) :a-narrowing-of-another-holder))
                   {:softland.store/narrowing {:of (id (:src st)) :to (right-fields r)}})
      :ownership {:softland.store/ownership {:person (party h)}}
      :ownerstate (let [[k os] b]
                    (need (= :owners k) :an-owner-state-of-another-payload)
                    (need (= [0 0] (:slot st)) :an-owner-state-of-another-slot)
                    ;; the store's owner state does not say which state it replaces: the gate
                    ;; reads that from what the act stands on
                    (let [states (map :id (filter #(= :ownerstate (:kind %)) (:items model)))
                          named (some (set states) (:stands a))]
                      (need (or (nil? (:replaces st)) (= named (:replaces st))
                                (and (nil? named)
                                     (or (some #{(:replaces st)} (:stands a))
                                         (and (= :fixed (:place a)) (= (last states) (:replaces st))))))
                            :an-owner-state-that-replaces-one-its-act-does-not-stand-on))
                    {:softland.store/owner-state
                     (merge {:seats (mapv (fn [s] {:ownership (id (:id s)) :person (person-of-n (:person s)) :weight (:weight s)}) (:seats os))
                             :T (:T os) :timer (:timer os) :signatures (boolean (:signatures os))}
                            (owner-settings os))})
      :lane {:softland.store/open {}}
      :voice (let [[pk c under] (:payload st)]
               (need (= :names pk) :a-voice-of-another-payload)
               (need (= h who) :a-voice-held-by-another-than-its-sender)
               ;; the store's voice names the item it is given under; the Lean's may name none
               (need (some? under) :a-voice-under-no-item)
               ;; nor does it name the ownership it comes from: the gate finds it among what the act stands on
               (need (or (nil? (:src st)) (some #{(:src st)} (:stands a)) (some #(= (:src st) (:id %)) (:items model)))
                     :a-voice-from-an-item-nothing-names)
               (let [hex (content-hex ids c)]
                 ;; the store's voice names a digest, which only a content in an act's form has
                 (need (some? hex) :a-voice-on-a-content-in-no-act's-form)
                 {:softland.store/voice {:agrees-to hex :under (id under)}}))
      :challenge (let [[k p] b
                       [_ os] (some->> (filter #(= :ownerstate (:kind %)) (:items model)) last
                                       ((fn [it] [(:id it) (second (body (:payload it)))])))
                       seat (some #(when (= p (:person %)) (:id %)) (:seats os))]
                   (need (= h who) :a-challenge-held-by-another-than-its-sender)
                   (need seat :a-challenge-against-no-seat)
                   {:softland.store/challenge {:against (id seat)}})
      :here (do (need (= h who) :an-i-am-here-held-by-another)
                {:softland.store/i-am-here {}})
      :limit (do (need (= [0 0] (:slot st)) :a-limit-of-another-slot)
                 {:softland.store/limit {:at-most (second b)}})
      :signinway {:softland.store/piece {:piece :sign-in-way :value (keyword (str "way" (second b)))}}
      :cap {:softland.store/piece {:piece :cap :value {:counts :items-started :at-most (second b)}}}
      :lendmax (do (need (pos? (second b)) :a-longest-chain-below-one)
                   {:softland.store/piece {:piece :longest-chain-of-lends :value (second b)}})
      :lanesby {:softland.store/piece {:piece :who-may-make-a-lane :value (if (pos? (second b)) :holders-of-a-right :anyone-signed-in)}}
      :key (do (need (t/person? h) :a-key-of-no-person)
               (need (= h who) :a-key-held-by-another-than-its-sender)
               {:softland.store/key {:scheme :ed25519 :public (public-of h (second b))}})
      :maker {:softland.store/right-to-make-lanes {:holder (party h)}}
      :hand (let [[k piece] b]
              (need (= :piece k) :a-hand-of-another-payload)
              {:softland.store/hand {:holder (party h) :piece (or (piece-names piece) (inexpressible :a-hand-of-no-piece))}})
      :keyleave (do (need (= (:place a) [:rec (t/party-n h)]) :a-leave-in-another-record)
                    {:softland.store/leave {}})
      :agentof (let [n (parse-long (subs (name h) (count "agent.")))]
                 ;; the store makes an agent's id from the person who records it
                 (need (= who (get agent-owners n)) :an-agent-recorded-by-another-than-her-person)
                 {:softland.store/whose-agent {:agent (party h) :pick (agent-pick n)}})
      (inexpressible (keyword (str "a-" (name (:kind st))))))))

(defn- act-content-hex
  "The digest of a content written as an act of any sender, lane and pick."
  [ids c]
  (let [who :person.0 pick (uuid-of [:pick :content]) act-id (ids/act-id who lane-uuid pick)
        own (into {} (map-indexed (fn [i st] [(:id st) (ids/item-id act-id i)]) (:starts c)))
        ids' (merge ids own)
        thing {:version 1 :who who :lane lane-uuid :pick pick :place (place (:place c)) :stands-on []
               :facts (mapv (fn [st]
                              ;; the digest is of what the act starts: not of whose key it is (its
                              ;; place says it), of what a row is written under, or of which owner
                              ;; state it replaces
                              (let [st (cond-> (update st :payload (fn [b] [:body b]))
                                         (or (= :system (:holder st)) (= :key (:kind st))) (assoc :holder who)
                                         (= :ownerstate (:kind st)) (dissoc :replaces))]
                                (fact ids' who {:stands [(:src st)] :place (:place c)} st {:items []})))
                            (:starts c))
               :ends (mapv #(or (get ids' %) (uuid-of [:no-item %])) (:ends c))}]
    (digest/content-hex thing)))

(defn content-hex
  "The content digest of what a voice names, as the store makes it. A start
  of its sender's own is held there by the machine's placeholder `:system`
  (D9); a content that gives such a start to a party is no act's in the
  store's form, and has a digest of its own: a voice may name any."
  [ids c]
  (if (some #(and (not= :system (:holder %)) (not (draw/names-its-holder (:kind %)))) (:starts c))
    (no-act-hex c)
    (act-content-hex ids c)))

(defn act-ids
  "The store's id of an act of the harness, and its pick."
  [a]
  (let [[k who v lane] (:id a)]
    (when (not= :picked k) (inexpressible :a-caused-id))
    (let [pick (uuid-of [:pick v])
          ;; a picked id that names no lane holds the base's, 0 (`ActId.lane?`)
          n (or lane 0)
          lane (cond (= n (or case-lane 0)) lane-uuid
                     (= 0 n) ids/base-lane
                     :else (uuid-of [:lane n]))]
      {:pick pick :act-id (ids/act-id (party who) lane pick) :lane-of-id lane})))

(defn thing
  "An act of the harness as the thing the door appends."
  [ids a model]
  (when (:cause a) (inexpressible :a-cause))
  (when (some #(contains? (:started-ids model) (:id %)) (remove (set (get-in model [:own-starts (:id a)])) (:starts a)))
    (inexpressible :a-start-of-an-id-already-started))
  ;; the store's form names an id once where the machine reads a list (`act/rules`)
  (when-not (every? #(or (empty? %) (apply distinct? %)) [(:stands a) (:ends a)]) (inexpressible :an-id-named-twice))
  ;; the store makes an item's id, so it is never one the base holds (R2)
  (when (some #(contains? (:base-ids model) (:id %)) (:starts a)) (inexpressible :a-start-of-an-id-the-base-holds))
  (let [who (party (:who a))
        {:keys [pick act-id lane-of-id]} (act-ids a)
        ;; the store makes an item's id from its act's id (R2): an id sent
        ;; again with other ids for its items is the same thing in its form
        _ (when-let [was (get-in model [:sent act-id])]
            (when (not= was (mapv :id (:starts a))) (inexpressible :an-id-sent-again-naming-its-items-otherwise)))
        own (into {} (map-indexed (fn [i st] [(:id st) (ids/item-id act-id i)]) (:starts a)))
        ids' (merge ids own)
        idm #(or (get ids' %) (uuid-of [:no-item %]))
        stamp (:stamp a)
        base (cond-> {:version 1 :who who :lane lane-uuid :pick pick :place (place (:place a))
                      :stands-on (mapv idm (:stands a))
                      :facts (mapv #(fact ids' (:who a) a % model) (:starts a))
                      :ends (mapv idm (:ends a))
                      :act-id act-id :door-time (:time stamp) :rules-edition (+ edition-shift (:edition stamp))
                      :base-point (:base stamp)
                      :signed-in {:who who :verifier (if (:deploy a) :deploy (or (get-in model [:way-items (or (:way a) 0)]) (uuid-of [:way (or (:way a) 0)])))
                                   :at (or (:at a) 0)}})]
    {:thing (if-let [k (:key a)]
              (if (t/person? (:who a))
                (assoc base :signature {:key (or (get-in model [:key-items [(:who a) k]]) (uuid-of [:key (:who a) k]))
                                        :bytes (sign (:who a) k base)})
                base)
              base)
     :own own}))

;; ------------------------------------------------------------- the first state

(defn core-payload [ids p]
  (let [[pk x c] p]
    (case pk
      :names [:names [:digest (content-hex ids x)] (get ids c)]
      :body (let [[k v] x]
              (case k
                :right [:body [:right (let [hex (exact-digest v)]
                                        (cond-> {:part (uuid-of [:part (:part v)]) :see (boolean (:see v)) :write (boolean (:write v)) :give (boolean (:give v))}
                                          hex (assoc :exact hex :digest hex)))]]
                :owners [:body [:owners (-> (select-keys v [:seats :T :timer :signatures])
                                            (update :seats (fn [ss] (mapv #(-> % (update :id ids) (update :person person-of-n)) ss)))
                                            (merge (owner-settings v)))]]
                :row (let [[_ val dig] x] (when dig (inexpressible :a-row-that-names-bytes))
                       [:body [:row (if (keyword? val) val [:text (pr-str (second val))]) nil nil]])
                :person [:body [:person (person-of-n v)]]
                :num [:body [:num v]]
                [:body x])))))

(defn core-item [ids it]
  (when (#{:vault :hold :release :rule :globalrule :agentof :lanespace :doordistances :setting :hand} (:kind it))
    (inexpressible (keyword (str "a-first-state-" (name (:kind it))))))
  (let [k (:kind it)
        payload (core-payload ids (:payload it))
        payload (case k
                  :signinway [:body [:num (uuid-of [:way (second (body (:payload it)))])]]
                  :key [:body [:num (public-of (:holder it) (second (body (:payload it))))]]
                  payload)]
    (cond-> {:id (get ids (:id it)) :kind k :holder (core-party (:holder it)) :payload payload
             :slot (if (= :row k) (let [[e kk] (:slot it)] [(uuid-of [:e e]) (key-name kk)]) (:slot it))
             :src (get ids (:src it)) :hangs (boolean (:hangs it)) :replaces (get ids (:replaces it))
             :place (core-place (:place it)) :stamp (some-> (:stamp it) (update :edition + edition-shift))})))

(defn policy-copy
  "The base's policy at each point as the copy on the lane's task."
  [policies ids]
  ;; a global rule waits for a later edition (`act/waiting-kinds`): the
  ;; base holds none, so a policy that names one is not in the store's form
  (when (some (comp seq :global) policies) (inexpressible :a-global-rule-in-the-policy))
  (vec
   (for [[p pol] (map-indexed vector policies)
         :let [;; a copy is read at or below a point, so what a person held at
               ;; the point before and holds no more is written gone
               was (when (pos? p) (nth policies (dec p)))
               lost (fn [f] (remove (set (f pol)) (distinct (f was))))]
         put (concat
              (for [n (lost #(map first (:keys %)))] [:copy [:keys-of (person-of-n n)] p {}])
              (for [[n k] (lost :keys)] [:copy [:key (uuid-of [:key (person-of-n n) k])] p :gone])
              (for [n (lost :signedin)] [:copy [:signed-in (person-of-n n)] p false])
              (for [ag (lost #(map first (:makers %)))] [:copy [:makers (party ag)] p []])
              (for [ag (lost #(map first (:agents %)))] [:copy [:agent (party (keyword (str "agent." ag)))] p []])
              [[:copy :point p {:position p}]
               [:copy [:ways] p (mapv #(uuid-of [:way %]) (:ways pol))]
               [:copy [:maxlends] p (:maxlends pol)] [:copy [:cap] p (:cap pol)]
               [:copy [:lanesbyright] p (boolean (:lanesbyright pol))] [:copy [:global] p []]]
              (for [[n kids] (group-by first (:keys pol))]
                [:copy [:keys-of (person-of-n n)] p (into {} (map (fn [[_ k]] [(uuid-of [:key (person-of-n n) k]) k])) kids)])
              (for [[n k] (:keys pol)]
                [:copy [:key (uuid-of [:key (person-of-n n) k])] p {:holder (person-of-n n) :scheme :ed25519 :public (public-of (person-of-n n) k)}])
              (for [n (:signedin pol)] [:copy [:signed-in (person-of-n n)] p true])
              (for [[ag grp] (group-by first (:makers pol))]
                [:copy [:makers (party ag)] p (vec (for [[_ pn id] grp] [(party ag) (person-of-n pn) (or (get ids id) (uuid-of [:no-item id]))]))])
              ;; the first claim of an agent is the one the machine counts by
              (for [[ag [[_ pn]]] (group-by first (:agents pol))]
                [:copy [:agent (party (keyword (str "agent." ag)))] p [[(person-of-n pn) (uuid-of [:record ag])]]]))]
     put)))

(defn- reading
  "What the code's `writes` reads of the line, from the record as it is."
  [record]
  (reify clojure.lang.ILookup
    (valAt [_ rd] (seam/read-one record lane-uuid rd))
    (valAt [this rd other] (or (.valAt this rd) other))))

(defn- root-of
  "Who an item of a first state is counted to: the holder at the root of the
  lends its source hangs from, as the machine's text draws it
  (`Text.lean`, `drawWritten`), or `:system` where there is none: a source
  the state lacks, or lends that come round to themselves."
  [items id]
  (loop [id id fuel (inc (count items))]
    (let [it (some #(when (= id (:id %)) %) items)]
      (cond (or (nil? it) (zero? fuel)) :system
            (:hangs it) (recur (:src it) (dec fuel))
            :else (:holder it)))))

(defn record-of-first-state
  "The record as the code's `writes` makes it of the first state: each item
  as if one act had started it, in their order, then the ended ids, as if
  one act had ended them, and the clocks. A state that a history begins with keeps no sender: the machine
  reads an \"I am here\", a voice, a challenge and an owner state there as
  acts of their holder's, and nothing else as hers (`timedOut`, law 21)."
  [hc ids base?]
  (let [items (mapv #(core-item ids %) (:items hc))
        record (reduce (fn [record [i it]]
                         (mem/apply-puts record
                                         (seam/writes lane-uuid (- i 100000) (:stamp it)
                                                      {:starts [it] :ends [] :base? base? :place-of-act (:place it)
                                                       :sender (when (#{:here :voice :challenge :ownerstate} (:kind it)) (:holder it))
                                                       :counted-to (when (#{:row :given :lent} (:kind it)) (root-of items (:src it)))}
                                                      (reading record))))
                       mem/empty-record (map-indexed vector items))
        record (mem/apply-puts record (seam/writes lane-uuid -1 (:stamp (last items))
                                                   {:starts [] :ends (mapv ids (:ended hc)) :base? base?} (reading record)))]
    (mem/apply-puts record
                    (concat (for [[pl st] (:reached hc)]
                              [:entry lane-uuid [:reached (place pl)] (cond-> (update st :edition + edition-shift)
                                                                        (not= :fixed pl) (dissoc :time))])
                            (when-not base? (policy-copy (:policies hc) ids))
                            ;; the machine reads the newest point for a later stamp (`BaseRecord.at`):
                            ;; the copy holds every point a stamp of the history names
                            (when-not base?
                              (for [p (range (count (:policies hc))
                                             (inc (reduce max 0 (concat (map #(get-in % [:stamp :base] 0) (:acts hc))
                                                                        (map #(get-in % [1 :base] 0) (:reached hc))))))]
                                [:copy :point p {:position p}]))))))

;; ------------------------------------------------------------ the comparison

(defn answer-text [[k v] said]
  (case k
    :judged (str "judged." (t/verdict-text v))
    :refused-unheld "judged.refused.code"
    :again (str "again." (t/verdict-text v))
    :used "used"
    :waits (str "fail." (name v))))

(defn digest-text [started ended reached back]
  (str "started=" (t/nats-text (map back started))
       " ended=" (t/nats-text (sort-by str (map back ended)))
       " reached=" (let [rs (sort (for [[pl st] reached]
                                    (str (t/place-text pl) "@" (:base st) "." (- (:edition st) edition-shift) "."
                                         (if (= :fixed pl) (:time st) "-"))))]
                     (if (empty? rs) "-" (str/join ";" rs)))))

(defn lean-digest
  "The machine's digest, read as `digest-text` writes: ended as a set, and a
  part's clock on its base point and edition. An id is a number or a text
  (`Text.lean`), so both sort as text."
  [text]
  (let [[_ s e r] (re-matches #"started=(\S+) ended=(\S+) reached=(\S+)" text)
        clock (fn [x] (let [[_ pl b ed tm] (re-matches #"(\S+)@(\d+)\.(\d+)\.(\d+)" x)]
                        (str pl "@" b "." ed "." (if (= "fixed" pl) tm "-"))))]
    (str "started=" s " ended=" (t/nats-text (sort-by str (t/parse-nats e)))
         " reached=" (if (= "-" r) "-" (str/join ";" (sort (map clock (str/split r #";"))))))))

(defn- owners-of-agents
  "The first who records each agent, in the case's policy or by an act."
  [hc]
  (into {} (reverse (concat (for [pol (:policies hc) [ag pn] (:agents pol)] [ag (person-of-n pn)])
                            (for [a (sort-by :n (:acts hc)) st (:starts a) :when (= :agentof (:kind st))]
                              [(parse-long (subs (name (:holder st)) (count "agent."))) (:who a)])))))

;; ------------------------------------------- two acts that the form writes alike

(defn- machine-says
  "A content as the machine compares it (`Content.digest`): each start whole,
  with an id that is made from the act's own id written as the act's own
  (`Start.inAct`)."
  [c]
  (let [plain {:slot nil :src nil :hangs false :replaces nil}
        made (into {} (keep (fn [st] (when-let [[_ i] (re-matches #".*#(\d+)" (str (:id st)))] [(:id st) [:own (parse-long i)]]))) (:starts c))]
    (-> (select-keys c [:place :starts :ends])
        (update :starts (fn [sts] (mapv #(merge plain (select-keys % [:id :kind :holder :payload :slot :src :hangs :replaces])) sts)))
        (update :ends vec)
        (->> (walk/postwalk-replace made)))))

(defn- store-says
  "A content as the store's form writes it (`fact`): what the machine
  compares and the form has no place for is left out. Those are the number
  of an item that the act starts, for the store names it by its place in the
  act (R2); what a row is written under, and the owner state that an owner
  state replaces, which the gate reads from what the act stands on (law 59);
  the holder of a start whose kind or place says it; and whether a kind
  hangs. All else that differs between two contents is in both forms."
  [c]
  (let [own (into {} (map-indexed (fn [i st] [(:id st) [:own i]])) (:starts c))
        in-store (fn [{:keys [kind holder payload slot src replaces]}]
                   (let [[k x] (when (vector? payload) payload)
                         x (if (= :owners k) (assoc (select-keys x [:seats :T :timer]) :signatures (boolean (:signatures x)) :settings (owner-settings x)) x)]
                     (case kind
                       :row [:row slot payload replaces]
                       (:given :lent) [kind holder payload src]
                       :narrowing [:narrowing payload src]
                       :ownerstate [:ownerstate k x]
                       (:ownership :maker :hand :agentof) [kind holder payload]
                       :lanesby [:lanesby (pos? x)]
                       [kind payload])))]
    {:place (:place c) :ends (walk/postwalk-replace own (vec (:ends c)))
     :starts (mapv (fn [st] (walk/postwalk-replace own (in-store st))) (:starts c))}))

(defn- alike-in-the-store-alone?
  "Two contents that the machine tells apart and the store's form does not."
  [c1 c2]
  (and (not= (machine-says c1) (machine-says c2)) (= (store-says c1) (store-says c2))))

(defn- says [a] (draw/content-of a (:who a)))

(defn- twin-voice?
  "Whether the act names a voice, not ended, for an act that the store's form
  writes as it writes this one, and the machine does not."
  [ids a model ended]
  (boolean (some (fn [it]
                   (let [[k c] (:payload it)]
                     (and (= :voice (:kind it)) (= :names k) (some #{(:id it)} (:stands a))
                          (not (contains? ended (get ids (:id it))))
                          (alike-in-the-store-alone? (says a) c))))
                 (:items model))))

(defn- acts-covered
  "The numbers of the acts that the covers on a permission name, each of one
  exact act: its own, its narrowings', and those of what it hangs on."
  [items id]
  (loop [id id fuel 20 out []]
    (let [it (some #(when (= id (:id %)) %) items)
          named (keep #(let [[k r] (body (:payload %))] (when (= :right k) (:exact r)))
                      (cons it (filter #(and (= :narrowing (:kind %)) (= id (:src %))) items)))
          out (into out named)]
      (if (and it (:hangs it) (:src it) (pos? fuel)) (recur (:src it) (dec fuel) out) (distinct out)))))

(defn- twin-cover?
  "Whether the act stands on a permission with a cover of one exact act, and
  the store's form writes that act as it writes this one, or as it writes
  another act that a cover on the same permission names, where the machine
  tells the two apart."
  [a model acts]
  (boolean (some (fn [id]
                   (let [named (map says (keep acts (acts-covered (:items model) id)))]
                     (or (some #(alike-in-the-store-alone? % (says a)) named)
                         (some (fn [[c & more]] (some #(alike-in-the-store-alone? c %) more))
                               (take-while seq (iterate rest named))))))
                 (:stands a))))

(defn- lowered?
  "Whether the permission at `id`, or one that it hangs on, writes less than
  its part: it is on one exact act, has no write, or was narrowed."
  [items id]
  (loop [id id fuel 20]
    (let [it (some #(when (= id (:id %)) %) items)
          [k r] (body (:payload it))]
      (cond (nil? it) false
            (and (= :right k) (or (:exact r) (:digest r) (not (:write r)))) true
            (some #(and (= :narrowing (:kind %)) (= id (:src %))) items) true
            (and (:hangs it) (:src it) (pos? fuel)) (recur (:src it) (dec fuel))
            :else false))))

(defn- row-beside-another-right?
  "Whether the act writes a row and stands on two rights or more, where it
  matters which of them the row is written under. The machine's row names
  one; a row of the store's form does not, and is written under any that lets
  it. So the two differ where the one named is lowered and the machine, whose
  answer is `lean`, refused the row, for another may let it through: a row
  that the machine took, the store must take. And they differ where a right
  beside the one named has a cover of one exact act, for the store's act uses
  up each cover that reaches it."
  [a model lean]
  (let [items (:items model)
        sources (set (map :src (filter #(= :row (:kind %)) (:starts a))))
        rights (filter (fn [id] (some #(and (= id (:id %)) (#{:ownership :given :lent} (:kind %))) items)) (:stands a))]
    (boolean (and (seq sources) (next rights)
                  (or (and (str/starts-with? lean "judged.refused.backed") (some #(lowered? items %) sources))
                      (some #(and (not (sources %)) (seq (acts-covered items %))) rights))))))

(defn- lane-of-another-maker?
  "Whether the act would make the lane, not made yet, and is not from the
  maker whose lane the case is: the store makes a lane's id from its maker
  and her pick (R2), so the two make two lanes, where the machine's line is
  one."
  [a model]
  (let [[k who pick] (:id a)]
    (boolean (and (= :picked k) (= who (:who a)) (some #(= :lane (:kind %)) (:starts a))
                  (not-any? #(= :lane (:kind %)) (:items model))
                  (not= lane-uuid (ids/lane-id (party who) (uuid-of [:pick pick])))))))

(defn- digests-of-acts
  "The function of `digest-of-act` for a case: the digest of its act n, with
  the ids that the acts before n have made. The machine reads a cover's act
  as it was sent, with a mark in the place of any cover of its own, so an act
  that starts such a cover is never one that a cover names (`exactOfActs`)."
  [acts first-ids]
  (let [own (fn [a] (into {} (map-indexed (fn [i st] [(:id st) (ids/item-id (:act-id (act-ids a)) i)])) (:starts a)))
        by-n (into {} (map (juxt :n identity)) acts)
        ids-before (fn [n] (transduce (comp (take-while #(< (:n %) n)) (map own)) (completing merge) first-ids acts))
        covers-one? (fn [a] (some #(let [[k r] (body (:payload %))] (and (= :right k) (or (:exact r) (:digest r)))) (:starts a)))]
    (memoize (fn [n]
               (let [a (by-n n)]
                 (if (or (nil? a) (covers-one? a))
                   (no-act-hex [:act n])
                   (content-hex (ids-before n) (says a))))))))

;; ------------------------------------------------------- what a history reaches

(def shapes
  "What the drawn histories must reach, each with the words of the report: a
  harness that draws none of them, or that counts each as one the form
  cannot write, says nothing of the folds behind them."
  {:narrowed-to-one-act "stands on a permission narrowed to one exact act"
   :narrowed-after-one-act "stands on a permission narrowed again after it was narrowed to one exact act"
   :narrowed-twice-by-one-act "stands on a permission that one act narrowed more than once"
   :narrowed-to-another-part "stands on a permission narrowed to another part than its own"
   :removal-and-a-mark "removes an owner and starts a mark beside the owner state, in an open lane"
   :removal-and-a-mark-when-closed "removes an owner and starts a mark beside the owner state, in a closed lane"
   :voice-outlives-its-state "names a voice given under a replaced state, where a voice does not die with its state"})

(defn- shapes-of
  "Which of `shapes` an act has, on the line before it."
  [a {:keys [items]} ended]
  (let [item (fn [id] (some #(when (= id (:id %)) %) items))
        chain (fn [id] (loop [id id fuel 20 out []]
                         (let [it (item id)]
                           (cond (or (nil? it) (zero? fuel)) out
                                 (:hangs it) (recur (:src it) (dec fuel) (conj out it))
                                 :else (conj out it)))))
        right #(second (body (:payload %)))
        one-act? #(or (:exact (right %)) (:digest (right %)))
        narrowings (for [id (:stands a) it (chain id) :when (#{:given :lent} (:kind it))
                         :let [ns (filter #(and (= :narrowing (:kind %)) (= (:id it) (:src %))) items)]
                         :when (seq ns)]
                     [it ns])
        [sid os] (some->> items (filter #(= :ownerstate (:kind %))) last ((fn [it] [(:id it) (right it)])))
        kinds (set (map :kind (:starts a)))
        removal? (and (:ownerstate kinds) (some #{:here :challenge} kinds) (seq (:ends a)))
        closed? (some #(and (= :lane (:kind %)) (ended (:id %))) items)]
    (cond-> #{}
      (some (fn [[_ ns]] (some one-act? ns)) narrowings) (conj :narrowed-to-one-act)
      (some (fn [[_ ns]] (next (drop-while (complement one-act?) ns))) narrowings) (conj :narrowed-after-one-act)
      (some (fn [[_ ns]] (some #(< 1 %) (vals (frequencies (map :by-act ns))))) narrowings) (conj :narrowed-twice-by-one-act)
      (some (fn [[it ns]] (some #(not= (:part (right it)) (:part (right %))) ns)) narrowings) (conj :narrowed-to-another-part)
      (and removal? (not closed?)) (conj :removal-and-a-mark)
      (and removal? closed?) (conj :removal-and-a-mark-when-closed)
      (and (false? (get-in os [:voice :dies-with-state]))
           (some #(let [it (item %)] (and (= :voice (:kind it)) (not= sid (nth (:payload it) 2)))) (:stands a)))
      (conj :voice-outlives-its-state))))

;; ------------------------------------------------- the rules of the store alone

(def ^:dynamic inputs
  "What the step's edition takes: the machine's inputs, with the one rule
  that a run is asked to add."
  join/as-the-lean)

(defn- keys-under-T?
  "`:keep-base-signed-T?`: an act of the base that ends a key or states the
  owners anew, after which the owners who hold a live key weigh less than T
  together. Read from the items of the record before the act."
  [{:keys [base? act thing record-before]}]
  (let [entry #(mem/entry record-before ids/base-lane %)
        items (for [[[_ k] it] (:entries record-before) :when (and (vector? k) (= :started (first k)))] it)
        ends (set (:ends thing))
        states (keep :softland.store/owner-state (:facts thing))
        ends-a-key? (some #(= :key (:kind (entry [:started %]))) ends)
        [seats T] (if-let [os (last states)]
                    [(map (juxt :person :weight) (:seats os)) (:T os)]
                    (let [os (second (second (:payload (entry [:started (entry [:owners])]))))]
                      [(map (juxt :person :weight) (:seats os)) (:T os)]))
        holders (into (set (map :holder (filter #(and (= :key (:kind %)) (nil? (entry [:ended (:id %)])) (not (ends (:id %)))) items)))
                      (when (some :softland.store/key (:facts thing)) [(:who act)]))]
    (boolean (and base? T (or ends-a-key? (seq states))
                  (< (reduce + (map second (filter #(holders (first %)) seats))) T)))))

(defn- came-in-and-seats-herself?
  "`:live-way-counts-as-signed-in?`: a person of whom the base holds no
  record that she signed in, who came through a way that lives, makes a lane
  or seats herself."
  [{:keys [base? act thing record-before]}]
  (let [who (:who act)
        point (max (:base-point thing) (:base (mem/entry record-before (:lane thing) [:reached (:place thing)]) 0))
        of-base (fn [k] (if base? (mem/entry record-before ids/base-lane [:policy k]) (mem/copy-at record-before k point)))]
    (boolean (and (t/person? who) (not (:deploy act))
                  (not (of-base [:signed-in who]))
                  (some #{(:verifier (:signed-in thing))} (of-base [:ways]))
                  (some #(or (contains? % :softland.store/open) (= who (get-in % [:softland.store/ownership :person]))) (:facts thing))))))

(def triggers
  "For each rule that `join/deployed` adds to the laws, the acts it is about,
  read by this harness alone, and the machine's answer that it changes."
  {:keep-base-signed-T? {:about keys-under-T? :machine "judged.taken"}
   :live-way-counts-as-signed-in? {:about came-in-and-seats-herself? :machine "judged.refused.code"}})

(defn run-history
  "The step over one history, beside the machine's answers: one entry for
  each act, or {:inexpressible why}."
  [hc lean]
  (try
    (binding [agent-owners (owners-of-agents hc)]
     (binding [case-lane (let [l (some-> (:line hc) name)]
                          (cond (= "base" l) 0
                                (and l (re-matches #"lane(\d+)" l)) (parse-long (subs l 4))
                                :else (some #(let [[k _ _ ln] (:id %)]
                                               (when (and (= :picked k) (str/starts-with? (get lean (str "run." (:n %)) "") "judged.taken")) (or ln 0)))
                                            (sort-by :n (:acts hc)))))
              lane-uuid (cond (= "base" (some-> (:line hc) name)) ids/base-lane
                              (not-any? #(#{:lane :ownerstate} (:kind %)) (:items hc))
                              ;; of the acts that make it under an id of their sender's, the one
                              ;; the machine took, or the first: the store makes a lane's id from
                              ;; its maker (R2), so two makers' acts are for two lanes there
                              (if-let [m (let [makes (filter (fn [a] (and (some #(= :lane (:kind %)) (:starts a))
                                                                          (= [:picked (:who a)] (vec (take 2 (:id a))))))
                                                             (sort-by :n (:acts hc)))]
                                           (or (first (filter #(str/starts-with? (get lean (str "run." (:n %)) "") "judged.taken") makes))
                                               (first makes)))]
                                (ids/lane-id (party (:who m)) (uuid-of [:pick (nth (:id m) 2)]))
                                (uuid-of [:lane :case]))
                              :else (uuid-of [:lane :case]))]
     (let [base? (= "base" (some-> (:line hc) name))
          first-ids (into {} (map (fn [it] [(:id it) (uuid-of [:item (:id it)])])) (:items hc))
          part-names (into {} (for [n (range 0 256)] [(uuid-of [:part n]) n]))
          acts (sort-by :n (:acts hc))
          acts-by-n (into {} (map (juxt :n identity)) acts)
          editions (into {} (for [e (range 1 40)] [e (join/edition-of inputs)]))]
     (binding [digest-of-act (digests-of-acts acts first-ids)]
      (loop [record (record-of-first-state hc first-ids base?) ids first-ids back (into {} (map (fn [[k v]] [v k])) first-ids)
             started (mapv #(get first-ids (:id %)) (:items hc)) ended (set (map first-ids (:ended hc)))
             model {:items (:items hc) :started-ids (set (map :id (:items hc)))
                    :base-ids (set (for [pol (:policies hc) [_ _ id] (:makers pol) :when id] id))}
             [a & more] acts out []]
        (if (nil? a)
          out
          (let [act-id (:act-id (act-ids a))
                ;; an act sent again names what it named when it was sent, though
                ;; another act has used an item's id of the harness since
                ids (if (mem/held record lane-uuid act-id) (merge ids (get-in model [:ids-at act-id])) ids)
                {th :thing own :own} (thing ids a model)
                _ (when (twin-voice? ids a model ended) (inexpressible :a-voice-for-another-act-that-the-form-writes-alike))
                _ (when (twin-cover? a model acts-by-n) (inexpressible :a-cover-of-another-act-that-the-form-writes-alike))
                _ (when (row-beside-another-right? a model (get lean (str "run." (:n a)) "")) (inexpressible :a-right-beside-the-one-its-row-is-written-under))
                _ (when (and (not base?) (lane-of-another-maker? a model)) (inexpressible :a-lane-of-another-maker))
                {record' :record ans :answer puts :puts notes :notes} (seam/step record {:base? base? :editions editions} th)
                at-the-door? (or (:form notes) (:stray notes))
                _ (when (and (not at-the-door?) (contains? (:refused-at-the-door model) (:id a))
                             (re-find #"^(again|used)" (get lean (str "run." (:n a)) "")))
                    (inexpressible :an-id-held-by-what-the-door-refused))
                back' (merge back (into {} (map (fn [[k v]] [v k])) own))
                started' (into started (keep (fn [[t _ k _]] (when (and (= :entry t) (= :started (first k))) (second k))) puts))
                ended' (into ended (keep (fn [[t _ k _]] (when (and (= :entry t) (= :ended (first k))) (second k))) puts))
                reached (for [[[_ k] v] (:entries record') :when (and (vector? k) (= :reached (first k)))]
                          [(let [pl (second k)]
                             (case (first pl)
                               :fixed-path :fixed :policy :policy
                               :person [:rec (parse-long (subs (name (second pl)) (count "person.")))]
                               :part [:part (part-names (second pl))]))
                           v])
                [_ lans ldig] (re-matches #"(\S+) \| (.*)" (get lean (str "run." (:n a)) "? | ?"))
                text (answer-text ans nil)
                shapes (shapes-of a model (into #{} (keep back) ended))
                taken? (= [:judged :taken] ans)
                model (-> model (assoc-in [:sent (:act-id th)] (mapv :id (:starts a)))
                          (update-in [:ids-at act-id] #(or % (merge ids own)))
                          (cond-> at-the-door? (update :refused-at-the-door (fnil conj #{}) (:id a)))
                          ;; an act sent again names its own items again
                          (assoc-in [:own-starts (:id a)] (:starts a)))
                model' (if taken?
                         (-> model (update :items into (map #(assoc % :place (:place a) :by-act (:n a)) (:starts a)))
                             (update :started-ids into (map :id (:starts a)))
                             (update :way-items merge (into {} (for [st (:starts a) :when (= :signinway (:kind st))]
                                                                 [(second (body (:payload st))) (get own (:id st))])))
                             (update :key-items merge (into {} (for [[i st] (map-indexed vector (:starts a)) :when (= :key (:kind st))]
                                                                 [[(:holder st) (second (body (:payload st)))] (get own (:id st))]))))
                         model)]
            (recur record' (merge ids own) back' started' ended' model' more
                   (conj out {:n (:n a) :act a :build text :lean lans :notes (select-keys notes [:why :threw :stray :form]) :record-before record :thing th :base? base? :shapes shapes
                              :build-digest (digest-text started' ended' reached back')
                              :lean-digest (some-> ldig lean-digest)})))))))))
    (catch clojure.lang.ExceptionInfo e
      (if-let [why (:inexpressible (ex-data e))]
        {:inexpressible why}
        (throw e)))))

(defn at-the-door
  "The door's word and the machine's answer, for a step that the door refused
  with no id held and the machine refused in another word, or nil."
  [s]
  (let [word (or (:form (:notes s)) (when (:stray (:notes s)) :stray))]
    (when (and word (not= (:lean s) (:build s)) (re-find #"^(judged|again)\.refused\.|^used$" (str (:lean s))))
      [word (:lean s)])))

(defn compare-history [hc lean]
  (let [steps (run-history hc lean)]
    (if (map? steps)
      steps
      {:steps steps
       :at-the-door (vec (keep at-the-door steps))
       :first (first (keep-indexed
                      (fn [i s]
                        (cond
                          ;; a step whose judge threw refuses in the code's name: no agreement counts
                          (:threw (:notes s)) (assoc s :i i :what :threw)
                          (and (not= (:lean s) (:build s)) (not (at-the-door s))) (assoc s :i i :what :answer)
                          (not= (:lean-digest s) (:build-digest s)) (assoc s :i i :what :state)))
                      steps))})))

(defn say-the-line
  "A case whose acts' ids hold several lanes and that does not say which line
  it is, with its line said: the store's line always knows its lane, and the
  machine reads one that does not say from the first act it took. `lean` is
  what the machine answered to the case as it was."
  [hc lean]
  (let [acts (sort-by :n (:acts hc))
        lane-of (fn [a] (let [[k _ _ ln] (:id a)] (when (= :picked k) (or ln 0))))
        took (some #(when (str/starts-with? (get lean (str "run." (:n %)) "") "judged.taken") (lane-of %)) acts)]
    (when (and took (nil? (:line hc)) (< 1 (count (set (keep lane-of acts)))) (some #(= :lane (:kind %)) (:items hc)))
      (assoc hc :line (str "lane" took)))))

(defn ask
  "The cases and the machine's answers to them, by name."
  [cases]
  (let [lean (machine/ask cases)
        said (into {} (keep (fn [hc] (when-let [x (say-the-line hc (get lean (:name hc)))] [(:name hc) x]))) cases)]
    [(mapv #(get said (:name %) %) cases)
     (if (seq said) (merge lean (machine/ask (vals said))) lean)]))

(def ^:dynamic the-rule
  "The name of the rule of the store alone that a run adds, or nil."
  nil)

(defn- about-the-rule
  "With a rule of the store alone in the step: whether a history's first
  difference is an act that the rule is about, which the machine answers as
  the rule changes (`:explained`) or not (`:unexplained`); and each act
  before it that the rule is about and whose answer it did not change
  (`:missed`)."
  [history steps first]
  (when-let [{:keys [about machine]} (get triggers the-rule)]
    (let [same (if first (take (:i first) steps) steps)
          hit? (fn [s] (and (= machine (:lean s)) (about (assoc s :act (:act s)))))]
      (cond-> {:missed (vec (for [s same :when (hit? s)] [history (:n s)]))}
        first (assoc (if (hit? first) :explained :unexplained) [[history (:n first)]])))))

(defn run-cases [cases]
  (let [[cases lean] (ask cases)]
    (reduce
     (fn [acc hc]
       (let [r (compare-history hc (get lean (:name hc)))]
         (if-let [why (:inexpressible r)]
           (-> acc (update :histories inc) (update-in [:inexpressible why] (fnil inc 0)))
           (let [{:keys [steps first]} r
                 upto (if first (:i first) (count steps))]
             (-> acc
                 (update :histories inc)
                 (update :acts + (count steps))
                 (update :same + upto)
                 (update :answers #(merge-with + % (frequencies (map :lean steps))))
                 (update :shapes #(merge-with + % (frequencies (for [s steps shape (:shapes s)] [shape (:lean s)]))))
                 (update :about #(merge-with into % (about-the-rule (:name hc) steps first)))
                 (update :at-the-door #(merge-with into % (group-by identity (map (fn [w] (conj w (:name hc))) (:at-the-door r)))))
                 (cond-> first (update :firsts conj {:case (:name hc) :diff (dissoc first :act :record-before) :act (:act first)})))))))
     {:histories 0 :acts 0 :same 0 :inexpressible {} :answers {} :shapes {} :about {} :at-the-door {} :firsts []}
     cases)))

(defn- total [results]
  (reduce (fn [a b] (merge-with (fn [x y] (cond (map? x) (merge-with (if (every? number? (vals (merge x y))) + into) x y)
                                                (vector? x) (into x y)
                                                :else (+ x y)))
                                a b))
          results))

(defn report [label r]
  (let [out (reduce + (vals (:inexpressible r)))]
    (println (format "%s: %d histories, %d compared, %d acts, %d same before a first difference; %d histories differ; %d not expressible in the store's form %s"
                     label (:histories r) (- (:histories r) out) (:acts r) (:same r) (count (:firsts r)) out (pr-str (:inexpressible r))))
    (println "   the machine's answers:" (pr-str (into (sorted-map) (:answers r))))
    (doseq [[shape by] (sort-by key (group-by (comp first key) (:shapes r)))]
      (println (format "   an act that %s: %d, the machine's answers %s" (get shapes shape) (reduce + (map val by))
                       (pr-str (into (sorted-map) (map (fn [[[_ lean] n]] [lean n])) by)))))
    (doseq [[[word lean] names] (sort-by (comp str key) (group-by pop (mapcat val (:at-the-door r))))]
      (println (format "   refused at the door %s, the machine %s: %d %s" word lean (count names) (pr-str (vec (take 12 (map peek names)))))))))

(defn- with-the-one-clock
  "A case with the store's one word for what stops a challenged owner's clock
  in each owner state that says a shorter list (`owner-settings`)."
  [hc]
  (walk/postwalk (fn [x] (if (and (map? x) (:stops x)) (assoc x :stops t/all-stops) x)) hc))

(defn sets
  "The histories of a run, by what they are."
  [seed acts]
  (let [pairs (binding [t/*owner-settings?* true] (l2/pairs-cases))
        drawn (group-by :group (draw/cases (+ seed 41) acts))]
    (println (format "sentence 8's pairs: %d of %d hold an owner state whose clock only some acts stop; each is asked with the store's one word"
                     (count (filter #(not= % (with-the-one-clock %)) pairs)) (count pairs)))
    [["sentence 8's pairs" (mapv with-the-one-clock pairs)]
     ["sentence 9's drawn histories" (l2/generated-cases seed acts)]
     ["the base's first acts" (l2/base-cases seed 200)]
     ["drawn in the store's form, a lane already made" (:lane drawn)]
     ["drawn in the store's form, a lane being made" (:making drawn)]
     ["drawn in the store's form, the base" (:base drawn)]]))

(defn- say-firsts [firsts]
  (doseq [[k n] (sort-by (comp - val) (frequencies (mapcat (comp :shapes :diff) firsts)))]
    (println (format " %d first differences at an act that %s; %d of them at one that does nothing else of this list"
                     n (get shapes k) (count (filter #(= #{k} (:shapes (:diff %))) firsts)))))
  (when-let [n (seq (remove (comp seq :shapes :diff) firsts))]
    (println (format " %d first differences at an act that does none of these" (count n))))
  (doseq [[k n] (sort-by (comp - val) (frequencies (map (fn [f] [(:what (:diff f)) (:lean (:diff f)) (:build (:diff f))
                                                                (mapv :kind (:starts (:act f))) (count (:ends (:act f)))]) firsts)))]
    (println " kind" n (pr-str k)))
  ;; those that no shape explains first, then a few of each shape
  (doseq [f (take 16 (distinct (concat (remove (comp seq :shapes :diff) firsts)
                                       (mapcat (fn [k] (take 2 (filter #(contains? (:shapes (:diff %)) k) firsts))) (keys shapes)))))]
    (println " first difference:" (:case f) "act" (:n (:diff f)) (:what (:diff f)) "lean" (:lean (:diff f)) "build" (:build (:diff f))
             (pr-str (:notes (:diff f))))
    (when (= :state (:what (:diff f)))
      (println "   lean " (:lean-digest (:diff f)))
      (println "   build" (:build-digest (:diff f))))))

(defn run-all
  "Every set through the step: whether the run holds, with its report printed."
  [seed acts]
  (let [results (vec (for [[label cs] (sets seed acts)]
                       (let [r (total (map run-cases (partition-all 400 cs)))]
                         (report label r)
                         [label r])))
        drawn (map second (filter #(str/starts-with? (first %) "drawn") results))
        compared (reduce + (map (fn [r] (- (:histories r) (reduce + (vals (:inexpressible r))))) drawn))
        reached (set (map first (mapcat (comp keys :shapes) drawn)))
        missing (remove reached (keys shapes))
        firsts (mapcat (comp :firsts second) results)
        {:keys [explained unexplained missed]} (apply merge-with into (map (comp :about second) results))]
    (println (format "drawn in the store's form: %d histories compared (500 at least)" compared))
    (doseq [shape missing] (println "NOT REACHED: an act that" (get shapes shape)))
    (say-firsts firsts)
    (when the-rule
      (println (format "with %s alone beside the machine's inputs: %d histories differ, %d of them first at an act that the rule is about, %d at another; %d acts that the rule is about were answered as the machine answers them"
                       the-rule (count firsts) (count explained) (count unexplained) (count missed)))
      (doseq [[word xs] [["explained" explained] ["unexplained" unexplained] ["missed" missed]] :when (seq xs)]
        (println "  " word (pr-str (vec xs)))))
    (and (<= 500 compared) (empty? missing)
         (if the-rule
           (and (seq explained) (empty? unexplained) (empty? missed))
           (empty? firsts)))))

(defn -main [& args]
  (let [seed (or (some-> (first args) parse-long) 1)
        acts (or (some-> (second args) parse-long) 10000)
        rule (some-> (nth args 2 nil) (str/replace #"^:" "") keyword)
        _ (when (and rule (not (triggers rule))) (throw (ex-info "no rule of the store alone" {:rule rule :rules (keys triggers)})))
        ok (binding [the-rule rule inputs (cond-> join/as-the-lean rule (assoc rule true))] (run-all seed acts))]
    (println (if ok "PASSED" "FAILED")
             (if rule
               (str "15, with " rule " alone: the step differs from the Lean at the acts that the rule is about, and at no other.")
               "15. Brief G's harness agrees with the Lean on every history it runs through the module's step."))
    (shutdown-agents)
    (System/exit (if ok 0 1))))

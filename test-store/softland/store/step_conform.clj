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
  such a thing before any gate judges it. A history is compared up to its
  first difference, as level 2 does.

  One kind of answer is the store's alone. The door's check comes before any
  verdict: a stray, or a thing of a wrong form, is refused there and holds no
  id, where the machine judges it, refuses it by its own order of checks and
  holds its id. Where the step refuses so and the machine refuses too, the
  history goes on, and each is counted by the two words (`:at-the-door`); a
  thing the machine takes, or a state that differs, is a difference.

  Run with the harness on the class path:
    clojure -Sdeps '{:aliases {:cmp {:extra-paths [\"proofs/compare/src\"]}}}' \\
      -M:store:cmp -m softland.store.step-conform [SEED] [ACTS]"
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

(defn- covers [ids r]
  (if (or (:exact r) (:digest r))
    (inexpressible :a-cover-of-one-exact-act)
    [:part (uuid-of [:part (:part r)])]))

(defn- right-fields [ids r]
  {:covers (covers ids r) :see (boolean (:see r)) :write (boolean (:write r)) :give (boolean (:give r))})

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
               (cond-> (assoc (right-fields ids r) :holder (party h))
                 (:src st) (assoc :from (id (:src st))))})))
      :narrowing (let [[k r] b]
                   (need (= :right k) :a-narrowing-of-another-payload)
                   (let [src (some #(when (= (:src st) (:id %)) %) (:items model))]
                     (need (or (nil? src) (= h (:holder src))) :a-narrowing-of-another-holder))
                   {:softland.store/narrowing {:of (id (:src st)) :to (right-fields ids r)}})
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
                     {:seats (mapv (fn [s] {:ownership (id (:id s)) :person (person-of-n (:person s)) :weight (:weight s)}) (:seats os))
                      :T (:T os) :counting :weights :timer (:timer os) :signatures (boolean (:signatures os))
                      :voice {:dies-with-state true :taken-back true :lent false}
                      :stops-clock :any-taken-act-on-the-fixed-path}})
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
    (str/replace (str (uuid-of [:no-act c]) (uuid-of [:no-act c :more])) "-" "")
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
                :right [:body [:right (cond-> {:part (uuid-of [:part (:part v)]) :see (boolean (:see v)) :write (boolean (:write v)) :give (boolean (:give v))}
                                        (or (:exact v) (:digest v)) ((fn [_] (inexpressible :a-cover-of-one-exact-act))))]]
                :owners [:body [:owners (update v :seats (fn [ss] (mapv #(-> % (update :id ids) (update :person person-of-n)) ss)))]]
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

(defn- twin-voice?
  "Whether the act names a voice, not ended, for an act that the store cannot
  tell from it: the store's content digest holds no id of an item that the act starts,
  since each is made from the act's id, nor the state an owner state
  replaces or what a row is written under. The machine compares them, with
  an id made from the act written as the act's own (`Start.inAct`)."
  [ids a th model ended]
  (let [plain (fn [c]
                (walk/postwalk-replace
                 (into {} (keep (fn [st] (when-let [[_ i] (re-matches #".*#(\d+)" (str (:id st)))] [(:id st) [:own i]]))) (:starts c))
                 (update c :starts (fn [sts] (mapv (fn [st] (merge {:slot nil :src nil :hangs false :replaces nil}
                                                                   (select-keys st [:id :kind :holder :payload :slot :src :hangs :replaces])))
                                                   sts)))))
        mine (plain (select-keys (draw/content-of a (:who a)) [:place :starts :ends]))]
    (boolean (some (fn [it]
                     (let [[k c] (:payload it)]
                       (and (= :voice (:kind it)) (= :names k) (some #{(:id it)} (:stands a))
                            (not (contains? ended (get ids (:id it))))
                            (not= mine (plain (update (select-keys c [:place :starts :ends]) :ends vec)))
                            (= (content-hex ids c) (digest/content-hex th)))))
                   (:items model)))))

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
          record0 (record-of-first-state hc first-ids base?)
          editions (into {} (for [e (range 1 40)] [e (join/edition-of join/as-the-lean)]))]
      (loop [record record0 ids first-ids back (into {} (map (fn [[k v]] [v k])) first-ids)
             started (mapv #(get first-ids (:id %)) (:items hc)) ended (set (map first-ids (:ended hc)))
             model {:items (:items hc) :started-ids (set (map :id (:items hc)))
                    :base-ids (set (for [pol (:policies hc) [_ _ id] (:makers pol) :when id] id))}
             [a & more] (sort-by :n (:acts hc)) out []]
        (if (nil? a)
          out
          (let [act-id (:act-id (act-ids a))
                ;; an act sent again names what it named when it was sent, though
                ;; another act has used an item's id of the harness since
                ids (if (mem/held record lane-uuid act-id) (merge ids (get-in model [:ids-at act-id])) ids)
                {th :thing own :own} (thing ids a model)
                _ (when (twin-voice? ids a th model ended) (inexpressible :a-voice-for-another-act-with-the-same-digest))
                {record' :record ans :answer puts :puts notes :notes} (seam/step record {:base? base? :editions editions} th)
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
                taken? (= [:judged :taken] ans)
                model (-> model (assoc-in [:sent (:act-id th)] (mapv :id (:starts a)))
                          (update-in [:ids-at act-id] #(or % (merge ids own)))
                          ;; an act sent again names its own items again
                          (assoc-in [:own-starts (:id a)] (:starts a)))
                model' (if taken?
                         (-> model (update :items into (map #(assoc % :place (:place a)) (:starts a)))
                             (update :started-ids into (map :id (:starts a)))
                             (update :way-items merge (into {} (for [st (:starts a) :when (= :signinway (:kind st))]
                                                                 [(second (body (:payload st))) (get own (:id st))])))
                             (update :key-items merge (into {} (for [[i st] (map-indexed vector (:starts a)) :when (= :key (:kind st))]
                                                                 [[(:holder st) (second (body (:payload st)))] (get own (:id st))]))))
                         model)]
            (recur record' (merge ids own) back' started' ended' model' more
                   (conj out {:n (:n a) :act a :build text :lean lans :notes (select-keys notes [:why :threw :stray :form]) :record-before record :thing th
                              :build-digest (digest-text started' ended' reached back')
                              :lean-digest (some-> ldig lean-digest)}))))))))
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
                 (update :at-the-door #(merge-with into % (group-by identity (map (fn [w] (conj w (:name hc))) (:at-the-door r)))))
                 (cond-> first (update :firsts conj {:case (:name hc) :diff (dissoc first :act) :act (:act first)})))))))
     {:histories 0 :acts 0 :same 0 :inexpressible {} :answers {} :at-the-door {} :firsts []}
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
    (doseq [[[word lean] names] (sort-by (comp str key) (group-by pop (mapcat val (:at-the-door r))))]
      (println (format "   refused at the door %s, the machine %s: %d %s" word lean (count names) (pr-str (vec (take 12 (map peek names)))))))))

(defn -main [& args]
  (let [seed (or (some-> (first args) parse-long) 1)
        acts (or (some-> (second args) parse-long) 10000)
        drawn (group-by :group (draw/cases (+ seed 41) acts))
        sets [["sentence 8's pairs" (l2/pairs-cases)]
              ["sentence 9's drawn histories" (l2/generated-cases seed acts)]
              ["the base's first acts" (l2/base-cases seed 200)]
              ["drawn in the store's form, a lane already made" (:lane drawn)]
              ["drawn in the store's form, a lane being made" (:making drawn)]
              ["drawn in the store's form, the base" (:base drawn)]]
        results (vec (for [[label cs] sets]
                       (let [r (total (map run-cases (partition-all 400 cs)))]
                         (report label r)
                         [label r])))
        compared (reduce + (map (fn [[label r]] (if (str/starts-with? label "drawn") (- (:histories r) (reduce + (vals (:inexpressible r)))) 0)) results))
        firsts (mapcat (comp :firsts second) results)
        ok (and (empty? firsts) (<= 500 compared))]
    (println (format "drawn in the store's form: %d histories compared (500 at least)" compared))
    (doseq [[k n] (sort-by (comp - val) (frequencies (map (fn [f] [(:what (:diff f)) (:lean (:diff f)) (:build (:diff f))
                                                                  (mapv :kind (:starts (:act f))) (count (:ends (:act f)))]) firsts)))]
      (println " kind" n (pr-str k)))
    (doseq [f (take 12 firsts)]
      (println " first difference:" (:case f) "act" (:n (:diff f)) (:what (:diff f)) "lean" (:lean (:diff f)) "build" (:build (:diff f))
               (pr-str (:notes (:diff f))))
      (when (= :state (:what (:diff f)))
        (println "   lean " (:lean-digest (:diff f)))
        (println "   build" (:build-digest (:diff f)))))
    (println (if ok "PASSED" "FAILED")
             "15. Brief G's harness agrees with the Lean on every history it runs through the module's step.")
    (shutdown-agents)
    (System/exit (if ok 0 1))))

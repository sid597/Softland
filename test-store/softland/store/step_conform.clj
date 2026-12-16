(ns softland.store.step-conform
  "Sentence 15 of brief H: brief G's harness agrees with the Lean on every
  history it runs through the module's step.

  Each history of the harness (level 2: the machine's pairs, the drawn
  histories, the base's first acts) is written in the store's form: each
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

  Run with the harness on the class path:
    clojure -Sdeps '{:aliases {:cmp {:extra-paths [\"proofs/compare/src\"]}}}' \\
      -M:store:cmp -m softland.store.step-conform [SEED] [ACTS]"
  (:require [clojure.string :as str]
            [softland.compare.conform.join :as gjoin]
            [softland.compare.conform.gen :as g]
            [softland.compare.conform.l2 :as l2]
            [softland.compare.conform.machine :as machine]
            [softland.compare.conform.text :as t]
            [softland.store.door.digest :as digest]
            [softland.store.door.ids :as ids]
            [softland.store.door.signature :as signature]
            [softland.store.gate.join :as join]
            [softland.store.gate.seam :as seam]
            [softland.store.record.in-memory :as mem])
  (:import [java.security KeyPairGenerator SecureRandom Signature]
           [java.security.spec NamedParameterSpec]
           [java.util UUID]))

;; ------------------------------------------------------------ the names

(defn uuid-of [x] (UUID/nameUUIDFromBytes (.getBytes (pr-str x) "UTF-8")))

(def ^:dynamic lane-uuid (uuid-of [:lane :case]))

(def ^:dynamic case-lane
  "The number the harness gives the case's own lane: `line lane<n>`, 0 for
  the base, else the lane of the first act's picked id that names one."
  nil)

(defn- inexpressible [why] (throw (ex-info "inexpressible" {:inexpressible why})))

(defn party [p]
  (cond (nil? p) nil
        (= :everyone p) :anyone
        (= :system p) :system
        (t/person? p) p
        (and (keyword? p) (str/starts-with? (name p) "agent.")) (keyword (str "agent." (uuid-of [:agent p])))
        :else (inexpressible :a-stored-reaction)))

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
               {:softland.store/key {:scheme :ed25519 :public (public-of h (second b))}})
      :maker {:softland.store/right-to-make-lanes {:holder (party h)}}
      (inexpressible (keyword (str "a-" (name (:kind st))))))))

(defn content-hex
  "The content digest of what a voice names, as the store makes it: the
  content written as an act of any sender, lane and pick."
  [ids c]
  (let [who :person.0 pick (uuid-of [:pick :content]) act-id (ids/act-id who lane-uuid pick)
        own (into {} (map-indexed (fn [i st] [(:id st) (ids/item-id act-id i)]) (:starts c)))
        ids' (merge ids own)
        thing {:version 1 :who who :lane lane-uuid :pick pick :place (place (:place c)) :stands-on []
               :facts (mapv (fn [st] (fact ids' who {:stands []} (update st :payload (fn [b] [:body b])) {:items []}))
                            (:starts c))
               :ends (mapv #(or (get ids' %) (uuid-of [:no-item %])) (:ends c))}]
    (digest/content-hex thing)))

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
  (when (some #(contains? ids (:id %)) (:starts a)) (inexpressible :a-start-of-an-id-already-started))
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
    (cond-> {:id (get ids (:id it)) :kind k :holder (party (:holder it)) :payload payload
             :slot (if (= :row k) (let [[e kk] (:slot it)] [(uuid-of [:e e]) (key-name kk)]) (:slot it))
             :src (get ids (:src it)) :hangs (boolean (:hangs it)) :replaces (get ids (:replaces it))
             :place (core-place (:place it)) :stamp (some-> (:stamp it) (update :edition + edition-shift))}
      (= :challenge k) (assoc :against (let [p (second (body (:payload it)))] nil)))))

(defn policy-copy
  "The base's policy at each point as the copy on the lane's task."
  [policies ids]
  ;; a global rule waits for a later edition (`act/waiting-kinds`): the
  ;; base holds none, so a policy that names one is not in the store's form
  (when (some (comp seq :global) policies) (inexpressible :a-global-rule-in-the-policy))
  (vec
   (for [[p pol] (map-indexed vector policies)
         put (concat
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
              (for [[ag pn] (:agents pol)] [:copy [:agent (party (keyword (str "agent." ag)))] p (person-of-n pn)]))]
     put)))

(defn record-of-first-state
  "The record as the code's `writes` makes it of the first state: each item
  as if one act had started it, then the ended ids and the clocks."
  [hc ids base?]
  (let [items (mapv #(core-item ids %) (:items hc))
        puts (vec (concat
                   (apply concat
                          (for [[i it] (map-indexed vector items)]
                            (seam/writes lane-uuid (- i 100000) (:stamp it)
                                         {:starts [it] :ends [] :base? base?
                                          :counted-to (when (#{:row :given :lent} (:kind it)) (or (:holder it) :system))}
                                         {})))
                   (for [e (:ended hc)] [:entry lane-uuid [:ended (get ids e)] -1])
                   (for [[pl st] (:reached hc)]
                     [:entry lane-uuid [:reached (place pl)] (cond-> (update st :edition + edition-shift)
                                                               (not= :fixed pl) (dissoc :time))])))]
    (mem/apply-puts mem/empty-record
                    (concat puts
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
    :fail (str "fail." (name v))))

(defn digest-text [started ended reached back]
  (str "started=" (t/nats-text (map back started))
       " ended=" (t/nats-text (sort (map back ended)))
       " reached=" (let [rs (sort (for [[pl st] reached]
                                    (str (t/place-text pl) "@" (:base st) "." (- (:edition st) edition-shift) "."
                                         (if (= :fixed pl) (:time st) "-"))))]
                     (if (empty? rs) "-" (str/join ";" rs)))))

(defn- h-place [pl]
  (case (first pl)
    :fixed-path :fixed :policy :policy
    :person [:rec (parse-long (subs (name (second pl)) (count "person.")))]
    :part [:part pl]))

(defn run-history
  "The step over one history, beside the machine's answers: one entry for
  each act, or {:inexpressible why}."
  [hc lean]
  (try
    (binding [case-lane (let [l (some-> (:line hc) name)]
                          (cond (= "base" l) 0
                                (and l (re-matches #"lane(\d+)" l)) (parse-long (subs l 4))
                                :else (some #(let [[k _ _ ln] (:id %)] (when (= :picked k) ln)) (sort-by :n (:acts hc)))))
              lane-uuid (cond (= "base" (some-> (:line hc) name)) ids/base-lane
                              (not-any? #(#{:lane :ownerstate} (:kind %)) (:items hc))
                              (if-let [m (first (filter (fn [a] (and (some #(= :lane (:kind %)) (:starts a))
                                                                     (= :picked (first (:id a)))))
                                                        (sort-by :n (:acts hc))))]
                                (ids/lane-id (party (:who m)) (uuid-of [:pick (nth (:id m) 2)]))
                                (uuid-of [:lane :case]))
                              :else (uuid-of [:lane :case]))]
     (let [base? (= "base" (some-> (:line hc) name))
          first-ids (into {} (map (fn [it] [(:id it) (uuid-of [:item (:id it)])])) (:items hc))
          part-names (into {} (for [n (range 0 64)] [(uuid-of [:part n]) n]))
          record0 (record-of-first-state hc first-ids base?)
          editions (into {} (for [e (range 1 40)] [e join/edition]))]
      (loop [record record0 ids first-ids back (into {} (map (fn [[k v]] [v k])) first-ids)
             started (mapv #(get first-ids (:id %)) (:items hc)) ended (set (map first-ids (:ended hc)))
             model {:items (:items hc)}
             [a & more] (sort-by :n (:acts hc)) out []]
        (if (nil? a)
          out
          (let [{th :thing own :own} (thing ids a model)
                {record' :record ans :answer puts :puts notes :notes} (seam/step record {:lane lane-uuid :base? base? :editions editions} th)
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
                model (assoc-in model [:sent (:act-id th)] (mapv :id (:starts a)))
                model' (if taken?
                         (-> model (update :items into (map #(assoc % :place (:place a)) (:starts a)))
                             (update :way-items merge (into {} (for [st (:starts a) :when (= :signinway (:kind st))]
                                                                 [(second (body (:payload st))) (get own (:id st))])))
                             (update :key-items merge (into {} (for [[i st] (map-indexed vector (:starts a)) :when (= :key (:kind st))]
                                                                 [[(:holder st) (second (body (:payload st)))] (get own (:id st))]))))
                         model)]
            (recur record' (merge ids own) back' started' ended' model' more
                   (conj out {:n (:n a) :act a :build text :lean lans :notes (select-keys notes [:not-built :why :stray]) :record-before record :thing th
                              :build-digest (digest-text started' ended' reached back')
                              :lean-digest (some-> ldig gjoin/lean-digest)})))))))
    (catch clojure.lang.ExceptionInfo e
      (if-let [why (:inexpressible (ex-data e))]
        {:inexpressible why}
        (throw e)))))

(defn compare-history [hc lean]
  (let [steps (run-history hc lean)]
    (if (map? steps)
      steps
      {:steps steps
       :first (first (keep-indexed
                      (fn [i s]
                        (cond
                          (:not-built (:notes s)) (assoc s :i i :what :not-built)
                          (not= (:lean s) (:build s)) (assoc s :i i :what :answer)
                          (not= (:lean-digest s) (:build-digest s)) (assoc s :i i :what :state)))
                      steps))})))

(defn run-cases [cases]
  (let [lean (machine/ask cases)]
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
                 (cond-> (and first (= :not-built (:what first))) (update-in [:not-built (:not-built (:notes first))] (fnil inc 0)))
                 (cond-> (and first (not= :not-built (:what first)))
                   (update :firsts conj {:case (:name hc) :diff (dissoc first :act) :act (:act first)})))))))
     {:histories 0 :acts 0 :same 0 :inexpressible {} :not-built {} :firsts []}
     cases)))

(defn report [label r]
  (println (format "%s: %d histories, %d acts, %d same before a first difference; %d histories differ; %d not expressible in the store's form %s; stopped at a not-built act %s"
                   label (:histories r) (:acts r) (:same r) (count (:firsts r))
                   (reduce + (vals (:inexpressible r))) (pr-str (:inexpressible r)) (pr-str (:not-built r)))))

(defn- store-history
  "A drawn history as level 2 draws one (`l2/one-history`), with no kind of
  item the store's form holds none of in edition 1: no release, rule or
  hold in the first state, and no release, upload or stored reaction drawn
  as an act. The harness's own flaws are kept."
  [r i]
  (let [persons (vec (take (g/between r 2 3) (g/shuffle-with r [1 2 3 4])))
        others (vec (take (g/between r 0 1) (g/shuffle-with r [:agent.9])))
        parties (vec (concat (map t/person persons) others))
        st (g/end-some r (g/lane-state r {:w {:given 2 :lent 1 :row 3 :limit 1 :voice 2 :challenge 1 :here 1 :owners 1}
                                          :n (g/between r 5 8) :parts [5 6] :persons persons :others others :time? true})
                       0.1)
        n (g/between r 8 14)
        w {:row 4 :give 2 :lend 2 :end 3 :voice 3 :here 1 :challenge 1 :control 2 :owner-act 2 :close 1 :empty 1 :again 1}
        acts (loop [k 1 line {:items (:items st) :ended (:ended st) :record []} out []]
               (if (< n k)
                 out
                 (let [a (g/flaw r (g/random-act r line {:n k :v (+ 900 k) :fresh (+ 600 (* 10 k)) :parties parties
                                                         :parts [5 6] :w w})
                                 (:items line))]
                   (recur (inc k)
                          (-> line (update :items into (map #(assoc % :place (:place a) :stamp (:stamp a)) (:starts a)))
                              (update :ended into (:ends a)))
                          (conj out a)))))]
    {:name (str "s" i) :items (:items st) :ended (:ended st) :reached (g/clocks r (:items st))
     :policies [(g/policy r)] :acts acts :record [] :questions [["run" "run"]]}))

(defn store-cases [seed acts]
  (let [r (g/rng (+ seed 41))]
    (loop [i 0 total 0 out []]
      (if (<= acts total) out
          (let [h (store-history r i)] (recur (inc i) (+ total (count (:acts h))) (conj out h)))))))

(defn -main [& args]
  (let [seed (or (some-> (first args) parse-long) 1)
        acts (or (some-> (second args) parse-long) 10000)
        sets [["sentence 8's pairs" (l2/pairs-cases)]
              ["sentence 9's drawn histories" (l2/generated-cases seed acts)]
              ["the base's first acts" (l2/base-cases seed 200)]
              ["drawn histories in the store's form" (store-cases seed acts)]]
        results (for [[label cs] sets] (let [r (reduce (fn [a b] (merge-with (fn [x y] (cond (map? x) (merge-with + x y) (vector? x) (into x y) :else (+ x y))) a b))
                                                       (map run-cases (partition-all 400 cs)))]
                                         (report label r)
                                         [label r]))
        results (vec results)
        firsts (mapcat (comp :firsts second) results)]
    (doseq [[k n] (sort-by (comp - val) (frequencies (map (fn [f] [(:what (:diff f)) (:lean (:diff f)) (:build (:diff f))
                                                                  (mapv :kind (:starts (:act f))) (count (:ends (:act f)))]) firsts)))]
      (println " kind" n (pr-str k)))
    (doseq [f (take 12 firsts)]
      (println " first difference:" (:case f) "act" (:n (:diff f)) (:what (:diff f)) "lean" (:lean (:diff f)) "build" (:build (:diff f))
               (pr-str (:notes (:diff f))))
      (when (= :state (:what (:diff f)))
        (println "   lean " (:lean-digest (:diff f)))
        (println "   build" (:build-digest (:diff f)))))
    (println (if (empty? firsts) "PASSED" "FAILED")
             "15. Brief G's harness agrees with the Lean on every history it runs through the module's step.")
    (shutdown-agents)
    (System/exit (if (empty? firsts) 0 1))))

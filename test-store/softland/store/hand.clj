(ns softland.store.hand
  "A maker's hand for the proofs of the gates: people with real Ed25519
  keys, the acts they send in the form the door takes, the first acts of a
  base, the making of a lane, and the thing that the door makes of an act.
  Pure code; no check is in it.

  A send is `[act signed-in]`, what the door's `send-act` takes. Every id,
  pick and key here is drawn from a name, so two runs make the same acts."
  (:require [softland.store.door.digest :as digest]
            [softland.store.door.ids :as ids]
            [softland.store.door.signature :as signature]
            [softland.store.gate.seam :as seam]
            [softland.store.record.in-memory :as mem]
            [softland.store.record.keys :as keys])
  (:import [java.security KeyPairGenerator SecureRandom Signature]
           [java.security.spec NamedParameterSpec]
           [java.util UUID]))

(defn uuid-of [x] (UUID/nameUUIDFromBytes (.getBytes (pr-str x) "UTF-8")))
(defn person [n] (keyword (str "person." n)))
(defn part [x] [:part (uuid-of [:part x])])

;; --------------------------------------------------------------- her keys

(def ^:private keypairs (atom {}))

(defn- keypair [k]
  (or (get @keypairs k)
      (let [rnd (doto (SecureRandom/getInstance "SHA1PRNG") (.setSeed (.getBytes (pr-str [:key k]) "UTF-8")))
            kp (.generateKeyPair (doto (KeyPairGenerator/getInstance "Ed25519") (.initialize (NamedParameterSpec. "Ed25519") rnd)))]
        (swap! keypairs assoc k kp)
        kp)))

(defn public [k] (signature/public-hex (.getPublic (keypair k))))

(defn signed
  "The act with a signature by key `k`, which the base holds as `key-item`."
  [act key-item k]
  (let [s (doto (Signature/getInstance "Ed25519") (.initSign (.getPrivate (keypair k))) (.update ^bytes (digest/digest act)))]
    (assoc act :signature {:key key-item :bytes (apply str (map #(format "%02x" (bit-and % 0xff)) (.sign s)))})))

;; --------------------------------------------------------------- her acts

(defn act
  "An act with nothing in it but what `more` gives."
  [who lane pick place & [more]]
  (merge {:version 1 :who who :lane lane :pick (uuid-of [:pick pick]) :place place :stands-on [] :facts [] :ends []} more))

(defn id-of [{:keys [who lane pick]}] (ids/act-id who lane pick))
(defn item "The id of the act's n-th item." [a n] (ids/item-id (id-of a) n))

(defn sent
  "The act with the outcome of her sign-in through a way."
  [act way]
  [act {:who (:who act) :verifier way :at 0}])

(defn row [e k v & [more]] (merge {:e (uuid-of [:entity e]) :k k :v v} more))
(defn right [p see write give] {:covers p :see see :write write :give give})
(defn given [holder from r] {:softland.store/given (assoc r :holder holder :from from)})
(defn lent [holder from r] {:softland.store/lent (assoc r :holder holder :from from)})
(defn limit [n] {:softland.store/limit {:at-most n}})
(defn piece [p v] {:softland.store/piece {:piece p :value v}})
(defn new-key [k] {:softland.store/key {:scheme :ed25519 :public (public k)}})

(defn owner-state
  "An owner state of seats `[ownership person weight]`."
  [seats T & [more]]
  {:softland.store/owner-state
   (merge {:seats (mapv (fn [[o p w]] {:ownership o :person p :weight w}) seats) :T T :counting :weights :timer nil :signatures false
           :voice {:dies-with-state true :taken-back true :lent false} :stops-clock :any-taken-act-on-the-fixed-path}
          more)})

(defn voice
  "Her voice for an act, under an owner state: an act of its own, sent
  before the other, which stands on it."
  [who pick for-act own state]
  (assoc (act who (:lane for-act) pick [:fixed-path]) :stands-on [own]
         :facts [{:softland.store/voice {:agrees-to (digest/content-hex for-act) :under state}}]))

(defn stands [act & more] (update act :stands-on into more))

;; ------------------------------------------------------------ the base's first

(def base ids/base-lane)
(def first-owner (person 1))

(def first-key (act first-owner base :first-key [:person first-owner] {:facts [(new-key 1)]}))

(def first-seat
  (let [a (act first-owner base :first-seat [:fixed-path])]
    (assoc a :facts [{:softland.store/ownership {:person first-owner}}
                     (owner-state [[(item a 0) first-owner 1]] 1 {:signatures true})])))

(def base-own (item first-seat 0))
(def base-state (item first-seat 1))

(defn by-base-owner [a] (signed a (item first-key 0) 1))

(defn policy-acts
  "What the base's first owner sends to change the policy: her voice, then
  the act that stands on it, both signed."
  [pick facts & [ends]]
  (let [a (act first-owner base pick [:policy] {:facts facts :ends (vec ends)})
        v (voice first-owner [:voice pick] a base-own base-state)]
    [(by-base-owner v) (by-base-owner (stands a base-state (item v 0)))]))

(def first-ways (policy-acts :first-ways [(piece :sign-in-way :email)]))
(def way (item (second first-ways) 0))

(def first-acts
  "The base's first acts, sent at the deploy (laws 16, 23, 56): her first
  key, unsigned; her seat with the base's first owner state; the first
  sign-in way. From there on everyone comes through the way."
  (mapv #(sent % :deploy) (concat [first-key (by-base-owner first-seat)] first-ways)))

(defn came-in
  "A person's first act, in her own record: her first key, through the
  way."
  [n]
  (act (person n) base [:key n] [:person (person n)] {:facts [(new-key n)]}))

(defn key-of [n] (if (= 1 n) (item first-key 0) (item (came-in n) 0)))
(defn by [n a] (signed a (key-of n) n))

(defn another-key
  "Her n-th person's further key `k`, signed by her first."
  [n k]
  (by n (act (person n) base [:key n k] [:person (person n)] {:facts [(new-key k)]})))

;; ------------------------------------------------------------- her lanes

(defn lane
  "A lane that person n makes: {:lane :make :open :own :state}, `:make`
  being the making act. `more` goes into its owner state."
  [n name & [more]]
  (let [who (person n)
        pick (uuid-of [:pick [:lane name]])
        l (ids/lane-id who pick)
        a (act who l [:lane name] [:fixed-path])]
    {:lane l :who who :n n :open (item a 0) :own (item a 1) :state (item a 2)
     :make (assoc a :facts [{:softland.store/open {}} {:softland.store/ownership {:person who}}
                            (owner-state [[(item a 1) who 1]] 1 more)])}))

(defn write
  "A row by the lane's owner, standing on her ownership."
  [{:keys [lane who own]} pick p e k v & [more]]
  (act who lane pick p {:stands-on [own] :facts [(row e k v more)]}))

(defn here
  "The lane's owner's \"I am here\" (law 21), on the fixed path."
  [{:keys [lane who own]} pick]
  (act who lane pick [:fixed-path] {:stands-on [own] :facts [{:softland.store/i-am-here {}}]}))

(defn owners-act
  "What the lane's one owner sends for an act that takes T: her voice and
  the act."
  [{:keys [lane who own state]} pick place facts & [ends]]
  (let [a (act who lane pick place {:facts facts :ends (vec ends)})
        v (voice who [:voice pick] a own state)]
    [v (stands a state (item v 0))]))

;; ------------------------------------------------ acts that a proof sends

(def part-a (part :a))
(def part-b (part :b))
(def part-c (part :c))

(defn her
  "Her acts, sent through the first way."
  [& acts]
  (mapv #(sent % way) acts))

(defn agent-of [n]
  (let [pick (uuid-of [:agent n]) x (ids/party :agent (ids/agent-id (person n) pick))]
    {:agent x :record (by n (act (person n) base [:agent n] [:person (person n)]
                                           {:facts [{:softland.store/whose-agent {:agent x :pick pick}}]}))}))

(defn traffic
  "The i-th act of a lane: rows, gives, lends, ends, limits, acts that are
  refused, the same act again and another thing under a used id."
  [{:keys [lane who own n] :as l} i]
  (let [q (person (inc (mod n 8)))
        r (quot i 12)
        pick (fn [k] [:t r k])
        give (act who lane (pick 1) part-a {:stands-on [own] :facts [(given q own (right part-a true true false))]})
        g (item give 0)
        x (:agent (agent-of n))
        lend (act who lane (pick 8) part-a {:stands-on [own] :facts [(lent x own (right part-a true true false))]})
        first-row (write l (pick 0) part-a (mod r 5) :title (str "row " r))]
    (case (long (mod i 12))
      0 first-row
      1 give
      2 (act q lane (pick 2) part-a {:stands-on [g] :facts [(row 7 :by-q r)]})
      3 (act q lane (pick 3) part-b {:stands-on [g] :facts [(row 7 :by-q r)]})
      4 (write l (pick 4) part-a (mod r 5) :title (str "again " r) {:replaces (item first-row 0)})
      5 (act who lane (pick 5) part-a {:stands-on [own] :ends [g]})
      6 (act q lane (pick 6) part-a {:stands-on [g] :facts [(row 8 :by-q r)]})
      7 (act who lane (pick 7) part-c {:stands-on [own] :facts [(limit 3)]})
      8 lend
      9 (act x lane (pick 9) part-a {:stands-on [(item lend 0)] :facts [(row 9 :by-agent r)]})
      10 first-row
      11 (write l (pick 0) part-a (mod r 5) :title "another thing under its id"))))

(defn two-owners
  "A lane of persons 2 and 3 at T 2, and what each holds there."
  [name]
  (let [l (lane 2 [:two name])
        a (act (:who l) (:lane l) :second [:fixed-path])
        p3 (person 3)
        a (assoc a :facts [{:softland.store/ownership {:person p3}}
                           (owner-state [[(:own l) (:who l) 1] [(item a 0) p3 1]] 2)])
        v (voice (:who l) :second-voice a (:own l) (:state l))
        own3 (item a 0)
        x2 (:agent (agent-of 2)) x3 (:agent (agent-of 3))
        all (right part-a true true true)
        give (act (:who l) (:lane l) :give part-a {:stands-on [(:own l)] :facts [(given p3 (:own l) all)]})
        lend3 (act p3 (:lane l) :lend3 part-a {:stands-on [(item give 0)] :facts [(lent x3 (item give 0) all)]})
        lend2 (act (:who l) (:lane l) :lend2 part-a {:stands-on [(:own l)] :facts [(lent x2 (:own l) all)]})]
    (assoc l :state (item a 1) :own3 own3 :x2 x2 :x3 x3 :give (item give 0)
           :lend3 (item lend3 0) :lend2 (item lend2 0)
           :starts [(:make l) v (stands a (:state l) (item v 0)) give lend3 lend2])))

(defn takeovers
  "Packet A's three: `[name acts]`, the last act of each the takeover."
  [{:keys [lane who own own3 state x2 x3 give lend2 lend3]}]
  (let [one-voice (fn [pick facts ends]
                    (let [a (act who lane pick [:fixed-path] {:facts facts :ends ends}) v (voice who [:voice pick] a own state)]
                      [v (stands a state (item v 0))]))
        to4 (act who lane :to4 [:fixed-path])
        to-system (act who lane :to-system [:fixed-path])
        ends-seat (act first-owner base :a3 [:fixed-path] {:ends [base-own]})
        v (voice first-owner :a3-voice ends-seat base-own base-state)]
    [["A3: the base's first person ends her own permission, with her voice" (her (by-base-owner v) (by-base-owner (stands ends-seat base-state (item v 0))))]
     ["A3: the same, on her ownership alone" (her (by-base-owner (stands (assoc ends-seat :pick (uuid-of :a3b)) base-own)))]
     ["A4: one owner of two hands the lane to another" (apply her (one-voice :to4 [{:softland.store/ownership {:person (person 4)}} (owner-state [[(item to4 0) (person 4) 1]] 1)] [own own3]))]
     ["A4: one owner of two drops the other" (apply her (one-voice :drop [(owner-state [[own who 1]] 1)] [own3]))]
     ["A4: one owner of two hands it to the system" (apply her (one-voice :to-system [{:softland.store/ownership {:person :system}} (owner-state [[(item to-system 0) :system 1]] 1)] [own own3]))]
     ["A5: an agent ends the permission it was lent from" (her (act x3 lane :a5 part-a {:stands-on [lend3] :ends [give]}))]
     ["A5: an agent ends its owner's ownership" (her (act x2 lane :a5 [:fixed-path] {:stands-on [lend2] :ends [own]}))]]))

(defn by-the-system [{:keys [lane own]}]
  (her (act :system lane :s1 part-a {:stands-on [own] :facts [(row 1 :t "x")]})
       (act :system lane :s2 part-a {:facts [(row 1 :t "x")]})))

;; ------------------------------------------------------- what the door makes

(defn stamped
  "A send as the door appends it (`softland.store.door.additions`)."
  [[act signed-in] {:keys [time base edition] :or {time 0 base 0 edition 1}}]
  (assoc act :act-id (id-of act) :door-time time :rules-edition edition :base-point base :signed-in signed-in))

;; -------------------------------------------------- a store in memory

(defn made-of
  "The record that the pure step makes of a gate's things, in their order."
  ([gate things] (made-of mem/empty-record gate things))
  ([record gate things] (reduce (fn [rec thing] (:record (seam/step rec gate thing))) record things)))

(defn tables-of
  "A record in memory as a gate's tables hold it (`softland.store.record.keys`):
  {:ids :line :things :entries :runs :index :copy}, each from a top-level key."
  [{:keys [ids line things entries runs index copy strays]}]
  {:ids (into {} (for [[[l id] v] ids] [(keys/act-key l id) v]))
   :line (into {} (for [[l rows] line] [(keys/lane-text l) (into {} rows)]))
   :things (into {} (for [[l xs] things] [(keys/lane-text l) (into {} xs)]))
   :entries (into {} (concat (for [[[l k] v] entries] [(keys/under-lane l k) v])
                             (for [[w n] strays] [(keys/stray-key w) n])))
   :runs (into {} (for [[[l k] run] runs :when (seq run)] [(keys/under-lane l k) (into {} run)]))
   :index (reduce (fn [m [[l p cell] run]]
                    (let [[_ k [text _]] (keys/placed [:index l p cell 0 nil])] (assoc-in m [k text] (into {} run))))
                  {} index)
   :copy (into {} (for [[k run] copy] [(keys/copy-key k) (into {} run)]))})

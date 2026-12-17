(ns softland.store.gate.stands
  "Permissions in one lane under laws 24 to 29, 43 to 45 and 47 of
  `proofs/LAWS.md`: whether one stands, what a party holds on a part, whether
  a sender may start or end one, and the person at the root of a chain of
  lends. Pure code. Nothing in the module calls it yet.

  It reads two things of a lane, as `seen`: `:started`, the items in the
  order they were started, and `:ended`, the ids ended by name. An item is
  the form in memory that the act which started it said:

    {:id :kind :holder :place :holds :from :hangs? :given-by}

  `:kind` is `:given`, `:lent`, `:release` or `:ownership`. `:holds` has
  `:see`, `:write` and `:give`, the set of rights its holder may pass on to
  another person, `:give` itself among them when she may pass the right to
  give. `from-two-ids` makes this form from the form with two ids.

  An item starts once and ends at most once, so nothing is written on what
  hangs below an end: whether a permission stands is read up its chain."
  (:require [clojure.set :as set]
            [softland.store.act :as act]))

;; --------------------------------------------------------------- the inputs

(def code-ceiling
  "The longest chain of lends the code lets stand, whatever a policy says
  (law 44). A walk up a chain stops here, so rows that came by another hand
  cannot make it go round or run long."
  32)

(declare held-by?)

(def defaults
  "What the laws leave open, as inputs of every function here, with the
  value each takes when the caller names none. None of them is decided."
  {;; law 44: a number in the base's policy; no number is chosen
   :max-chain     8
   ;; law 44: the ceiling in the code; the number in force is the lower
   :chain-ceiling code-ceiling
   ;; law 52 calls both a default of one owner, law 28 says them as a rule.
   ;; An entry that is false answers :needs-owners-voices.
   :one-owner-may {:give true :end-ordinary true}
   ;; whether a holder covers a party (law 24, the core's `Item.heldBy`):
   ;; her own, or for a person what everyone (`:anyone`, `:anyone-signed-in`)
   ;; holds; agents, runs and stored reactions only borrow (law 25)
   :covered-by?   (fn [holder party] (held-by? holder party))
   ;; whether an agent or a run is the person's own: law 60 reads it from
   ;; the base's "agent n is person p", which the caller gives; with none
   ;; given, none is hers
   :own-agent?    (constantly false)
   ;; law 55: in a draft lane, the ids of the base the act stands on, which
   ;; the lane has not started (the machine's `outside`); the caller gives
   ;; them, only those whose lend in the base still stands (K294, law 25:
   ;; it falls when a lender ends), and outside a draft there are none. They
   ;; carry write and no see (K317, laws 29, 55)
   :outside       #{}})

(defn- inputs
  [opts]
  (let [opts (if (map? opts) opts {})
        pick (fn [k ok?] (let [v (get opts k)] (if (ok? v) v (get defaults k))))]
    {:max-chain     (get opts :max-chain (:max-chain defaults))
     :chain-ceiling (pick :chain-ceiling nat-int?)
     :one-owner-may (merge (:one-owner-may defaults)
                           (when (map? (:one-owner-may opts)) (:one-owner-may opts)))
     :covered-by?   (pick :covered-by? ifn?)
     :own-agent?    (pick :own-agent? ifn?)
     :outside       (let [v (get opts :outside)] (if (coll? v) (set v) (:outside defaults)))}))

(defn chain-in-force
  "The longest chain of lends that a start may make: the lower of the
  policy's number and the ceiling. A number that is not one leaves the
  ceiling in force."
  [opts]
  (let [{:keys [max-chain chain-ceiling]} (inputs opts)]
    (if (nat-int? max-chain) (min max-chain chain-ceiling) chain-ceiling)))

;; ---------------------------------------------------------------- parties

(defn- person? [p] (= :person (act/party-kind p)))

(defn- everyone? [p] (contains? act/everyone p))

(defn- borrower?
  "An agent, a run, or a stored reaction (law 25).
  Missing shape: no page writes a stored reaction as a party, so any keyword
  that is not a person, everyone or `:system` is taken to be a borrower."
  [p]
  (and (keyword? p) (not= :system p) (not (person? p)) (not (everyone? p))))

(defn- reaction?
  "A stored reaction. Missing shape: `act/party-kind` has no kind for one, so
  it is read from its id, `reaction.<n>`."
  [p]
  (and (keyword? p) (nil? (namespace p)) (boolean (re-matches #"reaction\..+" (name p)))))

(defn- actor? [p] (or (person? p) (borrower? p)))

(defn- held-by?
  "An item's holder covers the party (law 24, the core's `Item.heldBy`): her
  own, or, for a person, one everyone holds. Agents, runs and stored
  reactions only borrow (law 25), so a give to everyone does not reach them."
  [holder party]
  (or (= holder party) (and (everyone? holder) (person? party))))

(defn- holder? [p] (or (actor? p) (everyone? p)))

;; ------------------------------------------------------------------ rights

(def ^:private all-rights
  "What an ownership holds on every part of its lane (law 28)."
  {:see true :write true :give #{:see :write :give}})

(defn- rights
  "The rights an item says. `:part` in `:holds` is the part they are on, and
  `:exact`, when there, the one exact act of it that the right covers (law
  29); with none it covers the part."
  [it]
  (if (= :ownership (:kind it))
    all-rights
    (let [h (if (map? (:holds it)) (:holds it) {})
          g (:give h)]
      (cond-> {:see   (true? (:see h))
               :write (true? (:write h))
               :give  (if (coll? g) (set (filter #{:see :write :give} g)) #{})}
        (some? (:part h)) (assoc :part (:part h))
        (some? (:exact h)) (assoc :exact (:exact h))))))

(defn- covers-within?
  "What `r` covers lies within what `s` covers (law 29): one exact act lies
  within its part and within itself; a part lies within no one act."
  [r s]
  (or (nil? (:exact s)) (and (some? (:exact r)) (= (:exact r) (:exact s)))))

(defn- within?
  "`r` is no wider than `s` (laws 24, 25, 29)."
  [r s]
  (and (or (not (:see r)) (:see s))
       (or (not (:write r)) (:write s))
       (set/subset? (:give r) (:give s))
       (covers-within? r s)))

(defn- meet-rights
  "The lower of two rights (laws 25, 26; the core's `Right.meet`): the
  narrower cover, and of each right the lower. Where the covers do not meet,
  two parts or two exact acts, nothing is left, and `r` keeps its cover. A
  right that names no part is on the part of the other."
  [r s]
  (let [part (if (some? (:part r)) (:part r) (:part s))
        apart? (and (some? (:part s)) (not= part (:part s)))
        c (cond apart? ::none (covers-within? r s) (:exact r) (covers-within? s r) (:exact s) :else ::none)]
    (if (= ::none c)
      (assoc r :see false :write false :give #{})
      (cond-> {:see (and (:see r) (:see s)) :write (and (:write r) (:write s))
               :give (set/intersection (:give r) (:give s))}
        (some? part) (assoc :part part)
        (some? c) (assoc :exact c)))))

(defn- sees-part?
  "See of the whole part (laws 29, 35): a right on one exact act is no see
  of its part."
  [r]
  (and (:see r) (nil? (:exact r))))

(defn- writes-part?
  "Write of the whole part (law 29): a right on one exact act lets only that
  act through, so it is no write of its part."
  [r]
  (and (:write r) (nil? (:exact r))))

(defn- reaches?
  "The right lets this act through (law 29): a part-wide right any act of
  the part, one on an exact act only the act whose digest it names."
  [r digest]
  (or (nil? (:exact r)) (and (some? digest) (= digest (:exact r)))))

(defn- right-place
  "The part a permission's right is on. The right says it (`:part` in
  `:holds`); the place is where the act that started it sat. With no `:part`
  given the right is on its place, the default of one-place forms."
  [it]
  (let [p (when (map? (:holds it)) (:part (:holds it)))]
    (if (some? p) [:part p] (:place it))))

(defn- right-form?
  "`:holds` says a right (see, write, give), not a piece such as a hand's."
  [h]
  (and (map? h) (boolean (some #(contains? h %) [:see :write :give]))))

(defn- rights-in
  "The rights a permission passes on: passing on the right to give is
  passing on a right too (law 24), so it needs `:give` in the giver's set."
  [r]
  (cond-> #{}
    (:see r) (conj :see)
    (:write r) (conj :write)
    (seq (:give r)) (conj :give)))

(defn- gives-each?
  [r s]
  (set/subset? (rights-in r) (:give s)))

(defn- merge-rights
  [a b]
  {:see (or (:see a) (:see b)) :write (or (:write a) (:write b))
   :give (set/union (:give a) (:give b))})

(def ^:private no-rights {:see false :write false :give #{}})

;; --------------------------------------------------------------- the chain

(defn- context
  [seen opts]
  (let [started (if (sequential? (:started seen)) (filter map? (:started seen)) [])
        ended (:ended seen)]
    {:started started
     :idx (reduce (fn [m it] (let [i (:id it)]
                               (if (or (nil? i) (contains? m i)) m (assoc m i it))))
                  {} started)
     :ended (if (coll? ended) (set ended) #{})
     :o (inputs opts)}))

(defn- act-in
  "The act as a verdict reads it (law 59): its sender and the ids it names
  as standing on. A bare party is an act that names nothing. When the caller
  gives them: `:content`, what the act says (a voice of another counts only
  if it names this), `:digest`, the act's digest (a right on one exact act
  lets only that act through, law 29), `:src`, the id its write stands on,
  `:srcs`, the ids each of its writes stands on (`used-by`), `:replaces`, the
  row its write replaces (law 39), `:ends`, the ids it ends by name."
  [x]
  (if (map? x)
    (cond-> {:who (:who x) :stands (if (coll? (:stands x)) (vec (:stands x)) [])}
      (contains? x :content) (assoc :content (:content x))
      (contains? x :digest) (assoc :digest (:digest x))
      (contains? x :src) (assoc :src (:src x))
      (coll? (:srcs x)) (assoc :srcs (vec (:srcs x)))
      (some? (:replaces x)) (assoc :replaces (:replaces x))
      (coll? (:ends x)) (assoc :ends (vec (:ends x))))
    {:who x :stands []}))

(defn- covers? [ctx holder party] (boolean ((:covered-by? (:o ctx)) holder party)))

(defn- ended-in? [ctx id] (contains? (:ended ctx) id))

(defn- falls-with-source?
  "A permission that is lent falls with what it was lent from (law 25); a
  give to a person stands on its own (law 26)."
  [it]
  (boolean (:hangs? it)))

(defn- climb
  "From the item at `id` up what it hangs on, to the first item that does
  not hang. Gives `:ids`, the lowest first, and `:whole?` when that top was
  reached. A missing source, a circle, or more lends than the ceiling leave
  it not whole."
  [ctx id]
  (let [idx (:idx ctx)
        ceiling (:chain-ceiling (:o ctx))]
    (loop [id id
           ids []
           walked #{}]
      (let [it (get idx id)]
        (cond
          (nil? it) {:ids ids :broken :missing}
          (contains? walked id) {:ids ids :broken :circle}
          (not (falls-with-source? it)) {:ids (conj ids id) :whole? true}
          (>= (count ids) ceiling) {:ids (conj ids id) :broken :past-the-ceiling}
          :else (recur (:from it) (conj ids id) (conj walked id)))))))

(defn- stands-in?
  [ctx id]
  (let [{:keys [ids whole?]} (climb ctx id)]
    (boolean (and whole? (not-any? #(ended-in? ctx %) ids)))))

(defn- chain-length-in
  [ctx id]
  (let [{:keys [ids whole?]} (climb ctx id)]
    (when whole? (dec (count ids)))))

(defn- root-in
  "The person at the root of the chain at `id` (laws 43, 47): the holder of
  its top. Where the top is held by everyone, the person who lent from it."
  [ctx id]
  (let [{:keys [ids whole?]} (climb ctx id)
        idx (:idx ctx)]
    (when whole?
      (let [top-holder (:holder (get idx (peek ids)))]
        (cond
          (person? top-holder) top-holder
          (< 1 (count ids))
          (let [first-lender (:given-by (get idx (nth ids (- (count ids) 2))))]
            (when (person? first-lender) first-lender)))))))

(defn- narrowed
  "A permission as its narrowings leave it (laws 25, 26): each narrowing of
  it only lowers it, so a later one never lifts an earlier one, and the id
  stays the same."
  [ctx it]
  (reduce (fn [r n] (if (and (= :narrowing (:kind n)) (= (:id it) (:from n)))
                      (meet-rights r (rights n))
                      r))
          (rights it)
          (:started ctx)))

(defn- right-now
  "The right an item gives now on the place `pl` (laws 25, 26): its own, as
  narrowed, and for a lend capped by what is left of each permission above
  it on that place. An ownership gives every right on every part."
  [ctx it pl]
  (reduce (fn [r j]
            (let [x (get (:idx ctx) j)]
              (cond
                (nil? x) r
                (= :ownership (:kind x)) r
                (and (#{:given :lent} (:kind x)) (= pl (right-place x))) (meet-rights r (narrowed ctx x))
                :else r)))
          (narrowed ctx it)
          (rest (:ids (climb ctx (:id it))))))

(defn stands?
  "The permission at `id` is started, not ended, and so is all it hangs on."
  ([seen id] (stands? seen id {}))
  ([seen id opts] (stands-in? (context seen opts) id)))

(defn chain-length
  "How many lends the chain at `id` holds; nil when it is not whole."
  ([seen id] (chain-length seen id {}))
  ([seen id opts] (chain-length-in (context seen opts) id)))

(defn root-person
  "The person at the root of the chain of lends at `id`; nil when there is
  none."
  ([seen id] (root-person seen id {}))
  ([seen id opts] (root-in (context seen opts) id)))

;; ------------------------------------------------------------ what she holds

(defn- holds-it?
  [ctx party it]
  (and (covers? ctx (:holder it) party) (stands-in? ctx (:id it))))

(defn holds
  "What a party holds on a part: the rights of her standing permissions on
  it. An ownership holds every right on every part (law 28); see and write
  are separate (law 29). A release is not among them: what it lets is a
  write out of its part (law 45), which `released?` answers."
  ([seen party part] (holds seen party part {}))
  ([seen party part opts]
   (let [ctx (context seen opts)]
     (reduce merge-rights no-rights
             (for [it (vals (:idx ctx))
                   :when (or (= :ownership (:kind it))
                             (and (#{:given :lent} (:kind it)) (= [:part part] (right-place it))))
                   :when (holds-it? ctx party it)]
               ;; as narrowed and capped (laws 25, 26); see or write on one
               ;; exact act is no see or write of the part (law 29)
               (let [r (right-now ctx it [:part part])]
                 (assoc r :see (sees-part? r) :write (writes-part? r))))))))

(declare names-why stood)

(defn released?
  "A party holds a standing release from a part (law 45), read as the lend it
  is (laws 25, 26, 35): the release, as its narrowings leave it, sees the
  part whole, and so does the permission it hangs on, as narrowed and capped
  now. Given an act (`{:who :stands}`) instead of a bare party, only the ids
  it names are read (law 59)."
  ([seen party part] (released? seen party part {}))
  ([seen party part opts]
   (let [ctx (context seen opts)
         pl [:part part]
         mine (if (map? party)
                (stood ctx (act-in party))
                (filter #(holds-it? ctx party %) (vals (:idx ctx))))]
     (boolean (some #(and (= :release (:kind %)) (= pl (right-place %))
                          (stands-in? ctx (:id %))
                          (sees-part? (narrowed ctx %))
                          (when-let [x (get (:idx ctx) (:from %))]
                            (or (= :ownership (:kind x))
                                (and (#{:given :lent} (:kind x)) (= pl (right-place x))
                                     (sees-part? (right-now ctx x pl))))))
                    mine)))))

(defn may-write
  "Whether the act may write a row in a part (laws 25, 29, 55, 59), judged
  from the ids it names and nowhere else: what it names can be stood on, and
  the right its write stands on (`:src` of the act, or with none any right it
  names) gives write on the part now, and reaches this act (`:digest`) when
  it covers one exact act. In a draft, an id of the base it stands on
  (`:outside`) lets its write through (law 55). Gives `{:answer :yes}` or
  `{:answer :no :why <word>}`."
  ([seen act part] (may-write seen act part {}))
  ([seen act part opts]
   (let [ctx (context seen opts)
         act (act-in act)
         pl [:part part]
         ids (if (contains? act :src) [(:src act)] (:stands act))
         writes? (fn [i]
                   (or (and (contains? (:outside (:o ctx)) i) (nil? (get (:idx ctx) i))
                            (some #{i} (:stands act)))
                       (some #(and (= i (:id %)) (#{:ownership :given :lent} (:kind %))
                                   (or (= :ownership (:kind %)) (= pl (right-place %)))
                                   (let [r (right-now ctx % pl)]
                                     (and (:write r) (reaches? r (:digest act)))))
                             (stood ctx act))))]
     (cond
       (not (actor? (:who act))) {:answer :no :why :sender-cannot-act}
       (names-why ctx act) {:answer :no :why (names-why ctx act)}
       ;; K295, K317 (laws 29, 39, 55): a write that replaces a row needs
       ;; see of the part from what it names; a draft's base ids carry none
       (and (contains? act :replaces)
            (not (some #(and (#{:ownership :given :lent} (:kind %))
                             (or (= :ownership (:kind %)) (= pl (right-place %)))
                             (sees-part? (right-now ctx % pl)))
                       (stood ctx act))))
       {:answer :no :why :replaces-unseen}
       (some writes? ids) {:answer :yes}
       :else {:answer :no :why :no-write-here}))))

(defn used-by
  "What a taken act uses up, which the record ends with it (laws 26, 29; the
  core's `usedBy`, D7): a cover of one exact act lets that act through once.
  For each write of the act (`:srcs`, or `:src`; a give, lend, release, hand
  or narrowing made from a cover is not its use), the right it stands on,
  among the ids the act names, when that right now covers one exact act and
  reaches this act (`:digest`); and each right above it in its chain of
  lends whose own cover now is that act. Ids the act ends by name (`:ends`)
  and ids already ended are left out. A voice used up (law 53) is not B's.
  A second act under a used cover then names what does not stand."
  ([seen act part] (used-by seen act part {}))
  ([seen act part opts]
   (let [ctx (context seen opts)
         act (act-in act)
         pl [:part part]
         srcs (filter (set (:stands act)) (or (:srcs act) (when (contains? act :src) [(:src act)])))
         on-pl (fn [x] (and x (#{:ownership :given :lent} (:kind x))
                            (or (= :ownership (:kind x)) (= pl (right-place x)))))
         used (mapcat (fn [i]
                        (let [it (get (:idx ctx) i)]
                          (when (on-pl it)
                            (let [r (right-now ctx it pl)]
                              (when (and (some? (:exact r)) (reaches? r (:digest act)))
                                (cons i (filter (fn [j]
                                                  (let [x (get (:idx ctx) j)]
                                                    (and (on-pl x) (not= :ownership (:kind x))
                                                         (= (:exact r) (:exact (right-now ctx x pl))))))
                                                (rest (:ids (climb ctx i))))))))))
                      srcs)]
     (vec (distinct (remove #(or (some #{%} (:ends act)) (ended-in? ctx %)) used))))))

(defn- stood
  "The items the act names that its sender holds (law 59): her standing,
  read from those ids and nowhere else."
  [ctx {:keys [who stands]}]
  (keep #(let [it (get (:idx ctx) %)]
           (when (and it (covers? ctx (:holder it) who)) it))
        stands))

(defn- names-why
  "Why the ids an act names cannot be stood on, or nil (law 59): each is
  started and stands up its chain, none is a row, and each item of the lane
  among them is hers, an owner state or a voice apart (\"refuses an act
  that names a right she does not hold\": a release or a lane she does not
  hold too). In a draft lane an id of the base she stands on, which the
  lane has not started, is named too (law 55, `:outside`)."
  [ctx {:keys [who stands] :as act}]
  (some (fn [i]
          (let [it (get (:idx ctx) i)]
            (cond
              (and (nil? it) (contains? (:outside (:o ctx)) i)) nil
              ;; law 59: an item that is not hers is refused in the same
              ;; words as one that is not there
              (nil? it) :names-what-is-not-there
              (= :row (:kind it)) :stands-on-a-row
              (not (stands-in? ctx i)) :names-what-does-not-stand
              ;; law 59, "the voices it counts": a voice of another is named
              ;; only when it agrees to this act, when the caller says what
              ;; the act is (`:content`)
              (and (= :voice (:kind it)) (not (covers? ctx (:holder it) who))
                   (contains? act :content)
                   (not (and (map? (:holds it)) (contains? (:holds it) :names)
                             (= (:content act) (:names (:holds it))))))
              :names-what-is-not-there
              ;; what everyone holds passes here for any sender, as the
              ;; core's `liveWith`; whether it is hers is `stood`'s (law 24)
              (and (not (#{:ownerstate :voice} (:kind it)))
                   (not (everyone? (:holder it)))
                   (not (covers? ctx (:holder it) who))) :names-what-is-not-there)))
        stands))

(defn- owner?
  "She names a standing ownership of her own (laws 28, 59)."
  [ctx act]
  (boolean (some #(and (= :ownership (:kind %)) (stands-in? ctx (:id %))) (stood ctx act))))

;; ------------------------------------------------------- who may see an item

(defn- may-see-part?
  "A party may see a part now (law 35; the core's `maySee`): she, or
  everyone, holds a standing right that sees the part whole."
  [ctx who pl]
  (boolean (some #(and (or (= who (:holder %)) (everyone? (:holder %)))
                       (#{:ownership :given :lent} (:kind %))
                       (or (= :ownership (:kind %)) (= pl (right-place %)))
                       (stands-in? ctx (:id %))
                       (sees-part? (right-now ctx % pl)))
                 (vals (:idx ctx)))))

(defn- person-place
  "The person a place of a person's record names (`[:person p]`), or nil.
  Missing shape: no page of B writes this place; this is its assumed form."
  [pl]
  (when (and (vector? pl) (= 2 (count pl)) (= :person (first pl))) (second pl)))

(defn sees-item?
  "Who may see an item (laws 28, 35, 36; K175, K267): an owner sees all; a
  holder her own (what everyone holds, everyone); a permission, the same
  four that may end it, its owners apart: its giver while the permission
  she gave it from stands, and a lender above it while her own lend stands
  (law 25); a row or any other item of a part, who may see the part; a
  person's record, that person; a hand, its holder and the owners (law 22).
  Given an act (`{:who :stands}`) instead of a bare party, only the ids it
  names are read (law 59, the core's `namesSee`)."
  ([seen party id] (sees-item? seen party id {}))
  ([seen party id opts]
   (let [ctx (context seen opts)
         it (get (:idx ctx) id)
         act (when (map? party) (act-in party))
         who (if act (:who act) party)
         named? (fn [j] (or (nil? act) (some #{j} (:stands act))))
         mine (when act (set (map :id (stood ctx act))))]
     (boolean
      (and it
           (or (if act
                 (owner? ctx act)
                 (some #(and (= :ownership (:kind %)) (= who (:holder %)) (stands-in? ctx (:id %)))
                       (vals (:idx ctx))))
               (= who (:holder it)) (everyone? (:holder it))
               (if (#{:given :lent :release} (:kind it))
                 (or (and (not (:hangs? it)) (some? (:from it)) (named? (:from it))
                          ;; by the act, what she gave from may be one everyone
                          ;; holds (the core's `namesSee`); as a party, her own
                          (when-let [g (get (:idx ctx) (:from it))]
                            (if act (covers? ctx (:holder g) who) (= who (:holder g))))
                          (stands-in? ctx (:from it)))
                     (some #(and (named? %)
                                 (= who (:holder (get (:idx ctx) %)))
                                 (stands-in? ctx %))
                           (rest (:ids (climb ctx id)))))
                 (let [pl (:place it)]
                   (cond
                     (and (vector? pl) (= :part (first pl)))
                     (if act
                       (some #(and (contains? mine (:id %)) (#{:ownership :given :lent} (:kind %))
                                   (or (= :ownership (:kind %)) (= pl (right-place %)))
                                   (sees-part? (right-now ctx % pl)))
                             (stood ctx act))
                       (may-see-part? ctx who pl))
                     (person-place pl) (= who (person-place pl))
                     :else (not= :hand (:kind it)))))))))))

;; ------------------------------------------------------------------ starting

(defn- part-place? [p] (and (vector? p) (= 2 (count p)) (= :part (first p)) (some? (second p))))

(defn- passes-on?
  "The start hands a right to someone other than her own borrower: to a
  person, to everyone, or to an agent that is not hers (law 24). Only a
  person has an agent of her own, as the base's record says (law 60): a
  borrower that lends to an agent passes a right on, whoever is at its
  root."
  [{:keys [ctx sender holder]}]
  (or (not (borrower? holder))
      ;; law 24 names one's own agent or run; a stored reaction is not
      (reaction? holder)
      (not (and (person? sender) ((:own-agent? (:o ctx)) sender holder)))))

(defn- hand-lend?
  "(C2) The lend of a hand (laws 22, 24, 60): a lend, from a hand, of the
  hand's piece and no right. It carries no right to give, so it goes only to
  one's own agent (`passes-on?`), under law 44's maximum."
  [f]
  (and (= :lent (:kind f)) (= :hand (:kind (:src f)))
       (not (right-form? (:holds (:start f))))
       (= (when (map? (:holds (:start f))) (:piece (:holds (:start f))))
          (when (map? (:holds (:src f))) (:piece (:holds (:src f)))))))

(def ^:private start-rules
  "What a start must meet, in order; the first it fails is its answer."
  [[:not-an-item          (fn [f] (map? (:start f)))]
   [:only-in-an-owner-act (fn [f] (not= :ownership (:kind f)))]
   [:not-a-permission     (fn [f] (contains? #{:given :lent :release} (:kind f)))]
   ;; law 26: an id is used once; giving again is a new id
   [:id-used              (fn [f] (let [i (:id (:start f))]
                                    (and (some? i) (not (contains? (:idx (:ctx f)) i)))))]
   [:sender-cannot-act    (fn [f] (actor? (:sender f)))]
   ;; law 59: what she names she holds, and it stands
   [:names-why            (fn [f] (nil? (names-why (:ctx f) (:act f))))]
   ;; law 23: `:system` holds nothing
   [:cannot-hold          (fn [f] (holder? (:holder f)))]
   ;; law 24 (D6): everyone holds a give and nothing else; nothing is lent
   ;; to it, and a release is to a stored reaction
   [:everyone-holds-only-a-give (fn [f] (or (not (everyone? (:holder f))) (= :given (:kind f))))]
   ;; law 26: it keeps the name of who gave it
   [:given-by-not-sender  (fn [f] (= (:given-by (:start f)) (:sender f)))]
   ;; law 24: nobody raises her own standing. A give to herself would; a lend
   ;; to herself hangs and is capped by what she holds (law 25), so it does not
   [:to-herself           (fn [f] (or (not= :given (:kind f)) (not= (:holder f) (:sender f))))]
   [:no-source            (fn [f] (some? (:src f)))]
   ;; law 59: the right she uses is among what the act names
   [:source-not-named     (fn [f] (some #(= (:id (:src f)) (:id %)) (stood (:ctx f) (:act f))))]
   [:source-not-passed-on (fn [f] (or (contains? #{:given :lent :ownership} (:kind (:src f)))
                                      (hand-lend? f)))]
   ;; law 24: a permission comes only from someone who holds it
   [:source-not-hers      (fn [f] (covers? (:ctx f) (:holder (:src f)) (:sender f)))]
   [:source-does-not-stand (fn [f] (stands-in? (:ctx f) (:id (:src f))))]
   ;; law 24 (D6): giving to everyone is apart from the right to give; until
   ;; a permission can carry it, only an owner gives to everyone, from her
   ;; own ownership
   [:only-an-owner-gives-to-everyone
    (fn [f] (or (not (everyone? (:holder f)))
                (and (= :ownership (:kind (:src f))) (= (:sender f) (:holder (:src f))))))]
   ;; law 25 (D6): nothing is lent from what everyone holds (its borrowers
   ;; would share one root)
   [:lent-from-what-everyone-holds
    (fn [f] (or (= :given (:kind f)) (not (everyone? (:holder (:src f))))))]
   ;; law 29: rights are per part; an ownership reaches every part. The
   ;; right passed is on the part the act sits in, and so is its source's.
   ;; (C2) the lend of a hand sits where its source sits
   [:not-on-its-part      (fn [f] (let [pl (:place (:start f))]
                                    (if (hand-lend? f)
                                      (= pl (:place (:src f)))
                                      (and (part-place? pl)
                                           (= pl (right-place (:start f)))
                                           (or (= :ownership (:kind (:src f)))
                                               (= pl (right-place (:src f))))))))]
   ;; laws 24, 25
   [:wider-than-its-source (fn [f] (within? (:new f) (:has f)))]
   ;; laws 25, 26: what is lent hangs, a give does not
   [:hangs-not-its-kind   (fn [f] (= (boolean (:hangs? (:start f))) (not= :given (:kind f))))]
   ;; law 25: what is passed on from a borrow is lent from it
   [:passed-on-from-a-borrow (fn [f] (or (not= :given (:kind f)) (not (:hangs? (:src f)))))]
   ;; law 25: agents, runs and stored reactions only borrow
   [:borrower-only-borrows (fn [f] (or (not= :given (:kind f)) (not (borrower? (:holder f)))))]
   ;; law 45: a release is lent from a person's see, to a stored reaction
   [:release-not-to-a-reaction (fn [f] (or (not= :release (:kind f)) (reaction? (:holder f))))]
   [:release-not-from-a-person (fn [f] (or (not= :release (:kind f)) (person? (:sender f))))]
   [:release-without-see  (fn [f] (or (not= :release (:kind f)) (:see (:new f))))]
   ;; law 44
   [:chain-too-long       (fn [f] (or (= :given (:kind f))
                                      (let [n (chain-length-in (:ctx f) (:id (:src f)))]
                                        (and (some? n) (<= (inc n) (chain-in-force (:o (:ctx f))))))))]
   ;; law 24: passing a right to another needs the right to give it, whatever
   ;; is passed, an empty right too
   [:no-right-to-give     (fn [f] (or (not (passes-on? f))
                                      (and (seq (:give (:has f))) (gives-each? (:new f) (:has f)))))]])

(defn may-start
  "Whether the act may start the permission `start` (laws 24, 25, 44, 45,
  59). `act` is `{:who <sender> :stands [<ids it names>]}`; her standing is
  read from those ids only, and a bare party is an act that names nothing.
  Gives `{:answer :yes}`, `{:answer :no :why <word>}`, or
  `{:answer :needs-owners-voices}` when one owner may not give from her
  ownership by the inputs."
  ([seen act start] (may-start seen act start {}))
  ([seen act start opts]
   (let [ctx (context seen opts)
         act (act-in act)
         sender (:who act)
         src (when (map? start) (get (:idx ctx) (:from start)))
         f {:ctx ctx :act act :sender sender :start start :src src
            :kind (when (map? start) (:kind start))
            :holder (when (map? start) (:holder start))
            :new (when (map? start) (rights start))
            ;; what the source gives now: narrowed, and capped by what is
            ;; above it (laws 25, 26)
            :has (when src (right-now ctx src (:place start)))}]
     (if-let [why (some (fn [[why ok?]] (when-not (ok? f) why)) start-rules)]
       {:answer :no :why (if (= :names-why why) (names-why ctx act) why)}
       (if (and (passes-on? f) (= :ownership (:kind src))
                (not (get-in ctx [:o :one-owner-may :give])))
         {:answer :needs-owners-voices}
         {:answer :yes})))))

;; ------------------------------------------------------------------- ending

(defn- lender-above?
  "She names an item above `id` in its chain that she holds (laws 25, 59)."
  [ctx act id]
  (let [mine (set (map :id (stood ctx act)))]
    (boolean (some mine (rest (:ids (climb ctx id)))))))

(def ^:private end-grounds
  "Who may end a permission that is not an ownership, besides one owner
  (law 28). Plain equality: a permission held by everyone does not make
  everyone its holder, giver or lender."
  [[:holder       (fn [_ act it] (= (:who act) (:holder it)))]
   ;; law 59: she names the id she gave it from, which she holds and stands
   [:giver        (fn [ctx act it] (and (some #(= (:from it) (:id %)) (stood ctx act))
                                        (stands-in? ctx (:from it))))]
   [:lender-above (fn [ctx act it] (lender-above? ctx act (:id it)))]])

(defn may-end
  "Whether the act (`{:who :stands}`, as for `may-start`) may end the
  permission at `id` (laws 25, 27, 28, 59). Gives
  `{:answer :yes :as <ground>}`, `{:answer :no :why <word>}`, or
  `{:answer :needs-owners-voices}`. An ownership is ended only inside an
  owner act, which is judged elsewhere: here it is `:only-by-an-owner-act`."
  ([seen act id] (may-end seen act id {}))
  ([seen act id opts]
   (let [ctx (context seen opts)
         act (act-in act)
         sender (:who act)
         it (get (:idx ctx) id)]
     (cond
       (not (actor? sender)) {:answer :no :why :sender-cannot-act}
       (names-why ctx act) {:answer :no :why (names-why ctx act)}
       (nil? it) {:answer :no :why :not-started}
       (ended-in? ctx id) {:answer :no :why :already-ended}
       (= :ownership (:kind it)) {:answer :no :why :only-by-an-owner-act}
       (not (#{:given :lent :release} (:kind it))) {:answer :no :why :not-a-permission}
       :else
       (if-let [as (some (fn [[as ok?]] (when (ok? ctx act it) as)) end-grounds)]
         {:answer :yes :as as}
         (cond
           (not (owner? ctx act)) {:answer :no :why :not-hers-to-end}
           (get-in ctx [:o :one-owner-may :end-ordinary]) {:answer :yes :as :owner}
           :else {:answer :needs-owners-voices}))))))

;; -------------------------------------------------------- the two-id form

(defn from-two-ids
  "The form in memory, from a permission that keeps two ids: the one it was
  given from and the one it is lent from, absent for a give (`shapes.md` 9,
  form B). Which form is stored is open."
  [item]
  (let [lent-from (:lent-from item)]
    (-> item
        (dissoc :lent-from :given-from)
        (assoc :from (if (some? lent-from) lent-from (:given-from item))
               :hangs? (some? lent-from)))))

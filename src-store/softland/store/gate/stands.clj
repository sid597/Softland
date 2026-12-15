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
   ;; whether a holder covers a party: everyone as a holder (`:anyone`,
   ;; `:anyone-signed-in`) is in a ruling of 26 to 28 November, in no law
   :covered-by?   =
   ;; whether an agent or a run is the person's own: law 60 reads it from
   ;; the base's "agent n is person p", which the caller gives; with none
   ;; given, none is hers
   :own-agent?    (constantly false)})

(defn- inputs
  [opts]
  (let [opts (if (map? opts) opts {})
        pick (fn [k ok?] (let [v (get opts k)] (if (ok? v) v (get defaults k))))]
    {:max-chain     (get opts :max-chain (:max-chain defaults))
     :chain-ceiling (pick :chain-ceiling nat-int?)
     :one-owner-may (merge (:one-owner-may defaults)
                           (when (map? (:one-owner-may opts)) (:one-owner-may opts)))
     :covered-by?   (pick :covered-by? ifn?)
     :own-agent?    (pick :own-agent? ifn?)}))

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

(defn- holder? [p] (or (actor? p) (everyone? p)))

;; ------------------------------------------------------------------ rights

(def ^:private all-rights
  "What an ownership holds on every part of its lane (law 28)."
  {:see true :write true :give #{:see :write :give}})

(defn- rights
  [it]
  (if (= :ownership (:kind it))
    all-rights
    (let [h (if (map? (:holds it)) (:holds it) {})
          g (:give h)]
      {:see   (true? (:see h))
       :write (true? (:write h))
       :give  (if (coll? g) (set (filter #{:see :write :give} g)) #{})})))

(defn- within?
  "`r` is no wider than `s` (laws 24, 25)."
  [r s]
  (and (or (not (:see r)) (:see s))
       (or (not (:write r)) (:write s))
       (set/subset? (:give r) (:give s))))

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
    {:idx (reduce (fn [m it] (let [i (:id it)]
                               (if (or (nil? i) (contains? m i)) m (assoc m i it))))
                  {} started)
     :ended (if (coll? ended) (set ended) #{})
     :o (inputs opts)}))

(defn- act-in
  "The act as a verdict reads it (law 59): its sender and the ids it names
  as standing on. A bare party is an act that names nothing."
  [x]
  (if (map? x)
    {:who (:who x) :stands (if (coll? (:stands x)) (vec (:stands x)) [])}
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
                             (and (#{:given :lent} (:kind it)) (= [:part part] (:place it))))
                   :when (holds-it? ctx party it)]
               (rights it))))))

(defn released?
  "A party holds a standing release from a part (law 45)."
  ([seen party part] (released? seen party part {}))
  ([seen party part opts]
   (let [ctx (context seen opts)]
     (boolean (some #(and (= :release (:kind %)) (= [:part part] (:place %))
                          (holds-it? ctx party %))
                    (vals (:idx ctx)))))))

(defn- stood
  "The items the act names that its sender holds (law 59): her standing,
  read from those ids and nowhere else."
  [ctx {:keys [who stands]}]
  (keep #(let [it (get (:idx ctx) %)]
           (when (and it (covers? ctx (:holder it) who)) it))
        stands))

(defn- names-why
  "Why the ids an act names cannot be stood on, or nil (law 59): each is
  started and stands up its chain, none is a row, and each right among them
  is hers."
  [ctx {:keys [who stands]}]
  (some (fn [i]
          (let [it (get (:idx ctx) i)]
            (cond
              (nil? it) :names-what-is-not-started
              (= :row (:kind it)) :stands-on-a-row
              (not (stands-in? ctx i)) :names-what-does-not-stand
              (and (#{:ownership :given :lent} (:kind it))
                   (not (covers? ctx (:holder it) who))) :names-what-she-does-not-hold)))
        stands))

(defn- owner?
  "She names a standing ownership of her own (laws 28, 59)."
  [ctx act]
  (boolean (some #(and (= :ownership (:kind %)) (stands-in? ctx (:id %))) (stood ctx act))))

;; ------------------------------------------------------------------ starting

(defn- part-place? [p] (and (vector? p) (= 2 (count p)) (= :part (first p)) (some? (second p))))

(defn- passes-on?
  "The start hands a right to someone other than her own borrower: to a
  person, to everyone, or to an agent that is not hers (law 24). Whose
  agent it is asks the sender, or for a borrower the person at its root."
  [{:keys [ctx sender holder src]}]
  (or (not (borrower? holder))
      ;; law 24 names one's own agent or run; a stored reaction is not
      (reaction? holder)
      (let [person (if (person? sender) sender (root-in ctx (:id src)))]
        (not (and (some? person) ((:own-agent? (:o ctx)) person holder))))))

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
   ;; law 26: it keeps the name of who gave it
   [:given-by-not-sender  (fn [f] (= (:given-by (:start f)) (:sender f)))]
   ;; law 24: nobody raises her own standing. A give to herself would; a lend
   ;; to herself hangs and is capped by what she holds (law 25), so it does not
   [:to-herself           (fn [f] (or (not= :given (:kind f)) (not= (:holder f) (:sender f))))]
   [:no-source            (fn [f] (some? (:src f)))]
   ;; law 59: the right she uses is among what the act names
   [:source-not-named     (fn [f] (some #(= (:id (:src f)) (:id %)) (stood (:ctx f) (:act f))))]
   [:source-not-passed-on (fn [f] (contains? #{:given :lent :ownership} (:kind (:src f))))]
   ;; law 24: a permission comes only from someone who holds it
   [:source-not-hers      (fn [f] (covers? (:ctx f) (:holder (:src f)) (:sender f)))]
   [:source-does-not-stand (fn [f] (stands-in? (:ctx f) (:id (:src f))))]
   ;; law 29: rights are per part; an ownership reaches every part
   [:not-on-its-part      (fn [f] (let [pl (:place (:start f))]
                                    (and (part-place? pl)
                                         (or (= :ownership (:kind (:src f)))
                                             (= pl (:place (:src f)))))))]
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
            :has (some-> src rights)}]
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

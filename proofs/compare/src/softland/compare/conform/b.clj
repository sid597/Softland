(ns softland.compare.conform.b
  "Build B (`path2/stands`) against the machine: does this id stand, how long
  is its chain, who is at its root, may this sender start this give, lend or
  release, may this sender end this id.

  The machine's side of each question (`proofs/Conform/Ask.lean`): `stands`,
  `chainLength`, `rootHolder`; for a start, `Live`, the line of `Backed` that
  she holds what she stands on, `placed` and `startBacked`; for an end, the
  same with `endBacked`. The sign-in, the signature and the cause are other
  builds', and are not asked.

  B's inputs, set to `Table.v3`: `:chain-ceiling` is the table's `maxChain`
  (8); `:max-chain` is the policy's `maxLends`; `:one-owner-may` is
  `{:give true :end-ordinary true}` (`ownerGive` is one owner; a given or lent
  right is ended by one owner). `:covered-by?` and `:own-agent?` have no field
  in the machine and keep their defaults (equality; always her own), which is
  what the machine does: it keeps no record of whose an agent is. Edition 4's
  everyone (`all`, D6) is B's `:anyone` (`b-holder`).

  The machine's right has one bit for the right to give; B's `:give` is a set.
  A right with that bit is `#{:see :write :give}` here, one without it `#{}`."
  (:require [softland.compare.conform.engine :as engine]
            [softland.compare.conform.gen :as g]
            [softland.compare.conform.text :as t]
            [softland.store.gate.stands :as stands]))

;; ------------------------------------------------------------- B's forms

(defn b-place [pl] (if (= :fixed pl) :fixed-path pl))

(defn b-holder
  "Harness round 3, B round 1 (D6, law 24): the machine's everyone (`all`,
  `:everyone`) is B's `:anyone` (`act/everyone`)."
  [h] (if (= :everyone h) :anyone h))

(defn act-content
  "What an act says, as the machine's `contentOf` holds it (C16): its place,
  its starts, its ends. Two acts that say the same have one digest; here the
  value itself stands for the digest. Not exact: the machine names an id made
  from the act's own id by its index alone (`Start.inAct`); here it is kept."
  [a]
  (let [as-written (fn [p] (let [[pk b] p [bk r] (when (vector? b) b)]
                             (if (and (= :body pk) (= :right bk)) [:body [:right (dissoc r :exact-content)]] p)))]
    {:place (:place a)
     :starts (mapv #(-> (select-keys % [:id :kind :holder :payload :slot :src :hangs :replaces])
                        (update :payload as-written) (update :holder b-holder))
                   (:starts a))
     :ends (vec (:ends a))}))

(defn with-exact
  "Harness round 5: a right on one exact act, written `<part>@<k>`, carries
  that act's content (`:exact-content`), as the machine's reader puts in act
  k's digest (`exactOfActs`): in the first state's items and the acts'
  starts, from the acts as written."
  [c]
  (let [acts (:acts c)
        f (fn [it]
            (let [[pk b] (:payload it) [bk r] (when (vector? b) b)]
              (if-let [a (and (= :body pk) (= :right bk) (number? (:exact r))
                              (some #(when (= (:exact r) (:n %)) %) acts))]
                (assoc it :payload [:body [:right (assoc r :exact-content (act-content a))]])
                it)))]
    (-> c
        (update :items #(mapv f %))
        (update :acts (fn [as] (mapv #(update % :starts (fn [sts] (mapv f sts))) as))))))

(defn b-holds
  "B's `:holds` (fc587a88): a right's `:part` and, on one exact act, `:exact`
  (the act's content; a digest no act of the case has is a value no act's
  content equals); a voice's `{:names c}`."
  [it]
  (let [[pk pv] (:payload it)]
    (cond
      (and (= :body pk) (= :right (first pv)))
      (let [r (second pv)]
        (cond-> {:part (:part r) :see (:see r) :write (:write r) :give (if (:give r) #{:see :write :give} #{})}
          (:exact-content r) (assoc :exact (:exact-content r))
          (and (nil? (:exact-content r)) (or (:exact r) (:digest r))) (assoc :exact [:no-act (or (:digest r) (:exact r))])))
      (= :names pk) {:names pv})))

(defn b-item [items it]
  (cond-> {:id (:id it) :kind (:kind it) :holder (b-holder (:holder it)) :place (b-place (:place it))
           :from (:src it) :hangs? (:hangs it)
           :given-by (some-> (g/by-id items (:src it)) :holder)}
    (b-holds it) (assoc :holds (b-holds it))))

(declare seen-of)

(defn seen [c0]
  (let [c (if (:acts c0) (with-exact c0) c0)]
    (seen-of c)))

(defn seen-of [c]
  {:started (mapv #(b-item (:items c) %) (:items c)) :ended (set (:ended c))})

(declare own-agent?)

(defn opts [c]
  {:max-chain (:maxlends (first (:policies c))) :chain-ceiling 8
   :one-owner-may {:give true :end-ordinary true}
   :own-agent? (own-agent? (first (:policies c)))})

(defn own-agent?
  "Law 60: the base's record of whose agent an agent is, the policy's
  `agents=`. The machine's lend arm takes any claim on the agent
  (`si.agents.contains`, K313), not only the first."
  [pol]
  (fn [person agent]
    (boolean (some (fn [[n p]] (and (= n (t/agent-key agent)) (= person (t/person p)))) (:agents pol)))))

(defn opts-for
  "B's inputs for one act: the case's, and law 55's draft standing (`:outside`,
  the machine's `outsideOf`): the ids of the base the sender stands on in a
  draft it made."
  [c a]
  (assoc (opts c) :outside (g/draft-standing (first (:policies c)) (:items c) (:who a))))

(defn b-start [act st]
  (cond-> {:id (:id st) :kind (:kind st) :holder (b-holder (:holder st)) :place (b-place (:place act))
           :from (:src st) :hangs? (:hangs st) :given-by (:who act)}
    (= :right (first (second (:payload st))))
    (assoc :holds (b-holds st))))

(defn act-of [c n] (some #(when (= n (:n %)) %) (:acts c)))

(defn answers [c _lean]
  (let [s (seen c) o (opts c)]
    (into {}
          (for [[tag q & args] (:questions c)]
            [tag
             (case q
               "stands" {:answer (str (stands/stands? s (parse-long (first args)) o))}
               "chain" {:answer (str (or (stands/chain-length s (parse-long (first args)) o) "-"))}
               "root" {:answer (or (some-> (stands/root-person s (parse-long (first args)) o) t/party-text) "-")}
               "start" (let [a (act-of c (parse-long (first args)))
                             r (stands/may-start s {:who (:who a) :stands (:stands a)} (b-start a (first (:starts a))) (opts-for c a))]
                         {:answer (if (= :yes (:answer r)) "yes" "no") :why (or (:why r) (:answer r))})
               "end" (let [a (act-of c (parse-long (first args)))
                           r (stands/may-end s {:who (:who a) :stands (:stands a)} (first (:ends a)) (opts-for c a))]
                       {:answer (if (= :yes (:answer r)) "yes" "no") :why (or (:why r) (:as r))}))]))))

(defn- hers
  "The rights of `who` that stand: ownerships, gives and lends she holds."
  [items ended who]
  (filter #(and (#{:ownership :given :lent} (:kind %)) (= who (:holder %)) (g/standing? items ended (:id %)))
          items))

(defn- features
  "What a start or an end rests on, kept by the kind of a difference so that a
  smaller case keeps the same cause: whether the act stands on its source, or
  on her ownership when she has one; whether it stands on a right she does not
  hold; and, for a start, the holder's kind."
  [d]
  (let [c (:case d) a (act-of c (parse-long (second (:q d))))
        foreign (boolean (some (fn [i] (when-let [it (g/by-id (:items c) i)]
                                         (and (#{:ownership :given :lent} (:kind it)) (not= (:who a) (:holder it)))))
                               (:stands a)))]
    (case (first (:q d))
      "start" (let [st (first (:starts a))
                    r (second (second (:payload st)))]
                [(:kind st) (boolean (some #{(:src st)} (:stands a))) foreign
                 (keyword (or (re-find #"^[a-z]+" (name (:holder st))) "?"))
                 (if (or (:see r) (:write r) (:give r)) :some-right :no-right)])
      "end" (let [own (first (filter #(= :ownership (:kind %)) (hers (:items c) (:ended c) (:who a))))]
              ;; edition 2 (law 59): whether it names each id that what it ends was given or lent from
              [(if own (boolean (some #{(:id own)} (:stands a))) :not-an-owner) foreign
               (every? (fn [e] (let [src (:src (g/by-id (:items c) e))]
                                 (or (nil? src) (boolean (some #{src} (:stands a))))))
                       (:ends a))]))))

(defn kind [d]
  (case (first (:q d))
    ("start" "end") (into [(first (:q d)) (:lean d) (:build d) (:why d)] (features d))
    [(first (:q d)) (:lean d) (:build d)]))

;; ------------------------------------------------------------- the cases

(def parts [5 6])

(defn- permission-ids [items]
  (map :id (filter #(#{:given :lent :release :ownership} (:kind %)) items)))

(defn one-case [r i]
  (let [persons (vec (take (g/between r 2 3) (g/shuffle-with r [1 2 3 4])))
        others (vec (take (- 4 (count persons)) (g/shuffle-with r [:agent.9 :reaction.7 :agent.10])))
        st (g/lane-state r {:w {:given 5 :lent 5 :release 2 :row 1 :owners 1}
                            :n (g/between r 6 12) :parts parts :persons persons
                            :others (take (g/between r 0 (count others)) others) :time? false})
        st (g/end-some r st 0.25)
        items (:items st)
        parties (vec (concat (map t/person persons) others))
        ids (vec (permission-ids items))
        sender (g/pick r parties)
        src (if (g/chance r 0.92)
              (g/pick r (filter #(#{:given :lent :release :ownership :row} (:kind %)) items))
              {:id 777 :kind :given})
        part (or (some-> src :payload second second :part) (g/pick r parts))
        rt (or (g/right-of src part) {:part part :see true :write true :give true})
        k (g/weighted r {:given 4 :lent 4 :release 2})
        start (g/item {:id (if (g/chance r 0.92) 600 (g/pick r (map :id items))) :kind k
                       :holder (if (= :release k) (g/pick r (conj parties :reaction.7)) (g/pick r (conj parties :system)))
                       :payload [:body [:right (if (g/chance r 0.8) (g/narrower r rt) (g/wider r rt))]]
                       :src (:id src) :hangs (if (g/chance r 0.9) (not= :given k) (= :given k))})
        start-act {:n 1 :id [:picked sender 600] :who sender :way 7 :place [:part part]
                   :stamp t/stamp0 :stands (cond (g/chance r 0.85) [(:id src)]
                                                 (g/chance r 0.5) []
                                                 (g/chance r 0.6) (vec (distinct (remove nil? [(:id src) (:id (g/pick r (hers items (:ended st) sender)))])))
                                                 :else (vec (distinct (remove nil? [(:id src) (:id (g/pick r (filter #(g/standing? items (:ended st) (:id %)) items)))]))))
                   :ends [] :cause nil :starts [start]}
        end-id (g/pick r ids)
        ender (g/pick r parties)
        own (first (filter #(= :ownership (:kind %)) (hers items (:ended st) ender)))
        end-act {:n 2 :id [:picked ender 601] :who ender :way 7
                 :place (:place (g/by-id items end-id))
                 :stamp t/stamp0
                 :stands (vec (distinct (concat (when (and own (g/chance r 0.85)) [(:id own)])
                                                (when (g/chance r 0.1) (keep :id [(g/pick r (hers items (:ended st) ender))]))
                                                (when (g/chance r 0.05) (keep :id [(g/pick r (filter #(g/standing? items (:ended st) (:id %)) items))])))))
                 :ends [end-id] :cause nil :starts []}
        asked (take 4 (g/shuffle-with r ids))]
    {:name (str "b" i) :items items :ended (:ended st) :reached [] :policies [(g/policy r)]
     :acts [start-act end-act] :record []
     :questions (vec (concat (mapcat (fn [id] [[(str "s" id) "stands" (str id)]
                                               [(str "c" id) "chain" (str id)]
                                               [(str "r" id) "root" (str id)]])
                                     asked)
                             [["start" "start" "1"] ["end" "end" "2"]]))}))

(defn cases [seed n]
  (let [r (g/rng seed)] (mapv #(one-case r %) (range n))))

;; ----------------------------------------------------------- smaller cases

(defn smaller
  "Cases one step smaller than `c`, the question `tag` kept, the state as
  sound as it was (`engine/sound-smaller`), and the act that is asked about
  kept whole."
  [c tag]
  (let [c (engine/keep-question c tag)
        q (some #(when (= tag (first %)) %) (:questions c))
        acts (case (second q) "start" [1] "end" [2] [])
        c (update c :acts (fn [as] (filterv #(some #{(:n %)} acts) as)))]
    (engine/sound-smaller c g/pol0)))

(def causes
  "What a difference of B's rests on, the first that fits, as the harness reads
  the smallest cases."
  [[:self-lend "a lend to its own sender: B refuses it (`:to-herself`), the machine takes it (it forbids a give to herself, not a lend)"]
   [:lend-to-system "a lend to `:system`: B refuses it (`:cannot-hold`, law 23), the machine takes it"]
   [:foreign-cite "the act stands on a right that its sender does not hold: the machine refuses it (MACHINE.md section 5, she holds each right she stands on); B does not read what an act stands on"]
   [:uncited-source "the source of the give, lend or release is not among what the act stands on: the machine reads her standing only from what the act stands on, B from the source the started item names"]
   [:uncited-ownership "an owner ends a permission without standing on her ownership: B lets her end it as an owner (law 28), the machine does not know her as one"]
   [:release-to-agent "a release to an agent: B takes it, the machine refuses it (a release is a person's, to a stored reaction: law 45 and the mend's late change)"]
   [:empty-right "a lend or a give of an empty right to another person, by one who may not give: B takes it (nothing passes), the machine refuses it (passing to a person needs the right to give, law 24)"]
   [:unnamed-source "edition 2, law 59: a giver or a lender above ends a permission only by naming (standing on) the id she gave or lent it from; B lets her end it without"]
   [:lend-not-hers "edition 2, laws 24 and 60: a lend to an agent the base does not say is the lender's, or to a stored reaction, needs the right to give; B takes it with her right alone"]
   [:other "fits none of the causes above"]])

(defn cause [d]
  (let [[q _lean _build why & f] (kind d)]
    (case q
      "start" (let [[sk cited? foreign? holder right] f]
                (cond (= :to-herself why) :self-lend
                      (and (= :cannot-hold why) (= :system holder)) :lend-to-system
                      foreign? :foreign-cite
                      (not cited?) :uncited-source
                      (and (= :release sk) (= :agent holder)) :release-to-agent
                      (= :no-right right) :empty-right
                      (and (= :lent sk) (#{:agent :reaction} holder)) :lend-not-hers
                      :else :other))
      "end" (let [[own-cited? foreign? named?] f]
              (cond foreign? :foreign-cite
                    (and (= :owner why) (false? own-cited?)) :uncited-ownership
                    (and (#{:giver :lender-above} why) (false? named?)) :unnamed-source
                    :else :other))
      :other)))

(def side {:cases cases :answers answers :kind kind :smaller smaller :cause cause :causes causes})

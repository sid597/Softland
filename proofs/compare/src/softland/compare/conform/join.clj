(ns softland.compare.conform.join
  "Level 2: one step put together from the builds, beside the machine's `run`.

  This join is the harness's own, not brief H's. For each act:

  1. D's `arrive`: the record of ids, the act's own form and cause, Live,
     where it sits and what it puts in a slot, each place's clock. D's
     `:stands?` is B's `stands?`, its `:released?` B's `released?`, its
     `:kinds` the `sits` and `naming` of F's table, and the function of every
     rules edition is the rest of this step.
  2. The sender's standing, by F's table: for each kind an act starts, its
     `:started-by`, and for each id it ends, the `:ended-by` of that id's
     kind, say whose rule applies. A give, a lend or a release is B's
     `may-start`; a row is B's `holds` (write on the part); the end of a
     permission is B's `may-end`; the owner act, the close, a voice, a
     challenge, an \"I am here\", the taking back of a voice, a key, the end of
     a hold or a vault entry, and a change of the base's policy by T are C's
     `judge`; a start that one owner makes (a rule, a limit, a setting) asks
     C whether the sender has a seat in the current owner state; an end of a
     kind that the table lets nobody end is refused.
  3. F's `refuser`, given what the builds give: C for a closed lane and for a
     removal by silence, B for whether she may see the part and for the root
     person, D's slots for the latest limit and rules, F's own `count-for`
     over the acts this step has taken, and the base's policy at D's judging
     point.

  Where no build wrote the rule that a kind of act needs, the act is \"not
  built\": an upload, the making of a lane, a vault entry, a change of the
  policy by its hand, the end of a hand or of a right to make lanes. Such an
  act is counted and not compared, and so that the acts after it can still be
  compared, the line takes it exactly when the machine took it. A rule that a
  build did write still applies first: D refuses the making of a lane before
  the step reaches its standing, because the lane's first owner state names
  no state it replaces, and that refusal is compared as D's.

  No build checks a sign-in (law 31) or a key signature (law 32): both are
  brief A's. The step reads a sender's key against the keys of the base's
  policy, as the act's `:signed?` that C takes as given, and asks nothing of
  her sign-in way: an act through a way that the base does not hold is a
  difference of its own kind."
  (:require [clojure.string :as str]
            [softland.compare.conform.b :as b]
            [softland.compare.conform.c :as c]
            [softland.compare.conform.d :as d]
            [softland.compare.conform.f :as f]
            [softland.compare.conform.gen :as g]
            [softland.compare.conform.text :as t]
            [softland.store.gate.allowed :as allowed]
            [softland.store.gate.editions :as editions]
            [softland.store.gate.kinds :as kinds]
            [softland.store.gate.live :as live]
            [softland.store.gate.silence :as silence]
            [softland.store.gate.stands :as stands]
            [softland.store.gate.voices :as voices]))

;; ------------------------------------------------- the line, in every form

(defn h-place [pl]
  (cond (= :fixed-path pl) :fixed
        (= :the-policy pl) :policy
        (and (vector? pl) (= :record (first pl))) [:rec (second pl)]
        :else pl))

(defn part-of [pl] (when (and (vector? pl) (= :part (first pl))) (second pl)))

(defn case-of
  "The builds' line as the case's data, for B's, C's and F's forms."
  [line policies]
  {:items (mapv (fn [it] {:id (:id it) :kind (:kind it) :holder (:holder it) :payload (:holds it)
                          :slot (:slot it) :src (:src it) :hangs (:hangs it) :replaces (:replaces it)
                          :place (h-place (:place it)) :stamp (:judged-at it)})
                (:started line))
   :ended (vec (:ended line))
   :reached (mapv (fn [[pl st]] [(h-place pl) st]) (:reached line))
   :policies policies})

(defn policy-at [policies point]
  (nth policies (min (or (:base point) 0) (dec (count policies)))))

(def d-kinds
  "Each kind's `sits` and `naming`, from F's table, for D."
  (delay
    (into {}
          (for [[hk fk] (map (fn [k] [k (f/fk k)])
                             [:row :given :lent :hold :rule :limit :setting :ownership :ownerstate :lane :voice
                              :challenge :here :globalrule :key :signinway :cap :vault :release :hand :lendmax
                              :lanesby :maker :narrowing])
                :let [e (get kinds/table fk)]]
            [hk {:sits (:sits e) :naming (:naming e)}]))))

;; ------------------------------------------------------------- standing

(defn- signed? [policy a]
  (boolean (and (:key a) (t/person? (:who a))
                (some #(= [(t/party-n (:who a)) (:key a)] %) (:keys policy)))))

(defn- c-word
  "C's word of refusal, in the machine's words."
  [w]
  (case w
    (:does-nothing :not-one-owner-state :not-on-the-fixed-path :unlawful-owner-state :not-signed-in
     :holds-no-key) :code
    (:id-used :not-live :not-the-current-owner-state-of-an-owner-act) :live
    (:closed :timer-changes-after-close) :close
    :backed))

(defn- c-judge [cs a policy]
  (let [o (merge voices/defaults (c/opts (assoc cs :policies [policy])))
        j (c/judged cs)
        ca (assoc (c/c-act a (:items cs)) :signed? (signed? policy a))
        ca (update ca :starts (fn [sts] (mapv (fn [st] (if (= :voice (:kind st)) (assoc-in st [:holds :signed?] (:signed? ca)) st)) sts)))
        v (voices/judge o j ca)
        ;; K225: one order of checks, the machine's. The machine asks Backed and
        ;; the code before the close (`judge`, then `refuser`); C asks the close
        ;; first. So C is asked again with the lane open, and a refusal there
        ;; carries its own name ahead of the close.
        close? #{:closed :timer-changes-after-close}
        lanes (set (keep #(when (= :lane (:kind %)) (:id %)) (:items cs)))
        v (if (close? v)
            (let [v2 (voices/judge o (update j :ended #(reduce disj % lanes)) ca)]
              (if (or (= :taken v2) (close? v2)) v v2))
            v)]
    (if (= :taken v)
      :taken
      ;; the owner act names a state that is no longer current: Live's, in the machine
      (if (and (= :not-the-current-owner-state v) (some #(= :ownerstate (:kind %)) (:starts a)))
        [:refused :live]
        [:refused (c-word v)]))))

(def ^:private not-built-starts
  {:upload "an upload: a hold on bytes" :the-making "the making of a lane" :the-door "a vault entry"})

(defn standing
  "The sender's standing, by F's table: `:taken`, `[:refused why]` or
  `[:not-built what]`."
  [line a policies point]
  (let [cs (case-of line policies)
        policy (policy-at policies point)
        items (:items cs)
        seen (b/seen cs)
        ;; laws 55 and 60 as in sentence 3: the draft's standing (`outside`)
        ;; and the base's record of agents, any claim (K313)
        bo {:max-chain (:maxlends policy) :chain-ceiling 8 :one-owner-may {:give true :end-ordinary true}
            :outside (g/draft-standing policy items (:who a)) :own-agent? (b/own-agent? policy)}
        entry (fn [k] (get kinds/table (f/fk k)))
        starters (map #(:started-by (entry (:kind %))) (:starts a))
        ended (keep #(g/by-id items %) (:ends a))
        enders (map #(:ended-by (entry (:kind %))) ended)
        cites-hand? (some #(= :hand (:kind (g/by-id items %))) (:stands a))
        c-act? (or (some #{:owners-by-T :owner-act :herself :her-own-key} starters)
                   (some #(= :challenge (:kind %)) (:starts a))
                   (some #(#{:lane :voice :key :hold :vault :ownership} (:kind %)) ended)
                   (and (some #{:owners-by-T-or-handed} starters) (not cites-hand?)))
        parts (concat
               (for [st (:starts a) :let [sb (:started-by (entry (:kind st)))]]
                 (cond
                   (not-built-starts sb) [:not-built (not-built-starts sb)]
                   (and (= :owners-by-T-or-handed sb) cites-hand?) [:not-built "a change of the policy by its hand"]
                   (#{:give :lend} sb) (let [r (stands/may-start seen {:who (:who a) :stands (:stands a)} (b/b-start a st) bo)]
                                         (if (= :yes (:answer r)) :taken [:refused :backed]))
                   (= :write sb) (if (and (part-of (:place a)) (:write (stands/holds seen (:who a) (part-of (:place a)) bo)))
                                   :taken [:refused :backed])
                   ;; law 28 (F's table: a narrowing is started by one who may
                   ;; end the permission it narrows): B's `may-end` on its source
                   (= :one-who-may-end sb)
                   (let [r (stands/may-end seen {:who (:who a) :stands (:stands a)} (:src st) bo)]
                     (if (= :yes (:answer r)) :taken [:refused :backed]))
                   (and (= :one-owner sb) (not= :challenge (:kind st)))
                   (if (silence/seat-of-person (:holds (voices/current-owner-state (c/judged cs))) (:who a))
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
        parts (map #(if (= :c %) (if c-act? (c-judge cs a policy) [:refused :backed]) %) parts)
        parts (if (and (empty? (:starts a)) (empty? (:ends a))) [:taken] parts)]
    ;; the making of a lane: no build wrote its rule (K231), so it is not built,
    ;; ahead of any refusal a build would give the owner act inside it
    (or (when (some #{:the-making} starters) [:not-built (not-built-starts :the-making)])
        (first (filter #(= :refused (first %)) (filter vector? parts)))
        (first (filter #(= :not-built (first %)) (filter vector? parts)))
        (if c-act? (c-judge cs a policy) :taken))))

;; -------------------------------------------------------- what F is given

(defn- root-of [seen a]
  (if (t/person? (:who a))
    (:who a)
    (or (some (fn [i] (let [it (some #(when (= i (:id %)) %) (:started seen))]
                        (when (and it (= (:who a) (:holder it)) (#{:given :lent :ownership} (:kind it)))
                          (stands/root-person seen i))))
              (:stands a))
        (:who a))))

(defn- latest-of [line kind place]
  (filter #(and (= kind (:kind %)) (= place (:place %)) (live/latest-of-slot? line %)) (:started line)))

(defn f-given [line a policies point taken]
  (let [cs (case-of line policies)
        policy (policy-at policies point)
        seen (b/seen cs)
        dpl (d/d-place (:place a))
        j (c/judged cs)
        o (merge voices/defaults (c/opts (assoc cs :policies [policy])))
        ctx (voices/context o j (c/c-act a (:items cs)))
        rules (keep #(let [[_ [k r]] (:holds %)] (when (= :rule k) r)) (latest-of line :rule dpl))
        stale (filter #(= :stale (first %)) rules)
        root (root-of seen a)
        fa (f/f-act a)
        voice-silent? (fn [st] (boolean (#'voices/voice-for-a-removal? ctx (c/c-content (second (:payload st))))))
        silent-of (into {} (keep (fn [[st fst]] (when (= :voice (:kind st)) [(:names fst) (voice-silent? st)]))
                                 (map vector (:starts a) (:starts fa))))
        ;; law 20 (Q15): an owner act that only switches the silence timer on,
        ;; C's `switches-the-timer-on?` (the machine's `timerOnShape`), for the
        ;; act itself and for the act a voice names
        holds (:holds (voices/current-owner-state j))
        timer-on? (fn [content] (boolean (voices/switches-the-timer-on? holds content)))
        timer-on-of (into {} (keep (fn [[st fst]] (when (= :voice (:kind st))
                                                    [(:names fst) (timer-on? (c/c-content (second (:payload st))))]))
                                   (map vector (:starts a) (:starts fa))))]
    {:open? (not (voices/closed? j))
     :limit (some (fn [it] (let [[_ [k n]] (:holds it)] (when (= :num k) n))) (latest-of line :limit dpl))
     :cap (:cap policy)
     :count (allowed/count-for taken root (:place a))
     :rules (vec (concat (map f/f-rule (remove #(= :stale (first %)) rules)) (map f/f-rule (rest stale))))
     :stale (if (seq stale) (f/f-stale (second (first stale))) :latest)
     :global (mapv f/f-rule (:global policy))
     :rows (fn [] (mapv (fn [it] {:id (:id it) :slot (:slot it) :replaces (:replaces it)})
                        (filter #(and (= :row (:kind %)) (= dpl (:place %))) (:started line))))
     :may-see? (boolean (and (part-of (:place a)) (:see (stands/holds seen (:who a) (part-of (:place a)) {}))))
     :root root
     :rests-on-silence? (boolean (and (some #(= :ownerstate (:kind %)) (:starts a)) (voices/removal-by-silence? ctx)))
     :silent-shape? (fn [named] (get silent-of named false))
     :timer-on? (timer-on? (c/c-act a (:items cs)))
     :timer-on-shape? (fn [named] (get timer-on-of named false))}))

(defn f-inputs [line policies point]
  (let [policy (policy-at policies point)
        items (:started line)]
    (allowed/inputs
     {:table kinds/table :ceilings (assoc allowed/ceilings :facts 16) :stale :latest
      :who-may-make-a-lane (if (:lanesbyright policy) :holders-of-the-right :anyone-signed-in)
      :holds-the-right? (fn [x] (boolean (some #(= [x (t/party-n x)] %) (:makers policy))))
      :lent-the-right? (f/lent-the-right? policy)
      :kind-of (fn [id] (some-> (some #(when (= id (:id %)) %) items) :kind f/fk))})))

;; ------------------------------------------------------------- the step

(defn edition
  "The function of every rules edition: standing, then F's refusers. `out`
  gathers what the step needs to know of the act: its level, its root, and
  whether it was not built. `lean-verdict` is the machine's verdict on the
  act, used only for an act that is not built."
  [policies taken out lean-verdict]
  (fn [line a point]
    (let [s (standing line (:harness a) policies point)]
      (cond
        (and (vector? s) (= :not-built (first s)))
        (do (swap! out assoc :not-built (second s)) lean-verdict)
        (vector? s) s
        :else
        (let [in (f-inputs line policies point)
              fa (f/f-act (:harness a))
              g (f-given line (:harness a) policies point @taken)
              ;; law 20 (F085): level reads the shapes the owner state gives
              lv (allowed/level in g fa)
              r (allowed/refuser in (assoc g :level lv) fa)]
          (swap! out assoc :level lv)
          (if r [:refused (:refused-by r)] :taken))))))

(defn opts [line policies taken out lean-verdict]
  (let [cs (case-of line policies)
        seen (b/seen cs)]
    {:made-by? d/id-ok? :made-from-cause? d/made-from-cause? :reaction? t/reaction? :max-causes 8
     ;; law 55 (K309): the draft's standing in the base at the act's judging
     ;; point, the machine's `draftStanding` (`judge`'s `outside`)
     :outside (fn [line' act point]
                (g/draft-standing (policy-at policies point) (:items (case-of line' policies))
                                  (:who (:harness act))))
     :released? (fn [_ act place]
                  (let [parts (if place (keep identity [(part-of place)]) (distinct (keep #(part-of (:place %)) (:items cs))))]
                    (boolean (some #(stands/released? seen (:sender act) % {}) parts))))
     :refuse-an-act-that-does-nothing? true :a-refused-act-uses-its-id? true
     :kinds @d-kinds
     :stands? (fn [_ id] (stands/stands? seen id {}))
     :stale-in-live? false :base? false
     :editions (into {} (for [e (range 0 32)] [e (edition policies taken out lean-verdict)]))}))

(defn answer-text
  "The step's answer in the machine's words. An act answered again carries the
  verdict that was kept, in the words it was given when it was judged."
  [line da [k v] said]
  (case k
    :judged (str "judged." (d/verdict-text line da v))
    :again (str "again." (get said (:id da) (t/verdict-text v)))
    :used "used"))

(defn digest [line]
  (str "started=" (t/nats-text (map :id (:started line)))
       " ended=" (t/nats-text (sort (:ended line)))
       " reached=" (let [rs (sort (map (fn [[pl st]]
                                         (str (t/place-text (h-place pl)) "@" (:base st) "." (:edition st) "."
                                              (if (= :fixed-path pl) (:time st) "-")))
                                       (:reached line)))]
                     (if (empty? rs) "-" (str/join ";" rs)))))

(defn lean-digest
  "The machine's digest, read as the builds' is written: ended as a set, and a
  part's clock on its base point and edition (D keeps no time on a part)."
  [text]
  (let [[_ s e r] (re-matches #"started=(\S+) ended=(\S+) reached=(\S+)" text)]
    (str "started=" s " ended=" (t/nats-text (sort (t/parse-nats e)))
         " reached=" (if (= "-" r) "-"
                         (str/join ";" (sort (map (fn [x] (let [[_ pl b ed tm] (re-matches #"(\S+)@(\d+)\.(\d+)\.(\d+)" x)]
                                                            (str pl "@" b "." ed "." (if (= "fixed" pl) tm "-"))))
                                                  (str/split r #";"))))))))

(defn run-history
  "The builds' step over a case's acts, beside the machine's answers to its
  `run` question. Gives one entry for each act: the builds' answer and digest,
  the machine's, whether the act was not built, and the step's own notes."
  [hc lean]
  (let [policies (:policies hc)
        line0 {:record [] :ids {} :started (mapv d/d-item (:items hc)) :ended (set (:ended hc))
               :reached (into {} (map (fn [[pl st]] (let [p (d/d-place pl)] [p (d/d-clock p st)]))) (:reached hc))}
        ;; F counts acts done. The first state was reached by acts that are not
        ;; in the history: one act is taken to have started each of its rows and
        ;; rights in a part, counted to the person at the root of its source.
        seen0 (b/seen hc)
        taken (atom (vec (for [it (:items hc)
                               :when (and (#{:row :given :lent :release} (:kind it)) (part-of (:place it)))]
                           {:root (or (some-> (:src it) (#(stands/root-person seen0 % {}))) (:holder it))
                            :place (:place it) :level (if (= :row (:kind it)) 3 2)})))
        said (atom {})]
    (loop [line line0 [a & more] (sort-by :n (:acts hc)) out []]
      (if (nil? a)
        out
        (let [[_ lans ldig] (re-matches #"(\S+) \| (.*)" (get lean (str "run." (:n a)) "? | ?"))
              lv (let [[k v] (str/split (or lans "") #"\." 2)] (when (= "judged" k) (t/parse-verdict v)))
              note (atom {})
              da (assoc (d/d-act a) :harness a)
              {line' :line ans :answer} (editions/arrive line da (opts line policies taken note (or lv [:refused :code])))
              text (answer-text line da ans @said)
              _ (when (= :judged (first ans)) (swap! said assoc (:id da) (subs text 7)))
              ;; K218 (F at ca202874): a limit counts items started, a hold
              ;; among them, so a taken act adds one entry for each item it starts
              _ (when (= [:judged :taken] [(first ans) (second ans)])
                  (let [e {:root (root-of (b/seen (case-of line policies)) a) :place (:place a)
                           :level (or (:level @note)
                                      (allowed/level (f-inputs line policies {:base 0}) (f/f-act a)))}]
                    (swap! taken into (repeat (count (:starts a)) e))))]
          (recur line' more
                 (conj out {:n (:n a) :act a :build text :lean lans
                            :build-digest (digest line') :lean-digest (some-> ldig lean-digest)
                            :not-built (:not-built @note)})))))))

(ns softland.store.allowed-proof
  "Proof of the table of kinds and of Allowed, with no cluster
  (`softland.store.gate.kinds`, `softland.store.gate.allowed`). Each
  sentence is printed after PASSED or FAILED. Each is then shown red once:
  the same check runs on a copy of the function under check with that one
  rule taken out, and must fail; RED and the sentence are printed when it
  does. A copy on which the check still passes is a failure of the proof.

  Sentence 13 holds two histories of `proofs/Machine/Pairs.lean` (as on
  disk on 15 December 2026), written out as data with the Lean's answers
  copied beside them. Lean is not run here. Live and Backed are not in this
  code: an act that the Lean refuses in Backed carries that answer as a
  stand-in, and only the refusers of Allowed are computed."
  (:require [softland.store.gate.allowed :as allowed]
            [softland.store.gate.kinds :as kinds]))

;; ------------------------------------------------------------- the runner

(defn- holds? [check impl]
  (try (boolean (check impl))
       (catch Throwable t
         (println "   threw:" (.getName (class t)) (.getMessage t))
         false)))

(def ^:private results (atom []))

(defn- sentence!
  "Runs `check` on the real functions and on the copy `red`, a map of the
  functions that differ. Prints PASSED or FAILED, then RED when the copy
  fails as it must."
  [n text check red]
  (let [real {:refuser allowed/refuser :level allowed/level :count-for allowed/count-for
              :problems kinds/problems}
        ok (holds? check real)
        _ (println (if ok "PASSED" "FAILED") (str n ".") text)
        shown (when red
                (binding [*out* (java.io.StringWriter.)]
                  (not (holds? check (merge real red)))))]
    (when red
      (println (if shown "RED   " "FAILED") (str n ".") (if shown text (str "(the copy with the rule taken out passed) " text))))
    (swap! results conj (and ok (or (nil? red) shown)))))

(defn- with-step
  "The refuser with the step `k` replaced by `f`."
  [k f]
  (fn [in given act]
    (allowed/refuser-by (mapv (fn [[w g]] [w (if (= w k) f g)]) allowed/steps) in given act)))

;; -------------------------------------------------------------- the world

(def ^:private ann :person.ann)
(def ^:private ben :person.ben)
(def ^:private dee :person.dee)
(def ^:private ada :agent.ada)        ; ann's agent
(def ^:private notes [:part :notes])
(def ^:private other [:part :other])

(def ^:private kind-of-id
  {:g1 :given :l1 :lent :rel1 :release :h1 :hold :v1 :voice :k1 :key :vault1 :vault
   :hand1 :hand :m1 :maker :open :lane :o2 :ownership :o3 :ownership :way1 :sign-in-way})

(def ^:private in (allowed/inputs {:kind-of kind-of-id}))

(defn- row [s & {:keys [place v slot id replaces] :or {place notes v 1 slot [1 1]}}]
  {:sender s :place place
   :starts [(cond-> {:kind :row :slot slot :holds {:v v}}
              id (assoc :id id)
              replaces (assoc :replaces replaces))]})
(defn- upload [s] {:sender s :place notes
                   :starts [{:kind :row :slot [1 1] :holds {:digest "d1"}} {:kind :hold :holds {:of-row 0}}]})
(defn- give [s] {:sender s :place notes :starts [{:kind :given :holds {:holder dee :see true}}]})
(defn- lend [s] {:sender s :place notes :starts [{:kind :lent :holds {:holder ada :write true}}]})
(defn- control [s kind v] {:sender s :place notes :starts [{:kind kind :slot [0 0] :holds v}]})
(defn- end [s place ids] {:sender s :place place :ends ids})
(defn- challenge [s against] {:sender s :place :fixed-path :starts [{:kind :challenge :holds {:against against}}]})
(defn- here [s] {:sender s :place :fixed-path :starts [{:kind :here}]})
(defn- voice [s names] {:sender s :place :fixed-path :starts [{:kind :voice :names names}]})
(defn- narrow [s] {:sender s :place notes :starts [{:kind :narrowing :holds {:of :g1 :left {:see true}}}]})
(def ^:private owner-act
  {:sender ann :place :fixed-path :ends [:o2]
   :starts [{:kind :owner-state :slot [0 0] :replaces :s0 :holds {:seats [ann ben] :T 2}}]})
(def ^:private removal
  {:sender ann :place :fixed-path :ends [:o2 :o3]
   :starts [{:kind :owner-state :slot [0 0] :replaces :s0 :holds {:seats [ann] :T 1}}]})
(def ^:private close-act {:sender ann :place :fixed-path :ends [:open]})
(defn- making
  "The making of a lane by `s`, born with one owner, `owner` (by default `s`;
  for an agent, the person whose agent it is, law 55)."
  ([s] (making s s))
  ([s owner] {:sender s :place :fixed-path
              :starts [{:kind :lane} {:kind :ownership :holds {:holder owner}}
                       {:kind :owner-state :slot [0 0] :holds {:seats [owner] :T 1}}]}))
(def ^:private set-global {:sender ann :place :the-policy :starts [{:kind :global-rule :slot [0 0] :holds :r}]})
(def ^:private set-cap {:sender ann :place :the-policy :starts [{:kind :cap :slot [0 0] :holds 9}]})

(def ^:private refuse-all {:refuses? (fn [_ _] true)})

(defn- given-for
  "What the gate gives beside the act: by default an open lane, no limit, no
  rule, a sender who may see the part."
  [impl act & {:as kvs}]
  (merge {:level ((:level impl) in act) :open? true :limit nil :cap nil :count 0
          :rules [] :global [] :rows (constantly []) :may-see? true}
         kvs))

(defn- refused-by [impl act & kvs]
  (:refused-by ((:refuser impl) in (apply given-for impl act kvs) act)))

;; --------------------------------------------------------------- 1. table

(def ^:private machine-11
  "The rows of `MACHINE.md` §11, as `run-2/shapes.md` section 7 has them, and
  the kinds each names. Where a row names several kinds, Core.lean's
  `Kind` tells them apart."
  [["Row" [:row]]
   ["Permission, given" [:given]]
   ["Permission, lent (agent, run, reaction); a release" [:lent :release]]
   ["Hold on bytes" [:hold]]
   ["Rule, limit, setting" [:rule :limit :setting]]
   ["Ownership" [:ownership]]
   ["Owner state" [:owner-state]]
   ["The lane's \"open\"" [:lane]]
   ["Voice" [:voice]]
   ["Challenge" [:challenge]]
   ["\"I am here\"" [:here]]
   ["A piece of the policy (global rule, sign-in way, cap, a number)"
    [:global-rule :sign-in-way :cap :lend-max :lanes-by]]
   ["Two numbers of the policy: the pace of making lanes, the door's distances (laws 55, 58)"
    [:lanes-pace :door-distances]]
   ["A hand of a piece of the policy" [:hand]]
   ["Signing key" [:key]]
   ["A right to make lanes" [:maker]]
   ["Vault entry" [:vault]]
   ["Whose agent an agent is (law 60)" [:agentof]]
   ["The owners' leave for a new first key (law 56)" [:keyleave]]
   ["A narrowing of a permission (law 26)" [:narrowing]]])

(defn- print-table []
  (println "   the table of kinds:")
  (doseq [k (mapcat second machine-11)
          :let [e (get kinds/table k)]]
    (println (format "   %-12s %-17s %-22s level %-20s %-17s naming %-6s ended by %s at %s"
                     (name k) (name (:sits e)) (name (:started-by e)) (pr-str (:level e))
                     (name (:lasts e)) (name (:naming e))
                     (pr-str (vec (sort (:ended-by e)))) (:end-level e)))))

(defn- check-1 [{:keys [problems]}]
  (let [named (mapcat second machine-11)]
    (and (every? #(= 1 %) (vals (frequencies named)))
         (= (set named) (set (keys kinds/table)))
         (empty? (problems kinds/table))
         ;; a field that is not one of its words
         (seq (problems (assoc-in kinds/table [:row :level] 4)))
         (seq (problems (assoc-in kinds/table [:given :ended-by] #{:anyone})))
         ;; one owner's give is a column of its own, apart from `:give` (K210)
         (= :give (get-in kinds/table [:given :started-by]))
         (= :one-owner (get-in kinds/table [:given :owner-gives]))
         (seq (problems (assoc-in kinds/table [:given :owner-gives] :anyone)))
         ;; the owner act and the close take T, whatever the data says
         (seq (problems (assoc-in kinds/table [:owner-state :started-by] :one-owner)))
         (seq (problems (assoc-in kinds/table [:lane :ended-by] #{:one-owner})))
         (seq (problems (assoc-in kinds/table [:lane :ended-by] #{:owners-by-T :one-owner}))))))

(defn- problems-without-T
  "Copy: `kinds/problems` without the two powers held to T."
  [table]
  (vec (for [[kind entry] table
             [field allowed] kinds/words
             :let [v (get entry field ::missing)]
             :when (if (= :ended-by field)
                     (not (and (set? v) (every? allowed v)))
                     (not (contains? allowed v)))]
         [:not-a-word kind field v])))

;; -------------------------------------------------------------- 2. levels

(defn- check-2 [{:keys [level]}]
  (let [lv #(level in %)
        silent-ish (end dee notes [:g1])]
    (and (= 0 (lv silent-ish))
         (= 0 (lv (end dee notes [:h1 :g1 :l1])))
         (= 0 (lv (end ann :fixed-path [:v1])))
         (= 0 (lv (here ann)))
         (= 0 (lv (challenge ann ben)))
         (= 0 (lv (voice ann silent-ish)))
         (= 0 (lv (voice ann (here ann))))
         (= 1 (lv (control ann :rule :r)))
         (= 1 (lv (control ann :limit 3)))
         (= 1 (lv (control ann :setting :s)))
         (= 1 (lv owner-act))
         (= 1 (lv close-act))
         (= 0 (lv (voice ann close-act)))
         (= 1 (lv (making ann)))
         (= 1 (lv set-global))
         (= 2 (lv (give ann)))
         (= 2 (lv (lend ann)))
         ;; a voice is at level 0 whatever act it names, and a narrowing is at
         ;; level 0 (law 20, edition 4's D4)
         (= 0 (lv (voice ann (give ann))))
         (= 0 (lv (voice ann (row ann))))
         (= 0 (lv (narrow ann)))
         (= 3 (lv (row ann)))
         (= 3 (lv (upload ann)))
         ;; the highest of what it starts and ends
         (= 1 (lv (assoc (control ann :rule :r) :ends [:g1])))
         (= 3 (lv (update (row ann) :starts conj {:kind :given}))))))

(defn- level-without-ends
  "Copy: the level of what an act starts, its ends left out."
  [{:keys [table]} act]
  (reduce max 0 (for [st (:starts act)] (get-in table [(:kind st) :level] 3))))

;; ------------------------------------------------------ 3. what each reaches

(def ^:private reach-cases
  "Each act, and who refuses it: with a limit of 0, and with a part's rule
  and a global rule that refuse everything."
  [["a row"                (row dee)                 :limit :rule]
   ["an upload with its row" (upload dee)            :limit :rule]
   ["a give"               (give ann)                :limit nil]
   ["a lend"               (lend ann)                :limit nil]
   ["setting a rule"       (control ann :rule :r)    nil nil]
   ["lifting a rule"       (control ann :rule nil)   nil nil]
   ["setting a limit"      (control ann :limit 5)    nil nil]
   ["lifting a limit"      (control ann :limit nil)  nil nil]
   ["a setting"            (control ann :setting :s) nil nil]
   ["a global rule"        set-global                nil nil]
   ["a cap"                set-cap                   nil nil]
   ["the end of a permission" (end dee notes [:g1])  nil nil]
   ["a narrowing"          (narrow ann)              nil nil]
   ["the erase of bytes"   (end dee notes [:h1])     nil nil]
   ["a challenge"          (challenge ann ben)       nil nil]
   ["an \"I am here\""     (here ben)                nil nil]
   ["a voice"              (voice ann close-act)     nil nil]
   ["an owner act"         owner-act                 nil nil]
   ["the close"            close-act                 nil nil]
   ["the making of a lane" (making ann)              nil nil]])

(defn- check-3 [impl]
  (every? (fn [[_ act by-limit by-rule]]
            (and (= by-limit (refused-by impl act :limit 0))
                 (= by-rule (refused-by impl act :rules [refuse-all] :global [refuse-all]))))
          reach-cases))

(defn- limit-at-every-level
  "Copy: the limit without its reach to levels 2 and 3."
  [_in given act]
  (let [n (allowed/limit-in-force (:limit given) (:cap given))]
    (when (and (allowed/part? (:place act)) n (< n (+ (get given :count 0) (count (:starts act))))) {:limit n})))

;; --------------------------------------------------------------- 4. limits

(defn- check-4 [{:keys [count-for] :as impl}]
  ;; one entry for each item started (K218: a limit counts items started)
  (let [taken [{:root ann :place notes :kind :row}       ; her agent's row counts to her
               {:root ann :place notes :kind :release}   ; a release counts (K273)
               {:root ann :place notes :kind :given}
               {:root ann :place notes :kind :hold}      ; a hold of the past does not (C13)
               {:root ann :place notes :kind :limit}     ; nor a control
               {:root ann :place other :kind :row}       ; another part
               {:root ann :place other :kind :lent}
               {:root ben :place notes :kind :row}]]     ; another person
    (and (= 3 (allowed/limit-in-force 10 3))
         (= 2 (allowed/limit-in-force 2 5))
         (= 5 (allowed/limit-in-force nil 5))
         (= 7 (allowed/limit-in-force 7 nil))
         (nil? (allowed/limit-in-force nil nil))
         ;; the party counted to (law 43, `actRoot`): a reaction on ann's lend
         ;; counts to ann, her agent to her by the record, not a lend's root
         (let [w {:person? #(.startsWith (name %) "person.") :agent? #(.startsWith (name %) "agent.")
                  :person-of {ada ann} :lend-root dee}]
           (and (= ann (allowed/count-root :reaction.r7 (assoc w :lend-root ann)))
                (= :reaction.r7 (allowed/count-root :reaction.r7 (dissoc w :lend-root)))
                (= ann (allowed/count-root ada w))
                (= ben (allowed/count-root ben w))
                (= 2 (count-for [{:root ann :place notes :kind :lent} {:root ann :place notes :kind :row}]
                                (allowed/count-root :reaction.r7 (assoc w :lend-root ann)) notes))))
         ;; a setting above the cap is not refused
         (nil? (refused-by impl (control ann :limit 10) :limit 2 :cap 3 :count 9))
         ;; the setting is kept: the cap refuses while it is lower
         (= :limit (refused-by impl (row ada) :limit 10 :cap 3 :count 3))
         (nil? (refused-by impl (row ada) :limit 10 :cap 3 :count 2))
         (nil? (refused-by impl (row ada) :limit 10 :cap 20 :count 3))
         (= :limit (refused-by impl (row ada) :limit 10 :cap 20 :count 10))
         (= :limit (refused-by impl (row ada) :limit nil :cap 1 :count 1))
         ;; the act's own items count, of the kinds the table counts: an
         ;; upload's row does, its hold does not (K218, K340, law 19)
         (nil? (refused-by impl (upload ada) :limit 2 :count 0))
         (nil? (refused-by impl (upload ada) :limit 2 :count 1))
         (= :limit (refused-by impl (upload ada) :limit 2 :count 2))
         (nil? (refused-by impl (upload ada) :limit 10 :cap 2 :count 1))
         (= :limit (refused-by impl (upload ada) :limit 10 :cap 2 :count 2))
         (nil? (refused-by impl (row ada) :limit 2 :count 1))
         (= :limit (refused-by impl (update (give ann) :starts conj {:kind :lent}) :limit 2 :count 1))
         ;; the count is of the person at the root, in that part
         (= 3 (count-for taken ann notes))
         (= 2 (count-for taken ann other))
         (= 1 (count-for taken ben notes))
         (= 0 (count-for taken dee notes)))))

(defn- limit-without-cap
  "Copy: the lane's limit in force, the base's cap left out."
  [_in given act]
  (let [n (:limit given)]
    (when (and (<= 2 (:level given)) (allowed/part? (:place act)) n
               (< n (+ (get given :count 0)
                       (count (filter #(get-in kinds/table [(:kind %) :counted]) (:starts act))))))
      {:limit n})))

;; ------------------------------------------------- 5. what stands, not a total

(def ^:private cell-history
  "Ann gives Dee a permission (`:g1`) and writes a row into cell [1 1]; Ben
  writes into the same cell without `:replaces`."
  [{:root ann :place notes :kind :given :id :g1}
   {:root ann :place notes :kind :row :id :r1 :slot [1 1]}
   {:root ben :place notes :kind :row :id :r2 :slot [1 1]}])

(defn- standing [ended] #(not (contains? ended (:id %))))

(defn- check-5 [{:keys [count-for] :as impl}]
  (let [replaced (conj cell-history {:root ben :place notes :kind :row :id :r3 :slot [1 1] :replaces :r2})]
    (and (= 2 (count-for cell-history (standing #{}) ann notes))
         ;; Dee ends the permission: it no longer counts, room is freed (law 51)
         (= 1 (count-for cell-history (standing #{:g1}) ann notes))
         ;; Ben's write without :replaces keeps hers live (laws 36, 39, 43)
         (= 1 (count-for cell-history (standing #{}) ben notes))
         ;; a write with :replaces leaves only itself live in the cell
         (= 0 (count-for replaced (standing #{:g1}) ann notes))
         (= 1 (count-for replaced (standing #{:g1}) ben notes))
         (= :limit (refused-by impl (give ann) :limit 2 :count (count-for cell-history (standing #{}) ann notes)))
         (nil? (refused-by impl (give ann) :limit 2 :count (count-for cell-history (standing #{:g1}) ann notes))))))

(defn- count-started
  "Copy: a lifetime count of the counted items started, so that neither an
  end nor a replacing write frees room."
  ([taken root place] (count-started taken nil root place))
  ([taken _stands? root place]
   (count (filter #(and (= root (:root %)) (= place (:place %))
                        (get-in kinds/table [(:kind %) :counted]))
                  taken))))

;; --------------------------------------------------------------- 6. close

(defn- closed-given [act & kvs]
  (apply given-for {:level allowed/level} act :open? false kvs))

(defn- check-6 [{:keys [refuser] :as impl}]
  (let [erase-by-T (end ann notes [:h1])
        by [(fn [act & kvs] (:refused-by (refuser in (apply closed-given act kvs) act)))
            ;; the same under a table where a challenge is at level 1, as
            ;; MACHINE.md §6 had it before the mend
            (let [in1 (allowed/inputs {:kind-of kind-of-id
                                       :table (assoc-in kinds/table [:challenge :level] 1)})]
              (fn [act & kvs]
                (:refused-by (refuser in1 (merge (apply closed-given act kvs)
                                                 {:level (allowed/level in1 act)}) act))))]]
    (every? (fn [rb]
              (and
               ;; takes what only takes away, and what removal by silence needs
               (nil? (rb (end dee notes [:g1])))
               (nil? (rb erase-by-T))
               (nil? (rb (voice ben erase-by-T)))
               (nil? (rb (challenge ann ben)))
               (nil? (rb (here ben)))
               (nil? (rb (voice ann removal) :silent-shape? #(= removal %)))
               (nil? (rb removal :rests-on-silence? true))
               ;; any voice, whatever act it names, and a narrowing (law 20, D4)
               (nil? (rb (voice ann owner-act)))
               (nil? (rb (voice ann removal)))
               (nil? (rb (voice ann (row dee))))
               (nil? (rb (narrow ann)))
               ;; refuses every other act of levels 1 to 3
               (= :close (rb (row dee)))
               (= :close (rb (upload dee)))
               (= :close (rb (give ann)))
               (= :close (rb (lend ann)))
               (= :close (rb (control ann :rule nil)))
               (= :close (rb (control ann :limit 3)))
               (= :close (rb (control ann :setting :s)))
               (= :close (rb owner-act))
               (= :close (rb removal))
               (= :close (rb (update (row dee) :starts conj {:kind :voice :names owner-act})))
               (= :close (rb close-act))))
            by)))

(defn- close-without-takes
  "Copy: close without what `:close-takes` lets through."
  [_in given _act]
  (when (and (false? (get given :open? true)) (<= 1 (:level given))) {:closed true}))

;; --------------------------------------------------------- 7, 8, 9. rules

(defn- rule-step
  "A copy of `allowed/rule-objects`, built from the parts given."
  [{:keys [part-rules rows-for global-rows]}]
  (fn [in given act]
    (when (and (<= 3 (:level given)) (allowed/part? (:place act))
               (some #(= :row (:kind %)) (:starts act)))
      (cond
        (some #(allowed/objects? % act (rows-for given)) (part-rules in given)) {:rule :the-part's}
        (some #(allowed/objects? % act (global-rows given)) (:global given)) {:rule :global}))))

(def ^:private real-rule-parts
  {:part-rules allowed/part-rules :rows-for allowed/rows-for :global-rows (constantly nil)})

(def ^:private value-over-5
  "A rule that looks only at the act."
  {:refuses? (fn [act _] (< 5 (get-in act [:starts 0 :holds :v] 0)))})

(def ^:private big-rows-at-most-2
  "A rule that reads its part only on a row whose value is over 5."
  {:refuses? (fn [act rows] (and (< 5 (get-in act [:starts 0 :holds :v] 0)) (<= 2 (count (rows)))))})

(defn- random-act [^java.util.Random r]
  (case (.nextInt r 6)
    0 (row dee :v (.nextInt r 10))
    1 (give ann)
    2 (end dee notes [:g1])
    3 (control ann :limit (.nextInt r 3))
    4 (here ben)
    5 (upload dee)))

(defn- random-rule [^java.util.Random r]
  (let [answer (rand-nth [true false nil :take :allow {:take true}])]
    (case (.nextInt r 3)
      0 {:refuses? (fn [_ _] answer)}
      1 {:refuses? (fn [_ rows] (and (seq (rows)) answer))}
      2 {:refuses? (fn [_ _] (throw (Exception. "a rule that throws")))})))

(defn- check-7 [{:keys [refuser] :as impl}]
  (let [one-row (constantly [{:id 1 :slot [1 1]}])
        two-rows (constantly [{:id 1 :slot [1 1]} {:id 2 :slot [1 2]}])
        r (java.util.Random. 7)]
    (and
     ;; it can only refuse: adding rules never turns a refused act into a taken one
     (every? (fn [_]
               (let [act (random-act r)
                     g (given-for impl act :open? (.nextBoolean r) :limit (rand-nth [nil 0 1 3])
                                  :count (.nextInt r 3) :may-see? (.nextBoolean r) :rows two-rows)
                     with (assoc g :rules (vec (repeatedly (.nextInt r 3) #(random-rule r)))
                                 :global (vec (repeatedly (.nextInt r 2) #(random-rule r))))]
                 (or (nil? (refuser in g act)) (some? (refuser in with act)))))
             (range 500))
     ;; a rule that looks only at the act runs the same for every sender
     (= :rule (refused-by impl (row dee :v 9) :rules [value-over-5] :may-see? true))
     (= :rule (refused-by impl (row dee :v 9) :rules [value-over-5] :may-see? false))
     (nil? (refused-by impl (row dee :v 3) :rules [value-over-5] :may-see? true))
     (nil? (refused-by impl (row dee :v 3) :rules [value-over-5] :may-see? false))
     ;; a rule that reads its part refuses one who may not see it only where it reads
     (nil? (refused-by impl (row dee :v 3) :rules [big-rows-at-most-2] :may-see? false :rows one-row))
     (= :rule (refused-by impl (row dee :v 9) :rules [big-rows-at-most-2] :may-see? false :rows one-row))
     (nil? (refused-by impl (row dee :v 9) :rules [big-rows-at-most-2] :may-see? true :rows one-row))
     (= :rule (refused-by impl (row dee :v 9) :rules [big-rows-at-most-2] :may-see? true :rows two-rows)))))

(defn- check-8 [impl]
  (let [seen (atom [])
        recorder {:refuses? (fn [act rows] (swap! seen conj [act rows]) false)}
        act (row dee :v 9)]
    (and (nil? (refused-by impl act :global [recorder] :may-see? true
                           :rows (constantly [{:id 1 :slot [1 1]}])))
         (nil? (refused-by impl act :global [recorder] :may-see? false))
         (= [[act nil] [act nil]] @seen)
         ;; it judges rows only
         (nil? (refused-by impl (give ann) :global [refuse-all]))
         (= :rule (refused-by impl act :global [refuse-all] :may-see? false)))))

;; the histories of `staleLatestOrNotReplaced` and `staleLatestOrAllLive`:
;; Pairs.lean, "## 8. Stale", `partVerdicts`, run on `Table.v3`
(def ^:private r1 (row ann :id 501 :v 1))
(def ^:private r2 (row ben :id 502 :v 2))
(defn- r3 [x] (row ann :id 503 :v 3 :replaces x))
(def ^:private r4 (row ben :id 504 :v 4 :replaces 501))
(def ^:private other-cell (row ben :id 507 :v 2 :slot [1 2]))

(def ^:private stale-histories
  [;; staleLatestOrNotReplaced
   [:latest       [r1 r2 (r3 501)] [:T :T :R]]
   [:not-replaced [r1 r2 (r3 501)] [:T :T :T]]
   [:all-live     [r1 r2 (r3 501)] [:T :T :R]]
   [:never        [r1 r2 (r3 501)] [:T :T :T]]
   ;; staleLatestOrAllLive
   [:latest       [r1 r2 (r3 502)] [:T :T :T]]
   [:not-replaced [r1 r2 (r3 502)] [:T :T :T]]
   [:all-live     [r1 r2 (r3 502)] [:T :T :R]]
   ;; "the named row was not replaced"
   [:not-replaced [r1 (r3 501) r4] [:T :T :R]]
   [:never        [r1 (r3 501) r4] [:T :T :T]]
   ;; each meaning is read in the row's own cell
   [:latest       [r1 other-cell (r3 501)] [:T :T :T]]
   [:all-live     [r1 other-cell (r3 501)] [:T :T :T]]])

(defn- stale-run [{:keys [refuser] :as impl} m acts given-stale?]
  (loop [acts acts rows [] out []]
    (if-let [act (first acts)]
      (let [g (cond-> (given-for impl act :rows (constantly rows))
                given-stale? (assoc :stale m))
            ref (refuser (if given-stale? in (assoc in :stale m)) g act)]
        (recur (rest acts)
               (if ref rows (into rows (map #(select-keys % [:id :slot :replaces])) (:starts act)))
               (conj out (if ref :R :T))))
      out)))

(defn- check-9 [impl]
  (and
   ;; by default a write is refused unless the row it names is the latest
   (= [:T :T :R] (stale-run impl :latest [r1 r2 (r3 501)] false))
   (= [:T :T :T] (stale-run impl :latest [r1 r2 (r3 502)] false))
   (= :rule (:refused-by ((:refuser impl) in (given-for impl (r3 501)
                                                       :rows (constantly [{:id 501 :slot [1 1]}
                                                                          {:id 502 :slot [1 1]}]))
                          (r3 501))))
   ;; :replaces needs see
   (= :rule (refused-by impl (r3 501) :may-see? false))
   ;; whatever the meaning of stale and whatever the cell holds (K282)
   (= :rule (refused-by impl (r3 501) :may-see? false :stale :never))
   (every? (fn [[m acts expected]] (= expected (stale-run impl m acts true))) stale-histories)))

;; -------------------------------------------------------------- 10. policy

(defn- check-10 [{:keys [refuser] :as impl}]
  (let [lent (fn [a p] (= [a p] [ada ann]))
        narrow (allowed/inputs {:kind-of kind-of-id :who-may-make-a-lane :holders-of-the-right
                                :holds-the-right? #{ann} :lent-the-right? lent})
        lent-in (allowed/inputs {:kind-of kind-of-id :lent-the-right? lent})
        by (fn [i act & {:as kvs}]
             (:refused-by (refuser i (merge (given-for impl act) kvs) act)))]
    (and
     (nil? (by in (making ben)))
     (nil? (by narrow (making ann)))
     ;; law 55: an agent's lane is born with the person whose agent it is,
     ;; made on its lend of her right to make lanes (laws 55, 59, 25)
     (nil? (by narrow (making ada ann) :root ann))
     (nil? (by lent-in (making ada ann) :root ann))
     ;; with no such lend the agent makes no lane, whatever the policy says
     ;; of persons, and her own right is not its own
     (= :policy (by in (making ada ann) :root ann))
     (= :policy (by (assoc narrow :lent-the-right? (constantly false)) (making ada ann) :root ann))
     (= :policy (by narrow (making ben)))
     (= :policy (by narrow (making ada ann) :root ben))
     ;; the one owner is the maker or the person at her root, and no other
     (= :policy (by in (making ben ann)))
     (= :policy (by in (making ada ben) :root ann))
     ;; nothing else on a fixed path is judged by the policy
     (every? #(nil? (by narrow %))
             [(challenge ben ann) (here ben) (voice ben close-act)
              (assoc owner-act :sender ben) (assoc close-act :sender ben)
              (end ben :fixed-path [:v1])]))))

(defn- policy-on-the-fixed-path
  "Copy: the policy judges every act on the fixed path, not only the making."
  [in given act]
  (when (and (or (= :fixed-path (:place act)) (some #(= :lane (:kind %)) (:starts act)))
             (= :holders-of-the-right (:who-may-make-a-lane in))
             (not ((:holds-the-right? in) (get given :root (:sender act)))))
    {:who-may-make-a-lane :holders-of-the-right}))

;; ------------------------------------------------------------ 11. must take

(defn- check-11 [{:keys [refuser] :as impl}]
  (let [r (java.util.Random. 11)
        level-0-ends [:g1 :l1 :rel1 :h1 :v1 :k1 :vault1 :hand1 :m1]
        reads-rows {:refuses? (fn [_ rows] (pos? (count (rows))))}
        throws {:refuses? (fn [_ _] (throw (Exception. "x")))}]
    (every? (fn [_]
              (let [act (if (zero? (.nextInt r 4))
                          (here ben)
                          (end dee (rand-nth [notes other :fixed-path])
                               (vec (repeatedly (inc (.nextInt r 3)) #(rand-nth level-0-ends)))))
                    g (given-for impl act
                                 :open? (.nextBoolean r)
                                 :limit (rand-nth [nil 0 1])
                                 :cap (rand-nth [nil 0 3])
                                 :count (.nextInt r 6)
                                 :rules (rand-nth [[] [refuse-all] [reads-rows throws]])
                                 :global (rand-nth [[] [refuse-all]])
                                 :may-see? (.nextBoolean r)
                                 :stale (rand-nth [:latest :not-replaced :all-live :never]))]
                (and (zero? (:level g)) (nil? (refuser in g act)))))
            (range 1000))))

(defn- close-at-every-level
  "Copy: close without its reach to levels 1 to 3."
  [in given act]
  (when (and (false? (get given :open? true))
             (not (contains? (:close-takes in) (allowed/close-word in given act))))
    {:closed true}))

;; ------------------------------------------------------------ 12. ceilings

(defn- watched
  "The map `m`, with every key read logged."
  [m log]
  (reify clojure.lang.ILookup
    (valAt [_ k] (swap! log conj k) (get m k))
    (valAt [_ k nf] (swap! log conj k) (get m k nf))))

(defn- check-12 [{:keys [refuser] :as impl}]
  (let [big (apply str (repeat 1048577 "a"))
        over [[0 (end dee notes (vec (repeat 1025 :g1)))]
              [1 {:sender ann :place notes :starts (vec (repeat 1025 {:kind :rule :slot [0 0]}))}]
              [2 {:sender ann :place notes :starts [{:kind :given :holds big}]}]
              [3 (update (row dee) :starts into (repeat 1024 {:kind :row :slot [1 2]}))]
              [3 {:sender dee :place notes :starts [{:kind :row :slot [1 1] :holds big}]}]]
        small (assoc in :ceilings (assoc allowed/ceilings :act-bytes 100 :based-on 1))
        over-small [[3 {:sender dee :place notes :starts (vec (repeat 3 {:kind :row :slot [1 1] :holds (apply str (repeat 40 "b"))}))}]
                    ;; `:based-on` is the act's, a map from an id to a number:
                    ;; its entries are counted (K348)
                    [3 (assoc (row dee) :based-on {:r1 1 :r2 2})]]
        refusing {:open? false :limit 0 :count 9 :rules [refuse-all] :global [refuse-all]
                  :rows (fn [] (throw (Exception. "read"))) :may-see? false}
        judged (fn [i lvl act]
                 (let [log (atom [])
                       verdict (refuser i (watched (assoc refusing :level lvl) log) act)]
                   [(:refused-by verdict) @log]))]
    (and (every? (fn [[lvl act]] (= lvl ((:level impl) in act))) (concat over over-small))
         (every? (fn [[lvl act]] (= [:code []] (judged in lvl act))) over)
         (every? (fn [[lvl act]] (= [:code []] (judged small lvl act))) over-small)
         ;; an act within the ceilings goes on to the other refusers
         (not= :code (first (judged in 0 (end dee notes (vec (repeat 1024 :g1))))))
         (not= :code (first (judged small 3 (assoc (row dee) :based-on {:r1 1})))))))

(def ^:private close-first
  "Copy: the refusers with close asked before the ceilings."
  (fn [in given act]
    (allowed/refuser-by (into [[:close allowed/close-objects]] (remove #(= :close (first %)) allowed/steps))
                        in given act)))

;; ----------------------------------------------------- 13. the Lean's pairs

(defn- rows-at-most [n] {:refuses? (fn [_ rows] (<= n (count (rows))))})

(defn- line-run
  "A stand-in line for the Lean's histories: it keeps what Allowed is given
  (the open, the limits and rules of each part, the kinds of ids, the taken
  acts) and judges each act by `allowed/refuser`. Live and Backed are not
  here: `:backed? false` is the Lean's answer, copied."
  [count-of steps]
  (loop [steps steps
         st {:open? true :limits {} :rules {} :kinds {} :taken [] :rows {}}
         out []]
    (if-let [{:keys [act root backed?] :or {backed? true}} (first steps)]
      (if-not backed?
        (recur (rest steps) st (conj out [:R :backed]))
        (let [i (allowed/inputs {:kind-of (:kinds st)})
              lvl (allowed/level i act)
              place (:place act)
              g {:level lvl :open? (:open? st) :limit (get-in st [:limits place]) :cap nil
                 :count (count-of (:taken st) root place) :rules (get-in st [:rules place] [])
                 :global [] :rows (constantly (get-in st [:rows place] [])) :may-see? true :root root}
              ref (allowed/refuser i g act)]
          (if ref
            (recur (rest steps) st (conj out [:R (:refused-by ref)]))
            (recur (rest steps)
                   (reduce (fn [st s]
                             (cond-> (assoc-in st [:kinds (:id s)] (:kind s))
                               (= :limit (:kind s)) (assoc-in [:limits place] (:holds s))
                               (= :rule (:kind s)) (assoc-in [:rules place] [(:holds s)])
                               (= :row (:kind s)) (update-in [:rows place] (fnil conj []) s)))
                           (-> st
                               ;; one entry for each item started, with its kind (K218, C13)
                               (update :taken into
                                       (cons {:root root :place place :level lvl :kind :end
                                              :started [] :ended (:ends act)}
                                             (map (fn [s] {:root root :place place :level lvl :kind (:kind s)
                                                           :started [(:id s)] :ended []})
                                                  (:starts act))))
                               (cond-> (some #(= :lane (get-in st [:kinds %])) (:ends act))
                                 (assoc :open? false)))
                           (:starts act))
                   (conj out [:T])))))
      out)))

;; Persons: A (1), B (2), D (4). The lane of `Statements.lean`: ownerships
;; 101, 102, 103 (`:o101` …); "open" 99. Pairs.lean, "## 4. Floor".
(def ^:private lane-kinds {99 :lane 101 :ownership 102 :ownership 103 :ownership 100 :owner-state})
(def ^:private A :person.1)
(def ^:private B :person.2)
(def ^:private D :person.4)
(def ^:private part5 [:part 5])
(def ^:private g1 {:act {:sender A :place part5 :starts [{:id 301 :kind :given :holds {:holder D}}]} :root A})
(def ^:private g4 {:act {:sender A :place part5 :starts [{:id 304 :kind :given :holds {:holder D :see true}}]} :root A})
(defn- control-step [id kind v] {:act {:sender A :place part5 :starts [{:id id :kind kind :slot [0 0] :holds v}]} :root A})
(def ^:private cl-act {:sender A :place :fixed-path :ends [99]})
(defn- voice-step [id who] {:act {:sender who :place :fixed-path :starts [{:id id :kind :voice :names cl-act}]} :root who})

(def ^:private seed-kinds
  "The lane of the Lean's fixture, as a first step that nothing refuses."
  {:act {:sender :system :place :fixed-path :starts (for [[id k] lane-kinds] {:id id :kind k})}
   :root :system :seed true})

(defn- pair-verdicts [count-of steps]
  (rest (line-run count-of (cons seed-kinds steps))))

(defn- count-held
  "`allowed/count-for` on the line's entries, one for each item started with
  its id, standing while no later end names it: `countFor` under edition 4's
  `Table.v3`, which counts what is held (`countHeld`, law 51, D11)."
  [taken root place]
  (let [ended (set (mapcat :ended taken))
        entries (for [t taken, id (:started t)] (assoc t :id id))]
    (allowed/count-for entries (standing ended) root place)))

(def ^:private pair-histories
  "Each history of `Pairs.lean`, its name, and the answers the Lean gives
  (edition 4, `28c5f962`)."
  [{:pair "mustTake (Pairs.lean, `hClosed`, run on `Table.v3`)"
    :count count-held
    :steps [g1
            (control-step 340 :limit 0)
            (control-step 341 :rule (rows-at-most 0))
            (voice-step 351 A)
            (voice-step 352 B)
            {:act cl-act :root A}
            {:act {:sender D :place part5 :starts [{:id 380 :kind :row :slot [1 1] :holds 1}]} :root D}
            {:act {:sender D :place part5 :ends [301]} :root D :backed? false} ; sign-in way 9 is not live
            {:act {:sender D :place part5 :ends [301]} :root D}]
    :lean [[:T] [:T] [:T] [:T] [:T] [:T] [:R :close] [:R :backed] [:T]]}
   ;; edition 4 (D11, law 51): once D ends the first give nothing counted
   ;; stands, and the give is taken (Pairs.lean, after `hHeld`)
   {:pair "theLevelZeroLemma (`hHeld`, then `g4` after `eHeld`, on `Table.v3`)"
    :count count-held
    :steps [(control-step 340 :limit 1) g1 {:act {:sender D :place part5 :ends [301]} :root D} g4]
    :lean [[:T] [:T] [:T] [:T]]}
   {:pair "theLevelZeroLemma (`g4` after `hHeld`, on `Table.v3`)"
    :count count-held
    :steps [(control-step 340 :limit 1) g1 g4]
    :lean [[:T] [:T] [:R :limit]]}
   {:pair "levelZeroNeedsLimitsThatCountActs (`tHeld`: a count of things held, the Lean's variant)"
    :count count-held
    :steps [(control-step 340 :limit 1) g1 g4]
    :lean [[:T] [:T] [:R :limit]]}
   {:pair "levelZeroNeedsLimitsThatCountActs (`tHeld`, `g4` after `eHeld`)"
    :count count-held
    :steps [(control-step 340 :limit 1) g1 {:act {:sender D :place part5 :ends [301]} :root D} g4]
    :lean [[:T] [:T] [:T] [:T]]}])

(defn- check-13 [_impl]
  (every? (fn [{:keys [pair count steps lean]}]
            (let [got (vec (pair-verdicts count steps))
                  ok (= lean got)]
              (println (if ok "   agrees" "   differs") pair (when-not ok (pr-str got)))
              ok))
          pair-histories))

;; ------------------------------------------------------------------- main

(defn -main [& _]
  (print-table)
  (sentence! 1 "Every kind of MACHINE.md §11 has exactly one entry, every field of an entry is one of its declared words, and the owner act and the close take T."
             check-1 {:problems problems-without-T})
  (sentence! 2 "The level of an act is the highest level of what it starts and ends: 0 for an act that only ends ids, for an \"I am here\", for a challenge, for a narrowing and for any voice, whatever act it names (law 20, D4); 1 for a control; 2 for a permission; 3 for a row."
             check-2 {:level level-without-ends})
  (sentence! 3 "A limit refuses only an ordinary write into a part or the giving of a permission, a stored rule only an ordinary write into its own part, and neither refuses anything on the fixed path, an act that only takes away, or the setting or lifting of a rule, a limit or a setting."
             check-3 {:refuser (with-step :limit limit-at-every-level)})
  (sentence! 4 "The limit in force is the lower of the lane's limit and the base's cap; a setting above the cap is kept and the cap is what refuses; the count is of the items the party it goes to (a person herself; for an agent the person whose agent it is by the base's record, else the agent; for a run or a stored reaction the person at the root of its lend) holds in that part, and the act's own items of a kind the table counts (rows, gives, lends, releases) count with it; a hold does not (law 19, K340)."
             check-4 {:refuser (with-step :limit limit-without-cap)})
  (sentence! 5 "A limit counts what the party holds now, not a lifetime total (law 51, K334): ending a permission frees room, a row counts while it is a live row of its cell, and another's write into the cell without :replaces does not move her count."
             check-5 {:count-for count-started})
  (sentence! 6 "A closed lane takes an act that only takes away (a narrowing among them), any voice whatever act it names, and what removal by silence needs, and refuses every other act of levels 1 to 3 (law 20)."
             check-6 {:refuser (with-step :close close-without-takes)})
  (sentence! 7 "A stored rule can only refuse. A rule that looks only at the act runs the same for a sender who may see the part and one who may not. A rule that reads its part refuses a sender who may not see it only on an act on which it reads."
             check-7 {:refuser (with-step :rule (rule-step (assoc real-rule-parts :rows-for #(get % :rows (constantly [])))))})
  (sentence! 8 "A global rule is given the act alone."
             check-8 {:refuser (with-step :rule (rule-step (assoc real-rule-parts :global-rows allowed/rows-for)))})
  (sentence! 9 "By default a write with :replaces is refused unless the row it names is the latest of its cell; under the other two values of :stale the two histories of staleLatestOrNotReplaced and staleLatestOrAllLive give the answers the Lean gives."
             check-9 {:refuser (with-step :rule (rule-step (assoc real-rule-parts :part-rules (fn [_ g] (vec (:rules g))))))})
  (sentence! 10 "The making of a lane is refused in the policy's name when the base's policy does not allow its maker, and no other act on a fixed path is judged by the policy."
             check-10 {:refuser (with-step :policy policy-on-the-fixed-path)})
  (sentence! 11 "An act that only takes away, and an \"I am here\", within the ceilings, are allowed whatever limits, rules and close the lane has."
             check-11 {:refuser (with-step :close close-at-every-level)})
  (sentence! 12 "An act over a ceiling of the code is refused at every level, before any other refuser is asked and with nothing read but the act."
             check-12 {:refuser close-first})
  (sentence! 13 "The histories of Pairs.lean for mustTake and levelZeroNeedsLimitsThatCountActs give the answers the Lean gives."
             check-13 nil)
  (let [failed (count (remove true? @results))]
    (println (format "%d of %d sentences hold, each shown red where it has a copy" (- (count @results) failed) (count @results)))
    (shutdown-agents)
    (System/exit (if (zero? failed) 0 1))))

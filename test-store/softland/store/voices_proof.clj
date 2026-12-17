(ns softland.store.voices-proof
  "The proof of what the owners of a lane do together
  (`softland.store.gate.voices`, `.silence` and `.signing-keys`): the
  fourteen sentences of brief C of run 2, two of brief V of run 5
  (15, 16), and one of run 5's round 2 of C (17). It needs no cluster. One command,
  from the repository root:

    clojure -M:store -m softland.store.voices-proof

  Each sentence is printed after PASSED or FAILED. Then each is shown red:
  the same check runs on a copy of the code with one rule taken out, and
  must fail there. The proof prints RED, the sentence and the rule. A copy
  on which the check still passes, or which throws, is a failure of the
  proof. The run exits with a status that is not zero when anything failed.

  Approach. Where a check compares the code with a rule, the rule is written
  out here a second time by hand, on purpose. A copy with a rule taken out
  is the code's own list of rules less one entry, or one function written
  out again here with one line changed. The named histories of sentence 10
  carry the answers of `proofs/Machine/Pairs.lean`, copied by hand; Lean is
  not run here.

  State. Two atoms: the count of failures and the count of red copies."
  (:require [clojure.set :as set]
            [softland.store.gate.signing-keys :as signing-keys]
            [softland.store.gate.silence :as silence]
            [softland.store.gate.voices :as v]))

;; --------------------------------------------------------------- harness

(defonce ^:private failures (atom 0))
(defonce ^:private reds (atom 0))
(defonce ^:private passed (atom 0))

(defn- quietly
  "Runs a check. Gives true or false, or ::threw."
  [check]
  (try (boolean (check))
       (catch Throwable t
         (println "  threw:" (.getName (class t)) (.getMessage t))
         ::threw)))

(defn- sentence
  "Prints the sentence after PASSED or FAILED, then runs the same check on
  each red copy: `reds` is a list of [the rule taken out, a map of vars to
  the values the copy gives them]."
  [n text check reds-list]
  (let [ok (quietly check)]
    (println (if (true? ok) "PASSED" "FAILED") (str n ".") text)
    (if (true? ok) (swap! passed inc) (swap! failures inc))
    (doseq [[taken-out redefs] reds-list]
      (let [r (quietly #(with-redefs-fn redefs check))]
        (if (false? r)
          (do (swap! reds inc)
              (println "RED" (str n ".") text (str "[taken out: " taken-out "]")))
          (do (swap! failures inc)
              (println "FAILED" (str n ".") "the copy without" taken-out
                       (if (= ::threw r) "threw" "still passes"))))))))

(defn- dropping
  "A copy of a list of rules held in `a-var`, less the rule named `word`."
  [a-var word]
  (let [rules @a-var]
    (assert (some #(= word (first %)) rules) (str word " is not a rule of " a-var))
    {a-var (vec (remove #(= word (first %)) rules))}))

(defn- tuples [xs n]
  (if (zero? n) [[]] (for [t (tuples xs (dec n)) x xs] (conj t x))))

(defn- subsets [xs]
  (reduce (fn [acc x] (concat acc (map #(conj % x) acc))) [#{}] xs))

;; ---------------------------------------------------------------- forms

(def ^:private ana :person.ana)
(def ^:private ben :person.ben)
(def ^:private cy :person.cy)
(def ^:private dee :person.dee)
(def ^:private eve :person.eve)
(def ^:private bot :agent.bot)

(defn- at [t] {:base 1 :edition 1 :time t})

(defn- seat [o p w] {:ownership o :person p :weight w})

(defn- holds [T & seats] {:seats (vec seats) :T T :timer nil :signatures false})

(defn- lane
  "A lane as its making act leaves it: its open, and the owner state :s0."
  [h]
  {:started [{:id :open :kind :open :place :fixed-path :judged-at (at 0)}
             {:id :s0 :kind :owner-state :place :fixed-path :replaces nil :holds h :judged-at (at 0)}]
   :ended #{}
   :reached {:fixed-path (at 0)}})

(defn- with-items
  "What the judge reads, with items put in by hand, each judged at `t`."
  [judged & items]
  (update judged :started into items))

(defn- an-act [id who place t starts ends]
  {:id id :sender who :place place :stamp (at t) :signed? true :starts starts :ends (set ends)})

(defn- owner-act [id who replaces h' ends t]
  (an-act id who :fixed-path t [{:id id :kind :owner-state :replaces replaces :holds h'}] ends))

(defn- close [id who t] (an-act id who :fixed-path t [] [:open]))

(defn- voice-item [id who under for-act more]
  {:id id :kind :voice :holder who
   :holds (merge {:given-under under :agrees-to (v/content for-act) :signed? true} more)})

(defn- voice
  ([id who under for-act t] (voice id who under for-act t {}))
  ([id who under for-act t more]
   (an-act id who :fixed-path t [(voice-item id who under for-act more)] [])))

(defn- voices
  "One voice for `for-act` from each of `whos`, under `under`, at `t`."
  [tag whos under for-act t]
  (map-indexed (fn [i who] (voice (keyword (str (name tag) "-" i)) who under for-act t)) whos))

(defn- challenge [id who against t]
  (an-act id who :fixed-path t [{:id id :kind :challenge :holder who :holds {:against against}}] []))

(defn- here [id who t] (an-act id who :fixed-path t [{:id id :kind :here :holder who}] []))

(defn- take-back [id who voice-id t] (an-act id who :fixed-path t [] [voice-id]))

(defn- erase [id who part hold t] (an-act id who part t [] [hold]))

(defn- her-tool
  "Law 59: her tool fills in the ids an act stands on, where the act names
  none: the current owner state, her ownership in it, and the voices that
  count for the act's content. The gate reads only those."
  [opts judged act]
  (if (contains? act :stands)
    act
    (let [o (merge v/defaults opts) c (v/content act)
          cur (v/current-owner-state judged)
          mine (:ownership (silence/seat-of-person (:holds cur) (:sender act)))]
      (assoc act :stands
             (into (cond-> #{} cur (conj (:id cur)) mine (conj mine))
                   (comp (filter #(= :voice (:kind %)))
                         (filter #(v/speaks-for o judged c %))
                         (map :id))
                   (:started judged))))))

(defn- run-with-tool
  "`v/run`, with each act filled in by `her-tool` at the moment it is sent."
  [opts judged acts]
  (reduce (fn [{:keys [judged] :as so-far} act]
            (let [act (her-tool opts judged act)
                  verdict (v/judge opts judged act)]
              (-> so-far
                  (update :verdicts conj verdict)
                  (assoc :judged (if (= :taken verdict) (v/take-act judged act) judged)))))
          {:verdicts [] :judged judged}
          acts))

(defn- verdicts [opts judged acts] (:verdicts (run-with-tool opts judged acts)))

(defn- end-of [opts judged acts] (:judged (run-with-tool opts judged acts)))

(def ^:private h3
  "Three owners of weight 1, T 2."
  (holds 2 (seat :oa ana 1) (seat :ob ben 1) (seat :oc cy 1)))

(def ^:private everyone-signed-in {:signed-in? #{ana ben cy dee eve}})

;; ------------------------------------------- 1. a lawful owner state

(defn- lawful-by-hand? [{:keys [seats T]}]
  (let [ws (map :weight seats)
        persons (map :person seats)]
    (and (every? #(<= 1 %) ws)
         (<= 1 T)
         (<= T (reduce + 0 ws))
         (or (< (count seats) 2) (every? #(< % T) ws))
         (= (count persons) (count (set persons)))
         (every? #(.startsWith (name %) "person.") persons))))

(def ^:private states-to-try
  (for [n (range 0 4)
        persons (tuples [ana ben cy bot] n)
        weights (tuples [0 1 2 3] n)
        T (range 0 8)]
    {:seats (mapv (fn [i p w] (seat (keyword (str "o" i)) p w)) (range) persons weights)
     :T T :timer nil :signatures false}))

(defn- check-1 []
  (every? #(= (lawful-by-hand? %) (v/lawful-state? v/defaults %)) states-to-try))

;; ------------------------------------ 2. one owner act per owner state

(defn- check-2 []
  (let [L (lane h3)
        x (owner-act :s1 ana :s0 (assoc h3 :T 3) [] 10)
        ;; a challenge and an "I am here" leave the owner state as it was
        marks-change-nothing
        (= [:taken :taken :taken :taken :taken]
           (verdicts {} L [(challenge :ch ana :oc 1) (here :hr cy 2)
                           (voice :va ana :s0 x 3) (voice :vb ben :s0 x 4) x]))
        acts [(owner-act :s1 ana :s0 (assoc h3 :T 3) [] 20)
              (owner-act :s2 ben :s0 (assoc h3 :timer {:set-time 100}) [] 20)
              (owner-act :s3 cy :s0 (assoc h3 :timer {:set-time 50}) [] 20)]
        all-voices (mapcat #(voices (:id %) [ana ben] :s0 % 10) acts)
        orders (for [a acts b acts c acts :when (distinct? a b c)] [a b c])]
    (and marks-change-nothing
         (every? (fn [opts]
                   (every? (fn [order]
                             (= [:taken :not-the-current-owner-state :not-the-current-owner-state]
                                (drop (count all-voices)
                                      (verdicts opts L (concat all-voices order)))))
                           orders))
                 [{} {:voice-dies-with-its-state? false}]))))

;; --------------------------------------------- 3. an act that takes T

(def ^:private h3w
  "Weights 2, 1, 1 with T 3."
  (holds 3 (seat :oa ana 2) (seat :ob ben 1) (seat :oc cy 1)))

(defn- check-3 []
  (let [L (lane h3w)
        x (close :cl ana 50)
        y (owner-act :sy ana :s0 (assoc h3w :timer {:set-time 9}) [] 0)
        weight {ana 2 ben 1 cy 1}]
    (every? (fn [voters]
              (let [acts (concat (voices :x voters :s0 x 1) (voices :y [ben cy] :s0 y 2) [x])
                    expected (if (<= 3 (reduce + 0 (map weight (set voters)))) :taken :not-backed)]
                (= expected (last (verdicts {} L acts)))))
            (mapcat #(tuples [ana ben cy] %) (range 0 5)))))

;; ------------------------------------------- 4. which voices add nothing

(defn- check-4 []
  (let [opts (merge v/defaults everyone-signed-in {:voice-dies-with-its-state? false})
        L (lane h3w)
        add-dee (owner-act :s1 ana :s0 (update h3w :seats conj (seat :od dee 1)) [] 5)
        J1 (end-of opts L (concat (voices :add [ana ben] :s0 add-dee 4) [add-dee]))
        x (close :cl ana 50)
        y (owner-act :sy ana :s1 (assoc (:holds (v/current-owner-state J1)) :T 4) [] 0)
        vi (fn [id who under act] (assoc (voice-item id who under act {}) :place :fixed-path :judged-at (at 6)))
        c (v/content x)]
    (and (= :s1 (:id (v/current-owner-state J1)))
         ;; a voice for other content
         (= #{:oa} (v/backers opts (with-items J1 (vi :v1 ana :s1 x) (vi :v2 ben :s1 y)) c))
         ;; a voice of a party who is no owner in the state it was given under
         (= #{:oa} (v/backers opts (with-items J1 (vi :v1 ana :s1 x) (vi :v2 dee :s0 x)) c))
         (= #{:oa :od} (v/backers opts (with-items J1 (vi :v1 ana :s1 x) (vi :v2 dee :s1 x)) c))
         ;; a voice that says the ownership it was given from counts for it while
         ;; the current state seats it, whatever state it was given under; where
         ;; a voice dies with its state, it is dead all the same
         (= #{:oa :od} (v/backers opts (with-items J1 (vi :v1 ana :s1 x) (assoc (vi :v2 dee :s0 x) :src :od)) c))
         (= #{:oa} (v/backers opts (with-items J1 (vi :v1 ana :s1 x) (assoc (vi :v2 dee :s1 x) :src :no-seat)) c))
         (= #{:oa} (v/backers (assoc opts :voice-dies-with-its-state? true)
                              (with-items J1 (vi :v1 ana :s1 x) (assoc (vi :v2 dee :s0 x) :src :od)) c))
         ;; a second voice of the same owner
         (= #{:oa} (v/backers opts (with-items J1 (vi :v1 ana :s1 x) (vi :v2 ana :s1 x)) c))
         (false? (v/backed? opts (with-items J1 (vi :v1 ana :s1 x) (vi :v2 ana :s1 x)) x))
         ;; a voice that names an owner state other than the current one is
         ;; kept, not refused (law 53); one that names no owner state is refused
         (= :taken (v/judge opts J1 (her-tool opts J1 (voice :vz ana :s0 x 20))))
         (= :names-no-owner-state (v/judge opts J1 (her-tool opts J1 (voice :vz ana :nowhere x 20))))
         (= :taken (v/judge opts J1 (her-tool opts J1 (voice :vz ana :s1 x 20))))
         ;; act 1, voice on nothing (laws 53, 59; the machine's herself): a
         ;; voice that names no ownership of hers is refused, whatever her
         ;; seat; dee, seated only in :s1, may send one under :s0 (dead)
         (= :not-an-owner (v/judge opts J1 (assoc (voice :vz ana :s1 x 20) :stands #{:s1})))
         (= :not-an-owner (v/judge opts J1 (assoc (voice :vz ana :s1 x 20) :stands #{:s1 :ob})))
         (= :taken (v/judge opts J1 (assoc (voice :vz ana :s1 x 20) :stands #{:oa})))
         (= :taken (v/judge opts J1 (assoc (voice :vz dee :s0 x 20) :stands #{:od}))))))

(defn- backers-copy
  "`v/backers`, written out again, with any of its three rules taken out."
  [{:keys [same-content? under-its-own-state? once?]}]
  (fn [opts judged c & [voices]]
    (let [now (:holds (v/current-owner-state judged))
          state-of (into {} (map (juxt :id :holds)) (v/owner-states judged))]
      (into (if once? #{} [])
            (keep (fn [voice]
                    (when (and (v/live-voice? opts judged voice)
                               (or (not same-content?) (= c (get-in voice [:holds :agrees-to]))))
                      (when-let [o (v/counts-for opts
                                                 (if under-its-own-state?
                                                   (state-of (get-in voice [:holds :given-under]))
                                                   now)
                                                 voice)]
                        (when (silence/seat now o) o)))))
            (or voices (:started judged))))))

(def ^:private all-rules {:same-content? true :under-its-own-state? true :once? true})

;; --------------------------------------- 5. the three defaults of a voice

(defn- check-5 []
  (let [L (lane h3)
        x (close :cl ana 50)
        keep-a (owner-act :s1 ben :s0 (assoc h3 :timer {:set-time 100}) [] 3)
        dies [(voice :va ana :s0 x 1) (voice :k1 ben :s0 keep-a 2) (voice :k2 cy :s0 keep-a 2) keep-a
              (voice :vb ben :s1 x 4) x]
        back [(voice :va ana :s0 x 1) (voice :vb ben :s0 x 1) (take-back :tb ana :va 2) x]
        lent [(voice :va bot :s0 x 1 {:for :oa}) (voice :vb ben :s0 x 1) x]
        borrows {:borrows-from? (fn [p o] (and (= p bot) (= o :oa)))}]
    (and (= :not-backed (last (verdicts {} L dies)))
         (= :taken (last (verdicts {:voice-dies-with-its-state? false} L dies)))
         (= [:taken :taken :taken :not-backed] (verdicts {} L back))
         (= [:taken :taken :cannot-be-taken-back :taken]
            (verdicts {:voice-can-be-taken-back? false} L back))
         (= [:not-an-owner :taken :not-backed] (verdicts borrows L lent))
         (= [:taken :taken :taken] (verdicts (assoc borrows :voice-can-be-lent? true) L lent)))))

(defn- live-voice-that-never-dies [opts judged voice]
  (and (= :voice (:kind voice))
       (not (contains? (:ended judged) (:id voice)))))

(defn- counts-for-lent-always [opts holds voice]
  (if-let [own (silence/seat-of-person holds (:holder voice))]
    (:ownership own)
    (let [named (get-in voice [:holds :for])]
      (when (and (some? (silence/seat holds named))
                 ((:borrows-from? opts) (:holder voice) named))
        named))))

;; ------------------------------------------------------- 6. a challenge

(def ^:private h3t (assoc h3 :timer {:set-time 100}))

(defn- check-6 []
  (let [L (lane h3t)
        first-only (end-of {} L [(challenge :c1 ana :oc 0)])
        both (end-of {} L [(challenge :c1 ana :oc 0) (challenge :c2 ben :oc 50)])]
    (and (= [:not-an-owner] (verdicts {} L [(challenge :cx dee :oa 0)]))
         (= [:not-another-owner] (verdicts {} L [(challenge :cx ana :oa 0)]))
         (= [:not-another-owner] (verdicts {} L [(challenge :cx ana :ox 0)]))
         (= [:not-her-challenge]
            (verdicts {} L [(assoc-in (challenge :cx ana :oc 0) [:starts 0 :holder] ben)]))
         (= [:taken :taken] (verdicts {} L [(challenge :c1 ana :oc 0) (challenge :c2 ben :oc 50)]))
         (every? (fn [t] (= (silence/timed-out? v/defaults (:started first-only) h3t :oc (at t))
                            (silence/timed-out? v/defaults (:started both) h3t :oc (at t))))
                 (range 0 301 10)))))

(defn- timed-out-by-the-last-challenge [opts started holds ownership now]
  (let [timer (:timer holds)
        person (:person (silence/seat holds ownership))]
    (boolean
     (and timer person
          (when-let [c (last (silence/open-challenges opts started ownership person))]
            (<= (+ (get-in c [:judged-at :time]) (:set-time timer) (:margin opts 0)) (:time now)))))))

;; ------------------------------------------- 7. when her time has run out

(defn- item [kind id holder t & [h]]
  (cond-> {:id id :kind kind :holder holder :place :fixed-path :judged-at (at t)}
    h (assoc :holds h)))

(def ^:private challenge-of-cy (item :challenge :c1 ana 0 {:against :oc}))

(def ^:private cases-7
  "[what, items after the lane's own, ended, now, timed out under
  :here-or-voice, timed out under :any-taken-act-on-the-fixed-path, holds]."
  [["no answer, at 99" [challenge-of-cy] #{} 99 false false h3t]
   ["no answer, at 100" [challenge-of-cy] #{} 100 true true h3t]
   ["an \"I am here\" of hers after it" [challenge-of-cy (item :here :h cy 30)] #{} 200 false false h3t]
   ["a voice of hers after it" [challenge-of-cy (item :voice :v cy 30 {})] #{} 200 false false h3t]
   ["a voice of hers after it, taken back" [challenge-of-cy (item :voice :v cy 30 {})] #{:v} 200 false false h3t]
   ["her own challenge of another after it"
    [challenge-of-cy (item :challenge :c2 cy 30 {:against :oa})] #{} 200 true false h3t]
   ["an \"I am here\" of hers before it" [(item :here :h cy 0) challenge-of-cy] #{} 100 true true h3t]
   ["another's \"I am here\"" [challenge-of-cy (item :here :h ben 30)] #{} 100 true true h3t]
   ["challenged again after her answer, at 159"
    [challenge-of-cy (item :here :h cy 30) (item :challenge :c2 ben 60 {:against :oc})] #{} 159 false false h3t]
   ["challenged again after her answer, at 160"
    [challenge-of-cy (item :here :h cy 30) (item :challenge :c2 ben 60 {:against :oc})] #{} 160 true true h3t]
   ["the timer off" [challenge-of-cy] #{} 1000 false false h3]])

(defn- check-7 []
  (every? (fn [[_ items ended now a b h]]
            (let [started (into (:started (lane h)) items)]
              (and (= a (silence/timed-out? (assoc v/defaults :answers :here-or-voice) started h :oc (at now)))
                   (= b (silence/timed-out? (assoc v/defaults :answers :any-taken-act-on-the-fixed-path)
                                            started h :oc (at now))))))
          cases-7))

(defn- answers-by-here-only [opts person item]
  (and (= person (:holder item))
       (case (:answers opts)
         :here-or-voice (contains? #{:here} (:kind item))
         :any-taken-act-on-the-fixed-path (= :fixed-path (:place item)))))

(defn- answers-never-by-any-act [opts person item]
  (and (= person (:holder item))
       (contains? #{:here :voice} (:kind item))))

;; ---------------------------------------------- 8. a removal by silence

(def ^:private h8
  "Weights 2, 2, 1, 3 with T 6, the timer at 100."
  (assoc (holds 6 (seat :oa ana 2) (seat :ob ben 2) (seat :od dee 1) (seat :oc cy 3))
         :timer {:set-time 100}))

(defn- removal-at
  "A challenge of cy at 0, the voices of `whos` at `t` for an owner act from
  :s0 to `h'` that ends `ends`, and that act at `t`."
  [h' ends whos t]
  (let [r (owner-act :r ana :s0 h' ends t)]
    (concat [(challenge :c1 ana :oc 0)] (voices :r whos :s0 r t) [r])))

(defn- check-8 []
  (let [L (lane h8)
        run8 (fn [h' ends whos t] (last (verdicts everyone-signed-in L (removal-at h' ends whos t))))
        removed (silence/after-removal h8 #{:oc})
        weights-of (fn [h] (map (juxt :ownership :weight) (:seats h)))]
    (and (= 5 (:T removed))
         (= [[:oa 2] [:ob 2] [:od 1]] (weights-of removed))
         ;; only owners whose time has run out, and only once it has
         (= :taken (run8 removed [:oc] [ana ben dee] 100))
         (= removed (:holds (v/current-owner-state
                             (end-of everyone-signed-in L (removal-at removed [:oc] [ana ben dee] 100)))))
         (= :not-backed (run8 removed [:oc] [ana ben dee] 99))
         (= :not-backed (run8 (silence/after-removal h8 #{:oc :od}) [:oc :od] [ana ben] 100))
         ;; the lower of T and the weight of those who remain, and no less
         (= :not-backed (run8 removed [:oc] [ana ben] 100))
         ;; T set to that number
         (= :not-backed (run8 (assoc removed :T 4) [:oc] [ana ben dee] 100))
         ;; no weight, no other ownership, no setting changed
         (= :not-backed (run8 (assoc removed :seats [(seat :oa ana 1) (seat :ob ben 3) (seat :od dee 1)])
                              [:oc] [ana ben dee] 100))
         (= :not-backed (run8 (update removed :seats conj (seat :oe eve 1)) [:oc] [ana ben dee] 100))
         (= :not-backed (run8 (assoc removed :timer nil) [:oc] [ana ben dee] 100)))))

(defn- removal-without-time-run-out [opts started holds holds' removed now]
  (silence/removal-shape? holds holds' removed))

;; ---------------------------------- 9. the two ways of the silence rule

(defn- rising [n lo]
  (if (zero? n) [[]] (for [w (range lo 6) more (rising (dec n) w)] (into [w] more))))

(def ^:private lawful-states-9
  "Two to five owners, weights of one to five as a rising list (every other
  order is a relabelling), and every T that makes the state lawful."
  (for [n (range 2 6)
        ws (rising n 1)
        T (range 1 (inc (reduce + ws)))
        :let [h {:seats (mapv (fn [i w] (seat i (keyword (str "person.p" i)) w)) (range n) ws)
                 :T T :timer nil :signatures false}]
        :when (v/lawful-state? v/defaults h)]
    h))

(defn- check-9 []
  (every? (fn [h]
            (let [all (silence/ownerships h)
                  wins? (:wins? v/defaults)]
              (every? (fn [removed]
                        (let [remaining (set/difference all removed)
                              after (silence/after-removal h removed)]
                          (if (empty? remaining)
                            (not (v/lawful-state? v/defaults after))
                            (and (v/lawful-state? v/defaults after)
                                 (every? #(= (silence/silence-wins? wins? h removed %)
                                             (silence/law-21-wins? h removed %))
                                         (subsets all))
                                 (or (< (count remaining) 2)
                                     (not-any? #(silence/silence-wins? wins? h removed #{%}) remaining))))))
                      (rest (subsets all)))))
          lawful-states-9))

(defn- silence-wins-without-all-who-remain [wins? holds removed voters]
  (let [remaining (set/difference (silence/ownerships holds) removed)]
    (boolean (wins? holds (set/intersection (set voters) remaining)))))

(defn- law-21-without-the-lower [holds removed voters]
  (<= (:T holds) (silence/weight-of (:seats (silence/after-removal holds removed)) (set voters))))

;; --------------------------------------------- 10. the named histories

(defn- weighted [T & weights]
  {:seats (mapv (fn [i w] (seat (inc i) (keyword (str "person.p" (inc i))) w)) (range) weights)
   :T T :timer nil :signatures false})

(defn- no-race? [h]
  (let [wins? (:wins? v/defaults)
        winning (filter #(wins? h %) (subsets (silence/ownerships h)))]
    (every? (fn [s] (every? (fn [s'] (seq (set/intersection s s'))) winning)) winning)))

(def ^:private histories-10
  "[the pair in `Pairs.lean`, what is asked, what the Lean answers]."
  [["theFloorOfOneIsNeeded"
    #(let [h (weighted 6 5 0 1)]
       [(silence/silence-wins? (:wins? v/defaults) h #{1} #{3}) (silence/law-21-wins? h #{1} #{3})])
    [false true]]
   ["theFloorOfOneIsNeeded (and the gate never holds that state)"
    #(v/unlawful v/defaults (weighted 6 5 0 1))
    :a-weight-below-1]
   ["severalAreRemovedInOneAct"
    #(let [h (weighted 5 2 2 2)]
       [(silence/silence-wins? (:wins? v/defaults) h #{3} #{1})
        (silence/silence-wins? (:wins? v/defaults) h #{2 3} #{1})])
    [false true]]
   ["aRaceAtFourOwnersOfOne" #(no-race? (weighted 2 1 1 1 1)) false]
   ["aRaceAtFourOwnersOfOne (the state is lawful)" #(v/lawful-state? v/defaults (weighted 2 1 1 1 1)) true]
   ["noRaceAtThreeOwnersOfTwo" #(no-race? (weighted 3 2 2 2)) true]])

(defn- check-10 []
  (every? (fn [[_ ask lean]] (= lean (ask))) histories-10))

;; ------------------------- 11. three histories the older laws let through

(def ^:private hold-of-dee
  {:id :h1 :kind :hold :holder dee :place :p5 :judged-at (at 0)})

(defn- check-11 []
  (let [L (lane h3)
        x (close :cl ana 50)
        ;; aVoiceSurvivesAChangeOfOwners
        keep-a (owner-act :s1 ben :s0 h3 [] 3)
        survives [(voice :va ana :s0 x 1) (voice :k1 ben :s0 keep-a 2) (voice :k2 cy :s0 keep-a 2) keep-a
                  (voice :vb ben :s1 x 4) x]
        ;; onePersonReachesTAlone
        twice-h (update h3 :seats conj (seat :oa2 ana 1))
        twice (owner-act :s1 ana :s0 twice-h [] 3)
        ;; noVoiceInAClosedLane, turned by law 20
        E (with-items L hold-of-dee)
        e (erase :er ana :p5 :h1 20)
        in-closed [(voice :c1 ana :s0 x 1) (voice :c2 ben :s0 x 1) x
                   (voice :e1 ana :s0 e 10) (voice :e2 ben :s0 e 10) e]]
    (and (= [:taken :taken :taken :taken :taken :not-backed] (verdicts {} L survives))
         (= [:taken :taken :unlawful-owner-state]
            (verdicts everyone-signed-in L (concat (voices :t [ana ben] :s0 twice 2) [twice])))
         (= :two-ownerships-for-one-person (v/unlawful v/defaults twice-h))
         (= [:taken :taken :taken :taken :taken :taken] (verdicts {} E in-closed))
         ;; the writer erases her own in the closed lane, with no voice
         (= :taken (last (verdicts {} E (concat (take 3 in-closed) [(erase :own dee :p5 :h1 20)])))))))

(def ^:private closed-word-as-written v/closed-word)

(defn- closed-word-no-voice
  "noVoiceInAClosedLane: a closed lane takes no voice."
  [ctx]
  (if (= :voice (:kind ctx)) ::no-voice (closed-word-as-written ctx)))

(defn- closed-word-by-what-the-voice-is-for
  "The reading before law 20's sixth pass (K293, K341): a closed lane takes
  a voice only for an act it would itself take, read inside the content."
  [{:keys [act kind judged] :as ctx}]
  (if (= :voice kind)
    (let [c (get-in (first (:starts act)) [:holds :agrees-to])]
      (if (v/only-takes-away? judged c) :voice ::a-voice-for-a-change))
    (closed-word-as-written ctx)))


;; --------------------------------------------------- 12. a closed lane

(defn- check-12 []
  (let [L (with-items (lane h3t) hold-of-dee)
        x (close :cl ana 1)
        hr (silence/after-removal h3t #{:oc})
        r (owner-act :r ana :s0 hr [:oc] 120)
        e (erase :er ana :p5 :h1 130)
        add-eve (owner-act :s9 ana :r (update hr :seats conj (seat :oe eve 1)) [] 140)
        timer (owner-act :s8 ana :r (assoc hr :timer {:set-time 5}) [] 140)
        upto-erase (concat [(voice :x1 ana :s0 x 1) (voice :x2 ben :s0 x 1) x]
                           [(challenge :ch ana :oc 10) (here :hb ben 11)]
                           (voices :r [ana ben] :s0 r 120) [r]
                           (voices :e [ana ben] :r e 130) [e])
        after-erase (concat (voices :a [ana ben] :r add-eve 140) [add-eve]
                            (voices :t [ana ben] :r timer 140) [timer])
        wide (merge everyone-signed-in
                    {:close-takes (into (:close-takes v/defaults) [:owner-act :voice])})
        closed-end (end-of everyone-signed-in L upto-erase)
        ;; law 20 (Q15): in a closed lane with no timer, the owners switch it
        ;; on by T; with T raised as well it is no longer only that (K182)
        L2 (lane h3w)
        x2 (close :cl2 ana 1)
        shut (concat (voices :y [ana ben] :s0 x2 1) [x2])
        on (owner-act :on ana :s0 (assoc h3w :timer {:set-time 9}) [] 5)
        on-and-T (owner-act :on ana :s0 (assoc h3w :timer {:set-time 9} :T 4) [] 5)
        shut-end (end-of everyone-signed-in L2 shut)
        ;; law 20 at the sixth pass (K293, K341): a closed lane takes any
        ;; voice, even one for an act that ends the owner state; the act is
        ;; what is judged when it lands
        ends-state (an-act :es ana :fixed-path 5 [] [:s0])
        ;; K321: the narrowing of a permission only takes away, so a closed
        ;; lane takes it; the ending of a row does not
        G (with-items shut-end {:id :g1 :kind :given :holder dee :place :p5 :judged-at (at 0)}
                      {:id :w1 :kind :row :holder dee :place :p5 :judged-at (at 0)})
        narrow (an-act :nw ana :p5 6 [{:id :nw :kind :narrowing :holder dee :src :g1}] [])
        end-row (an-act :er2 dee :p5 6 [] [:w1])]
    (and (= (repeat 6 :taken)
            (verdicts everyone-signed-in L2 (concat shut (voices :n [ana ben] :s0 on 5) [on])))
         (= [:taken :taken :timer-changes-after-close]
            (verdicts everyone-signed-in shut-end (concat (voices :n [ana ben] :s0 on-and-T 5) [on-and-T])))
         (= :taken (v/judge everyone-signed-in shut-end (her-tool {} shut-end (voice :ve ana :s0 ends-state 5))))
         (= :taken (v/judge everyone-signed-in G narrow))
         (= :closed (v/judge everyone-signed-in G end-row))
         (= (concat (repeat 13 :taken) [:closed :taken :taken :timer-changes-after-close])
            (verdicts everyone-signed-in L (concat upto-erase after-erase)))
         (v/closed? closed-end)
         (= hr (:holds (v/current-owner-state closed-end)))
         ;; with the input widened to take any owner act, the timer still
         ;; cannot change after close
         (= [:taken :taken :timer-changes-after-close]
            (verdicts wide closed-end (concat (voices :t [ana ben] :r timer 140) [timer]))))))

;; ---------------------------------------------------- 13. signing keys

(defn- add-key
  ([id who holder signed-by t] (add-key id who holder signed-by t true))
  ([id who holder signed-by t signed?]
   (assoc (an-act id who (signing-keys/keys-place holder) t
                  [{:id id :kind :signing-key :holder holder :holds {:signed-by signed-by}}] [])
          :signed? signed?)))

(defn- revoke
  "`who` revokes `key`, a key of `holder`, at `holder`'s keys' place."
  [id who holder key t]
  (an-act id who (signing-keys/keys-place holder) t [] [key]))

(def ^:private the-base
  {:started [{:id :b0 :kind :owner-state :place :fixed-path :replaces nil :holds h3 :judged-at (at 0)}]
   :ended #{}
   :reached {:fixed-path (at 0)}})

(def ^:private base-opts
  {:base? true :signed-in? #{ana ben cy eve} :holds-a-key? (constantly true)})

(defn- check-13 []
  (let [B the-base
        o base-opts
        k1 (add-key :k1 ana ana nil 1)
        kb (add-key :kb ben ben nil 1)
        r-by-ben (revoke :rv ben ana :k1 5)
        cases [;; a first key: only from its person, only by signing in, only once
               [o [k1] [:taken]]
               ;; every act on keys sits at her keys' place (K181)
               [o [(assoc k1 :place (signing-keys/keys-place ben))] [:not-at-her-keys]]
               [o [(assoc k1 :place :fixed-path)] [:not-at-her-keys]]
               [o [k1 (revoke :rv ana ben :k1 2)] [:taken :not-at-her-keys]]
               [o [k1 kb (an-act :rv ana (signing-keys/keys-place ana) 2 [] [:k1 :kb])]
                [:taken :taken :not-at-her-keys]]
               ;; every act on keys is signed by a key its sender holds, her
               ;; first key apart (law 32, K290)
               [o [k1 (assoc (revoke :rv ana ana :k1 2) :signed? false)] [:taken :not-signed-by-a-key-of-hers]]
               [o (let [r (revoke :rv ana ben :kb 5)]
                    (concat [k1 kb (revoke :ra ana ana :k1 2)] (voices :rv [ben cy] :b0 r 4) [r]))
                [:taken :taken :taken :taken :taken :not-signed-by-a-key-of-hers]]
               [o [(add-key :kx ben ana nil 1)] [:not-her-key]]
               [o [(add-key :kx bot bot nil 1)] [:not-a-person]]
               [o [(add-key :kx dee dee nil 1)] [:not-signed-in]]
               [o [k1 (add-key :k2 ana ana nil 2)] [:taken :not-a-first-key]]
               ;; a further key: only signed by a key she holds now
               [o [k1 (add-key :k2 ana ana :k1 2)] [:taken :taken]]
               [o [k1 (add-key :k2 ana ana :k1 2 false)] [:taken :not-signed-by-her-key]]
               [o [k1 (add-key :kb ben ben nil 1) (add-key :k2 ana ana :kb 2)] [:taken :taken :not-signed-by-her-key]]
               [o [k1 (revoke :rv ana ana :k1 2) (add-key :k2 ana ana :k1 3)] [:taken :taken :not-signed-by-her-key]]
               ;; revoked by its person, or by the base's owners by T, signed
               ;; by a key its sender holds
               [o [k1 (revoke :rv ana ana :k1 2)] [:taken :taken]]
               [o [k1 r-by-ben] [:taken :not-signed-by-a-key-of-hers]]
               [o [k1 kb r-by-ben] [:taken :taken :not-backed]]
               [o (concat [k1 kb] (voices :rv [ben cy] :b0 r-by-ben 4) [r-by-ben])
                [:taken :taken :taken :taken :taken]]
               [o (concat [k1] (voices :rv [ben cy] :b0 r-by-ben 4) [r-by-ben])
                [:taken :taken :taken :not-signed-by-a-key-of-hers]]
               ;; a person who holds no key
               [o [k1 (revoke :rv ana ana :k1 2) (add-key :k2 ana ana nil 3)] [:taken :taken :not-a-first-key]]
               [(assoc o :first-key-means :whenever-she-holds-none)
                [k1 (revoke :rv ana ana :k1 2) (add-key :k2 ana ana nil 3)] [:taken :taken :taken]]
               [(assoc o :first-key-means :whenever-she-holds-none)
                [k1 (add-key :k2 ana ana nil 3)] [:taken :not-a-first-key]]]]
    (every? (fn [[opts acts expected]] (= expected (verdicts opts B acts))) cases)))

;; --------------------------------------------------------- 14. the margin

(defn- check-14 []
  (let [L (lane (assoc h3 :timer {:set-time 10}))
        alone (silence/after-removal h3 #{:ob :oc})
        r (fn [n] (owner-act :r ana :s0 (assoc alone :timer {:set-time 10}) [:ob :oc] n))
        history (fn [c n] [(challenge :cb ana :ob c) (challenge :cc ana :oc c) (voice :va ana :s0 (r n) c) (r n)])]
    (every? (fn [[opts margin c n]]
              (= (if (<= (+ 10 margin) (- n c)) :taken :not-backed)
                 (last (verdicts opts L (history c n)))))
            (for [[opts margin] [[{} 0] [{:margin 0} 0] [{:margin 3} 3] [{:margin 7} 7]]
                  c [0 5]
                  n (range c (+ c 25))]
              [opts margin c n]))))

(defn- timed-out-without-margin [opts started holds ownership now]
  (let [timer (:timer holds)
        person (:person (silence/seat holds ownership))]
    (boolean
     (and timer person
          (some #(<= (+ (get-in % [:judged-at :time]) (:set-time timer)) (:time now))
                (silence/open-challenges opts started ownership person))))))

;; ------------------------- 15 and 16. a mark stands on her own ownership

(defn- standing-on
  "The act as sent, naming `ids` in `:stands` and nothing else: her tool
  does not fill it in."
  [act & ids]
  (assoc act :stands (set ids)))

(def ^:private cy-removed
  "The lane of `h3t` after an owner act that removed cy: :oc is ended and
  the current owner state :s1 has no seat for it."
  (-> (lane h3t)
      (with-items {:id :s1 :kind :owner-state :place :fixed-path :replaces :s0 :judged-at (at 5)
                   :holds (silence/after-removal h3t #{:oc})})
      (update :ended conj :oc)))

(defn- check-15 []
  (let [L (lane h3t)
        h (here :h cy 1)]
    (and
     ;; h326 of the harness: she holds a seat and names nothing
     (= :not-an-owner (v/judge {} L (standing-on h)))
     ;; the owner state alone, or another's ownership
     (= :not-an-owner (v/judge {} L (standing-on h :s0)))
     (= :not-an-owner (v/judge {} L (standing-on h :oa)))
     (= :not-an-owner (v/judge {} L (standing-on h :s0 :oa :ob)))
     ;; someone with no seat who names an owner's ownership
     (= :not-an-owner (v/judge {} L (standing-on (here :h dee 1) :oc)))
     ;; an ownership of hers that the current owner state no longer seats
     (= :not-an-owner (v/judge {} cy-removed (standing-on h :oc)))
     ;; her own, alone or beside the owner state
     (= :taken (v/judge {} L (standing-on h :oc)))
     (= :taken (v/judge {} L (standing-on h :s0 :oc))))))

(defn- check-16 []
  (let [L (lane h3t)
        c (challenge :c ana :oc 1)]
    (and
     (= :not-an-owner (v/judge {} L (standing-on c)))
     (= :not-an-owner (v/judge {} L (standing-on c :s0)))
     (= :not-an-owner (v/judge {} L (standing-on c :ob)))
     (= :not-an-owner (v/judge {} L (standing-on c :s0 :ob :oc)))
     (= :not-an-owner (v/judge {} L (standing-on (challenge :c dee :oc 1) :oa)))
     ;; removed, she names the ownership she held; ana stays an owner
     (= :not-an-owner (v/judge {} cy-removed (standing-on (challenge :c cy :oa 6) :oc)))
     (= :taken (v/judge {} cy-removed (standing-on (challenge :c ana :ob 6) :oa)))
     (= :taken (v/judge {} L (standing-on c :oa)))
     (= :taken (v/judge {} L (standing-on c :s0 :oa))))))

;; ------------------------ 17. a voice is used up by the act it lets through

(defn- used-by-whatever-it-agrees-to
  "`v/used-by` with the content not read: every voice the act stands on."
  [judged act]
  (into [] (comp (filter #(= :voice (:kind (v/item-of judged %))))
                 (remove #(contains? (:ended judged) %)))
        (:stands act)))

(defn- check-17 []
  (let [E (with-items (lane h3) hold-of-dee)
        ;; eve, no owner, erases dee's hold: it takes T (law 52), and ana's
        ;; and ben's voices let it through
        e (erase :er eve :p5 :h1 10)
        vs (voices :e [ana ben] :s0 e 5)
        before (end-of {} E vs)
        e* (her-tool {} before e)
        after (end-of {} E (concat vs [e]))
        ;; cy's voice for another act, named beside them
        other (voice :o cy :s0 (close :cl ana 50) 6)
        with-other (end-of {} before [other])
        e+ (update e* :stands conj :o)]
    (and (= [:taken :taken :taken] (verdicts {} E (concat vs [e])))
         (= #{:e-0 :e-1} (set (v/used-by before e*)))
         ;; once that act is taken, the voice counts for nothing more
         (every? #(contains? (:ended after) %) [:e-0 :e-1])
         (not-any? #(v/live-voice? v/defaults after (v/item-of after %)) [:e-0 :e-1])
         (empty? (v/used-by after e*))
         ;; nor can its owner take it back (K183)
         (= :not-live (v/judge {} after (take-back :tb ana :e-0 12)))
         ;; a voice for other content that the act names is not used
         (= #{:e-0 :e-1} (set (v/used-by with-other e+)))
         (not (contains? (:ended (v/take-act with-other e+)) :o)))))

(defn- seat-read-from-the-owner-state
  "The check as build C had it before run 5: her seat in the current owner
  state, whatever the act names."
  [{:keys [act holds]}]
  (some? (silence/seat-of-person holds (:sender act))))

(defn- voice-read-from-the-state-it-is-given-under
  "The check of a voice as build C had it before round 2 of run 5: her seat
  in the owner state it is given under, whatever the act names."
  [{:keys [opts act judged holds]}]
  (let [st (first (:starts act))
        under (v/item-of judged (get-in st [:holds :given-under]))]
    (some? (v/counts-for opts (or (:holds under) holds) st))))

(defn- with-the-check [a-var word f]
  {a-var (mapv (fn [[w c :as rule]] (if (= w word) [w f] rule)) @a-var)})

;; ----------------------------------------------------------------- the run

(defn- the-sentences []
  (sentence 1 "An owner state is lawful exactly when every weight and T are at least 1, the owners can reach T, with two or more owners none reaches T alone, and no person holds two ownerships."
            check-1
            (for [w [:not-a-person :a-weight-below-1 :T-below-1 :two-ownerships-for-one-person
                     :T-out-of-reach :one-owner-reaches-T-alone]]
              [(str "the rule " w) (dropping #'v/lawful-rules w)]))
  (sentence 2 "An owner act that names an owner state other than the current one is refused, so of the owner acts written against one state at most one is taken."
            check-2
            [["the check that the owner act names the current state"
              (dropping #'v/owner-act-checks :not-the-current-owner-state)]])
  (sentence 3 "An act that takes T is backed exactly when the owners whose live voices name its content reach T, each owner counted once."
            check-3
            [["each owner counted once" {#'v/backers (backers-copy (assoc all-rules :once? false))}]])
  (sentence 4 "A voice for other content, a voice of a party who is no owner in the state it was given under, and a second voice of the same owner each add nothing; a voice that says the ownership it was given from counts for that one, exactly while the current owner state seats it; a voice that names an owner state other than the current one is kept when it arrives (law 53), one that names no owner state is refused, and one that names no ownership of her own that the current owner state seats is refused (laws 53, 59)."
            check-4
            [["the voice names this content" {#'v/backers (backers-copy (assoc all-rules :same-content? false))}]
             ["an owner in the state it was given under" {#'v/backers (backers-copy (assoc all-rules :under-its-own-state? false))}]
             ["each owner counted once" {#'v/backers (backers-copy (assoc all-rules :once? false))}]
             ["the ownership a voice says it was given from"
              {#'v/speaks-for (let [f v/speaks-for] (fn [opts judged c voice] (f opts judged c (dissoc voice :src))))}]
             ["the check of the state a voice names on arrival" (dropping #'v/voice-checks :names-no-owner-state)]
             ["a voice stands on an ownership of hers that it names (act 1, voice on nothing)"
              (with-the-check #'v/voice-checks :not-an-owner voice-read-from-the-state-it-is-given-under)]])
  (sentence 5 "A voice is dead once the owner state it was given under is replaced, its owner can take it back before the act lands, and it cannot be lent; with each of the three settings turned, the check turns with it."
            check-5
            [["a voice dies with its state" {#'v/live-voice? live-voice-that-never-dies}]
             ["the setting that a voice can be taken back" (dropping #'v/taking-back-checks :cannot-be-taken-back)]
             ["the setting that a voice cannot be lent" {#'v/counts-for counts-for-lent-always}]])
  (sentence 6 "Only an owner may challenge, only another owner, and a challenge against an owner already challenged changes nothing."
            check-6
            [["only an owner challenges" (dropping #'silence/challenge-checks :not-an-owner)]
             ["only another owner" (dropping #'silence/challenge-checks :not-another-owner)]
             ["every open challenge counts, the first among them" {#'silence/timed-out? timed-out-by-the-last-challenge}]])
  (sentence 7 "An owner's time has run out exactly when a challenge against her has been open for the set time with no \"I am here\" and no voice of hers taken since; under the other value of the input, any taken act of hers on the fixed path answers too."
            check-7
            [["a voice of hers answers" {#'silence/answers? answers-by-here-only}]
             ["any taken act of hers answers, under the other value" {#'silence/answers? answers-never-by-any-act}]])
  (sentence 8 "A removal by silence removes only owners whose time has run out, needs the lower of T and the weight of those who remain, sets T to that number, and is refused if it changes a weight, another ownership or a setting."
            check-8
            [["only owners whose time has run out" {#'silence/removal-by-silence? removal-without-time-run-out}]
             ["T set to the lower number" (dropping #'silence/removal-rules :sets-T-to-the-lower-number)]
             ["no weight or other ownership changed" (dropping #'silence/removal-rules :keeps-every-other-seat-as-it-was)]
             ["no setting changed" (dropping #'silence/removal-rules :changes-no-setting)]])
  (sentence 9 "For two to five owners with weights of one to five and every T that makes the state lawful, the two ways of writing the silence rule pass the same acts, every removal leaves a lawful state, and none lets one remaining owner act alone while two or more remain."
            check-9
            [["all who remain win" {#'silence/silence-wins? silence-wins-without-all-who-remain}]])
  (sentence 10 "The named histories give the Lean's answers: weights 5, 0, 1 with T 6 (theFloorOfOneIsNeeded); weights 2, 2, 2 with T 5 (severalAreRemovedInOneAct); four owners of weight 1 with T 2 (aRaceAtFourOwnersOfOne); three owners of weight 2 with T 3 (noRaceAtThreeOwnersOfTwo)."
            check-10
            [["all who remain win" {#'silence/silence-wins? silence-wins-without-all-who-remain}]
             ["the lower of T and what remains" {#'silence/law-21-wins? law-21-without-the-lower}]])
  (sentence 11 "Three histories that the laws before the third pass let through are refused: a voice for a close that outlives a change of owners (aVoiceSurvivesAChangeOfOwners); one person with two ownerships who reaches T alone (onePersonReachesTAlone); and in a closed lane a voice for an erase by T is taken, where noVoiceInAClosedLane had it refused."
            check-11
            [["a voice dies with its state" {#'v/live-voice? live-voice-that-never-dies}]
             ["one ownership for one person" (dropping #'v/lawful-rules :two-ownerships-for-one-person)]
             ["a closed lane takes a voice" {#'v/closed-word closed-word-no-voice}]])
  (sentence 12 "A closed lane takes a challenge, an \"I am here\", any voice whatever it is for (law 20 at the sixth pass), an act that only takes away (each end of a kind whose ending only takes away, each start a narrowing of a permission), the removal itself, and the switching on of the silence timer by T; it takes no other change of its owners and no other change of the timer."
            check-12
            [["the close" (dropping #'v/last-checks :closed)]
             ["no change of the timer after close" (dropping #'v/owner-act-checks :timer-changes-after-close)]
             ["the switching on of the timer" {#'v/switches-the-timer-on? (constantly false)}]
             ["an end only takes away by its kind"
              {#'v/only-takes-away? (fn [_ a] (boolean (or (seq (:starts a)) (seq (:ends a)))))}]
             ["a narrowing only takes away"
              {#'v/only-takes-away? (fn [j a] (and (empty? (:starts a)) (boolean (seq (:ends a)))
                                                   (every? #(contains? v/ends-only-take-away (:kind (v/item-of j %))) (:ends a))))}]
             ["any voice, whatever it is for" {#'v/closed-word closed-word-by-what-the-voice-is-for}]])
  (sentence 13 "A first key is taken only from its person by signing in, a further key only when signed by a key she holds, and a key is revoked only by its person or by the base's owners by T; every act on a person's keys sits at her keys' place, and every revoke, whoever sends it, is signed by a key its sender holds; with the other value of the input, a person who holds no key gets a first key again."
            check-13
            [["only her own key" (dropping #'signing-keys/adding-checks :not-her-key)]
             ["only a first key by signing in" (dropping #'signing-keys/adding-checks :not-a-first-key)]
             ["a further key signed by one she holds" (dropping #'signing-keys/adding-checks :not-signed-by-her-key)]
             ["a key added at her keys' place" (dropping #'signing-keys/adding-checks :not-at-her-keys)]
             ["a key revoked at her keys' place" (dropping #'signing-keys/revoking-checks :not-at-her-keys)]
             ["a revoke signed by a key its sender holds" (dropping #'signing-keys/revoking-checks :not-signed-by-a-key-of-hers)]
             ["another's key revoked only by T" (dropping #'v/last-checks :not-backed)]])
  (sentence 14 "With the margin set, no owner is removed without enough voices before the set time and the margin have passed on the stamps; with the margin at 0 the rule is the law as written."
            check-14
            [["the margin" {#'silence/timed-out? timed-out-without-margin}]])
  (sentence 15 "An \"I am here\" is taken only when it stands on an ownership of her own that the current owner state seats, among the ids the act names (laws 21, 59): a seat of hers that the act does not name stands for nothing."
            check-15
            [["the ownership she stands on" (dropping #'silence/here-checks :not-an-owner)]
             ["read from what the act names, not from her seat"
              (with-the-check #'silence/here-checks :not-an-owner seat-read-from-the-owner-state)]])
  (sentence 16 "A challenge is taken only when it stands on an ownership of its sender's own that the current owner state seats, among the ids the act names (laws 21, 59): a seat of hers that the act does not name stands for nothing."
            check-16
            [["the ownership she stands on" (dropping #'silence/challenge-checks :not-an-owner)]
             ["read from what the act names, not from her seat"
              (with-the-check #'silence/challenge-checks :not-an-owner seat-read-from-the-owner-state)]])
  (sentence 17 "A voice is used up by the one act it lets through, whoever sends that act: once that act is taken the voice is ended with it and counts for nothing more, its owner can no longer take it back, and a voice the act names for other content is not used (law 53, Q13; the machine's usedBy, part (a))."
            check-17
            [["the voices a taken act uses up are ended with it" {#'v/used-by (fn [_ _] [])}]
             ["only a voice that agrees to the act" {#'v/used-by used-by-whatever-it-agrees-to}]]))

(defn -main
  "Runs the proof and exits: status 0 when every sentence passed and every
  red copy failed. It takes no argument."
  [& _]
  (the-sentences)
  (println)
  (println (str @passed " of 17 sentences PASSED; " @reds " red copies shown RED; "
                @failures " failures."))
  (shutdown-agents)
  (System/exit (if (and (zero? @failures) (= 17 @passed)) 0 1)))

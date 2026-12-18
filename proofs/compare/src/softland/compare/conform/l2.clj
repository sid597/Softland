(ns softland.compare.conform.l2
  "Level 2: whole histories through the step put together from the builds
  (`softland.compare.conform.join`) and through the machine's `run`, compared
  after every act: what the line said (judged, the same act again, or another
  thing under a used id; the verdict; for a refusal which function or refuser)
  and a digest of the state (the ids started, in order; the ids ended; the
  clock of each place).

  A history is compared up to its first difference. The acts after it rest on
  a state the two sides no longer share, and are counted, not compared. An act
  that is not built is counted by what was not built, and not compared."
  (:require [clojure.string :as str]
            [softland.compare.conform.d :as d]
            [softland.compare.conform.engine :as engine]
            [softland.compare.conform.gen :as g]
            [softland.compare.conform.join :as join]
            [softland.compare.conform.machine :as machine]
            [softland.compare.conform.text :as t]))

(defn- shape [a items]
  [(vec (map :kind (:starts a)))
   (vec (map #(or (:kind (g/by-id items %)) :none) (:ends a)))])

(declare cause-of)

(defn compare-history
  "The steps of one history and its first difference, or nil."
  [hc lean]
  (let [steps (join/run-history hc lean)
        first-diff (first (keep-indexed
                           (fn [i s]
                             (when-not (:not-built s)
                               (cond
                                 (not= (:lean s) (:build s)) (assoc s :i i :what :answer)
                                 (not= (:lean-digest s) (:build-digest s)) (assoc s :i i :what :state))))
                           steps))]
    {:steps steps :first first-diff}))

(defn diff-kind [hc d]
  (let [items (concat (:items hc) (mapcat :starts (:acts hc)))]
    (if (= :answer (:what d))
      [:answer (:lean d) (:build d) (shape (:act d) items)]
      [:state (:lean d) (shape (:act d) items)])))

(defn run-cases
  "Compares a batch of histories. Gives {:histories :acts :compared :same
  :not-built {what n} :after n :firsts [{:case :diff :kind}]}."
  [cases]
  (let [lean (machine/ask cases)]
    (reduce
     (fn [acc hc]
       (let [la (get lean (:name hc))
             _ (when (:error la) (throw (ex-info (str "the machine cannot read " (:name hc) ": " (:error la)) {})))
             {:keys [steps first]} (compare-history hc la)
             upto (if first (:i first) (count steps))
             nb (frequencies (keep :not-built (take (inc upto) steps)))]
         (-> acc
             (update :histories inc)
             (update :acts + (count steps))
             (update :compared + (count (remove :not-built (take upto steps))) (if first 1 0))
             (update :same + (count (remove :not-built (take upto steps))))
             (update :not-built #(merge-with + % nb))
             (update :after + (if first (- (count steps) upto 1) 0))
             (cond-> first (update :firsts conj {:case hc :diff first :kind (diff-kind hc first)
                                                  :cause (cause-of hc first steps)})))))
     {:histories 0 :acts 0 :compared 0 :same 0 :not-built {} :after 0 :firsts []}
     cases)))

;; ------------------------------------------------------------- smaller

(defn- renumber [hc]
  (assoc hc :acts (vec (map-indexed (fn [i a] (assoc a :n (inc i))) (sort-by :n (:acts hc))))))

(defn- smaller-histories
  "Histories one step smaller that end at the act that differs."
  [hc i]
  (let [acts (vec (take (inc i) (sort-by :n (:acts hc))))
        hc (renumber (assoc hc :acts acts))]
    (concat
     (for [j (range i)] (renumber (update hc :acts #(vec (concat (subvec % 0 j) (subvec % (inc j)))))))
     (let [named (set (concat (mapcat (fn [it] (keep it [:src :replaces])) (:items hc))
                              (mapcat (fn [a] (concat (:stands a) (:ends a) (mapcat #(keep % [:src :replaces]) (:starts a))))
                                      (:acts hc))))
           latest (:id (last (filter #(= :ownerstate (:kind %)) (:items hc))))]
       (for [k (range (count (:items hc)))
             :let [id (:id (nth (:items hc) k))]
             :when (not (or (named id) (= id latest)))]
         (-> hc (update :items #(vec (concat (subvec % 0 k) (subvec % (inc k)))))
             (update :ended (fn [e] (vec (remove #{id} e)))))))
     (for [k (range (count (:ended hc)))] (update hc :ended #(vec (concat (subvec % 0 k) (subvec % (inc k)))))))))

(defn shrink
  "The smallest history found for a first difference: it ends at the act that
  differs, and acts and items are taken out while the same kind of difference
  stays at its last act. `run` compares a batch (by default `run-cases`; a red
  run keeps only the differences that the builds themselves do not show)."
  ([x] (shrink x run-cases))
  ([{:keys [case diff kind]} run]
  (loop [hc (renumber (assoc case :acts (vec (take (inc (:i diff)) (sort-by :n (:acts case)))))) d diff rounds 0]
    (let [cands (vec (map-indexed (fn [k h] (assoc h :name (str (:name hc) "~" rounds "." k)))
                                  (smaller-histories hc (dec (count (:acts hc))))))
          r (when (and (seq cands) (< rounds 100)) (run cands))
          hit (when r (first (filter #(and (= kind (:kind %)) (= (:i (:diff %)) (dec (count (:acts (:case %))))))
                                     (:firsts r))))]
      (if hit
        (recur (:case hit) (:diff hit) (inc rounds))
        {:case hc :diff d :kind kind})))))

(defn print-first [{:keys [case diff kind] :as x} n label & [run]]
  (let [s (shrink x (or run run-cases))
        d (:diff s)]
    (println (str "  " label " " (pr-str kind) ": " n " histor" (if (= 1 n) "y" "ies") "; smallest:"))
    (println (str "    at act " (:n d) ": the machine says " (pr-str (:lean d)) ", the step says " (pr-str (:build d))))
    (when (= :state (:what d))
      (println (str "    state, the machine: " (:lean-digest d)))
      (println (str "    state, the step:    " (:build-digest d))))
    (doseq [l (t/case-lines (assoc (:case s) :questions [["run" "run"]]))] (println (str "      " l)))
    s))

;; -------------------------------------------------------- the histories

(defn pairs-cases []
  (t/parse-cases (machine/pairs-text)))

(defn- model-after
  "The line as the generator assumes it after `a`, as if it were taken."
  [line a]
  (-> line
      (update :items into (map #(assoc % :place (:place a) :stamp (:stamp a)) (:starts a)))
      (update :ended into (:ends a))
      (update :record conj {:act a :verdict :taken})))

(defn one-history [r i]
  (let [persons (vec (take (g/between r 2 3) (g/shuffle-with r [1 2 3 4])))
        others (vec (take (g/between r 0 1) (g/shuffle-with r [:agent.9 :reaction.7])))
        parties (vec (concat (map t/person persons) others))
        st (g/end-some r (g/lane-state r {:w {:given 2 :lent 1 :release 1 :row 3 :rule 1 :limit 1 :voice 2
                                              :challenge 1 :here 1 :owners 1 :hold 1}
                                          :n (g/between r 5 8) :parts [5 6] :persons persons
                                          :others others :time? true})
                       0.1)
        n (g/between r 8 14)
        acts (loop [k 1 line {:items (:items st) :ended (:ended st) :record []} out []]
               (if (< n k)
                 out
                 (let [a (g/flaw r (g/random-act r line {:n k :v (+ 900 k) :fresh (+ 600 (* 10 k)) :parties parties
                                                         :parts [5 6]})
                                 (:items line))]
                   (recur (inc k) (model-after line a) (conj out a)))))]
    {:name (str "h" i) :items (:items st) :ended (:ended st) :reached (g/clocks r (:items st))
     :policies [(g/policy r)] :acts acts :record [] :questions [["run" "run"]]}))

(defn generated-cases [seed acts]
  (let [r (g/rng seed)]
    (loop [i 0 total 0 out []]
      (if (<= acts total)
        out
        (let [h (one-history r i)] (recur (inc i) (+ total (count (:acts h))) (conj out h)))))))

;; --------------------------- the base's first acts, drawn (harness round 2)

(defn- road-b-template
  "The base's first four acts as the machine writes them (its own history
  `e4b-roadB4Twin`, from `machine pairs`): her first key, her seat and the
  base's first owner state, her voice for the way, the way. Its `content`
  lines (what the voice names) and its acts, by number."
  []
  (let [body (->> (str/split-lines (machine/pairs-text))
                  (drop-while #(not= % "case pairs/e4b-roadB4Twin")) rest (take-while #(not= % "end")))]
    {:contents (filter #(re-find #"^c(ontent|start) " %) body)
     :acts (group-by #(parse-long (second (str/split % #" "))) (filter #(re-find #"^a(ct|start) " %) body))}))

(defn- deploy-key-act
  "An act of the deploy's outcome by person `q`: one key for herself in her
  own record, signed with `key` or not."
  [n q key]
  (let [id (str "P.p" q "." (+ 700 n))]
    [(str "act " n " id=" id " who=p" q " way=0 at=0 key=" (or key "-") " place=rec" q
          " stamp=0.0.0 stands=- ends=- cause=- deploy=1")
     (str "astart " n " id=" id "#0 kind=key holder=p" q " pay=num/" (+ (* 10 q) (if (= 1 q) 2 1))
          " slot=- src=- hangs=0 replaces=-")]))

(def base-groups
  "The groups of drawn histories on the base's first acts, each counted on its
  own: the first acts alone (1 to 4 of them, then acts drawn as level 2 draws
  them), and three that ask the deploy's lock: a deploy act from another
  sender, one after a sign-in way was held, and the first acts on a lane's
  line (outside the base)."
  [[:first-acts "the base's first acts (1 to 4), then 0 to 2 drawn acts"]
   [:other-sender "the deploy's lock: a first key by another person after 1 to 4 first acts"]
   [:after-way "the deploy's lock: a deploy act of the first owner after the way was started"]
   [:outside "the deploy's lock: 1 to 4 first acts on a lane's line, outside the base"]])

(defn- base-history [r i tl]
  (let [group (g/pick r (mapv first base-groups))
        k (if (= :after-way group) 4 (g/between r 1 4))
        q (g/pick r [2 3 4])
        text (concat [(str "case b" i)]
                     (when (<= 3 k) (:contents tl))
                     [(if (= :outside group) (str "line lane" (g/between r 1 3)) "line base")]
                     (mapcat #(get (:acts tl) %) (range 1 (inc k)))
                     (case group
                       :other-sender (deploy-key-act (inc k) q nil)
                       :after-way (deploy-key-act (inc k) 1 11)
                       nil)
                     ["q run run" "end"])
        c (first (t/parse-cases (str/join "\n" text)))
        parties (mapv t/person [1 q])
        line0 (reduce model-after {:items [] :ended [] :record []} (sort-by :n (:acts c)))
        n0 (count (:acts c))
        m (if (= :first-acts group) (g/between r 0 2) 0)
        extra (loop [j 1 line line0 out []]
                (if (< m j)
                  out
                  (let [a (g/random-act r line {:n (+ n0 j) :v (+ 950 j) :fresh (+ 800 (* 10 j)) :parties parties
                                                :parts [5 6]})]
                    (recur (inc j) (model-after line a) (conj out a)))))]
    (assoc c :acts (into (vec (:acts c)) extra) :group group)))

(defn base-cases
  "Histories drawn from the base's first acts as the core judges them
  (`Reached.firstActs`, road (b)), each with its `:group`."
  [seed n]
  (let [r (g/rng (+ seed 23)) tl (road-b-template)]
    (mapv #(base-history r % tl) (range n))))

(defn run-all
  "Runs histories in batches and sorts the first differences by kind."
  [cases]
  (let [rs (map run-cases (partition-all 500 cases))
        total (reduce (fn [a b] (-> (merge-with (fn [x y] (if (map? x) (merge-with + x y) (if (vector? x) (into x y) (+ x y)))) a b)))
                      rs)
        kinds (reduce (fn [m f] (if (contains? m (:kind f)) (update-in m [(:kind f) :count] inc)
                                    (assoc m (:kind f) {:count 1 :first f})))
                      (array-map) (:firsts total))]
    (assoc total :kinds kinds)))

;; ------------------------------------------------------------- causes

(defn- line-before
  "The items and ended ids that the machine's own digest says the line held
  just before the act that differs."
  [hc d steps]
  (let [prev (when (pos? (:i d)) (nth steps (dec (:i d))))
        [_ s e] (when prev (re-matches #"started=(\S+) ended=(\S+) .*" (:lean-digest prev)))
        all (concat (:items hc) (mapcat (fn [a] (map #(assoc % :place (:place a)) (:starts a))) (sort-by :n (:acts hc))))
        ids (if s (set (t/parse-nats s)) (set (map :id (:items hc))))]
    {:items (vec (filter #(ids (:id %)) (vals (into (array-map) (map (juxt :id identity) all)))))
     :ended (if e (t/parse-nats e) (:ended hc))}))

(def causes
  "What a first difference of a whole run rests on, the first that fits, in
  this order. Each is the harness's reading of the smallest histories it was
  drawn from; a difference that fits none is `:other`. Where both sides
  refuse, the difference is one of order (`cause-of`) unless the step refuses
  in Backed what the machine lets through Backed, or the other way round."
  [[:sign-in "the sender signed in through a way the base does not hold at the act's own base point: the machine refuses it in Backed (laws 30 and 31); no build of B to F checks a sign-in, and since run 4 night N2 the step checks it itself (`join/signed-in?`, at the judging point), so a difference that fits this is one where the two read the policy at another point, or one asked before the sign-in"
    (fn [{:keys [a policies]}]
      (when (seq policies)
        (let [policy (nth policies (min (get-in a [:stamp :base] 0) (dec (count policies))))]
          (and (not (:deploy a)) (not (t/reaction? (:who a))) (not= :system (:who a))
               (not (some #{(:way a)} (:ways policy)))))))]
   ;; harness round 2: road (b)
   [:deploy "an act of the deploy's outcome (`deploy=1`, laws 16, 23, 31, 56): no build of B to F holds the deploy's lock; the step asks it itself (`join/signed-in?`, `join/first-seat?`), a stand-in for the store's door (brief A)"
    (fn [{:keys [a]}] (:deploy a))]
   [:draft-live "an agent in its draft stands on its lend of the base's right to make lanes (law 55): the machine's Live lets that id through, D's Live (the step's) refuses an id the lane has not started: D's own (K309, D's half)"
    (fn [{:keys [a d hc]}] (and (str/includes? (str (:build d)) "refused.live") (not (str/includes? (str (:lean d)) "refused.live"))
                                (d/draft-standing? hc a)))]
   [:making "the making of a lane: D refuses its first owner state, which names no state it replaces"
    (fn [{:keys [a]}] (some #(= :lane (:kind %)) (:starts a)))]
   [:persons-record "a kind of a person's record (a key): D's `:kinds` has no place for it"
    (fn [{:keys [a]}] (some #(#{:key :vault :maker} (:kind %)) (:starts a)))]
   [:self-lend "a lend or a release to its own sender: B refuses it, the machine takes it"
    (fn [{:keys [a]}] (some #(and (#{:lent :release} (:kind %)) (= (:who a) (:holder %))) (:starts a)))]
   [:release-to-agent "a release to an agent or a run: B takes it, the machine refuses it"
    (fn [{:keys [a]}] (some #(and (= :release (:kind %)) (not (t/reaction? (:holder %)))) (:starts a)))]
   [:lend-to-system "a lend to the system: the machine takes it, B refuses it (law 23)"
    (fn [{:keys [a]}] (some #(and (#{:lent :release} (:kind %)) (= :system (:holder %))) (:starts a)))]
   [:foreign-cite "the act stands on a right that its sender does not hold: the machine refuses it, no build reads what an act stands on for this"
    (fn [{:keys [a items]}] (some (fn [i] (when-let [it (g/by-id items i)]
                                            (and (#{:ownership :given :lent} (:kind it)) (not= (:who a) (:holder it)))))
                                  (:stands a)))]
   [:uncited-source "a give, a lend, a release or a row whose source is not among what the act stands on: the machine reads only what it stands on"
    (fn [{:keys [a]}] (some #(and (#{:given :lent :release :row} (:kind %)) (:src %) (not (some #{(:src %)} (:stands a))))
                            (:starts a)))]
   [:part-mismatch "a right whose part is not the part the act sits in: the machine compares the parts, B's form has no part apart from the place"
    (fn [{:keys [a]}] (some #(and (#{:given :lent :release} (:kind %)) (= :body (first (:payload %)))
                                  (not= (:place a) [:part (:part (second (second (:payload %))))]))
                            (:starts a)))]
   [:two-of-a-mark "an act that starts two voices, two \"I am here\"s or two challenges: C refuses it, the machine takes it (for a voice law 53 says it is an act of its own; for the others the laws do not say)"
    (fn [{:keys [a]}] (< 1 (count (filter #(#{:voice :here :challenge} (:kind %)) (:starts a)))))]
   [:uncited-ownership "an owner who does not stand on her ownership: the machine reads her standing (one owner, herself, write on a part, the see that `:replaces` needs) only from what the act stands on; B and C read it from the line"
    (fn [{:keys [a items ended]}]
      (let [own (some #(when (and (= :ownership (:kind %)) (= (:who a) (:holder %)) (not (some #{(:id %)} ended))) %) items)]
        (and own (not (some #{(:id own)} (:stands a)))
             (or (some #(#{:rule :limit :setting :challenge :here :voice} (:kind %)) (:starts a))
                 ;; a row: with `:replaces`, or where nothing she stands on lets her write on the part
                 (some #(and (= :row (:kind %))
                             (or (:replaces %)
                                 (not (some (fn [i] (when-let [it (g/by-id items i)]
                                                      (:write (g/right-of it (second (:place a))))))
                                            (:stands a)))))
                       (:starts a))
                 (and (empty? (:starts a)) (seq (:ends a)) (not (some #{99} (:ends a))))))))]
   [:voices-cited "an act that takes T whose cited voices are not exactly the live voices that agree to it: the machine counts only the voices cited, and none may be dead or for another act; C counts every live voice that agrees"
    (fn [{:keys [a d]}] (and (or (some #(= :ownerstate (:kind %)) (:starts a)) (some #{99} (:ends a)))
                             (not= (str/includes? (:lean d) "taken") (str/includes? (:build d) "taken"))))]
   [:replaces-blind "a row that names the row it replaces, from a sender who may not see the part: the machine refuses it in Backed (law 39: `:replaces` needs see); in the step only F's rule on a stale write reads the part, and not under the meaning \"never\""
    (fn [{:keys [a items ended]}]
      (and (some #(and (= :row (:kind %)) (:replaces %)) (:starts a))
           (not (some (fn [it] (and (= (:who a) (:holder it)) (g/standing? items ended (:id it))
                                    (:see (g/right-of it (second (:place a))))))
                      items))))]
   [:cause-chain "a stored reaction's act whose cause says a chain that is not one longer than its cause's: D's record keeps no chain, so D does not check it"
    (fn [{:keys [a hc]}]
      (when-let [c (:cause a)]
        (when-let [ca (some #(when (= (:act c) (:id %)) %) (:acts hc))]
          (not= (:depth c) (inc (or (some-> ca :cause :depth) 0))))))]
   [:count "a limit: the machine holds it against the rows, gives and lends that acts of the same root person started in the part (releases among them: `Kind.counted`), plus every item the act itself starts; F counts the acts done at levels 2 and 3, releases among them, one for each act"
    (fn [{:keys [d]}] (or (str/includes? (:lean d) "limit") (str/includes? (:build d) "limit")))]
   [:order "both refuse, in other words: the machine and the step ask their checks in another order"
    (fn [{:keys [d]}] (and (str/includes? (:lean d) "refused") (str/includes? (:build d) "refused")))]])

(defn cause-of
  "The first cause that fits. Where both sides refuse, under other names, the
  cause is `:order`, unless one side refuses in Backed and the other only in a
  refuser after it (policy, close, limit, rule): then a rule of Backed that
  one side holds and the other does not is the cause. The making of a lane
  and a person's record are named first: D refuses both before any other
  function is asked."
  [hc d steps]
  (let [{:keys [items ended]} (line-before hc d steps)
        a (:act d)
        x {:a a :items items :ended ended :policies (:policies hc) :d d :hc hc}
        word (fn [s] (last (str/split (str s) #"\.")))
        lw (word (:lean d))
        sw (word (:build d))
        later #{"policy" "close" "limit" "rule"}
        refused? (fn [s] (str/includes? (str s) "refused"))
        order? (and (= :answer (:what d)) (refused? (:lean d)) (refused? (:build d))
                    (not (and (= "backed" sw) (later lw)))
                    (not (and (= "backed" lw) (later sw))))]
    ;; K225: "order" is two sides asking the same checks in another order.
    ;; Run 4 night N2: the step now asks the sign-in (`join/signed-in?`), so it
    ;; is no longer named before order.
    (or (some (fn [[k _ f]] (when (and (#{:making :persons-record :draft-live} k) (f x)) k)) causes)
        (when order? :order)
        (some (fn [[k _ f]] (when (f x) k)) causes)
        :other)))

(defn cause-text [k] (or (some (fn [[k' text]] (when (= k k') text)) causes) "fits none of the causes the harness knows"))

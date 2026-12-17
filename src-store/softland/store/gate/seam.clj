(ns softland.store.gate.seam
  "The seam between the topology and the judge (`R4/H-design.md`, section
  3), as pure code over the record in memory
  (`softland.store.record.in-memory`).

  The frame is the same for every rules edition, in the order of the
  Lean's `Line.answer` (`proofs/Machine/Core.lean`):

    1. brief A's check of what arrived (`declaration/check`): the test of
       a stray first (the act id is the hash of its sender, its lane and
       her pick, and the sign-in names the sender), then the ceilings, the
       form. A stray is a row refused in the code's name and holds no id; a
       thing over a ceiling or of a wrong form is a row refused with its
       word and holds no id. The lane goes on. The rules of A's form
       (`act/rules`: an empty act, a cell named twice, a place that only the
       base has) are asked of an act that has the form, so an act that
       breaks one is judged: its id is held, the edition answers in the
       Lean's order, where Live and Backed come before the code, and the
       broken rules' words go into its row. It is never taken.
    2. the record of ids: an id held answers `[:again verdict]` when the
       same thing came (law 54's digest), else `[:used]`; neither is
       judged, and neither changes anything.
    3. the point (law 7): the later of the act's stamps and its place's
       clock, coordinate by coordinate; in the base the newest base point.
       A point whose base coordinate is ahead of this task's copy of the
       base, or whose rules edition the table does not hold, fails the
       record: it is never refused (section 5).
    4. the judge of the edition at the point, in rounds: `:needs` says the
       reads still wanted, the step reads them, until it wants none; then
       `:judge` gives the verdict and the effects. A read is one of three
       shapes (an entry; a run's entry at or below a number; a run's first
       or last n) or the base's copy at the point. The rounds stop at a
       ceiling (32 rounds, 1,024 reads, 256 entries of a run in one read),
       and the act is then refused in the code's name.
    5. the writes: the frame's own (a row of the line, the entry of the
       record of ids, the thing, the clock of a taken act's place) and the
       code's `writes` from the effects, the same for every edition.

  An edition is a value:

    {:edition n
     :needs  (fn [ctx have] -> reads)          the reads still wanted
     :judge  (fn [ctx have] -> {:verdict v :effects e :notes m})
     :copies (fn [ctx have effects] -> [[key value]])   the base only
     :pin    hex}                              the digest of its kept answers

  `ctx` is {:act :lane :base? :point :position :digest :broken}, `:broken`
  being the words of the rules of A's form that the act breaks. `have` is a
  map from a read to what it gave. The edition names no table."
  (:require [clojure.set :as set]
            [softland.store.act :as act]
            [softland.store.door.declaration :as declaration]
            [softland.store.door.digest :as digest]
            [softland.store.record.in-memory :as mem]))

;; ----------------------------------------------------------- the ceilings

(def ceilings
  "The seam's own ceilings (design section 7)."
  {:rounds 32 :reads 1024 :run-entries 256})

;; -------------------------------------------------------------- the reads

(defn read-one
  "What one read gives from the record, for `lane` at base point `p`."
  [record lane p [shape k n :as rd]]
  (case shape
    :entry (mem/entry record lane k)
    :at-or-below (mem/at-or-below (mem/run-of record lane k) n)
    :first (mem/first-n (mem/run-of record lane k) n)
    :last (mem/last-n (mem/run-of record lane k) n)
    :base (mem/copy-at record k p)
    (throw (ex-info "a read of no shape" {:read rd}))))

(defn- run-read-over? [[shape _ n]]
  (and (#{:first :last} shape) (< (long (:run-entries ceilings)) (long n))))

(defn judge-in-rounds
  "Runs an edition's judge against the record: `{:verdict :effects :notes
  :reads :rounds}`. Over a ceiling it is refused in the code's name."
  [record edition ctx]
  (loop [have {} rounds 0 reads 0]
    (let [wanted (vec (remove #(contains? have %) (distinct ((:needs edition) ctx have))))]
      (cond
        (empty? wanted)
        (assoc ((:judge edition) ctx have) :reads reads :rounds rounds)

        (or (<= (long (:rounds ceilings)) rounds)
            (< (long (:reads ceilings)) (+ reads (count wanted)))
            (some run-read-over? wanted))
        {:verdict [:refused :code] :effects {:starts [] :ends []} :notes {:why :reads-over-a-ceiling}
         :reads reads :rounds rounds}

        :else
        (recur (into have (map (fn [rd] [rd (read-one record (:lane ctx) (get-in ctx [:point :base]) rd)])) wanted)
               (inc rounds) (+ reads (count wanted)))))))

;; ------------------------------------------------------------- the point

(defn later-of [a b] (merge-with max a b))

(defn stamp-of
  "The door's stamps of an arrived act as a point."
  [arrived]
  {:base (:base-point arrived) :edition (:rules-edition arrived) :time (get arrived declaration/time-part)})

(defn point-of
  "Law 7: a part's point is a base point and a rules edition, the fixed
  path's also the door's time; each is the later of the act's stamp and the
  place's clock. In the base, the base point is the base's newest."
  [stamp reached place base? base-now]
  (let [coords (if (= [:fixed-path] place) [:base :edition :time] [:base :edition])
        p (later-of (select-keys stamp coords) (or reached {}))]
    (if base? (assoc p :base base-now) p)))

;; ----------------------------------------------------------- the writes

(defn- root-and-depth
  "The person at the root of a permission's chain of lends and its length,
  from the item it hangs on, as the judge read it."
  [it have]
  (let [src (when (:src it) (get have [:entry [:started (:src it)]]))]
    (if (and (:hangs it) src)
      {:root (or (:root src) (:holder src)) :depth (inc (long (or (:depth src) 0)))}
      {:root (:holder it) :depth 0})))

(defn- b-right
  "A right in the form B reads a narrowing's: see, write, a set to give."
  [r]
  {:part (:part r) :see (boolean (:see r)) :write (boolean (:write r))
   :give (if (:give r) #{:see :write :give} #{})})

(defn- narrower
  "What two narrowings of one permission leave: what both do (law 26)."
  [r1 r2]
  (merge-with (fn [x y] (if (set? x) (set/intersection x y) (and x y))) r1 r2))

(defn- num-of [it] (let [[pk [k n]] (:payload it)] (when (and (= :body pk) (= :num k)) n)))

(def clock-kinds
  "The kinds of act on the fixed path that law 21's clock tells apart (the
  Lean's `FixedAct`)."
  [:here :voice :challenge :owner-act :close :take-back :other])

(defn- clock-kinds-of
  "What an act on the fixed path was, as the clock reads it (the Lean's
  `fixedActsOf`): the kinds it starts and ends; `:other` for one of none."
  [starts ends have]
  (or (seq (distinct
            (concat (keep #(get {:here :here :voice :voice :challenge :challenge :ownerstate :owner-act} (:kind %)) starts)
                    (keep #(get {:voice :take-back :lane :close} (:kind (get have [:entry [:started %]]))) ends))))
      [:other]))

(defn clock-writes
  "The clock of law 21, for a taken act on the fixed path. Under `[:clock
  person kind]`: `:position`, her latest act of that kind (an act of hers is
  one she sent, D14), and `:challenge`, the earliest challenge against her
  after it. Her act clears the challenge of its kinds; a challenge enters
  each kind that holds none; a new ownership of hers clears them all (a
  challenge is against the ownership she held: laws 21, 26). So the entry of
  her latest act among any set of kinds holds the earliest challenge those
  kinds do not answer."
  [lane position {:keys [sender starts ends used place-of-act]} have]
  (when (= :fixed place-of-act)
    (let [challenges (for [it starts :when (= :challenge (:kind it))]
                       [(second (second (:payload it))) {:id (:id it) :holder (:holder it) :position position :time (get-in it [:stamp :time])}])
          seated (set (map :holder (filter #(= :ownership (:kind %)) starts)))
          did (when (= :person (act/party-kind sender)) (set (clock-kinds-of starts (remove (set used) ends) have)))]
      (for [p (distinct (concat (when did [sender]) seated (map first challenges)))
            k clock-kinds
            :let [was (get have [:entry [:clock p k]])
                  hers? (and (= p sender) (contains? did k))
                  kept (cond-> was
                         (or hers? (seated p)) (dissoc :challenge)
                         hers? (assoc :position position))
                  now (if-let [c (and (nil? (:challenge kept)) (some (fn [[q c]] (when (= p q) c)) challenges))]
                        (assoc kept :challenge c)
                        kept)]
            :when (not= was now)]
        [:entry lane [:clock p k] now]))))

(defn policy-writes
  "The base's policy as entries by piece, from what a taken act of the
  base started and ended: the live sign-in ways; the latest of each number;
  each person's live keys; whose each agent is, by each live record of it,
  `[person id]`, the first first; the rights to make lanes, each `[holder
  person id from]`: a person's own, or a lend of one to her
  agent, `from` being the right it is lent from, whose end ends it."
  [lane started ends have]
  (let [old (fn [k] (get have [:entry [:policy k]]))
        gone (keep #(get have [:entry [:started %]]) ends)
        of-kind (fn [k xs] (filter #(= k (:kind %)) xs))
        ways (when (or (seq (of-kind :signinway started)) (seq (of-kind :signinway gone)))
               [[:entry lane [:policy [:ways]]
                 ;; a way is named by its item's id: the sign-in's `:verifier`
                 (vec (distinct (concat (remove (set (map :id (of-kind :signinway gone))) (old [:ways]))
                                        (map :id (of-kind :signinway started)))))]])
        latest (for [[kind k] [[:lendmax [:maxlends]] [:cap [:cap]]]
                     it (take-last 1 (of-kind kind started))]
                 [:entry lane [:policy k] (num-of it)])
        lanesby (for [it (take-last 1 (of-kind :lanesby started))]
                  [:entry lane [:policy [:lanesbyright]] (boolean (some-> (num-of it) pos?))])
        key-persons (distinct (map :holder (concat (of-kind :key started) (of-kind :key gone))))
        keys (for [p key-persons]
               [:entry lane [:policy [:keys-of p]]
                (merge (apply dissoc (or (old [:keys-of p]) {}) (map :id (filter #(= p (:holder %)) (of-kind :key gone))))
                       (into {} (map (fn [it] [(:id it) (num-of it)])) (filter #(= p (:holder %)) (of-kind :key started))))])
        key-items (concat (for [it (of-kind :key started)]
                            [:entry lane [:policy [:key (:id it)]] {:holder (:holder it) :scheme :ed25519 :public (num-of it)}])
                          (for [it (of-kind :key gone)] [:entry lane [:policy [:key (:id it)]] :gone]))
        [claims unclaimed] [(of-kind :agentof started) (of-kind :agentof gone)]
        agents (for [x (distinct (map :holder (concat claims unclaimed)))]
                 [:entry lane [:policy [:agent x]]
                  (vec (concat (remove (fn [[_ id]] (some #(= id (:id %)) unclaimed)) (old [:agent x]))
                               (for [it claims :when (= x (:holder it))] [(second (:place it)) (:id it)])))])
        right-to-make? #(or (= :maker (:kind %)) (and (= :lent (:kind %)) (= [:body [:none]] (:payload %))))
        [made unmade] [(filter right-to-make? started) (filter right-to-make? gone)]
        makers (for [h (distinct (map :holder (concat made unmade)))]
                 [:entry lane [:policy [:makers h]]
                  (vec (concat (remove (fn [[_ _ id]] (some #(= id (:id %)) unmade)) (old [:makers h]))
                               (for [it made :when (= h (:holder it))]
                                 (if (= :maker (:kind it)) [h h (:id it)] [h (:root it) (:id it) (:src it)]))))])]
    (concat ways latest lanesby keys key-items agents makers)))

(defn writes
  "The puts into `entries`, `runs` and `index` from a taken act's effects,
  with the folds among them. One function of the code, used by every
  edition (design 3.2): an edition gives what is started and ended, and
  this says where each lands. `effects` is {:starts [item] :ends [id] :used
  [id] :counted-to person}, `:used` being those of the ends that the act used
  up and did not name; an item is {:id :kind :holder :place :payload :slot
  :src :hangs :replaces}. The frame adds `:sender`, `:place-of-act` and
  `:base?`."
  [lane position point effects have]
  (let [{:keys [starts ends counted-to]} effects
        started (for [[i it] (map-indexed vector starts)]
                  (merge it {:position position :index i :point point} (root-and-depth it have)))]
    (vec
     (concat
      (for [it started] [:entry lane [:started (:id it)] it])
      (for [id ends] [:entry lane [:ended id] position])
      ;; the latest of a slot
      (for [it started :when (some? (:slot it))]
        [:entry lane [:slot (:kind it) (:place it) (:slot it)] (:id it)])
      ;; the owner state's head; the lane's \"open\"
      (for [it started :when (= :ownerstate (:kind it))] [:entry lane [:owners] (:id it)])
      (for [it started :when (= :lane (:kind it))] [:entry lane [:open] (:id it)])
      ;; the lane's first owner state (law 55: whose draft it is)
      (when-let [it (and (nil? (get have [:entry [:first-state]])) (first (filter #(= :ownerstate (:kind %)) started)))]
        [[:entry lane [:first-state] (:id it)]])
      ;; the first item of the line, and whether the fixed path holds one
      (when (and (seq started) (nil? (get have [:entry [:first-item]])))
        [[:entry lane [:first-item] (:id (first started))]])
      (when (some #(= :fixed (:place %)) started) [[:entry lane [:fixed-held] true]])
      ;; the deploy's lock: whether the line has ever held a sign-in way
      (when (some #(= :signinway (:kind %)) started) [[:entry lane [:ways-ever] true]])
      ;; the items of a kind a party holds, in a run by position (her keys,
      ;; her rights by part, the ownerships)
      (for [[i it] (map-indexed vector started)]
        [:run lane [:held-by (:holder it) (:kind it)] (+ (* 1024 position) i) (:id it)])
      ;; the count of a person in a part (laws 43, 50) and the part's count
      (let [parts (frequencies (keep #(let [pl (:place %)] (when (and (vector? pl) (= :part (first pl))) pl)) started))]
        (concat
         (for [[pl _] parts] [:entry lane [:count pl] position])
         (when counted-to
           (for [[pl n] parts]
             [:entry lane [:person-count pl counted-to]
              (+ (long n) (long (or (get have [:entry [:person-count pl counted-to]]) 0)))]))))
      (clock-writes lane position effects have)
      ;; a permission's narrowings, as the right that is left (law 26)
      (for [it started :when (= :narrowing (:kind it))
            :let [prev (get have [:entry [:narrowed (:src it)]])
                  r (second (second (:payload it)))]]
        [:entry lane [:narrowed (:src it)]
         {:id (:id it) :holder (:holder it) :place (:place it)
          :right (if prev (narrower (:right prev) (b-right r)) (b-right r))}])
      ;; the rows of a cell, in the order they were written (law 39)
      (for [[i it] (map-indexed vector started) :when (= :row (:kind it))]
        [:run lane [:rows (:place it) (:slot it)] (+ (* 1024 position) i) {:id (:id it) :slot (:slot it) :replaces (:replaces it)}])
      ;; a row that another row replaces, and the last of a cell that replaces:
      ;; a row before it is no live row of the cell (laws 39, 43)
      (for [[i it] (map-indexed vector started) :when (and (= :row (:kind it)) (:replaces it))
            put [[:entry lane [:replaced (:replaces it)] (:id it)]
                 [:entry lane [:replacing (:place it) (:slot it)] (+ (* 1024 position) i)]]]
        put)
      ;; what an act counted to a person started in a part (laws 19, 43)
      (when counted-to
        (for [[i it] (map-indexed vector started)
              :let [pl (:place it)]
              :when (and (vector? pl) (= :part (first pl)) (#{:row :given :lent :release} (:kind it)))]
          [:run lane [:counted pl counted-to] (+ (* 1024 position) i) (:id it)]))
      ;; the base's policy, by its pieces (the base's gate only)
      (when (:base? effects) (policy-writes lane started ends have))
      ;; the index: a row at [part entity key] (law 14; the read path's)
      (for [it started :when (= :row (:kind it))
            :let [pl (:place it)]
            :when (and (vector? pl) (= :part (first pl)))]
        [:index lane (second pl) (:slot it) position (:id it)])))))

;; -------------------------------------------------------------- the step

(defn broken-rules
  "The words of every rule of `act/rules` that an act in its one form
  breaks, in their order."
  [arrived]
  (vec (keep (fn [[rule word]] (when-not ((get @#'act/rule-checks rule) arrived) word)) act/rules)))

(defn arrive
  "Brief A's check of what arrived, with the rules of its form told apart
  from the form: `{:stray word}`, `{:refuse word}`, or `{:ok arrived :broken
  words}`. The stray test, the ceilings, the form and the bounds on its
  values hold first, as A's check holds them; only an act that passes them
  all comes out with its broken rules."
  [thing]
  (let [checked (declaration/check thing)]
    (if-not (contains? (set (map second act/rules)) (:refuse checked))
      (cond-> checked (:ok checked) (assoc :broken []))
      (or (try
            (let [[verdict got] (act/as-shape declaration/shapes :arrived thing)
                  broken (when (not= :no verdict) (broken-rules got))]
              (when (seq broken)
                (when-let [arrived (:ok (#'declaration/with-texts got))]
                  {:ok arrived :broken broken})))
            (catch Throwable _ nil))
          checked))))

(defn- refused-row [lane position arrived word]
  [[:line lane position {:act-id (:act-id arrived) :verdict [:refused word] :who (:who arrived)}]])

(defn step
  "One arrival at a gate: `{:record :answer :puts :notes}`. `gate` is
  {:lane :base? :editions}: the lane this act is for, whether the gate is
  the base's, and the table of editions (a map from a number to an
  edition). The answer is `[:judged verdict]`, `[:again verdict]`,
  `[:used]`, `[:refused-unheld word]` for a stray or a thing of a wrong
  form (a row of the line, no id held; `:notes` says which: `:stray` or
  `:form`), or `[:fail why]` for a record the
  gate cannot judge yet (nothing written)."
  [record {:keys [lane base? editions]} thing]
  (let [position (mem/line-length record lane)
        checked (arrive thing)]
    (cond
      (:stray checked)
      (let [puts (refused-row lane position thing :code)]
        {:record (mem/apply-puts record puts) :answer [:refused-unheld :code] :puts puts
         :notes {:stray (:stray checked)}})

      (:refuse checked)
      (let [puts (refused-row lane position thing (:refuse checked))]
        {:record (mem/apply-puts record puts) :answer [:refused-unheld (:refuse checked)] :puts puts
         :notes {:form (:refuse checked)}})

      :else
      (let [arrived (:ok checked)
            broken (:broken checked)
            act-id (:act-id arrived)
            sent-digest (digest/hex-of thing)
            held (mem/held record lane act-id)]
        (if held
          {:record record :puts []
           :answer (if (= sent-digest (:digest held)) [:again (:verdict held)] [:used])}
          (let [place (:place arrived)
                reached (mem/entry record lane [:reached place])
                base-now (or (mem/entry record lane [:points]) 0)
                point (point-of (stamp-of arrived) reached place base? base-now)
                edition (get editions (:edition point))]
            (cond
              (and (not base?) (< (mem/copy-whole-to record) (long (:base point))))
              {:record record :puts [] :answer [:fail :ahead-of-the-copy]}

              (nil? edition)
              {:record record :puts [] :answer [:fail :edition-not-held]}

              :else
              (let [ctx {:act arrived :sent thing :lane lane :base? base? :point point :position position
                         :digest sent-digest :editions editions :broken broken}
                    judged (judge-in-rounds record edition ctx)
                    ;; whatever an edition answers, an act that breaks a rule of the form is not taken
                    judged (if (and (seq broken) (= :taken (:verdict judged)))
                             (assoc judged :verdict [:refused :code] :effects {:starts [] :ends []})
                             judged)
                    {:keys [verdict effects notes]} judged
                    taken? (= :taken verdict)
                    row (cond-> {:act-id act-id :verdict verdict :place place :point point
                                 :door-time (get arrived declaration/time-part) :who (:who arrived)
                                 :counted-to (:counted-to effects)}
                          (seq broken) (assoc :broken broken))
                    frame [[:line lane position row]
                           [:ids lane act-id {:digest sent-digest :verdict verdict :position position
                                              :place place :point point}]
                           [:things lane position arrived]]
                    moved (when taken?
                            (into [[:entry lane [:reached place] (later-of (or reached {}) point)]]
                                  (when (and base? (:adds-a-point? effects))
                                    [[:entry lane [:points] (inc (long base-now))]])))
                    have (:have notes)
                    code (when taken? (writes lane position point (assoc effects :place-of-act (:place-of-act notes) :base? base? :sender (:who arrived)) (or have {})))
                    new-point (inc (long base-now))
                    copies (when (and taken? base? (:adds-a-point? effects))
                             (cons [:copy :point new-point {:position position
                                                            :door-time (get arrived declaration/time-part)}]
                                   (concat
                                    (for [[t _ k v] code :when (and (= :entry t) (vector? k) (= :policy (first k)))]
                                      [:copy (second k) new-point v])
                                    (when (:copies edition)
                                      (for [[k v] ((:copies edition) ctx (or have {}) effects)]
                                        [:copy k new-point v])))))
                    puts (vec (concat frame moved code copies))]
                {:record (mem/apply-puts record puts) :answer [:judged verdict] :puts puts
                 :notes (assoc (dissoc notes :have) :reads (:reads judged) :rounds (:rounds judged))}))))))))

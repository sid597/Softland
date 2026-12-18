(ns softland.store.gate.seam
  "The seam between a gate's topology and the judge (`R4/H-design.md`,
  sections 3 and 4.1), as pure code. One arrival is driven by four calls:
  `begin`, then `reads` and `resume` until no read is wanted, then
  `outcome`. The walk of the module (`softland.store.module.walk`) drives
  them against a gate's tables, and `step` against the record in memory
  (`softland.store.record.in-memory`), so the two cannot decide apart.

  The frame is the same for every rules edition, in the order of the
  Lean's `Line.answer` (`proofs/Machine/Core.lean`):

    1. the lane. A thing with no usable lane, or for a lane of the other
       gate, has no line here: it is counted under its word, and nothing of
       it is kept.
    2. brief A's check of what arrived (`declaration/check`): the test of
       a stray first (the act id is the hash of its sender, its lane and
       her pick, and the sign-in names the sender), then the ceilings, the
       form. Each that fails is a row beside the line and holds no id. The rules
       of A's form (`act/rules`: an empty act, a cell named twice, a place
       that only the base has) are asked of an act that has the form, so an
       act that breaks one is judged: its id is held, the edition answers in
       the Lean's order, where Live and Backed come before the code, and the
       broken rules' words go into its row. It is never taken.
    3. the record of ids: an id held is answered from the record. Nothing
       is judged, no digest is taken and nothing is written (law 54).
    4. the point (law 7): the later of the act's stamps and its place's
       clock, coordinate by coordinate; in the base the newest base point.
       A point whose base coordinate is ahead of this task's copy of the
       base, or whose rules edition the table does not hold, writes nothing:
       the record waits and is never refused (section 5).
    5. the judge of the edition at the point, in rounds: `:needs` says the
       reads still wanted, until it wants none; then `:judge` gives the
       verdict and the effects. The rounds stop at `ceilings`, and the act
       is then refused in the code's name.
    6. the writes: the frame's own (a row of the line, the thing, the entry
       of the record of ids, the clock of a taken act's place) and the
       code's `writes` from the effects, the same for every edition. The
       folds say what they read by reading it: `writes` is run against what
       is at hand, each read it misses is made, and it is run again. So no
       edition has to know what a fold needs.
    7. the index, which only reads look at: `index-writes` for a taken act,
       worked out once the verdict's writes have all their reads, with reads
       of its own counted apart, so that one that throws or reads too much
       marks its parts stale and refuses nothing (law 14); and for a refused
       act the two entries by which it is found again (law 40).

  An edition or a fold that throws on an act refuses it in the code's name
  (`:why`): the throw depends on the act and the tables alone, so a second
  run gives it again, and a throw in a gate's event would end its worker, at
  each start anew. An error of the machine's own (`VirtualMachineError`) is
  let through. So is held what an edition gives the frame: a read of no form
  (`read-over?`) is refused before any read is made of it, an answer of the
  judge of no form (`an-answer`) is one that throws, and an edition's copies
  are made under the same guard before the act is settled.

  An edition is a value:

    {:edition n
     :needs  (fn [ctx have] -> reads)          the reads still wanted
     :judge  (fn [ctx have] -> {:verdict v :effects e :notes m})
     :copies (fn [ctx have effects] -> [[key value]])}  the base only

  Its fixture, acts and the digest of all that it makes of them, is the
  pins' proof's (`softland.store.pins-proof`).

  `ctx` is {:act :sent :lane :base? :point :position :digest-bytes
  :broken}, `:broken` being the words of the rules of A's form that the act
  breaks. `have` is a map from a read to what it gave. The edition names no
  table. Its reads are `[:entry k]`, `[:at-or-below k n]`, `[:first k n]`,
  `[:last k n]` and `[:base k]`, the base's copy at the point."
  (:require [clojure.set :as set]
            [softland.store.act :as act]
            [softland.store.door.additions :as additions]
            [softland.store.door.ceilings :as door-ceilings]
            [softland.store.door.declaration :as declaration]
            [softland.store.door.digest :as digest]
            [softland.store.door.ids :as ids]
            [softland.store.door.text :as text]
            [softland.store.record.in-memory :as mem]
            [softland.store.record.rows :as rows])
  (:import [clojure.lang ILookup]
           [java.nio ByteBuffer]))

;; ----------------------------------------------------------- the ceilings

(def ceilings
  "The seam's own ceilings (design section 7). `:rounds` and `:run-entries`
  are the page's. `:reads` is 8,192 where the page has 1,024: the page says
  that the number follows from brief A's ceilings, and an act that stands on
  as many ids as A lets it name costs two reads and more for each. At 1,024
  an act could count some 250 voices and replace some 250 rows.

  `:policy-list` is new: the most entries of one list of the base's policy
  (the sign-in ways; one person's live keys; the live records of one agent;
  one holder's rights to make lanes). Each is one value, written whole on
  every task when it changes, so without a bound one person could make each
  of her acts in the base dearer than the one before.

  `:index-rounds` and `:index-reads`, new with H4m: what the index of a
  taken act may read beside the act's own reads (law 14), the same numbers
  as the act's. Past them its parts are stale, and the act is taken."
  {:rounds 32 :reads 8192 :run-entries 256 :policy-list 256 :index-rounds 32 :index-reads 8192})

(def kept-weight
  "The heaviest refused act that a gate keeps beside its row, in the bytes
  of its one text (8 December; `softland.store.door.digest/weighed`): 32 MiB
  when its sender has standing of her own, 256 KiB when she has none, so
  that nobody makes a task hold large things by being refused. A taken act
  is kept whole whatever it weighs: A's ceilings hold it under 32 MiB."
  {:standing 33554432 :none 262144})

;; ---------------------------------------------------------- what can throw

(defn- guarded
  "What `f` gives, or `{::threw class-name}`."
  [f]
  (try (f)
       (catch VirtualMachineError e (throw e))
       (catch InterruptedException e (throw e))
       (catch Throwable e {::threw (.getName (class e))})))

(defn- threw? [x] (and (map? x) (contains? x ::threw)))

(def ^:private shapes-of-a-read #{:entry :at-or-below :first :last :base})

(defn- read-over?
  "A read of no shape, or of more of a run than the ceiling. A read is a
  vector, and the number of a read of a run is a whole number that a long
  holds: a gate's tables are read by a long (`softland.store.record.keys`),
  and anything else would throw there, past the seam (RH2 10)."
  [rd]
  (or (not (vector? rd))
      (let [[shape _ n] rd]
        (or (not (shapes-of-a-read shape))
            (and (#{:at-or-below :first :last} shape) (not (and (integer? n) (<= Long/MIN_VALUE n Long/MAX_VALUE))))
            (and (#{:first :last} shape) (not (<= 0 (long n) (long (:run-entries ceilings)))))))))

;; ------------------------------------------------------------- the point

(defn later-of [a b] (merge-with max a b))

(defn stamp-of
  "The door's stamps of an arrived act as a point. Longs, whatever width of
  number the thing came with: Rama's read of a run by a number finds nothing
  under an Integer (probe 1)."
  [arrived]
  {:base (long (:base-point arrived)) :edition (long (:rules-edition arrived)) :time (long (get arrived declaration/time-part))})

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
  "A right in the form B reads a narrowing's: its part, the one exact act it
  covers where it covers one (law 29), see, write, a set to give."
  [r]
  (cond-> {:part (:part r) :see (boolean (:see r)) :write (boolean (:write r))
           :give (if (:give r) #{:see :write :give} #{})}
    (:exact r) (assoc :exact (:exact r))))

(defn- narrower
  "What is left of the right `r1` once it is narrowed to `r2` (laws 25, 26;
  the machine's `Right.meet`): the narrower of the two covers, and each right
  that both have. Two covers that do not meet, two parts or two exact acts,
  leave the cover of `r1` with no right, and no narrowing after it gives one
  back."
  [r1 r2]
  (let [[one two] [(:exact r1) (:exact r2)]]
    (if (or (not= (:part r1) (:part r2)) (and one two (not= one two)))
      (assoc r1 :see false :write false :give #{})
      (cond-> {:part (:part r1) :see (and (:see r1) (:see r2)) :write (and (:write r1) (:write r2))
               :give (set/intersection (:give r1) (:give r2))}
        (or one two) (assoc :exact (or one two))))))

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
  base started and ended: the live sign-in ways, in the order they were
  added, and the word of each; the latest of each number,
  those the door paces by among them (laws 49, 55, 58); each person's live
  keys; whose each agent is, by each live record of it,
  `[person id]`, the first first; the rights to make lanes, each `[holder
  person id from]`: a person's own, or a lend of one to her
  agent, `from` being the right it is lent from, whose end ends it."
  [lane started ends have]
  (let [old (fn [k] (get have [:entry [:policy k]]))
        gone (keep #(get have [:entry [:started %]]) ends)
        of-kind (fn [k xs] (filter #(= k (:kind %)) xs))
        ways (when (or (seq (of-kind :signinway started)) (seq (of-kind :signinway gone)))
               (let [ended (set (map :id (of-kind :signinway gone)))
                     ;; a way is named by its item's id: the sign-in's `:verifier`
                     live (vec (distinct (concat (remove ended (old [:ways])) (map :id (of-kind :signinway started)))))
                     words (into (into {} (map (juxt :id :word)) (old [:ways-with-words]))
                                 (map (fn [it] [(:id it) (num-of it)])) (of-kind :signinway started))]
                 [[:entry lane [:policy [:ways]] live]
                  ;; the same ways in the form the door's read gives them, each with
                  ;; the word its piece was given (`softland.store.module.door-reads`):
                  ;; one entry, so that the read costs one seek more and not two
                  [:entry lane [:policy [:ways-with-words]] (mapv (fn [id] {:id id :word (get words id)}) live)]]))
        latest (for [[kind k] [[:lendmax [:maxlends]] [:cap [:cap]] [:lanespace [:pace]] [:doordistances [:distances]]]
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

(defn- part? [pl] (and (vector? pl) (= :part (first pl))))

(def counted-kinds
  "The kinds that a limit counts, in a part (laws 19, 43, 50; build F's
  table, `:counted`)."
  #{:row :given :lent :release})

(def persons-of-a-cell
  "How many persons a cell's live rows are kept apart for. The rows of more
  persons than that, in one cell since its last replacing write, stay in
  their persons' counts when the cell is replaced: a limit is never passed by
  what was not kept."
  256)

(defn- rows-into-parts [started] (filter #(and (= :row (:kind %)) (part? (:place %))) started))

(defn- at-of
  "How many taken acts with rows in it a part has had, this one among them:
  the `:at` of the rows that this one writes there."
  [have pl]
  (inc (long (or (get have [:entry [:count pl]]) 0))))

(defn cell-writes
  "What a cell comes to with each row written into it (laws 39, 43, 51), kept
  as one value, so that a write that replaces costs a gate one read and not
  one for each row of the cell: `[:cell place slot]` -> {:latest the id of its
  latest row, :held {person n}, how many live rows of it count to whom, :live
  [at ...] which of them the index shows, the oldest first, :beside how many
  there are}. The live rows are those from the last write on that replaced
  one. An act writes a cell once at most (A's rule `:cell-named-twice`)."
  [lane started have]
  (for [[cell its] (group-by (juxt :place :slot) (rows-into-parts started))
        :let [was (get have [:entry (into [:cell] cell)]) at (at-of have (first cell))]]
    [:entry lane (into [:cell] cell)
     (reduce (fn [was {:keys [id replaces to]}]
               (let [{:keys [held live beside]} (when-not replaces was) held (or held {})]
                 {:latest id
                  :held (if (and to (or (contains? held to) (< (count held) (long persons-of-a-cell)))) (update held to (fnil inc 0)) held)
                  :live (vec (take-last rows/rows-of-a-cell (conj (vec live) at)))
                  :beside (inc (long (or beside 0)))}))
             was its)]))

(defn count-writes
  "The count of a person in a part (laws 43, 50, 51), kept as a number, so
  that a limit costs a gate one read and not one for each thing she holds.
  Under `[:person-count part person]`: `:held`, her live rows, gives and
  releases there; `:lent`, her lends there that nobody has ended by name. A
  lend falls with what it hangs on, and nothing is written below an end, so
  the lends are in a run of their own, `[:counted part person]`, and whoever
  counts them looks at each."
  [lane position {:keys [starts ends counted-to]} have]
  (let [n-of (fn [i] (+ (* 1024 (long position)) (long i)))
        counts? (fn [it] (and (part? (:place it)) (counted-kinds (:kind it))))
        started (when counted-to (filter (fn [[_ it]] (counts? it)) (map-indexed vector starts)))
        gone (for [id ends
                   :let [it (get have [:entry [:started id]])]
                   :when (and it (:to it) (counts? it) (not= :row (:kind it)) (nil? (get have [:entry [:ended id]])))]
               it)
        moves (concat (for [[_ it] started] [[(:place it) counted-to] (if (:hangs it) :lent :held) 1])
                      (for [it gone] [[(:place it) (:to it)] (if (:hangs it) :lent :held) -1])
                      ;; the live rows of a cell that the act replaces in
                      (for [[_ it] started :when (and (= :row (:kind it)) (:replaces it))
                            [p n] (:held (get have [:entry [:cell (:place it) (:slot it)]]))]
                        [[(:place it) p] :held (- (long n))]))]
    (concat
     (for [[[pl p] ms] (group-by first moves)
           :let [was (or (get have [:entry [:person-count pl p]]) {:held 0 :lent 0})]]
       [:entry lane [:person-count pl p] (reduce (fn [m [_ k d]] (update m k #(max 0 (+ (long %) (long d))))) was ms)])
     (for [[i it] started :when (:hangs it)] [:run lane [:counted (:place it) counted-to] (n-of i) (:id it)])
     (for [it gone :when (:hangs it)]
       [:run lane [:counted (:place it) (:to it)] (+ (* 1024 (long (:position it))) (long (:index it))) nil]))))

(defn- permission? [it] (contains? #{:given :lent :release} (:kind it)))

(defn- right-in
  "The right that a permission or a narrowing says, or nil: a right to make
  lanes that is lent on says none."
  [it]
  (let [[pk [k r]] (:payload it)] (when (and (= :body pk) (= :right k)) r)))

(defn- number-of [it] (+ (* 1024 (long (:position it))) (long (:index it))))

(defn- sees-all-of-a-part? [it]
  (let [r (right-in it)] (and (#{:given :lent} (:kind it)) (:see r) (nil? (:exact r)))))

(defn- part-of-right [it] (if-let [p (:part (right-in it))] [:part p] (:place it)))

(defn holding-writes
  "What a party holds, in runs by position. `[:held-by party kind]`: her keys
  and leaves, the hands and records, and whatever is no permission. `[:holds
  party]`: her permissions in the lane. `[:sees party part]`: those among
  them that see that part whole, which is what a read asks for. A permission
  that is ended by name leaves both runs, so that nobody's run fills up with
  what was taken back; one that fell with what it hangs on stays in them,
  since nothing is written below an end, and whoever reads a run asks of each
  whether it stands."
  [lane started gone]
  (let [runs (fn [it] (cond-> [[:holds (:holder it)]] (sees-all-of-a-part? it) (conj [:sees (:holder it) (part-of-right it)])))]
    (concat
     (for [it started :when (and (not= :row (:kind it)) (not (permission? it)))]
       [:run lane [:held-by (:holder it) (:kind it)] (number-of it) (:id it)])
     (for [it started :when (permission? it) k (runs it)] [:run lane k (number-of it) (:id it)])
     (for [it gone :when (permission? it) k (runs it)] [:run lane k (number-of it) nil]))))

(defn rights-moved
  "The parts whose rights an act moves, and `:owners` when it moves the
  lane's: where it starts, ends or narrows a permission, and where it changes
  who owns."
  [starts gone have]
  (let [narrowed (keep #(when (= :narrowing (:kind %)) (get have [:entry [:started (:src %)]])) starts)]
    (distinct
     (concat (for [it (concat starts gone) :when (#{:ownership :ownerstate} (:kind it))] :owners)
             (for [it (concat (filter permission? (concat starts gone)) narrowed)
                   pl [(part-of-right it) (:place it)] :when (part? pl)]
               pl)))))

(defn rights-point
  "The rights point that a part's rows are written under by an act at
  `position`: the position of the last act that moved the rights of the part
  or the lane's owners, this one among them. An act of the owners is one
  entry and not one for each part, so it is the later of two."
  [position moved have pl]
  (if (some #{pl :owners} moved)
    position
    (max (long (or (get have [:entry [:rights-point pl]]) -1)) (long (or (get have [:entry [:rights-point :owners]]) -1)))))

(defn writes
  "The puts into `entries` and `runs` from a taken act's effects,
  with the folds among them. One function of the code, used by every
  edition (design 3.2): an edition gives what is started and ended, and
  this says where each lands. `effects` is {:starts [item] :ends [id] :used
  [id] :counted-to person}, `:used` being those of the ends that the act used
  up and did not name; an item is {:id :kind :holder :place :payload :slot
  :src :hangs :replaces}. The frame adds `:sender`, `:way` (the sign-in way
  she came through), `:place-of-act` and `:base?`.

  `have` answers `[:entry k]` and `[:last k n]` as the gate's tables hold
  them before the act. What it does not hold yet the frame reads, and runs
  this again: so every read here must be asked of `have`, and none may be
  asked only on one road and skipped in silence on another. A put of nil
  takes the key out."
  [lane position point effects have]
  (let [{:keys [starts ends counted-to sender way place-of-act]} effects
        started (for [[i it] (map-indexed vector starts)]
                  (cond-> (merge it {:position position :index i :point point} (root-and-depth it have))
                    (and counted-to (part? (:place it)) (counted-kinds (:kind it))) (assoc :to counted-to)))
        gone (keep #(get have [:entry [:started %]]) ends)]
    (vec
     (concat
      (for [it started] [:entry lane [:started (:id it)] it])
      (for [id ends] [:entry lane [:ended id] position])
      ;; the latest of a slot
      (for [it started :when (and (some? (:slot it)) (not= :row (:kind it)))]
        [:entry lane [:slot (:kind it) (:place it) (:slot it)] (:id it)])
      ;; the owner state's head; the lane's \"open\"
      (for [it started :when (= :ownerstate (:kind it))] [:entry lane [:owners] (:id it)])
      (for [it started :when (= :lane (:kind it))] [:entry lane [:open] (:id it)])
      ;; the lane's first owner state (law 55: whose draft it is)
      (when-let [it (first (filter #(= :ownerstate (:kind %)) started))]
        (when (nil? (get have [:entry [:first-state]])) [[:entry lane [:first-state] (:id it)]]))
      ;; the first item of the line, and whether the fixed path holds one
      (when (seq started)
        (when (nil? (get have [:entry [:first-item]])) [[:entry lane [:first-item] (:id (first started))]]))
      (when (some #(= :fixed (:place %)) started) [[:entry lane [:fixed-held] true]])
      ;; the deploy's lock: whether the line has ever held a sign-in way
      (when (some #(= :signinway (:kind %)) started) [[:entry lane [:ways-ever] true]])
      (holding-writes lane started gone)
      ;; the fence of a live read: when a part's rights last moved
      (for [what (rights-moved started gone have)] [:entry lane [:rights-point what] position])
      ;; a part's count: how many acts with rows in it were taken
      (for [pl (distinct (map :place (rows-into-parts started)))] [:entry lane [:count pl] (at-of have pl)])
      (count-writes lane position effects have)
      (clock-writes lane position effects have)
      ;; a permission's narrowings, as the right that is left (law 26): each
      ;; narrows what those before it left, the first what the permission says,
      ;; and those of one act go in their order
      (for [[of its] (group-by :src (filter #(= :narrowing (:kind %)) started))
            :let [from (or (:right (get have [:entry [:narrowed of]]))
                           (some-> (right-in (get have [:entry [:started of]])) b-right))
                  it (last its)]]
        [:entry lane [:narrowed of]
         {:id (:id it) :holder (:holder it) :place (:place it)
          :right (reduce narrower (concat (when from [from]) (map (comp b-right right-in) its)))}])
      (cell-writes lane started have)
      ;; the base's policy, by its pieces (the base's gate only)
      (when (:base? effects) (policy-writes lane started ends have))
      ;; who has signed in, by the base's own record (laws 16, 30): a taken act
      ;; of hers in her own record, through a way that lives; or at deploy, when
      ;; no way lives yet, the key of the base's first owner there
      (when (and (:base? effects) (= [:rec sender] place-of-act) (some? way)
                 (or (not= :deploy way) (some #(= :key (:kind %)) started)))
        (when (nil? (get have [:entry [:policy [:came-in sender]]])) [[:entry lane [:policy [:came-in sender]] true]]))))))

(defn index-writes
  "The puts into the index from a taken act's effects: each row it writes into
  a part, at `[part entity key]` (laws 14, 34), and out of the live run each
  that it takes the place of. `softland.store.record.rows` says the two runs
  and the row. It takes what `writes` takes and reads in the same way."
  [lane position _point {:keys [starts ends sender door-time]} have]
  (let [moved (rights-moved starts (keep #(get have [:entry [:started %]]) ends) have)]
    (vec
     (mapcat
      (fn [{:keys [place slot replaces] :as it}]
        (let [at (at-of have place)
              was (get have [:entry [:cell place slot]])
              ;; as `cell-writes` keeps them
              left (if replaces (:live was) (drop-last (dec (long rows/rows-of-a-cell)) (:live was)))
              row (rows/row it {:at at :rights (rights-point position moved have place) :who sender :time door-time
                                :beside (if replaces 1 (inc (long (or (:beside was) 0))))})]
          (concat (for [old left] [:index lane [:live (second place)] (rows/row-key slot old) nil])
                  [[:index lane [:live (second place)] (rows/row-key slot at) row]
                   [:index lane [:ever (second place)] (rows/row-key slot at) (rows/with-no-text row)]])))
      (rows-into-parts starts)))))

(def ^:private position-text "A position as a key of the index, in the order of the line." (partial format "%019d"))

(defn refused-key "The key of a refused act in the two runs that `refused-index` writes." [position] (position-text (long position)))

(defn- refused-index
  "The entries by which a refused act is found again (law 40): among all that
  the lane refused, and among what this sender was refused."
  [lane position who act-id]
  (for [k [[:refused] [:refused who]]] [:index lane k (refused-key position) act-id]))

(defn- stale-index
  "What stands in the index of each part whose fold threw: a mark, and the
  act's own rows are in the judge's tables all the same (law 14)."
  [lane starts]
  (for [pl (distinct (map :place (rows-into-parts starts)))] [:index lane [:stale (second pl)] "" true]))

(defn- folded
  "One of the two functions above against what is at hand: `[puts missing]`,
  the reads that it asked for and that nobody has made yet."
  [f lane position point effects have]
  (let [missing (volatile! (transient []))
        asks (reify ILookup
               (valAt [this rd] (.valAt this rd nil))
               (valAt [_ rd other]
                 (let [v (get have rd ::not-read)]
                   (if (identical? ::not-read v)
                     (do (vswap! missing conj! rd) other)
                     (if (nil? v) other v)))))
        puts (f lane position point effects asks)]
    [puts (vec (distinct (persistent! @missing)))]))

;; ------------------------------------------------------- what arrives

(defn broken-rules
  "The words of every rule of `act/rules` that an act in its one form
  breaks, in their order."
  [arrived]
  (vec (keep (fn [[rule word]] (when-not ((get @#'act/rule-checks rule) arrived) word)) act/rules)))

(defn arrive
  "Brief A's check of what arrived, with the rules of its form told apart
  from the form: `{:stray word}`, `{:refuse word}`, or `{:ok arrived :broken
  words}`. The stray test, the ceilings, the form and the bounds on its
  values hold first; only an act that passes them all comes out with its
  broken rules. A's check asks the rules before the bounds on the values, so
  of an act that breaks both it says the rule. Here the bound is the word:
  it is what tells `refused-unheld` to make no digest of the thing."
  [thing]
  (let [checked (declaration/check thing)]
    (if-not (contains? (set (map second act/rules)) (:refuse checked))
      (cond-> checked (:ok checked) (assoc :broken []))
      (or (try
            (let [[verdict got] (act/as-shape declaration/shapes :arrived thing)
                  broken (when (not= :no verdict) (broken-rules got))]
              (when (seq broken)
                (let [texted (#'declaration/with-texts got)]
                  (cond-> texted (:ok texted) (assoc :broken broken)))))
            (catch Throwable _ nil))
          checked))))

(defn lane-of
  "The lane a thing names, when it is one; nil for anything else."
  [thing]
  (let [lane (try (when (map? thing) (get thing :lane)) (catch Throwable _ nil))]
    (when (uuid? lane) lane)))

(defn- no-line-here
  "The word of a thing that has no line at this gate, or nil: it names no
  lane, or a lane whose acts go to the other gate."
  [base? thing]
  (let [lane (lane-of thing)]
    (cond (nil? lane) :no-lane
          (not= (boolean base?) (= :microbatch (additions/depot-at-making lane))) :lane-of-the-other-gate)))

(def ^:private over-words
  "The words of a thing over a ceiling of one thing, those on the bytes of its
  values' texts among them. `:malformed` is the form's word too, so it says
  nothing by itself."
  (-> (set (vals door-ceilings/refusal-words))
      (conj :value-too-large-for-the-store :act-too-large-for-the-store)
      (disj :malformed)))

(defn- walked-whole?
  "Whether the ceilings let the thing be walked to its end, so that a digest
  of it costs no more than they allow."
  [word thing]
  (and (not (over-words word))
       (or (not= :malformed word)
           (nil? (door-ceilings/over (apply dissoc thing declaration/stamp-parts))))))

;; ------------------------------------------------- one arrival, in stages

(defn- done [state outcome] (assoc state :stage :done :wanted [] :outcome outcome))

(defn- want [state stage wanted]
  (assoc state :stage stage :wanted (vec wanted)))

(defn- number-of-a-row
  "A Long made from a row alone, the same whenever the thing is run."
  [row]
  (.getLong (ByteBuffer/wrap (digest/digest [row]))))

(defn- refused-unheld
  "A thing that is no act: a stray of this lane, or a thing over a ceiling
  or of a wrong form. It holds no id and has no position in the line: its
  row goes into a run of the lane's beside the line, `[:refused-unheld]`.

  The row's number is made from the row and not counted. After a worker went
  down Rama runs again what it had not checkpointed, with its rows already
  committed. An act is then found by its id; this thing has none, and a
  number counted up would give it a second row and move every later position
  of the line, so that a second run gave other tables. Two arrivals with
  the same act id, sender, time, word and digest have one row.

  Nothing of the thing is kept but an act id that is one, a sender that is
  one and the word; of a wrong form also its digest, and an entry under its
  act id by which its sender reads the word."
  [{:keys [thing lane checked] :as state}]
  (let [stray (:stray checked)
        word (if stray :code (:refuse checked))
        act-id (let [x (:act-id thing)] (when (uuid? x) x))
        hex (when (and (nil? stray) (walked-whole? word thing)) (digest/hex-of thing))
        row (cond-> {:act-id act-id :verdict [:refused word] :who (declaration/usable-who thing)
                     :door-time (declaration/usable-time thing)}
              stray (assoc :stray stray)
              hex (assoc :digest hex))]
    (done state {:answer [:refused-unheld word]
                 :puts (cond-> [[:run lane [:refused-unheld] (number-of-a-row row) row]]
                         (and hex act-id) (conj [:entry lane [:form act-id] {:word word :digest hex :time (:door-time row)}]))
                 :copies [] :notes (if stray {:stray stray} {:form word})})))

(defn begin
  "One arrival at a gate. `gate` is {:base? :editions}: whether it is the
  base's, and the table of editions."
  [{:keys [base? editions]} thing]
  (let [state {:base? (boolean base?) :editions editions :thing thing :lane (lane-of thing) :have {} :rounds 0 :asked 0}]
    (if-let [word (no-line-here base? thing)]
      (done state {:answer [:stray word] :puts [[:stray word]] :copies [] :notes {:stray word}})
      (let [checked (arrive thing)
            state (assoc state :checked checked)]
        (if (:ok checked)
          (want state :held [[:held (:act-id (:ok checked))]])
          (refused-unheld state))))))

(defn reads
  "The reads wanted now; none when the arrival has its outcome. Beside the
  judge's shapes there are four of the frame: `[:held act-id]`,
  `[:line-end]`, the number after the line's last, `[:whole]`, the last base
  point this task's copy holds, and `[:copy k p]`, which an edition's
  `[:base k]` becomes: no edition names a point."
  [{:keys [wanted ctx]}]
  (mapv (fn [[shape k :as rd]] (if (= :base shape) [:copy k (get-in ctx [:point :base])] rd)) wanted))

(defn keeps-its-turn?
  "Whether what an arrival that has only begun comes to depends on what its
  lane was sent before it. A stray and a thing refused for its form do not:
  they are through at once."
  [begun]
  (boolean (seq (reads begun))))

(declare next-round next-fold)

(defn- code-refuses [why]
  {:verdict [:refused :code] :effects {:starts [] :ends []} :notes why})

(defn- an-answer
  "The judge's answer, when it has the form the frame reads: a map whose
  verdict is `:taken` or `[:refused word]`, whose effects and notes are maps
  or nil. Any other throws, under the guard: an answer of no form is the
  judge's failing as a throw is, and the frame would otherwise throw on it
  past the seam, or keep a verdict that is none."
  [judged]
  (let [{:keys [verdict effects notes]} (when (map? judged) judged)]
    (if (and (map? judged)
             (or (= :taken verdict) (and (vector? verdict) (= 2 (count verdict)) (= :refused (first verdict)) (keyword? (second verdict))))
             (or (nil? effects) (map? effects))
             (or (nil? notes) (map? notes)))
      judged
      (throw (ex-info "an answer of the judge of no form" {})))))

(defn- over-a-ceiling?
  "Whether `wanted`, after what was spent, passes the ceilings of `rounds`
  and `reads` (keys of `ceilings`), or holds a read that passes its own."
  [{:keys [rounds asked]} wanted [most-rounds most-reads]]
  (or (<= (long (get ceilings most-rounds)) (long rounds))
      (< (long (get ceilings most-reads)) (+ (long asked) (count wanted)))
      (some read-over? wanted)))

(defn- standing-of-hers?
  "She names, among what she stands on, an item of this lane that is hers
  and that nobody has ended."
  [{:keys [ctx have]}]
  (boolean (some (fn [id] (let [it (get have [:entry [:started id]])]
                            (and it (= (get-in ctx [:act :who]) (:holder it)) (nil? (get have [:entry [:ended id]])))))
                 (get-in ctx [:act :stands-on]))))

(defn- point-made?
  "A taken act of the base that makes a point: the frame copies it to every
  task, with the edition's copies."
  [{:keys [base? judged]}]
  (boolean (and (= :taken (:verdict judged)) base? (:adds-a-point? (:effects judged)))))

(defn- edition-copies
  "What the edition copies to every task of an act that makes a point, as
  `[k v]` pairs, or `{::threw class}`: made under the guard, before the act
  is settled, so that a throw refuses it (RH2 10)."
  [{:keys [edition ctx have judged] :as state}]
  (if (and (point-made? state) (:copies edition))
    (guarded #(mapv (fn [[k v]] [k v]) ((:copies edition) ctx have (:effects judged))))
    []))

(defn- settled
  "The outcome of a judged act: the record's rows, and for a taken act the
  code's."
  [{:keys [ctx lane checked reached judged thing weighed base-now rounds asked copied] :as state} code]
  (let [arrived (:ok checked)
        {:keys [act-id place who]} arrived
        {:keys [verdict notes counted-to]} judged
        {:keys [point position]} ctx
        taken? (= :taken verdict)
        broken (:broken ctx)
        {:keys [weight hex]} weighed
        bound (long (if (standing-of-hers? state) (:standing kept-weight) (:none kept-weight)))
        not-kept (when-not taken? (cond (keyword? weight) weight (< bound (long weight)) :too-heavy))
        ;; what a reader of the refusal is told beside the word
        why (select-keys notes [:why :threw :limit])
        makes-a-point? (point-made? state)
        new-point (when makes-a-point? (inc (long base-now)))
        door-time (get arrived declaration/time-part)]
    (done state
          {:answer [:judged verdict]
           :puts (-> [[:line lane position (cond-> (merge {:act-id act-id :verdict verdict :place place :point point
                                                           :door-time door-time :who who :counted-to counted-to :weight weight}
                                                          why)
                                             (seq broken) (assoc :broken broken)
                                             not-kept (assoc :not-kept not-kept))]]
                     (into (when-not not-kept [[:things lane position thing]]))
                     (conj [:ids lane act-id (merge {:digest hex :verdict verdict :position position :place place :point point :time door-time} why)])
                     (into (when taken? [[:entry lane [:reached place] (later-of (or reached {}) point)]]))
                     (into (when makes-a-point? [[:entry lane [:points] new-point]]))
                     (into (when-not taken? (refused-index lane position who act-id)))
                     (into code))
           :copies (if-not makes-a-point?
                     []
                     (-> [[:copy :point new-point {:position position :door-time door-time}]]
                         (into (for [[t _ k v] code :when (and (= :entry t) (vector? k) (= :policy (first k)))]
                                 [:copy (second k) new-point v]))
                         (into (for [[k v] copied] [:copy k new-point v]))))
           :notes (assoc (dissoc notes :have) :reads asked :rounds rounds :index-reads (:index-asked state 0))})))

(defn- verdict-in
  "The edition has answered. Whatever it answers, an act that breaks a rule
  of the form is not taken. A taken act's folds are next."
  [{:keys [ctx] :as state} judged]
  (let [judged (cond (threw? judged) (code-refuses {:why :the-judge-threw :threw (::threw judged)})
                     (and (seq (:broken ctx)) (= :taken (:verdict judged)))
                     (merge judged (select-keys (code-refuses nil) [:verdict :effects]))
                     :else judged)
        state (assoc state :judged judged)]
    (if (= :taken (:verdict judged))
      (next-fold state)
      (settled state nil))))

(defn- next-round [{:keys [ctx edition have] :as state}]
  (let [wanted (guarded #(vec (remove (fn [rd] (contains? have rd)) (distinct ((:needs edition) ctx have)))))]
    (cond
      (threw? wanted) (verdict-in state wanted)
      (empty? wanted) (verdict-in state (guarded #(an-answer ((:judge edition) ctx have))))
      (over-a-ceiling? state wanted [:rounds :reads]) (verdict-in state (code-refuses {:why :reads-over-a-ceiling}))
      :else (want state :judge wanted))))

(defn- over-long-list?
  "A put of a list of the base's policy with more entries than its ceiling."
  [[table _ k v]]
  (and (= :entry table) (vector? k) (= :policy (first k)) (coll? v) (< (long (:policy-list ceilings)) (count v))))

(defn- folds-of
  "The effects as the folds take them: the edition's, and what the frame
  adds of the act."
  [{:keys [ctx base? judged]}]
  (let [{:keys [act]} ctx]
    (assoc (:effects judged) :place-of-act (get-in judged [:notes :place-of-act]) :base? base?
           :sender (:who act) :way (get-in act [:signed-in :verifier]) :door-time (get act declaration/time-part))))

(defn- index-spent
  "What the index of an act has read, apart from the act's own reads."
  [state]
  {:rounds (:index-rounds state 0) :asked (:index-asked state 0)})

(defn- next-index
  "The index of a taken act, once the verdict's writes are whole (law 14).
  Nothing of the index is read before the verdict has all its reads, so it
  can neither make the verdict dearer nor, by a read it made first, cheaper;
  and its own reads count against `ceilings` apart from the act's
  (`index-spent`, `:index-rounds`, `:index-reads`). A fold that throws, or that would read
  past them, marks the parts of the act's rows stale, and the act is taken
  all the same."
  [{:keys [ctx lane have verdict-puts] :as state}]
  (let [{:keys [point position]} ctx
        effects (folds-of state)
        indexed (guarded #(folded index-writes lane position point effects have))
        stale #(settled state (into verdict-puts (stale-index lane (:starts effects))))]
    (cond
      (threw? indexed) (stale)
      (empty? (second indexed)) (settled state (into verdict-puts (first indexed)))
      (over-a-ceiling? (index-spent state) (second indexed) [:index-rounds :index-reads]) (stale)
      :else (want state :index (second indexed)))))

(defn- next-fold
  "The verdict's writes of a taken act. Their reads are the act's, counted
  with the judge's against `ceilings`."
  [{:keys [ctx lane have] :as state}]
  (let [{:keys [point position]} ctx
        got (guarded #(folded writes lane position point (folds-of state) have))
        refuse (fn [why] (settled (update state :judged merge (code-refuses why)) nil))]
    (cond
      (threw? got) (refuse {:why :a-fold-threw :threw (::threw got)})
      (and (seq (second got)) (over-a-ceiling? state (second got) [:rounds :reads])) (refuse {:why :reads-over-a-ceiling})
      (seq (second got)) (want state :folds (second got))
      (some over-long-list? (first got)) (refuse {:why :a-list-of-the-policy-over-its-ceiling})
      :else (let [copied (edition-copies state)]
              (if (threw? copied)
                (refuse {:why :the-judge-threw :threw (::threw copied)})
                (next-index (assoc state :verdict-puts (first got) :copied copied)))))))

(defn- to-the-judge
  "What the frame needs is at hand: the point, the guard, then the edition."
  [{:keys [base? editions checked lane thing] :as state} [position reached newest]]
  (let [arrived (:ok checked)
        newest (long (or newest 0))
        point (point-of (stamp-of arrived) reached (:place arrived) base? newest)
        edition (get editions (:edition point))
        waits (fn [why] (done state {:answer [:waits why] :puts [] :copies []
                                     :notes {:lane lane :act-id (:act-id arrived) :point point :whole-to newest}}))]
    (cond
      (and (not base?) (< newest (long (:base point)))) (waits :ahead-of-the-copy)
      (nil? edition) (waits :edition-not-held)
      :else
      (let [{d :digest w :weight} (digest/weighed thing (:standing kept-weight) true)]
        (next-round (assoc state :reached reached :base-now (when base? newest) :edition edition
                           :weighed {:hex (text/hex d) :weight w}
                           :ctx {:act arrived :sent thing :lane lane :base? base? :point point :position position
                                 :digest-bytes d :broken (:broken checked)}))))))

(defn resume
  "The state after the reads it wanted, `got` being what each gave, in their
  order."
  [{:keys [stage wanted base? checked] :as state} got]
  (let [more (fn [rounds asked]
               (-> state (update :have into (map vector wanted got)) (update rounds (fnil inc 0)) (update asked (fnil + 0) (count wanted))))]
    (case stage
      :held (if-let [entry (first got)]
              (done state {:answer [:held entry] :puts [] :copies [] :notes {}})
              (want state :frame [[:line-end] [:entry [:reached (:place (:ok checked))]] (if base? [:entry [:points]] [:whole])]))
      :frame (to-the-judge state got)
      :judge (next-round (more :rounds :asked))
      :folds (next-fold (more :rounds :asked))
      :index (next-index (more :index-rounds :index-asked)))))

(defn outcome
  "What the arrival comes to, once no read is wanted: {:answer :puts :copies
  :notes}. The answer is `[:judged verdict]`; `[:held entry]`, for an id the
  record of ids holds; `[:refused-unheld word]`, for a stray or a thing of a
  wrong form, with a row beside the line and no id held; `[:stray word]`, for a
  thing with no line here, whose one put is a count; or `[:waits why]`,
  for a record that the gate cannot judge yet: nothing is written, and it is
  the topology's to bring the thing again. `:puts` go to this task, in their order; `:copies` to
  every task."
  [state]
  (:outcome state))

;; ------------------------------------------------- against the memory

(defn read-one
  "What one read gives from the record in memory."
  [record lane [shape k n :as rd]]
  (case shape
    :held (mem/held record lane k)
    :line-end (mem/line-length record lane)
    :whole (mem/copy-whole-to record)
    :copy (mem/copy-at record k n)
    :entry (mem/entry record lane k)
    :at-or-below (mem/at-or-below (mem/run-of record lane k) n)
    :first (mem/first-n (mem/run-of record lane k) n)
    :last (mem/last-n (mem/run-of record lane k) n)
    (throw (ex-info "a read of no shape" {:read rd}))))

(defn step
  "One arrival at a gate, against the record in memory: `{:record :answer
  :puts :notes}`. The answers are `outcome`'s, but for an id that is held:
  `[:again verdict]` for the same thing and `[:used]` for another under its
  id, which in the store the door tells by the digest that the gate kept."
  [record gate thing]
  (let [lane (lane-of thing)
        state (loop [state (begin gate thing)]
                (let [wanted (reads state)]
                  (if (empty? wanted)
                    state
                    (recur (resume state (mapv #(read-one record lane %) wanted))))))
        {:keys [answer puts copies notes]} (outcome state)
        puts (into puts copies)]
    {:record (mem/apply-puts record puts) :puts puts :notes notes
     :answer (if (= :held (first answer))
               (let [held (second answer)]
                 (if (= (digest/hex-of thing) (:digest held)) [:again (:verdict held)] [:used]))
               answer)}))

(ns softland.compare.conform.f
  "Build F (`path2/allowed-intents`) against the machine: each entry of its
  table of kinds against `Table.v3`, the level of an act, and whether an act
  is allowed and, if not, which refuser refused.

  The machine's side (`proofs/Conform/Ask.lean`, `machine table`): the entries
  of `Table.v3`; `Act.level`; and `refuser`, given the act's view, the lane's
  \"open\", the policy at its judging point and the level `levelAt` gives,
  asked only of an act that `Live` and `Backed` take, as the judge asks it
  (an act that they refuse is not one of F's questions, and is counted).

  What F is given beside the act (`given`): the count, the limit, the cap,
  the part's rules, the global rules, whether she may see the part, the lane's
  \"open\" and the root person are the machine's own inputs to `refuser` for
  the act (`viewOf`, `openFor`, the policy; an `x` question of the case); so
  is whether an owner act rests on silence (`restsOnSilence`) and whether
  what a voice names has the shape of a removal by silence (`silentShape`),
  which only `Backed` knows. The level is F's own. A stored rule of the
  machine is given to F as a function that does what the machine's rule does,
  and reads the part exactly where `Rule.reads` says it does.

  F's inputs, set to `Table.v3`: `:table` is F's own table (compared entry by
  entry); `:ceilings` keeps F's numbers but `:facts`, which is the code's
  `maxAct` (16); `:stale` is the table's `stale` (latest); `:close-takes` at
  its default, which is what `closedTakesSilence` lets through;
  `:who-may-make-a-lane` and `:holds-the-right?` are the policy's
  `lanesByRight` and `makers`; `:kind-of` reads the case."
  (:require [clojure.string :as str]
            [softland.compare.conform.engine :as engine]
            [softland.compare.conform.gen :as g]
            [softland.compare.conform.machine :as machine]
            [softland.compare.conform.text :as t]
            [softland.store.gate.allowed :as allowed]
            [softland.store.gate.kinds :as kinds]))

;; ------------------------------------------------------------- the table

(def f-kind {:ownerstate :owner-state :globalrule :global-rule :signinway :sign-in-way
             :lendmax :lend-max :lanesby :lanes-by
             ;; run 5, harness round 2: edition 4's two kinds (D8) under F's names
             :lanespace :lanes-pace :doordistances :door-distances})

(defn fk [k] (get f-kind k k))

(def words
  "The machine's words of the table, in F's words."
  {"sits" {"part" :part "fixed" :fixed-path "policy" :the-policy "person" :a-persons-record}
   "startedby" {"write" :write "give" :give "lend" :lend "upload" :upload "oneowner" :one-owner
                "winning" :owners-by-T "winningorhanded" :owners-by-T-or-handed "owneract" :owner-act
                "herself" :herself "ownkey" :her-own-key "making" :the-making "door" :the-door
                "ownrecord" :her-own-record "mayend" :one-who-may-end}
   "lasts" {"once" :once "whilesource" :while-its-source "untilreplaced" :until-replaced "mark" :a-mark}
   "naming" {"must" :must "may" :may "never" :never}
   "endedby" {"holder" :holder "giverbyid" :giver "lenderabove" :lender-above "oneowner" :one-owner
              "winning" :owners-by-T "owneract" :owner-act "handed" :handed
              "recordowner" :the-record-owner}})

(defn lean-table
  "The machine's table, entry by entry, in F's words. A word with no F word
  is kept as the machine's, in a string."
  []
  (into (sorted-map)
        (for [l (machine/table-lines) :when (str/starts-with? l "entry ")
              :let [[_ k & fs] (str/split l #" ")
                    f (into {} (map #(str/split % #"=")) fs)
                    w (fn [field v] (get-in words [field v] (str "machine:" v)))]]
          [(fk (keyword k))
           {:sits (w "sits" (f "sits")) :started-by (w "startedby" (f "startedby"))
            :level (if (= "named" (f "level")) :of-the-act-it-names (parse-long (f "level")))
            :lasts (w "lasts" (f "lasts")) :naming (w "naming" (f "naming"))
            :ended-by (if (= "-" (f "endedby")) #{} (set (map #(w "endedby" %) (str/split (f "endedby") #","))))
            :end-level (parse-long (f "endlevel"))
            :base-only (= "1" (f "baseonly"))}])))

(defn table-differences
  "Each field of each entry where F's table and the machine's differ, as
  [kind field machine F]. `:base-only` is F's `base-only` places."
  ([] (table-differences kinds/table))
  ([table]
   (let [lt (lean-table)]
     (vec
      (concat
       (for [k (sort (set (concat (keys lt) (keys table))))
             :let [l (get lt k) f (get table k)]
             :when (or (nil? l) (nil? f))]
         [k :entry (if l :present :absent) (if f :present :absent)])
       (for [[k l] lt
             :let [f (get table k)]
             :when f
             field [:sits :started-by :level :lasts :naming :ended-by :end-level :base-only]
             :let [fv (if (= :base-only field) (contains? kinds/base-only (:sits f)) (get f field))]
             :when (not= (get l field) fv)]
         [k field (get l field) fv]))))))

;; --------------------------------------------------------------- F's forms

(defn f-place [pl]
  (cond (= :fixed pl) :fixed-path
        (= :policy pl) :the-policy
        (= :rec (first pl)) [:record (second pl)]
        :else pl))

(declare f-content)

(defn f-start [st]
  (let [[pk pv] (:payload st)]
    (cond-> {:kind (fk (:kind st)) :slot (:slot st) :replaces (:replaces st) :id (:id st)
             :holds (if (= :body pk) pv (:payload st))}
      (= :names pk) (assoc :names (f-content pv)))))

(defn f-content [content]
  {:place (f-place (:place content))
   :starts (mapv (fn [st] (f-start (update st :payload (fn [b] [:body b])))) (:starts content))
   :ends (vec (:ends content))})

(defn f-act [a]
  {:sender (:who a) :place (f-place (:place a)) :starts (mapv f-start (:starts a)) :ends (vec (:ends a))})

(def f-stale {:latest :latest :notreplaced :not-replaced :alllive :all-live :never :never})

(defn f-rule
  "A rule of the machine as F's rule: it refuses a row that the machine's
  rule says no to, and reads the part (calls `rows`) exactly where the
  machine's `Rule.reads` says it reads."
  [[k a b]]
  (if (= :stale k)
    (allowed/stale-rule (f-stale a))
    {:refuses? (fn [act rows]
                 (some (fn [st]
                         (when (= :row (:kind st))
                           (let [v (second (:holds st))
                                 x (when (and (vector? v) (= :value (first v))) (second v))]
                             (case k
                               :vmax (and x (< a x))
                               :rmax (<= a (count (rows)))
                               :big (and x (< a x) (<= b (count (rows))))))))
                       (:starts act)))}))

(defn- view-of [text]
  (into {} (map #(let [i (str/index-of % "=")] [(subs % 0 i) (subs % (inc i))])) (str/split text #" ")))

(defn act-of [c n] (some #(when (= n (:n %)) %) (:acts c)))

(defn lent-the-right?
  "Laws 55, 59, 25 (the machine's `mayMake`, `makers.contains (sender, p)`):
  the sender holds in the base a right to make lanes with person `p` at its
  end, the policy's `makers=` (`[party n]` or `[party n id]`)."
  [pol]
  (fn [sender p]
    (boolean (some (fn [[w n]] (and (= w sender) (= n (t/party-n p)))) (:makers pol)))))

(defn inputs [c]
  (let [p (first (:policies c))
        items (:items c)]
    (allowed/inputs
     {:table kinds/table
      :ceilings (assoc allowed/ceilings :facts 16)
      :stale :latest
      :who-may-make-a-lane (if (:lanesbyright p) :holders-of-the-right :anyone-signed-in)
      :holds-the-right? (fn [x] (boolean (some #(= [x (t/party-n x)] %) (:makers p))))
      :lent-the-right? (lent-the-right? p)
      :kind-of (fn [id] (some-> (g/by-id items id) :kind fk))})))

(defn given [c a v]
  (let [rules (t/parse-rules (v "rules"))
        stale (filter #(= :stale (first %)) rules)
        part-rows (filterv #(and (= :row (:kind %)) (= (:place a) (:place %))) (:items c))
        fa (f-act a)
        silent (if (= "-" (v "silent")) [] (str/split (v "silent") #","))
        silent-of (into {} (map (fn [st s] [(:names st) (= "1" s)]) (:starts fa) silent))
        timer-on (if (= "-" (v "timeron" "-")) [] (str/split (v "timeron") #","))
        timer-on-of (into {} (map (fn [st s] [(:names st) (= "1" s)]) (:starts fa) timer-on))]
    {:open? (not= "closed" (v "open"))
     :limit (t/parse-opt (v "limit")) :cap (t/parse-opt (v "cap")) :count (parse-long (v "count"))
     :rules (vec (concat (map f-rule (remove #(= :stale (first %)) rules)) (map f-rule (rest stale))))
     :stale (if (seq stale) (f-stale (second (first stale))) :latest)
     :global (mapv f-rule (t/parse-rules (v "global")))
     :rows (fn [] (mapv (fn [it] {:id (:id it) :slot (:slot it) :replaces (:replaces it)}) part-rows))
     :may-see? (= "1" (v "maysee"))
     :root (t/parse-party (v "root"))
     :rests-on-silence? (= "1" (v "rests"))
     :silent-shape? (fn [named] (get silent-of named false))
     ;; law 20 (F085): the shape of switching the timer on, which reads the owner state
     :timer-on-shape? (fn [named] (get timer-on-of named false))
     ;; law 20: the act itself only switches the timer on (the machine's `timerOnShape` of the act)
     :timer-on? (= "1" (v "timeronact"))}))

(defn- level-given
  "What `level` is given of the owner state the act's voices name against (law
  20, F085): the shapes of a removal by silence and of switching the timer on,
  from the machine's view of the act (asked as `xv<n>`)."
  [c a lean n]
  (if-let [v (get lean (str "xv" n))] (given c a (view-of v)) {}))

(defn in-domain?
  "Whether the machine's answer to `allowed` is one F is held to: an act that
  `Live` and `Backed` took, and not one that the code's refuser turned away
  for a check that brief D or C holds."
  [ans]
  (not (or (str/starts-with? ans "skip") (#{"code.empty" "code.slot" "code.lawful" "code.owner"} ans))))

(defn lean-view [_c _q text] (if (= "code.ceiling" text) "code" text))

(defn answers [c lean]
  (let [in (inputs c)]
    (into {}
          (for [[tag q & args] (:questions c)
                :when (#{"level" "allowed"} q)
                :let [a (act-of c (parse-long (first args)))
                      fa (f-act a)]
                :when (or (= "level" q) (in-domain? (get lean tag "")))]
            [tag
             (case q
               "level" {:answer (str (allowed/level in (level-given c a lean (first args)) fa))}
               "allowed" (let [lv (allowed/level in (level-given c a lean (first args)) fa)
                               r (allowed/refuser in (assoc (given c a (view-of (get lean (str "xv" (first args)))))
                                                            :level lv)
                                                  fa)]
                           {:answer (if r (name (:refused-by r)) "none") :why (:why r)}))]))))

(defn- shape [a]
  [(vec (sort (distinct (map :kind (:starts a))))) (if (seq (:ends a)) :ends :no-ends)])

(defn kind [d]
  (let [a (act-of (:case d) (parse-long (second (:q d))))]
    (into [(first (:q d)) (:lean d) (:build d)] (shape a))))

;; -------------------------------------------------------------- the cases

(defn one-case [r i]
  (let [persons (vec (take (g/between r 2 3) (g/shuffle-with r [1 2 3 4])))
        others (vec (take (g/between r 0 1) (g/shuffle-with r [:agent.9 :reaction.7])))
        parties (vec (concat (map t/person persons) others))
        unmade? (g/chance r 0.06)
        st (if unmade?
             {:items [] :ended []}
             (g/end-some r (g/lane-state r {:w {:given 2 :lent 1 :release 1 :row 4 :rule 2 :limit 2 :setting 1
                                                 :voice 3 :challenge 2 :here 1 :owners 1 :hold 1}
                                             :n (g/between r 6 12) :parts [5 6] :persons persons
                                             :others others :time? true})
                         0.15))
        items (:items st)
        line {:items items :ended (:ended st) :record []}
        acts (vec (for [n [1 2 3]]
                    (if unmade?
                      (let [who (g/pick r parties) owner (if (g/chance r 0.8) (or (t/party-n who) 1) (g/between r 1 5))]
                        {:n n :id [:picked who (+ 900 n)] :who who :way 7 :at 0 :key nil :place :fixed
                         :stamp t/stamp0 :stands [] :ends [] :cause nil
                         :starts [(g/item {:id 10 :kind :lane :holder (t/person owner)})
                                  (g/item {:id 11 :kind :ownership :holder (t/person owner)})
                                  (g/item {:id 12 :kind :ownerstate :holder who :slot [0 0]
                                           :payload [:body [:owners {:seats [{:id 11 :person owner :weight 1}] :T 1
                                                                     :timer nil :signatures false}]]})]})
                      (g/random-act r line {:n n :v (+ 900 n) :fresh (+ 600 (* 10 n)) :parties parties :parts [5 6]}))))
        pol (cond-> (g/policy r)
              (g/chance r 0.3) (assoc :lanesbyright true)
              (g/chance r 0.4) (assoc :makers (vec (for [p (g/some-of r 0.5 persons)] [(t/person p) p]))))
        ;; laws 55, 59, 25 (F's `:lent-the-right?`): sometimes the case's agent
        ;; holds a lend of the right to make lanes for a person of the case,
        ;; and the base says it is hers (law 60); a lane it makes then seats
        ;; her. Drawn from a stream of its own, so run 3's cases stay as drawn.
        r2 (g/rng (+ 7000 i))
        lent (when (and (some #{:agent.9} others) (g/chance r2 0.5)) (g/pick r2 persons))
        pol (cond-> pol
              lent (update :makers (fnil conj []) [:agent.9 lent])
              (and lent (not (some #(= 9 (first %)) (:agents pol)))) (update :agents (fnil conj []) [9 lent]))
        acts (if-not (and lent unmade?)
               acts
               (mapv (fn [a]
                       (if (and (= :agent.9 (:who a)) (g/chance r2 0.7))
                         (update a :starts (fn [[l o s]]
                                             [(assoc l :holder (t/person lent))
                                              (assoc o :holder (t/person lent))
                                              (assoc-in s [:payload 1 1 :seats 0 :person] lent)]))
                         a))
                     acts))]
    {:name (str "f" i) :items items :ended (:ended st) :reached (g/clocks r items) :policies [pol]
     :acts acts :record []
     :questions (vec (concat (for [n [1 2 3]] [(str "level" n) "level" (str n)])
                             (for [n [1 2 3]] [(str "allowed" n) "allowed" (str n)])
                             (for [n [1 2 3]] [(str "xv" n) "view" (str n)])))}))

(defn cases [seed n]
  (let [r (g/rng seed)] (mapv #(one-case r %) (range n))))

(defn smaller [c tag]
  (let [n (re-find #"\d+$" tag)
        c (engine/keep-question c tag)
        c (update c :questions (fn [qs] (filterv #(or (not (engine/input-tag? (first %))) (= (str "xv" n) (first %))) qs)))
        c (engine/keep-question c tag)]
    (engine/sound-smaller c nil)))

(def causes
  [[:making-seat "the making of a lane whose one owner is not its maker, nor the person the base holds at the root of the agent that made it, or has not signed in: the machine's policy refuses it (laws 55 and 16), F's policy refuser reads only who may make a lane"]
   [:silent-voice-level "a voice for an owner act with the shape of a removal by silence: the machine puts it at level 0, F at the level of the act it names (1) and lets it through the close by name; the verdict is the same"]
   [:count "a limit: the machine holds it against the rows, gives and lends that acts of the same root person started in the part, plus every item the act itself starts (a hold among them); F counts acts"]
   [:other "fits none of the causes above"]])

(defn cause [d]
  (let [a (act-of (:case d) (parse-long (second (:q d))))
        kinds (set (map :kind (:starts a)))]
    (cond (and (= "allowed" (first (:q d))) (= "policy" (:lean d)) (kinds :lane)
               (let [[_ os] (g/current-state (:starts a))
                     pol (first (:policies (:case d)))]
                 (some (fn [s] (not (and (or (= (:who a) (t/person (:person s)))
                                             (some #{[(:who a) (:person s)]} (:makers pol)))
                                         (some #{(:person s)} (:signedin pol)))))
                       (:seats os))))
          :making-seat
          (and (= "level" (first (:q d))) (= #{:voice} kinds) (= "0" (:lean d)) (= "1" (:build d))) :silent-voice-level
          (or (= "limit" (:lean d)) (= "limit" (:build d))) :count
          :else :other)))

(def side {:cases cases :answers answers :kind kind :smaller smaller :lean-view lean-view :cause cause :causes causes})

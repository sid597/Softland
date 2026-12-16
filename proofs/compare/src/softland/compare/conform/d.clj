(ns softland.compare.conform.d
  "Build D (`path2/line-editions`) against the machine: is this act live, its
  judging point, and what the line says to it (judged, the same act again, or
  another thing under a used id).

  The machine's side (`proofs/Conform/Ask.lean`): `Live`, `judgingPoint` and
  `Line.answer` on `Table.v3`, with the line's record as the case gives it.

  D's step takes the other two verdict functions as the function of a rules
  edition. Here that function gives what the machine's `judge` gave for the
  act (`x` questions of the case), and D's input `:stands?` gives what the
  machine's `stands` gave for each id, and `:released?` what its `released`
  and `releasedHere` gave, so that D is held to the machine on its own rules
  only: its record of ids, its clocks, Live, and its checks of the act's form,
  cause and place.

  D's inputs, set to `Table.v3`: `:max-causes` is the code's `maxCauses` (8);
  `:refuse-an-act-that-does-nothing?` is the code's `refuseEmpty` (on);
  `:stale-in-live?` is off (`staleInLive` is never under
  `staleIsARule`); `:kinds` is each entry's `sits` and `naming` from the
  machine's own table (`machine table`). `:made-by?` has no default in D: here
  it is the machine's `Act.idOk`, its sender's half and its form, and
  `:made-from-cause?` the second half of it. The lane of a picked id is D's
  own since D's round 1 of run 5 (D2, `lane-fault?`, asked after the record
  as `Line.answer` does): the harness gives `:id-lane` (harness round 3).
  What the judge's Live reads beside `liveWith` is passed as two inputs that
  D's next round may read (harness round 4; D ignores them at df887584):
  `:names-hers?`, fn of line, act and outside ids, the machine's `namesHers`
  and its `hiddenIsMissing` check of ends (law 59, C5, B6a); and
  `:voice-counts?`, fn of line, act and an id it stands on, false only for a
  voice of another that does not name this act's content (B6c). `:reaction?` is the machine's
  `Party.reaction`. `:base?` is off: these are lanes.

  Two things of D's forms are not the machine's. D keeps no time on a part's
  clock (law 7 names a base point and a rules edition for a part), so a
  judging point in a part is compared on its base point and edition. And D's
  `:kinds` takes one place for each kind, so a kind that sits in its holder's
  record (a key, a vault entry, a right to make lanes) has no place D admits."
  (:require [clojure.string :as str]
            [softland.compare.conform.engine :as engine]
            [softland.compare.conform.gen :as g]
            [softland.compare.conform.machine :as machine]
            [softland.compare.conform.text :as t]
            [softland.store.gate.editions :as editions]
            [softland.store.gate.live :as live]))

;; ------------------------------------------------------------- D's forms

(defn d-place [pl]
  (cond (= :fixed pl) :fixed-path
        (= :policy pl) :the-policy
        (= :rec (first pl)) [:record (second pl)]
        :else pl))

(defn d-start [st]
  {:id (:id st) :kind (:kind st) :slot (:slot st) :replaces (:replaces st) :src (:src st)
   :hangs (:hangs st) :holder (:holder st) :holds (:payload st)})

(defn whose-record
  "D's `:record-of` (a04803cb): the person whose record a place is."
  [pl]
  (when (and (vector? pl) (= :record (first pl))) (t/person (second pl))))

(defn d-item [it]
  (assoc (d-start it) :place (d-place (:place it)) :judged-at (:stamp it)))

(defn sent
  "What was sent: the act without what the door stamps (`Act.sent`)."
  [a]
  (dissoc a :n :stamp :way :at :key :deploy))

(defn digest [a] (pr-str (sent a)))

(defn d-act [a]
  {:id (:id a) :digest (digest a) :sender (:who a) :place (d-place (:place a)) :stamp (:stamp a)
   :starts (mapv d-start (:starts a)) :ends (vec (:ends a)) :stands-on (vec (:stands a))
   :based-on nil
   :cause (when-let [c (:cause a)] {:act (:act c) :place (some-> (:place c) d-place) :chain (:depth c)})})

(defn id-ok?
  "The machine's `Act.idOk` on D's act: the id's sender is its sender, and its
  value is one she picked or, for an act with a cause, that cause."
  [a]
  (let [[k s x] (:id a)]
    (and (= s (:sender a))
         (if-let [c (:cause a)] (and (= :caused k) (= x (:act c))) (= :picked k)))))

(defn id-lane
  "The lane a picked id holds (`ActId.lane?`); a caused id holds none."
  [[k _ _ lane]]
  (when (= :picked k) (or lane 0)))

(defn line-lane
  "The lane the line's picked ids hold (`Line.laneOf`): that of the first act
  it took under a picked id of its sender's own."
  [line]
  (some (fn [j] (when (and (= :taken (:verdict j)) (vector? (:act j)) (= (second (:act j)) (:who j)))
                  (id-lane (:act j))))
        (:record line)))

(defn lane-ok?
  "K249 (law 54, C1): a picked id holds the line's lane, where the line has one."
  [line a]
  (let [x (id-lane (:id a)) y (line-lane line)]
    (or (nil? x) (nil? y) (= x y))))

(defn made-from-cause? [a]
  (let [[k _ x] (:id a)] (and (= :caused k) (= x (:act (:cause a))))))

(defn d-clock [pl st] (if (= :fixed-path pl) st (select-keys st [:base :edition])))

(defn d-line [c]
  (let [acts (into {} (map (juxt :n identity)) (:acts c))]
    {:record (mapv (fn [j] (let [a (acts (:act j))]
                             {:act (:id a) :digest (digest a) :verdict (:verdict j) :place (d-place (:place a))
                              :judged-at (:point j) :door-time (get-in a [:stamp :time]) :who (:who a)}))
                   (:record c))
     :ids (into {} (for [j (:record c) :let [a (acts (:act j))] :when (id-ok? (d-act a))]
                     [(:id a) {:digest (digest a) :verdict (:verdict j)}]))
     :started (mapv d-item (:items c))
     :ended (set (:ended c))
     :reached (into {} (map (fn [[pl st]] (let [p (d-place pl)] [p (d-clock p st)]))) (:reached c))}))

(def kinds-of-table
  "Each kind's `sits` and `naming`, read from the machine's `table` once."
  (delay
    (into {}
          (for [l (machine/table-lines) :when (str/starts-with? l "entry ")
                :let [[_ k & fs] (str/split l #" ")
                      f (into {} (map #(str/split % #"=")) fs)]]
            [(keyword k) {:sits ({"part" :part "fixed" :fixed-path "policy" :the-policy "person" :a-persons-record}
                                 (f "sits"))
                          :naming (keyword (f "naming"))}]))))

(defn opts [lean a & [c line]]
  (let [n (:n a)
        verdict (t/parse-verdict (get lean (str "xj" n) "taken"))
        ;; law 55 (K309): the draft's standing in the base, the machine's
        ;; `outsideOf` (`draftStanding`); the case holds one policy
        outside (if c (g/draft-standing (first (:policies c)) (:items c) (:who a)) #{})]
    {:outside (fn [_ _ _] outside) :outside-ids outside
     ;; D round 3 (a04803cb, C6): whose record a place is
     :record-of whose-record
     ;; harness round 3, D round 1 (D2): the lane is D's own, asked after the record
     :made-by? (fn [da] (id-ok? da)) :id-lane id-lane
     :names-hers? (fn [_ _ _] (not= "false" (get lean (str "xh" n))))
     :voice-counts? (fn [_ _ id] (not= "false" (get lean (str "xv" n "_" id))))
     :made-from-cause? made-from-cause? :reaction? t/reaction? :max-causes 8
     :released? (fn [_ _ _] (= "true" (get lean (str "xr" n))))
     :refuse-an-act-that-does-nothing? true
     :kinds @kinds-of-table
     :stands? (fn [_ id] (= "true" (get lean (str "xs" id))))
     :stale-in-live? false :base? false
     :editions (into {} (for [e (range 0 32)] [e (fn [_ _ _] verdict)]))}))

(defn verdict-text
  "D's verdict in the machine's words: its own checks are the code's, but for
  Live and a cause that the line itself shows untrue; a cause otherwise faulty
  is `Backed`'s, where the machine checks it."
  [line act v]
  (if (= :taken v)
    "taken"
    (let [w (second v)]
      (str "refused."
           (case w
             (:not-her-id :does-nothing :place :slot :lane) "code"
             ;; harness round 6: `Line.answer` holds only a stored reaction's
             ;; cause against the record; a person's act with a cause is
             ;; refused by `caused` in Backed, whatever the line holds
             ;; (g-f111Red-2)
             :cause (if (and (:cause act) (t/reaction? (:sender act))
                             (not (editions/cause-true-to-the-line? line act)))
                      "code" "backed")
             (name w))))))

(defn act-of [c n] (some #(when (= n (:n %)) %) (:acts c)))

(defn answers [c lean]
  (let [line (d-line c)]
    (into {}
          (for [[tag q & args] (:questions c)
                :when (#{"live" "point" "answer"} q)
                :let [a (act-of c (parse-long (first args)))
                      da (d-act a)
                      o (opts lean a c line)]]
            [tag
             (case q
               ;; the machine's question is `Live` itself (`Ask.lean`), not
               ;; `judge`'s `liveWith … outside`: no draft standing here
               "live" {:answer (str (= :taken (live/live line da (assoc o :outside-ids #{}))))}
               "point" (let [p (editions/judging-point line da o)]
                         {:answer (str (:base p) "." (:edition p) "." (if (= :fixed-path (:place da)) (:time p) "-"))})
               "answer" (let [{[k v] :answer} (editions/arrive line da o)]
                          {:answer (case k
                                     :judged (str "judged." (verdict-text line da v))
                                     :again (str "again." (t/verdict-text v))
                                     :used "used"
                                     :stopped (str "stopped." v))
                           :why (case k :judged (if (= :taken v) :taken (second v)) k)}))]))))

(defn lean-view
  "A judging point in a part is compared on its base point and edition."
  [c [q n] text]
  (if (and (= "point" q) (not= :fixed (:place (act-of c (parse-long n)))))
    (str/replace text #"\.\d+$" ".-")
    text))

(defn kind [d] [(first (:q d)) (:lean d) (:build d) (:why d)])

;; -------------------------------------------------------------- the cases

(defn- record-of [r items parties]
  (vec (for [i (range (g/between r 0 3))
             :let [a (g/random-act r {:items items :ended [] :record []}
                                   {:n (+ 101 i) :v (+ 801 i) :fresh (+ 501 (* 3 i)) :parties parties :parts [5 6]})]]
         {:act a :verdict (if (g/chance r 0.6) :taken [:refused (g/pick r [:live :backed :code :limit :rule])])
          :point {:base 0 :edition 0 :time (g/between r 0 9)}
          :root (if (t/person? (:who a)) (:who a) :person.1)})))

(defn one-case [r i]
  (let [persons (vec (take (g/between r 2 3) (g/shuffle-with r [1 2 3 4])))
        others (vec (take (g/between r 0 1) (g/shuffle-with r [:agent.9 :reaction.7])))
        parties (vec (concat (map t/person persons) others))
        st (g/lane-state r {:w {:given 2 :lent 2 :release 1 :row 4 :rule 1 :limit 1 :voice 2 :challenge 1
                                :here 1 :owners 1 :hold 1}
                            :n (g/between r 6 12) :parts [5 6] :persons persons :others others :time? true})
        st (g/end-some r st 0.2)
        items (:items st)
        record (record-of r items parties)
        line {:items items :ended (:ended st) :record record}
        acts (vec (for [n [1 2]]
                    (g/flaw r (g/random-act r line {:n n :v (+ 900 n) :fresh (+ 600 (* 10 n)) :parties parties :parts [5 6]})
                            items)))
        ids (distinct (concat (map :id items) (mapcat :stands acts) (keep :src (mapcat :starts acts))))]
    {:name (str "d" i) :items items :ended (:ended st) :reached (g/clocks r items) :policies [(g/policy r)]
     :acts (vec (concat acts (map :act record)))
     :record (mapv (fn [j] (assoc j :act (:n (:act j)))) record)
     :questions (vec (concat
                      (for [n [1 2] q ["live" "point" "answer"]] [(str q n) q (str n)])
                      (for [n [1 2]] [(str "xj" n) "judge" (str n)])
                      (for [n [1 2]] [(str "xr" n) "released" (str n)])
                      (for [n [1 2]] [(str "xh" n) "nameshers" (str n)])
                      (for [n [1 2] id (distinct (:stands (nth acts (dec n))))] [(str "xv" n "_" id) "voicecounts" (str n) (str id)])
                      (for [id ids] [(str "xs" id) "stands" (str id)])))}))

(defn cases [seed n]
  (let [r (g/rng seed)] (mapv #(one-case r %) (range n))))

(defn smaller [c tag]
  (let [c (engine/keep-question c tag)
        n (parse-long (str (last tag)))
        recorded (set (:record c))
        keep-acts (into #{n} (map :act (:record c)))
        c (update c :acts (fn [as] (filterv #(keep-acts (:n %)) as)))]
    (concat
     (engine/sound-smaller c g/pol0)
     (for [i (range (count (:record c)))]
       (let [j (nth (:record c) i)]
         (-> c (update :record #(vec (concat (subvec % 0 i) (subvec % (inc i)))))
             (update :acts (fn [as] (filterv #(not= (:act j) (:n %)) as))))))
     (let [a (act-of c n)]
       (concat
        (for [i (range (count (:stands a)))]
          (update c :acts (fn [as] (mapv #(if (= n (:n %)) (update % :stands (fn [s] (vec (concat (subvec s 0 i) (subvec s (inc i)))))) %) as))))
        (when (not= t/stamp0 (:stamp a))
          [(update c :acts (fn [as] (mapv #(if (= n (:n %)) (assoc % :stamp t/stamp0) %) as)))]))))))

(defn- chain-untrue?
  "The act's cause says a chain that is not one longer than the chain of the
  act that fired it, where the case holds that act."
  [c a]
  (when-let [cz (:cause a)]
    (when-let [ca (some #(when (= (:act cz) (:id %)) %) (:acts c))]
      (not= (:depth cz) (inc (or (some-> ca :cause :depth) 0))))))

(def causes
  [[:cause-chain "a stored reaction's act whose cause says a chain that is not one longer than its cause's: the machine refuses it in the code's name (law 44), D's record keeps no chain (D's report: a missing shape)"]
   [:draft-live "an agent in its draft stands on its lend of the base's right to make lanes (law 55): the machine's Live lets that id through (`liveWith`'s outside branch, in edition 3 too), D's Live refuses an id the lane has not started: D's own, on its list (K309, D's half: `liveWith`'s draft branch)"]
   [:order "both refuse, in the name of another function: D asks an act that does nothing and the cause before Live, and where it sits and its slots before the rules edition; the machine asks Live, then Backed, then the code's own checks"]
   [:other "fits none of the causes above"]])

(defn draft-standing?
  "Law 55: the act's sender is an agent standing in its draft on its lend of
  the base's right to make lanes (`makers=`), an id the lane never started."
  [c a]
  (boolean (and a (some (fn [p] (some (fn [[ag _ id]] (and (= ag (:who a)) (some #{id} (:stands a)))) (:makers p)))
                        (:policies c)))))

(defn cause [d]
  (let [a (act-of (:case d) (parse-long (second (:q d))))]
    (cond (and (= "answer" (first (:q d))) (str/includes? (:lean d) "refused.code") (chain-untrue? (:case d) a)) :cause-chain
          (and (= "answer" (first (:q d))) (str/includes? (str (:build d)) "refused.live")
               (not (str/includes? (:lean d) "refused.live")) (draft-standing? (:case d) a)) :draft-live
          (and (str/includes? (:lean d) "refused") (str/includes? (str (:build d)) "refused")) :order
          :else :other)))

(def side {:cases cases :answers answers :kind kind :smaller smaller :lean-view lean-view :cause cause :causes causes})

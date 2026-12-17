(ns softland.store.seam-proof
  "The seam and the join of brief H, part H1, pure, on the record in
  memory: the frame's sentences, the four of `R5/faults-before-act-1.md`,
  what the code's folds and the join hold of laws 21, 26, 29, 44, 49, 52 and
  60, and the two rules that the store adds to the laws (`join/deployed`).
  Each sentence is run as built, then once with its rule broken (a
  `with-redefs` of the one function that holds it), and must fail there.

    clojure -M:store -m softland.store.seam-proof"
  (:require [clojure.string :as str]
            [softland.store.door.declaration :as declaration]
            [softland.store.door.digest :as digest]
            [softland.store.door.ids :as ids]
            [softland.store.door.signature :as signature]
            [softland.store.gate.join :as join]
            [softland.store.gate.join-forms :as jf]
            [softland.store.gate.rules :as rules]
            [softland.store.gate.seam :as seam]
            [softland.store.gate.voices :as voices]
            [softland.store.hand :as hand]
            [softland.store.record.in-memory :as mem]
            [softland.store.record.keys :as keys])
  (:import [java.util UUID]))

(defn uuid-of [x] (UUID/nameUUIDFromBytes (.getBytes (pr-str x) "UTF-8")))

(def lane (uuid-of :lane))
(def part [:part (uuid-of :part)])
(def way (uuid-of :way))
(def editions (into {} (for [e (range 1 8)] [e join/edition])))
(def gate {:base? false :editions editions})

(def p1 :person.1)
(def p2 :person.2)

;; ------------------------------------------------------------ a lane's start

(def o1 (uuid-of :o1))
(def o2 (uuid-of :o2))
(def state (uuid-of :state))
(def open-id (uuid-of :open))
(def g2 (uuid-of :g2))

(defn first-state
  "A lane with two owners (person 1, person 2), T 1, open; person 2 holds a
  right on the part given by person 1. `exact` makes it a cover of one
  exact act, of that digest."
  [exact]
  (let [items [{:id o1 :kind :ownership :holder p1 :payload [:body [:none]] :place :fixed}
               {:id o2 :kind :ownership :holder p2 :payload [:body [:none]] :place :fixed}
               {:id state :kind :ownerstate :holder :system :slot [0 0] :place :fixed
                :payload [:body [:owners {:seats [{:id o1 :person p1 :weight 1} {:id o2 :person p2 :weight 1}]
                                          :T 1 :timer nil :signatures false}]]}
               {:id open-id :kind :lane :holder :system :payload [:body [:none]] :place :fixed}
               {:id g2 :kind :given :holder p2 :src o1 :hangs false :place part :giver p1
                :payload [:body [:right (cond-> {:part (second part) :see true :write true :give false}
                                          exact (assoc :exact exact :digest exact))]]}]
        puts (apply concat (for [[i it] (map-indexed vector items)]
                             (seam/writes lane (- i 100) {:base 0 :edition 1 :time 0}
                                          {:starts [it] :ends [] :counted-to p1} {})))]
    (mem/apply-puts mem/empty-record
                    (concat puts
                            [[:copy :point 0 {:position 0}] [:copy [:ways] 0 [way]]
                             [:copy [:signed-in p1] 0 true] [:copy [:signed-in p2] 0 true]
                             [:copy [:signed-in :person.3] 0 true]]))))

(defn thing
  "A thing as the door appends it."
  [{:keys [who pick place stands-on facts ends lane-id act-id-lane time] :or {time 1}}]
  (let [l (or lane-id lane) p (uuid-of [:pick pick])]
    {:version 1 :who who :lane l :pick p :place place :stands-on (vec stands-on) :facts (vec facts)
     :ends (vec ends)
     :act-id (ids/act-id who (or act-id-lane l) p) :door-time time :rules-edition 1 :base-point 0
     :signed-in {:who who :verifier way :at 0}}))

(defn row-act [pick] (thing {:who p2 :pick pick :place part :stands-on [g2] :facts [{:e (uuid-of :e) :k :title :v "x"}]}))

(defn run-all
  "The things through the step, one by one: the answers and the last record."
  [record things]
  (reduce (fn [[rec answers] th]
            (let [{r :record a :answer} (seam/step rec gate th)] [r (conj answers a)]))
          [record []] things))

;; ------------------------------------------------------------- the sentences

(defn s6-again []
  (let [[rec [a b]] (run-all (first-state nil) [(row-act 1) (row-act 1)])]
    (and (= [:judged :taken] a) (= [:again :taken] b) (= 1 (mem/line-length rec lane)))))

(defn s6-used []
  (let [x (row-act 1)
        y (assoc-in (row-act 1) [:facts 0 :v] "y")
        [rec [a b]] (run-all (first-state nil) [x y])]
    (and (= [:judged :taken] a) (= [:used] b) (= 1 (mem/line-length rec lane)))))

(defn s6-not-hers []
  ;; a thing whose id is not made from its sender: refused in the code's
  ;; name, a row beside the line, no position in it, and no id held
  (let [th (assoc (row-act 1) :act-id (ids/act-id p1 lane (uuid-of [:pick 1])))
        [rec [a]] (run-all (first-state nil) [th])]
    (and (= [:refused-unheld :code] a) (nil? (mem/held rec lane (:act-id th))) (= 0 (mem/line-length rec lane))
         (= 1 (count (mem/run-of rec lane [:refused-unheld]))))))

(defn s6-other-lane []
  ;; faults-before-act-1, a red case under sentence 6: an act whose id was
  ;; made for another lane
  (let [th (thing {:who p2 :pick 7 :place part :stands-on [g2] :facts [{:e (uuid-of :e) :k :title :v "x"}]
                   :act-id-lane (uuid-of :another-lane)})
        [rec [a]] (run-all (first-state nil) [th])]
    (and (= [:refused-unheld :code] a) (nil? (mem/held rec lane (:act-id th))))))

(defn making-act [lane-id pick]
  (thing {:who :person.3 :pick pick :place [:fixed-path] :lane-id lane-id :stands-on []
          :facts [{:softland.store/open {}}
                  {:softland.store/ownership {:person :person.3}}
                  {:softland.store/owner-state {:seats [{:ownership (ids/item-id (ids/act-id :person.3 lane-id (uuid-of [:pick pick])) 1)
                                                         :person :person.3 :weight 1}]
                                                :T 1 :counting :weights :signatures false
                                                :voice {:dies-with-state true :taken-back true :lent false}
                                                :stops-clock :any-taken-act-on-the-fixed-path}}]}))

(defn empty-lane [lane-id]
  (mem/apply-puts mem/empty-record [[:copy :point 0 {:position 0}] [:copy [:ways] 0 [way]] [:copy [:signed-in :person.3] 0 true]]))

(defn s-making-lane-id []
  ;; faults-before-act-1: a making act whose lane id is not the hash of its
  ;; maker and its pick is refused; one whose lane id is, is taken
  (let [good (ids/lane-id :person.3 (uuid-of [:pick 5]))
        bad (uuid-of :not-made)
        a (:answer (seam/step (empty-lane good) gate (making-act good 5)))
        b (:answer (seam/step (empty-lane bad) gate (making-act bad 5)))]
    (and (= [:judged :taken] a) (= [:judged [:refused :code]] b))))

(defn s-exact-used-up []
  ;; faults-before-act-1: a cover of one exact act is used up by the act it
  ;; lets through: the same act again under another pick is refused
  (let [hex (digest/content-hex (row-act 1))
        [_ [a b]] (run-all (first-state hex) [(row-act 1) (row-act 2)])]
    (and (= [:judged :taken] a) (= :judged (first b)) (not= :taken (second b)))))

(defn voice-act [stands-on]
  (thing {:who p2 :pick 9 :place [:fixed-path] :stands-on stands-on
          :facts [{:softland.store/voice {:agrees-to (apply str (repeat 64 "a")) :under state}}]}))

(defn s-voice-on-hers []
  ;; faults-before-act-1 (`R5/V-report.md`, its third check, law 59): a voice
  ;; that names no ownership of hers is refused; one on hers is taken
  (let [[_ [a]] (run-all (first-state nil) [(voice-act [state o2])])
        [_ [b]] (run-all (first-state nil) [(voice-act [state o1])])
        [_ [c]] (run-all (first-state nil) [(voice-act [state])])
        ;; nor one by an owner in a state that is no longer current
        left {:id (uuid-of :later) :kind :ownerstate :holder :system :slot [0 0] :place :fixed :replaces state
              :payload [:body [:owners {:seats [{:id o1 :person p1 :weight 1}] :T 1 :timer nil :signatures false}]]}
        [_ [d]] (run-all (mem/apply-puts (first-state nil) (seam/writes lane -1 {:base 0 :edition 1 :time 0} {:starts [left] :ends [o2]} {}))
                         [(voice-act [])])]
    (and (= [:judged :taken] a) (= [:judged [:refused :live]] b) (= [:judged [:refused :backed]] c d))))

(defn s3-ahead []
  ;; a record stamped ahead of its task's copy of the base waits: it writes
  ;; nothing, and is judged as any other once the point has arrived
  (let [rec (first-state nil)
        th (assoc (row-act 1) :base-point 1)
        r1 (seam/step rec gate th)
        rec2 (mem/apply-puts rec [[:copy :point 1 {:position 1}]])
        r2 (seam/step rec2 gate th)]
    (and (= [:waits :ahead-of-the-copy] (:answer r1)) (= rec (:record r1)) (empty? (:puts r1))
         (= [:judged :taken] (:answer r2)))))

(defn s7-refused-changes-nothing []
  ;; a refused act changes nothing but that its id is used and that it is
  ;; found again; only a taken act moves its place's clock
  (let [rec (first-state nil)
        th (thing {:who :person.3 :pick 1 :place part :stands-on [g2] :facts [{:e (uuid-of :e) :k :title :v "x"}]})
        {r :record a :answer ps :puts} (seam/step rec gate th)
        tables (set (map first ps))]
    (and (= :refused (first (second a))) (= #{:line :ids :things :index} tables)
         (= [[:refused] [:refused :person.3]] (map #(nth % 2) (filter #(= :index (first %)) ps)))
         (nil? (mem/entry r lane [:reached part])))))

(defn s-rounds-ceiling []
  ;; the rounds of reads stop at the seam's ceiling and refuse in the code's name
  (let [greedy (assoc join/edition :needs (fn [_ have] [[:entry [:wanted (count have)]]]))
        r (seam/step (first-state nil) {:editions {1 greedy}} (row-act 1))]
    (= [:judged [:refused :code]] (:answer r))))

(defn s-no-edition []
  (let [r (seam/step (first-state nil) {:editions {2 join/edition}} (row-act 1))]
    (and (= [:waits :edition-not-held] (:answer r)) (empty? (:puts r)))))

;; law 21's clock, as the code keeps it: a lane of two owners, T 3, the timer
;; on at 10. A removal is sent by the owner who remains, with her voice for it.

(def timed
  {:seats [{:ownership o1 :person p1 :weight 2} {:ownership o2 :person p2 :weight 2}]
   :T 3 :timer 10 :counting :weights :signatures false
   :voice {:dies-with-state true :taken-back true :lent false}
   :stops-clock :any-taken-act-on-the-fixed-path})

(defn timed-state
  "The lane of two owners with `T` and the timer on, as the code's `writes`
  makes it of the acts that started it."
  []
  (let [os {:seats (mapv (fn [s] {:id (:ownership s) :person (:person s) :weight (:weight s)}) (:seats timed))
            :T (:T timed) :timer (:timer timed) :signatures false}
        items [{:id o1 :kind :ownership :holder p1 :payload [:body [:none]] :place :fixed}
               {:id o2 :kind :ownership :holder p2 :payload [:body [:none]] :place :fixed}
               {:id state :kind :ownerstate :holder :system :slot [0 0] :place :fixed :payload [:body [:owners os]]}
               {:id open-id :kind :lane :holder :system :payload [:body [:none]] :place :fixed}]]
    (mem/apply-puts mem/empty-record
                    (concat (apply concat (for [[i it] (map-indexed vector items)]
                                            (seam/writes lane (- i 100) {:base 0 :edition 1 :time 0} {:starts [it] :ends []} {})))
                            [[:copy :point 0 {:position 0}] [:copy [:ways] 0 [way]]
                             [:copy [:signed-in p1] 0 true] [:copy [:signed-in p2] 0 true]
                             [:copy [:signed-in :person.3] 0 true]]))))

(defn fixed-act [who pick time stands facts & [ends]]
  (thing {:who who :pick pick :place [:fixed-path] :time time :stands-on stands :facts facts :ends ends}))

(defn removal
  "Person 1 removes person 2, whose time has run out: her voice for it, then
  the owner act, which leaves one seat and T at the lower number."
  [time]
  (let [facts [{:softland.store/owner-state (assoc timed :seats [(first (:seats timed))] :T 2)}]
        act (fn [stands] (fixed-act p1 [:removal time] (inc time) stands facts [o2]))
        voice (fixed-act p1 [:voice time] time [o1]
                         [{:softland.store/voice {:agrees-to (digest/content-hex (act [])) :under state}}])]
    [voice (act [state (ids/item-id (:act-id voice) 0)])]))

(defn challenge [time] (fixed-act p1 [:challenge time] time [o1] [{:softland.store/challenge {:against o2}}]))
(defn here [who own time] (fixed-act who [:here time] time [own] [{:softland.store/i-am-here {}}]))

(defn- last-answer [things] (peek (second (run-all (timed-state) things))))

(defn s21-silence []
  ;; she is challenged at 5 and sends nothing on the fixed path: the removal is
  ;; refused at 14, and taken at 15 and after
  (and (= [:judged [:refused :backed]] (last-answer (into [(challenge 5)] (removal 13))))
       (= [:judged :taken] (last-answer (into [(challenge 5)] (removal 14))))
       ;; a second challenge does not start her clock again
       (= [:judged :taken] (last-answer (into [(challenge 5) (challenge 12)] (removal 14))))))

(defn s21-nothing-beside-it []
  ;; the same removal, taken by itself; with an "I am here" of hers in the same
  ;; act, before the owner state or after it, it is no removal by silence, in an
  ;; open lane and in one that is closed
  (let [closed (fn [rec] (mem/apply-puts rec [[:entry lane [:ended open-id] 0]]))
        mark {:softland.store/i-am-here {}}
        answer (fn [lane-state more]
                 (let [facts (more {:softland.store/owner-state (assoc timed :seats [(first (:seats timed))] :T 2)})
                       act (fn [stands] (fixed-act p1 :removal 16 stands facts [o2]))
                       voice (fixed-act p1 :voice 15 [o1] [{:softland.store/voice {:agrees-to (digest/content-hex (act [])) :under state}}])]
                   (peek (second (run-all (lane-state (timed-state)) [(challenge 5) voice (act [state o1 (ids/item-id (:act-id voice) 0)])])))))]
    (every? (fn [lane-state]
              (and (= [:judged :taken] (answer lane-state vector))
                   (= [:judged [:refused :backed]] (answer lane-state #(vector % mark)) (answer lane-state #(vector mark %)))))
            [identity closed])))

(defn s21-her-act []
  ;; an act of hers on the fixed path after the challenge stops her clock; an
  ;; act of another does not, nor one of hers that is refused
  (and (= [:judged [:refused :backed]] (last-answer (into [(challenge 5) (here p2 o2 9)] (removal 20))))
       (= [:judged :taken] (last-answer (into [(challenge 5) (here p1 o1 9)] (removal 20))))
       (= [:judged :taken] (last-answer (into [(challenge 5) (here p2 o1 9)] (removal 20))))
       ;; a challenge after her act starts it again, from that challenge
       (= [:judged [:refused :backed]] (last-answer (into [(challenge 5) (here p2 o2 9) (challenge 12)] (removal 20))))
       (= [:judged :taken] (last-answer (into [(challenge 5) (here p2 o2 9) (challenge 12)] (removal 21))))))

(defn s21-the-entry []
  ;; what the clock keeps: her latest act of its kind and who sent it, not the
  ;; holder of the item it started
  (let [[rec _] (run-all (timed-state) [(here p2 o2 3) (challenge 5)])
        clock #(mem/entry rec lane [:clock %1 %2])]
    (and (= 0 (:position (clock p2 :here))) (= 5 (get-in (clock p2 :here) [:challenge :time]))
         (= 5 (get-in (clock p2 :voice) [:challenge :time]))
         (= 1 (:position (clock p1 :challenge))) (nil? (clock p1 :here)))))

(defn s-a-broken-rule []
  ;; an act of the form that breaks a rule of the form (`act/rules`) is judged:
  ;; it holds its id, its row says the rule, and Live comes before the code
  (let [two (fn [stands pick] (thing {:who p2 :pick pick :place part :stands-on stands
                                      :facts [{:e (uuid-of :e) :k :title :v "x"} {:e (uuid-of :e) :k :title :v "y"}]}))
        th (two [g2] 1)
        [rec [a b]] (run-all (first-state nil) [th (two [(uuid-of :nothing)] 2)])]
    (and (= [:judged [:refused :code]] a) (= [:judged [:refused :live]] b)
         (some? (mem/held rec lane (:act-id th)))
         (= [:cell-named-twice] (:broken (get-in rec [:line lane 0]))))))

(defn s-policy-needs-T []
  ;; the base's policy changes by T (law 52): an owner who names no voice is
  ;; refused, one who names a voice for the act is not
  (with-redefs [lane ids/base-lane]
    (let [cap (fn [stands pick] (thing {:who p2 :pick pick :place [:policy] :stands-on stands
                                        :facts [{:softland.store/piece {:piece :cap :value {:counts :items-started :at-most 3}}}]}))
          voice-id (uuid-of :a-voice)
          voice {:id voice-id :kind :voice :holder p2 :src o2 :hangs true :place :fixed
                 :payload [:names [:digest (digest/content-hex (cap [] 1))] state]}
          rec (mem/apply-puts (first-state nil)
                              (concat (seam/writes lane -1 {:base 0 :edition 1 :time 0} {:starts [voice] :ends []} {})
                                      [[:entry lane [:policy [:ways]] [way]] [:entry lane [:policy [:signed-in p2]] true]
                                       [:entry lane [:ways-ever] true]]))
          ans (fn [stands] (:answer (seam/step rec {:base? true :editions editions} (cap stands 1))))]
      (and (= [:judged [:refused :backed]] (ans [o2]))
           (= [:judged [:refused :backed]] (ans [state o2]))
           (= [:judged :taken] (ans [state voice-id]))))))

(defn s-replaced-limit []
  ;; an item of a slot stands while it is the latest there: an act that stands
  ;; on a limit which another has replaced is refused
  (let [limit (fn [pick n] (thing {:who p1 :pick pick :place part :stands-on [o1] :facts [{:softland.store/limit {:at-most n}}]}))
        [l1 l2] [(limit 1 5) (limit 2 6)]
        on (fn [l pick] (thing {:who p1 :pick pick :place part :stands-on [o1 (ids/item-id (:act-id l) 0)]
                                :facts [{:e (uuid-of :e) :k :title :v "x"}]}))
        [_ answers] (run-all (first-state nil) [l1 (on l1 3) l2 (on l1 4) (on l2 5)])]
    (= [[:judged :taken] [:judged :taken] [:judged :taken] [:judged [:refused :live]] [:judged :taken]] answers)))

(defn s26-narrowed-stays []
  ;; a narrowing only takes away: one after it gives nothing back, the right to
  ;; give among it; and what no longer stands is not narrowed
  (let [right (fn [see write give] {:covers part :see see :write write :give give})
        act (fn [who pick stands facts & [ends]] (thing {:who who :pick pick :place part :stands-on stands :facts facts :ends ends}))
        item #(ids/item-id (:act-id %) 0)
        given (act p1 1 [o1] [{:softland.store/given (assoc (right true true true) :holder p2 :from o1)}])
        narrow (fn [who pick stands of r] (act who pick stands [{:softland.store/narrowing {:of of :to r}}]))
        on (fn [pick] (act p2 pick [(item given)] [{:softland.store/given (assoc (right true false false) :holder :person.3 :from (item given))}]))
        lent (act p2 6 [(item given)] [{:softland.store/lent (assoc (right true false false) :holder :person.3 :from (item given))}])
        [_ before] (run-all (first-state nil) [given (on 2)])
        [_ after] (run-all (first-state nil) [given (narrow p1 3 [o1] (item given) (right true true false))
                                              (narrow p1 4 [o1] (item given) (right true true true)) (on 5)])
        [_ gone] (run-all (first-state nil) [given lent (act p1 7 [o1] [] [(item given)])
                                             (narrow :person.3 8 [] (item lent) (right false false false))])
        taken [:judged :taken] backed [:judged [:refused :backed]]]
    (and (= [taken taken] before) (= [taken taken taken backed] after) (= [taken taken taken backed] gone))))

(defn- as-narrowed
  "Person 1 narrows what person 2 holds on the part, by one act for each
  list of covers with the rights `{:see :write}`; then person 2 writes the
  rows `row-act` makes of `picks`. The answers to the rows."
  [narrowings picks]
  (let [act (fn [pick its] (thing {:who p1 :pick [:narrow pick] :place part :stands-on [o1]
                                   :facts (mapv (fn [[covers rights]] {:softland.store/narrowing {:of g2 :to (merge {:covers covers :see true :write true :give false} rights)}}) its)}))
        row (fn [pick] (assoc-in (row-act pick) [:facts 0 :v] (str pick)))
        [_ answers] (run-all (first-state nil) (concat (map-indexed act narrowings) (map row picks)))]
    (assert (every? #{[:judged :taken]} (take (count narrowings) answers)))
    (vec (drop (count narrowings) answers))))

(defn- only-row [pick] [:exact (second part) (digest/content-hex (assoc-in (row-act pick) [:facts 0 :v] (str pick)))])
(def ^:private taken [:judged :taken])
(def ^:private not-backed [:judged [:refused :backed]])

(defn s29-narrowed-to-one-act []
  ;; narrowed to the act 1 it lets 1 through and not 2, and no narrowing after
  ;; it, to the whole part or to the act 2, changes that for 2
  (and (= [taken taken] (as-narrowed [] [2 1]))
       (= [not-backed taken] (as-narrowed [[[(only-row 1) {}]]] [2 1]))
       (= [not-backed taken] (as-narrowed [[[(only-row 1) {}]] [[part {}]]] [2 1]))
       (= [not-backed taken] (as-narrowed [[[(only-row 1) {}] [part {}]]] [2 1]))
       (= [not-backed not-backed] (as-narrowed [[[(only-row 1) {}]] [[(only-row 2) {}]] [[part {}]]] [2 1]))))

(defn s26-another-part []
  ;; narrowed to a part it is not on, it gives nothing, nor after a narrowing back
  (let [elsewhere [:part (uuid-of :another-part)]]
    (and (= [not-backed] (as-narrowed [[[elsewhere {}]]] [1]))
         (= [not-backed] (as-narrowed [[[elsewhere {}]] [[part {}]]] [1])))))

(defn s26-in-one-act []
  ;; each narrowing of one act counts, in whatever order they are said
  (let [none {:see false :write false}]
    (and (= [taken] (as-narrowed [[[part {}] [part {}]]] [1]))
         (= [not-backed] (as-narrowed [[[part none] [part {}]]] [1]))
         (= [not-backed] (as-narrowed [[[part {}] [part none]]] [1])))))

(defn s49-the-bound-is-said []
  ;; two rows of one cell break a rule of the form, and one value is over its
  ;; bound: the bound is the word, and no digest is made of the thing
  (let [facts (fn [v] [{:e (uuid-of :e) :k :title :v v} {:e (uuid-of :e) :k :title :v "y"}])
        th (fn [v] (thing {:who p2 :pick 1 :place part :stands-on [g2] :facts (facts v)}))
        [rec [a]] (run-all (first-state nil) [(th (apply str (repeat 1100000 "a")))])
        [_ [b]] (run-all (first-state nil) [(th "x")])]
    (and (= [:refused-unheld :value-too-large-for-the-store] a) (= [:judged [:refused :code]] b)
         (= [nil] (map :digest (vals (mem/run-of rec lane [:refused-unheld])))))))

(defn s60-agents-records []
  ;; whose an agent is stays known while one record of it stands
  (let [lane ids/base-lane
        x (ids/party :agent (ids/agent-id p1 (uuid-of :agent)))
        record (fn [n] {:id (uuid-of [:record n]) :kind :agentof :holder x :place [:rec p1] :payload [:body [:none]]})
        key [:policy [:agent x]]
        after (fn [rec starts ends]
                (mem/apply-puts rec (seam/writes lane 0 {:base 0 :edition 1} {:starts starts :ends (map :id ends) :base? true}
                                                 (into {[:entry key] (mem/entry rec lane key)}
                                                       (for [it ends] [[:entry [:started (:id it)]] it])))))
        held #(map first (mem/entry % lane key))
        two (-> mem/empty-record (after [(record 1)] []) (after [(record 2)] []))]
    (and (= [p1 p1] (held two)) (= [p1] (held (after two [] [(record 2)]))) (= [p1] (held (after two [] [(record 1)])))
         (empty? (held (-> two (after [] [(record 1)]) (after [] [(record 2)])))))))

(defn s19-names-no-table []
  ;; the judge names no table: edition 1's namespaces require nothing of the
  ;; record, and read only what the seam hands them
  (let [src (str (slurp "src-store/softland/store/gate/join.clj") (slurp "src-store/softland/store/gate/join_forms.clj"))]
    (not (re-find #"record\.in-memory|record\.tables|module\.|:ids lane|:entries" src))))

;; ---------------------------------------- the store's form, by the maker's hand

(def ^:private base-gate (rules/gate rules/editions-name true))
(def ^:private lanes-gate (rules/gate rules/editions-name false))

(defn- answers
  "The pure step over sends, stamped with the newest point: the record and
  the outcomes, in their order."
  [record gate sends]
  (reduce (fn [[rec out] s]
            (let [r (seam/step rec gate (hand/stamped s {:time (count out) :base (mem/copy-whole-to rec)}))]
              [(:record r) (conj out r)]))
          [record []] sends))

(def ^:private a-base
  (delay (first (answers mem/empty-record base-gate
                         (concat hand/first-acts (mapcat #(hand/her (hand/came-in %)) [2 3]) (hand/her (:record (hand/agent-of 2))))))))
(defn- no-lane-yet [] (assoc mem/empty-record :copy (:copy @a-base)))

(defn s49-policy-list []
  ;; her first key stands in the list, then 300 more
  (let [[_ out] (answers @a-base base-gate (mapcat #(hand/her (hand/another-key 2 [:k %])) (range 300)))
        taken (count (filter #(= [:judged :taken] (:answer %)) out))
        refused (drop taken out)]
    (and (= (dec (:policy-list seam/ceilings)) taken)
         (every? #(and (= [:judged [:refused :code]] (:answer %)) (= :a-list-of-the-policy-over-its-ceiling (:why (:notes %)))) refused)
         (seq refused))))

(defn s4-unheld-run-again []
  ;; as after a worker went down: the same records once more, over their own rows
  (let [l (hand/lane 2 :again)
        [made _] (answers (no-lane-yet) lanes-gate (hand/her (:make l)))
        things [(assoc (hand/stamped (first (hand/her (hand/write l 1 hand/part-a 1 :t "x"))) {:time 5 :base 1}) :facts 7)
                (assoc (hand/stamped (first (hand/her (hand/write l 2 hand/part-a 1 :t "x"))) {:time 5 :base 1}) :who (hand/person 3))
                (hand/stamped (first (hand/her (hand/write l 3 hand/part-a 1 :t "x"))) {:time 5 :base 1})]
        once (reduce (fn [rec x] (:record (seam/step rec lanes-gate x))) made things)
        twice (reduce (fn [rec x] (:record (seam/step rec lanes-gate x))) once things)
        beside (mem/run-of once (:lane l) [:refused-unheld])]
    (and (= once twice) (= 2 (count beside)) (= 2 (mem/line-length once (:lane l))))))

(defn- gate-with
  "A gate of edition 1 with some of its inputs set otherwise."
  [base? inputs]
  {:base? base? :editions {1 (join/edition-of (merge join/deployed inputs))}})

(defn- seats-another
  "What a person's lane answers when she, its one owner, seats another."
  [record gate n q]
  (let [l (hand/lane n [:seats q])
        new (hand/item (hand/act (:who l) (:lane l) :second [:fixed-path]) 0)
        acts (hand/owners-act l :second [:fixed-path]
                              [{:softland.store/ownership {:person (hand/person q)}}
                               (hand/owner-state [[(:own l) (:who l) 1] [new (hand/person q) 1]] 2)])
        out (map :answer (second (answers record gate (apply hand/her (:make l) acts))))]
    (assert (= [taken taken] (take 2 out)))
    (last out)))

(defn s16-signed-in [gate]
  ;; persons 2 and 3 have sent their first keys into their own records; 7 sent nothing
  (and (= taken (seats-another (no-lane-yet) gate 2 3))
       (= [:judged [:refused :code]] (seats-another (no-lane-yet) gate 2 7))))

(defn- deployed-now
  "The lanes' record right after the base's first acts (road (b)): nobody has
  come through a way yet."
  []
  (assoc mem/empty-record :copy (:copy (first (answers mem/empty-record base-gate hand/first-acts)))))

(defn- makes [record gate n] (:answer (peek (second (answers record gate (hand/her (:make (hand/lane n :first))))))))

(defn s16-the-way-she-came [gate]
  ;; right after the deploy its first owner makes a lane, and so does person 3,
  ;; who has no key and of whom the base holds nothing
  (and (= taken (makes (deployed-now) gate 1))
       (= taken (makes (deployed-now) gate 3))))

(defn s16-of-herself-alone []
  ;; person 1 may not seat person 4, of whom the base holds nothing
  (= [:judged [:refused :code]] (seats-another (deployed-now) lanes-gate 1 4)))

(defn s16-the-deploy-key []
  ;; by the base's record alone: the first owner's key at deploy is in it, and
  ;; nothing of person 3
  (let [gate (gate-with false {:live-way-counts-as-signed-in? false})]
    (and (= taken (makes (deployed-now) gate 1))
         (= [:judged [:refused :code]] (makes (deployed-now) gate 3)))))

;; the base keeps the keys its owners sign with

(defn- ends-her-key [n key-item signer]
  (hand/signed (hand/act (hand/person n) hand/base [:ends key-item] [:person (hand/person n)] {:ends [key-item]})
               (if (= :first signer) (hand/key-of n) signer) (if (= :first signer) n [:spare n])))

(defn s-the-one-owner-keeps-a-key [gate]
  (let [spare (hand/another-key 1 [:spare 1])
        say (fn [& acts] (mapv :answer (second (answers @a-base gate (apply hand/her acts)))))]
    (and (= [[:judged [:refused :code]]] (say (ends-her-key 1 (hand/key-of 1) :first)))
         ;; with a second key she may end the first, and then not the second
         (= [taken taken [:judged [:refused :code]]]
            (say spare (ends-her-key 1 (hand/key-of 1) :first) (ends-her-key 1 (hand/item spare 0) (hand/item spare 0))))
         ;; who is no owner may end her only key
         (= [taken] (say (ends-her-key 2 (hand/key-of 2) :first))))))

(defn- three-owners
  "Persons 1, 2 and 3 as the base's owners, each of weight 1, T 2: the acts
  that seat them, their ownerships by person, and the function of what two of
  them send to remove the third."
  []
  (let [who hand/first-owner
        shape (hand/act who hand/base :three [:fixed-path])
        own {1 hand/base-own 2 (hand/item shape 0) 3 (hand/item shape 1)}
        state (fn [ns] (hand/owner-state (mapv (fn [n] [(own n) (hand/person n) 1]) ns) 2 {:signatures true}))
        seat (assoc shape :facts [{:softland.store/ownership {:person p2}} {:softland.store/ownership {:person (hand/person 3)}} (state [1 2 3])])
        v (hand/voice who :three-voice seat hand/base-own hand/base-state)
        of-three (hand/item seat 2)]
    {:seated [(hand/by-base-owner v) (hand/by-base-owner (hand/stands seat hand/base-state (hand/item v 0)))]
     :remove (fn [gone by]
               (let [a (hand/act who hand/base [:remove gone] [:fixed-path] {:facts [(state (remove #{gone} [1 2 3]))] :ends [(own gone)]})
                     voices (mapv (fn [n] (hand/by n (hand/voice (hand/person n) [:voice-to-remove gone] a (own n) of-three))) by)]
                 (conj voices (hand/by-base-owner (apply hand/stands a of-three (map #(hand/item % 0) voices))))))}))

(defn s-T-of-the-owners-keep-keys [gate]
  ;; person 3 ends their only key: 1 and 2 still weigh T. Then 1 and 2 may not
  ;; remove 1, for of 2 and 3 only 2 could sign; they may remove 3
  (let [{:keys [seated remove]} (three-owners)
        say (fn [& acts] (mapv :answer (second (answers @a-base gate (apply hand/her (concat seated acts))))))
        gone (ends-her-key 3 (hand/key-of 3) :first)]
    (and (= [taken taken taken taken taken [:judged [:refused :code]]] (apply say gone (remove 1 [1 2])))
         (= (repeat 6 taken) (apply say gone (remove 3 [1 2])))
         ;; while all three hold keys, 1 may go; and of T's two keys neither may
         (= (repeat 5 taken) (apply say (remove 1 [1 2])))
         (= [taken taken taken [:judged [:refused :code]]] (say gone (ends-her-key 2 (hand/key-of 2) :first))))))

(defn s44-chain-of-lends
  "How many lends in a row a lane takes under the number of the base's
  policy, none when it is nil, and the answer to the next, and to a row
  written on the last."
  [gate at-most]
  (let [base (first (answers @a-base base-gate (apply hand/her (when at-most (hand/policy-acts :chain [(hand/piece :longest-chain-of-lends at-most)])))))
        l (hand/lane 2 :chain)
        lend (fn [[from-who from] i]
               (let [to (if (even? i) (hand/person 3) (:who l))]
                 (hand/act from-who (:lane l) [:lend i] hand/part-a {:stands-on [from] :facts [(hand/lent to from (hand/right hand/part-a true true true))]})))
        lends (loop [i 0 from [(:who l) (:own l)] out []]
                (if (= i 20) out (let [a (lend from i)] (recur (inc i) [(if (even? i) (hand/person 3) (:who l)) (hand/item a 0)] (conj out a)))))
        [rec out] (answers (assoc mem/empty-record :copy (:copy base)) gate (apply hand/her (:make l) lends))
        n (count (take-while #{taken} (map :answer (rest out))))
        on-the-last (hand/act (if (odd? n) (hand/person 3) (:who l)) (:lane l) :on-the-last hand/part-a
                              {:stands-on [(hand/item (nth lends (dec n)) 0)] :facts [(hand/row 1 :t "x")]})]
    [n (:answer (nth out (inc n))) (:answer (peek (second (answers rec gate (hand/her on-the-last)))))]))

(defn s44-the-ceiling [gate]
  (and (= [8 not-backed taken] (s44-chain-of-lends gate nil))
       (= [10 not-backed taken] (s44-chain-of-lends gate 10))
       (= [16 not-backed taken] (s44-chain-of-lends gate 16))
       (= [16 not-backed taken] (s44-chain-of-lends gate 17))))

(defn s-a-throw []
  (let [l (hand/lane 2 :throws)
        [made _] (answers (no-lane-yet) lanes-gate (hand/her (:make l)))
        act (hand/stamped (first (hand/her (hand/write l 1 hand/part-a 1 :t "x"))) {:time 5 :base (mem/copy-whole-to made)})
        with (fn [m] (seam/step made {:base? false :editions {1 (merge join/edition m)}} act))
        boom (fn [& _] (throw (ex-info "boom" {})))
        outs [(with {:judge boom}) (with {:needs boom}) (with-redefs [seam/clock-writes boom] (with {}))]]
    (and (every? #(= [:judged [:refused :code]] (:answer %)) outs)
         (= [:the-judge-threw :the-judge-threw :a-fold-threw] (map #(:why (:notes %)) outs))
         (every? #(= 2 (mem/line-length (:record %) (:lane l))) outs))))

(defn- as-the-module
  "One arrival driven as the module's walk drives it: the addresses of each
  round (`keys/addresses`) are made before its reads are made from memory,
  so a read that a gate's tables could not be read by throws here as it would
  there. The record in memory alone forgives some (RH2 10)."
  [record gate thing]
  (let [lane (seam/lane-of thing)]
    (loop [state (seam/begin gate thing)]
      (keys/addresses state)
      (let [wanted (seam/reads state)]
        (if (empty? wanted)
          (seam/outcome state)
          (recur (seam/resume state (mapv #(seam/read-one record lane %) wanted))))))))

(defn- past-the-seam
  "An act of a lane, driven as the module drives it, through edition 1 with
  `m` merged in."
  [m]
  (let [l (hand/lane 2 :past)
        [made _] (answers (no-lane-yet) lanes-gate (hand/her (:make l)))
        act (hand/stamped (first (hand/her (hand/write l 1 hand/part-a 1 :t "x"))) {:time 5 :base (mem/copy-whole-to made)})]
    (as-the-module made {:base? false :editions {1 (merge join/edition m)}} act)))

(defn- refused-by-the-code? [out why]
  (and (= [:judged [:refused :code]] (:answer out)) (= why (:why (:notes out)))))

(defn s-copies-that-throw []
  ;; her further key makes a point of the base, so the edition's copies are made
  (let [act (hand/stamped (first (hand/her (hand/another-key 2 :past))) {:time 50 :base (mem/copy-whole-to @a-base)})
        with (fn [copies] (as-the-module @a-base {:base? true :editions {1 (assoc join/edition :copies copies)}} act))
        boom (with (fn [& _] (throw (ex-info "boom" {}))))
        kept (with (fn [& _] {[:x] 1}))]
    (and (refused-by-the-code? boom :the-judge-threw)
         (empty? (:copies boom))
         (= [:judged :taken] (:answer kept))
         (some (fn [[t k _ v]] (and (= :copy t) (= [:x] k) (= 1 v))) (:copies kept)))))

(defn s-reads-of-no-form []
  (let [asks (fn [rd] (past-the-seam {:needs (constantly [rd])}))]
    (and (= [:judged :taken] (:answer (past-the-seam {})))
         (every? #(refused-by-the-code? (asks %) :reads-over-a-ceiling)
                 [[:first [:x] nil] [:at-or-below [:x] nil] [:last [:x] "2"] [:at-or-below [:x] 1e30]
                  [:at-or-below [:x] (bigint 1e30)] [:first [:x] 1.5] :entry '(:entry [:x]) [:held 1] [:copy [:x] 0]])
         ;; a whole number of another class than a long is no fault
         (not-any? #(refused-by-the-code? (asks %) :reads-over-a-ceiling)
                   [[:at-or-below [:x] (bigint 3)] [:at-or-below [:x] (int 3)] [:first [:x] (short 2)]]))))

(defn s-answers-of-no-form []
  (let [answers-with (fn [f] (past-the-seam {:judge (fn [ctx have] (f ((:judge join/edition) ctx have)))}))]
    (every? #(refused-by-the-code? (answers-with %) :the-judge-threw)
            [#(assoc % :notes 7) #(assoc % :effects [:x]) (fn [_] [:taken]) (fn [_] nil)
             #(assoc % :verdict :yes) #(assoc % :verdict [:refused "a text"]) #(assoc % :verdict [:refused])])))

(defn s-ways-with-words []
  ;; the base has the way of `:email` from its first acts; one of `:key` is
  ;; added, then one of `:phone`, then that of `:key` is ended
  (let [key-acts (hand/policy-acts :way-of-a-key [(hand/piece :sign-in-way :key)])
        phone-acts (hand/policy-acts :way-of-a-phone [(hand/piece :sign-in-way :phone)])
        [kw pw] [(hand/item (second key-acts) 0) (hand/item (second phone-acts) 0)]
        steps (reductions (fn [rec acts] (first (answers rec base-gate (apply hand/her acts))))
                          @a-base [key-acts phone-acts (hand/policy-acts :end-the-way-of-a-key [] [kw])])
        at (fn [rec k p] (mem/copy-at rec k p))
        ways (fn [rec] (at rec [:ways-with-words] (mem/copy-whole-to rec)))
        e {:id hand/way :word :email} k {:id kw :word :key} p {:id pw :word :phone}
        end (last steps)]
    (and (= [[e] [e k] [e k p] [e p]] (map ways steps))
         ;; the judge's list of the ways, by id, is the same
         (= (map :id (ways end)) (at end [:ways] (mem/copy-whole-to end)))
         ;; a task's copy as of the point before still gives the ended way
         (= [e k p] (at end [:ways-with-words] (dec (mem/copy-whole-to end)))))))

(defn s43-a-cell []
  ;; 300 rows in one cell from two persons, none in place of another; then one in place of all
  (let [l (hand/lane 2 :cell) q (hand/person 3)
        give (hand/act (:who l) (:lane l) :give hand/part-a {:stands-on [(:own l)] :facts [(hand/given q (:own l) (hand/right hand/part-a true true false))]})
        his (fn [pick more] (hand/act q (:lane l) pick hand/part-a {:stands-on [(hand/item give 0)] :facts [(hand/row 1 :t pick more)]}))
        rows (for [i (range 300)] (if (even? i) (his i nil) (hand/write l i hand/part-a 1 :t i)))
        [rec out] (answers (no-lane-yet) lanes-gate (apply hand/her (:make l) give rows))
        held (fn [rec p] (:held (mem/entry rec (:lane l) [:person-count hand/part-a p])))
        [after more] (answers rec lanes-gate (hand/her (his :all {:replaces (hand/item (last rows) 0)})))
        ;; stale: it names a row that is no longer the latest
        [_ late] (answers after lanes-gate (hand/her (his :late {:replaces (hand/item (last rows) 0)})))]
    (and (every? #(= [:judged :taken] (:answer %)) (concat out more))
         ;; the give counts to its giver too
         (= [150 151] [(held rec q) (held rec (:who l))])
         (= [1 1] [(held after q) (held after (:who l))])
         (= :refused (first (second (:answer (first late))))))))

(defn s-keeps-its-turn []
  (let [l (hand/lane 2 :turn)
        x (hand/stamped (first (hand/her (hand/write l 1 hand/part-a 1 :t "x"))) {:time 5 :base 1})
        turn? #(seam/keeps-its-turn? (seam/begin lanes-gate %))]
    (and (turn? x) (turn? (assoc x :base-point 1000))
         (not-any? turn? ["a text" (assoc x :facts 7) (assoc x :who (hand/person 3)) (assoc x :lane hand/base)
                          (assoc x :facts (mapv #(hand/row % :t 1) (range 1025)))]))))

(defn s-keys []
  (let [l1 (:lane (hand/lane 1 :a)) l2 (:lane (hand/lane 1 :b))
        ks (for [l [l1 l2] k [[:started l1] [:started l2] [:ended l1] [:points] [:point] [:a "b"] [:a :b] [[:a] :b] [:a [:b]] ["a b"] ["a" "b"] [:a nil] [:a]]]
             (keys/under-lane l k))]
    (and (apply distinct? ks)
         (= (keys/under-lane l1 [:last (int 1)]) (keys/under-lane l1 [:last 1])))))

;; ------------------------------------------- the index and the verdict (law 14)

(defn- an-act-with-rows
  "Her lane, made, and an act of hers that writes rows in a part."
  [pick n]
  (let [l (hand/lane 2 pick)
        [made _] (answers (no-lane-yet) lanes-gate (hand/her (:make l)))
        act (hand/act (:who l) (:lane l) [pick :rows] hand/part-a
                      {:stands-on [(:own l)] :facts (mapv #(hand/row % :k (str "v" %)) (range n))})]
    [l made (hand/stamped (first (hand/her act)) {:time 9 :base (mem/copy-whole-to made)})]))

(defn- in-the-index [rec l]
  (let [pl (second hand/part-a)]
    {:live (count (mem/index-from rec (:lane l) [:live pl] "" "\uffff" 100))
     :stale (seq (mem/index-from rec (:lane l) [:stale pl] "" "\uffff" 1))}))

(defn s14-the-index-counts-apart []
  ;; RH3 P0-1's first case: the reads ceiling set to just the verdict's reads
  (let [[l made act] (an-act-with-rows :index-apart 6)
        verdict-reads (:reads (:notes (with-redefs [seam/index-writes (fn [& _] [])] (seam/step made lanes-gate act))))
        ;; the act's ceiling and the index's both at the verdict's reads
        r (with-redefs [seam/ceilings (assoc seam/ceilings :reads verdict-reads :index-reads verdict-reads)] (seam/step made lanes-gate act))]
    (and (= [:judged :taken] (:answer r))
         (= verdict-reads (:reads (:notes r)))
         (pos? (long (:index-reads (:notes r))))
         (= {:live 6 :stale nil} (in-the-index (:record r) l)))))

(def ^:private past-the-index-ceiling
  "One read more than the index may make beside its act, as built."
  (inc (long (:index-reads seam/ceilings))))

(defn s14-an-index-past-its-ceiling []
  ;; a fold of the index that would read more than the ceiling: its parts are stale, the act taken
  (let [[l made act] (an-act-with-rows :index-over 3)
        r (with-redefs [seam/index-writes (fn [_ _ _ _ have] (doseq [i (range past-the-index-ceiling)] (get have [:entry [:x i]])) [])]
            (seam/step made lanes-gate act))]
    (and (= [:judged :taken] (:answer r))
         (= :taken (:verdict (val (last (get-in (:record r) [:line (:lane l)])))))
         (= {:live 0 :stale true} (update (in-the-index (:record r) l) :stale boolean)))))

(def sentences
  [["6. The same act sent twice is one row and one answer." s6-again
    #(with-redefs [mem/held (fn [& _] nil)] (s6-again))]
   ["6. Another thing under a used id gets its own word and changes nothing." s6-used
    #(with-redefs [digest/hex-of (let [f digest/hex-of] (fn [x] (f (dissoc x :facts))))
                    digest/weighed (let [f digest/weighed] (fn [x & more] (apply f (dissoc x :facts) more)))]
       (s6-used))]
   ["6. A thing whose id is not its sender's is refused and uses no id." s6-not-hers
    #(with-redefs [softland.store.door.declaration/stray-reason (constantly nil)] (s6-not-hers))]
   ["6 (red case). An act whose id was made for another lane is refused and uses no id." s6-other-lane
    #(with-redefs [softland.store.door.ids/made-from? (constantly true)] (s6-other-lane))]
   ["A making act whose lane id is not the hash of its maker and its pick is refused." s-making-lane-id
    #(with-redefs [ids/lane-id (fn [_ _] (uuid-of :not-made))] (s-making-lane-id))]
   ["A cover of one exact act is used up by the act it lets through." s-exact-used-up
    #(with-redefs [join/used-up (constantly [])] (s-exact-used-up))]
   ["A voice that names no ownership of hers is refused (law 59)." s-voice-on-hers
    #(with-redefs [join/standing (let [f join/standing]
                                   (fn [ctx have line a policy]
                                     (if (some (fn [st] (= :voice (:kind st))) (:starts a)) :taken (f ctx have line a policy))))]
       (s-voice-on-hers))]
   ["3. A record stamped ahead of its task's copy of the base waits, and is judged when the point has arrived." s3-ahead
    #(with-redefs [mem/copy-whole-to (constantly 5)] (s3-ahead))]
   ["7. A refused act changes nothing but that its id is used and that it is found again; only a taken act moves a clock." s7-refused-changes-nothing
    #(with-redefs [seam/writes (fn [lane & _] [[:entry lane [:reached part] {:base 0}]])] (s7-refused-changes-nothing))]
   ["The rounds of reads stop at the seam's ceiling, and the act is refused in the code's name." s-rounds-ceiling
    #(with-redefs [seam/ceilings (assoc seam/ceilings :rounds Long/MAX_VALUE :reads Long/MAX_VALUE)]
       (try (deref (future (s-rounds-ceiling)) 3000 false) (catch Throwable _ false)))]
   ["A record whose rules edition the table does not hold waits and writes nothing." s-no-edition
    #(with-redefs [seam/step (fn [rec g th] {:answer [:judged :taken] :puts [[:x]]})] (s-no-edition))]
   ["21. An owner challenged and silent for the set time is removed by those who remain; not before it is over." s21-silence
    #(with-redefs [seam/clock-writes (constantly [])] (s21-silence))]
   ["21. A removal by silence starts the owner state and nothing beside it, in an open lane and in a closed one, in whatever order the act says them." s21-nothing-beside-it
    #(with-redefs [voices/removal-by-silence? (let [f voices/removal-by-silence?] (fn [c] (f (assoc-in c [:act :starts-in-all] 1))))]
       (s21-nothing-beside-it))]
   ["21. Any taken act of hers on the fixed path stops her clock; an act of another does not." s21-her-act
    #(with-redefs [seam/clock-writes (let [f seam/clock-writes]
                                       ;; whoever sent it, the act is read as the remover's
                                       (fn [lane position effects have] (f lane position (assoc effects :sender p1) have)))]
       (s21-her-act))]
   ["21. The clock keeps her latest act of each kind by who sent it, and the earliest challenge after it." s21-the-entry
    #(with-redefs [seam/clock-kinds [:other]] (s21-the-entry))]
   ["49. An act that breaks a rule of the form holds its id, and Live comes before the code's word." s-a-broken-rule
    #(with-redefs [seam/broken-rules (constantly [])] (s-a-broken-rule))]
   ["52. A change of the base's policy takes T: without the voices it is refused." s-policy-needs-T
    #(with-redefs [join/t-backed? (constantly true)] (s-policy-needs-T))]
   ["26. A narrowing only takes away, whatever is narrowed after it." s26-narrowed-stays
    #(with-redefs [seam/narrower (fn [r1 r2] (merge-with (fn [x y] (and x y)) r1 r2))] (s26-narrowed-stays))]
   ["29. A permission narrowed to one exact act lets that act through and no other, whatever is narrowed after it or beside it." s29-narrowed-to-one-act
    #(with-redefs [seam/b-right (let [f @#'seam/b-right] (fn [r] (dissoc (f r) :exact)))] (s29-narrowed-to-one-act))]
   ["26. A permission narrowed to another part than its own gives nothing, and no narrowing after it gives it back." s26-another-part
    #(with-redefs [seam/narrower (let [f @#'seam/narrower] (fn [r1 r2] (f r1 (assoc r2 :part (:part r1)))))] (s26-another-part))]
   ["26. Of the narrowings of one permission in one act each counts." s26-in-one-act
    #(with-redefs [seam/narrower (fn [_ r2] r2)] (s26-in-one-act))]
   ["60. Whose an agent is stays known while one record of it stands." s60-agents-records
    #(with-redefs [seam/policy-writes (let [f seam/policy-writes] (fn [lane started ends _] (f lane started ends {})))] (s60-agents-records))]
   ["An act that stands on a limit which another has replaced is refused." s-replaced-limit
    #(with-redefs [gate (assoc-in gate [:editions 1 :needs]
                                  ;; the judge is not shown which limit is the latest
                                  (fn [ctx have] (remove (fn [[_ k]] (and (vector? k) (= [:slot :limit] (take 2 k)))) (join/needs ctx have))))]
       (s-replaced-limit))]
   ["49. A list of the base's policy holds at most as many entries as its ceiling: the act that would pass it is refused." s49-policy-list
    #(with-redefs [seam/over-long-list? (constantly false)] (s49-policy-list))]
   ["4. A thing that holds no id, run again after its row was written, gives the same row and moves no position." s4-unheld-run-again
    #(with-redefs [seam/number-of-a-row (let [n (atom 0)] (fn [_] (swap! n inc)))] (s4-unheld-run-again))]
   ["16. Who has sent an act into her own record in the base through a live way has signed in, and may be seated by another; of whom the base holds nothing may not." #(s16-signed-in lanes-gate)
    #(s16-signed-in (gate-with false {:signed-in-by #{:vault-entry}}))]
   ["16. Until the vault is built, a person who comes through a live way may make a lane at once, with no key and no record in the base (the store's own rule, Sid, 17 December 2026)." #(s16-the-way-she-came lanes-gate)
    #(s16-the-way-she-came (gate-with false {:live-way-counts-as-signed-in? false}))]
   ["16. The way she came through says it of her alone: she may not seat another of whom the base holds nothing." s16-of-herself-alone
    #(with-redefs [join/with-her-who-came (fn [_ policy _] (update policy :signedin into (map hand/person (range 1 9))))] (s16-of-herself-alone))]
   ["16. The base's first owner has signed in by the key that they set at deploy." s16-the-deploy-key
    #(with-redefs [seam/writes (let [f seam/writes]
                                 (fn [lane position point effects have]
                                   (f lane position point (cond-> effects (= :deploy (:way effects)) (dissoc :way)) have)))]
       (s16-the-deploy-key))]
   ["The base's one owner may not end their last key (the store's own rule, Sid, 17 December 2026)." #(s-the-one-owner-keeps-a-key base-gate)
    #(s-the-one-owner-keeps-a-key (gate-with true {:keep-base-signed-T? false}))]
   ["No act leaves the base with owners of whom those that hold a key weigh less than T, whether it ends a key or removes an owner (the same rule)." #(s-T-of-the-owners-keep-keys base-gate)
    #(s-T-of-the-owners-keep-keys (gate-with true {:keep-base-signed-T? false}))]
   ["44. A chain holds as many lends as the base's policy says, 8 where it says none, and never more than 16." #(s44-the-ceiling lanes-gate)
    #(s44-the-ceiling (gate-with false {:chain-ceiling 8}))]
   ["49. Of a thing that breaks a rule of the form and has a value over its bound, the bound is said, and no digest is made of it." s49-the-bound-is-said
    #(with-redefs [seam/arrive declaration/check] (s49-the-bound-is-said))]
   ["An edition or a fold that throws refuses the act in the code's name, at its position." s-a-throw
    #(with-redefs [seam/guarded (fn [f] (f))] (try (s-a-throw) (catch Throwable _ false)))]
   ["An edition whose copies throw refuses the act in the code's name, and nothing of it is copied: the copies are made under the guard before the act is settled (RH2 10, H4m)." s-copies-that-throw
    #(with-redefs [seam/edition-copies (fn [{:keys [edition ctx have judged]}] (vec ((:copies edition) ctx have (:effects judged))))]
       (try (s-copies-that-throw) (catch Throwable _ false)))]
   ["A read that an edition asks and that a gate's tables cannot be read by, no vector, of no shape of the judge's, or whose number is none or one that a long does not hold, refuses the act in the code's name before any read is made of it, as the module makes its reads (RH2 10, H4m)." s-reads-of-no-form
    #(with-redefs [seam/read-over? (fn [[shape _ n]] (or (not (#{:entry :at-or-below :first :last :base} shape))
                                                         (and (#{:first :last} shape) (not (<= 0 (long n) 256)))))]
       (try (s-reads-of-no-form) (catch Throwable _ false)))]
   ["An answer of the judge of no form, one that is no map, whose verdict is neither taken nor refused for a word, or whose notes or effects are no map, is the judge's failing: the act is refused in the code's name (H4m)." s-answers-of-no-form
    #(with-redefs [seam/an-answer identity] (try (s-answers-of-no-form) (catch Throwable _ false)))]
   ["The base keeps, at each of its points, its live sign-in ways in the order they were added, each with the word its piece was given, which is what the door's read gives as `:ways`: an ended way leaves them, one added later goes last, and the judge's list of the ways is the same (17 December; H4m)." s-ways-with-words
    #(with-redefs [seam/policy-writes (let [f seam/policy-writes]
                                        (fn [& args] (map (fn [[t l k v :as put]] (if (= k [:policy [:ways-with-words]]) [t l k (mapv (fn [w] (dissoc w :word)) v)] put))
                                                          (apply f args))))]
       (s-ways-with-words))]
   ["43. A row in place of a cell's latest takes every live row of the cell out of its person's count, however many there are; one that names a row before it is stale." s43-a-cell
    #(with-redefs [seam/cell-writes (let [f seam/cell-writes] (fn [& args] (map (fn [p] (assoc-in p [3 :held] {})) (apply f args))))] (s43-a-cell))]
   ["3. Only an act that would be judged keeps its turn behind one that waits in its lane; a stray and a thing refused for its form do not." s-keeps-its-turn
    #(with-redefs [seam/keeps-its-turn? (constantly true)] (s-keeps-its-turn))]
   ["14. An act whose verdict takes all the reads the ceiling allows is taken with its rows in the index: the index reads only once the verdict has all its reads, and its reads are counted apart (RH2 1, RH3 P0-1)." s14-the-index-counts-apart
    #(with-redefs [seam/index-spent (fn [state] {:rounds (:rounds state) :asked (+ (long (:asked state)) (long (:index-asked state 0)))})] (s14-the-index-counts-apart))]
   ["14. An index fold that would read more than the ceiling allows it marks its part stale, and the act is taken all the same." s14-an-index-past-its-ceiling
    #(with-redefs [seam/ceilings (assoc seam/ceilings :index-reads Long/MAX_VALUE)] (s14-an-index-past-its-ceiling))]
   ["Two keys of the judge, or of two lanes, never share a place in a table, and one key has one place whatever class its numbers are of." s-keys
    #(with-redefs [keys/under-lane (fn [l k] (str l " " (clojure.string/join " " (flatten k))))] (s-keys))]
   ["19. Edition 1 names no table: it reads only what the seam hands it." s19-names-no-table
    #(with-redefs [slurp (fn [_] "(:require [softland.store.record.in-memory :as mem])")] (s19-names-no-table))]])

(defn -main [& _]
  (let [results (for [[text ok? red] sentences]
                  (let [pass (boolean (ok?))
                        broken (boolean (try (red) (catch Throwable _ false)))]
                    (println (if pass "PASSED" "FAILED") text)
                    (println "   shown red:" (if broken "NO, it still passes with its rule broken" "FAILED with its rule broken"))
                    (and pass (not broken))))
        ok (every? true? (doall results))]
    (println (if ok "all sentences passed, each shown red" "NOT all sentences passed and shown red"))
    (shutdown-agents)
    (System/exit (if ok 0 1))))

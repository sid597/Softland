(ns softland.store.seam-proof
  "The seam and the join of brief H, part H1, pure, on the record in
  memory: the frame's sentences, and the four of `R5/faults-before-act-1.md`.
  Each sentence is run as built, then once with its rule broken (a
  `with-redefs` of the one function that holds it), and must fail there.

    clojure -M:store -m softland.store.seam-proof"
  (:require [clojure.string :as str]
            [softland.store.door.digest :as digest]
            [softland.store.door.ids :as ids]
            [softland.store.door.signature :as signature]
            [softland.store.gate.join :as join]
            [softland.store.gate.join-forms :as jf]
            [softland.store.gate.seam :as seam]
            [softland.store.record.in-memory :as mem])
  (:import [java.util UUID]))

(defn uuid-of [x] (UUID/nameUUIDFromBytes (.getBytes (pr-str x) "UTF-8")))

(def lane (uuid-of :lane))
(def part [:part (uuid-of :part)])
(def way (uuid-of :way))
(def editions (into {} (for [e (range 1 8)] [e join/edition])))
(def gate {:lane lane :base? false :editions editions})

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
  ;; name, a row of the line, and no id held
  (let [th (assoc (row-act 1) :act-id (ids/act-id p1 lane (uuid-of [:pick 1])))
        [rec [a]] (run-all (first-state nil) [th])]
    (and (= [:refused-unheld :code] a) (nil? (mem/held rec lane (:act-id th))) (= 1 (mem/line-length rec lane)))))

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
        a (:answer (seam/step (empty-lane good) {:lane good :editions editions} (making-act good 5)))
        b (:answer (seam/step (empty-lane bad) {:lane bad :editions editions} (making-act bad 5)))]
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
        [_ [c]] (run-all (first-state nil) [(voice-act [state])])]
    (and (= [:judged :taken] a) (= :refused (first (second b))) (= :refused (first (second c))))))

(defn s3-ahead []
  ;; a record stamped ahead of its task's copy of the base fails, writes
  ;; nothing, and is judged as any other once the point has arrived
  (let [rec (first-state nil)
        th (assoc (row-act 1) :base-point 1)
        r1 (seam/step rec gate th)
        rec2 (mem/apply-puts rec [[:copy :point 1 {:position 1}]])
        r2 (seam/step rec2 gate th)]
    (and (= [:fail :ahead-of-the-copy] (:answer r1)) (= rec (:record r1)) (empty? (:puts r1))
         (= [:judged :taken] (:answer r2)))))

(defn s7-refused-changes-nothing []
  ;; a refused act changes nothing but that its id is used; only a taken act
  ;; moves its place's clock
  (let [rec (first-state nil)
        th (thing {:who :person.3 :pick 1 :place part :stands-on [g2] :facts [{:e (uuid-of :e) :k :title :v "x"}]})
        {r :record a :answer ps :puts} (seam/step rec gate th)
        tables (set (map first ps))]
    (and (= :refused (first (second a))) (= #{:line :ids :things} tables)
         (nil? (mem/entry r lane [:reached part])))))

(defn s-rounds-ceiling []
  ;; the rounds of reads stop at the seam's ceiling and refuse in the code's name
  (let [greedy (assoc join/edition :needs (fn [_ have] [[:entry [:wanted (count have)]]]))
        r (seam/step (first-state nil) {:lane lane :editions {1 greedy}} (row-act 1))]
    (= [:judged [:refused :code]] (:answer r))))

(defn s-no-edition []
  (let [r (seam/step (first-state nil) {:lane lane :editions {2 join/edition}} (row-act 1))]
    (and (= [:fail :edition-not-held] (:answer r)) (empty? (:puts r)))))

(defn s19-names-no-table []
  ;; the judge names no table: edition 1's namespaces require nothing of the
  ;; record, and read only what the seam hands them
  (let [src (str (slurp "src-store/softland/store/gate/join.clj") (slurp "src-store/softland/store/gate/join_forms.clj"))]
    (not (re-find #"record\.in-memory|record\.tables|module\.|:ids lane|:entries" src))))

(def sentences
  [["6. The same act sent twice is one row and one answer." s6-again
    #(with-redefs [mem/held (fn [& _] nil)] (s6-again))]
   ["6. Another thing under a used id gets its own word and changes nothing." s6-used
    #(with-redefs [digest/hex-of (let [f digest/hex-of] (fn [x] (f (dissoc x :facts))))] (s6-used))]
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
   ["3. A record stamped ahead of its task's copy of the base fails, and is judged when the point has arrived." s3-ahead
    #(with-redefs [mem/copy-whole-to (constantly 5)] (s3-ahead))]
   ["7. A refused act changes nothing but that its id is used; only a taken act moves a clock." s7-refused-changes-nothing
    #(with-redefs [seam/writes (fn [lane & _] [[:entry lane [:reached part] {:base 0}]])] (s7-refused-changes-nothing))]
   ["The rounds of reads stop at the seam's ceiling, and the act is refused in the code's name." s-rounds-ceiling
    #(with-redefs [seam/ceilings {:rounds Long/MAX_VALUE :reads Long/MAX_VALUE :run-entries 256}]
       (try (deref (future (s-rounds-ceiling)) 3000 false) (catch Throwable _ false)))]
   ["A record whose rules edition the table does not hold fails and writes nothing." s-no-edition
    #(with-redefs [seam/step (fn [rec g th] {:answer [:judged :taken] :puts [[:x]]})] (s-no-edition))]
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

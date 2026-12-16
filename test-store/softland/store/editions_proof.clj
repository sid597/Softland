(ns softland.store.editions-proof
  "The proof of the gate's frame (`softland.store.gate.editions`), its
  records (`softland.store.record.judged`) and Live
  (`softland.store.gate.live`). No cluster and no Rama. From the
  repository's root:

    clojure -M:store -m softland.store.editions-proof

  Each sentence prints after PASSED or FAILED. Then each of 1 to 14 is run
  again on a copy of the code with one rule taken out (a var redefined for
  the run), and prints RED when its check fails there, as it must; a copy on
  which the check still passes prints NOT RED and fails the proof.

  Two things here are the proof's own and not the store's: an act id is a
  pair of sender and pick, and a reaction's id the pair of the reaction and
  `[:cause <id>]`; and the stand-in for the other two verdict functions that
  sentence 15 needs (`stand-in`), written only to give the answers that the
  Lean's `Backed` gives on those histories."
  (:require [clojure.string :as str]
            [softland.store.gate.editions :as e]
            [softland.store.gate.live :as live]
            [softland.store.record.judged :as judged])
  (:import (java.util Random)))

;; ---------------------------------------------------------------- the proof's inputs

(defn digest-of
  "What the sender sent: the act without the door's stamps."
  [act]
  (hash (dissoc act :digest :stamp :position)))

(defn sent [act] (assoc act :digest (digest-of act)))

(defn made-by? [act]
  (and (vector? (:id act)) (= (first (:id act)) (:sender act))))

(defn made-from-cause? [act]
  (= (second (:id act)) [:cause (get-in act [:cause :act])]))

(defn reaction? [party]
  (str/starts-with? (name party) "reaction."))

(defn released?
  "The act stands on a release of its sender's from that place. A release
  from another lane names no place: this lane cannot read the source."
  [line act source]
  (boolean
   (some (fn [id]
           (let [it (live/item-of line id)]
             (and (= :release (:kind it))
                  (= (:sender act) (:holder it))
                  (= source (get-in it [:holds :from])))))
         (:stands-on act))))

(def kinds
  "The rows of `MACHINE.md` §11 that the proof needs."
  {:row         {:sits :part :naming :may}
   :given       {:sits :part :naming :never}
   :lent        {:sits :part :naming :never}
   :release     {:sits :part :naming :never}
   :rule        {:sits :part :naming :never}
   :limit       {:sits :part :naming :never}
   :setting     {:sits :part :naming :never}
   :ownership   {:sits :fixed-path}
   :owner-state {:sits :fixed-path :naming :must}
   :lane        {:sits :fixed-path}
   :voice       {:sits :fixed-path}
   :challenge   {:sits :fixed-path}
   :here        {:sits :fixed-path}
   :sign-in-way {:sits :policy}})

(def take-all (constantly :taken))

(def opts
  {:made-by?         made-by?
   :made-from-cause? made-from-cause?
   :reaction?        reaction?
   :released?        released?
   :kinds            kinds
   :editions         {0 take-all 1 take-all 2 take-all}})

(defn act
  [sender pick & {:as m}]
  (sent (merge {:id [sender pick] :sender sender :place [:part 1]
                :stamp {:base 0 :edition 0 :time 0}
                :starts [] :ends [] :stands-on [] :based-on nil :cause nil}
               m)))

(defn row-start [id & {:keys [slot replaces holds] :or {slot [1 1] holds 1}}]
  {:id id :kind :row :slot slot :replaces replaces :holds holds})

(defn trail
  "Each arrival's answer and the line after it."
  [line acts o]
  (vec (rest (reductions (fn [{:keys [line]} a] (e/arrive line a o)) {:line line} acts))))

(defn verdicts [line acts o]
  (mapv (fn [{[k v] :answer}] (if (= :judged k) v [k v])) (trail line acts o)))

(defn answer [line a o] (:answer (e/arrive line a o)))

(defn three [line] (select-keys line [:started :ended :reached]))

(defn le? [a b] (every? (fn [[k v]] (<= v (get b k 0))) a))

;; ---------------------------------------------------------------- sentence 1

(defn s1 []
  (let [a1  (act :person.a 1 :starts [(row-start 10)])
        a1' (act :person.a 1 :starts [(row-start 11)])
        a2  (act :person.a 2 :ends [999])
        a2' (act :person.a 2 :starts [(row-start 12)])
        l   (e/run judged/empty-line [a1 a2] opts)]
    (and (= [:taken [:refused :live]] (verdicts judged/empty-line [a1 a2] opts))
         (= {:line l :answer [:again :taken]} (e/arrive l a1 opts))
         (= {:line l :answer [:used]} (e/arrive l a1' opts))
         (= {:line l :answer [:again [:refused :live]]} (e/arrive l a2 opts))
         (= {:line l :answer [:used]} (e/arrive l a2' opts))
         ;; judged under an id of its own, a2' would be taken
         (= [:judged :taken] (answer l (sent (assoc a2' :id [:person.a 3])) opts)))))

;; ---------------------------------------------------------------- sentence 2

(defn s2 []
  (let [bob   (act :person.b 7 :id [:person.a 7] :starts [(row-start 20)])
        alice (act :person.a 7 :starts [(row-start 20)])
        l0    judged/empty-line
        {l1 :line a1 :answer} (e/arrive l0 bob opts)
        {a2 :answer} (e/arrive l1 alice opts)]
    (and (= [:judged [:refused :not-her-id]] a1)
         (nil? (judged/held l1 [:person.a 7]))
         (= 1 (count (:record l1)))
         (= (three l0) (three l1))
         (= [:judged :taken] a2))))

;; ---------------------------------------------------------------- sentence 3

(def ground
  "A line with a row in part 1, a permission in part 1, an owner state and a
  clock on the fixed path."
  (e/run judged/empty-line
         [(act :person.a 1 :stamp {:base 3 :edition 0 :time 5}
               :starts [(row-start 10) {:id 30 :kind :given}])
          (act :person.a 2 :place :fixed-path :stamp {:base 3 :edition 0 :time 40}
               :starts [{:id 100 :kind :owner-state :slot [0 0] :replaces nil}])]
         (assoc opts :kinds (assoc-in kinds [:owner-state :naming] :may))))

(def high {:base 99 :edition 0 :time 99})

(def refused-acts
  [[opts (act :person.a 50 :stamp high :ends [999])]
   [opts (act :person.a 51 :stamp high :starts [{:id 51 :kind :here}])]
   [opts (act :person.a 52 :stamp high :starts [(row-start 52) (row-start 53)])]
   [opts (act :person.a 54 :stamp high :place :fixed-path)]
   [opts (act :person.a 55 :stamp high :starts [(row-start 55)]
              :cause {:act [:person.a 1] :place [:part 1] :chain 1})]
   [(assoc opts :editions {1 (constantly [:refused :a-rule])})
    (act :person.a 56 :stamp {:base 99 :edition 1} :starts [(row-start 56 :slot [1 2])])]
   [opts (act :person.b 58 :id [:person.a 58] :stamp high :starts [(row-start 58 :slot [1 4])])]])

(defn s3 []
  (and
   ;; L25 has no input that turns it off
   (not (contains? e/defaults :a-refused-act-uses-its-id?))
   (every? (fn [[o a]]
            (let [{l :line [k v] :answer} (e/arrive ground a o)]
              (and (= :judged k)
                   (not= :taken v)
                   (= (three ground) (three l))
                   (= (inc (count (:record ground))) (count (:record l)))
                   (= (:ids l)
                      (if (= [:refused :not-her-id] v)
                        (:ids ground)
                        (assoc (:ids ground) (:id a) {:digest (:digest a) :verdict v}))))))
          refused-acts)))

;; ---------------------------------------------------------------- sentence 4

(defn row-of [line id] (last (filter #(= id (:act %)) (:record line))))

(defn s4 []
  (let [h  [(act :person.a 1 :stamp {:base 5 :edition 1 :time 0} :starts [(row-start 1)])
            (act :person.a 2 :stamp {:base 3 :edition 2 :time 0} :starts [(row-start 2 :slot [2 1])])
            (act :person.a 3 :place [:part 2] :stamp {:base 1 :edition 0 :time 0}
                 :starts [(row-start 3)])
            (act :person.a 4 :place :fixed-path :stamp {:base 0 :edition 0 :time 100}
                 :starts [{:id 4 :kind :here}])
            (act :person.a 5 :place :fixed-path :stamp {:base 7 :edition 0 :time 0}
                 :starts [{:id 5 :kind :here}])]
        l  (e/run judged/empty-line h opts)
        at #(:judged-at (row-of l [:person.a %]))
        ;; the base (law 5, D10): an act is judged at the newest point that
        ;; exists; a taken act in the policy or a person's record adds the
        ;; next; a refused one, or one in a part, adds none
        b  (e/run judged/empty-line
                  [(act :person.a 6 :stamp {:base 2 :edition 0 :time 0} :starts [(row-start 6)])
                   (act :person.a 7 :place :policy :starts [{:id 7 :kind :sign-in-way}])
                   (act :person.a 8 :place :policy)
                   (act :person.a 9 :stamp {:base 4 :edition 0 :time 0} :starts [(row-start 9)])]
                  (assoc opts :base? true))
        bt #(:judged-at (row-of b [:person.a %]))]
    (and (= {:base 5 :edition 1} (at 1))
         (= {:base 5 :edition 2} (at 2))
         (= {:base 1 :edition 0} (at 3))
         (= {:base 0 :edition 0 :time 100} (at 4))
         (= {:base 7 :edition 0 :time 100} (at 5))
         (= {:base 0 :edition 0} (bt 6))
         (= {:base 0 :edition 0} (bt 7))
         (= {:base 1 :edition 0} (bt 8))
         (= {:base 1 :edition 0} (bt 9))
         (= 1 (:points b)))))

;; ---------------------------------------------------------------- sentence 5

(defn clocks-held?
  "After one arrival: only a taken act moves a clock, only its own place's,
  and none goes back."
  [before {after :line [k v] :answer} a]
  (let [r0 (:reached before) r1 (:reached after)]
    (if (and (= :judged k) (= :taken v))
      (and (= (dissoc r0 (:place a)) (dissoc r1 (:place a)))
           (le? (get r0 (:place a) {}) (get r1 (:place a))))
      (= r0 r1))))

(def clock-history
  [(act :person.a 1 :stamp {:base 5 :edition 0 :time 0} :starts [(row-start 1)])
   (act :person.a 2 :place [:part 2] :stamp {:base 9 :edition 2 :time 0} :ends [999])
   (act :person.a 3 :stamp {:base 2 :edition 1 :time 0} :starts [(row-start 3 :slot [1 2])])
   (act :person.a 4 :place [:part 2] :stamp {:base 1 :edition 0 :time 0} :starts [(row-start 4)])
   (act :person.a 5 :place :fixed-path :stamp {:base 0 :edition 0 :time 50}
        :starts [{:id 5 :kind :here}])
   (act :person.a 6 :place :fixed-path :stamp {:base 8 :edition 0 :time 90})
   (act :person.a 7 :place :fixed-path :stamp {:base 1 :edition 0 :time 10}
        :starts [{:id 7 :kind :here}])
   (act :person.a 8 :place [:part 3] :stamp {:base 0 :edition 0 :time 0} :starts [(row-start 8)])])

(defn s5 []
  (let [t (trail judged/empty-line clock-history opts)]
    (every? true? (map clocks-held? (cons {:reached {}} (map :line t)) t clock-history))))

;; ---------------------------------------------------------------- sentence 6

(def big-refused
  (fn [_ a _] (if (some #(< 5 (:holds % 0)) (:starts a)) [:refused :too-big] :taken)))

(defn s6 []
  (let [o1 (assoc opts :editions {1 take-all})
        o2 (assoc opts :editions {1 take-all 2 big-refused})
        h1 [(act :person.a 1 :stamp {:base 0 :edition 1} :starts [(row-start 1 :holds 9)])
            (act :person.a 2 :place [:part 2] :stamp {:base 0 :edition 1}
                 :starts [(row-start 2 :holds 9)])]
        h2 [(act :person.a 3 :stamp {:base 0 :edition 2} :starts [(row-start 3 :slot [2 2])])
            (act :person.a 4 :stamp {:base 0 :edition 1} :starts [(row-start 4 :slot [2 3] :holds 9)])
            (act :person.a 5 :place [:part 2] :stamp {:base 0 :edition 1}
                 :starts [(row-start 5 :slot [2 4] :holds 9)])]
        l1 (e/run judged/empty-line h1 o1)
        l2 (e/run judged/empty-line h1 o2)
        l3 (e/run l2 h2 o2)]
    (and (= (:record l1) (:record l2))
         (= (:record l2) (subvec (:record l3) 0 (count (:record l2))))
         ;; part 1 has reached edition 2: an act stamped 1 is judged by 2
         (= [:taken [:refused :too-big] :taken] (verdicts l2 h2 o2))
         ;; an edition the gate does not hold stops the line (L31): no row,
         ;; no id; a later act is not judged; a gate that holds the edition
         ;; goes on from the act it stopped on
         (let [a9 (act :person.a 57 :stamp {:base 0 :edition 9} :starts [(row-start 57 :slot [1 3])])
               b  (act :person.a 58 :stamp {:base 0 :edition 1} :starts [(row-start 58 :slot [1 4])])
               {s :line w :answer} (e/arrive l1 a9 o1)
               {s2 :line w2 :answer} (e/arrive s b o1)
               o9 (assoc-in o1 [:editions 9] take-all)
               {s3 :line w3 :answer} (e/arrive s2 a9 o9)]
           (and (= [:stopped 9] w) (= [:stopped 9] w2) (= s s2)
                (= (:record l1) (:record s)) (= (:ids l1) (:ids s)) (= (three l1) (three s))
                (= {:id (:id a9) :edition 9} (e/stopped s))
                (= [:judged :taken] w3) (nil? (e/stopped s3))
                (= [:judged :taken] (:answer (e/arrive s3 b o9))))))))

;; ---------------------------------------------------------------- sentence 7

(def run-history
  [(act :person.b 5 :id [:person.a 5] :starts [(row-start 1)])
   (act :person.a 5 :starts [(row-start 1)])
   (act :person.a 5 :starts [(row-start 1)])
   (act :person.a 5 :starts [(row-start 2)])
   (act :person.a 6 :stamp {:base 4 :edition 0 :time 0} :ends [999])
   (act :person.a 7 :place :fixed-path :stamp {:base 0 :edition 0 :time 30}
        :starts [{:id 7 :kind :here}])
   (act :person.a 8 :stamp {:base 1 :edition 0 :time 0} :starts [(row-start 8 :slot [1 2])])])

(defn twice-the-same? [line acts o]
  (let [t1 (trail line acts o) t2 (trail line acts o)]
    (and (= t1 t2)
         (every? true? (map (fn [a b] (= (:record a) (subvec (:record b) 0 (count (:record a)))))
                            (cons line (map :line t1)) (map :line t1))))))

(declare random-history random-opts)

(defn s7 []
  (and (twice-the-same? judged/empty-line run-history opts)
       (every? #(twice-the-same? judged/empty-line (random-history (Random. %)) random-opts)
               (range 300))))

;; ---------------------------------------------------------------- sentence 8

(defn replays? [line acts o]
  (= (three (e/run line acts o)) (e/replay line (e/run line acts o) acts)))

(defn s8 []
  (and (replays? judged/empty-line run-history opts)
       (replays? judged/empty-line clock-history opts)
       (every? #(replays? judged/empty-line (random-history (Random. %)) random-opts)
               (range 300))))

;; ---------------------------------------------------------------- sentence 9

(defn s9 []
  (let [h (fn [based]
            (mapv #(sent (assoc % :based-on based))
                  [(act :person.a 1 :starts [(row-start 1)])
                   (act :person.a 2 :starts [(row-start 2)] :stands-on [1])
                   (act :person.a 3 :ends [999])
                   (act :person.a 4 :place :fixed-path :starts [{:id 4 :kind :here}])]))]
    (= (verdicts judged/empty-line (h [1]) opts)
       (verdicts judged/empty-line (h [:nowhere 77]) opts)
       (verdicts judged/empty-line (h nil) opts))))

;; ---------------------------------------------------------------- sentence 10

(def live-ground
  (e/run judged/empty-line
         [(act :person.a 1 :starts [(row-start 10) {:id 30 :kind :given :holder :person.a}
                                    {:id 31 :kind :given :holder :person.a}
                                    {:id 32 :kind :given :holder :person.b}])
          (act :person.a 2 :ends [30])]
         opts))

(defn s10 []
  (let [v #(second (answer live-ground % opts))
        L [:refused :live]]
    (and (= L (v (act :person.a 3 :starts [(row-start 10 :slot [1 2])])))
         (= L (v (act :person.a 3 :starts [(row-start 40 :slot [1 2]) (row-start 40 :slot [1 3])])))
         (= L (v (act :person.a 3 :ends [999])))
         (= L (v (act :person.a 3 :ends [30])))
         (= L (v (act :person.a 3 :starts [(row-start 41 :slot [1 2])] :stands-on [999])))
         (= L (v (act :person.a 3 :starts [(row-start 41 :slot [1 2])] :stands-on [30])))
         ;; an act stands on a right, never on a row (law 59)
         (= L (v (act :person.a 3 :starts [(row-start 41 :slot [1 2])] :stands-on [10 31])))
         (= :taken (v (act :person.a 3 :starts [(row-start 41 :slot [1 2])] :stands-on [31])))
         ;; a right she does not hold is answered as one that is not there
         ;; (law 59, the core's C4)
         (= L (v (act :person.a 3 :starts [(row-start 41 :slot [1 2])] :stands-on [32])))
         ;; an id of the base she stands on in a draft, which the line has
         ;; not started, is let through (law 55); one the line has started
         ;; is asked as any other
         (= :taken (second (answer live-ground (act :person.a 3 :starts [(row-start 41 :slot [1 2])] :stands-on [500])
                                   (assoc opts :outside (fn [_ _ _] #{500})))))
         (= L (second (answer live-ground (act :person.a 3 :starts [(row-start 41 :slot [1 2])] :stands-on [32])
                              (assoc opts :outside (fn [_ _ _] #{32})))))
         ;; an id she may not see, or a voice of another that does not name
         ;; this act, is answered in Live's name (law 59); standing says which
         (let [a (act :person.a 3 :starts [(row-start 41 :slot [1 2])] :stands-on [31])]
           (and (= L (second (answer live-ground a (assoc opts :names-hers? (fn [_ _ o] (contains? o 500))))))
                (= :taken (second (answer live-ground a (assoc opts :names-hers? (fn [_ _ o] (contains? o 500))
                                                              :outside (fn [_ _ _] #{500})))))
                (= L (second (answer live-ground a (assoc opts :voice-counts? (fn [_ _ id] (not= 31 id))))))))
         (= :taken (v (act :person.a 3 :ends [31]))))))

;; ---------------------------------------------------------------- sentence 11

(def owner-ground
  "An owner state 100 that the line was given, and a cell with r1, then r2
  written without naming r1."
  (-> judged/empty-line
      (update :started conj {:id 100 :kind :owner-state :slot [0 0] :place :fixed-path
                             :judged-at {:base 0 :edition 0}})
      (e/run [(act :person.a 1 :starts [(row-start 1 :slot [2 2])])
              (act :person.b 2 :starts [(row-start 2 :slot [2 2])])]
             opts)))

(defn owner-act [pick id replaces]
  (act :person.a pick :place :fixed-path
       :starts [{:id id :kind :owner-state :slot [0 0] :replaces replaces}]))

(defn s11 []
  (let [v   #(second (answer %1 %2 (merge opts %3)))
        o1  (owner-act 10 200 100)
        l1  (e/run owner-ground [o1] opts)
        r3  (act :person.a 3 :starts [(row-start 3 :slot [2 2] :replaces 1)])
        r3' (act :person.a 3 :starts [(row-start 3 :slot [2 2] :replaces 2)])]
    (and (= [:refused :slot] (v owner-ground (act :person.a 4 :starts [(row-start 4) (row-start 5)]) {}))
         (= :taken (v owner-ground (act :person.a 4 :starts [(row-start 4) (row-start 5 :slot [1 2])]) {}))
         (= :taken (v owner-ground o1 {}))
         (= [:refused :live] (v l1 (owner-act 11 201 100) {}))
         (= [:refused :slot] (v l1 (owner-act 12 202 nil) {}))
         (= :taken (v l1 (owner-act 13 203 200) {}))
         (= :taken (v owner-ground r3 {}))
         (= [:refused :live] (v owner-ground r3 {:stale-in-live? true}))
         (= :taken (v owner-ground r3' {}))
         (= :taken (v owner-ground r3' {:stale-in-live? true})))))

;; ---------------------------------------------------------------- sentence 12

(defn s12 []
  (let [v     #(second (answer owner-ground % opts))
        P     [:refused :place]
        at    (fn [place start] (act :person.a 9 :place place :starts [start]))
        state {:id 300 :kind :owner-state :slot [0 0] :replaces 100}]
    ;; an owner state sent to a part names none here: one that names the fixed
    ;; path's state is refused by Live first, for naming outside its place
    (and (= P (v (at [:part 1] (dissoc state :replaces))))
         (= P (v (at [:part 1] {:id 301 :kind :voice})))
         (= P (v (at [:part 1] {:id 302 :kind :challenge})))
         (= P (v (at [:part 1] {:id 303 :kind :here})))
         (= P (v (at :fixed-path (row-start 304 :slot [5 5]))))
         (= P (v (at [:part 1] {:id 305 :kind :no-such-kind})))
         (= P (v (act :person.a 9 :place [:part 2] :ends [100])))
         (= P (v (act :person.a 9 :place :fixed-path :ends [1])))
         (= :taken (v (at :fixed-path state)))
         (= :taken (v (at :fixed-path {:id 301 :kind :voice})))
         (= :taken (v (at :fixed-path {:id 302 :kind :challenge})))
         (= :taken (v (at :fixed-path {:id 303 :kind :here})))
         (= :taken (v (at [:part 9] (row-start 304 :slot [5 5]))))
         (= :taken (v (act :person.a 9 :place [:part 1] :ends [1])))
         ;; a kind of a person's record sits in its holder's (C6); a
         ;; narrowing sits where the permission it narrows sits (law 57)
         (let [o (assoc opts :kinds (assoc kinds :key {:sits :a-persons-record} :narrowing {:sits :part}))
               w #(second (answer owner-ground % o))
               key {:id 306 :kind :key :holder :person.a}]
           (and (= :taken (w (at [:record :person.a] key)))
                (= P (w (at [:record :person.b] key)))
                (= P (w (at :fixed-path key)))
                (= :taken (w (at [:part 1] {:id 307 :kind :narrowing :src 1})))
                (= P (w (at [:part 2] {:id 307 :kind :narrowing :src 1})))
                ;; a lend of a hand sits only where what it lends sits; a
                ;; lend of a right on a part where its kind sits (C2)
                (= :taken (w (at [:part 1] {:id 308 :kind :lent :src 1 :holds [:body [:hand 1]]})))
                (= P (w (at [:part 2] {:id 308 :kind :lent :src 1 :holds [:body [:hand 1]]})))
                (= P (w (at [:part 2] {:id 308 :kind :lent :src 1 :holds [:body [:lanes]]})))
                (= :taken (w (at [:part 2] {:id 308 :kind :lent :src 1 :holds [:body [:right {:part 2}]]})))))
         ;; an end sits anywhere when its kind sits `:anywhere`
         (let [o (assoc opts :kinds (assoc kinds :row {:sits :anywhere :naming :may}))]
           (= :taken (second (answer owner-ground (act :person.a 9 :place [:part 2] :ends [1]) o)))))))

;; ---------------------------------------------------------------- sentence 13

(defn s13 []
  (let [nothing (act :person.a 1 :place :fixed-path)]
    (and (= [:judged [:refused :does-nothing]] (answer judged/empty-line nothing opts))
         (= [:judged :taken]
            (answer judged/empty-line nothing (assoc opts :refuse-an-act-that-does-nothing? false)))
         (= [:judged :taken]
            (answer judged/empty-line (act :person.a 2 :place :fixed-path :starts [{:id 2 :kind :here}])
                    opts)))))

;; ---------------------------------------------------------------- sentence 14

(def cause-ground
  (e/run judged/empty-line
         [(act :person.a 1 :starts [(row-start 10)])
          (act :person.a 2 :ends [999])
          (act :person.a 3 :place [:part 2]
               :starts [{:id 50 :kind :release :holder :reaction.r :holds {:from [:part 1]}}
                        {:id 51 :kind :release :holder :reaction.r :holds {:from nil}}])]
         opts))

(defn reacts [cause-act cause-place chain & {:as m}]
  (sent (merge {:id [:reaction.r [:cause cause-act]] :sender :reaction.r :place [:part 1]
                :stamp {:base 0 :edition 0 :time 0} :starts [(row-start 60 :slot [3 3])]
                :ends [] :stands-on [] :based-on nil
                :cause {:act cause-act :place cause-place :chain chain}}
               m)))

(defn s14 []
  (let [v #(second (answer cause-ground %1 (merge opts %2)))
        C [:refused :cause]
        F [:person.a 1]]
    (and (= :taken (v (reacts F [:part 1] 1) {}))
         ;; its id is not made from its cause
         (= C (v (reacts F [:part 1] 1 :id [:reaction.r [:cause [:person.a 99]]]) {}))
         ;; a chain longer than the maximum
         (= C (v (reacts F [:part 1] 1) {:max-causes 0}))
         (= :taken (v (reacts F [:part 1] 1) {:max-causes 1}))
         ;; with none set, the maximum is the machine's number, 8
         (= 8 (:max-causes e/defaults))
         (e/cause-chain-short-enough? {:cause {:chain 8}} (:max-causes e/defaults))
         (not (e/cause-chain-short-enough? {:cause {:chain 9}} (:max-causes e/defaults)))
         ;; outside the place of its cause, with no release and with one
         (= C (v (reacts F [:part 1] 1 :place [:part 2] :starts [(row-start 61 :slot [3 3])]) {}))
         (= :taken (v (reacts F [:part 1] 1 :place [:part 2] :starts [(row-start 61 :slot [3 3])]
                              :stands-on [50])
                      {}))
         ;; a stamp not true to an act that the line holds
         (= C (v (reacts F [:part 2] 1 :place [:part 2] :stands-on [50]) {}))
         (= C (v (reacts [:person.a 2] [:part 1] 1) {}))
         (= C (v (reacts F nil 1 :stands-on [51]) {}))
         ;; a cause the line does not hold is in another lane, and names no
         ;; place; it is refused, release or not (law 45, fourth pass)
         (= C (v (reacts [:person.z 1] [:part 1] 1) {}))
         (= C (v (reacts [:person.z 1] nil 1 :stands-on [51]) {}))
         (= C (v (reacts [:person.z 1] nil 1) {}))
         ;; a chain that is not one longer than its cause's (law 44)
         (= C (v (reacts F [:part 1] 2) {}))
         ;; a person's act with a cause, and a reaction's act with none
         (= C (v (act :person.a 9 :starts [(row-start 62 :slot [3 3])]
                      :cause {:act F :place [:part 1] :chain 1})
                 {}))
         (= C (v (act :reaction.r 9 :starts [(row-start 63 :slot [3 3])]) {})))))

;; ---------------------------------------------------------------- sentence 15: the pairs of Pairs.lean

(def A :person.a) (def B :person.b) (def C :person.c) (def D :person.d)

(defn seat-item [id who]
  {:id id :kind :ownership :holder who :place :fixed-path :judged-at {:base 0 :edition 0}})

(defn lane3
  "`aLane` of `Statements.lean`: A, B, C, each of weight 1, T = 2;
  ownerships 101, 102, 103; owner state 100; \"open\" 99."
  [timer]
  (assoc judged/empty-line :started
         [(seat-item 101 A) (seat-item 102 B) (seat-item 103 C)
          {:id 100 :kind :owner-state :holder :system :slot [0 0] :place :fixed-path
           :judged-at {:base 0 :edition 0}
           :holds {:seats {A 1 B 1 C 1} :T 2 :timer timer}}
          {:id 99 :kind :lane :holder :system :place :fixed-path :judged-at {:base 0 :edition 0}}]))

(defn base-start
  "`aBase` (ways in part 0) or `aBase3` (ways in the policy): its owners and
  its sign-in ways 7 (item 90) and 8 (item 89)."
  [ways-at]
  (update (lane3 nil) :started
          (fn [items]
            (-> (vec (remove #(= 99 (:id %)) items))
                (conj {:id 90 :kind :sign-in-way :holds 7 :place ways-at :judged-at {:base 0 :edition 0}}
                      {:id 89 :kind :sign-in-way :holds 8 :place ways-at :judged-at {:base 0 :edition 0}})))))

(defn ways-of [line]
  (set (keep #(when (and (= :sign-in-way (:kind %)) (not ((:ended line) (:id %)))) (:holds %))
             (:started line))))

(defn stand-in
  "Not the store's: the Lean's `Backed`, as far as these histories need it.
  Her sign-in way is live in the policy at the judging point; she holds each
  right she stands on; an owner act, or an end of a kind in `by-T`, has
  voices that reach T or, for an owner act, every ownership it ends has a
  challenge against it that started the set time before now."
  [policy-at by-T]
  (fn [line a point]
    (let [item   #(live/item-of line %)
          stood  (keep item (:stands-on a))
          [_ os] (last (keep #(when (= :owner-state (:kind %)) [(:id %) (:holds %)]) (:started line)))
          voices (set (keep #(when (= :voice (:kind %)) (:holder %)) stood))
          weight (reduce + 0 (map #(get-in os [:seats %] 0) voices))
          t-act? (or (some #(= :owner-state (:kind %)) (:starts a))
                     (some #(by-T (:kind (item %))) (:ends a)))
          silent (and (:timer os)
                      (some #(= :owner-state (:kind %)) (:starts a))
                      (every? (fn [e]
                                (some #(and (= :challenge (:kind %))
                                            (= (:holder (item e)) (:holds %))
                                            (<= (+ (get-in % [:judged-at :time] 0) (:timer os))
                                                (:time point 0)))
                                      (:started line)))
                              (:ends a)))]
      (if (and (or (nil? (:way a)) (contains? (policy-at (:base point)) (:way a)))
               (every? #(or (not (#{:ownership :given :lent} (:kind %))) (= (:sender a) (:holder %)))
                       stood)
               (or (not t-act?) (<= (:T os) weight) silent))
        :taken
        [:refused :backed]))))

(defn lane-opts [by-T]
  (assoc opts :editions {0 (stand-in (constantly #{7 8}) by-T)}))

(defn run-base
  "The base as `runBase` runs it with `pointsOnChange` off: every arrival
  adds a point, and an act is judged at the newest point that exists (D10),
  the base after the arrivals before it."
  [start acts by-T base?]
  (first
   (reduce (fn [[line pols] a]
             (let [policy-at #(nth pols (min % (dec (count pols))))
                   o (assoc opts :base? base? :points-on-change? false
                            :editions {0 (stand-in policy-at by-T)})
                   l (e/step (assoc line :points (dec (count pols))) a o)]
               [l (conj pols (ways-of l))]))
           [start [(ways-of start)]]
           acts)))

(defn base-verdicts [start acts by-T base?]
  (mapv :verdict (:record (run-base start acts by-T base?))))

;; The acts of Pairs.lean, in the proof's forms.
(defn p-row [id who part src v]
  (act who id :place [:part part] :starts [{:id id :kind :row :holder who :holds v :slot [1 1] :from src}]
       :stands-on [src]))
(def a-row (p-row 500 A 5 101 3))
(def d-row (p-row 501 D 5 101 3))
(def g1 (act A 301 :place [:part 5] :stands-on [101]
             :starts [{:id 301 :kind :given :holder D :holds {:part 5 :see true :write true :give true}
                       :from 101}]))
(defn end-of [id who place ends stands-on & {:as m}]
  (sent (merge (act who id :place place :ends ends :stands-on stands-on) m)))
(defn p-voice [id who seat]
  (act who id :place :fixed-path :stands-on [seat]
       :starts [{:id id :kind :voice :holder who :from seat :hangs true}]))
(defn p-challenge [id who seat against]
  (act who id :place :fixed-path :stands-on [seat]
       :starts [{:id id :kind :challenge :holder who :holds against}]))
(defn p-here [id who seat stamp]
  (act who id :place :fixed-path :stamp stamp :stands-on [seat]
       :starts [{:id id :kind :here :holder who}]))
(defn remove-bc [voices time]
  (act A 370 :place :fixed-path :stamp {:base 0 :edition 0 :time time}
       :starts [{:id 370 :kind :owner-state :holder A :slot [0 0] :replaces 100
                 :holds {:seats {A 1} :T 1 :timer 10}}]
       :ends [102 103] :stands-on (into [100] voices)))
(defn at-unused-part [a] (sent (assoc a :place [:part 77])))
(defn remove-at-once [send]
  [(p-here 800 A 101 {:base 0 :edition 0 :time 100})
   (send (p-challenge 361 A 101 B)) (send (p-challenge 362 A 101 C))
   (p-voice 363 A 101) (remove-bc [363] 0)])
(defn two-rows [c]
  (sent (update a-row :starts conj {:id 502 :kind :row :holder A :holds 9 :slot [1 c] :from 101})))
(def late (act B 701 :place [:part 3] :way 8 :stands-on [102]
               :starts [{:id 701 :kind :rule :holder B :holds {:value-at-most 5} :slot [0 0]}]))
(def revoke (end-of 700 A [:part 0] [89] [101]))
(defn end-way [voices] (end-of 704 A :policy [89] voices))
(def pass-base [(p-voice 681 A 101) (p-voice 682 B 102) (end-way [681 682])])

(def T :taken)
(def code-words #{:place :slot :not-her-id :cause :does-nothing})

(defn lean-word
  "The Lean's verdict for one of the proof's: the code's own words are
  `.code` there."
  [v]
  (cond (= :taken v) T
        (code-words (second v)) [:refused :code]
        :else v))

(def pairs
  [{:pair "theStateOnlyGrows" :lean "Pairs.lean 182-185 (edition 3): step aRow = T; step dRow = R .live (law 59, fifth pass; was R .backed), the state unchanged"
    :check #(let [l0 (lane3 nil) o (lane-opts #{})
                  {l1 :line [_ v1] :answer} (e/arrive l0 a-row o)
                  {l2 :line [_ v2] :answer} (e/arrive l0 d-row o)]
              (and (= T v1) (= (inc (count (:started l0))) (count (:started l1)))
                   (= [:refused :live] v2) (= (three l0) (three l2))))}
   {:pair "anIdStartsOnce" :lean "Pairs.lean 249-251: [T, R .live]; [T, T, R .live]"
    :check #(and (= [T [:refused :live]]
                    (map lean-word (verdicts (lane3 nil) [a-row (sent (assoc a-row :id [A 601]))] (lane-opts #{}))))
                 (= [T T [:refused :live]]
                    (map lean-word (verdicts (lane3 nil) [g1 (end-of 320 D [:part 5] [301] [])
                                                          (end-of 321 D [:part 5] [301] [])]
                                             (lane-opts #{})))))}
   {:pair "theFixedPathIsNotTheSendersChoice" :lean "Pairs.lean 930-935: [T, R .code, R .code, T, R .backed]; on the fixed path [T, T, T, T, R .backed]"
    :check #(and (= [T [:refused :code] [:refused :code] T [:refused :backed]]
                    (map lean-word (verdicts (lane3 10) (remove-at-once at-unused-part) (lane-opts #{}))))
                 (= [T T T T [:refused :backed]]
                    (map lean-word (verdicts (lane3 10) (remove-at-once identity) (lane-opts #{})))))}
   {:pair "anEndSitsWhereWhatItEndsSits" :lean "Pairs.lean 949-950: [T, R .code]; [T, T]"
    :check #(and (= [T [:refused :code]]
                    (map lean-word (verdicts (lane3 nil) [g1 (end-of 715 D [:part 77] [301] [])] (lane-opts #{}))))
                 (= [T T]
                    (map lean-word (verdicts (lane3 nil) [g1 (end-of 715 D [:part 5] [301] [])] (lane-opts #{})))))}
   {:pair "anActAddsOneItemToASlot" :lean "Pairs.lean 960-961: [R .code]; [T]"
    :check #(and (= [[:refused :code]] (map lean-word (verdicts (lane3 nil) [(two-rows 1)] (lane-opts #{}))))
                 (= [T] (map lean-word (verdicts (lane3 nil) [(two-rows 2)] (lane-opts #{})))))}
   {:pair "theBaseAtItsOwnPositionDoesNot" :lean "Pairs.lean 697-699, 704, 706: page [T, T], at own position [T, R .backed]; v3 [R .backed, T] and [T, T, T, R .backed]"
    :check #(and (= [T T] (map lean-word (base-verdicts (base-start [:part 0]) [revoke late] #{} false)))
                 (= [T [:refused :backed]]
                    (map lean-word (base-verdicts (base-start [:part 0]) [revoke late] #{} true)))
                 (= [[:refused :backed] T]
                    (map lean-word (base-verdicts (base-start :policy) [(end-way []) late] #{:sign-in-way} true)))
                 (= [T T T [:refused :backed]]
                    (map lean-word (base-verdicts (base-start :policy) (conj pass-base late) #{:sign-in-way} true))))}])

(defn s15 []
  (every? (fn [{:keys [pair check]}]
            (let [ok (try (check) (catch Throwable _ false))]
              (println (str "    " (if ok "same as the Lean: " "NOT as the Lean: ") pair))
              ok))
          pairs))

;; ---------------------------------------------------------------- sentence 16: generated histories

(def random-opts
  (assoc opts :editions {0 take-all 1 take-all
                         2 (fn [_ a _] (if (some #(odd? (:holds % 0)) (:starts a)) [:refused :odd] :taken))}))

(defn- pick [^Random r xs] (nth xs (.nextInt r (count xs))))
(defn- n [^Random r k] (.nextInt r (int k)))

(defn random-act
  "Mostly an act that could be taken: its kinds sit at its place, and what it
  ends or stands on was started before, most of the time. Then repeats,
  another thing under a used id, another sender's id, and reactions."
  [^Random r prev]
  (let [sender (pick r [:person.a :person.b])
        place  (pick r [[:part 1] [:part 2] :fixed-path])
        seen   (vec (distinct (mapcat #(map :id (:starts %)) prev)))
        old-id #(if (and (seq seen) (pos? (n r 4))) (pick r seen) (n r 40))
        start  (fn []
                 (let [k (if (zero? (n r 8))
                           (n r 3)
                           (if (= :fixed-path place) 1 (pick r [0 2])))]
                   (case (int k)
                     0 (row-start (n r 40) :slot [1 (n r 2)] :holds (n r 4)
                                  :replaces (when (zero? (n r 3)) (old-id)))
                     1 {:id (n r 40) :kind :here}
                     2 {:id (n r 40) :kind :given :holds (n r 4)})))
        fresh  (act sender (n r 6) :place place
                    :stamp {:base (n r 6) :edition (n r 3) :time (n r 60)}
                    :starts (vec (repeatedly (n r 3) start))
                    :ends (vec (repeatedly (if (zero? (n r 4)) 1 0) old-id))
                    :stands-on (vec (repeatedly (if (zero? (n r 3)) 1 0) old-id))
                    :based-on (n r 3))]
    (case (int (if (seq prev) (n r 12) 11))
      0 (pick r prev)
      1 (let [p (pick r prev)] (sent (assoc fresh :id (:id p) :sender (first (:id p)))))
      2 (sent (assoc fresh :id [(if (= :person.a sender) :person.b :person.a) (n r 6)]))
      3 (let [cause (:id (pick r prev))]
          (sent (assoc fresh :id [:reaction.r [:cause cause]] :sender :reaction.r
                       :cause {:act cause :place (pick r [nil [:part 1] [:part 2] :fixed-path])
                               :chain (inc (n r 3))})))
      (sent (assoc fresh :id [sender (n r 40)])))))

(defn random-history [^Random r]
  (reduce (fn [prev _] (conj prev (random-act r prev))) [] (range 12)))

(defn refused-held?
  "Sentence 3 after one arrival."
  [before {after :line [k v] :answer} a]
  (cond
    (and (= :judged k) (= :taken v)) true
    (not= :judged k) (= before after)
    :else (and (= (three before) (three after))
               (= (:ids after)
                  (if (= [:refused :not-her-id] v)
                    (:ids before)
                    (assoc (:ids before) (:id a) {:digest (:digest a) :verdict v}))))))

(defn s16 []
  (every? (fn [seed]
            (let [h  (random-history (Random. seed))
                  t  (trail judged/empty-line h random-opts)
                  bs (cons judged/empty-line (map :line t))]
              (and (every? true? (map refused-held? bs t h))
                   (every? true? (map clocks-held? bs t h))
                   (twice-the-same? judged/empty-line h random-opts))))
          (range 10000)))

;; ---------------------------------------------------------------- sentence 17: the base's first acts (D1)

(def deploy-kinds (assoc kinds :key {:sits :a-persons-record}))

(defn deploy-opts [base?] (assoc opts :base? base? :kinds deploy-kinds))

(def first-key (act A 1 :place [:record A] :starts [{:id 11 :kind :key :holder A}]))
(defn seat-act [who pick o-id s-id & {:keys [slot] :or {slot [0 0]}}]
  (act who pick :place :fixed-path
       :starts [{:id o-id :kind :ownership :holder who}
                {:id s-id :kind :owner-state :holder who :slot slot :holds {:seats {o-id 1}}}]))
(def first-voice (act A 3 :place :fixed-path :starts [{:id 13 :kind :voice :holder A}]))
(def first-way (act A 4 :place :policy :starts [{:id 7 :kind :sign-in-way}]))

(defn s17 []
  (let [o  (deploy-opts true)
        ;; her first key, her seat and the base's first owner state, her
        ;; voice, the first sign-in way: all four taken
        ok (verdicts judged/empty-line [first-key (seat-act A 2 21 22) first-voice first-way] o)
        ;; once a way has been started the lock is closed for good: a new
        ;; owner state into an empty slot that names none is refused
        closed (verdicts judged/empty-line
                         [first-key first-way (seat-act A 2 21 22)] o)
        ;; only the base's first owner: B's seat after A's key
        other  (verdicts judged/empty-line [first-key (seat-act B 2 21 22)] o)
        ;; not in a lane, and not with no first key
        lane   (verdicts judged/empty-line [first-key (seat-act A 2 21 22)] (deploy-opts false))
        no-key (verdicts judged/empty-line [(seat-act A 2 21 22)] o)
        ;; the first owner act ends nothing and starts only her seat and its state
        three  (verdicts judged/empty-line
                         [first-key (update (seat-act A 2 21 22) :starts conj
                                            {:id 23 :kind :voice :holder A})] o)]
    (and (= [T T T T] ok)
         (= [T T [:refused :slot]] closed)
         (= [T [:refused :slot]] other)
         (= [T [:refused :slot]] lane)
         (= [[:refused :slot]] no-key)
         (= [T [:refused :slot]] three))))

;; ---------------------------------------------------------------- sentence 18: which line (D2)

(defn id-lane [id] (when (vector? id) (get id 2)))
(defn lane-act [who pick lane & {:as m}]
  (sent (merge (act who pick :starts [(row-start (+ 900 pick))]) {:id [who pick lane]} m)))

(defn s18 []
  (let [o     (assoc opts :id-lane id-lane)
        five  (assoc o :lane 5)
        a1    (lane-act A 1 5)
        a2    (lane-act A 2 0)
        lane5 (e/run judged/empty-line [a1 a2] five)]
    (and (= [T [:refused :lane]] (verdicts judged/empty-line [a1 a2] five))
         ;; the refused id is used, and the record is read before the lane
         (= [:again [:refused :lane]] (answer lane5 a2 five))
         (= [:used] (answer lane5 (lane-act A 2 0 :place [:part 2]) five))
         ;; the base holds the code's constant
         (= [[:refused :lane] T] (verdicts judged/empty-line [a1 a2] (assoc o :base? true)))
         ;; a line that does not say reads its first taken picked id; a
         ;; refused act sets no lane
         (= [[:refused :slot] T [:refused :lane]]
            (verdicts judged/empty-line
                      [(lane-act A 3 6 :starts [(row-start 930) (row-start 931)]) a1 a2] o))
         ;; a caused id, or none, is not asked
         (= [T T] (verdicts judged/empty-line [a1 (act A 4 :starts [(row-start 940)])] five)))))

;; ---------------------------------------------------------------- sentence 19: everyone (D6)

(defn s19 []
  (let [give (act A 1 :starts [{:id 50 :kind :given :holder :everyone :holds {:part 1 :see true}}])
        mine (act A 2 :starts [{:id 51 :kind :given :holder A :holds {:part 1 :see true}}])
        on   (fn [pick src] (act B pick :stands-on [src] :starts [(row-start (+ 60 pick))]))]
    (= [T T T [:refused :live]]
       (verdicts judged/empty-line [give mine (on 3 50) (on 4 51)] opts))))

;; ---------------------------------------------------------------- the copies with one rule taken out

(defn named-latest-copy
  "`live/named-latest?` with its test of the latest item replaced by `latest?`."
  [latest?]
  (fn [line act kinds stale-in-live?]
    (every? (fn [{:keys [replaces kind slot]}]
              (or (nil? replaces)
                  (let [it (live/item-of line replaces)]
                    (and (some? it) (some? slot)
                         (= kind (:kind it)) (= (:place act) (:place it)) (= slot (:slot it))
                         (latest? line it (get-in kinds [kind :naming]) stale-in-live?)))))
            (:starts act))))

(def reds
  {1  [["the record of ids is not read" {#'judged/held (constantly nil)}]]
   2  [["an id not made from its sender passes"
        {#'e/inputs (let [f @#'e/inputs] (fn [o] (assoc (f o) :made-by? (constantly true))))}]
       ["an id not made from its sender is kept as used"
        {#'judged/add-row (fn [line a v p]
                            (-> (update line :record conj (judged/row a v p))
                                (assoc-in [:ids (:id a)] {:digest (:digest a) :verdict v})))}]]
   3  [["a refused act is taken as well" {#'e/taken? (constantly true)}]]
   4  [["the place's clock is not read"
        {#'e/judging-point (fn [_ a _] (select-keys (:stamp a) [:base :edition]))}]
       ["the later stamp is taken whole, not coordinate by coordinate"
        {#'e/later-of (fn [a b] (cond (nil? b) a (nil? a) b (>= (:base a 0) (:base b 0)) a :else b))}]
       ["the base judges at the stamp, not at the position"
        {#'e/judging-point (let [f @#'e/judging-point] (fn [l a o] (f l a (assoc o :base? false))))}]
       ["a base act is stamped one past the newest point (D10)"
        {#'e/base-point (fn [l] (inc (or (:points l) 0)))}]
       ["every base act adds a point"
        {#'e/adds-a-point? (constantly true)}]]
   5  [["a taken act moves every clock"
        {#'e/move-clock (fn [reached place point]
                          (into {} (map (fn [[k v]] [k (e/later-of v point)]))
                                (update reached place e/later-of point)))}]]
   6  [["the newest edition judges"
        {#'e/edition-of (fn [editions _] (get editions (apply max (keys editions))))}]
       ["a stopped line goes on judging" {#'e/stopped (constantly nil)}]]
   7  [["a row reads a clock" {#'judged/row (let [f @#'judged/row]
                                               (fn [a v p] (assoc (f a v p) :door-time (System/nanoTime))))}]
       ["an arrival writes over an earlier row of its id"
        {#'judged/keep-judged (fn [line a v p]
                                (-> line
                                    (update :record (fn [rs] (conj (vec (remove #(= (:id a) (:act %)) rs))
                                                                   (judged/row a v p))))
                                    (assoc-in [:ids (:id a)] {:digest (:digest a) :verdict v})))}]]
   8  [["a row keeps the act's own stamp, not its judging point"
        {#'judged/row (let [f @#'judged/row] (fn [a v _] (f a v (:stamp a))))}]]
   9  [["Live reads :based-on"
        {#'live/stood-on-live? (let [f @#'live/stood-on-live?]
                                 (fn [line a stands?]
                                   (and (f line a stands?)
                                        (every? #(stands? line %) (filter integer? (:based-on a))))))}]]
   10 [["an id it starts need not be new" {#'live/starts-new? (constantly true)}]
       ["standing is not asked what she may see" {#'e/names-only-hers? (constantly true)}]
       ["an id it ends need not stand" {#'live/ends-live? (constantly true)}]
       ["an id it stands on need not stand" {#'live/stood-on-live? (constantly true)}]]
   11 [["an act may add two items to a slot" {#'e/once-per-slot? (constantly true)}]
       ["a named owner state need not be the latest"
        {#'live/named-latest? (named-latest-copy (constantly true))}]
       ["a named row is always held to be the latest"
        {#'live/named-latest? (named-latest-copy (fn [line it _ _] (live/latest-of-slot? line it)))}]
       ["a named row is never held to be the latest"
        {#'live/named-latest? (named-latest-copy (fn [line it naming _]
                                                   (or (= :may naming) (live/latest-of-slot? line it))))}]]
   12 [["an act sits where its sender sends it" {#'e/placed? (constantly true)}]
       ["a record admits only its own word" {#'e/sits-at? (fn [s p _] (= s p))}]
       ["a lend of a hand sits where its kind sits" {#'e/lends-only-from-its-source? (constantly false)}]
       ["an end sits only where the act sits"
        {#'e/end-placed? (fn [line act _ id] (= (:place act) (:place (live/item-of line id))))}]]
   13 [["an act that does nothing is judged" {#'e/does-nothing? (constantly false)}]]
   14 [["anyone may send an act with a cause" {#'e/cause-sent-by-a-reaction? (constantly true)}]
       ["its id need not come from its cause"
        {#'e/inputs (let [f @#'e/inputs] (fn [o] (assoc (f o) :made-from-cause? (constantly true))))}]
       ["no chain is too long" {#'e/cause-chain-short-enough? (constantly true)}]
       ["with none set, a chain has no maximum"
        {#'e/defaults (assoc e/defaults :max-causes Long/MAX_VALUE)}]
       ["the stamp of a cause is believed" {#'e/cause-true-to-the-line? (constantly true)}]
       ["a reaction's act may sit anywhere" {#'e/cause-in-its-place? (constantly true)}]]
   17 [["the base's first owner state must name one" {#'e/first-seat? (constantly false)}]
       ["the deploy's lock never closes" {#'e/deploy-open? (fn [_ in] (boolean (:base? in)))}]]
   18 [["the lane is not asked" {#'e/lane-fault? (constantly false)}]
       ["a line that does not say reads no lane"
        {#'e/line-lane (fn [_ {:keys [base? lane base-lane]}] (cond base? base-lane (some? lane) lane))}]
       ["the lane is asked before the record"
        {#'judged/held (let [f @#'judged/held]
                         (fn [l i] (when-not (and (vector? i) (some? (get i 2))) (f l i))))}]]
   19 [["a give to everyone is stood on only by its holder" {#'live/everyone ::nobody}]]})

;; ---------------------------------------------------------------- the run

(def sentences
  [[1 "An act that arrives under an id the line holds is not judged: with the kept digest it is answered with the kept verdict, with another digest it gets its own word, and in both cases the line is unchanged." s1]
   [2 "A thing whose id is not made from its own sender is refused and its id is not used." s2]
   [3 "A refused act changes nothing but that its id is used, and no input turns that off." s3]
   [4 "An act is judged at the later of its own stamp and what its place has reached, each coordinate by itself; in the base, at its own position." s4]
   [5 "Only a taken act moves a clock, it moves only the clock of its own place, and no clock goes back." s5]
   [6 "An act is judged by the function of the rules edition in its judging point, and adding an edition changes no row that was judged under an older one; an edition the gate does not hold stops the line, judging nothing and using no id, until a gate that holds it goes on from that act." s6]
   [7 "A second run over the same acts and stamps gives the same record, ids, started, ended and reached; and an arrival changes no earlier row." s7]
   [8 "A run that reads the kept verdicts and judges nothing gives the same started, ended and reached as the run that judged." s8]
   [9 "Changing `:based-on` changes no verdict." s9]
   [10 "Each id an act starts is new, each id it ends by name is started and not ended, and each id it stands on stands; an act that breaks one is refused in Live's name." s10]
   [11 "An act adds at most one item to a slot; an owner state that does not name the latest one is refused; a row that names a row which is no longer the latest of its cell is refused in Live's name only when the caller says so." s11]
   [12 "An owner act, a voice, a challenge and an \"I am here\" are taken only on the fixed path, a row only in a part, a lend of a hand or of the right to make lanes only where what it lends sits, and an end only where the thing it ends sits unless its kind sits anywhere." s12]
   [13 "An act that starts nothing and ends nothing is refused." s13]
   [14 "A stored reaction's act whose id is not made from its cause, whose chain is longer than the maximum, which sits outside the place of its cause with no release, or whose stamp is not true to an act that the line itself holds, is refused; a person's act that carries a cause is refused; with no maximum set, the maximum is the machine's 8." s14]
   [15 "The histories of `Pairs.lean` for `theStateOnlyGrows`, `anIdStartsOnce`, `theFixedPathIsNotTheSendersChoice`, `anEndSitsWhereWhatItEndsSits`, `anActAddsOneItemToASlot` and `theBaseAtItsOwnPositionDoesNot` give the answers the Lean gives." s15]
   [16 "On 10,000 generated histories, sentences 3, 5 and 7 hold after every act." s16]
   [17 "In the base, while it has never started a sign-in way, its first owner (the holder of its first item, a key) may start her seat and the base's first owner state in one act that names no state; not once a way was started, not from anyone else, not in a lane, not with no first key, not with a third start." s17]
   [19 "An item held by everyone is stood on by any sender; an item held by another person is not." s19]
   [18 "A picked id that holds another lane than the line's (the base's constant, the lane's number, or, unsaid, the lane of its first taken picked id) is refused in the code's name and uses its id; the record is read first; a caused id is not asked." s18]])

(defn- holds? [f]
  (try (boolean (f)) (catch Throwable _ false)))

(defn -main [& _]
  (let [passed (doall
                (for [[k text f] sentences]
                  (let [ok (holds? f)]
                    (println (str (if ok "PASSED " "FAILED ") k ". " text))
                    ok)))
        red    (doall
                (for [[k text f] sentences
                      [rule redefs] (get reds k)]
                  (let [ok (not (with-redefs-fn redefs #(holds? f)))]
                    (println (str (if ok "RED " "NOT RED ") k ". " text "  [taken out: " rule "]"))
                    [k ok])))
        reds-ok (and (every? second red)
                     (every? (set (map first red)) (range 1 15)))]
    (println)
    (println (str (count (filter true? passed)) " of " (count sentences) " passed; "
                  (count (filter second red)) " of " (count red) " copies went red, covering "
                  (count (set (map first (filter second red)))) " of the " (count reds)
                  " sentences that have copies."))
    (shutdown-agents)
    (System/exit (if (and (every? true? passed) reds-ok) 0 1))))

(ns softland.store.act-proof
  "The proof of the act's form, edition 1 made again, and of its ids. It
  needs no cluster. One command, from the repository root:

    clojure -M:store -m softland.store.act-proof

  It prints each of its sentences after PASSED or FAILED, prints each thing
  that it showed on a line that starts with SHOWN, prints those lines again
  together at the end, and exits with a status that is not zero when a
  check fails. A sentence of brief A (`R4/builds/A.md`, \"What done is\")
  starts with its number, as `[A 5]`; the others hold the form's values,
  parties and order.

  The form that it checks is `R4/shapes.md` §§1, 4 and 6, on Sid's answers
  Q1, Q2, Q9, Q11, Q16 and R1, R2 (`R3/sitting-2-answers.md`,
  `R3/replies-after-run-3.md`). Where a case reads a declaration, it reads
  it from `softland.store.act`; where the proof writes the form out a second
  time, as literals, it does so on purpose: a change of the form is then
  made in two places.

  State. The proof owns one atom: the lines that it showed, for the recap."
  (:require [clojure.test :refer [deftest is run-tests]]
            [softland.store.act :as act]
            [softland.store.door.ids :as ids])
  (:import [java.util UUID]))

(defonce ^{:private true
           :doc "The lines that the proof has printed with SHOWN, in order."}
  shown-lines (atom []))

(defn- shown
  [& xs]
  (let [line (apply print-str "SHOWN" xs)]
    (swap! shown-lines conj line)
    (println line)
    (flush)))

;; ------------------------------------------------------------------ cases

(defn- outcome
  "Takes a case. Gives what its function gave, or [:threw the class] when it
  threw."
  [[_ f _]]
  (try (f)
       (catch Throwable t [:threw (.getSimpleName (class t))])))

(defn- holds
  "Checks each case of a group: its function must give what the case says.
  Prints each case's sentence after PASSED or FAILED. Gives the number of
  cases."
  [cases]
  (doseq [[what _ expected :as c] cases]
    (let [got (outcome c)
          ok (is (= expected got) what)]
      (println (if ok "PASSED" "FAILED") what)
      (when-not ok (println "  expected:" (pr-str expected)) (println "  got:     " (pr-str got)))))
  (count cases))

(defn- verdict
  "What a parse gave, as one word: :ok, or the reason of its refusal."
  [parsed]
  (if (and (map? parsed) (contains? parsed :ok)) :ok (:refuse parsed)))

(defn- verdicts-of
  [xs]
  (mapv #(verdict (act/parse %)) xs))

;; ---------------------------------------------------------------- fixtures

(defn- u
  "A fixed UUID, so that each id of the proof is the same in each run."
  [n]
  (UUID. 0 n))

(def ^:private asha :person.asha)
(def ^:private ben :person.ben)
(def ^:private lane "A lane that Asha made, with the pick 1." (ids/lane-id asha (u 1)))
(def ^:private other-lane (ids/lane-id ben (u 1)))
(def ^:private base ids/base-lane)
(def ^:private scout "Asha's agent, made from her and the pick 7." (ids/party :agent (ids/agent-id asha (u 7))))
(def ^:private a-row {:e :note-1 :k :title :v "a text"})

(defn- act
  "Asha's act into a part of her lane, standing on one id, with one row;
  each pair given replaces a field."
  [& kvs]
  (let [base-act {:version 1 :who asha :lane lane :pick (u 2) :place [:part :notes]
                  :stands-on [(u 3)] :facts [a-row]}]
    (if (seq kvs) (apply assoc base-act kvs) base-act)))

(defn- in-base
  [place & facts]
  (act :lane base :place place :facts (vec facts)))

(defn- one-form
  "The one form of an act given in its one form, with what parse fills in."
  [x]
  (merge {:based-on {} :ends []} x))

(defrecord Thing [e k])

(defn- nested
  "The number 1 inside n vectors."
  [n]
  (loop [v 1 i 0] (if (< i n) (recur [v] (inc i)) v)))

;; ------------------------------------------------------------- the declaration

(def ^:private declaration-cases
  [["the nine fields of an act, written out here a second time"
    (fn [] act/act-parts)
    #{:version :who :lane :pick :place :stands-on :based-on :facts :ends}]
   ["the four fields that the content digest covers, in order"
    (fn [] act/content-parts)
    [:version :place :facts :ends]]
   ["the list of fields before it was made again, written out here a second time"
    (fn [] act/old-list)
    #{:version :who :lane :permission :based-on :facts}]
   ["the kinds of edition 1, written out here a second time: seventeen store keys"
    (fn [] (set (keys act/kinds)))
    #{:softland.store/given :softland.store/lent :softland.store/narrowing :softland.store/ownership
      :softland.store/owner-state :softland.store/open :softland.store/voice :softland.store/challenge
      :softland.store/i-am-here :softland.store/setting :softland.store/limit :softland.store/piece
      :softland.store/hand :softland.store/key :softland.store/leave :softland.store/whose-agent
      :softland.store/right-to-make-lanes}]
   ["the kinds that wait for a later edition"
    (fn [] act/waiting-kinds)
    #{:softland.store/rule :softland.store/global-rule :softland.store/release :softland.store/hold}]
   ["the settings and the pieces of the policy of edition 1, by name"
    (fn [] [(set (keys act/setting-values)) (set (keys act/piece-values))])
    [#{:depot :builds-on :marked-keys :who-may-read-acts}
     #{:cap :longest-chain-of-lends :who-may-make-a-lane :pace-of-making-lanes :door-distances :sign-in-way}]]
   ["the act's rules, in the order of the checks"
    (fn [] (mapv first act/rules))
    [:place-in-its-lane :stands-on-names-each-once :ends-names-each-once :does-something
     :each-row-says-a-state :each-row-says-one-state :one-row-for-a-cell :no-row-replaces-its-own-act
     :each-setting-fits-its-name :each-piece-fits-its-name]]
   ["an act in its one form: each part there, :based-on {} and :ends [] when left out, and to parse that again gives the same"
    (fn [] (let [{got :ok} (act/parse (act))] [got (:ok (act/parse got))]))
    [(one-form (act)) (one-form (act))]]])

;; ------------------------------------------------------------------- the ids

(def ^:private id-cases
  [["[A 1] For each kind of id, the same inputs give the same id, and another input gives another."
    (fn []
      (let [same? (fn [kind & inputs] (= (apply ids/id-of kind inputs) (apply ids/id-of kind inputs)))]
        [(same? :act asha lane (u 2)) (same? :lane asha (u 2)) (same? :agent asha (u 2))
         (same? :run asha (u 2)) (same? :item (u 9) 0)
         (not= (ids/act-id asha lane (u 2)) (ids/act-id ben lane (u 2)))
         (not= (ids/act-id asha lane (u 2)) (ids/act-id asha other-lane (u 2)))
         (not= (ids/act-id asha lane (u 2)) (ids/act-id asha lane (u 3)))
         (not= (ids/lane-id asha (u 2)) (ids/lane-id ben (u 2)))
         (not= (ids/lane-id asha (u 2)) (ids/lane-id asha (u 3)))
         (not= (ids/agent-id asha (u 2)) (ids/agent-id ben (u 2)))
         (not= (ids/agent-id asha (u 2)) (ids/agent-id asha (u 3)))
         (not= (ids/run-id asha (u 2)) (ids/run-id ben (u 2)))
         (not= (ids/run-id asha (u 2)) (ids/run-id asha (u 3)))
         (not= (ids/item-id (u 9) 0) (ids/item-id (u 8) 0))
         (not= (ids/item-id (u 9) 0) (ids/item-id (u 9) 1))]))
    (vec (repeat 16 true))]

   ["each id is 16 bytes, written as a UUID of version 8 with its variant set: five kinds"
    (fn [] (mapv (fn [id] [(uuid? id) (.version ^UUID id) (.variant ^UUID id)])
                 [(ids/act-id asha lane (u 2)) (ids/lane-id asha (u 2)) (ids/agent-id asha (u 2))
                  (ids/run-id asha (u 2)) (ids/item-id (u 9) 0)]))
    (vec (repeat 5 [true 8 2]))]

   ["the ids of this edition, fixed for good: an act's, a lane's, an agent's, a run's and an item's from fixed inputs, the base's, and an agent's party, each held to its literal (B4), and each made by id-of as its kind's own function makes it. A change to the words an id is made from, to its hash or to the text of its inputs fails here."
    (fn [] (let [made [(ids/act-id asha (u 1) (u 2)) (ids/lane-id asha (u 2)) (ids/agent-id asha (u 2))
                       (ids/run-id asha (u 2)) (ids/item-id (u 9) 0) ids/base-lane]]
             [(mapv str made)
              (= made [(ids/id-of :act asha (u 1) (u 2)) (ids/id-of :lane asha (u 2)) (ids/id-of :agent asha (u 2))
                       (ids/id-of :run asha (u 2)) (ids/id-of :item (u 9) 0) (ids/id-of :lane :system (u 0))])
              (ids/party :agent (ids/agent-id asha (u 7)))]))
    [["fbd04ec6-9179-811c-9e2b-811cd930d015" "c58643d7-79d1-80d9-b8a6-9a94f035bc28" "1790dff4-8810-8de5-8dca-f1ebf74de516"
      "ba73d5d0-e649-8207-a368-0b92ab849fd0" "ae6893a6-20a5-8751-850e-2f0a1d6200c7" "854baadd-043a-8101-a02d-6512de3ba73c"]
     true
     :agent.2e451d7b-5ea9-8bf5-ba9a-ba23109245f8]]

   ["[A 2] An id of one kind is never equal to an id of another kind made from the same inputs: a lane's, an agent's and a run's from one person and one pick."
    (fn [] (let [made [(ids/lane-id asha (u 2)) (ids/agent-id asha (u 2)) (ids/run-id asha (u 2))]]
             [(count (set made)) (= (ids/act-id asha (u 2) (u 3)) (ids/item-id (u 2) 3))]))
    [3 false]]

   ["[A 3] The check of an id says yes for the inputs it was made from and no for any other sender, lane, pick, person, act id or index."
    (fn []
      (let [a (ids/act-id asha lane (u 2))
            l (ids/lane-id asha (u 2))
            g (ids/agent-id asha (u 2))
            r (ids/run-id asha (u 2))
            i (ids/item-id a 4)]
        [[(ids/made-from? :act a asha lane (u 2))
          (ids/made-from? :lane l asha (u 2))
          (ids/made-from? :agent g asha (u 2))
          (ids/made-from? :run r asha (u 2))
          (ids/made-from? :item i a 4)]
         [(ids/made-from? :act a ben lane (u 2))
          (ids/made-from? :act a asha other-lane (u 2))
          (ids/made-from? :act a asha lane (u 3))
          (ids/made-from? :lane l ben (u 2))
          (ids/made-from? :lane l asha (u 3))
          (ids/made-from? :agent g ben (u 2))
          (ids/made-from? :agent g asha (u 3))
          (ids/made-from? :run r ben (u 2))
          (ids/made-from? :item i (u 2) 4)
          (ids/made-from? :item i a 5)
          (ids/made-from? :lane g asha (u 2))
          (ids/made-from? :act a asha lane nil)
          (ids/made-from? :act a "asha" lane (u 2))]]))
    [[true true true true true]
     [false false false false false false false false false false false false false]]]

   ["[A 4] An item's id is made from its act's id and its index in :facts, the same act gives the same item ids, and no id is the pair written side by side."
    (fn []
      (let [a (ids/act-id asha lane (u 2))
            again (ids/act-id asha lane (u 2))
            items (ids/item-ids a 3)]
        [(= items (ids/item-ids again 3))
         (= items (mapv #(ids/item-id a %) (range 3)))
         (count (set items))
         (every? uuid? items)
         (not-any? #(= % [a 0]) items)
         (verdict (act/parse (act :facts [(assoc a-row :replaces [a 0])])))
         (verdict (act/parse (act :facts [(assoc a-row :replaces (ids/item-id (u 77) 0))])))]))
    [true true 3 true true :replaces-not-16-bytes :ok]]

   ["an agent's and a run's party is its kind and its id: the id comes back out of it, and party-kind reads its kind; one whose id is no hash is no party"
    (fn [] (let [g (ids/agent-id asha (u 7))]
             [(= g (ids/party-uuid scout)) (act/party-kind scout)
              (act/party-kind (ids/party :run (ids/run-id asha (u 7))))
              (act/party-kind :agent.bot) (act/party-kind :run.r1) (act/party-kind :person.asha)]))
    [true :agent :run nil nil :person]]

   ["an id is made of no text that has no UTF-8, and of no input of another class: none is made"
    (fn [] [(ids/act-id (keyword "a\ud834") lane (u 2)) (ids/act-id "asha" lane (u 2))
            (ids/item-id (u 9) 1.5) (ids/id-of :nothing asha (u 2))])
    [nil nil nil nil]]])

;; ---------------------------------------------------------------- the place

(def ^:private place-cases
  [["[A 5] An act with no place, or with a place of none of the four kinds, or with the policy or a person's record outside the base, is refused for its form; each of the four goes in and comes out."
    (fn []
      [(verdict (act/parse (dissoc (act) :place)))
       (verdicts-of [(act :place [:room :x]) (act :place [:part]) (act :place :fixed-path)
                     (act :place [:part "notes"]) (act :place [:person scout]) (act :place [:person (u 1)])
                     (act :place [:policy :x]) (act :place [:fixed-path :x])])
       (verdicts-of [(act :place [:policy]) (act :place [:person asha])])
       (mapv #(:place (:ok (act/parse %)))
             [(act :place [:part :notes]) (act :place [:part (u 5)]) (act :place [:fixed-path])
              (act :lane base :place [:policy]) (act :lane base :place [:person asha])])])
    [:place-not-one-of-four
     (vec (repeat 8 :place-not-one-of-four))
     [:place-only-in-the-base :place-only-in-the-base]
     [[:part :notes] [:part (u 5)] [:fixed-path] [:policy] [:person asha]]]]])

;; ---------------------------------------------------------- what it stands on

(def ^:private stands-on-cases
  [["[A 6] :stands-on is a list of ids: one that is not a list of ids, or that names an id twice, is refused for its form. An act that carries :permission is refused for its form."
    (fn []
      [(verdicts-of [(act :stands-on #{(u 3)}) (act :stands-on (u 3)) (act :stands-on [:perm-1])
                     (act :stands-on [[(u 3)]]) (dissoc (act) :stands-on)])
       (verdict (act/parse (act :stands-on [(u 3) (u 4) (u 3)])))
       (verdict (act/parse (act :permission (u 3))))
       (mapv #(:stands-on (:ok (act/parse %))) [(act :stands-on []) (act :stands-on [(u 3) (u 4)])
                                               (act :stands-on (list (u 4) (u 3)))])])
    [(vec (repeat 5 :stands-on-not-a-list-of-ids))
     :stands-on-names-an-id-twice
     :unknown-part
     [[] [(u 3) (u 4)] [(u 4) (u 3)]]]]

   ["what an act ends is a list of ids, each once; it may be left out, and is then []"
    (fn [] [(verdicts-of [(act :ends #{(u 5)}) (act :ends [:x]) (act :ends [(u 5) (u 5)])])
            (mapv #(:ends (:ok (act/parse %))) [(act) (act :ends nil) (act :ends [(u 5)])])])
    [[:ends-not-a-list-of-ids :ends-not-a-list-of-ids :ends-names-an-id-twice]
     [[] [] [(u 5)]]]]

   ["an act that starts nothing and ends nothing is refused :empty-act; one that only ends is taken"
    (fn [] (verdicts-of [(act :facts []) (act :facts [] :ends []) (act :facts [] :ends [(u 5)])]))
    [:empty-act :empty-act :ok]]])

;; ------------------------------------------------------------------- the rows

(def ^:private row-cases
  [["[A 7] A row that is a value, a hide or an inherit goes in and comes out as it was; a row with neither a value nor the slot, or with both, is refused."
    (fn []
      (let [rows [{:e :n :k :t :v "x"} {:e :n :k :t :is :hide} {:e :n :k :t :is :inherit}
                  {:e :n :k :t :v {:a [1 2]} :replaces (u 50)} {:e :n :k :t :is :hide :replaces (u 50)}]]
        [(mapv #(first (:facts (:ok (act/parse (act :facts [%]))))) rows)
         (verdicts-of [(act :facts [{:e :n :k :t}]) (act :facts [{:e :n :k :t :v nil}])
                       (act :facts [{:e :n :k :t :v "x" :is :hide}]) (act :facts [{:e :n :k :t :v "x" :is :inherit}])
                       (act :facts [{:e :n :k :t :v nil :is :hide}]) (act :facts [{:e :n :k :t :v nil :is :inherit}])
                       (act :facts [{:e :n :k :t :is :gone}])])]))
    [[{:e :n :k :t :v "x"} {:e :n :k :t :is :hide} {:e :n :k :t :is :inherit}
      {:e :n :k :t :v {:a [1 2]} :replaces (u 50)} {:e :n :k :t :is :hide :replaces (u 50)}]
     [:row-says-no-state :row-says-no-state :row-says-two-states :row-says-two-states
      :row-says-two-states :row-says-two-states :row-slot-not-hide-or-inherit]]]

   ["a row's key is a plain key: one in the store's namespace is refused; a store key that names no kind is refused; a part that a row does not name is refused"
    (fn [] (verdicts-of [(act :facts [{:e :n :k :softland.store/title :v 1}])
                         (act :facts [{:softland.store/title {}}])
                         (act :facts [{:e :n :k :t :v 1 :when 5}])]))
    [:row-key-in-the-stores-namespace :store-key-not-known :unknown-part]]

   ["one cell, one row, in one act; a row that replaces an item of its own act is refused, since its sender knows those ids before she sends"
    (fn [] (let [own (ids/item-id (ids/act-id asha lane (u 2)) 0)]
             (verdicts-of [(act :facts [{:e :n :k :t :v 1} {:e :n :k :t :v 2}])
                           (act :facts [{:e :n :k :t :v 1} {:e :n :k :u :v 2 :replaces own}])])))
    [:cell-named-twice :replaces-own-item]]])

;; ------------------------------------------------------- the list of fields before

(def ^:private old-list-cases
  [["[A 8] An act in today's list of fields is refused for its form, with its word."
    (fn [] (verdicts-of [{:version 1 :who asha :lane :alice :permission (u 3) :facts [{:e :n :k :t :v 1}]}
                         {:version 1 :who asha :lane :alice :facts [{:e :n :k :t :v 1}]}
                         {:version 1 :who asha :lane :alice :based-on {} :facts [{:e :n :k :t}]}
                         {:version 1N :who (keyword "x y") :lane "alice" :facts []}]))
    (vec (repeat 4 :old-list-of-fields))]

   ["the version is read first: an act of another version is refused :unknown-version, in the old list or the new"
    (fn [] (verdicts-of [{:version 2 :who asha :lane :alice :permission (u 3) :facts []}
                         (act :version 2) (assoc (act :version 2) :whatever 1) (dissoc (act) :version)]))
    [:unknown-version :unknown-version :unknown-version :unknown-version]]])

;; ----------------------------------------------------------- what she had seen

(def ^:private based-on-cases
  [["[A 9] :based-on is a map from a 16-byte id to a whole number from 0 to 2^62 - 1, and holds nothing else (sitting 3, line 2): such a map is kept as it was sent, and left out, nil or empty it is {}. A text, a list, a value under an id, a key that is no UUID, and a number below 0, at 2^62 or that is no whole number are refused for the form of :based-on. What an id names and what a number counts is not read (the record: the door's proof)."
    (fn []
      (let [taken [{(u 61) 41}
                   {(u 61) 0 (ids/item-id (u 99) 0) 3 other-lane 4611686018427387903}
                   (into {} (map (fn [i] [(u (+ 1000 i)) i])) (range 4096))
                   {}]
            refused [{(u 61) -5}
                     {(u 61) 4611686018427387904}
                     {(u 61) "41"}
                     {(u 61) [1 2 3]}
                     {(u 61) {:seen 41}}
                     {[(u 61) 0] 3}
                     {:in-another-lane 4}
                     {(str (u 61)) 41}
                     [(u 61) (u 62)]
                     "the morning's list"
                     #{(u 61)}
                     41]]
        [(verdicts-of (map #(act :based-on %) taken))
         (mapv #(= % (:based-on (:ok (act/parse (act :based-on %))))) taken)
         (mapv #(:based-on (:ok (act/parse %))) [(act) (act :based-on nil)])
         (verdicts-of (map #(act :based-on %) refused))]))
    [(vec (repeat 4 :ok)) (vec (repeat 4 true)) [{} {}]
     (vec (repeat 12 :based-on-not-ids-to-whole-numbers))]]

   ["a whole number in :based-on is a whole number of fixed width, as every whole number of the form is: an Integer is taken and kept as a long; 41N, 41.0, 41M and a ratio are refused"
    (fn [] [(let [{got :ok} (act/parse (act :based-on {(u 61) (int 41)}))]
              [(get-in got [:based-on (u 61)]) (class (get-in got [:based-on (u 61)]))])
            (verdicts-of [(act :based-on {(u 61) 41N}) (act :based-on {(u 61) 41.0})
                          (act :based-on {(u 61) 41M}) (act :based-on {(u 61) 1/3})])])
    [[41 Long] (vec (repeat 4 :based-on-not-ids-to-whole-numbers))]]])

;; ---------------------------------------------------------------- the cause

(def ^:private cause-cases
  [["[A 10] An act that carries a cause is refused for its form."
    (fn [] (verdicts-of [(act :cause (u 9)) (act :because-of [(u 9) 0]) (act :cause nil)]))
    [:waits-for-a-later-edition :waits-for-a-later-edition :waits-for-a-later-edition]]])

;; ---------------------------------------------------------------- the kinds

(def ^:private digest-a (apply str (repeat 64 "a")))

(def ^:private one-of-each
  "One item of each kind of edition 1, its place, as given, and its one
  form."
  [[:softland.store/given [:part :notes]
    {:holder ben :covers [:part :notes] :see true :from (u 30)}
    {:holder ben :covers [:part :notes] :see true :write false :give false :from (u 30)}]
   [:softland.store/lent [:part :notes]
    {:holder scout :covers [:exact :notes digest-a] :write true :from (u 31)}
    {:holder scout :covers [:exact :notes digest-a] :see false :write true :give false :from (u 31)}]
   [:softland.store/given [:part :notes]
    {:holder :anyone-signed-in :covers [:part :notes] :see true :write true :give true :from (u 30)}
    {:holder :anyone-signed-in :covers [:part :notes] :see true :write true :give true :from (u 30)}]
   [:softland.store/narrowing [:part :notes]
    {:of (u 32) :to {:covers [:part :notes] :see true}}
    {:of (u 32) :to {:covers [:part :notes] :see true :write false :give false}}]
   [:softland.store/ownership [:fixed-path] {:person ben} {:person ben}]
   [:softland.store/owner-state [:fixed-path]
    {:seats [{:ownership (u 33) :person asha :weight 2} {:ownership (u 34) :person ben :weight 1}]
     :T 2 :counting :weights :timer nil :signatures false
     :voice {:dies-with-state true :taken-back true :lent false}
     :stops-clock :any-taken-act-on-the-fixed-path}
    {:seats [{:ownership (u 33) :person asha :weight 2} {:ownership (u 34) :person ben :weight 1}]
     :T 2 :counting :weights :timer nil :signatures false
     :voice {:dies-with-state true :taken-back true :lent false}
     :stops-clock :any-taken-act-on-the-fixed-path}]
   [:softland.store/owner-state [:fixed-path]
    {:seats [{:ownership (u 33) :person asha :weight 1}] :T 1 :counting :weights :timer 86400000
     :signatures true :voice {:dies-with-state false :taken-back false :lent false}
     :stops-clock :any-taken-act-on-the-fixed-path}
    {:seats [{:ownership (u 33) :person asha :weight 1}] :T 1 :counting :weights :timer 86400000
     :signatures true :voice {:dies-with-state false :taken-back false :lent false}
     :stops-clock :any-taken-act-on-the-fixed-path}]
   [:softland.store/open [:fixed-path] {} {}]
   [:softland.store/voice [:fixed-path] {:agrees-to digest-a :under (u 35)} {:agrees-to digest-a :under (u 35)}]
   [:softland.store/challenge [:fixed-path] {:against (u 34)} {:against (u 34)}]
   [:softland.store/i-am-here [:fixed-path] {} {}]
   [:softland.store/setting [:fixed-path] {:name :depot :value :streaming} {:name :depot :value :streaming}]
   [:softland.store/setting [:fixed-path] {:name :builds-on :value [other-lane]} {:name :builds-on :value [other-lane]}]
   [:softland.store/setting [:part :notes] {:name :marked-keys :value #{:title}} {:name :marked-keys :value #{:title}}]
   [:softland.store/setting [:fixed-path] {:name :who-may-read-acts :value :members} {:name :who-may-read-acts :value :members}]
   [:softland.store/limit [:part :notes] {:at-most 100} {:counts :items-started :at-most 100}]
   [:softland.store/piece [:policy] {:piece :cap :value {:at-most 1000}} {:piece :cap :value {:at-most 1000}}]
   [:softland.store/piece [:policy] {:piece :longest-chain-of-lends :value 8} {:piece :longest-chain-of-lends :value 8}]
   [:softland.store/piece [:policy] {:piece :who-may-make-a-lane :value :anyone-signed-in} {:piece :who-may-make-a-lane :value :anyone-signed-in}]
   [:softland.store/piece [:policy] {:piece :pace-of-making-lanes :value {:at-most 10 :per-ms 3600000}} {:piece :pace-of-making-lanes :value {:at-most 10 :per-ms 3600000}}]
   [:softland.store/piece [:policy] {:piece :door-distances :value {:time-behind-ms 60000 :time-ahead-ms 60000 :base-points-behind 100}}
    {:piece :door-distances :value {:time-behind-ms 60000 :time-ahead-ms 60000 :base-points-behind 100}}]
   [:softland.store/piece [:policy] {:piece :sign-in-way :value :google} {:piece :sign-in-way :value :google}]
   [:softland.store/hand [:policy] {:holder ben :piece :sign-in-way} {:holder ben :piece :sign-in-way}]
   [:softland.store/key [:person asha] {:scheme :ed25519 :public digest-a} {:scheme :ed25519 :public digest-a}]
   [:softland.store/leave [:person asha] {} {}]
   [:softland.store/whose-agent [:person asha] {:agent scout :pick (u 7)} {:agent scout :pick (u 7)}]
   [:softland.store/right-to-make-lanes [:person asha] {:holder asha} {:holder asha}]
   [:softland.store/right-to-make-lanes [:person asha] {:holder scout :from (u 36)} {:holder scout :from (u 36)}]])

(def ^:private kind-cases
  [["[A 11] Each kind of edition 1 goes in and comes out; a stored rule, a global rule, a release, a hold and a row that names bytes are refused for their form."
    (fn []
      [(set (map first one-of-each))
       (mapv (fn [[k place given _]]
               (first (:facts (:ok (act/parse (act :lane base :place place :facts [{k given}]))))))
             one-of-each)
       (verdicts-of [(act :facts [{:softland.store/rule {:code "(refuse)"}}])
                     (act :facts [{:softland.store/global-rule {}}])
                     (act :facts [{:softland.store/release {:to other-lane}}])
                     (act :facts [{:softland.store/hold {:digest digest-a}}])
                     (act :facts [{:e :n :k :t :v 1 :digest digest-a}])])])
    [(set (keys act/kinds))
     (mapv (fn [[k _ _ one]] {k one}) one-of-each)
     (vec (repeat 5 :waits-for-a-later-edition))]]

   ["a payload that is not of its kind is refused: a holder that is the system, an owner state with no seat or a T of 0, a key of another scheme, a voice on no digest, a setting or a piece that is not known or not of its name"
    (fn [] (verdicts-of
            [(act :facts [{:softland.store/given {:holder :system :covers [:part :notes] :from (u 30)}}])
             (act :facts [{:softland.store/owner-state {:seats [] :T 1 :counting :weights :signatures false
                                                         :voice {:dies-with-state true :taken-back true :lent false}
                                                         :stops-clock :any-taken-act-on-the-fixed-path}}])
             (act :facts [{:softland.store/owner-state {:seats [{:ownership (u 33) :person asha :weight 1}] :T 0
                                                         :counting :weights :signatures false
                                                         :voice {:dies-with-state true :taken-back true :lent false}
                                                         :stops-clock :any-taken-act-on-the-fixed-path}}])
             (act :facts [{:softland.store/key {:scheme :rsa :public digest-a}}])
             (act :facts [{:softland.store/voice {:agrees-to "no digest" :under (u 35)}}])
             (act :facts [{:softland.store/setting {:name :colour :value :red}}])
             (act :facts [{:softland.store/setting {:name :depot :value :fast}}])
             (act :facts [{:softland.store/piece {:piece :tea :value 1}}])
             (act :facts [{:softland.store/piece {:piece :longest-chain-of-lends :value 0}}])
             (act :facts [{:softland.store/whose-agent {:agent asha :pick (u 7)}}])
             (act :facts [{:softland.store/open {:settings {}}}])]))
    [:payload-not-of-its-kind :payload-not-of-its-kind :payload-not-of-its-kind :scheme-not-known
     :payload-not-of-its-kind :setting-not-known :setting-not-of-its-name :piece-not-known
     :piece-not-of-its-name :payload-not-of-its-kind :unknown-part]]])

;; ----------------------------------------------------------- what is no field

(def ^:private no-field-cases
  [["[A 17, the act] An act holds no token and no email: every field that is not declared is refused, the door's stamps and her signature among them"
    (fn [] (verdicts-of [(act :token "ya29.x") (act :email "asha@example.org")
                         (act :act-id (u 9)) (act :door-time 1) (act :signed-in {:who asha})
                         (act :signature {:key (u 9) :bytes "00"})]))
    (vec (repeat 6 :unknown-part))]])

;; ------------------------------------------------------------ order and throws

(def ^:private order-cases
  [["the order of the checks is the order of the declaration: version, who, lane, pick, place, stands-on, then the rules"
    (fn [] (verdicts-of [(act :who "asha" :lane "x") (act :lane "x" :pick "y") (act :pick "y" :place :x)
                         (act :place :x :stands-on #{}) (act :stands-on [(u 3) (u 3)] :facts [])
                         (act :lane lane :place [:policy] :stands-on [(u 3) (u 3)])]))
    [:who-not-a-party :lane-not-16-bytes :pick-not-16-bytes :place-not-one-of-four
     :stands-on-names-an-id-twice :place-only-in-the-base]]

   ["nothing throws: no map, a record, a map with a key that is no keyword (whose version is read first, and is none), a sequence that throws, a thing of every class: each is refused with a word"
    (fn [] (verdicts-of [nil 1 "act" [] (->Thing 1 2) {1.5M 1} (act :facts (lazy-seq (throw (ex-info "x" {}))))
                         (act :facts [(->Thing 1 2)]) (act :who (Object.))]))
    [:malformed :malformed :malformed :malformed :malformed :unknown-version :malformed :malformed :who-not-a-party]]

   ["every word that parse gives is one of act/reasons"
    (fn [] (every? #(contains? act/reasons %)
                   [:old-list-of-fields :unknown-version :place-only-in-the-base :row-says-no-state
                    :waits-for-a-later-edition :store-key-not-known :payload-not-of-its-kind :empty-act
                    :replaces-own-item :setting-not-of-its-name :piece-not-of-its-name :scheme-not-known]))
    true]])

;; ---------------------------------------------------------------- values

(def ^:private deseret (String. (Character/toChars 0x10400)))
(def ^:private script-a (String. (Character/toChars 0x1D49C)))

(def ^:private value-cases
  [["values: nil, a boolean, a string, a keyword, a UUID, whole numbers, a double, a decimal, collections"
    (fn [] (mapv act/value? [nil true "s" :a/b (u 1) 7 (int 7) 7N (biginteger 7) 1.5 1.5M {:a [1 #{2}]}]))
    (vec (repeat 12 true))]
   ["not values: a list, a symbol, a character, a ratio, a Java float, not-a-number, a keyword that does not read back, a record, bytes"
    (fn [] (mapv act/value? ['(1 2) 'sym \c 1/3 (float 1.5) Double/NaN (keyword "a b") (->Thing 1 2) (byte-array 1)]))
    (vec (repeat 9 false))]
   ["a value inside 256 collections, and inside 257"
    (fn [] [(act/value? (nested 256)) (act/value? (nested 257))
            (verdict (act/parse (act :facts [{:e :n :k :t :v (nested 256)}])))
            (verdict (act/parse (act :facts [{:e :n :k :t :v (nested 257)}])))])
    [true false :ok :malformed]]
   ["a string with half of a surrogate pair alone is no value; an emoji is"
    (fn [] [(act/value? "a\ud834") (act/value? ["\udd1e"]) (act/value? "🚀𝄞")])
    [false false true]]
   ["id keywords hold no UTF-16 unit from U+D800 on: an entity with U+1D49C, a key with U+10400 are refused; Han with a namespace is taken"
    (fn [] (verdicts-of [(act :facts [{:e (keyword (str "x" script-a)) :k :t :v 1}])
                         (act :facts [{:e :n :k (keyword (str "x" deseret)) :v 1}])
                         (act :facts [{:e :任务/一 :k :项目/状态 :v "进行中"}])]))
    [:malformed :row-key-in-the-stores-namespace :ok]]
   ["a keyword reads back by the same test, by its table for ASCII or by its pattern: each name of one or two characters below U+0180 and the pattern of the form agree on it, and so do names with a letter beyond ASCII"
    (fn []
      (let [pattern #"[\p{L}*+!_?$%&=<>.\-][\p{L}\p{N}*+!_?$%&=<>.\-'#]*"
            by-pattern? (fn [s] (boolean (re-matches pattern s)))
            names (concat (map str (map char (range 0x180)))
                          (for [a (range 0x180) b (range 0x180)] (str (char a) (char b)))
                          ["" "a1" "1a" "a'b" "'a" "#a" "a#" "क" "कि" "任务" "aé" "a b" "a/b" "ü"])]
        [(count names)
         (every? (fn [n] (= (by-pattern? n) (act/readable-keyword? (keyword nil n)))) names)
         (every? (fn [n] (= (and (by-pattern? n) (by-pattern? "ns")) (act/readable-keyword? (keyword "ns" n)))) (take 2000 names))]))
    [(+ 384 (* 384 384) 14) true true]]

   ["a decimal's zeros go out as the JDK's stripTrailingZeros takes them, the same unscaled value and the same scale, by the JDK for a number that ends in fewer than eight zeros and by powers of ten for any other: zero, odd and even numbers of 1 to 700 bits that end in 0 to 200 zeros, of either sign, at scales from -40 to 40"
    (fn []
      (let [r (java.util.Random. 11)
            xs (concat [0M 0.000M (BigDecimal. BigInteger/ZERO 7) 1M -1M 10M 100000000M 1E+64M (BigDecimal. (.pow BigInteger/TEN 64))
                        (BigDecimal. (.pow BigInteger/TEN 200) -40) (BigDecimal. (.negate (.pow BigInteger/TEN 77)) 40)]
                       (for [bits [1 7 8 63 64 200 255 256 700] zeros [0 1 7 8 9 63 64 65 200] sign [1 -1] scale [-40 0 3 40]]
                         (BigDecimal. (.multiply (.multiply (BigInteger. (int bits) r) (.pow BigInteger/TEN (int zeros))) (BigInteger/valueOf sign))
                                      (int scale))))
            same? (fn [^BigDecimal x] (let [a (act/stripped x) b (.stripTrailingZeros x)]
                                        (and (= (.unscaledValue a) (.unscaledValue b)) (= (.scale a) (.scale b)))))]
        [(count xs) (every? same? xs)]))
    [(+ 11 (* 9 9 2 4)) true]]

   ["a number over the bits of 65,536 digits is refused for the length of its bits; its normal form is kept in the one form"
    (fn [] [(verdict (act/parse (act :facts [{:e :n :k :t :v (.shiftLeft BigInteger/ONE (inc act/max-number-bits))}])))
            (:v (first (:facts (:ok (act/parse (act :facts [{:e :n :k :t :v 1.500M}]))))))])
    [:number-or-keyword-too-long 1.5M]]])

;; ------------------------------------------------------------- the checks

(deftest the-declaration (holds declaration-cases))
(deftest the-ids (holds id-cases))
(deftest the-place (holds place-cases))
(deftest what-it-stands-on (holds stands-on-cases))
(deftest the-rows (holds row-cases))
(deftest the-old-list (holds old-list-cases))
(deftest what-she-had-seen (holds based-on-cases))
(deftest the-cause (holds cause-cases))
(deftest the-kinds (holds kind-cases))
(deftest no-field-undeclared (holds no-field-cases))
(deftest order-and-throws (holds order-cases))
(deftest values (holds value-cases))

(defn test-ns-hook
  []
  (shown "the base's id" ids/base-lane "made from :system and the pick" ids/base-pick)
  (shown "an act's id from :person.asha, the lane of her pick 1, her pick 2:" (ids/act-id asha lane (u 2)))
  (the-declaration)
  (the-ids)
  (the-place)
  (what-it-stands-on)
  (the-rows)
  (the-old-list)
  (what-she-had-seen)
  (the-cause)
  (the-kinds)
  (no-field-undeclared)
  (order-and-throws)
  (values))

(defn -main
  [& _]
  (let [{:keys [fail error test pass]} (run-tests 'softland.store.act-proof)]
    (println)
    (println "What was shown:")
    (doseq [line @shown-lines] (println " " line))
    (println (str "Checks: " pass " passed, " fail " failed, " error " errors, in " test " groups."))
    (shutdown-agents)
    (System/exit (if (zero? (+ fail error)) 0 1))))

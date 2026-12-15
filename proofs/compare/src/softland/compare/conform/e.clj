(ns softland.compare.conform.e
  "Build E (`path2/read-cover-fence`) against the machine: the rows of a cell
  since its last replacing write, and what a person sees of a line.

  The machine's side (`proofs/Conform/Ask.lean`): `liveRows` of the rows of
  one slot of one place, in the line's order; and `Line.seenBy`, its rows and
  the receipts of its record.

  E's inputs: `:may-see?` and `:owner?` are other builds' (B's and C's). Here
  they are what the machine's `maySee` and its owner test give for the case
  (`x` questions), so that E is held to the machine on its own rules only.
  `:newest` and `:at-a-layer-she-may-not-see` have no field in the machine,
  and neither is read by these two questions.

  What is compared of `seenBy`: the rows, as a set of ids, against the rows of
  every part that E's `read-part` serves her; and the receipts of refused acts,
  in the record's order, against E's `read-refused`. E has no function for the
  receipt of a taken act, which the machine's `seenBy` also gives; those are
  not compared."
  (:require [clojure.string :as str]
            [softland.compare.conform.engine :as engine]
            [softland.compare.conform.gen :as g]
            [softland.compare.conform.text :as t]
            [softland.store.read-path.cover :as cover]))

(declare agent-of-base)

(defn e-row [i it]
  (let [[_ [_ v d b]] (:payload it)
        [part] (when (and (vector? (:place it)) (= :part (first (:place it)))) [(second (:place it))])
        [e k] (:slot it)]
    {:id (:id it) :part part :e e :k k
     :state (cond (= :hide v) :hide (= :inherit v) :inherit :else :value)
     :v (when (vector? v) (second v)) :replaces (:replaces it) :at i :who (:holder it) :based-on b}))

(defn rows-of [c] (keep-indexed (fn [i it] (when (= :row (:kind it)) (e-row i it))) (:items c)))

(defn layer [c part]
  {:lane :this :part part
   :cells (reduce (fn [m r] (update m [(:e r) (:k r)] (fnil conj []) r)) {} (filter #(= part (:part %)) (rows-of c)))})

(defn opts [lean]
  {:may-see? (fn [reader _lane part] (= "true" (get lean (str "xm" (t/party-text reader) "." part))))
   :owner? (fn [party _lane] (= "true" (get lean (str "xo" (t/party-text party)))))})

(defn act-of [c n] (some #(when (= n (:n %)) %) (:acts c)))

(def parts [5 6])

(defn answers [c lean]
  (let [o (opts lean)]
    (into {}
          (for [[tag q & args] (:questions c)
                :when (#{"liverows" "seen"} q)]
            [tag
             (case q
               "liverows" (let [pl (t/parse-place (first args))
                                sl (t/parse-slot (second args))
                                cell (filter #(and (= (second pl) (:part %)) (= sl [(:e %) (:k %)])) (rows-of c))]
                            {:answer (t/nats-text (sort (map :id (cover/live-rows (vec cell)))))})
               "seen" (let [p (t/person (parse-long (first args)))
                            rows (sort (mapcat #(map :id (:rows (cover/read-part o p (layer c %)))) parts))
                            receipts (for [j (:record c)
                                           :when (not= :taken (:verdict j))
                                           :let [a (act-of c (:act j))]
                                           :when (cover/read-refused (agent-of-base o c a) p {:lane :this :who (:who a) :act (:id a)
                                                                          :verdict (:verdict j)})]
                                       (str (t/act-id-text (:id a)) "~" (t/verdict-text (:verdict j))))]
                        {:answer (str "rows=" (t/nats-text rows) " receipts="
                                      (if (empty? receipts) "-" (str/join ";" receipts)))}))]))))

(defn- agent-of-base
  "Law 60 (K255, K310): for an agent's act, the person whose agent it is, as
  the base's record holds it (edition 2: the policy's `agents=`, the first
  claim on the agent, as the machine reads it); never the root of its lend.
  With no record, none: the refusal is read by its sender and the lane's
  owners only. Given to E as its `:agent-of`."
  [o c a]
  (let [n (t/agent-key (:who a))
        p (when (str/starts-with? (name (:who a)) "agent.")
            (some (fn [[m q]] (when (= m n) (t/person q))) (:agents (first (:policies c)))))]
    (if p (assoc o :agent-of (fn [w] (when (= w (:who a)) p))) o)))

(defn lean-view
  "Of `seenBy`: its rows as a set, and the receipts of refused acts. Of
  `liveRows`: its rows as a set (K226, K254: which row a read shows as newest
  is a read's default that can change, law 39), as E's answer is sorted too."
  [_c [q] text]
  (if (= "liverows" q)
    (t/nats-text (sort (t/parse-nats text)))
  (if (= "seen" q)
    (let [[_ rows recs] (re-matches #"rows=(\S+) receipts=(\S+)" text)
          refused (if (= "-" recs) [] (remove #(str/ends-with? % "~taken") (str/split recs #";")))]
      (str "rows=" (t/nats-text (sort (t/parse-nats rows))) " receipts="
           (if (empty? refused) "-" (str/join ";" refused))))
    text)))

(defn kind [d]
  (case (first (:q d))
    "seen" (let [[_ lr lrec] (re-matches #"rows=(\S+) receipts=(\S+)" (:lean d))
                 [_ br brec] (re-matches #"rows=(\S+) receipts=(\S+)" (:build d))]
             ["seen" (if (= lr br) :rows-same :rows-differ) (if (= lrec brec) :receipts-same :receipts-differ)])
    "liverows" ["liverows" (if (= (set (t/parse-nats (:lean d))) (set (t/parse-nats (:build d)))) :same-rows-other-order :other-rows)]
    [(first (:q d)) (:lean d) (:build d)]))

;; -------------------------------------------------------------- the cases

(defn one-case [r i]
  (let [persons (vec (take (g/between r 2 3) (g/shuffle-with r [1 2 3 4])))
        others (vec (take (g/between r 0 1) (g/shuffle-with r [:agent.9 :agent.10])))
        parties (vec (concat (map t/person persons) others))
        st (g/lane-state r {:w {:given 2 :lent 2 :row 7} :n (g/between r 6 12) :parts parts
                            :persons persons :others others :time? false})
        st (g/end-some r st 0.25)
        items (:items st)
        record (vec (for [k (range (g/between r 0 4))
                          :let [a (g/random-act r {:items items :ended [] :record []}
                                                {:n (+ 101 k) :v (+ 801 k) :fresh (+ 501 (* 3 k)) :parties parties
                                                 :parts parts :w {:row 4 :give 1 :end 1}})]]
                      {:act a :verdict (if (g/chance r 0.4) :taken [:refused (g/pick r [:backed :limit :rule])])
                       :point t/stamp0
                       :root (if (t/person? (:who a)) (:who a) (t/person (g/pick r persons)))}))
        cells (distinct (keep #(when (= :row (:kind %)) [(:place %) (:slot %)]) items))
        askers (map t/person (distinct (concat persons [(g/between r 1 4)])))]
    {:name (str "e" i) :items items :ended (:ended st) :reached [] :policies [g/pol0]
     :acts (mapv :act record) :record (mapv (fn [j] (assoc j :act (:n (:act j)))) record)
     :questions (vec (concat
                      (for [[pl sl] cells] [(str "l" (t/place-text pl) "." (t/slot-text sl)) "liverows"
                                            (t/place-text pl) (t/slot-text sl)])
                      (for [p askers] [(str "v" (t/party-text p)) "seen" (str (t/party-n p))])
                      (for [p askers pt parts] [(str "xm" (t/party-text p) "." pt) "maysee" (t/party-text p) (str "part" pt)])
                      (for [p askers] [(str "xo" (t/party-text p)) "owner" (str (t/party-n p))])))}))

(defn cases [seed n]
  (let [r (g/rng seed)] (mapv #(one-case r %) (range n))))

(defn act-root
  "**(C12)** The frozen core's `actRoot` (laws 40, 43, 60): a person herself;
  an agent, the person of the first claim on it in the base's record
  (`agents=`), else the agent itself. E's acts are sent by persons and
  agents only."
  [pol who]
  (if (t/person? who)
    who
    (or (some (fn [[n p]] (when (= n (t/agent-key who)) (t/person p))) (:agents pol)) who)))

(defn with-roots
  "Each record's root as the frozen core makes it, once the base's record is
  in the case (`g/with-agents` runs after `one-case`). The machine's `seenBy`
  reads the root as the case gives it, so a root drawn at random is a record
  the core cannot reach."
  [c]
  (let [pol (first (:policies c))
        who (into {} (map (juxt :n :who) (:acts c)))]
    (update c :record (fn [rs] (mapv #(assoc % :root (act-root pol (who (:act %)))) rs)))))

(defn smaller [c tag]
  (let [c (engine/keep-question c tag)]
    (concat (engine/sound-smaller c nil)
            (for [i (range (count (:record c)))]
              (update c :record #(vec (concat (subvec % 0 i) (subvec % (inc i)))))))))

(def causes
  [[:row-order "the same rows, in another order: the machine puts the replacing write after the rows written later in the line (`liveRows` appends it), E keeps the line's order; law 39 leaves which row shows as newest to the read"]
   [:agent-receipt "the receipt of an agent's refused act: the machine shows it to the person at the root of the agent's lend (its `seenBy` takes a person), E only to the act's sender and the lane's owners (law 40: \"and by nobody else\")"]
   [:other "fits none of the causes above"]])

(defn cause [d]
  (case (first (:q d))
    "liverows" (if (= (set (t/parse-nats (:lean d))) (set (t/parse-nats (:build d)))) :row-order :other)
    "seen" (let [recs (fn [x] (let [[_ rows r] (re-matches #"rows=(\S+) receipts=(\S+)" x)]
                                [rows (if (= "-" r) #{} (set (str/split r #";")))]))
                 [lr lrec] (recs (:lean d))
                 [br brec] (recs (:build d))
                 asked (second (:q d))
                 extra (remove brec lrec)]
             (if (and (= lr br) (empty? (remove lrec brec)) (seq extra)
                      (every? #(not (str/starts-with? % (str "P.p" asked "."))) extra))
               :agent-receipt
               :other))
    :other))

(def side {:cases cases :after-new with-roots :answers answers :kind kind :smaller smaller :lean-view lean-view :cause cause :causes causes})

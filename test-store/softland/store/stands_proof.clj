(ns softland.store.stands-proof
  "The proof of `softland.store.gate.stands`. It needs no cluster. From the
  repository root:

    clojure -M:store -m softland.store.stands-proof

  It prints each of its fourteen sentences after PASSED or FAILED, then two
  checks of what a party holds and of the form with two ids. For each
  of sentences 1 to 12 it then runs the same check on a copy of the code
  with one rule taken out, and prints RED and the sentence when the check
  fails there, as it must; a copy on which the check still passes prints
  NOT RED and fails the proof. It exits with a status that is not zero when
  anything failed.

  The checks hold the code's answers against the proof's own reading of
  each sentence (the `o-` functions), written from the sentence and not
  from the code. Histories are run by a small driver that starts an item
  when `may-start` says yes and ends an id when `may-end` says yes. An owner
  act that ends an ownership is judged elsewhere; the driver applies it as
  taken."
  (:require [clojure.set :as set]
            [softland.store.gate.stands :as stands])
  (:import [java.util Random]))

;; ------------------------------------------------------------- the sentences

(def sentences
  {1  "A permission stands exactly when it is started, is not ended, and everything it hangs on, up its chain, is started and not ended."
   2  "Ending a permission takes down that permission and everything lent from it, directly or through further lends, and nothing else."
   3  "A permission that no longer stands never stands again, whatever is given afterwards."
   4  "When an owner is removed, what she gave to a person still stands and what she lent falls."
   5  "No give and no lend is wider than the standing permission of its sender that it comes from."
   6  "A give to a person needs the right to give each right in it; a lend to an agent or a run does not."
   7  "Whatever is passed on from something borrowed is itself lent."
   8  "A chain of lends longer than the number in force is refused, and the number in force is never above the code's ceiling."
   9  "A permission is ended only by its holder, by its giver while the permission she gave it from stands, by a lender above it, or, if it is not an ownership, by one owner; never by a party who holds only something lent below it."
   10 "A release stands only while the see it was lent from stands."
   11 "Every chain of lends ends at one person, and she is the same from every permission in the chain."
   12 "A missing source, a circle, or a chain past the ceiling does not stand and does not throw."
   13 "The histories of `Pairs.lean` for the eight statements of item 3 give the answers the Lean gives."
   14 "On 10,000 generated histories of gives, lends and ends, sentences 1 to 11 hold after every act."})

;; ---------------------------------------------------------------- parties

(def A :person.1)
(def B :person.2)
(def C :person.3)
(def D :person.4)
(def E :person.5)
(def ag9 :agent.9)
(def ag10 :agent.10)
(def run1 :run.1)
(def rx
  "A stored reaction. No page writes one as a party; this name is the
  proof's."
  :reaction.1)

(def persons [A B C D E])
(def borrowers [ag9 ag10 run1 rx])

;; ------------------------------------------------- the proof's own reading

(defn- o-person? [p] (and (keyword? p) (nil? (namespace p)) (boolean (re-matches #"person\..+" (name p)))))

(defn- o-borrower? [p]
  (and (keyword? p) (not (o-person? p)) (not (#{:system :anyone :anyone-signed-in} p))))

(defn- o-item [seen id] (some #(when (= id (:id %)) %) (:started seen)))

(defn- o-ended? [seen id] (contains? (set (:ended seen)) id))

(defn- o-stands?
  "Sentence 1 as worded: started, not ended, and if it hangs, what it hangs
  on stands. A circle is not a chain that reaches a top."
  [seen id]
  (loop [id id
         walked #{}]
    (let [it (o-item seen id)]
      (cond
        (nil? it) false
        (contains? walked id) false
        (o-ended? seen id) false
        (not (:hangs? it)) true
        :else (recur (:from it) (conj walked id))))))

(defn- o-above
  "The ids that `id` hangs on, up its chain, the top included."
  [seen id]
  (loop [it (o-item seen id)
         out []
         walked #{id}]
    (if (and it (:hangs? it) (not (walked (:from it))))
      (if-let [up (o-item seen (:from it))]
        (recur up (conj out (:id up)) (conj walked (:id up)))
        out)
      out)))

(defn- o-hangs-under? [seen y x] (boolean (some #{x} (o-above seen y))))

(defn- o-rights [it]
  (if (= :ownership (:kind it))
    {:see true :write true :give #{:see :write :give}}
    (let [h (or (:holds it) {})]
      {:see (true? (:see h)) :write (true? (:write h))
       :give (set/intersection #{:see :write :give} (set (:give h)))})))

(defn- o-within? [r s]
  (and (or (not (:see r)) (:see s)) (or (not (:write r)) (:write s))
       (set/subset? (:give r) (:give s))))

(defn- o-rights-in [r]
  (cond-> #{} (:see r) (conj :see) (:write r) (conj :write) (seq (:give r)) (conj :give)))

(defn- o-owner? [seen party]
  (boolean (some #(and (= :ownership (:kind %)) (= party (:holder %)) (o-stands? seen (:id %)))
                 (:started seen))))

(defn- o-root
  "The holder of the top of the chain; where everyone holds the top, the
  person who first lent from it."
  [seen id]
  (let [up (o-above seen id)
        chain (into [id] up)
        top (o-item seen (peek chain))]
    (if (o-person? (:holder top))
      (:holder top)
      (when (< 1 (count chain))
        (:given-by (o-item seen (nth chain (- (count chain) 2))))))))

(defn- o-in-force [opts]
  (let [c (if (nat-int? (:chain-ceiling opts)) (:chain-ceiling opts) 32)
        m (get opts :max-chain 8)]
    (if (nat-int? m) (min m c) c)))

(defn- o-own? [opts _seen sender _src holder]
  ;; law 60: only a person has an agent of her own, as the base's record
  ;; says; with no record of whose an agent is, it is someone else's
  (boolean (and (o-person? sender) ((or (:own-agent? opts) (constantly false)) sender holder))))

(defn- o-grounds [seen sender it]
  (cond-> #{}
    (= sender (:holder it)) (conj :holder)
    (and (= sender (:given-by it)) (o-stands? seen (:from it))) (conj :giver)
    ;; law 59: she names the lend above that she holds, and a named id stands
    (some #(and (= sender (:holder (o-item seen %))) (o-stands? seen %)) (o-above seen (:id it)))
    (conj :lender-above)
    (and (not= :ownership (:kind it)) (o-owner? seen sender)) (conj :owner)))

;; ---------------------------------------------------------------- the driver

(defn- taken? [answer] (= :yes (:answer answer)))

(defn- ids [seen] (distinct (keep :id (:started seen))))

(defn- standing [seen opts] (set (filter #(stands/stands? seen % opts) (ids seen))))

(defn- named
  "The act as her tool fills it in (law 59): it names every right she holds
  that stands."
  [seen opts sender]
  {:who sender
   :stands (vec (filter #(let [it (o-item seen %)]
                           (and (#{:ownership :given :lent :release} (:kind it))
                                (= sender (:holder it)) (stands/stands? seen % opts)))
                        (ids seen)))})

(defn- judge [seen opts [kind sender x]]
  (case kind
    :start (stands/may-start seen (named seen opts sender) x opts)
    :end (stands/may-end seen (named seen opts sender) x opts)
    :owner-act {:answer :yes :as :owner-act}))

(defn- apply-act [seen [kind _ x] answer]
  (if (taken? answer)
    (case kind
      :start (update seen :started (fnil conj []) x)
      (:end :owner-act) (update seen :ended (fnil conj #{}) x))
    seen))

(defn- step [seen opts act]
  (let [answer (judge seen opts act)
        after (apply-act seen act answer)]
    {:before seen :act act :answer answer :after after :opts opts
     :b-st (standing seen opts) :a-st (standing after opts)}))

(defn- run-acts [seen opts acts]
  (loop [seen seen
         acts acts
         steps []]
    (if-let [act (first acts)]
      (let [s (step seen opts act)]
        (recur (:after s) (rest acts) (conj steps s)))
      steps)))

;; ------------------------------------------------------------ the histories

(defn- ownership [id p]
  {:id id :kind :ownership :holder p :place [:fixed-path] :from nil :hangs? false :given-by nil})

(def lane3
  "Three owners: persons 1, 2 and 3, with ownerships 101, 102 and 103 (the
  lane of `Pairs.lean`)."
  {:started [(ownership 101 A) (ownership 102 B) (ownership 103 C)] :ended #{}})

(defn- right
  "A right as the Lean writes it: part, see, write, give."
  [[part see write give]]
  {:place [:part part]
   :holds {:see see :write write :give (if give #{:see :write :give} #{})}})

(defn- give [id s src to r]
  [:start s (merge {:id id :kind :given :holder to :from src :hangs? false :given-by s} (right r))])

(defn- lend [id s src to r]
  [:start s (merge {:id id :kind :lent :holder to :from src :hangs? true :given-by s} (right r))])

(defn- release [id s src to part hangs?]
  [:start s {:id id :kind :release :holder to :from src :hangs? hangs? :given-by s
             :place [:part part] :holds {:see true}}])

(defn- end-of [s id] [:end s id])

(defn- owner-act-ends [id] [:owner-act nil id])

(def full [5 true true true])
(def g1 (give 301 A 101 D full))
(def g2 (lend 302 D 301 ag9 [5 false true true]))
(def g3 (lend 303 ag9 302 ag10 [5 false true false]))
(def g4 (give 304 A 101 D [5 true false false]))
(def endG (end-of B 301))
(def regive (give 305 A 101 D full))
(def g5 (give 306 D 301 E [5 true false false]))

(def h27
  "C lends 320 and gives 321 from her ownership, and holds 322 from A; she
  is removed. The voices and the owner act's T are judged elsewhere."
  [(lend 320 C 103 ag9 [5 false true false])
   (give 321 C 103 D [5 true false false])
   (give 322 A 101 C [6 true false false])
   (owner-act-ends 103)])

(def fixed
  "Histories of the proof's own, with the options each runs under."
  [[{} [g1 g2 g3 g4 endG regive]]
   [{} h27]
   [{} [g1 g4 (give 306 D 304 C [5 true true false]) (give 307 D 301 C [5 true false false])]]
   [{} [g1 g2 (lend 306 ag9 302 ag10 full)]]
   [{} [g1 g2 (give 307 ag9 302 C [5 false true false]) (lend 308 ag9 302 C [5 false true false])
        (give 309 C 308 E [5 false true false])]]
   [{} [g1 g2 g3 (end-of ag9 301) (end-of ag10 302) (end-of D 303) (end-of D 301)]]
   [{} [g1 g5 endG (end-of D 306)]]
   [{} [g1 g5 (end-of D 306)]]
   ;; a lend needs no right to give; a give does
   [{} [g4 (lend 310 D 304 ag9 [5 true false false]) (give 311 D 304 C [5 true false false])]]
   ;; a release, one said not to hang, and the end of the see
   [{} [g1 (release 312 D 301 rx 5 true) (release 313 D 301 rx 5 false) endG]]
   [{:max-chain 2} [g1 g2 g3 (lend 314 ag10 303 run1 [5 false true false])]]
   [{:max-chain 1} [g1 g2 g3]]
   [{:max-chain 50 :chain-ceiling 2} [g1 g2 g3 (lend 314 ag10 303 run1 [5 false true false])]]
   [{:one-owner-may {:give false :end-ordinary false}}
    [g1 (lend 315 A 101 ag9 full) (give 316 A 101 D full) (end-of B 315)]]])

;; ------------------------------------------------------- generated histories

(defn- pick [^Random r coll] (nth coll (.nextInt r (count coll))))

(defn- chance [^Random r p] (< (.nextDouble r) p))

(def ^:private option-sets
  [{} {} {:max-chain 2} {:max-chain 3} {:max-chain 50 :chain-ceiling 4}
   {:one-owner-may {:give false}} {:one-owner-may {:end-ordinary false}}
   {:own-agent? (fn [p a] (or (= p A) (= [p a] [D ag9]) (= [p a] [D rx])))}
   {:covered-by? (fn [h p] (or (= h p) (and (= :anyone h) (o-person? p))))}])

(defn- narrow [^Random r rights]
  {:see (and (:see rights) (chance r 0.6))
   :write (and (:write rights) (chance r 0.6))
   :give (set (filter (fn [_] (chance r 0.5)) (:give rights)))})

(defn- any-rights [^Random r]
  {:see (chance r 0.5) :write (chance r 0.5)
   :give (set (filter (fn [_] (chance r 0.4)) [:see :write :give]))})

(defn- gen-start [^Random r seen n]
  (let [items (:started seen)
        recent (take-last 5 items)
        lent (filter :hangs? items)
        src (cond (chance r 0.08) {:id (+ 9000 (.nextInt r 3))}
                  (and (seq lent) (chance r 0.3)) (pick r (take-last 4 lent))
                  (chance r 0.5) (pick r recent)
                  :else (pick r items))
        sender (if (chance r 0.8) (:holder src) (pick r (into persons borrowers)))
        sender (if (contains? #{:anyone nil} sender) (pick r persons) sender)
        kind (if (and (:hangs? src) (chance r 0.6))
               :lent
               (pick r [:given :given :lent :lent :lent :release]))
        holder (cond (chance r 0.04) (pick r [sender :system])
                     (and (not= :given kind) (chance r 0.5)) (pick r borrowers)
                     :else (pick r (into persons (conj borrowers :anyone))))
        hangs? (if (chance r 0.9) (not= :given kind) (= :given kind))
        has (o-rights src)
        holds (cond (= :release kind) (if (chance r 0.9) {:see true} (any-rights r))
                    (chance r 0.8) (narrow r has)
                    :else (any-rights r))
        place (if (or (= :ownership (:kind src)) (nil? (:place src)) (chance r 0.05))
                [:part (pick r [5 6])]
                (:place src))]
    [:start sender {:id n :kind kind :holder holder :from (:id src) :hangs? hangs?
                    :given-by (if (chance r 0.97) sender (pick r persons))
                    :place place :holds holds}]))

(defn- gen-act [^Random r seen n]
  (let [roll (.nextDouble r)
        perms (filter #(#{:given :lent :release} (:kind %)) (:started seen))]
    (cond
      (or (< roll 0.55) (empty? perms)) (gen-start r seen n)
      (< roll 0.95) (let [it (pick r perms)
                          above (o-above seen (:id it))
                          roll (.nextDouble r)
                          sender (cond
                                   (and (seq above) (< roll 0.3)) (:holder (o-item seen (pick r above)))
                                   (< roll 0.45) (:given-by it)
                                   (< roll 0.65) (:holder (pick r (:started seen)))
                                   :else (pick r (into persons borrowers)))]
                      [:end (if (contains? #{:anyone nil} sender) (pick r persons) sender)
                       (if (chance r 0.05) 8888 (:id it))])
      :else (let [owns (filter #(and (= :ownership (:kind %)) (not (o-ended? seen (:id %))))
                               (:started seen))]
              (if (seq owns) (owner-act-ends (:id (pick r owns))) (gen-start r seen n))))))

(defn- gen-run
  "One generated history, run as it is generated, so that each act can draw
  on what the acts before it started."
  [^Random r]
  (let [opts (pick r option-sets)
        len (+ 8 (.nextInt r 14))]
    (loop [seen lane3
           n 1000
           steps []]
      (if (= len (count steps))
        steps
        (let [s (step seen opts (gen-act r seen n))]
          (recur (:after s) (inc n) (conj steps s)))))))

(defn- runs
  "The fixed histories, then `n` generated ones from one seed."
  [n]
  (let [r (Random. 20261215)]
    (concat (map (fn [[opts acts]] (run-acts lane3 opts acts)) fixed)
            (repeatedly n #(gen-run r)))))

;; ------------------------------------------------- the checks of 1 to 11

(defn- check-1 [{:keys [after a-st]}]
  (some (fn [id] (when (not= (contains? a-st id) (o-stands? after id)) [:id id]))
        (ids after)))

(defn- check-2 [{:keys [before act answer b-st a-st]}]
  (let [[kind _ x] act]
    (if (and (taken? answer) (#{:end :owner-act} kind))
      (let [expected (set (filter #(or (= % x) (o-hangs-under? before % x)) b-st))]
        (when-not (and (set/subset? a-st b-st) (= (set/difference b-st a-st) expected))
          [:ended x :fell (set/difference b-st a-st) :expected expected]))
      (when-not (set/subset? b-st a-st) [:fell-on-a-start (set/difference b-st a-st)]))))

(defn- check-3 [{:keys [before b-st a-st]}]
  (some (fn [id] (when (and (not (b-st id)) (a-st id)) [:stands-again id])) (ids before)))

(defn- check-4 [{:keys [before act b-st a-st]}]
  (let [[kind _ x] act]
    (when (= :owner-act kind)
      (let [her (:holder (o-item before x))]
        (some (fn [it]
                (let [id (:id it)]
                  (cond
                    (not (b-st id)) nil
                    (and (= :given (:kind it)) (= her (:given-by it)) (not (a-st id))) [:gift-fell id]
                    (and (:hangs? it) (= x (:from it)) (a-st id)) [:lend-stands id]
                    (and (= her (:holder it)) (not= x id) (not (o-hangs-under? before id x))
                         (not (a-st id))) [:hers-fell id])))
              (:started before))))))

(defn- start-of [{:keys [act answer]}]
  (let [[kind sender x] act]
    (when (= :start kind) [sender x answer])))

(defn- check-5 [{:keys [before] :as s}]
  (when-let [[_ x answer] (start-of s)]
    (when (taken? answer)
      (let [src (o-item before (:from x))]
        (when-not (and (o-stands? before (:from x))
                       (o-within? (o-rights x) (o-rights src)))
          [:wider-or-unbacked (:id x)])))))

(defn- check-6 [{:keys [before opts] :as s}]
  (when-let [[sender x answer] (start-of s)]
    (let [src (o-item before (:from x))
          ;; law 24: one's own agent or run; a stored reaction is never hers
          to-borrower? (and (o-borrower? (:holder x)) (not= rx (:holder x)))
          own? (and to-borrower? src (o-own? opts before sender src (:holder x)))
          rights-ok? (set/subset? (o-rights-in (o-rights x)) (:give (o-rights src)))]
      (cond
        (and (taken? answer) (not own?) (not rights-ok?)) [:passed-without-the-right (:id x)]
        (and own? (= :no-right-to-give (:why answer))) [:lend-asked-for-a-right-to-give (:id x)]))))

(defn- check-7 [{:keys [before] :as s}]
  (when-let [[_ x answer] (start-of s)]
    (when (and (taken? answer)
               (or (:hangs? (o-item before (:from x))) (o-borrower? (:holder x)))
               (not (:hangs? x)))
      [:passed-on-and-not-lent (:id x)])))

(def ^:private in-force-grid
  [{} {:max-chain 100} {:max-chain 3} {:max-chain 50 :chain-ceiling 4}
   {:max-chain nil} {:max-chain -1} {:chain-ceiling 0}])

(defn- check-8 [{:keys [after opts] :as s}]
  (or (some (fn [o] (let [n (stands/chain-in-force o)
                          c (if (nat-int? (:chain-ceiling o)) (:chain-ceiling o) 32)]
                      (when-not (and (= n (o-in-force o)) (<= n c)) [:in-force o n])))
            in-force-grid)
      (when-let [[_ x answer] (start-of s)]
        (when (and (taken? answer) (:hangs? x)
                   (< (o-in-force opts) (count (o-above after (:id x)))))
          [:chain-too-long (:id x)]))))

(defn- check-9 [{:keys [before act answer]}]
  (let [[kind sender id] act
        it (o-item before id)]
    (when (and (= :end kind) it)
      (let [grounds (o-grounds before sender it)]
        (cond
          (and (taken? answer) (= :ownership (:kind it))) [:ownership-ended id]
          (and (taken? answer) (empty? grounds)) [:ended-without-a-ground sender id]
          (and (= :not-hers-to-end (:why answer)) (seq grounds)) [:refused-with-a-ground sender id grounds])))))

(defn- check-10 [{:keys [after a-st]}]
  (some (fn [it]
          (when (and (= :release (:kind it)) (a-st (:id it)))
            (let [src (o-item after (:from it))]
              (when-not (and src (o-stands? after (:id src)) (:see (o-rights src)))
                [:release-without-its-see (:id it)]))))
        (:started after)))

(defn- check-11 [{:keys [after opts a-st]}]
  (some (fn [it]
          (when (and (:hangs? it) (a-st (:id it)))
            (let [root (stands/root-person after (:id it) opts)
                  above (filter #(:hangs? (o-item after %)) (o-above after (:id it)))]
              (when-not (and (o-person? root) (= root (o-root after (:id it)))
                             (every? #(= root (stands/root-person after % opts)) above))
                [:root (:id it) root]))))
        (:started after)))

(def ^:private checks
  {1 check-1 2 check-2 3 check-3 4 check-4 5 check-5 6 check-6
   7 check-7 8 check-8 9 check-9 10 check-10 11 check-11})

(defn- first-failure
  "The first step of the runs on which the check fails, with what it found."
  [check rs]
  (some (fn [steps] (some (fn [s] (when-let [found (check s)] {:act (:act s) :found found})) steps))
        rs))

;; ------------------------------------------------------------ sentence 12

(defn- chain-of
  "A give to D, then `n` lends, each from the one before."
  [n]
  {:started (into [{:id 0 :kind :given :holder D :from 101 :hangs? false :given-by A
                    :place [:part 5] :holds {:see true}}]
                  (for [i (range 1 (inc n))]
                    {:id i :kind :lent :holder ag9 :from (dec i) :hangs? true :given-by D
                     :place [:part 5] :holds {:see true}}))
   :ended #{}})

(def ^:private lent-item {:kind :lent :holder ag9 :place [:part 5] :holds {:see true}
                          :hangs? true :given-by D})

(def ^:private broken-cases
  "Each: what, a thunk, what it must give."
  [["a missing source" #(stands/stands? {:started [(assoc lent-item :id 1 :from 77)]} 1) false]
   ["a circle of two" #(stands/stands? {:started [(assoc lent-item :id 1 :from 2)
                                                  (assoc lent-item :id 2 :from 1)]} 1) false]
   ["a circle of one" #(stands/stands? {:started [(assoc lent-item :id 3 :from 3)]} 3) false]
   ["a lend with no source named" #(stands/stands? {:started [(assoc lent-item :id 4 :from nil)]} 4) false]
   ["32 lends, at the ceiling" #(stands/stands? (chain-of 40) 32) true]
   ["33 lends, past the ceiling" #(stands/stands? (chain-of 40) 33) false]
   ["40 lends, past the ceiling" #(stands/stands? (chain-of 40) 40) false]
   ["4 lends under a ceiling of 4" #(stands/stands? (chain-of 10) 4 {:chain-ceiling 4}) true]
   ["5 lends under a ceiling of 4" #(stands/stands? (chain-of 10) 5 {:chain-ceiling 4}) false]
   ["no root past the ceiling" #(stands/root-person (chain-of 40) 40) nil]
   ["no chain length past the ceiling" #(stands/chain-length (chain-of 40) 40) nil]
   ["a lend from past the ceiling is refused"
    #(:answer (stands/may-start (chain-of 40) ag9 (assoc lent-item :id 99 :from 40 :given-by ag9 :holder ag10)))
    :no]
   ["nil for the lane" #(stands/stands? nil nil) false]
   ["junk for the lane" #(stands/stands? {:started 5 :ended 7} 1) false]
   ["junk items" #(stands/stands? {:started [nil 3 "x" {:id 1}] :ended #{}} 1) true]
   ["junk inputs" #(stands/stands? lane3 101 {:chain-ceiling "x" :covered-by? 3 :own-agent? nil}) true]
   ["a start of junk" #(:answer (stands/may-start {:started 5} nil 7 :junk)) :no]
   ["a start from nil" #(:answer (stands/may-start nil D {:id 1 :kind :given})) :no]
   ["an end of junk" #(:answer (stands/may-end {:ended 5} D nil)) :no]
   ["what junk holds" #(stands/holds {:started [{:kind :ownership :holder D}]} D 5) {:see false :write false :give #{}}]
   ["a release of junk" #(stands/released? 5 D 5) false]
   ["holds with odd rights" #(stands/holds {:started [{:id 1 :kind :given :holder D :place [:part 5]
                                                     :holds {:see "yes" :give true}}]} D 5)
    {:see false :write false :give #{}}]])

(defn- check-12 []
  (some (fn [[what f expected]]
          (let [got (try (f) (catch Throwable t [:threw (.getSimpleName (class t))]))]
            (when (not= expected got) [what :gave got :expected expected])))
        broken-cases))

;; ------------------------------------------------------------ sentence 13

(defn- climb-ids [seen id] (:ids (#'stands/climb (#'stands/context seen {}) id)))

(defn- hangs-under? [seen i x] (boolean (some #{x} (rest (climb-ids seen i)))))

(defn- final [acts] (:after (peek (run-acts lane3 {} acts))))

(defn- verdicts [acts] (mapv #(if (taken? (:answer %)) :T :R) (run-acts lane3 {} acts)))

(defn- live [acts ids'] (let [s (final acts)] (mapv #(stands/stands? s %) ids')))

(defn- live-rights [seen]
  (frequencies (for [it (:started seen)
                     :when (#{:given :lent :release} (:kind it))
                     :when (stands/stands? seen (:id it))]
                 [(:holder it) (:place it) (:holds it)])))

(defn- lent-under? [seen x]
  (boolean (some #(and (#{:given :lent :release} (:kind %)) (stands/stands? seen (:id %))
                       (hangs-under? seen (:id %) x))
                 (:started seen))))

(def pairs
  "Each history of `Pairs.lean`, section 3, for the eight statements: the
  pair's name, the Lean's line, the same history in this form, and the
  Lean's answer copied by hand. Not run against Lean here."
  [["anEndUnseatsExactlyWhatHangsOnIt, onlyWhatHangsFalls"
    "[301, 302, 303, 304].map (live [g1, g2, g3, g4]) == [true, true, true, true]"
    #(live [g1 g2 g3 g4] [301 302 303 304]) [true true true true]]
   ["anEndUnseatsExactlyWhatHangsOnIt, onlyWhatHangsFalls"
    "(lineOf [g1, g2, g3, g4, endG]).verdicts == [T, T, T, T, T]"
    #(verdicts [g1 g2 g3 g4 endG]) [:T :T :T :T :T]]
   ["anEndUnseatsExactlyWhatHangsOnIt, onlyWhatHangsFalls"
    "[301, 302, 303, 304].map (live [g1, g2, g3, g4, endG]) == [false, false, false, true]"
    #(live [g1 g2 g3 g4 endG] [301 302 303 304]) [false false false true]]
   ["anEndUnseatsExactlyWhatHangsOnIt, onlyWhatHangsFalls"
    "hangsUnder (stateOf [g1, g2, g3, g4]).started 303 301"
    #(hangs-under? (final [g1 g2 g3 g4]) 303 301) true]
   ["anEndUnseatsExactlyWhatHangsOnIt, onlyWhatHangsFalls"
    "!hangsUnder (stateOf [g1, g2, g3, g4]).started 304 301"
    #(hangs-under? (final [g1 g2 g3 g4]) 304 301) false]
   ["endedIsEnded"
    "(lineOf [g1, g2, g3, g4, endG, regive]).verdicts.getLast? == some T"
    #(peek (verdicts [g1 g2 g3 g4 endG regive])) :T]
   ["endedIsEnded"
    "[301, 302, 303, 305].map (live [g1, g2, g3, g4, endG, regive]) == [false, false, false, true]"
    #(live [g1 g2 g3 g4 endG regive] [301 302 303 305]) [false false false true]]
   ["whatAnOwnerGaveStands"
    "(lineOf h27).verdicts == [T, T, T, T, T, T]  (here: the three starts and the removal; the two voices are judged elsewhere)"
    #(verdicts h27) [:T :T :T :T]]
   ["whatAnOwnerGaveStands"
    "[103, 320, 321, 322].map (live h27) == [false, false, true, true]"
    #(live h27 [103 320 321 322]) [false false true true]]
   ["whatAnOwnerGaveStands"
    "[103, 320, 321, 322].map (live (h27.take 4 ++ [removeC [331]])) == [true, true, true, true]  (the refused removal: here, no removal)"
    #(live (take 3 h27) [103 320 321 322]) [true true true true]]
   ["noStartExceedsItsSource"
    "verdicts [g1, g4, give 306 (me 4) 304 (.person 3) ⟨5, true, true, false⟩, give 307 (me 4) 301 (.person 3) ⟨5, true, false, false⟩] == [T, T, R .backed, T]"
    #(verdicts [g1 g4 (give 306 D 304 C [5 true true false]) (give 307 D 301 C [5 true false false])])
    [:T :T :R :T]]
   ["noStartExceedsItsSource"
    "verdicts [g1, g2, lend 306 (agent 9) 302 (.agent 10) full] == [T, T, R .backed]"
    #(verdicts [g1 g2 (lend 306 ag9 302 ag10 full)]) [:T :T :R]]
   ["noGiveUnderALend"
    "verdicts [g1, g2, give 307 (agent 9) 302 (.person 3) ⟨5, false, true, false⟩, lend 308 (agent 9) 302 (.person 3) ⟨5, false, true, false⟩] == [T, T, R .backed, T]"
    #(verdicts [g1 g2 (give 307 ag9 302 C [5 false true false]) (lend 308 ag9 302 C [5 false true false])])
    [:T :T :R :T]]
   ["nothingLentEndsItsSource"
    "verdicts [g1, g2, g3, endOf 309 (agent 9) (.part 5) [301] [302], endOf 311 (me 4) (.part 5) [303], endOf 312 (me 4) (.part 5) [301]] == [T, T, T, R .backed, T, T]"
    #(verdicts [g1 g2 g3 (end-of ag9 301) (end-of D 303) (end-of D 301)]) [:T :T :T :R :T :T]]
   ["theCleanEnd"
    "!lentUnder (stateOf [g1]) 301"
    #(lent-under? (final [g1]) 301) false]
   ["theCleanEnd"
    "sameRights (liveRights (stateOf [g1, endG, regive])) (liveRights (stateOf [g1]))"
    #(= (live-rights (final [g1 endG regive])) (live-rights (final [g1]))) true]
   ["theCleanEnd"
    "lentUnder (stateOf [g1, g2]) 301"
    #(lent-under? (final [g1 g2]) 301) true]
   ["theCleanEnd"
    "!sameRights (liveRights (stateOf [g1, g2, endG, regive])) (liveRights (stateOf [g1, g2]))"
    #(= (live-rights (final [g1 g2 endG regive])) (live-rights (final [g1 g2]))) false]
   ;; section 3, not one of the eight: the giver ends only while her source stands
   ["(section 3, law 28) the giver while her source stands"
    "verdicts [g1, g5, endG, endOf 313 (me 4) (.part 5) [306]] == [T, T, T, R .backed]"
    #(verdicts [g1 g5 endG (end-of D 306)]) [:T :T :T :R]]
   ["(section 3, law 28) the giver while her source stands"
    "verdicts [g1, g5, endOf 313 (me 4) (.part 5) [306]] == [T, T, T]"
    #(verdicts [g1 g5 (end-of D 306)]) [:T :T :T]]])

(defn- check-13 []
  (some (fn [[pair guard f lean]]
          (let [got (f)] (when (not= lean got) [pair guard :gave got :lean lean])))
        pairs))

;; ------------------------------------------------ two checks beside the list

(def extra
  {:holds "What a party holds on a part is what her standing permissions on it hold, and all of it on every part for an owner."
   :two-ids "The form with two ids reads as the form with one: it comes from what it is lent from when it is lent, else from what it was given from, and hangs exactly when it is lent."
   :exact "A cover of one exact act lets that act through once: the act uses it up, and a second act under it is refused (laws 26, 29)."
   :narrowed "A narrowing only takes away: what is left covers what both covers have in common, two parts or two exact acts have nothing in common, and no later narrowing gives any of it back (laws 25, 26, 29)."
   :everyone "Only an owner gives to everyone, from her ownership; everyone holds only a give, nothing is lent from it, and what it holds reaches persons alone (laws 24, 25)."
   :sees "A permission is seen by its holder, its giver while what she gave from stands, a lender above while her lend stands, and an owner (law 28)."})

(def ^:private all {:see true :write true :give #{:see :write :give}})
(def ^:private nothing {:see false :write false :give #{}})

(def ^:private holds-cases
  (let [s1 (final [g1 g4])
        s2 (final [g1 g4 (release 312 D 301 rx 5 true) endG])]
    [["an owner on a part nobody gave" #(stands/holds lane3 A 9) all]
     ["D on part 5" #(stands/holds s1 D 5) all]
     ["D on part 6" #(stands/holds s1 D 6) nothing]
     ["D on part 5 once 301 is ended" #(stands/holds s2 D 5) {:see true :write false :give #{}}]
     ["an agent holds no owner's rights" #(stands/holds s1 ag9 5) nothing]
     ["a release stands while its see does" #(stands/released? (final [g1 (release 312 D 301 rx 5 true)]) rx 5) true]
     ["a release falls with its see" #(stands/released? s2 rx 5) false]
     ["a removed owner holds nothing of the lane" #(stands/holds (final h27) C 5) nothing]
     ["what she was given stays hers" #(stands/holds (final h27) C 6) {:see true :write false :give #{}}]]))

(def ^:private two-id-cases
  [["a give" #(stands/from-two-ids {:id 1 :given-from 9 :holder D})
    {:id 1 :holder D :from 9 :hangs? false}]
   ["a lend" #(stands/from-two-ids {:id 2 :given-from 9 :lent-from 9 :holder ag9})
    {:id 2 :holder ag9 :from 9 :hangs? true}]
   ["a lend that names only what it is lent from" #(stands/from-two-ids {:id 3 :lent-from 8})
    {:id 3 :from 8 :hangs? true}]
   ["given and lent from two ids: it hangs on the lent one" #(stands/from-two-ids {:id 4 :given-from 9 :lent-from 8})
    {:id 4 :from 8 :hangs? true}]])

;; run 5, round 1: the exact cover used up (laws 26, 29), everyone (law 24),
;; and who may see a permission (law 28, K175, K267)

(def ^:private o101 {:id 101 :kind :ownership :holder A :place [:part 5]})

(def ^:private exact-cases
  (let [ln {:id 2 :kind :lent :holder ag9 :place [:part 5] :from 101 :hangs? true :given-by A
            :holds {:part 5 :write true :exact :d1}}
        gv {:id 3 :kind :given :holder B :place [:part 5] :from 101 :hangs? false :given-by A
            :holds {:part 5 :see true :write true :give #{:write} :exact :d1}}
        l4 {:id 4 :kind :lent :holder ag9 :place [:part 5] :from 3 :hangs? true :given-by B
            :holds {:part 5 :write true :exact :d1}}
        s {:started [o101 ln] :ended #{}}
        act {:who ag9 :stands [2] :src 2 :digest :d1}]
    [["the act a cover of one exact act names is let through" #(stands/may-write s act 5) {:answer :yes}]
     ["it uses the cover up" #(stands/used-by s act 5) [2]]
     ["another act uses nothing" #(stands/used-by s (assoc act :digest :d2) 5) []]
     ["a second act under the used cover is refused"
      #(stands/may-write (assoc s :ended #{2}) act 5) {:answer :no :why :names-what-does-not-stand}]
     ["a cover above it on the same act is used too"
      #(stands/used-by {:started [o101 gv l4] :ended #{}} {:who ag9 :stands [4] :srcs [4] :digest :d1} 5) [4 3]]
     ["a part-wide cover is not used"
      #(stands/used-by {:started [o101 (assoc ln :holds {:part 5 :write true})] :ended #{}} act 5) []]]))

(def ^:private narrowed-cases
  (let [gv {:id 3 :kind :given :holder B :place [:part 5] :from 101 :hangs? false :given-by A
            :holds (assoc all :part 5)}
        to (fn [i more] {:id (+ 10 i) :kind :narrowing :holder B :place [:part 5] :from 3 :holds (merge all {:part 5} more)})
        ;; what B may write under it after the narrowings: the act :d1, the act :d2
        writes (fn [& narrowings]
                 (let [s {:started (into [o101 gv] (map-indexed to) narrowings) :ended #{}}]
                   (mapv #(:answer (stands/may-write s {:who B :stands [3] :src 3 :digest %} 5)) [:d1 :d2])))]
    [["not narrowed" #(writes) [:yes :yes]]
     ["to no more than it is" #(writes {}) [:yes :yes]]
     ["to one exact act" #(writes {:exact :d1}) [:yes :no]]
     ["to one exact act, then to its part" #(writes {:exact :d1} {}) [:yes :no]]
     ["to two exact acts" #(writes {:exact :d1} {:exact :d2}) [:no :no]]
     ["to two exact acts, then to its part" #(writes {:exact :d1} {:exact :d2} {}) [:no :no]]
     ["to another part" #(writes {:part 6}) [:no :no]]
     ["to another part, then to its own" #(writes {:part 6} {}) [:no :no]]
     ["to an act of another part" #(writes {:part 6 :exact :d1}) [:no :no]]
     ["its write taken, then asked for again" #(writes {:write false} {}) [:no :no]]]))

(def ^:private narrowed-copies
  "`meet-rights` with one of its rules out."
  (let [f @#'stands/meet-rights]
    [["the last narrowing alone counts" (fn [_ s] s)]
     ["the part of a right is not read" (fn [r s] (f (dissoc r :part) (dissoc s :part)))]
     ["the exact act of a right is not read" (fn [r s] (f (dissoc r :exact) (dissoc s :exact)))]]))

(def ^:private everyone-cases
  (let [all-give {:id 600 :kind :given :holder :anyone :place [:part 5] :from 101 :hangs? false
                  :given-by A :holds {:part 5 :see true}}
        g4 {:id 4 :kind :given :holder B :place [:part 5] :from 101 :hangs? false :given-by A
            :holds {:part 5 :see true :write true :give #{:see :write :give}}}
        a5 (assoc all-give :id 5 :holds {:part 5 :see true :write true :give #{:see :write :give}})]
    [["an owner gives to everyone from her ownership"
      #(stands/may-start {:started [o101] :ended #{}} {:who A :stands [101]} all-give) {:answer :yes}]
     ["the right to give does not reach everyone"
      #(stands/may-start {:started [o101 g4] :ended #{}} {:who B :stands [4]} (assoc all-give :from 4 :given-by B))
      {:answer :no :why :only-an-owner-gives-to-everyone}]
     ["nothing is lent to everyone"
      #(stands/may-start {:started [o101] :ended #{}} {:who A :stands [101]} (assoc all-give :kind :lent :hangs? true))
      {:answer :no :why :everyone-holds-only-a-give}]
     ["nothing is lent from what everyone holds"
      #(stands/may-start {:started [o101 a5] :ended #{}} {:who C :stands [5]}
                         {:id 600 :kind :lent :holder ag9 :place [:part 5] :from 5 :hangs? true :given-by C :holds {:part 5 :see true}})
      {:answer :no :why :lent-from-what-everyone-holds}]
     ["a person holds what everyone holds" #(stands/holds {:started [o101 a5] :ended #{}} C 5) all]
     ["an agent does not" #(stands/holds {:started [o101 a5] :ended #{}} ag9 5) nothing]]))

(def ^:private sees-cases
  (let [g6 {:id 6 :kind :given :holder B :place [:part 5] :from 101 :hangs? false :given-by A :holds {:part 5 :see true :give #{:see}}}
        l7 {:id 7 :kind :lent :holder C :place [:part 5] :from 6 :hangs? true :given-by B :holds {:part 5 :see true :give #{:see}}}
        l8 {:id 8 :kind :lent :holder D :place [:part 5] :from 7 :hangs? true :given-by C :holds {:part 5 :see true}}
        s {:started [o101 g6 l7 l8] :ended #{}}]
    [["a lender above sees what she lent while her lend stands" #(stands/sees-item? s C 8) true]
     ["and not once it has ended" #(stands/sees-item? (assoc s :ended #{7}) C 8) false]
     ["its holder sees it" #(stands/sees-item? s D 8) true]
     ["an owner sees it" #(stands/sees-item? s A 8) true]
     ["someone else does not" #(stands/sees-item? s E 8) false]
     ["by an act, the giver sees it only naming what she gave from"
      #(vector (stands/sees-item? s {:who B :stands []} 7) (stands/sees-item? s {:who B :stands [6]} 7)) [false true]]]))

(defn- check-cases [cases]
  (some (fn [[what f expected]]
          (let [got (try (f) (catch Throwable t [:threw (.getSimpleName (class t))]))]
            (when (not= expected got) [what :gave got :expected expected])))
        cases))

;; ---------------------------------------------------- the copies, one rule out

(def ^:private stands-in? #'stands/stands-in?)
(def ^:private climb #'stands/climb)
(def ^:private ended-in? #'stands/ended-in?)
(def ^:private falls-with-source? #'stands/falls-with-source?)
(def ^:private within? #'stands/within?)
(def ^:private start-rules #'stands/start-rules)
(def ^:private lender-above? #'stands/lender-above?)

(defn- without-rule [why] (vec (remove #(= why (first %)) @start-rules)))

(defn- climb-missing-is-a-top
  "`climb` with the rule for a missing source taken out: it reads as a top."
  [ctx id]
  (let [idx (:idx ctx)
        ceiling (:chain-ceiling (:o ctx))]
    (loop [id id
           ids []
           walked #{}]
      (let [it (get idx id)]
        (cond
          (nil? it) {:ids (if (seq ids) ids [id]) :whole? true}
          (contains? walked id) {:ids ids :broken :circle}
          (not (falls-with-source? it)) {:ids (conj ids id) :whole? true}
          (>= (count ids) ceiling) {:ids (conj ids id) :broken :past-the-ceiling}
          :else (recur (:from it) (conj ids id) (conj walked id)))))))

(def ^:private copies
  "For each sentence: the rule taken out, and the vars that the copy
  replaces."
  {1  ["only the permission itself must be unended, not what it hangs on"
       (fn [] {stands-in? (fn [ctx id] (boolean (and (:whole? (climb ctx id)) (not (ended-in? ctx id)))))})]
   2  ["what is lent does not fall with its source"
       (fn [] {falls-with-source? (constantly false)})]
   3  ["an end is undone when the same holder is given the same right on the same part, as today's written-over row is"
       (fn [] {ended-in? (fn [ctx id]
                           (let [it (get (:idx ctx) id)]
                             (and (contains? (:ended ctx) id)
                                  (not-any? #(and (not= id (:id %)) (not (contains? (:ended ctx) (:id %)))
                                                  (= (map % [:holder :place :holds]) (map it [:holder :place :holds])))
                                            (vals (:idx ctx))))))})]
   4  ["a give hangs on what it was given from"
       (fn [] {falls-with-source? (fn [it] (boolean (or (:hangs? it) (some? (:from it)))))})]
   5  ["no right is held against its source"
       (fn [] {within? (constantly true)})]
   6  ["passing on needs no right to give"
       (fn [] {start-rules (without-rule :no-right-to-give)})]
   7  ["what is passed on from a borrow may be a give"
       (fn [] {start-rules (without-rule :passed-on-from-a-borrow)})]
   8  ["the policy's number is not read: only the ceiling holds"
       (fn [] {#'stands/chain-in-force (fn [opts] (:chain-ceiling (#'stands/inputs opts)))})]
   9  ["'above' loses its direction: a holder below may end too"
       (fn [] (let [above @lender-above?]
                {lender-above? (fn [ctx act id]
                                 (or (above ctx act id)
                                     (boolean (some #(and (= (:who act) (:holder %))
                                                          (some #{id} (rest (:ids (climb ctx (:id %))))))
                                                    (vals (:idx ctx))))))}))]
   10 ["a start need not hang as its kind says"
       (fn [] {start-rules (without-rule :hangs-not-its-kind)})]
   11 ["the root is the holder of the permission itself"
       (fn [] {#'stands/root-person (fn [seen id & _] (:holder (o-item seen id)))})]
   12 ["a missing source reads as a top"
       (fn [] {climb climb-missing-is-a-top})]})

;; ------------------------------------------------------------------- the run

(def ^:private red-histories 300)

(defn- failure-of
  "What sentence `k` found wrong, or nil: 1 to 11 over the fixed histories
  and `n` generated ones, 12 over its cases, 13 over the pairs."
  [k n]
  (cond
    (<= 1 k 11) (first-failure (checks k) (runs n))
    (= 12 k) (check-12)
    (= 13 k) (check-13)))

(defn- report [ok? word k found]
  (println word (sentences k))
  (when (and (not ok?) found) (println "       found:" (pr-str found)))
  (flush)
  ok?)

(defn- sentence-14
  "Every check of 1 to 11 after every act, and one line on what the
  histories did: how many acts, and how each was answered."
  []
  (let [all-checks (fn [s] (some (fn [[k c]] (when-let [x (c s)] [k x])) checks))
        [n answers found]
        (reduce (fn [[n answers _] steps]
                  (let [found (first-failure all-checks [steps])
                        answers (reduce (fn [m {[kind] :act a :answer}]
                                          (update m (str (name kind) " " (name (:answer a)) " "
                                                         (some-> (or (:why a) (:as a)) name))
                                                  (fnil inc 0)))
                                        answers steps)]
                    (if found (reduced [(inc n) answers found]) [(inc n) answers nil])))
                [0 (sorted-map) nil]
                (drop (count fixed) (runs 10000)))]
    (println "       over" n "histories," (reduce + (vals answers)) "acts:" (pr-str answers))
    (report (nil? found) (if found "FAILED" "PASSED") 14 found)))

(defn- red [k]
  (let [[rule replaced] (copies k)
        found (with-redefs-fn (replaced) #(failure-of k red-histories))]
    (println "    copy:" rule "->" (if found (pr-str (:found found found)) "the check passed"))
    (report (some? found) (if found "RED" "NOT RED") k nil)))

(defn -main [& _]
  (let [results (-> []
                    (into (map (fn [k] (let [found (failure-of k red-histories)]
                                         (report (nil? found) (if found "FAILED" "PASSED") k found))))
                          (range 1 14))
                    (conj (sentence-14))
                    (into (map (fn [[k cases]]
                                 (let [found (check-cases cases)]
                                   (println (if found "FAILED" "PASSED") (extra k))
                                   (when found (println "       found:" (pr-str found)))
                                   (nil? found))))
                          [[:holds holds-cases] [:two-ids two-id-cases] [:exact exact-cases] [:narrowed narrowed-cases]
                           [:everyone everyone-cases] [:sees sees-cases]])
                    (into (map (fn [[rule copy]]
                                 (let [found (with-redefs-fn {#'stands/meet-rights copy} #(check-cases narrowed-cases))]
                                   (println "    copy:" rule "->" (if found (pr-str found) "the check passed"))
                                   (println (if found "RED" "NOT RED") (extra :narrowed))
                                   (some? found))))
                          narrowed-copies)
                    (into (map red) (range 1 13)))
        failed (count (remove true? results))]
    (println (if (zero? failed) "All held." (str failed " failed.")))
    (shutdown-agents)
    (System/exit (if (zero? failed) 0 1))))

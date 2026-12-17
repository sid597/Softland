(ns softland.store.mends-proof
  "The proof of four mends of 13 December 2026, each of a fault that was
  found in the store as it was built. It needs no cluster. One command, from
  the repository root:

    clojure -M:store -m softland.store.mends-proof

  It prints the sentence of each check after PASSED or FAILED, prints each
  thing that it showed on a line that starts with SHOWN, prints those lines
  again together at the end, and exits with a status that is not zero when
  a check fails.

  Approach. Each check is a case: its sentence, a function of no argument,
  and what that function must give. A case decides things with the walk in
  memory (`softland.store.record.in-memory`), one after the other, each
  against the rows that the things before it wrote: the walk that both
  gates drive, so what it decides here a gate decides on a cluster. Each
  group starts from an empty record.

  What it shows, in order.

  1. A number as it arrives. A decimal's trailing zeros go out in time that
     does not grow with their square (`softland.store.act/stripped`), with
     the JDK's own result; a number over the bound of a number as it
     arrived is refused from the length of its bits, with no text made.
  2. The order of the checks of places. What an author may do is asked
     before whether a fact that she names to replace is current, so the
     word of one who may not write says nothing of the place.
  3. A holder's run. A permission that fell with one above it holds no
     give back; and one who holds a permission only through everyone does
     not fill another's run.
  4. The other gate. A thing for a lane of the other gate is a stray, so
     one act-id has one answer across the two gates.

  What it does not show. A gate on a cluster: the module proof holds a
  thing on the wrong depot there. The times are of one process on the
  machine that runs the proof, each the best of a few runs; they are held
  to bounds many times over what was measured, to tell a cost that grows
  with the square from one that does not, and say nothing finer. Clojure's
  own hash of a decimal strips its zeros with the JDK: a decimal that is a
  key of a map or a part of a set pays that where the collection is built,
  before any code of the store runs, in the wire's reader and in Rama's
  reading of a depot's record. That is shown and not mended."
  (:refer-clojure :exclude [agent])
  (:require [clojure.string :as str]
            [clojure.test :refer [deftest is run-tests]]
            [softland.store.act :as act]
            [softland.store.door.declaration :as declaration]
            [softland.store.door.digest :as digest]
            [softland.store.gate.first-act :as first-act]
            [softland.store.permissions :as perm :refer [person agent]]
            [softland.store.record.in-memory :as memory]
            [softland.store.record.rows :as record])
  (:import [java.math BigDecimal BigInteger]
           [java.util Random UUID]))

(defonce ^{:private true
           :doc "The lines that the proof has printed with SHOWN, in order, for the
  recap that `-main` prints at the end."}
  shown-lines (atom []))

(defn- shown
  [& xs]
  (let [line (apply print-str "SHOWN" xs)]
    (swap! shown-lines conj line)
    (println line)
    (flush)))

(defn- outcome-of
  "What a case's function gave, or [:threw the class] when it threw."
  [[_ f _]]
  (try (f)
       (catch Throwable t [:threw (.getSimpleName (class t))])))

(defn- holds
  "Checks each case of a group, and prints its sentence after PASSED or
  FAILED. Gives the number of cases."
  [cases]
  (doseq [[what _ expected :as c] cases]
    (println (if (is (= expected (outcome-of c)) what) "PASSED" "FAILED") what))
  (count cases))

;; ------------------------------------------------------- what the cases use

(def ^:private lane
  "A lane that starts with the streaming depot."
  :studio)

(def ^:private asha (person :asha))
(def ^:private ben (person :ben))
(def ^:private cal (person :cal))
(def ^:private dee (person :dee))
(def ^:private zed (person :zed))
(def ^:private bens-bot (agent :bens-bot))
(def ^:private zeds-bot (agent :zeds-bot))

(def ^:private ashas-own
  "Asha's permission in the lane that she makes: an owner's."
  (perm/first-permission asha lane))

(def ^:private everyones
  "The permission by which Asha opens her lane as she makes it: anyone at
  all sees."
  (perm/open-permission lane asha))

(defn- uuid [n] (UUID. 0 (long n)))

(defn- thing
  "An act as it arrives: under the act-id of the number `n`, with a time."
  [n act]
  (assoc act :act-id [(:lane act) (uuid n)] declaration/time-part (long n)))

(defn- act
  "An act of `who` in the lane under a permission, or under none."
  [who permission & facts]
  (cond-> {:version 1 :who who :lane lane :facts (vec facts)}
    permission (assoc :permission (perm/permission-id permission))))

(def ^:private making
  "Asha makes the lane and opens it to anyone."
  (perm/making-act lane asha asha {:open? true}))

(defn- word
  "What a walk's outcome says, as one word."
  [outcome]
  (cond (:stray outcome) [:stray (:stray outcome)]
        (:repeat outcome) :repeat
        :else (:verdict outcome)))

(defn- decided
  "Decides acts at a gate, one after the other, from an empty record: the
  n-th under the act-id of the number n, counted from 1. Gives the record
  after and the word of each."
  [gate & acts]
  (reduce (fn [{:keys [record words]} [n an-act]]
            (let [{:keys [record outcome]} (memory/decide record gate (thing n an-act))]
              {:record record :words (conj words (word outcome))}))
          {:record memory/empty-record :words []}
          (map-indexed (fn [i an-act] [(inc i) an-act]) acts)))

(defn- run-of
  "The ids of the permissions whose keys a holder's run holds in a record."
  [rec holder]
  (let [[from to] (record/by-holder-run lane holder)]
    (into [] (keep (fn [[k _]] (record/permission-of-by-holder-key k)))
          (subseq (:by-holder rec) >= from < to))))

(defn- best-ms
  "The least time of `n` runs of a function, in milliseconds, and what the
  last run gave."
  [n f]
  (reduce (fn [[least _] _]
            (let [start (System/nanoTime)
                  gave (f)]
              [(min (double least) (/ (- (System/nanoTime) start) 1e6)) gave]))
          [Double/MAX_VALUE nil]
          (range n)))

;; ------------------------------------------------ 1. a number as it arrives

(defn- zeros
  "The decimal that is written `1` and `n` zeros."
  [n]
  (BigDecimal. (.pow BigInteger/TEN (int n)) 0))

(defn- same-strip
  "What the store's strip and the JDK's give for one decimal, each as its
  unscaled value and scale, or as the class of what it threw; true when
  they are the same."
  [^BigDecimal x]
  (let [told (fn [f] (try (let [^BigDecimal y (f x)] [(.unscaledValue y) (.scale y)])
                          (catch Throwable t [:threw (.getSimpleName (class t))])))]
    (= (told act/stripped) (told #(.stripTrailingZeros ^BigDecimal %)))))

(defn- writes-a-value
  "Asha's act that writes one value at one place of her lane."
  [v]
  (act asha ashas-own {:e :note-1 :k :text :v v}))

(def ^:private number-cases
  (let [made (:record (decided :streaming making))
        decide-in-the-lane (fn [n v] (let [t (thing n (writes-a-value v))]
                                       (fn [] (memory/decide made :streaming t))))
        told (fn [{:keys [record outcome]}]
               [(word outcome) (:value (get-in record [:facts (record/place-key lane :note-1 :text)]))])
        a-million (zeros 1000000)
        a-million-whole (bigint (.pow BigInteger/TEN (int 1000000)))]
    [["the store's strip of a decimal's trailing zeros gives what the JDK's gives, unscaled value and scale, and throws where it throws: 3,000 decimals made by chance, of up to 136 bits before their zeros, with up to 400 zeros and a scale between -1,000 and 1,000, each also negated; zero at five scales; 1 and n zeros for 21 counts from none to 65,533; and three whose scale would pass below an int"
      (fn [] (let [r (Random. 13)
                   by-chance (for [_ (range 3000)]
                               (let [u (.multiply (BigInteger. (int (+ 1 (.nextInt r 136))) r)
                                                  (.pow BigInteger/TEN (int (.nextInt r 400))))
                                     u (if (.nextBoolean r) (.negate u) u)]
                                 (BigDecimal. u (int (- (.nextInt r 2001) 1000)))))
                   of-zero (map #(BigDecimal. BigInteger/ZERO (int %)) [0 1 -1 400 -400])
                   of-ten (map zeros [0 1 2 17 18 19 76 77 78 255 256 257 300 1023 1024 5000 32767 32768 32769 65532 65533])
                   at-the-edge (map #(BigDecimal. (.pow BigInteger/TEN (int 300)) (int (+ Integer/MIN_VALUE (long %)))) [0 5 299])]
               (mapv #(every? same-strip %) [by-chance of-zero of-ten at-the-edge])))
      [true true true true]]
     ["the bound of a number as it arrived is the bits of a number of as many digits as a number's text can have characters: a number of 65,536 nines has 217,706 bits and is within it, and 2 to that power is over it; a long, a double, a string and a small decimal are no numbers over it"
      (fn [] [act/max-number-bits
              declaration/max-token-text
              (.bitLength (.subtract (.pow BigInteger/TEN (int declaration/max-token-text)) BigInteger/ONE))
              (mapv act/too-long-a-number?
                    [(bigint (.subtract (.pow BigInteger/TEN (int 65536)) BigInteger/ONE))
                     (bigint (.shiftLeft BigInteger/ONE 217706))
                     (BigDecimal. (.shiftLeft BigInteger/ONE 217706) 5)
                     (.shiftLeft BigInteger/ONE 217706)
                     7 7.5 "a text" 1.50M])])
      [217706 65536 217706 [false true true true false false false false]]]
     ["a value that holds 1 and a million zeros with an M, whose text in its normal form is 1E+1000000M, eleven characters, is refused :number-or-keyword-too-long by the maker's check and by a gate, also as a part deep in a value and as a whole number with an N; the gate decides the thing whole, digest and answer among it, in under 5 ms, the best of five decisions of each"
      (fn [] (let [things [(decide-in-the-lane 2 a-million)
                           (decide-in-the-lane 3 {:deep [1 {:deeper [a-million]}]})
                           (decide-in-the-lane 4 a-million-whole)]
                   timed (mapv #(best-ms 5 %) things)]
               (shown "a number over the bound of a number as it arrived, decided whole by a gate in memory, best of five, in ms:"
                      (str/join " | " (map (fn [what [ms _]] (str what " " (format "%.3f" ms)))
                                           ["a decimal of a million zeros" "the same deep in a value" "a whole number of a million zeros"]
                                           timed)))
               [(:refuse (act/parse (writes-a-value a-million)))
                (mapv (fn [[_ gave]] (first (told gave))) timed)
                (every? (fn [[ms _]] (< ms 5.0)) timed)]))
      [:number-or-keyword-too-long
       [:number-or-keyword-too-long :number-or-keyword-too-long :number-or-keyword-too-long]
       true]]
     ["a decimal within that bound is taken as before, and its row holds the text of its normal form: 1 and 65,533 zeros, the longest that the wire carries, is accepted with the text 1E+65533M, and the gate decides it in under 250 ms, the best of three, where each of the JDK's strips of it took 0.9 s and a decision made two"
      (fn [] (let [[ms gave] (best-ms 3 (decide-in-the-lane 5 (zeros 65533)))]
               (shown "one decimal of 65,533 zeros, decided whole and accepted, best of three, in ms:" (format "%.1f" ms))
               [(told gave) (< ms 250.0)]))
      [[:accepted "1E+65533M"] true]]
     ["the act of the measure of 8 December 2026, 2,383 decimals of 10,000 zeros each in one value, is accepted, and the gate decides it in under 5 s, where the declaration's check took 47.4 s and the weighing 47.6 s"
      (fn [] (let [[ms gave] (best-ms 2 (decide-in-the-lane 6 (vec (repeat 2383 (zeros 10000)))))]
               (shown "2,383 decimals of 10,000 zeros in one value, decided whole and accepted, best of two, in ms:" (format "%.0f" ms))
               [(first (told gave)) (< ms 5000.0)]))
      [:accepted true]]
     ["a key of a thing that is no keyword is no part and is never looked up, so no hash of it is taken: a thing with a decimal of 65,533 zeros as a key beside its parts is refused :unknown-part in under 5 ms, the best of five, where Clojure's hash of that decimal takes the JDK's strip"
      (fn [] (let [t (assoc (thing 7 (writes-a-value "a text")) (zeros 65533) 1)
                   [ms gave] (best-ms 5 #(declaration/check t))
                   [hash-ms _] (best-ms 1 #(hash (zeros 65533)))]
               (shown "not mended, and outside the store: Clojure's own hash of one decimal of 65,533 zeros, which a map or a set takes of a key or a part as it is built, in ms:"
                      (format "%.0f" hash-ms) "| the declaration's check of a thing with that decimal as a key, in ms:" (format "%.3f" ms))
               [gave (< ms 5.0)]))
      [{:refuse :unknown-part} true]]]))

;; ------------------------------------------- 2. the order of the checks of places

(def ^:private order-cases
  (let [note (fn [v & [replaces]] (cond-> {:e :note-1 :k :text :v v} replaces (assoc :replaces replaces)))
        stale [[lane (uuid 2)] 0]
        current [[lane (uuid 3)] 0]
        cals (perm/given-permission cal lane ashas-own {:allows {:see true} :lent-from nil})
        dees (perm/given-permission dee lane ashas-own {:allows {:write :all} :lent-from nil})
        line (decided :streaming
                      making
                      (act asha ashas-own (note "one"))
                      (act asha ashas-own (note "two" stale))
                      ;; 4 to 6: a stranger, who sees through everyone's permission
                      (act zed everyones (note "x" current))
                      (act zed everyones (note "x" stale))
                      (act zed everyones {:e :note-9 :k :text :v "x" :replaces stale})
                      ;; 7 to 9: a person whom Asha gave seeing
                      (act asha ashas-own (perm/permission-fact cals))
                      (act cal cals (note "x" current))
                      (act cal cals (note "x" stale))
                      ;; 10 to 12: a person whom Asha gave writing and no seeing
                      (act asha ashas-own (perm/permission-fact dees))
                      (act dee dees (note "three" stale))
                      (act dee dees (note "three" current)))
        words (:words line)]
    [["the lane is made and a fact is written and then replaced, so that one fact id is current at its place and one is stale"
      (fn [] (subvec words 0 3))
      [:accepted :accepted :accepted]]
     ["one who may not write gets the word of that, whatever the fact that she names to replace: a stranger who sees through everyone's permission, naming the current fact, the stale one, and a fact at a place that holds none; and a person who was given seeing, naming the current fact and the stale one. Before, the stale one gave each :replaced-fact-not-current, so the word told anyone with standing whether a fact was still the one at its place"
      (fn [] [(subvec words 3 6) (subvec words 7 9)])
      [[:permission-does-not-allow-writing :permission-does-not-allow-writing :permission-does-not-allow-writing]
       [:permission-does-not-allow-writing :permission-does-not-allow-writing]]]
     ["one who may write is told, as the answer to her own act: a person who was given writing and no seeing is refused :replaced-fact-not-current for the stale fact and taken for the current one, and the place holds her value"
      (fn [] [(subvec words 10 12)
              (:value (get-in (:record line) [:facts (record/place-key lane :note-1 :text)]))])
      [[:replaced-fact-not-current :accepted] "\"three\""]]]))

;; ----------------------------------------------------- 3. a holder's run

(defn- member-of-asha
  "A member's permission that Asha gives a person, standing on its own."
  [holder salt]
  (perm/given-permission holder lane ashas-own {:allows perm/member-allows :lent-from nil :salt salt}))

(defn- lend
  "A lend to `holder` under `parent` and lent from it, given by `giver`."
  [holder parent giver allows salt]
  (perm/given-permission holder lane parent {:allows allows :given-by giver :salt salt}))

(def ^:private fallen-cases
  (let [first-of-bens (member-of-asha ben 1)
        second-of-bens (member-of-asha ben 2)
        lent (fn [i] (lend bens-bot first-of-bens ben {:see true} i))
        again (lend bens-bot second-of-bens ben {:see true :write :all} :again)
        line (decided :streaming
                      making
                      (act asha ashas-own (perm/permission-fact first-of-bens))
                      (apply act ben first-of-bens (map #(perm/permission-fact (lent %)) (range 32)))
                      (act ben first-of-bens (perm/permission-fact (lent 32)))
                      (act asha ashas-own (perm/end-fact first-of-bens))
                      (act asha ashas-own (perm/permission-fact second-of-bens))
                      (act ben second-of-bens (perm/permission-fact again))
                      (act bens-bot nil (perm/end-fact (lent 0))))
        words (:words line)
        before-the-lend (:record (apply decided :streaming
                                        [making
                                         (act asha ashas-own (perm/permission-fact first-of-bens))
                                         (apply act ben first-of-bens (map #(perm/permission-fact (lent %)) (range 32)))
                                         (act ben first-of-bens (perm/permission-fact (lent 32)))
                                         (act asha ashas-own (perm/end-fact first-of-bens))
                                         (act asha ashas-own (perm/permission-fact second-of-bens))]))]
    [["the bound of a holder holds for permissions that stand: Ben, a member, lends his agent 32 permissions in one act, and a 33rd is refused :holder-would-hold-too-many-permissions"
      (fn [] (subvec words 1 4))
      [:accepted :accepted :holder-would-hold-too-many-permissions]]
     ["Asha ends Ben's permission and gives him another: the 32 that he lent fell with the first and were not ended, so each keeps its row and its key, and the agent's run holds 32 keys of permissions that never stand again"
      (fn [] [(subvec words 4 6)
              (count (run-of before-the-lend bens-bot))
              (memory/may-see before-the-lend lane bens-bot)])
      [[:accepted :accepted] 32 (memory/may-see (:record (decided :streaming making)) lane bens-bot)]]
     ["a permission that fell holds no give back: Ben lends his agent under his new permission and is taken, where he was refused :holder-would-hold-too-many-permissions until the agent or an owner had ended each of the 32, which he could not do himself. The accept takes the keys of the 32 out, so the agent's run holds the one key of the new lend, and the agent sees"
      (fn [] [(nth words 6)
              (run-of (:record line) bens-bot)
              (= (memory/may-see (:record line) lane bens-bot) (memory/may-see (:record line) lane ben))])
      [:accepted [(perm/permission-id again)] true]]
     ["a fallen permission whose key went out keeps its row, and is ended as before by whoever may end it: the agent ends one of its own, and its run is as it was"
      (fn [] [(nth words 7) (run-of (:record line) bens-bot)])
      [:accepted [(perm/permission-id again)]]]]))

(def ^:private stranger-cases
  (let [zeds-lend (fn [i] (lend bens-bot everyones zed {:see true} i))
        to-zeds-bot (lend zeds-bot everyones zed {:see true} :own)
        through-zeds-bot (lend bens-bot to-zeds-bot zeds-bot {:see true} :hop)
        bens (member-of-asha ben 1)
        bens-lend (fn [i] (lend bens-bot bens ben {:see true :write :all} i))
        line (decided :streaming
                      making
                      ;; 2: the fill, in one act
                      (apply act zed everyones (map #(perm/permission-fact (zeds-lend %)) (range 32)))
                      ;; 3, 4: one lend, and the same again under another id
                      (act zed everyones (perm/permission-fact (zeds-lend 100)))
                      (act zed everyones (perm/permission-fact (zeds-lend 101)))
                      ;; 5, 6: through an agent of her own
                      (act zed everyones (perm/permission-fact to-zeds-bot))
                      (act zeds-bot to-zeds-bot (perm/permission-fact through-zeds-bot))
                      ;; 7 to 9: Ben, whom Asha gives a member's permission, lends his own agent
                      (act asha ashas-own (perm/permission-fact bens))
                      (apply act ben bens (map #(perm/permission-fact (bens-lend %)) (range 31)))
                      (act ben bens (perm/permission-fact (bens-lend 31))))
        words (:words line)
        signed-in (perm/first-permission :anyone-signed-in lane
                                         {:given-by asha :id (uuid 500) :allows {:see true :write :all} :under ashas-own})
        through (fn [allows salt] (lend bens-bot signed-in zed allows salt))
        open-to-write (decided :streaming
                               making
                               (act asha ashas-own (perm/permission-fact signed-in))
                               (act zed signed-in (perm/permission-fact (through {:see true} 1)))
                               (act zed signed-in (perm/permission-fact (through {:write :all} 2)))
                               (act zed signed-in (perm/permission-fact (through {:see true :write :all} 3)))
                               (act zed everyones (perm/permission-fact (zeds-lend 4))))]
    [["a stranger, who holds only everyone's permission to see, does not fill another's run: 32 lends of seeing to Ben's agent in one act are refused :lend-through-everyone-gives-nothing-more, where the act was taken and filled the run"
      (fn [] (nth words 1))
      :lend-through-everyone-gives-nothing-more]
     ["an agent still comes into an open lane through a person: one lend of seeing through everyone's permission is taken, and the agent sees. The same lend a second time, under another id, is refused; and so is one that the stranger makes through an agent of her own, since it ends at the same permission of everyone's"
      (fn [] [(subvec words 2 6)
              (count (run-of (:record line) zeds-bot))])
      [[:accepted :lend-through-everyone-gives-nothing-more :accepted :lend-through-everyone-gives-nothing-more] 1]]
     ["so the stranger holds one key of the agent's run, and Ben, a member, lends his own agent 31 permissions; the bound of 32 holds as before, and a 32nd of Ben's is refused by it"
      (fn [] [(subvec words 6 9)
              (count (run-of (:record line) bens-bot))
              (count (filter #{(perm/permission-id (zeds-lend 100))} (run-of (:record line) bens-bot)))])
      [[:accepted :accepted :holder-would-hold-too-many-permissions] 32 1]]
     ["through one permission of everyone's a run takes a key for each right that it allows: where anyone signed in sees and writes, a lend of seeing and then one of writing are taken, and one of both gives nothing more; a lend of seeing through the other permission of everyone's, anyone's, is another permission's and is taken"
      (fn [] (subvec (:words open-to-write) 1 6))
      [:accepted :accepted :accepted :lend-through-everyone-gives-nothing-more :accepted]]]))

;; ------------------------------------------------------ 4. the other gate

(def ^:private other-gate-cases
  (let [of-the-lane (thing 1 making)
        of-the-base (thing 1 (perm/making-act first-act/base first-act/system first-act/system))
        at (fn [gate t] (memory/decide memory/empty-record gate t))
        kept (fn [{:keys [record]}]
               (mapv #(count (get record %)) [:answers :line :things :by-who :last-stamp :facts :by-holder]))
        answers-under (fn [t & decisions]
                        (let [[a-lane a-uuid] (:act-id t)]
                          (keep #(some-> (get-in (:record %) [:answers (record/answer-key a-lane a-uuid)])
                                         record/answer-of
                                         :verdict)
                                decisions)))]
    [["the two gates agree, from a lane's id alone, on whose it is: the base starts with the microbatch depot and every other lane with the streaming depot"
      (fn [] [(first-act/depot-at-making first-act/base) (first-act/depot-at-making lane)])
      [:microbatch :streaming]]
     ["a thing for a lane of the other gate is a stray: the microbatch gate keeps the digest of a streaming lane's making act under :lane-of-the-other-gate and writes nothing else, no answer, no row of the line, no thing, no row by who, no count of stamps, no fact and no key by holder; and the streaming gate does so for the base's"
      (fn [] (let [wrong-a (at :microbatch of-the-lane)
                   wrong-b (at :streaming of-the-base)]
               [(word (:outcome wrong-a)) (kept wrong-a)
                (= (:strays (:record wrong-a)) {:lane-of-the-other-gate #{(digest/hex-of of-the-lane)}})
                (word (:outcome wrong-b)) (kept wrong-b)
                (= (:strays (:record wrong-b)) {:lane-of-the-other-gate #{(digest/hex-of of-the-base)}})]))
      [[:stray :lane-of-the-other-gate] [0 0 0 0 0 0 0] true
       [:stray :lane-of-the-other-gate] [0 0 0 0 0 0 0] true]]
     ["so one thing on both depots has one answer under its act-id, that of the gate of its lane, where the other gate kept a refusal under the same key: of the records of the two gates, each decided from empty, one holds an answer, and it is the accept"
      (fn [] [(answers-under of-the-lane (at :streaming of-the-lane) (at :microbatch of-the-lane))
              (answers-under of-the-base (at :microbatch of-the-base) (at :streaming of-the-base))])
      [[:accepted] [:accepted]]]
     ["a thing for a lane of the other gate that the declaration would refuse, and one that names a permission, are strays too: the test comes before every check that writes an answer"
      (fn [] [(word (:outcome (at :microbatch (assoc of-the-lane :version 7))))
              (word (:outcome (at :microbatch (thing 2 (act asha ashas-own {:e :note-1 :k :text :v "x"})))))])
      [[:stray :lane-of-the-other-gate] [:stray :lane-of-the-other-gate]]]
     ["a lane of the gate's own is untouched by the rule: a thing for a lane that is not made, on the depot that the lane starts with, is refused :lane-not-made under its act-id as before"
      (fn [] (word (:outcome (at :streaming (thing 2 (act asha ashas-own {:e :note-1 :k :text :v "x"}))))))
      :lane-not-made]]))

;; ------------------------------------------------------------- the checks

(deftest a-number-as-it-arrives
  (shown (holds number-cases) "checks of a number as it arrives"))

(deftest the-order-of-the-checks-of-places
  (shown (holds order-cases) "checks of the order in which a gate asks what an author may do and what a fact replaces"))

(deftest a-holders-run
  (shown (+ (holds fallen-cases) (holds stranger-cases))
         "checks of a holder's run: a permission that fell, and a lend through everyone"))

(deftest the-other-gate
  (shown (holds other-gate-cases) "checks of a thing for a lane of the other gate"))

(defn test-ns-hook
  "Runs the checks in the order in which the proof tells them."
  []
  (a-number-as-it-arrives)
  (the-order-of-the-checks-of-places)
  (a-holders-run)
  (the-other-gate))

(defn -main
  "Runs the proof and exits: status 0 when each check holds. It takes no
  argument."
  [& _]
  (let [{:keys [fail error] :as result} (run-tests 'softland.store.mends-proof)]
    (println)
    (println "THE PROOF, IN ONE PLACE")
    (run! println @shown-lines)
    (println (select-keys result [:test :pass :fail :error]))
    (shutdown-agents)
    (System/exit (if (zero? (+ fail error)) 0 1))))

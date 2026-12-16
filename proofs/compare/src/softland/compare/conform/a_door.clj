(ns softland.compare.conform.a-door
  "Brief A's build, the act door (`path2/act-door`), held to the machine on
  law 54's three things. This namespace runs in a process of its own, whose
  classpath holds A's copies (`proofs/compare/out/builds/A/src-store`, from
  `builds.edn`'s `:A`) and the harness's source, and nothing of the store's
  other builds: A's `act.clj` and `door/declaration.clj` are the new form,
  and builds B to F load today's. `softland.compare.conform.a` writes the
  cases and starts it:

    clojure -Sdeps '{:aliases {:a {:replace-paths [\"proofs/compare/out/builds/A/src-store\" \"proofs/compare/src\"]}}}' \\
      -M:a -m softland.compare.conform.a-door proofs/compare/out/A/cases.txt

  Each act of each case is turned into A's thing: `:who` is the sender's
  half of its id, `:lane` and `:pick` are UUIDs named from the id's lane and
  value, and what `Act.sent` keeps of it (place, stands, ends, each start
  whole) is held in rows, one for the act and one for each start. The sign-in
  is the act's `who`, `way` and `at`. Then, for each act:

  1. The id's check. A takes the id as hers when its gate's stray test
     (`declaration/stray-reason`: the act id the door stamped is made from
     `:who`, `:lane`, `:pick`) and its rule `:signed-in-is-the-sender` both
     pass. Held to `Act.idOk` (Core.lean 513): the id's sender is who sent.
  2. What was sent. Law 54's digest that the door gives (`additions/prepared`)
     equals the digest of her thing as sent, and of the record it appends,
     and of the same thing through the door at another time, base point and
     sign-in, with a signature on.
  3. A resend. The harness keeps a record by A's act id, as `Line.answer`
     reads its record: an act A takes as hers under an id held is answered
     `again` with the kept verdict when A's digest is the kept one, else
     `used`; an id not hers is refused in the code's name and keeps nothing;
     a new id is judged (the verdict is the machine's: A judges nothing).
     Held to the machine's answer to `run`, act by act.

  An act with a cause, or sent by a reaction, is not built in A (a cause
  waits for a later edition; A has no reaction party): counted, not compared."
  (:require [clojure.java.io :as io]
            [clojure.string :as str]
            [clojure.walk :as walk]
            [softland.compare.conform.machine :as machine]
            [softland.compare.conform.text :as t]
            [softland.store.door.additions :as additions]
            [softland.store.door.declaration :as declaration]
            [softland.store.door.digest :as digest]
            [softland.store.door.ids :as ids]))

(defn uuid-of [tag x]
  (java.util.UUID/nameUUIDFromBytes (.getBytes (str tag ":" (pr-str x)) "UTF-8")))

(defn a-party
  "A's party for the machine's: a person as she is, an agent under A's
  `:agent.<uuid>`, the system; nil for a reaction."
  [p]
  (cond (= :system p) :system
        (t/person? p) p
        (and (keyword? p) (str/starts-with? (name p) "agent.")) (ids/party :agent (uuid-of "agent" p))
        :else nil))

(defn- clean [x]
  (walk/postwalk (fn [v] (cond (map? v) (into (sorted-map) (remove (comp nil? val) v))
                               (nil? v) :none
                               :else v))
                 x))

(defn thing-of
  "A's thing for a machine act whose id is picked, as she sends it."
  [a]
  (let [[_ sender n lane] (:id a)
        pl (:place a)]
    {:version 1
     :who (a-party sender)
     :lane (uuid-of "lane" (or lane 0))
     :pick (uuid-of "pick" n)
     :place (if (and (vector? pl) (= :part (first pl))) [:part (uuid-of "part" (second pl))] [:fixed-path])
     :stands-on []
     :facts (into [{:e (uuid-of "sent" 0) :k :conform/sent
                    :v (clean {:place pl :stands (:stands a) :ends (:ends a)})}]
                  (map-indexed (fn [i st] {:e (uuid-of "start" i) :k :conform/start :v (clean st)}) (:starts a)))}))

(defn given-of [a d]
  (let [{:keys [base time]} (:stamp a)]
    {:signed-in {:who (a-party (:who a)) :verifier (uuid-of "way" (+ d (or (:way a) 0))) :at (+ d (or (:at a) 0))}
     :door-time (+ (* 7 d) (or time 0))
     :base-point (constantly (+ d (or base 0)))}))

(def ^:private sender-rule
  ;; at c65e9157 (A2) the rule is gone: `stray-reason` itself refuses a thing
  ;; whose sign-in names another than its `:who` (`:sender-not-who-signed-in`)
  (or (some-> (ns-resolve 'softland.store.door.declaration 'rule-checks) deref :signed-in-is-the-sender)
      (constantly true)))

(defn not-built [a]
  (cond (:cause a) :cause
        (not= :picked (first (:id a))) :caused-id
        (nil? (a-party (:who a))) :reaction-sender
        (nil? (a-party (second (:id a)))) :reaction-id))

(defn id-ok-machine
  "`Act.idOk` of an act with no cause and a picked id: its sender's half is
  who sent it."
  [a]
  (= (second (:id a)) (:who a)))

(defn step
  "One act through A's door and the harness's record. Gives [record' entry]."
  [record a lans]
  (if-let [nb (not-built a)]
    [record {:not-built nb}]
    (let [thing (thing-of a)
          p (additions/prepared thing (given-of a 0))
          p2 (additions/prepared (assoc thing :signature {:scheme :ed25519 :public (str "k" (:key a))}) (given-of a 1))]
      (if (or (:could-not p) (:could-not p2))
        [record {:diff [:door-word (pr-str (or (:could-not p) (:could-not p2)))]}]
        (let [arrived (:thing p)
              id-ok (and (nil? (declaration/stray-reason arrived)) (boolean (sender-rule arrived)))
              ds [(digest/hex-of thing) (:digest p) (digest/hex-of arrived) (:digest p2) (digest/hex-of (:thing p2))]
              held (get record (:act-id p))
              ans (cond (not id-ok) "judged.refused.code"
                        held (if (= (:digest p) (:digest held)) (str "again." (:verdict held)) "used")
                        :else "judged")
              same? (if (= "judged" ans) (str/starts-with? (str lans) "judged.") (= ans lans))
              record' (if (and id-ok (nil? held) (str/starts-with? (str lans) "judged."))
                        (assoc record (:act-id p) {:digest (:digest p) :verdict (subs lans 7)})
                        record)]
          [record'
           (cond
             (not= id-ok (id-ok-machine a)) {:diff [:id-check (str "A " id-ok ", Act.idOk " (id-ok-machine a))]}
             (not (apply = ds)) {:diff [:digest-with-stamps (str (count (distinct ds)) " digests")]}
             (not same?) {:diff [:answer (str "machine " lans ", A " ans)]}
             :else {:same true :foreign (not id-ok) :resend (some? held)})])))))

(defn run-case [c lean]
  (loop [record {} [a & more] (sort-by :n (:acts c)) out []]
    (if (nil? a)
      out
      (let [[_ lans] (re-matches #"(\S+) \| (.*)" (get lean (str "run." (:n a)) "? | ?"))
            [record' e] (step record a lans)]
        (recur record' more (conj out (assoc e :n (:n a) :lean lans)))))))

(defn -main [cases-file]
  (let [src (str (io/resource "softland/store/door/ids.clj"))]
    (when-not (str/includes? src "/proofs/compare/out/builds/A/")
      (println (str "A's copies are not first on the classpath: " src))
      (System/exit 2))
    (let [cases (t/parse-cases (slurp cases-file))
          lean (into {} (mapcat (fn [b] (machine/ask b)) (partition-all 500 cases)))
          rows (for [c cases :let [es (run-case c (get lean (:name c)))]] [c es])
          es (mapcat second rows)
          group #(if (str/starts-with? (:name %) "gen-") "generated, with a resend, another thing or a foreign id drawn in" "sentence 8's that hold a resend or a foreign id")
          firsts (for [[c es] rows :let [d (first (filter :diff es))] :when d] [c d])]
      (doseq [[g rs] (sort-by key (group-by (comp group first) rows))
              :let [es (mapcat second rs)]]
        (println (str "  " g ": " (count rs) " histories, " (count es) " acts; "
                      (count (filter :same es)) " the same on all three, of them "
                      (count (filter :resend es)) " under a held id and "
                      (count (filter :foreign es)) " under an id not the sender's; differ: "
                      (count (filter :diff es)) "; not built in A: " (pr-str (frequencies (keep :not-built es))))))
      (doseq [[k fs] (sort-by (comp - count val) (group-by (comp first :diff second) firsts))
              :let [[c d] (first (sort-by (comp count :acts first) fs))]]
        (println (str "    " (count fs) " histories first differ by " (name k) "; the smallest, " (:name c)
                      " (" (count (:acts c)) " acts), act " (:n d) ": " (second (:diff d))))
        (doseq [l (t/case-lines (assoc c :questions [["run" "run"]]))] (println (str "      " l))))
      (println (if (empty? firsts) "A-PASSED" "A-FAILED"))
      (shutdown-agents)
      (System/exit (if (empty? firsts) 0 1)))))

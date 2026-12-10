(ns softland.compare.fixture
  "The store's own fixture of kept acts (`test-store/softland/store/run_again_fixture/acts.edn`)
  given to both sides. Each thing goes to the gate of the depot that it was
  appended to, in each partition's order, as it was appended; the same
  things, put in M0's words, go to M0 from an empty store. A thing that M0
  has no words for is decided by the gate alone, and counted with its
  reason.

  M0's words for the fixture's ids and values are made here: each person,
  agent, run, keyword and UUID gets a bare name in the order it is met, and
  each value under a plain key, a builds-on key or a marked-keys key a token
  of its one text."
  (:require [clojure.edn :as edn]
            [clojure.java.io :as io]
            [clojure.string :as str]
            [softland.compare.text :as t]
            [softland.store.act :as act]
            [softland.store.door.declaration :as declaration]
            [softland.store.door.digest :as digest]
            [softland.store.door.text :as text]
            [softland.store.gate.first-act :as first-act]
            [softland.store.record.in-memory :as im]))

(def fixture-file "test-store/softland/store/run_again_fixture/acts.edn")
(def history-file "proofs/compare/out/fixture-history.txt")

(def ^:private m0-parts #{:act-id :door-time :version :who :lane :permission :facts :based-on})

;; ------------------------------------------------------------- names

(defn- intern! [st kind x]
  (or (get-in @st [:names x])
      (let [n (get-in (swap! st update-in [:counters kind] (fnil inc 0)) [:counters kind])
            token (case kind
                    (:person :agent :run) (str (name kind) "." n)
                    :name (str "n" n)
                    :uuid (str "u" n))]
        (swap! st assoc-in [:names x] token)
        token)))

(defn- id-token
  "The token of an id, made on first meeting; nil for no id."
  [st x]
  (cond
    (contains? #{:system :base :anyone :anyone-signed-in} x) (name x)
    (uuid? x) (intern! st :uuid x)
    (act/id-keyword? x) (if-let [kind (#{:person :agent :run} (act/party-kind x))]
                          (intern! st kind x)
                          (intern! st :name x))
    :else nil))

(defn- value-token! [st kind v prefix]
  (let [txt (text/text (act/normal-value v))]
    (or (get-in @st [:values kind txt])
        (let [n (get-in (swap! st update-in [:counters kind] (fnil inc 0)) [:counters kind])
              token (str prefix n)]
          (swap! st assoc-in [:values kind txt] token)
          token))))

(defn- act-token! [st u]
  (or (get-in @st [:acts u])
      (let [n (get-in (swap! st update-in [:counters :act] (fnil inc 0)) [:counters :act])]
        (swap! st assoc-in [:acts u] n)
        n)))

;; --------------------------------------------------------- translation

(defn- outside [why] (throw (ex-info why {::outside why})))

(defn- token-or-outside [st x what]
  (or (id-token st x) (outside (str what " is no id"))))

(declare body-of)

(defn- covers-token [st [kind x :as covers]]
  (case kind
    :default-group (str "dg:" (token-or-outside st x "a lane that a permission covers"))
    :exact-act (let [k (get-in @st [:hexes x])]
                 (cond
                   (number? k) (str "exact:#" k)
                   (string? k) (str "exact:" k)
                   :else (if-let [target (get-in @st [:by-hex x])]
                           (let [k (inc (count (:yeses @st)))]
                             (swap! st assoc-in [:hexes x] k)
                             (swap! st update :yeses conj [k (body-of st (dissoc target :permission))])
                             (str "exact:#" k))
                           (let [h (str "h" (inc (count (filter string? (vals (:hexes @st))))))]
                             (swap! st assoc-in [:hexes x] h)
                             (str "exact:" h)))))
    (outside "covers of no kind")))

(defn- perm-token [st v]
  (str "P(h=" (token-or-outside st (:holder v) "a holder")
       ",a=" (t/allows-text (:allows v))
       ",c=" (covers-token st (:covers v))
       ",by=" (token-or-outside st (:given-by v) "a giver")
       (when-let [u (:under v)] (str ",under=" (token-or-outside st u "under")))
       (when-let [l (:lent-from v)] (str ",lent=" (token-or-outside st l "lent-from")))
       ")"))

(defn- value-token [st k v]
  (let [plain (fn [] (if (act/value? v) (value-token! st :plain v "v") (outside "a value that is no value")))]
    (case k
      :softland.store/permission (if-let [p (declaration/permission-value v)] (perm-token st p) (plain))
      (:softland.store/depot :softland.store/who-may-read-acts)
      (if (#{:streaming :microbatch :members :everyone} v) (name v) (plain))
      :softland.store/limits (if-let [l (declaration/limits-value v)]
                               (cond (empty? l) "L{}"
                                     (= [:facts] (keys l)) (str "L{facts=" (:facts l) "}")
                                     :else (outside "limits that name a number other than :facts"))
                               (plain))
      :softland.store/builds-on (if (and (vector? v) (every? declaration/usable-id? v))
                                  (value-token! st :lanes v "lanes:") (plain))
      :softland.store/marked-keys (if (and (set? v) (every? declaration/usable-id? v))
                                    (value-token! st :keys v "keys:") (plain))
      (if (and (keyword? k) (= declaration/store-namespace (namespace k)))
        (outside "a key of the store's namespace that is no store key")
        (plain)))))

(defn- fact-token [st f]
  (when-not (map? f) (outside "a fact that is no map"))
  (str (token-or-outside st (:e f) "an entity") " "
       (or (t/store-key-text (:k f)) (token-or-outside st (:k f) "a key")) " "
       (if (some? (:v f)) (value-token st (:k f) (:v f)) "-")))

(defn- body-of [st thing]
  (when (empty? (:facts thing)) nil)
  (str (token-or-outside st (:who thing) "the who") " "
       (token-or-outside st (:lane thing) "the lane") " "
       (if-let [p (:permission thing)] (if (uuid? p) (id-token st p) (outside "a permission that is no UUID")) "-")
       (apply str (map #(str " | " (fact-token st %)) (:facts thing)))))

(defn- translate
  "[:act token-line notes] or [:outside why] or [:stray word]."
  [st gate thing]
  (cond
    (not (and (map? thing) (not (record? thing)))) [:outside "a thing that is no map"]
    (declaration/stray-reason thing) [:stray (declaration/stray-reason thing)]
    (not (every? m0-parts (keys thing)))
    [:outside (str "a part that M0 has no form for: " (str/join " " (remove m0-parts (keys thing))))]
    (not (int? (:door-time thing))) [:outside "no door time"]
    (not= 1 (:version thing)) [:outside "another version"]
    (not= gate (first-act/depot-at-making (:lane thing))) [:outside "appended to the depot of the other gate"]
    (not (sequential? (:facts thing))) [:outside "facts that are no list"]
    :else
    (try
      (let [body (body-of st thing)
            n (act-token! st (second (:act-id thing)))
            notes (cond-> []
                    (seq (:based-on thing)) (conj "based-on left out")
                    (some :replaces (:facts thing)) (conj ":replaces left out"))]
        [:act (str "x" n " " body) notes])
      (catch clojure.lang.ExceptionInfo e
        (if-let [why (::outside (ex-data e))] [:outside why] (throw e))))))

;; ----------------------------------------------------------------- run

(defn run
  [{:keys [m0 verdict-text store-head]}]
  (store-head)
  (let [fx (edn/read-string (slurp fixture-file))
        things (vec (for [[gate parts] (:depots fx)
                          part parts
                          thing part]
                      [gate thing]))
        st (atom {:names {} :values {} :acts {} :hexes {} :yeses [] :counters {}
                  :by-hex (into {} (keep (fn [[_ thing]]
                                           (when-let [h (and (map? thing) (digest/hex-of-the-act thing))]
                                             [h thing])))
                                things)})
        translated (mapv (fn [[gate thing]] (translate st gate thing)) things)
        acts (keep (fn [[kind line]] (when (= :act kind) line)) translated)]
    (io/make-parents (io/file history-file))
    (spit history-file
          (str "# The store's fixture of kept acts, in M0's words (softland.compare.fixture).\n"
               "start empty\n"
               (apply str (for [[k body] (:yeses @st)] (str "yes " k " " body "\n")))
               (apply str (for [a acts] (str a "\n")))))
    (let [lean (reduce (fn [m line]
                         (let [[kind i rest] (str/split line #" " 3)]
                           (case kind
                             "verdict" (assoc-in m [:verdict (parse-long i)] rest)
                             "diff" (assoc-in m [:diff (parse-long i)] (or rest ""))
                             m)))
                       {} (m0 "replay" history-file))
          hexes (into {} (map (fn [[h k]] [h k])) (:hexes @st))
          names (into {} (map (fn [[x tok]] [x tok])) (:names @st))
          act-n (fn [u] (get-in @st [:acts u] (str "?" u)))
          lines (fn [records] (binding [t/*names* names t/*values* (:values @st)]
                                (sort (mapcat #(t/record-lines % hexes act-n) (vals records)))))
          result
          (reduce
           (fn [{:keys [records i] :as acc} [[gate thing] [kind what notes]]]
             (let [before (when (= :act kind) (lines records))
                   {:keys [record outcome]} (im/decide (get records gate) gate thing)
                   records (assoc records gate record)
                   gate-v (verdict-text outcome)]
               (case kind
                 :stray (update acc :strays inc)
                 :outside (cond-> (-> acc (assoc :records records)
                                      (update-in [:outside what] (fnil conj []) gate-v))
                            (= "accepted" gate-v) (update :tainted conj (:lane thing)))
                 :act (let [i (inc i)
                            m0-v (get-in lean [:verdict i])
                            diff (t/join-lines (t/diff-lines before (lines records)))
                            m0-diff (get-in lean [:diff i])
                            same (and (= gate-v m0-v) (= diff m0-diff))]
                        (cond-> (assoc acc :records records :i i)
                          true (update :compared inc)
                          same (update :same inc)
                          (seq notes) (update :noted conj [i what notes gate-v m0-v])
                          (not same) (update :different conj {:i i :act what :notes notes :gate gate-v :m0 m0-v
                                                             :rows-gate diff :rows-m0 m0-diff
                                                             :tainted (contains? (:tainted acc) (:lane thing))}))))))
           {:records {:streaming im/empty-record :microbatch im/empty-record} :i 0
            :strays 0 :compared 0 :same 0 :outside {} :different [] :noted [] :tainted #{}}
           (map vector things translated))]
      (println (str "the store's fixture: " (count things) " things; " (:strays result) " strays, which get no answer; "
                    (reduce + (map count (vals (:outside result)))) " outside M0, decided by the gate alone; "
                    (:compared result) " on both sides, " (:same result) " the same, "
                    (count (:different result)) " different. M0's history: " history-file))
      (println "outside M0, with what the gate said of each:")
      (doseq [[why vs] (sort-by key (:outside result))]
        (println (str "  " (count vs) "  " why ": " (str/join ", " (map (fn [[v n]] (str v " " n)) (frequencies vs))))))
      (println "on both sides, with a part left out of M0's words:")
      (doseq [[i what notes gate-v m0-v] (:noted result)]
        (println (str "  " i "  " (str/join "; " notes) ": gate " gate-v ", M0 " m0-v)))
      (let [inside (remove #(or (seq (:notes %)) (:tainted %)) (:different result))]
        (println (str (count (:different result)) " different: " (count (filter #(seq (:notes %)) (:different result)))
                      " with a part left out of M0's words, "
                      (count (filter #(and (empty? (:notes %)) (:tainted %)) (:different result)))
                      " in a lane where the gate took an act that M0 has no words for, "
                      (count inside) " inside M0's cover")))
      (doseq [d (:different result)]
        (println (str "DIFFERENT " (:i d) (when (:tainted d) " (in a lane where the gate took an act outside M0)") ": " (:act d) (when (seq (:notes d)) (str " (" (str/join "; " (:notes d)) ")"))))
        (println (str "  gate: " (:gate d) "   M0: " (:m0 d)))
        (when (not= (:rows-gate d) (:rows-m0 d))
          (println (str "  rows, gate: " (:rows-gate d)))
          (println (str "  rows, M0:   " (:rows-m0 d)))))
      (empty? (remove #(or (seq (:notes %)) (:tainted %)) (:different result))))))

(ns softland.compare.main
  "The harness: the same rows and acts through the store's gate and through
  M0, compared verdict for verdict, refusal word for refusal word, and row
  for row.

  The gate is driven with no cluster, through
  `softland.store.record.in-memory/decide`: the gate's own walk
  (`softland.store.gate.walk`) and checks (`softland.store.gate.decision`)
  against a map that holds the tables of one gate. A lane's acts go to the
  gate of the depot that the lane starts with, as the door sends them. No
  private function of the store is called.

  Run from the repository's root, after `lake build` in `proofs/`:

    clojure -Sdeps '{:aliases {:cmp {:extra-paths [\"proofs/compare/src\"]}}}' -M:store:cmp \\
      -m softland.compare.main replay proofs/compare/histories/h1-system-left-owner.txt
    ... -m softland.compare.main sweep full 1
    ... -m softland.compare.main fixture

  `proofs/compare/run` says the same in one word."
  (:require [clojure.edn :as edn]
            [clojure.java.io :as io]
            [clojure.java.shell :as sh]
            [clojure.string :as str]
            [softland.compare.fixture :as fixture]
            [softland.compare.text :as t]
            [softland.store.gate.first-act :as first-act]
            [softland.store.record.in-memory :as im])
  (:import [java.util UUID]))

(def m0-bin "proofs/.lake/build/bin/m0")

(defn store-head
  "The commit of the store's source, and whether it is clean. Printed first
  by every run: other sessions work in this tree."
  []
  (let [commit (str/trim (:out (sh/sh "git" "log" "-1" "--format=%h" "--" "src-store")))
        dirty (str/trim (:out (sh/sh "git" "status" "--short" "src-store")))]
    (println (str "src-store at " commit ", "
                  (if (str/blank? dirty) "clean" (str "NOT CLEAN:\n" dirty))))
    {:commit commit :clean (str/blank? dirty)}))

(defn m0
  "Runs the Lean program with its arguments; its output as lines."
  [& args]
  (when-not (.exists (io/file m0-bin))
    (throw (ex-info (str m0-bin " is not built: run `lake build` in proofs/") {})))
  (let [{:keys [exit out err]} (apply sh/sh m0-bin args)]
    (when-not (zero? exit) (throw (ex-info (str "m0 " (str/join " " args) " failed: " err) {})))
    (str/split-lines out)))

;; -------------------------------------------------------------- the gate

(def empty-records {:streaming im/empty-record :microbatch im/empty-record})

(defn gate-of [lane] (first-act/depot-at-making lane))

(defn decide
  "The gate's decision of a thing: [records-after outcome]."
  [records thing]
  (let [gate (gate-of (:lane thing))
        {:keys [record outcome]} (im/decide (get records gate) gate thing)]
    [(assoc records gate record) outcome]))

(defn verdict-text [outcome]
  (cond
    (:repeat outcome) "repeat"
    (:stray outcome) (str "stray:" (name (:stray outcome)))
    (= :accepted (:verdict outcome)) "accepted"
    :else (name (:verdict outcome))))

(defn act-n [^UUID u]
  (let [s (str u)]
    (if (str/starts-with? s "00000000-0000-4000-9000-")
      (Long/parseLong (subs s 24) 16)
      (str "?" s))))

(defn lines-of [records hexes answers?]
  (sort (mapcat #(t/record-lines % hexes (when answers? act-n)) (vals records))))

(defn birth
  "The records after the acts of `setup!`, as M0 gives them
  (`m0 birth`), decided by the gate. Each must be taken."
  []
  (let [acts (for [l (m0 "birth") :when (str/starts-with? l "birth-act ")]
               (t/parse-act {} (subs l 10)))]
    (reduce (fn [records [n act]]
              (let [[records outcome] (decide records (t/thing act (t/act-uuid-of n)))]
                (when-not (= :accepted (:verdict outcome))
                  (throw (ex-info "the gate refuses an act of birth" {:act act :outcome outcome})))
                records))
            empty-records acts)))

;; ------------------------------------------------------------- replay

(defn read-history
  "A history file: `#` comments, `start birth|empty`, `yes <k> <body>`, and
  acts, `x<n> <body>`."
  [file]
  (reduce (fn [h line]
            (let [line (str/trim line)]
              (cond
                (or (str/blank? line) (str/starts-with? line "#")) h
                (str/starts-with? line "start ") (assoc h :start (str/trim (subs line 6)))
                (str/starts-with? line "yes ")
                (let [[_ k body] (re-matches #"yes (\d+) (.*)" line)
                      hex (t/yes-hex (t/parse-body (:yeses h) body))]
                  (-> h (assoc-in [:yeses (Long/parseLong k)] hex)
                      (assoc-in [:hexes hex] (Long/parseLong k))))
                :else (update h :acts conj (t/parse-act (:yeses h) line)))))
          {:start "birth" :yeses {} :hexes {} :acts []}
          (str/split-lines (slurp file))))

(defn- lean-replay [file]
  (reduce (fn [m line]
            (let [[kind i rest] (str/split line #" " 3)]
              (case kind
                "verdict" (assoc-in m [:verdict (parse-long i)] rest)
                "diff" (assoc-in m [:diff (parse-long i)] (or rest ""))
                "act" (assoc-in m [:act (parse-long i)] rest)
                "state" (assoc-in m [:state (parse-long i)] (or rest ""))
                m)))
          {} (m0 "replay" file)))

(defn replay
  "A history from birth (or from nothing), on both sides, verdict by verdict."
  [file]
  (store-head)
  (let [{:keys [start hexes acts]} (read-history file)
        lean (lean-replay file)
        records0 (if (= "empty" start) empty-records (birth))
        _ (println (str "history " file ", from " start ", " (count acts) " acts"))
        start-lines (t/join-lines (lines-of records0 hexes true))
        _ (when (not= start-lines (get-in lean [:state 0]))
            (println "  the states at the start differ:\n  gate:" start-lines "\n  M0:  " (get-in lean [:state 0])))
        result
        (reduce (fn [{:keys [records same] :as acc} [i [n act]]]
                  (let [before (lines-of records hexes true)
                        [records outcome] (decide records (t/thing act (t/act-uuid-of n)))
                        gate-v (verdict-text outcome)
                        m0-v (get-in lean [:verdict i])
                        diff (t/join-lines (t/diff-lines before (lines-of records hexes true)))
                        m0-diff (get-in lean [:diff i])
                        ok (and (= gate-v m0-v) (= diff m0-diff))]
                    (println (format "%3d  %s" i (get-in lean [:act i])))
                    (println (format "     gate: %-40s M0: %-40s %s" gate-v m0-v (if ok "same" "DIFFERENT")))
                    (if (= diff m0-diff)
                      (when (seq diff) (doseq [l (str/split diff #" ; ")] (println "       " l)))
                      (do (println "     rows after, gate:") (doseq [l (str/split diff #" ; ")] (println "       " l))
                          (println "     rows after, M0:") (doseq [l (str/split m0-diff #" ; ")] (println "       " l))))
                    (assoc acc :records records :same (and same ok))))
                {:records records0 :same true}
                (map-indexed (fn [i a] [(inc i) a]) acts))]
    (println (if (:same result)
               "every verdict and every row is the same on both sides"
               "the two sides DIFFER: see above"))
    (:same result)))

;; --------------------------------------------------------------- sweep

(defn- read-sweep-head
  "The lines before the first state: words, yeses, birth, the fixed acts."
  [lines]
  (loop [[line & more :as all] lines
         head {:words [] :yeses {} :hexes {} :fixed [] :birth [] :pre []}]
    (let [[kind rest] (str/split line #" " 2)]
      (case kind
        "world" (recur more (assoc head :world rest))
        "words" (recur more (assoc head :words (str/split rest #" ")))
        "yes" (let [[k body] (str/split rest #" " 2)
                    hex (t/yes-hex (t/parse-body (:yeses head) body))]
                (recur more (-> head (assoc-in [:yeses (parse-long k)] hex)
                                (assoc-in [:hexes hex] (parse-long k)))))
        "birth" (recur more (update head :birth conj (t/parse-act (:yeses head) rest)))
        "pre" (recur more (update head :pre conj (t/parse-act (:yeses head) rest)))
        "seeing" (let [[ls as] (str/split rest #" \| ")]
                   (recur more (assoc head
                                      :see-lanes (mapv t/parse-id (str/split ls #" "))
                                      :see-askers (mapv #(when-not (= "-" %) (t/parse-id %)) (str/split as #" ")))))
        "act" (let [[_ body] (str/split rest #" " 2)]
                (recur more (update head :fixed conj (t/parse-body (:yeses head) body))))
        [head all]))))

(defn- state-blocks
  "The states of the sweep, each with its lines, lazily."
  [lines]
  (when-let [[line & more] (seq lines)]
    (if (str/starts-with? line "state ")
      (let [[block rest] (split-with #(not (or (str/starts-with? % "state ") (str/starts-with? % "end "))) more)]
        (lazy-seq (cons (cons line block) (state-blocks rest))))
      (when (str/starts-with? line "end ") nil))))

(defn- parse-block [yeses [head & lines]]
  (let [[_ n parent d how] (re-matches #"state (\d+) (-?\d+) (\d+) (.*)" head)]
    (reduce (fn [b line]
              (let [[kind n2 rest] (str/split line #" " 3)]
                (case kind
                  "rows" (assoc b :rows (or rest ""))
                  "c" (let [[_ body] (str/split rest #" " 2)] (update b :changes conj (t/parse-body yeses body)))
                  "v" (assoc b :codes (str/split rest #","))
                  "see" (assoc b :sees (str/split rest #","))
                  "d" (let [[i diff] (str/split rest #" " 2)] (assoc-in b [:diffs (parse-long i)] (or diff "")))
                  b)))
            {:n (parse-long n) :parent (parse-long parent) :depth (parse-long d)
             :how (when-not (= "-" how) (t/parse-body yeses how)) :changes [] :diffs {}}
            lines)))

(def ^:private kept-tables #{:fact :holder-permission :owner})

(defn- check-state
  "Every act of the world against one state: the differences."
  [{:keys [words fixed hexes see-lanes see-askers]} records before {:keys [n changes codes diffs sees]}]
  (let [acts (vec (concat fixed changes))
        see-words ["yes" "may-not-see" "not-made" "too-many-permissions"]
        seeing (for [[j [lane asker]] (map-indexed vector (for [l see-lanes a see-askers] [l a]))
                     :let [gate-s (name (im/may-see (get records (gate-of lane)) lane asker))
                           m0-s (nth see-words (parse-long (nth sees j)))]
                     :when (not= gate-s m0-s)]
                 {:state n :i (str "see " (t/id-text lane) " by " (or (some-> asker t/id-text) "one not signed in"))
                  :act {:who asker :lane lane :facts []} :gate (str "sees: " gate-s) :m0 (str "sees: " m0-s)})]
    (when-not (= (count acts) (count codes))
      (throw (ex-info "the counts of acts and verdicts differ" {:state n})))
    (into
     (into []
          (keep (fn [i]
                  (let [act (nth acts i)
                        [after outcome] (decide records (t/thing act (UUID/randomUUID)))
                        gate-v (verdict-text outcome)
                        m0-v (nth words (parse-long (nth codes i)))]
                    (cond
                      (not= gate-v m0-v)
                      {:state n :i i :act act :gate gate-v :m0 m0-v}

                      (= "accepted" gate-v)
                      (let [diff (t/join-lines (t/diff-lines before (lines-of after hexes false)))]
                        (when-not (= diff (get diffs i))
                          {:state n :i i :act act :gate gate-v :m0 m0-v :rows-gate diff :rows-m0 (get diffs i)}))

                      (some #(kept-tables (first %)) (:writes outcome))
                      {:state n :i i :act act :gate (str gate-v ", with rows written") :m0 m0-v}))))
          (range (count acts)))
     seeing)))

(defn- body-text [hexes act]
  (str (t/id-text (:who act)) " " (t/id-text (:lane act)) " " (or (some-> (:permission act) t/id-text) "-")
       (apply str (for [f (:facts act)]
                    (str " | " (t/id-text (:e f)) " " (t/key-text (:k f)) " "
                         (if (contains? f :v) (or (t/val-text hexes (:k f) (:v f)) (pr-str (:v f))) "-"))))))

(defn sweep
  "Every state that M0 reaches from birth within the depth, by every act of
  the world, and every act of the world against each: both sides judge each
  pair. The states are rebuilt on the gate by the same acts, and their rows
  held to M0's."
  [world depth & [start]]
  (let [head-info (store-head)
        tag (str world "-" depth (when start (str "-from-" (str/replace (.getName (io/file start)) #"\.txt$" ""))))
        out (str "proofs/compare/out/sweep-" tag ".txt")
        report (str "proofs/compare/out/sweep-" tag ".report.txt")
        t0 (System/currentTimeMillis)]
    (io/make-parents (io/file out))
    (println (str/join "\n" (apply m0 "sweep" world (str depth) out (when start [start]))))
    (with-open [r (io/reader out)]
      (let [[head more] (read-sweep-head (line-seq r))
            birth-records (reduce (fn [records [n act]]
                                    (first (decide records (t/thing act (t/act-uuid-of n)))))
                                  empty-records (concat (:birth head) (:pre head)))
            records (atom {})
            state-diffs (atom [])
            counts (atom {:states 0 :pairs 0 :differences 0 :by-kind {}})
            examples (atom {})]
        (doseq [batch (partition-all 96 (state-blocks more))]
          (let [blocks (mapv #(parse-block (:yeses head) %) batch)
                prepared
                (vec (for [{:keys [n parent how rows] :as b} blocks]
                       (let [recs (if (neg? parent)
                                    birth-records
                                    (let [[recs outcome] (decide (get @records parent) (t/thing how (UUID/randomUUID)))]
                                      (when-not (= :accepted (:verdict outcome))
                                        (swap! state-diffs conj {:state n :why (str "the gate gives " (verdict-text outcome) " for the act that reaches it")}))
                                      recs))
                             before (lines-of recs (:hexes head) false)]
                         (when-not (= (t/join-lines before) rows)
                           (swap! state-diffs conj {:state n :why "the rows differ" :gate (t/join-lines before) :m0 rows}))
                         (swap! records assoc n recs)
                         [recs before b])))
                found (apply concat (pmap (fn [[recs before b]] (check-state head recs before b)) prepared))]
            (swap! counts update :states + (count blocks))
            (swap! counts update :pairs + (reduce + (map #(count (:codes %)) blocks)))
            (doseq [d found]
              (let [kind [(:gate d) (:m0 d) (boolean (:rows-gate d))]]
                (swap! counts update :differences inc)
                (swap! counts update-in [:by-kind kind] (fnil inc 0))
                (when (< (count (get @examples kind)) 5)
                  (swap! examples update kind (fnil conj []) d))))))
        (let [{:keys [states pairs differences by-kind]} @counts
              secs (/ (- (System/currentTimeMillis) t0) 1000.0)]
          (with-open [w (io/writer report)]
            (binding [*out* w]
              (println (str "src-store at " (:commit head-info) (if (:clean head-info) ", clean" ", NOT CLEAN")))
              (println (str "world " world ", depth " depth ": " states " states, " pairs " pairs, "
                            differences " differences, " (count @state-diffs) " states that differ"))
              (doseq [d @state-diffs] (prn d))
              (doseq [[kind n] (sort-by (comp - val) by-kind)]
                (println (str "\n" n " pairs: gate " (nth kind 0) ", M0 " (nth kind 1) (when (nth kind 2) ", rows after differ")))
                (doseq [d (get @examples kind)]
                  (println (str "  state " (:state d) ": " (body-text (:hexes head) (:act d))))
                  (when (:rows-gate d)
                    (println (str "    rows, gate: " (:rows-gate d)))
                    (println (str "    rows, M0:   " (:rows-m0 d))))))))
          (println (str "gate and M0, world " world ", depth " depth ": " states " states, " pairs " pairs, "
                        differences " differences, " (count @state-diffs) " states that differ, "
                        (format "%.1f" secs) " s; report in " report))
          (zero? (+ differences (count @state-diffs))))))))

;; ---------------------------------------------------------------- main

(defn -main [& args]
  (let [ok (case (first args)
             "replay" (every? true? (mapv replay (rest args)))
             "sweep" (sweep (second args) (parse-long (nth args 2)) (nth args 3 nil))
             "fixture" (fixture/run {:m0 m0 :decide decide :empty-records empty-records
                                     :verdict-text verdict-text :lines-of lines-of :store-head store-head
                                     :act-n act-n})
             (do (println "replay FILE... | sweep full|small DEPTH [START-HISTORY] | fixture") false))]
    (shutdown-agents)
    (System/exit (if ok 0 1))))

(ns softland.compare.conform.a
  "Sentence 11: brief A's build, the act door (`path2/act-door`, `builds.edn`
  `:A`), held to the machine on law 54's three things: the id's check, what
  was sent, a resend (`softland.compare.conform.a-door` says how).

  This namespace runs in the harness's process. It picks the histories and
  writes them to `proofs/compare/out/A/cases.txt`; A's side runs in a process
  of its own, because A's `act.clj` and `door/declaration.clj` are the new
  form and builds B to F load today's.

  - Sentence 8's histories (`machine pairs`) that hold a resend (two acts
    under one id) or an act under an id whose sender's half is not who sent.
  - Sentence 9's generated histories (`l2/generated-cases`, the same seed),
    each named `gen-<name>`, three in four with one act drawn in at its end
    from a stream of their own (`rng (11000 + seed)`): an earlier act of the
    history sent again at a later time with another key, way and sign-in
    time (`resend`); another thing under its id (`other`: one more id it
    stands on); or the act sent by another party under its id (`foreign`).

  Alone, with the conform classpath:

    proofs/compare/run copy, then the conform command of `run` with
    `-m softland.compare.conform.a [SEED]`."
  (:require [clojure.java.io :as io]
            [clojure.java.shell :as sh]
            [clojure.string :as str]
            [softland.compare.conform.gen :as g]
            [softland.compare.conform.text :as t]))

(def cases-file "proofs/compare/out/A/cases.txt")

(defn- resends-or-foreign? [c]
  (let [as (:acts c)]
    (or (some #(and (= :picked (first (:id %))) (not= (second (:id %)) (:who %))) as)
        (some #(< 1 (val %)) (frequencies (map :id as))))))

(defn- others [c a]
  (remove #{(:who a)} (distinct (concat (map :who (:acts c)) (map t/person [1 2 3 4])))))

(defn draw
  "One generated history with one act drawn in at its end, or as it is."
  [^java.util.Random r c]
  (let [own (filterv #(and (nil? (:cause %)) (= :picked (first (:id %))) (= (second (:id %)) (:who %))) (:acts c))
        k (g/pick r [:none :resend :other :foreign])]
    (if (or (empty? own) (= :none k))
      c
      (let [a (g/pick r own)
            lst (last (sort-by :n (:acts c)))
            b (assoc a :n (inc (:n lst)) :stamp (update (or (:stamp lst) t/stamp0) :time inc))
            b (case k
                :resend (assoc b :key (inc (or (some-> (:key a) (#(when (number? %) %))) 0))
                               :way (inc (or (:way a) 0)) :at (inc (or (:at a) 0)))
                :other (update b :stands (fnil conj []) 99999)
                :foreign (assoc b :who (g/pick r (others c a))))]
        (assoc c :acts (conj (:acts c) b) :drawn k)))))

(defn cases [seed]
  (let [pairs-cases (requiring-resolve 'softland.compare.conform.l2/pairs-cases)
        generated-cases (requiring-resolve 'softland.compare.conform.l2/generated-cases)
        r (g/rng (+ 11000 seed))
        p8 (filterv resends-or-foreign? (pairs-cases))
        gen (mapv #(update (draw r %) :name (fn [s] (str "gen-" s))) (generated-cases seed 10000))]
    {:pairs p8 :generated gen}))

(defn run-a
  "Writes the cases and runs A's side. Gives [passed? output]."
  [seed]
  (let [{:keys [pairs generated]} (cases seed)
        all (concat pairs generated)]
    (io/make-parents cases-file)
    (spit cases-file (t/cases-text (map #(assoc % :questions [["run" "run"]]) all)))
    (println (str "  " (count pairs) " of sentence 8's histories hold a resend or a foreign id; "
                  (count generated) " generated histories from seed " seed ", drawn in: "
                  (pr-str (frequencies (keep :drawn generated)))))
    (let [{:keys [exit out err]}
          (sh/sh "clojure" "-Sdeps"
                 "{:aliases {:a {:replace-paths [\"proofs/compare/out/builds/A/src-store\" \"proofs/compare/src\"]}}}"
                 "-M:a" "-m" "softland.compare.conform.a-door" cases-file)]
      (print out)
      (when (seq err) (println (str "  stderr: " (str/trim err))))
      [(zero? exit) out])))

(def text
  "Brief A's act door and the Lean agree on law 54: the id's check (the sender's half of an act's id is who sent it), the digest of what was sent (the door's stamps and her signature left out), and a resend (the same act under a held id answered again, another thing under it used), on sentence 8's histories that hold a resend or a foreign id and on the generated histories.")

(defn -main [& [seed]]
  (let [seed (or (some-> seed parse-long) 20261215)
        [ok _] (run-a seed)]
    (println (str (if ok "PASSED " "FAILED ") "11. " text))
    (shutdown-agents)
    (System/exit (if ok 0 1))))

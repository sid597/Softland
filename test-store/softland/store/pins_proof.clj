(ns softland.store.pins-proof
  "The pin of each shipped rules edition (law 6; `R4/H-design.md`, section
  3.4, 5). Pure code.

  Beside this file, `editions/edition_<n>.edn` keeps acts as the door
  appends them, those of a base and those of lanes, and the digest of every
  answer and every table that the pure step makes of them by edition n. A
  digest that moves says that the edition judges one of those acts
  otherwise, or keeps it otherwise.

  Until acts are kept for good a fixture is written again when a rule is
  changed on purpose. After that never, for an edition that judged one: the
  changed rule is a new edition with a fixture of its own.

    clojure -M:store -m softland.store.pins-proof            the pins
    clojure -M:store -m softland.store.pins-proof write N    edition N's again"
  (:require [clojure.edn :as edn]
            [clojure.java.io :as io]
            [clojure.string :as str]
            [softland.store.door.text :as text]
            [softland.store.gate.join :as join]
            [softland.store.gate.rules :as rules]
            [softland.store.gate.seam :as seam]
            [softland.store.hand :as hand]
            [softland.store.record.in-memory :as mem])
  (:import [java.security MessageDigest]))

(defn- file-of [n] (io/file "test-store/softland/store/editions" (str "edition_" n ".edn")))

(defn- run-through
  "The record and the answers that a gate makes of things, in their order."
  [record gate things]
  (reduce (fn [[record answers] thing]
            (let [r (seam/step record gate thing)] [(:record r) (conj answers (:answer r))]))
          [record []] things))

(defn digest-of
  "The digest of all that a table of editions makes of a fixture's acts: the
  base's in their order, then the lanes' against the base's whole copy."
  [editions {:keys [base lanes]}]
  (let [[base-record base-answers] (run-through mem/empty-record {:base? true :editions editions} base)
        [record answers] (run-through (assoc mem/empty-record :copy (:copy base-record)) {:base? false :editions editions} lanes)
        sha (MessageDigest/getInstance "SHA-256")]
    (text/hex (.digest sha (.getBytes ^String (text/text [base-answers (hand/tables-of base-record) answers (hand/tables-of record)]) "UTF-8")))))

;; ------------------------------------------------------- the fixture's acts

(defn- policy [pick pieces & [ends]] (apply hand/her (hand/policy-acts pick pieces ends)))

(def ^:private second-way (hand/item (second (hand/policy-acts :second-way [(hand/piece :sign-in-way :key)])) 0))

(defn- base-sends []
  (concat hand/first-acts
          (policy :second-way [(hand/piece :sign-in-way :key)])
          (mapcat #(hand/her (hand/came-in %) (hand/another-key % [% :phone]) (:record (hand/agent-of %))) (range 2 6))
          (hand/her (:record (hand/agent-of 1)))
          (policy :cap-1 [(hand/piece :cap {:counts :items-started :at-most 1000})])
          ;; refused: no voice, another's record, a way that is none
          (hand/her (hand/by-base-owner (hand/act hand/first-owner hand/base :no-voice [:policy] {:facts [(hand/piece :cap {:counts :items-started :at-most 9})]}))
                    (hand/by 2 (hand/act (hand/person 2) hand/base :not-hers [:person (hand/person 3)] {:facts [(hand/new-key :not-hers)]})))
          [(hand/sent (hand/another-key 2 :by-no-way) (hand/uuid-of :no-way))]
          ;; a key ended, then the second way
          (hand/her (hand/by 4 (hand/act (hand/person 4) hand/base :end-the-phone [:person (hand/person 4)] {:ends [(hand/item (hand/another-key 4 [4 :phone]) 0)]})))
          (policy :end-the-way [] [second-way])
          (policy :cap-2 [(hand/piece :cap {:counts :items-started :at-most 6})])))

(defn- lanes-sends
  "`[send share]`: the share of the base's line at whose end it is stamped."
  []
  (let [plain (for [n (range 1 6)] (hand/lane n [:pins n]))
        signing (hand/lane 4 [:pins :signing] {:signatures true})
        two (hand/two-owners :pins)
        by-the-phone (fn [k] (hand/signed (hand/write signing k hand/part-a 1 :t "x") (hand/item (hand/another-key 4 [4 :phone]) 0) [4 :phone]))]
    (concat
     (for [{:keys [make]} plain s (hand/her make)] [s 0.5])
     (for [i (range 30) l plain] [(first (hand/her (hand/traffic l i))) (if (< i 20) 0.8 1.0)])
     [[(first (hand/her (hand/by 4 (:make signing)))) 0.5]
      [(hand/sent (by-the-phone :early) second-way) 0.8]
      [(hand/sent (by-the-phone :late) hand/way) 1.0]
      [(hand/sent (hand/by 4 (hand/write signing :by-the-old-way hand/part-a 1 :t "x")) second-way) 1.0]
      [(first (hand/her (hand/write signing :unsigned hand/part-a 1 :t "x"))) 1.0]]
     (for [s (apply hand/her (:starts two))] [s 0.8])
     (for [[_ sends] (hand/takeovers two) :when (not= hand/base (:lane (ffirst sends))) s sends] [s 0.8])
     (for [s (hand/by-the-system two)] [s 0.8])
     ;; the ways out of a lane: taken back, closed, and a write after it
     (let [l (first plain)]
       (for [s (apply hand/her (concat (hand/owners-act l :close [:fixed-path] [] [(:open l)]) [(hand/write l :after-the-close hand/part-a 1 :t "x")]))] [s 1.0])))))

(defn- fixture-acts [n]
  (let [base (vec (map-indexed (fn [i s] (hand/stamped s {:time i :edition n})) (base-sends)))
        newest (mem/copy-whole-to (first (run-through mem/empty-record {:base? true :editions rules/editions} base)))]
    {:base base
     :lanes (vec (map-indexed (fn [i [s share]] (hand/stamped s {:time (+ 1000 i) :edition n :base (long (* share newest))})) (lanes-sends)))}))

(defn fixture [n] (edn/read-string (slurp (file-of n))))

(defn moved
  "The editions of a table whose digest is not the one their fixture keeps,
  those with no fixture among them."
  [editions]
  (vec (for [n (sort (keys editions))
             :let [kept (when (.exists ^java.io.File (file-of n)) (fixture n))]
             :when (not= (:digest kept) (when kept (digest-of editions kept)))]
         n)))

(defn- words-of
  "How often each answer stands in a fixture, for a reader."
  [n]
  (let [{:keys [base lanes]} (fixture n)
        [base-record a] (run-through mem/empty-record {:base? true :editions rules/editions} base)
        [_ b] (run-through (assoc mem/empty-record :copy (:copy base-record)) {:base? false :editions rules/editions} lanes)]
    (into (sorted-map) (map (fn [[k n]] [(pr-str k) n])) (frequencies (concat a b)))))

(defn -main [& [what n]]
  (if (= "write" what)
    (let [n (parse-long n) acts (fixture-acts n)]
      (spit (file-of n)
            (str ";; Rules edition " n ": acts as the door appends them, and the digest of all that the pure\n;; step makes of them. Written by `softland.store.pins-proof`, which says when it may be again.\n"
                 "{:edition " n "\n :digest " (pr-str (digest-of rules/editions acts)) "\n :base\n ["
                 (str/join "\n  " (map pr-str (:base acts))) "]\n :lanes\n [" (str/join "\n  " (map pr-str (:lanes acts))) "]}\n"))
      (println "written" (str (file-of n)) (count (:base acts)) "acts of the base," (count (:lanes acts)) "of lanes" (pr-str (words-of n))))
    (let [stands (moved rules/editions)
          changed (moved (assoc rules/editions 1 (join/edition-of (assoc join/deployed :act-size 2))))]
      (doseq [n (sort (keys rules/editions)) :when (.exists ^java.io.File (file-of n))] (println "    edition" n ":" (pr-str (words-of n))))
      (println (if (empty? stands) "PASSED" "FAILED") "17. The fixture of each edition gives its pinned digest, and a change to the first edition's code turns its pin red.")
      (println "   shown red:" (if (= [1] changed) "FAILED with its rule broken" "NO, it still passes with its rule broken"))
      (shutdown-agents)
      (System/exit (if (and (empty? stands) (= [1] changed)) 0 1)))))

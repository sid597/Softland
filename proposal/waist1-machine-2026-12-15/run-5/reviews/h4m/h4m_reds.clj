(ns h4m-reds
  "H4m: the reviews' own cases for the five items, run against the store as
  it stands. RH2's functions are called from its script unedited; RH3's two
  attacks are cut from its script unedited (rh3_cases.clj, loaded last).
  Beside them, H4m's own probes, each marked as such.

  From the root of a worktree of the store:
    clojure -Sdeps '{:aliases {:atk {:extra-paths [\"<this folder>\"]}}}' -M:store:atk -m h4m-reds"
  (:require [rh2-pure-attack :as rh2]
            [softland.store.act :as act]
            [softland.store.door.additions :as additions]
            [softland.store.door.ceilings :as ceilings]
            [softland.store.door.declaration :as declaration]
            [softland.store.gate.join :as join]
            [softland.store.gate.seam :as seam]
            [softland.store.hand :as hand]
            [softland.store.record.in-memory :as mem]
            [softland.store.record.keys :as keys]))

(defn- walk-like
  "One arrival driven as `softland.store.module.walk/decide` drives it: the
  addresses of each round are made (`keys/addresses`) before its reads, as
  the module makes them, then the reads come from memory. So a read that the
  module could not address throws here as it would there."
  [record gate thing]
  (let [lane (seam/lane-of thing)]
    (loop [state (seam/begin gate thing)]
      (keys/addresses state)
      (let [wanted (seam/reads state)]
        (if (empty? wanted)
          (:answer (seam/outcome state))
          (recur (seam/resume state (mapv #(seam/read-one record lane %) wanted))))))))

(defn- tried [f]
  (try [:returned (f)]
       (catch Throwable t [:THREW (.getName (class t)) (ex-message t)])))

(defn item-1 []
  (rh2/section "ITEM 1 (RH2 4, 10d): a keyword the door lets in and Rama's writer cannot write")
  ;; RH2's 10d, as in its script
  (let [l (hand/lane 2 :p10d)
        kw-utf8 (keyword (apply str (repeat 25000 "あ")))
        a (hand/write l :utf8kw hand/part-a 1 :t kw-utf8)
        prep (additions/prepared a {:signed-in {:who (:who l) :verifier hand/way :at 0}
                                    :door-time 1 :base-point (constantly 0)})
        chk (when (:thing prep) (declaration/check (:thing prep)))]
    (println (format "  RH2 10d, 25,000-'あ' keyword: chars=%d utf8-bytes=%d | door prepared?=%s | declaration/check ok?=%s | door's word=%s"
                     (inc (count (name kw-utf8))) (alength (.getBytes (name kw-utf8) "UTF-8"))
                     (boolean (:thing prep)) (boolean (:ok chk)) (pr-str (dissoc prep :thing)))))
  ;; H4m: the same at the edges of 32,768 bytes, and of the new number
  (doseq [[label kw] [["ASCII 32,767 letters" (keyword (apply str (repeat 32767 "k")))]
                      ["ASCII 32,768 letters" (keyword (apply str (repeat 32768 "k")))]
                      ["ASCII 1,023 letters (1,024 bytes with the colon)" (keyword (apply str (repeat 1023 "k")))]
                      ["ASCII 1,024 letters (1,025 bytes with the colon)" (keyword (apply str (repeat 1024 "k")))]
                      ["341 'あ' (1,024 bytes with the colon)" (keyword (apply str (repeat 341 "あ")))]
                      ["342 'あ' (1,027 bytes with the colon)" (keyword (apply str (repeat 342 "あ")))]]]
    (let [l (hand/lane 2 :edge)
          a (hand/write l [:edge label] hand/part-a 1 :t kw)
          prep (additions/prepared a {:signed-in {:who (:who l) :verifier hand/way :at 0}
                                      :door-time 1 :base-point (constantly 0)})]
      (println (format "  H4m %-48s door: %s" label (if (:thing prep) "appends it" (pr-str (dissoc prep :thing))))))))

(defn item-2 []
  (rh2/section "ITEM 2 (RH2 1): the index's reads and the verdict")
  (rh2/attack-p1-folds-and-index-ceiling))

(defn item-3 []
  (rh2/section "ITEM 3 (RH2 10): what is thrown past the seam")
  (rh2/attack-p4-unguarded-copies)
  ;; H4m: RH2's P4b again, driven as the module drives it, and a third
  (let [base (rh2/make-base [1 2])
        l (hand/lane 2 :p4c)
        [r0 _] (rh2/step-all (rh2/fresh-rec base) rh2/lanes-gate (hand/her (:make l)))
        w-th (hand/stamped (first (hand/her (hand/write l :p4c-w hand/part-a 1 :t "x"))) {:time 60 :base (mem/copy-whole-to r0)})
        gate-of (fn [ed] {:base? false :editions {1 ed}})
        needs (fn [rds] (assoc join/edition :needs (constantly rds)))
        judge (fn [answer] (assoc join/edition :judge (fn [ctx have] (answer ((:judge join/edition) ctx have)))))]
    (doseq [[label ed] [["P4b [:at-or-below [:x] nil], as the module addresses it" (needs [[:at-or-below [:x] nil]])]
                        ["H4m [:first [:x] 1.5]" (needs [[:first [:x] 1.5]])]
                        ["H4m [:last [:x] \"2\"]" (needs [[:last [:x] "2"]])]
                        ["H4m [:at-or-below [:x] 1e30]" (needs [[:at-or-below [:x] 1e30]])]
                        ["H4m a read that is no vector, :entry" (needs [:entry [:owners]])]
                        ["H4m a read of one part, [:entry]" (needs [[:entry]])]
                        ["H4m the judge's notes are no map" (judge #(assoc % :notes 7))]
                        ["H4m the judge's effects are a vector" (judge #(assoc % :effects [:x]))]
                        ["H4m the judge answers a vector" (judge (fn [_] [:taken]))]]]
      (println "  " label "->" (tried #(walk-like r0 (gate-of ed) w-th))))))

(defn item-5 []
  (rh2/section "ITEM 5 (RH3 P1-2): the order of the index; RH2 P9 beside it")
  (rh2/attack-p9-key-collisions))

(defn -main [& _]
  (item-1)
  (item-2)
  (item-3)
  (item-5)
  (println "\n(RH3's attacks 1 and 6 follow, from rh3_cases.clj)")
  (load-file (str (System/getProperty "h4m.dir") "/rh3_cases.clj"))
  (shutdown-agents))

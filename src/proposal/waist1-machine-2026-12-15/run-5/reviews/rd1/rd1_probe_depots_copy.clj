(ns rd1-probe-depots-copy
  "Adversarial probe of softland.store.depots-copy and softland.store.second-run (commit 3c5710ca).
  Uses with-redefs over Rama foreign-depot client functions; starts no Rama cluster."
  (:require [clojure.java.io :as io]
            [com.rpl.rama :as rama]
            [softland.store.depots-copy :as dc]
            [softland.store.second-run :as second-run]
            [taoensso.nippy :as nippy])
  (:import [java.io File]
           [java.nio.file Files]
           [java.nio.file.attribute FileAttribute]
           [java.util UUID]))

(defn- tmp-dir ^File [prefix]
  (.toFile (Files/createTempDirectory prefix (into-array FileAttribute []))))

(defn- delete-tree! [^File f]
  (when (.exists f)
    (doseq [^File c (reverse (file-seq f))]
      (.delete c))))

(defn- fake-cluster
  "Returns {:state atom :redefs map} backing foreign-depot/object-info/partition-info/read/append!
  for a map of {depot-name [partition-vec ...]}."
  [init-depots & {:keys [fail-on-read]}]
  (let [state (atom init-depots)]
    {:state state
     :with-fake
     (fn [f]
       (with-redefs
         [rama/foreign-depot (fn [_ _ depot-name] depot-name)
          rama/foreign-object-info (fn [depot-name] {:num-partitions (count (get @state depot-name))})
          rama/foreign-depot-partition-info (fn [depot-name ^long p]
                                              {:start-offset 0
                                               :end-offset (count (nth (get @state depot-name) p))})
          rama/foreign-depot-read (fn [depot-name ^long p ^long from ^long to]
                                    (when (and fail-on-read (fail-on-read depot-name p from to))
                                      (throw (ex-info "simulated read failure" {:depot depot-name :p p})))
                                    (subvec (nth (get @state depot-name) p) from to))
          rama/foreign-append! (fn [depot-name x ack]
                                 (let [parts (get @state depot-name)
                                       p (mod (hash (when (map? x) (:lane x))) (count parts))]
                                   (swap! state update-in [depot-name p] conj x)
                                   nil))]
         (f)))}))

(defn- run-probes! []
  (println "=== PROBE 0: Namespace load check ===")
  (println "Loaded softland.store.depots-copy and softland.store.second-run OK; SecondRun var:" (var second-run/SecondRun))

  ;; Probe A: nonexistent / typo backup folder -> silent exit 0
  (println "\n=== PROBE A: put-back! on nonexistent directory silently succeeds with 0 things ===")
  (let [d (io/file (System/getProperty "java.io.tmpdir") (str "rd1-nonexistent-" (UUID/randomUUID)))
        {:keys [state with-fake]} (fake-cluster {"*microbatch-depot" [[]] "*streaming-depot" [[]]})]
    (let [res (with-fake #(dc/put-back! :fake "softland.store.module/Store" (str d)))]
      (println "put-back! on nonexistent dir" (str d) "=>" (pr-str res) "(NO EXCEPTION THROWN!)")))

  ;; Probe B: missing prefix file (offset 0..20000 deleted) undetected by runs-of
  (println "\n=== PROBE B: missing prefix chunk (offsets 0..20000 deleted) silently passes runs-of & put-back! ===")
  (let [dir (tmp-dir "rd1-prefix-hole-")]
    (try
      (let [p0 (io/file dir "microbatch-depot" "00000")]
        (.mkdirs p0)
        ;; Only write offsets 20000..20002; omit 0..20000 completely!
        (nippy/freeze-to-file (io/file p0 (format "%019d-%019d" 20000 20002))
                              [[20000 {:lane :base :n 20000}]
                               [20001 {:lane :base :n 20001}]])
        (let [{:keys [state with-fake]} (fake-cluster {"*microbatch-depot" [[]] "*streaming-depot" [[]]})
              res (with-fake #(dc/put-back! :fake "softland.store.module/Store" (str dir)))]
          (println "put-back! with 0..20000 MISSING =>" (pr-str res)
                   "restored records:" (pr-str (get-in @state ["*microbatch-depot" 0])))))
      (finally (delete-tree! dir))))

  ;; Probe C: torn incremental copy (streaming updated to base-point 2, microbatch copy fails -> folder silently violates lanes-first!)
  (println "\n=== PROBE C: interrupted incremental copy! leaves folder with streaming ahead of base, undetected by put-back! ===")
  (let [dir (tmp-dir "rd1-torn-")]
    (try
      (let [lane-a (UUID/randomUUID)
            {:keys [state with-fake]}
            (fake-cluster {"*microbatch-depot" [[{:lane :base :made-point 1}]]
                           "*streaming-depot" [[{:lane lane-a :base-point 1 :id 1}]]})]
        (println "Day 1 copy:" (pr-str (with-fake #(dc/copy! :fake "softland.store.module/Store" (str dir)))))
        ;; Day 2: base advances to point 2, lane-a gets act stamped :base-point 2.
        ;; copy! writes *streaming-depot first, then fails during *microbatch-depot!
        (swap! state update-in ["*microbatch-depot" 0] conj {:lane :base :made-point 2})
        (swap! state update-in ["*streaming-depot" 0] conj {:lane lane-a :base-point 2 :id 2})
        (let [{with-fail :with-fake}
              (fake-cluster @state :fail-on-read (fn [d _ _ _] (= d "*microbatch-depot")))]
          (try
            (with-fail #(dc/copy! :fake "softland.store.module/Store" (str dir)))
            (catch Throwable t
              (println "Day 2 copy failed mid-way as simulated:" (ex-message t)))))
        ;; Now restore from dir into a fresh empty cluster:
        (let [{dst :state with-dst :with-fake} (fake-cluster {"*microbatch-depot" [[]] "*streaming-depot" [[]]})
              res (with-dst #(dc/put-back! :fake "softland.store.module/Store" (str dir)))]
          (println "put-back! of torn dir SUCCEEDED without error =>" (pr-str res))
          (println "  restored microbatch:" (pr-str (get-in @dst ["*microbatch-depot" 0])))
          (println "  restored streaming :" (pr-str (get-in @dst ["*streaming-depot" 0])))))
      (finally (delete-tree! dir))))

  ;; Probe D: partial empty check mutates *microbatch-depot before rejecting non-empty *streaming-depot
  (println "\n=== PROBE D: put-back! mutates *microbatch-depot before noticing *streaming-depot is non-empty ===")
  (let [dir (tmp-dir "rd1-partial-empty-")]
    (try
      (let [{with-src :with-fake} (fake-cluster {"*microbatch-depot" [[{:lane :base :a 1} {:lane :base :a 2}]]
                                                 "*streaming-depot" [[{:lane (UUID/randomUUID) :b 1}]]})]
        (with-src #(dc/copy! :fake "softland.store.module/Store" (str dir))))
      (let [{dst :state with-dst :with-fake}
            (fake-cluster {"*microbatch-depot" [[]]
                           "*streaming-depot" [[{:lane (UUID/randomUUID) :already-here true}]]})]
        (try
          (with-dst #(dc/put-back! :fake "softland.store.module/Store" (str dir)))
          (catch Throwable t
            (println "put-back! threw:" (ex-message t) (pr-str (ex-data t)))
            (println "  YET *microbatch-depot was ALREADY mutated to:" (pr-str (get-in @dst ["*microbatch-depot" 0]))))))
      (finally (delete-tree! dir))))

  ;; Probe E: copying a different/rebuilt/16-task cluster into a 32-task backup folder silently stitches them!
  (println "\n=== PROBE E: copy! from different-task-count (or rebuilt) cluster into same folder silently stitches partitions ===")
  (let [dir (tmp-dir "rd1-stitch-")]
    (try
      (let [{with-a :with-fake}
            (fake-cluster {"*microbatch-depot" [[{:cluster :A :i 0}] []]
                           "*streaming-depot" [[{:cluster :A :s 0}] [{:cluster :A :s 1}]]})]
        (println "Cluster A (2 parts) copy:" (pr-str (with-a #(dc/copy! :fake "softland.store.module/Store" (str dir))))))
      (let [{with-b :with-fake}
            (fake-cluster {"*microbatch-depot" [[{:cluster :B :i 0} {:cluster :B :i 1}]]
                           "*streaming-depot" [[{:cluster :B :s 0} {:cluster :B :s 1}]]})]
        (println "Cluster B (1 part, >= offsets) copy into SAME folder:"
                 (pr-str (with-b #(dc/copy! :fake "softland.store.module/Store" (str dir))))))
      (println "Copied streaming partitions now hold Frankenstein mix of A and B:"
               (pr-str (mapv vec (dc/copied (str dir) "*streaming-depot"))))
      (finally (delete-tree! dir))))

  ;; Probe F: stray non-numeric file (e.g., .DS_Store / README) inside streaming-depot/
  (println "\n=== PROBE F: stray non-numeric file inside depot directory ===")
  (let [dir (tmp-dir "rd1-stray-file-")]
    (try
      (let [{with-src :with-fake} (fake-cluster {"*microbatch-depot" [[{:lane :base :a 1}]]
                                                 "*streaming-depot" [[{:lane (UUID/randomUUID) :b 1}]]})]
        (with-src #(dc/copy! :fake "softland.store.module/Store" (str dir))))
      (spit (io/file dir "streaming-depot" ".DS_Store") "junk")
      (println "copied with .DS_Store present =>"
               (pr-str (mapv vec (dc/copied (str dir) "*streaming-depot"))))
      (finally (delete-tree! dir))))

  ;; Probe G: Nippy 3.2.0 serialization edge cases (java.io.Serializable stray, BigDecimal scale)
  (println "\n=== PROBE G: Nippy 3.2.0 thaw quarantine & BigDecimal fidelity ===")
  (let [f (File/createTempFile "rd1-nippy-" ".bin")]
    (try
      (let [uri (java.net.URI. "https://example.com")]
        (nippy/freeze-to-file f [0 uri])
        (try
          (let [out (nippy/thaw-from-file f)]
            (println "URI thawed as:" (type (second out)) (pr-str out)))
          (catch Throwable t
            (println "URI thaw THREW:" (.getName (class t)) (ex-message t)))))
      (let [d1 1.00M d2 1.0M
            _ (nippy/freeze-to-file f [d1 d2 -0.0 Double/NaN 123456789012345678901234567890N])
            [r1 r2 nz nan bi] (nippy/thaw-from-file f)]
        (println "BigDecimal scales preserved? 1.00M=" (.scale ^java.math.BigDecimal r1) "1.0M=" (.scale ^java.math.BigDecimal r2)
                 "neg-zero=" (Double/doubleToRawLongBits (double nz)) "NaN=" (Double/isNaN (double nan))
                 "BigInt=" (type bi) (= bi 123456789012345678901234567890N)))
      (finally (.delete f)))))

(run-probes!)
(shutdown-agents)

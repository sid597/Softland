;; Times each test of the read path's pure proof, in the order of the file.
(def jvm-start (.getStartTime (java.lang.management.ManagementFactory/getRuntimeMXBean)))
(require 'clojure.test)
(def t-req (System/nanoTime))
(require 'softland.store.read-path-pure-proof)
(binding [*out* *err*]
  (println "TIME\t(jvm start to before require)\t" (format "%.1f" (/ (- (System/currentTimeMillis) jvm-start (/ (- (System/nanoTime) t-req) 1e6)) 1e3)))
  (println "TIME\t(require of the proof)\t" (format "%.1f" (/ (- (System/nanoTime) t-req) 1e9))))
(let [vars (->> (ns-interns 'softland.store.read-path-pure-proof) vals
                (filter #(:test (meta %))) (sort-by #(:line (meta %))))]
  (binding [clojure.test/*report-counters* (ref clojure.test/*initial-report-counters*)]
    (doseq [v vars]
      (let [before @clojure.test/*report-counters*
            s (System/nanoTime)]
        (clojure.test/test-vars [v])
        (let [after @clojure.test/*report-counters*]
          (binding [*out* *err*]
            (println (str "TIME\t" (:name (meta v)) "\t" (format "%.1f" (/ (- (System/nanoTime) s) 1e9))
                          "\tassertions " (- (+ (:pass after) (:fail after) (:error after))
                                             (+ (:pass before) (:fail before) (:error before)))
                          "\tfail " (- (+ (:fail after) (:error after)) (+ (:fail before) (:error before)))
                          "\tline " (:line (meta v))))))))
    (binding [*out* *err*] (println "COUNTERS" @clojure.test/*report-counters*))))
(shutdown-agents)
(System/exit 0)

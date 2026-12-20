(ns break-ns-amp
  (:require [clojure.edn :as edn]
            [softland.wire.frame :as frame]
            [softland.wire.words :as words]))

(defn base52-sym [i]
  (let [alpha "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"]
    (loop [n (long i) sb (StringBuilder.)]
      (.append sb (.charAt alpha (int (mod n 52))))
      (let [q (quot n 52)]
        (if (pos? q) (recur (dec q) sb) (.toString sb))))))

(defn make-sym-ns-map [ns-len n-keys]
  (let [ns-str (apply str (repeat ns-len "a"))
        sb (StringBuilder.)]
    (.append sb "#:")
    (.append sb ns-str)
    (.append sb "{")
    (dotimes [i n-keys]
      (.append sb (base52-sym i))
      (.append sb " 0 "))
    (.append sb "}")
    (.toString sb)))

(defn make-kw-ns-map [ns-len n-keys]
  (let [ns-str (apply str (repeat ns-len "a"))
        sb (StringBuilder.)]
    (.append sb "#:")
    (.append sb ns-str)
    (.append sb "{")
    (dotimes [i n-keys]
      (.append sb ":")
      (.append sb (base52-sym i))
      (.append sb " 0 "))
    (.append sb "}")
    (.toString sb)))

(defn time-warm [label f]
  ;; 2 warmup + 1 measured, or 1 measured if slow
  (let [t0 (System/nanoTime)
        r (f)
        ms1 (/ (- (System/nanoTime) t0) 1e6)]
    (if (> ms1 500.0)
      (do (printf "%-52s %9.2f ms (1st)  -> %s\n" label ms1 r) (flush) ms1)
      (let [_ (f)
            t1 (System/nanoTime)
            r2 (f)
            ms (/ (- (System/nanoTime) t1) 1e6)]
        (printf "%-52s %9.2f ms (warm) -> %s\n" label ms r2) (flush) ms))))

(defn -main []
  ;; Warmup
  (dotimes [_ 3] (frame/read-one (make-kw-ns-map 100 10)))

  (println "=== 1. VISITOR FRAME (<= 65,536 bytes) WORST-CASE #: AMPLIFICATION ===")
  ;; 32,768-char ns + 6,500 short 2-char symbol keys (~65,200 bytes <= 65,536!)
  (let [vis-sym (make-sym-ns-map 32768 5800)
        vis-kw  (make-kw-ns-map 32768 5000)]
    (assert (<= (count vis-sym) words/max-visitor-frame-bytes) (str "vis-sym too big: " (count vis-sym)))
    (assert (<= (count vis-kw) words/max-visitor-frame-bytes) (str "vis-kw too big: " (count vis-kw)))
    (printf "vis-sym bytes=%d (<= %d), vis-kw bytes=%d (<= %d)\n"
            (count vis-sym) words/max-visitor-frame-bytes (count vis-kw) words/max-visitor-frame-bytes)
    (time-warm "visitor #: sym 32k ns x 5800 keys (token-fault)" #(frame/token-fault vis-sym))
    (time-warm "visitor #: sym 32k ns x 5800 keys (read-one)" #(first (frame/read-one vis-sym)))
    (time-warm "visitor #: kw  32k ns x 5000 keys (read-one)" #(first (frame/read-one vis-kw)))
    ;; Compare against edn/read alone vs carried-whole?
    (let [form (edn/read-string vis-sym)]
      (time-warm "visitor #: sym 32k ns x 5800 keys (edn/read only)" #(do (edn/read-string vis-sym) :ok))
      (time-warm "visitor #: sym 32k ns x 5800 keys (carried-whole?)" #(#'frame/carried-whole? form))))

  (println "\n=== 2. SIGNED-IN FRAME SCALING (65,535-char ns) ===")
  (doseq [n [10000 50000 100000 200000]]
    (let [s (make-sym-ns-map 65535 n)]
      (printf "n=%d keys, bytes=%d (%.2f%% of max-frame-bytes %d)\n"
              n (count s) (* 100.0 (/ (count s) (double words/max-frame-bytes))) words/max-frame-bytes)
      (time-warm (str "  signed-in #: 65k ns x " n " keys (read-one)") #(first (frame/read-one s)))))

  (println "\n=== 3. MEMORY / OUTPUT AMPLIFICATION ON frame/write (e.g. CLI keep-sent!) ===")
  (let [s (make-kw-ns-map 65535 2000)
        [_ form] (frame/read-one s)
        t0 (System/nanoTime)
        out (frame/write form)
        ms (/ (- (System/nanoTime) t0) 1e6)]
    (printf "input bytes = %d (%.1f KiB) -> frame/write output = %d bytes (%.1f MiB, %.0fx expansion) in %.2f ms\n"
            (count s) (/ (count s) 1024.0) (count out) (/ (count out) 1048576.0)
            (/ (double (count out)) (count s)) ms)))

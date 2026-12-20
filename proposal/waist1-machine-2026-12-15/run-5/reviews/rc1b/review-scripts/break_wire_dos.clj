(ns break-wire-dos
  (:require [clojure.string :as str]
            [softland.store.act :as act]
            [softland.store.door.ceilings :as ceilings]
            [softland.store.door.text :as door-text]
            [softland.wire.frame :as frame]
            [softland.wire.words :as words]))

(defn timed [label f]
  (let [t0 (System/nanoTime)
        res (try (f) (catch Throwable t {:threw (.getName (class t)) :msg (.getMessage t)}))
        ms (/ (- (System/nanoTime) t0) 1e6)]
    (printf "%-55s %9.2f ms  -> %s\n"
            label ms
            (let [s (pr-str res)]
              (if (> (count s) 80) (str (subs s 0 77) "...") s)))
    (flush)
    [res ms]))

(defn warmup []
  (doseq [_ (range 3)]
    (frame/read-one "[1 2 3]")
    (frame/read-one (str "[" (apply str (repeat 301 "7")) "]"))
    (frame/read-one "[1/2]")))

(defn make-ns-map [ns-len n-keys]
  (let [ns-str (apply str (repeat ns-len "a"))
        sb (StringBuilder.)]
    (.append sb "#:")
    (.append sb ns-str)
    (.append sb "{")
    (dotimes [i n-keys]
      (.append sb ":k")
      (.append sb i)
      (.append sb " 0 "))
    (.append sb "}")
    (.toString sb)))

(defn -main []
  (warmup)
  (println "=== 1. NAMESPACED MAP AMPLIFICATION (#:<ns>{...}) ===")
  ;; Visitor frame <= 65536 bytes:
  ;; 32768-char ns + 3500 keys ~ 64 KiB
  (let [vis-ns (make-ns-map 32768 3500)]
    (printf "visitor ns-map bytes = %d (limit %d)\n" (count vis-ns) words/max-visitor-frame-bytes)
    (timed "visitor #: 32k ns x 3500 keys (token-fault)" #(frame/token-fault vis-ns))
    (timed "visitor #: 32k ns x 3500 keys (read-one #1)" #(first (frame/read-one vis-ns)))
    (timed "visitor #: 32k ns x 3500 keys (read-one #2)" #(first (frame/read-one vis-ns)))
    ;; Try also with symbols instead of keywords (even shorter per key: `a0 0 ` = 5 bytes, ~6000 keys)
    (let [vis-sym (let [sb (StringBuilder.)]
                    (.append sb "#:") (.append sb (apply str (repeat 32768 "b"))) (.append sb "{")
                    (dotimes [i 4500] (.append sb "a") (.append sb i) (.append sb " 0 "))
                    (.append sb "}") (.toString sb))]
      (printf "visitor sym ns-map bytes = %d\n" (count vis-sym))
      (timed "visitor #: 32k ns x 4500 sym keys (read-one)" #(first (frame/read-one vis-sym)))))

  ;; Signed-in frame: 65535-char ns + 50,000 keys (~515 KiB, 2% of 25 MiB max-frame-bytes!)
  (let [big-ns (make-ns-map 65535 50000)]
    (printf "signed-in ns-map (50k keys) bytes = %d (%.2f%% of max-frame-bytes %d)\n"
            (count big-ns) (* 100.0 (/ (count big-ns) (double words/max-frame-bytes))) words/max-frame-bytes)
    (timed "signed-in #: 65k ns x 50k keys (token-fault)" #(frame/token-fault big-ns))
    (timed "signed-in #: 65k ns x 50k keys (read-one)" #(first (frame/read-one big-ns))))

  ;; Signed-in frame: 65535-char ns + 200,000 keys (~2 MiB, 8% of max-frame-bytes!)
  (let [huge-ns (make-ns-map 65535 200000)]
    (printf "signed-in ns-map (200k keys) bytes = %d (%.2f%% of max-frame-bytes)\n"
            (count huge-ns) (* 100.0 (/ (count huge-ns) (double words/max-frame-bytes))))
    (timed "signed-in #: 65k ns x 200k keys (read-one)" #(first (frame/read-one huge-ns))))

  ;; Check also if #: with 65535-char ns + 100 keys is passed to ceilings/over or frame/write
  (let [small-ns (make-ns-map 65535 1000)
        [_ form] (frame/read-one small-ns)]
    (printf "1000-key ns-map bytes = %d\n" (count small-ns))
    (timed "1000-key ns-map -> ceilings/over" #(ceilings/over form))
    (timed "1000-key ns-map -> frame/write length" #(count (frame/write form))))

  (println "\n=== 2. #inst AND #uuid WITH HUGE STRINGS ===")
  (let [s-64k-a (str "#inst \"" (apply str (repeat 65500 "a")) "\"")
        s-64k-d (str "#inst \"2026-01-01T00:00:00." (apply str (repeat 65470 "1")) "Z\"")
        s-25m-d (str "#inst \"2026-01-01T00:00:00." (apply str (repeat 20000000 "1")) "Z\"")
        s-25m-sp (str "#inst \"" (apply str (repeat 20000000 " ")) "2026\"")
        u-25m (str "#uuid \"" (apply str (repeat 20000000 "0")) "\"")
        u-25m-d (str "#uuid \"" (apply str (repeat 4000000 "0-0-0")) "\"")]
    (timed "visitor #inst 64k 'a'" #(frame/read-one s-64k-a))
    (timed "visitor #inst 64k frac digits" #(frame/read-one s-64k-d))
    (timed "signed-in #inst 20MB frac digits" #(frame/read-one s-25m-d))
    (timed "signed-in #inst 20MB spaces" #(frame/read-one s-25m-sp))
    (timed "signed-in #uuid 20MB zeros" #(frame/read-one u-25m))
    (timed "signed-in #uuid 20MB dashes" #(frame/read-one u-25m-d)))

  (println "\n=== 3. MANY #inst / #uuid IN ONE FRAME ===")
  (let [many-inst-v (str "[" (str/join " " (repeat 2500 "#inst \"2026-01-01\"")) "]")
        many-inst-s (str "[" (str/join " " (repeat 200000 "#inst \"2026-01-01\"")) "]")
        many-uuid-s (str "[" (str/join " " (repeat 200000 "#uuid \"00000000-0000-4000-8000-000000000001\"")) "]")]
    (printf "many-inst-v bytes=%d, many-inst-s bytes=%d, many-uuid-s bytes=%d\n"
            (count many-inst-v) (count many-inst-s) (count many-uuid-s))
    (timed "visitor 2500 #inst" #(first (frame/read-one many-inst-v)))
    (timed "signed-in 200k #inst (3.8MB)" #(first (frame/read-one many-inst-s)))
    (timed "signed-in 200k #uuid (9MB)" #(first (frame/read-one many-uuid-s))))

  (println "\n=== 4. BIGDECIMAL EXPONENT EXTREMES ===")
  (doseq [s ["1E+2147483647M"
             "1E-2147483647M"
             "1E+2147483648M"
             "10E+2147483647M"
             "#{1E+2147483647M}"
             "#{10E+2147483647M}"
             "#{1E+2147483647M 1E-2147483647M}"
             "#{1E+100000000M 1M}"
             "#{10E+2147483646M 1E+2147483647M}"
             "#{1E+999999999M 10E+999999998M}"]]
    (let [[res _] (timed (str "read-one " s) #(frame/read-one s))]
      (when (= :ok (first res))
        (let [v (second res)]
          (timed (str "  ceilings/over " s) #(ceilings/over {:v v}))
          (timed (str "  door-text/text " s) #(door-text/text v))
          (timed (str "  act/normal-value " s) #(act/normal-value v))
          (timed (str "  frame/write " s) #(frame/write v))))))

  (println "\n=== 5. PACKED 300-CHAR NUMBERS (UNDER max-number-chars) ===")
  (let [r36 (str "36r" (apply str (repeat 297 "z")))
        hex300 (str "0x" (apply str (repeat 298 "f")))
        dec300 (str (apply str (repeat 299 "9")) "M")
        tz64 (str "1" (apply str (repeat 64 "0")) "M")
        vis-r36 (str "[" (str/join " " (repeat 215 r36)) "]")
        big-r36 (str "[" (str/join " " (repeat 80000 r36)) "]")
        big-hex (str "[" (str/join " " (repeat 80000 hex300)) "]")
        big-dec (str "[" (str/join " " (repeat 80000 dec300)) "]")
        big-tz64-set (str "#{" (str/join " " (map #(str % (apply str (repeat 64 "0")) "M") (range 1 30000))) "}")]
    (printf "vis-r36=%d, big-r36=%d, big-tz64-set=%d\n" (count vis-r36) (count big-r36) (count big-tz64-set))
    (timed "visitor 215 x 300-char 36r (64KB)" #(first (frame/read-one vis-r36)))
    (timed "signed-in 80k x 300-char 36r (24MB)" #(first (frame/read-one big-r36)))
    (timed "signed-in 80k x 300-char hex (24MB)" #(first (frame/read-one big-hex)))
    (timed "signed-in 80k x 300-char BigDec (24MB)" #(first (frame/read-one big-dec)))
    (timed "signed-in 30k x 64-zero BigDec in set (2MB)" #(first (frame/read-one big-tz64-set))))

  (println "\n=== 6. METADATA CHAINS, NESTED #_, DEEP NESTING, LARGE SCAN ===")
  (let [meta-v (str (apply str (repeat 15000 "^:a ")) "[]")
        meta-flat (str "[" (str/join " " (repeat 2000 (str (apply str (repeat 50 "^:a ")) "[]"))) "]")
        disc-deep (str (apply str (repeat 20000 "#_")) "1 2")
        disc-flat (str "[" (apply str (repeat 100000 "#_1 ")) "2]")
        deep-brack (str (apply str (repeat 200000 "[")) (apply str (repeat 200000 "]")))
        max-bytes words/max-frame-bytes
        big-str (str "\"" (apply str (repeat (- max-bytes 2) "x")) "\"")
        big-ones (str "[" (apply str (repeat (quot (- max-bytes 2) 2) "1 ")) "]")
        big-comment (str ";" (apply str (repeat (- max-bytes 4) "a")) "\n1")
        big-kws (str "[" (apply str (repeat 385 (str ":" (apply str (repeat 65534 "k")) " "))) "]")]
    (printf "max-frame-bytes = %d\n" max-bytes)
    (timed "visitor 15k chained ^:a (60KB)" #(frame/read-one meta-v))
    (timed "signed-in 2000 x 50 ^:a (400KB)" #(first (frame/read-one meta-flat)))
    (timed "visitor 20k nested #_ (40KB)" #(frame/read-one disc-deep))
    (timed "signed-in 100k flat #_1 (400KB)" #(first (frame/read-one disc-flat)))
    (timed "deep 200k brackets (400KB)" #(frame/read-one deep-brack))
    (timed "max-frame 25.3MB single string (token-fault)" #(frame/token-fault big-str))
    (timed "max-frame 25.3MB single string (read-one)" #(first (frame/read-one big-str)))
    (timed "max-frame 25.3MB comment + 1 (token-fault)" #(frame/token-fault big-comment))
    (timed "max-frame 25.3MB comment + 1 (read-one)" #(first (frame/read-one big-comment)))
    (timed "max-frame 25.3MB 12.6M '1 ' (token-fault)" #(frame/token-fault big-ones))
    (timed "max-frame 25.3MB 385 x 65k keywords (token-fault)" #(frame/token-fault big-kws))
    (timed "max-frame 25.3MB 385 x 65k keywords (read-one)" #(first (frame/read-one big-kws)))))

(ns break-wire-scan
  (:require [clojure.edn :as edn]
            [clojure.string :as str]
            [softland.store.act :as act]
            [softland.store.door.ceilings :as ceilings]
            [softland.wire.frame :as frame])
  (:import [java.io PushbackReader StringReader]
           [java.math BigDecimal BigInteger]
           [java.util ArrayList]))

;; Copy of pure_proof's oracle (tokens-read, tokens-scanned, scanned-as-read?)
(def reads-of-a-token
  #{"clojure.lang.EdnReader.readToken" "clojure.lang.EdnReader.readNumber"})

(defn caller-of-read []
  (some (fn [^StackTraceElement f]
          (let [c (.getClassName f)]
            (when (.startsWith c "clojure.lang.EdnReader")
              (str c "." (.getMethodName f)))))
        (.getStackTrace (Thread/currentThread))))

(defn tokens-read [^String text]
  (let [runs (ArrayList.)
        run (long-array 1)
        asks (volatile! nil)
        close! (fn [] (when (pos? (aget run 0))
                        (.add runs [(= "clojure.lang.EdnReader.readNumber" @asks) (aget run 0)])
                        (aset run 0 0)))
        reader (proxy [PushbackReader] [(StringReader. text)]
                 (read
                   ([] (let [caller (caller-of-read)]
                         (if (contains? reads-of-a-token caller)
                           (do (vreset! asks caller) (aset run 0 (inc (aget run 0))))
                           (close!)))
                       (proxy-super read))
                   ([buffer] (proxy-super read buffer))
                   ([buffer offset length] (proxy-super read buffer offset length))))
        end (Object.)]
    (try
      (loop [] (when-not (identical? end (edn/read {:eof end} reader)) (recur)))
      (catch Throwable _ nil))
    (close!)
    (vec runs)))

(defn tokens-scanned [text]
  (let [tokens (ArrayList.)]
    (#'frame/scan text (fn [start end number?] (.add tokens [(boolean number?) (- (long end) (long start)) (subs text start end)]) nil))
    (vec tokens)))

(defn scanned-as-read? [text]
  (let [r (tokens-read text)
        s (mapv (fn [[n l _]] [n l]) (tokens-scanned text))]
    {:ok (and (<= (count r) (count s))
              (every? true? (map (fn [[number? length] [as-number? scanned-length]]
                                   (and (= number? as-number?)
                                        (if number? (= length scanned-length) (<= (long length) (long scanned-length)))))
                                 r s)))
     :read r :scanned (tokens-scanned text)}))

(defn -main []
  (println "=== 1. BREAKING frame/scan vs EdnReader ON ALL ASCII & UNICODE PREFIXES ===")
  (let [bad-cases (atom [])
        test-case (fn [label text]
                    (let [r (scanned-as-read? text)]
                      (when-not (:ok r)
                        (swap! bad-cases conj {:label label :text text :read (:read r) :scanned (:scanned r)}))))]
    ;; Test every ASCII char 0..127 in key positions
    (dotimes [c 128]
      (let [ch (str (char c))]
        (test-case (str "# + ASCII " c) (str "#" ch "123"))
        (test-case (str "# + ASCII " c " + space + 123") (str "#" ch " 123"))
        (test-case (str "# + ASCII " c " + #_123") (str "#" ch "#_123"))
        (test-case (str "\\ + ASCII " c " + 123") (str "\\" ch "123"))
        (test-case (str "\\ + ASCII " c " + space + 123") (str "\\" ch " 123"))
        (test-case (str "1 + ASCII " c " + 2") (str "1" ch "2"))
        (test-case (str "+ + ASCII " c " + 2") (str "+" ch "2"))
        (test-case (str "- + ASCII " c " + 2") (str "-" ch "2"))
        (test-case (str "a + ASCII " c " + 2") (str "a" ch "2"))
        (test-case (str ":a + ASCII " c " + 2") (str ":a" ch "2"))
        (test-case (str "[] + # + ASCII " c) (str "[#" ch "7777777777]"))))

    ;; Test special constructs NOT in pure_proof's generator
    (doseq [[label text]
            [["#^ metadata on vector" "#^{:a 1} [1 2]"]
             ["#^ keyword meta" "#^:a [1 2]"]
             ["#^ number meta" "#^123 [1 2]"]
             ["#^ with discard" "[#^#_123 :a []]"]
             ["#< unreadable" "[#<123>]"]
             ["#é non-ascii tag" "[#é 123]"]
             ["#α non-ascii >255 tag" "[#α 123]"]
             ["#𐐀 surrogate letter tag" "[#\uD801\uDC00 123]"]
             ["#:: auto-ns map" "#::a{:b 1}"]
             ["#: with space" "#: a {:b 1}"]
             ["#: with discard" "#: #_123 a {:b 1}"]
             ["#: with comment" "#: ; hi\n a {:b 1}"]
             ["#: with number" "#:123{:b 1}"]
             ["#: with -1" "#:-1{:b 1}"]
             ["#: with -a" "#:-a{:b 1}"]
             ["#: with ^" "#:^:a b {:c 1}"]
             ["## with discard" "[## #_123 Inf]"]
             ["## with comment" "[## ; hi\n Inf]"]
             ["###_123" "[###_123 Inf]"]
             ["#:#_123" "[#:#_123 a {:b 1}]"]
             ["#_#_#_1 2 3 4" "[#_#_#_1 2 3 4]"]
             ["#_ with comment" "[#_ ; c\n 123 4]"]
             ["\\u0041 followed by 1" "[\\u0041 1]"]
             ["\\u0041#123" "[\\u0041#123]"]
             ["\\o377" "[\\o377 1]"]
             ["\\# followed by _123" "[\\#_123]"]
             ["\\\" followed by 123\"" "[\\\"123\"]"]
             ["\\\"\"123\"" "[\\\"\"123\"]"]
             ["\\\\\"123\"" "[\\\\\"123\"]"]
             ["\\;123\\n4" "[\\;123\n4]"]
             ["1\\a" "[1\\a]"]
             ["1\"a\"" "[1\"a\"]"]
             ["1^:a []" "[1^:a []]"]
             ["1;c\\n2" "[1;c\n2]"]
             ["1#_2" "[1#_2]"]
             ["1##Inf" "[1##Inf]"]
             ["1#:a{:b 2}" "[1#:a{:b 2}]"]
             ["1#a 2" "[1#a 2]"]
             ["1#^:a []" "[1#^:a []]"]
             ["non-ascii digit ٣" "[٣]"]
             ["+٣" "[+٣]"]
             ["-٣" "[-٣]"]
             ["١٠٠٠M" "[١٠٠٠M]"]
             ["non-ascii ws \\u3000" "[1\u30002]"]
             ["non-ascii ws \\u2000" "[1\u20002]"]
             ["non-ascii ws \\u000b" "[1\u000b2]"]
             ["non-ascii ws \\u001c" "[1\u001c2]"]
             ["NBSP \\u00a0" "[1\u00a02]"]
             ["comment \\r" ";abc\r123"]
             ["comment \\u2028" ";abc\u2028123"]
             ["string with \\\\ at end" "\"abc\\\\\" 123"]
             ["string with \\\" at end" "\"abc\\\"\" 123"]
             ["unterminated string ending in \\" "\"abc\\"]
             ["#inst with #_" "[#inst #_123 \"2026-01-01\"]"]
             ["#uuid with #_" "[#uuid #_123 \"36f0101c-7668-4998-8ae8-239266573e6b\"]"]
             ["#uuid\"...\" no space" "[#uuid\"36f0101c-7668-4998-8ae8-239266573e6b\"]"]
             ["#inst\"...\" no space" "[#inst\"2026-01-01\"]"]
             ["#+123" "[#+123]"]
             ["#-123" "[#-123]"]
             ["# 123" "[# 123]"]
             ["#\"abc\" 123" "[#\"abc\" 123]"]
             ["#a#123" "[#a#123]"]
             ["#a# 123" "[#a# 123]"]
             ["#a/b 123" "[#a/b 123]"]
             ["#a_b 123" "[#a_b 123]"]
             ["#_ with #uuid" "[#_#uuid \"36f0101c-7668-4998-8ae8-239266573e6b\" 1]"]
             ["meta with map" "^{:k 1} []"]
             ["#^ with map" "#^{:k 1} []"]
             ["1'2" "[1'2]"]
             ["a'b#1/2" "[a'b#1/2]"]
             [":a'b#1/2" "[:a'b#1/2]"]
             [":1" "[:1]"]
             [":-1/2" "[:-1/2]"]
             [":+1/2" "[:+1/2]"]
             [":1/2" "[:1/2]"]]]
      (test-case label text))

    (printf "Total scan vs EdnReader mismatches: %d\n" (count @bad-cases))
    (doseq [b (take 30 @bad-cases)]
      (println "  MISMATCH:" b)))

  (println "\n=== 2. LAWFUL STORE VALUES REFUSED BY frame/read-one? ===")
  (let [test-lawful (fn [label text]
                      (let [edn-res (try [:ok (edn/read-string text)]
                                         (catch Throwable t [:edn-err (.getMessage t)]))
                            frame-res (frame/read-one text)]
                        (when (= :ok (first edn-res))
                          (let [v (second edn-res)
                                over (ceilings/over {:v v})
                                vfault (act/value-fault v)]
                            (when (and (nil? over) (nil? vfault) (= :no (first frame-res)))
                              (println "  LAWFUL REFUSED:" label
                                       "| frame:" frame-res
                                       "| value class:" (class v)
                                       "| value:" (let [s (pr-str v)] (if (> (count s) 60) (str (subs s 0 57) "...") s))))))))]
    ;; Leading-zero numbers
    (test-lawful "zero-padded int 301 chars" (str (apply str (repeat 300 "0")) "1"))
    (test-lawful "zero-padded BigInt 301 chars" (str (apply str (repeat 299 "0")) "1N"))
    (test-lawful "zero-padded hex 301 chars" (str "0x" (apply str (repeat 298 "0")) "1"))
    (test-lawful "zero-padded base2 301 chars" (str "2r" (apply str (repeat 298 "0")) "1"))
    (test-lawful "zero-padded octal 301 chars" (str "0" (apply str (repeat 299 "0")) "7"))
    (test-lawful "small decimal 0.000...1M (301 chars)" (str "0." (apply str (repeat 297 "0")) "1M"))
    (test-lawful "zero decimal 0.000...0M (301 chars)" (str "0." (apply str (repeat 298 "0")) "M"))
    (test-lawful "Double/MIN_VALUE un-scientific (327 chars)" (str "0." (apply str (repeat 323 "0")) "49"))
    (test-lawful "decimal 1e-000...001M (301 chars)" (str "1e-" (apply str (repeat 296 "0")) "1M"))
    (test-lawful "ratio 4/2 (= 2 Long)" "4/2")
    (test-lawful "ratio 0/1 (= 0 Long)" "0/1")
    ;; Valid keywords with tricky chars
    (doseq [kw [":a#1/b" ":a#1/2" ":a#1/2/3" ":-1/a" ":+1/a" ":-1" ":+1" ":1"
                ":a#10000000000000000000000000000000000000000000000000000000000000000000M"
                (str ":a#" (apply str (repeat 400 "7")))
                (str ":#" (apply str (repeat 400 "7")))
                (str ":-" (apply str (repeat 400 "7")))
                (str ":+" (apply str (repeat 400 "7")))
                ":*1/2" ":!1/2" ":?1/2" ":_1/2" ":$1/2" ":%1/2" ":&1/2" ":=1/2" ":<1/2" ":>1/2" ":.1/2"
                ":a'1/2" ":a#b'c/d#e'f"
                ":é/à" ":a/é" ":α/β"
                "#:a{:b 1}" "#:a#1{:b 1}" "#:-a{:b 1}" "#:a{:b#1/2 1}"
                (str "#:" (apply str (repeat 65536 "a")) "{:b 1}")
                (str "#:" (apply str (repeat 300 "a")) "{:" (apply str (repeat 300 "b")) " 1}")]]
      (test-lawful (str "keyword/ns-map " (if (> (count kw) 40) (str (subs kw 0 37) "...") kw)) kw))

    ;; Valid 256-bit numbers in every radix 2..36
    (let [max-u256 (.subtract (.pow BigInteger/TWO 256) BigInteger/ONE)
          min-s256 (.negate (.pow BigInteger/TWO 255))]
      (doseq [r (range 2 37)]
        (test-lawful (str "max 256-bit radix " r) (str r "r" (.toString max-u256 r)))
        (test-lawful (str "max 256-bit radix " r " with + and N") (str "+" r "r" (.toString max-u256 r) "N"))
        (test-lawful (str "min -2^255 radix " r " with N") (str "-" r "r" (.toString (.negate min-s256) r) "N")))
      (test-lawful "max 256-bit hex" (str "0x" (.toString max-u256 16)))
      (test-lawful "max 256-bit octal" (str "0" (.toString max-u256 8)))
      (test-lawful "256-bit BigDecimal +64 trailing zeros" (str "1" (apply str (repeat 64 "0")) "M"))
      (test-lawful "256-bit BigDecimal 1.M" "1.M")
      (test-lawful "256-bit BigDecimal 100.M" "100.M")
      (test-lawful "256-bit BigDecimal 1.e+1000000M" "1.e+1000000M")
      (test-lawful "256-bit BigDecimal 1E+2147483647M" "1E+2147483647M")
      (test-lawful "256-bit BigDecimal 1E-2147483647M" "1E-2147483647M")
      (test-lawful "256-bit BigDecimal 0.000...M (290 zeros)" (str "0." (apply str (repeat 290 "0")) "M"))
      (test-lawful "nested comments and discards" "[#_#_#_1 2 ; 1/2\n #_3 ; 77777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777777\n 4]")))

  (println "\n=== 3. CHECKING #: TIMING BREAKDOWN (edn/read vs carried-whole?) AND KEYWORD OVER 65536 ===")
  (let [ns-65k (apply str (repeat 65535 "a"))
        sb (StringBuilder.)
        _ (do (.append sb "#:") (.append sb ns-65k) (.append sb "{")
              (dotimes [i 50000] (.append sb ":k") (.append sb i) (.append sb " 0 "))
              (.append sb "}"))
        s (.toString sb)
        t0 (System/nanoTime)
        tf (frame/token-fault s)
        t1 (System/nanoTime)
        form (edn/read-string s)
        t2 (System/nanoTime)
        cw (#'frame/carried-whole? form)
        t3 (System/nanoTime)]
    (printf "50k keys x 65k ns (%d bytes):\n  token-fault:   %7.2f ms (%s)\n  edn/read:      %7.2f ms\n  carried-whole: %7.2f ms (%s)\n"
            (count s) (/ (- t1 t0) 1e6) tf (/ (- t2 t1) 1e6) (/ (- t3 t2) 1e6) cw))

  ;; Keyword > 65536 chars created via #:
  (let [s (str "#:" (apply str (repeat 65536 "a")) "{:" (apply str (repeat 65535 "b")) " 1}")
        r1 (frame/read-one s)
        k (when (= :ok (first r1)) (first (keys (second r1))))
        r2 (when (= :ok (first r1)) (frame/read-one (frame/write (second r1))))]
    (printf "Overlong keyword via #: -> read-one=%s, key printed len=%d, re-read=%s\n"
            (first r1) (if k (count (str k)) -1) r2))

  ;; Check why #{1E+999999999M 10E+999999998M} failed earlier!
  (println "\n=== 4. WHY DID #{1E+999999999M 10E+999999998M} FAIL, AND 10E+2147483647M ===")
  (doseq [s ["#{1E+999999999M 10E+999999998M}"
             "#{10E+2147483646M 1E+2147483647M}"
             "#{10E+2147483648M}"
             "#{100E+2147483647M}"
             "10E+2147483648M"
             "1E+2147483648M"]]
    (println " " s "->" (try [:ok (edn/read-string s)] (catch Throwable t [:threw (.getName (class t)) (.getMessage t)]))))

  ;; Check 30k x 64-zero BigDecimals WITHOUT extra trailing zero in prefix
  (let [nums (take 30000 (remove #(zero? (mod % 10)) (iterate inc 1)))
        z64 (apply str (repeat 64 "0"))
        s (str "#{" (str/join " " (map #(str % z64 "M") nums)) "}")
        t0 (System/nanoTime)
        r (frame/read-one s)
        ms (/ (- (System/nanoTime) t0) 1e6)]
    (printf "30k x 64-zero BigDec in set (%d bytes): %.2f ms -> %s\n" (count s) ms (first r)))

  ;; Check decimal-zeros on 25MB of 64-zero BigDecimals (just under limit)
  (let [z64 (apply str (repeat 64 "0"))
        tok (str "1" z64 "M")
        s (str "[" (str/join " " (repeat 350000 tok)) "]")
        t0 (System/nanoTime)
        tf (frame/token-fault s)
        t1 (System/nanoTime)]
    (printf "350k x 64-zero BigDecs (%d bytes) token-fault: %.2f ms (%s)\n"
            (count s) (/ (- t1 t0) 1e6) tf)))

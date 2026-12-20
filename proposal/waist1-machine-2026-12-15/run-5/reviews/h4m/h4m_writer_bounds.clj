(ns h4m-writer-bounds
  "H4m: each kind of value that the door lets in, frozen and thawed by the
  Nippy that Rama 1.6.0 brings (3.2.0), at the door's ceilings and past them.
  This is Nippy alone, on this process's main thread: not Rama's append, its
  framing or a task's thread.

  From the root of a worktree of the store:
    clojure -Sdeps '{:aliases {:atk {:extra-paths [\"<this folder>\"]}}}' -M:store-module:atk -m h4m-writer-bounds"
  (:require [taoensso.nippy :as nippy]))

(defn- round-trip [x]
  (try (let [back (nippy/thaw (nippy/freeze x))]
         (if (= x back) :same (str "came back other: " (pr-str (type back)))))
       (catch Throwable t (str "THREW " (.getName (class t)) ": " (ex-message t)))))

(defn- deep [n] (reduce (fn [v _] [v]) 0 (range n)))

(defn -main [& _]
  (doseq [[label x]
          [["keyword, 1,023 ASCII letters (1,024 bytes printed)" (keyword (apply str (repeat 1023 "k")))]
           ["keyword, ns and name, 32,767 bytes of ns/name" (keyword (apply str (repeat 16383 "n")) (apply str (repeat 16383 "k")))]
           ["keyword, ns and name, 32,768 bytes of ns/name" (keyword (apply str (repeat 16384 "n")) (apply str (repeat 16383 "k")))]
           ["keyword, 32,767 ASCII letters" (keyword (apply str (repeat 32767 "k")))]
           ["keyword, 32,768 ASCII letters" (keyword (apply str (repeat 32768 "k")))]
           ["keyword, 10,923 'あ' (32,769 bytes)" (keyword (apply str (repeat 10923 "あ")))]
           ["string, 1 MiB of 4-byte letters (:value-bytes counts its text)" (apply str (repeat 262144 "𝄞"))]
           ["string, 24 MiB (:thing-bytes)" (apply str (repeat (* 24 1024 1024) "a"))]
           ["big whole number, 256 bits (:number-bits)" (bigint (.pow (biginteger 2) 255))]
           ["big whole number, 217,706 bits (the form's own bound)" (bigint (.pow (biginteger 2) 217705))]
           ["decimal, 256 bits, scale Integer/MAX_VALUE" (BigDecimal. (.pow (biginteger 2) 255) Integer/MAX_VALUE)]
           ["decimal, 256 bits, scale Integer/MIN_VALUE" (BigDecimal. (.pow (biginteger 2) 255) Integer/MIN_VALUE)]
           ["double, the largest" Double/MAX_VALUE]
           ["long, the least" Long/MIN_VALUE]
           ["uuid" (java.util.UUID/randomUUID)]
           ["nil, true, false" [nil true false]]
           ["vector of 65,536 parts (:parts)" (vec (range 65536))]
           ["set of 65,535 parts" (set (range 65535))]
           ["map of 32,767 entries" (zipmap (range 32767) (range 32767))]
           ["vector 260 deep (:depth), on this thread" (deep 260)]]]
    (println (format "  %-62s %s" label (round-trip x)))))

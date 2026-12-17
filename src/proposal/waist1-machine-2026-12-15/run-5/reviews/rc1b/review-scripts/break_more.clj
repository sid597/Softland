(ns break-more
  (:require [clojure.edn :as edn]
            [clojure.java.io :as io]
            [clojure.string :as str]
            [clojure.test.check :as tc]
            [clojure.test.check.generators :as gen]
            [clojure.test.check.properties :as prop]
            [softland.command.client :as client]
            [softland.command.main :as cmd]
            [softland.store.door.additions :as additions]
            [softland.wire.acts :as acts]
            [softland.wire.frame :as frame]
            [softland.wire.pure-proof :as wire-proof])
  (:import [java.nio.file Files]
           [java.nio.file.attribute FileAttribute]
           [java.util UUID]))

(defn cmd-var [sym]
  @(ns-resolve 'softland.command.main sym))

(def a-lane (UUID/fromString "00000000-0000-4000-8000-000000000017"))
(def a-perm (UUID/fromString "00000000-0000-4000-8000-000000000100"))
(def a-who  :agent.00000000-0000-4000-8000-000000000018)
(def hello  {:who a-who :root (UUID/randomUUID) :session (UUID/randomUUID) :own-lane a-lane})

(defn make-act [v]
  (dissoc (acts/rows {:lane a-lane :stands-on [a-perm]
                      :facts [{:e :shelf :k :slot :v v}]})
          :who :pick))

(defn run-send-twice [file-text]
  (let [dir (.toFile (Files/createTempDirectory "rc1b-more" (make-array FileAttribute 0)))
        path (io/file dir "acts.edn")
        journal (io/file dir "acts.edn.sent.edn")
        sent-log (atom [])]
    (spit path file-text)
    (let [store-fn (fn [_ word]
                     (swap! sent-log conj (:acts word))
                     {:results (mapv (fn [act]
                                       (let [r (additions/prepared act {:signed-in {:who (:who act) :verifier :deploy :at 0}
                                                                        :door-time 1 :base-point (fn [_] 0)})]
                                         (if (:could-not r)
                                           r
                                           {:lane (:lane r) :act-id (:act-id r) :digest (:digest r) :ack :gate-decided
                                            :answer {:answer :accepted}})))
                                     (:acts word))})
          send! (cmd-var 'send-file!)
          r1 (with-redefs [client/say store-fn] (send! nil hello {} (.getPath path)))
          j1 (when (.isFile journal) (slurp journal))
          r2 (with-redefs [client/say store-fn] (send! nil hello {} (.getPath path)))
          j2 (when (.isFile journal) (slurp journal))]
      {:r1 r1 :r2 r2 :j1 j1 :j2 j2 :sent @sent-log})))

(defn -main []
  (println "=== 1. JOURNAL ROUND-TRIP MUTATION: #:a{_/nil 1} etc. ===")
  (doseq [[label lit]
          [["#:a{_/nil 1}"   "#:a{_/nil 1}"]
           ["#:a{_/true 1}"  "#:a{_/true 1}"]
           ["#:a{_/false 1}" "#:a{_/false 1}"]
           ["#:a{_/-1 1}"    "#:a{_/-1 1}"]
           ["#:a{_/+1 1}"    "#:a{_/+1 1}"]
           ["#:a{_/-1.5M 1}" "#:a{_/-1.5M 1}"]
           ["#:a{_/0x10 1}"  "#:a{_/0x10 1}"]
           ["#:a{_/-0.0 1}"  "#:a{_/-0.0 1}"]]]
    (let [file-text (str/replace (pr-str (make-act :HERE)) ":HERE" lit)
          [o1 v1] (frame/read-one file-text)
          printed (when (= :ok o1) (frame/write v1))
          [o2 v2] (when printed (frame/read-one printed))
          {:keys [r1 r2 j1 j2 sent]} (run-send-twice file-text)
          p1 (get-in sent [0 0 :pick])
          p2 (get-in sent [1 0 :pick])
          id1 (get-in r1 [:results 0 :act-id])
          id2 (get-in r2 [:results 0 :act-id])]
      (printf "  %-16s read1=%s key-class1=%-20s read2=%s key-class2=%-20s eq?=%-5s same-pick?=%-5s same-act-id?=%-5s\n"
              label o1
              (when (= :ok o1) (some-> (get-in v1 [:facts 0 :v]) keys first class .getSimpleName))
              o2
              (when (= :ok o2) (some-> (get-in v2 [:facts 0 :v]) keys first class .getSimpleName))
              (= v1 v2)
              (= p1 p2)
              (= id1 id2))
      (when (not= p1 p2)
        (println "    -> BREAK! Run 1 pick:" p1 "act-id:" id1)
        (println "    ->        Run 2 pick:" p2 "act-id:" id2)
        (println "    ->        Journal 1:" j1)
        (println "    ->        Journal 2:" j2))))

  (println "\n=== 2. CHECKING #:a{_/...} WITH VALID STORE ACTS? (symbol in :v is refused by gate, STILL appended to depot!) ===")
  (println "  Note: Law 2 / 12 Oct #7: door appends refused acts under their act-id; crash-resend appends a 2nd act under a new pick!")
  ;; Wait: can a LAWFUL store act (passing act/parse!) ALSO suffer round-trip mutation in frame/write -> frame/read-one?!
  ;; Check EVERY lawful store type: nil, boolean, string, readable-keyword?, uuid, int/long, BigInt, Double, BigDecimal, map, vector, set!
  ;; What about #:a{:_/foo 1} (keyword)? That becomes :foo, prints :foo, reads :foo.
  ;; What about #:a{:1 1}? Keyword("a", "1") -> fails read-back (:not-edn), caught by keep-sent!.
  ;; What about a KEYWORD made by #: that changes meaning on round-trip?!
  (println "\n=== 2b. CAN ANY KEYWORD VIA #: CHANGE MEANING ON ROUND-TRIP? ===")
  (doseq [lit ["#:a{:_/nil 1}" "#:a{:_/true 1}" "#:a{:_/false 1}" "#:a{:_/1 1}" "#:a{:_/-1 1}"
               "#:a{:_/+1 1}" "#:a{:_/a/b 1}" "#:a{:_// 1}" "#:a{:b/c 1}" "#:a{:/ 1}"
               "#:_{:a 1}" "#:_{:1 1}" "#:_{:/ 1}" "#:a{:b#c 1}" "#:a#b{:c 1}" "#:a.b{:c 1}"
               "#:a{:-1 1}" "#:a{:+1 1}" "#:a{:0 1}"]]
    (let [[o1 v1] (frame/read-one lit)
          p (when (= :ok o1) (frame/write v1))
          [o2 v2] (when p (frame/read-one p))]
      (when (or (not= o1 :ok) (not= o2 :ok) (not= v1 v2))
        (printf "  %-18s -> r1=%s %s | printed=%s | r2=%s %s | eq=%s\n"
                lit o1 (pr-str v1) (pr-str p) o2 (pr-str v2) (= v1 v2)))))

  (println "\n=== 3. ANALYZING pure_proof.clj's 3,000 RANDOM TRIALS (HOW MANY ARE VACUOUS?) ===")
  (let [gen-text @(ns-resolve 'softland.wire.pure-proof 'texts-at-random)
        tokens-read @(ns-resolve 'softland.wire.pure-proof 'tokens-read)
        tokens-scanned @(ns-resolve 'softland.wire.pure-proof 'tokens-scanned)
        empty-read (atom 0)
        one-tok (atom 0)
        multi-tok (atom 0)
        has-num (atom 0)
        full-parse (atom 0)
        read-less-than-scan (atom 0)
        samples (gen/sample gen-text 3000)]
    (doseq [t samples]
      (let [r (tokens-read t)
            s (tokens-scanned t)]
        (cond
          (empty? r) (swap! empty-read inc)
          (= 1 (count r)) (swap! one-tok inc)
          :else (swap! multi-tok inc))
        (when (some first r) (swap! has-num inc))
        (when (< (count r) (count s)) (swap! read-less-than-scan inc))
        (when (= :ok (first (frame/read-one t))) (swap! full-parse inc))))
    (printf "  Of 3,000 samples from texts-at-random:\n")
    (printf "    tokens-read empty (0 tokens, vacuous): %d (%.1f%%)\n" @empty-read (* 100.0 (/ @empty-read 3000.0)))
    (printf "    tokens-read == 1 token:                %d (%.1f%%)\n" @one-tok (* 100.0 (/ @one-tok 3000.0)))
    (printf "    tokens-read >= 2 tokens:               %d (%.1f%%)\n" @multi-tok (* 100.0 (/ @multi-tok 3000.0)))
    (printf "    contains >= 1 readNumber token:        %d (%.1f%%)\n" @has-num (* 100.0 (/ @has-num 3000.0)))
    (printf "    count(read) < count(scanned) (threw):  %d (%.1f%%)\n" @read-less-than-scan (* 100.0 (/ @read-less-than-scan 3000.0)))
    (printf "    actually valid 1-form EDN:             %d (%.1f%%)\n" @full-parse (* 100.0 (/ @full-parse 3000.0)))))

(ns break-command-journal
  (:require [clojure.edn :as edn]
            [clojure.java.io :as io]
            [clojure.string :as str]
            [softland.command.client :as client]
            [softland.command.main :as cmd]
            [softland.store.act :as act]
            [softland.store.door.additions :as additions]
            [softland.store.door.declaration :as declaration]
            [softland.store.door.digest :as digest]
            [softland.wire.acts :as acts]
            [softland.wire.frame :as frame])
  (:import [java.io File]
           [java.nio.file Files]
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
  (let [dir (.toFile (Files/createTempDirectory "rc1b-send" (make-array FileAttribute 0)))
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
      {:r1 r1 :r2 r2 :j1 j1 :j2 j2 :sent @sent-log :dir dir})))

(defn -main []
  (println "=== 1. JOURNAL ROUND-TRIP & CRASH-RESEND BREAKS ===")

  ;; Break A: ##NaN in acts.edn -> keep-sent! says :ok, writes journal, resend MISSES and generates NEW pick!
  (let [text (str/replace (pr-str (make-act :HERE)) ":HERE" "##NaN")
        {:keys [r1 r2 j1 j2 sent]} (run-send-twice text)
        id1 (get-in r1 [:results 0 :act-id])
        id2 (get-in r2 [:results 0 :act-id])
        p1 (get-in sent [0 0 :pick])
        p2 (get-in sent [1 0 :pick])]
    (println "A. ##NaN act sent twice:")
    (println "   r1 ok?" (not (:could-not r1)) "| r2 ok?" (not (:could-not r2)))
    (println "   pick1 =" p1 "| pick2 =" p2 "| SAME?" (= p1 p2))
    (println "   act-id1 =" id1 "| act-id2 =" id2 "| SAME?" (= id1 id2))
    (println "   journal changed on resend?" (not= j1 j2)))

  ;; Break B: 1 vs 1N, [1 2] vs (1 2) -> Clojure = conflates them in journal-of, but door digests DIFFER!
  (println "\nB. Clojure = conflation vs door digest:")
  (let [a1 (make-act 1)
        a1n (make-act 1N)
        av (make-act [1 2])
        al (make-act '(1 2))
        a0 (make-act 0.0)
        am0 (make-act -0.0)
        d (fn [x] (digest/readable-hex-of (assoc x :who a-who :pick a-perm)))]
    (println "   1 vs 1N:     (= a1 a1n) =" (= a1 a1n) "| digest same? =" (= (d a1) (d a1n)))
    (println "   [1 2] vs (1 2): (= av al) =" (= av al) "| digest same? =" (= (d av) (d al)))
    (println "   0.0 vs -0.0: (= a0 am0) =" (= a0 am0) "| digest same? =" (= (d a0) (d am0)))
    ;; Simulate editing acts.edn from 1 -> 1N (or [1 2] -> (1 2)) and resending!
    (let [dir (.toFile (Files/createTempDirectory "rc1b-edit" (make-array FileAttribute 0)))
          path (io/file dir "acts.edn")
          sent-log (atom [])
          store-fn (fn [_ word] (swap! sent-log conj (:acts word)) {:results [{:answer {:answer :accepted}}]})
          send! (cmd-var 'send-file!)]
      (spit path (pr-str a1))
      (with-redefs [client/say store-fn] (send! nil hello {} (.getPath path)))
      (spit path (pr-str a1n))
      (with-redefs [client/say store-fn] (send! nil hello {} (.getPath path)))
      (let [p1 (get-in @sent-log [0 0 :pick])
            p2 (get-in @sent-log [1 0 :pick])
            d1 (digest/readable-hex-of (get-in @sent-log [0 0]))
            d2 (digest/readable-hex-of (get-in @sent-log [1 0]))]
        (println "   Edit 1 -> 1N resend: SAME PICK?" (= p1 p2) "| SAME DIGEST?" (= d1 d2)))))

  ;; Break C: Two distinct acts in one file, one with 1 and one with 1N (or [1 2] and (1 2)), reordered or edited
  ;; AND test tricky EDN forms for print->read round-trip equality!
  (println "\nC. Round-trip equality check on tricky EDN forms:")
  (doseq [[label text]
          [["##Inf" (str/replace (pr-str (make-act :HERE)) ":HERE" "##Inf")]
           ["##-Inf" (str/replace (pr-str (make-act :HERE)) ":HERE" "##-Inf")]
           ["##NaN" (str/replace (pr-str (make-act :HERE)) ":HERE" "##NaN")]
           ["#:a{:b 1}" (str/replace (pr-str (make-act :HERE)) ":HERE" "#:a{:b 1}")]
           ["#:a{:1 1}" (str/replace (pr-str (make-act :HERE)) ":HERE" "#:a{:1 1}")]
           ["#:a{:/ 1}" (str/replace (pr-str (make-act :HERE)) ":HERE" "#:a{:/ 1}")]
           ["#:a{:_/b 1}" (str/replace (pr-str (make-act :HERE)) ":HERE" "#:a{:_/b 1}")]
           ["#inst with tz" (str/replace (pr-str (make-act :HERE)) ":HERE" "#inst \"2026-12-17T10:00:00+05:30\"")]
           ["#uuid uppercase" (str/replace (pr-str (make-act :HERE)) ":HERE" "#uuid \"00000000-0000-4000-8000-0000000000A1\"")]
           ["metadata ^:x" (str "^:x " (pr-str (make-act 1)))]
           ["0x240 f's (242 chars -> 289 dec)" (str/replace (pr-str (make-act :HERE)) ":HERE" (str "0x" (apply str (repeat 240 "f"))))]
           ["0x250 f's (252 chars -> 301 dec)" (str/replace (pr-str (make-act :HERE)) ":HERE" (str "0x" (apply str (repeat 250 "f"))))]
           ["36r200 z's (203 chars -> 312 dec)" (str/replace (pr-str (make-act :HERE)) ":HERE" (str "36r" (apply str (repeat 200 "z"))))]
           ["#: 65536-a {:65535-b 1}" (str/replace (pr-str (make-act :HERE)) ":HERE" (str "#:" (apply str (repeat 65536 "a")) "{:" (apply str (repeat 65535 "b")) " 1}"))]
           ["10E+2147483647M" (str/replace (pr-str (make-act :HERE)) ":HERE" "10E+2147483647M")]
           ["1E-1000M" (str/replace (pr-str (make-act :HERE)) ":HERE" "1E-1000M")]
           ["-0.0" (str/replace (pr-str (make-act :HERE)) ":HERE" "-0.0")]
           ["1.00M" (str/replace (pr-str (make-act :HERE)) ":HERE" "1.00M")]
           ["0.0000000000M" (str/replace (pr-str (make-act :HERE)) ":HERE" "0.0000000000M")]
           ["char \\u0041" (str/replace (pr-str (make-act :HERE)) ":HERE" "\\u0041")]]]
    (let [{:keys [r1 r2 sent]} (run-send-twice text)
          p1 (get-in sent [0 0 :pick])
          p2 (get-in sent [1 0 :pick])]
      (printf "  %-34s r1=%-26s r2=%-26s same-pick=%s\n"
              label
              (if (:could-not r1) [(:could-not r1) (:why r1)] :sent)
              (if (:could-not r2) [(:could-not r2) (:why r2)] :sent)
              (if (and p1 p2) (= p1 p2) :n/a))))

  (println "\n=== 2. JOURNAL EDGE CASES (sent-before, extra keys, :who nil, directory, symlink) ===")
  (let [sent-before (cmd-var 'sent-before)
        dir (.toFile (Files/createTempDirectory "rc1b-jedge" (make-array FileAttribute 0)))
        sub (io/file dir "subdir.sent.edn")
        _ (.mkdir sub)
        f-who-nil (io/file dir "who-nil.sent.edn")
        _ (spit f-who-nil (pr-str {:sent [{:who nil :act {} :pick (UUID/randomUUID)}]}))
        f-extra (io/file dir "extra.sent.edn")
        _ (spit f-extra (pr-str {:sent [] :uuids [(UUID/randomUUID)] :session (UUID/randomUUID)}))
        f-empty-sent (io/file dir "empty-sent.sent.edn")
        _ (spit f-empty-sent (pr-str {:sent []}))
        f-list-sent (io/file dir "list-sent.sent.edn")
        _ (spit f-list-sent (pr-str {:sent ()}))
        f-set-sent (io/file dir "set-sent.sent.edn")
        _ (spit f-set-sent (pr-str {:sent #{}}))]
    (println "  journal is directory:" (sent-before sub))
    (println "  journal has {:who nil}:" (sent-before f-who-nil))
    (println "  journal has {:sent [] :uuids [...] :session ...}:" (sent-before f-extra))
    (println "  journal has {:sent []}:" (sent-before f-empty-sent))
    (println "  journal has {:sent ()}:" (sent-before f-list-sent))
    (println "  journal has {:sent #{}}:" (sent-before f-set-sent)))

  (println "\n=== 3. write e k <val> (RETRACT & EDGE VALUES) ===")
  (let [read-command (cmd-var 'read-command)
        write-test (fn [typed]
                     (let [rc (read-command "write" [":chair" ":colour" typed "--stands-on" (str a-perm)])]
                       (if (:could-not rc)
                         [:read-error (:why rc) (:at rc)]
                         (let [said (atom nil)
                               out (with-redefs [cmd/with-line (fn [_ f] (f nil hello))
                                                 client/say (fn [_ w] (reset! said w) {:answer {:answer :accepted}})]
                                     ((:does rc) (:flags rc) (:rest rc)))
                               act (:act @said)
                               parsed (when act (act/parse act))
                               prep (when act (additions/prepared act {:signed-in {:who a-who :verifier :deploy :at 0}
                                                                       :door-time 1 :base-point (fn [_] 0)}))
                               decl (when (:thing prep) (declaration/check (:thing prep)))]
                           {:facts (:facts act)
                            :parsed (or (:refuse parsed) :ok)
                            :door (or (:could-not prep) :ok)
                            :decl (or (:refuse decl) (:stray decl) (when (:ok decl) :ok))}))))]
    (doseq [[label typed]
            [["nil (retract)" "nil"]
             ["\"nil\" (string nil)" "\"nil\""]
             ["false" "false"]
             ["true" "true"]
             ["\"\" (EDN empty string)" "\"\""]
             ["empty argv string" ""]
             ["whitespace argv" "   "]
             ["#_1 nil" "#_1 nil"]
             ["#_1 \"nil\"" "#_1 \"nil\""]
             ["0" "0"]
             ["[]" "[]"]
             ["{}" "{}"]
             ["1/2 (ratio)" "1/2"]
             ["unclosed map" "{:a 1"]
             ["bare word oak" "oak"]
             ["unquoted hello world" "hello world"]
             ["bare word nil-ish" "nil-ish"]]]
      (printf "  %-24s -> %s\n" label (pr-str (write-test typed)))))

  (println "\n=== 4. keep! ON RELATIVE PATH AND DIRECT hold-names! CHECK ===")
  (let [keep! (cmd-var 'keep!)
        hold-names! (cmd-var 'hold-names!)
        dir (.toFile (Files/createTempDirectory "rc1b-fsync" (make-array FileAttribute 0)))
        f (io/file dir "test.edn")]
    (keep! f {:sent []})
    (println "  keep! wrote file:" (slurp f))
    ;; Test if FileChannel.open(dir, READ) + .force(true) actually succeeds WITHOUT throwing IOException on this Linux machine!
    (let [ex (try
               (with-open [ch (java.nio.channels.FileChannel/open (.toPath dir)
                                                                  (into-array java.nio.file.OpenOption [java.nio.file.StandardOpenOption/READ]))]
                 (.force ch true))
               :succeeded
               (catch Throwable t [:threw (.getName (class t)) (.getMessage t)]))]
      (println "  direct dir FileChannel.force(true) on Linux:" ex))))

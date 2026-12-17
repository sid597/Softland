(ns break-journal-e2e
  (:require [clojure.java.io :as io]
            [clojure.string :as str]
            [softland.command.client :as client]
            [softland.command.main :as cmd]
            [softland.store.act :as act]
            [softland.store.door.additions :as additions]
            [softland.store.door.declaration :as declaration]
            [softland.wire.acts :as acts]
            [softland.wire.frame :as frame])
  (:import [java.nio.file Files]
           [java.nio.file.attribute FileAttribute]
           [java.util UUID]))

(defn cmd-var [sym] @(ns-resolve 'softland.command.main sym))

(def a-lane (UUID/fromString "00000000-0000-4000-8000-000000000017"))
(def a-perm (UUID/fromString "00000000-0000-4000-8000-000000000100"))
(def a-who  :agent.00000000-0000-4000-8000-000000000018)
(def hello  {:who a-who :root (UUID/randomUUID) :session (UUID/randomUUID) :own-lane a-lane})

(defn wire-and-store []
  (let [taken (atom {})]
    {:taken taken
     :say (fn [_ word]
            ;; Real wire round-trip: frame/write on client -> frame/read-one on runtime
            (let [[o recv] (frame/read-one (frame/write word))]
              (if (= :no o)
                {:could-not :read-the-frame :why recv}
                {:results
                 (mapv (fn [act]
                         (let [ready (additions/prepared act {:signed-in {:who (:who act) :verifier :deploy :at 0}
                                                              :door-time 1 :base-point (fn [_] 0)})]
                           (if (:could-not ready)
                             ready
                             (let [decl (declaration/check (:thing ready))
                                   parsed (act/parse act)
                                   id (:act-id ready)
                                   dig (:digest ready)
                                   existing (get @taken id)]
                               (cond
                                 existing
                                 {:lane (:lane ready) :act-id id :digest dig
                                  :answer (if (= dig (:digest existing)) (:answer existing) {:answer :not-mine})}

                                 (and (:ok decl) (:ok parsed))
                                 (let [n (inc (count @taken))
                                       ans {:answer :accepted :taken-as n}]
                                   (swap! taken assoc id {:digest dig :answer ans :act act})
                                   {:lane (:lane ready) :act-id id :digest dig :answer ans})

                                 :else
                                 (let [ans {:answer :refused :reason (or (:refuse parsed) (:refuse decl) (:stray decl))}]
                                   (swap! taken assoc id {:digest dig :answer ans :act act})
                                   {:lane (:lane ready) :act-id id :digest dig :answer ans}))))))
                       (:acts recv))})))}))

(defn -main []
  (println "=== E2E CRASH-RESEND DUPLICATE ACCEPTED ACT THROUGH REAL WIRE + STORE CHECKS ===")
  (doseq [[label lit]
          [["#:a{:_/a/b 1} (keyword)" "#:a{:_/a/b 1}"]
           ["#:a{_/nil 1} (symbol->nil)" "#:a{_/nil 1}"]
           ["#:a{_/true 1} (symbol->true)" "#:a{_/true 1}"]
           ["#:a{_/-1 1} (symbol->Long)" "#:a{_/-1 1}"]
           ["#:a{_/-1.5M 1} (symbol->BigDec)" "#:a{_/-1.5M 1}"]]]
    (let [dir (.toFile (Files/createTempDirectory "rc1b-e2e" (make-array FileAttribute 0)))
          path (io/file dir "acts.edn")
          base-act (dissoc (acts/rows {:lane a-lane :stands-on [a-perm]
                                       :facts [{:e :shelf :k :slot :v :HERE}]})
                           :who :pick)
          file-text (str/replace (pr-str base-act) ":HERE" lit)
          _ (spit path file-text)
          {:keys [taken say]} (wire-and-store)
          send! (cmd-var 'send-file!)
          ;; Run 1: sends act, store accepts it, then process "crashes"
          r1 (with-redefs [client/say say] (send! nil hello {} (.getPath path)))
          ;; Run 2: retries the EXACT SAME unedited file after crash!
          r2 (with-redefs [client/say say] (send! nil hello {} (.getPath path)))]
      (printf "  %-34s\n    run1: %s\n    run2: %s\n    DISTINCT ACTS ACCEPTED IN STORE: %d\n"
              label
              (get-in r1 [:results 0 :answer])
              (get-in r2 [:results 0 :answer])
              (count @taken)))))

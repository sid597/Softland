(ns x1.b2.second
  "Addition 2, the second turn: against a runtime started from the tree that
  came out of the store, with the library that came out of the store on the
  classpath, \"kept\" goes in again (cut B) and a tree comes out again."
  (:require [clojure.java.shell :as sh]
            [clojure.pprint :as pp]
            [x1.core :as core]
            [x1.cut :as cut]
            [x1.git :as git]
            [x1.b2.logs :as logs]))

(def B "/tmp/claude-0/s/224808294213/scratchpad/b2")

(defn -main [& [url]]
  (try
    (let [url (or url "http://localhost:8700")
          t0 (System/currentTimeMillis)
          ctx (core/open! {:url url :home (str B "/home2")})
          lane (core/lane! ctx {:marked-keys (cut/marks :b)})
          imp (core/import! ctx {:scope :kept :cut :b :arm :n :lane lane})
          t1 (System/currentTimeMillis)
          dir (str B "/trees/second")
          _ (sh/sh "rm" "-rf" dir)
          p (core/project! ctx [(:lane lane)] dir)
          c (core/compare! dir git/subject :kept)
          where-from {:client (str (clojure.java.io/resource "softland/command/client.clj"))
                      :frame (str (clojure.java.io/resource "softland/wire/frame.clj"))
                      :declaration (str (clojure.java.io/resource "softland/store/door/declaration.clj"))
                      :drive (str (clojure.java.io/resource "softland/runtime/drive.clj"))}
          r {:step :second-turn :url url
             :client-loaded-from where-from
             :acts-sent (:acts-sent imp)
             :verdicts (frequencies (map #(get-in % [:answer :answer :answer]) (:logs imp)))
             :facts (reduce + (map :facts (:logs imp)))
             :made (count (:made p)) :not-made (:not-made p)
             :same (count (:same c)) :differ (:differ c) :missing (:missing c) :extra (:extra c)
             :ms {:in (- t1 t0) :out-and-compare (- (System/currentTimeMillis) t1)}
             :loadavg (first (java.nio.file.Files/readAllLines (java.nio.file.Paths/get "/proc/loadavg" (make-array String 0))))}]
      (let [acts (core/read-acts ctx (:lane lane) 0)
            files (binding [] (logs/write-gz-cut! "second-turn-8700.acts-index" (map logs/index-line acts)))
            r (assoc r :lane (:lane lane) :lane-made (:made lane) :log (assoc (logs/summary acts) :files files))]
        (spit "/home/user/Softland/src/proposal/code-in-softland-2026-12-05/runs/pass-d/second-turn.edn" (with-out-str (pp/pprint r))))
      (pp/pprint r))
    (catch Throwable t (.printStackTrace t) (System/exit 1))
    (finally (shutdown-agents) (System/exit 0))))

(ns x1.b2.logs
  "Additions-3: builder 2's lanes' acts as files under runs/log/2/. A lane
  of a bulk import is kept as an index (one line per act, no facts); every
  other lane whole, one EDN map a line. Gzipped, cut under 2 MB."
  (:require [clojure.java.io :as io]
            [clojure.pprint :as pp]
            [softland.store.door.text :as text]
            [x1.b2.loop :as lp]
            [x1.core :as core]
            [x1.line :as line])
  (:import [java.util.zip GZIPOutputStream]))

(def out "/home/user/Softland/src/proposal/code-in-softland-2026-12-05/runs/log/2")
(def max-file (* 1900 1024))

(defn write-gz-cut!
  "Lines into name.edn.gz, cut into name.1.edn.gz, … when a file would pass
  max-file (counted after gzip, by flushing)."
  [base-name lines]
  (.mkdirs (io/file out))
  (let [open (fn [n] (let [f (io/file out (if (zero? n) (str base-name ".edn.gz") (str base-name "." n ".edn.gz")))
                           bo (java.io.ByteArrayOutputStream.)]
                       {:f f :bo bo :gz (GZIPOutputStream. bo true)}))
        flush! (fn [{:keys [f bo ^GZIPOutputStream gz]}] (.finish gz) (with-open [o (io/output-stream f)] (.writeTo ^java.io.ByteArrayOutputStream bo o)) (.getName ^java.io.File f))]
    (loop [ls lines n 0 cur (open 0) files []]
      (if-let [[l & more] (seq ls)]
        (let [b (.getBytes (str l "\n") "UTF-8")]
          (.write ^GZIPOutputStream (:gz cur) b)
          (.flush ^GZIPOutputStream (:gz cur))
          (if (> (.size ^java.io.ByteArrayOutputStream (:bo cur)) max-file)
            (let [nm (flush! cur)] (recur more (inc n) (open (inc n)) (conj files nm)))
            (recur more n cur files)))
        (conj files (flush! cur))))))

(defn acts-of [lane-k]
  (let [lane (lp/lanes-of lane-k)]
    (core/read-acts (lp/ctx) (:lane lane) 0)))

(defn summary [acts]
  {:acts (count (remove :word acts))
   :answers (frequencies (map #(get-in % [:answer :verdict]) acts))
   :reasons (frequencies (keep #(get-in % [:answer :reason]) acts))
   :whos (frequencies (map #(get-in % [:thing :who]) acts))
   :words (vec (keep :word acts))
   :top-keys (frequencies (mapcat keys acts))})

(defn index-line [a]
  (let [facts (get-in a [:thing :facts])]
    (pr-str (cond-> {:stamp (:stamp a) :act-id (:act-id a) :answer (:answer a)}
              facts (assoc :facts (count facts) :sha256 (line/sha256-hex (text/text facts)))))))

(defn -main [& lane-ks]
  (try
    (let [res (vec (for [k lane-ks]
                     (let [k (keyword k)
                           acts (acts-of k)
                           index? (= k :base)
                           files (write-gz-cut! (str (name k) (if index? ".acts-index" ".acts"))
                                                (if index? (map index-line acts) (map pr-str acts)))]
                       (assoc (summary acts) :lane-name k :lane (:lane (lp/lanes-of k)) :files files))))]
      (spit (str out "/summary-" (clojure.string/join "-" lane-ks) ".edn") (with-out-str (pp/pprint res)))
      (pp/pprint res))
    (catch Throwable t (.printStackTrace t) (System/exit 1))
    (finally (shutdown-agents) (System/exit 0))))

(ns x1.reindex
  "An index of a lane's acts, made from the lane's acts kept whole as files.

    clojure <the classpath of bin/x1> -m x1.reindex <dir> <name> [<name> ...]

  reads <dir>/<name>.acts.edn.gz, <name>.acts.1.edn.gz, ... in the order of
  their numbers and writes <dir>/<name>.acts-index.edn.gz: one line for each
  act, by the same `index-line` that `x1.keeplog` uses for a bulk import.

  Why it exists: the three replays of pass C were kept whole (25 MB), which
  the session left out of the repository for its size and sent to Sid as an
  archive. The repository then had no line for any of their acts. The index
  is that line. Its :facts-sha256 is over the facts as these files give them
  back to a reader, not over a read of the store: the store was gone. The
  answer's :digest in each line is the store's own."
  (:require [clojure.edn :as edn]
            [clojure.java.io :as io]
            [x1.keeplog :as keeplog])
  (:import [java.io File]
           [java.util.zip GZIPInputStream]))

(defn- files-of [dir name]
  (let [first-file (io/file dir (str name ".acts.edn.gz"))
        numbered (->> (range 1 1000)
                      (map #(io/file dir (str name ".acts." % ".edn.gz")))
                      (take-while #(.exists ^File %)))]
    (when-not (.exists first-file) (throw (ex-info "no such file" {:file (str first-file)})))
    (cons first-file numbered)))

(defn- acts-of [^File f]
  (with-open [r (io/reader (GZIPInputStream. (io/input-stream f)) :encoding "UTF-8")]
    (mapv edn/read-string (line-seq r))))

(defn -main [dir & names]
  (doseq [name names]
    (let [files (files-of dir name)
          acts (vec (mapcat acts-of files))
          stamps (map :stamp acts)
          out (keeplog/write-lines dir (str name ".acts-index") (map keeplog/index-line acts))]
      (println name ":" (count files) "files," (count acts) "acts,"
               "stamps" (first stamps) "to" (last stamps)
               (if (= stamps (range (count acts))) "with none missing" "NOT in an unbroken order")
               "->" out)))
  (shutdown-agents))

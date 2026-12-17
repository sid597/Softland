(ns softland.store.depots-copy
  "The store's two depots written into files while the store runs, and put
  back into a store that is empty. It requires Rama's client and nothing of
  the gates. Every table is a function of the two depots and the code (law
  4), so the files are a whole copy of the store.

  A file holds a run of one partition, `[offset thing]` each, in its order,
  as Rama itself writes a value (Nippy). It is written once and never changed:
  `<folder>/<depot>/<partition>/<from>-<to>`, `to` not in it. A later copy into
  the same folder writes what came since.

  The order of the two reads is what makes a copy whole. A lane's act names
  the base point that its door saw, and that point came of an act that the
  base's depot held before. So the ends of the lanes' depot are taken first
  and the base's after them: every point that a copied act names is in the
  copy. The other way round it can hold an act whose point is not."
  (:require [clojure.java.io :as io]
            [clojure.string :as str]
            [com.rpl.rama :as rama]
            [taoensso.nippy :as nippy])
  (:import [java.io File]
           [java.nio.file CopyOption Files StandardCopyOption]))

(def depots "The lanes' depot, then the base's." ["*streaming-depot" "*microbatch-depot"])

(def ^:private things-in-a-read 500)
(def ^:private things-in-a-file 20000)

(defn- folder ^File [dir depot p] (io/file dir (subs depot 1) (format "%05d" p)))

(defn- runs-of
  "`[from to file]` of one partition, in order. Throws when one is missing
  between two."
  [dir depot p]
  (let [runs (sort (for [^File f (.listFiles (folder dir depot p))
                         :let [[_ from to] (re-matches #"(\d{19})-(\d{19})" (.getName f))] :when from]
                     [(parse-long from) (parse-long to) f]))]
    (doseq [[[_ to f] [from _ g]] (partition 2 1 runs) :when (not= to from)]
      (throw (ex-info "the copy has a hole" {:between [(str f) (str g)]})))
    runs))

(defn- write-file! [^File file x]
  (io/make-parents file)
  (let [part (io/file (str file ".part"))]
    (nippy/freeze-to-file part x)
    (Files/move (.toPath part) (.toPath file) (into-array CopyOption [StandardCopyOption/ATOMIC_MOVE]))))

(defn- copy-partition! [dir depot-name depot p to]
  (let [runs (runs-of dir depot-name p)
        start (:start-offset (rama/foreign-depot-partition-info depot p))
        from (if (seq runs) (second (last runs)) start)]
    (when (or (< from start) (> from to))
      (throw (ex-info "the copy is not of this depot" {:depot depot-name :partition p :copied-to from :depot-from start :depot-to to})))
    (loop [from from]
      (when (< from to)
        (let [end (min to (+ from things-in-a-file))
              things (into [] (mapcat #(rama/foreign-depot-read depot p % (min end (+ % things-in-a-read)))) (range from end things-in-a-read))]
          (when (not= (count things) (- end from))
            (throw (ex-info "the depot gave another number of things than asked" {:depot depot-name :partition p :from from :to end :got (count things)})))
          (write-file! (io/file (folder dir depot-name p) (format "%019d-%019d" from end))
                       (mapv vector (range from end) things))
          (recur end))))
    (- to from)))

(defn copy!
  "Writes into `dir` what the two depots hold and it does not. Gives how many
  things it wrote of each depot."
  ([cluster module-name dir] (copy! cluster module-name dir depots))
  ([cluster module-name dir in-order]
   (into {} (for [depot-name in-order
                  :let [depot (rama/foreign-depot cluster module-name depot-name)
                        partitions (range (:num-partitions (rama/foreign-object-info depot)))
                        ends (mapv #(:end-offset (rama/foreign-depot-partition-info depot %)) partitions)]]
              [depot-name (reduce + (doall (pmap #(copy-partition! dir depot-name depot % (nth ends %)) partitions)))]))))

(defn copied
  "The things of one depot in a copy: one sequence for each partition."
  [dir depot]
  (for [^File p (sort (.listFiles (io/file dir (subs depot 1))))]
    (mapcat (fn [[_ _ f]] (map second (nippy/thaw-from-file f))) (runs-of dir depot (parse-long (.getName p))))))

(defn put-back!
  "Appends a copy to the depots of a store that holds nothing, the base's
  first. Each lane's things keep their order on any number of tasks. Gives how
  many it appended to each depot."
  [cluster module-name dir]
  (into {} (for [depot-name (reverse depots)
                 :let [depot (rama/foreign-depot cluster module-name depot-name)]]
             (do
               (doseq [p (range (:num-partitions (rama/foreign-object-info depot)))
                       :let [{:keys [end-offset]} (rama/foreign-depot-partition-info depot p)] :when (pos? end-offset)]
                 (throw (ex-info "the store is not empty: nothing was put back into this depot" {:depot depot-name :partition p :holds end-offset})))
               [depot-name (reduce + (doall (pmap (fn [things] (reduce (fn [n x] (rama/foreign-append! depot x :append-ack) (inc n)) 0 things))
                                                  (copied dir depot-name))))]))))

(defn -main
  "`copy <folder>` or `put-back <folder>`, against the conductor on this
  machine."
  [what dir]
  (with-open [cluster (rama/open-cluster-manager {"conductor.host" "localhost"})]
    (let [f (get {"copy" copy! "put-back" put-back!} what)
          began (System/currentTimeMillis)]
      (println what (str/join ", " (for [[depot n] (f cluster "softland.store.module/Store" dir)] (str n " things of " depot)))
               "in" (- (System/currentTimeMillis) began) "ms")))
  (shutdown-agents))

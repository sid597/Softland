(ns softland.store.depots-copy
  "The store's two depots (and Auth's four depots) written into files while
  the modules run, and put back into empty modules. It requires Rama's client
  and nothing of the gates. Every Store table is a function of the two depots
  and the code (law 4), and Auth's stream topology has no wall clock (every
  timestamp is on the event record), so the depot files are a whole copy.

  Each chunk file holds a framed stream of one partition's records (magic
  `SLDC0001`, a header naming the store, depot, partition and starting offset,
  length-prefixed Nippy records `[offset thing]`, and a trailer naming the
  ending offset and count). Files are bounded by bytes, written once to a
  `.part` file, fsynced and moved into place:
  `<folder>/<depot>/<partition>/<from>-<to>`, `to` not in it.

  A copy ends with `<folder>/manifest.edn`, written last, fsynced and moved
  into place in one move. It names the store, each depot's partitions, first
  and last offsets, anchor digests, and every file's size and SHA-256 digest.
  Until `manifest.edn` is written the copy is not one. A later copy into the
  same folder checks that it is of the same store and writes only what came
  since.

  Store order: the ends of `*streaming-depot` are taken first and
  `*microbatch-depot` after them, so every base point a copied lane act names
  is in the copy. `put-back!` verifies everything and both depots empty,
  appends `*microbatch-depot` and waits for `microbatch-gate` + `$$copy`
  convergence, then appends `*streaming-depot` and waits for `streaming-gate`
  with nothing left waiting.

  Auth order: `copy-auth!` reads Auth's four depots in reverse causal order
  (`*root-events`, `*asks`, `*enters`, `*invites`). `put-back-auth!` verifies
  everything and all four target depots empty, then replays records via a
  streaming k-way merge ordered by monotone per-partition `:at` and causal
  event rank with `:ack` on every record so cross-depot causal chains
  (invite -> enter -> root-events <-> asks -> take-back/unlink) rebuild
  identical Auth PStates."
  (:require [clojure.edn :as edn]
            [clojure.java.io :as io]
            [clojure.string :as str]
            [com.rpl.rama :as rama]
            [com.rpl.rama.path :as path]
            [com.rpl.rama.test :as rtest]
            [softland.store.door.additions :as additions]
            [softland.store.door.declaration :as declaration]
            [softland.store.record.keys :as rkeys]
            [taoensso.nippy :as nippy])
  (:import [com.rpl.rama.cluster ClusterManagerBase]
           [java.io BufferedInputStream BufferedOutputStream DataInputStream
            DataOutputStream EOFException File FileInputStream FileOutputStream]
           [java.nio.channels FileChannel]
           [java.nio.charset StandardCharsets]
           [java.nio.file CopyOption Files StandardCopyOption StandardOpenOption]
           [java.security DigestInputStream DigestOutputStream MessageDigest]
           [java.util Arrays Comparator PriorityQueue UUID]
           [java.util.concurrent ConcurrentHashMap Executors Future]
           [java.util.concurrent.atomic AtomicReference]))

(def depots "The lanes' depot, then the base's." ["*streaming-depot" "*microbatch-depot"])

(def auth-depots
  "Auth's four depots in reverse causal order for live copy."
  ["*root-events" "*asks" "*enters" "*invites"])

(def store-module-name "softland.store.module/Store")
(def auth-module-name "softland.auth.module/Auth")

(def ^:private format-version 1)
(def ^:private manifest-name "manifest.edn")
(def ^:private magic-bytes (.getBytes "SLDC0001" StandardCharsets/US_ASCII))
(def ^:private tag-header 1)
(def ^:private tag-record 2)
(def ^:private tag-trailer 3)

;; Bounded memory & concurrency for ceiling-sized acts (up to 18-24 MiB each)
;; inside the 2 GiB heap of both the worker and the copy JVM.
(def ^:private max-concurrent-partitions 2)
(def ^:private target-read-bytes (* 512 1024))
(def ^:private max-read-count 8)
(def ^:private max-file-bytes (* 16 1024 1024))
(def ^:private default-wait-timeout-ms (* 30 60 1000))

;; ------------------------------------------------------------------ utilities

(defn- folder ^File [dir depot p]
  (io/file dir (subs depot 1) (format "%05d" (long p))))

(defn- depot-dir ^File [dir depot]
  (io/file dir (subs depot 1)))

(defn- manifest-file ^File [dir]
  (io/file dir manifest-name))

(defn- hex-of ^String [^bytes bs]
  (let [sb (StringBuilder. (* 2 (alength bs)))]
    (dotimes [i (alength bs)]
      (.append sb (format "%02x" (bit-and (aget bs i) 0xff))))
    (.toString sb)))

(defn- sha256-bytes ^String [^bytes bs]
  (let [md (MessageDigest/getInstance "SHA-256")]
    (.update md bs)
    (hex-of (.digest md))))

(defn- fsync-dir! [^File dir]
  (try
    (with-open [ch (FileChannel/open (.toPath dir)
                                     (into-array StandardOpenOption [StandardOpenOption/READ]))]
      (.force ch true))
    (catch Throwable _ nil)))

(defn- atomic-move! [^File src ^File dst]
  (Files/move (.toPath src) (.toPath dst)
              (into-array CopyOption [StandardCopyOption/ATOMIC_MOVE
                                      StandardCopyOption/REPLACE_EXISTING]))
  (when-let [parent (.getParentFile dst)]
    (fsync-dir! parent)))

(defn- run-bounded
  "Runs `(f x)` for each `x` in `xs` with at most `n` worker threads, returning
  results in the order of `xs`. Stops starting new work on the first error and
  rethrows the underlying cause."
  [n f xs]
  (let [xs (vec xs)]
    (if (empty? xs)
      []
      (let [workers (min (long n) (count xs))
            pool (Executors/newFixedThreadPool workers)
            err (AtomicReference. nil)]
        (try
          (let [futs (mapv (fn [x]
                             (.submit pool
                                      ^java.util.concurrent.Callable
                                      (fn []
                                        (when-let [e (.get err)]
                                          (throw e))
                                        (try
                                          (f x)
                                          (catch Throwable t
                                            (.compareAndSet err nil t)
                                            (throw t))))))
                           xs)]
            (mapv (fn [^Future fut]
                    (try
                      (.get fut)
                      (catch java.util.concurrent.ExecutionException ee
                        (throw (or (.getCause ee) ee)))))
                  futs))
          (finally
            (.shutdownNow pool)))))))

;; ------------------------------------------------------- framed chunk files

(defn- write-frame! [^DataOutputStream dos ^long tag ^bytes payload]
  (.writeByte dos (int tag))
  (.writeInt dos (alength payload))
  (.write dos payload))

(defn- write-record-frame! [^DataOutputStream dos ^long offset ^bytes payload]
  (.writeByte dos (int tag-record))
  (.writeLong dos offset)
  (.writeInt dos (alength payload))
  (.write dos payload))

(defn- read-exact! [^DataInputStream dis ^long n]
  (when (neg? n)
    (throw (ex-info "corrupt frame length" {:reason :file-corrupt :length n})))
  (let [buf (byte-array n)]
    (.readFully dis buf)
    buf))

(defn- skip-exact! [^DataInputStream dis ^long n ^bytes scratch]
  (when (neg? n)
    (throw (ex-info "corrupt frame length" {:reason :file-corrupt :length n})))
  (loop [left n]
    (when (pos? left)
      (let [chunk (int (min left (alength scratch)))]
        (.readFully dis scratch 0 chunk)
        (recur (- left chunk))))))

(defn- read-magic-and-header! [^DataInputStream dis ^File file]
  (let [magic (byte-array (alength ^bytes magic-bytes))]
    (try
      (.readFully dis magic)
      (catch EOFException _
        (throw (ex-info "file is truncated or not a depot copy chunk"
                        {:reason :file-corrupt :file (str file)}))))
    (when-not (Arrays/equals ^bytes magic ^bytes magic-bytes)
      (throw (ex-info "file does not have a valid depot copy header"
                      {:reason :file-corrupt :file (str file)})))
    (let [tag (.readUnsignedByte dis)]
      (when-not (= tag tag-header)
        (throw (ex-info "chunk file missing header frame"
                        {:reason :file-corrupt :file (str file) :tag tag})))
      (let [len (.readInt dis)
            header (nippy/thaw (read-exact! dis len))]
        (when-not (and (map? header) (= format-version (:format header)))
          (throw (ex-info "chunk file header is malformed"
                          {:reason :file-corrupt :file (str file) :header header})))
        header))))

(defn- peek-chunk-header
  "Reads only the magic and header frame of a chunk file. Returns nil if the
  file cannot be read or is not a valid chunk file."
  [^File file]
  (try
    (with-open [fis (FileInputStream. file)
                bis (BufferedInputStream. fis 4096)
                dis (DataInputStream. bis)]
      (read-magic-and-header! dis file))
    (catch Throwable _ nil)))

(defn- verify-chunk-file!
  "Streams a chunk file once to verify its size, SHA-256 digest, header
  metadata, contiguous offsets, trailer, and EOF. Never thaws record values."
  [^File file {:keys [from to size sha256]} expected-store-id expected-module depot-name p first-file?]
  (when-not (and (.exists file) (.isFile file))
    (throw (ex-info "a file listed in manifest.edn is missing"
                    {:reason :file-missing :file (str file) :depot depot-name :partition p})))
  (let [actual-size (.length file)]
    (when-not (= actual-size (long size))
      (throw (ex-info "a file's size does not match manifest.edn"
                      {:reason :file-size-mismatch :file (str file)
                       :expected size :actual actual-size}))))
  (let [md (MessageDigest/getInstance "SHA-256")
        scratch (byte-array 65536)]
    (with-open [fis (FileInputStream. file)
                dig (DigestInputStream. fis md)
                bis (BufferedInputStream. dig 65536)
                dis (DataInputStream. bis)]
      (let [header (try
                     (read-magic-and-header! dis file)
                     (catch clojure.lang.ExceptionInfo e (throw e))
                     (catch Throwable t
                       (throw (ex-info "failed reading chunk header"
                                       {:reason :file-corrupt :file (str file)} t))))]
        (when (or (not= expected-store-id (:store-id header))
                  (not= expected-module (:module header))
                  (not= depot-name (:depot header))
                  (not (int? (:partition header)))
                  (not= (long p) (long (:partition header))))
          (throw (ex-info "file belongs to another store, depot or partition"
                          {:reason :file-of-another-store :file (str file)
                           :expected {:store-id expected-store-id :module expected-module
                                      :depot depot-name :partition p}
                           :actual (select-keys header [:store-id :module :depot :partition])})))
        (when (or (not (int? (:from header)))
                  (not= (long from) (long (:from header))))
          (throw (ex-info "chunk file header offset does not match manifest.edn"
                          {:reason (if first-file? :first-file-offset-mismatch :file-header-mismatch)
                           :file (str file) :expected from :actual (:from header)})))
        (loop [expected-offset (long from)
               seen 0]
          (let [tag (try (.readUnsignedByte dis)
                         (catch EOFException _
                           (throw (ex-info "chunk file ended before trailer"
                                           {:reason :file-corrupt :file (str file)}))))]
            (cond
              (= tag tag-record)
              (let [off (try (.readLong dis)
                             (catch EOFException _
                               (throw (ex-info "chunk file truncated in record header"
                                               {:reason :file-corrupt :file (str file)}))))
                    len (try (.readInt dis)
                             (catch EOFException _
                               (throw (ex-info "chunk file truncated in record length"
                                               {:reason :file-corrupt :file (str file)}))))]
                (when-not (= off expected-offset)
                  (throw (ex-info "chunk record offset does not match expected sequence"
                                  {:reason (if (and first-file? (zero? seen))
                                             :first-file-offset-mismatch
                                             :file-corrupt)
                                   :file (str file) :expected expected-offset :actual off})))
                (try
                  (skip-exact! dis len scratch)
                  (catch EOFException _
                    (throw (ex-info "chunk file truncated in record body"
                                    {:reason :file-corrupt :file (str file) :offset off}))))
                (recur (inc expected-offset) (inc seen)))

              (= tag tag-trailer)
              (let [len (.readInt dis)
                    trailer (try (nippy/thaw (read-exact! dis len))
                                 (catch Throwable t
                                   (throw (ex-info "chunk trailer is corrupt"
                                                   {:reason :file-corrupt :file (str file)} t))))]
                (when (or (not (map? trailer))
                          (not (int? (:to trailer)))
                          (not (int? (:count trailer)))
                          (not= (long to) (long (:to trailer)))
                          (not= (- (long to) (long from)) (long (:count trailer)))
                          (not= seen (long (:count trailer))))
                  (throw (ex-info "chunk trailer does not match manifest.edn"
                                  {:reason :file-corrupt :file (str file)
                                   :expected {:to to :count (- (long to) (long from))}
                                   :actual (assoc (if (map? trailer) trailer {:raw trailer}) :seen seen)})))
                (when-not (= -1 (.read dis))
                  (throw (ex-info "chunk file has unexpected trailing bytes"
                                  {:reason :file-corrupt :file (str file)}))))

              :else
              (throw (ex-info "unknown frame tag in chunk file"
                              {:reason :file-corrupt :file (str file) :tag tag})))))))
    (let [actual-sha (hex-of (.digest md))]
      (when-not (= actual-sha sha256)
        (throw (ex-info "file digest does not match manifest.edn"
                        {:reason :file-digest-mismatch :file (str file)
                         :expected sha256 :actual actual-sha}))))))

(defn- stream-chunk-records!
  "Streams records from one verified chunk file, invoking `(f offset thing)`
  one record at a time so at most one record is thawed in memory."
  [^File file f]
  (with-open [fis (FileInputStream. file)
              bis (BufferedInputStream. fis 65536)
              dis (DataInputStream. bis)]
    (read-magic-and-header! dis file)
    (loop []
      (let [tag (.readUnsignedByte dis)]
        (cond
          (= tag tag-record)
          (let [off (.readLong dis)
                len (.readInt dis)
                thing (nippy/thaw (read-exact! dis len))]
            (f off thing)
            (recur))

          (= tag tag-trailer)
          (let [len (.readInt dis)]
            (read-exact! dis len)
            nil)

          :else
          (throw (ex-info "unknown frame tag in chunk file"
                          {:reason :file-corrupt :file (str file) :tag tag})))))))

(defn- lazy-file-records
  "Returns a lazy sequence of `[offset thing]` from a chunk file, closing the
  underlying stream once the trailer is read or on error."
  [^File file]
  (let [fis (FileInputStream. file)
        bis (BufferedInputStream. fis 65536)
        dis (DataInputStream. bis)
        close! (fn [] (try (.close dis) (catch Throwable _ nil)))]
    (try
      (read-magic-and-header! dis file)
      (letfn [(step []
                (lazy-seq
                  (let [tag (try (.readUnsignedByte dis)
                                 (catch Throwable t (close!) (throw t)))]
                    (cond
                      (= tag tag-record)
                      (let [item (try
                                   (let [off (.readLong dis)
                                         len (.readInt dis)
                                         thing (nippy/thaw (read-exact! dis len))]
                                     [off thing])
                                   (catch Throwable t (close!) (throw t)))]
                        (cons item (step)))

                      (= tag tag-trailer)
                      (do (close!) nil)

                      :else
                      (do (close!)
                          (throw (ex-info "unknown frame tag in chunk file"
                                          {:reason :file-corrupt :file (str file) :tag tag})))))))]
        (step))
      (catch Throwable t
        (close!)
        (throw t)))))

;; ------------------------------------------------------- manifest read/write

(defn- read-manifest [^File dir]
  (let [mf (manifest-file dir)]
    (when-not (.exists dir)
      (throw (ex-info "copy folder does not exist"
                      {:reason :copy-folder-missing :dir (str dir)})))
    (when-not (.isDirectory dir)
      (throw (ex-info "copy path is not a directory"
                      {:reason :copy-folder-not-a-directory :dir (str dir)})))
    (when-not (and (.exists mf) (.isFile mf))
      (throw (ex-info "copy folder has no manifest.edn (incomplete or not a copy)"
                      {:reason :manifest-missing :dir (str dir)})))
    (let [m (try (edn/read-string (slurp mf))
                 (catch Throwable t
                   (throw (ex-info "manifest.edn could not be read"
                                   {:reason :manifest-malformed :file (str mf)} t))))]
      (when-not (and (map? m)
                     (= format-version (:format m))
                     (map? (:store m))
                     (string? (get-in m [:store :id]))
                     (string? (get-in m [:store :module]))
                     (map? (get-in m [:store :partitions]))
                     (map? (:depots m)))
        (throw (ex-info "manifest.edn is malformed"
                        {:reason :manifest-malformed :file (str mf)})))
      m)))

(defn- write-manifest! [^File dir manifest]
  (.mkdirs dir)
  (let [mf (manifest-file dir)
        tmp (io/file dir (str manifest-name ".tmp"))
        bytes (.getBytes (str (pr-str manifest) "\n") StandardCharsets/UTF_8)]
    (with-open [fos (FileOutputStream. tmp)]
      (.write fos bytes)
      (.flush fos)
      (.sync (.getFD fos)))
    (atomic-move! tmp mf)))

;; -------------------------------------------------------------- verification

(defn- check-manifest-structure!
  ([^File dir manifest expected-module]
   (check-manifest-structure! dir manifest expected-module depots))
  ([^File dir manifest expected-module expected-depots]
   (let [store-info (:store manifest)
         mod-name (:module store-info)]
     (when (and expected-module (not= expected-module mod-name))
       (throw (ex-info "copy is of another store module"
                       {:reason :copy-of-another-store
                        :expected expected-module :actual mod-name})))
     (doseq [depot-name expected-depots]
       (let [dinfo (get-in manifest [:depots depot-name])
             declared-n (get-in store-info [:partitions depot-name])]
         (when-not (map? dinfo)
           (throw (ex-info "manifest.edn is missing a required depot"
                           {:reason :depot-missing :depot depot-name})))
         (let [n (:num-partitions dinfo)
               parts (:partitions dinfo)]
           (when-not (and (int? n) (pos? (long n)) (= n declared-n) (map? parts))
             (throw (ex-info "manifest.edn has invalid partition metadata"
                             {:reason :manifest-malformed :depot depot-name})))
           ;; Refuse extra numeric partition directories from another store
           (let [ddir (depot-dir dir depot-name)]
             (when-not (.isDirectory ddir)
               (throw (ex-info "depot directory is missing"
                               {:reason :partition-missing :depot depot-name :dir (str ddir)})))
             (doseq [^File child (.listFiles ddir)
                     :when (.isDirectory child)
                     :let [nm (.getName child)]
                     :when (re-matches #"\d+" nm)
                     :let [idx (parse-long nm)]
                     :when (>= idx (long n))]
               (throw (ex-info "copy folder contains an extra partition directory not in manifest.edn"
                               {:reason :file-of-another-store :depot depot-name :partition idx :dir (str child)}))))
           ;; Check every declared partition 0..(n-1)
           (doseq [p (range n)]
             (let [pinfo (get parts p)]
               (when-not (map? pinfo)
                 (throw (ex-info "manifest.edn is missing a partition"
                                 {:reason :partition-missing :depot depot-name :partition p})))
               (let [pdir (folder dir depot-name p)]
                 (when-not (.isDirectory pdir)
                   (throw (ex-info "partition directory is missing on disk"
                                   {:reason :partition-missing :depot depot-name :partition p :dir (str pdir)})))
                 (let [{:keys [start end files]} pinfo]
                   (when-not (and (int? start) (int? end) (<= 0 (long start) (long end)) (sequential? files))
                     (throw (ex-info "partition offsets in manifest.edn are malformed"
                                     {:reason :manifest-malformed :depot depot-name :partition p})))
                   (if (= (long start) (long end))
                     (when (seq files)
                       (throw (ex-info "empty partition lists files in manifest.edn"
                                       {:reason :manifest-malformed :depot depot-name :partition p})))
                     (do
                       (when (empty? files)
                         (throw (ex-info "non-empty partition has no files in manifest.edn"
                                         {:reason :file-missing :depot depot-name :partition p})))
                       (when-not (= (long start) (long (:from (first files))))
                         (throw (ex-info "first file does not begin at the partition's start offset"
                                         {:reason :first-file-offset-mismatch :depot depot-name :partition p
                                          :expected start :actual (:from (first files))})))
                       (doseq [[a b] (partition 2 1 files)
                               :when (not= (long (:to a)) (long (:from b)))]
                         (throw (ex-info "the copy has a hole between chunk files"
                                         {:reason :copy-has-a-hole :depot depot-name :partition p
                                          :between [(:name a) (:name b)]})))
                       (when-not (= (long end) (long (:to (last files))))
                         (throw (ex-info "last file does not reach the partition's end offset"
                                         {:reason :last-file-offset-mismatch :depot depot-name :partition p
                                          :expected end :actual (:to (last files))}))))))))))))
     manifest)))

(defn verify-copy!
  "Validates a copy folder completely against `manifest.edn` before any append
  or read: folder, manifest, every depot and partition, every file's size,
  SHA-256 digest, internal header and offsets, and any stray chunk file from
  another store. Returns the verified manifest."
  ([dir] (verify-copy! dir nil depots))
  ([dir expected-module] (verify-copy! dir expected-module depots))
  ([dir expected-module expected-depots]
   (let [dir (io/file dir)
         manifest (read-manifest dir)
         _ (check-manifest-structure! dir manifest expected-module expected-depots)
         store-id (get-in manifest [:store :id])
         mod-name (get-in manifest [:store :module])]
     (doseq [depot-name expected-depots
             :let [dinfo (get-in manifest [:depots depot-name])]
             p (range (:num-partitions dinfo))
             :let [{:keys [end files]} (get-in dinfo [:partitions p])
                   pdir (folder dir depot-name p)
                   listed (set (map :name files))]]
       ;; Verify every listed file
       (doseq [[idx entry] (map-indexed vector files)
               :let [f (io/file pdir (:name entry))]]
         (verify-chunk-file! f entry store-id mod-name depot-name p (zero? idx)))
       ;; Check any unlisted numeric chunk files in the partition dir:
       ;; uncommitted tail chunks from an interrupted copy of the SAME store
       ;; are ignored (so the committed manifest snapshot restores cleanly);
       ;; any chunk belonging to ANOTHER store or unreadable is refused.
       (doseq [^File child (.listFiles pdir)
               :when (.isFile child)
               :let [nm (.getName child)]
               :when (re-matches #"\d{19}-\d{19}" nm)
               :when (not (contains? listed nm))]
         (let [hdr (peek-chunk-header child)]
           (when (or (nil? hdr)
                     (not= store-id (:store-id hdr))
                     (not= mod-name (:module hdr))
                     (not= depot-name (:depot hdr))
                     (not (int? (:partition hdr)))
                     (not= (long p) (long (:partition hdr)))
                     (not (int? (:from hdr)))
                     (< (long (:from hdr)) (long end)))
             (throw (ex-info "copy folder contains a chunk file of another store"
                             {:reason :file-of-another-store :file (str child)
                              :depot depot-name :partition p}))))))
     manifest)))

;; ---------------------------------------------------------------------- copy

(defn- verify-same-store-for-incremental!
  "Checks that the live cluster matches an existing `manifest.edn` before
  appending any incremental chunk files."
  [^File dir manifest module-name depot-names depot-handles depot-meta]
  (check-manifest-structure! dir manifest module-name depot-names)
  ;; Verify existing files are still present with expected sizes
  (doseq [depot-name depot-names
          :let [dinfo (get-in manifest [:depots depot-name])]
          p (range (:num-partitions dinfo))
          :let [pdir (folder dir depot-name p)]
          {:keys [name size]} (get-in dinfo [:partitions p :files])
          :let [f (io/file pdir name)]]
    (when-not (and (.exists f) (.isFile f))
      (throw (ex-info "existing copy is missing a file; refusing incremental copy"
                      {:reason :file-missing :file (str f)})))
    (when-not (= (.length f) (long size))
      (throw (ex-info "existing copy has a changed file size; refusing incremental copy"
                      {:reason :file-size-mismatch :file (str f) :expected size :actual (.length f)}))))
  ;; Verify partition counts match
  (doseq [depot-name depot-names
          :let [live-n (:num-partitions (get depot-meta depot-name))
                man-n (get-in manifest [:depots depot-name :num-partitions])]]
    (when-not (= (long live-n) (long man-n))
      (throw (ex-info "the folder holds a copy of another store (different partition count)"
                      {:reason :copy-of-another-store :depot depot-name
                       :copy-partitions man-n :store-partitions live-n}))))
  ;; Verify live depot offsets and anchor/tail record digests on every previously non-empty partition
  (let [checks (for [depot-name depot-names
                     :let [dinfo (get-in manifest [:depots depot-name])
                           live-parts (:parts (get depot-meta depot-name))]
                     p (range (:num-partitions dinfo))
                     :let [prev (get-in dinfo [:partitions p])
                           {:keys [start-offset end-offset]} (nth live-parts p)]]
                 [depot-name p prev start-offset end-offset])]
    (run-bounded
      max-concurrent-partitions
      (fn [[depot-name p prev live-start live-end]]
        (let [prev-start (long (:start prev))
              prev-end (long (:end prev))
              depot (get depot-handles depot-name)]
          (when (or (< prev-end (long live-start)) (> prev-end (long live-end)))
            (throw (ex-info "the folder holds a copy of another store (offsets incompatible)"
                            {:reason :copy-of-another-store :depot depot-name :partition p
                             :copied-to prev-end :depot-from live-start :depot-to live-end})))
          (when (> prev-end prev-start)
            (when (>= prev-start (long live-start))
              (let [recs (rama/foreign-depot-read depot p prev-start (inc prev-start))]
                (when (or (not= 1 (count recs))
                          (not= (:anchor-sha256 prev) (sha256-bytes (nippy/freeze (first recs)))))
                  (throw (ex-info "the folder holds a copy of another store (start anchor mismatch)"
                                  {:reason :copy-of-another-store :depot depot-name :partition p
                                   :offset prev-start})))))
            (let [tail-off (dec prev-end)]
              (when (>= tail-off (long live-start))
                (let [recs (rama/foreign-depot-read depot p tail-off (inc tail-off))]
                  (when (or (not= 1 (count recs))
                            (not= (:tail-sha256 prev) (sha256-bytes (nippy/freeze (first recs)))))
                    (throw (ex-info "the folder holds a copy of another store (tail anchor mismatch)"
                                    {:reason :copy-of-another-store :depot depot-name :partition p
                                     :offset tail-off})))))))))
      checks)))

(defn- write-one-chunk!
  "Streams records from `depot` partition `p` starting at `from` up to `to`,
  stopping after at least one record once `max-file-bytes` is reached. Uses
  adaptive byte-bounded `foreign-depot-read` batches so neither the worker nor
  this JVM holds large batches in memory. Returns
  `{:entry file-entry :next-offset pos :first-sha ... :last-sha ... :batch-size ...}`."
  [^File pdir store-id module-name depot-name depot p from to init-batch]
  (.mkdirs pdir)
  (let [from (long from)
        to (long to)
        init-batch (long init-batch)
        part-file (io/file pdir (format "%019d.part" from))
        header {:format format-version
                :store-id store-id
                :module module-name
                :depot depot-name
                :partition (long p)
                :from from}
        header-bytes (nippy/freeze header)
        md (MessageDigest/getInstance "SHA-256")
        res (with-open [fos (FileOutputStream. part-file)
                        dig (DigestOutputStream. fos md)
                        bos (BufferedOutputStream. dig 65536)
                        dos (DataOutputStream. bos)]
              (.write dos ^bytes magic-bytes)
              (write-frame! dos tag-header header-bytes)
              (loop [pos from
                     batch-sz (max 1 (min (long max-read-count) init-batch))
                     written-bytes (+ (alength ^bytes magic-bytes) 5 (alength ^bytes header-bytes))
                     written-count 0
                     first-sha nil
                     last-sha nil]
                (if (or (>= pos to) (and (pos? written-count) (>= written-bytes (long max-file-bytes))))
                  (let [trailer-bytes (nippy/freeze {:to pos :count written-count})]
                    (write-frame! dos tag-trailer trailer-bytes)
                    (.flush dos)
                    (.flush bos)
                    (.flush fos)
                    (.sync (.getFD fos))
                    {:next-offset pos
                     :count written-count
                     :first-sha first-sha
                     :last-sha last-sha
                     :batch-size batch-sz})
                  (let [ask (min (- to pos) batch-sz)
                        batch-end (+ pos ask)
                        recs (vec (rama/foreign-depot-read depot p pos batch-end))]
                    (when (not= (count recs) ask)
                      (throw (ex-info "the depot gave another number of things than asked"
                                      {:reason :depot-read-short :depot depot-name :partition p
                                       :from pos :to batch-end :got (count recs)})))
                    (let [[n-bytes f-sha l-sha]
                          (reduce (fn [[acc-b f-s _l-s] [idx rec]]
                                    (let [off (+ pos (long idx))
                                          bs (nippy/freeze rec)
                                          sha (when (or (and (nil? f-s) (= off from))
                                                        (= off (dec to))
                                                        (>= (+ written-bytes acc-b 13 (alength bs)) (long max-file-bytes)))
                                                (sha256-bytes bs))]
                                      (write-record-frame! dos off bs)
                                      [(+ acc-b 13 (alength bs))
                                       (or f-s sha)
                                       (or sha (when (= off (dec batch-end)) (sha256-bytes bs)))]))
                                  [0 first-sha last-sha]
                                  (map-indexed vector recs))
                          ;; Compute adaptive next batch size bounded by target-read-bytes
                          avg (max 1 (quot n-bytes (max 1 (count recs))))
                          target-n (max 1 (min (long max-read-count) (quot (long target-read-bytes) avg)))
                          next-batch (if (> target-n batch-sz)
                                       (min target-n (* 2 batch-sz))
                                       target-n)]
                      (recur batch-end
                             next-batch
                             (+ written-bytes n-bytes)
                             (+ written-count (count recs))
                             f-sha
                             l-sha))))))
        chunk-to (long (:next-offset res))
        fname (format "%019d-%019d" from chunk-to)
        final-file (io/file pdir fname)
        sha (hex-of (.digest md))]
    (atomic-move! part-file final-file)
    {:entry {:name fname
             :from from
             :to chunk-to
             :size (.length final-file)
             :sha256 sha}
     :next-offset chunk-to
     :first-sha (:first-sha res)
     :last-sha (:last-sha res)
     :batch-size (:batch-size res)}))

(defn- copy-partition!
  [^File dir store-id module-name depot-name depot p prev-pinfo live-start live-end]
  (let [live-start (long live-start)
        live-end (long live-end)
        pdir (folder dir depot-name p)
        _ (.mkdirs pdir)
        prev-start (if prev-pinfo (long (:start prev-pinfo)) live-start)
        prev-end (if prev-pinfo (long (:end prev-pinfo)) live-start)
        prev-files (if prev-pinfo (vec (:files prev-pinfo)) [])]
    (when (or (< prev-end live-start) (> prev-end live-end))
      (throw (ex-info "the copy is not of this depot"
                      {:reason :copy-of-another-store :depot depot-name :partition p
                       :copied-to prev-end :depot-from live-start :depot-to live-end})))
    (loop [pos prev-end
           batch-sz 1
           files prev-files
           anchor-sha (:anchor-sha256 prev-pinfo)
           tail-sha (:tail-sha256 prev-pinfo)]
      (if (< pos live-end)
        (let [{:keys [entry next-offset first-sha last-sha batch-size]}
              (write-one-chunk! pdir store-id module-name depot-name depot p pos live-end batch-sz)]
          (recur (long next-offset)
                 (long batch-size)
                 (conj files entry)
                 (or anchor-sha first-sha)
                 last-sha))
        {:copied (- live-end prev-end)
         :pinfo {:start prev-start
                 :end live-end
                 :anchor-sha256 anchor-sha
                 :tail-sha256 tail-sha
                 :files files}}))))

(defn- copy-depots!
  [cluster module-name dir expected-depots opts]
  (let [{:keys [in-order between-depots]}
        (if (map? opts) opts {:in-order opts})
        in-order (vec (or in-order expected-depots))]
    (when-not (= (set in-order) (set expected-depots))
      (throw (ex-info "a copy must cover all module depots"
                      {:reason :incomplete-depot-list :in-order in-order :depots expected-depots})))
    (let [dir (io/file dir)
          _ (when (and (.exists dir) (not (.isDirectory dir)))
              (throw (ex-info "copy path is not a directory"
                              {:reason :copy-folder-not-a-directory :dir (str dir)})))
          existing-entries (when (.exists dir) (seq (.list dir)))
          mf (manifest-file dir)
          prev-manifest (cond
                          (and (.exists mf) (.isFile mf)) (read-manifest dir)
                          existing-entries
                          (throw (ex-info "folder is not empty and has no manifest.edn"
                                          {:reason :folder-not-a-copy :dir (str dir)}))
                          :else nil)
          store-id (if prev-manifest (get-in prev-manifest [:store :id]) (str (UUID/randomUUID)))
          depot-handles (into {} (for [d in-order] [d (rama/foreign-depot cluster module-name d)]))
          meta-of (fn [d]
                    (let [h (get depot-handles d)
                          n (:num-partitions (rama/foreign-object-info h))
                          parts (mapv #(rama/foreign-depot-partition-info h %) (range n))]
                      {:num-partitions n :parts parts}))
          _ (when prev-manifest
              (let [check-meta (into {} (for [d in-order] [d (meta-of d)]))]
                (verify-same-store-for-incremental! dir prev-manifest module-name in-order depot-handles check-meta)))
          copy-one-depot!
          (fn [d]
            (let [{:keys [num-partitions parts]} (meta-of d)
                  h (get depot-handles d)
                  prev-parts (when prev-manifest (get-in prev-manifest [:depots d :partitions]))
                  results (run-bounded
                            max-concurrent-partitions
                            (fn [p]
                              (let [{:keys [start-offset end-offset]} (nth parts p)]
                                [p (copy-partition! dir store-id module-name d h p
                                                    (when prev-parts (get prev-parts p))
                                                    start-offset end-offset)]))
                            (range num-partitions))]
              {:copied (reduce + 0 (map (comp :copied second) results))
               :dinfo {:num-partitions num-partitions
                       :partitions (into (sorted-map) (map (fn [[p r]] [p (:pinfo r)]) results))}}))
          by-depot (loop [remaining in-order
                          acc {}]
                     (if-let [[d & more] (seq remaining)]
                       (let [r (copy-one-depot! d)]
                         (when (and (seq more) between-depots) (between-depots))
                         (recur more (assoc acc d r)))
                       acc))
          new-manifest {:format format-version
                        :store {:id store-id
                                :module module-name
                                :partitions (into {} (for [[d r] by-depot] [d (:num-partitions (:dinfo r))]))}
                        :depots (into {} (for [[d r] by-depot] [d (:dinfo r)]))}]
      (write-manifest! dir new-manifest)
      (into {} (for [d in-order] [d (:copied (get by-depot d))])))))

(defn copy!
  "Writes into `dir` what the store's two depots hold and it does not, then
  writes `manifest.edn` last and in one move. Gives how many things it wrote
  of each depot.

  The optional 4th argument may be an order vector of both depots or a map
  `{:in-order [...] :between-depots fn}` (used only by tests demonstrating the
  wrong-order hazard)."
  ([cluster module-name dir] (copy! cluster module-name dir depots))
  ([cluster module-name dir opts]
   (copy-depots! cluster module-name dir depots opts)))

(defn copy-auth!
  "Writes into `dir` what Auth's four depots hold and it does not (in reverse
  causal order: `*root-events`, `*asks`, `*enters`, `*invites`), then writes
  `manifest.edn` last and in one move."
  ([cluster dir] (copy-auth! cluster auth-module-name dir))
  ([cluster module-name dir]
   (require 'softland.auth.schema)
   (copy-depots! cluster module-name dir auth-depots auth-depots)))

;; -------------------------------------------------------------------- copied

(defn copied
  "The things of one depot in a verified copy: one lazy streaming sequence for
  each partition, in partition order."
  [dir depot]
  (let [dir (io/file dir)
        manifest (verify-copy! dir nil)
        dinfo (get-in manifest [:depots depot])]
    (when-not dinfo
      (throw (ex-info "unknown depot in copy" {:reason :depot-missing :depot depot})))
    (mapv (fn [p]
            (let [pdir (folder dir depot p)
                  files (get-in dinfo [:partitions p :files])]
              (mapcat (fn [{:keys [name]}]
                        (map second (lazy-file-records (io/file pdir name))))
                      files)))
          (range (:num-partitions dinfo)))))

;; ------------------------------------------------------------------ put-back

(defn- wait-until
  [timeout-ms pred]
  (let [deadline (+ (System/currentTimeMillis) (long timeout-ms))]
    (loop []
      (let [v (try (pred) (catch Throwable _ nil))]
        (if v
          v
          (when (< (System/currentTimeMillis) deadline)
            (Thread/sleep 100)
            (recur)))))))

(defn- answered-or-unheld?
  "True when `act-id` on `lane` has either a normal answer in `answer-by-act-id`
  or a `[:refused-unheld]` row in `runs-ps` (e.g. `:value-too-large-for-the-store`
  or `:act-too-large-for-the-store`, which by design writes no `$$ids` entry)."
  [q-ans runs-ps lane act-id]
  (or (some? (rama/foreign-invoke-query q-ans lane act-id))
      (boolean
        (some #(= act-id (:act-id %))
              (rama/foreign-select
                [(path/keypath (rkeys/under-lane lane [:refused-unheld])) path/MAP-VALS]
                runs-ps
                {:pkey lane})))))

(defn- wait-microbatch-caught-up!
  [cluster module-name mb-depot last-base-act timeout-ms]
  (let [n (:num-partitions (rama/foreign-object-info mb-depot))
        expected-ends (mapv #(:end-offset (rama/foreign-depot-partition-info mb-depot %)) (range n))]
    (when (some pos? expected-ends)
      (or (wait-until
            timeout-ms
            (fn []
              (let [info (rama/microbatch-depot-info cluster module-name "microbatch-gate")
                    parts (get-in info [module-name "*microbatch-depot"])]
                (and parts
                     (every? (fn [p]
                               (let [exp (long (nth expected-ends p))
                                     sources (vals (get parts p))]
                                 (and (seq sources)
                                      (every? #(and (:end-offset %) (>= (long (:end-offset %)) exp)) sources))))
                             (range n))))))
          (throw (ex-info "microbatch-gate did not finish processing restored base depot before timeout"
                          {:reason :microbatch-gate-not-caught-up
                           :expected-ends expected-ends
                           :info (try (rama/microbatch-depot-info cluster module-name "microbatch-gate")
                                      (catch Throwable _ nil))})))
      ;; Verify last non-stray base act has an answer (or refused-unheld row)
      (when-let [[lane act-id] last-base-act]
        (let [q-ans (rama/foreign-query cluster module-name "answer-by-act-id")
              runs-ps (rama/foreign-pstate cluster module-name "$$microbatch-runs")]
          (or (wait-until timeout-ms #(answered-or-unheld? q-ans runs-ps lane act-id))
              (throw (ex-info "restored base act still has no answer after microbatch-gate caught up"
                              {:reason :microbatch-gate-not-caught-up :lane lane :act-id act-id})))))
      ;; Verify $$copy on every task has caught up to the base point
      (let [q-door (rama/foreign-query cluster module-name "door-read")
            pkeys (vec (rtest/gen-hashing-index-keys n))]
        (or (wait-until
              timeout-ms
              (fn []
                (let [pts (mapv #(:base-point (rama/foreign-invoke-query q-door %)) pkeys)]
                  (and (every? some? pts) (apply = pts)))))
            (throw (ex-info "task copies of the base point did not converge across all tasks"
                            {:reason :base-copy-not-converged})))))))

(defn- wait-streaming-caught-up!
  [cluster module-name st-depot lane-lasts timeout-ms]
  (let [n (:num-partitions (rama/foreign-object-info st-depot))
        q-ans (rama/foreign-query cluster module-name "answer-by-act-id")
        runs-ps (rama/foreign-pstate cluster module-name "$$streaming-runs")
        waiting-ps (rama/foreign-pstate cluster module-name "$$streaming-waiting")
        waiting-lanes-ps (rama/foreign-pstate cluster module-name "$$streaming-waiting-lanes")
        pkeys (vec (rtest/gen-hashing-index-keys n))]
    ;; 1. Every lane's last non-stray act must have an answer (or refused-unheld row)
    (doseq [[lane act-id] lane-lasts]
      (or (wait-until timeout-ms #(answered-or-unheld? q-ans runs-ps lane act-id))
          (throw (ex-info "streaming-gate did not finish judging a restored lane before timeout"
                          {:reason :streaming-gate-not-caught-up :lane lane :act-id act-id}))))
    ;; 2. Nothing may remain waiting on any task
    (or (wait-until
          timeout-ms
          (fn []
            (every? (fn [pk]
                      (and (empty? (rama/foreign-select [path/ALL] waiting-ps {:pkey pk}))
                           (empty? (rama/foreign-select [(path/keypath "lanes") path/ALL] waiting-lanes-ps {:pkey pk}))))
                    pkeys)))
        (let [still-waiting (into []
                                  (mapcat (fn [pk]
                                            (map first (rama/foreign-select [(path/keypath "lanes") path/ALL] waiting-lanes-ps {:pkey pk}))))
                                  pkeys)]
          (throw (ex-info "restored acts remain waiting in $$streaming-waiting after timeout"
                          {:reason :acts-still-waiting :waiting-lanes still-waiting}))))))

(defn- real-cluster? [cluster]
  (instance? ClusterManagerBase cluster))

(defn- wait-timeout-ms []
  (if-let [s (System/getenv "STORE_PUT_BACK_WAIT_MS")]
    (parse-long s)
    default-wait-timeout-ms))

(defn put-back!
  "Verifies the copy completely, checks that both depots of the target store
  are empty, appends the base's depot and waits for `microbatch-gate` to finish
  judging it, then appends the lanes' depot and waits for `streaming-gate` to
  finish judging every lane with nothing left waiting. Gives how many things it
  appended to each depot."
  [cluster module-name dir]
  (let [dir (io/file dir)
        manifest (verify-copy! dir module-name)
        depot-handles (into {} (for [d (reverse depots)] [d (rama/foreign-depot cluster module-name d)]))]
    ;; Check BOTH depots are empty across ALL partitions BEFORE appending anything
    (doseq [depot-name (reverse depots)
            :let [depot (get depot-handles depot-name)]
            p (range (:num-partitions (rama/foreign-object-info depot)))
            :let [{:keys [end-offset]} (rama/foreign-depot-partition-info depot p)]
            :when (pos? (long end-offset))]
      (throw (ex-info "the store is not empty: nothing was put back into either depot"
                      {:reason :store-not-empty :depot depot-name :partition p :holds end-offset})))
    (let [timeout-ms (wait-timeout-ms)
          append-depot!
          (fn [depot-name stream?]
            (let [depot (get depot-handles depot-name)
                  dinfo (get-in manifest [:depots depot-name])
                  n (:num-partitions dinfo)
                  lane-lasts (ConcurrentHashMap.)
                  counts (run-bounded
                           max-concurrent-partitions
                           (fn [p]
                             (let [{:keys [end files]} (get-in dinfo [:partitions p])
                                   pdir (folder dir depot-name p)
                                   last-off (dec (long end))
                                   c (volatile! 0)]
                               (doseq [{:keys [name]} files]
                                 (stream-chunk-records!
                                   (io/file pdir name)
                                   (fn [off thing]
                                     (let [expected-depot (if stream? :streaming :microbatch)
                                           stray? (or (some? (declaration/stray-reason thing))
                                                      (not= expected-depot (additions/depot-at-making (:lane thing))))
                                           ack (if (and stream? (or stray? (= (long off) last-off)))
                                                 :ack
                                                 :append-ack)]
                                       (rama/foreign-append! depot thing ack)
                                       (when-not stray?
                                         (.put lane-lasts (:lane thing) (:act-id thing)))
                                       (vswap! c inc)))))
                               @c))
                           (range n))]
              {:count (reduce + 0 counts)
               :lane-lasts (into {} lane-lasts)}))
          mb-res (append-depot! "*microbatch-depot" false)
          _ (when (real-cluster? cluster)
              (wait-microbatch-caught-up! cluster module-name
                                          (get depot-handles "*microbatch-depot")
                                          (first (:lane-lasts mb-res))
                                          timeout-ms))
          st-res (append-depot! "*streaming-depot" true)
          _ (when (real-cluster? cluster)
              (wait-streaming-caught-up! cluster module-name
                                         (get depot-handles "*streaming-depot")
                                         (:lane-lasts st-res)
                                         timeout-ms))]
      {"*microbatch-depot" (:count mb-res)
       "*streaming-depot" (:count st-res)})))

;; ------------------------------------------------------------ auth put-back

(def ^:private auth-event-ranks
  "Causal tie-breaker for Auth depot records sharing the exact same `:at`
  millisecond. Within one `(depot, partition)` stream, offset order is always
  preserved by a monotone effective timestamp."
  {"InviteEvent"         10
   "EnterEvent"          20
   "OwnLaneRefusedEvent" 30
   "OwnLaneMadeEvent"    31
   "MakeActorEvent"      32
   "BeginSignInEvent"    33
   "ReplaceSecretEvent"  34
   "AskEvent"            40
   "AnswerAskEvent"      50
   "OpenSessionEvent"    60
   "CloseSessionEvent"   70
   "EndSignInEvent"      71
   "EndActorEvent"       72
   "TakeBackEvent"       80
   "UnlinkEvent"         81})

(defn- auth-event-rank ^long [thing]
  (long (get auth-event-ranks (when thing (.getSimpleName (class thing))) 99)))

(defn- auth-event-at ^long [thing]
  (if (and (map? thing) (integer? (:at thing)))
    (long (:at thing))
    0))

(defn- open-partition-cursor
  "Opens a mutable streaming cursor over the chunk files of one partition.
  Holds at most one chunk file open at a time and closes it automatically on
  EOF or when `close!` is invoked."
  [^File pdir files]
  (let [remaining (atom (seq files))
        cur-dis (atom nil)
        cur-file (atom nil)
        last-eff-at (atom Long/MIN_VALUE)
        close-cur! (fn []
                     (when-let [^DataInputStream d @cur-dis]
                       (reset! cur-dis nil)
                       (reset! cur-file nil)
                       (try (.close d) (catch Throwable _ nil))))
        open-next! (fn []
                     (close-cur!)
                     (when-let [[{:keys [name]} & more] (seq @remaining)]
                       (reset! remaining more)
                       (let [f (io/file pdir name)
                             dis (DataInputStream. (BufferedInputStream. (FileInputStream. f) 65536))]
                         (try
                           (read-magic-and-header! dis f)
                           (reset! cur-dis dis)
                           (reset! cur-file f)
                           true
                           (catch Throwable t
                             (try (.close dis) (catch Throwable _ nil))
                             (throw t))))))]
    {:next! (fn []
              (loop []
                (if-let [^DataInputStream dis @cur-dis]
                  (let [tag (.readUnsignedByte dis)]
                    (cond
                      (= tag tag-record)
                      (let [off (.readLong dis)
                            len (.readInt dis)
                            thing (nippy/thaw (read-exact! dis len))
                            raw-at (auth-event-at thing)
                            eff-at (if (= @last-eff-at Long/MIN_VALUE)
                                     raw-at
                                     (max (long @last-eff-at) raw-at))]
                        (reset! last-eff-at eff-at)
                        {:offset off :thing thing :eff-at eff-at :rank (auth-event-rank thing)})

                      (= tag tag-trailer)
                      (let [len (.readInt dis)]
                        (read-exact! dis len)
                        (close-cur!)
                        (recur))

                      :else
                      (do (close-cur!)
                          (throw (ex-info "unknown frame tag in chunk file"
                                          {:reason :file-corrupt :file (str @cur-file) :tag tag})))))
                  (when (open-next!)
                    (recur)))))
     :close! close-cur!}))

(defn verify-auth-copy!
  "Validates an Auth copy folder completely against `manifest.edn`."
  ([dir] (verify-auth-copy! dir auth-module-name))
  ([dir module-name]
   (verify-copy! dir module-name auth-depots)))

(defn put-back-auth!
  "Verifies an Auth copy completely, checks that all four depots of the target
  Auth module are empty, and replays every record in monotone `:at` / causal
  event-rank order via a streaming k-way merge with `:ack` on every append.
  Because Auth's stream topology returns `ack-return>` only after all cross-task
  hops commit and reads no wall clock, replay rebuilds identical Auth PStates."
  ([cluster dir] (put-back-auth! cluster auth-module-name dir))
  ([cluster module-name dir]
   (require 'softland.auth.schema)
   (let [dir (io/file dir)
         manifest (verify-auth-copy! dir module-name)
         replay-depots ["*invites" "*enters" "*root-events" "*asks"]
         depot-handles (into {} (for [d replay-depots] [d (rama/foreign-depot cluster module-name d)]))]
     ;; Check ALL four Auth depots are empty across all partitions BEFORE appending anything
     (doseq [depot-name replay-depots
             :let [depot (get depot-handles depot-name)]
             p (range (:num-partitions (rama/foreign-object-info depot)))
             :let [{:keys [end-offset]} (rama/foreign-depot-partition-info depot p)]
             :when (pos? (long end-offset))]
       (throw (ex-info "Auth is not empty: nothing was put back into any Auth depot"
                       {:reason :store-not-empty :depot depot-name :partition p :holds end-offset})))
     (let [cursors (atom [])
           counts (into {} (for [d replay-depots] [d (volatile! 0)]))
           cmp (reify Comparator
                 (compare [_ a b]
                   (let [c (Long/compare (long (:eff-at a)) (long (:eff-at b)))]
                     (if-not (zero? c) c
                       (let [c (Long/compare (long (:rank a)) (long (:rank b)))]
                         (if-not (zero? c) c
                           (let [c (Long/compare (long (:depot-idx a)) (long (:depot-idx b)))]
                             (if-not (zero? c) c
                               (let [c (Long/compare (long (:partition a)) (long (:partition b)))]
                                 (if-not (zero? c) c
                                   (Long/compare (long (:offset a)) (long (:offset b)))))))))))))
           pq (PriorityQueue. 128 cmp)]
       (try
         (doseq [[didx depot-name] (map-indexed vector replay-depots)
                 :let [dinfo (get-in manifest [:depots depot-name])]
                 p (range (:num-partitions dinfo))
                 :let [files (get-in dinfo [:partitions p :files])]
                 :when (seq files)]
           (let [cursor (open-partition-cursor (folder dir depot-name p) files)]
             (swap! cursors conj cursor)
             (when-let [item ((:next! cursor))]
               (.add pq (assoc item :depot depot-name :depot-idx didx :partition p :cursor cursor)))))
         (while (not (.isEmpty pq))
           (let [{:keys [depot thing depot-idx partition cursor]} (.poll pq)]
             (rama/foreign-append! (get depot-handles depot) thing :ack)
             (vswap! (get counts depot) inc)
             (when-let [nxt ((:next! cursor))]
               (.add pq (assoc nxt :depot depot :depot-idx depot-idx :partition partition :cursor cursor)))))
         (into {} (for [d replay-depots] [d @(get counts d)]))
         (finally
           (doseq [{:keys [close!]} @cursors]
             (try (close!) (catch Throwable _ nil)))))))))

(defn -main
  "`copy <folder>`, `put-back <folder>`, `copy-auth <folder>`, or
  `put-back-auth <folder>`, against the conductor on this machine."
  [& args]
  (let [ok (try
             (when-not (= 2 (count args))
               (throw (ex-info "usage: softland.store.depots-copy copy|put-back|copy-auth|put-back-auth <folder>"
                               {:reason :bad-args :args (vec args)})))
             (let [[what dir] args
                   run! (case what
                          "copy" #(copy! % store-module-name dir)
                          "put-back" #(put-back! % store-module-name dir)
                          "copy-auth" #(copy-auth! % auth-module-name dir)
                          "put-back-auth" #(put-back-auth! % auth-module-name dir)
                          (throw (ex-info (str "unknown command: " what " (expected copy, put-back, copy-auth or put-back-auth)")
                                          {:reason :unknown-command :command what})))]
               (with-open [cluster (rama/open-cluster-manager {"conductor.host" "localhost"})]
                 (let [began (System/currentTimeMillis)
                       res (run! cluster)]
                   (println what
                            (str/join ", " (for [[depot n] res] (str n " things of " depot)))
                            "in" (- (System/currentTimeMillis) began) "ms")
                   true)))
             (catch Throwable t
               (binding [*out* *err*]
                 (println (str "depots-copy failed: " (ex-message t)
                               (when-let [d (ex-data t)] (str " " (pr-str d))))))
               false)
             (finally
               (shutdown-agents)))]
    (when-not ok
      (System/exit 1))))

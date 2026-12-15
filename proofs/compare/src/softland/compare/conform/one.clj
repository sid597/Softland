(ns softland.compare.conform.one
  "One build against the machine, from the build's own worktree as it stands:

    proofs/compare/run build <B|C|D|E|F> <path of the build's worktree> [SEED]

  Copies the files that `builds.edn` names for that build from the given
  worktree (the files as they are on disk, committed or not) to
  `proofs/compare/out/<X>/`, loads them in place of run 2's copies, and runs
  that build's sentence of level 1 (3 to 7) on the seed (20261215 if none is
  given). It prints PASSED or FAILED with the differences by cause, and writes
  nothing outside `proofs/compare/out/<X>/` (the run script keeps the printout
  there as `run.txt`), so the five builders can run it at once. The other
  builds' namespaces, which the harness loads too, come from run 2's copies
  under `proofs/compare/out/builds/`. Nothing of a build is loaded before its
  files are copied: this namespace requires no build."
  (:require [clojure.edn :as edn]
            [clojure.java.io :as io]
            [clojure.string :as str])
  (:import [java.security MessageDigest]))

(defn- sha256 [^java.io.File f]
  (let [md (MessageDigest/getInstance "SHA-256")]
    (apply str (map #(format "%02x" %) (.digest md (java.nio.file.Files/readAllBytes (.toPath f)))))))

(defn -main [x path & [seed]]
  (let [x (str/upper-case (or x ""))
        seed (or (some-> seed parse-long) 20261215)
        entry (get (edn/read-string (slurp "proofs/compare/builds.edn")) (keyword x))]
    (when-not (and entry path (.isDirectory (io/file path)))
      (binding [*out* *err*]
        (println "usage: proofs/compare/run build <B|C|D|E|F> <path of the build's worktree> [SEED]"))
      (System/exit 2))
    (println (str "build " x " from " (.getCanonicalPath (io/file path)) " as it stands, into proofs/compare/out/" x "/:"))
    (doseq [[p h] (:files entry)
            :let [src (io/file path p) dst (io/file "proofs/compare/out" x p)]]
      (when-not (.isFile src)
        (binding [*out* *err*] (println (str "no file " src)))
        (System/exit 2))
      (io/make-parents dst)
      (io/copy src dst)
      (println (str "  " p (if (= h (sha256 dst)) "  (as at run 2's commit)" "  (changed since run 2's commit)"))))
    (let [one-build (requiring-resolve 'softland.compare.conform.main/one-build)
          ok? (one-build x seed)]
      (shutdown-agents)
      (System/exit (if ok? 0 1)))))

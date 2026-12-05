(in-ns 'x1.b3.two-writers)
(def rundir "/home/user/Softland/src/proposal/code-in-softland-2026-12-05/runs/two-writers")
(.mkdirs (io/file rundir))
(binding [*print-length* nil *print-level* nil]
  (spit (str rundir "/runs.edn")
        (with-out-str
          (println ";; builder 3: each case and setting as the run gave it; file texts are in scratch/b3/trees/<case>-<setting>/")
          (println (pr-str {:base (:lane (:base @state)) :import (:import @state) :file the-file}))
          (doseq [r @results] (println (pr-str (dissoc r :file-text :file-text-12 :file-text-21))))
          (println (pr-str {:once-replace-base-fact (dissoc once :said) :said (:said once)}))))
  (spit (str rundir "/git.edn")
        (with-out-str (doseq [g git-results] (println (pr-str (dissoc g :merged-text)))))))
(doseq [g git-results] (spit (str scratch "/git/case-" (:case g) "-merged.clj") (:merged-text g)))
(println (.length (io/file rundir "runs.edn")))

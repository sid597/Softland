(in-ns 'x1.b3.two-writers)
(println (dissoc (bring-out! (ctx) [(:lane (:base @state))] "base-only") :file-text))
(println (core/compare! (str scratch "/trees/base-only") git/subject ["src-store" "test-store" "deps.edn"]))

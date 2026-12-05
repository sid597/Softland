(in-ns 'x1.b3.two-writers)
(println (update-vals (core/compare! (str scratch "/trees/base-only") git/subject ["src-store" "test-store" "deps.edn"]) count))

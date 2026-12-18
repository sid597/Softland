# Store verification

[Store source entry](../src-store/README.md).

This tree holds the checks of the store's code. What each one is about, and what
none of them reaches, is in [softland/store/](softland/store/README.md).

A check prints its sentence after `PASSED` or `FAILED`. Most then run the same
check with its rule broken, which must fail: a check that passes either way says
nothing. A run exits with a status that is not zero when anything failed.

From the repository root, with Clojure alone:

```sh
clojure -M:store -m softland.store.act-proof          # and door, stands, voices, editions,
                                                      # allowed, intents, cover-fence, seam,
                                                      # pins, read-path-pure
```

On Rama's in-process cluster, one at a time on a machine, behind one lock:

```sh
flock src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock \
  clojure -M:store-module -m softland.store.gates-proof   # and second-run, weight, read-path
```

In another worktree the lock's path is the main tree's, `/mnt/data/projects/Softland/…`.

Against the Lean, with brief G's harness, for a seed and a number of acts:

```sh
clojure -Sdeps '{:aliases {:cmp {:extra-paths ["proofs/compare/src"]}}}' \
  -M:store:cmp -m softland.store.step-conform 20261215 10000
```

No check starts a browser, connects to anything outside its process or calls a
provider. A cluster proof launches the module in its own JVM and closes it.

# Relations of "kept" (cut C's edges, no store) — done

"kept" (the nine trees and `deps.edn`) brought out of git at `26937a0e`
with `git archive` into `/tmp/claude-0/s/224808294213/scratchpad/b2/kept-git`,
and clj-kondo 2025.06.05's analysis run over its Clojure as a library
(var definitions, var usages, namespace usages, Java class usages). Run
5 Dec 19:42 UTC, 14 s. Made again with (repository root):

```sh
clojure -Sdeps '{:aliases {:x1 {:replace-paths ["src-store" "src-wire" "src-command" "test-runtime" "src/proposal/code-in-softland-2026-12-05/src"] :replace-deps {org.clojure/clojure {:mvn/version "1.12.4"} rewrite-clj/rewrite-clj {:mvn/version "1.1.47"} clj-kondo/clj-kondo {:mvn/version "2025.06.05"}} :jvm-opts ["-Xmx3g"]}}}' -M:x1 -m x1.b2.relations
```

The edges: `/tmp/claude-0/s/224808294213/scratchpad/shared/edges.edn`
(6.5 MB, so not in the repository): 567 `:requires` edges then 30,133
`:uses` edges, in the shape of builder 2's brief. `summary.edn` here holds
the numbers below.

## What the run printed

- var definitions found: 2,930. clj-kondo's own findings (lint warnings,
  not used): 511.
- `:uses` edges (distinct pairs: definition that uses, thing used): 30,133,
  standing for 70,109 uses. Of those, at the top level (outside any
  definition, no `:var`): 693 edges, 3,854 uses.
- `:requires` edges: 567, of which 435 point at a namespace in "kept".
- Java class usages (counted, not made into edges): 2,596, of 228 classes.

Where the uses point (uses / distinct edges):

| | all of "kept" | from "kept source" only |
|---|---|---|
| inside "kept" | 28,762 (41.0%) / 11,081 | 3,343 (20.8%) |
| `clojure.core` | 38,265 (54.6%) / 17,960 | 10,645 (66.3%) |
| other `clojure.*` | 577 (0.8%) / 242 | 73 (0.5%) |
| Rama (`com.rpl.*`) | 2,353 (3.4%) / 746 | 1,940 (12.1%) |
| other libraries | 95 (0.1%) / 67 | 48 (0.3%) |
| Softland outside "kept" | 57 (0.1%) / 37 | 7 |
| total | 70,109 / 30,133 | 16,056 |

Guess 6 (60% or more of uses point outside the subject): over all of
"kept", 59.0% of uses without Java and 60.4% with the 2,596 Java class
usages counted as uses; 63.2% of distinct edges. Over "kept source" alone,
79.2% of uses point outside. Borderline on the whole, clearly true on the
source (the tests use the source a great deal, which pulls the share in).

The twenty definitions of "kept source" that the most definitions use
(distinct using definitions / uses):

| # | definition | file | used by | uses |
|---|---|---|---|---|
| 1 | `softland.store.door.declaration/time-part` | src-store/…/door/declaration.clj | 70 | 132 |
| 2 | `softland.store.record.rows/place-key` | src-store/…/record/rows.clj | 70 | 133 |
| 3 | `softland.store.door.declaration/id-text` | src-store/…/door/declaration.clj | 41 | 62 |
| 4 | `softland.wire.words/could-not` | src-wire/…/words.clj | 40 | 80 |
| 5 | `softland.store.gate.chain/place` | src-store/…/gate/chain.clj | 37 | 95 |
| 6 | `softland.store.record.rows/held-permission` | src-store/…/record/rows.clj | 36 | 55 |
| 7 | `softland.store.record.rows/read-value` | src-store/…/record/rows.clj | 35 | 84 |
| 8 | `softland.auth.client/Client` | src-auth/…/client.clj | 34 | 39 |
| 9 | `softland.command.client/say` | src-command/…/client.clj | 34 | 50 |
| 10 | `softland.runtime.seam/Seam` | src-runtime/…/seam.clj | 32 | 32 |
| 11 | `softland.store.record.rows/answer-key` | src-store/…/record/rows.clj | 31 | 41 |
| 12 | `softland.runtime.seam/Caller` | src-runtime/…/seam.clj | 28 | 28 |
| 13 | `softland.wire.frame/read-one` | src-wire/…/frame.clj | 27 | 44 |
| 14 | `softland.store.gate.first-act/depot-at-making` | src-store/…/gate/first_act.clj | 27 | 28 |
| 15 | `softland.store.door.declaration/permission-key` | src-store/…/door/declaration.clj | 27 | 30 |
| 16 | `softland.store.door.digest/hex-of` | src-store/…/door/digest.clj | 26 | 88 |
| 17 | `softland.store.door.declaration/check` | src-store/…/door/declaration.clj | 26 | 58 |
| 18 | `softland.store.read-path/ReadPath` | src-store/…/read_path.clj | 25 | 25 |
| 19 | `softland.wire.frame/write` | src-wire/…/frame.clj | 22 | 26 |
| 20 | `softland.store.read-path.words/word` | src-store/…/read_path/words.clj | 20 | 37 |

The list is in `summary.edn`.

## Read in source, and judged

- A use's `:from :row` is the row of the definition (looked up from
  clj-kondo's var definitions by namespace and name), not of the use, so
  that it meets a part's `:row` of cut B. All 29,440 edges with a `:var`
  found their definition's row.
- `:to :path`/`:row` are given only when the thing used is defined in
  "kept"; `:requires :to :path` only when the namespace is defined there.
- What clj-kondo cannot see: names bound inside Rama's dataflow (`*x`
  variables, `<<sources` segments) are not var usages, so the Rama share
  counts the Rama vars called, not the dataflow's own wiring; Java
  interop calls on instances are not usages (only class usages, counted
  apart). `Client`, `Seam`, `Caller`, `ReadPath` are protocols or
  records: their uses are uses of the type's name.

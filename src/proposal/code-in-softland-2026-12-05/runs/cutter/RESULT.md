# The Clojure cutter, checked on the subject commit

`x1.cut.clojure/parts` (`src/x1/cut/clojure.clj`), over every `.clj`,
`.cljc`, `.cljs` and `.edn` file tracked at `26937a0e`, each read with
`git show 26937a0e:<path>`.

Made again with (from the repository root; the launcher is the classpath of
`bin/x1` plus clj-kondo, and runs any main namespace):

```sh
clojure -Sdeps '{:aliases {:x1 {:replace-paths ["src-store" "src-wire" "src-command" "test-runtime" "src/proposal/code-in-softland-2026-12-05/src"] :replace-deps {org.clojure/clojure {:mvn/version "1.12.4"} rewrite-clj/rewrite-clj {:mvn/version "1.1.47"}} :jvm-opts ["-Xmx3g"]}}}' -M:x1 -m x1.b2.cutter-check
```

It writes `summary.edn` here (all numbers below are from it; run, 5 Dec
19:38 UTC, 34 s wall).

## What the run printed

| | |
|---|---|
| Clojure and EDN files at the subject commit | 814 |
| cut (parts join back to the file, character for character) | 809 (99.4%) |
| given back as nil | 5 |
| the cutter run twice gives the same parts | 814 of 814 |
| parts | 27,690 |
| gaps | 13,895 |
| forms | 13,795 |
| forms with no name | 727 |
| parts over 65,536 bytes as the store counts a value | 2 |

The five files given back as nil, with the parser's word (rewrite-clj 1.1.47):

| file | parser's word |
|---|---|
| `src/proposal/first-maker-2026-10-14/runs/walk-act-maps.edn` | `[line 225, col 49] Invalid keyword: src-store/softland/store/gate/stamp.clj.` |
| `src/proposal/rig-2026-09-25/src/rig/bench/lock_slice.clj` | `Invalid symbol: byte/1.` |
| `src/proposal/rig-2026-09-25/src/rig/store/locks.clj` | `Invalid symbol: byte/1.` |
| `src/proposal/rig-2026-09-25/src/rig/store/micro.clj` | `Invalid symbol: byte/1.` |
| `src/proposal/rig-2026-09-25/src/rig/store/promote.clj` | `Invalid symbol: byte/1.` |

None is in "kept". `byte/1` is Clojure 1.12's array class symbol, which this
rewrite-clj does not read; the keyword is one that the Clojure reader itself
also refuses. So: the lossless reader reads 809 of 814 (99.4%), against the
procedure's guess 2 (at least 98%).

The two parts over the limit are both in "kept" (`test-store`): the
single top-level map of `test-store/softland/store/run_again_fixture/tables.edn`
(379,123 bytes) and of `.../acts.edn` (125,682 bytes). They go to `:chunk`
in cut B. The largest form of code is `run!` in
`test-runtime/softland/runtime/checks.clj` at 64,053 bytes, under the limit
by 1,483 bytes. Guess 1 ("at most five single top-level forms in all Clojure
files over the limit") holds: two, and both are data, not code.

Forms by kind: `summary.edn`, `:forms-by-kind` (67 kinds). The largest:
`:defn` 4,821, `:defn-` 3,987, `:def` 2,278, `:deftest` 867, `:ns` 552,
`:map` 313, `:defonce` 191, `:println` 130, `:defrecord` 122, `:defmodule` 73.
Forms with no name are those that define nothing: by kind in
`:forms-no-name-by-kind` (most are `:map` 313, `:println` 130, `:let` 41,
`:require` 33, `:doseq` 28). No form whose head begins `def`, and no `ns`,
is without a name.

## Read in source, and judged

- The rule for a name (judgment, in the code): `ns` names the namespace;
  `defmethod` the name, a space, the dispatch value's text; `declare` the
  names with a space; any head that begins `def` the second element with
  metadata passed over; anything else nil. So `deftest`, `defmodule`,
  `deframaop` and `defspec` have names; `s/def`-style qualified heads count
  as `:def`.
- A top-level head symbol that the store cannot read as a keyword becomes
  `:form`; none occurred in this commit.
- Rows are counted from the joined texts, so a part's `:row` is exact
  whatever the parser's own positions say.

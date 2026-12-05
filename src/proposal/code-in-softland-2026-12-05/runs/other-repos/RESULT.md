# Where the changes go, in six other repositories (builder 6, no store)

Builder 4's count (`runs/change-rate/RESULT.md`) run over six public Clojure
repositories, chosen by the orchestrator: `ring-clojure/ring`,
`next-jdbc` (its owner is a person, so named here by the repository alone), `babashka/sci`, `metosin/malli`,
`clj-kondo/clj-kondo`, `penpot/penpot`. All six were had; none of the spares
was needed.

## How it was made (what was run)

Getting them. `mcp__claude-code-remote__add_repo` (access "read"), one call
each, answered `status "read_available"` for all six: "it is a public
repository and this session's git proxy serves anonymous git reads
(clone/fetch) of public GitHub repositories directly. Nothing was attached to
the session." Each was cloned into its own folder,
`/tmp/claude-0/s/224808294213/scratchpad/b6/repos/<name>`, with
`GIT_LFS_SKIP_SMUDGE=1 git clone --no-checkout --shallow-since=2024-12-01 --single-branch https://github.com/<owner>/<name> <name>`.
`--no-checkout`: no file of a clone is on disk as a file; nothing in a clone was
run or built; the program reads git objects (`git -C <clone> rev-list`,
`diff-tree`, `show`, `ls-tree`) and parses texts with rewrite-clj, evaluating
nothing.

| repository | default branch | HEAD | first-parent commits in the clone |
|---|---|---|---|
| ring | master | `5f745bbc` (2026-11-10) | 60 |
| next-jdbc | develop | `606f6e25` (2026-12-05) | 163 |
| sci | master | `bf985d64` (2026-12-05) | 360 |
| malli | master | `caf916cb` (2026-12-05) | 130 |
| clj-kondo | master | `e806fed5` (2026-12-05) | 204 |
| penpot | develop | `c69e5841` (2026-12-05) | 3,947 |

Made again with, from the repository root, one JVM at a time (`-Xmx2g`):

```sh
for n in ring next-jdbc sci malli clj-kondo penpot; do
  clojure -Sdeps '{:aliases {:x1 {:replace-paths ["src-store" "src-wire" "src-command" "test-runtime" "src/proposal/code-in-softland-2026-12-05/src"] :replace-deps {org.clojure/clojure {:mvn/version "1.12.4"} rewrite-clj/rewrite-clj {:mvn/version "1.1.47"}} :jvm-opts ["-Xmx2g"]}}}' \
    -M:x1 -m x1.b6.other-repos $n /tmp/claude-0/s/224808294213/scratchpad/b6/repos/$n
done
# the variant row: clj-kondo with its corpus/ folder also out
clojure -Sdeps '<as above>' -M:x1 -m x1.b6.other-repos clj-kondo /tmp/claude-0/s/224808294213/scratchpad/b6/repos/clj-kondo 300 --also-out corpus --tag no-corpus
python3 -I src/proposal/code-in-softland-2026-12-05/src/x1/b6/summarize.py ring next-jdbc sci malli clj-kondo clj-kondo-no-corpus penpot
```

The first writes, per repository, `runs/other-repos/<tag>/run.edn` (commits
taken with date, merge or not, files and rows; files left out; the stock by
class, its folders, its bytes; the folders the rule put out) and, in scratch
(`/tmp/claude-0/s/224808294213/scratchpad/b6/out/<tag>/`), `changes.tsv`
(one row per changed, added or removed part, builder 4's columns),
`files.tsv` and `written.tsv` (section 9's grains per commit). Penpot's
`changes.tsv` has 8,018 rows; these stay in scratch. Every table below is
printed by `summarize.py`, pasted unchanged. Control: next-jdbc run twice gave
the three TSVs with the same MD5 (`b9ba6752…`, `3372a99a…`, `2d0d660a…`).

Code: `src/x1/b6/other_repos.clj`, `src/x1/b6/summarize.py`. The first calls
builder 4's functions unchanged (`x1.b4.change-rate/file-rows`, `renames`,
`commit-info`, `parent-present?`, `class-of`, `text-at`, `row-keys`;
`x1.b4.written/grains`, `diff-added-bytes`), and through them builder 4's
pairing, its docstring / comments / code test, the cutter `x1.cut.clojure/parts`
and pass E's sort `x1.b2.sort/classify`. It points `x1.git/repo` at the
clone. The second follows builder 4's `summarize.py` (sections 2, 3, 9),
shortened; no file of builder 4's was changed. One hand edit: in the two
clj-kondo `run.edn`, a folder named after a person is written
`src/pod/<a person's handle, left out>`; the program writes the real path.

What differs from builder 4 (read in my source):

- **Scope:** every `.clj`, `.cljc`, `.cljs` file with no folder in its path
  named `test`, `tests`, `dev`, `examples`, `docs` or `resources`, at any
  depth (so `ring-core/test/...` and `src/malli/dev/...` are out). Build files
  at a repository's root or a module's (`project.clj`, `build.clj`) are in, as
  are `.clj-kondo/` hooks, `script/`, `bench/`, and clj-kondo's `corpus/`.
  Each repository's folders, taken and put out, are listed in its section.
- **History:** `git rev-list --first-parent HEAD`, newest first; the most
  recent 300 commits that change a file of the scope, each against its first
  parent. A commit whose first parent is not in the clone (the shallow
  boundary) is not taken and the walk ends there: builder 4 held its first
  commit against the empty tree, which here would count a whole repository as
  added. Only penpot reached 300; the others took what the clone since
  2024-12-01 holds.
- **Renames across the scope's edge** (a file moved from `test/` into `src/`)
  count as an add or a delete, as git's pathspec showed them to builder 4.
- **Stock:** the scope at HEAD, by the same cutter and sort.
- Commit subjects are not kept (they can carry user names).

## The table (printed by `summarize.py`; the Softland row is builder 4's, typed from its RESULT.md)

Definitions: "parts in stock" counts every form (wiring and other too).
"Values and tables, share of definitions" is (value + computed value + table)
over (value + computed value + table + computation) in the stock. "Changed
per 100" counts changed parts only (paired, text differs; builder 4's section
2, second table), divided by the class's stock at HEAD. "Docstring only" is
of the changed parts of computation; in brackets, with `defproject` forms
left out (see below). "× diff" is the ratio of sums over the commits that
changed a file that was there before (section 9). † marks a cell whose class
has fewer than ten parts in the stock: no rate worth the name.
| repository | commits | parts in stock | values and tables, share of definitions | changed per 100: computation | values | tables | tables / computation | docstring only, of computation changed | whole files × diff | parts × diff |
|---|---|---|---|---|---|---|---|---|---|---|
| Softland (builder 4) | 96 | 1,226 | 10.3% | 200 | 203 | 607 | 3.04 | 55.4% | 8.17 | 3.54 |
| ring | 45 | 353 | 5.6% | 69 | 0 | 0 † | 0.00 † | 14.7% (2.9%) | 12.37 | 5.96 |
| next-jdbc | 37 | 393 | 7.0% | 17 | 12 † | 0 | 0.00 | 13.6% | 43.92 | 6.04 |
| sci | 262 | 1059 | 4.4% | 118 | 16 | 140 | 1.19 | 0.7% (0.4%) | 36.90 | 8.09 |
| malli | 59 | 1331 | 1.8% | 18 | 0 | 12 † | 0.69 † | 2.8% | 47.14 | 6.48 |
| clj-kondo | 153 | 2821 | 5.5% | 36 | 18 | 117 | 3.22 | 2.9% (0.5%) | 48.03 | 6.48 |
| clj-kondo-no-corpus | 152 | 1949 | 6.0% | 43 | 20 | 117 | 2.71 | 2.9% (0.5%) | 48.22 | 6.50 |
| penpot | 300 | 19588 | 15.5% | 17 | 7 | 20 | 1.20 | 1.7% | 22.30 | 4.70 |

Without the three commits with the most changed parts in each repository:

| repository | commits left out | changed per 100: computation | values | tables | tables / computation | docstring only, of computation changed |
|---|---|---|---|---|---|---|
| Softland (builder 4) | 752feb3c, 9d08cf53, b6c3f5de | 98 | 96 | 450 | 4.60 | 31.8% |
| ring | dc286a8f, 6238fe0e, 75914ca9 | 59 | 0 | 0 † | 0.00 † | 14.8% (3.0%) |
| next-jdbc | 9ed335dc, c89744b0, 3f7e1cd8 | 12 | 12 † | 0 | 0.00 | 18.2% |
| sci | d0de2037, 13c67851, 9c3b7a4f | 79 | 5 | 120 | 1.52 | 1.0% (0.6%) |
| malli | f6642447, c37656c8, 05951278 | 11 | 0 | 12 † | 1.10 † | 4.5% |
| clj-kondo | 2916bd14, 59d7edbe, 0d7cfa5c | 21 | 5 | 87 | 4.07 | 4.9% (0.8%) |
| clj-kondo-no-corpus | 2916bd14, 59d7edbe, 0d7cfa5c | 25 | 5 | 87 | 3.43 | 4.9% (0.8%) |
| penpot | ad8c6c09, dedab94f, f209db91 | 14 | 6 | 18 | 1.30 | 1.9% |

## What a reader must know to doubt these numbers (judgment, from what the runs printed and from source I read)

- **The rule is syntactic, and two of its blind spots move rows.**
  (a) In a `project.clj`, the version string after the project's name passes
  the docstring rule, and each dependency bump is a change of "computation".
  Ring has nine `project.clj` files; their `defproject` forms are 162 of its
  197 changed computation parts. Without them ring's computation changes 13
  per 100, not 69, and its docstring-only share is 2.9%, not 14.7% (I read the
  diff of `6238fe0e`, `ring-core-protocols/project.clj`: `"1.15.5"` to
  `"1.15.6"`, and nothing else). (b) A top-level reader conditional `#?(...)`
  in a `.cljc` file is cut as one part of kind `reader` with no name, and the
  sort calls it `other`, whatever definitions it holds. In sci, `other` is
  348 of 1,059 parts in the stock and 657 of 1,524 changed parts (740 rows of
  kind `reader`): sci's classes see a little over half of its code. Penpot's
  `other` is mostly `export` forms (115) and `reader` (73). Builder 4's
  repository has no `.cljc` and no `project.clj`, so neither touched its row.
- **The windows are not alike.** Ring: 45 commits over twenty months; next-jdbc
  37 over two years; malli 59, every one a merge of a pull request held
  against its first parent, so a pull request counts once however many
  commits it had; sci 262 over two years, no merges; clj-kondo 153 over eight
  months, the oldest (`2916bd14`) a merge whose first parent is the shallow
  boundary, so it holds whatever lay between (248 changed parts, the most);
  penpot 300 commits in seven weeks (2026-10-13 to 2026-12-05), 41 merges.
  Softland: 96 commits in two months. "Per 100 of stock" therefore grows with
  the window: compare the classes within a row (the ratio column), not the
  rows' rates with each other.
- **Small classes.** Tables in the stock: ring 1, malli 8, sci 10, next-jdbc
  12 (none changed), clj-kondo 23, penpot 467. Values: next-jdbc 8. Marked †
  where under ten. Ratios built on 10 to 25 parts (sci, clj-kondo) are a few
  parts each: clj-kondo's 27 table changes are 12 to `default-config` and 9 to
  `clojure-core`.
- **Libraries are not applications.** Five of the six are libraries or tools
  maintained over years; penpot is the one application, and the one with
  the fastest pace (300 commits in seven weeks). None is a store built
  from nothing in two months with agents, as Softland's window is.
- **What is not counted**, as in builder 4: renames with a changed body
  (one removed, one added); edits on a branch below a merge; the size of a
  change (a one-character change and a rewrite weigh one each).
- Left out: files the cutter gave nil for, listed per repository (6 in
  clj-kondo's stock, all `corpus/` files of invalid code made to test the
  linter; 1 in penpot's stock, `backend/src/app/redis.clj`, and 4 sides of
  file changes in its history; 3 in clj-kondo's history). `classify` threw on
  no part.

## What I judge it supports (judgment, not printed by a run)

- **Tables change faster than computation, part for part, in three of the
  four repositories where there are enough tables to say**: clj-kondo 3.2×
  (2.7× without `corpus/`, 4.1× without its three largest commits), sci 1.2×
  (1.5×), penpot 1.2× (1.3×); next-jdbc's twelve tables did not change in 37
  commits. Softland's 3.0× (4.6×) is at the top of that range, not outside it.
  The changes are code (93–100% everywhere) and sit in a few registry or
  config tables (clj-kondo `default-config`, penpot `system-config`,
  `migrations`, `base-shortcuts`).
- **Values at the rate of computation does not hold elsewhere.** Values
  change at 0 to 0.5 times the rate of computation (penpot 0.4, clj-kondo
  0.5, sci 0.1, ring and malli 0), against Softland's 1.0.
- **More than half of the changes to functions being docstring only is
  Softland's alone.** Elsewhere 0.7% to 3% (sci, malli, clj-kondo, penpot) and
  14% in ring and next-jdbc, of which ring's is the `defproject` version
  string (3% without it). Even Softland without its three largest commits
  (32%) is ten times the others.
- **The grain.** Parts would write 4.7 to 8.1 times the diff's bytes
  (Softland 3.5), whole files 12 to 48 times (Softland 8.2). Whole files over
  parts is 2.1 (ring) to 7.4 (clj-kondo), penpot 4.7; Softland's is 2.3. In
  these older, larger files a commit changes a smaller share of each file, so
  the part saves more against the file than it does in Softland.

## Each repository (printed by `summarize.py`)

### ring

Branch `master` at `5f745bbc`; 45 commits taken, dated 2025-03-23 to 2026-11-10; stock: 47 files, 137,183 bytes. Shallow boundary met on the first-parent line: yes, the history stops there. Files the cutter gave nil for: 0 in the history (sides of a file change), 0 in the stock.

Folders taken (Clojure files of the stock by first folder): `ring-core` 29, `ring-devel` 5, `ring-bench` 2, `ring-core-protocols` 2, `ring-jakarta-servlet` 2, `ring-jetty-adapter` 2, `ring-servlet` 2, `ring-websocket-protocols` 2, `(root)` 1.

Put out by the folder rule (Clojure files at HEAD): `ring-core/test` 26, `ring-devel/test` 4, `ring-core-protocols/test` 1, `ring-jakarta-servlet/test` 1, `ring-jetty-adapter/test` 1, `ring-servlet/test` 1.

| class | stock | changed | added (with file) | removed (with file) | changed per 100 of stock | all changes per 100 of stock |
|---|---|---|---|---|---|---|
| wiring | 38 | 7 | 1 (1) | 0 (0) | 18 | 21 |
| value | 16 | 0 | 0 (0) | 0 (0) | 0 | 0 |
| computed-value | 0 | 0 | 0 (0) | 0 (0) | - † | - † |
| table | 1 | 0 | 0 (0) | 0 (0) | 0 † | 0 † |
| computation | 286 | 197 | 7 (3) | 2 (0) | 69 | 72 |
| other | 12 | 5 | 2 (2) | 0 (0) | 42 | 58 |
| **all** | 353 | 209 | 10 | 2 | | |

What the changes were (changed parts only):

| class | changed | docstring only | comments and blank only | code |
|---|---|---|---|---|
| wiring | 7 | 1 (14.3%) | 0 (0.0%) | 6 (85.7%) |
| value | 0 | 0 (-) | 0 (-) | 0 (-) |
| computed-value | 0 | 0 (-) | 0 (-) | 0 (-) |
| table | 0 | 0 (-) | 0 (-) | 0 (-) |
| computation | 197 | 29 (14.7%) | 1 (0.5%) | 167 (84.8%) |
| other | 5 | 0 (0.0%) | 0 (0.0%) | 5 (100.0%) |
| all | 209 | 30 (14.4%) | 1 (0.5%) | 178 (85.2%) |

Changes to parts of class other, by kind: extend-protocol 5, extend 2. (`reader` is a top-level reader conditional `#?(...)`: whatever it holds, the sort calls it other.)

Of these, `defproject` forms (counted as computation): 162 changed, 28 of them docstring only (a version string after the project's name passes the docstring rule). Computation without them: 35 changed, 13 per 100 of the stock less the 9 `project.clj` files' forms.

The three commits with the most changed parts: `dc286a8f` (10), `6238fe0e` (9), `75914ca9` (9), of 209 changed parts in all.

Bytes each grain would write beside the diff (commits that changed a file that was there before: 44; files added whole are counted apart: 1 files, 1,696 bytes; files the cutter gave nil for, left out of the grains: 0):

| grain | sum, bytes | ratio of sums to diff | median of per-commit ratios |
|---|---|---|---|
| diff | 28,899 | 1.00 | 1.00 |
| whole files | 357,433 | 12.37 | 7.07 |
| parts (with gaps) | 172,360 | 5.96 | 6.46 |
| parts, docstring apart | 158,980 | 5.50 | 5.82 |

### next-jdbc

Branch `develop` at `606f6e25`; 37 commits taken, dated 2024-12-11 to 2026-11-27; stock: 27 files, 218,262 bytes. Shallow boundary met on the first-parent line: yes, the history stops there. Files the cutter gave nil for: 0 in the history (sides of a file change), 0 in the stock.

Folders taken (Clojure files of the stock by first folder): `src` 18, `.clj-kondo` 8, `(root)` 1.

Put out by the folder rule (Clojure files at HEAD): `test` 19.

| class | stock | changed | added (with file) | removed (with file) | changed per 100 of stock | all changes per 100 of stock |
|---|---|---|---|---|---|---|
| wiring | 27 | 8 | 8 (8) | 0 (0) | 30 | 59 |
| value | 8 | 1 | 1 (1) | 0 (0) | 12 † | 25 † |
| computed-value | 0 | 0 | 0 (0) | 0 (0) | - † | - † |
| table | 12 | 0 | 3 (3) | 0 (0) | 0 | 25 |
| computation | 265 | 44 | 68 (59) | 6 (1) | 17 | 45 |
| other | 81 | 20 | 5 (1) | 2 (2) | 25 | 33 |
| **all** | 393 | 73 | 85 | 8 | | |

What the changes were (changed parts only):

| class | changed | docstring only | comments and blank only | code |
|---|---|---|---|---|
| wiring | 8 | 2 (25.0%) | 0 (0.0%) | 6 (75.0%) |
| value | 1 | 0 (0.0%) | 0 (0.0%) | 1 (100.0%) |
| computed-value | 0 | 0 (-) | 0 (-) | 0 (-) |
| table | 0 | 0 (-) | 0 (-) | 0 (-) |
| computation | 44 | 6 (13.6%) | 0 (0.0%) | 38 (86.4%) |
| other | 20 | 0 (0.0%) | 0 (0.0%) | 20 (100.0%) |
| all | 73 | 8 (11.0%) | 0 (0.0%) | 65 (89.0%) |

Changes to parts of class other, by kind: extend-protocol 15, comment 4, let 4, fdef 2. (`reader` is a top-level reader conditional `#?(...)`: whatever it holds, the sort calls it other.)

The three commits with the most changed parts: `9ed335dc` (13), `c89744b0` (5), `3f7e1cd8` (4), of 73 changed parts in all.

Bytes each grain would write beside the diff (commits that changed a file that was there before: 36; files added whole are counted apart: 8 files, 33,466 bytes; files the cutter gave nil for, left out of the grains: 0):

| grain | sum, bytes | ratio of sums to diff | median of per-commit ratios |
|---|---|---|---|
| diff | 15,766 | 1.00 | 1.00 |
| whole files | 692,495 | 43.92 | 25.14 |
| parts (with gaps) | 95,194 | 6.04 | 5.87 |
| parts, docstring apart | 69,767 | 4.43 | 4.51 |

### sci

Branch `master` at `bf985d64`; 262 commits taken, dated 2024-12-10 to 2026-12-05; stock: 58 files, 766,648 bytes. Shallow boundary met on the first-parent line: yes, the history stops there. Files the cutter gave nil for: 0 in the history (sides of a file change), 0 in the stock.

Folders taken (Clojure files of the stock by first folder): `src` 46, `script` 4, `(root)` 2, `bench` 2, `libsci` 2, `.clj-kondo` 1, `types` 1.

Put out by the folder rule (Clojure files at HEAD): `test` 41, `examples` 6, `dev` 1, `resources` 1.

| class | stock | changed | added (with file) | removed (with file) | changed per 100 of stock | all changes per 100 of stock |
|---|---|---|---|---|---|---|
| wiring | 53 | 109 | 5 (5) | 2 (2) | 206 | 219 |
| value | 19 | 3 | 12 (12) | 1 (1) | 16 | 84 |
| computed-value | 0 | 0 | 0 (0) | 0 (0) | - † | - † |
| table | 10 | 14 | 4 (2) | 2 (0) | 140 | 200 |
| computation | 629 | 741 | 170 (77) | 52 (3) | 118 | 153 |
| other | 348 | 657 | 185 (18) | 35 (0) | 189 | 252 |
| **all** | 1059 | 1524 | 376 | 92 | | |

What the changes were (changed parts only):

| class | changed | docstring only | comments and blank only | code |
|---|---|---|---|---|
| wiring | 109 | 1 (0.9%) | 0 (0.0%) | 108 (99.1%) |
| value | 3 | 0 (0.0%) | 0 (0.0%) | 3 (100.0%) |
| computed-value | 0 | 0 (-) | 0 (-) | 0 (-) |
| table | 14 | 0 (0.0%) | 1 (7.1%) | 13 (92.9%) |
| computation | 741 | 5 (0.7%) | 14 (1.9%) | 722 (97.4%) |
| other | 657 | 0 (0.0%) | 4 (0.6%) | 653 (99.4%) |
| all | 1524 | 6 (0.4%) | 19 (1.2%) | 1499 (98.4%) |

Changes to parts of class other, by kind: reader 740, deftime 50, usetime 48, vreset! 11. (`reader` is a top-level reader conditional `#?(...)`: whatever it holds, the sort calls it other.)

Of these, `defproject` forms (counted as computation): 21 changed, 2 of them docstring only (a version string after the project's name passes the docstring rule). Computation without them: 720 changed, 115 per 100 of the stock less the 2 `project.clj` files' forms.

The three commits with the most changed parts: `d0de2037` (311), `13c67851` (74), `9c3b7a4f` (45), of 1524 changed parts in all.

Bytes each grain would write beside the diff (commits that changed a file that was there before: 262; files added whole are counted apart: 6 files, 80,515 bytes; files the cutter gave nil for, left out of the grains: 0):

| grain | sum, bytes | ratio of sums to diff | median of per-commit ratios |
|---|---|---|---|
| diff | 576,056 | 1.00 | 1.00 |
| whole files | 21,256,311 | 36.90 | 69.36 |
| parts (with gaps) | 4,659,961 | 8.09 | 9.65 |
| parts, docstring apart | 4,640,604 | 8.06 | 9.42 |

Tables changed (times, path, name): 2 `src/sci/impl/namespaces.cljc` `sci-impl-protocols`; 2 `src/sci/impl/utils.cljc` `ana-macros`; 2 `src/sci/impl/utils.cljc` `special-syms`; 2 `src/sci/impl/namespaces.cljc` `sci-impl-deftype`; 2 `src/sci/interrupt.cljc` `clojure-core`; 1 `script/sync_clojure_destructure_tests.clj` `test-names`; 1 `src/sci/impl/copy_vars.cljc` `inlined-vars`; 1 `src/sci/impl/evaluator.cljc` ``; 1 `src/sci/impl/namespaces.cljc` `sci-impl-records`

### malli

Branch `master` at `caf916cb`; 59 commits taken, dated 2024-12-08 to 2026-12-05; stock: 45 files, 423,859 bytes. Shallow boundary met on the first-parent line: yes, the history stops there. Files the cutter gave nil for: 0 in the history (sides of a file change), 0 in the stock.

Folders taken (Clojure files of the stock by first folder): `src` 31, `app` 6, `perf` 3, `graal-test` 2, `(root)` 1, `test-cherry` 1, `test-sci` 1.

Put out by the folder rule (Clojure files at HEAD): `test` 42, `src/malli/dev` 5, `dev` 1.

| class | stock | changed | added (with file) | removed (with file) | changed per 100 of stock | all changes per 100 of stock |
|---|---|---|---|---|---|---|
| wiring | 45 | 5 | 1 (1) | 0 (0) | 11 | 13 |
| value | 13 | 0 | 2 (0) | 0 (0) | 0 | 15 |
| computed-value | 0 | 0 | 0 (0) | 0 (0) | - † | - † |
| table | 8 | 1 | 0 (0) | 0 (0) | 12 † | 12 † |
| computation | 1173 | 212 | 61 (2) | 15 (0) | 18 | 25 |
| other | 92 | 26 | 9 (0) | 2 (0) | 28 | 40 |
| **all** | 1331 | 244 | 73 | 17 | | |

What the changes were (changed parts only):

| class | changed | docstring only | comments and blank only | code |
|---|---|---|---|---|
| wiring | 5 | 0 (0.0%) | 0 (0.0%) | 5 (100.0%) |
| value | 0 | 0 (-) | 0 (-) | 0 (-) |
| computed-value | 0 | 0 (-) | 0 (-) | 0 (-) |
| table | 1 | 0 (0.0%) | 0 (0.0%) | 1 (100.0%) |
| computation | 212 | 6 (2.8%) | 1 (0.5%) | 205 (96.7%) |
| other | 26 | 0 (0.0%) | 0 (0.0%) | 26 (100.0%) |
| all | 244 | 6 (2.5%) | 1 (0.4%) | 237 (97.1%) |

Changes to parts of class other, by kind: reader 33, extend-type 2, declare 2. (`reader` is a top-level reader conditional `#?(...)`: whatever it holds, the sort calls it other.)

The three commits with the most changed parts: `f6642447` (35), `c37656c8` (25), `05951278` (24), of 244 changed parts in all.

Bytes each grain would write beside the diff (commits that changed a file that was there before: 59; files added whole are counted apart: 1 files, 2,548 bytes; files the cutter gave nil for, left out of the grains: 0):

| grain | sum, bytes | ratio of sums to diff | median of per-commit ratios |
|---|---|---|---|
| diff | 67,904 | 1.00 | 1.00 |
| whole files | 3,200,991 | 47.14 | 49.42 |
| parts (with gaps) | 440,149 | 6.48 | 2.88 |
| parts, docstring apart | 437,898 | 6.45 | 2.64 |

Tables changed (times, path, name): 1 `src/malli/error.cljc` `default-errors`

### clj-kondo

Branch `master` at `e806fed5`; 153 commits taken, dated 2026-03-26 to 2026-12-05; stock: 349 files, 1,254,522 bytes. Shallow boundary met on the first-parent line: yes, the history stops there. Files the cutter gave nil for: 3 in the history (sides of a file change), 6 in the stock (`corpus/invalid_characters.clj`, `corpus/invalid_literals.clj`, `corpus/invalid_symbols/foo.clj`, `corpus/invalid_symbols/foo.cljc`, `corpus/invalid_symbols/foo.cljs`, `corpus/read_error/error.clj`).

Folders taken (Clojure files of the stock by first folder): `corpus` 215, `src` 53, `parser` 28, `inlined` 16, `analysis` 11, `benchmarks` 6, `script` 6, `test-regression` 4, `extract` 3, `.clj-kondo` 2, `(root)` 1, `.circleci` 1, `.sbx` 1, `pod-test` 1, `src-profile` 1.

Put out by the folder rule (Clojure files at HEAD): `test` 114.

| class | stock | changed | added (with file) | removed (with file) | changed per 100 of stock | all changes per 100 of stock |
|---|---|---|---|---|---|---|
| wiring | 356 | 47 | 74 (72) | 5 (5) | 13 | 35 |
| value | 83 | 15 | 19 (5) | 5 (1) | 18 | 47 |
| computed-value | 0 | 0 | 0 (0) | 0 (0) | - † | - † |
| table | 23 | 27 | 6 (1) | 0 (0) | 117 | 143 |
| computation | 1817 | 663 | 442 (167) | 57 (13) | 36 | 64 |
| other | 542 | 8 | 158 (134) | 36 (12) | 1 | 37 |
| **all** | 2821 | 760 | 699 | 103 | | |

What the changes were (changed parts only):

| class | changed | docstring only | comments and blank only | code |
|---|---|---|---|---|
| wiring | 47 | 0 (0.0%) | 0 (0.0%) | 47 (100.0%) |
| value | 15 | 0 (0.0%) | 0 (0.0%) | 15 (100.0%) |
| computed-value | 0 | 0 (-) | 0 (-) | 0 (-) |
| table | 27 | 0 (0.0%) | 0 (0.0%) | 27 (100.0%) |
| computation | 663 | 19 (2.9%) | 25 (3.8%) | 619 (93.4%) |
| other | 8 | 0 (0.0%) | 3 (37.5%) | 5 (62.5%) |
| all | 760 | 19 (2.5%) | 28 (3.7%) | 713 (93.8%) |

Changes to parts of class other, by kind: let 31, token 16, declare 9, require 9. (`reader` is a top-level reader conditional `#?(...)`: whatever it holds, the sort calls it other.)

Of these, `defproject` forms (counted as computation): 27 changed, 16 of them docstring only (a version string after the project's name passes the docstring rule). Computation without them: 636 changed, 35 per 100 of the stock less the 1 `project.clj` files' forms.

The three commits with the most changed parts: `2916bd14` (248), `59d7edbe` (40), `0d7cfa5c` (28), of 760 changed parts in all.

Bytes each grain would write beside the diff (commits that changed a file that was there before: 151; files added whole are counted apart: 81 files, 75,140 bytes; files the cutter gave nil for, left out of the grains: 0):

| grain | sum, bytes | ratio of sums to diff | median of per-commit ratios |
|---|---|---|---|
| diff | 478,116 | 1.00 | 1.00 |
| whole files | 22,961,763 | 48.03 | 77.69 |
| parts (with gaps) | 3,097,672 | 6.48 | 10.28 |
| parts, docstring apart | 3,038,296 | 6.35 | 6.56 |

Tables changed (times, path, name): 12 `src/clj_kondo/impl/config.clj` `default-config`; 9 `src/clj_kondo/impl/types/clojure/core.clj` `clojure-core`; 2 `src/clj_kondo/impl/var_info_gen.clj` `cljs-core-syms`; 1 `src/clj_kondo/impl/var_info_gen.clj` `clojure-core-syms`; 1 `src/clj_kondo/impl/types.clj` `predicate->tag`; 1 `src/clj_kondo/impl/hooks.clj` `api-ns`; 1 `src/clj_kondo/impl/types.clj` `built-in-specs`

### clj-kondo-no-corpus

Branch `master` at `e806fed5`; 152 commits taken, dated 2026-03-26 to 2026-12-05; stock: 134 files, 1,169,139 bytes. Shallow boundary met on the first-parent line: yes, the history stops there. Files the cutter gave nil for: 0 in the history (sides of a file change), 0 in the stock.

Folders taken (Clojure files of the stock by first folder): `src` 53, `parser` 28, `inlined` 16, `analysis` 11, `benchmarks` 6, `script` 6, `test-regression` 4, `extract` 3, `.clj-kondo` 2, `(root)` 1, `.circleci` 1, `.sbx` 1, `pod-test` 1, `src-profile` 1.

Put out by the folder rule (Clojure files at HEAD): `corpus` 215, `test` 114.

| class | stock | changed | added (with file) | removed (with file) | changed per 100 of stock | all changes per 100 of stock |
|---|---|---|---|---|---|---|
| wiring | 123 | 45 | 8 (8) | 1 (1) | 37 | 44 |
| value | 75 | 15 | 16 (2) | 4 (0) | 20 | 47 |
| computed-value | 0 | 0 | 0 (0) | 0 (0) | - † | - † |
| table | 23 | 27 | 6 (1) | 0 (0) | 117 | 143 |
| computation | 1523 | 659 | 334 (64) | 51 (7) | 43 | 69 |
| other | 205 | 8 | 61 (45) | 24 (1) | 4 | 45 |
| **all** | 1949 | 754 | 425 | 80 | | |

What the changes were (changed parts only):

| class | changed | docstring only | comments and blank only | code |
|---|---|---|---|---|
| wiring | 45 | 0 (0.0%) | 0 (0.0%) | 45 (100.0%) |
| value | 15 | 0 (0.0%) | 0 (0.0%) | 15 (100.0%) |
| computed-value | 0 | 0 (-) | 0 (-) | 0 (-) |
| table | 27 | 0 (0.0%) | 0 (0.0%) | 27 (100.0%) |
| computation | 659 | 19 (2.9%) | 25 (3.8%) | 615 (93.3%) |
| other | 8 | 0 (0.0%) | 3 (37.5%) | 5 (62.5%) |
| all | 754 | 19 (2.5%) | 28 (3.7%) | 707 (93.8%) |

Changes to parts of class other, by kind: let 29, require 9, println 9, declare 7. (`reader` is a top-level reader conditional `#?(...)`: whatever it holds, the sort calls it other.)

Of these, `defproject` forms (counted as computation): 27 changed, 16 of them docstring only (a version string after the project's name passes the docstring rule). Computation without them: 632 changed, 42 per 100 of the stock less the 1 `project.clj` files' forms.

The three commits with the most changed parts: `2916bd14` (245), `59d7edbe` (40), `0d7cfa5c` (28), of 754 changed parts in all.

Bytes each grain would write beside the diff (commits that changed a file that was there before: 150; files added whole are counted apart: 15 files, 54,622 bytes; files the cutter gave nil for, left out of the grains: 0):

| grain | sum, bytes | ratio of sums to diff | median of per-commit ratios |
|---|---|---|---|
| diff | 476,064 | 1.00 | 1.00 |
| whole files | 22,957,297 | 48.22 | 77.77 |
| parts (with gaps) | 3,094,806 | 6.50 | 10.29 |
| parts, docstring apart | 3,035,430 | 6.38 | 6.60 |

Tables changed (times, path, name): 12 `src/clj_kondo/impl/config.clj` `default-config`; 9 `src/clj_kondo/impl/types/clojure/core.clj` `clojure-core`; 2 `src/clj_kondo/impl/var_info_gen.clj` `cljs-core-syms`; 1 `src/clj_kondo/impl/var_info_gen.clj` `clojure-core-syms`; 1 `src/clj_kondo/impl/types.clj` `predicate->tag`; 1 `src/clj_kondo/impl/hooks.clj` `api-ns`; 1 `src/clj_kondo/impl/types.clj` `built-in-specs`

### penpot

Branch `develop` at `c69e5841`; 300 commits taken, dated 2026-10-13 to 2026-12-05; stock: 1199 files, 12,767,761 bytes. Shallow boundary met on the first-parent line: no. Files the cutter gave nil for: 4 in the history (sides of a file change), 1 in the stock (`backend/src/app/redis.clj`).

Folders taken (Clojure files of the stock by first folder): `frontend` 785, `backend` 191, `common` 183, `exporter` 35, `.clj-kondo` 3, `library` 2.

Put out by the folder rule (Clojure files at HEAD): `frontend/test` 297, `backend/test` 141, `common/test` 133, `exporter/test` 10, `frontend/dev` 3, `backend/dev` 2, `common/dev` 1.

| class | stock | changed | added (with file) | removed (with file) | changed per 100 of stock | all changes per 100 of stock |
|---|---|---|---|---|---|---|
| wiring | 1195 | 516 | 129 (128) | 23 (22) | 43 | 56 |
| value | 2205 | 152 | 397 (160) | 117 (49) | 7 | 30 |
| computed-value | 34 | 1 | 5 (1) | 3 (0) | 3 | 26 |
| table | 467 | 94 | 82 (58) | 9 (4) | 20 | 40 |
| computation | 14704 | 2471 | 2717 (1207) | 1020 (378) | 17 | 42 |
| other | 983 | 162 | 76 (23) | 44 (14) | 16 | 29 |
| **all** | 19588 | 3396 | 3406 | 1216 | | |

What the changes were (changed parts only):

| class | changed | docstring only | comments and blank only | code |
|---|---|---|---|---|
| wiring | 516 | 13 (2.5%) | 0 (0.0%) | 503 (97.5%) |
| value | 152 | 5 (3.3%) | 8 (5.3%) | 139 (91.4%) |
| computed-value | 1 | 0 (0.0%) | 0 (0.0%) | 1 (100.0%) |
| table | 94 | 0 (0.0%) | 0 (0.0%) | 94 (100.0%) |
| computation | 2471 | 42 (1.7%) | 20 (0.8%) | 2409 (97.5%) |
| other | 162 | 0 (0.0%) | 0 (0.0%) | 162 (100.0%) |
| all | 3396 | 60 (1.8%) | 28 (0.8%) | 3308 (97.4%) |

Changes to parts of class other, by kind: export 115, reader 73, declare 67, set-level! 11. (`reader` is a top-level reader conditional `#?(...)`: whatever it holds, the sort calls it other.)

The three commits with the most changed parts: `ad8c6c09` (207), `dedab94f` (207), `f209db91` (110), of 3396 changed parts in all.

Bytes each grain would write beside the diff (commits that changed a file that was there before: 300; files added whole are counted apart: 128 files, 963,317 bytes; files the cutter gave nil for, left out of the grains: 2):

| grain | sum, bytes | ratio of sums to diff | median of per-commit ratios |
|---|---|---|---|
| diff | 2,016,181 | 1.00 | 1.00 |
| whole files | 44,952,869 | 22.30 | 28.22 |
| parts (with gaps) | 9,468,600 | 4.70 | 5.17 |
| parts, docstring apart | 9,303,926 | 4.61 | 5.05 |

Tables changed (times, path, name): 11 `backend/src/app/main.clj` `system-config`; 8 `backend/src/app/migrations.clj` `migrations`; 6 `backend/src/app/main.clj` `default-metrics`; 6 `frontend/src/app/main/data/workspace/shortcuts.cljs` `base-shortcuts`; 4 `frontend/src/app/main/data/workspace/path/shortcuts.cljs` `shortcuts`; 3 `common/src/app/common/files/changes.cljc` `schema:change`; 3 `common/src/app/common/types/file.cljc` `schema:data`; 3 `common/src/app/common/types/shape.cljc` `schema:shape-generic-attrs`; 3 `backend/src/app/main.clj` `worker-config`; 2 `common/src/app/common/files/changes.cljc` `schema:operation`; 2 `backend/src/app/jobs.clj` `schema:job-def`; 2 `backend/src/app/features/fdata.clj` `schema:update-params`; ...


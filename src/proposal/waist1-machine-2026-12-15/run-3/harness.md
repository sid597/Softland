# Stage 2: the harness on the frozen core (d7a609cc)

Branch `path2/conformance`, worktree `/mnt/data/projects/Softland-path2-conformance`. `lake build Conform machine` green (26 jobs) on the core taken from d7a609cc (`proofs/Machine`, `Machine.lean`, committed on the branch as taken). `machine pairs`: 222 histories, each read back as itself.

## The command for a builder

    proofs/compare/run build <B|C|D|E|F> <path of the build's worktree> [SEED]

Run from anywhere (it finds the conformance worktree by its own path). It copies the files `builds.edn` names for that build from the given worktree as they are on disk (committed or not) to `proofs/compare/out/<X>/`, puts that copy first on the classpath (run 2's copies of the other builds after it), runs that build's sentence (3 to 7) on seed 20261215, prints each file as "as at run 2's commit" or "changed", then the differences by cause with the smallest case of each kind, then PASSED or FAILED. The printout is kept in `out/<X>/run.txt`, the exit code in `out/<X>/status` (0 passed). It writes nothing else, and it does not run lake (the program `machine` must be built), so five builders can run it at once. Tried on B: `proofs/compare/run build B /mnt/data/projects/Softland-path2-stands`, 12 s, FAILED 3 as below.

## What changed in `Conform/` and why

- `Text.lean`: law 54, an id is picked in a lane: `P.<party>.<n>` reads as lane 0, `P.<party>.<lane>.<n>` for another. Laws 26 and 29: a right holds a cover: `right/<part>/…` is a part, `right/<part>x<hex of the digest>/…` one exact act. Laws 17, 21 and 53: an owner state may carry a sixth segment `/<dies><takenback><lent>:<stops>` (e.g. `100:hvcoxt`); without it, the core's defaults. Law 55: `makers=id:party:n` (`party:n` reads as id 0). Law 60: `agents=a:p,…` in a policy. New kinds `agentof`, `keyleave`, `narrowing`. `State.sent`: a line `sent <party> <ids> <before>`. An item may carry `giver= gfrom= lfrom= root=` (written by the gate in edition 2, laws 26 and 43).
- **A choice of mine to check:** where a case's item does not give those four fields (every case the builds generate), they are drawn as the gate would have written them in a lawful state: the giver is the holder of the permission's `src`, `givenFrom`/`lentFrom` is `src` by `hangs`, the root is `rootHolder` of `src` (what run 2's core counted by). Without this, every count of a limit would read `root = sys` and differ for no reason of a build's.
- `Ask.lean`: every question asks the new signatures as `judge` does: `sent` beside `started`; `outside` (`draftStanding`, law 55) to `liveWith`, `startBacked`, `Backed`; `agents` of the policy at the judging point to `viewOf` and `actRoot`; `allowed` turns away `hiddenIsMissing` (law 35) as Live, as `judge` does. `codeWhy` still mirrors `refuser`, which did not change.
- `Main.lean`: the new starters and enders; `table` prints the six new fields. `Pairs.lean`: owner-state and makers literals in edition 2's form (forced, meaning kept).
- Clojure: `text.clj` reads `id:party:n` makers (drops the id, the builds have none) and stops on an id with a lane; `b.clj` has two new causes (below); `main.clj` + new `one.clj` for the command; `run` has mode `build`.

## The last run, the one gate 2 reads (seed 20261215)

`builds.edn` at the five branch heads as they stand: B 32b304ff, C 5fdc4469, D 79eb5719, E d0e6e351, F feccb032 (no worktree dirty). Output: `proofs/compare/conform-run.txt` on `path2/conformance`.

| # | run 2 | run 3, first (run 2's builds) | last |
|---|---|---|---|
| 1 | PASSED | PASSED | PASSED |
| 2 | PASSED, 18 files | PASSED | PASSED, 18 files at the heads |
| 3 B | 369 of 138,218 | 521 | **PASSED, 0** |
| 4 C | 1,549 of 67,425 | 1,805 | **PASSED, 0** |
| 5 D | 268 of 60,000 | 337 | **PASSED, 0** |
| 6 E | 652 of 51,629 | 652 | FAILED, 563 |
| 7 F | 765; table 8 fields | 871; table 11 fields | FAILED, 81; table 0 fields |
| 8 Pairs | 36 of 222 differ | 46 | 34 (712 acts compared, 678 same) |
| 9 generated | 546 of 906 differ | 587 | 375 (7,561 compared, 7,186 same) |
| 10 | PASSED | PASSED | PASSED |

**E and F, the differences that wait on a question (counted apart):** E 563, all row-order: which row a read shows as newest (law 39; K226, K254). F 80 count: what a limit counts, items or acts, and whether it counts the act's own starts (laws 43, 44, 50; K228). **Not waiting on a question:** F 1 "other", a closed lane where F says `close` and the machine `none` for an owner state with no ends (`allowed2`, case f5256), not yet given a cause. So E has nothing left outside its question, and F has 1.

**Level 2 by cause.** Pairs (34): making 22, order 6, sign-in 2, persons-record 2, replaces-blind 1, uncited-ownership 1. Generated (375): sign-in 204, order 65, foreign-cite 29, two-of-a-mark 23, voices-cited 19, count 13, part-mismatch 9, uncited-ownership 6, other 3, self-lend 3, replaces-blind 1.

**The 22 lane-making histories of sentence 8: the harness's fault, not D's.** D's rules-edition function does not refuse them: on `pairs/make`, D's `code-fault` (with D's fix 79eb5719) returns nil. The `[:refused :code]` comes from the join's `standing` (`join.clj`). The making act starts an ownership and an owner state, so it counts as an owner act and goes to `c-judge`. C's `voices/judge` sees a line that has no owner state yet (a lane before its making) and says `:not-one-owner-state`, which `c-word` maps to `:code`. The making start itself gives `[:not-built "the making of a lane"]` (no build wrote that rule; K231), but `standing` ranks a refusal above not-built, so C's refusal wins. The cause's label in `l2.clj` ("D refuses its first owner state") is out of date. The mend (not made; this run is the one gate 2 reads) is one rule in `standing`: an act whose start is `:the-making` is not built, ahead of every other part. That would move these 22 from "differ" to "not built".

## The builders' inputs, held against the law (second round)

- B (`b.clj` `answers`, and the step in `join.clj`): the act as `{:who :stands}`. Law 59: what an act stands on is named by the act itself. Plumbing.
- C (`c-act`): `:stands` of the act. Law 59, the same ground. Plumbing.
- E (`agent-of-root` in `e.clj`): for an agent's refused act, the person whose agent it is, read from that judged act's `root` in the line's record (laws 40, 43, 60; Q12). The record is the read path's input, so this is plumbing. Given per act, so two roots of one agent cannot clash. Not the base's `agents`: the generated cases carry none.
- F: words `ownrecord`, `mayend`, `recordowner`. `level` is given the shapes the owner state gives: silent removal, and the new `timeron=` bit, printed by `machine` in the view as `silent=` is (`timerOnShape`, law 20, F085). Same in the level-2 step. The shapes read the owner state, which F does not hold; the machine prints them just as `silent=` was printed in run 2. Gate knowledge in the strict sense, but of the same kind the harness already passed.

## The harness rows of `faults.md`

None of F087 to F093 mended. F087, F088 (B's and C's readings held by the harness) and F089 (no act of the base; waits on Q2) need a decision or a build, not the harness. F090: the sign-in check is run 4's. F091 (time of a judging point in a part): D keeps none, by its reading of law 7; the run prints the count (12,441). F092 (receipt of a taken act): E has no function for it. F093 (`allowed` where Live or Backed refuses): F's refusers are asked only after Live and Backed (now 11,359 of 30,000 not compared). Each of these three is a build's missing function or its brief's scope.

## Left

B's self-lend and empty-right, E's row-order and F's count are the builds' readings of laws 24, 39 and 43 (open, not plumbing). 
Named causes for C's 273, D's 51 and F's 9 "other"; the first run of the kept output crashed in level 2 on `makers=id:party:n` (fixed, run again; the kept output is the second run).

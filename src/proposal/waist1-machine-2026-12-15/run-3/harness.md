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

## The ten sentences (seed 20261215; run 2 → run 3)

| # | run 2 | run 3 |
|---|---|---|
| 1 | PASSED | PASSED |
| 2 | PASSED, 18 files | PASSED, 18 files (branches stand at run 2's report commits; no build file changed) |
| 3 B | FAILED, 369 of 138,218 | FAILED, 521 of 138,218 |
| 4 C | FAILED, 1,549 of 67,425 | FAILED, 1,805 of 67,425 |
| 5 D | FAILED, 268 of 60,000 | FAILED, 337 of 60,000 |
| 6 E | FAILED, 652 of 51,629 | FAILED, 652 of 51,629 |
| 7 F | FAILED, table 23 entries / 8 fields, 765 of 60,000 | FAILED, table 26 entries / 11 fields, 871 of 60,000 |
| 8 Pairs | FAILED, 715 compared, 679 same, 36 differ | FAILED, 710 compared, 664 same, 46 differ |
| 9 generated | FAILED, 6,448 compared, 5,902 same, 546 differ | FAILED, 6,172 compared, 5,585 same, 587 differ |
| 10 | PASSED | PASSED |

## Differences by cause, per build (level 1)

- **B (521):** unnamed-source 211 (new: law 59, a giver or lender above ends only naming the id she gave or lent from); uncited-ownership 88; foreign-cite 59; self-lend 59; empty-right 29; uncited-source 25; lend-not-hers 19 (new: laws 24, 60); release-to-agent 17; other 14. Run 2's lend-to-system 98 is gone: the core now refuses a lend to `:system` (law 23), as B did.
- **C (1,805):** cited-voice-not-for-it 1,205; other 273 (new, not yet given a cause: edition 2's voices and clock, laws 17, 21, 53, most likely `stops`/`sent` and the challenge reaching one ownership); uncited-voices 179; owner-act-off-state 148. Run 2's reseated 17 is gone (law 21: a challenge reaches the ownership she holds now, as C did).
- **D (337):** order 262; other 51 (new, not yet given a cause: likely law 45, a cause in another lane refused, and law 7's points); cause-chain 24.
- **E (652):** row-order 563; agent-receipt 89. Unchanged.
- **F (871):** silent-voice-level 618; making-seat 164; count 80; other 9. Table: F lacks `agentof`, `keyleave`, `narrowing`; 8 end levels as in run 2.
- Levels 2 (sentences 8, 9): the causes are printed in `proofs/compare/conform-run.txt`; C's, D's and the level-2 "other" causes are not yet given names for edition 2.

## The harness rows of `faults.md`

None of F087 to F093 mended. F087, F088 (B's and C's readings held by the harness) and F089 (no act of the base; waits on Q2) need a decision or a build, not the harness. F090: the sign-in check is run 4's. F091 (time of a judging point in a part): D keeps none, by its reading of law 7; the run prints the count (12,441). F092 (receipt of a taken act): E has no function for it. F093 (`allowed` where Live or Backed refuses): F's refusers are asked only after Live and Backed (now 11,359 of 30,000 not compared). Each of these three is a build's missing function or its brief's scope.

## Left

Named causes for C's 273, D's 51 and F's 9 "other"; the first run of the kept output crashed in level 2 on `makers=id:party:n` (fixed, run again; the kept output is the second run).

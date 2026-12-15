# Gate 2 of run 3: the runner's counts

Each count below is from a command the runner ran itself, on 15 December
2026, after the last commit of stage 2. The frozen core is `d7a609cc`;
`git diff d7a609cc` is empty for `Core.lean`, `LawsDefs.lean`,
`Statements.lean`, `Pairs.lean` and `Edition2Pairs.lean`.

## 1. The machine builds, with both checks, on the frozen core: holds

- `lake build Machine` (from `proofs/`): green, 178 jobs.
- `Check.lean` (the 75 older statements): 64 proved, 11 stuck or proved
  false, each listed with its reason.
- `LawsCheck.lean` (the laws' statements, now 120): 73 proved, 39 proved
  false on the frozen core, 8 stuck, each listed with its reason. No
  `sorry`; no axiom beyond Lean's three (LawsCheck fails the build
  otherwise).
- `Edition2Pairs.lean`: all 69 guards of the core's edition 2 pass (it is
  imported by `Machine.lean`; `lake env lean` on it prints nothing).

## 2. No break checked in Lean is left unmended: holds

- Fable's round: 116 statements read by thirteen breakers; 57 broken
  (49%), 45 of them checked in Lean (39%). Every checked break went back to
  its mender once and was mended, marked false on the frozen core with the
  law's sentence kept, or answered in one line.
- Neon's round: 117 read, 79 broken (68%), 40 checked in Lean (34%). The
  eleven menders sorted the 40: about 17 already settled, 7 new falsities
  on the frozen core, 27 statements mended (and proved again or proved
  false), about 9 answered as neon wrong.
- The nine "neon wrong" answers were disagreements in writing; a fable
  arbiter at xhigh settled them from one page (`arbiter-1.md`): the mender
  right on 5, neon right on 2, both wrong on 2. Its changes (two new
  statements, both proved false on the frozen core; one statement widened;
  U's hiding of others' rights, laws 25 and 28) are mended and proved.

## 3. The harness, function by function: holds

From the last run (`8c6d2987` on `path2/conformance`, seed 20261215,
`builds.edn` at the five branch heads; `harness.md`):

| Sentence | Build | Result |
|---|---|---|
| 3 | B | PASSED, 0 of 138,218 questions differ (also the runner's own run) |
| 4 | C | PASSED, 0 |
| 5 | D | PASSED, 0 |
| 6 | E | 563 differ, every one waiting on a question: which row a read shows as newest (law 39) |
| 7 | F | 80 differ, every one waiting on a question: what a limit counts (laws 43, 44, 50); F's table matches |

Sentences 1, 2 and 10 pass. The whole step, which the gate does not ask to
be green: sentence 8, 12 of 222 histories differ; sentence 9, 375 of 906.

## 4. The fusion: read by a second session; proved of run 2's core only

- `check-fusion.md`: 24 main theorems, 9 broken (7 checked in Lean), 12
  hold, 3 not read; the fusion proper holds.
- `lake build Fusion` on the frozen core: red. 65 errors, all in
  `Fusion/Proofs.lean` (15 theorems); `Bounds.lean` and `Replay.lean` are
  not reached. `Tables`, `FoldSpec`, `Invariants` and `Updates` build. The
  fusion's theorems stay proved of run 2's core, at `c6c7deb5`.

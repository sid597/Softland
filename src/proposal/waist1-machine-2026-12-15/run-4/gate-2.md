# Gate 2 after run 4: its three lines, from the runner's own commands

Gate 2 is the line before act 1 is kept (Sid, 15 December). Each line below
gives the command the runner ran and what it printed; `START.md` holds the
time of each run. The frozen core is `af839ec6`.

## 1. The machine: not met

`timeout 1800 lake build Machine` from `proofs/`, 23:44, after the last
prover:

- "Build completed successfully (180 jobs)".
- `LawsCheck.lean:72`: "95 statements of the laws proved, 10 proved false,
  16 stuck, of 121" (121: the sections added one statement).
- `Check.lean:22`: "53 statements proved, 22 stuck or false, of 75" (run 3:
  64 of 75; eleven proofs that ran out of memory or the kernel's time, or did
  not build on edition 3, are listed with their reasons, none shown false).
- Every guard of `Edition2Pairs.lean` and `Edition3Pairs.lean` passes:
  `Machine.lean` imports both, and a failing `#guard` fails the build.
  Edition 3's three guards of what it leaves out (k270, k271b, k309b) are
  checked as left out, each with its line of `next-edition.md`.

**Not met: 10 statements are proved false of the frozen core**, each with
its `_false` theorem (`proofs/Machine/Proofs/LawsCheck.lean`) at a state a
lane reaches (`lawscheck-report.md`, rule 4: 0 of 10 only at an unreached
state). Each is a ledger row with its smallest history (K334, K336 twice,
K337 to K343; `run-3/ledger.md`, "Run 4's rows"): of the nine rows, five
are the core's to mend in the next edition (K334, K336 with two statements,
K338, K340, K341) and four the statement's (K337, K339, K342, K343), by the
ledger session's marks. **16 are stuck**, each with
its reason in LawsCheck.

## 2. The harness: met but for F's table

`proofs/compare/run conform 20261215` at `8302e449` on `path2/conformance`,
22:39 (`proofs/.lake/scratch/runner-conform-r7.txt`):

- PASSED 1, 2, 3 (B), 4 (C), 5 (D), 6 (E), 10, 11 (the act door, brief A's
  build at `945f0dda`).
- 7 (F) FAILED on its table alone: "0 answered otherwise than the machine"
  of 60,000; F holds two kinds the machine's table lacks (the door's pace of
  making lanes, law 55; the door's distances, law 58): K217, a line for the
  next edition.
- B to F, "0 answered otherwise" each, on 60,000 to 138,146 questions;
  the cases with agents, draft lanes or narrowings, about 2,300 to 2,600 of
  each build's 10,000, 0 differences on them.
- 8 and 9 (the whole step): every group of differences is headed "sign-in"
  (2 of run 3's 222 histories, 0 of 99 guards, 0 of 40 `_false`, 1 of
  edition 3's 96, 0 of the 6 stated under `.v5`; 235 of 906 generated, 52
  of 255 with the new kinds): 290 histories that differ only where the
  sign-in is not built. A key's signature: 0. The making of a lane and an
  upload's hold are counted as not built and not compared.
- The builds are held under `Table.v3`; under `.v5` the gate makes the ids,
  which is brief A's door; the cases where `.v5` and `.v3` give the machine
  different verdicts are counted apart and not held against a build
  (`harness.md`).

Not checked: whether a history the sign-in already marks hides another
cause after its first difference.

## 3. The forms: the list for Sid's yes

`forms.md` (stage 6, read from source lines of `af839ec6`, not in Lean):

- Laws 1 to 60 without 10: 54 stated on the forms the core holds, 5 not
  (8, 14, 15, 31, 41), each with the form that is missing.
- Of the 34 fields of `Act` the frozen core reads, against the act form of
  `R4/shapes.md` (the store track's S1, `46c31779`): 18 kept, 11 kept in
  another form (D1 to D3: K346 to K348), 5 not kept. Four of the five
  `shapes.md` itself says wait; **one is a gap it does not list: a voice's
  whole content** (the store keeps its digest; the core reads the content
  for an act's level, law 20). By law 4 a second run of the gates judges
  from what the depot holds, so this is a gap in this line.

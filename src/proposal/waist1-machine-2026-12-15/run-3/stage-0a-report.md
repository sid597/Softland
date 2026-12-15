# Stage 0a report (make ready)
**First builds (before the split)**, from `proofs/`: `lake build Machine` green
(84 jobs), `lake build Fusion` green (22 jobs). Both were already built, so the
times (about 0.13 s each) are those of a replay, not a cold build.

**Digest.** `R3/tools/digest.py` (stdlib, no arguments) writes
`R3/core-digest.md`: 233 entries (176 `Core.lean`, 57 `LawsDefs.lean`; equals a
`grep` of the declaration keywords at column 0). Two runs give the same bytes.

**Split.** 13 files each in `proofs/Machine/Laws/` and `LawsPairs/`, named as
briefed, plus `LawsPairs/Fixtures.lean`. Sorted non-blank lines of old and new
differ only by added imports and `namespace`/`end`/`open` lines. `Laws.lean` and
`LawsPairs.lean` are imports plus their module docstring (comment only). Each
`Laws/X` imports only `Machine.LawsDefs`; each `LawsPairs/X` imports
`Machine.LawsDefs`, `Machine.Pairs`, `Machine.LawsPairs.Fixtures`. No section
imports another. The pairs never use the statements by name, so none imports a
`Laws/` file.

**Helpers moved to `Fixtures.lean`** (used outside their section): `hereA` (from
A), `ruleAt5` (B), `bIsOut` (D), `limit2` (H), `backed` (T). `Laws/` needed no
`Shared.lean`.

**Statements:** 99 before (`git show HEAD:proofs/Machine/Laws.lean | grep -c
'^def .* : Prop :='`), 99 after (same grep over `Laws/*.lean`).

**Not green.** `lake build Machine` has one error (137 of 138 jobs build):
`Proofs/LawsCheck.lean:48: 0 statements proved and 0 listed, not 99`. It reads
the constants of the one module `Machine.Laws`, now imports only. I did not edit
it (not in my list). A fixed copy, `proofs/.lake/scratch/LawsCheckFixed.lean`,
prints "93 statements of the laws proved, 6 stuck or false, of 99" under
`lake env lean`. The fix: replace the `idx` line and the `for n in ...constNames`
loop with a loop over every module `m` in `env.header.moduleNames` with
`Name.isPrefixOf `Machine.Laws m` and `m != `Machine.Laws`, collecting their
`constNames`. The runner must apply it before the build is green.

**Times** (after a trailing-newline edit of `Laws/A_Record.lean`, restored):
`lake build Machine.Laws.A_Record` 0.13 s; `lake env lean
Machine/Laws/A_Record.lean` 0.12 s; `lake env lean Machine/LawsPairs/D_Owners.lean`
0.47 s.

# Stage 1: red first, the guards of edition 3 (opus, high; 30 minutes, 35 tool rounds)

Read `R4/briefs/COMMON.md` first. You work beside the cause map, from the
same sources; you change no file of the core.

## Goal

`proofs/Machine/Edition3Pairs.lean`: for each fault of the core, a check by
evaluation that says what the law asks and fails on edition 2 (rule 10: a
red test before a mend). These guards decide what "mended" means: once they
pass and the readers have read the core, it is frozen for the run, and this
file is frozen with it. A guard that a core breaking the law could still
pass lets a fault through for good, so each must bite.

## What exists

- The faults: `R3/ledger.md`, the core's rows of run 3 (K252, K255, K256,
  K263–K265, K267–K271, K273, K275–K277, K280–K282, K286, K287,
  K289–K296, K305–K307, K309, K312, K313; and K308, K311, K268 on
  `LawsDefs.lean`; the row of K*n* is at line 41 + *n*), and
  `R3/next-edition.md` (37 lines).
- The histories exist. In each of the 39 `_false` theorems
  (`R3/lawscheck-report.md` names them; the proofs are in
  `proofs/Machine/Proofs/Laws/<X>_Proofs*.lean`); in
  `proofs/Machine/LawsPairs/*.lean` (blocks marked as breaks); in
  `R3/check-neon-2.md` (section 6, neon's Lean).
- The style of a guard and its twin: `proofs/Machine/Edition2Pairs.lean`
  (run 3's, 69 guards, all passing on edition 2) and
  `proofs/Machine/LawsPairs/Fixtures.lean` for persons and lanes.
- `proofs/LAWS.md` at its fifth pass, the authority; its last section (line
  848 on) for the fifth pass.

## The work

For each fault, keyed by its ledger id (`k256Red`, `k256Twin`; a line of
`next-edition.md` with no row by its line number, `ne12Red`):

- a comment with the id, the law's number and its words;
- **the red guard:** a `#guard` on a history run by the machine, true only
  if the core does what the law asks; on edition 2 it fails;
- **its twin:** a `#guard` on the nearest history the law lets through,
  true now and after the mend, so that a core which refuses everything does
  not pass the red one.

Three guards for the fifth pass, each with its twin: a second person's
record of an agent is refused (law 60); an item's id is made from its act's
id and its index, so two items of two acts never share one, and the same
act sent again gives the same ids (law 54); an act that names an item not
hers and one that names an item not there get the same verdict and the same
words (law 59).

Where the law asks the core to hold something it has no place for, write
the guard against the smallest shape that would hold it and put that shape
in Lean in a comment marked `proposed shape` above it. Such a guard fails
by not compiling; say so. The mend may change only the syntax of such a
guard, never what it checks.

Write the whole file, then run `lake env lean Machine/Edition3Pairs.lean`
from `proofs/` once: Lean goes on after a failed `#guard`, so one run shows
every one. Mend only your own mistakes (a twin that fails, a red guard that
passes because it was written wrong). Do not add the file to
`Machine.lean`: the runner does that at the freeze.

## Files you may write

`proofs/Machine/Edition3Pairs.lean`, `R4/red-report.md`, scratch under
`proofs/.lake/scratch/red/`.

## Done

`R4/red-report.md` (at most 70 lines): one row per guard: ledger id, law,
guard's name and line, seen to fail by evaluation / fails by not compiling
(proposed shape) / passes today (and why it is still a guard), twin seen to
pass. Then each fault with no guard, and why.

## Reply

At most ten lines: guards written, how many seen to fail and how, twins
all passing or not, faults without a guard.

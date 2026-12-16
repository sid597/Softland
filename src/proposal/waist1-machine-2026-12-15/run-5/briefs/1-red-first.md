# Stage 1: red first, the guards of edition 4 (opus, high; 30 minutes, 35 tool rounds)

Read `R5/briefs/COMMON.md` first. You change no file of the core.

## Goal

`proofs/Machine/Edition4Pairs.lean`: for each cause of `R5/cause-map.md`,
a check by evaluation that says what the law asks and fails on edition 3
(rule 10: a red test before a mend). These guards decide what "mended"
means: once they pass and the readers have read the core, it is frozen,
and this file with it. A guard that a core breaking the law could still
pass lets a fault through for good, so each must bite.

## What exists

- `R5/cause-map.md`: the causes (`D1`, `D2`, …), each with its change,
  laws, the `_false` theorems it must turn and the guards that exist. If
  the map is not on disk when you start, key each guard by its ledger id
  or its line of `R4/next-edition.md` and say so; the mender maps them.
- The histories: each `_false` theorem of run 4 (`R4/lawscheck-report.md`
  names them; the proofs in `proofs/Machine/Proofs/Ed3/*.lean`);
  `R4/MORNING.md` section 4 (the smallest history of each fault found
  after the freeze); `R4/next-edition.md`; the readers' scratch of run 4
  (`proofs/.lake/scratch/read-fable/`, `neon-read/`) and neon's check
  (`proofs/.lake/scratch/neon-3/`).
- The style of a guard and its twin: `proofs/Machine/Edition3Pairs.lean`
  (run 4's, 126 `#guard` lines, all passing on edition 3) and
  `proofs/Machine/LawsPairs/Fixtures.lean`.
- `proofs/LAWS.md` at its sixth pass (its last section, line 943 on);
  `R5/sitting-3-answers.md`, "B (questions 1 and 2)" and "For the core's
  fourth edition".

## The work

For each cause, keyed by the map's id and the ledger row (`d3Red`,
`d3Twin`; `k339Red` where a row is the key):

- a comment with the cause, the ledger row, the law's number and words;
- **the red guard:** a `#guard` on a history run by the machine, true only
  if the core does what the law asks; on edition 3 it fails;
- **its twin:** a `#guard` on the nearest history the law lets through,
  true now and after the mend, so that a core which refuses everything
  does not pass the red one.

**The base's first acts, road (b)** (laws 16, 23, 31, 56), each with its
twin:

1. From the empty base, the first owner's first key, unsigned, is taken;
   then her seat and the base's first owner state, signed with that key,
   are taken; and the base reached so is the one the old start gave (or,
   where it is not, the guard says what differs and why).
2. The deploy's sign-in outcome is refused outside the base (in a lane).
3. It is refused from anyone but the base's first owner (another person;
   her own agent).
4. It is refused once the base's policy has ever held a sign-in way, and
   stays refused after that way is removed again.
5. `:system` sends nothing: an act from `:system` at deploy is refused.

The twins: the same acts with a sign-in way, after one is added, are
taken; the first owner's acts before any sign-in way, with the deploy
outcome, are taken.

For a statement the map says is "the statement's", no guard of the core:
name it in the report. For each `_false` the map gives to a cause, its
history (or the smallest one) is a red guard.

Where the law asks the core to hold something it has no place for (a
party that is everyone; "has ever held a sign-in way"; `:based-on` as a
map), write the guard against the smallest shape that would hold it and
put that shape in Lean in a comment marked `proposed shape` above it. Such
a guard fails by not compiling; say so. The mend may change only the
syntax of such a guard, never what it checks.

Write the whole file, then run `lake env lean Machine/Edition4Pairs.lean`
from `proofs/` once: Lean goes on after a failed `#guard`, so one run
shows every one. Mend only your own mistakes (a twin that fails, a red
guard that passes because it was written wrong). Do not add the file to
`Machine.lean`: the runner does that at the freeze.

## Files you may write

`proofs/Machine/Edition4Pairs.lean`, `R5/red-report.md`, scratch under
`proofs/.lake/scratch/red5/`.

## Done

`R5/red-report.md` (at most 70 lines): one row per guard: cause, ledger
id, law, guard's name and line, seen to fail by evaluation / fails by not
compiling (proposed shape) / passes today (and why it is still a guard),
twin seen to pass. Then each cause with no guard, and why.

## Recorded

Rule 10: a red guard for each cause, seen to fail on edition 3.

## Reply

At most ten lines: guards written, how many seen to fail and how, twins
all passing or not, causes without a guard, the road (b) guards by name.

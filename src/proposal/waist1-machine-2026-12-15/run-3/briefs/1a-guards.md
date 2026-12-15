# Stage 1a: the red guards of the core (fable, high)

Read `R3/briefs/COMMON.md` first.

## Goal

`proofs/Machine/Edition2Pairs.lean`: for each fault of the core, a check by
evaluation that says what the law asks and fails on the core as it stands.
These guards decide what "mended" means for the whole run: once they pass,
the core is frozen. A guard that a core breaking the law could still pass
lets a fault through for good, so each must bite.

## What exists

- `R3/faults.md`, the heading "Core" (lines 35-69): your rows, each with
  its law, what the law asks, and where its smallest case is. Also the
  heading "Not said" (lines 256-275): rows whose owner no source names.
  For each of those, decide whose it is (the core's when what the law asks
  is decided by the machine's own behaviour; else a statement's, a build's,
  the harness's or a page's) and say so in your report, one line each with
  the ground. Those you take as the core's get guards like the rest.
- `proofs/LAWS.md` at its fourth pass: the authority. Read each row's law
  by number (laws are `N.` items under lettered sections; laws 59 and 60
  are new). Its last section, "The fourth pass, 15 December" (line 772 on),
  maps each of Sid's answers to its laws.
- `R3/sitting-2-answers.md`: Sid's answers, by question.
- The histories exist already. `R2/check-neon.md` section 5.2 (lines
  986-1333): nine histories through holes in the core; section 5.1 (lines
  736-985): falsifications. `proofs/Machine/LawsPairs/*.lean` (or
  `LawsPairs.lean` if the split is not yet in): blocks marked
  `**the break**`. `R2/gate-1-report.md` section 3: three statements the
  core breaks.
- `R3/core-digest.md`: every definition of `Core.lean` and `LawsDefs.lean`
  with its line. Look a definition up there and read `Core.lean` only in
  the window you need.
- The style of a pair: `proofs/Machine/LawsPairs/Fixtures.lean` (the
  persons and lanes) and any section file of `LawsPairs/`.

## The work

For each core row of `faults.md`:

- a comment with the row's id, the law's number and its words (the line
  that the guard holds the core to);
- **the red guard**: a `#guard` on a history run by the machine that is
  true only if the core does what the law asks; on today's core it fails;
- **its twin**: a `#guard` on the nearest history that the law lets
  through, true today and after the mend, so that a core which refuses
  everything does not pass the red one.

Where a law asks the core to hold something it has no place for (law 59:
an act names the ids it stands on), write the guard against the smallest
shape that would hold it, and put that shape, in Lean, in a comment above
the guard marked `proposed shape`. Such a guard fails today by not
compiling; say so. Do not change `Core.lean`.

Write the whole file, then run `lake env lean Machine/Edition2Pairs.lean`
from `proofs/` once and read which guards fail. Lean goes on after a failed
`#guard`, so one run shows all of them. Mend only what is your mistake (a
twin that fails, a red guard that passes because it was written wrong).

## Files you may write

`proofs/Machine/Edition2Pairs.lean` and `R3/guards-report.md`. Do not add
the file to `Machine.lean`: the runner does that at the freeze.

## Done

Every core row (and every "Not said" row you take as the core's) has a red
guard and a twin, or a line in the report saying why it cannot have one.
Every "Not said" row has its owner in the report. `R3/guards-report.md` (at most 60 lines): one row
per guard: fault id, law, guard's Lean name or line, seen to fail by
evaluation / fails by not compiling (proposed shape) / passes today (and
why that is still right), twin seen to pass.

## Budget

40 minutes, 35 tool rounds.

# Stage 1b: break the guards of the core (opus, high)

Read `R3/briefs/COMMON.md` first. Your only job is to break. You change no
Lean file but your scratch.

## Goal

`proofs/Machine/Edition2Pairs.lean` holds the guards that decide what
"mended" means for the core in this run. Once they pass, the core is frozen.
Find each guard that would let a core that breaks its law through.

## What exists

- `proofs/Machine/Edition2Pairs.lean` and `R3/guards-report.md` (one row
  per guard, by its writer).
- `R3/faults.md`, heading "core": the faults the guards are for.
- `proofs/LAWS.md` at its fourth pass: the authority. Read each guard's law
  by number. `R3/sitting-2-answers.md`: Sid's answers the rows rest on.
- `R3/core-digest.md`: the core's definitions with their lines.

## For each guard

1. Does it say what its law asks, as `LAWS.md` words it, and as the fault
   row says? Not more, not less.
2. Could a core that breaks the law still pass it? Name that core in one
   line (what it would do differently). If cheap, show it: a copy of the
   guard against a mutant under `proofs/.lake/scratch/guards/`, run with
   `lake env lean`.
3. Is it off its law: does it pin a choice the law leaves open (a form, an
   order, a name) so that a lawful core would fail it?
4. Does its twin keep a core that refuses everything from passing?
5. For a guard with a `proposed shape`: is that the smallest shape the law
   asks for, and does it fuse two jobs into one field?

Also: is there a core row of `faults.md` that no guard covers?

## The judge

A break is **checked in Lean** when a scratch file shows it; otherwise
**worked by hand**, with the steps. `LAWS.md` for what a law says.

## Files you may write

`R3/guards-break.md`, scratch under `proofs/.lake/scratch/guards/`.

## Done

`R3/guards-break.md`: at the top, the count broken / off / holds; then one
row per guard with its verdict, its mark, and for a break the core that
passes it.

## Budget

20 minutes, 25 tool rounds.

# Stage 1c: the mend of the core, edition 2 (opus, high)

Read `R3/briefs/COMMON.md` first.

## Goal

Change `proofs/Machine/Core.lean` until every guard of
`proofs/Machine/Edition2Pairs.lean` passes, while the guards of
`Pairs.lean` and `LawsPairs/` still pass. Then the core is frozen for the
whole run, so what you leave out waits for the next edition.

## What exists

- `proofs/Machine/Edition2Pairs.lean`: the red guards and their twins,
  each with its fault id and law. Some carry a `proposed shape` (the
  smallest change of the core's types that the law asks for).
- `R3/guards-report.md` and `R3/guards-break.md`: the writer's list and the
  breaker's verdicts. Mend to the guards as they now stand.
- `R3/faults.md`, heading "core"; `proofs/LAWS.md` at its fourth pass for
  what each law says; `R3/core-digest.md` for the definitions and lines.
- `R2/mend-core-report.md`: how the last mend was done, if you need it.

## The judge

From `proofs/`:

```
timeout 900 lake build Machine.Core Machine.LawsDefs Machine.Pairs Machine.LawsPairs
lake env lean Machine/Edition2Pairs.lean
```

Done when both are clean. Statements and proofs (`Statements.lean`,
`Laws/`, `Proofs/`) may go red: they are mended against the frozen core
in stage 2. Do not try to keep them green.

## Rules of the mend

- Change the core to what the law asks, not to what makes a guard true: a
  special case for a guard's fixture is a break.
- A guard of `Pairs.lean` or `LawsPairs/` that the law of the fourth pass
  now turns is changed, and named in your report with the law. No other
  guard is changed.
- `LawsDefs.lean` and a statement file of `Laws/` are changed only where
  the new core's types force it to compile (a field, a name), with the
  meaning kept; each such change is named.
- In `Edition2Pairs.lean` you may change only the syntax of a guard whose
  shape changed, never what it checks; each named.
- An item you cannot close in two tries: stop on it, leave it red, name it.
  It goes to another session alone.

## Files you may write

`proofs/Machine/Core.lean`, `proofs/Machine/LawsDefs.lean`,
`proofs/Machine/Pairs.lean`, files under `proofs/Machine/LawsPairs/` and
`proofs/Machine/Laws/` (as above), `proofs/Machine/Edition2Pairs.lean` (as
above), `R3/mend-report.md`.

## Done

The judge clean, or every red item named. `R3/mend-report.md` (at most 80
lines): what changed in the core, law by law, with the guard each change
turns; every guard of the older files that changed and the law that turned
it; every forced change of `LawsDefs` or `Laws/`; what is left red and why;
what you would change next and did not (for the next edition).

## Budget

60 minutes, 50 tool rounds.

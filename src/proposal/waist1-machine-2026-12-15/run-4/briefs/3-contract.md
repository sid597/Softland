# Stage 3: the judge's contract (opus, high; 60 minutes, 60 tool rounds)

Read `R4/briefs/COMMON.md` first. You start when the workflow starts; no
prover starts before you are in.

## Goal

In run 3 each of thirteen provers rebuilt the same lemmas for unfolding the
judge. `proofs/Machine/Contract.lean` holds them once (rule 5): for
`liveWith`, `Backed`, `startBacked`, `endBacked`, `refuser`, `levelAt` and
`judge`, lemmas that say when each answers what, under names that stay, so
that the next edition proves the contract again and not every statement.
You also prove the invariants that `proofs/Machine/Reached.lean` states.

## What exists

- The frozen core (the commit on "Frozen core:" of `R4/START.md`):
  `Core.lean`, `LawsDefs.lean`, `Reached.lean` (the one reached state and
  its invariants, stated). `R4/core-digest.md`; `R4/mend-report.md`.
- Run 3's provers' lemmas, to lift from, rebuilt by section on edition 2:
  grep `proofs/Machine/Proofs/Laws/*.lean` for `judge_taken_iff`,
  `liveWith`, `Backed`, `startBacked`, `endBacked`, `refuser_none_iff`,
  `levelAt`. They do not build on edition 3; take their shape, not their
  text. Also run 3's invariant proofs: `NoOwnPart`
  (`A_Record_Proofs4.lean`), `shaped_reached` (`D_Owners_Proofs3.lean`),
  `inv_runBase` (`B_Judging_Proofs2.lean`).

## The work

1. **The contract**, namespace `Machine.Contract`. For each of the seven
   functions: an `iff` that says exactly when it gives each answer, in
   terms of the core's own definitions one level down; and the lemmas a
   proof most needs (`judge … = .taken ↔ …`, `judge … = .refused w ↔ …` for
   each word `w`, what a taken act adds to the state). Name each
   `<function>_<what>` (`judge_taken_iff`, `Backed_iff`,
   `levelAt_zero_iff`). A name, once in, stays: the next edition proves the
   same names again. Prove the seven before anything finer.
2. **The invariants of `Reached.lean`**, in
   `proofs/Machine/Proofs/Ed3/Reached_Proofs.lean`, namespace
   `Machine.Proofs.Ed3.Reached`: each invariant `Reached.lean` states, of
   every reached state.
3. `R4/contract-report.md`: every lemma by name with its meaning in one
   line, so a prover can find it without reading the file.

Write the file whole, build, mend. If the budget ends before all is in,
what builds is in: leave out what does not build (no `sorry`) and list it.

## The judge

From `proofs/`:
`timeout 900 lake build Machine.Contract Machine.Proofs.Ed3.Reached_Proofs`,
clean, no `sorry`, no `native_decide`, no new `axiom`.

## Files you may write

`proofs/Machine/Contract.lean`,
`proofs/Machine/Proofs/Ed3/Reached_Proofs.lean`, `R4/contract-report.md`,
scratch under `proofs/.lake/scratch/contract/`. Do not change the four
frozen files: a lemma that needs the core changed is a line in
`R4/next-edition.md`.

## Recorded

Rule 5: the contract's lemmas, by name, that later proofs can use (the
share that do is counted after the workflow).

## Reply

Your reply is checked against this schema:
`{done: string, left: string[], changed?: string[], checked?: string[]}`.
`done`: at most ten lines: lemmas proved for each of the seven functions,
invariants proved, the judge. `left`: each lemma or invariant not proved,
by name. `changed` and `checked`: empty.

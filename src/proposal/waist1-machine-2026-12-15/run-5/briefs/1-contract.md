# Stage 1, change 2: the contract and the invariants, proved again on the mended core (opus, high; 45 minutes, 55 tool rounds)

Read `R5/briefs/COMMON.md` first. You start after the mend, beside the
readers and the ten tries (`1-try-false.md`).

## Goal

In run 4 the ten statements proved false were found by provers after the
freeze, when a mend cost a loop in every section. This run proves
`Contract.lean` and the invariants of `Reached.lean` again **before** the
freeze, on the mended core (change 2), so that what the judge's lemmas
say is known to hold before any prover leans on it. A lemma or invariant
that is now false is a fault of the mend, found while one fix still
closes it.

## What exists

- The mended core on disk: `Core.lean`, `LawsDefs.lean`, `Reached.lean`,
  `NextAct.lean`; `R5/mend-report.md` (each cause, the new fields, and
  the contract lemmas whose statement the mender changed);
  `R5/cause-map.md`.
- `proofs/Machine/Contract.lean`: run 4's contract, of edition 3, its
  names kept (the mender may have restated some); `R4/contract-report.md`
  (each lemma in one line).
- Run 4's proofs of the invariants: `proofs/Machine/Proofs/Ed3/Reached_Proofs.lean`
  and `Invariants.lean` (a taken act keeps `State.sound`; the base stays
  placed and sound; items stamped at or before their place's point;
  makers persons or agents; the top of a lend chain a person's; an
  unmade line holds no ownership). Copy and mend; do not change them.

## The work

1. **The contract.** Build `Machine.Contract`. For each lemma that no
   longer builds: prove it again under its name. A name, once in, stays.
   If a lemma is false of the mended core, do not bend it: write its
   negation in scratch, checked in Lean, with the history; it goes back
   to the mender (`1-mend-after-read.md`). New lemmas the base's first
   acts need (a deploy's first acts taken; the deploy outcome refused
   once the policy has ever held a sign-in way) are added under the same
   naming (`judge_deploy_…`).
2. **The invariants** in `proofs/Machine/Proofs/Ed4/Reached_Proofs.lean`
   (and `Ed4/Invariants.lean` if you split), namespace
   `Machine.Proofs.Ed4.Reached`: each invariant `Reached.lean` states, of
   every reached state, now from the base's first acts. An invariant that
   is false: as above, in scratch, back to the mender.
3. `R5/contract-report.md`: every lemma by name with its meaning in one
   line, marked kept / restated / new / false (with its scratch file), so
   a prover can find it without reading the file; every invariant proved,
   false, or not closed.

Change 6: a proof that runs out of memory or time by evaluation is not
tried that way again; go through a lemma. Write the file whole, build,
mend. If the budget ends before all is in, what builds is in: leave out
what does not build (no `sorry`) and list it.

## The judge

From `proofs/`:
`timeout 900 lake build Machine.Contract Machine.Proofs.Ed4.Reached_Proofs`,
clean, no `sorry`, no `native_decide`, no new `axiom`.

## Files you may write

`proofs/Machine/Contract.lean` (proofs, and new lemmas; a statement only
where the mender left it unable to compile, named),
`proofs/Machine/Proofs/Ed4/Reached_Proofs.lean`, `Ed4/Invariants.lean`,
`R5/contract-report.md`, scratch under `proofs/.lake/scratch/contract5/`.
Not `Core.lean`, `LawsDefs.lean`, `Reached.lean`, `NextAct.lean`: what
needs them changed goes back to the mender through your report.

## Recorded

Change 2: what this found (each lemma or invariant false of the mended
core, with its history), so that stage 6 can set it beside what was still
found after the freeze. Rule 5: the contract's lemmas by name.

## Reply

At most ten lines: lemmas kept, restated, new, false (by name);
invariants proved, false, open; the judge.

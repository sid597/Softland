# Stage 1: read the mended core before the freeze (fable, high; 30 minutes, 35 tool rounds)

Read `R4/briefs/COMMON.md` first. Your only job is to find what the mend
got wrong. You write no file of the machine.

## Goal

A fault found now costs one fix; found after the freeze, it costs a loop in
every section that touches it (rule 3). You and neon read the mended core
side by side, neither having written it.

## What exists

- The diff: `git diff d7a609cc -- proofs/Machine/Core.lean proofs/Machine/LawsDefs.lean`
  (edition 2 against the mended core, as it stands on disk).
- `R4/cause-map.md`: each cause, the change it asks, what it must not
  open. `R4/mend-report.md`: what the mender says it did, and the new
  fields the judge reads. Read it after forming your own view.
- `proofs/LAWS.md` at its fifth pass, the authority.
- `proofs/Machine/Edition3Pairs.lean`: the guards the mend was held to.

## For each change of the diff

1. Does it do what its law asks, as `LAWS.md` words it? Not more, not less.
2. Does it open a road that was closed (a history taken now that edition 2
   refused and the law refuses)? Read every change that touches a lend, a
   draft lane or a hand against the two causes of rule 1.
3. Does it pass a guard of `Edition3Pairs.lean` by a special case?

And over the whole: is a cause on the map left standing?

## The judge

A break is **checked in Lean** when a file under
`proofs/.lake/scratch/read-fable/` shows it (run `lake env lean` from
`proofs/`): a history the mended core takes or refuses against its law.
Otherwise it is **worked by hand**, with its steps. Do not run
`lake build`. A break checked in Lean goes back to the mender once, with a
guard made from your history, so write each as a `#guard` that fails on
the mended core.

## Files you may write

`R4/core-read-fable.md`, scratch under `proofs/.lake/scratch/read-fable/`.

## Done

`R4/core-read-fable.md`: at the top, the changes read and the count of
breaks (checked in Lean / by hand), and the causes left standing; then one
row per change (holds, or broken: off its law / opens a road / special
case), with the law's words; then the Lean of each checked break.

## Recorded

Rule 3: what this reader found, by count and by cause.

## Reply

At most ten lines: changes read, breaks checked in Lean by name, by hand,
causes left standing.

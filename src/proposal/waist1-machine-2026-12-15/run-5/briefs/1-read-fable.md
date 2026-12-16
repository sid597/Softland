# Stage 1: read the mended core before the freeze (fable, high; 30 minutes, 35 tool rounds)

Read `R5/briefs/COMMON.md` first. Your only job is to find what the mend
got wrong. You write no file of the machine.

## Goal

A fault found now costs one fix; found after the freeze, it costs a loop in
every section that touches it (rule 3). In run 4 the readers' 19 breaks
were mended before the freeze, and still 10 statements were proved false
after it, six of them in definitions the readers had in their diff. You
and neon read the mended core side by side, neither having written it.

## What exists

- The diff: `git diff af839ec6 -- proofs/Machine/Core.lean proofs/Machine/LawsDefs.lean proofs/Machine/Reached.lean proofs/Machine/NextAct.lean`
  (edition 3 against the mended core, as it stands on disk).
- `R5/cause-map.md`: each cause, the change it asks, what it must not
  open. `R5/mend-report.md`: what the mender says it did, and the new
  fields the judge reads. Read it after forming your own view.
- `proofs/LAWS.md` at its sixth pass, the authority;
  `R5/sitting-3-answers.md`, "B (questions 1 and 2)" for the base's first
  acts and the deploy's lock.
- `proofs/Machine/Edition4Pairs.lean`: the guards the mend was held to.
- `R4/next-edition.md` and `R4/MORNING.md` section 4: what was found after
  run 4's freeze, so you can see whether it is closed.

## For each change of the diff

1. Does it do what its law asks, as `LAWS.md` words it? Not more, not less.
2. Does it open a road that was closed (a history taken now that edition 3
   refused and the law refuses)? Read every change that touches a lend, a
   draft lane or a hand against the two causes of run 3's rule 1, and
   every change that touches the base's start against the deploy's lock
   (only in the base, only from the first owner, only until the policy has
   ever held a sign-in way; `:system` sends nothing).
3. Does it pass a guard of `Edition4Pairs.lean` by a special case?

And over the whole: is a cause on the map left standing? Is a fault of
`R4/next-edition.md` the map gives to the core still there?

## The judge

A break is **checked in Lean** when a file under
`proofs/.lake/scratch/read-fable5/` shows it (run `lake env lean` from
`proofs/`): a history the mended core takes or refuses against its law.
Otherwise it is **worked by hand**, with its steps. Do not run
`lake build`. A break checked in Lean goes back to the mender once, with a
guard made from your history, so write each as a `#guard` that fails on
the mended core.

## Files you may write

`R5/core-read-fable.md`, scratch under `proofs/.lake/scratch/read-fable5/`.

## Done

`R5/core-read-fable.md`: at the top, the changes read and the count of
breaks (checked in Lean / by hand), and the causes left standing; then one
row per change (holds, or broken: off its law / opens a road / special
case), with the law's words; then the Lean of each checked break.

## Recorded

Rule 3: what this reader found, by count and by cause.

## Reply

At most ten lines: changes read, breaks checked in Lean by name, by hand,
causes left standing.

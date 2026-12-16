# Stage 3, step 4: prove one section's statements (tier 1: sonnet, high; tier 2: opus, high)

Read `R5/briefs/COMMON.md`, then `R5/briefs/3-sections.md`. The sentence
that started you names the section (for D, its part) and one of:

| Line | You are | Budget | You prove | Your file | Your report |
|---|---|---|---|---|---|
| "Tier 1." | sonnet, high | 15 minutes, 80 tool rounds | every statement of the section (of D's part), but the stuck ones `3-sections.md` gives to the stuck tier | `<X>_Proofs.lean` | `R5/sections/<X>-prove1.md` |
| "Tier 2. Only: …" | opus, high | 30 minutes, 50 tool rounds | the names given | `<X>_Proofs2.lean` | `R5/sections/<X>-prove2.md` |
| "After neon. Only: …" | opus, high, a fresh session | 20 minutes, 35 tool rounds | the names given | `<X>_Proofs3.lean` | `R5/sections/<X>-prove-after-neon.md` |

`<X>` is the section's file name, and for D's part N `D_Owners_PartN`.
Files go in `proofs/Machine/Proofs/Ed4/`, namespace
`Machine.Proofs.Ed4.<X>` (with the tier: `….<X>2`, `….<X>3`). A file of
an earlier tier is not touched; you may import it.

## Goal

A Lean proof for each statement, of the frozen core, in the budget. What
you cannot close in the budget is listed, not forced: a later session
takes it.

## What exists

- The statements: `proofs/Machine/Laws/<X>.lean`, mended and broken before
  you; the section's reports `R5/sections/<X>-{mend,break,remend}.md` (a
  statement marked "false on the frozen core" there is to be proved
  false).
- **The contract, first:** `proofs/Machine/Contract.lean` and
  `R5/contract-report.md` (each lemma in one line), proved on the frozen
  core before the freeze; the invariants of a reached state in
  `proofs/Machine/Proofs/Ed4/Reached_Proofs.lean`. Go through the
  contract where it can carry a step; unfolding the judge by hand is what
  run 3 paid for thirteen times.
- `R5/tries/<name>.md`: a proof of one of run 4's ten, made before the
  freeze; copy it.
- What is known (rule 6): `R5/cause-map.md`, LawsCheck's list,
  `R5/next-edition.md`. A falsity that is on them is settled; prove it
  false all the same, and cite its cause.
- Run 4's proofs, of edition 3, close to what is needed:
  `proofs/Machine/Proofs/Ed3/<X>_Proofs*.lean` (grep by name). Not built
  on edition 4; copy and mend what helps.

## The work

Write the file whole, build, mend. A statement false of the frozen core:
prove `theorem <name>_false : ¬ Machine.Laws.<name>` in the same file, and
append a line to `R5/next-edition.md` that names its cause (the map's id,
or new; the form and its tags are in `COMMON.md`), unless that falsity is
already a line there. Say whether it is false only at a state no lane
reaches. A statement you cannot close is left out of the file (no
`sorry`), so the file builds. Change 6: a step that dies by evaluation is
not tried that way again; it goes through a lemma, or is listed with what
it needs.

## The judge

From `proofs/`: `timeout 900 lake build Machine.Proofs.Ed4.<X>_Proofs`
(with the tier's suffix). No `sorry`, no `native_decide`, no new `axiom`.

## Files you may write

Your file, your report, `R5/next-edition.md` (append), scratch under
`proofs/.lake/scratch/<X>/`.

## Done

Your report (at most 30 lines): proved, proved false, not closed (with
where it stuck), each by name; for each proof, whether it goes through the
contract (yes/no); each step that died by evaluation and what it needs.

## Recorded

Rule 4: each statement proved false only at a state no lane reaches. Rule
5: for each proof, contract yes or no. Rule 2: the lines you added to
`next-edition.md`. Change 6: each step that died by evaluation.

## Reply

Your reply is checked against this schema:
`{done: string, left: string[], changed?: string[], checked?: string[]}`.
`done`: at most ten lines: proved, proved false (and of those, how many
only at an unreached state), not closed, how many proofs go through the
contract; the judge. `left`: each statement not closed, by its bare name.
`changed`: empty. `checked`: empty.

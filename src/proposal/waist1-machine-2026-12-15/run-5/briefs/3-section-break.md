# Stage 3, step 2: break one section's statements (fable, high; 20 minutes, 30 tool rounds)

Read `R5/briefs/COMMON.md`, then `R5/briefs/3-sections.md`. Your section
and the statements you read are named in the sentence that started you.
Your only job is to break; you change no file of the machine.

## Goal

No statement goes to a proof until a session whose only job is to break
has tried it. You read only the statements named ("Read only: …"): those
whose text changed in this run, and new ones (rule 7). For each, one of:

- **holds**;
- **the statement is weak**: it says less than its law (a core that does
  what the law forbids still makes it true, or the definitions give its
  conclusion for nothing), it is empty (its hypotheses cannot hold
  together, or hold only of a history too narrow to say anything), or it
  is off its law (it says something else, or pins a choice the law leaves
  open);
- **the core is wrong**: the statement says what the law says and the
  frozen core breaks it.

## What you read

The statements named, in `proofs/Machine/Laws/X.lean`, their pairs, and
their laws in `proofs/LAWS.md` at its sixth pass (the lines in the
table). Definitions by `R5/core-digest.md`, `Reached.lean`,
`Contract.lean`, `NextAct.lean`. Do not read other sections. Then, after
forming your own view: `R5/sections/X-mend.md`.

What is known (rule 6): a break whose cause is on `R5/cause-map.md`, is a
line of `R5/next-edition.md`, or is the falsity LawsCheck already lists,
is **settled**: name it with the cause's id and do not count it.

## The judge

A claim is **checked in Lean** only when a file under
`proofs/.lake/scratch/X/` shows it (run `lake env lean` from `proofs/`): a
history the hypotheses admit that breaks the law, a mutant of the core
under which the statement still holds, or a proof the hypotheses cannot
hold together. Otherwise **worked by hand**, with the steps. Only checked
claims go back to the mender. Do not run `lake build`.

## Files you may write

`R5/sections/X-break.md`, scratch under `proofs/.lake/scratch/X/`.

## Done

`R5/sections/X-break.md`: at the top, the statements read and the counts
(rule 7): weak (checked in Lean / by hand), core wrong (checked in Lean /
by hand), settled; then one row per statement: its verdict, the way, the
mark, the smallest case; then the Lean of each checked break. For a
"core wrong", whether one person and her agents reach it and whether it
wrongly takes an act or touches a stored form (the cut of 16 December).

## Recorded

Rule 7: both counts for this section, each with how many were checked in
Lean; and how many breaks were settled by the map.

## Reply

Your reply is checked against this schema:
`{done: string, left: string[], changed?: string[], checked?: string[]}`.
`done`: at most ten lines: read, holds, weak, core wrong, settled, each
with its Lean-checked count. `left`: empty. `changed`: empty. `checked`:
each break checked in Lean and not settled, as `X.name: weak` or
`X.name: core` (the next mender takes only these).

# Stage 3: a section on the contract road, its proofs brought back (tier 1: sonnet, high; tier 2: opus, high)

Read `R5/briefs/COMMON.md`, then `R5/briefs/3-sections.md`. The sentence
that started you names the section (or two) and one of:

| Line | You are | Budget | You prove | Your file | Your report |
|---|---|---|---|---|---|
| "Tier 1." | sonnet, high | 15 minutes, 80 tool rounds | every statement of the section that run 4 proved, or proved false | `<X>_Proofs.lean` | `R5/sections/<X>-reprove1.md` |
| "Tier 2. Only: …" | opus, high | 25 minutes, 45 tool rounds | the names given | `<X>_Proofs2.lean` | `R5/sections/<X>-reprove2.md` |

Files go in `proofs/Machine/Proofs/Ed4/`, namespace
`Machine.Proofs.Ed4.<X>` (tier 2: `….<X>2`).

## Goal

The cause map put this section on the contract road (change 3): no cause
turns its statements and no law it reads changed its words, so its
statements keep their text and are not read by a breaker. Its proofs of
run 4 only stopped building because the core's definitions moved. Bring
them back on the frozen core, through `Contract.lean`, so that the next
edition proves the contract again and not this section.

## What exists

- The statements, unchanged: `proofs/Machine/Laws/<X>.lean`.
- Run 4's proofs, of edition 3: `proofs/Machine/Proofs/Ed3/<X>_Proofs*.lean`.
  Copy their text into your file and mend; do not change them.
- **The contract:** `proofs/Machine/Contract.lean`, `R5/contract-report.md`;
  the invariants in `proofs/Machine/Proofs/Ed4/Reached_Proofs.lean`.
  Where a run 4 proof unfolded the judge by hand, replace that with the
  contract's lemma.
- `R5/mend-report.md`: what changed in the core, so you know which step of
  an old proof moved. What is known (rule 6): `R5/cause-map.md`,
  `R5/next-edition.md`.

## The work

Copy, build, read which proofs fail, mend each through the contract. No
statement's text changes. If a statement now cannot be proved because its
words no longer say its law on the new core (the map missed it), stop on
that statement: put it in `left` as `full road: <name>` with one line why,
and the runner moves it. A statement false of the frozen core: prove
`<name>_false` and add its line to `R5/next-edition.md` (the form is in
`COMMON.md`). Change 6: a step that dies by evaluation is not tried that
way again; it goes through a lemma, or is listed with what it needs.

## The judge

From `proofs/`: `timeout 900 lake build Machine.Proofs.Ed4.<X>_Proofs`
(tier 2: `…_Proofs2`). No `sorry`, no `native_decide`, no new `axiom`.

## Files you may write

Your file, your report, `R5/next-edition.md` (append), scratch under
`proofs/.lake/scratch/<X>/`.

## Done

Your report (at most 25 lines): proofs brought back, mended through the
contract (how many), proved false, not closed (where each stuck), those
sent to the full road with why.

## Recorded

Change 3: this section took the contract road; how many of its proofs came
back without a mend of their text, how many through a contract lemma,
and any sent to the full road. Rule 5: contract yes or no for each proof.

## Reply

Your reply is checked against this schema:
`{done: string, left: string[], changed?: string[], checked?: string[]}`.
`done`: at most ten lines: brought back, through the contract, proved
false, not closed; the judge. `left`: each statement not closed, by bare
name, and each `full road: <name>`. `changed`: empty. `checked`: empty.

# Stage 3: the stuck statements (tier 1: opus, max; tier 2: fable, high, once)

Read `R5/briefs/COMMON.md`, then `R5/briefs/3-sections.md` ("The sixteen
stuck").
The sentence that started you says which:

| Line | You are | Budget | You prove | Your file | Your report |
|---|---|---|---|---|---|
| "Tier 1." | opus, max | 45 minutes, 50 tool rounds | every stuck statement the map routes to this tier | `Stuck_Proofs.lean` | `R5/sections/stuck.md` |
| "Tier 2. Only: …" | fable, high, once | 30 minutes, 35 tool rounds | the names given | `Stuck_Proofs2.lean` | `R5/sections/stuck2.md` |

Files in `proofs/Machine/Proofs/Ed4/`, namespace
`Machine.Proofs.Ed4.Stuck` (tier 2: `Stuck2`).

This tier does not wait for neon's check (change 5): the runner starts it
as soon as the sections of its statements are past their last mend (on
the contract road, at once), and no later than neon's check.

## Goal

Run 4 left 16 of the laws' statements stuck; the target is under 8, and
every one left has a reason other than "ran out of memory or time". Close
each on the frozen core, find it false, or say exactly what it needs.

## What exists

- The stuck, each with its reason of run 4 and the route the map gives it:
  `R5/briefs/3-sections.md`; `R5/cause-map.md`, "The 16 stuck" (the cause,
  invariant or contract lemma that unblocks each).
- The statements as their sections left them: `proofs/Machine/Laws/*.lean`
  with `R5/sections/<X>-{mend,break,remend}.md` where the section went
  the full road.
- **The contract:** `proofs/Machine/Contract.lean`, `R5/contract-report.md`.
  A full positive verdict (a proof that `judge` takes a given act) is what
  its `judge`, `Backed` and `levelAt` lemmas are for; if one is missing,
  prove it in your file under a name the contract could take.
- The invariants of a reached state: `proofs/Machine/Proofs/Ed4/Reached_Proofs.lean`
  (and `Ed4/Invariants.lean`); the owner state's invariants are what
  `theOwnerStateSaysWhoOwns`, `aPersonHoldsOneOwnership` and
  `everyReachedStateIsWellMade` waited on in run 4.
- Run 4's tries, of edition 3: `proofs/Machine/Proofs/Ed3/D_Owners_Stuck*.lean`,
  `Stuck_Proofs*.lean`, `Invariants.lean`; `R4/sections/*stuck*.md`;
  `R4/START.md` 22:55 to 23:44 (`aHoldIsMadeOnlyByUploading` needed the
  bound on a lend chain's length). What is known (rule 6):
  `R5/next-edition.md`, LawsCheck's list.

## The work, the judge, the files

As `R5/briefs/3-prove.md` says, with the file names above: a proof each,
or `<name>_false` with a line in `R5/next-edition.md`, or listed with
where it stuck **and what it needs** (the lemma, the invariant, the bound,
by name and statement). Change 6: a statement whose proof died by
evaluation is taken through the contract or an invariant, never by the
same tactic; "out of memory" or "out of time" is not a reason. From
`proofs/`: `timeout 900 lake build Machine.Proofs.Ed4.Stuck_Proofs`
(tier 2: `…Stuck_Proofs2`). No `sorry`, no `native_decide`, no new
`axiom`. Tier 2 does not touch tier 1's file.

Files you may write: your file, your report, `R5/next-edition.md`
(append), scratch under `proofs/.lake/scratch/stuck5/`.

## Recorded

Rule 5: for each proof, contract yes or no; the contract lemmas you
proved in your file that the contract lacked, by name. Change 5: your
start and end times (`date`), beside neon's. Change 6: each statement
left, with what it needs.

## Reply

Your reply is checked against this schema:
`{done: string, left: string[], changed?: string[], checked?: string[]}`.
`done`: at most ten lines: proved, proved false, left with what each
needs. `left`: each not closed, by bare name. `changed`, `checked`: empty.

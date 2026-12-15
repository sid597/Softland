# Stage 3: the older 75 statements, on the frozen core (tier 1: sonnet, high; tier 2: opus, high)

Read `R4/briefs/COMMON.md` first. The sentence that started you says
"Tier 1." (sonnet, high; 15 minutes, 80 tool rounds) or "Tier 2. Only: …"
(opus, high; 30 minutes, 50 tool rounds; the files or names given).

## Goal

The 75 older statements of `proofs/Machine/Statements.lean` stood at 64
proved, 11 stuck or false at the end of run 3, on edition 2. The new core
breaks some proofs. Find them again, so that `Proofs/Check.lean` is green
or lists what is stuck.

## What exists

- `proofs/Machine/Statements.lean` and `Pairs.lean` (changed by the mend
  only where the new types forced it; `R4/mend-report.md` names each
  change).
- `proofs/Machine/Proofs/*.lean` (not `Laws/`, not `Ed3/`): the proofs, and
  `Proofs/Check.lean`, which checks each statement is proved or listed.
- `R3/older-report.md`: the 11 and why each is stuck or false.
- `proofs/Machine/Contract.lean` and `R4/contract-report.md`;
  `proofs/Machine/Reached.lean` and its proofs in
  `proofs/Machine/Proofs/Ed3/Reached_Proofs.lean`. What is known (rule 6):
  `R4/cause-map.md`, `R4/next-edition.md`.

## The work

From `proofs/`, `timeout 900 lake build Machine.Proofs.Check` and read which
proofs fail. Mend them, file by file: write the mended part whole, build,
go on. A statement's text is not changed, with one exception: the three
voice statements (`aVoiceNeedsAKeyHeldAtTheJudgingPoint`,
`theFixedPathIsNotTheSendersChoice`, `anIAmHereClosesTheKeyWindow`; ledger
K257) are said of reached states, by `Reached.lean`'s definition, each
with a pair in `Pairs.lean` whose hypotheses hold together. A statement
false on the new core: prove its negation as `Check.lean` asks, add a line
to `R4/next-edition.md` naming its cause, and list it. Tier 2 takes what
tier 1 left; it starts where the report says.

## The judge

`lake build Machine.Proofs.Check` green, no `sorry`, no `native_decide`,
no new `axiom`. Read the count line it prints.

## Files you may write

`proofs/Machine/Proofs/*.lean` (not under `Laws/` or `Ed3/`), the three
voice statements in `proofs/Machine/Statements.lean` and their pairs in
`Pairs.lean`, `R4/older-report.md` (tier 2 appends), `R4/next-edition.md`
(append).

## Done

`R4/older-report.md` (at most 30 lines a tier): the count line; proofs
mended by file; statements not closed and where each stuck; statements
false on the new core; the three voice statements as now said (a breaker
reads them: they changed).

## Recorded

Rule 4: the three voice statements, and any other found false only at a
state no lane reaches. Rule 5: proofs mended through the contract.

## Reply

Your reply is checked against this schema:
`{done: string, left: string[], changed?: string[], checked?: string[]}`.
`done`: at most ten lines, the count line among them. `left`: each file or
statement not closed. `changed`: the three voice statements if their text
changed. `checked`: empty.

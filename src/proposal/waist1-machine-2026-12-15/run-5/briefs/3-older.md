# Stage 3: the older 75 statements, on the frozen core (tier 1: sonnet, high; tier 2: opus, high)

Read `R5/briefs/COMMON.md` first. The sentence that started you says
"Tier 1." (sonnet, high; 15 minutes, 80 tool rounds) or "Tier 2. Only: …"
(opus, high; 30 minutes, 50 tool rounds; the files or names given).

## Goal

The 75 older statements of `proofs/Machine/Statements.lean` stood at 64
proved at the end of run 3 and at 53 at the end of run 4: eleven proofs
were lost on edition 3, most of them by evaluation (`Grounding` killed
for memory at 44 GB by one `decide +kernel` running a history twice; two
histories hitting the `whnf` limit). The target is **64 or more** proved
on edition 4, and `Proofs/Check.lean` green, listing every other with its
reason.

## What exists

- `proofs/Machine/Statements.lean` and `Pairs.lean` (changed by the mend
  only where the new types forced it; `R5/mend-report.md` names each
  change).
- `proofs/Machine/Proofs/*.lean` (not `Laws/`, `Ed3/`, `Ed4/`): the proofs,
  and `Proofs/Check.lean`, which checks each statement is proved or
  listed, and prints the count line.
- `R4/older-report.md`: the 22 and why each is stuck, false or taken out
  (the last section, "Last round, second session", lists them; three false
  on edition 2 name no `_false` theorem since their histories were taken
  out). `R3/older-report.md`: run 3's 11.
- `proofs/Machine/Contract.lean` and `R5/contract-report.md`; the
  invariants in `proofs/Machine/Proofs/Ed4/Reached_Proofs.lean`. What is
  known (rule 6): `R5/cause-map.md`, `R5/next-edition.md`.

## The work

From `proofs/`, build the chain module by module (`timeout 900 lake build
Machine.Proofs.<Module>`, `Grounding` and `ThirdPass` alone first), and
read which proofs fail. Stop any build that passes 30 GB (watch it with
`ps -o rss= -p <pid>`): that is a proof dying by evaluation.

**Change 6.** A proof that died by evaluation in run 4, or dies now, is
not tried the same way again. Take it through the contract or an
invariant (the history evaluated once, a lemma for each step), or list it
with what it needs. The three histories of `_false` theorems taken out in
run 4 are written again this way, so those rows name a theorem.

Mend file by file: write the mended part whole, build, go on. A
statement's text is not changed, with one exception: a statement said
from `State.base3` that road (b)'s start changes is said of the reached
base (`Reached.lean`), with a pair in `Pairs.lean` whose hypotheses hold
together, and named. A statement false on the new core: prove its
negation as `Check.lean` asks, add a line to `R5/next-edition.md` naming
its cause, and list it. Tier 2 takes what tier 1 left; it starts where
the report says.

## The judge

`timeout 900 lake build Machine.Proofs.Check` green, no `sorry`, no
`native_decide`, no new `axiom`. Read the count line it prints.

## Files you may write

`proofs/Machine/Proofs/*.lean` (not under `Laws/`, `Ed3/` or `Ed4/`),
statements in `proofs/Machine/Statements.lean` only under the exception
above and their pairs in `Pairs.lean`, `R5/older-report.md` (tier 2
appends), `R5/next-edition.md` (append).

## Done

`R5/older-report.md` (at most 30 lines a tier): the count line; proofs
mended by file; each proof that died by evaluation and the road it took
instead; statements not closed and where each stuck; statements false on
the new core; statements whose text changed (a breaker reads them).

## Recorded

Change 6: the proofs that died by evaluation, and how many came back
another way. Rule 5: proofs mended through the contract. The target: 64
or more.

## Reply

Your reply is checked against this schema:
`{done: string, left: string[], changed?: string[], checked?: string[]}`.
`done`: at most ten lines, the count line among them. `left`: each file
or statement not closed. `changed`: each statement whose text changed.
`checked`: empty.

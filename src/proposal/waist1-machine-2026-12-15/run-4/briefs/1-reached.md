# Stage 1: a reached state, defined once (opus, high; 30 minutes, 35 tool rounds)

Read `R4/briefs/COMMON.md` first. You start after the mend, beside the
readers.

## Goal

Run 3's sessions made five definitions of a state the machine reaches, and
six sections paid a second loop for statements claimed of every state that
failed only on states no lane reaches. `proofs/Machine/Reached.lean` holds
the one definition (rule 4) and the statements of its invariants. From
here, a statement is said of reached states unless its law speaks of every
state. The file is frozen with the core, so it must be right for every
section, the base and a draft lane among them.

## What exists

Run 3's five, to draw from:

- `reachedLane` (`proofs/Machine/Laws/D_Owners.lean:26`): a run under
  `Table.v3` from a well-begun state.
- `ReachedState` and `placedStart` (`Laws/F_Identity.lean:22` and `:12`).
- `BaseStart` (`Laws/B_Judging.lean:18`): a base's first state as a deploy
  writes it.
- `run Table.v3 b₀ {} h` from the empty line (`Laws/A_Record.lean:134`).

The invariants run 3 proved of them, to state again: `NoOwnPart`
(`Proofs/Laws/A_Record_Proofs4.lean:109`, every ownership sits on the fixed
path), `shaped_reached` (`Proofs/Laws/D_Owners_Proofs3.lean:56`, every item
of a reached lane has its kind's shape), the base's invariant
(`inv_runBase`, `Proofs/Laws/B_Judging_Proofs2.lean:256`: the start stays
well placed and sound), and one seat for a person in a lane (law 18, ledger
K256). `R4/cause-map.md` and `R4/mend-report.md` say what edition 3
changed; K262 and K314 of `R3/ledger.md` say why the form matters (a begun
state must agree with what a history can start: a hand only for a person).

## The work

1. One definition of a reached state: of a lane, from its empty line or its
   making, under the base's record as the base holds it at each point
   (law 3); of the base, from the state a deploy writes (law 23); a draft
   lane, whose agent stands on its lend in the base (law 55). Say in its
   comment what it covers and why each of the five folds into it.
2. The statements of the invariants above as `Prop`s, each with a comment
   naming its law. Prove any that are short; the rest are proved in stage 3
   (`R4/briefs/3-contract.md`).
3. A `#guard` or `example` that the definition is not empty: the empty
   line, a lane with one owner and one write, the base after one key, and a
   draft lane made by an agent are reached.

The file imports `Machine.Core` and `Machine.LawsDefs` only, never a file
of `Laws/`.

## The judge

From `proofs/`: `timeout 900 lake build Machine.Reached`, clean.

## Files you may write

`proofs/Machine/Reached.lean`, `R4/reached-report.md`, scratch under
`proofs/.lake/scratch/reached/`.

## Done

`R4/reached-report.md` (at most 30 lines): the definition in words, how
each of run 3's five folds into it, each invariant stated and proved or
not.

## Recorded

Rule 4 begins here: the definition every section's statements are said of.

## Reply

At most ten lines: the definition in one line, the invariants proved and
stated, the judge.

# S_DualSilence: stage 2 mend (statements against the frozen core d7a609cc)

Judge: `timeout 900 lake build Machine.Laws.S_DualSilence Machine.LawsPairs.S_DualSilence`, clean.

Neon (R2/check-neon.md rows 93-97) marked all five "holds up"; `faults.md`
has 0 statement rows for S, and no "Not said" row goes to S. Each statement
was read again against laws 17, 18, 21 (fourth pass) and the core's
`Family`, `Family.silence`, `Family.blockers`, `blockersT`, `bySilence`.
`Laws/S_DualSilence.lean` is unchanged; all five are already proved in
`Proofs/Laws/EZSilence.lean`.

| statement | verdict | note |
|---|---|---|
| `whoCanBlock` | unchanged | the dual game of section L's parked "who could then block every change"; true for every monotone family |
| `theBlockersOfWeightsAreANumber` | unchanged | needs `T ≤ w(O)`; the pair keeps the case where it fails (empty set blocks) |
| `theBlockersOfTheBlockersAreTheWinners` | unchanged | holds for every weighted family because `weightOf` counts only ids of `ws` |
| `vetoesAreKeptByARemoval` | unchanged | on `Family.silence`, the family the core judges a removal's voices by (`Core.lean:1133`); the state the removal leaves is law 21's rule (`Family.pageRule`), tied to it by `silenceIsThePagesRule` (Statements.lean, weights ≥ 1, distinct ids). The new pair shows on the machine that the after-state's blockers equal those of `F.silence out` |
| `removingTwoSetsIsRemovingTheirUnion` | unchanged | same remark; on `pageRule` it also holds, since min(min(T, w(R1)), w(R12)) = min(T, w(R12)) |

Pending: none of these rests on an open question. Section L's "what the
owner tool shows before a voice is given" stays parked; these statements are
its math, not a claim that a tool shows it.

## Pairs added (`LawsPairs/S_DualSilence.lean`, machine histories)

- `monotoneOn`: `Family.Monotone` by evaluation; guards that every family
  used meets each statement's hypotheses together.
- Lane 3,1,1 with T = 4: a timer-off owner act is taken with A and C's
  voices, refused with B and C's (A blocks alone) and with A's alone (B, C
  block together); over all eight voice sets, taken exactly when
  `blockers.blockers` wins.
- `vetoesAreKeptByARemoval`: lane 3,1,1,1 with T = 5, timer 10. A and B
  (weight 4 < T) remove C and D by silence: taken at time 10, refused at 9,
  refused with A's voice alone. In the state left (T = 4) A still blocks
  alone, and its blockers equal `(W3111.silence [103,104]).blockers`.
  (A first try on 3,1,1 with T = 4 failed: there A and B reach T, so the
  removal never rests on silence.)
- `removingTwoSetsIsRemovingTheirUnion`: lane 2,2,2,1 with T = 6; C and D
  removed in one act, taken at 10, refused at 9; the state left has the
  owners and winning sets of C-then-D and of D-then-C.

## New statements

None. Laws 59 and 60 are B's and F's.

## For the core's next edition

Nothing needed. One note: the section's statements live on `Family.silence`
while the state a removal leaves is law 21's `pageRule`; the bridge needs
weights ≥ 1 and distinct seat ids, which `meetsLaws17And18` should be
checked to carry wherever a later proof composes the two.

## Slip

A stray empty file `proofs/Machine/LawsPairs/S_DualSilence.lean.new` was
made by a mistaken shell line. Nothing imports it; it is not removed (no
`rm` in this run). The runner should leave it out of the commit and delete it.

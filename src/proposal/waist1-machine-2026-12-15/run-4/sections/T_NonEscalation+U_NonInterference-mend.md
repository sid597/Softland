# T_NonEscalation and U_NonInterference: the mend (run 4, stage 3, step 1)

Judge, from `proofs/`: `timeout 900 lake build Machine.Laws.U_NonInterference
Machine.LawsPairs.U_NonInterference Machine.Laws.T_NonEscalation
Machine.LawsPairs.T_NonEscalation` → "Build completed successfully (23 jobs)",
no warning printed. No proofs; no `sorry`, `native_decide` or `axiom`.

## T_NonEscalation

| Statement | What happened |
|---|---|
| `nonEscalation` | Changed. Said of the next act at a reached line (`nextActAt Table.v5 b l a`, `NextAct.lean`), not of every history from any well-begun state; `Table.v3` → `Table.v5` throughout (`answer`, `step`, `judgingPoint`, `mustSign`, `timedOut`). T's own `takesTHere` and `standsOnPieceOf` dropped for LawsDefs' `takesT` and `standsOnHandOf` (K308 with K311). Pending marks of law 52 (Q3), law 53 (Q11, Q16), L24 (Q16, K022) and P18 (Q1, law 59) dropped, as `anActThatTakesTPassesInOneWay` has them; section L kept. |

Said of every state: none. Map row 37: "the statement" (K314): mended by the
reached form; a deploy holds nothing for an agent (`Deploy.ok`).
Kept: `voicesAtTheirDefaults` (law 53's hypothesis, not a reached-state form).

Pairs (`LawsPairs/T_NonEscalation.lean`, namespace `T4`, from a `Deploy.ok`
deploy at lane 5 under `Table.v5`): the hypotheses together (`ok h0`,
`voicesAtTheirDefaults`, `takesT` of the close); part 1 taken (close on the
owner's voice) and refused (close with no voice, `.backed`); part 4 taken
(owner's give) and refused (person 4 gives from the owner's seat, `.live`,
law 59). The older `.v3` guards stay; the one that read `takesTHere` now reads
`takesT` and `standsOnHandOf`.

## U_NonInterference

| Statement | What happened |
|---|---|
| `nonInterference` | Changed. Two reached lines of one place under one base record (`twoReachedLinesOfOnePlace`, new definition in the section file), the next act at each (`nextActAt`), `l.answer Table.v5 b a` in place of `answerAfter Table.v3`; hypothesis `l₁.state.sent = l₂.state.sent` added (K260, see below). The "false on the frozen core" paragraph rewritten for the fifth pass: made opaque item ids (law 54) and the one refusal (law 59). Section L kept. |
| `nonInterferenceForNamesNotHidden` | Changed. The same reached form and `sent` hypothesis (K260, map row 39: "the statement"); P18's pending mark dropped (Q1, law 59); section L kept. |

New definition (not a statement): `twoReachedLinesOfOnePlace t b l₁ l₂`:
both base lines reached with record `b`, or both the line of one lane `n` in
reached wholes whose base holds `b`.

Folded back (K268): run 3's `State.hiddenFrom`, `State.namesNothingHiddenFrom`,
`Line.differOnlyInHiddenFor` were word for word LawsDefs' `State.hides`,
`State.namesNothingHidden`, `Line.alikeFor`; dropped, and the older guards
read LawsDefs' names. The laws' hiding (`hiddenUnder` and its four
definitions) stays in the section file.

Said of every state: none.

Pairs (namespace `U4`, `Deploy.ok` deploy, lane 5, `Table.v5`): `hA`/`hB`
differ by the owner's row in part 6; the hypotheses hold together (`ok`, one
base record, `differOnlyInHiddenUnder` for person 4, equal `sent`), and fail
for person 1 and for a row in part 5; the reads equal; her row in part 5 taken
in both, in part 6 refused `.backed` in both; her end of the hidden row's id
refused `.live` in both (laws 54, 59). Checked by `#guard` in the judge.

## The 39 of these sections (cause map, rows 37 to 39)

| # | Statement | Map | Done |
|---|---|---|---|
| 37 | `nonEscalation` | the statement (K314) | said again: reached lines (`nextActAt`) |
| 38 | `nonInterference` | C12 (`_clash`: C1) | words kept; reached form (rule 4) and the `sent` hypothesis of K260, as its sibling |
| 39 | `nonInterferenceForNamesNotHidden` | C12; `_bySent` the statement | said again: `sent` held equal (K260) |

Assumed, not checked: that `sent` equal is not empty on lines that differ in
hidden writes made before a fixed-path act (`Sent.before` counts every item):
the pair has the hidden row after the last fixed-path act.

## What the core still needs

None added to `next-edition.md`. Not checked: `takesT` and `standsOnHandOf`
(frozen `LawsDefs`) read `makes .v3` and `isPiece .v3` while the statement is
of `Table.v5`; a breaker should see whether `.v5`'s made ids change `makes`.
Run 3's `T_NonEscalation_Proofs.lean` and `U_NonInterference_Proofs2.lean`
still name the dropped local definitions (not built on edition 3).

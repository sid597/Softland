# U_NonInterference: the mend (stage 3), on `Frozen: 28c5f962`

Judge: the same command as `T_NonEscalation-mend.md` (both sections in one
build): "Build completed successfully (23 jobs)". Histories first run with
`lake env lean proofs/.lake/scratch/T_NonEscalation/T6.lean`.

## The statements (`proofs/Machine/Laws/U_NonInterference.lean`)

| Statement | What | Why |
|---|---|---|
| nonInterference **F** | text of the theorem unchanged; its hypothesis changed through `State.rightHiddenUnder`: the holder test is `it.heldBy who` (a give to everyone is hers, never hidden); the giver is the line's `it.giver = some who`, with the source held by her or everyone and standing (was any holder of the source) | cause D6 (law 24 at the sixth pass); law 28's giver read as E's mend reads it. The old hiding hid a give to everyone from person 4 while the core shows it to her (`T6.lean`, checked in Lean) |
| nonInterferenceForNamesNotHidden **F** | the same (shares `State.hiddenUnder`) | D6 |
| doc of both | "false on the frozen core" now "false on edition 3"; D12 turns run 4's history (the tries, checked in Lean); law 39: `:based-on` is outside the content (D5), read by no verdict, so nothing more is asked | map, D12 ("the statement stands"); sixth pass, law 39 |

Rule 4: both said of two reached lines (`twoReachedLinesOfOnePlace`) and of
`nextActAt` under `Table.v5`; neither of every state.

## False and stuck

- Both: run 4's `U_NonInterference.…_false`, K336, the map's verdict D12, the
  core. On edition 4 that history no longer breaks either (`R5/tries/`).
- **Still false on the frozen core, the core's**: `U5`'s last guard, checked
  in Lean. Lane 5 from `firstActs`; owner 1 gives everyone give (no see) on
  part 5; person 4 gives person 9 from it. Against the line without that
  give, person 7 meets every hypothesis (the give is hidden from her by law
  28: not holder, not giver, no lender above, not owner), but the core's
  `Line.rightsSeenBy (.person 7)` differs: its giver branch reads `x.heldBy`.
  The cause is mend E (pilot)'s line in `R5/next-edition.md`; a line for U
  is appended. One person and her agents do not reach it (two persons give).
- No stuck statement in U. Pending marks: none dropped (section L, "finer
  counts", still open).

## Pairs (`proofs/Machine/LawsPairs/U_NonInterference.lean`, namespace `U5`)

On `T6`'s lane. Taken: the owner's give to everyone (the non-owner's refused is
`T6`'s); not hidden from person 4, and shown to her. Hidden: the owner's give
to person 5 on part 6. Hypotheses together: two reached lines (with and without
that give), one base record, `differOnlyInHiddenUnder` for person 4, `sent`
equal but for `before`; `seenBy` and `rightsSeenBy` agree. The core's: above.

## What the core still needs

The giver branch of `Line.rightsSeenBy` (and `endBacked`'s `.giverById`,
`namesSee`) to read `it.giver`, as E's line says; then U's guard turns.

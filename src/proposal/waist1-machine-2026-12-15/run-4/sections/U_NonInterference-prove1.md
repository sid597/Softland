# U_NonInterference: prove, tier 1 (run 4, stage 3)

Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed3.U_NonInterference_Proofs` → "Build completed successfully"; grep for sorry, native_decide, axiom: only the comment line. File: `proofs/Machine/Proofs/Ed3/U_NonInterference_Proofs.lean`. Axioms (the breaker's run of the same proofs, scratch `breakU.lean`): `[propext]`.

**Proved false (2):** `nonInterference_false`, `nonInterferenceForNamesNotHidden_false`.
- Both at a reached line: two lines of lane 5 (`U4.hB ++ [lendR, reactRow]` against `U4.hB ++ [lendR]`), `twoReachedLinesOfOnePlace` by `ReachedWhole`, equal states (so `Sent.butBefore` of `sent` equal), `differOnlyInHiddenUnder` true. Not an unreached state.
- Cause: C12 (law 40, `Line.seenBy` reads `Judged.root`, and `actRoot` counts the stored reaction's refused row to person 4 on her lend). A line was added to `next-edition.md` (not on it before).
- Contract: no (the proof is by `decide +kernel` on the pair, as the breaker's).

**Not closed:** none; the section's two statements are both false.

Not checked: the hypothesis `Sent.butBefore` equal was used through equal states; I changed the breaker's `sent` equal to the statement's `butBefore` (checked by the build).

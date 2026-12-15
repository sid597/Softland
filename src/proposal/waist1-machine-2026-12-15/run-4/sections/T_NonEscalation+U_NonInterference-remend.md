# T_NonEscalation and U_NonInterference: the second mend (run 4, stage 3, step 3)

Judge, from `proofs/`: `timeout 900 lake build Machine.Laws.T_NonEscalation Machine.LawsPairs.T_NonEscalation Machine.Laws.U_NonInterference Machine.LawsPairs.U_NonInterference` → "Build completed successfully (23 jobs)", no error (first run failed on a missing import in U's pairs, mended).

| Break | Taken as |
|---|---|
| `T_NonEscalation.nonEscalation`: weak (part 4, a lend of a maker right) | **Mended.** Part 4's right clause now leaves out a `.lent` with payload `.body .none`; a new clause asks it `lendsHerMakerRight` (new def: from a live `.maker` item its sender holds, to an agent made from her, laws 24, 55, 60 R1). Pair `LawsPairs.T5`: the breaker's `lendMaker` at `Reached.lean`'s base is taken and meets the clause; to agent ⟨5,9⟩ refused `.backed` and fails it; sent by person 5 refused `.code` and fails it (`#guard`s, in the judge). |
| `U_NonInterference.nonInterference`: core | **Marked.** Words kept; comment: "False on the frozen core (breaker, checked in Lean)", history `U4.hB ++ [lendR, reactRow]` vs `U4.hB ++ [lendR]`, `BreakU.nonInterference_false`. |
| `U_NonInterference.nonInterference`: weak (`sent`) | **Mended.** Hypothesis now `Sent.butBefore l₁.state.sent = Sent.butBefore l₂.state.sent` (new def: `before` set to 0; law 36). Pair in `U4`: `hSA`/`hSB` (breaker's `sentDiffers`) differ in `sent`, agree under `butBefore`, so the hypothesis admits them (`#guard`). |
| `U_NonInterference.nonInterferenceForNamesNotHidden`: core | **Marked**, as above, `BreakU.nonInterferenceForNamesNotHidden_false`. |
| `U_NonInterference.nonInterferenceForNamesNotHidden`: weak (`sent`) | **Mended**, as `nonInterference`; same pair. |

The core break stands after the `sent` mend: in that pair the two states are equal, so `sent` is too (breaker's `#guard`).
I hold the breaker right on the core: law 40 says "and by nobody else", and law 43 says "A lender learns nothing of a borrower's writes in a part she cannot see".

What shows it: the build above; the scratch probe `proofs/.lake/scratch/T_NonEscalation+U_NonInterference/remend-probe.lean` (`lake env lean`, T verdicts taken/backed/code with the clause true/false/false).
Not done: T's by-hand break (part 1, ids as sent) was not named as checked in Lean, so it was not taken. No line added to `next-edition.md` (not a file this brief lists); U's core break needs one (C12, `Line.seenBy`).
For the arbiter: none.

# U_NonInterference: prove (stage 2, first try)

File: `proofs/Machine/Proofs/Laws/U_NonInterference_Proofs.lean`.
Judge: `timeout 900 lake build Machine.Proofs.Laws.U_NonInterference_Proofs`
built (10 s). No `sorry`, no `native_decide`, no new axiom (`decide +kernel`
only).

## Proved false
- `nonInterference_false : ¬ Machine.Laws.nonInterference`. Witness: the pair
  `clash` (B1). base `b0`, state `lane3`, `h₁ = hDark ++ [dWrite6]`,
  `h₂ = hDark ++ [aRow, dWrite6]`, `p = 4`, act `clash` (person 4's row in
  part 6 under id 500). `wellMade`, `differOnlyInHiddenFor` and the equal
  `later` of stamp and place clock are checked by `decide +kernel`; the
  answers are `.judged T` and `.judged (R .live)`. (`blindReplaces` is
  not needed.)

## Second try (opus): `nonInterferenceForNamesNotHidden` proved false
File `proofs/Machine/Proofs/Laws/U_NonInterference_Proofs2.lean`, theorem
`nonInterferenceForNamesNotHidden_false`; built, axioms `[propext]` only.
Nothing hidden is used: the judge reads `State.sent` (who sent each taken
fixed-path act, law 21), which `differOnlyInHiddenFor` does not hold equal,
and a non-owner gets no receipt of an owner's close. `lane3t`; A challenges B;
A and C give voices for a close and for D's removal of B by silence; the close
is sent by B (`u2HB`) or by A (`u2HA`). Alike for D (person 4). D's removal at
time 20: `.judged (R .close)` after `u2HB` (B's close stopped her clock, level
1), `.judged T` after `u2HA` (rests on silence, level 0). For the next edition:
the hypothesis needs `sent` (or the record's senders of fixed-path acts) the
same, or says the fixed path's senders are let through. No id leak found:
ids the judge finds outside `a.named` (voice content ends and `under`, lend
chains, `sent` ends) cannot be hidden items, or give level 0 (row, hold).

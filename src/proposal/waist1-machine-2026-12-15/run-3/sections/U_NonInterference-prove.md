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

## Not closed
- `nonInterferenceForNamesNotHidden`. Not attempted past reading: it asks that
  the judge, over the 2400-line core, for any history pair whose final lines
  differ only in hidden material, depends only on what she may see (rules,
  limit counts, lend chains, `judgingPoint`, `live`/`backed` checks on named
  ids). That needs a locality lemma for `judge`/`step` over every act kind and
  rule, with only the end state given (no step-wise relation between h₁ and
  h₂). It is the large piece; a session that takes it should first try to
  break it by search over small families (an id she does not name but the
  judge looks up, e.g. an unnamed start id or a `standsOn` row), since the
  hypothesis `namesNothingHiddenFrom` reads only `a.named`.

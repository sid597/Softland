# T_NonEscalation, prove after neon (run 5, stage 4; opus, one session for E, H, T, U)

Frozen core `28c5f962`. No new file: `nonEscalation` is not closed and stays listed in
`LawsCheck.lean` with what it needs. `T_NonEscalation_Proofs`, `2` still build (their pieces do
not say part 4's new clauses).

- Not closed: `nonEscalation`. What it needs, as before (parts 1, 3, 4's lend of `.body .none`,
  5; see LawsCheck's line), and for part 4's two new clauses (W11): (a) a give's source does not
  hang and carries give: `E_Permissions3.give_src` gives `it.hangs = false` (an ownership's from
  its reached shape), `s.give` is asked in both give branches of `starterOk`; (b) a lend to
  everyone is refused by `starterOk`'s lend branch (`.everyone => false`). Neither looks false;
  both are lemmas of about the size of `give_src`. Not tried in the budget: the statement as a
  whole stays stuck on parts 1, 3 and 5.
- Proved false: none. Steps that died by evaluation: none.

# E_Permissions: the second mend (stage 3, step 3; opus), on `Frozen: 28c5f962`

Breaks taken: 1 (the breaker's checked break 1, `weak`). Mended 1, marked core 0, for the arbiter 0.

- **onlyAnOwnerGivesToEveryone: mended.** The clause now reads a start of kind
  `.given`, `.lent` or `.release` held by everyone (was `.given` only): what is
  taken comes from a live ownership of the sender's own, named, carrying give.
  Grounds: law 24, "the right to give reaches named parties ... only an owner
  gives to everyone"; a lend passes a right as a give does (the section's first
  statement reads both), so a permission's lend to everyone is the right to give
  reaching everyone. It does not pin the open half (whether an owner may lend to
  everyone), as the breaker asked. A release is added beside the lend because it
  is a lend (law 25, and `agentsRunsAndReactionsOnlyBorrow` reads it as one); the
  core refuses every start held by everyone but a give or a narrowing
  (`Core.lean:1954`), so the clause is empty for both on the frozen core.
- **The pair** (`LawsPairs/E_Permissions.lean`, `E5`, after the give guards):
  the breaker's history, person 4 lending see to everyone from `G` (`lendAll`):
  refused `.backed` by the core; its one start is `.lent` to everyone from `G`;
  `G` is a give held by person 4 whose right now carries give, and person 4
  holds no ownership, so the mended clause's `∃ o` fails on the mutant's
  verdict. Also the owner's own lend to everyone: refused by the core (D6).

Judge, from `proofs/`:
`timeout 900 lake build Machine.Laws.E_Permissions Machine.LawsPairs.E_Permissions`:
"Build completed successfully (19 jobs)"; one warning, frozen `Reached.lean:283`
(unused simp argument), not this section's.

Not checked in Lean: the breaker's `the_three_stand_of_the_mutant` rerun against
the mended text (by hand: on the mutant's taken `lendAll`, the clause asks an
ownership of person 4's as `st.src`, and `G` is not one, as the guards show).
No proof file under `Proofs/` names this statement (grep of `proofs/`, outside
`.lake`). Rule 7: of 1 checked break, mended 1, core 0, arbiter 0.

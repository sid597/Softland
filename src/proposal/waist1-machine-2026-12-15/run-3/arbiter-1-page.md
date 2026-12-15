# Arbiter page 1: the menders against neon, after neon's round

Neon (`R3/check-neon-2.md`) broke statements and marked the breaks
**checked in Lean**. For the breaks below, the section's mender wrote that
neon is wrong. Each is one disagreement in writing. Settle each one from
the law (`proofs/LAWS.md` at its fourth pass) and the two texts. The core
is frozen at `d7a609cc`.

For each disagreement: neon's words are in `check-neon-2.md` section 3, in
the section's window (A 258-278, B 279-308, D 318-383, F 418-450, U
526-534), with its Lean in section 6. The mender's words are under
"After neon" in `R3/sections/<X>-mend.md`.

| # | Section | Statement (and break) | Mender's file |
|---|---|---|---|
| 1 | B | the lane inside a picked id (the mender: a Line has no lane number; kept from its earlier answer K3) | `B_Judging-mend.md` |
| 2 | B | `anActStandsOnlyOnRightsSheHolds` or the statement neon names on a maker right (the mender: a maker is not a right she must hold, law 55's draft standing) | `B_Judging-mend.md` |
| 3 | B | "or none where it needs one" (the mender: already carried by `aVerdictReadsHerStandingOnlyFromTheIdsItNames`) | `B_Judging-mend.md` |
| 4 | D | `onlyAPersonIsAnOwner` | `D_Owners-mend.md` |
| 5 | D | `theOwnerStateIsWhatTheActSays` | `D_Owners-mend.md` |
| 6 | D | `aSecondChallengeChangesNothing`, neon's break 2 (the mender: law 21 lets the clock move forward with taken acts) | `D_Owners-mend.md` |
| 7 | F | `onlyAPersonSaysWhoseAgentIsHers` (neon 55) | `F_Identity-mend.md` |
| 8 | F | `onlyAPersonAddsAKeyForHerself`, point (a) (neon 54) | `F_Identity-mend.md` |
| 9 | U | `nonInterference`, neon's break 3 (the mender: the run-2 points, answered) | `U_NonInterference-mend.md` |

The judge for any change you make to a statement: from `proofs/`,
`timeout 900 lake build Machine.Laws.<X> Machine.LawsPairs.<X>`. If you
change a statement, say so: its proof must then be redone, and the runner
starts a prover. Write `R3/arbiter-1.md`.

import Machine.LawsPairs.Fixtures
import Machine.LawsPairs.A_Record
import Machine.LawsPairs.B_Judging
import Machine.LawsPairs.C_StoredCode
import Machine.LawsPairs.D_Owners
import Machine.LawsPairs.E_Permissions
import Machine.LawsPairs.F_Identity
import Machine.LawsPairs.G_PartsReading
import Machine.LawsPairs.H_Reactions
import Machine.LawsPairs.I_Beside
import Machine.LawsPairs.J_Limits
import Machine.LawsPairs.S_DualSilence
import Machine.LawsPairs.T_NonEscalation
import Machine.LawsPairs.U_NonInterference


/-!
# Test pairs for the statements of the laws

For each statement of `Machine/Laws.lean`, short histories in which the
guarded act is taken and in which it is refused, both run by the machine and
checked by evaluation (`#guard`). For a statement with hypotheses, one check
shows a history that meets them. Nothing here is a proof.

The fixtures are those of `Machine/Pairs.lean`: persons 1 (A), 2 (B), 3 (C),
4 (D); the lane `lane3` of A, B and C with T = 2; sign-in ways 7 and 8.

A comment `-- name` opens the checks of the statement `Laws.name`. Three
statements are false of the core as it stands; their checks run the history
that breaks them and are marked **the break**. A check marked "not a
statement" records a finding of the report.
-/

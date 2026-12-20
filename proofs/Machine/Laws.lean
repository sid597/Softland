import Machine.Laws.A_Record
import Machine.Laws.B_Judging
import Machine.Laws.C_StoredCode
import Machine.Laws.D_Owners
import Machine.Laws.E_Permissions
import Machine.Laws.F_Identity
import Machine.Laws.G_PartsReading
import Machine.Laws.H_Reactions
import Machine.Laws.I_Beside
import Machine.Laws.J_Limits
import Machine.Laws.S_DualSilence
import Machine.Laws.T_NonEscalation
import Machine.Laws.U_NonInterference


/-!
# The laws of the third pass, stated on the machine

`proofs/LAWS.md` as committed in `a1bb6a51` ("v3"), law by law: each sentence
of a law that `Machine/Statements.lean` did not state, and that can be said of
the machine of `Machine/Core.lean`, is a named `Prop` here. None is proved
here. `Machine/LawsPairs.lean` holds a test pair for each;
`archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-2/gate-1-report.md` has a row for
every law, with the old statements beside the new.

Every line is a session's. `proofs/LAWS.md` is the authority.

**How to read a comment.** Above each statement: the laws, the sentence it
states in quotes, and what it is claimed for: `Table.v3` alone, or every
table.

**Pending** marks a statement that rests on a matter that is not decided, and
names it: a line of `LAWS.md` section L; a question of `PASS-3.md`, "After the
third pass" (P15 to P18, L20 to L32); or a law that the check of the laws
against Sid's words failed ("step 0: law n", `run-2/check-laws-v3.md`). A
pending statement is written for the law as it stands.

**False of the core as it stands** marks three statements that say what their
law says and that the core breaks. `LawsPairs.lean` runs the history for each.
They are `aLimitAppliesOnlyToWritesAndGives` (law 19),
`systemOwnsNothingAndWritesNoFact` (law 23) and `oneCountAppliesToEveryParty`
(law 43).

**What a statement leans on.** A statement reads a state through the core's
own readers: `stands`, `ownerState`, `find`, `actRoot`, `countFor`, `timedOut`
and the like. It says nothing of whether such a reader is right, except where
it is about the reader itself: `anActIsJudgedAtTheLaterOfItsStampAndItsPlace`
(`judgingPoint`), `whoMaySee` (`maySee`),
`aPermissionIsOnOnePartAndGivesWhatItSays` (`rightOn`),
`aPermissionIsSeenByTheSameFour` (`Line.rightsSeenBy`),
`theBasesRecordIsItsLinesPolicy` (`policyOf`). Where a law is about what a
function of the core decides, the statement says it again in its own words
(`LawsDefs.lean`), so that a core in which that function was wrong would break
the statement.

The two that were asked for by name are at the end: `nonEscalation` and
`nonInterference`.
-/

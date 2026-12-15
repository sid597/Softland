import Machine.Core
import Machine.Statements
import Machine.Pairs
import Machine.Proofs.Basic
import Machine.Proofs.Shape
import Machine.Proofs.Silence
import Machine.Proofs.Chains
import Machine.Proofs.Floor
import Machine.Proofs.Found
-- Not built on edition 3 (run 3's older-75 proofs, turned by the frozen core
-- and not finished by run 4's older-75 tier; see R4/lawscheck-report.md):
-- Grounding (killed at 44 GB, exit 137), CleanEnd, Findings (2 errors), Mend,
-- Timed, ThirdPass and Check, which counts the older 75 statements.
-- import Machine.Proofs.Grounding
-- import Machine.Proofs.CleanEnd
-- import Machine.Proofs.Findings
-- import Machine.Proofs.Mend
-- import Machine.Proofs.Timed
-- import Machine.Proofs.ThirdPass
-- import Machine.Proofs.Check
import Machine.Laws
import Machine.LawsPairs
import Machine.Edition2Pairs
import Machine.Edition3Pairs
import Machine.Proofs.LawsCheck

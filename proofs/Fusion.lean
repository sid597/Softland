import Fusion.Query
import Fusion.Tables
import Fusion.FoldSpec
import Fusion.Invariants
import Fusion.Updates
import Fusion.Proofs
import Fusion.Bounds
import Fusion.Replay

/-!
# Fusion

The root of the library `Fusion` (`lake build Fusion`): the fold machine of
`Machine/Core.lean` against a store with bounded tables, and replay under
every interleaving. Opened 15 December 2026 for run 2; the files under
`Fusion/` are written by the session that the brief
`archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-2/fusion.md` is given to.
-/

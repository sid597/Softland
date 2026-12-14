/-
  WaistOvernight.lean

  Root module for the Waist 1 + Waist 2 Lean 4 Formalization (`leanprover/lean4:v4.36.0`).
  Zero external dependencies, 0 `sorry`, 0 custom `axiom`s.

  - Side A (Waist 1 Safety, Liveness/Reachability, & Line-4 Read-Slice Non-Interference):
    * `WaistOvernight.Core`
    * `WaistOvernight.Safety`
    * `WaistOvernight.ReadSlice`
  - Side B (~15-Node Tagged-Tree Metered Evaluator, Executable `W2.1–W2.8` Seed AST Bundles, & Waist 1 ↔ 2 Bridge):
    * `WaistOvernight.TreeEval`
    * `WaistOvernight.Waist2`
    * `WaistOvernight.Bridge`
-/

import WaistOvernight.Core
import WaistOvernight.Safety
import WaistOvernight.ReadSlice
import WaistOvernight.TreeEval
import WaistOvernight.Waist2
import WaistOvernight.Bridge

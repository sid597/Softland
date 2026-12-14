import Lean
import Machine.Proofs.Findings
import Machine.Proofs.CleanEnd
import Machine.Proofs.Shape
import Machine.Proofs.Silence

/-!
# Every statement has its proof

Read from the compiled files, not from a list kept by hand: for each `Prop`
that `Machine/Statements.lean` names, `Machine.Proofs` holds a theorem of the
same name whose type is that statement, and it rests on no axiom but Lean's
three (`propext`, `Classical.choice`, `Quot.sound`). `sorry` and
`native_decide` both show up as axioms, so either fails the build here.
-/

open Lean Elab Command in
run_cmd do
  let env ← getEnv
  let some idx := env.getModuleIdx? `Machine.Statements | throwError "no Machine.Statements"
  let allowed : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let mut proved : Nat := 0
  for n in env.header.moduleData[idx.toNat]!.constNames do
    let some (.defnInfo d) := env.find? n | continue
    unless d.type == .sort .zero do continue
    let p := `Machine.Proofs ++ n.replacePrefix `Machine .anonymous
    let some (.thmInfo th) := env.find? p | throwError "no proof of {n}"
    unless th.type == .const n [] do throwError "{p} is not a proof of {n}"
    for ax in ← liftCoreM (collectAxioms p) do
      unless allowed.contains ax do throwError "{p} rests on {ax}"
    proved := proved + 1
  unless proved == 46 do throwError "{proved} statements proved, not 46"

import Lean
import Machine.Proofs.CleanEnd
import Machine.Proofs.ThirdPass

/-!
# Every statement has its proof, or is listed as stuck

Read from the compiled files, not from a list kept by hand: for each `Prop`
that `Machine/Statements.lean` names, `Machine.Proofs` holds a theorem of the
same name whose type is that statement, and it rests on no axiom but Lean's
three (`propext`, `Classical.choice`, `Quot.sound`). `sorry` and
`native_decide` both show up as axioms, so either fails the build here.

A statement that could not be proved is listed in `stuck` below, by name, with
one line saying why; one shown to be false also names the checked theorem that
holds the history against it. A listed statement must have no proof of its
own name. The build passes when every statement is proved or listed, and the
two counts add up to the number of statements, which is named here.
-/

open Lean Elab Command in
run_cmd do
  /- (statement, why, the theorem that shows it false if it is false) -/
  let stuck : List (Name × String × Option Name) := []
  let statements : Nat := 75
  let env ← getEnv
  let some idx := env.getModuleIdx? `Machine.Statements | throwError "no Machine.Statements"
  let allowed : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let mut proved : Nat := 0
  let mut listed : Nat := 0
  for n in env.header.moduleData[idx.toNat]!.constNames do
    let some (.defnInfo d) := env.find? n | continue
    unless d.type == .sort .zero do continue
    let p := `Machine.Proofs ++ n.replacePrefix `Machine .anonymous
    if let some (_, _, w) := stuck.find? (·.1 == n) then
      if (env.find? p).isSome then throwError "{n} is listed as stuck, and {p} exists"
      if let some w := w then
        let some (.thmInfo _) := env.find? w | throwError "{w}, against {n}, is not a theorem"
        for ax in ← liftCoreM (collectAxioms w) do
          unless allowed.contains ax do throwError "{w} rests on {ax}"
      listed := listed + 1
      continue
    let some (.thmInfo th) := env.find? p | throwError "no proof of {n}"
    unless th.type == .const n [] do throwError "{p} is not a proof of {n}"
    for ax in ← liftCoreM (collectAxioms p) do
      unless allowed.contains ax do throwError "{p} rests on {ax}"
    proved := proved + 1
  for (n, _, _) in stuck do
    unless (env.find? n).isSome do throwError "{n} is listed as stuck and is no statement"
  unless proved + listed == statements do
    throwError "{proved} statements proved and {listed} listed, not {statements}"
  logInfo m!"{proved} statements proved, {listed} stuck or false, of {statements}"

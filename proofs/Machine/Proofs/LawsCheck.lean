import Lean
import Machine.LawsPairs
import Machine.Proofs.Laws.ADClock
import Machine.Proofs.Laws.ADCode
import Machine.Proofs.Laws.ADMustTake
import Machine.Proofs.Laws.ADOwners
import Machine.Proofs.Laws.ADPersons
import Machine.Proofs.Laws.ADRecord
import Machine.Proofs.Laws.ADWellMade
import Machine.Proofs.Laws.EZBasedOn
import Machine.Proofs.Laws.EZBasic
import Machine.Proofs.Laws.EZCongruence
import Machine.Proofs.Laws.EZEscalation
import Machine.Proofs.Laws.EZFalse
import Machine.Proofs.Laws.EZIdentity
import Machine.Proofs.Laws.EZKeys
import Machine.Proofs.Laws.EZLimits
import Machine.Proofs.Laws.EZNonEscalation
import Machine.Proofs.Laws.EZPermissions
import Machine.Proofs.Laws.EZReading
import Machine.Proofs.Laws.EZSilence
import Machine.Proofs.Laws.EZWrite

/-!
# Every statement of `Machine/Laws.lean` has its proof, or is listed

As `Check.lean` does for `Machine/Statements.lean`. Read from the compiled
files, not from a list kept by hand: for each `Prop` that `Machine/Laws.lean`
names, `Machine.Proofs.Laws` holds a theorem of the same name whose type is
that statement, and it rests on no axiom but Lean's three (`propext`,
`Classical.choice`, `Quot.sound`). `sorry` and `native_decide` both show up as
axioms, so either fails the build here.

A statement that is not proved is listed in `stuck` below, by name, with one
line saying why; one shown to be false also names the checked theorem that
holds the history against it. A listed statement must have no proof of its
own name. The build passes when every statement is proved or listed, and the
two counts add up to the number of statements, which is named here.

Written 15 December 2026 by the main session of run 2, from the two halves of
the proof loop (`proofs-report-2-AD.md`, `proofs-report-2-EZ.md`). A statement
listed here as false says what its law says, as far as its writer could tell:
the list says that the sentence does not hold of `Core.lean`, not which of the
law, the sentence and the core is at fault.
-/

open Lean Elab Command in
run_cmd do
  /- (statement, why, the theorem that shows it false if it is false) -/
  let stuck : List (Name × String × Option Name) := [
    (`Machine.Laws.aSecondRunGivesTheSameTables,
      "false: a store may hold two lanes under one number, and the check that a base point exists reads the first only",
      some `Machine.Proofs.Laws.aSecondRunGivesTheSameTables_false),
    (`Machine.Laws.aLimitAppliesOnlyToWritesAndGives,
      "false of the core (law 19): a voice that names a give is refused in a limit's name on the fixed path",
      some `Machine.Proofs.Laws.aLimitAppliesOnlyToWritesAndGives_false),
    (`Machine.Laws.systemOwnsNothingAndWritesNoFact,
      "false of the core (law 23): a right can be lent to :system, which then writes a row",
      some `Machine.Proofs.Laws.systemOwnsNothingAndWritesNoFact_false),
    (`Machine.Laws.oneCountAppliesToEveryParty,
      "false of the core (laws 43, 44): a borrower's rows are counted to her lender and she is held against her own count",
      some `Machine.Proofs.Laws.oneCountAppliesToEveryParty_false),
    (`Machine.Laws.bytesAndAVaultEntryAreErasedByTheirPersonOrByT,
      "false: a hold on the fixed path under a timed-out seat's id is erased below T by silence; the state is not well made",
      some `Machine.Proofs.Laws.bytesAndAVaultEntryAreErasedByTheirPersonOrByT_false),
    (`Machine.Laws.nonInterference,
      "false of the core: a writer who cannot see stands on her own row, and whether it is the latest tells her of another's write",
      some `Machine.Proofs.Laws.nonInterference_false)]
  let statements : Nat := 99
  let env ← getEnv
  let mut consts : Array Name := #[]
  for i in [0:env.header.moduleNames.size] do
    if Name.isPrefixOf `Machine.Laws env.header.moduleNames[i]! && env.header.moduleNames[i]! != `Machine.Laws then
      consts := consts ++ env.header.moduleData[i]!.constNames
  let allowed : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let mut proved : Nat := 0
  let mut listed : Nat := 0
  for n in consts do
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
  logInfo m!"{proved} statements of the laws proved, {listed} stuck or false, of {statements}"

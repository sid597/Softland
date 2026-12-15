import Lean
import Machine.Laws
import Machine.Proofs.Laws.A_Record_Proofs2
import Machine.Proofs.Laws.A_Record_Proofs3
import Machine.Proofs.Laws.A_Record_Proofs4
import Machine.Proofs.Laws.A_Record_Proofs
import Machine.Proofs.Laws.B_Judging_Proofs2
import Machine.Proofs.Laws.B_Judging_Proofs3
import Machine.Proofs.Laws.B_Judging_Proofs4
import Machine.Proofs.Laws.B_Judging_Proofs
import Machine.Proofs.Laws.C_StoredCode_Proofs2
import Machine.Proofs.Laws.C_StoredCode_Proofs3
import Machine.Proofs.Laws.C_StoredCode_Proofs
import Machine.Proofs.Laws.D_Owners_Proofs2
import Machine.Proofs.Laws.D_Owners_Proofs3
import Machine.Proofs.Laws.D_Owners_Proofs4
import Machine.Proofs.Laws.D_Owners_Proofs5
import Machine.Proofs.Laws.D_Owners_Proofs6
import Machine.Proofs.Laws.D_Owners_Proofs
import Machine.Proofs.Laws.E_Permissions_Proofs2
import Machine.Proofs.Laws.E_Permissions_Proofs3
import Machine.Proofs.Laws.E_Permissions_Proofs
import Machine.Proofs.Laws.F_Identity_Proofs2
import Machine.Proofs.Laws.F_Identity_Proofs3
import Machine.Proofs.Laws.F_Identity_Proofs4
import Machine.Proofs.Laws.F_Identity_Proofs5
import Machine.Proofs.Laws.F_Identity_Proofs6
import Machine.Proofs.Laws.F_Identity_Proofs
import Machine.Proofs.Laws.G_PartsReading_Proofs2
import Machine.Proofs.Laws.G_PartsReading_Proofs3
import Machine.Proofs.Laws.G_PartsReading_Proofs4
import Machine.Proofs.Laws.G_PartsReading_Proofs
import Machine.Proofs.Laws.H_Reactions_Proofs
import Machine.Proofs.Laws.I_Beside_Proofs2
import Machine.Proofs.Laws.I_Beside_Proofs
import Machine.Proofs.Laws.J_Limits_Proofs2
import Machine.Proofs.Laws.J_Limits_Proofs
import Machine.Proofs.Laws.S_DualSilence_Proofs
import Machine.Proofs.Laws.T_NonEscalation_Proofs
import Machine.Proofs.Laws.U_NonInterference_Proofs2
import Machine.Proofs.Laws.U_NonInterference_Proofs

/-!
# Every statement of `Machine/Laws/*.lean` is proved, proved false, or listed stuck

As `Check.lean` does for `Machine/Statements.lean`. Read from the compiled
files, not from a list kept by hand: for each `Prop` that a module under
`Machine.Laws` names, the modules under `Machine.Proofs.Laws` (the proof files
of run 3, one or more per section) hold a theorem whose type is that
statement, and it rests on no axiom but Lean's three (`propext`,
`Classical.choice`, `Quot.sound`). `sorry` and `native_decide` both show up as
axioms, so either fails the build here. The theorem is found by its type, not
by its name: the proof files keep their helpers and results in their own
namespaces.

A statement that has no proof is listed in `listed` below, by name, with one
line saying why. One that is proved false names the theorem
`<name>_false : ¬ <name>` that holds it, and that theorem must have exactly
that type and rest on the same three axioms; one listed with no theorem is
stuck. A listed statement must have no proof of its own, a statement with a
negation must be listed with it, and the build passes when every statement is
proved or listed and the three counts add up to the number of statements,
which is named here.

Run 3, 15 December 2026, from the prove reports `R3/sections/*-prove*.md`. A
statement listed as false says that the sentence does not hold of `Core.lean`
(frozen), not which of the law, the sentence and the core is at fault; the
reason is in its section's prove report.
-/

open Lean Elab Command in
run_cmd do
  /- (statement, why, the theorem that shows it false if it is false) -/
  let listed : List (Name × String × Option Name) := [
    (`Machine.Laws.aResendChangesNothing,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.Laws.aResendChangesNothing_false),
    (`Machine.Laws.anActStandsOnlyOnRightsSheHolds,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.BJudging.anActStandsOnlyOnRightsSheHolds_false),
    (`Machine.Laws.anIdIsMadeForItsLane,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.BJudging4.anIdIsMadeForItsLane_false),
    (`Machine.Laws.aTakenWriteIsWithinTheLimitInForce,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.BJudging2.aTakenWriteIsWithinTheLimitInForce_false),
    (`Machine.Laws.aVerdictReadsHerStandingOnlyFromTheIdsItNames,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.BJudging.aVerdictReadsHerStandingOnlyFromTheIdsItNames_false),
    (`Machine.Laws.anActComesThroughALiveSignInWay,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.BJudging.anActComesThroughALiveSignInWay_false),
    (`Machine.Laws.aStoredRuleCanOnlyRefuse,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.Laws.aStoredRuleCanOnlyRefuse_false),
    (`Machine.Laws.herAnswerStopsHerClock,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.D5.herAnswerStopsHerClock_false),
    (`Machine.Laws.anOwnerMayChallengeAnother,
      "not begun: needs a full positive verdict (liveWith, every clause of Backed, startBacked, refuser at level 0) (D prove 4)",
      none),
    (`Machine.Laws.aPersonWhoHasSignedInMakesALane,
      "not begun (out of rounds): the same full unfolding of judge as anIAmHereIsTakenWhileSheOwns plus payloadOk, lawfulState, mayMake and mustSign; no counterexample seen (D prove 5)",
      none),
    (`Machine.Laws.anOwnerActIsJudgedByTheStateItLeaves,
      "not closed, probes all taken and no counterexample; a full positive Backed (liveWith, startBacked, endBacked, tBacked, mustSign) is left (D prove 6)",
      none),
    (`Machine.Laws.aSecondChallengeChangesNothing,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.D5.aSecondChallengeChangesNothing_false),
    (`Machine.Laws.aWellMadeStateStaysWellMade,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.DOwners1.aWellMadeStateStaysWellMade_false),
    (`Machine.Laws.aLimitAppliesOnlyToWritesAndGives,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.DOwners1.aLimitAppliesOnlyToWritesAndGives_false),
    (`Machine.Laws.anActThatTakesTPassesInOneWay,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.D6.anActThatTakesTPassesInOneWay_false),
    (`Machine.Laws.aRemovalBySilenceIsTaken,
      "not closed, no counterexample: the same full positive Backed as anOwnerActIsJudgedByTheStateItLeaves plus levelAt 0 through restsOnSilence (D prove 6)",
      none),
    (`Machine.Laws.theOwnerStateSaysWhoOwns,
      "not begun: needs the whole-core invariant ownersAsSaid over every taken act and runBase (D prove 3)",
      none),
    (`Machine.Laws.aVoiceIsItsOwnersOwnAct,
      "looked at, not written: needs an ownerState-exists invariant, stands o.id in an agent's draft lane (a possible break, not probed) and the lent chain (D prove 3)",
      none),
    (`Machine.Laws.whoMayMakeALaneIsThePolicys,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.DOwners2.whoMayMakeALaneIsThePolicys_false),
    (`Machine.Laws.aVoiceIsUsedUpByTheActItLetsThrough,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.DOwners1.aVoiceIsUsedUpByTheActItLetsThrough_false),
    (`Machine.Laws.onlyAnOwnerChallengesAnother,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.DOwners4.onlyAnOwnerChallengesAnother_false),
    (`Machine.Laws.whatAClosedLaneTakes,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.DOwners2.whatAClosedLaneTakes_false),
    (`Machine.Laws.systemOwnsNothingAndWritesNoFact,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.DOwners2.systemOwnsNothingAndWritesNoFact_false),
    (`Machine.Laws.aPermissionIsEndedByOneOfFour,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.E2.aPermissionIsEndedByOneOfFour_false),
    (`Machine.Laws.passingARightToAPersonNeedsTheRightToGive,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.E2.passingARightToAPersonNeedsTheRightToGive_false),
    (`Machine.Laws.whoMaySee,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.E.whoMaySee_false),
    (`Machine.Laws.agentsRunsAndReactionsOnlyBorrow,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.E.agentsRunsAndReactionsOnlyBorrow_false),
    (`Machine.Laws.aPermissionIsSeenByTheSameFour,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.E.aPermissionIsSeenByTheSameFour_false),
    (`Machine.Laws.aNarrowingKeepsTheIdAndCapsWhatWasLent,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.E.aNarrowingKeepsTheIdAndCapsWhatWasLent_false),
    (`Machine.Laws.aWriteNeedsTheRightToWrite,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.E2.aWriteNeedsTheRightToWrite_false),
    (`Machine.Laws.everyKindSitsWhereTheTableSays,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.FIdentity.everyKindSitsWhereTheTableSays_false),
    (`Machine.Laws.anOwnerCountsOnce,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.FIdentity5.anOwnerCountsOnce_false),
    (`Machine.Laws.anActOnHerKeysIsSigned,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.FIdentity.anActOnHerKeysIsSigned_false),
    (`Machine.Laws.everyActOnTheFixedPathIsSigned,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.FIdentity.everyActOnTheFixedPathIsSigned_false),
    (`Machine.Laws.noRightReachesThePolicyOrAPersonsRecord,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.FIdentity.noRightReachesThePolicyOrAPersonsRecord_false),
    (`Machine.Laws.anAgentIsOnePersonsAgent,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.FIdentity6.anAgentIsOnePersonsAgent_false),
    (`Machine.Laws.replacesNamesARowOfItsCellAndNeedsSee,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.GParts2.replacesNamesARowOfItsCellAndNeedsSee_false),
    (`Machine.Laws.theCodeDoesNotCheckBasedOn,
      "not started (budget): looks true; run 2's congruence of contentOf has to be redone through liveWith/Backed/refuser (G prove)",
      none),
    (`Machine.Laws.aVerdictNeverReadsThroughLayers,
      "first conjunct not closed, no break found: needs the congruence of liveWith/Backed/refuser over started ++ extra and acyclic fuel; second conjunct proved (G prove, fourth try)",
      none),
    (`Machine.Laws.oneCountAppliesToEveryParty,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.H.oneCountAppliesToEveryParty_false),
    (`Machine.Laws.storedCodeWritesOnlyWhereItsCauseSat,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.H.storedCodeWritesOnlyWhereItsCauseSat_false),
    (`Machine.Laws.aChainOfLendsHasAMaximum,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.H.aChainOfLendsHasAMaximum_false),
    (`Machine.Laws.aHoldIsMadeOnlyByUploading,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.IBeside.aHoldIsMadeOnlyByUploading_false),
    (`Machine.Laws.bytesAndAVaultEntryAreErasedByTheirPersonOrByT,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.IBeside.bytesAndAVaultEntryAreErasedByTheirPersonOrByT_false),
    (`Machine.Laws.nonEscalation,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.TNonEscalation.nonEscalation_false),
    (`Machine.Laws.nonInterferenceForNamesNotHidden,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.Laws.nonInterferenceForNamesNotHidden_false),
    (`Machine.Laws.nonInterference,
      "proved false (the reason is in the section's prove report)",
      some `Machine.Proofs.Laws.nonInterference_false)
  ]
  let statements : Nat := 120
  let env ← getEnv
  let mut consts : Array Name := #[]
  let mut thms : Array (Name × Expr) := #[]
  for i in [0:env.header.moduleNames.size] do
    let m := env.header.moduleNames[i]!
    if Name.isPrefixOf `Machine.Laws m && m != `Machine.Laws then
      consts := consts ++ env.header.moduleData[i]!.constNames
    if Name.isPrefixOf `Machine.Proofs.Laws m then
      for n in env.header.moduleData[i]!.constNames do
        if let some (.thmInfo t) := env.find? n then thms := thms.push (n, t.type)
  let allowed : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let mut proved : Nat := 0
  let mut false_ : Nat := 0
  let mut stuck : Nat := 0
  let mut seen : Nat := 0
  for n in consts do
    let some (.defnInfo d) := env.find? n | continue
    unless d.type == .sort .zero do continue
    seen := seen + 1
    let stmt : Expr := .const n []
    let proofs := thms.filter (·.2 == stmt)
    let negs := thms.filter (·.2 == .app (.const ``Not []) stmt)
    if let some (_, _, w) := listed.find? (·.1 == n) then
      unless proofs.isEmpty do throwError "{n} is listed, and {proofs.map (·.1)} proves it"
      if let some w := w then
        unless negs.any (·.1 == w) do throwError "{w} is not a theorem of type ¬ {n}"
        for ax in ← liftCoreM (collectAxioms w) do
          unless allowed.contains ax do throwError "{w} rests on {ax}"
        false_ := false_ + 1
      else
        unless negs.isEmpty do throwError "{n} has a negation {negs.map (·.1)} and is listed as stuck"
        stuck := stuck + 1
      continue
    let some (p, _) := proofs[0]? | throwError "no proof of {n}; negations: {negs.map (·.1)}"
    for ax in ← liftCoreM (collectAxioms p) do
      unless allowed.contains ax do throwError "{p} rests on {ax}"
    proved := proved + 1
  for (n, _, _) in listed do
    unless (env.find? n).isSome do throwError "{n} is listed and is no statement"
  unless seen == statements do throwError "{seen} statements found, not {statements}"
  unless proved + false_ + stuck == statements do
    throwError "{proved} proved, {false_} proved false, {stuck} stuck, not {statements}"
  logInfo m!"{proved} statements of the laws proved, {false_} proved false, {stuck} stuck, of {statements}"

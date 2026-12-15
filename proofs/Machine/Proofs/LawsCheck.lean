import Lean
import Machine.Laws
import Machine.Proofs.Ed3.A_Record_Proofs
import Machine.Proofs.Ed3.A_Record_Proofs2
import Machine.Proofs.Ed3.B_Judging_Proofs
import Machine.Proofs.Ed3.B_Judging_Proofs2
import Machine.Proofs.Ed3.C_StoredCode_Proofs
import Machine.Proofs.Ed3.C_StoredCode_Proofs2
import Machine.Proofs.Ed3.D_Owners_Part1_Proofs
import Machine.Proofs.Ed3.D_Owners_Part1_Proofs2
import Machine.Proofs.Ed3.D_Owners_Part2_Proofs
import Machine.Proofs.Ed3.D_Owners_Part2_Proofs2
import Machine.Proofs.Ed3.D_Owners_Part3_Proofs
import Machine.Proofs.Ed3.D_Owners_Part3_Proofs2
import Machine.Proofs.Ed3.D_Owners_Stuck
import Machine.Proofs.Ed3.D_Owners_Stuck2
import Machine.Proofs.Ed3.E_Permissions_Proofs
import Machine.Proofs.Ed3.E_Permissions_Proofs2
import Machine.Proofs.Ed3.F_Identity_Proofs
import Machine.Proofs.Ed3.F_Identity_Proofs2
import Machine.Proofs.Ed3.G_PartsReading_Proofs
import Machine.Proofs.Ed3.G_PartsReading_Proofs2
import Machine.Proofs.Ed3.H_Reactions_Proofs
import Machine.Proofs.Ed3.H_Reactions_Proofs2
import Machine.Proofs.Ed3.I_Beside_Proofs
import Machine.Proofs.Ed3.J_Limits_Proofs
import Machine.Proofs.Ed3.J_Limits_Proofs2
import Machine.Proofs.Ed3.Reached_Proofs
import Machine.Proofs.Ed3.S_DualSilence_Proofs
import Machine.Proofs.Ed3.T_NonEscalation_Proofs
import Machine.Proofs.Ed3.T_NonEscalation_Proofs2
import Machine.Proofs.Ed3.U_NonInterference_Proofs

/-!
# Every statement of `Machine/Laws/*.lean` is proved, proved false, or listed stuck

As `Check.lean` does for `Machine/Statements.lean`. Read from the compiled
files, not from a list kept by hand: for each `Prop` that a module under
`Machine.Laws` names, the modules under `Machine.Proofs.Ed3` (the proof files
of run 4, on edition 3 of the core, one to three per section) hold a theorem
whose type is that statement, and it rests on no axiom but Lean's three
(`propext`, `Classical.choice`, `Quot.sound`). `sorry` and `native_decide`
both show up as axioms, so either fails the build here. The theorem is found
by its type, not by its name: the proof files keep their helpers and results
in their own namespaces.

A statement that has no proof is listed in `listed` below, by name, with one
line saying why. One that is proved false names the theorem
`<name>_false : ¬ <name>` that holds it, and that theorem must have exactly
that type and rest on the same three axioms; one listed with no theorem is
stuck. A listed statement must have no proof of its own, a statement with a
negation must be listed with it, and the build passes when every statement is
proved or listed and the three counts add up to the number of statements,
which is named here.

Run 4, 15 December 2026, from the prove reports `R4/sections/*-prove*.md` and
`D_Owners-stuck*.md`. A statement listed as false says that the sentence does
not hold of the frozen core (edition 3), not which of the law, the sentence
and the core is at fault; the reason is in its section's prove report, and
each of the ten is false at a state a lane reaches. Run 3's proof files
(`Machine/Proofs/Laws/`) are not imported here: they were written against
edition 2 and do not build on the frozen core.
-/

open Lean Elab Command in
run_cmd do
  /- (statement, why, the theorem that shows it false if it is false) -/
  let listed : List (Name × String × Option Name) := [
    (`Machine.Laws.aVerdictReadsHerStandingOnlyFromTheIdsItNames,
      "proved false at a reached line (B prove 1; the judge's test of what an act ends reads seesItem)",
      some `Machine.Proofs.Ed3.B_Judging.Break.aVerdictReadsHerStandingOnlyFromTheIdsItNames_false),
    (`Machine.Laws.aClosedLaneStaysReadable,
      "proved false at a reached lane of the `.v5` table with the lend started by `.oneOwner` (D part 2 prove 2)",
      some `Machine.Proofs.Ed3.D_Owners_Part22.aClosedLaneStaysReadable_false),
    (`Machine.Laws.anActThatTakesTPassesInOneWay,
      "proved false at a reached lane: a close that also starts an 'I am here' with a `.names` payload takes T (D part 1 prove 2)",
      some `Machine.Proofs.Ed3.D_Owners_Part12.Close.anActThatTakesTPassesInOneWay_false),
    (`Machine.Laws.aVoiceIsUsedUpByTheActItLetsThrough,
      "proved false at a reached lane: two rows of one content, the second taken (D part 1 prove 1)",
      some `Machine.Proofs.Ed3.D_Owners_Part1.Voice.aVoiceIsUsedUpByTheActItLetsThrough_false),
    (`Machine.Laws.whatAClosedLaneTakes,
      "proved false at a reached lane: a voice for an 'I am here' is at level 0 and a closed lane takes it (D part 2 prove 2)",
      some `Machine.Proofs.Ed3.D_Owners_Part22.whatAClosedLaneTakes_false),
    (`Machine.Laws.oneCountAppliesToEveryParty,
      "proved false at a reached lane: the refuser counts all starts, the statement the counted ones (cause C13; H prove 2)",
      some `Machine.Proofs.Ed3.H_Reactions2.oneCountAppliesToEveryParty_false),
    (`Machine.Laws.theCodeHoldsNoLifetimeTotal,
      "proved false at a reached lane: countFor counts what was ended (K270; J prove 1)",
      some `Machine.Proofs.Ed3.J_Limits.theCodeHoldsNoLifetimeTotal_false),
    (`Machine.Laws.nonEscalation,
      "proved false at a reached lane: part 1 says the act as sent, the judge reads the act with made ids (T prove 2)",
      some `Machine.Proofs.Ed3.T_NonEscalation2.nonEscalation_false),
    (`Machine.Laws.nonInterferenceForNamesNotHidden,
      "proved false at a reached line: a stored reaction's refused row counts to person 4 on her lend (cause C12; U prove 1)",
      some `Machine.Proofs.Ed3.U_NonInterference.nonInterferenceForNamesNotHidden_false),
    (`Machine.Laws.nonInterference,
      "proved false at a reached line: the same history as nonInterferenceForNamesNotHidden (cause C12; U prove 1)",
      some `Machine.Proofs.Ed3.U_NonInterference.nonInterference_false),
    (`Machine.Laws.aTakenWriteIsWithinTheLimitInForce,
      "found false at a reached base line by #eval only (a base act is stamped at b.length, a later point makes the record read another policy); the theorem was killed for memory (B prove 2)",
      none),
    (`Machine.Laws.aStoredRuleCanOnlyRefuse,
      "first half not closed (second half proved as `_global`): needs the invariant that every lend chain ends within the line's length, then a congruence of judge over started ++ [rule]; no counterexample in 90576 cases (C prove 2)",
      none),
    (`Machine.Laws.anOwnerActIsJudgedByTheStateItLeaves,
      "not closed, no counterexample looked for: a full positive Backed is left (startBacked of the owner state by .winning, endBacked of each ended ownership, ownership starts by .ownerAct) (D stuck 2)",
      none),
    (`Machine.Laws.aSecondChallengeChangesNothing,
      "not written: needs the invariant that every item on the fixed path is stamped at or before the line's reached point there (D part 3 prove 2)",
      none),
    (`Machine.Laws.aWellMadeStateStaysWellMade,
      "not begun: needs ownersAsSaid of every reached state and what a taken act keeps of State.sound; everyReachedStateIsWellMade is not proved (D part 1 prove 2)",
      none),
    (`Machine.Laws.aRemovalBySilenceIsTaken,
      "not closed, no counterexample looked for: the same full positive Backed as anOwnerActIsJudgedByTheStateItLeaves plus levelAt 0 through restsOnSilence (D stuck 2)",
      none),
    (`Machine.Laws.theOwnerStateSaysWhoOwns,
      "not closed: the invariant ownersAsSaid by reached_of_step; statesHoldOwners_reached is its first part, a taken act that starts or ends an ownership and the new owner state being last of its kind is left (D stuck 2)",
      none),
    (`Machine.Laws.whoMayMakeALaneIsThePolicys,
      "not closed: the sender clause needs the invariant that every party of makers in a reached base is a person or an agent; the lane-start part is closed in scratch only (D part 3 prove 1)",
      none),
    (`Machine.Laws.anIAmHereIsTakenWhileSheOwns,
      "not begun: a full positive verdict (liveWith, Backed, refuser none at level 0) (D part 3 prove 2)",
      none),
    (`Machine.Laws.systemOwnsNothingAndWritesNoFact,
      "not begun: needs that no ownership or voice item of a reached state is held by :system, and an invariant on the src chain of a lend (writerOf through rootHolder) (D part 3 prove 1)",
      none),
    (`Machine.Laws.aNarrowingKeepsTheIdAndCapsWhatWasLent,
      "not written: clauses 3 and 4 need three invariants (distinct ids, a hanging item's src found earlier, a lend's right on its source's part); no counterexample seen (E prove 2)",
      none),
    (`Machine.Laws.everyKindSitsWhereTheTableSays,
      "not begun: per-kind placed cases; the lend-of-a-right and release clauses need rightNow at a non-part place to give none, and that a release's source sits on a part (F prove 2)",
      none),
    (`Machine.Laws.anOwnerCountsOnce,
      "not written: first half (weighted by membership) and a congruence of the judge under dropping one voice id from standsOn for the second (F prove 2)",
      none),
    (`Machine.Laws.anActOnAPartOrThePolicyIsUnsigned,
      "not begun: `signed` is read in payloadOk's voice case; needs that an unmade reached line holds no ownership (F prove 2)",
      none),
    (`Machine.Laws.noRightReachesThePolicyOrAPersonsRecord,
      "not written: the same congruence with a filtered standsOn as anOwnerCountsOnce, and the first half (rightOn) (F prove 2)",
      none),
    (`Machine.Laws.aVerdictNeverReadsThroughLayers,
      "first conjunct not closed (second proved as `_2`): needs the congruence of judge over started ++ extra and that no lend hangs in a cycle at a reached state (fuel); no break found in 19440 rows (G prove 2)",
      none),
    (`Machine.Laws.storedCodeWritesOnlyWhereItsCauseSat,
      "not begun: needs an invariant over every release of a reached state (hangs, a person gave it, its source is held by the giver and stands, its see survives narrowedTo); no counterexample sought (H prove 2)",
      none),
    (`Machine.Laws.aHoldIsMadeOnlyByUploading,
      "not closed: needs the invariant that the top of every lend chain is a person's item and a draft's roots are the agent's makers; no counterexample found (I prove 1, 2)",
      none),
    (`Machine.Laws.bytesAndAVaultEntryAreErasedByTheirPersonOrByT,
      "not begun, looks true (one probe at law 53's third default does not break it): needs five facts about voices, seats, bySilence and votersOf (I prove 2)",
      none),
    (`Machine.Laws.aSettingAboveTheCapIsKept,
      "points 1, 2, 4 and 5 proved as named pieces; point 3 (numbers are not read) needs the judge carried through an act whose starts differ only in .num payloads; believed true (J prove 2)",
      none)
  ]
  let statements : Nat := 121
  let env ← getEnv
  let mut consts : Array Name := #[]
  let mut thms : Array (Name × Expr) := #[]
  for i in [0:env.header.moduleNames.size] do
    let m := env.header.moduleNames[i]!
    if Name.isPrefixOf `Machine.Laws m && m != `Machine.Laws then
      consts := consts ++ env.header.moduleData[i]!.constNames
    if Name.isPrefixOf `Machine.Proofs.Ed3 m then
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

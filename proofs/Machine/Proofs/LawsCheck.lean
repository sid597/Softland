import Lean
import Machine.Laws
import Machine.Proofs.Ed4.A_Record_Proofs
import Machine.Proofs.Ed4.B_Judging_Proofs
import Machine.Proofs.Ed4.B_Judging_Proofs2
import Machine.Proofs.Ed4.C_StoredCode_Proofs
import Machine.Proofs.Ed4.C_StoredCode_Proofs2
import Machine.Proofs.Ed4.D_Owners_Part1_Proofs
import Machine.Proofs.Ed4.D_Owners_Part1_Proofs2
import Machine.Proofs.Ed4.D_Owners_Part2_Proofs
import Machine.Proofs.Ed4.D_Owners_Part2_Proofs2
import Machine.Proofs.Ed4.D_Owners_Part3_Proofs
import Machine.Proofs.Ed4.D_Owners_Part3_Proofs2
import Machine.Proofs.Ed4.D_Owners_Proofs3
import Machine.Proofs.Ed4.E_Permissions_Proofs
import Machine.Proofs.Ed4.E_Permissions_Proofs2
import Machine.Proofs.Ed4.E_Permissions_Proofs3
import Machine.Proofs.Ed4.F_Identity_Proofs
import Machine.Proofs.Ed4.F_Identity_Proofs2
import Machine.Proofs.Ed4.G_PartsReading_Proofs
import Machine.Proofs.Ed4.G_PartsReading_Proofs2
import Machine.Proofs.Ed4.H_Reactions_Proofs
import Machine.Proofs.Ed4.H_Reactions_Proofs3
import Machine.Proofs.Ed4.I_Beside_Proofs
import Machine.Proofs.Ed4.I_Beside_Proofs2
import Machine.Proofs.Ed4.Invariants
import Machine.Proofs.Ed4.J_Limits_Proofs
import Machine.Proofs.Ed4.J_Limits_Proofs2
import Machine.Proofs.Ed4.Reached_Proofs
import Machine.Proofs.Ed4.S_DualSilence_Proofs
import Machine.Proofs.Ed4.Stuck_Proofs
import Machine.Proofs.Ed4.Stuck_Proofs2
import Machine.Proofs.Ed4.T_NonEscalation_Proofs
import Machine.Proofs.Ed4.T_NonEscalation_Proofs2
import Machine.Proofs.Ed4.U_NonInterference_Proofs
import Machine.Proofs.Ed4.A_Record_Proofs3
import Machine.Proofs.Ed4.B_Judging_Proofs3
import Machine.Proofs.Ed4.F_Identity_Proofs3
import Machine.Proofs.Ed4.G_PartsReading_Proofs3
import Machine.Proofs.Ed4.U_NonInterference_Proofs3

/-!
# Every statement of `Machine/Laws/*.lean` is proved, proved false, or listed stuck

As `Check.lean` does for `Machine/Statements.lean`. Read from the compiled
files, not from a list kept by hand: for each `Prop` that a module under
`Machine.Laws` names, the modules under `Machine.Proofs.Ed4` (the proof files
of run 5, on edition 4 of the core, `Frozen: 28c5f962`, one to three per
section) hold a theorem whose type is that statement, and it rests on no axiom
but Lean's three (`propext`, `Classical.choice`, `Quot.sound`). `sorry` and
`native_decide` both show up as axioms, so either fails the build here. The
theorem is found by its type, not by its name: the proof files keep their
helpers and results in their own namespaces.

A statement that has no proof is listed in `listed` below, by name, with one
line saying why and what it needs. One that is proved false names the theorem
`<name>_false : ¬ <name>` that holds it, and that theorem must have exactly
that type and rest on the same axioms (a `_false` may rest on fewer); one
listed with no theorem is stuck. A listed statement must have no proof of its
own, a statement with a negation must be listed with it, and the build passes
when every statement is proved or listed and the three counts add up to the
number of statements, which is named here.

Run 5, 16 December 2026, from the prove reports `R5/sections/*-prove*.md`,
`*-reprove*.md`, `stuck.md` and `stuck2.md`. A statement listed as false says
that the sentence does not hold of the frozen core (edition 4), not which of
the law, the sentence and the core is at fault; the reason is in
`R5/lawscheck-report.md` and in `R5/next-edition.md`. Run 4's proof files
(`Machine/Proofs/Ed3/`) stay on disk and are not imported: they were written
against edition 3.
-/

open Lean Elab Command in
run_cmd do
  /- (statement, why and what it needs, the theorem that shows it false if it is false) -/
  let listed : List (Name × String × Option Name) := [
    -- after neon, A, B, F, G (run 5, stage 4; `R5/sections/<X>-prove-after-neon.md`)
    (`Machine.Laws.anActComesThroughALiveSignInWay,
      "proved false at a reached lane (after neon, W3): stored reaction 3's row sent with `deploy := true` is taken at lane 5, not the base (`Backed` reads `isReaction` before `deploy`; next-edition 'prove F tier 1'; F's deploy history)",
      some `Machine.Proofs.Ed4.B_Judging3.anActComesThroughALiveSignInWay_false),
    (`Machine.Laws.aGlobalRuleLooksOnlyAtTheAct,
      "clauses 1 and 2 proved before neon (taken out with the old words); needs the new clause 3: the judge carried from `b` to `b.map (globalRules := rs)` for an act that starts no row (`siOf`, `rootsOf` equal, `polOf` equal but for `globalRules`, which `refuserW` reads only for a row) (B after neon)",
      none),
    (`Machine.Laws.anActOnAPartOrThePolicyIsUnsigned,
      "the `onKeys = false` half is the old proof (taken out); her first key may be false: `ownKey` accepts it `signed` or unsigned only if she never held a key (`firstKeyEver`), while `isHerFirstKey` asks only that she holds no live key, so a key carried within the door's lag may decide it; needs a reached history or the proof (F after neon)",
      none),
    (`Machine.Laws.anActHasOnePlace,
      "clauses 2 and 3 proved as `G_PartsReading3.anActHasOnePlace_2`, `_3` (through `step_cases`); needs clause 1: a start sitting at the policy or a record is base-only in `Table.v5` (an empty act is refused by `refuseEmpty`), and an act with only ends, at the policy or a record in a lane, ending an item that sits `.anywhere` (G after neon)",
      none),
    -- proved false (10)
    (`Machine.Laws.oneCountAppliesToEveryParty,
      "proved false at a reached line (after neon, W20, the mended `lawRoots`): reaction 3's row into part 5 under owner 1's lend, standing first on person 4's lend on part 6, is taken while owner 1 holds 3 counted on part 5 under a limit of 1; `actRoot` counts it to the root of `(stood a started).head?` across parts (new; next-edition 'after neon H')",
      some `Machine.Proofs.Ed4.H_Reactions3.oneCountAppliesToEveryParty_false),
    (`Machine.Laws.aPermissionIsEndedByOneOfFour,
      "proved false at a reached lane: person 4, owning nothing, ends a give made from a give to everyone; none of the four holds (D6; next-edition 'mend E (pilot)' first line; E prove 2)",
      some `Machine.Proofs.Ed4.E_Permissions2.aPermissionIsEndedByOneOfFour_false),
    (`Machine.Laws.aPermissionIsSeenByTheSameFour,
      "proved false at a reached lane: person 7 sees a give she holds nothing of, from `rightsSeenBy`'s giver branch (D6; next-edition 'mend E (pilot)' second line; E prove 2)",
      some `Machine.Proofs.Ed4.E_Permissions2.aPermissionIsSeenByTheSameFour_false),
    (`Machine.Laws.whoMaySee,
      "proved false at a reached lane: an agent may see part 5 while no item is held by it (D6; next-edition 'mend after the read' laws 25, 35; E prove 2)",
      some `Machine.Proofs.Ed4.E_Permissions2.whoMaySee_false),
    (`Machine.Laws.aNarrowingKeepsTheIdAndCapsWhatWasLent,
      "proved false at a reached lane: a one-act write that also narrows its give ends it by `usedBy`, against clause 1; the core is right, the statement does not set a use apart from an end (D7; next-edition 'prove E tier 2'; E prove 2)",
      some `Machine.Proofs.Ed4.E_Permissions2.aNarrowingKeepsTheIdAndCapsWhatWasLent_false),
    (`Machine.Laws.aWriteNeedsTheRightToWrite,
      "proved false at a reached lane: a write on a right held by everyone is taken, the statement asks `it.holder = a.sender.who` (D6; the statement's, not the core's; next-edition 'prove E tier 1'; E prove 1)",
      some `Machine.Proofs.Ed4.E_PermissionsF.aWriteNeedsTheRightToWrite_false),
    (`Machine.Laws.theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay,
      "proved false at a reached lane: `Backed` reads a stored reaction before the act's deploy flag, so a reaction's row carrying the deploy is taken at lane 5 (D1; next-edition 'prove F tier 1'; F prove 1)",
      some `Machine.Proofs.Ed4.F_Identity.theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay_false),
    (`Machine.Laws.aRaisedCeilingChangesNoVerdictUnderTheOld,
      "proved false at a reached line: the fold judges a kept act again, so a row taken under 16 is refused under 20; no verdict reads the release that judged an act (law 49; next-edition 'prove J tier 1'; J prove 1)",
      some `Machine.Proofs.Ed4.J_Limits.aRaisedCeilingChangesNoVerdictUnderTheOld_false),
    (`Machine.Laws.nonInterferenceForNamesNotHidden,
      "proved false at a reached line: owner 1 gives everyone give, person 4 gives person 9 from it; person 7's `rightsSeenBy` differs (D6; next-edition 'mend U'; U prove 1); after neon also false by two causes apart from D6, each at a reached line: `countFor`/`liveRows` (`U_NonInterference3.Bug1_LiveRows.nonInterferenceForNamesNotHidden_false_by_liveRows`) and `actRoot` across parts (`U_NonInterference3.Bug2_ActRootHijack.nonInterferenceForNamesNotHidden_false_by_actRoot`) (next-edition 'after neon U')",
      some `Machine.Proofs.Ed4.U_NonInterference.nonInterferenceForNamesNotHidden_false),
    (`Machine.Laws.nonInterference,
      "proved false at a reached line: the same history as nonInterferenceForNamesNotHidden (D6; next-edition 'mend U'; U prove 1); after neon also false by `countFor`/`liveRows` and by `actRoot` across parts, apart from D6 (`U_NonInterference3.Bug1_LiveRows.nonInterference_false_by_liveRows`, `U_NonInterference3.Bug2_ActRootHijack.nonInterference_false_by_actRoot`; next-edition 'after neon U')",
      some `Machine.Proofs.Ed4.U_NonInterference.nonInterference_false),
    -- stuck (19)
    (`Machine.Laws.onlyTheMakingOfALaneIsJudgedByThePolicy,
      "parts 1 and 3 proved as `D_Owners3.onlyTheMakingOfALaneIsJudgedByThePolicy_first` and `_third` (through the contract; the core has no reader of a policy's `distances`); part 2 not closed since the arbiter's ruling 2 varies `maxLends`: `siOf` carries `maxLends`, and `Backed`'s `underMax` reads it for a lent hand, piece or maker; on the fixed path `placed` lets such a lend in when its src sits at `.fixed`, and part 2 speaks of every state, not a reached one; needs: a `Backed` congruence over `si.maxLends` for an act that starts no lend, and either that no fixed act starts a lend (at an unreached state not shown, maybe false) or the part said of reached lines with an invariant that no lendable item sits at `.fixed` (D after neon, after the arbiter)",
      none),
    (`Machine.Laws.anActStandsOnlyOnRightsSheHolds,
      "not begun, probably false or weak by hand (`liveWith` passes an item held by everyone, D6, `namesAsHers` does not; clauses 3 to 5 read `seesItem` where the core reads `namesSee`, D13); needs: a reached history (a give to everyone, then another person's write on it) for a `_false`, or a mend of the statement (B prove 1, 2)",
      none),
    (`Machine.Laws.aTakenWriteIsWithinTheLimitInForce,
      "proved false at a reached lane (after neon, W21, the mended `countedTo`): reaction 3's row into part 5 standing first on person 4's lend on part 6 is taken while owner 1's three writes already meet part 5's limit 1 (`actRoot` reads `stood`'s head across parts; neon's Bug2_ActRootHijack; B5N's history)",
      some `Machine.Proofs.Ed4.B_Judging3.aTakenWriteIsWithinTheLimitInForce_false),
    (`Machine.Laws.aVerdictReadsHerStandingOnlyFromTheIdsItNames,
      "not begun (after neon, W5: the item is now any she holds, `heldBy`; may be false by D6's `maySee`, next-edition 'mend after the read · laws 25, 35'); needs: the judge carried through `started ++ [it]` for an item of hers that no named id reads (the congruence of `aStoredRuleCanOnlyRefuse`, one lemma for both) (B prove 1, 2)",
      none),
    (`Machine.Laws.aStoredRuleCanOnlyRefuse,
      "first half not begun by either tier (second half proved as `_global`); needs: `whatHangsHangsOnAnEarlierSource Table.v5` proved (Reached.lean:250), `ancestors _ false` bounded, the congruence of `judge` over `started ++ [it]`, read by read (stuck tier 1, 2)",
      none),
    (`Machine.Laws.anOwnerActIsJudgedByTheStateItLeaves,
      "first half proved as `Stuck.anOwnerActIsJudgedByTheStateItLeaves_taken`; second half needs: the invariant that a reached base holds no lane item (for `hbase` of `ownerAct_refusal_none`), `wins` read by membership (voters differ in order and duplicates; else the statement may be false), then `Backed`'s ten conjuncts (`starterOk_winning`, `starterOk_ownerAct`, `endBacked`, `placed`, sign-in way and `mustSign`); no global rule or limit refuses such an act (settled in Lean by tier 2); after neon's W17 `votedAsSaid` reads `comesThroughASignIn`, so the sign-in conjunct has a second case, the deploy's outcome in the base's window (`D_Owners3.deployOpen_of`, `firstOwner_of` carry it, as in `herVoiceIsTakenBack`) (stuck tier 1, 2; not taken up after neon)",
      none),
    (`Machine.Laws.aWellMadeStateStaysWellMade,
      "`inv_reached` and `ownerSlot_reached` give shapes, distinct ids, ended ids started, `ownersAsSaid` and each owner state's slot; needs: `State.sound`'s clause that a hanging item's src is found, `hangsOnEarlier s.started []` (road: run 4's `sound_take`), distinct seat persons (`taken_lawful` with `perPerson`) (stuck tier 1, 2)",
      none),
    (`Machine.Laws.aRemovalBySilenceIsTaken,
      "as anOwnerActIsJudgedByTheStateItLeaves with `bySilence` for `wins`; needs also: `removesBySilence … → bySilence … = true`, level 0 for a closed lane (`levelAt_of_levelZero` through `restsOnSilence`), `os'.meetsLaws17And18` from `os`'s with T' = min(T, weight left); after neon's W17 also the deploy's window (neon held by hand that no base with two owners is reached while the lock is open: not in Lean) (stuck tier 1, 2; not taken up after neon)",
      none),
    (`Machine.Laws.aClosedLaneStaysReadable,
      "not attempted in Lean; needs: `whatHangsHangsOnAnEarlierSource Table.v5` proved (a started given or lent that hangs has a source of kind ownership, given, lent, hand or maker), then run 3's `stands_end_lanes` carried to `seenBy`, and after neon's W18 to `Line.seenByParty` for every party (agents and stored reactions); no counterexample known (D part 2 prove 1, 2; not taken up after neon)",
      none),
    (`Machine.Laws.herAnswerStopsHerClock,
      "run 4's proof does not stand on D14; needs: a step lemma that a taken act appends `{who, acts, before}` to `sent`, that her taken fixed-path act with `stops = FixedAct.all` makes `stoppedBySent` true of every open challenge before it, and that an act on a part leaves `ownerState`, `since`, `begun` and the challenges unchanged (D part 3 prove 1, 2)",
      none),
    (`Machine.Laws.aSecondChallengeChangesNothing,
      "not begun; needs the same `sent` step lemma as herAnswerStopsHerClock, and that a second challenge's item is not counted (`openChallengesBy` keeps the earliest open one) (D part 3 prove 1, 2)",
      none),
    (`Machine.Laws.anActThatTakesTPassesInOneWay,
      "not begun in Lean; needs: `takesT` to `tBacked` on `Table.v5` (run 3's `takesT_tBacked` redone for `idsOf`, `firstSeat` at `atDeploy`), and `v.holder = seat.person` of each cited voice, which is `ownersAsSaid` (`theOwnerStateSaysWhoOwns_holds` is now proved, so this is open) (D part 1 prove 1, 2)",
      none),
    (`Machine.Laws.systemOwnsNothingAndWritesNoFact,
      "not ported; needs: run 4's `Ed3/Invariants.lean` on edition 4 (`sound_reached_v5`, `sound_parts`, `noSystemRight_reached`, `start_holder`, `payload_holder`, `key_holder`, `write_sender`, `hold_holder`, `voice_source_holder`), about 400 lines; nothing seen that is false (D part 3 prove 1, 2)",
      none),
    (`Machine.Laws.anOwnerCountsOnce,
      "first half proved as `anOwnerCountsOnce_firstHalf`; needs: the congruence of the judge under dropping a voice id from `standsOn` (readers: `stood`, `liveWith`, `tBacked`, `levelAt`, `namesSee`, `endBacked`), the invariant that no reached permission has a voice as its source, and a check of a suspected gap (`actRoot` reads the head of `stood`, so dropping a voice a reaction holds may change `countFor`) (F prove 1, 2)",
      none),
    (`Machine.Laws.noRightReachesThePolicyOrAPersonsRecord,
      "first half proved as `_firstHalf`; looks true; needs: the same `standsOn` congruence for items that carry a right, and an invariant that an ended or named item off a part is no permission (F prove 1, 2)",
      none),
    (`Machine.Laws.aVerdictNeverReadsThroughLayers,
      "first conjunct not closed (second proved as `_2`); the one-item helpers are carried to a list in `G_PartsReading_Proofs2`; needs: `whatHangsHangsOnAnEarlierSource Table.v5` proved, and the congruence read by read (`liveWith`, `namesHers`, voice check, `namesSee`, `judgingPoint`, all of `Backed`, `countFor`, `viewOf`, `levelAt`, `refuser`) (G prove 1, 2)",
      none),
    (`Machine.Laws.aSettingAboveTheCapIsKept,
      "points 1, 2 and 4 proved as named pieces; needs: point 3, the judge carried through an act whose starts differ only in `.num` payloads (every reader of `.payload`, `contentOf` for voices), and point 5, the same lemma to read the base's record at a free cap (`bG c` by `rfl` died by evaluation, not tried again) (J prove 1, 2)",
      none),
    (`Machine.Laws.theCodeHoldsNoLifetimeTotal,
      "points 1 and 2 proved as named pieces (J prove 2, through the contract); needs: point 3, a lemma that the judge takes a row or a give-then-end of one person at any state of a lane with no limit and no cap, by induction on n over `Line.step`; no counterexample (J prove 2)",
      none),
    (`Machine.Laws.nonEscalation,
      "not closed, five parts; `keys_of_taken`, `handsToPersons_of_taken` (first clause) and `passes_of_taken` proved through the contract; needs: part 1, every started item has a taken act of the record (invariant), `tBacked_iff` with the voices, `mustSign` at that point; part 3, a lent hand's src is a live hand of a person; part 4, a `.lent` of `.body .none` is held by an agent, and (after neon, W11) its two new clauses: a give's source does not hang and carries give (`E_Permissions3.give_src` gives the first; `s.give` is asked in both give branches of `starterOk`), a lend to everyone is refused (`starterOk`'s lend branch, `.everyone => false`); part 5, an owner state in `started` implies `sent ≠ []`, and `openChallengesBy`/`stoppedBySent` over `started ++ new` (T prove 1, 2)",
      none)
  ]
  let statements : Nat := 125
  let env ← getEnv
  let mut consts : Array Name := #[]
  let mut thms : Array (Name × Expr) := #[]
  for i in [0:env.header.moduleNames.size] do
    let m := env.header.moduleNames[i]!
    if Name.isPrefixOf `Machine.Laws m && m != `Machine.Laws then
      consts := consts ++ env.header.moduleData[i]!.constNames
    if Name.isPrefixOf `Machine.Proofs.Ed4 m then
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

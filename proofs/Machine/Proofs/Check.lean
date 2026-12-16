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
  let stuck : List (Name × String × Option Name) := [
    (``Machine.refusedChangesNothing,
      "false on edition 2: the record keeps a refused act's root counted with the base's agents (law 60); the statement names actRoot without them",
      some ``Machine.Proofs.refusedChangesNothing_false),
    (``Machine.noStartExceedsItsSource,
      "false on edition 2 (a hand lent to one's own agent as a piece, guard f008RedBorrow); on edition 3 the history behind noStartExceedsItsSource_false (pieceLend_taken) ran twice in one decide +kernel and took 44 GB: taken out in Grounding.lean, not yet written again",
      none),
    (``Machine.noKeyAfterTheLastIsRevoked,
      "false on edition 2 (law 56, guard f029Red); on edition 3 the history behind noKeyAfterTheLastIsRevoked_false (keyAfterLeave_taken) passes the heartbeat limit at whnf: taken out in ThirdPass.lean, not yet written again",
      none),
    (``Machine.removalBelowTByARevokedSignInWay,
      "stuck on edition 3: the kernel times out, the history run four times in one decide +kernel; taken out in Findings.lean",
      none),
    (``Machine.anEndSitsWhereWhatItEndsSits,
      "stuck on edition 3: its proof rests on place_fixed and lawfulState, which do not build now that the judge reads t.idsOf a; taken out in Mend.lean",
      none),
    (``Machine.anActAddsOneItemToASlot,
      "stuck on edition 3: same cause as anEndSitsWhereWhatItEndsSits (the judge reads t.idsOf a); taken out in Mend.lean",
      none),
    (``Machine.tIsAtLeastOneInEveryOwnerState,
      "stuck on edition 3: rests on everyOwnerState_of_starts and start_lawful, which do not build on t.idsOf a; taken out in Mend.lean",
      none),
    (``Machine.everyOwnerStateMeetsLaw18,
      "stuck on edition 3: rests on family_lawful and lawfulState, which do not build on t.idsOf a; taken out in Mend.lean",
      none),
    (``Machine.everyOwnerActHasItsOwnState,
      "stuck on edition 3: rests on owner_act_stands to oneOwnerSlot_step, which do not build on t.idsOf a; taken out in Mend.lean",
      none),
    (``Machine.aRepeatIsAnsweredNotJudged,
      "stuck on edition 3: the answer compares (t.idsOf j.act).sent with (t.idsOf a).sent (law 54); on a table with madeIds two acts whose start ids differ are one resend, so the statement's .used half likely fails there; no counterexample built; taken out in ThirdPass.lean",
      none),
    (``Machine.aReactionWritesWhereItsCauseSat,
      "stuck on edition 3: outsideOf is Contract.outsideOf with the draft standing, and a release now also asks that the right's part be the cause's place and seen; taken out in ThirdPass.lean",
      none),
    (``Machine.aReleaseIsAPersonsToAReaction,
      "stuck on edition 3: narrowedTo is no longer an if on the right's part, and release_start takes startBacked's new arguments; taken out in ThirdPass.lean",
      none),
    (``Machine.aLaneIsBornWithOneOwner,
      "stuck on edition 3: start_in_empty and tBacked_wins do not build (tBacked's vote, startBacked's new arguments, outsideOf's draft standing); taken out in ThirdPass.lean",
      none),
    (``Machine.aKeyIsRevokedByItsPersonOrByT,
      "stuck on edition 3: rests on tBacked_wins and startsState_none_of_place (place_fixed gone with Mend.lean's taken-out helpers); taken out in ThirdPass.lean",
      none),
    (``Machine.mustTake,
      "stuck: judge now also asks hiddenBad = false (law 36); the statement's live, backed, level 0 do not obviously give it (an end backed by giverByName)",
      none),
    (``Machine.theLevelZeroLemma,
      "stuck: sent, holdsKey under signFixed, and hiddenBad now differ between the states before and after e; the run-2 proof is kept commented in Floor.lean",
      none),
    (``Machine.aVoiceNeedsAKeyHeldAtTheJudgingPoint,
      "stuck: a voice lasts whileSource, so it hangs, and placed now lets a hanging start sit where its source sits; for an arbitrary state the ownership it hangs on may sit in a part, where mustSign is false. May be false; no counterexample built",
      none),
    (``Machine.theFixedPathIsNotTheSendersChoice,
      "stuck: same cause as aVoiceNeedsAKeyHeldAtTheJudgingPoint (a voice is on the fixed path and hangs)",
      none),
    (``Machine.anIAmHereClosesTheKeyWindow,
      "stuck: its proof rests on aVoiceNeedsAKeyHeldAtTheJudgingPoint; kept commented in Mend.lean",
      none),
    (``Machine.silenceTakesTheSetTime,
      "stuck: on v3 (stopsBySetting) the clock is stopped only by kinds in the owner state's stops, while the statement's last clause reads answers under FixedAct.all; likely false where stops leaves a kind out; no counterexample built; kept commented in Timed.lean",
      none),
    (``Machine.aClosedLaneKeepsItsOwnersButForSilence,
      "stuck: levelAt now also gives level 0 on a closed lane to a timer-on shape (closedTakesTimerOn, law 20); the statement's only exception is silence. May be false; no counterexample built; kept commented in ThirdPass.lean",
      none),
    (``Machine.theGateEndsOnlyWhatIsNamed,
      "false on edition 4 (D7): a taken act also ends what it used (usedBy), e.g. a voice it stands on that agrees to it; worked by hand, no history written (it needs a state with a voice and an act taken on it, through the contract, not evaluated); line in run-5/next-edition.md",
      none),
    (``Machine.onlyWhatHangsFalls,
      "false on edition 4, same cause as theGateEndsOnlyWhatIsNamed (D7: a used voice is ended though not named); worked by hand, no history written; taken out in Grounding.lean",
      none),
    (``Machine.whatAnOwnerGaveStands,
      "stuck on edition 4 (D7): needs g.id ∉ usedBy s a; a given right of one exact act that a write of the owner act names as its source is in usedBy's covers. May be false; no counterexample built; taken out in Grounding.lean",
      none),
    (``Machine.noGiveUnderALend,
      "stuck on edition 4 (D6): a give to everyone reads it.kind == .ownership and not !it.hangs, and the statement asks of any state, where an ownership may hang. Likely false on an unreached state; no counterexample built; taken out in Grounding.lean",
      none),
    (``Machine.nothingLentEndsItsSource,
      "stuck on edition 4 (D6, neon B6): the ender giverById reads heldBy, so a person who stands on a give everyone holds ends what was given from it; the statement reads holder ==. Likely false; no counterexample built; taken out in Grounding.lean",
      none),
    (``Machine.theCleanEnd,
      "stuck on edition 4 (D7): both acts also end the voices they used; needs the invariant that in a sound state no item hangs on a voice (hangsOnEarlier), so ending a voice leaves liveRights unchanged; taken out in CleanEnd.lean",
      none),
    (``Machine.theBaseAtItsOwnPositionDoesNot,
      "stuck on edition 4: died by evaluation (whnf limit at 2,000,000 heartbeats: the rfl of hrun/hways unfolds step and judge); needs hrun and hways through a lemma for each step of runBase, the history not evaluated; taken out in Findings.lean",
      none),
    (``Machine.aPolicyChangeTakesTOrAHand,
      "false on edition 2 (a hand lent to one's own agent as a lend of the piece, laws 22, 24, 60, guard f008RedBorrow); on edition 3 the history behind aPolicyChangeTakesTOrAHand_false (agentCap_taken) passes the heartbeat limit at whnf: taken out in ThirdPass.lean, not yet written again",
      none)]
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

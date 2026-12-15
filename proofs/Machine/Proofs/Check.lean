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
      "false on edition 2: a hand is lent to one's own agent as a piece (laws 22, 24), a lent start whose payload is no right (guard f008RedBorrow)",
      some ``Machine.Proofs.noStartExceedsItsSource_false),
    (``Machine.noKeyAfterTheLastIsRevoked,
      "false on edition 2: by T the owners give a person who holds no key leave to add a new first key (law 56, guard f029Red)",
      some ``Machine.Proofs.noKeyAfterTheLastIsRevoked_false),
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
    (``Machine.aReactionWritesWhereItsCauseSat,
      "stuck: not mended in budget; stands and rightOn changed shape on the frozen core (ThirdPass.lean lines ~301, ~329); kept commented",
      none),
    (``Machine.aReleaseIsAPersonsToAReaction,
      "stuck: not mended in budget; startBacked now takes sent and outside, and reads the starter through codeStarter; kept commented",
      none),
    (``Machine.nobodyGivesToHerself,
      "stuck: not mended in budget; give_start asks codeStarter … = .give, the proof passes startBacked; kept commented",
      none),
    (``Machine.aLaneIsBornWithOneOwner,
      "stuck: not mended in budget; rests on the helpers ownKey_start, winning_start, making_start, start_in_empty, which read startBacked's old arguments and the entry's startedBy where it now matches on codeStarter (tInCode); kept commented",
      none),
    (``Machine.onlyAPersonAddsHerKey,
      "stuck: not mended in budget; rests on ownKey_start (same cause as aLaneIsBornWithOneOwner); kept commented",
      none),
    (``Machine.aPolicyChangeTakesTOrAHand,
      "stuck: not mended in budget; rests on winningOrHanded_start, tBacked_wins, startsState_none_of_place (startBacked/tBacked take sent; place_fixed asks hangs = false); kept commented",
      none),
    (``Machine.aKeyIsRevokedByItsPersonOrByT,
      "stuck: not mended in budget; rests on tBacked_wins and startsState_none_of_place (same cause); kept commented",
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

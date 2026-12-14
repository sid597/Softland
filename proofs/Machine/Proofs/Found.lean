import Machine.Pairs

/-!
# Found while proving

Three histories on `Table.machine` in which a law that is clear does not hold.
No statement of `Machine/Statements.lean` is false because of them, so
`Core.lean` was left as it is. Each is run by the kernel, beside the same
history as the law has it. `proofs-report.md` says what each one means.
-/

namespace Machine.Proofs
open Machine Machine.Pairs

/-- The same act, sent to part 77, which nothing else uses. -/
def atUnusedPart (a : Act) : Act := { a with place := .part 77 }

/-- A closes the lane with her own signed voice and the voice 710 of B. -/
def closeWithB : List Act :=
  [voice 713 1 101 (close 711 (me 1) (some 100)) (some 100) (key := some 11)
     (stamp := { base := 1 }),
   close 711 (me 1) (some 100) [710, 713]]

/-- Laws 7, 17, 32. The base has revoked B's key, and A's "I am here" has
moved the fixed path past that. B's voice signed with the old key is refused
on the fixed path. Sent to an unused part it is judged at its own old stamp
and taken, and the close that needs it is taken. -/
theorem aVoiceCanLeaveTheFixedPath :
    (run .machine bKey lane3s [here 712 1 101 { base := 1 }, signedVoice]).verdicts =
      [.taken, .refused .backed] ∧
    (run .machine bKey lane3s
        ([here 712 1 101 { base := 1 }, atUnusedPart signedVoice] ++ closeWithB)).verdicts =
      [.taken, .taken, .taken, .taken] := by
  decide +kernel

/-- A challenges B and C and removes both at once. `send` places the two
challenges. -/
def removeAtOnce (send : Act → Act) : List Act :=
  [here 800 1 101 { time := 100 }, send (challenge 361 1 101 2), send (challenge 362 1 101 3),
   voice 363 1 101 (removeBC [] 0) (some 100), removeBC [363] 0]

/-- Laws 7, 21. The set time is 10 and the fixed path's clock is at 100. A's
two challenges are stamped 0. On the fixed path each starts at 100, and her
removal is refused. Sent to an unused part each starts at 0, so the set time
has run out at once, and A is the only owner left. No stamp is ahead. -/
theorem aChallengeCanLeaveTheFixedPath :
    (run .machine b0 lane3t (removeAtOnce id)).verdicts =
      [.taken, .taken, .taken, .taken, .refused .backed] ∧
    (run .machine b0 lane3t (removeAtOnce atUnusedPart)).verdicts =
      [.taken, .taken, .taken, .taken, .taken] ∧
    (ownerState (run .machine b0 lane3t (removeAtOnce atUnusedPart)).state.started).map
      (fun x => x.2.seats.map (·.person)) = some [1] := by
  decide +kernel

/-- An owner act that starts two owner states: 800 keeps T at 2, and 801 sets
it to 0. -/
def twoStates (v : List Id) : Act :=
  let a := ownerAct 800 (me 1) 100 (os3 2) v
  { a with starts := a.starts ++
      [{ id := 801, kind := .ownerState, holder := .person 1,
         payload := .body (.owners ⟨threeOwners, 0, none, false⟩), slot := some (0, 0),
         replaces := some 100 }] }

/-- Laws 17, 18. The code judges the first owner state an act starts; the last
one is the state it leaves. A and B pass the act above, T is 0 after it, and D,
who owns nothing, closes the lane with no voice. -/
theorem aSecondOwnerStateIsNotChecked :
    (run .machine b0 lane3
        [voice 811 1 101 (twoStates []) (some 100), voice 812 2 102 (twoStates []) (some 100),
         twoStates [811, 812], close 820 (me 4) (some 801) []]).verdicts =
      [.taken, .taken, .taken, .taken] ∧
    (startsState (twoStates [811, 812])).map (·.T) = some 2 ∧
    (ownerState (run .machine b0 lane3
        [voice 811 1 101 (twoStates []) (some 100), voice 812 2 102 (twoStates []) (some 100),
         twoStates [811, 812]]).state.started).map (·.2.T) = some 0 := by
  decide +kernel

end Machine.Proofs

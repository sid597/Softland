import Machine.LawsDefs
import Machine.Pairs
import Machine.LawsPairs.Fixtures

namespace Machine.LawsPairs

open Machine.Pairs

/-! ## The dual game and silence -/

/-- Weights 3, 1, 1 with T = 4: owner 1 is in every winning set. -/
def F311 : Family := Family.weighted [(1, 3), (2, 1), (3, 1)] 4

-- whoCanBlock: a set blocks exactly when it meets every winning set, for the
-- lane of three and for weights 3, 1, 1
#guard [F3, F311].all (fun F => (subsets F.owners).all (fun B =>
  F.blockers.wins B ==
    (subsets F.owners).all (fun S => !F.wins S || S.any B.contains)))
#guard F311.blockers.wins [1] && F311.blockers.wins [2, 3] && !F311.blockers.wins [2]
#guard !F3.blockers.wins [1] && F3.blockers.wins [1, 2]

-- theBlockersOfWeightsAreANumber: T* = w(O) − T + 1
#guard blockersT [(1, 3), (2, 1), (3, 1)] 4 == 2 && blockersT [(1, 1), (2, 1), (3, 1)] 2 == 2
#guard (subsets [1, 2, 3]).all (fun B =>
  F311.blockers.wins B == decide (blockersT [(1, 3), (2, 1), (3, 1)] 4 ≤
    weightOf [(1, 3), (2, 1), (3, 1)] B))
-- where the owners cannot reach T, the number says less than the family: the
-- empty set blocks
#guard (Family.weighted [(1, 1), (2, 1)] 5).blockers.wins [] &&
  !decide (blockersT [(1, 1), (2, 1)] 5 ≤ weightOf [(1, 1), (2, 1)] [])

-- theBlockersOfTheBlockersAreTheWinners
#guard [F3, F311].all (fun F => (subsets F.owners).all (fun S =>
  F.blockers.blockers.wins S == F.wins S))
#guard (subsets [1, 2, 3]).any (fun S => F3.blockers.wins S != F3.wins S) == false
#guard (subsets [1, 2, 3]).any (fun S => F311.blockers.wins S != F311.wins S)

-- vetoesAreKeptByARemoval: owner 1 blocks alone, and still does after owner 3
-- is removed; once owner 1 herself is removed, she blocks nothing
#guard (F311.silence [3]).blockers.wins [1]
#guard (subsets [1, 2, 3]).all (fun B =>
  !(F311.blockers.wins B && B.any (fun o => o != 3)) || (F311.silence [3]).blockers.wins B)
#guard !(F311.silence [1]).blockers.wins [1]

/-- Weights 2, 2, 2, 1 with T = 6. -/
def F2221 : Family := Family.weighted [(1, 2), (2, 2), (3, 2), (4, 1)] 6

-- removingTwoSetsIsRemovingTheirUnion: in either order, and at once
#guard (subsets [1, 2, 3, 4]).all (fun S =>
  ((F2221.silence [3]).silence [4]).wins S == (F2221.silence [3, 4]).wins S &&
  ((F2221.silence [4]).silence [3]).wins S == (F2221.silence [3, 4]).wins S)
#guard ((F2221.silence [3]).silence [4]).owners == (F2221.silence [3, 4]).owners
-- removing owner 3 alone is not removing 3 and 4
#guard (subsets [1, 2, 3, 4]).any (fun S =>
  (F2221.silence [3]).wins S != (F2221.silence [3, 4]).wins S)

/-! ## The same, on the machine

A lane of A, B and C with weights 3, 1, 1, T = 4 and the timer at 10: its
owner state's family is `W311`, `F311` over the seat ids. -/

/-- `Family.Monotone`, by evaluation over the subsets of the owners. -/
def monotoneOn (F : Family) : Bool :=
  (subsets F.owners).all (fun S => (subsets F.owners).all (fun S' =>
    !(S.all S'.contains && F.wins S) || F.wins S'))

def seats311 : List Seat := [⟨101, 1, 3⟩, ⟨102, 2, 1⟩, ⟨103, 3, 1⟩]
def lane311 : State := State.lane seats311 4 100 99 (some 10)
def W311 : Family := Family.weighted [(101, 3), (102, 1), (103, 1)] 4

-- the hypotheses hold together: the families are monotone, the weights reach
-- T, and a veto holder remains after the removal
#guard [F3, F311, F2221, W311].all monotoneOn
#guard decide (4 ≤ weightOf [(1, 3), (2, 1), (3, 1)] [1, 2, 3]) &&
  decide (6 ≤ weightOf [(1, 2), (2, 2), (3, 2), (4, 1)] [1, 2, 3, 4])
-- edition 3: an owner state's family is by person (law 18); seat 10n is person n
#guard (subsets [101, 102, 103]).all (fun S =>
    (ownerState lane311.started).any (fun x => x.2.family.wins (S.map (· - 100)) == W311.wins S))

/-- An owner act that only switches the timer off, sent by A with the voices
`v`. -/
def timerOff (v : List Id) : Act :=
  ownerAct 380 (me 1) 100 { seats := seats311, T := 4, timer := none, signatures := false } v

/-- The voices of the seats `S` for `timerOff`, then the act. -/
def offVia (S : List Nat) : List Act :=
  (S.map (fun sid => voice (Id.ofNat (sid + 280)) (sid - 100) (Id.ofNat sid) (timerOff []) (some 100))) ++
    [timerOff (S.map (fun sid => Id.ofNat (sid + 280)))]

def lastVerdict (h : List Act) : Option Verdict := (verdicts .v3 b0 lane311 h).getLast?

-- whoCanBlock, theBlockersOfWeightsAreANumber: the voices of A and C take
-- the change; those of B and C, which A blocks alone, are refused, and so are
-- A's alone, which B and C block together
#guard lastVerdict (offVia [101, 103]) == some T
#guard lastVerdict (offVia [102, 103]) == some (R .backed)
#guard lastVerdict (offVia [101]) == some (R .backed)
#guard W311.blockers.wins [101] && W311.blockers.wins [102, 103] && !W311.blockers.wins [102]
-- theBlockersOfTheBlockersAreTheWinners: on every set of voices, the change
-- is taken exactly when the blockers of the blockers win
#guard (subsets [101, 102, 103]).all (fun S =>
  (lastVerdict (offVia S) == some T) == W311.blockers.blockers.wins S)

/-- A lane of four with weights 3, 1, 1, 1, T = 5 and the timer at 10: A
blocks alone, and so do B, C and D together. A's removal of C and D by
silence, at `time`, with the voices `v`: A and B remain, with T = 4. -/
def lane3111 : State :=
  State.lane [⟨101, 1, 3⟩, ⟨102, 2, 1⟩, ⟨103, 3, 1⟩, ⟨104, 4, 1⟩] 5 100 99 (some 10)
def W3111 : Family := Family.weighted [(101, 3), (102, 1), (103, 1), (104, 1)] 5
def removeVeto (v : List Id) (time : Nat) : Act :=
  ownerAct 370 (me 1) 100
    { seats := [⟨101, 1, 3⟩, ⟨102, 2, 1⟩], T := 4, timer := some 10, signatures := false }
    v [] [103, 104] { time := time }
def hVeto : List Act :=
  [challenge 361 1 101 3, challenge 362 1 101 4,
   voice 363 1 101 (removeVeto [] 0) (some 100), voice 364 2 102 (removeVeto [] 0) (some 100)]

-- vetoesAreKeptByARemoval: the voices of A and B (weight 4) do not reach
-- T = 5, so the removal rests on silence: taken at time 10, refused at 9 when
-- their time has not run out, refused at 10 with A's voice alone
#guard monotoneOn W3111 && W3111.blockers.wins [101] && W3111.blockers.wins [102, 103, 104]
#guard verdicts .v3 b0 lane3111 (hVeto ++ [removeVeto [363, 364] 10]) == [T, T, T, T, T]
#guard verdictAfter .v3 b0 lane3111 hVeto (removeVeto [363, 364] 9) == R .backed
#guard verdictAfter .v3 b0 lane3111 hVeto (removeVeto [363] 10) == R .backed
-- in the state it leaves A still blocks alone, and the blockers are those of
-- the family the removal was judged against
#guard (ownerState (run .v3 b0 lane3111 (hVeto ++ [removeVeto [363, 364] 10])).state.started).any
  (fun x => x.2.family.blockers.wins [1] &&
    (subsets [101, 102, 103, 104]).all (fun B =>
      x.2.family.blockers.wins (B.map (· - 100)) == (W3111.silence [103, 104]).blockers.wins B))

/-- A lane of four with weights 2, 2, 2, 1, T = 6 and the timer at 10; A
challenges C and D at time 0, A and B give their voices to their removal. -/
def seats2221 : List Seat := [⟨101, 1, 2⟩, ⟨102, 2, 2⟩, ⟨103, 3, 2⟩, ⟨104, 4, 1⟩]
def lane2221 : State := State.lane seats2221 6 100 99 (some 10)
def W2221 : Family := Family.weighted [(101, 2), (102, 2), (103, 2), (104, 1)] 6
def removeCD (v : List Id) (time : Nat) : Act :=
  ownerAct 370 (me 1) 100
    { seats := [⟨101, 1, 2⟩, ⟨102, 2, 2⟩], T := 4, timer := some 10, signatures := false }
    v [] [103, 104] { time := time }
def hTwo : List Act :=
  [challenge 361 1 101 3, challenge 362 1 101 4, voice 363 1 101 (removeCD [] 0) (some 100),
   voice 364 2 102 (removeCD [] 0) (some 100)]

-- removingTwoSetsIsRemovingTheirUnion: the removal of C and D in one act is
-- taken at time 10 and refused at 9; the state it leaves has the owners and
-- winning sets of removing C, then D, and of removing D, then C
#guard verdicts .v3 b0 lane2221 (hTwo ++ [removeCD [363, 364] 10]) == [T, T, T, T, T]
#guard verdictAfter .v3 b0 lane2221 hTwo (removeCD [363, 364] 9) == R .backed
#guard (ownerState (run .v3 b0 lane2221 (hTwo ++ [removeCD [363, 364] 10])).state.started).any
  (fun x => x.2.family.owners == ((W2221.silence [103]).silence [104]).owners.map (· - 100) &&
    (subsets [101, 102, 103, 104]).all (fun S =>
      x.2.family.wins (S.map (· - 100)) == ((W2221.silence [103]).silence [104]).wins S &&
      x.2.family.wins (S.map (· - 100)) == ((W2221.silence [104]).silence [103]).wins S))

end Machine.LawsPairs

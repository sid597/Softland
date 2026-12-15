import Machine.LawsDefs
import Machine.Pairs
import Machine.LawsPairs.Fixtures

namespace Machine.LawsPairs

open Machine.Pairs

/-! ## C. Stored code -/

/-- Two operations on a counter. `dec` takes one off and comes back to itself,
and ends with 0 when the counter is at 0. `halt` ends with the counter. -/
inductive Op2 where
  | dec | halt

def ops2 : Interp.Ops Nat Nat :=
  { Op := Op2,
    run := fun op n =>
      match op with
      | .dec => if n == 0 then (n, .done 0) else (n - 1, .goto 0)
      | .halt => (n, .done n),
    cost := fun op =>
      match op with
      | .dec => ⟨1, 2⟩
      | .halt => ⟨1, 0⟩ }

def countDown : List ops2.Op := [Op2.dec]

/-- The same operations, with `dec` free. -/
def opsFree : Interp.Ops Nat Nat := { ops2 with cost := fun _ => ⟨0, 0⟩ }

/-- A later edition: the two operations as they were, and a third. -/
def ops3 : Interp.Ops Nat Nat :=
  { Op := Option Op2,
    run := fun op n =>
      match op with
      | some o => ops2.run o n
      | none => (n + 1, .goto 0),
    cost := fun op =>
      match op with
      | some o => ops2.cost o
      | none => ⟨5, 5⟩ }

/-- An edition that changes what `dec` costs. -/
def opsDear : Interp.Ops Nat Nat := { ops2 with cost := fun _ => ⟨3, 3⟩ }

-- aRunWithinItsBudgetEnds: a run of budget 2 has ended after 3 operations,
-- whatever its input; where an operation is free, a run need not end
#guard (Interp.runFor ops2 countDown ⟨2, 100⟩ 3 (Interp.start 5)).ended
#guard (Interp.runFor ops2 countDown ⟨2, 100⟩ 3 (Interp.start 5)) == .over ⟨2, 4⟩
#guard (Interp.runFor ops2 countDown ⟨10, 100⟩ 11 (Interp.start 3)) == .done 0 ⟨4, 8⟩
#guard !(Interp.runFor opsFree countDown ⟨2, 100⟩ 3 (Interp.start 5)).ended
#guard !(Interp.runFor opsFree countDown ⟨2, 100⟩ 1000 (Interp.start 2000)).ended

-- aRunCostsNoMoreThanItsBudget: in steps and in bytes; the operation that does
-- not fit is not run
#guard (Interp.runFor ops2 countDown ⟨10, 3⟩ 11 (Interp.start 3)) == .over ⟨1, 2⟩
#guard (List.range 12).all (fun n =>
  (Interp.runFor ops2 countDown ⟨10, 3⟩ n (Interp.start 3)).spent.within ⟨10, 3⟩)
#guard (Interp.runFor ops2 countDown ⟨10, 100⟩ 11 (Interp.start 3)).spent.within ⟨10, 100⟩
#guard !(Interp.Cost.within ⟨11, 0⟩ ⟨10, 100⟩) && !(Interp.Cost.within ⟨0, 101⟩ ⟨10, 100⟩)

-- aRunGivesTheSameValueEveryTime: once ended, a longer run is the same run; a
-- run that has not ended yet is not
#guard Interp.runFor ops2 countDown ⟨10, 100⟩ 4 (Interp.start 3) ==
  Interp.runFor ops2 countDown ⟨10, 100⟩ 50 (Interp.start 3)
#guard Interp.runFor ops2 countDown ⟨10, 100⟩ 3 (Interp.start 3) !=
  Interp.runFor ops2 countDown ⟨10, 100⟩ 4 (Interp.start 3)
#guard Interp.runFor ops2 ([] : List Op2) ⟨10, 100⟩ 5 (Interp.start 3) == .stuck ⟨0, 0⟩

-- aLaterEditionRunsOldCodeTheSame: old code runs the same under an edition
-- that kept its operations, and not under one that changed a cost
#guard (List.range 12).all (fun n =>
  Interp.runFor ops3 (countDown.map some) ⟨10, 100⟩ n (Interp.start 3) ==
    Interp.runFor ops2 countDown ⟨10, 100⟩ n (Interp.start 3))
#guard Interp.runFor opsDear countDown ⟨10, 100⟩ 11 (Interp.start 3) !=
  Interp.runFor ops2 countDown ⟨10, 100⟩ 11 (Interp.start 3)

/-- What the refusers are given of part 5 for A's row, with the rules `rs`. -/
def viewWith (rs : List Rule) : View := { viewOf .v3 lane3 aRow with rules := rs }

-- aStoredRuleCanOnlyRefuse: A's row of 3 is allowed; one more rule refuses
-- it; no further rule lets it through again
#guard Allowed aRow (viewWith []) .open pol0 3 Table.v3.code
#guard !Allowed aRow (viewWith [.valueAtMost 1]) .open pol0 3 Table.v3.code
#guard !Allowed aRow (viewWith [.valueAtMost 9, .valueAtMost 1]) .open pol0 3 Table.v3.code
#guard !Allowed aRow (viewWith []) .open { pol0 with globalRules := [.valueAtMost 1] } 3
  Table.v3.code

-- aRuleRefusesOnlyARowOfItsOwnPart: a rule of part 6 refuses a row of part 6,
-- no row of part 5, and no give
#guard verdicts .v3 b0 lane3
  [control 341 (me 1) 101 6 .rule (.rule (.rowsAtMost 0)), aRow, rowIn 506 (me 1) 6 101 1,
   give 307 (me 1) 101 (.person 4) ⟨6, true, false, false⟩] == [T, T, R .rule, T]

/-- A row of value `v` as an act starts it. -/
def rowOf (v : Nat) : Start := firstStart (rowIn 520 (me 4) 5 372 1 v)

-- aRuleReadsItsPartThroughWhatTheSenderMaySee: a rule that reads the part only
-- for a value over 5. A sender who may not see is refused on a row of 9, on
-- which it reads, and not on a row of 3. A sender who sees gets what the rule
-- says. A rule that looks only at the act says the same to both.
#guard (Rule.bigRowsAtMost 5 0).objects true (rowOf 9) none
#guard !(Rule.bigRowsAtMost 5 0).objects true (rowOf 3) none
#guard !(Rule.bigRowsAtMost 5 1).objects true (rowOf 9) (some [])
#guard (Rule.bigRowsAtMost 5 0).objects true (rowOf 9) (some [])
#guard (Rule.valueAtMost 5).objects true (rowOf 9) none &&
  (Rule.valueAtMost 5).objects true (rowOf 9) (some [])
#guard !(Rule.valueAtMost 5).objects true (rowOf 3) none
-- call 4, before the third pass: she is refused on every row
#guard (Rule.bigRowsAtMost 5 0).objects false (rowOf 3) none
-- on the machine: D may write on part 5 and may not see it
#guard verdicts .v3 b0 lane3 ([dWrite, bigRule] ++ dRows) == [T, T, T, R .rule]

end Machine.LawsPairs

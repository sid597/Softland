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

/-- A rule of part 5 in its own slot `(0, c)`, sent by owner A. -/
def ruleIn (id : Id) (c : Nat) (r : Rule) : Act :=
  { control id (me 1) 101 5 .rule (.rule r) with
    starts := [{ id := id, kind := .rule, holder := .person 1, payload := .body (.rule r),
                 slot := some (0, c) }] }

/-- The item that rule is, once stored. -/
def ruleItem (id : Id) (c : Nat) (r : Rule) : Item :=
  { id := id, kind := .rule, holder := .person 1, payload := .body (.rule r),
    slot := some (0, c), place := .part 5 }

/-- `s` with one more item. -/
def withItem (s : State) (it : Item) : State := { s with started := s.started ++ [it] }

/-- The act names no item `i`. -/
def namesNot (a : Act) (i : Id) : Bool :=
  !a.ends.contains i && !a.standsOn.contains i &&
    a.starts.all (fun st => st.id != i && st.replaces != some i && st.src != some i)

/-- The hypotheses of the first half of `aStoredRuleCanOnlyRefuse`, without
the one on a stale rule. -/
def freshRule (s : State) (a : Act) (it : Item) : Bool :=
  it.kind == .rule && !(s.started.map (·.id)).contains it.id && !s.ended.contains it.id &&
    s.started.all (fun x => x.src != some it.id && x.replaces != some it.id &&
      x.givenFrom != some it.id && x.lentFrom != some it.id) &&
    slotItems s.started .rule it.place it.slot == [] && namesNot a it.id

/-- The part stores a rule on a stale write of its own, still the latest. -/
def storesStale (s : State) (pl : Place) : Bool :=
  s.started.any (fun x => x.kind == .rule && x.place == pl && isLatest s.started x &&
    (ruleOf x).any Rule.isStale)

-- aStoredRuleCanOnlyRefuse, on the refusers: A's row of 3 is allowed; one
-- more rule refuses it; no further rule lets it through again
#guard Allowed aRow (viewWith []) .open pol0 3 Table.v3.code
#guard !Allowed aRow (viewWith [.valueAtMost 1]) .open pol0 3 Table.v3.code
#guard !Allowed aRow (viewWith [.valueAtMost 9, .valueAtMost 1]) .open pol0 3 Table.v3.code
#guard !Allowed aRow (viewWith []) .open { pol0 with globalRules := [.valueAtMost 1] } 3
  Table.v3.code

-- aStoredRuleCanOnlyRefuse, on the machine: storing a rule in a fresh slot
-- turns A's taken row into a refusal in a rule's name, and the hypotheses
-- hold together
#guard freshRule lane3 aRow (ruleItem 900 7 (.valueAtMost 1))
#guard judge .v3 b0 lane3 aRow == T
#guard judge .v3 b0 (withItem lane3 (ruleItem 900 7 (.valueAtMost 1))) aRow == R .rule
#guard judge .v3 b0 (withItem lane3 (ruleItem 900 7 (.valueAtMost 9))) aRow == T
-- and the machine stores such a rule
#guard verdicts .v3 b0 lane3 [ruleIn 900 7 (.valueAtMost 1), aRow] == [T, R .rule]
#guard verdicts .v3 b0 lane3 [ruleIn 900 7 (.valueAtMost 9), aRow] == [T, T]
-- a global rule: taken without it, refused with it
#guard judge .v3 (b0.map (fun p => { p with globalRules := Rule.valueAtMost 1 :: p.globalRules }))
  lane3 aRow == R .rule
-- the prover's state: an item that hangs on rule 2 before 2 is started; the
-- new hypothesis leaves it out
def hangsOn2 : Item :=
  { id := 1, kind := .given, holder := .system, payload := .body .none, hangs := true,
    src := some 2, place := .part 0 }
def sHangs : State := { lane3 with started := lane3.started ++ [hangsOn2] }
#guard !freshRule sHangs aRow (ruleItem 2 7 (.valueAtMost 1))
#guard freshRule lane3 aRow (ruleItem 2 7 (.valueAtMost 1)) ||
  (lane3.started.map (·.id)).contains 2
-- the part's first rule on a stale write is a setting (K083): it lets r3
-- through, and the statement does not say it, since the part stored none
def sStale : State := (run .v3 b0 lane3 [r1, r2]).state
#guard freshRule sStale (r3 501) (ruleItem 900 7 (.stale .never)) && !storesStale sStale (.part 5)
#guard judge .v3 b0 sStale (r3 501) == R .rule
#guard judge .v3 b0 (withItem sStale (ruleItem 900 7 (.stale .never))) (r3 501) == T
-- beside a stored one, a further rule on a stale write only refuses
def sNever : State := (run .v3 b0 lane3 [staleRule .never, r1, r2]).state
#guard freshRule sNever (r3 501) (ruleItem 900 7 (.stale .latest)) && storesStale sNever (.part 5)
#guard judge .v3 b0 sNever (r3 501) == T
#guard judge .v3 b0 (withItem sNever (ruleItem 900 7 (.stale .latest))) (r3 501) == R .rule

-- aRuleRefusesOnlyARowOfItsOwnPart: a rule of part 6 refuses a row of part 6,
-- no row of part 5, and no give
#guard verdicts .v3 b0 lane3
  [control 341 (me 1) 101 6 .rule (.rule (.rowsAtMost 0)), aRow, rowIn 506 (me 1) 6 101 1,
   give 307 (me 1) 101 (.person 4) ⟨6, true, false, false⟩] == [T, T, R .rule, T]
-- a rule lifted by a later one in its slot refuses nothing: refused under 5,
-- taken once 5 is lifted to 100, and the old rule is no longer the latest
def at5 : Act := control 560 (me 1) 101 5 .rule (.rule (.valueAtMost 5))
def at100 : Act := control 561 (me 1) 101 5 .rule (.rule (.valueAtMost 100))
def row10 : Act := rowIn 530 (me 1) 5 101 1 10
#guard verdicts .v3 b0 lane3 [at5, row10] == [T, R .rule]
#guard verdicts .v3 b0 lane3 [at5, at100, row10] == [T, T, T]
#guard let s := (run .v3 b0 lane3 [at5]).state
  (find s.started 560).any (isLatest s.started) &&
    (Rule.valueAtMost 5).objects true (firstStart row10) (s.rowsFor (.person 1) (.part 5))
#guard let s := (run .v3 b0 lane3 [at5, at100]).state
  (find s.started 560).any (fun it => !isLatest s.started it) &&
    (Rule.valueAtMost 5).objects true (firstStart row10) (s.rowsFor (.person 1) (.part 5))
-- the code's default on a stale write refuses only where the part stores no
-- rule on a stale write: refused without one, taken under its own `never`
#guard verdicts .v3 b0 lane3 [r1, r2, r3 501] == [T, T, R .rule]
#guard partVerdicts .never [r1, r2, r3 501] == [T, T, T]
#guard !storesStale sStale (.part 5) &&
  (Rule.stale Table.v3.stale).objects true (firstStart (r3 501))
    (sStale.rowsFor (.person 1) (.part 5))
#guard storesStale sNever (.part 5) &&
  (Rule.stale Table.v3.stale).objects true (firstStart (r3 501))
    (sNever.rowsFor (.person 1) (.part 5))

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
-- on the machine: D may write on part 5 and may not see it; the judge gives
-- the refusers no rows for her and the part's rows for A
#guard Table.v3.code.rulesBySee
-- neon's `badJudgeCall4`: D may not see part 5; under `bigRowsAtMost 10 1`
-- her row of 5, on which the rule does not read, is taken (call 4 would refuse
-- it), and her row of 11, on which it reads, is refused in the rule's name
def rule10 : Act := control 512 (me 1) 101 5 .rule (.rule (.bigRowsAtMost 10 1))
#guard verdicts .v3 b0 lane3 [dWrite, rule10, row 522 (me 4) 5 372 5] == [T, T, T]
#guard verdicts .v3 b0 lane3 [dWrite, rule10, row 523 (me 4) 5 372 11] == [T, T, R .rule]
#guard !(Rule.bigRowsAtMost 10 1).objects Table.v3.code.rulesBySee (rowOf 5) none &&
  (Rule.bigRowsAtMost 10 1).objects false (rowOf 5) none &&
  (Rule.bigRowsAtMost 10 1).objects Table.v3.code.rulesBySee (rowOf 11) none
-- break 7a: bigRowsAtMost 5 0 on a row of 3 says nothing for any rows, and
-- she who may not see runs it; on a row of 9 some rows make it refuse
#guard !(Rule.bigRowsAtMost 5 0).objects true (rowOf 3) none &&
  !(Rule.bigRowsAtMost 5 0).says (rowOf 3) (.value 3) []
#guard (Rule.bigRowsAtMost 5 0).objects true (rowOf 9) none &&
  (Rule.bigRowsAtMost 5 0).says (rowOf 9) (.value 9) []
-- break 7b: D's row of 9, to which the part's latest rule objects, is not
-- taken; her row of 3, to which no rule objects, is
#guard let s := (run .v3 b0 lane3 [dWrite, bigRule]).state
  (find s.started 511).any (isLatest s.started) &&
    (Rule.bigRowsAtMost 5 0).objects true (rowOf 9) (s.rowsFor (.person 4) (.part 5)) &&
    judge .v3 b0 s (row 521 (me 4) 5 372 9) == R .rule &&
    judge .v3 b0 s (row 520 (me 4) 5 372 3) == T
#guard verdicts .v3 b0 lane3 ([dWrite, bigRule] ++ dRows) == [T, T, T, R .rule]
#guard let s := (run .v3 b0 lane3 [dWrite, bigRule]).state
  (viewOf .v3 s (row 521 (me 4) 5 372 9)).rows == none &&
    (viewOf .v3 s aRow).rows.isSome

end Machine.LawsPairs

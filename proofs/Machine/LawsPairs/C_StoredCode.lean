import Machine.LawsDefs
import Machine.Reached
import Machine.NextAct
import Machine.Laws.C_StoredCode
import Machine.Pairs
import Machine.LawsPairs.Fixtures

namespace Machine.LawsPairs

open Machine.Pairs

/-! ## C. Stored code

The guards of this first part are run 3's, on `Table.v3` and the hand-made
`lane3`: older guards, kept. The statements of run 4 are said of `Table.v5`
at reached lines; their pairs are in `Machine.LawsPairs.C4`, at the end. -/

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
    (Rule.valueAtMost 5).objects true (firstStart row10) (s.rowsFor row10)
#guard let s := (run .v3 b0 lane3 [at5, at100]).state
  (find s.started 560).any (fun it => !isLatest s.started it) &&
    (Rule.valueAtMost 5).objects true (firstStart row10) (s.rowsFor row10)
-- the code's default on a stale write refuses only where the part stores no
-- rule on a stale write: refused without one, taken under its own `never`
#guard verdicts .v3 b0 lane3 [r1, r2, r3 501] == [T, T, R .rule]
#guard partVerdicts .never [r1, r2, r3 501] == [T, T, T]
#guard !storesStale sStale (.part 5) &&
  (Rule.stale Table.v3.stale).objects true (firstStart (r3 501))
    (sStale.rowsFor (r3 501))
#guard storesStale sNever (.part 5) &&
  (Rule.stale Table.v3.stale).objects true (firstStart (r3 501))
    (sNever.rowsFor (r3 501))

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
    (Rule.bigRowsAtMost 5 0).objects true (rowOf 9) (s.rowsFor (row 521 (me 4) 5 372 9)) &&
    judge .v3 b0 s (row 521 (me 4) 5 372 9) == R .rule &&
    judge .v3 b0 s (row 520 (me 4) 5 372 3) == T
#guard verdicts .v3 b0 lane3 ([dWrite, bigRule] ++ dRows) == [T, T, T, R .rule]
#guard let s := (run .v3 b0 lane3 [dWrite, bigRule]).state
  (viewOf .v3 s (row 521 (me 4) 5 372 9)).rows == none &&
    (viewOf .v3 s aRow).rows.isSome

end Machine.LawsPairs

/-! ## Run 4: pairs on reached lines, under `Table.v5` (rule 4, K262)

Every history starts where a deploy leaves the machine (`cD`, `Deploy.ok`)
and runs at lane 5, each act finding its base point (`Whole.pointsExist`): so
each line it reaches is a `ReachedLane`, and `ok h` is the Bool half of
`ReachedWhole`. `next h a` adds the Bool half of `nextActAt`'s lane case: the
point `a` is judged at is in the base's record. Ids are written as `Table.v5`
makes them (`⟨act id, index⟩`). Person 1 makes the lane and owns it (seat
`S`); persons 4 and 5 have signed in. -/

namespace Machine.LawsPairs.C4

open Machine Machine.Laws.StoredCode

def pers (n : Nat) : Sender := { who := .person n, verifier := 7 }

def cD : Deploy :=
  { seats := [⟨101, 1, 1⟩], T := 1, stateId := 100, ways := [(90, 7)],
    keys := [(91, 1, 11)], persons := [(94, 1), (97, 4), (98, 5)] }

def aid (s : Sender) (v : Nat) : ActId := .picked s.who 0 v
def mid (s : Sender) (v : Nat) (i : Nat := 0) : Id := ⟨aid s v, i⟩

/-- The making of a lane, with one ownership for `owner` (law 55). -/
def mk (s : Sender) (v owner : Nat) : Act :=
  let i := aid s v
  { id := i, sender := s, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .lane, holder := .person owner, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownership, holder := .person owner, payload := .body .none },
               { id := ⟨i, 2⟩, kind := .ownerState, holder := s.who,
                 payload := .body (.owners { seats := [⟨⟨i, 1⟩, owner, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }

/-- Person 1's ownership of lane 5. -/
def S : Id := mid (pers 1) 10 1

/-- A rule of part `part` in slot `(0, c)`, standing on `seat`. -/
def cRule (s : Sender) (v : Nat) (seat : Id) (part c : Nat) (r : Rule) : Act :=
  { id := aid s v, sender := s, place := .part part,
    starts := [{ id := mid s v, kind := .rule, holder := s.who, payload := .body (.rule r),
                 slot := some (0, c) }], standsOn := [seat] }

/-- A row of value `val` into cell (1, 1) of part `part`, written under `src`
and naming `on`; `rep` the row it replaces. -/
def cRow (s : Sender) (v part : Nat) (src : Id) (val : Nat) (on : List Id := [src])
    (rep : Option Id := none) : Act :=
  { id := aid s v, sender := s, place := .part part,
    starts := [{ id := mid s v, kind := .row, holder := s.who, payload := .body (.row (.value val)),
                 slot := some (1, 1), src := some src, replaces := rep }], standsOn := on }

/-- A give of `r` from `src` to `to`. -/
def cGive (s : Sender) (v : Nat) (src : Id) (to : Party) (r : Right) : Act :=
  { id := aid s v, sender := s, place := .part r.part,
    starts := [{ id := mid s v, kind := .given, holder := to, payload := .body (.right r),
                 src := some src }], standsOn := [src] }

def wOf (h : List Act) : Whole := Whole.run Table.v5 (Whole.begin cD [5]) (h.map (.lane 5))
def ok (h : List Act) : Bool :=
  cD.ok && Whole.pointsExist Table.v5 (Whole.begin cD [5]) (h.map (.lane 5))
def lineOf (h : List Act) : Line := ((wOf h).lanes.line 5).getD ⟨{}, []⟩
def baseOf (h : List Act) : BaseRecord := (wOf h).base.2
def vs (h : List Act) : List Verdict := (lineOf h).verdicts
def next (h : List Act) (a : Act) : Bool :=
  ok h && decide ((judgingPoint Table.v5 (lineOf h).state a).base < (baseOf h).length)
/-- The verdict on `a` as the next act after `h`. -/
def jv (h : List Act) (a : Act) : Verdict := judge Table.v5 (baseOf h) (lineOf h).state a

def T : Verdict := .taken
def R (w : Why) : Verdict := .refused w

def see : Right := ⟨5, true, false, false⟩
def wr : Right := ⟨5, false, true, false⟩
def h0 : List Act := [mk (pers 1) 10 1]

#guard cD.ok
#guard ok h0 && vs h0 == [T]

/-! ### aStoredRuleCanOnlyRefuse -/

/-- A rule item in slot `(0, c)` of part 5, under an id no act made. -/
def ruleItem (c : Nat) (r : Rule) : Item :=
  { id := mid (pers 1) 900, kind := .rule, holder := .person 1, payload := .body (.rule r),
    slot := some (0, c), place := .part 5 }

def plusItem (s : State) (it : Item) : State := { s with started := s.started ++ [it] }

/-- The hypotheses of the first half, without the one on a stale rule, with
the act's starts as the gate makes their ids. -/
def fresh (s : State) (a : Act) (it : Item) : Bool :=
  it.kind == .rule && !(s.started.map (·.id)).contains it.id && !s.ended.contains it.id &&
    s.started.all (fun x => x.src != some it.id && x.replaces != some it.id &&
      x.givenFrom != some it.id && x.lentFrom != some it.id) &&
    slotItems s.started .rule it.place it.slot == [] &&
    !a.ends.contains it.id && !a.standsOn.contains it.id &&
    (Table.v5.idsOf a).starts.all (fun st =>
      st.id != it.id && st.replaces != some it.id && st.src != some it.id)

/-- The part stores a rule on a stale write of its own, still the latest. -/
def storesStale (s : State) (pl : Place) : Bool :=
  s.started.any (fun x => x.kind == .rule && x.place == pl && isLatest s.started x &&
    (ruleOf x).any Rule.isStale)

def row3 : Act := cRow (pers 1) 30 5 S 3

-- the hypotheses hold together at the reached line after the making, with the
-- owner's row of 3 next: taken as the line stands; one more rule of at most 1
-- refuses it in a rule's name; one of at most 9 leaves it taken
#guard next h0 row3 && fresh (lineOf h0).state row3 (ruleItem 7 (.valueAtMost 1))
#guard jv h0 row3 == T
#guard judge Table.v5 (baseOf h0) (plusItem (lineOf h0).state (ruleItem 7 (.valueAtMost 1))) row3 ==
  R .rule
#guard judge Table.v5 (baseOf h0) (plusItem (lineOf h0).state (ruleItem 7 (.valueAtMost 9))) row3 == T
-- the machine stores such a rule, and then refuses the row, or takes it
#guard vs (h0 ++ [cRule (pers 1) 40 S 5 7 (.valueAtMost 1), row3]) == [T, T, R .rule]
#guard vs (h0 ++ [cRule (pers 1) 40 S 5 7 (.valueAtMost 9), row3]) == [T, T, T]
-- a global rule: taken without it, refused with it
#guard judge Table.v5 ((baseOf h0).map (fun p => { p with globalRules := Rule.valueAtMost 1 ::
  p.globalRules })) (lineOf h0).state row3 == R .rule
#guard judge Table.v5 ((baseOf h0).map (fun p => { p with globalRules := Rule.valueAtMost 9 ::
  p.globalRules })) (lineOf h0).state row3 == T

-- a stale write: rows 31 and 32 in one cell, then 33 replacing 31, which is
-- no longer the latest. The code's default refuses it; the part's first rule
-- on a stale write is a setting (K083) and lets it through, which the
-- statement does not say; beside a stored `never`, a further `latest` refuses
def stA : Act := cRow (pers 1) 31 5 S 1
def stB : Act := cRow (pers 1) 32 5 S 2
def stC : Act := cRow (pers 1) 33 5 S 3 [S] (some (mid (pers 1) 31))
def hSt : List Act := h0 ++ [stA, stB]
def never : Act := cRule (pers 1) 35 S 5 3 (.stale .never)
def hNever : List Act := h0 ++ [never, stA, stB]
#guard ok hSt && vs hSt == [T, T, T] && vs (hSt ++ [stC]) == [T, T, T, R .rule]
#guard next hSt stC && fresh (lineOf hSt).state stC (ruleItem 7 (.stale .never)) &&
  !storesStale (lineOf hSt).state (.part 5)
#guard judge Table.v5 (baseOf hSt) (plusItem (lineOf hSt).state (ruleItem 7 (.stale .never))) stC == T
#guard vs (hNever ++ [stC]) == [T, T, T, T, T]
#guard next hNever stC && fresh (lineOf hNever).state stC (ruleItem 7 (.stale .latest)) &&
  storesStale (lineOf hNever).state (.part 5)
#guard judge Table.v5 (baseOf hNever)
  (plusItem (lineOf hNever).state (ruleItem 7 (.stale .latest))) stC == R .rule

/-! ### aRuleRefusesOnlyARowOfItsOwnPart -/

-- a rule of part 6 refuses a row of part 6 and no row of part 5
def rule6 : Act := cRule (pers 1) 41 S 6 0 (.rowsAtMost 0)
def row6 : Act := cRow (pers 1) 43 6 S 1
#guard vs (h0 ++ [rule6, cRow (pers 1) 42 5 S 1, row6]) == [T, T, T, R .rule]
-- the refused one is the next act at a reached line, and its witness is the
-- latest rule of its own part, run on what the owner names
#guard next (h0 ++ [rule6]) row6 && jv (h0 ++ [rule6]) row6 == R .rule &&
  (let s := (lineOf (h0 ++ [rule6])).state
   (find s.started (mid (pers 1) 41)).any (isLatest s.started) &&
     (Rule.rowsAtMost 0).objects true (firstStart row6) (rowsNamed s row6))
-- a rule lifted by a later one in its slot refuses nothing
def at5 : Act := cRule (pers 1) 44 S 5 0 (.valueAtMost 5)
def at100 : Act := cRule (pers 1) 45 S 5 0 (.valueAtMost 100)
def row10 : Act := cRow (pers 1) 46 5 S 10
#guard vs (h0 ++ [at5, row10]) == [T, T, R .rule]
#guard vs (h0 ++ [at5, at100, row10]) == [T, T, T, T]
#guard let s := (lineOf (h0 ++ [at5, at100])).state
  (find s.started (mid (pers 1) 44)).any (fun it => !isLatest s.started it)

/-! ### aRuleReadsItsPartThroughWhatTheSenderMaySee -/

/-- Person 4 holds write on part 5 (`GW`) and see of it (`GS`), in two gives;
the owner stores a rule that reads the part only on a value over 10, and
objects where the part has a row. -/
def gW : Act := cGive (pers 1) 20 S (.person 4) wr
def gS : Act := cGive (pers 1) 21 S (.person 4) see
def GW : Id := mid (pers 1) 20
def GS : Id := mid (pers 1) 21
def rule10 : Act := cRule (pers 1) 22 S 5 0 (.bigRowsAtMost 10 1)
def hR : List Act := h0 ++ [gW, gS, rule10]

/-- Her row of `val`, naming `on`. -/
def her (v val : Nat) (on : List Id) : Act := cRow (pers 4) v 5 GW val on

#guard ok hR && vs hR == [T, T, T, T]
-- she may see part 5; an act naming only GW is given no rows, one naming GS too
-- is given the part's rows, as the judge gives them
#guard maySee (lineOf hR).state (.person 4) (.part 5)
#guard rowsNamed (lineOf hR).state (her 60 11 [GW]) == none
#guard rowsNamed (lineOf hR).state (her 61 11 [GW, GS]) == some []
#guard [her 60 11 [GW], her 61 11 [GW, GS], her 62 5 [GW]].all (fun a =>
  next hR a && (viewOf Table.v5 (lineOf hR).state (Table.v5.idsOf a) []).rows ==
    rowsNamed (lineOf hR).state a)
-- naming no see: refused on a row of 11, on which the rule reads; taken on a
-- row of 5, on which it does not
#guard jv hR (her 60 11 [GW]) == R .rule
#guard jv hR (her 62 5 [GW]) == T
-- naming see: the rule says what it says of the rows: none yet, taken; once
-- the owner has written a row, refused
#guard jv hR (her 61 11 [GW, GS]) == T
#guard vs (hR ++ [cRow (pers 1) 50 5 S 1, her 61 11 [GW, GS]]) == [T, T, T, T, T, R .rule]
-- part 4's hypothesis holds at a reached line: the latest rule objects on what
-- she names, and the act is not taken
#guard let s := (lineOf hR).state
  (find s.started (mid (pers 1) 22)).any (isLatest s.started) &&
    (Rule.bigRowsAtMost 10 1).objects true (firstStart (her 60 11 [GW]))
      (rowsNamed s (her 60 11 [GW]))
-- a rule that looks only at the act says the same whatever she names
def hV : List Act := h0 ++ [gW, gS, cRule (pers 1) 23 S 5 0 (.valueAtMost 5)]
#guard ok hV && jv hV (her 63 9 [GW]) == R .rule && jv hV (her 64 9 [GW, GS]) == R .rule &&
  jv hV (her 65 3 [GW]) == T && jv hV (her 66 3 [GW, GS]) == T
-- why run 3's `State.rowsFor` (every see right she holds) gave way to
-- `rowsNamed` (C4, law 59): her row of 1 naming only GW is refused by
-- `rowsAtMost 5`, which objects on what she names.
-- Edition 4 (D15, K333), turned by law 59 ("from those ids and nowhere
-- else"): edition 3's guard showed that `rowsFor` gave the rule the part's
-- rows (none, `some []`) by the see right she holds and does not name, and so
-- differed from the judge's rows. `State.rowsFor` now takes the act and is
-- `rowsNamed`: she may still see the part, the rule is given nothing, objects,
-- and the judge's rows are `rowsFor`'s.
def hM : List Act := h0 ++ [gW, gS, cRule (pers 1) 24 S 5 0 (.rowsAtMost 5)]
#guard ok hM && next hM (her 67 1 [GW]) && jv hM (her 67 1 [GW]) == R .rule
#guard let s := (lineOf hM).state
  let a := her 67 1 [GW]
  maySee s (.person 4) (.part 5) &&
    s.rowsFor a == none && s.rowsFor a == rowsNamed s a &&
    (Rule.rowsAtMost 5).objects true (Machine.LawsPairs.firstStart a) (s.rowsFor a) &&
    (viewOf Table.v5 s (Table.v5.idsOf a) []).rows == s.rowsFor a

/-! Part (6), the breaker's history (`C_StoredCode-break.md`, checked in Lean
in `.lake/scratch/C_StoredCode/Mutant4.lean`): the owner ends the see she gave
person 4; her row of 11 still names it. `rowsNamed` gives the part's rows (one
row in `hX1`, none in `hX0`), she may not see the part, and the rule reads her
row. The frozen judge refuses her, not in the rule's name. The breaker's two
mutant judges, which ran the rule on those rows, gave `R .rule` at `hX1` and
`T` at `hX0`: part (6) fails on each, and parts (1) to (5) did not. -/
def rowOwn : Act := cRow (pers 1) 50 5 S 1
def endSee : Act :=
  { id := aid (pers 1) 25, sender := pers 1, place := .part 5, ends := [GS], standsOn := [S] }
def hX1 : List Act := hR ++ [rowOwn, endSee]
def hX0 : List Act := hR ++ [endSee]
def herX : Act := her 70 11 [GW, GS]

/-- Part (6) at the next act `a` after `h`, with `v` for the judge's verdict. -/
def sixth (h : List Act) (a : Act) (v : Verdict) : Bool :=
  let s := (lineOf h).state
  !(next h a && (rowsNamed s a).isSome && !maySee s a.sender.who a.place &&
      a.starts.any (fun st => st.kind == .row &&
        (rulesOf Table.v5 s a.place).any (fun r => r.reads st))) ||
    (match v with
     | .refused w => w != .rule
     | .taken => false)

-- the hypotheses hold at both reached lines
#guard ok hX1 && vs hX1 == [T, T, T, T, T, T] && next hX1 herX
#guard ok hX0 && vs hX0 == [T, T, T, T, T] && next hX0 herX
#guard [hX1, hX0].all (fun h =>
  let s := (lineOf h).state
  (rowsNamed s herX).isSome && !maySee s (.person 4) (.part 5) &&
    (Rule.bigRowsAtMost 10 1).reads (Machine.LawsPairs.firstStart herX))
#guard (rowsNamed (lineOf hX1).state herX).map (·.length) == some 1
#guard (rowsNamed (lineOf hX0).state herX).map (·.length) == some 0
-- the frozen judge meets part (6)
#guard jv hX1 herX == R .live && jv hX0 herX == R .live
#guard sixth hX1 herX (jv hX1 herX) && sixth hX0 herX (jv hX0 herX)
-- the breaker's mutants do not: refused in the rule's name, or taken
#guard !sixth hX1 herX (R .rule) && !sixth hX0 herX T
-- where she may see, part (6) asks nothing: her row naming GW and GS at hR
#guard sixth hR (her 61 11 [GW, GS]) T

end Machine.LawsPairs.C4

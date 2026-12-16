import Machine.LawsDefs
import Machine.Reached
import Machine.NextAct
import Machine.Laws.U_NonInterference

/-!
# U_NonInterference, run 5, stage 4, after neon (opus)

Both statements were proved false by D6 (`U_NonInterference_Proofs.lean`). Neon found two
more causes, each independent of D6 (in both histories `seenBy`, `rightsSeenBy` and
`hersToLearn` read alike in the two lines), so fixing D6 does not make U true
(`R5/sections/U_NonInterference-after-neon.md`). Neon's histories, from
`proofs/.lake/scratch/neon-4/CoreBugs.lean`, copied; both reached by a lane (no unreached
state); by evaluation through `decide +kernel` on closed histories, not through the contract.

1. `countFor` with `liveRows`: owner 1's `:replaces` of person 4's row, in a part person 4
   may write but not see, drops it from her count, so her next row is taken in one line and
   refused `.limit` in the other.
2. `actRoot` reads `(stood a started).head?` across parts: a stored reaction's lend on part 5,
   made under owner 1's lend but standing first on person 4's lend on part 6, is counted to
   person 4, so her first row is refused `.limit` in one line and taken in the other.
-/

namespace Machine.Proofs.Ed4.U_NonInterference3

open Machine Machine.Laws Machine.ReachedExamples

def S5 : Id := ⟨.picked (.person 1) 5 10, 1⟩
def mkLane5 : Act := mk5 (pers 1) 10 1 4

/-! ## Core Bug 1: `countFor` (`liveRows`) leaks hidden `:replaces` write to blind writer -/

namespace Bug1_LiveRows

def lid (p v : Nat) : ActId := .picked (.person p) 5 v
def mid (p v : Nat) (k : Nat := 0) : Id := ⟨lid p v, k⟩

/-- Owner 1 gives person 4 write-only (no see!) on part 5. -/
def giveW4 : Act :=
  { id := lid 1 20, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := mid 1 20, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some S5 }],
    standsOn := [S5] }

/-- Owner 1 sets limit = 2 on part 5 (owner 1 holds 1 counted item `giveW4`, so owner 1 can still write 1 row). -/
def lim2 : Act :=
  { id := lid 1 21, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := mid 1 21, kind := .limit, holder := .person 1,
                 payload := .body (.num 2), slot := some (0, 0) }],
    standsOn := [S5] }

/-- Person 4 (blind writer!) writes two rows R1a (cell (1,1)) and R1b (cell (1,2)) into part 5, reaching limit 2. -/
def p4Rows1 : Act :=
  { id := lid 4 30, sender := pers 4, place := .part 5, stamp := { base := 4 },
    starts := [{ id := mid 4 30 0, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 10)), slot := some (1, 1),
                 src := some (mid 1 20) },
               { id := mid 4 30 1, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 11)), slot := some (1, 2),
                 src := some (mid 1 20) }],
    standsOn := [mid 1 20] }

/-- Owner 1 (who sees part 5) replaces R1a in cell (1, 1) of part 5 with R2. -/
def p1Rep : Act :=
  { id := lid 1 31, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := mid 1 31, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 20)), slot := some (1, 1),
                 src := some S5, replaces := some (mid 4 30 0) }],
    standsOn := [S5] }

/-- Person 4 tries to write another row R3 into cell (2, 2) of part 5 (names nothing hidden!). -/
def p4Row2 : Act :=
  { id := lid 4 40, sender := pers 4, place := .part 5, stamp := { base := 4 },
    starts := [{ id := mid 4 40, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 30)), slot := some (2, 2),
                 src := some (mid 1 20) }],
    standsOn := [mid 1 20] }

def h1 : List Arrival := firstActs ++ [.lane 5 mkLane5, .lane 5 giveW4, .lane 5 lim2, .lane 5 p4Rows1]
def h2 : List Arrival := h1 ++ [.lane 5 p1Rep]

def w1 : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) h1
def w2 : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) h2
def b : BaseRecord := w1.base.2
def l1 : Line := (w1.lanes.line 5).getD ⟨{}, []⟩
def l2 : Line := (w2.lanes.line 5).getD ⟨{}, []⟩

-- Verify every step is taken, reads are IDENTICAL (independent of D6 rightsSeenBy!),
-- and ONLY the verdict differs: refused .limit in l1 vs taken in l2!
#guard l1.verdicts == [.taken, .taken, .taken, .taken]
#guard l2.verdicts == [.taken, .taken, .taken, .taken, .taken]
#guard w1.base.2 == w2.base.2
#guard l1.seenBy 4 == l2.seenBy 4
#guard l1.rightsSeenBy (.person 4) == l2.rightsSeenBy (.person 4)
#guard l1.hersToLearn Table.v5 (.part 5) == l2.hersToLearn Table.v5 (.part 5)
#guard l1.answer Table.v5 b p4Row2 == .judged (.refused .limit)
#guard l2.answer Table.v5 b p4Row2 == .judged .taken

theorem reached1 : ReachedWhole Table.v5 w1 :=
  ⟨[5], h1, by decide +kernel, rfl⟩

theorem reached2 : ReachedWhole Table.v5 w2 :=
  ⟨[5], h2, by decide +kernel, rfl⟩

theorem twoReached : twoReachedLinesOfOnePlace Table.v5 b l1 l2 :=
  Or.inr ⟨w1, w2, 5, reached1, reached2, rfl, by decide +kernel,
    by decide +kernel, by decide +kernel⟩

theorem next1 : nextActAt Table.v5 b l1 p4Row2 :=
  Or.inr ⟨⟨w1, 5, reached1, rfl, by decide +kernel⟩, by decide +kernel⟩

theorem next2 : nextActAt Table.v5 b l2 p4Row2 :=
  Or.inr ⟨⟨w2, 5, reached2, by decide +kernel, by decide +kernel⟩, by decide +kernel⟩

theorem nonInterference_false_by_liveRows : ¬ Machine.Laws.nonInterference := by
  intro H
  have hAns := (H b l1 l2 4 twoReached (by decide +kernel) (by decide +kernel)).2.2.2
    p4Row2 rfl next1 next2 (by decide +kernel)
  revert hAns
  decide +kernel

theorem nonInterferenceForNamesNotHidden_false_by_liveRows :
    ¬ Machine.Laws.nonInterferenceForNamesNotHidden := by
  intro H
  have hAns := (H b l1 l2 4 twoReached (by decide +kernel) (by decide +kernel)).2.2.2
    p4Row2 rfl next1 next2 (by decide +kernel) (by decide +kernel) (by decide +kernel)
  revert hAns
  decide +kernel

end Bug1_LiveRows


/-! ## Core Bug 2: `actRoot` head-of-`standsOn` lets a stored reaction hide a counted lend from person 4 -/

namespace Bug2_ActRootHijack

def lid (p v : Nat) : ActId := .picked (.person p) 5 v
def mid (p v : Nat) (k : Nat := 0) : Id := ⟨lid p v, k⟩

/-- Owner 1 gives person 4 write-only on part 5, and write+give on part 6. -/
def giveW4_p5 : Act :=
  { id := lid 1 20, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := mid 1 20, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some S5 }],
    standsOn := [S5] }

def giveWG4_p6 : Act :=
  { id := lid 1 21, sender := pers 1, place := .part 6, stamp := { base := 4 },
    starts := [{ id := mid 1 21, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨6, false, true, true⟩), src := some S5 }],
    standsOn := [S5] }

/-- Person 4 lends part 6 to reaction 3. -/
def lendP4ToRx : Act :=
  { id := lid 4 22, sender := pers 4, place := .part 6, stamp := { base := 4 },
    starts := [{ id := mid 4 22, kind := .lent, holder := .reaction 3,
                 payload := .body (.right ⟨6, false, true, false⟩), src := some (mid 1 21),
                 hangs := true }],
    standsOn := [mid 1 21] }

/-- Owner 1 lends part 5 (with give) to reaction 3, sets limit = 1 on part 5, writes trigger row on part 5. -/
def lendP1ToRx : Act :=
  { id := lid 1 23, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := mid 1 23, kind := .lent, holder := .reaction 3,
                 payload := .body (.right ⟨5, false, true, true⟩), src := some S5,
                 hangs := true }],
    standsOn := [S5] }

def lim1_p5 : Act :=
  { id := lid 1 24, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := mid 1 24, kind := .limit, holder := .person 1,
                 payload := .body (.num 1), slot := some (0, 0) }],
    standsOn := [S5] }

def trigRow : Act :=
  { id := lid 1 25, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := mid 1 25, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1)), slot := some (9, 9), src := some S5 }],
    standsOn := [S5] }

/-- Reaction 3 stands on `[lendP4ToRx, lendP1ToRx]` (person 4's part-6 lend FIRST!)
    and lends part 5 to person 9 from `lendP1ToRx`.
    The new lend hangs on `lendP1ToRx` (so person 4 is NOT a lender above it -> hidden!),
    yet `actRoot` takes `head?` = `lendP4ToRx` -> `root = .person 4`! -/
def rxHijackLend : Act :=
  let i : ActId := .caused (.reaction 3) (lid 1 25)
  { id := i, sender := { who := .reaction 3 }, place := .part 5, stamp := { base := 4 },
    cause := some ⟨lid 1 25, some (.part 5), 1⟩,
    starts := [{ id := ⟨i, 0⟩, kind := .lent, holder := .person 9,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some (mid 1 23),
                 hangs := true }],
    standsOn := [mid 4 22, mid 1 23] }

/-- Person 4 writes her VERY FIRST row into part 5 (limit = 1). -/
def p4FirstRow : Act :=
  { id := lid 4 40, sender := pers 4, place := .part 5, stamp := { base := 4 },
    starts := [{ id := mid 4 40, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 7)), slot := some (1, 1),
                 src := some (mid 1 20) }],
    standsOn := [mid 1 20] }

def h1 : List Arrival :=
  firstActs ++ [.lane 5 mkLane5, .lane 5 giveW4_p5, .lane 5 giveWG4_p6,
                .lane 5 lendP4ToRx, .lane 5 lendP1ToRx, .lane 5 trigRow, .lane 5 lim1_p5]
def h2 : List Arrival := h1 ++ [.lane 5 rxHijackLend]

def w1 : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) h1
def w2 : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) h2
def b : BaseRecord := w1.base.2
def l1 : Line := (w1.lanes.line 5).getD ⟨{}, []⟩
def l2 : Line := (w2.lanes.line 5).getD ⟨{}, []⟩

#guard l1.verdicts == List.replicate 7 .taken
#guard l2.verdicts == List.replicate 8 .taken
#guard l1.seenBy 4 == l2.seenBy 4
#guard l1.rightsSeenBy (.person 4) == l2.rightsSeenBy (.person 4)
#guard l1.hersToLearn Table.v5 (.part 5) == l2.hersToLearn Table.v5 (.part 5)
#guard l1.answer Table.v5 b p4FirstRow == .judged .taken
#guard l2.answer Table.v5 b p4FirstRow == .judged (.refused .limit)

theorem reached1 : ReachedWhole Table.v5 w1 :=
  ⟨[5], h1, by decide +kernel, rfl⟩

theorem reached2 : ReachedWhole Table.v5 w2 :=
  ⟨[5], h2, by decide +kernel, rfl⟩

theorem twoReached : twoReachedLinesOfOnePlace Table.v5 b l1 l2 :=
  Or.inr ⟨w1, w2, 5, reached1, reached2, rfl, by decide +kernel,
    by decide +kernel, by decide +kernel⟩

theorem next1 : nextActAt Table.v5 b l1 p4FirstRow :=
  Or.inr ⟨⟨w1, 5, reached1, rfl, by decide +kernel⟩, by decide +kernel⟩

theorem next2 : nextActAt Table.v5 b l2 p4FirstRow :=
  Or.inr ⟨⟨w2, 5, reached2, by decide +kernel, by decide +kernel⟩, by decide +kernel⟩

theorem nonInterference_false_by_actRoot : ¬ Machine.Laws.nonInterference := by
  intro H
  have hAns := (H b l1 l2 4 twoReached (by decide +kernel) (by decide +kernel)).2.2.2
    p4FirstRow rfl next1 next2 (by decide +kernel)
  revert hAns
  decide +kernel

theorem nonInterferenceForNamesNotHidden_false_by_actRoot :
    ¬ Machine.Laws.nonInterferenceForNamesNotHidden := by
  intro H
  have hAns := (H b l1 l2 4 twoReached (by decide +kernel) (by decide +kernel)).2.2.2
    p4FirstRow rfl next1 next2 (by decide +kernel) (by decide +kernel) (by decide +kernel)
  revert hAns
  decide +kernel

end Bug2_ActRootHijack


end Machine.Proofs.Ed4.U_NonInterference3

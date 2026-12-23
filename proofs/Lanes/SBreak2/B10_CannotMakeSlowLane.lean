import Lanes

/-!
# Break B10: No lane can EVER be made on the slow door (`.slow`)

`proposal/LANES-UNDER-LANES.md`:
- Decided bullet 6 (line 21):
  "Two speeds, chosen per lane as data, default streaming, changeable after the
  lane is made (7 Oct, 28 Nov)."
- Rule 10 (line 98): "`:depot` picks the door."

In `proofs/Lanes/Model.lean`:
- Every unmade lane in `Sys.init` (`LLine.empty L`) has `facts.depot = .fast`
  (line 396).
- `Sys.exec` drops any `.arrive` whose `j.door != (σ.lanes j.lane).facts.depot`
  (line 818).
- A making act must carry `TreeOp.make ps` (line 641), which cannot specify a
  `Door`, and `TreeOp.setDepot .slow` cannot be taken before making (`ownsNow`
  is `false` in an unmade lane).

Consequently, no lane's making act can arrive at `Door.slow`, and no lane can
ever be born with `facts.depot = .slow`.
-/

namespace Lanes.SBreak2.B10

open Machine Lanes

/-- Every arrival on `Door.slow` at an unmade lane in `Sys.init` is dropped. -/
theorem slow_arrival_on_unmade_lane_is_dropped (t : Table) (k : Nat) (j : Job)
    (hslow : j.door = .slow) :
    Sys.init.exec t (.arrive k j) = Sys.init := by
  simp [Sys.exec, Sys.init, LLine.empty, hslow]

private theorem applyOp_empty_made_imp_fast (L : LaneId) (r : LRecord)
    (h : ((LLine.empty L).applyOp r).made = true) :
    ((LLine.empty L).applyOp r).depot = .fast := by
  unfold LLine.applyOp LLine.empty at h ⊢
  cases hop : r.op <;> simp [hop] at h ⊢

/-- No step from `LLine.empty L` that makes the lane can leave `facts.depot = .slow`:
    every newly made lane is forced onto `Door.fast`. -/
theorem newly_made_lane_always_fast (t : Table) (L : LaneId) (r : LRecord)
    (hmade : ((LLine.empty L).step t r).facts.made = true) :
    ((LLine.empty L).step t r).facts.depot = .fast := by
  revert hmade
  unfold LLine.step
  dsimp only
  cases (LLine.empty L).answer t r with
  | sendAgain => intro _; rfl
  | core ans =>
    cases ans with
    | again _ | used => intro _; rfl
    | judged v =>
      dsimp only
      cases hv : (v == .taken)
      · intro _; rfl
      · simp only [↓reduceIte]
        exact applyOp_empty_made_imp_fast L r

private theorem answer_taken_imp_judgeL {t : Table} {ll : LLine} {r : LRecord}
    (h : ll.answer t r = .core (.judged .taken)) : ll.judgeL t r = .taken := by
  cases hj : ll.judgeL t r with
  | taken => rfl
  | refused w =>
    exfalso
    revert h
    unfold LLine.answer answerWith
    rw [hj]
    split
    · intro h; cases h
    · split
      · intro h; cases h
      · split
        · intro h; cases h
        · split
          · split <;> (intro h; cases h)
          · split <;> (try split) <;> (try split) <;> (intro h; cases h)

private theorem answer_ne_taken_of_judgeL_ne {t : Table} {ll : LLine} {r : LRecord}
    (hj : ll.judgeL t r ≠ .taken) :
    ll.answer t r ≠ .core (.judged .taken) :=
  fun h => hj (answer_taken_imp_judgeL h)

/-- Before a lane is made, `TreeOp.setDepot .slow` is always refused in `Table.v5`. -/
theorem cannot_set_slow_depot_before_making (L : LaneId) (r : LRecord)
    (hop : r.op = .setDepot .slow) :
    (LLine.empty L).answer Table.v5 r ≠ .core (.judged .taken) := by
  apply answer_ne_taken_of_judgeL_ne
  unfold LLine.judgeL
  cases (LLine.empty L).treeRefusal Table.v5 r with
  | some w => simp
  | none =>
    simp only [hop, TreeOp.isTreeAct, ↓reduceIte]
    unfold LLine.judgeTreeAct
    have howns : ownsNow (Table.v5.idsOf r.coreAct) (LLine.empty L).line.state.started = false := by
      unfold ownsNow stood LLine.empty
      simp [find]
    dsimp only
    rw [hop, howns]
    split
    · simp
    · split
      · simp
      · split <;> simp

end Lanes.SBreak2.B10

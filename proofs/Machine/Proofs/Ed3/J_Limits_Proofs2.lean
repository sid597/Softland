import Machine.Proofs.Ed3.J_Limits_Proofs

/-!
# Section J (limits, law 50): `aSettingAboveTheCapIsKept`, tier 2 (run 4)

Tier 1 (`J_Limits_Proofs.lean`) proved points 1, 2 and 4. Here: point 5, for
every cap `c` and every number `n`, by a reached lane whose base takes the cap
from the holder of a hand of the cap piece (law 22), so no voice compares a
content that holds `c`, and each step is evaluated with `c` and `n` free.

Not closed, so the statement itself is not in the file: point 3 (an act that
names no voice is judged alike with any numbers in its starts). It needs the
judge carried through an act whose starts differ only in their `.num`
payloads: `idsOf`, `liveWith`, `namesHers`, `Backed` (`placed`, `mustSign`,
`signed`, `onKeys`, `caused`, `startBacked`), `refuser` (`statesOf`,
`oncePerSlot`) and `levelAt` (`bySilence` and `timerOnShape` are false for an
act of limits with no ends); the contract holds no such congruence.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed3.J_Limits2
open Machine Machine.Contract Machine.Laws Machine.LawsPairs.J4

/-- A hand of the cap piece for person 1 (law 22), by T: her voice, then the
act. -/
def handA (v : Nat) (on : List Id) : Act :=
  { id := aid keyed v, sender := keyed, place := .policy,
    starts := [{ id := mid keyed v, kind := .hand, holder := .person 1,
                 payload := .body (.piece .cap) }], standsOn := on }
def vHand (v : Nat) : Act :=
  { id := aid keyed v, sender := keyed, place := .fixed,
    starts := [{ id := mid keyed v, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (handA 7 [])) (some 100), src := some 101,
                 hangs := true }],
    standsOn := [101] }
/-- The cap of `c`, written by the holder of the hand. -/
def capH (c : Nat) : Act := capK 8 c [mid keyed 7]

/-- Lane 5 is made and its part 5 takes a row; then the base takes the hand
and the cap. -/
def laneH : List Arrival := lane [mk (pers 1) 10 1, jRow 21 5 0]
def histH (c : Nat) : List Arrival :=
  laneH ++ [.base (vHand 6), .base (handA 7 [mid keyed 6]), .base (capH c)]

def lH : Line := lineOf Table.v5 laneH
def bH (c : Nat) : BaseRecord := (W Table.v5 (histH c)).base.2
def aH (n : Nat) : Act := lim 20 5 n (base := 2)

theorem lanes_histH (c : Nat) : (W Table.v5 (histH c)).lanes = (W Table.v5 laneH).lanes := by
  rfl

theorem pointsExist_histH (c : Nat) :
    Whole.pointsExist Table.v5 (Whole.begin jD [5]) (histH c) = true := by
  rfl

theorem line5 : (W Table.v5 laneH).lanes.line 5 = some lH := by decide +kernel

theorem reached_H (c : Nat) : ReachedLane Table.v5 (bH c) lH := by
  refine ⟨W Table.v5 (histH c), 5, ⟨jD, [5], histH c, ?_, pointsExist_histH c, rfl⟩, rfl, ?_⟩
  · decide +kernel
  · rw [lanes_histH]; exact line5

theorem bH_length (c : Nat) : (bH c).length = 3 := by rfl

theorem cap_H (c n : Nat) : (policyFor (bH c) lH.state (aH n)).cap = some c := by rfl

theorem point_H (n : Nat) : (judgingPoint Table.v5 lH.state (aH n)).base = 2 := by rfl

theorem answer_H (c n : Nat) : Line.answer Table.v5 (bH c) lH (aH n) = .judged .taken := by
  rfl

theorem row_H : ∃ r ∈ lH.state.started, r.kind = .row ∧ r.place = .part 5 := by
  decide +kernel

theorem owns_H (n : Nat) : ownsLive lH.state (aH n) := by
  have : (aH n).standsOn = [S] := rfl
  have hs : (aH n).sender.who = .person 1 := rfl
  unfold ownsLive
  rw [this, hs]
  decide +kernel

theorem aSettingAboveTheCapIsKept_point5 :
    ∀ (c n : Nat), c < n → ∃ (b : BaseRecord) (l : Line) (a : Act) (p : Nat),
    ReachedLane Table.v5 b l ∧ nextActAt Table.v5 b l a ∧
    (policyFor b l.state a).cap = some c ∧
    (∃ r ∈ l.state.started, r.kind = .row ∧ r.place = .part p) ∧
    ownsLive l.state a ∧ a.place = .part p ∧ a.ends = [] ∧
    a.starts.length = 1 ∧ (∀ st ∈ a.starts, st.kind = .limit) ∧
    a.starts.getLast?.map (·.payload) = some (.body (.num n)) ∧
    Line.answer Table.v5 b l a = .judged .taken := by
  intro c n _
  refine ⟨bH c, lH, aH n, 5, reached_H c, Or.inr ⟨reached_H c, ?_⟩, cap_H c n, row_H,
    owns_H n, rfl, rfl, rfl, ?_, rfl, answer_H c n⟩
  · rw [point_H, bH_length]; decide
  · intro st hst
    simp [aH, lim] at hst
    rw [hst]

end Machine.Proofs.Ed3.J_Limits2

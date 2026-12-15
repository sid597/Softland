import Machine.Proofs.Ed3.J_Limits_Proofs2
import Machine.LawsPairs.J_Limits

/-!
# Section J (limits, law 50): `aSettingAboveTheCapIsKept`, after neon (run 4)

After neon's break 15, point 5's witness lane has an owner state of two seats
that asks two (`2 ≤ os.seats.length ∧ 2 ≤ os.T`) and the act names no voice.
Here: the new point 5, for every cap `c` and number `n`, by neon's two-owner
history (`LawsPairs.JAfterNeon`: person 1 makes lane 5, her voice, owner 4
added, seats 2, T 2, her row on part 5) under tier 2's base, whose cap `c`
is written by the holder of a hand of the cap piece (law 22). The lane's
arrivals come before the base's, so the line is the same for every `c`; the
limit `lim 20 5 n (base := 2)` (tier 2's `aH n`, owner 1 alone) is answered
`.judged .taken` with `c` and `n` free.

Not closed, so the statement itself is not in the file: point 3 (an act that
names no voice is judged alike with any numbers in its starts), as tier 2
says (`J_Limits_Proofs2.lean`): the judge carried through an act whose starts
differ only in their `.num` payloads; the contract holds no such congruence.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed3.J_Limits3
open Machine Machine.Contract Machine.Laws Machine.LawsPairs.J4 Machine.Proofs.Ed3.J_Limits2
open Machine.LawsPairs.JAfterNeon (voteAddOwner4 addOwner4 rowP5)

/-- Lane 5 is made, person 4 is added as a second owner (seats 2, T 2) and
part 5 takes a row; then the base takes the hand and the cap. -/
def laneG : List Arrival := lane [mk (pers 1) 10 1, voteAddOwner4, addOwner4, rowP5]
def histG (c : Nat) : List Arrival :=
  laneG ++ [.base (vHand 6), .base (handA 7 [mid keyed 6]), .base (capH c)]

def lG : Line := lineOf Table.v5 laneG
def bG (c : Nat) : BaseRecord := (W Table.v5 (histG c)).base.2

theorem lanes_histG (c : Nat) : (W Table.v5 (histG c)).lanes = (W Table.v5 laneG).lanes := by
  rfl

theorem pointsExist_histG (c : Nat) :
    Whole.pointsExist Table.v5 (Whole.begin jD [5]) (histG c) = true := by
  rfl

theorem line5G : (W Table.v5 laneG).lanes.line 5 = some lG := by decide +kernel

theorem reached_G (c : Nat) : ReachedLane Table.v5 (bG c) lG := by
  refine ⟨W Table.v5 (histG c), 5, ⟨jD, [5], histG c, ?_, pointsExist_histG c, rfl⟩, rfl, ?_⟩
  · decide +kernel
  · rw [lanes_histG]; exact line5G

theorem bG_length (c : Nat) : (bG c).length = 3 := by rfl

theorem cap_G (c n : Nat) : (policyFor (bG c) lG.state (aH n)).cap = some c := by rfl

theorem point_G (n : Nat) : (judgingPoint Table.v5 lG.state (aH n)).base = 2 := by rfl

theorem answer_G (c n : Nat) : Line.answer Table.v5 (bG c) lG (aH n) = .judged .taken := by
  rfl

theorem row_G : ∃ r ∈ lG.state.started, r.kind = .row ∧ r.place = .part 5 := by
  decide +kernel

theorem twoOwners_G :
    ∃ i os, ownerState lG.state.started = some (i, os) ∧ 2 ≤ os.seats.length ∧ 2 ≤ os.T := by
  cases h : ownerState lG.state.started with
  | none => exact absurd h (by decide +kernel)
  | some x =>
    obtain ⟨i, os⟩ := x
    refine ⟨i, os, rfl, ?_⟩
    have e : (ownerState lG.state.started).map (fun x => (x.2.seats.length, x.2.T)) =
        some (2, 2) := by decide +kernel
    rw [h] at e
    simp only [Option.map_some, Option.some.injEq, Prod.mk.injEq] at e
    omega

theorem noVoice_G (n : Nat) :
    ∀ i ∈ (aH n).standsOn, ∀ it ∈ lG.state.started, it.id = i → it.kind ≠ .voice := by
  have : (aH n).standsOn = [S] := rfl
  rw [this]
  decide +kernel

theorem owns_G (n : Nat) : ownsLive lG.state (aH n) := by
  have : (aH n).standsOn = [S] := rfl
  have hs : (aH n).sender.who = .person 1 := rfl
  unfold ownsLive
  rw [this, hs]
  decide +kernel

/-- Point 5 as mended after neon: a lane of two owners that asks two. -/
theorem aSettingAboveTheCapIsKept_point5 :
    ∀ (c n : Nat), c < n → ∃ (b : BaseRecord) (l : Line) (a : Act) (p : Nat),
    ReachedLane Table.v5 b l ∧ nextActAt Table.v5 b l a ∧
    (policyFor b l.state a).cap = some c ∧
    (∃ r ∈ l.state.started, r.kind = .row ∧ r.place = .part p) ∧
    (∃ i os, ownerState l.state.started = some (i, os) ∧ 2 ≤ os.seats.length ∧ 2 ≤ os.T) ∧
    (∀ i ∈ a.standsOn, ∀ it ∈ l.state.started, it.id = i → it.kind ≠ .voice) ∧
    ownsLive l.state a ∧ a.place = .part p ∧ a.ends = [] ∧
    a.starts.length = 1 ∧ (∀ st ∈ a.starts, st.kind = .limit) ∧
    a.starts.getLast?.map (·.payload) = some (.body (.num n)) ∧
    Line.answer Table.v5 b l a = .judged .taken := by
  intro c n _
  refine ⟨bG c, lG, aH n, 5, reached_G c, Or.inr ⟨reached_G c, ?_⟩, cap_G c n, row_G,
    twoOwners_G, noVoice_G n, owns_G n, rfl, rfl, rfl, ?_, rfl, answer_G c n⟩
  · rw [point_G, bG_length]; decide
  · intro st hst
    simp [aH, lim] at hst
    rw [hst]

end Machine.Proofs.Ed3.J_Limits3

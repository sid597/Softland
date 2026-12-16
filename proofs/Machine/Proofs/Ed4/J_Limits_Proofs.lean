import Machine.Laws.J_Limits
import Machine.LawsPairs.J_Limits
import Machine.Contract
import Machine.Proofs.Ed4.Reached_Proofs

/-!
# Section J (limits, laws 49 to 51): proofs against the frozen core 28c5f962 (run 5, tier 1)

Copied from run 4's `Ed3/J_Limits_Proofs*.lean` and mended on edition 4.

Proved here: `anActOverTheCeilingIsRefused` (through the contract);
`aRaisedCeilingChangesNoVerdictUnderTheOld_false` (part 2 is false on the
frozen core: the breaker's history `hRaise`, K49 in the next-edition line
"mend J · law 49"); of `aSettingAboveTheCapIsKept` its points 1, 2, 4 and 5
(named theorems `…_point1`, …).

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed4.J_Limits
open Machine Machine.Contract Machine.Laws Machine.LawsPairs.J4

/-! ## The act as the gate reads it -/

theorem madeStarts_length (x : ActId) :
    ∀ (i : Nat) (l : List Start), (madeStarts x i l).length = l.length
  | _, [] => rfl
  | i, _ :: rest => by simp [madeStarts, madeStarts_length x (i + 1) rest]

theorem madeStarts_kind (x : ActId) : ∀ (i : Nat) (l : List Start),
    (madeStarts x i l).map (·.kind) = l.map (·.kind)
  | _, [] => rfl
  | i, _ :: rest => by simp [madeStarts, madeStarts_kind x (i + 1) rest]

theorem madeStarts_payload (x : ActId) : ∀ (i : Nat) (l : List Start),
    (madeStarts x i l).map (·.payload) = l.map (·.payload)
  | _, [] => rfl
  | i, _ :: rest => by simp [madeStarts, madeStarts_payload x (i + 1) rest]

theorem idsOf_starts_length (t : Table) (a : Act) :
    (t.idsOf a).starts.length = a.starts.length := by
  unfold Table.idsOf; split
  · exact madeStarts_length _ _ _
  · rfl

theorem idsOf_starts_kind (t : Table) (a : Act) :
    (t.idsOf a).starts.map (·.kind) = a.starts.map (·.kind) := by
  unfold Table.idsOf; split
  · exact madeStarts_kind _ _ _
  · rfl

theorem idsOf_starts_payload (t : Table) (a : Act) :
    (t.idsOf a).starts.map (·.payload) = a.starts.map (·.payload) := by
  unfold Table.idsOf; split
  · exact madeStarts_payload _ _ _
  · rfl

/-! ## Law 49 (through the contract: `judge_taken_refusal`, `refuser_none_iff`) -/

theorem anActOverTheCeilingIsRefused : Machine.Laws.anActOverTheCeilingIsRefused := by
  intro t base s a h hj
  have hr := judge_taken_refusal hj
  unfold refusal at hr
  have := refuser_none_iff.mp hr
  have h0 := this.1
  unfold codeObjects at h0
  simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not, Nat.not_lt] at h0
  have := h0.1.1.1.1
  rw [idsOf_starts_length, idsOf_ends, idsOf_standsOn] at this
  omega

/-! ### Law 49, the raised ceiling: part 2 is false on the frozen core

From the reached line after `h0` (owner 1 alone makes lane 5), the two acts of
`hRaise`: a limit of 0 standing 16 times on her seat (17 things) and a row (2
things). Under 16 the limit is refused in the code's name and the row is
taken; under 20 the limit is taken and the row is refused for the limit. The
two folds differ in their records of verdicts. The line is reached (a
`Deploy.ok` deploy), so this is no fault at a state no lane reaches. -/

def l0' : Line := lineOf Table.v5 (lane h0)
def b0' : BaseRecord := (W Table.v5 (lane h0)).base.2

theorem raise_verdicts_16 :
    ([bigLim, jRow 21 5 0].foldl (Line.step Table.v5 b0') l0').verdicts =
      l0'.verdicts ++ [.refused .code, T] := by decide +kernel

theorem raise_verdicts_20 :
    ([bigLim, jRow 21 5 0].foldl (Line.step (withCeiling Table.v5 20) b0') l0').verdicts =
      l0'.verdicts ++ [T, .refused .limit] := by decide +kernel

theorem aRaisedCeilingChangesNoVerdictUnderTheOld_false :
    ¬ Machine.Laws.aRaisedCeilingChangesNoVerdictUnderTheOld := by
  intro h
  have := h.2 Table.v5 20 b0' l0' [bigLim, jRow 21 5 0] (by decide)
  have h2 := congrArg Line.verdicts this
  rw [raise_verdicts_16, raise_verdicts_20] at h2
  have := List.append_cancel_left h2
  simp [T] at this

/-! ## Law 50: points 1, 2 and 4 -/

theorem aSettingAboveTheCapIsKept_point1 :
    (Table.v5.entry .limit).startedBy = .oneOwner ∧ (Table.v5.entry .limit).level = .is 1 :=
  ⟨rfl, rfl⟩

theorem pol_cap_eq (P P' : Policy) (h : { P with cap := none } = { P' with cap := none }) :
    P' = { P with cap := P'.cap } := by
  cases P; cases P'
  simp only [Policy.mk.injEq, true_and] at h ⊢
  exact ⟨h.1.symm, h.2.1.symm, h.2.2.1.symm, h.2.2.2.1.symm, h.2.2.2.2.1.symm,
    h.2.2.2.2.2.1.symm, h.2.2.2.2.2.2.symm⟩

theorem draftPairs_congr (pol pol' : Policy) (h : pol.makers = pol'.makers) (s : State) (a : Act) :
    draftPairs pol s a = draftPairs pol' s a := by
  unfold draftPairs; rw [h]

theorem refuser_cap {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat} {c : Code}
    (hl : level < 2) (x : Option Nat) :
    refuser a v o pol level c = refuser a v o { pol with cap := x } level c := by
  have h2 : decide (2 ≤ level) = false := by simp; omega
  have h3 : decide (3 ≤ level) = false := by simp; omega
  have hm : mayMake { pol with cap := x } a = mayMake pol a := rfl
  simp only [refuser, h2, h3, Bool.false_and, hm]

/-- Through the contract's parts of the judge (`judge_eq`, `refusedLive`,
`backedOk`, `refusal`): the base's cap is read only by the limit refuser, which
reaches levels 2 and 3. -/
theorem judge_cap_congr (t : Table) (b b' : BaseRecord) (s : State) (a : Act)
    (hlev : levelAt t s (nowOf t s a) (t.idsOf a) < 2)
    (hq : polOf t b' s a = { polOf t b s a with cap := (polOf t b' s a).cap })
    (hs : siOf t b s a = siOf t b' s a) :
    judge t b s a = judge t b' s a := by
  have hmk : (polOf t b' s a).makers = (polOf t b s a).makers := by rw [hq]
  have hr : rootsOf t b s a = rootsOf t b' s a := by
    unfold rootsOf; rw [draftPairs_congr _ _ hmk.symm]
  have ho : outsideOf t b s a = outsideOf t b' s a := by unfold outsideOf; rw [hr]
  rw [judge_eq, judge_eq]
  have h1 : refusedLive t b s a = refusedLive t b' s a := by
    unfold refusedLive; rw [ho]
  have h2 : backedOk t b s a = backedOk t b' s a := by
    unfold backedOk; rw [hs, hr, ho]
  have h3 : refusal t b s a = refusal t b' s a := by
    unfold refusal
    rw [hq]
    exact refuser_cap hlev _
  rw [h1, h2, h3]

theorem foldl_max_le : ∀ (ns : List Nat) (k b : Nat), k ≤ b → (∀ n ∈ ns, n ≤ b) →
    ns.foldl max k ≤ b
  | [], _, _, hk, _ => hk
  | m :: ns, k, b, hk, h => by
    rw [List.foldl_cons]
    exact foldl_max_le ns _ b (Nat.max_le.2 ⟨hk, h m (List.mem_cons_self ..)⟩)
      (fun n hn => h n (List.mem_cons_of_mem _ hn))

theorem limit_level {s : State} {a : Act} (hk : ∀ st ∈ a.starts, st.kind = .limit)
    (he : a.ends = []) :
    levelAt Table.v5 s (nowOf Table.v5 s a) (Table.v5.idsOf a) < 2 := by
  unfold levelAt
  split
  · omega
  · have : (Table.v5.idsOf a).level Table.v5 s.started ≤ 1 := by
      unfold Act.level maxOf
      rw [idsOf_ends, he]
      refine foldl_max_le _ 0 1 (by omega) (fun n hn => ?_)
      simp only [List.map_nil, List.append_nil, List.mem_map] at hn
      obtain ⟨st, hst, rfl⟩ := hn
      have hk' : st.kind = .limit := by
        have : st.kind ∈ (Table.v5.idsOf a).starts.map (·.kind) := List.mem_map_of_mem hst
        rw [idsOf_starts_kind] at this
        obtain ⟨st', hst', hst''⟩ := List.mem_map.1 this
        rw [← hst'']; exact hk st' hst'
      rw [hk']
      exact Nat.le_refl _
    omega

theorem judgingPoint_v5_v3 (s : State) (a : Act) :
    judgingPoint Table.v5 s a = judgingPoint .v3 s a := by
  unfold judgingPoint
  rfl

theorem polOf_eq (b : BaseRecord) (s : State) (a : Act) :
    polOf Table.v5 b s a = (policyFor b s a).atDeploy s := by
  unfold polOf nowOf policyFor
  rw [judgingPoint_idsOf, judgingPoint_v5_v3]

/-- Point 2: the verdict on an act that only sets limits does not read the
cap. -/
theorem aSettingAboveTheCapIsKept_point2 :
    ∀ (b b' : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    (∀ st ∈ a.starts, st.kind = .limit) → a.ends = [] →
    { policyFor b l.state a with cap := none } = { policyFor b' l.state a with cap := none } →
    judge Table.v5 b l.state a = judge Table.v5 b' l.state a := by
  intro b b' l a _ hk he hpol
  have hq := pol_cap_eq _ _ hpol
  have hq' : polOf Table.v5 b' l.state a =
      { polOf Table.v5 b l.state a with cap := (polOf Table.v5 b' l.state a).cap } := by
    rw [polOf_eq, polOf_eq, hq]
    rfl
  refine judge_cap_congr _ _ _ _ _ (limit_level hk he) hq' ?_
  unfold siOf
  simp only [show Table.v5.signInAtJudging = true from rfl, ite_true]
  have e : ∀ x : BaseRecord, (x.at (nowOf Table.v5 l.state a).base) = policyFor x l.state a := by
    intro x
    unfold nowOf policyFor
    rw [judgingPoint_idsOf, judgingPoint_v5_v3]
  rw [e, e]
  rw [hq]

/-! ### Point 4: kept -/

def newItems (a : Act) (now : Stamp) (root : Party) : List Item :=
  a.starts.map (fun st =>
      { st with place := a.place, stamp := now, root := root,
                giver := if isPermission st.kind then some a.sender.who else none,
                givenFrom := if isPermission st.kind && !st.hangs then st.src else none,
                lentFrom := if isPermission st.kind && st.hangs then st.src else none })

theorem take_started' (s : State) (a : Act) (now : Stamp) (root : Party) :
    (s.take a now root).started = s.started ++ newItems a now root := take_started s a now root

theorem mem_newItems {a : Act} {now : Stamp} {root : Party} {it : Item} :
    it ∈ newItems a now root → ∃ st ∈ a.starts, it.kind = st.kind ∧ it.place = a.place := by
  intro h
  unfold newItems at h
  obtain ⟨st, hst, rfl⟩ := List.mem_map.1 h
  exact ⟨st, hst, rfl, rfl⟩

theorem limitOf_take_same (s : State) (a : Act) (now : Stamp) (root : Party) (pl : Place)
    (hno : a.place = pl → ∀ st ∈ a.starts, st.kind ≠ .limit) :
    (s.take a now root).limitOf pl = s.limitOf pl := by
  unfold State.limitOf
  rw [take_started']
  simp only [List.filter_append, List.getLast?_append]
  have : (List.filter (fun it : Item => it.kind == .limit && it.place == pl)
      (newItems a now root)) = [] := by
    rw [List.filter_eq_nil_iff]
    intro it hit
    obtain ⟨st, hst, hk, hp⟩ := mem_newItems hit
    simp only [Bool.and_eq_true, beq_iff_eq, not_and]
    intro h1 h2
    exact hno (hp.symm.trans h2) st hst (hk.symm.trans h1)
  rw [this]
  simp

theorem limitOf_take_set (s : State) (a : Act) (now : Stamp) (root : Party) (n : Nat)
    (hk : ∀ st ∈ a.starts, st.kind = .limit)
    (hn : a.starts.getLast?.map (·.payload) = some (.body (.num n))) :
    (s.take a now root).limitOf a.place = some n := by
  unfold State.limitOf
  rw [take_started']
  simp only [List.filter_append, List.getLast?_append]
  have hall : (List.filter (fun it : Item => it.kind == .limit && it.place == a.place)
      (newItems a now root)) = newItems a now root := by
    rw [List.filter_eq_self]
    intro it hit
    obtain ⟨st, hst, hk', hp⟩ := mem_newItems hit
    simp [hk', hp, hk st hst]
  rw [hall]
  obtain ⟨st, hst, hp⟩ : ∃ st, a.starts.getLast? = some st ∧ st.payload = .body (.num n) := by
    cases hl : a.starts.getLast? with
    | none => rw [hl] at hn; simp at hn
    | some st => rw [hl] at hn; simp at hn; exact ⟨st, rfl, hn⟩
  unfold newItems
  rw [List.getLast?_map, hst]
  simp [numOf, hp]

theorem limitOf_line_step (t : Table) (base : BaseRecord) (l : Line) (a : Act) (pl : Place)
    (hno : a.place = pl → ∀ st ∈ a.starts, st.kind ≠ .limit) :
    (l.step t base a).state.limitOf pl = l.state.limitOf pl := by
  rcases Line.step_state t base l a with h | ⟨_, h⟩
  · rw [h]
  · rw [h]
    refine limitOf_take_same _ _ _ _ _ (fun hp st hst hk => ?_)
    rw [idsOf_place] at hp
    have : st.kind ∈ (t.idsOf a).starts.map (·.kind) := List.mem_map_of_mem hst
    rw [idsOf_starts_kind] at this
    obtain ⟨st', hst', he⟩ := List.mem_map.1 this
    exact hno hp st' hst' (he.trans hk)

theorem limitOf_run (t : Table) (base : BaseRecord) (pl : Place) :
    ∀ (h : List Act) (l : Line),
      (∀ a' ∈ h, a'.place = pl → ∀ st ∈ a'.starts, st.kind ≠ .limit) →
      ((h.foldl (Line.step t base) l).state.limitOf pl = l.state.limitOf pl)
  | [], l, _ => rfl
  | a :: h, l, hh => by
    rw [List.foldl_cons,
      limitOf_run t base pl h _ (fun a' ha' => hh a' (List.mem_cons_of_mem _ ha'))]
    exact limitOf_line_step t base l a pl (hh a (List.mem_cons_self ..))

theorem aSettingAboveTheCapIsKept_point4 :
    ∀ (b : BaseRecord) (l : Line) (a : Act) (n : Nat) (h : List Act), ReachedLane Table.v5 b l →
    (∀ st ∈ a.starts, st.kind = .limit) →
    a.starts.getLast?.map (·.payload) = some (.body (.num n)) →
    Line.answer Table.v5 b l a = .judged .taken →
    (∀ a' ∈ h, a'.place = a.place → ∀ st ∈ a'.starts, st.kind ≠ .limit) →
    ((a :: h).foldl (Line.step Table.v5 b) l).state.limitOf a.place = some n := by
  intro b l a n h _ hk hn hans hh
  rw [List.foldl_cons, limitOf_run _ _ _ h _ hh]
  have hs : (Line.step Table.v5 b l a).state = l.state.take (Table.v5.idsOf a)
      (judgingPoint Table.v5 l.state a)
      (actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents) := by
    unfold Line.step
    rw [hans]
    simp
  rw [hs]
  have := limitOf_take_set l.state (Table.v5.idsOf a) (judgingPoint Table.v5 l.state a)
    (actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents) n ?_ ?_
  · rw [idsOf_place] at this; exact this
  · intro st hst
    have : st.kind ∈ (Table.v5.idsOf a).starts.map (·.kind) := List.mem_map_of_mem hst
    rw [idsOf_starts_kind] at this
    obtain ⟨st', hst', he⟩ := List.mem_map.1 this
    exact he.symm.trans (hk st' hst')
  · rw [← List.getLast?_map] at hn ⊢
    rw [idsOf_starts_payload]; exact hn

/-! ## Point 5, not closed (listed in the report)

The fixture and its c-free facts are kept in
`proofs/.lake/scratch/J_Limits5/with-point5-fixture.lean` (the base's first
acts, then lane 5's four acts, then the base's hand, voice and cap `c`; all
taken by `#eval` for `c = 3`). With `c` free, every fact that reads the base's
record (`bG_length`, `cap_G`, `answer_G`) dies by evaluation (`rfl`,
`maxHeartbeats` 2000000: change 6). It needs the judge carried through an act
whose starts differ only in `.num` payloads, which point 3 needs too. -/

/-
  (the fixture, left out of the build)

/-! ## Point 5, after neon: a lane of two owners that asks two

Neon's two-owner history (`LawsPairs.JAfterNeon`: person 1 makes lane 5, her
voice, owner 4 added, seats 2, T 2, her row on part 5) under a base whose cap
`c` is written by the holder of a hand of the cap piece (law 22). The lane's
arrivals come before the base's, so the line is the same for every `c`. -/

/-! Edition 4 (D1, D2): the machine is the empty one, the base's first acts
are `Reached.lean`'s `firstActs`, and a lane's acts pick their ids at lane 5.
The base's seat is `seat1`, its owner state `state1`. -/

open Machine.ReachedExamples (firstActs mk5 seat1 state1)

def iL (v : Nat) : ActId := .picked (.person 1) 5 v
def pe : Sender := Machine.LawsPairs.J4.pers 1
def mkL : Act := mk5 pe 10 1 4
def seatL : Id := ⟨iL 10, 1⟩
def osL : Id := ⟨iL 10, 2⟩
def addOwner4L : Act :=
  let i : ActId := iL 61
  { id := i, sender := pe, place := .fixed, stamp := { base := 4 },
    starts := [{ id := ⟨i, 0⟩, kind := .ownership, holder := .person 4, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨seatL, 1, 1⟩, ⟨⟨i, 0⟩, 4, 1⟩], T := 2 }),
                 slot := some (0, 0), replaces := some osL }],
    standsOn := [osL, ⟨iL 60, 0⟩] }
def voteL : Act :=
  let i : ActId := iL 60
  { id := i, sender := pe, place := .fixed, stamp := { base := 4 },
    starts := [{ id := ⟨i, 0⟩, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (Table.v5.idsOf addOwner4L)) (some osL),
                 src := some seatL, hangs := true }],
    standsOn := [seatL] }
def rowL : Act :=
  let i : ActId := iL 63
  { id := i, sender := pe, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1) none), slot := some (1, 1), src := some seatL }],
    standsOn := [seatL] }

/-- A hand of the cap piece for person 1 (law 22), by T: her voice (on the
base's seat), then the act. -/
def handA (v : Nat) (on : List Id) : Act :=
  { id := aid keyed v, sender := keyed, place := .policy,
    starts := [{ id := mid keyed v, kind := .hand, holder := .person 1,
                 payload := .body (.piece .cap) }], standsOn := on }
def vHand (v : Nat) : Act :=
  { id := aid keyed v, sender := keyed, place := .fixed,
    starts := [{ id := mid keyed v, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (handA 7 [])) (some state1), src := some seat1,
                 hangs := true }],
    standsOn := [seat1] }
/-- The cap of `c`, written by the holder of the hand. -/
def capH (c : Nat) : Act := capK 8 c [mid keyed 7]

/-- Owner 1's limit of `n` on part 5, at the base's point 6 (after the cap),
standing on her seat in lane 5. -/
def aH (n : Nat) : Act :=
  { id := iL 20, sender := pe, place := .part 5, stamp := { base := 6 },
    starts := [{ id := ⟨iL 20, 0⟩, kind := .limit, holder := .person 1,
                 payload := .body (.num n), slot := some (0, 0) }],
    standsOn := [seatL] }

def laneG : List Arrival := [.lane 5 mkL, .lane 5 voteL, .lane 5 addOwner4L, .lane 5 rowL]
def baseG (c : Nat) : List Arrival :=
  [.base (vHand 6), .base (handA 7 [mid keyed 6]), .base (capH c)]
def histG (c : Nat) : List Arrival := firstActs ++ laneG ++ baseG c

/-- The machine after the base's first acts and the lane's four acts: the
same for every cap `c`, as the base's three acts come after. -/
def wP : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) (firstActs ++ laneG)
def wG (c : Nat) : Whole := Whole.run Table.v5 wP (baseG c)
def lG : Line := (wP.lanes.line 5).getD ⟨{}, []⟩
def bG (c : Nat) : BaseRecord := (wG c).base.2

theorem lanes_run_base (t : Table) : ∀ (xs : List Arrival) (w : Whole),
    (∀ x ∈ xs, ∃ a, x = Arrival.base a) → (Whole.run t w xs).lanes = w.lanes
  | [], _, _ => rfl
  | x :: xs, w, h => by
    obtain ⟨a, rfl⟩ := h x (List.mem_cons_self ..)
    unfold Whole.run
    rw [List.foldl_cons]
    exact (lanes_run_base t xs _ (fun y hy => h y (List.mem_cons_of_mem _ hy))).trans rfl

theorem pointsExist_base (t : Table) : ∀ (xs : List Arrival) (w : Whole),
    (∀ x ∈ xs, ∃ a, x = Arrival.base a) → Whole.pointsExist t w xs = true
  | [], _, _ => rfl
  | x :: xs, w, h => by
    obtain ⟨a, rfl⟩ := h x (List.mem_cons_self ..)
    simp only [Whole.pointsExist, Bool.true_and]
    exact pointsExist_base t xs _ (fun y hy => h y (List.mem_cons_of_mem _ hy))

theorem pointsExist_append (t : Table) : ∀ (xs ys : List Arrival) (w : Whole),
    Whole.pointsExist t w (xs ++ ys) =
      (Whole.pointsExist t w xs && Whole.pointsExist t (Whole.run t w xs) ys)
  | [], ys, w => by simp [Whole.pointsExist, Whole.run]
  | x :: xs, ys, w => by
    simp only [List.cons_append, Whole.pointsExist, Bool.and_assoc]
    rw [pointsExist_append t xs ys (w.step t x)]
    rfl

theorem baseG_base (c : Nat) : ∀ x ∈ baseG c, ∃ a, x = Arrival.base a := by
  intro x hx
  simp only [baseG, List.mem_cons, List.not_mem_nil, or_false] at hx
  rcases hx with rfl | rfl | rfl <;> exact ⟨_, rfl⟩

theorem lanes_wG (c : Nat) : (wG c).lanes = wP.lanes :=
  lanes_run_base _ _ _ (baseG_base c)

theorem pointsExist_P : Whole.pointsExist Table.v5 (Whole.empty Table.v5 [5]) (firstActs ++ laneG)
    = true := by decide +kernel

theorem pointsExist_histG (c : Nat) :
    Whole.pointsExist Table.v5 (Whole.empty Table.v5 [5]) (histG c) = true := by
  unfold histG
  rw [pointsExist_append, pointsExist_P, pointsExist_base _ _ _ (baseG_base c)]
  rfl

theorem line5G : wP.lanes.line 5 = some lG := by decide +kernel

theorem reached_G (c : Nat) : ReachedLane Table.v5 (bG c) lG := by
  refine ⟨wG c, 5, ⟨[5], histG c, pointsExist_histG c, ?_⟩, rfl, ?_⟩
  · unfold wG wP histG Whole.run
    rw [List.foldl_append]
  · rw [lanes_wG]; exact line5G

set_option maxHeartbeats 2000000 in
theorem bG_length (c : Nat) : (bG c).length = 7 := by rfl

set_option maxHeartbeats 2000000 in
theorem cap_G (c n : Nat) : (policyFor (bG c) lG.state (aH n)).cap = some c := by rfl

theorem point_G (n : Nat) : (judgingPoint Table.v5 lG.state (aH n)).base = 6 := by rfl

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

-/

end Machine.Proofs.Ed4.J_Limits

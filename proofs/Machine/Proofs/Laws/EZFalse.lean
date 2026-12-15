import Machine.Proofs.Laws.EZBasic
import Machine.LawsPairs

/-!
# A history against `bytesAndAVaultEntryAreErasedByTheirPersonOrByT`

The statement is claimed for every state. In a state that no history from a
well-made state reaches, a hold on bytes can sit on the fixed path under the
id of an owner's seat, and then a removal by silence of that seat erases it.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Laws
open Machine Machine.Proofs Machine.Pairs

namespace HoldOnTheFixedPath

/-- The owner state: seats 201 (person 1) and 202 (person 2), T = 2, timer 0. -/
def os : OwnerState := ⟨[⟨201, 1, 1⟩, ⟨202, 2, 1⟩], 2, some 0, false⟩

/-- The state after the removal of seat 201. -/
def os' : OwnerState := ⟨[⟨202, 2, 1⟩], 1, some 0, false⟩

/-- Person 2's removal by silence of seat 201, standing on the owner state 200
and her voice 210. -/
def act : Act :=
  { id := own (me 2) 220, sender := me 2, place := .fixed,
    starts := [{ id := 220, kind := .ownerState, holder := .system,
                 payload := .body (.owners os'), slot := some (0, 0), replaces := some 200 }],
    ends := [201], standsOn := [200, 210] }

/-- A hold of person 3's bytes on the fixed path, under the id 201. -/
def hold : Item :=
  { id := 201, kind := .hold, holder := .person 3, payload := .body .none, place := .fixed }

def state : State :=
  { started := [
      hold,
      { id := 202, kind := .ownership, holder := .person 2, payload := .body .none,
        place := .fixed },
      { id := 200, kind := .ownerState, holder := .system, payload := .body (.owners os),
        slot := some (0, 0), place := .fixed },
      { id := 199, kind := .lane, holder := .system, payload := .body .none, place := .fixed },
      { id := 205, kind := .challenge, holder := .person 2, payload := .body (.person 1),
        place := .fixed },
      { id := 210, kind := .voice, holder := .person 2, payload := .names (contentOf act) (some 200),
        src := some 202, place := .fixed }] }

end HoldOnTheFixedPath

open HoldOnTheFixedPath in
/-- Laws 47, 48, 52: **false as stated.** Person 2 takes person 3's hold on
bytes away by a removal by silence that her own voice alone backs: the hold
sits on the fixed path under the id of the seat that falls silent. -/
theorem bytesAndAVaultEntryAreErasedByTheirPersonOrByT_false :
    ¬ Machine.Laws.bytesAndAVaultEntryAreErasedByTheirPersonOrByT := by
  intro h
  have := h b0 state act 201 hold (by decide +kernel) (by decide) (by decide +kernel) (.inl rfl)
  rcases this with h1 | ⟨x, o, ho, hw⟩
  · simp [hold, act, me] at h1
  · have e : ownerState state.started = some (200, os) := by decide +kernel
    rw [e] at ho
    cases ho
    revert hw
    decide +kernel

/-- Not a statement of `Laws.lean`: the same, for a hold or a vault entry that
does not sit on the fixed path, which is where every taken act puts one. It
says that the history above is all there is to the break. -/
theorem bytesAndAVaultEntryAreErasedOffTheFixedPath :
    ∀ (base : BaseRecord) (s : State) (a : Act) (e : Id) (it : Item),
      judge Table.v3 base s a = .taken → e ∈ a.ends → find s.started e = some it →
      (it.kind = .hold ∨ it.kind = .vault) → it.place ≠ .fixed →
      it.holder = a.sender.who ∨
        ∃ x os, ownerState s.started = some (x, os) ∧
          os.family.wins (votersOf a s.started) = true := by
  intro base s a e it hj he hf hk hpl
  obtain ⟨hpd, -, -, -, -, hbe⟩ := backed_all (judge_taken hj).2.1
  have hb := hbe e he
  unfold endBacked at hb
  rw [hf] at hb
  simp only at hb
  have hen : (Table.v3.entry it.kind).endedBy = [.holder, .winning] := by
    rcases hk with hk | hk <;> rw [hk] <;> rfl
  rw [hen] at hb
  simp only [List.any_cons, List.any_nil, Bool.or_false, Bool.or_eq_true, beq_iff_eq] at hb
  rcases hb with hb | hb
  · exact .inl hb
  · right
    obtain ⟨it', hf', hit⟩ := (placed_parts hpd).2 e he
    rw [hf] at hf'
    cases hf'
    have hap : a.place = it.place := by
      rcases hit with hit | hit
      · rcases hk with hk | hk <;> rw [hk] at hit <;> cases hit
      · exact hit.symm
    exact tBacked_wins hb (startsState_none_of_place v3_mem hpd (by rw [hap]; exact hpl))

namespace HerRowInAPartSheCannotSee

open Machine.LawsPairs

/-- A gives D (person 4) write on part 5, without see; D writes a row into
cell (1, 1). -/
def h₂ : List Act := [giveW, rowIn 501 (me 4) 5 320 1]

/-- The same, and then A writes a row into the same cell. A's row is hidden
from D: it is not counted to her, in a part she may not see. -/
def h₁ : List Act := h₂ ++ [rowIn 502 (me 1) 5 101 1]

/-- D writes a row into cell (1, 2), standing on her right and on her own
first row. -/
def act : Act := { rowIn 503 (me 4) 5 320 2 with standsOn := [320, 501] }

end HerRowInAPartSheCannotSee

open HerRowInAPartSheCannotSee in
/-- Laws 7, 13, 35, 36, 39, 40, 43, 45, 46: **false of the core as it stands.**
The two lines are alike for D, her act names nothing hidden from her, and it is
judged at the same point in both; yet it is taken after `h₂` and refused in
`Live` after `h₁`. It stands on her own row, which is in a slot: a slot item
stands while it is the latest of its cell, and A's hidden row in that cell
ends that. So D learns, by her verdict, that someone wrote into a cell of a
part she may not see. -/
theorem nonInterference_false : ¬ Machine.Laws.nonInterference := by
  intro h
  have := (h b0 lane3 h₁ h₂ 4 (by decide +kernel) (by decide +kernel)).2.2.2 act rfl rfl
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
  revert this
  decide +kernel

end Machine.Proofs.Laws

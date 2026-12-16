import Machine.Laws.E_Permissions
import Machine.Proofs.Ed4.E_Permissions_Proofs

/-!
# E_Permissions, tier 2 (run 5, stage 3, step 4), on `Frozen: 28c5f962`

Three statements proved false on the frozen core, each on one history that the
machine reaches from the empty machine (`firstActs`, then lane 5): owner 1 makes
lane 5 (`mkL`), gives everyone see and the right to give on part 5 from her
ownership (`gAll`, id `All`), and gives person 6 see from that give (`g16`, id
`G16`, its giver person 1). All three are D6 (`Item.heldBy`), settled on
`R5/next-edition.md` ("mend E (pilot) · law 28", two lines; "mend after the read ·
laws 25, 35"). Each holds at a state a lane reaches.
-/

namespace Machine.Proofs.Ed4.E_Permissions2

open Machine Machine.Laws Machine.ReachedExamples

def lid (v : Nat) : ActId := .picked (.person 1) 5 v
def pid (v : Nat) : ActId := .picked (.person 4) 5 v
def S : Id := ⟨lid 10, 1⟩
def All : Id := ⟨lid 30, 0⟩
def G16 : Id := ⟨lid 32, 0⟩

def mkL : Act := mk5 (pers 1) 10 1 4

/-- Owner 1 gives everyone see and the right to give on part 5. -/
def gAll : Act :=
  { id := lid 30, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := All, kind := .given, holder := .everyone,
                 payload := .body (.right ⟨5, true, false, true⟩), src := some S }],
    standsOn := [S] }

/-- Owner 1 gives person 6 see, from what everyone holds. -/
def g16 : Act :=
  { id := lid 32, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := G16, kind := .given, holder := .person 6,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some All }],
    standsOn := [All] }

/-- Person 4, who owns nothing and is not `G16`'s giver, ends it, naming `All`. -/
def end4 : Act :=
  { id := pid 33, sender := pers 4, place := .part 5, stamp := { base := 4 },
    ends := [G16], standsOn := [All] }

def hist : List Arrival := [mkL, gAll, g16].map (.lane 5)
def b : BaseRecord := (wE Table.v5 hist).base.2
def l : Line := laneE Table.v5 hist

theorem reached : ReachedLane Table.v5 b l :=
  ⟨wE Table.v5 hist, 5, ⟨[5], firstActs ++ hist, by decide +kernel, rfl⟩, rfl, by decide +kernel⟩

theorem next : nextActAt Table.v5 b l end4 :=
  Or.inr ⟨reached, by decide +kernel⟩

theorem taken : judge Table.v5 b l.state end4 = .taken := by decide +kernel

theorem G16_item : ∀ x ∈ l.state.started, x.id = G16 →
    x.holder = .person 6 ∧ x.giver = some (.person 1) ∧ x.kind = .given := by
  have h : l.state.started.all (fun x => x.id != G16 ||
      (x.holder == .person 6 && x.giver == some (.person 1) && x.kind == .given)) = true := by
    decide +kernel
  intro x hx hid
  have := List.all_eq_true.1 h x hx
  simp [hid] at this
  exact ⟨this.1.1, this.1.2, this.2⟩

theorem find_mem' {L : List Item} {e : Id} {it : Item} (h : find L e = some it) :
    it ∈ L ∧ it.id = e :=
  ⟨E_Permissions.find_mem h, E_Permissions.find_id h⟩

/-- Law 28, D6. `aPermissionIsEndedByOneOfFour` is false of the frozen core:
`endBacked`'s `.giverById` (and `namesSee`) take "the giver" as whoever holds the
source (`x.heldBy`), so person 4, holding `All` as one of everyone, ends the give
owner 1 made from it to person 6: taken at a reached lane. She is not its holder,
not its giver (`it.giver = some (.person 1)`), holds nothing it hangs on, and owns
nothing. Cause: D6, `next-edition.md` "mend E (pilot) · law 28" (first line).
Reached by one person and her agents: no (a second person ends). At a state a lane
reaches: yes. -/
theorem aPermissionIsEndedByOneOfFour_false : ¬ Machine.Laws.aPermissionIsEndedByOneOfFour := by
  intro h
  have h1 : (find l.state.started G16).isSome = true := by decide +kernel
  obtain ⟨it, hit⟩ := Option.isSome_iff_exists.1 h1
  obtain ⟨hm, hid⟩ := find_mem' hit
  obtain ⟨hh, hg, hk⟩ := G16_item it hm hid
  have hAll : (find l.state.started All).all (fun x => x.holder != .person 4) = true := by
    decide +kernel
  have hOwn : l.state.started.all
      (fun o => !(o.kind == .ownership && o.holder == .person 4)) = true := by decide +kernel
  have := (h b l end4 G16 it next taken hit (by rw [hk]; rfl)).1 (by simp [end4])
  rcases this with h | ⟨-, h, -⟩ | ⟨j, -, hj, -, x, hx, hxh⟩ | ⟨o, ho, hok, hoh, -, -⟩
  · rw [hh] at h; simp [end4, pers] at h
  · rw [hg] at h; simp [end4, pers] at h
  · have : j = All := by simpa [end4] using hj
    subst this
    rw [hx] at hAll
    simp [hxh, end4, pers] at hAll
  · have := List.all_eq_true.1 hOwn o ho
    simp [hok, hoh, end4, pers] at this

/-- Law 28, D6. `aPermissionIsSeenByTheSameFour` is false of the frozen core:
`Line.rightsSeenBy`'s giver branch reads `x.heldBy who`, so person 7, who holds
nothing of her own and is none of the four, sees `G16`. Cause: D6, `next-edition.md`
"mend E (pilot) · law 28" (second line). Reached by one person and her agents: no.
At a state a lane reaches: yes. -/
theorem aPermissionIsSeenByTheSameFour_false :
    ¬ Machine.Laws.aPermissionIsSeenByTheSameFour := by
  intro h
  have hex : ∃ x ∈ l.rightsSeenBy (.person 7), x.id = G16 := by decide +kernel
  obtain ⟨it, hm, hid⟩ := hex
  obtain ⟨hst, -, hd⟩ := (h b l (.person 7) it (Or.inr reached)).1 hm
  obtain ⟨hh, hg, -⟩ := G16_item it hst hid
  have hanc : ancestors l.state.started true (l.state.started.length + 1) G16 = [] := by
    decide +kernel
  have hOwn : l.state.started.all (fun o => o.holder != .person 7) = true := by decide +kernel
  rcases hd with hheld | ⟨-, hg', -⟩ | ⟨j, hj, -⟩ | ⟨o, ho, -, hoh, -⟩
  · simp [Item.heldBy, hh] at hheld
  · rw [hg] at hg'; simp at hg'
  · rw [hid, hanc] at hj; simp at hj
  · have := List.all_eq_true.1 hOwn o ho
    simp [hoh] at this

/-- Laws 25, 35, D6. `whoMaySee` is false of the frozen core: `maySee` reads
`it.holder == .everyone` for any party, while the statement asks `it.heldBy who`,
which reaches persons only; person 4's agent 9 may see part 5 by the give to
everyone and holds no item. Cause: D6, `next-edition.md` "mend after the read ·
laws 25, 35". Reached by one person and her agents: yes (owner 1's own agent would
do as well). At a state a lane reaches: yes. -/
theorem whoMaySee_false : ¬ Machine.Laws.whoMaySee := by
  intro h
  have hr : Reached Table.v5 l.state := ⟨b, l, Or.inr reached, rfl⟩
  have hm : maySee l.state (.agent ⟨4, 9⟩) (.part 5) = true := by decide +kernel
  obtain ⟨it, hit, hh, -⟩ := (h l.state (.agent ⟨4, 9⟩) (.part 5) hr).1 hm
  have hno : l.state.started.all (fun it => !it.heldBy (.agent ⟨4, 9⟩)) = true := by
    decide +kernel
  have := List.all_eq_true.1 hno it hit
  simp [hh] at this

/-! ## `aNarrowingKeepsTheIdAndCapsWhatWasLent`, false on the frozen core (D7)

Owner 1 gives person 4 write on one exact act (`gExact`, id `I`); that act
(`useAndNarrow`) writes a row from `I` and, in the same act, narrows `I` (its holder
may: a narrowing is started by `.mayEnd`). The write uses the one-act cover, and
`State.take` ends what an act used (D7, `usedBy`), so `I` is ended by the act that
narrows it, though the act does not name it in its ends. -/

def I : Id := ⟨lid 40, 0⟩

def nSt : Start :=
  { id := ⟨pid 41, 1⟩, kind := .narrowing, holder := .person 4,
    payload := .body (.right ⟨.part 5, false, true, false⟩), src := some I }

/-- Person 4 writes a row from `I` and narrows `I`, in one act. -/
def useAndNarrow : Act :=
  { id := pid 41, sender := pers 4, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨pid 41, 0⟩, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 1)), slot := some (0, 0), src := some I }, nSt],
    standsOn := [I] }

def dX : Digest := (contentOf (Table.v5.idsOf useAndNarrow)).digest

/-- Owner 1 gives person 4 write on the one exact act `useAndNarrow`. -/
def gExact : Act :=
  { id := lid 40, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := I, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨.exact 5 dX, false, true, false⟩), src := some S }],
    standsOn := [S] }

def histN : List Arrival := [mkL, gExact].map (.lane 5)
def bN : BaseRecord := (wE Table.v5 histN).base.2
def lN : Line := laneE Table.v5 histN

theorem reachedN : ReachedLane Table.v5 bN lN :=
  ⟨wE Table.v5 histN, 5, ⟨[5], firstActs ++ histN, by decide +kernel, rfl⟩, rfl, by decide +kernel⟩

theorem nextN : nextActAt Table.v5 bN lN useAndNarrow :=
  Or.inr ⟨reachedN, by decide +kernel⟩

theorem takenN : judge Table.v5 bN lN.state useAndNarrow = .taken := by decide +kernel

/-- Laws 25, 26 with 29, D7. `aNarrowingKeepsTheIdAndCapsWhatWasLent` is false of the
frozen core: an act that narrows a one-act cover and also writes from it, at the act
the cover names, uses it up, and the step ends it (`usedBy`); the statement's first
clause ("leaves `i` not ended") does not set a use apart from an end, as
`aPermissionIsEndedByOneOfFour`'s second half does. The core is right (a use is not
law 26's ending, laws 26, 29); the statement is at fault. Cause: D7, new on
`next-edition.md`. At a state a lane reaches: yes. -/
theorem aNarrowingKeepsTheIdAndCapsWhatWasLent_false :
    ¬ Machine.Laws.aNarrowingKeepsTheIdAndCapsWhatWasLent := by
  intro h
  have h1 : (find lN.state.started I).isSome = true := by decide +kernel
  obtain ⟨y, hy⟩ := Option.isSome_iff_exists.1 h1
  have hk : (find lN.state.started I).all (fun y => y.kind == .given) = true := by decide +kernel
  rw [hy] at hk
  simp only [Option.all_some, beq_iff_eq] at hk
  have hne : I ∉ lN.state.ended := by decide +kernel
  have hin : I ∈ (Machine.step Table.v5 bN lN.state useAndNarrow).1.ended := by decide +kernel
  have := h bN lN useAndNarrow nSt I y ⟨.part 5, false, true, false⟩ nextN takenN
    (by simp [useAndNarrow]) rfl rfl rfl hne (by simp [useAndNarrow]) hy (Or.inl hk)
    (by decide +kernel)
  exact this.1 hin

end Machine.Proofs.Ed4.E_Permissions2

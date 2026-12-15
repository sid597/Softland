import Machine.Laws.I_Beside
import Machine.LawsPairs.Fixtures
import Machine.Pairs
import Machine.LawsPairs.Fixtures
import Machine.Proofs.Chains

/-!
# I. Beside the lines (`Machine/Laws/I_Beside.lean`; laws 46 to 48)

Proofs of the statements of section I against the frozen core.
`aHoldIsMadeOnlyByUploading` is false on the core and is proved false.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.IBeside
open Machine Machine.Proofs Machine.Laws

/-- A hold of `Table.v3` that is started by a taken act is started with the row
that names its bytes. -/
theorem hold_upload {base : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v3 base s a = .taken) {st : Start} (hst : st ∈ a.starts)
    (hk : st.kind = .hold) :
    ∃ row ∈ a.starts, row.kind = .row ∧ st.src = some row.id ∧
      ∃ v d b, row.payload = .body (.row v (some d) b) := by
  have hb := (backed_parts (judge_taken hj).2.1).2.1 st hst
  have e1 : codeStarter Table.v3 st.kind (Table.v3.entry st.kind).startedBy = .upload := by
    rw [hk]; rfl
  simp only [startBacked, e1, Bool.and_eq_true] at hb
  obtain ⟨-, h2⟩ := hb.2
  obtain ⟨r, hr, h3⟩ := (Option.any_eq_true _ _).1 h2
  obtain ⟨x, hx, h4⟩ := List.any_eq_true.1 h3
  simp only [Bool.and_eq_true, beq_iff_eq] at h4
  obtain ⟨⟨h5, h6⟩, h7⟩ := h4
  refine ⟨x, hx, h5, by rw [hr, h6], ?_⟩
  revert h7
  cases hp : x.payload with
  | names _ _ => simp
  | body b =>
    cases b with
    | row v d bb =>
      cases d with
      | some d => intro _; exact ⟨v, d, bb, rfl⟩
      | none => simp
    | _ => simp

/-! ## Law 46: what sits beside the line -/

/-- Every bytes entry sits under a live hold that names a row with a digest. -/
def BytesOk (s : State) (bs : Bytes) : Prop :=
  ∀ b ∈ bs, ∃ it, find s.started b.1 = some it ∧ it.kind = .hold ∧ b.1 ∉ s.ended ∧
    ∃ r row, it.src = some r ∧ find s.started r = some row ∧
      row.kind = .row ∧ row.place = it.place ∧
      ∃ v d bo, row.payload = .body (.row v (some d) bo)

theorem find_new {a : Act} {started : List Item} {now : Stamp} {root : Party}
    (hfresh : ∀ st ∈ a.starts, (started.map (·.id)).contains st.id = false)
    (hd : (a.starts.map (·.id)).Nodup) {st : Start} (hst : st ∈ a.starts) :
    ∃ it, find (started ++ newItems a now root) st.id = some it ∧ it.kind = st.kind ∧
      it.src = st.src ∧ it.payload = st.payload ∧ it.place = a.place := by
  have hnd : ((newItems a now root).map (·.id)).Nodup := by rw [newItems_ids]; exact hd
  obtain ⟨it, hmem, hid, hk, hs, hp, hpl⟩ : ∃ it ∈ newItems a now root, it.id = st.id ∧
      it.kind = st.kind ∧ it.src = st.src ∧ it.payload = st.payload ∧ it.place = a.place := by
    unfold newItems
    exact ⟨_, List.mem_map.2 ⟨st, hst, rfl⟩, rfl, rfl, rfl, rfl, rfl⟩
  have h1 := find_of_mem hnd hmem
  rw [hid] at h1
  have hn : find started st.id = none := by
    cases hf : find started st.id with
    | none => rfl
    | some _ =>
      have := find_isSome_iff.1 (by rw [hf]; rfl : (find started st.id).isSome = true)
      have h3 := hfresh st hst
      rw [List.contains_iff_mem.2 this] at h3
      cases h3
  refine ⟨it, ?_, hk, hs, hp, hpl⟩
  unfold find at *
  simp only [List.find?_append, hn]
  exact h1

theorem bytesOk_step {ι : Type} (base : BaseRecord) (fold : ι → Judged → ι) (w : World ι)
    (x : Act × List Nat) (h : BytesOk w.line.state w.bytes) :
    BytesOk (World.step Table.v3 base fold w x).line.state
      (World.step Table.v3 base fold w x).bytes := by
  by_cases ht : w.line.answer Table.v3 base x.1 = .judged .taken
  · have hj := answer_taken ht
    have hst : (w.line.step Table.v3 base x.1).state =
        w.line.state.take x.1 (judgingPoint Table.v3 w.line.state x.1)
          (actRoot x.1 w.line.state.started
            (base.at (judgingPoint Table.v3 w.line.state x.1).base).agents) := by
      rw [lineStep_state]; simp [ht, step_taken hj]
    obtain ⟨hlive, -, -⟩ := judge_taken hj
    simp only [liveWith, Bool.and_eq_true] at hlive
    have hfresh : ∀ st ∈ x.1.starts, (w.line.state.started.map (·.id)).contains st.id = false := by
      intro st hs
      have := List.all_eq_true.1 hlive.1.1.1.1 st hs
      simpa using this
    have hd : (x.1.starts.map (·.id)).Nodup := distinct_iff.1 hlive.1.1.1.2
    intro b hb
    simp only [World.step, hst, take_started, take_ended, ht, beq_self_eq_true, ite_true,
      List.mem_filter, List.mem_append] at hb ⊢
    have h2 := hb.2
    simp only [Bool.not_eq_true'] at h2
    have hnot : b.1 ∉ w.line.state.ended ++ x.1.ends := fun hm => by
      have := List.contains_iff_mem.2 hm
      rw [h2] at this; cases this
    rcases hb.1 with hb1 | hb1
    · obtain ⟨it, h1, h2, h3, r, row, h4, h5, h6, h7, h8⟩ := h b hb1
      exact ⟨it, find_append h1, h2, fun hm => hnot (List.mem_append.2 hm), r, row, h4, find_append h5, h6, h7, h8⟩
    · simp only [List.mem_map, List.mem_filter, beq_iff_eq] at hb1
      obtain ⟨st, ⟨hs, hk⟩, rfl⟩ := hb1
      obtain ⟨row, hrow, hrk, hsrc, hdig⟩ := hold_upload hj hs hk
      obtain ⟨it, hit, hk1, hs1, -, hpl1⟩ := find_new (now := judgingPoint Table.v3 w.line.state x.1)
        (root := actRoot x.1 w.line.state.started
            (base.at (judgingPoint Table.v3 w.line.state x.1).base).agents) hfresh hd hs
      obtain ⟨ro, hro, hk2, -, hp2, hpl2⟩ := find_new (now := judgingPoint Table.v3 w.line.state x.1)
        (root := actRoot x.1 w.line.state.started
            (base.at (judgingPoint Table.v3 w.line.state x.1).base).agents) hfresh hd hrow
      refine ⟨it, hit, by rw [hk1, hk], fun hm => hnot (List.mem_append.2 hm), row.id, ro, by rw [hs1, hsrc], hro,
        by rw [hk2, hrk], by rw [hpl1, hpl2], ?_⟩
      rw [hp2]; exact hdig
  · have hst : (w.line.step Table.v3 base x.1).state = w.line.state := by
      rw [lineStep_state]; simp [ht]
    intro b hb
    simp only [World.step, hst, ht, beq_iff_eq, ite_false, List.append_nil, List.mem_filter] at hb ⊢
    exact h b hb.1

theorem bytesOk_run {ι : Type} (base : BaseRecord) (fold : ι → Judged → ι) :
    ∀ (hs : List (Act × List Nat)) (w : World ι), BytesOk w.line.state w.bytes →
      BytesOk (World.run Table.v3 base fold w hs).line.state
        (World.run Table.v3 base fold w hs).bytes
  | [], w, h => h
  | x :: hs, w, h => bytesOk_run base fold hs _ (bytesOk_step base fold w x h)

/-- Law 46. -/
theorem readingBytesNeedsSee : Machine.Laws.readingBytesNeedsSee := by
  intro ι base fold l i h who hold b w
  refine ⟨fun hr => ?_, ?_⟩
  rotate_left
  · intro it hf hsee hbm
    unfold World.read
    rw [hf]
    simp only [hsee, ite_true]
    obtain ⟨c, hc⟩ : ∃ c, w.bytes.find? (fun b => b.1 == hold) = some c := by
      cases hc : w.bytes.find? (fun b => b.1 == hold) with
      | some c => exact ⟨c, rfl⟩
      | none =>
        have := List.find?_eq_none.1 hc (hold, b) hbm
        simp at this
    exact ⟨c.2, by rw [hc]; rfl⟩
  have hok : BytesOk w.line.state w.bytes := bytesOk_run base fold h ⟨l, [], i⟩ (fun b hb => by cases hb)
  unfold World.read at hr
  cases hf : find w.line.state.started hold with
  | none => rw [hf] at hr; cases hr
  | some it =>
    rw [hf] at hr
    simp only at hr
    split at hr
    · rename_i hsee
      obtain ⟨c, hc⟩ := Option.map_eq_some_iff.1 hr
      have hcm := List.mem_of_find?_eq_some hc.1
      have hcid := List.find?_some hc.1
      simp only [beq_iff_eq] at hcid
      have hbm : (hold, b) ∈ w.bytes := by
        have : c = (hold, b) := by
          obtain ⟨c1, c2⟩ := c
          simp only at hcid hc
          subst hcid; rw [← hc.2]
        rw [← this]; exact hcm
      obtain ⟨it', h1, h2, h3, r, row, h4, h5, h6, h7, h8⟩ := hok (hold, b) hbm
      have hit : it' = it := by
        rw [hf] at h1; exact (Option.some.inj h1).symm
      subst hit
      exact ⟨hbm, it', rfl, h2, h3, r, row, h4, h5, h6, h7, h8, by rw [h7]; exact hsee⟩
    · cases hr


/-- Law 46. -/
theorem bytesAreKeptOnlyForATakenUpload : Machine.Laws.bytesAreKeptOnlyForATakenUpload := by
  intro ι t base fold w x
  refine ⟨?_, ?_⟩
  · intro hans st hst hk hnot
    simp only [World.step, List.mem_filter, List.mem_append]
    refine ⟨.inr ?_, ?_⟩
    · simp only [hans, beq_self_eq_true, ite_true, List.mem_map, List.mem_filter, beq_iff_eq]
      exact ⟨st, ⟨hst, hk⟩, rfl⟩
    · simp only [World.step] at hnot
      simpa using hnot
  intro b hb
  simp only [World.step, List.mem_filter, List.mem_append] at hb
  refine ⟨?_, ?_⟩
  · have h2 := hb.2
    simp only [World.step, Bool.not_eq_true'] at h2 ⊢
    intro hm
    have := List.contains_iff_mem.2 hm
    rw [h2] at this; cases this
  · rcases hb.1 with h | h
    · exact .inl h
    · right
      split at h
      · rename_i hans
        have hans : w.line.answer t base x.1 = .judged .taken := by simpa using hans
        simp only [List.mem_map, List.mem_filter, beq_iff_eq] at h
        obtain ⟨st, ⟨hst, hk⟩, rfl⟩ := h
        refine ⟨hans, rfl, st, hst, hk, rfl, ?_⟩
        rintro rfl
        exact hold_upload (answer_taken hans) hst hk
      · cases h

/-- Law 47. -/
theorem erasingOneHoldRemovesNoOther : Machine.Laws.erasingOneHoldRemovesNoOther := by
  intro ι t base fold w x
  constructor
  · intro b hb hn hx
    simp only [World.step, List.mem_filter, List.mem_append]
    refine ⟨.inl hb, ?_⟩
    rcases lineStep_cases t base w.line x.1 with h | ⟨ht, -, h⟩
    · rw [h]; simpa using hn
    · rw [h, take_ended]; simp [hn, hx ht]
  · intro ht e he b hb
    simp only [World.step, List.mem_filter, List.mem_append] at hb
    have h2 := hb.2
    have hst : (w.line.step t base x.1).state =
        w.line.state.take x.1 (judgingPoint t w.line.state x.1)
          (actRoot x.1 w.line.state.started
            (base.at (judgingPoint t w.line.state x.1).base).agents) := by
      rw [lineStep_state]; simp [ht, step_taken (answer_taken ht)]
    rw [hst, take_ended] at h2
    intro hbe
    rw [hbe] at h2
    simp [he] at h2


/-! ## Laws 46, 47: false on the frozen core

An agent that stands on two lends from two persons: owner A lends to agent 9 from
her ownership (lend 304), the first lend stood on (302) has person 4 at its top. -/

namespace FalseCore
open Machine.Pairs
-- candidate 1: owner A (person 1) lends to agent 9 from her ownership
def hist1 : List Act := [g1, g2, lend 304 (me 1) 101 (.agent 9) full]
-- candidate 2: A gives to person 2, who lends to agent 9
def hist2 : List Act := [g1, g2, give 303 (me 1) 101 (.person 2) full, lend 304 (me 2) 303 (.agent 9) full]

def rowC : Start :=
  { id := 410, kind := .row, holder := .agent 9,
    payload := .body (.row (.value 1) (some 77)), slot := some (1, 1), src := some 302 }
def holdC (p : Nat) : Start :=
  { id := 411, kind := .hold, holder := .person p, payload := .body .none, src := some 410 }
def agentUp2 (p : Nat) : Act :=
  { id := own (agent 9) 410, sender := agent 9, place := .part 5,
    starts := [rowC, holdC p], standsOn := [304, 302] }


theorem aHoldIsMadeOnlyByUploading_false : ¬ Machine.Laws.aHoldIsMadeOnlyByUploading := by
  intro h
  have h1 := h b0 (stateOf hist1) (agentUp2 1) (by decide +kernel) (by decide +kernel)
    (holdC 1) (by simp [agentUp2]) (by rfl)
  obtain ⟨row, hrow, -, hsrc, -, -, -, hroot⟩ := h1
  obtain ⟨r, hr, hrh⟩ := hroot (by rfl)
  have hmem : row = rowC ∨ row = holdC 1 := by simpa [agentUp2] using hrow
  rcases hmem with rfl | rfl
  · have h302 : r = 302 := by
      have : rowC.src = some 302 := rfl
      rw [this] at hr
      exact (Option.some.inj hr).symm
    subst h302
    exact absurd hrh (by decide +kernel)
  · exact absurd hsrc (by decide +kernel)


end FalseCore

/-- Laws 46, 47: **false on the frozen core** (an agent on two lends from two
persons; the hold's holder is not the root of the lend the row is written under). -/
theorem aHoldIsMadeOnlyByUploading_false : ¬ Machine.Laws.aHoldIsMadeOnlyByUploading :=
  FalseCore.aHoldIsMadeOnlyByUploading_false

#print axioms readingBytesNeedsSee
#print axioms bytesAreKeptOnlyForATakenUpload
#print axioms erasingOneHoldRemovesNoOther
#print axioms aHoldIsMadeOnlyByUploading_false

end Machine.Proofs.IBeside

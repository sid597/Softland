import Machine.Laws.I_Beside
import Machine.Proofs.Basic
import Machine.Proofs.Chains
import Machine.Reached
import Machine.Proofs.Ed4.Reached_Proofs

namespace Machine.Proofs.Ed4.I_Beside
open Machine Machine.Proofs Machine.Laws

/-- A hold that a taken act of `Table.v5` starts, as the gate reads it, is started with the
row that names its bytes (`starterOk`'s `.upload`: `holdRow`). -/
theorem hold_upload {base : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v5 base s a = .taken) {st : Start} (hst : st ∈ (Table.v5.idsOf a).starts)
    (hk : st.kind = .hold) :
    ∃ row ∈ (Table.v5.idsOf a).starts, row.kind = .row ∧ st.src = some row.id ∧
      ∃ v d, row.payload = .body (.row v (some d)) := by
  have hb := Contract.Backed_starts (judge_taken hj).2.1 st hst
  have ho := Contract.startBacked_starterOk hb
  have e1 : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .upload := by
    rw [hk]; rfl
  simp only [Contract.starterOk, e1, Bool.and_eq_true] at ho
  have h2 := ho.1
  obtain ⟨x, hx⟩ := Option.isSome_iff_exists.1 h2
  unfold holdRow at hx
  obtain ⟨r, hr, hf⟩ := Option.bind_eq_some_iff.1 hx
  have hmem := List.mem_of_find?_eq_some hf
  have hsome := List.find?_some hf
  simp only [Bool.and_eq_true, beq_iff_eq] at hsome
  obtain ⟨⟨h5, h6⟩, h7⟩ := hsome
  refine ⟨x, hmem, h5, by rw [hr, h6], ?_⟩
  revert h7
  cases hp : x.payload with
  | names _ _ => simp
  | body b =>
    cases b with
    | row v d =>
      cases d with
      | some d => intro _; exact ⟨v, d, rfl⟩
      | none => simp
    | _ => simp


/-! ## Law 46: what sits beside the line -/

/-- Every bytes entry sits under a live hold that names a row with a digest. -/
def BytesOk (s : State) (bs : Bytes) : Prop :=
  ∀ b ∈ bs, ∃ it, find s.started b.1 = some it ∧ it.kind = .hold ∧ b.1 ∉ s.ended ∧
    ∃ r row, it.src = some r ∧ find s.started r = some row ∧
      row.kind = .row ∧ row.place = it.place ∧
      ∃ v d, row.payload = .body (.row v (some d))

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
    BytesOk (World.step Table.v5 base fold w x).line.state
      (World.step Table.v5 base fold w x).bytes := by
  by_cases ht : w.line.answer Table.v5 base x.1 = .judged .taken
  · have hj := answer_taken ht
    have hst : (w.line.step Table.v5 base x.1).state =
        w.line.state.take (Table.v5.idsOf x.1) (judgingPoint Table.v5 w.line.state x.1)
          (actRoot x.1 w.line.state.started
            (base.at (judgingPoint Table.v5 w.line.state x.1).base).agents) := by
      rw [lineStep_state]; simp [ht, step_taken hj]
    have hlive := Contract.judge_taken_live hj
    have hfresh : ∀ st ∈ (Table.v5.idsOf x.1).starts,
        (w.line.state.started.map (·.id)).contains st.id = false :=
      Contract.liveWith_starts_new hlive
    have hd : ((Table.v5.idsOf x.1).starts.map (·.id)).Nodup :=
      distinct_iff.1 (Contract.liveWith_distinct hlive)
    intro b hb
    simp only [World.step, hst, take_started, take_ended, ht, beq_self_eq_true, ite_true,
      List.mem_filter, List.mem_append] at hb ⊢
    have h2 := hb.2
    simp only [Bool.not_eq_true'] at h2
    have hnot : b.1 ∉ w.line.state.ended ++ (Table.v5.idsOf x.1).ends ++
        usedBy w.line.state (Table.v5.idsOf x.1) := fun hm => by
      have := List.contains_iff_mem.2 hm
      rw [h2] at this; cases this
    rcases hb.1 with hb1 | hb1
    · obtain ⟨it, h1, h2, h3, r, row, h4, h5, h6, h7, h8⟩ := h b hb1
      exact ⟨it, find_append h1, h2, fun hm => hnot (by simp only [List.mem_append]; exact hm), r, row, h4,
        find_append h5, h6, h7, h8⟩
    · simp only [List.mem_map, List.mem_filter, beq_iff_eq] at hb1
      obtain ⟨st, ⟨hs, hk⟩, rfl⟩ := hb1
      obtain ⟨row, hrow, hrk, hsrc, hdig⟩ := hold_upload hj hs hk
      obtain ⟨it, hit, hk1, hs1, -, hpl1⟩ := find_new
        (now := judgingPoint Table.v5 w.line.state x.1)
        (root := actRoot x.1 w.line.state.started
            (base.at (judgingPoint Table.v5 w.line.state x.1).base).agents) hfresh hd hs
      obtain ⟨ro, hro, hk2, -, hp2, hpl2⟩ := find_new
        (now := judgingPoint Table.v5 w.line.state x.1)
        (root := actRoot x.1 w.line.state.started
            (base.at (judgingPoint Table.v5 w.line.state x.1).base).agents) hfresh hd hrow
      refine ⟨it, hit, by rw [hk1, hk], fun hm => hnot (by simp only [List.mem_append]; exact hm), row.id, ro,
        by rw [hs1, hsrc], hro, by rw [hk2, hrk], by rw [hpl1, hpl2], ?_⟩
      rw [hp2]; exact hdig
  · have hst : (w.line.step Table.v5 base x.1).state = w.line.state := by
      rw [lineStep_state]; simp [ht]
    intro b hb
    simp only [World.step, hst, ht, beq_iff_eq, ite_false, List.append_nil,
      List.mem_filter] at hb ⊢
    exact h b hb.1

theorem bytesOk_run {ι : Type} (base : BaseRecord) (fold : ι → Judged → ι) :
    ∀ (hs : List (Act × List Nat)) (w : World ι), BytesOk w.line.state w.bytes →
      BytesOk (World.run Table.v5 base fold w hs).line.state
        (World.run Table.v5 base fold w hs).bytes
  | [], w, h => h
  | x :: hs, w, h => bytesOk_run base fold hs _ (bytesOk_step base fold w x h)


/-! ## Every table: the bytes sit under holds -/

/-- Every bytes entry sits under the id of a hold. -/
def BytesHold (s : State) (bs : Bytes) : Prop :=
  ∀ b ∈ bs, ∃ it, find s.started b.1 = some it ∧ it.kind = .hold

theorem bytesHold_step {ι : Type} (t : Table) (base : BaseRecord) (fold : ι → Judged → ι)
    (w : World ι) (x : Act × List Nat) (h : BytesHold w.line.state w.bytes) :
    BytesHold (World.step t base fold w x).line.state (World.step t base fold w x).bytes := by
  by_cases ht : w.line.answer t base x.1 = .judged .taken
  · have hj := answer_taken ht
    have hst : (w.line.step t base x.1).state =
        w.line.state.take (t.idsOf x.1) (judgingPoint t w.line.state x.1)
          (actRoot x.1 w.line.state.started
            (base.at (judgingPoint t w.line.state x.1).base).agents) := by
      rw [lineStep_state]; simp [ht, step_taken hj]
    have hlive := Contract.judge_taken_live hj
    have hfresh : ∀ st ∈ (t.idsOf x.1).starts,
        (w.line.state.started.map (·.id)).contains st.id = false :=
      Contract.liveWith_starts_new hlive
    have hd : ((t.idsOf x.1).starts.map (·.id)).Nodup :=
      distinct_iff.1 (Contract.liveWith_distinct hlive)
    intro b hb
    simp only [World.step, hst, take_started, ht, beq_self_eq_true, ite_true,
      List.mem_filter, List.mem_append] at hb ⊢
    rcases hb.1 with hb1 | hb1
    · obtain ⟨it, h1, h2⟩ := h b hb1
      exact ⟨it, find_append h1, h2⟩
    · simp only [List.mem_map, List.mem_filter, beq_iff_eq] at hb1
      obtain ⟨st, ⟨hs, hk⟩, rfl⟩ := hb1
      obtain ⟨it, hit, hk1, -⟩ := find_new
        (now := judgingPoint t w.line.state x.1)
        (root := actRoot x.1 w.line.state.started
            (base.at (judgingPoint t w.line.state x.1).base).agents) hfresh hd hs
      exact ⟨it, hit, by rw [hk1, hk]⟩
  · have hst : (w.line.step t base x.1).state = w.line.state := by
      rw [lineStep_state]; simp [ht]
    intro b hb
    simp only [World.step, hst, ht, beq_iff_eq, ite_false, List.append_nil,
      List.mem_filter] at hb ⊢
    exact h b hb.1

theorem bytesHold_run {ι : Type} (t : Table) (base : BaseRecord) (fold : ι → Judged → ι) :
    ∀ (hs : List (Act × List Nat)) (w : World ι), BytesHold w.line.state w.bytes →
      BytesHold (World.run t base fold w hs).line.state (World.run t base fold w hs).bytes
  | [], w, h => h
  | x :: hs, w, h => bytesHold_run t base fold hs _ (bytesHold_step t base fold w x h)

theorem rightOn_kind {x : Item} {pl : Place} (h : (rightOn x pl).isSome = true) :
    x.kind = .ownership ∨ x.kind = .given ∨ x.kind = .lent := by
  unfold rightOn at h
  split at h
  · rename_i p
    by_cases h1 : x.kind = .ownership
    · exact .inl h1
    · by_cases h2 : x.kind = .given
      · exact .inr (.inl h2)
      · by_cases h3 : x.kind = .lent
        · exact .inr (.inr h3)
        · simp [h1, h2, h3] at h
  · simp at h

theorem rightNow_kind {s : List Item} {x : Item} {pl : Place} {r : Right}
    (h : rightNow s x pl = some r) :
    x.kind = .ownership ∨ x.kind = .given ∨ x.kind = .lent := by
  unfold rightNow at h
  obtain ⟨rr, hrr, -⟩ := Option.map_eq_some_iff.1 h
  exact rightOn_kind (by rw [hrr]; rfl)

theorem foldl_dedupe_mem (i : Id) : ∀ (l acc : List Id),
    i ∈ l.foldl (fun acc i => if acc.contains i then acc else acc ++ [i]) acc → i ∈ acc ∨ i ∈ l
  | [], acc, h => .inl h
  | j :: rest, acc, h => by
    simp only [List.foldl] at h
    rcases foldl_dedupe_mem i rest _ h with h1 | h1
    · cases hc : acc.contains j
      · simp only [hc, Bool.false_eq_true, ite_false, List.mem_append, List.mem_singleton] at h1
        rcases h1 with h1 | h1
        · exact .inl h1
        · rw [h1]; exact .inr (List.mem_cons_self ..)
      · simp only [hc, ite_true] at h1; exact .inl h1
    · exact .inr (List.mem_cons_of_mem _ h1)

/-- What an act used (D7) is never the id of a hold. -/
theorem usedBy_not_hold {s : State} {a : Act} {i : Id} {it : Item}
    (hf : find s.started i = some it) (hk : it.kind = .hold) : i ∉ usedBy s a := by
  intro h
  unfold usedBy at h
  rcases foldl_dedupe_mem i _ _ h with h | h
  · cases h
  · have h := (List.mem_filter.1 h).1
    rcases List.mem_append.1 h with hv | hc
    · have := (List.mem_filter.1 hv).2
      rw [hf] at this
      simp only [Option.any_some, Bool.and_eq_true, beq_iff_eq] at this
      rw [hk] at this
      cases this.1
    · obtain ⟨i0, hi0, hm⟩ := List.mem_flatMap.1 hc
      cases hf0 : find s.started i0 with
      | none => rw [hf0] at hm; cases hm
      | some it0 =>
        rw [hf0] at hm
        simp only at hm
        cases hr : rightNow s.started it0 a.place with
        | none => rw [hr] at hm; cases hm
        | some r =>
          rw [hr] at hm
          simp only at hm
          cases hc2 : r.covers with
          | part _ => rw [hc2] at hm; cases hm
          | exact _ _ =>
            rw [hc2] at hm
            simp only at hm
            split at hm
            · rcases List.mem_cons.1 hm with he | he
              · subst he
                rw [hf] at hf0
                have := Option.some.inj hf0
                subst this
                rcases rightNow_kind hr with h1 | h1 | h1 <;> rw [hk] at h1 <;> cases h1
              · have := (List.mem_filter.1 he).2
                rw [hf] at this
                simp only [Option.any_some] at this
                cases hr' : rightNow s.started it a.place with
                | none => rw [hr'] at this; cases this
                | some r' =>
                  rcases rightNow_kind hr' with h1 | h1 | h1 <;> rw [hk] at h1 <;> cases h1
            · cases hm

/-- Law 46. Through the contract: yes (`judge_taken_live`, `Backed_starts`,
`startBacked_starterOk`, `liveWith_starts_new`). -/
theorem readingBytesNeedsSee : Machine.Laws.readingBytesNeedsSee := by
  intro ι base fold w who hold b hrw
  obtain ⟨n, i, h, hw, -, -⟩ := hrw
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
  have hok : BytesOk w.line.state w.bytes :=
    by rw [hw]; exact bytesOk_run base fold h (World.emptyLane n i) (fun b hb => by cases hb)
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

/-- Law 46. Through the contract: yes (`hold_upload` for the `.v5` half). -/
theorem bytesAreKeptOnlyForATakenUpload : Machine.Laws.bytesAreKeptOnlyForATakenUpload := by
  intro ι t base fold w x _ _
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

/-- Law 47. Through the contract: no (the line's step only). -/
theorem erasingOneHoldRemovesNoOther : Machine.Laws.erasingOneHoldRemovesNoOther := by
  intro ι t base fold w x hrw hna
  have hok : BytesHold w.line.state w.bytes := by
    obtain ⟨n, i, h, hw, -, -⟩ := hrw
    rw [hw]
    exact bytesHold_run t base fold h (World.emptyLane n i) (fun b hb => by cases hb)
  constructor
  · intro b hb hn hx
    simp only [World.step, List.mem_filter, List.mem_append]
    refine ⟨.inl hb, ?_⟩
    rcases lineStep_cases t base w.line x.1 with h | ⟨ht, -, h⟩
    · rw [h]; simpa using hn
    · rw [h, take_ended, Contract.idsOf_ends]
      obtain ⟨it, hf, hk⟩ := hok b hb
      simp [hn, hx ht, usedBy_not_hold hf hk]
  · intro ht e he b hb
    simp only [World.step, List.mem_filter, List.mem_append] at hb
    have h2 := hb.2
    have hst : (w.line.step t base x.1).state =
        w.line.state.take (t.idsOf x.1) (judgingPoint t w.line.state x.1)
          (actRoot x.1 w.line.state.started
            (base.at (judgingPoint t w.line.state x.1).base).agents) := by
      rw [lineStep_state]; simp [ht, step_taken (answer_taken ht)]
    rw [hst, take_ended] at h2
    intro hbe
    rw [hbe] at h2
    simp [Contract.idsOf_ends, he] at h2

section HoldProof
open Machine.Contract

theorem rootHolder_mono : ∀ (f : Nat) (s more : List Item) (i : Id) (h : Party),
    rootHolder s f i = some h → ∀ f', f ≤ f' → rootHolder (s ++ more) f' i = some h
  | 0, s, more, i, h, hr, f', _ => by simp [rootHolder] at hr
  | f + 1, s, more, i, h, hr, f', hle => by
    obtain ⟨f'', rfl⟩ : ∃ f'', f' = f'' + 1 := ⟨f' - 1, by omega⟩
    unfold rootHolder at hr ⊢
    cases hf : find s i with
    | none => rw [hf] at hr; cases hr
    | some it =>
      rw [hf] at hr
      rw [find_append hf]
      cases hh : it.hangs with
      | true =>
        simp only [hh, ite_true] at hr ⊢
        cases hs : it.src with
        | none => rw [hs] at hr; cases hr
        | some j =>
          rw [hs] at hr
          exact rootHolder_mono f s more j h hr f'' (by omega)
      | false => simpa [hh] using hr

/-- A new item, as the gate writes it, found by its id. -/
theorem find_new' {a : Act} {started : List Item} {now : Stamp} {root : Party}
    (hfresh : ∀ st ∈ a.starts, (started.map (·.id)).contains st.id = false)
    (hd : (a.starts.map (·.id)).Nodup) {st : Start} (hst : st ∈ a.starts) :
    ∃ it, find (started ++ newItems a now root) st.id = some it ∧ it.kind = st.kind ∧
      it.src = st.src ∧ it.payload = st.payload ∧ it.hangs = st.hangs ∧ it.holder = st.holder := by
  have hnd : ((newItems a now root).map (·.id)).Nodup := by rw [newItems_ids]; exact hd
  obtain ⟨it, hmem, hid, hk, hs, hp, hh, ho⟩ : ∃ it ∈ newItems a now root, it.id = st.id ∧
      it.kind = st.kind ∧ it.src = st.src ∧ it.payload = st.payload ∧ it.hangs = st.hangs ∧
      it.holder = st.holder := by
    unfold newItems
    exact ⟨_, List.mem_map.2 ⟨st, hst, rfl⟩, rfl, rfl, rfl, rfl, rfl, rfl⟩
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
  refine ⟨it, ?_, hk, hs, hp, hh, ho⟩
  unfold find at *
  simp only [List.find?_append, hn]
  exact h1

/-- What `rootHolder` and the shape need of the items of a state. -/
def HoldQ (s : State) : Prop :=
  (∀ it ∈ s.started, it.shaped = true) ∧
  (∀ it ∈ s.started, it.kind = .ownership → ∃ p, it.holder = .person p) ∧
  (∀ it ∈ s.started, it.kind = .given → it.holder.isPerson = true ∨ it.holder = .everyone) ∧
  (∀ it ∈ s.started, it.kind = .lent → (∃ r, it.payload = .body (.right r)) →
    ∃ p, rootHolder s.started (s.started.length + 1) it.id = some (.person p))

theorem starterOk_ownership {a : Act} {s : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)} {ln : LineOf} (hk : st.kind = .ownership)
    (h : Contract.starterOk Table.v5 a s sent ended now si st outside roots ln = true) :
    ∃ p, st.holder = .person p := by
  have hcs : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .ownerAct := by
    rw [hk]; rfl
  simp only [Contract.starterOk, hcs] at h
  cases hs : startsState a with
  | none => rw [hs] at h; cases h
  | some os =>
    rw [hs] at h
    simp only [Option.any_some, List.any_eq_true, Bool.and_eq_true, beq_iff_eq] at h
    obtain ⟨seat, -, -, hh⟩ := h
    exact ⟨_, hh⟩

theorem starterOk_given {a : Act} {s : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)} {ln : LineOf} (hk : st.kind = .given)
    (h : Contract.starterOk Table.v5 a s sent ended now si st outside roots ln = true) :
    st.holder.isPerson = true ∨ st.holder = .everyone := by
  have hcs : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .give := by
    rw [hk]; rfl
  simp only [Contract.starterOk, hcs] at h
  cases hh : st.holder with
  | person p => left; rfl
  | everyone => right; rfl
  | agent n => rw [hh] at h; simp at h
  | reaction n => rw [hh] at h; simp at h
  | system => rw [hh] at h; simp at h

theorem starterOk_lent {a : Act} {s : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)} {ln : LineOf} {r : Right} (hk : st.kind = .lent)
    (hp : st.payload = .body (.right r))
    (h : Contract.starterOk Table.v5 a s sent ended now si st outside roots ln = true) :
    ∃ j x r', st.src = some j ∧ find s j = some x ∧ x.holder ≠ .everyone ∧
      rightNow s x a.place = some r' := by
  have hcs : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .lend := by
    rw [hk]; rfl
  simp only [Contract.starterOk, hcs, hp] at h
  split at h
  · rename_i heq1 heq2
    obtain ⟨i, hi, hf⟩ := Option.bind_eq_some_iff.1 heq1
    obtain ⟨h1, h2, -, h4⟩ := srcItem_spec hf
    rw [heq1] at heq2
    simp only [Option.bind_some] at heq2
    refine ⟨i, _, _, hi, h2, ?_, heq2⟩
    have := (Bool.and_eq_true_iff.1 (Bool.and_eq_true_iff.1 (Bool.and_eq_true_iff.1 h).1).1).1
    simpa using this
  all_goals (exfalso; simp_all)

theorem rightNow_lent {s : List Item} {x : Item} {pl : Place} {r : Right}
    (h : rightNow s x pl = some r) (hk : x.kind = .lent) : ∃ r', x.payload = .body (.right r') := by
  unfold rightNow at h
  obtain ⟨rr, hrr, -⟩ := Option.map_eq_some_iff.1 h
  unfold rightOn at hrr
  cases hp : x.payload with
  | names c u => split at hrr <;> simp [hk, hp] at hrr
  | body bd =>
    cases bd with
    | right r' => exact ⟨r', rfl⟩
    | _ => split at hrr <;> simp [hk, hp] at hrr

theorem shaped_nohang {x : Item} (hx : x.shaped = true)
    (hk : x.kind = .ownership ∨ x.kind = .given) : x.hangs = false := by
  unfold Item.shaped at hx
  have h1 : (Table.v3.entry .ownership).lasts ≠ .untilReplaced ∧
      (Table.v3.entry .ownership).lasts ≠ .whileSource := by decide
  have h2 : (Table.v3.entry .given).lasts ≠ .untilReplaced ∧
      (Table.v3.entry .given).lasts ≠ .whileSource := by decide
  have hne : (Table.v3.entry x.kind).lasts ≠ .untilReplaced ∧
      (Table.v3.entry x.kind).lasts ≠ .whileSource := by
    rcases hk with hk | hk <;> rw [hk] <;> assumption
  revert hx
  cases hl : (Table.v3.entry x.kind).lasts <;> simp_all

theorem holdQ_step (b : BaseRecord) (l : Line) (a : Act) (ih : HoldQ l.state) :
    HoldQ (l.step Table.v5 b a).state := by
  have hshn := Machine.Proofs.Ed4.Reached.shaped_step (t := Table.v5) (fun _ => rfl) b l a ih.1
  obtain ⟨hsh, hown, hgiv, hlent⟩ := ih
  rcases lineStep_cases Table.v5 b l a with h | ⟨-, hj, hs⟩
  · rw [h]; exact ⟨hsh, hown, hgiv, hlent⟩
  · rw [hs] at hshn ⊢
    have hlive := Contract.judge_taken_live hj
    have hfresh := Contract.liveWith_starts_new hlive
    have hd := distinct_iff.1 (Contract.liveWith_distinct hlive)
    refine ⟨hshn, ?_, ?_, ?_⟩
    · intro it hit hk
      rw [take_started, List.mem_append] at hit
      rcases hit with hold | hnew
      · exact hown it hold hk
      · simp only [newItems, List.mem_map] at hnew
        obtain ⟨st, hst, rfl⟩ := hnew
        have hb := Contract.Backed_starts (judge_taken hj).2.1 st hst
        have hk' : st.kind = .ownership := hk
        exact starterOk_ownership hk' (Contract.startBacked_starterOk hb)
    · intro it hit hk
      rw [take_started, List.mem_append] at hit
      rcases hit with hold | hnew
      · exact hgiv it hold hk
      · simp only [newItems, List.mem_map] at hnew
        obtain ⟨st, hst, rfl⟩ := hnew
        have hb := Contract.Backed_starts (judge_taken hj).2.1 st hst
        have hk' : st.kind = .given := hk
        exact starterOk_given hk' (Contract.startBacked_starterOk hb)
    · intro it hit hk hpay
      rw [take_started] at hit ⊢
      rw [List.mem_append] at hit
      rcases hit with hold | hnew
      · obtain ⟨p, hp⟩ := hlent it hold hk hpay
        refine ⟨p, ?_⟩
        have := rootHolder_mono _ _ (newItems (Table.v5.idsOf a) (judgingPoint Table.v5 l.state a)
          (actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents)) _ _ hp
          ((l.state.started ++ newItems (Table.v5.idsOf a) (judgingPoint Table.v5 l.state a)
          (actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents)).length + 1)
          (by simp)
        exact this
      · simp only [newItems, List.mem_map] at hnew
        obtain ⟨st, hst, rfl⟩ := hnew
        simp only at hk hpay
        obtain ⟨r, hr⟩ := hpay
        have hb := Contract.Backed_starts (judge_taken hj).2.1 st hst
        obtain ⟨j, x, r', hsrc, hxf, hne, hr'⟩ :=
          starterOk_lent hk hr (Contract.startBacked_starterOk hb)
        obtain ⟨n', hn', -, hs', -, hh', -⟩ := find_new'
          (now := judgingPoint Table.v5 l.state a)
          (root := actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents)
          hfresh hd hst
        have hshape := shapeOk_iff.mp (Contract.startBacked_shapeOk hb)
        have hl : (Table.v5.entry st.kind).lasts = .whileSource := by rw [hk]; rfl
        have hhang : st.hangs = true := by
          rcases hshape with h1 | h1 | h1
          · exact h1.2.1
          · rw [hl] at h1; cases h1.1
          · exact absurd hl h1.1
        have hlen : l.state.started.length + 1 ≤ (l.state.started ++ newItems (Table.v5.idsOf a)
            (judgingPoint Table.v5 l.state a)
            (actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents)).length := by
          have h1 : 0 < (Table.v5.idsOf a).starts.length := List.length_pos_of_mem hst
          simp [newItems]
          omega
        obtain ⟨S', hS'⟩ : ∃ S', S' = l.state.started ++ newItems (Table.v5.idsOf a)
            (judgingPoint Table.v5 l.state a)
            (actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents) := ⟨_, rfl⟩
        rw [← hS'] at hn' hlen ⊢
        have hfx : find S' j = some x := by rw [hS']; exact find_append hxf
        have hxm := find_mem hxf
        have hxid := find_id hxf
        have key : ∃ p, rootHolder S' S'.length j = some (.person p) := by
          obtain ⟨N, hN⟩ : ∃ N, S'.length = N + 1 := ⟨S'.length - 1, by omega⟩
          have hxk := rightNow_kind hr'
          rcases hxk with hxk | hxk | hxk
          · obtain ⟨p, hp⟩ := hown x hxm hxk
            refine ⟨p, ?_⟩
            have hnh := shaped_nohang (hsh x hxm) (.inl hxk)
            rw [hN, rootHolder, hfx]
            simp [hnh, hp]
          · have hnh := shaped_nohang (hsh x hxm) (.inr hxk)
            rcases hgiv x hxm hxk with hg | hg
            · obtain ⟨p, hp⟩ : ∃ p, x.holder = .person p := by
                revert hg; cases x.holder <;> simp [Party.isPerson]
              refine ⟨p, ?_⟩
              rw [hN, rootHolder, hfx]
              simp [hnh, hp]
            · exact absurd hg hne
          · obtain ⟨r2, hr2⟩ := rightNow_lent hr' hxk
            obtain ⟨p, hp⟩ := hlent x hxm hxk ⟨r2, hr2⟩
            refine ⟨p, ?_⟩
            rw [hxid] at hp
            rw [hS']; exact rootHolder_mono _ _ _ _ _ hp _ (by rw [← hS']; exact hlen)
        obtain ⟨p, hp⟩ := key
        refine ⟨p, ?_⟩
        have hN : ∃ N, S'.length = N := ⟨_, rfl⟩
        show rootHolder S' (S'.length + 1) st.id = _
        rw [rootHolder, hn']
        simp only [hh', hhang, hs', hsrc, ite_true]
        exact hp

theorem holdQ_reached : ∀ s, Reached Table.v5 s → HoldQ s :=
  Machine.Proofs.Ed4.Reached.reached_of_step (P := HoldQ)
    (⟨fun it hit => (by cases hit), fun it hit => (by cases hit), fun it hit => (by cases hit),
      fun it hit => (by cases hit)⟩)
    (fun _ => ⟨fun it hit => (by cases hit), fun it hit => (by cases hit), fun it hit => (by cases hit),
      fun it hit => (by cases hit)⟩)
    (fun b l a ih => holdQ_step b l a ih)

theorem row_src {a : Act} {s : List Item} {sent : List Sent} {ended : List Id} {now : Stamp}
    {si : SignIns} {st : Start} {outside : List Id} {roots : List (Id × Nat)} {ln : LineOf}
    (hk : st.kind = .row)
    (h : Contract.starterOk Table.v5 a s sent ended now si st outside roots ln = true) :
    ∃ r, st.src = some r ∧
      ((∃ it r', find s r = some it ∧ it.heldBy a.sender.who = true ∧
          rightNow s it a.place = some r') ∨
       (find s r = none ∧ r ∈ outside)) := by
  have hcs : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .write := by
    rw [hk]; rfl
  simp only [Contract.starterOk, hcs] at h
  have h1 := (Bool.and_eq_true_iff.1 h).1
  cases hsrc : st.src with
  | none => simp [hsrc] at h1
  | some r =>
    refine ⟨r, rfl, ?_⟩
    cases hf : (stood a s).find? (fun it => it.id == r) with
    | some it =>
      obtain ⟨hid, hfind, -, hheld⟩ := srcItem_spec hf
      cases hr : rightNow s it a.place with
      | some r' => exact .inl ⟨it, r', hfind, hheld, hr⟩
      | none =>
        exfalso
        simp [hsrc, hf, hr, draftNamed, hfind] at h1
    | none =>
      right
      simp [hsrc, hf, draftNamed] at h1
      exact ⟨h1.2.2, h1.1⟩

theorem upload_writer {a : Act} {s : List Item} {sent : List Sent} {ended : List Id} {now : Stamp}
    {si : SignIns} {st : Start} {outside : List Id} {roots : List (Id × Nat)} {ln : LineOf}
    (hk : st.kind = .hold)
    (h : Contract.starterOk Table.v5 a s sent ended now si st outside roots ln = true) :
    ∃ x, holdRow a st = some x ∧ st.holder = writerOf a s roots (some x) si.agents := by
  have hcs : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .upload := by
    rw [hk]; rfl
  simp only [Contract.starterOk, hcs, Bool.and_eq_true] at h
  obtain ⟨h1, h2⟩ := h
  obtain ⟨x, hx⟩ := Option.isSome_iff_exists.1 h1
  refine ⟨x, hx, ?_⟩
  have : Table.v5.holdOfRoot = true := rfl
  simp only [this, ite_true, hx, beq_iff_eq] at h2
  exact h2

theorem holdRow_spec {a : Act} {st x : Start} (h : holdRow a st = some x) :
    x ∈ a.starts ∧ x.kind = .row ∧ st.src = some x.id ∧ ∃ v d, x.payload = .body (.row v (some d)) := by
  unfold holdRow at h
  obtain ⟨r, hr, hf⟩ := Option.bind_eq_some_iff.1 h
  have hmem := List.mem_of_find?_eq_some hf
  have hsome := List.find?_some hf
  simp only [Bool.and_eq_true, beq_iff_eq] at hsome
  obtain ⟨⟨h5, h6⟩, h7⟩ := hsome
  refine ⟨hmem, h5, by rw [hr, h6], ?_⟩
  revert h7
  cases hp : x.payload with
  | names _ _ => simp
  | body b =>
    cases b with
    | row v d =>
      cases d with
      | some d => intro _; exact ⟨v, d, rfl⟩
      | none => simp
    | _ => simp

theorem draftPairs_spec {pol : Policy} {s : State} {a : Act} {pr : Id × Nat}
    (h : pr ∈ draftPairs pol s a) :
    ∃ n, a.sender.who = .agent n ∧ (pr.1, a.sender.who, pr.2) ∈ pol.makers := by
  unfold draftPairs at h
  cases hw : a.sender.who with
  | person p => rw [hw] at h; simp at h
  | reaction n => rw [hw] at h; simp at h
  | system => rw [hw] at h; simp at h
  | everyone => rw [hw] at h; simp at h
  | agent n =>
    refine ⟨n, rfl, ?_⟩
    rw [hw] at h
    cases hf : (s.started.filter (fun it => it.kind == .ownerState)).head? with
    | none => rw [hf] at h; simp at h
    | some first =>
      cases ho : ownerState s.started with
      | none => rw [hf, ho] at h; simp at h
      | some p =>
        obtain ⟨sid, os⟩ := p
        rw [hf, ho] at h
        simp only at h
        split at h
        · simp only [List.mem_map, List.mem_filter, Bool.and_eq_true, beq_iff_eq] at h
          obtain ⟨⟨m1, m2, m3⟩, ⟨hm, hm2, -⟩, rfl⟩ := h
          simp only at hm2
          subst hm2
          exact hm
        · cases h

theorem reached_of_next' {b : BaseRecord} {l : Line} {a : Act} (hna : nextActAt Table.v5 b l a) :
    Reached Table.v5 l.state := by
  rcases hna with ⟨hr, -⟩ | ⟨hr, -⟩
  · exact ⟨b, l, Or.inl hr, rfl⟩
  · exact ⟨b, l, Or.inr hr, rfl⟩

theorem aHoldIsMadeOnlyByUploading : Machine.Laws.aHoldIsMadeOnlyByUploading := by
  intro b l a hna hj agents st hst hk
  obtain ⟨-, hown, hgiv, hlent⟩ := holdQ_reached _ (reached_of_next' hna)
  have hB := Contract.Backed_iff.mp (judge_taken hj).2.1
  have hb := Contract.Backed_starts (judge_taken hj).2.1 st hst
  obtain ⟨x, hx, hholder⟩ := upload_writer hk (Contract.startBacked_starterOk hb)
  obtain ⟨hxm, hxk, hxsrc, hdig⟩ := holdRow_spec hx
  have hbx := Contract.Backed_starts (judge_taken hj).2.1 x hxm
  obtain ⟨r, hrsrc, hcase⟩ := row_src hxk (Contract.startBacked_starterOk hbx)
  have hsd : (Table.v5.idsOf a).sender = a.sender := Contract.idsOf_sender _ _
  have hag : (Contract.siOf Table.v5 b l.state a).agents = agents := by
    show ((b.at (judgingPoint Table.v5 l.state (Table.v5.idsOf a)).base).toSignIns.atDeploy l.state).agents = _
    rw [Contract.judgingPoint_idsOf]; rfl
  have hne : a.sender.who ≠ .everyone := by
    have := hB.2.1
    rw [hsd] at this
    simpa using this
  have hmk : (Contract.polOf Table.v5 b l.state a).makers =
      (b.at (judgingPoint Table.v5 l.state a).base).makers := by
    show ((b.at (judgingPoint Table.v5 l.state (Table.v5.idsOf a)).base).atDeploy l.state).makers = _
    rw [Contract.judgingPoint_idsOf]; rfl
  have hroots : Contract.rootsOf Table.v5 b l.state a =
      draftPairs (Contract.polOf Table.v5 b l.state a) l.state (Table.v5.idsOf a) := by
    unfold Contract.rootsOf; rfl
  rw [hag] at hholder
  have hrow : (some x).bind (·.src) = some r := by simpa using hrsrc
  -- the non-person, unkept case
  have third : ∀ w : Party, w = a.sender.who → w.isPerson = false →
      st.holder = (match find l.state.started r with
        | some it => (rootHolder l.state.started (l.state.started.length + 1) it.id).getD w
        | none => (((Contract.rootsOf Table.v5 b l.state a).find? (·.1 == r)).map
            (fun r => Party.person r.2)).getD w) →
      st.holder.isPerson = true ∧ ∃ r', x.src = some r' ∧
        (rootHolder l.state.started (l.state.started.length + 1) r' = some st.holder ∨
          (find l.state.started r' = none ∧
            ∃ p, (r', a.sender.who, p) ∈ (b.at (judgingPoint Table.v5 l.state a).base).makers ∧
              st.holder = .person p)) := by
    intro w hw hwp hh
    subst hw
    rcases hcase with ⟨it, r', hfind, hheld, hrn⟩ | ⟨hfn, hout⟩
    · rw [hfind] at hh
      rw [hsd] at hheld
      have hholdit : it.holder = a.sender.who := by
        simp only [Item.heldBy, hwp, Bool.and_false, Bool.or_false, beq_iff_eq] at hheld
        exact hheld
      have hidr : it.id = r := find_id hfind
      have hitm := find_mem hfind
      rcases rightNow_kind hrn with hk1 | hk1 | hk1
      · obtain ⟨p, hp⟩ := hown it hitm hk1
        rw [hholdit] at hp
        rw [hp] at hwp; simp [Party.isPerson] at hwp
      · rcases hgiv it hitm hk1 with hg | hg
        · rw [hholdit] at hg; rw [hg] at hwp; cases hwp
        · rw [hholdit] at hg
          exact absurd hg hne
      · obtain ⟨r2, hr2⟩ := rightNow_lent hrn hk1
        obtain ⟨p, hp⟩ := hlent it hitm hk1 ⟨r2, hr2⟩
        have hhd : st.holder = .person p := by rw [hh]; simp [hfind, hp]
        refine ⟨by rw [hhd]; rfl, r, hrsrc, .inl ?_⟩
        rw [hhd, ← hidr]; exact hp
    · rw [hfn] at hh
      have hout' : r ∈ (Contract.rootsOf Table.v5 b l.state a).map (·.1) := hout
      obtain ⟨pr, hpr, hpr1⟩ := List.mem_map.1 hout'
      cases hf : (Contract.rootsOf Table.v5 b l.state a).find? (·.1 == r) with
      | none =>
        have := List.find?_eq_none.1 hf pr hpr
        simp [hpr1] at this
      | some pr' =>
        have hpr'm := List.mem_of_find?_eq_some hf
        have hpr'1 : pr'.1 = r := by simpa using List.find?_some hf
        have hhd : st.holder = .person pr'.2 := by rw [hh]; simp [hf]
        refine ⟨by rw [hhd]; rfl, r, hrsrc, .inr ⟨hfn, pr'.2, ?_, hhd⟩⟩
        rw [hroots] at hpr'm
        obtain ⟨n, -, hmem⟩ := draftPairs_spec hpr'm
        rw [hsd, hmk, hpr'1] at hmem
        exact hmem
  have hwho := hholder
  unfold writerOf at hwho
  rw [hsd] at hwho
  cases hw : a.sender.who with
  | person p =>
    rw [hw] at hwho
    simp only at hwho
    have hh : st.holder = .person p := hwho
    refine ⟨x, hxm, hxk, hxsrc, hdig, by rw [hh]; rfl, fun _ => by rw [hh], ?_, ?_⟩
    · intro p' hp'; simp [keptFor] at hp'
    · intro hp; simp [Party.isPerson] at hp
  | agent n =>
    rw [hw] at hwho
    simp only [hrow] at hwho
    cases hf : agents.find? (·.1 == n) with
    | some pp =>
      obtain ⟨n', p⟩ := pp
      rw [hf] at hwho
      have hh : st.holder = .person p := hwho
      refine ⟨x, hxm, hxk, hxsrc, hdig, by rw [hh]; rfl, fun h => by simp [Party.isPerson] at h, ?_, ?_⟩
      · intro p' hp'
        simp only [keptFor, hf, Option.map_some] at hp'
        rw [hh]; simp at hp'; rw [hp']
      · intro _ hp'
        simp only [keptFor, hf, Option.map_some] at hp'
        cases hp'
    | none =>
      rw [hf] at hwho
      obtain ⟨h1, h2⟩ := third (.agent n) hw.symm rfl hwho
      refine ⟨x, hxm, hxk, hxsrc, hdig, h1, fun h => by simp [Party.isPerson] at h, ?_, fun _ _ => by rw [hw] at h2; exact h2⟩
      intro p' hp'
      simp [keptFor, hf] at hp'
  | reaction n =>
    rw [hw] at hwho
    simp only [hrow] at hwho
    obtain ⟨h1, h2⟩ := third (.reaction n) hw.symm rfl hwho
    refine ⟨x, hxm, hxk, hxsrc, hdig, h1, fun h => by simp [Party.isPerson] at h, ?_, fun _ _ => by rw [hw] at h2; exact h2⟩
    intro p' hp'
    simp [keptFor] at hp'
  | system =>
    rw [hw] at hwho
    simp only [hrow] at hwho
    obtain ⟨h1, h2⟩ := third .system hw.symm rfl hwho
    refine ⟨x, hxm, hxk, hxsrc, hdig, h1, fun h => by simp [Party.isPerson] at h, ?_, fun _ _ => by rw [hw] at h2; exact h2⟩
    intro p' hp'
    simp [keptFor] at hp'
  | everyone => exact absurd hw hne

end HoldProof

end Machine.Proofs.Ed4.I_Beside

import Machine.Contract
import Machine.Reached
import Machine.Laws.E_Permissions
import Machine.Proofs.Ed3.Reached_Proofs

/-!
# E_Permissions, run 4, stage 3, tier 2 (opus)

Proofs of two statements of `Machine/Laws/E_Permissions.lean` on the frozen
core af839ec6.

- `whoMaySee`: proved, and of every state (the reached hypothesis is not
  used). `maySee` is unfolded: a fold of `Right.meet` keeps see of a whole
  part exactly when every right it meets has see and covers that same part
  (`seesPart_meet`, `fold_sees`), once for the narrowings (`narrowed_sees`) and
  once for the ancestors (`rightNow_sees`). Contract: no.
- `aPermissionIsOnOnePartAndGivesWhatItSays`: proved. (1) an invariant of
  reached states by `Reached.reached_of_step`, a taken give or lend asking
  `r.within s` of `rightNow` on the act's place (`Line.step_state`,
  `mem_take_started`, `judge_taken_backed`, `Backed_starts`,
  `startBacked_starterOk`); (2) an unfolding of `rightOn`; (3) `Content.code`
  is one-to-one (`content_inj`: each code is prefix-free, `PF`). Contract: yes
  for (1), no for (2) and (3).

Not closed (left out, no `sorry`): `aNarrowingKeepsTheIdAndCapsWhatWasLent`.
-/

namespace Machine.Proofs.Ed3.E_Permissions2

open Machine Machine.Contract Machine.Laws

/-! ## whoMaySee -/

theorem find_id' {l : List Item} {e : Id} {it : Item} (h : find l e = some it) : it.id = e := by
  have := List.find?_some h
  simpa using this

theorem seesPart_iff (r : Right) :
    seesPart r = true ↔ r.see = true ∧ r.covers = .part r.part := by
  rcases r with ⟨c, s, w, g⟩
  cases c <;> simp [seesPart, Right.part, Covers.partOf]

theorem seesPart_meet (r x : Right) :
    seesPart (r.meet x) = true ↔ seesPart r = true ∧ x.see = true ∧ x.covers = r.covers := by
  rcases r with ⟨c, s, w, g⟩
  rcases x with ⟨d, s', w', g'⟩
  cases c <;> cases d <;>
    simp [Right.meet, Covers.meet, Covers.within, seesPart] <;> split <;> simp_all <;> grind

theorem meet_covers (r x : Right) (h : seesPart (r.meet x) = true) :
    (r.meet x).covers = r.covers := by
  have := (seesPart_meet r x).1 h
  rcases r with ⟨c, s, w, g⟩
  rcases x with ⟨d, s', w', g'⟩
  obtain ⟨h1, h2, h3⟩ := this
  simp at h3
  subst h3
  cases d <;> simp [Right.meet, Covers.meet, Covers.within]

theorem fold_sees {α : Type} (g : Right → α → Right) (P : α → Covers → Prop)
    (h1 : ∀ acc a, seesPart (g acc a) = true ↔ seesPart acc = true ∧ P a acc.covers)
    (h2 : ∀ acc a, seesPart (g acc a) = true → (g acc a).covers = acc.covers) :
    ∀ (l : List α) (r : Right),
      (seesPart (l.foldl g r) = true ↔ seesPart r = true ∧ ∀ a ∈ l, P a r.covers) ∧
      (seesPart (l.foldl g r) = true → (l.foldl g r).covers = r.covers) := by
  intro l
  induction l with
  | nil => intro r; simp
  | cons a rest ih =>
    intro r
    obtain ⟨i1, i2⟩ := ih (g r a)
    simp only [List.foldl]
    constructor
    · rw [i1]
      constructor
      · rintro ⟨hs, hP⟩
        obtain ⟨hr, ha⟩ := (h1 r a).1 hs
        have hc := h2 r a hs
        refine ⟨hr, ?_⟩
        intro b hb
        rcases List.mem_cons.1 hb with rfl | hb
        · exact ha
        · have := hP b hb; rwa [hc] at this
      · rintro ⟨hr, hP⟩
        have hs : seesPart (g r a) = true := (h1 r a).2 ⟨hr, hP a (by simp)⟩
        have hc := h2 r a hs
        refine ⟨hs, ?_⟩
        intro b hb
        rw [hc]; exact hP b (by simp [hb])
    · intro hs
      have hs' : seesPart (g r a) = true := ((i1).1 hs).1
      rw [i2 hs, h2 r a hs']

theorem rightOn_part {it : Item} {pl : Place} {q : Right} (h : rightOn it pl = some q) :
    pl = .part q.part := by
  unfold rightOn at h
  split at h
  · rename_i p
    split at h
    · cases h; rfl
    · split at h
      · split at h
        · rename_i r _
          split at h
          · cases h; rename_i hp; simp at hp; rw [hp]
          · cases h
        · cases h
      · cases h
  · cases h

/-- One step of `narrowedTo`'s fold. -/
def nstep (acc : Right) (n : Item) : Right :=
  match n.payload with
  | .body (.right x) => acc.meet x
  | _ => acc

def nP (n : Item) (c : Covers) : Prop :=
  ∀ x, n.payload = .body (.right x) → x.see = true ∧ x.covers = c

theorem nstep_h1 (acc : Right) (n : Item) :
    seesPart (nstep acc n) = true ↔ seesPart acc = true ∧ nP n acc.covers := by
  unfold nstep nP
  split
  · rename_i x hx
    rw [seesPart_meet]; simp [hx]
  · rename_i hx
    constructor
    · intro h; exact ⟨h, fun x hx' => absurd hx' (hx x)⟩
    · exact fun h => h.1

theorem nstep_h2 (acc : Right) (n : Item) :
    seesPart (nstep acc n) = true → (nstep acc n).covers = acc.covers := by
  unfold nstep
  split
  · exact meet_covers _ _
  · intro _; rfl

theorem narrowed_sees (started : List Item) (it : Item) (r : Right) :
    (seesPart (narrowedTo started it r) = true ↔ seesPart r = true ∧
      ∀ n ∈ started, n.kind = .narrowing → n.src = some it.id →
        ∀ x, n.payload = .body (.right x) → x.see = true ∧ x.covers = r.covers) ∧
    (seesPart (narrowedTo started it r) = true → (narrowedTo started it r).covers = r.covers) := by
  have := fold_sees nstep nP nstep_h1 nstep_h2
    (started.filter (fun n => n.kind == .narrowing && n.src == some it.id)) r
  have e : narrowedTo started it r =
      (started.filter (fun n => n.kind == .narrowing && n.src == some it.id)).foldl nstep r := rfl
  rw [e]
  refine ⟨?_, this.2⟩
  rw [this.1]
  simp only [nP, List.mem_filter, Bool.and_eq_true, beq_iff_eq]
  constructor
  · rintro ⟨h, h'⟩; exact ⟨h, fun n hn hk hs => h' n ⟨hn, hk, hs⟩⟩
  · rintro ⟨h, h'⟩; exact ⟨h, fun n ⟨hn, hk, hs⟩ => h' n hn hk hs⟩

/-- One step of `rightNow`'s fold over the ancestors. -/
def astep (started : List Item) (pl : Place) (acc : Right) (j : Id) : Right :=
  match find started j with
  | some x =>
    (match rightOn x pl with
     | some xr => acc.meet (narrowedTo started x xr)
     | none => acc)
  | none => acc

def aP (started : List Item) (pl : Place) (j : Id) (c : Covers) : Prop :=
  ∀ y, find started j = some y → ∀ yr, rightOn y pl = some yr →
    seesPart (narrowedTo started y yr) = true ∧ (narrowedTo started y yr).covers = c

theorem astep_h1 (started : List Item) (pl : Place) (acc : Right) (j : Id) :
    seesPart (astep started pl acc j) = true ↔ seesPart acc = true ∧ aP started pl j acc.covers := by
  unfold astep aP
  split
  · rename_i y hy
    split
    · rename_i yr hyr
      rw [seesPart_meet]
      constructor
      · rintro ⟨h1, h2, h3⟩
        refine ⟨h1, ?_⟩
        intro y' hy' yr' hyr'
        rw [hy] at hy'; cases hy'; rw [hyr] at hyr'; cases hyr'
        have hs : seesPart (narrowedTo started y yr) = true := by
          rw [seesPart_iff]; refine ⟨h2, ?_⟩; unfold Right.part; rw [h3]
          exact ((seesPart_iff _).1 h1).2
        exact ⟨hs, h3⟩
      · rintro ⟨h1, h2⟩
        obtain ⟨a, b⟩ := h2 y hy yr hyr
        exact ⟨h1, ((seesPart_iff _).1 a).1, b⟩
    · rename_i hyr
      constructor
      · intro h; refine ⟨h, ?_⟩
        intro y' hy' yr' hyr'
        rw [hy] at hy'; cases hy'; rw [hyr] at hyr'; cases hyr'
      · exact fun h => h.1
  · rename_i hy
    constructor
    · intro h; refine ⟨h, ?_⟩
      intro y' hy'
      rw [hy] at hy'; cases hy'
    · exact fun h => h.1

theorem astep_h2 (started : List Item) (pl : Place) (acc : Right) (j : Id) :
    seesPart (astep started pl acc j) = true → (astep started pl acc j).covers = acc.covers := by
  unfold astep
  split
  · split
    · exact meet_covers _ _
    · intro _; rfl
  · intro _; rfl

theorem rightNow_sees (started : List Item) (it : Item) (pl : Place) (q : Right)
    (hq : rightOn it pl = some q) :
    (rightNow started it pl).any seesPart = true ↔
      q.see = true ∧ q.covers = .part q.part ∧
      (∀ n ∈ started, n.kind = .narrowing → n.src = some it.id →
        ∀ x, n.payload = .body (.right x) → x.see = true ∧ x.covers = .part q.part) ∧
      ∀ j ∈ ancestors started true (started.length + 1) it.id, ∀ y,
        find started j = some y → ∀ yr, rightOn y pl = some yr →
          yr.see = true ∧ yr.covers = .part yr.part ∧
          ∀ n ∈ started, n.kind = .narrowing → n.src = some j →
            ∀ x, n.payload = .body (.right x) → x.see = true ∧ x.covers = .part yr.part := by
  have hA := fold_sees (astep started pl) (aP started pl) (astep_h1 started pl)
    (astep_h2 started pl) (ancestors started true (started.length + 1) it.id)
    (narrowedTo started it q)
  have hN := narrowed_sees started it q
  have hpl := rightOn_part hq
  have e : rightNow started it pl = (rightOn it pl).map (fun r =>
      (ancestors started true (started.length + 1) it.id).foldl (astep started pl)
        (narrowedTo started it r)) := rfl
  rw [e, hq]
  simp only [Option.map_some, Option.any_some]
  rw [hA.1]
  simp only [aP]
  constructor
  · rintro ⟨hs, hj⟩
    obtain ⟨hq', hn⟩ := hN.1.1 hs
    obtain ⟨qs, qc⟩ := (seesPart_iff q).1 hq'
    refine ⟨qs, qc, fun n hn1 hn2 hn3 x hx => by rw [← qc]; exact hn n hn1 hn2 hn3 x hx, ?_⟩
    intro j hj' y hy yr hyr
    obtain ⟨ys, -⟩ := hj j hj' y hy yr hyr
    obtain ⟨yr', yn⟩ := (narrowed_sees started y yr).1.1 ys
    obtain ⟨yrs, yrc⟩ := (seesPart_iff yr).1 yr'
    refine ⟨yrs, yrc, ?_⟩
    intro n hn1 hn2 hn3 x hx
    have := yn n hn1 hn2 (by rw [hn3, find_id' hy]) x hx
    rw [← yrc]; exact this
  · rintro ⟨qs, qc, hn, hj⟩
    have hq' : seesPart q = true := (seesPart_iff q).2 ⟨qs, qc⟩
    have hs : seesPart (narrowedTo started it q) = true :=
      hN.1.2 ⟨hq', fun n hn1 hn2 hn3 x hx => by rw [qc]; exact hn n hn1 hn2 hn3 x hx⟩
    refine ⟨hs, ?_⟩
    rw [hN.2 hs]
    intro j hj' y hy yr hyr
    obtain ⟨yrs, yrc, yn⟩ := hj j hj' y hy yr hyr
    have hpy := rightOn_part hyr
    have hpart : yr.part = q.part := by rw [hpl] at hpy; exact (Place.part.inj hpy).symm
    have yr' : seesPart yr = true := (seesPart_iff yr).2 ⟨yrs, yrc⟩
    have ys : seesPart (narrowedTo started y yr) = true := by
      refine (narrowed_sees started y yr).1.2 ⟨yr', ?_⟩
      intro n hn1 hn2 hn3 x hx
      rw [yrc]; exact yn n hn1 hn2 (by rw [hn3, find_id' hy]) x hx
    refine ⟨ys, ?_⟩
    rw [(narrowed_sees started y yr).2 ys, yrc, qc, hpart]

theorem whoMaySee : Machine.Laws.whoMaySee := by
  intro s who pl _
  unfold maySee
  simp only [List.any_eq_true, Bool.and_eq_true, beq_iff_eq]
  constructor
  · rintro ⟨it, hit, ⟨hh, hr⟩, hst⟩
    cases hq : rightOn it pl with
    | none => unfold rightNow at hr; rw [hq] at hr; simp at hr
    | some q =>
      exact ⟨it, hit, hh, hst, q, hq, (rightNow_sees _ _ _ _ hq).1 hr⟩
  · rintro ⟨it, hit, hh, hst, q, hq, rest⟩
    exact ⟨it, hit, ⟨hh, (rightNow_sees _ _ _ _ hq).2 rest⟩, hst⟩

/-! ## aPermissionIsOnOnePartAndGivesWhatItSays, clause 3: the code of a content is one-to-one

`PF f`: no code of `f` is the start of another, and two equal codes come from
one value. -/

def PF {α : Type} (f : α → List Nat) : Prop :=
  ∀ (a b : α) (l1 l2 : List Nat), f a ++ l1 = f b ++ l2 → a = b ∧ l1 = l2

theorem PF_nat : PF (fun (n : Nat) => [n]) := by
  intro a b l1 l2 h
  simpa using h

theorem PF_pair : PF (fun (x : Nat × Nat) => [x.1, x.2]) := by
  rintro ⟨a, b⟩ ⟨c, d⟩ l1 l2 h
  simp at h
  obtain ⟨rfl, rfl, rfl⟩ := h
  exact ⟨rfl, rfl⟩

theorem flat_aux {α : Type} {f : α → List Nat} (hf : PF f) :
    ∀ (xs ys : List α) (l1 l2 : List Nat), xs.length = ys.length →
      xs.flatMap f ++ l1 = ys.flatMap f ++ l2 → xs = ys ∧ l1 = l2 := by
  intro xs
  induction xs with
  | nil =>
    intro ys l1 l2 hl h
    cases ys with
    | nil => simpa using h
    | cons _ _ => simp at hl
  | cons x xs ih =>
    intro ys l1 l2 hl h
    cases ys with
    | nil => simp at hl
    | cons y ys =>
      simp only [List.flatMap_cons, List.append_assoc] at h
      obtain ⟨rfl, h'⟩ := hf _ _ _ _ h
      obtain ⟨rfl, h''⟩ := ih ys l1 l2 (by simpa using hl) h'
      exact ⟨rfl, h''⟩

theorem PF_list {α : Type} {f : α → List Nat} (hf : PF f) : PF (codeList f) := by
  intro a b l1 l2 h
  simp only [codeList, List.cons_append, List.cons.injEq] at h
  exact flat_aux hf a b l1 l2 h.1 h.2

theorem PF_opt {α : Type} {f : α → List Nat} (hf : PF f) : PF (codeOpt f) := by
  intro a b l1 l2 h
  cases a with
  | none =>
    cases b with
    | none => simpa [codeOpt] using h
    | some y => simp [codeOpt] at h
  | some x =>
    cases b with
    | none => simp [codeOpt] at h
    | some y =>
      simp only [codeOpt, List.cons_append, List.cons.injEq] at h
      obtain ⟨rfl, h'⟩ := hf _ _ _ _ h.2
      exact ⟨rfl, h'⟩

theorem PF_party : PF Party.code := by
  intro a b l1 l2 h
  rcases a with n | ⟨p, v⟩ | _ | n <;> rcases b with m | ⟨p', v'⟩ | _ | m <;>
    simp [Party.code] at h ⊢ <;> (try simp_all)

theorem PF_actId : PF ActId.code := by
  intro a
  induction a with
  | picked s l v =>
    intro b l1 l2 h
    cases b with
    | picked s' l' v' =>
      simp only [ActId.code, List.cons_append, List.append_assoc, List.nil_append,
        List.cons.injEq, true_and] at h
      obtain ⟨rfl, h'⟩ := PF_party _ _ _ _ h
      simp only [List.cons.injEq] at h'
      obtain ⟨rfl, rfl, rfl⟩ := h'
      exact ⟨rfl, rfl⟩
    | caused s' c' => simp [ActId.code] at h
  | caused s c ih =>
    intro b l1 l2 h
    cases b with
    | picked _ _ _ => simp [ActId.code] at h
    | caused s' c' =>
      simp only [ActId.code, List.cons_append, List.append_assoc, List.cons.injEq,
        true_and] at h
      obtain ⟨rfl, h'⟩ := PF_party _ _ _ _ h
      obtain ⟨rfl, h''⟩ := ih _ _ _ h'
      exact ⟨rfl, h''⟩

theorem PF_id : PF Id.code := by
  rintro ⟨a, i⟩ ⟨b, j⟩ l1 l2 h
  simp only [Id.code, List.append_assoc, List.cons_append, List.nil_append] at h
  obtain ⟨rfl, h'⟩ := PF_actId _ _ _ _ h
  simp only [List.cons.injEq] at h'
  obtain ⟨rfl, rfl⟩ := h'
  exact ⟨rfl, rfl⟩

theorem PF_place : PF Place.code := by
  intro a b l1 l2 h
  rcases a with n | _ | _ | p <;> rcases b with m | _ | _ | q <;>
    simp [Place.code] at h ⊢ <;> (try simp_all)

theorem PF_covers : PF Covers.code := by
  intro a b l1 l2 h
  rcases a with n | ⟨n, ⟨d⟩⟩ <;> rcases b with m | ⟨m, ⟨e⟩⟩ <;>
    simp only [Covers.code, List.cons_append, List.nil_append,
      List.cons.injEq, true_and] at h
  all_goals first
    | (exact absurd h.1 (by decide))
    | skip
  · obtain ⟨rfl, rfl⟩ := h; exact ⟨rfl, rfl⟩
  · obtain ⟨rfl, h'⟩ := h
    obtain ⟨rfl, h''⟩ := PF_list PF_nat _ _ _ _ h'
    exact ⟨rfl, h''⟩

theorem codeBool_inj {a b : Bool} (h : codeBool a = codeBool b) : a = b := by
  cases a <;> cases b <;> simp_all [codeBool]

theorem PF_right : PF Right.code := by
  rintro ⟨c, s, w, g⟩ ⟨c', s', w', g'⟩ l1 l2 h
  simp only [Right.code, List.append_assoc, List.cons_append, List.nil_append] at h
  obtain ⟨rfl, h'⟩ := PF_covers _ _ _ _ h
  simp only [List.cons.injEq] at h'
  obtain ⟨h1, h2, h3, rfl⟩ := h'
  rw [codeBool_inj h1, codeBool_inj h2, codeBool_inj h3]
  exact ⟨rfl, rfl⟩

theorem PF_rowval : PF RowVal.code := by
  intro a b l1 l2 h
  cases a <;> cases b <;> simp [RowVal.code] at h ⊢ <;> (try simp_all)

theorem stale_code_iff (a b : Stale) : a.code = b.code ↔ a = b :=
  ⟨fun h => by cases a <;> cases b <;> simp_all [Stale.code], fun h => h ▸ rfl⟩

theorem fixed_code_iff (a b : FixedAct) : a.code = b.code ↔ a = b :=
  ⟨fun h => by cases a <;> cases b <;> simp_all [FixedAct.code], fun h => h ▸ rfl⟩

theorem kind_code_iff (a b : Kind) : a.code = b.code ↔ a = b :=
  ⟨fun h => by cases a <;> cases b <;> simp_all [Kind.code], fun h => h ▸ rfl⟩

theorem PF_rule : PF Rule.code := by
  intro a b l1 l2 h
  cases a <;> cases b <;> simp [Rule.code, stale_code_iff] at h ⊢ <;> (try simp_all)

theorem PF_seat : PF Seat.code := by
  rintro ⟨i, p, w⟩ ⟨i', p', w'⟩ l1 l2 h
  simp only [Seat.code, List.append_assoc, List.cons_append, List.nil_append] at h
  obtain ⟨rfl, h'⟩ := PF_id _ _ _ _ h
  simp only [List.cons.injEq] at h'
  obtain ⟨rfl, rfl, rfl⟩ := h'
  exact ⟨rfl, rfl⟩

theorem PF_fixed : PF (fun (f : FixedAct) => [f.code]) := by
  intro a b l1 l2 h
  simp only [List.cons_append, List.nil_append, List.cons.injEq] at h
  exact ⟨(fixed_code_iff a b).1 h.1, h.2⟩

/-- `counting` is not in the code; `Counting` has one value, so nothing is lost. -/
theorem PF_os : PF OwnerState.code := by
  rintro ⟨se, T, ti, sg, ⟨⟩, vd, vt, vl, st⟩ ⟨se', T', ti', sg', ⟨⟩, vd', vt', vl', st'⟩ l1 l2 h
  simp only [OwnerState.code, List.append_assoc, List.cons_append, List.nil_append] at h
  obtain ⟨rfl, k1⟩ := PF_list PF_seat _ _ _ _ h
  simp only [List.cons.injEq] at k1
  obtain ⟨rfl, k2⟩ := k1
  obtain ⟨rfl, k3⟩ := PF_opt PF_nat _ _ _ _ k2
  simp only [List.cons.injEq] at k3
  obtain ⟨h1, -, h2, h3, h4, k4⟩ := k3
  obtain ⟨rfl, rfl⟩ := PF_list PF_fixed _ _ _ _ k4
  rw [codeBool_inj h1, codeBool_inj h2, codeBool_inj h3, codeBool_inj h4]
  exact ⟨rfl, rfl⟩

theorem PF_body : PF Body.code := by
  intro a b l1 l2 h
  cases a <;> cases b <;>
    simp only [Body.code, List.cons_append, List.append_assoc, List.nil_append,
      List.cons.injEq, true_and] at h
  all_goals first
    | (exact absurd h.1 (by decide))
    | skip
  case none.none => exact ⟨rfl, h⟩
  case right.right r r' =>
    obtain ⟨rfl, h'⟩ := PF_right _ _ _ _ h; exact ⟨rfl, h'⟩
  case row.row v d b v' d' b' =>
    obtain ⟨rfl, k1⟩ := PF_rowval _ _ _ _ h
    obtain ⟨rfl, k2⟩ := PF_opt PF_nat _ _ _ _ k1
    obtain ⟨rfl, k3⟩ := PF_opt PF_id _ _ _ _ k2
    exact ⟨rfl, k3⟩
  case owners.owners os os' =>
    obtain ⟨rfl, h'⟩ := PF_os _ _ _ _ h; exact ⟨rfl, h'⟩
  case rule.rule r r' =>
    obtain ⟨rfl, h'⟩ := PF_rule _ _ _ _ h; exact ⟨rfl, h'⟩
  case num.num n n' =>
    obtain ⟨rfl, h'⟩ := h; exact ⟨rfl, h'⟩
  case person.person n n' =>
    obtain ⟨rfl, h'⟩ := h; exact ⟨rfl, h'⟩
  case piece.piece k k' =>
    obtain ⟨hk, h'⟩ := h; exact ⟨by rw [(kind_code_iff k k').1 hk], h'⟩
  case voiceFor.voiceFor d u d' u' =>
    rcases d with ⟨d⟩; rcases d' with ⟨d'⟩
    obtain ⟨rfl, k1⟩ := PF_list PF_nat _ _ _ _ h
    obtain ⟨rfl, k2⟩ := PF_opt PF_id _ _ _ _ k1
    exact ⟨rfl, k2⟩

theorem PF_start : PF (StartOf.code) := by
  rintro ⟨i, k, ho, p, sl, sr, hg, rp⟩ ⟨i', k', ho', p', sl', sr', hg', rp'⟩ l1 l2 H
  simp only [StartOf.code, List.append_assoc, List.cons_append, List.nil_append] at H
  obtain ⟨rfl, H1⟩ := PF_id _ _ _ _ H
  simp only [List.cons.injEq] at H1
  obtain ⟨hk, H2⟩ := H1
  obtain ⟨rfl, H3⟩ := PF_party _ _ _ _ H2
  obtain ⟨rfl, H4⟩ := PF_body _ _ _ _ H3
  obtain ⟨rfl, H5⟩ := PF_opt PF_pair _ _ _ _ H4
  obtain ⟨rfl, H6⟩ := PF_opt PF_id _ _ _ _ H5
  simp only [List.cons.injEq] at H6
  obtain ⟨hh, H7⟩ := H6
  obtain ⟨rfl, rfl⟩ := PF_opt PF_id _ _ _ _ H7
  rw [(kind_code_iff k k').1 hk, codeBool_inj hh]
  exact ⟨rfl, rfl⟩

/-- `Content.code` is one-to-one (the core's comment at `Content.code`: "a
theorem that this file does not prove"). -/
theorem content_inj {a b : Content} (h : a.code = b.code) : a = b := by
  rcases a with ⟨p, s, e⟩
  rcases b with ⟨p', s', e'⟩
  simp only [Content.code, List.append_assoc] at h
  obtain ⟨rfl, k1⟩ := PF_place _ _ _ _ h
  obtain ⟨rfl, k2⟩ := PF_list PF_start _ _ _ _ k1
  obtain ⟨rfl, -⟩ := PF_list PF_id e e' [] [] (by simpa using k2)
  rfl

theorem exact_cover (t : Table) (r : Right) (x y : Act)
    (hr : r.covers = Covers.act (contentOf (t.idsOf x))) :
    r.reaches (t.idsOf y) = true ↔ contentOf (t.idsOf y) = contentOf (t.idsOf x) := by
  unfold Right.reaches
  rw [hr]
  simp only [Covers.act, Content.digest, beq_iff_eq, Digest.mk.injEq]
  exact ⟨content_inj, fun h => by rw [h]⟩

/-! ## Clause 2: what one permission gives -/

theorem clause2 (it : Item) (pl : Place) (q : Right) (hk : it.kind ≠ .ownership) :
    rightOn it pl = some q ↔
      ((it.kind = .given ∨ it.kind = .lent) ∧ it.payload = .body (.right q) ∧
        pl = .part q.part) := by
  cases pl with
  | part p =>
    unfold rightOn
    have h1 : (it.kind == .ownership) = false := by simpa using hk
    simp only [h1, Bool.false_eq_true, ite_false]
    by_cases h2 : (it.kind == .given || it.kind == .lent) = true
    · rw [if_pos h2]
      have h2' : it.kind = .given ∨ it.kind = .lent := by simpa using h2
      simp only [h2', true_and]
      cases hp : it.payload with
      | names c u => simp
      | body b =>
        cases b with
        | right r =>
          by_cases h3 : r.part = p
          · subst h3
            simp only [beq_self_eq_true, ite_true, Option.some.injEq, Payload.body.injEq,
              Body.right.injEq, Place.part.injEq]
            constructor
            · rintro rfl; exact ⟨rfl, rfl⟩
            · rintro ⟨rfl, -⟩; rfl
          · have h4 : (r.part == p) = false := by simpa using h3
            simp only [h4, Bool.false_eq_true, ite_false, reduceCtorEq, false_iff,
              Payload.body.injEq, Body.right.injEq, Place.part.injEq, not_and]
            rintro rfl h; exact h3 h.symm
        | _ => simp
    · rw [if_neg h2]
      have : ¬ (it.kind = .given ∨ it.kind = .lent) := by simpa using h2
      simp [this]
  | _ => simp [rightOn]

/-! ## Clause 1: a give or a lend sits on its right's part, in a reached state -/

theorem meet_part (r x : Right) : (r.meet x).part = r.part := by
  rcases r with ⟨c, s, w, g⟩
  rcases x with ⟨d, s', w', g'⟩
  cases c <;> cases d <;>
    simp [Right.meet, Covers.meet, Covers.within, Right.part, Covers.partOf] <;> split <;>
    simp_all <;> grind

theorem fold_part {α : Type} {f : Right → α → Right} (hf : ∀ acc j, (f acc j).part = acc.part) :
    ∀ (l : List α) (init : Right), (l.foldl f init).part = init.part := by
  intro l
  induction l with
  | nil => intro init; rfl
  | cons j js ih => intro init; simp only [List.foldl_cons, ih, hf]

theorem narrowedTo_part (started : List Item) (it : Item) (r : Right) :
    (narrowedTo started it r).part = r.part := by
  unfold narrowedTo
  apply fold_part
  intro acc n
  split
  · exact meet_part _ _
  · rfl

theorem rightNow_place {started : List Item} {it : Item} {pl : Place} {s : Right}
    (h : rightNow started it pl = some s) : pl = .part s.part := by
  unfold rightNow at h
  obtain ⟨r, hr, hs⟩ := Option.map_eq_some_iff.1 h
  rw [← hs, fold_part]
  · rw [narrowedTo_part]; exact rightOn_part hr
  · intro acc j
    split
    · split
      · exact meet_part _ _
      · rfl
    · rfl

theorem cs_given : codeStarter Table.v5 .given (Table.v5.entry .given).startedBy = .give := by decide
theorem cs_lent : codeStarter Table.v5 .lent (Table.v5.entry .lent).startedBy = .lend := by decide

theorem start_part {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {st : Start} {outside : List Id} {roots : List (Id × Nat)}
    {q : Right}
    (h : starterOk Table.v5 a started sent ended now si st outside roots = true)
    (hk : st.kind = .given ∨ st.kind = .lent) (hp : st.payload = .body (.right q)) :
    a.place = .part q.part := by
  unfold starterOk at h
  rcases hk with hk | hk <;> rw [hk] at h
  · simp only [cs_given, hp] at h
    split at h
    · rename_i n r it s hhold hpay hit hs
      simp only [Payload.body.injEq, Body.right.injEq] at hpay
      subst hpay
      rw [hit] at hs
      simp only [Option.bind_some] at hs
      have hpl := rightNow_place hs
      simp only [Bool.and_eq_true] at h
      have hw := h.1.1.2
      unfold Right.within at hw
      simp only [Bool.and_eq_true, beq_iff_eq] at hw
      rw [hpl, hw.1.1.1.1]
    · simp at h
  · simp only [cs_lent, hp] at h
    split at h
    · rename_i r it s hpay hit hs
      simp only [Payload.body.injEq, Body.right.injEq] at hpay
      subst hpay
      rw [hit] at hs
      simp only [Option.bind_some] at hs
      have hpl := rightNow_place hs
      simp only [Bool.and_eq_true] at h
      have hw := h.1.1
      unfold Right.within at hw
      simp only [Bool.and_eq_true, beq_iff_eq] at hw
      rw [hpl, hw.1.1.1.1]
    all_goals first | (simp at h; done) | simp_all

def PartP (s : State) : Prop := ∀ it ∈ s.started, (it.kind = .given ∨ it.kind = .lent) →
  ∀ q, it.payload = .body (.right q) → it.place = .part q.part

theorem PartP_step (b : BaseRecord) (l : Line) (a : Act) (h : PartP l.state) :
    PartP (l.step Table.v5 b a).state := by
  rcases Line.step_state Table.v5 b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro it hit hk q hq
    rcases mem_take_started hit with hit | ⟨st, hst, hts, hpl, -, -⟩
    · exact h it hit hk q hq
    · have hsb := Backed_starts (judge_taken_backed hj) st hst
      have hso := startBacked_starterOk hsb
      subst hts
      rw [hpl]
      exact start_part hso hk hq

theorem PartP_reached : ∀ s, Reached Table.v5 s → PartP s :=
  Reached.reached_of_step (t := Table.v5) (P := PartP)
    (fun d _ it hn hk q hq => by
      simp only [Deploy.state, State.base3, List.mem_append, List.mem_map, List.mem_singleton,
        or_assoc] at hn
      rcases hn with ⟨_, -, rfl⟩ | rfl | ⟨_, -, rfl⟩ | ⟨_, -, rfl⟩ | ⟨_, -, rfl⟩ <;>
        simp_all [Item.ownership])
    (fun n hn => by cases hn)
    (fun b l a h => PartP_step b l a h)

theorem aPermissionIsOnOnePartAndGivesWhatItSays :
    Machine.Laws.aPermissionIsOnOnePartAndGivesWhatItSays :=
  ⟨fun s hs => PartP_reached s hs, clause2, exact_cover⟩

end Machine.Proofs.Ed3.E_Permissions2

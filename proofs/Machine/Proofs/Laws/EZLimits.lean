import Machine.Proofs.Laws.EZBasic
import Machine.LawsPairs

/-!
# Sections H, I and J of `Machine/Laws.lean`: reactions, beside the lines,
limits (laws 41 to 51)

The statements here that are proved by the shape of the step, and the history
that holds `oneCountAppliesToEveryParty` false.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Laws
open Machine Machine.Proofs

/-! ## H. Reactions -/

/-- The longest chain in force is at most each of its two numbers. -/
theorem lendMax_some {c : Nat} {p : Option Nat} {n : Nat} (h : lendMax (some c) p = some n) :
    n ≤ c ∧ ∀ m, p = some m → n ≤ m := by
  cases p with
  | none =>
    simp only [lendMax, Option.some.injEq] at h
    subst h
    exact ⟨Nat.le_refl _, fun m hm => by cases hm⟩
  | some m =>
    simp only [lendMax, Option.some.injEq] at h
    subst h
    exact ⟨Nat.min_le_left _ _, fun m' hm => by cases hm; exact Nat.min_le_right _ _⟩

/-- Law 44. -/
theorem aChainOfLendsHasAMaximum : Machine.Laws.aChainOfLendsHasAMaximum := by
  intro c base s a hj st hst hk
  obtain ⟨-, hb, -⟩ := judge_taken hj
  have hsb := (backed_parts hb).2.1 st hst
  have e1 : ((v3WithMaxChain c).entry st.kind).startedBy = .lend := by
    rcases hk with hk | hk <;> rw [hk] <;> rfl
  obtain ⟨it, r, q, h1, h2, -, -, -, -, -, -, h9⟩ := lend_src e1 hsb
  have hm : (v3WithMaxChain c).maxChain = some c := rfl
  rw [hm] at h9
  obtain ⟨n, hl⟩ : ∃ n,
      lendMax (some c) (signInsFor (v3WithMaxChain c) base s a).maxLends = some n := by
    cases (signInsFor (v3WithMaxChain c) base s a).maxLends <;> exact ⟨_, rfl⟩
  have hn := h9 n hl
  obtain ⟨g1, g2⟩ := lendMax_some hl
  refine ⟨it, find_mem h2, h1, by omega, fun m hpm => ?_⟩
  have := g2 m hpm
  omega

/-! ## I. Beside the lines -/

/-- Law 46. -/
theorem readingBytesNeedsSee : Machine.Laws.readingBytesNeedsSee := by
  intro ι w who hold b h
  unfold World.read at h
  cases hf : find w.line.state.started hold with
  | none => rw [hf] at h; cases h
  | some it =>
    rw [hf] at h
    simp only at h
    split at h
    · exact ⟨it, rfl, ‹_›⟩
    · cases h

/-- Laws 46, 47. -/
theorem aHoldIsMadeOnlyByUploading : Machine.Laws.aHoldIsMadeOnlyByUploading := by
  intro base s a hj st hst hk
  have hb := (backed_parts (judge_taken hj).2.1).2.1 st hst
  have e1 : (Table.v3.entry st.kind).startedBy = .upload := by rw [hk]; rfl
  simp only [startBacked, e1, Bool.and_eq_true] at hb
  obtain ⟨h1, h2⟩ := hb.2
  refine ⟨by simpa [show Table.v3.holdOfRoot = true from rfl] using h1, ?_⟩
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

/-- Law 46. -/
theorem bytesAreKeptOnlyForATakenUpload : Machine.Laws.bytesAreKeptOnlyForATakenUpload := by
  intro ι t base fold w x b hb
  simp only [World.step, List.mem_filter, List.mem_append] at hb
  rcases hb.1 with h | h
  · exact .inl h
  · right
    split at h
    · rename_i hans
      have hans : w.line.answer t base x.1 = .judged .taken := by simpa using hans
      simp only [List.mem_map, List.mem_filter, beq_iff_eq] at h
      obtain ⟨st, ⟨hst, hk⟩, rfl⟩ := h
      exact ⟨hans, rfl, st, hst, hk, rfl⟩
    · cases h

/-- Law 47. -/
theorem erasingOneHoldRemovesNoOther : Machine.Laws.erasingOneHoldRemovesNoOther := by
  intro ι t base fold w x b hb hn hx
  simp only [World.step, List.mem_filter, List.mem_append]
  refine ⟨.inl hb, ?_⟩
  rcases lineStep_cases t base w.line x.1 with h | ⟨-, -, h⟩
  · rw [h]; simpa using hn
  · rw [h, take_ended]; simp [hn, hx]

/-! ## J. Limits -/

/-- Law 49. -/
theorem anActOverTheCeilingIsRefused : Machine.Laws.anActOverTheCeilingIsRefused := by
  intro t base s a h hj
  have := (refuser_none_iff.1 (judge_taken hj).2.2).1
  omega

/-- The limit in force is one of its two numbers. -/
theorem limitInForce_some {l c : Option Nat} {n : Nat} (h : limitInForce l c = some n) :
    l = some n ∨ c = some n := by
  unfold limitInForce at h
  split at h
  · cases h
    rename_i x y
    by_cases hxy : x ≤ y
    · left; simp [Nat.min_eq_left hxy]
    · right; simp [Nat.min_eq_right (by omega : y ≤ x)]
  · cases h; left; rfl
  · right; exact h

/-- What a refusal in a limit's name says. -/
theorem refuser_limit {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat} {c : Code}
    (h : refuser a v o pol level c = some .limit) :
    ∃ n, limitInForce v.limit pol.cap = some n ∧ n < v.count + a.starts.length := by
  have e : refuser a v o pol level c =
      if c.maxAct < a.starts.length + a.ends.length + a.standsOn.length then some .code
      else if c.refuseEmpty && a.starts.isEmpty && a.ends.isEmpty then some .code
      else if c.eachStart && !oncePerSlot a then some .code
      else if !(checkedStates c a).all (lawfulState c) then some .code
      else if !addsOwners c a o pol then some .code
      else if o == .unmade && a.starts.any (fun st => st.kind == .lane) && !mayMake pol a then
        some .policy
      else if o == .closed && 1 ≤ level then some .close
      else if 2 ≤ level &&
          (match limitInForce v.limit pol.cap with
           | some n => n < v.count + a.starts.length
           | none => false) then some .limit
      else if 3 ≤ level && ruled a v pol c then some .rule
      else none := rfl
  cases hl : limitInForce v.limit pol.cap with
  | none =>
    exfalso
    rw [e, hl] at h
    revert h
    simp only [Bool.and_false, Bool.false_eq_true, ite_false]
    repeat' split
    all_goals simp
  | some n =>
    refine ⟨n, rfl, Classical.byContradiction fun hlt => ?_⟩
    rw [e, hl] at h
    revert h
    simp only [hlt, decide_false, Bool.and_false, Bool.false_eq_true, ite_false]
    repeat' split
    all_goals simp

/-- What a verdict that is a refusal by a refuser says. -/
theorem judge_refused {t : Table} {base : BaseRecord} {s : State} {a : Act} {w : Why}
    (hw : w ≠ .live ∧ w ≠ .backed ∧ w ≠ .code) (hj : judge t base s a = .refused w) :
    refuser a (viewOf t s a) (openFor t s) (base.at (judgingPoint t s a).base)
      (levelAt t s (judgingPoint t s a) a) t.code = some w := by
  have e : judge t base s a =
      if !liveWith t.staleInLive a s.started s.ended then .refused .live
      else if !Backed a s.started s.ended (judgingPoint t s a) (signInsFor t base s a) t then
        .refused (if placed t a s.started then .backed else .code)
      else
        match refuser a (viewOf t s a) (openFor t s) (base.at (judgingPoint t s a).base)
          (levelAt t s (judgingPoint t s a) a) t.code with
        | some w => .refused w
        | none => .taken := rfl
  rw [e] at hj
  split at hj
  · cases hj; exact absurd rfl hw.1
  split at hj
  · split at hj
    · cases hj; exact absurd rfl hw.2.1
    · cases hj; exact absurd rfl hw.2.2
  split at hj
  · rename_i w' hw'; cases hj; exact hw'
  · cases hj

/-- Laws 36, 50, 51. -/
theorem theCodeHoldsNoLifetimeTotal : Machine.Laws.theCodeHoldsNoLifetimeTotal := by
  intro base s a hj
  have hr := judge_refused (by simp) hj
  obtain ⟨n, hl, hn⟩ := refuser_limit hr
  exact ⟨n, hn, limitInForce_some hl⟩

/-! ## The false one -/

open Machine.Pairs Machine.LawsPairs in
/-- Laws 43, 44: **false of the core as it stands.** A lends D write on part 5,
which has a limit of 2. D's first two rows are taken and the record counts
them to D; her third row is taken too, though the two counted to her and the
one it starts are three. The judge counts D's rows to A, the root of the right
they were written under, and holds D against her own count, which stays at 0.
The history is `LawsPairs.lean`'s "break", run by the kernel. -/
theorem oneCountAppliesToEveryParty_false : ¬ Machine.Laws.oneCountAppliesToEveryParty := by
  intro h
  have := h b0 lane3 [limit2, lendW, rowIn 501 (me 4) 5 320 1, rowIn 502 (me 4) 5 320 2]
    (rowIn 503 (me 4) 5 320 3) 2 (by decide +kernel)
    ⟨_, List.mem_cons_self .., .inl rfl⟩ (by decide +kernel)
  revert this
  decide +kernel

end Machine.Proofs.Laws

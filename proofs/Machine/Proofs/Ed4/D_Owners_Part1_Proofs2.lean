import Machine.Contract
import Machine.Reached
import Machine.NextAct
import Machine.Laws.D_Owners
import Machine.Proofs.Ed4.Reached_Proofs
import Machine.Proofs.Ed4.Invariants
import Machine.Proofs.Ed4.D_Owners_Part1_Proofs

/-!
# D_Owners, part 1, tier 2 (run 5, on `Frozen: 28c5f962`)

`onlyAPersonIsAnOwner` (law 16): tier 1 proved it but for `hlock`, the sender
of an owner act taken while the deploy's lock is open. Closed here for the acts
the statement reads (those that start an ownership):

- sent with the deploy's outcome: the first owner's, by `Backed`'s sign-in test;
- sent through a way: no point of a reached base's record holds a way while the
  base's line has started none (`noWaysYet`, a new invariant of the base and its
  record), and the lock is open only then;
- sent by a reaction: an ownership sits on the fixed path, and at the base
  `mustSign` asks a key of a person there (`signFixed`), which a reaction has not.
-/

namespace Machine.Proofs.Ed4.D_Owners_Part12

open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed4.Reached
open Machine.Proofs.Ed4.D_Owners_Part1

/-! ## A new invariant: the base's record holds a way only after the base's line started one -/

/-- Every point of the base's record that holds a sign-in way comes after the base's
line started one (`started` keeps an ended way). -/
def noWaysYet (x : Line × BaseRecord) : Prop :=
  ∀ pol ∈ x.2, pol.ways ≠ [] → ∃ it ∈ x.1.state.started, it.kind = .signInWay

theorem policyOf_ways (s : State) (h : (policyOf s).ways ≠ []) :
    ∃ it ∈ s.started, it.kind = .signInWay := by
  obtain ⟨w, hw⟩ := List.exists_mem_of_ne_nil _ h
  simp only [policyOf, List.mem_filterMap, List.mem_filter, Bool.and_eq_true,
    beq_iff_eq] at hw
  obtain ⟨it, ⟨hit, hk, -⟩, -⟩ := hw
  exact ⟨it, hit, hk⟩

theorem started_step_sub (t : Table) (b : BaseRecord) (l : Line) (a : Act) :
    ∀ it ∈ l.state.started, it ∈ (l.step t b a).state.started := by
  intro it hit
  rcases Line.step_state t b l a with he | ⟨-, he⟩
  · rw [he]; exact hit
  · rw [he, take_started]; exact List.mem_append_left _ hit

private theorem ite_or {α : Type} (c : Prop) [Decidable c] (x y : α) :
    (if c then x else y) = x ∨ (if c then x else y) = y := by
  by_cases h : c <;> simp [h]

theorem baseStep_record' (t : Table) (x : Line × BaseRecord) (a : Act) :
    (baseStep t x a).2 = x.2 ++ [policyOf (baseStep t x a).1.state] ∨ (baseStep t x a).2 = x.2 := by
  unfold baseStep
  exact ite_or _ _ _

theorem noWaysYet_baseStep (t : Table) (x : Line × BaseRecord) (a : Act) (h : noWaysYet x) :
    noWaysYet (baseStep t x a) := by
  intro pol hpol hw
  obtain ⟨a', ha'⟩ := baseStep_line t x a
  have hsub := started_step_sub t x.2 x.1 a'
  rcases baseStep_record' t x a with he | he
  · rw [he] at hpol
    rcases List.mem_append.1 hpol with hp | hp
    · obtain ⟨it, hit, hk⟩ := h pol hp hw
      exact ⟨it, by rw [ha']; exact hsub it hit, hk⟩
    · rw [List.mem_singleton] at hp
      subst hp
      exact policyOf_ways _ hw
  · rw [he] at hpol
    obtain ⟨it, hit, hk⟩ := h pol hpol hw
    exact ⟨it, by rw [ha']; exact hsub it hit, hk⟩

theorem noWaysYet_run (t : Table) : ∀ (h : List Arrival) (w : Whole),
    noWaysYet w.base → noWaysYet (Whole.run t w h).base := by
  intro h
  induction h with
  | nil => intro w hw; exact hw
  | cons x rest ih =>
    intro w hw
    apply ih (w.step t x)
    cases x with
    | base a => exact noWaysYet_baseStep t w.base a hw
    | lane m a => exact hw

theorem noWaysYet_reached {t : Table} {b : BaseRecord} {l : Line} (h : ReachedBase t b l) :
    noWaysYet (l, b) := by
  obtain ⟨w, ⟨ns, hs, -, rfl⟩, hw⟩ := h
  rw [← hw]
  apply noWaysYet_run
  intro pol hpol hne
  simp only [Whole.empty, List.mem_singleton] at hpol
  subst hpol
  obtain ⟨it, hit, -⟩ := policyOf_ways _ hne
  cases hit

theorem at_mem_or (b : BaseRecord) (n : Nat) : b.at n ∈ b ∨ b.at n = {} := by
  unfold BaseRecord.at
  rw [List.getD_eq_getElem?_getD]
  cases hg : b[min n (b.length - 1)]? with
  | none => right; rfl
  | some p => left; exact List.mem_of_getElem? hg

/-! ## The sender of an owner act while the lock is open -/

theorem placed_ownership {t : Table} (hs : (t.entry .ownership).sits = .fixed) {a : Act}
    {started : List Item} (h : placed t a started = true) {st : Start} (hst : st ∈ a.starts)
    (hk : st.kind = .ownership) : a.place = .fixed := by
  simp only [placed, Bool.and_eq_true, List.all_eq_true] at h
  have := h.1 st hst
  rw [hk, hs] at this
  cases hp : a.place <;> simp_all [Sits.admits]

/-- Law 16 with laws 23, 31: while the deploy's lock is open, a taken act that starts
an ownership is sent by the base's first owner herself. (Contract: yes —
`judge_taken_backed`, `Backed_iff`, `Backed_signed_in`, `Line.step_state`.) -/
theorem sender_in_lock {b : BaseRecord} {l : Line} {a : Act} {p : Nat}
    (hn : nextActAt Table.v5 b l a) (hj : judge Table.v5 b l.state a = .taken)
    (hst : ∃ st ∈ (Table.v5.idsOf a).starts, st.kind = .ownership)
    (hd : l.state.deployOpen = true) (hf : l.state.firstOwner = some (.person p)) :
    a.sender.who = .person p := by
  have hB := judge_taken_backed hj
  have hBi := Backed_iff.1 hB
  have hdo := hd
  simp only [State.deployOpen, Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true',
    List.any_eq_false] at hdo
  obtain ⟨hline, hnoway⟩ := hdo
  have hsi_d : (siOf Table.v5 b l.state a).deployOpen = l.state.deployOpen := rfl
  have hsi_f : (siOf Table.v5 b l.state a).firstOwner = l.state.firstOwner := rfl
  have hsig := hBi.2.2.2.1
  rw [idsOf_sender] at hsig
  have hcau : Table.v5.causes = true := rfl
  cases hre : a.sender.who.isReaction with
  | true =>
    exfalso
    obtain ⟨st, hst, hk⟩ := hst
    have hpl := placed_ownership (t := Table.v5) rfl hBi.1 hst hk
    rw [idsOf_place] at hpl
    have hms := hBi.2.2.2.2.1
    have hsf : Table.v5.signFixed = true := rfl
    have hm : mustSign Table.v5 (Table.v5.idsOf a) l.state.started l.state.line = true := by
      simp [mustSign, hsf, idsOf_place, hpl, hline, unmade, isBase]
    rw [hm] at hms
    simp only [Bool.not_true, Bool.false_or] at hms
    unfold signed at hms
    rw [idsOf_sender] at hms
    cases hw : a.sender.who <;> rw [hw] at hre hms <;> simp_all [Party.isReaction]
  | false =>
    simp only [hcau, hre, Bool.true_and, Bool.false_or] at hsig
    cases hdep : a.sender.deploy with
    | true =>
      simp only [hdep, if_true, Bool.and_eq_true, Bool.or_eq_true, hsi_f, hf,
        Option.isNone_some, Bool.false_and, Bool.false_eq_true, false_or, beq_iff_eq,
        Option.some.injEq] at hsig
      exact hsig.2.symm
    | false =>
      exfalso
      simp only [hdep, Bool.false_eq_true, if_false, List.contains_iff_mem] at hsig
      have hne : (siOf Table.v5 b l.state a).ways ≠ [] := by
        intro h0; rw [h0] at hsig; cases hsig
      have hways : (siOf Table.v5 b l.state a).ways =
          (b.at (if Table.v5.signInAtJudging then (nowOf Table.v5 l.state a).base
            else (Table.v5.idsOf a).stamp.base)).ways := rfl
      rw [hways] at hne
      have hrb : ReachedBase Table.v5 b l := by
        rcases hn with ⟨h, -⟩ | ⟨h, -⟩
        · exact h
        · obtain ⟨n, hn'⟩ := aReachedLaneIsALane h
          rw [hn'] at hline; cases hline
      rcases at_mem_or b _ with hm | hm
      · obtain ⟨it, hit, hk⟩ := noWaysYet_reached hrb _ hm hne
        have := hnoway it hit
        simp [hk] at this
      · rw [hm] at hne; exact hne rfl

/-- **Law 16, proved (contract: yes).** Tier 1's proof with `hlock` given by
`sender_in_lock` for the acts the statement reads. -/
theorem onlyAPersonIsAnOwner : Machine.Laws.onlyAPersonIsAnOwner := by
  intro b l a hn hj st hst hk
  obtain ⟨st', hst', hk', hp', hh'⟩ := mem_idsOf_starts' Table.v5 a st hst
  have hown : ∃ s ∈ (Table.v5.idsOf a).starts, s.kind = .ownership := ⟨st', hst', hk'.trans hk⟩
  have hr := judge_taken_refusal hj
  unfold refusal at hr
  have hco := (refuser_none_iff.1 hr).1
  unfold codeObjects at hco
  have h5 := (Bool.or_eq_false_iff.1 hco).2
  simp only [Bool.not_eq_eq_eq_not, Bool.not_false, List.all_eq_true] at h5
  have h := h5 st' hst'
  rw [hk', hk] at h
  simp only [bne_self_eq_false, Bool.false_or] at h
  rw [hh'] at h
  cases hh : st.holder with
  | person p =>
    rw [hh] at h
    rw [polOf_v5] at h
    simp only [Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true', List.contains_iff_mem,
      List.any_eq_true, beq_iff_eq] at h
    refine ⟨p, rfl, ?_, fun hc => ?_⟩
    · rcases h.1 with h1 | ⟨h1, h1'⟩
      · exact .inl h1
      · exact .inr ⟨h1, h1', sender_in_lock hn hj hown h1 h1'⟩
    rcases h.2 with h2 | ⟨k, hkm, hk1⟩
    · exfalso
      rcases hc with hc | ⟨os, hos, hsig⟩
      · have hb := inBase_openFor hc
        rw [hb] at h2
        simp at h2
      · have hE : Table.v5.code.eachStart = true := rfl
        simp only [hE, if_true, Bool.or_eq_false_iff, List.any_eq_false] at h2
        exact h2.2 os (by rw [statesOf_idsOf]; exact hos) hsig
    · exact ⟨k.2, by rw [← hk1]; exact hkm⟩
  | _ => rw [hh] at h; cases h

end Machine.Proofs.Ed4.D_Owners_Part12

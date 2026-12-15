import Machine.Proofs.Ed3.B_Judging_Proofs

/-!
# Section B (judging, laws 5 to 9, 54, 59): stage 3, prove 2 (run 4)

Proved: `aTakenRowMeetsEveryRule` (through the contract: `judge_taken_backed`,
`judge_taken_live`, `judge_taken_refusal`, `refuser_none_iff`, `liveWith_iff`,
`startBacked_payloadOk`).
False on the frozen core, shown by `#eval` and not proved here:
`aTakenWriteIsWithinTheLimitInForce`, at a reached line of the base (`Break`
holds the history; its `_false` by `decide +kernel` ran out of memory).

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed3.B_Judging2
open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed3.B_Judging

/-! ## Helpers -/

theorem foldl_max_ge_acc : ∀ (l : List Nat) (acc : Nat), acc ≤ l.foldl max acc
  | [], _ => Nat.le_refl _
  | x :: xs, acc => Nat.le_trans (Nat.le_max_left acc x) (foldl_max_ge_acc xs (max acc x))

theorem foldl_max_ge_mem : ∀ (l : List Nat) (acc n : Nat), n ∈ l → n ≤ l.foldl max acc
  | [], _, _, h => by simp at h
  | x :: xs, acc, n, h => by
    rcases List.mem_cons.1 h with rfl | h
    · exact Nat.le_trans (Nat.le_max_right acc n) (foldl_max_ge_acc xs _)
    · exact foldl_max_ge_mem xs _ n h

theorem maxOf_ge {l : List Nat} {n : Nat} (h : n ∈ l) : n ≤ maxOf l :=
  foldl_max_ge_mem l 0 n h

/-- An act that starts a row with a row payload is at level at least 3, at any
point (C_StoredCode prove 1's lemma, copied). -/
theorem level_ge3 (t : Table) (hrow : (t.entry .row).level = .is 3) (s : State) (now : Stamp)
    (a : Act) (st : Start) (hst : st ∈ a.starts) (hk : st.kind = .row) (v : RowVal)
    (d : Option Nat) (b : Option Machine.Id) (hp : st.payload = .body (.row v d b)) :
    3 ≤ levelAt t s now a := by
  have hrs : restsOnSilence t a s.started s.sent now = false := by
    unfold restsOnSilence
    cases ho : ownerState s.started with
    | none => rfl
    | some p =>
      obtain ⟨i, os⟩ := p
      simp only
      unfold bySilence
      cases hss : startsState a with
      | none => rfl
      | some os' =>
        simp only
        have hl1 : (a.starts.length == 1) = false := by
          cases hl : a.starts with
          | nil => rw [hl] at hst; simp at hst
          | cons x xs =>
            cases xs with
            | nil =>
              rw [hl] at hst
              have hx : st = x := by simpa using hst
              subst hx
              simp [startsState, hl, hk] at hss
            | cons y ys => simp
        simp [hl1]
  have htm : timerOnShape s.started (contentOf a) = false := by
    obtain ⟨y, hy, hyk⟩ : ∃ y ∈ (contentOf a).starts, y.kind = .row :=
      ⟨bodyAll (Start.inAct a.id st), List.mem_map.2 ⟨st, hst, rfl⟩, hk⟩
    unfold timerOnShape
    cases ho : ownerState s.started with
    | none => rfl
    | some p =>
      obtain ⟨i, os⟩ := p
      cases hc : (contentOf a).starts with
      | nil => rfl
      | cons x xs =>
        cases xs with
        | nil =>
          rw [hc] at hy
          have hx : y = x := by simpa using hy
          subst hx
          simp [hyk]
        | cons _ _ => rfl
  have hlev : 3 ≤ a.level t s.started := by
    unfold Act.level
    apply maxOf_ge
    apply List.mem_append_left
    refine List.mem_map.2 ⟨st, hst, ?_⟩
    simp only [hk, hrow]
  unfold levelAt
  simp only [hrs, htm, Bool.and_false, Bool.or_false, Bool.false_eq_true, ↓reduceIte]
  exact hlev

/-- Each start of an act is, with a made id, a start of the act as the gate
reads it. -/
theorem madeStarts_with (x : ActId) : ∀ (sts : List Start) (i : Nat), ∀ st ∈ sts,
    ∃ k, ({ st with id := ⟨x, k⟩ } : Start) ∈ madeStarts x i sts := by
  intro sts
  induction sts with
  | nil => intro i st h; cases h
  | cons s0 rest ih =>
    intro i st h
    rcases List.mem_cons.1 h with rfl | h
    · exact ⟨i, List.mem_cons_self ..⟩
    · obtain ⟨k, hk⟩ := ih (i + 1) st h
      exact ⟨k, List.mem_cons_of_mem _ hk⟩

/-- A rule that objects to nothing without the rows objects to nothing with
them: given no rows, a rule that reads the part refuses (`bySee`); one that
does not read it says the same on any rows. -/
theorem objects_none_some {r : Rule} {st : Start} {rs : List Item}
    (h : r.objects true st none = false) : r.objects true st (some rs) = false := by
  unfold Rule.objects at h ⊢
  cases hq : st.payload with
  | names c u => rfl
  | body bd =>
    rw [hq] at h
    cases bd with
    | row v d bb =>
      simp only at h ⊢
      cases r with
      | valueAtMost n => simpa [Rule.actOnly, Rule.says] using h
      | rowsAtMost n => simp [Rule.actOnly, Rule.reads] at h
      | bigRowsAtMost over n =>
        simp only [Rule.actOnly, Rule.reads, hq, Bool.false_eq_true, ↓reduceIte, Bool.not_true,
          Bool.false_or] at h
        simp only [Rule.says]
        cases v <;> simp_all <;> intro _ <;> omega
      | stale m =>
        simp only [Rule.actOnly, Rule.reads, Bool.false_eq_true, ↓reduceIte, Bool.not_true,
          Bool.false_or, Bool.and_eq_false_iff] at h
        simp only [Rule.says]
        cases hr : st.replaces with
        | none => rfl
        | some x =>
          rw [hr] at h
          rcases h with h | h
          · simp at h
          · have : m = .never := by simpa using h
            subst this; rfl
    | _ => rfl

/-- The judge gives the rows only where a right the act names sees the part;
such a right stands (`liveWith`), so she may see the part. -/
theorem maySee_of_view {m : Stale} {a : Act} {s : State} {outside : List Machine.Id}
    {pl : Place}
    (hl : liveWith m a s.started s.ended outside = true)
    (h : (stood a s.started).any (fun it => (rightNow s.started it pl).any seesPart) = true) :
    maySee s a.sender.who pl = true := by
  obtain ⟨it, hit, hsee⟩ := List.any_eq_true.1 h
  unfold stood at hit
  obtain ⟨hit1, hh⟩ := List.mem_filter.1 hit
  obtain ⟨i, hi, hf⟩ := List.mem_filterMap.1 hit1
  have h4 := (liveWith_iff.mp hl).2.2.2.1 i hi
  have hmem : it ∈ s.started := List.mem_of_find?_eq_some hf
  have hid : it.id = i := by
    have := List.find?_some hf
    simpa using this
  have hst : stands s.started s.ended i = true := by
    rcases h4 with h4 | h4
    · simp [find] at h4
      exact absurd hid (h4.2 it hmem)
    · simp only [Bool.and_eq_true] at h4
      exact h4.1.1
  unfold maySee
  refine List.any_eq_true.2 ⟨it, hmem, ?_⟩
  simp only [Bool.and_eq_true]
  exact ⟨⟨hh, hsee⟩, by rw [hid]; exact hst⟩

/-! ## Laws 9, 13, 39 -/

theorem aTakenRowMeetsEveryRule : Machine.Laws.aTakenRowMeetsEveryRule := by
  intro b l a _ hj st hst hk
  obtain ⟨k, hmem⟩ := madeStarts_with a.id a.starts 0 st hst
  have hmem' : ({ st with id := ⟨a.id, k⟩ } : Start) ∈ (Table.v5.idsOf a).starts := by
    rw [idsOf_starts]; exact hmem
  have hB := judge_taken_backed hj
  have hp := startBacked_payloadOk (Backed_starts hB _ hmem')
  obtain ⟨v, d, bb, hpay⟩ : ∃ v d bb, st.payload = .body (.row v d bb) := by
    cases hq : st.payload with
    | names c u => simp [payloadOk, hk, hq] at hp
    | body bd =>
      cases bd with
      | row v d bb => exact ⟨v, d, bb, rfl⟩
      | _ => simp [payloadOk, hk, hq] at hp
  have h3 : 3 ≤ levelAt Table.v5 l.state (nowOf Table.v5 l.state a) (Table.v5.idsOf a) :=
    level_ge3 Table.v5 rfl l.state _ _ _ hmem' hk v d bb hpay
  have hr := judge_taken_refusal hj
  unfold refusal at hr
  have hro := (refuser_none_iff.mp hr).2.2.2.2
  have hany : (Table.v5.idsOf a).starts.any (fun st => st.kind == .row &&
      ((viewOf Table.v5 l.state (Table.v5.idsOf a) (polOf Table.v5 b l.state a).agents).rules.any
          (fun r => r.objects Table.v5.code.rulesBySee st
            (viewOf Table.v5 l.state (Table.v5.idsOf a) (polOf Table.v5 b l.state a).agents).rows) ||
        (polOf Table.v5 b l.state a).globalRules.any (fun r =>
          r.objects Table.v5.code.rulesBySee st
            (if Table.v5.code.globalByAct then none else
              (viewOf Table.v5 l.state (Table.v5.idsOf a)
                (polOf Table.v5 b l.state a).agents).rows)))) = false := by
    unfold ruleObjects at hro
    rw [Bool.and_eq_false_iff] at hro
    rcases hro with h | h
    · simp only [decide_eq_false_iff_not] at h; omega
    · exact h
  have hone := List.any_eq_false.1 hany _ hmem'
  simp only [hk, beq_self_eq_true, Bool.true_and, Bool.or_eq_true, List.any_eq_true] at hone
  have hpart : ∀ r ∈ (viewOf Table.v5 l.state (Table.v5.idsOf a)
      (polOf Table.v5 b l.state a).agents).rules,
      r.objects true st (viewOf Table.v5 l.state (Table.v5.idsOf a)
        (polOf Table.v5 b l.state a).agents).rows = false := by
    intro r hr
    apply Bool.eq_false_iff.2
    intro h'
    exact hone (Or.inl ⟨r, hr, h'⟩)
  have hglob : ∀ r ∈ (polOf Table.v5 b l.state a).globalRules,
      r.objects true st none = false := by
    intro r hr
    apply Bool.eq_false_iff.2
    intro h'
    exact hone (Or.inr ⟨r, hr, h'⟩)
  -- the rows the judge gives, against what she may see
  have htr : ∀ r : Rule,
      r.objects true st
        (viewOf Table.v5 l.state (Table.v5.idsOf a) (polOf Table.v5 b l.state a).agents).rows
        = false →
      r.objects true st (l.state.rowsFor a.sender.who a.place) = false := by
    intro r h
    simp only [viewOf, idsOf_place] at h
    split at h
    · rename_i hc
      have hms := maySee_of_view (judge_taken_live hj) hc
      rw [idsOf_sender] at hms
      simp only [State.rowsFor, hms, if_true]
      exact h
    · unfold State.rowsFor
      split
      · exact objects_none_some h
      · exact h
  have hpart' : ∀ r ∈ rulesOf Table.v5 l.state a.place,
      r.objects true st (l.state.rowsFor a.sender.who a.place) = false := by
    intro r hm
    apply htr
    exact hpart r (by simpa [viewOf, idsOf_place] using hm)
  have hrs : ∀ it ∈ l.state.started, ∀ r, it.kind = .rule → it.place = a.place →
      isLatest l.state.started it = true → it.payload = .body (.rule r) →
      r ∈ (l.state.started.filter (fun it =>
        it.kind == .rule && it.place == a.place && isLatest l.state.started it)).filterMap
          ruleOf := by
    intro it hit r h1 h2 h3 h4
    refine List.mem_filterMap.2 ⟨it, List.mem_filter.2 ⟨hit, by simp [h1, h2, h3]⟩, ?_⟩
    simp [ruleOf, h4]
  refine ⟨fun it hit r h1 h2 h3' h4 => ?_, fun hns => ?_, fun r hr' => ?_⟩
  · apply hpart'
    dsimp only [rulesOf]
    split
    · exact List.mem_append_left _ (hrs it hit r h1 h2 h3' h4)
    · exact hrs it hit r h1 h2 h3' h4
  · apply hpart'
    dsimp only [rulesOf]
    have hany2 : ((l.state.started.filter (fun it =>
        it.kind == .rule && it.place == a.place && isLatest l.state.started it)).filterMap
          ruleOf).any Rule.isStale = false := by
      rw [List.any_eq_false]
      intro r hr
      obtain ⟨it, hit, hro⟩ := List.mem_filterMap.1 hr
      obtain ⟨hit, hc⟩ := List.mem_filter.1 hit
      simp only [Bool.and_eq_true, beq_iff_eq] at hc
      have hp : it.payload = .body (.rule r) := by
        unfold ruleOf at hro
        split at hro
        · rename_i r' hp; cases hro; exact hp
        · cases hro
      simp [hns it hit r hc.1.1 hc.1.2 hc.2 hp]
    simp only [show Table.v5.staleIsARule = true from rfl, hany2, Bool.not_false, Bool.and_self,
      ite_true]
    exact List.mem_append_right _ (List.mem_singleton.2 rfl)
  · rw [policyFor_eq] at hr'
    exact hglob r hr'

end Machine.Proofs.Ed3.B_Judging2

/-! ## Laws 9, 19, 43, 50: false at a reached line of the base -/

namespace Machine.Proofs.Ed3.B_Judging2.Break
open Machine Machine.Laws Machine.LawsPairs.B4

/-- Person 1 lends her ownership's right on part 5 of the base to agent
⟨4, 9⟩, which the base keeps for nobody yet. -/
def bLend : Act :=
  { id := aid (pers 1) 61, sender := pers 1, place := .part 5,
    starts := [{ id := mid (pers 1) 61, kind := .lent, holder := .agent ⟨4, 9⟩,
                 payload := .body (.right full), src := some 101, hangs := true }],
    standsOn := [101] }
/-- Person 1 gives person 4 the right on part 5 of the base. -/
def bGive4 : Act := bGive (pers 1) 64 101 (.person 4) full
/-- The agent writes a row on its lend: counted to the agent itself. -/
def bRowA : Act := bRow ag 62 [mid (pers 1) 61]
/-- Person 4 records agent ⟨4, 9⟩ as hers: the base's policy changes, and a
point is added. -/
def bRec : Act :=
  { id := aid (pers 4 7 (some 44)) 63, sender := pers 4 7 (some 44), place := .person 4,
    starts := [{ id := mid (pers 4 7 (some 44)) 63, kind := .agentOf, holder := .agent ⟨4, 9⟩,
                 payload := .body .none }] }
/-- A limit of 1 on part 5 of the base. -/
def bLim : Act := bControl (pers 1) 60 101 5 .limit (.num 1)
def hB : List Arrival :=
  [.base (addKey 4 40 44), .base bLend, .base bGive4, .base bRowA, .base bRec, .base bLim]
/-- Person 4's first row in part 5 of the base, stamped at its own position. -/
def row4 : Act := { bRow (pers 4) 65 [mid (pers 1) 64] with stamp := { base := 3 } }

/-- A reached line of the base, from a history of the whole. -/
theorem reachedBaseOf (h : List Arrival)
    (hok : Whole.pointsExist Table.v5 (Whole.begin bD [5]) h = true) :
    ReachedBase Table.v5 (baseOf h) (wOf h).base.1 :=
  ⟨wOf h, ⟨bD, [5], h, by decide +kernel, hok, rfl⟩, rfl⟩

/-! The core takes person 4's row (`countFor` is 0); the statement counts the
agent's row to her, because it reads the base's record at that row's point (2)
in the longer record, where the point now holds the policy after `bRec`:
1 + 1 > 1. Shown by `#eval` in `.lake/scratch/B_Judging/p2base.lean`; the
theorem `aTakenWriteIsWithinTheLimitInForce_false` by `decide +kernel` on this
history was killed for memory (exit 137) and is left to a later session. -/

end Machine.Proofs.Ed3.B_Judging2.Break

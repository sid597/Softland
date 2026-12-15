import Machine.Laws.D_Owners
import Machine.Proofs.Ed3.Reached_Proofs

/-!
# D_Owners, part 2 (laws 19, 20): proofs against the frozen core af839ec6

Run 4, stage 3, step 4, tier 1. See `R4/sections/D_Owners_Part2-prove1.md`.
-/

namespace Machine.Proofs.Ed3.DOwnersPart2

open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed3.Reached

/-! ## The act as the gate reads it -/

theorem mem_madeStarts : ∀ (x : ActId) (n : Nat) (l : List Start) {st : Start},
    st ∈ madeStarts x n l → ∃ st0 ∈ l, st.kind = st0.kind
  | _, _, [], _, h => by cases h
  | x, n, y :: rest, st, h => by
    simp only [madeStarts, List.mem_cons] at h
    rcases h with rfl | h
    · exact ⟨y, List.mem_cons_self .., rfl⟩
    · obtain ⟨z, hz, hk⟩ := mem_madeStarts x (n + 1) rest h
      exact ⟨z, List.mem_cons_of_mem _ hz, hk⟩

theorem madeStarts_mem : ∀ (x : ActId) (n : Nat) (l : List Start) {st0 : Start},
    st0 ∈ l → ∃ st ∈ madeStarts x n l, st.kind = st0.kind
  | _, _, [], _, h => by cases h
  | x, n, y :: rest, st0, h => by
    simp only [madeStarts, List.mem_cons]
    rcases List.mem_cons.1 h with rfl | h
    · exact ⟨_, Or.inl rfl, rfl⟩
    · obtain ⟨z, hz, hk⟩ := madeStarts_mem x (n + 1) rest h
      exact ⟨z, Or.inr hz, hk⟩

theorem mem_idsOf_starts {t : Table} {a : Act} {st : Start} (h : st ∈ (t.idsOf a).starts) :
    ∃ st0 ∈ a.starts, st.kind = st0.kind := by
  unfold Table.idsOf at h
  split at h
  · exact mem_madeStarts _ _ _ h
  · exact ⟨st, h, rfl⟩

theorem mem_starts_idsOf {t : Table} {a : Act} {st0 : Start} (h : st0 ∈ a.starts) :
    ∃ st ∈ (t.idsOf a).starts, st.kind = st0.kind := by
  unfold Table.idsOf
  split
  · exact madeStarts_mem _ _ _ h
  · exact ⟨st0, h, rfl⟩

/-! ## Law 20: what only takes away is at level 0 -/

theorem foldl_max_le : ∀ (ns : List Nat) (m k : Nat), m ≤ k → (∀ n ∈ ns, n ≤ k) →
    ns.foldl max m ≤ k
  | [], _, _, hm, _ => hm
  | n :: ns, m, k, hm, h => by
    rw [List.foldl_cons]
    exact foldl_max_le ns _ k (Nat.max_le.2 ⟨hm, h n (List.mem_cons_self ..)⟩)
      (fun x hx => h x (List.mem_cons_of_mem _ hx))

theorem maxOf_le {ns : List Nat} {k : Nat} (h : ∀ n ∈ ns, n ≤ k) : maxOf ns ≤ k :=
  foldl_max_le ns 0 k (Nat.zero_le _) h

theorem endsFreely_endLevel {k : Kind} (h : k.endsFreely = true) :
    (Table.v5.entry k).endLevel = 0 := by
  revert h; cases k <;> decide

theorem endLevel_free {started : List Item} {e : Id}
    (h : ∃ it, find started e = some it ∧ it.kind.endsFreely = true) :
    endLevel Table.v5 started e = 0 := by
  obtain ⟨it, hf, hk⟩ := h
  unfold endLevel
  rw [hf]
  simp only [hk, ite_true]
  exact endsFreely_endLevel hk

/-- Laws 19, 20, 21. Through the contract: no (it unfolds `Act.level` and
`contentLevel` only). -/
theorem whatOnlyTakesAwayIsAtLevelZero : Machine.Laws.whatOnlyTakesAwayIsAtLevelZero := by
  intro s now a hs he
  have hl : a.level Table.v5 s.started = 0 := by
    refine Nat.le_zero.1 (maxOf_le fun n hn => ?_)
    rcases List.mem_append.1 hn with hn | hn
    · obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hn
      rcases hs st hst with hk | hk | ⟨hk, c, u, hp, hc, hne, hce⟩
      · rw [show (Table.v5.entry st.kind).level = .is 0 by rw [hk]; rfl]; exact Nat.le_refl 0
      · rw [show (Table.v5.entry st.kind).level = .is 0 by rw [hk]; rfl]; exact Nat.le_refl 0
      · rw [show (Table.v5.entry st.kind).level = .named by rw [hk]; rfl, hp]
        simp only
        unfold contentLevel
        split
        · exact Nat.le_refl _
        · split
          · rename_i _ h2
            simp only [Bool.and_eq_true, List.isEmpty_iff] at h2
            exact absurd h2.2 hne
          · refine maxOf_le fun m hm => ?_
            rw [hc, List.map_nil, List.nil_append] at hm
            obtain ⟨e, he', rfl⟩ := List.mem_map.1 hm
            rw [endLevel_free (hce e he')]; exact Nat.le_refl 0
    · obtain ⟨e, he', rfl⟩ := List.mem_map.1 hn
      rw [endLevel_free (he e he')]; exact Nat.le_refl 0
  refine ⟨hl, ?_⟩
  have := levelAt_le Table.v5 s now a
  omega

/-! ## Placing: what sits where -/

theorem placed_sits {t : Table} {a : Act} {started : List Item} (h : placed t a started = true)
    {st : Start} (hst : st ∈ a.starts) (hk : st.kind ≠ .lent ∧ st.kind ≠ .release) :
    (t.entry st.kind).sits.admits a.place = true := by
  simp only [placed, Bool.and_eq_true, List.all_eq_true] at h
  have := (h.1 st hst).1
  have h1 : (st.kind == .lent) = false := by simpa using hk.1
  have h2 : (st.kind == .release) = false := by simpa using hk.2
  have h3 := this.1
  simpa [h1, h2] using h3

theorem no_row_in_fixed {t : Table} (hs : (t.entry .row).sits = .part) {a : Act}
    {started : List Item} (h : placed t a started = true) (hfix : a.place = .fixed)
    {st : Start} (hst : st ∈ a.starts) : st.kind ≠ .row := by
  intro hk
  have := placed_sits h hst (by rw [hk]; exact ⟨by decide, by decide⟩)
  rw [hk, hs, hfix] at this
  cases this

/-! ## Law 19: the limit -/

theorem le_maxOf {ns : List Nat} {k : Nat} (hk : 0 < k) (h : k ≤ maxOf ns) :
    ∃ n ∈ ns, k ≤ n := by
  refine Classical.byContradiction fun hn => ?_
  have h' : ∀ n ∈ ns, n ≤ k - 1 := fun n hn' => by
    have h3 : ¬ k ≤ n := fun hh => hn ⟨n, hn', hh⟩
    omega
  have := maxOf_le h'
  omega

theorem entry_endLevel_le (k : Kind) : (Table.v5.entry k).endLevel ≤ 1 := by
  cases k <;> decide

theorem endLevel_le_one (started : List Item) (e : Id) : endLevel Table.v5 started e ≤ 1 := by
  unfold endLevel
  cases hf : find started e with
  | none => exact Nat.le_refl _
  | some it =>
    simp only
    split
    · exact entry_endLevel_le _
    · have := entry_endLevel_le it.kind
      omega

theorem level_small (k : Kind) :
    k = .row ∨ k = .given ∨ k = .lent ∨ k = .release ∨ k = .hold ∨
      (Table.v5.entry k).level = .is 0 ∨ (Table.v5.entry k).level = .is 1 ∨
      k = .voice := by
  cases k <;> decide

theorem refuser_limit_parts {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat}
    (h : limitObjects a v pol level = true) :
    2 ≤ level ∧ ∃ n, a.place = .part n := by
  unfold limitObjects at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  refine ⟨h.1.1, ?_⟩
  cases hp : a.place <;> simp [hp] at h
  exact ⟨_, rfl⟩

/-- Law 19. "A lane limit applies only to ordinary writes into parts and to the
giving of permissions." Through the contract: yes (`judge_refused_limit_iff`,
`refuser_limit_iff`, `Backed_placed`, `startBacked_iff`). -/
theorem aLimitAppliesOnlyToWritesAndGives : Machine.Laws.aLimitAppliesOnlyToWritesAndGives := by
  intro b l a _ hj
  rw [judge_refused_limit_iff] at hj
  obtain ⟨-, hB, hr⟩ := hj
  have hBk : Backed (Table.v5.idsOf a) l.state.started l.state.sent l.state.ended
      (nowOf Table.v5 l.state a) (siOf Table.v5 b l.state a) Table.v5
      (outsideOf Table.v5 b l.state a) (rootsOf Table.v5 b l.state a) = true := hB
  unfold refusal at hr
  obtain ⟨-, -, -, hl⟩ := refuser_limit_iff.1 hr
  obtain ⟨h2, n, hn⟩ := refuser_limit_parts (o := openFor Table.v5 l.state) hl
  have hlev : 2 ≤ (Table.v5.idsOf a).level Table.v5 l.state.started :=
    Nat.le_trans h2 (levelAt_le _ _ _ _)
  have hplace : (Table.v5.idsOf a).place = .part n := by rw [idsOf_place]; exact hn
  have hpl := Backed_placed hBk
  refine ⟨⟨n, hn⟩, ?_⟩
  unfold Act.level at hlev
  obtain ⟨m, hm, hm2⟩ := le_maxOf (by omega) hlev
  rcases List.mem_append.1 hm with hm | hm
  · obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hm
    -- the kind of this start
    have hk := level_small st.kind
    obtain ⟨st0, hst0, hk0⟩ := mem_idsOf_starts hst
    rcases hk with hk | hk | hk | hk | hk | hk | hk | hk
    · exact ⟨st0, hst0, Or.inl (hk0 ▸ hk)⟩
    · exact ⟨st0, hst0, Or.inr (Or.inl (hk0 ▸ hk))⟩
    · exact ⟨st0, hst0, Or.inr (Or.inr (Or.inl (hk0 ▸ hk)))⟩
    · exact ⟨st0, hst0, Or.inr (Or.inr (Or.inr (hk0 ▸ hk)))⟩
    · -- a hold: its upload is backed by a row of the same act
      have hsb := startBacked_iff.1 (Backed_starts hBk st hst)
      have hso := hsb.2.2.2.2
      unfold starterOk at hso
      have hcs : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .upload := by
        rw [hk]; decide
      simp only [hcs] at hso
      simp only [Bool.and_eq_true] at hso
      obtain ⟨hhr, -⟩ := hso
      obtain ⟨x, hx⟩ := Option.isSome_iff_exists.1 hhr
      unfold holdRow at hx
      obtain ⟨r, -, hfx⟩ := Option.bind_eq_some_iff.1 hx
      have hxm := List.mem_of_find?_eq_some hfx
      have hxk := List.find?_some hfx
      simp only [Bool.and_eq_true, beq_iff_eq] at hxk
      obtain ⟨x0, hx0, hxk0⟩ := mem_idsOf_starts hxm
      exact ⟨x0, hx0, Or.inl (hxk0 ▸ hxk.1.1)⟩
    · rw [hk] at hm2; simp at hm2
    · rw [hk] at hm2; simp at hm2
    · -- a voice: it sits on the fixed path, not in a part
      exfalso
      have := placed_sits hpl hst (by rw [hk]; exact ⟨by decide, by decide⟩)
      rw [hk, hplace] at this
      rw [show (Table.v5.entry Kind.voice).sits = .fixed from rfl] at this
      cases this
  · obtain ⟨e, he, rfl⟩ := List.mem_map.1 hm
    have := endLevel_le_one l.state.started e
    omega

/-! ## Laws 19, 55: only the making of a lane is judged by the policy -/

theorem openFor_unmade {t : Table} {s : State} (h : openFor t s = .unmade) :
    unmade s.started = true := by
  unfold openFor at h
  split at h
  · rename_i hc
    simp only [Bool.and_eq_true] at hc
    exact hc.2
  · unfold openOf at h
    split at h
    · cases h
    · split at h <;> cases h

theorem refuser_congr_pol (a : Act) (v : View) (o : Open) (P : Policy) (c : Option Nat)
    (g : List Rule) (lb : Bool) (level : Nat) (code : Code) (hfix : a.place = .fixed)
    (hlane : (o == .unmade && a.starts.any (fun st => st.kind == .lane)) = false)
    (hrow : ∀ st ∈ a.starts, st.kind ≠ .row) :
    refuser a v o { P with cap := c, globalRules := g, lanesByRight := lb } level code =
      refuser a v o P level code := by
  rw [refuser_eq, refuser_eq]
  have h1 : codeObjects a o { P with cap := c, globalRules := g, lanesByRight := lb } code =
      codeObjects a o P code := rfl
  have h2 : policyObjects a o { P with cap := c, globalRules := g, lanesByRight := lb } = false := by
    unfold policyObjects
    cases hh : (o == .unmade && a.starts.any (fun st => st.kind == .lane)) <;>
      simp_all
  have h2' : policyObjects a o P = false := by
    unfold policyObjects
    cases hh : (o == .unmade && a.starts.any (fun st => st.kind == .lane)) <;>
      simp_all
  have h4 : limitObjects a v { P with cap := c, globalRules := g, lanesByRight := lb } level =
      limitObjects a v P level := by
    unfold limitObjects; rw [hfix]; simp
  have h5 : ruleObjects a v { P with cap := c, globalRules := g, lanesByRight := lb } level code =
      ruleObjects a v P level code := by
    unfold ruleObjects
    have : a.starts.any (fun st => st.kind == .row &&
        (v.rules.any (fun r => r.objects code.rulesBySee st v.rows) ||
          ({ P with cap := c, globalRules := g, lanesByRight := lb } : Policy).globalRules.any
            (fun r => r.objects code.rulesBySee st (if code.globalByAct then none else v.rows)))) =
        false := by
      simp only [List.any_eq_false, Bool.and_eq_true]
      intro st hst h
      exact hrow st hst (by simpa using h.1)
    have h' : a.starts.any (fun st => st.kind == .row &&
        (v.rules.any (fun r => r.objects code.rulesBySee st v.rows) ||
          P.globalRules.any
            (fun r => r.objects code.rulesBySee st (if code.globalByAct then none else v.rows)))) =
        false := by
      simp only [List.any_eq_false, Bool.and_eq_true]
      intro st hst h
      exact hrow st hst (by simpa using h.1)
    rw [this, h']
  rw [h1, h2, h2', h4, h5]

/-- Laws 19, 55. Through the contract: yes (`judge_refused_policy_iff`,
`refuser_policy_iff`; for the second half `judge_eq`, `Backed_placed`). -/
theorem onlyTheMakingOfALaneIsJudgedByThePolicy :
    Machine.Laws.onlyTheMakingOfALaneIsJudgedByThePolicy := by
  refine ⟨?_, ?_⟩
  · intro b l a _ hj
    rw [judge_refused_policy_iff] at hj
    obtain ⟨-, -, hr⟩ := hj
    unfold refusal at hr
    obtain ⟨-, hp⟩ := refuser_policy_iff.1 hr
    unfold policyObjects at hp
    simp only [Bool.and_eq_true, beq_iff_eq, List.any_eq_true] at hp
    obtain ⟨⟨ho, st, hst, hk⟩, -⟩ := hp
    obtain ⟨st0, hst0, hk0⟩ := mem_idsOf_starts hst
    exact ⟨openFor_unmade ho, st0, hst0, hk0 ▸ hk⟩
  · intro base base' s a hfix hnot hb
    have hlane : (openFor Table.v5 s == .unmade &&
        (Table.v5.idsOf a).starts.any (fun st => st.kind == .lane)) = false := by
      cases hl : (openFor Table.v5 s == .unmade &&
          (Table.v5.idsOf a).starts.any (fun st => st.kind == .lane))
      · rfl
      · simp only [Bool.and_eq_true, beq_iff_eq, List.any_eq_true] at hl
        obtain ⟨ho, st, hst, hk⟩ := hl
        obtain ⟨st0, hst0, hk0⟩ := mem_idsOf_starts hst
        exact absurd ⟨openFor_unmade ho, st0, hst0, hk0 ▸ hk⟩ hnot
    have e_pol : ∃ c g l, polOf Table.v5 base' s a =
        { polOf Table.v5 base s a with cap := c, globalRules := g, lanesByRight := l } :=
      hb _
    have e_si : siOf Table.v5 base' s a = siOf Table.v5 base s a := by
      unfold siOf
      obtain ⟨c, g, l, h⟩ := hb (if Table.v5.signInAtJudging then (nowOf Table.v5 s a).base
        else (Table.v5.idsOf a).stamp.base)
      rw [h]
    have e_roots : rootsOf Table.v5 base' s a = rootsOf Table.v5 base s a := by
      unfold rootsOf
      obtain ⟨c, g, l, h⟩ := e_pol
      rw [h]; rfl
    have e_out : outsideOf Table.v5 base' s a = outsideOf Table.v5 base s a := by
      unfold outsideOf; rw [e_roots]
    have e_live : refusedLive Table.v5 base' s a = refusedLive Table.v5 base s a := by
      unfold refusedLive; rw [e_out]
    have e_back : backedOk Table.v5 base' s a = backedOk Table.v5 base s a := by
      unfold backedOk; rw [e_si, e_out, e_roots]
    rw [judge_eq, judge_eq, e_live, e_back]
    by_cases hB : backedOk Table.v5 base s a = true
    · have hpl : placed Table.v5 (Table.v5.idsOf a) s.started = true := Backed_placed hB
      have hfix' : (Table.v5.idsOf a).place = .fixed := by rw [idsOf_place]; exact hfix
      have hrow : ∀ st ∈ (Table.v5.idsOf a).starts, st.kind ≠ .row :=
        fun st hst => no_row_in_fixed rfl hpl hfix' hst
      have : refusal Table.v5 base' s a = refusal Table.v5 base s a := by
        obtain ⟨c, g, l, h⟩ := e_pol
        unfold refusal
        rw [h]
        exact refuser_congr_pol _ _ _ _ c g l _ _ hfix' hlane hrow
      rw [this]
    · simp only [Bool.not_eq_true] at hB ⊢
      simp [hB]

/-! ## Law 20: the base never closes; a closed lane stays closed -/

/-- A lane item is started only by a making act, on a line not made yet, and
by one lane start only. Through the contract. -/
theorem lane_start_making {base : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v5 base s a = .taken) {st : Start}
    (hst : st ∈ (Table.v5.idsOf a).starts) (hk : st.kind = .lane) :
    unmade s.started = true ∧
      ((Table.v5.idsOf a).starts.filter (fun x => x.kind == .lane)).length = 1 := by
  have hsb := startBacked_iff.1 (Backed_starts (judge_taken_backed hj) st hst)
  have hso := hsb.2.2.2.2
  have hcs : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .making := by
    rw [hk]; decide
  rw [starterOk_making hcs] at hso
  simp only [Bool.and_eq_true, makes, beq_iff_eq] at hso
  exact ⟨hso.1.1.1.2, hso.1.2⟩

/-- A taken act on a line that is made starts no lane item. -/
theorem taken_no_lane {base : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v5 base s a = .taken) (hm : unmade s.started = false) {st : Start}
    (hst : st ∈ (Table.v5.idsOf a).starts) : st.kind ≠ .lane := by
  intro hk
  have := (lane_start_making hj hst hk).1
  simp [hm] at this

theorem take_kind {s : State} {a : Act} {now : Stamp} {root : Party} {it : Item}
    (h : it ∈ (s.take a now root).started) :
    it ∈ s.started ∨ ∃ st ∈ a.starts, st.kind = it.kind := by
  rcases mem_take_started h with h | ⟨st, hst, hts, -⟩
  · exact .inl h
  · exact .inr ⟨st, hst, by rw [← hts]⟩

theorem openOf_closed_take {s : State} {a : Act} {now : Stamp} {root : Party}
    (h : openOf s = .closed) : openOf (s.take a now root) = .closed := by
  unfold openOf at h ⊢
  cases hf : s.started.find? (fun it => it.kind == .lane) with
  | none => rw [hf] at h; cases h
  | some it =>
    rw [hf] at h
    have hcont : s.ended.contains it.id = true := by
      revert h; split <;> simp_all
    have hm : it.id ∈ s.ended := by simpa using hcont
    rw [take_started, List.find?_append, hf]
    simp [take_ended, hm]

theorem foldl_step_inv {t : Table} {base : BaseRecord} {Q : State → Prop}
    (hstep : ∀ (l : Line) (a : Act), Q l.state → Q (l.step t base a).state) :
    ∀ (h : List Act) (l : Line), Q l.state → Q (h.foldl (Line.step t base) l).state
  | [], _, hq => hq
  | a :: rest, l, hq => foldl_step_inv hstep rest _ (hstep l a hq)

/-- Law 20, first half: of every table, every state, every history. Through
the contract: yes (`Line.step_state`, `take_started`). -/
theorem closed_stays (t : Table) (base : BaseRecord) (s : State) (h : List Act)
    (hc : openOf s = .closed) : openOf (run t base s h).state = .closed := by
  refine foldl_step_inv (Q := fun st => openOf st = .closed) (fun l a hq => ?_) h ⟨s, []⟩ hc
  rcases Line.step_state t base l a with e | ⟨-, e⟩
  · rw [e]; exact hq
  · rw [e]; exact openOf_closed_take hq

/-- At most one lane item, in every reached state. -/
def AtMostOneLane (s : State) : Prop :=
  (s.started.filter (fun it => it.kind == .lane)).length ≤ 1

theorem take_lane_count (s : State) (a : Act) (now : Stamp) (root : Party) :
    ((s.take a now root).started.filter (fun it => it.kind == .lane)).length =
      (s.started.filter (fun it => it.kind == .lane)).length +
        (a.starts.filter (fun x => x.kind == .lane)).length := by
  rw [take_started, List.filter_append, List.length_append, List.filter_map, List.length_map]
  rfl

theorem atMostOneLane_step (b : BaseRecord) (l : Line) (a : Act) (h : AtMostOneLane l.state) :
    AtMostOneLane (l.step Table.v5 b a).state := by
  rcases Line.step_state Table.v5 b l a with e | ⟨hj, e⟩
  · rw [e]; exact h
  · rw [e]
    unfold AtMostOneLane at *
    rw [take_lane_count]
    by_cases hx : ∃ x ∈ (Table.v5.idsOf a).starts, x.kind = .lane
    · obtain ⟨x, hx, hk⟩ := hx
      obtain ⟨hu, hl⟩ := lane_start_making hj hx hk
      have h0 : (l.state.started.filter (fun it => it.kind == .lane)).length = 0 := by
        rw [List.length_eq_zero_iff, List.filter_eq_nil_iff]
        intro it hit hk'
        simp only [unmade, Bool.not_eq_true', List.any_eq_false] at hu
        have := hu it hit
        simp at this
        exact absurd (by simpa using hk') this.1
      omega
    · have h0 : ((Table.v5.idsOf a).starts.filter (fun x => x.kind == .lane)).length = 0 := by
        rw [List.length_eq_zero_iff, List.filter_eq_nil_iff]
        intro x hx' hk
        exact hx ⟨x, hx', by simpa using hk⟩
      omega

theorem deploy_noLane {d : Deploy} :
    (d.state.started.filter (fun it => it.kind == .lane)).length = 0 := by
  rw [List.length_eq_zero_iff, List.filter_eq_nil_iff]
  intro it hit hk
  simp only [Deploy.state, State.base3, List.mem_append, List.mem_map, List.mem_singleton,
    or_assoc] at hit
  rcases hit with ⟨_, -, rfl⟩ | rfl | ⟨_, -, rfl⟩ | ⟨_, -, rfl⟩ | ⟨_, -, rfl⟩ <;>
    simp_all [Item.ownership]

theorem atMostOneLane_reached : ∀ s, Reached Table.v5 s → AtMostOneLane s :=
  reached_of_step (P := AtMostOneLane)
    (fun _ _ => by unfold AtMostOneLane; rw [deploy_noLane]; omega)
    (by unfold AtMostOneLane; simp)
    atMostOneLane_step

theorem eq_of_filter_le_one {α : Type} {p : α → Bool} {l : List α}
    (h : (l.filter p).length ≤ 1) {x y : α} (hx : x ∈ l) (hy : y ∈ l) (px : p x = true)
    (py : p y = true) : x = y := by
  have hx' : x ∈ l.filter p := List.mem_filter.2 ⟨hx, px⟩
  have hy' : y ∈ l.filter p := List.mem_filter.2 ⟨hy, py⟩
  generalize l.filter p = m at h hx' hy'
  match m, h, hx', hy' with
  | [], _, hx', _ => cases hx'
  | [z], _, hx', hy' =>
    simp only [List.mem_singleton] at hx' hy'
    rw [hx', hy']
  | _ :: _ :: _, h, _, _ => simp at h

theorem unmade_false_take {s : State} {a : Act} {now : Stamp} {root : Party}
    (h : unmade s.started = false) : unmade (s.take a now root).started = false := by
  unfold unmade at h ⊢
  rw [take_started, List.any_append]
  simp only [Bool.not_eq_false', Bool.or_eq_true] at h ⊢
  exact .inl h

/-- Law 20, second half: through the contract (`Line.step_state`,
`lane_start_making`). -/
theorem closed_lane_items_ended :
    ∀ (b : BaseRecord) (l : Line) (h : List Act), ReachedLane Table.v5 b l →
      openOf l.state = .closed →
      ∀ it ∈ (run Table.v5 b l.state h).state.started, it.kind = .lane →
        it.id ∈ (run Table.v5 b l.state h).state.ended := by
  intro b l h hr hc
  have h1 := atMostOneLane_reached l.state ⟨b, l, Or.inr hr, rfl⟩
  have hfind : ∃ it, l.state.started.find? (fun it => it.kind == .lane) = some it ∧
      it.id ∈ l.state.ended := by
    unfold openOf at hc
    cases hf : l.state.started.find? (fun it => it.kind == .lane) with
    | none => rw [hf] at hc; cases hc
    | some it =>
      rw [hf] at hc
      refine ⟨it, rfl, ?_⟩
      have : l.state.ended.contains it.id = true := by revert hc; split <;> simp_all
      simpa using this
  obtain ⟨it₀, hf, hend⟩ := hfind
  have hit₀ := List.mem_of_find?_eq_some hf
  have hk₀ : it₀.kind = .lane := by simpa using List.find?_some hf
  have hQ : (∀ it ∈ l.state.started, it.kind = .lane → it.id ∈ l.state.ended) ∧
      unmade l.state.started = false := by
    refine ⟨fun it hit hk => ?_, ?_⟩
    · have := eq_of_filter_le_one (p := fun it : Item => it.kind == .lane) h1 hit hit₀
        (by simpa using hk) (by simpa using hk₀)
      rw [this]; exact hend
    · unfold unmade
      simp only [Bool.not_eq_false', List.any_eq_true, Bool.or_eq_true]
      exact ⟨it₀, hit₀, .inl (by simpa using hk₀)⟩
  refine (foldl_step_inv (t := Table.v5) (base := b) (Q := fun st =>
    (∀ it ∈ st.started, it.kind = .lane → it.id ∈ st.ended) ∧ unmade st.started = false)
    (fun l' a hq => ?_) h ⟨l.state, []⟩ hQ).1
  rcases Line.step_state Table.v5 b l' a with e | ⟨hj, e⟩
  · rw [e]; exact hq
  · rw [e]
    refine ⟨fun it hit hk => ?_, unmade_false_take hq.2⟩
    rw [take_ended]
    rcases take_kind hit with hit | ⟨st, hst, hsk⟩
    · exact List.mem_append_left _ (hq.1 it hit hk)
    · exact absurd (hsk ▸ hk) (taken_no_lane hj hq.2 hst)

theorem aClosedLaneStaysClosed : Machine.Laws.aClosedLaneStaysClosed :=
  ⟨fun t base s h hc => closed_stays t base s h hc, closed_lane_items_ended⟩

/-! The base never closes. -/

theorem whole_inv2 {t : Table} {Pb Pl : State → Prop}
    (hb : ∀ (b : BaseRecord) (l : Line) (a : Act), Pb l.state → Pb (l.step t b a).state)
    (hl : ∀ (b : BaseRecord) (l : Line) (a : Act), Pl l.state → Pl (l.step t b a).state) :
    ∀ (h : List Arrival) (w : Whole), Pb w.base.1.state →
      (∀ n l, w.lanes.line n = some l → Pl l.state) →
      Pb (Whole.run t w h).base.1.state := by
  intro h
  induction h with
  | nil => intro w h1 _; exact h1
  | cons x rest ih =>
    intro w h1 h2
    apply ih (w.step t x)
    · cases x with
      | base a =>
        obtain ⟨a', ha'⟩ := baseStep_line t w.base a
        show Pb (baseStep t w.base a).1.state
        rw [ha']; exact hb _ _ _ h1
      | lane m a => exact h1
    · cases x with
      | base a => exact h2
      | lane m a =>
        intro n l hl'
        change (Store.step t w.base.2 w.lanes (m, a)).line n = some l at hl'
        rw [Store.line_step] at hl'
        split at hl'
        · cases hx : w.lanes.line n with
          | none => rw [hx] at hl'; cases hl'
          | some l₀ =>
            rw [hx] at hl'
            cases hl'
            exact hl _ _ _ (h2 n l₀ hx)
        · exact h2 n l hl'

/-- Law 20. Through the contract: yes (`lane_start_making` and `Line.step_state`). -/
theorem theBaseNeverCloses : Machine.Laws.theBaseNeverCloses := by
  rintro b l ⟨w, ⟨d, ns, h, hd, -, rfl⟩, hw⟩
  let Pb : State → Prop := fun st => isBase st.started = true ∧ unmade st.started = false
  have hstep : ∀ (b : BaseRecord) (l : Line) (a : Act), Pb l.state → Pb (l.step Table.v5 b a).state := by
    intro b l a ⟨h1, h2⟩
    rcases Line.step_state Table.v5 b l a with e | ⟨hj, e⟩
    · rw [e]; exact ⟨h1, h2⟩
    · rw [e]
      refine ⟨?_, unmade_false_take h2⟩
      unfold isBase at h1 ⊢
      rw [take_started, List.any_append]
      simp only [Bool.not_eq_true', Bool.or_eq_false_iff] at h1 ⊢
      refine ⟨h1, List.any_eq_false.2 fun it hit hk => ?_⟩
      obtain ⟨st, hst, hsk⟩ := (by
        obtain ⟨x, hx, rfl⟩ := List.mem_map.1 hit
        exact ⟨x, hx, rfl⟩ : ∃ st ∈ (Table.v5.idsOf a).starts, st.kind = it.kind)
      exact taken_no_lane hj h2 hst (hsk ▸ by simpa using hk)
  have := whole_inv2 (t := Table.v5) (Pb := Pb) (Pl := fun _ => True) hstep (fun _ _ _ _ => trivial)
    h (Whole.begin d ns)
    (by
      refine ⟨?_, ?_⟩
      · unfold isBase
        have := deploy_noLane (d := d)
        simp only [Whole.begin]
        simp only [Bool.not_eq_true', List.any_eq_false]
        intro it hit hk
        have h3 := List.filter_eq_nil_iff.1 (List.length_eq_zero_iff.1 this) it hit
        simp_all
      · simp only [Whole.begin, Deploy.state, State.base3, unmade]
        simp)
    (fun _ _ _ => trivial)
  rw [hw] at this
  exact this

end Machine.Proofs.Ed3.DOwnersPart2

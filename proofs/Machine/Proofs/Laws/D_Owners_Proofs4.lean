import Machine.Laws.D_Owners
import Machine.Proofs.Mend
import Machine.Proofs.ThirdPass
import Machine.LawsPairs.Fixtures

/-!
# Section D (Owners), fourth file: proofs against the frozen core d7a609cc

Seven statements of `Laws/D_Owners.lean` left open by `D_Owners_Proofs2.lean`.
Proved: `onlyTheMakingOfALaneIsJudgedByThePolicy`, `theBaseNeverCloses`,
`aClosedLaneStaysClosed`, `aRemovalWithoutTheVoicesRestsOnSilence`. Proved
false: `onlyAnOwnerChallengesAnother_false` (a draft's agent stands on its
lend in the base, `draftStanding`, so `liveWith` does not ask that the
ownership it also names stands).
Does not import the other D proof files. Helpers adapted from run 2's
`ADOwners` (the partly ported copy in `.lake/scratch/D_Owners/old.lean`),
under this file's own namespace. No `sorry`, no new axiom.
-/

namespace Machine.Proofs.DOwners4
open Machine Machine.Proofs

/-! ## What a verdict of `Table.v3` reads of the base -/

/-- The verdict of `Table.v3`, given the policy that it reads. -/
def judgeWith (s : State) (a : Act) (pol : Policy) : Verdict :=
  let now := judgingPoint Table.v3 s a
  let outside := draftStanding pol s a
  if !liveWith Table.v3.staleInLive a s.started s.ended outside ||
      (Table.v3.hiddenIsMissing &&
        !a.ends.all (fun e => (find s.started e).all (seesItem s a.sender.who))) then .refused .live
  else if !Backed a s.started s.sent s.ended now pol.toSignIns Table.v3 outside then
    .refused (if placed Table.v3 a s.started then .backed else .code)
  else
    match refuser a (viewOf Table.v3 s a pol.agents) (openFor Table.v3 s) pol
      (levelAt Table.v3 s now a) Table.v3.code with
    | some w => .refused w
    | none => .taken

theorem judge_v3 (base : BaseRecord) (s : State) (a : Act) :
    judge Table.v3 base s a = judgeWith s a (policyFor base s a) := rfl

/-! ## Small facts -/

theorem openOf_ne_unmade (s : State) : openOf s ≠ .unmade := by
  unfold openOf
  split
  · decide
  · split <;> decide

theorem openFor_unmade_iff (s : State) :
    openFor Table.v3 s = .unmade ↔ unmade s.started = true := by
  constructor
  · intro h
    unfold openFor at h
    split at h
    · rename_i hc
      simp only [Bool.and_eq_true] at hc
      exact hc.2
    · exact absurd h (openOf_ne_unmade s)
  · intro h
    simp [openFor, h, show Table.v3.lanesAreMade = true from rfl]

theorem made_of_ownerState {started : List Item} {x : Id} {os : OwnerState}
    (h : ownerState started = some (x, os)) : unmade started = false := by
  cases hu : unmade started
  · rfl
  · rw [ownerState_none_of_unmade hu] at h; cases h

theorem noLane_of_unmade {started : List Item} (h : unmade started = true) :
    ∀ it ∈ started, it.kind ≠ .lane := by
  unfold unmade at h
  simp only [Bool.not_eq_true', List.any_eq_false, Bool.or_eq_true, beq_iff_eq, not_or] at h
  intro it hit hk
  exact (h it hit).1 hk

theorem made_of_lane {started : List Item} {it : Item} (hit : it ∈ started)
    (hk : it.kind = .lane) : unmade started = false := by
  cases hu : unmade started
  · rfl
  · exact absurd hk (noLane_of_unmade hu it hit)

/-- A start of a lane, backed: the line is not made yet, and the act starts
one lane. -/
theorem making_full {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {st : Start} {outside : List Id} (hk : st.kind = .lane)
    (h : startBacked Table.v3 a started sent ended now si st outside = true) :
    unmade started = true ∧ (a.starts.filter (fun x => x.kind == .lane)).length = 1 := by
  have e1 : codeStarter Table.v3 st.kind (Table.v3.entry st.kind).startedBy = .making := by
    rw [hk]; rfl
  simp only [startBacked, e1, Bool.and_eq_true] at h
  obtain ⟨⟨hm, hl⟩, -⟩ := h.2
  simp only [makes, Bool.and_eq_true] at hm
  exact ⟨hm.1.2, by simpa using hl⟩

theorem newItems_lanes (a : Act) (now : Stamp) (root : Party) :
    ((newItems a now root).filter (fun it => it.kind == .lane)).length =
      (a.starts.filter (fun x => x.kind == .lane)).length := by
  unfold newItems
  induction a.starts with
  | nil => rfl
  | cons x xs ih =>
    by_cases hx : x.kind = .lane
    · simp [List.filter_cons, hx] at ih ⊢; exact ih
    · simp [List.filter_cons, hx] at ih ⊢; exact ih

theorem eq_of_length_le_one {α : Type} {l : List α} (h : l.length ≤ 1) {x y : α}
    (hx : x ∈ l) (hy : y ∈ l) : x = y := by
  match l, h with
  | [], _ => cases hx
  | [z], _ => simp at hx hy; rw [hx, hy]
  | _ :: _ :: _, h => simp at h

/-! ## The refusers and the base's policy -/

/-- Only the making of a lane is refused in the policy's name. -/
theorem refuser_not_policy {a : Act} {v : View} {o : Open} {pol : Policy} {l : Nat} {c : Code}
    (hlane : (o == .unmade && a.starts.any (fun st => st.kind == .lane)) = false) :
    refuser a v o pol l c ≠ some .policy := by
  unfold refuser
  simp only [hlane, Bool.false_and, Bool.false_eq_true, ↓reduceIte]
  repeat' split
  all_goals simp

/-- On the fixed path, away from the making of a lane and with no row, the
refusers do not read the policy's cap, global rules or who may make lanes. -/
theorem refuser_congr {a : Act} {v : View} {o : Open} {pol : Policy} {l : Nat} {c : Code}
    (cap : Option Nat) (g : List Rule) (lb : Bool)
    (hpl : a.place = .fixed) (hrow : ∀ st ∈ a.starts, st.kind ≠ .row)
    (hlane : (o == .unmade && a.starts.any (fun st => st.kind == .lane)) = false) :
    refuser a v o { pol with cap := cap, globalRules := g, lanesByRight := lb } l c =
      refuser a v o pol l c := by
  have hr : ∀ X : Start → Bool, (a.starts.any fun st => st.kind == .row && X st) = false := by
    intro X
    rw [List.any_eq_false]
    intro st hst h
    simp only [Bool.and_eq_true, beq_iff_eq] at h
    exact hrow st hst h.1
  unfold refuser
  simp only [hlane, hpl, hr, Bool.false_and, Bool.and_false, Bool.false_eq_true, ↓reduceIte]

/-- A backed act on the fixed path starts no row. -/
theorem noRow_of_backed {a : Act} {s : State} {now : Stamp} {si : SignIns} {outside : List Id}
    (hpl : a.place = .fixed)
    (hB : Backed a s.started s.sent s.ended now si Table.v3 outside = true) :
    ∀ st ∈ a.starts, st.kind ≠ .row := by
  intro st hst hk
  have hp := backed_placed hB
  have hsb := (startBacked_parts ((backed_parts hB).2.1 st hst)).1
  simp only [placed, Bool.and_eq_true, List.all_eq_true] at hp
  have hp1 := (hp.1 st hst).1
  rw [hk, show (Table.v3.entry .row).lasts = .untilReplaced from rfl] at hsb
  simp only [Bool.and_eq_true, Bool.not_eq_true'] at hsb
  rw [hk, show (Table.v3.entry .row).sits = .part from rfl, hpl, hsb.1] at hp1
  simp [Sits.admits] at hp1

theorem judgeWith_congr (s : State) (a : Act) (P : Policy) (c : Option Nat) (g : List Rule)
    (lb : Bool) (hfix : a.place = .fixed)
    (hlane : (openFor Table.v3 s == .unmade && a.starts.any (fun st => st.kind == .lane)) =
      false) :
    judgeWith s a { P with cap := c, globalRules := g, lanesByRight := lb } = judgeWith s a P := by
  unfold judgeWith
  dsimp only
  have hd : draftStanding { P with cap := c, globalRules := g, lanesByRight := lb } s a =
      draftStanding P s a := rfl
  rw [hd]
  split
  · rfl
  · split
    · rfl
    · rename_i hB
      have hB' : Backed a s.started s.sent s.ended (judgingPoint Table.v3 s a)
          P.toSignIns Table.v3 (draftStanding P s a) = true := by
        cases hx : Backed a s.started s.sent s.ended (judgingPoint Table.v3 s a)
          P.toSignIns Table.v3 (draftStanding P s a)
        · rw [hx] at hB; exact absurd rfl hB
        · rfl
      rw [refuser_congr c g lb hfix (noRow_of_backed hfix hB') hlane]

/-! ## The statements -/

/-- Laws 19, 55. -/
theorem onlyTheMakingOfALaneIsJudgedByThePolicy :
    Machine.Laws.onlyTheMakingOfALaneIsJudgedByThePolicy := by
  refine ⟨?_, ?_⟩
  · intro base s a h
    rw [judge_v3] at h
    unfold judgeWith at h
    dsimp only at h
    have hr : refuser a (viewOf Table.v3 s a (policyFor base s a).agents) (openFor Table.v3 s)
        (policyFor base s a) (levelAt Table.v3 s (judgingPoint Table.v3 s a) a)
        Table.v3.code = some .policy := by
      split at h
      · cases h
      · split at h
        · split at h <;> cases h
        · split at h
          · next w hw => cases h; exact hw
          · cases h
    cases hl : (openFor Table.v3 s == .unmade && a.starts.any (fun st => st.kind == .lane))
    · exact absurd hr (refuser_not_policy hl)
    · simp only [Bool.and_eq_true, beq_iff_eq, List.any_eq_true] at hl
      exact ⟨(openFor_unmade_iff s).1 hl.1, hl.2⟩
  · intro base base' s a hfix hnot hb
    obtain ⟨c, g, lb, hc⟩ := hb (judgingPoint Table.v3 s a).base
    rw [judge_v3, judge_v3, show policyFor base' s a = _ from hc]
    have hlane : (openFor Table.v3 s == .unmade && a.starts.any (fun st => st.kind == .lane)) =
        false := by
      cases hl : (openFor Table.v3 s == .unmade && a.starts.any (fun st => st.kind == .lane))
      · rfl
      · simp only [Bool.and_eq_true, beq_iff_eq, List.any_eq_true] at hl
        exact absurd ⟨(openFor_unmade_iff s).1 hl.1, hl.2⟩ hnot
    exact judgeWith_congr s a _ c g lb hfix hlane

/-- Law 20. -/
theorem theBaseNeverCloses : Machine.Laws.theBaseNeverCloses := by
  intro s hb hu
  let P : State → Prop := fun st => isBase st.started = true ∧ unmade st.started = false
  have hstep : ∀ base (st : State) a, P st → P (step Table.v3 base st a).1 := by
    intro base st a ⟨h1, h2⟩
    by_cases hj : judge Table.v3 base st a = .taken
    · rw [step_taken hj]
      have hbs := (backed_parts (judge_taken hj).2.1).2.1
      have hnl : ∀ it ∈ newItems a (judgingPoint Table.v3 st a)
          (actRoot a st.started (base.at (judgingPoint Table.v3 st a).base).agents),
          it.kind ≠ .lane := by
        intro it hit hk
        obtain ⟨x, hx, rfl⟩ := List.mem_map.1 hit
        have hm := (making_full (show x.kind = .lane from hk) (hbs x hx)).1
        rw [h2] at hm
        cases hm
      refine ⟨?_, ?_⟩
      · unfold isBase at h1 ⊢
        rw [take_started, List.any_append]
        simp only [Bool.not_eq_true', Bool.or_eq_false_iff] at h1 ⊢
        refine ⟨h1, List.any_eq_false.2 fun it hit hk => hnl it hit (by simpa using hk)⟩
      · unfold unmade at h2 ⊢
        rw [take_started, List.any_append]
        simp only [Bool.not_eq_false', Bool.or_eq_true] at h2 ⊢
        exact .inl h2
    · rw [step_refused hj]; exact ⟨h1, h2⟩
  exact ⟨fun base h => (run_induct (P := P) (hstep base) h s ⟨hb, hu⟩).1,
    fun h => (runBase_induct (P := P) hstep h s ⟨hb, hu⟩).1⟩

/-- Laws 17, 20. -/
theorem aClosedLaneStaysClosed : Machine.Laws.aClosedLaneStaysClosed := by
  refine ⟨?_, ?_⟩
  · intro t base s h hc
    refine run_induct (P := fun st => openOf st = .closed) (fun st a hst => ?_) h s hc
    by_cases hj : judge t base st a = .taken
    · rw [step_taken hj]
      unfold openOf at hst ⊢
      cases hf : st.started.find? (fun it => it.kind == .lane) with
      | none => rw [hf] at hst; cases hst
      | some it =>
        rw [hf] at hst
        have hcont : it.id ∈ st.ended := by
          revert hst; split <;> simp_all
        rw [take_started, List.find?_append, hf]
        simp [take_ended, hcont]
    · rw [step_refused hj]; exact hst
  · intro base s h hr hc
    obtain ⟨s₀, h₀, -, hle, rfl⟩ := hr
    -- a reached lane holds at most one lane item
    have hcount : ((run Table.v3 base s₀ h₀).state.started.filter
        (fun it => it.kind == .lane)).length ≤ 1 := by
      refine run_induct (P := fun st => (st.started.filter (fun it => it.kind == .lane)).length ≤ 1)
        (fun st a hst => ?_) h₀ s₀ hle
      by_cases hj : judge Table.v3 base st a = .taken
      · rw [step_taken hj, take_started, List.filter_append, List.length_append, newItems_lanes]
        have hbs := (backed_parts (judge_taken hj).2.1).2.1
        by_cases hx : ∃ x ∈ a.starts, x.kind = .lane
        · obtain ⟨x, hx, hk⟩ := hx
          obtain ⟨hu, hl⟩ := making_full hk (hbs x hx)
          have h0 : (st.started.filter (fun it => it.kind == .lane)).length = 0 := by
            rw [List.length_eq_zero_iff, List.filter_eq_nil_iff]
            intro it hit h
            exact noLane_of_unmade hu it hit (by simpa using h)
          omega
        · have h0 : (a.starts.filter (fun x => x.kind == .lane)).length = 0 := by
            rw [List.length_eq_zero_iff, List.filter_eq_nil_iff]
            intro x hxs h
            exact hx ⟨x, hxs, by simpa using h⟩
          omega
      · rw [step_refused hj]; exact hst
    -- the closed lane: its one lane item is ended
    generalize hs : (run Table.v3 base s₀ h₀).state = s at hcount hc
    have hfind : ∃ it, s.started.find? (fun it => it.kind == .lane) = some it ∧ it.id ∈ s.ended := by
      unfold openOf at hc
      cases hf : s.started.find? (fun it => it.kind == .lane) with
      | none => rw [hf] at hc; cases hc
      | some it =>
        rw [hf] at hc
        refine ⟨it, rfl, ?_⟩
        revert hc; split <;> simp_all
    obtain ⟨it₀, hf, hend⟩ := hfind
    have hit₀ := List.mem_of_find?_eq_some hf
    have hk₀ : it₀.kind = .lane := by simpa using List.find?_some hf
    let Q : State → Prop := fun st =>
      (∀ it ∈ st.started, it.kind = .lane → it.id ∈ st.ended) ∧ unmade st.started = false
    have hQ : Q s := by
      refine ⟨fun it hit hk => ?_, made_of_lane hit₀ hk₀⟩
      have : it = it₀ := eq_of_length_le_one hcount (List.mem_filter.2 ⟨hit, by simpa using hk⟩)
        (List.mem_filter.2 ⟨hit₀, by simpa using hk₀⟩)
      rw [this]; exact hend
    have hrun := run_induct (t := Table.v3) (base := base) (P := Q) (fun st a hst => ?_) h s hQ
    · exact hrun.1
    · obtain ⟨h1, h2⟩ := hst
      by_cases hj : judge Table.v3 base st a = .taken
      · rw [step_taken hj]
        have hbs := (backed_parts (judge_taken hj).2.1).2.1
        refine ⟨fun it hit hk => ?_, ?_⟩
        · rw [take_started] at hit
          rw [take_ended]
          rcases List.mem_append.1 hit with hit | hit
          · exact List.mem_append_left _ (h1 it hit hk)
          · obtain ⟨x, hx, rfl⟩ := List.mem_map.1 hit
            have hm := (making_full (show x.kind = .lane from hk) (hbs x hx)).1
            rw [h2] at hm; cases hm
        · unfold unmade at h2 ⊢
          rw [take_started, List.any_append]
          simp only [Bool.not_eq_false', Bool.or_eq_true] at h2 ⊢
          exact .inl h2
      · rw [step_refused hj]; exact ⟨h1, h2⟩

/-! ## Removal by silence -/

theorem removes_of_bySilence {a : Act} {started : List Item} {sent : List Sent} {now : Stamp}
    {os : OwnerState}
    (h : bySilence Table.v3 a started sent now os (votersOf a started) = true) :
    removesBySilence started sent now a os := by
  unfold bySilence at h
  cases hs : startsState a with
  | none => rw [hs] at h; cases h
  | some os' =>
    rw [hs] at h
    simp only [Bool.and_eq_true, Bool.not_eq_true', List.isEmpty_eq_false_iff, beq_iff_eq,
      List.all_eq_true, List.any_eq_true] at h
    obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩ := h
    exact ⟨h1, h2, h3, by rw [hs, h4], h5⟩

/-- Law 21. -/
theorem aRemovalWithoutTheVoicesRestsOnSilence :
    Machine.Laws.aRemovalWithoutTheVoicesRestsOnSilence := by
  intro base s a x os hj ho hs hw
  have hm : makes Table.v3 a s.started = false := by
    simp [makes, made_of_ownerState ho]
  obtain ⟨x', os', ho', -, htb⟩ := owner_act_stands v3_mem hj hs hm
  rw [ho] at ho'
  cases ho'
  unfold tBacked at htb
  rw [ho] at htb
  simp only [Bool.and_eq_true, Bool.or_eq_true] at htb
  rcases htb.2 with h | h
  · have h' : os.family.wins (votersOf a s.started) = true := h
    rw [hw] at h'; cases h'
  · exact removes_of_bySilence h

end Machine.Proofs.DOwners4

namespace Machine.Proofs.DOwners4
open Machine Machine.Pairs Machine.LawsPairs

/-! ## A challenge in a draft, on an ownership that does not stand

Agent 7 makes a draft lane for person 4 on its lend in the base (id 5). In a
hand-made state that also holds an ended ownership of id 5 held by the agent,
the agent's challenge against person 4, standing on 5, is taken: `liveWith`
lets 5 through as the draft's standing outside (`draftStanding`), and
`ownsNow` finds the ended ownership. -/

def agS : Sender := { (me 1) with who := .agent 7 }
def mkA : Act :=
  { id := own agS 10, sender := agS, place := .fixed,
    starts := [{ id := 10, kind := .lane, holder := .person 4, payload := .body .none },
               { id := 11, kind := .ownership, holder := .person 4, payload := .body .none },
               { id := 12, kind := .ownerState, holder := agS.who,
                 payload := .body (.owners { seats := [⟨11, 4, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }
def polA : BaseRecord := [{ pol0 with makers := [(5, .agent 7, 4)], signedIn := [4] }]
def made : State := (run .v3 polA {} [mkA]).state
def own5 : Item :=
  { id := 5, kind := .ownership, holder := .agent 7, payload := .body .none, place := .fixed }
def sX : State := { made with started := made.started ++ [own5], ended := [5] }
def chA : Act :=
  { id := own agS 20, sender := agS, place := .fixed,
    starts := [{ id := 20, kind := .challenge, holder := agS.who, payload := .body (.person 4) }],
    standsOn := [5] }

theorem onlyAnOwnerChallengesAnother_false : ¬ Laws.onlyAnOwnerChallengesAnother := fun h => by
  have hj : judge Table.v3 polA sX chA = .taken := by decide +kernel
  obtain ⟨o, -, -, -, hi, hs⟩ := (h polA sX chA hj _ (List.Mem.head _) rfl).1
  have h5 : o.id = 5 := by simpa [chA] using hi
  rw [h5] at hs
  revert hs
  decide +kernel

end Machine.Proofs.DOwners4

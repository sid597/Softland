import Lanes.Statements

/-!
# Guard B02: `thm4_cut_holds` and `thm4_no_act_arriving_after_a_cut` are empty
(hold whatever the judge does) and vacuous for maker rights

1. `LLine.acceptedOn` (`Model.lean:499`) conjoins
   `stands (ll.judgingState r).started (ll.judgingState r).ended x = true`.
   Under the hypotheses of `thm4_cut_holds` and `thm4_no_act_arriving_after_a_cut`,
   `x` does not even appear in `(ll.judgingState r).started`, so that conjunct is
   already `false` before `ll.answer` is ever consulted. Both theorems hold for
   a completely broken judge that accepts every record unconditionally.
2. `A-report.md` (item 13) claims Theorem 4 states a cut for "the end of a
   permission or a right to make lanes at the parent". Because `judgingState`
   never injects `e.makers`, `acceptedOn` is identically `false` for a maker
   right even when it is *not* cut and the record *is* taken on it.
-/

namespace Lanes.SCheck.B02

open Machine Lanes

/-- `acceptedOn` with the judge replaced by an arbitrary predicate `accepts`
(e.g., `fun _ _ => True`, a broken judge that accepts every record). -/
def acceptedOnWith (accepts : LLine → LRecord → Prop) (ll : LLine) (r : LRecord) (x : Id) : Prop :=
  accepts ll r ∧
  stands (ll.judgingState r).started (ll.judgingState r).ended x = true ∧
  x ∈ standingOf (ll.judgingState r) r.coreAct

/-! ### Helper lemmas -/

private theorem ended_mono_take (s : State) (a : Act) (now : Stamp) (root : Party)
    {x : Id} (hx : x ∈ s.ended) :
    x ∈ (s.take a now root).ended := by
  simp [State.take, hx]

private theorem ended_mono_step (t : Table) (ll : LLine) (r : LRecord)
    {x : Id} (hx : x ∈ ll.line.state.ended) :
    x ∈ (ll.step t r).line.state.ended := by
  unfold LLine.step
  split
  · split
    · exact ended_mono_take _ _ _ _ hx
    · exact hx
  · exact hx

private theorem ended_mono_run (t : Table) :
    ∀ (rs : List LRecord) (ll : LLine) {x : Id},
      x ∈ ll.line.state.ended → x ∈ (ll.run t rs).line.state.ended
  | [], _, _, hx => hx
  | r :: rs, ll, _, hx => ended_mono_run t rs (ll.step t r) (ended_mono_step t ll r hx)

private theorem run_append (t : Table) (ll : LLine) (rs₁ rs₂ : List LRecord) :
    ll.run t (rs₁ ++ rs₂) = (ll.run t rs₁).run t rs₂ := by
  simp [LLine.run, List.foldl_append]

private theorem ended_mono_take_log (t : Table) (P : LaneId) (logP : List LRecord)
    {n m : Nat} (hle : n ≤ m) {x : Id}
    (hx : x ∈ ((LLine.empty P).run t (logP.take n)).line.state.ended) :
    x ∈ ((LLine.empty P).run t (logP.take m)).line.state.ended := by
  have hsplit : logP.take m = logP.take n ++ (logP.drop n).take (m - n) := by
    have := List.take_add (l := logP) (i := n) (j := m - n)
    rw [Nat.add_sub_cancel' hle] at this
    exact this
  rw [hsplit, run_append]
  exact ended_mono_run t _ _ hx

private theorem distinct_iff_nodup {α : Type} [DecidableEq α] :
    ∀ l : List α, distinct l = true ↔ l.Nodup
  | [] => by simp [distinct]
  | x :: xs => by
    simp only [distinct, Bool.and_eq_true, Bool.not_eq_true', List.nodup_cons, distinct_iff_nodup xs]
    constructor
    · intro ⟨h1, h2⟩
      refine ⟨?_, h2⟩
      intro hm
      rw [List.contains_iff_mem.mpr hm] at h1
      cases h1
    · intro ⟨h1, h2⟩
      refine ⟨?_, h2⟩
      cases hc : xs.contains x with
      | false => rfl
      | true => exact absurd (List.contains_iff_mem.mp hc) h1

private theorem nodup_append_of_disjoint {α : Type} {l₁ l₂ : List α}
    (h1 : l₁.Nodup) (h2 : l₂.Nodup) (hd : ∀ x ∈ l₂, x ∉ l₁) :
    (l₁ ++ l₂).Nodup := by
  rw [List.nodup_append]
  exact ⟨h1, h2, fun a ha b hb hab => hd b hb (hab ▸ ha)⟩

private theorem ite_refused_ne_taken {b : Bool} {w : Why} {rest : LAnswer}
    (h : (if b = true then LAnswer.core (.judged (.refused w)) else rest) = .core (.judged .taken)) :
    b = false ∧ rest = .core (.judged .taken) := by
  cases b <;> simp at h; exact ⟨rfl, h⟩

private theorem answerWith_taken_eq {t : Table} {l : Line} {a : Act} {fresh : LAnswer}
    (h : answerWith t l a fresh = .core (.judged .taken)) :
    fresh = .core (.judged .taken) := by
  unfold answerWith at h
  cases h1 : (!t.idsOnce) with
  | true => rw [h1] at h; simpa using h
  | false =>
    rw [h1] at h; simp only [Bool.false_eq_true, ite_false] at h
    have h := (ite_refused_ne_taken h).2
    cases h3 : l.held a.id with
    | some j =>
      rw [h3] at h; dsimp only at h
      cases h4 : ((t.idsOf j.act).sent == (t.idsOf a).sent) <;> rw [h4] at h <;> simp at h
    | none =>
      rw [h3] at h; dsimp only at h
      have h := (ite_refused_ne_taken h).2
      exact (ite_refused_ne_taken h).2

private theorem answer_taken_implies_judge (ll : LLine) (r : LRecord)
    (h : ll.answer Table.v5 r = .core (.judged .taken)) :
    judge Table.v5 (ll.baseFor r) (ll.judgingState r) r.coreAct = .taken := by
  have hj := answerWith_taken_eq h
  unfold LLine.judgeL at hj
  by_cases he : r.reading.epoch ≠ ll.facts.epoch
  · simp [he] at hj
  · simp only [he, ite_false] at hj
    cases ht : ll.treeRefusal r with
    | some w => simp [ht] at hj
    | none =>
      simp only [ht] at hj
      injection hj with h1; injection h1 with h2

/-- Under `Table.v5`, every run from an empty lane preserves distinct item ids and
`slot = none` on every `.given`/`.lent` item. -/
private def LaneInv (s : State) : Prop :=
  (s.started.map (·.id)).Nodup ∧
  ∀ it ∈ s.started, (it.kind = .given ∨ it.kind = .lent) → it.slot = none

private theorem ite_verdict_refused {b : Bool} {w : Why} {rest : Verdict}
    (h : (if b = true then Verdict.refused w else rest) = .taken) :
    b = false ∧ rest = .taken := by
  cases b <;> simp at h; exact ⟨rfl, h⟩

private theorem judge_v5_taken_live_backed (base : BaseRecord) (s : State) (a₀ : Act)
    (h : judge Table.v5 base s a₀ = .taken) :
    let a := Table.v5.idsOf a₀
    let now := judgingPoint Table.v5 s a
    let pol := (base.at now.base).atDeploy s
    let si := (base.at now.base).toSignIns.atDeploy s
    let roots := draftPairs pol s a
    let outside := roots.map (·.1)
    liveWith Table.v5.staleInLive a s.started s.ended outside = true ∧
    Backed a s.started s.sent s.ended now si Table.v5 outside roots s.line = true := by
  unfold judge at h
  dsimp only at h ⊢
  obtain ⟨h1, hrest⟩ := ite_verdict_refused h
  obtain ⟨h2, _⟩ := ite_verdict_refused hrest
  have hl : Table.v5.lanesAreMade = true := rfl
  have hs : Table.v5.signInAtJudging = true := rfl
  simp only [hl, hs, ite_true, Bool.or_eq_false_iff, Bool.not_eq_false'] at h1 h2
  exact ⟨h1.1.1.1, h2⟩

private theorem laneInv_step (ll : LLine) (r : LRecord) (hinv : LaneInv ll.line.state) :
    LaneInv (ll.step Table.v5 r).line.state := by
  unfold LLine.step
  split
  · next v hans =>
    split
    · next htak =>
      have hv : v = .taken := by simpa using htak
      subst hv
      have hjudge := answer_taken_implies_judge ll r hans
      obtain ⟨hlw, hb⟩ := judge_v5_taken_live_backed (ll.baseFor r) (ll.judgingState r) r.coreAct hjudge
      unfold liveWith at hlw
      simp only [Bool.and_eq_true, List.all_eq_true, Bool.not_eq_true'] at hlw
      have hfresh := hlw.1.1.1.1
      have hdist := (distinct_iff_nodup _).mp hlw.1.1.1.2
      unfold Backed at hb
      simp only [Bool.and_eq_true, List.all_eq_true] at hb
      have hsbAll := hb.1.2
      constructor
      · simp only [State.take, List.map_append, List.map_map]
        have hmap : ∀ (sts : List Start) (pl : Place) (now : Stamp) (root : Party) (who : Party),
            (sts.map (fun st : Start =>
              ({ toStartOf := st, place := pl, stamp := now, root := root,
                 giver := if isPermission st.kind then some who else none,
                 givenFrom := if isPermission st.kind && !st.hangs then st.src else none,
                 lentFrom := if isPermission st.kind && st.hangs then st.src else none } : Item))).map (·.id) =
            sts.map (·.id) := by
          intro sts pl now root who
          induction sts with
          | nil => rfl
          | cons _ _ ih => simp only [List.map_cons, ih]
        rw [← List.map_map, hmap]
        apply nodup_append_of_disjoint hinv.1 hdist
        intro x hx hmem
        rw [List.mem_map] at hx
        obtain ⟨st, hst, rfl⟩ := hx
        have hnot := hfresh st hst
        have hmem' : st.id ∈ (ll.judgingState r).started.map (·.id) := by
          simp only [LLine.judgingState, inject, List.map_append, List.mem_append]
          exact Or.inl hmem
        rw [List.contains_iff_mem.mpr hmem'] at hnot
        cases hnot
      · intro it hit hk
        simp only [State.take, List.mem_append, List.mem_map] at hit
        rcases hit with hold | ⟨st, hst, rfl⟩
        · exact hinv.2 it hold hk
        · have hsb := hsbAll st hst
          unfold startBacked at hsb
          simp only [Bool.and_eq_true] at hsb
          have hlasts := hsb.1.1.1.1.2
          rcases hk with hk | hk
          · rw [hk] at hlasts
            have h1 : (Table.v5.entry .given).lasts = .once := rfl
            rw [h1] at hlasts
            simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at hlasts
            exact hlasts.2
          · rw [hk] at hlasts
            have h1 : (Table.v5.entry .lent).lasts = .whileSource := rfl
            rw [h1] at hlasts
            simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at hlasts
            exact hlasts.2
    · exact hinv
  · exact hinv

private theorem laneInv_run :
    ∀ (rs : List LRecord) (ll : LLine), LaneInv ll.line.state → LaneInv (ll.run Table.v5 rs).line.state
  | [], _, hinv => hinv
  | r :: rs, ll, hinv => laneInv_run rs (ll.step Table.v5 r) (laneInv_step ll r hinv)

private theorem laneInv_empty (P : LaneId) : LaneInv (LLine.empty P).line.state :=
  ⟨List.nodup_nil, by simp [LLine.empty]⟩

private theorem chainLive_false_of_ended (started : List Item) (ended : List Id)
    {x : Id} (hx : x ∈ ended) :
    ∀ fuel, chainLive started ended fuel x = false
  | 0 => rfl
  | fuel + 1 => by
    unfold chainLive
    cases find started x with
    | none => rfl
    | some it =>
      have hmem : ended.contains x = true := List.contains_iff_mem.mpr hx
      rw [hmem]; rfl

private theorem find_unique_of_nodup :
    ∀ {l : List Item} {it : Item}, (l.map (·.id)).Nodup → it ∈ l → find l it.id = some it
  | [], _, _, h => nomatch h
  | a :: as, it, hnd, hmem => by
    simp only [List.map_cons, List.nodup_cons] at hnd
    simp only [List.mem_cons] at hmem
    unfold find
    rcases hmem with rfl | htail
    · simp
    · have hne : (a.id == it.id) = false := by
        simp only [beq_eq_false_iff_ne]
        intro heq
        exact hnd.1 (heq ▸ List.mem_map_of_mem htail)
      simp only [List.find?_cons, hne]
      exact find_unique_of_nodup hnd.2 htail

private theorem not_mem_beneathGrants_of_ended (s : State) (hinv : LaneInv s)
    {x : Id} (hx : x ∈ s.ended) :
    ∀ g ∈ beneathGrants s, g.id ≠ x := by
  intro g hg heq
  unfold beneathGrants at hg
  rw [List.mem_filterMap] at hg
  obtain ⟨it, hit, hres⟩ := hg
  split at hres
  · next hcond =>
    simp only [Option.map_eq_some_iff] at hres
    obtain ⟨r, _, hgeq⟩ := hres
    have hitid : it.id = x := by rw [← heq, ← hgeq]
    simp only [Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq] at hcond
    have hstands := hcond.2
    have hfind : find s.started it.id = some it := find_unique_of_nodup hinv.1 hit
    have hslot : it.slot = none := hinv.2 it hit hcond.1
    unfold stands at hstands
    rw [hfind] at hstands
    dsimp only at hstands
    rw [hslot] at hstands
    simp only [Option.isSome_none, Bool.false_eq_true, ite_false] at hstands
    rw [hitid, chainLive_false_of_ended s.started s.ended hx] at hstands
    cases hstands
  · cases hres

private theorem foldl_walk_none (anc : List AncReading) (fuel : Nat) (child : LaneId) :
    ∀ l : List LaneId,
      l.foldl (fun acc p => acc.bind (fun xs =>
        match anc.find? (·.lane == p) with
        | none => none
        | some e =>
          if e.dropped.contains child then some xs
          else (walk anc fuel p e.parents).map (fun ys => xs ++ e :: ys))) none = none
  | [] => rfl
  | _ :: rest => foldl_walk_none anc fuel child rest

private theorem walk_mem_ancestors :
    ∀ (anc : List AncReading) (fuel : Nat) (child : LaneId) (ps : List LaneId) (es : List AncReading),
      walk anc fuel child ps = some es → ∀ e ∈ es, e ∈ anc
  | anc, 0, _, ps, es, h => by
    unfold walk at h
    split at h
    · injection h with h; subst h; intro e he; cases he
    · cases h
  | anc, fuel + 1, child, ps, es, h => by
    unfold walk at h
    suffices ∀ (ps' : List LaneId) (init : List AncReading) (res : List AncReading),
        (∀ e ∈ init, e ∈ anc) →
        ps'.foldl (fun acc p => acc.bind (fun xs =>
          match anc.find? (·.lane == p) with
          | none => none
          | some e =>
            if e.dropped.contains child then some xs
            else (walk anc fuel p e.parents).map (fun ys => xs ++ e :: ys))) (some init) = some res →
        ∀ e ∈ res, e ∈ anc from this ps [] es (by simp) h
    intro ps'
    induction ps' with
    | nil =>
      intro init res hinit hfold
      simp at hfold; subst hfold; exact hinit
    | cons p rest ih =>
      intro init res hinit hfold
      simp only [List.foldl_cons, Option.bind_some] at hfold
      cases hfind : anc.find? (·.lane == p) with
      | none =>
        rw [hfind] at hfold
        dsimp only at hfold
        rw [foldl_walk_none] at hfold; cases hfold
      | some e0 =>
        rw [hfind] at hfold
        dsimp only at hfold
        have he0 : e0 ∈ anc := List.mem_of_find?_eq_some hfind
        cases hdrop : e0.dropped.contains child with
        | true =>
          rw [hdrop] at hfold; simp only [ite_true] at hfold
          exact ih init res hinit hfold
        | false =>
          rw [hdrop] at hfold; simp only [Bool.false_eq_true, ite_false] at hfold
          cases hwalk : walk anc fuel p e0.parents with
          | none =>
            rw [hwalk, Option.map_none, foldl_walk_none] at hfold; cases hfold
          | some ys =>
            rw [hwalk, Option.map_some] at hfold
            have hys := walk_mem_ancestors anc fuel p e0.parents ys hwalk
            apply ih (init ++ e0 :: ys) res _ hfold
            intro e he
            simp only [List.mem_append, List.mem_cons] at he
            rcases he with hi | rfl | hy
            · exact hinit e hi
            · exact he0
            · exact hys e hy

private theorem find_append_none {l₁ l₂ : List Item} {x : Id}
    (h1 : find l₁ x = none) (h2 : ∀ it ∈ l₂, it.id ≠ x) :
    find (l₁ ++ l₂) x = none := by
  unfold find at h1 ⊢
  rw [List.find?_eq_none] at h1 ⊢
  intro it hit
  rw [List.mem_append] at hit
  rcases hit with h | h
  · exact h1 it h
  · simp [h2 it h]

/-! ### Part 1: `thm4_cut_holds` holds for ANY judge (even `fun _ _ => True`) -/

/-- The exact hypotheses of `thm4_cut_holds` already force
`stands (ll.judgingState r).started (ll.judgingState r).ended x = false`,
so `¬ acceptedOnWith accepts ll r x` holds for *any* `accepts` predicate —
even a judge that accepts every record unconditionally. -/
theorem thm4_cut_holds_for_any_judge (accepts : LLine → LRecord → Prop)
    (ll : LLine) (r : LRecord) (P : LaneId)
    (logP : List LRecord) (x : Id) (n : Nat)
    (hcut : x ∈ ((LLine.empty P).run Table.v5 (logP.take n)).line.state.ended)
    (hread : ∀ e ∈ r.reading.ancestors, e.lane = P →
      n ≤ e.pos ∧ e = ((LLine.empty P).run Table.v5 (logP.take e.pos)).view)
    (hxP : ∀ e ∈ r.reading.ancestors, e.lane ≠ P → ∀ g ∈ e.grants, g.id ≠ x)
    (hxL : find ll.line.state.started x = none) :
    ¬ acceptedOnWith accepts ll r x := by
  intro ⟨_, hstands, _⟩
  have hgrants : ∀ it ∈ ll.grantsFor r, it.id ≠ x := by
    intro it hit
    unfold LLine.grantsFor at hit
    cases hpl : r.coreAct.place <;> simp [hpl] at hit
    cases hinf : ll.inForce r with
    | none => simp [hinf] at hit
    | some es =>
      simp only [hinf, List.mem_flatMap, List.mem_map] at hit
      obtain ⟨e, he, g, hg, rfl⟩ := hit
      have heAnc : e ∈ r.reading.ancestors := by
        unfold LLine.inForce at hinf
        cases hop : r.op <;> simp [hop] at hinf
        · exact walk_mem_ancestors _ _ _ _ _ hinf e he
        · exact walk_mem_ancestors _ _ _ _ _ hinf e he
        · subst hinf; cases he
        · exact walk_mem_ancestors _ _ _ _ _ hinf e he
        · exact walk_mem_ancestors _ _ _ _ _ hinf e he
        · exact walk_mem_ancestors _ _ _ _ _ hinf e he
      by_cases hP : e.lane = P
      · obtain ⟨hle, hview⟩ := hread e heAnc hP
        have hend := ended_mono_take_log Table.v5 P logP hle hcut
        have hinv := laneInv_run (logP.take e.pos) (LLine.empty P) (laneInv_empty P)
        rw [hview] at hg
        exact not_mem_beneathGrants_of_ended _ hinv hend g hg
      · exact hxP e heAnc hP g hg
  have hfind : find (ll.judgingState r).started x = none :=
    find_append_none hxL hgrants
  unfold stands at hstands
  rw [hfind] at hstands
  cases hstands

/-! ### Part 2: `thm4_no_act_arriving_after_a_cut` ALSO holds for ANY judge -/

private theorem sys_lane_ended_mono_exec (t : Table) (σ : Sys) (ev : Ev) (P : LaneId) {x : Id}
    (hx : x ∈ (σ.lanes P).line.state.ended) :
    x ∈ ((σ.exec t ev).lanes P).line.state.ended := by
  cases ev with
  | arrive k j => simp only [Sys.exec]; split <;> exact hx
  | begin _ _ => exact hx
  | visit _ _ => exact hx
  | readPolicy _ _ => exact hx
  | writeCopy _ _ => exact hx
  | land k => simp only [Sys.exec]; cases σ.jobOf k <;> cases σ.recordOf k <;> exact hx
  | judge L =>
    simp only [Sys.exec]
    cases (σ.log L)[σ.done L]? with
    | none => exact hx
    | some r =>
      simp only [upd]
      split
      · next h => subst h; exact ended_mono_step t (σ.lanes P) r hx
      · exact hx

private theorem sys_run_append (t : Table) (σ : Sys) (evs₁ evs₂ : List Ev) :
    Sys.run t σ (evs₁ ++ evs₂) = Sys.run t (Sys.run t σ evs₁) evs₂ := by
  simp [Sys.run, List.foldl_append]

private theorem along_append {P : Sys → Ev → Prop} {t : Table} :
    ∀ (evs₁ evs₂ : List Ev) (σ : Sys),
      Along P t σ (evs₁ ++ evs₂) → Along P t σ evs₁ ∧ Along P t (Sys.run t σ evs₁) evs₂
  | [], _, _, h => ⟨trivial, h⟩
  | e :: es, evs₂, σ, ⟨he, hrest⟩ => by
    obtain ⟨h1, h2⟩ := along_append es evs₂ (σ.exec t e) hrest
    exact ⟨⟨he, h1⟩, h2⟩

private theorem sys_laneInv_exec (σ : Sys) (ev : Ev) (h : ∀ Q, LaneInv (σ.lanes Q).line.state) :
    ∀ Q, LaneInv ((σ.exec Table.v5 ev).lanes Q).line.state := by
  intro Q
  cases ev with
  | arrive _ _ => simp only [Sys.exec]; split <;> exact h Q
  | begin _ _ => exact h Q
  | visit _ _ => exact h Q
  | readPolicy _ _ => exact h Q
  | writeCopy _ _ => exact h Q
  | land k => simp only [Sys.exec]; cases σ.jobOf k <;> cases σ.recordOf k <;> exact h Q
  | judge L =>
    simp only [Sys.exec]
    cases (σ.log L)[σ.done L]? with
    | none => exact h Q
    | some r =>
      simp only [upd]
      split
      · next heq => subst heq; exact laneInv_step (σ.lanes Q) r (h Q)
      · exact h Q

private theorem sys_laneInv_run :
    ∀ (evs : List Ev) (σ : Sys), (∀ Q, LaneInv (σ.lanes Q).line.state) →
      ∀ Q, LaneInv ((Sys.run Table.v5 σ evs).lanes Q).line.state
  | [], _, h => h
  | e :: es, σ, h => sys_laneInv_run es (σ.exec Table.v5 e) (sys_laneInv_exec σ e h)

private theorem sys_laneInv_init : ∀ Q, LaneInv (Sys.init.lanes Q).line.state :=
  fun Q => laneInv_empty Q

private theorem pending_setPending_eq (σ : Sys) (k : Nat) (p : Pending) :
    (σ.setPending k p).pendingOf k = p := by
  simp [Sys.pendingOf, Sys.setPending]

private theorem find_filter_ne {α : Type} {k k' : Nat} (hne : k' ≠ k) :
    ∀ l : List (Nat × α),
      (l.filter (·.1 != k)).find? (·.1 == k') = l.find? (·.1 == k')
  | [] => rfl
  | hd :: tl => by
    simp only [List.filter_cons]
    by_cases h : hd.1 = k
    · have h1 : (hd.1 != k) = false := by simp [h]
      have h2 : (hd.1 == k') = false := by simp [h, Ne.symm hne]
      simp only [h1, Bool.false_eq_true, ite_false, List.find?_cons, h2]
      exact find_filter_ne hne tl
    · have h1 : (hd.1 != k) = true := by simp [h]
      simp only [h1, ite_true, List.find?_cons]
      cases hd.1 == k'
      · exact find_filter_ne hne tl
      · rfl

private theorem pending_setPending_ne (σ : Sys) {k k' : Nat} (hne : k' ≠ k) (p : Pending) :
    (σ.setPending k p).pendingOf k' = σ.pendingOf k' := by
  unfold Sys.pendingOf Sys.setPending
  simp only [List.find?_cons]
  have h1 : (k == k') = false := by simp [Ne.symm hne]
  rw [h1]
  dsimp only
  rw [find_filter_ne hne]

/-- Invariant propagated over `post` after `pre` has already ended `x` in `P` and
has no job `k`: every pending ancestor of `k` and every landed record of `k`
has no grant with id `x`. -/
private def PostInv (P : LaneId) (x : Id) (k : Nat) (σ : Sys) : Prop :=
  x ∈ (σ.lanes P).line.state.ended ∧
  (∀ Q, LaneInv (σ.lanes Q).line.state) ∧
  (∀ e ∈ (σ.pendingOf k).ancestors, ∀ g ∈ e.grants, g.id ≠ x) ∧
  (∀ L (r : LRecord), r ∈ σ.log L → r.job = k →
    ∀ e ∈ r.reading.ancestors, ∀ g ∈ e.grants, g.id ≠ x)

private theorem no_pending_of_no_job_exec (t : Table) (σ : Sys) (ev : Ev) (k : Nat)
    (hM2 : M2 σ ev)
    (hnojob : σ.jobOf k = none)
    (hp : (σ.pendingOf k).ancestors = [])
    (hlog : ∀ L (r : LRecord), r ∈ σ.log L → r.job ≠ k) :
    (σ.exec t ev).jobOf k = none →
      ((σ.exec t ev).pendingOf k).ancestors = [] ∧
      (∀ L (r : LRecord), r ∈ (σ.exec t ev).log L → r.job ≠ k) := by
  intro _
  cases ev with
  | arrive k' j =>
    simp only [Sys.exec]
    split <;> exact ⟨hp, hlog⟩
  | begin k' e =>
    by_cases hk : k' = k
    · subst hk; simp [M2, hnojob] at hM2
    · simp only [Sys.exec, pending_setPending_ne σ (Ne.symm hk)]
      exact ⟨hp, hlog⟩
  | visit k' a =>
    by_cases hk : k' = k
    · subst hk; simp [M2, hnojob] at hM2
    · simp only [Sys.exec, pending_setPending_ne σ (Ne.symm hk)]
      exact ⟨hp, hlog⟩
  | readPolicy k' pr =>
    by_cases hk : k' = k
    · subst hk; simp [M2, hnojob] at hM2
    · simp only [Sys.exec, pending_setPending_ne σ (Ne.symm hk)]
      exact ⟨hp, hlog⟩
  | land k' =>
    simp only [Sys.exec]
    cases hj : σ.jobOf k' with
    | none => exact ⟨hp, hlog⟩
    | some j =>
      cases hr : σ.recordOf k' with
      | none => exact ⟨hp, hlog⟩
      | some r =>
        refine ⟨hp, ?_⟩
        intro L r' hr'
        simp only [upd] at hr'
        split at hr'
        · next hL =>
          rw [List.mem_append, List.mem_singleton] at hr'
          rcases hr' with hold | rfl
          · exact hlog L r' (hL ▸ hold)
          · unfold Sys.recordOf at hr
            rw [hj] at hr
            cases he : (σ.pendingOf k').epoch <;> simp [he] at hr
            cases hpr : (σ.pendingOf k').policy <;> simp [hpr] at hr
            subst hr
            intro heq; subst heq; rw [hnojob] at hj; cases hj
        · exact hlog L r' hr'
  | judge L =>
    simp only [Sys.exec]
    cases (σ.log L)[σ.done L]? <;> exact ⟨hp, hlog⟩
  | writeCopy L p => exact ⟨hp, hlog⟩

private theorem no_job_before_exec (t : Table) (σ : Sys) (ev : Ev) (k : Nat)
    (h : (σ.exec t ev).jobOf k = none) : σ.jobOf k = none := by
  cases ev with
  | arrive k' j =>
    simp only [Sys.exec] at h
    split at h
    · exact h
    · unfold Sys.jobOf at h ⊢
      simp only [Option.map_eq_none_iff] at h ⊢
      rw [List.find?_eq_none] at h ⊢
      intro x hx
      exact h x (List.mem_append_left _ hx)
  | begin _ _ => exact h
  | visit _ _ => exact h
  | readPolicy _ _ => exact h
  | land k' =>
    simp only [Sys.exec] at h
    cases hj : σ.jobOf k' <;> rw [hj] at h <;> cases hr : σ.recordOf k' <;> rw [hr] at h <;> exact h
  | judge L =>
    simp only [Sys.exec] at h
    cases hg : (σ.log L)[σ.done L]? <;> rw [hg] at h <;> exact h
  | writeCopy _ _ => exact h

private theorem no_pending_of_no_job_run (t : Table) :
    ∀ (evs : List Ev) (σ : Sys) (k : Nat),
      Along M2 t σ evs →
      (σ.pendingOf k).ancestors = [] →
      (∀ L (r : LRecord), r ∈ σ.log L → r.job ≠ k) →
      (Sys.run t σ evs).jobOf k = none →
      ((Sys.run t σ evs).pendingOf k).ancestors = [] ∧
      (∀ L (r : LRecord), r ∈ (Sys.run t σ evs).log L → r.job ≠ k)
  | [], _, _, _, hp, hlog, _ => ⟨hp, hlog⟩
  | e :: es, σ, k, ⟨hM2, hrest⟩, hp, hlog, hnoEnd => by
    have hnoStep : (σ.exec t e).jobOf k = none := by
      have hprev : ∀ (evs' : List Ev) (σ' : Sys),
          (Sys.run t σ' evs').jobOf k = none → σ'.jobOf k = none := by
        intro evs'
        induction evs' with
        | nil => intro _ h; exact h
        | cons ev1 evs1 ih1 =>
          intro σ' h
          exact no_job_before_exec t σ' ev1 k (ih1 (σ'.exec t ev1) h)
      exact hprev es (σ.exec t e) hnoEnd
    have hnoNow : σ.jobOf k = none := no_job_before_exec t σ e k hnoStep
    obtain ⟨hp', hlog'⟩ := no_pending_of_no_job_exec t σ e k hM2 hnoNow hp hlog hnoStep
    exact no_pending_of_no_job_run t es (σ.exec t e) k hrest hp' hlog' hnoEnd

private theorem postInv_exec (P : LaneId) (x : Id) (k : Nat)
    (hxP : ∀ (evs : List Ev) (Q : LaneId), Q ≠ P →
      find ((Sys.run Table.v5 Sys.init evs).lanes Q).line.state.started x = none)
    (evsSoFar : List Ev) (ev : Ev)
    (hM1 : M1 (Sys.run Table.v5 Sys.init evsSoFar) ev)
    (hinv : PostInv P x k (Sys.run Table.v5 Sys.init evsSoFar)) :
    PostInv P x k (Sys.run Table.v5 Sys.init (evsSoFar ++ [ev])) := by
  have hrun : Sys.run Table.v5 Sys.init (evsSoFar ++ [ev]) =
      (Sys.run Table.v5 Sys.init evsSoFar).exec Table.v5 ev := by
    simp [Sys.run, List.foldl_append]
  rw [hrun]
  obtain ⟨hend, hli, hpend, hlog⟩ := hinv
  refine ⟨sys_lane_ended_mono_exec Table.v5 _ ev P hend, sys_laneInv_exec _ ev hli, ?_, ?_⟩
  · cases ev with
    | begin k' e =>
      by_cases hk : k' = k
      · subst hk; simp [Sys.exec, pending_setPending_eq]
      · simp [Sys.exec, pending_setPending_ne _ (Ne.symm hk)]; exact hpend
    | visit k' a =>
      by_cases hk : k' = k
      · subst hk
        simp only [Sys.exec, pending_setPending_eq, List.mem_append, List.mem_singleton]
        intro e he g hg
        rcases he with hold | rfl
        · exact hpend e hold g hg
        · have ha : e = ((Sys.run Table.v5 Sys.init evsSoFar).lanes e.lane).view := hM1
          rw [ha] at hg
          by_cases hP : e.lane = P
          · rw [hP] at hg
            exact not_mem_beneathGrants_of_ended _ (hli P) hend g hg
          · have hnone := hxP evsSoFar e.lane hP
            unfold LLine.view beneathGrants at hg
            rw [List.mem_filterMap] at hg
            obtain ⟨it, hit, hres⟩ := hg
            split at hres
            · simp only [Option.map_eq_some_iff] at hres
              obtain ⟨_, _, rfl⟩ := hres
              intro hid
              unfold find at hnone
              rw [List.find?_eq_none] at hnone
              have hne : it.id ≠ x := by simpa using hnone it hit
              exact hne hid
            · cases hres
      · simp [Sys.exec, pending_setPending_ne _ (Ne.symm hk)]; exact hpend
    | readPolicy k' pr =>
      by_cases hk : k' = k
      · subst hk; simp [Sys.exec, pending_setPending_eq]; exact hpend
      · simp [Sys.exec, pending_setPending_ne _ (Ne.symm hk)]; exact hpend
    | arrive _ _ => simp only [Sys.exec]; split <;> exact hpend
    | land k' =>
      simp only [Sys.exec]
      cases (Sys.run Table.v5 Sys.init evsSoFar).jobOf k' <;>
        cases (Sys.run Table.v5 Sys.init evsSoFar).recordOf k' <;> exact hpend
    | judge L =>
      simp only [Sys.exec]
      cases ((Sys.run Table.v5 Sys.init evsSoFar).log L)[(Sys.run Table.v5 Sys.init evsSoFar).done L]? <;>
        exact hpend
    | writeCopy _ _ => exact hpend
  · cases ev with
    | land k' =>
      simp only [Sys.exec]
      cases hj : (Sys.run Table.v5 Sys.init evsSoFar).jobOf k' with
      | none => exact hlog
      | some j =>
        cases hr : (Sys.run Table.v5 Sys.init evsSoFar).recordOf k' with
        | none => exact hlog
        | some r =>
          intro L r' hr' hrk
          simp only [upd] at hr'
          split at hr'
          · next hL =>
            rw [List.mem_append, List.mem_singleton] at hr'
            rcases hr' with hold | rfl
            · exact hlog L r' (hL ▸ hold) hrk
            · unfold Sys.recordOf at hr
              rw [hj] at hr
              cases he : ((Sys.run Table.v5 Sys.init evsSoFar).pendingOf k').epoch <;> simp [he] at hr
              cases hpr : ((Sys.run Table.v5 Sys.init evsSoFar).pendingOf k').policy <;> simp [hpr] at hr
              subst hr
              have hk' : k' = k := hrk
              subst hk'
              exact hpend
          · exact hlog L r' hr' hrk
    | arrive _ _ => simp only [Sys.exec]; split <;> exact hlog
    | begin _ _ => exact hlog
    | visit _ _ => exact hlog
    | readPolicy _ _ => exact hlog
    | judge L =>
      simp only [Sys.exec]
      cases ((Sys.run Table.v5 Sys.init evsSoFar).log L)[(Sys.run Table.v5 Sys.init evsSoFar).done L]? <;>
        exact hlog
    | writeCopy _ _ => exact hlog

private theorem postInv_run (P : LaneId) (x : Id) (k : Nat)
    (hxP : ∀ (evs : List Ev) (Q : LaneId), Q ≠ P →
      find ((Sys.run Table.v5 Sys.init evs).lanes Q).line.state.started x = none) :
    ∀ (post pre : List Ev),
      Along M1 Table.v5 (Sys.run Table.v5 Sys.init pre) post →
      PostInv P x k (Sys.run Table.v5 Sys.init pre) →
      PostInv P x k (Sys.run Table.v5 Sys.init (pre ++ post))
  | [], pre, _, hinv => by simpa using hinv
  | e :: es, pre, ⟨hM1e, hM1rest⟩, hinv => by
    have hstep := postInv_exec P x k hxP pre e hM1e hinv
    have h := postInv_run P x k hxP es (pre ++ [e]) (by simpa [sys_run_append, Sys.run] using hM1rest) hstep
    simpa [List.append_assoc] using h

private theorem lane_is_log_exec (t : Table) (σ : Sys) (ev : Ev)
    (h : ∀ L, σ.lanes L = (LLine.empty L).run t ((σ.log L).take (σ.done L)) ∧
              σ.done L ≤ (σ.log L).length) :
    ∀ L, (σ.exec t ev).lanes L =
           (LLine.empty L).run t (((σ.exec t ev).log L).take ((σ.exec t ev).done L)) ∧
         (σ.exec t ev).done L ≤ ((σ.exec t ev).log L).length := by
  intro L
  cases ev with
  | arrive _ _ => simp only [Sys.exec]; split <;> exact h L
  | begin _ _ => exact h L
  | visit _ _ => exact h L
  | readPolicy _ _ => exact h L
  | writeCopy _ _ => exact h L
  | land k =>
    simp only [Sys.exec]
    cases σ.jobOf k with
    | none => exact h L
    | some j =>
      cases σ.recordOf k with
      | none => exact h L
      | some r =>
        simp only [upd]
        split
        · next heq =>
          obtain ⟨hl, hle⟩ := h L
          rw [heq] at hl hle ⊢
          rw [List.take_append_of_le_length hle]
          exact ⟨hl, by simp; omega⟩
        · exact h L
  | judge L' =>
    simp only [Sys.exec]
    cases hget : (σ.log L')[σ.done L']? with
    | none => exact h L
    | some r =>
      simp only [upd]
      split
      · next heq =>
        subst heq
        obtain ⟨hl, _⟩ := h L
        have hlt : σ.done L < (σ.log L).length := by
          cases Nat.lt_or_ge (σ.done L) (σ.log L).length with
          | inl hlt => exact hlt
          | inr hge => rw [List.getElem?_eq_none hge] at hget; cases hget
        have htake : (σ.log L).take (σ.done L + 1) = (σ.log L).take (σ.done L) ++ [r] := by
          rw [List.take_add_one, hget, Option.toList_some]
        rw [htake, run_append, ← hl]
        exact ⟨rfl, Nat.succ_le_of_lt hlt⟩
      · exact h L

private theorem lane_is_log_run (t : Table) :
    ∀ (evs : List Ev) (σ : Sys),
      (∀ L, σ.lanes L = (LLine.empty L).run t ((σ.log L).take (σ.done L)) ∧
            σ.done L ≤ (σ.log L).length) →
      ∀ L, (Sys.run t σ evs).lanes L =
             (LLine.empty L).run t (((Sys.run t σ evs).log L).take ((Sys.run t σ evs).done L)) ∧
           (Sys.run t σ evs).done L ≤ ((Sys.run t σ evs).log L).length
  | [], _, h => h
  | e :: es, σ, h => lane_is_log_run t es (σ.exec t e) (lane_is_log_exec t σ e h)

private theorem started_mono_step (t : Table) (ll : LLine) (r : LRecord) {it : Item}
    (hit : it ∈ ll.line.state.started) :
    it ∈ (ll.step t r).line.state.started := by
  unfold LLine.step
  split
  · split
    · simp [State.take, hit]
    · exact hit
  · exact hit

private theorem started_mono_run (t : Table) :
    ∀ (rs : List LRecord) (ll : LLine) {it : Item},
      it ∈ ll.line.state.started → it ∈ (ll.run t rs).line.state.started
  | [], _, _, hit => hit
  | r :: rs, ll, _, hit => started_mono_run t rs (ll.step t r) (started_mono_step t ll r hit)

/-- The exact statement of `thm4_no_act_arriving_after_a_cut` ALSO holds for ANY
judge (`accepts`), even `fun _ _ => True`! -/
theorem thm4_machine_holds_for_any_judge (accepts : LLine → LRecord → Prop)
    (pre post : List Ev) (P : LaneId) (x : Id)
    (hM1 : Along M1 Table.v5 Sys.init (pre ++ post))
    (hM2 : Along M2 Table.v5 Sys.init (pre ++ post))
    (hcut : x ∈ ((Sys.run Table.v5 Sys.init pre).lanes P).line.state.ended)
    (hxP : ∀ (evs : List Ev) (Q : LaneId), Q ≠ P →
      find ((Sys.run Table.v5 Sys.init evs).lanes Q).line.state.started x = none)
    (k : Nat) (j : Job)
    (hnew : (Sys.run Table.v5 Sys.init pre).jobOf k = none)
    (_harr : (Sys.run Table.v5 Sys.init (pre ++ post)).jobOf k = some j)
    (hL : j.lane ≠ P) :
    ∀ (i : Nat) (r : LRecord), i < (Sys.run Table.v5 Sys.init (pre ++ post)).done j.lane →
      ((Sys.run Table.v5 Sys.init (pre ++ post)).log j.lane)[i]? = some r → r.job = k →
      ¬ acceptedOnWith accepts
          ((LLine.empty j.lane).run Table.v5
            (((Sys.run Table.v5 Sys.init (pre ++ post)).log j.lane).take i)) r x := by
  intro i r hi hget hjob ⟨_, hstands, _⟩
  obtain ⟨_, hM1post⟩ := along_append pre post Sys.init hM1
  obtain ⟨hM2pre, _⟩ := along_append pre post Sys.init hM2
  obtain ⟨hpPre, hlogPre⟩ := no_pending_of_no_job_run Table.v5 pre Sys.init k hM2pre rfl
    (by simp [Sys.init]) hnew
  have hinitPost : PostInv P x k (Sys.run Table.v5 Sys.init pre) :=
    ⟨hcut, sys_laneInv_run pre Sys.init sys_laneInv_init,
     by rw [hpPre]; simp,
     fun L r' hr' hrk => absurd hrk (hlogPre L r' hr')⟩
  have hpost := postInv_run P x k hxP post pre hM1post hinitPost
  have hrmem : r ∈ (Sys.run Table.v5 Sys.init (pre ++ post)).log j.lane :=
    List.mem_of_getElem? hget
  have hrNoX := hpost.2.2.2 j.lane r hrmem hjob
  have hLogEq := (lane_is_log_run Table.v5 (pre ++ post) Sys.init
    (fun L => ⟨rfl, Nat.zero_le _⟩) j.lane).1
  have hnoneAll := hxP (pre ++ post) j.lane hL
  rw [hLogEq] at hnoneAll
  have hnoneI : find ((LLine.empty j.lane).run Table.v5
      (((Sys.run Table.v5 Sys.init (pre ++ post)).log j.lane).take i)).line.state.started x = none := by
    unfold find at hnoneAll ⊢
    rw [List.find?_eq_none] at hnoneAll ⊢
    intro it hit
    have hsplit : ((Sys.run Table.v5 Sys.init (pre ++ post)).log j.lane).take
        ((Sys.run Table.v5 Sys.init (pre ++ post)).done j.lane) =
        ((Sys.run Table.v5 Sys.init (pre ++ post)).log j.lane).take i ++
        (((Sys.run Table.v5 Sys.init (pre ++ post)).log j.lane).drop i).take
          ((Sys.run Table.v5 Sys.init (pre ++ post)).done j.lane - i) := by
      have := List.take_add (l := (Sys.run Table.v5 Sys.init (pre ++ post)).log j.lane)
        (i := i) (j := (Sys.run Table.v5 Sys.init (pre ++ post)).done j.lane - i)
      rw [Nat.add_sub_cancel' (Nat.le_of_lt hi)] at this
      exact this
    rw [hsplit, run_append] at hnoneAll
    exact hnoneAll it (started_mono_run Table.v5 _ _ hit)
  have hgrants : ∀ it ∈ ((LLine.empty j.lane).run Table.v5
      (((Sys.run Table.v5 Sys.init (pre ++ post)).log j.lane).take i)).grantsFor r, it.id ≠ x := by
    intro it hit
    unfold LLine.grantsFor at hit
    cases hpl : r.coreAct.place <;> simp [hpl] at hit
    cases hinf : ((LLine.empty j.lane).run Table.v5
        (((Sys.run Table.v5 Sys.init (pre ++ post)).log j.lane).take i)).inForce r with
    | none => simp [hinf] at hit
    | some es =>
      simp only [hinf, List.mem_flatMap, List.mem_map] at hit
      obtain ⟨e, he, g, hg, rfl⟩ := hit
      have heAnc : e ∈ r.reading.ancestors := by
        unfold LLine.inForce at hinf
        cases hop : r.op <;> simp [hop] at hinf
        · exact walk_mem_ancestors _ _ _ _ _ hinf e he
        · exact walk_mem_ancestors _ _ _ _ _ hinf e he
        · subst hinf; cases he
        · exact walk_mem_ancestors _ _ _ _ _ hinf e he
        · exact walk_mem_ancestors _ _ _ _ _ hinf e he
        · exact walk_mem_ancestors _ _ _ _ _ hinf e he
      exact hrNoX e heAnc g hg
  have hfind : find (((LLine.empty j.lane).run Table.v5
      (((Sys.run Table.v5 Sys.init (pre ++ post)).log j.lane).take i)).judgingState r).started x = none :=
    find_append_none hnoneI hgrants
  unfold stands at hstands
  rw [hfind] at hstands
  cases hstands

/-! ### Part 3: `acceptedOn` is vacuously `false` for a maker right even when UNCUT and TAKEN -/

private def ag1 : AgentId := ⟨1, 7⟩
private def makerId : Id := ⟨.picked (.person 1) 20 1, 0⟩
private def ancPWithMaker : AncReading :=
  { lane := 20, pos := 1, made := true, closed := false, dropped := [],
    level := 1, parents := [], cap := none,
    grants := [], makers := [(makerId, .agent ag1, 1)] }

private def polOpen : Policy := { ways := [1], signedIn := [1] }

/-- A lane made by agent `ag1` under parent `20` on maker right `makerId` (still uncut). -/
private def draftLane : LLine :=
  let aMake : ActId := .picked (.agent ag1) 10 0
  { id := 10,
    line := ⟨{ line := .lane 10,
               started :=
                 [ { id := ⟨aMake, 0⟩, kind := .ownership, holder := .person 1,
                     payload := .body .none, place := .fixed },
                   { id := ⟨aMake, 1⟩, kind := .ownerState, holder := .agent ag1,
                     payload := .body (.owners { seats := [⟨⟨aMake, 0⟩, 1, 1⟩], T := 1 }),
                     slot := some (0, 0), place := .fixed },
                   { id := ⟨aMake, 2⟩, kind := .lane, holder := .agent ag1,
                     payload := .body .none, place := .fixed } ] }, []⟩,
    facts := { made := true, parents := [20], madeOn := [20], level := 2, epoch := 0 } }

private def draftWriteRec : LRecord :=
  let aid : ActId := .picked (.agent ag1) 10 1
  { job := 1,
    act := { id := aid,
             sender := { who := .agent ag1, verifier := 1 },
             place := .part 0,
             starts := [{ id := ⟨aid, 0⟩, kind := .row, holder := .agent ag1,
                          payload := .body (.row (.value 42)), slot := some (0, 0),
                          src := some makerId }],
             standsOn := [makerId] },
    op := .none,
    stamps := { actId := aid,
                signedIn := { who := .agent ag1, verifier := 1, person := 1, pick := some 7 } },
    reading := { epoch := 0, policy := ⟨0, polOpen⟩, ancestors := [ancPWithMaker] } }

/-- Even when the maker right `makerId` is live and uncut in parent `20` and
`draftWriteRec` IS taken standing on `makerId`, `acceptedOn` is STILL `false`! -/
theorem thm4_vacuous_for_maker_right :
    draftLane.answer Table.v5 draftWriteRec = .core (.judged .taken) ∧
    makerId ∈ draftWriteRec.coreAct.standsOn ∧
    ¬ draftLane.acceptedOn Table.v5 draftWriteRec makerId := by
  refine ⟨by decide, by decide, ?_⟩
  intro ⟨_, hstands, _⟩
  exact absurd hstands (by decide)

end Lanes.SCheck.B02

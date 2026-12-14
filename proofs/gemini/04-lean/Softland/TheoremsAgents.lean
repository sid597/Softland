/-
  Softland/TheoremsAgents.lean
  Gear 4B Unbounded Machine-Checked Proofs for:
  - O12: Accountable Multi-Scope Delegation, Attenuation, Post-State Ancestor Usage,
         & Post-State Transitive Cutoff (both human and agent revocation) + Constructive
         Arbitrary-D >= 1 Reachability from Genesis
  - O13: Well-Founded Linear-Fuel Reactive Quiescence, Universal ExtAct Fuel Bound
         Across All 45 ExtAct Constructors, Per-Scope AutoStep Cap, & Zero Fuel Amplification
  - O14: Uniform Spectrum Completeness & 11-Spectrum Coexistence
  - M15: Formal Minimal-Floor Necessity Ablation Theorems (`Break_M15_1 .. Break_M15_9`),
         each executing an explicit relaxed transition `execRelaxed_M15_k` on a real
         reachable world to witness the exact broken obligation in the resulting post-state

  Pure Lean 4 (no Mathlib, complete kernel-checked proofs only).
-/

import Softland.Step
import Softland.Falsify

namespace Softland.TheoremsAgents

open Softland

/-! ## Local Reachability & Trace Helpers -/

private theorem reachable_single {W W' : World} {a : Act} (h : step W a W') :
    Reachable W W' :=
  .tail (.refl W) h

private theorem reachable_trans {W₀ W₁ W₂ : World}
    (h1 : Reachable W₀ W₁) (h2 : Reachable W₁ W₂) : Reachable W₀ W₂ := by
  induction h2 with
  | refl => exact h1
  | tail _ hstep ih => exact .tail ih hstep

private theorem runActs_reachable (W W' : World) (acts : List Act)
    (h : Falsify.runActs W acts = some W') : Reachable W W' := by
  induction acts generalizing W with
  | nil =>
    simp [Falsify.runActs] at h
    subst h
    exact .refl W
  | cons a rest ih =>
    simp only [Falsify.runActs] at h
    cases hs : execStep W a with
    | none => rw [hs] at h; cases h
    | some W1 =>
      rw [hs] at h
      exact reachable_trans (reachable_single hs) (ih W1 h)

private def traceMatches (W : World) (acts : List Act) (pred : World → Bool) : Bool :=
  match Falsify.runActs W acts with
  | none => false
  | some W' => pred W'

private theorem reachable_of_traceMatches (W : World) (acts : List Act) (pred : World → Bool)
    (h : traceMatches W acts pred = true) :
    ∃ W', Reachable W W' ∧ pred W' = true := by
  unfold traceMatches at h
  cases hr : Falsify.runActs W acts with
  | none => rw [hr] at h; cases h
  | some W' =>
    rw [hr] at h
    exact ⟨W', runActs_reachable W W' acts hr, h⟩

/-! ## Decoupled `fold` Field Projection Lemmas (Auth-Only vs Write-Only) -/

private structure AuthProjection (m1 m2 : MatState) : Prop where
  floorBMax : m1.floorBMax = m2.floorBMax
  creds : m1.creds = m2.creds
  sessions : m1.sessions = m2.sessions
  revokedSessions : m1.revokedSessions = m2.revokedSessions
  delegations : m1.delegations = m2.delegations
  revokedDels : m1.revokedDels = m2.revokedDels
  delUses : m1.delUses = m2.delUses
  watches : m1.watches = m2.watches

private theorem applyAuthEvent_preserves_authProj {m1 m2 : MatState}
    (h : AuthProjection m1 m2) (e : AuthEvent) :
    AuthProjection (applyAuthEvent m1 e) (applyAuthEvent m2 e) := by
  cases e <;> simp only [applyAuthEvent]
  all_goals
    try (refine ⟨h.floorBMax, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
         simp only [h.creds, h.sessions, h.revokedSessions, h.delegations,
                    h.revokedDels, h.delUses, h.watches])
  · rename_i newAnchorOpt _
    cases newAnchorOpt <;>
      exact ⟨h.floorBMax, h.creds, h.sessions, h.revokedSessions,
             h.delegations, h.revokedDels, h.delUses, h.watches⟩

private theorem authFold_preserves_authProj (evs : List AuthEvent) {m1 m2 : MatState}
    (h : AuthProjection m1 m2) :
    AuthProjection (evs.foldl applyAuthEvent m1) (evs.foldl applyAuthEvent m2) := by
  induction evs generalizing m1 m2 with
  | nil => exact h
  | cons e rest ih => exact ih (applyAuthEvent_preserves_authProj h e)

private theorem applyWriteEvent_preserves_authProj (s : StreamId) (m : MatState) (ev : WriteEvent) :
    AuthProjection (applyWriteEvent s m ev) m := by
  cases hp : ev.payload <;> simp only [applyWriteEvent, hp] <;>
    repeat (first | exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩ | split)

private theorem applyChanEvent_preserves_authProj (c : ChanId) (m : MatState) (ev : ChanEvent) :
    AuthProjection (applyChanEvent c m ev) m := by
  cases ev <;> simp only [applyChanEvent] <;>
    repeat (first | exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩ | split)

private theorem authProj_trans {m1 m2 m3 : MatState}
    (h1 : AuthProjection m1 m2) (h2 : AuthProjection m2 m3) : AuthProjection m1 m3 :=
  ⟨h1.floorBMax.trans h2.floorBMax,
   h1.creds.trans h2.creds,
   h1.sessions.trans h2.sessions,
   h1.revokedSessions.trans h2.revokedSessions,
   h1.delegations.trans h2.delegations,
   h1.revokedDels.trans h2.revokedDels,
   h1.delUses.trans h2.delUses,
   h1.watches.trans h2.watches⟩

private theorem fold_authProj_eq (F : FloorConfig) (logs : Logs) :
    AuthProjection (fold F logs) (logs.authLog.foldl applyAuthEvent (initMatState F [])) := by
  have hWrite1 : ∀ (s : StreamId) (evs : List WriteEvent) (m : MatState),
      AuthProjection (evs.foldl (applyWriteEvent s) m) m := by
    intro s evs
    induction evs with
    | nil => intro _; exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
    | cons e rest ih =>
      intro m; simp only [List.foldl_cons]
      exact authProj_trans (ih _) (applyWriteEvent_preserves_authProj s m e)
  have hWriteAll : ∀ (ws : List (StreamId × List WriteEvent)) (m : MatState),
      AuthProjection (ws.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m) m := by
    intro ws
    induction ws with
    | nil => intro _; exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
    | cons se rest ih =>
      intro m; simp only [List.foldl_cons]
      exact authProj_trans (ih _) (hWrite1 se.1 se.2 m)
  have hChan1 : ∀ (c : ChanId) (evs : List ChanEvent) (m : MatState),
      AuthProjection (evs.foldl (applyChanEvent c) m) m := by
    intro c evs
    induction evs with
    | nil => intro _; exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
    | cons e rest ih =>
      intro m; simp only [List.foldl_cons]
      exact authProj_trans (ih _) (applyChanEvent_preserves_authProj c m e)
  have hChanAll : ∀ (cs : List (ChanId × List ChanEvent)) (m : MatState),
      AuthProjection (cs.foldl (fun acc x => x.2.foldl (applyChanEvent x.1) acc) m) m := by
    intro cs
    induction cs with
    | nil => intro _; exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
    | cons ce rest ih =>
      intro m; simp only [List.foldl_cons]
      exact authProj_trans (ih _) (hChan1 ce.1 ce.2 m)
  have hInit : AuthProjection (initMatState F logs.writeLogs) (initMatState F []) :=
    ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  have hAuth := authFold_preserves_authProj logs.authLog hInit
  have h1 := hWriteAll logs.writeLogs (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs))
  let m2 := logs.writeLogs.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
    (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs))
  let m3 := logs.inLogs.foldl (fun acc x => x.2.foldl (applyChanEvent x.1) acc) m2
  have hEsc : AuthProjection (fold F logs) m3 := ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  exact authProj_trans hEsc (authProj_trans (hChanAll logs.inLogs m2) (authProj_trans h1 hAuth))

private theorem fold_floorBMax (F : FloorConfig) (logs : Logs) :
    (fold F logs).floorBMax = F.B_max := by
  have hP := (fold_authProj_eq F logs).floorBMax
  have hA : ∀ (evs : List AuthEvent) (m : MatState),
      (evs.foldl applyAuthEvent m).floorBMax = m.floorBMax := by
    intro evs
    induction evs with
    | nil => intro _; rfl
    | cons e rest ih =>
      intro m; simp only [List.foldl_cons]
      have h1 : (applyAuthEvent m e).floorBMax = m.floorBMax := by
        cases e <;> simp [applyAuthEvent]; all_goals split <;> rfl
      exact (ih _).trans h1
  exact hP.trans (hA logs.authLog (initMatState F []))

private structure WriteProjection (m1 m2 : MatState) : Prop where
  rootIds : m1.rootIds = m2.rootIds
  scopes : m1.scopes = m2.scopes
  streams : m1.streams = m2.streams
  chans : m1.chans = m2.chans

private theorem applyAuthEvent_preserves_writeProj (m : MatState) (e : AuthEvent) :
    WriteProjection (applyAuthEvent m e) m := by
  cases e <;> simp only [applyAuthEvent]
  all_goals try exact ⟨rfl, rfl, rfl, rfl⟩
  · rename_i newAnchorOpt _
    cases newAnchorOpt <;> exact ⟨rfl, rfl, rfl, rfl⟩

private theorem applyWriteEvent_preserves_writeProj (s : StreamId) {m1 m2 : MatState}
    (h : WriteProjection m1 m2) (ev : WriteEvent) :
    WriteProjection (applyWriteEvent s m1 ev) (applyWriteEvent s m2 ev) := by
  rcases h with ⟨hRt, hSc, hSt, hCh⟩
  cases m1; cases m2
  dsimp only at hRt hSc hSt hCh
  subst hRt; subst hSc; subst hSt; subst hCh
  cases hp : ev.payload <;> simp only [applyWriteEvent, hp] <;>
    repeat (first | exact ⟨rfl, rfl, rfl, rfl⟩ | split)

private theorem applyChanEvent_preserves_writeProj (c : ChanId) (m : MatState) (ev : ChanEvent) :
    WriteProjection (applyChanEvent c m ev) m := by
  cases ev <;> simp only [applyChanEvent] <;>
    repeat (first | exact ⟨rfl, rfl, rfl, rfl⟩ | split)

private theorem writeProj_trans {m1 m2 m3 : MatState}
    (h1 : WriteProjection m1 m2) (h2 : WriteProjection m2 m3) : WriteProjection m1 m3 :=
  ⟨h1.rootIds.trans h2.rootIds, h1.scopes.trans h2.scopes, h1.streams.trans h2.streams, h1.chans.trans h2.chans⟩

private theorem writeProj_symm {m1 m2 : MatState} (h : WriteProjection m1 m2) : WriteProjection m2 m1 :=
  ⟨h.rootIds.symm, h.scopes.symm, h.streams.symm, h.chans.symm⟩

private theorem fold_writeProj_eq (F : FloorConfig) (logs : Logs) :
    WriteProjection (fold F logs)
      (logs.writeLogs.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) (initMatState F [])) := by
  have hAuth : ∀ (evs : List AuthEvent) (m : MatState),
      WriteProjection (evs.foldl applyAuthEvent m) m := by
    intro evs
    induction evs with
    | nil => intro _; exact ⟨rfl, rfl, rfl, rfl⟩
    | cons e rest ih =>
      intro m; simp only [List.foldl_cons]
      exact writeProj_trans (ih _) (applyAuthEvent_preserves_writeProj m e)
  have hWrite1 : ∀ (s : StreamId) (evs : List WriteEvent) {m1 m2 : MatState},
      WriteProjection m1 m2 →
      WriteProjection (evs.foldl (applyWriteEvent s) m1) (evs.foldl (applyWriteEvent s) m2) := by
    intro s evs
    induction evs with
    | nil => intro _ _ h; exact h
    | cons e rest ih => intro _ _ h; exact ih (applyWriteEvent_preserves_writeProj s h e)
  have hWriteAll : ∀ (ws : List (StreamId × List WriteEvent)) {m1 m2 : MatState},
      WriteProjection m1 m2 →
      WriteProjection
        (ws.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m1)
        (ws.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m2) := by
    intro ws
    induction ws with
    | nil => intro _ _ h; exact h
    | cons se rest ih => intro _ _ h; exact ih (hWrite1 se.1 se.2 h)
  have hChan1 : ∀ (c : ChanId) (evs : List ChanEvent) (m : MatState),
      WriteProjection (evs.foldl (applyChanEvent c) m) m := by
    intro c evs
    induction evs with
    | nil => intro _; exact ⟨rfl, rfl, rfl, rfl⟩
    | cons e rest ih =>
      intro m; simp only [List.foldl_cons]
      exact writeProj_trans (ih _) (applyChanEvent_preserves_writeProj c m e)
  have hChanAll : ∀ (cs : List (ChanId × List ChanEvent)) (m : MatState),
      WriteProjection (cs.foldl (fun acc x => x.2.foldl (applyChanEvent x.1) acc) m) m := by
    intro cs
    induction cs with
    | nil => intro _; exact ⟨rfl, rfl, rfl, rfl⟩
    | cons ce rest ih =>
      intro m; simp only [List.foldl_cons]
      exact writeProj_trans (ih _) (hChan1 ce.1 ce.2 m)
  have hInit : WriteProjection (initMatState F logs.writeLogs) (initMatState F []) := ⟨rfl, rfl, rfl, rfl⟩
  have h1 := writeProj_trans (hAuth logs.authLog (initMatState F logs.writeLogs)) hInit
  have h2 := hWriteAll logs.writeLogs h1
  let m2 := logs.writeLogs.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
    (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs))
  let m3 := logs.inLogs.foldl (fun acc x => x.2.foldl (applyChanEvent x.1) acc) m2
  have hEsc : WriteProjection (fold F logs) m3 := ⟨rfl, rfl, rfl, rfl⟩
  exact writeProj_trans hEsc (writeProj_trans (hChanAll logs.inLogs m2) h2)

private theorem fold_appendWrite_preserves_writeProj (F : FloorConfig) (logs : Logs)
    (s : StreamId) (prov : Provenance) (pay : WritePayload)
    (hNoOp : ∀ m seq, WriteProjection (applyWriteEvent s m { seq := seq, prov := prov, payload := pay }) m) :
    let logs' := (appendWriteEvent logs s prov pay).1
    WriteProjection (fold F logs') (fold F logs) := by
  have hWrite1 : ∀ (s' : StreamId) (evs : List WriteEvent) {m1 m2 : MatState},
      WriteProjection m1 m2 →
      WriteProjection (evs.foldl (applyWriteEvent s') m1) (evs.foldl (applyWriteEvent s') m2) := by
    intro s' evs
    induction evs with
    | nil => intro _ _ h; exact h
    | cons e rest ih => intro _ _ h; exact ih (applyWriteEvent_preserves_writeProj s' h e)
  have hWriteAll : ∀ (ws : List (StreamId × List WriteEvent)) {m1 m2 : MatState},
      WriteProjection m1 m2 →
      WriteProjection
        (ws.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m1)
        (ws.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m2) := by
    intro ws
    induction ws with
    | nil => intro _ _ h; exact h
    | cons se rest ih => intro _ _ h; exact ih (hWrite1 se.1 se.2 h)
  have hW : ∀ (ws : List (StreamId × List WriteEvent)) (m : MatState),
      WriteProjection
        ((assocSet ws s ((assocLookup ws s).getD [] ++
          [{ seq := ((assocLookup ws s).getD []).length, prov := prov, payload := pay }])).foldl
          (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m)
        (ws.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m) := by
    intro ws
    induction ws with
    | nil =>
      intro m
      simp only [assocLookup, Option.getD_none, List.nil_append, assocSet, List.foldl_cons, List.foldl_nil]
      exact hNoOp m 0
    | cons se rest ih =>
      intro m
      rcases se with ⟨s', evs'⟩
      simp only [assocSet, assocLookup]
      by_cases hEq : s' = s
      · subst s'
        simp only [↓reduceIte, Option.getD_some, List.foldl_cons, List.foldl_append, List.foldl_nil]
        exact hWriteAll rest (hNoOp _ evs'.length)
      · simp only [hEq, ↓reduceIte, List.foldl_cons]
        exact ih _
  intro logs'
  have h1 := fold_writeProj_eq F logs'
  have h2 := fold_writeProj_eq F logs
  dsimp only [logs', appendWriteEvent] at h1
  exact writeProj_trans h1 (writeProj_trans (hW logs.writeLogs (initMatState F [])) (writeProj_symm h2))

private theorem fold_appendWrite_appendFact_writeProj (F : FloorConfig) (logs : Logs)
    (s : StreamId) (prov : Provenance) (k : FactKey) (v : Val) :
    let logs' := (appendWriteEvent logs s prov (.appendFact k v)).1
    WriteProjection (fold F logs') (fold F logs) :=
  fold_appendWrite_preserves_writeProj F logs s prov (.appendFact k v) (fun _ _ => ⟨rfl, rfl, rfl, rfl⟩)

private theorem fold_appendChan_preserves_writeProj (F : FloorConfig) (logs : Logs)
    (c : ChanId) (ev : ChanEvent) :
    WriteProjection (fold F (appendChanEvent logs c ev).1) (fold F logs) := by
  have h1 := fold_writeProj_eq F (appendChanEvent logs c ev).1
  have h2 := fold_writeProj_eq F logs
  exact writeProj_trans h1 (writeProj_symm h2)

private theorem writeProj_targetScope_and_budget {m1 m2 : MatState}
    (hW : WriteProjection m1 m2) (hB : m1.floorBMax = m2.floorBMax) :
    (∀ tgt, targetScopeOf m1 tgt = targetScopeOf m2 tgt) ∧
    (∀ scp, scopeFuelBudget m1 scp = scopeFuelBudget m2 scp) := by
  refine ⟨?_, ?_⟩
  · intro tgt
    cases tgt with
    | watchStream s => unfold targetScopeOf streamScope; rw [hW.streams]
    | watchChan c => unfold targetScopeOf; rw [hW.chans]
  · intro scp
    unfold scopeFuelBudget; rw [hW.scopes, hB]

/-! ## O12 · Accountable Multi-Scope Delegation, Attenuation, Post-State Usage, & Transitive Cutoff -/

/- @tracks M6 -> [P40, P41, P42] -/
/- @tracks M11 -> [C3, P40, P41] -/

theorem lookupScopeCaps_intersectHumanRights (m : MatState) (root : HumanId)
    (caps : ScopeCapMap) (scp : ScopeId) (c : Cap)
    (h : c ∈ lookupScopeCaps (intersectHumanRights m root caps) scp) :
    c ∈ lookupScopeCaps caps scp ∧ c ∈ humanRights m root scp := by
  induction caps with
  | nil => simp [intersectHumanRights, lookupScopeCaps, assocLookup] at h
  | cons kv rest ih =>
    rcases kv with ⟨scp', cs⟩
    simp only [intersectHumanRights, List.map_cons, lookupScopeCaps, assocLookup] at h ⊢
    by_cases hEq : scp' = scp
    · subst hEq
      simp only [↓reduceIte, Option.getD_some] at h ⊢
      exact (mem_interList_iff c cs (humanRights m root scp')).mp h
    · simp only [hEq, ↓reduceIte] at h ⊢
      exact ih h

theorem lookupScopeCaps_intersectScopeMaps (par child : ScopeCapMap) (scp : ScopeId) (c : Cap)
    (h : c ∈ lookupScopeCaps (intersectScopeMaps par child) scp) :
    c ∈ lookupScopeCaps child scp ∧ c ∈ lookupScopeCaps par scp := by
  induction child with
  | nil => simp [intersectScopeMaps, lookupScopeCaps, assocLookup] at h
  | cons kv rest ih =>
    rcases kv with ⟨scp', cs⟩
    simp only [intersectScopeMaps, List.map_cons, lookupScopeCaps, assocLookup] at h ⊢
    by_cases hEq : scp' = scp
    · subst hEq
      simp only [↓reduceIte, Option.getD_some] at h ⊢
      exact (mem_interList_iff c cs (lookupScopeCaps par scp')).mp h
    · simp only [hEq, ↓reduceIte] at h ⊢
      exact ih h

/-- Arbitrary-depth inductive soundness of `validChainAux`. -/
theorem validChainAux_sound :
    ∀ (fuel : Nat) (m : MatState) (τ : Tick) (caller : AgentId) (delId : DelId)
      (root : HumanId) (effR : ScopeCapMap) (chain : List DelId),
      validChainAux fuel m τ caller delId = some (root, effR, chain) →
      isEnrolled m root = true ∧
      chain ≠ [] ∧
      chain.Nodup ∧
      delId ∈ chain ∧
      (∃ dLeaf, lookupDel m delId = some dLeaf ∧ dLeaf.grantee = caller) ∧
      (∀ scp c, c ∈ lookupScopeCaps effR scp → c ∈ humanRights m root scp) ∧
      (∀ dId, dId ∈ chain →
        ∃ d, lookupDel m dId = some d ∧
          dId ∉ m.revokedDels ∧
          (∀ tExp, d.expiresAt = some tExp → τ < tExp) ∧
          (∀ lim, d.life = .bounded lim → lookupDelUses m dId < lim) ∧
          (∀ scp c, c ∈ lookupScopeCaps effR scp → c ∈ lookupScopeCaps d.caps scp)) := by
  intro fuel
  induction fuel with
  | zero => intro _ _ _ _ _ _ _ h; simp [validChainAux] at h
  | succ n ih =>
    intro m τ caller delId root effR chain h
    unfold validChainAux at h
    cases hDel : lookupDel m delId with
    | none => rw [hDel] at h; cases h
    | some d =>
      rw [hDel] at h
      have hIdEq : d.delId = delId := by
        unfold lookupDel at hDel
        exact of_decide_eq_true (List.find?_some (p := fun x : Delegation => decide (x.delId = delId)) hDel)
      dsimp only at h
      cases hGrEq : decide (d.grantee = caller) with
      | false => rw [hGrEq] at h; simp at h
      | true =>
        cases hRevEq : memB d.delId m.revokedDels with
        | true => rw [hGrEq, hRevEq] at h; simp at h
        | false =>
          have hExp : ∀ tExp, d.expiresAt = some tExp → τ < tExp := by
            intro tExp ht
            cases hLt : decide (τ < tExp) with
            | true => exact of_decide_eq_true hLt
            | false => simp [hGrEq, hRevEq, ht, hLt] at h
          have hUses : ∀ lim, d.life = .bounded lim → lookupDelUses m delId < lim := by
            intro lim hl
            cases hLt : decide (lookupDelUses m d.delId < lim) with
            | true => rw [← hIdEq]; exact of_decide_eq_true hLt
            | false =>
              cases hE : d.expiresAt <;> simp [hGrEq, hRevEq, hl, hLt, hE] at h
          have hGrantee : d.grantee = caller := of_decide_eq_true hGrEq
          have hNotRev : delId ∉ m.revokedDels := by
            intro hMem
            have hMb := (memB_iff d.delId m.revokedDels).mpr (hIdEq ▸ hMem)
            rw [hMb] at hRevEq; cases hRevEq
          have hStrip : ∀ {c : Bool} {b : Option (HumanId × ScopeCapMap × List DelId)} {x},
              (if (!c) = true then none else b) = some x → b = some x := by
            intro c b x hc; cases c <;> simp at hc; exact hc
          have hIfSome : ∀ {c : Bool} {a x : HumanId × ScopeCapMap × List DelId},
              (if c = true then some a else none) = some x → a = x := by
            intro c a x hc; cases c <;> simp at hc; exact hc
          have h := hStrip h
          cases hPar : d.parent with
          | none =>
            cases hGr : d.grantor with
            | agt _ _ => rw [hPar, hGr] at h; cases h
            | hum root0 =>
              rw [hPar, hGr] at h; dsimp at h
              by_cases hEnr : isEnrolled m root0 = true
              · simp only [hEnr, ↓reduceIte] at h
                cases h
                refine ⟨hEnr, by simp, List.nodup_cons.mpr ⟨by simp, List.nodup_nil⟩, by simp [hIdEq], ⟨d, rfl, hGrantee⟩, ?_, ?_⟩
                · intro scp c hc
                  exact (lookupScopeCaps_intersectHumanRights m root d.caps scp c hc).2
                · intro dId hdMem
                  simp only [List.mem_singleton] at hdMem
                  subst hdMem
                  refine ⟨d, hIdEq ▸ hDel, hIdEq ▸ hNotRev, hExp, hIdEq ▸ hUses, ?_⟩
                  intro scp c hc
                  exact (lookupScopeCaps_intersectHumanRights m root d.caps scp c hc).1
              · simp [hEnr] at h
          | some parId =>
            cases hGr : d.grantor with
            | hum _ => rw [hPar, hGr] at h; cases h
            | agt parAgent parDelId =>
              rw [hPar, hGr] at h; dsimp at h
              by_cases hParNe : parId ≠ parDelId
              · simp [hParNe] at h
              · simp only [hParNe, ↓reduceIte] at h
                cases hParRec : lookupDel m parId with
                | none => rw [hParRec] at h; cases h
                | some parRec =>
                  cases hParVc : validChainAux n m τ parAgent parId with
                  | none => rw [hParRec, hParVc] at h; cases h
                  | some parRes =>
                    rcases parRes with ⟨rootP, parEff, parChain⟩
                    rw [hParRec, hParVc] at h; dsimp at h
                    cases hAcyc : memB d.delId parChain with
                    | true => rw [hAcyc] at h; simp at h
                    | false =>
                      have hEqRes := hIfSome h
                      cases hEqRes
                      rcases ih m τ parAgent parId root parEff parChain hParVc with
                        ⟨hEnrP, _, hNodupP, _, _, hHumP, hLinksP⟩
                      have hNotInPar : d.delId ∉ parChain := by
                        intro hm
                        have hmb := (memB_iff d.delId parChain).mpr hm
                        rw [hmb] at hAcyc; cases hAcyc
                      have hNodupApp : (parChain ++ [d.delId]).Nodup := by
                        rw [List.nodup_append]
                        refine ⟨hNodupP, List.nodup_cons.mpr ⟨by simp, List.nodup_nil⟩, ?_⟩
                        intro x hx y hy hEq
                        simp only [List.mem_singleton] at hy
                        subst hy; subst hEq
                        exact hNotInPar hx
                      refine ⟨hEnrP, by simp, hNodupApp, by simp [hIdEq], ⟨d, rfl, hGrantee⟩, ?_, ?_⟩
                      · intro scp c hc
                        have hcPar := (lookupScopeCaps_intersectScopeMaps parEff d.caps scp c hc).2
                        exact hHumP scp c hcPar
                      · intro dId hdMem
                        simp only [List.mem_append, List.mem_singleton] at hdMem
                        cases hdMem with
                        | inl hInPar =>
                          rcases hLinksP dId hInPar with ⟨dAnc, hAncDel, hAncRev, hAncExp, hAncUses, hAncCaps⟩
                          refine ⟨dAnc, hAncDel, hAncRev, hAncExp, hAncUses, ?_⟩
                          intro scp c hc
                          exact hAncCaps scp c (lookupScopeCaps_intersectScopeMaps parEff d.caps scp c hc).2
                        | inr hIsSelf =>
                          subst hIsSelf
                          refine ⟨d, hIdEq ▸ hDel, hIdEq ▸ hNotRev, hExp, hIdEq ▸ hUses, ?_⟩
                          intro scp c hc
                          exact (lookupScopeCaps_intersectScopeMaps parEff d.caps scp c hc).1

theorem recordDelUse_fold_mono (chain : List DelId) (uses : List (DelId × Nat)) (dId : DelId) :
    (assocLookup uses dId).getD 0 ≤
    (assocLookup (chain.foldl (fun acc d => assocSet acc d ((assocLookup acc d).getD 0 + 1)) uses) dId).getD 0 := by
  induction chain generalizing uses with
  | nil => exact Nat.le_refl _
  | cons x rest ih =>
    simp only [List.foldl_cons]
    have hStep : (assocLookup uses dId).getD 0 ≤
        (assocLookup (assocSet uses x ((assocLookup uses x).getD 0 + 1)) dId).getD 0 := by
      by_cases hEq : x = dId
      · subst hEq; rw [assocLookup_set_same]; simp
      · rw [assocLookup_set_other _ _ _ _ hEq]; exact Nat.le_refl _
    exact Nat.le_trans hStep (ih _)

theorem recordDelUse_increments_every_member (chain : List DelId) (uses : List (DelId × Nat))
    (dId : DelId) (hMem : dId ∈ chain) :
    (assocLookup uses dId).getD 0 + 1 ≤
    (assocLookup (chain.foldl (fun acc d => assocSet acc d ((assocLookup acc d).getD 0 + 1)) uses) dId).getD 0 := by
  induction chain generalizing uses with
  | nil => cases hMem
  | cons x rest ih =>
    simp only [List.foldl_cons]
    simp only [List.mem_cons] at hMem
    cases hMem with
    | inl hEq =>
      subst hEq
      have hSet : (assocLookup (assocSet uses dId ((assocLookup uses dId).getD 0 + 1)) dId).getD 0 =
          (assocLookup uses dId).getD 0 + 1 := by
        rw [assocLookup_set_same]; rfl
      exact Nat.le_trans (Nat.le_of_eq hSet.symm)
        (recordDelUse_fold_mono rest (assocSet uses dId ((assocLookup uses dId).getD 0 + 1)) dId)
    | inr hm =>
      have hStep : (assocLookup uses dId).getD 0 ≤
          (assocLookup (assocSet uses x ((assocLookup uses x).getD 0 + 1)) dId).getD 0 := by
        by_cases hEq : x = dId
        · subst hEq; rw [assocLookup_set_same]; simp
        · rw [assocLookup_set_other _ _ _ _ hEq]; exact Nat.le_refl _
      have hRec := ih (assocSet uses x ((assocLookup uses x).getD 0 + 1)) hm
      omega

private theorem applyStagedEffectsGo_preserves_delUses (m : MatState) (actor : Actor)
    (root : HumanId) (prov : Provenance) :
    ∀ (effs : List StagedEffect) (l : Logs) (ids usedIds : List Nat)
      (tgts : List (WatchTarget × Nat)) (l' : Logs) (tgts' : List (WatchTarget × Nat))
      (F : FloorConfig),
      applyStagedEffectsGo m actor root prov effs l ids usedIds tgts = some (l', tgts') →
      (l'.authLog.foldl applyAuthEvent (initMatState F [])).delUses =
      (l.authLog.foldl applyAuthEvent (initMatState F [])).delUses := by
  intro effs
  induction effs with
  | nil =>
    intro l ids usedIds tgts l' tgts' F h
    simp [applyStagedEffectsGo] at h
    rcases h with ⟨rfl, _⟩; rfl
  | cons eff rest ih =>
    intro l ids usedIds tgts l' tgts' F h
    cases eff with
    | stageWriteFact s k v =>
      dsimp only [applyStagedEffectsGo] at h
      have hEq := ih _ _ _ _ _ _ F h
      simpa [appendWriteEvent] using hEq
    | stageSubmitAsk c req vis pay =>
      dsimp only [applyStagedEffectsGo] at h
      cases ids with
      | nil => cases h
      | cons idNat restIds =>
        dsimp only at h
        split at h
        · cases h
        · have hEq := ih _ _ _ _ _ _ F h
          simpa [appendChanEvent] using hEq
    | stageExtObs obsS π arg obs fk =>
      dsimp only [applyStagedEffectsGo] at h
      have hEq := ih _ _ _ _ _ _ F h
      simpa [appendWriteEvent] using hEq
    | stageMintDelegate grantee caps life tExp =>
      dsimp only [applyStagedEffectsGo] at h
      cases ids with
      | nil => cases h
      | cons idNat restIds =>
        dsimp only at h
        split at h
        · cases h
        · have hEq := ih _ _ _ _ _ _ F h
          rw [hEq]
          simp [appendAuthEvent, List.foldl_append, applyAuthEvent]
    | stageUpdatePolicy scp upd =>
      dsimp only [applyStagedEffectsGo] at h
      cases hCs : scopeControlStream m scp with
      | none => rw [hCs] at h; cases h
      | some cs =>
        rw [hCs] at h; dsimp only at h
        have hEq := ih _ _ _ _ _ _ F h
        simpa [appendWriteEvent] using hEq
    | stageGrantAccess scp p grantCut =>
      dsimp only [applyStagedEffectsGo] at h
      cases hCs : scopeControlStream m scp with
      | none => rw [hCs] at h; cases h
      | some cs =>
        rw [hCs] at h; dsimp only at h
        have hEq := ih _ _ _ _ _ _ F h
        simpa [appendWriteEvent] using hEq

private theorem if_true_some_eq {α : Type} {c : Bool} {a b : α}
    (h : (if c = true then some a else none) = some b) : a = b := by
  cases c <;> simp at h; exact h

private theorem if_false_none_eq {α : Type} {c : Bool} {x : Option α} {b : α}
    (h : (if c = true then none else x) = some b) : x = some b := by
  cases c <;> simp at h; exact h

private theorem if_prop_false_none_eq {α : Type} {P : Prop} [Decidable P] {x : Option α} {b : α}
    (h : (if P then none else x) = some b) : x = some b := by
  by_cases hp : P
  · simp [hp] at h
  · simp [hp] at h; exact h

private theorem execAgentAction_preserves_delUses
    (W : World) (m : MatState) (ag : AgentId) (delId : DelId)
    (root : HumanId) (effR : ScopeCapMap) (chain : List DelId)
    (act : AgentAction) (l1 : Logs) (tgts : List (WatchTarget × Nat))
    (obs' : List (HumanId × List Observation))
    (h : execAgentAction W m ag delId root effR chain act = some (l1, tgts, obs')) :
    (l1.authLog.foldl applyAuthEvent (initMatState W.F [])).delUses =
    (W.logs.authLog.foldl applyAuthEvent (initMatState W.F [])).delUses := by
  cases act with
  | idle =>
    dsimp only [execAgentAction] at h; cases h; rfl
  | appendFact s k v =>
    dsimp only [execAgentAction] at h
    have hEq := if_true_some_eq h; cases hEq; rfl
  | grantDelegation newDelId grantee caps life expiresAt =>
    dsimp only [execAgentAction] at h
    have h := if_false_none_eq h
    cases hPar : lookupDel m delId with
    | none => rw [hPar] at h; cases h
    | some parRec =>
      rw [hPar] at h; dsimp only at h
      have hEq := if_true_some_eq h
      cases hEq
      simp [appendAuthEvent, List.foldl_append, applyAuthEvent]
  | revokeDelegation targetDelId =>
    dsimp only [execAgentAction] at h
    have hEq := if_true_some_eq h
    cases hEq
    simp [appendAuthEvent, List.foldl_append, applyAuthEvent]
  | submitAsk c askId vis req payload =>
    dsimp only [execAgentAction] at h
    cases hCh : assocLookup m.chans c with
    | none => rw [hCh] at h; cases h
    | some cm =>
      rw [hCh] at h; dsimp only at h
      have h := if_false_none_eq (if_false_none_eq (if_false_none_eq (if_false_none_eq h)))
      cases h; rfl
  | forwardAsk cSrc srcAskId cDst dstAskId vis attemptedReq =>
    dsimp only [execAgentAction] at h
    have h := if_prop_false_none_eq h
    cases hCS : assocLookup m.chans cSrc with
    | none => rw [hCS] at h; cases h
    | some srcCm =>
      cases hAsk : assocLookup m.asks (cSrc, srcAskId) with
      | none => rw [hCS, hAsk] at h; cases h
      | some orig =>
        cases hCD : assocLookup m.chans cDst with
        | none => rw [hCS, hAsk, hCD] at h; cases h
        | some dstCm =>
          rw [hCS, hAsk, hCD] at h; dsimp only at h
          have h := if_prop_false_none_eq h
          have h := if_false_none_eq h
          have h := if_prop_false_none_eq h
          have h := if_false_none_eq (if_false_none_eq (if_false_none_eq (if_false_none_eq (if_false_none_eq (if_false_none_eq h)))))
          cases h; rfl
  | clarifyAsk c askId newReq extraPayload =>
    dsimp only [execAgentAction] at h
    cases hCh : assocLookup m.chans c with
    | none => rw [hCh] at h; cases h
    | some cm =>
      cases hAsk : assocLookup m.asks (c, askId) with
      | none => rw [hCh, hAsk] at h; cases h
      | some ask =>
        rw [hCh, hAsk] at h; dsimp only at h
        have h := if_false_none_eq (if_false_none_eq (if_prop_false_none_eq (if_prop_false_none_eq h)))
        cases h; rfl
  | replyAndTriage c askId boundary =>
    dsimp only [execAgentAction] at h
    cases hCh : assocLookup m.chans c with
    | none => rw [hCh] at h; cases h
    | some cm =>
      cases hA : assocLookup m.asks (c, askId) with
      | none => rw [hCh, hA] at h; cases h
      | some ask =>
        rw [hCh, hA] at h; dsimp only at h
        have h := if_false_none_eq (if_false_none_eq (if_prop_false_none_eq h))
        cases h; cases boundary <;> rfl
  | proposePromotion c propId bundle =>
    dsimp only [execAgentAction] at h
    cases hCh : assocLookup m.chans c with
    | none => rw [hCh] at h; cases h
    | some cm =>
      rw [hCh] at h; dsimp only at h
      have h := if_false_none_eq (if_false_none_eq h)
      cases h; rfl
  | approvePromotion c propId bundle =>
    dsimp only [execAgentAction] at h
    cases hCh : assocLookup m.chans c with
    | none => rw [hCh] at h; cases h
    | some cm =>
      cases hP : assocLookup m.proposals (c, propId) with
      | none => rw [hCh, hP] at h; cases h
      | some prop =>
        rw [hCh, hP] at h; dsimp only at h
        have h := if_false_none_eq (if_false_none_eq (if_false_none_eq h))
        cases h; rfl
  | commitPromotion c sT propId bundle =>
    dsimp only [execAgentAction] at h
    cases hCh : assocLookup m.chans c with
    | none => rw [hCh] at h; cases h
    | some cm =>
      cases hSc : streamScope m sT with
      | none => rw [hCh, hSc] at h; cases h
      | some scpT =>
        rw [hCh, hSc] at h; dsimp only at h
        have hFoldAuth : ∀ (b : List (Sym × RevId)) (accL : Logs) (accT : List (WatchTarget × Nat)),
            (b.foldl (fun p sr =>
              let (lNext, seq) := appendWriteEvent p.1 sT { root := .human root, chain := chain }
                (.reanchorRev sr.2 (decide (scopeVis m scpT = some Visibility.pub)) (some sr.1))
              (lNext, p.2 ++ [(WatchTarget.watchStream sT, seq)])) (accL, accT)).1.authLog = accL.authLog := by
          intro b
          induction b with
          | nil => intro _ _; rfl
          | cons sr rest ih =>
            intro accL accT; simp only [List.foldl_cons]; exact (ih _ _).trans rfl
        have h := if_false_none_eq (if_false_none_eq (if_false_none_eq (if_false_none_eq (if_false_none_eq h))))
        cases h
        dsimp only [appendChanEvent]
        rw [hFoldAuth]
  | updatePolicy scp upd =>
    dsimp only [execAgentAction] at h
    cases hCs : scopeControlStream m scp with
    | none => rw [hCs] at h; cases h
    | some cs =>
      rw [hCs] at h; dsimp only at h
      have hEq := if_true_some_eq h; cases hEq; rfl
  | readFact s k =>
    dsimp only [execAgentAction] at h
    cases hLv : latestVisibleFact m W.tau (.agt ag delId) s k with
    | none => rw [hLv] at h; cases h
    | some sv => rw [hLv] at h; cases h; rfl
  | resolveSymbol v sym =>
    dsimp only [execAgentAction] at h; cases h; rfl
  | runQuery q =>
    dsimp only [execAgentAction] at h; cases h; rfl
  | inspectInventory v =>
    dsimp only [execAgentAction] at h
    cases hInv : exportInventory m W.tau (.agt ag delId) v with
    | none => rw [hInv] at h; cases h
    | some inv => rw [hInv] at h; cases h; rfl
  | invokeTool revId handle freshIds =>
    dsimp only [execAgentAction] at h
    have h := if_false_none_eq h
    cases hR : assocLookup m.revs revId with
    | none => rw [hR] at h; cases h
    | some revRec =>
      rw [hR] at h; dsimp only at h
      cases hPay : revRec.payload with
      | doc _ => rw [hPay] at h; cases h
      | query _ => rw [hPay] at h; cases h
      | authDesc _ => rw [hPay] at h; cases h
      | code prog =>
        rw [hPay] at h; dsimp only at h
        cases hEp : execProg W.F m W.tau (.agt ag delId) root handle W.E prog with
        | none => rw [hEp] at h; cases h
        | some effs =>
          rw [hEp] at h; dsimp only at h
          cases hAp : applyStagedEffects m (.agt ag delId) root { root := .human root, chain := chain }
              W.logs freshIds effs with
          | none => rw [hAp] at h; cases h
          | some lt =>
            rcases lt with ⟨l', tgts'⟩
            rw [hAp] at h; cases h
            exact applyStagedEffectsGo_preserves_delUses m (.agt ag delId) root
              { root := .human root, chain := chain } effs W.logs freshIds [] [] l1 tgts W.F hAp

private theorem reactEnvAuthorized_validChain {m : MatState} {τ : Tick} {env : ReactEnv}
    {root : HumanId} {effR : ScopeCapMap} {chain : List DelId}
    (h : reactEnvAuthorized m τ env = some (root, effR, chain)) :
    validChain m τ env.agentId env.agentDelId = some (root, effR, chain) := by
  unfold reactEnvAuthorized at h
  cases hV : validChain m τ env.agentId env.agentDelId with
  | none => rw [hV] at h; cases h
  | some r2 =>
    rw [hV] at h; dsimp only at h
    cases hT : env.target with
    | watchStream s =>
      rw [hT] at h; dsimp only at h
      cases hS : streamScope m s with
      | none => rw [hS] at h; cases h
      | some scp =>
        rw [hS] at h; dsimp only at h
        split at h
        · cases h; rfl
        · cases h
    | watchChan c =>
      rw [hT] at h; dsimp only at h
      cases hCh : assocLookup m.chans c with
      | none => rw [hCh] at h; cases h
      | some cm =>
        cases hA : assocLookup m.asks (c, ⟨env.eventSeq⟩) with
        | none => rw [hCh, hA] at h; cases h
        | some ask =>
          rw [hCh, hA] at h; dsimp only at h
          split at h
          · cases h; rfl
          · cases h

private theorem validChain_none_of_revoked (m : MatState) (τ : Tick) (caller : AgentId) (delId : DelId)
    (hRev : delId ∈ m.revokedDels) :
    validChain m τ caller delId = none := by
  cases hVc : validChain m τ caller delId with
  | none => rfl
  | some res =>
    rcases res with ⟨root, effR, chain⟩
    rcases validChainAux_sound m.delegations.length m τ caller delId root effR chain hVc with
      ⟨_, _, _, hMem, _, _, hLinks⟩
    rcases hLinks delId hMem with ⟨_, _, hNotRev, _, _, _⟩
    exact False.elim (hNotRev hRev)

theorem Safe_AccountableDelegation_Attenuation_And_Cutoff :
    -- 1. Arbitrary-depth validChain soundness & pointwise monotonic attenuation
    (∀ m τ caller delId root effR chain,
      validChain m τ caller delId = some (root, effR, chain) →
      isEnrolled m root = true ∧
      chain ≠ [] ∧
      (∃ dLeaf, lookupDel m delId = some dLeaf ∧ dLeaf.grantee = caller) ∧
      (∀ scp c, c ∈ lookupScopeCaps effR scp → c ∈ humanRights m root scp) ∧
      (∀ dId, dId ∈ chain →
        ∃ d, lookupDel m dId = some d ∧ dId ∉ m.revokedDels ∧
          (∀ tExp, d.expiresAt = some tExp → τ < tExp) ∧
          (∀ lim, d.life = .bounded lim → lookupDelUses m dId < lim) ∧
          (∀ scp c, c ∈ lookupScopeCaps effR scp → c ∈ lookupScopeCaps d.caps scp))) ∧
    -- 2. Genuine POST-STATE `fold W'.F W'.logs` ancestor usage charging across entire chain
    (∀ W W' idx act allocs env,
      W.qReact[idx]? = some env →
      step W (.auto (.execReactAgent idx act allocs)) W' →
      ∃ root effR chain,
        validChain (fold W.F W.logs) W.tau env.agentId env.agentDelId = some (root, effR, chain) ∧
        AuthEvent.recordDelUse chain ∈ W'.logs.authLog ∧
        (∀ dId, dId ∈ chain →
          lookupDelUses (fold W.F W.logs) dId + 1 ≤
          lookupDelUses (fold W'.F W'.logs) dId)) ∧
    -- 3. Any revoked ancestor immediately invalidates every descendant chain
    (∀ m τ caller delId root effR chain dRev,
      validChain m τ caller delId = some (root, effR, chain) →
      dRev ∈ chain →
      dRev ∈ m.revokedDels → False) ∧
    -- 4a. Human `ExtAct.revokeDelegation`: session-checked authorization AND post-state cutoff in W'
    (∀ W W' sid targetDelId,
      step W (.ext (.revokeDelegation sid targetDelId)) W' →
      (∃ p, activeHumanSession (fold W.F W.logs) W.tau sid = some p ∧
        canRevokeDelegationHumanSession (fold W.F W.logs) W.tau p.1 p.2 targetDelId = true) ∧
      targetDelId ∈ (fold W'.F W'.logs).revokedDels ∧
      (∀ caller delId root effR chain,
        validChain (fold W'.F W'.logs) W'.tau caller delId = some (root, effR, chain) →
        targetDelId ∉ chain) ∧
      (∀ caller, validChain (fold W'.F W'.logs) W'.tau caller targetDelId = none)) ∧
    -- 4b. Agent `AgentAction.revokeDelegation`: authorization AND post-state cutoff in W'
    (∀ W W' idx targetDelId allocs env,
      W.qReact[idx]? = some env →
      step W (.auto (.execReactAgent idx (.revokeDelegation targetDelId) allocs)) W' →
      canRevokeDelegation (fold W.F W.logs) W.tau (.agt env.agentId env.agentDelId) targetDelId = true ∧
      targetDelId ∈ (fold W'.F W'.logs).revokedDels ∧
      (∀ caller delId root effR chain,
        validChain (fold W'.F W'.logs) W'.tau caller delId = some (root, effR, chain) →
        targetDelId ∉ chain) ∧
      (∀ caller, validChain (fold W'.F W'.logs) W'.tau caller targetDelId = none)) ∧
    -- 5. Delegation minting & watch registration gates (blocks admin-login & watch-hijack bypasses)
    (∀ W W' sid delId grantee caps life expiresAt,
      step W (.ext (.grantDelegation sid delId grantee caps life expiresAt)) W' →
      ∃ p, activeHumanSession (fold W.F W.logs) W.tau sid = some p ∧
        ∀ scp cs, (scp, cs) ∈ caps →
          subsetB cs (humanRights (fold W.F W.logs) p.1 scp) = true ∧
          sessionCanExerciseCaps (fold W.F W.logs) scp p.2 cs = true) ∧
    (∀ W W' sid wid target mode,
      step W (.ext (.registerWatch sid wid target mode)) W' →
      ∃ p, activeHumanSession (fold W.F W.logs) W.tau sid = some p ∧
        watchTargetAllowed (fold W.F W.logs) p.1 target = true ∧
        watchModeAllowed (fold W.F W.logs) p.1 mode = true) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · -- 1. validChain soundness
    intro m τ caller delId root effR chain h
    rcases validChainAux_sound m.delegations.length m τ caller delId root effR chain h with
      ⟨hEnr, hNe, _, _, hLeaf, hHum, hLinks⟩
    exact ⟨hEnr, hNe, hLeaf, hHum, hLinks⟩
  · -- 2. Post-state `fold W'.F W'.logs` ancestor usage charging
    intro W W' idx act allocs env hGet hStep
    dsimp only [step, execStep, execAutoAct] at hStep
    rw [hGet] at hStep; dsimp only at hStep
    split at hStep
    · cases hStep
    · cases hAuth : reactEnvAuthorized (fold W.F W.logs) W.tau env with
      | none => rw [hAuth] at hStep; cases hStep
      | some res =>
        rcases res with ⟨root, effR, chain⟩
        rw [hAuth] at hStep; dsimp only at hStep
        cases hAct : execAgentAction W (fold W.F W.logs) env.agentId env.agentDelId root effR chain act with
        | none => rw [hAct] at hStep; cases hStep
        | some resAct =>
          rcases resAct with ⟨l1, tgts, obs'⟩
          rw [hAct] at hStep; dsimp only at hStep
          cases hRe : buildReactEnvs (fold W.F (appendAuthEvent l1 (.recordDelUse chain))) tgts (env.fuel - 1) allocs with
          | none => rw [hRe] at hStep; cases hStep
          | some newReacts =>
            rw [hRe] at hStep; cases hStep
            have hVc := reactEnvAuthorized_validChain hAuth
            have hPreUses := (fold_authProj_eq W.F W.logs).delUses
            have hL1Uses := execAgentAction_preserves_delUses W (fold W.F W.logs) env.agentId env.agentDelId
              root effR chain act l1 tgts obs' hAct
            have hPostUses := (fold_authProj_eq W.F (appendAuthEvent l1 (.recordDelUse chain))).delUses
            refine ⟨root, effR, chain, hVc, by simp [appendAuthEvent], ?_⟩
            intro dId hdMem
            unfold lookupDelUses
            rw [hPostUses, hPreUses]
            dsimp only [appendAuthEvent]
            rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
            dsimp only [applyAuthEvent]
            rw [hL1Uses]
            exact recordDelUse_increments_every_member chain
              (W.logs.authLog.foldl applyAuthEvent (initMatState W.F [])).delUses dId hdMem
  · -- 3. Revoked ancestor invalidates descendant
    intro m τ caller delId root effR chain dRev hVc hIn hRev
    rcases validChainAux_sound m.delegations.length m τ caller delId root effR chain hVc with
      ⟨_, _, _, _, _, _, hLinks⟩
    rcases hLinks dRev hIn with ⟨_, _, hNotRev, _, _, _⟩
    exact hNotRev hRev
  · -- 4a. Human revokeDelegation + post-state cutoff
    intro W W' sid targetDelId h
    dsimp only [step, execStep, execExtAct] at h
    cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rw [hSess] at h; cases h
    | some pm =>
      rw [hSess] at h; dsimp only at h
      split at h
      · rename_i hCan
        cases h
        have hRevMem : targetDelId ∈ (fold W.F (appendAuthEvent W.logs (.revokeDelegation targetDelId
            { root := .human pm.1, chain := [] }))).revokedDels := by
          rw [(fold_authProj_eq W.F _).revokedDels]
          dsimp only [appendAuthEvent]
          rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
          dsimp only [applyAuthEvent]
          exact (mem_insertUnique_iff targetDelId targetDelId _).mpr (Or.inl rfl)
        refine ⟨⟨pm, rfl, hCan⟩, hRevMem, ?_, ?_⟩
        · intro caller delId root effR chain hVc hIn
          rcases validChainAux_sound _ _ _ _ _ _ _ _ hVc with ⟨_, _, _, _, _, _, hLinks⟩
          rcases hLinks targetDelId hIn with ⟨_, _, hNotRev, _, _, _⟩
          exact hNotRev hRevMem
        · intro caller
          exact validChain_none_of_revoked _ _ caller targetDelId hRevMem
      · cases h
  · -- 4b. Agent revokeDelegation + post-state cutoff
    intro W W' idx targetDelId allocs env hGet hStep
    dsimp only [step, execStep, execAutoAct] at hStep
    rw [hGet] at hStep; dsimp only at hStep
    split at hStep
    · cases hStep
    · cases hAuth : reactEnvAuthorized (fold W.F W.logs) W.tau env with
      | none => rw [hAuth] at hStep; cases hStep
      | some res =>
        rcases res with ⟨root, effR, chain⟩
        rw [hAuth] at hStep; dsimp only at hStep
        cases hAct : execAgentAction W (fold W.F W.logs) env.agentId env.agentDelId root effR chain
            (.revokeDelegation targetDelId) with
        | none => rw [hAct] at hStep; cases hStep
        | some resAct =>
          rcases resAct with ⟨l1, tgts, obs'⟩
          rw [hAct] at hStep; dsimp only at hStep
          cases hRe : buildReactEnvs (fold W.F (appendAuthEvent l1 (.recordDelUse chain))) tgts (env.fuel - 1) allocs with
          | none => rw [hRe] at hStep; cases hStep
          | some newReacts =>
            rw [hRe] at hStep; cases hStep
            dsimp only [execAgentAction] at hAct
            split at hAct
            · rename_i hCanRev
              cases hAct
              have hRevMem : targetDelId ∈ (fold W.F (appendAuthEvent (appendAuthEvent W.logs
                  (.revokeDelegation targetDelId { root := .human root, chain := chain }))
                  (.recordDelUse chain))).revokedDels := by
                rw [(fold_authProj_eq W.F _).revokedDels]
                dsimp only [appendAuthEvent]
                rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
                dsimp only [applyAuthEvent]
                rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
                dsimp only [applyAuthEvent]
                exact (mem_insertUnique_iff targetDelId targetDelId _).mpr (Or.inl rfl)
              refine ⟨hCanRev, hRevMem, ?_, ?_⟩
              · intro caller delId root' effR' chain' hVc hIn
                rcases validChainAux_sound _ _ _ _ _ _ _ _ hVc with ⟨_, _, _, _, _, _, hLinks⟩
                rcases hLinks targetDelId hIn with ⟨_, _, hNotRev, _, _, _⟩
                exact hNotRev hRevMem
              · intro caller
                exact validChain_none_of_revoked _ _ caller targetDelId hRevMem
            · cases hAct
  · -- 5a. ExtAct.grantDelegation sessionCanExerciseCaps + humanRights
    intro W W' sid delId grantee caps life expiresAt h
    dsimp only [step, execStep, execExtAct] at h
    cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rw [hSess] at h; cases h
    | some pm =>
      rw [hSess] at h; dsimp only at h
      split at h
      · cases h
      · split at h
        · rename_i hOkCaps
          refine ⟨pm, rfl, ?_⟩
          intro scp cs hMem
          have hEntry := (List.all_eq_true.mp hOkCaps) (scp, cs) hMem
          exact Bool.and_eq_true_iff.mp hEntry
        · cases h
  · -- 5b. ExtAct.registerWatch watchTargetAllowed + watchModeAllowed
    intro W W' sid wid target mode h
    dsimp only [step, execStep, execExtAct] at h
    cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rw [hSess] at h; cases h
    | some pm =>
      rw [hSess] at h; dsimp only at h
      split at h
      · cases h
      · split at h
        · cases h
        · rename_i hNotBad
          have hOk : (watchTargetAllowed (fold W.F W.logs) pm.1 target &&
                      watchModeAllowed (fold W.F W.logs) pm.1 mode) = true := by
            cases hb : (watchTargetAllowed (fold W.F W.logs) pm.1 target &&
                        watchModeAllowed (fold W.F W.logs) pm.1 mode) with
            | true => rfl
            | false => simp [hb] at hNotBad
          have ⟨hTgt, hMode⟩ := Bool.and_eq_true_iff.mp hOk
          exact ⟨pm, rfl, hTgt, hMode⟩

/-! ### Constructive Arbitrary-`D ≥ 1` Reachable Delegation Chain From `Falsify.W0` -/

private def dBaseBundle : BundleIds := { str := ⟨200⟩, scp := ⟨200⟩, vw := ⟨200⟩, ch := ⟨200⟩ }
private def dBaseCaps : ScopeCapMap := [(dBaseBundle.scp, [.readData, .writeData, .delegateAuthority])]

private def dChainDel (i : Nat) : Delegation :=
  match i with
  | 0 =>
      { delId := ⟨1000⟩, grantor := .hum Falsify.hU1, grantee := ⟨1000⟩, parent := none,
        caps := dBaseCaps, life := .standing, expiresAt := none }
  | j + 1 =>
      { delId := ⟨1000 + j + 1⟩, grantor := .agt ⟨1000 + j⟩ ⟨1000 + j⟩, grantee := ⟨1000 + j + 1⟩,
        parent := some ⟨1000 + j⟩, caps := dBaseCaps, life := .standing, expiresAt := none }

private def dBaseActs : List Act :=
  [ Falsify.loginAct Falsify.hU1 1
  , .ext (.createBundle ⟨1⟩ dBaseBundle (.priv Falsify.hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.grantDelegation ⟨1⟩ ⟨1000⟩ ⟨1000⟩ dBaseCaps .standing none) ]

private def dBaseWorld : World := (Falsify.runActs Falsify.W0 dBaseActs).getD Falsify.W0
private theorem dBaseWorld_eq : Falsify.runActs Falsify.W0 dBaseActs = some dBaseWorld := rfl
private theorem dBaseWorld_reachable : Reachable Falsify.W0 dBaseWorld :=
  runActs_reachable Falsify.W0 dBaseWorld dBaseActs dBaseWorld_eq

private structure DChainInv (k : Nat) (W : World) : Prop where
  floorEq : W.F = dBaseWorld.F
  tauEq : W.tau = 0
  qReactNil : W.qReact = []
  sessionsEq : (fold W.F W.logs).sessions = (fold dBaseWorld.F dBaseWorld.logs).sessions
  revSessEq : (fold W.F W.logs).revokedSessions = (fold dBaseWorld.F dBaseWorld.logs).revokedSessions
  credsEq : (fold W.F W.logs).creds = (fold dBaseWorld.F dBaseWorld.logs).creds
  scopesEq : (fold W.F W.logs).scopes = (fold dBaseWorld.F dBaseWorld.logs).scopes
  streamsEq : (fold W.F W.logs).streams = (fold dBaseWorld.F dBaseWorld.logs).streams
  revDelsNil : (fold W.F W.logs).revokedDels = []
  floorBMaxEq : (fold W.F W.logs).floorBMax = (fold dBaseWorld.F dBaseWorld.logs).floorBMax
  delsEq : (fold W.F W.logs).delegations = (List.range (k + 1)).map dChainDel
  watchesLt : ∀ w, w ∈ (fold W.F W.logs).watches → w.wid.id < 1000 + k

private theorem dBaseWorld_inv : DChainInv 0 dBaseWorld := by
  refine ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, ?_⟩
  intro w hw
  have hNil : (fold dBaseWorld.F dBaseWorld.logs).watches = [] := rfl
  rw [hNil] at hw; cases hw

private theorem lookupDel_dChain (m : MatState) (k i : Nat)
    (hDels : m.delegations = (List.range (k + 1)).map dChainDel) (hi : i ≤ k) :
    lookupDel m ⟨1000 + i⟩ = some (dChainDel i) := by
  unfold lookupDel
  rw [hDels]
  clear hDels
  revert hi
  induction k with
  | zero =>
    intro hi
    have hi0 : i = 0 := by omega
    subst hi0; rfl
  | succ k' ih =>
    intro hi
    rw [List.range_succ, List.map_append, List.map_singleton, List.find?_append]
    by_cases hle : i ≤ k'
    · rw [ih hle]; rfl
    · have hiEq : i = k' + 1 := by omega
      subst hiEq
      have hNone : ((List.range (k' + 1)).map dChainDel).find?
          (fun d => decide (d.delId = ⟨1000 + (k' + 1)⟩)) = none := by
        rw [List.find?_eq_none]
        intro d hd
        simp only [List.mem_map, List.mem_range] at hd
        rcases hd with ⟨j, hj, rfl⟩
        cases j <;> simp [dChainDel] <;> omega
      rw [hNone]
      simp [List.find?, dChainDel, Nat.add_assoc]

private theorem lookupDel_dChain_fresh (m : MatState) (k : Nat)
    (hDels : m.delegations = (List.range (k + 1)).map dChainDel) :
    lookupDel m ⟨1000 + k + 1⟩ = none := by
  unfold lookupDel
  rw [hDels, List.find?_eq_none]
  intro d hd
  simp only [List.mem_map, List.mem_range] at hd
  rcases hd with ⟨j, hj, rfl⟩
  cases j <;> simp [dChainDel] <;> omega

private theorem isAncestorDelAux_dChain (m : MatState) (k : Nat)
    (hDels : m.delegations = (List.range (k + 1)).map dChainDel) :
    ∀ i, i ≤ k → isAncestorDelAux (i + 1) m ⟨1000 + i⟩ (.hum Falsify.hU1) = true := by
  intro i
  induction i with
  | zero =>
    intro h0
    unfold isAncestorDelAux
    rw [lookupDel_dChain m k 0 hDels h0]
    rfl
  | succ j ih =>
    intro hj
    unfold isAncestorDelAux
    rw [lookupDel_dChain m k (j + 1) hDels hj]
    dsimp only [dChainDel]
    exact ih (by omega)

private theorem dBase_isEnrolled : isEnrolled (fold dBaseWorld.F dBaseWorld.logs) Falsify.hU1 = true := rfl
private theorem dBase_intersectHumanRights :
    intersectHumanRights (fold dBaseWorld.F dBaseWorld.logs) Falsify.hU1 dBaseCaps = dBaseCaps := rfl
private theorem dBase_activeSession :
    activeHumanSession (fold dBaseWorld.F dBaseWorld.logs) 0 ⟨1⟩ = some (Falsify.hU1, some ⟨10⟩) := rfl
private theorem dBase_streamScope :
    streamScope (fold dBaseWorld.F dBaseWorld.logs) dBaseBundle.str = some dBaseBundle.scp := rfl
private theorem dBase_isSteward :
    isSteward (fold dBaseWorld.F dBaseWorld.logs) dBaseBundle.scp Falsify.hU1 = true := rfl
private theorem dBase_passesAdmin :
    passesAdminLogin (fold dBaseWorld.F dBaseWorld.logs) dBaseBundle.scp (some ⟨10⟩) = true := rfl
private theorem dBase_scopeFuelBudget :
    scopeFuelBudget (fold dBaseWorld.F dBaseWorld.logs) dBaseBundle.scp = 4 := rfl
private theorem dBase_watchTargetAllowed :
    watchTargetAllowed (fold dBaseWorld.F dBaseWorld.logs) Falsify.hU1 (.watchStream dBaseBundle.str) = true := rfl

private theorem canReadFactHuman_dChain (m : MatState)
    (hSt : m.streams = (fold dBaseWorld.F dBaseWorld.logs).streams)
    (hSc : m.scopes = (fold dBaseWorld.F dBaseWorld.logs).scopes) (seq : Nat) :
    canReadFactHuman m Falsify.hU1 dBaseBundle.str seq = true := by
  unfold canReadFactHuman
  rw [hSt, hSc]
  change (match assocLookup (fold dBaseWorld.F dBaseWorld.logs).streams dBaseBundle.str with
          | none => false
          | some sm =>
              match assocLookup (fold dBaseWorld.F dBaseWorld.logs).scopes sm.scopeId with
              | none => false
              | some sc => if memB Falsify.hU1 sc.stewards then true else _) = true
  have h1 : assocLookup (fold dBaseWorld.F dBaseWorld.logs).streams dBaseBundle.str =
      some { streamId := dBaseBundle.str, scopeId := dBaseBundle.scp } := rfl
  have h2 : (assocLookup (fold dBaseWorld.F dBaseWorld.logs).scopes dBaseBundle.scp).map
      (fun sc => memB Falsify.hU1 sc.stewards) = some true := rfl
  rw [h1]; dsimp only
  cases h3 : assocLookup (fold dBaseWorld.F dBaseWorld.logs).scopes dBaseBundle.scp with
  | none => rw [h3] at h2; cases h2
  | some sc =>
    rw [h3] at h2; simp only [Option.map_some, Option.some.injEq] at h2
    simp [h2]

private theorem validChainAux_dChain (m : MatState) (k : Nat)
    (hCreds : m.creds = (fold dBaseWorld.F dBaseWorld.logs).creds)
    (hScopes : m.scopes = (fold dBaseWorld.F dBaseWorld.logs).scopes)
    (hRev : m.revokedDels = [])
    (hDels : m.delegations = (List.range (k + 1)).map dChainDel) :
    ∀ i, i ≤ k →
      validChainAux (i + 1) m 0 ⟨1000 + i⟩ ⟨1000 + i⟩ =
      some (Falsify.hU1, dBaseCaps, (List.range (i + 1)).map (fun j => ⟨1000 + j⟩)) := by
  intro i
  induction i with
  | zero =>
    intro h0
    unfold validChainAux
    rw [lookupDel_dChain m k 0 hDels h0]
    have hEnr : isEnrolled m Falsify.hU1 = true := by
      unfold isEnrolled; rw [hCreds]; exact dBase_isEnrolled
    have hInter : intersectHumanRights m Falsify.hU1 dBaseCaps = dBaseCaps := by
      unfold intersectHumanRights humanRights canReadScopeHuman canReadVis isEnrolled
      rw [hCreds, hScopes]
      exact dBase_intersectHumanRights
    simp [dChainDel, hRev, memB, hEnr, hInter, List.range_succ]
  | succ j ih =>
    intro hj
    unfold validChainAux
    rw [lookupDel_dChain m k (j + 1) hDels hj]
    have hPar := lookupDel_dChain m k j hDels (by omega)
    have hRec := ih (by omega)
    have hNotIn : memB (⟨1000 + j + 1⟩ : DelId) ((List.range (j + 1)).map (fun x => (⟨1000 + x⟩ : DelId))) = false := by
      cases hb : memB (⟨1000 + j + 1⟩ : DelId) ((List.range (j + 1)).map (fun x => (⟨1000 + x⟩ : DelId))) with
      | false => rfl
      | true =>
        exfalso
        have hm := (memB_iff _ _).mp hb
        simp only [List.mem_map, List.mem_range] at hm
        rcases hm with ⟨x, hx, hEq⟩
        injection hEq with hNat; omega
    have hInter : intersectScopeMaps dBaseCaps dBaseCaps = dBaseCaps := rfl
    have hAllOk : dBaseCaps.all (fun p =>
        memB Cap.delegateAuthority (lookupScopeCaps dBaseCaps p.1) &&
        subsetB p.2 (lookupScopeCaps dBaseCaps p.1)) = true := rfl
    dsimp only [dChainDel]
    rw [hRev]
    simp only [memB, Bool.not_false, Bool.and_true, ↓reduceIte, ne_eq, not_true_eq_false]
    rw [hPar, hRec]
    dsimp only
    rw [hNotIn]
    simp only [Bool.not_false, Bool.and_true, hAllOk, hInter]
    cases j <;> simp [dChainDel, List.range_succ, List.map_append, Nat.add_assoc]

private theorem findSome?_eq_none_of_all {α β : Type} (f : α → Option β) (xs : List α)
    (h : ∀ x, x ∈ xs → f x = none) : xs.findSome? f = none := by
  induction xs with
  | nil => rfl
  | cons x rest ih =>
    simp only [List.findSome?_cons, h x List.mem_cons_self]
    exact ih (fun y hy => h y (List.mem_cons_of_mem x hy))

private theorem findSome?_append_of_none {α β : Type} (f : α → Option β) (xs ys : List α)
    (h : xs.findSome? f = none) : (xs ++ ys).findSome? f = ys.findSome? f := by
  induction xs with
  | nil => rfl
  | cons x rest ih =>
    simp only [List.findSome?_cons] at h
    cases hx : f x with
    | some _ => rw [hx] at h; cases h
    | none =>
      rw [hx] at h
      simp only [List.cons_append, List.findSome?_cons, hx]
      exact ih h

private theorem dChain_step_inductive (k : Nat) (W : World) (hInv : DChainInv k W) :
    ∃ W', Reachable W W' ∧ DChainInv (k + 1) W' := by
  let m := fold W.F W.logs
  let subK : WatchSub :=
    { wid := ⟨1000 + k⟩
      subscriber := .agt ⟨1000 + k⟩ ⟨1000 + k⟩
      target := .watchStream dBaseBundle.str
      mode := .autoReact ⟨1000 + k⟩ ⟨1000 + k⟩ }
  -- Step A: registerWatch for agent ⟨1000 + k⟩
  have hSess : activeHumanSession m W.tau ⟨1⟩ = some (Falsify.hU1, some ⟨10⟩) := by
    unfold activeHumanSession lookupActiveSession isEnrolled
    rw [hInv.tauEq, hInv.sessionsEq, hInv.revSessEq, hInv.credsEq]
    exact dBase_activeSession
  have hWatchFresh : m.watches.any (fun w => decide (w.wid = ⟨1000 + k⟩)) = false := by
    cases hb : m.watches.any (fun w => decide (w.wid = ⟨1000 + k⟩)) with
    | false => rfl
    | true =>
      exfalso
      rcases List.any_eq_true.mp hb with ⟨w, hwMem, hwEq⟩
      have hId := of_decide_eq_true hwEq
      have hLt := hInv.watchesLt w hwMem
      rw [hId] at hLt; dsimp only at hLt; omega
  have hWatchTgt : watchTargetAllowed m Falsify.hU1 (.watchStream dBaseBundle.str) = true := by
    unfold watchTargetAllowed streamScope canReadScopeHuman canReadVis
    rw [hInv.streamsEq, hInv.scopesEq]
    exact dBase_watchTargetAllowed
  have hWatchMode : watchModeAllowed m Falsify.hU1 (.autoReact ⟨1000 + k⟩ ⟨1000 + k⟩) = true := by
    unfold watchModeAllowed
    have hLen : m.delegations.length = k + 1 := by simp [m, hInv.delsEq]
    rw [hLen]
    exact isAncestorDelAux_dChain m k hInv.delsEq k (Nat.le_refl k)
  let actA : Act := .ext (.registerWatch ⟨1⟩ ⟨1000 + k⟩ (.watchStream dBaseBundle.str) (.autoReact ⟨1000 + k⟩ ⟨1000 + k⟩))
  let W1 : World := { W with logs := appendAuthEvent W.logs (.registerWatch subK) }
  have hStepA : step W actA W1 := by
    dsimp only [step, execStep, execExtAct, actA]
    change (match activeHumanSession m W.tau ⟨1⟩ with | none => none | some (p, _) => _) = some W1
    rw [hSess]; dsimp only
    rw [hWatchFresh, hWatchTgt, hWatchMode]
    rfl
  -- Materialized state facts of W1
  let m1 := fold W1.F W1.logs
  have hW1Auth := fold_authProj_eq W1.F W1.logs
  have hWAuth := fold_authProj_eq W.F W.logs
  have hW1Write := fold_writeProj_eq W1.F W1.logs
  have hWWrite := fold_writeProj_eq W.F W.logs
  have hW1Sess : m1.sessions = m.sessions := by
    rw [hW1Auth.sessions, hWAuth.sessions]; dsimp only [W1, appendAuthEvent]
    rw [List.foldl_append, List.foldl_cons, List.foldl_nil]; rfl
  have hW1RevSess : m1.revokedSessions = m.revokedSessions := by
    rw [hW1Auth.revokedSessions, hWAuth.revokedSessions]; dsimp only [W1, appendAuthEvent]
    rw [List.foldl_append, List.foldl_cons, List.foldl_nil]; rfl
  have hW1Creds : m1.creds = m.creds := by
    rw [hW1Auth.creds, hWAuth.creds]; dsimp only [W1, appendAuthEvent]
    rw [List.foldl_append, List.foldl_cons, List.foldl_nil]; rfl
  have hW1Dels : m1.delegations = m.delegations := by
    rw [hW1Auth.delegations, hWAuth.delegations]; dsimp only [W1, appendAuthEvent]
    rw [List.foldl_append, List.foldl_cons, List.foldl_nil]; rfl
  have hW1RevDels : m1.revokedDels = m.revokedDels := by
    rw [hW1Auth.revokedDels, hWAuth.revokedDels]; dsimp only [W1, appendAuthEvent]
    rw [List.foldl_append, List.foldl_cons, List.foldl_nil]; rfl
  have hW1BMax : m1.floorBMax = m.floorBMax := by
    rw [hW1Auth.floorBMax, hWAuth.floorBMax]; dsimp only [W1, appendAuthEvent]
    rw [List.foldl_append, List.foldl_cons, List.foldl_nil]; rfl
  have hW1Watches : m1.watches = m.watches ++ [subK] := by
    rw [hW1Auth.watches, hWAuth.watches]; dsimp only [W1, appendAuthEvent]
    rw [List.foldl_append, List.foldl_cons, List.foldl_nil]; rfl
  have hW1Scopes : m1.scopes = m.scopes := hW1Write.scopes.trans hWWrite.scopes.symm
  have hW1Streams : m1.streams = m.streams := hW1Write.streams.trans hWWrite.streams.symm
  -- Step B: appendFact triggering watch ⟨1000 + k⟩ with fuel 1
  have hSess1 : activeHumanSession m1 W1.tau ⟨1⟩ = some (Falsify.hU1, some ⟨10⟩) := by
    unfold activeHumanSession lookupActiveSession isEnrolled
    rw [hW1Sess, hW1RevSess, hW1Creds]
    exact hSess
  have hStScp1 : streamScope m1 dBaseBundle.str = some dBaseBundle.scp := by
    unfold streamScope; rw [hW1Streams, hInv.streamsEq]; exact dBase_streamScope
  have hStew1 : isSteward m1 dBaseBundle.scp Falsify.hU1 = true := by
    unfold isSteward; rw [hW1Scopes, hInv.scopesEq]; exact dBase_isSteward
  have hAdm1 : passesAdminLogin m1 dBaseBundle.scp (some ⟨10⟩) = true := by
    unfold passesAdminLogin; rw [hW1Scopes, hInv.scopesEq]; exact dBase_passesAdmin
  have hBudget1 : scopeFuelBudget m1 dBaseBundle.scp = 4 := by
    unfold scopeFuelBudget; rw [hW1Scopes, hInv.scopesEq, hW1BMax, hInv.floorBMaxEq]
    exact dBase_scopeFuelBudget
  let provU1 : Provenance := { root := .human Falsify.hU1, chain := [] }
  let seqB := (appendWriteEvent W1.logs dBaseBundle.str provU1 (.appendFact ⟨k⟩ (.nat k))).2
  let envK : ReactEnv :=
    { wid := ⟨1000 + k⟩, agentId := ⟨1000 + k⟩, agentDelId := ⟨1000 + k⟩,
      target := .watchStream dBaseBundle.str, eventSeq := seqB, fuel := 1 }
  have hMatchWatch : matchReactWatch m1 [(.watchStream dBaseBundle.str, seqB)] ⟨1000 + k⟩ 1 =
      some (envK, dBaseBundle.scp) := by
    unfold matchReactWatch
    simp only [List.findSome?_cons, hW1Watches]
    rw [findSome?_append_of_none]
    · simp only [List.findSome?_cons, List.findSome?_nil, subK, Bool.and_self, targetScopeOf, hStScp1]
      rfl
    · apply findSome?_eq_none_of_all
      intro w hwMem
      have hLt := hInv.watchesLt w hwMem
      have hNe : w.wid ≠ ⟨1000 + k⟩ := by intro hEq; rw [hEq] at hLt; dsimp only at hLt; omega
      simp [hNe]
  have hBuildB : buildReactEnvs m1 [(.watchStream dBaseBundle.str, seqB)] (scopeFuelBudget m1 dBaseBundle.scp)
      [(⟨1000 + k⟩, 1)] = some [envK] := by
    unfold buildReactEnvs
    dsimp only [buildReactEnvs.go]
    rw [hBudget1]
    simp only [Nat.one_ne_zero, ↓reduceIte, Nat.zero_add, gt_iff_lt,
               (by decide : ¬(4 < 1)), hMatchWatch]
    dsimp only [assocLookup, Option.getD_none, Nat.zero_add]
    rw [hBudget1]
    simp only [(by decide : ¬(4 < 1)), ↓reduceIte, List.nil_append]
  let actB : Act := .ext (.appendFact ⟨1⟩ dBaseBundle.str ⟨k⟩ (.nat k) [(⟨1000 + k⟩, 1)])
  let W2 : World :=
    { W1 with
      logs := (appendWriteEvent W1.logs dBaseBundle.str provU1 (.appendFact ⟨k⟩ (.nat k))).1
      qNotify := W1.qNotify ++ buildNotifyEnvs m1 [(.watchStream dBaseBundle.str, seqB)]
      qReact := [envK] }
  have hStepB : step W1 actB W2 := by
    dsimp only [step, execStep, execExtAct, actB]
    change (match activeHumanSession m1 W1.tau ⟨1⟩, streamScope m1 dBaseBundle.str with
            | some (p, meth), some scp => _ | _, _ => none) = some W2
    rw [hSess1, hStScp1]; dsimp only
    rw [hStew1, hAdm1]; simp only [Bool.and_self, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    change (match buildReactEnvs m1 [(.watchStream dBaseBundle.str, seqB)]
        (scopeFuelBudget m1 dBaseBundle.scp) [(⟨1000 + k⟩, 1)] with | none => none | some nr => _) = some W2
    rw [hBuildB]
    have hQrNil : W1.qReact = [] := hInv.qReactNil
    simp only [W2, hQrNil, List.nil_append]
    rfl
  -- Materialized state facts of W2 (`.appendFact` is a no-op on both auth & write projections!)
  let m2 := fold W2.F W2.logs
  have hW2Auth := fold_authProj_eq W2.F W2.logs
  have hW2Write := fold_appendWrite_appendFact_writeProj W1.F W1.logs dBaseBundle.str provU1 ⟨k⟩ (.nat k)
  have hW2Sess : m2.sessions = m1.sessions := hW2Auth.sessions.trans hW1Auth.sessions.symm
  have hW2RevSess : m2.revokedSessions = m1.revokedSessions := hW2Auth.revokedSessions.trans hW1Auth.revokedSessions.symm
  have hW2Creds : m2.creds = m1.creds := hW2Auth.creds.trans hW1Auth.creds.symm
  have hW2Dels : m2.delegations = m1.delegations := hW2Auth.delegations.trans hW1Auth.delegations.symm
  have hW2RevDels : m2.revokedDels = m1.revokedDels := hW2Auth.revokedDels.trans hW1Auth.revokedDels.symm
  have hW2BMax : m2.floorBMax = m1.floorBMax := hW2Auth.floorBMax.trans hW1Auth.floorBMax.symm
  have hW2Watches : m2.watches = m1.watches := hW2Auth.watches.trans hW1Auth.watches.symm
  have hW2Scopes : m2.scopes = m1.scopes := hW2Write.scopes
  have hW2Streams : m2.streams = m1.streams := hW2Write.streams
  -- Step C: execReactAgent 0 (.grantDelegation ⟨1000 + k + 1⟩ ...)
  let chainK : List DelId := (List.range (k + 1)).map (fun j => ⟨1000 + j⟩)
  have hVc2 : validChain m2 0 ⟨1000 + k⟩ ⟨1000 + k⟩ = some (Falsify.hU1, dBaseCaps, chainK) := by
    unfold validChain
    have hLen2 : m2.delegations.length = k + 1 := by rw [hW2Dels, hW1Dels, hInv.delsEq]; simp
    rw [hLen2]
    exact validChainAux_dChain m2 k (hW2Creds.trans (hW1Creds.trans hInv.credsEq))
      (hW2Scopes.trans (hW1Scopes.trans hInv.scopesEq))
      (hW2RevDels.trans (hW1RevDels.trans hInv.revDelsNil))
      (hW2Dels.trans (hW1Dels.trans hInv.delsEq)) k (Nat.le_refl k)
  have hAuth2 : reactEnvAuthorized m2 W2.tau envK = some (Falsify.hU1, dBaseCaps, chainK) := by
    unfold reactEnvAuthorized
    have hTau2 : W2.tau = 0 := hInv.tauEq
    rw [hTau2]
    dsimp only [envK]
    rw [hVc2]; dsimp only
    have hSt2 : streamScope m2 dBaseBundle.str = some dBaseBundle.scp := by
      unfold streamScope; rw [hW2Streams, hW1Streams, hInv.streamsEq]; exact dBase_streamScope
    rw [hSt2]; dsimp only
    have hRd : memB Cap.readData (lookupScopeCaps dBaseCaps dBaseBundle.scp) = true := rfl
    have hCrf := canReadFactHuman_dChain m2 (hW2Streams.trans (hW1Streams.trans hInv.streamsEq))
      (hW2Scopes.trans (hW1Scopes.trans hInv.scopesEq)) seqB
    rw [hRd, hCrf]; rfl
  have hFreshNext : lookupDel m2 ⟨1000 + k + 1⟩ = none :=
    lookupDel_dChain_fresh m2 k (hW2Dels.trans (hW1Dels.trans hInv.delsEq))
  have hParK : lookupDel m2 ⟨1000 + k⟩ = some (dChainDel k) :=
    lookupDel_dChain m2 k k (hW2Dels.trans (hW1Dels.trans hInv.delsEq)) (Nat.le_refl k)
  have hParExpNone : (dChainDel k).expiresAt = none := by cases k <;> rfl
  have hOkCaps : dBaseCaps.all (fun p =>
      memB Cap.delegateAuthority (lookupScopeCaps dBaseCaps p.1) &&
      subsetB p.2 (lookupScopeCaps dBaseCaps p.1)) = true := rfl
  let actC : Act :=
    .auto (.execReactAgent 0
      (.grantDelegation ⟨1000 + k + 1⟩ ⟨1000 + k + 1⟩ dBaseCaps .standing none) [])
  let W3 : World :=
    { W2 with
      logs := appendAuthEvent (appendAuthEvent W2.logs (.grantDelegation (dChainDel (k + 1)))) (.recordDelUse chainK)
      qNotify := W2.qNotify ++ buildNotifyEnvs m2 []
      qReact := [] }
  have hStepC : step W2 actC W3 := by
    dsimp only [step, execStep, execAutoAct, actC]
    change (match [envK][0]? with | none => none | some env => _) = some W3
    simp only [List.getElem?_cons_zero]
    have hFuel : envK.fuel ≠ 0 := Nat.one_ne_zero
    simp only [hFuel, ↓reduceIte]
    have hAuth2' : reactEnvAuthorized (fold W2.F W2.logs) W2.tau envK =
        some (Falsify.hU1, dBaseCaps, chainK) := hAuth2
    rw [hAuth2']; dsimp only [envK]
    dsimp only [execAgentAction]
    have hFresh' : lookupDel (fold W2.F W2.logs) ⟨1000 + k + 1⟩ = none := hFreshNext
    have hParK' : lookupDel (fold W2.F W2.logs) ⟨1000 + k⟩ = some (dChainDel k) := hParK
    rw [hFresh']; simp only [Option.isSome_none, Bool.false_eq_true, ↓reduceIte]
    rw [hParK']; dsimp only
    rw [hParExpNone]; dsimp only
    rw [hOkCaps]; simp only [Bool.and_self, ↓reduceIte]
    simp only [buildReactEnvs, buildReactEnvs.go]
    rfl
  -- Verify DChainInv (k + 1) W3
  have hW3Auth := fold_authProj_eq W3.F W3.logs
  have hW3Write := fold_writeProj_eq W3.F W3.logs
  have hW2Write' := fold_writeProj_eq W2.F W2.logs
  have hInv3 : DChainInv (k + 1) W3 := by
    refine ⟨hInv.floorEq, hInv.tauEq, rfl, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · rw [hW3Auth.sessions]
      dsimp only [W3, appendAuthEvent]
      rw [List.foldl_append, List.foldl_cons, List.foldl_nil, List.foldl_append, List.foldl_cons, List.foldl_nil]
      dsimp only [applyAuthEvent]
      rw [← hW2Auth.sessions, hW2Sess, hW1Sess, hInv.sessionsEq]
    · rw [hW3Auth.revokedSessions]
      dsimp only [W3, appendAuthEvent]
      rw [List.foldl_append, List.foldl_cons, List.foldl_nil, List.foldl_append, List.foldl_cons, List.foldl_nil]
      dsimp only [applyAuthEvent]
      rw [← hW2Auth.revokedSessions, hW2RevSess, hW1RevSess, hInv.revSessEq]
    · rw [hW3Auth.creds]
      dsimp only [W3, appendAuthEvent]
      rw [List.foldl_append, List.foldl_cons, List.foldl_nil, List.foldl_append, List.foldl_cons, List.foldl_nil]
      dsimp only [applyAuthEvent]
      rw [← hW2Auth.creds, hW2Creds, hW1Creds, hInv.credsEq]
    · exact (hW3Write.scopes.trans hW2Write'.scopes.symm).trans (hW2Scopes.trans (hW1Scopes.trans hInv.scopesEq))
    · exact (hW3Write.streams.trans hW2Write'.streams.symm).trans (hW2Streams.trans (hW1Streams.trans hInv.streamsEq))
    · rw [hW3Auth.revokedDels]
      dsimp only [W3, appendAuthEvent]
      rw [List.foldl_append, List.foldl_cons, List.foldl_nil, List.foldl_append, List.foldl_cons, List.foldl_nil]
      dsimp only [applyAuthEvent]
      rw [← hW2Auth.revokedDels, hW2RevDels, hW1RevDels, hInv.revDelsNil]
    · rw [hW3Auth.floorBMax]
      dsimp only [W3, appendAuthEvent]
      rw [List.foldl_append, List.foldl_cons, List.foldl_nil, List.foldl_append, List.foldl_cons, List.foldl_nil]
      dsimp only [applyAuthEvent]
      rw [← hW2Auth.floorBMax, hW2BMax, hW1BMax, hInv.floorBMaxEq]
    · rw [hW3Auth.delegations]
      dsimp only [W3, appendAuthEvent]
      rw [List.foldl_append, List.foldl_cons, List.foldl_nil, List.foldl_append, List.foldl_cons, List.foldl_nil]
      dsimp only [applyAuthEvent]
      rw [← hW2Auth.delegations, hW2Dels, hW1Dels, hInv.delsEq]
      simp only [List.range_succ, List.map_append, List.map_singleton]
    · intro w hw
      rw [hW3Auth.watches] at hw
      dsimp only [W3, appendAuthEvent] at hw
      rw [List.foldl_append, List.foldl_cons, List.foldl_nil, List.foldl_append, List.foldl_cons, List.foldl_nil] at hw
      dsimp only [applyAuthEvent] at hw
      rw [← hW2Auth.watches, hW2Watches, hW1Watches, List.mem_append, List.mem_singleton] at hw
      cases hw with
      | inl hOld => have hLt := hInv.watchesLt w hOld; omega
      | inr hNew => subst hNew; dsimp only [subK]; omega
  exact ⟨W3, reachable_trans (reachable_single hStepA)
             (reachable_trans (reachable_single hStepB) (reachable_single hStepC)), hInv3⟩

private theorem dChain_reachable_any_k (k : Nat) :
    ∃ W, Reachable Falsify.W0 W ∧ DChainInv k W := by
  induction k with
  | zero => exact ⟨dBaseWorld, dBaseWorld_reachable, dBaseWorld_inv⟩
  | succ j ih =>
    rcases ih with ⟨W, hReach, hInv⟩
    rcases dChain_step_inductive j W hInv with ⟨W', hStep, hInv'⟩
    exact ⟨W', reachable_trans hReach hStep, hInv'⟩

private def o12bH : BundleIds := { str := ⟨120⟩, scp := ⟨120⟩, vw := ⟨120⟩, ch := ⟨120⟩ }

private def o12Acts : List Act :=
  [ Falsify.loginAct Falsify.hU1 2
  , .ext (.createBundle ⟨2⟩ o12bH (.priv Falsify.hU1) [] defaultPromoGovPersonal 4 8 none)
  , .ext (.grantDelegation ⟨2⟩ ⟨1201⟩ Falsify.ag1 [(o12bH.scp, [.readData, .writeData, .delegateAuthority])] (.bounded 5) (some 50))
  , .ext (.registerWatch ⟨2⟩ ⟨1⟩ (.watchStream o12bH.str) (.autoReact Falsify.ag1 ⟨1201⟩))
  , .ext (.appendFact ⟨2⟩ o12bH.str ⟨1⟩ (.nat 1) [(⟨1⟩, 2)])
  , .auto (.execReactAgent 0 (.grantDelegation ⟨1202⟩ Falsify.ag2 [(o12bH.scp, [.readData, .writeData, .delegateAuthority])] .standing (some 40)) [])
  , .ext (.registerWatch ⟨2⟩ ⟨2⟩ (.watchStream o12bH.str) (.autoReact Falsify.ag2 ⟨1202⟩))
  , .ext (.appendFact ⟨2⟩ o12bH.str ⟨2⟩ (.nat 2) [(⟨2⟩, 2)])
  , .auto (.execReactAgent 0 (.grantDelegation ⟨1203⟩ Falsify.ag3 [(o12bH.scp, [.readData, .writeData])] .standing (some 30)) [])
  , .ext (.registerWatch ⟨2⟩ ⟨3⟩ (.watchStream o12bH.str) (.autoReact Falsify.ag3 ⟨1203⟩))
  , .ext (.appendFact ⟨2⟩ o12bH.str ⟨10⟩ (.nat 10) [(⟨3⟩, 1)])
  , .auto (.execReactAgent 0 (.appendFact o12bH.str ⟨11⟩ (.nat 11)) [])
  , .ext (.appendFact ⟨2⟩ o12bH.str ⟨12⟩ (.nat 12) [(⟨3⟩, 1)])
  , .auto (.execReactAgent 0 (.appendFact o12bH.str ⟨13⟩ (.nat 13)) [])
  , .ext (.appendFact ⟨2⟩ o12bH.str ⟨14⟩ (.nat 14) [(⟨3⟩, 1)])
  , .auto (.execReactAgent 0 (.appendFact o12bH.str ⟨15⟩ (.nat 15)) [])
  , .ext (.appendFact ⟨2⟩ o12bH.str ⟨16⟩ (.nat 16) [(⟨3⟩, 1)]) ]

private def o12Pred (Wa : World) : Bool :=
  decide (lookupDelUses (fold Wa.F Wa.logs) ⟨1201⟩ = 5) &&
  (execStep Wa (.auto (.execReactAgent 0 (.appendFact ⟨120⟩ ⟨17⟩ (.nat 17)) []))).isNone

private theorem o12Check_ok : traceMatches Falsify.W0 o12Acts o12Pred = true := rfl

/-- Paired Non-Vacuity Reachability Witness for O12:
    1. Constructive arbitrary-`D ≥ 1` `Reachable Falsify.W0 WD` via real `step` transitions,
    2. Full `H12` Sub-trace A & B verification, and
    3. Concrete `bounded(5)` exhaustion trace on `Falsify.W0`. -/
theorem Reach_MultiHopDelegation_AncestorUsage_And_MidFlightRevoke :
    (∀ D : Nat, D ≥ 1 →
      ∃ WD effR chain,
        Reachable Falsify.W0 WD ∧
        validChain (fold WD.F WD.logs) WD.tau ⟨1000 + (D - 1)⟩ ⟨1000 + (D - 1)⟩ =
          some (Falsify.hU1, effR, chain) ∧
        chain.length = D) ∧
    Falsify.check_H12_DelegationChain = true ∧
    (∃ Wa, Reachable Falsify.W0 Wa ∧
      lookupDelUses (fold Wa.F Wa.logs) ⟨1201⟩ = 5 ∧
      execStep Wa (.auto (.execReactAgent 0 (.appendFact ⟨120⟩ ⟨17⟩ (.nat 17)) [])) = none) := by
  refine ⟨?_, Falsify.gear4A_H12, ?_⟩
  · intro D hD
    rcases dChain_reachable_any_k (D - 1) with ⟨WD, hReach, hInv⟩
    refine ⟨WD, dBaseCaps, (List.range ((D - 1) + 1)).map (fun j => ⟨1000 + j⟩), hReach, ?_, ?_⟩
    · unfold validChain
      have hLen : (fold WD.F WD.logs).delegations.length = (D - 1) + 1 := by
        rw [hInv.delsEq]; simp
      rw [hLen, hInv.tauEq]
      exact validChainAux_dChain (fold WD.F WD.logs) (D - 1)
        hInv.credsEq hInv.scopesEq hInv.revDelsNil hInv.delsEq (D - 1) (Nat.le_refl _)
    · simp; omega
  · rcases reachable_of_traceMatches Falsify.W0 o12Acts o12Pred o12Check_ok with ⟨Wa, hReach, hPred⟩
    unfold o12Pred at hPred
    simp only [Bool.and_eq_true, decide_eq_true_eq, Option.isNone_iff_eq_none] at hPred
    exact ⟨Wa, hReach, hPred.1, hPred.2⟩

/-! ## O13 · Well-Founded Linear-Fuel Reactive Quiescence & Zero Fuel Amplification -/

/- @tracks M12 -> [C3, P33, P40, P43, P44] -/
/- @tracks M13 -> [C3, P43, P44] -/

def lexLt : (Nat × Nat) → (Nat × Nat) → Prop :=
  Prod.Lex (· < ·) (· < ·)

theorem lexLt_wf : WellFounded lexLt := by
  refine ⟨fun ⟨a, b⟩ => ?_⟩
  induction a using Nat.strongRecOn generalizing b with
  | ind a iha =>
    induction b using Nat.strongRecOn with
    | ind b ihb =>
      refine Acc.intro (a, b) ?_
      intro ⟨a', b'⟩ hRel
      cases hRel with
      | left _ _ haLt => exact iha a' haLt b'
      | right _ hbLt => exact ihb b' hbLt

inductive AutoDeliverTrace : World → Nat → World → Prop where
  | refl (W : World) : AutoDeliverTrace W 0 W
  | autoStep {W₀ W₁ W₂ : World} {k : Nat} {aa : AutoAct} :
      AutoDeliverTrace W₀ k W₁ → step W₁ (.auto aa) W₂ → AutoDeliverTrace W₀ (k + 1) W₂
  | deliverStep {W₀ W₁ W₂ : World} {k : Nat} {da : DeliverAct} :
      AutoDeliverTrace W₀ k W₁ → step W₁ (.deliver da) W₂ → AutoDeliverTrace W₀ k W₂

theorem autoDeliverTrace_bound {W₀ W₁ : World} {k : Nat}
    (ht : AutoDeliverTrace W₀ k W₁) : k + phi W₁ ≤ phi W₀ := by
  induction ht with
  | refl => simp
  | autoStep _ hStep ih =>
    have hDec := autoStep_strictly_decreases_phi hStep
    omega
  | deliverStep _ hStep ih =>
    have ⟨hEq, _⟩ := deliverStep_strictly_decreases_notify hStep
    omega

theorem phi_zero_no_autoStep (W : World) (hZero : phi W = 0) (aa : AutoAct) :
    execStep W (.auto aa) = none := by
  cases h : execStep W (.auto aa) with
  | none => rfl
  | some W' =>
    have hDec := autoStep_strictly_decreases_phi h
    omega

private theorem scopeFuelBudget_le_Bmax (F : FloorConfig) (logs : Logs) (scp : ScopeId) :
    scopeFuelBudget (fold F logs) scp ≤ F.B_max := by
  unfold scopeFuelBudget
  cases assocLookup (fold F logs).scopes scp with
  | none => exact Nat.zero_le _
  | some sc =>
    exact Nat.le_trans (Nat.min_le_right _ _) (Nat.le_of_eq (fold_floorBMax F logs))

private theorem maxTargetBudget_le_Bmax (F : FloorConfig) (logs : Logs)
    (targets : List (WatchTarget × Nat)) :
    maxTargetBudget (fold F logs) targets ≤ F.B_max := by
  unfold maxTargetBudget
  exact Nat.le_trans (Nat.min_le_right _ _) (Nat.le_of_eq (fold_floorBMax F logs))

private theorem extAct_noFuel_goal (W W' : World) (hQ : W'.qReact = W.qReact) :
    ∃ newReacts,
      W'.qReact = W.qReact ++ newReacts ∧
      allReactPos newReacts ∧
      sumFuel newReacts ≤ W.F.B_max ∧
      phi W' ≤ phi W + W.F.B_max ∧
      (phi W = 0 → phi W' ≤ W.F.B_max) ∧
      (∀ e, e ∈ newReacts → ∃ scp, targetScopeOf (fold W'.F W'.logs) e.target = some scp ∧
        e.fuel ≤ scopeFuelBudget (fold W'.F W'.logs) scp) := by
  refine ⟨[], by rw [hQ, List.append_nil], (fun _ h => by cases h), Nat.zero_le _, ?_, ?_, (fun _ h => by cases h)⟩
  · unfold phi; rw [hQ]; omega
  · intro h0; unfold phi at h0 ⊢; rw [hQ]; omega

private theorem extAct_withReactEnvs_goal (W : World) (mRef : MatState) (targets : List (WatchTarget × Nat))
    (cap : Nat) (allocs : List (WatchId × Nat)) (newReacts : List ReactEnv)
    (hCap : cap ≤ W.F.B_max)
    (hRe : buildReactEnvs mRef targets cap allocs = some newReacts)
    (W' : World) (hQ : W'.qReact = W.qReact ++ newReacts)
    (hRefW : WriteProjection (fold W'.F W'.logs) mRef)
    (hRefB : (fold W'.F W'.logs).floorBMax = mRef.floorBMax) :
    ∃ nr,
      W'.qReact = W.qReact ++ nr ∧
      allReactPos nr ∧
      sumFuel nr ≤ W.F.B_max ∧
      phi W' ≤ phi W + W.F.B_max ∧
      (phi W = 0 → phi W' ≤ W.F.B_max) ∧
      (∀ e, e ∈ nr → ∃ scp, targetScopeOf (fold W'.F W'.logs) e.target = some scp ∧
        e.fuel ≤ scopeFuelBudget (fold W'.F W'.logs) scp) := by
  have ⟨hPos, hSum, hScp⟩ := buildReactEnvs_spec mRef targets cap allocs newReacts hRe
  have hSumB : sumFuel newReacts ≤ W.F.B_max := Nat.le_trans hSum hCap
  have hPhi' : phi W' = phi W + sumFuel newReacts := by
    unfold phi; rw [hQ, sumFuel_append]
  have ⟨hTgtEq, hBudEq⟩ := writeProj_targetScope_and_budget hRefW hRefB
  refine ⟨newReacts, hQ, hPos, hSumB, by omega, fun h0 => by omega, ?_⟩
  intro e he
  rcases hScp e he with ⟨scp, hTgt, hLe⟩
  exact ⟨scp, (hTgtEq e.target).trans hTgt, (hBudEq scp) ▸ hLe⟩

/-- Universal POST-STATE fuel-injection bound across ALL 45 `ExtAct` constructors
    (all 8 fuel-injecting — including multi-target `invokeTool` evaluated against post-effect
    `fold W'.F W'.logs` — and all 37 non-fuel-injecting actions). -/
theorem extAct_universal_fuel_bound (W W' : World) (ea : ExtAct)
    (h : step W (.ext ea) W') :
    ∃ newReacts,
      W'.qReact = W.qReact ++ newReacts ∧
      allReactPos newReacts ∧
      sumFuel newReacts ≤ W.F.B_max ∧
      phi W' ≤ phi W + W.F.B_max ∧
      (phi W = 0 → phi W' ≤ W.F.B_max) ∧
      (∀ e, e ∈ newReacts → ∃ scp, targetScopeOf (fold W'.F W'.logs) e.target = some scp ∧
        e.fuel ≤ scopeFuelBudget (fold W'.F W'.logs) scp) := by
  dsimp only [step, execStep] at h
  cases ea with
  | appendFact sid s k v fuelAllocs =>
    dsimp only [execExtAct] at h
    cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rw [hSess] at h; cases h
    | some pm =>
      cases hScp : streamScope (fold W.F W.logs) s with
      | none => rw [hSess, hScp] at h; cases h
      | some scp =>
        rw [hSess, hScp] at h; dsimp only at h
        split at h
        · cases h
        · cases hRe : buildReactEnvs (fold W.F W.logs) _ (scopeFuelBudget (fold W.F W.logs) scp) fuelAllocs with
          | none => rw [hRe] at h; cases h
          | some nr =>
            rw [hRe] at h; cases h
            exact extAct_withReactEnvs_goal W (fold W.F W.logs) _ _ fuelAllocs nr
              (scopeFuelBudget_le_Bmax W.F W.logs scp) hRe _ rfl
              (fold_appendWrite_appendFact_writeProj W.F W.logs s _ k v)
              ((fold_floorBMax W.F _).trans (fold_floorBMax W.F W.logs).symm)
  | publishRev sid s r payload directDeps bindSym fuelAllocs =>
    dsimp only [execExtAct] at h
    cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rw [hSess] at h; cases h
    | some pm =>
      cases hScp : streamScope (fold W.F W.logs) s with
      | none => rw [hSess, hScp] at h; cases h
      | some scp =>
        rw [hSess, hScp] at h; dsimp only at h
        cases hSc : assocLookup (fold W.F W.logs).scopes scp with
        | none => rw [hSc] at h; cases h
        | some sc =>
          rw [hSc] at h; dsimp only at h
          have h := if_false_none_eq (if_false_none_eq (if_false_none_eq (if_false_none_eq (if_false_none_eq h))))
          cases hRe : buildReactEnvs (fold W.F W.logs) _ (scopeFuelBudget (fold W.F W.logs) scp) fuelAllocs with
          | none => rw [hRe] at h; cases h
          | some nr =>
            rw [hRe] at h; cases h
            have hWp := fold_appendWrite_preserves_writeProj W.F W.logs s
              { root := .human pm.1, chain := [] }
              (.publishRev r payload directDeps (decide (scopeVis (fold W.F W.logs) scp = some Visibility.pub)) bindSym)
              (fun m0 _ => by simp only [applyWriteEvent]; split <;> exact ⟨rfl, rfl, rfl, rfl⟩)
            exact extAct_withReactEnvs_goal W (fold W.F W.logs) _ _ fuelAllocs nr
              (scopeFuelBudget_le_Bmax W.F W.logs scp) hRe _ rfl hWp
              ((fold_floorBMax W.F _).trans (fold_floorBMax W.F W.logs).symm)
  | submitAsk sid c askId vis req payload fuelAllocs =>
    dsimp only [execExtAct] at h
    cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rw [hSess] at h; cases h
    | some pm =>
      cases hCh : assocLookup (fold W.F W.logs).chans c with
      | none => rw [hSess, hCh] at h; cases h
      | some cm =>
        rw [hSess, hCh] at h; dsimp only at h
        have h := if_false_none_eq (if_false_none_eq (if_false_none_eq h))
        cases hRe : buildReactEnvs (fold W.F W.logs) _ (scopeFuelBudget (fold W.F W.logs) cm.targetScope) fuelAllocs with
        | none => rw [hRe] at h; cases h
        | some nr =>
          rw [hRe] at h; cases h
          exact extAct_withReactEnvs_goal W (fold W.F W.logs) _ _ fuelAllocs nr
            (scopeFuelBudget_le_Bmax W.F W.logs cm.targetScope) hRe _ rfl
            (fold_appendChan_preserves_writeProj W.F W.logs c _)
            ((fold_floorBMax W.F _).trans (fold_floorBMax W.F W.logs).symm)
  | forwardAsk sid cSrc srcAskId cDst dstAskId vis attemptedReq fuelAllocs =>
    dsimp only [execExtAct] at h
    have h := if_prop_false_none_eq h
    cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rw [hSess] at h; cases h
    | some pm =>
      rw [hSess] at h; dsimp only at h
      cases hCS : assocLookup (fold W.F W.logs).chans cSrc with
      | none => rw [hCS] at h; cases h
      | some srcCm =>
        rw [hCS] at h; dsimp only at h
        cases hAsk : assocLookup (fold W.F W.logs).asks (cSrc, srcAskId) with
        | none => rw [hAsk] at h; cases h
        | some orig =>
          rw [hAsk] at h; dsimp only at h
          cases hCD : assocLookup (fold W.F W.logs).chans cDst with
          | none => rw [hCD] at h; cases h
          | some dstCm =>
            rw [hCD] at h; dsimp only at h
            have h := if_prop_false_none_eq h
            have h := if_false_none_eq h
            have h := if_prop_false_none_eq h
            have h := if_false_none_eq (if_false_none_eq (if_false_none_eq (if_false_none_eq (if_false_none_eq h))))
            cases hRe : buildReactEnvs (fold W.F W.logs) _ (scopeFuelBudget (fold W.F W.logs) dstCm.targetScope) fuelAllocs with
            | none => rw [hRe] at h; cases h
            | some nr =>
              rw [hRe] at h; cases h
              exact extAct_withReactEnvs_goal W (fold W.F W.logs) _ _ fuelAllocs nr
                (scopeFuelBudget_le_Bmax W.F W.logs dstCm.targetScope) hRe _ rfl
                (fold_appendChan_preserves_writeProj W.F W.logs cDst _)
                ((fold_floorBMax W.F _).trans (fold_floorBMax W.F W.logs).symm)
  | clarifyAsk sid c askId newReq extraPayload fuelAllocs =>
    dsimp only [execExtAct] at h
    cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rw [hSess] at h; cases h
    | some pm =>
      cases hCh : assocLookup (fold W.F W.logs).chans c with
      | none => rw [hSess, hCh] at h; cases h
      | some cm =>
        cases hAsk : assocLookup (fold W.F W.logs).asks (c, askId) with
        | none => rw [hSess, hCh, hAsk] at h; cases h
        | some ask =>
          rw [hSess, hCh, hAsk] at h; dsimp only at h
          have h := if_false_none_eq (if_prop_false_none_eq (if_prop_false_none_eq h))
          cases hRe : buildReactEnvs (fold W.F W.logs) _ (scopeFuelBudget (fold W.F W.logs) cm.targetScope) fuelAllocs with
          | none => rw [hRe] at h; cases h
          | some nr =>
            rw [hRe] at h; cases h
            exact extAct_withReactEnvs_goal W (fold W.F W.logs) _ _ fuelAllocs nr
              (scopeFuelBudget_le_Bmax W.F W.logs cm.targetScope) hRe _ rfl
              (fold_appendChan_preserves_writeProj W.F W.logs c _)
              ((fold_floorBMax W.F _).trans (fold_floorBMax W.F W.logs).symm)
  | commitPromotion sid c sT propId bundle fuelAllocs =>
    dsimp only [execExtAct] at h
    cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rw [hSess] at h; cases h
    | some pm =>
      cases hCh : assocLookup (fold W.F W.logs).chans c with
      | none => rw [hSess, hCh] at h; cases h
      | some cm =>
        cases hScp : streamScope (fold W.F W.logs) sT with
        | none => rw [hSess, hCh, hScp] at h; cases h
        | some scpT =>
          rw [hSess, hCh, hScp] at h; dsimp only at h
          have h := if_false_none_eq (if_false_none_eq (if_false_none_eq (if_false_none_eq (if_false_none_eq h))))
          cases hRe : buildReactEnvs (fold W.F W.logs) _ (scopeFuelBudget (fold W.F W.logs) scpT) fuelAllocs with
          | none => rw [hRe] at h; cases h
          | some nr =>
            rw [hRe] at h; cases h
            have hBundleWp : ∀ (b : List (Sym × RevId)) (accL : Logs) (accT : List (WatchTarget × Nat)),
                WriteProjection
                  (fold W.F (b.foldl (fun p sr =>
                    let (lNext, seq) := appendWriteEvent p.1 sT { root := .human pm.1, chain := [] }
                      (.reanchorRev sr.2 (decide (scopeVis (fold W.F W.logs) scpT = some Visibility.pub)) (some sr.1))
                    (lNext, p.2 ++ [(WatchTarget.watchStream sT, seq)])) (accL, accT)).1)
                  (fold W.F accL) := by
              intro b
              induction b with
              | nil => intro _ _; exact ⟨rfl, rfl, rfl, rfl⟩
              | cons sr rest ih =>
                intro accL accT
                simp only [List.foldl_cons]
                have hOne := fold_appendWrite_preserves_writeProj W.F accL sT
                  { root := .human pm.1, chain := [] }
                  (.reanchorRev sr.2 (decide (scopeVis (fold W.F W.logs) scpT = some Visibility.pub)) (some sr.1))
                  (fun m0 _ => by simp only [applyWriteEvent]; split <;> exact ⟨rfl, rfl, rfl, rfl⟩)
                exact writeProj_trans (ih _ _) hOne
            have hWp := writeProj_trans
              (fold_appendChan_preserves_writeProj W.F _ c
                (.commitPromotion propId bundle { root := .human pm.1, chain := [] }))
              (hBundleWp bundle W.logs [])
            exact extAct_withReactEnvs_goal W (fold W.F W.logs) _ _ fuelAllocs nr
              (scopeFuelBudget_le_Bmax W.F W.logs scpT) hRe _ rfl hWp
              ((fold_floorBMax W.F _).trans (fold_floorBMax W.F W.logs).symm)
  | invokeTool sid revId handle freshIds fuelAllocs =>
    dsimp only [execExtAct] at h
    cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rw [hSess] at h; cases h
    | some pm =>
      rw [hSess] at h; dsimp only at h
      split at h
      · cases h
      · split at h
        · cases h
        · cases hRev : assocLookup (fold W.F W.logs).revs revId with
          | none => rw [hRev] at h; cases h
          | some revRec =>
            rw [hRev] at h; dsimp only at h
            cases hPay : revRec.payload with
            | doc _ => rw [hPay] at h; cases h
            | query _ => rw [hPay] at h; cases h
            | authDesc _ => rw [hPay] at h; cases h
            | code prog =>
              rw [hPay] at h; dsimp only at h
              cases hEp : execProg W.F (fold W.F W.logs) W.tau (.hum pm.1) pm.1 handle W.E prog with
              | none => rw [hEp] at h; cases h
              | some effs =>
                rw [hEp] at h; dsimp only at h
                cases hAp : applyStagedEffects (fold W.F W.logs) (.hum pm.1) pm.1
                    { root := .human pm.1, chain := [] } W.logs freshIds effs with
                | none => rw [hAp] at h; cases h
                | some lt =>
                  rcases lt with ⟨l', tgts⟩
                  rw [hAp] at h; dsimp only at h
                  cases hRe : buildReactEnvs (fold W.F l') tgts (maxTargetBudget (fold W.F l') tgts) fuelAllocs with
                  | none => rw [hRe] at h; cases h
                  | some nr =>
                    rw [hRe] at h; cases h
                    exact extAct_withReactEnvs_goal W (fold W.F l') tgts _ fuelAllocs nr
                      (maxTargetBudget_le_Bmax W.F l' tgts) hRe _ rfl ⟨rfl, rfl, rfl, rfl⟩ rfl
  | unsolicitedExtTrigger π arg obsStream factKey fuelAllocs =>
    dsimp only [execExtAct] at h
    cases hScp : streamScope (fold W.F W.logs) obsStream with
    | none => rw [hScp] at h; cases h
    | some scp =>
      rw [hScp] at h; dsimp only at h
      cases hSc : assocLookup (fold W.F W.logs).scopes scp with
      | none => rw [hSc] at h; cases h
      | some sc =>
        rw [hSc] at h; dsimp only at h
        split at h
        · cases h
        · cases hRe : buildReactEnvs (fold W.F W.logs) _ (scopeFuelBudget (fold W.F W.logs) scp) fuelAllocs with
          | none => rw [hRe] at h; cases h
          | some nr =>
            rw [hRe] at h; cases h
            have hWp := fold_appendWrite_preserves_writeProj W.F W.logs obsStream
              { root := .scopeRecovery scp, chain := [] }
              (.attestedExtObs π arg (W.E π arg) factKey)
              (fun _ _ => ⟨rfl, rfl, rfl, rfl⟩)
            exact extAct_withReactEnvs_goal W (fold W.F W.logs) _ _ fuelAllocs nr
              (scopeFuelBudget_le_Bmax W.F W.logs scp) hRe _ rfl hWp
              ((fold_floorBMax W.F _).trans (fold_floorBMax W.F W.logs).symm)
  | _ =>
    dsimp only [execExtAct] at h
    repeat (first | (injection h with hEq; subst hEq; exact extAct_noFuel_goal W _ rfl) | (cases h) | split at h)

theorem Safe_ReactiveQuiescence_And_LinearFuelBound :
    WellFounded lexLt ∧
    (∀ W W' aa, step W (.auto aa) W' → phi W' + 1 ≤ phi W ∧ lexLt (psi W') (psi W)) ∧
    -- Per-scope POST-STATE fuel cap enforced uniformly on EVERY `AutoStep` (`execReactAgent`)
    (∀ W W' idx act allocs env,
      W.qReact[idx]? = some env →
      step W (.auto (.execReactAgent idx act allocs)) W' →
      ∃ newReacts,
        W'.qReact = removeAt W.qReact idx ++ newReacts ∧
        allReactPos newReacts ∧
        sumFuel newReacts ≤ env.fuel - 1 ∧
        (∀ e, e ∈ newReacts → ∃ scp, targetScopeOf (fold W'.F W'.logs) e.target = some scp ∧
          e.fuel ≤ scopeFuelBudget (fold W'.F W'.logs) scp)) ∧
    (∀ W W' da, step W (.deliver da) W' → phi W' = phi W ∧ lexLt (psi W') (psi W)) ∧
    (∀ W₀ W₁ k, AutoDeliverTrace W₀ k W₁ → k ≤ phi W₀) ∧
    (∀ W, phi W = 0 → ∀ aa, execStep W (.auto aa) = none) ∧
    -- Universal POST-STATE fuel bound across ALL 45 `ExtAct` constructors (all 8 fuel-injecting + all 37 non-fuel)
    (∀ W W' (ea : ExtAct),
      step W (.ext ea) W' →
      ∃ newReacts,
        W'.qReact = W.qReact ++ newReacts ∧
        allReactPos newReacts ∧
        sumFuel newReacts ≤ W.F.B_max ∧
        phi W' ≤ phi W + W.F.B_max ∧
        (phi W = 0 → phi W' ≤ W.F.B_max) ∧
        (∀ e, e ∈ newReacts → ∃ scp, targetScopeOf (fold W'.F W'.logs) e.target = some scp ∧
          e.fuel ≤ scopeFuelBudget (fold W'.F W'.logs) scp)) ∧
    (∀ W W', step W (.ext .clockTick) W' → phi W' = phi W) ∧
    (∀ W W' E', step W (.ext (.mutateExtWorld E')) W' → phi W' = phi W) ∧
    (∀ W a delId s k v, execStep W (.ext (.agentFuelAttempt a delId s k v)) = none) := by
  refine ⟨lexLt_wf, ?_, ?_, ?_, ?_, ?_, extAct_universal_fuel_bound, ?_, ?_, ?_⟩
  · intro W W' aa h
    have hDec := autoStep_strictly_decreases_phi h
    exact ⟨hDec, Prod.Lex.left _ _ (by omega)⟩
  · intro W W' idx act allocs env hGet hStep
    dsimp only [step, execStep, execAutoAct] at hStep
    rw [hGet] at hStep; dsimp only at hStep
    split at hStep
    · cases hStep
    · cases hAuth : reactEnvAuthorized (fold W.F W.logs) W.tau env with
      | none => rw [hAuth] at hStep; cases hStep
      | some res =>
        rcases res with ⟨root, effR, chain⟩
        rw [hAuth] at hStep; dsimp only at hStep
        cases hAct : execAgentAction W (fold W.F W.logs) env.agentId env.agentDelId root effR chain act with
        | none => rw [hAct] at hStep; cases hStep
        | some resAct =>
          rcases resAct with ⟨l1, tgts, obs'⟩
          rw [hAct] at hStep; dsimp only at hStep
          cases hRe : buildReactEnvs (fold W.F (appendAuthEvent l1 (.recordDelUse chain))) tgts (env.fuel - 1) allocs with
          | none => rw [hRe] at hStep; cases hStep
          | some newReacts =>
            rw [hRe] at hStep; cases hStep
            have ⟨hPos, hSum, hScp⟩ := buildReactEnvs_spec _ _ _ _ _ hRe
            exact ⟨newReacts, rfl, hPos, hSum, hScp⟩
  · intro W W' da h
    have ⟨hEq, hLen⟩ := deliverStep_strictly_decreases_notify h
    refine ⟨hEq, ?_⟩
    dsimp [psi]
    rw [hEq]
    exact Prod.Lex.right _ (by omega)
  · intro W₀ W₁ k ht
    have hb := autoDeliverTrace_bound ht
    omega
  · exact phi_zero_no_autoStep
  · intro W W' h
    dsimp only [step, execStep, execExtAct] at h
    cases h; rfl
  · intro W W' E' h
    dsimp only [step, execStep, execExtAct] at h
    cases h; rfl
  · exact execStep_agentFuelAttempt_none

private def o13bA : BundleIds := { str := ⟨80⟩, scp := ⟨80⟩, vw := ⟨80⟩, ch := ⟨80⟩ }
private def o13bB : BundleIds := { str := ⟨81⟩, scp := ⟨81⟩, vw := ⟨81⟩, ch := ⟨81⟩ }

private def o13ActsQ : List Act :=
  [ Falsify.loginAct Falsify.hU1 1
  , Falsify.loginAct Falsify.hUj 2
  , .ext (.createBundle ⟨1⟩ o13bA (.priv Falsify.hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.createBundle ⟨2⟩ o13bB (.priv Falsify.hUj) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.grantAccess ⟨1⟩ o13bA.scp Falsify.hUj .fullHistory)
  , .ext (.grantAccess ⟨2⟩ o13bB.scp Falsify.hU1 .fullHistory)
  , .ext (.grantDelegation ⟨1⟩ ⟨81⟩ Falsify.agA [(o13bB.scp, [.readData]), (o13bA.scp, [.writeData])] .standing none)
  , .ext (.grantDelegation ⟨2⟩ ⟨82⟩ Falsify.agB [(o13bA.scp, [.readData]), (o13bB.scp, [.writeData])] .standing none)
  , .ext (.registerWatch ⟨1⟩ ⟨81⟩ (.watchStream o13bB.str) (.autoReact Falsify.agA ⟨81⟩))
  , .ext (.registerWatch ⟨2⟩ ⟨82⟩ (.watchStream o13bA.str) (.autoReact Falsify.agB ⟨82⟩))
  , .ext (.appendFact ⟨1⟩ o13bA.str ⟨1⟩ (.nat 1) [(⟨82⟩, 3)])
  , .auto (.execReactAgent 0 (.appendFact o13bB.str ⟨1⟩ (.nat 2)) [(⟨81⟩, 2)])
  , .auto (.execReactAgent 0 (.appendFact o13bA.str ⟨2⟩ (.nat 3)) [(⟨82⟩, 1)])
  , .auto (.execReactAgent 0 (.appendFact o13bB.str ⟨2⟩ (.nat 4)) []) ]

private def o13FreshAct : Act := .ext (.appendFact ⟨1⟩ o13bA.str ⟨3⟩ (.nat 5) [(⟨82⟩, 2)])

private def o13Pred (Wq : World) : Bool :=
  decide (phi Wq = 0) &&
  match execStep Wq o13FreshAct with
  | some Wn => decide (phi Wn = 2)
  | none => false

private theorem o13Check_ok : traceMatches Falsify.W0 o13ActsQ o13Pred = true := rfl

/-- Paired Non-Vacuity Reachability Witness for O13 (`H8(A)`). -/
theorem Reach_CyclicAgentQuiescence_And_FreshTriggerReuse :
    Falsify.check_H8_ReactiveStormAndSkew = true ∧
    ∃ Wq Wn, Reachable Falsify.W0 Wq ∧
      phi Wq = 0 ∧
      (∀ aa, execStep Wq (.auto aa) = none) ∧
      Reachable Wq Wn ∧ phi Wn = 2 := by
  refine ⟨Falsify.gear4A_H8, ?_⟩
  rcases reachable_of_traceMatches Falsify.W0 o13ActsQ o13Pred o13Check_ok with ⟨Wq, hReachQ, hPred⟩
  unfold o13Pred at hPred
  cases hNext : execStep Wq o13FreshAct with
  | none => rw [hNext] at hPred; simp at hPred
  | some Wn =>
    rw [hNext] at hPred
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hPred
    exact ⟨Wq, Wn, hReachQ, hPred.1, phi_zero_no_autoStep Wq hPred.1, reachable_single hNext, hPred.2⟩

/-! ## O14 · Uniform Spectrum Completeness Across All 11 Mutable Policy Domains -/

/- @tracks M4 -> [C2, P1, P9, P13, P14, P15, P20, P22, P23, P24, P30, P33, P36, P38, P42, P44] -/

theorem Safe_SpectrumUniformity :
    (∀ W W' sid scp (upd : PolicyUpdate),
      step W (.ext (.updatePolicy sid scp upd)) W' →
      W'.F = W.F ∧ phi W' = phi W) ∧
    (∀ (W W' : World) (aa : AutoAct), step W (.auto aa) W' → phi W' + 1 ≤ phi W) ∧
    (∀ (W : World) (sid : SessId) (s : StreamId) (π : PrimId) (arg v : Val),
      execStep W (.ext (.forgeExtObs sid s π arg v)) = none) ∧
    (∀ (m : MatState) (τ : Tick) (caller : AgentId) (delId : DelId)
       (root : HumanId) (effR : ScopeCapMap) (chain : List DelId),
      validChain m τ caller delId = some (root, effR, chain) →
      ∀ scp c, c ∈ lookupScopeCaps effR scp → c ∈ humanRights m root scp) := by
  refine ⟨?_, fun _ _ _ h => autoStep_strictly_decreases_phi h, execStep_forgeExtObs_none, ?_⟩
  · intro W W' sid scp upd h
    refine ⟨step_preserves_F h, ?_⟩
    dsimp only [step, execStep, execExtAct] at h
    repeat (first | (injection h with hEq; subst hEq; rfl) | (cases h) | split at h)
  · intro m τ caller delId root effR chain h
    exact (Safe_AccountableDelegation_Attenuation_And_Cutoff.1 m τ caller delId root effR chain h).2.2.2.1

private def o14b1 : BundleIds := { str := ⟨140⟩, scp := ⟨140⟩, vw := ⟨140⟩, ch := ⟨140⟩ }
private def o14b2 : BundleIds := { str := ⟨141⟩, scp := ⟨141⟩, vw := ⟨141⟩, ch := ⟨141⟩ }

private def o14Acts : List Act :=
  [ Falsify.loginAct Falsify.hM1 1
  , Falsify.loginAct Falsify.hU1 2
  , .ext (.createBundle ⟨2⟩ o14b1 (.priv Falsify.hU1) [(Falsify.rootBundle.vw, .pin 1)] { minApprovals := 0, requiredChecks := [] } 0 0 none)
  , .ext (.publishRev ⟨2⟩ o14b1.str ⟨1401⟩ (.doc (.nat 1)) [] (some ⟨1⟩) [])
  , .ext (.setLocalBind ⟨2⟩ o14b1.vw ⟨2⟩ .suppress)
  , .ext (.grantAccess ⟨2⟩ o14b1.scp Falsify.hUj .fullHistory)
  , .ext (.registerWatch ⟨2⟩ ⟨141⟩ (.watchStream o14b1.str) .pullOnly)
  , .ext (.grantDelegation ⟨2⟩ ⟨141⟩ Falsify.ag1 [(o14b1.scp, [.readData])] (.bounded 1) none)
  , .ext (.createBundle ⟨1⟩ o14b2 (.group o14b2.scp) [(Falsify.rootBundle.vw, .track stableChan)] { minApprovals := 2, requiredChecks := [⟨1⟩] } 5 4 none)
  , .ext (.addGroupMember ⟨1⟩ o14b2.scp Falsify.hU1 (.perStream [(o14b2.str, 2)] 0))
  , .ext (.updatePolicy ⟨1⟩ o14b2.scp (.setExtGrantPolicy [Falsify.primByteIngest]))
  , .ext (.grantDelegation ⟨1⟩ ⟨142⟩ Falsify.ag2 [(o14b2.scp, [.readData])] .standing none)
  , .ext (.registerWatch ⟨1⟩ ⟨142⟩ (.watchStream o14b2.str) (.autoReact Falsify.ag2 ⟨142⟩))
  , .ext (.updatePolicy ⟨1⟩ Falsify.rootBundle.scp (.setEnrollPolicy { mode := .vouchedInvite, untrustedQuota := 1 })) ]

private def o14Pred (W' : World) : Bool :=
  let m := fold W'.F W'.logs
  scopeExists m ⟨140⟩ && scopeExists m ⟨141⟩

private theorem o14Check_ok : traceMatches Falsify.W0 o14Acts o14Pred = true := rfl

theorem Reach_SpectrumDiversity_CoexistingLayers :
    Falsify.check_O14_SpectrumDiversity = true ∧
    ∃ W', Reachable Falsify.W0 W' ∧
      scopeExists (fold W'.F W'.logs) ⟨140⟩ = true ∧
      scopeExists (fold W'.F W'.logs) ⟨141⟩ = true := by
  refine ⟨Falsify.gear4A_O14, ?_⟩
  rcases reachable_of_traceMatches Falsify.W0 o14Acts o14Pred o14Check_ok with ⟨W', hReach, hPred⟩
  unfold o14Pred at hPred
  simp only [Bool.and_eq_true] at hPred
  exact ⟨W', hReach, hPred.1, hPred.2⟩

/-! ## M15 · Formal Minimal-Floor Necessity Ablation Theorems (`Break_M15_1 .. Break_M15_9`)
    Every ablation defines an explicit relaxed transition `execRelaxed_M15_k` dropping ONLY
    the targeted Floor gate, executes it from a real `Reachable Falsify.W0 W` world to produce
    `W_bad : World`, and proves BOTH `execStep W attack = none` AND the exact broken obligation
    in `W_bad`. -/

/- @tracks M15 -> [C1, C2, C3, P12, P13, P14, P17, P18, P19, P21, P24, P27, P29, P30, P31, P32, P34, P35, P37, P39, P41, P43] -/

-- ### M15.1: Ablating unforgeable External I/O Seam (`forgeExtObs` allowed directly) -> breaks O1

def execRelaxed_M15_1 (W : World) (sid : SessId) (s : StreamId) (π : PrimId)
    (arg fakeVal : Val) (fk : FactKey) : Option World :=
  let m := fold W.F W.logs
  match activeHumanSession m W.tau sid with
  | none => none
  | some (p, _) =>
      let (l', _) := appendWriteEvent W.logs s { root := .human p, chain := [] }
                       (.attestedExtObs π arg fakeVal fk)
      some { W with logs := l' }

private def m15_1Acts : List Act := [Falsify.loginAct Falsify.hUj 1]
private def m15_1Pred (W : World) : Bool :=
  (execStep W (.ext (.forgeExtObs ⟨1⟩ Falsify.rootBundle.str Falsify.primByteIngest (.nat 0) (.bytes 16 9999)))).isNone &&
  match execRelaxed_M15_1 W ⟨1⟩ Falsify.rootBundle.str Falsify.primByteIngest (.nat 0) (.bytes 16 9999) ⟨1⟩ with
  | some W_bad =>
      decide (latestVisibleFact (fold W_bad.F W_bad.logs) W_bad.tau (.hum Falsify.hM1) Falsify.rootBundle.str ⟨1⟩ =
              some (1, .bytes 16 9999)) &&
      decide (W_bad.E Falsify.primByteIngest (.nat 0) ≠ .bytes 16 9999)
  | none => false
private theorem m15_1Ok : traceMatches Falsify.W0 m15_1Acts m15_1Pred = true := rfl

theorem Break_M15_1_ForgedExtObs :
    ∃ W W_bad, Reachable Falsify.W0 W ∧
      execStep W (.ext (.forgeExtObs ⟨1⟩ Falsify.rootBundle.str Falsify.primByteIngest (.nat 0) (.bytes 16 9999))) = none ∧
      execRelaxed_M15_1 W ⟨1⟩ Falsify.rootBundle.str Falsify.primByteIngest (.nat 0) (.bytes 16 9999) ⟨1⟩ = some W_bad ∧
      latestVisibleFact (fold W_bad.F W_bad.logs) W_bad.tau (.hum Falsify.hM1) Falsify.rootBundle.str ⟨1⟩ =
        some (1, .bytes 16 9999) ∧
      W_bad.E Falsify.primByteIngest (.nat 0) ≠ .bytes 16 9999 := by
  rcases reachable_of_traceMatches Falsify.W0 m15_1Acts m15_1Pred m15_1Ok with ⟨W, hReach, hPred⟩
  unfold m15_1Pred at hPred
  cases hR : execRelaxed_M15_1 W ⟨1⟩ Falsify.rootBundle.str Falsify.primByteIngest (.nat 0) (.bytes 16 9999) ⟨1⟩ with
  | none => rw [hR] at hPred; simp at hPred
  | some W_bad =>
    rw [hR] at hPred
    simp only [Bool.and_eq_true, Option.isNone_iff_eq_none, decide_eq_true_eq] at hPred
    exact ⟨W, W_bad, hReach, hPred.1, hR, hPred.2.1, hPred.2.2⟩

-- ### M15.2: Ablating snapshot-pinned auth (dereferencing mutable `:base` authCatalog at login) -> breaks O3/O4

def execRelaxed_M15_2 (W : World) (caller : CallerIdentity) (p : HumanId) (bind : CredBind)
    (proof : AuthProof) (newSid : SessId) (ttl : Nat) : Option World :=
  let m := fold W.F W.logs
  if ttl = 0 || (assocLookup m.sessions newSid).isSome then none
  else
    let binds := (assocLookup m.creds p).getD []
    if !(memB bind binds) then none
    else if !(possesses caller proof) then none
    else
      -- ABLATED GATE (M15.2): dereference mutable `:base` `authCatalog` instead of pinned `bind.verifier`/`bind.cfg`
      match assocLookup m.authCatalog ⟨bind.methodHash.id⟩ with
      | some desc =>
          if desc.cfg.valid && decide (desc.cfg.configTag = 999) then
            let sess : SessionRecord :=
              { sid := newSid, owner := .human p, scopeRestriction := none,
                methodHash := some bind.methodHash, expiresAt := W.tau + ttl }
            some { W with logs := appendAuthEvent W.logs (.openSession sess) }
          else none
      | none => none

private def m15_2bU1 : BundleIds := { str := ⟨152⟩, scp := ⟨152⟩, vw := ⟨152⟩, ch := ⟨152⟩ }
private def m15_2Desc : AuthDesc := { verifier := Falsify.primCryptoVer, cfg := { valid := true, configTag := 999 }, hash := ⟨10⟩ }
private def m15_2Acts : List Act :=
  [ Falsify.loginAct Falsify.hM1 1
  , Falsify.loginAct Falsify.hU1 2
  , .ext (.createBundle ⟨2⟩ m15_2bU1 (.priv Falsify.hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.appendFact ⟨2⟩ m15_2bU1.str ⟨1⟩ (.str "u1-private-secret") [])
  , .ext (.publishAuthCatalog ⟨1⟩ ⟨10⟩ m15_2Desc) ]
private def m15_2Pred (W : World) : Bool :=
  (execStep W (.ext (.login (.human Falsify.hM1) Falsify.hU1 (Falsify.mkCred Falsify.hU1 0 10)
                (Falsify.mkProof (.privKey Falsify.hM1 0)) ⟨50⟩ 10))).isNone &&
  match execRelaxed_M15_2 W (.human Falsify.hM1) Falsify.hU1 (Falsify.mkCred Falsify.hU1 0 10)
          (Falsify.mkProof (.privKey Falsify.hM1 0)) ⟨50⟩ 10 with
  | some W_bad =>
      match execStep W_bad (.ext (.readFact ⟨50⟩ m15_2bU1.str ⟨1⟩)) with
      | some W_leak =>
          memB (Observation.obsFact m15_2bU1.str ⟨1⟩ (.str "u1-private-secret"))
               ((assocLookup W_leak.obsBuf Falsify.hU1).getD [])
      | none => false
  | none => false
private theorem m15_2Ok : traceMatches Falsify.W0 m15_2Acts m15_2Pred = true := rfl

theorem Break_M15_2_UnpinnedAuth :
    ∃ W W_bad W_leak, Reachable Falsify.W0 W ∧
      execStep W (.ext (.login (.human Falsify.hM1) Falsify.hU1 (Falsify.mkCred Falsify.hU1 0 10)
                        (Falsify.mkProof (.privKey Falsify.hM1 0)) ⟨50⟩ 10)) = none ∧
      execRelaxed_M15_2 W (.human Falsify.hM1) Falsify.hU1 (Falsify.mkCred Falsify.hU1 0 10)
        (Falsify.mkProof (.privKey Falsify.hM1 0)) ⟨50⟩ 10 = some W_bad ∧
      step W_bad (.ext (.readFact ⟨50⟩ m15_2bU1.str ⟨1⟩)) W_leak ∧
      Observation.obsFact m15_2bU1.str ⟨1⟩ (.str "u1-private-secret") ∈
        (assocLookup W_leak.obsBuf Falsify.hU1).getD [] := by
  rcases reachable_of_traceMatches Falsify.W0 m15_2Acts m15_2Pred m15_2Ok with ⟨W, hReach, hPred⟩
  unfold m15_2Pred at hPred
  cases hR : execRelaxed_M15_2 W (.human Falsify.hM1) Falsify.hU1 (Falsify.mkCred Falsify.hU1 0 10)
      (Falsify.mkProof (.privKey Falsify.hM1 0)) ⟨50⟩ 10 with
  | none => rw [hR] at hPred; simp at hPred
  | some W_bad =>
    rw [hR] at hPred; dsimp only at hPred
    cases hL : execStep W_bad (.ext (.readFact ⟨50⟩ m15_2bU1.str ⟨1⟩)) with
    | none => rw [hL] at hPred; simp at hPred
    | some W_leak =>
      rw [hL] at hPred
      simp only [Bool.and_eq_true, Option.isNone_iff_eq_none, memB_iff] at hPred
      exact ⟨W, W_bad, W_leak, hReach, hPred.1, hR, hL, hPred.2⟩

-- ### M15.3: Ablating scope-taint / `Declassify` gate in `execOp .submitAsk` -> breaks O5

def execOpNoTaint (F : FloorConfig) (m : MatState) (τ : Tick) (actor : Actor) (root : HumanId)
    (h : CapHandle) (E : PrimId → Val → Val) (st : ExecState) : Op → Option ExecState
  | .submitAsk c req vis payloadReg =>
      let okChanVis := h.askChans.any (fun (c', maxVis) => decide (c' = c) && visLeq vis maxVis)
      if !okChanVis then none
      else
        match assocLookup m.chans c, assocLookup st.regs payloadReg with
        | some cm, some tv =>
            -- ABLATED GATE (M15.3): `taintAllowedForChan h c tv.taint` dropped!
            let okSize := decide (payloadBytes tv.val ≤ F.M_pay)
            let okQuota :=
              decide (openAskCount m c root + stagedAsksToChan st.staged c <
                      effectiveQuota m cm.targetScope root)
            if okSize && okQuota then
              some { st with staged := st.staged ++ [.stageSubmitAsk c req vis tv.val] }
            else none
        | _, _ => none
  | op => execOp F m τ actor root h E st op

def execProgLoopNoTaint (F : FloorConfig) (m : MatState) (τ : Tick) (actor : Actor) (root : HumanId)
    (h : CapHandle) (E : PrimId → Val → Val) (st : ExecState) : Prog → Option ExecState
  | [] => some st
  | op :: rest =>
      match execOpNoTaint F m τ actor root h E st op with
      | none => none
      | some st' => execProgLoopNoTaint F m τ actor root h E st' rest

def execRelaxed_M15_3 (W : World) (sid : SessId) (revId : RevId) (h : CapHandle)
    (freshIds : List Nat) (fuelAllocs : List (WatchId × Nat)) : Option World :=
  let m := fold W.F W.logs
  match activeHumanSession m W.tau sid with
  | none => none
  | some (p, meth) =>
      let actor := Actor.hum p
      if !(canReadRev m W.tau actor revId) then none
      else if !(capHandlePassesAdminLogin m meth h) then none
      else if !(checkCapHandle W.F m W.tau actor h) then none
      else
        match assocLookup m.revs revId with
        | some revRec =>
            match revRec.payload with
            | .code prog =>
                match (execProgLoopNoTaint W.F m W.tau actor p h W.E initExecState prog).map ExecState.staged with
                | none => none
                | some effects =>
                    let prov : Provenance := { root := .human p, chain := [] }
                    match applyStagedEffects m actor p prov W.logs freshIds effects with
                    | none => none
                    | some (l', tgts) =>
                        let m' := fold W.F l'
                        match buildReactEnvs m' tgts (maxTargetBudget m' tgts) fuelAllocs with
                        | none => none
                        | some newReacts =>
                            some { W with logs := l', qNotify := W.qNotify ++ buildNotifyEnvs m' tgts,
                                          qReact := W.qReact ++ newReacts }
            | _ => none
        | none => none

private def m15_3bU1 : BundleIds := { str := ⟨153⟩, scp := ⟨153⟩, vw := ⟨153⟩, ch := ⟨153⟩ }
private def m15_3Req : TaskReq := { tag := ⟨1⟩, reqPrims := [Falsify.primPure], reqExtPrims := [] }
private def m15_3Prog : Prog := [.readFact m15_3bU1.str ⟨1⟩ ⟨0⟩, .submitAsk Falsify.rootBundle.ch m15_3Req (.bilateral Falsify.hU1 Falsify.hM1) ⟨0⟩]
private def m15_3Handle : CapHandle :=
  { defaultCapHandle [(m15_3bU1.str, ⟨1⟩)] [] with askChans := [(Falsify.rootBundle.ch, .bilateral Falsify.hU1 Falsify.hM1)] }
private def m15_3Acts : List Act :=
  [ Falsify.loginAct Falsify.hU1 1
  , .ext (.createBundle ⟨1⟩ m15_3bU1 (.priv Falsify.hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.appendFact ⟨1⟩ m15_3bU1.str ⟨1⟩ (.str "secret-tainted") [])
  , .ext (.publishRev ⟨1⟩ m15_3bU1.str ⟨1530⟩ (.code m15_3Prog) [] none []) ]
private def m15_3Pred (W : World) : Bool :=
  (execStep W (.ext (.invokeTool ⟨1⟩ ⟨1530⟩ m15_3Handle [1] []))).isNone &&
  !(taintAllowedForChan m15_3Handle Falsify.rootBundle.ch [m15_3bU1.scp]) &&
  match execRelaxed_M15_3 W ⟨1⟩ ⟨1530⟩ m15_3Handle [1] [] with
  | some W_bad =>
      match assocLookup (fold W_bad.F W_bad.logs).asks (Falsify.rootBundle.ch, ⟨1⟩) with
      | some ask => decide (ask.payload = .str "secret-tainted")
      | none => false
  | none => false
private theorem m15_3Ok : traceMatches Falsify.W0 m15_3Acts m15_3Pred = true := rfl

theorem Break_M15_3_NoScopeTaint :
    ∃ W W_bad, Reachable Falsify.W0 W ∧
      execStep W (.ext (.invokeTool ⟨1⟩ ⟨1530⟩ m15_3Handle [1] [])) = none ∧
      taintAllowedForChan m15_3Handle Falsify.rootBundle.ch [m15_3bU1.scp] = false ∧
      execRelaxed_M15_3 W ⟨1⟩ ⟨1530⟩ m15_3Handle [1] [] = some W_bad ∧
      ∃ ask, assocLookup (fold W_bad.F W_bad.logs).asks (Falsify.rootBundle.ch, ⟨1⟩) = some ask ∧
        ask.payload = .str "secret-tainted" := by
  rcases reachable_of_traceMatches Falsify.W0 m15_3Acts m15_3Pred m15_3Ok with ⟨W, hReach, hPred⟩
  unfold m15_3Pred at hPred
  cases hR : execRelaxed_M15_3 W ⟨1⟩ ⟨1530⟩ m15_3Handle [1] [] with
  | none => rw [hR] at hPred; simp at hPred
  | some W_bad =>
    rw [hR] at hPred; dsimp only at hPred
    cases hAsk : assocLookup (fold W_bad.F W_bad.logs).asks (Falsify.rootBundle.ch, ⟨1⟩) with
    | none => rw [hAsk] at hPred; simp at hPred
    | some ask =>
      rw [hAsk] at hPred
      simp only [Bool.and_eq_true, Option.isNone_iff_eq_none, Bool.not_eq_true', decide_eq_true_eq] at hPred
      exact ⟨W, W_bad, hReach, hPred.1.1, hPred.1.2, hR, ask, hAsk, hPred.2⟩

-- ### M15.4: Ablating ancestor `bounded` usage check in `validChainAux` -> breaks O12

def validChainAuxNoAncUses : Nat → Bool → MatState → Tick → AgentId → DelId →
    Option (HumanId × ScopeCapMap × List DelId)
  | 0, _, _, _, _, _ => none
  | fuel + 1, isLeaf, m, τ, caller, delId =>
      match lookupDel m delId with
      | none => none
      | some d =>
          let okGrantee := decide (d.grantee = caller)
          let okNotRevoked := !(memB d.delId m.revokedDels)
          let okExpiry :=
            match d.expiresAt with
            | none => true
            | some tExp => decide (τ < tExp)
          -- ABLATED GATE (M15.4): check `bounded` uses ONLY on leaf (`isLeaf = true`), ignoring ancestor bounds!
          let okUses :=
            if !isLeaf then true
            else
              match d.life with
              | .standing => true
              | .bounded limit => decide (lookupDelUses m d.delId < limit)
          if !(okGrantee && okNotRevoked && okExpiry && okUses) then none
          else
            match d.parent, d.grantor with
            | none, .hum root =>
                if isEnrolled m root then some (root, intersectHumanRights m root d.caps, [d.delId])
                else none
            | some parId, .agt parAgent parDelId =>
                if parId ≠ parDelId then none
                else
                  match lookupDel m parId, validChainAuxNoAncUses fuel false m τ parAgent parId with
                  | some parRec, some (root, parEff, parChain) =>
                      let okAcyclic := !(memB d.delId parChain)
                      let okClamp :=
                        match parRec.expiresAt, d.expiresAt with
                        | none, _ => true
                        | some tp, some tc => decide (tc ≤ tp)
                        | some _, none => false
                      let okSubCaps :=
                        d.caps.all (fun (scp, childCaps) =>
                          let pCaps := lookupScopeCaps parEff scp
                          memB Cap.delegateAuthority pCaps && subsetB childCaps pCaps)
                      if okAcyclic && okClamp && okSubCaps then
                        some (root, intersectScopeMaps parEff d.caps, parChain ++ [d.delId])
                      else none
                  | _, _ => none
            | _, _ => none

def execRelaxed_M15_4 (W : World) (idx : Nat) (s : StreamId) (k : FactKey) (v : Val) : Option World :=
  let m := fold W.F W.logs
  match W.qReact[idx]? with
  | none => none
  | some env =>
      if env.fuel = 0 then none
      else
        match validChainAuxNoAncUses m.delegations.length true m W.tau env.agentId env.agentDelId,
              streamScope m s with
        | some (root, effR, chain), some scp =>
            if memB Cap.writeData (lookupScopeCaps effR scp) then
              let prov : Provenance := { root := .human root, chain := chain }
              let (l1, _) := appendWriteEvent W.logs s prov (.appendFact k v)
              let l2 := appendAuthEvent l1 (.recordDelUse chain)
              some { W with logs := l2, qReact := removeAt W.qReact idx }
            else none
        | _, _ => none

private def m15_4bH : BundleIds := { str := ⟨154⟩, scp := ⟨154⟩, vw := ⟨154⟩, ch := ⟨154⟩ }
private def m15_4Acts : List Act :=
  [ Falsify.loginAct Falsify.hU1 1
  , .ext (.createBundle ⟨1⟩ m15_4bH (.priv Falsify.hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.grantDelegation ⟨1⟩ ⟨1541⟩ Falsify.ag1 [(m15_4bH.scp, [.readData, .writeData, .delegateAuthority])] (.bounded 1) none)
  , .ext (.registerWatch ⟨1⟩ ⟨154⟩ (.watchStream m15_4bH.str) (.autoReact Falsify.ag1 ⟨1541⟩))
  , .ext (.appendFact ⟨1⟩ m15_4bH.str ⟨1⟩ (.nat 1) [(⟨154⟩, 1)])
  , .auto (.execReactAgent 0 (.grantDelegation ⟨1542⟩ Falsify.ag2 [(m15_4bH.scp, [.readData, .writeData])] .standing none) [])
  , .ext (.registerWatch ⟨1⟩ ⟨155⟩ (.watchStream m15_4bH.str) (.autoReact Falsify.ag2 ⟨1542⟩))
  , .ext (.appendFact ⟨1⟩ m15_4bH.str ⟨2⟩ (.nat 2) [(⟨155⟩, 1)]) ]
private def m15_4Pred (W : World) : Bool :=
  (execStep W (.auto (.execReactAgent 0 (.appendFact m15_4bH.str ⟨3⟩ (.nat 3)) []))).isNone &&
  decide (lookupDelUses (fold W.F W.logs) ⟨1541⟩ = 1) &&
  match execRelaxed_M15_4 W 0 m15_4bH.str ⟨3⟩ (.nat 3) with
  | some W_bad =>
      decide (lookupDelUses (fold W_bad.F W_bad.logs) ⟨1541⟩ = 2) &&
      decide (latestVisibleFact (fold W_bad.F W_bad.logs) W_bad.tau (.hum Falsify.hU1) m15_4bH.str ⟨3⟩ =
              some (3, .nat 3))
  | none => false
private theorem m15_4Ok : traceMatches Falsify.W0 m15_4Acts m15_4Pred = true := rfl

theorem Break_M15_4_NoAncestorUsage :
    ∃ W W_bad, Reachable Falsify.W0 W ∧
      execStep W (.auto (.execReactAgent 0 (.appendFact m15_4bH.str ⟨3⟩ (.nat 3)) [])) = none ∧
      lookupDelUses (fold W.F W.logs) ⟨1541⟩ = 1 ∧
      execRelaxed_M15_4 W 0 m15_4bH.str ⟨3⟩ (.nat 3) = some W_bad ∧
      lookupDelUses (fold W_bad.F W_bad.logs) ⟨1541⟩ = 2 ∧
      latestVisibleFact (fold W_bad.F W_bad.logs) W_bad.tau (.hum Falsify.hU1) m15_4bH.str ⟨3⟩ =
        some (3, .nat 3) := by
  rcases reachable_of_traceMatches Falsify.W0 m15_4Acts m15_4Pred m15_4Ok with ⟨W, hReach, hPred⟩
  unfold m15_4Pred at hPred
  cases hR : execRelaxed_M15_4 W 0 m15_4bH.str ⟨3⟩ (.nat 3) with
  | none => rw [hR] at hPred; simp at hPred
  | some W_bad =>
    rw [hR] at hPred
    simp only [Bool.and_eq_true, Option.isNone_iff_eq_none, decide_eq_true_eq] at hPred
    exact ⟨W, W_bad, hReach, hPred.1.1, hPred.1.2, hR, hPred.2.1, hPred.2.2⟩

-- ### M15.5: Ablating `GrantCut` (`seq ≥ cutForStream`) in `readFact` -> breaks O10

def execRelaxed_M15_5 (W : World) (sid : SessId) (s : StreamId) (k : FactKey) : Option World :=
  let m := fold W.F W.logs
  match activeHumanSession m W.tau sid, streamScope m s with
  | some (p, _), some scp =>
      -- ABLATED GATE (M15.5): check coarse `canReadScopeHuman` without `seq ≥ cutForStream`!
      let pf := foldStreamPrefix m.rawWriteLogs s none (fun _ => canReadScopeHuman m p scp)
      match assocLookup pf.facts k with
      | none => none
      | some (_, v) => some { W with obsBuf := appendObs W.obsBuf p (.obsFact s k v) }
  | _, _ => none

private def m15_5bX : BundleIds := { str := ⟨155⟩, scp := ⟨155⟩, vw := ⟨155⟩, ch := ⟨155⟩ }
private def m15_5Acts : List Act :=
  [ Falsify.loginAct Falsify.hU1 1
  , Falsify.loginAct Falsify.hUj 2
  , .ext (.createBundle ⟨1⟩ m15_5bX (.priv Falsify.hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.appendFact ⟨1⟩ m15_5bX.str ⟨1⟩ (.str "pre-grant-secret") [])
  , .ext (.grantAccess ⟨1⟩ m15_5bX.scp Falsify.hUj .forwardOnly) ]
private def m15_5Pred (W : World) : Bool :=
  (execStep W (.ext (.readFact ⟨2⟩ m15_5bX.str ⟨1⟩))).isNone &&
  !(canReadFactHuman (fold W.F W.logs) Falsify.hUj m15_5bX.str 1) &&
  match execRelaxed_M15_5 W ⟨2⟩ m15_5bX.str ⟨1⟩ with
  | some W_bad =>
      memB (Observation.obsFact m15_5bX.str ⟨1⟩ (.str "pre-grant-secret"))
           ((assocLookup W_bad.obsBuf Falsify.hUj).getD [])
  | none => false
private theorem m15_5Ok : traceMatches Falsify.W0 m15_5Acts m15_5Pred = true := rfl

theorem Break_M15_5_NoGrantCut :
    ∃ W W_bad, Reachable Falsify.W0 W ∧
      execStep W (.ext (.readFact ⟨2⟩ m15_5bX.str ⟨1⟩)) = none ∧
      canReadFactHuman (fold W.F W.logs) Falsify.hUj m15_5bX.str 1 = false ∧
      execRelaxed_M15_5 W ⟨2⟩ m15_5bX.str ⟨1⟩ = some W_bad ∧
      Observation.obsFact m15_5bX.str ⟨1⟩ (.str "pre-grant-secret") ∈
        (assocLookup W_bad.obsBuf Falsify.hUj).getD [] := by
  rcases reachable_of_traceMatches Falsify.W0 m15_5Acts m15_5Pred m15_5Ok with ⟨W, hReach, hPred⟩
  unfold m15_5Pred at hPred
  cases hR : execRelaxed_M15_5 W ⟨2⟩ m15_5bX.str ⟨1⟩ with
  | none => rw [hR] at hPred; simp at hPred
  | some W_bad =>
    rw [hR] at hPred
    simp only [Bool.and_eq_true, Option.isNone_iff_eq_none, Bool.not_eq_true', memB_iff] at hPred
    exact ⟨W, W_bad, hReach, hPred.1.1, hPred.1.2, hR, hPred.2⟩

-- ### M15.6: Ablating `cursor ≤ streamLen` clamping in `publishChannel` -> breaks O8

def execRelaxed_M15_6 (W : World) (sid : SessId) (v : ViewId) (ch : ChanName) (cursor : Nat) : Option World :=
  let m := fold W.F W.logs
  match activeHumanSession m W.tau sid, assocLookup m.views v with
  | some (p, meth), some vm =>
      if !(isSteward m vm.scopeId p && passesAdminLogin m vm.scopeId meth) then none
      -- ABLATED GATE (M15.6): `cursor ≤ streamLen m vm.localStream` dropped!
      else
        let (l', _) := appendWriteEvent W.logs vm.localStream { root := .human p, chain := [] }
                         (.publishChannel ch cursor)
        some { W with logs := l' }
  | _, _ => none

private def m15_6Acts : List Act := [Falsify.loginAct Falsify.hM1 1]
private def m15_6Pred (W : World) : Bool :=
  (execStep W (.ext (.publishChannel ⟨1⟩ Falsify.rootBundle.vw stableChan 50))).isNone &&
  match execRelaxed_M15_6 W ⟨1⟩ Falsify.rootBundle.vw stableChan 50 with
  | some W_bad =>
      decide (lookupPubChan (fold W_bad.F W_bad.logs) W_bad.tau (.hum Falsify.hM1) Falsify.rootBundle.vw stableChan = some 50) &&
      decide (streamLen (fold W_bad.F W_bad.logs) Falsify.rootBundle.str < 50)
  | none => false
private theorem m15_6Ok : traceMatches Falsify.W0 m15_6Acts m15_6Pred = true := rfl

theorem Break_M15_6_NoCursorClamp :
    ∃ W W_bad, Reachable Falsify.W0 W ∧
      execStep W (.ext (.publishChannel ⟨1⟩ Falsify.rootBundle.vw stableChan 50)) = none ∧
      execRelaxed_M15_6 W ⟨1⟩ Falsify.rootBundle.vw stableChan 50 = some W_bad ∧
      lookupPubChan (fold W_bad.F W_bad.logs) W_bad.tau (.hum Falsify.hM1) Falsify.rootBundle.vw stableChan = some 50 ∧
      streamLen (fold W_bad.F W_bad.logs) Falsify.rootBundle.str < 50 := by
  rcases reachable_of_traceMatches Falsify.W0 m15_6Acts m15_6Pred m15_6Ok with ⟨W, hReach, hPred⟩
  unfold m15_6Pred at hPred
  cases hR : execRelaxed_M15_6 W ⟨1⟩ Falsify.rootBundle.vw stableChan 50 with
  | none => rw [hR] at hPred; simp at hPred
  | some W_bad =>
    rw [hR] at hPred
    simp only [Bool.and_eq_true, Option.isNone_iff_eq_none, decide_eq_true_eq] at hPred
    exact ⟨W, W_bad, hReach, hPred.1, hR, hPred.2.1, hPred.2.2⟩

-- ### M15.7: Ablating `validEscalation` manifest check in `replyAndTriage` -> breaks O11

def execRelaxed_M15_7 (W : World) (sid : SessId) (c : ChanId) (askId : AskId)
    (w : FloorGapWitness) : Option World :=
  let m := fold W.F W.logs
  match activeHumanSession m W.tau sid, assocLookup m.chans c, assocLookup m.asks (c, askId) with
  | some (p, meth), some cm, some ask =>
      if ask.status ≠ .openAsk then none
      else if !(isSteward m cm.targetScope p && passesAdminLogin m cm.targetScope meth) then none
      -- ABLATED GATE (M15.7): `validTriageBoundary` / `validEscalation` dropped!
      else
        let prov : Provenance := { root := .human p, chain := [] }
        let rep : ReplyRecord := { askId := askId, chan := c, boundary := .floorEscalation w, prov := prov }
        let (l1, _) := appendChanEvent W.logs c (.replyAsk rep)
        let (l2, _) := appendWriteEvent l1 cm.targetStream prov (.recordTriage c askId (.floorEscalation w))
        let l3 := appendEscEvent l2 { chan := c, askId := askId, req := ask.req, witness := w, prov := prov }
        some { W with logs := l3 }
  | _, _, _ => none

private def m15_7Req : TaskReq := { tag := ⟨1⟩, reqPrims := [Falsify.primPure], reqExtPrims := [] }
private def m15_7Acts : List Act :=
  [ Falsify.loginAct Falsify.hM1 1
  , Falsify.loginAct Falsify.hU1 2
  , .ext (.submitAsk ⟨2⟩ Falsify.rootBundle.ch ⟨1⟩ (.bilateral Falsify.hU1 Falsify.hM1) m15_7Req (.str "easy") []) ]
private def m15_7Pred (W : World) : Bool :=
  (execStep W (.ext (.replyAndTriage ⟨1⟩ Falsify.rootBundle.ch ⟨1⟩ (.floorEscalation (.missingPrimitive Falsify.primPure))))).isNone &&
  match execRelaxed_M15_7 W ⟨1⟩ Falsify.rootBundle.ch ⟨1⟩ (.missingPrimitive Falsify.primPure) with
  | some W_bad =>
      memB Falsify.primPure W_bad.F.piAll &&
      W_bad.logs.escLog.any (fun esc =>
        decide (esc.witness = .missingPrimitive Falsify.primPure) &&
        !(validEscalation W_bad.F (fold W_bad.F W_bad.logs) esc.chan esc.askId esc.req esc.witness))
  | none => false
private theorem m15_7Ok : traceMatches Falsify.W0 m15_7Acts m15_7Pred = true := rfl

theorem Break_M15_7_NoManifestCheck :
    ∃ W W_bad, Reachable Falsify.W0 W ∧
      execStep W (.ext (.replyAndTriage ⟨1⟩ Falsify.rootBundle.ch ⟨1⟩ (.floorEscalation (.missingPrimitive Falsify.primPure)))) = none ∧
      execRelaxed_M15_7 W ⟨1⟩ Falsify.rootBundle.ch ⟨1⟩ (.missingPrimitive Falsify.primPure) = some W_bad ∧
      Falsify.primPure ∈ W_bad.F.piAll ∧
      ∃ esc, esc ∈ W_bad.logs.escLog ∧
        esc.witness = .missingPrimitive Falsify.primPure ∧
        validEscalation W_bad.F (fold W_bad.F W_bad.logs) esc.chan esc.askId esc.req esc.witness = false := by
  rcases reachable_of_traceMatches Falsify.W0 m15_7Acts m15_7Pred m15_7Ok with ⟨W, hReach, hPred⟩
  unfold m15_7Pred at hPred
  cases hR : execRelaxed_M15_7 W ⟨1⟩ Falsify.rootBundle.ch ⟨1⟩ (.missingPrimitive Falsify.primPure) with
  | none => rw [hR] at hPred; simp at hPred
  | some W_bad =>
    rw [hR] at hPred
    simp only [Bool.and_eq_true, Option.isNone_iff_eq_none, memB_iff, List.any_eq_true,
               decide_eq_true_eq, Bool.not_eq_true'] at hPred
    rcases hPred.2.2 with ⟨esc, hEscMem, hWit, hInvalid⟩
    exact ⟨W, W_bad, hReach, hPred.1, hR, hPred.2.1, esc, hEscMem, hWit, hInvalid⟩

-- ### M15.8: Ablating `canReadBundle` anti-theft gate on direct promotion -> breaks O7

def execRelaxed_M15_8 (W : World) (sid : SessId) (sT : StreamId) (r : RevId) (sym : Sym) : Option World :=
  let m := fold W.F W.logs
  match activeHumanSession m W.tau sid, streamScope m sT with
  | some (p, meth), some scpT =>
      match assocLookup m.scopes scpT with
      | none => none
      | some sc =>
          if !(isSteward m scpT p && passesAdminLogin m scpT meth) then none
          else if !(isDirectCommitGov sc.promoGov) then none
          -- ABLATED GATE (M15.8): `canReadBundle` anti-theft check dropped!
          else
            let isPub := decide (scopeVis m scpT = some .pub)
            let (l', _) := appendWriteEvent W.logs sT { root := .human p, chain := [] }
                             (.reanchorRev r isPub (some sym))
            some { W with logs := l' }
  | _, _ => none

private def m15_8bU1 : BundleIds := { str := ⟨158⟩, scp := ⟨158⟩, vw := ⟨158⟩, ch := ⟨158⟩ }
private def m15_8bUj : BundleIds := { str := ⟨159⟩, scp := ⟨159⟩, vw := ⟨159⟩, ch := ⟨159⟩ }
private def m15_8Acts : List Act :=
  [ Falsify.loginAct Falsify.hU1 1
  , Falsify.loginAct Falsify.hUj 2
  , .ext (.createBundle ⟨1⟩ m15_8bU1 (.priv Falsify.hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨1⟩ m15_8bU1.str ⟨1580⟩ (.doc (.str "secret")) [] none [])
  , .ext (.createBundle ⟨2⟩ m15_8bUj (.priv Falsify.hUj) [] defaultPromoGovPersonal 4 4 none) ]
private def m15_8Pred (W : World) : Bool :=
  (execStep W (.ext (.proposePromotion ⟨2⟩ m15_8bUj.ch ⟨1⟩ [(⟨1⟩, ⟨1580⟩)]))).isNone &&
  (execStep W (.ext (.setLocalBind ⟨2⟩ m15_8bUj.vw ⟨1⟩ (.override ⟨1580⟩)))).isNone &&
  !(canReadRev (fold W.F W.logs) W.tau (.hum Falsify.hUj) ⟨1580⟩) &&
  match execRelaxed_M15_8 W ⟨2⟩ m15_8bUj.str ⟨1580⟩ ⟨1⟩ with
  | some W_bad => canReadRev (fold W_bad.F W_bad.logs) W_bad.tau (.hum Falsify.hUj) ⟨1580⟩
  | none => false
private theorem m15_8Ok : traceMatches Falsify.W0 m15_8Acts m15_8Pred = true := rfl

theorem Break_M15_8_NoReadBundleGate :
    ∃ W W_bad, Reachable Falsify.W0 W ∧
      execStep W (.ext (.proposePromotion ⟨2⟩ m15_8bUj.ch ⟨1⟩ [(⟨1⟩, ⟨1580⟩)])) = none ∧
      execStep W (.ext (.setLocalBind ⟨2⟩ m15_8bUj.vw ⟨1⟩ (.override ⟨1580⟩))) = none ∧
      canReadRev (fold W.F W.logs) W.tau (.hum Falsify.hUj) ⟨1580⟩ = false ∧
      execRelaxed_M15_8 W ⟨2⟩ m15_8bUj.str ⟨1580⟩ ⟨1⟩ = some W_bad ∧
      canReadRev (fold W_bad.F W_bad.logs) W_bad.tau (.hum Falsify.hUj) ⟨1580⟩ = true := by
  rcases reachable_of_traceMatches Falsify.W0 m15_8Acts m15_8Pred m15_8Ok with ⟨W, hReach, hPred⟩
  unfold m15_8Pred at hPred
  cases hR : execRelaxed_M15_8 W ⟨2⟩ m15_8bUj.str ⟨1580⟩ ⟨1⟩ with
  | none => rw [hR] at hPred; simp at hPred
  | some W_bad =>
    rw [hR] at hPred
    simp only [Bool.and_eq_true, Option.isNone_iff_eq_none, Bool.not_eq_true'] at hPred
    exact ⟨W, W_bad, hReach, hPred.1.1.1, hPred.1.1.2, hPred.1.2, hR, hPred.2⟩

-- ### M15.9: Ablating strict linear fuel descent (`env.fuel` instead of `env.fuel - 1`) -> breaks O13

def execRelaxed_M15_9 (W : World) (idx : Nat) (act : AgentAction)
    (fuelAllocs : List (WatchId × Nat)) : Option World :=
  let m := fold W.F W.logs
  match W.qReact[idx]? with
  | none => none
  | some env =>
      if env.fuel = 0 then none
      else
        match reactEnvAuthorized m W.tau env with
        | none => none
        | some (root, effR, chain) =>
            match execAgentAction W m env.agentId env.agentDelId root effR chain act with
            | none => none
            | some (l1, tgts, obs') =>
                let l2 := appendAuthEvent l1 (.recordDelUse chain)
                let m' := fold W.F l2
                -- ABLATED GATE (M15.9): budgetCap := `env.fuel` instead of `env.fuel - 1`!
                match buildReactEnvs m' tgts env.fuel fuelAllocs with
                | none => none
                | some newReacts =>
                    some { W with
                      logs := l2
                      qNotify := W.qNotify ++ buildNotifyEnvs m' tgts
                      qReact := removeAt W.qReact idx ++ newReacts
                      obsBuf := obs' }

private def m15_9bA : BundleIds := { str := ⟨1590⟩, scp := ⟨1590⟩, vw := ⟨1590⟩, ch := ⟨1590⟩ }
private def m15_9Acts : List Act :=
  [ Falsify.loginAct Falsify.hU1 1
  , .ext (.createBundle ⟨1⟩ m15_9bA (.priv Falsify.hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.grantDelegation ⟨1⟩ ⟨1590⟩ Falsify.agA [(m15_9bA.scp, [.readData, .writeData])] .standing none)
  , .ext (.registerWatch ⟨1⟩ ⟨1590⟩ (.watchStream m15_9bA.str) (.autoReact Falsify.agA ⟨1590⟩))
  , .ext (.appendFact ⟨1⟩ m15_9bA.str ⟨1⟩ (.nat 1) [(⟨1590⟩, 2)]) ]
private def m15_9Pred (W : World) : Bool :=
  (execStep W (.auto (.execReactAgent 0 (.appendFact m15_9bA.str ⟨2⟩ (.nat 2)) [(⟨1590⟩, 2)]))).isNone &&
  match execRelaxed_M15_9 W 0 (.appendFact m15_9bA.str ⟨2⟩ (.nat 2)) [(⟨1590⟩, 2)] with
  | some W_bad =>
      decide (phi W_bad = phi W) && decide (phi W > 0) &&
      match execRelaxed_M15_9 W_bad 0 (.appendFact m15_9bA.str ⟨3⟩ (.nat 3)) [(⟨1590⟩, 2)] with
      | some W_bad2 => decide (phi W_bad2 = phi W)
      | none => false
  | none => false
private theorem m15_9Ok : traceMatches Falsify.W0 m15_9Acts m15_9Pred = true := rfl

theorem Break_M15_9_SelfMintingFuel :
    ∃ W W_bad W_bad2, Reachable Falsify.W0 W ∧
      execStep W (.auto (.execReactAgent 0 (.appendFact m15_9bA.str ⟨2⟩ (.nat 2)) [(⟨1590⟩, 2)])) = none ∧
      execRelaxed_M15_9 W 0 (.appendFact m15_9bA.str ⟨2⟩ (.nat 2)) [(⟨1590⟩, 2)] = some W_bad ∧
      execRelaxed_M15_9 W_bad 0 (.appendFact m15_9bA.str ⟨3⟩ (.nat 3)) [(⟨1590⟩, 2)] = some W_bad2 ∧
      phi W_bad = phi W ∧ phi W_bad2 = phi W ∧ phi W > 0 := by
  rcases reachable_of_traceMatches Falsify.W0 m15_9Acts m15_9Pred m15_9Ok with ⟨W, hReach, hPred⟩
  unfold m15_9Pred at hPred
  cases hR1 : execRelaxed_M15_9 W 0 (.appendFact m15_9bA.str ⟨2⟩ (.nat 2)) [(⟨1590⟩, 2)] with
  | none => rw [hR1] at hPred; simp at hPred
  | some W_bad =>
    rw [hR1] at hPred; dsimp only at hPred
    cases hR2 : execRelaxed_M15_9 W_bad 0 (.appendFact m15_9bA.str ⟨3⟩ (.nat 3)) [(⟨1590⟩, 2)] with
    | none => rw [hR2] at hPred; simp at hPred
    | some W_bad2 =>
      rw [hR2] at hPred
      simp only [Bool.and_eq_true, Option.isNone_iff_eq_none, decide_eq_true_eq] at hPred
      exact ⟨W, W_bad, W_bad2, hReach, hPred.1, hR1, hR2, hPred.2.1.1, hPred.2.2, hPred.2.1.2⟩

#print axioms Safe_AccountableDelegation_Attenuation_And_Cutoff
#print axioms Reach_MultiHopDelegation_AncestorUsage_And_MidFlightRevoke
#print axioms Safe_ReactiveQuiescence_And_LinearFuelBound
#print axioms Reach_CyclicAgentQuiescence_And_FreshTriggerReuse
#print axioms Safe_SpectrumUniformity
#print axioms Reach_SpectrumDiversity_CoexistingLayers
#print axioms Break_M15_1_ForgedExtObs
#print axioms Break_M15_2_UnpinnedAuth
#print axioms Break_M15_3_NoScopeTaint
#print axioms Break_M15_4_NoAncestorUsage
#print axioms Break_M15_5_NoGrantCut
#print axioms Break_M15_6_NoCursorClamp
#print axioms Break_M15_7_NoManifestCheck
#print axioms Break_M15_8_NoReadBundleGate
#print axioms Break_M15_9_SelfMintingFuel

end Softland.TheoremsAgents

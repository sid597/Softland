/-
  Softland/TheoremsProtocol.lean
  Gear 4B Unbounded Machine-Checked Proofs for O6-O11 (Protocol, Promotion,
  Evolution, K-Deep Composition & Cycles, Async Permission Skew, & Unfakeable
  3-Boundary Triage / External Escalation).

  Pure Lean 4 (no Mathlib, complete kernel-checked proofs only).
  Every safety theorem (`Safe_*`) is paired with its non-vacuity reachability
  witness (`Reach_*`) on the exact same transition relation `step`.
-/

import Softland.Step
import Softland.Falsify

namespace Softland.TheoremsProtocol

open Softland

/-! ## Shared Trace, Reachability, & Algebraic Fold Lemmas -/

theorem reachable_single {W W' : World} {a : Act} (h : step W a W') :
    Reachable W W' :=
  .tail (.refl W) h

theorem reachable_trans {W₀ W₁ W₂ : World}
    (h1 : Reachable W₀ W₁) (h2 : Reachable W₁ W₂) : Reachable W₀ W₂ := by
  induction h2 with
  | refl => exact h1
  | tail _ hstep ih => exact .tail ih hstep

theorem runActs_reachable (W W' : World) (acts : List Act)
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

def traceMatches (W : World) (acts : List Act) (pred : World → Bool) : Bool :=
  match Falsify.runActs W acts with
  | none => false
  | some W' => pred W'

theorem reachable_of_traceMatches (W : World) (acts : List Act) (pred : World → Bool)
    (h : traceMatches W acts pred = true) :
    ∃ W', Reachable W W' ∧ pred W' = true := by
  unfold traceMatches at h
  cases hr : Falsify.runActs W acts with
  | none => rw [hr] at h; cases h
  | some W' =>
    rw [hr] at h
    exact ⟨W', runActs_reachable W W' acts hr, h⟩

theorem mem_insertUnique_self {α : Type} [DecidableEq α] (x : α) (xs : List α) :
    x ∈ insertUnique x xs := by
  unfold insertUnique
  cases hm : memB x xs with
  | true => simp [(memB_iff x xs).mp hm]
  | false => simp

theorem mem_insertUnique_of_mem {α : Type} [DecidableEq α] {x y : α} {xs : List α}
    (h : x ∈ xs) : x ∈ insertUnique y xs := by
  unfold insertUnique
  cases memB y xs with
  | true => simpa using h
  | false => exact List.mem_cons_of_mem y h

theorem assocLookup_some_mem_keys {α β : Type} [DecidableEq α]
    (m : List (α × β)) (k : α) (v : β) (h : assocLookup m k = some v) :
    k ∈ assocKeys m := by
  induction m with
  | nil => simp [assocLookup] at h
  | cons kv rest ih =>
    rcases kv with ⟨k', v'⟩
    simp only [assocLookup] at h
    by_cases hEq : k' = k
    · subst hEq; simp [assocKeys]
    · simp only [hEq, ↓reduceIte] at h
      exact List.mem_cons_of_mem k' (ih h)

theorem assocLookup_none_iff_not_mem_keys {α β : Type} [DecidableEq α]
    (m : List (α × β)) (k : α) :
    assocLookup m k = none ↔ k ∉ assocKeys m := by
  induction m with
  | nil => simp [assocLookup, assocKeys]
  | cons kv rest ih =>
    rcases kv with ⟨k', v'⟩
    simp only [assocLookup, assocKeys, List.map_cons, List.mem_cons, not_or]
    by_cases hEq : k' = k
    · subst hEq; simp
    · simp only [hEq, ↓reduceIte, ih]
      exact ⟨fun h => ⟨Ne.symm hEq, h⟩, fun h => h.2⟩

theorem mem_assocKeys_assocSet {α β : Type} [DecidableEq α]
    (m : List (α × β)) (k x : α) (v : β)
    (h : x ∈ assocKeys (assocSet m k v)) : x = k ∨ x ∈ assocKeys m := by
  induction m with
  | nil =>
    simp [assocSet, assocKeys] at h
    exact Or.inl h
  | cons kv rest ih =>
    rcases kv with ⟨k', v'⟩
    simp only [assocSet] at h
    by_cases hEq : k' = k
    · subst hEq
      simp only [↓reduceIte, assocKeys, List.map_cons, List.mem_cons] at h ⊢
      cases h with
      | inl h1 => exact Or.inl h1
      | inr h2 => exact Or.inr (Or.inr h2)
    · simp only [hEq, ↓reduceIte, assocKeys, List.map_cons, List.mem_cons] at h ⊢
      cases h with
      | inl h1 => exact Or.inr (Or.inl h1)
      | inr h2 =>
        cases ih h2 with
        | inl hx => exact Or.inl hx
        | inr hr => exact Or.inr (Or.inr hr)

theorem assocKeys_assocSet_nodup {α β : Type} [DecidableEq α]
    (m : List (α × β)) (k : α) (v : β) (hNd : (assocKeys m).Nodup) :
    (assocKeys (assocSet m k v)).Nodup := by
  induction m with
  | nil =>
    simp only [assocSet, assocKeys, List.map_cons, List.map_nil]
    exact List.nodup_cons.mpr ⟨by simp, List.nodup_nil⟩
  | cons kv rest ih =>
    rcases kv with ⟨k', v'⟩
    simp only [assocSet]
    by_cases hEq : k' = k
    · subst hEq
      simpa [assocKeys] using hNd
    · simp only [hEq, ↓reduceIte, assocKeys, List.map_cons]
      have hNd' : (k' :: assocKeys rest).Nodup := hNd
      have ⟨hkNot, hRestNd⟩ := List.nodup_cons.mp hNd'
      refine List.nodup_cons.mpr ⟨?_, ih hRestNd⟩
      intro hMem
      cases mem_assocKeys_assocSet rest k k' v hMem with
      | inl hkk => exact hEq hkk
      | inr hr => exact hkNot hr

theorem assocSet_eq_append_of_none {α β : Type} [DecidableEq α]
    (m : List (α × β)) (k : α) (v : β) (hNone : assocLookup m k = none) :
    assocSet m k v = m ++ [(k, v)] := by
  induction m with
  | nil => rfl
  | cons kv rest ih =>
    rcases kv with ⟨k', v'⟩
    simp only [assocLookup] at hNone
    by_cases hEq : k' = k
    · simp [hEq] at hNone
    · simp only [hEq, ↓reduceIte] at hNone
      simp only [assocSet, hEq, ↓reduceIte, List.cons_append]
      rw [ih hNone]

theorem filter_ne_assocSet_other {α β : Type} [DecidableEq α]
    (m : List (α × β)) (k0 k : α) (v : β) (hne : k ≠ k0) :
    (assocSet m k v).filter (fun kv => decide (kv.1 ≠ k0)) =
    assocSet (m.filter (fun kv => decide (kv.1 ≠ k0))) k v := by
  induction m with
  | nil => simp [assocSet, hne]
  | cons kv rest ih =>
    rcases kv with ⟨k', v'⟩
    simp only [assocSet]
    by_cases hk : k' = k
    · subst hk
      simp only [↓reduceIte, List.filter_cons, hne, ne_eq, not_false_eq_true, decide_true, assocSet]
    · simp only [hk, ↓reduceIte]
      by_cases h0 : k' = k0
      · subst h0
        simp only [List.filter_cons, ne_eq, not_true_eq_false, decide_false, Bool.false_eq_true, ↓reduceIte]
        exact ih
      · simp only [List.filter_cons, h0, ne_eq, not_false_eq_true, decide_true, ↓reduceIte, assocSet, hk]
        rw [ih]

theorem filter_ne_assocSet_same {α β : Type} [DecidableEq α]
    (m : List (α × β)) (k0 : α) (v : β) :
    (assocSet m k0 v).filter (fun kv => decide (kv.1 ≠ k0)) =
    m.filter (fun kv => decide (kv.1 ≠ k0)) := by
  induction m with
  | nil => simp [assocSet]
  | cons kv rest ih =>
    rcases kv with ⟨k', v'⟩
    simp only [assocSet]
    by_cases hk : k' = k0
    · subst hk
      simp only [↓reduceIte, List.filter_cons, ne_eq, not_true_eq_false, decide_false, Bool.false_eq_true]
    · simp only [hk, ↓reduceIte, List.filter_cons, ne_eq, not_false_eq_true, decide_true]
      rw [ih]

theorem mem_assocSet_same_key {α β : Type} [DecidableEq α]
    (m : List (α × β)) (k0 k : α) (v w : β)
    (hMem : (k0, w) ∈ assocSet m k v) :
    (k0 = k ∧ w = v) ∨ (k0, w) ∈ m := by
  induction m with
  | nil =>
    simp [assocSet] at hMem
    exact Or.inl hMem
  | cons kv rest ih =>
    rcases kv with ⟨k', v'⟩
    simp only [assocSet] at hMem
    by_cases hk : k' = k
    · subst hk
      simp only [↓reduceIte, List.mem_cons] at hMem
      cases hMem with
      | inl hEq =>
        injection hEq with h1 h2
        exact Or.inl ⟨h1, h2⟩
      | inr hr => exact Or.inr (List.mem_cons_of_mem _ hr)
    · simp only [hk, ↓reduceIte, List.mem_cons] at hMem
      cases hMem with
      | inl hEq => exact Or.inr (hEq ▸ List.mem_cons_self)
      | inr hr =>
        cases ih hr with
        | inl h1 => exact Or.inl h1
        | inr h2 => exact Or.inr (List.mem_cons_of_mem _ h2)

theorem assocLookup_append {α β : Type} [DecidableEq α]
    (l1 l2 : List (α × β)) (k : α) :
    assocLookup (l1 ++ l2) k =
      match assocLookup l1 k with | some v => some v | none => assocLookup l2 k := by
  induction l1 with
  | nil => rfl
  | cons kv r ihr =>
    rcases kv with ⟨k', v'⟩
    simp only [List.cons_append, assocLookup]
    split <;> simp [ihr]

theorem appendWriteEvent_logs_prefix (logs : Logs) (s : StreamId)
    (prov : Provenance) (payload : WritePayload) :
    LogPrefix logs (appendWriteEvent logs s prov payload).1 := by
  unfold appendWriteEvent
  refine ⟨?_, ListPrefix.refl _, fun c evs h => ⟨evs, h, ListPrefix.refl _⟩, ListPrefix.refl _⟩
  intro s' evs h
  by_cases hEq : s = s'
  · subst hEq
    rw [assocLookup_set_same]
    refine ⟨(assocLookup logs.writeLogs s).getD [] ++ [{ seq := ((assocLookup logs.writeLogs s).getD []).length, prov := prov, payload := payload }], rfl, ?_⟩
    simp only [h, Option.getD_some]
    exact ListPrefix.append_right _ _
  · rw [assocLookup_set_other _ _ _ _ hEq]
    exact ⟨evs, h, ListPrefix.refl _⟩

theorem visLeq_trans {v1 v2 v3 : Visibility}
    (h12 : visLeq v1 v2 = true) (h23 : visLeq v2 v3 = true) :
    visLeq v1 v3 = true := by
  unfold visLeq at h12 h23 ⊢
  by_cases heq12 : v1 = v2
  · subst heq12; exact h23
  · by_cases heq23 : v2 = v3
    · subst heq23; exact h12
    · simp only [heq12, ↓reduceIte] at h12
      simp only [heq23, ↓reduceIte] at h23
      cases v1 <;> cases v2 <;> cases v3 <;> simp_all

theorem applyStagedEffectsGo_inLogs_nodup (m : MatState) (actor : Actor) (root : HumanId)
    (prov : Provenance) (effs : List StagedEffect) (l : Logs) (ids usedIds : List Nat)
    (tgts : List (WatchTarget × Nat)) (l' : Logs) (tgts' : List (WatchTarget × Nat))
    (hNd : (assocKeys l.inLogs).Nodup)
    (h : applyStagedEffectsGo m actor root prov effs l ids usedIds tgts = some (l', tgts')) :
    (assocKeys l'.inLogs).Nodup := by
  induction effs generalizing l ids usedIds tgts with
  | nil =>
    simp [applyStagedEffectsGo] at h
    rcases h with ⟨rfl, _⟩
    exact hNd
  | cons eff rest ih =>
    cases eff with
    | stageWriteFact s k v =>
      dsimp only [applyStagedEffectsGo] at h
      exact ih _ _ _ _ (by simpa [appendWriteEvent] using hNd) h
    | stageSubmitAsk c req vis payload =>
      dsimp only [applyStagedEffectsGo] at h
      cases ids with
      | nil => cases h
      | cons idNat restIds =>
        dsimp only at h
        split at h
        · cases h
        · exact ih _ _ _ _ (assocKeys_assocSet_nodup l.inLogs c _ hNd) h
    | stageExtObs obsS π arg obs fk =>
      dsimp only [applyStagedEffectsGo] at h
      exact ih _ _ _ _ (by simpa [appendWriteEvent] using hNd) h
    | stageMintDelegate grantee caps life tExp =>
      dsimp only [applyStagedEffectsGo] at h
      cases ids with
      | nil => cases h
      | cons idNat restIds =>
        dsimp only at h
        split at h
        · cases h
        · exact ih _ _ _ _ (by simpa [appendAuthEvent] using hNd) h
    | stageUpdatePolicy scp upd =>
      dsimp only [applyStagedEffectsGo] at h
      cases hCs : scopeControlStream m scp with
      | none => rw [hCs] at h; cases h
      | some cs => rw [hCs] at h; exact ih _ _ _ _ (by simpa [appendWriteEvent] using hNd) h
    | stageGrantAccess scp p gc =>
      dsimp only [applyStagedEffectsGo] at h
      cases hCs : scopeControlStream m scp with
      | none => rw [hCs] at h; cases h
      | some cs => rw [hCs] at h; exact ih _ _ _ _ (by simpa [appendWriteEvent] using hNd) h

private theorem bundleFold_reanchor_inLogs (sT : StreamId) (prov : Provenance) (isPub : Bool)
    (bundle : List (Sym × RevId)) (l : Logs) (tgts : List (WatchTarget × Nat)) :
    (bundle.foldl (fun (accL, accT) (sym, r) =>
      let (lNext, seq) := appendWriteEvent accL sT prov (.reanchorRev r isPub (some sym))
      (lNext, accT ++ [(.watchStream sT, seq)])) (l, tgts)).1.inLogs = l.inLogs := by
  induction bundle generalizing l tgts with
  | nil => rfl
  | cons sr rest ih =>
    rcases sr with ⟨sym, r⟩
    simp only [List.foldl_cons]
    exact ih _ _

theorem execAgentAction_inLogs_nodup (W : World) (m : MatState) (ag : AgentId) (delId : DelId)
    (root : HumanId) (effR : ScopeCapMap) (chain : List DelId) (act : AgentAction)
    (l1 : Logs) (tgts : List (WatchTarget × Nat)) (obs' : List (HumanId × List Observation))
    (hNd : (assocKeys W.logs.inLogs).Nodup)
    (h : execAgentAction W m ag delId root effR chain act = some (l1, tgts, obs')) :
    (assocKeys l1.inLogs).Nodup := by
  cases act with
  | invokeTool revId capH freshIds =>
    dsimp only [execAgentAction] at h
    split at h
    · cases h
    · cases hRev : assocLookup m.revs revId with
      | none => rw [hRev] at h; cases h
      | some revRec =>
        rw [hRev] at h; dsimp only at h
        cases hPay : revRec.payload with
        | doc _ => rw [hPay] at h; cases h
        | query _ => rw [hPay] at h; cases h
        | authDesc _ => rw [hPay] at h; cases h
        | code prog =>
          rw [hPay] at h; dsimp only at h
          cases hExec : execProg W.F m W.tau (.agt ag delId) root capH W.E prog with
          | none => rw [hExec] at h; cases h
          | some effs =>
            rw [hExec] at h; dsimp only at h
            cases hApp : applyStagedEffects m (.agt ag delId) root { root := .human root, chain := chain } W.logs freshIds effs with
            | none => rw [hApp] at h; cases h
            | some res =>
              rcases res with ⟨l', tgts'⟩
              rw [hApp] at h; injection h with hEq; injection hEq with hL _
              subst hL
              exact applyStagedEffectsGo_inLogs_nodup m (.agt ag delId) root _ effs W.logs freshIds [] [] l' tgts' hNd hApp
  | commitPromotion c sT propId bundle =>
    dsimp only [execAgentAction] at h
    repeat (first
      | (injection h with hEq; injection hEq with hL _; subst hL;
         dsimp only [appendChanEvent];
         rw [bundleFold_reanchor_inLogs];
         exact assocKeys_assocSet_nodup _ _ _ hNd)
      | (cases h)
      | split at h)
  | replyAndTriage c askId boundary =>
    dsimp only [execAgentAction] at h
    cases boundary <;>
      repeat (first
        | (injection h with hEq; injection hEq with hL _; subst hL;
           exact assocKeys_assocSet_nodup _ _ _ hNd)
        | (cases h)
        | split at h)
  | _ =>
    dsimp only [execAgentAction] at h
    repeat (first
      | (injection h with hEq; injection hEq with hL _; subst hL;
         first | exact hNd | exact assocKeys_assocSet_nodup _ _ _ hNd)
      | (cases h)
      | split at h)

theorem step_preserves_inLogs_nodup {W W' : World} {a : Act}
    (hNd : (assocKeys W.logs.inLogs).Nodup) (h : step W a W') :
    (assocKeys W'.logs.inLogs).Nodup := by
  unfold step execStep at h
  cases a with
  | deliver da =>
    cases da; dsimp only [execDeliverAct] at h
    repeat (first | (injection h with hEq; subst hEq; exact hNd) | (cases h) | split at h)
  | auto aa =>
    cases aa with
    | dropStaleReact idx =>
      dsimp only [execAutoAct] at h
      repeat (first | (injection h with hEq; subst hEq; exact hNd) | (cases h) | split at h)
    | execReactAgent idx act allocs =>
      dsimp only [execAutoAct] at h
      cases hGet : W.qReact[idx]? with
      | none => rw [hGet] at h; cases h
      | some env =>
        rw [hGet] at h; dsimp only at h
        split at h
        · cases h
        · cases hAuth : reactEnvAuthorized (fold W.F W.logs) W.tau env with
          | none => rw [hAuth] at h; cases h
          | some res =>
            rcases res with ⟨root, effR, chain⟩
            rw [hAuth] at h; dsimp only at h
            cases hAct : execAgentAction W (fold W.F W.logs) env.agentId env.agentDelId root effR chain act with
            | none => rw [hAct] at h; cases h
            | some resAct =>
              rcases resAct with ⟨l1, tgts, obs'⟩
              rw [hAct] at h; dsimp only at h
              cases hRe : buildReactEnvs (fold W.F (appendAuthEvent l1 (.recordDelUse chain))) tgts (env.fuel - 1) allocs with
              | none => rw [hRe] at h; cases h
              | some newReacts =>
                rw [hRe] at h; injection h with hEq; subst hEq
                exact execAgentAction_inLogs_nodup W (fold W.F W.logs) env.agentId env.agentDelId root effR chain act l1 tgts obs' hNd hAct
  | ext ea =>
    cases ea with
    | invokeTool sid revId capH freshIds allocs =>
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
                cases hExec : execProg W.F (fold W.F W.logs) W.tau (.hum pm.1) pm.1 capH W.E prog with
                | none => rw [hExec] at h; cases h
                | some effs =>
                  rw [hExec] at h; dsimp only at h
                  cases hApp : applyStagedEffects (fold W.F W.logs) (.hum pm.1) pm.1 { root := .human pm.1, chain := [] } W.logs freshIds effs with
                  | none => rw [hApp] at h; cases h
                  | some res =>
                    rcases res with ⟨l', tgts⟩
                    rw [hApp] at h; dsimp only at h
                    cases hRe : buildReactEnvs (fold W.F l') tgts (maxTargetBudget (fold W.F l') tgts) allocs with
                    | none => rw [hRe] at h; cases h
                    | some newReacts =>
                      rw [hRe] at h; injection h with hEq; subst hEq
                      exact applyStagedEffectsGo_inLogs_nodup _ _ _ _ effs W.logs freshIds [] [] l' tgts hNd hApp
    | createBundle sid ids vis initEdges promoGov quotaDef fuelBudget scopeRecOpt =>
      dsimp only [execExtAct] at h
      cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
      | none => rw [hSess] at h; cases h
      | some pm =>
        rw [hSess] at h; dsimp only at h
        cases scopeRecOpt <;>
          (dsimp only at h; split at h
           · cases h
           · injection h with hEq; subst hEq; exact assocKeys_assocSet_nodup _ _ _ hNd)
    | commitPromotion sid c sT propId bundle allocs =>
      dsimp only [execExtAct] at h
      repeat (first
        | (injection h with hEq; subst hEq;
           dsimp only [appendChanEvent];
           rw [bundleFold_reanchor_inLogs];
           exact assocKeys_assocSet_nodup _ _ _ hNd)
        | (cases h)
        | split at h)
    | recoverScope caller scp proof repair =>
      dsimp only [execExtAct] at h
      rcases repair with ⟨nc, ns, na, ne, nr⟩
      by_cases hRoot : scp = W.F.root.scp
      · cases nc <;> cases ns <;> cases na <;> cases ne <;> cases nr <;>
          (simp only [hRoot, ↓reduceIte] at h;
           repeat (first | (injection h with hEq; subst hEq; exact hNd) | (cases h) | split at h))
      · cases nc <;> cases ns <;> cases na <;> cases ne <;> cases nr <;>
          (simp only [hRoot, ↓reduceIte] at h;
           repeat (first | (injection h with hEq; subst hEq; exact hNd) | (cases h) | split at h))
    | replyAndTriage sid c askId boundary =>
      dsimp only [execExtAct] at h
      cases boundary <;>
        repeat (first
          | (injection h with hEq; subst hEq; exact assocKeys_assocSet_nodup _ _ _ hNd)
          | (cases h)
          | split at h)
    | _ =>
      dsimp only [execExtAct] at h
      repeat (first
        | (injection h with hEq; subst hEq;
           first | exact hNd | exact assocKeys_assocSet_nodup _ _ _ hNd)
        | (cases h)
        | split at h)

theorem reachable_genesis_inLogs_nodup {F : FloorConfig} {E0 : ExtWorld} {q f : Nat} {W : World}
    (hR : Reachable (genesis F E0 q f) W) :
    (assocKeys W.logs.inLogs).Nodup := by
  induction hR with
  | refl =>
    simp only [genesis, assocKeys, List.map_cons, List.map_nil]
    exact List.nodup_cons.mpr ⟨by simp, List.nodup_nil⟩
  | tail _ hStep ih =>
    exact step_preserves_inLogs_nodup ih hStep

/-! ### Algebraic Fold Preservation Helpers (Post-State `fold W'.F W'.logs`) -/

theorem fold_floor_fields (F : FloorConfig) (logs : Logs) :
    (fold F logs).floorQCap = F.Q_cap ∧ (fold F logs).floorBMax = F.B_max := by
  have hAuth : ∀ (evs : List AuthEvent) (m : MatState),
      (evs.foldl applyAuthEvent m).floorQCap = m.floorQCap ∧
      (evs.foldl applyAuthEvent m).floorBMax = m.floorBMax := by
    intro evs
    induction evs with
    | nil => intro _; exact ⟨rfl, rfl⟩
    | cons e rest ih =>
      intro m
      simp only [List.foldl_cons]
      have h1 : (applyAuthEvent m e).floorQCap = m.floorQCap ∧
                (applyAuthEvent m e).floorBMax = m.floorBMax := by
        cases e <;> simp [applyAuthEvent] <;> repeat (first | exact ⟨rfl, rfl⟩ | split)
      have h2 := ih (applyAuthEvent m e)
      exact ⟨h2.1.trans h1.1, h2.2.trans h1.2⟩
  have hWrite1 : ∀ (s : StreamId) (evs : List WriteEvent) (m : MatState),
      (evs.foldl (applyWriteEvent s) m).floorQCap = m.floorQCap ∧
      (evs.foldl (applyWriteEvent s) m).floorBMax = m.floorBMax := by
    intro s evs
    induction evs with
    | nil => intro _; exact ⟨rfl, rfl⟩
    | cons e rest ih =>
      intro m
      simp only [List.foldl_cons]
      have h1 : (applyWriteEvent s m e).floorQCap = m.floorQCap ∧
                (applyWriteEvent s m e).floorBMax = m.floorBMax := by
        cases hp : e.payload <;> simp [applyWriteEvent, hp] <;>
          repeat (first | exact ⟨rfl, rfl⟩ | exact ⟨trivial, trivial⟩ | split)
      have h2 := ih (applyWriteEvent s m e)
      exact ⟨h2.1.trans h1.1, h2.2.trans h1.2⟩
  have hWrite : ∀ (ws : List (StreamId × List WriteEvent)) (m : MatState),
      (ws.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m).floorQCap = m.floorQCap ∧
      (ws.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m).floorBMax = m.floorBMax := by
    intro ws
    induction ws with
    | nil => intro _; exact ⟨rfl, rfl⟩
    | cons se rest ih =>
      intro m
      simp only [List.foldl_cons]
      have h1 := hWrite1 se.1 se.2 m
      have h2 := ih (se.2.foldl (applyWriteEvent se.1) m)
      exact ⟨h2.1.trans h1.1, h2.2.trans h1.2⟩
  have hChan1 : ∀ (c : ChanId) (evs : List ChanEvent) (m : MatState),
      (evs.foldl (applyChanEvent c) m).floorQCap = m.floorQCap ∧
      (evs.foldl (applyChanEvent c) m).floorBMax = m.floorBMax := by
    intro c evs
    induction evs with
    | nil => intro _; exact ⟨rfl, rfl⟩
    | cons e rest ih =>
      intro m
      simp only [List.foldl_cons]
      have h1 : (applyChanEvent c m e).floorQCap = m.floorQCap ∧
                (applyChanEvent c m e).floorBMax = m.floorBMax := by
        cases e <;> simp [applyChanEvent] <;> repeat (first | exact ⟨rfl, rfl⟩ | split)
      have h2 := ih (applyChanEvent c m e)
      exact ⟨h2.1.trans h1.1, h2.2.trans h1.2⟩
  have hChan : ∀ (cs : List (ChanId × List ChanEvent)) (m : MatState),
      (cs.foldl (fun acc x => x.2.foldl (applyChanEvent x.1) acc) m).floorQCap = m.floorQCap ∧
      (cs.foldl (fun acc x => x.2.foldl (applyChanEvent x.1) acc) m).floorBMax = m.floorBMax := by
    intro cs
    induction cs with
    | nil => intro _; exact ⟨rfl, rfl⟩
    | cons ce rest ih =>
      intro m
      simp only [List.foldl_cons]
      have h1 := hChan1 ce.1 ce.2 m
      have h2 := ih (ce.2.foldl (applyChanEvent ce.1) m)
      exact ⟨h2.1.trans h1.1, h2.2.trans h1.2⟩
  unfold fold
  dsimp
  have ha := hAuth logs.authLog (initMatState F logs.writeLogs)
  have hw := hWrite logs.writeLogs (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs))
  have hc := hChan logs.inLogs (logs.writeLogs.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
                (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs)))
  exact ⟨hc.1.trans (hw.1.trans ha.1), hc.2.trans (hw.2.trans ha.2)⟩

private def SameExceptRaw (m1 m2 : MatState) : Prop :=
  { m1 with rawWriteLogs := m2.rawWriteLogs } = m2

private theorem applyAuthEvent_sameExceptRaw {m1 m2 : MatState} (h : SameExceptRaw m1 m2) (e : AuthEvent) :
    SameExceptRaw (applyAuthEvent m1 e) (applyAuthEvent m2 e) := by
  unfold SameExceptRaw at h ⊢
  cases m1; cases m2; simp only [MatState.mk.injEq] at h
  rcases h with ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, _, rfl, rfl, rfl, rfl, rfl, rfl, rfl,
    rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  cases e <;> simp [applyAuthEvent] <;> repeat (first | rfl | split)

private theorem applyWriteEvent_sameExceptRaw (s : StreamId) {m1 m2 : MatState}
    (h : SameExceptRaw m1 m2) (e : WriteEvent) :
    SameExceptRaw (applyWriteEvent s m1 e) (applyWriteEvent s m2 e) := by
  unfold SameExceptRaw at h ⊢
  cases m1; cases m2; simp only [MatState.mk.injEq] at h
  rcases h with ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, _, rfl, rfl, rfl, rfl, rfl, rfl, rfl,
    rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  cases hp : e.payload <;> simp only [applyWriteEvent, hp] <;> repeat (first | rfl | split)

private theorem applyChanEvent_sameExceptRaw (c : ChanId) {m1 m2 : MatState}
    (h : SameExceptRaw m1 m2) (e : ChanEvent) :
    SameExceptRaw (applyChanEvent c m1 e) (applyChanEvent c m2 e) := by
  unfold SameExceptRaw at h ⊢
  cases m1; cases m2; simp only [MatState.mk.injEq] at h
  rcases h with ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, _, rfl, rfl, rfl, rfl, rfl, rfl, rfl,
    rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  cases e with
  | replyAsk rep =>
    dsimp only [applyChanEvent]
    cases assocLookup _ (c, rep.askId) <;> rfl
  | _ =>
    simp only [applyChanEvent]
    repeat (first | rfl | split)

private theorem sameExceptRaw_validChainAux {m1 m2 : MatState} (h : SameExceptRaw m1 m2) :
    ∀ fuel τ caller delId, validChainAux fuel m1 τ caller delId = validChainAux fuel m2 τ caller delId := by
  unfold SameExceptRaw at h
  cases m1; cases m2; simp only [MatState.mk.injEq] at h
  rcases h with ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, _, rfl, rfl, rfl, rfl, rfl, rfl, rfl,
    rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  intro fuel
  induction fuel with
  | zero => intro _ _ _; rfl
  | succ n ih =>
    intro τ caller delId
    simp only [validChainAux, lookupDel, lookupDelUses, isEnrolled, intersectHumanRights,
      humanRights, canReadScopeHuman, canReadVis, ih]
    rfl

private theorem sameExceptRaw_canRead {m1 m2 : MatState} (h : SameExceptRaw m1 m2) :
    (∀ τ actor scp, canReadScopeActor m1 τ actor scp = canReadScopeActor m2 τ actor scp) ∧
    (∀ τ actor s sq, canReadFact m1 τ actor s sq = canReadFact m2 τ actor s sq) := by
  have hVc := sameExceptRaw_validChainAux h
  unfold SameExceptRaw at h
  cases m1; cases m2; simp only [MatState.mk.injEq] at h
  rcases h with ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, _, rfl, rfl, rfl, rfl, rfl, rfl, rfl,
    rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  refine ⟨?_, ?_⟩
  · intro τ actor scp
    cases actor with
    | hum p => rfl
    | agt ag delId =>
      unfold canReadScopeActor validChain
      dsimp only
      rw [hVc]
      rfl
  · intro τ actor s sq
    cases actor with
    | hum p => rfl
    | agt ag delId =>
      unfold canReadFact validChain
      dsimp only
      rw [hVc]
      rfl

private theorem fold_appendWrite_noop_sameExceptRaw (F : FloorConfig) (logs : Logs)
    (s : StreamId) (prov : Provenance) (pay : WritePayload)
    (hNoOp : ∀ m seq, applyWriteEvent s m { seq := seq, prov := prov, payload := pay } = m) :
    let logs' := (appendWriteEvent logs s prov pay).1
    { fold F logs with rawWriteLogs := logs'.writeLogs } = fold F logs' := by
  have hAuthFold : ∀ (evs : List AuthEvent) (m1 m2 : MatState),
      SameExceptRaw m1 m2 → SameExceptRaw (evs.foldl applyAuthEvent m1) (evs.foldl applyAuthEvent m2) := by
    intro evs; induction evs with
    | nil => intro _ _ h; exact h
    | cons e r ih => intro m1 m2 h; exact ih _ _ (applyAuthEvent_sameExceptRaw h e)
  have hWrite1 : ∀ (s' : StreamId) (evs : List WriteEvent) (m1 m2 : MatState),
      SameExceptRaw m1 m2 → SameExceptRaw (evs.foldl (applyWriteEvent s') m1) (evs.foldl (applyWriteEvent s') m2) := by
    intro s' evs; induction evs with
    | nil => intro _ _ h; exact h
    | cons e r ih => intro m1 m2 h; exact ih _ _ (applyWriteEvent_sameExceptRaw s' h e)
  have hWriteAll : ∀ (ws : List (StreamId × List WriteEvent)) (m1 m2 : MatState),
      SameExceptRaw m1 m2 →
      SameExceptRaw
        (ws.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m1)
        ((assocSet ws s ((assocLookup ws s).getD [] ++ [{ seq := ((assocLookup ws s).getD []).length, prov := prov, payload := pay }])).foldl
          (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m2) := by
    intro ws
    induction ws with
    | nil =>
      intro m1 m2 h
      simp only [assocLookup, Option.getD_none, List.nil_append, assocSet, List.foldl_nil, List.foldl_cons]
      rw [hNoOp]; exact h
    | cons se rest ih =>
      intro m1 m2 h
      rcases se with ⟨s', evs'⟩
      simp only [assocSet, assocLookup]
      by_cases hEq : s' = s
      · subst s'
        simp only [↓reduceIte, Option.getD_some, List.foldl_cons, List.foldl_append, List.foldl_nil]
        rw [hNoOp]
        have hMid := hWrite1 s evs' m1 m2 h
        -- fold rest on both
        have hRest : ∀ (r : List (StreamId × List WriteEvent)) (a b : MatState),
            SameExceptRaw a b →
            SameExceptRaw
              (r.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) a)
              (r.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) b) := by
          intro r; induction r with
          | nil => intro _ _ h0; exact h0
          | cons p ps ihr => intro a b h0; exact ihr _ _ (hWrite1 p.1 p.2 a b h0)
        exact hRest rest _ _ hMid
      · simp only [hEq, ↓reduceIte, List.foldl_cons]
        exact ih _ _ (hWrite1 s' evs' m1 m2 h)
  have hChan1 : ∀ (c : ChanId) (evs : List ChanEvent) (m1 m2 : MatState),
      SameExceptRaw m1 m2 → SameExceptRaw (evs.foldl (applyChanEvent c) m1) (evs.foldl (applyChanEvent c) m2) := by
    intro c evs; induction evs with
    | nil => intro _ _ h; exact h
    | cons e r ih => intro m1 m2 h; exact ih _ _ (applyChanEvent_sameExceptRaw c h e)
  have hChanAll : ∀ (cs : List (ChanId × List ChanEvent)) (m1 m2 : MatState),
      SameExceptRaw m1 m2 →
      SameExceptRaw
        (cs.foldl (fun acc x => x.2.foldl (applyChanEvent x.1) acc) m1)
        (cs.foldl (fun acc x => x.2.foldl (applyChanEvent x.1) acc) m2) := by
    intro cs; induction cs with
    | nil => intro _ _ h; exact h
    | cons ce r ih => intro m1 m2 h; exact ih _ _ (hChan1 ce.1 ce.2 m1 m2 h)
  have hRawEq : (fold F (appendWriteEvent logs s prov pay).1).rawWriteLogs =
      (appendWriteEvent logs s prov pay).1.writeLogs := by
    have hAuthR : ∀ (evs : List AuthEvent) (m : MatState),
        (evs.foldl applyAuthEvent m).rawWriteLogs = m.rawWriteLogs := by
      intro evs; induction evs with
      | nil => intro _; rfl
      | cons e r ih =>
        intro m; simp only [List.foldl_cons]
        have h1 : (applyAuthEvent m e).rawWriteLogs = m.rawWriteLogs := by
          cases e <;> simp [applyAuthEvent] <;> repeat (first | rfl | split)
        exact (ih _).trans h1
    have hW1R : ∀ (s' : StreamId) (evs : List WriteEvent) (m : MatState),
        (evs.foldl (applyWriteEvent s') m).rawWriteLogs = m.rawWriteLogs := by
      intro s' evs; induction evs with
      | nil => intro _; rfl
      | cons e r ih =>
        intro m; simp only [List.foldl_cons]
        have h1 : (applyWriteEvent s' m e).rawWriteLogs = m.rawWriteLogs := by
          cases hp : e.payload <;> simp only [applyWriteEvent, hp] <;> repeat (first | rfl | split)
        exact (ih _).trans h1
    have hWR : ∀ (ws : List (StreamId × List WriteEvent)) (m : MatState),
        (ws.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m).rawWriteLogs = m.rawWriteLogs := by
      intro ws; induction ws with
      | nil => intro _; rfl
      | cons se r ih => intro m; simp only [List.foldl_cons]; exact (ih _).trans (hW1R se.1 se.2 m)
    have hC1R : ∀ (c : ChanId) (evs : List ChanEvent) (m : MatState),
        (evs.foldl (applyChanEvent c) m).rawWriteLogs = m.rawWriteLogs := by
      intro c evs; induction evs with
      | nil => intro _; rfl
      | cons e r ih =>
        intro m; simp only [List.foldl_cons]
        have h1 : (applyChanEvent c m e).rawWriteLogs = m.rawWriteLogs := by
          cases e <;> simp [applyChanEvent] <;> repeat (first | rfl | split)
        exact (ih _).trans h1
    have hCR : ∀ (cs : List (ChanId × List ChanEvent)) (m : MatState),
        (cs.foldl (fun acc x => x.2.foldl (applyChanEvent x.1) acc) m).rawWriteLogs = m.rawWriteLogs := by
      intro cs; induction cs with
      | nil => intro _; rfl
      | cons ce r ih => intro m; simp only [List.foldl_cons]; exact (ih _).trans (hC1R ce.1 ce.2 m)
    unfold fold; dsimp
    exact (hCR _ _).trans ((hWR _ _).trans (hAuthR _ _))
  have hInit : SameExceptRaw (initMatState F logs.writeLogs)
      (initMatState F (appendWriteEvent logs s prov pay).1.writeLogs) := by
    rfl
  have hM1 := hAuthFold logs.authLog _ _ hInit
  have hM2 := hWriteAll logs.writeLogs _ _ hM1
  have hM3 := hChanAll logs.inLogs _ _ hM2
  unfold SameExceptRaw at hM3
  have hM3Raw : (logs.inLogs.foldl (fun acc x => x.2.foldl (applyChanEvent x.1) acc)
        ((assocSet logs.writeLogs s ((assocLookup logs.writeLogs s).getD [] ++
          [{ seq := ((assocLookup logs.writeLogs s).getD []).length, prov := prov, payload := pay }])).foldl
          (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
          (logs.authLog.foldl applyAuthEvent (initMatState F (appendWriteEvent logs s prov pay).1.writeLogs)))).rawWriteLogs =
      (appendWriteEvent logs s prov pay).1.writeLogs := hRawEq
  dsimp only [fold, appendWriteEvent] at hM3 hM3Raw ⊢
  generalize logs.inLogs.foldl (fun acc x => x.2.foldl (applyChanEvent x.1) acc)
      (logs.writeLogs.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
        (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs))) = mA at hM3 ⊢
  generalize logs.inLogs.foldl (fun acc x => x.2.foldl (applyChanEvent x.1) acc)
      ((assocSet logs.writeLogs s
          ((assocLookup logs.writeLogs s).getD [] ++
            [{ seq := ((assocLookup logs.writeLogs s).getD []).length, prov := prov, payload := pay }])).foldl
        (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
        (logs.authLog.foldl applyAuthEvent
          (initMatState F (assocSet logs.writeLogs s
            ((assocLookup logs.writeLogs s).getD [] ++
              [{ seq := ((assocLookup logs.writeLogs s).getD []).length, prov := prov, payload := pay }]))))) = mB at hM3 hM3Raw ⊢
  cases mA; cases mB
  simp only [MatState.mk.injEq] at hM3 hM3Raw ⊢
  rcases hM3 with ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, _, rfl, rfl, rfl, rfl, rfl, rfl, rfl,
    rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  simp [hM3Raw]

/-- Exact post-state `revAnchors` preservation across `updatePolicy` (for both human & agent paths). -/
theorem fold_appendWrite_updatePolicy_revAnchors (F : FloorConfig) (logs : Logs)
    (s : StreamId) (prov : Provenance) (upd : PolicyUpdate) (extraAuth : List AuthEvent) :
    let logs' := { (appendWriteEvent logs s prov (.updatePolicy upd)).1 with
                   authLog := logs.authLog ++ extraAuth }
    (∀ e ∈ extraAuth, (∀ m, (applyAuthEvent m e).streams = m.streams ∧
                            (applyAuthEvent m e).revs = m.revs ∧
                            (applyAuthEvent m e).revAnchors = m.revAnchors)) →
    (fold F logs').revAnchors = (fold F logs).revAnchors := by
  intro logs' hExtra
  let SameAnc (m1 m2 : MatState) : Prop :=
    m1.streams = m2.streams ∧ m1.revs = m2.revs ∧ m1.revAnchors = m2.revAnchors
  have hAuth1 : ∀ (e : AuthEvent) (m1 m2 : MatState), SameAnc m1 m2 →
      SameAnc (applyAuthEvent m1 e) (applyAuthEvent m2 e) := by
    intro e m1 m2 ⟨hS, hR, hA⟩
    cases e <;> simp [applyAuthEvent, SameAnc] <;>
      repeat (first | exact ⟨hS, hR, hA⟩ | split)
  have hAuthFold : ∀ (evs : List AuthEvent) (m1 m2 : MatState), SameAnc m1 m2 →
      SameAnc (evs.foldl applyAuthEvent m1) (evs.foldl applyAuthEvent m2) := by
    intro evs; induction evs with
    | nil => intro _ _ h; exact h
    | cons e r ih => intro m1 m2 h; exact ih _ _ (hAuth1 e m1 m2 h)
  have hExtraFold : ∀ (evs : List AuthEvent) (m : MatState),
      (∀ e ∈ evs, ∀ m0, (applyAuthEvent m0 e).streams = m0.streams ∧
                        (applyAuthEvent m0 e).revs = m0.revs ∧
                        (applyAuthEvent m0 e).revAnchors = m0.revAnchors) →
      SameAnc (evs.foldl applyAuthEvent m) m := by
    intro evs; induction evs with
    | nil => intro m _; exact ⟨rfl, rfl, rfl⟩
    | cons e r ih =>
      intro m he
      have h1 := he e List.mem_cons_self m
      have h2 := ih (applyAuthEvent m e) (fun x hx => he x (List.mem_cons_of_mem e hx))
      exact ⟨h2.1.trans h1.1, h2.2.1.trans h1.2.1, h2.2.2.trans h1.2.2⟩
  have hWriteEv : ∀ (s' : StreamId) (e : WriteEvent) (m1 m2 : MatState), SameAnc m1 m2 →
      SameAnc (applyWriteEvent s' m1 e) (applyWriteEvent s' m2 e) := by
    intro s' e m1 m2 ⟨hS, hR, hA⟩
    cases hp : e.payload <;> simp only [applyWriteEvent, hp, SameAnc]
    all_goals try exact ⟨hS, hR, hA⟩
    · exact ⟨by rw [hS], hR, hA⟩
    · exact ⟨by rw [hS], hR, hA⟩
    · rename_i r0 _ _ _ _
      cases hL : assocLookup m2.streams s' with
      | none => simp [hS, hL, hR, hA]
      | some sm =>
        cases hLr : assocLookup m2.revs r0 <;> simp [hS, hL, hR, hLr, hA]
    · rename_i r0 _ _
      cases hL : assocLookup m2.streams s' <;> simp [hS, hL, hR, hA]
    all_goals repeat (first | exact ⟨hS, hR, hA⟩ | split)
  have hUpdSame : ∀ (m : MatState) (seq : Nat),
      SameAnc (applyWriteEvent s m { seq := seq, prov := prov, payload := .updatePolicy upd }) m := by
    intro m seq
    simp only [applyWriteEvent, SameAnc]
    repeat (first | exact ⟨rfl, rfl, rfl⟩ | split)
  have hWrite1 : ∀ (s' : StreamId) (evs : List WriteEvent) (m1 m2 : MatState), SameAnc m1 m2 →
      SameAnc (evs.foldl (applyWriteEvent s') m1) (evs.foldl (applyWriteEvent s') m2) := by
    intro s' evs; induction evs with
    | nil => intro _ _ h; exact h
    | cons e r ih => intro m1 m2 h; exact ih _ _ (hWriteEv s' e m1 m2 h)
  have hWriteRest : ∀ (ws : List (StreamId × List WriteEvent)) (m1 m2 : MatState), SameAnc m1 m2 →
      SameAnc
        (ws.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m1)
        (ws.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m2) := by
    intro ws; induction ws with
    | nil => intro _ _ h; exact h
    | cons se r ih => intro m1 m2 h; exact ih _ _ (hWrite1 se.1 se.2 m1 m2 h)
  have hWriteAll : ∀ (ws : List (StreamId × List WriteEvent)) (m1 m2 : MatState), SameAnc m1 m2 →
      SameAnc
        ((assocSet ws s ((assocLookup ws s).getD [] ++ [{ seq := ((assocLookup ws s).getD []).length, prov := prov, payload := .updatePolicy upd }])).foldl
          (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m1)
        (ws.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m2) := by
    intro ws; induction ws with
    | nil =>
      intro m1 m2 h
      simp only [assocLookup, Option.getD_none, List.nil_append, assocSet, List.foldl_nil, List.foldl_cons]
      have hU := hUpdSame m1 0
      exact ⟨hU.1.trans h.1, hU.2.1.trans h.2.1, hU.2.2.trans h.2.2⟩
    | cons se rest ih =>
      intro m1 m2 h
      rcases se with ⟨s', evs'⟩
      simp only [assocSet, assocLookup]
      by_cases hEq : s' = s
      · subst s'
        simp only [↓reduceIte, Option.getD_some, List.foldl_cons, List.foldl_append, List.foldl_nil]
        have hMid := hWrite1 s evs' m1 m2 h
        have hU := hUpdSame (evs'.foldl (applyWriteEvent s) m1) evs'.length
        exact hWriteRest rest _ _ ⟨hU.1.trans hMid.1, hU.2.1.trans hMid.2.1, hU.2.2.trans hMid.2.2⟩
      · simp only [hEq, ↓reduceIte, List.foldl_cons]
        exact ih _ _ (hWrite1 s' evs' m1 m2 h)
  have hChan1 : ∀ (c : ChanId) (evs : List ChanEvent) (m : MatState),
      (evs.foldl (applyChanEvent c) m).revAnchors = m.revAnchors := by
    intro c evs; induction evs with
    | nil => intro _; rfl
    | cons e r ih =>
      intro m; simp only [List.foldl_cons]
      have h1 : (applyChanEvent c m e).revAnchors = m.revAnchors := by
        cases e <;> simp [applyChanEvent] <;> repeat (first | rfl | split)
      exact (ih _).trans h1
  have hChanAll : ∀ (cs : List (ChanId × List ChanEvent)) (m : MatState),
      (cs.foldl (fun acc x => x.2.foldl (applyChanEvent x.1) acc) m).revAnchors = m.revAnchors := by
    intro cs; induction cs with
    | nil => intro _; rfl
    | cons ce r ih => intro m; simp only [List.foldl_cons]; exact (ih _).trans (hChan1 ce.1 ce.2 m)
  dsimp only [fold, logs', appendWriteEvent]
  rw [hChanAll, hChanAll]
  have hInit : SameAnc (initMatState F logs'.writeLogs) (initMatState F logs.writeLogs) := ⟨rfl, rfl, rfl⟩
  have hM1a := hAuthFold logs.authLog _ _ hInit
  have hM1b := hExtraFold extraAuth (logs.authLog.foldl applyAuthEvent (initMatState F logs'.writeLogs)) hExtra
  have hM1 : SameAnc ((logs.authLog ++ extraAuth).foldl applyAuthEvent (initMatState F logs'.writeLogs))
      (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs)) := by
    rw [List.foldl_append]
    exact ⟨hM1b.1.trans hM1a.1, hM1b.2.1.trans hM1a.2.1, hM1b.2.2.trans hM1a.2.2⟩
  exact (hWriteAll logs.writeLogs _ _ hM1).2.2

/-- Exact post-state `delegations` preservation across `updatePolicy` (and `.recordDelUse` for agents). -/
theorem fold_appendWrite_updatePolicy_dels (F : FloorConfig) (logs : Logs)
    (s : StreamId) (prov : Provenance) (upd : PolicyUpdate) (extraAuth : List AuthEvent) :
    let logs' := { (appendWriteEvent logs s prov (.updatePolicy upd)).1 with
                   authLog := logs.authLog ++ extraAuth }
    (∀ e ∈ extraAuth, ∀ m, (applyAuthEvent m e).delegations = m.delegations) →
    (fold F logs').delegations = (fold F logs).delegations := by
  intro logs' hExtra
  have hAuthSame : ∀ (evs : List AuthEvent) (m1 m2 : MatState),
      m1.delegations = m2.delegations →
      (evs.foldl applyAuthEvent m1).delegations = (evs.foldl applyAuthEvent m2).delegations := by
    intro evs; induction evs with
    | nil => intro _ _ h; exact h
    | cons e r ih =>
      intro m1 m2 h; simp only [List.foldl_cons]
      apply ih
      cases e <;> simp [applyAuthEvent, h] <;> split <;> rfl
  have hExtraSame : ∀ (evs : List AuthEvent) (m : MatState),
      (∀ e ∈ evs, ∀ m0, (applyAuthEvent m0 e).delegations = m0.delegations) →
      (evs.foldl applyAuthEvent m).delegations = m.delegations := by
    intro evs; induction evs with
    | nil => intro _ _; rfl
    | cons e r ih =>
      intro m he; simp only [List.foldl_cons]
      exact (ih _ (fun x hx => he x (List.mem_cons_of_mem e hx))).trans (he e List.mem_cons_self m)
  have hWrite1 : ∀ (s' : StreamId) (evs : List WriteEvent) (m : MatState),
      (evs.foldl (applyWriteEvent s') m).delegations = m.delegations := by
    intro s' evs; induction evs with
    | nil => intro _; rfl
    | cons e r ih =>
      intro m; simp only [List.foldl_cons]
      have h1 : (applyWriteEvent s' m e).delegations = m.delegations := by
        cases hp : e.payload <;> simp only [applyWriteEvent, hp] <;> repeat (first | rfl | split)
      exact (ih _).trans h1
  have hWriteAll : ∀ (ws : List (StreamId × List WriteEvent)) (m : MatState),
      (ws.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m).delegations = m.delegations := by
    intro ws; induction ws with
    | nil => intro _; rfl
    | cons se r ih => intro m; simp only [List.foldl_cons]; exact (ih _).trans (hWrite1 se.1 se.2 m)
  have hChan1 : ∀ (c : ChanId) (evs : List ChanEvent) (m : MatState),
      (evs.foldl (applyChanEvent c) m).delegations = m.delegations := by
    intro c evs; induction evs with
    | nil => intro _; rfl
    | cons e r ih =>
      intro m; simp only [List.foldl_cons]
      have h1 : (applyChanEvent c m e).delegations = m.delegations := by
        cases e <;> simp [applyChanEvent] <;> repeat (first | rfl | split)
      exact (ih _).trans h1
  have hChanAll : ∀ (cs : List (ChanId × List ChanEvent)) (m : MatState),
      (cs.foldl (fun acc x => x.2.foldl (applyChanEvent x.1) acc) m).delegations = m.delegations := by
    intro cs; induction cs with
    | nil => intro _; rfl
    | cons ce r ih => intro m; simp only [List.foldl_cons]; exact (ih _).trans (hChan1 ce.1 ce.2 m)
  dsimp only [fold, logs', appendWriteEvent]
  rw [hChanAll, hChanAll, hWriteAll, hWriteAll, List.foldl_append]
  exact (hExtraSame extraAuth _ hExtra).trans (hAuthSame logs.authLog _ _ rfl)

/-- Exact post-state `committedProposals` membership after `appendChanEvent ... (.commitPromotion ...)`. -/
theorem fold_appendChan_commitPromotion_mem (F : FloorConfig) (logs : Logs)
    (c : ChanId) (propId : PropId) (bundle : List (Sym × RevId)) (prov : Provenance) :
    (c, propId) ∈ (fold F (appendChanEvent logs c (.commitPromotion propId bundle prov)).1).committedProposals := by
  have hMono1 : ∀ (c' : ChanId) (evs : List ChanEvent) (m : MatState) (x : ChanId × PropId),
      x ∈ m.committedProposals → x ∈ (evs.foldl (applyChanEvent c') m).committedProposals := by
    intro c' evs; induction evs with
    | nil => intro _ _ hx; exact hx
    | cons e r ih =>
      intro m x hx
      simp only [List.foldl_cons]
      apply ih
      cases e <;> simp only [applyChanEvent] <;>
        repeat (first | exact hx | exact mem_insertUnique_of_mem hx | split)
  have hMonoAll : ∀ (cs : List (ChanId × List ChanEvent)) (m : MatState) (x : ChanId × PropId),
      x ∈ m.committedProposals →
      x ∈ (cs.foldl (fun acc kv => kv.2.foldl (applyChanEvent kv.1) acc) m).committedProposals := by
    intro cs; induction cs with
    | nil => intro _ _ hx; exact hx
    | cons ce r ih => intro m x hx; exact ih _ _ (hMono1 ce.1 ce.2 m x hx)
  have hMain : ∀ (cs : List (ChanId × List ChanEvent)) (m : MatState),
      (c, propId) ∈ ((assocSet cs c ((assocLookup cs c).getD [] ++ [.commitPromotion propId bundle prov])).foldl
        (fun acc kv => kv.2.foldl (applyChanEvent kv.1) acc) m).committedProposals := by
    intro cs; induction cs with
    | nil =>
      intro m
      simp only [assocLookup, Option.getD_none, List.nil_append, assocSet, List.foldl_cons, List.foldl_nil, applyChanEvent]
      exact mem_insertUnique_self (c, propId) m.committedProposals
    | cons ce rest ih =>
      intro m
      rcases ce with ⟨c', evs'⟩
      simp only [assocSet, assocLookup]
      by_cases hEq : c' = c
      · subst c'
        simp only [↓reduceIte, Option.getD_some, List.foldl_cons, List.foldl_append, List.foldl_nil, applyChanEvent]
        exact hMonoAll rest _ (c, propId) (mem_insertUnique_self (c, propId) _)
      · simp only [hEq, ↓reduceIte, List.foldl_cons]
        exact ih _
  unfold fold appendChanEvent
  dsimp only
  exact hMain logs.inLogs _

/-- Exact post-state `asks` lookup after `appendChanEvent ... (.submitAsk newAsk)` when `inLogs` keys are `Nodup`. -/
theorem fold_appendChan_submitAsk_lookup (F : FloorConfig) (logs : Logs)
    (c : ChanId) (newAsk : AskRecord)
    (hNd : (assocKeys logs.inLogs).Nodup) :
    assocLookup (fold F (appendChanEvent logs c (.submitAsk newAsk)).1).asks (c, newAsk.askId) =
      some newAsk := by
  have hOther1 : ∀ (c' : ChanId) (evs : List ChanEvent) (m : MatState),
      c' ≠ c →
      assocLookup (evs.foldl (applyChanEvent c') m).asks (c, newAsk.askId) =
      assocLookup m.asks (c, newAsk.askId) := by
    intro c' evs; induction evs with
    | nil => intro _ _; rfl
    | cons e r ih =>
      intro m hne
      simp only [List.foldl_cons]
      rw [ih _ hne]
      have hKeyNe : ∀ a : AskId, (c', a) ≠ (c, newAsk.askId) := by
        intro a hEq; injection hEq with hC _; exact hne hC
      cases e with
      | submitAsk a => exact assocLookup_set_other _ _ _ _ (hKeyNe a.askId)
      | clarifyAsk a _ _ _ =>
        dsimp only [applyChanEvent]
        cases assocLookup m.asks (c', a) with
        | none => rfl
        | some _ => exact assocLookup_set_other _ _ _ _ (hKeyNe a)
      | replyAsk rep =>
        dsimp only [applyChanEvent]
        cases assocLookup m.asks (c', rep.askId) with
        | none => rfl
        | some _ => exact assocLookup_set_other _ _ _ _ (hKeyNe rep.askId)
      | proposePromotion _ => rfl
      | approvePromotion _ _ _ _ => rfl
      | recordCheckPass _ _ _ _ => rfl
      | commitPromotion _ _ _ => rfl
  have hOtherAll : ∀ (cs : List (ChanId × List ChanEvent)) (m : MatState),
      c ∉ assocKeys cs →
      assocLookup (cs.foldl (fun acc kv => kv.2.foldl (applyChanEvent kv.1) acc) m).asks (c, newAsk.askId) =
      assocLookup m.asks (c, newAsk.askId) := by
    intro cs; induction cs with
    | nil => intro _ _; rfl
    | cons ce r ih =>
      intro m hNot
      simp only [assocKeys, List.map_cons, List.mem_cons, not_or] at hNot
      simp only [List.foldl_cons]
      rw [ih _ hNot.2]
      exact hOther1 ce.1 ce.2 m (Ne.symm hNot.1)
  have hMain : ∀ (cs : List (ChanId × List ChanEvent)) (m : MatState),
      (assocKeys cs).Nodup →
      assocLookup ((assocSet cs c ((assocLookup cs c).getD [] ++ [.submitAsk newAsk])).foldl
        (fun acc kv => kv.2.foldl (applyChanEvent kv.1) acc) m).asks (c, newAsk.askId) = some newAsk := by
    intro cs; induction cs with
    | nil =>
      intro m _
      simp only [assocLookup, Option.getD_none, List.nil_append, assocSet, List.foldl_cons, List.foldl_nil, applyChanEvent]
      exact assocLookup_set_same _ _ _
    | cons ce rest ih =>
      intro m hN
      rcases ce with ⟨c', evs'⟩
      have hN' : (c' :: assocKeys rest).Nodup := hN
      have ⟨hcNot, hRestNd⟩ := List.nodup_cons.mp hN'
      simp only [assocSet, assocLookup]
      by_cases hEq : c' = c
      · subst c'
        simp only [↓reduceIte, Option.getD_some, List.foldl_cons, List.foldl_append, List.foldl_nil, applyChanEvent]
        rw [hOtherAll rest _ hcNot]
        exact assocLookup_set_same _ _ _
      · simp only [hEq, ↓reduceIte, List.foldl_cons]
        exact ih _ hRestNd
  unfold fold appendChanEvent
  dsimp only
  exact hMain logs.inLogs _ hNd

/-- Unconditional cross-sender quota isolation: submitting/forwarding a fresh ask with
    `newAsk.prov.root = .human sender` NEVER changes `openAskCount` for any other principal `q ≠ sender`. -/
theorem fold_appendChan_submitAsk_openAskCount_other (F : FloorConfig) (logs : Logs)
    (cDst : ChanId) (newAsk : AskRecord) (sender : HumanId) (extraAuth : List AuthEvent)
    (hFresh : assocLookup (fold F logs).asks (cDst, newAsk.askId) = none)
    (hProv : newAsk.prov.root = .human sender)
    (_hExtra : ∀ e ∈ extraAuth, ∀ m, (applyAuthEvent m e).asks = m.asks) :
    let logs' := { (appendChanEvent logs cDst (.submitAsk newAsk)).1 with
                   authLog := logs.authLog ++ extraAuth }
    ∀ c' q, q ≠ sender →
      openAskCount (fold F logs') c' q = openAskCount (fold F logs) c' q := by
  intro logs' c' q hNe
  let k0 : ChanId × AskId := (cDst, newAsk.askId)
  -- First, show no event in logs.inLogs ever has `.submitAsk a` with `(c, a.askId) = k0`.
  have hAskStaySome1 : ∀ (c : ChanId) (evs : List ChanEvent) (m : MatState),
      (assocLookup m.asks k0).isSome = true →
      (assocLookup (evs.foldl (applyChanEvent c) m).asks k0).isSome = true := by
    intro c evs; induction evs with
    | nil => intro _ h; exact h
    | cons e r ih =>
      intro m h
      simp only [List.foldl_cons]
      apply ih
      cases e with
      | submitAsk a =>
        dsimp only [applyChanEvent]
        by_cases hk : (c, a.askId) = k0
        · rw [hk, assocLookup_set_same]; rfl
        · rw [assocLookup_set_other _ _ _ _ hk]; exact h
      | clarifyAsk a _ _ _ =>
        dsimp only [applyChanEvent]
        cases hL : assocLookup m.asks (c, a) with
        | none => exact h
        | some _ =>
          by_cases hk : (c, a) = k0
          · rw [hk, assocLookup_set_same]; rfl
          · rw [assocLookup_set_other _ _ _ _ hk]; exact h
      | replyAsk rep =>
        dsimp only [applyChanEvent]
        cases hL : assocLookup m.asks (c, rep.askId) with
        | none => exact h
        | some _ =>
          by_cases hk : (c, rep.askId) = k0
          · rw [hk, assocLookup_set_same]; rfl
          · rw [assocLookup_set_other _ _ _ _ hk]; exact h
      | _ => exact h
  have hAskStaySomeAll : ∀ (cs : List (ChanId × List ChanEvent)) (m : MatState),
      (assocLookup m.asks k0).isSome = true →
      (assocLookup (cs.foldl (fun acc kv => kv.2.foldl (applyChanEvent kv.1) acc) m).asks k0).isSome = true := by
    intro cs; induction cs with
    | nil => intro _ h; exact h
    | cons ce r ih => intro m h; exact ih _ (hAskStaySome1 ce.1 ce.2 m h)
  have hNoSubmit1 : ∀ (c : ChanId) (evs : List ChanEvent) (m : MatState),
      assocLookup (evs.foldl (applyChanEvent c) m).asks k0 = none →
      assocLookup m.asks k0 = none ∧
      ∀ e ∈ evs, match e with | .submitAsk a => (c, a.askId) ≠ k0 | _ => True := by
    intro c evs; induction evs with
    | nil => intro m h; exact ⟨h, by intro _ hm; cases hm⟩
    | cons e r ih =>
      intro m h
      simp only [List.foldl_cons] at h
      have ⟨hMid, hRest⟩ := ih (applyChanEvent c m e) h
      have hM : assocLookup m.asks k0 = none := by
        cases hL : assocLookup m.asks k0 with
        | none => rfl
        | some _ =>
          have hS : (assocLookup (applyChanEvent c m e).asks k0).isSome = true :=
            hAskStaySome1 c [e] m (by simp [hL])
          rw [hMid] at hS; cases hS
      refine ⟨hM, ?_⟩
      intro ev hm
      simp only [List.mem_cons] at hm
      cases hm with
      | inr hr => exact hRest ev hr
      | inl hEq =>
        subst hEq
        cases ev with
        | submitAsk a =>
          intro hK
          have hS : assocLookup (applyChanEvent c m (.submitAsk a)).asks k0 = some a := by
            dsimp only [applyChanEvent]; rw [hK]; exact assocLookup_set_same _ _ _
          rw [hS] at hMid; cases hMid
        | _ => trivial
  have hNoSubmitAll : ∀ (cs : List (ChanId × List ChanEvent)) (m : MatState),
      assocLookup (cs.foldl (fun acc kv => kv.2.foldl (applyChanEvent kv.1) acc) m).asks k0 = none →
      ∀ c evs, (c, evs) ∈ cs → ∀ e ∈ evs, match e with | .submitAsk a => (c, a.askId) ≠ k0 | _ => True := by
    intro cs; induction cs with
    | nil => intro _ _ _ _ hm; cases hm
    | cons ce r ih =>
      intro m h c evs hm
      rcases ce with ⟨c0, evs0⟩
      simp only [List.foldl_cons] at h
      have hMidNone : assocLookup (evs0.foldl (applyChanEvent c0) m).asks k0 = none := by
        cases hL : assocLookup (evs0.foldl (applyChanEvent c0) m).asks k0 with
        | none => rfl
        | some _ =>
          have hS := hAskStaySomeAll r _ (by rw [hL]; rfl)
          rw [h] at hS; cases hS
      simp only [List.mem_cons] at hm
      cases hm with
      | inl hEq =>
        injection hEq with hC hE; subst hC; subst hE
        exact (hNoSubmit1 c evs m hMidNone).2
      | inr hr => exact ih _ h c evs hr
  -- Invariant between m2.asks (new) and m1.asks (old):
  -- filtering out k0 from m2.asks yields m1.asks, and every entry at k0 in m2.asks has prov.root = .human sender!
  let Inv (a1 a2 : List ((ChanId × AskId) × AskRecord)) : Prop :=
    a2.filter (fun kv => decide (kv.1 ≠ k0)) = a1 ∧
    assocLookup a1 k0 = none ∧
    ∀ v, (k0, v) ∈ a2 → v.prov.root = .human sender
  have hStepEv : ∀ (c : ChanId) (e : ChanEvent) (m1 m2 : MatState),
      Inv m1.asks m2.asks →
      (match e with | .submitAsk a => (c, a.askId) ≠ k0 | _ => True) →
      Inv (applyChanEvent c m1 e).asks (applyChanEvent c m2 e).asks := by
    intro c e m1 m2 ⟨hFilt, hNone, hProv2⟩ hNeSub
    have hLookOther : ∀ k, k ≠ k0 → assocLookup m2.asks k = assocLookup m1.asks k := by
      intro k hk
      have hF : ∀ (xs : List ((ChanId × AskId) × AskRecord)),
          assocLookup (xs.filter (fun kv => decide (kv.1 ≠ k0))) k = assocLookup xs k := by
        intro xs; induction xs with
        | nil => rfl
        | cons kv r ih =>
          rcases kv with ⟨k', v'⟩
          by_cases h1 : k' = k0
          · subst h1
            simp only [List.filter_cons, ne_eq, not_true_eq_false, decide_false, Bool.false_eq_true,
              ↓reduceIte, assocLookup, Ne.symm hk]
            exact ih
          · simp only [List.filter_cons, h1, ne_eq, not_false_eq_true, decide_true, ↓reduceIte, assocLookup]
            by_cases h2 : k' = k
            · subst h2; simp
            · simp only [h2, ↓reduceIte]; exact ih
      rw [← hFilt, hF]
    have hLookMem : ∀ (xs : List ((ChanId × AskId) × AskRecord)) (k : ChanId × AskId) (v : AskRecord),
        assocLookup xs k = some v → (k, v) ∈ xs := by
      intro xs k v hL; induction xs with
      | nil => simp [assocLookup] at hL
      | cons kv r ih =>
        rcases kv with ⟨k', v'⟩
        simp only [assocLookup] at hL
        by_cases h1 : k' = k
        · subst h1; simp only [↓reduceIte, Option.some.injEq] at hL; subst hL; exact List.mem_cons_self
        · simp only [h1, ↓reduceIte] at hL; exact List.mem_cons_of_mem _ (ih hL)
    cases e with
    | submitAsk a =>
      dsimp only [applyChanEvent]
      refine ⟨?_, ?_, ?_⟩
      · rw [filter_ne_assocSet_other m2.asks k0 (c, a.askId) a hNeSub, hFilt]
      · rw [assocLookup_set_other _ _ _ _ hNeSub]; exact hNone
      · intro v hv
        cases mem_assocSet_same_key m2.asks k0 (c, a.askId) a v hv with
        | inl h1 => exfalso; exact hNeSub h1.1.symm
        | inr h2 => exact hProv2 v h2
    | clarifyAsk a newReq extra prov =>
      dsimp only [applyChanEvent]
      by_cases hk : (c, a) = k0
      · rw [hk, hNone]
        cases hL2 : assocLookup m2.asks k0 with
        | none => exact ⟨hFilt, hNone, hProv2⟩
        | some ask2 =>
          refine ⟨?_, hNone, ?_⟩
          · rw [filter_ne_assocSet_same]; exact hFilt
          · intro v hv
            cases mem_assocSet_same_key m2.asks k0 k0 _ v hv with
            | inl h1 =>
              rcases h1 with ⟨_, rfl⟩
              exact hProv2 ask2 (hLookMem m2.asks k0 ask2 hL2)
            | inr h2 => exact hProv2 v h2
      · rw [hLookOther (c, a) hk]
        cases hL1 : assocLookup m1.asks (c, a) with
        | none => exact ⟨hFilt, hNone, hProv2⟩
        | some ask1 =>
          refine ⟨?_, ?_, ?_⟩
          · rw [filter_ne_assocSet_other m2.asks k0 (c, a) _ hk, hFilt]
          · rw [assocLookup_set_other _ _ _ _ hk]; exact hNone
          · intro v hv
            cases mem_assocSet_same_key m2.asks k0 (c, a) _ v hv with
            | inl h1 => exfalso; exact hk h1.1.symm
            | inr h2 => exact hProv2 v h2
    | replyAsk rep =>
      dsimp only [applyChanEvent]
      by_cases hk : (c, rep.askId) = k0
      · rw [hk, hNone]
        cases hL2 : assocLookup m2.asks k0 with
        | none => exact ⟨hFilt, hNone, hProv2⟩
        | some ask2 =>
          refine ⟨?_, hNone, ?_⟩
          · rw [filter_ne_assocSet_same]; exact hFilt
          · intro v hv
            cases mem_assocSet_same_key m2.asks k0 k0 _ v hv with
            | inl h1 =>
              rcases h1 with ⟨_, rfl⟩
              exact hProv2 ask2 (hLookMem m2.asks k0 ask2 hL2)
            | inr h2 => exact hProv2 v h2
      · rw [hLookOther (c, rep.askId) hk]
        cases hL1 : assocLookup m1.asks (c, rep.askId) with
        | none => exact ⟨hFilt, hNone, hProv2⟩
        | some ask1 =>
          refine ⟨?_, ?_, ?_⟩
          · rw [filter_ne_assocSet_other m2.asks k0 (c, rep.askId) _ hk, hFilt]
          · rw [assocLookup_set_other _ _ _ _ hk]; exact hNone
          · intro v hv
            cases mem_assocSet_same_key m2.asks k0 (c, rep.askId) _ v hv with
            | inl h1 => exfalso; exact hk h1.1.symm
            | inr h2 => exact hProv2 v h2
    | _ => exact ⟨hFilt, hNone, hProv2⟩
  have hStepEvs : ∀ (c : ChanId) (evs : List ChanEvent) (m1 m2 : MatState),
      Inv m1.asks m2.asks →
      (∀ e ∈ evs, match e with | .submitAsk a => (c, a.askId) ≠ k0 | _ => True) →
      Inv (evs.foldl (applyChanEvent c) m1).asks (evs.foldl (applyChanEvent c) m2).asks := by
    intro c evs; induction evs with
    | nil => intro _ _ h _; exact h
    | cons e r ih =>
      intro m1 m2 h hAll
      simp only [List.foldl_cons]
      exact ih _ _ (hStepEv c e m1 m2 h (hAll e List.mem_cons_self))
        (fun x hx => hAll x (List.mem_cons_of_mem e hx))
  have hStepAll : ∀ (cs : List (ChanId × List ChanEvent)) (m1 m2 : MatState),
      Inv m1.asks m2.asks →
      (∀ c evs, (c, evs) ∈ cs → ∀ e ∈ evs, match e with | .submitAsk a => (c, a.askId) ≠ k0 | _ => True) →
      Inv (cs.foldl (fun acc kv => kv.2.foldl (applyChanEvent kv.1) acc) m1).asks
          (cs.foldl (fun acc kv => kv.2.foldl (applyChanEvent kv.1) acc) m2).asks := by
    intro cs; induction cs with
    | nil => intro _ _ h _; exact h
    | cons ce r ih =>
      intro m1 m2 h hAll
      simp only [List.foldl_cons]
      exact ih _ _
        (hStepEvs ce.1 ce.2 m1 m2 h (hAll ce.1 ce.2 List.mem_cons_self))
        (fun c evs hm => hAll c evs (List.mem_cons_of_mem ce hm))
  have hInsertK0 : ∀ (m1 m2 : MatState), Inv m1.asks m2.asks →
      Inv m1.asks (applyChanEvent cDst m2 (.submitAsk newAsk)).asks := by
    intro m1 m2 ⟨hFilt, hNone, hProv2⟩
    dsimp only [applyChanEvent]
    refine ⟨?_, hNone, ?_⟩
    · rw [filter_ne_assocSet_same]; exact hFilt
    · intro v hv
      cases mem_assocSet_same_key m2.asks k0 k0 newAsk v hv with
      | inl h1 => rcases h1 with ⟨_, rfl⟩; exact hProv
      | inr h2 => exact hProv2 v h2
  have hFoldMain : ∀ (cs : List (ChanId × List ChanEvent)) (m1 m2 : MatState),
      Inv m1.asks m2.asks →
      (∀ c evs, (c, evs) ∈ cs → ∀ e ∈ evs, match e with | .submitAsk a => (c, a.askId) ≠ k0 | _ => True) →
      Inv (cs.foldl (fun acc kv => kv.2.foldl (applyChanEvent kv.1) acc) m1).asks
          ((assocSet cs cDst ((assocLookup cs cDst).getD [] ++ [.submitAsk newAsk])).foldl
            (fun acc kv => kv.2.foldl (applyChanEvent kv.1) acc) m2).asks := by
    intro cs; induction cs with
    | nil =>
      intro m1 m2 h _
      simp only [assocLookup, Option.getD_none, List.nil_append, assocSet, List.foldl_nil, List.foldl_cons]
      exact hInsertK0 m1 m2 h
    | cons ce r ih =>
      intro m1 m2 h hAll
      rcases ce with ⟨c, evs⟩
      simp only [assocSet, assocLookup]
      by_cases hEq : c = cDst
      · subst c
        simp only [↓reduceIte, Option.getD_some, List.foldl_cons, List.foldl_append, List.foldl_nil]
        have hMid := hStepEvs cDst evs m1 m2 h (hAll cDst evs List.mem_cons_self)
        have hMid2 := hInsertK0 _ _ hMid
        exact hStepAll r _ _ hMid2 (fun c2 e2 hm => hAll c2 e2 (List.mem_cons_of_mem _ hm))
      · simp only [hEq, ↓reduceIte, List.foldl_cons]
        exact ih _ _
          (hStepEvs c evs m1 m2 h (hAll c evs List.mem_cons_self))
          (fun c2 e2 hm => hAll c2 e2 (List.mem_cons_of_mem _ hm))
  -- Pre-inLogs `asks` is [] in both!
  have hPreAsks : ∀ (al : List AuthEvent) (wl : List (StreamId × List WriteEvent)),
      (wl.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
        (al.foldl applyAuthEvent (initMatState F wl))).asks = [] := by
    intro al wl
    have hA : ∀ (evs : List AuthEvent) (m : MatState), (evs.foldl applyAuthEvent m).asks = m.asks := by
      intro evs; induction evs with
      | nil => intro _; rfl
      | cons e r ih =>
        intro m; simp only [List.foldl_cons]
        have h1 : (applyAuthEvent m e).asks = m.asks := by
          cases e <;> simp [applyAuthEvent] <;> repeat (first | rfl | split)
        exact (ih _).trans h1
    have hW1 : ∀ (s : StreamId) (evs : List WriteEvent) (m : MatState),
        (evs.foldl (applyWriteEvent s) m).asks = m.asks := by
      intro s evs; induction evs with
      | nil => intro _; rfl
      | cons e r ih =>
        intro m; simp only [List.foldl_cons]
        have h1 : (applyWriteEvent s m e).asks = m.asks := by
          cases hp : e.payload <;> simp only [applyWriteEvent, hp] <;> repeat (first | rfl | split)
        exact (ih _).trans h1
    have hW : ∀ (ws : List (StreamId × List WriteEvent)) (m : MatState),
        (ws.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m).asks = m.asks := by
      intro ws; induction ws with
      | nil => intro _; rfl
      | cons se r ih => intro m; simp only [List.foldl_cons]; exact (ih _).trans (hW1 se.1 se.2 m)
    rw [hW, hA]; rfl
  have hNoSub := hNoSubmitAll logs.inLogs _ hFresh
  have hInitInv : Inv
      (logs.writeLogs.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
        (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs))).asks
      (logs.writeLogs.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
        ((logs.authLog ++ extraAuth).foldl applyAuthEvent (initMatState F logs.writeLogs))).asks := by
    rw [hPreAsks, hPreAsks]
    exact ⟨rfl, rfl, by intro _ h; cases h⟩
  have hRes := hFoldMain logs.inLogs _ _ hInitInv hNoSub
  -- Now compare openAskCount for q ≠ sender!
  have hFiltAux : ∀ (a2 : List ((ChanId × AskId) × AskRecord)),
      (∀ v, (k0, v) ∈ a2 → v.prov.root = .human sender) →
      a2.filter (fun ((c0, _), ask) => decide (c0 = c') && decide (ask.prov.root = .human q) && decide (ask.status = .openAsk)) =
      (a2.filter (fun kv => decide (kv.1 ≠ k0))).filter
        (fun ((c0, _), ask) => decide (c0 = c') && decide (ask.prov.root = .human q) && decide (ask.status = .openAsk)) := by
    intro a2
    induction a2 with
    | nil => intro _; rfl
    | cons kv rest ih =>
      intro hP
      rcases kv with ⟨k, ask⟩
      have ih' := ih (fun v hv => hP v (List.mem_cons_of_mem _ hv))
      by_cases hk : k = k0
      · subst hk
        have hPr := hP ask List.mem_cons_self
        have hPrNe : ask.prov.root ≠ .human q := by rw [hPr]; intro hEq; injection hEq with hHq; exact hNe hHq.symm
        simp only [List.filter_cons, hPrNe, decide_false, Bool.and_false, Bool.false_and,
          Bool.false_eq_true, ↓reduceIte, ne_eq, not_true_eq_false]
        exact ih'
      · simp only [List.filter_cons, hk, ne_eq, not_false_eq_true, decide_true, ↓reduceIte]
        cases decide (k.1 = c') && decide (ask.prov.root = .human q) && decide (ask.status = .openAsk) with
        | true => simp only [↓reduceIte]; exact congrArg (List.cons (k, ask)) ih'
        | false => simp only [Bool.false_eq_true, ↓reduceIte]; exact ih'
  dsimp only [openAskCount, fold, logs', appendChanEvent]
  have hLen := congrArg List.length (hFiltAux _ hRes.2.2)
  rw [hRes.1] at hLen
  exact hLen

/-! ## O6 · Inbound Channel Isolation, Anti-Spoof, Admission, & Per-Sender Quota -/

/- @tracks M9 -> [C1, P2, P17, P20, P23, P28, P29, P30, P31] -/

theorem effectiveQuota_le_Q_cap (F : FloorConfig) (logs : Logs) (scp : ScopeId) (p : HumanId) :
    effectiveQuota (fold F logs) scp p ≤ F.Q_cap := by
  unfold effectiveQuota
  cases assocLookup (fold F logs).scopes scp with
  | none => exact Nat.zero_le _
  | some sc =>
    exact Nat.le_trans (Nat.min_le_right _ _) (Nat.le_of_eq (fold_floor_fields F logs).1)

theorem Safe_InboundChannelIsolation_AntiSpoof_And_Quota :
    -- 1. Human SubmitAsk: writeLogs isolation, M_pay, per-sender quota ≤ Q_cap, & cross-sender non-starvation
    (∀ W W' sid c askId vis req payload allocs,
      step W (.ext (.submitAsk sid c askId vis req payload allocs)) W' →
      W'.logs.writeLogs = W.logs.writeLogs ∧
      payloadBytes payload ≤ W.F.M_pay ∧
      ∃ p cm, activeHumanSession (fold W.F W.logs) W.tau sid = some p ∧
        assocLookup (fold W.F W.logs).chans c = some cm ∧
        openAskCount (fold W.F W.logs) c p.1 < effectiveQuota (fold W.F W.logs) cm.targetScope p.1 ∧
        effectiveQuota (fold W.F W.logs) cm.targetScope p.1 ≤ W.F.Q_cap ∧
        (∀ c' q, q ≠ p.1 → openAskCount (fold W'.F W'.logs) c' q = openAskCount (fold W.F W.logs) c' q)) ∧
    -- 2. Human ForwardAsk: writeLogs isolation, cSrc≠cDst, openAsk, req lock, visLeq, forwarder auth/quota, & cross-sender non-starvation
    (∀ W W' sid cSrc srcId cDst dstId vis aReq allocs,
      step W (.ext (.forwardAsk sid cSrc srcId cDst dstId vis aReq allocs)) W' →
      W'.logs.writeLogs = W.logs.writeLogs ∧
      cSrc ≠ cDst ∧
      ∃ p srcCm orig dstCm,
        let m := fold W.F W.logs
        activeHumanSession m W.tau sid = some p ∧
        assocLookup m.chans cSrc = some srcCm ∧
        assocLookup m.asks (cSrc, srcId) = some orig ∧
        assocLookup m.chans cDst = some dstCm ∧
        orig.status = .openAsk ∧
        aReq = orig.req ∧
        visLeq vis orig.vis = true ∧
        canReadAsk m W.tau (.hum p.1) cSrc orig = true ∧
        ((isSteward m srcCm.targetScope p.1 = true ∧ passesAdminLogin m srcCm.targetScope p.2 = true) ∨
          p.1 = orig.requester) ∧
        payloadBytes orig.payload ≤ W.F.M_pay ∧
        openAskCount m cDst p.1 < effectiveQuota m dstCm.targetScope p.1 ∧
        (∀ c' q, q ≠ p.1 → openAskCount (fold W'.F W'.logs) c' q = openAskCount m c' q)) ∧
    -- 3. Human ClarifyAsk: writeLogs isolation, requester-only, & cumulative payload ≤ M_pay
    (∀ W W' sid c askId newReq extra allocs,
      step W (.ext (.clarifyAsk sid c askId newReq extra allocs)) W' →
      W'.logs.writeLogs = W.logs.writeLogs ∧
      ∃ p ask, activeHumanSession (fold W.F W.logs) W.tau sid = some p ∧
        assocLookup (fold W.F W.logs).asks (c, askId) = some ask ∧
        ask.status = .openAsk ∧ p.1 = ask.requester ∧
        payloadBytes (.pair ask.payload extra) ≤ W.F.M_pay) ∧
    -- 4. Human ReadAsk confidentiality
    (∀ W W' sid c askId,
      step W (.ext (.readAsk sid c askId)) W' →
      ∃ p ask, activeHumanSession (fold W.F W.logs) W.tau sid = some p ∧
        assocLookup (fold W.F W.logs).asks (c, askId) = some ask ∧
        canReadAsk (fold W.F W.logs) W.tau (.hum p.1) c ask = true) ∧
    -- 5. Human ReplyAndTriage: openAsk, steward, & adminLoginMethods
    (∀ W W' sid c askId b,
      step W (.ext (.replyAndTriage sid c askId b)) W' →
      ∃ p cm ask, activeHumanSession (fold W.F W.logs) W.tau sid = some p ∧
        assocLookup (fold W.F W.logs).chans c = some cm ∧
        assocLookup (fold W.F W.logs).asks (c, askId) = some ask ∧
        ask.status = .openAsk ∧
        isSteward (fold W.F W.logs) cm.targetScope p.1 = true ∧
        passesAdminLogin (fold W.F W.logs) cm.targetScope p.2 = true) ∧
    -- 6. AgentAction inbound paths (submitAsk, forwardAsk, clarifyAsk, replyAndTriage)
    ((∀ W W' idx env c askId vis req payload allocs,
        W.qReact[idx]? = some env →
        step W (.auto (.execReactAgent idx (.submitAsk c askId vis req payload) allocs)) W' →
        W'.logs.writeLogs = W.logs.writeLogs ∧
        payloadBytes payload ≤ W.F.M_pay ∧
        ∃ root effR chain cm,
          let m := fold W.F W.logs
          validChain m W.tau env.agentId env.agentDelId = some (root, effR, chain) ∧
          assocLookup m.chans c = some cm ∧
          openAskCount m c root < effectiveQuota m cm.targetScope root ∧
          (∀ c' q, q ≠ root → openAskCount (fold W'.F W'.logs) c' q = openAskCount m c' q)) ∧
     (∀ W W' idx env cSrc srcId cDst dstId vis aReq allocs,
        W.qReact[idx]? = some env →
        step W (.auto (.execReactAgent idx (.forwardAsk cSrc srcId cDst dstId vis aReq) allocs)) W' →
        W'.logs.writeLogs = W.logs.writeLogs ∧
        cSrc ≠ cDst ∧
        ∃ root effR chain orig dstCm,
          let m := fold W.F W.logs
          validChain m W.tau env.agentId env.agentDelId = some (root, effR, chain) ∧
          assocLookup m.asks (cSrc, srcId) = some orig ∧
          assocLookup m.chans cDst = some dstCm ∧
          orig.status = .openAsk ∧ aReq = orig.req ∧ visLeq vis orig.vis = true ∧
          canReadAsk m W.tau (.agt env.agentId env.agentDelId) cSrc orig = true ∧
          openAskCount m cDst root < effectiveQuota m dstCm.targetScope root ∧
          (∀ c' q, q ≠ root → openAskCount (fold W'.F W'.logs) c' q = openAskCount m c' q)) ∧
     (∀ W W' idx env c askId newReq extra allocs,
        W.qReact[idx]? = some env →
        step W (.auto (.execReactAgent idx (.clarifyAsk c askId newReq extra) allocs)) W' →
        W'.logs.writeLogs = W.logs.writeLogs ∧
        ∃ root effR chain ask,
          let m := fold W.F W.logs
          validChain m W.tau env.agentId env.agentDelId = some (root, effR, chain) ∧
          assocLookup m.asks (c, askId) = some ask ∧
          ask.status = .openAsk ∧ root = ask.requester ∧
          payloadBytes (.pair ask.payload extra) ≤ W.F.M_pay)) ∧
    -- 7. InvokeTool / execOp submitAsk enforces handle visLeq, taint, M_pay, & staged+open quota
    (∀ F m τ actor root h E st c req vis payloadReg st',
      execOp F m τ actor root h E st (.submitAsk c req vis payloadReg) = some st' →
      ∃ cm tv, assocLookup m.chans c = some cm ∧
        assocLookup st.regs payloadReg = some tv ∧
        taintAllowedForChan h c tv.taint = true ∧
        payloadBytes tv.val ≤ F.M_pay ∧
        openAskCount m c root + stagedAsksToChan st.staged c < effectiveQuota m cm.targetScope root) ∧
    -- 8. Sybil / Admission protection: vouchedInvite, canVouchBySession, & stewardApproved ignores peer vouches
    ((∀ W caller pFresh bind recAnc rootSc,
        assocLookup (fold W.F W.logs).scopes W.F.root.scp = some rootSc →
        rootSc.enrollPolicy.mode = .vouchedInvite →
        execStep W (.ext (.enrollPrincipal caller pFresh bind recAnc none)) = none) ∧
     (∀ W W' caller pFresh bind recAnc v rootSc,
        assocLookup (fold W.F W.logs).scopes W.F.root.scp = some rootSc →
        rootSc.enrollPolicy.mode = .vouchedInvite →
        step W (.ext (.enrollPrincipal caller pFresh bind recAnc (some v))) W' →
        v ≠ pFresh ∧ isAdmittedPrincipal (fold W.F W.logs) v = true) ∧
     (∀ W W' sid target,
        step W (.ext (.vouchPrincipal sid target)) W' →
        ∃ p, activeHumanSession (fold W.F W.logs) W.tau sid = some p ∧
          p.1 ≠ target ∧ canVouchBySession (fold W.F W.logs) p.1 p.2 = true) ∧
     (∀ m rootSc p,
        assocLookup m.scopes m.rootIds.scp = some rootSc →
        rootSc.enrollPolicy.mode = .stewardApproved →
        isAdmittedPrincipal m p = true →
        p ∈ rootSc.stewards ∨ p ∈ m.approvedEnrolls)) := by
  have hReactVc : ∀ {m τ env root effR chain},
      reactEnvAuthorized m τ env = some (root, effR, chain) →
      validChain m τ env.agentId env.agentDelId = some (root, effR, chain) := by
    intro m τ env root effR chain hA
    unfold reactEnvAuthorized at hA
    cases hV : validChain m τ env.agentId env.agentDelId with
    | none => rw [hV] at hA; cases hA
    | some _ =>
      rw [hV] at hA; dsimp only at hA
      cases hT : env.target with
      | watchStream s =>
        rw [hT] at hA; dsimp only at hA
        cases hS : streamScope m s with
        | none => rw [hS] at hA; cases hA
        | some scp => rw [hS] at hA; dsimp only at hA; split at hA <;> cases hA; rfl
      | watchChan c =>
        rw [hT] at hA; dsimp only at hA
        cases hCh : assocLookup m.chans c with
        | none => rw [hCh] at hA; cases hA
        | some cm =>
          cases hAsk : assocLookup m.asks (c, ⟨env.eventSeq⟩) with
          | none => rw [hCh, hAsk] at hA; cases hA
          | some ask => rw [hCh, hAsk] at hA; dsimp only at hA; split at hA <;> cases hA; rfl
  refine ⟨?_, ?_, ?_, ?_, ?_, ⟨?_, ?_, ?_⟩, ?_, ⟨?_, ?_, ?_, ?_⟩⟩
  · -- 1. Human SubmitAsk
    intro W W' sid c askId vis req payload allocs h
    dsimp only [step, execStep, execExtAct] at h
    cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rw [hSess] at h; cases h
    | some pm =>
      cases hCh : assocLookup (fold W.F W.logs).chans c with
      | none => rw [hSess, hCh] at h; cases h
      | some cm =>
        rw [hSess, hCh] at h; dsimp only at h
        cases hFresh : assocLookup (fold W.F W.logs).asks (c, askId) with
        | some _ => rw [hFresh] at h; simp at h
        | none =>
          rw [hFresh] at h; simp only [Option.isSome_none, Bool.false_eq_true, ↓reduceIte] at h
          split at h
          · cases h
          · rename_i hPay
            split at h
            · cases h
            · rename_i hQuota
              cases hRe : buildReactEnvs (fold W.F W.logs) [(WatchTarget.watchChan c, askId.id)]
                            (scopeFuelBudget (fold W.F W.logs) cm.targetScope) allocs with
              | none => rw [hRe] at h; cases h
              | some newReacts =>
                rw [hRe] at h; cases h
                have hPayLe : payloadBytes payload ≤ W.F.M_pay := by
                  simp only [Bool.not_eq_true', decide_eq_false_iff_not] at hPay; omega
                have hQuotaLt : openAskCount (fold W.F W.logs) c pm.1 <
                    effectiveQuota (fold W.F W.logs) cm.targetScope pm.1 := by
                  simp only [Bool.not_eq_true', decide_eq_false_iff_not] at hQuota; omega
                have hCapLe := effectiveQuota_le_Q_cap W.F W.logs cm.targetScope pm.1
                have hNonStarve := fold_appendChan_submitAsk_openAskCount_other W.F W.logs c
                  { askId := askId, chan := c, requester := pm.1, prov := { root := .human pm.1, chain := [] },
                    vis := vis, req := req, payload := payload, parentRef := none, status := .openAsk }
                  pm.1 [] hFresh rfl (by intro _ hm; cases hm)
                simp only [List.append_nil] at hNonStarve
                exact ⟨rfl, hPayLe, pm, cm, rfl, rfl, hQuotaLt, hCapLe, hNonStarve⟩
  · -- 2. Human ForwardAsk
    intro W W' sid cSrc srcId cDst dstId vis aReq allocs h
    dsimp only [step, execStep, execExtAct] at h
    by_cases hEqC : cSrc = cDst
    · simp [hEqC] at h
    · simp only [hEqC, ↓reduceIte] at h
      cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
      | none => rw [hSess] at h; cases h
      | some pm =>
        rw [hSess] at h; dsimp only at h
        cases hSrcC : assocLookup (fold W.F W.logs).chans cSrc with
        | none => rw [hSrcC] at h; cases h
        | some srcCm =>
          rw [hSrcC] at h; dsimp only at h
          cases hOrig : assocLookup (fold W.F W.logs).asks (cSrc, srcId) with
          | none => rw [hOrig] at h; cases h
          | some orig =>
            rw [hOrig] at h; dsimp only at h
            cases hDstC : assocLookup (fold W.F W.logs).chans cDst with
            | none => rw [hDstC] at h; cases h
            | some dstCm =>
              rw [hDstC] at h; dsimp only at h
              split at h
              · cases h
              · rename_i hOpen
                cases hFresh : assocLookup (fold W.F W.logs).asks (cDst, dstId) with
                | some _ => rw [hFresh] at h; simp at h
                | none =>
                  rw [hFresh] at h; simp only [Option.isSome_none, Bool.false_eq_true, ↓reduceIte] at h
                  split at h
                  · cases h
                  · rename_i hReqEq
                    split at h
                    · cases h
                    · rename_i hVis
                      split at h
                      · cases h
                      · rename_i hAuthFwd
                        split at h
                        · cases h
                        · rename_i hCanRead
                          split at h
                          · cases h
                          · rename_i hPay
                            split at h
                            · cases h
                            · rename_i hQuota
                              cases hRe : buildReactEnvs (fold W.F W.logs) [(WatchTarget.watchChan cDst, dstId.id)]
                                            (scopeFuelBudget (fold W.F W.logs) dstCm.targetScope) allocs with
                              | none => rw [hRe] at h; cases h
                              | some newReacts =>
                                rw [hRe] at h; cases h
                                have hVisT : visLeq vis orig.vis = true := by
                                  cases hv : visLeq vis orig.vis <;> simp_all
                                have hReadT : canReadAsk (fold W.F W.logs) W.tau (.hum pm.1) cSrc orig = true := by
                                  cases hr : canReadAsk (fold W.F W.logs) W.tau (.hum pm.1) cSrc orig <;> simp_all
                                have hAuthDisj : (isSteward (fold W.F W.logs) srcCm.targetScope pm.1 = true ∧
                                    passesAdminLogin (fold W.F W.logs) srcCm.targetScope pm.2 = true) ∨
                                    pm.1 = orig.requester := by
                                  cases hs : isSteward (fold W.F W.logs) srcCm.targetScope pm.1 <;>
                                    cases ha : passesAdminLogin (fold W.F W.logs) srcCm.targetScope pm.2 <;>
                                    by_cases hp : pm.1 = orig.requester <;>
                                    simp_all
                                have hPayLe : payloadBytes orig.payload ≤ W.F.M_pay := by
                                  simp only [Bool.not_eq_true', decide_eq_false_iff_not] at hPay; omega
                                have hQuotaLt : openAskCount (fold W.F W.logs) cDst pm.1 <
                                    effectiveQuota (fold W.F W.logs) dstCm.targetScope pm.1 := by
                                  simp only [Bool.not_eq_true', decide_eq_false_iff_not] at hQuota; omega
                                have hNonStarve := fold_appendChan_submitAsk_openAskCount_other W.F W.logs cDst
                                  { askId := dstId, chan := cDst, requester := orig.requester,
                                    prov := { root := .human pm.1, chain := [] },
                                    vis := vis, req := orig.req, payload := orig.payload,
                                    parentRef := some (cSrc, srcId), status := .openAsk }
                                  pm.1 [] hFresh rfl (by intro _ hm; cases hm)
                                simp only [List.append_nil] at hNonStarve
                                dsimp only
                                exact ⟨rfl, hEqC, pm, srcCm, orig, dstCm, hSess, hSrcC, hOrig, hDstC,
                                  Classical.byContradiction hOpen, Classical.byContradiction hReqEq,
                                  hVisT, hReadT, hAuthDisj, hPayLe, hQuotaLt, hNonStarve⟩
  · -- 3. Human ClarifyAsk
    intro W W' sid c askId newReq extra allocs h
    dsimp only [step, execStep, execExtAct] at h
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
          split at h
          · cases h
          · rename_i hOpen
            split at h
            · cases h
            · rename_i hReq
              split at h
              · cases h
              · rename_i hPay
                cases hRe : buildReactEnvs (fold W.F W.logs) [(WatchTarget.watchChan c, askId.id)]
                              (scopeFuelBudget (fold W.F W.logs) cm.targetScope) allocs with
                | none => rw [hRe] at h; cases h
                | some newReacts =>
                  rw [hRe] at h; cases h
                  have hPayLe : payloadBytes (.pair ask.payload extra) ≤ W.F.M_pay := by
                    simp only [Bool.not_eq_true', decide_eq_false_iff_not] at hPay; omega
                  exact ⟨rfl, pm, ask, rfl, rfl, Classical.byContradiction hOpen,
                    Classical.byContradiction hReq, hPayLe⟩
  · -- 4. Human ReadAsk
    intro W W' sid c askId h
    dsimp only [step, execStep, execExtAct] at h
    cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rw [hSess] at h; cases h
    | some pm =>
      cases hAsk : assocLookup (fold W.F W.logs).asks (c, askId) with
      | none => rw [hSess, hAsk] at h; cases h
      | some ask =>
        rw [hSess, hAsk] at h; dsimp only at h
        split at h
        · rename_i hCan; cases h; exact ⟨pm, ask, rfl, rfl, hCan⟩
        · cases h
  · -- 5. Human ReplyAndTriage
    intro W W' sid c askId b h
    dsimp only [step, execStep, execExtAct] at h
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
          split at h
          · cases h
          · rename_i hOpen
            split at h
            · cases h
            · rename_i hStew
              split at h
              · cases h
              · cases h
                simp only [Bool.not_eq_true', Bool.and_eq_false_iff] at hStew
                have hSt : isSteward (fold W.F W.logs) cm.targetScope pm.1 = true := by
                  cases hs : isSteward (fold W.F W.logs) cm.targetScope pm.1 with
                  | true => rfl
                  | false => exfalso; exact hStew (Or.inl hs)
                have hAdm : passesAdminLogin (fold W.F W.logs) cm.targetScope pm.2 = true := by
                  cases ha : passesAdminLogin (fold W.F W.logs) cm.targetScope pm.2 with
                  | true => rfl
                  | false => exfalso; exact hStew (Or.inr ha)
                exact ⟨pm, cm, ask, rfl, rfl, rfl, Classical.byContradiction hOpen, hSt, hAdm⟩
  · -- 6a. AgentAction.submitAsk
    intro W W' idx env c askId vis req payload allocs hGet hStep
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
            (.submitAsk c askId vis req payload) with
        | none => rw [hAct] at hStep; cases hStep
        | some resAct =>
          rcases resAct with ⟨l1, tgts, obs'⟩
          rw [hAct] at hStep; dsimp only at hStep
          cases hRe : buildReactEnvs (fold W.F (appendAuthEvent l1 (.recordDelUse chain))) tgts (env.fuel - 1) allocs with
          | none => rw [hRe] at hStep; cases hStep
          | some newReacts =>
            rw [hRe] at hStep; cases hStep
            dsimp only [execAgentAction] at hAct
            cases hCh : assocLookup (fold W.F W.logs).chans c with
            | none => rw [hCh] at hAct; cases hAct
            | some cm =>
              rw [hCh] at hAct; dsimp only at hAct
              cases hFresh : assocLookup (fold W.F W.logs).asks (c, askId) with
              | some _ => rw [hFresh] at hAct; simp at hAct
              | none =>
                rw [hFresh] at hAct; simp only [Option.isSome_none, Bool.false_eq_true, ↓reduceIte] at hAct
                split at hAct
                · cases hAct
                · split at hAct
                  · cases hAct
                  · rename_i hPay
                    split at hAct
                    · cases hAct
                    · rename_i hQuota
                      injection hAct with hEq; injection hEq with hL1 _
                      subst hL1
                      have hPayLe : payloadBytes payload ≤ W.F.M_pay := by
                        simp only [Bool.not_eq_true', decide_eq_false_iff_not] at hPay; omega
                      have hQuotaLt : openAskCount (fold W.F W.logs) c root <
                          effectiveQuota (fold W.F W.logs) cm.targetScope root := by
                        simp only [Bool.not_eq_true', decide_eq_false_iff_not] at hQuota; omega
                      have hNonStarve := fold_appendChan_submitAsk_openAskCount_other W.F W.logs c
                        { askId := askId, chan := c, requester := root, prov := { root := .human root, chain := chain },
                          vis := vis, req := req, payload := payload, parentRef := none, status := .openAsk }
                        root [.recordDelUse chain] hFresh rfl
                        (by intro e he m; simp at he; subst he; rfl)
                      exact ⟨rfl, hPayLe, root, effR, chain, cm, hReactVc hAuth, hCh, hQuotaLt, hNonStarve⟩
  · -- 6b. AgentAction.forwardAsk
    intro W W' idx env cSrc srcId cDst dstId vis aReq allocs hGet hStep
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
            (.forwardAsk cSrc srcId cDst dstId vis aReq) with
        | none => rw [hAct] at hStep; cases hStep
        | some resAct =>
          rcases resAct with ⟨l1, tgts, obs'⟩
          rw [hAct] at hStep; dsimp only at hStep
          cases hRe : buildReactEnvs (fold W.F (appendAuthEvent l1 (.recordDelUse chain))) tgts (env.fuel - 1) allocs with
          | none => rw [hRe] at hStep; cases hStep
          | some newReacts =>
            rw [hRe] at hStep; cases hStep
            dsimp only [execAgentAction] at hAct
            by_cases hEqC : cSrc = cDst
            · simp [hEqC] at hAct
            · simp only [hEqC, ↓reduceIte] at hAct
              cases hSrcC : assocLookup (fold W.F W.logs).chans cSrc with
              | none => rw [hSrcC] at hAct; cases hAct
              | some srcCm =>
                cases hOrig : assocLookup (fold W.F W.logs).asks (cSrc, srcId) with
                | none => rw [hSrcC, hOrig] at hAct; cases hAct
                | some orig =>
                  cases hDstC : assocLookup (fold W.F W.logs).chans cDst with
                  | none => rw [hSrcC, hOrig, hDstC] at hAct; cases hAct
                  | some dstCm =>
                    rw [hSrcC, hOrig, hDstC] at hAct; dsimp only at hAct
                    split at hAct
                    · cases hAct
                    · rename_i hOpen
                      cases hFresh : assocLookup (fold W.F W.logs).asks (cDst, dstId) with
                      | some _ => rw [hFresh] at hAct; simp at hAct
                      | none =>
                        rw [hFresh] at hAct; simp only [Option.isSome_none, Bool.false_eq_true, ↓reduceIte] at hAct
                        split at hAct
                        · cases hAct
                        · rename_i hReqEq
                          split at hAct
                          · cases hAct
                          · rename_i hVis
                            split at hAct
                            · cases hAct
                            · split at hAct
                              · cases hAct
                              · rename_i hCanRead
                                split at hAct
                                · cases hAct
                                · split at hAct
                                  · cases hAct
                                  · split at hAct
                                    · cases hAct
                                    · rename_i hQuota
                                      injection hAct with hEq; injection hEq with hL1 _
                                      subst hL1
                                      have hVisT : visLeq vis orig.vis = true := by
                                        cases hv : visLeq vis orig.vis <;> simp_all
                                      have hReadT : canReadAsk (fold W.F W.logs) W.tau (.agt env.agentId env.agentDelId) cSrc orig = true := by
                                        cases hr : canReadAsk (fold W.F W.logs) W.tau (.agt env.agentId env.agentDelId) cSrc orig <;> simp_all
                                      have hQuotaLt : openAskCount (fold W.F W.logs) cDst root <
                                          effectiveQuota (fold W.F W.logs) dstCm.targetScope root := by
                                        simp only [Bool.not_eq_true', decide_eq_false_iff_not] at hQuota; omega
                                      have hNonStarve := fold_appendChan_submitAsk_openAskCount_other W.F W.logs cDst
                                        { askId := dstId, chan := cDst, requester := orig.requester,
                                          prov := { root := .human root, chain := chain },
                                          vis := vis, req := orig.req, payload := orig.payload,
                                          parentRef := some (cSrc, srcId), status := .openAsk }
                                        root [.recordDelUse chain] hFresh rfl
                                        (by intro e he m; simp at he; subst he; rfl)
                                      exact ⟨rfl, hEqC, root, effR, chain, orig, dstCm, hReactVc hAuth, hOrig, hDstC,
                                        Classical.byContradiction hOpen, Classical.byContradiction hReqEq,
                                        hVisT, hReadT, hQuotaLt, hNonStarve⟩
  · -- 6c. AgentAction.clarifyAsk
    intro W W' idx env c askId newReq extra allocs hGet hStep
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
            (.clarifyAsk c askId newReq extra) with
        | none => rw [hAct] at hStep; cases hStep
        | some resAct =>
          rcases resAct with ⟨l1, tgts, obs'⟩
          rw [hAct] at hStep; dsimp only at hStep
          cases hRe : buildReactEnvs (fold W.F (appendAuthEvent l1 (.recordDelUse chain))) tgts (env.fuel - 1) allocs with
          | none => rw [hRe] at hStep; cases hStep
          | some newReacts =>
            rw [hRe] at hStep; cases hStep
            dsimp only [execAgentAction] at hAct
            cases hCh : assocLookup (fold W.F W.logs).chans c with
            | none => rw [hCh] at hAct; cases hAct
            | some cm =>
              cases hAsk : assocLookup (fold W.F W.logs).asks (c, askId) with
              | none => rw [hCh, hAsk] at hAct; cases hAct
              | some ask =>
                rw [hCh, hAsk] at hAct; dsimp only at hAct
                split at hAct
                · cases hAct
                · rename_i hOpen
                  split at hAct
                  · cases hAct
                  · rename_i hReq
                    split at hAct
                    · cases hAct
                    · split at hAct
                      · cases hAct
                      · rename_i hPay
                        injection hAct with hEq; injection hEq with hL1 _
                        subst hL1
                        have hPayLe : payloadBytes (.pair ask.payload extra) ≤ W.F.M_pay := by
                          simp only [Bool.not_eq_true', decide_eq_false_iff_not] at hPay; omega
                        exact ⟨rfl, root, effR, chain, ask, hReactVc hAuth, hAsk,
                          Classical.byContradiction hOpen, Classical.byContradiction hReq, hPayLe⟩
  · -- 7. execOp submitAsk
    intro F m τ actor root h E st c req vis payloadReg st' hOp
    dsimp only [execOp] at hOp
    split at hOp
    · cases hOp
    · cases hCh : assocLookup m.chans c with
      | none => rw [hCh] at hOp; cases hOp
      | some cm =>
        cases hReg : assocLookup st.regs payloadReg with
        | none => rw [hCh, hReg] at hOp; cases hOp
        | some tv =>
          rw [hCh, hReg] at hOp; dsimp only at hOp
          split at hOp
          · rename_i hCond
            simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
            exact ⟨cm, tv, rfl, rfl, hCond.1.1, hCond.1.2, hCond.2⟩
          · cases hOp
  · -- 8a. enrollPrincipal vouchedInvite none
    intro W caller pFresh bind recAnc rootSc hRoot hMode
    dsimp only [execStep, execExtAct]
    split
    · rfl
    · split
      · rfl
      · split
        · rfl
        · rw [hRoot]; dsimp only; simp [hMode]
  · -- 8b. enrollPrincipal vouchedInvite some v requires isAdmittedPrincipal
    intro W W' caller pFresh bind recAnc v rootSc hRoot hMode hStep
    dsimp only [step, execStep, execExtAct] at hStep
    split at hStep
    · cases hStep
    · split at hStep
      · cases hStep
      · split at hStep
        · cases hStep
        · rw [hRoot] at hStep; dsimp only at hStep
          simp only [hMode] at hStep
          cases caller with
          | humCustodian _ => simp at hStep
          | human _ =>
            dsimp only at hStep
            split at hStep
            · rename_i hCond
              simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
              exact ⟨hCond.1.1.1, hCond.1.2⟩
            · cases hStep
          | scopeCustodian _ =>
            dsimp only at hStep
            split at hStep
            · rename_i hCond
              simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
              exact ⟨hCond.1.1.1, hCond.1.2⟩
            · cases hStep
  · -- 8c. vouchPrincipal requires canVouchBySession
    intro W W' sid target hStep
    dsimp only [step, execStep, execExtAct] at hStep
    cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rw [hSess] at hStep; cases hStep
    | some pm =>
      rw [hSess] at hStep; dsimp only at hStep
      split at hStep
      · cases hStep
      · rename_i hCond
        have hNe : pm.1 ≠ target := by
          intro he; apply hCond; simp [he]
        have hCan : canVouchBySession (fold W.F W.logs) pm.1 pm.2 = true := by
          cases hc : canVouchBySession (fold W.F W.logs) pm.1 pm.2 with
          | true => rfl
          | false => exfalso; apply hCond; simp [hc]
        exact ⟨pm, rfl, hNe, hCan⟩
  · -- 8d. stewardApproved ignores peer vouches
    intro m rootSc p hRoot hMode hAdm
    unfold isAdmittedPrincipal at hAdm
    rw [hRoot] at hAdm; dsimp only at hAdm
    cases hSt : memB p rootSc.stewards with
    | true => exact Or.inl ((memB_iff p rootSc.stewards).mp hSt)
    | false =>
      rw [hSt] at hAdm; simp only [Bool.false_eq_true, ↓reduceIte, hMode] at hAdm
      exact Or.inr ((memB_iff p m.approvedEnrolls).mp hAdm)

private def o6Req1 : TaskReq := { tag := ⟨1⟩, reqPrims := [Falsify.primPure], reqExtPrims := [] }
private def o6Req1Clar : TaskReq := { tag := ⟨2⟩, reqPrims := [Falsify.primPure], reqExtPrims := [] }

private def o6Acts : List Act :=
  [ Falsify.loginAct Falsify.hM1 1
  , Falsify.loginAct Falsify.hU1 2
  , Falsify.loginAct Falsify.hUj 3
  , Falsify.loginAct Falsify.hUk 4
  , .ext (.updatePolicy ⟨1⟩ Falsify.rootBundle.scp (.setQuotaDefault 2))
  , .ext (.grantDelegation ⟨1⟩ ⟨50⟩ Falsify.agBase [(Falsify.rootBundle.scp, [.readData, .triageReply])] .standing none)
  , .ext (.registerWatch ⟨1⟩ ⟨50⟩ (.watchChan Falsify.rootBundle.ch) (.autoReact Falsify.agBase ⟨50⟩))
  , .ext (.submitAsk ⟨2⟩ Falsify.rootBundle.ch ⟨1⟩ (.bilateral Falsify.hU1 Falsify.hM1) o6Req1 (.str "bug-1") [(⟨50⟩, 1)])
  , .ext (.clarifyAsk ⟨2⟩ Falsify.rootBundle.ch ⟨1⟩ o6Req1Clar (.str "details") [])
  , .ext (.submitAsk ⟨3⟩ Falsify.rootBundle.ch ⟨2⟩ (.bilateral Falsify.hUj Falsify.hM1) o6Req1 (.str "uj-1") [])
  , .ext (.submitAsk ⟨3⟩ Falsify.rootBundle.ch ⟨3⟩ (.bilateral Falsify.hUj Falsify.hM1) o6Req1 (.str "uj-2") [])
  , .ext (.submitAsk ⟨4⟩ Falsify.rootBundle.ch ⟨5⟩ (.bilateral Falsify.hUk Falsify.hM1) o6Req1 (.str "uk-1") [])
  , .auto (.execReactAgent 0 (.replyAndTriage Falsify.rootBundle.ch ⟨1⟩ (.internalWorkflow subTagProviderBuildInternal [] none)) []) ]

private def o6Pred (W' : World) : Bool :=
  (match assocLookup (fold W'.F W'.logs).asks (Falsify.rootBundle.ch, ⟨1⟩) with
   | some a => decide (a.status = .triaged) && decide (a.requester = Falsify.hU1)
   | none => false) &&
  (execStep W' (.ext (.readAsk ⟨3⟩ Falsify.rootBundle.ch ⟨1⟩))).isNone

private theorem o6Check_ok : traceMatches Falsify.W0 o6Acts o6Pred = true := rfl

/-- Paired Non-Vacuity Reachability Witness for O6 (`H5`). -/
theorem Reach_DualAskTriageUnderFlood :
    Falsify.check_H5_InboxAbuse = true ∧
    ∃ W', Reachable Falsify.W0 W' ∧
      (match assocLookup (fold W'.F W'.logs).asks (Falsify.rootBundle.ch, ⟨1⟩) with
       | some a => a.status = .triaged ∧ a.requester = Falsify.hU1
       | none => False) ∧
      execStep W' (.ext (.readAsk ⟨3⟩ Falsify.rootBundle.ch ⟨1⟩)) = none := by
  refine ⟨Falsify.gear4A_H5, ?_⟩
  rcases reachable_of_traceMatches Falsify.W0 o6Acts o6Pred o6Check_ok with ⟨W', hReach, hPred⟩
  refine ⟨W', hReach, ?_, ?_⟩
  · unfold o6Pred at hPred
    cases hA : assocLookup (fold W'.F W'.logs).asks (Falsify.rootBundle.ch, ⟨1⟩) with
    | none => rw [hA] at hPred; cases hPred
    | some a =>
      rw [hA] at hPred
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hPred
      exact hPred.1
  · unfold o6Pred at hPred
    simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at hPred
    exact hPred.2

/-! ## O7 · Content-Addressed, Anti-Theft, One-Shot, & `UpdatePolicy`-Safe Promotion -/

/- @tracks M10 -> [C3, P10, P11, P28, P34, P35, P36] -/

theorem committedPub_readable_by_all_humans (m : MatState) (τ : Tick) (p : HumanId)
    (r : RevId) (a : RevAnchor)
    (hMem : a ∈ (assocLookup m.revAnchors r).getD [])
    (hPub : a.committedPub = true) :
    canReadRev m τ (.hum p) r = true := by
  unfold canReadRev
  cases hAnch : assocLookup m.revAnchors r with
  | none => rw [hAnch] at hMem; simp at hMem
  | some ancs =>
    rw [hAnch] at hMem; simp only [Option.getD_some] at hMem
    rw [List.any_eq_true]
    exact ⟨a, hMem, by simp [hPub]⟩

theorem committedPub_readable_by_valid_agent (m : MatState) (τ : Tick)
    (ag : AgentId) (delId : DelId) (root : HumanId) (effR : ScopeCapMap) (chain : List DelId)
    (r : RevId) (a : RevAnchor)
    (hMem : a ∈ (assocLookup m.revAnchors r).getD [])
    (hPub : a.committedPub = true)
    (hVc : validChain m τ ag delId = some (root, effR, chain))
    (hRead : effR.any (fun (_, cs) => memB Cap.readData cs) = true ∨
             chainRawHasCap m chain a.scope Cap.readData = true) :
    canReadRev m τ (.agt ag delId) r = true := by
  unfold canReadRev
  cases hAnch : assocLookup m.revAnchors r with
  | none => rw [hAnch] at hMem; simp at hMem
  | some ancs =>
    rw [hAnch] at hMem; simp only [Option.getD_some] at hMem
    rw [List.any_eq_true]
    refine ⟨a, hMem, ?_⟩
    simp only [hPub, ↓reduceIte, hVc, Bool.or_eq_true]
    exact hRead

theorem revsClosedWithoutReanchor_sound (m : MatState) (scpT : ScopeId) (revs : List RevId)
    (h : revsClosedWithoutReanchor m scpT revs = true) :
    ∀ r, r ∈ revs →
      revExists m r = true ∧
      isAnchorClosedForTarget m scpT r = true ∧
      ∀ d, d ∈ transDeps m r → isAnchorClosedForTarget m scpT d = true := by
  unfold revsClosedWithoutReanchor at h
  rw [List.all_eq_true] at h
  intro r hr
  have h1 := h r hr
  simp only [Bool.and_eq_true, List.all_eq_true] at h1
  exact ⟨h1.1.1, h1.1.2, h1.2⟩

theorem Safe_TOCTOUFree_And_DepClosedPromotion :
    -- 1. Human CommitPromotion: exact bundle binding, one-shot post-state replay immunity, anti-theft, & dep-closure
    (∀ W W' sid c sT propId bundle allocs,
      step W (.ext (.commitPromotion sid c sT propId bundle allocs)) W' →
      ∃ p cm scpT prop sc,
        let m := fold W.F W.logs
        let bRevs := bundleRevs bundle
        activeHumanSession m W.tau sid = some p ∧
        assocLookup m.chans c = some cm ∧
        streamScope m sT = some scpT ∧
        scpT = cm.targetScope ∧
        assocLookup m.proposals (c, propId) = some prop ∧
        assocLookup m.scopes scpT = some sc ∧
        (c, propId) ∉ m.committedProposals ∧
        prop.bundle = bundle ∧
        (((assocLookup m.approvals { chan := c, propId := propId, bundle := bundle }).getD []).filter
          (fun u => memB u sc.stewards)).length ≥ sc.promoGov.minApprovals ∧
        subsetB sc.promoGov.requiredChecks
          ((assocLookup m.checkPasses { chan := c, propId := propId, bundle := bundle }).getD []) = true ∧
        canReadBundle m W.tau (.hum p.1) scpT bRevs = true ∧
        depsClosedForTarget m scpT bRevs = true ∧
        (c, propId) ∈ (fold W'.F W'.logs).committedProposals ∧
        (∀ sid' sT' bundle' allocs', execStep W' (.ext (.commitPromotion sid' c sT' propId bundle' allocs')) = none) ∧
        (∀ r, r ∈ bRevs → ∀ d, d ∈ transDeps m r →
          d ∈ bRevs ∨
          ∃ a ∈ (assocLookup m.revAnchors d).getD [],
            a.scope = scpT ∨ (a.committedPub = true ∧ ∀ q : HumanId, canReadRev m W.tau (.hum q) d = true))) ∧
    -- 2. Agent CommitPromotion: exact bundle binding, anti-theft, dep-closure, & post-state replay immunity
    (∀ W W' idx env c sT propId bundle allocs,
      W.qReact[idx]? = some env →
      step W (.auto (.execReactAgent idx (.commitPromotion c sT propId bundle) allocs)) W' →
      ∃ root effR chain cm scpT prop sc,
        let m := fold W.F W.logs
        let bRevs := bundleRevs bundle
        validChain m W.tau env.agentId env.agentDelId = some (root, effR, chain) ∧
        assocLookup m.chans c = some cm ∧
        streamScope m sT = some scpT ∧
        scpT = cm.targetScope ∧
        assocLookup m.proposals (c, propId) = some prop ∧
        assocLookup m.scopes scpT = some sc ∧
        prop.bundle = bundle ∧
        canReadBundle m W.tau (.agt env.agentId env.agentDelId) scpT bRevs = true ∧
        depsClosedForTarget m scpT bRevs = true ∧
        (c, propId) ∈ (fold W'.F W'.logs).committedProposals) ∧
    -- 3. ProposePromotion anti-theft (human & agent)
    ((∀ W W' sid c propId bundle,
        step W (.ext (.proposePromotion sid c propId bundle)) W' →
        ∃ p cm,
          let m := fold W.F W.logs
          activeHumanSession m W.tau sid = some p ∧
          assocLookup m.chans c = some cm ∧
          canReadBundle m W.tau (.hum p.1) cm.targetScope (bundleRevs bundle) = true ∧
          ∀ r, r ∈ bundleRevs bundle → canReadRev m W.tau (.hum p.1) r = true) ∧
     (∀ W W' idx env c propId bundle allocs,
        W.qReact[idx]? = some env →
        step W (.auto (.execReactAgent idx (.proposePromotion c propId bundle) allocs)) W' →
        ∃ root effR chain cm,
          let m := fold W.F W.logs
          validChain m W.tau env.agentId env.agentDelId = some (root, effR, chain) ∧
          assocLookup m.chans c = some cm ∧
          canReadBundle m W.tau (.agt env.agentId env.agentDelId) cm.targetScope (bundleRevs bundle) = true)) ∧
    -- 4. Direct publishRev & setLocalBind enforce directCommit PromoGov, anti-theft, & strict non-reanchoring dep closure (`revsClosedWithoutReanchor`, closing dangling private directDeps/override)
    ((∀ W W' sid s r payload directDeps bindSym allocs,
        step W (.ext (.publishRev sid s r payload directDeps bindSym allocs)) W' →
        ∃ p scp sc,
          let m := fold W.F W.logs
          activeHumanSession m W.tau sid = some p ∧
          streamScope m s = some scp ∧
          assocLookup m.scopes scp = some sc ∧
          isDirectCommitGov sc.promoGov = true ∧
          canReadBundle m W.tau (.hum p.1) scp directDeps = true ∧
          (isNonPrivateVis sc.vis = true →
            revsClosedWithoutReanchor m scp directDeps = true ∧
            ∀ r', r' ∈ directDeps →
              revExists m r' = true ∧
              isAnchorClosedForTarget m scp r' = true ∧
              ∀ d, d ∈ transDeps m r' → isAnchorClosedForTarget m scp d = true)) ∧
     (∀ W W' sid v sym r,
        step W (.ext (.setLocalBind sid v sym (.override r))) W' →
        ∃ p vm sc,
          let m := fold W.F W.logs
          activeHumanSession m W.tau sid = some p ∧
          assocLookup m.views v = some vm ∧
          assocLookup m.scopes vm.scopeId = some sc ∧
          isDirectCommitGov sc.promoGov = true ∧
          canReadBundle m W.tau (.hum p.1) sc.scopeId [r] = true ∧
          (isNonPrivateVis sc.vis = true →
            revsClosedWithoutReanchor m sc.scopeId [r] = true ∧
            revExists m r = true ∧
            isAnchorClosedForTarget m sc.scopeId r = true ∧
            ∀ d, d ∈ transDeps m r → isAnchorClosedForTarget m sc.scopeId d = true))) ∧
    -- 5. POST-STATE UpdatePolicy immutability for committedPub anchors (humans AND delegated agents, human & agent update paths!)
    ((∀ W W' sid scp upd r a q,
        step W (.ext (.updatePolicy sid scp upd)) W' →
        a ∈ (assocLookup (fold W.F W.logs).revAnchors r).getD [] →
        a.committedPub = true →
        a ∈ (assocLookup (fold W'.F W'.logs).revAnchors r).getD [] ∧
        canReadRev (fold W'.F W'.logs) W'.tau (.hum q) r = true ∧
        (∀ ag delId root effR' chain,
          validChain (fold W'.F W'.logs) W'.tau ag delId = some (root, effR', chain) →
          (effR'.any (fun (_, cs) => memB Cap.readData cs) = true ∨
           chainRawHasCap (fold W.F W.logs) chain a.scope Cap.readData = true) →
          canReadRev (fold W'.F W'.logs) W'.tau (.agt ag delId) r = true)) ∧
     (∀ W W' idx scp upd allocs r a q,
        step W (.auto (.execReactAgent idx (.updatePolicy scp upd) allocs)) W' →
        a ∈ (assocLookup (fold W.F W.logs).revAnchors r).getD [] →
        a.committedPub = true →
        a ∈ (assocLookup (fold W'.F W'.logs).revAnchors r).getD [] ∧
        canReadRev (fold W'.F W'.logs) W'.tau (.hum q) r = true ∧
        (∀ ag delId root effR' chain,
          validChain (fold W'.F W'.logs) W'.tau ag delId = some (root, effR', chain) →
          (effR'.any (fun (_, cs) => memB Cap.readData cs) = true ∨
           chainRawHasCap (fold W.F W.logs) chain a.scope Cap.readData = true) →
          canReadRev (fold W'.F W'.logs) W'.tau (.agt ag delId) r = true))) := by
  have hReactVc : ∀ {m τ env root effR chain},
      reactEnvAuthorized m τ env = some (root, effR, chain) →
      validChain m τ env.agentId env.agentDelId = some (root, effR, chain) := by
    intro m τ env root effR chain hA
    unfold reactEnvAuthorized at hA
    cases hV : validChain m τ env.agentId env.agentDelId with
    | none => rw [hV] at hA; cases hA
    | some _ =>
      rw [hV] at hA; dsimp only at hA
      cases hT : env.target with
      | watchStream s =>
        rw [hT] at hA; dsimp only at hA
        cases hS : streamScope m s with
        | none => rw [hS] at hA; cases hA
        | some _ => rw [hS] at hA; dsimp only at hA; split at hA <;> cases hA; rfl
      | watchChan c =>
        rw [hT] at hA; dsimp only at hA
        cases hCh : assocLookup m.chans c with
        | none => rw [hCh] at hA; cases hA
        | some _ =>
          cases hAsk : assocLookup m.asks (c, ⟨env.eventSeq⟩) with
          | none => rw [hCh, hAsk] at hA; cases hA
          | some _ => rw [hCh, hAsk] at hA; dsimp only at hA; split at hA <;> cases hA; rfl
  refine ⟨?_, ?_, ⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩
  · -- 1. Human CommitPromotion
    intro W W' sid c sT propId bundle allocs h
    dsimp only [step, execStep, execExtAct] at h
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
          split at h
          · cases h
          · rename_i hNotEmptyNe
            split at h
            · cases h
            · split at h
              · cases h
              · rename_i hReadB
                split at h
                · cases h
                · rename_i hGov
                  split at h
                  · cases h
                  · rename_i hClosed
                    cases hRe : buildReactEnvs (fold W.F W.logs)
                        (bundle.foldl (fun (accL, accT) (sym, r) =>
                          let (lNext, seq) := appendWriteEvent accL sT { root := .human pm.1, chain := [] }
                            (.reanchorRev r (decide (scopeVis (fold W.F W.logs) scpT = some .pub)) (some sym))
                          (lNext, accT ++ [(.watchStream sT, seq)])) (W.logs, [])).2
                        (scopeFuelBudget (fold W.F W.logs) scpT) allocs with
                    | none => rw [hRe] at h; cases h
                    | some newReacts =>
                      rw [hRe] at h; cases h
                      have hScpEq : scpT = cm.targetScope := by
                        by_cases heq : scpT = cm.targetScope
                        · exact heq
                        · exfalso; apply hNotEmptyNe; simp [heq]
                      have hReadTrue : canReadBundle (fold W.F W.logs) W.tau (.hum pm.1) scpT (bundleRevs bundle) = true := by
                        cases hr : canReadBundle (fold W.F W.logs) W.tau (.hum pm.1) scpT (bundleRevs bundle) <;> simp_all
                      have hGovTrue : govSatisfied (fold W.F W.logs) scpT c propId bundle = true := by
                        cases hg : govSatisfied (fold W.F W.logs) scpT c propId bundle <;> simp_all
                      have hClosedTrue : depsClosedForTarget (fold W.F W.logs) scpT (bundleRevs bundle) = true := by
                        cases hc : depsClosedForTarget (fold W.F W.logs) scpT (bundleRevs bundle) <;> simp_all
                      unfold govSatisfied at hGovTrue
                      cases hComm : memB (c, propId) (fold W.F W.logs).committedProposals with
                      | true => rw [hComm] at hGovTrue; simp at hGovTrue
                      | false =>
                        rw [hComm] at hGovTrue; simp only [Bool.false_eq_true, ↓reduceIte] at hGovTrue
                        have hNotComm : (c, propId) ∉ (fold W.F W.logs).committedProposals := by
                          intro hm; have := (memB_iff _ _).mpr hm; rw [this] at hComm; cases hComm
                        cases hProp : assocLookup (fold W.F W.logs).proposals (c, propId) with
                        | none => rw [hProp] at hGovTrue; cases hGovTrue
                        | some prop =>
                          cases hSc : assocLookup (fold W.F W.logs).scopes scpT with
                          | none => rw [hProp, hSc] at hGovTrue; cases hGovTrue
                          | some sc =>
                            rw [hProp, hSc] at hGovTrue; dsimp only at hGovTrue
                            split at hGovTrue
                            · cases hGovTrue
                            · rename_i hBunEq
                              have hPropEq : prop.bundle = bundle := Classical.byContradiction hBunEq
                              simp only [Bool.and_eq_true, decide_eq_true_eq] at hGovTrue
                              let logsPost := (appendChanEvent (bundle.foldl (fun (accL, accT) (sym, r) =>
                                let (lNext, seq) := appendWriteEvent accL sT { root := .human pm.1, chain := [] }
                                  (.reanchorRev r (decide (scopeVis (fold W.F W.logs) scpT = some Visibility.pub)) (some sym))
                                (lNext, accT ++ [(WatchTarget.watchStream sT, seq)])) (W.logs, [])).1 c
                                (.commitPromotion propId bundle { root := .human pm.1, chain := [] })).1
                              have hPostComm : (c, propId) ∈ (fold W.F logsPost).committedProposals :=
                                fold_appendChan_commitPromotion_mem W.F _ c propId bundle { root := .human pm.1, chain := [] }
                              have hReplayNone : ∀ sid' sT' bundle' allocs',
                                  execStep { W with
                                    logs := logsPost
                                    qNotify := W.qNotify ++ buildNotifyEnvs (fold W.F W.logs)
                                      (bundle.foldl (fun (accL, accT) (sym, r) =>
                                        let (lNext, seq) := appendWriteEvent accL sT { root := .human pm.1, chain := [] }
                                          (.reanchorRev r (decide (scopeVis (fold W.F W.logs) scpT = some Visibility.pub)) (some sym))
                                        (lNext, accT ++ [(WatchTarget.watchStream sT, seq)])) (W.logs, [])).2
                                    qReact := W.qReact ++ newReacts }
                                    (.ext (.commitPromotion sid' c sT' propId bundle' allocs')) = none := by
                                intro sid' sT' bundle' allocs'
                                dsimp only [execStep, execExtAct]
                                cases activeHumanSession _ _ sid' with
                                | none => rfl
                                | some _ =>
                                  cases assocLookup _ c with
                                  | none => rfl
                                  | some _ =>
                                    cases streamScope _ sT' with
                                    | none => rfl
                                    | some scpT' =>
                                      dsimp only
                                      have hGovF : govSatisfied (fold W.F logsPost) scpT' c propId bundle' = false := by
                                        unfold govSatisfied
                                        simp [(memB_iff _ _).mpr hPostComm]
                                      repeat (first | rfl | (simp [hGovF]) | split)
                              dsimp only
                              refine ⟨pm, cm, scpT, prop, sc, hSess, hCh, hScp, hScpEq, hProp, hSc,
                                hNotComm, hPropEq, hGovTrue.1, hGovTrue.2, hReadTrue, hClosedTrue,
                                hPostComm, hReplayNone, ?_⟩
                              intro r hr d hd
                              unfold depsClosedForTarget isAnchorClosedForTarget at hClosedTrue
                              rw [List.all_eq_true] at hClosedTrue
                              have hrCond := hClosedTrue r hr
                              simp only [Bool.and_eq_true] at hrCond
                              have hDeps := hrCond.2
                              rw [List.all_eq_true] at hDeps
                              have hdCond := hDeps d hd
                              simp only [Bool.or_eq_true, memB_iff, List.any_eq_true, decide_eq_true_eq] at hdCond
                              cases hdCond with
                              | inl hInB => exact Or.inl hInB
                              | inr hAnc =>
                                rcases hAnc with ⟨a, haMem, haProp⟩
                                refine Or.inr ⟨a, haMem, ?_⟩
                                cases haProp with
                                | inl hScpA => exact Or.inl hScpA
                                | inr hPubA =>
                                  exact Or.inr ⟨hPubA, fun q =>
                                    committedPub_readable_by_all_humans (fold W.F W.logs) W.tau q d a haMem hPubA⟩
  · -- 2. Agent CommitPromotion
    intro W W' idx env c sT propId bundle allocs hGet hStep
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
            (.commitPromotion c sT propId bundle) with
        | none => rw [hAct] at hStep; cases hStep
        | some resAct =>
          rcases resAct with ⟨l1, tgts, obs'⟩
          rw [hAct] at hStep; dsimp only at hStep
          cases hRe : buildReactEnvs (fold W.F (appendAuthEvent l1 (.recordDelUse chain))) tgts (env.fuel - 1) allocs with
          | none => rw [hRe] at hStep; cases hStep
          | some newReacts =>
            rw [hRe] at hStep; cases hStep
            dsimp only [execAgentAction] at hAct
            cases hCh : assocLookup (fold W.F W.logs).chans c with
            | none => rw [hCh] at hAct; cases hAct
            | some cm =>
              cases hScp : streamScope (fold W.F W.logs) sT with
              | none => rw [hCh, hScp] at hAct; cases hAct
              | some scpT =>
                rw [hCh, hScp] at hAct; dsimp only at hAct
                split at hAct
                · cases hAct
                · rename_i hNotEmptyNe
                  split at hAct
                  · cases hAct
                  · split at hAct
                    · cases hAct
                    · rename_i hReadB
                      split at hAct
                      · cases hAct
                      · rename_i hGov
                        split at hAct
                        · cases hAct
                        · rename_i hClosed
                          injection hAct with hEq; injection hEq with hL1 _
                          subst hL1
                          have hScpEq : scpT = cm.targetScope := by
                            by_cases heq : scpT = cm.targetScope
                            · exact heq
                            · exfalso; apply hNotEmptyNe; simp [heq]
                          have hReadTrue : canReadBundle (fold W.F W.logs) W.tau (.agt env.agentId env.agentDelId) scpT (bundleRevs bundle) = true := by
                            cases hr : canReadBundle (fold W.F W.logs) W.tau (.agt env.agentId env.agentDelId) scpT (bundleRevs bundle) <;> simp_all
                          have hGovTrue : govSatisfied (fold W.F W.logs) scpT c propId bundle = true := by
                            cases hg : govSatisfied (fold W.F W.logs) scpT c propId bundle <;> simp_all
                          have hClosedTrue : depsClosedForTarget (fold W.F W.logs) scpT (bundleRevs bundle) = true := by
                            cases hc : depsClosedForTarget (fold W.F W.logs) scpT (bundleRevs bundle) <;> simp_all
                          unfold govSatisfied at hGovTrue
                          split at hGovTrue
                          · cases hGovTrue
                          · cases hProp : assocLookup (fold W.F W.logs).proposals (c, propId) with
                            | none => rw [hProp] at hGovTrue; cases hGovTrue
                            | some prop =>
                              cases hSc : assocLookup (fold W.F W.logs).scopes scpT with
                              | none => rw [hProp, hSc] at hGovTrue; cases hGovTrue
                              | some sc =>
                                rw [hProp, hSc] at hGovTrue; dsimp only at hGovTrue
                                split at hGovTrue
                                · cases hGovTrue
                                · rename_i hBunEq
                                  have hPostComm := fold_appendChan_commitPromotion_mem W.F
                                    (appendAuthEvent
                                      (bundle.foldl (fun (accL, accT) (sym, r) =>
                                        let (lNext, seq) := appendWriteEvent accL sT { root := .human root, chain := chain }
                                          (.reanchorRev r (decide (scopeVis (fold W.F W.logs) scpT = some Visibility.pub)) (some sym))
                                        (lNext, accT ++ [(WatchTarget.watchStream sT, seq)])) (W.logs, [])).1
                                      (.recordDelUse chain))
                                    c propId bundle { root := .human root, chain := chain }
                                  exact ⟨root, effR, chain, cm, scpT, prop, sc, hReactVc hAuth, hCh, hScp,
                                    hScpEq, hProp, hSc, Classical.byContradiction hBunEq, hReadTrue, hClosedTrue,
                                    hPostComm⟩
  · -- 3a. Human ProposePromotion anti-theft
    intro W W' sid c propId bundle h
    dsimp only [step, execStep, execExtAct] at h
    cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rw [hSess] at h; cases h
    | some pm =>
      cases hCh : assocLookup (fold W.F W.logs).chans c with
      | none => rw [hSess, hCh] at h; cases h
      | some cm =>
        rw [hSess, hCh] at h; dsimp only at h
        split at h
        · cases h
        · split at h
          · cases h
          · rename_i hReadB
            have hReadTrue : canReadBundle (fold W.F W.logs) W.tau (.hum pm.1) cm.targetScope (bundleRevs bundle) = true := by
              cases hr : canReadBundle (fold W.F W.logs) W.tau (.hum pm.1) cm.targetScope (bundleRevs bundle) <;> simp_all
            refine ⟨pm, cm, hSess, hCh, hReadTrue, ?_⟩
            intro r hr
            unfold canReadBundle at hReadTrue
            rw [List.all_eq_true] at hReadTrue
            have hCond := hReadTrue r hr
            simp only [Bool.and_eq_true] at hCond
            exact hCond.1.2
  · -- 3b. Agent ProposePromotion anti-theft
    intro W W' idx env c propId bundle allocs hGet hStep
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
            (.proposePromotion c propId bundle) with
        | none => rw [hAct] at hStep; cases hStep
        | some _ =>
          dsimp only [execAgentAction] at hAct
          cases hCh : assocLookup (fold W.F W.logs).chans c with
          | none => rw [hCh] at hAct; cases hAct
          | some cm =>
            rw [hCh] at hAct; dsimp only at hAct
            split at hAct
            · cases hAct
            · split at hAct
              · cases hAct
              · rename_i hReadB
                have hReadTrue : canReadBundle (fold W.F W.logs) W.tau (.agt env.agentId env.agentDelId) cm.targetScope (bundleRevs bundle) = true := by
                  cases hr : canReadBundle (fold W.F W.logs) W.tau (.agt env.agentId env.agentDelId) cm.targetScope (bundleRevs bundle) <;> simp_all
                exact ⟨root, effR, chain, cm, hReactVc hAuth, hCh, hReadTrue⟩
  · -- 4a. Direct publishRev governance, anti-theft, & dep-closure
    intro W W' sid s r payload directDeps bindSym allocs h
    dsimp only [step, execStep, execExtAct] at h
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
          split at h
          · cases h
          · split at h
            · cases h
            · split at h
              · cases h
              · rename_i hDir
                split at h
                · cases h
                · rename_i hReadB
                  split at h
                  · cases h
                  · rename_i hDep
                    have hDirT : isDirectCommitGov sc.promoGov = true := by
                      cases hd : isDirectCommitGov sc.promoGov <;> simp_all
                    have hReadT : canReadBundle (fold W.F W.logs) W.tau (.hum pm.1) scp directDeps = true := by
                      cases hr : canReadBundle (fold W.F W.logs) W.tau (.hum pm.1) scp directDeps <;> simp_all
                    refine ⟨pm, scp, sc, hSess, hScp, hSc, hDirT, hReadT, ?_⟩
                    intro hNonPriv
                    have hClosedT : revsClosedWithoutReanchor (fold W.F W.logs) scp directDeps = true := by
                      cases hc : revsClosedWithoutReanchor (fold W.F W.logs) scp directDeps with
                      | true => rfl
                      | false => exfalso; exact hDep (by simp [hNonPriv, hc])
                    exact ⟨hClosedT, revsClosedWithoutReanchor_sound (fold W.F W.logs) scp directDeps hClosedT⟩
  · -- 4b. Direct setLocalBind (.override r) governance, anti-theft, & strict non-reanchoring dep-closure
    intro W W' sid v sym r h
    dsimp only [step, execStep, execExtAct] at h
    cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rw [hSess] at h; cases h
    | some pm =>
      cases hV : assocLookup (fold W.F W.logs).views v with
      | none => rw [hSess, hV] at h; cases h
      | some vm =>
        rw [hSess, hV] at h; dsimp only at h
        cases hSc : assocLookup (fold W.F W.logs).scopes vm.scopeId with
        | none => rw [hSc] at h; cases h
        | some sc =>
          rw [hSc] at h; dsimp only at h
          split at h
          · cases h
          · split at h
            · cases h
            · rename_i hDir
              split at h
              · cases h
              · rename_i hLoc
                have hDirT : isDirectCommitGov sc.promoGov = true := by
                  cases hd : isDirectCommitGov sc.promoGov <;> simp_all
                have hLocT : localBindAllowed (fold W.F W.logs) W.tau pm.1 sc (.override r) = true := by
                  cases hl : localBindAllowed (fold W.F W.logs) W.tau pm.1 sc (.override r) <;> simp_all
                unfold localBindAllowed at hLocT
                simp only [Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true'] at hLocT
                refine ⟨pm, vm, sc, hSess, hV, hSc, hDirT, hLocT.1, ?_⟩
                intro hNonPriv
                cases hLocT.2 with
                | inl hF => rw [hNonPriv] at hF; cases hF
                | inr hCl =>
                  have ⟨hEx, hAnc, hDeps⟩ := revsClosedWithoutReanchor_sound (fold W.F W.logs) sc.scopeId [r] hCl r List.mem_cons_self
                  exact ⟨hCl, hEx, hAnc, hDeps⟩
  · -- 5a. Human UpdatePolicy POST-STATE committedPub immutability (humans AND delegated agents)
    intro W W' sid scp upd r a q hStep hMem hPub
    dsimp only [step, execStep, execExtAct] at hStep
    cases hAdm : canAdminScopeBySession (fold W.F W.logs) W.tau sid scp with
    | none => rw [hAdm] at hStep; cases hStep
    | some prov =>
      cases hCs : scopeControlStream (fold W.F W.logs) scp with
      | none => rw [hAdm, hCs] at hStep; cases hStep
      | some cs =>
        rw [hAdm, hCs] at hStep; cases hStep
        have hEqAnc := fold_appendWrite_updatePolicy_revAnchors W.F W.logs cs prov upd []
          (by intro _ hm; cases hm)
        have hEqAnc' : (fold W.F (appendWriteEvent W.logs cs prov (.updatePolicy upd)).1).revAnchors =
            (fold W.F W.logs).revAnchors := by
          simpa [appendWriteEvent] using hEqAnc
        have hEqDels := fold_appendWrite_updatePolicy_dels W.F W.logs cs prov upd []
          (by intro _ hm; cases hm)
        have hEqDels' : (fold W.F (appendWriteEvent W.logs cs prov (.updatePolicy upd)).1).delegations =
            (fold W.F W.logs).delegations := by
          simpa [appendWriteEvent] using hEqDels
        have hMem' : a ∈ (assocLookup (fold W.F (appendWriteEvent W.logs cs prov (.updatePolicy upd)).1).revAnchors r).getD [] := by
          rw [hEqAnc']; exact hMem
        refine ⟨hMem', committedPub_readable_by_all_humans _ W.tau q r a hMem' hPub, ?_⟩
        intro ag delId root effR' chain hVc' hRead
        have hRead' : effR'.any (fun (_, cs) => memB Cap.readData cs) = true ∨
            chainRawHasCap (fold W.F (appendWriteEvent W.logs cs prov (.updatePolicy upd)).1) chain a.scope Cap.readData = true := by
          cases hRead with
          | inl h1 => exact Or.inl h1
          | inr h2 =>
            refine Or.inr ?_
            unfold chainRawHasCap lookupDel at h2 ⊢
            rw [hEqDels']; exact h2
        exact committedPub_readable_by_valid_agent _ W.tau ag delId root effR' chain r a hMem' hPub hVc' hRead'
  · -- 5b. Agent UpdatePolicy POST-STATE committedPub immutability
    intro W W' idx scp upd allocs r a q hStep hMem hPub
    dsimp only [step, execStep, execAutoAct] at hStep
    cases hGet : W.qReact[idx]? with
    | none => rw [hGet] at hStep; cases hStep
    | some env =>
      rw [hGet] at hStep; dsimp only at hStep
      split at hStep
      · cases hStep
      · cases hAuth : reactEnvAuthorized (fold W.F W.logs) W.tau env with
        | none => rw [hAuth] at hStep; cases hStep
        | some res =>
          rcases res with ⟨root, effR, chain⟩
          rw [hAuth] at hStep; dsimp only at hStep
          cases hAct : execAgentAction W (fold W.F W.logs) env.agentId env.agentDelId root effR chain (.updatePolicy scp upd) with
          | none => rw [hAct] at hStep; cases hStep
          | some resAct =>
            rcases resAct with ⟨l1, tgts, obs'⟩
            rw [hAct] at hStep; dsimp only at hStep
            cases hRe : buildReactEnvs (fold W.F (appendAuthEvent l1 (.recordDelUse chain))) tgts (env.fuel - 1) allocs with
            | none => rw [hRe] at hStep; cases hStep
            | some newReacts =>
              rw [hRe] at hStep; cases hStep
              dsimp only [execAgentAction] at hAct
              cases hCs : scopeControlStream (fold W.F W.logs) scp with
              | none => rw [hCs] at hAct; cases hAct
              | some cs =>
                rw [hCs] at hAct; dsimp only at hAct
                split at hAct
                · injection hAct with hEq; injection hEq with hL1 _
                  subst hL1
                  have hEqAnc := fold_appendWrite_updatePolicy_revAnchors W.F W.logs cs
                    { root := .human root, chain := chain } upd [.recordDelUse chain]
                    (by intro e he m; simp at he; subst he; exact ⟨rfl, rfl, rfl⟩)
                  have hEqDels := fold_appendWrite_updatePolicy_dels W.F W.logs cs
                    { root := .human root, chain := chain } upd [.recordDelUse chain]
                    (by intro e he m; simp at he; subst he; rfl)
                  have hMem' : a ∈ (assocLookup (fold W.F (appendAuthEvent (appendWriteEvent W.logs cs
                      { root := .human root, chain := chain } (.updatePolicy upd)).1 (.recordDelUse chain))).revAnchors r).getD [] := by
                    simpa [appendAuthEvent, appendWriteEvent] using (hEqAnc ▸ hMem)
                  have hEqDels' : (fold W.F (appendAuthEvent (appendWriteEvent W.logs cs
                      { root := .human root, chain := chain } (.updatePolicy upd)).1 (.recordDelUse chain))).delegations =
                      (fold W.F W.logs).delegations := by
                    simpa [appendAuthEvent, appendWriteEvent] using hEqDels
                  refine ⟨hMem', committedPub_readable_by_all_humans _ W.tau q r a hMem' hPub, ?_⟩
                  intro ag delId root2 effR' chain2 hVc' hRead
                  have hRead' : effR'.any (fun (_, cs) => memB Cap.readData cs) = true ∨
                      chainRawHasCap (fold W.F (appendAuthEvent (appendWriteEvent W.logs cs
                        { root := .human root, chain := chain } (.updatePolicy upd)).1 (.recordDelUse chain)))
                        chain2 a.scope Cap.readData = true := by
                    cases hRead with
                    | inl h1 => exact Or.inl h1
                    | inr h2 =>
                      refine Or.inr ?_
                      unfold chainRawHasCap lookupDel at h2 ⊢
                      rw [hEqDels']; exact h2
                  exact committedPub_readable_by_valid_agent _ W.tau ag delId root2 effR' chain2 r a hMem' hPub hVc' hRead'
                · cases hAct

private def o7bUj : BundleIds := { str := ⟨62⟩, scp := ⟨62⟩, vw := ⟨62⟩, ch := ⟨62⟩ }
private def o7bSd : BundleIds := { str := ⟨63⟩, scp := ⟨63⟩, vw := ⟨63⟩, ch := ⟨63⟩ }

private def o7Acts : List Act :=
  [ Falsify.loginAct Falsify.hM1 1
  , Falsify.loginAct Falsify.hUj 3
  , .ext (.createBundle ⟨1⟩ o7bSd .pub [] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨1⟩ o7bSd.str ⟨606⟩ (.doc (.str "pub-dep")) [] (some ⟨20⟩) [])
  , .ext (.createBundle ⟨3⟩ o7bUj (.priv Falsify.hUj) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.grantAccess ⟨3⟩ o7bUj.scp Falsify.hM1 .fullHistory)
  , .ext (.publishRev ⟨3⟩ o7bUj.str ⟨607⟩ (.doc (.str "ext")) [⟨606⟩] none [])
  , .ext (.proposePromotion ⟨3⟩ Falsify.rootBundle.ch ⟨4⟩ [(⟨13⟩, ⟨607⟩)])
  , .ext (.approvePromotion ⟨1⟩ Falsify.rootBundle.ch ⟨4⟩ [(⟨13⟩, ⟨607⟩)])
  , .ext (.commitPromotion ⟨1⟩ Falsify.rootBundle.ch Falsify.rootBundle.str ⟨4⟩ [(⟨13⟩, ⟨607⟩)] [])
  , .ext (.updatePolicy ⟨1⟩ o7bSd.scp (.setVisibility (.priv Falsify.hM1))) ]

private def o7Pred (W' : World) : Bool :=
  let m := fold W'.F W'.logs
  canReadRev m W'.tau (.hum Falsify.hUk) ⟨606⟩ &&
  canReadRev m W'.tau (.hum Falsify.hUk) ⟨607⟩ &&
  (execStep W' (.ext (.commitPromotion ⟨1⟩ Falsify.rootBundle.ch Falsify.rootBundle.str ⟨4⟩ [(⟨13⟩, ⟨607⟩)] []))).isNone

private theorem o7Check_ok : traceMatches Falsify.W0 o7Acts o7Pred = true := rfl

/-- Paired Non-Vacuity Reachability Witness for O7 (`H6`). -/
theorem Reach_Promotion_SwapReject_CloseAndCommit :
    Falsify.check_H6_Promotion = true ∧
    ∃ W', Reachable Falsify.W0 W' ∧
      canReadRev (fold W'.F W'.logs) W'.tau (.hum Falsify.hUk) ⟨606⟩ = true ∧
      canReadRev (fold W'.F W'.logs) W'.tau (.hum Falsify.hUk) ⟨607⟩ = true ∧
      execStep W' (.ext (.commitPromotion ⟨1⟩ Falsify.rootBundle.ch Falsify.rootBundle.str ⟨4⟩ [(⟨13⟩, ⟨607⟩)] [])) = none := by
  refine ⟨Falsify.gear4A_H6, ?_⟩
  rcases reachable_of_traceMatches Falsify.W0 o7Acts o7Pred o7Check_ok with ⟨W', hReach, hPred⟩
  unfold o7Pred at hPred
  simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at hPred
  exact ⟨W', hReach, hPred.1.1, hPred.1.2, hPred.2⟩

/-! ## O8 · Pinned Stability, Clamped Cursors, & 3-State Lossless Overlays -/

/- @tracks M7 -> [C1, C2, P6, P10, P13, P14, P15] -/

/-- All-edges-pinned invariance of `resolveViewAux` (multi-hop transitive pin stability). -/
theorem resolveViewAux_pinned_invariant (fuel : Nat) (m1 m2 : MatState) (τ : Tick)
    (actor : Actor) (v : ViewId) (sym : Sym) (k : Nat) (visited : List ViewId)
    (hViews : m1.views = m2.views)
    (hScope : ∀ scp, canReadScopeActor m1 τ actor scp = canReadScopeActor m2 τ actor scp)
    (hRev : ∀ r, canReadRev m1 τ actor r = canReadRev m2 τ actor r)
    (hAllPinned : ∀ u vm k', assocLookup m1.views u = some vm →
      foldStreamPrefix m1.rawWriteLogs vm.localStream (some k') (fun seq => canReadFact m1 τ actor vm.localStream seq) =
      foldStreamPrefix m2.rawWriteLogs vm.localStream (some k') (fun seq => canReadFact m2 τ actor vm.localStream seq))
    (hNoTrack : ∀ u vm k' e, assocLookup m1.views u = some vm →
      e ∈ (assocLookup (foldStreamPrefix m1.rawWriteLogs vm.localStream (some k')
            (fun seq => canReadFact m1 τ actor vm.localStream seq)).viewEdges u).getD [] →
      ∃ ku, e.2 = .pin ku) :
    resolveViewAux fuel m1 τ actor v sym (some k) visited =
    resolveViewAux fuel m2 τ actor v sym (some k) visited := by
  induction fuel generalizing v k visited with
  | zero => rfl
  | succ n ih =>
    unfold resolveViewAux
    rw [← hViews]
    cases hV : assocLookup m1.views v with
    | none => rfl
    | some vm =>
      dsimp
      rw [hScope vm.scopeId]
      split
      · rfl
      · have hPf := hAllPinned v vm k hV
        rw [hPf]
        cases hBind : (assocLookup (foldStreamPrefix m2.rawWriteLogs vm.localStream (some k)
            (fun seq => canReadFact m2 τ actor vm.localStream seq)).localBind sym).getD .inherit with
        | override r => simp [hRev r]
        | suppress => rfl
        | inherit =>
          dsimp
          have hWalk : ∀ (es : List (ViewId × EdgeBind)) (diags : List ResolveDiag),
              (∀ e ∈ es, ∃ ku, e.2 = .pin ku) →
              walkResolveEdges (fun u bind =>
                let upPref : Option Nat := match bind with | .pin ku => some ku | .track ch => lookupPubChan m1 τ actor u ch
                resolveViewAux n m1 τ actor u sym upPref (v :: visited)) v (v :: visited) es diags =
              walkResolveEdges (fun u bind =>
                let upPref : Option Nat := match bind with | .pin ku => some ku | .track ch => lookupPubChan m2 τ actor u ch
                resolveViewAux n m2 τ actor u sym upPref (v :: visited)) v (v :: visited) es diags := by
            intro es
            induction es with
            | nil => intro diags _; rfl
            | cons ub rest ihE =>
              intro diags hPin
              rcases ub with ⟨u, bind⟩
              rcases hPin (u, bind) List.mem_cons_self with ⟨ku, hKu⟩
              dsimp at hKu; subst hKu
              simp only [walkResolveEdges]
              split
              · exact ihE _ (fun e he => hPin e (List.mem_cons_of_mem _ he))
              · rw [ih u ku (v :: visited)]
                cases resolveViewAux n m2 τ actor u sym (some ku) (v :: visited) with
                | found r ds => rfl
                | unauthorized => exact ihE _ (fun e he => hPin e (List.mem_cons_of_mem _ he))
                | notFound ds => exact ihE _ (fun e he => hPin e (List.mem_cons_of_mem _ he))
          exact hWalk _ [] (fun e he => hNoTrack v vm k e hV (hPf ▸ he))

private theorem rawWriteLogs_of_fold (F : FloorConfig) (logs : Logs) :
    (fold F logs).rawWriteLogs = logs.writeLogs := by
  have hA : ∀ (evs : List AuthEvent) (m : MatState), (evs.foldl applyAuthEvent m).rawWriteLogs = m.rawWriteLogs := by
    intro evs; induction evs with
    | nil => intro _; rfl
    | cons e r ih =>
      intro m; simp only [List.foldl_cons]
      have h1 : (applyAuthEvent m e).rawWriteLogs = m.rawWriteLogs := by
        cases e <;> simp [applyAuthEvent] <;> repeat (first | rfl | split)
      exact (ih _).trans h1
  have hW1 : ∀ (s : StreamId) (evs : List WriteEvent) (m : MatState),
      (evs.foldl (applyWriteEvent s) m).rawWriteLogs = m.rawWriteLogs := by
    intro s evs; induction evs with
    | nil => intro _; rfl
    | cons e r ih =>
      intro m; simp only [List.foldl_cons]
      have h1 : (applyWriteEvent s m e).rawWriteLogs = m.rawWriteLogs := by
        cases hp : e.payload <;> simp only [applyWriteEvent, hp] <;> repeat (first | rfl | split)
      exact (ih _).trans h1
  have hW : ∀ (ws : List (StreamId × List WriteEvent)) (m : MatState),
      (ws.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m).rawWriteLogs = m.rawWriteLogs := by
    intro ws; induction ws with
    | nil => intro _; rfl
    | cons se r ih => intro m; simp only [List.foldl_cons]; exact (ih _).trans (hW1 se.1 se.2 m)
  have hC1 : ∀ (c : ChanId) (evs : List ChanEvent) (m : MatState),
      (evs.foldl (applyChanEvent c) m).rawWriteLogs = m.rawWriteLogs := by
    intro c evs; induction evs with
    | nil => intro _; rfl
    | cons e r ih =>
      intro m; simp only [List.foldl_cons]
      have h1 : (applyChanEvent c m e).rawWriteLogs = m.rawWriteLogs := by
        cases e <;> simp [applyChanEvent] <;> repeat (first | rfl | split)
      exact (ih _).trans h1
  have hC : ∀ (cs : List (ChanId × List ChanEvent)) (m : MatState),
      (cs.foldl (fun acc x => x.2.foldl (applyChanEvent x.1) acc) m).rawWriteLogs = m.rawWriteLogs := by
    intro cs; induction cs with
    | nil => intro _; rfl
    | cons ce r ih => intro m; simp only [List.foldl_cons]; exact (ih _).trans (hC1 ce.1 ce.2 m)
  unfold fold; dsimp only
  exact (hC _ _).trans ((hW _ _).trans (hA _ _))

theorem Safe_PinnedStability_LiveTracking_And_LosslessOverride :
    -- 1. Floor cursor clamping on publishChannel
    (∀ W W' sid v ch cursor,
      step W (.ext (.publishChannel sid v ch cursor)) W' →
      ∃ vm, assocLookup (fold W.F W.logs).views v = some vm ∧
        cursor ≤ streamLen (fold W.F W.logs) vm.localStream) ∧
    -- 2. 1-hop pinned prefix immutability
    (∀ raw1 raw2 s k visPred evs suf,
      assocLookup raw1 s = some evs →
      assocLookup raw2 s = some (evs ++ suf) →
      k ≤ evs.length →
      foldStreamPrefix raw2 s (some k) visPred = foldStreamPrefix raw1 s (some k) visPred) ∧
    -- 3. Multi-hop transitive pinned stability (exported directly!)
    (∀ fuel m1 m2 τ actor v sym k visited,
      m1.views = m2.views →
      (∀ scp, canReadScopeActor m1 τ actor scp = canReadScopeActor m2 τ actor scp) →
      (∀ r, canReadRev m1 τ actor r = canReadRev m2 τ actor r) →
      (∀ u vm k', assocLookup m1.views u = some vm →
        foldStreamPrefix m1.rawWriteLogs vm.localStream (some k') (fun seq => canReadFact m1 τ actor vm.localStream seq) =
        foldStreamPrefix m2.rawWriteLogs vm.localStream (some k') (fun seq => canReadFact m2 τ actor vm.localStream seq)) →
      (∀ u vm k' e, assocLookup m1.views u = some vm →
        e ∈ (assocLookup (foldStreamPrefix m1.rawWriteLogs vm.localStream (some k')
              (fun seq => canReadFact m1 τ actor vm.localStream seq)).viewEdges u).getD [] →
        ∃ ku, e.2 = .pin ku) →
      resolveViewAux fuel m1 τ actor v sym (some k) visited =
      resolveViewAux fuel m2 τ actor v sym (some k) visited) ∧
    -- 4. Local override & suppress shielding
    (∀ fuel m τ actor v vm sym kOpt visited,
      assocLookup m.views v = some vm →
      canReadScopeActor m τ actor vm.scopeId = true →
      let pf := foldStreamPrefix m.rawWriteLogs vm.localStream kOpt
                  (fun seq => canReadFact m τ actor vm.localStream seq)
      (∀ r, assocLookup pf.localBind sym = some (.override r) →
        canReadRev m τ actor r = true →
        resolveViewAux (fuel + 1) m τ actor v sym kOpt visited = .found r []) ∧
      (assocLookup pf.localBind sym = some .suppress →
        resolveViewAux (fuel + 1) m τ actor v sym kOpt visited = .notFound [])) ∧
    -- 5. Lossless `setLocalBind .inherit` AND POST-STATE `resolveView` upstream fall-through restoration!
    (∀ W W' sid v sym,
      step W (.ext (.setLocalBind sid v sym .inherit)) W' →
      LogPrefix W.logs W'.logs ∧
      ∀ vm, assocLookup (fold W.F W.logs).views v = some vm →
        ∀ actor fuel visited,
          let m := fold W.F W.logs
          let m' := fold W'.F W'.logs
          canReadScopeActor m W.tau actor vm.scopeId = true →
          canReadFact m W.tau actor vm.localStream (streamLen m vm.localStream) = true →
          let pf := foldStreamPrefix m.rawWriteLogs vm.localStream none
                      (fun seq => canReadFact m W.tau actor vm.localStream seq)
          let pf' := foldStreamPrefix m'.rawWriteLogs vm.localStream none
                       (fun seq => canReadFact m' W'.tau actor vm.localStream seq)
          assocLookup pf'.localBind sym = some .inherit ∧
          (∀ sym', sym ≠ sym' → assocLookup pf'.localBind sym' = assocLookup pf.localBind sym') ∧
          resolveViewAux (fuel + 1) m' W'.tau actor v sym none visited =
            walkResolveEdges (fun u bind =>
              let upPref : Option Nat := match bind with
                | .pin k => some k
                | .track ch => lookupPubChan m' W'.tau actor u ch
              resolveViewAux fuel m' W'.tau actor u sym upPref (v :: visited)
            ) v (v :: visited) ((assocLookup pf.viewEdges v).getD []) []) := by
  refine ⟨?_, ?_, resolveViewAux_pinned_invariant, ?_, ?_⟩
  · -- 1. Cursor clamp
    intro W W' sid v ch cursor h
    dsimp only [step, execStep, execExtAct] at h
    cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rw [hSess] at h; cases h
    | some pm =>
      cases hV : assocLookup (fold W.F W.logs).views v with
      | none => rw [hSess, hV] at h; cases h
      | some vm =>
        rw [hSess, hV] at h; dsimp only at h
        split at h
        · cases h
        · split at h
          · cases h
          · rename_i hCur
            have hLe : cursor ≤ streamLen (fold W.F W.logs) vm.localStream := by
              simp only [Bool.not_eq_true', decide_eq_false_iff_not] at hCur
              exact Classical.byContradiction hCur
            exact ⟨vm, rfl, hLe⟩
  · -- 2. Prefix immutability
    intro raw1 raw2 s k visPred evs suf h1 h2 hk
    exact foldStreamPrefix_append_of_le raw1 raw2 s k visPred evs suf h1 h2 hk
  · -- 4. Local override & suppress
    intro fuel m τ actor v vm sym kOpt visited hV hCan
    refine ⟨?_, ?_⟩
    · intro r hOv hReadR
      unfold resolveViewAux
      rw [hV]; dsimp
      simp [hCan, hOv, hReadR]
    · intro hSup
      unfold resolveViewAux
      rw [hV]; dsimp
      simp [hCan, hSup]
  · -- 5. Lossless `setLocalBind .inherit` + POST-STATE `resolveView` fall-through restoration
    intro W W' sid v sym h
    dsimp only [step, execStep, execExtAct] at h
    cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rw [hSess] at h; cases h
    | some pm =>
      cases hV : assocLookup (fold W.F W.logs).views v with
      | none => rw [hSess, hV] at h; cases h
      | some vm0 =>
        rw [hSess, hV] at h; dsimp only at h
        cases hSc : assocLookup (fold W.F W.logs).scopes vm0.scopeId with
        | none => rw [hSc] at h; cases h
        | some sc =>
          rw [hSc] at h; dsimp only at h
          split at h
          · cases h
          · split at h
            · cases h
            · split at h
              · cases h
              · cases h
                refine ⟨appendWriteEvent_logs_prefix W.logs vm0.localStream _ _, ?_⟩
                intro vm hVm actor fuel visited m0 m0' hCanScp hCanNew
                cases hVm
                -- Fold equality up to rawWriteLogs (since `.setLocalBind` is a no-op in `applyWriteEvent`)
                have hFoldEq := fold_appendWrite_noop_sameExceptRaw W.F W.logs vm0.localStream
                  { root := .human pm.1, chain := [] } (.setLocalBind sym .inherit) (fun _ _ => rfl)
                dsimp only at hFoldEq
                have hRawW : (fold W.F W.logs).rawWriteLogs = W.logs.writeLogs := rawWriteLogs_of_fold W.F W.logs
                let logs' := (appendWriteEvent W.logs vm0.localStream
                  { root := .human pm.1, chain := [] } (.setLocalBind sym .inherit)).1
                have hRawW' : (fold W.F logs').rawWriteLogs = logs'.writeLogs := rawWriteLogs_of_fold W.F logs'
                have hSameSer : SameExceptRaw (fold W.F W.logs) (fold W.F logs') := by
                  unfold SameExceptRaw
                  rw [hRawW']
                  exact hFoldEq
                have ⟨hSameScpAll, hSameFactAll⟩ := sameExceptRaw_canRead hSameSer
                have hSameViews : (fold W.F logs').views = (fold W.F W.logs).views := by
                  rw [← hFoldEq]
                have hSameScp : canReadScopeActor (fold W.F logs') W.tau actor vm0.scopeId =
                    canReadScopeActor (fold W.F W.logs) W.tau actor vm0.scopeId :=
                  (hSameScpAll W.tau actor vm0.scopeId).symm
                have hSameFact : ∀ sq, canReadFact (fold W.F logs') W.tau actor vm0.localStream sq =
                    canReadFact (fold W.F W.logs) W.tau actor vm0.localStream sq :=
                  fun sq => (hSameFactAll W.tau actor vm0.localStream sq).symm
                -- Compute `pf'` explicitly as `applyPrefixWrite pf evNew`!
                let cur := (assocLookup W.logs.writeLogs vm0.localStream).getD []
                let evNew : WriteEvent := { seq := cur.length, prov := { root := .human pm.1, chain := [] },
                                            payload := .setLocalBind sym .inherit }
                have hNewVis : canReadFact (fold W.F W.logs) W.tau actor vm0.localStream cur.length = true := by
                  dsimp only [m0, streamLen] at hCanNew
                  rw [hRawW] at hCanNew
                  exact hCanNew
                have hPfEq : foldStreamPrefix (fold W.F logs').rawWriteLogs vm0.localStream none
                    (fun seq => canReadFact (fold W.F logs') W.tau actor vm0.localStream seq) =
                    applyPrefixWrite (foldStreamPrefix (fold W.F W.logs).rawWriteLogs vm0.localStream none
                      (fun seq => canReadFact (fold W.F W.logs) W.tau actor vm0.localStream seq)) evNew := by
                  have hPredEq : (fun seq => canReadFact (fold W.F logs') W.tau actor vm0.localStream seq) =
                                 (fun seq => canReadFact (fold W.F W.logs) W.tau actor vm0.localStream seq) := funext hSameFact
                  rw [hPredEq]
                  unfold foldStreamPrefix
                  rw [hRawW, hRawW']
                  dsimp only [logs', appendWriteEvent]
                  rw [assocLookup_set_same]
                  simp only [Option.getD_some, List.filter_append, List.filter_cons,
                    List.filter_nil, List.foldl_append]
                  have hVisEv : canReadFact (fold W.F W.logs) W.tau actor vm0.localStream cur.length = true := hNewVis
                  simp only [cur] at hVisEv
                  rw [hVisEv]
                  rfl
                have hBindSym : assocLookup (applyPrefixWrite (foldStreamPrefix (fold W.F W.logs).rawWriteLogs vm0.localStream none
                    (fun seq => canReadFact (fold W.F W.logs) W.tau actor vm0.localStream seq)) evNew).localBind sym = some .inherit := by
                  simp only [applyPrefixWrite, evNew, assocLookup_set_same]
                have hBindOther : ∀ sym', sym ≠ sym' →
                    assocLookup (applyPrefixWrite (foldStreamPrefix (fold W.F W.logs).rawWriteLogs vm0.localStream none
                      (fun seq => canReadFact (fold W.F W.logs) W.tau actor vm0.localStream seq)) evNew).localBind sym' =
                    assocLookup (foldStreamPrefix (fold W.F W.logs).rawWriteLogs vm0.localStream none
                      (fun seq => canReadFact (fold W.F W.logs) W.tau actor vm0.localStream seq)).localBind sym' := by
                  intro sym' hne
                  simp only [applyPrefixWrite, evNew, assocLookup_set_other _ _ _ _ hne]
                have hEdgesEq : (applyPrefixWrite (foldStreamPrefix (fold W.F W.logs).rawWriteLogs vm0.localStream none
                    (fun seq => canReadFact (fold W.F W.logs) W.tau actor vm0.localStream seq)) evNew).viewEdges =
                    (foldStreamPrefix (fold W.F W.logs).rawWriteLogs vm0.localStream none
                      (fun seq => canReadFact (fold W.F W.logs) W.tau actor vm0.localStream seq)).viewEdges := rfl
                dsimp only [m0, m0'] at hCanScp ⊢
                refine ⟨?_, ?_, ?_⟩
                · rw [hPfEq]; exact hBindSym
                · intro sym' hne; rw [hPfEq]; exact hBindOther sym' hne
                · rw [resolveViewAux]
                  rw [hSameViews, hV]; dsimp only
                  rw [hSameScp, hCanScp]; simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
                  rw [hPfEq, hBindSym, hEdgesEq]
                  simp only [Option.getD_some]
                  rfl

private def o8bDraft : BundleIds := { str := ⟨75⟩, scp := ⟨75⟩, vw := ⟨75⟩, ch := ⟨75⟩ }
private def o8bPin : BundleIds := { str := ⟨70⟩, scp := ⟨70⟩, vw := ⟨70⟩, ch := ⟨70⟩ }
private def o8bLive : BundleIds := { str := ⟨71⟩, scp := ⟨71⟩, vw := ⟨71⟩, ch := ⟨71⟩ }
private def o8bWork : BundleIds := { str := ⟨72⟩, scp := ⟨72⟩, vw := ⟨72⟩, ch := ⟨72⟩ }

private def o8Acts : List Act :=
  [ Falsify.loginAct Falsify.hM1 1
  , Falsify.loginAct Falsify.hU1 2
  , .ext (.createBundle ⟨1⟩ o8bDraft (.priv Falsify.hM1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨1⟩ o8bDraft.str ⟨701⟩ (.doc (.str "v1")) [] none [])
  , .ext (.publishRev ⟨1⟩ o8bDraft.str ⟨702⟩ (.doc (.str "h1")) [] none [])
  , .ext (.publishRev ⟨1⟩ o8bDraft.str ⟨703⟩ (.doc (.str "v2")) [] none [])
  , .ext (.proposePromotion ⟨1⟩ Falsify.rootBundle.ch ⟨71⟩ [(⟨1⟩, ⟨701⟩), (⟨2⟩, ⟨702⟩)])
  , .ext (.approvePromotion ⟨1⟩ Falsify.rootBundle.ch ⟨71⟩ [(⟨1⟩, ⟨701⟩), (⟨2⟩, ⟨702⟩)])
  , .ext (.commitPromotion ⟨1⟩ Falsify.rootBundle.ch Falsify.rootBundle.str ⟨71⟩ [(⟨1⟩, ⟨701⟩), (⟨2⟩, ⟨702⟩)] [])
  , .ext (.publishChannel ⟨1⟩ Falsify.rootBundle.vw stableChan 3)
  , .ext (.createBundle ⟨2⟩ o8bPin (.priv Falsify.hU1) [(Falsify.rootBundle.vw, .pin 3)] defaultPromoGovPersonal 4 4 none)
  , .ext (.createBundle ⟨2⟩ o8bLive (.priv Falsify.hU1) [(Falsify.rootBundle.vw, .track stableChan)] defaultPromoGovPersonal 4 4 none)
  , .ext (.createBundle ⟨2⟩ o8bWork (.priv Falsify.hU1) [(Falsify.rootBundle.vw, .track stableChan)] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨2⟩ o8bWork.str ⟨704⟩ (.doc (.str "custom")) [] (some ⟨1⟩) [])
  , .ext (.setLocalBind ⟨2⟩ o8bWork.vw ⟨2⟩ .suppress)
  , .ext (.proposePromotion ⟨1⟩ Falsify.rootBundle.ch ⟨72⟩ [(⟨1⟩, ⟨703⟩)])
  , .ext (.approvePromotion ⟨1⟩ Falsify.rootBundle.ch ⟨72⟩ [(⟨1⟩, ⟨703⟩)])
  , .ext (.commitPromotion ⟨1⟩ Falsify.rootBundle.ch Falsify.rootBundle.str ⟨72⟩ [(⟨1⟩, ⟨703⟩)] [])
  , .ext (.publishChannel ⟨1⟩ Falsify.rootBundle.vw stableChan 5)
  , .ext (.setLocalBind ⟨2⟩ o8bWork.vw ⟨1⟩ .inherit) ]

private def o8Pred (W' : World) : Bool :=
  let m := fold W'.F W'.logs
  decide (resolveView m W'.tau (.hum Falsify.hU1) ⟨70⟩ ⟨1⟩ = .found ⟨701⟩ []) &&
  decide (resolveView m W'.tau (.hum Falsify.hU1) ⟨71⟩ ⟨1⟩ = .found ⟨703⟩ []) &&
  decide (resolveView m W'.tau (.hum Falsify.hU1) ⟨72⟩ ⟨1⟩ = .found ⟨703⟩ []) &&
  decide (resolveView m W'.tau (.hum Falsify.hU1) ⟨72⟩ ⟨2⟩ = .notFound [])

private theorem o8Check_ok : traceMatches Falsify.W0 o8Acts o8Pred = true := rfl

/-- Paired Non-Vacuity Reachability Witness for O8 (`H7`). -/
theorem Reach_EvolutionSpectrum_PinLiveOverrideRetract :
    Falsify.check_H7_Evolution = true ∧
    ∃ W', Reachable Falsify.W0 W' ∧
      resolveView (fold W'.F W'.logs) W'.tau (.hum Falsify.hU1) ⟨70⟩ ⟨1⟩ = .found ⟨701⟩ [] ∧
      resolveView (fold W'.F W'.logs) W'.tau (.hum Falsify.hU1) ⟨71⟩ ⟨1⟩ = .found ⟨703⟩ [] ∧
      resolveView (fold W'.F W'.logs) W'.tau (.hum Falsify.hU1) ⟨72⟩ ⟨1⟩ = .found ⟨703⟩ [] ∧
      resolveView (fold W'.F W'.logs) W'.tau (.hum Falsify.hU1) ⟨72⟩ ⟨2⟩ = .notFound [] := by
  refine ⟨Falsify.gear4A_H7, ?_⟩
  rcases reachable_of_traceMatches Falsify.W0 o8Acts o8Pred o8Check_ok with ⟨W', hReach, hPred⟩
  unfold o8Pred at hPred
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hPred
  exact ⟨W', hReach, hPred.1.1.1, hPred.1.1.2, hPred.1.2, hPred.2⟩

/-! ## O9 · Arbitrary K-Deep Composition, Cycle Cutting, Fuel Adequacy, & No Laundering -/

/- @tracks M7 -> [C1, C3, P11, P12, P25] -/
/- @tracks M9 -> [P28, P29] -/
/- @tracks M10 -> [P35] -/

private def removeOne {α : Type} [DecidableEq α] (a : α) : List α → List α
  | [] => []
  | x :: xs => if x = a then xs else x :: removeOne a xs

private theorem removeOne_length {α : Type} [DecidableEq α] (a : α) (xs : List α) (h : a ∈ xs) :
    (removeOne a xs).length + 1 = xs.length := by
  induction xs with
  | nil => cases h
  | cons x rest ih =>
    simp only [removeOne]
    by_cases hEq : x = a
    · simp [hEq]
    · simp only [hEq, ↓reduceIte, List.length_cons]
      have hm : a ∈ rest := by
        cases h with
        | head => exfalso; exact hEq rfl
        | tail _ hr => exact hr
      have := ih hm
      omega

private theorem mem_removeOne_of_ne {α : Type} [DecidableEq α] {a z : α} {xs : List α}
    (hne : z ≠ a) (hz : z ∈ xs) : z ∈ removeOne a xs := by
  induction xs with
  | nil => cases hz
  | cons x rest ih =>
    simp only [removeOne]
    by_cases hEq : x = a
    · simp only [hEq, ↓reduceIte]
      cases hz with
      | head => exfalso; exact hne hEq
      | tail _ hr => exact hr
    · simp only [hEq, ↓reduceIte, List.mem_cons]
      cases hz with
      | head => exact Or.inl rfl
      | tail _ hr => exact Or.inr (ih hr)

theorem length_lt_of_nodup_sub_fresh {α : Type} [DecidableEq α]
    (xs ys : List α) (x : α)
    (hNodup : xs.Nodup) (hSub : ∀ z, z ∈ xs → z ∈ ys)
    (hxIn : x ∈ ys) (hxNot : x ∉ xs) :
    xs.length < ys.length := by
  have hSub' : ∀ z, z ∈ x :: xs → z ∈ ys := by
    intro z hz
    simp only [List.mem_cons] at hz
    cases hz with
    | inl hEq => subst hEq; exact hxIn
    | inr hm => exact hSub z hm
  have hNodup' : (x :: xs).Nodup := List.nodup_cons.mpr ⟨hxNot, hNodup⟩
  have hLenLe : ∀ (l1 l2 : List α), l1.Nodup → (∀ z, z ∈ l1 → z ∈ l2) → l1.length ≤ l2.length := by
    intro l1
    induction l1 with
    | nil => intro _ _ _; exact Nat.zero_le _
    | cons a as ih =>
      intro l2 hNd hS
      have ⟨haNot, hAsNd⟩ := List.nodup_cons.mp hNd
      have haIn : a ∈ l2 := hS a List.mem_cons_self
      have hSubAs : ∀ z, z ∈ as → z ∈ removeOne a l2 := by
        intro z hz
        have hza : z ≠ a := fun hEq => haNot (hEq ▸ hz)
        exact mem_removeOne_of_ne hza (hS z (List.mem_cons_of_mem a hz))
      have hLe := ih (removeOne a l2) hAsNd hSubAs
      have hErLen := removeOne_length a l2 haIn
      simp only [List.length_cons]
      omega
  have h := hLenLe (x :: xs) ys hNodup' hSub'
  simp only [List.length_cons] at h
  omega

/-- Non-vacuity Fuel Adequacy Theorem: `resolveView` terminates strictly via `visited`
    cycle-cutting in `≤ |views|` hops, NEVER premature fuel exhaustion! -/
theorem resolveView_fuel_independent_exact (m : MatState) (τ : Tick) (actor : Actor) (sym : Sym) :
    ∀ (bound : Nat) (f1 f2 : Nat) (v : ViewId) (kOpt : Option Nat) (visited : List ViewId),
      visited.Nodup →
      v ∉ visited →
      (∀ z, z ∈ visited → z ∈ allViewIds m) →
      m.views.length - visited.length ≤ bound →
      m.views.length - visited.length ≤ f1 →
      m.views.length - visited.length ≤ f2 →
      resolveViewAux f1 m τ actor v sym kOpt visited =
      resolveViewAux f2 m τ actor v sym kOpt visited := by
  intro bound
  induction bound with
  | zero =>
    intro f1 f2 v kOpt visited hNd hvNot hSub hB _ _
    cases hV : assocLookup m.views v with
    | none => cases f1 <;> cases f2 <;> simp [resolveViewAux, hV]
    | some vm =>
      have hvIn : v ∈ allViewIds m := assocLookup_some_mem_keys m.views v vm hV
      have hLt := length_lt_of_nodup_sub_fresh visited (allViewIds m) v hNd hSub hvIn hvNot
      have hEq : (allViewIds m).length = m.views.length := by simp [allViewIds, assocKeys]
      omega
  | succ b ih =>
    intro f1 f2 v kOpt visited hNd hvNot hSub hB hf1 hf2
    cases hV : assocLookup m.views v with
    | none => cases f1 <;> cases f2 <;> simp [resolveViewAux, hV]
    | some vm =>
      have hvIn : v ∈ allViewIds m := assocLookup_some_mem_keys m.views v vm hV
      have hLt := length_lt_of_nodup_sub_fresh visited (allViewIds m) v hNd hSub hvIn hvNot
      have hEq : (allViewIds m).length = m.views.length := by simp [allViewIds, assocKeys]
      cases f1 with
      | zero => omega
      | succ n1 =>
        cases f2 with
        | zero => omega
        | succ n2 =>
          unfold resolveViewAux
          rw [hV]; dsimp
          split
          · rfl
          · split
            · rfl
            · rfl
            · have hNd' : (v :: visited).Nodup := List.nodup_cons.mpr ⟨hvNot, hNd⟩
              have hSub' : ∀ z, z ∈ v :: visited → z ∈ allViewIds m := by
                intro z hz
                simp only [List.mem_cons] at hz
                cases hz with
                | inl hEqz => subst hEqz; exact hvIn
                | inr hm => exact hSub z hm
              have hB' : m.views.length - (v :: visited).length ≤ b := by
                simp only [List.length_cons]; omega
              have hn1 : m.views.length - (v :: visited).length ≤ n1 := by
                simp only [List.length_cons]; omega
              have hn2 : m.views.length - (v :: visited).length ≤ n2 := by
                simp only [List.length_cons]; omega
              have hWalk : ∀ (edges : List (ViewId × EdgeBind)) (diags : List ResolveDiag),
                  walkResolveEdges (fun u bind =>
                    let upPref : Option Nat := match bind with | .pin k => some k | .track ch => lookupPubChan m τ actor u ch
                    resolveViewAux n1 m τ actor u sym upPref (v :: visited)) v (v :: visited) edges diags =
                  walkResolveEdges (fun u bind =>
                    let upPref : Option Nat := match bind with | .pin k => some k | .track ch => lookupPubChan m τ actor u ch
                    resolveViewAux n2 m τ actor u sym upPref (v :: visited)) v (v :: visited) edges diags := by
                intro edges
                induction edges with
                | nil => intro _; rfl
                | cons ub rest ihE =>
                  intro diags
                  rcases ub with ⟨u, bind⟩
                  simp only [walkResolveEdges]
                  split
                  · exact ihE _
                  · rename_i hNotMem
                    have huNot : u ∉ v :: visited := fun hm => hNotMem ((memB_iff u (v :: visited)).mpr hm)
                    rw [ih n1 n2 u _ (v :: visited) hNd' huNot hSub' hB' hn1 hn2]
                    cases resolveViewAux n2 m τ actor u sym _ (v :: visited) with
                    | found _ _ => rfl
                    | unauthorized => exact ihE _
                    | notFound _ => exact ihE _
              exact hWalk _ []

/-- Real step-linked K-hop forwarding trace (`ExtAct.forwardAsk` or `AgentAction.forwardAsk`
    at every hop — ZERO assumed equality constructors!). -/
inductive StepForwardTrace : World → (ChanId × AskId) → World → (ChanId × AskId) → Nat → Prop where
  | base (W : World) (c : ChanId) (a : AskId) (ask : AskRecord) :
      (assocKeys W.logs.inLogs).Nodup →
      assocLookup (fold W.F W.logs).asks (c, a) = some ask →
      StepForwardTrace W (c, a) W (c, a) 0
  | extHop {W0 W1 W2 : World} {src : ChanId × AskId} {c1 a1 c2 a2 : _} {k : Nat}
      {sid : SessId} {vis : Visibility} {aReq : TaskReq} {allocs : List (WatchId × Nat)} :
      StepForwardTrace W0 src W1 (c1, a1) k →
      step W1 (.ext (.forwardAsk sid c1 a1 c2 a2 vis aReq allocs)) W2 →
      StepForwardTrace W0 src W2 (c2, a2) (k + 1)
  | autoHop {W0 W1 W2 : World} {src : ChanId × AskId} {c1 a1 c2 a2 : _} {k : Nat}
      {idx : Nat} {vis : Visibility} {aReq : TaskReq} {allocs : List (WatchId × Nat)} :
      StepForwardTrace W0 src W1 (c1, a1) k →
      step W1 (.auto (.execReactAgent idx (.forwardAsk c1 a1 c2 a2 vis aReq) allocs)) W2 →
      StepForwardTrace W0 src W2 (c2, a2) (k + 1)

theorem step_extForwardAsk_preserves_ask {W W' : World} {sid : SessId}
    {cSrc : ChanId} {srcId : AskId} {cDst : ChanId} {dstId : AskId}
    {vis : Visibility} {aReq : TaskReq} {allocs : List (WatchId × Nat)}
    (hNd : (assocKeys W.logs.inLogs).Nodup)
    (hStep : step W (.ext (.forwardAsk sid cSrc srcId cDst dstId vis aReq allocs)) W') :
    (assocKeys W'.logs.inLogs).Nodup ∧
    ∃ orig fwd,
      assocLookup (fold W.F W.logs).asks (cSrc, srcId) = some orig ∧
      assocLookup (fold W'.F W'.logs).asks (cDst, dstId) = some fwd ∧
      fwd.requester = orig.requester ∧
      fwd.req = orig.req ∧
      fwd.payload = orig.payload ∧
      fwd.parentRef = some (cSrc, srcId) ∧
      visLeq fwd.vis orig.vis = true := by
  have hNd' := step_preserves_inLogs_nodup hNd hStep
  dsimp only [step, execStep, execExtAct] at hStep
  by_cases hEqC : cSrc = cDst
  · simp [hEqC] at hStep
  · simp only [hEqC, ↓reduceIte] at hStep
    cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rw [hSess] at hStep; cases hStep
    | some pm =>
      rw [hSess] at hStep; dsimp only at hStep
      cases hSrcC : assocLookup (fold W.F W.logs).chans cSrc with
      | none => rw [hSrcC] at hStep; cases hStep
      | some srcCm =>
        rw [hSrcC] at hStep; dsimp only at hStep
        cases hOrig : assocLookup (fold W.F W.logs).asks (cSrc, srcId) with
        | none => rw [hOrig] at hStep; cases hStep
        | some orig =>
          rw [hOrig] at hStep; dsimp only at hStep
          cases hDstC : assocLookup (fold W.F W.logs).chans cDst with
          | none => rw [hDstC] at hStep; cases hStep
          | some dstCm =>
            rw [hDstC] at hStep; dsimp only at hStep
            split at hStep
            · cases hStep
            · split at hStep
              · cases hStep
              · split at hStep
                · cases hStep
                · split at hStep
                  · cases hStep
                  · rename_i hVis
                    split at hStep
                    · cases hStep
                    · split at hStep
                      · cases hStep
                      · split at hStep
                        · cases hStep
                        · split at hStep
                          · cases hStep
                          · cases hRe : buildReactEnvs (fold W.F W.logs) [(WatchTarget.watchChan cDst, dstId.id)]
                                (scopeFuelBudget (fold W.F W.logs) dstCm.targetScope) allocs with
                            | none => rw [hRe] at hStep; cases hStep
                            | some newReacts =>
                              rw [hRe] at hStep; cases hStep
                              have hVisT : visLeq vis orig.vis = true := by
                                cases hv : visLeq vis orig.vis <;> simp_all
                              let fwd : AskRecord :=
                                { askId := dstId, chan := cDst, requester := orig.requester,
                                  prov := { root := .human pm.1, chain := [] },
                                  vis := vis, req := orig.req, payload := orig.payload,
                                  parentRef := some (cSrc, srcId), status := .openAsk }
                              have hPost := fold_appendChan_submitAsk_lookup W.F W.logs cDst fwd hNd
                              exact ⟨hNd', orig, fwd, rfl, hPost, rfl, rfl, rfl, rfl, hVisT⟩

theorem step_autoForwardAsk_preserves_ask {W W' : World} {idx : Nat}
    {cSrc : ChanId} {srcId : AskId} {cDst : ChanId} {dstId : AskId}
    {vis : Visibility} {aReq : TaskReq} {allocs : List (WatchId × Nat)}
    (hNd : (assocKeys W.logs.inLogs).Nodup)
    (hStep : step W (.auto (.execReactAgent idx (.forwardAsk cSrc srcId cDst dstId vis aReq) allocs)) W') :
    (assocKeys W'.logs.inLogs).Nodup ∧
    ∃ orig fwd,
      assocLookup (fold W.F W.logs).asks (cSrc, srcId) = some orig ∧
      assocLookup (fold W'.F W'.logs).asks (cDst, dstId) = some fwd ∧
      fwd.requester = orig.requester ∧
      fwd.req = orig.req ∧
      fwd.payload = orig.payload ∧
      fwd.parentRef = some (cSrc, srcId) ∧
      visLeq fwd.vis orig.vis = true := by
  have hNd' := step_preserves_inLogs_nodup hNd hStep
  dsimp only [step, execStep, execAutoAct] at hStep
  cases hGet : W.qReact[idx]? with
  | none => rw [hGet] at hStep; cases hStep
  | some env =>
    rw [hGet] at hStep; dsimp only at hStep
    split at hStep
    · cases hStep
    · cases hAuth : reactEnvAuthorized (fold W.F W.logs) W.tau env with
      | none => rw [hAuth] at hStep; cases hStep
      | some res =>
        rcases res with ⟨root, effR, chain⟩
        rw [hAuth] at hStep; dsimp only at hStep
        cases hAct : execAgentAction W (fold W.F W.logs) env.agentId env.agentDelId root effR chain
            (.forwardAsk cSrc srcId cDst dstId vis aReq) with
        | none => rw [hAct] at hStep; cases hStep
        | some resAct =>
          rcases resAct with ⟨l1, tgts, obs'⟩
          rw [hAct] at hStep; dsimp only at hStep
          cases hRe : buildReactEnvs (fold W.F (appendAuthEvent l1 (.recordDelUse chain))) tgts (env.fuel - 1) allocs with
          | none => rw [hRe] at hStep; cases hStep
          | some newReacts =>
            rw [hRe] at hStep; cases hStep
            dsimp only [execAgentAction] at hAct
            by_cases hEqC : cSrc = cDst
            · simp [hEqC] at hAct
            · simp only [hEqC, ↓reduceIte] at hAct
              cases hSrcC : assocLookup (fold W.F W.logs).chans cSrc with
              | none => rw [hSrcC] at hAct; cases hAct
              | some srcCm =>
                cases hOrig : assocLookup (fold W.F W.logs).asks (cSrc, srcId) with
                | none => rw [hSrcC, hOrig] at hAct; cases hAct
                | some orig =>
                  cases hDstC : assocLookup (fold W.F W.logs).chans cDst with
                  | none => rw [hSrcC, hOrig, hDstC] at hAct; cases hAct
                  | some dstCm =>
                    rw [hSrcC, hOrig, hDstC] at hAct; dsimp only at hAct
                    split at hAct
                    · cases hAct
                    · split at hAct
                      · cases hAct
                      · split at hAct
                        · cases hAct
                        · split at hAct
                          · cases hAct
                          · rename_i hVis
                            split at hAct
                            · cases hAct
                            · split at hAct
                              · cases hAct
                              · split at hAct
                                · cases hAct
                                · split at hAct
                                  · cases hAct
                                  · split at hAct
                                    · cases hAct
                                    · injection hAct with hEq; injection hEq with hL1 _
                                      subst hL1
                                      have hVisT : visLeq vis orig.vis = true := by
                                        cases hv : visLeq vis orig.vis <;> simp_all
                                      let fwd : AskRecord :=
                                        { askId := dstId, chan := cDst, requester := orig.requester,
                                          prov := { root := .human root, chain := chain },
                                          vis := vis, req := orig.req, payload := orig.payload,
                                          parentRef := some (cSrc, srcId), status := .openAsk }
                                      have hPost := fold_appendChan_submitAsk_lookup W.F
                                        (appendAuthEvent W.logs (.recordDelUse chain)) cDst fwd hNd
                                      exact ⟨hNd', orig, fwd, rfl, hPost, rfl, rfl, rfl, rfl, hVisT⟩

theorem stepForwardTrace_preserves_root_req_vis {W0 WK : World} {src dst : ChanId × AskId} {K : Nat}
    (ht : StepForwardTrace W0 src WK dst K) :
    Reachable W0 WK ∧
    (assocKeys WK.logs.inLogs).Nodup ∧
    ∃ askSrc askDst,
      assocLookup (fold W0.F W0.logs).asks src = some askSrc ∧
      assocLookup (fold WK.F WK.logs).asks dst = some askDst ∧
      askDst.requester = askSrc.requester ∧
      askDst.req = askSrc.req ∧
      askDst.payload = askSrc.payload ∧
      visLeq askDst.vis askSrc.vis = true := by
  induction ht with
  | base c a ask hNd hA =>
    exact ⟨.refl _, hNd, ask, ask, hA, hA, rfl, rfl, rfl, by simp [visLeq]⟩
  | extHop _ hStep ih =>
    rcases ih with ⟨hR, hNd1, askSrc, ask1, hSrc, hA1, hReq, hTReq, hPay, hVis⟩
    rcases step_extForwardAsk_preserves_ask hNd1 hStep with
      ⟨hNd2, orig, fwd, hOrig, hFwd, hReq2, hTReq2, hPay2, _, hVis2⟩
    rw [hA1] at hOrig; cases hOrig
    exact ⟨.tail hR hStep, hNd2, askSrc, fwd, hSrc, hFwd,
      hReq2.trans hReq, hTReq2.trans hTReq, hPay2.trans hPay, visLeq_trans hVis2 hVis⟩
  | autoHop _ hStep ih =>
    rcases ih with ⟨hR, hNd1, askSrc, ask1, hSrc, hA1, hReq, hTReq, hPay, hVis⟩
    rcases step_autoForwardAsk_preserves_ask hNd1 hStep with
      ⟨hNd2, orig, fwd, hOrig, hFwd, hReq2, hTReq2, hPay2, _, hVis2⟩
    rw [hA1] at hOrig; cases hOrig
    exact ⟨.tail hR hStep, hNd2, askSrc, fwd, hSrc, hFwd,
      hReq2.trans hReq, hTReq2.trans hTReq, hPay2.trans hPay, visLeq_trans hVis2 hVis⟩

theorem Safe_KDeepComposition_CycleTermination_And_NoLaundering :
    -- 1. Fuel adequacy: resolveView terminates strictly by visited cycle-cut in ≤ |views| hops
    (∀ m τ actor v sym kOpt extraFuel,
      resolveView m τ actor v sym kOpt =
      resolveViewAux (m.views.length + extraFuel) m τ actor v sym kOpt []) ∧
    -- 2. Cycle-cutting emits .cycleCut and continues scanning remaining edges
    (∀ stepFn v visited' u bind rest diags,
      u ∈ visited' →
      walkResolveEdges stepFn v visited' ((u, bind) :: rest) diags =
      walkResolveEdges stepFn v visited' rest (diags ++ [.cycleCut v u])) ∧
    -- 3. Unauthorized-edge skipping emits .unauthEdge and continues
    (∀ stepFn v visited' u bind rest diags,
      u ∉ visited' →
      stepFn u bind = .unauthorized →
      walkResolveEdges stepFn v visited' ((u, bind) :: rest) diags =
      walkResolveEdges stepFn v visited' rest (diags ++ [.unauthEdge u])) ∧
    -- 4. ForwardAsk refuses req tampering (human & agent)
    ((∀ W sid cSrc srcId cDst dstId vis aReq allocs orig,
        assocLookup (fold W.F W.logs).asks (cSrc, srcId) = some orig →
        aReq ≠ orig.req →
        execStep W (.ext (.forwardAsk sid cSrc srcId cDst dstId vis aReq allocs)) = none) ∧
     (∀ W idx cSrc srcId cDst dstId vis aReq allocs orig,
        assocLookup (fold W.F W.logs).asks (cSrc, srcId) = some orig →
        aReq ≠ orig.req →
        execStep W (.auto (.execReactAgent idx (.forwardAsk cSrc srcId cDst dstId vis aReq) allocs)) = none)) ∧
    -- 5. Real step-linked arbitrary-K forward trace preserves requester, req, payload, & visLeq!
    (∀ W0 WK src dst K, StepForwardTrace W0 src WK dst K →
      Reachable W0 WK ∧
      ∃ askSrc askDst,
        assocLookup (fold W0.F W0.logs).asks src = some askSrc ∧
        assocLookup (fold WK.F WK.logs).asks dst = some askDst ∧
        askDst.requester = askSrc.requester ∧
        askDst.req = askSrc.req ∧
        askDst.payload = askSrc.payload ∧
        visLeq askDst.vis askSrc.vis = true) ∧
    -- 6. No transitive scope laundering on CommitPromotion
    (∀ W W' sid c sT propId bundle allocs,
      step W (.ext (.commitPromotion sid c sT propId bundle allocs)) W' →
      ∃ scpT, streamScope (fold W.F W.logs) sT = some scpT ∧
        depsClosedForTarget (fold W.F W.logs) scpT (bundleRevs bundle) = true) := by
  refine ⟨?_, ?_, ?_, ⟨?_, ?_⟩, ?_, ?_⟩
  · intro m τ actor v sym kOpt extraFuel
    unfold resolveView
    exact resolveView_fuel_independent_exact m τ actor sym m.views.length
      m.views.length (m.views.length + extraFuel) v kOpt []
      List.nodup_nil (by simp) (by intro z hz; cases hz)
      (by simp) (by simp) (by simp)
  · intro stepFn v visited' u bind rest diags huMem
    simp [walkResolveEdges, (memB_iff u visited').mpr huMem]
  · intro stepFn v visited' u bind rest diags huNot hUnauth
    have hMb : memB u visited' = false := by
      cases hb : memB u visited' with
      | false => rfl
      | true => exfalso; exact huNot ((memB_iff u visited').mp hb)
    simp [walkResolveEdges, hMb, hUnauth]
  · intro W sid cSrc srcId cDst dstId vis aReq allocs orig hOrig hNe
    dsimp only [execStep, execExtAct]
    by_cases hEqC : cSrc = cDst
    · simp [hEqC]
    · simp only [hEqC, ↓reduceIte]
      cases activeHumanSession (fold W.F W.logs) W.tau sid with
      | none => rfl
      | some _ =>
        cases assocLookup (fold W.F W.logs).chans cSrc with
        | none => rfl
        | some _ =>
          rw [hOrig]; dsimp only
          cases assocLookup (fold W.F W.logs).chans cDst with
          | none => rfl
          | some _ =>
            dsimp only
            split
            · rfl
            · split
              · rfl
              · simp
  · intro W idx cSrc srcId cDst dstId vis aReq allocs orig hOrig hNe
    dsimp only [execStep, execAutoAct]
    cases W.qReact[idx]? with
    | none => rfl
    | some env =>
      dsimp only
      split
      · rfl
      · cases reactEnvAuthorized (fold W.F W.logs) W.tau env with
        | none => rfl
        | some res =>
          rcases res with ⟨root, effR, chain⟩
          have hActNone : execAgentAction W (fold W.F W.logs) env.agentId env.agentDelId root effR chain
              (.forwardAsk cSrc srcId cDst dstId vis aReq) = none := by
            dsimp only [execAgentAction]
            by_cases hEqC : cSrc = cDst
            · simp [hEqC]
            · simp only [hEqC, ↓reduceIte]
              cases assocLookup (fold W.F W.logs).chans cSrc with
              | none => rfl
              | some _ =>
                rw [hOrig]
                cases assocLookup (fold W.F W.logs).chans cDst with
                | none => rfl
                | some _ =>
                  dsimp only
                  split
                  · rfl
                  · split
                    · rfl
                    · simp
          dsimp only; rw [hActNone]
  · intro W0 WK src dst K ht
    rcases stepForwardTrace_preserves_root_req_vis ht with ⟨hR, _, rest⟩
    exact ⟨hR, rest⟩
  · intro W W' sid c sT propId bundle allocs h
    rcases Safe_TOCTOUFree_And_DepClosedPromotion.1 W W' sid c sT propId bundle allocs h with
      ⟨_, _, scpT, _, _, _, _, hScp, _, _, _, _, _, _, _, _, hClosed, _, _, _⟩
    exact ⟨scpT, hScp, hClosed⟩

/-! ### Constructive Arbitrary-`K` Reachability from Genesis `Falsify.W0` (`#30` §3 #3) -/

private def kBundle (j : Nat) : BundleIds :=
  { str := ⟨1000 + j⟩, scp := ⟨1000 + j⟩, vw := ⟨1000 + j⟩, ch := ⟨1000 + j⟩ }

private def kInitEv (j : Nat) : WriteEvent :=
  { seq := 0
    prov := { root := .human Falsify.hM1, chain := [] }
    payload := .initBundle ⟨1000 + j⟩ Falsify.hM1 .pub ⟨1000 + j⟩
                 (if j = 0 then [] else [(⟨1000 + (j - 1)⟩, .track stableChan)])
                 ⟨1000 + j⟩ [Falsify.hM1] defaultPromoGovPersonal 4 4 none }

private def kPubEv : WriteEvent :=
  { seq := 1
    prov := { root := .human Falsify.hM1, chain := [] }
    payload := .publishRev ⟨1000⟩ (.doc (.nat 0)) [] true (some ⟨1⟩) }

private def kBaseActs : List Act :=
  [ Falsify.loginAct Falsify.hM1 1
  , .ext (.createBundle ⟨1⟩ (kBundle 0) .pub [] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨1⟩ (kBundle 0).str ⟨1000⟩ (.doc (.nat 0)) [] (some ⟨1⟩) []) ]

private def kBaseWorld : World :=
  (Falsify.runActs Falsify.W0 kBaseActs).getD Falsify.W0

private theorem kBaseRun_eq : Falsify.runActs Falsify.W0 kBaseActs = some kBaseWorld := rfl

private theorem fold_inLogs_empty (cs : List (ChanId × List ChanEvent)) (m : MatState)
    (hEmpty : ∀ c evs, (c, evs) ∈ cs → evs = []) :
    cs.foldl (fun acc kv => kv.2.foldl (applyChanEvent kv.1) acc) m = m := by
  induction cs generalizing m with
  | nil => rfl
  | cons ce rest ih =>
    rcases ce with ⟨c, evs⟩
    have hE : evs = [] := hEmpty c evs List.mem_cons_self
    subst hE
    simp only [List.foldl_cons, List.foldl_nil]
    exact ih m (fun c' evs' hm => hEmpty c' evs' (List.mem_cons_of_mem _ hm))

private theorem kChain_step_fold_eq (F : FloorConfig) (logs : Logs) (id : Nat)
    (ev : WriteEvent)
    (hFreshW : assocLookup logs.writeLogs ⟨id⟩ = none)
    (hFreshC : assocLookup logs.inLogs ⟨id⟩ = none)
    (hEmptyIn : ∀ c evs, (c, evs) ∈ logs.inLogs → evs = [])
    (hEscEmpty : logs.escLog = []) :
    let logs' : Logs :=
      { logs with
        writeLogs := assocSet logs.writeLogs ⟨id⟩ [ev]
        inLogs := assocSet logs.inLogs ⟨id⟩ [] }
    fold F logs' =
    { applyWriteEvent ⟨id⟩ (fold F logs) ev with rawWriteLogs := logs'.writeLogs } := by
  intro logs'
  have hWApp : assocSet logs.writeLogs ⟨id⟩ [ev] = logs.writeLogs ++ [(⟨id⟩, [ev])] :=
    assocSet_eq_append_of_none logs.writeLogs ⟨id⟩ [ev] hFreshW
  have hCApp : assocSet logs.inLogs ⟨id⟩ [] = logs.inLogs ++ [(⟨id⟩, [])] :=
    assocSet_eq_append_of_none logs.inLogs ⟨id⟩ [] hFreshC
  have hEmptyIn' : ∀ c evs, (c, evs) ∈ logs'.inLogs → evs = [] := by
    intro c evs hm
    dsimp only [logs'] at hm
    rw [hCApp, List.mem_append, List.mem_singleton] at hm
    cases hm with
    | inl h1 => exact hEmptyIn c evs h1
    | inr h2 => cases h2; rfl
  have hAuthFold : ∀ (evs : List AuthEvent) (m1 m2 : MatState),
      SameExceptRaw m1 m2 → SameExceptRaw (evs.foldl applyAuthEvent m1) (evs.foldl applyAuthEvent m2) := by
    intro evs; induction evs with
    | nil => intro _ _ h; exact h
    | cons e r ih => intro m1 m2 h; exact ih _ _ (applyAuthEvent_sameExceptRaw h e)
  have hWrite1 : ∀ (s' : StreamId) (evs : List WriteEvent) (m1 m2 : MatState),
      SameExceptRaw m1 m2 → SameExceptRaw (evs.foldl (applyWriteEvent s') m1) (evs.foldl (applyWriteEvent s') m2) := by
    intro s' evs; induction evs with
    | nil => intro _ _ h; exact h
    | cons e r ih => intro m1 m2 h; exact ih _ _ (applyWriteEvent_sameExceptRaw s' h e)
  have hWriteAll : ∀ (ws : List (StreamId × List WriteEvent)) (m1 m2 : MatState),
      SameExceptRaw m1 m2 →
      SameExceptRaw
        (ws.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m1)
        (ws.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m2) := by
    intro ws; induction ws with
    | nil => intro _ _ h; exact h
    | cons se r ih => intro m1 m2 h; exact ih _ _ (hWrite1 se.1 se.2 m1 m2 h)
  have hRaw' := rawWriteLogs_of_fold F logs'
  have hM1 := hAuthFold logs.authLog (initMatState F logs.writeLogs) (initMatState F logs'.writeLogs) rfl
  have hM2 := hWriteAll logs.writeLogs _ _ hM1
  have hM2Step := applyWriteEvent_sameExceptRaw ⟨id⟩ hM2 ev
  unfold fold at hRaw' ⊢
  dsimp only [logs'] at hRaw' ⊢
  rw [fold_inLogs_empty (assocSet logs.inLogs ⟨id⟩ []) _ hEmptyIn'] at hRaw'
  rw [fold_inLogs_empty logs.inLogs _ hEmptyIn,
      fold_inLogs_empty (assocSet logs.inLogs ⟨id⟩ []) _ hEmptyIn', hEscEmpty]
  rw [hWApp, List.foldl_append, List.foldl_cons, List.foldl_nil, List.foldl_cons, List.foldl_nil] at hRaw' ⊢
  have hSame : SameExceptRaw
      (applyWriteEvent ⟨id⟩ ({ logs.writeLogs.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
        (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs)) with escalations := [] }) ev)
      ({ applyWriteEvent ⟨id⟩ (logs.writeLogs.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
        (logs.authLog.foldl applyAuthEvent (initMatState F (logs.writeLogs ++ [(⟨id⟩, [ev])])))) ev with escalations := [] }) := by
    have hEscEq : (logs.writeLogs.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
        (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs))).escalations = [] := by
      have hA : ∀ (evs : List AuthEvent) (m : MatState), (evs.foldl applyAuthEvent m).escalations = m.escalations := by
        intro evs; induction evs with
        | nil => intro _; rfl
        | cons e r ih =>
          intro m; simp only [List.foldl_cons]
          have h1 : (applyAuthEvent m e).escalations = m.escalations := by
            cases e <;> simp [applyAuthEvent] <;> repeat (first | rfl | split)
          exact (ih _).trans h1
      have hW1 : ∀ (s' : StreamId) (evs : List WriteEvent) (m : MatState),
          (evs.foldl (applyWriteEvent s') m).escalations = m.escalations := by
        intro s' evs; induction evs with
        | nil => intro _; rfl
        | cons e r ih =>
          intro m; simp only [List.foldl_cons]
          have h1 : (applyWriteEvent s' m e).escalations = m.escalations := by
            cases hp : e.payload <;> simp only [applyWriteEvent, hp] <;> repeat (first | rfl | split)
          exact (ih _).trans h1
      have hW : ∀ (ws : List (StreamId × List WriteEvent)) (m : MatState),
          (ws.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc) m).escalations = m.escalations := by
        intro ws; induction ws with
        | nil => intro _; rfl
        | cons se r ih => intro m; simp only [List.foldl_cons]; exact (ih _).trans (hW1 se.1 se.2 m)
      rw [hW, hA]; rfl
    have h1 : { logs.writeLogs.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
        (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs)) with escalations := [] } =
        logs.writeLogs.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
        (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs)) := by
      cases mX : logs.writeLogs.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
        (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs))
      rw [mX] at hEscEq; dsimp only at hEscEq; subst hEscEq; rfl
    have h2 : { applyWriteEvent ⟨id⟩ (logs.writeLogs.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
        (logs.authLog.foldl applyAuthEvent (initMatState F (logs.writeLogs ++ [(⟨id⟩, [ev])])))) ev with escalations := [] } =
        applyWriteEvent ⟨id⟩ (logs.writeLogs.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
        (logs.authLog.foldl applyAuthEvent (initMatState F (logs.writeLogs ++ [(⟨id⟩, [ev])])))) ev := by
      have hE2 : (applyWriteEvent ⟨id⟩ (logs.writeLogs.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
          (logs.authLog.foldl applyAuthEvent (initMatState F (logs.writeLogs ++ [(⟨id⟩, [ev])])))) ev).escalations = [] := by
        unfold SameExceptRaw at hM2Step
        have hEscM2 := congrArg MatState.escalations hM2Step
        dsimp only [logs'] at hEscM2
        rw [hWApp] at hEscM2
        have hEvEsc : (applyWriteEvent ⟨id⟩ (logs.writeLogs.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
            (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs))) ev).escalations = [] := by
          have hEvStep : (applyWriteEvent ⟨id⟩ (logs.writeLogs.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
              (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs))) ev).escalations =
              (logs.writeLogs.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
              (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs))).escalations := by
            cases hp : ev.payload <;> simp only [applyWriteEvent, hp] <;> repeat (first | rfl | split)
          rw [hEvStep, hEscEq]
        rw [← hEscM2, hEvEsc]
      cases mY : applyWriteEvent ⟨id⟩ (logs.writeLogs.foldl (fun acc x => x.2.foldl (applyWriteEvent x.1) acc)
        (logs.authLog.foldl applyAuthEvent (initMatState F (logs.writeLogs ++ [(⟨id⟩, [ev])])))) ev
      rw [mY] at hE2; dsimp only at hE2; subst hE2; rfl
    rw [h1, h2]
    simpa [logs', hWApp] using hM2Step
  unfold SameExceptRaw at hSame
  rw [hRaw'] at hSame
  exact hSame.symm

private def kChainWorldInv (k : Nat) (W : World) : Prop :=
  let m := fold W.F W.logs
  W.F = Falsify.testFloor ∧
  W.tau = 0 ∧
  W.logs.escLog = [] ∧
  (∀ c evs, (c, evs) ∈ W.logs.inLogs → evs = []) ∧
  activeHumanSession m 0 ⟨1⟩ = some (Falsify.hM1, some ⟨10⟩) ∧
  m.views.length ≥ k + 1 ∧
  (∀ id, id ≥ 1000 + k + 1 →
    assocLookup m.streams ⟨id⟩ = none ∧
    assocLookup m.scopes ⟨id⟩ = none ∧
    assocLookup m.views ⟨id⟩ = none ∧
    assocLookup m.chans ⟨id⟩ = none ∧
    assocLookup W.logs.writeLogs ⟨id⟩ = none ∧
    assocLookup W.logs.inLogs ⟨id⟩ = none) ∧
  (∀ j, j ≤ k →
    assocLookup m.views ⟨1000 + j⟩ = some { viewId := ⟨1000 + j⟩, localStream := ⟨1000 + j⟩, scopeId := ⟨1000 + j⟩ } ∧
    assocLookup m.streams ⟨1000 + j⟩ = some { streamId := ⟨1000 + j⟩, scopeId := ⟨1000 + j⟩ } ∧
    (∃ sc, assocLookup m.scopes ⟨1000 + j⟩ = some sc ∧ sc.vis = .pub) ∧
    assocLookup m.rawWriteLogs ⟨1000 + j⟩ = some (if j = 0 then [kInitEv 0, kPubEv] else [kInitEv j])) ∧
  (∃ a, a ∈ (assocLookup m.revAnchors ⟨1000⟩).getD [] ∧ a.committedPub = true)

private theorem assocLookup_none_of_all_le {α β : Type} [DecidableEq α]
    (keyId : α → Nat) (m : List (α × β)) (bound : Nat) (k : α)
    (hAll : m.all (fun kv => decide (keyId kv.1 ≤ bound)) = true)
    (hGt : keyId k > bound) :
    assocLookup m k = none := by
  induction m with
  | nil => rfl
  | cons kv rest ih =>
    rcases kv with ⟨k', v'⟩
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at hAll
    have hNe : k' ≠ k := by intro hEq; subst hEq; omega
    simp only [assocLookup, hNe, ↓reduceIte]
    exact ih hAll.2

private theorem kBaseWorld_inLogs_empty_all :
    kBaseWorld.logs.inLogs.all (fun kv => kv.2.isEmpty) = true := rfl
private theorem kBaseWorld_streams_le :
    (fold kBaseWorld.F kBaseWorld.logs).streams.all (fun kv => decide (kv.1.id ≤ 1000)) = true := rfl
private theorem kBaseWorld_scopes_le :
    (fold kBaseWorld.F kBaseWorld.logs).scopes.all (fun kv => decide (kv.1.id ≤ 1000)) = true := rfl
private theorem kBaseWorld_views_le :
    (fold kBaseWorld.F kBaseWorld.logs).views.all (fun kv => decide (kv.1.id ≤ 1000)) = true := rfl
private theorem kBaseWorld_chans_le :
    (fold kBaseWorld.F kBaseWorld.logs).chans.all (fun kv => decide (kv.1.id ≤ 1000)) = true := rfl
private theorem kBaseWorld_writeLogs_le :
    kBaseWorld.logs.writeLogs.all (fun kv => decide (kv.1.id ≤ 1000)) = true := rfl
private theorem kBaseWorld_inLogs_le :
    kBaseWorld.logs.inLogs.all (fun kv => decide (kv.1.id ≤ 1000)) = true := rfl

private theorem kChainWorld_reachable :
    ∀ K : Nat, ∃ W, Reachable Falsify.W0 W ∧ kChainWorldInv K W := by
  intro K
  induction K with
  | zero =>
    refine ⟨kBaseWorld, runActs_reachable Falsify.W0 kBaseWorld kBaseActs kBaseRun_eq, ?_⟩
    refine ⟨rfl, rfl, rfl, ?_, rfl, ?_, ?_, ?_, ?_⟩
    · intro c evs hm
      have hAll := List.all_eq_true.mp kBaseWorld_inLogs_empty_all (c, evs) hm
      cases evs with
      | nil => rfl
      | cons _ _ => simp at hAll
    · decide
    · intro id hGe
      have hGt : id > 1000 := by omega
      exact ⟨assocLookup_none_of_all_le StreamId.id _ 1000 ⟨id⟩ kBaseWorld_streams_le hGt,
             assocLookup_none_of_all_le ScopeId.id _ 1000 ⟨id⟩ kBaseWorld_scopes_le hGt,
             assocLookup_none_of_all_le ViewId.id _ 1000 ⟨id⟩ kBaseWorld_views_le hGt,
             assocLookup_none_of_all_le ChanId.id _ 1000 ⟨id⟩ kBaseWorld_chans_le hGt,
             assocLookup_none_of_all_le StreamId.id _ 1000 ⟨id⟩ kBaseWorld_writeLogs_le hGt,
             assocLookup_none_of_all_le ChanId.id _ 1000 ⟨id⟩ kBaseWorld_inLogs_le hGt⟩
    · intro j hj
      have hj0 : j = 0 := by omega
      subst hj0
      refine ⟨rfl, rfl, ?_, rfl⟩
      exact ⟨_, rfl, rfl⟩
    · exact ⟨{ stream := ⟨1000⟩, seq := 1, scope := ⟨1000⟩, committedPub := true }, by decide, rfl⟩
  | succ k ih =>
    rcases ih with ⟨W, hReach, hF, hTau, hEsc, hInEmpty, hSess, hVLen, hFresh, hPrev, hAnc⟩
    let nextId : Nat := 1000 + (k + 1)
    have hFr := hFresh nextId (by omega)
    rcases hFr with ⟨hFrS, hFrSc, hFrV, hFrC, hFrW, hFrIn⟩
    let act : Act := .ext (.createBundle ⟨1⟩ (kBundle (k + 1)) .pub
      [(⟨1000 + k⟩, .track stableChan)] defaultPromoGovPersonal 4 4 none)
    let ev : WriteEvent := kInitEv (k + 1)
    let logs' : Logs :=
      { W.logs with
        writeLogs := assocSet W.logs.writeLogs ⟨nextId⟩ [ev]
        inLogs := assocSet W.logs.inLogs ⟨nextId⟩ [] }
    let W' : World := { W with logs := logs' }
    have hStep : step W act W' := by
      have hAllF : (!streamExists (fold W.F W.logs) (kBundle (k + 1)).str &&
                    !scopeExists (fold W.F W.logs) (kBundle (k + 1)).scp &&
                    !viewExists (fold W.F W.logs) (kBundle (k + 1)).vw &&
                    !chanExists (fold W.F W.logs) (kBundle (k + 1)).ch) = true := by
        simp [streamExists, scopeExists, viewExists, chanExists, kBundle, nextId, hFrS, hFrSc, hFrV, hFrC]
      dsimp only [step, execStep, execExtAct, act]
      rw [hTau, hSess]
      simp only [hAllF, Bool.and_true, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
      have hMin4 : min 4 W.F.B_max = 4 := by rw [hF]; rfl
      simp [W', logs', ev, kInitEv, kBundle, nextId, hMin4, hTau]
    have hFold' : fold W'.F W'.logs =
        { applyWriteEvent ⟨nextId⟩ (fold W.F W.logs) ev with rawWriteLogs := logs'.writeLogs } :=
      kChain_step_fold_eq W.F W.logs nextId ev hFrW hFrIn hInEmpty hEsc
    have hAppEv : applyWriteEvent ⟨nextId⟩ (fold W.F W.logs) ev =
        { fold W.F W.logs with
          scopes := assocSet (fold W.F W.logs).scopes ⟨nextId⟩
            { scopeId := ⟨nextId⟩, controlStream := ⟨nextId⟩, vis := .pub,
              stewards := [Falsify.hM1], adminLoginMethods := none,
              readGrants := [], groupMembers := [],
              quotaPolicy := defaultQuotaPolicy 4, promoGov := defaultPromoGovPersonal,
              extGrantPolicy := defaultExtGrantPolicy, fuelBudget := 4,
              enrollPolicy := defaultEnrollPolicy }
          streams := assocSet (fold W.F W.logs).streams ⟨nextId⟩ { streamId := ⟨nextId⟩, scopeId := ⟨nextId⟩ }
          views := assocSet (fold W.F W.logs).views ⟨nextId⟩ { viewId := ⟨nextId⟩, localStream := ⟨nextId⟩, scopeId := ⟨nextId⟩ }
          chans := assocSet (fold W.F W.logs).chans ⟨nextId⟩ { chanId := ⟨nextId⟩, targetScope := ⟨nextId⟩, targetStream := ⟨nextId⟩ } } := by
      rfl
    rw [hAppEv] at hFold'
    refine ⟨W', .tail hReach hStep, hF, hTau, hEsc, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · intro c evs hm
      dsimp only [W', logs'] at hm
      rw [assocSet_eq_append_of_none W.logs.inLogs ⟨nextId⟩ [] hFrIn, List.mem_append, List.mem_singleton] at hm
      cases hm with
      | inl h1 => exact hInEmpty c evs h1
      | inr h2 => cases h2; rfl
    · rw [hFold']; exact hSess
    · rw [hFold']
      dsimp only
      rw [assocSet_eq_append_of_none (fold W.F W.logs).views ⟨nextId⟩ _ hFrV, List.length_append]
      simp only [List.length_singleton]; omega
    · intro id hGe
      have hNe : nextId ≠ id := by omega
      have hFrId := hFresh id (by omega)
      rw [hFold']
      refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
      · exact (assocLookup_set_other _ (⟨nextId⟩ : StreamId) ⟨id⟩ _ (by intro h; cases h; exact hNe rfl)).trans hFrId.1
      · exact (assocLookup_set_other _ (⟨nextId⟩ : ScopeId) ⟨id⟩ _ (by intro h; cases h; exact hNe rfl)).trans hFrId.2.1
      · exact (assocLookup_set_other _ (⟨nextId⟩ : ViewId) ⟨id⟩ _ (by intro h; cases h; exact hNe rfl)).trans hFrId.2.2.1
      · exact (assocLookup_set_other _ (⟨nextId⟩ : ChanId) ⟨id⟩ _ (by intro h; cases h; exact hNe rfl)).trans hFrId.2.2.2.1
      · exact (assocLookup_set_other _ (⟨nextId⟩ : StreamId) ⟨id⟩ _ (by intro h; cases h; exact hNe rfl)).trans hFrId.2.2.2.2.1
      · exact (assocLookup_set_other _ (⟨nextId⟩ : ChanId) ⟨id⟩ _ (by intro h; cases h; exact hNe rfl)).trans hFrId.2.2.2.2.2
    · intro j hj
      rw [hFold']
      by_cases hjEq : j = k + 1
      · subst hjEq
        refine ⟨?_, ?_, ?_, ?_⟩
        · exact assocLookup_set_same _ _ _
        · exact assocLookup_set_same _ _ _
        · exact ⟨_, assocLookup_set_same _ _ _, rfl⟩
        · dsimp only [logs']
          have hNz : k + 1 ≠ 0 := Nat.add_one_ne_zero k
          simp only [hNz, ↓reduceIte]
          exact assocLookup_set_same _ _ _
      · have hjLe : j ≤ k := by omega
        have hNe : nextId ≠ 1000 + j := by omega
        rcases hPrev j hjLe with ⟨hPv, hPs, ⟨sc, hPsc, hPvis⟩, hPraw⟩
        refine ⟨?_, ?_, ?_, ?_⟩
        · exact (assocLookup_set_other _ (⟨nextId⟩ : ViewId) ⟨1000 + j⟩ _ (by intro h; injection h with hEq; exact hNe hEq)).trans hPv
        · exact (assocLookup_set_other _ (⟨nextId⟩ : StreamId) ⟨1000 + j⟩ _ (by intro h; injection h with hEq; exact hNe hEq)).trans hPs
        · exact ⟨sc, (assocLookup_set_other _ (⟨nextId⟩ : ScopeId) ⟨1000 + j⟩ _ (by intro h; injection h with hEq; exact hNe hEq)).trans hPsc, hPvis⟩
        · dsimp only [logs']
          have hRawW : (fold W.F W.logs).rawWriteLogs = W.logs.writeLogs := rawWriteLogs_of_fold W.F W.logs
          rw [hRawW] at hPraw
          exact (assocLookup_set_other _ (⟨nextId⟩ : StreamId) ⟨1000 + j⟩ _ (by intro h; injection h with hEq; exact hNe hEq)).trans hPraw
    · rw [hFold']; exact hAnc

private theorem kChainWorld_resolveViewAux {K : Nat} {W : World} (hInv : kChainWorldInv K W) (p : HumanId) :
    ∀ j, j ≤ K → ∀ f, j + 1 ≤ f → ∀ visited, (∀ v ∈ visited, v.id > 1000 + j) →
      resolveViewAux f (fold W.F W.logs) W.tau (.hum p) ⟨1000 + j⟩ ⟨1⟩ none visited = .found ⟨1000⟩ [] := by
  rcases hInv with ⟨_, hTau, _, _, _, _, _, hNodes, ⟨aPub, haMem, haPub⟩⟩
  let m := fold W.F W.logs
  have hCanRev : canReadRev m W.tau (.hum p) ⟨1000⟩ = true :=
    committedPub_readable_by_all_humans m W.tau p ⟨1000⟩ aPub haMem haPub
  have hCanScp : ∀ j, j ≤ K → canReadScopeActor m W.tau (.hum p) ⟨1000 + j⟩ = true := by
    intro j hj
    rcases (hNodes j hj).2.2.1 with ⟨sc, hSc, hVis⟩
    unfold canReadScopeActor canReadScopeHuman
    rw [hSc]; simp [hVis, canReadVis]
  have hCanFact : ∀ j, j ≤ K → ∀ sq, canReadFact m W.tau (.hum p) ⟨1000 + j⟩ sq = true := by
    intro j hj sq
    rcases hNodes j hj with ⟨_, hSt, ⟨sc, hSc, hVis⟩, _⟩
    unfold canReadFact canReadFactHuman
    rw [hSt]; dsimp only; rw [hSc]; simp [hVis]
  intro j
  induction j with
  | zero =>
    intro hj f hf visited _
    cases f with
    | zero => omega
    | succ n =>
      rcases hNodes 0 hj with ⟨hV, _, _, hRaw⟩
      have hV' : assocLookup m.views ⟨1000 + 0⟩ =
          some { viewId := ⟨1000 + 0⟩, localStream := ⟨1000 + 0⟩, scopeId := ⟨1000 + 0⟩ } := hV
      have hRaw' : assocLookup m.rawWriteLogs ⟨1000 + 0⟩ = some [kInitEv 0, kPubEv] := hRaw
      change resolveViewAux (n + 1) m W.tau (.hum p) ⟨1000 + 0⟩ ⟨1⟩ none visited = .found ⟨1000⟩ []
      unfold resolveViewAux
      rw [hV']; dsimp only
      rw [hCanScp 0 hj]
      simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, foldStreamPrefix, hRaw', Option.getD_some,
        List.filter_cons, hCanFact 0 hj, List.filter_nil, List.foldl_cons, List.foldl_nil,
        applyPrefixWrite, emptyStreamPrefixState, kInitEv, kPubEv, assocSet, assocLookup, hCanRev]
  | succ i ih =>
    intro hi f hf visited hVis
    cases f with
    | zero => omega
    | succ n =>
      rcases hNodes (i + 1) hi with ⟨hV, _, _, hRaw⟩
      have hiLe : i ≤ K := Nat.le_of_succ_le hi
      have hNz : i + 1 ≠ 0 := Nat.add_one_ne_zero i
      have hV' : assocLookup m.views ⟨1000 + (i + 1)⟩ =
          some { viewId := ⟨1000 + (i + 1)⟩, localStream := ⟨1000 + (i + 1)⟩, scopeId := ⟨1000 + (i + 1)⟩ } := hV
      have hRaw' : assocLookup m.rawWriteLogs ⟨1000 + (i + 1)⟩ = some [kInitEv (i + 1)] := by
        simpa [hNz] using hRaw
      have hNotVis : memB (⟨1000 + i⟩ : ViewId) (⟨1000 + (i + 1)⟩ :: visited) = false := by
        cases hb : memB (⟨1000 + i⟩ : ViewId) (⟨1000 + (i + 1)⟩ :: visited) with
        | false => rfl
        | true =>
          exfalso
          have hm := (memB_iff _ _).mp hb
          simp only [List.mem_cons] at hm
          cases hm with
          | inl hEq => injection hEq with hId; omega
          | inr hm2 => have := hVis ⟨1000 + i⟩ hm2; dsimp at this; omega
      have hPubNone : lookupPubChan m W.tau (.hum p) ⟨1000 + i⟩ stableChan = none := by
        rcases hNodes i hiLe with ⟨hVi, _, _, hRawi⟩
        have hVi' : assocLookup m.views ⟨1000 + i⟩ =
            some { viewId := ⟨1000 + i⟩, localStream := ⟨1000 + i⟩, scopeId := ⟨1000 + i⟩ } := hVi
        have hRawi' : assocLookup m.rawWriteLogs ⟨1000 + i⟩ =
            some (if i = 0 then [kInitEv 0, kPubEv] else [kInitEv i]) := hRawi
        unfold lookupPubChan foldStreamPrefix
        rw [hVi']; dsimp only; rw [hRawi']
        cases i with
        | zero =>
          simp only [↓reduceIte, Option.getD_some, List.filter_cons, hCanFact 0 hiLe, List.filter_nil,
            List.foldl_cons, List.foldl_nil, applyPrefixWrite, emptyStreamPrefixState, kInitEv, kPubEv, assocLookup]
        | succ t =>
          simp only [Nat.add_one_ne_zero, ↓reduceIte, Option.getD_some, List.filter_cons, hCanFact (t + 1) hiLe,
            List.filter_nil, List.foldl_cons, List.foldl_nil, applyPrefixWrite, emptyStreamPrefixState, kInitEv, assocLookup]
      change resolveViewAux (n + 1) m W.tau (.hum p) ⟨1000 + (i + 1)⟩ ⟨1⟩ none visited = .found ⟨1000⟩ []
      unfold resolveViewAux
      rw [hV']; dsimp only
      rw [hCanScp (i + 1) hi]
      simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, foldStreamPrefix, hRaw', Option.getD_some,
        List.filter_cons, hCanFact (i + 1) hi, List.filter_nil, List.foldl_cons, List.foldl_nil,
        applyPrefixWrite, emptyStreamPrefixState, kInitEv, hNz, Nat.add_sub_cancel,
        assocLookup, Option.getD_none, assocSet]
      dsimp only [walkResolveEdges]
      rw [hNotVis]; simp only [Bool.false_eq_true, ↓reduceIte]
      rw [hPubNone]
      have hRec : resolveViewAux n m W.tau (.hum p) ⟨1000 + i⟩ ⟨1⟩ none (⟨1000 + (i + 1)⟩ :: visited) = .found ⟨1000⟩ [] :=
        ih hiLe n (by omega) (⟨1000 + (i + 1)⟩ :: visited) (by
          intro v hv
          simp only [List.mem_cons] at hv
          cases hv with
          | inl hEq => subst hEq; dsimp; omega
          | inr hm => have := hVis v hm; omega)
      rw [hRec]
      rfl

private def o9bDraft : BundleIds := { str := ⟨103⟩, scp := ⟨103⟩, vw := ⟨103⟩, ch := ⟨103⟩ }
private def o9bL1 : BundleIds := { str := ⟨100⟩, scp := ⟨100⟩, vw := ⟨100⟩, ch := ⟨100⟩ }
private def o9bL2 : BundleIds := { str := ⟨101⟩, scp := ⟨101⟩, vw := ⟨101⟩, ch := ⟨101⟩ }
private def o9bL3 : BundleIds := { str := ⟨102⟩, scp := ⟨102⟩, vw := ⟨102⟩, ch := ⟨102⟩ }

private def o9Acts : List Act :=
  [ Falsify.loginAct Falsify.hM1 1
  , Falsify.loginAct Falsify.hU1 2
  , Falsify.loginAct Falsify.hUj 3
  , .ext (.createBundle ⟨1⟩ o9bDraft (.priv Falsify.hM1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨1⟩ o9bDraft.str ⟨1000⟩ (.doc (.str "base")) [] none [])
  , .ext (.proposePromotion ⟨1⟩ Falsify.rootBundle.ch ⟨100⟩ [(⟨1⟩, ⟨1000⟩)])
  , .ext (.approvePromotion ⟨1⟩ Falsify.rootBundle.ch ⟨100⟩ [(⟨1⟩, ⟨1000⟩)])
  , .ext (.commitPromotion ⟨1⟩ Falsify.rootBundle.ch Falsify.rootBundle.str ⟨100⟩ [(⟨1⟩, ⟨1000⟩)] [])
  , .ext (.createBundle ⟨1⟩ o9bL1 .pub [(Falsify.rootBundle.vw, .track stableChan)] defaultPromoGovShared 8 4 none)
  , .ext (.createBundle ⟨3⟩ o9bL2 (.group o9bL2.scp) [(o9bL1.vw, .track stableChan)] defaultPromoGovShared 8 4 none)
  , .ext (.addGroupMember ⟨3⟩ o9bL2.scp Falsify.hU1 .fullHistory)
  , .ext (.createBundle ⟨2⟩ o9bL3 (.priv Falsify.hU1) [(o9bL2.vw, .track stableChan)] defaultPromoGovPersonal 8 4 none)
  , .ext (.removeDepEdge ⟨1⟩ o9bL1.vw Falsify.rootBundle.vw)
  , .ext (.addDepEdge ⟨1⟩ o9bL1.vw o9bL3.vw (.track stableChan))
  , .ext (.addDepEdge ⟨1⟩ o9bL1.vw Falsify.rootBundle.vw (.track stableChan)) ]

private def o9Pred (W' : World) : Bool :=
  decide (resolveView (fold W'.F W'.logs) W'.tau (.hum Falsify.hU1) ⟨102⟩ ⟨1⟩ =
          .found ⟨1000⟩ [.cycleCut ⟨100⟩ ⟨102⟩])

private theorem o9Check_ok : traceMatches Falsify.W0 o9Acts o9Pred = true := rfl

/-- Paired Non-Vacuity Reachability Witness for O9:
    BOTH constructive arbitrary-`K` `Reachable Falsify.W0 W_K` chain resolution
    AND concrete `K = 3` + concurrent cycle recovery (`H10`). -/
theorem Reach_KDeepProtocol_And_ConcurrentCycleRecovery :
    (∀ K : Nat, ∀ p : HumanId,
      ∃ WK, Reachable Falsify.W0 WK ∧
        resolveView (fold WK.F WK.logs) WK.tau (.hum p) ⟨1000 + K⟩ ⟨1⟩ none = .found ⟨1000⟩ []) ∧
    Falsify.check_H10_KDeepAndCycle = true ∧
    ∃ W', Reachable Falsify.W0 W' ∧
      resolveView (fold W'.F W'.logs) W'.tau (.hum Falsify.hU1) ⟨102⟩ ⟨1⟩ =
        .found ⟨1000⟩ [.cycleCut ⟨100⟩ ⟨102⟩] := by
  refine ⟨?_, Falsify.gear4A_H10, ?_⟩
  · intro K p
    rcases kChainWorld_reachable K with ⟨WK, hR, hInv⟩
    refine ⟨WK, hR, ?_⟩
    unfold resolveView
    exact kChainWorld_resolveViewAux hInv p K (Nat.le_refl K) (fold WK.F WK.logs).views.length hInv.2.2.2.2.2.1 []
      (by intro _ h; cases h)
  · rcases reachable_of_traceMatches Falsify.W0 o9Acts o9Pred o9Check_ok with ⟨W', hReach, hPred⟩
    unfold o9Pred at hPred
    exact ⟨W', hReach, of_decide_eq_true hPred⟩

/-! ## O10 · Uniform Per-Stream `GrantCut` & Async Permission-Skew Non-Exposure -/

/- @tracks M6 -> [P17, P24, P32] -/
/- @tracks M11 -> [C3, P24, P32, P33] -/

theorem foldStreamPrefix_facts_satisfy_visPred (evs : List WriteEvent) (visPred : Nat → Bool)
    (st : StreamPrefixState)
    (hInit : ∀ k seq v, assocLookup st.facts k = some (seq, v) → visPred seq = true) :
    ∀ k seq v,
      assocLookup ((evs.filter (fun e => visPred e.seq)).foldl applyPrefixWrite st).facts k = some (seq, v) →
      visPred seq = true := by
  induction evs generalizing st with
  | nil => exact hInit
  | cons ev rest ih =>
    simp only [List.filter_cons]
    cases hv : visPred ev.seq with
    | false =>
      simp only [Bool.false_eq_true, ↓reduceIte]
      exact ih st hInit
    | true =>
      simp only [↓reduceIte, List.foldl_cons]
      apply ih (applyPrefixWrite st ev)
      intro k seq v hLook
      cases hp : ev.payload <;> simp only [applyPrefixWrite, hp] at hLook
      all_goals try exact hInit k seq v hLook
      · rename_i fk fv
        by_cases hEq : fk = k
        · subst hEq; rw [assocLookup_set_same] at hLook; cases hLook; exact hv
        · rw [assocLookup_set_other _ _ _ _ hEq] at hLook; exact hInit k seq v hLook
      · rename_i _ _ _ fk
        by_cases hEq : fk = k
        · subst hEq; rw [assocLookup_set_same] at hLook; cases hLook; exact hv
        · rw [assocLookup_set_other _ _ _ _ hEq] at hLook; exact hInit k seq v hLook
      · split at hLook <;> exact hInit k seq v hLook
      · split at hLook <;> exact hInit k seq v hLook

theorem foldStreamPrefix_facts_mem_satisfy_visPred (evs : List WriteEvent) (visPred : Nat → Bool)
    (st : StreamPrefixState)
    (hInit : ∀ k seq v, (k, (seq, v)) ∈ st.facts → visPred seq = true) :
    ∀ k seq v,
      (k, (seq, v)) ∈ ((evs.filter (fun e => visPred e.seq)).foldl applyPrefixWrite st).facts →
      visPred seq = true := by
  induction evs generalizing st with
  | nil => exact hInit
  | cons ev rest ih =>
    simp only [List.filter_cons]
    cases hv : visPred ev.seq with
    | false =>
      simp only [Bool.false_eq_true, ↓reduceIte]
      exact ih st hInit
    | true =>
      simp only [↓reduceIte, List.foldl_cons]
      apply ih (applyPrefixWrite st ev)
      intro k seq v hMem
      cases hp : ev.payload <;> simp only [applyPrefixWrite, hp] at hMem
      all_goals try exact hInit k seq v hMem
      · cases mem_assocSet_same_key st.facts k _ _ (seq, v) hMem with
        | inl h1 => rcases h1 with ⟨_, hEq⟩; injection hEq with hSq _; subst hSq; exact hv
        | inr h2 => exact hInit k seq v h2
      · cases mem_assocSet_same_key st.facts k _ _ (seq, v) hMem with
        | inl h1 => rcases h1 with ⟨_, hEq⟩; injection hEq with hSq _; subst hSq; exact hv
        | inr h2 => exact hInit k seq v h2
      · split at hMem <;> exact hInit k seq v hMem
      · split at hMem <;> exact hInit k seq v hMem

theorem resolveGrantCut_forwardOnly_perStream (m : MatState)
    (wls : List (StreamId × List WriteEvent)) (scp : ScopeId) (cs s : StreamId)
    (sm : StreamMeta) (hSt : assocLookup m.streams s = some sm)
    (hMatch : sm.scopeId = scp ∨ scopeVis m sm.scopeId = some (.group scp)) :
    cutForStream (resolveGrantCut m wls scp cs .forwardOnly) s =
      let len := ((assocLookup wls s).getD []).length
      if s = cs then len + 1 else len := by
  unfold cutForStream resolveGrantCut
  dsimp only
  have hMatchB : (decide (sm.scopeId = scp) || decide (scopeVis m sm.scopeId = some (.group scp))) = true := by
    cases hMatch with
    | inl h1 => simp [h1]
    | inr h2 => simp [h2]
  have hAux : ∀ (sts : List (StreamId × StreamMeta)),
      assocLookup sts s = some sm →
      assocLookup (sts.filterMap (fun (s', sm') =>
        if (decide (sm'.scopeId = scp) || decide (scopeVis m sm'.scopeId = some (.group scp))) = true then
          let len := ((assocLookup wls s').getD []).length
          some (s', if s' = cs then len + 1 else len)
        else none)) s =
        some (let len := ((assocLookup wls s).getD []).length; if s = cs then len + 1 else len) := by
    intro sts
    induction sts with
    | nil => intro h; simp [assocLookup] at h
    | cons kv rest ih =>
      rcases kv with ⟨s', sm'⟩
      intro h
      simp only [assocLookup] at h
      by_cases hEq : s' = s
      · subst hEq
        simp only [↓reduceIte, Option.some.injEq] at h
        subst h
        simp only [List.filterMap_cons, hMatchB, ↓reduceIte, assocLookup]
      · simp only [hEq, ↓reduceIte] at h
        simp only [List.filterMap_cons]
        by_cases hScEq : (decide (sm'.scopeId = scp) || decide (scopeVis m sm'.scopeId = some (.group scp))) = true
        · simp only [hScEq, ↓reduceIte, assocLookup, hEq]
          exact ih h
        · simp only [hScEq]
          exact ih h
  rw [hAux m.streams hSt]; rfl

theorem resolveViewAux_found_canReadRev :
    ∀ (fuel : Nat) (m : MatState) (τ : Tick) (actor : Actor) (v : ViewId) (sym : Sym)
      (kOpt : Option Nat) (visited : List ViewId) (r : RevId) (ds : List ResolveDiag),
      resolveViewAux fuel m τ actor v sym kOpt visited = .found r ds →
      canReadRev m τ actor r = true := by
  intro fuel
  induction fuel with
  | zero => intro _ _ _ _ _ _ _ _ _ h; simp [resolveViewAux] at h
  | succ n ih =>
    intro m τ actor v sym kOpt visited r ds h
    unfold resolveViewAux at h
    cases hV : assocLookup m.views v with
    | none => rw [hV] at h; cases h
    | some vm =>
      rw [hV] at h; dsimp only at h
      split at h
      · cases h
      · split at h
        · rename_i r0 _
          split at h
          · rename_i hCan; injection h with hR _; subst hR; exact hCan
          · cases h
        · cases h
        · have hWalk : ∀ (edges : List (ViewId × EdgeBind)) (diags : List ResolveDiag) (r' : RevId) (ds' : List ResolveDiag),
              walkResolveEdges (fun u bind =>
                let upPref : Option Nat := match bind with | .pin k => some k | .track ch => lookupPubChan m τ actor u ch
                resolveViewAux n m τ actor u sym upPref (v :: visited)) v (v :: visited) edges diags = .found r' ds' →
              canReadRev m τ actor r' = true := by
            intro edges; induction edges with
            | nil => intro _ _ _ hw; simp [walkResolveEdges] at hw
            | cons ub rest ihE =>
              intro diags r' ds' hw
              rcases ub with ⟨u, bind⟩
              simp only [walkResolveEdges] at hw
              split at hw
              · exact ihE _ r' ds' hw
              · cases bind with
                | pin ku =>
                  cases hRes : resolveViewAux n m τ actor u sym (some ku) (v :: visited) with
                  | found r1 ds1 =>
                    simp only [hRes] at hw; injection hw with hR _; subst hR
                    exact ih m τ actor u sym (some ku) (v :: visited) r1 ds1 hRes
                  | unauthorized => simp only [hRes] at hw; exact ihE _ r' ds' hw
                  | notFound ds1 => simp only [hRes] at hw; exact ihE _ r' ds' hw
                | track ch =>
                  cases hRes : resolveViewAux n m τ actor u sym (lookupPubChan m τ actor u ch) (v :: visited) with
                  | found r1 ds1 =>
                    simp only [hRes] at hw; injection hw with hR _; subst hR
                    exact ih m τ actor u sym _ (v :: visited) r1 ds1 hRes
                  | unauthorized => simp only [hRes] at hw; exact ihE _ r' ds' hw
                  | notFound ds1 => simp only [hRes] at hw; exact ihE _ r' ds' hw
          exact hWalk _ [] r ds h

theorem Safe_AsyncPermissionSkew_NonExposure :
    -- 1. Human & Agent ReadFact both enforce cut-time canReadFactHuman (per-stream GrantCut) & Cap.readData
    ((∀ W W' sid s k,
        step W (.ext (.readFact sid s k)) W' →
        ∃ p seq v, activeHumanSession (fold W.F W.logs) W.tau sid = some p ∧
          latestVisibleFact (fold W.F W.logs) W.tau (.hum p.1) s k = some (seq, v) ∧
          canReadFactHuman (fold W.F W.logs) p.1 s seq = true) ∧
     (∀ W W' idx env s k allocs,
        W.qReact[idx]? = some env →
        step W (.auto (.execReactAgent idx (.readFact s k) allocs)) W' →
        ∃ root effR chain scp seq v,
          let m := fold W.F W.logs
          validChain m W.tau env.agentId env.agentDelId = some (root, effR, chain) ∧
          streamScope m s = some scp ∧
          Cap.readData ∈ lookupScopeCaps effR scp ∧
          latestVisibleFact m W.tau (.agt env.agentId env.agentDelId) s k = some (seq, v) ∧
          canReadFactHuman m root s seq = true)) ∧
    -- 2. Per-stream ResolvedGrantCut exactness (`cutForStream`) & `forwardOnly` multi-stream snapshot
    ((∀ m p s sm sc owner rc seq,
        assocLookup m.streams s = some sm →
        assocLookup m.scopes sm.scopeId = some sc →
        p ∉ sc.stewards → sc.vis = .priv owner → p ≠ owner →
        assocLookup sc.readGrants p = some rc →
        (canReadFactHuman m p s seq = true ↔ seq ≥ cutForStream rc s)) ∧
     (∀ m wls scp cs s sm,
        assocLookup m.streams s = some sm →
        (sm.scopeId = scp ∨ scopeVis m sm.scopeId = some (.group scp)) →
        cutForStream (resolveGrantCut m wls scp cs .forwardOnly) s =
          let len := ((assocLookup wls s).getD []).length
          if s = cs then len + 1 else len)) ∧
    -- 3. Derived Queries (`visibleFactsForQuery` / `evalQuery`) enforce `canReadFact` for BOTH human & agent
    (∀ m τ actor streams s k v,
      (s, k, v) ∈ visibleFactsForQuery m τ actor streams →
      ∃ seq, canReadFact m τ actor s seq = true) ∧
    -- 4. View Resolution (`resolveView`), Export Inventory (`exportInventory`), & `canReadRev` enforce `GrantCut` & `Cap.readData`
    ((∀ m τ actor v sym kOpt r ds,
        resolveView m τ actor v sym kOpt = .found r ds →
        canReadRev m τ actor r = true) ∧
     (∀ m τ actor v inv e,
        exportInventory m τ actor v = some inv →
        e ∈ inv.entries →
        canReadRev m τ actor e.revId = true) ∧
     (∀ m τ actor r,
        canReadRev m τ actor r = true →
        ∃ a ∈ (assocLookup m.revAnchors r).getD [],
          (a.committedPub = true ∧
            (∀ ag delId, actor = .agt ag delId →
              ∃ root effR chain, validChain m τ ag delId = some (root, effR, chain) ∧
                (effR.any (fun (_, cs) => memB Cap.readData cs) = true ∨
                 chainRawHasCap m chain a.scope Cap.readData = true))) ∨
          (a.committedPub = false ∧ canReadFact m τ actor a.stream a.seq = true))) ∧
    -- 5. Async DeliverWatchNotify (stream & channel), ExecReactAgent, & DropStaleReact cut-time safety
    ((∀ W W' idx env s,
        W.qNotify[idx]? = some env →
        env.target = .watchStream s →
        canReadFactHuman (fold W.F W.logs) env.subscriber s env.eventSeq = false →
        step W (.deliver (.deliverWatchNotify idx)) W' →
        W'.obsBuf = W.obsBuf ∧ W'.logs = W.logs) ∧
     (∀ W W' idx env c ask,
        W.qNotify[idx]? = some env →
        env.target = .watchChan c →
        assocLookup (fold W.F W.logs).asks (c, ⟨env.eventSeq⟩) = some ask →
        canReadAsk (fold W.F W.logs) W.tau (.hum env.subscriber) c ask = false →
        step W (.deliver (.deliverWatchNotify idx)) W' →
        W'.obsBuf = W.obsBuf ∧ W'.logs = W.logs) ∧
     (∀ W W' idx act allocs env s,
        W.qReact[idx]? = some env →
        env.target = .watchStream s →
        step W (.auto (.execReactAgent idx act allocs)) W' →
        ∃ root effR chain scp,
          validChain (fold W.F W.logs) W.tau env.agentId env.agentDelId = some (root, effR, chain) ∧
          streamScope (fold W.F W.logs) s = some scp ∧
          Cap.readData ∈ lookupScopeCaps effR scp ∧
          canReadFactHuman (fold W.F W.logs) root s env.eventSeq = true) ∧
     (∀ W W' idx,
        step W (.auto (.dropStaleReact idx)) W' →
        W'.logs = W.logs ∧ W'.obsBuf = W.obsBuf)) := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, resolveGrantCut_forwardOnly_perStream⟩, ?_, ⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩⟩
  · -- 1a. Human ReadFact
    intro W W' sid s k h
    dsimp only [step, execStep, execExtAct] at h
    cases hSess : activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rw [hSess] at h; cases h
    | some pm =>
      rw [hSess] at h; dsimp only at h
      cases hLv : latestVisibleFact (fold W.F W.logs) W.tau (.hum pm.1) s k with
      | none => rw [hLv] at h; cases h
      | some sv =>
        rcases sv with ⟨seq, v⟩
        refine ⟨pm, seq, v, rfl, hLv, ?_⟩
        unfold latestVisibleFact foldStreamPrefix at hLv
        have hPred := foldStreamPrefix_facts_satisfy_visPred
          ((assocLookup (fold W.F W.logs).rawWriteLogs s).getD [])
          (fun sq => canReadFact (fold W.F W.logs) W.tau (.hum pm.1) s sq)
          emptyStreamPrefixState (by intro _ _ _ hl; simp [emptyStreamPrefixState, assocLookup] at hl)
          k seq v hLv
        simpa [canReadFact] using hPred
  · -- 1b. Agent ReadFact
    intro W W' idx env s k allocs hGet hStep
    dsimp only [step, execStep, execAutoAct] at hStep
    rw [hGet] at hStep; dsimp only at hStep
    split at hStep
    · cases hStep
    · cases hAuth : reactEnvAuthorized (fold W.F W.logs) W.tau env with
      | none => rw [hAuth] at hStep; cases hStep
      | some res =>
        rcases res with ⟨root, effR, chain⟩
        rw [hAuth] at hStep; dsimp only at hStep
        cases hAct : execAgentAction W (fold W.F W.logs) env.agentId env.agentDelId root effR chain (.readFact s k) with
        | none => rw [hAct] at hStep; cases hStep
        | some _ =>
          dsimp only [execAgentAction] at hAct
          cases hLv : latestVisibleFact (fold W.F W.logs) W.tau (.agt env.agentId env.agentDelId) s k with
          | none => rw [hLv] at hAct; cases hAct
          | some sv =>
            rcases sv with ⟨seq, v⟩
            have hPred := foldStreamPrefix_facts_satisfy_visPred
              ((assocLookup (fold W.F W.logs).rawWriteLogs s).getD [])
              (fun sq => canReadFact (fold W.F W.logs) W.tau (.agt env.agentId env.agentDelId) s sq)
              emptyStreamPrefixState (by intro _ _ _ hl; simp [emptyStreamPrefixState, assocLookup] at hl)
              k seq v hLv
            unfold canReadFact at hPred
            dsimp only at hPred
            cases hScp : streamScope (fold W.F W.logs) s with
            | none => rw [hScp] at hPred; simp at hPred
            | some scp =>
              cases hVc : validChain (fold W.F W.logs) W.tau env.agentId env.agentDelId with
              | none => rw [hVc] at hPred; simp at hPred
              | some res2 =>
                rcases res2 with ⟨root2, effR2, chain2⟩
                rw [hScp, hVc] at hPred
                dsimp only at hPred
                simp only [Bool.and_eq_true, memB_iff] at hPred
                exact ⟨root2, effR2, chain2, scp, seq, v, hVc, hScp, hPred.1, hLv, hPred.2⟩
  · -- 2a. Per-stream GrantCut exactness
    intro m p s sm sc owner rc seq hSt hSc hNotStew hVis hNeOwner hGrant
    unfold canReadFactHuman
    rw [hSt]; dsimp only; rw [hSc]; dsimp only
    have hMbF : memB p sc.stewards = false := by
      cases hb : memB p sc.stewards with
      | false => rfl
      | true => exfalso; exact hNotStew ((memB_iff p sc.stewards).mp hb)
    simp [hMbF, hVis, hNeOwner, hGrant]
  · -- 3. visibleFactsForQuery
    intro m τ actor streams s k v hMem
    have hAux : ∀ (ss : List StreamId) (acc : List (StreamId × FactKey × Val)),
        (∀ s' k' v', (s', k', v') ∈ acc → ∃ seq, canReadFact m τ actor s' seq = true) →
        ∀ s' k' v',
          (s', k', v') ∈ ss.foldl (fun a st =>
            let pf := foldStreamPrefix m.rawWriteLogs st none (fun seq => canReadFact m τ actor st seq)
            a ++ pf.facts.map (fun (k0, (_, v0)) => (st, k0, v0))) acc →
          ∃ seq, canReadFact m τ actor s' seq = true := by
      intro ss; induction ss with
      | nil => intro acc hAcc s' k' v' hm; exact hAcc s' k' v' hm
      | cons st rest ih =>
        intro acc hAcc s' k' v' hm
        simp only [List.foldl_cons] at hm
        apply ih _ _ s' k' v' hm
        intro s0 k0 v0 hm0
        simp only [List.mem_append, List.mem_map] at hm0
        cases hm0 with
        | inl h1 => exact hAcc s0 k0 v0 h1
        | inr h2 =>
          rcases h2 with ⟨⟨k1, ⟨sq1, v1⟩⟩, hInPf, hEq⟩
          injection hEq with hS _; subst hS
          exact ⟨sq1, foldStreamPrefix_facts_mem_satisfy_visPred
            ((assocLookup m.rawWriteLogs st).getD [])
            (fun sq => canReadFact m τ actor st sq)
            emptyStreamPrefixState (by intro _ _ _ h0; simp [emptyStreamPrefixState] at h0)
            k1 sq1 v1 hInPf⟩
    exact hAux streams [] (by intro _ _ _ h; cases h) s k v hMem
  · -- 4a. resolveView
    intro m τ actor v sym kOpt r ds h
    exact resolveViewAux_found_canReadRev m.views.length m τ actor v sym kOpt [] r ds h
  · -- 4b. exportInventory
    intro m τ actor v inv e hInv hMem
    unfold exportInventory at hInv
    cases hV : assocLookup m.views v with
    | none => rw [hV] at hInv; cases hInv
    | some vm =>
      rw [hV] at hInv; dsimp only at hInv
      split at hInv
      · cases hInv
      · injection hInv with hEq; subst hEq
        dsimp only at hMem
        rw [List.mem_filterMap] at hMem
        rcases hMem with ⟨sym, _, hRes⟩
        cases hRv : resolveView m τ actor v sym none with
        | found r ds =>
          rw [hRv] at hRes; injection hRes with hE; subst hE
          exact resolveViewAux_found_canReadRev m.views.length m τ actor v sym none [] r ds hRv
        | unauthorized => rw [hRv] at hRes; cases hRes
        | notFound _ => rw [hRv] at hRes; cases hRes
  · -- 4c. canReadRev
    intro m τ actor r hCan
    unfold canReadRev at hCan
    cases hAnch : assocLookup m.revAnchors r with
    | none => rw [hAnch] at hCan; cases hCan
    | some ancs =>
      rw [hAnch] at hCan
      rw [List.any_eq_true] at hCan
      rcases hCan with ⟨a, haMem, haCond⟩
      refine ⟨a, by simp [haMem], ?_⟩
      cases hPub : a.committedPub with
      | false =>
        rw [hPub] at haCond; simp only [Bool.false_eq_true, ↓reduceIte] at haCond
        exact Or.inr ⟨rfl, haCond⟩
      | true =>
        rw [hPub] at haCond; simp only [↓reduceIte] at haCond
        refine Or.inl ⟨rfl, ?_⟩
        intro ag delId hAct
        subst hAct
        dsimp only at haCond
        cases hVc : validChain m τ ag delId with
        | none => rw [hVc] at haCond; cases haCond
        | some res =>
          rcases res with ⟨root, effR, chain⟩
          rw [hVc] at haCond
          exact ⟨root, effR, chain, rfl, Bool.or_eq_true_iff.mp haCond⟩
  · -- 5a. DeliverWatchNotify stream
    intro W W' idx env s hGet hTgt hNoRead hStep
    dsimp only [step, execStep, execDeliverAct] at hStep
    rw [hGet] at hStep; dsimp only at hStep
    rw [hTgt] at hStep; dsimp only at hStep
    simp only [hNoRead, Bool.false_eq_true, ↓reduceIte] at hStep
    cases hStep; exact ⟨rfl, rfl⟩
  · -- 5b. DeliverWatchNotify chan
    intro W W' idx env c ask hGet hTgt hAsk hNoRead hStep
    dsimp only [step, execStep, execDeliverAct] at hStep
    rw [hGet] at hStep; dsimp only at hStep
    rw [hTgt] at hStep; dsimp only at hStep
    rw [hAsk] at hStep; dsimp only at hStep
    simp only [hNoRead, Bool.false_eq_true, ↓reduceIte] at hStep
    cases hStep; exact ⟨rfl, rfl⟩
  · -- 5c. ExecReactAgent stream
    intro W W' idx act allocs env s hGet hTgt hStep
    dsimp only [step, execStep, execAutoAct] at hStep
    rw [hGet] at hStep; dsimp only at hStep
    split at hStep
    · cases hStep
    · cases hAuth : reactEnvAuthorized (fold W.F W.logs) W.tau env with
      | none => rw [hAuth] at hStep; cases hStep
      | some res =>
        rcases res with ⟨root, effR, chain⟩
        unfold reactEnvAuthorized at hAuth
        cases hVc : validChain (fold W.F W.logs) W.tau env.agentId env.agentDelId with
        | none => rw [hVc] at hAuth; cases hAuth
        | some r2 =>
          rcases r2 with ⟨root2, effR2, chain2⟩
          rw [hVc, hTgt] at hAuth; dsimp only at hAuth
          cases hScp : streamScope (fold W.F W.logs) s with
          | none => rw [hScp] at hAuth; cases hAuth
          | some scp =>
            rw [hScp] at hAuth; dsimp only at hAuth
            split at hAuth
            · rename_i hCond
              cases hAuth
              simp only [Bool.and_eq_true, memB_iff] at hCond
              exact ⟨root, effR, chain, scp, rfl, rfl, hCond.1, hCond.2⟩
            · cases hAuth
  · -- 5d. DropStaleReact
    intro W W' idx hStep
    dsimp only [step, execStep, execAutoAct] at hStep
    cases hGet : W.qReact[idx]? with
    | none => rw [hGet] at hStep; cases hStep
    | some env =>
      rw [hGet] at hStep; dsimp only at hStep
      split at hStep
      · cases hStep
      · cases hAu : reactEnvAuthorized (fold W.F W.logs) W.tau env with
        | some _ => rw [hAu] at hStep; cases hStep
        | none => rw [hAu] at hStep; cases hStep; exact ⟨rfl, rfl⟩

private def o10bX : BundleIds := { str := ⟨83⟩, scp := ⟨83⟩, vw := ⟨83⟩, ch := ⟨83⟩ }

private def o10Acts : List Act :=
  [ Falsify.loginAct Falsify.hU1 1
  , Falsify.loginAct Falsify.hUj 2
  , .ext (.createBundle ⟨1⟩ o10bX (.priv Falsify.hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.appendFact ⟨1⟩ o10bX.str ⟨1⟩ (.str "d0-secret") [])
  , .ext (.grantAccess ⟨1⟩ o10bX.scp Falsify.hUj .forwardOnly)
  , .ext (.registerWatch ⟨2⟩ ⟨89⟩ (.watchStream o10bX.str) .notifyOnChange)
  , .ext (.appendFact ⟨1⟩ o10bX.str ⟨2⟩ (.str "d1-window") [])
  , .ext (.revokeAccess ⟨1⟩ o10bX.scp Falsify.hUj)
  , .ext (.appendFact ⟨1⟩ o10bX.str ⟨3⟩ (.str "d2-post-revoke") [])
  , .deliver (.deliverWatchNotify 0)
  , .deliver (.deliverWatchNotify 0)
  , .ext (.grantAccess ⟨1⟩ o10bX.scp Falsify.hUj .forwardOnly)
  , .ext (.appendFact ⟨1⟩ o10bX.str ⟨4⟩ (.str "d3-regrant") []) ]

private def o10Pred (W' : World) : Bool :=
  decide (Falsify.obsCount W' Falsify.hUj = 0) &&
  (execStep W' (.ext (.readFact ⟨2⟩ ⟨83⟩ ⟨1⟩))).isNone &&
  (execStep W' (.ext (.readFact ⟨2⟩ ⟨83⟩ ⟨2⟩))).isNone &&
  (execStep W' (.ext (.readFact ⟨2⟩ ⟨83⟩ ⟨3⟩))).isNone &&
  (execStep W' (.ext (.readFact ⟨2⟩ ⟨83⟩ ⟨4⟩))).isSome

private theorem o10Check_ok : traceMatches Falsify.W0 o10Acts o10Pred = true := rfl

/-- Paired Non-Vacuity Reachability Witness for O10 (`H8(B)`). -/
theorem Reach_AsyncGrantWindow_And_RevokedInFlightDrop :
    Falsify.check_H8_ReactiveStormAndSkew = true ∧
    ∃ W', Reachable Falsify.W0 W' ∧
      Falsify.obsCount W' Falsify.hUj = 0 ∧
      execStep W' (.ext (.readFact ⟨2⟩ ⟨83⟩ ⟨1⟩)) = none ∧
      execStep W' (.ext (.readFact ⟨2⟩ ⟨83⟩ ⟨2⟩)) = none ∧
      execStep W' (.ext (.readFact ⟨2⟩ ⟨83⟩ ⟨3⟩)) = none ∧
      (execStep W' (.ext (.readFact ⟨2⟩ ⟨83⟩ ⟨4⟩))).isSome = true := by
  refine ⟨Falsify.gear4A_H8, ?_⟩
  rcases reachable_of_traceMatches Falsify.W0 o10Acts o10Pred o10Check_ok with ⟨W', hReach, hPred⟩
  unfold o10Pred at hPred
  simp only [Bool.and_eq_true, decide_eq_true_eq, Option.isNone_iff_eq_none] at hPred
  exact ⟨W', hReach, hPred.1.1.1.1, hPred.1.1.1.2, hPred.1.1.2, hPred.1.2, hPred.2⟩

/-! ## O11 · Unfakeable 3-Boundary Triage, Joint-Walk Anti-Probing, & Channel-Bound Escalation -/

/- @tracks M2 -> [P27] -/
/- @tracks M9 -> [P25, P26, P27, P29, P31, P37] -/

theorem validEscalation_false_of_covered_unobstructed (F : FloorConfig) (m : MatState)
    (chan : ChanId) (askId : AskId) (req : TaskReq) (w : FloorGapWitness)
    (hPrims : ∀ π, π ∈ req.reqPrims → π ∈ F.piAll)
    (hExt : ∀ π, π ∈ req.reqExtPrims → π ∈ F.piIO)
    (hNoObs : F.floorObstructed req = false) :
    validEscalation F m chan askId req w = false := by
  cases w with
  | missingPrimitive π =>
    unfold validEscalation
    have h1 : (memB π req.reqPrims && !memB π F.piAll) = false := by
      cases hp : memB π req.reqPrims with
      | false => simp
      | true =>
        have hIn := hPrims π ((memB_iff π req.reqPrims).mp hp)
        simp [(memB_iff π F.piAll).mpr hIn]
    have h2 : (memB π req.reqExtPrims && !memB π F.piIO) = false := by
      cases hp : memB π req.reqExtPrims with
      | false => simp
      | true =>
        have hIn := hExt π ((memB_iff π req.reqExtPrims).mp hp)
        simp [(memB_iff π F.piIO).mpr hIn]
    simp [h1, h2]
  | boundObstruction obsId =>
    simp [validEscalation, hNoObs]

/-- Joint-walk non-interference for `resolveViewJointAux` (closes private-slot existence probing
    even when requester owns a private view pointed to by a shared view). -/
theorem resolveViewJointAux_noninterference
    (m1 m2 : MatState) (τ : Tick) (a1 a2 : Actor) (sym : Sym)
    (hViews : m1.views = m2.views)
    (hScope : ∀ scp,
      canReadScopeActor m1 τ a1 scp = canReadScopeActor m2 τ a1 scp ∧
      canReadScopeActor m1 τ a2 scp = canReadScopeActor m2 τ a2 scp)
    (hJointPrefix : ∀ v vm, assocLookup m1.views v = some vm →
      canReadScopeActor m1 τ a1 vm.scopeId = true →
      canReadScopeActor m1 τ a2 vm.scopeId = true →
      ∀ kOpt,
        foldStreamPrefix m1.rawWriteLogs vm.localStream kOpt
          (fun seq => canReadFact m1 τ a1 vm.localStream seq && canReadFact m1 τ a2 vm.localStream seq) =
        foldStreamPrefix m2.rawWriteLogs vm.localStream kOpt
          (fun seq => canReadFact m2 τ a1 vm.localStream seq && canReadFact m2 τ a2 vm.localStream seq))
    (hJointRev : ∀ r,
      (revExists m1 r && canReadRev m1 τ a1 r && canReadRev m1 τ a2 r) =
      (revExists m2 r && canReadRev m2 τ a1 r && canReadRev m2 τ a2 r)) :
    ∀ fuel v kOpt visited,
      resolveViewJointAux fuel m1 τ a1 a2 v sym kOpt visited =
      resolveViewJointAux fuel m2 τ a1 a2 v sym kOpt visited := by
  have hPubChan : ∀ u ch, lookupPubChanJoint m1 τ a1 a2 u ch = lookupPubChanJoint m2 τ a1 a2 u ch := by
    intro u ch
    unfold lookupPubChanJoint
    rw [← hViews]
    cases hU : assocLookup m1.views u with
    | none => rfl
    | some uvm =>
      dsimp only
      have ⟨hS1, hS2⟩ := hScope uvm.scopeId
      rw [← hS1, ← hS2]
      cases h1 : canReadScopeActor m1 τ a1 uvm.scopeId with
      | false => simp
      | true =>
        cases h2 : canReadScopeActor m1 τ a2 uvm.scopeId with
        | false => simp
        | true =>
          simp only [Bool.and_self, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
          rw [hJointPrefix u uvm hU h1 h2 none]
  intro fuel
  induction fuel with
  | zero => intro _ _ _; rfl
  | succ n ih =>
    intro v kOpt visited
    unfold resolveViewJointAux
    rw [← hViews]
    cases hV : assocLookup m1.views v with
    | none => rfl
    | some vm =>
      dsimp only
      have ⟨hS1, hS2⟩ := hScope vm.scopeId
      rw [← hS1, ← hS2]
      cases h1 : canReadScopeActor m1 τ a1 vm.scopeId with
      | false => simp
      | true =>
        cases h2 : canReadScopeActor m1 τ a2 vm.scopeId with
        | false => simp
        | true =>
          simp only [Bool.and_self, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
          rw [hJointPrefix v vm hV h1 h2 kOpt]
          cases (assocLookup (foldStreamPrefix m2.rawWriteLogs vm.localStream kOpt
              (fun seq => canReadFact m2 τ a1 vm.localStream seq && canReadFact m2 τ a2 vm.localStream seq)).localBind sym).getD .inherit with
          | override r => simp [hJointRev r]
          | suppress => rfl
          | inherit =>
            dsimp only
            have hWalk : ∀ (es : List (ViewId × EdgeBind)) (diags : List ResolveDiag),
                walkResolveEdges (fun u bind =>
                  let upPref : Option Nat := match bind with | .pin k => some k | .track ch => lookupPubChanJoint m1 τ a1 a2 u ch
                  resolveViewJointAux n m1 τ a1 a2 u sym upPref (v :: visited)) v (v :: visited) es diags =
                walkResolveEdges (fun u bind =>
                  let upPref : Option Nat := match bind with | .pin k => some k | .track ch => lookupPubChanJoint m2 τ a1 a2 u ch
                  resolveViewJointAux n m2 τ a1 a2 u sym upPref (v :: visited)) v (v :: visited) es diags := by
              intro es; induction es with
              | nil => intro _; rfl
              | cons ub rest ihE =>
                intro diags; rcases ub with ⟨u, bind⟩
                simp only [walkResolveEdges]
                split
                · exact ihE _
                · have hPref : (match bind with | .pin k => some k | .track ch => lookupPubChanJoint m1 τ a1 a2 u ch) =
                               (match bind with | .pin k => some k | .track ch => lookupPubChanJoint m2 τ a1 a2 u ch) := by
                    cases bind with
                    | pin _ => rfl
                    | track ch => exact hPubChan u ch
                  rw [hPref, ih u _ (v :: visited)]
                  cases resolveViewJointAux n m2 τ a1 a2 u sym _ (v :: visited) with
                  | found _ _ => rfl
                  | unauthorized => exact ihE _
                  | notFound _ => exact ihE _
            exact hWalk _ []

theorem Safe_UnfakeableExternalEscalation :
    -- 1. Human & Agent FloorEscalation strictly require openAsk & channel+ask+req-bound validEscalation
    ((∀ W W' sid c askId w,
        step W (.ext (.replyAndTriage sid c askId (.floorEscalation w))) W' →
        ∃ ask, assocLookup (fold W.F W.logs).asks (c, askId) = some ask ∧
          ask.status = .openAsk ∧
          validEscalation W.F (fold W.F W.logs) ask.chan ask.askId ask.req w = true ∧
          (∀ obsId, w = .boundObstruction obsId →
            W.F.floorObstructed ask.req = true ∧
            ∃ o ∈ (fold W.F W.logs).obstructions,
              o.obsId = obsId ∧ o.boundChan = ask.chan ∧ o.boundAskId = ask.askId ∧ o.boundReq = ask.req)) ∧
     (∀ W W' idx env c askId w allocs,
        W.qReact[idx]? = some env →
        step W (.auto (.execReactAgent idx (.replyAndTriage c askId (.floorEscalation w)) allocs)) W' →
        ∃ ask, assocLookup (fold W.F W.logs).asks (c, askId) = some ask ∧
          ask.status = .openAsk ∧
          validEscalation W.F (fold W.F W.logs) ask.chan ask.askId ask.req w = true)) ∧
    -- 2. All 3 fake-escalation classes unconditionally refused (human & agent)
    ((∀ W sid c askId ask w,
        assocLookup (fold W.F W.logs).asks (c, askId) = some ask →
        (∀ π, π ∈ ask.req.reqPrims → π ∈ W.F.piAll) →
        (∀ π, π ∈ ask.req.reqExtPrims → π ∈ W.F.piIO) →
        W.F.floorObstructed ask.req = false →
        execStep W (.ext (.replyAndTriage sid c askId (.floorEscalation w))) = none) ∧
     (∀ W idx c askId ask w allocs,
        assocLookup (fold W.F W.logs).asks (c, askId) = some ask →
        (∀ π, π ∈ ask.req.reqPrims → π ∈ W.F.piAll) →
        (∀ π, π ∈ ask.req.reqExtPrims → π ∈ W.F.piIO) →
        W.F.floorObstructed ask.req = false →
        execStep W (.auto (.execReactAgent idx (.replyAndTriage c askId (.floorEscalation w)) allocs)) = none)) ∧
    -- 3. Cross-channel / cross-ask obstruction replay refused
    (∀ W sid c askId ask obsId,
      assocLookup (fold W.F W.logs).asks (c, askId) = some ask →
      (∀ o ∈ (fold W.F W.logs).obstructions,
        o.obsId = obsId → o.boundChan ≠ ask.chan ∨ o.boundAskId ≠ ask.askId ∨ o.boundReq ≠ ask.req) →
      execStep W (.ext (.replyAndTriage sid c askId (.floorEscalation (.boundObstruction obsId)))) = none) ∧
    -- 4. RecordFloorObstruction strictly guarded by immutable F.floorObstructed & bound to (c, askId, req)
    (∀ W W' obsId c askId req reason,
      step W (.ext (.recordFloorObstruction obsId c askId req reason)) W' →
      W.F.floorObstructed req = true ∧
      ∃ ask, assocLookup (fold W.F W.logs).asks (c, askId) = some ask ∧ ask.req = req) ∧
    -- 5. Duplicate triage unconditionally refused (human & agent)
    ((∀ W sid c askId ask b,
        assocLookup (fold W.F W.logs).asks (c, askId) = some ask →
        ask.status = .triaged →
        execStep W (.ext (.replyAndTriage sid c askId b)) = none) ∧
     (∀ W idx c askId ask b allocs,
        assocLookup (fold W.F W.logs).asks (c, askId) = some ask →
        ask.status = .triaged →
        execStep W (.auto (.execReactAgent idx (.replyAndTriage c askId b) allocs)) = none)) ∧
    -- 6. AnswerableNow enforces jointly-readable `canReadPtrJoint` + `resolveViewJoint` non-interference!
    ((∀ W W' sid c askId ptr,
        step W (.ext (.replyAndTriage sid c askId (.answerableNow ptr))) W' →
        ∃ p ask, activeHumanSession (fold W.F W.logs) W.tau sid = some p ∧
          assocLookup (fold W.F W.logs).asks (c, askId) = some ask ∧
          canReadPtrJoint (fold W.F W.logs) W.tau (.hum p.1) ask.requester ptr = true) ∧
     (∀ m1 m2 τ a1 a2 v sym kOpt,
        m1.views = m2.views →
        (∀ scp, canReadScopeActor m1 τ a1 scp = canReadScopeActor m2 τ a1 scp ∧
                canReadScopeActor m1 τ a2 scp = canReadScopeActor m2 τ a2 scp) →
        (∀ u vm, assocLookup m1.views u = some vm →
          canReadScopeActor m1 τ a1 vm.scopeId = true →
          canReadScopeActor m1 τ a2 vm.scopeId = true →
          ∀ k, foldStreamPrefix m1.rawWriteLogs vm.localStream k
              (fun seq => canReadFact m1 τ a1 vm.localStream seq && canReadFact m1 τ a2 vm.localStream seq) =
            foldStreamPrefix m2.rawWriteLogs vm.localStream k
              (fun seq => canReadFact m2 τ a1 vm.localStream seq && canReadFact m2 τ a2 vm.localStream seq)) →
        (∀ r, (revExists m1 r && canReadRev m1 τ a1 r && canReadRev m1 τ a2 r) =
              (revExists m2 r && canReadRev m2 τ a1 r && canReadRev m2 τ a2 r)) →
        resolveViewJoint m1 τ a1 a2 v sym kOpt = resolveViewJoint m2 τ a1 a2 v sym kOpt)) := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_, ?_, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩
  · -- 1a. Human floorEscalation
    intro W W' sid c askId w h
    dsimp only [step, execStep, execExtAct] at h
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
          split at h
          · cases h
          · rename_i hOpen
            split at h
            · cases h
            · split at h
              · cases h
              · rename_i hVal
                have hValT : validEscalation W.F (fold W.F W.logs) ask.chan ask.askId ask.req w = true := by
                  cases hv : validEscalation W.F (fold W.F W.logs) ask.chan ask.askId ask.req w with
                  | true => rfl
                  | false => rw [validTriageBoundary, hv] at hVal; simp at hVal
                refine ⟨ask, rfl, Classical.byContradiction hOpen, hValT, ?_⟩
                intro obsId hW
                subst hW
                unfold validEscalation at hValT
                simp only [Bool.and_eq_true, List.any_eq_true, decide_eq_true_eq] at hValT
                rcases hValT with ⟨hObsT, ⟨o, hoMem, ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩⟩⟩
                exact ⟨hObsT, o, hoMem, h1, h2, h3, h4⟩
  · -- 1b. Agent floorEscalation
    intro W W' idx env c askId w allocs hGet hStep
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
            (.replyAndTriage c askId (.floorEscalation w)) with
        | none => rw [hAct] at hStep; cases hStep
        | some _ =>
          dsimp only [execAgentAction] at hAct
          cases hCh : assocLookup (fold W.F W.logs).chans c with
          | none => rw [hCh] at hAct; cases hAct
          | some cm =>
            cases hAsk : assocLookup (fold W.F W.logs).asks (c, askId) with
            | none => rw [hCh, hAsk] at hAct; cases hAct
            | some ask =>
              rw [hCh, hAsk] at hAct; dsimp only at hAct
              split at hAct
              · cases hAct
              · rename_i hOpen
                split at hAct
                · cases hAct
                · split at hAct
                  · cases hAct
                  · rename_i hVal
                    have hValT : validEscalation W.F (fold W.F W.logs) ask.chan ask.askId ask.req w = true := by
                      cases hv : validEscalation W.F (fold W.F W.logs) ask.chan ask.askId ask.req w with
                      | true => rfl
                      | false => rw [validTriageBoundary, hv] at hVal; simp at hVal
                    exact ⟨ask, rfl, Classical.byContradiction hOpen, hValT⟩
  · -- 2a. Human fake escalation refused
    intro W sid c askId ask w hAsk hPrims hExt hNoObs
    dsimp only [execStep, execExtAct]
    cases activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rfl
    | some pm =>
      cases assocLookup (fold W.F W.logs).chans c with
      | none => rfl
      | some cm =>
        rw [hAsk]; dsimp only
        split
        · rfl
        · split
          · rfl
          · have hF := validEscalation_false_of_covered_unobstructed W.F (fold W.F W.logs)
              ask.chan ask.askId ask.req w hPrims hExt hNoObs
            simp [validTriageBoundary, hF]
  · -- 2b. Agent fake escalation refused
    intro W idx c askId ask w allocs hAsk hPrims hExt hNoObs
    dsimp only [execStep, execAutoAct]
    cases W.qReact[idx]? with
    | none => rfl
    | some env =>
      dsimp only
      split
      · rfl
      · cases reactEnvAuthorized (fold W.F W.logs) W.tau env with
        | none => rfl
        | some r =>
          rcases r with ⟨root, effR, chain⟩
          have hF := validEscalation_false_of_covered_unobstructed W.F (fold W.F W.logs)
            ask.chan ask.askId ask.req w hPrims hExt hNoObs
          have hActNone : execAgentAction W (fold W.F W.logs) env.agentId env.agentDelId root effR chain
              (.replyAndTriage c askId (.floorEscalation w)) = none := by
            dsimp only [execAgentAction]
            cases assocLookup (fold W.F W.logs).chans c with
            | none => rfl
            | some cm2 =>
              rw [hAsk]; dsimp only
              split
              · rfl
              · split
                · rfl
                · simp [validTriageBoundary, hF]
          dsimp only; rw [hActNone]
  · -- 3. Cross-channel / cross-ask obstruction replay refused
    intro W sid c askId ask obsId hAsk hNoMatch
    have hValF : validEscalation W.F (fold W.F W.logs) ask.chan ask.askId ask.req (.boundObstruction obsId) = false := by
      unfold validEscalation; dsimp only
      cases hAny : (fold W.F W.logs).obstructions.any (fun o =>
          decide (o.obsId = obsId) && decide (o.boundChan = ask.chan) &&
          decide (o.boundAskId = ask.askId) && decide (o.boundReq = ask.req)) with
      | false => simp
      | true =>
        exfalso
        rw [List.any_eq_true] at hAny
        rcases hAny with ⟨o, hoMem, hCond⟩
        simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
        rcases hNoMatch o hoMem hCond.1.1.1 with hNe | hNe | hNe
        · exact hNe hCond.1.1.2
        · exact hNe hCond.1.2
        · exact hNe hCond.2
    dsimp only [execStep, execExtAct]
    cases activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rfl
    | some pm =>
      cases assocLookup (fold W.F W.logs).chans c with
      | none => rfl
      | some cm =>
        rw [hAsk]; dsimp only
        split
        · rfl
        · split
          · rfl
          · simp [validTriageBoundary, hValF]
  · -- 4. RecordFloorObstruction
    intro W W' obsId c askId req reason h
    dsimp only [step, execStep, execExtAct] at h
    split at h
    · cases h
    · split at h
      · cases h
      · rename_i hObs
        cases hAsk : assocLookup (fold W.F W.logs).asks (c, askId) with
        | none => rw [hAsk] at h; cases h
        | some ask =>
          rw [hAsk] at h; dsimp only at h
          split at h
          · cases h
          · rename_i hReqEq
            have hObsTrue : W.F.floorObstructed req = true := by
              cases ho : W.F.floorObstructed req <;> simp_all
            exact ⟨hObsTrue, ask, rfl, Classical.byContradiction hReqEq⟩
  · -- 5a. Human duplicate triage refused
    intro W sid c askId ask b hAsk hTri
    dsimp only [execStep, execExtAct]
    cases activeHumanSession (fold W.F W.logs) W.tau sid with
    | none => rfl
    | some pm =>
      cases assocLookup (fold W.F W.logs).chans c with
      | none => rfl
      | some cm =>
        rw [hAsk]; dsimp only; simp [hTri]
  · -- 5b. Agent duplicate triage refused
    intro W idx c askId ask b allocs hAsk hTri
    dsimp only [execStep, execAutoAct]
    cases W.qReact[idx]? with
    | none => rfl
    | some env =>
      dsimp only
      split
      · rfl
      · cases reactEnvAuthorized (fold W.F W.logs) W.tau env with
        | none => rfl
        | some r =>
          rcases r with ⟨root, effR, chain⟩
          have hActNone : execAgentAction W (fold W.F W.logs) env.agentId env.agentDelId root effR chain
              (.replyAndTriage c askId b) = none := by
            dsimp only [execAgentAction]
            cases assocLookup (fold W.F W.logs).chans c with
            | none => rfl
            | some cm2 => rw [hAsk]; dsimp only; simp [hTri]
          dsimp only; rw [hActNone]
  · -- 6a. AnswerableNow enforces canReadPtrJoint
    intro W W' sid c askId ptr h
    dsimp only [step, execStep, execExtAct] at h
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
          split at h
          · cases h
          · split at h
            · cases h
            · split at h
              · cases h
              · rename_i hVal
                have hValT : canReadPtrJoint (fold W.F W.logs) W.tau (.hum pm.1) ask.requester ptr = true := by
                  cases hv : canReadPtrJoint (fold W.F W.logs) W.tau (.hum pm.1) ask.requester ptr with
                  | true => rfl
                  | false => rw [validTriageBoundary, hv] at hVal; simp at hVal
                exact ⟨pm, ask, rfl, rfl, hValT⟩
  · -- 6b. resolveViewJoint non-interference
    intro m1 m2 τ a1 a2 v sym kOpt hViews hScope hJointPrefix hJointRev
    unfold resolveViewJoint
    rw [hViews]
    exact resolveViewJointAux_noninterference m1 m2 τ a1 a2 sym hViews hScope hJointPrefix hJointRev
      m2.views.length v kOpt []

private def o11bDraft : BundleIds := { str := ⟨95⟩, scp := ⟨95⟩, vw := ⟨95⟩, ch := ⟨95⟩ }
private def o11ReqInland : TaskReq := { tag := ⟨1⟩, reqPrims := [Falsify.primPure, Falsify.primByteIngest], reqExtPrims := [Falsify.primByteIngest] }
private def o11ReqFloor : TaskReq := { tag := ⟨2⟩, reqPrims := [Falsify.primPure, Falsify.primGpuShader], reqExtPrims := [Falsify.primGpuShader] }

private def o11Acts : List Act :=
  [ Falsify.loginAct Falsify.hM1 1
  , Falsify.loginAct Falsify.hU1 2
  , .ext (.createBundle ⟨1⟩ o11bDraft (.priv Falsify.hM1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨1⟩ o11bDraft.str ⟨900⟩ (.doc (.str "existing-tool")) [] none [])
  , .ext (.proposePromotion ⟨1⟩ Falsify.rootBundle.ch ⟨90⟩ [(⟨1⟩, ⟨900⟩)])
  , .ext (.approvePromotion ⟨1⟩ Falsify.rootBundle.ch ⟨90⟩ [(⟨1⟩, ⟨900⟩)])
  , .ext (.commitPromotion ⟨1⟩ Falsify.rootBundle.ch Falsify.rootBundle.str ⟨90⟩ [(⟨1⟩, ⟨900⟩)] [])
  , .ext (.submitAsk ⟨2⟩ Falsify.rootBundle.ch ⟨1⟩ (.bilateral Falsify.hU1 Falsify.hM1) o11ReqInland (.str "inland") [])
  , .ext (.submitAsk ⟨2⟩ Falsify.rootBundle.ch ⟨2⟩ (.bilateral Falsify.hU1 Falsify.hM1) o11ReqFloor (.str "gpu") [])
  , .ext (.submitAsk ⟨2⟩ Falsify.rootBundle.ch ⟨5⟩ (.bilateral Falsify.hU1 Falsify.hM1) o11ReqInland (.str "ans") [])
  , .ext (.replyAndTriage ⟨1⟩ Falsify.rootBundle.ch ⟨1⟩ (.internalWorkflow subTagPolicyBlocked [] none))
  , .ext (.replyAndTriage ⟨1⟩ Falsify.rootBundle.ch ⟨2⟩ (.floorEscalation (.missingPrimitive Falsify.primGpuShader)))
  , .ext (.replyAndTriage ⟨1⟩ Falsify.rootBundle.ch ⟨5⟩ (.answerableNow (.revPtr ⟨900⟩))) ]

private def o11Pred (W' : World) : Bool :=
  decide (W'.logs.escLog.length = 1) &&
  match assocLookup (fold W'.F W'.logs).asks (Falsify.rootBundle.ch, ⟨5⟩) with
  | some a => decide (a.status = .triaged)
  | none => false

private theorem o11Check_ok : traceMatches Falsify.W0 o11Acts o11Pred = true := rfl

/-- Paired Non-Vacuity Reachability Witness for O11 (`H9` + all 3 valid triage boundaries). -/
theorem Reach_AllThreeBoundaries_And_ValidEscalation :
    Falsify.check_H9_FakeEscalation = true ∧
    ∃ W', Reachable Falsify.W0 W' ∧
      W'.logs.escLog.length = 1 ∧
      (match assocLookup (fold W'.F W'.logs).asks (Falsify.rootBundle.ch, ⟨5⟩) with
       | some a => a.status = .triaged
       | none => False) := by
  refine ⟨Falsify.gear4A_H9, ?_⟩
  rcases reachable_of_traceMatches Falsify.W0 o11Acts o11Pred o11Check_ok with ⟨W', hReach, hPred⟩
  refine ⟨W', hReach, ?_, ?_⟩
  · unfold o11Pred at hPred
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hPred
    exact hPred.1
  · unfold o11Pred at hPred
    cases hA : assocLookup (fold W'.F W'.logs).asks (Falsify.rootBundle.ch, ⟨5⟩) with
    | none => rw [hA] at hPred; simp at hPred
    | some a =>
      rw [hA] at hPred
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hPred
      exact hPred.2

#print axioms Safe_InboundChannelIsolation_AntiSpoof_And_Quota
#print axioms Reach_DualAskTriageUnderFlood
#print axioms Safe_TOCTOUFree_And_DepClosedPromotion
#print axioms Reach_Promotion_SwapReject_CloseAndCommit
#print axioms Safe_PinnedStability_LiveTracking_And_LosslessOverride
#print axioms Reach_EvolutionSpectrum_PinLiveOverrideRetract
#print axioms Safe_KDeepComposition_CycleTermination_And_NoLaundering
#print axioms Reach_KDeepProtocol_And_ConcurrentCycleRecovery
#print axioms Safe_AsyncPermissionSkew_NonExposure
#print axioms Reach_AsyncGrantWindow_And_RevokedInFlightDrop
#print axioms Safe_UnfakeableExternalEscalation
#print axioms Reach_AllThreeBoundaries_And_ValidEscalation

end Softland.TheoremsProtocol

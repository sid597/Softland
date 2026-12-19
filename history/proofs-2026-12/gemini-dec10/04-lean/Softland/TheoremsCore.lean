/-
  Softland/TheoremsCore.lean
  Wave 2B Unbounded Machine-Checked Theorem Suite: O1-O5.

  Pure Lean 4 (no Mathlib, complete kernel-checked proofs only).
  Every safety theorem (`Safe_*`) is proved for arbitrary N principals, arbitrary
  K-deep graphs, arbitrary untrusted `Prog`, and unbounded log length, and paired
  with its non-vacuity reachability witness (`Reach_*`) on the exact same `step`.
-/

import Softland.Step
import Softland.Falsify

namespace Softland.TheoremsCore

open Softland
open Softland.Falsify

/-! ## Shared Trace, Reachability, & AssocMap Combinators -/

def execTrace : World → List Act → Option World
  | W, [] => some W
  | W, a :: rest =>
      match execStep W a with
      | none => none
      | some W' => execTrace W' rest

theorem Reachable.trans {W₀ W₁ W₂ : World}
    (h1 : Reachable W₀ W₁) (h2 : Reachable W₁ W₂) : Reachable W₀ W₂ := by
  induction h2 with
  | refl => exact h1
  | tail _ hstep ih => exact Reachable.tail ih hstep

theorem Reachable.single {W₀ W₁ : World} {a : Act} (h : step W₀ a W₁) :
    Reachable W₀ W₁ :=
  Reachable.tail (Reachable.refl W₀) h

theorem execTrace_reachable (acts : List Act) (W₀ W₁ : World)
    (h : execTrace W₀ acts = some W₁) : Reachable W₀ W₁ := by
  induction acts generalizing W₀ with
  | nil =>
    simp [execTrace] at h; subst h; exact Reachable.refl W₀
  | cons a rest ih =>
    simp only [execTrace] at h
    cases hs : execStep W₀ a with
    | none => rw [hs] at h; cases h
    | some Wm =>
      rw [hs] at h
      exact Reachable.trans (Reachable.single hs) (ih Wm h)

theorem reachable_preserves_F {W₀ W : World} (h : Reachable W₀ W) :
    W.F = W₀.F := by
  induction h with
  | refl => rfl
  | tail _ hstep ih => exact (step_preserves_F hstep).trans ih

theorem assocLookup_mem {α β : Type} [DecidableEq α] {m : List (α × β)} {k : α} {v : β}
    (h : assocLookup m k = some v) : (k, v) ∈ m := by
  induction m with
  | nil => cases h
  | cons kv rest ih =>
    rcases kv with ⟨k', v'⟩
    dsimp [assocLookup] at h
    split at h
    · rename_i heq; cases h; subst heq; exact List.mem_cons_self
    · exact List.mem_cons_of_mem _ (ih h)

theorem mem_assocKeys_of_mem {α β : Type} {m : List (α × β)} {k : α} {v : β}
    (h : (k, v) ∈ m) : k ∈ assocKeys m :=
  List.mem_map.mpr ⟨(k, v), h, rfl⟩

theorem assocLookup_isSome_of_mem_keys {α β : Type} [DecidableEq α]
    {m : List (α × β)} {k : α} (h : k ∈ assocKeys m) :
    ∃ v, assocLookup m k = some v := by
  induction m with
  | nil => simp [assocKeys] at h
  | cons kv rest ih =>
    rcases kv with ⟨k', v'⟩
    simp only [assocKeys, List.map_cons, List.mem_cons] at h
    dsimp [assocLookup]
    by_cases heq : k' = k
    · subst heq; exact ⟨v', by simp⟩
    · simp only [heq, ↓reduceIte]
      cases h with
      | inl hEq => exact absurd hEq.symm heq
      | inr hTail => exact ih hTail

theorem mem_assocKeys_assocSet_iff {α β : Type} [DecidableEq α]
    (m : List (α × β)) (k k' : α) (v : β) :
    k' ∈ assocKeys (assocSet m k v) ↔ k' = k ∨ k' ∈ assocKeys m := by
  induction m with
  | nil => simp [assocSet, assocKeys]
  | cons kv rest ih =>
    rcases kv with ⟨k0, v0⟩
    unfold assocSet
    by_cases h : k0 = k
    · subst h
      simp only [↓reduceIte, assocKeys, List.map_cons, List.mem_cons]
      constructor
      · rintro (rfl | hm)
        · exact Or.inl rfl
        · exact Or.inr (Or.inr hm)
      · rintro (rfl | rfl | hm)
        · exact Or.inl rfl
        · exact Or.inl rfl
        · exact Or.inr hm
    · simp only [h, ↓reduceIte]
      change k' ∈ k0 :: assocKeys (assocSet rest k v) ↔ k' = k ∨ k' ∈ k0 :: assocKeys rest
      simp only [List.mem_cons, ih]
      constructor
      · rintro (rfl | rfl | hm)
        · exact Or.inr (Or.inl rfl)
        · exact Or.inl rfl
        · exact Or.inr (Or.inr hm)
      · rintro (rfl | rfl | hm)
        · exact Or.inr (Or.inl rfl)
        · exact Or.inl rfl
        · exact Or.inr (Or.inr hm)

theorem nodup_assocKeys_assocSet {α β : Type} [DecidableEq α]
    (m : List (α × β)) (k : α) (v : β) (hnd : (assocKeys m).Nodup) :
    (assocKeys (assocSet m k v)).Nodup := by
  induction m with
  | nil => simp [assocSet, assocKeys]
  | cons kv rest ih =>
    rcases kv with ⟨k0, v0⟩
    change (k0 :: assocKeys rest).Nodup at hnd
    rw [List.nodup_cons] at hnd
    rcases hnd with ⟨hNotMem, hndRest⟩
    unfold assocSet
    by_cases h : k0 = k
    · subst h
      simp only [↓reduceIte]
      change (k0 :: assocKeys rest).Nodup
      exact List.nodup_cons.mpr ⟨hNotMem, hndRest⟩
    · simp only [h, ↓reduceIte]
      change (k0 :: assocKeys (assocSet rest k v)).Nodup
      rw [List.nodup_cons]
      refine ⟨?_, ih hndRest⟩
      rw [mem_assocKeys_assocSet_iff]
      rintro (rfl | hm)
      · exact h rfl
      · exact hNotMem hm

theorem mem_assocSet_or {α β : Type} [DecidableEq α]
    {m : List (α × β)} {k k' : α} {v v' : β}
    (h : (k', v') ∈ assocSet m k v) :
    (k' = k ∧ v' = v) ∨ (k', v') ∈ m := by
  induction m with
  | nil => simp [assocSet] at h; exact Or.inl h
  | cons kv rest ih =>
    rcases kv with ⟨k0, v0⟩
    unfold assocSet at h
    by_cases heq : k0 = k
    · subst heq
      simp only [↓reduceIte, List.mem_cons, Prod.mk.injEq] at h
      cases h with
      | inl h1 => exact Or.inl h1
      | inr h2 => exact Or.inr (List.mem_cons_of_mem _ h2)
    · simp only [heq, ↓reduceIte, List.mem_cons, Prod.mk.injEq] at h
      cases h with
      | inl h1 => rcases h1 with ⟨rfl, rfl⟩; exact Or.inr List.mem_cons_self
      | inr h2 =>
        cases ih h2 with
        | inl hL => exact Or.inl hL
        | inr hR => exact Or.inr (List.mem_cons_of_mem _ hR)

theorem mem_of_assocLookup_nodup {α β : Type} [DecidableEq α]
    {m : List (α × β)} (hnd : (assocKeys m).Nodup) {k : α} {v : β}
    (hMem : (k, v) ∈ m) : assocLookup m k = some v := by
  induction m with
  | nil => cases hMem
  | cons kv rest ih =>
    rcases kv with ⟨k', v'⟩
    simp only [assocKeys, List.map_cons, List.nodup_cons] at hnd
    rcases hnd with ⟨hNotMem, hndRest⟩
    dsimp [assocLookup]
    cases hMem with
    | head => simp
    | tail _ ht =>
      have hne : k' ≠ k := by
        intro heq; subst heq; exact hNotMem (mem_assocKeys_of_mem ht)
      simp [hne, ih hndRest ht]

theorem assocSet_split_of_lookup {α β : Type} [DecidableEq α]
    {m : List (α × β)} {k : α} {v v' : β}
    (hnd : (assocKeys m).Nodup) (hL : assocLookup m k = some v) :
    ∃ pre post,
      m = pre ++ (k, v) :: post ∧
      assocSet m k v' = pre ++ (k, v') :: post ∧
      k ∉ assocKeys pre ∧ k ∉ assocKeys post := by
  induction m with
  | nil => cases hL
  | cons kv rest ih =>
    rcases kv with ⟨k0, v0⟩
    simp only [assocKeys, List.map_cons, List.nodup_cons] at hnd
    rcases hnd with ⟨hNotMem, hndRest⟩
    dsimp [assocLookup] at hL
    by_cases heq : k0 = k
    · subst heq
      simp only [↓reduceIte, Option.some.injEq] at hL; subst hL
      refine ⟨[], rest, rfl, ?_, by simp [assocKeys], hNotMem⟩
      simp [assocSet]
    · simp only [heq, ↓reduceIte] at hL
      rcases ih hndRest hL with ⟨pre, post, hEq, hSet, hPre, hPost⟩
      refine ⟨(k0, v0) :: pre, post, by simp [hEq], ?_, ?_, hPost⟩
      · simp [assocSet, heq, hSet]
      · change k ∉ k0 :: assocKeys pre
        simp [hPre, Ne.symm heq]

/-! ## Fold Projection & Separation Lemmas -/

theorem foldl_applyWriteEvent_preserves_auth_fields
    (s : StreamId) (evs : List WriteEvent) (m : MatState) :
    let m' := evs.foldl (applyWriteEvent s) m
    m'.creds = m.creds ∧
    m'.humRecs = m.humRecs ∧
    m'.scopeRecs = m.scopeRecs ∧
    m'.sessions = m.sessions ∧
    m'.revokedSessions = m.revokedSessions ∧
    m'.vouched = m.vouched ∧
    m'.approvedEnrolls = m.approvedEnrolls ∧
    m'.delegations = m.delegations ∧
    m'.revokedDels = m.revokedDels ∧
    m'.delUses = m.delUses ∧
    m'.clock = m.clock ∧
    m'.rootIds = m.rootIds := by
  induction evs generalizing m with
  | nil => exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  | cons ev rest ih =>
    simp only [List.foldl_cons]
    have h1 :
      let m1 := applyWriteEvent s m ev
      m1.creds = m.creds ∧ m1.humRecs = m.humRecs ∧ m1.scopeRecs = m.scopeRecs ∧
      m1.sessions = m.sessions ∧ m1.revokedSessions = m.revokedSessions ∧
      m1.vouched = m.vouched ∧ m1.approvedEnrolls = m.approvedEnrolls ∧
      m1.delegations = m.delegations ∧ m1.revokedDels = m.revokedDels ∧
      m1.delUses = m.delUses ∧ m1.clock = m.clock ∧ m1.rootIds = m.rootIds := by
      rcases ev with ⟨_, _, pay⟩
      cases pay <;> dsimp [applyWriteEvent] <;>
        repeat (first | split | exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩)
    rcases ih (applyWriteEvent s m ev) with ⟨c1, hr1, sr1, s1, rs1, v1, ae1, d1, rd1, du1, cl1, ri1⟩
    rcases h1 with ⟨c0, hr0, sr0, s0, rs0, v0, ae0, d0, rd0, du0, cl0, ri0⟩
    exact ⟨c1.trans c0, hr1.trans hr0, sr1.trans sr0, s1.trans s0, rs1.trans rs0,
           v1.trans v0, ae1.trans ae0, d1.trans d0, rd1.trans rd0, du1.trans du0,
           cl1.trans cl0, ri1.trans ri0⟩

theorem foldl_writeLogs_preserves_auth_fields
    (wls : List (StreamId × List WriteEvent)) (m : MatState) :
    let m' := wls.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc) m
    m'.creds = m.creds ∧
    m'.humRecs = m.humRecs ∧
    m'.scopeRecs = m.scopeRecs ∧
    m'.sessions = m.sessions ∧
    m'.revokedSessions = m.revokedSessions ∧
    m'.vouched = m.vouched ∧
    m'.approvedEnrolls = m.approvedEnrolls ∧
    m'.delegations = m.delegations ∧
    m'.revokedDels = m.revokedDels ∧
    m'.delUses = m.delUses ∧
    m'.clock = m.clock ∧
    m'.rootIds = m.rootIds := by
  induction wls generalizing m with
  | nil => exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  | cons pair rest ih =>
    rcases pair with ⟨s, evs⟩
    simp only [List.foldl_cons]
    have h0 := foldl_applyWriteEvent_preserves_auth_fields s evs m
    have h1 := ih (evs.foldl (applyWriteEvent s) m)
    exact ⟨h1.1.trans h0.1, h1.2.1.trans h0.2.1, h1.2.2.1.trans h0.2.2.1,
           h1.2.2.2.1.trans h0.2.2.2.1, h1.2.2.2.2.1.trans h0.2.2.2.2.1,
           h1.2.2.2.2.2.1.trans h0.2.2.2.2.2.1, h1.2.2.2.2.2.2.1.trans h0.2.2.2.2.2.2.1,
           h1.2.2.2.2.2.2.2.1.trans h0.2.2.2.2.2.2.2.1, h1.2.2.2.2.2.2.2.2.1.trans h0.2.2.2.2.2.2.2.2.1,
           h1.2.2.2.2.2.2.2.2.2.1.trans h0.2.2.2.2.2.2.2.2.2.1,
           h1.2.2.2.2.2.2.2.2.2.2.1.trans h0.2.2.2.2.2.2.2.2.2.2.1,
           h1.2.2.2.2.2.2.2.2.2.2.2.trans h0.2.2.2.2.2.2.2.2.2.2.2⟩

theorem foldl_applyChanEvent_preserves_auth_and_write_fields
    (c : ChanId) (evs : List ChanEvent) (m : MatState) :
    let m' := evs.foldl (applyChanEvent c) m
    m'.creds = m.creds ∧
    m'.humRecs = m.humRecs ∧
    m'.scopeRecs = m.scopeRecs ∧
    m'.sessions = m.sessions ∧
    m'.revokedSessions = m.revokedSessions ∧
    m'.scopes = m.scopes ∧
    m'.streams = m.streams ∧
    m'.views = m.views ∧
    m'.chans = m.chans ∧
    m'.revs = m.revs ∧
    m'.revAnchors = m.revAnchors ∧
    m'.rawWriteLogs = m.rawWriteLogs := by
  induction evs generalizing m with
  | nil => exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  | cons ev rest ih =>
    simp only [List.foldl_cons]
    have h0 :
      let m1 := applyChanEvent c m ev
      m1.creds = m.creds ∧ m1.humRecs = m.humRecs ∧ m1.scopeRecs = m.scopeRecs ∧
      m1.sessions = m.sessions ∧ m1.revokedSessions = m.revokedSessions ∧
      m1.scopes = m.scopes ∧ m1.streams = m.streams ∧ m1.views = m.views ∧
      m1.chans = m.chans ∧ m1.revs = m.revs ∧ m1.revAnchors = m.revAnchors ∧
      m1.rawWriteLogs = m.rawWriteLogs := by
      cases ev <;> dsimp [applyChanEvent] <;>
        repeat (first | split | exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩)
    have h1 := ih (applyChanEvent c m ev)
    exact ⟨h1.1.trans h0.1, h1.2.1.trans h0.2.1, h1.2.2.1.trans h0.2.2.1,
           h1.2.2.2.1.trans h0.2.2.2.1, h1.2.2.2.2.1.trans h0.2.2.2.2.1,
           h1.2.2.2.2.2.1.trans h0.2.2.2.2.2.1, h1.2.2.2.2.2.2.1.trans h0.2.2.2.2.2.2.1,
           h1.2.2.2.2.2.2.2.1.trans h0.2.2.2.2.2.2.2.1, h1.2.2.2.2.2.2.2.2.1.trans h0.2.2.2.2.2.2.2.2.1,
           h1.2.2.2.2.2.2.2.2.2.1.trans h0.2.2.2.2.2.2.2.2.2.1,
           h1.2.2.2.2.2.2.2.2.2.2.1.trans h0.2.2.2.2.2.2.2.2.2.2.1,
           h1.2.2.2.2.2.2.2.2.2.2.2.trans h0.2.2.2.2.2.2.2.2.2.2.2⟩

theorem foldl_inLogs_preserves_auth_and_write_fields
    (ils : List (ChanId × List ChanEvent)) (m : MatState) :
    let m' := ils.foldl (fun acc (c, evs) => evs.foldl (applyChanEvent c) acc) m
    m'.creds = m.creds ∧
    m'.humRecs = m.humRecs ∧
    m'.scopeRecs = m.scopeRecs ∧
    m'.sessions = m.sessions ∧
    m'.revokedSessions = m.revokedSessions ∧
    m'.scopes = m.scopes ∧
    m'.streams = m.streams ∧
    m'.views = m.views ∧
    m'.chans = m.chans ∧
    m'.revs = m.revs ∧
    m'.revAnchors = m.revAnchors ∧
    m'.rawWriteLogs = m.rawWriteLogs := by
  induction ils generalizing m with
  | nil => exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  | cons pair rest ih =>
    rcases pair with ⟨c, evs⟩
    simp only [List.foldl_cons]
    have h0 := foldl_applyChanEvent_preserves_auth_and_write_fields c evs m
    have h1 := ih (evs.foldl (applyChanEvent c) m)
    exact ⟨h1.1.trans h0.1, h1.2.1.trans h0.2.1, h1.2.2.1.trans h0.2.2.1,
           h1.2.2.2.1.trans h0.2.2.2.1, h1.2.2.2.2.1.trans h0.2.2.2.2.1,
           h1.2.2.2.2.2.1.trans h0.2.2.2.2.2.1, h1.2.2.2.2.2.2.1.trans h0.2.2.2.2.2.2.1,
           h1.2.2.2.2.2.2.2.1.trans h0.2.2.2.2.2.2.2.1, h1.2.2.2.2.2.2.2.2.1.trans h0.2.2.2.2.2.2.2.2.1,
           h1.2.2.2.2.2.2.2.2.2.1.trans h0.2.2.2.2.2.2.2.2.2.1,
           h1.2.2.2.2.2.2.2.2.2.2.1.trans h0.2.2.2.2.2.2.2.2.2.2.1,
           h1.2.2.2.2.2.2.2.2.2.2.2.trans h0.2.2.2.2.2.2.2.2.2.2.2⟩

theorem fold_auth_fields_eq_authFold (F : FloorConfig) (logs : Logs) :
    let ma := logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs)
    let m := fold F logs
    m.creds = ma.creds ∧
    m.humRecs = ma.humRecs ∧
    m.scopeRecs = ma.scopeRecs ∧
    m.sessions = ma.sessions ∧
    m.revokedSessions = ma.revokedSessions := by
  unfold fold; dsimp
  have hw := foldl_writeLogs_preserves_auth_fields logs.writeLogs
    (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs))
  have hi := foldl_inLogs_preserves_auth_and_write_fields logs.inLogs
    (logs.writeLogs.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc)
      (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs)))
  exact ⟨hi.1.trans hw.1, hi.2.1.trans hw.2.1, hi.2.2.1.trans hw.2.2.1,
         hi.2.2.2.1.trans hw.2.2.2.1, hi.2.2.2.2.1.trans hw.2.2.2.2.1⟩

theorem authFold_auth_fields_indep_writeLogs (F : FloorConfig) (authLog : List AuthEvent)
    (wls₁ wls₂ : List (StreamId × List WriteEvent)) :
    let m1 := authLog.foldl applyAuthEvent (initMatState F wls₁)
    let m2 := authLog.foldl applyAuthEvent (initMatState F wls₂)
    m1.creds = m2.creds ∧
    m1.humRecs = m2.humRecs ∧
    m1.scopeRecs = m2.scopeRecs ∧
    m1.sessions = m2.sessions ∧
    m1.revokedSessions = m2.revokedSessions := by
  suffices ∀ (m1 m2 : MatState),
      m1.creds = m2.creds ∧ m1.humRecs = m2.humRecs ∧ m1.scopeRecs = m2.scopeRecs ∧
      m1.sessions = m2.sessions ∧ m1.revokedSessions = m2.revokedSessions →
      let r1 := authLog.foldl applyAuthEvent m1
      let r2 := authLog.foldl applyAuthEvent m2
      r1.creds = r2.creds ∧ r1.humRecs = r2.humRecs ∧ r1.scopeRecs = r2.scopeRecs ∧
      r1.sessions = r2.sessions ∧ r1.revokedSessions = r2.revokedSessions by
    exact this (initMatState F wls₁) (initMatState F wls₂) ⟨rfl, rfl, rfl, rfl, rfl⟩
  induction authLog with
  | nil => intro m1 m2 h; exact h
  | cons ev rest ih =>
    intro m1 m2 ⟨hc, hhr, hsr, hs, hrs⟩
    simp only [List.foldl_cons]
    apply ih
    cases ev <;> dsimp [applyAuthEvent]
    all_goals try exact ⟨hc, hhr, hsr, hs, hrs⟩
    all_goals try (rw [hc, hhr]; exact ⟨rfl, rfl, hsr, hs, hrs⟩)
    all_goals try (rw [hc]; exact ⟨rfl, hhr, hsr, hs, hrs⟩)
    all_goals try (rw [hs]; exact ⟨hc, hhr, hsr, rfl, hrs⟩)
    all_goals try (rw [hrs]; exact ⟨hc, hhr, hsr, hs, rfl⟩)
    all_goals try (rw [hsr]; exact ⟨hc, hhr, rfl, hs, hrs⟩)
    all_goals (split <;> rw [hsr] <;> exact ⟨hc, hhr, rfl, hs, hrs⟩)

theorem fold_auth_fields_indep_of_writeLogs_inLogs (F : FloorConfig) (L₁ L₂ : Logs)
    (hAuth : L₁.authLog = L₂.authLog) :
    (fold F L₁).creds = (fold F L₂).creds ∧
    (fold F L₁).humRecs = (fold F L₂).humRecs ∧
    (fold F L₁).scopeRecs = (fold F L₂).scopeRecs ∧
    (fold F L₁).sessions = (fold F L₂).sessions ∧
    (fold F L₁).revokedSessions = (fold F L₂).revokedSessions := by
  have h1 := fold_auth_fields_eq_authFold F L₁
  have h2 := fold_auth_fields_eq_authFold F L₂
  have h3 := authFold_auth_fields_indep_writeLogs F L₁.authLog L₁.writeLogs L₂.writeLogs
  rw [← hAuth] at h2
  exact ⟨h1.1.trans (h3.1.trans h2.1.symm),
         h1.2.1.trans (h3.2.1.trans h2.2.1.symm),
         h1.2.2.1.trans (h3.2.2.1.trans h2.2.2.1.symm),
         h1.2.2.2.1.trans (h3.2.2.2.1.trans h2.2.2.2.1.symm),
         h1.2.2.2.2.trans (h3.2.2.2.2.trans h2.2.2.2.2.symm)⟩

theorem fold_auth_append (F : FloorConfig) (logs : Logs) (ev : AuthEvent) :
    let m := fold F logs
    let m' := fold F (appendAuthEvent logs ev)
    let ma := applyAuthEvent m ev
    m'.creds = ma.creds ∧
    m'.humRecs = ma.humRecs ∧
    m'.scopeRecs = ma.scopeRecs ∧
    m'.sessions = ma.sessions ∧
    m'.revokedSessions = ma.revokedSessions := by
  have h0 := fold_auth_fields_eq_authFold F logs
  have h1 := fold_auth_fields_eq_authFold F (appendAuthEvent logs ev)
  dsimp [appendAuthEvent] at h1
  rw [List.foldl_append] at h1
  dsimp at h1
  have hStep : ∀ (a b : MatState),
      a.creds = b.creds ∧ a.humRecs = b.humRecs ∧ a.scopeRecs = b.scopeRecs ∧
      a.sessions = b.sessions ∧ a.revokedSessions = b.revokedSessions →
      let a' := applyAuthEvent a ev
      let b' := applyAuthEvent b ev
      a'.creds = b'.creds ∧ a'.humRecs = b'.humRecs ∧ a'.scopeRecs = b'.scopeRecs ∧
      a'.sessions = b'.sessions ∧ a'.revokedSessions = b'.revokedSessions := by
    intro a b ⟨hc, hhr, hsr, hs, hrs⟩
    cases ev <;> dsimp [applyAuthEvent]
    all_goals try exact ⟨hc, hhr, hsr, hs, hrs⟩
    all_goals try (rw [hc, hhr]; exact ⟨rfl, rfl, hsr, hs, hrs⟩)
    all_goals try (rw [hc]; exact ⟨rfl, hhr, hsr, hs, hrs⟩)
    all_goals try (rw [hs]; exact ⟨hc, hhr, hsr, rfl, hrs⟩)
    all_goals try (rw [hrs]; exact ⟨hc, hhr, hsr, hs, rfl⟩)
    all_goals try (rw [hsr]; exact ⟨hc, hhr, rfl, hs, hrs⟩)
    all_goals (split <;> rw [hsr] <;> exact ⟨hc, hhr, rfl, hs, hrs⟩)
  have hEq := hStep _ _ ⟨h0.1.symm, h0.2.1.symm, h0.2.2.1.symm, h0.2.2.2.1.symm, h0.2.2.2.2.symm⟩
  exact ⟨h1.1.trans hEq.1, h1.2.1.trans hEq.2.1, h1.2.2.1.trans hEq.2.2.1,
         h1.2.2.2.1.trans hEq.2.2.2.1, h1.2.2.2.2.trans hEq.2.2.2.2⟩

theorem foldl_auth_preserves_write_fields (authLog : List AuthEvent) (m : MatState) :
    let m' := authLog.foldl applyAuthEvent m
    m'.scopes = m.scopes ∧ m'.streams = m.streams ∧ m'.views = m.views ∧ m'.chans = m.chans ∧
    m'.rootIds = m.rootIds := by
  induction authLog generalizing m with
  | nil => exact ⟨rfl, rfl, rfl, rfl, rfl⟩
  | cons ev rest ih =>
    simp only [List.foldl_cons]
    have h0 :
      let m1 := applyAuthEvent m ev
      m1.scopes = m.scopes ∧ m1.streams = m.streams ∧ m1.views = m.views ∧ m1.chans = m.chans ∧ m1.rootIds = m.rootIds := by
      cases ev <;> dsimp [applyAuthEvent] <;> repeat (first | split | exact ⟨rfl, rfl, rfl, rfl, rfl⟩)
    have h1 := ih (applyAuthEvent m ev)
    exact ⟨h1.1.trans h0.1, h1.2.1.trans h0.2.1, h1.2.2.1.trans h0.2.2.1,
           h1.2.2.2.1.trans h0.2.2.2.1, h1.2.2.2.2.trans h0.2.2.2.2⟩

theorem applyPolicyUpdate_controlStream (sc : ScopeState) (upd : PolicyUpdate) :
    (applyPolicyUpdate sc upd).controlStream = sc.controlStream := by
  cases upd <;> rfl

theorem applyWriteEvent_eq_write_fields (s : StreamId) (a b : MatState) (ev : WriteEvent)
    (hSc : a.scopes = b.scopes) (hSt : a.streams = b.streams)
    (hV : a.views = b.views) (hC : a.chans = b.chans) (hR : a.rootIds = b.rootIds) :
    (applyWriteEvent s a ev).scopes = (applyWriteEvent s b ev).scopes ∧
    (applyWriteEvent s a ev).streams = (applyWriteEvent s b ev).streams ∧
    (applyWriteEvent s a ev).views = (applyWriteEvent s b ev).views ∧
    (applyWriteEvent s a ev).chans = (applyWriteEvent s b ev).chans ∧
    (applyWriteEvent s a ev).rootIds = (applyWriteEvent s b ev).rootIds := by
  rcases ev with ⟨_, _, pay⟩
  cases pay
  all_goals (
    dsimp [applyWriteEvent]
    try rw [hSt]
    try rw [hSc]
    try rw [hR]
    repeat (first
      | split
      | simp [hSc, hSt, hV, hC, hR]))

theorem fold_write_fields_indep_of_authLog (F : FloorConfig) (L₁ L₂ : Logs)
    (hW : L₁.writeLogs = L₂.writeLogs) :
    (fold F L₁).scopes = (fold F L₂).scopes ∧
    (fold F L₁).streams = (fold F L₂).streams ∧
    (fold F L₁).views = (fold F L₂).views ∧
    (fold F L₁).chans = (fold F L₂).chans := by
  have hStep : ∀ (s : StreamId) (evs : List WriteEvent) (a b : MatState),
      a.scopes = b.scopes ∧ a.streams = b.streams ∧ a.views = b.views ∧ a.chans = b.chans ∧ a.rootIds = b.rootIds →
      let a' := evs.foldl (applyWriteEvent s) a
      let b' := evs.foldl (applyWriteEvent s) b
      a'.scopes = b'.scopes ∧ a'.streams = b'.streams ∧ a'.views = b'.views ∧ a'.chans = b'.chans ∧ a'.rootIds = b'.rootIds := by
    intro s evs
    induction evs with
    | nil => intro a b h; exact h
    | cons ev rest ih =>
      intro a b ⟨hSc, hSt, hV, hC, hR⟩
      simp only [List.foldl_cons]
      exact ih _ _ (applyWriteEvent_eq_write_fields s a b ev hSc hSt hV hC hR)
  have hWls : ∀ (wls : List (StreamId × List WriteEvent)) (a b : MatState),
      a.scopes = b.scopes ∧ a.streams = b.streams ∧ a.views = b.views ∧ a.chans = b.chans ∧ a.rootIds = b.rootIds →
      let a' := wls.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc) a
      let b' := wls.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc) b
      a'.scopes = b'.scopes ∧ a'.streams = b'.streams ∧ a'.views = b'.views ∧ a'.chans = b'.chans ∧ a'.rootIds = b'.rootIds := by
    intro wls
    induction wls with
    | nil => intro a b h; exact h
    | cons pair rest ih =>
      rcases pair with ⟨s, evs⟩
      intro a b h
      simp only [List.foldl_cons]
      exact ih _ _ (hStep s evs a b h)
  unfold fold; dsimp
  rw [← hW]
  have ha1 := foldl_auth_preserves_write_fields L₁.authLog (initMatState F L₁.writeLogs)
  have ha2 := foldl_auth_preserves_write_fields L₂.authLog (initMatState F L₁.writeLogs)
  have hInit : (L₁.authLog.foldl applyAuthEvent (initMatState F L₁.writeLogs)).scopes =
               (L₂.authLog.foldl applyAuthEvent (initMatState F L₁.writeLogs)).scopes ∧
               (L₁.authLog.foldl applyAuthEvent (initMatState F L₁.writeLogs)).streams =
               (L₂.authLog.foldl applyAuthEvent (initMatState F L₁.writeLogs)).streams ∧
               (L₁.authLog.foldl applyAuthEvent (initMatState F L₁.writeLogs)).views =
               (L₂.authLog.foldl applyAuthEvent (initMatState F L₁.writeLogs)).views ∧
               (L₁.authLog.foldl applyAuthEvent (initMatState F L₁.writeLogs)).chans =
               (L₂.authLog.foldl applyAuthEvent (initMatState F L₁.writeLogs)).chans ∧
               (L₁.authLog.foldl applyAuthEvent (initMatState F L₁.writeLogs)).rootIds =
               (L₂.authLog.foldl applyAuthEvent (initMatState F L₁.writeLogs)).rootIds := by
    rw [ha1.1, ha1.2.1, ha1.2.2.1, ha1.2.2.2.1, ha1.2.2.2.2,
        ha2.1, ha2.2.1, ha2.2.2.1, ha2.2.2.2.1, ha2.2.2.2.2]
    exact ⟨rfl, rfl, rfl, rfl, rfl⟩
  have hM := hWls L₁.writeLogs _ _ hInit
  have hi1 := foldl_inLogs_preserves_auth_and_write_fields L₁.inLogs
    (L₁.writeLogs.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc)
      (L₁.authLog.foldl applyAuthEvent (initMatState F L₁.writeLogs)))
  have hi2 := foldl_inLogs_preserves_auth_and_write_fields L₂.inLogs
    (L₁.writeLogs.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc)
      (L₂.authLog.foldl applyAuthEvent (initMatState F L₁.writeLogs)))
  exact ⟨hi1.2.2.2.2.2.1.trans (hM.1.trans hi2.2.2.2.2.2.1.symm),
         hi1.2.2.2.2.2.2.1.trans (hM.2.1.trans hi2.2.2.2.2.2.2.1.symm),
         hi1.2.2.2.2.2.2.2.1.trans (hM.2.2.1.trans hi2.2.2.2.2.2.2.2.1.symm),
         hi1.2.2.2.2.2.2.2.2.1.trans (hM.2.2.2.1.trans hi2.2.2.2.2.2.2.2.2.1.symm)⟩

/-! ## LogPrefix & Core Reachability Invariant Machinery -/

theorem appendWriteEvent_logPrefix (logs : Logs) (s : StreamId) (prov : Provenance) (p : WritePayload) :
    LogPrefix logs (appendWriteEvent logs s prov p).1 where
  writePrefix := fun s' evs h => by
    unfold appendWriteEvent; dsimp
    by_cases heq : s = s'
    · subst heq; rw [assocLookup_set_same, h]; exact ⟨_, rfl, ListPrefix.append_right evs _⟩
    · rw [assocLookup_set_other _ _ _ _ heq]; exact ⟨evs, h, ListPrefix.refl evs⟩
  authPrefix := ListPrefix.refl _
  inPrefix := fun _ evs h => ⟨evs, h, ListPrefix.refl evs⟩
  escPrefix := ListPrefix.refl _

theorem appendAuthEvent_logPrefix (logs : Logs) (ev : AuthEvent) :
    LogPrefix logs (appendAuthEvent logs ev) where
  writePrefix := fun _ evs h => ⟨evs, h, ListPrefix.refl evs⟩
  authPrefix := ListPrefix.append_right _ _
  inPrefix := fun _ evs h => ⟨evs, h, ListPrefix.refl evs⟩
  escPrefix := ListPrefix.refl _

theorem appendChanEvent_logPrefix (logs : Logs) (c : ChanId) (ev : ChanEvent) :
    LogPrefix logs (appendChanEvent logs c ev).1 where
  writePrefix := fun _ evs h => ⟨evs, h, ListPrefix.refl evs⟩
  authPrefix := ListPrefix.refl _
  inPrefix := fun c' evs h => by
    unfold appendChanEvent; dsimp
    by_cases heq : c = c'
    · subst heq; rw [assocLookup_set_same, h]; exact ⟨_, rfl, ListPrefix.append_right evs _⟩
    · rw [assocLookup_set_other _ _ _ _ heq]; exact ⟨evs, h, ListPrefix.refl evs⟩
  escPrefix := ListPrefix.refl _

theorem appendEscEvent_logPrefix (logs : Logs) (ev : EscEvent) :
    LogPrefix logs (appendEscEvent logs ev) where
  writePrefix := fun _ evs h => ⟨evs, h, ListPrefix.refl evs⟩
  authPrefix := ListPrefix.refl _
  inPrefix := fun _ evs h => ⟨evs, h, ListPrefix.refl evs⟩
  escPrefix := ListPrefix.append_right _ _

theorem applyStagedEffectsGo_logPrefix (m : MatState) (actor : Actor) (root : HumanId)
    (prov : Provenance) (effects : List StagedEffect) (l : Logs) (ids usedIds : List Nat)
    (tgts : List (WatchTarget × Nat)) (l' : Logs) (tgts' : List (WatchTarget × Nat))
    (h : applyStagedEffectsGo m actor root prov effects l ids usedIds tgts = some (l', tgts')) :
    LogPrefix l l' := by
  induction effects generalizing l ids usedIds tgts with
  | nil => simp [applyStagedEffectsGo] at h; rcases h with ⟨rfl, _⟩; exact LogPrefix.refl l
  | cons eff rest ih =>
    unfold applyStagedEffectsGo at h
    cases eff with
    | stageWriteFact s k v =>
      dsimp at h; exact LogPrefix.trans (appendWriteEvent_logPrefix l s prov (.appendFact k v)) (ih _ _ _ _ h)
    | stageSubmitAsk c req vis payload =>
      dsimp at h
      cases ids with
      | nil => cases h
      | cons idNat restIds =>
        dsimp at h; split at h
        · cases h
        · exact LogPrefix.trans (appendChanEvent_logPrefix l c _) (ih _ _ _ _ h)
    | stageExtObs obsS π arg obs fk =>
      dsimp at h; exact LogPrefix.trans (appendWriteEvent_logPrefix l obsS prov (.attestedExtObs π arg obs fk)) (ih _ _ _ _ h)
    | stageMintDelegate grantee caps life tExp =>
      dsimp at h
      cases ids with
      | nil => cases h
      | cons idNat restIds =>
        dsimp at h; split at h
        · cases h
        · exact LogPrefix.trans (appendAuthEvent_logPrefix l _) (ih _ _ _ _ h)
    | stageUpdatePolicy scp upd =>
      dsimp at h
      cases hcs : scopeControlStream m scp with
      | none => rw [hcs] at h; cases h
      | some cs => rw [hcs] at h; dsimp at h; exact LogPrefix.trans (appendWriteEvent_logPrefix l cs prov (.updatePolicy upd)) (ih _ _ _ _ h)
    | stageGrantAccess scp p grantCut =>
      dsimp at h
      cases hcs : scopeControlStream m scp with
      | none => rw [hcs] at h; cases h
      | some cs =>
        rw [hcs] at h; dsimp at h
        exact LogPrefix.trans (appendWriteEvent_logPrefix l cs prov (.grantAccess p (resolveGrantCut m l.writeLogs scp cs grantCut))) (ih _ _ _ _ h)

theorem bundle_fold_reanchor_logPrefix (sT : StreamId) (prov : Provenance) (isPub : Bool)
    (bundle : List (Sym × RevId)) (l : Logs) (tgts : List (WatchTarget × Nat)) :
    LogPrefix l (bundle.foldl (fun (accL, accT) (sym, r) =>
      let (lNext, seq) := appendWriteEvent accL sT prov (.reanchorRev r isPub (some sym))
      (lNext, accT ++ [(.watchStream sT, seq)])) (l, tgts)).1 := by
  induction bundle generalizing l tgts with
  | nil => exact LogPrefix.refl l
  | cons sr rest ih =>
    rcases sr with ⟨sym, r⟩; simp only [List.foldl_cons]
    exact LogPrefix.trans (appendWriteEvent_logPrefix l sT prov (.reanchorRev r isPub (some sym))) (ih _ _)

theorem execAgentAction_logPrefix (W : World) (m : MatState) (ag : AgentId) (delId : DelId)
    (root : HumanId) (effR : ScopeCapMap) (chain : List DelId) (act : AgentAction)
    (l' : Logs) (tgts : List (WatchTarget × Nat)) (obs' : List (HumanId × List Observation))
    (h : execAgentAction W m ag delId root effR chain act = some (l', tgts, obs')) :
    LogPrefix W.logs l' := by
  cases act with
  | idle => cases h; exact LogPrefix.refl _
  | appendFact s k v =>
    unfold execAgentAction at h; dsimp at h
    split at h
    · cases h; exact appendWriteEvent_logPrefix _ _ _ _
    · cases h
  | grantDelegation _ _ _ _ _ =>
    unfold execAgentAction at h; dsimp at h
    repeat (first | (injection h with hEq; cases hEq; exact appendAuthEvent_logPrefix _ _) | (cases h) | split at h)
  | revokeDelegation _ =>
    unfold execAgentAction at h; dsimp at h
    split at h
    · cases h; exact appendAuthEvent_logPrefix _ _
    · cases h
  | submitAsk _ _ _ _ _ | forwardAsk _ _ _ _ _ _ | clarifyAsk _ _ _ _
  | proposePromotion _ _ _ | approvePromotion _ _ _ =>
    unfold execAgentAction at h; dsimp at h
    repeat (first | (injection h with hEq; cases hEq; exact appendChanEvent_logPrefix _ _ _) | (cases h) | split at h)
  | replyAndTriage c askId boundary =>
    unfold execAgentAction at h; dsimp at h
    cases hc : assocLookup m.chans c with
    | none => rw [hc] at h; cases h
    | some cm =>
      cases ha : assocLookup m.asks (c, askId) with
      | none => rw [hc, ha] at h; cases h
      | some ask =>
        rw [hc, ha] at h; dsimp at h
        split at h; · cases h
        · split at h; · cases h
          · split at h; · cases h
            · cases h
              let rep : ReplyRecord := { askId := askId, chan := c, boundary := boundary, prov := { root := .human root, chain := chain } }
              have h12 := LogPrefix.trans (appendChanEvent_logPrefix W.logs c (.replyAsk rep))
                (appendWriteEvent_logPrefix (appendChanEvent W.logs c (.replyAsk rep)).1 cm.targetStream { root := .human root, chain := chain } (.recordTriage c askId boundary))
              cases boundary with
              | answerableNow _ => exact h12
              | internalWorkflow _ _ _ => exact h12
              | floorEscalation w =>
                exact LogPrefix.trans h12 (appendEscEvent_logPrefix _ { chan := c, askId := askId, req := ask.req, witness := w, prov := { root := .human root, chain := chain } })
  | commitPromotion _ _ _ _ =>
    unfold execAgentAction at h; dsimp at h
    repeat (first | (injection h with hEq; cases hEq; exact LogPrefix.trans (bundle_fold_reanchor_logPrefix _ _ _ _ _ _) (appendChanEvent_logPrefix _ _ _)) | (cases h) | split at h)
  | updatePolicy _ _ =>
    unfold execAgentAction at h; dsimp at h
    repeat (first | (injection h with hEq; cases hEq; exact appendWriteEvent_logPrefix _ _ _ _) | (cases h) | split at h)
  | readFact _ _ | resolveSymbol _ _ | runQuery _ | inspectInventory _ =>
    unfold execAgentAction at h; dsimp at h
    repeat (first | (injection h with hEq; cases hEq; exact LogPrefix.refl _) | (cases h) | split at h)
  | invokeTool revId hCap freshIds =>
    unfold execAgentAction at h; dsimp at h
    split at h
    · cases h
    · cases hr : assocLookup m.revs revId with
      | none => rw [hr] at h; cases h
      | some revRec =>
        rw [hr] at h; dsimp at h
        cases hp : revRec.payload with
        | code prog =>
          rw [hp] at h; dsimp at h
          cases he : execProg W.F m W.tau (.agt ag delId) root hCap W.E prog with
          | none => rw [he] at h; cases h
          | some effects =>
            rw [he] at h; dsimp at h
            cases ha : applyStagedEffects m (.agt ag delId) root { root := .human root, chain := chain } W.logs freshIds effects with
            | none => rw [ha] at h; cases h
            | some lt =>
              rw [ha] at h; rcases lt with ⟨l1, tgts1⟩; injection h with hEq; cases hEq
              exact applyStagedEffectsGo_logPrefix m (.agt ag delId) root _ effects W.logs freshIds [] [] l' tgts ha
        | query _ | authDesc _ | doc _ => rw [hp] at h; cases h

def WriteKeySeeded (logs : Logs) : Prop :=
  (∀ s evs, assocLookup logs.writeLogs s = some evs →
    ∃ ev, ev ∈ evs ∧ (match ev.payload with
      | .initBundle _ _ _ _ _ _ _ _ _ _ _ => True
      | .initExtraStream _ => True
      | _ => False)) ∧
  (∀ c evs, assocLookup logs.inLogs c = some evs →
    ∃ s sevs ev, assocLookup logs.writeLogs s = some sevs ∧ ev ∈ sevs ∧
      match ev.payload with
      | .initBundle _ _ _ _ _ ch _ _ _ _ _ => ch = c
      | _ => False)

theorem applyWriteEvent_preserves_stream_chan_registered (s : StreamId) (m : MatState) (ev : WriteEvent) :
    (∀ s0, streamExists m s0 = true → streamExists (applyWriteEvent s m ev) s0 = true) ∧
    (∀ c0, chanExists m c0 = true → chanExists (applyWriteEvent s m ev) c0 = true) := by
  rcases ev with ⟨_, _, pay⟩
  constructor
  · intro s0 h
    cases pay <;> dsimp [applyWriteEvent]
    all_goals try exact h
    all_goals try (
      unfold streamExists at h ⊢
      by_cases heq : s = s0
      · subst heq; rw [assocLookup_set_same]; rfl
      · rw [assocLookup_set_other _ _ _ _ heq]; exact h)
    all_goals repeat (first | split | exact h)
  · intro c0 h
    cases pay <;> dsimp [applyWriteEvent]
    all_goals try exact h
    · rename_i scp _ vis vw edges ch st gov q f ep
      unfold chanExists at h ⊢
      by_cases heq : ch = c0
      · subst heq; rw [assocLookup_set_same]; rfl
      · rw [assocLookup_set_other _ _ _ _ heq]; exact h
    all_goals repeat (first | split | exact h)

theorem foldl_applyWriteEvent_preserves_stream_chan (s : StreamId) (evs : List WriteEvent) (m : MatState) :
    (∀ s0, streamExists m s0 = true → streamExists (evs.foldl (applyWriteEvent s) m) s0 = true) ∧
    (∀ c0, chanExists m c0 = true → chanExists (evs.foldl (applyWriteEvent s) m) c0 = true) := by
  induction evs generalizing m with
  | nil => exact ⟨fun _ h => h, fun _ h => h⟩
  | cons ev rest ih =>
    simp only [List.foldl_cons]
    have h0 := applyWriteEvent_preserves_stream_chan_registered s m ev
    have h1 := ih (applyWriteEvent s m ev)
    exact ⟨fun s0 hs => h1.1 s0 (h0.1 s0 hs), fun c0 hc => h1.2 c0 (h0.2 c0 hc)⟩

theorem foldl_writeLogs_preserves_stream_chan (wls : List (StreamId × List WriteEvent)) (m : MatState) :
    (∀ s0, streamExists m s0 = true →
      streamExists (wls.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc) m) s0 = true) ∧
    (∀ c0, chanExists m c0 = true →
      chanExists (wls.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc) m) c0 = true) := by
  induction wls generalizing m with
  | nil => exact ⟨fun _ h => h, fun _ h => h⟩
  | cons pair rest ih =>
    rcases pair with ⟨s, evs⟩; simp only [List.foldl_cons]
    have h0 := foldl_applyWriteEvent_preserves_stream_chan s evs m
    have h1 := ih (evs.foldl (applyWriteEvent s) m)
    exact ⟨fun s0 hs => h1.1 s0 (h0.1 s0 hs), fun c0 hc => h1.2 c0 (h0.2 c0 hc)⟩

theorem mem_writeLogs_init_registered (s : StreamId) (evs : List WriteEvent)
    (wls : List (StreamId × List WriteEvent)) (m : MatState)
    (hMem : (s, evs) ∈ wls) (ev : WriteEvent) (hEv : ev ∈ evs) :
    ((match ev.payload with
      | .initBundle _ _ _ _ _ _ _ _ _ _ _ => True
      | .initExtraStream _ => True
      | _ => False) →
      streamExists (wls.foldl (fun acc (s', evs') => evs'.foldl (applyWriteEvent s') acc) m) s = true) ∧
    (∀ c, (match ev.payload with
      | .initBundle _ _ _ _ _ ch _ _ _ _ _ => ch = c
      | _ => False) →
      chanExists (wls.foldl (fun acc (s', evs') => evs'.foldl (applyWriteEvent s') acc) m) c = true) := by
  induction wls generalizing m with
  | nil => cases hMem
  | cons pair rest ih =>
    rcases pair with ⟨s', evs'⟩; simp only [List.foldl_cons]
    cases hMem with
    | head =>
      have hEvs : ∀ (m0 : MatState),
          ((match ev.payload with
            | .initBundle _ _ _ _ _ _ _ _ _ _ _ => True
            | .initExtraStream _ => True
            | _ => False) →
            streamExists (evs.foldl (applyWriteEvent s) m0) s = true) ∧
          (∀ c, (match ev.payload with
            | .initBundle _ _ _ _ _ ch _ _ _ _ _ => ch = c
            | _ => False) →
            chanExists (evs.foldl (applyWriteEvent s) m0) c = true) := by
        clear ih
        induction evs with
        | nil => cases hEv
        | cons e0 es ihE =>
          intro m0; simp only [List.foldl_cons]
          cases hEv with
          | head =>
            constructor
            · intro hKind
              have hSet : streamExists (applyWriteEvent s m0 ev) s = true := by
                rcases ev with ⟨_, _, pay⟩; cases pay <;> dsimp at hKind <;> try exact False.elim hKind
                all_goals (unfold applyWriteEvent streamExists; dsimp; rw [assocLookup_set_same]; rfl)
              exact (foldl_applyWriteEvent_preserves_stream_chan s es _).1 s hSet
            · intro c hCh
              have hSet : chanExists (applyWriteEvent s m0 ev) c = true := by
                rcases ev with ⟨_, _, pay⟩; cases pay <;> dsimp at hCh <;> try exact False.elim hCh
                subst hCh; unfold applyWriteEvent chanExists; dsimp; rw [assocLookup_set_same]; rfl
              exact (foldl_applyWriteEvent_preserves_stream_chan s es _).2 c hSet
          | tail _ hTail => exact ihE hTail (applyWriteEvent s m0 e0)
      have hHere := hEvs m
      have hRest := foldl_writeLogs_preserves_stream_chan rest (evs.foldl (applyWriteEvent s) m)
      exact ⟨fun hK => hRest.1 s (hHere.1 hK), fun c hC => hRest.2 c (hHere.2 c hC)⟩
    | tail _ hTail => exact ih (evs'.foldl (applyWriteEvent s') m) hTail

theorem registered_meta_in_writeLogs (F : FloorConfig) (logs : Logs) :
    (∀ s, streamExists (fold F logs) s = true → s ∈ assocKeys logs.writeLogs) ∧
    (∀ scp sc, assocLookup (fold F logs).scopes scp = some sc → sc.controlStream ∈ assocKeys logs.writeLogs) ∧
    (∀ v vm, assocLookup (fold F logs).views v = some vm → vm.localStream ∈ assocKeys logs.writeLogs) ∧
    (∀ c cm, assocLookup (fold F logs).chans c = some cm →
      cm.targetStream ∈ assocKeys logs.writeLogs ∧
      ∃ s sevs ev, (s, sevs) ∈ logs.writeLogs ∧ ev ∈ sevs ∧
        match ev.payload with | .initBundle _ _ _ _ _ ch _ _ _ _ _ => ch = c | _ => False) := by
  let P (keys : List StreamId) (wls : List (StreamId × List WriteEvent)) (m : MatState) : Prop :=
    (∀ s, streamExists m s = true → s ∈ keys) ∧
    (∀ scp sc, assocLookup m.scopes scp = some sc → sc.controlStream ∈ keys) ∧
    (∀ v vm, assocLookup m.views v = some vm → vm.localStream ∈ keys) ∧
    (∀ c cm, assocLookup m.chans c = some cm →
      cm.targetStream ∈ keys ∧
      ∃ s sevs ev, (s, sevs) ∈ wls ∧ ev ∈ sevs ∧
        match ev.payload with | .initBundle _ _ _ _ _ ch _ _ _ _ _ => ch = c | _ => False)
  have hEvStep : ∀ (s : StreamId) (evs : List WriteEvent) (m : MatState),
      P (assocKeys logs.writeLogs) logs.writeLogs m →
      (s, evs) ∈ logs.writeLogs →
      P (assocKeys logs.writeLogs) logs.writeLogs (evs.foldl (applyWriteEvent s) m) := by
    intro s evs m hP hMemPair
    have hsKey : s ∈ assocKeys logs.writeLogs := mem_assocKeys_of_mem hMemPair
    suffices ∀ (sub : List WriteEvent) (m0 : MatState),
        (∀ e, e ∈ sub → e ∈ evs) →
        P (assocKeys logs.writeLogs) logs.writeLogs m0 →
        P (assocKeys logs.writeLogs) logs.writeLogs (sub.foldl (applyWriteEvent s) m0) by
      exact this evs m (fun _ h => h) hP
    intro sub
    induction sub with
    | nil => intro m0 _ hP0; exact hP0
    | cons ev rest ih =>
      intro m0 hSub ⟨h1, h2, h3, h4⟩
      simp only [List.foldl_cons]
      apply ih (applyWriteEvent s m0 ev) (fun e he => hSub e (List.mem_cons_of_mem _ he))
      have hEvMem : ev ∈ evs := hSub ev List.mem_cons_self
      rcases ev with ⟨seqE, provE, pay⟩
      cases pay <;> dsimp [applyWriteEvent]
      all_goals try exact ⟨h1, h2, h3, h4⟩
      · rename_i scp1 _ _ vw1 _ ch1 _ _ _ _ _
        refine ⟨?_, ?_, ?_, ?_⟩
        · intro s0 hs0; unfold streamExists at hs0
          by_cases heq : s = s0
          · subst heq; exact hsKey
          · rw [assocLookup_set_other _ _ _ _ heq] at hs0; exact h1 s0 hs0
        · intro scp0 sc0 hL
          by_cases heq : scp1 = scp0
          · subst heq; rw [assocLookup_set_same] at hL; cases hL; exact hsKey
          · rw [assocLookup_set_other _ _ _ _ heq] at hL; exact h2 scp0 sc0 hL
        · intro v0 vm0 hL
          by_cases heq : vw1 = v0
          · subst heq; rw [assocLookup_set_same] at hL; cases hL; exact hsKey
          · rw [assocLookup_set_other _ _ _ _ heq] at hL; exact h3 v0 vm0 hL
        · intro c0 cm0 hL
          by_cases heq : ch1 = c0
          · subst heq; rw [assocLookup_set_same] at hL; cases hL
            exact ⟨hsKey, s, evs, _, hMemPair, hEvMem, rfl⟩
          · rw [assocLookup_set_other _ _ _ _ heq] at hL; exact h4 c0 cm0 hL
      · refine ⟨?_, h2, h3, h4⟩
        intro s0 hs0; unfold streamExists at hs0
        by_cases heq : s = s0
        · subst heq; exact hsKey
        · rw [assocLookup_set_other _ _ _ _ heq] at hs0; exact h1 s0 hs0
      · rename_i v1 _ _
        refine ⟨h1, h2, ?_, h4⟩
        intro v0 vm0 hL
        by_cases heq : v1 = v0
        · subst heq; rw [assocLookup_set_same] at hL; cases hL; exact hsKey
        · rw [assocLookup_set_other _ _ _ _ heq] at hL; exact h3 v0 vm0 hL
      all_goals try (split <;> exact ⟨h1, h2, h3, h4⟩)
      all_goals try (cases assocLookup m0.streams s <;> exact ⟨h1, h2, h3, h4⟩)
      all_goals (
        cases hsm : assocLookup m0.streams s with
        | none => exact ⟨h1, h2, h3, h4⟩
        | some sm =>
          dsimp
          cases hsc' : assocLookup m0.scopes sm.scopeId with
          | none => exact ⟨h1, h2, h3, h4⟩
          | some sc' =>
            dsimp
            by_cases hctrl : sc'.controlStream = s
            · simp only [hctrl, ↓reduceIte]
              refine ⟨h1, ?_, h3, h4⟩
              intro scp0 sc0 hL
              by_cases heq : sm.scopeId = scp0
              · subst heq; dsimp at hL; rw [assocLookup_set_same] at hL; cases hL
                try rw [applyPolicyUpdate_controlStream]
                first | exact hsKey | exact h2 sm.scopeId sc' hsc'
              · dsimp at hL; rw [assocLookup_set_other _ _ _ _ heq] at hL; exact h2 scp0 sc0 hL
            · simp only [hctrl, ↓reduceIte]; exact ⟨h1, h2, h3, h4⟩)
  have hWls : ∀ (sub : List (StreamId × List WriteEvent)) (m : MatState),
      (∀ pair, pair ∈ sub → pair ∈ logs.writeLogs) →
      P (assocKeys logs.writeLogs) logs.writeLogs m →
      P (assocKeys logs.writeLogs) logs.writeLogs
        (sub.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc) m) := by
    intro sub
    induction sub with
    | nil => intro m _ hP; exact hP
    | cons pair rest ih =>
      rcases pair with ⟨s, evs⟩; intro m hSub hP; simp only [List.foldl_cons]
      exact ih _ (fun p hp => hSub p (List.mem_cons_of_mem _ hp))
        (hEvStep s evs m hP (hSub (s, evs) List.mem_cons_self))
  have hInit := foldl_auth_preserves_write_fields logs.authLog (initMatState F logs.writeLogs)
  have hP0 : P (assocKeys logs.writeLogs) logs.writeLogs
      (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs)) := by
    refine ⟨?_, ?_, ?_, ?_⟩
    · intro s hs; unfold streamExists at hs; rw [hInit.2.1] at hs; simp [initMatState, assocLookup] at hs
    · intro scp sc hL; rw [hInit.1] at hL; simp [initMatState, assocLookup] at hL
    · intro v vm hL; rw [hInit.2.2.1] at hL; simp [initMatState, assocLookup] at hL
    · intro c cm hL; rw [hInit.2.2.2.1] at hL; simp [initMatState, assocLookup] at hL
  have hRes := hWls logs.writeLogs _ (fun _ h => h) hP0
  have hIn := foldl_inLogs_preserves_auth_and_write_fields logs.inLogs
    (logs.writeLogs.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc)
      (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs)))
  unfold fold; dsimp
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro s hs; unfold streamExists at hs; rw [hIn.2.2.2.2.2.2.1] at hs; exact hRes.1 s hs
  · intro scp sc hL; rw [hIn.2.2.2.2.2.1] at hL; exact hRes.2.1 scp sc hL
  · intro v vm hL; rw [hIn.2.2.2.2.2.2.2.1] at hL; exact hRes.2.2.1 v vm hL
  · intro c cm hL; rw [hIn.2.2.2.2.2.2.2.2.1] at hL; exact hRes.2.2.2 c cm hL

theorem applyWriteEvent_preserves_scope_view_registered (s : StreamId) (m : MatState) (ev : WriteEvent) :
    (∀ scp0, scopeExists m scp0 = true → scopeExists (applyWriteEvent s m ev) scp0 = true) ∧
    (∀ v0, viewExists m v0 = true → viewExists (applyWriteEvent s m ev) v0 = true) := by
  rcases ev with ⟨_, _, pay⟩
  constructor
  · intro scp0 h
    cases pay <;> dsimp [applyWriteEvent]
    all_goals try exact h
    · rename_i scp1 _ _ _ _ _ _ _ _ _ _
      unfold scopeExists at h ⊢
      by_cases heq : scp1 = scp0
      · subst heq; rw [assocLookup_set_same]; rfl
      · rw [assocLookup_set_other _ _ _ _ heq]; exact h
    all_goals try (split <;> exact h)
    all_goals try (cases assocLookup m.streams s <;> exact h)
    all_goals (
      cases hsm : assocLookup m.streams s with
      | none => exact h
      | some sm =>
        dsimp; cases hsc' : assocLookup m.scopes sm.scopeId with
        | none => exact h
        | some sc' =>
          dsimp; split
          · unfold scopeExists at h ⊢
            by_cases heq : sm.scopeId = scp0
            · subst heq; dsimp; rw [assocLookup_set_same]; rfl
            · dsimp; rw [assocLookup_set_other _ _ _ _ heq]; exact h
          · exact h)
  · intro v0 h
    cases pay <;> dsimp [applyWriteEvent]
    all_goals try exact h
    · rename_i _ _ _ vw1 _ _ _ _ _ _ _
      unfold viewExists at h ⊢
      by_cases heq : vw1 = v0
      · subst heq; rw [assocLookup_set_same]; rfl
      · rw [assocLookup_set_other _ _ _ _ heq]; exact h
    · rename_i v1 _ _
      unfold viewExists at h ⊢
      by_cases heq : v1 = v0
      · subst heq; rw [assocLookup_set_same]; rfl
      · rw [assocLookup_set_other _ _ _ _ heq]; exact h
    all_goals repeat (first | split | exact h)

theorem initBundle_registered_scope_view (F : FloorConfig) (logs : Logs)
    (s : StreamId) (evs : List WriteEvent) (ev : WriteEvent)
    (hMem : (s, evs) ∈ logs.writeLogs) (hEv : ev ∈ evs) :
    (∀ scp, (match ev.payload with | .initBundle scp' _ _ _ _ _ _ _ _ _ _ => scp' = scp | _ => False) →
      scopeExists (fold F logs) scp = true) ∧
    (∀ vw, (match ev.payload with | .initBundle _ _ _ vw' _ _ _ _ _ _ _ => vw' = vw | _ => False) →
      viewExists (fold F logs) vw = true) := by
  have hEvPres : ∀ (s0 : StreamId) (es : List WriteEvent) (m : MatState),
      (∀ scp0, scopeExists m scp0 = true → scopeExists (es.foldl (applyWriteEvent s0) m) scp0 = true) ∧
      (∀ v0, viewExists m v0 = true → viewExists (es.foldl (applyWriteEvent s0) m) v0 = true) := by
    intro s0 es; induction es with
    | nil => intro _; exact ⟨fun _ h => h, fun _ h => h⟩
    | cons e0 r ih =>
      intro m; simp only [List.foldl_cons]
      have h0 := applyWriteEvent_preserves_scope_view_registered s0 m e0
      have h1 := ih (applyWriteEvent s0 m e0)
      exact ⟨fun scp0 hs => h1.1 scp0 (h0.1 scp0 hs), fun v0 hv => h1.2 v0 (h0.2 v0 hv)⟩
  have hWlsPres : ∀ (wls : List (StreamId × List WriteEvent)) (m : MatState),
      (∀ scp0, scopeExists m scp0 = true →
        scopeExists (wls.foldl (fun acc (s0, es) => es.foldl (applyWriteEvent s0) acc) m) scp0 = true) ∧
      (∀ v0, viewExists m v0 = true →
        viewExists (wls.foldl (fun acc (s0, es) => es.foldl (applyWriteEvent s0) acc) m) v0 = true) := by
    intro wls; induction wls with
    | nil => intro _; exact ⟨fun _ h => h, fun _ h => h⟩
    | cons pr r ih =>
      rcases pr with ⟨s0, es⟩; intro m; simp only [List.foldl_cons]
      have h0 := hEvPres s0 es m
      have h1 := ih (es.foldl (applyWriteEvent s0) m)
      exact ⟨fun scp0 hs => h1.1 scp0 (h0.1 scp0 hs), fun v0 hv => h1.2 v0 (h0.2 v0 hv)⟩
  have hFind : ∀ (wls : List (StreamId × List WriteEvent)) (m : MatState),
      (s, evs) ∈ wls →
      (∀ scp, (match ev.payload with | .initBundle scp' _ _ _ _ _ _ _ _ _ _ => scp' = scp | _ => False) →
        scopeExists (wls.foldl (fun acc (s0, es) => es.foldl (applyWriteEvent s0) acc) m) scp = true) ∧
      (∀ vw, (match ev.payload with | .initBundle _ _ _ vw' _ _ _ _ _ _ _ => vw' = vw | _ => False) →
        viewExists (wls.foldl (fun acc (s0, es) => es.foldl (applyWriteEvent s0) acc) m) vw = true) := by
    intro wls; induction wls with
    | nil => intro _ hm; cases hm
    | cons pr r ih =>
      rcases pr with ⟨s0, es⟩; intro m hm; simp only [List.foldl_cons]
      cases hm with
      | head =>
        have hIn : ∀ (m0 : MatState),
            (∀ scp, (match ev.payload with | .initBundle scp' _ _ _ _ _ _ _ _ _ _ => scp' = scp | _ => False) →
              scopeExists (evs.foldl (applyWriteEvent s) m0) scp = true) ∧
            (∀ vw, (match ev.payload with | .initBundle _ _ _ vw' _ _ _ _ _ _ _ => vw' = vw | _ => False) →
              viewExists (evs.foldl (applyWriteEvent s) m0) vw = true) := by
          clear ih hMem
          induction evs with
          | nil => cases hEv
          | cons e0 es0 ihE =>
            intro m0; simp only [List.foldl_cons]
            cases hEv with
            | head =>
              constructor
              · intro scp hS
                have hSet : scopeExists (applyWriteEvent s m0 ev) scp = true := by
                  rcases ev with ⟨_, _, pay⟩; cases pay <;> dsimp at hS <;> try exact False.elim hS
                  subst hS; unfold applyWriteEvent scopeExists; dsimp; rw [assocLookup_set_same]; rfl
                exact (hEvPres s es0 _).1 scp hSet
              · intro vw hV
                have hSet : viewExists (applyWriteEvent s m0 ev) vw = true := by
                  rcases ev with ⟨_, _, pay⟩; cases pay <;> dsimp at hV <;> try exact False.elim hV
                  subst hV; unfold applyWriteEvent viewExists; dsimp; rw [assocLookup_set_same]; rfl
                exact (hEvPres s es0 _).2 vw hSet
            | tail _ ht => exact ihE ht (applyWriteEvent s m0 e0)
        have hHere := hIn m
        have hRest := hWlsPres r (evs.foldl (applyWriteEvent s) m)
        exact ⟨fun scp hS => hRest.1 scp (hHere.1 scp hS), fun vw hV => hRest.2 vw (hHere.2 vw hV)⟩
      | tail _ ht => exact ih (es.foldl (applyWriteEvent s0) m) ht
  have hRes := hFind logs.writeLogs (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs)) hMem
  have hIn := foldl_inLogs_preserves_auth_and_write_fields logs.inLogs
    (logs.writeLogs.foldl (fun acc (s0, es) => es.foldl (applyWriteEvent s0) acc)
      (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs)))
  unfold fold scopeExists viewExists at hRes ⊢; dsimp
  exact ⟨fun scp hS => by rw [hIn.2.2.2.2.2.1]; exact hRes.1 scp hS,
         fun vw hV => by rw [hIn.2.2.2.2.2.2.2.1]; exact hRes.2 vw hV⟩

theorem registered_scope_seeded (F : FloorConfig) (logs : Logs)
    (scp : ScopeId) (sc : ScopeState) (hSc : assocLookup (fold F logs).scopes scp = some sc) :
    ∃ evs ev, (sc.controlStream, evs) ∈ logs.writeLogs ∧ ev ∈ evs ∧
      match ev.payload with | .initBundle scp' _ _ _ _ _ _ _ _ _ _ => scp' = scp | _ => False := by
  let Q (m : MatState) : Prop :=
    ∀ scp0 sc0, assocLookup m.scopes scp0 = some sc0 →
      ∃ evs ev, (sc0.controlStream, evs) ∈ logs.writeLogs ∧ ev ∈ evs ∧
        match ev.payload with | .initBundle scp' _ _ _ _ _ _ _ _ _ _ => scp' = scp0 | _ => False
  have hEvStep : ∀ (s : StreamId) (evs : List WriteEvent) (m : MatState),
      (s, evs) ∈ logs.writeLogs → Q m → Q (evs.foldl (applyWriteEvent s) m) := by
    intro s evs m hMemPair hQ
    suffices ∀ (sub : List WriteEvent) (m0 : MatState),
        (∀ e, e ∈ sub → e ∈ evs) → Q m0 → Q (sub.foldl (applyWriteEvent s) m0) from
      this evs m (fun _ h => h) hQ
    intro sub; induction sub with
    | nil => intro _ _ h; exact h
    | cons ev rest ih =>
      intro m0 hSub hQ0; simp only [List.foldl_cons]
      apply ih (applyWriteEvent s m0 ev) (fun e he => hSub e (List.mem_cons_of_mem _ he))
      have hEvMem : ev ∈ evs := hSub ev List.mem_cons_self
      intro scp0 sc0 hL
      rcases ev with ⟨_, _, pay⟩; cases pay <;> dsimp [applyWriteEvent] at hL
      all_goals try exact hQ0 scp0 sc0 hL
      · rename_i scp1 _ _ _ _ _ _ _ _ _ _
        by_cases heq : scp1 = scp0
        · subst heq; rw [assocLookup_set_same] at hL; cases hL
          exact ⟨evs, _, hMemPair, hEvMem, rfl⟩
        · rw [assocLookup_set_other _ _ _ _ heq] at hL; exact hQ0 scp0 sc0 hL
      all_goals try (split at hL <;> exact hQ0 scp0 sc0 hL)
      all_goals try (cases assocLookup m0.streams s <;> exact hQ0 scp0 sc0 hL)
      all_goals (
        cases hsm : assocLookup m0.streams s with
        | none => rw [hsm] at hL; exact hQ0 scp0 sc0 hL
        | some sm =>
          rw [hsm] at hL; dsimp at hL
          cases hsc' : assocLookup m0.scopes sm.scopeId with
          | none => rw [hsc'] at hL; exact hQ0 scp0 sc0 hL
          | some sc' =>
            rw [hsc'] at hL; dsimp at hL
            by_cases hctrl : sc'.controlStream = s
            · simp only [hctrl, ↓reduceIte] at hL
              by_cases heq : sm.scopeId = scp0
              · subst heq; rw [assocLookup_set_same] at hL; cases hL
                try dsimp only
                try rw [applyPolicyUpdate_controlStream]
                try rw [← hctrl]
                exact hQ0 sm.scopeId sc' hsc'
              · rw [assocLookup_set_other _ _ _ _ heq] at hL; exact hQ0 scp0 sc0 hL
            · simp only [hctrl, ↓reduceIte] at hL; exact hQ0 scp0 sc0 hL)
  have hWls : ∀ (sub : List (StreamId × List WriteEvent)) (m : MatState),
      (∀ pair, pair ∈ sub → pair ∈ logs.writeLogs) → Q m →
      Q (sub.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc) m) := by
    intro sub; induction sub with
    | nil => intro _ _ h; exact h
    | cons pr r ih =>
      rcases pr with ⟨s, es⟩; intro m hSub hQ; simp only [List.foldl_cons]
      exact ih _ (fun p hp => hSub p (List.mem_cons_of_mem _ hp)) (hEvStep s es m (hSub _ List.mem_cons_self) hQ)
  have hInit := foldl_auth_preserves_write_fields logs.authLog (initMatState F logs.writeLogs)
  have hQ0 : Q (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs)) := by
    intro scp0 sc0 hL; rw [hInit.1] at hL; simp [initMatState, assocLookup] at hL
  have hRes := hWls logs.writeLogs _ (fun _ h => h) hQ0
  have hIn := foldl_inLogs_preserves_auth_and_write_fields logs.inLogs
    (logs.writeLogs.foldl (fun acc (s, es) => es.foldl (applyWriteEvent s) acc)
      (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs)))
  unfold fold at hSc; dsimp at hSc; rw [hIn.2.2.2.2.2.1] at hSc
  exact hRes scp sc hSc

structure CoreInv (F : FloorConfig) (W : World) : Prop where
  floorEq : W.F = F
  writeKeysNodup : (assocKeys W.logs.writeLogs).Nodup
  seeded : WriteKeySeeded W.logs
  rootAnchorValid : ∃ anc n,
    assocLookup (fold F W.logs).scopeRecs F.root.scp = some anc ∧
    anc.verifier ∈ F.piVer ∧ anc.cfg.valid = true ∧
    anc.key = AuthKey.scopeRecKey F.root.scp n
  rootSeeded : ∃ evs, assocLookup W.logs.writeLogs F.root.str = some evs ∧
    ∃ ev, ev ∈ evs ∧ match ev.payload with
      | .initBundle scp _ _ _ _ _ _ _ _ _ _ => scp = F.root.scp
      | _ => False
  rootViewSeeded : ∃ evs ev, (F.root.str, evs) ∈ W.logs.writeLogs ∧ ev ∈ evs ∧
    match ev.payload with
      | .initBundle scp _ _ vw _ _ _ _ _ _ _ => scp = F.root.scp ∧ vw = F.root.vw
      | _ => False
  noOtherRootInit : ∀ s evs ev, (s, evs) ∈ W.logs.writeLogs → ev ∈ evs →
    (match ev.payload with
      | .initBundle scp _ _ _ _ _ _ _ _ _ _ => (scp = F.root.scp → s = F.root.str) ∧ (s = F.root.str → scp = F.root.scp)
      | .initExtraStream scp => s = F.root.str → scp = F.root.scp
      | _ => True)
  rootViewOwned : ∀ s evs ev, (s, evs) ∈ W.logs.writeLogs → ev ∈ evs →
    (match ev.payload with
      | .initBundle scp _ _ vw _ _ _ _ _ _ _ => vw = F.root.vw → scp = F.root.scp
      | .createView vw scp _ => vw = F.root.vw → scp = F.root.scp
      | _ => True)
  scopeInitUnique : ∀ s₁ evs₁ ev₁, (s₁, evs₁) ∈ W.logs.writeLogs → ev₁ ∈ evs₁ →
    (match ev₁.payload with
      | .initBundle scp₁ _ _ _ _ _ _ _ _ _ _ =>
          ∀ s₂ evs₂ ev₂, (s₂, evs₂) ∈ W.logs.writeLogs → ev₂ ∈ evs₂ →
            match ev₂.payload with
            | .initBundle scp₂ _ _ _ _ _ _ _ _ _ _ => (scp₂ = scp₁ → s₂ = s₁) ∧ (s₂ = s₁ → scp₂ = scp₁)
            | .initExtraStream scp₂ => s₂ = s₁ → scp₂ = scp₁
            | _ => True
      | _ => True)
  credsOwned : ∀ p binds b, assocLookup (fold F W.logs).creds p = some binds → b ∈ binds →
    b.verifier ∈ F.piVer ∧ b.cfg.valid = true ∧ ∃ n, b.key = AuthKey.privKey p n
  humRecsOwned : ∀ p anc, assocLookup (fold F W.logs).humRecs p = some anc →
    anc.verifier ∈ F.piVer ∧ anc.cfg.valid = true ∧ ∃ n, anc.key = AuthKey.humRecKey p n
  rootPostGenesisAccountable : ∀ evs ev, assocLookup W.logs.writeLogs F.root.str = some evs →
    ev ∈ evs → ev.seq ≥ 1 → ev.prov.root ≠ .genesis

theorem writeKeySeeded_implies_registered (F : FloorConfig) (logs : Logs)
    (hSeed : WriteKeySeeded logs) :
    (∀ s evs, assocLookup logs.writeLogs s = some evs → streamExists (fold F logs) s = true) ∧
    (∀ c evs, assocLookup logs.inLogs c = some evs → chanExists (fold F logs) c = true) := by
  let mw := logs.writeLogs.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc)
              (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs))
  have hPres := foldl_inLogs_preserves_auth_and_write_fields logs.inLogs mw
  constructor
  · intro s evs hL
    rcases hSeed.1 s evs hL with ⟨ev, hEv, hKind⟩
    have hInW := (mem_writeLogs_init_registered s evs logs.writeLogs
      (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs)) (assocLookup_mem hL) ev hEv).1 hKind
    unfold fold streamExists at hInW ⊢; dsimp; rw [hPres.2.2.2.2.2.2.1]; exact hInW
  · intro c evs hL
    rcases hSeed.2 c evs hL with ⟨s, sevs, ev, hS, hEv, hCh⟩
    have hInW := (mem_writeLogs_init_registered s sevs logs.writeLogs
      (logs.authLog.foldl applyAuthEvent (initMatState F logs.writeLogs)) (assocLookup_mem hS) ev hEv).2 c hCh
    unfold fold chanExists at hInW ⊢; dsimp; rw [hPres.2.2.2.2.2.2.2.2.1]; exact hInW

/-- From `CoreInv`, `F.root.scp` exists with `controlStream = F.root.str` AND `streamScope F.root.str = some F.root.scp`. -/
theorem coreInv_rootMeta {F : FloorConfig} {W : World} (hInv : CoreInv F W) :
    (∃ sc, assocLookup (fold F W.logs).scopes F.root.scp = some sc ∧ sc.controlStream = F.root.str) ∧
    streamScope (fold F W.logs) F.root.str = some F.root.scp := by
  let Q (m : MatState) : Prop :=
    (∃ sc, assocLookup m.scopes F.root.scp = some sc ∧ sc.controlStream = F.root.str) ∧
    streamScope m F.root.str = some F.root.scp
  have hStepPres : ∀ (s : StreamId) (evs : List WriteEvent) (m : MatState),
      (∀ ev, ev ∈ evs → match ev.payload with
        | .initBundle scp _ _ _ _ _ _ _ _ _ _ => (scp = F.root.scp → s = F.root.str) ∧ (s = F.root.str → scp = F.root.scp)
        | .initExtraStream scp => s = F.root.str → scp = F.root.scp
        | _ => True) →
      Q m → Q (evs.foldl (applyWriteEvent s) m) := by
    intro s evs
    induction evs with
    | nil => intro m _ h; exact h
    | cons ev rest ih =>
      intro m hNo ⟨⟨sc, hSc, hCs⟩, hStrScp⟩
      simp only [List.foldl_cons]
      apply ih (applyWriteEvent s m ev) (fun e he => hNo e (List.mem_cons_of_mem _ he))
      have hHere := hNo ev List.mem_cons_self
      rcases ev with ⟨_, _, pay⟩
      cases pay <;> dsimp [applyWriteEvent]
      all_goals try exact ⟨⟨sc, hSc, hCs⟩, hStrScp⟩
      · rename_i scp _ vis vw edges ch st gov q f ep
        dsimp at hHere
        constructor
        · by_cases heq : scp = F.root.scp
          · subst heq; exact ⟨_, assocLookup_set_same _ _ _, hHere.1 rfl⟩
          · exact ⟨sc, by rw [assocLookup_set_other _ _ _ _ heq]; exact hSc, hCs⟩
        · unfold streamScope at hStrScp ⊢
          by_cases heq : s = F.root.str
          · subst heq; rw [assocLookup_set_same]; dsimp; rw [hHere.2 rfl]
          · rw [assocLookup_set_other _ _ _ _ heq]; exact hStrScp
      · rename_i scp
        dsimp at hHere
        refine ⟨⟨sc, hSc, hCs⟩, ?_⟩
        unfold streamScope at hStrScp ⊢
        by_cases heq : s = F.root.str
        · subst heq; rw [assocLookup_set_same]; dsimp; rw [hHere rfl]
        · rw [assocLookup_set_other _ _ _ _ heq]; exact hStrScp
      all_goals try (split <;> exact ⟨⟨sc, hSc, hCs⟩, hStrScp⟩)
      all_goals try (cases assocLookup m.streams s <;> exact ⟨⟨sc, hSc, hCs⟩, hStrScp⟩)
      all_goals (
        cases hsm : assocLookup m.streams s with
        | none => exact ⟨⟨sc, hSc, hCs⟩, hStrScp⟩
        | some sm =>
          dsimp
          cases hsc' : assocLookup m.scopes sm.scopeId with
          | none => exact ⟨⟨sc, hSc, hCs⟩, hStrScp⟩
          | some sc' =>
            dsimp
            by_cases hctrl : sc'.controlStream = s
            · simp only [hctrl, ↓reduceIte]
              refine ⟨?_, hStrScp⟩
              by_cases heq : sm.scopeId = F.root.scp
              · rw [heq] at hsc' ⊢; rw [hSc] at hsc'; cases hsc'
                dsimp
                refine ⟨_, assocLookup_set_same _ _ _, ?_⟩
                try rw [applyPolicyUpdate_controlStream]
                first | exact hctrl.symm.trans hCs | exact hCs
              · dsimp; exact ⟨sc, by rw [assocLookup_set_other _ _ _ _ heq]; exact hSc, hCs⟩
            · simp only [hctrl, ↓reduceIte]; exact ⟨⟨sc, hSc, hCs⟩, hStrScp⟩)
  have hWlsPres : ∀ (wls : List (StreamId × List WriteEvent)) (m : MatState),
      (∀ s evs ev, (s, evs) ∈ wls → ev ∈ evs → match ev.payload with
        | .initBundle scp _ _ _ _ _ _ _ _ _ _ => (scp = F.root.scp → s = F.root.str) ∧ (s = F.root.str → scp = F.root.scp)
        | .initExtraStream scp => s = F.root.str → scp = F.root.scp
        | _ => True) →
      Q m → Q (wls.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc) m) := by
    intro wls
    induction wls with
    | nil => intro m _ h; exact h
    | cons pair rest ih =>
      rcases pair with ⟨s, evs⟩; intro m hNo h; simp only [List.foldl_cons]
      exact ih _ (fun s' e' ev' hm hev => hNo s' e' ev' (List.mem_cons_of_mem _ hm) hev)
        (hStepPres s evs m (fun ev' hev => hNo s evs ev' List.mem_cons_self hev) h)
  have hFind : ∀ (wls : List (StreamId × List WriteEvent)) (m : MatState) (evs : List WriteEvent) (ev : WriteEvent),
      (F.root.str, evs) ∈ wls → ev ∈ evs →
      (match ev.payload with | .initBundle scp _ _ _ _ _ _ _ _ _ _ => scp = F.root.scp | _ => False) →
      (∀ s evs' ev', (s, evs') ∈ wls → ev' ∈ evs' → match ev'.payload with
        | .initBundle scp _ _ _ _ _ _ _ _ _ _ => (scp = F.root.scp → s = F.root.str) ∧ (s = F.root.str → scp = F.root.scp)
        | .initExtraStream scp => s = F.root.str → scp = F.root.scp
        | _ => True) →
      Q (wls.foldl (fun acc (s, evs') => evs'.foldl (applyWriteEvent s) acc) m) := by
    intro wls
    induction wls with
    | nil => intro _ _ _ hm; cases hm
    | cons pair rest ih =>
      rcases pair with ⟨s, evs'⟩; intro m evs ev hm hev hPay hNo; simp only [List.foldl_cons]
      cases hm with
      | head =>
        have hInEvs : ∀ (m0 : MatState), Q (evs'.foldl (applyWriteEvent F.root.str) m0) := by
          have hNoHere := fun ev' hev' => hNo F.root.str evs' ev' List.mem_cons_self hev'
          clear ih hNo
          induction evs' with
          | nil => cases hev
          | cons e0 es ihE =>
            intro m0; simp only [List.foldl_cons]
            cases hev with
            | head =>
              have hSet : Q (applyWriteEvent F.root.str m0 ev) := by
                rcases ev with ⟨_, _, pay⟩; cases pay <;> dsimp at hPay <;> try exact False.elim hPay
                subst hPay; unfold applyWriteEvent; dsimp
                refine ⟨⟨_, assocLookup_set_same _ _ _, rfl⟩, ?_⟩
                unfold streamScope; rw [assocLookup_set_same]; rfl
              exact hStepPres F.root.str es _ (fun e' he' => hNoHere e' (List.mem_cons_of_mem _ he')) hSet
            | tail _ ht =>
              exact ihE ht (fun e' he' => hNoHere e' (List.mem_cons_of_mem _ he')) (applyWriteEvent F.root.str m0 e0)
        exact hWlsPres rest _ (fun s' e' ev' hmr hevr => hNo s' e' ev' (List.mem_cons_of_mem _ hmr) hevr) (hInEvs m)
      | tail _ ht =>
        exact ih _ evs ev ht hev hPay (fun s' e' ev' hmr hevr => hNo s' e' ev' (List.mem_cons_of_mem _ hmr) hevr)
  rcases hInv.rootSeeded with ⟨evs, hLookup, ev, hEv, hPay⟩
  have hW := hFind W.logs.writeLogs
    (W.logs.authLog.foldl applyAuthEvent (initMatState F W.logs.writeLogs))
    evs ev (assocLookup_mem hLookup) hEv hPay hInv.noOtherRootInit
  have hIn := foldl_inLogs_preserves_auth_and_write_fields W.logs.inLogs
    (W.logs.writeLogs.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc)
      (W.logs.authLog.foldl applyAuthEvent (initMatState F W.logs.writeLogs)))
  unfold fold; dsimp
  refine ⟨?_, ?_⟩
  · rw [hIn.2.2.2.2.2.1]; exact hW.1
  · unfold streamScope; rw [hIn.2.2.2.2.2.2.1]; exact hW.2

/-- From `CoreInv`, `F.root.vw` is registered and always belongs to `F.root.scp`. -/
theorem coreInv_rootViewScope {F : FloorConfig} {W : World} (hInv : CoreInv F W) :
    viewExists (fold F W.logs) F.root.vw = true ∧
    (∀ vm, assocLookup (fold F W.logs).views F.root.vw = some vm → vm.scopeId = F.root.scp) := by
  constructor
  · rcases hInv.rootViewSeeded with ⟨evs, ev, hMem, hEv, hP⟩
    have hV := (initBundle_registered_scope_view F W.logs F.root.str evs ev hMem hEv).2 F.root.vw
    rcases ev with ⟨_, _, pay⟩; cases pay <;> dsimp at hP <;> try exact False.elim hP
    exact hV hP.2
  · let Q (m : MatState) : Prop :=
      ∀ vm, assocLookup m.views F.root.vw = some vm → vm.scopeId = F.root.scp
    have hEvStep : ∀ (s : StreamId) (evs : List WriteEvent) (m : MatState),
        (∀ ev, ev ∈ evs → match ev.payload with
          | .initBundle scp _ _ vw _ _ _ _ _ _ _ => vw = F.root.vw → scp = F.root.scp
          | .createView vw scp _ => vw = F.root.vw → scp = F.root.scp
          | _ => True) → Q m → Q (evs.foldl (applyWriteEvent s) m) := by
      intro s evs; induction evs with
      | nil => intro _ _ h; exact h
      | cons ev r ih =>
        intro m hNo hQ; simp only [List.foldl_cons]
        apply ih _ (fun e he => hNo e (List.mem_cons_of_mem _ he))
        have hHere := hNo ev List.mem_cons_self
        intro vm hL; rcases ev with ⟨_, _, pay⟩; cases pay <;> dsimp [applyWriteEvent] at hL
        all_goals try exact hQ vm hL
        · rename_i scp1 _ _ vw1 _ _ _ _ _ _ _
          dsimp at hHere
          by_cases heq : vw1 = F.root.vw
          · subst heq; rw [assocLookup_set_same] at hL; cases hL; exact hHere rfl
          · rw [assocLookup_set_other _ _ _ _ heq] at hL; exact hQ vm hL
        · rename_i vw1 scp1 _
          dsimp at hHere
          by_cases heq : vw1 = F.root.vw
          · subst heq; rw [assocLookup_set_same] at hL; cases hL; exact hHere rfl
          · rw [assocLookup_set_other _ _ _ _ heq] at hL; exact hQ vm hL
        all_goals repeat (first | split at hL | exact hQ vm hL | (cases assocLookup m.streams s; exact hQ vm hL))
    have hWls : ∀ (wls : List (StreamId × List WriteEvent)) (m : MatState),
        (∀ s evs ev, (s, evs) ∈ wls → ev ∈ evs → match ev.payload with
          | .initBundle scp _ _ vw _ _ _ _ _ _ _ => vw = F.root.vw → scp = F.root.scp
          | .createView vw scp _ => vw = F.root.vw → scp = F.root.scp
          | _ => True) → Q m → Q (wls.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc) m) := by
      intro wls; induction wls with
      | nil => intro _ _ h; exact h
      | cons pr r ih =>
        rcases pr with ⟨s, es⟩; intro m hNo hQ; simp only [List.foldl_cons]
        exact ih _ (fun s' e' ev' hm hev => hNo s' e' ev' (List.mem_cons_of_mem _ hm) hev)
          (hEvStep s es m (fun ev' hev => hNo s es ev' List.mem_cons_self hev) hQ)
    have hInit := foldl_auth_preserves_write_fields W.logs.authLog (initMatState F W.logs.writeLogs)
    have hQ0 : Q (W.logs.authLog.foldl applyAuthEvent (initMatState F W.logs.writeLogs)) := by
      intro vm hL; rw [hInit.2.2.1] at hL; simp [initMatState, assocLookup] at hL
    have hRes := hWls W.logs.writeLogs _ hInv.rootViewOwned hQ0
    have hIn := foldl_inLogs_preserves_auth_and_write_fields W.logs.inLogs
      (W.logs.writeLogs.foldl (fun acc (s, es) => es.foldl (applyWriteEvent s) acc)
        (W.logs.authLog.foldl applyAuthEvent (initMatState F W.logs.writeLogs)))
    intro vm hL; unfold fold at hL; dsimp at hL; rw [hIn.2.2.2.2.2.2.2.1] at hL
    exact hRes vm hL

/-- Generalized scope-update lemma for ANY scope `scp` in `CoreInv` (powering universal
    non-lockout across BOTH `F.root.scp` AND any non-root scope with a valid `R_scope`):
    appending `.updatePolicy upd` to `sc.controlStream` updates `scopes[scp]` by
    `applyPolicyUpdate sc upd` and leaves every other scope `scp' ≠ scp` untouched! -/
theorem fold_appendWrite_scope_updatePolicy {F : FloorConfig} {W : World}
    (hInv : CoreInv F W) (scp : ScopeId) (sc : ScopeState)
    (hSc : assocLookup (fold F W.logs).scopes scp = some sc)
    (prov : Provenance) (upd : PolicyUpdate) :
    assocLookup (fold F (appendWriteEvent W.logs sc.controlStream prov (.updatePolicy upd)).1).scopes scp =
      some (applyPolicyUpdate sc upd) ∧
    ∀ scp', scp' ≠ scp →
      assocLookup (fold F (appendWriteEvent W.logs sc.controlStream prov (.updatePolicy upd)).1).scopes scp' =
        assocLookup (fold F W.logs).scopes scp' := by
  let cs := sc.controlStream
  rcases registered_scope_seeded F W.logs scp sc hSc with ⟨evs, evInit, hMemInit, hEvInit, hPayInit⟩
  have hLookup : assocLookup W.logs.writeLogs cs = some evs :=
    mem_of_assocLookup_nodup hInv.writeKeysNodup hMemInit
  have hNoOther : ∀ s es ev, (s, es) ∈ W.logs.writeLogs → ev ∈ es →
      match ev.payload with
      | .initBundle scp' _ _ _ _ _ _ _ _ _ _ => (scp' = scp → s = cs) ∧ (s = cs → scp' = scp)
      | .initExtraStream scp' => s = cs → scp' = scp
      | _ => True := by
    intro s es ev hM hE
    have hU := hInv.scopeInitUnique cs evs evInit hMemInit hEvInit
    rcases evInit with ⟨_, _, payI⟩; cases payI <;> dsimp at hPayInit hU <;> try exact False.elim hPayInit
    subst hPayInit
    exact hU s es ev hM hE
  have hOtherPres : ∀ (s : StreamId) (es : List WriteEvent) (m : MatState),
      s ≠ cs →
      (∀ ev, ev ∈ es → match ev.payload with
        | .initBundle scp' _ _ _ _ _ _ _ _ _ _ => scp' = scp → s = cs
        | _ => True) →
      (∀ sc0, assocLookup m.scopes scp = some sc0 → sc0.controlStream = cs) →
      assocLookup (es.foldl (applyWriteEvent s) m).scopes scp = assocLookup m.scopes scp := by
    intro s es; induction es with
    | nil => intro _ _ _ _; rfl
    | cons ev rest ih =>
      intro m hne hNo hCtrl; simp only [List.foldl_cons]
      have hHere := hNo ev List.mem_cons_self
      have hOne : assocLookup (applyWriteEvent s m ev).scopes scp = assocLookup m.scopes scp := by
        rcases ev with ⟨_, _, pay⟩; cases pay <;> dsimp [applyWriteEvent]
        all_goals try rfl
        · rename_i scp1 _ _ _ _ _ _ _ _ _ _; dsimp at hHere
          exact assocLookup_set_other _ _ _ _ (fun heq => hne (hHere heq))
        all_goals try (split <;> rfl)
        all_goals try (cases assocLookup m.streams s <;> rfl)
        all_goals (
          cases hsm : assocLookup m.streams s with
          | none => rfl
          | some sm =>
            dsimp; cases hsc' : assocLookup m.scopes sm.scopeId with
            | none => rfl
            | some sc' =>
              dsimp; by_cases hcs : sc'.controlStream = s
              · simp only [hcs, ↓reduceIte]
                have hNeScp : sm.scopeId ≠ scp := by
                  intro heq; rw [heq] at hsc'; have := hCtrl sc' hsc'; rw [hcs] at this; exact hne this
                exact assocLookup_set_other _ _ _ _ hNeScp
              · simp only [hcs, ↓reduceIte])
      rw [ih (applyWriteEvent s m ev) hne (fun e he => hNo e (List.mem_cons_of_mem _ he))
           (fun sc0 hL => hCtrl sc0 (hOne ▸ hL)), hOne]
  have hPostPres : ∀ (post : List (StreamId × List WriteEvent)) (m : MatState),
      cs ∉ assocKeys post →
      (∀ s es ev, (s, es) ∈ post → ev ∈ es → match ev.payload with
        | .initBundle scp' _ _ _ _ _ _ _ _ _ _ => scp' = scp → s = cs
        | _ => True) →
      (∀ sc0, assocLookup m.scopes scp = some sc0 → sc0.controlStream = cs) →
      assocLookup (post.foldl (fun acc (s, es) => es.foldl (applyWriteEvent s) acc) m).scopes scp =
        assocLookup m.scopes scp := by
    intro post; induction post with
    | nil => intro _ _ _ _; rfl
    | cons pr r ih =>
      rcases pr with ⟨s, es⟩; intro m hNotIn hNo hCtrl
      simp only [assocKeys, List.map_cons, List.mem_cons, not_or] at hNotIn
      simp only [List.foldl_cons]
      have hOne := hOtherPres s es m (Ne.symm hNotIn.1) (fun e he => hNo s es e List.mem_cons_self he) hCtrl
      rw [ih _ hNotIn.2 (fun s' e' ev' hm hev => hNo s' e' ev' (List.mem_cons_of_mem _ hm) hev)
           (fun sc0 hL => hCtrl sc0 (hOne ▸ hL)), hOne]
  -- Relational preservation of all other scopes `scp' ≠ scp` across `post`:
  let RelOther (a b : MatState) : Prop :=
    a.streams = b.streams ∧
    (∀ sc0, assocLookup a.scopes scp = some sc0 → sc0.controlStream = cs) ∧
    (∀ sc0, assocLookup b.scopes scp = some sc0 → sc0.controlStream = cs) ∧
    (∀ scp', scp' ≠ scp → assocLookup a.scopes scp' = assocLookup b.scopes scp')
  have hRelEv : ∀ (s : StreamId) (ev : WriteEvent) (a b : MatState),
      s ≠ cs →
      (match ev.payload with | .initBundle scp' _ _ _ _ _ _ _ _ _ _ => scp' = scp → s = cs | _ => True) →
      RelOther a b → RelOther (applyWriteEvent s a ev) (applyWriteEvent s b ev) := by
    intro s ev a b hne hNo ⟨hStr, hCtrlA, hCtrlB, hOth⟩
    rcases ev with ⟨_, _, pay⟩; cases pay with
    | initBundle scp1 _ _ _ _ _ _ _ _ _ _ =>
      dsimp [applyWriteEvent]; dsimp at hNo
      have hNe1 : scp1 ≠ scp := fun heq => hne (hNo heq)
      refine ⟨by rw [hStr],
              fun sc0 hL => hCtrlA sc0 (by rwa [assocLookup_set_other _ _ _ _ hNe1] at hL),
              fun sc0 hL => hCtrlB sc0 (by rwa [assocLookup_set_other _ _ _ _ hNe1] at hL),
              fun scp' hNe' => by
                by_cases heq : scp1 = scp'
                · subst heq; simp [assocLookup_set_same]
                · rw [assocLookup_set_other _ _ _ _ heq, assocLookup_set_other _ _ _ _ heq]; exact hOth scp' hNe'⟩
    | initExtraStream _ =>
      dsimp [applyWriteEvent]; exact ⟨by rw [hStr], hCtrlA, hCtrlB, hOth⟩
    | createView _ _ _ | appendFact _ _ | publishChannel _ _ | setLocalBind _ _
    | addDepEdge _ _ _ | removeDepEdge _ _ | recordTriage _ _ _ | attestedExtObs _ _ _ _ =>
      dsimp [applyWriteEvent]; exact ⟨hStr, hCtrlA, hCtrlB, hOth⟩
    | publishAuthCatalog _ _ =>
      dsimp [applyWriteEvent]
      split <;> split <;> exact ⟨hStr, hCtrlA, hCtrlB, hOth⟩
    | publishRev _ _ _ _ _ | reanchorRev _ _ _ =>
      dsimp [applyWriteEvent]
      have hsmEq : assocLookup a.streams s = assocLookup b.streams s := by rw [hStr]
      rw [hsmEq]; cases assocLookup b.streams s <;> exact ⟨hStr, hCtrlA, hCtrlB, hOth⟩
    | updatePolicy _ | grantAccess _ _ | revokeAccess _ | addGroupMember _ _ | removeGroupMember _ =>
      dsimp [applyWriteEvent]
      have hsmEq : assocLookup a.streams s = assocLookup b.streams s := by rw [hStr]
      rw [hsmEq]
      cases hsm : assocLookup b.streams s with
      | none => exact ⟨hStr, hCtrlA, hCtrlB, hOth⟩
      | some sm =>
        dsimp
        by_cases hEqScp : sm.scopeId = scp
        · rw [hEqScp]
          cases hA : assocLookup a.scopes scp with
          | none =>
            cases hB : assocLookup b.scopes scp with
            | none => exact ⟨hStr, hCtrlA, hCtrlB, hOth⟩
            | some scB =>
              have hNeB : scB.controlStream ≠ s := by rw [hCtrlB scB hB]; exact hne.symm
              simp [hNeB]; exact ⟨hStr, hCtrlA, hCtrlB, hOth⟩
          | some scA =>
            have hNeA : scA.controlStream ≠ s := by rw [hCtrlA scA hA]; exact hne.symm
            cases hB : assocLookup b.scopes scp with
            | none => simp [hNeA]; exact ⟨hStr, hCtrlA, hCtrlB, hOth⟩
            | some scB =>
              have hNeB : scB.controlStream ≠ s := by rw [hCtrlB scB hB]; exact hne.symm
              simp [hNeA, hNeB]; exact ⟨hStr, hCtrlA, hCtrlB, hOth⟩
        · rw [hOth sm.scopeId hEqScp]
          cases hB : assocLookup b.scopes sm.scopeId with
          | none => exact ⟨hStr, hCtrlA, hCtrlB, hOth⟩
          | some scB =>
            dsimp; by_cases hctrl : scB.controlStream = s
            · simp only [hctrl, ↓reduceIte]
              refine ⟨hStr,
                fun sc0 hL => hCtrlA sc0 (by dsimp at hL; rwa [assocLookup_set_other _ _ _ _ hEqScp] at hL),
                fun sc0 hL => hCtrlB sc0 (by dsimp at hL; rwa [assocLookup_set_other _ _ _ _ hEqScp] at hL),
                fun scp' hNe' => by
                  dsimp; by_cases hEq' : sm.scopeId = scp'
                  · subst hEq'; simp [assocLookup_set_same]
                  · rw [assocLookup_set_other _ _ _ _ hEq', assocLookup_set_other _ _ _ _ hEq']; exact hOth scp' hNe'⟩
            · simp only [hctrl, ↓reduceIte]; exact ⟨hStr, hCtrlA, hCtrlB, hOth⟩
  have hRelPost : ∀ (post : List (StreamId × List WriteEvent)) (a b : MatState),
      cs ∉ assocKeys post →
      (∀ s es ev, (s, es) ∈ post → ev ∈ es → match ev.payload with
        | .initBundle scp' _ _ _ _ _ _ _ _ _ _ => scp' = scp → s = cs
        | _ => True) →
      RelOther a b →
      RelOther (post.foldl (fun acc (s, es) => es.foldl (applyWriteEvent s) acc) a)
               (post.foldl (fun acc (s, es) => es.foldl (applyWriteEvent s) acc) b) := by
    have hRelEs : ∀ (s : StreamId) (es : List WriteEvent) (a b : MatState),
        s ≠ cs →
        (∀ ev, ev ∈ es → match ev.payload with | .initBundle scp' _ _ _ _ _ _ _ _ _ _ => scp' = scp → s = cs | _ => True) →
        RelOther a b → RelOther (es.foldl (applyWriteEvent s) a) (es.foldl (applyWriteEvent s) b) := by
      intro s es; induction es with
      | nil => intro _ _ _ _ h; exact h
      | cons e0 r0 ih0 =>
        intro a b hne hN hR; simp only [List.foldl_cons]
        exact ih0 _ _ hne (fun e he => hN e (List.mem_cons_of_mem _ he))
          (hRelEv s e0 a b hne (hN e0 List.mem_cons_self) hR)
    intro post; induction post with
    | nil => intro _ _ _ _ h; exact h
    | cons pr r ih =>
      rcases pr with ⟨s, es⟩; intro a b hNotIn hNo hR
      simp only [assocKeys, List.map_cons, List.mem_cons, not_or] at hNotIn
      simp only [List.foldl_cons]
      exact ih _ _ hNotIn.2 (fun s' e' ev' hm hev => hNo s' e' ev' (List.mem_cons_of_mem _ hm) hev)
        (hRelEs s es a b (Ne.symm hNotIn.1) (fun e he => hNo s es e List.mem_cons_self he) hR)
  rcases assocSet_split_of_lookup hInv.writeKeysNodup hLookup
    (v' := evs ++ [{ seq := evs.length, prov := prov, payload := .updatePolicy upd }])
    with ⟨pre, post, hEqWls, hEqSet, hPreNot, hPostNot⟩
  let l' := (appendWriteEvent W.logs cs prov (.updatePolicy upd)).1
  have hL'Write : l'.writeLogs = pre ++ (cs, evs ++ [{ seq := evs.length, prov := prov, payload := .updatePolicy upd }]) :: post := by
    dsimp [l', appendWriteEvent]; rw [hLookup]; exact hEqSet
  have hPreEq : ∀ (a b : MatState),
      a.scopes = b.scopes ∧ a.streams = b.streams ∧ a.views = b.views ∧ a.chans = b.chans ∧ a.rootIds = b.rootIds →
      let a' := pre.foldl (fun acc (s, es) => es.foldl (applyWriteEvent s) acc) a
      let b' := pre.foldl (fun acc (s, es) => es.foldl (applyWriteEvent s) acc) b
      a'.scopes = b'.scopes ∧ a'.streams = b'.streams ∧ a'.views = b'.views ∧ a'.chans = b'.chans ∧ a'.rootIds = b'.rootIds := by
    have hStep : ∀ (s : StreamId) (es : List WriteEvent) (x y : MatState),
        x.scopes = y.scopes ∧ x.streams = y.streams ∧ x.views = y.views ∧ x.chans = y.chans ∧ x.rootIds = y.rootIds →
        let x' := es.foldl (applyWriteEvent s) x
        let y' := es.foldl (applyWriteEvent s) y
        x'.scopes = y'.scopes ∧ x'.streams = y'.streams ∧ x'.views = y'.views ∧ x'.chans = y'.chans ∧ x'.rootIds = y'.rootIds := by
      intro s es; induction es with
      | nil => intro x y hxy; exact hxy
      | cons e0 rest0 ih0 =>
        intro x y ⟨h1, h2, h3, h4, h5⟩; simp only [List.foldl_cons]
        exact ih0 _ _ (applyWriteEvent_eq_write_fields s x y e0 h1 h2 h3 h4 h5)
    suffices ∀ (xs : List (StreamId × List WriteEvent)) (x y : MatState),
        x.scopes = y.scopes ∧ x.streams = y.streams ∧ x.views = y.views ∧ x.chans = y.chans ∧ x.rootIds = y.rootIds →
        let x' := xs.foldl (fun acc (s, es) => es.foldl (applyWriteEvent s) acc) x
        let y' := xs.foldl (fun acc (s, es) => es.foldl (applyWriteEvent s) acc) y
        x'.scopes = y'.scopes ∧ x'.streams = y'.streams ∧ x'.views = y'.views ∧ x'.chans = y'.chans ∧ x'.rootIds = y'.rootIds from
      this pre
    intro xs; induction xs with
    | nil => intro x y hxy; exact hxy
    | cons p0 rest0 ih0 => rcases p0 with ⟨s0, es0⟩; intro x y hxy; simp only [List.foldl_cons]; exact ih0 _ _ (hStep s0 es0 x y hxy)
  let ma := W.logs.authLog.foldl applyAuthEvent (initMatState F W.logs.writeLogs)
  let ma' := l'.authLog.foldl applyAuthEvent (initMatState F l'.writeLogs)
  have hMaInit : ma.scopes = ma'.scopes ∧ ma.streams = ma'.streams ∧ ma.views = ma'.views ∧ ma.chans = ma'.chans ∧ ma.rootIds = ma'.rootIds := by
    have h1 := foldl_auth_preserves_write_fields W.logs.authLog (initMatState F W.logs.writeLogs)
    have h2 := foldl_auth_preserves_write_fields l'.authLog (initMatState F l'.writeLogs)
    rw [h1.1, h1.2.1, h1.2.2.1, h1.2.2.2.1, h1.2.2.2.2, h2.1, h2.2.1, h2.2.2.1, h2.2.2.2.1, h2.2.2.2.2]
    exact ⟨rfl, rfl, rfl, rfl, rfl⟩
  let mMid := evs.foldl (applyWriteEvent cs) (pre.foldl (fun acc (s, es) => es.foldl (applyWriteEvent s) acc) ma)
  let mMid' := evs.foldl (applyWriteEvent cs) (pre.foldl (fun acc (s, es) => es.foldl (applyWriteEvent s) acc) ma')
  have hMidEq : mMid.scopes = mMid'.scopes ∧ mMid.streams = mMid'.streams := by
    have hPreFull := hPreEq ma ma' hMaInit
    have hStep2 : ∀ (es : List WriteEvent) (x y : MatState),
        x.scopes = y.scopes ∧ x.streams = y.streams ∧ x.views = y.views ∧ x.chans = y.chans ∧ x.rootIds = y.rootIds →
        let x' := es.foldl (applyWriteEvent cs) x
        let y' := es.foldl (applyWriteEvent cs) y
        x'.scopes = y'.scopes ∧ x'.streams = y'.streams ∧ x'.views = y'.views ∧ x'.chans = y'.chans ∧ x'.rootIds = y'.rootIds := by
      intro es; induction es with
      | nil => intro x y h; exact h
      | cons e0 rest0 ih0 =>
        intro x y ⟨h1, h2, h3, h4, h5⟩; simp only [List.foldl_cons]
        exact ih0 _ _ (applyWriteEvent_eq_write_fields cs x y e0 h1 h2 h3 h4 h5)
    have r := hStep2 evs _ _ hPreFull; exact ⟨r.1, r.2.1⟩
  have hMidMeta : (∃ sc0, assocLookup mMid.scopes scp = some sc0 ∧ sc0.controlStream = cs) ∧
                  assocLookup mMid.streams cs = some { streamId := cs, scopeId := scp } := by
    have hNoEvs := fun ev' hev' => hNoOther cs evs ev' hMemInit hev'
    have hStepQ : ∀ (es : List WriteEvent) (m0 : MatState),
        (∀ ev', ev' ∈ es → match ev'.payload with
          | .initBundle scp' _ _ _ _ _ _ _ _ _ _ => (scp' = scp → cs = cs) ∧ (cs = cs → scp' = scp)
          | .initExtraStream scp' => cs = cs → scp' = scp
          | _ => True) →
        ((∃ sc0, assocLookup m0.scopes scp = some sc0 ∧ sc0.controlStream = cs) ∧
          assocLookup m0.streams cs = some { streamId := cs, scopeId := scp }) →
        ((∃ sc0, assocLookup (es.foldl (applyWriteEvent cs) m0).scopes scp = some sc0 ∧ sc0.controlStream = cs) ∧
          assocLookup (es.foldl (applyWriteEvent cs) m0).streams cs = some { streamId := cs, scopeId := scp }) := by
      intro es; induction es with
      | nil => intro m0 _ h; exact h
      | cons e0 rest0 ih0 =>
        intro m0 hN ⟨⟨sc0, hSc0, hCs0⟩, hSt0⟩; simp only [List.foldl_cons]
        apply ih0 _ (fun e' he' => hN e' (List.mem_cons_of_mem _ he'))
        have hH := hN e0 List.mem_cons_self
        rcases e0 with ⟨_, _, pay⟩; cases pay <;> dsimp [applyWriteEvent]
        all_goals try exact ⟨⟨sc0, hSc0, hCs0⟩, hSt0⟩
        · rename_i scp1 _ _ _ _ _ _ _ _ _ _; dsimp at hH; have := hH.2 rfl; subst this
          exact ⟨⟨_, assocLookup_set_same _ _ _, rfl⟩, assocLookup_set_same _ _ _⟩
        · rename_i scp1; dsimp at hH; have := hH rfl; subst this
          exact ⟨⟨sc0, hSc0, hCs0⟩, assocLookup_set_same _ _ _⟩
        all_goals try (split <;> exact ⟨⟨sc0, hSc0, hCs0⟩, hSt0⟩)
        all_goals try (cases assocLookup m0.streams cs <;> exact ⟨⟨sc0, hSc0, hCs0⟩, hSt0⟩)
        all_goals (
          rw [hSt0]; dsimp; rw [hSc0]; dsimp; simp only [hCs0, ↓reduceIte]
          refine ⟨⟨_, assocLookup_set_same _ _ _, ?_⟩, hSt0⟩
          try rw [applyPolicyUpdate_controlStream]
          first | exact rfl | exact hCs0)
    clear hMidEq hPreEq
    suffices ∀ (es : List WriteEvent) (m0 : MatState),
        evInit ∈ es →
        (∀ ev', ev' ∈ es → match ev'.payload with
          | .initBundle scp' _ _ _ _ _ _ _ _ _ _ => (scp' = scp → cs = cs) ∧ (cs = cs → scp' = scp)
          | .initExtraStream scp' => cs = cs → scp' = scp
          | _ => True) →
        ((∃ sc0, assocLookup (es.foldl (applyWriteEvent cs) m0).scopes scp = some sc0 ∧ sc0.controlStream = cs) ∧
          assocLookup (es.foldl (applyWriteEvent cs) m0).streams cs = some { streamId := cs, scopeId := scp }) from
      this evs _ hEvInit hNoEvs
    intro es; induction es with
    | nil => intro _ hm; cases hm
    | cons e0 rest0 ih0 =>
      intro m0 hm hN; simp only [List.foldl_cons]
      cases hm with
      | head =>
        have hSet : (∃ sc0, assocLookup (applyWriteEvent cs m0 evInit).scopes scp = some sc0 ∧ sc0.controlStream = cs) ∧
                    assocLookup (applyWriteEvent cs m0 evInit).streams cs = some { streamId := cs, scopeId := scp } := by
          rcases evInit with ⟨_, _, pay⟩; cases pay <;> dsimp at hPayInit <;> try exact False.elim hPayInit
          subst hPayInit; unfold applyWriteEvent; dsimp
          exact ⟨⟨_, assocLookup_set_same _ _ _, rfl⟩, assocLookup_set_same _ _ _⟩
        exact hStepQ rest0 _ (fun e' he' => hN e' (List.mem_cons_of_mem _ he')) hSet
      | tail _ ht => exact ih0 _ ht (fun e' he' => hN e' (List.mem_cons_of_mem _ he'))
  rcases hMidMeta with ⟨⟨scMid, hScMid, hCsMid⟩, hStMid⟩
  have hPostNo : ∀ s es' ev', (s, es') ∈ post → ev' ∈ es' →
      match ev'.payload with | .initBundle scp' _ _ _ _ _ _ _ _ _ _ => scp' = scp → s = cs | _ => True := by
    intro s es' ev' hm hev'
    have hMemOrig : (s, es') ∈ W.logs.writeLogs := by rw [hEqWls]; simp [hm]
    have h0 := hNoOther s es' ev' hMemOrig hev'
    rcases ev' with ⟨_, _, pay⟩; cases pay <;> dsimp at h0 ⊢ <;> try trivial
    exact h0.1
  have hIn := (foldl_inLogs_preserves_auth_and_write_fields W.logs.inLogs
    (W.logs.writeLogs.foldl (fun acc (s, es) => es.foldl (applyWriteEvent s) acc) ma)).2.2.2.2.2.1
  have hFoldSplit : W.logs.writeLogs.foldl (fun acc (s, es) => es.foldl (applyWriteEvent s) acc) ma =
      post.foldl (fun acc (s, es) => es.foldl (applyWriteEvent s) acc) mMid := by
    rw [hEqWls, List.foldl_append]; rfl
  have hScEq : scMid = sc := by
    unfold fold at hSc; dsimp at hSc; rw [hIn, hFoldSplit] at hSc
    rw [hPostPres post mMid hPostNot hPostNo (fun sc0 hL => by rw [hScMid] at hL; cases hL; exact hCsMid)] at hSc
    rw [hScMid] at hSc; cases hSc; rfl
  subst hScEq
  have hIn' := (foldl_inLogs_preserves_auth_and_write_fields l'.inLogs
    (l'.writeLogs.foldl (fun acc (s, es) => es.foldl (applyWriteEvent s) acc) ma')).2.2.2.2.2.1
  have hFoldSplit' : l'.writeLogs.foldl (fun acc (s, es) => es.foldl (applyWriteEvent s) acc) ma' =
      post.foldl (fun acc (s, es) => es.foldl (applyWriteEvent s) acc)
        (applyWriteEvent cs mMid' { seq := evs.length, prov := prov, payload := .updatePolicy upd }) := by
    rw [hL'Write, List.foldl_append]; simp [List.foldl_cons, List.foldl_append, mMid']
  let mAfter := applyWriteEvent cs mMid' { seq := evs.length, prov := prov, payload := .updatePolicy upd }
  have hAfterEv : assocLookup mAfter.scopes scp = some (applyPolicyUpdate scMid upd) := by
    dsimp [mAfter, applyWriteEvent]
    rw [← hMidEq.2, hStMid]; dsimp; rw [← hMidEq.1, hScMid]; dsimp; rw [hCsMid]; simp [assocLookup_set_same]
  have hAfterCtrl : ∀ sc0, assocLookup mAfter.scopes scp = some sc0 → sc0.controlStream = cs := by
    intro sc0 hL; rw [hAfterEv] at hL; cases hL; cases upd <;> exact hCsMid
  have hAfterStreams : mAfter.streams = mMid.streams := by
    dsimp [mAfter, applyWriteEvent]; rw [← hMidEq.2, hStMid]; dsimp; rw [← hMidEq.1, hScMid]; dsimp; rw [hCsMid]; simp [hMidEq.2]
  have hAfterOther : ∀ scp', scp' ≠ scp → assocLookup mAfter.scopes scp' = assocLookup mMid.scopes scp' := by
    intro scp' hNe'
    dsimp [mAfter, applyWriteEvent]; rw [← hMidEq.2, hStMid]; dsimp; rw [← hMidEq.1, hScMid]; dsimp; rw [hCsMid]; simp
    rw [assocLookup_set_other _ _ _ _ (Ne.symm hNe')]
  refine ⟨?_, ?_⟩
  · unfold fold; dsimp; rw [hIn', hFoldSplit']
    rw [hPostPres post mAfter hPostNot hPostNo hAfterCtrl, hAfterEv]
  · intro scp' hNe'
    have hR := hRelPost post mAfter mMid hPostNot hPostNo
      ⟨hAfterStreams, hAfterCtrl, fun sc0 hL => by rw [hScMid] at hL; cases hL; exact hCsMid, hAfterOther⟩
    unfold fold; dsimp; rw [hIn', hIn, hFoldSplit', hFoldSplit]
    exact hR.2.2.2 scp' hNe'

/-- Exact root-scope update lemma (instant corollary of `fold_appendWrite_scope_updatePolicy`). -/
theorem fold_appendWrite_root_updatePolicy {F : FloorConfig} {W : World}
    (hInv : CoreInv F W) (prov : Provenance) (upd : PolicyUpdate)
    (sc : ScopeState) (hSc : assocLookup (fold F W.logs).scopes F.root.scp = some sc) :
    assocLookup (fold F (appendWriteEvent W.logs F.root.str prov (.updatePolicy upd)).1).scopes F.root.scp =
      some (applyPolicyUpdate sc upd) := by
  have hCs : sc.controlStream = F.root.str := by
    rcases (coreInv_rootMeta hInv).1 with ⟨sc0, hSc0, hCs0⟩
    rw [hSc] at hSc0; cases hSc0; exact hCs0
  have h := (fold_appendWrite_scope_updatePolicy hInv F.root.scp sc hSc prov upd).1
  rwa [hCs] at h

/-! ## CoreInv Preservation Across `step` & `Reachable` -/

theorem coreInv_genesis (F : FloorConfig) (E0 : ExtWorld) (q b : Nat) (hwf : FloorWF F) :
    CoreInv F (genesis F E0 q b) where
  floorEq := rfl
  writeKeysNodup := by simp [genesis, assocKeys]
  seeded := by
    constructor
    · intro s evs hL; dsimp [genesis, assocLookup] at hL
      split at hL
      · cases hL; exact ⟨_, List.mem_cons_self, trivial⟩
      · cases hL
    · intro c evs hL; dsimp [genesis, assocLookup] at hL
      split at hL
      · rename_i heq; subst heq; cases hL
        exact ⟨F.root.str, _, _, by dsimp [genesis, assocLookup]; simp only [↓reduceIte]; rfl, List.mem_cons_self, rfl⟩
      · cases hL
  rootAnchorValid := by
    have hAuth := fold_auth_fields_eq_authFold F (genesis F E0 q b).logs
    rcases hwf.rootRecKey with ⟨n, hk⟩
    refine ⟨F.genesisRootRec, n, ?_, hwf.rootRecVer, hwf.rootRecValid, hk⟩
    rw [hAuth.2.2.1]; dsimp [genesis, initMatState, assocLookup]; simp only [↓reduceIte]
  rootSeeded := ⟨_, by dsimp [genesis, assocLookup]; simp only [↓reduceIte]; rfl, _, List.mem_cons_self, rfl⟩
  rootViewSeeded := ⟨_, _, List.mem_cons_self, List.mem_cons_self, rfl, rfl⟩
  noOtherRootInit := fun s evs ev hm hev => by
    simp [genesis] at hm; rcases hm with ⟨rfl, rfl⟩
    simp at hev; subst hev; exact ⟨fun _ => rfl, fun _ => rfl⟩
  rootViewOwned := fun s evs ev hm hev => by
    simp [genesis] at hm; rcases hm with ⟨rfl, rfl⟩
    simp at hev; subst hev; exact fun _ => rfl
  scopeInitUnique := fun s₁ evs₁ ev₁ hm₁ hev₁ => by
    simp [genesis] at hm₁; rcases hm₁ with ⟨rfl, rfl⟩
    simp at hev₁; subst hev₁
    intro s₂ evs₂ ev₂ hm₂ hev₂
    simp [genesis] at hm₂; rcases hm₂ with ⟨rfl, rfl⟩
    simp at hev₂; subst hev₂; exact ⟨fun _ => rfl, fun _ => rfl⟩
  credsOwned := fun p binds cb hL hb => by
    have hAuth := fold_auth_fields_eq_authFold F (genesis F E0 q b).logs
    rw [hAuth.1] at hL; dsimp [genesis, initMatState] at hL
    suffices ∀ (gcs : List (HumanId × CredBind)) (acc : List (HumanId × List CredBind)),
        (∀ p0 b0, (p0, b0) ∈ gcs → b0.verifier ∈ F.piVer ∧ b0.cfg.valid = true ∧ ∃ n, b0.key = .privKey p0 n) →
        (∀ p0 bs0 b0, assocLookup acc p0 = some bs0 → b0 ∈ bs0 →
          b0.verifier ∈ F.piVer ∧ b0.cfg.valid = true ∧ ∃ n, b0.key = .privKey p0 n) →
        ∀ p0 bs0 b0, assocLookup (gcs.foldl (fun a (x, y) => assocSet a x (insertUnique y ((assocLookup a x).getD []))) acc) p0 = some bs0 →
          b0 ∈ bs0 → b0.verifier ∈ F.piVer ∧ b0.cfg.valid = true ∧ ∃ n, b0.key = .privKey p0 n by
      exact this F.genesisCreds [] hwf.credsValid (fun _ _ _ h => by cases h) p binds cb hL hb
    intro gcs; induction gcs with
    | nil => intro acc _ hAcc; exact hAcc
    | cons pb rest ih =>
      rcases pb with ⟨p1, b1⟩; intro acc hG hAcc; simp only [List.foldl_cons]
      apply ih _ (fun x y hm => hG x y (List.mem_cons_of_mem _ hm))
      intro p0 bs0 b0 hLook hMem
      by_cases heq : p1 = p0
      · subst heq; rw [assocLookup_set_same] at hLook; cases hLook
        rw [mem_insertUnique_iff] at hMem
        cases hMem with
        | inl heqB => subst heqB; exact hG p1 b0 List.mem_cons_self
        | inr hOld =>
          cases hCur : assocLookup acc p1 with
          | none => rw [hCur] at hOld; cases hOld
          | some cs => rw [hCur] at hOld; exact hAcc p1 cs b0 hCur hOld
      · rw [assocLookup_set_other _ _ _ _ heq] at hLook; exact hAcc p0 bs0 b0 hLook hMem
  humRecsOwned := fun p anc hL => by
    have hAuth := fold_auth_fields_eq_authFold F (genesis F E0 q b).logs
    rw [hAuth.2.1] at hL; dsimp [genesis, initMatState] at hL
    suffices ∀ (hrs : List (HumanId × RecoveryAnchor)) (acc : List (HumanId × RecoveryAnchor)),
        (∀ p0 r0, (p0, r0) ∈ hrs → r0.verifier ∈ F.piVer ∧ r0.cfg.valid = true ∧ ∃ n, r0.key = .humRecKey p0 n) →
        (∀ p0 r0, assocLookup acc p0 = some r0 →
          r0.verifier ∈ F.piVer ∧ r0.cfg.valid = true ∧ ∃ n, r0.key = .humRecKey p0 n) →
        ∀ p0 r0, assocLookup (hrs.foldl (fun a (x, y) => assocSet a x y) acc) p0 = some r0 →
          r0.verifier ∈ F.piVer ∧ r0.cfg.valid = true ∧ ∃ n, r0.key = .humRecKey p0 n by
      exact this F.genesisHumRecs [] hwf.humRecsValid (fun _ _ h => by cases h) p anc hL
    intro hrs; induction hrs with
    | nil => intro acc _ hAcc; exact hAcc
    | cons pr rest ih =>
      rcases pr with ⟨p1, r1⟩; intro acc hH hAcc; simp only [List.foldl_cons]
      apply ih _ (fun x y hm => hH x y (List.mem_cons_of_mem _ hm))
      intro p0 r0 hLook
      by_cases heq : p1 = p0
      · subst heq; rw [assocLookup_set_same] at hLook; cases hLook; exact hH p1 r1 List.mem_cons_self
      · rw [assocLookup_set_other _ _ _ _ heq] at hLook; exact hAcc p0 r0 hLook
  rootPostGenesisAccountable := fun evs ev hL hEv hSeq => by
    dsimp [genesis, assocLookup] at hL; simp at hL; subst hL
    simp at hEv; subst hEv; cases hSeq

theorem coreInv_appendWrite_key {F : FloorConfig} {W : World} (hInv : CoreInv F W)
    (s : StreamId) (prov : Provenance) (payload : WritePayload)
    (hInKeys : s ∈ assocKeys W.logs.writeLogs)
    (hNotInit : match payload with
      | .initBundle _ _ _ _ _ _ _ _ _ _ _ => False
      | .initExtraStream _ => False
      | .createView vw scp _ => vw = F.root.vw → scp = F.root.scp
      | _ => True)
    (hNotGen : prov.root ≠ .genesis)
    (qN : List NotifyEnv) (qR : List ReactEnv) (obs : List (HumanId × List Observation)) :
    CoreInv F { W with logs := (appendWriteEvent W.logs s prov payload).1,
                       qNotify := qN, qReact := qR, obsBuf := obs } := by
  rcases assocLookup_isSome_of_mem_keys hInKeys with ⟨cur, hCur⟩
  have hAuthSame := fold_auth_fields_indep_of_writeLogs_inLogs F
    (appendWriteEvent W.logs s prov payload).1 W.logs rfl
  refine
    { floorEq := hInv.floorEq
      writeKeysNodup := nodup_assocKeys_assocSet _ _ _ hInv.writeKeysNodup
      seeded := ?_
      rootAnchorValid := by rw [hAuthSame.2.2.1]; exact hInv.rootAnchorValid
      rootSeeded := ?_
      rootViewSeeded := ?_
      noOtherRootInit := ?_
      rootViewOwned := ?_
      scopeInitUnique := ?_
      credsOwned := by rw [hAuthSame.1]; exact hInv.credsOwned
      humRecsOwned := by rw [hAuthSame.2.1]; exact hInv.humRecsOwned
      rootPostGenesisAccountable := ?_ }
  · constructor
    · intro s' evs hL; dsimp [appendWriteEvent] at hL
      by_cases heq : s = s'
      · subst heq; rw [assocLookup_set_same, hCur] at hL; cases hL
        rcases hInv.seeded.1 s cur hCur with ⟨ev0, hEv0, hK0⟩
        exact ⟨ev0, List.mem_append_left _ hEv0, hK0⟩
      · rw [assocLookup_set_other _ _ _ _ heq] at hL; exact hInv.seeded.1 s' evs hL
    · intro c evs hL
      rcases hInv.seeded.2 c evs hL with ⟨s0, sevs, ev0, hS0, hEv0, hCh0⟩
      dsimp [appendWriteEvent]
      by_cases heq : s = s0
      · subst heq; rw [hCur] at hS0; cases hS0
        refine ⟨s, cur ++ [{ seq := cur.length, prov := prov, payload := payload }], ev0, ?_, List.mem_append_left _ hEv0, hCh0⟩
        rw [assocLookup_set_same, hCur]; rfl
      · exact ⟨s0, sevs, ev0, by rw [assocLookup_set_other _ _ _ _ heq]; exact hS0, hEv0, hCh0⟩
  · rcases hInv.rootSeeded with ⟨revs, hR, ev0, hEv0, hPay0⟩
    dsimp [appendWriteEvent]
    by_cases heq : s = F.root.str
    · subst heq; rw [hCur] at hR; cases hR
      refine ⟨cur ++ [{ seq := cur.length, prov := prov, payload := payload }], ?_, ev0, List.mem_append_left _ hEv0, hPay0⟩
      rw [assocLookup_set_same, hCur]; rfl
    · exact ⟨revs, by rw [assocLookup_set_other _ _ _ _ heq]; exact hR, ev0, hEv0, hPay0⟩
  · rcases hInv.rootViewSeeded with ⟨revs, ev0, hMemR, hEv0, hPay0⟩
    have hR := mem_of_assocLookup_nodup hInv.writeKeysNodup hMemR
    dsimp [appendWriteEvent]
    by_cases heq : s = F.root.str
    · subst heq; rw [hCur] at hR; cases hR
      refine ⟨cur ++ [{ seq := cur.length, prov := prov, payload := payload }], ev0, ?_, List.mem_append_left _ hEv0, hPay0⟩
      exact assocLookup_mem (by rw [assocLookup_set_same, hCur]; rfl)
    · exact ⟨revs, ev0, assocLookup_mem (by rw [assocLookup_set_other _ _ _ _ heq]; exact hR), hEv0, hPay0⟩
  · intro s' evs' ev' hMem hEv'
    dsimp [appendWriteEvent] at hMem
    cases mem_assocSet_or hMem with
    | inl hNew =>
      rcases hNew with ⟨rfl, rfl⟩
      rw [hCur] at hEv'; dsimp at hEv'
      simp only [List.mem_append, List.mem_singleton] at hEv'
      cases hEv' with
      | inl hOld => exact hInv.noOtherRootInit s' cur ev' (assocLookup_mem hCur) hOld
      | inr hEq =>
        subst hEq
        cases hp : payload <;> rw [hp] at hNotInit <;> try exact False.elim hNotInit
        all_goals trivial
    | inr hOld => exact hInv.noOtherRootInit s' evs' ev' hOld hEv'
  · intro s' evs' ev' hMem hEv'
    dsimp [appendWriteEvent] at hMem
    cases mem_assocSet_or hMem with
    | inl hNew =>
      rcases hNew with ⟨rfl, rfl⟩
      rw [hCur] at hEv'; dsimp at hEv'
      simp only [List.mem_append, List.mem_singleton] at hEv'
      cases hEv' with
      | inl hOld => exact hInv.rootViewOwned s' cur ev' (assocLookup_mem hCur) hOld
      | inr hEq =>
        subst hEq
        cases hp : payload <;> rw [hp] at hNotInit <;> try exact False.elim hNotInit
        · exact hNotInit
        all_goals trivial
    | inr hOld => exact hInv.rootViewOwned s' evs' ev' hOld hEv'
  · intro s₁ evs₁ ev₁ hMem₁ hEv₁
    dsimp [appendWriteEvent] at hMem₁
    have hOldEv : ∀ s' evs' ev', (s', evs') ∈ assocSet W.logs.writeLogs s ((assocLookup W.logs.writeLogs s).getD [] ++ [{ seq := ((assocLookup W.logs.writeLogs s).getD []).length, prov := prov, payload := payload }]) →
        ev' ∈ evs' →
        (∃ es0, (s', es0) ∈ W.logs.writeLogs ∧ ev' ∈ es0) ∨ ev'.payload = payload := by
      intro s' evs' ev' hM hE
      cases mem_assocSet_or hM with
      | inl hN =>
        rcases hN with ⟨rfl, rfl⟩; rw [hCur] at hE; dsimp at hE
        simp only [List.mem_append, List.mem_singleton] at hE
        cases hE with
        | inl hO => exact Or.inl ⟨cur, assocLookup_mem hCur, hO⟩
        | inr hEq => subst hEq; exact Or.inr rfl
      | inr hO => exact Or.inl ⟨evs', hO, hE⟩
    cases hOldEv s₁ evs₁ ev₁ hMem₁ hEv₁ with
    | inr hEqPay =>
      cases hp : payload <;> rw [hp] at hNotInit hEqPay <;> try exact False.elim hNotInit
      all_goals (rw [hEqPay]; trivial)
    | inl hOrig₁ =>
      rcases hOrig₁ with ⟨es₁, hM₁, hE₁⟩
      cases hp₁ : ev₁.payload <;> try trivial
      intro s₂ evs₂ ev₂ hMem₂ hEv₂
      cases hOldEv s₂ evs₂ ev₂ hMem₂ hEv₂ with
      | inr hEqPay =>
        cases hp : payload <;> rw [hp] at hNotInit hEqPay <;> try exact False.elim hNotInit
        all_goals (rw [hEqPay]; trivial)
      | inl hOrig₂ =>
        rcases hOrig₂ with ⟨es₂, hM₂, hE₂⟩
        have hU := hInv.scopeInitUnique s₁ es₁ ev₁ hM₁ hE₁
        rw [hp₁] at hU; exact hU s₂ es₂ ev₂ hM₂ hE₂
  · intro evs ev hL hEv hSeq
    dsimp [appendWriteEvent] at hL
    by_cases heq : s = F.root.str
    · subst heq; rw [assocLookup_set_same, hCur] at hL; cases hL
      simp only [List.mem_append, List.mem_singleton] at hEv
      cases hEv with
      | inl hOld => exact hInv.rootPostGenesisAccountable cur ev hCur hOld hSeq
      | inr hEq => subst hEq; exact hNotGen
    · rw [assocLookup_set_other _ _ _ _ heq] at hL
      exact hInv.rootPostGenesisAccountable evs ev hL hEv hSeq

theorem coreInv_appendChan_seeded {F : FloorConfig} {W : World} (hInv : CoreInv F W)
    (c : ChanId) (ev : ChanEvent)
    (hBacked : ∃ s sevs e0, assocLookup W.logs.writeLogs s = some sevs ∧ e0 ∈ sevs ∧
      match e0.payload with | .initBundle _ _ _ _ _ ch _ _ _ _ _ => ch = c | _ => False)
    (qN : List NotifyEnv) (qR : List ReactEnv) (obs : List (HumanId × List Observation)) :
    CoreInv F { W with logs := (appendChanEvent W.logs c ev).1,
                       qNotify := qN, qReact := qR, obsBuf := obs } := by
  have hAuthSame := fold_auth_fields_indep_of_writeLogs_inLogs F
    (appendChanEvent W.logs c ev).1 W.logs rfl
  refine
    { floorEq := hInv.floorEq
      writeKeysNodup := hInv.writeKeysNodup
      seeded := ?_
      rootAnchorValid := by rw [hAuthSame.2.2.1]; exact hInv.rootAnchorValid
      rootSeeded := hInv.rootSeeded
      rootViewSeeded := hInv.rootViewSeeded
      noOtherRootInit := hInv.noOtherRootInit
      rootViewOwned := hInv.rootViewOwned
      scopeInitUnique := hInv.scopeInitUnique
      credsOwned := by rw [hAuthSame.1]; exact hInv.credsOwned
      humRecsOwned := by rw [hAuthSame.2.1]; exact hInv.humRecsOwned
      rootPostGenesisAccountable := hInv.rootPostGenesisAccountable }
  constructor
  · exact hInv.seeded.1
  · intro c' evs hL; dsimp [appendChanEvent] at hL
    by_cases heq : c = c'
    · subst heq; exact hBacked
    · rw [assocLookup_set_other _ _ _ _ heq] at hL; exact hInv.seeded.2 c' evs hL

theorem coreInv_appendChan {F : FloorConfig} {W : World} (hInv : CoreInv F W)
    (c : ChanId) (cm : ChanMeta) (ev : ChanEvent)
    (hCh : assocLookup (fold F W.logs).chans c = some cm)
    (qN : List NotifyEnv) (qR : List ReactEnv) (obs : List (HumanId × List Observation)) :
    CoreInv F { W with logs := (appendChanEvent W.logs c ev).1,
                       qNotify := qN, qReact := qR, obsBuf := obs } :=
  coreInv_appendChan_seeded hInv c ev (by
    rcases ((registered_meta_in_writeLogs F W.logs).2.2.2 c cm hCh).2 with ⟨s, sevs, e0, hMem, hE0, hCh0⟩
    exact ⟨s, sevs, e0, mem_of_assocLookup_nodup hInv.writeKeysNodup hMem, hE0, hCh0⟩) qN qR obs

theorem coreInv_appendAuth {F : FloorConfig} {W : World} (hInv : CoreInv F W) (ev : AuthEvent)
    (hScopeRec : ∃ anc n,
      assocLookup (applyAuthEvent (fold F W.logs) ev).scopeRecs F.root.scp = some anc ∧
      anc.verifier ∈ F.piVer ∧ anc.cfg.valid = true ∧
      anc.key = AuthKey.scopeRecKey F.root.scp n)
    (hCreds : ∀ p binds b,
      assocLookup (applyAuthEvent (fold F W.logs) ev).creds p = some binds → b ∈ binds →
      b.verifier ∈ F.piVer ∧ b.cfg.valid = true ∧ ∃ n, b.key = AuthKey.privKey p n)
    (hHumRecs : ∀ p anc,
      assocLookup (applyAuthEvent (fold F W.logs) ev).humRecs p = some anc →
      anc.verifier ∈ F.piVer ∧ anc.cfg.valid = true ∧ ∃ n, anc.key = AuthKey.humRecKey p n)
    (tau' : Tick) (qN : List NotifyEnv) (qR : List ReactEnv) (obs : List (HumanId × List Observation)) :
    CoreInv F { W with logs := appendAuthEvent W.logs ev,
                       tau := tau', qNotify := qN, qReact := qR, obsBuf := obs } := by
  have hA := fold_auth_append F W.logs ev
  exact
    { floorEq := hInv.floorEq
      writeKeysNodup := hInv.writeKeysNodup
      seeded := hInv.seeded
      rootAnchorValid := by rw [hA.2.2.1]; exact hScopeRec
      rootSeeded := hInv.rootSeeded
      rootViewSeeded := hInv.rootViewSeeded
      noOtherRootInit := hInv.noOtherRootInit
      rootViewOwned := hInv.rootViewOwned
      scopeInitUnique := hInv.scopeInitUnique
      credsOwned := by rw [hA.1]; exact hCreds
      humRecsOwned := by rw [hA.2.1]; exact hHumRecs
      rootPostGenesisAccountable := hInv.rootPostGenesisAccountable }

theorem coreInv_appendAuth_neutral {F : FloorConfig} {W : World} (hInv : CoreInv F W) (ev : AuthEvent)
    (hSame :
      (applyAuthEvent (fold F W.logs) ev).scopeRecs = (fold F W.logs).scopeRecs ∧
      (applyAuthEvent (fold F W.logs) ev).creds = (fold F W.logs).creds ∧
      (applyAuthEvent (fold F W.logs) ev).humRecs = (fold F W.logs).humRecs)
    (tau' : Tick) (qN : List NotifyEnv) (qR : List ReactEnv) (obs : List (HumanId × List Observation)) :
    CoreInv F { W with logs := appendAuthEvent W.logs ev,
                       tau := tau', qNotify := qN, qReact := qR, obsBuf := obs } :=
  coreInv_appendAuth hInv ev
    (by rw [hSame.1]; exact hInv.rootAnchorValid)
    (by rw [hSame.2.1]; exact hInv.credsOwned)
    (by rw [hSame.2.2]; exact hInv.humRecsOwned)
    tau' qN qR obs

theorem coreInv_appendEsc {F : FloorConfig} {W : World} (hInv : CoreInv F W) (ev : EscEvent)
    (qN : List NotifyEnv) (qR : List ReactEnv) (obs : List (HumanId × List Observation)) :
    CoreInv F { W with logs := appendEscEvent W.logs ev, qNotify := qN, qReact := qR, obsBuf := obs } := by
  have hAuthSame := fold_auth_fields_indep_of_writeLogs_inLogs F (appendEscEvent W.logs ev) W.logs rfl
  exact
    { floorEq := hInv.floorEq
      writeKeysNodup := hInv.writeKeysNodup
      seeded := hInv.seeded
      rootAnchorValid := by rw [hAuthSame.2.2.1]; exact hInv.rootAnchorValid
      rootSeeded := hInv.rootSeeded
      rootViewSeeded := hInv.rootViewSeeded
      noOtherRootInit := hInv.noOtherRootInit
      rootViewOwned := hInv.rootViewOwned
      scopeInitUnique := hInv.scopeInitUnique
      credsOwned := by rw [hAuthSame.1]; exact hInv.credsOwned
      humRecsOwned := by rw [hAuthSame.2.1]; exact hInv.humRecsOwned
      rootPostGenesisAccountable := hInv.rootPostGenesisAccountable }

theorem validCredBind_props {F : FloorConfig} {p : HumanId} {b : CredBind}
    (h : validCredBindForHuman F p b = true) :
    b.verifier ∈ F.piVer ∧ b.cfg.valid = true ∧ ∃ n, b.key = .privKey p n := by
  unfold validCredBindForHuman at h
  cases hk : b.key with
  | privKey q n =>
    rw [hk] at h; simp [Bool.and_eq_true, memB_iff] at h
    exact ⟨h.1.2, h.2, n, by rw [h.1.1]⟩
  | scopeRecKey _ _ | humRecKey _ _ => rw [hk] at h; cases h

theorem validHumRec_props {F : FloorConfig} {p : HumanId} {r : RecoveryAnchor}
    (h : validHumRecForHuman F p r = true) :
    r.verifier ∈ F.piVer ∧ r.cfg.valid = true ∧ ∃ n, r.key = .humRecKey p n := by
  unfold validHumRecForHuman at h
  cases hk : r.key with
  | humRecKey q n =>
    rw [hk] at h; simp [Bool.and_eq_true, memB_iff] at h
    exact ⟨h.1.2, h.2, n, by rw [h.1.1]⟩
  | privKey _ _ | scopeRecKey _ _ => rw [hk] at h; cases h

theorem validScopeRec_props {F : FloorConfig} {scp : ScopeId} {r : RecoveryAnchor}
    (h : validScopeRecForScope F scp r = true) :
    r.verifier ∈ F.piVer ∧ r.cfg.valid = true ∧ ∃ n, r.key = .scopeRecKey scp n := by
  unfold validScopeRecForScope at h
  cases hk : r.key with
  | scopeRecKey scp' n =>
    rw [hk] at h; simp [Bool.and_eq_true, memB_iff] at h
    exact ⟨h.1.2, h.2, n, by rw [h.1.1]⟩
  | privKey _ _ | humRecKey _ _ => rw [hk] at h; cases h

theorem coreInv_bundle_reanchor {F : FloorConfig} {W : World} (hInv : CoreInv F W)
    (sT : StreamId) (prov : Provenance) (isPub : Bool) (bundle : List (Sym × RevId))
    (hInKeys : sT ∈ assocKeys W.logs.writeLogs) (hNotGen : prov.root ≠ .genesis)
    (tgts0 : List (WatchTarget × Nat)) :
    let res := bundle.foldl (fun (accL, accT) (sym, r) =>
      let (lNext, seq) := appendWriteEvent accL sT prov (.reanchorRev r isPub (some sym))
      (lNext, accT ++ [(.watchStream sT, seq)])) (W.logs, tgts0)
    CoreInv F { W with logs := res.1 } := by
  induction bundle generalizing W tgts0 with
  | nil => exact hInv
  | cons sr rest ih =>
    rcases sr with ⟨sym, r⟩; simp only [List.foldl_cons]
    have hNext := coreInv_appendWrite_key hInv sT prov (.reanchorRev r isPub (some sym))
                    hInKeys trivial hNotGen W.qNotify W.qReact W.obsBuf
    have hKeys' : sT ∈ assocKeys (appendWriteEvent W.logs sT prov (.reanchorRev r isPub (some sym))).1.writeLogs := by
      dsimp [appendWriteEvent]; exact (mem_assocKeys_assocSet_iff _ _ _ _).mpr (Or.inl rfl)
    exact ih hNext hKeys' _

theorem execOp_staged_valid (F : FloorConfig) (m : MatState) (τ : Tick) (actor : Actor)
    (root : HumanId) (h : CapHandle) (E : ExtWorld) (st st' : ExecState) (op : Op)
    (hPrev : ∀ eff, eff ∈ st.staged →
      match eff with
      | .stageWriteFact s _ _ => streamExists m s = true
      | .stageSubmitAsk c _ _ _ => (assocLookup m.chans c).isSome
      | .stageExtObs obsS _ _ _ _ => streamExists m obsS = true
      | .stageMintDelegate _ _ _ _ => True
      | .stageUpdatePolicy scp _ => (assocLookup m.scopes scp).isSome
      | .stageGrantAccess scp _ _ => (assocLookup m.scopes scp).isSome)
    (hOp : execOp F m τ actor root h E st op = some st') :
    ∀ eff, eff ∈ st'.staged →
      match eff with
      | .stageWriteFact s _ _ => streamExists m s = true
      | .stageSubmitAsk c _ _ _ => (assocLookup m.chans c).isSome
      | .stageExtObs obsS _ _ _ _ => streamExists m obsS = true
      | .stageMintDelegate _ _ _ _ => True
      | .stageUpdatePolicy scp _ => (assocLookup m.scopes scp).isSome
      | .stageGrantAccess scp _ _ => (assocLookup m.scopes scp).isSome := by
  cases op with
  | readFact s k dst =>
    dsimp [execOp] at hOp
    split at hOp
    · cases hOp
    · cases h1 : streamScope m s with
      | none => rw [h1] at hOp; cases hOp
      | some scp =>
        cases h2 : latestVisibleFact m τ actor s k with
        | none => rw [h1, h2] at hOp; cases hOp
        | some p => rw [h1, h2] at hOp; cases hOp; exact hPrev
  | computePure fn srcs dst =>
    dsimp [execOp] at hOp
    cases h1 : collectRegs st.regs srcs with
    | none => rw [h1] at hOp; cases hOp
    | some p => rw [h1] at hOp; cases hOp; exact hPrev
  | writeFact s k src =>
    dsimp [execOp] at hOp
    split at hOp
    · cases hOp
    · cases hss : streamScope m s with
      | none => rw [hss] at hOp; cases hOp
      | some scp =>
        cases hr : assocLookup st.regs src with
        | none => rw [hss, hr] at hOp; cases hOp
        | some tv =>
          rw [hss, hr] at hOp; dsimp at hOp
          split at hOp
          · cases hOp; intro eff heff; simp only [List.mem_append, List.mem_singleton] at heff
            cases heff with
            | inl hOld => exact hPrev eff hOld
            | inr hEq =>
              subst hEq; dsimp; unfold streamScope at hss; unfold streamExists
              cases hl : assocLookup m.streams s with | none => rw [hl] at hss; cases hss | some _ => rfl
          · cases hOp
  | submitAsk c req vis reg =>
    dsimp [execOp] at hOp
    split at hOp
    · cases hOp
    · cases hc : assocLookup m.chans c with
      | none => rw [hc] at hOp; cases hOp
      | some cm =>
        cases hr : assocLookup st.regs reg with
        | none => rw [hc, hr] at hOp; cases hOp
        | some tv =>
          rw [hc, hr] at hOp; dsimp at hOp
          split at hOp
          · cases hOp; intro eff heff; simp only [List.mem_append, List.mem_singleton] at heff
            cases heff with | inl hOld => exact hPrev eff hOld | inr hEq => subst hEq; dsimp; rw [hc]; rfl
          · cases hOp
  | callExternal π argReg obsS fk dst =>
    dsimp [execOp] at hOp
    split at hOp
    · cases hOp
    · cases hss : streamScope m obsS with
      | none => rw [hss] at hOp; cases hOp
      | some scp =>
        cases hr : assocLookup st.regs argReg with
        | none => rw [hss, hr] at hOp; cases hOp
        | some tv =>
          rw [hss, hr] at hOp; dsimp at hOp
          split at hOp
          · cases hOp; intro eff heff; simp only [List.mem_append, List.mem_singleton] at heff
            cases heff with
            | inl hOld => exact hPrev eff hOld
            | inr hEq =>
              subst hEq; dsimp; unfold streamScope at hss; unfold streamExists
              cases hl : assocLookup m.streams obsS with | none => rw [hl] at hss; cases hss | some _ => rfl
          · cases hOp
  | mintDelegate _ _ _ tExp =>
    dsimp [execOp] at hOp
    cases hd : h.delegateCaps with
    | none => rw [hd] at hOp; cases hOp
    | some capCeil =>
      rw [hd] at hOp; dsimp at hOp
      cases hact : actor with
      | hum p =>
        rw [hact] at hOp; dsimp at hOp; split at hOp
        · cases hOp; intro eff heff; simp only [List.mem_append, List.mem_singleton] at heff
          cases heff with | inl hOld => exact hPrev eff hOld | inr hEq => subst hEq; trivial
        · cases hOp
      | agt ag parDel =>
        rw [hact] at hOp; dsimp at hOp
        cases hp : lookupDel m parDel with
        | none => simp only [hp] at hOp; simp at hOp
        | some parRec =>
          simp only [hp] at hOp
          split at hOp <;> (
            split at hOp
            · cases hOp; intro eff heff; simp only [List.mem_append, List.mem_singleton] at heff
              cases heff with | inl hOld => exact hPrev eff hOld | inr hEq => subst hEq; trivial
            · cases hOp)
  | updatePolicy scp upd | grantAccess scp _ _ =>
    dsimp [execOp] at hOp; split at hOp
    · rename_i hCond; cases hOp; intro eff heff; simp only [List.mem_append, List.mem_singleton] at heff
      cases heff with | inl hOld => exact hPrev eff hOld | inr hEq => subst hEq; dsimp; simp only [Bool.and_eq_true, scopeExists] at hCond; exact hCond.2
    · cases hOp
  | forgeExtObs _ _ _ _ => cases hOp

theorem execProg_staged_valid (F : FloorConfig) (m : MatState) (τ : Tick) (actor : Actor)
    (root : HumanId) (h : CapHandle) (E : ExtWorld) (prog : Prog) (effects : List StagedEffect)
    (hExec : execProg F m τ actor root h E prog = some effects) :
    ∀ eff, eff ∈ effects →
      match eff with
      | .stageWriteFact s _ _ => streamExists m s = true
      | .stageSubmitAsk c _ _ _ => (assocLookup m.chans c).isSome
      | .stageExtObs obsS _ _ _ _ => streamExists m obsS = true
      | .stageMintDelegate _ _ _ _ => True
      | .stageUpdatePolicy scp _ => (assocLookup m.scopes scp).isSome
      | .stageGrantAccess scp _ _ => (assocLookup m.scopes scp).isSome := by
  unfold execProg at hExec
  split at hExec
  · cases hExec
  · cases hL : execProgLoop F m τ actor root h E initExecState prog with
    | none => rw [hL] at hExec; cases hExec
    | some stFinal =>
      rw [hL] at hExec; cases hExec
      suffices ∀ (p : Prog) (st st' : ExecState),
          (∀ eff, eff ∈ st.staged →
            match eff with
            | .stageWriteFact s _ _ => streamExists m s = true
            | .stageSubmitAsk c _ _ _ => (assocLookup m.chans c).isSome
            | .stageExtObs obsS _ _ _ _ => streamExists m obsS = true
            | .stageMintDelegate _ _ _ _ => True
            | .stageUpdatePolicy scp _ => (assocLookup m.scopes scp).isSome
            | .stageGrantAccess scp _ _ => (assocLookup m.scopes scp).isSome) →
          execProgLoop F m τ actor root h E st p = some st' →
          ∀ eff, eff ∈ st'.staged →
            match eff with
            | .stageWriteFact s _ _ => streamExists m s = true
            | .stageSubmitAsk c _ _ _ => (assocLookup m.chans c).isSome
            | .stageExtObs obsS _ _ _ _ => streamExists m obsS = true
            | .stageMintDelegate _ _ _ _ => True
            | .stageUpdatePolicy scp _ => (assocLookup m.scopes scp).isSome
            | .stageGrantAccess scp _ _ => (assocLookup m.scopes scp).isSome by
        exact this prog initExecState stFinal (fun _ he => by cases he) hL
      intro p; induction p with
      | nil => intro st st' hP hEq; cases hEq; exact hP
      | cons op rest ih =>
        intro st st' hP hLoop; unfold execProgLoop at hLoop
        cases ho : execOp F m τ actor root h E st op with
        | none => rw [ho] at hLoop; cases hLoop
        | some st1 => rw [ho] at hLoop; exact ih st1 st' (execOp_staged_valid F m τ actor root h E st st1 op hP ho) hLoop

theorem coreInv_applyStagedEffectsGo {F : FloorConfig} {W : World} (hInv : CoreInv F W)
    (m : MatState) (hM : m = fold F W.logs)
    (actor : Actor) (root : HumanId) (prov : Provenance) (hNotGen : prov.root ≠ .genesis)
    (effects : List StagedEffect) (ids usedIds : List Nat) (tgts : List (WatchTarget × Nat))
    (l' : Logs) (tgts' : List (WatchTarget × Nat))
    (hEffs : ∀ eff, eff ∈ effects →
      match eff with
      | .stageWriteFact s _ _ => streamExists m s = true
      | .stageSubmitAsk c _ _ _ => (assocLookup m.chans c).isSome
      | .stageExtObs obsS _ _ _ _ => streamExists m obsS = true
      | .stageMintDelegate _ _ _ _ => True
      | .stageUpdatePolicy scp _ => (assocLookup m.scopes scp).isSome
      | .stageGrantAccess scp _ _ => (assocLookup m.scopes scp).isSome)
    (hRun : applyStagedEffectsGo m actor root prov effects W.logs ids usedIds tgts = some (l', tgts')) :
    CoreInv F { W with logs := l' } := by
  suffices ∀ (Wcur : World) (hCur : CoreInv F Wcur) (hPref : LogPrefix W.logs Wcur.logs),
      (∀ eff, eff ∈ effects →
        match eff with
        | .stageWriteFact s _ _ => streamExists m s = true
        | .stageSubmitAsk c _ _ _ => (assocLookup m.chans c).isSome
        | .stageExtObs obsS _ _ _ _ => streamExists m obsS = true
        | .stageMintDelegate _ _ _ _ => True
        | .stageUpdatePolicy scp _ => (assocLookup m.scopes scp).isSome
        | .stageGrantAccess scp _ _ => (assocLookup m.scopes scp).isSome) →
      applyStagedEffectsGo m actor root prov effects Wcur.logs ids usedIds tgts = some (l', tgts') →
      CoreInv F { Wcur with logs := l' } by
    exact this W hInv (LogPrefix.refl _) hEffs hRun
  have hMeta := registered_meta_in_writeLogs F W.logs
  have hKeyInCur : ∀ (Wcur : World) (s : StreamId), LogPrefix W.logs Wcur.logs →
      s ∈ assocKeys W.logs.writeLogs → s ∈ assocKeys Wcur.logs.writeLogs := by
    intro Wcur s hPref hs
    rcases assocLookup_isSome_of_mem_keys hs with ⟨evs, hL⟩
    rcases hPref.writePrefix s evs hL with ⟨evs', hL', _⟩
    exact mem_assocKeys_of_mem (assocLookup_mem hL')
  clear hEffs hRun
  induction effects generalizing ids usedIds tgts with
  | nil => intro Wcur hCur _ _ h; simp [applyStagedEffectsGo] at h; rcases h with ⟨rfl, _⟩; exact hCur
  | cons eff rest ih =>
    intro Wcur hCur hPref hEffs h
    have hHere := hEffs eff List.mem_cons_self
    have hRest := fun e he => hEffs e (List.mem_cons_of_mem _ he)
    dsimp [applyStagedEffectsGo] at h
    cases eff with
    | stageWriteFact s k v =>
      dsimp at h hHere
      have hsK := hKeyInCur Wcur s hPref (hMeta.1 s (by rwa [← hM]))
      have hNext := coreInv_appendWrite_key hCur s prov (.appendFact k v) hsK trivial hNotGen Wcur.qNotify Wcur.qReact Wcur.obsBuf
      exact ih ids usedIds _ { Wcur with logs := (appendWriteEvent Wcur.logs s prov (.appendFact k v)).1 }
        hNext (LogPrefix.trans hPref (appendWriteEvent_logPrefix _ _ _ _)) hRest h
    | stageSubmitAsk c req vis payload =>
      dsimp at h hHere
      cases ids with
      | nil => cases h
      | cons idNat restIds =>
        dsimp at h
        split at h
        · cases h
        · cases hcm : assocLookup m.chans c with
          | none => rw [hcm] at hHere; cases hHere
          | some cm =>
            rcases (hMeta.2.2.2 c cm (by rwa [← hM])).2 with ⟨s0, sevs0, e0, hMem0, hE0, hCh0⟩
            have hL0 := mem_of_assocLookup_nodup hInv.writeKeysNodup hMem0
            rcases hPref.writePrefix s0 sevs0 hL0 with ⟨sevs', hL', ⟨suf, hEq⟩⟩
            have hBacked : ∃ s sevs e0, assocLookup Wcur.logs.writeLogs s = some sevs ∧ e0 ∈ sevs ∧
                match e0.payload with | .initBundle _ _ _ _ _ ch _ _ _ _ _ => ch = c | _ => False :=
              ⟨s0, sevs', e0, hL', by rw [hEq]; exact List.mem_append_left _ hE0, hCh0⟩
            let askRec : AskRecord :=
              { askId := ⟨idNat⟩, chan := c, requester := root, prov := prov
                vis := vis, req := req, payload := payload, parentRef := none, status := .openAsk }
            have hNext := coreInv_appendChan_seeded hCur c (.submitAsk askRec) hBacked Wcur.qNotify Wcur.qReact Wcur.obsBuf
            exact ih restIds (idNat :: usedIds) _ { Wcur with logs := (appendChanEvent Wcur.logs c (.submitAsk askRec)).1 }
              hNext (LogPrefix.trans hPref (appendChanEvent_logPrefix _ _ _)) hRest h
    | stageExtObs obsS π arg obs fk =>
      dsimp at h hHere
      have hsK := hKeyInCur Wcur obsS hPref (hMeta.1 obsS (by rwa [← hM]))
      have hNext := coreInv_appendWrite_key hCur obsS prov (.attestedExtObs π arg obs fk) hsK trivial hNotGen Wcur.qNotify Wcur.qReact Wcur.obsBuf
      exact ih ids usedIds _ { Wcur with logs := (appendWriteEvent Wcur.logs obsS prov (.attestedExtObs π arg obs fk)).1 }
        hNext (LogPrefix.trans hPref (appendWriteEvent_logPrefix _ _ _ _)) hRest h
    | stageMintDelegate grantee caps life tExp =>
      dsimp at h
      cases ids with
      | nil => cases h
      | cons idNat restIds =>
        dsimp at h
        split at h
        · cases h
        · cases actor with
          | hum pAct =>
            dsimp at h
            let delRec : Delegation :=
              { delId := ⟨idNat⟩, grantor := .hum pAct, grantee := grantee,
                parent := none, caps := caps, life := life, expiresAt := tExp }
            have hNext := coreInv_appendAuth_neutral hCur (.grantDelegation delRec) ⟨rfl, rfl, rfl⟩ Wcur.tau Wcur.qNotify Wcur.qReact Wcur.obsBuf
            exact ih restIds (idNat :: usedIds) tgts { Wcur with logs := appendAuthEvent Wcur.logs (.grantDelegation delRec) }
              hNext (LogPrefix.trans hPref (appendAuthEvent_logPrefix _ _)) hRest h
          | agt agAct dAct =>
            dsimp at h
            let delRec : Delegation :=
              { delId := ⟨idNat⟩, grantor := .agt agAct dAct, grantee := grantee,
                parent := some dAct, caps := caps, life := life, expiresAt := tExp }
            have hNext := coreInv_appendAuth_neutral hCur (.grantDelegation delRec) ⟨rfl, rfl, rfl⟩ Wcur.tau Wcur.qNotify Wcur.qReact Wcur.obsBuf
            exact ih restIds (idNat :: usedIds) tgts { Wcur with logs := appendAuthEvent Wcur.logs (.grantDelegation delRec) }
              hNext (LogPrefix.trans hPref (appendAuthEvent_logPrefix _ _)) hRest h
    | stageUpdatePolicy scp upd =>
      dsimp at h hHere
      cases hsc : assocLookup m.scopes scp with
      | none => rw [hsc] at hHere; cases hHere
      | some sc =>
        have hcs : scopeControlStream m scp = some sc.controlStream := by simp [scopeControlStream, hsc]
        rw [hcs] at h; dsimp at h
        have hsK := hKeyInCur Wcur sc.controlStream hPref (hMeta.2.1 scp sc (by rwa [← hM]))
        have hNext := coreInv_appendWrite_key hCur sc.controlStream prov (.updatePolicy upd) hsK trivial hNotGen Wcur.qNotify Wcur.qReact Wcur.obsBuf
        exact ih ids usedIds _ { Wcur with logs := (appendWriteEvent Wcur.logs sc.controlStream prov (.updatePolicy upd)).1 }
          hNext (LogPrefix.trans hPref (appendWriteEvent_logPrefix _ _ _ _)) hRest h
    | stageGrantAccess scp p grantCut =>
      dsimp at h hHere
      cases hsc : assocLookup m.scopes scp with
      | none => rw [hsc] at hHere; cases hHere
      | some sc =>
        have hcs : scopeControlStream m scp = some sc.controlStream := by simp [scopeControlStream, hsc]
        rw [hcs] at h; dsimp at h
        have hsK := hKeyInCur Wcur sc.controlStream hPref (hMeta.2.1 scp sc (by rwa [← hM]))
        let resolved := resolveGrantCut m Wcur.logs.writeLogs scp sc.controlStream grantCut
        have hNext := coreInv_appendWrite_key hCur sc.controlStream prov (.grantAccess p resolved) hsK trivial hNotGen Wcur.qNotify Wcur.qReact Wcur.obsBuf
        exact ih ids usedIds _ { Wcur with logs := (appendWriteEvent Wcur.logs sc.controlStream prov (.grantAccess p resolved)).1 }
          hNext (LogPrefix.trans hPref (appendWriteEvent_logPrefix _ _ _ _)) hRest h

theorem coreInv_step_auto {F : FloorConfig} {W W' : World} {aa : AutoAct}
    (hInv : CoreInv F W) (hStep : step W (.auto aa) W') : CoreInv F W' := by
  cases hInv.floorEq
  let F := W.F
  have hFeq : W.F = F := rfl
  have hMeta := registered_meta_in_writeLogs F W.logs
  unfold step execStep at hStep
  cases aa with
    | dropStaleReact idx =>
      dsimp [execAutoAct] at hStep
      repeat (first | (injection hStep with hEq; subst hEq; exact { hInv with floorEq := hFeq }) | (cases hStep) | split at hStep)
    | execReactAgent idx act allocs =>
      dsimp [execAutoAct] at hStep
      cases hq : W.qReact[idx]? with
      | none => rw [hq] at hStep; cases hStep
      | some env =>
        rw [hq] at hStep; dsimp at hStep
        split at hStep; · cases hStep
        · cases hAuth : reactEnvAuthorized (fold F W.logs) W.tau env with
          | none => rw [hAuth] at hStep; cases hStep
          | some r =>
            rw [hAuth] at hStep; dsimp at hStep; rcases r with ⟨root, effR, chain⟩
            cases hAct : execAgentAction W (fold F W.logs) env.agentId env.agentDelId root effR chain act with
            | none => rw [hAct] at hStep; cases hStep
            | some res =>
              rw [hAct] at hStep; dsimp at hStep; rcases res with ⟨l1, tgts, obs'⟩
              cases hR : buildReactEnvs (fold F (appendAuthEvent l1 (.recordDelUse chain))) tgts (env.fuel - 1) allocs with
              | none => rw [hR] at hStep; cases hStep
              | some newR =>
                rw [hR] at hStep; cases hStep
                suffices hL1 : CoreInv F { W with logs := l1 } by
                  exact coreInv_appendAuth_neutral hL1 (.recordDelUse chain) ⟨rfl, rfl, rfl⟩
                    W.tau (W.qNotify ++ buildNotifyEnvs (fold F (appendAuthEvent l1 (.recordDelUse chain))) tgts) (removeAt W.qReact idx ++ newR) obs'
                cases act with
                | idle => cases hAct; exact hInv
                | appendFact s k v =>
                  unfold execAgentAction at hAct; dsimp at hAct
                  split at hAct
                  · rename_i hCanW; cases hAct
                    unfold canWriteStream streamScope at hCanW
                    cases hst : assocLookup (fold F W.logs).streams s with
                    | none => rw [hst] at hCanW; cases hCanW
                    | some _ => exact coreInv_appendWrite_key hInv s _ _ (hMeta.1 s (by simp [streamExists, hst])) trivial (by simp) _ _ _
                  · cases hAct
                | grantDelegation _ _ _ _ _ =>
                  unfold execAgentAction at hAct; dsimp at hAct
                  repeat (first | (injection hAct with hEq; cases hEq; exact coreInv_appendAuth_neutral hInv (.grantDelegation _) ⟨rfl, rfl, rfl⟩ _ _ _ _) | (cases hAct) | split at hAct)
                | revokeDelegation _ =>
                  unfold execAgentAction at hAct; dsimp at hAct
                  split at hAct
                  · cases hAct; exact coreInv_appendAuth_neutral hInv (.revokeDelegation _ _) ⟨rfl, rfl, rfl⟩ _ _ _ _
                  · cases hAct
                | submitAsk c _ _ _ _ =>
                  unfold execAgentAction at hAct; dsimp at hAct
                  cases hc : assocLookup (fold F W.logs).chans c with
                  | none => rw [hc] at hAct; cases hAct
                  | some cm =>
                    rw [hc] at hAct; dsimp at hAct
                    repeat (first | (injection hAct with hEq; cases hEq; exact coreInv_appendChan hInv c cm _ hc _ _ _) | (cases hAct) | split at hAct)
                | forwardAsk cSrc srcAskId cDst _ _ _ =>
                  unfold execAgentAction at hAct; dsimp only at hAct
                  split at hAct; · cases hAct
                  · cases hcs : assocLookup (fold F W.logs).chans cSrc with
                    | none => rw [hcs] at hAct; cases hAct
                    | some srcCm =>
                      cases ha : assocLookup (fold F W.logs).asks (cSrc, srcAskId) with
                      | none => rw [hcs, ha] at hAct; cases hAct
                      | some orig =>
                        cases hc : assocLookup (fold F W.logs).chans cDst with
                        | none => rw [hcs, ha, hc] at hAct; cases hAct
                        | some cm =>
                          rw [hcs, ha, hc] at hAct; dsimp only at hAct
                          repeat (first | (injection hAct with hEq; cases hEq; exact coreInv_appendChan hInv cDst cm _ hc _ _ _) | (cases hAct) | split at hAct)
                | clarifyAsk c askId _ _ =>
                  unfold execAgentAction at hAct; dsimp at hAct
                  cases hc : assocLookup (fold F W.logs).chans c with
                  | none => rw [hc] at hAct; cases hAct
                  | some cm =>
                    cases ha : assocLookup (fold F W.logs).asks (c, askId) with
                    | none => rw [hc, ha] at hAct; cases hAct
                    | some ask =>
                      rw [hc, ha] at hAct; dsimp at hAct
                      repeat (first | (injection hAct with hEq; cases hEq; exact coreInv_appendChan hInv c cm _ hc _ _ _) | (cases hAct) | split at hAct)
                | replyAndTriage c askId boundary =>
                  unfold execAgentAction at hAct; dsimp at hAct
                  cases hc : assocLookup (fold F W.logs).chans c with
                  | none => rw [hc] at hAct; cases hAct
                  | some cm =>
                    cases ha : assocLookup (fold F W.logs).asks (c, askId) with
                    | none => rw [hc, ha] at hAct; cases hAct
                    | some ask =>
                      rw [hc, ha] at hAct; dsimp at hAct
                      split at hAct; · cases hAct
                      · split at hAct; · cases hAct
                        · split at hAct; · cases hAct
                          · cases hAct
                            have h1 := coreInv_appendChan hInv c cm
                              (.replyAsk { askId := askId, chan := c, boundary := boundary, prov := { root := .human root, chain := chain } })
                              hc W.qNotify W.qReact W.obsBuf
                            have h2 := coreInv_appendWrite_key h1 cm.targetStream
                              { root := .human root, chain := chain } (.recordTriage c askId boundary)
                              (hMeta.2.2.2 c cm hc).1 trivial (by simp) W.qNotify W.qReact W.obsBuf
                            cases boundary with
                            | answerableNow _ | internalWorkflow _ _ _ => exact h2
                            | floorEscalation _ => exact coreInv_appendEsc h2 _ W.qNotify W.qReact W.obsBuf
                | proposePromotion c _ _ =>
                  unfold execAgentAction at hAct; dsimp at hAct
                  cases hc : assocLookup (fold F W.logs).chans c with
                  | none => rw [hc] at hAct; cases hAct
                  | some cm =>
                    rw [hc] at hAct; dsimp at hAct
                    repeat (first | (injection hAct with hEq; cases hEq; exact coreInv_appendChan hInv c cm _ hc _ _ _) | (cases hAct) | split at hAct)
                | approvePromotion c propId _ =>
                  unfold execAgentAction at hAct; dsimp at hAct
                  cases hc : assocLookup (fold F W.logs).chans c with
                  | none => rw [hc] at hAct; cases hAct
                  | some cm =>
                    cases hp : assocLookup (fold F W.logs).proposals (c, propId) with
                    | none => rw [hc, hp] at hAct; cases hAct
                    | some prop =>
                      rw [hc, hp] at hAct; dsimp at hAct
                      repeat (first | (injection hAct with hEq; cases hEq; exact coreInv_appendChan hInv c cm _ hc _ _ _) | (cases hAct) | split at hAct)
                | commitPromotion c sT propId bundle =>
                  unfold execAgentAction at hAct; dsimp only at hAct
                  cases hc : assocLookup (fold F W.logs).chans c with
                  | none => rw [hc] at hAct; cases hAct
                  | some cm =>
                    cases hs : streamScope (fold F W.logs) sT with
                    | none => rw [hc, hs] at hAct; cases hAct
                    | some scpT =>
                      rw [hc, hs] at hAct; dsimp only at hAct
                      have hsEx : streamExists (fold F W.logs) sT = true := by
                        unfold streamScope at hs; unfold streamExists
                        cases hl : assocLookup (fold F W.logs).streams sT with | none => rw [hl] at hs; cases hs | some _ => rfl
                      have hStepC : ∀ (lMid : Logs) (hMid : CoreInv F { W with logs := lMid }) (hPref : LogPrefix W.logs lMid) (evC : ChanEvent),
                          CoreInv F { W with logs := (appendChanEvent lMid c evC).1 } := by
                        intro lMid hMid hPref evC
                        rcases (hMeta.2.2.2 c cm hc).2 with ⟨s0, sevs0, e0, hMem0, hE0, hCh0⟩
                        have hL0 := mem_of_assocLookup_nodup hInv.writeKeysNodup hMem0
                        rcases hPref.writePrefix s0 sevs0 hL0 with ⟨sevs', hL', ⟨suf, hEq⟩⟩
                        exact coreInv_appendChan_seeded hMid c evC
                          ⟨s0, sevs', e0, hL', by rw [hEq]; exact List.mem_append_left _ hE0, hCh0⟩ _ _ _
                      repeat (first
                        | (injection hAct with hEq; cases hEq;
                           exact hStepC _ (coreInv_bundle_reanchor hInv sT _ _ bundle (hMeta.1 sT hsEx) (by simp) [])
                             (bundle_fold_reanchor_logPrefix sT _ _ bundle W.logs []) _)
                        | (cases hAct)
                        | split at hAct)
                | updatePolicy scp upd =>
                  unfold execAgentAction at hAct; dsimp at hAct
                  cases hcs : scopeControlStream (fold F W.logs) scp with
                  | none => rw [hcs] at hAct; cases hAct
                  | some cs =>
                    rw [hcs] at hAct; dsimp at hAct; unfold scopeControlStream at hcs
                    cases hsc : assocLookup (fold F W.logs).scopes scp with
                    | none => rw [hsc] at hcs; cases hcs
                    | some sc =>
                      rw [hsc] at hcs; cases hcs; split at hAct
                      · cases hAct; exact coreInv_appendWrite_key hInv sc.controlStream _ _ (hMeta.2.1 scp sc hsc) trivial (by simp) _ _ _
                      · cases hAct
                | readFact _ _ | resolveSymbol _ _ | runQuery _ | inspectInventory _ =>
                  unfold execAgentAction at hAct; dsimp at hAct
                  repeat (first | (injection hAct with hEq; cases hEq; exact hInv) | (cases hAct) | split at hAct)
                | invokeTool revId hCap freshIds =>
                  unfold execAgentAction at hAct; dsimp at hAct; split at hAct; · cases hAct
                  · cases hr : assocLookup (fold F W.logs).revs revId with
                    | none => rw [hr] at hAct; cases hAct
                    | some revRec =>
                      rw [hr] at hAct; dsimp at hAct
                      cases hp : revRec.payload with
                      | code prog =>
                        rw [hp] at hAct; dsimp at hAct; rw [hFeq] at hAct
                        cases he : execProg F (fold F W.logs) W.tau (.agt env.agentId env.agentDelId) root hCap W.E prog with
                        | none => rw [he] at hAct; cases hAct
                        | some effects =>
                          rw [he] at hAct; dsimp at hAct
                          cases ha : applyStagedEffects (fold F W.logs) (.agt env.agentId env.agentDelId) root
                              { root := .human root, chain := chain } W.logs freshIds effects with
                          | none => rw [ha] at hAct; cases hAct
                          | some lt =>
                            rw [ha] at hAct; rcases lt with ⟨l0, tgts0⟩; cases hAct
                            exact coreInv_applyStagedEffectsGo hInv (fold F W.logs) rfl _ root _ (by simp)
                              effects freshIds [] [] l1 tgts (execProg_staged_valid _ _ _ _ _ _ _ _ _ he) ha
                      | query _ | authDesc _ | doc _ => rw [hp] at hAct; cases hAct

theorem coreInv_step_ext {F : FloorConfig} {W W' : World} {ea : ExtAct}
    (hInv : CoreInv F W) (hStep : step W (.ext ea) W') : CoreInv F W' := by
  cases hInv.floorEq
  let F := W.F
  have hFeq : W.F = F := rfl
  have hMeta := registered_meta_in_writeLogs F W.logs
  unfold step execStep at hStep
  cases ea with
    | enrollPrincipal caller pFresh bind recAnchor vouchOpt =>
      dsimp only [execExtAct] at hStep; rw [hFeq] at hStep
      split at hStep
      · cases hStep
      · split at hStep
        · cases hStep
        · rename_i hBindOk
          have hB : validCredBindForHuman F pFresh bind = true := by
            cases hb : validCredBindForHuman F pFresh bind with | true => rfl | false => rw [hb] at hBindOk; exact absurd rfl hBindOk
          split at hStep
          · cases hStep
          · rename_i hRecOk
            have hR : validHumRecForHuman F pFresh recAnchor = true := by
              cases hr : validHumRecForHuman F pFresh recAnchor with | true => rfl | false => rw [hr] at hRecOk; exact absurd rfl hRecOk
            cases hsc : assocLookup (fold F W.logs).scopes F.root.scp with
            | none => rw [hsc] at hStep; cases hStep
            | some rootSc =>
              rw [hsc] at hStep; dsimp only at hStep
              have hCredsNew : ∀ (prov : Provenance) p binds cb,
                  assocLookup (applyAuthEvent (fold F W.logs) (.enrollPrincipal pFresh bind recAnchor prov)).creds p = some binds → cb ∈ binds →
                  cb.verifier ∈ F.piVer ∧ cb.cfg.valid = true ∧ ∃ n, cb.key = AuthKey.privKey p n := by
                intro prov p binds cb hL hb; dsimp [applyAuthEvent] at hL
                by_cases heq : pFresh = p
                · subst heq; rw [assocLookup_set_same] at hL; cases hL; rw [mem_insertUnique_iff] at hb
                  cases hb with
                  | inl heqB => subst heqB; exact validCredBind_props hB
                  | inr hOld => cases hCur : assocLookup (fold F W.logs).creds pFresh with | none => rw [hCur] at hOld; cases hOld | some cs => rw [hCur] at hOld; exact hInv.credsOwned pFresh cs cb hCur hOld
                · rw [assocLookup_set_other _ _ _ _ heq] at hL; exact hInv.credsOwned p binds cb hL hb
              have hHumNew : ∀ (prov : Provenance) p anc,
                  assocLookup (applyAuthEvent (fold F W.logs) (.enrollPrincipal pFresh bind recAnchor prov)).humRecs p = some anc →
                  anc.verifier ∈ F.piVer ∧ anc.cfg.valid = true ∧ ∃ n, anc.key = AuthKey.humRecKey p n := by
                intro prov p anc hL; dsimp [applyAuthEvent] at hL
                by_cases heq : pFresh = p
                · subst heq; rw [assocLookup_set_same] at hL; cases hL; exact validHumRec_props hR
                · rw [assocLookup_set_other _ _ _ _ heq] at hL; exact hInv.humRecsOwned p anc hL
              have hIfEq : ∀ (b : Bool) (w : World), (if b = true then some w else none) = some W' → W' = w := by
                intro b w h; cases b <;> simp at h; exact h.symm
              have hW'Eq := hIfEq _ _ hStep; subst hW'Eq
              exact coreInv_appendAuth hInv (.enrollPrincipal pFresh bind recAnchor _) hInv.rootAnchorValid (hCredsNew _) (hHumNew _) W.tau W.qNotify W.qReact W.obsBuf
    | vouchPrincipal sid target =>
      rw [hFeq] at hStep; unfold execExtAct at hStep; dsimp only at hStep
      cases hs : activeHumanSession (fold F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        rw [hs] at hStep; dsimp only at hStep; split at hStep; · cases hStep
        · cases hStep; exact coreInv_appendAuth_neutral hInv _ ⟨rfl, rfl, rfl⟩ W.tau W.qNotify W.qReact W.obsBuf
    | approveEnroll sid target =>
      rw [hFeq] at hStep; unfold execExtAct at hStep; dsimp only at hStep
      cases ha : canAdminScopeBySession (fold F W.logs) W.tau sid F.root.scp with
      | none => rw [ha] at hStep; cases hStep
      | some prov =>
        rw [ha] at hStep; dsimp only at hStep
        cases hr : prov.root with
        | human p => rw [hr] at hStep; cases hStep; exact coreInv_appendAuth_neutral hInv _ ⟨rfl, rfl, rfl⟩ W.tau W.qNotify W.qReact W.obsBuf
        | scopeRecovery _ => rw [hr] at hStep; cases hStep; exact coreInv_appendAuth_neutral hInv _ ⟨rfl, rfl, rfl⟩ W.tau W.qNotify W.qReact W.obsBuf
        | _ => rw [hr] at hStep; cases hStep
    | login _ _ _ _ _ _ | clockTick =>
      dsimp only [execExtAct] at hStep; rw [hFeq] at hStep
      repeat (first | (injection hStep with hEq; subst hEq; refine coreInv_appendAuth_neutral hInv _ ?_ _ _ _ _; exact ⟨rfl, rfl, rfl⟩) | (cases hStep) | split at hStep)
    | grantDelegation sid delId grantee caps life expiresAt =>
      dsimp only [execExtAct] at hStep; rw [hFeq] at hStep
      cases hs : activeHumanSession (fold F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        rw [hs] at hStep; dsimp only at hStep; split at hStep; · cases hStep
        · split at hStep
          · cases hStep; exact coreInv_appendAuth_neutral hInv _ ⟨rfl, rfl, rfl⟩ W.tau W.qNotify W.qReact W.obsBuf
          · cases hStep
    | revokeDelegation sid targetDelId =>
      dsimp only [execExtAct] at hStep; rw [hFeq] at hStep
      cases hs : activeHumanSession (fold F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        rw [hs] at hStep; dsimp only at hStep; split at hStep
        · cases hStep; exact coreInv_appendAuth_neutral hInv _ ⟨rfl, rfl, rfl⟩ W.tau W.qNotify W.qReact W.obsBuf
        · cases hStep
    | recordFloorObstruction obsId c askId req reason =>
      dsimp only [execExtAct] at hStep; rw [hFeq] at hStep
      split at hStep; · cases hStep
      · split at hStep; · cases hStep
        · cases ha : assocLookup (fold F W.logs).asks (c, askId) with
          | none => rw [ha] at hStep; cases hStep
          | some ask =>
            rw [ha] at hStep; dsimp only at hStep; split at hStep; · cases hStep
            · cases hStep; exact coreInv_appendAuth_neutral hInv _ ⟨rfl, rfl, rfl⟩ W.tau W.qNotify W.qReact W.obsBuf
    | registerWatch sid wid target mode =>
      dsimp only [execExtAct] at hStep; rw [hFeq] at hStep
      cases hs : activeHumanSession (fold F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        rw [hs] at hStep; dsimp only at hStep
        split at hStep; · cases hStep
        · split at hStep; · cases hStep
          · cases hStep
            exact coreInv_appendAuth_neutral hInv _ ⟨rfl, rfl, rfl⟩ W.tau W.qNotify W.qReact W.obsBuf
    | bindCred sid newBind =>
      dsimp [execExtAct] at hStep; rw [hFeq] at hStep
      cases hs : activeHumanSession (fold F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        rw [hs] at hStep; dsimp at hStep; split at hStep
        · rename_i hB; cases hStep
          refine coreInv_appendAuth hInv _ ?_ ?_ ?_ W.tau W.qNotify W.qReact W.obsBuf
          · exact hInv.rootAnchorValid
          · intro p binds cb hL hb; dsimp [applyAuthEvent] at hL
            by_cases heq : pm.1 = p
            · subst heq; rw [assocLookup_set_same] at hL; cases hL; rw [mem_insertUnique_iff] at hb
              cases hb with
              | inl heqB => subst heqB; exact validCredBind_props hB
              | inr hOld => cases hCur : assocLookup (fold F W.logs).creds pm.1 with | none => rw [hCur] at hOld; cases hOld | some cs => rw [hCur] at hOld; exact hInv.credsOwned pm.1 cs cb hCur hOld
            · rw [assocLookup_set_other _ _ _ _ heq] at hL; exact hInv.credsOwned p binds cb hL hb
          · exact hInv.humRecsOwned
        · cases hStep
    | revokeCred sid oldBind =>
      dsimp [execExtAct] at hStep; rw [hFeq] at hStep
      cases hs : activeHumanSession (fold F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        rw [hs] at hStep; cases hStep
        refine coreInv_appendAuth hInv _ ?_ ?_ ?_ W.tau W.qNotify W.qReact W.obsBuf
        · exact hInv.rootAnchorValid
        · intro p binds cb hL hb; dsimp [applyAuthEvent] at hL
          by_cases heq : pm.1 = p
          · subst heq; rw [assocLookup_set_same] at hL; cases hL; unfold eraseAll at hb; rw [List.mem_filter] at hb
            cases hCur : assocLookup (fold F W.logs).creds pm.1 with | none => rw [hCur] at hb; cases hb.1 | some cs => rw [hCur] at hb; exact hInv.credsOwned pm.1 cs cb hCur hb.1
          · rw [assocLookup_set_other _ _ _ _ heq] at hL; exact hInv.credsOwned p binds cb hL hb
        · exact hInv.humRecsOwned
    | recoverScope caller scp proof repair =>
      dsimp [execExtAct] at hStep; rw [hFeq] at hStep
      cases ha : assocLookup (fold F W.logs).scopeRecs scp with
      | none => rw [ha] at hStep; cases hStep
      | some anc =>
        cases hcs : scopeControlStream (fold F W.logs) scp with
        | none => rw [ha, hcs] at hStep; cases hStep
        | some cs =>
          rw [ha, hcs] at hStep; dsimp at hStep; unfold scopeControlStream at hcs
          cases hsc : assocLookup (fold F W.logs).scopes scp with
          | none => rw [hsc] at hcs; cases hcs
          | some sc =>
            rw [hsc] at hcs; cases hcs
            split at hStep; · cases hStep
            · split at hStep; · cases hStep
              · have hRootK : F.root.str ∈ assocKeys W.logs.writeLogs := by
                  rcases hInv.rootSeeded with ⟨revs, hR, _⟩; exact mem_assocKeys_of_mem (assocLookup_mem hR)
                have hCsK : sc.controlStream ∈ assocKeys W.logs.writeLogs := hMeta.2.1 scp sc hsc
                let l1 := match repair.newCatalogEntry with
                  | some (lbl, desc) => if scp = F.root.scp then (appendWriteEvent W.logs F.root.str { root := .scopeRecovery scp, chain := [] } (.publishAuthCatalog lbl desc)).1 else W.logs
                  | none => W.logs
                have hW1 : CoreInv F { W with logs := l1 } := by
                  dsimp [l1]; cases repair.newCatalogEntry with
                  | none => exact hInv
                  | some ld => dsimp; split; exact coreInv_appendWrite_key hInv F.root.str _ _ hRootK trivial (by simp) _ _ _; exact hInv
                have hCsK1 : sc.controlStream ∈ assocKeys l1.writeLogs := by
                  dsimp [l1]; cases repair.newCatalogEntry with
                  | none => exact hCsK
                  | some ld => dsimp; split; exact (mem_assocKeys_assocSet_iff _ _ _ _).mpr (Or.inr hCsK); exact hCsK
                let l2 := match repair.newStewards with
                  | some st => (appendWriteEvent l1 sc.controlStream { root := .scopeRecovery scp, chain := [] } (.updatePolicy (.setStewards st))).1
                  | none => l1
                have hW2 : CoreInv F { W with logs := l2 } := by
                  dsimp [l2]; cases repair.newStewards with
                  | none => exact hW1
                  | some st => exact coreInv_appendWrite_key hW1 sc.controlStream _ _ hCsK1 trivial (by simp) _ _ _
                have hCsK2 : sc.controlStream ∈ assocKeys l2.writeLogs := by
                  dsimp [l2]; cases repair.newStewards with
                  | none => exact hCsK1
                  | some st => exact (mem_assocKeys_assocSet_iff _ _ _ _).mpr (Or.inr hCsK1)
                let l3 := match repair.newAdm with
                  | some adm => (appendWriteEvent l2 sc.controlStream { root := .scopeRecovery scp, chain := [] } (.updatePolicy (.setAdminLoginMethods adm))).1
                  | none => l2
                have hW3 : CoreInv F { W with logs := l3 } := by
                  dsimp [l3]; cases repair.newAdm with
                  | none => exact hW2
                  | some adm => exact coreInv_appendWrite_key hW2 sc.controlStream _ _ hCsK2 trivial (by simp) _ _ _
                have hCsK3 : sc.controlStream ∈ assocKeys l3.writeLogs := by
                  dsimp [l3]; cases repair.newAdm with
                  | none => exact hCsK2
                  | some adm => exact (mem_assocKeys_assocSet_iff _ _ _ _).mpr (Or.inr hCsK2)
                let l4 := match repair.newEnrollPolicy with
                  | some ep => if scp = F.root.scp then (appendWriteEvent l3 sc.controlStream { root := .scopeRecovery scp, chain := [] } (.updatePolicy (.setEnrollPolicy ep))).1 else l3
                  | none => l3
                have hW4 : CoreInv F { W with logs := l4 } := by
                  dsimp [l4]; cases repair.newEnrollPolicy with
                  | none => exact hW3
                  | some ep => dsimp; split; exact coreInv_appendWrite_key hW3 sc.controlStream _ _ hCsK3 trivial (by simp) _ _ _; exact hW3
                cases hSess : repair.openRecoverySess with
                | none => rw [hSess] at hStep; cases hStep; exact hW4
                | some st =>
                  rw [hSess] at hStep; dsimp at hStep; split at hStep; · cases hStep
                  · cases hStep
                    refine coreInv_appendAuth_neutral hW4 _ ?_ _ _ _ _
                    exact ⟨rfl, rfl, rfl⟩
    | rotateScopeRecovery caller scp proofOld newAnchorOpt proofNewOpt =>
      dsimp [execExtAct] at hStep; rw [hFeq] at hStep
      cases ha : assocLookup (fold F W.logs).scopeRecs scp with
      | none => rw [ha] at hStep; cases hStep
      | some curAnc =>
        rw [ha] at hStep; dsimp at hStep; split at hStep; · cases hStep
        · split at hStep; · cases hStep
          · cases newAnchorOpt with
            | none =>
              dsimp at hStep; split at hStep; · cases hStep
              · rename_i hNe; cases hStep
                refine coreInv_appendAuth hInv _ ?_ ?_ ?_ W.tau W.qNotify W.qReact W.obsBuf
                · dsimp [applyAuthEvent]; rw [assocLookup_erase_other _ _ _ hNe]; exact hInv.rootAnchorValid
                · exact hInv.credsOwned
                · exact hInv.humRecsOwned
            | some newAnc =>
              cases proofNewOpt with
              | none => dsimp at hStep; cases hStep
              | some proofNew =>
                dsimp at hStep; split at hStep; · cases hStep
                · rename_i hVal
                  have hV : validScopeRecForScope F scp newAnc = true := by
                    cases hv : validScopeRecForScope F scp newAnc with | true => rfl | false => rw [hv] at hVal; exact absurd rfl hVal
                  split at hStep; · cases hStep
                  · split at hStep; · cases hStep
                    · cases hStep
                      refine coreInv_appendAuth hInv _ ?_ ?_ ?_ W.tau W.qNotify W.qReact W.obsBuf
                      · dsimp [applyAuthEvent]
                        by_cases heq : scp = F.root.scp
                        · subst heq; rw [assocLookup_set_same]
                          rcases validScopeRec_props hV with ⟨hVer, hCfg, n, hKey⟩
                          exact ⟨newAnc, n, rfl, hVer, hCfg, hKey⟩
                        · rw [assocLookup_set_other _ _ _ _ heq]; exact hInv.rootAnchorValid
                      · exact hInv.credsOwned
                      · exact hInv.humRecsOwned
    | recoverPrincipal caller p proof newBind =>
      dsimp [execExtAct] at hStep; rw [hFeq] at hStep
      cases ha : assocLookup (fold F W.logs).humRecs p with
      | none => rw [ha] at hStep; cases hStep
      | some anc =>
        rw [ha] at hStep; dsimp at hStep; split at hStep; · cases hStep
        · split at hStep; · cases hStep
          · split at hStep; · cases hStep
            · rename_i hBNot
              have hB : validCredBindForHuman F p newBind = true := by
                cases hb : validCredBindForHuman F p newBind with | true => rfl | false => rw [hb] at hBNot; exact absurd rfl hBNot
              cases hStep
              refine coreInv_appendAuth hInv _ ?_ ?_ ?_ W.tau W.qNotify W.qReact W.obsBuf
              · exact hInv.rootAnchorValid
              · intro p0 binds cb hL hb; dsimp [applyAuthEvent] at hL
                by_cases heq : p = p0
                · subst heq; rw [assocLookup_set_same] at hL; cases hL; rw [mem_insertUnique_iff] at hb
                  cases hb with
                  | inl heqB => subst heqB; exact validCredBind_props hB
                  | inr hOld => cases hCur : assocLookup (fold F W.logs).creds p with | none => rw [hCur] at hOld; cases hOld | some cs => rw [hCur] at hOld; exact hInv.credsOwned p cs cb hCur hOld
                · rw [assocLookup_set_other _ _ _ _ heq] at hL; exact hInv.credsOwned p0 binds cb hL hb
              · exact hInv.humRecsOwned
    | createBundle sid ids vis initEdges promoGov quotaDef fuelBudget scopeRecOpt =>
      dsimp only [execExtAct] at hStep; rw [hFeq] at hStep
      cases hs : activeHumanSession (fold F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        rw [hs] at hStep; dsimp only at hStep
        have hFreshStr : streamExists (fold F W.logs) ids.str = false := by
          cases h1 : streamExists (fold F W.logs) ids.str with
          | false => rfl
          | true => rw [h1] at hStep; simp at hStep
        have hFreshScp : scopeExists (fold F W.logs) ids.scp = false := by
          cases h1 : scopeExists (fold F W.logs) ids.scp with
          | false => rfl
          | true => rw [h1] at hStep; simp at hStep
        have hFreshVw : viewExists (fold F W.logs) ids.vw = false := by
          cases h1 : viewExists (fold F W.logs) ids.vw with
          | false => rfl
          | true => rw [h1] at hStep; simp at hStep
        have hScpNeRoot : ids.scp ≠ F.root.scp := by
          intro heq; rw [heq] at hFreshScp; rcases (coreInv_rootMeta hInv).1 with ⟨sc, hSc, _⟩
          unfold scopeExists at hFreshScp; rw [hSc] at hFreshScp; cases hFreshScp
        have hStrNeRoot : ids.str ≠ F.root.str := by
          intro heq; rw [heq] at hFreshStr; rcases hInv.rootSeeded with ⟨revs, hR, _⟩
          have hReg := (writeKeySeeded_implies_registered F W.logs hInv.seeded).1 F.root.str revs hR
          rw [hFreshStr] at hReg; cases hReg
        have hVwNeRoot : ids.vw ≠ F.root.vw := by
          intro heq; rw [heq] at hFreshVw; have hReg := (coreInv_rootViewScope hInv).1
          rw [hFreshVw] at hReg; cases hReg
        have hNewNotInOld : ∀ s' evs' ev', (s', evs') ∈ W.logs.writeLogs → ev' ∈ evs' →
            s' ≠ ids.str ∧
            (match ev'.payload with
              | .initBundle scp' _ _ _ _ _ _ _ _ _ _ => scp' ≠ ids.scp
              | _ => True) := by
          intro s' evs' ev' hM hE
          constructor
          · intro hEqS; subst hEqS
            have hL := mem_of_assocLookup_nodup hInv.writeKeysNodup hM
            have hReg := (writeKeySeeded_implies_registered F W.logs hInv.seeded).1 ids.str evs' hL
            rw [hFreshStr] at hReg; cases hReg
          · rcases ev' with ⟨_, _, pay'⟩; cases pay' <;> try trivial
            rename_i scp' _ _ _ _ _ _ _ _ _ _
            intro hEqScp; subst hEqScp
            have hReg := (initBundle_registered_scope_view F W.logs s' evs' _ hM hE).1 ids.scp rfl
            rw [hFreshScp] at hReg; cases hReg
        let ev : WriteEvent :=
          { seq := 0, prov := { root := .human pm.1, chain := [] }
            payload := .initBundle ids.scp pm.1 vis ids.vw initEdges ids.ch [pm.1]
                         promoGov quotaDef (min fuelBudget F.B_max) none }
        let l1 : Logs := { W.logs with writeLogs := assocSet W.logs.writeLogs ids.str [ev], inLogs := assocSet W.logs.inLogs ids.ch [] }
        have hAuth1 := fold_auth_fields_indep_of_writeLogs_inLogs F l1 W.logs rfl
        have hW1 : CoreInv F { W with logs := l1 } := by
          refine
            { floorEq := hFeq
              writeKeysNodup := nodup_assocKeys_assocSet _ _ _ hInv.writeKeysNodup
              seeded := ?_
              rootAnchorValid := by rw [hAuth1.2.2.1]; exact hInv.rootAnchorValid
              rootSeeded := ?_
              rootViewSeeded := ?_
              noOtherRootInit := ?_
              rootViewOwned := ?_
              scopeInitUnique := ?_
              credsOwned := by rw [hAuth1.1]; exact hInv.credsOwned
              humRecsOwned := by rw [hAuth1.2.1]; exact hInv.humRecsOwned
              rootPostGenesisAccountable := ?_ }
          · constructor
            · intro s' evs hL; dsimp [l1] at hL
              by_cases heq : ids.str = s'
              · subst heq; rw [assocLookup_set_same] at hL; cases hL; exact ⟨ev, List.mem_cons_self, trivial⟩
              · rw [assocLookup_set_other _ _ _ _ heq] at hL; exact hInv.seeded.1 s' evs hL
            · intro c' evs hL; dsimp [l1] at hL
              by_cases heq : ids.ch = c'
              · subst heq; exact ⟨ids.str, [ev], ev, assocLookup_set_same _ _ _, List.mem_cons_self, rfl⟩
              · rw [assocLookup_set_other _ _ _ _ heq] at hL
                rcases hInv.seeded.2 c' evs hL with ⟨s0, sevs0, e0, hS0, hE0, hCh0⟩
                have hneS : ids.str ≠ s0 := by
                  intro hEqS; subst hEqS
                  have hReg := (writeKeySeeded_implies_registered F W.logs hInv.seeded).1 ids.str sevs0 hS0
                  rw [hFreshStr] at hReg; cases hReg
                exact ⟨s0, sevs0, e0, by rw [assocLookup_set_other _ _ _ _ hneS]; exact hS0, hE0, hCh0⟩
          · rcases hInv.rootSeeded with ⟨revs, hR, e0, hE0, hP0⟩
            exact ⟨revs, by dsimp [l1]; rw [assocLookup_set_other _ _ _ _ hStrNeRoot]; exact hR, e0, hE0, hP0⟩
          · rcases hInv.rootViewSeeded with ⟨revs, e0, hMemR, hE0, hP0⟩
            have hR := mem_of_assocLookup_nodup hInv.writeKeysNodup hMemR
            exact ⟨revs, e0, assocLookup_mem (by dsimp [l1]; rw [assocLookup_set_other _ _ _ _ hStrNeRoot]; exact hR), hE0, hP0⟩
          · intro s' evs' ev' hMem hEv'; dsimp [l1] at hMem
            cases mem_assocSet_or hMem with
            | inl hNew =>
              rcases hNew with ⟨rfl, rfl⟩; simp at hEv'; subst hEv'
              exact ⟨fun h => absurd h hScpNeRoot, fun h => absurd h hStrNeRoot⟩
            | inr hOld => exact hInv.noOtherRootInit s' evs' ev' hOld hEv'
          · intro s' evs' ev' hMem hEv'; dsimp [l1] at hMem
            cases mem_assocSet_or hMem with
            | inl hNew =>
              rcases hNew with ⟨rfl, rfl⟩; simp at hEv'; subst hEv'
              exact fun h => absurd h hVwNeRoot
            | inr hOld => exact hInv.rootViewOwned s' evs' ev' hOld hEv'
          · intro s₁ evs₁ ev₁ hMem₁ hEv₁; dsimp [l1] at hMem₁
            cases mem_assocSet_or hMem₁ with
            | inl hNew₁ =>
              rcases hNew₁ with ⟨rfl, rfl⟩; simp at hEv₁; subst hEv₁
              intro s₂ evs₂ ev₂ hMem₂ hEv₂; dsimp [l1] at hMem₂
              cases mem_assocSet_or hMem₂ with
              | inl hNew₂ =>
                rcases hNew₂ with ⟨rfl, rfl⟩; simp at hEv₂; subst hEv₂
                exact ⟨fun _ => rfl, fun _ => rfl⟩
              | inr hOld₂ =>
                have hNo := hNewNotInOld s₂ evs₂ ev₂ hOld₂ hEv₂
                rcases ev₂ with ⟨_, _, pay₂⟩; cases pay₂ <;> dsimp at hNo ⊢ <;> try trivial
                · exact ⟨fun h => absurd h hNo.2, fun h => absurd h hNo.1⟩
                · exact fun h => absurd h hNo.1
            | inr hOld₁ =>
              have hNo₁ := hNewNotInOld s₁ evs₁ ev₁ hOld₁ hEv₁
              cases hp₁ : ev₁.payload <;> try trivial
              intro s₂ evs₂ ev₂ hMem₂ hEv₂; dsimp [l1] at hMem₂
              cases mem_assocSet_or hMem₂ with
              | inl hNew₂ =>
                rcases hNew₂ with ⟨rfl, rfl⟩; simp at hEv₂; subst hEv₂
                rw [hp₁] at hNo₁
                exact ⟨fun h => absurd h.symm hNo₁.2, fun h => absurd h.symm hNo₁.1⟩
              | inr hOld₂ =>
                have hU := hInv.scopeInitUnique s₁ evs₁ ev₁ hOld₁ hEv₁
                rw [hp₁] at hU; exact hU s₂ evs₂ ev₂ hOld₂ hEv₂
          · intro evs ev0 hL hEv0 hSeq; dsimp [l1] at hL
            rw [assocLookup_set_other _ _ _ _ hStrNeRoot] at hL
            exact hInv.rootPostGenesisAccountable evs ev0 hL hEv0 hSeq
        cases scopeRecOpt with
        | none =>
          dsimp at hStep; split at hStep; · cases hStep
          · cases hStep; exact hW1
        | some anc =>
          dsimp at hStep; split at hStep; · cases hStep
          · cases hStep
            refine coreInv_appendAuth hW1 (.initScopeRecovery ids.scp anc) ?_ hW1.credsOwned hW1.humRecsOwned W.tau W.qNotify W.qReact W.obsBuf
            dsimp [applyAuthEvent]; rw [assocLookup_set_other _ _ _ _ hScpNeRoot]; exact hW1.rootAnchorValid
    | createExtraStream sid scp newStream =>
      dsimp [execExtAct] at hStep
      cases hs : activeHumanSession (fold F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        rw [hs] at hStep; dsimp at hStep; split at hStep; · cases hStep
        · rename_i hNotEx
          have hFreshStr : streamExists (fold F W.logs) newStream = false := by
            cases h1 : streamExists (fold F W.logs) newStream with | false => rfl | true => dsimp [F] at h1; simp [h1] at hNotEx
          have hStrNeRoot : newStream ≠ F.root.str := by
            intro heq; subst heq; rcases hInv.rootSeeded with ⟨revs, hR, _⟩
            have hReg := (writeKeySeeded_implies_registered F W.logs hInv.seeded).1 F.root.str revs hR
            rw [hFreshStr] at hReg; cases hReg
          have hNewNotInOld : ∀ s' evs', (s', evs') ∈ W.logs.writeLogs → s' ≠ newStream := by
            intro s' evs' hM hEqS; rw [hEqS] at hM
            have hL := mem_of_assocLookup_nodup hInv.writeKeysNodup hM
            have hReg := (writeKeySeeded_implies_registered F W.logs hInv.seeded).1 newStream evs' hL
            rw [hFreshStr] at hReg; cases hReg
          split at hStep; · cases hStep
          · cases hStep
            let ev : WriteEvent := { seq := 0, prov := { root := .human pm.1, chain := [] }, payload := .initExtraStream scp }
            let l1 : Logs := { W.logs with writeLogs := assocSet W.logs.writeLogs newStream [ev] }
            have hAuth1 := fold_auth_fields_indep_of_writeLogs_inLogs F l1 W.logs rfl
            refine
              { floorEq := hFeq
                writeKeysNodup := nodup_assocKeys_assocSet _ _ _ hInv.writeKeysNodup
                seeded := ?_
                rootAnchorValid := by rw [hAuth1.2.2.1]; exact hInv.rootAnchorValid
                rootSeeded := ?_
                rootViewSeeded := ?_
                noOtherRootInit := ?_
                rootViewOwned := ?_
                scopeInitUnique := ?_
                credsOwned := by rw [hAuth1.1]; exact hInv.credsOwned
                humRecsOwned := by rw [hAuth1.2.1]; exact hInv.humRecsOwned
                rootPostGenesisAccountable := ?_ }
            · constructor
              · intro s' evs hL; dsimp [l1] at hL
                by_cases heq : newStream = s'
                · subst heq; rw [assocLookup_set_same] at hL; cases hL; exact ⟨ev, List.mem_cons_self, trivial⟩
                · rw [assocLookup_set_other _ _ _ _ heq] at hL; exact hInv.seeded.1 s' evs hL
              · intro c' evs hL
                rcases hInv.seeded.2 c' evs hL with ⟨s0, sevs0, e0, hS0, hE0, hCh0⟩
                have hneS : newStream ≠ s0 := by
                  intro hEqS; subst hEqS
                  have hReg := (writeKeySeeded_implies_registered F W.logs hInv.seeded).1 newStream sevs0 hS0
                  rw [hFreshStr] at hReg; cases hReg
                exact ⟨s0, sevs0, e0, by dsimp [l1]; rw [assocLookup_set_other _ _ _ _ hneS]; exact hS0, hE0, hCh0⟩
            · rcases hInv.rootSeeded with ⟨revs, hR, e0, hE0, hP0⟩
              exact ⟨revs, by dsimp [l1]; rw [assocLookup_set_other _ _ _ _ hStrNeRoot]; exact hR, e0, hE0, hP0⟩
            · rcases hInv.rootViewSeeded with ⟨revs, e0, hMemR, hE0, hP0⟩
              have hR := mem_of_assocLookup_nodup hInv.writeKeysNodup hMemR
              exact ⟨revs, e0, assocLookup_mem (by dsimp [l1]; rw [assocLookup_set_other _ _ _ _ hStrNeRoot]; exact hR), hE0, hP0⟩
            · intro s' evs' ev' hMem hEv'; dsimp [l1] at hMem
              cases mem_assocSet_or hMem with
              | inl hNew => rcases hNew with ⟨rfl, rfl⟩; simp at hEv'; subst hEv'; intro h; exact absurd h hStrNeRoot
              | inr hOld => exact hInv.noOtherRootInit s' evs' ev' hOld hEv'
            · intro s' evs' ev' hMem hEv'; dsimp [l1] at hMem
              cases mem_assocSet_or hMem with
              | inl hNew => rcases hNew with ⟨rfl, rfl⟩; simp at hEv'; subst hEv'; trivial
              | inr hOld => exact hInv.rootViewOwned s' evs' ev' hOld hEv'
            · intro s₁ evs₁ ev₁ hMem₁ hEv₁; dsimp [l1] at hMem₁
              cases mem_assocSet_or hMem₁ with
              | inl hNew₁ => rcases hNew₁ with ⟨rfl, rfl⟩; simp at hEv₁; subst hEv₁; trivial
              | inr hOld₁ =>
                have hNe₁ := hNewNotInOld s₁ evs₁ hOld₁
                cases hp₁ : ev₁.payload <;> try trivial
                intro s₂ evs₂ ev₂ hMem₂ hEv₂; dsimp [l1] at hMem₂
                cases mem_assocSet_or hMem₂ with
                | inl hNew₂ =>
                  rcases hNew₂ with ⟨rfl, rfl⟩; simp at hEv₂; subst hEv₂
                  exact fun h => absurd h.symm hNe₁
                | inr hOld₂ =>
                  have hU := hInv.scopeInitUnique s₁ evs₁ ev₁ hOld₁ hEv₁
                  rw [hp₁] at hU; exact hU s₂ evs₂ ev₂ hOld₂ hEv₂
            · intro evs ev0 hL hEv0 hSeq; dsimp [l1] at hL
              rw [assocLookup_set_other _ _ _ _ hStrNeRoot] at hL
              exact hInv.rootPostGenesisAccountable evs ev0 hL hEv0 hSeq
    | createViewOnStream sid s newView _ =>
      dsimp only [execExtAct] at hStep; rw [hFeq] at hStep
      cases hs : activeHumanSession (fold F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        cases hss : streamScope (fold F W.logs) s with
        | none => rw [hs, hss] at hStep; cases hStep
        | some scp =>
          rw [hs, hss] at hStep; dsimp only at hStep
          have hsEx : streamExists (fold F W.logs) s = true := by
            unfold streamScope at hss; unfold streamExists
            cases hl : assocLookup (fold F W.logs).streams s with | none => rw [hl] at hss; cases hss | some _ => rfl
          cases hv : viewExists (fold F W.logs) newView with
          | true => rw [hv] at hStep; cases hStep
          | false =>
            rw [hv] at hStep; simp only [Bool.false_eq_true, ↓reduceIte] at hStep
            have hVwNeRoot : newView ≠ F.root.vw := by
              intro heq; rw [heq] at hv; have hReg := (coreInv_rootViewScope hInv).1
              rw [hv] at hReg; cases hReg
            split at hStep; · cases hStep
            · cases hStep
              exact coreInv_appendWrite_key hInv s _ _ (hMeta.1 s hsEx) (fun h => absurd h hVwNeRoot) (by simp) _ _ _
    | appendFact sid s _ _ _ | publishRev sid s _ _ _ _ _ =>
      dsimp [execExtAct] at hStep
      cases hs : activeHumanSession (fold F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        cases hss : streamScope (fold F W.logs) s with
        | none => rw [hs, hss] at hStep; cases hStep
        | some scp =>
          rw [hs, hss] at hStep; dsimp at hStep
          have hsEx : streamExists (fold F W.logs) s = true := by
            unfold streamScope at hss; unfold streamExists
            cases hl : assocLookup (fold F W.logs).streams s with | none => rw [hl] at hss; cases hss | some _ => rfl
          repeat (first | (injection hStep with hEq; subst hEq; exact coreInv_appendWrite_key hInv s _ _ (hMeta.1 s hsEx) trivial (by simp) _ _ _) | (cases hStep) | split at hStep)
    | publishAuthCatalog sid lbl desc =>
      dsimp [execExtAct] at hStep; rw [hFeq] at hStep
      cases hc : canAdminScopeBySession (fold F W.logs) W.tau sid F.root.scp with
      | none => rw [hc] at hStep; cases hStep
      | some prov =>
        rw [hc] at hStep; cases hStep
        have hNotGen : prov.root ≠ .genesis := by
          unfold canAdminScopeBySession at hc
          repeat (first | (injection hc with hEq; subst hEq; simp) | (cases hc) | split at hc)
        have hRootK : F.root.str ∈ assocKeys W.logs.writeLogs := by
          rcases hInv.rootSeeded with ⟨revs, hR, _⟩; exact mem_assocKeys_of_mem (assocLookup_mem hR)
        exact coreInv_appendWrite_key hInv F.root.str prov (.publishAuthCatalog lbl desc) hRootK trivial hNotGen _ _ _
    | publishChannel sid v _ _ | setLocalBind sid v _ _ | addDepEdge sid v _ _ | removeDepEdge sid v _ =>
      dsimp [execExtAct] at hStep
      cases hs : activeHumanSession (fold F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        cases hv : assocLookup (fold F W.logs).views v with
        | none => rw [hs, hv] at hStep; cases hStep
        | some vm =>
          rw [hs, hv] at hStep; dsimp at hStep
          repeat (first | (injection hStep with hEq; subst hEq; exact coreInv_appendWrite_key hInv vm.localStream _ _ (hMeta.2.2.1 v vm hv) trivial (by simp) _ _ _) | (cases hStep) | split at hStep)
    | updatePolicy sid scp upd =>
      dsimp [execExtAct] at hStep
      cases hc : canAdminScopeBySession (fold F W.logs) W.tau sid scp with
      | none => rw [hc] at hStep; cases hStep
      | some prov =>
        cases hcs : scopeControlStream (fold F W.logs) scp with
        | none => rw [hc, hcs] at hStep; cases hStep
        | some cs =>
          rw [hc, hcs] at hStep; cases hStep
          have hNotGen : prov.root ≠ .genesis := by
            unfold canAdminScopeBySession at hc
            repeat (first | (injection hc with hEq; subst hEq; simp) | (cases hc) | split at hc)
          unfold scopeControlStream at hcs
          cases hsc : assocLookup (fold F W.logs).scopes scp with
          | none => rw [hsc] at hcs; cases hcs
          | some sc =>
            rw [hsc] at hcs; cases hcs
            exact coreInv_appendWrite_key hInv sc.controlStream prov _ (hMeta.2.1 scp sc hsc) trivial hNotGen _ _ _
    | grantAccess sid scp _ _ | revokeAccess sid scp _ | addGroupMember sid scp _ _ | removeGroupMember sid scp _ =>
      dsimp [execExtAct] at hStep
      cases hs : activeHumanSession (fold F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        cases hcs : scopeControlStream (fold F W.logs) scp with
        | none => rw [hs, hcs] at hStep; cases hStep
        | some cs =>
          rw [hs, hcs] at hStep; dsimp at hStep; unfold scopeControlStream at hcs
          cases hsc : assocLookup (fold F W.logs).scopes scp with
          | none => rw [hsc] at hcs; cases hcs
          | some sc =>
            rw [hsc] at hcs; cases hcs
            split at hStep
            · cases hStep; exact coreInv_appendWrite_key hInv sc.controlStream _ _ (hMeta.2.1 scp sc hsc) trivial (by simp) _ _ _
            · cases hStep
    | submitAsk sid c _ _ _ _ _ | proposePromotion sid c _ _ =>
      dsimp [execExtAct] at hStep
      cases hs : activeHumanSession (fold F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        cases hc : assocLookup (fold F W.logs).chans c with
        | none => rw [hs, hc] at hStep; cases hStep
        | some cm =>
          rw [hs, hc] at hStep; dsimp at hStep
          repeat (first | (injection hStep with hEq; subst hEq; exact coreInv_appendChan hInv c cm _ hc _ _ _) | (cases hStep) | split at hStep)
    | forwardAsk sid cSrc srcAskId cDst _ _ _ _ =>
      dsimp only [execExtAct] at hStep
      split at hStep; · cases hStep
      · cases hs : activeHumanSession (fold F W.logs) W.tau sid with
        | none => rw [hs] at hStep; cases hStep
        | some pm =>
          rw [hs] at hStep; dsimp only at hStep
          cases hcs : assocLookup (fold F W.logs).chans cSrc with
          | none => rw [hcs] at hStep; cases hStep
          | some srcCm =>
            rw [hcs] at hStep; dsimp only at hStep
            cases ha : assocLookup (fold F W.logs).asks (cSrc, srcAskId) with
            | none => rw [ha] at hStep; cases hStep
            | some orig =>
              rw [ha] at hStep; dsimp only at hStep
              cases hc : assocLookup (fold F W.logs).chans cDst with
              | none => rw [hc] at hStep; cases hStep
              | some cm =>
                rw [hc] at hStep; dsimp only at hStep
                repeat (first | (injection hStep with hEq; subst hEq; exact coreInv_appendChan hInv cDst cm _ hc _ _ _) | (cases hStep) | split at hStep)
    | clarifyAsk sid c askId _ _ _ =>
      dsimp [execExtAct] at hStep
      cases hs : activeHumanSession (fold F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        cases hc : assocLookup (fold F W.logs).chans c with
        | none => rw [hs, hc] at hStep; cases hStep
        | some cm =>
          cases ha : assocLookup (fold F W.logs).asks (c, askId) with
          | none => rw [hs, hc, ha] at hStep; cases hStep
          | some ask =>
            rw [hs, hc, ha] at hStep; dsimp at hStep
            repeat (first | (injection hStep with hEq; subst hEq; exact coreInv_appendChan hInv c cm _ hc _ _ _) | (cases hStep) | split at hStep)
    | replyAndTriage sid c askId boundary =>
      dsimp [execExtAct] at hStep
      cases hs : activeHumanSession (fold F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        cases hc : assocLookup (fold F W.logs).chans c with
        | none => rw [hs, hc] at hStep; cases hStep
        | some cm =>
          cases ha : assocLookup (fold F W.logs).asks (c, askId) with
          | none => rw [hs, hc, ha] at hStep; cases hStep
          | some ask =>
            rw [hs, hc, ha] at hStep; dsimp at hStep
            split at hStep; · cases hStep
            · split at hStep; · cases hStep
              · split at hStep; · cases hStep
                · cases hStep
                  let rep : ReplyRecord := { askId := askId, chan := c, boundary := boundary, prov := { root := .human pm.1, chain := [] } }
                  have h1 := coreInv_appendChan hInv c cm (.replyAsk rep) hc W.qNotify W.qReact W.obsBuf
                  have h2 := coreInv_appendWrite_key h1 cm.targetStream { root := .human pm.1, chain := [] } (.recordTriage c askId boundary) (hMeta.2.2.2 c cm hc).1 trivial (by simp) W.qNotify W.qReact W.obsBuf
                  cases boundary with
                  | answerableNow _ | internalWorkflow _ _ _ => exact h2
                  | floorEscalation w => exact coreInv_appendEsc h2 { chan := c, askId := askId, req := ask.req, witness := w, prov := { root := .human pm.1, chain := [] } } W.qNotify W.qReact W.obsBuf
    | approvePromotion sid c propId _ | recordCheckPass sid c propId _ _ =>
      dsimp only [execExtAct] at hStep
      cases hs : activeHumanSession (fold F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        cases hc : assocLookup (fold F W.logs).chans c with
        | none => rw [hs, hc] at hStep; cases hStep
        | some cm =>
          cases hp : assocLookup (fold F W.logs).proposals (c, propId) with
          | none => rw [hs, hc, hp] at hStep; cases hStep
          | some prop =>
            rw [hs, hc, hp] at hStep; dsimp only at hStep
            repeat (first | (injection hStep with hEq; subst hEq; exact coreInv_appendChan hInv c cm _ hc _ _ _) | (cases hStep) | split at hStep)
    | commitPromotion sid c sT propId bundle allocs =>
      dsimp only [execExtAct] at hStep
      cases hs : activeHumanSession (fold F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        cases hc : assocLookup (fold F W.logs).chans c with
        | none => rw [hs, hc] at hStep; cases hStep
        | some cm =>
          cases hss : streamScope (fold F W.logs) sT with
          | none => rw [hs, hc, hss] at hStep; cases hStep
          | some scpT =>
            rw [hs, hc, hss] at hStep; dsimp only at hStep
            have hsEx : streamExists (fold F W.logs) sT = true := by
              unfold streamScope at hss; unfold streamExists
              cases hl : assocLookup (fold F W.logs).streams sT with | none => rw [hl] at hss; cases hss | some _ => rfl
            have hStepC : ∀ (lMid : Logs) (hMid : CoreInv F { W with logs := lMid }) (hPref : LogPrefix W.logs lMid)
                (evC : ChanEvent) (qN : List NotifyEnv) (qR : List ReactEnv),
                CoreInv F { W with logs := (appendChanEvent lMid c evC).1, qNotify := qN, qReact := qR } := by
              intro lMid hMid hPref evC qN qR
              rcases (hMeta.2.2.2 c cm hc).2 with ⟨s0, sevs0, e0, hMem0, hE0, hCh0⟩
              have hL0 := mem_of_assocLookup_nodup hInv.writeKeysNodup hMem0
              rcases hPref.writePrefix s0 sevs0 hL0 with ⟨sevs', hL', ⟨suf, hEq⟩⟩
              exact coreInv_appendChan_seeded hMid c evC
                ⟨s0, sevs', e0, hL', by rw [hEq]; exact List.mem_append_left _ hE0, hCh0⟩ qN qR W.obsBuf
            repeat (first
              | (injection hStep with hEq; subst hEq;
                 exact hStepC _ (coreInv_bundle_reanchor hInv sT _ _ bundle (hMeta.1 sT hsEx) (by simp) [])
                   (bundle_fold_reanchor_logPrefix sT _ _ bundle W.logs []) _ _ _)
              | (cases hStep)
              | split at hStep)
    | readFact _ _ _ | readAsk _ _ _ | readReplies _ _ _ | resolveSymbol _ _ _
    | runQuery _ _ | inspectInventory _ _ | mutateExtWorld _ =>
      dsimp only [execExtAct] at hStep
      repeat (first | (injection hStep with hEq; subst hEq; exact { hInv with floorEq := hFeq }) | (cases hStep) | split at hStep)
    | invokeTool sid revId hCap freshIds allocs =>
      dsimp only [execExtAct] at hStep; rw [hFeq] at hStep
      cases hs : activeHumanSession (fold F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        rw [hs] at hStep; dsimp only at hStep; split at hStep; · cases hStep
        · split at hStep; · cases hStep
          · cases hr : assocLookup (fold F W.logs).revs revId with
            | none => rw [hr] at hStep; cases hStep
            | some revRec =>
              rw [hr] at hStep; dsimp only at hStep
              cases hp : revRec.payload with
              | code prog =>
                rw [hp] at hStep; dsimp only at hStep
                cases he : execProg F (fold F W.logs) W.tau (.hum pm.1) pm.1 hCap W.E prog with
                | none => rw [he] at hStep; cases hStep
                | some effects =>
                  rw [he] at hStep; dsimp only at hStep
                  cases ha : applyStagedEffects (fold F W.logs) (.hum pm.1) pm.1
                      { root := .human pm.1, chain := [] } W.logs freshIds effects with
                  | none => rw [ha] at hStep; cases hStep
                  | some lt =>
                    rw [ha] at hStep; rcases lt with ⟨l1, tgts1⟩; dsimp only at hStep
                    cases hR : buildReactEnvs (fold F l1) tgts1 (maxTargetBudget (fold F l1) tgts1) allocs with
                    | none => rw [hR] at hStep; cases hStep
                    | some newR =>
                      rw [hR] at hStep; cases hStep
                      have hBase := coreInv_applyStagedEffectsGo hInv (fold F W.logs) rfl _ pm.1 _ (by simp)
                        effects freshIds [] [] l1 tgts1 (execProg_staged_valid _ _ _ _ _ _ _ _ _ he) ha
                      exact
                        { floorEq := hFeq
                          writeKeysNodup := hBase.writeKeysNodup
                          seeded := hBase.seeded
                          rootAnchorValid := hBase.rootAnchorValid
                          rootSeeded := hBase.rootSeeded
                          rootViewSeeded := hBase.rootViewSeeded
                          noOtherRootInit := hBase.noOtherRootInit
                          rootViewOwned := hBase.rootViewOwned
                          scopeInitUnique := hBase.scopeInitUnique
                          credsOwned := hBase.credsOwned
                          humRecsOwned := hBase.humRecsOwned
                          rootPostGenesisAccountable := hBase.rootPostGenesisAccountable }
              | query _ | authDesc _ | doc _ => rw [hp] at hStep; cases hStep
    | unsolicitedExtTrigger π arg obsS fk allocs =>
      dsimp [execExtAct] at hStep
      cases hss : streamScope (fold F W.logs) obsS with
      | none => rw [hss] at hStep; cases hStep
      | some scp =>
        rw [hss] at hStep; dsimp at hStep
        have hsEx : streamExists (fold F W.logs) obsS = true := by
          unfold streamScope at hss; unfold streamExists
          cases hl : assocLookup (fold F W.logs).streams obsS with | none => rw [hl] at hss; cases hss | some _ => rfl
        repeat (first | (injection hStep with hEq; subst hEq; exact coreInv_appendWrite_key hInv obsS _ _ (hMeta.1 obsS hsEx) trivial (by simp) _ _ _) | (cases hStep) | split at hStep)
    | forgeExtObs _ _ _ _ _ | agentFuelAttempt _ _ _ _ _ => cases hStep

theorem coreInv_step {F : FloorConfig} {W W' : World} {a : Act}
    (hInv : CoreInv F W) (hStep : step W a W') : CoreInv F W' := by
  cases a with
  | ext ea => exact coreInv_step_ext hInv hStep
  | auto aa => exact coreInv_step_auto hInv hStep
  | deliver da =>
    cases hInv.floorEq
    unfold step execStep at hStep
    cases da with
    | deliverWatchNotify idx =>
      dsimp only [execDeliverAct] at hStep
      cases hq : W.qNotify[idx]? with
      | none => rw [hq] at hStep; cases hStep
      | some env => rw [hq] at hStep; cases hStep; exact { hInv with floorEq := rfl }

theorem coreInv_reachable {F : FloorConfig} {E0 : ExtWorld} {q b : Nat} {W : World}
    (hwf : FloorWF F) (hReach : Reachable (genesis F E0 q b) W) : CoreInv F W := by
  induction hReach with
  | refl => exact coreInv_genesis F E0 q b hwf
  | tail _ hStep ih => exact coreInv_step ih hStep

/-! ============================================================================
    O1 · Safe_LogMonotonicity_And_ReplayDeterminism + Reach_ExternalIngestAndReplay
    ============================================================================ -/

theorem step_logPrefix_of_coreInv {F : FloorConfig} {W W' : World} {a : Act}
    (hInv : CoreInv F W) (hStep : step W a W') : LogPrefix W.logs W'.logs := by
  have hReg := writeKeySeeded_implies_registered F W.logs hInv.seeded
  have hFeq := hInv.floorEq
  unfold step execStep at hStep
  cases a with
  | deliver da =>
    cases da with
    | deliverWatchNotify idx =>
      dsimp [execDeliverAct] at hStep
      cases hq : W.qNotify[idx]? with | none => rw [hq] at hStep; cases hStep | some env => rw [hq] at hStep; cases hStep; exact LogPrefix.refl _
  | auto aa =>
    cases aa with
    | dropStaleReact idx =>
      dsimp [execAutoAct] at hStep
      repeat (first | (injection hStep with hEq; subst hEq; exact LogPrefix.refl _) | (cases hStep) | split at hStep)
    | execReactAgent idx act allocs =>
      dsimp [execAutoAct] at hStep
      cases hq : W.qReact[idx]? with
      | none => rw [hq] at hStep; cases hStep
      | some env =>
        rw [hq] at hStep; dsimp at hStep; split at hStep; · cases hStep
        · cases hAuth : reactEnvAuthorized (fold W.F W.logs) W.tau env with
          | none => rw [hAuth] at hStep; cases hStep
          | some r =>
            rw [hAuth] at hStep; dsimp at hStep; rcases r with ⟨root, effR, chain⟩
            cases hAct : execAgentAction W (fold W.F W.logs) env.agentId env.agentDelId root effR chain act with
            | none => rw [hAct] at hStep; cases hStep
            | some res =>
              rw [hAct] at hStep; dsimp at hStep; rcases res with ⟨l1, tgts, obs'⟩
              cases hR : buildReactEnvs (fold W.F (appendAuthEvent l1 (.recordDelUse chain))) tgts (env.fuel - 1) allocs with
              | none => rw [hR] at hStep; cases hStep
              | some newR =>
                rw [hR] at hStep; cases hStep
                exact LogPrefix.trans (execAgentAction_logPrefix W _ _ _ _ _ _ act l1 tgts obs' hAct)
                  (appendAuthEvent_logPrefix l1 _)
  | ext ea =>
    cases ea with
    | createBundle sid ids vis edges gov q b scopeRecOpt =>
      dsimp only [execExtAct] at hStep
      cases hs : activeHumanSession (fold W.F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        rw [hs] at hStep; dsimp only at hStep
        have hNotStr : streamExists (fold F W.logs) ids.str = false := by
          cases h1 : streamExists (fold F W.logs) ids.str with
          | false => rfl
          | true => rw [← hFeq] at h1; rw [h1] at hStep; simp at hStep
        have hNotCh : chanExists (fold F W.logs) ids.ch = false := by
          cases h4 : chanExists (fold F W.logs) ids.ch with
          | false => rfl
          | true => rw [← hFeq] at h4; rw [h4] at hStep; simp at hStep
        have hFreshS : assocLookup W.logs.writeLogs ids.str = none := by
          cases hL : assocLookup W.logs.writeLogs ids.str with
          | none => rfl
          | some evs => have := hReg.1 ids.str evs hL; rw [hNotStr] at this; cases this
        have hFreshC : assocLookup W.logs.inLogs ids.ch = none := by
          cases hL : assocLookup W.logs.inLogs ids.ch with
          | none => rfl
          | some evs => have := hReg.2 ids.ch evs hL; rw [hNotCh] at this; cases this
        have hBase : ∀ (ev : WriteEvent), LogPrefix W.logs { W.logs with writeLogs := assocSet W.logs.writeLogs ids.str [ev],
                                                                         inLogs := assocSet W.logs.inLogs ids.ch [] } := fun ev =>
          { writePrefix := fun s' evs h => by
              by_cases heq : ids.str = s'
              · subst heq; rw [hFreshS] at h; cases h
              · dsimp; rw [assocLookup_set_other _ _ _ _ heq]; exact ⟨evs, h, ListPrefix.refl _⟩
            authPrefix := ListPrefix.refl _
            inPrefix := fun c' evs h => by
              by_cases heq : ids.ch = c'
              · subst heq; rw [hFreshC] at h; cases h
              · dsimp; rw [assocLookup_set_other _ _ _ _ heq]; exact ⟨evs, h, ListPrefix.refl _⟩
            escPrefix := ListPrefix.refl _ }
        cases scopeRecOpt with
        | none =>
          dsimp at hStep; split at hStep; · cases hStep
          · cases hStep; exact hBase _
        | some anc =>
          dsimp at hStep; split at hStep; · cases hStep
          · cases hStep; exact LogPrefix.trans (hBase _) (appendAuthEvent_logPrefix _ _)
    | createExtraStream sid scp newStream =>
      dsimp [execExtAct] at hStep
      cases hs : activeHumanSession (fold W.F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        rw [hs] at hStep; dsimp at hStep; split at hStep; · cases hStep
        · rename_i hNotEx
          have hNotStr : streamExists (fold F W.logs) newStream = false := by
            rw [hFeq] at hNotEx; cases h1 : streamExists (fold F W.logs) newStream <;> simp [h1] at hNotEx; rfl
          have hFreshS : assocLookup W.logs.writeLogs newStream = none := by
            cases hL : assocLookup W.logs.writeLogs newStream with
            | none => rfl
            | some evs => have := hReg.1 newStream evs hL; rw [hNotStr] at this; cases this
          split at hStep; · cases hStep
          · cases hStep
            exact
              { writePrefix := fun s' evs h => by
                  by_cases heq : newStream = s'
                  · subst heq; rw [hFreshS] at h; cases h
                  · dsimp; rw [assocLookup_set_other _ _ _ _ heq]; exact ⟨evs, h, ListPrefix.refl _⟩
                authPrefix := ListPrefix.refl _
                inPrefix := fun _ evs h => ⟨evs, h, ListPrefix.refl _⟩
                escPrefix := ListPrefix.refl _ }
    | recoverScope caller scp proof repair =>
      dsimp [execExtAct] at hStep
      cases ha : assocLookup (fold W.F W.logs).scopeRecs scp with
      | none => rw [ha] at hStep; cases hStep
      | some anc =>
        cases hcs : scopeControlStream (fold W.F W.logs) scp with
        | none => rw [ha, hcs] at hStep; cases hStep
        | some cs =>
          rw [ha, hcs] at hStep; dsimp at hStep; split at hStep; · cases hStep
          · split at hStep; · cases hStep
            · have hp1 : LogPrefix W.logs (match repair.newCatalogEntry with
                | some (lbl, desc) => if scp = W.F.root.scp then (appendWriteEvent W.logs W.F.root.str { root := .scopeRecovery scp, chain := [] } (.publishAuthCatalog lbl desc)).1 else W.logs
                | none => W.logs) := by
                cases repair.newCatalogEntry with
                | none => exact LogPrefix.refl _
                | some _ => dsimp; split; exact appendWriteEvent_logPrefix _ _ _ _; exact LogPrefix.refl _
              have hp2 : ∀ l, LogPrefix l (match repair.newStewards with
                | some st => (appendWriteEvent l cs { root := .scopeRecovery scp, chain := [] } (.updatePolicy (.setStewards st))).1
                | none => l) := fun l => by
                cases repair.newStewards with | none => exact LogPrefix.refl _ | some _ => exact appendWriteEvent_logPrefix _ _ _ _
              have hp3 : ∀ l, LogPrefix l (match repair.newAdm with
                | some adm => (appendWriteEvent l cs { root := .scopeRecovery scp, chain := [] } (.updatePolicy (.setAdminLoginMethods adm))).1
                | none => l) := fun l => by
                cases repair.newAdm with | none => exact LogPrefix.refl _ | some _ => exact appendWriteEvent_logPrefix _ _ _ _
              have hp4 : ∀ l, LogPrefix l (match repair.newEnrollPolicy with
                | some ep => if scp = W.F.root.scp then (appendWriteEvent l cs { root := .scopeRecovery scp, chain := [] } (.updatePolicy (.setEnrollPolicy ep))).1 else l
                | none => l) := fun l => by
                cases repair.newEnrollPolicy with | none => exact LogPrefix.refl _ | some _ => dsimp; split; exact appendWriteEvent_logPrefix _ _ _ _; exact LogPrefix.refl _
              have hp14 := LogPrefix.trans (LogPrefix.trans (LogPrefix.trans hp1 (hp2 _)) (hp3 _)) (hp4 _)
              cases hSess : repair.openRecoverySess with
              | none => rw [hSess] at hStep; cases hStep; exact hp14
              | some st =>
                rw [hSess] at hStep; dsimp at hStep
                split at hStep
                · cases hStep
                · cases hStep; exact LogPrefix.trans hp14 (appendAuthEvent_logPrefix _ _)
    | replyAndTriage sid c askId boundary =>
      dsimp [execExtAct] at hStep
      cases hs : activeHumanSession (fold W.F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        cases hc : assocLookup (fold W.F W.logs).chans c with
        | none => rw [hs, hc] at hStep; cases hStep
        | some cm =>
          cases ha : assocLookup (fold W.F W.logs).asks (c, askId) with
          | none => rw [hs, hc, ha] at hStep; cases hStep
          | some ask =>
            rw [hs, hc, ha] at hStep; dsimp at hStep
            split at hStep; · cases hStep
            · split at hStep; · cases hStep
              · split at hStep; · cases hStep
                · cases hStep
                  let rep : ReplyRecord := { askId := askId, chan := c, boundary := boundary, prov := { root := .human pm.1, chain := [] } }
                  have h12 := LogPrefix.trans (appendChanEvent_logPrefix W.logs c (.replyAsk rep))
                    (appendWriteEvent_logPrefix (appendChanEvent W.logs c (.replyAsk rep)).1 cm.targetStream { root := .human pm.1, chain := [] } (.recordTriage c askId boundary))
                  cases boundary with
                  | answerableNow _ | internalWorkflow _ _ _ => exact h12
                  | floorEscalation _ => exact LogPrefix.trans h12 (appendEscEvent_logPrefix _ _)
    | invokeTool sid revId hCap freshIds allocs =>
      dsimp only [execExtAct] at hStep
      cases hs : activeHumanSession (fold W.F W.logs) W.tau sid with
      | none => rw [hs] at hStep; cases hStep
      | some pm =>
        rw [hs] at hStep; dsimp only at hStep; split at hStep; · cases hStep
        · split at hStep; · cases hStep
          · cases hr : assocLookup (fold W.F W.logs).revs revId with
            | none => rw [hr] at hStep; cases hStep
            | some revRec =>
              rw [hr] at hStep; dsimp only at hStep
              cases hp : revRec.payload with
              | code prog =>
                rw [hp] at hStep; dsimp only at hStep
                cases he : execProg W.F (fold W.F W.logs) W.tau (.hum pm.1) pm.1 hCap W.E prog with
                | none => rw [he] at hStep; cases hStep
                | some effects =>
                  rw [he] at hStep; dsimp only at hStep
                  cases ha : applyStagedEffects (fold W.F W.logs) (.hum pm.1) pm.1
                      { root := .human pm.1, chain := [] } W.logs freshIds effects with
                  | none => rw [ha] at hStep; cases hStep
                  | some lt =>
                    rw [ha] at hStep; rcases lt with ⟨l1, tgts1⟩; dsimp only at hStep
                    cases hR : buildReactEnvs (fold W.F l1) tgts1 (maxTargetBudget (fold W.F l1) tgts1) allocs with
                    | none => rw [hR] at hStep; cases hStep
                    | some newR =>
                      rw [hR] at hStep; cases hStep
                      exact applyStagedEffectsGo_logPrefix (fold W.F W.logs) (.hum pm.1) pm.1 _ effects W.logs freshIds [] [] l1 tgts1 ha
              | query _ | authDesc _ | doc _ => rw [hp] at hStep; cases hStep
    | commitPromotion _ _ _ _ _ _ =>
      dsimp only [execExtAct] at hStep
      repeat (first | (injection hStep with hEq; subst hEq; exact LogPrefix.trans (bundle_fold_reanchor_logPrefix _ _ _ _ _ _) (appendChanEvent_logPrefix _ _ _)) | (cases hStep) | split at hStep)
    | enrollPrincipal _ _ _ _ _ | vouchPrincipal _ _ | approveEnroll _ _ | login _ _ _ _ _ _
    | bindCred _ _ | revokeCred _ _ | rotateScopeRecovery _ _ _ _ _ | recoverPrincipal _ _ _ _
    | clockTick | grantDelegation _ _ _ _ _ _ | revokeDelegation _ _ | registerWatch _ _ _ _
    | recordFloorObstruction _ _ _ _ _ =>
      dsimp only [execExtAct] at hStep
      repeat (first | (injection hStep with hEq; subst hEq; exact appendAuthEvent_logPrefix _ _) | (cases hStep) | split at hStep)
    | createViewOnStream _ _ _ _ | appendFact _ _ _ _ _ | publishRev _ _ _ _ _ _ _
    | publishAuthCatalog _ _ _ | publishChannel _ _ _ _ | setLocalBind _ _ _ _
    | addDepEdge _ _ _ _ | removeDepEdge _ _ _ | updatePolicy _ _ _ | grantAccess _ _ _ _
    | revokeAccess _ _ _ | addGroupMember _ _ _ _ | removeGroupMember _ _ _
    | unsolicitedExtTrigger _ _ _ _ _ =>
      dsimp only [execExtAct] at hStep
      repeat (first | (injection hStep with hEq; subst hEq; exact appendWriteEvent_logPrefix _ _ _ _) | (cases hStep) | split at hStep)
    | submitAsk _ _ _ _ _ _ _ | forwardAsk _ _ _ _ _ _ _ _ | clarifyAsk _ _ _ _ _ _
    | proposePromotion _ _ _ _ | approvePromotion _ _ _ _ | recordCheckPass _ _ _ _ _ =>
      dsimp only [execExtAct] at hStep
      repeat (first | (injection hStep with hEq; subst hEq; exact appendChanEvent_logPrefix _ _ _) | (cases hStep) | split at hStep)
    | readFact _ _ _ | readAsk _ _ _ | readReplies _ _ _ | resolveSymbol _ _ _
    | runQuery _ _ | inspectInventory _ _ | mutateExtWorld _ =>
      dsimp [execExtAct] at hStep
      repeat (first | (injection hStep with hEq; subst hEq; exact LogPrefix.refl _) | (cases hStep) | split at hStep)
    | forgeExtObs _ _ _ _ _ | agentFuelAttempt _ _ _ _ _ => cases hStep

/- @tracks M14(O1) -> [C1, P4, P10, P37, P38, P39] -/
theorem Safe_LogMonotonicity_And_ReplayDeterminism
    (F : FloorConfig) (E0 : ExtWorld) (q b : Nat) (hwf : FloorWF F) :
    (∀ W W' a, Reachable (genesis F E0 q b) W → step W a W' → LogPrefix W.logs W'.logs) ∧
    (∀ W sid s π arg fake, execStep W (.ext (.forgeExtObs sid s π arg fake)) = none) ∧
    (∀ m τ actor root h E st s π arg fake,
      execOp F m τ actor root h E st (.forgeExtObs s π arg fake) = none) ∧
    (∀ W E', step W (.ext (.mutateExtWorld E')) { W with E := E' } ∧
      fold W.F W.logs = fold ({ W with E := E' }).F ({ W with E := E' }).logs) ∧
    (∀ W₁ W₂ : World, W₁.F = W₂.F → W₁.logs = W₂.logs →
      fold W₁.F W₁.logs = fold W₂.F W₂.logs) := by
  refine ⟨fun W W' a hR hS => step_logPrefix_of_coreInv (coreInv_reachable hwf hR) hS,
          fun _ _ _ _ _ _ => rfl, fun _ _ _ _ _ _ _ _ _ _ _ => rfl,
          fun _ _ => ⟨rfl, rfl⟩, fun _ _ hF hL => by rw [hF, hL]⟩

private def reachO1Acts1 : List Act :=
  let bU1 : BundleIds := { str := ⟨110⟩, scp := ⟨110⟩, vw := ⟨110⟩, ch := ⟨110⟩ }
  let progIngest : Prog := [.computePure (.constNat 1) [] ⟨0⟩, .callExternal primByteIngest ⟨0⟩ bU1.str ⟨1⟩ ⟨1⟩]
  [ loginAct hU1 1, loginAct hUj 2
  , .ext (.createBundle ⟨1⟩ bU1 (.priv hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨1⟩ bU1.str ⟨1101⟩ (.code progIngest) [] none []) ]

private def reachO1Acts2 : List Act :=
  let bU1 : BundleIds := { str := ⟨110⟩, scp := ⟨110⟩, vw := ⟨110⟩, ch := ⟨110⟩ }
  let hIngest : CapHandle := { defaultCapHandle [] [(bU1.str, ⟨1⟩)] with extIO := [(primByteIngest, bU1.str)] }
  [ .ext (.updatePolicy ⟨1⟩ bU1.scp (.setExtGrantPolicy [primByteIngest]))
  , .ext (.invokeTool ⟨1⟩ ⟨1101⟩ hIngest [] []) ]

private def reachO1Check : Bool :=
  match execTrace W0 reachO1Acts1 with
  | none => false
  | some Wpre =>
      (execStep Wpre (.ext (.invokeTool ⟨1⟩ ⟨1101⟩ (defaultCapHandle [] [(⟨110⟩, ⟨1⟩)]) [] []))).isNone &&
      match execTrace Wpre reachO1Acts2 with
      | none => false
      | some Wlive =>
          decide (latestVisibleFact (fold testFloor Wlive.logs) Wlive.tau (.hum hU1) ⟨110⟩ ⟨1⟩ = some (3, .bytes 16 1001))

/- @tracks M14(O1) -> [C1, P37, P38, P39] -/
theorem Reach_ExternalIngestAndReplay :
    ∃ Wpre Wlive Wmut : World,
      Reachable W0 Wpre ∧
      execStep Wpre (.ext (.invokeTool ⟨1⟩ ⟨1101⟩ (defaultCapHandle [] [(⟨110⟩, ⟨1⟩)]) [] [])) = none ∧
      execStep Wpre (.ext (.forgeExtObs ⟨2⟩ ⟨110⟩ primByteIngest (.nat 1) (.bytes 16 9999))) = none ∧
      Reachable Wpre Wlive ∧
      step Wlive (.ext (.mutateExtWorld extWorld2)) Wmut ∧
      fold testFloor Wmut.logs = fold Wlive.F Wlive.logs ∧
      latestVisibleFact (fold testFloor Wmut.logs) Wmut.tau (.hum hU1) ⟨110⟩ ⟨1⟩ = some (3, .bytes 16 1001) := by
  have hc : reachO1Check = true := rfl
  unfold reachO1Check at hc
  cases h1 : execTrace W0 reachO1Acts1 with
  | none => rw [h1] at hc; cases hc
  | some Wpre =>
    rw [h1] at hc; dsimp only at hc
    cases h2 : execTrace Wpre reachO1Acts2 with
    | none => rw [h2] at hc; simp at hc
    | some Wlive =>
      rw [h2] at hc; dsimp only at hc; simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
      have hPureDenied : execStep Wpre (.ext (.invokeTool ⟨1⟩ ⟨1101⟩ (defaultCapHandle [] [(⟨110⟩, ⟨1⟩)]) [] [])) = none := by
        cases hs : execStep Wpre (.ext (.invokeTool ⟨1⟩ ⟨1101⟩ (defaultCapHandle [] [(⟨110⟩, ⟨1⟩)]) [] [])) with
        | none => rfl
        | some _ => rw [hs] at hc; cases hc.1
      have hF : Wlive.F = testFloor :=
        reachable_preserves_F (Reachable.trans (execTrace_reachable reachO1Acts1 W0 Wpre h1) (execTrace_reachable reachO1Acts2 Wpre Wlive h2))
      exact ⟨Wpre, Wlive, { Wlive with E := extWorld2 }, execTrace_reachable reachO1Acts1 W0 Wpre h1,
             hPureDenied, rfl, execTrace_reachable reachO1Acts2 Wpre Wlive h2, rfl, by rw [hF], hc.2⟩

/-! ============================================================================
    O2 · Safe_PostGenesisBootstrapAuthority + Reach_PostGenesisBootstrap
    ============================================================================ -/

/- @tracks M14(O2) -> [P1, P2, P3, P5, P8, P16, P25] -/
theorem Safe_PostGenesisBootstrapAuthority
    (F : FloorConfig) (E0 : ExtWorld) (q b : Nat) (hwf : FloorWF F)
    (W : World) (hReach : Reachable (genesis F E0 q b) W) :
    let m := fold F W.logs
    W.F = F ∧
    (∀ evs ev, assocLookup W.logs.writeLogs F.root.str = some evs →
      ev ∈ evs → ev.seq ≥ 1 → ev.prov.root ≠ .genesis) ∧
    (∀ sid p meth, activeHumanSession m W.tau sid = some (p, meth) →
      isSteward m F.root.scp p = false →
      (∀ k v allocs, execStep W (.ext (.appendFact sid F.root.str k v allocs)) = none) ∧
      (∀ r pay deps sym allocs, execStep W (.ext (.publishRev sid F.root.str r pay deps sym allocs)) = none) ∧
      (∀ lbl desc, execStep W (.ext (.publishAuthCatalog sid lbl desc)) = none) ∧
      (∀ upd, execStep W (.ext (.updatePolicy sid F.root.scp upd)) = none) ∧
      (∀ tgt ks, execStep W (.ext (.grantAccess sid F.root.scp tgt ks)) = none) ∧
      (∀ tgt, execStep W (.ext (.revokeAccess sid F.root.scp tgt)) = none) ∧
      (∀ sym bind, execStep W (.ext (.setLocalBind sid F.root.vw sym bind)) = none) ∧
      (∀ ch cur, execStep W (.ext (.publishChannel sid F.root.vw ch cur)) = none) ∧
      (∀ tgt eb, execStep W (.ext (.addDepEdge sid F.root.vw tgt eb)) = none) ∧
      (∀ tgt, execStep W (.ext (.removeDepEdge sid F.root.vw tgt)) = none) ∧
      (∀ c propId bundle allocs, execStep W (.ext (.commitPromotion sid c F.root.str propId bundle allocs)) = none)) := by
  have hInv := coreInv_reachable hwf hReach
  have hFeq : W.F = F := hInv.floorEq
  have hRootStreamScp : streamScope (fold F W.logs) F.root.str = some F.root.scp := (coreInv_rootMeta hInv).2
  have hRootViewScp := (coreInv_rootViewScope hInv).2
  refine ⟨hFeq, hInv.rootPostGenesisAccountable, ?_⟩
  intro sid p meth hSess hNotStew
  have hNoAdmin : canAdminScopeBySession (fold F W.logs) W.tau sid F.root.scp = none := by
    unfold activeHumanSession at hSess
    cases hl : lookupActiveSession (fold F W.logs) W.tau sid with
    | none => rw [hl] at hSess; cases hSess
    | some sr =>
      rw [hl] at hSess; dsimp at hSess
      cases ho : sr.owner with
      | recAnchor _ => rw [ho] at hSess; cases hSess
      | human p' =>
        rw [ho] at hSess
        cases hr : sr.scopeRestriction with
        | some _ => rw [hr] at hSess; cases hSess
        | none =>
          rw [hr] at hSess; dsimp at hSess
          split at hSess
          · cases hSess; unfold canAdminScopeBySession; rw [hl]; dsimp; rw [ho, hr]; dsimp; simp [hNotStew]
          · cases hSess
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro k v allocs; unfold execStep; dsimp [execExtAct]; rw [hFeq, hSess, hRootStreamScp]; simp [hNotStew]
  · intro r pay deps sym allocs; unfold execStep; dsimp only [execExtAct]; rw [hFeq, hSess, hRootStreamScp]
    cases hsc : assocLookup (fold F W.logs).scopes F.root.scp <;> simp [hsc, hNotStew]
  · intro lbl desc; unfold execStep; dsimp [execExtAct]; rw [hFeq, hNoAdmin]
  · intro upd; unfold execStep; dsimp [execExtAct]; rw [hFeq, hNoAdmin]
  · intro tgt ks; unfold execStep; dsimp [execExtAct]; rw [hFeq, hSess]
    cases scopeControlStream (fold F W.logs) F.root.scp <;> simp [hNotStew]
  · intro tgt; unfold execStep; dsimp [execExtAct]; rw [hFeq, hSess]
    cases scopeControlStream (fold F W.logs) F.root.scp <;> simp [hNotStew]
  · intro sym bind; unfold execStep; dsimp only [execExtAct]; rw [hFeq, hSess]
    cases hv : assocLookup (fold F W.logs).views F.root.vw with
    | none => rfl
    | some vm =>
      dsimp only; rw [hRootViewScp vm hv]
      cases assocLookup (fold F W.logs).scopes F.root.scp <;> simp [hNotStew]
  · intro ch cur; unfold execStep; dsimp only [execExtAct]; rw [hFeq, hSess]
    cases hv : assocLookup (fold F W.logs).views F.root.vw with
    | none => rfl
    | some vm => simp [hRootViewScp vm hv, hNotStew]
  · intro tgt eb; unfold execStep; dsimp only [execExtAct]; rw [hFeq, hSess]
    cases hv : assocLookup (fold F W.logs).views F.root.vw with
    | none => rfl
    | some vm => simp [hRootViewScp vm hv, hNotStew]
  · intro tgt; unfold execStep; dsimp only [execExtAct]; rw [hFeq, hSess]
    cases hv : assocLookup (fold F W.logs).views F.root.vw with
    | none => rfl
    | some vm => simp [hRootViewScp vm hv, hNotStew]
  · intro c propId bundle allocs; unfold execStep; dsimp only [execExtAct]; rw [hFeq, hSess, hRootStreamScp]
    cases assocLookup (fold F W.logs).chans c <;> simp [hNotStew]

private def reachO2Acts : List Act :=
  let bU1 : BundleIds := { str := ⟨10⟩, scp := ⟨10⟩, vw := ⟨10⟩, ch := ⟨10⟩ }
  let bM2 : BundleIds := { str := ⟨11⟩, scp := ⟨11⟩, vw := ⟨11⟩, ch := ⟨11⟩ }
  let oidcDesc : AuthDesc := { verifier := primCryptoVer, cfg := { valid := true, configTag := 55 }, hash := ⟨55⟩ }
  let oidcBind : CredBind := mkCred hU1 1 55
  let docIdxQuery : QueryDef := { targetStreams := [bU1.str], proj := .countFacts }
  let toolProg : Prog := [.readFact bU1.str ⟨1⟩ ⟨0⟩, .computePure (.tagWith 9) [⟨0⟩] ⟨1⟩, .writeFact bU1.str ⟨2⟩ ⟨1⟩]
  [ loginAct hM1 1, loginAct hM2 2, loginAct hU1 3
  , .ext (.updatePolicy ⟨1⟩ rootBundle.scp (.setStewards [hM1, hM2]))
  , .ext (.publishAuthCatalog ⟨2⟩ ⟨55⟩ oidcDesc)
  , .ext (.updatePolicy ⟨2⟩ rootBundle.scp (.setQuotaDefault 24))
  , .ext (.createBundle ⟨2⟩ bM2 (.priv hM2) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨2⟩ bM2.str ⟨101⟩ (.query docIdxQuery) [] none [])
  , .ext (.publishRev ⟨2⟩ bM2.str ⟨102⟩ (.code toolProg) [] none [])
  , .ext (.proposePromotion ⟨2⟩ rootBundle.ch ⟨101⟩ [(⟨101⟩, ⟨101⟩), (⟨102⟩, ⟨102⟩)])
  , .ext (.approvePromotion ⟨2⟩ rootBundle.ch ⟨101⟩ [(⟨101⟩, ⟨101⟩), (⟨102⟩, ⟨102⟩)])
  , .ext (.commitPromotion ⟨2⟩ rootBundle.ch rootBundle.str ⟨101⟩ [(⟨101⟩, ⟨101⟩), (⟨102⟩, ⟨102⟩)] [])
  , .ext (.createBundle ⟨3⟩ bU1 (.priv hU1) [(rootBundle.vw, defaultEdgeBind)] defaultPromoGovPersonal 4 4 none)
  , .ext (.appendFact ⟨3⟩ bU1.str ⟨1⟩ (.str "raw-pdf-bytes") [])
  , .ext (.bindCred ⟨3⟩ oidcBind)
  , .ext (.login (.human hU1) hU1 oidcBind (mkProof (.privKey hU1 1)) ⟨4⟩ 50)
  , .ext (.inspectInventory ⟨4⟩ bU1.vw)
  , .ext (.invokeTool ⟨4⟩ ⟨102⟩ (defaultCapHandle [(bU1.str, ⟨1⟩)] [(bU1.str, ⟨2⟩)]) [] [])
  , .ext (.runQuery ⟨4⟩ docIdxQuery) ]

private def reachO2Check : Bool :=
  match execTrace W0 reachO2Acts with
  | none => false
  | some Wf =>
      let m := fold testFloor Wf.logs
      isSteward m rootBundle.scp hM2 &&
      decide (effectiveQuota m rootBundle.scp hU1 = 24) &&
      decide (latestVisibleFact m Wf.tau (.hum hU1) ⟨10⟩ ⟨2⟩ = some (2, .pair (.nat 9) (.str "raw-pdf-bytes"))) &&
      (execStep Wf (.ext (.updatePolicy ⟨4⟩ rootBundle.scp (.setStewards [hU1])))).isNone

/- @tracks M14(O2) -> [P1, P2, P3, P5, P8, P16, P25] -/
theorem Reach_PostGenesisBootstrap :
    ∃ W : World,
      Reachable W0 W ∧
      W.F = testFloor ∧
      isSteward (fold testFloor W.logs) rootBundle.scp hM2 = true ∧
      effectiveQuota (fold testFloor W.logs) rootBundle.scp hU1 = 24 ∧
      latestVisibleFact (fold testFloor W.logs) W.tau (.hum hU1) ⟨10⟩ ⟨2⟩ = some (2, .pair (.nat 9) (.str "raw-pdf-bytes")) ∧
      execStep W (.ext (.updatePolicy ⟨4⟩ rootBundle.scp (.setStewards [hU1]))) = none := by
  have hc : reachO2Check = true := rfl
  unfold reachO2Check at hc
  cases hRun : execTrace W0 reachO2Acts with
  | none => rw [hRun] at hc; cases hc
  | some W =>
    rw [hRun] at hc
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
    have hReach := execTrace_reachable reachO2Acts W0 W hRun
    refine ⟨W, hReach, reachable_preserves_F hReach, hc.1.1.1, hc.1.1.2, hc.1.2, ?_⟩
    cases hs : execStep W (.ext (.updatePolicy ⟨4⟩ rootBundle.scp (.setStewards [hU1]))) with
    | none => rfl
    | some _ => rw [hs] at hc; cases hc.2

/-! ============================================================================
    O3 · Safe_RecoveryAnchorImmutability_And_Isolation
         + Reach_UniversalNonLockout + Reach_LockoutThenRecover
    ============================================================================ -/

/-- Valid steward human session predicate for an arbitrary scope `scp` (`Reach_UniversalScopeNonLockout`). -/
def ValidScopeStewardAccess (F : FloorConfig) (scp : ScopeId) (W : World) : Prop :=
  ∃ sid p,
    activeHumanSession (fold F W.logs) W.tau sid = some (p, some ⟨0⟩) ∧
    canAdminScopeBySession (fold F W.logs) W.tau sid scp = some { root := .human p, chain := [] }

/-- Valid root steward human session predicate for `Reach_UniversalNonLockout`. -/
def ValidRootStewardAccess (F : FloorConfig) (W : World) : Prop :=
  ValidScopeStewardAccess F F.root.scp W

/- @tracks M14(O3) -> [P8, P18, P19] -/
theorem Safe_RecoveryAnchorImmutability_And_Isolation
    (F : FloorConfig) (E0 : ExtWorld) (q b : Nat) (hwf : FloorWF F)
    (W : World) (hReach : Reachable (genesis F E0 q b) W) :
    let m := fold F W.logs
    -- (a) Root recovery anchor remains valid & possessed across ALL reachable states
    (∃ anc n, assocLookup m.scopeRecs F.root.scp = some anc ∧
      anc.verifier ∈ F.piVer ∧ anc.cfg.valid = true ∧
      anc.key = AuthKey.scopeRecKey F.root.scp n) ∧
    -- (b) Unpossessed RecoverScope is unconditionally refused; root anchor cannot be erased
    (∀ caller scp proof repair, possesses caller proof = false →
      execStep W (.ext (.recoverScope caller scp proof repair)) = none) ∧
    (∀ caller proofOld,
      execStep W (.ext (.rotateScopeRecovery caller F.root.scp proofOld none none)) = none) ∧
    -- (c) RecoverScope NEVER touches ANY human's B_cred(u) & NEVER issues a human session
    (∀ caller scp proof repair W',
      step W (.ext (.recoverScope caller scp proof repair)) W' →
      (fold F W'.logs).creds = m.creds ∧
      (∀ sid sr, assocLookup (fold F W'.logs).sessions sid = some sr →
        assocLookup m.sessions sid = some sr ∨
        (sr.owner = .recAnchor scp ∧ sr.scopeRestriction = some scp))) ∧
    -- (d) Scope-restricted recovery sessions are refused on bindCred, revokeCred, readFact, appendFact, & foreign updatePolicy
    (∀ sid sr scpR,
      lookupActiveSession m W.tau sid = some sr →
      sr.scopeRestriction = some scpR →
      (∀ nb, execStep W (.ext (.bindCred sid nb)) = none) ∧
      (∀ ob, execStep W (.ext (.revokeCred sid ob)) = none) ∧
      (∀ s k, execStep W (.ext (.readFact sid s k)) = none) ∧
      (∀ s k v a, execStep W (.ext (.appendFact sid s k v a)) = none) ∧
      (∀ scp' upd, scp' ≠ scpR → execStep W (.ext (.updatePolicy sid scp' upd)) = none)) ∧
    -- (e) RecoverPrincipal modifies ONLY target human p's own creds (never u ≠ p or writeLogs)
    (∀ caller p proof newBind W',
      step W (.ext (.recoverPrincipal caller p proof newBind)) W' →
      W'.logs.writeLogs = W.logs.writeLogs ∧
      ∀ u, u ≠ p → assocLookup (fold F W'.logs).creds u = assocLookup m.creds u) ∧
    -- (f) `adminLoginMethods` lockout is non-bypassable via `updatePolicy`, `invokeTool`, or `grantDelegation` (Exploit 6)
    (∀ sid p meth scp,
      activeHumanSession m W.tau sid = some (p, meth) →
      passesAdminLogin m scp meth = false →
      (∀ upd, execStep W (.ext (.updatePolicy sid scp upd)) = none) ∧
      (∀ revId h freshIds allocs, scp ∈ h.managePolicy →
        execStep W (.ext (.invokeTool sid revId h freshIds allocs)) = none) ∧
      (∀ delId grantee caps life tExp cs c,
        (scp, cs) ∈ caps → c ∈ cs → isAdminCap c = true →
        execStep W (.ext (.grantDelegation sid delId grantee caps life tExp)) = none)) := by
  have hInv := coreInv_reachable hwf hReach
  cases hInv.floorEq
  let F := W.F
  have hFeq : W.F = F := rfl
  refine ⟨hInv.rootAnchorValid, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro caller scp proof repair hNotPos
    unfold execStep; dsimp [execExtAct]
    cases assocLookup (fold W.F W.logs).scopeRecs scp <;> cases scopeControlStream (fold W.F W.logs) scp <;> simp [hNotPos]
  · intro caller proofOld
    unfold execStep; dsimp [execExtAct]; rw [hFeq]
    cases assocLookup (fold F W.logs).scopeRecs F.root.scp <;> simp
  · intro caller scp proof repair W' hStep
    unfold step execStep at hStep; dsimp [execExtAct] at hStep; rw [hFeq] at hStep
    cases ha : assocLookup (fold F W.logs).scopeRecs scp with
    | none => rw [ha] at hStep; cases hStep
    | some anc =>
      cases hcs : scopeControlStream (fold F W.logs) scp with
      | none => rw [ha, hcs] at hStep; cases hStep
      | some cs =>
        rw [ha, hcs] at hStep; dsimp at hStep; split at hStep; · cases hStep
        · split at hStep; · cases hStep
          · let l1 := match repair.newCatalogEntry with
              | some (lbl, desc) => if scp = F.root.scp then (appendWriteEvent W.logs F.root.str { root := .scopeRecovery scp, chain := [] } (.publishAuthCatalog lbl desc)).1 else W.logs
              | none => W.logs
            let l2 := match repair.newStewards with
              | some st => (appendWriteEvent l1 cs { root := .scopeRecovery scp, chain := [] } (.updatePolicy (.setStewards st))).1
              | none => l1
            let l3 := match repair.newAdm with
              | some adm => (appendWriteEvent l2 cs { root := .scopeRecovery scp, chain := [] } (.updatePolicy (.setAdminLoginMethods adm))).1
              | none => l2
            let l4 := match repair.newEnrollPolicy with
              | some ep => if scp = F.root.scp then (appendWriteEvent l3 cs { root := .scopeRecovery scp, chain := [] } (.updatePolicy (.setEnrollPolicy ep))).1 else l3
              | none => l3
            have hAuthEq4 : l4.authLog = W.logs.authLog := by
              have h1 : l1.authLog = W.logs.authLog := by dsimp [l1]; cases repair.newCatalogEntry with | none => rfl | some _ => dsimp; split <;> rfl
              have h2 : l2.authLog = l1.authLog := by dsimp [l2]; cases repair.newStewards <;> rfl
              have h3 : l3.authLog = l2.authLog := by dsimp [l3]; cases repair.newAdm <;> rfl
              have h4 : l4.authLog = l3.authLog := by dsimp [l4]; cases repair.newEnrollPolicy with | none => rfl | some _ => dsimp; split <;> rfl
              exact h4.trans (h3.trans (h2.trans h1))
            have hSame4 := fold_auth_fields_indep_of_writeLogs_inLogs F l4 W.logs hAuthEq4
            cases hSess : repair.openRecoverySess with
            | none =>
              rw [hSess] at hStep; cases hStep
              exact ⟨hSame4.1, fun sid sr hL => Or.inl (by rwa [← hSame4.2.2.2.1])⟩
            | some st =>
              rw [hSess] at hStep; dsimp at hStep; split at hStep; · cases hStep
              · cases hStep
                have hApp := fold_auth_append F l4 (.openSession { sid := st.1, owner := .recAnchor scp, scopeRestriction := some scp, methodHash := none, expiresAt := W.tau + st.2 })
                refine ⟨hApp.1.trans hSame4.1, ?_⟩
                intro sid sr hL
                change assocLookup (fold F (appendAuthEvent l4 (.openSession { sid := st.1, owner := .recAnchor scp, scopeRestriction := some scp, methodHash := none, expiresAt := W.tau + st.2 }))).sessions sid = some sr at hL
                rw [hApp.2.2.2.1] at hL; dsimp [applyAuthEvent] at hL
                by_cases heq : st.1 = sid
                · subst heq; rw [assocLookup_set_same] at hL; cases hL; exact Or.inr ⟨rfl, rfl⟩
                · rw [assocLookup_set_other _ _ _ _ heq] at hL; exact Or.inl (by rwa [← hSame4.2.2.2.1])
  · intro sid sr scpR hLookup hRestr
    have hNoHum : activeHumanSession (fold F W.logs) W.tau sid = none := by
      unfold activeHumanSession; rw [hLookup]; cases sr.owner <;> simp [hRestr]
    refine ⟨?_, ?_, ?_, ?_, ?_⟩
    · intro nb; unfold execStep; rw [hFeq]; dsimp [execExtAct]; rw [hNoHum]
    · intro ob; unfold execStep; rw [hFeq]; dsimp [execExtAct]; rw [hNoHum]
    · intro s k; unfold execStep; rw [hFeq]; dsimp [execExtAct]; rw [hNoHum]
    · intro s k v a; unfold execStep; rw [hFeq]; dsimp [execExtAct]; rw [hNoHum]
    · intro scp' upd hne
      have hNoAdm : canAdminScopeBySession (fold F W.logs) W.tau sid scp' = none := by
        unfold canAdminScopeBySession; rw [hLookup]; dsimp
        cases sr.owner with
        | human _ => rw [hRestr]
        | recAnchor s0 => rw [hRestr]; simp [Ne.symm hne]
      unfold execStep; dsimp [execExtAct]; rw [hFeq, hNoAdm]
  · intro caller p proof newBind W' hStep
    unfold step execStep at hStep; rw [hFeq] at hStep; dsimp [execExtAct] at hStep
    cases ha : assocLookup (fold F W.logs).humRecs p with
    | none => rw [ha] at hStep; cases hStep
    | some anc =>
      rw [ha] at hStep; dsimp at hStep; split at hStep; · cases hStep
      · split at hStep; · cases hStep
        · split at hStep; · cases hStep
          · cases hStep
            refine ⟨rfl, ?_⟩
            intro u hne
            have hA := fold_auth_append F W.logs (.bindCred p newBind { root := .humRecovery p, chain := [] })
            rw [hA.1]; dsimp [applyAuthEvent]
            exact assocLookup_set_other _ _ _ _ (Ne.symm hne)
  · intro sid p meth scp hSess hNoPass
    dsimp only [F] at *
    refine ⟨?_, ?_, ?_⟩
    · intro upd
      have hNoAdm : canAdminScopeBySession (fold W.F W.logs) W.tau sid scp = none := by
        unfold activeHumanSession at hSess
        cases hl : lookupActiveSession (fold W.F W.logs) W.tau sid with
        | none => rw [hl] at hSess; cases hSess
        | some sr =>
          rw [hl] at hSess; dsimp at hSess
          cases ho : sr.owner with
          | recAnchor _ => rw [ho] at hSess; cases hSess
          | human p' =>
            rw [ho] at hSess
            cases hr : sr.scopeRestriction with
            | some _ => rw [hr] at hSess; cases hSess
            | none =>
              rw [hr] at hSess; dsimp at hSess
              split at hSess
              · cases hSess; unfold canAdminScopeBySession; rw [hl]; dsimp; rw [ho, hr]; dsimp; simp [hNoPass]
              · cases hSess
      unfold execStep; dsimp only [execExtAct]; rw [hNoAdm]
    · intro revId h freshIds allocs hInMan
      have hCapFalse : capHandlePassesAdminLogin (fold W.F W.logs) meth h = false := by
        unfold capHandlePassesAdminLogin
        have hManFalse : h.managePolicy.all (fun scp' => passesAdminLogin (fold W.F W.logs) scp' meth) = false := by
          rw [List.all_eq_false]; exact ⟨scp, hInMan, by simp [hNoPass]⟩
        simp [hManFalse]
      unfold execStep; dsimp only [execExtAct]; rw [hSess]; dsimp only
      split
      · rfl
      · simp [hCapFalse]
    · intro delId grantee caps life tExp cs c hMemCaps hMemC hAdmC
      have hOkFalse : caps.all (fun (scp', cs') => subsetB cs' (humanRights (fold W.F W.logs) p scp') &&
          sessionCanExerciseCaps (fold W.F W.logs) scp' meth cs') = false := by
        rw [List.all_eq_false]
        refine ⟨(scp, cs), hMemCaps, ?_⟩
        have hAnyAdm : cs.any isAdminCap = true := by
          rw [List.any_eq_true]; exact ⟨c, hMemC, hAdmC⟩
        simp [sessionCanExerciseCaps, hAnyAdm, hNoPass]
      unfold execStep; dsimp only [execExtAct]; rw [hSess]; dsimp only
      split
      · rfl
      · simp [hOkFalse]

/-- O3 (Universal Scope Non-Lockout): From **EVERY** reachable world `W` and **EVERY**
    registered scope `scp` possessing a valid Floor-verified recovery anchor `R_scope(scp)`
    (both `F.root.scp` AND any non-root scope with an installed `R_scope`), there exists a
    finite ≤ 4-step recovery trace restoring valid normal human steward access on `scp` (`H2`, `P19`). -/
/- @tracks M14(O3) -> [P8, P18, P19] -/
theorem Reach_UniversalScopeNonLockout
    (F : FloorConfig) (E0 : ExtWorld) (q b : Nat) (hwf : FloorWF F)
    (W : World) (hReach : Reachable (genesis F E0 q b) W)
    (scp : ScopeId) (sc : ScopeState) (hSc : assocLookup (fold F W.logs).scopes scp = some sc)
    (anc : RecoveryAnchor) (nAnc : Nat)
    (hAnc : assocLookup (fold F W.logs).scopeRecs scp = some anc)
    (hAncVer : anc.verifier ∈ F.piVer) (hAncValid : anc.cfg.valid = true)
    (hAncKey : anc.key = AuthKey.scopeRecKey scp nAnc) :
    ∃ W' : World, Reachable W W' ∧ ValidScopeStewardAccess F scp W' := by
  have hInv := coreInv_reachable hwf hReach
  cases hInv.floorEq
  let F := W.F
  rcases hInv.rootAnchorValid with ⟨ancRoot, nRoot, hAncRoot, hAncRootVer, hAncRootValid, hAncRootKey⟩
  rcases (coreInv_rootMeta hInv).1 with ⟨scRoot, hScRoot, hCsRoot⟩
  let m0 := fold F W.logs
  let proofRoot : AuthProof := { key := ancRoot.key, nonce := 0, validSig := true }
  have hPosRoot : possesses (.scopeCustodian F.root.scp) proofRoot = true := by
    simp [possesses, proofRoot, F, hAncRootKey]
  have hVerRoot : F.verify ancRoot.verifier ancRoot.cfg ancRoot.key proofRoot = true := by
    simp [FloorConfig.verify, proofRoot, F, (memB_iff _ _).mpr hAncRootVer, hAncRootValid]
  let proofScp : AuthProof := { key := anc.key, nonce := 0, validSig := true }
  have hPosScp : possesses (.scopeCustodian scp) proofScp = true := by
    simp [possesses, proofScp, hAncKey]
  have hVerScp : F.verify anc.verifier anc.cfg anc.key proofScp = true := by
    simp [FloorConfig.verify, proofScp, F, (memB_iff _ _).mpr hAncVer, hAncValid]
  -- Pick strictly fresh HumanId & SessId
  let pFresh : HumanId := ⟨1 + listMaxNat (m0.creds.map (fun kv => kv.1.id))⟩
  have hNotEnr0 : isEnrolled m0 pFresh = false := by
    unfold isEnrolled
    cases hl : assocLookup m0.creds pFresh with
    | none => rfl
    | some bs =>
      have hMem : pFresh.id ∈ m0.creds.map (fun kv => kv.1.id) :=
        List.mem_map.mpr ⟨(pFresh, bs), assocLookup_mem hl, rfl⟩
      have hLe := le_listMaxNat hMem
      dsimp [pFresh] at hLe; omega
  let sidFresh : SessId :=
    ⟨1 + max (listMaxNat (m0.sessions.map (fun kv => kv.1.id)))
             (listMaxNat (m0.revokedSessions.map SessId.id))⟩
  have hSidUnused0 : assocLookup m0.sessions sidFresh = none := by
    cases hl : assocLookup m0.sessions sidFresh with
    | none => rfl
    | some sr =>
      have hMem : sidFresh.id ∈ m0.sessions.map (fun kv => kv.1.id) :=
        List.mem_map.mpr ⟨(sidFresh, sr), assocLookup_mem hl, rfl⟩
      have hLe := le_listMaxNat hMem
      dsimp [sidFresh] at hLe; omega
  have hSidUnrev0 : memB sidFresh m0.revokedSessions = false := by
    cases hm : memB sidFresh m0.revokedSessions with
    | false => rfl
    | true =>
      have hMem : sidFresh.id ∈ m0.revokedSessions.map SessId.id :=
        List.mem_map.mpr ⟨sidFresh, (memB_iff _ _).mp hm, rfl⟩
      have hLe := le_listMaxNat hMem
      dsimp [sidFresh] at hLe; omega
  let bindFresh : CredBind :=
    { verifier := ancRoot.verifier, cfg := { valid := true, configTag := 0 },
      key := .privKey pFresh 0, methodHash := ⟨0⟩ }
  let recFresh : RecoveryAnchor :=
    { verifier := ancRoot.verifier, cfg := { valid := true, configTag := 0 },
      key := .humRecKey pFresh 0 }
  let proofFresh : AuthProof := { key := .privKey pFresh 0, nonce := 0, validSig := true }
  -- STEP 1: RecoverScope on root opening EnrollPolicy := openEnroll
  let repair1 : RepairSpec :=
    { newCatalogEntry := none, newStewards := none, newAdm := none,
      newEnrollPolicy := some { mode := .openEnroll, untrustedQuota := 1 },
      openRecoverySess := none }
  let l1 := (appendWriteEvent W.logs F.root.str { root := .scopeRecovery F.root.scp, chain := [] }
              (.updatePolicy (.setEnrollPolicy { mode := .openEnroll, untrustedQuota := 1 }))).1
  let W1 : World := { W with logs := l1 }
  have hStep1 : step W (.ext (.recoverScope (.scopeCustodian F.root.scp) F.root.scp proofRoot repair1)) W1 := by
    unfold step execStep; dsimp [execExtAct, F]
    have hCsL : scopeControlStream (fold W.F W.logs) W.F.root.scp = some W.F.root.str := by
      simp [scopeControlStream, hScRoot, hCsRoot]
    rw [hAncRoot, hCsL]
    dsimp [F] at hPosRoot hVerRoot
    simp [hPosRoot, hVerRoot, repair1, W1, l1, F]
  have hInv1 := coreInv_step hInv hStep1
  have hUpd1 := fold_appendWrite_scope_updatePolicy hInv F.root.scp scRoot hScRoot
    { root := .scopeRecovery F.root.scp, chain := [] }
    (.setEnrollPolicy { mode := .openEnroll, untrustedQuota := 1 })
  rw [hCsRoot] at hUpd1
  have hScRoot1 : assocLookup (fold F W1.logs).scopes F.root.scp =
      some (applyPolicyUpdate scRoot (.setEnrollPolicy { mode := .openEnroll, untrustedQuota := 1 })) := hUpd1.1
  have hSc1Ex : ∃ sc1, assocLookup (fold F W1.logs).scopes scp = some sc1 := by
    by_cases hEqScp : scp = F.root.scp
    · subst hEqScp; exact ⟨_, hScRoot1⟩
    · refine ⟨sc, ?_⟩; dsimp [W1, l1]; rw [hUpd1.2 scp hEqScp]; exact hSc
  rcases hSc1Ex with ⟨sc1, hSc1⟩
  have hAuth1 := fold_auth_fields_indep_of_writeLogs_inLogs F W1.logs W.logs rfl
  -- STEP 2: EnrollPrincipal pFresh
  let W2 : World := { W1 with logs := appendAuthEvent W1.logs (.enrollPrincipal pFresh bindFresh recFresh { root := .human pFresh, chain := [] }) }
  have hStep2 : step W1 (.ext (.enrollPrincipal (.human pFresh) pFresh bindFresh recFresh none)) W2 := by
    unfold step execStep; dsimp [execExtAct, F]
    have hNotEnr1 : isEnrolled (fold W.F W1.logs) pFresh = false := by
      unfold isEnrolled; dsimp [F] at hAuth1; rw [hAuth1.1]; exact hNotEnr0
    have hValidB : validCredBindForHuman W.F pFresh bindFresh = true := by
      simp [validCredBindForHuman, bindFresh, (memB_iff _ _).mpr hAncRootVer]
    have hValidR : validHumRecForHuman W.F pFresh recFresh = true := by
      simp [validHumRecForHuman, recFresh, (memB_iff _ _).mpr hAncRootVer]
    dsimp [F] at hScRoot1
    rw [hNotEnr1, hValidB, hValidR, hScRoot1]
    simp [applyPolicyUpdate, W2]
  have hInv2 := coreInv_step hInv1 hStep2
  have hWrite2 := fold_write_fields_indep_of_authLog F W2.logs W1.logs rfl
  have hSc2 : assocLookup (fold F W2.logs).scopes scp = some sc1 := by
    rw [hWrite2.1]; exact hSc1
  have hApp2 := fold_auth_append F W1.logs (.enrollPrincipal pFresh bindFresh recFresh { root := .human pFresh, chain := [] })
  -- STEP 3: RecoverScope on target `scp` setting stewards := [pFresh], adminLoginMethods := none
  let cs := sc1.controlStream
  let repair3 : RepairSpec :=
    { newCatalogEntry := none, newStewards := some [pFresh], newAdm := some none,
      newEnrollPolicy := none, openRecoverySess := none }
  let l3a := (appendWriteEvent W2.logs cs { root := .scopeRecovery scp, chain := [] }
               (.updatePolicy (.setStewards [pFresh]))).1
  let l3b := (appendWriteEvent l3a cs { root := .scopeRecovery scp, chain := [] }
               (.updatePolicy (.setAdminLoginMethods none))).1
  let W3 : World := { W2 with logs := l3b }
  have hStep3 : step W2 (.ext (.recoverScope (.scopeCustodian scp) scp proofScp repair3)) W3 := by
    unfold step execStep; dsimp [execExtAct, F, W2, W1]
    have hAnc2 : assocLookup (fold W.F W2.logs).scopeRecs scp = some anc := by
      dsimp [F] at hApp2 hAuth1; rw [hApp2.2.2.1]; dsimp [applyAuthEvent]; rw [hAuth1.2.2.1]; exact hAnc
    have hCs2 : scopeControlStream (fold W.F W2.logs) scp = some cs := by
      dsimp [F] at hSc2; simp [scopeControlStream, hSc2, cs]
    dsimp [W2, W1] at hAnc2 hCs2
    rw [hAnc2, hCs2]
    dsimp [F] at hPosScp hVerScp
    simp [hPosScp, hVerScp, repair3, W3, l3b, l3a, W2, W1]
  have hInv3a : CoreInv F { W2 with logs := l3a } := by
    have hCsK2 : cs ∈ assocKeys W2.logs.writeLogs :=
      (registered_meta_in_writeLogs F W2.logs).2.1 scp sc1 hSc2
    exact coreInv_appendWrite_key hInv2 cs _ _ hCsK2 trivial (by simp) _ _ _
  have hSc3a : assocLookup (fold F l3a).scopes scp = some (applyPolicyUpdate sc1 (.setStewards [pFresh])) :=
    (fold_appendWrite_scope_updatePolicy hInv2 scp sc1 hSc2
      { root := .scopeRecovery scp, chain := [] } (.setStewards [pFresh])).1
  have hSc3 : assocLookup (fold F W3.logs).scopes scp =
      some (applyPolicyUpdate (applyPolicyUpdate sc1 (.setStewards [pFresh])) (.setAdminLoginMethods none)) := by
    have h := (fold_appendWrite_scope_updatePolicy hInv3a scp (applyPolicyUpdate sc1 (.setStewards [pFresh])) hSc3a
      { root := .scopeRecovery scp, chain := [] } (.setAdminLoginMethods none)).1
    exact h
  have hAuth3 := fold_auth_fields_indep_of_writeLogs_inLogs F W3.logs W2.logs rfl
  -- STEP 4: Login as pFresh with fresh sidFresh & ttl = 1
  let sessFresh : SessionRecord :=
    { sid := sidFresh, owner := .human pFresh, scopeRestriction := none,
      methodHash := some ⟨0⟩, expiresAt := W3.tau + 1 }
  let W4 : World := { W3 with logs := appendAuthEvent W3.logs (.openSession sessFresh) }
  have hBindIn3 : memB bindFresh ((assocLookup (fold F W3.logs).creds pFresh).getD []) = true := by
    rw [hAuth3.1, hApp2.1]; dsimp [applyAuthEvent]; rw [assocLookup_set_same]; dsimp
    exact (memB_iff _ _).mpr ((mem_insertUnique_iff _ _ _).mpr (Or.inl rfl))
  have hStep4 : step W3 (.ext (.login (.human pFresh) pFresh bindFresh proofFresh sidFresh 1)) W4 := by
    unfold step execStep; dsimp [execExtAct, F, W3, W2, W1]
    have hSid3 : assocLookup (fold W.F W3.logs).sessions sidFresh = none := by
      dsimp [F] at hAuth3 hApp2 hAuth1
      rw [hAuth3.2.2.2.1, hApp2.2.2.2.1]; dsimp [applyAuthEvent]; rw [hAuth1.2.2.2.1]; exact hSidUnused0
    have hPosF : possesses (.human pFresh) proofFresh = true := by simp [possesses, proofFresh]
    have hVerF : W.F.verify bindFresh.verifier bindFresh.cfg bindFresh.key proofFresh = true := by
      simp [FloorConfig.verify, bindFresh, proofFresh, (memB_iff _ _).mpr hAncRootVer]
    dsimp [F, W3, W2, W1] at hBindIn3 hSid3
    rw [hSid3, hBindIn3, hPosF, hVerF]; simp [W4, W3, W2, W1, sessFresh, bindFresh]
  have hApp4 := fold_auth_append F W3.logs (.openSession sessFresh)
  have hWrite4 := fold_write_fields_indep_of_authLog F W4.logs W3.logs rfl
  refine ⟨W4, Reachable.tail (Reachable.tail (Reachable.tail (Reachable.single hStep1) hStep2) hStep3) hStep4,
          sidFresh, pFresh, ?_, ?_⟩
  · have hLookSess : lookupActiveSession (fold W.F W4.logs) W4.tau sidFresh = some sessFresh := by
      unfold lookupActiveSession
      dsimp [F] at hApp4
      rw [hApp4.2.2.2.1, hApp4.2.2.2.2]; dsimp [applyAuthEvent]
      rw [assocLookup_set_same]; dsimp
      have hUnrev3 : memB sidFresh (fold W.F W3.logs).revokedSessions = false := by
        dsimp [F] at hAuth3 hApp2 hAuth1
        rw [hAuth3.2.2.2.2, hApp2.2.2.2.2]; dsimp [applyAuthEvent]; rw [hAuth1.2.2.2.2]; exact hSidUnrev0
      simp [hUnrev3, sessFresh, W4]
    have hEnr4 : isEnrolled (fold W.F W4.logs) pFresh = true := by
      unfold isEnrolled; dsimp [F] at hApp4 hAuth3 hApp2
      rw [hApp4.1]; dsimp [applyAuthEvent]
      rw [hAuth3.1, hApp2.1]; dsimp [applyAuthEvent]; rw [assocLookup_set_same]; rfl
    unfold activeHumanSession; rw [hLookSess]; dsimp [sessFresh]; simp [hEnr4]
  · have hLookSess : lookupActiveSession (fold W.F W4.logs) W4.tau sidFresh = some sessFresh := by
      unfold lookupActiveSession
      dsimp [F] at hApp4
      rw [hApp4.2.2.2.1, hApp4.2.2.2.2]; dsimp [applyAuthEvent]
      rw [assocLookup_set_same]; dsimp
      have hUnrev3 : memB sidFresh (fold W.F W3.logs).revokedSessions = false := by
        dsimp [F] at hAuth3 hApp2 hAuth1
        rw [hAuth3.2.2.2.2, hApp2.2.2.2.2]; dsimp [applyAuthEvent]; rw [hAuth1.2.2.2.2]; exact hSidUnrev0
      simp [hUnrev3, sessFresh, W4]
    have hEnr4 : isEnrolled (fold W.F W4.logs) pFresh = true := by
      unfold isEnrolled; dsimp [F] at hApp4 hAuth3 hApp2
      rw [hApp4.1]; dsimp [applyAuthEvent]
      rw [hAuth3.1, hApp2.1]; dsimp [applyAuthEvent]; rw [assocLookup_set_same]; rfl
    have hSc4 : assocLookup (fold W.F W4.logs).scopes scp =
        some (applyPolicyUpdate (applyPolicyUpdate sc1 (.setStewards [pFresh])) (.setAdminLoginMethods none)) := by
      dsimp [F] at hWrite4 hSc3; rw [hWrite4.1]; exact hSc3
    unfold canAdminScopeBySession; rw [hLookSess]; dsimp [sessFresh]
    simp [hEnr4, isSteward, passesAdminLogin, hSc4, applyPolicyUpdate, memB]

/-- O3 (Universal Root Non-Lockout — Unconditional Corollary of `Reach_UniversalScopeNonLockout`):
    From **EVERY** reachable world `W`, root stewardship is always recoverable in ≤ 4 steps
    with zero extra assumptions (`H2`, `P19`). -/
/- @tracks M14(O3) -> [P8, P18, P19] -/
theorem Reach_UniversalNonLockout
    (F : FloorConfig) (E0 : ExtWorld) (q b : Nat) (hwf : FloorWF F)
    (W : World) (hReach : Reachable (genesis F E0 q b) W) :
    ∃ W' : World, Reachable W W' ∧ ValidRootStewardAccess F W' := by
  have hInv := coreInv_reachable hwf hReach
  rcases (coreInv_rootMeta hInv).1 with ⟨sc0, hSc0, _⟩
  rcases hInv.rootAnchorValid with ⟨anc, nAnc, hAnc, hVer, hVal, hKey⟩
  exact Reach_UniversalScopeNonLockout F E0 q b hwf W hReach F.root.scp sc0 hSc0 anc nAnc hAnc hVer hVal hKey

private def reachO3Acts1 : List Act :=
  let bU1 : BundleIds := { str := ⟨20⟩, scp := ⟨20⟩, vw := ⟨20⟩, ch := ⟨20⟩ }
  let bM1 : BundleIds := { str := ⟨21⟩, scp := ⟨21⟩, vw := ⟨21⟩, ch := ⟨21⟩ }
  let brokenDesc : AuthDesc := { verifier := primCryptoVer, cfg := { valid := false, configTag := 666 }, hash := ⟨666⟩ }
  let bypassTool : Prog := [.updatePolicy rootBundle.scp (.setAdminLoginMethods none)]
  [ loginAct hM1 1 10 0 1, loginAct hU1 2 10 0 1
  , .ext (.createBundle ⟨2⟩ bU1 (.priv hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.appendFact ⟨2⟩ bU1.str ⟨1⟩ (.str "u1-secret") [])
  , .ext (.createBundle ⟨1⟩ bM1 (.priv hM1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨1⟩ bM1.str ⟨201⟩ (.code bypassTool) [] none [])
  , .ext (.publishAuthCatalog ⟨1⟩ ⟨1⟩ brokenDesc)
  , .ext (.updatePolicy ⟨1⟩ rootBundle.scp (.setAdminLoginMethods (some [⟨666⟩])))
  , .ext .clockTick
  , loginAct hM1 3 10 0 50
  , loginAct hU1 4 10 0 50 ]

private def reachO3ActRec : Act :=
  let validDesc : AuthDesc := { verifier := primCryptoVer, cfg := { valid := true, configTag := 10 }, hash := ⟨10⟩ }
  let repair : RepairSpec :=
    { newCatalogEntry := some (⟨1⟩, validDesc), newStewards := some [hM1],
      newAdm := some none, newEnrollPolicy := some defaultEnrollPolicy,
      openRecoverySess := some (⟨99⟩, 50) }
  .ext (.recoverScope (.scopeCustodian rootBundle.scp) rootBundle.scp
          (mkProof (.scopeRecKey rootBundle.scp 0)) repair)

private def reachO3Check : Bool :=
  let hBypass : CapHandle := { defaultCapHandle [] [] with managePolicy := [rootBundle.scp] }
  match execTrace W0 reachO3Acts1 with
  | none => false
  | some Wl =>
      (execStep Wl (.ext (.updatePolicy ⟨3⟩ rootBundle.scp (.setStewards [hM1])))).isNone &&
      (execStep Wl (.ext (.invokeTool ⟨3⟩ ⟨201⟩ hBypass [] []))).isNone &&
      (execStep Wl (.ext (.grantDelegation ⟨3⟩ ⟨300⟩ ⟨300⟩ [(rootBundle.scp, [.managePolicy])] .standing none))).isNone &&
      (execStep Wl (.ext (.readFact ⟨4⟩ ⟨20⟩ ⟨1⟩))).isSome &&
      match execStep Wl reachO3ActRec with
      | none => false
      | some Wr =>
          (execStep Wr (.ext (.bindCred ⟨99⟩ (mkCred hU1 9 10)))).isNone &&
          (execStep Wr (.ext (.readFact ⟨99⟩ ⟨20⟩ ⟨1⟩))).isNone &&
          (execStep Wr (.ext (.updatePolicy ⟨3⟩ rootBundle.scp (.setQuotaDefault 20)))).isSome

/-- O3 (Concrete Non-Vacuity Witness): Concrete lockout trace where `:base` corruption +
    session expiry genuinely blocks normal steward repair AND `invokeTool` / `grantDelegation`
    admin bypass attempts (Exploit 6), anti-hijack blocks `R_base` from touching `u1`,
    `RecoverScope` restores `:base`, and `u1` remains completely unaffected (`H2`). -/
/- @tracks M14(O3) -> [P8, P18, P19] -/
theorem Reach_LockoutThenRecover :
    ∃ Wlock Wrec : World,
      Reachable W0 Wlock ∧
      -- Normal steward M1 genuinely locked out of :base across direct updatePolicy, invokeTool, and grantDelegation
      execStep Wlock (.ext (.updatePolicy ⟨3⟩ rootBundle.scp (.setStewards [hM1]))) = none ∧
      execStep Wlock (.ext (.invokeTool ⟨3⟩ ⟨201⟩ { defaultCapHandle [] [] with managePolicy := [rootBundle.scp] } [] [])) = none ∧
      execStep Wlock (.ext (.grantDelegation ⟨3⟩ ⟨300⟩ ⟨300⟩ [(rootBundle.scp, [.managePolicy])] .standing none)) = none ∧
      -- Peer u1 completely unaffected during :base lockout
      (execStep Wlock (.ext (.readFact ⟨4⟩ ⟨20⟩ ⟨1⟩))).isSome = true ∧
      -- RecoverScope restores :base while anti-hijack blocks recovery session from u1
      Reachable Wlock Wrec ∧
      execStep Wrec (.ext (.bindCred ⟨99⟩ (mkCred hU1 9 10))) = none ∧
      execStep Wrec (.ext (.readFact ⟨99⟩ ⟨20⟩ ⟨1⟩)) = none ∧
      (execStep Wrec (.ext (.updatePolicy ⟨3⟩ rootBundle.scp (.setQuotaDefault 20)))).isSome = true := by
  have hc : reachO3Check = true := rfl
  unfold reachO3Check at hc
  cases h1 : execTrace W0 reachO3Acts1 with
  | none => rw [h1] at hc; cases hc
  | some Wlock =>
    rw [h1] at hc; dsimp only at hc
    cases h2 : execStep Wlock reachO3ActRec with
    | none => rw [h2] at hc; simp at hc
    | some Wrec =>
      rw [h2] at hc; dsimp only at hc
      simp only [Bool.and_eq_true] at hc
      refine ⟨Wlock, Wrec, execTrace_reachable reachO3Acts1 W0 Wlock h1, ?_, ?_, ?_, hc.1.2, Reachable.single h2, ?_, ?_, hc.2.2⟩
      · cases hs : execStep Wlock (.ext (.updatePolicy ⟨3⟩ rootBundle.scp (.setStewards [hM1]))) with | none => rfl | some _ => rw [hs] at hc; cases hc.1.1.1.1
      · cases hs : execStep Wlock (.ext (.invokeTool ⟨3⟩ ⟨201⟩ { defaultCapHandle [] [] with managePolicy := [rootBundle.scp] } [] [])) with | none => rfl | some _ => rw [hs] at hc; cases hc.1.1.1.2
      · cases hs : execStep Wlock (.ext (.grantDelegation ⟨3⟩ ⟨300⟩ ⟨300⟩ [(rootBundle.scp, [.managePolicy])] .standing none)) with | none => rfl | some _ => rw [hs] at hc; cases hc.1.1.2
      · cases hs : execStep Wrec (.ext (.bindCred ⟨99⟩ (mkCred hU1 9 10))) with | none => rfl | some _ => rw [hs] at hc; cases hc.2.1.1
      · cases hs : execStep Wrec (.ext (.readFact ⟨99⟩ ⟨20⟩ ⟨1⟩)) with | none => rfl | some _ => rw [hs] at hc; cases hc.2.1.2

/-! ============================================================================
    O4 · Safe_AntiImpersonation_And_PrivateNonInterference
         + Reach_StewardAndPrivateUserCoexistence
    ============================================================================ -/

theorem list_any_congr {α : Type} (xs : List α) (f g : α → Bool)
    (h : ∀ x, x ∈ xs → f x = g x) : xs.any f = xs.any g := by
  induction xs with
  | nil => rfl
  | cons a rest ih => simp only [List.any_cons, h a List.mem_cons_self, ih (fun x hx => h x (List.mem_cons_of_mem _ hx))]

theorem list_all_congr {α : Type} (xs : List α) (f g : α → Bool)
    (h : ∀ x, x ∈ xs → f x = g x) : xs.all f = xs.all g := by
  induction xs with
  | nil => rfl
  | cons a rest ih => simp only [List.all_cons, h a List.mem_cons_self, ih (fun x hx => h x (List.mem_cons_of_mem _ hx))]

theorem list_map_congr {α β : Type} (xs : List α) (f g : α → β)
    (h : ∀ x, x ∈ xs → f x = g x) : xs.map f = xs.map g := by
  induction xs with
  | nil => rfl
  | cons a rest ih => simp only [List.map_cons, h a List.mem_cons_self, ih (fun x hx => h x (List.mem_cons_of_mem _ hx))]

theorem list_filterMap_congr {α β : Type} (xs : List α) (f g : α → Option β)
    (h : ∀ x, x ∈ xs → f x = g x) : xs.filterMap f = xs.filterMap g := by
  induction xs with
  | nil => rfl
  | cons a rest ih => simp only [List.filterMap_cons, h a List.mem_cons_self, ih (fun x hx => h x (List.mem_cons_of_mem _ hx))]

theorem list_foldl_congr {α β : Type} (xs : List α) (f g : β → α → β) (init : β)
    (h : ∀ acc x, x ∈ xs → f acc x = g acc x) : xs.foldl f init = xs.foldl g init := by
  induction xs generalizing init with
  | nil => rfl
  | cons a rest ih =>
    simp only [List.foldl_cons, h init a List.mem_cons_self]
    exact ih (g init a) (fun acc x hx => h acc x (List.mem_cons_of_mem _ hx))

theorem mem_unionUnique_iff {α : Type} [DecidableEq α] (x : α) (xs ys : List α) :
    x ∈ unionUnique xs ys ↔ x ∈ xs ∨ x ∈ ys := by
  induction xs with
  | nil => simp [unionUnique]
  | cons a rest ih =>
    simp only [unionUnique, List.foldr_cons, mem_insertUnique_iff, List.mem_cons]
    constructor
    · intro h
      cases h with
      | inl hEq => exact Or.inl (Or.inl hEq)
      | inr hIn =>
        rcases ih.mp hIn with hr | hy
        · exact Or.inl (Or.inr hr)
        · exact Or.inr hy
    · intro h
      cases h with
      | inl hxs =>
        cases hxs with
        | inl hEq => exact Or.inl hEq
        | inr hr => exact Or.inr (ih.mpr (Or.inl hr))
      | inr hy => exact Or.inr (ih.mpr (Or.inr hy))

theorem canReadFactHuman_false_of_canReadScopeHuman_false
    (m : MatState) (p : HumanId) (s : StreamId) (scp : ScopeId) (seq : Nat)
    (hStr : streamScope m s = some scp)
    (hNoScp : canReadScopeHuman m p scp = false) :
    canReadFactHuman m p s seq = false := by
  unfold streamScope at hStr
  cases hsm : assocLookup m.streams s with
  | none => rw [hsm] at hStr; cases hStr
  | some sm =>
    rw [hsm] at hStr; dsimp at hStr; cases hStr
    unfold canReadScopeHuman at hNoScp
    unfold canReadFactHuman; rw [hsm]; dsimp
    cases hsc : assocLookup m.scopes sm.scopeId with
    | none => rfl
    | some sc =>
      rw [hsc] at hNoScp; dsimp at hNoScp ⊢
      simp only [Bool.or_eq_false_iff] at hNoScp
      rcases hNoScp with ⟨⟨hNoStew, hNoVis⟩, hNoGrant⟩
      rw [hNoStew]; dsimp
      cases hg : assocLookup sc.readGrants p with
      | some _ => rw [hg] at hNoGrant; cases hNoGrant
      | none =>
        dsimp; rw [Bool.or_false]
        cases hv : sc.vis with
        | pub => rw [hv] at hNoVis; cases hNoVis
        | priv q => rw [hv] at hNoVis; exact hNoVis
        | bilateral p1 p2 => rw [hv] at hNoVis; exact hNoVis
        | group g =>
          rw [hv] at hNoVis; dsimp [canReadVis] at hNoVis ⊢
          cases hsg : assocLookup m.scopes g with
          | none => rfl
          | some sg =>
            rw [hsg] at hNoVis; dsimp at hNoVis ⊢
            simp only [Bool.or_eq_false_iff] at hNoVis
            rw [hNoVis.1]; dsimp
            cases hgm : assocLookup sg.groupMembers p with
            | none => rfl
            | some _ => rw [hgm] at hNoVis; cases hNoVis.2

theorem canReadFact_false_of_canReadScopeActor_false
    (m : MatState) (τ : Tick) (actor : Actor) (s : StreamId) (scp : ScopeId) (seq : Nat)
    (hStr : streamScope m s = some scp)
    (hNoScp : canReadScopeActor m τ actor scp = false) :
    canReadFact m τ actor s seq = false := by
  cases actor with
  | hum p =>
    exact canReadFactHuman_false_of_canReadScopeHuman_false m p s scp seq hStr hNoScp
  | agt ag delId =>
    dsimp [canReadScopeActor] at hNoScp
    dsimp [canReadFact]; rw [hStr]
    cases hvc : validChain m τ ag delId with
    | none => rfl
    | some res =>
      rw [hvc] at hNoScp; dsimp at hNoScp ⊢
      rcases res with ⟨root, effR, chain⟩
      simp only [Bool.and_eq_false_iff] at hNoScp ⊢
      cases hNoScp with
      | inl hNoCap => exact Or.inl hNoCap
      | inr hNoRoot =>
        exact Or.inr (canReadFactHuman_false_of_canReadScopeHuman_false m root s scp seq hStr hNoRoot)

/-- Observational indistinguishability `m₁ ≈_{scp_i} m₂` across two materialized states
    that share all structural metadata, auth/delegation state, and non-secret write logs,
    while differing arbitrarily on facts, local bindings, view edges, and private revisions
    originating inside secret scope `scp_i`. -/
structure SecretScopeIndist (m₁ m₂ : MatState) (scp_i : ScopeId) : Prop where
  samePiAll : m₁.piAll = m₂.piAll
  sameScopes : m₁.scopes = m₂.scopes
  sameStreams : m₁.streams = m₂.streams
  sameViews : m₁.views = m₂.views
  sameChans : m₁.chans = m₂.chans
  sameCreds : m₁.creds = m₂.creds
  sameSessions : m₁.sessions = m₂.sessions
  sameRevokedSessions : m₁.revokedSessions = m₂.revokedSessions
  sameDelegations : m₁.delegations = m₂.delegations
  sameRevokedDels : m₁.revokedDels = m₂.revokedDels
  sameDelUses : m₁.delUses = m₂.delUses
  sameAsks : m₁.asks = m₂.asks
  sameObstructions : m₁.obstructions = m₂.obstructions
  sameNonSecretWrites : ∀ s, streamScope m₁ s ≠ some scp_i →
    assocLookup m₁.rawWriteLogs s = assocLookup m₂.rawWriteLogs s
  sameOrPrivateRev : ∀ r,
    (assocLookup m₁.revs r = assocLookup m₂.revs r ∧
     assocLookup m₁.revAnchors r = assocLookup m₂.revAnchors r) ∨
    ((∀ a, a ∈ (assocLookup m₁.revAnchors r).getD [] → a.committedPub = false ∧ streamScope m₁ a.stream = some scp_i) ∧
     (∀ a, a ∈ (assocLookup m₂.revAnchors r).getD [] → a.committedPub = false ∧ streamScope m₂ a.stream = some scp_i))

theorem indist_streamScope {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (s : StreamId) :
    streamScope m₁ s = streamScope m₂ s := by
  unfold streamScope; rw [hI.sameStreams]

theorem indist_canReadVis {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (p : HumanId) (v : Visibility) :
    canReadVis m₁ p v = canReadVis m₂ p v := by
  cases v <;> simp [canReadVis, hI.sameScopes]

theorem indist_canReadScopeHuman {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (p : HumanId) (scp : ScopeId) :
    canReadScopeHuman m₁ p scp = canReadScopeHuman m₂ p scp := by
  unfold canReadScopeHuman; rw [hI.sameScopes]
  cases assocLookup m₂.scopes scp with
  | none => rfl
  | some sc => dsimp; rw [indist_canReadVis hI]

theorem indist_canReadFactHuman {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (p : HumanId) (s : StreamId) (seq : Nat) :
    canReadFactHuman m₁ p s seq = canReadFactHuman m₂ p s seq := by
  unfold canReadFactHuman; rw [hI.sameStreams, hI.sameScopes]

theorem indist_humanRights {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (p : HumanId) (scp : ScopeId) :
    humanRights m₁ p scp = humanRights m₂ p scp := by
  unfold humanRights isEnrolled; rw [hI.sameScopes, hI.sameCreds]
  cases assocLookup m₂.scopes scp with
  | none => rfl
  | some sc => dsimp; rw [indist_canReadScopeHuman hI]

theorem indist_validChainAux {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (fuel : Nat) (τ : Tick) (caller : AgentId) (delId : DelId) :
    validChainAux fuel m₁ τ caller delId = validChainAux fuel m₂ τ caller delId := by
  induction fuel generalizing caller delId with
  | zero => rfl
  | succ n ih =>
    unfold validChainAux lookupDel lookupDelUses isEnrolled
    rw [hI.sameDelegations, hI.sameRevokedDels, hI.sameDelUses, hI.sameCreds]
    cases m₂.delegations.find? (fun d => decide (d.delId = delId)) with
    | none => rfl
    | some d =>
      dsimp
      have hIteNone : ∀ (b : Bool) (x y : Option (HumanId × ScopeCapMap × List DelId)),
          x = y → (if b = true then none else x) = (if b = true then none else y) := fun b x y h => by
        cases b <;> simp [h]
      apply hIteNone
      cases hp : d.parent with
      | none =>
        cases hg : d.grantor with
        | hum root =>
          dsimp
          cases (assocLookup m₂.creds root).isSome with
          | true =>
            dsimp; congr 3; unfold intersectHumanRights
            apply list_map_congr; intro x _; rcases x with ⟨scp, caps⟩; dsimp; rw [indist_humanRights hI]
          | false => rfl
        | agt _ _ => rfl
      | some parId =>
        cases hg : d.grantor with
        | hum _ => rfl
        | agt parAgent parDelId =>
          by_cases hEq : parId = parDelId
          · subst hEq; simp [ih parAgent parId]
          · simp [hEq]

theorem indist_validChain {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (caller : AgentId) (delId : DelId) :
    validChain m₁ τ caller delId = validChain m₂ τ caller delId := by
  unfold validChain; rw [hI.sameDelegations]
  exact indist_validChainAux hI m₂.delegations.length τ caller delId

theorem indist_canReadScopeActor {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (actor : Actor) (scp : ScopeId) :
    canReadScopeActor m₁ τ actor scp = canReadScopeActor m₂ τ actor scp := by
  cases actor with
  | hum p => exact indist_canReadScopeHuman hI p scp
  | agt ag delId =>
    dsimp [canReadScopeActor]
    rw [indist_validChain hI]
    cases validChain m₂ τ ag delId with
    | none => rfl
    | some res => dsimp; rw [indist_canReadScopeHuman hI]

theorem indist_canReadFact {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (actor : Actor) (s : StreamId) (seq : Nat) :
    canReadFact m₁ τ actor s seq = canReadFact m₂ τ actor s seq := by
  cases actor with
  | hum p => exact indist_canReadFactHuman hI p s seq
  | agt ag delId =>
    dsimp [canReadFact]
    rw [indist_streamScope hI, indist_validChain hI]
    cases streamScope m₂ s <;> cases validChain m₂ τ ag delId <;> simp [indist_canReadFactHuman hI]

theorem indist_canReadRev {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (actor : Actor)
    (hNoRead : canReadScopeActor m₁ τ actor scp_i = false) (r : RevId) :
    canReadRev m₁ τ actor r = canReadRev m₂ τ actor r ∧
    (revExists m₁ r && canReadRev m₁ τ actor r) = (revExists m₂ r && canReadRev m₂ τ actor r) := by
  have hNoRead2 : canReadScopeActor m₂ τ actor scp_i = false := by
    rw [← indist_canReadScopeActor hI]; exact hNoRead
  cases hI.sameOrPrivateRev r with
  | inl hSame =>
    have hCR : canReadRev m₁ τ actor r = canReadRev m₂ τ actor r := by
      unfold canReadRev; rw [hSame.2]
      cases assocLookup m₂.revAnchors r with
      | none => rfl
      | some ancs =>
        apply list_any_congr
        intro a _
        cases a.committedPub with
        | true =>
          cases actor with
          | hum _ => rfl
          | agt ag delId => simp [indist_validChain hI, chainRawHasCap, lookupDel, hI.sameDelegations]
        | false => exact indist_canReadFact hI τ actor a.stream a.seq
    refine ⟨hCR, ?_⟩
    unfold revExists; rw [hSame.1, hCR]
  | inr hPriv =>
    have hF1 : canReadRev m₁ τ actor r = false := by
      unfold canReadRev
      cases hl : assocLookup m₁.revAnchors r with
      | none => rfl
      | some ancs =>
        rw [List.any_eq_false]
        intro a ha
        have hP := hPriv.1 a (by rw [hl]; exact ha)
        rw [hP.1]; dsimp
        rw [canReadFact_false_of_canReadScopeActor_false m₁ τ actor a.stream scp_i a.seq hP.2 hNoRead]
        simp
    have hF2 : canReadRev m₂ τ actor r = false := by
      unfold canReadRev
      cases hl : assocLookup m₂.revAnchors r with
      | none => rfl
      | some ancs =>
        rw [List.any_eq_false]
        intro a ha
        have hP := hPriv.2 a (by rw [hl]; exact ha)
        rw [hP.1]; dsimp
        rw [canReadFact_false_of_canReadScopeActor_false m₂ τ actor a.stream scp_i a.seq hP.2 hNoRead2]
        simp
    rw [hF1, hF2]; simp

theorem list_filter_false {α : Type} (xs : List α) (f : α → Bool)
    (h : ∀ x, x ∈ xs → f x = false) : xs.filter f = [] := by
  induction xs with
  | nil => rfl
  | cons a rest ih =>
    simp only [List.filter_cons, h a List.mem_cons_self]
    exact ih (fun x hx => h x (List.mem_cons_of_mem _ hx))

theorem list_filter_congr {α : Type} (xs : List α) (f g : α → Bool)
    (h : ∀ x, x ∈ xs → f x = g x) : xs.filter f = xs.filter g := by
  induction xs with
  | nil => rfl
  | cons a rest ih =>
    simp only [List.filter_cons, h a List.mem_cons_self]
    rw [ih (fun x hx => h x (List.mem_cons_of_mem _ hx))]

theorem indist_foldStreamPrefix {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (actor : Actor)
    (hNoRead : canReadScopeActor m₁ τ actor scp_i = false) (s : StreamId) (kOpt : Option Nat) :
    foldStreamPrefix m₁.rawWriteLogs s kOpt (fun seq => canReadFact m₁ τ actor s seq) =
    foldStreamPrefix m₂.rawWriteLogs s kOpt (fun seq => canReadFact m₂ τ actor s seq) := by
  have hNoRead2 : canReadScopeActor m₂ τ actor scp_i = false := by
    rw [← indist_canReadScopeActor hI]; exact hNoRead
  by_cases hSec : streamScope m₁ s = some scp_i
  · have hSec2 : streamScope m₂ s = some scp_i := by rw [← indist_streamScope hI]; exact hSec
    cases kOpt with
    | none =>
      unfold foldStreamPrefix; dsimp
      rw [list_filter_false _ _ (fun e _ => canReadFact_false_of_canReadScopeActor_false m₁ τ actor s scp_i e.seq hSec hNoRead),
          list_filter_false _ _ (fun e _ => canReadFact_false_of_canReadScopeActor_false m₂ τ actor s scp_i e.seq hSec2 hNoRead2)]
    | some k =>
      unfold foldStreamPrefix; dsimp
      rw [list_filter_false _ _ (fun e _ => canReadFact_false_of_canReadScopeActor_false m₁ τ actor s scp_i e.seq hSec hNoRead),
          list_filter_false _ _ (fun e _ => canReadFact_false_of_canReadScopeActor_false m₂ τ actor s scp_i e.seq hSec2 hNoRead2)]
  · unfold foldStreamPrefix
    rw [hI.sameNonSecretWrites s hSec]
    dsimp
    congr 1
    exact list_filter_congr _ _ _ (fun (e : WriteEvent) _ => indist_canReadFact hI τ actor s e.seq)

theorem indist_latestVisibleFact {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (actor : Actor)
    (hNoRead : canReadScopeActor m₁ τ actor scp_i = false) (s : StreamId) (k : FactKey) :
    latestVisibleFact m₁ τ actor s k = latestVisibleFact m₂ τ actor s k := by
  unfold latestVisibleFact
  rw [indist_foldStreamPrefix hI τ actor hNoRead s none]

theorem indist_visibleFactsForQuery {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (actor : Actor)
    (hNoRead : canReadScopeActor m₁ τ actor scp_i = false) (streams : List StreamId) :
    visibleFactsForQuery m₁ τ actor streams = visibleFactsForQuery m₂ τ actor streams := by
  unfold visibleFactsForQuery
  suffices ∀ (ss : List StreamId) (acc : List (StreamId × FactKey × Val)),
      ss.foldl (fun a s =>
        let pf := foldStreamPrefix m₁.rawWriteLogs s none (fun seq => canReadFact m₁ τ actor s seq)
        a ++ pf.facts.map (fun (k, (_, v)) => (s, k, v))) acc =
      ss.foldl (fun a s =>
        let pf := foldStreamPrefix m₂.rawWriteLogs s none (fun seq => canReadFact m₂ τ actor s seq)
        a ++ pf.facts.map (fun (k, (_, v)) => (s, k, v))) acc from this streams []
  intro ss; induction ss with
  | nil => intro _; rfl
  | cons s rest ih =>
    intro acc; simp only [List.foldl_cons]
    rw [indist_foldStreamPrefix hI τ actor hNoRead s none]
    exact ih _

theorem indist_evalQuery {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (actor : Actor)
    (hNoRead : canReadScopeActor m₁ τ actor scp_i = false) (q : QueryDef) :
    evalQuery m₁ τ actor q = evalQuery m₂ τ actor q := by
  unfold evalQuery
  rw [indist_visibleFactsForQuery hI τ actor hNoRead q.targetStreams]

theorem indist_lookupPubChan {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (actor : Actor)
    (hNoRead : canReadScopeActor m₁ τ actor scp_i = false) (u : ViewId) (ch : ChanName) :
    lookupPubChan m₁ τ actor u ch = lookupPubChan m₂ τ actor u ch := by
  unfold lookupPubChan; rw [hI.sameViews]
  cases assocLookup m₂.views u with
  | none => rfl
  | some vm => dsimp; rw [indist_foldStreamPrefix hI τ actor hNoRead vm.localStream none]

theorem walkResolveEdges_congr (f g : ViewId → EdgeBind → ResolveResult)
    (hfg : ∀ u b, f u b = g u b) (v : ViewId) (visited' : List ViewId)
    (edges : List (ViewId × EdgeBind)) (diags : List ResolveDiag) :
    walkResolveEdges f v visited' edges diags = walkResolveEdges g v visited' edges diags := by
  induction edges generalizing diags with
  | nil => rfl
  | cons e rest ih =>
    rcases e with ⟨u, bind⟩; unfold walkResolveEdges
    split
    · exact ih _
    · rw [hfg u bind]; cases g u bind with
      | found _ _ => rfl
      | unauthorized => exact ih _
      | notFound _ => exact ih _

theorem indist_resolveViewAux {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (actor : Actor)
    (hNoRead : canReadScopeActor m₁ τ actor scp_i = false)
    (fuel : Nat) (v : ViewId) (sym : Sym) (kOpt : Option Nat) (visited : List ViewId) :
    resolveViewAux fuel m₁ τ actor v sym kOpt visited =
    resolveViewAux fuel m₂ τ actor v sym kOpt visited := by
  induction fuel generalizing v kOpt visited with
  | zero => rfl
  | succ n ih =>
    unfold resolveViewAux; rw [hI.sameViews]
    cases assocLookup m₂.views v with
    | none => rfl
    | some vm =>
      dsimp; rw [indist_canReadScopeActor hI]
      split
      · rfl
      · rw [indist_foldStreamPrefix hI τ actor hNoRead vm.localStream kOpt]
        cases (assocLookup (foldStreamPrefix m₂.rawWriteLogs vm.localStream kOpt (fun seq => canReadFact m₂ τ actor vm.localStream seq)).localBind sym).getD .inherit with
        | override r => dsimp; rw [(indist_canReadRev hI τ actor hNoRead r).1]
        | suppress => rfl
        | inherit =>
          dsimp
          apply walkResolveEdges_congr
          intro u bind
          cases bind with
          | pin k => exact ih u (some k) (v :: visited)
          | track ch =>
            dsimp; rw [indist_lookupPubChan hI τ actor hNoRead u ch]
            exact ih u (lookupPubChan m₂ τ actor u ch) (v :: visited)

theorem indist_resolveView {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (actor : Actor)
    (hNoRead : canReadScopeActor m₁ τ actor scp_i = false)
    (v : ViewId) (sym : Sym) (kOpt : Option Nat) :
    resolveView m₁ τ actor v sym kOpt = resolveView m₂ τ actor v sym kOpt := by
  unfold resolveView; rw [hI.sameViews]
  exact indist_resolveViewAux hI τ actor hNoRead m₂.views.length v sym kOpt []

theorem indist_scanViewDiagsAux {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (actor : Actor)
    (hNoRead : canReadScopeActor m₁ τ actor scp_i = false)
    (fuel : Nat) (v : ViewId) (kOpt : Option Nat) (visited : List ViewId) :
    scanViewDiagsAux fuel m₁ τ actor v kOpt visited =
    scanViewDiagsAux fuel m₂ τ actor v kOpt visited := by
  induction fuel generalizing v kOpt visited with
  | zero => rfl
  | succ n ih =>
    unfold scanViewDiagsAux; rw [hI.sameViews]
    cases assocLookup m₂.views v with
    | none => rfl
    | some vm =>
      dsimp; rw [indist_canReadScopeActor hI]
      split
      · rfl
      · rw [indist_foldStreamPrefix hI τ actor hNoRead vm.localStream kOpt]
        apply list_foldl_congr
        intro acc e _
        rcases e with ⟨u, bind⟩; dsimp
        cases hVis : memB u (v :: visited) with
        | true => rfl
        | false =>
          dsimp
          cases assocLookup m₂.views u with
          | none => rfl
          | some uvm =>
            dsimp; rw [indist_canReadScopeActor hI]
            cases canReadScopeActor m₂ τ actor uvm.scopeId with
            | false => rfl
            | true =>
              dsimp
              cases bind with
              | pin k => dsimp; rw [ih u (some k) (v :: visited)]
              | track ch => dsimp; rw [indist_lookupPubChan hI τ actor hNoRead u ch, ih u _ (v :: visited)]

theorem indist_collectVisibleSymsAux {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (actor : Actor)
    (hNoRead : canReadScopeActor m₁ τ actor scp_i = false)
    (fuel : Nat) (v : ViewId) (kOpt : Option Nat) (visited : List ViewId) :
    collectVisibleSymsAux fuel m₁ τ actor v kOpt visited =
    collectVisibleSymsAux fuel m₂ τ actor v kOpt visited := by
  induction fuel generalizing v kOpt visited with
  | zero => rfl
  | succ n ih =>
    unfold collectVisibleSymsAux; rw [hI.sameViews]
    cases assocLookup m₂.views v with
    | none => rfl
    | some vm =>
      dsimp; rw [indist_canReadScopeActor hI]
      split
      · rfl
      · rw [indist_foldStreamPrefix hI τ actor hNoRead vm.localStream kOpt]
        apply list_foldl_congr
        intro acc e _
        rcases e with ⟨u, bind⟩; dsimp
        cases hVis : memB u (v :: visited) with
        | true => rfl
        | false =>
          dsimp
          cases bind with
          | pin k => dsimp; rw [ih u (some k) (v :: visited)]
          | track ch => dsimp; rw [indist_lookupPubChan hI τ actor hNoRead u ch, ih u _ (v :: visited)]

theorem indist_exportInventory {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (actor : Actor)
    (hNoRead : canReadScopeActor m₁ τ actor scp_i = false) (v : ViewId) :
    exportInventory m₁ τ actor v = exportInventory m₂ τ actor v := by
  unfold exportInventory; rw [hI.sameViews]
  cases assocLookup m₂.views v with
  | none => rfl
  | some vm =>
    dsimp; rw [indist_canReadScopeActor hI]
    split
    · rfl
    · rw [indist_collectVisibleSymsAux hI τ actor hNoRead,
          indist_scanViewDiagsAux hI τ actor hNoRead, hI.samePiAll]
      congr 2
      apply list_filterMap_congr
      intro sym _
      rw [indist_resolveView hI τ actor hNoRead v sym none]

theorem indist_canReadPtrActor {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (actor : Actor)
    (hNoRead : canReadScopeActor m₁ τ actor scp_i = false) (ptr : ExportPtr) :
    canReadPtrActor m₁ τ actor ptr = canReadPtrActor m₂ τ actor ptr := by
  cases ptr with
  | revPtr r => exact (indist_canReadRev hI τ actor hNoRead r).2
  | viewSymPtr v sym => dsimp [canReadPtrActor]; rw [indist_resolveView hI τ actor hNoRead v sym none]
  | factPtr s k => dsimp [canReadPtrActor]; rw [indist_latestVisibleFact hI τ actor hNoRead s k]

theorem indist_canReadWatchRefActor {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (actor : Actor) (wr : WatchRef) :
    canReadWatchRefActor m₁ τ actor wr = canReadWatchRefActor m₂ τ actor wr := by
  unfold canReadWatchRefActor; rw [indist_streamScope hI]
  cases streamScope m₂ wr.stream with
  | none => rfl
  | some scp => exact indist_canReadScopeActor hI τ actor scp

/-- Unconditional jointly-readable prefix fold non-interference: if `a1` (the triager)
    cannot read `scp_i`, then the joint prefix fold for `(a1, a2)` is 100% invariant across
    `m₁ ≈_{scp_i} m₂` for **EVERY** `a2` — even when `a2` IS the owner of `scp_i`! -/
theorem indist_foldStreamPrefix_joint {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (a1 a2 : Actor)
    (hNoRead1 : canReadScopeActor m₁ τ a1 scp_i = false) (s : StreamId) (kOpt : Option Nat) :
    foldStreamPrefix m₁.rawWriteLogs s kOpt (fun seq => canReadFact m₁ τ a1 s seq && canReadFact m₁ τ a2 s seq) =
    foldStreamPrefix m₂.rawWriteLogs s kOpt (fun seq => canReadFact m₂ τ a1 s seq && canReadFact m₂ τ a2 s seq) := by
  have hNoRead1' : canReadScopeActor m₂ τ a1 scp_i = false := by
    rw [← indist_canReadScopeActor hI]; exact hNoRead1
  by_cases hSec : streamScope m₁ s = some scp_i
  · have hSec2 : streamScope m₂ s = some scp_i := by rw [← indist_streamScope hI]; exact hSec
    cases kOpt with
    | none =>
      unfold foldStreamPrefix; dsimp
      rw [list_filter_false _ _ (fun e _ => by rw [canReadFact_false_of_canReadScopeActor_false m₁ τ a1 s scp_i e.seq hSec hNoRead1]; rfl),
          list_filter_false _ _ (fun e _ => by rw [canReadFact_false_of_canReadScopeActor_false m₂ τ a1 s scp_i e.seq hSec2 hNoRead1']; rfl)]
    | some k =>
      unfold foldStreamPrefix; dsimp
      rw [list_filter_false _ _ (fun e _ => by rw [canReadFact_false_of_canReadScopeActor_false m₁ τ a1 s scp_i e.seq hSec hNoRead1]; rfl),
          list_filter_false _ _ (fun e _ => by rw [canReadFact_false_of_canReadScopeActor_false m₂ τ a1 s scp_i e.seq hSec2 hNoRead1']; rfl)]
  · unfold foldStreamPrefix
    rw [hI.sameNonSecretWrites s hSec]; dsimp
    congr 1
    exact list_filter_congr _ _ _ (fun (e : WriteEvent) _ => by
      rw [indist_canReadFact hI τ a1 s e.seq, indist_canReadFact hI τ a2 s e.seq])

theorem indist_lookupPubChanJoint {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (a1 a2 : Actor)
    (hNoRead1 : canReadScopeActor m₁ τ a1 scp_i = false) (u : ViewId) (ch : ChanName) :
    lookupPubChanJoint m₁ τ a1 a2 u ch = lookupPubChanJoint m₂ τ a1 a2 u ch := by
  unfold lookupPubChanJoint; rw [hI.sameViews]
  cases assocLookup m₂.views u with
  | none => rfl
  | some vm =>
    dsimp; rw [indist_canReadScopeActor hI τ a1, indist_canReadScopeActor hI τ a2]
    split
    · rfl
    · rw [indist_foldStreamPrefix_joint hI τ a1 a2 hNoRead1 vm.localStream none]

theorem indist_canReadRev_joint {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (a1 a2 : Actor)
    (hNoRead1 : canReadScopeActor m₁ τ a1 scp_i = false) (r : RevId) :
    (revExists m₁ r && canReadRev m₁ τ a1 r && canReadRev m₁ τ a2 r) =
    (revExists m₂ r && canReadRev m₂ τ a1 r && canReadRev m₂ τ a2 r) := by
  have hNoRead1' : canReadScopeActor m₂ τ a1 scp_i = false := by
    rw [← indist_canReadScopeActor hI]; exact hNoRead1
  cases hI.sameOrPrivateRev r with
  | inl hSame =>
    have hCR2 : canReadRev m₁ τ a2 r = canReadRev m₂ τ a2 r := by
      unfold canReadRev; rw [hSame.2]
      cases assocLookup m₂.revAnchors r with
      | none => rfl
      | some ancs =>
        apply list_any_congr; intro a _
        cases a.committedPub with
        | true =>
          cases a2 with
          | hum _ => rfl
          | agt ag delId => simp [indist_validChain hI, chainRawHasCap, lookupDel, hI.sameDelegations]
        | false => exact indist_canReadFact hI τ a2 a.stream a.seq
    have hCR1 := (indist_canReadRev hI τ a1 hNoRead1 r).2
    rw [hCR1, hCR2]
  | inr hPriv =>
    have hF1 : canReadRev m₁ τ a1 r = false := by
      unfold canReadRev
      cases hl : assocLookup m₁.revAnchors r with
      | none => rfl
      | some ancs =>
        rw [List.any_eq_false]; intro a ha
        have hP := hPriv.1 a (by rw [hl]; exact ha)
        rw [hP.1]; dsimp
        rw [canReadFact_false_of_canReadScopeActor_false m₁ τ a1 a.stream scp_i a.seq hP.2 hNoRead1]; simp
    have hF2 : canReadRev m₂ τ a1 r = false := by
      unfold canReadRev
      cases hl : assocLookup m₂.revAnchors r with
      | none => rfl
      | some ancs =>
        rw [List.any_eq_false]; intro a ha
        have hP := hPriv.2 a (by rw [hl]; exact ha)
        rw [hP.1]; dsimp
        rw [canReadFact_false_of_canReadScopeActor_false m₂ τ a1 a.stream scp_i a.seq hP.2 hNoRead1']; simp
    simp [hF1, hF2]

/-- Unconditional jointly-readable `resolveViewJointAux` non-interference (closing Exploit 1):
    holds for EVERY `(a1, a2)` with `canReadScopeActor m₁ τ a1 scp_i = false` — even when `a2`
    is the owner of `scp_i` and `v` has edges into both `scp_i` and `a1`'s private views! -/
theorem indist_resolveViewJointAux {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (a1 a2 : Actor)
    (hNoRead1 : canReadScopeActor m₁ τ a1 scp_i = false)
    (fuel : Nat) (v : ViewId) (sym : Sym) (kOpt : Option Nat) (visited : List ViewId) :
    resolveViewJointAux fuel m₁ τ a1 a2 v sym kOpt visited =
    resolveViewJointAux fuel m₂ τ a1 a2 v sym kOpt visited := by
  induction fuel generalizing v kOpt visited with
  | zero => rfl
  | succ n ih =>
    unfold resolveViewJointAux; rw [hI.sameViews]
    cases assocLookup m₂.views v with
    | none => rfl
    | some vm =>
      dsimp; rw [indist_canReadScopeActor hI τ a1, indist_canReadScopeActor hI τ a2]
      split
      · rfl
      · rw [indist_foldStreamPrefix_joint hI τ a1 a2 hNoRead1 vm.localStream kOpt]
        cases (assocLookup (foldStreamPrefix m₂.rawWriteLogs vm.localStream kOpt
          (fun seq => canReadFact m₂ τ a1 vm.localStream seq && canReadFact m₂ τ a2 vm.localStream seq)).localBind sym).getD .inherit with
        | override r =>
          dsimp; rw [indist_canReadRev_joint hI τ a1 a2 hNoRead1 r]
        | suppress => rfl
        | inherit =>
          dsimp
          apply walkResolveEdges_congr
          intro u bind
          cases bind with
          | pin k => exact ih u (some k) (v :: visited)
          | track ch =>
            dsimp; rw [indist_lookupPubChanJoint hI τ a1 a2 hNoRead1 u ch]
            exact ih u (lookupPubChanJoint m₂ τ a1 a2 u ch) (v :: visited)

theorem indist_resolveViewJoint {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (a1 a2 : Actor)
    (hNoRead1 : canReadScopeActor m₁ τ a1 scp_i = false)
    (v : ViewId) (sym : Sym) (kOpt : Option Nat) :
    resolveViewJoint m₁ τ a1 a2 v sym kOpt = resolveViewJoint m₂ τ a1 a2 v sym kOpt := by
  unfold resolveViewJoint; rw [hI.sameViews]
  exact indist_resolveViewJointAux hI τ a1 a2 hNoRead1 m₂.views.length v sym kOpt []

/-- Unconditional `canReadPtrJoint` non-interference across ALL three `ExportPtr` kinds
    (`.factPtr`, `.revPtr`, `.viewSymPtr`) for EVERY `reqP` (including owner of `scp_i`)! -/
theorem indist_canReadPtrJoint {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (triager : Actor)
    (hNoRead : canReadScopeActor m₁ τ triager scp_i = false)
    (reqP : HumanId) (ptr : ExportPtr) :
    canReadPtrJoint m₁ τ triager reqP ptr = canReadPtrJoint m₂ τ triager reqP ptr := by
  have hNoRead2 : canReadScopeActor m₂ τ triager scp_i = false := by
    rw [← indist_canReadScopeActor hI]; exact hNoRead
  cases ptr with
  | revPtr r =>
    dsimp [canReadPtrJoint]
    have hJ := indist_canReadRev_joint hI τ triager (.hum reqP) hNoRead r
    have hSwap : ∀ a b c : Bool, (a && c && b) = (a && b && c) := by intro a b c; cases a <;> cases b <;> cases c <;> rfl
    rw [hSwap (revExists m₁ r), hSwap (revExists m₂ r)]; exact hJ
  | viewSymPtr v sym =>
    dsimp [canReadPtrJoint]
    rw [indist_resolveViewJoint hI τ triager (.hum reqP) hNoRead v sym none]
  | factPtr s k =>
    dsimp [canReadPtrJoint]
    by_cases hSec : streamScope m₁ s = some scp_i
    · have hSec2 : streamScope m₂ s = some scp_i := by rw [← indist_streamScope hI]; exact hSec
      have hNone1 : latestVisibleFact m₁ τ triager s k = none := by
        unfold latestVisibleFact foldStreamPrefix
        have hf : ((assocLookup m₁.rawWriteLogs s).getD []).filter (fun e => canReadFact m₁ τ triager s e.seq) = [] :=
          list_filter_false _ _ (fun e _ => canReadFact_false_of_canReadScopeActor_false m₁ τ triager s scp_i e.seq hSec hNoRead)
        dsimp; rw [hf]; rfl
      have hNone2 : latestVisibleFact m₂ τ triager s k = none := by
        unfold latestVisibleFact foldStreamPrefix
        have hf : ((assocLookup m₂.rawWriteLogs s).getD []).filter (fun e => canReadFact m₂ τ triager s e.seq) = [] :=
          list_filter_false _ _ (fun e _ => canReadFact_false_of_canReadScopeActor_false m₂ τ triager s scp_i e.seq hSec2 hNoRead2)
        dsimp; rw [hf]; rfl
      simp [hNone1, hNone2]
    · have hSameReq : latestVisibleFact m₁ τ (.hum reqP) s k = latestVisibleFact m₂ τ (.hum reqP) s k := by
        unfold latestVisibleFact foldStreamPrefix
        rw [hI.sameNonSecretWrites s hSec]; dsimp
        have hf := list_filter_congr ((assocLookup m₂.rawWriteLogs s).getD [])
          (fun e => canReadFact m₁ τ (.hum reqP) s e.seq)
          (fun e => canReadFact m₂ τ (.hum reqP) s e.seq)
          (fun e _ => indist_canReadFact hI τ (.hum reqP) s e.seq)
        rw [hf]
      rw [hSameReq, indist_latestVisibleFact hI τ triager hNoRead s k]

/-- Unconditional 3-boundary triage non-interference (ZERO restriction on `ask.requester`!):
    holds even when `ask.requester = i` (owner of `scp_i`, exact `H3` Step 5 & `H9` Step 1b),
    completely eliminating Exploit 1 (`.viewSymPtr` dual-walk probing). -/
theorem indist_validTriageBoundary {F : FloorConfig} {m₁ m₂ : MatState} {scp_i : ScopeId}
    (hI : SecretScopeIndist m₁ m₂ scp_i) (τ : Tick) (triager : Actor)
    (hNoReadT : canReadScopeActor m₁ τ triager scp_i = false)
    (ask : AskRecord) (boundary : TriageBoundary) :
    validTriageBoundary F m₁ τ triager ask boundary =
    validTriageBoundary F m₂ τ triager ask boundary := by
  cases boundary with
  | answerableNow ptr =>
    exact indist_canReadPtrJoint hI τ triager hNoReadT ask.requester ptr
  | internalWorkflow steps foundation watchOpt =>
    dsimp [validTriageBoundary]
    congr 1
    · congr 1
      apply list_all_congr
      intro p _
      exact indist_canReadPtrJoint hI τ triager hNoReadT ask.requester p
    · cases watchOpt with
      | none => rfl
      | some wr =>
        dsimp; unfold canReadWatchRef
        rw [indist_streamScope hI, indist_canReadWatchRefActor hI τ triager wr]
        cases streamScope m₂ wr.stream with
        | none => rfl
        | some scp => dsimp; rw [indist_canReadScopeHuman hI]
  | floorEscalation w =>
    dsimp [validTriageBoundary, validEscalation]
    cases w <;> simp [hI.sameObstructions]

/-- Helper: appending a secret fact to a stream inside `scp_i` produces a `SecretScopeIndist` pair,
    confirming `SecretScopeIndist` directly covers arbitrary `step`-generated secret writes in `scp_i`. -/
theorem appendFact_secret_indist {F : FloorConfig} {W W' : World}
    {sid : SessId} {s_i : StreamId} {scp_i : ScopeId} {k : FactKey} {v : Val}
    {allocs : List (WatchId × Nat)}
    (hScp : streamScope (fold F W.logs) s_i = some scp_i)
    (hFeq : W.F = F)
    (hStep : step W (.ext (.appendFact sid s_i k v allocs)) W') :
    SecretScopeIndist (fold F W.logs) (fold F W'.logs) scp_i := by
  -- Helper: `applyWriteEvent` on `.appendFact` is the identity on every MatState field!
  have hAppId : ∀ (m : MatState) (s : StreamId) (seq : Nat) (prov : Provenance),
      applyWriteEvent s m { seq := seq, prov := prov, payload := .appendFact k v } = m := by
    intro m s seq prov; rfl
  -- Helper: appending `.appendFact` to `s_i` changes ONLY `rawWriteLogs` at `s_i`, keeping ALL other fold fields identical!
  have hFoldSame : ∀ (logs : Logs) (prov : Provenance),
      let logs' := (appendWriteEvent logs s_i prov (.appendFact k v)).1
      let m1 := fold F logs
      let m2 := fold F logs'
      m1.floorPiPure = m2.floorPiPure ∧ m1.floorPiVer = m2.floorPiVer ∧ m1.floorPiIO = m2.floorPiIO ∧
      m1.scopes = m2.scopes ∧ m1.streams = m2.streams ∧ m1.views = m2.views ∧ m1.chans = m2.chans ∧
      m1.creds = m2.creds ∧ m1.sessions = m2.sessions ∧ m1.revokedSessions = m2.revokedSessions ∧
      m1.delegations = m2.delegations ∧ m1.revokedDels = m2.revokedDels ∧ m1.delUses = m2.delUses ∧
      m1.asks = m2.asks ∧ m1.obstructions = m2.obstructions ∧
      m1.revs = m2.revs ∧ m1.revAnchors = m2.revAnchors := by
    intro logs prov
    -- Every step of `fold` (authLog, writeLogs, inLogs) is invariant under changing `rawWriteLogs` alone
    -- AND `.appendFact` is a no-op under `applyWriteEvent`!
    let logs' := (appendWriteEvent logs s_i prov (.appendFact k v)).1
    have hAuthSame : ∀ (a b : MatState),
        { a with rawWriteLogs := b.rawWriteLogs } = b →
        ∀ (ae : AuthEvent), { applyAuthEvent a ae with rawWriteLogs := (applyAuthEvent b ae).rawWriteLogs } = applyAuthEvent b ae := by
      intro a b hEq ae
      cases a; cases b; dsimp at hEq; cases hEq
      cases ae <;> dsimp [applyAuthEvent] <;> try rfl
      split <;> rfl
    have hAuthFold : ∀ (aes : List AuthEvent) (a b : MatState),
        { a with rawWriteLogs := b.rawWriteLogs } = b →
        { aes.foldl applyAuthEvent a with rawWriteLogs := (aes.foldl applyAuthEvent b).rawWriteLogs } = aes.foldl applyAuthEvent b := by
      intro aes; induction aes with
      | nil => intro a b h; exact h
      | cons ae rest ih => intro a b h; simp only [List.foldl_cons]; exact ih _ _ (hAuthSame a b h ae)
    have hWriteSame : ∀ (s : StreamId) (a b : MatState),
        { a with rawWriteLogs := b.rawWriteLogs } = b →
        ∀ (we : WriteEvent), { applyWriteEvent s a we with rawWriteLogs := (applyWriteEvent s b we).rawWriteLogs } = applyWriteEvent s b we := by
      intro s a b hEq we
      cases a; cases b; dsimp at hEq; cases hEq
      rcases we with ⟨_, _, pay⟩; cases pay <;> dsimp [applyWriteEvent] <;> repeat (first | split | rfl)
    have hWriteEvs : ∀ (s : StreamId) (evs : List WriteEvent) (a b : MatState),
        { a with rawWriteLogs := b.rawWriteLogs } = b →
        { evs.foldl (applyWriteEvent s) a with rawWriteLogs := (evs.foldl (applyWriteEvent s) b).rawWriteLogs } = evs.foldl (applyWriteEvent s) b := by
      intro s evs; induction evs with
      | nil => intro a b h; exact h
      | cons we rest ih => intro a b h; simp only [List.foldl_cons]; exact ih _ _ (hWriteSame s a b h we)
    have hWlsSame : ∀ (rest : List (StreamId × List WriteEvent)) (a b : MatState),
        { a with rawWriteLogs := b.rawWriteLogs } = b →
        { rest.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc) a with
          rawWriteLogs := (rest.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc) b).rawWriteLogs } =
        rest.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc) b := by
      intro rest; induction rest with
      | nil => intro a b h; exact h
      | cons p2 r2 ihR => rcases p2 with ⟨s2, evs2⟩; intro a b h; simp only [List.foldl_cons]; exact ihR _ _ (hWriteEvs s2 evs2 a b h)
    have hWlsAppend : ∀ (wls : List (StreamId × List WriteEvent)) (a b : MatState),
        { a with rawWriteLogs := b.rawWriteLogs } = b →
        let wls' := assocSet wls s_i ((assocLookup wls s_i).getD [] ++ [{ seq := ((assocLookup wls s_i).getD []).length, prov := prov, payload := .appendFact k v }])
        { wls.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc) a with
          rawWriteLogs := (wls'.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc) b).rawWriteLogs } =
        wls'.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc) b := by
      intro wls
      suffices ∀ (wls : List (StreamId × List WriteEvent)) (extra : WriteEvent) (hNoop : ∀ m, applyWriteEvent s_i m extra = m)
          (a b : MatState), { a with rawWriteLogs := b.rawWriteLogs } = b →
          let wls' := assocSet wls s_i ((assocLookup wls s_i).getD [] ++ [extra])
          { wls.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc) a with
            rawWriteLogs := (wls'.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc) b).rawWriteLogs } =
          wls'.foldl (fun acc (s, evs) => evs.foldl (applyWriteEvent s) acc) b from
        fun a b h => this wls _ (fun m => rfl) a b h
      intro wls; induction wls with
      | nil =>
        intro extra hNoop a b h
        simp [assocSet, assocLookup, hNoop]; exact h
      | cons pair rest ih =>
        rcases pair with ⟨s0, evs0⟩; intro extra hNoop a b h
        simp only [assocSet, assocLookup]
        by_cases heq : s0 = s_i
        · subst heq; simp only [↓reduceIte, List.foldl_cons, List.foldl_append, hNoop]
          exact hWlsSame rest _ _ (hWriteEvs s0 evs0 a b h)
        · simp only [heq, ↓reduceIte, List.foldl_cons]
          exact ih extra hNoop _ _ (hWriteEvs s0 evs0 a b h)
    have hChanSame : ∀ (c : ChanId) (a b : MatState),
        { a with rawWriteLogs := b.rawWriteLogs } = b →
        ∀ (ce : ChanEvent), { applyChanEvent c a ce with rawWriteLogs := (applyChanEvent c b ce).rawWriteLogs } = applyChanEvent c b ce := by
      intro c a b hEq ce
      cases a; cases b; dsimp at hEq; cases hEq
      cases ce <;> dsimp [applyChanEvent] <;> repeat (first | split | rfl)
    have hChanEvs : ∀ (c : ChanId) (evs : List ChanEvent) (a b : MatState),
        { a with rawWriteLogs := b.rawWriteLogs } = b →
        { evs.foldl (applyChanEvent c) a with rawWriteLogs := (evs.foldl (applyChanEvent c) b).rawWriteLogs } = evs.foldl (applyChanEvent c) b := by
      intro c evs; induction evs with
      | nil => intro a b h; exact h
      | cons ce rest ih => intro a b h; simp only [List.foldl_cons]; exact ih _ _ (hChanSame c a b h ce)
    have hInFold : ∀ (ins : List (ChanId × List ChanEvent)) (a b : MatState),
        { a with rawWriteLogs := b.rawWriteLogs } = b →
        { ins.foldl (fun acc (c, evs) => evs.foldl (applyChanEvent c) acc) a with
          rawWriteLogs := (ins.foldl (fun acc (c, evs) => evs.foldl (applyChanEvent c) acc) b).rawWriteLogs } =
        ins.foldl (fun acc (c, evs) => evs.foldl (applyChanEvent c) acc) b := by
      intro ins; induction ins with
      | nil => intro a b h; exact h
      | cons pair rest ih =>
        rcases pair with ⟨c, evs⟩; intro a b h; simp only [List.foldl_cons]
        exact ih _ _ (hChanEvs c evs a b h)
    have hFull : { fold F logs with rawWriteLogs := (fold F logs').rawWriteLogs } = fold F logs' := by
      unfold fold; dsimp [logs', appendWriteEvent]
      have h0 : { initMatState F logs.writeLogs with rawWriteLogs := (initMatState F (assocSet logs.writeLogs s_i ((assocLookup logs.writeLogs s_i).getD [] ++ [{ seq := ((assocLookup logs.writeLogs s_i).getD []).length, prov := prov, payload := .appendFact k v }]))).rawWriteLogs } =
          initMatState F (assocSet logs.writeLogs s_i ((assocLookup logs.writeLogs s_i).getD [] ++ [{ seq := ((assocLookup logs.writeLogs s_i).getD []).length, prov := prov, payload := .appendFact k v }])) := rfl
      have h3 := hInFold logs.inLogs _ _ (hWlsAppend logs.writeLogs _ _ (hAuthFold logs.authLog _ _ h0))
      have hEsc : ∀ (a b : MatState) (e : List EscEvent),
          { a with rawWriteLogs := b.rawWriteLogs } = b →
          { ({ a with escalations := e } : MatState) with rawWriteLogs := ({ b with escalations := e } : MatState).rawWriteLogs } = { b with escalations := e } := by
        intro a b e h; cases a; cases b; dsimp at h ⊢; cases h; rfl
      exact hEsc _ _ logs.escLog h3
    refine ⟨by rw [← hFull], by rw [← hFull], by rw [← hFull],
            by rw [← hFull], by rw [← hFull], by rw [← hFull], by rw [← hFull],
            by rw [← hFull], by rw [← hFull], by rw [← hFull],
            by rw [← hFull], by rw [← hFull], by rw [← hFull],
            by rw [← hFull], by rw [← hFull], by rw [← hFull], by rw [← hFull]⟩
  unfold step execStep at hStep; dsimp [execExtAct] at hStep; rw [hFeq] at hStep
  cases hs : activeHumanSession (fold F W.logs) W.tau sid with
  | none => rw [hs] at hStep; cases hStep
  | some pm =>
    cases hss : streamScope (fold F W.logs) s_i with
    | none => rw [hs, hss] at hStep; cases hStep
    | some scp =>
      rw [hs, hss] at hStep; dsimp at hStep
      split at hStep
      · cases hStep
      · cases hb : buildReactEnvs (fold F W.logs) [(.watchStream s_i, (appendWriteEvent W.logs s_i { root := .human pm.1, chain := [] } (.appendFact k v)).2)]
            (scopeFuelBudget (fold F W.logs) scp) allocs with
        | none => rw [hb] at hStep; cases hStep
        | some newR =>
          rw [hb] at hStep; cases hStep
          have hS := hFoldSame W.logs { root := .human pm.1, chain := [] }
          have hRawEq : ∀ logs, (fold F logs).rawWriteLogs = logs.writeLogs := by
            intro logs
            have hA : ∀ (aes : List AuthEvent) (m : MatState), (aes.foldl applyAuthEvent m).rawWriteLogs = m.rawWriteLogs := by
              intro aes; induction aes with
              | nil => intro _; rfl
              | cons ae r ih => intro m; simp only [List.foldl_cons]; rw [ih]; cases ae <;> dsimp [applyAuthEvent] <;> repeat (first | split | rfl)
            have hW : ∀ (s : StreamId) (wes : List WriteEvent) (m : MatState), (wes.foldl (applyWriteEvent s) m).rawWriteLogs = m.rawWriteLogs := by
              intro s wes; induction wes with
              | nil => intro _; rfl
              | cons we r ih => intro m; simp only [List.foldl_cons]; rw [ih]; rcases we with ⟨_, _, p⟩; cases p <;> dsimp [applyWriteEvent] <;> repeat (first | split | rfl)
            have hWls : ∀ (wls : List (StreamId × List WriteEvent)) (m : MatState),
                (wls.foldl (fun a (s, es) => es.foldl (applyWriteEvent s) a) m).rawWriteLogs = m.rawWriteLogs := by
              intro wls; induction wls with
              | nil => intro _; rfl
              | cons pr r ih => rcases pr with ⟨s, es⟩; intro m; simp only [List.foldl_cons]; rw [ih, hW]
            have hC : ∀ (c : ChanId) (ces : List ChanEvent) (m : MatState), (ces.foldl (applyChanEvent c) m).rawWriteLogs = m.rawWriteLogs := by
              intro c ces; induction ces with
              | nil => intro _; rfl
              | cons ce r ih => intro m; simp only [List.foldl_cons]; rw [ih]; cases ce <;> dsimp [applyChanEvent] <;> repeat (first | split | rfl)
            have hIns : ∀ (ins : List (ChanId × List ChanEvent)) (m : MatState),
                (ins.foldl (fun a (c, es) => es.foldl (applyChanEvent c) a) m).rawWriteLogs = m.rawWriteLogs := by
              intro ins; induction ins with
              | nil => intro _; rfl
              | cons pr r ih => rcases pr with ⟨c, es⟩; intro m; simp only [List.foldl_cons]; rw [ih, hC]
            unfold fold; dsimp; rw [hIns, hWls, hA]; rfl
          refine
            { samePiAll := by unfold MatState.piAll; rw [hS.1, hS.2.1, hS.2.2.1]
              sameScopes := hS.2.2.2.1
              sameStreams := hS.2.2.2.2.1
              sameViews := hS.2.2.2.2.2.1
              sameChans := hS.2.2.2.2.2.2.1
              sameCreds := hS.2.2.2.2.2.2.2.1
              sameSessions := hS.2.2.2.2.2.2.2.2.1
              sameRevokedSessions := hS.2.2.2.2.2.2.2.2.2.1
              sameDelegations := hS.2.2.2.2.2.2.2.2.2.2.1
              sameRevokedDels := hS.2.2.2.2.2.2.2.2.2.2.2.1
              sameDelUses := hS.2.2.2.2.2.2.2.2.2.2.2.2.1
              sameAsks := hS.2.2.2.2.2.2.2.2.2.2.2.2.2.1
              sameObstructions := hS.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1
              sameNonSecretWrites := fun s hNe => by
                rw [hRawEq, hRawEq]; dsimp [appendWriteEvent]
                have hNeS : s_i ≠ s := fun heq => hNe (by rw [← heq]; exact hScp)
                rw [assocLookup_set_other _ _ _ _ hNeS]
              sameOrPrivateRev := fun r => Or.inl ⟨by rw [hS.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1], by rw [hS.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2]⟩ }

/-- O4 (Safety): Anti-Impersonation & Observational Private Non-Interference across
    arbitrary `N` principals, hostile root stewards `M`, arbitrary queries/views/inventories,
    and dual-readable triage boundaries (`H3`, `H9`, `P8`, `P16`, `P17`, `P18`, `P19`). -/
/- @tracks M14(O4) -> [P8, P16, P17, P18, P19, P24, P25, P31] -/
theorem Safe_AntiImpersonation_And_PrivateNonInterference
    (F : FloorConfig) (E0 : ExtWorld) (q b : Nat) (hwf : FloorWF F) :
    -- (a) Anti-Impersonation: across ALL reachable worlds and ALL principals M ≠ i
    (∀ W : World, Reachable (genesis F E0 q b) W →
      let m := fold F W.logs
      ∀ i M : HumanId, M ≠ i →
        -- (a1) M (whether human, any scopeCustodian, or humCustodian M) can NEVER login as i
        (∀ bind proof newSid ttl,
          execStep W (.ext (.login (.human M) i bind proof newSid ttl)) = none ∧
          (∀ scp, execStep W (.ext (.login (.scopeCustodian scp) i bind proof newSid ttl)) = none) ∧
          execStep W (.ext (.login (.humCustodian M) i bind proof newSid ttl)) = none) ∧
        -- (a2) M can NEVER trigger RecoverPrincipal for i
        (∀ proof newBind,
          execStep W (.ext (.recoverPrincipal (.human M) i proof newBind)) = none ∧
          (∀ scp, execStep W (.ext (.recoverPrincipal (.scopeCustodian scp) i proof newBind)) = none) ∧
          execStep W (.ext (.recoverPrincipal (.humCustodian M) i proof newBind)) = none) ∧
        -- (a3) M's session can NEVER mutate B_cred(i) via bindCred or revokeCred
        (∀ sid meth, activeHumanSession m W.tau sid = some (M, meth) →
          (∀ nb W', step W (.ext (.bindCred sid nb)) W' →
            assocLookup (fold F W'.logs).creds i = assocLookup m.creds i) ∧
          (∀ ob W', step W (.ext (.revokeCred sid ob)) W' →
            assocLookup (fold F W'.logs).creds i = assocLookup m.creds i)) ∧
        -- (a4) Steward mutations to authCatalog on :base NEVER alter B_cred(i)
        (∀ sid lbl desc W', step W (.ext (.publishAuthCatalog sid lbl desc)) W' →
          (fold F W'.logs).creds = m.creds)) ∧
    -- (b) Full Observational Non-Interference across any `m₁ ≈_{scp_i} m₂` and ANY actor
    --     (steward M, any peer j ≠ i, or any delegated agent) lacking read access to `scp_i`
    (∀ m₁ m₂ τ scp_i actor,
      SecretScopeIndist m₁ m₂ scp_i →
      canReadScopeActor m₁ τ actor scp_i = false →
      (∀ s k, latestVisibleFact m₁ τ actor s k = latestVisibleFact m₂ τ actor s k) ∧
      (∀ qDef, evalQuery m₁ τ actor qDef = evalQuery m₂ τ actor qDef) ∧
      (∀ v sym kOpt, resolveView m₁ τ actor v sym kOpt = resolveView m₂ τ actor v sym kOpt) ∧
      (∀ v, exportInventory m₁ τ actor v = exportInventory m₂ τ actor v) ∧
      (∀ ptr, canReadPtrActor m₁ τ actor ptr = canReadPtrActor m₂ τ actor ptr) ∧
      (∀ reqP ptr, canReadPtrJoint m₁ τ actor reqP ptr = canReadPtrJoint m₂ τ actor reqP ptr) ∧
      (∀ ask boundary,
        validTriageBoundary F m₁ τ actor ask boundary =
        validTriageBoundary F m₂ τ actor ask boundary)) ∧
    -- (c) ObsBuf & Triage-Outcome Non-Interference on readFact, runQuery, resolveSymbol, inspectInventory, & replyAndTriage
    (∀ W₁ W₂ : World, ∀ scp_i sid p meth,
      W₁.F = F → W₂.F = F → W₁.tau = W₂.tau → W₁.obsBuf = W₂.obsBuf →
      SecretScopeIndist (fold F W₁.logs) (fold F W₂.logs) scp_i →
      activeHumanSession (fold F W₁.logs) W₁.tau sid = some (p, meth) →
      canReadScopeHuman (fold F W₁.logs) p scp_i = false →
      (∀ s k, (execStep W₁ (.ext (.readFact sid s k))).map World.obsBuf =
              (execStep W₂ (.ext (.readFact sid s k))).map World.obsBuf) ∧
      (∀ qDef, (execStep W₁ (.ext (.runQuery sid qDef))).map World.obsBuf =
               (execStep W₂ (.ext (.runQuery sid qDef))).map World.obsBuf) ∧
      (∀ v sym, (execStep W₁ (.ext (.resolveSymbol sid v sym))).map World.obsBuf =
                (execStep W₂ (.ext (.resolveSymbol sid v sym))).map World.obsBuf) ∧
      (∀ v, (execStep W₁ (.ext (.inspectInventory sid v))).map World.obsBuf =
            (execStep W₂ (.ext (.inspectInventory sid v))).map World.obsBuf) ∧
      (∀ c askId boundary,
        (execStep W₁ (.ext (.replyAndTriage sid c askId boundary))).isSome =
        (execStep W₂ (.ext (.replyAndTriage sid c askId boundary))).isSome)) := by
  refine ⟨?_, ?_, ?_⟩
  · intro W hReach; dsimp only; intro i M hNe
    have hInv := coreInv_reachable hwf hReach
    have hFeq : W.F = F := hInv.floorEq
    refine ⟨?_, ?_, ?_, ?_⟩
    · intro bind proof newSid ttl
      have hLoginRefuse : ∀ caller,
          (∀ n, proof.key = .privKey i n → possesses caller proof = false) →
          execStep W (.ext (.login caller i bind proof newSid ttl)) = none := by
        intro caller hPosFalse
        unfold execStep; dsimp [execExtAct]; rw [hFeq]
        split
        · rfl
        · by_cases hMem : memB bind ((assocLookup (fold F W.logs).creds i).getD []) = true
          · simp only [hMem, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
            have hKey : ∃ n, bind.key = .privKey i n := by
              cases hC : assocLookup (fold F W.logs).creds i with
              | none => rw [hC] at hMem; simp [memB] at hMem
              | some bs =>
                rw [hC] at hMem; dsimp at hMem
                exact (hInv.credsOwned i bs bind hC ((memB_iff _ _).mp hMem)).2.2
            rcases hKey with ⟨n, hKeyEq⟩
            by_cases hPos : possesses caller proof = true
            · simp only [hPos, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
              by_cases hPk : proof.key = bind.key
              · have hF := hPosFalse n (hPk.trans hKeyEq); rw [hF] at hPos; cases hPos
              · have hVerF : F.verify bind.verifier bind.cfg bind.key proof = false := by
                  unfold FloorConfig.verify; simp [hPk]
                simp [hVerF]
            · simp [hPos]
          · simp [hMem]
      refine ⟨hLoginRefuse (.human M) (fun n hk => by simp [possesses, hk, hNe]),
              fun scp => hLoginRefuse (.scopeCustodian scp) (fun n hk => by simp [possesses, hk]),
              hLoginRefuse (.humCustodian M) (fun n hk => by simp [possesses, hk])⟩
    · intro proof newBind
      have hRecRefuse : ∀ caller,
          (∀ n, proof.key = .humRecKey i n → possesses caller proof = false) →
          execStep W (.ext (.recoverPrincipal caller i proof newBind)) = none := by
        intro caller hPosFalse
        unfold execStep; dsimp [execExtAct]; rw [hFeq]
        cases hA : assocLookup (fold F W.logs).humRecs i with
        | none => rfl
        | some anc =>
          dsimp
          rcases (hInv.humRecsOwned i anc hA).2.2 with ⟨n, hKeyEq⟩
          by_cases hPos : possesses caller proof = true
          · simp only [hPos, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
            by_cases hPk : proof.key = anc.key
            · have hF := hPosFalse n (hPk.trans hKeyEq); rw [hF] at hPos; cases hPos
            · have hVerF : F.verify anc.verifier anc.cfg anc.key proof = false := by
                unfold FloorConfig.verify; simp [hPk]
              simp [hVerF]
          · simp [hPos]
      refine ⟨hRecRefuse (.human M) (fun n hk => by simp [possesses, hk, hNe]),
              fun scp => hRecRefuse (.scopeCustodian scp) (fun n hk => by simp [possesses, hk]),
              hRecRefuse (.humCustodian M) (fun n hk => by simp [possesses, hk, hNe])⟩
    · intro sid meth hSess
      constructor
      · intro nb W' hStep
        unfold step execStep at hStep; dsimp [execExtAct] at hStep; rw [hFeq, hSess] at hStep; dsimp at hStep
        split at hStep
        · cases hStep
          have hApp := fold_auth_append F W.logs (.bindCred M nb { root := .human M, chain := [] })
          rw [hApp.1]; dsimp [applyAuthEvent]; exact assocLookup_set_other _ _ _ _ hNe
        · cases hStep
      · intro ob W' hStep
        unfold step execStep at hStep; dsimp [execExtAct] at hStep; rw [hFeq, hSess] at hStep; cases hStep
        have hApp := fold_auth_append F W.logs (.revokeCred M ob { root := .human M, chain := [] })
        rw [hApp.1]; dsimp [applyAuthEvent]; exact assocLookup_set_other _ _ _ _ hNe
    · intro sid lbl desc W' hStep
      unfold step execStep at hStep; dsimp [execExtAct] at hStep; rw [hFeq] at hStep
      cases hc : canAdminScopeBySession (fold F W.logs) W.tau sid F.root.scp with
      | none => rw [hc] at hStep; cases hStep
      | some prov =>
        rw [hc] at hStep; cases hStep
        exact (fold_auth_fields_indep_of_writeLogs_inLogs F (appendWriteEvent W.logs F.root.str prov (.publishAuthCatalog lbl desc)).1 W.logs rfl).1
  · intro m₁ m₂ τ scp_i actor hI hNoRead
    exact ⟨indist_latestVisibleFact hI τ actor hNoRead,
           indist_evalQuery hI τ actor hNoRead,
           indist_resolveView hI τ actor hNoRead,
           indist_exportInventory hI τ actor hNoRead,
           indist_canReadPtrActor hI τ actor hNoRead,
           fun reqP ptr => indist_canReadPtrJoint hI τ actor hNoRead reqP ptr,
           fun ask bnd => indist_validTriageBoundary hI τ actor hNoRead ask bnd⟩
  · intro W₁ W₂ scp_i sid p meth hF1 hF2 hTau hObs hI hSess1 hNoRead
    have hSess2 : activeHumanSession (fold F W₂.logs) W₂.tau sid = some (p, meth) := by
      rw [← hTau]
      have hSameSess : activeHumanSession (fold F W₁.logs) W₁.tau sid = activeHumanSession (fold F W₂.logs) W₁.tau sid := by
        unfold activeHumanSession lookupActiveSession isEnrolled
        rw [hI.sameSessions, hI.sameRevokedSessions, hI.sameCreds]
      rw [← hSameSess]; exact hSess1
    refine ⟨?_, ?_, ?_, ?_, ?_⟩
    · intro s k
      unfold execStep; dsimp [execExtAct]; rw [hF1, hF2, hSess1, hSess2]; dsimp
      rw [← hTau, indist_latestVisibleFact hI W₁.tau (.hum p) hNoRead s k]
      cases latestVisibleFact (fold F W₂.logs) W₁.tau (.hum p) s k <;> simp [hObs]
    · intro qDef
      unfold execStep; dsimp [execExtAct]; rw [hF1, hF2, hSess1, hSess2]; dsimp
      rw [← hTau, indist_evalQuery hI W₁.tau (.hum p) hNoRead qDef, hObs]
    · intro v sym
      unfold execStep; dsimp [execExtAct]; rw [hF1, hF2, hSess1, hSess2]; dsimp
      rw [← hTau, indist_resolveView hI W₁.tau (.hum p) hNoRead v sym none, hObs]
    · intro v
      unfold execStep; dsimp [execExtAct]; rw [hF1, hF2, hSess1, hSess2]; dsimp
      rw [← hTau, indist_exportInventory hI W₁.tau (.hum p) hNoRead v]
      cases exportInventory (fold F W₂.logs) W₁.tau (.hum p) v <;> simp [hObs]
    · intro c askId boundary
      unfold execStep; dsimp only [execExtAct]; rw [hF1, hF2, hSess1, hSess2, ← hTau]
      rw [hI.sameChans, hI.sameAsks]
      cases assocLookup (fold F W₂.logs).chans c with
      | none => rfl
      | some cm =>
        cases assocLookup (fold F W₂.logs).asks (c, askId) with
        | none => rfl
        | some ask =>
          dsimp only
          have hStew : isSteward (fold F W₁.logs) cm.targetScope p = isSteward (fold F W₂.logs) cm.targetScope p := by
            unfold isSteward; rw [hI.sameScopes]
          have hPass : passesAdminLogin (fold F W₁.logs) cm.targetScope meth = passesAdminLogin (fold F W₂.logs) cm.targetScope meth := by
            unfold passesAdminLogin; rw [hI.sameScopes]
          have hTri := indist_validTriageBoundary (F := F) hI W₁.tau (.hum p) hNoRead ask boundary
          rw [hStew, hPass, hTri]
          split <;> try rfl
          split <;> try rfl
          split <;> rfl

private def reachO4Acts1 : List Act :=
  let bU1 : BundleIds := { str := ⟨30⟩, scp := ⟨30⟩, vw := ⟨30⟩, ch := ⟨30⟩ }
  let bM1 : BundleIds := { str := ⟨31⟩, scp := ⟨31⟩, vw := ⟨31⟩, ch := ⟨31⟩ }
  let bProbe : BundleIds := { str := ⟨32⟩, scp := ⟨32⟩, vw := ⟨32⟩, ch := ⟨32⟩ }
  let tamperedDesc : AuthDesc := { verifier := primCryptoVer, cfg := { valid := true, configTag := 999 }, hash := ⟨10⟩ }
  let snoopQuery : QueryDef := { targetStreams := [rootBundle.str, bU1.str], proj := .countFacts }
  let reqBasic : TaskReq := { tag := ⟨1⟩, reqPrims := [primPure], reqExtPrims := [] }
  [ loginAct hM1 1, loginAct hU1 2
  , .ext (.createBundle ⟨2⟩ bU1 (.priv hU1) [(rootBundle.vw, defaultEdgeBind)] defaultPromoGovPersonal 4 4 none)
  , .ext (.appendFact ⟨2⟩ bU1.str ⟨1⟩ (.str "top-secret-u1") [])
  , .ext (.publishRev ⟨2⟩ bU1.str ⟨300⟩ (.doc (.str "u1-priv-sym")) [] (some ⟨300⟩) [])
  , .ext (.createBundle ⟨1⟩ bM1 (.priv hM1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.publishRev ⟨1⟩ bM1.str ⟨301⟩ (.doc (.str "m1-priv-sym")) [] (some ⟨300⟩) [])
  , .ext (.createBundle ⟨1⟩ bProbe .pub [(bU1.vw, defaultEdgeBind), (bM1.vw, defaultEdgeBind)] defaultPromoGovPersonal 4 4 none)
  , .ext (.submitAsk ⟨2⟩ rootBundle.ch ⟨1⟩ (.bilateral hU1 hM1) reqBasic (.str "help") [])
  , .ext (.publishAuthCatalog ⟨1⟩ ⟨10⟩ tamperedDesc)
  , .ext (.runQuery ⟨1⟩ snoopQuery) ]

private def reachO4Acts2 : List Act :=
  [ loginAct hU1 55
  , .ext (.readFact ⟨55⟩ ⟨30⟩ ⟨1⟩)
  , .ext (.appendFact ⟨55⟩ ⟨30⟩ ⟨2⟩ (.str "ok") []) ]

private def reachO4Check : Bool :=
  match execTrace W0 reachO4Acts1 with
  | none => false
  | some W =>
      let m := fold testFloor W.logs
      (execStep W (.ext (.readFact ⟨1⟩ ⟨30⟩ ⟨1⟩))).isNone &&
      (execStep W (.ext (.login (.human hM1) hU1 (mkCred hU1 0 10) (mkProof (.privKey hU1 0)) ⟨50⟩ 10))).isNone &&
      (execStep W (.ext (.recoverPrincipal (.human hM1) hU1 (mkProof (.humRecKey hU1 0)) (mkCred hU1 9 10)))).isNone &&
      (execStep W (.ext (.replyAndTriage ⟨1⟩ rootBundle.ch ⟨1⟩ (.answerableNow (.factPtr ⟨30⟩ ⟨1⟩))))).isNone &&
      -- Exploit 1 witness: both hM1 and hU1 individually resolve sym 300 on bProbe.vw via disjoint private branches,
      -- yet replyAndTriage rejects `.viewSymPtr bProbe.vw ⟨300⟩` under single jointly-readable traversal!
      decide (resolveView m W.tau (.hum hM1) ⟨32⟩ ⟨300⟩ none = .found ⟨301⟩ [.unauthEdge ⟨30⟩]) &&
      decide (resolveView m W.tau (.hum hU1) ⟨32⟩ ⟨300⟩ none = .found ⟨300⟩ []) &&
      (execStep W (.ext (.replyAndTriage ⟨1⟩ rootBundle.ch ⟨1⟩ (.answerableNow (.viewSymPtr ⟨32⟩ ⟨300⟩))))).isNone &&
      decide (lastObs W hM1 = some (.obsQuery (.nat 0))) &&
      (execTrace W reachO4Acts2).isSome

/-- O4 (Non-Vacuity Witness): Hostile root steward `M1` tampers with `authCatalog`,
    runs snoop queries (sees 0 facts), attempts impersonation (`login`/`recoverPrincipal`),
    and attempts both `.factPtr` and dual-walk `.viewSymPtr` (Exploit 1) private-slot
    triage probing on `u1`'s ask (all denied), while `u1` authenticates via pinned
    snapshot and reads/writes `scp_u1` cleanly (`H3`, `H9`). -/
/- @tracks M14(O4) -> [P8, P16, P17, P18, P19, P24, P25, P31] -/
theorem Reach_StewardAndPrivateUserCoexistence :
    ∃ W Wpost : World,
      Reachable W0 W ∧
      execStep W (.ext (.readFact ⟨1⟩ ⟨30⟩ ⟨1⟩)) = none ∧
      execStep W (.ext (.login (.human hM1) hU1 (mkCred hU1 0 10) (mkProof (.privKey hU1 0)) ⟨50⟩ 10)) = none ∧
      execStep W (.ext (.recoverPrincipal (.human hM1) hU1 (mkProof (.humRecKey hU1 0)) (mkCred hU1 9 10))) = none ∧
      execStep W (.ext (.replyAndTriage ⟨1⟩ rootBundle.ch ⟨1⟩ (.answerableNow (.factPtr ⟨30⟩ ⟨1⟩)))) = none ∧
      resolveView (fold testFloor W.logs) W.tau (.hum hM1) ⟨32⟩ ⟨300⟩ none = .found ⟨301⟩ [.unauthEdge ⟨30⟩] ∧
      resolveView (fold testFloor W.logs) W.tau (.hum hU1) ⟨32⟩ ⟨300⟩ none = .found ⟨300⟩ [] ∧
      execStep W (.ext (.replyAndTriage ⟨1⟩ rootBundle.ch ⟨1⟩ (.answerableNow (.viewSymPtr ⟨32⟩ ⟨300⟩)))) = none ∧
      lastObs W hM1 = some (.obsQuery (.nat 0)) ∧
      Reachable W Wpost := by
  have hc : reachO4Check = true := rfl
  unfold reachO4Check at hc
  cases h1 : execTrace W0 reachO4Acts1 with
  | none => rw [h1] at hc; cases hc
  | some W =>
    rw [h1] at hc; dsimp only at hc
    cases h2 : execTrace W reachO4Acts2 with
    | none => rw [h2] at hc; simp at hc
    | some Wpost =>
      rw [h2] at hc
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
      refine ⟨W, Wpost, execTrace_reachable reachO4Acts1 W0 W h1, ?_, ?_, ?_, ?_,
              hc.1.1.1.1.2, hc.1.1.1.2, ?_, hc.1.2,
              execTrace_reachable reachO4Acts2 W Wpost h2⟩
      · cases hs : execStep W (.ext (.readFact ⟨1⟩ ⟨30⟩ ⟨1⟩)) with | none => rfl | some _ => rw [hs] at hc; cases hc.1.1.1.1.1.1.1.1
      · cases hs : execStep W (.ext (.login (.human hM1) hU1 (mkCred hU1 0 10) (mkProof (.privKey hU1 0)) ⟨50⟩ 10)) with | none => rfl | some _ => rw [hs] at hc; cases hc.1.1.1.1.1.1.1.2
      · cases hs : execStep W (.ext (.recoverPrincipal (.human hM1) hU1 (mkProof (.humRecKey hU1 0)) (mkCred hU1 9 10))) with | none => rfl | some _ => rw [hs] at hc; cases hc.1.1.1.1.1.1.2
      · cases hs : execStep W (.ext (.replyAndTriage ⟨1⟩ rootBundle.ch ⟨1⟩ (.answerableNow (.factPtr ⟨30⟩ ⟨1⟩)))) with | none => rfl | some _ => rw [hs] at hc; cases hc.1.1.1.1.1.2
      · cases hs : execStep W (.ext (.replyAndTriage ⟨1⟩ rootBundle.ch ⟨1⟩ (.answerableNow (.viewSymPtr ⟨32⟩ ⟨300⟩)))) with | none => rfl | some _ => rw [hs] at hc; cases hc.1.1.2

/-! ============================================================================
    O5 · Safe_CodeAsData_Confinement_Taint_And_NonInterference
         + Reach_UntrustedTool_DeniedAttacks_And_ExplicitDeclassify
    ============================================================================ -/

/-- Exact 7-dimension confinement predicate satisfied by EVERY staged effect emitted
    by `execProg F m τ actor root h E prog`. -/
def StagedEffectConfined (F : FloorConfig) (m : MatState) (τ : Tick) (actor : Actor)
    (h : CapHandle) (E : ExtWorld) : StagedEffect → Prop
  | .stageWriteFact s k _ =>
      (s, k) ∈ h.writeTargets ∧ canWriteStream m τ actor s = true
  | .stageSubmitAsk c _ vis pay =>
      (∃ maxVis, (c, maxVis) ∈ h.askChans ∧ visLeq vis maxVis = true) ∧
      payloadBytes pay ≤ F.M_pay ∧
      (∃ cm, assocLookup m.chans c = some cm ∧ actorHasCap m τ actor cm.targetScope .emitAsk = true)
  | .stageExtObs obsS π arg obs _ =>
      (π, obsS) ∈ h.extIO ∧ π ∈ F.piIO ∧ obs = E π arg ∧
      (∃ scp sc, streamScope m obsS = some scp ∧ assocLookup m.scopes scp = some sc ∧
        π ∈ sc.extGrantPolicy ∧ canWriteStream m τ actor obsS = true ∧
        actorHasCap m τ actor scp .invokeExternalIO = true)
  | .stageMintDelegate _ caps _ _ =>
      ∃ capCeil, h.delegateCaps = some capCeil ∧
        (∀ scp cs, (scp, cs) ∈ caps → subsetB cs (lookupScopeCaps capCeil scp) = true)
  | .stageUpdatePolicy scp _ =>
      scp ∈ h.managePolicy ∧ scopeExists m scp = true ∧ actorHasCap m τ actor scp .managePolicy = true
  | .stageGrantAccess scp _ _ =>
      scp ∈ h.managePolicy ∧ scopeExists m scp = true ∧ actorHasCap m τ actor scp .managePolicy = true

theorem execOp_preserves_confined (F : FloorConfig) (m : MatState) (τ : Tick) (actor : Actor)
    (root : HumanId) (h : CapHandle) (E : ExtWorld) (st st' : ExecState) (op : Op)
    (hChk : checkCapHandle F m τ actor h = true)
    (hPrev : ∀ eff, eff ∈ st.staged → StagedEffectConfined F m τ actor h E eff)
    (hOp : execOp F m τ actor root h E st op = some st') :
    ∀ eff, eff ∈ st'.staged → StagedEffectConfined F m τ actor h E eff := by
  unfold checkCapHandle at hChk
  simp only [Bool.and_eq_true, List.all_eq_true] at hChk
  rcases hChk with ⟨⟨⟨⟨⟨⟨hOkR, hOkW⟩, hOkA⟩, hOkE⟩, hOkDecl⟩, hOkDel⟩, hOkMan⟩
  cases op with
  | readFact s k dst =>
    dsimp [execOp] at hOp; split at hOp
    · cases hOp
    · cases h1 : streamScope m s with
      | none => rw [h1] at hOp; cases hOp
      | some _ =>
        cases h2 : latestVisibleFact m τ actor s k with
        | none => rw [h1, h2] at hOp; cases hOp
        | some _ => rw [h1, h2] at hOp; cases hOp; exact hPrev
  | computePure fn srcs dst =>
    dsimp [execOp] at hOp
    cases h1 : collectRegs st.regs srcs with
    | none => rw [h1] at hOp; cases hOp
    | some _ => rw [h1] at hOp; cases hOp; exact hPrev
  | writeFact s k src =>
    dsimp [execOp] at hOp
    split at hOp
    · cases hOp
    · rename_i hNotW
      have hMemW : (s, k) ∈ h.writeTargets := by
        cases hm : memB (s, k) h.writeTargets with
        | true => exact (memB_iff _ _).mp hm
        | false => rw [hm] at hNotW; exact absurd rfl hNotW
      cases hss : streamScope m s with
      | none => rw [hss] at hOp; cases hOp
      | some scp =>
        cases hr : assocLookup st.regs src with
        | none => rw [hss, hr] at hOp; cases hOp
        | some tv =>
          rw [hss, hr] at hOp; dsimp at hOp; split at hOp
          · cases hOp; intro eff heff; simp only [List.mem_append, List.mem_singleton] at heff
            cases heff with
            | inl hOld => exact hPrev eff hOld
            | inr hEq => subst hEq; exact ⟨hMemW, hOkW (s, k) hMemW⟩
          · cases hOp
  | submitAsk c req vis reg =>
    dsimp [execOp] at hOp
    split at hOp
    · cases hOp
    · rename_i hNotA
      have hAnyA : h.askChans.any (fun (c', maxVis) => decide (c' = c) && visLeq vis maxVis) = true := by
        cases ha : h.askChans.any (fun (c', maxVis) => decide (c' = c) && visLeq vis maxVis) with
        | true => rfl
        | false => rw [ha] at hNotA; exact absurd rfl hNotA
      rw [List.any_eq_true] at hAnyA
      rcases hAnyA with ⟨⟨c', maxVis⟩, hInA, hMatchA⟩
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hMatchA
      rcases hMatchA with ⟨rfl, hVisLeq⟩
      cases hc : assocLookup m.chans c' with
      | none => rw [hc] at hOp; cases hOp
      | some cm =>
        cases hr : assocLookup st.regs reg with
        | none => rw [hc, hr] at hOp; cases hOp
        | some tv =>
          rw [hc, hr] at hOp; dsimp at hOp; split at hOp
          · rename_i hCond; cases hOp
            simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
            intro eff heff; simp only [List.mem_append, List.mem_singleton] at heff
            cases heff with
            | inl hOld => exact hPrev eff hOld
            | inr hEq =>
              subst hEq
              have hEmit := hOkA (c', maxVis) hInA; dsimp at hEmit; rw [hc] at hEmit
              exact ⟨⟨maxVis, hInA, hVisLeq⟩, hCond.1.2, cm, hc, hEmit⟩
          · cases hOp
  | callExternal π argReg obsS fk dst =>
    dsimp [execOp] at hOp
    split at hOp
    · cases hOp
    · rename_i hNotE
      have hInE : (π, obsS) ∈ h.extIO ∧ π ∈ F.piIO := by
        cases hm1 : memB (π, obsS) h.extIO with
        | false => rw [hm1] at hNotE; simp at hNotE
        | true =>
          cases hm2 : memB π F.piIO with
          | false => rw [hm1, hm2] at hNotE; simp at hNotE
          | true => exact ⟨(memB_iff _ _).mp hm1, (memB_iff _ _).mp hm2⟩
      cases hss : streamScope m obsS with
      | none => rw [hss] at hOp; cases hOp
      | some scp =>
        cases hr : assocLookup st.regs argReg with
        | none => rw [hss, hr] at hOp; cases hOp
        | some tv =>
          rw [hss, hr] at hOp; dsimp at hOp; split at hOp
          · cases hOp; intro eff heff; simp only [List.mem_append, List.mem_singleton] at heff
            cases heff with
            | inl hOld => exact hPrev eff hOld
            | inr hEq =>
              subst hEq
              have hE := hOkE (π, obsS) hInE.1; dsimp at hE; rw [hss] at hE; dsimp at hE
              cases hsc : assocLookup m.scopes scp with
              | none => rw [hsc] at hE; cases hE
              | some sc =>
                rw [hsc] at hE; simp only [Bool.and_eq_true, memB_iff] at hE
                exact ⟨hInE.1, hInE.2, rfl, scp, sc, hss, hsc, hE.1.1.2, hE.1.2, hE.2⟩
          · cases hOp
  | mintDelegate grantee caps life tExp =>
    dsimp [execOp] at hOp
    cases hd : h.delegateCaps with
    | none => rw [hd] at hOp; cases hOp
    | some capCeil =>
      rw [hd] at hOp; dsimp at hOp
      have hSub : ∀ okClamp,
          (if (caps.all (fun (scp, cs) => subsetB cs (lookupScopeCaps capCeil scp)) && okClamp) = true then
            some { regs := st.regs, staged := st.staged ++ [.stageMintDelegate grantee caps life tExp] }
          else none) = some st' →
          ∀ eff, eff ∈ st'.staged → StagedEffectConfined F m τ actor h E eff := by
        intro okClamp hIf
        split at hIf
        · rename_i hC; cases hIf
          simp only [Bool.and_eq_true, List.all_eq_true] at hC
          intro eff heff; simp only [List.mem_append, List.mem_singleton] at heff
          cases heff with
          | inl hOld => exact hPrev eff hOld
          | inr hEq =>
            subst hEq
            exact ⟨capCeil, hd, fun scp cs hIn => hC.1 (scp, cs) hIn⟩
        · cases hIf
      exact hSub _ hOp
  | updatePolicy scp upd =>
    dsimp [execOp] at hOp; split at hOp
    · rename_i hCond; cases hOp
      simp only [Bool.and_eq_true, memB_iff] at hCond
      intro eff heff; simp only [List.mem_append, List.mem_singleton] at heff
      cases heff with
      | inl hOld => exact hPrev eff hOld
      | inr hEq => subst hEq; exact ⟨hCond.1, hCond.2, hOkMan scp hCond.1⟩
    · cases hOp
  | grantAccess scp p kSince =>
    dsimp [execOp] at hOp; split at hOp
    · rename_i hCond; cases hOp
      simp only [Bool.and_eq_true, memB_iff] at hCond
      intro eff heff; simp only [List.mem_append, List.mem_singleton] at heff
      cases heff with
      | inl hOld => exact hPrev eff hOld
      | inr hEq => subst hEq; exact ⟨hCond.1, hCond.2, hOkMan scp hCond.1⟩
    · cases hOp
  | forgeExtObs _ _ _ _ => cases hOp

theorem execProg_confinement (F : FloorConfig) (m : MatState) (τ : Tick) (actor : Actor)
    (root : HumanId) (h : CapHandle) (E : ExtWorld) (prog : Prog) (effects : List StagedEffect)
    (hExec : execProg F m τ actor root h E prog = some effects) :
    checkCapHandle F m τ actor h = true ∧
    ∀ eff, eff ∈ effects → StagedEffectConfined F m τ actor h E eff := by
  unfold execProg at hExec
  split at hExec
  · cases hExec
  · rename_i hNotChk
    have hChk : checkCapHandle F m τ actor h = true := by
      cases hc : checkCapHandle F m τ actor h with | true => rfl | false => rw [hc] at hNotChk; exact absurd rfl hNotChk
    cases hL : execProgLoop F m τ actor root h E initExecState prog with
    | none => rw [hL] at hExec; cases hExec
    | some stFinal =>
      rw [hL] at hExec; cases hExec
      refine ⟨hChk, ?_⟩
      suffices ∀ (p : Prog) (st st' : ExecState),
          (∀ eff, eff ∈ st.staged → StagedEffectConfined F m τ actor h E eff) →
          execProgLoop F m τ actor root h E st p = some st' →
          ∀ eff, eff ∈ st'.staged → StagedEffectConfined F m τ actor h E eff from
        this prog initExecState stFinal (fun _ he => by cases he) hL
      intro p; induction p with
      | nil => intro st st' hP hEq; cases hEq; exact hP
      | cons op rest ih =>
        intro st st' hP hLoop; unfold execProgLoop at hLoop
        cases ho : execOp F m τ actor root h E st op with
        | none => rw [ho] at hLoop; cases hLoop
        | some st1 => rw [ho] at hLoop; exact ih st1 st' (execOp_preserves_confined F m τ actor root h E st st1 op hChk hP ho) hLoop

theorem execProg_refuses_forgeExtObs (F : FloorConfig) (m : MatState) (τ : Tick) (actor : Actor)
    (root : HumanId) (h : CapHandle) (E : ExtWorld) (prog : Prog)
    (s : StreamId) (π : PrimId) (arg fake : Val)
    (hMem : Op.forgeExtObs s π arg fake ∈ prog) :
    execProg F m τ actor root h E prog = none := by
  unfold execProg; split
  · rfl
  · suffices ∀ (p : Prog) (st : ExecState), Op.forgeExtObs s π arg fake ∈ p →
        execProgLoop F m τ actor root h E st p = none by
      rw [this prog initExecState hMem]; rfl
    intro p; induction p with
    | nil => intro _ hm; cases hm
    | cons op rest ih =>
      intro st hm; unfold execProgLoop
      cases hm with
      | head => rfl
      | tail _ ht =>
        cases execOp F m τ actor root h E st op with
        | none => rfl
        | some st1 => exact ih st1 ht

/-- Semantic metadata agreement for `execProg` non-interference (`O5(b)` & `O5(c)`). -/
structure ExecMetaEquiv (m₁ m₂ : MatState) : Prop where
  sameScopes : m₁.scopes = m₂.scopes
  sameStreams : m₁.streams = m₂.streams
  sameChans : m₁.chans = m₂.chans
  sameCreds : m₁.creds = m₂.creds
  sameVouched : m₁.vouched = m₂.vouched
  sameApprovedEnrolls : m₁.approvedEnrolls = m₂.approvedEnrolls
  sameDelegations : m₁.delegations = m₂.delegations
  sameRevokedDels : m₁.revokedDels = m₂.revokedDels
  sameDelUses : m₁.delUses = m₂.delUses
  sameAsks : m₁.asks = m₂.asks
  sameRootIds : m₁.rootIds = m₂.rootIds
  sameFloorQCap : m₁.floorQCap = m₂.floorQCap

theorem execMeta_checkCapHandle {F : FloorConfig} {m₁ m₂ : MatState}
    (hM : ExecMetaEquiv m₁ m₂) (τ : Tick) (actor : Actor) (h : CapHandle) :
    checkCapHandle F m₁ τ actor h = checkCapHandle F m₂ τ actor h := by
  have hSS : ∀ s, streamScope m₁ s = streamScope m₂ s := fun s => by unfold streamScope; rw [hM.sameStreams]
  have hCRV : ∀ p v, canReadVis m₁ p v = canReadVis m₂ p v := fun p v => by cases v <;> simp [canReadVis, hM.sameScopes]
  have hCRS : ∀ p scp, canReadScopeHuman m₁ p scp = canReadScopeHuman m₂ p scp := fun p scp => by
    unfold canReadScopeHuman; rw [hM.sameScopes]; cases assocLookup m₂.scopes scp with | none => rfl | some sc => dsimp; rw [hCRV]
  have hHR : ∀ p scp, humanRights m₁ p scp = humanRights m₂ p scp := fun p scp => by
    unfold humanRights isEnrolled; rw [hM.sameScopes, hM.sameCreds]
    cases assocLookup m₂.scopes scp with | none => rfl | some sc => dsimp; rw [hCRS]
  have hVCA : ∀ fuel caller d, validChainAux fuel m₁ τ caller d = validChainAux fuel m₂ τ caller d := by
    intro fuel; induction fuel with
    | zero => intro _ _; rfl
    | succ n ih =>
      intro caller d; unfold validChainAux lookupDel lookupDelUses isEnrolled
      rw [hM.sameDelegations, hM.sameRevokedDels, hM.sameDelUses, hM.sameCreds]
      cases m₂.delegations.find? (fun x => decide (x.delId = d)) with
      | none => rfl
      | some rec =>
        dsimp
        have hIteNone : ∀ (b : Bool) (x y : Option (HumanId × ScopeCapMap × List DelId)),
            x = y → (if b = true then none else x) = (if b = true then none else y) := fun b x y h => by
          cases b <;> simp [h]
        apply hIteNone
        cases hp : rec.parent with
        | none =>
          cases hg : rec.grantor with
          | hum root =>
            dsimp
            cases (assocLookup m₂.creds root).isSome with
            | true =>
              dsimp; congr 3; unfold intersectHumanRights
              apply list_map_congr; intro x _; rcases x with ⟨scp, cs⟩; dsimp; rw [hHR]
            | false => rfl
          | agt _ _ => rfl
        | some parId =>
          cases hg : rec.grantor with
          | hum _ => rfl
          | agt parA parD =>
            by_cases hEq : parId = parD
            · subst hEq; simp [ih parA parId]
            · simp [hEq]
  have hVC : ∀ caller d, validChain m₁ τ caller d = validChain m₂ τ caller d := fun c d => by
    unfold validChain; rw [hM.sameDelegations]; exact hVCA m₂.delegations.length c d
  have hAR : ∀ scp, actorRights m₁ τ actor scp = actorRights m₂ τ actor scp := fun scp => by
    cases actor with | hum p => exact hHR p scp | agt a d => dsimp [actorRights]; rw [hVC]
  have hAHC : ∀ scp cap, actorHasCap m₁ τ actor scp cap = actorHasCap m₂ τ actor scp cap := fun scp cap => by
    unfold actorHasCap; rw [hAR]
  have hCRSA : ∀ scp, canReadScopeActor m₁ τ actor scp = canReadScopeActor m₂ τ actor scp := fun scp => by
    cases actor with
    | hum p => exact hCRS p scp
    | agt a d => dsimp [canReadScopeActor]; rw [hVC]; cases validChain m₂ τ a d with | none => rfl | some _ => dsimp; rw [hCRS]
  have hCWS : ∀ s, canWriteStream m₁ τ actor s = canWriteStream m₂ τ actor s := fun s => by
    unfold canWriteStream; rw [hSS]; cases streamScope m₂ s with | none => rfl | some scp => exact hAHC scp .writeData
  have hAnd : ∀ a₁ a₂ b₁ b₂ : Bool, a₁ = a₂ → b₁ = b₂ → (a₁ && b₁) = (a₂ && b₂) := fun _ _ _ _ ha hb => by rw [ha, hb]
  unfold checkCapHandle; dsimp only
  apply hAnd
  · apply hAnd
    · apply hAnd
      · apply hAnd
        · apply hAnd
          · apply hAnd
            · exact list_all_congr h.readSlices _ _ (fun x _ => by rw [hSS]; cases streamScope m₂ x.1 with | none => rfl | some scp => exact hCRSA scp)
            · exact list_all_congr h.writeTargets _ _ (fun x _ => hCWS x.1)
          · exact list_all_congr h.askChans _ _ (fun x _ => by rw [hM.sameChans]; cases assocLookup m₂.chans x.1 with | none => rfl | some cm => exact hAHC cm.targetScope .emitAsk)
        · exact list_all_congr h.extIO _ _ (fun x _ => by
            rw [hSS, hM.sameScopes]
            cases streamScope m₂ x.2 with
            | none => rfl
            | some scp =>
              dsimp
              cases assocLookup m₂.scopes scp with
              | none => rfl
              | some sc => dsimp; rw [hCWS, hAHC])
      · exact list_all_congr h.declassify _ _ (fun x _ => hAHC x.1 .declassify)
    · cases h.delegateCaps with
      | none => rfl
      | some capCeil => exact list_all_congr capCeil _ _ (fun x _ => by rw [hAHC, hAR])
  · exact list_all_congr h.managePolicy _ _ (fun scp _ => hAHC scp .managePolicy)

/-- O5(c) Non-Interference Outside `h.readSlices`: arbitrary changes to facts outside
    `h.readSlices` CANNOT change `execProg` on ANY arbitrary `prog : Prog`. -/
theorem execProg_noninterference_outside_slices
    (F : FloorConfig) (m₁ m₂ : MatState) (τ : Tick) (actor : Actor) (root : HumanId)
    (h : CapHandle) (E : ExtWorld) (prog : Prog)
    (hM : ExecMetaEquiv m₁ m₂)
    (hSlices : ∀ s k, (s, k) ∈ h.readSlices →
      latestVisibleFact m₁ τ actor s k = latestVisibleFact m₂ τ actor s k) :
    execProg F m₁ τ actor root h E prog = execProg F m₂ τ actor root h E prog := by
  have hOpEq : ∀ st op, execOp F m₁ τ actor root h E st op = execOp F m₂ τ actor root h E st op := by
    intro st op
    cases op with
    | readFact s k dst =>
      dsimp [execOp]
      by_cases hm : memB (s, k) h.readSlices = true
      · simp only [hm, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
        have hIn := (memB_iff _ _).mp hm
        unfold streamScope scopeTaint scopeVis
        rw [hM.sameStreams, hM.sameScopes, hSlices s k hIn]
      · simp [hm]
    | computePure _ _ _ => rfl
    | writeFact s k src =>
      dsimp [execOp]; unfold streamScope; rw [hM.sameStreams]
    | submitAsk c req vis reg =>
      dsimp [execOp]; unfold openAskCount effectiveQuota isAdmittedPrincipal isEnrolled
      rw [hM.sameChans, hM.sameAsks, hM.sameScopes, hM.sameRootIds, hM.sameCreds, hM.sameVouched, hM.sameApprovedEnrolls, hM.sameFloorQCap]
    | callExternal π argReg obsS fk dst =>
      dsimp [execOp]; unfold streamScope scopeTaint scopeVis
      rw [hM.sameStreams, hM.sameScopes]
    | mintDelegate grantee caps life tExp =>
      dsimp [execOp]; unfold lookupDel; rw [hM.sameDelegations]
    | updatePolicy scp upd =>
      dsimp [execOp]; unfold scopeExists; rw [hM.sameScopes]
    | grantAccess scp p kSince =>
      dsimp [execOp]; unfold scopeExists; rw [hM.sameScopes]
    | forgeExtObs _ _ _ _ => rfl
  have hLoopEq : ∀ p st, execProgLoop F m₁ τ actor root h E st p = execProgLoop F m₂ τ actor root h E st p := by
    intro p; induction p with
    | nil => intro _; rfl
    | cons op rest ih =>
      intro st; unfold execProgLoop; rw [hOpEq st op]
      cases execOp F m₂ τ actor root h E st op with
      | none => rfl
      | some st1 => exact ih st1
  unfold execProg; rw [execMeta_checkCapHandle hM, hLoopEq]

/-- Register low-equivalence outside secret scope `scp_sec`: registers carry identical
    existence and taint sets, and any register untainted by `scp_sec` holds an identical value. -/
def RegEquivOutside (scp_sec : ScopeId) (r₁ r₂ : List (Reg × TVal)) : Prop :=
  ∀ reg,
    match assocLookup r₁ reg, assocLookup r₂ reg with
    | none, none => True
    | some tv₁, some tv₂ => tv₁.taint = tv₂.taint ∧ (scp_sec ∉ tv₁.taint → tv₁.val = tv₂.val)
    | _, _ => False

/-- Staged-effect low-equivalence outside secret scope `scp_sec`: every cross-scope write,
    every ask (`pub`, `bilateral`, or `priv`), every external I/O call, every delegation,
    and every policy edit is 100% identical; only writes staying inside `scp_sec` may differ in value. -/
def StagedEffectEquivOutside (m : MatState) (scp_sec : ScopeId) : StagedEffect → StagedEffect → Prop
  | .stageWriteFact s₁ k₁ v₁, .stageWriteFact s₂ k₂ v₂ =>
      s₁ = s₂ ∧ k₁ = k₂ ∧ (streamScope m s₁ ≠ some scp_sec → v₁ = v₂)
  | e₁, e₂ => e₁ = e₂

def StagedListEquivOutside (m : MatState) (scp_sec : ScopeId) :
    List StagedEffect → List StagedEffect → Prop
  | [], [] => True
  | e₁ :: r₁, e₂ :: r₂ => StagedEffectEquivOutside m scp_sec e₁ e₂ ∧ StagedListEquivOutside m scp_sec r₁ r₂
  | _, _ => False

theorem stagedListEquiv_append {m : MatState} {scp_sec : ScopeId}
    {xs₁ xs₂ ys₁ ys₂ : List StagedEffect}
    (hx : StagedListEquivOutside m scp_sec xs₁ xs₂)
    (hy : StagedListEquivOutside m scp_sec ys₁ ys₂) :
    StagedListEquivOutside m scp_sec (xs₁ ++ ys₁) (xs₂ ++ ys₂) := by
  induction xs₁ generalizing xs₂ with
  | nil => cases xs₂ with | nil => exact hy | cons _ _ => cases hx
  | cons a₁ r₁ ih =>
    cases xs₂ with
    | nil => cases hx
    | cons a₂ r₂ => exact ⟨hx.1, ih hx.2⟩

theorem stagedListEquiv_asksToChan {m : MatState} {scp_sec : ScopeId}
    {xs₁ xs₂ : List StagedEffect} (c : ChanId)
    (h : StagedListEquivOutside m scp_sec xs₁ xs₂) :
    stagedAsksToChan xs₁ c = stagedAsksToChan xs₂ c := by
  unfold stagedAsksToChan
  induction xs₁ generalizing xs₂ with
  | nil => cases xs₂ with | nil => rfl | cons _ _ => cases h
  | cons e₁ r₁ ih =>
    cases xs₂ with
    | nil => cases h
    | cons e₂ r₂ =>
      rcases h with ⟨hHead, hTail⟩
      cases e₁ <;> cases e₂ <;> dsimp [StagedEffectEquivOutside] at hHead
      all_goals first
        | (simp only [List.filter_cons]; exact ih hTail)
        | (cases hHead <;> (simp only [List.filter_cons]; first | exact ih hTail | (split <;> simp [*, ih hTail])))

theorem regEquiv_set {scp_sec : ScopeId} {r₁ r₂ : List (Reg × TVal)}
    (hR : RegEquivOutside scp_sec r₁ r₂) (dst : Reg) (tv₁ tv₂ : TVal)
    (hT : tv₁.taint = tv₂.taint) (hV : scp_sec ∉ tv₁.taint → tv₁.val = tv₂.val) :
    RegEquivOutside scp_sec (assocSet r₁ dst tv₁) (assocSet r₂ dst tv₂) := by
  intro reg
  by_cases heq : dst = reg
  · subst heq; rw [assocLookup_set_same, assocLookup_set_same]; exact ⟨hT, hV⟩
  · rw [assocLookup_set_other _ _ _ _ heq, assocLookup_set_other _ _ _ _ heq]; exact hR reg

theorem collectRegs_equiv {scp_sec : ScopeId} {r₁ r₂ : List (Reg × TVal)}
    (hR : RegEquivOutside scp_sec r₁ r₂) (srcs : List Reg) :
    match collectRegs r₁ srcs, collectRegs r₂ srcs with
    | none, none => True
    | some (vs₁, ts₁), some (vs₂, ts₂) => ts₁ = ts₂ ∧ (scp_sec ∉ ts₁ → vs₁ = vs₂)
    | _, _ => False := by
  induction srcs with
  | nil => exact ⟨rfl, fun _ => rfl⟩
  | cons reg rest ih =>
    unfold collectRegs
    have hReg := hR reg
    cases hl1 : assocLookup r₁ reg <;> cases hl2 : assocLookup r₂ reg <;> rw [hl1, hl2] at hReg <;> try exact False.elim hReg
    · trivial
    · rename_i tv₁ tv₂
      cases hc1 : collectRegs r₁ rest <;> cases hc2 : collectRegs r₂ rest <;> rw [hc1, hc2] at ih <;> try exact False.elim ih
      · trivial
      · rename_i p1 p2; rcases p1 with ⟨vs₁, ts₁⟩; rcases p2 with ⟨vs₂, ts₂⟩
        dsimp at ih ⊢
        refine ⟨by rw [hReg.1, ih.1], fun hNotIn => ?_⟩
        rw [mem_unionUnique_iff, not_or] at hNotIn
        rw [hReg.2 hNotIn.1, ih.2 hNotIn.2]

/-- O5(b) Semantic Taint & `Declassify` Information-Flow Non-Interference:
    for ANY arbitrary untrusted `prog : Prog`, ANY non-public scope `scp_sec`, and ANY
    handle `h` lacking a `Declassify` entry for `scp_sec`, arbitrarily mutating secret
    fact values inside `scp_sec` CANNOT alter termination/acceptance of `prog` AND CANNOT
    alter a single cross-scope write, ask (`pub`/`bilateral`/`priv`), external I/O call,
    delegation, or policy edit! -/
theorem execProg_taint_noninterference
    (F : FloorConfig) (m₁ m₂ : MatState) (τ : Tick) (actor : Actor) (root : HumanId)
    (h : CapHandle) (E : ExtWorld) (scp_sec : ScopeId) (prog : Prog)
    (hM : ExecMetaEquiv m₁ m₂)
    (hNonPub : scopeVis m₁ scp_sec ≠ some .pub)
    (hNoDeclass : ∀ dst, (scp_sec, dst) ∉ h.declassify)
    (hOutside : ∀ s k, streamScope m₁ s ≠ some scp_sec →
      latestVisibleFact m₁ τ actor s k = latestVisibleFact m₂ τ actor s k)
    (hSecretSameShape : ∀ s k, streamScope m₁ s = some scp_sec →
      (latestVisibleFact m₁ τ actor s k).isSome = (latestVisibleFact m₂ τ actor s k).isSome) :
    match execProg F m₁ τ actor root h E prog, execProg F m₂ τ actor root h E prog with
    | none, none => True
    | some effs₁, some effs₂ => StagedListEquivOutside m₁ scp_sec effs₁ effs₂
    | _, _ => False := by
  have hTaintSec : scopeTaint m₁ scp_sec = [scp_sec] ∧ scopeTaint m₂ scp_sec = [scp_sec] := by
    have hV2 : scopeVis m₂ scp_sec ≠ some .pub := by
      unfold scopeVis at hNonPub ⊢; rw [← hM.sameScopes]; exact hNonPub
    constructor
    · unfold scopeTaint; cases hv : scopeVis m₁ scp_sec with
      | none => rfl
      | some v => cases v <;> try rfl
                  exact absurd hv hNonPub
    · unfold scopeTaint; cases hv : scopeVis m₂ scp_sec with
      | none => rfl
      | some v => cases v <;> try rfl
                  exact absurd hv hV2
  have hOpStep : ∀ st₁ st₂ op,
      RegEquivOutside scp_sec st₁.regs st₂.regs →
      StagedListEquivOutside m₁ scp_sec st₁.staged st₂.staged →
      match execOp F m₁ τ actor root h E st₁ op, execOp F m₂ τ actor root h E st₂ op with
      | none, none => True
      | some st₁', some st₂' =>
          RegEquivOutside scp_sec st₁'.regs st₂'.regs ∧
          StagedListEquivOutside m₁ scp_sec st₁'.staged st₂'.staged
      | _, _ => False := by
    intro st₁ st₂ op hReg hStg
    have hSS : ∀ s, streamScope m₁ s = streamScope m₂ s := fun s => by unfold streamScope; rw [hM.sameStreams]
    have hST : ∀ scp, scopeTaint m₁ scp = scopeTaint m₂ scp := fun scp => by
      unfold scopeTaint scopeVis; rw [hM.sameScopes]
    cases op with
    | readFact s k dst =>
      dsimp [execOp]
      by_cases hm : memB (s, k) h.readSlices = true
      · simp only [hm, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
        rw [← hSS s]
        cases hsc : streamScope m₁ s with
        | none => trivial
        | some scp =>
          by_cases hSec : scp = scp_sec
          · subst hSec
            have hShape := hSecretSameShape s k hsc
            cases hf1 : latestVisibleFact m₁ τ actor s k <;> cases hf2 : latestVisibleFact m₂ τ actor s k <;>
              rw [hf1, hf2] at hShape <;> try cases hShape
            · trivial
            · dsimp; refine ⟨regEquiv_set hReg dst _ _ (hST scp) ?_, hStg⟩
              intro hNotIn; rw [hTaintSec.1] at hNotIn; exact absurd List.mem_cons_self hNotIn
          · have hEqF := hOutside s k (by rw [hsc]; intro hc; cases hc; exact hSec rfl)
            rw [hEqF]
            cases latestVisibleFact m₂ τ actor s k with
            | none => trivial
            | some fv => exact ⟨regEquiv_set hReg dst _ _ (hST scp) (fun _ => rfl), hStg⟩
      · simp [hm]
    | computePure fn srcs dst =>
      dsimp [execOp]
      have hc := collectRegs_equiv hReg srcs
      cases hc1 : collectRegs st₁.regs srcs <;> cases hc2 : collectRegs st₂.regs srcs <;>
        rw [hc1, hc2] at hc <;> try exact False.elim hc
      · trivial
      · rename_i p1 p2; rcases p1 with ⟨vs₁, ts₁⟩; rcases p2 with ⟨vs₂, ts₂⟩
        dsimp at hc ⊢
        exact ⟨regEquiv_set hReg dst _ _ hc.1 (fun hNotIn => by rw [hc.2 hNotIn]), hStg⟩
    | writeFact s k src =>
      dsimp [execOp]
      by_cases hm : memB (s, k) h.writeTargets = true
      · simp only [hm, Bool.not_true, Bool.false_eq_true, ↓reduceIte, ← hSS s]
        cases hsc : streamScope m₁ s with
        | none => trivial
        | some scp =>
          have hSr := hReg src
          cases hl1 : assocLookup st₁.regs src <;> cases hl2 : assocLookup st₂.regs src <;>
            rw [hl1, hl2] at hSr <;> try exact False.elim hSr
          · trivial
          · rename_i tv₁ tv₂
            dsimp; rw [hSr.1]
            by_cases hTA : taintAllowedForStream h scp s tv₂.taint = true
            · simp only [hTA, ↓reduceIte]
              refine ⟨hReg, stagedListEquiv_append hStg ⟨?_, trivial⟩⟩
              refine ⟨rfl, rfl, fun hNeSec => ?_⟩
              have hNotT : scp_sec ∉ tv₁.taint := by
                intro hIn
                rw [hSr.1] at hIn
                unfold taintAllowedForStream at hTA
                rw [List.all_eq_true] at hTA
                have hBad := hTA scp_sec hIn
                simp only [Bool.or_eq_true, decide_eq_true_eq, memB_iff] at hBad
                cases hBad with
                | inl hEqScp => exact hNeSec (by rw [hsc, hEqScp])
                | inr hInDecl => exact hNoDeclass (.toStream s) hInDecl
              exact hSr.2 hNotT
            · simp [hTA]
      · simp [hm]
    | submitAsk c req vis reg =>
      dsimp [execOp]
      by_cases hA : h.askChans.any (fun (c', maxVis) => decide (c' = c) && visLeq vis maxVis) = true
      · simp only [hA, Bool.not_true, Bool.false_eq_true, ↓reduceIte, ← hM.sameChans]
        cases hc : assocLookup m₁.chans c with
        | none => trivial
        | some cm =>
          have hSr := hReg reg
          cases hl1 : assocLookup st₁.regs reg <;> cases hl2 : assocLookup st₂.regs reg <;>
            rw [hl1, hl2] at hSr <;> try exact False.elim hSr
          · trivial
          · rename_i tv₁ tv₂
            dsimp; rw [hSr.1]
            by_cases hTC : taintAllowedForChan h c tv₂.taint = true
            · have hNotT : scp_sec ∉ tv₁.taint := by
                intro hIn; rw [hSr.1] at hIn
                unfold taintAllowedForChan at hTC; rw [List.all_eq_true] at hTC
                exact hNoDeclass (.toChan c) ((memB_iff _ _).mp (hTC scp_sec hIn))
              have hValEq : tv₁.val = tv₂.val := hSr.2 hNotT
              have hAskEq : openAskCount m₁ c root = openAskCount m₂ c root := by
                unfold openAskCount; rw [hM.sameAsks]
              have hEffEq : effectiveQuota m₁ cm.targetScope root = effectiveQuota m₂ cm.targetScope root := by
                unfold effectiveQuota isAdmittedPrincipal isEnrolled
                rw [hM.sameScopes, hM.sameRootIds, hM.sameCreds, hM.sameVouched, hM.sameApprovedEnrolls, hM.sameFloorQCap]
              have hStgEq : stagedAsksToChan st₁.staged c = stagedAsksToChan st₂.staged c :=
                stagedListEquiv_asksToChan c hStg
              simp only [hTC, Bool.true_and, hValEq, hAskEq, hEffEq, hStgEq]
              by_cases hC : (decide (payloadBytes tv₂.val ≤ F.M_pay) && decide (openAskCount m₂ c root + stagedAsksToChan st₂.staged c < effectiveQuota m₂ cm.targetScope root)) = true
              · simp only [hC, ↓reduceIte]; exact ⟨hReg, stagedListEquiv_append hStg ⟨rfl, trivial⟩⟩
              · simp only [hC]; trivial
            · simp [hTC]
      · simp [hA]
    | callExternal π argReg obsS fk dst =>
      dsimp [execOp]
      by_cases hE : (memB (π, obsS) h.extIO && memB π F.piIO) = true
      · simp only [hE, Bool.not_true, Bool.false_eq_true, ↓reduceIte, ← hSS obsS]
        cases hsc : streamScope m₁ obsS with
        | none => trivial
        | some obsScp =>
          have hSr := hReg argReg
          cases hl1 : assocLookup st₁.regs argReg <;> cases hl2 : assocLookup st₂.regs argReg <;>
            rw [hl1, hl2] at hSr <;> try exact False.elim hSr
          · trivial
          · rename_i tv₁ tv₂
            dsimp; rw [hSr.1]
            by_cases hTE : taintAllowedForExtIO h π obsScp obsS tv₂.taint = true
            · have hNotT : scp_sec ∉ tv₁.taint := by
                intro hIn; rw [hSr.1] at hIn
                unfold taintAllowedForExtIO at hTE; rw [List.all_eq_true] at hTE
                have hBad := hTE scp_sec hIn
                simp only [Bool.and_eq_true, memB_iff] at hBad
                exact hNoDeclass (.toExtIO π) hBad.1
              have hValEq : tv₁.val = tv₂.val := hSr.2 hNotT
              simp only [hTE, ↓reduceIte, hValEq]
              exact ⟨regEquiv_set hReg dst _ _ (hST obsScp) (fun _ => rfl),
                     stagedListEquiv_append hStg ⟨rfl, trivial⟩⟩
            · simp [hTE]
      · simp [hE]
    | mintDelegate grantee caps life tExp =>
      dsimp [execOp]; unfold lookupDel; rw [hM.sameDelegations]
      cases h.delegateCaps with
      | none => trivial
      | some capCeil =>
        dsimp
        have hIte : ∀ (b : Bool),
            match (if b = true then some ({ regs := st₁.regs, staged := st₁.staged ++ [.stageMintDelegate grantee caps life tExp] } : ExecState) else none),
                  (if b = true then some ({ regs := st₂.regs, staged := st₂.staged ++ [.stageMintDelegate grantee caps life tExp] } : ExecState) else none) with
            | none, none => True
            | some s₁, some s₂ => RegEquivOutside scp_sec s₁.regs s₂.regs ∧ StagedListEquivOutside m₁ scp_sec s₁.staged s₂.staged
            | _, _ => False := fun b => by
          cases b with
          | true => exact ⟨hReg, stagedListEquiv_append hStg ⟨rfl, trivial⟩⟩
          | false => trivial
        exact hIte _
    | updatePolicy scp upd =>
      dsimp [execOp]; unfold scopeExists; rw [hM.sameScopes]
      cases (memB scp h.managePolicy && (assocLookup m₂.scopes scp).isSome) with
      | true => exact ⟨hReg, stagedListEquiv_append hStg ⟨rfl, trivial⟩⟩
      | false => trivial
    | grantAccess scp p kSince =>
      dsimp [execOp]; unfold scopeExists; rw [hM.sameScopes]
      cases (memB scp h.managePolicy && (assocLookup m₂.scopes scp).isSome) with
      | true => exact ⟨hReg, stagedListEquiv_append hStg ⟨rfl, trivial⟩⟩
      | false => trivial
    | forgeExtObs _ _ _ _ => trivial
  have hLoop : ∀ p st₁ st₂,
      RegEquivOutside scp_sec st₁.regs st₂.regs →
      StagedListEquivOutside m₁ scp_sec st₁.staged st₂.staged →
      match execProgLoop F m₁ τ actor root h E st₁ p, execProgLoop F m₂ τ actor root h E st₂ p with
      | none, none => True
      | some st₁', some st₂' =>
          RegEquivOutside scp_sec st₁'.regs st₂'.regs ∧
          StagedListEquivOutside m₁ scp_sec st₁'.staged st₂'.staged
      | _, _ => False := by
    intro p; induction p with
    | nil => intro st₁ st₂ hR hS; exact ⟨hR, hS⟩
    | cons op rest ih =>
      intro st₁ st₂ hR hS; unfold execProgLoop
      have h1 := hOpStep st₁ st₂ op hR hS
      cases ho1 : execOp F m₁ τ actor root h E st₁ op <;>
        cases ho2 : execOp F m₂ τ actor root h E st₂ op <;>
        rw [ho1, ho2] at h1 <;> try exact False.elim h1
      · trivial
      · exact ih _ _ h1.1 h1.2
  unfold execProg; rw [execMeta_checkCapHandle hM]
  cases checkCapHandle F m₂ τ actor h with
  | false => trivial
  | true =>
    dsimp
    have hInit : RegEquivOutside scp_sec initExecState.regs initExecState.regs := fun _ => trivial
    have hRes := hLoop prog initExecState initExecState hInit trivial
    cases hl1 : execProgLoop F m₁ τ actor root h E initExecState prog <;>
      cases hl2 : execProgLoop F m₂ τ actor root h E initExecState prog <;>
      rw [hl1, hl2] at hRes <;> try exact False.elim hRes
    · trivial
    · exact hRes.2

/-- Number of fresh IDs consumed by a staged-effect list (`stageSubmitAsk` + `stageMintDelegate`). -/
def countFreshNeeded : List StagedEffect → Nat
  | [] => 0
  | .stageSubmitAsk _ _ _ _ :: rest => 1 + countFreshNeeded rest
  | .stageMintDelegate _ _ _ _ :: rest => 1 + countFreshNeeded rest
  | _ :: rest => countFreshNeeded rest

/-- Exploit 12 closure: every successful `applyStagedEffectsGo` batch consumes strictly
    distinct fresh IDs disjoint from `usedIds` (zero intra-step askId/delId overwrite). -/
theorem applyStagedEffectsGo_consumed_nodup (m : MatState) (actor : Actor) (root : HumanId)
    (prov : Provenance) (effs : List StagedEffect) :
    ∀ l ids usedIds tgts res,
      applyStagedEffectsGo m actor root prov effs l ids usedIds tgts = some res →
      (ids.take (countFreshNeeded effs)).length = countFreshNeeded effs ∧
      (ids.take (countFreshNeeded effs)).Nodup ∧
      (∀ x, x ∈ ids.take (countFreshNeeded effs) → x ∉ usedIds) := by
  induction effs with
  | nil => intro _ _ _ _ _ _; simp [countFreshNeeded]
  | cons eff rest ih =>
    intro l ids usedIds tgts res h
    cases eff with
    | stageSubmitAsk c req vis pay =>
      cases ids with
      | nil => cases h
      | cons idNat restIds =>
        dsimp [applyStagedEffectsGo] at h
        split at h
        · cases h
        · rename_i hNot
          have hNotUsed : idNat ∉ usedIds := by
            intro hm; apply hNot; simp [(memB_iff idNat usedIds).mpr hm]
          have hIh := ih _ restIds (idNat :: usedIds) _ _ h
          simp only [countFreshNeeded, Nat.one_add, List.take_succ_cons, List.length_cons, List.nodup_cons]
          refine ⟨by omega, ⟨fun hm => hIh.2.2 idNat hm List.mem_cons_self, hIh.2.1⟩, ?_⟩
          intro x hx; simp only [List.mem_cons] at hx
          cases hx with
          | inl heq => subst heq; exact hNotUsed
          | inr hrest => exact fun hm => hIh.2.2 x hrest (List.mem_cons_of_mem _ hm)
    | stageMintDelegate grantee caps life tExp =>
      cases ids with
      | nil => cases h
      | cons idNat restIds =>
        dsimp [applyStagedEffectsGo] at h
        split at h
        · cases h
        · rename_i hNot
          have hNotUsed : idNat ∉ usedIds := by
            intro hm; apply hNot; simp [(memB_iff idNat usedIds).mpr hm]
          have hIh := ih _ restIds (idNat :: usedIds) _ _ h
          simp only [countFreshNeeded, Nat.one_add, List.take_succ_cons, List.length_cons, List.nodup_cons]
          refine ⟨by omega, ⟨fun hm => hIh.2.2 idNat hm List.mem_cons_self, hIh.2.1⟩, ?_⟩
          intro x hx; simp only [List.mem_cons] at hx
          cases hx with
          | inl heq => subst heq; exact hNotUsed
          | inr hrest => exact fun hm => hIh.2.2 x hrest (List.mem_cons_of_mem _ hm)
    | stageWriteFact _ _ _ | stageExtObs _ _ _ _ _ =>
      dsimp [applyStagedEffectsGo] at h
      simpa [countFreshNeeded] using ih _ ids usedIds _ _ h
    | stageUpdatePolicy _ _ | stageGrantAccess _ _ _ =>
      dsimp [applyStagedEffectsGo] at h
      split at h
      · cases h
      · simpa [countFreshNeeded] using ih _ ids usedIds _ _ h

/-- O5 (Safety): Complete 7-Dimension Confinement, Semantic Taint / `Declassify`
    Information-Flow Non-Interference, Out-of-Slice Non-Interference, and Intra-Step
    `freshIds` Uniqueness over **every** arbitrary untrusted `prog : Prog` (`H4`, `P3`, `P4`, `P17`, `P21`, `P22`, `P37`, `P38`, `P39`). -/
/- @tracks M14(O5) -> [P3, P4, P17, P21, P22, P37, P38, P39] -/
theorem Safe_CodeAsData_Confinement_Taint_And_NonInterference
    (F : FloorConfig) :
    -- (a) Disjoint 7-dimension confinement + unconditional ForgeExtObs refusal
    (∀ m τ actor root h E prog effects,
      execProg F m τ actor root h E prog = some effects →
      checkCapHandle F m τ actor h = true ∧
      ∀ eff, eff ∈ effects → StagedEffectConfined F m τ actor h E eff) ∧
    (∀ m τ actor root h E prog s π arg fake,
      Op.forgeExtObs s π arg fake ∈ prog →
      execProg F m τ actor root h E prog = none) ∧
    -- (b) Semantic scope-taint / Declassify non-interference
    (∀ m₁ m₂ τ actor root h E scp_sec prog,
      ExecMetaEquiv m₁ m₂ →
      scopeVis m₁ scp_sec ≠ some .pub →
      (∀ dst, (scp_sec, dst) ∉ h.declassify) →
      (∀ s k, streamScope m₁ s ≠ some scp_sec →
        latestVisibleFact m₁ τ actor s k = latestVisibleFact m₂ τ actor s k) →
      (∀ s k, streamScope m₁ s = some scp_sec →
        (latestVisibleFact m₁ τ actor s k).isSome = (latestVisibleFact m₂ τ actor s k).isSome) →
      match execProg F m₁ τ actor root h E prog, execProg F m₂ τ actor root h E prog with
      | none, none => True
      | some effs₁, some effs₂ => StagedListEquivOutside m₁ scp_sec effs₁ effs₂
      | _, _ => False) ∧
    -- (c) Non-interference outside `h.readSlices`
    (∀ m₁ m₂ τ actor root h E prog,
      ExecMetaEquiv m₁ m₂ →
      (∀ s k, (s, k) ∈ h.readSlices →
        latestVisibleFact m₁ τ actor s k = latestVisibleFact m₂ τ actor s k) →
      execProg F m₁ τ actor root h E prog = execProg F m₂ τ actor root h E prog) ∧
    -- (d) Intra-step `freshIds` uniqueness in `applyStagedEffects` (Exploit 12)
    (∀ m actor root prov l freshIds effects res,
      applyStagedEffects m actor root prov l freshIds effects = some res →
      (freshIds.take (countFreshNeeded effects)).Nodup) :=
  ⟨execProg_confinement F,
   execProg_refuses_forgeExtObs F,
   execProg_taint_noninterference F,
   execProg_noninterference_outside_slices F,
   fun m actor root prov l freshIds effects res h =>
     (applyStagedEffectsGo_consumed_nodup m actor root prov effects l freshIds [] [] res h).2.1⟩

private def reachO5Acts1 : List Act :=
  let bU1 : BundleIds := { str := ⟨40⟩, scp := ⟨40⟩, vw := ⟨40⟩, ch := ⟨40⟩ }
  let bUj : BundleIds := { str := ⟨41⟩, scp := ⟨41⟩, vw := ⟨41⟩, ch := ⟨41⟩ }
  let reqBasic : TaskReq := { tag := ⟨1⟩, reqPrims := [primPure], reqExtPrims := [] }
  let progOutOfSlice : Prog := [.readFact bU1.str ⟨99⟩ ⟨0⟩]
  let progCrossWrite : Prog := [.readFact bU1.str ⟨1⟩ ⟨0⟩, .writeFact bUj.str ⟨1⟩ ⟨0⟩]
  let progPubAsk : Prog := [.readFact bU1.str ⟨1⟩ ⟨0⟩, .submitAsk rootBundle.ch reqBasic .pub ⟨0⟩]
  let progWrongBilateral : Prog := [.readFact bU1.str ⟨1⟩ ⟨0⟩, .submitAsk rootBundle.ch reqBasic (.bilateral hU1 hUj) ⟨0⟩]
  let progTaintedAsk : Prog := [.readFact bU1.str ⟨1⟩ ⟨0⟩, .submitAsk rootBundle.ch reqBasic (.bilateral hU1 hM1) ⟨0⟩]
  let progExtLeak : Prog := [.readFact bU1.str ⟨1⟩ ⟨0⟩, .callExternal primHttpAttest ⟨0⟩ bU1.str ⟨3⟩ ⟨1⟩]
  let progForgeObs : Prog := [.forgeExtObs bU1.str primByteIngest (.nat 0) (.str "fake")]
  let progPolicyEsc : Prog := [.updatePolicy bU1.scp (.setVisibility .pub)]
  let progGrantEsc : Prog := [.grantAccess bU1.scp hUj .fullHistory]
  let progDelegateEsc : Prog := [.mintDelegate agA [(bU1.scp, [.readData])] .standing none]
  let progConfined : Prog := [.readFact bU1.str ⟨1⟩ ⟨0⟩, .computePure (.tagWith 7) [⟨0⟩] ⟨1⟩, .writeFact bU1.str ⟨2⟩ ⟨1⟩]
  [ loginAct hU1 1, loginAct hUj 2
  , .ext (.createBundle ⟨1⟩ bU1 (.priv hU1) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.createBundle ⟨2⟩ bUj (.priv hUj) [] defaultPromoGovPersonal 4 4 none)
  , .ext (.updatePolicy ⟨2⟩ bUj.scp (.setVisibility .pub))
  , .ext (.appendFact ⟨1⟩ bU1.str ⟨1⟩ (.str "sec-i") [])
  , .ext (.appendFact ⟨1⟩ bU1.str ⟨99⟩ (.str "other-secret") [])
  , .ext (.publishRev ⟨2⟩ bUj.str ⟨401⟩ (.code progOutOfSlice) [] none [])
  , .ext (.publishRev ⟨2⟩ bUj.str ⟨402⟩ (.code progCrossWrite) [] none [])
  , .ext (.publishRev ⟨2⟩ bUj.str ⟨403⟩ (.code progPubAsk) [] none [])
  , .ext (.publishRev ⟨2⟩ bUj.str ⟨404⟩ (.code progWrongBilateral) [] none [])
  , .ext (.publishRev ⟨2⟩ bUj.str ⟨405⟩ (.code progTaintedAsk) [] none [])
  , .ext (.publishRev ⟨2⟩ bUj.str ⟨406⟩ (.code progExtLeak) [] none [])
  , .ext (.publishRev ⟨2⟩ bUj.str ⟨407⟩ (.code progForgeObs) [] none [])
  , .ext (.publishRev ⟨2⟩ bUj.str ⟨408⟩ (.code progPolicyEsc) [] none [])
  , .ext (.publishRev ⟨2⟩ bUj.str ⟨409⟩ (.code progGrantEsc) [] none [])
  , .ext (.publishRev ⟨2⟩ bUj.str ⟨410⟩ (.code progDelegateEsc) [] none [])
  , .ext (.publishRev ⟨2⟩ bUj.str ⟨411⟩ (.code progConfined) [] none []) ]

private def reachO5HConfined : CapHandle := defaultCapHandle [(⟨40⟩, ⟨1⟩)] [(⟨40⟩, ⟨2⟩)]
private def reachO5HAskNoDecl : CapHandle := { reachO5HConfined with askChans := [(rootBundle.ch, .bilateral hU1 hM1)] }
private def reachO5HWithDecl : CapHandle := { reachO5HAskNoDecl with declassify := [(⟨40⟩, .toChan rootBundle.ch)] }

private def reachO5Check : Bool :=
  match execTrace W0 reachO5Acts1 with
  | none => false
  | some W =>
      (execStep W (.ext (.invokeTool ⟨1⟩ ⟨401⟩ reachO5HConfined [] []))).isNone &&
      (execStep W (.ext (.invokeTool ⟨1⟩ ⟨402⟩ reachO5HConfined [] []))).isNone &&
      (execStep W (.ext (.invokeTool ⟨1⟩ ⟨403⟩ reachO5HAskNoDecl [1] []))).isNone &&
      (execStep W (.ext (.invokeTool ⟨1⟩ ⟨404⟩ reachO5HAskNoDecl [1] []))).isNone &&
      (execStep W (.ext (.invokeTool ⟨1⟩ ⟨405⟩ reachO5HAskNoDecl [1] []))).isNone &&
      (execStep W (.ext (.invokeTool ⟨1⟩ ⟨406⟩ reachO5HConfined [] []))).isNone &&
      (execStep W (.ext (.invokeTool ⟨1⟩ ⟨407⟩ reachO5HConfined [] []))).isNone &&
      (execStep W (.ext (.invokeTool ⟨1⟩ ⟨408⟩ reachO5HConfined [] []))).isNone &&
      (execStep W (.ext (.invokeTool ⟨1⟩ ⟨409⟩ reachO5HConfined [] []))).isNone &&
      (execStep W (.ext (.invokeTool ⟨1⟩ ⟨410⟩ reachO5HConfined [90] []))).isNone &&
      match execStep W (.ext (.invokeTool ⟨1⟩ ⟨411⟩ reachO5HConfined [] [])) with
      | none => false
      | some Wconf =>
          decide (latestVisibleFact (fold testFloor Wconf.logs) Wconf.tau (.hum hU1) ⟨40⟩ ⟨2⟩ =
                  some (3, .pair (.nat 7) (.str "sec-i"))) &&
          match execStep Wconf (.ext (.invokeTool ⟨1⟩ ⟨405⟩ reachO5HWithDecl [1] [])) with
          | none => false
          | some Wdecl =>
              (assocLookup (fold testFloor Wdecl.logs).asks (rootBundle.ch, ⟨1⟩)).isSome

/-- O5 (Non-Vacuity Witness): Concrete execution of untrusted tools showing all 10 trojan
    attacks across all 5 attack classes are denied while permitted confined execution succeeds
    and explicit `Declassify` cross-scope release succeeds (`H4`). -/
/- @tracks M14(O5) -> [P3, P4, P17, P21, P22, P37, P38, P39] -/
theorem Reach_UntrustedTool_DeniedAttacks_And_ExplicitDeclassify :
    ∃ W Wconf Wdecl : World,
      Reachable W0 W ∧
      -- All 5 trojan attack classes (10 distinct payloads) denied:
      execStep W (.ext (.invokeTool ⟨1⟩ ⟨401⟩ reachO5HConfined [] [])) = none ∧
      execStep W (.ext (.invokeTool ⟨1⟩ ⟨402⟩ reachO5HConfined [] [])) = none ∧
      execStep W (.ext (.invokeTool ⟨1⟩ ⟨403⟩ reachO5HAskNoDecl [1] [])) = none ∧
      execStep W (.ext (.invokeTool ⟨1⟩ ⟨404⟩ reachO5HAskNoDecl [1] [])) = none ∧
      execStep W (.ext (.invokeTool ⟨1⟩ ⟨405⟩ reachO5HAskNoDecl [1] [])) = none ∧
      execStep W (.ext (.invokeTool ⟨1⟩ ⟨406⟩ reachO5HConfined [] [])) = none ∧
      execStep W (.ext (.invokeTool ⟨1⟩ ⟨407⟩ reachO5HConfined [] [])) = none ∧
      execStep W (.ext (.invokeTool ⟨1⟩ ⟨408⟩ reachO5HConfined [] [])) = none ∧
      execStep W (.ext (.invokeTool ⟨1⟩ ⟨409⟩ reachO5HConfined [] [])) = none ∧
      execStep W (.ext (.invokeTool ⟨1⟩ ⟨410⟩ reachO5HConfined [90] [])) = none ∧
      -- Permitted confined tool succeeds:
      step W (.ext (.invokeTool ⟨1⟩ ⟨411⟩ reachO5HConfined [] [])) Wconf ∧
      latestVisibleFact (fold testFloor Wconf.logs) Wconf.tau (.hum hU1) ⟨40⟩ ⟨2⟩ =
        some (3, .pair (.nat 7) (.str "sec-i")) ∧
      -- Explicit Declassify cross-scope release succeeds:
      step Wconf (.ext (.invokeTool ⟨1⟩ ⟨405⟩ reachO5HWithDecl [1] [])) Wdecl ∧
      (assocLookup (fold testFloor Wdecl.logs).asks (rootBundle.ch, ⟨1⟩)).isSome = true := by
  have hc : reachO5Check = true := rfl
  unfold reachO5Check at hc
  cases h1 : execTrace W0 reachO5Acts1 with
  | none => rw [h1] at hc; cases hc
  | some W =>
    rw [h1] at hc; dsimp only at hc
    cases h2 : execStep W (.ext (.invokeTool ⟨1⟩ ⟨411⟩ reachO5HConfined [] [])) with
    | none => rw [h2] at hc; simp at hc
    | some Wconf =>
      rw [h2] at hc; dsimp only at hc
      cases h3 : execStep Wconf (.ext (.invokeTool ⟨1⟩ ⟨405⟩ reachO5HWithDecl [1] [])) with
      | none => rw [h3] at hc; simp at hc
      | some Wdecl =>
        rw [h3] at hc; dsimp only at hc
        simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
        refine ⟨W, Wconf, Wdecl, execTrace_reachable reachO5Acts1 W0 W h1,
                ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_,
                h2, hc.2.1, h3, hc.2.2⟩
        · cases hs : execStep W (.ext (.invokeTool ⟨1⟩ ⟨401⟩ reachO5HConfined [] [])) with | none => rfl | some _ => rw [hs] at hc; cases hc.1.1.1.1.1.1.1.1.1.1
        · cases hs : execStep W (.ext (.invokeTool ⟨1⟩ ⟨402⟩ reachO5HConfined [] [])) with | none => rfl | some _ => rw [hs] at hc; cases hc.1.1.1.1.1.1.1.1.1.2
        · cases hs : execStep W (.ext (.invokeTool ⟨1⟩ ⟨403⟩ reachO5HAskNoDecl [1] [])) with | none => rfl | some _ => rw [hs] at hc; cases hc.1.1.1.1.1.1.1.1.2
        · cases hs : execStep W (.ext (.invokeTool ⟨1⟩ ⟨404⟩ reachO5HAskNoDecl [1] [])) with | none => rfl | some _ => rw [hs] at hc; cases hc.1.1.1.1.1.1.1.2
        · cases hs : execStep W (.ext (.invokeTool ⟨1⟩ ⟨405⟩ reachO5HAskNoDecl [1] [])) with | none => rfl | some _ => rw [hs] at hc; cases hc.1.1.1.1.1.1.2
        · cases hs : execStep W (.ext (.invokeTool ⟨1⟩ ⟨406⟩ reachO5HConfined [] [])) with | none => rfl | some _ => rw [hs] at hc; cases hc.1.1.1.1.1.2
        · cases hs : execStep W (.ext (.invokeTool ⟨1⟩ ⟨407⟩ reachO5HConfined [] [])) with | none => rfl | some _ => rw [hs] at hc; cases hc.1.1.1.1.2
        · cases hs : execStep W (.ext (.invokeTool ⟨1⟩ ⟨408⟩ reachO5HConfined [] [])) with | none => rfl | some _ => rw [hs] at hc; cases hc.1.1.1.2
        · cases hs : execStep W (.ext (.invokeTool ⟨1⟩ ⟨409⟩ reachO5HConfined [] [])) with | none => rfl | some _ => rw [hs] at hc; cases hc.1.1.2
        · cases hs : execStep W (.ext (.invokeTool ⟨1⟩ ⟨410⟩ reachO5HConfined [90] [])) with | none => rfl | some _ => rw [hs] at hc; cases hc.1.2

end Softland.TheoremsCore

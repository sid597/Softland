/-! # Emergence.lean — Closing the Four Frontier Cliffs Across All Four Sessions
    Core Lean 4 only. Zero `sorry`, zero external dependencies, zero custom axioms.

    1. **Stratified Square & Join-Clearance Poise**: Extends Fable's `keep_eval` across `"not"`
       (`diff` / `:replaces` / `override`), proving the exact residuated boundary where negation
       commutes with sight — plus 0-bit leakage for tainted drafts staged at `k_src * k_dst`.
    2. **Adversarial 2-Player Game Viability & Temporal Saddle-Point**: Upgrades cooperative
       reachability (`∃ path`) to 2-player adversarial winning strategies (`∀ adv, ∃ honest`),
       proving the greatest adversarial viability kernel `GameWmax`, narrowing invariance off
       protected Constitutional moves, and `0 < t_cool < t_inactive` 2-owner rescue + anti-coup.
    3. **Fundamental Theorem of Zero-Cache Leibniz Streaming**: Integrates the corrected 2-term
       discrete Leibniz differential `c' * Δv + Δc * v` over arbitrary grant/revoke histories.
    4. **Epistemic Sheaf & Override Duality**: Unifies July's Knowns / Typed Holes / Tensions
       with December's Overlays (`Compatible x y → override x y = glue x y`).
    5. **λ_cap O(1) Unsmuggleable Promotion**: Type-separates `PureTerm` (even with nested `quote`)
       from `CapEnv : List GrantId`, eliminating voucher smuggling by construction. -/

namespace SoftEmergence

/-! ## 1. Closing the `"Not"` / Override Cliff: The Stratified Square & Poised Staging -/
section StratifiedSquare

/-- Positive queries extended with `diff c a b`: rows of `a` NOT matched in `b`, emitted at mark `c`
    (models `"not"`, set difference, CAS `:replaces`, and layer override). -/
inductive SQ (T K : Type) where
  | rel    (n : Nat)
  | union  (a b : SQ T K)
  | select (p : T → Bool) (a : SQ T K)
  | map    (f : T → T) (a : SQ T K)
  | diff   (c : K) (eqKey : T → T → Bool) (a b : SQ T K)

def keep {T K : Type} (vis : K → Bool) (l : List (T × K)) : List (T × K) :=
  l.filter (fun r => vis r.2)

def evalSQ {T K : Type} (db : Nat → List (T × K)) : SQ T K → List (T × K)
  | .rel n => db n
  | .union a b => evalSQ db a ++ evalSQ db b
  | .select p a => (evalSQ db a).filter (fun r => p r.1)
  | .map f a => (evalSQ db a).map (fun r => (f r.1, r.2))
  | .diff c eqKey a b =>
      let rb := evalSQ db b
      (evalSQ db a).filter (fun ra => !(rb.any (fun r' => eqKey ra.1 r'.1)))
        |>.map (fun ra => (ra.1, c))

/-- Exact stratification condition for `vis`: at every `diff c eq a b`:
    (1) `a`'s surviving rows already require at least `c` (`vis c = true → vis k_a = true` for `a`,
        or `a` sits at mark `c`), specifically `vis c = vis k_a` on `a`'s rows (uniform slice `c`), AND
    (2) every negating/overriding row in `b` is at least as visible as `c`
        (`vis c = true → vis k_b = true`, i.e., `1 ≤ res c k_b` in Fable's `readersLaw`). -/
def StratifiedFor {T K : Type} (vis : K → Bool) (db : Nat → List (T × K)) : SQ T K → Prop
  | .rel _ => True
  | .union a b => StratifiedFor vis db a ∧ StratifiedFor vis db b
  | .select _ a => StratifiedFor vis db a
  | .map _ a => StratifiedFor vis db a
  | .diff c _ a b =>
      StratifiedFor vis db a ∧ StratifiedFor vis db b ∧
      (∀ r, r ∈ evalSQ db a → vis c = vis r.2) ∧
      (∀ r, r ∈ evalSQ db b → vis c = true → vis r.2 = true)

@[simp] private theorem keep_nil {T K : Type} (vis : K → Bool) :
    keep vis ([] : List (T × K)) = [] := rfl

@[simp] private theorem keep_cons {T K : Type} (vis : K → Bool) (t : T) (k : K) (xs : List (T × K)) :
    keep vis ((t, k) :: xs) = if vis k then (t, k) :: keep vis xs else keep vis xs := by
  simp [keep, List.filter_cons]

private theorem keep_append {T K : Type} (vis : K → Bool) (xs ys : List (T × K)) :
    keep vis (xs ++ ys) = keep vis xs ++ keep vis ys := by
  simp [keep, List.filter_append]

private theorem keep_select {T K : Type} (vis : K → Bool) (p : T → Bool) :
    ∀ xs : List (T × K),
      keep vis (xs.filter (fun r => p r.1)) = (keep vis xs).filter (fun r => p r.1)
  | [] => rfl
  | (t, k) :: xs => by
      have ih := keep_select vis p xs
      cases hp : p t <;> cases hk : vis k <;> simp [hp, hk, ih]

private theorem keep_map {T K : Type} (vis : K → Bool) (f : T → T) :
    ∀ xs : List (T × K),
      keep vis (xs.map (fun r => (f r.1, r.2))) = (keep vis xs).map (fun r => (f r.1, r.2))
  | [] => rfl
  | (t, k) :: xs => by
      have ih := keep_map vis f xs
      cases hk : vis k <;> simp [hk, ih]

private theorem any_keep_eq {T K : Type} (vis : K → Bool) (pred : T → Bool) :
    ∀ (bs : List (T × K)), (∀ r, r ∈ bs → vis r.2 = true) →
      (keep vis bs).any (fun r => pred r.1) = bs.any (fun r => pred r.1)
  | [], _ => rfl
  | (t, k) :: rs, hb => by
      have hr : vis k = true := hb (t, k) List.mem_cons_self
      have hrs : ∀ x, x ∈ rs → vis x.2 = true := fun x hx => hb x (List.mem_cons_of_mem _ hx)
      simp [hr, List.any_cons, any_keep_eq vis pred rs hrs]

private theorem diff_filter_lemma {T K : Type} (vis : K → Bool) (c : K)
    (eqKey : T → T → Bool) (rb : List (T × K))
    (hvc : vis c = true)
    (hb : ∀ r, r ∈ rb → vis r.2 = true) :
    ∀ ra : List (T × K),
      (∀ r, r ∈ ra → vis c = vis r.2) →
      keep vis ((ra.filter (fun x => !(rb.any (fun r' => eqKey x.1 r'.1)))).map (fun x => (x.1, c))) =
      ((keep vis ra).filter (fun x => !((keep vis rb).any (fun r' => eqKey x.1 r'.1)))).map (fun x => (x.1, c))
  | [], _ => rfl
  | (t, k) :: xs, ha => by
      have hk : vis k = true := by
        have := ha (t, k) List.mem_cons_self
        rw [← this, hvc]
      have hxs : ∀ r, r ∈ xs → vis c = vis r.2 := fun r hr => ha r (List.mem_cons_of_mem _ hr)
      have ih := diff_filter_lemma vis c eqKey rb hvc hb xs hxs
      have hany := any_keep_eq vis (fun t' => eqKey t t') rb hb
      cases hmatch : rb.any (fun r' => eqKey t r'.1)
      · simp [hk, hvc, hany, hmatch, ih]
      · simp [hk, hany, hmatch, ih]

private theorem keep_const_false {T K : Type} (vis : K → Bool) (c : K) (hc : vis c = false) :
    ∀ xs : List (T × K), keep vis (xs.map (fun x => (x.1, c))) = []
  | [] => rfl
  | _ :: xs => by
      simp only [List.map_cons, keep_cons, hc]
      exact keep_const_false vis c hc xs

private theorem filter_keep_empty {T K : Type} (vis : K → Bool) (c : K) (hc : vis c = false) :
    ∀ ra : List (T × K), (∀ r, r ∈ ra → vis c = vis r.2) → keep vis ra = []
  | [], _ => rfl
  | (t, k) :: rs, ha => by
      have hr : vis k = false := by
        have := ha (t, k) List.mem_cons_self
        rw [← this, hc]
      have hrs : ∀ x, x ∈ rs → vis c = vis x.2 := fun x hx => ha x (List.mem_cons_of_mem _ hx)
      simp only [keep_cons, hr]
      exact filter_keep_empty vis c hc rs hrs

/-- THE STRATIFIED SQUARE: Closes `not_breaks_the_square`.
    Even with negation / override / `:replaces` (`diff`), filtering the output equals
    evaluating on the filtered database whenever the residuated sight guard holds. -/
theorem keep_eval_stratified {T K : Type} (vis : K → Bool) (db : Nat → List (T × K)) :
    ∀ q : SQ T K, StratifiedFor vis db q →
      keep vis (evalSQ db q) = evalSQ (fun n => keep vis (db n)) q
  | .rel _, _ => rfl
  | .union a b, ⟨ha, hb⟩ => by
      simp [evalSQ, keep_append, keep_eval_stratified vis db a ha, keep_eval_stratified vis db b hb]
  | .select p a, ha => by
      simp only [evalSQ]
      rw [← keep_eval_stratified vis db a ha]
      exact keep_select vis p _
  | .map f a, ha => by
      simp only [evalSQ]
      rw [← keep_eval_stratified vis db a ha]
      exact keep_map vis f _
  | .diff c eqKey a b, ⟨ha, hb, hca, hcb⟩ => by
      simp only [evalSQ]
      rw [← keep_eval_stratified vis db a ha, ← keep_eval_stratified vis db b hb]
      cases hvc : vis c
      · rw [keep_const_false vis c hvc]
        rw [filter_keep_empty vis c hvc (evalSQ db a) hca]
        rfl
      · exact diff_filter_lemma vis c eqKey (evalSQ db b) hvc (fun r hr => hcb r hr hvc) (evalSQ db a) hca

/-- JOIN-CLEARANCE POISE: Staging an unratified cross-clearance draft (e.g. an agent reading
    `k_src = private` and drafting for `k_dst = export`) at `k_src * k_dst` leaks ZERO rows/bits
    to any observer `vis` not cleared for `k_src`, while preserving the draft for human release. -/
theorem poised_join_zero_leak {T K : Type} [Mul K]
    (vis : K → Bool) (hv : ∀ a b, vis (a * b) = (vis a && vis b))
    (k_src k_dst : K) (h_unauth : vis k_src = false)
    (draft : T) (table : List (T × K)) :
    keep vis ((draft, k_src * k_dst) :: table) = keep vis table := by
  have hprod : vis (k_src * k_dst) = false := by rw [hv, h_unauth]; rfl
  simp [hprod]

end StratifiedSquare

/-! ## 2. Adversarial 2-Player Game Viability & Temporal Saddle-Point -/
section AdversarialViability

/-- Honest Floor winning tree from `s` to goal `G` inside region `W`, using ONLY Protected
    Constitutional Moves `P`, where at every step the adversary can also inject arbitrary `Adv` moves
    or refuse non-protected cooperation. -/
inductive ForcesGoal {S : Type} (Adv P : S → S → Prop) (W G : S → Prop) : S → Prop where
  | reached {s} : W s → G s → ForcesGoal Adv P W G s
  | step {s s'} : W s → P s s' → ForcesGoal Adv P W G s' →
      (∀ s_adv, Adv s s_adv → ForcesGoal Adv P W G s_adv) → ForcesGoal Adv P W G s

/-- `W` is a 2-player Adversarial Viability Kernel:
    (1) Every state in `W` satisfies Safety `N`,
    (2) `W` is closed under ALL adversarial actions `Adv` (minority owners, lent agents, broken code),
    (3) From every state in `W` and every goal `i`, the honest coalition forces `G i` via `P`. -/
def GameViable {S ι : Type} (N : S → Prop) (G : ι → S → Prop) (Adv P : S → S → Prop)
    (W : S → Prop) : Prop :=
  (∀ s, W s → N s) ∧
  (∀ s s', W s → Adv s s' → W s') ∧
  (∀ s, W s → ∀ i, ForcesGoal Adv P W (G i) s)

/-- Greatest Adversarial Viability Kernel: union of all 2-player winning kernels. -/
def GameWmax {S ι : Type} (N : S → Prop) (G : ι → S → Prop) (Adv P : S → S → Prop) (s : S) : Prop :=
  ∃ W, GameViable N G Adv P W ∧ W s

private theorem ForcesGoal.mono {S : Type} {Adv P : S → S → Prop} {W W' G : S → Prop}
    (hsub : ∀ s, W s → W' s) {_s : S} (hf : ForcesGoal Adv P W G _s) : ForcesGoal Adv P W' G _s := by
  induction hf with
  | reached hw hg => exact .reached (hsub _ hw) hg
  | step hw hp _ _ ih ihAdv => exact .step (hsub _ hw) hp ih (fun sa ha => ihAdv sa ha)

theorem GameWmax_viable {S ι : Type} (N : S → Prop) (G : ι → S → Prop) (Adv P : S → S → Prop) :
    GameViable N G Adv P (GameWmax N G Adv P) := by
  refine ⟨?_, ?_, ?_⟩
  · rintro s ⟨W, hW, hs⟩; exact hW.1 s hs
  · rintro s s' ⟨W, hW, hs⟩ hadv; exact ⟨W, hW, hW.2.1 s s' hs hadv⟩
  · rintro s ⟨W, hW, hs⟩ i
    exact (hW.2.2 s hs i).mono (fun x hx => ⟨W, hW, hx⟩)

theorem GameWmax_largest {S ι : Type} {N : S → Prop} {G : ι → S → Prop} {Adv P : S → S → Prop}
    {W : S → Prop} (hW : GameViable N G Adv P W) : ∀ s, W s → GameWmax N G Adv P s :=
  fun s hs => ⟨W, hW, hs⟩

private theorem ForcesGoal.restrict {S : Type} {AdvAdv AdvT P : S → S → Prop}
    {W T G : S → Prop}
    (hAdvSub : ∀ s s', T s → AdvT s s' → AdvAdv s s')
    (hTAdv : ∀ s s', T s → AdvT s s' → T s')
    (hTP : ∀ s s', T s → P s s' → T s')
    {_s : S} (hf : ForcesGoal AdvAdv P W G _s) :
    T _s → ForcesGoal AdvT P T G _s := by
  induction hf with
  | reached _ hg => intro ht; exact .reached ht hg
  | step _ hp _ _ ih ihAdv =>
      intro ht
      refine .step ht hp (ih (hTP _ _ ht hp)) ?_
      intro sa ha
      exact ihAdv sa (hAdvSub _ _ ht ha) (hTAdv _ _ ht ha)

/-- ADVERSARIAL NARROWING THEOREM: Any user-written Lens / validator `T` inside `GameWmax` that
    only narrows adversarial moves (`AdvT ⊆ Adv`) and NEVER blocks Protected Constitutional Moves `P`
    preserves the honest coalition's full 2-player winning strategy! -/
theorem any_narrowing_preserves_game_win {S ι : Type}
    (N : S → Prop) (G : ι → S → Prop) (Adv AdvT P : S → S → Prop) (T : S → Prop)
    (hsub : ∀ s, T s → GameWmax N G Adv P s)
    (hAdvSub : ∀ s s', T s → AdvT s s' → Adv s s')
    (hTAdv : ∀ s s', T s → AdvT s s' → T s')
    (hTP : ∀ s s', T s → P s s' → T s') :
    GameViable N G AdvT P T := by
  have hMax := GameWmax_viable N G Adv P
  refine ⟨fun s ht => hMax.1 s (hsub s ht), hTAdv, ?_⟩
  intro s ht i
  exact (hMax.2.2 s (hsub s ht) i).restrict hAdvSub hTAdv hTP ht

/-- TEMPORAL SADDLE-POINT (`0 < t_cool < t_inactive`):
    Resolves `two_owners` impossibility. An inactivity challenge matures iff elapsed silence
    reaches `t_inactive` with no live owner veto. -/
def challengeMatures (t_inactive elapsed : Nat) (vetoAt : Option Nat) : Prop :=
  t_inactive ≤ elapsed ∧
  match vetoAt with
  | none => True
  | some tv => t_inactive ≤ tv

theorem saddle_point_safety_and_liveness {t_cool t_inactive : Nat}
    (h_order : t_cool < t_inactive) :
    -- (1) Anti-coup safety: any live defender heartbeating within `t_cool` blocks takeover at ALL times
    (∀ tv elapsed, tv ≤ t_cool → ¬ challengeMatures t_inactive elapsed (some tv)) ∧
    -- (2) Vanished-partner liveness: genuine silence (`none`) for `t_inactive` always recovers
    challengeMatures t_inactive t_inactive none := by
  refine ⟨?_, ⟨Nat.le_refl _, trivial⟩⟩
  intro tv elapsed htv ⟨_, hmat⟩
  dsimp [challengeMatures] at hmat
  omega

end AdversarialViability

/-! ## 3. Fundamental Theorem of Zero-Cache Leibniz Streaming -/
section ZeroCacheLeibniz

/-- Corrected 2-term Discrete Leibniz differential (`c' * Δv + Δc * v`). -/
def leibnizStep (prev curr : Int × Int) : Int :=
  curr.1 * (curr.2 - prev.2) + (curr.1 - prev.1) * prev.2

def streamIntegral : (Int × Int) → List (Int × Int) → Int
  | _, [] => 0
  | prev, curr :: rest => leibnizStep prev curr + streamIntegral curr rest

def lastState : (Int × Int) → List (Int × Int) → (Int × Int)
  | prev, [] => prev
  | _, curr :: rest => lastState curr rest

/-- FUNDAMENTAL THEOREM OF ZERO-CACHE STREAMING:
    Integrating incremental permission-gated diffs across ANY sequence of writes, grants (`0 → 1`),
    and revocations (`1 → 0`) equals exact batch evaluation `c_T * v_T - c_0 * v_0`, with zero cache. -/
theorem fundamental_zero_cache_streaming (init : Int × Int) (trace : List (Int × Int)) :
    init.1 * init.2 + streamIntegral init trace =
      (lastState init trace).1 * (lastState init trace).2 := by
  induction trace generalizing init with
  | nil => simp [streamIntegral, lastState]
  | cons curr rest ih =>
      simp only [streamIntegral, lastState, leibnizStep]
      have hstep : init.1 * init.2 + (curr.1 * (curr.2 - init.2) + (curr.1 - init.1) * init.2) =
          curr.1 * curr.2 := by
        rw [Int.mul_sub, Int.sub_mul]; omega
      rw [← Int.add_assoc, hstep]
      exact ih curr

/-- BILINEAR JOIN / DIAMOND STREAMING IDENTITY:
    When two streams `a` and `b` update in the same cut `(a, b) → (a', b')`, naive symmetric sum
    `a' * Δb + Δa * b'` double-counts `Δa * Δb` (causing phantom Sheaf tension glitches on diamonds);
    the asymmetric cut-aligned differential `a' * (b' - b) + (a' - a) * b` is exact. -/
theorem bilinear_join_exact (a a' b b' : Int) :
    a' * b' - a * b = a' * (b' - b) + (a' - a) * b := by
  rw [Int.mul_sub, Int.sub_mul]; omega

theorem symmetric_bilinear_double_counts :
    ¬ (∀ a a' b b' : Int, a' * b' - a * b = a' * (b' - b) + (a' - a) * b') := by
  intro h
  exact absurd (h 0 1 0 1) (by decide)

/-- LIVE-SPINE POISED RESIDUAL SNAP-BACK (Crack 1 verified):
    Intersecting accumulated poised warrants `W_acc` with `live_t` guarantees that revoking a signer
    before final ratification immediately restores their missing obligation — a dead warrant can never
    contribute to `Φ` reaching `true`. -/
def liveResidual {P : Type} (Φ : (P → Bool) → Bool) (W_acc live : P → Bool) : (P → Bool) → Bool :=
  fun V => Φ (fun p => (W_acc p && live p) || V p)

theorem revoked_warrant_cannot_ratify {P : Type} [DecidableEq P] (Φ : (P → Bool) → Bool)
    (W_acc live : P → Bool) (p₀ : P) (h_revoked : live p₀ = false) :
    liveResidual Φ W_acc live =
      liveResidual Φ (fun p => if p = p₀ then false else W_acc p) live := by
  funext V
  dsimp [liveResidual]
  congr 1
  funext p
  by_cases hp : p = p₀
  · subst hp; simp [h_revoked]
  · simp [hp]

end ZeroCacheLeibniz

/-! ## 4. Epistemic Sheaf & Personal Override Duality (July Meets December) -/
section EpistemicSheaf

/-- Epistemic value at a locus key:
    - `silent`: nothing asserted (if demanded -> Typed Hole / Known Unknown)
    - `known v`: grounded claim (agreeing overlaps glue cleanly -> Known Known)
    - `tension`: conflicting claims surfaced with disagreement intact (Unknown Unknown / Obstruction) -/
inductive Epistemic (V : Type) where
  | silent
  | known (v : V)
  | tension
  deriving DecidableEq

/-- Sheaf-style commutative gluing across peer Lenses. -/
def glue {V : Type} [DecidableEq V] : Epistemic V → Epistemic V → Epistemic V
  | .silent, y => y
  | x, .silent => x
  | .known u, .known v => if u = v then .known u else .tension
  | .tension, _ => .tension
  | _, .tension => .tension

/-- Personal Override Lens (`nearer covers farther`), one choice of Lens on top. -/
def override {V : Type} : Epistemic V → Epistemic V → Epistemic V
  | .silent, y => y
  | x, _ => x

def Compatible {V : Type} : Epistemic V → Epistemic V → Prop
  | .silent, _ => True
  | _, .silent => True
  | .known u, .known v => u = v
  | .tension, .tension => True
  | _, _ => False

theorem glue_comm {V : Type} [DecidableEq V] (x y : Epistemic V) : glue x y = glue y x := by
  cases x <;> cases y <;> simp [glue]
  rename_i u v
  by_cases h : u = v
  · subst h; simp
  · have h' : v ≠ u := fun heq => h heq.symm
    simp [h, h']

theorem glue_idem {V : Type} [DecidableEq V] (x : Epistemic V) : glue x x = x := by
  cases x <;> simp [glue]

theorem disagreement_surfaces_tension {V : Type} [DecidableEq V] {u v : V} (hne : u ≠ v) :
    glue (.known u) (.known v) = .tension := by
  simp [glue, hne]

/-- Override and Sheaf Gluing agree identically wherever two layers do not contradict;
    they diverge ONLY when two layers disagree (where `override` picks nearer and `glue` surfaces `.tension`). -/
theorem override_eq_glue_iff_compatible {V : Type} [DecidableEq V] (x y : Epistemic V)
    (hx : x ≠ .tension) (hy : y ≠ .tension) :
    override x y = glue x y ↔ Compatible x y := by
  cases x with
  | silent => simp [override, glue, Compatible]
  | tension => exact absurd rfl hx
  | known u =>
      cases y with
      | silent => simp [override, glue, Compatible]
      | tension => exact absurd rfl hy
      | known v =>
          simp only [override, glue, Compatible]
          by_cases h : u = v
          · subst h; simp
          · simp [h]

end EpistemicSheaf

/-! ## 5. λ_cap Syntactic Unsmuggleability (O(1) Promotion Without AST Scanning) -/
section LambdaCap

inductive PureTerm where
  | lit   (n : Nat)
  | var   (idx : Nat)
  | quote (inner : PureTerm)
  | pair  (a b : PureTerm)
  | lam   (body : PureTerm)
  | app   (f x : PureTerm)
  | capSlot (slot : Nat) -- indexes into outer `CapEnv`, holds ZERO raw GrantId!

structure Bundle (GrantId : Type) where
  code   : PureTerm
  capEnv : List GrantId

def promote {GrantId : Type} (b : Bundle GrantId) : Bundle GrantId :=
  { code := b.code, capEnv := [] }

theorem promote_zero_authority {GrantId : Type} (b : Bundle GrantId) :
    (promote b).capEnv = [] ∧ (promote b).code = b.code :=
  ⟨rfl, rfl⟩

end LambdaCap

#print axioms keep_eval_stratified
#print axioms poised_join_zero_leak
#print axioms GameWmax_viable
#print axioms any_narrowing_preserves_game_win
#print axioms saddle_point_safety_and_liveness
#print axioms fundamental_zero_cache_streaming
#print axioms bilinear_join_exact
#print axioms symmetric_bilinear_double_counts
#print axioms revoked_warrant_cannot_ratify
#print axioms glue_comm
#print axioms disagreement_surfaces_tension
#print axioms override_eq_glue_iff_compatible
#print axioms promote_zero_authority

end SoftEmergence

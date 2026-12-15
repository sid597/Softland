/-!
# Query, footprints, and the frame lemma

A table store reads and writes rows by key. Here we separate the algebra of row
footprints from the Softland judge:

- `Query K V α` is a total computation that can only inspect the store through
  point reads `Query.read k : Query K V (V k)`.
- `Query.eval env q` runs `q`; `Query.reads env q` lists, in order, every key
  that `q` actually read on `env` (so `(q.reads env).length` counts dynamic
  point reads).
- `Query.frame` is the universal read-footprint frame lemma: two environments
  that agree on `q.reads env₁` give the exact same result and the exact same
  read footprint.
- `RowStep K V Ans` pairs a `Query` returning an answer and a list of keyed
  writes `List ((k : K) × V k)`. From `Query.frame` and `applyEnv_frame` we
  prove `RowStep.commute_of_disjoint`: any two steps whose write footprints do
  not meet each other or the other's read footprint give the same answers and
  the same store in either order.

No `sorry`, no `axiom`, no `partial`, no `opaque`, no `native_decide`.
-/

namespace Fusion

/-! ## Finite association maps -/

/-- A computable finite map backed by an association list. -/
abbrev AssocMap (K V : Type) := List (K × V)

namespace AssocMap

def empty : AssocMap K V := []

def get? [DecidableEq K] (m : AssocMap K V) (k : K) : Option V :=
  (m.find? (fun e => decide (e.1 = k))).map (·.2)

def getD [DecidableEq K] (m : AssocMap K V) (k : K) (d : V) : V :=
  (m.get? k).getD d

def put [DecidableEq K] (m : AssocMap K V) (k : K) (v : V) : AssocMap K V :=
  (k, v) :: m.filter (fun e => !decide (e.1 = k))

theorem get?_empty [DecidableEq K] (k : K) : (empty : AssocMap K V).get? k = none := rfl

theorem getD_empty [DecidableEq K] (k : K) (d : V) : (empty : AssocMap K V).getD k d = d := rfl

theorem get?_put_self [DecidableEq K] (m : AssocMap K V) (k : K) (v : V) :
    (m.put k v).get? k = some v := by
  simp [put, get?]

theorem get?_put_ne [DecidableEq K] (m : AssocMap K V) {k k' : K} (v : V) (hne : k' ≠ k) :
    (m.put k v).get? k' = m.get? k' := by
  unfold put get?
  have hdec : decide (k = k') = false := decide_eq_false (Ne.symm hne)
  have hpred : (fun a : K × V => (!decide (a.1 = k)) && decide (a.1 = k')) =
      (fun e => decide (e.1 = k')) := by
    funext e
    by_cases he : e.1 = k'
    · simp [he, hne]
    · simp [he]
  rw [List.find?_cons, hdec, List.find?_filter]
  exact congrArg (Option.map (·.2)) (congrArg (fun p => m.find? p) hpred)

theorem getD_put_self [DecidableEq K] (m : AssocMap K V) (k : K) (v d : V) :
    (m.put k v).getD k d = v := by
  simp [getD, get?_put_self]

theorem getD_put_ne [DecidableEq K] (m : AssocMap K V) {k k' : K} (v d : V) (hne : k' ≠ k) :
    (m.put k v).getD k' d = m.getD k' d := by
  simp [getD, get?_put_ne m v hne]

end AssocMap

/-! ## Tracked point-read queries -/

/-- A pure computation over a dependent row environment `(k : K) → V k` whose
only access to the environment is point reads `ask k`. -/
inductive Query (K : Type) (V : K → Type) (α : Type) : Type where
  | pure : α → Query K V α
  | ask  : (k : K) → (V k → Query K V α) → Query K V α

namespace Query

def read {K : Type} {V : K → Type} (k : K) : Query K V (V k) :=
  .ask k .pure

def bind {K : Type} {V : K → Type} {α β : Type} :
    Query K V α → (α → Query K V β) → Query K V β
  | .pure a, f => f a
  | .ask k next, f => .ask k (fun v => bind (next v) f)

def map {K : Type} {V : K → Type} {α β : Type} (f : α → β) (q : Query K V α) :
    Query K V β :=
  q.bind (fun a => .pure (f a))

instance {K : Type} {V : K → Type} : Monad (Query K V) where
  pure := Query.pure
  bind := Query.bind
  map  := Query.map

/-- Run a query against an environment. -/
def eval {K : Type} {V : K → Type} {α : Type} (env : (k : K) → V k) :
    Query K V α → α
  | .pure a => a
  | .ask k next => eval env (next (env k))

/-- Every row key read while running `q` on `env`, in the order read. Its
length is the exact number of point reads performed. -/
def reads {K : Type} {V : K → Type} {α : Type} (env : (k : K) → V k) :
    Query K V α → List K
  | .pure _ => []
  | .ask k next => k :: reads env (next (env k))

@[simp] theorem eval_pure {K : Type} {V : K → Type} {α : Type}
    (env : (k : K) → V k) (a : α) :
    (Query.pure a : Query K V α).eval env = a := rfl

@[simp] theorem eval_read {K : Type} {V : K → Type}
    (env : (k : K) → V k) (k : K) :
    (Query.read k).eval env = env k := rfl

@[simp] theorem eval_ask {K : Type} {V : K → Type} {α : Type}
    (env : (k : K) → V k) (k : K) (next : V k → Query K V α) :
    (Query.ask k next).eval env = (next (env k)).eval env := rfl

@[simp] theorem eval_bind {K : Type} {V : K → Type} {α β : Type}
    (env : (k : K) → V k) (q : Query K V α) (f : α → Query K V β) :
    (q.bind f).eval env = (f (q.eval env)).eval env := by
  induction q with
  | pure a => rfl
  | ask k next ih => exact ih (env k)

@[simp] theorem eval_pure_monad {K : Type} {V : K → Type} {α : Type}
    (env : (k : K) → V k) (a : α) :
    (Pure.pure a : Query K V α).eval env = a := rfl

@[simp] theorem eval_bind_monad {K : Type} {V : K → Type} {α β : Type}
    (env : (k : K) → V k) (q : Query K V α) (f : α → Query K V β) :
    (q >>= f).eval env = (f (q.eval env)).eval env :=
  eval_bind env q f

@[simp] theorem eval_map_monad {K : Type} {V : K → Type} {α β : Type}
    (env : (k : K) → V k) (f : α → β) (q : Query K V α) :
    (f <$> q).eval env = f (q.eval env) := by
  change (q.map f).eval env = f (q.eval env)
  unfold map
  rw [eval_bind, eval_pure]

@[simp] theorem reads_pure {K : Type} {V : K → Type} {α : Type}
    (env : (k : K) → V k) (a : α) :
    (Query.pure a : Query K V α).reads env = [] := rfl

@[simp] theorem reads_pure_monad {K : Type} {V : K → Type} {α : Type}
    (env : (k : K) → V k) (a : α) :
    (Pure.pure a : Query K V α).reads env = [] := rfl

@[simp] theorem reads_read {K : Type} {V : K → Type}
    (env : (k : K) → V k) (k : K) :
    (Query.read k).reads env = [k] := rfl

@[simp] theorem reads_ask {K : Type} {V : K → Type} {α : Type}
    (env : (k : K) → V k) (k : K) (next : V k → Query K V α) :
    (Query.ask k next).reads env = k :: (next (env k)).reads env := rfl

@[simp] theorem reads_bind {K : Type} {V : K → Type} {α β : Type}
    (env : (k : K) → V k) (q : Query K V α) (f : α → Query K V β) :
    (q.bind f).reads env = q.reads env ++ (f (q.eval env)).reads env := by
  induction q with
  | pure a => rfl
  | ask k next ih =>
    simp only [bind, reads, eval, ih (env k), List.cons_append]

@[simp] theorem reads_bind_monad {K : Type} {V : K → Type} {α β : Type}
    (env : (k : K) → V k) (q : Query K V α) (f : α → Query K V β) :
    (q >>= f).reads env = q.reads env ++ (f (q.eval env)).reads env :=
  reads_bind env q f

@[simp] theorem reads_map_monad {K : Type} {V : K → Type} {α β : Type}
    (env : (k : K) → V k) (f : α → β) (q : Query K V α) :
    (f <$> q).reads env = q.reads env := by
  change (q.map f).reads env = q.reads env
  unfold map
  simp [reads_bind]

/-- **The Universal Query Frame Lemma.** A query's value and its read footprint
depend only on the rows of its read footprint. -/
theorem frame {K : Type} {V : K → Type} {α : Type}
    (q : Query K V α) {env₁ env₂ : (k : K) → V k}
    (h : ∀ k ∈ q.reads env₁, env₁ k = env₂ k) :
    q.eval env₁ = q.eval env₂ ∧ q.reads env₁ = q.reads env₂ := by
  induction q with
  | pure a => exact ⟨rfl, rfl⟩
  | ask k next ih =>
    have hk : env₁ k = env₂ k := h k (List.Mem.head _)
    simp only [eval, reads, ← hk]
    have ⟨he, hr⟩ := ih (env₁ k) (fun k' hk' => h k' (List.Mem.tail _ hk'))
    exact ⟨he, congrArg (k :: ·) hr⟩

/-- Lift a query over a sub-domain `(K₁, V₁)` into a larger key space `(K₂, V₂)`
along a type-preserving key embedding. -/
def mapKeys {K₁ K₂ : Type} {V₁ : K₁ → Type} {V₂ : K₂ → Type} {α : Type}
    (inj : K₁ → K₂) (castOut : ∀ k, V₂ (inj k) → V₁ k) :
    Query K₁ V₁ α → Query K₂ V₂ α
  | .pure a => .pure a
  | .ask k next => .ask (inj k) (fun v => mapKeys inj castOut (next (castOut k v)))

theorem eval_mapKeys {K₁ K₂ : Type} {V₁ : K₁ → Type} {V₂ : K₂ → Type} {α : Type}
    (inj : K₁ → K₂) (castOut : ∀ k, V₂ (inj k) → V₁ k)
    (env : (k : K₂) → V₂ k) (q : Query K₁ V₁ α) :
    (q.mapKeys inj castOut).eval env = q.eval (fun k => castOut k (env (inj k))) := by
  induction q with
  | pure a => rfl
  | ask k next ih => exact ih (castOut k (env (inj k)))

theorem reads_mapKeys {K₁ K₂ : Type} {V₁ : K₁ → Type} {V₂ : K₂ → Type} {α : Type}
    (inj : K₁ → K₂) (castOut : ∀ k, V₂ (inj k) → V₁ k)
    (env : (k : K₂) → V₂ k) (q : Query K₁ V₁ α) :
    (q.mapKeys inj castOut).reads env =
      (q.reads (fun k => castOut k (env (inj k)))).map inj := by
  induction q with
  | pure _ => rfl
  | ask k next ih =>
    simp only [mapKeys, reads, List.map_cons]
    exact congrArg (inj k :: ·) (ih (castOut k (env (inj k))))

end Query

/-! ## Keyed writes, footprints, and disjoint-footprint commutation -/

/-- One row write: a key `k` and its new value of type `V k`. -/
abbrev RowWrite (K : Type) (V : K → Type) := Sigma V

/-- Apply a single row write to an environment function. -/
def writeEnv [DecidableEq K] {V : K → Type} (env : (k : K) → V k)
    (w : RowWrite K V) : (k : K) → V k :=
  fun k => if h : k = w.1 then h ▸ w.2 else env k

/-- Apply a list of row writes in order (later writes to the same key win). -/
def applyEnv [DecidableEq K] {V : K → Type} (env : (k : K) → V k)
    (ws : List (RowWrite K V)) : (k : K) → V k :=
  ws.foldl writeEnv env

@[simp] theorem writeEnv_self [DecidableEq K] {V : K → Type}
    (env : (k : K) → V k) (k : K) (v : V k) :
    writeEnv env ⟨k, v⟩ k = v := by
  simp [writeEnv]

@[simp] theorem writeEnv_ne [DecidableEq K] {V : K → Type}
    (env : (k : K) → V k) {k k' : K} (v : V k) (hne : k' ≠ k) :
    writeEnv env ⟨k, v⟩ k' = env k' := by
  simp [writeEnv, hne]

@[simp] theorem applyEnv_nil [DecidableEq K] {V : K → Type} (env : (k : K) → V k) :
    applyEnv env [] = env := rfl

@[simp] theorem applyEnv_cons [DecidableEq K] {V : K → Type} (env : (k : K) → V k)
    (w : RowWrite K V) (rest : List (RowWrite K V)) :
    applyEnv env (w :: rest) = applyEnv (writeEnv env w) rest := rfl

/-- **Write-footprint frame lemma.** Rows outside `ws.map (·.1)` are untouched. -/
theorem applyEnv_frame [DecidableEq K] {V : K → Type}
    (env : (k : K) → V k) (ws : List (RowWrite K V)) {k : K}
    (hnot : k ∉ ws.map (·.1)) :
    applyEnv env ws k = env k := by
  induction ws generalizing env with
  | nil => rfl
  | cons w rest ih =>
    simp only [List.map_cons, List.mem_cons, not_or] at hnot
    rw [applyEnv_cons, ih (writeEnv env w) hnot.2]
    exact writeEnv_ne env w.2 hnot.1

theorem applyEnv_append [DecidableEq K] {V : K → Type}
    (env : (k : K) → V k) (ws₁ ws₂ : List (RowWrite K V)) :
    applyEnv env (ws₁ ++ ws₂) = applyEnv (applyEnv env ws₁) ws₂ := by
  simp [applyEnv, List.foldl_append]

/-- If `k ∈ ws₂.map (·.1)`, the final value of `k` in `applyEnv env₂ ws₂` does
not depend on `env₁`'s writes `ws₁` when `k ∉ ws₁.map (·.1)` ... even simpler:
two disjoint write lists commute at every key! -/
theorem writeEnv_comm [DecidableEq K] {V : K → Type}
    (env : (k : K) → V k) (w₁ w₂ : RowWrite K V) (hne : w₁.1 ≠ w₂.1) :
    ∀ k, writeEnv (writeEnv env w₁) w₂ k = writeEnv (writeEnv env w₂) w₁ k := by
  intro k
  by_cases h1 : k = w₁.1
  · subst h1
    have h2 : w₁.1 ≠ w₂.1 := hne
    simp [writeEnv, h2]
  · by_cases h2 : k = w₂.1
    · subst h2
      have h1' : w₂.1 ≠ w₁.1 := Ne.symm hne
      simp [writeEnv, h1']
    · simp [writeEnv, h1, h2]

theorem applyEnv_congr [DecidableEq K] {V : K → Type}
    {env₁ env₂ : (k : K) → V k} (h : ∀ k, env₁ k = env₂ k)
    (ws : List (RowWrite K V)) :
    ∀ k, applyEnv env₁ ws k = applyEnv env₂ ws k := by
  have heq : env₁ = env₂ := funext h
  subst heq
  intro _
  rfl

theorem writeEnv_applyEnv_comm [DecidableEq K] {V : K → Type}
    (env : (k : K) → V k) (w : RowWrite K V) (ws : List (RowWrite K V))
    (hdisj : ∀ k ∈ ws.map (·.1), w.1 ≠ k) :
    ∀ k, applyEnv (writeEnv env w) ws k = writeEnv (applyEnv env ws) w k := by
  induction ws generalizing env with
  | nil => intro _; rfl
  | cons w' rest ih =>
    intro k
    simp only [List.map_cons, List.mem_cons] at hdisj
    have hne : w.1 ≠ w'.1 := hdisj w'.1 (Or.inl rfl)
    have hrest : ∀ k' ∈ rest.map (·.1), w.1 ≠ k' :=
      fun k' hk' => hdisj k' (Or.inr hk')
    rw [applyEnv_cons, applyEnv_cons]
    rw [applyEnv_congr (writeEnv_comm env w w' hne) rest k]
    exact ih (writeEnv env w') hrest k

/-- Disjoint write lists commute on every row key. -/
theorem applyEnv_comm [DecidableEq K] {V : K → Type}
    (env : (k : K) → V k) (ws₁ ws₂ : List (RowWrite K V))
    (hdisj : ∀ k ∈ ws₁.map (·.1), k ∉ ws₂.map (·.1)) :
    ∀ k, applyEnv (applyEnv env ws₁) ws₂ k = applyEnv (applyEnv env ws₂) ws₁ k := by
  induction ws₁ generalizing env with
  | nil => intro _; rfl
  | cons w rest ih =>
    intro k
    simp only [List.map_cons, List.mem_cons] at hdisj
    have hw : ∀ k' ∈ ws₂.map (·.1), w.1 ≠ k' := by
      intro k' hk' heq
      exact hdisj w.1 (Or.inl rfl) (heq ▸ hk')
    have hrest : ∀ k' ∈ rest.map (·.1), k' ∉ ws₂.map (·.1) :=
      fun k' hk' => hdisj k' (Or.inr hk')
    rw [applyEnv_cons, ih (writeEnv env w) hrest k, applyEnv_cons]
    exact applyEnv_congr (writeEnv_applyEnv_comm env w ws₂ hw) rest k

/-- A row-based transition step: reads rows via `Query`, returns an output `Ans`
and a list of row writes. -/
abbrev RowStep (K : Type) (V : K → Type) (Ans : Type) :=
  Query K V (Ans × List (RowWrite K V))

namespace RowStep

def rdFootprint {K : Type} {V : K → Type} {Ans : Type}
    (step : RowStep K V Ans) (env : (k : K) → V k) : List K :=
  step.reads env

def answer {K : Type} {V : K → Type} {Ans : Type}
    (step : RowStep K V Ans) (env : (k : K) → V k) : Ans :=
  (step.eval env).1

def writes {K : Type} {V : K → Type} {Ans : Type}
    (step : RowStep K V Ans) (env : (k : K) → V k) : List (RowWrite K V) :=
  (step.eval env).2

def wrFootprint {K : Type} {V : K → Type} {Ans : Type}
    (step : RowStep K V Ans) (env : (k : K) → V k) : List K :=
  (step.writes env).map (·.1)

def exec [DecidableEq K] {V : K → Type} {Ans : Type}
    (step : RowStep K V Ans) (env : (k : K) → V k) : ((k : K) → V k) × Ans :=
  let (ans, ws) := step.eval env
  (applyEnv env ws, ans)

/-- **The Frame Lemma.** An act's verdict (`answer`), its writes (`writes`), and
its read footprint itself depend only on the rows in `rdFootprint`. -/
theorem frame {K : Type} {V : K → Type} {Ans : Type}
    (step : RowStep K V Ans) {env₁ env₂ : (k : K) → V k}
    (h : ∀ k ∈ step.rdFootprint env₁, env₁ k = env₂ k) :
    step.answer env₁ = step.answer env₂ ∧
    step.writes env₁ = step.writes env₂ ∧
    step.rdFootprint env₁ = step.rdFootprint env₂ := by
  have ⟨he, hr⟩ := Query.frame step h
  exact ⟨congrArg Prod.fst he, congrArg Prod.snd he, hr⟩

/-- **Write Frame Lemma.** Rows outside `wrFootprint` are unchanged by `exec`. -/
theorem write_frame [DecidableEq K] {V : K → Type} {Ans : Type}
    (step : RowStep K V Ans) (env : (k : K) → V k) {k : K}
    (h : k ∉ step.wrFootprint env) :
    (step.exec env).1 k = env k :=
  applyEnv_frame env (step.writes env) h

/-- **Disjoint-Footprint Commutation (from the Frame Lemma).**
If `step₁`'s writes do not touch `step₂`'s reads or writes, and `step₂`'s writes
do not touch `step₁`'s reads, then running `step₁` then `step₂` gives both steps
the exact same answers and leaves every row with the exact same value as running
`step₂` then `step₁`. -/
theorem commute_of_disjoint [DecidableEq K] {V : K → Type} {Ans₁ Ans₂ : Type}
    (step₁ : RowStep K V Ans₁) (step₂ : RowStep K V Ans₂)
    (env : (k : K) → V k)
    (hW1R2 : ∀ k ∈ step₁.wrFootprint env, k ∉ step₂.rdFootprint env)
    (hW2R1 : ∀ k ∈ step₂.wrFootprint env, k ∉ step₁.rdFootprint env)
    (hW1W2 : ∀ k ∈ step₁.wrFootprint env, k ∉ step₂.wrFootprint env) :
    let (env₁, a₁) := step₁.exec env
    let (env₁₂, a₂') := step₂.exec env₁
    let (env₂, a₂) := step₂.exec env
    let (env₂₁, a₁') := step₁.exec env₂
    a₁' = a₁ ∧ a₂' = a₂ ∧ (∀ k, env₁₂ k = env₂₁ k) := by
  dsimp only [exec]
  -- step₂ sees the same read footprint after step₁'s writes
  have hag₂ : ∀ k ∈ step₂.rdFootprint env, env k = applyEnv env (step₁.writes env) k := by
    intro k hk
    symm
    apply applyEnv_frame
    intro hw
    exact hW1R2 k hw hk
  have ⟨hans₂, hwr₂, _⟩ := step₂.frame hag₂
  -- step₁ sees the same read footprint after step₂'s writes
  have hag₁ : ∀ k ∈ step₁.rdFootprint env, env k = applyEnv env (step₂.writes env) k := by
    intro k hk
    symm
    apply applyEnv_frame
    intro hw
    exact hW2R1 k hw hk
  have ⟨hans₁, hwr₁, _⟩ := step₁.frame hag₁
  unfold answer at hans₁ hans₂
  unfold writes at hwr₁ hwr₂
  refine ⟨hans₁.symm, hans₂.symm, ?_⟩
  intro k
  rw [← hwr₂, ← hwr₁]
  exact applyEnv_comm env (step₁.writes env) (step₂.writes env) hW1W2 k

end RowStep

end Fusion

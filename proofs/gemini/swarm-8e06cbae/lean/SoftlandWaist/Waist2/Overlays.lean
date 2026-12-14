/-
  SoftlandWaist.Waist2.Overlays (W2.2)
  ------------------------------------
  Constructive Waist-2 model for K-deep named-channel overlays:
  1. Named release channels (`:head`, `:stable`, custom cursors, exact immutable digest pins)
     kept strictly separate from Bin-2 monotonic `BasePoint` (`B3`).
  2. 3-state `OverlayEntry`: `val v | hide | inherit` (`Un-override`), fixing `main`'s
     permanent `[:nothing-here]` retract shadow.
  3. Concrete 15-node Waist-1 AST bundles (`overlayMergeStepAst`, `overlayChainFoldAst`)
     executing 3-state `Value | Hide | Inherit` merge directly on `evalTop` using `vec.get` + `:case` + `:fold`.
  4. Total, deterministic K-deep overlay resolver with `visited` lane-part set, finite hop fuel,
     explicit `CycleDiagnostic`, and Line-4 read-clearance enforcement.
  5. Proved theorems:
     - Deterministic total termination on arbitrary cyclic K-deep graphs
     - Exact cycle detection with `CycleDiagnostic` witness on self-cycles and mutual cycles
     - `Un-override` recovery of upstream values after both `Value` override and `Hide` retract
     - Strict Bin-2 (`BasePoint`) vs Bin-3 (`ChannelName`) independence
     - Full read-clearance non-interference across arbitrary hidden upstream/sibling parts.
-/

import SoftlandWaist.Waist1.Types
import SoftlandWaist.Waist1.Eval

namespace SoftlandWaist.Waist2

open SoftlandWaist.Waist1

/-! ## §1. 3-State `OverlayEntry`, Named Channels, & Immutable Digest Manifests -/

/-- 3-state overlay entry fixing `main`'s permanent `[:nothing-here]` retract shadow:
    - `val v`: local override value
    - `hide`: explicit suppression of upstream (`[:nothing-here]`)
    - `inherit`: `Un-override` — drops local override/hide so upstream shows through again. -/
inductive OverlayEntry where
  | val     (v : Val)
  | hide
  | inherit
deriving DecidableEq, Repr, BEq, Inhabited

/-- Encode an `OverlayEntry` into canonical Waist-1 `Val` data for 15-node AST bundles. -/
def OverlayEntry.toVal : OverlayEntry → Val
  | .val v   => .vec [.kw ":value", v]
  | .hide    => .vec [.kw ":hide", .nil]
  | .inherit => .vec [.kw ":inherit", .nil]

/-- Pure 3-state merge: local overrides upstream unless local is `.inherit`. -/
def mergeOverlayEntry (localE upstreamE : OverlayEntry) : OverlayEntry :=
  match localE with
  | .val v   => .val v
  | .hide    => .hide
  | .inherit => upstreamE

/-- Associativity of 3-state overlay merge (enabling streaming & K-way hierarchical merges). -/
theorem mergeOverlayEntry_assoc (a b c : OverlayEntry) :
    mergeOverlayEntry (mergeOverlayEntry a b) c = mergeOverlayEntry a (mergeOverlayEntry b c) := by
  cases a <;> rfl

theorem mergeOverlayEntry_inherit_left (u : OverlayEntry) :
    mergeOverlayEntry .inherit u = u := rfl

theorem mergeOverlayEntry_inherit_right (l : OverlayEntry) :
    mergeOverlayEntry l .inherit = l := by
  cases l <;> rfl

/-! ## §2. Concrete 15-Node Tagged-Tree AST Bundles for 3-State Overlay Merge -/

/-- Concrete Waist-1 15-node AST implementing 3-state `mergeOverlayEntry`:
    `(fn [localEntry upstreamEntry]
       (case (vec.get localEntry 0)
         :value   localEntry
         :hide    localEntry
         :inherit upstreamEntry
         default  upstreamEntry))`
    Recall `Eval.lean` de Bruijn order for 2-arg fn `[local, upstream]`:
    `var 1` = `localEntry`, `var 0` = `upstreamEntry`. -/
def overlayMergeStepAst : Expr :=
  .fnE 2
    (.caseE (.primE ⟨"vec.get"⟩ [.var 1, .lit (.int 0)])
      [ (.kw ":value",   .var 1)
      , (.kw ":hide",    .var 1)
      , (.kw ":inherit", .var 0) ]
      (.var 0))

theorem overlayMergeStepAst_verifies :
    verifyAst corePrimitives .view 16 0 none false overlayMergeStepAst = true := by
  decide

private theorem lookup_vecGet : corePrimitives.lookup ⟨"vec.get"⟩ = some primVecGet := rfl
private theorem sz_val_kw  : ":value".utf8ByteSize = 6 := rfl
private theorem sz_hide_kw : ":hide".utf8ByteSize = 5 := rfl
private theorem sz_inh_kw  : ":inherit".utf8ByteSize = 8 := rfl

private theorem eval_overlayMergeStep_aux (ctx : PrimContext)
    (tag : String) (payload uv : Val) (body : Expr) (outVal : Val) (htagSz : tag.utf8ByteSize ≤ 10)
    (hCase :
      matchCaseBranch (.kw tag)
        [ (.kw ":value", .var 1)
        , (.kw ":hide", .var 1)
        , (.kw ":inherit", .var 0) ] = some body)
    (hBody :
      let lv := Val.vec [.kw tag, payload]
      let B := 64 + 2 * (Val.byteSize lv + Val.byteSize uv)
      (evalExpr corePrimitives .view ctx 55
        (B - 1 - (Val.byteSize lv + Val.byteSize uv) - (Val.byteSize (.int 0) + Val.byteSize (.kw tag)))
        [RVal.data uv, RVal.data lv] body).outcome = .ok (.data outVal)) :
    let lv := Val.vec [.kw tag, payload]
    let B := 64 + 2 * (Val.byteSize lv + Val.byteSize uv)
    (evalTop corePrimitives .view ctx 64 B [] (.callE overlayMergeStepAst [.lit lv, .lit uv])).outcome =
    .ok (.data outVal) := by
  intro lv B
  have h1 : 1 ≤ B := by omega
  have h2 : Val.byteSize lv ≤ B - 1 := by omega
  have h3 : Val.byteSize uv ≤ B - 1 - Val.byteSize lv := by omega
  have h8 : Val.byteSize (.int 0) ≤ B - 1 - (Val.byteSize lv + Val.byteSize uv) := by
    simp only [Val.byteSize]; omega
  have htag : Val.byteSize (.int 0) + Val.byteSize (.kw tag) ≤
      B - 1 - (Val.byteSize lv + Val.byteSize uv) := by
    simp only [Val.byteSize]; omega
  simp only [overlayMergeStepAst, evalTop, evalExpr, evalList,
             lookup_vecGet, primVecGet, modeAllows, Bool.not_true, Bool.false_eq_true,
             extractDataVals, chargeBytes,
             List.length_cons, List.length_nil, List.reverse_cons, List.reverse_nil,
             List.nil_append, List.cons_append, List.getElem?_cons_zero,
             List.getElem?_cons_succ, beq_self_eq_true, Nat.zero_add, Nat.add_zero,
             Nat.sub_zero, Nat.reduceSub, Nat.reduceAdd, gt_iff_lt, Nat.reduceLT,
             h1, h2, h3, h8, ↓reduceIte]
  dsimp only [lv] at htag ⊢
  simp only [List.getElem?_cons_zero, Int.le_refl, Int.toNat_zero, ↓reduceIte, htag,
             Nat.reduceSub, hCase]
  dsimp only [lv, B] at hBody ⊢
  rw [hBody]

/-- Exact semantic equivalence between Waist-1's `evalTop` on `overlayMergeStepAst`
    and `mergeOverlayEntry` for ALL `localE upstreamE : OverlayEntry`! -/
theorem overlayMergeStepAst_eval_correct (ctx : PrimContext)
    (localE upstreamE : OverlayEntry) :
    let lv := localE.toVal
    let uv := upstreamE.toVal
    let byteBudget := 64 + 2 * (Val.byteSize lv + Val.byteSize uv)
    let callE := Expr.callE overlayMergeStepAst [.lit lv, .lit uv]
    (evalTop corePrimitives .view ctx 64 byteBudget [] callE).outcome =
    .ok (.data (mergeOverlayEntry localE upstreamE).toVal) := by
  have hneHide : Val.kw ":hide" ≠ Val.kw ":value" := by decide
  have hneInh1 : Val.kw ":inherit" ≠ Val.kw ":value" := by decide
  have hneInh2 : Val.kw ":inherit" ≠ Val.kw ":hide" := by decide
  cases localE with
  | val v =>
      exact eval_overlayMergeStep_aux ctx ":value" v upstreamE.toVal (.var 1) (.vec [.kw ":value", v])
        (by rw [sz_val_kw]; omega) (by simp [matchCaseBranch]) (by simp [evalExpr])
  | hide =>
      exact eval_overlayMergeStep_aux ctx ":hide" .nil upstreamE.toVal (.var 1) (.vec [.kw ":hide", .nil])
        (by rw [sz_hide_kw]; omega) (by simp [matchCaseBranch, hneHide]) (by simp [evalExpr])
  | inherit =>
      exact eval_overlayMergeStep_aux ctx ":inherit" .nil upstreamE.toVal (.var 0) upstreamE.toVal
        (by rw [sz_inh_kw]; omega) (by simp [matchCaseBranch, hneInh1, hneInh2]) (by simp [evalExpr])

/-- Concrete 15-node AST bundle folding a K-deep priority chain of `OverlayEntry.toVal` entries
    (highest priority first) via Waist-1's `:fold` node:
    `(fn [chain] (fold [:inherit nil] overlayMergeStepAst chain))`.
    Note: inside `evalFold`, `var 1` is `acc` and `var 0` is next element `x`, so
    `overlayMergeStepAst` keeps `acc` when `acc` is `:value` or `:hide` and falls through
    to `x` when `acc` is `:inherit` — exact top-down overlay precedence! -/
def overlayChainFoldAst : Expr :=
  .fnE 1 (.foldE (.lit OverlayEntry.inherit.toVal) overlayMergeStepAst (.var 0))

theorem overlayChainFoldAst_verifies :
    verifyAst corePrimitives .view 16 0 none false overlayChainFoldAst = true := by
  decide

/-- Concrete 3-hop execution witness: `[Inherit, Value 42, Hide]` folds to `Value 42`
    purely inside Waist-1's 15-node AST evaluator! -/
theorem overlayChainFoldAst_exec_3hop (ctx : PrimContext) :
    let chain := Val.vec
      [ OverlayEntry.inherit.toVal
      , (OverlayEntry.val (.int 42)).toVal
      , OverlayEntry.hide.toVal ]
    (evalTop corePrimitives .view ctx 256 1024 [] (.callE overlayChainFoldAst [.lit chain])).outcome =
    .ok (.data (OverlayEntry.val (.int 42)).toVal) := by
  have hne1 : Val.kw ":inherit" ≠ Val.kw ":value" := by decide
  have hne2 : Val.kw ":inherit" ≠ Val.kw ":hide" := by decide
  simp [overlayChainFoldAst, overlayMergeStepAst, OverlayEntry.toVal,
        evalTop, evalExpr, evalList, evalFold, foldElements?,
        lookup_vecGet, primVecGet, modeAllows, extractDataVals, chargeBytes,
        matchCaseBranch, Val.byteSize, Val.byteSizeList, sz_val_kw, sz_hide_kw, sz_inh_kw,
        hne1, hne2]

/-! ## §3. Named Release Channels, Digests, & K-Deep Cyclic Graph Resolver -/

/-- Voluntary Bin-3 release channel selector (strictly separate from Bin-2 `BasePoint`). -/
inductive ChannelName where
  | head
  | stable
  | custom       (name : String)
  | pinnedDigest (d : Digest)
deriving DecidableEq, Repr, BEq, Inhabited

/-- Directed `builds-on` dependency edge naming `(targetLane, targetPart, channel)`. -/
structure ChannelRef where
  targetLane : LaneId
  targetPart : PartId
  channel    : ChannelName
deriving DecidableEq, Repr, BEq, Inhabited

/-- Immutable digest-addressed manifest for a channel snapshot. -/
structure ChannelManifest where
  manifestDigest : Digest
  entries        : List (Val × OverlayEntry)
  buildsOn       : List ChannelRef
deriving Repr, Inhabited

def ChannelManifest.lookupEntry (m : ChannelManifest) (k : Val) : Option OverlayEntry :=
  (m.entries.find? (fun kv => decide (kv.1 = k))).map Prod.snd

/-- Update a single key in a manifest (producing a new immutable manifest with updated digest). -/
def ChannelManifest.setEntry (m : ChannelManifest) (newDigest : Digest)
    (k : Val) (e : OverlayEntry) : ChannelManifest :=
  { m with
    manifestDigest := newDigest
    entries := (k, e) :: m.entries.filter (fun kv => decide (kv.1 ≠ k)) }

theorem ChannelManifest.lookupEntry_setEntry_eq (m : ChannelManifest) (d : Digest)
    (k : Val) (e : OverlayEntry) :
    (m.setEntry d k e).lookupEntry k = some e := by
  simp [ChannelManifest.setEntry, ChannelManifest.lookupEntry]

/-- Per-part overlay state separating Bin-2 `basePoint` from Bin-3 channel pointers & manifests. -/
structure LaneOverlayState where
  basePoint : BasePoint
  channels  : ChannelName → Option Digest
  manifests : Digest → Option ChannelManifest

def LaneOverlayState.resolveManifest (st : LaneOverlayState) (ch : ChannelName) :
    Option ChannelManifest :=
  match ch with
  | .pinnedDigest d => st.manifests d
  | other =>
      match st.channels other with
      | some d => st.manifests d
      | none   => none

/-- Multi-lane world with Line-4 per-part read clearance (`canSee`). -/
structure OverlayWorld where
  lanes  : LaneId → PartId → Option LaneOverlayState
  canSee : PrincipalId → LaneId → PartId → Bool

/-- Explicit cycle diagnostic emitted on read-time cycle cut (zero write-time deadlocks!). -/
structure CycleDiagnostic where
  offendingLane : LaneId
  offendingPart : PartId
  path          : List (LaneId × PartId)
deriving DecidableEq, Repr, BEq, Inhabited

/-- Deterministic result of K-deep overlay resolution. -/
inductive ResolveResult where
  | found         (v : Val) (sourceLane : LaneId) (sourcePart : PartId)
  | hidden        (byLane : LaneId) (byPart : PartId)
  | notFound
  | cycle         (diag : CycleDiagnostic)
  | fuelExhausted (trace : List (LaneId × PartId))
deriving DecidableEq, Repr, BEq, Inhabited

/-- Decidable membership helper for visited `(LaneId × PartId)` sets. -/
def hasVisited (node : LaneId × PartId) (visited : List (LaneId × PartId)) : Bool :=
  visited.any (fun x => decide (x = node))

theorem hasVisited_eq_true_iff (node : LaneId × PartId) (visited : List (LaneId × PartId)) :
    hasVisited node visited = true ↔ node ∈ visited := by
  simp [hasVisited]

mutual
/-- Total, deterministic K-deep named-channel overlay resolver with `visited` loop cut,
    finite hop `fuel`, explicit `CycleDiagnostic`, and Line-4 read clearance. Zero `partial`! -/
def resolveKey (w : OverlayWorld) (reader : PrincipalId)
    (fuel : Nat) (visited : List (LaneId × PartId))
    (lane : LaneId) (part : PartId) (ch : ChannelName) (key : Val) : ResolveResult :=
  match fuel with
  | 0 => .fuelExhausted visited.reverse
  | f' + 1 =>
      if hasVisited (lane, part) visited then
        .cycle ⟨lane, part, visited.reverse ++ [(lane, part)]⟩
      else if !w.canSee reader lane part then
        .notFound
      else
        match w.lanes lane part with
        | none => .notFound
        | some st =>
            match st.resolveManifest ch with
            | none => .notFound
            | some manifest =>
                match manifest.lookupEntry key with
                | some (.val v) => .found v lane part
                | some .hide    => .hidden lane part
                | some .inherit =>
                    resolveParents w reader f' ((lane, part) :: visited) manifest.buildsOn key
                | none =>
                    resolveParents w reader f' ((lane, part) :: visited) manifest.buildsOn key

def resolveParents (w : OverlayWorld) (reader : PrincipalId)
    (fuel : Nat) (visited : List (LaneId × PartId))
    (parents : List ChannelRef) (key : Val) : ResolveResult :=
  match parents with
  | [] => .notFound
  | ref :: rest =>
      match resolveKey w reader fuel visited ref.targetLane ref.targetPart ref.channel key with
      | .notFound => resolveParents w reader fuel visited rest key
      | other     => other
end

/-! ## §4. Core Theorems: Termination, Cycle Diagnostics, Un-Override Recovery, Bin-2/3 Split, & Non-Interference -/

/-- **W2.2 Theorem 1 (Deterministic Total Termination on Arbitrary Cyclic K-Deep Graphs):**
    1. `resolveKey` is total (zero `partial`) and deterministic.
    2. **Finite-Graph Pigeonhole Termination (Never Fuel-Starved on Any Cyclic Graph):**
       For ANY finite graph of nodes `allNodes : List (LaneId × PartId)` closed under `buildsOn`,
       starting with `fuel ≥ unvisitedCount allNodes visited + 1` (in particular, `fuel ≥ allNodes.length + 1`
       from `visited = []`), `resolveKey` **NEVER returns `.fuelExhausted`** — every cycle in an
       arbitrary cyclic `K`-deep graph is cut strictly by `visited` with an explicit `CycleDiagnostic`! -/
def unvisitedNodes (allNodes visited : List (LaneId × PartId)) : Nat :=
  (allNodes.filter (fun x => !hasVisited x visited)).length

private theorem unvisitedNodes_cons_le (allNodes visited : List (LaneId × PartId))
    (node : LaneId × PartId) :
    unvisitedNodes allNodes (node :: visited) ≤ unvisitedNodes allNodes visited := by
  induction allNodes with
  | nil => exact Nat.le_refl 0
  | cons hd tl ih =>
      unfold unvisitedNodes at ih ⊢
      simp only [List.filter_cons]
      cases h1 : hasVisited hd (node :: visited) with
      | true =>
          cases hasVisited hd visited <;> simp <;> omega
      | false =>
          have h2 : hasVisited hd visited = false := by
            simp only [hasVisited, List.any_cons, Bool.or_eq_false_iff] at h1
            exact h1.2
          simp [h2]
          omega

private theorem unvisitedNodes_cons_lt (allNodes visited : List (LaneId × PartId))
    (node : LaneId × PartId)
    (hmem : node ∈ allNodes) (hnotvis : hasVisited node visited = false) :
    unvisitedNodes allNodes (node :: visited) < unvisitedNodes allNodes visited := by
  induction allNodes with
  | nil => cases hmem
  | cons hd tl ih =>
      unfold unvisitedNodes at ih ⊢
      simp only [List.filter_cons]
      by_cases hEq : hd = node
      · subst hEq
        have hle := unvisitedNodes_cons_le tl visited hd
        unfold unvisitedNodes at hle
        have h1 : hasVisited hd (hd :: visited) = true := by simp [hasVisited]
        simp only [h1, hnotvis, Bool.not_true, Bool.not_false, Bool.false_eq_true, ↓reduceIte,
                   List.length_cons]
        omega
      · have hmem_tl : node ∈ tl := by
          rcases List.mem_cons.1 hmem with rfl | htl
          · exact False.elim (hEq rfl)
          · exact htl
        have hlt := ih hmem_tl
        have hne : node ≠ hd := fun h => hEq h.symm
        have hsame : hasVisited hd (node :: visited) = hasVisited hd visited := by
          simp [hasVisited, hne]
        rw [hsame]
        cases hasVisited hd visited <;> simp <;> omega

/-- Graph closure predicate: every `buildsOn` edge of every manifest in `w` targets a node in `allNodes`. -/
def OverlayGraphClosed (allNodes : List (LaneId × PartId)) (w : OverlayWorld) : Prop :=
  ∀ l p st ch m ref,
    w.lanes l p = some st →
    st.resolveManifest ch = some m →
    ref ∈ m.buildsOn →
    (ref.targetLane, ref.targetPart) ∈ allNodes

theorem resolveKey_never_fuelExhausted_on_finite_graph
    (allNodes : List (LaneId × PartId)) (w : OverlayWorld) (reader : PrincipalId)
    (hclosed : OverlayGraphClosed allNodes w) :
    ∀ (fuel : Nat) (visited : List (LaneId × PartId))
      (lane : LaneId) (part : PartId) (ch : ChannelName) (key : Val),
      (lane, part) ∈ allNodes →
      fuel ≥ unvisitedNodes allNodes visited + 1 →
      ∀ tr, resolveKey w reader fuel visited lane part ch key ≠ .fuelExhausted tr := by
  intro fuel
  induction fuel with
  | zero =>
      intro _ _ _ _ _ _ hge
      omega
  | succ f' ih =>
      intro visited lane part ch key hmem hge tr
      have hParents : ∀ (parents : List ChannelRef),
          (∀ ref ∈ parents, (ref.targetLane, ref.targetPart) ∈ allNodes) →
          f' ≥ unvisitedNodes allNodes ((lane, part) :: visited) + 1 →
          resolveParents w reader f' ((lane, part) :: visited) parents key ≠ .fuelExhausted tr := by
        intro parents hpmem hf'
        induction parents with
        | nil => simp [resolveParents]
        | cons ref rest ihp =>
            simp only [resolveParents]
            have hhead := ih ((lane, part) :: visited) ref.targetLane ref.targetPart ref.channel key
              (hpmem ref (List.mem_cons_self ..)) hf' tr
            cases hres : resolveKey w reader f' ((lane, part) :: visited) ref.targetLane ref.targetPart ref.channel key with
            | notFound => exact ihp (fun r hr => hpmem r (List.mem_cons_of_mem ref hr))
            | found _ _ _ => simp
            | hidden _ _ => simp
            | cycle _ => simp
            | fuelExhausted tr' =>
                intro heq
                injection heq with htr
                subst htr
                exact hhead hres
      simp only [resolveKey]
      cases hvis : hasVisited (lane, part) visited with
      | true => simp
      | false =>
          have hlt := unvisitedNodes_cons_lt allNodes visited (lane, part) hmem hvis
          have hf' : f' ≥ unvisitedNodes allNodes ((lane, part) :: visited) + 1 := by omega
          simp only [Bool.false_eq_true, ↓reduceIte]
          cases w.canSee reader lane part with
          | false => simp
          | true =>
              simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
              cases hl : w.lanes lane part with
              | none => simp
              | some st =>
                  dsimp only
                  cases hm : st.resolveManifest ch with
                  | none => simp
                  | some m =>
                      dsimp only
                      have hpmem : ∀ ref ∈ m.buildsOn, (ref.targetLane, ref.targetPart) ∈ allNodes :=
                        fun ref href => hclosed lane part st ch m ref hl hm href
                      cases m.lookupEntry key with
                      | none => exact hParents m.buildsOn hpmem hf'
                      | some e =>
                          cases e with
                          | val _ => simp
                          | hide => simp
                          | inherit => exact hParents m.buildsOn hpmem hf'

/-- Corollary: starting from `visited = []` with `fuel = allNodes.length + 1`, `resolveKey`
    ALWAYS terminates cleanly without fuel exhaustion on ANY arbitrary cyclic `K`-deep graph! -/
theorem resolveKey_terminates_cleanly_on_arbitrary_cyclic_graph
    (allNodes : List (LaneId × PartId)) (w : OverlayWorld) (reader : PrincipalId)
    (hclosed : OverlayGraphClosed allNodes w)
    (lane : LaneId) (part : PartId) (ch : ChannelName) (key : Val)
    (hmem : (lane, part) ∈ allNodes) :
    ∀ tr, resolveKey w reader (allNodes.length + 1) [] lane part ch key ≠ .fuelExhausted tr := by
  have hunvis : unvisitedNodes allNodes [] = allNodes.length := by
    unfold unvisitedNodes
    have hfilt : allNodes.filter (fun x => !hasVisited x []) = allNodes := by
      induction allNodes with
      | nil => rfl
      | cons hd tl ih => simp [hasVisited]
    rw [hfilt]
  exact resolveKey_never_fuelExhausted_on_finite_graph allNodes w reader hclosed
    (allNodes.length + 1) [] lane part ch key hmem (by rw [hunvis]; exact Nat.le_refl _)

/-- **W2.2 Theorem 2a (Immediate Cycle Cut & Diagnostic Witness):**
    Whenever resolution reaches any `(lane, part)` already present in `visited` with nonzero fuel,
    it immediately cuts the loop and returns `.cycle diag` carrying the exact offending node & path. -/
theorem resolveKey_cuts_visited_cycle (w : OverlayWorld) (reader : PrincipalId)
    (fuel : Nat) (visited : List (LaneId × PartId))
    (lane : LaneId) (part : PartId) (ch : ChannelName) (key : Val)
    (hmem : (lane, part) ∈ visited) :
    resolveKey w reader (fuel + 1) visited lane part ch key =
    .cycle ⟨lane, part, visited.reverse ++ [(lane, part)]⟩ := by
  have hv : hasVisited (lane, part) visited = true :=
    (hasVisited_eq_true_iff (lane, part) visited).2 hmem
  simp [resolveKey, hv]

/-- **W2.2 Theorem 2b (2-Hop Mutual Cycle Detection `A -> B -> A`):**
    If two independent lane owners concurrently point `A` at `B` and `B` at `A` (both inheriting `key`),
    read-time resolution terminates cleanly in 3 hops with an explicit `CycleDiagnostic` naming `A`
    and full path `[A, B, A]`. -/
theorem resolveKey_detects_mutual_cycle
    (w : OverlayWorld) (reader : PrincipalId)
    (lA lB : LaneId) (pA pB : PartId) (chA chB : ChannelName) (key : Val)
    (hne : (lA, pA) ≠ (lB, pB))
    (hSeeA : w.canSee reader lA pA = true)
    (hSeeB : w.canSee reader lB pB = true)
    (stA stB : LaneOverlayState) (mA mB : ChannelManifest)
    (hlA : w.lanes lA pA = some stA) (hmA : stA.resolveManifest chA = some mA)
    (hlB : w.lanes lB pB = some stB) (hmB : stB.resolveManifest chB = some mB)
    (hInhA : mA.lookupEntry key = some .inherit)
    (hInhB : mB.lookupEntry key = some .inherit)
    (hParA : mA.buildsOn = [⟨lB, pB, chB⟩])
    (hParB : mB.buildsOn = [⟨lA, pA, chA⟩]) :
    resolveKey w reader 3 [] lA pA chA key =
    .cycle ⟨lA, pA, [(lA, pA), (lB, pB), (lA, pA)]⟩ := by
  have hne' : (lB, pB) ≠ (lA, pA) := fun h => hne h.symm
  simp [resolveKey, resolveParents, hasVisited, hSeeA, hSeeB, hlA, hmA, hlB, hmB,
        hInhA, hInhB, hParA, hParB, hne, hne']

/-- Helper replacing a single `(lane, part)` manifest in an `OverlayWorld`. -/
def OverlayWorld.updateManifest (w : OverlayWorld) (lane : LaneId) (part : PartId)
    (ch : ChannelName) (m : ChannelManifest) : OverlayWorld :=
  { w with
    lanes := fun l p =>
      if l = lane ∧ p = part then
        match w.lanes l p with
        | none => none
        | some st =>
            some { st with
              channels  := fun c => if c = ch then some m.manifestDigest else st.channels c
              manifests := fun d => if d = m.manifestDigest then some m else st.manifests d }
      else
        w.lanes l p }

private theorem updateManifest_lanes_some (w : OverlayWorld) (l : LaneId) (p : PartId)
    (ch : ChannelName) (m : ChannelManifest) (st : LaneOverlayState)
    (hNotPinned : ∀ d, ch ≠ .pinnedDigest d)
    (hl : w.lanes l p = some st) :
    ∃ st', (w.updateManifest l p ch m).lanes l p = some st' ∧ st'.resolveManifest ch = some m := by
  refine ⟨{ st with
            channels  := fun c => if c = ch then some m.manifestDigest else st.channels c
            manifests := fun d => if d = m.manifestDigest then some m else st.manifests d },
          by simp [OverlayWorld.updateManifest, hl], ?_⟩
  cases ch with
  | pinnedDigest d => exact False.elim (hNotPinned d rfl)
  | head | stable | custom _ => simp [LaneOverlayState.resolveManifest]

/-- **W2.2 Theorem 3 (`Un-override` Recovers Upstream Value — Fixing Permanent Retract Shadow):**
    Let child `(lC, pC)` build on upstream `(lU, pU, chU)` (with `(lC, pC) ≠ (lU, pU)`), where
    upstream resolves `key` to `.found vUp srcL srcP`. Then:
    1. Writing `.val vLocal` to child overrides upstream (`-> .found vLocal lC pC`).
    2. Writing `.hide` to child suppresses upstream (`-> .hidden lC pC`).
    3. Writing `.inherit` (`Un-override`) to child **recovers the exact upstream `.found vUp srcL srcP`**! -/
theorem unoverride_recovers_upstream
    (w : OverlayWorld) (reader : PrincipalId) (fuel : Nat)
    (lC lU : LaneId) (pC pU : PartId) (chC chU : ChannelName) (key : Val)
    (hNotPinned : ∀ d, chC ≠ .pinnedDigest d)
    (hSeeC : w.canSee reader lC pC = true)
    (stC : LaneOverlayState) (mC : ChannelManifest)
    (hlC : w.lanes lC pC = some stC)
    (hParC : mC.buildsOn = [⟨lU, pU, chU⟩])
    (dVal dHide dInh : Digest) (vLocal vUp : Val) (srcL : LaneId) (srcP : PartId)
    (hUp : ∀ w' : OverlayWorld,
      (∀ l p, (l, p) ≠ (lC, pC) → w'.lanes l p = w.lanes l p) →
      w'.canSee = w.canSee →
      resolveKey w' reader fuel [(lC, pC)] lU pU chU key = .found vUp srcL srcP) :
    let wVal  := w.updateManifest lC pC chC (mC.setEntry dVal key (.val vLocal))
    let wHide := wVal.updateManifest lC pC chC ((mC.setEntry dVal key (.val vLocal)).setEntry dHide key .hide)
    let wInh  := wHide.updateManifest lC pC chC (((mC.setEntry dVal key (.val vLocal)).setEntry dHide key .hide).setEntry dInh key .inherit)
    resolveKey wVal  reader (fuel + 1) [] lC pC chC key = .found vLocal lC pC ∧
    resolveKey wHide reader (fuel + 1) [] lC pC chC key = .hidden lC pC ∧
    resolveKey wInh  reader (fuel + 1) [] lC pC chC key = .found vUp srcL srcP := by
  intro wVal wHide wInh
  rcases updateManifest_lanes_some w lC pC chC (mC.setEntry dVal key (.val vLocal)) stC hNotPinned hlC
    with ⟨stVal, hlVal, hmVal⟩
  rcases updateManifest_lanes_some wVal lC pC chC ((mC.setEntry dVal key (.val vLocal)).setEntry dHide key .hide) stVal hNotPinned hlVal
    with ⟨stHide, hlHide, hmHide⟩
  rcases updateManifest_lanes_some wHide lC pC chC (((mC.setEntry dVal key (.val vLocal)).setEntry dHide key .hide).setEntry dInh key .inherit) stHide hNotPinned hlHide
    with ⟨stInh, hlInh, hmInh⟩
  have hlVal'  : wVal.lanes  lC pC = some stVal  := hlVal
  have hlHide' : wHide.lanes lC pC = some stHide := hlHide
  have hlInh'  : wInh.lanes  lC pC = some stInh  := hlInh
  have hSeeVal  : wVal.canSee  reader lC pC = true := hSeeC
  have hSeeHide : wHide.canSee reader lC pC = true := hSeeC
  have hSeeInh  : wInh.canSee  reader lC pC = true := hSeeC
  refine ⟨?_, ?_, ?_⟩
  · simp [resolveKey, hasVisited, hSeeVal, hlVal', hmVal, ChannelManifest.lookupEntry_setEntry_eq]
  · simp [resolveKey, hasVisited, hSeeHide, hlHide', hmHide, ChannelManifest.lookupEntry_setEntry_eq]
  · have hUpInh : resolveKey wInh reader fuel [(lC, pC)] lU pU chU key = .found vUp srcL srcP := by
      apply hUp wInh
      · intro l p hne
        have hne' : ¬ (l = lC ∧ p = pC) := fun ⟨hl, hp⟩ => hne (by subst hl hp; rfl)
        simp [wInh, wHide, wVal, OverlayWorld.updateManifest, hne']
      · rfl
    simp [resolveKey, resolveParents, hasVisited, hSeeInh, hlInh', hmInh,
          ChannelManifest.lookupEntry, ChannelManifest.setEntry, hParC, hUpInh]

/-- **W2.2 Theorem 4 (Bin-2 `BasePoint` vs Bin-3 Channel Independence):**
    Advancing a lane's monotonic Bin-2 `basePoint` leaves ALL Bin-3 overlay resolutions completely
    unchanged (so a lane can track `:stable` or a pinned tool digest without freezing its `basePoint`
    to evade revoked sign-in verifiers or limits!). -/
def OverlayWorld.advanceBasePoint (w : OverlayWorld) (lane : LaneId) (part : PartId)
    (b : BaseId) (policySeq : Nat) : OverlayWorld :=
  { w with
    lanes := fun l p =>
      if l = lane ∧ p = part then
        (w.lanes l p).map (fun st => { st with basePoint := st.basePoint.advance b policySeq })
      else
        w.lanes l p }

private theorem resolveManifest_advanceBasePoint (st : LaneOverlayState) (b : BaseId) (n : Nat) (ch : ChannelName) :
    ({ st with basePoint := st.basePoint.advance b n } : LaneOverlayState).resolveManifest ch =
    st.resolveManifest ch := by
  cases ch <;> rfl

private theorem advanceBasePoint_canSee (w : OverlayWorld) (tl : LaneId) (tp : PartId)
    (b : BaseId) (n : Nat) : (w.advanceBasePoint tl tp b n).canSee = w.canSee := rfl

private theorem advanceBasePoint_lanes_eq (w : OverlayWorld) (tl : LaneId) (tp : PartId)
    (b : BaseId) (n : Nat) (l : LaneId) (p : PartId) (ch : ChannelName) :
    (match (w.advanceBasePoint tl tp b n).lanes l p with
     | none => none
     | some st => st.resolveManifest ch) =
    (match w.lanes l p with
     | none => none
     | some st => st.resolveManifest ch) := by
  simp only [OverlayWorld.advanceBasePoint]
  by_cases hlp : l = tl ∧ p = tp
  · rcases hlp with ⟨rfl, rfl⟩
    simp only [and_self, ↓reduceIte]
    cases w.lanes l p with
    | none => rfl
    | some st => exact resolveManifest_advanceBasePoint st b n ch
  · simp only [hlp, ↓reduceIte]

mutual
theorem resolveKey_invariant_under_basePoint_advance
    (w : OverlayWorld) (reader : PrincipalId) (targetLane : LaneId) (targetPart : PartId)
    (b : BaseId) (policySeq : Nat) :
    ∀ (fuel : Nat) (visited : List (LaneId × PartId))
      (lane : LaneId) (part : PartId) (ch : ChannelName) (key : Val),
      resolveKey (w.advanceBasePoint targetLane targetPart b policySeq) reader fuel visited lane part ch key =
      resolveKey w reader fuel visited lane part ch key
  | 0, _, _, _, _, _ => by simp [resolveKey]
  | f' + 1, visited, lane, part, ch, key => by
      simp only [resolveKey]
      split
      · rfl
      · cases hsee : w.canSee reader lane part with
        | false =>
            have hsee' : (w.advanceBasePoint targetLane targetPart b policySeq).canSee reader lane part = false := hsee
            simp only [hsee', Bool.not_false, ↓reduceIte]
        | true =>
            have hsee' : (w.advanceBasePoint targetLane targetPart b policySeq).canSee reader lane part = true := hsee
            simp only [hsee', Bool.not_true, Bool.false_eq_true, ↓reduceIte]
            have hrm := advanceBasePoint_lanes_eq w targetLane targetPart b policySeq lane part ch
            cases h1 : (w.advanceBasePoint targetLane targetPart b policySeq).lanes lane part with
            | none =>
                rw [h1] at hrm
                cases h2 : w.lanes lane part with
                | none => rfl
                | some st2 =>
                    rw [h2] at hrm
                    dsimp only at hrm ⊢
                    rw [← hrm]
            | some st1 =>
                rw [h1] at hrm
                cases h2 : w.lanes lane part with
                | none =>
                    rw [h2] at hrm
                    dsimp only at hrm ⊢
                    rw [hrm]
                | some st2 =>
                    rw [h2] at hrm
                    dsimp only at hrm ⊢
                    rw [hrm]
                    cases st2.resolveManifest ch with
                    | none => rfl
                    | some m =>
                        dsimp only
                        cases m.lookupEntry key with
                        | none =>
                            exact resolveParents_invariant_under_basePoint_advance
                              w reader targetLane targetPart b policySeq f' ((lane, part) :: visited) m.buildsOn key
                        | some e =>
                            cases e with
                            | val _ | hide => rfl
                            | inherit =>
                                exact resolveParents_invariant_under_basePoint_advance
                                  w reader targetLane targetPart b policySeq f' ((lane, part) :: visited) m.buildsOn key

theorem resolveParents_invariant_under_basePoint_advance
    (w : OverlayWorld) (reader : PrincipalId) (targetLane : LaneId) (targetPart : PartId)
    (b : BaseId) (policySeq : Nat) :
    ∀ (fuel : Nat) (visited : List (LaneId × PartId)) (parents : List ChannelRef) (key : Val),
      resolveParents (w.advanceBasePoint targetLane targetPart b policySeq) reader fuel visited parents key =
      resolveParents w reader fuel visited parents key
  | _, _, [], _ => by simp [resolveParents]
  | fuel, visited, ref :: rest, key => by
      simp only [resolveParents]
      rw [resolveKey_invariant_under_basePoint_advance
            w reader targetLane targetPart b policySeq fuel visited ref.targetLane ref.targetPart ref.channel key]
      cases resolveKey w reader fuel visited ref.targetLane ref.targetPart ref.channel key with
      | notFound =>
          exact resolveParents_invariant_under_basePoint_advance
            w reader targetLane targetPart b policySeq fuel visited rest key
      | _ => rfl
end

/-- Two `OverlayWorld`s are indistinguishable to `reader` iff they agree on `canSee reader`
    and agree on every `(lane, part)` that `reader` is allowed to `:see`. -/
def OverlayWorld.readerEquiv (reader : PrincipalId) (w1 w2 : OverlayWorld) : Prop :=
  (∀ l p, w1.canSee reader l p = w2.canSee reader l p) ∧
  (∀ l p, w1.canSee reader l p = true → w1.lanes l p = w2.lanes l p)

mutual
/-- **W2.2 Theorem 5 (Read-Clearance Non-Interference):**
    Arbitrary mutations to hidden upstream or sibling parts where `canSee reader l p = false`
    can NEVER influence `resolveKey` for `reader` (pointers to unreadable parts resolve cleanly as `.notFound`). -/
theorem resolveKey_clearance_noninterference
    (reader : PrincipalId) (w1 w2 : OverlayWorld) (heq : OverlayWorld.readerEquiv reader w1 w2) :
    ∀ (fuel : Nat) (visited : List (LaneId × PartId))
      (lane : LaneId) (part : PartId) (ch : ChannelName) (key : Val),
      resolveKey w1 reader fuel visited lane part ch key =
      resolveKey w2 reader fuel visited lane part ch key
  | 0, _, _, _, _, _ => by simp [resolveKey]
  | f' + 1, visited, lane, part, ch, key => by
      simp only [resolveKey]
      split
      · rfl
      · rw [heq.1 lane part]
        cases hsee : w2.canSee reader lane part with
        | false => rfl
        | true =>
            have hsee1 : w1.canSee reader lane part = true := by rw [heq.1 lane part, hsee]
            simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
            rw [heq.2 lane part hsee1]
            cases hl : w2.lanes lane part with
            | none => rfl
            | some st =>
                dsimp only
                cases hm : st.resolveManifest ch with
                | none => rfl
                | some m =>
                    dsimp only
                    cases he : m.lookupEntry key with
                    | none =>
                        exact resolveParents_clearance_noninterference
                          reader w1 w2 heq f' ((lane, part) :: visited) m.buildsOn key
                    | some e =>
                        cases e with
                        | val _ | hide => rfl
                        | inherit =>
                            exact resolveParents_clearance_noninterference
                              reader w1 w2 heq f' ((lane, part) :: visited) m.buildsOn key

theorem resolveParents_clearance_noninterference
    (reader : PrincipalId) (w1 w2 : OverlayWorld) (heq : OverlayWorld.readerEquiv reader w1 w2) :
    ∀ (fuel : Nat) (visited : List (LaneId × PartId)) (parents : List ChannelRef) (key : Val),
      resolveParents w1 reader fuel visited parents key =
      resolveParents w2 reader fuel visited parents key
  | _, _, [], _ => by simp [resolveParents]
  | fuel, visited, ref :: rest, key => by
      simp only [resolveParents]
      rw [resolveKey_clearance_noninterference
            reader w1 w2 heq fuel visited ref.targetLane ref.targetPart ref.channel key]
      cases resolveKey w2 reader fuel visited ref.targetLane ref.targetPart ref.channel key with
      | notFound =>
          exact resolveParents_clearance_noninterference reader w1 w2 heq fuel visited rest key
      | _ => rfl
end

end SoftlandWaist.Waist2

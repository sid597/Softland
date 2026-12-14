/-
  SoftlandWaist.Waist2.LiveIndexes (W2.7)
  ---------------------------------------
  Constructive Waist-2 model for live materialized indexes (`Data Fold -> Bucketed PState
  -> Electric / WebGPU`, zero middle-tier cache):
  1. Concrete Discourse Graph domain model (`Question`, `Claim`, `Evidence`, `Source` nodes
     and `Informs`, `Supports`, `Opposes`, `Cites` epistemic edges) materialized into bucketed
     `[group-key, entry-key]` structures matching `$$lane-index-buckets`.
  2. Concrete 15-node tagged-tree AST incremental fold bundles (`discourseFoldStepAst`,
     `discourseBatchFoldAst`) statically verified in `EvalMode.fold` (zero cross-lane reads,
     zero egress!) and executed directly on Waist-1's `evalTop`.
  3. Guarded `:fresh -> :stale` non-blocking index lifecycle:
     - `overbudget_fold_never_refuses_taken_act`: ANY fold fault, OOF, or OOM marks ONLY that
       index `.stale` and NEVER refuses or rolls back the underlying `Taken` act!
     - `hostile_infinite_fold_marks_stale_and_preserves_cursor`: concrete infinite-loop fold
       witness proving `Taken` act succeeds, `:fresh -> :stale` records `backfillCursor` once,
       and subsequent acts while `:stale` neither overwrite `backfillCursor` nor corrupt data!
  4. K-Way Overlay Merge Theorem preserving 3-state `Value | Hide | Inherit` across `K`
     proxy streams (`mergeKStreams_first_non_inherit`, `mergeKStreams_unoverride_recovers_lower`,
     `mergeKStreams_append_associative`) + `perm-epoch` index push clearance safety.
-/

import SoftlandWaist.Waist1.Types
import SoftlandWaist.Waist1.Eval
import SoftlandWaist.Waist1.ReadSlice
import SoftlandWaist.Waist2.Overlays

namespace SoftlandWaist.Waist2

open SoftlandWaist.Waist1

/-! ## §1. Discourse Graph Domain Model & Bucketed `[group-key, entry-key]` Materialization -/

/-- Native Softland Discourse Graph node types (`AGENTS.md` L193–195). -/
inductive DiscourseNodeKind where
  | question
  | claim
  | evidence
  | source
deriving DecidableEq, Repr, BEq, Inhabited

/-- Native Softland Discourse Graph epistemic edge types. -/
inductive EpistemicEdgeKind where
  | informs
  | supports
  | opposes
  | cites
deriving DecidableEq, Repr, BEq, Inhabited

def DiscourseNodeKind.bucketGroup : DiscourseNodeKind → String
  | .question => "nodes:question"
  | .claim    => "nodes:claim"
  | .evidence => "nodes:evidence"
  | .source   => "nodes:source"

def DiscourseNodeKind.tagKw : DiscourseNodeKind → Val
  | .question => .kw ":question"
  | .claim    => .kw ":claim"
  | .evidence => .kw ":evidence"
  | .source   => .kw ":source"

def EpistemicEdgeKind.tagKw : EpistemicEdgeKind → Val
  | .informs  => .kw ":informs"
  | .supports => .kw ":supports"
  | .opposes  => .kw ":opposes"
  | .cites    => .kw ":cites"

/-- Structured `Taken` act payload for a Discourse Graph mutation. -/
inductive DiscourseAct where
  | addNode (nodeId : String) (kind : DiscourseNodeKind) (text : String)
  | addEdge (edgeId : String) (fromId toId : String) (kind : EpistemicEdgeKind)
deriving DecidableEq, Repr, BEq

/-- Encode a `DiscourseAct` into canonical Waist-1 `Val` bucket-update record
    `{:group <group-key>, :entry <entry-key>, :payload <entry-val>}` consumed by `discourseFoldStepAst`. -/
def DiscourseAct.toActVal : DiscourseAct → Val
  | .addNode nid kind txt =>
      .map
        [ (.kw ":group",   .str kind.bucketGroup)
        , (.kw ":entry",   .str nid)
        , (.kw ":payload", .vec [kind.tagKw, .str txt]) ]
  | .addEdge eid src dst kind =>
      .map
        [ (.kw ":group",   .str ("edges:" ++ src))
        , (.kw ":entry",   .str eid)
        , (.kw ":payload", .vec [kind.tagKw, .str dst]) ]

/-- Bucketed `[group-key, entry-key]` key matching `$$lane-index-buckets` subindexing. -/
abbrev BucketKey := String × String

/-! ## §2. Concrete 15-Node Tagged-Tree AST Discourse Index Fold (`EvalMode.fold`) -/

/-- Concrete Waist-2 15-node AST incremental index fold step (runs in `EvalMode.fold`!):
    `(fn [indexMap actVal]
       (let g (map.get actVal :group)
         (let e (map.get actVal :entry)
           (let p (map.get actVal :payload)
             (map.assoc indexMap [g e] p)))))`
    De Bruijn indices:
    - `fnE 2`: `var 1 = indexMap`, `var 0 = actVal`
    - after `let g`: `var 0 = g`, `var 1 = actVal`, `var 2 = indexMap`
    - after `let e`: `var 0 = e`, `var 1 = g`, `var 2 = actVal`, `var 3 = indexMap`
    - after `let p`: `var 0 = p`, `var 1 = e`, `var 2 = g`, `var 3 = actVal`, `var 4 = indexMap`. -/
def discourseFoldStepAst : Expr :=
  .fnE 2
    (.letE (.primE ⟨"map.get"⟩ [.var 0, .lit (.kw ":group")])
      (.letE (.primE ⟨"map.get"⟩ [.var 1, .lit (.kw ":entry")])
        (.letE (.primE ⟨"map.get"⟩ [.var 2, .lit (.kw ":payload")])
          (.primE ⟨"map.assoc"⟩ [.var 4, .vecE [.var 2, .var 1], .var 0]))))

/-- Batch Discourse Graph index fold over a vector of `Taken` acts in `EvalMode.fold`:
    `(fn [initIndex actsVec] (fold initIndex discourseFoldStepAst actsVec))`. -/
def discourseBatchFoldAst : Expr :=
  .fnE 2 (.foldE (.var 1) discourseFoldStepAst (.var 0))

theorem discourseFoldStepAst_verifies_in_fold_mode :
    verifyAst corePrimitives .fold 16 0 none false discourseFoldStepAst = true ∧
    verifyAst corePrimitives .fold 16 0 none false discourseBatchFoldAst = true := by
  decide

private theorem lookup_mapGet_w27   : corePrimitives.lookup ⟨"map.get"⟩   = some primMapGet   := rfl
private theorem lookup_mapAssoc_w27 : corePrimitives.lookup ⟨"map.assoc"⟩ = some primMapAssoc := rfl

private theorem sz_grp_kw   : ":group".utf8ByteSize        = 6  := rfl
private theorem sz_ent_kw   : ":entry".utf8ByteSize        = 6  := rfl
private theorem sz_pay_kw   : ":payload".utf8ByteSize      = 8  := rfl
private theorem sz_q_kw     : ":question".utf8ByteSize     = 9  := rfl
private theorem sz_c_kw     : ":claim".utf8ByteSize        = 6  := rfl
private theorem sz_e_kw     : ":evidence".utf8ByteSize     = 9  := rfl
private theorem sz_s_kw     : ":source".utf8ByteSize       = 7  := rfl
private theorem sz_sup_kw   : ":supports".utf8ByteSize     = 9  := rfl
private theorem sz_nq       : "nodes:question".utf8ByteSize = 14 := rfl
private theorem sz_nc       : "nodes:claim".utf8ByteSize    = 11 := rfl
private theorem sz_ne       : "nodes:evidence".utf8ByteSize = 14 := rfl
private theorem sz_eq1      : "edges:q1".utf8ByteSize       = 8  := rfl
private theorem sz_q1       : "q1".utf8ByteSize             = 2  := rfl
private theorem sz_c1       : "c1".utf8ByteSize             = 2  := rfl
private theorem sz_ev1      : "e1".utf8ByteSize             = 2  := rfl
private theorem sz_ed1      : "ed1".utf8ByteSize            = 3  := rfl
private theorem sz_tq       : "Why?".utf8ByteSize           = 4  := rfl
private theorem sz_tc       : "Yes".utf8ByteSize            = 3  := rfl

/-- End-to-end concrete execution witness of `discourseBatchFoldAst` in `EvalMode.fold`:
    materializes a `Question` (`q1`), a `Claim` (`c1`), and a `Supports` epistemic edge (`ed1`)
    into canonical bucketed `[group-key, entry-key] -> payload` entries via Waist-1's `evalTop`! -/
theorem discourseBatchFoldAst_exec_qces_witness (ctx : PrimContext) :
    let a1 := (DiscourseAct.addNode "q1" .question "Why?").toActVal
    let a2 := (DiscourseAct.addNode "c1" .claim "Yes").toActVal
    let a3 := (DiscourseAct.addEdge "ed1" "q1" "c1" .supports).toActVal
    let initIdx := Val.map []
    let acts := Val.vec [a1, a2, a3]
    let expected :=
      Val.map <|
        Val.insertMapSorted (.vec [.str "edges:q1", .str "ed1"]) (.vec [.kw ":supports", .str "c1"]) <|
        Val.insertMapSorted (.vec [.str "nodes:claim", .str "c1"]) (.vec [.kw ":claim", .str "Yes"]) <|
        Val.insertMapSorted (.vec [.str "nodes:question", .str "q1"]) (.vec [.kw ":question", .str "Why?"]) []
    (evalTop corePrimitives .fold ctx 512 4096 []
      (.callE discourseBatchFoldAst [.lit initIdx, .lit acts])).outcome =
    .ok (.data expected) := by
  have hne1 : Val.kw ":entry"   ≠ Val.kw ":group" := by decide
  have hne2 : Val.kw ":payload" ≠ Val.kw ":group" := by decide
  have hne3 : Val.kw ":payload" ≠ Val.kw ":entry" := by decide
  have hcmp1 : compare "nodes:claim" "nodes:question" = .lt := by decide
  have hcmp2 : compare "edges:q1" "nodes:claim" = .lt := by decide
  simp [discourseBatchFoldAst, discourseFoldStepAst, DiscourseAct.toActVal,
        DiscourseNodeKind.bucketGroup, DiscourseNodeKind.tagKw, EpistemicEdgeKind.tagKw,
        evalTop, evalExpr, evalList, evalFold, foldElements?,
        lookup_mapGet_w27, lookup_mapAssoc_w27, primMapGet, primMapAssoc,
        modeAllows, extractDataVals, chargeBytes, Val.lookupMap,
        Val.insertMapSorted, Val.cmp, Val.cmpList, cmpThen,
        Val.byteSize, Val.byteSizeList, Val.byteSizePairs,
        sz_grp_kw, sz_ent_kw, sz_pay_kw, sz_q_kw, sz_c_kw, sz_sup_kw,
        sz_nq, sz_nc, sz_eq1, sz_q1, sz_c1, sz_ed1, sz_tq, sz_tc,
        hne1, hne2, hne3, hcmp1, hcmp2]

/-! ## §3. Stale-on-Overbudget Non-Blocking Theorem (Guarded `:fresh -> :stale` Lifecycle) -/

/-- Guarded lifecycle status of a materialized Waist-2 index:
    - `fresh lastAppliedStamp`: index is live and caught up through `lastAppliedStamp`.
    - `stale backfillCursor failedStamp reason`: index faulted/OOF/OOM at `failedStamp`;
      `backfillCursor` is preserved immutably (never overwritten by subsequent live acts!)
      and live writes are skipped until same-topology backfill replays from `backfillCursor`. -/
inductive IndexStatus where
  | fresh (lastAppliedStamp : Nat)
  | stale (backfillCursor : Nat) (failedStamp : Nat) (reason : String)
deriving DecidableEq, Repr, BEq, Inhabited

/-- Materialized live index state attached to a lane/part. -/
structure MaterializedIndexState where
  indexId   : String
  foldAst   : Expr
  status    : IndexStatus
  data      : Val
  permEpoch : Nat
deriving Repr

/-- Commit a `Taken` act onto the judged line AND attempt to advance a live materialized index:
    1. The judged line commit `appendJudgedAct st act .taken ruleDigest` ALWAYS runs first and
       is completely independent of the index fold!
    2. Live index materialization runs ONLY when `idx.status` is `.fresh lastStamp`:
       - If the metered `EvalMode.fold` evaluation returns `.ok (.data nextData)`, the index stays `.fresh`.
       - If it returns `.outOfFuel`, `.outOfBytes`, `.fail _`, or any error, ONLY `idx` transitions
         to `.stale lastStamp actStamp reason` without mutating `idx.data` or refusing `act`!
       - If `idx.status` is ALREADY `.stale`, live fold execution is skipped so `backfillCursor`
         is NEVER overwritten and stale data is NEVER partially mutated! -/
def commitTakenActWithIndex (st : StoreState) (idx : MaterializedIndexState)
    (act : OrdinaryAct) (ruleDigest : Digest) (ctx : PrimContext)
    (fuelLimit byteLimit : Nat) : (StoreState × SenderAnswer) × MaterializedIndexState :=
  let actStamp := (st.entries act.lane).length
  let judged   := appendJudgedAct st act .taken ruleDigest
  let idx' : MaterializedIndexState :=
    match idx.status with
    | .stale cursor failedAt reason =>
        -- Guarded lifecycle: keep `backfillCursor` untouched and skip live writes until backfill!
        { idx with status := .stale cursor failedAt reason }
    | .fresh lastStamp =>
        let foldCall := Expr.callE idx.foldAst [.lit idx.data, .lit act.payload]
        let r := evalTop corePrimitives .fold ctx fuelLimit byteLimit [] foldCall
        match r.outcome with
        | .ok (.data nextData) =>
            { idx with
              status    := .fresh actStamp
              data      := nextData
              permEpoch := judged.1.permEpoch act.lane }
        | .outOfFuel =>
            { idx with status := .stale lastStamp actStamp "out-of-fuel" }
        | .outOfBytes =>
            { idx with status := .stale lastStamp actStamp "out-of-bytes" }
        | _ =>
            { idx with status := .stale lastStamp actStamp "fold-fault" }
  (judged, idx')

/-- **W2.7 Theorem 1 (Stale-on-Overbudget Non-Blocking Theorem):**
    For ANY fold AST `idx.foldAst` (even hostile infinite loops, OOM bombs, or explicit `:fail`!),
    ANY `(fuelLimit, byteLimit)`, and ANY `Taken` act `act`:
    1. The committed store state and `SenderAnswer` are **EXACTLY** `appendJudgedAct st act .taken ruleDigest`
       (a faulting/OOF/OOM index fold NEVER refuses or alters the underlying `Taken` act!).
    2. `ans.verdict = Verdict.taken` unconditionally! -/
theorem overbudget_fold_never_refuses_taken_act
    (st : StoreState) (idx : MaterializedIndexState)
    (act : OrdinaryAct) (ruleDigest : Digest) (ctx : PrimContext)
    (fuelLimit byteLimit : Nat) :
    let res := commitTakenActWithIndex st idx act ruleDigest ctx fuelLimit byteLimit
    res.1 = appendJudgedAct st act .taken ruleDigest ∧
    res.1.2.verdict = .taken := by
  refine ⟨rfl, ?_⟩
  simp [commitTakenActWithIndex, appendJudgedAct, projectSenderAnswer]

/-- **W2.7 Theorem 2 (Concrete Hostile Infinite-Loop Fold Marks Stale, Preserves `Taken` Act, & Guards Cursor):**
    Given a hostile infinite-loop index fold `(fn [acc act] (loop [] (recur [])))`:
    1. On the 1st `Taken` act (`act1`), the act is committed as `Verdict.taken`, `idx1` transitions
       to `.stale lastStamp act1Stamp "out-of-fuel"`, and `idx1.data` stays intact (`idx0.data`).
    2. On a 2nd `Taken` act (`act2`) arriving while `idx1` is `.stale`, `act2` ALSO commits as
       `Verdict.taken`, `backfillCursor` stays strictly pinned at `lastStamp` (never overwritten!),
       and `idx2.data` suffers zero partial writes! -/
theorem hostile_infinite_fold_marks_stale_and_guards_cursor
    (st : StoreState) (lastStamp : Nat) (initData : Val) (ep : Nat)
    (act1 act2 : OrdinaryAct) (ruleDigest : Digest) (ctx : PrimContext) :
    let hostileFold : Expr := .fnE 2 (.loopE [] (.recurE []))
    let idx0 : MaterializedIndexState :=
      { indexId := "discourse", foldAst := hostileFold,
        status := .fresh lastStamp, data := initData, permEpoch := ep }
    let byteBudget := 32 + 2 * (Val.byteSize initData + Val.byteSize act1.payload)
    let r1 := commitTakenActWithIndex st idx0 act1 ruleDigest ctx 16 byteBudget
    let r2 := commitTakenActWithIndex r1.1.1 r1.2 act2 ruleDigest ctx 16 byteBudget
    r1.1.2.verdict = .taken ∧
    r1.2.status = .stale lastStamp (st.entries act1.lane).length "out-of-fuel" ∧
    r1.2.data = initData ∧
    r2.1.2.verdict = .taken ∧
    r2.2.status = .stale lastStamp (st.entries act1.lane).length "out-of-fuel" ∧
    r2.2.data = initData := by
  intro hostileFold idx0 byteBudget r1 r2
  have hInf : ∀ k b env,
      (evalLoop corePrimitives .fold ctx k b env 0 env (.recurE [])).outcome = .outOfFuel := by
    intro k
    induction k using Nat.strongRecOn with
    | ind k ih =>
        intro b env
        cases k with
        | zero => rw [evalLoop]
        | succ k' =>
            rw [evalLoop]
            cases k' with
            | zero => rw [evalExpr]
            | succ k'' =>
                simp only [evalExpr, evalList, List.length_nil, beq_self_eq_true, ↓reduceIte,
                           List.reverse_nil, List.nil_append, Nat.add_zero, Nat.sub_zero]
                exact ih (k'' + 1 - 1) (by omega) b env
  have h1 : 1 ≤ byteBudget := by omega
  have h2 : Val.byteSize initData ≤ byteBudget - 1 := by omega
  have h3 : Val.byteSize act1.payload ≤ byteBudget - 1 - Val.byteSize initData := by omega
  have hOOF : (evalTop corePrimitives .fold ctx 16 byteBudget []
      (.callE hostileFold [.lit initData, .lit act1.payload])).outcome = .outOfFuel := by
    simp only [hostileFold, evalTop, evalExpr, evalList, chargeBytes,
               List.length_cons, List.length_nil, List.reverse_cons, List.reverse_nil,
               List.nil_append, List.cons_append, beq_self_eq_true,
               Nat.zero_add, Nat.add_zero, Nat.sub_zero, Nat.reduceSub, Nat.reduceAdd,
               h1, h2, h3, ↓reduceIte]
    rw [hInf 11 (byteBudget - 1 - (initData.byteSize + act1.payload.byteSize))
          [RVal.data act1.payload, RVal.data initData]]
  have hr1_ver : r1.1.2.verdict = .taken := (overbudget_fold_never_refuses_taken_act st idx0 act1 ruleDigest ctx 16 byteBudget).2
  have hr1_st : r1.2.status = .stale lastStamp (st.entries act1.lane).length "out-of-fuel" := by
    simp [r1, commitTakenActWithIndex, idx0, hOOF]
  have hr1_dat : r1.2.data = initData := by
    simp [r1, commitTakenActWithIndex, idx0, hOOF]
  have hr2_ver : r2.1.2.verdict = .taken := (overbudget_fold_never_refuses_taken_act r1.1.1 r1.2 act2 ruleDigest ctx 16 byteBudget).2
  have hr2_st : r2.2.status = .stale lastStamp (st.entries act1.lane).length "out-of-fuel" := by
    simp [r2, commitTakenActWithIndex, hr1_st]
  have hr2_dat : r2.2.data = initData := by
    simp [r2, commitTakenActWithIndex, hr1_st, hr1_dat]
  exact ⟨hr1_ver, hr1_st, hr1_dat, hr2_ver, hr2_st, hr2_dat⟩

/-! ## §4. K-Way Overlay Merge Theorem Preserving `Value | Hide | Inherit` Across K Proxy Streams -/

/-- A materialized proxy stream mapping each bucketed `[group-key, entry-key]` to a
    3-state `OverlayEntry` (`Value | Hide | Inherit`). -/
abbrev IndexOverlayStream := BucketKey → OverlayEntry

/-- Deterministic K-way overlay merge across `K` priority-ordered proxy streams
    (index `0` = highest-priority local overlay; index `K - 1` = `:base`). -/
def mergeKStreams : List IndexOverlayStream → BucketKey → OverlayEntry
  | [],            _  => .inherit
  | s :: rest,     bk => mergeOverlayEntry (s bk) (mergeKStreams rest bk)

/-- **W2.7 Theorem 3a (Exact Semantics of K-Way Overlay Merge Preserving `Value | Hide | Inherit`):**
    1. If every stream in `streams` has `.inherit` at `bk`, `mergeKStreams streams bk = .inherit`.
    2. If `streams = prefix ++ s :: suffix` where every stream in `prefix` has `.inherit` at `bk`
       and `s bk = .val v` (resp. `.hide`), then `mergeKStreams streams bk = .val v` (resp. `.hide`),
       regardless of arbitrary entries in `suffix`! -/
theorem mergeKStreams_all_inherit (streams : List IndexOverlayStream) (bk : BucketKey)
    (hall : ∀ s ∈ streams, s bk = .inherit) :
    mergeKStreams streams bk = .inherit := by
  induction streams with
  | nil => rfl
  | cons s rest ih =>
      simp only [mergeKStreams]
      rw [hall s (List.mem_cons_self ..), mergeOverlayEntry_inherit_left]
      exact ih (fun x hx => hall x (List.mem_cons_of_mem s hx))

theorem mergeKStreams_first_non_inherit
    (pre suf : List IndexOverlayStream) (s : IndexOverlayStream) (bk : BucketKey)
    (hpre : ∀ p ∈ pre, p bk = .inherit) :
    (∀ v, s bk = .val v → mergeKStreams (pre ++ s :: suf) bk = .val v) ∧
    (s bk = .hide → mergeKStreams (pre ++ s :: suf) bk = .hide) := by
  induction pre with
  | nil =>
      constructor
      · intro v hv; simp [mergeKStreams, hv, mergeOverlayEntry]
      · intro hh;   simp [mergeKStreams, hh, mergeOverlayEntry]
  | cons p ps ih =>
      have hp : p bk = .inherit := hpre p (List.mem_cons_self ..)
      have hps : ∀ q ∈ ps, q bk = .inherit := fun q hq => hpre q (List.mem_cons_of_mem p hq)
      have hrec := ih hps
      constructor
      · intro v hv
        simp only [List.cons_append, mergeKStreams, hp, mergeOverlayEntry_inherit_left]
        exact hrec.1 v hv
      · intro hh
        simp only [List.cons_append, mergeKStreams, hp, mergeOverlayEntry_inherit_left]
        exact hrec.2 hh

/-- **W2.7 Theorem 3b (K-Way Un-Override Recovery Across Proxy Streams):**
    Updating the top stream `s0` at `bk` to `.inherit` (`Un-override`) immediately exposes the
    exact merged result of the remaining `K - 1` lower streams! -/
theorem mergeKStreams_unoverride_recovers_lower
    (s0 : IndexOverlayStream) (rest : List IndexOverlayStream) (bk : BucketKey) :
    let s0Unoverridden : IndexOverlayStream := fun k => if k = bk then .inherit else s0 k
    mergeKStreams (s0Unoverridden :: rest) bk = mergeKStreams rest bk := by
  simp [mergeKStreams, mergeOverlayEntry]

/-- **W2.7 Theorem 3c (Associativity of K-Way Proxy Stream Merge):**
    Hierarchical / tree-structured incremental proxy merging yields the exact same result as
    flat K-way merging for every bucket key `bk`. -/
theorem mergeKStreams_append_associative
    (xs ys : List IndexOverlayStream) (bk : BucketKey) :
    mergeKStreams (xs ++ ys) bk =
    mergeOverlayEntry (mergeKStreams xs bk) (mergeKStreams ys bk) := by
  induction xs with
  | nil => rfl
  | cons x rest ih =>
      simp only [List.cons_append, mergeKStreams, ih]
      exact (mergeOverlayEntry_assoc (x bk) (mergeKStreams rest bk) (mergeKStreams ys bk)).symm

/-- **W2.7 Theorem 4 (`perm-epoch` Index Push Clearance Safety):**
    Any live index bucket push delivered through Waist-1's `permEpochDeliver` gate guarantees
    zero post-revoke (A4), ABA (A3), or pre-grant (A4-bis) index leaks! -/
theorem live_index_push_perm_epoch_safe
    (hist : ServerPermHistory) (viewer : PrincipalId)
    (g : PermEpochGateState) (hsync : GateEpochSynced hist viewer g)
    (push : IndexDataPush)
    (hrevoked : hist.permAt push.emitEpoch viewer push.part = false) :
    permEpochDeliver g push = false :=
  (perm_epoch_gate_eliminates_A3_A4_A4bis hist viewer g hsync push).2.2 hrevoked

end SoftlandWaist.Waist2

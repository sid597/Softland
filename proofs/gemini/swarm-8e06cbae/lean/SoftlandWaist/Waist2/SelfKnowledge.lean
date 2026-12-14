/-
  SoftlandWaist.Waist2.SelfKnowledge (W2.1)
  -----------------------------------------
  Constructive Waist-2 model for queryable self-knowledge inside the medium:
  1. Pure query surface over:
     (a) Waist-1's published `core.primitives` catalog,
     (b) `:base` / upstream tool catalog index `[in-type, out-type, tool-id]` (with declared
         dependencies & required core primitives),
     (c) local override diff (`Value | Hide | Inherit` vs upstream) and upstream channel pin drift.
  2. Concrete 15-node tagged-tree AST bundles (`corePrimsQueryAst`, `catalogFilterByShapeAst`,
     `selfKnowledgeCombinedViewAst`) verified by `verifyAst` in `EvalMode.view` and executed
     directly via Waist-1's metered `evalTop`.
  3. Read-clearance soundness theorems proving that self-knowledge queries and the AST view
     bundle reveal ZERO hidden upstream or sibling-part items without an authorized `Release`.
-/

import SoftlandWaist.Waist1.Types
import SoftlandWaist.Waist1.Eval
import SoftlandWaist.Waist2.Overlays

namespace SoftlandWaist.Waist2

open SoftlandWaist.Waist1

/-! ## §1. Typed Catalog Index `[in-type, out-type, tool-id]` & Local Diff Types -/

/-- Canonical keyword tag for every Waist-1 `ValType` (used inside 15-node AST catalog queries). -/
def valTypeKw : ValType → Val
  | .tAny     => .kw ":any"
  | .tNil     => .kw ":nil"
  | .tBool    => .kw ":bool"
  | .tInt     => .kw ":int"
  | .tStr     => .kw ":str"
  | .tKw      => .kw ":kw"
  | .tBytes   => .kw ":bytes"
  | .tDigest  => .kw ":digest"
  | .tVoucher => .kw ":voucher"
  | .tVec     => .kw ":vec"
  | .tMap     => .kw ":map"
  | .tSet     => .kw ":set"
  | .tExt     => .kw ":ext"

/-- Entry in the `:base` / upstream self-knowledge catalog index. -/
structure CatalogEntry where
  inType        : ValType
  outType       : ValType
  toolId        : String
  toolDigest    : Digest
  requiredPrims : List PrimId
  deps          : List Digest
  sourceLane    : LaneId
  sourcePart    : PartId
deriving DecidableEq, Repr, BEq, Inhabited

/-- Encode a `CatalogEntry` into the canonical `[in-type, out-type, tool-id]` `Val` tuple. -/
def CatalogEntry.toIndexTuple (e : CatalogEntry) : Val :=
  .vec [valTypeKw e.inType, valTypeKw e.outType, .str e.toolId]

/-- Local override diff status for a key in a lane relative to its upstream channel. -/
inductive LocalDiffStatus where
  | inheritedFromUpstream (v : Val) (srcLane : LaneId) (srcPart : PartId)
  | overriddenLocally     (localVal : Val) (upstreamResult : ResolveResult)
  | hiddenLocally         (upstreamResult : ResolveResult)
  | missingOrHidden
deriving DecidableEq, Repr, BEq, Inhabited

/-- Upstream pin-drift diagnostic (visible only if reader has `:see` on the upstream part). -/
structure PinDriftReport where
  upstreamLane   : LaneId
  upstreamPart   : PartId
  pinnedDigest   : Digest
  headDigest     : Digest
  upstreamAhead  : Bool
deriving DecidableEq, Repr, BEq, Inhabited

/-- World state queried by W2.1 self-knowledge views. -/
structure SelfKnowledgeWorld where
  coreCatalog        : List (String × String)
  catalogIndex       : List CatalogEntry
  overlayWorld       : OverlayWorld

/-! ## §2. Concrete 15-Node Tagged-Tree AST Query Bundles (`EvalMode.view`) -/

/-- Concrete 15-node AST bundle querying Waist-1's published `core.primitives` list. -/
def corePrimsQueryAst : Expr :=
  .primE ⟨"core.primitives"⟩ []

/-- Concrete 15-node AST bundle filtering a `[in-type, out-type, tool-id]` catalog vector
    for tools matching `(targetIn, targetOut)`:
    `(fn [catalog targetIn targetOut]
       (fold []
         (fn [acc row]
           (if (val.eq (vec.get row 0) targetIn)
             (if (val.eq (vec.get row 1) targetOut)
               (vec.push acc (vec.get row 2))
               acc)
             acc))
         catalog))`
    De Bruijn indices:
    - Outer `fnE 3`: `var 2 = catalog`, `var 1 = targetIn`, `var 0 = targetOut`
    - Inner `fnE 2`: `var 1 = acc`, `var 0 = row`, `var 3 = targetIn`, `var 2 = targetOut`. -/
def catalogFilterByShapeAst : Expr :=
  .fnE 3
    (.foldE
      (.vecE [])
      (.fnE 2
        (.ifE (.primE ⟨"val.eq"⟩ [.primE ⟨"vec.get"⟩ [.var 0, .lit (.int 0)], .var 3])
          (.ifE (.primE ⟨"val.eq"⟩ [.primE ⟨"vec.get"⟩ [.var 0, .lit (.int 1)], .var 2])
            (.primE ⟨"vec.push"⟩ [.var 1, .primE ⟨"vec.get"⟩ [.var 0, .lit (.int 2)]])
            (.var 1))
          (.var 1)))
      (.var 2))

/-- Combined W2.1 Self-Knowledge 15-node AST view bundle:
    returns `{ :primitives (core.primitives), :matching-tools (filter catalog in out), :local-diff (own.state) }`
    where `own.state` holds the caller's clearance-projected local diff & catalog snapshot. -/
def selfKnowledgeCombinedViewAst : Expr :=
  .fnE 3
    (.mapE
      [ (.lit (.kw ":primitives"),     .primE ⟨"core.primitives"⟩ [])
      , (.lit (.kw ":matching-tools"), .callE catalogFilterByShapeAst [.var 2, .var 1, .var 0])
      , (.lit (.kw ":local-diff"),     .primE ⟨"own.state"⟩ []) ])

theorem corePrimsQueryAst_verifies :
    verifyAst corePrimitives .view 8 0 none false corePrimsQueryAst = true := by
  decide

theorem catalogFilterByShapeAst_verifies :
    verifyAst corePrimitives .view 16 0 none false catalogFilterByShapeAst = true := by
  decide

theorem selfKnowledgeCombinedViewAst_verifies :
    verifyAst corePrimitives .view 16 0 none false selfKnowledgeCombinedViewAst = true := by
  decide

private theorem lookup_valEq     : corePrimitives.lookup ⟨"val.eq"⟩          = some primValEq := rfl
private theorem lookup_vecGet_sk : corePrimitives.lookup ⟨"vec.get"⟩         = some primVecGet := rfl
private theorem lookup_vecPush   : corePrimitives.lookup ⟨"vec.push"⟩        = some primVecPush := rfl
private theorem lookup_corePrims : corePrimitives.lookup ⟨"core.primitives"⟩ = some primCorePrimitives := rfl
private theorem lookup_ownState  : corePrimitives.lookup ⟨"own.state"⟩       = some primOwnState := rfl

private theorem sz_bytes_kw : ":bytes".utf8ByteSize = 6 := rfl
private theorem sz_str_kw   : ":str".utf8ByteSize   = 4 := rfl
private theorem sz_map_kw   : ":map".utf8ByteSize   = 4 := rfl
private theorem sz_pdf_str  : "pdf-extract".utf8ByteSize = 11 := rfl
private theorem sz_json_str : "json-parse".utf8ByteSize  = 10 := rfl
private theorem sz_ocr_str  : "ocr-v2".utf8ByteSize      = 6 := rfl

/-- Concrete end-to-end execution of `catalogFilterByShapeAst` via Waist-1's `evalTop`:
    given `[[:bytes, :str, "pdf-extract"], [:str, :map, "json-parse"], [:bytes, :str, "ocr-v2"]]`,
    querying `:bytes -> :str` returns `["pdf-extract", "ocr-v2"]` deterministically! -/
theorem catalogFilterByShapeAst_exec_pdf_query (ctx : PrimContext) :
    let cat := Val.vec
      [ Val.vec [.kw ":bytes", .kw ":str", .str "pdf-extract"]
      , Val.vec [.kw ":str",   .kw ":map", .str "json-parse"]
      , Val.vec [.kw ":bytes", .kw ":str", .str "ocr-v2"] ]
    let callE := Expr.callE catalogFilterByShapeAst [.lit cat, .lit (.kw ":bytes"), .lit (.kw ":str")]
    (evalTop corePrimitives .view ctx 256 2048 [] callE).outcome =
    .ok (.data (Val.vec [.str "pdf-extract", .str "ocr-v2"])) := by
  have hne1 : Val.kw ":str" ≠ Val.kw ":bytes" := by decide
  simp [catalogFilterByShapeAst, evalTop, evalExpr, evalList, evalFold, foldElements?,
        lookup_valEq, lookup_vecGet_sk, lookup_vecPush,
        primValEq, primVecGet, primVecPush, modeAllows, extractDataVals, chargeBytes,
        RVal.isTruthy, Val.byteSize, Val.byteSizeList,
        sz_bytes_kw, sz_str_kw, sz_map_kw, sz_pdf_str, sz_json_str, sz_ocr_str, hne1]

/-! ## §3. Clearance-Filtered Self-Knowledge Queries & Non-Interference Soundness -/

/-- Clearance-checked catalog lookup for `[in-type, out-type, tool-id]`:
    strictly filters out any entry whose `(sourceLane, sourcePart)` lacks `:see` clearance for `reader`. -/
def queryCatalogByShape (w : SelfKnowledgeWorld) (reader : PrincipalId)
    (inT outT : ValType) : List CatalogEntry :=
  w.catalogIndex.filter (fun e =>
    w.overlayWorld.canSee reader e.sourceLane e.sourcePart &&
    (e.inType == inT) && (e.outType == outT))

/-- Clearance-checked local override diff for `(lane, part, ch, key)` relative to upstream `buildsOn`. -/
def queryLocalOverrideDiff (w : SelfKnowledgeWorld) (reader : PrincipalId) (fuel : Nat)
    (lane : LaneId) (part : PartId) (ch : ChannelName) (key : Val) : LocalDiffStatus :=
  if !w.overlayWorld.canSee reader lane part then
    .missingOrHidden
  else
    match w.overlayWorld.lanes lane part with
    | none => .missingOrHidden
    | some st =>
        match st.resolveManifest ch with
        | none => .missingOrHidden
        | some manifest =>
            let upRes := resolveParents w.overlayWorld reader fuel [(lane, part)] manifest.buildsOn key
            match manifest.lookupEntry key with
            | some (.val v) => .overriddenLocally v upRes
            | some .hide    => .hiddenLocally upRes
            | some .inherit | none =>
                match upRes with
                | .found v srcL srcP => .inheritedFromUpstream v srcL srcP
                | _                  => .missingOrHidden

/-- Clearance-checked upstream pin-drift check: returns `none` if reader lacks `:see` on upstream. -/
def queryPinDrift (w : SelfKnowledgeWorld) (reader : PrincipalId)
    (upLane : LaneId) (upPart : PartId) (pinnedDigest : Digest) : Option PinDriftReport :=
  if !w.overlayWorld.canSee reader upLane upPart then
    none
  else
    match w.overlayWorld.lanes upLane upPart with
    | none => none
    | some st =>
        match st.channels .head with
        | none => none
        | some headDig =>
            some { upstreamLane  := upLane
                 , upstreamPart  := upPart
                 , pinnedDigest  := pinnedDigest
                 , headDigest    := headDig
                 , upstreamAhead := decide (headDig ≠ pinnedDigest) }

/-- Build the clearance-projected `PrimContext` passed to `selfKnowledgeCombinedViewAst`
    for `reader` inspecting `(ownLane, ownPart, ch, diffKeys)`:
    contains ONLY `coreCatalog`, cleared local diff data, and cleared visible `otherLanes`! -/
def buildClearedSelfKnowledgeCtx (w : SelfKnowledgeWorld) (reader : PrincipalId) (fuel : Nat)
    (ownLane : LaneId) (ownPart : PartId) (ch : ChannelName) (diffKeys : List Val) : PrimContext :=
  let diffPairs : List (Val × Val) := diffKeys.map (fun k =>
    let tag := match queryLocalOverrideDiff w reader fuel ownLane ownPart ch k with
      | .inheritedFromUpstream v _ _ => Val.vec [.kw ":inherited", v]
      | .overriddenLocally v _       => Val.vec [.kw ":override", v]
      | .hiddenLocally _             => Val.vec [.kw ":hidden", .nil]
      | .missingOrHidden             => Val.vec [.kw ":none", .nil]
    (k, tag))
  { ownLane    := ownLane
  , ownState   := .map (Val.canonicalMap diffPairs)
  , otherLanes := fun l =>
      if w.overlayWorld.canSee reader l PartId.exportPart then
        let entries := w.catalogIndex.filter (fun e =>
          e.sourceLane == l && e.sourcePart == PartId.exportPart &&
          w.overlayWorld.canSee reader e.sourceLane e.sourcePart)
        some (.vec (entries.map CatalogEntry.toIndexTuple))
      else
        none
  , catalog    := w.coreCatalog }

/-- Two `SelfKnowledgeWorld`s agree on everything `reader` holds `:see` clearance for
    (while potentially differing arbitrarily on ANY hidden upstream or hidden sibling part!). -/
def SelfKnowledgeWorld.readerEquiv (reader : PrincipalId)
    (w1 w2 : SelfKnowledgeWorld) : Prop :=
  w1.coreCatalog = w2.coreCatalog ∧
  OverlayWorld.readerEquiv reader w1.overlayWorld w2.overlayWorld ∧
  w1.catalogIndex.filter (fun e => w1.overlayWorld.canSee reader e.sourceLane e.sourcePart) =
  w2.catalogIndex.filter (fun e => w2.overlayWorld.canSee reader e.sourceLane e.sourcePart)

private theorem filter_and_eq {α : Type} (p1 p2 q : α → Bool) (xs ys : List α)
    (h : xs.filter p1 = ys.filter p2) :
    xs.filter (fun x => p1 x && q x) = ys.filter (fun y => p2 y && q y) := by
  have hcomm : ∀ (p : α → Bool) (zs : List α),
      zs.filter (fun x => p x && q x) = (zs.filter p).filter q := by
    intro p zs
    rw [List.filter_filter]
    congr 1; funext x; exact Bool.and_comm (p x) (q x)
  rw [hcomm p1 xs, hcomm p2 ys, h]

/-- **W2.1 Theorem 1 (Read-Clearance Soundness for All Self-Knowledge Queries & AST Views):**
    If two worlds `w1, w2` agree on what `reader` may `:see` (differing arbitrarily on hidden
    upstream lanes or hidden sibling parts in the same lane), then:
    1. `queryCatalogByShape` returns the exact same tools,
    2. `queryLocalOverrideDiff` returns the exact same local override diff,
    3. `queryPinDrift` returns the exact same pin-drift diagnostics, AND
    4. running `selfKnowledgeCombinedViewAst` (or ANY pure/view 15-node AST!) on the cleared
       `PrimContext` yields bit-for-bit identical `(outcome, fuelUsed, bytesUsed)`! -/
theorem selfKnowledge_read_clearance_sound
    (reader : PrincipalId) (w1 w2 : SelfKnowledgeWorld)
    (heq : SelfKnowledgeWorld.readerEquiv reader w1 w2) :
    (∀ inT outT, queryCatalogByShape w1 reader inT outT = queryCatalogByShape w2 reader inT outT) ∧
    (∀ fuel lane part ch key,
      queryLocalOverrideDiff w1 reader fuel lane part ch key =
      queryLocalOverrideDiff w2 reader fuel lane part ch key) ∧
    (∀ upLane upPart pinned,
      queryPinDrift w1 reader upLane upPart pinned =
      queryPinDrift w2 reader upLane upPart pinned) ∧
    (∀ fuel ownLane ownPart ch diffKeys fLim bLim env e,
      evalTop corePrimitives .view
        (buildClearedSelfKnowledgeCtx w1 reader fuel ownLane ownPart ch diffKeys) fLim bLim env e =
      evalTop corePrimitives .view
        (buildClearedSelfKnowledgeCtx w2 reader fuel ownLane ownPart ch diffKeys) fLim bLim env e) := by
  rcases heq with ⟨hCat, hOv, hIdx⟩
  have hQueryCat : ∀ inT outT,
      queryCatalogByShape w1 reader inT outT = queryCatalogByShape w2 reader inT outT := by
    intro inT outT
    unfold queryCatalogByShape
    have h := filter_and_eq
      (fun e => w1.overlayWorld.canSee reader e.sourceLane e.sourcePart)
      (fun e => w2.overlayWorld.canSee reader e.sourceLane e.sourcePart)
      (fun e => (e.inType == inT) && (e.outType == outT))
      w1.catalogIndex w2.catalogIndex hIdx
    simpa [Bool.and_assoc] using h
  have hDiff : ∀ fuel lane part ch key,
      queryLocalOverrideDiff w1 reader fuel lane part ch key =
      queryLocalOverrideDiff w2 reader fuel lane part ch key := by
    intro fuel lane part ch key
    unfold queryLocalOverrideDiff
    rw [hOv.1 lane part]
    cases hsee : w2.overlayWorld.canSee reader lane part with
    | false => rfl
    | true =>
        have hsee1 : w1.overlayWorld.canSee reader lane part = true := by rw [hOv.1 lane part, hsee]
        simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
        rw [hOv.2 lane part hsee1]
        cases hl : w2.overlayWorld.lanes lane part with
        | none => rfl
        | some st =>
            dsimp only
            cases hm : st.resolveManifest ch with
            | none => rfl
            | some m =>
                dsimp only
                have hp := resolveParents_clearance_noninterference reader w1.overlayWorld w2.overlayWorld
                  hOv fuel [(lane, part)] m.buildsOn key
                rw [hp]
  have hDrift : ∀ upLane upPart pinned,
      queryPinDrift w1 reader upLane upPart pinned =
      queryPinDrift w2 reader upLane upPart pinned := by
    intro upLane upPart pinned
    unfold queryPinDrift
    rw [hOv.1 upLane upPart]
    cases hsee : w2.overlayWorld.canSee reader upLane upPart with
    | false => rfl
    | true =>
        have hsee1 : w1.overlayWorld.canSee reader upLane upPart = true := by rw [hOv.1 upLane upPart, hsee]
        simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
        rw [hOv.2 upLane upPart hsee1]
  refine ⟨hQueryCat, hDiff, hDrift, ?_⟩
  intro fuel ownLane ownPart ch diffKeys fLim bLim env e
  have hCtxEq :
      buildClearedSelfKnowledgeCtx w1 reader fuel ownLane ownPart ch diffKeys =
      buildClearedSelfKnowledgeCtx w2 reader fuel ownLane ownPart ch diffKeys := by
    unfold buildClearedSelfKnowledgeCtx
    have hDiffMap :
        diffKeys.map (fun k =>
          (k, match queryLocalOverrideDiff w1 reader fuel ownLane ownPart ch k with
              | .inheritedFromUpstream v _ _ => Val.vec [.kw ":inherited", v]
              | .overriddenLocally v _       => Val.vec [.kw ":override", v]
              | .hiddenLocally _             => Val.vec [.kw ":hidden", .nil]
              | .missingOrHidden             => Val.vec [.kw ":none", .nil])) =
        diffKeys.map (fun k =>
          (k, match queryLocalOverrideDiff w2 reader fuel ownLane ownPart ch k with
              | .inheritedFromUpstream v _ _ => Val.vec [.kw ":inherited", v]
              | .overriddenLocally v _       => Val.vec [.kw ":override", v]
              | .hiddenLocally _             => Val.vec [.kw ":hidden", .nil]
              | .missingOrHidden             => Val.vec [.kw ":none", .nil])) := by
      congr 1; funext k; rw [hDiff fuel ownLane ownPart ch k]
    have hOtherEq :
        (fun l =>
          if w1.overlayWorld.canSee reader l PartId.exportPart then
            let entries := w1.catalogIndex.filter (fun e =>
              e.sourceLane == l && e.sourcePart == PartId.exportPart &&
              w1.overlayWorld.canSee reader e.sourceLane e.sourcePart)
            some (Val.vec (entries.map CatalogEntry.toIndexTuple))
          else none) =
        (fun l =>
          if w2.overlayWorld.canSee reader l PartId.exportPart then
            let entries := w2.catalogIndex.filter (fun e =>
              e.sourceLane == l && e.sourcePart == PartId.exportPart &&
              w2.overlayWorld.canSee reader e.sourceLane e.sourcePart)
            some (Val.vec (entries.map CatalogEntry.toIndexTuple))
          else none) := by
      funext l
      rw [hOv.1 l PartId.exportPart]
      cases w2.overlayWorld.canSee reader l PartId.exportPart with
      | false => rfl
      | true =>
          simp only [↓reduceIte]
          have hf := filter_and_eq
            (fun e => w1.overlayWorld.canSee reader e.sourceLane e.sourcePart)
            (fun e => w2.overlayWorld.canSee reader e.sourceLane e.sourcePart)
            (fun e => e.sourceLane == l && e.sourcePart == PartId.exportPart)
            w1.catalogIndex w2.catalogIndex hIdx
          have hcomm1 : w1.catalogIndex.filter (fun e =>
              e.sourceLane == l && e.sourcePart == PartId.exportPart &&
              w1.overlayWorld.canSee reader e.sourceLane e.sourcePart) =
              w1.catalogIndex.filter (fun e =>
              w1.overlayWorld.canSee reader e.sourceLane e.sourcePart &&
              (e.sourceLane == l && e.sourcePart == PartId.exportPart)) := by
            congr 1; funext e; cases (e.sourceLane == l) <;> cases (e.sourcePart == PartId.exportPart) <;>
              cases w1.overlayWorld.canSee reader e.sourceLane e.sourcePart <;> rfl
          have hcomm2 : w2.catalogIndex.filter (fun e =>
              e.sourceLane == l && e.sourcePart == PartId.exportPart &&
              w2.overlayWorld.canSee reader e.sourceLane e.sourcePart) =
              w2.catalogIndex.filter (fun e =>
              w2.overlayWorld.canSee reader e.sourceLane e.sourcePart &&
              (e.sourceLane == l && e.sourcePart == PartId.exportPart)) := by
            congr 1; funext e; cases (e.sourceLane == l) <;> cases (e.sourcePart == PartId.exportPart) <;>
              cases w2.overlayWorld.canSee reader e.sourceLane e.sourcePart <;> rfl
          rw [hcomm1, hcomm2, hf]
    rw [hDiffMap, hOtherEq, hCat]
  rw [hCtxEq]

/-- **W2.1 Theorem 2 (Zero Leakage of Hidden Sibling or Hidden Upstream Catalog Entries):**
    Inserting an arbitrary secret tool `secretEntry` into a hidden sibling part (or hidden upstream
    part) where `canSee reader secretEntry.sourceLane secretEntry.sourcePart = false` leaves
    ALL self-knowledge queries and `selfKnowledgeCombinedViewAst` results bit-for-bit invariant! -/
theorem hidden_catalog_entry_never_leaked
    (w : SelfKnowledgeWorld) (reader : PrincipalId) (secretEntry : CatalogEntry)
    (hHidden : w.overlayWorld.canSee reader secretEntry.sourceLane secretEntry.sourcePart = false) :
    let wWithSecret : SelfKnowledgeWorld := { w with catalogIndex := secretEntry :: w.catalogIndex }
    (∀ inT outT, queryCatalogByShape wWithSecret reader inT outT = queryCatalogByShape w reader inT outT) ∧
    (∀ fuel ownLane ownPart ch diffKeys fLim bLim env,
      evalTop corePrimitives .view
        (buildClearedSelfKnowledgeCtx wWithSecret reader fuel ownLane ownPart ch diffKeys)
        fLim bLim env selfKnowledgeCombinedViewAst =
      evalTop corePrimitives .view
        (buildClearedSelfKnowledgeCtx w reader fuel ownLane ownPart ch diffKeys)
        fLim bLim env selfKnowledgeCombinedViewAst) := by
  intro wWithSecret
  have hEquiv : SelfKnowledgeWorld.readerEquiv reader wWithSecret w := by
    refine ⟨rfl, ⟨fun _ _ => rfl, fun _ _ _ => rfl⟩, ?_⟩
    simp [wWithSecret, hHidden]
  have hMain := selfKnowledge_read_clearance_sound reader wWithSecret w hEquiv
  exact ⟨hMain.1, fun fuel ownLane ownPart ch diffKeys fLim bLim env =>
    hMain.2.2.2 fuel ownLane ownPart ch diffKeys fLim bLim env selfKnowledgeCombinedViewAst⟩

end SoftlandWaist.Waist2

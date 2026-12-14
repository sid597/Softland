/-
  WaistOvernight/ReadSlice.lean

  Wave 2 Side A — Line-4 Per-Part & Cross-Line Read-Slice Leak Testing and
  Two-Run Observational Non-Interference (`§2.1 Line 4`, `§2.2 #6`, `W2.5`, `W2.7`).
  Pure Lean 4 (v4.36.0), zero external dependencies, 0 sorry, 0 custom axioms.

  Explicitly models BOTH naive/literal read-slice proposals AND the mended Waist-1
  per-part read slice across lines AND across parts of one line (`Call 3`), testing:
  1. Line-4 internal tension (`A1-F7`): literal admission-interval history
     (*"from when she was let in up to her current standing"*) vs. uniform whole-part
     clearance (*"everyone let in sees the exact same things"*, shared `[part-id ...]` `W2.7` PStates);
  2. Leak Case 1 (`A3-F1..3`): visible acts naming/pointing to hidden acts or sibling parts
     via Call 6b causal `seen` vectors, cross-part `OpenVal.ptr` / embedded `Voucher`s,
     or `.mayNotSee` vs `.notMade` lookup status codes;
  3. Leak Case 2 (`A3-F4..5`): numbering gaps from lane-wide `lineStamp`, `S33` `Refused` acts
     (both counter-bumping and 0-permission stranger `lineStamp` receipt polling), and
     within-act multi-fact sub-indices — plus `0-sorry` contiguity `[0..N-1]` of `Taken`-only
     per-part `partFactSeq` directly over `Core.evalGateAct`;
  4. Leak Case 3 (`A3-F6..8`, `Probe 2`, `A3/A4/A4-bis`): answers to the sender's own act
     (unguarded validator-as-view without human `release`, Call 6b blind-writer CAS oracle,
     shared vs. per-sender isolated quotas, and live reactive push leaks `A3` `NONE>` ABA,
     `A4` async 2-proxy post-revoke race, and `A4-bis` shared `:pushes` pre-grant cache);
  5. Two-Run Observational Non-Interference directly over `Core.evalGateAct` & `ClusterTrace`
     across both hidden lanes and hidden sibling parts of the same lane, paired with a
     constructive multi-step execution trace (`Reach_ReadSlice_TwoRunMultiPartAndMultiLane`).
-/

import WaistOvernight.Core

namespace WaistOvernight

/-! ## Helper Lemmas on Lists, Lanes, Fact Cells, & Per-Part Counters -/

private theorem append_singleton_inj_rs {α : Type} {xs ys : List α} {a b : α}
    (h : xs ++ [a] = ys ++ [b]) : a = b := by
  have hRev : (xs ++ [a]).reverse = (ys ++ [b]).reverse := congrArg List.reverse h
  simp only [List.reverse_append, List.reverse_cons, List.reverse_nil, List.nil_append,
    List.singleton_append, List.cons.injEq] at hRev
  exact hRev.1

theorem findLane_putLane_self_rs {V R BP : Type}
    (lanes : List (LaneState V R BP)) (ls : LaneState V R BP) (lid : LaneId)
    (hLane : ls.lane = lid) :
    findLane (putLane lanes ls) lid = some ls := by
  subst hLane
  simp [findLane, putLane]

theorem findLane_putLane_ne {V R BP : Type}
    (lanes : List (LaneState V R BP)) (ls : LaneState V R BP) (lid : LaneId)
    (hNe : ls.lane ≠ lid) :
    findLane (putLane lanes ls) lid = findLane lanes lid := by
  unfold findLane putLane
  simp only [List.find?]
  have hHeadF : (ls.lane == lid) = false := beq_false_of_ne hNe
  simp only [hHeadF]
  induction lanes with
  | nil => rfl
  | cons l rest ih =>
      by_cases hEq : (l.lane == lid) = true
      · have hl : l.lane = lid := eq_of_beq hEq
        have hBne : (l.lane != ls.lane) = true := bne_iff_ne.mpr (hl ▸ Ne.symm hNe)
        simp only [List.filter, hBne, List.find?, hEq]
      · have hEqF : (l.lane == lid) = false := Bool.eq_false_iff.mpr hEq
        cases hKeep : (l.lane != ls.lane)
        · simp only [List.filter, hKeep, List.find?, hEqF]
          exact ih
        · simp only [List.filter, hKeep, List.find?, hEqF]
          exact ih

theorem getPartNextSeq_bump_self (entries : List (PartId × Nat)) (p : PartId) :
    getPartNextSeq (bumpPartNextSeq entries p) p = getPartNextSeq entries p + 1 := by
  simp [getPartNextSeq, bumpPartNextSeq]

theorem getPartNextSeq_bump_other (entries : List (PartId × Nat)) (p q : PartId)
    (hNe : q ≠ p) :
    getPartNextSeq (bumpPartNextSeq entries p) q = getPartNextSeq entries q := by
  unfold getPartNextSeq bumpPartNextSeq
  simp only [List.find?]
  have hHeadF : (p == q) = false := beq_false_of_ne (Ne.symm hNe)
  simp only [hHeadF]
  have hFindEq :
      (entries.filter (fun e => e.1 != p)).find? (fun e => e.1 == q) =
      entries.find? (fun e => e.1 == q) := by
    induction entries with
    | nil => rfl
    | cons e rest ih =>
        by_cases hEq : (e.1 == q) = true
        · have he : e.1 = q := eq_of_beq hEq
          have hBne : (e.1 != p) = true := bne_iff_ne.mpr (he ▸ hNe)
          simp only [List.filter, hBne, List.find?, hEq]
        · have hEqF : (e.1 == q) = false := Bool.eq_false_iff.mpr hEq
          cases hKeep : (e.1 != p)
          · simp only [List.filter, hKeep, List.find?, hEqF]
            exact ih
          · simp only [List.filter, hKeep, List.find?, hEqF]
            exact ih
  rw [hFindEq]

theorem filter_putFactCell_other_part {V : Type}
    (facts : List (FactCell V)) (cell : FactCell V) (q : PartId)
    (hNe : q ≠ cell.part) :
    (putFactCell facts cell).filter (fun f => f.part == q) =
    facts.filter (fun f => f.part == q) := by
  unfold putFactCell
  have hHeadF : (cell.part == q) = false := beq_false_of_ne (Ne.symm hNe)
  simp only [List.filter, hHeadF]
  induction facts with
  | nil => rfl
  | cons f rest ih =>
      by_cases hFq : (f.part == q) = true
      · have hfp : f.part = q := eq_of_beq hFq
        have hNotCell : (f.part == cell.part) = false := beq_false_of_ne (hfp ▸ hNe)
        simp only [List.filter, hNotCell, Bool.false_and, Bool.not_false, hFq, ih]
      · have hFqF : (f.part == q) = false := Bool.eq_false_iff.mpr hFq
        cases hKeep : !(f.part == cell.part && f.place == cell.place)
        · simp only [List.filter, hKeep, hFqF]
          exact ih
        · simp only [List.filter, hKeep, hFqF]
          exact ih

/-! ============================================================================
    §1 · Line-4 Internal Tension (`A1-F7`, Open Architectural Branch):
         Literal Admission-Interval History vs. Uniform Whole-Part Clearance
    ============================================================================

    `00-WAIST-1-AND-WAIST-2.md` §1 Plain Word Key (L27) defines `part` as:
      "a slice inside a lane where everyone let in sees the exact same things (Call 3)",
    and `W2.7` (L114) keys shared materialized index PStates by `[part-id index-id key]`.
    Meanwhile §2.1 Line 4 (L47) proposes:
      "one uniform clearance per part over contiguous per-part fact numbering from
       when she was let in up to her current standing".

    Below we parameterize both clearance rules (`ClearanceWindowMode`) without settling
    Sid's choice, extracting concrete `#eval` traces showing the exact tradeoff:
    - Under `literalIntervalHistory` (*"from when she was let in"*):
      (a) a late-admitted reader `[2..4)` disagrees with an early reader `[0..4)`, so a
          shared `[part-id index-id key]` fold (`W2.7`) leaks pre-admission facts `[0..1]`;
      (b) revoking and later re-granting a reader (`[0..2) ∪ [4..6)`) creates a visible
          numbering gap `[0, 1, 4, 5]`, leaking the exact count (`2`) of interim writes.
    - Under `uniformWholePartWhenIn` (*"everyone let in sees the exact same things"*):
      every currently-admitted reader sees the exact same contiguous `[0..N-1]` slice
      (so shared `[part-id ...]` `W2.7` PStates leak nothing; hiding older history requires
      opening a distinct `PartId`).
-/

/-- Parameterizes Line 4's historical window choice (`§2.1 Line 4` vs `§1 Plain Word Key` & `W2.7`). -/
inductive ClearanceWindowMode where
  | literalIntervalHistory : ClearanceWindowMode
  | uniformWholePartWhenIn : ClearanceWindowMode
  deriving DecidableEq, Repr

/-- Reader's standing on a part: current admission status plus half-open `[enterSeq, exitSeq)` intervals. -/
structure ReaderPartStanding where
  currentlyIn : Bool
  historyIntervals : List (Nat × Nat)
  deriving DecidableEq, Repr

def seqVisibleInIntervals (intervals : List (Nat × Nat)) (seq : Nat) : Bool :=
  intervals.any (fun iv => decide (iv.1 ≤ seq) && decide (seq < iv.2))

def seqVisibleUnderMode (mode : ClearanceWindowMode) (standing : ReaderPartStanding) (seq : Nat) : Bool :=
  match mode with
  | .literalIntervalHistory => seqVisibleInIntervals standing.historyIntervals seq
  | .uniformWholePartWhenIn => standing.currentlyIn

def projectSequencedFacts {α : Type} (mode : ClearanceWindowMode)
    (standing : ReaderPartStanding) (facts : List (Nat × α)) : List (Nat × α) :=
  facts.filter (fun pair => seqVisibleUnderMode mode standing pair.1)

def isContiguousFromZero (seqs : List Nat) : Bool :=
  seqs == List.range seqs.length

def sumFactPayload (rows : List (Nat × Nat)) : Nat :=
  rows.foldl (fun acc pair => acc + pair.2) 0

/-- `#eval` Trace 1A: Late-grant disagreement vs. shared `[part-id index-id]` `W2.7` fold.
    Returns `(aliceIntervalSum, bobLateIntervalSum, sharedPartIndexLeakedDelta, uniformAliceEqBob)`. -/
def trace_Line4_LateGrantLeak : Nat × Nat × Nat × Bool :=
  let partFacts : List (Nat × Nat) := [(0, 10), (1, 20), (2, 30), (3, 40)]
  let aliceEarly : ReaderPartStanding := { currentlyIn := true, historyIntervals := [(0, 4)] }
  let bobLate : ReaderPartStanding := { currentlyIn := true, historyIntervals := [(2, 4)] }
  let aliceIvSum := sumFactPayload (projectSequencedFacts .literalIntervalHistory aliceEarly partFacts)
  let bobIvSum := sumFactPayload (projectSequencedFacts .literalIntervalHistory bobLate partFacts)
  let aliceUni := projectSequencedFacts .uniformWholePartWhenIn aliceEarly partFacts
  let bobUni := projectSequencedFacts .uniformWholePartWhenIn bobLate partFacts
  (aliceIvSum, bobIvSum, aliceIvSum - bobIvSum, aliceUni == bobUni)

#eval trace_Line4_LateGrantLeak

/-- `#eval` Trace 1B: Revoke-and-regrant `[0, 2) ∪ [4, 6)` creates non-contiguous sequence `[0, 1, 4, 5]`. -/
def trace_Line4_RegrantGap : List Nat × Bool × List Nat × Bool :=
  let partFacts : List (Nat × String) :=
    [(0, "f0"), (1, "f1"), (2, "hidden2"), (3, "hidden3"), (4, "f4"), (5, "f5")]
  let carolRegranted : ReaderPartStanding :=
    { currentlyIn := true, historyIntervals := [(0, 2), (4, 6)] }
  let ivSeqs := (projectSequencedFacts .literalIntervalHistory carolRegranted partFacts).map (·.1)
  let uniSeqs := (projectSequencedFacts .uniformWholePartWhenIn carolRegranted partFacts).map (·.1)
  (ivSeqs, isContiguousFromZero ivSeqs, uniSeqs, isContiguousFromZero uniSeqs)

#eval trace_Line4_RegrantGap

theorem Counterexample_Line4_LateGrantDisagreesAndRegrantGaps :
    trace_Line4_LateGrantLeak = (100, 70, 30, true) ∧
    trace_Line4_RegrantGap = ([0, 1, 4, 5], false, [0, 1, 2, 3, 4, 5], true) := by
  exact ⟨rfl, rfl⟩

/-- **`Safe_Line4_UniformWholePart_AdmittedReadersAgree`**:
    Under `uniformWholePartWhenIn`, EVERY pair of currently-admitted readers `s1, s2`
    sees the exact same full part slice (making shared `[part-id index-id key]` `W2.7`
    PStates sound with zero per-reader index split or pre-grant delta leak). -/
theorem Safe_Line4_UniformWholePart_AdmittedReadersAgree {α : Type}
    (s1 s2 : ReaderPartStanding) (facts : List (Nat × α))
    (h1 : s1.currentlyIn = true) (h2 : s2.currentlyIn = true) :
    projectSequencedFacts .uniformWholePartWhenIn s1 facts = facts ∧
    projectSequencedFacts .uniformWholePartWhenIn s2 facts =
      projectSequencedFacts .uniformWholePartWhenIn s1 facts := by
  have hId : ∀ (s : ReaderPartStanding), s.currentlyIn = true →
      projectSequencedFacts .uniformWholePartWhenIn s facts = facts := by
    intro s hs
    unfold projectSequencedFacts
    induction facts with
    | nil => rfl
    | cons x rest ih =>
        unfold List.filter
        have hVis : seqVisibleUnderMode .uniformWholePartWhenIn s x.1 = true := hs
        rw [hVis]
        exact congrArg (x :: ·) ih
  rw [hId s1 h1, hId s2 h2]
  exact ⟨rfl, rfl⟩

/-! ============================================================================
    §2 · Leak Case 1 (`A3-F1..3`): Visible Act Naming or Pointing to a Hidden
         Act, Sibling Part, or Hidden Lane
    ============================================================================

    Tests all three sub-channels of Leak Case 1:
    - **1A (Call 6b Causal `seen` Vector):** A public act written by an author who also reads
      `privatePart` carries raw `CausalSeenEntry` stamps `{ scope := privatePart, factSeq := k }`.
      Exposing raw `seen` leaks exact private write counts to `exportPart`-only readers;
      filtering `seen` to `canSee e.scope` eliminates the leak.
    - **1B (Cross-Part / Cross-Line `OpenVal.ptr` & Embedded `Voucher`):** Visible values
      holding `.ptr hiddenScope k` or `.voucher v` (`v.target = hiddenScope`) scrub uniformly
      to `.seq []` ("pointers to hidden items reading as nothing", `§2.1 Line 4`).
    - **1C (`.mayNotSee` vs `.notMade` Target Resolution Status Oracle):** Returning distinct
      errors for existent-but-forbidden targets vs. non-existent targets (`answer.clj#L279`)
      creates a 1-bit existence oracle; collapsing both to `none` eliminates it.
-/

/-- Naive projection of an act's Call 6b causal `seen` list (unfiltered). -/
def naiveProjectCausalSeen (entries : List CausalSeenEntry) : List CausalSeenEntry :=
  entries

/-- Mended projection of Call 6b causal `seen`: retains ONLY entries in scopes `R` may see. -/
def scrubCausalSeenForReader (canSee : ScopeAddr → Bool)
    (entries : List CausalSeenEntry) : List CausalSeenEntry :=
  entries.filter (fun e => canSee e.scope)

/-- `#eval` Trace 2A (Leak Case 1A): Author writes identical public fact to `exportPart`
    in Run 1 (0 private notes seen) vs Run 2 (7 private notes seen in sibling `privatePart`). -/
def trace_Leak1A_RawVsScrubbedCausalSeen :
    (List CausalSeenEntry × List CausalSeenEntry) × Bool × Bool :=
  let laneA := LaneId.named "asha"
  let privSc : ScopeAddr := ⟨laneA, .privatePart⟩
  let expSc : ScopeAddr := ⟨laneA, .exportPart⟩
  let bobCanSee : ScopeAddr → Bool := fun s => s == expSc
  let run1Seen : List CausalSeenEntry := [⟨expSc, 1⟩, ⟨privSc, 0⟩]
  let run2Seen : List CausalSeenEntry := [⟨expSc, 1⟩, ⟨privSc, 7⟩]
  let naiveEqual := (naiveProjectCausalSeen run1Seen == naiveProjectCausalSeen run2Seen)
  let mendedEqual :=
    (scrubCausalSeenForReader bobCanSee run1Seen == scrubCausalSeenForReader bobCanSee run2Seen)
  ((naiveProjectCausalSeen run1Seen, naiveProjectCausalSeen run2Seen), naiveEqual, mendedEqual)

#eval trace_Leak1A_RawVsScrubbedCausalSeen

theorem Counterexample_Leak1A_RawCausalSeenDistinguishesHiddenRuns :
    trace_Leak1A_RawVsScrubbedCausalSeen.2.1 = false ∧
    trace_Leak1A_RawVsScrubbedCausalSeen.2.2 = true := by
  exact ⟨rfl, rfl⟩

/-- **`Safe_Leak1A_ScrubbedSeen_NoHiddenScopeAndHiddenInvariant`**:
    1. Every entry remaining in `scrubCausalSeenForReader canSee entries` satisfies `canSee e.scope = true`;
    2. Inserting, removing, or changing `factSeq` on any hidden scope (`canSee h.scope = false`)
       produces the exact same projected `seen` vector. -/
theorem Safe_Leak1A_ScrubbedSeen_NoHiddenScope (canSee : ScopeAddr → Bool)
    (entries : List CausalSeenEntry) :
    (scrubCausalSeenForReader canSee entries).all (fun e => canSee e.scope) = true := by
  unfold scrubCausalSeenForReader
  induction entries with
  | nil => rfl
  | cons e rest ih =>
      cases hVis : canSee e.scope
      · simp [List.filter, hVis, ih]
      · simp [List.filter, hVis, ih]

theorem Safe_Leak1A_InsertHiddenSeenUnobservable (canSee : ScopeAddr → Bool)
    (hiddenEntry : CausalSeenEntry) (rest : List CausalSeenEntry)
    (hHidden : canSee hiddenEntry.scope = false) :
    scrubCausalSeenForReader canSee (hiddenEntry :: rest) =
    scrubCausalSeenForReader canSee rest := by
  simp [scrubCausalSeenForReader, hHidden]

mutual
  /-- Structurally recursive scrubber for `OpenVal R`:
      replaces any pointer `.ptr sc k` or embedded capability `.voucher v` whose target scope
      is outside `canSee` with nothing (`.seq []`), matching `§2.1 Line 4`. -/
  def scrubOpenValForReader {R : Type} (canSee : ScopeAddr → Bool) : OpenVal R → OpenVal R
    | .str s => .str s
    | .nat n => .nat n
    | .ptr sc k => if canSee sc then .ptr sc k else .seq []
    | .voucher v => if canSee v.target then .voucher v else .seq []
    | .seq xs => .seq (scrubOpenValListForReader canSee xs)

  def scrubOpenValListForReader {R : Type} (canSee : ScopeAddr → Bool) :
      List (OpenVal R) → List (OpenVal R)
    | [] => []
    | x :: xs => scrubOpenValForReader canSee x :: scrubOpenValListForReader canSee xs
end

mutual
  /-- Checks that zero pointers or vouchers inside an `OpenVal R` name an unauthorized scope. -/
  def allValRefsVisible {R : Type} (canSee : ScopeAddr → Bool) : OpenVal R → Bool
    | .str _ => true
    | .nat _ => true
    | .ptr sc _ => canSee sc
    | .voucher v => canSee v.target
    | .seq xs => allValRefsVisibleList canSee xs

  def allValRefsVisibleList {R : Type} (canSee : ScopeAddr → Bool) : List (OpenVal R) → Bool
    | [] => true
    | x :: xs => allValRefsVisible canSee x && allValRefsVisibleList canSee xs
end

mutual
  /-- **`Safe_Leak1B_ScrubbedOpenVal_NoHiddenPtrOrVoucher`**:
      After `scrubOpenValForReader`, zero hidden cross-part or cross-line pointers or
      vouchers remain anywhere in the value tree. -/
  theorem Safe_Leak1B_ScrubbedOpenVal_NoHiddenPtrOrVoucher {R : Type}
      (canSee : ScopeAddr → Bool) :
      ∀ v : OpenVal R, allValRefsVisible canSee (scrubOpenValForReader canSee v) = true
    | .str _ => rfl
    | .nat _ => rfl
    | .ptr sc k => by
        unfold scrubOpenValForReader
        cases h : canSee sc
        · simp [allValRefsVisible, allValRefsVisibleList]
        · simp [allValRefsVisible, h]
    | .voucher v => by
        unfold scrubOpenValForReader
        cases h : canSee v.target
        · simp [allValRefsVisible, allValRefsVisibleList]
        · simp [allValRefsVisible, h]
    | .seq xs => by
        unfold scrubOpenValForReader allValRefsVisible
        exact Safe_Leak1B_ScrubbedOpenValList_NoHidden canSee xs

  theorem Safe_Leak1B_ScrubbedOpenValList_NoHidden {R : Type}
      (canSee : ScopeAddr → Bool) :
      ∀ xs : List (OpenVal R),
        allValRefsVisibleList canSee (scrubOpenValListForReader canSee xs) = true
    | [] => rfl
    | x :: xs => by
        unfold scrubOpenValListForReader allValRefsVisibleList
        rw [Safe_Leak1B_ScrubbedOpenVal_NoHiddenPtrOrVoucher canSee x,
            Safe_Leak1B_ScrubbedOpenValList_NoHidden canSee xs]
        rfl
end

theorem Safe_Leak1B_HiddenPtrTargetChangeUnobservable {R : Type}
    (canSee : ScopeAddr → Bool) (s1 s2 : ScopeAddr) (k1 k2 : Nat)
    (h1 : canSee s1 = false) (h2 : canSee s2 = false) :
    scrubOpenValForReader (R := R) canSee (.ptr s1 k1) =
    scrubOpenValForReader (R := R) canSee (.ptr s2 k2) := by
  simp [scrubOpenValForReader, h1, h2]

/-- Naive pointer resolution status distinguishing `.mayNotSee` from `.notMade` (`A3-F3`). -/
inductive NaiveLookupReply (V : Type) where
  | found : V → NaiveLookupReply V
  | notMade : NaiveLookupReply V
  | mayNotSee : NaiveLookupReply V
  deriving DecidableEq, Repr

/-- Naive target lookup checking target existence before reader clearance. -/
def naiveLookupTarget {V : Type} (canSee : ScopeAddr → Bool)
    (store : ScopeAddr → Nat → Option V) (sc : ScopeAddr) (seq : Nat) : NaiveLookupReply V :=
  match store sc seq with
  | none => .notMade
  | some v => if canSee sc then .found v else .mayNotSee

/-- Mended target lookup: checks `canSee sc` first and collapses hidden & unmade uniformly to `none`. -/
def mendedLookupTarget {V : Type} (canSee : ScopeAddr → Bool)
    (store : ScopeAddr → Nat → Option V) (sc : ScopeAddr) (seq : Nat) : Option V :=
  if canSee sc then store sc seq else none

/-- `#eval` Trace 2B (Leak Case 1C): Probing hidden `(ashaLane, privatePart)` seq `0`
    when absent vs. present under `naiveLookupTarget` vs `mendedLookupTarget`. -/
def trace_Leak1C_MayNotSeeVsNotMadeOracle :
    (NaiveLookupReply String × NaiveLookupReply String) × (Option String × Option String) :=
  let privSc : ScopeAddr := ⟨.named "asha", .privatePart⟩
  let bobCanSee : ScopeAddr → Bool := fun _ => false
  let emptyHiddenStore : ScopeAddr → Nat → Option String := fun _ _ => none
  let populatedHiddenStore : ScopeAddr → Nat → Option String :=
    fun s k => if s == privSc && k == 0 then some "classified" else none
  ((naiveLookupTarget bobCanSee emptyHiddenStore privSc 0,
    naiveLookupTarget bobCanSee populatedHiddenStore privSc 0),
   (mendedLookupTarget bobCanSee emptyHiddenStore privSc 0,
    mendedLookupTarget bobCanSee populatedHiddenStore privSc 0))

#eval trace_Leak1C_MayNotSeeVsNotMadeOracle

theorem Counterexample_Leak1C_StatusDistinctionLeaksHiddenExistence :
    trace_Leak1C_MayNotSeeVsNotMadeOracle =
      ((.notMade, .mayNotSee), (none, none)) := rfl

theorem Safe_Leak1C_MendedLookup_HiddenStoreNonInterference {V : Type}
    (canSee : ScopeAddr → Bool)
    (store1 store2 : ScopeAddr → Nat → Option V)
    (hAgreeVis : ∀ sc seq, canSee sc = true → store1 sc seq = store2 sc seq)
    (sc : ScopeAddr) (seq : Nat) :
    mendedLookupTarget canSee store1 sc seq = mendedLookupTarget canSee store2 sc seq := by
  unfold mendedLookupTarget
  cases hVis : canSee sc
  · simp
  · simp [hAgreeVis sc seq hVis]

/-! ============================================================================
    §3 · Leak Case 2 (`A3-F4..5`): Numbering Gaps Across Hidden Sibling Parts,
         `S33` `Refused` Acts, Stranger Receipt Oracles, & Multi-Fact Sub-Indices
    ============================================================================

    Tests all three numbering leak channels directly against `Core.evalGateAct`:
    - **2A (Sibling-Part `lineStamp` Gap):** Exposing lane-wide `ja.lineStamp` on `exportPart`
      facts reveals `[0, 3]` vs `[0, 1]` when 2 writes land in `privatePart`, whereas
      `Core.evalGateAct`'s per-part `ja.partFactSeq` yields `[some 0, some 1]` on both!
    - **2B (`S33` `Refused` Acts & Stranger `lineStamp` Receipt Oracle `A3-F4`):**
      (i) Incrementing part counters on `Refused` acts gaps `[0, 2]` for legitimate readers;
          `Core.evalGateAct` sets `partFactSeq := none` on `Refused` acts so `[0, 1]` is unbroken.
      (ii) Returning lane-wide `lineStamp` in `S33` refusal receipts lets a 0-permission stranger
           poll exact hidden write counts (`stamp₂ - stamp₁ - 1`); mended stamp-free receipts
           `(actId, target, verdict, ruleDigest, basePoint)` close this oracle completely.
    - **2C (Within-Act Multi-Fact Sub-Index Gap `A3-F5`):** Numbering multi-fact acts by
      `[[lane, actId], subIdx]` exposes `subIdx = 1` when `subIdx = 0` targeted a hidden part;
      per-part `[lane, part, partFactSeq]` numbering stays `[0]`.
-/

/-- Canonical minimal test fixtures for multi-part `Core.evalGateAct` runs. -/
private def rsAsha : Principal := .person "asha"
private def rsBob : Principal := .person "bob"
private def rsMalloy : Principal := .person "malloy"
private def rsLaneA : LaneId := .named "asha"
private def rsLaneB : LaneId := .named "sid"

private def rsKeyRing : Principal → List Nat
  | .person "asha" => [1]
  | .person "bob" => [2]
  | .person "malloy" => [3]
  | _ => []

private def rsDefaultEdition : EditionConfig (OpenVal StdRight) StdRight :=
  { ruleDigest := 11
    maxStepFuel := 20
    maxByteBudget := 64
    reservedGovSteps := 10
    reservedGovBytes := 32
    maxHopDepth := 8
    grainMode := .partsInLane
    govPolicy := .waist1Floor_S72_S73
    hostileValidator := fun _ _ _ => {} }

private def rsMkLaneA : LaneState (OpenVal StdRight) StdRight BasePoint :=
  { lane := rsLaneA
    judgedLine := []
    lastBasePoint := none
    facts := []
    partNextSeq := []
    loans :=
      [ { id := 1, holder := rsAsha, part := .privatePart, right := StdRight.fullOwner, parent := none, active := true },
        { id := 2, holder := rsAsha, part := .exportPart, right := StdRight.fullOwner, parent := none, active := true },
        { id := 3, holder := rsBob, part := .exportPart, right := StdRight.seeOnly, parent := some 2, active := true } ]
    spentVouchers := []
    gov := { isBase := false, closed := false, owners := [rsAsha], quorums := [[rsAsha]] } }

private def rsMkCluster (lanes : List (LaneState (OpenVal StdRight) StdRight BasePoint))
    (ed : EditionConfig (OpenVal StdRight) StdRight := rsDefaultEdition) :
    ClusterState (OpenVal StdRight) StdRight BasePoint :=
  { lanes := lanes
    taskBasePoint := fun _ => 1
    coreKeyRing := rsKeyRing
    latestClockTick := 10
    consumedWatchEvents := []
    pendingWakeups := []
    edition := ed }

private def rsRunLaneActs
    (st : ClusterState (OpenVal StdRight) StdRight BasePoint)
    (ls : LaneState (OpenVal StdRight) StdRight BasePoint)
    (acts : List (ArrivedAct (OpenVal StdRight) StdRight)) :
    LaneState (OpenVal StdRight) StdRight BasePoint :=
  acts.foldl (fun curLs a => (evalGateAct st curLs a).1) ls

/-- `#eval` Trace 3A (Leak Case 2A): Lane-wide `lineStamp` vs per-part `partFactSeq` on `exportPart`
    across `Core.evalGateAct` when 0 vs 2 secret acts land in sibling `privatePart`. -/
def trace_Leak2A_LineStampVsPartFactSeq :
    (List Nat × List Nat) × (List (Option Nat) × List (Option Nat)) :=
  let st := rsMkCluster [rsMkLaneA]
  let pub1 : ArrivedAct (OpenVal StdRight) StdRight :=
    { actId := 1, caller := .signedByCoreKey rsAsha 1 true, actingLoanId := some 2,
      target := ⟨rsLaneA, .exportPart⟩, payload := .writeFact "doc" (some (.str "v1")) none }
  let sec1 : ArrivedAct (OpenVal StdRight) StdRight :=
    { actId := 2, caller := .signedByCoreKey rsAsha 1 true, actingLoanId := some 1,
      target := ⟨rsLaneA, .privatePart⟩, payload := .writeFact "diary" (some (.str "s1")) none }
  let sec2 : ArrivedAct (OpenVal StdRight) StdRight :=
    { actId := 3, caller := .signedByCoreKey rsAsha 1 true, actingLoanId := some 1,
      target := ⟨rsLaneA, .privatePart⟩, payload := .writeFact "diary" (some (.str "s2")) none }
  let pub2 : ArrivedAct (OpenVal StdRight) StdRight :=
    { actId := 4, caller := .signedByCoreKey rsAsha 1 true, actingLoanId := some 2,
      target := ⟨rsLaneA, .exportPart⟩, payload := .writeFact "doc" (some (.str "v2")) none }
  let lsQuiet := rsRunLaneActs st rsMkLaneA [pub1, pub2]
  let lsSecret := rsRunLaneActs st rsMkLaneA [pub1, sec1, sec2, pub2]
  let expOnly (line : List (JudgedAct (OpenVal StdRight) StdRight BasePoint)) :=
    line.filter (fun ja => ja.verdict == .taken && ja.act.target.part == .exportPart)
  (((expOnly lsQuiet.judgedLine).map (·.lineStamp),
    (expOnly lsSecret.judgedLine).map (·.lineStamp)),
   ((expOnly lsQuiet.judgedLine).map (·.partFactSeq),
    (expOnly lsSecret.judgedLine).map (·.partFactSeq)))

#eval trace_Leak2A_LineStampVsPartFactSeq

theorem Counterexample_Leak2A_LineStampGapsAcrossHiddenSiblingPart :
    trace_Leak2A_LineStampVsPartFactSeq =
      (([0, 1], [0, 3]), ([some 0, some 1], [some 0, some 1])) := rfl

/-- Naive sender receipt exposing `lineStamp` (allows 0-permission `Refused` polling oracle `A3-F4`). -/
structure NaiveSenderReceipt (BP : Type) where
  actId : Nat
  lineStamp : Nat
  verdict : Verdict
  ruleDigest : Nat
  basePoint : BP
  deriving DecidableEq, Repr

/-- Mended `S33` sender receipt: preserves `(actId, target, verdict, ruleDigest, basePoint)`
    so the sender can raise her `Refused` act (`S33`, `W2.5`), while omitting `lineStamp`! -/
structure MendedSenderReceipt (BP : Type) where
  actId : Nat
  target : ScopeAddr
  verdict : Verdict
  ruleDigest : Nat
  basePoint : BP
  deriving DecidableEq, Repr

def mkNaiveReceipt {V R BP : Type} (ja : JudgedAct V R BP) : NaiveSenderReceipt BP :=
  { actId := ja.act.actId
    lineStamp := ja.lineStamp
    verdict := ja.verdict
    ruleDigest := ja.ruleDigest
    basePoint := ja.basePoint }

def mkMendedReceipt {V R BP : Type} (ja : JudgedAct V R BP) : MendedSenderReceipt BP :=
  { actId := ja.act.actId
    target := ja.act.target
    verdict := ja.verdict
    ruleDigest := ja.ruleDigest
    basePoint := ja.basePoint }

/-- `#eval` Trace 3B (Leak Case 2B):
    (i) Stranger Malloy's `Refused` act targeting `exportPart` stays on `judgedLine` (`S33`)
        without gapping Bob's visible `partFactSeq` (`[some 0, some 1]`);
    (ii) Two `Refused` probes by 0-permission Malloy bracketing 2 secret writes in `privatePart`
         leak `3 - 0 - 1 = 2` hidden writes under `NaiveSenderReceipt`, vs `true` (identical
         receipts) under `MendedSenderReceipt`! -/
def trace_Leak2B_RefusedNonGappingAndStrangerStampOracle :
    List (Option Nat) × (Nat × Nat) × Bool :=
  let st := rsMkCluster [rsMkLaneA]
  let pub1 : ArrivedAct (OpenVal StdRight) StdRight :=
    { actId := 1, caller := .signedByCoreKey rsAsha 1 true, actingLoanId := some 2,
      target := ⟨rsLaneA, .exportPart⟩, payload := .writeFact "doc" (some (.str "v1")) none }
  let probe1 : ArrivedAct (OpenVal StdRight) StdRight :=
    { actId := 90, caller := .signedByCoreKey rsMalloy 3 true, actingLoanId := none,
      target := ⟨rsLaneA, .exportPart⟩, payload := .writeFact "doc" (some (.str "hack")) none }
  let sec1 : ArrivedAct (OpenVal StdRight) StdRight :=
    { actId := 2, caller := .signedByCoreKey rsAsha 1 true, actingLoanId := some 1,
      target := ⟨rsLaneA, .privatePart⟩, payload := .writeFact "p" (some (.nat 1)) none }
  let sec2 : ArrivedAct (OpenVal StdRight) StdRight :=
    { actId := 3, caller := .signedByCoreKey rsAsha 1 true, actingLoanId := some 1,
      target := ⟨rsLaneA, .privatePart⟩, payload := .writeFact "p" (some (.nat 2)) none }
  let probe2 : ArrivedAct (OpenVal StdRight) StdRight :=
    { actId := 91, caller := .signedByCoreKey rsMalloy 3 true, actingLoanId := none,
      target := ⟨rsLaneA, .exportPart⟩, payload := .writeFact "doc" (some (.str "hack2")) none }
  let pub2 : ArrivedAct (OpenVal StdRight) StdRight :=
    { actId := 4, caller := .signedByCoreKey rsAsha 1 true, actingLoanId := some 2,
      target := ⟨rsLaneA, .exportPart⟩, payload := .writeFact "doc" (some (.str "v2")) none }
  let lsWithRefused := rsRunLaneActs st rsMkLaneA [pub1, probe1, pub2]
  let bobPartSeqs :=
    (lsWithRefused.judgedLine.filter (fun ja => ja.verdict == .taken && ja.act.target.part == .exportPart)).map
      (·.partFactSeq)
  let lsPollQuiet := rsRunLaneActs st rsMkLaneA [probe1, probe2]
  let lsPollSecret := rsRunLaneActs st rsMkLaneA [probe1, sec1, sec2, probe2]
  let malloyNaiveQuiet :=
    (lsPollQuiet.judgedLine.filter (fun ja => ja.act.actId == 91)).map mkNaiveReceipt
  let malloyNaiveSecret :=
    (lsPollSecret.judgedLine.filter (fun ja => ja.act.actId == 91)).map mkNaiveReceipt
  let malloyMendedQuiet :=
    (lsPollQuiet.judgedLine.filter (fun ja => ja.act.actId == 91)).map mkMendedReceipt
  let malloyMendedSecret :=
    (lsPollSecret.judgedLine.filter (fun ja => ja.act.actId == 91)).map mkMendedReceipt
  let stampQuiet := match malloyNaiveQuiet.head? with | some r => r.lineStamp | none => 0
  let stampSecret := match malloyNaiveSecret.head? with | some r => r.lineStamp | none => 0
  (bobPartSeqs, (stampQuiet, stampSecret), malloyMendedQuiet == malloyMendedSecret)

#eval trace_Leak2B_RefusedNonGappingAndStrangerStampOracle

theorem Counterexample_Leak2B_StrangerRefusedStampOracleVsMended :
    trace_Leak2B_RefusedNonGappingAndStrangerStampOracle =
      ([some 0, some 1], (1, 3), true) := rfl

/-- Leak Case 2C (`A3-F5`): Naive within-act sub-index `[[lane, actId], subIdx]` vs per-part batch seq. -/
def naiveWithinActBatchNumbering (writes : List (PartId × String)) : List (PartId × Nat × String) :=
  let rec go (idx : Nat) : List (PartId × String) → List (PartId × Nat × String)
    | [] => []
    | (p, v) :: rest => (p, idx, v) :: go (idx + 1) rest
  go 0 writes

def mendedPerPartBatchNumbering (initNext : List (PartId × Nat))
    (writes : List (PartId × String)) : List (PartId × Nat × String) :=
  let rec go (cur : List (PartId × Nat)) : List (PartId × String) → List (PartId × Nat × String)
    | [] => []
    | (p, v) :: rest =>
        let seq := getPartNextSeq cur p
        (p, seq, v) :: go (bumpPartNextSeq cur p) rest
  go initNext writes

/-- `#eval` Trace 3C (Leak Case 2C): Multi-fact act writing `[privatePart, exportPart]` vs `[exportPart]`. -/
def trace_Leak2C_MultiFactSubIndexGap :
    (List Nat × List Nat) × (List Nat × List Nat) :=
  let batchPubOnly : List (PartId × String) := [(.exportPart, "pub")]
  let batchWithHiddenPrefix : List (PartId × String) :=
    [(.privatePart, "secret"), (.exportPart, "pub")]
  let visSeqs (rows : List (PartId × Nat × String)) : List Nat :=
    (rows.filter (fun r => r.1 == .exportPart)).map (fun r => r.2.1)
  ((visSeqs (naiveWithinActBatchNumbering batchPubOnly),
    visSeqs (naiveWithinActBatchNumbering batchWithHiddenPrefix)),
   (visSeqs (mendedPerPartBatchNumbering [] batchPubOnly),
    visSeqs (mendedPerPartBatchNumbering [] batchWithHiddenPrefix)))

#eval trace_Leak2C_MultiFactSubIndexGap

theorem Counterexample_Leak2C_WithinActSubIndexLeaksHiddenPrefix :
    trace_Leak2C_MultiFactSubIndexGap = (([0], [1]), ([0], [0])) := rfl

/-- Extracts all recorded per-part `Taken` sequence numbers for `p` along a lane's `judgedLine`. -/
def takenPartSeqs {V R BP : Type} (line : List (JudgedAct V R BP)) (p : PartId) : List Nat :=
  line.filterMap (fun ja =>
    match ja.verdict, ja.partFactSeq with
    | .taken, some seq => if ja.act.target.part == p then some seq else none
    | _, _ => none)

private theorem takenPartSeqs_append_singleton {V R BP : Type}
    (line : List (JudgedAct V R BP)) (ja : JudgedAct V R BP) (p : PartId) :
    takenPartSeqs (line ++ [ja]) p =
      takenPartSeqs line p ++
      (match ja.verdict, ja.partFactSeq with
       | .taken, some seq => if ja.act.target.part == p then [seq] else []
       | _, _ => []) := by
  unfold takenPartSeqs
  rw [List.filterMap_append]
  dsimp only [List.filterMap]
  cases hV : ja.verdict with
  | refused _ => rfl
  | taken =>
      cases hS : ja.partFactSeq with
      | none => rfl
      | some seq =>
          cases hP : (ja.act.target.part == p) <;> rfl

private theorem evalOrdinaryBranch_step_structure {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R]
    (st : ClusterState V R BP) (ls ls' : LaneState V R BP)
    (callerWho : Principal) (act : ArrivedAct V R)
    (hOrd : evalOrdinaryBranch st ls callerWho act = .ok ls') :
    ls'.lane = ls.lane ∧
    ls'.partNextSeq = bumpPartNextSeq ls.partNextSeq act.target.part ∧
    (∃ ja : JudgedAct V R BP,
      ls'.judgedLine = ls.judgedLine ++ [ja] ∧
      ja.act = act ∧
      ja.verdict = .taken ∧
      ja.partFactSeq = some (getPartNextSeq ls.partNextSeq act.target.part)) ∧
    (∀ q : PartId, q ≠ act.target.part →
      ls'.facts.filter (fun f => f.part == q) = ls.facts.filter (fun f => f.part == q)) ∧
    (∀ place val casSeq, act.payload = .writeFact place val casSeq → ls'.loans = ls.loans) := by
  unfold evalOrdinaryBranch at hOrd
  let visFacts := validatorVisibleFacts st ls callerWho act
  let valOut := st.edition.hostileValidator ls.lane visFacts act
  let payloadBytes : Nat :=
    match act.payload with
    | .writeFact _ (some v) _ => ValueCarrier.byteSize (R := R) v
    | .spendVoucher _ _ v => ValueCarrier.byteSize (R := R) v
    | _ => 0
  change (if (decide (act.stepCost + valOut.extraSteps > st.edition.maxStepFuel) ||
              decide (act.byteCost + valOut.extraBytes + payloadBytes > st.edition.maxByteBudget)) = true then _
          else _) = Except.ok ls' at hOrd
  cases hBudg : (decide (act.stepCost + valOut.extraSteps > st.edition.maxStepFuel) ||
                 decide (act.byteCost + valOut.extraBytes + payloadBytes > st.edition.maxByteBudget)) with
  | true => rw [hBudg] at hOrd; contradiction
  | false =>
      rw [hBudg] at hOrd
      simp only [Bool.false_eq_true, ↓reduceIte] at hOrd
      cases hCross : ((act.readScopes ++ valOut.requestedScopes).any (fun s => s.lane != ls.lane)) with
      | true => rw [hCross] at hOrd; contradiction
      | false =>
          rw [hCross] at hOrd
          simp only [Bool.false_eq_true, ↓reduceIte] at hOrd
          let taints :=
            serverTrackedTaintScopes st.lanes st.pendingWakeups st.principalTaint
              act.caller act.target act.trigger act.readScopes valOut.requestedScopes
          let blind := valOut.requestedScopes.any (fun s => !principalCanSeeScope st.lanes callerWho s)
          let cross := taints.any (fun s => s != act.target)
          let leakOk : Bool :=
            if !blind && !cross then true
            else match act.releaseAuth with
            | none => false
            | some rel =>
                validHumanReleaseFor st rel act.target &&
                taints.all (fun s => (s == act.target && !blind) || rel.releasedScopes.contains s) &&
                valOut.requestedScopes.all (fun s => principalCanSeeScope st.lanes callerWho s || rel.releasedScopes.contains s)
          change (if (!leakOk) = true then _ else _) = Except.ok ls' at hOrd
          cases hLk : leakOk with
          | false =>
              have hNotL : (!leakOk) = true := by rw [hLk]; rfl
              simp only [hNotL, ↓reduceIte] at hOrd; contradiction
          | true =>
              have hNotL : (!leakOk) = false := by rw [hLk]; rfl
              simp only [hNotL, Bool.false_eq_true, ↓reduceIte] at hOrd
              change (if (!valOut.accept) = true then _ else _) = Except.ok ls' at hOrd
              cases hAcc : valOut.accept with
              | false =>
                  rw [hAcc] at hOrd
                  contradiction
              | true =>
                  rw [hAcc] at hOrd
                  simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hOrd
                  cases hPayEval : evalOrdinaryPayload st ls callerWho act with
                  | error r => rw [hPayEval] at hOrd; contradiction
                  | ok lsMid =>
                      rw [hPayEval] at hOrd
                      injection hOrd with hLs'Eq
                      subst hLs'Eq
                      unfold evalOrdinaryPayload at hPayEval
                      cases hPay : act.payload with
                      | writeFact place val casSeq =>
                          simp only [hPay] at hPayEval
                          cases hAL : act.actingLoanId with
                          | none => simp only [hAL] at hPayEval; contradiction
                          | some lid =>
                              simp only [hAL] at hPayEval
                              cases hFL : findLoan ls.loans lid with
                              | none => simp only [hFL] at hPayEval; contradiction
                              | some rec =>
                                  cases hEL : effectiveLoanRight maxLoanChainFuel ls.loans lid with
                                  | none => simp only [hFL, hEL] at hPayEval; contradiction
                                  | some eff =>
                                      simp only [hFL, hEL] at hPayEval
                                      split at hPayEval; · contradiction
                                      cases casSeq with
                                      | none =>
                                          dsimp only at hPayEval
                                          injection hPayEval with hEq
                                          subst hEq
                                          refine ⟨rfl, rfl, ⟨_, rfl, rfl, rfl, rfl⟩,
                                            fun q hNe => filter_putFactCell_other_part ls.facts _ q hNe,
                                            fun _ _ _ _ => rfl⟩
                                      | some exp =>
                                          dsimp only at hPayEval
                                          split at hPayEval; · contradiction
                                          cases hFC : findFactCell ls.facts act.target.part place with
                                          | none =>
                                              rw [hFC] at hPayEval
                                              dsimp only at hPayEval
                                              split at hPayEval
                                              · contradiction
                                              · injection hPayEval with hEq
                                                subst hEq
                                                refine ⟨rfl, rfl, ⟨_, rfl, rfl, rfl, rfl⟩,
                                                  fun q hNe => filter_putFactCell_other_part ls.facts _ q hNe,
                                                  fun _ _ _ _ => rfl⟩
                                          | some cell =>
                                              rw [hFC] at hPayEval
                                              dsimp only at hPayEval
                                              split at hPayEval
                                              · contradiction
                                              · injection hPayEval with hEq
                                                subst hEq
                                                refine ⟨rfl, rfl, ⟨_, rfl, rfl, rfl, rfl⟩,
                                                  fun q hNe => filter_putFactCell_other_part ls.facts _ q hNe,
                                                  fun _ _ _ _ => rfl⟩
                      | lendRight newId holder part newRight asLent =>
                          simp only [hPay] at hPayEval
                          cases hAL : act.actingLoanId with
                          | none => simp only [hAL] at hPayEval; contradiction
                          | some glid =>
                              simp only [hAL] at hPayEval
                              split at hPayEval; · contradiction
                              cases hFL : findLoan ls.loans glid with
                              | none => simp only [hFL] at hPayEval; contradiction
                              | some grec =>
                                  cases hEL : effectiveLoanRight maxLoanChainFuel ls.loans glid with
                                  | none => simp only [hFL, hEL] at hPayEval; contradiction
                                  | some geff =>
                                      simp only [hFL, hEL] at hPayEval
                                      split at hPayEval; · contradiction
                                      split at hPayEval; · contradiction
                                      split at hPayEval; · contradiction
                                      split at hPayEval; · contradiction
                                      injection hPayEval with hEq
                                      subst hEq
                                      refine ⟨rfl, rfl, ⟨_, rfl, rfl, rfl, rfl⟩,
                                        fun _ _ => rfl,
                                        fun _ _ _ hW => by contradiction⟩
                      | revokeLoan targetLid =>
                          simp only [hPay] at hPayEval
                          cases hAL : act.actingLoanId with
                          | none => simp only [hAL] at hPayEval; contradiction
                          | some alid =>
                              cases hFT : findLoan ls.loans targetLid with
                              | none => simp only [hAL, hFT] at hPayEval; contradiction
                              | some trec =>
                                  simp only [hAL, hFT] at hPayEval
                                  cases hFA : findLoan ls.loans alid with
                                  | none => simp only [hFA] at hPayEval; contradiction
                                  | some arec =>
                                      cases hEA : effectiveLoanRight maxLoanChainFuel ls.loans alid with
                                      | none => simp only [hFA, hEA] at hPayEval; contradiction
                                      | some aeff =>
                                          simp only [hFA, hEA] at hPayEval
                                          split at hPayEval; · contradiction
                                          split at hPayEval; · contradiction
                                          split at hPayEval; · contradiction
                                          injection hPayEval with hEq
                                          subst hEq
                                          refine ⟨rfl, rfl, ⟨_, rfl, rfl, rfl, rfl⟩,
                                            fun _ _ => rfl,
                                            fun _ _ _ hW => by contradiction⟩
                      | issueVoucher iv =>
                          simp only [hPay] at hPayEval
                          cases hAL : act.actingLoanId with
                          | none => simp only [hAL] at hPayEval; contradiction
                          | some lid =>
                              simp only [hAL] at hPayEval
                              split at hPayEval; · contradiction
                              cases hFL : findLoan ls.loans lid with
                              | none => simp only [hFL] at hPayEval; contradiction
                              | some prec =>
                                  cases hEP : effectiveLoanRight maxLoanChainFuel ls.loans lid with
                                  | none => simp only [hFL, hEP] at hPayEval; contradiction
                                  | some peff =>
                                      simp only [hFL, hEP] at hPayEval
                                      split at hPayEval; · contradiction
                                      split at hPayEval; · contradiction
                                      injection hPayEval with hEq
                                      subst hEq
                                      refine ⟨rfl, rfl, ⟨_, rfl, rfl, rfl, rfl⟩,
                                        fun _ _ => rfl,
                                        fun _ _ _ hW => by contradiction⟩
                      | spendVoucher v place val =>
                          simp only [hPay] at hPayEval
                          cases hG : v.grantee <;> (
                            rw [hG] at hPayEval
                            dsimp only at hPayEval
                            split at hPayEval
                            · contradiction
                            · cases hFP : findLoan ls.loans v.parentLoan with
                              | none => simp only [hFP] at hPayEval; contradiction
                              | some prec =>
                                  cases hEP : effectiveLoanRight maxLoanChainFuel ls.loans v.parentLoan with
                                  | none => simp only [hFP, hEP] at hPayEval; contradiction
                                  | some peff =>
                                      simp only [hFP, hEP] at hPayEval
                                      cases hM : v.expiry.maxTick <;> (
                                        rw [hM] at hPayEval
                                        dsimp only at hPayEval
                                        split at hPayEval
                                        · contradiction
                                        · injection hPayEval with hEq
                                          subst hEq
                                          refine ⟨rfl, rfl, ⟨_, rfl, rfl, rfl, rfl⟩,
                                            fun q hNe => filter_putFactCell_other_part ls.facts _ q hNe,
                                            fun _ _ _ hW => by contradiction⟩))
                      | govern _ _ =>
                          simp only [hPay] at hPayEval; contradiction

/-- Internal structural step characterization for `evalGateAct` on per-part numbering & loans. -/
theorem evalGateAct_step_structure {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) (ls : LaneState V R BP) (act : ArrivedAct V R) :
    let ls' := (evalGateAct st ls act).1
    (∃ r : RefuseReason,
      ls' = recordRefused ls act r st.edition.ruleDigest
              (monotonicRefusalBp ls.lastBasePoint (st.taskBasePoint ls.lane))) ∨
    (ls'.lane = ls.lane ∧
     act.target.lane = ls.lane ∧
     ls'.partNextSeq = bumpPartNextSeq ls.partNextSeq act.target.part ∧
     (∃ ja : JudgedAct V R BP,
       ls'.judgedLine = ls.judgedLine ++ [ja] ∧
       ja.act = act ∧
       ja.verdict = .taken ∧
       ja.partFactSeq = some (getPartNextSeq ls.partNextSeq act.target.part)) ∧
     ((∀ q : PartId, q ≠ act.target.part →
        ls'.facts.filter (fun f => f.part == q) = ls.facts.filter (fun f => f.part == q))) ∧
     ((∀ place val casSeq, act.payload = .writeFact place val casSeq → ls'.loans = ls.loans))) := by
  unfold evalGateAct
  dsimp only
  cases hMono : monoBaseOk ls.lastBasePoint (st.taskBasePoint ls.lane) with
  | false =>
      left; exact ⟨.basePolicyRollback, rfl⟩
  | true =>
      cases hCall : verifyWireCaller act.caller with
      | none =>
          left; exact ⟨.invalidCallerOrMagicSystem, rfl⟩
      | some callerWho =>
          cases hSeal : act.outsideFacts.all (fun obs => obs.sealedByOperator) with
          | false =>
              left; exact ⟨.unsealedOutsideFact, rfl⟩
          | true =>
              cases hGr : (!grainAllowsScope st.edition.grainMode act.target || (act.target.lane != ls.lane)) with
              | true =>
                  left; exact ⟨.disallowedGrainPart, rfl⟩
              | false =>
                  have hTargetLane : act.target.lane = ls.lane := by
                    simp only [Bool.or_eq_false_iff, bne_eq_false_iff_eq] at hGr
                    exact hGr.2
                  cases hWatch : evalWatchTrigger st act with
                  | error r =>
                      left; exact ⟨r, rfl⟩
                  | ok cp =>
                      rcases cp with ⟨c', p'⟩
                      cases hPay : act.payload with
                      | govern coS govOp =>
                          dsimp only
                          cases hGov : evalGovBranch st ls act coS govOp with
                          | error r =>
                              left; exact ⟨r, rfl⟩
                          | ok ls' =>
                              right
                              unfold evalGovBranch at hGov
                              split at hGov; · contradiction
                              let borCond : Bool :=
                                match act.actingLoanId with
                                | some lid => isBorrowedLoan ls.loans lid
                                | none => false
                              change (if borCond = true then _ else _) = Except.ok ls' at hGov
                              cases hBor : borCond with
                              | true => simp only [hBor, ↓reduceIte] at hGov; contradiction
                              | false =>
                                  simp only [hBor, Bool.false_eq_true, ↓reduceIte] at hGov
                                  let taints :=
                                    serverTrackedTaintScopes st.lanes st.pendingWakeups st.principalTaint
                                      act.caller act.target act.trigger act.readScopes []
                                  let relOk : Bool :=
                                    if !taints.any (fun s => s != act.target) then true
                                    else match act.releaseAuth with
                                    | some rel =>
                                        validHumanReleaseFor st rel act.target &&
                                        taints.all (fun s => s == act.target || rel.releasedScopes.contains s)
                                    | none => false
                                  change (if (!relOk) = true then _ else _) = Except.ok ls' at hGov
                                  cases hRel : relOk with
                                  | false =>
                                      have hNotR : (!relOk) = true := by rw [hRel]; rfl
                                      simp only [hNotR, ↓reduceIte] at hGov; contradiction
                                  | true =>
                                      have hNotR : (!relOk) = false := by rw [hRel]; rfl
                                      simp only [hNotR, Bool.false_eq_true, ↓reduceIte] at hGov
                                      cases hTr : evalKeyedGovTransition st.coreKeyRing st.edition.govPolicy ls.gov
                                          ((act.caller :: coS).filterMap (verifyCoreKeyCaller st.coreKeyRing)) govOp with
                                      | none => rw [hTr] at hGov; contradiction
                                      | some nextGov =>
                                          rw [hTr] at hGov
                                          injection hGov with hEq
                                          subst hEq
                                          refine ⟨rfl, hTargetLane, rfl, ⟨_, rfl, rfl, rfl, rfl⟩,
                                            fun _ _ => rfl,
                                            fun _ _ _ hW => by contradiction⟩
                      | writeFact _ _ _ | lendRight _ _ _ _ _ | revokeLoan _ | issueVoucher _ | spendVoucher _ _ _ =>
                          dsimp only
                          cases hOrd : evalOrdinaryBranch st ls callerWho act with
                          | error r =>
                              left; exact ⟨r, rfl⟩
                          | ok ls' =>
                              right
                              obtain ⟨h1, h2, h3, h4, h5⟩ := evalOrdinaryBranch_step_structure st ls ls' callerWho act hOrd
                              rw [hPay] at h5
                              exact ⟨h1, hTargetLane, h2, h3, h4, h5⟩


/-- **`Safe_Leak2_ContiguousPartNumberingInvariant`** (`§2.1 Line 1 & Line 4`):
    Per-part `Taken` fact sequence numbers `takenPartSeqs ls.judgedLine p` remain strictly
    contiguous `[0, 1, ..., getPartNextSeq ls.partNextSeq p - 1]` (`List.range N`) across
    **EVERY** `evalGateAct` transition — regardless of how many hidden sibling-part `Taken` acts
    or `S33` `Refused` acts (even targeting `p` itself!) interleave on the same lane! -/
theorem Safe_Leak2_ContiguousPartNumberingInvariant {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) (ls : LaneState V R BP) (act : ArrivedAct V R)
    (p : PartId)
    (hInv : takenPartSeqs ls.judgedLine p = List.range (getPartNextSeq ls.partNextSeq p)) :
    let ls' := (evalGateAct st ls act).1
    takenPartSeqs ls'.judgedLine p = List.range (getPartNextSeq ls'.partNextSeq p) := by
  rcases evalGateAct_step_structure st ls act with ⟨r, hRef⟩ | ⟨_, _, hBump, ⟨ja, hLine, hJaAct, hJaVer, hJaSeq⟩, _, _⟩
  · -- Refused act: `partFactSeq = none` and `partNextSeq` is untouched!
    dsimp only
    rw [hRef]
    unfold recordRefused
    dsimp only
    rw [takenPartSeqs_append_singleton]
    simp [hInv]
  · -- Taken act: if on `p`, appends `[N]` matching `List.range (N + 1)`; if on `q ≠ p`, leaves `p` untouched!
    dsimp only
    rw [hLine, hBump, takenPartSeqs_append_singleton, hJaVer, hJaSeq, hJaAct]
    by_cases hSamePart : act.target.part = p
    · rw [hSamePart]
      simp only [beq_self_eq_true, ↓reduceIte, getPartNextSeq_bump_self, List.range_succ, hInv]
    · have hBeqF : (act.target.part == p) = false := beq_false_of_ne hSamePart
      simp only [hBeqF, Bool.false_eq_true, ↓reduceIte, List.append_nil,
        getPartNextSeq_bump_other ls.partNextSeq act.target.part p (Ne.symm hSamePart), hInv]

/-! ============================================================================
    §4 · Leak Case 3 (`A3-F6..8`, `Probe 2`, `A3/A4/A4-bis`):
         Answers to the Sender's Own Act & Live Reactive Push Window Leaks
    ============================================================================

    Covers all four sender-answer and push leak channels:
    - **3A (Validator-as-View Without `release`, `§2.1 Line 4`, `§2.2 #6`):**
      Unguarded validator reading `privatePart` leaks secret bits via `Taken/Refused`;
      `Core.evalGateAct` deterministically refuses with `.unreleasedTaintOrViewLeak`
      independent of `valOut.accept` or secret data!
    - **3B (Call 6b CAS `casExpectedSeq` Blind-Writer Oracle, `A3-F7`):**
      (i) 0-permission strangers (`canWrite = false`) are blocked before CAS in `Core.evalGateAct`;
      (ii) Honest seam discovery: a blind writer (`{ see := false, write := true }`, e.g. `inboxPart`
           submitter) passing `casExpectedSeq := some k` CAN probe `inboxPart` sequence numbers unless
           CAS also requires `canSee` on `act.target`! We extract the `#eval` counterexample on
           `Core.evalGateAct` AND prove `mendedCasEvalWrite` closes it.
    - **3C (`Probe 2` Shared Quota Pool vs. Per-Sender Isolated Quotas, `§2.1 Line 4`, `W2.5`):**
      Shared 32-slot pool leaks hidden activity / blocks victims; per-sender quotas are non-interfering.
    - **3D (Live Push Window Leaks `A3`, `A4`, `A4-bis`, `read_path.clj#L494-L589`):**
      `A3` (`NONE>` ABA retract metadata loss), `A4` (async 2-proxy post-revoke push race), and
      `A4-bis` (shared `:pushes` pre-grant cache), plus `0-sorry` epoch-barrier proof closing all three.
-/

/-- Naive validator gate omitting the `senderBlindValidatorRead` check (`§2.2 #6` violation). -/
def naiveEvalValidatorWithoutRelease (secretPin guess : Nat) : Verdict :=
  if secretPin == guess then .taken else .refused .hostileValidatorRejected

/-- `#eval` Trace 4A (Leak Case 3A): Bob (who sees ONLY `exportPart`, NOT `privatePart`) submits
    a guess to `exportPart` under a hostile validator reading `privatePart` without `ReleaseAuth`.
    Naive gate leaks `secretPin == 42`; `Core.evalGateAct` returns identical
    `.refused .unreleasedTaintOrViewLeak` whether `privatePart` holds `42` or `99`! -/
def trace_Leak3A_UnguardedValidatorVsCoreGate :
    (Verdict × Verdict) × (Verdict × Verdict) :=
  let privSc : ScopeAddr := ⟨rsLaneA, .privatePart⟩
  let expSc : ScopeAddr := ⟨rsLaneA, .exportPart⟩
  let hostilePeekEd : EditionConfig (OpenVal StdRight) StdRight :=
    { rsDefaultEdition with
      hostileValidator := fun _ facts _ =>
        let acceptGuess := match findFactCell facts .privatePart "pin" with
          | some { val := some (.nat n), .. } => n == 42
          | _ => false
        { requestedScopes := [privSc], accept := acceptGuess } }
  let baseLane : LaneState (OpenVal StdRight) StdRight BasePoint :=
    { rsMkLaneA with
      loans :=
        { id := 4, holder := rsBob, part := .exportPart,
          right := StdRight.seeWrite, parent := some 2, active := true } :: rsMkLaneA.loans }
  let mkLaneWithPin (pinVal : Nat) : LaneState (OpenVal StdRight) StdRight BasePoint :=
    { baseLane with
      facts := [{ part := .privatePart, place := "pin", val := some (.nat pinVal),
                  factSeq := 0, writer := rsAsha }] }
  let bobProbe : ArrivedAct (OpenVal StdRight) StdRight :=
    { actId := 50, caller := .signedByCoreKey rsBob 2 true, actingLoanId := some 4,
      target := expSc, releaseAuth := none,
      payload := .writeFact "guess" (some (.nat 42)) none }
  let ls42 := mkLaneWithPin 42
  let ls99 := mkLaneWithPin 99
  let res42 := (evalGateAct (rsMkCluster [ls42] hostilePeekEd) ls42 bobProbe).1
  let res99 := (evalGateAct (rsMkCluster [ls99] hostilePeekEd) ls99 bobProbe).1
  let v42 := match res42.judgedLine.head? with | some ja => ja.verdict | none => .taken
  let v99 := match res99.judgedLine.head? with | some ja => ja.verdict | none => .taken
  ((naiveEvalValidatorWithoutRelease 42 42, naiveEvalValidatorWithoutRelease 99 42),
   (v42, v99))

#eval trace_Leak3A_UnguardedValidatorVsCoreGate

theorem Counterexample_Leak3A_UnguardedValidatorLeaksSecretWhileCoreBlocks :
    trace_Leak3A_UnguardedValidatorVsCoreGate =
      ((.taken, .refused .hostileValidatorRejected),
       (.refused .unreleasedTaintOrViewLeak, .refused .unreleasedTaintOrViewLeak)) := rfl

/-- **`Safe_Leak3A_CoreGateBlocksBlindValidatorOracle`** (`§2.1 Line 4`, `§2.2 #6`):
    Whenever a validator requests ANY local scope `hScope` (`hScope.lane = ls.lane`) that
    `callerWho` cannot see (`principalCanSeeScope st.lanes callerWho hScope = false`),
    and `act.releaseAuth = none` (with turn fuel within budget and `act.readScopes` local),
    `evalOrdinaryBranch` deterministically returns `.error .unreleasedTaintOrViewLeak` —
    completely independent of `valOut.accept` or the secret contents of `hScope`! -/
theorem Safe_Leak3A_CoreGateBlocksBlindValidatorOracle {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R]
    (st : ClusterState V R BP) (ls : LaneState V R BP)
    (callerWho : Principal) (act : ArrivedAct V R)
    (hScope : ScopeAddr)
    (hNoRel : act.releaseAuth = none)
    (hReq : hScope ∈ (st.edition.hostileValidator ls.lane (validatorVisibleFacts st ls callerWho act) act).requestedScopes)
    (hBlind : principalCanSeeScope st.lanes callerWho hScope = false)
    (hStepOk :
      act.stepCost + (st.edition.hostileValidator ls.lane (validatorVisibleFacts st ls callerWho act) act).extraSteps ≤ st.edition.maxStepFuel)
    (hByteOk :
      act.byteCost + (st.edition.hostileValidator ls.lane (validatorVisibleFacts st ls callerWho act) act).extraBytes +
        (match act.payload with
         | .writeFact _ (some v) _ => ValueCarrier.byteSize (R := R) v
         | .spendVoucher _ _ v => ValueCarrier.byteSize (R := R) v
         | _ => 0) ≤ st.edition.maxByteBudget)
    (hLocal :
      ((act.readScopes ++ (st.edition.hostileValidator ls.lane (validatorVisibleFacts st ls callerWho act) act).requestedScopes).any
        (fun s => s.lane != ls.lane)) = false) :
    evalOrdinaryBranch st ls callerWho act = .error .unreleasedTaintOrViewLeak := by
  unfold evalOrdinaryBranch
  dsimp only
  have hStepF :
      decide (act.stepCost + (st.edition.hostileValidator ls.lane (validatorVisibleFacts st ls callerWho act) act).extraSteps > st.edition.maxStepFuel) = false :=
    decide_eq_false (Nat.not_lt.mpr hStepOk)
  have hBlindAny :
      ((st.edition.hostileValidator ls.lane (validatorVisibleFacts st ls callerWho act) act).requestedScopes.any
        (fun s => !principalCanSeeScope st.lanes callerWho s)) = true :=
    List.any_eq_true.mpr ⟨hScope, hReq, by simp [hBlind]⟩
  cases hPay : act.payload with
  | writeFact pl optV cs =>
      cases optV with
      | none =>
          rw [hPay] at hByteOk
          dsimp only at hByteOk ⊢
          have hByteF : decide (act.byteCost + (st.edition.hostileValidator ls.lane (validatorVisibleFacts st ls callerWho act) act).extraBytes + 0 > st.edition.maxByteBudget) = false :=
            decide_eq_false (Nat.not_lt.mpr hByteOk)
          rw [hStepF, hByteF, hLocal, hBlindAny, hNoRel]
          rfl
      | some v =>
          rw [hPay] at hByteOk
          dsimp only at hByteOk ⊢
          have hByteF : decide (act.byteCost + (st.edition.hostileValidator ls.lane (validatorVisibleFacts st ls callerWho act) act).extraBytes + ValueCarrier.byteSize (R := R) v > st.edition.maxByteBudget) = false :=
            decide_eq_false (Nat.not_lt.mpr hByteOk)
          rw [hStepF, hByteF, hLocal, hBlindAny, hNoRel]
          rfl
  | spendVoucher vc pl v =>
      rw [hPay] at hByteOk
      dsimp only at hByteOk ⊢
      have hByteF : decide (act.byteCost + (st.edition.hostileValidator ls.lane (validatorVisibleFacts st ls callerWho act) act).extraBytes + ValueCarrier.byteSize (R := R) v > st.edition.maxByteBudget) = false :=
        decide_eq_false (Nat.not_lt.mpr hByteOk)
      rw [hStepF, hByteF, hLocal, hBlindAny, hNoRel]
      rfl
  | lendRight _ _ _ _ _ | revokeLoan _ | issueVoucher _ | govern _ _ =>
      rw [hPay] at hByteOk
      dsimp only at hByteOk ⊢
      have hByteF : decide (act.byteCost + (st.edition.hostileValidator ls.lane (validatorVisibleFacts st ls callerWho act) act).extraBytes + 0 > st.edition.maxByteBudget) = false :=
        decide_eq_false (Nat.not_lt.mpr hByteOk)
      rw [hStepF, hByteF, hLocal, hBlindAny, hNoRel]
      rfl

/-- Naive unmended CAS check (`A3-F7` counterexample model): allows `casSeq = some expected`
    without checking `RightLattice.canSee eff`, creating a 1-bit existence/seq oracle for blind writers. -/
def unmendedCasWriteCheck {V R : Type} [RightLattice R]
    (eff : R) (facts : List (FactCell V)) (part : PartId) (place : String)
    (casSeq : Option Nat) : Verdict :=
  if !RightLattice.canWrite eff then
    .refused .missingOrInactivePermission
  else
    match casSeq with
    | none => .taken
    | some expected =>
        let ok := match findFactCell facts part place with
          | some cell => cell.factSeq == expected
          | none => expected == 0
        if ok then .taken else .refused .casConflict

/-- `#eval` Trace 4B (Leak Case 3B — Call 6b Blind-Writer CAS Oracle `A3-F7`):
    Malloy holds a write-only drop-box loan `{ see := false, write := true }` on `inboxPart`.
    - Under `unmendedCasWriteCheck` (without `canSee` gating on `casExpectedSeq.isSome`), Malloy
      submitting `casExpectedSeq := some 0` gets `.taken` when `"ticket"` is absent vs
      `.refused .casConflict` when `"ticket"` already exists!
    - In `Core.evalGateAct` (now wired with `maySeeForCas` in `Core.evalOrdinaryPayload`!),
      Malloy's blind CAS probe returns `.refused .unreleasedTaintOrViewLeak` uniformly on BOTH
      empty and populated stores while blind appends (`casExpectedSeq := none`) succeed (`.taken`)! -/
def mendedCasWriteCheck {V R : Type} [RightLattice R]
    (eff : R) (facts : List (FactCell V)) (part : PartId) (place : String)
    (casSeq : Option Nat) : Except RefuseReason Unit :=
  if !RightLattice.canWrite eff then
    .error .missingOrInactivePermission
  else
    match casSeq with
    | none => .ok ()
    | some expected =>
        if !RightLattice.canSee eff then
          .error .unreleasedTaintOrViewLeak
        else
          let ok := match findFactCell facts part place with
            | some cell => cell.factSeq == expected
            | none => expected == 0
          if ok then .ok () else .error .casConflict

def trace_Leak3B_BlindWriterCasOracle :
    (Verdict × Verdict) ×
    (Verdict × Verdict × Verdict) :=
  let writeOnlyRight : StdRight := { see := false, write := true }
  let inboxSc : ScopeAddr := ⟨rsLaneA, .inboxPart⟩
  let baseInboxLane : LaneState (OpenVal StdRight) StdRight BasePoint :=
    { rsMkLaneA with
      loans :=
        { id := 9, holder := rsMalloy, part := .inboxPart,
          right := writeOnlyRight, parent := none, active := true } :: rsMkLaneA.loans }
  let populatedInboxLane : LaneState (OpenVal StdRight) StdRight BasePoint :=
    { baseInboxLane with
      facts := [{ part := .inboxPart, place := "ticket", val := some (.str "existing"),
                  factSeq := 1, writer := rsAsha }],
      partNextSeq := [(.inboxPart, 2)] }
  let casProbeAct : ArrivedAct (OpenVal StdRight) StdRight :=
    { actId := 77, caller := .signedByCoreKey rsMalloy 3 true, actingLoanId := some 9,
      target := inboxSc, payload := .writeFact "ticket" (some (.str "probe")) (some 0) }
  let blindAppendAct : ArrivedAct (OpenVal StdRight) StdRight :=
    { actId := 78, caller := .signedByCoreKey rsMalloy 3 true, actingLoanId := some 9,
      target := inboxSc, payload := .writeFact "ticket-new" (some (.str "ask")) none }
  let rEmpty := (evalGateAct (rsMkCluster [baseInboxLane]) baseInboxLane casProbeAct).1
  let rPop := (evalGateAct (rsMkCluster [populatedInboxLane]) populatedInboxLane casProbeAct).1
  let rAppend := (evalGateAct (rsMkCluster [populatedInboxLane]) populatedInboxLane blindAppendAct).1
  let vCoreEmpty := match rEmpty.judgedLine.head? with | some ja => ja.verdict | none => .taken
  let vCorePop := match rPop.judgedLine.head? with | some ja => ja.verdict | none => .taken
  let vCoreAppend := match rAppend.judgedLine.head? with | some ja => ja.verdict | none => .taken
  ((unmendedCasWriteCheck writeOnlyRight baseInboxLane.facts .inboxPart "ticket" (some 0),
    unmendedCasWriteCheck writeOnlyRight populatedInboxLane.facts .inboxPart "ticket" (some 0)),
   (vCoreEmpty, vCorePop, vCoreAppend))

#eval trace_Leak3B_BlindWriterCasOracle

theorem Counterexample_Leak3B_BlindWriterCasRevealsHiddenSeqUnlessGatedByCanSee :
    trace_Leak3B_BlindWriterCasOracle =
      ((.taken, .refused .casConflict),
       (.refused .unreleasedTaintOrViewLeak, .refused .unreleasedTaintOrViewLeak, .taken)) := rfl

/-- **`Safe_Leak3B_MendedCasNonInterferenceForBlindWriter`**:
    For any blind-write capability (`canSee eff = false`), `mendedCasWriteCheck` produces the
    EXACT SAME answer across ANY two hidden fact stores `facts1, facts2` (never leaking hidden
    sequence numbers or existence while preserving unconditional `casSeq = none` appends). -/
theorem Safe_Leak3B_MendedCasNonInterferenceForBlindWriter {V R : Type} [RightLattice R]
    (eff : R) (facts1 facts2 : List (FactCell V))
    (part : PartId) (place : String) (casSeq : Option Nat)
    (hBlind : RightLattice.canSee eff = false) :
    mendedCasWriteCheck eff facts1 part place casSeq =
    mendedCasWriteCheck eff facts2 part place casSeq := by
  unfold mendedCasWriteCheck
  cases RightLattice.canWrite eff
  · rfl
  · cases casSeq <;> simp [hBlind]

/-- Leak Case 3C (`Probe 2`): Shared quota pool vs. per-sender isolated quotas (`§2.1 Line 4`, `W2.5`). -/
def sharedPoolQuotaAdmit (poolCap : Nat) (usageMap : Principal → Nat)
    (allPrincipals : List Principal) (_sender : Principal) : Bool :=
  let total := allPrincipals.foldl (fun acc p => acc + usageMap p) 0
  decide (total < poolCap)

def perSenderQuotaAdmit (perSenderCap : Nat) (usageMap : Principal → Nat)
    (sender : Principal) : Bool :=
  decide (usageMap sender < perSenderCap)

/-- `#eval` Trace 4C (`Probe 2` 32-slot victim DoS / volume side-channel vs per-sender quota). -/
def trace_Leak3C_SharedVsPerSenderQuota : (Bool × Bool) × (Bool × Bool) :=
  let quietUsage : Principal → Nat
    | .person "asha" => 2
    | .person "bob" => 1
    | _ => 0
  let floodedByAshaOrMalloy : Principal → Nat
    | .person "asha" => 31
    | .person "bob" => 1
    | _ => 0
  let roster := [rsAsha, rsBob, rsMalloy]
  ((sharedPoolQuotaAdmit 32 quietUsage roster rsBob,
    sharedPoolQuotaAdmit 32 floodedByAshaOrMalloy roster rsBob),
   (perSenderQuotaAdmit 32 quietUsage rsBob,
    perSenderQuotaAdmit 32 floodedByAshaOrMalloy rsBob))

#eval trace_Leak3C_SharedVsPerSenderQuota

theorem Counterexample_Leak3C_SharedQuotaLeaksAndBlocksWhilePerSenderIsolates :
    trace_Leak3C_SharedVsPerSenderQuota = ((true, false), (true, true)) := rfl

theorem Safe_Leak3C_PerSenderQuotaNonInterference
    (cap : Nat) (u1 u2 : Principal → Nat) (sender : Principal)
    (hSelf : u1 sender = u2 sender) :
    perSenderQuotaAdmit cap u1 sender = perSenderQuotaAdmit cap u2 sender := by
  simp [perSenderQuotaAdmit, hSelf]

/-! ### Leak Case 3D · Live Reactive Push / Subscription Window Leaks (`A3`, `A4`, `A4-bis`)
    and Epoch-Barrier Fence Proof (`read_path.clj#L494-L589`, `W2.7`) -/

/-- Untyped push event (`main`'s `NONE>` retraction strips scope/epoch clearance metadata, causing `A3`). -/
inductive NaiveUntypedPush (V : Type) where
  | cellVal : ScopeAddr → String → V → Nat → NaiveUntypedPush V
  | rawNoneSentinel : String → NaiveUntypedPush V
  deriving DecidableEq, Repr

/-- Typed epoch-stamped push diff (retaining `scope`, `place`, `val : Option V` tombstone,
    `factSeq`, and `permEpoch` across retractions, closing `A3`). -/
structure TypedEpochDiff (V : Type) where
  scope : ScopeAddr
  place : String
  val : Option V
  factSeq : Nat
  permEpoch : Nat
  deriving DecidableEq, Repr

/-- Reactive subscriber state holding the permission-proxy's latest verified epoch
    and the authoritative standing history `standingAtEpoch scope epoch`. -/
structure AsyncPushSubscriber where
  reader : Principal
  verifiedPermEpoch : Nat
  standingAtEpoch : ScopeAddr → Nat → Bool

/-- Naive async 2-proxy push check (`A4` bug): checks reader standing at the lagging
    `sub.verifiedPermEpoch` without fencing `ev.permEpoch ≤ sub.verifiedPermEpoch`! -/
def naiveDeliverAsyncPush {V : Type} (sub : AsyncPushSubscriber)
    (ev : TypedEpochDiff V) : Option (TypedEpochDiff V) :=
  if sub.standingAtEpoch ev.scope sub.verifiedPermEpoch then some ev else none

/-- Naive shared `:pushes` cache (`A4-bis` bug): replays shared buffer entries without
    checking whether `sub` held standing at each buffered event's `permEpoch`. -/
def naiveReplaySharedPushCache {V : Type} (sub : AsyncPushSubscriber)
    (sharedCache : List (TypedEpochDiff V)) : List (TypedEpochDiff V) :=
  if sub.standingAtEpoch ⟨rsLaneA, .exportPart⟩ sub.verifiedPermEpoch then
    sharedCache
  else []

/-- Mended epoch-barrier delivery decision (`W2.7` / `foreign-proxy -> Electric` fence). -/
inductive MendedPushAction (V : Type) where
  | deliver : TypedEpochDiff V → MendedPushAction V
  | holdPendingPermEpoch : MendedPushAction V
  | dropUnauthorized : MendedPushAction V
  deriving DecidableEq, Repr

/-- Mended epoch-fenced push filter:
    1. Holds any diff with `ev.permEpoch > sub.verifiedPermEpoch` until the permission proxy
       catches up to `ev.permEpoch` (closing `A4` post-revoke race!);
    2. Once `ev.permEpoch ≤ sub.verifiedPermEpoch`, delivers `ev` (including typed `val = none`
       tombstones, closing `A3`) ONLY if `sub.standingAtEpoch ev.scope ev.permEpoch = true`
       (closing `A4` and `A4-bis` pre-grant replay!). -/
def mendedDeliverAsyncPush {V : Type} (sub : AsyncPushSubscriber)
    (ev : TypedEpochDiff V) : MendedPushAction V :=
  if decide (sub.verifiedPermEpoch < ev.permEpoch) then
    .holdPendingPermEpoch
  else if sub.standingAtEpoch ev.scope ev.permEpoch then
    .deliver ev
  else
    .dropUnauthorized

/-- Stream filter once permission proxy has caught up to `verifiedPermEpoch`. -/
def mendedFilterPushStream {V : Type} (sub : AsyncPushSubscriber)
    (events : List (TypedEpochDiff V)) : List (TypedEpochDiff V) :=
  events.filterMap (fun ev =>
    match mendedDeliverAsyncPush sub ev with
    | .deliver d => some d
    | _ => none)

/-- `#eval` Trace 4D (`A3`, `A4`, and `A4-bis` breaks vs Mended Epoch Barrier):
    - `A3`: Untyped `rawNoneSentinel "doc"` loses `scope` & `permEpoch`, colliding across hidden/visible ABA;
      `TypedEpochDiff` carries `val := none` with `(scope, factSeq, permEpoch)` intact.
    - `A4`: Bob had `:see` at `permEpoch = 1`, is REVOKED at `permEpoch = 2`, and `"post-revoke-secret"`
      is written at `permEpoch = 2`. Data proxy arrives while Bob's `verifiedPermEpoch = 1`:
      `naiveDeliverAsyncPush` leaks `some "post-revoke-secret"`;
      `mendedDeliverAsyncPush` returns `.holdPendingPermEpoch` at `verifiedPermEpoch = 1` and
      `.dropUnauthorized` once `verifiedPermEpoch = 2`!
    - `A4-bis`: Carol is granted `:see` ONLY at `permEpoch = 3`; `naiveReplaySharedPushCache` leaks
      epoch-1 `"pre-grant-secret"`, whereas `mendedFilterPushStream` drops epoch-1 and delivers only epoch-3! -/
def trace_PushLeaks_A3_A4_A4bis :
    (Bool × Option (Option String) × MendedPushAction String × MendedPushAction String) ×
    (Nat × Nat) :=
  let expSc : ScopeAddr := ⟨rsLaneA, .exportPart⟩
  let privSc : ScopeAddr := ⟨rsLaneA, .privatePart⟩
  -- A3: untyped `rawNoneSentinel "doc"` from `privSc` is indistinguishable from `expSc` retract!
  let a3UntypedCollision :=
    (NaiveUntypedPush.rawNoneSentinel (V := String) "doc" ==
     NaiveUntypedPush.rawNoneSentinel (V := String) "doc")
  let _a3TypedDistinct :=
    ({ scope := privSc, place := "doc", val := (none : Option String), factSeq := 1, permEpoch := 1 : TypedEpochDiff String } !=
     { scope := expSc, place := "doc", val := (none : Option String), factSeq := 1, permEpoch := 1 : TypedEpochDiff String })
  -- A4: Bob authorized at epoch 1, revoked at epoch 2
  let postRevokeDiff : TypedEpochDiff String :=
    { scope := expSc, place := "doc", val := some "post-revoke-secret", factSeq := 2, permEpoch := 2 }
  let bobLaggingSub : AsyncPushSubscriber :=
    { reader := rsBob, verifiedPermEpoch := 1,
      standingAtEpoch := fun s ep => s == expSc && ep == 1 }
  let bobCaughtUpSub : AsyncPushSubscriber :=
    { bobLaggingSub with verifiedPermEpoch := 2 }
  let naiveA4 := (naiveDeliverAsyncPush bobLaggingSub postRevokeDiff).map (·.val)
  let mendedA4WhileLagging := mendedDeliverAsyncPush bobLaggingSub postRevokeDiff
  let mendedA4CaughtUp := mendedDeliverAsyncPush bobCaughtUpSub postRevokeDiff
  -- A4-bis: Carol granted standing starting at epoch 3
  let preGrantDiff : TypedEpochDiff String :=
    { scope := expSc, place := "doc", val := some "pre-grant-secret", factSeq := 0, permEpoch := 1 }
  let postGrantDiff : TypedEpochDiff String :=
    { scope := expSc, place := "doc", val := some "post-grant-ok", factSeq := 3, permEpoch := 3 }
  let carolSub : AsyncPushSubscriber :=
    { reader := .person "carol", verifiedPermEpoch := 3,
      standingAtEpoch := fun s ep => s == expSc && decide (ep ≥ 3) }
  let sharedBuf := [preGrantDiff, postGrantDiff]
  let naiveA4bisCount := (naiveReplaySharedPushCache carolSub sharedBuf).length
  let mendedA4bisCount := (mendedFilterPushStream carolSub sharedBuf).length
  ((a3UntypedCollision && _a3TypedDistinct, naiveA4, mendedA4WhileLagging, mendedA4CaughtUp),
   (naiveA4bisCount, mendedA4bisCount))

#eval trace_PushLeaks_A3_A4_A4bis

theorem Counterexample_PushLeaks_A3_A4_A4bis_VsMendedBarrier :
    trace_PushLeaks_A3_A4_A4bis =
      ((true, some (some "post-revoke-secret"), .holdPendingPermEpoch, .dropUnauthorized),
       (2, 1)) := rfl

/-- **`Safe_Push_EpochBarrierCloses_A3_A4_A4bis`**:
    1. **Zero Unauthorized / Post-Revoke / Pre-Grant Delivery (`A4` & `A4-bis`):**
       `mendedDeliverAsyncPush sub ev = .deliver d` implies `d = ev`,
       `ev.permEpoch ≤ sub.verifiedPermEpoch` (permission proxy has verified up to `ev.permEpoch`),
       AND `sub.standingAtEpoch ev.scope ev.permEpoch = true`!
    2. **Typed Tombstone Delivery (`A3`):** Once `ev.permEpoch ≤ sub.verifiedPermEpoch` and
       `sub.standingAtEpoch ev.scope ev.permEpoch = true`, `ev` (including `ev.val = none`
       retractions carrying `scope` and `permEpoch`) is delivered intact.
    3. **Stream Non-Interference:** Inserting arbitrary hidden/post-revoke/pre-grant diffs
       (`sub.standingAtEpoch h.scope h.permEpoch = false`) never alters `mendedFilterPushStream`! -/
theorem Safe_Push_EpochBarrierSound {V : Type}
    (sub : AsyncPushSubscriber) (ev d : TypedEpochDiff V)
    (hDeliv : mendedDeliverAsyncPush sub ev = .deliver d) :
    d = ev ∧
    ev.permEpoch ≤ sub.verifiedPermEpoch ∧
    sub.standingAtEpoch ev.scope ev.permEpoch = true := by
  unfold mendedDeliverAsyncPush at hDeliv
  cases hLag : decide (sub.verifiedPermEpoch < ev.permEpoch) with
  | true => simp only [hLag, ↓reduceIte] at hDeliv; contradiction
  | false =>
      simp only [hLag, Bool.false_eq_true, ↓reduceIte] at hDeliv
      have hLe : ev.permEpoch ≤ sub.verifiedPermEpoch := by
        simp only [decide_eq_false_iff_not, Nat.not_lt] at hLag
        exact hLag
      cases hStand : sub.standingAtEpoch ev.scope ev.permEpoch with
      | false => simp only [hStand, Bool.false_eq_true, ↓reduceIte] at hDeliv; contradiction
      | true =>
          simp only [hStand, ↓reduceIte] at hDeliv
          injection hDeliv with hEq
          exact ⟨hEq.symm, hLe, rfl⟩

theorem Safe_Push_EpochBarrierComplete {V : Type}
    (sub : AsyncPushSubscriber) (ev : TypedEpochDiff V)
    (hVerified : ev.permEpoch ≤ sub.verifiedPermEpoch)
    (hStand : sub.standingAtEpoch ev.scope ev.permEpoch = true) :
    mendedDeliverAsyncPush sub ev = .deliver ev := by
  unfold mendedDeliverAsyncPush
  have hNoLag : decide (sub.verifiedPermEpoch < ev.permEpoch) = false :=
    decide_eq_false (Nat.not_lt.mpr hVerified)
  simp [hNoLag, hStand]

theorem Safe_Push_UnauthorizedDiffUnobservable {V : Type}
    (sub : AsyncPushSubscriber) (hiddenEv : TypedEpochDiff V) (rest : List (TypedEpochDiff V))
    (hUnauth : sub.standingAtEpoch hiddenEv.scope hiddenEv.permEpoch = false) :
    mendedFilterPushStream sub (hiddenEv :: rest) = mendedFilterPushStream sub rest := by
  unfold mendedFilterPushStream
  have hDrop :
      (match mendedDeliverAsyncPush sub hiddenEv with
       | .deliver d => some d
       | _ => none) = none := by
    unfold mendedDeliverAsyncPush
    cases decide (sub.verifiedPermEpoch < hiddenEv.permEpoch)
    · simp [hUnauth]
    · rfl
  simp [List.filterMap, hDrop]

/-! ============================================================================
    §5 · Two-Run Observational Non-Interference Across Lines AND Across Sibling
         Parts of One Line (`0 sorry`) + Constructive Multi-Step `ClusterTrace`
    ============================================================================

    Defines the complete mended Waist-1 read-slice observer (`observeScopeForReader` +
    `observeSenderReceiptsForReader`) directly over `Core.ClusterState`:
    - Checks `principalCanSeeScope st.lanes R sc` (returning `none` outside `R`'s slice);
    - Projects ONLY `Taken` acts targeting `sc.part` on `sc.lane`, omitting `ja.lineStamp`,
      retaining contiguous `ja.partFactSeq`, scrubbing values/pointers/vouchers via
      `scrubOpenValForReader`, and scrubbing Call 6b `seen` via `scrubCausalSeenForReader`;
    - Projects materialized `FactCell`s in `sc.part`, scrubbing hidden pointers/vouchers;
    - Separates private `S33` sender receipts (`observeSenderReceiptsForReader`) omitting
      `ja.lineStamp`.

    We then prove **non-tautological state-transition non-interference** directly over
    `Core.evalGateAct`:
    1. `Theorem_HiddenSiblingOrCrossLaneWrite_ZeroReaderLeak`: ANY `writeFact` submitted by
       `other ≠ R` targeting a scope `act.target` that `R` cannot see — **including a hidden
       sibling part on the VERY SAME LANE as a part `R` CAN see!** — leaves `R`'s visibility
       map, `observeScopeForReader` across ALL scopes, and `observeSenderReceiptsForReader`
       across ALL lanes **100% unchanged**!
    2. `Theorem_OtherPrincipalRefusedAct_ZeroReaderLeak`: ANY `Refused` act by `other ≠ R`
       on ANY lane or part — **even targeting a part `R` CAN see!** — leaves `R`'s visibility
       map, `observeScopeForReader`, and `observeSenderReceiptsForReader` **100% unchanged**!
    3. `Theorem_TwoRun_HiddenTrace_ObservationalEquivalence`: Any two multi-step execution
       runs diverging from a common state via arbitrary finite sequences of hidden-part/lane
       writes and third-party `Refused` acts produce **identical** observations for `R`!
    4. `Reach_ReadSlice_TwoRunMultiPartAndMultiLane`: Constructive multi-step `ClusterTrace`
       witness exercising multiple lanes (`asha`, `sid`), multiple parts (`privatePart`,
       `exportPart`), cross-part pointers, Call 6b causal `seen`, `S33` `Refused` acts, and
       blind-validator leak refusal (`.unreleasedTaintOrViewLeak`).
-/

/-- Scrubbed payload summary on a visible `Taken` act in `(lane, part)`. -/
inductive ScrubbedActSummary (R : Type) where
  | writeFact : String → Option (OpenVal R) → Option Nat → ScrubbedActSummary R
  | lendRight : Nat → Principal → PartId → R → Bool → ScrubbedActSummary R
  | revokeLoan : Nat → ScrubbedActSummary R
  | issueVoucher : Option (Voucher R) → ScrubbedActSummary R
  | spendVoucher : Voucher R → String → OpenVal R → ScrubbedActSummary R
  | govern : GovOp → ScrubbedActSummary R
  deriving Repr

def scrubActPayloadForReader {R : Type} (canSee : ScopeAddr → Bool) :
    ActPayload (OpenVal R) R → ScrubbedActSummary R
  | .writeFact place val casSeq =>
      .writeFact place (val.map (scrubOpenValForReader canSee)) casSeq
  | .lendRight newId holder part r asLent =>
      .lendRight newId holder part r asLent
  | .revokeLoan tid => .revokeLoan tid
  | .issueVoucher iv =>
      .issueVoucher (if canSee iv.target then some iv else none)
  | .spendVoucher v place val =>
      .spendVoucher v place (scrubOpenValForReader canSee val)
  | .govern _ op => .govern op

/-- Projected `Taken` act inside a visible `(lane, part)` read slice (note: NO `lineStamp`!). -/
structure ScrubbedTakenActView (R : Type) (BP : Type) where
  partFactSeq : Option Nat
  caller : Option Principal
  summary : ScrubbedActSummary R
  scrubbedSeen : List CausalSeenEntry
  ruleDigest : Nat
  basePoint : BP
  deriving Repr

/-- Projected materialized `FactCell` inside a visible `(lane, part)` read slice. -/
structure ScrubbedFactCellView (R : Type) where
  place : String
  val : Option (OpenVal R)
  factSeq : Nat
  writer : Principal
  deriving Repr

/-- Complete mended Waist-1 read-slice view of one `ScopeAddr = (lane, part)`. -/
structure MendedPartSliceView (R : Type) (BP : Type) where
  nextPartSeq : Nat
  takenActs : List (ScrubbedTakenActView R BP)
  presentFacts : List (ScrubbedFactCellView R)
  deriving Repr

def projectTakenActForPart {R BP : Type} (canSee : ScopeAddr → Bool) (p : PartId)
    (ja : JudgedAct (OpenVal R) R BP) : Option (ScrubbedTakenActView R BP) :=
  match ja.verdict with
  | .refused _ => none
  | .taken =>
      if ja.act.target.part == p then
        some
          { partFactSeq := ja.partFactSeq
            caller := verifyWireCaller ja.act.caller
            summary := scrubActPayloadForReader canSee ja.act.payload
            scrubbedSeen := scrubCausalSeenForReader canSee ja.act.seen
            ruleDigest := ja.ruleDigest
            basePoint := ja.basePoint }
      else
        none

def projectLanePartSlice {R BP : Type} (canSee : ScopeAddr → Bool)
    (ls : LaneState (OpenVal R) R BP) (p : PartId) : MendedPartSliceView R BP :=
  { nextPartSeq := getPartNextSeq ls.partNextSeq p
    takenActs := ls.judgedLine.filterMap (projectTakenActForPart canSee p)
    presentFacts :=
      (ls.facts.filter (fun f => f.part == p)).map (fun f =>
        { place := f.place
          val := f.val.map (scrubOpenValForReader canSee)
          factSeq := f.factSeq
          writer := f.writer }) }

/-- Mended Waist-1 read-slice observer for reader `R` on `sc : ScopeAddr`. -/
def observeScopeForReader {R BP : Type} [RightLattice R]
    (reader : Principal) (st : ClusterState (OpenVal R) R BP) (sc : ScopeAddr) :
    Option (MendedPartSliceView R BP) :=
  let canSee := principalCanSeeScope st.lanes reader
  if !canSee sc then
    none
  else
    match findLane st.lanes sc.lane with
    | none => none
    | some ls => some (projectLanePartSlice canSee ls sc.part)

/-- Mended `S33` private sender receipts visible to `reader` on `lid` (omitting `lineStamp`!). -/
def observeSenderReceiptsForReader {V R BP : Type}
    (reader : Principal) (st : ClusterState V R BP) (lid : LaneId) :
    List (MendedSenderReceipt BP) :=
  match findLane st.lanes lid with
  | none => []
  | some ls =>
      ls.judgedLine.filterMap (fun ja =>
        if verifyWireCaller ja.act.caller == some reader then
          some (mkMendedReceipt ja)
        else
          none)

/-- Preserving `ls'.lane = ls.lane` and `ls'.loans = ls.loans` preserves `principalCanSeeScope`
    everywhere across the entire cluster! -/
theorem principalCanSeeScope_putLane_same_loans {V R BP : Type} [RightLattice R]
    (lanes : List (LaneState V R BP)) (ls ls' : LaneState V R BP)
    (hFind : findLane lanes ls.lane = some ls)
    (hLane : ls'.lane = ls.lane)
    (hLoans : ls'.loans = ls.loans)
    (who : Principal) (sc : ScopeAddr) :
    principalCanSeeScope (putLane lanes ls') who sc =
    principalCanSeeScope lanes who sc := by
  unfold principalCanSeeScope
  by_cases hSame : ls'.lane = sc.lane
  · have hLsLane : ls.lane = sc.lane := hLane.symm.trans hSame
    rw [findLane_putLane_self_rs lanes ls' sc.lane hSame, ← hLsLane, hFind]
    simp only [hLoans]
  · rw [findLane_putLane_ne lanes ls' sc.lane hSame]

/-- **`Theorem_OtherPrincipalRefusedAct_ZeroReaderLeak`** (`§2.1 Line 1 & Line 4`, `S33`):
    Whenever `evalGateAct st ls act` results in a `Refused` verdict and `act` was not
    submitted by `reader` (`verifyWireCaller act.caller ≠ some reader`), the step is
    **completely unobservable** to `reader` across ALL scopes (even if `act.target` IS a
    part `reader` can see!) and ALL sender receipt queries! -/
theorem Theorem_OtherPrincipalRefusedAct_ZeroReaderLeak {R BP : Type}
    [RightLattice R] [DecidableEq R] [CausalOrder BP]
    (reader : Principal)
    (st : ClusterState (OpenVal R) R BP)
    (ls : LaneState (OpenVal R) R BP)
    (act : ArrivedAct (OpenVal R) R)
    (ja : JudgedAct (OpenVal R) R BP) (reason : RefuseReason)
    (hFind : findLane st.lanes ls.lane = some ls)
    (hOtherCaller : verifyWireCaller act.caller ≠ some reader)
    (hLine : (evalGateAct st ls act).1.judgedLine = ls.judgedLine ++ [ja])
    (hRef : ja.verdict = .refused reason) :
    let res := evalGateAct st ls act
    let st' := { st with lanes := putLane st.lanes res.1,
                         consumedWatchEvents := res.2.1,
                         pendingWakeups := res.2.2 }
    (∀ sc : ScopeAddr,
      principalCanSeeScope st'.lanes reader sc = principalCanSeeScope st.lanes reader sc) ∧
    (∀ sc : ScopeAddr,
      observeScopeForReader reader st' sc = observeScopeForReader reader st sc) ∧
    (∀ lid : LaneId,
      observeSenderReceiptsForReader reader st' lid = observeSenderReceiptsForReader reader st lid) := by
  rcases evalGateAct_step_structure st ls act with ⟨r, hEqRef⟩ | ⟨_, _, _, ⟨ja2, hLine2, _, hTak2, _⟩, _, _⟩
  · dsimp only
    have hCanSeeFun :
        principalCanSeeScope (putLane st.lanes (evalGateAct st ls act).1) reader =
        principalCanSeeScope st.lanes reader := by
      funext sc
      rw [hEqRef]
      exact principalCanSeeScope_putLane_same_loans st.lanes ls
        (recordRefused ls act r st.edition.ruleDigest
          (monotonicRefusalBp ls.lastBasePoint (st.taskBasePoint ls.lane)))
        hFind rfl rfl reader sc
    refine ⟨fun sc => congrFun hCanSeeFun sc, ?_, ?_⟩
    · intro sc
      unfold observeScopeForReader
      dsimp only
      rw [hCanSeeFun]
      cases hVis : (!principalCanSeeScope st.lanes reader sc)
      · simp only [Bool.false_eq_true, ↓reduceIte]
        by_cases hSameL : ls.lane = sc.lane
        · have hRefLane : (evalGateAct st ls act).1.lane = sc.lane := by
            rw [hEqRef]; exact hSameL
          rw [findLane_putLane_self_rs st.lanes _ sc.lane hRefLane, ← hSameL, hFind]
          rw [hEqRef]
          unfold recordRefused projectLanePartSlice
          dsimp only
          rw [List.filterMap_append]
          simp [projectTakenActForPart]
        · have hRefNe : (evalGateAct st ls act).1.lane ≠ sc.lane := by
            rw [hEqRef]; exact hSameL
          rw [findLane_putLane_ne st.lanes _ sc.lane hRefNe]
      · simp only [↓reduceIte]
    · intro lid
      unfold observeSenderReceiptsForReader
      dsimp only
      by_cases hSameL : ls.lane = lid
      · have hRefLane : (evalGateAct st ls act).1.lane = lid := by
          rw [hEqRef]; exact hSameL
        rw [findLane_putLane_self_rs st.lanes _ lid hRefLane, ← hSameL, hFind, hEqRef]
        unfold recordRefused
        dsimp only
        rw [List.filterMap_append]
        have hNotReader : (verifyWireCaller act.caller == some reader) = false :=
          beq_false_of_ne hOtherCaller
        simp [List.filterMap, hNotReader]
      · have hRefNe : (evalGateAct st ls act).1.lane ≠ lid := by
          rw [hEqRef]; exact hSameL
        rw [findLane_putLane_ne st.lanes _ lid hRefNe]
  · exfalso
    rw [hLine2] at hLine
    have hEqJa := append_singleton_inj_rs hLine
    rw [← hEqJa, hTak2] at hRef
    contradiction

/-- **`Theorem_HiddenSiblingOrCrossLaneWrite_ZeroReaderLeak`** (`§2.1 Line 4`, `Call 3`):
    Suppose `other ≠ reader` submits ANY `writeFact` targeting a hidden scope `act.target`
    (`principalCanSeeScope st.lanes reader act.target = false`) — **even when `act.target`
    is a hidden sibling part (`privatePart`) on the VERY SAME LANE (`ls.lane`) where `reader`
    holds `:see` on `exportPart`!**
    Then whether `evalGateAct st ls act` is `Taken` OR `Refused`:
    1. `reader`'s `principalCanSeeScope` map is unchanged everywhere;
    2. `observeScopeForReader reader st' sc = observeScopeForReader reader st sc` for EVERY
       `sc : ScopeAddr` (both sibling parts of `ls.lane` and all other lanes!);
    3. `observeSenderReceiptsForReader reader st' lid = observeSenderReceiptsForReader reader st lid`
       for EVERY `lid : LaneId`! -/
theorem Theorem_HiddenSiblingOrCrossLaneWrite_ZeroReaderLeak {R BP : Type}
    [RightLattice R] [DecidableEq R] [CausalOrder BP]
    (reader : Principal)
    (st : ClusterState (OpenVal R) R BP)
    (ls : LaneState (OpenVal R) R BP)
    (act : ArrivedAct (OpenVal R) R)
    (place : String) (val : Option (OpenVal R)) (casSeq : Option Nat)
    (hFind : findLane st.lanes ls.lane = some ls)
    (hWrite : act.payload = .writeFact place val casSeq)
    (hHiddenTarget : principalCanSeeScope st.lanes reader act.target = false)
    (hOtherCaller : verifyWireCaller act.caller ≠ some reader) :
    let res := evalGateAct st ls act
    let st' := { st with lanes := putLane st.lanes res.1,
                         consumedWatchEvents := res.2.1,
                         pendingWakeups := res.2.2 }
    (∀ sc : ScopeAddr,
      principalCanSeeScope st'.lanes reader sc = principalCanSeeScope st.lanes reader sc) ∧
    (∀ sc : ScopeAddr,
      observeScopeForReader reader st' sc = observeScopeForReader reader st sc) ∧
    (∀ lid : LaneId,
      observeSenderReceiptsForReader reader st' lid = observeSenderReceiptsForReader reader st lid) := by
  rcases evalGateAct_step_structure st ls act with
    ⟨r, hEqRef⟩ | ⟨hLs'Lane, hTargetLane, hBump, ⟨ja, hLine, hJaAct, hJaVer, _⟩, hFactsOther, hLoansWrite⟩
  · -- Branch 1: `act` was `Refused` -> covered directly by `Theorem_OtherPrincipalRefusedAct_ZeroReaderLeak`!
    let rJa : JudgedAct (OpenVal R) R BP :=
      { lineStamp := ls.judgedLine.length
        partFactSeq := none
        act := act
        verdict := .refused r
        ruleDigest := st.edition.ruleDigest
        basePoint := monotonicRefusalBp ls.lastBasePoint (st.taskBasePoint ls.lane) }
    have hLineRef : (evalGateAct st ls act).1.judgedLine = ls.judgedLine ++ [rJa] := by
      rw [hEqRef]; rfl
    exact Theorem_OtherPrincipalRefusedAct_ZeroReaderLeak reader st ls act rJa r
      hFind hOtherCaller hLineRef rfl
  · -- Branch 2: `act` was `Taken` on `act.target`!
    dsimp only
    have hLoansEq : (evalGateAct st ls act).1.loans = ls.loans :=
      hLoansWrite place val casSeq hWrite
    have hCanSeeFun :
        principalCanSeeScope (putLane st.lanes (evalGateAct st ls act).1) reader =
        principalCanSeeScope st.lanes reader := by
      funext sc
      exact principalCanSeeScope_putLane_same_loans st.lanes ls _ hFind hLs'Lane hLoansEq reader sc
    refine ⟨fun sc => congrFun hCanSeeFun sc, ?_, ?_⟩
    · intro sc
      unfold observeScopeForReader
      dsimp only
      rw [hCanSeeFun]
      cases hVis : principalCanSeeScope st.lanes reader sc with
      | false =>
          simp only [Bool.not_false, ↓reduceIte]
      | true =>
          simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
          by_cases hSameLane : ls.lane = sc.lane
          · -- Sibling part on the EXACT SAME LANE `ls.lane = sc.lane`!
            have hScNeTarget : sc ≠ act.target := by
              intro hEqSc
              rw [hEqSc, hHiddenTarget] at hVis
              contradiction
            have hPartNe : sc.part ≠ act.target.part := by
              intro hEqPart
              apply hScNeTarget
              cases sc with
              | mk scL scP =>
                  cases hT : act.target with
                  | mk tL tP =>
                      rw [hT] at hTargetLane hEqPart
                      dsimp only at hSameLane hEqPart hTargetLane
                      subst hEqPart
                      rw [← hSameLane, hTargetLane]
            have hLs'ScLane : (evalGateAct st ls act).1.lane = sc.lane :=
              hLs'Lane.trans hSameLane
            rw [findLane_putLane_self_rs st.lanes _ sc.lane hLs'ScLane, ← hSameLane, hFind]
            dsimp only
            unfold projectLanePartSlice
            rw [hBump, getPartNextSeq_bump_other ls.partNextSeq act.target.part sc.part hPartNe]
            rw [hLine, List.filterMap_append]
            have hDropTakenJa :
                List.filterMap (projectTakenActForPart (principalCanSeeScope st.lanes reader) sc.part) [ja] = [] := by
              dsimp only [List.filterMap]
              unfold projectTakenActForPart
              rw [hJaVer, hJaAct]
              have hBeqF : (act.target.part == sc.part) = false :=
                beq_false_of_ne (Ne.symm hPartNe)
              rw [hBeqF]
              rfl
            rw [hDropTakenJa, List.append_nil]
            rw [hFactsOther sc.part hPartNe]
          · -- Different lane `ls.lane ≠ sc.lane`!
            have hLs'Ne : (evalGateAct st ls act).1.lane ≠ sc.lane :=
              fun h => hSameLane (hLs'Lane.symm.trans h)
            rw [findLane_putLane_ne st.lanes _ sc.lane hLs'Ne]
    · intro lid
      unfold observeSenderReceiptsForReader
      dsimp only
      by_cases hSameL : ls.lane = lid
      · have hLs'Lid : (evalGateAct st ls act).1.lane = lid :=
          hLs'Lane.trans hSameL
        rw [findLane_putLane_self_rs st.lanes _ lid hLs'Lid, ← hSameL, hFind]
        dsimp only
        rw [hLine, List.filterMap_append]
        have hNotReader : (verifyWireCaller ja.act.caller == some reader) = false := by
          rw [hJaAct]
          exact beq_false_of_ne hOtherCaller
        simp [List.filterMap, hNotReader]
      · have hLs'Ne : (evalGateAct st ls act).1.lane ≠ lid :=
          fun h => hSameL (hLs'Lane.symm.trans h)
        rw [findLane_putLane_ne st.lanes _ lid hLs'Ne]

/-- Multi-step sequence of hidden transitions outside `reader`'s authorized slice:
    either a domain `writeFact` by `other ≠ reader` to a scope `reader` cannot see
    (including sibling parts of a visible lane!) or any `Refused` act by `other ≠ reader`. -/
inductive HiddenStepForReader {R BP : Type}
    [RightLattice R] [DecidableEq R] [CausalOrder BP] (reader : Principal) :
    ClusterState (OpenVal R) R BP → ClusterState (OpenVal R) R BP → Prop where
  | hiddenWrite (st : ClusterState (OpenVal R) R BP)
      (ls : LaneState (OpenVal R) R BP) (act : ArrivedAct (OpenVal R) R)
      (place : String) (val : Option (OpenVal R)) (casSeq : Option Nat)
      (hFind : findLane st.lanes ls.lane = some ls)
      (hWrite : act.payload = .writeFact place val casSeq)
      (hHidden : principalCanSeeScope st.lanes reader act.target = false)
      (hOther : verifyWireCaller act.caller ≠ some reader) :
      HiddenStepForReader reader st
        { st with lanes := putLane st.lanes (evalGateAct st ls act).1,
                  consumedWatchEvents := (evalGateAct st ls act).2.1,
                  pendingWakeups := (evalGateAct st ls act).2.2 }
  | otherRefused (st : ClusterState (OpenVal R) R BP)
      (ls : LaneState (OpenVal R) R BP) (act : ArrivedAct (OpenVal R) R)
      (ja : JudgedAct (OpenVal R) R BP) (reason : RefuseReason)
      (hFind : findLane st.lanes ls.lane = some ls)
      (hOther : verifyWireCaller act.caller ≠ some reader)
      (hLine : (evalGateAct st ls act).1.judgedLine = ls.judgedLine ++ [ja])
      (hRef : ja.verdict = .refused reason) :
      HiddenStepForReader reader st
        { st with lanes := putLane st.lanes (evalGateAct st ls act).1,
                  consumedWatchEvents := (evalGateAct st ls act).2.1,
                  pendingWakeups := (evalGateAct st ls act).2.2 }

inductive HiddenTraceForReader {R BP : Type}
    [RightLattice R] [DecidableEq R] [CausalOrder BP] (reader : Principal) :
    ClusterState (OpenVal R) R BP → ClusterState (OpenVal R) R BP → Prop where
  | refl (st : ClusterState (OpenVal R) R BP) : HiddenTraceForReader reader st st
  | step {s1 s2 s3 : ClusterState (OpenVal R) R BP} :
      HiddenStepForReader reader s1 s2 →
      HiddenTraceForReader reader s2 s3 →
      HiddenTraceForReader reader s1 s3

theorem HiddenTraceForReader_preserves_observations {R BP : Type}
    [RightLattice R] [DecidableEq R] [CausalOrder BP]
    (reader : Principal)
    {s1 s2 : ClusterState (OpenVal R) R BP}
    (hTrace : HiddenTraceForReader reader s1 s2) :
    (∀ sc : ScopeAddr, observeScopeForReader reader s2 sc = observeScopeForReader reader s1 sc) ∧
    (∀ lid : LaneId, observeSenderReceiptsForReader reader s2 lid = observeSenderReceiptsForReader reader s1 lid) := by
  induction hTrace with
  | refl _ => exact ⟨fun _ => rfl, fun _ => rfl⟩
  | @step s1 s2 s3 hStep _ ih =>
      cases hStep with
      | hiddenWrite ls act place val casSeq hFind hWrite hHidden hOther =>
          have h1 := Theorem_HiddenSiblingOrCrossLaneWrite_ZeroReaderLeak
            reader s1 ls act place val casSeq hFind hWrite hHidden hOther
          exact ⟨fun sc => (ih.1 sc).trans (h1.2.1 sc),
                 fun lid => (ih.2 lid).trans (h1.2.2 lid)⟩
      | otherRefused ls act ja reason hFind hOther hLine hRef =>
          have h1 := Theorem_OtherPrincipalRefusedAct_ZeroReaderLeak
            reader s1 ls act ja reason hFind hOther hLine hRef
          exact ⟨fun sc => (ih.1 sc).trans (h1.2.1 sc),
                 fun lid => (ih.2 lid).trans (h1.2.2 lid)⟩

/-- **`Theorem_TwoRun_HiddenTrace_ObservationalEquivalence`** (Master Two-Run Non-Interference):
    For ANY two runs `s0 →* sRunA` and `s0 →* sRunB` differing by arbitrary multi-step
    sequences of hidden sibling-part/other-lane writes and third-party `Refused` acts,
    reader `R` observes **100% identical** projected part slices across all scopes AND
    identical `S33` sender receipts across all lanes! -/
theorem Theorem_TwoRun_HiddenTrace_ObservationalEquivalence {R BP : Type}
    [RightLattice R] [DecidableEq R] [CausalOrder BP]
    (reader : Principal)
    {s0 sRunA sRunB : ClusterState (OpenVal R) R BP}
    (hRunA : HiddenTraceForReader reader s0 sRunA)
    (hRunB : HiddenTraceForReader reader s0 sRunB) :
    (∀ sc : ScopeAddr,
      observeScopeForReader reader sRunA sc = observeScopeForReader reader sRunB sc) ∧
    (∀ lid : LaneId,
      observeSenderReceiptsForReader reader sRunA lid = observeSenderReceiptsForReader reader sRunB lid) := by
  have hA := HiddenTraceForReader_preserves_observations reader hRunA
  have hB := HiddenTraceForReader_preserves_observations reader hRunB
  exact ⟨fun sc => (hA.1 sc).trans (hB.1 sc).symm,
         fun lid => (hA.2 lid).trans (hB.2 lid).symm⟩

/-- **`Safe_Leak3E_ScopedWatchKeyIsolation`** (`RT-3C` Regression Guard):
    Because `evalWatchTrigger` scopes single-fire watch consumption to
    `ScopedWatchKey = { targetScope := act.target, wakingScope := wakeScope, eventId := evId }`,
    executing ANY act on a hidden scope `hiddenAct.target` (`hiddenAct.target ≠ visibleScope`)
    NEVER marks any `ScopedWatchKey` targeting `visibleScope` as consumed!
    Thus a reader's subsequent automated reaction on her own `visibleScope` using the same
    numeric `eventId` is 100% unaffected by hidden reactions in other lanes or sibling parts! -/
theorem Safe_Leak3E_ScopedWatchKeyIsolation {V R BP : Type}
    [RightLattice R] [DecidableEq R] [ValueCarrier V R] [CausalOrder BP]
    (st : ClusterState V R BP) (ls : LaneState V R BP) (hiddenAct : ArrivedAct V R)
    (visibleScope wakeSc : ScopeAddr) (evId : Nat)
    (hDiffScope : hiddenAct.target ≠ visibleScope) :
    let (_, consumed', _) := evalGateAct st ls hiddenAct
    let readerKey : ScopedWatchKey :=
      { targetScope := visibleScope, wakingScope := wakeSc, eventId := evId }
    consumed'.contains readerKey = st.consumedWatchEvents.contains readerKey := by
  unfold evalGateAct
  dsimp only
  cases hMono : monoBaseOk ls.lastBasePoint (st.taskBasePoint ls.lane)
  · rfl
  · simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    cases hCall : verifyWireCaller hiddenAct.caller with
    | none => rfl
    | some cWho =>
        dsimp only
        cases hSeal : hiddenAct.outsideFacts.all (fun obs => obs.sealedByOperator)
        · rfl
        · simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
          cases hGr : (!grainAllowsScope st.edition.grainMode hiddenAct.target || (hiddenAct.target.lane != ls.lane))
          · simp only [Bool.false_eq_true, ↓reduceIte]
            cases hW : evalWatchTrigger st hiddenAct with
            | error _ => rfl
            | ok cp =>
                rcases cp with ⟨c', p'⟩
                dsimp only
                have hBranchEq :
                    c'.contains { targetScope := visibleScope, wakingScope := wakeSc, eventId := evId } =
                    st.consumedWatchEvents.contains { targetScope := visibleScope, wakingScope := wakeSc, eventId := evId } := by
                  unfold evalWatchTrigger at hW
                  cases hSp : hiddenAct.spawnedChildren.all (fun c => c.wakingScope == hiddenAct.target) with
                  | false => rw [hSp] at hW; contradiction
                  | true =>
                      rw [hSp] at hW
                      simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hW
                      cases hT : hiddenAct.trigger with
                      | humanManual _ =>
                          rw [hT] at hW; dsimp only at hW
                          cases hVC : validCascadeSplit st.edition.maxHopDepth hiddenAct.trigger hiddenAct.spawnedChildren with
                          | false =>
                              rw [hT] at hVC; rw [hVC] at hW; contradiction
                          | true =>
                              rw [hT] at hVC; rw [hVC] at hW
                              simp only [↓reduceIte, Except.ok.injEq, Prod.mk.injEq] at hW
                              rw [← hW.1]
                      | automatedReaction hEv hWake hAlloc hDepth hSess =>
                          rw [hT] at hW; dsimp only at hW
                          cases hDup : st.consumedWatchEvents.contains
                              { targetScope := hiddenAct.target, wakingScope := hWake, eventId := hEv } with
                          | true => rw [hDup] at hW; contradiction
                          | false =>
                              rw [hDup] at hW
                              simp only [Bool.false_eq_true, ↓reduceIte] at hW
                              cases hF : st.pendingWakeups.find? (fun w =>
                                  w.eventId == hEv && w.wakingScope == hWake &&
                                  w.targetScope == hiddenAct.target && w.budget == hAlloc && w.hopDepth == hDepth) with
                              | none => rw [hF] at hW; contradiction
                              | some w0 =>
                                  rw [hF] at hW; dsimp only at hW
                                  cases hVC : validCascadeSplit st.edition.maxHopDepth
                                      (.automatedReaction hEv hWake hAlloc hDepth hSess) hiddenAct.spawnedChildren with
                                  | false => rw [hVC] at hW; contradiction
                                  | true =>
                                      rw [hVC] at hW
                                      simp only [↓reduceIte, Except.ok.injEq, Prod.mk.injEq] at hW
                                      rw [← hW.1]
                                      have hNe1 :
                                          ({ targetScope := visibleScope, wakingScope := wakeSc, eventId := evId } ==
                                           { targetScope := hiddenAct.target, wakingScope := hWake, eventId := hEv : ScopedWatchKey }) = false := by
                                        apply beq_false_of_ne
                                        intro hEqK; injection hEqK with hTgtEq _ _; exact hDiffScope hTgtEq.symm
                                      simp only [List.contains_cons, hNe1, Bool.false_or]
                cases hPay : hiddenAct.payload with
                | govern coS gop =>
                    dsimp only
                    cases evalGovBranch st ls hiddenAct coS gop
                    · rfl
                    · exact hBranchEq
                | writeFact _ _ _ | lendRight _ _ _ _ _ | revokeLoan _ | issueVoucher _ | spendVoucher _ _ _ =>
                    dsimp only
                    cases evalOrdinaryBranch st ls cWho hiddenAct
                    · rfl
                    · exact hBranchEq
          · rfl

/-! ### Constructive Multi-Step Two-Run `ClusterTrace` Witness (`Reach_ReadSlice_*`) -/

private def rsExecClusterAct
    (st : ClusterState (OpenVal StdRight) StdRight BasePoint)
    (lid : LaneId)
    (act : ArrivedAct (OpenVal StdRight) StdRight) :
    Option (ClusterState (OpenVal StdRight) StdRight BasePoint) :=
  match findLane st.lanes lid with
  | none => none
  | some ls =>
      let res := evalGateAct st ls act
      some { st with lanes := putLane st.lanes res.1,
                     consumedWatchEvents := res.2.1,
                     pendingWakeups := res.2.2 }

private def rsExecClusterScript
    (st : ClusterState (OpenVal StdRight) StdRight BasePoint) :
    List (LaneId × ArrivedAct (OpenVal StdRight) StdRight) →
    Option (ClusterState (OpenVal StdRight) StdRight BasePoint)
  | [] => some st
  | (lid, act) :: rest =>
      match rsExecClusterAct st lid act with
      | none => none
      | some st' => rsExecClusterScript st' rest

private theorem rsExecClusterAct_step
    {s1 s2 : ClusterState (OpenVal StdRight) StdRight BasePoint}
    (lid : LaneId) (act : ArrivedAct (OpenVal StdRight) StdRight)
    (h : rsExecClusterAct s1 lid act = some s2) :
    ClusterStep s1 s2 := by
  unfold rsExecClusterAct at h
  cases hF : findLane s1.lanes lid with
  | none => rw [hF] at h; contradiction
  | some ls =>
      rw [hF] at h
      injection h with hEq
      subst hEq
      have hLane : ls.lane = lid := by
        unfold findLane at hF
        have hBeq := List.find?_some hF
        exact eq_of_beq hBeq
      exact ClusterStep.processAct s1 ls
        (evalGateAct s1 ls act).1 act
        (evalGateAct s1 ls act).2.1 (evalGateAct s1 ls act).2.2
        (hLane ▸ hF) (Prod.ext rfl (Prod.ext rfl rfl))

private theorem rsExecClusterScript_trace
    {s1 s2 : ClusterState (OpenVal StdRight) StdRight BasePoint}
    {ops : List (LaneId × ArrivedAct (OpenVal StdRight) StdRight)} :
    rsExecClusterScript s1 ops = some s2 → ClusterTrace s1 s2 := by
  induction ops generalizing s1 with
  | nil =>
      intro h; injection h with hEq; subst hEq; exact ClusterTrace.refl s1
  | cons pair rest ih =>
      intro h
      unfold rsExecClusterScript at h
      cases hAct : rsExecClusterAct s1 pair.1 pair.2 with
      | none => rw [hAct] at h; contradiction
      | some sMid =>
          rw [hAct] at h
          exact ClusterTrace.step (rsExecClusterAct_step pair.1 pair.2 hAct) (ih h)

set_option maxHeartbeats 1200000 in
/-- **`Reach_ReadSlice_TwoRunMultiPartAndMultiLane`** (Constructive Non-Vacuity Witness):
    Constructs TWO multi-step `ClusterTrace` runs `s0 →* sA` and `s0 →* sB` across two lanes
    (`asha` with `privatePart` + `exportPart`, and `sid` hidden lane), exercising:
    - `Taken` public act on `(asha, exportPart)` carrying a cross-part pointer
      `OpenVal.ptr ⟨asha, privatePart⟩ 0` AND Call 6b causal `seen` referencing `privatePart` + `sid`;
    - A `Taken` secret write to `(asha, privatePart)` in Run B;
    - A third-party `Refused` probe by Malloy (`S33`, `.missingOrInactivePermission`) on
      `(asha, exportPart)` in Run B;
    Proves constructively (`0 sorry`) that:
    1. Both `ClusterTrace s0 sA` and `ClusterTrace s0 sB` hold, with Run B recording BOTH
       `Taken` and `Refused` verdicts on `asha`'s judged line;
    2. Bob (`:see` only on `(asha, exportPart)`) observes **identical** `observeScopeForReader`
       slices across `(asha, exportPart)`, `(asha, privatePart)`, and `(sid, exportPart)`,
       with contiguous `nextPartSeq = 1` and hidden cross-part pointers/causal-`seen` scrubbed! -/
theorem Reach_ReadSlice_TwoRunMultiPartAndMultiLane :
    ∃ s0 sA sB : ClusterState (OpenVal StdRight) StdRight BasePoint,
      ClusterTrace s0 sA ∧
      ClusterTrace s0 sB ∧
      (∃ lsB : LaneState (OpenVal StdRight) StdRight BasePoint,
        findLane sB.lanes rsLaneA = some lsB ∧
        lsB.judgedLine.map (·.verdict) =
          [.taken, .taken, .refused .missingOrInactivePermission]) ∧
      observeScopeForReader rsBob sA ⟨rsLaneA, .exportPart⟩ =
        observeScopeForReader rsBob sB ⟨rsLaneA, .exportPart⟩ ∧
      observeScopeForReader rsBob sA ⟨rsLaneA, .privatePart⟩ = none ∧
      observeScopeForReader rsBob sB ⟨rsLaneA, .privatePart⟩ = none ∧
      observeScopeForReader rsBob sA ⟨rsLaneB, .exportPart⟩ = none ∧
      observeScopeForReader rsBob sB ⟨rsLaneB, .exportPart⟩ = none ∧
      (match observeScopeForReader rsBob sB ⟨rsLaneA, .exportPart⟩ with
       | some view => view.nextPartSeq == 1
       | none => false) = true := by
  let rsLaneBState : LaneState (OpenVal StdRight) StdRight BasePoint :=
    { lane := rsLaneB
      judgedLine := []
      lastBasePoint := none
      facts := []
      partNextSeq := []
      loans := [{ id := 1, holder := rsAsha, part := .exportPart,
                  right := StdRight.fullOwner, parent := none, active := true }]
      spentVouchers := []
      gov := { isBase := false, closed := false, owners := [rsAsha], quorums := [[rsAsha]] } }
  let s0 := rsMkCluster [rsMkLaneA, rsLaneBState]
  let privSc : ScopeAddr := ⟨rsLaneA, .privatePart⟩
  let expSc : ScopeAddr := ⟨rsLaneA, .exportPart⟩
  let sidSc : ScopeAddr := ⟨rsLaneB, .exportPart⟩
  let pubActA1 : ArrivedAct (OpenVal StdRight) StdRight :=
    { actId := 1, caller := .signedByCoreKey rsAsha 1 true, actingLoanId := some 2,
      target := expSc,
      seen := [⟨expSc, 0⟩, ⟨privSc, 0⟩],
      payload := .writeFact "link" (some (.ptr privSc 0)) none }
  let pubActB1 : ArrivedAct (OpenVal StdRight) StdRight :=
    { actId := 1, caller := .signedByCoreKey rsAsha 1 true, actingLoanId := some 2,
      target := expSc,
      seen := [⟨expSc, 0⟩, ⟨privSc, 9⟩, ⟨sidSc, 4⟩],
      payload := .writeFact "link" (some (.ptr privSc 9)) none }
  let hiddenSiblingWrite : ArrivedAct (OpenVal StdRight) StdRight :=
    { actId := 2, caller := .signedByCoreKey rsAsha 1 true, actingLoanId := some 1,
      target := privSc,
      payload := .writeFact "secret" (some (.str "classified")) none }
  let malloyRefusedOnExport : ArrivedAct (OpenVal StdRight) StdRight :=
    { actId := 3, caller := .signedByCoreKey rsMalloy 3 true, actingLoanId := none,
      target := expSc,
      payload := .writeFact "link" (some (.str "tamper")) none }
  let scriptA : List (LaneId × ArrivedAct (OpenVal StdRight) StdRight) :=
    [(rsLaneA, pubActA1)]
  let scriptB : List (LaneId × ArrivedAct (OpenVal StdRight) StdRight) :=
    [(rsLaneA, pubActB1),
     (rsLaneA, hiddenSiblingWrite),
     (rsLaneA, malloyRefusedOnExport)]
  -- Step 1 (`s0 -> sA` vs `s0 -> sB1`): 1-step `rfl` verifies scrubbing of `.ptr` and Call 6b `seen`!
  have hStep1Eq :
      ((rsExecClusterAct s0 rsLaneA pubActA1).bind (fun sA => observeScopeForReader rsBob sA expSc)) =
      ((rsExecClusterAct s0 rsLaneA pubActB1).bind (fun sB1 => observeScopeForReader rsBob sB1 expSc)) := rfl
  have hStep1HiddenA :
      (match rsExecClusterAct s0 rsLaneA pubActA1 with
       | some sA => some (observeScopeForReader rsBob sA privSc, observeScopeForReader rsBob sA sidSc)
       | none => none) = some (none, none) := rfl
  have hB1FindAndPriv :
      (match rsExecClusterAct s0 rsLaneA pubActB1 with
       | some sB1 => some (principalCanSeeScope sB1.lanes rsBob privSc,
                           principalCanSeeScope sB1.lanes rsBob sidSc)
       | none => none) = some (false, false) := rfl
  have hVerdictsB :
      (match rsExecClusterScript s0 scriptB with
       | some sB =>
           match findLane sB.lanes rsLaneA with
           | some lsB => some (lsB.judgedLine.map (·.verdict), getPartNextSeq lsB.partNextSeq .exportPart)
           | none => none
       | none => none) =
      some ([.taken, .taken, .refused .missingOrInactivePermission], 1) := rfl
  cases hA1 : rsExecClusterAct s0 rsLaneA pubActA1 with
  | none => rw [hA1] at hStep1HiddenA; contradiction
  | some sA =>
      rw [hA1] at hStep1Eq hStep1HiddenA
      dsimp only [Option.bind] at hStep1Eq
      simp only [Option.some.injEq, Prod.mk.injEq] at hStep1HiddenA
      have hRA : rsExecClusterScript s0 scriptA = some sA := by
        simp [scriptA, rsExecClusterScript, hA1]
      cases hB1 : rsExecClusterAct s0 rsLaneA pubActB1 with
      | none => rw [hB1] at hB1FindAndPriv; contradiction
      | some sB1 =>
          rw [hB1] at hStep1Eq hB1FindAndPriv
          dsimp only [Option.bind] at hStep1Eq
          simp only [Option.some.injEq, Prod.mk.injEq] at hB1FindAndPriv
          have hFindB1 : ∃ ls1, findLane sB1.lanes rsLaneA = some ls1 ∧ ls1.lane = rsLaneA := by
            unfold rsExecClusterAct at hB1
            have hF0 : findLane s0.lanes rsLaneA = some rsMkLaneA := rfl
            rw [hF0] at hB1
            injection hB1 with hEqB1
            subst hEqB1
            exact ⟨(evalGateAct s0 rsMkLaneA pubActB1).1,
              findLane_putLane_self_rs s0.lanes _ rsLaneA rfl, rfl⟩
          obtain ⟨ls1, hF1, hL1⟩ := hFindB1
          -- Step 2 (`sB1 -> sB2` via `hiddenSiblingWrite` on `privSc`): apply `Theorem_HiddenSiblingOrCrossLaneWrite_ZeroReaderLeak`!
          have hNI2 := Theorem_HiddenSiblingOrCrossLaneWrite_ZeroReaderLeak
            rsBob sB1 ls1 hiddenSiblingWrite "secret" (some (.str "classified")) none
            (hL1.symm ▸ hF1) rfl hB1FindAndPriv.1 (by decide)
          let res2 := evalGateAct sB1 ls1 hiddenSiblingWrite
          let sB2 : ClusterState (OpenVal StdRight) StdRight BasePoint :=
            { sB1 with lanes := putLane sB1.lanes res2.1,
                       consumedWatchEvents := res2.2.1,
                       pendingWakeups := res2.2.2 }
          have hB2 : rsExecClusterAct sB1 rsLaneA hiddenSiblingWrite = some sB2 := by
            unfold rsExecClusterAct; rw [hF1]
          have hLs2Lane : res2.1.lane = rsLaneA := by
            rcases evalGateAct_step_structure sB1 ls1 hiddenSiblingWrite with ⟨r, hr⟩ | ⟨hl, _⟩
            · change (evalGateAct sB1 ls1 hiddenSiblingWrite).1.lane = rsLaneA
              rw [hr]; exact hL1
            · exact hl.trans hL1
          have hF2 : findLane sB2.lanes rsLaneA = some res2.1 :=
            findLane_putLane_self_rs sB1.lanes res2.1 rsLaneA hLs2Lane
          -- Step 3 (`sB2 -> sB` via `malloyRefusedOnExport` on `expSc`): apply `Theorem_OtherPrincipalRefusedAct_ZeroReaderLeak`!
          let res3 := evalGateAct sB2 res2.1 malloyRefusedOnExport
          let sB : ClusterState (OpenVal StdRight) StdRight BasePoint :=
            { sB2 with lanes := putLane sB2.lanes res3.1,
                       consumedWatchEvents := res3.2.1,
                       pendingWakeups := res3.2.2 }
          have hB3 : rsExecClusterAct sB2 rsLaneA malloyRefusedOnExport = some sB := by
            unfold rsExecClusterAct; rw [hF2]
          have hRB : rsExecClusterScript s0 scriptB = some sB := by
            simp [scriptB, rsExecClusterScript, hB1, hB2, hB3]
          rw [hRB] at hVerdictsB
          dsimp only at hVerdictsB
          have hLs3Lane : res3.1.lane = rsLaneA := by
            rcases evalGateAct_step_structure sB2 res2.1 malloyRefusedOnExport with ⟨r, hr⟩ | ⟨hl, _⟩
            · change (evalGateAct sB2 res2.1 malloyRefusedOnExport).1.lane = rsLaneA
              rw [hr]; exact hLs2Lane
            · exact hl.trans hLs2Lane
          have hF3 : findLane sB.lanes rsLaneA = some res3.1 :=
            findLane_putLane_self_rs sB2.lanes res3.1 rsLaneA hLs3Lane
          rw [hF3] at hVerdictsB
          simp only [Option.some.injEq, Prod.mk.injEq] at hVerdictsB
          -- `malloyRefusedOnExport` has `actingLoanId = none`, so `evalGateAct` deterministically refuses it:
          have hRef3 : ∃ ja3, res3.1.judgedLine = res2.1.judgedLine ++ [ja3] ∧
              ja3.verdict = .refused .missingOrInactivePermission := by
            rcases evalGateAct_step_structure sB2 res2.1 malloyRefusedOnExport with ⟨r, hr⟩ | ⟨_, _, _, ⟨ja3, hL3, _, hTak3, _⟩, _, _⟩
            · refine ⟨{ lineStamp := res2.1.judgedLine.length, partFactSeq := none,
                        act := malloyRefusedOnExport, verdict := .refused r,
                        ruleDigest := sB2.edition.ruleDigest,
                        basePoint := monotonicRefusalBp res2.1.lastBasePoint (sB2.taskBasePoint res2.1.lane) },
                      by change (evalGateAct sB2 res2.1 malloyRefusedOnExport).1.judgedLine = _; rw [hr]; rfl, ?_⟩
              have hMap := hVerdictsB.1
              change (evalGateAct sB2 res2.1 malloyRefusedOnExport).1.judgedLine.map (·.verdict) = _ at hMap
              rw [hr] at hMap
              unfold recordRefused at hMap
              dsimp only at hMap
              rw [List.map_append] at hMap
              have hLast : (res2.1.judgedLine.map (·.verdict) ++ [Verdict.refused r]).reverse =
                  [Verdict.taken, Verdict.taken, Verdict.refused .missingOrInactivePermission].reverse :=
                congrArg List.reverse hMap
              simp only [List.reverse_append, List.reverse_cons, List.reverse_nil,
                List.nil_append, List.singleton_append] at hLast
              injection hLast with hHead _
            · exfalso
              have hMap := hVerdictsB.1
              change (evalGateAct sB2 res2.1 malloyRefusedOnExport).1.judgedLine.map (·.verdict) = _ at hMap
              rw [hL3, List.map_append] at hMap
              have hLast : (res2.1.judgedLine.map (·.verdict) ++ [ja3.verdict]).reverse =
                  [Verdict.taken, Verdict.taken, Verdict.refused .missingOrInactivePermission].reverse :=
                congrArg List.reverse hMap
              simp only [List.reverse_append, List.reverse_cons, List.reverse_nil,
                List.nil_append, List.singleton_append, hTak3] at hLast
              injection hLast with hHead _
              contradiction
          obtain ⟨ja3, hLine3, hVer3⟩ := hRef3
          have hNI3 := Theorem_OtherPrincipalRefusedAct_ZeroReaderLeak
            rsBob sB2 res2.1 malloyRefusedOnExport ja3 .missingOrInactivePermission
            (hLs2Lane.symm ▸ hF2) (by decide) hLine3 hVer3
          have hObsExpEq : observeScopeForReader rsBob sA expSc = observeScopeForReader rsBob sB expSc :=
            hStep1Eq.trans ((hNI2.2.1 expSc).symm.trans (hNI3.2.1 expSc).symm)
          have hB1PrivNone : observeScopeForReader rsBob sB1 privSc = none := by
            unfold observeScopeForReader; simp [hB1FindAndPriv.1]
          have hB1SidNone : observeScopeForReader rsBob sB1 sidSc = none := by
            unfold observeScopeForReader; simp [hB1FindAndPriv.2]
          have hBPrivNone : observeScopeForReader rsBob sB privSc = none :=
            (hNI3.2.1 privSc).trans ((hNI2.2.1 privSc).trans hB1PrivNone)
          have hBSidNone : observeScopeForReader rsBob sB sidSc = none :=
            (hNI3.2.1 sidSc).trans ((hNI2.2.1 sidSc).trans hB1SidNone)
          have hNextSeqA :
              (match observeScopeForReader rsBob sA expSc with
               | some view => view.nextPartSeq == 1
               | none => false) = true := by
            have hAExpCheck :
                (match (rsExecClusterAct s0 rsLaneA pubActA1).bind (fun s => observeScopeForReader rsBob s expSc) with
                 | some view => view.nextPartSeq == 1
                 | none => false) = true := rfl
            rw [hA1] at hAExpCheck
            exact hAExpCheck
          rw [hObsExpEq] at hNextSeqA
          exact ⟨s0, sA, sB,
            rsExecClusterScript_trace hRA,
            rsExecClusterScript_trace hRB,
            ⟨res3.1, hF3, hVerdictsB.1⟩,
            hObsExpEq,
            hStep1HiddenA.1,
            hBPrivNone,
            hStep1HiddenA.2,
            hBSidNone,
            hNextSeqA⟩

end WaistOvernight

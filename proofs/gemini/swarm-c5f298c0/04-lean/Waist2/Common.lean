/-
  Softland Waist 2 — Shared AST Builders, Multi-Step `Waist1.stepWorld` Reachability, & View Runner
  Side B Constructive Sufficiency Formalization (zero unproved holes, zero custom postulates)
-/

import Waist1.Eval15
import Waist1.Floor

namespace Waist2

open Waist1

/-! ## 1. Inductive & Computable Multi-Step Reachability on `Waist1.stepWorld` -/

/- @tracks M_Step -> [P_AppendOnlyTruth, S4] -/
/-- Multi-step execution of `Waist1.stepWorld` over a concrete trace of physical events. -/
def runWorldSteps : World → List StepEvent → Option World
  | w, [] => some w
  | w, ev :: rest =>
      match stepWorld w ev with
      | none => none
      | some w1 => runWorldSteps w1 rest

/- @tracks M_Reach -> [P_Extensibility, S1, S2, S3, S4] -/
/-- Reflexive-transitive closure of `Waist1.stepWorld` (proves non-vacuity on the real Floor transition relation). -/
inductive WorldReachable : World → World → Prop where
  | refl (w : World) : WorldReachable w w
  | step {w1 w2 w3 : World} (ev : StepEvent)
      (hStep : stepWorld w1 ev = some w2)
      (hRest : WorldReachable w2 w3) : WorldReachable w1 w3

theorem runWorldSteps_implies_reachable :
    ∀ (evs : List StepEvent) (w0 wf : World),
      runWorldSteps w0 evs = some wf → WorldReachable w0 wf
  | [], w0, wf, h => by
      simp [runWorldSteps] at h
      subst h
      exact .refl w0
  | ev :: rest, w0, wf, h => by
      unfold runWorldSteps at h
      cases hs : stepWorld w0 ev with
      | none => simp [hs] at h
      | some w1 =>
          simp [hs] at h
          exact .step ev hs (runWorldSteps_implies_reachable rest w1 wf h)

theorem find_eq_some_pred {α : Type} (p : α → Bool) :
    ∀ (xs : List α) (a : α), xs.find? p = some a → p a = true
  | [], _, h => by simp [List.find?] at h
  | x :: rest, a, h => by
      simp only [List.find?] at h
      cases hp : p x
      · simp only [hp] at h
        exact find_eq_some_pred p rest a h
      · simp only [hp, Option.some.injEq] at h
        subst h
        exact hp

/-! ## 2. Syntactic Helpers Producing Pure 15-Node `Waist1.Expr15` Trees (Zero Extra Opcodes) -/

def eNil : Expr15 := .lit .vnil
def eBool (b : Bool) : Expr15 := .lit (.vbool b)
def eInt (i : Int) : Expr15 := .lit (.vint i)
def eStr (s : String) : Expr15 := .lit (.vstr s)
def eKw (k : String) : Expr15 := .lit (.vkw k)
def eSym (s : String) : Expr15 := .lit (.vsym s)
def eVar (x : String) : Expr15 := .var x

def eVec (xs : List Expr15) : Expr15 := .coll .vec xs
def eList (xs : List Expr15) : Expr15 := .coll .slist xs
def eSet (xs : List Expr15) : Expr15 := .coll .set xs

def ePairExpr (k v : Expr15) : Expr15 :=
  -- Build a 2-element map entry pair via `.updateColl .assoc` on an empty map or direct map construction:
  -- Note `Expr15.updateColl .assoc (.coll .map []) k v` constructs a single-entry `Val.vmap`!
  .updateColl .assoc (.coll .map []) k v

/-- Constructs a multi-key map in pure `Expr15` by chained `.updateColl .assoc` over `.coll .map []`. -/
def eMap (kvs : List (Expr15 × Expr15)) : Expr15 :=
  kvs.foldl (fun acc (k, v) => .updateColl .assoc acc k v) (.coll .map [])

def eGet (m k : Expr15) (dflt : Expr15 := eNil) : Expr15 := .get m k dflt
def eAssoc (m k v : Expr15) : Expr15 := .updateColl .assoc m k v
def eDissoc (m k : Expr15) : Expr15 := .updateColl .dissoc m k eNil
def eConj (c v : Expr15) : Expr15 := .updateColl .conj c eNil v

def eEq (a b : Expr15) : Expr15 := .cmp .eq a b
def eLt (a b : Expr15) : Expr15 := .cmp .lt a b
def eLte (a b : Expr15) : Expr15 := .cmp .lte a b
def eTypeOf (a : Expr15) : Expr15 := .cmp .typeOf a eNil

def eNot (e : Expr15) : Expr15 := .ite e (eBool false) (eBool true)
def eAnd (a b : Expr15) : Expr15 := .ite a b (eBool false)
def eOr (a b : Expr15) : Expr15 := .ite a (eBool true) b

def eCtxInput : Expr15 := .envRead .ctxInput eNil
def eStoreGet (laneE partE entE keyE : Expr15) : Expr15 :=
  .envRead .storeGet (eVec [laneE, partE, entE, keyE])
def eScanRange (laneE partE prefE startE limE : Expr15) : Expr15 :=
  .envRead .scanRange (eVec [laneE, partE, prefE, startE, limE])
def eIndexGet (laneE partE idxE bKeyE eKeyE : Expr15) : Expr15 :=
  .envRead .indexGet (eVec [laneE, partE, idxE, bKeyE, eKeyE])
def ePartMeta (laneE partE : Expr15) : Expr15 :=
  .envRead .partMeta (eVec [laneE, partE])

/-! ## 3. Clearance-Gated View Execution Helper on `Waist1.World` -/


/- @tracks M_Line4View -> [P_Permissions, S1] -/
/-- Builds an `EvalConfig` for `asker` reading `w` on task `tid` strictly within `maySeePart w asker`
    (plus any explicit standing `ReleaseRecord` targeting `sink` via `bundleDigestOpt`). -/
def makeViewEvalConfig (w : World) (tid : TaskId) (asker : PrincipalId)
    (ctxInput : Val) (extraCas : List (String × Expr15) := []) : EvalConfig :=
  let baseHead := w.colocatedBase tid
  let casLookup := fun d =>
    match extraCas.find? (fun (k, _) => k == d) with
    | some (_, ast) => some ast
    | none => (baseHead.baseCas.find? (fun (k, _) => k == d)).map Prod.snd
  { primSuite := baseHead.primSuite
    casLookup := casLookup
    ctxInput := ctxInput
    allowedReadParts := fun pref => maySeePart w asker pref
    store := w.toStoreSnapshot }

def runView15 (w : World) (tid : TaskId) (asker : PrincipalId)
    (ctxInput : Val) (ast : Expr15)
    (fuel : Nat := 4000) (byteBudget : Nat := 65536)
    (extraCas : List (String × Expr15) := []) : Except EvalErr Val :=
  match runTree15 fuel byteBudget 32 (makeViewEvalConfig w tid asker ctxInput extraCas) ast with
  | .error e => .error e
  | .ok (v, _, _) => .ok v

/-- Generic View Non-Interference Lemma lifted from `Waist1.Safe_RunTree15_ReadNonInterference`:
    Any pure 15-node Waist-2 view run by `asker` produces identical results across any two worlds
    whose `colocatedBase tid`, `maySeePart` slice, and visible `PartSnapshot`s agree — leaking zero
    bits from any private sibling part or hidden upstream lane! -/
theorem Safe_View15_NoHiddenPartLeak
    (w1 w2 : World) (tid : TaskId) (asker : PrincipalId)
    (ctxInput : Val) (ast : Expr15) (fuel byteBudget : Nat)
    (extraCas : List (String × Expr15))
    (hBase : w1.colocatedBase tid = w2.colocatedBase tid)
    (hAllow : (fun pref => maySeePart w1 asker pref) = (fun pref => maySeePart w2 asker pref))
    (hSnap : StoreAgreesOn (fun pref => maySeePart w1 asker pref) w1.toStoreSnapshot w2.toStoreSnapshot) :
    runView15 w1 tid asker ctxInput ast fuel byteBudget extraCas =
    runView15 w2 tid asker ctxInput ast fuel byteBudget extraCas := by
  unfold runView15
  have hRun := Safe_RunTree15_ReadNonInterference
    (makeViewEvalConfig w1 tid asker ctxInput extraCas)
    (makeViewEvalConfig w2 tid asker ctxInput extraCas)
    (by simp [makeViewEvalConfig, hBase])
    (by simp [makeViewEvalConfig, hBase])
    rfl
    hAllow
    hSnap
    fuel byteBudget 32 ast
  rw [hRun]

/-! ## 4. Standard Day-1 Test Genesis Helpers -/

def mkCoreSig (pk msg : String) : (String × String) :=
  (pk, expectedSigToken "ed25519" pk msg)

def mkOwnerGovSig (owner : PrincipalId) (pk govMsg : String) : (PrincipalId × List (String × String)) :=
  (owner, [mkCoreSig pk govMsg])

def mkSimpleAct (actId : String) (who : PrincipalId) (lane : LaneId) (auth : ActAuth)
    (facts : List FactWrite := []) (permMuts : List PermMutation := [])
    (govOp : Option GovOp := none) : ArrivedAct where
  actId := actId
  who := who
  callerSigValid := true
  lane := lane
  auth := auth
  basedOn := []
  facts := facts
  permMutations := permMuts
  govOp := govOp
  witnessBasePoints := []
  sealedObs := []
  outboundNetEndpoint := none
  codeDigestUsed := none
  registerIndexes := []
  forkFromParts := []
  doorTime := 100
  wake := none

end Waist2

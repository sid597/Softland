import Lanes.Statements

/-!
# Shared builders for Brief S break guards

Pure data constructors for `Lanes` records, acts and machine events under
`Table.v5`. Changes nothing in `Machine/` or `Lanes/`.
-/

namespace Lanes.SBreak

open Machine Lanes

/-- Standard test root policy: verifier `7` is live, and persons `1, 2, 3, 4, 99`
have signed in. -/
def basePol : Policy :=
  { ways := [7], signedIn := [1, 2, 3, 4, 99] }

def basePolReading (pos : Nat := 0) (pol : Policy := basePol) : PolicyReading :=
  { pos := pos, values := pol }

def personSignIn (p : Nat) (verifier : Nat := 7) : SignedIn :=
  { who := .person p, verifier := verifier, person := p, pick := none }

def agentSignIn (p pick : Nat) (verifier : Nat := 7) : SignedIn :=
  { who := .agent ⟨p, pick⟩, verifier := verifier, person := p, pick := some pick }

def mkStamps (aid : ActId) (si : SignedIn) (time : Nat := 0) : Stamps :=
  { actId := aid, doorTime := time, edition := 0, signedIn := si }

/-- A lane-making act on `.fixed` for `Table.v5`, sent by `sender` and seating
`ownerPerson` with ownership at index `0`, ownerState at index `1`, and `"open"`
(`.lane`) at index `2`. -/
def mkMakeAct (L : LaneId) (val : Nat) (sender : Party) (ownerPerson : Nat)
    (voiceLent : Bool := false) : ActId × Act :=
  let aid : ActId := .picked sender L val
  let ownId : Id := ⟨aid, 0⟩
  let os : OwnerState :=
    { seats := [{ id := ownId, person := ownerPerson, weight := 1 }],
      T := 1,
      voiceLent := voiceLent }
  let starts : List Start :=
    [ { id := ⟨aid, 0⟩, kind := .ownership, holder := .person ownerPerson,
        payload := .body .none },
      { id := ⟨aid, 1⟩, kind := .ownerState, holder := sender,
        slot := some (0, 0), payload := .body (.owners os) },
      { id := ⟨aid, 2⟩, kind := .lane, holder := sender,
        payload := .body .none } ]
  (aid, { id := aid, sender := { who := sender, verifier := 7 }, place := .fixed, starts := starts })

/-- An act on `.part partNo` starting a `.lent` right from `srcId` (e.g. an
ownership or another right). -/
def mkLendRightAct (L : LaneId) (val : Nat) (sender : Party) (partNo : Nat)
    (holder : Party) (srcId : Id) (standsOn : List Id)
    (see write give : Bool) : ActId × Act :=
  let aid : ActId := .picked sender L val
  let r : Right := { covers := .part partNo, see := see, write := write, give := give }
  let st : Start :=
    { id := ⟨aid, 0⟩, kind := .lent, holder := holder,
      payload := .body (.right r), src := some srcId, hangs := true }
  (aid, { id := aid, sender := { who := sender, verifier := 7 },
          place := .part partNo, starts := [st], standsOn := standsOn })

/-- An act on `.part partNo` starting a `.given` right from `srcId`. -/
def mkGiveRightAct (L : LaneId) (val : Nat) (sender : Party) (partNo : Nat)
    (holder : Party) (srcId : Id) (standsOn : List Id)
    (see write give : Bool) : ActId × Act :=
  let aid : ActId := .picked sender L val
  let r : Right := { covers := .part partNo, see := see, write := write, give := give }
  let st : Start :=
    { id := ⟨aid, 0⟩, kind := .given, holder := holder,
      payload := .body (.right r), src := some srcId, hangs := false }
  (aid, { id := aid, sender := { who := sender, verifier := 7 },
          place := .part partNo, starts := [st], standsOn := standsOn })

/-- An ordinary row write on `.part partNo`, backed by `srcId` and `standsOn`. -/
def mkRowWriteAct (L : LaneId) (val : Nat) (sender : Party) (partNo : Nat)
    (srcId : Id) (standsOn : List Id) (cell : Nat × Nat := (0, 0))
    (rowVal : Nat := 42) (replaces : Option Id := none) : ActId × Act :=
  let aid : ActId := .picked sender L val
  let st : Start :=
    { id := ⟨aid, 0⟩, kind := .row, holder := sender,
      payload := .body (.row (.value rowVal) none),
      slot := some cell, src := some srcId, hangs := false, replaces := replaces }
  (aid, { id := aid, sender := { who := sender, verifier := 7 },
          place := .part partNo, starts := [st], standsOn := standsOn })

/-- An act ending `targetId` at `place`, standing on `standsOn`. -/
def mkEndAct (L : LaneId) (val : Nat) (sender : Party) (place : Place)
    (targetId : Id) (standsOn : List Id) : ActId × Act :=
  let aid : ActId := .picked sender L val
  (aid, { id := aid, sender := { who := sender, verifier := 7 },
          place := place, ends := [targetId], standsOn := standsOn })

/-- An `"I am here"` act on `.fixed`, standing on `ownId`. -/
def mkHereAct (L : LaneId) (val : Nat) (personNo : Nat) (ownId : Id) : ActId × Act :=
  let sender : Party := .person personNo
  let aid : ActId := .picked sender L val
  let st : Start :=
    { id := ⟨aid, 0⟩, kind := .here, holder := sender, payload := .body .none }
  (aid, { id := aid, sender := { who := sender, verifier := 7 },
          place := .fixed, starts := [st], standsOn := [ownId] })

def signInFor : Party → SignedIn
  | .person p => personSignIn p
  | .agent n => agentSignIn n.person n.value
  | w => { who := w, verifier := 7, person := 0, pick := none }

def mkRecord (job : Nat) (a : Act) (op : TreeOp := .none)
    (epoch : Nat := 0) (anc : List AncReading := [])
    (pol : PolicyReading := basePolReading) : LRecord :=
  { job := job,
    act := a,
    op := op,
    stamps := mkStamps a.id (signInFor a.sender.who),
    reading := { epoch := epoch, policy := pol, ancestors := anc } }

def mkJob (L : LaneId) (a : Act) (op : TreeOp := .none) (door : Lanes.Door := .fast) : Job :=
  { lane := L,
    door := door,
    act := a,
    op := op,
    stamps := mkStamps a.id (signInFor a.sender.who) }

/-! ## Computable checkers for `Along M1` and `Along M2` -/

def checkM1Ev (σ : Sys) : Ev → Bool
  | .visit _ x => x == (σ.lanes x.lane).view
  | .begin k e =>
    match σ.jobOf k with
    | some j => e == (σ.lanes j.lane).facts.epoch
    | none => true
  | .readPolicy k p =>
    match σ.jobOf k with
    | some j => p == σ.copy j.lane
    | none => true
  | _ => true

def checkM2Ev (σ : Sys) : Ev → Bool
  | .begin k _ => (σ.jobOf k).isSome
  | .visit k _ => (σ.jobOf k).isSome
  | .readPolicy k _ => (σ.jobOf k).isSome
  | _ => true

def checkAlong (f : Sys → Ev → Bool) (t : Table) : Sys → List Ev → Bool
  | _, [] => true
  | σ, e :: es => f σ e && checkAlong f t (σ.exec t e) es

theorem m1_of_bool (σ : Sys) (e : Ev) (h : checkM1Ev σ e = true) : M1 σ e := by
  cases e with
  | visit _ x =>
    simp [checkM1Ev] at h
    exact h
  | begin k ep =>
    intro j hj
    simp [checkM1Ev, hj] at h
    exact h
  | readPolicy k pr =>
    intro j hj
    simp [checkM1Ev, hj] at h
    exact h
  | _ => trivial

theorem m2_of_bool (σ : Sys) (e : Ev) (h : checkM2Ev σ e = true) : M2 σ e := by
  cases e <;> simp_all [checkM2Ev, M2]

theorem alongM1_of_bool (t : Table) :
    ∀ (σ : Sys) (evs : List Ev), checkAlong checkM1Ev t σ evs = true → Along M1 t σ evs
  | _, [], _ => trivial
  | σ, e :: es, h => by
    simp only [checkAlong, Bool.and_eq_true] at h
    exact ⟨m1_of_bool σ e h.1, alongM1_of_bool t (σ.exec t e) es h.2⟩

theorem alongM2_of_bool (t : Table) :
    ∀ (σ : Sys) (evs : List Ev), checkAlong checkM2Ev t σ evs = true → Along M2 t σ evs
  | _, [], _ => trivial
  | σ, e :: es, h => by
    simp only [checkAlong, Bool.and_eq_true] at h
    exact ⟨m2_of_bool σ e h.1, alongM2_of_bool t (σ.exec t e) es h.2⟩

end Lanes.SBreak

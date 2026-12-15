import Machine.Laws.G_PartsReading
import Machine.Edition2Pairs

/-!
# G. Parts and reading: second try, against the frozen core d7a609cc

Takes the five that `G_PartsReading_Proofs.lean` left. No `sorry`, no new axiom,
no `native_decide`.

Proved false (each on a history whose acts are all taken):
- `replacesNamesARowOfItsCellAndNeedsSee`: in a draft lane an agent stands on
  its lend in the base, and `startBacked`'s `seeOk` holds whenever that
  standing is not empty. With the owner's own rule on a stale write
  (`stale never`), the agent's row that names a row is taken while it may not
  see the part.
- `aWriteThatNamesNoRowIsTaken` and `aStaleWriteIsRefusedByDefault` (its
  second half): both hold the count against the limit as
  `countFor Table.v3 s a`, with no list of agents, while the judge counts with
  the base's `agents` (law 60, law 43). An agent whose right is given to C
  (person 3), and which the base says is D's (person 4), is counted to C by
  the statement and to D by the judge; with D's limit of 2 and D's two items
  in the part, the statement's room is there and the judge refuses `.limit`.
- `aVerdictNeverReadsThroughLayers` (its first conjunct), on a state no
  history reaches: `chainLength` is fuelled by `started.length + 1`, so on a
  lend that hangs on itself, rows of another part change the verdict.

Not closed: `theCodeDoesNotCheckBasedOn`.
-/

open Machine Machine.Pairs Machine.LawsPairs

namespace Machine.Proofs.GParts2

/-! ## A draft lane: agent 9 makes D's lane, D sets the part's rule on a
stale write to `never`, agent 9 writes row 500, then names it in row 501. -/

def gBase : BaseRecord := [{ pol0 with makers := [(77, .agent 9, 4)] }]

def gRow (id : Id) (r : Option Id) : Act :=
  { id := own (agent 9) id, sender := agent 9, place := .part 5,
    starts := [{ id := id, kind := .row, holder := .agent 9,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some 77,
                 replaces := r }],
    standsOn := [77] }

def hG : List Act :=
  [make 10 (agent 9) 4, control 20 (me 4) 11 5 .rule (.rule (.stale .never)), gRow 500 none]

def sG : State := (run .v3 gBase {} hG).state

def aG : Act := gRow 501 (some 500)

def stG : Start :=
  { id := 501, kind := .row, holder := .agent 9, payload := .body (.row (.value 1)),
    slot := some (1, 1), src := some 77, replaces := some 500 }

example : verdicts .v3 gBase {} hG = [.taken, .taken, .taken] := by decide +kernel

theorem replacesNamesARowOfItsCellAndNeedsSee_false :
    ¬ Machine.Laws.replacesNamesARowOfItsCellAndNeedsSee := by
  intro h
  have hs := (h gBase sG aG (by decide +kernel) stG (by decide +kernel) rfl 500 rfl).2
  exact absurd hs (by decide +kernel)

/-! ## The count without the base's agents: D (person 4) makes a lane, writes
row 500 in part 5, gives C (person 3) a full right on part 5 (given 30), C
lends it to agent 9 (lent 31), D sets the part's rule on a stale write to
`never` and its limit to 2. The base says agent 9 is D's. -/

def full5 : Right := ⟨5, true, true, true⟩

def wBase : BaseRecord := [{ pol0 with agents := [(9, 4)] }]

def hW : List Act := [make 10 (me 4) 4, row 500 (me 4) 5 11 1,
  give 30 (me 4) 11 (.person 3) full5, lend 31 (me 3) 30 (.agent 9) full5,
  control 21 (me 4) 11 5 .rule (.rule (.stale .never)), control 20 (me 4) 11 5 .limit (.num 2)]

def sW : State := (run .v3 wBase {} hW).state

example : verdicts .v3 wBase {} hW = [.taken, .taken, .taken, .taken, .taken, .taken] := by
  decide +kernel

def i31 : Item := (sW.started.filter (fun it => it.id == 31)).headD (Item.ownership ⟨101, 1, 1⟩)
def i500 : Item := (sW.started.filter (fun it => it.id == 500)).headD (Item.ownership ⟨101, 1, 1⟩)
def i21 : Item := (sW.started.filter (fun it => it.id == 21)).headD (Item.ownership ⟨101, 1, 1⟩)

/-- Agent 9 writes a row that names none. -/
def aW : Act := row 600 (agent 9) 5 31 1
def stW : Start :=
  { id := 600, kind := .row, holder := .agent 9, payload := .body (.row (.value 1)),
    slot := some (1, 1), src := some 31 }

/-- Agent 9 writes a row that names row 500. -/
def aS : Act := row 601 (agent 9) 5 31 1 (some 500)
def stS : Start :=
  { id := 601, kind := .row, holder := .agent 9, payload := .body (.row (.value 1)),
    slot := some (1, 1), src := some 31, replaces := some 500 }

/-- The judge counts agent 9's act to D, the statement to C. -/
example : countFor Table.v3 sW aW = 1 ∧
    countFor Table.v3 sW aW (policyFor wBase sW aW).agents = 2 := by decide +kernel

theorem rules_of_sW : ∀ x ∈ sW.started, x.kind = .rule → x.place = .part 5 →
    x.payload = .body (.rule (.stale .never)) := by decide +kernel

theorem aWriteThatNamesNoRowIsTaken_false : ¬ Machine.Laws.aWriteThatNamesNoRowIsTaken := by
  intro h
  have hj := h wBase sW aW i31 full5 5 stW (.value 1) none none
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel)
    (by
      intro c hc
      have : (policyFor wBase sW aW).cap = none := by decide +kernel
      rw [this] at hc; cases hc)
    (by
      intro m hm
      have : sW.limitOf aW.place = some 2 := by decide +kernel
      rw [this] at hm; cases hm; decide +kernel)
    (by
      intro x hx r hk hpl _ hpay
      rw [rules_of_sW x hx hk hpl] at hpay
      cases hpay
      decide +kernel)
    (by decide +kernel)
  exact absurd hj (by decide +kernel)

theorem aStaleWriteIsRefusedByDefault_false : ¬ Machine.Laws.aStaleWriteIsRefusedByDefault := by
  intro h
  have hj := h.2 wBase sW aS i31 full5 5 stS (.value 1) none none 500 .never
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel)
    ⟨i500, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩
    (by decide +kernel)
    ⟨i21, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel,
      by decide +kernel⟩
    (by
      intro c hc
      have : (policyFor wBase sW aS).cap = none := by decide +kernel
      rw [this] at hc; cases hc)
    (by
      intro m hm
      have : sW.limitOf aS.place = some 2 := by decide +kernel
      rw [this] at hm; cases hm; decide +kernel)
    (by
      intro x hx r hk hpl _ hpay
      rw [rules_of_sW x hx hk hpl] at hpay
      cases hpay
      decide +kernel)
    (by decide +kernel)
  exact absurd hj (by decide +kernel)

/-! ## A verdict reads the length of `started`: on a state no history reaches,
a draft lane in which item 77 is a lend held by agent 9 that hangs on itself,
and 77 is the id the base lists for agent 9's right to make lanes. Agent 9
lends from 77, standing on it as its standing outside the lane (`liveWith`
does not ask that 77 stands). `chainLength` walks the cycle as far as its
fuel, `started.length + 1`, so three rows of part 6 added to `started` push
the chain over `maxChain` 8 and the same lend is refused `.backed`. -/

def cBase : BaseRecord := [{ pol0 with makers := [(77, .agent 9, 4)] }]
def s0C : State := (run .v3 cBase {} [make 10 (agent 9) 4]).state
def i77 : Item := { id := 77, kind := .lent, holder := .agent 9, payload := .body (.right full5), src := some 77, hangs := true, place := .part 5 }
def sC : State := { s0C with started := s0C.started ++ [i77] }
def xr (i : Id) : Item := { id := i, kind := .row, holder := .agent 9, payload := .body (.row (.value 1)), place := .part 6, slot := some (1, 1) }
def extraC : List Item := [xr 900, xr 901, xr 902]
def aC : Act := lend 80 (agent 9) 77 (.person 3) full5

example : judge Table.v3 cBase sC aC = .taken ∧
    judge Table.v3 cBase { sC with started := sC.started ++ extraC } aC = .refused .backed := by
  decide +kernel

theorem aVerdictNeverReadsThroughLayers_false : ¬ Machine.Laws.aVerdictNeverReadsThroughLayers := by
  intro h
  have hj := h.1 cBase sC aC extraC (by decide +kernel)
  exact absurd hj (by decide +kernel)

#print axioms replacesNamesARowOfItsCellAndNeedsSee_false
#print axioms aWriteThatNamesNoRowIsTaken_false
#print axioms aStaleWriteIsRefusedByDefault_false
#print axioms aVerdictNeverReadsThroughLayers_false

end Machine.Proofs.GParts2

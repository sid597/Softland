import Lanes.SBreak.Common

/-!
# Break 2: `thm5_nothing_beneath_exceeds_its_giver` is false as stated

- **Page:** `proposal/LANES-UNDER-LANES.md`, Rule 5 (lines 93-96).
- **Lean:** `proofs/Lanes/Statements.lean`, lines 123-131
  (`thm5_nothing_beneath_exceeds_its_giver`).
- **Why it breaks:** The statement quantifies over arbitrary `(ll : LLine)` and
  `(r : LRecord)` with no `M1` and no hypothesis that grant ids in `es` are
  distinct (also omitting `find ll.line.state.started g.id = none` from
  `A-assumptions.md`). When `es` holds two `Grant` entries with the same `id`
  (one wide, one empty — or from repeated entries in `es`), `Core.judge` reads
  the first via `find` and takes the act, falsifying the universal `∀ e ∈ es,
  ∀ g ∈ e.grants` at the second entry.
-/

namespace Lanes.SBreak.B02

open Machine Lanes Lanes.SBreak

/-- The exact proposition of `Lanes.thm5_nothing_beneath_exceeds_its_giver`. -/
def Thm5Stmt : Prop :=
  ∀ (ll : LLine) (r : LRecord) (n : Nat),
    r.coreAct.place = .part n →
    ll.answer Table.v5 r = .core (.judged .taken) →
    ∀ e ∈ (ll.inForce r).getD [], ∀ g ∈ e.grants,
      find ll.line.state.started g.id = none →
      ∀ st ∈ r.coreAct.starts, (st.kind = .given ∨ st.kind = .lent) → st.src = some g.id →
      ∀ rs : Right, st.payload = .body (.right rs) →
        rs.within { covers := .part n, see := g.see, write := g.write, give := g.give } = true

/-- Type-level check that `Thm5Stmt` is literally the type of brief A1's
`thm5_nothing_beneath_exceeds_its_giver`. -/
example : Thm5Stmt =
    (∀ (ll : LLine) (r : LRecord) (n : Nat),
      r.coreAct.place = .part n →
      ll.answer Table.v5 r = .core (.judged .taken) →
      ∀ e ∈ (ll.inForce r).getD [], ∀ g ∈ e.grants,
        find ll.line.state.started g.id = none →
        ∀ st ∈ r.coreAct.starts, (st.kind = .given ∨ st.kind = .lent) → st.src = some g.id →
        ∀ rs : Right, st.payload = .body (.right rs) →
          rs.within { covers := .part n, see := g.see, write := g.write, give := g.give } = true) :=
  rfl

def P : LaneId := 1
def L : LaneId := 2

def gid : Id := ⟨.picked (.person 1) P 99, 0⟩

def gWide : Grant :=
  { id := gid, holder := .person 2, see := true, write := true, give := true, root := .person 1 }

def gEmpty : Grant :=
  { id := gid, holder := .person 2, see := false, write := false, give := false, root := .person 1 }

def ancP : AncReading :=
  { lane := P, pos := 1, made := true, closed := false, dropped := [],
    level := 1, parents := [], cap := none,
    grants := [gWide, gEmpty],
    makers := [(⟨.picked (.person 1) P 50, 0⟩, .person 1, 1)] }

def rMakeL : LRecord :=
  mkRecord 1 (mkMakeAct L 1 (.person 1) 1).2 (.make [P]) 0 [ancP]

def llMade : LLine :=
  (LLine.empty L).step Table.v5 rMakeL

def rsGive : Right :=
  { covers := .part 0, see := true, write := true, give := false }

def giveAid : ActId := .picked (.person 2) L 2

def stGive : Start :=
  { id := ⟨giveAid, 0⟩, kind := .given, holder := .person 3,
    payload := .body (.right rsGive), src := some gid, hangs := false }

def giveAct : Act :=
  { id := giveAid, sender := { who := .person 2, verifier := 7 },
    place := .part 0, starts := [stGive], standsOn := [gid] }

def rGive : LRecord :=
  mkRecord 2 giveAct .none 0 [ancP]

/-- **Refutation of `thm5_nothing_beneath_exceeds_its_giver`**, checked by Lean
with no `sorry`. -/
theorem thm5_nothing_beneath_exceeds_its_giver_is_false : ¬ Thm5Stmt := by
  intro h
  have hplace : rGive.coreAct.place = .part 0 := rfl
  have htaken : llMade.answer Table.v5 rGive = .core (.judged .taken) := by decide
  have he : ancP ∈ (llMade.inForce rGive).getD [] := by decide
  have hg : gEmpty ∈ ancP.grants := by decide
  have hfind : find llMade.line.state.started gEmpty.id = none := by decide
  have hst : stGive ∈ rGive.coreAct.starts := by decide
  have hkind : stGive.kind = .given ∨ stGive.kind = .lent := Or.inl rfl
  have hsrc : stGive.src = some gEmpty.id := rfl
  have hpay : stGive.payload = .body (.right rsGive) := rfl
  have hwithin := h llMade rGive 0 hplace htaken ancP he gEmpty hg hfind stGive hst hkind hsrc rsGive hpay
  revert hwithin
  decide

end Lanes.SBreak.B02

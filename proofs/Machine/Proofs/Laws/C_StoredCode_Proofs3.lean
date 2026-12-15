import Machine.Laws.C_StoredCode

/-!
# Section C (stored code), third file: `aStoredRuleCanOnlyRefuse` as restated

The restated form asks that no item of the state links to the new rule's id
(`src`, `replaces`, `givenFrom`, `lentFrom`). It is still false on the frozen
core, over every state, by another road: the fuel of `chainLength` is
`started.length + 1`, so storing one more item lengthens the chain of an item
that hangs on itself. A state holds a lend that hangs on itself (id 20) and an
agent's first owner state; the base lists 20 as the agent's lend in the base
(law 55), so its draft act may stand on 20 without the chain being live, and
lends from it. With `maxLends := some 4`: before, `chainLength` is 3 and the
lend passes (`3 + 1 ≤ 4`), the act is taken; after storing the rule it is 4
and the act is refused `.backed`. Both by `decide +kernel`.

No lane reaches such a state (a lend hangs on an item started before it).

No `sorry`, no axiom.
-/

namespace Machine.Proofs.Laws.CS3
open Machine

def cyOS : Item :=
  { id := 10, kind := .ownerState, holder := .agent 7,
    payload := .body (.owners { seats := [{ id := 11, person := 1, weight := 1 }], T := 1 }),
    slot := some (0, 0), place := .fixed }
/-- A lend that hangs on itself. -/
def cyX : Item :=
  { id := 20, kind := .lent, holder := .agent 7,
    payload := .body (.right { covers := .part 0, see := true, write := true, give := true }),
    hangs := true, src := some 20, place := .part 0 }
/-- The fresh rule, in a fresh slot of part 0. -/
def cyIt : Item :=
  { id := 99, kind := .rule, holder := .system, payload := .body (.rule (.rowsAtMost 5)),
    slot := some (0, 0), place := .part 0 }
def cyS : State := { started := [cyOS, cyX] }
def cyPol : Policy := { ways := [5], maxLends := some 4, makers := [(20, .agent 7, 1)] }
/-- The agent lends from 20 in its draft. -/
def cyA : Act :=
  { id := .picked (.agent 7) 0 0, sender := { who := .agent 7, verifier := 5 },
    place := .part 0, standsOn := [20],
    starts := [{ id := 40, kind := .lent, holder := .agent 7,
                 payload := .body (.right { covers := .part 0, see := true }),
                 src := some 20, hangs := true }] }

theorem cy_chain_before : chainLength cyS.started 20 = 3 := by decide +kernel
theorem cy_chain_after : chainLength (cyS.started ++ [cyIt]) 20 = 4 := by decide +kernel
theorem cy_before : judge Table.v3 [cyPol] cyS cyA = .taken := by decide +kernel
theorem cy_after : judge Table.v3 [cyPol] { cyS with started := cyS.started ++ [cyIt] } cyA =
    .refused .backed := by decide +kernel

end Machine.Proofs.Laws.CS3

namespace Machine.Proofs.Laws
open Machine Machine.Proofs.Laws.CS3

/-- Law 13, as restated after the second prover. False on the frozen core:
storing the rule lengthens, by the fuel `started.length + 1`, the chain of a
lend that hangs on itself, and a lend from it that was taken is refused
`.backed`. -/
theorem aStoredRuleCanOnlyRefuse_false : ¬ Machine.Laws.aStoredRuleCanOnlyRefuse := by
  intro h
  have := h.1 [cyPol] cyS cyA cyIt (.rowsAtMost 5) rfl rfl (by decide) (by decide)
    (by decide) (by decide) (Or.inl rfl) (by decide) (by decide) (by decide)
  rw [cy_after, cy_before] at this
  rcases this with e | e <;> cases e

end Machine.Proofs.Laws

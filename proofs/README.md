# Proofs — sentences about Softland's machinery, held by Lean

This tree is the Lean of a larger work. The work, its parts and its rules are
in [WORK.md](WORK.md): read that page first.

This tree states sentences about every history of a machine and proves them in
Lean 4. A sentence is a theorem; its plain words are the theorem's docstring,
and that docstring is its one home.

**Whose sentences these are.** A session's. They were written on 10 December
2026, before the product's own statements were set down and agreed with Sid.
They are mathematics about forms that the store has today (a record that only
grows, lanes, a read through a stack, lending) and one sketch. They are not
the product's statements, and no theorem here says what Softland must do.

## State

Compiled on 10 December 2026 with Lean v4.36.0: `lake build` ends without an
error. Asked with `#print axioms`, no main theorem rests on anything beyond
Lean's three standard axioms (`propext`, `Classical.choice`, `Quot.sound`),
and none holds a `sorry`.

## Run it

From this folder, with `lake` on the path:

```sh
lake build
```

The first run fetches the Lean version that `lean-toolchain` names. Nothing
else is fetched: this part uses no library. A build that ends without an
error is the proof; a failing proof is an error with its file and line.

## What is here

| File | What it holds |
|---|---|
| [Softland/Machine.lean](Softland/Machine.lean) | The machine (states, acts, one step, which acts are from inside), and the kinds of sentence: never, can, can always. That "can always" is "never never"; that a lockout needs a step that cannot be undone; that every "never" has an invariant as its reason; what more acts from inside can and cannot break. |
| [Softland/Building.lean](Softland/Building.lean) | "Built from" as a closure. Adoption widens nothing. |
| [Softland/SharedLane.lean](Softland/SharedLane.lean) | The first model, one shared lane: the wall, the mend that falls back behind it, and the rule that closes it. A sketch, not the store. |
| [Softland/Overlay.lean](Softland/Overlay.lean) | A read through a stack of lanes: order matters, a repeat does not, and a far change shows only where the nearer lanes are silent. |
| [Softland/Standing.lean](Softland/Standing.lean) | Standing as the smallest set: it ties back, what is lent falls with its lender, lends in a circle stand nowhere. |
| [Softland/Lanes.lean](Softland/Lanes.lean) | Acts in two lanes commute when each gate reads its own lane; a gate that reads another lane's present does not come out the same in every order. |

## What is not here

- **The product's statements.** No page holds them yet, with the source and
  the weight of each. Until one does, nothing here can be read as "Softland
  must".
- **The store's own rules as a model.** `SharedLane` has no permission ids, no
  lending and no yes for one act. The rules to model are gathered, with file
  and line, in [pages/gate-standing-rules.md](pages/gate-standing-rules.md).
- **The tie to Mathlib's objects** (double complement, closure operator, least
  fixed point). It needs Mathlib as a dependency, which is several GB under
  `.lake`.
- **The ask road** between layers, and the outside as a party.
- **The comparison with the store**: the run-again fixture's acts through the
  model, verdict for verdict.

## What these proofs do not say

A theorem here is about the machine written here. That the store does what
the machine does is shown only by running both on the same acts. What the
machine leans on from outside (who may send in the system's name, that a
`:who` is who it says) enters as the definition of "from inside", and is an
assumption each time.

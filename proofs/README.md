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
error, and `lake build m0` builds the program that runs M0. Asked with
`#print axioms`, no main theorem rests on anything beyond Lean's three
standard axioms (`propext`, `Classical.choice`, `Quot.sound`), and none holds
a `sorry`. The builders of RUN 1 report the same of `Theory.lean` and of
`M0/`.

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
| [Softland/Theory.lean](Softland/Theory.lean) | RUN 1, provisional. The questions that any design answers (`Design`), and 65 sentences about a design, each naming the statements it rests on. Four small consequences are proved; the `SharedLane` sketch is filled in as a design. |
| [Softland/M0/](Softland/M0/) | RUN 1. M0: the store's gate at `src-store` commit `f12eebfb` as a machine that can be run (`Basic`, `Gate`, `Read`, `Machine`), its small world (`World`), M0 as a `Design` with the theorems about it (`Design`), a compiled check for each sentence (`Forms`), and the program `m0` (`Main`, `Text`). What it holds and leaves out: [pages/m0.md](pages/m0.md). |
| [Softland/Search.lean](Softland/Search.lean) | A bounded search over any machine that can be run: the states within a depth, the shortest history to a state, a state from which a goal is not reached. |
| [compare/](compare/) | Not Lean: the harness that puts the same acts through the gate's own Clojure and through M0. `compare/run replay <history>` shows one history on both. |

## What is not here

- **Agreed statements.** [pages/3-statements.md](pages/3-statements.md) holds
  drafts, each with its source and a proposed weight. Until Sid has set them,
  nothing here can be read as "Softland must", and `Theory.lean` is
  provisional: it is derived again from what he sets.
- **A design that holds the statements.** M0 is the store as built, and it
  breaks many of the sentences
  ([pages/6-m0-against-the-forms.md](pages/6-m0-against-the-forms.md)). No
  mend has been designed.
- **Proofs of what stands.** Most sentences that stand on M0 stand up to a
  depth of search, not by proof.
- **The tie to Mathlib's objects** (double complement, closure operator, least
  fixed point). It needs Mathlib as a dependency, which is several GB under
  `.lake`.
- **The ask road** between layers, and the outside as a party.
- **The parts of the gate that M0 leaves out** ([pages/m0.md](pages/m0.md),
  section 5), and reads beyond who may see a lane.

## What these proofs do not say

A theorem here is about the machine written here. That the store does what
the machine does is shown only by running both on the same acts. What the
machine leans on from outside (who may send in the system's name, that a
`:who` is who it says) enters as the definition of "from inside", and is an
assumption each time.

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

Compiled on 11 December 2026 with Lean v4.36.0: `lake build` ends without an
error, and `lake build m0` and `lake build m1` build the programs that run M0
and M1. Asked with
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
| [Softland/Theory.lean](Softland/Theory.lean) | RUN 2. The questions that any design answers (`Design`), and 76 sentences about a design, each naming the statements it rests on at their versions: 72 gathered in `Holds`, 2 in `Deploy`, and the ten walks in `Runs`. Derived from the statements as Sid set them on 11 December 2026. A few consequences are proved for every design (`one_alone_cannot` among them). |
| [Softland/M0/](Softland/M0/) | RUN 1. M0: the store's gate at `src-store` commit `f12eebfb` as a machine that can be run (`Basic`, `Gate`, `Read`, `Machine`), its small world (`World`), M0 as a `Design` with the theorems about it (`Design`), a compiled check for each sentence (`Forms`), and the program `m0` (`Main`, `Text`). What it holds and leaves out: [pages/m0.md](pages/m0.md). |
| [Softland/M1/](Softland/M1/) | RUN 2. M1, the first mend, at **d5** ([pages/m1.md](pages/m1.md)): a machine that can be run (each act with an id, sent once), filled into `Design`; the ten walks as histories, with `Runs`, `Deploy` and `OwnIsOnesOwn` proved; small worlds and a compiled check for each sentence; the program `m1` (`lake build m1`; `m1 walks`, `m1 check NAME`, `m1 world WORLD`, `m1 pairs WORLD`, `m1 all`). On d5 the search breaks no sentence of the theory as it stands; sentence by sentence: [pages/6-m1-against-the-theory.md](pages/6-m1-against-the-theory.md); the runs are under [pages/m1-runs/](pages/m1-runs/). Proved for every history, under `Softland/M1/Proofs/`: the seven sentences that rest on the shape of the step and on no rule of who may what ([pages/7-m1-proofs.md](pages/7-m1-proofs.md)), with the lemmas that later proofs stand on; the rest wait for Sid's word on packet B. `Scratch.lean` there is a builder's scratch file, imported by nothing. |
| [Softland/Search.lean](Softland/Search.lean) | A bounded search over any machine that can be run: the states within a depth, the shortest history to a state, a state from which a goal is not reached. |
| [compare/](compare/) | Not Lean: the harness that puts the same acts through the gate's own Clojure and through M0. `compare/run replay <history>` shows one history on both. |

## What is not here

- **A design that holds the statements.** Sid set the statements on
  11 December 2026 ([pages/3-statements.md](pages/3-statements.md)), and
  `Theory.lean` is derived from them. M0, the store as built, breaks 42 of
  the 76 sentences
  ([pages/6-m0-against-the-theory.md](pages/6-m0-against-the-theory.md)). M1,
  a mend, is built at d5 and runs every walk; its search in small worlds
  breaks no sentence, and 8 of the 72 are proved of it for every history.
  The other 64 stand in the search and by argument, and their proofs wait
  for Sid's word on the choices ([pages/packets/B.md](pages/packets/B.md)).
  So M1 is a design on trial, not yet a design that holds the statements.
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

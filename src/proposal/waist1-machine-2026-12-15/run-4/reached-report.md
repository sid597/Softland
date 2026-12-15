# Stage 1: a reached state (`proofs/Machine/Reached.lean`)

Opus 5.5, 15 December 2026, on the mended core `e0e387c0`. Judge, from `proofs/`: `timeout 900 lake build Machine.Reached` gives "Build completed successfully (9 jobs)", with no warning, no `sorry` and no `native_decide`. Imports: `Machine.Core` and `Machine.LawsDefs` only.

**The definition.** `Reached t s`: for any table `t`, `s` is the state of a line of a `Whole` (the base and its lanes run together, laws 3 and 4). The run starts from what a deploy writes (`Deploy`, law 23: `State.base3` with `Deploy.ok`: well begun, the owner state meets laws 17 and 18, each owner has signed in and holds a key, keys go only to persons who have signed in, nothing is held by an agent), with each lane an empty line. It goes on by any history of arrivals in which every act at a lane finds its base point in the base's record as it then stands (law 5, `Whole.pointsExist`). A lane reads the base's record at each point (law 3). The base judges at its own position (law 7). A draft lane (law 55) is a lane that an agent made, standing on a lend the base took, and needs no case of its own. The line forms, which statements about the next act use, are `ReachedBase t b l` and `ReachedLane t b l`, with `b` the base's record that the next act reads.

**How run 3's five fold into it** (this is in the file's comment):
- `reachedLane` started from any well-begun state, so its start could hold things no history starts (K314). Here a lane starts empty: `{}` is well begun and has no "open".
- `run .v3 b₀ {} h` (A_Record:134) is the form of the statement `aLaneRunsUnderItsBaseRecord` (stated, not proved): under law 5, a reached lane is `run t b {} h` with the base's newest record. This also gives the lane half of `ReachedState` and, with `s₀ = {}`, `reachedLane`.
- `ReachedState` (its base half), `placedStart` and `BaseStart`: the deploy's state is placed, as checked by guards on the example deploy. `BaseStart` is kept as `policyPlaced`. Soundness becomes an invariant instead of a hypothesis.

A deploy may name several owners, so that `aBase3` counts as one. I assumed, and did not prove, that one first owner reaches the same states by owner acts.

**Invariants**, each a `Prop` over `t`, claimed for `Table.v3` and `Table.v5`, each naming its law:
- Stated, not proved: `aLaneRunsUnderItsBaseRecord` (laws 3, 5); `ownershipsSitOnTheFixedPath` (laws 17, 34; run 3's `NoOwnPart`); `everyItemHasItsShape` (§7, §11, law 25; `shaped_reached`, now of the base too); `theBaseStaysPlacedAndSound` (laws 3, 7, 22, 56; `inv_runBase`); `aPersonHoldsOneOwnership` (law 18, K256); `everyReachedStateIsWellMade` (D's `aWellMadeStateStaysWellMade`, of reached states). None is short: each needs run 3's step lemmas in `Proofs/`, which this file may not import. They go to stage 3 (`3-contract.md`).
- Proved: `Deploy.reachedBase`, `Deploy.reached`, `Deploy.reachedEmptyLane` (the first states are reached under every table), and `example`s that `{}` and `d1.state` are `Reached t`.

**Not empty.** `#guard`s pass under `.v3` and `.v5`, with ids written as `.v5` makes them: the empty line; a lane person 1 makes plus one row (both taken, one owner, one row); the base after person 4's first key (taken, newest point holds `(4, 44)`); a draft (the base takes a maker right for person 4, "agent 9 is hers" and her lend of it to agent 9, three points; agent 9's making, stamped at point 3, is taken with person 4 its one owner). Each of these reached states is `wellMade`.

**Checked in Lean in scratch** (`proofs/.lake/scratch/reached/Check.lean`, `lake env lean`): without the lend the agent's making is refused (`.policy`); a making stamped at point 4, which the base does not hold, fails `pointsExist`; a deploy whose owner has no key, or that gives one person two seats, is not `ok`.

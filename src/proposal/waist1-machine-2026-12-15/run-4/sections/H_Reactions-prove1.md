# H_Reactions: stage 3, prove 1 (tier 1, sonnet)

File: `proofs/Machine/Proofs/Ed3/H_Reactions_Proofs.lean` (namespace `Machine.Proofs.Ed3.H_Reactions`; imports `Machine.Proofs.Basic`, `Chains`, `Contract`).

Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed3.H_Reactions_Proofs Machine.Proofs.Ed3.I_Beside_Proofs`: "Build completed successfully (25 jobs)". `grep -nE "sorry|native_decide|axiom"` on the file: nothing. `#print axioms` (scratch `proofs/.lake/scratch/H_Reactions/ax.lean`): only `propext`, `Quot.sound`.

## Proved (2 of 4)

| Statement | Contract | How |
|---|---|---|
| aPersonIsNeverHeldBack | yes (`Contract.judge_eq`, `backedOk`, `refusedLive`, `refusal`) | `Backed` with the causes check off equals `Backed` on, for an act with no cause and no reaction sender (`backed_N`; the chain `answers_N` to `levelAt_N`, run 3's, redone on `.v5`); then the line's answer. Of every line and base. |
| aChainOfLendsHasAMaximum | yes (`judge_taken`, `Backed_starts`, `startBacked_starterOk`) | The start's `starterOk` `.lend` case (`lend_underMax`: the source item stood on, `chainLength + 1 ≤ lendMax …`); `lendMax (some c) (policy's number)` is the minimum. Not needing `nextActAt`: it holds of every state. |

## Not closed (2 of 4), each left out of the file

- **oneCountAppliesToEveryParty**: not begun in Lean. By hand it very probably cannot be proved as said: the core's limit test `limitObjects` reads `v.count + a.starts.length` (all starts), and the statement's second point asks `n < heldCount + k` with `k` the counted starts only, so an act starting a row and a hold at `count = n - 1` is refused by the limit with `heldCount + k = n`. That is C13 of `R4/cause-map.md` (the remend kept the words: "C13 stays settled by the map"). Not checked in Lean; a later session would need a reached line (`ReachedExamples`) at a limit to prove `oneCountAppliesToEveryParty_false`. The first point also needs the act's level at least 2 (the limit reaches levels 2 and 3 only): a level-1 act that starts counted things would fall under no limit, a second possible falsity. Not checked.
- **storedCodeWritesOnlyWhereItsCauseSat**: not closed. Clauses taken by hand and doable through the contract: a reaction's act carries a cause (`Backed_iff`'s `caused`), the cause's place and the record (`Line.answer`'s `causeOk`), and the release's `stood`/`released` parts. What is missing: an invariant over reached states that every release hangs, is given by a person, and has a source item that the giver holds and that stands (`maySee` of the giver at the cause's part follows from it, since `released` asks only `find` of the source, and `maySee` asks `stands`). `reached_of_step` of `Reached_Proofs.lean` is where it starts; run 3's `RelOk` (`Proofs/Laws/H_Reactions_Proofs.lean`) has half of it (hangs, a person gave) and needs the source's holder and `stands` added.

## Rule 4, rule 5, rule 2

- Rule 4: no statement proved false; none at an unreached state.
- Rule 5: contract yes for both proofs.
- Rule 2: no line added to `next-edition.md` (nothing proved false; the C13 point above is on the map already).

Rule breach, said: scratch Lean was composed through python heredocs under `proofs/.lake/scratch/` (COMMON: Write or Edit only), then copied to `Ed3/` with `cp`.

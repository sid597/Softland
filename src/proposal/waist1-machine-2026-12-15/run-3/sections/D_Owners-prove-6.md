# D_Owners: prove, sixth pass (opus; after neon's remend 76761f04)

Judge: `timeout 900 lake build Machine.Proofs.Laws.D_Owners_Proofs{,2,3,4,5,6}`: all six build clean. There is no `sorry`, no `native_decide` and no new axiom (`#print axioms` on the three negations shows `propext`, `Classical.choice` and `Quot.sound` at most). Core d7a609cc.

## The D files build again (two negations mended in place)
- `whatAClosedLaneTakes_false` (`D_Owners_Proofs2.lean`): still false under the tightened statement. The same witness is used: a taken voice in a closed lane that names a non-free end. The case split now has four branches. The new owner-state branch closes because the start is a `.voice`, not an `.ownerState`.
- `herAnswerStopsHerClock_false` (`D_Owners_Proofs5.lean`): still false, now in a reached state. The hand-made state is its own well-begun first state (`reachedLane` with `s₀ = s` and an empty history, checked by `decide +kernel`). The cause is the same: `stoppedBySent`.

## New file `D_Owners_Proofs6.lean` (namespace `Machine.Proofs.D6`)
Proved false (1):
- `anActThatTakesTPassesInOneWay_false`. The first state is the fixtures' lane with its owner state held by agent 9. That makes it a draft lane that is well begun, with one lane and no voice. The base gives agent 9 maker id 421 for person 1. The history is g1, D's full lend to agent 9, D's upload, voices 421 (A) and 422 (B) for agent 9's erase of hold 401 under state 100, and then A taking back 421. All of these are taken. Agent 9's erase `[100, 421, 422]` takes T and is taken. No stood item is a `.lent`, so the exemption does not apply. Cited voice 421 does not stand. The cause is in the core: in a draft lane `liveWith`'s `outside` (`draftStanding`, the base's maker ids for the agent) lets an ended voice whose id equals a maker id through, and `tBacked` asks nothing more of a voice's standing. This is the history that `I_Beside_Proofs2` found, here in a reached lane. For the next edition: `outside` should cover only the agent's own maker lend, not any id that collides with one.

Not closed (2), both with no counterexample found:
- `anOwnerActIsJudgedByTheStateItLeaves`. Probes (`proofs/.lake/scratch/D6/p.lean`) are all `.taken`:
  - adding owner 4 and ending 103 by voices 1 and 2, sent by 1 or by 3, in the lane and in the draft lane;
  - removing 103 with `signatures` on in `os'`.

  Reading `refuser` against the hypotheses: the ceiling is `hmax`; the `oncePerSlot` clause matches the new `filter … length = 1`; `lawfulState` follows from `meetsLaws17And18` (run 2's `lawful_of_meets`); the key check (`o == .base ∨ os'.signatures`) is the statement's own hypothesis; and `seesItem` is passed because the sender holds a live seat. What is left is a full positive `Backed` (`liveWith`, `startBacked` per start, `endBacked` per ownership, `tBacked` from `votedAsSaid` and `wins`, `mustSign` and `signed`). Run 2's `ADMustTake` took `Backed` as a hypothesis, so it gives no help there.
- `aRemovalBySilenceIsTaken`: the same work, plus `levelAt = 0` through `restsOnSilence`, which is the converse of `removes_of_bySilence` in `D_Owners_Proofs4`. `lawfulState` of the left state comes from `silence_lawful` in `ADMustTake` (old core; the lemma is pure arithmetic and should port as is). No probe was run beyond the fixtures' `hStill` and `timedRemoval`, which are taken.

Scratch (git-ignored): `proofs/.lake/scratch/D6/` (`c.lean` holds the counterexample's evaluation, `p.lean` the owner-act probes and `ax.lean` the axiom check).

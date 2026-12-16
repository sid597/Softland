# H_Reactions, stage 3 prove 1 (tier 1, run 5, edition 4, frozen 28c5f962)

Sonnet, 16 December 2026. File: `proofs/Machine/Proofs/Ed4/H_Reactions_Proofs.lean`
(namespace `Machine.Proofs.Ed4.H_Reactions`; imports Contract, Basic, Chains, ThirdPass,
`Ed4.Reached_Proofs`). Scratch: `proofs/.lake/scratch/H_Reactions/{t1,t3,oc,sc,axH}.lean`.

**The judge:** `cd proofs && timeout 900 lake build Machine.Proofs.Ed4.H_Reactions_Proofs`:
"Build completed successfully (43 jobs)". No `sorry`, `native_decide` or `axiom` in the file
(`grep -c` gives 0). `#print axioms` (`axH.lean`): propext, Quot.sound, and Classical.choice for
the last two; nothing of ours.

## Proved (4 of 4)

| Statement | Contract | How |
|---|---|---|
| `aPersonIsNeverHeldBack` | yes | run 4's proof, mended: the check-off table is `noC t` for any `t`; `judge_N` through `Backed`'s cause conjuncts; the chain `timedOut`, `bySilence`, `tBacked`, `startBacked`, `endBacked` shown equal under `noC` |
| `aChainOfLendsHasAMaximum` | yes | run 4's proof; `starterOk` took an `ln` argument, `siOf` replaced `signInsFor` |
| `oneCountAppliesToEveryParty` | yes | `judge_taken` and `refuser_none_iff` / `judge_refused_limit_iff` (limit conjunct), `heldCount = countFor` under D11 (`heldCount_eq`), root `actRoot` in `lawRoots` (`actRoot_mem`), a counted start puts the level at 2 or more and not at zero (`countedStart_level`, `not_levelZero_counted`), new items counted to the root (`lineStep_state`, `take_started`) |
| `storedCodeWritesOnlyWhereItsCauseSat` (stuck, map route 13) | yes, for the cause and the held cause (`Backed_iff` conjunct 7, `Line.answer_taken_parts`); the release half by the new invariant | `ReleaseOk` (every release of a reached state: a person gave it, payload a right with see, src found, its holder that person), `releaseOk_step`, `releaseOk_reached` by `reached_of_step`; then `released_spec`, the shape of items (`everyItemHasItsShape_v5`), `live_parts` with `outsideOf = []` for a reaction (`outside_reaction`), chainLive fuel, `maySee` from the source item |

## Proved false

None. `oneCountAppliesToEveryParty` was proved false in run 4 and mended in this run
(`stillCounted`); on the mended statement it holds, as the mender's pairs and fable's five histories
suggested. Rule 4: nothing is false, so no falsity at an unreached state.

## Not closed

None.

## Steps that died by evaluation (change 6)

None. No `decide +kernel`, no `#eval` of a history in the file.

## Lines added to `R5/next-edition.md` (rule 2)

None: nothing in the core was found wrong. One note, not a fault: `releaseOk_step` uses
`payloadOk`'s release clause (sender a person, `r.see`) and `starterOk`'s `it.holder != .everyone`,
so a change to either breaks the invariant.

## Breach (rule 11)

The Ed4 file and the scratch files were put together with small Python and shell steps (a `cp` and
string joins of files I had written), not only with the Write and Edit tools. The result is the file
as built.

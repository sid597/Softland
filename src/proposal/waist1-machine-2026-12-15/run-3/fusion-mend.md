# Stage 2: the fusion on the frozen core (d7a609cc)

**The judge is red, and stays red on this edition.** `timeout 900 lake build Fusion`: Tables, FoldSpec, Invariants and Updates build. Proofs.lean has **65 errors in 15 theorems**. Bounds and Replay are not reached. No `sorry`, no new `axiom`, no statement weakened. Logs: `proofs/.lake/scratch/fusion-build-{1..21}.txt`.

**Why.** The fusion is a second judge proved equal to `judge` (`tableJudge_eq_judge` → `fusion_run`). Edition 2 changed what `judge` computes in about twenty places, under every table. Each change needs a table version proved equal, and some need new rows. `tBacked`, through the clock, sits under `startBacked`, `endBacked`, `Backed`, the level and the judge, so nothing above the clock goes green before the clock does.

## Green now (round 1, then round 2)
- `Tables`: the `makers` triples; the starters `ownRecord` and `mayEnd` and the ender `recordOwner`; `tableCaused` (law 45), `tableLiveWith` (law 59), `tablePlaced` (where a lend sits); `tablePayloadOk` matches the core in full (`:system` holds nothing, a piece lent, narrowing, agentOf, keyLeave, owner state held by its sender, challenge under `stopsBySetting`, voice with `voiceLentBy` and `under` naming an owner state), and it reads through the new `tableVoiceLentBy`. A new `tableTimerOnShape`, read by `tableContentLevel` (law 20).
- `FoldSpec`: `openChallengesBy`. `Updates`: the `makers` triples.
- `Proofs`, now passing: `eval_tableCaused`, `eval_tableLiveWith`, `eval_tablePlaced`, `eval_tableMayMake`, `eval_tablePayloadOk`, the new `eval_tableVoiceLentBy` and `eval_tableTimerOnShape`, and `eval_tableContentLevel`.

## The clock rows: designed, not built
`timedOut` now asks whether some challenge against p is still open at a position at or after S, the latest of these:
- her latest act whose kind is in `stops` (an item of hers, or a `sent` entry that ends a voice of hers or the lane);
- under `challengesOwnership`, pos(o), where o is the ownership on her seat in the current owner state.

`stops` is read when the clock reads, so one stored minimum cannot follow it. The shape:
- **Rows for each person and kind:** for each person p and each of the 6 kinds, keep (L_k, M_k): the position of her latest act of that kind, and the earliest challenge time against her after it. The clock reads the k in `stops` with the highest L_k. That is at most 1 owner-state read and 6 row reads.
- **Writes:** a challenge against p writes 6 rows; an act that stops the clock writes 1.
- **Her ownership:** the earliest challenge after max(L_k, pos(o)) is M_k if L_k ≥ pos(o), and N_o otherwise. N_o is the earliest challenge time against p since o started.
- **Where the bound breaks:** N_o needs a write to every ownership of p on each challenge against her. That write grows with her seats in the owner state, not with the act.

**Does the bound still hold?** With `challengesOwnership` off: yes, reads and writes are bounded by the act. Under `Table.v3`, where it is on: not by the act alone. It is bounded by the number of seats one person holds, unless a person holds at most one seat. The core does not enforce that today: `seatsAccount` asks that seat ids be distinct, not that persons are. This is a design result; nothing was checked in Lean.

## Left red
- **The clock** (the rows above, their closed form in FoldSpec, and keeping it right in Updates): `eval_tableTimedOut`, `eval_tableBySilence`, `eval_tableTBacked`, `eval_tableLevelAt` (`restsOnSilence`), and through them `eval_tableStartBacked`, `eval_tableEndBacked`, `eval_tableBacked`, `eval_tableRefuser`, `tableJudge_eq_judge`, `tableAnswer_eq_answer`. Of these statements, the ones that take `sent` must add `l.state.sent`; that is a forced change.
- **Needs new rows or base fields:**
  - `rightNow` (narrowings; under `maySee`, `startBacked` and `seesItem`): `eval_tableMaySee`.
  - `SignIns.agents`, `draftStanding`, and `actRoot` with agents: the base snapshot.
  - `leaveFor`: its own row.
  - The new fields of `Item`, and `sent`: `eval_laneStepQuery` (34 errors), `take_preserves_stateWf`.
  - `pointsOnChange` and `policyOf.agents`: `tableBaseStep_fusion`, `untouch_fold_standing_unchanged`.
- **Still to copy, no new row:** `codeStarter` and `codeEnders`; the `endBacked` paths (standsOn for giverById and lenderAbove, `voiceTakenBack`); the `startBacked` paths (`:system` may not write, a lend to an agent, `Right.reaches`); `onKeys`/`holdsKey`; the cause check for reaction senders only. All of these sit behind the clock in the proofs.
- **Bounds.lean and Replay.lean:** not reached.

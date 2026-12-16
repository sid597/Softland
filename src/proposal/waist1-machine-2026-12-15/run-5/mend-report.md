# Run 5, stage 1: the mend of edition 4 (opus, 18:13 to 18:46 IST)

**The judge is clean.** From `proofs/`: `timeout 900 lake build Machine.Core Machine.LawsDefs Machine.Reached Machine.NextAct Machine.Pairs Machine.Edition2Pairs Machine.Edition3Pairs Machine.LawsPairs` gave "Build completed successfully (71 jobs)" at 18:40:36. The only `info` lines are `Edition3Pairs.lean:1479, 1490`, the two `#check_failure` of K270 and K271's shapes, which the map leaves out. `lake env lean Machine/Edition4Pairs.lean` printed nothing: **40 of 40 guards pass** (red first's 32 and the 8 the mend added). Nothing staged or committed.

## Recorded
- **Rule 1.** 14 of the map's 15 causes are closed: D1 to D14. D15 is not closed: it was not started, because the time and rounds went to D1 to D14 and the older guards (`next-edition.md`).
- **Change 8.** The act's new fields: `Sender.deploy : Bool := false`, laws 23 and 31 (D1), which `Act.sent` clears; `Act.basedOn : List (Id × Nat) := []`, law 39 (D5). `Body.row` loses its based-on argument.

## The causes
| Cause | Closed | Guards it turns (`Edition4Pairs` unless named) | `_false` it is meant to turn |
|---|---|---|---|
| D1 first acts | yes | roadB0 to roadB5 (14); `Reached.lean`'s edition 4 guards | none (it changes the first case of every invariant) |
| D2 which line | yes | roadB0; the K332 guard in `ReachedExamples` | none |
| D3 the writer of an agent's bytes | yes | k318 | none (it unblocks `aHoldIsMadeOnlyByUploading`) |
| D4 a voice in a closed lane | yes | k341, k321 | none (K341 is restated on it) |
| D5 `:based-on` | yes | k348 | none |
| D6 everyone | yes | line7 | none |
| D7 use | yes | coverUsed, d7Voice | none (K339 is restated on it) |
| D8 two kinds | yes | none of its own | none |
| D9 content | yes | none of its own | none (it closes the core's half of K343) |
| D10 the base's own point | yes | d10 | none (it unblocks `aTakenWriteIsWithinTheLimitInForce`) |
| D11 what a limit counts | yes | k334, k340 | `theCodeHoldsNoLifetimeTotal_false`, `oneCountAppliesToEveryParty_false` |
| D12 who reads a receipt | yes | d12 | the two `_false` of `nonInterference` and `nonInterferenceForNamesNotHidden` (K336) |
| D13 what she may name | yes | k338 | the `_false` of `aVerdictReadsHerStandingOnlyFromTheIdsItNames` (K338) |
| D14 her clock | yes | d14 | none |
| D15 shared definitions | **no** | `k275Red`/`k275Twin` (`Edition3Pairs.lean:313`) do not turn | none |

**The runner's two points.**
- For a cause red first left without a guard, I wrote the guard first (`proofs/.lake/scratch/mend5/Guards.lean`, run on edition 3 at 18:18): K336 became d12, K349 d14, K344 d10. Each red was false there and each twin true. The K332 guard (`Reached.lean`, a making act with a lane-0 id at lane 5 is refused `.code`) was **not** seen failing on edition 3: the shapes it needs (`LineOf`, `Code.baseLane`) did not exist there.
- Two faults of `Table.v5`, both under D7 (`usedBy`, `Core.lean:2516`), each with a guard: a voice is now used up by the act it lets through (`d7VoiceRed`), and a cover of one exact act lets that act through once (`coverUsedRed`).

## The base's first acts, as the core now judges them
`Reached.lean` `firstActs`, from `Whole.empty`. All six are taken under `.v3` and `.v5`. Then ways = [7], keys = [(1, 11)], signedIn = [1, 4], and `:system` holds no item.
1. **Her first key, 11.** Person 1, deploy outcome, unsigned. Laws 23, 32, 56: the lock is open, there is no first owner yet, and it is her `firstKey`.
2. **Her seat and the base's first owner state.** Person 1, deploy, signed with key 11. Laws 16, 23, 32: `firstSeat`, and law 16's exception for the first owner while the lock is open.
3. **Her voice for act 4.** Person 1, deploy, signed. Laws 32, 53.
4. **Sign-in way 7, on that voice.** Person 1, deploy. Laws 22, 52. The lock then closes, because a way has been started.
5. and 6. **The two vault entries, for persons 1 and 4.** Sent by `:system`, the door, through way 7. Law 23.

## What the judge now reads that it did not
- **`State`:** `line : LineOf := .notSaid`, law 54 (D2). `LineOf` is `notSaid | base | lane n`; not said reads as edition 3 did.
- **`Act`:** `basedOn`, and `Sender.deploy`, as in Change 8 above.
- **`Policy`:** `lanesPace : Option Nat := none` and `distances : Option (Nat × Nat × Nat) := none`, laws 55 and 58 (D8). The judge's policy also carries the deploy's lock through `Policy.atDeploy` (laws 16, 23), read from the state.
- **`SignIns`:** `deployOpen : Bool := false` and `firstOwner : Option Party := none`, laws 23 and 56 (D1). Filled by `atDeploy` from the state; nothing new is stored.
- **`Code`:** `baseLane : Nat := 0`, law 54 (D2).
- **`Item`:** no new field.
- **`Table`:** no new field. `Table.v3`, and with it `.v5`, now has voice and narrowing at `.is 0` (law 20, D4), entries for `lanesPace` and `doorDistances` (D8), and `countHeld := true` (law 51, D11).
- **New constructors:** `Party.everyone` (law 24, D6); `Kind.lanesPace` and `Kind.doorDistances`, with `Body.distances` (D8). `Lvl.named` is gone (law 20, D4).

## Contract lemmas restated (names kept; statements follow the core)
- **Restated lemmas (8):** `liveWith_iff`, `startBacked_eq`, `startBacked_iff` (six conjuncts), `starterOk_winning`, `Backed_iff` (ten conjuncts), `refusedLive_eq_false_iff`, `judge_taken_backed`, `take_ended`.
- **Definitions they unfold, restated with the core:** `starterOk`, `namingOk` (gains `si`, `ln`), `codeObjects`, `limitObjects`, `polOf`, `siOf`, `refusedLive`, `backedOk`.
- **Proofs that stay red (6):** `startBacked_payloadOk`, `startBacked_starterOk`, `Backed_starts`, `Backed_ends`, `Backed_signed_in`, `judge_congr_base`. Checked by `lake env lean Machine/Contract.lean` at 18:43.

## Older guards changed, and the law that turned each (25 sites)
- **`Pairs.lean`:** 484 (`.live`, law 59, D13); 527 (`T`, law 51, D11); 1446, 1478 and 1485 (law 20, D4).
- **`Edition2Pairs`:** `f030Twin`, law 20. **`Edition3Pairs`:** `k293cRed` and `readNeon12Red`, law 20.
- **`LawsPairs/`:**
  - `J_Limits` hLife: law 51.
  - `B_Judging` ~24 and ~278, and `A_Record` ~406 and 412: law 5 (D10).
  - `E_Permissions` ~53 and `F_Identity` ~151: law 59 (D13).
  - `D_Owners` ~175, ~423 and ~759: law 20 (D4).
  - `G_PartsReading` 131, 134, ~146, 595, 604, 725 and 736: law 39 (D5). The act with another `:based-on` is the same act: same ids, and the exact cover takes it. Its fixture `eraseAndWrite` carries its `basedOn` on the act.

## Changes forced by the new types (no hypothesis or conclusion changed)
- **`Laws/`, 8 sites:** `G_PartsReading` 137, 204, 251 (`.row v d`) and 319 (`List (Id × Nat)`); `C_StoredCode` 190; `I_Beside` 36, 65, 98.
- **`LawsPairs/`, 18 sites:** `H_Reactions` 398, 429; `J_Limits` 360; `B_Judging` 33, 34, 283 (the `Sender` literal); `E_Permissions` 574; `G_PartsReading`: six `withBasedOn [(999, 0)]`, `other` (724), and the rows at 835, 846, 885.
- **Others:** `Edition2Pairs` 743, and `Edition4Pairs`' two proposed-shape lines (`emptyBase`, `roadB0Red`). None in `Statements.lean` or `Pairs.lean`.

## Left red, why, and what next
- **D15 was not done:** `State.rowsFor`, `Policy.sameFor`, a reached world, and NextAct's freeze. Next: its own mend, with `k275` as the guard.
- **The six contract proofs above.** The brief allows them to stay red; they are for the prover.
- **`Proofs/` was not built.** It may go red.
- **Costs:** the 13 `Whole.begin dX [5]` deploys of `LawsPairs/` no longer witness `ReachedWhole` (D1). Statements that stamp a base act at `b.length` themselves are left to their sessions (D10).
- **`Reached.lean`'s header comment** (lines 1 to 55) still describes the old deploy start.
- **Two readings of mine, to check:**
  - **D13:** `namesSee` lets an act name a voice it stands on. The map does not say this; without it, owners' acts on voices are refused.
  - **D14:** under `stopsBySetting`, an item is read by its holder only if the state began with it (`timedOut`, `Core.lean:1497`); taken acts are read by their sender in `sent`.
- Each of these is a line in `R5/next-edition.md`.

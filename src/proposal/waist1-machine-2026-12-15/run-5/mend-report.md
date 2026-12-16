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

## D15, a second session (opus, 18:47 to 18:56 IST)

**D15 is closed; the judge is clean.** From `proofs/`, the judge's `lake build` gave "Build completed successfully (71 jobs)" at 18:53:25. Its only `info` lines are `Edition3Pairs.lean:1492, 1503`, K270's and K271's `#check_failure`, 13 lines lower than before. `lake env lean Machine/Edition4Pairs.lean` printed nothing (exit 0): 40 of 40 guards pass. `k275Red`/`k275Twin` pass as restated. So rule 1 is now 15 of 15. Nothing staged or committed.

**What shows the turn.** `proofs/.lake/scratch/mend5/D15.lean` holds edition 3's `sameFor` and `rowsFor`, copied beside the new ones. Run with `lake env lean` at 18:53, it printed:
- K275's twin. For D's row `x255D`, with agent 9 kept as D's, edition 3 says `false` and edition 4 says `true`.
- K335's history. For agent 9's row `x255Run`, against a base that adds agent ⟨3, 9⟩, edition 3 says `false` and edition 4 says `true`.
- `k275Red` and `k275Twin` are both `true`.

**The four parts.**
1. **`State.rowsFor`** (`LawsDefs.lean`, K333, law 59) is now `State.rowsFor (s : State) (a : Act)`. It is C's `rowsNamed`, moved: the part's rows by a see right the act names. In `Laws/C_StoredCode.lean`, `rowsNamed s a := s.rowsFor a`; the name is kept, so C's statements read as before.
2. **`Policy.sameFor`** (K335, law 3) is now `Policy.sameFor (s : State) (a : Act) (x y : Policy)`. It is A's `sameByLaw3`, moved, with a `Decidable` instance. `Act.agentsNamed` and `Act.readsItsMakers` moved unchanged from `Laws/A_Record.lean` to `LawsDefs.lean` (namespace `Machine`). In A, `Policy.sameByLaw3 s a x y := Policy.sameFor s a x y`; the name is kept, so A's statement reads as before.
3. **A reached world** (`Reached.lean`, K331, laws 46 to 48). It has two new definitions:
   - `World.emptyLane n i`: the lane's empty line, no bytes.
   - `ReachedWorld t b fold w`: `w` is `World.run t b fold (World.emptyLane n i) h`, and its line is a reached lane line under `b`. Each act of `h` arrives at a reached lane line under `b`, at a judging point below `b.length`. This is the lane's half of `nextActAt`, said inline because `NextAct.lean` imports `Reached.lean`.

   No proof was written.
4. **`NextAct.lean`** (K330): a docstring only. It was already in the judge's build and on `COMMON.md`'s frozen list, and D10 had restated it.

**Changes forced by the new signatures.** No hypothesis or conclusion changed; the meaning moves through the definition, which is D15's point.
- **`Laws/B_Judging.lean` 58, 62** (`aTakenRowMeetsEveryRule`): `l.state.rowsFor a.sender.who a.place` became `l.state.rowsFor a`.
- **`LawsPairs/C_StoredCode.lean` 177, 180, 187, 190, 230**: a person and a part became the act judged (`row10`; `r3 501`; `row 521 (me 4) 5 372 9`).
- **`Edition3Pairs.lean` 60** (the instance's arguments), and `readNeon9Red`/`readNeon9Twin` (1385 to 1398), where the persons became a state and the act. Neither value changed. One pick here is mine: agent 1's write is read at `{}`, a lane not yet made, where law 55 lets the verdict read its lend.

**Guards turned, with their laws.**
- **`Edition3Pairs` `k275Red`/`k275Twin`** (313 to 328), law 3 at the sixth pass (K335).
  - Red: for agent 9's row, a policy that keeps agent 9 as D's is not the same as one that keeps it for nobody.
  - Twin: the same two policies *are* the same for D's own row, which names no agent. The old twin (another person's keys) is kept as a second conjunct.
- **`LawsPairs/C_StoredCode`, the `hM` guard (~457)**, law 59 (K333). It showed that the old `rowsFor` differed from the judge's rows. Now she may see the part, `rowsFor` is `none` and equals `rowsNamed`, the rule objects, and `viewOf`'s rows equal `rowsFor`'s.
- **`LawsPairs/G_PartsReading`, B2 (~752)**, law 59 (K333): `rulesQuiet … rowsFor` became `!rulesQuiet h2 w2 ((stOf h2).rowsFor w2)`.

**The contract.** `Contract.lean` imports only `Machine.Core`, and D15 changes nothing it unfolds, so no lemma was restated. `lake env lean Machine/Contract.lean` at 18:53 gives errors at the same six places as before (240, 246, 456, 462, 468, 815).

**`Proofs/`, not built.** These files name a changed definition and may go red:
- On `sameFor`'s side: `Ed3/A_Record_Proofs2`, `Ed3/A_Record_Proofs3`. Their `unfold Policy.sameByLaw3` now meets `Policy.sameFor`.
- On `rowsFor`'s side: `Ed3/B_Judging_Proofs2`, `Ed3/C_StoredCode_Proofs`, and under `Laws/`: `ADCode`, `ADRecord`, `B_Judging_Proofs`, `C_StoredCode_Proofs`, `C_StoredCode_Proofs2`, `EZWrite`, `G_PartsReading_Proofs3`, `G_PartsReading_Proofs4`.

**To read again.**
- `ReachedWorld` runs the world under one record, the final `b`, because `World.step` takes one. Each act's judging point is required to exist in `b`, but nothing proves that the world's line is the whole's lane line at each step (`R5/next-edition.md`).
- I_Beside's three statements are still said of every world. Saying them of a reached world is stage 3's work (the map, "The two roads").
- The mend's D15 line in `next-edition.md` is closed by this section (a line there says so).

## After the read (opus, max; a fresh session, 18:59 to 19:25 IST)

The breaks the two reads checked in Lean (fable: 4, by 5 guards; neon: 13, by 17 guards) came back once, each held against `proofs/LAWS.md` at its sixth pass before the core changed. Their guards and twins are in `Edition4Pairs.lean`, "After the read", keyed `read-fable-1` to `-4` and `read-neon-1` to `-12`, in two namespaces (`AfterRead.Fable`, `AfterRead.Neon`) that keep the readers' fixtures as written. Before the change (`lake env lean Machine/Edition4Pairs.lean`, 19:16): the 21 reds failed (5 fable, 16 neon); every twin and the 40 earlier guards passed. After it: the judge clean (below). Each item closed at the first try.

| Break | Cause | The change (`Core.lean`) | Law |
|---|---|---|---|
| fable R1, neon B9 | D7 | `usedBy`: a cover is used only by a start that writes (not a permission, not a narrowing) in an act the cover reaches (`r.reaches a`) | 24, 26, 29 |
| neon B10 (fable's H1) | D7 | `usedBy`: the rights above a used lend are read as narrowed (`rightNow`), not as given (`rightOn`) | 26, 29 |
| fable R2, neon B3 | D9, K347 | `payloadOk`: a row's holder is its sender | 23; the map's D9 |
| neon B1, B2 | D9 | `Start.forContent`: the placeholder only where the kind's holder is the sender's own; a holder the act names for someone is kept (`Kind.namesItsHolder`: a permission, narrowing, release, hand, ownership, key, leave, agent's record, vault entry, maker, hold) | 53 |
| fable R3, neon B11 | D13 | `namesSee` loses "any voice it stands on"; `judge` asks `namesHers` and the ends test only where the owners' voices do not pass the act (`tBacked`) | 59, 53 |
| fable R4, neon B6 (first), B7 | D6 | `Item.heldBy`: what everyone holds, a person holds; `stood` reads it, so agents, runs and stored reactions stand only on what they borrow | 25, 43, 44 |
| neon B6 (second) | D6 | `endBacked`'s `.giverById` and `Line.rightsSeenBy` read `Item.heldBy`: who gave from what everyone holds ends and sees what she gave | 28 |
| neon B8 | D6 | `startBacked`: everyone may hold a narrowing of its give; `Line.rightsSeenBy` shows the give to every person | 26, 28 |
| neon B4, B5 | D11 | `countFor`: a row counts while it is a live row of its cell (`liveRows`), not only while it is the latest | 39, 36, 43, 50 |
| neon B12 | D1, D2 | `startBacked`'s `.making` passes `ln` to `makes`; `openOf` answers `.unmade` for a lane line with no "open" | 23; the map's D1, D2 |

**Held wrong, in part (to the arbiter).**
- fable R2's third conjunct (the content of owner A's row held by `:system` differs from that of her row held by herself). Law 53 asks one content "whoever sends that act"; with a row's holder its sender (law 23, K347) an act whose row is `:system`'s is refused, so the content it shares is that of no act that can be taken. The other three conjuncts are kept (`readFable2Red`).
- fable R4's twin, first conjunct (the stored reactions that stand on the give to everyone are taken). Law 25: "Agents, runs and stored reactions only borrow"; law 43: a stored reaction counts against "the person at the root of its lend". A give to everyone is no lend, so the reading that refuses is kept (`readFable4Red`); fable's read names it as one of two.
- fable R1's twin, second conjunct (`ended == [coverId]` after the lend) states the break itself; its own comment says the lend ends nothing, which `readFable1LendTwin` keeps.
- neon B13 as written (`firstSeat` of an act's ids as sent): the judge gives `firstSeat` only `t.idsOf a`. The fault it points to is `LawsDefs.takesT`, not the core: left, a line in `next-edition.md`, and its own guard, `readNeon13TakesTRed` (that `takesT` says what the judge does), kept red as `#guard !` in the section's last part.

**Older guard changed.** `LawsPairs/I_Beside.lean:89` (`histI (os3 2)`): `R .backed` to `R .live`, law 59 (the map's D13: "a pair that expects `.backed` for an owner who names no ownership turns"): her voices are dead and she names no ownership, so D's hold is answered as one that is not there. No forced syntax. No new field of `State`, `Item`, `Policy`, `Act` or `Table`; two new definitions, `Item.heldBy` and `Kind.namesItsHolder`.

**Contract lemmas touched** (`Contract.lean` not edited; `lake env lean Machine/Contract.lean`, 19:19: errors at 208, 215, 405, 408, 769, 778): `startBacked_eq` (its `starterOk` text: `.making` with `ln`, everyone holding a narrowing), `endBacked_iff` (`enderOk`'s `.giverById` with `Item.heldBy`), `judge_eq` (`refusedLive` with `voiced`). Their definitions are to be restated to the core's text and the proofs go back to change 2's prover.

**The readers' scratch files again** (19:19). Fable's `Breaks.lean`: `r1LendRed`, `r1GiveRed`, `r3Red`, `r4Red` now pass; `r2Red`, `r1LendTwin`, `r4Twin` fail, each on the conjunct held wrong above. Neon's `FailingGuards.lean`: 16 of 17 pass; `readNeon5_d1_firstSeatRawIds` fails (B13).

**Recorded (rule 3; change 2).** Fable: 4 checked, 4 mended (two of them with a conjunct held wrong), 0 left. Neon: 13 checked, 12 mended, 1 not the core's and left (B13). The contract's session and the ten tries brought no break of the core to this return.

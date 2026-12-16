# G_PartsReading, run 5 stage 3, mend (on `Frozen: 28c5f962`)

Judge, from `proofs/`: `timeout 900 lake build Machine.Laws.G_PartsReading Machine.LawsPairs.G_PartsReading`
-> `Build completed successfully (19 jobs)`, exit 0 (log `proofs/.lake/scratch/G_PartsReading/build1.log`).
Before the mend the same build was clean too (the stage-1 D5 edit had already retyped `f` and the row payload),
with two unused `bo` variables left by D5. Scratch check of the histories: `proofs/.lake/scratch/G_PartsReading/try5.lean`.

## The statements (16 + 1 new)

| Statement | Row |
|---|---|
| aPartIsServedWholeToThoseWhoMaySeeIt | unchanged (law 57 cited by the table: parts sit in lanes; `∀ w : Party` now takes `.everyone`, which `maySee` and `seenByParty` read alike) |
| readersWithTheSameClearanceSeeTheSame | unchanged |
| aReadOfAPastPointNeedsSeeNow | unchanged (law 57: parts sit in lanes, words kept) |
| aReadThroughLayersServesOnlyWhatSheMaySee | unchanged; said of every stack: "at every hop of a read" speaks of the read of layers, which reads no state |
| aVerdictNeverReadsThroughLayers **S** | unchanged; second half said of every state: "a verdict never reads through them" speaks of every verdict |
| theLayersOfARead | unchanged; said of every row value: "put together at read" speaks of the read alone |
| aRowHasThreeStates | unchanged (D5's retyping of `Body.row` was stage 1's); parts 2-3 of every row value |
| replacesNamesARowOfItsCellAndNeedsSee | **changed, cause D6**: the right she stands on is `it.heldBy a.sender.who` (hers, or for a person everyone's), was `it.holder = a.sender.who`. False on edition 4 as it stood: person 4 on an owner's give to everyone names A1 and is taken (`G5`, `vs = [T,T,T,T]`, holder `.everyone`) |
| aStaleWriteIsRefusedByDefault | **changed, cause D6 (and D5)**: second half gains `a.sender.who ≠ .everyone` (a row sent as everyone on a give to everyone meets every other hypothesis and is refused `.backed`: `G5`, `rEv`); unused `bo` dropped |
| aWriteThatNamesNoRowIsTaken | **changed, cause D6 (and D5)**: as above, `a.sender.who ≠ .everyone`; unused `bo` dropped |
| withoutReplacesBothWritesAreKept | unchanged; first three of every row and rule (they read no state; "both writes are kept" speaks of any two writes). Pending L29 kept: no law or answer settles it |
| theCodeDoesNotCheckBasedOn | **changed, sixth pass law 39 + cause D5**: said of every act at a reached line, `judge (a.withBasedOn f) = judge a`; run 4's exclusion of acts standing on a voice or an exact-act cover is dropped (`:based-on` is now outside `contentOf`; D5's "must not open" is the law). Exact cover under another `:based-on`: taken (`G5`) |
| aReceiptIsReadByItsSenderAndTheOwners | **changed, cause D12 (law 40)**: one form for every sender (person, agent, run, stored reaction, everyone): the step appends one receipt `⟨idsOf a, v, judgingPoint, r⟩`, read by party `w` iff `w` is the sender, or the person the base keeps the sending agent for at the judging point, or a live owner; the same of persons by `seenBy`. Run 4's "not said: a stored reaction" is now said; the root (`r`) is law 43's and left existential |
| herReceiptCarriesThePointSheWasJudgedAt | unchanged (D12 keeps her own and her kept agent's receipts) |
| whatJudgesAWriterIsHersToLearn | unchanged: D10 makes the stamp the newest point `b.length - 1`; its `b.length ≤ base + 1` already says "judged at the newest point", and `hersToLearnAt` reads `b.at b.length`, clamped to the same |
| anActHasOnePlace | **comment changed, sixth pass law 57** ("one person's record", was "keys"); Lean unchanged |
| aReadGivesBasedOnBack | **new, law 39** ("kept on every act, and a read can give it back"): the judged next act's receipt, read by its sender, carries its `:based-on` (taken and refused, `G5`) |

## Pairs (`LawsPairs/G_PartsReading.lean`, namespace `G5`, all `Table.v5`, from `gD` by `Whole.run`, `ok` checked)

replacesNames: taken on the give to everyone; agent 9 on it refused `.live`. Write/stale: `rEv` refused `.backed` with the other
hypotheses checked by `#guard`; person 4 on G taken. BasedOn: exact cover taken under another `:based-on`; G taken, G2 refused
`.backed` whatever `:based-on`. Read back: taken and refused receipts carry `[(999, 3)]`. Receipts: person 4 lends write to
reaction 1, the reaction's row is taken; read by the reaction and owner 1, not by person 4, person 5 or everyone; without the
lend, refused, read the same.

## The section's false and stuck

- False: none (LawsCheck). Found false on edition 4 here before the mend: `replacesNamesARowOfItsCellAndNeedsSee` (D6), checked
  in Lean (`G5`); the map did not list it (D6's "three readers" were found by reading, map's "What was assumed").
- Stuck: `aVerdictNeverReadsThroughLayers`, the map's route: a congruence of the judge over `started ++ extra` (stuck tier);
  text unchanged.

## What the core still needs

Nothing new. `:based-on` read by a part's rule waits on the interpreters (already `R5/next-edition.md`, K274). Assumed, not
checked: that the hypotheses of `aStaleWriteIsRefusedByDefault`/`aWriteThatNamesNoRowIsTaken` still suffice under D7, D10, D13
beyond the guards (the Ed3 proofs were not rebuilt); `Machine/Proofs/Laws/EZBasedOn.lean`, `EZReading.lean` and the Ed3 G proofs
name the old forms of the two restated statements.

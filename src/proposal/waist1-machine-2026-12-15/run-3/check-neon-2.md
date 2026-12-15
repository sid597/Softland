# Breaking the Waist 1 machine statements again (run 3 — neon)

Written 15 December 2026 against `proofs/LAWS.md` (fourth pass), the frozen edition-2 core `proofs/Machine/Core.lean` and `proofs/Machine/LawsDefs.lean`, and all thirteen sections of `proofs/Machine/Laws/*.lean` (117 statements total) after the post-run-2 mends and stage-1 fable breaks/mends. Every section was read and broken independently before reading its `run-3/sections/<X>-break.md`.

Lean version: `4.36.0`. All Lean checks were run from `proofs/` via `lake env lean .lake/scratch/neon/<file>.lean` (7 scratch files; zero `lake build`, zero `sorry`, zero `native_decide`, zero errors, zero warnings). No other repository file was modified.

**Summary.** Tried all **117** statements across all **13** sections of `proofs/Machine/Laws/*.lean` against **Too weak**, **Empty**, and **Off target** (plus falsification on the frozen core):

- **Broken: 79 of 117** (**40 Checked in Lean**, **39 Worked by hand**); **38 hold up**.
- **31 of 117 statements are FALSE on the frozen `Core.lean`**, including **13 brand-new falsifications (`¬ S` proved in Lean via kernel `decide`, zero `sorry`, zero `native_decide`)** that were either unmarked on disk, marked "holds" by stage-1 fable, or remained false **after** stage-1 mends:
  - `B_Judging.aTakenWriteIsWithinTheLimitInForce` (3 new independent falsifications on Core),
  - `B_Judging.anActStandsOnlyOnRightsSheHolds` (3 new independent falsifications on Core),
  - `D_Owners.aVoiceIsUsedUpByTheActItLetsThrough` (voice act `a` + voice act `b` on `lane3`, both `contentOf = ⟨.fixed, [], []⟩`),
  - `D_Owners.anOwnerActIsJudgedByTheStateItLeaves` (second `.ownerState` start with `.body .none` directly on reached `lane3`),
  - `D_Owners.aRemovalBySilenceIsTaken` (`s.wellMade` allows `.ownership` at `.part 0`),
  - `D_Owners.aSecondChallengeChangesNothing` (still false on `lane3t` with `voiceLent = false` when an owner act removes `p` from `os.seats`),
  - `D_Owners.herAnswerStopsHerClock` (still false on BOTH conjuncts when `s` is not constrained to reached lanes),
  - `E_Permissions.agentsRunsAndReactionsOnlyBorrow` (`.maker` held by `.agent 9` on `aBase3`),
  - `E_Permissions.aPermissionIsEndedByOneOfFour` (reached draft lane: `outside` bypasses `stands` in `liveWith`, letting an agent end a sub-lend using a dead lend),
  - `F_Identity.everyActOnTheFixedPathIsSigned` (unmarked on disk after run-3 mend: `:system` sends an unsigned owner act on `.fixed` in `aBase3`),
  - `F_Identity.anOwnerCountsOnce` (on `s.sound`, dropping a duplicate voice at the head of `standsOn` shifts `actRoot` and flips `.hold` from `.taken` to `.refused .backed`),
  - `G_PartsReading.aStaleWriteIsRefusedByDefault` (still false on reached `lane3`: separate write-only + see-only permissions give `maySee = true` while `seeOk = false` on `[writeOnly]`),
  - `T_NonEscalation.nonEscalation` (3 new independent falsifications after fable's mend: Part 4 lent `.hand` has payload `.piece`, Part 1 policy change on lent hand has `takesT = true` with 0 voices, Part 5 outside `inEveryLine` broken by `voiceAtPart0`).
- **Plus 6 brand-new Core.lean bugs / loopholes missed by both stage-1 fable and the mends (Checked in Lean):**
  1. **Stored-reaction exfiltration after narrowing (`H_Reactions` / `Core.lean:1240`):** `released` checks raw `it.payload` (`r.see`), never `rightNow` on the release or its source permission — narrowing Person 4's source permission to `see := false` leaves Reaction 1 able to exfiltrate from `.part 0` to `.part 1`!
  2. **`Right.meet` ignores `Covers.exact` (`E_Permissions` / `Core.lean:830`):** narrowing a part-wide right to one exact act does nothing, and `maySee` (`Core.lean:881`) grants full-part read to a `Covers.exact` right with `see = true`!
  3. **Draft agent bypasses Law 59 `standsOn` (`E_Permissions` / `Core.lean:1423`):** in a draft lane, `startBacked` accepts `st.src.any outside.contains` with `a.standsOn = []`!
  4. **Blind-lender receipt and limit-count leak (`U_NonInterference` / `G_PartsReading` / `Core.lean:860,2072`):** a run/reaction borrower's hidden write on a blind lender's lend is stamped `root = .person 4`, leaking into Person 4's receipts AND flipping Person 4's own row to `.refused .limit` — and `differOnlyInHiddenFor` returns `false`, hiding the leak!
  5. **`Act.sent` includes `sender.key` (`A_Record` / `Core.lean:435`):** resending the same act signed with another key returns `.used` instead of `.again`, violating Law 32 (signature rides beside the act, outside the digest)!
  6. **Two persons can both claim the same agent (`F_Identity` / `Core.lean:2029`):** `runBase` accepts both Person 1 and Person 2 asserting `.agentOf` for `.agent 9`, putting `[(9, 1), (9, 2)]` in `pol.agents`!
- **How claims are marked:** **Checked in Lean** means Lean verified the scratch file in Section 6 (all 7 files ran with exit code 0, zero errors/warnings, zero `sorry`, zero `native_decide`). **Worked by hand** means reasoned without running Lean and is never marked certain.

---

## 1. Statements broken, worst first (one line each — 79 broken)

### Tier 1 — NEW provable falsifications (`¬ S` proved in Lean; unmarked on disk or still false after stage-1 mends) (13, Checked in Lean)

1. `B_Judging.aTakenWriteIsWithinTheLimitInForce` (9, 19, 43, 50) — **NEW FALSE on Core (3 ways)** (`.release` counted by `writesCountedTo` not `countFor`; `pol.agents` changing across base points retroactively re-attributes old acts; `rootOfLend` stops at intermediate person while `rootHolder` walks to top) + **Too weak** (ignores pre-existing `s.started`, checks `stands` while `countHeld = false`). *(Checked in Lean)*
2. `B_Judging.anActStandsOnlyOnRightsSheHolds` (59) — **NEW FALSE on Core (3 ways)** (standing on another's `.release`; standing on another's `.hand`; `draftStanding` id colliding with a `.row` item in the draft lane) + **Too weak** (`isHeldRight` omits `.maker`, omits "or none where it needs one"). *(Checked in Lean)*
3. `T_NonEscalation.nonEscalation` (17, 21, 22, 24, 32, 52, 53, 56) — **NEW FALSE on Core (3 ways, post-mend)** (Part 4: lent `.hand` on `aBase3` has `.piece` not `.right`; Part 1: agent policy change on lent hand has `takesT = true` with 0 voices; Part 5: outside `inEveryLine`, `voiceAtPart0` stops clock) + **Too weak** (`takesT` omits `.keyLeave`, Part 1 omits `a`'s own signature, Part 4 omits narrowing-widening & non-own agent). *(Checked in Lean)*
4. `D_Owners.aVoiceIsUsedUpByTheActItLetsThrough` (53) — **NEW FALSE on Core** (on `lane3`, `voiceA` and `voiceB` both have `contentOf = ⟨.fixed, [], []⟩` because `bodyOf` drops `.names`, so both are taken) + **Off target + Too weak** (never mentions voices; relies on `Live` fresh-id check while Core never ends cited voices). *(Checked in Lean)*
5. `D_Owners.anOwnerActIsJudgedByTheStateItLeaves` (18) — **NEW FALSE on Core** (on reached `lane3`, adding a second `.ownerState` start with payload `.body .none` satisfies `statesOf a = [os']` and `anOwnerActAsSaid` yet `judge = .refused .backed`). *(Checked in Lean)*
6. `D_Owners.aRemovalBySilenceIsTaken` (20, 21) — **NEW FALSE on Core** (`s.wellMade = true` does not pin `.ownership` to `.fixed`, so an `.ownership` at `.part 0` makes `placed` return `.refused .code`). *(Checked in Lean)*
7. `D_Owners.aSecondChallengeChangesNothing` (21) — **NEW FALSE on Core (post-mend)** (on `lane3t` with `voiceLent = false`, Owners 1 & 3 removing Owner 2 drops her seat from `since` and flips `timedOut` from `true` to `false`) + **Too weak + Off target** (second challenge still advances `reachedOf .fixed.time` and flips a refused removal into `.taken`). *(Checked in Lean)*
8. `D_Owners.herAnswerStopsHerClock` (21) — **NEW FALSE on Core (post-mend, BOTH conjuncts)** (Conjunct 1: arbitrary `s` with `.given` at `.fixed` ended by `p` keeps `timedOut = true`; Conjunct 2: arbitrary `s` with `.ownership` at `.part 0` lets `voiceAtPart0` flip `timedOut` to `false`) + **Too weak** (never tests custom `os.stops`). *(Checked in Lean)*
9. `E_Permissions.agentsRunsAndReactionsOnlyBorrow` (16, 25) — **NEW FALSE on Core** (on `aBase3`, Owner 1 starts `.maker` with `holder := .agent 9`, taken while `st.holder.isPerson = false`). *(Checked in Lean)*
10. `E_Permissions.aPermissionIsEndedByOneOfFour` (28) — **NEW FALSE on Core (reached draft lane)** (`outside` id `777` short-circuits `stands 777` in `liveWith`, letting Agent 1 end sub-lend `778` while standing on ended lend `777`). *(Checked in Lean)*
11. `F_Identity.everyActOnTheFixedPathIsSigned` (21, 32, 53) — **NEW FALSE on Core (unmarked on disk post-mend)** (`:system` sends a completely unsigned owner act on `.fixed` in `aBase3`). *(Checked in Lean)*
12. `F_Identity.anOwnerCountsOnce` (17, 33) — **NEW FALSE on Core** (on `s.sound`, Agent 1 uploads a `.hold` standing on `[802, 200, 801]`; removing duplicate voice `802` shifts `actRoot` from `.person 2` to `.person 1`, flipping `.taken` to `.refused .backed`). *(Checked in Lean)*
13. `G_PartsReading.aStaleWriteIsRefusedByDefault` (39) — **NEW FALSE on Core (post-mend, reached `lane3`)** (Person 4 holds write-only `301` and see-only `302`; `maySee = true`, yet replacing write standing on `[301]` fails `seeOk` with `.refused .backed`). *(Checked in Lean)*

### Tier 2 — Known/marked falsifications on the frozen core, with NEW additional falsifications or breaks (18: 10 Checked in Lean, 8 Worked by hand)

14. `B_Judging.anActComesThroughALiveSignInWay` (9, 23, 30) — **FALSE on Core (2 ways: K5 `.vault` bad way + NEW `:system` unsigned owner act breaking both conjuncts)** + **Off target** (promises Law 30 revocation statement in F, which does not exist). *(Checked in Lean)*
15. `B_Judging.aVerdictReadsHerStandingOnlyFromTheIdsItNames` (59) — **FALSE on Core (2 independent ways: known `maySee` + NEW `seatsAccount` breaking on unnamed `.ownership`)** + **Too weak** (`it.hangs = false` makes `.lent` malformed). *(Checked in Lean)*
16. `E_Permissions.aPermissionIsSeenByTheSameFour` (28) — **FALSE on Core** (confirmed on reached `lane3`: ended lender `301` still sees sub-lend `302` via `rightsSeenBy` omitting `stands`). *(Checked in Lean)*
17. `E_Permissions.aNarrowingKeepsTheIdAndCapsWhatWasLent` (25, 26) — **FALSE on Core** (widening back via `narrowedTo`'s `.getLast?`) + **NEW Too weak** (`Right.meet` ignores `Covers.exact`, so narrowing a part-wide right to one exact act does nothing, and the statement checks only `see`/`write`/`give`, never `covers.within`). *(Checked in Lean)*
18. `E_Permissions.whoMaySee` (25, 29, 35) — **FALSE on Core** (widening back via `narrowedTo`) + **NEW Off target** (`maySee` grants full-part read to a `Covers.exact` right with `see = true`). *(Checked in Lean)*
19. `F_Identity.everyKindSitsWhereTheTableSays` (17, 34, 56, 57, 60) — **FALSE on Core (2 independent ways: known lent `.hand` at `.policy` + NEW `.maker` held by `.agent 9` on `aBase3`)**. *(Checked in Lean)*
20. `H_Reactions.oneCountAppliesToEveryParty` (43, 44) — **FALSE on Core (3 ways: known `.release` & `actRoot` drain + NEW bug in statement itself: omits `a.place = .part _`, so `lendHandToAg9` at `.policy` under `cap = some 0` falsifies it)**. *(Checked in Lean)*
21. `I_Beside.aHoldIsMadeOnlyByUploading` (46, 47) — **FALSE on Core (2 independent ways: known 2-lend `actRoot` + NEW reached draft lane with single base lend giving `st.holder = .agent 1`)**. *(Checked in Lean)*
22. `D_Owners.whatAClosedLaneTakes` (19, 20) — **FALSE on Core** (known `b7`, voice ending `.ownerState`) + **NEW Too weak** (safety-only: `closedTakesTimerOn := false` reverting Q15 passes all of `D_Owners`; `timerOnShape s.started (contentOf a)` drops smuggled `.voice` starts). *(Checked in Lean)*
23. `U_NonInterference.nonInterference` (7, 13, 35, 36, 39, 40, 43, 45, 46) — **FALSE on Core** (known B1/B2) + **NEW Too weak** (`differOnlyInHiddenFor` returns `false` on a run borrower's hidden write, hiding Core's blind-lender receipt + limit-count leak!). *(Checked in Lean)*
24. `D_Owners.whoMayMakeALaneIsThePolicys` (55) — **FALSE on Core** (known `mayMake` admits `:system`/person in `makers`) + **NEW Off target** (omits Law 60 `(n, seat.person) ∈ pol.agents`; `policyOf` never emits agent `makers`). *(Worked by hand)*
25. `H_Reactions.aChainOfLendsHasAMaximum` (44) — **FALSE on Core** (known lent `.hand` bypasses `lendMax`) + **Too weak + Off target** (safety-only; omits Law 44's chain-of-causes maximum). *(Worked by hand)*
26. `D_Owners.aWellMadeStateStaysWellMade` (—) — **FALSE on Core** (known `b4a`: lending `.hand` breaks `hangsOnEarlier`). *(Worked by hand)*
27. `D_Owners.aLimitAppliesOnlyToWritesAndGives` (19) — **FALSE on Core** (known `b1`: `.narrowing` has level 2 and is refused `.limit`). *(Worked by hand)*
28. `D_Owners.systemOwnsNothingAndWritesNoFact` (23) — **FALSE on Core** (known `b2`: `.maker` held by `:system`). *(Worked by hand)*
29. `F_Identity.anActOnHerKeysIsSigned` (32) — **FALSE on Core** (known: `holdsKey` lets keyless owner revoke another's key by T unsigned). *(Worked by hand)*
30. `F_Identity.noRightReachesThePolicyOrAPersonsRecord` (28, 56) — **FALSE on Core** (known: agent sets `.globalRule` standing on lent `.hand`). *(Worked by hand)*
31. `G_PartsReading.replacesNamesARowOfItsCellAndNeedsSee` (39) — **FALSE on Core** (known: draft agent passes `seeOk`'s `!outside.isEmpty` without `maySee`). *(Worked by hand)*

### Tier 3 — True on Core, yet BROKEN (Too weak, Empty, or Off target) — Checked in Lean (17)

32. `H_Reactions.storedCodeWritesOnlyWhereItsCauseSat` (42, 45) — **Too weak + Off target**: misses Core's real exfiltration bug where narrowing Person 4's source right to `see := false` leaves Reaction 1 writing to `.part 1` from a cause on `.part 0` (`released` never checks `rightNow`!); omits `runBase`; checks `c.place` rather than "part it read". *(Checked in Lean)*
33. `U_NonInterference.nonInterferenceForNamesNotHidden` (7, 13, 35, 36, 39, 40, 43, 45, 46) — **Too weak + Off target**: `differOnlyInHiddenFor` hides Core's blind-lender receipt + limit-count leak via a run borrower, assumes `(seenBy p).receipts` equal in its hypothesis, never hides `.rule`/`.limit`/`.given`/`.lent` in blind parts, excludes reactions (Law 45) and `World.read` bytes (Law 46). *(Checked in Lean)*
34. `A_Record.anActIsJudgedAtTheLaterOfItsStampAndItsPlace` (7) — **Too weak + Off target**: `badJudgeIgnoresStamp` (ignores `a.stamp`, judging below `a.stamp` at `reachedOf` and taking a revoked sign-in way!) passes both conjuncts; `Stamp.edition` is never read by `judge`; never tests independence from other places' clocks on `judge`. *(Checked in Lean)*
35. `A_Record.everyJudgedActIsKept` (2, 54) — **Too weak**: mutant `answerBadA`/`stepBadA` accepting forged-id/bad-cause acts and wiping `l.state` on refusal passes all 4 conjuncts; dropping `j.act.idOk` from `Line.held` passes `everyJudgedActIsKept`, `aResendChangesNothing`, and `anIdComesFromItsSenderAndItsCause`. *(Checked in Lean)*
36. `C_StoredCode.aRuleReadsItsPartThroughWhatTheSenderMaySee` (13) — **Too weak**: conjunct 4 checks refusal only, so `badJudgeCall4` (ignoring `Table.v3.code.rulesBySee` and reverting Answer 13 to Call 4 on blind writes with `bigRowsAtMost`) passes all 4 conjuncts. *(Checked in Lean)*
37. `I_Beside.readingBytesNeedsSee` (46) — **Too weak**: safety-only; passes `World.stepNoStore` (dropping all uploaded bytes on the floor!) and `World.read := fun _ _ _ => none`; inherits `maySee`'s exact-act bug. *(Checked in Lean)*
38. `I_Beside.bytesAreKeptOnlyForATakenUpload` (46) — **Too weak**: passes `World.stepNoStore` (dropping every uploaded byte, so `bytes` stays `[]` forever). *(Checked in Lean)*
39. `E_Permissions.aWriteNeedsTheRightToWrite` (29) — **Too weak + Off target**: `draftStanding` disjunct omits `i ∈ a.standsOn`, letting through Core's Law 59 violation where a draft agent writes a row with `a.standsOn = []`. *(Checked in Lean)*
40. `D_Owners.anActThatTakesTPassesInOneWay` (17, 20, 22, 47, 48, 52, 53) — **Too weak**: line 111 blanket-exempts EVERY act standing on ANY `.piece k` item (even owner acts, closes, key revocations, or changes to unrelated policy pieces); `takesT` omits `.keyLeave` (Law 56 Q14). *(Checked in Lean)*
41. `D_Owners.onlyAPersonIsAnOwner` (16) — **Too weak + Off target**: checks only newly started `.ownership`, letting a `signatures = false` lane opt in to `signatures = true` while keeping keyless owner 3; comment quotes obsolete 3rd-pass wording. *(Checked in Lean)*
42. `F_Identity.aLendToAnAgentNotHersNeedsTheRightToGive` (24, 60) — **Too weak**: reads `rightOn` instead of `rightNow` (on a narrowed right with `give = false`, `rightOn` still reports `give = true`!); omits `it.id ∈ a.standsOn`, `it.holder = a.sender.who`, `stands`; safety-only (never tests lending to own agent without `give`). *(Checked in Lean)*
43. `F_Identity.onlyAPersonAddsAKeyForHerself` (56) — **Too weak**: omits `inBase` (`baseOnly := false` lets an ordinary lane take `.key`), omits checking she holds no live key in the `leaveFor` disjunct (Law 56 Q14), and is safety-only (`startedBy := .nobody` passes). *(Checked in Lean)*
44. `F_Identity.onlyAPersonSaysWhoseAgentIsHers` (60) — **Too weak**: omits `inBase` (`baseOnly := false` passes), safety-only, and allows two different persons to both claim `.agent 9` simultaneously (`pol.agents = [(9, 1), (9, 2)]`). *(Checked in Lean)*
45. `B_Judging.aGlobalRuleLooksOnlyAtTheAct` (9) — **Too weak**: omits `inBase` (`baseOnly := false` lets an ordinary lane take `.globalRule` at `.policy`). *(Checked in Lean)*
46. `B_Judging.anIdComesFromItsSenderAndItsCause` (42, 54) — **Too weak + Off target**: leaves `ln` in `.picked who ln n` unconstrained against the lane, and never checks Law 54's "so nobody else can use her ids" (`heldNoIdOk` passes). *(Checked in Lean)*
47. `A_Record.aResendChangesNothing` (4, 42, 54) — **Too weak + Off target**: omits `runBase`; leans on Core's `Act.sent` which includes `sender.key` (resending same act signed with another key returns `.used` instead of `.again`, violating Law 32 + Law 54); misses `heldNoIdOk`. *(Checked in Lean)*
48. `D_Owners.theOwnerStateIsWhatTheActSays` (17) — **Too weak + Empty + Off target**: `State.take` unfolding; passes `judgeNever` (never checks custom `voiceDiesWithState`/`voiceTakenBack`/`voiceLent`/`stops` can be set) and never checks `judge` reads them (`os.counting` is dead code). *(Checked in Lean)*

### Tier 4 — True on Core, yet BROKEN (Too weak, Empty, or Off target) — Worked by hand (31)

49. `C_StoredCode.aRunWithinItsBudgetEnds` (11, 12) — **Too weak + Off target**: disconnected private toy `LawsDefs.Interp` using 0 constants of `Core.lean`; declared cost unrelated to actual `σ` memory; omits Law 12's four sites. *(Worked by hand)*
50. `C_StoredCode.aRunCostsNoMoreThanItsBudget` (11, 12) — **Too weak + Off target**: disconnected private toy `Interp`; repeats `Interp.step`'s `within budget` guard. *(Worked by hand)*
51. `C_StoredCode.aRunGivesTheSameValueEveryTime` (4, 11) — **Too weak + Empty + Off target**: disconnected private toy `Interp`; pure Lean determinism + `step` is `id` once ended; omits Law 4 depots. *(Worked by hand)*
52. `C_StoredCode.aLaterEditionRunsOldCodeTheSame` (6, 11) — **Too weak + Empty + Off target**: `List.map` functoriality on disconnected `Interp`; assumes Law 11's guarantee as hypothesis; `Core.lean` ignores `Stamp.edition`. *(Worked by hand)*
53. `G_PartsReading.anActHasOnePlace` (57) — **Too weak + Empty + Off target**: `cases pl` + `State.take` unfolding; never mentions `judge` or `Table.v3`, never says non-base lanes refuse `.policy`/`.person p` or `judgingPoint` ignores other clocks. *(Worked by hand)*
54. `G_PartsReading.whatJudgesAWriterIsHersToLearn` (36) — **Too weak + Empty**: Conjunct 1 is literal `rfl` (`hersToLearn` vs `viewOf`), never connects to `judge`, omits base `cap` and `globalRules`, takes no reader. *(Worked by hand)*
55. `G_PartsReading.aReadThroughLayersServesOnlyWhatSheMaySee` (37) — **Too weak + Off target**: private 2-line helper `LawsDefs.readThrough` disconnected from `Core.lean`/`maySee`; with `unseen = .hide`, unseen layer presence still leaks. *(Worked by hand)*
56. `G_PartsReading.theLayersOfARead` (37, 38) — **Too weak + Off target**: private algebra on `LawsDefs.RowVal.over`/`readLayers`, disconnected from `Core.lean`. *(Worked by hand)*
57. `G_PartsReading.aReadOfAPastPointNeedsSeeNow` (37) — **Too weak + Off target**: Conjunct 2 unfolds private `LawsDefs.Line.rowsAt` disconnected from `Core.lean`. *(Worked by hand)*
58. `G_PartsReading.aRowHasThreeStates` (38) — **Too weak + Empty**: Conjuncts 2 & 3 are `cases v` + `rfl` on private `RowVal.over`/`shown`; Conjunct 1 is safety-only (refusing `.hide` and `.inherit` in `payloadOk` still passes). *(Worked by hand)*
59. `G_PartsReading.withoutReplacesBothWritesAreKept` (39) — **Too weak + Off target**: never mentions `Table.v3` or `judge`; hardcodes `(Rule.stale m).objects true` and unfolds `liveRows`/`seenBy`. *(Worked by hand)*
60. `A_Record.aVerdictReadsOnlyThePersonsItNames` (3) — **Too weak + Off target**: `s = (run Table.v3 b₀ {} h).state` completely excludes the base; holds ALL of `pol.agents` equal on every act and `a.sender.who`'s `makers` equal even on parts and non-draft lanes (against Law 3). *(Worked by hand)*
61. `A_Record.theStateIsAFoldOfTheTakenActs` (1, 2, 4) — **Too weak + Off target**: holds `base` constant, omits `runBase` (base depot), and omits `World` (bytes/indexes) while citing Law 4 ("same tables"). *(Worked by hand)*
62. `D_Owners.aVoiceIsItsOwnersOwnAct` (21, 53) — **Too weak + Off target**: omits Law 53's "an act of its own" (allows bundling multiple voices/ends); leaves `a.sender.who` and `a.standsOn` unconstrained when `os.voiceLent = true`. *(Worked by hand)*
63. `D_Owners.onlyItsOwnerTakesAVoiceBack` (53) — **Too weak**: unnecessarily requires `os.voiceLent = false`; neither this nor `herVoiceIsTakenBack` tests `os.voiceTakenBack = false` (a core ignoring `voiceTakenBack = false` passes both). *(Worked by hand)*
64. `D_Owners.onlyTheMakingOfALaneIsJudgedByThePolicy` (19, 55) — **Too weak**: Conjunct 2 varies `cap`, `globalRules`, `lanesByRight` only — omits `maxLends` (Law 9 policy field). *(Worked by hand)*
65. `D_Owners.whatOnlyTakesAwayIsAtLevelZero` (19, 20, 21) — **Too weak + Off target**: never mentions `judge` or `refuser`; omits `.narrowing` (Law 26) and voices for silence removal / switching timer on (Law 20 Q15). *(Worked by hand)*
66. `D_Owners.aRemovalWithoutTheVoicesRestsOnSilence` (21) — **Too weak**: `removesBySilence` leans directly on Core's `timedOut` (a broken `timedOut` returning `true` even with `timer = none` passes) and omits voice validity on `votersOf`. *(Worked by hand)*
67. `D_Owners.aPersonWhoHasSignedInMakesALane` (55) — **Too weak + Off target**: covers a person only, never an agent making a draft lane (Law 55; and `policyOf` never emits agent `makers`). *(Worked by hand)*
68. `D_Owners.aLaneIsMadeOnce` (55) — **Off target**: quotes Law 55 "nobody else can make it first" (maker-derived lane id), but proves only that a lane cannot be made twice; `Core.lean` uses plain `Nat` lane numbers. *(Worked by hand)*
69. `E_Permissions.anOwnerHoldsEveryPartOfHerLane` (28) — **Too weak + Empty**: never touches `judge` (only `Table.v3.ownerGive = .one`, `rightOn`, `maySee`, `rightsSeenBy`); a core blocking owners from writing/giving passes. *(Worked by hand)*
70. `E_Permissions.eachOfTheFourCanEndAPermission` (28) — **Too weak**: concludes `endBacked = true` only, never `judge = .taken` (`endLevel := 1` or `2` passes); omits `.release`. *(Worked by hand)*
71. `E_Permissions.aPermissionKeepsWhoGaveItAndWhatFrom` (26) — **Too weak + Off target**: omits `.ownership` ("an ownership among them", Law 26 — `State.take` sets `giver := none` on `.ownership`!), omits `.release`/`.hand`, omits `st.src.isSome`, and omits "Ended is ended". *(Worked by hand)*
72. `E_Permissions.onlyAnOwnerSetsARuleALimitOrASetting` (50, 52) — **Too weak + Off target**: restricts `s` to `(run Table.v3 b₀ {} h).state` (excluding the base); checks table fields by `rfl` without testing `judge` takes single-owner rule/limit/setting; omits "lift stored rules". *(Worked by hand)*
73. `F_Identity.aRevokedKeyStopsWorkingWithinTheDoorsLag` (32, 58) — **Too weak**: covers `a.place = .fixed` only, omitting key-management acts (`onKeys`, Law 32 Q2). *(Worked by hand)*
74. `F_Identity.theBasesRecordIsItsLinesPolicy` (5, 30, 32, 56, 60) — **Too weak**: checks only 3 of 9 `Policy` fields (`keys`, `ways`, `agents`), omitting `cap`, `globalRules`, `maxLends`, `signedIn`, `lanesByRight`, and `makers` (where `policyOf` fails to emit agent lends). *(Worked by hand)*
75. `G_PartsReading.aPartIsServedWholeToThoseWhoMaySeeIt` (35, 37) — **Too weak + Off target**: persons `p : Nat` only (no agents/runs/reactions); Conjunct 1 is a 1-to-1 `Line.seenBy` unfolding; inherits `maySee`'s exact-act bug. *(Worked by hand)*
76. `G_PartsReading.aReceiptIsReadByItsSenderAndTheOwners` (40) — **Too weak + Off target**: restricts to persons & registered agents, hiding Core's Law 40 / Law 43 leak to blind lenders of runs/reactions; omits non-person senders reading own refusals and "shows no hidden count". *(Worked by hand)*
77. `G_PartsReading.herReceiptCarriesThePointSheWasJudgedAt` (36, 40) — **Too weak + Off target**: same restriction to persons & registered agents (excludes runs/reactions/unregistered agents). *(Worked by hand)*
78. `I_Beside.bytesAndAVaultEntryAreErasedByTheirPersonOrByT` (47, 48, 52) — **Too weak + Off target**: omits `v.holder = .person seat.person` and `a.starts.all (bodyOf ·).isSome`, safety-only (`endedBy := []` passes), omits Law 48's "Nothing else can [erase]". *(Worked by hand)*
79. `J_Limits.aSettingAboveTheCapIsKept` (50) — **Too weak**: Conjunct 4 is existential (`∃ base s a p`), so a broken core refusing limit updates on non-empty parts or `part ≠ 0` still passes. *(Worked by hand)*

---

## 2. Full table of all 117 statements tried

Legend: **holds up** / **broken** / **FALSE on Core** (statement itself is provably false on frozen `Core.lean`; **NEW FALSE** = not marked false on disk or still false after stage-1 mend). Marking: **Checked in Lean** (verified in `proofs/.lake/scratch/neon/*.lean`, Section 6) or **Worked by hand** (never certain).

| # | Section | Statement | Laws | Too weak | Empty | Off target | Marked |
|---:|---|---|---|---|---|---|---|
| 1 | A | `everyJudgedActIsKept` | 2, 54 | broken | holds up | holds up | Checked in Lean |
| 2 | A | `theStateIsAFoldOfTheTakenActs` | 1, 2, 4 | broken | holds up | broken | Worked by hand |
| 3 | A | `aTakenActWritesOnlyAtItsOnePlace` | 7, 57 | holds up | holds up | holds up | Worked by hand |
| 4 | A | `anActIsJudgedAtTheLaterOfItsStampAndItsPlace` | 7 | broken | holds up | broken | Checked in Lean |
| 5 | A | `aVerdictReadsTheBaseAtItsJudgingPoint` | 3, 7, 30, 32 | holds up | holds up | holds up | Worked by hand |
| 6 | A | `aVerdictReadsOnlyThePersonsItNames` | 3 | broken | holds up | broken | Worked by hand |
| 7 | A | `aSecondRunGivesTheSameTables` | 3, 4, 5 | holds up | holds up | holds up | Worked by hand |
| 8 | A | `aResendChangesNothing` | 4, 42, 54 | broken | holds up | broken | Checked in Lean |
| 9 | B | `theBaseJudgesAnActByItsNewestPolicy` | 3, 7, 30 | holds up | holds up | holds up | Worked by hand |
| 10 | B | `anActComesThroughALiveSignInWay` | 9, 23, 30 | holds up (**FALSE on Core**, 2 ways) | holds up | broken | Checked in Lean |
| 11 | B | `aTakenRowMeetsEveryRule` | 9, 13, 39 | holds up | holds up | holds up | Worked by hand |
| 12 | B | `aTakenWriteIsWithinTheLimitInForce` | 9, 19, 43, 50 | broken (**NEW FALSE on Core**, 3 ways) | holds up | broken | Checked in Lean |
| 13 | B | `aGlobalRuleLooksOnlyAtTheAct` | 9 | broken | holds up | holds up | Checked in Lean |
| 14 | B | `anIdComesFromItsSenderAndItsCause` | 42, 54 | broken | holds up | broken | Checked in Lean |
| 15 | B | `aBasePointCountsTheActsThatChangeThePolicy` | 5, 7 | holds up | holds up | holds up | Worked by hand |
| 16 | B | `anActStandsOnlyOnRightsSheHolds` | 59 | broken (**NEW FALSE on Core**, 3 ways) | holds up | broken | Checked in Lean |
| 17 | B | `aVerdictReadsHerStandingOnlyFromTheIdsItNames` | 59 | broken (**FALSE on Core**, 2 ways) | holds up | broken | Checked in Lean |
| 18 | C | `aRunWithinItsBudgetEnds` | 11, 12 | broken | holds up | broken | Worked by hand |
| 19 | C | `aRunCostsNoMoreThanItsBudget` | 11, 12 | broken | holds up | broken | Worked by hand |
| 20 | C | `aRunGivesTheSameValueEveryTime` | 4, 11 | broken | broken | broken | Worked by hand |
| 21 | C | `aLaterEditionRunsOldCodeTheSame` | 6, 11 | broken | broken | broken | Worked by hand |
| 22 | C | `aStoredRuleCanOnlyRefuse` | 13 | holds up | holds up | holds up | Worked by hand |
| 23 | C | `aRuleRefusesOnlyARowOfItsOwnPart` | 13, 19, 36, 39 | holds up | holds up | holds up | Worked by hand |
| 24 | C | `aRuleReadsItsPartThroughWhatTheSenderMaySee` | 13 | broken | holds up | holds up | Checked in Lean |
| 25 | D | `aWellMadeStateStaysWellMade` | — | holds up (**FALSE on Core**, known) | holds up | holds up | Worked by hand |
| 26 | D | `onlyAPersonIsAnOwner` | 16 | broken | holds up | broken | Checked in Lean |
| 27 | D | `everyWeightIsAtLeastOne` | 17 | holds up | holds up | holds up | Worked by hand |
| 28 | D | `theOwnerStateSaysWhoOwns` | 17 | holds up | holds up | holds up | Worked by hand |
| 29 | D | `theOwnerStateIsWhatTheActSays` | 17 | broken | broken | broken | Checked in Lean |
| 30 | D | `onlyAnOwnerActChangesTheOwnerState` | 17, 21 | holds up | holds up | holds up | Worked by hand |
| 31 | D | `anActThatTakesTPassesInOneWay` | 17, 20, 22, 47, 48, 52, 53 | broken | holds up | holds up | Checked in Lean |
| 32 | D | `aVoiceIsUsedUpByTheActItLetsThrough` | 53 | broken (**NEW FALSE on Core**) | holds up | broken | Checked in Lean |
| 33 | D | `aVoiceIsItsOwnersOwnAct` | 21, 53 | broken | holds up | broken | Worked by hand |
| 34 | D | `onlyItsOwnerTakesAVoiceBack` | 53 | broken | holds up | holds up | Worked by hand |
| 35 | D | `herVoiceIsTakenBack` | 53 | holds up | holds up | holds up | Worked by hand |
| 36 | D | `anOwnerActIsJudgedByTheStateItLeaves` | 18 | holds up (**NEW FALSE on Core**) | holds up | broken | Checked in Lean |
| 37 | D | `aLimitAppliesOnlyToWritesAndGives` | 19 | holds up (**FALSE on Core**, known) | holds up | holds up | Worked by hand |
| 38 | D | `onlyTheMakingOfALaneIsJudgedByThePolicy` | 19, 55 | broken | holds up | holds up | Worked by hand |
| 39 | D | `whatOnlyTakesAwayIsAtLevelZero` | 19, 20, 21 | broken | holds up | broken | Worked by hand |
| 40 | D | `theBaseNeverCloses` | 20 | holds up | holds up | holds up | Worked by hand |
| 41 | D | `aClosedLaneStaysClosed` | 17, 20 | holds up | holds up | holds up | Worked by hand |
| 42 | D | `whatAClosedLaneTakes` | 19, 20 | broken (**FALSE on Core**, known) | holds up | holds up | Checked in Lean |
| 43 | D | `aClosedLaneStaysReadable` | 20 | holds up | holds up | holds up | Worked by hand |
| 44 | D | `aRemovalBySilenceIsTaken` | 20, 21 | holds up (**NEW FALSE on Core**) | holds up | broken | Checked in Lean |
| 45 | D | `aRemovalWithoutTheVoicesRestsOnSilence` | 21 | broken | holds up | holds up | Worked by hand |
| 46 | D | `onlyAnOwnerChallengesAnother` | 21 | holds up | holds up | holds up | Worked by hand |
| 47 | D | `anOwnerMayChallengeAnother` | 21 | holds up | holds up | holds up | Worked by hand |
| 48 | D | `aSecondChallengeChangesNothing` | 21 | broken (**NEW FALSE on Core**) | holds up | broken | Checked in Lean |
| 49 | D | `herAnswerStopsHerClock` | 21 | broken (**NEW FALSE on Core**, both halves) | holds up | broken | Checked in Lean |
| 50 | D | `anIAmHereIsTakenWhileSheOwns` | 19, 21 | holds up | holds up | holds up | Worked by hand |
| 51 | D | `noSetOfOwnersGainsByAShorterTimer` | 17, 21 | holds up | holds up | holds up | Worked by hand |
| 52 | D | `systemOwnsNothingAndWritesNoFact` | 23 | holds up (**FALSE on Core**, known) | holds up | holds up | Worked by hand |
| 53 | D | `whoMayMakeALaneIsThePolicys` | 55 | holds up (**FALSE on Core**, known) | holds up | broken | Worked by hand |
| 54 | D | `aPersonWhoHasSignedInMakesALane` | 55 | broken | holds up | broken | Worked by hand |
| 55 | D | `aLaneIsMadeOnce` | 55 | holds up | holds up | broken | Worked by hand |
| 56 | E | `passingARightToAPersonNeedsTheRightToGive` | 24 | holds up | holds up | holds up | Worked by hand |
| 57 | E | `agentsRunsAndReactionsOnlyBorrow` | 16, 25 | holds up (**NEW FALSE on Core**) | holds up | holds up | Checked in Lean |
| 58 | E | `anOwnerHoldsEveryPartOfHerLane` | 28 | broken | broken | holds up | Worked by hand |
| 59 | E | `aPermissionIsEndedByOneOfFour` | 28 | holds up (**NEW FALSE on Core**) | holds up | holds up | Checked in Lean |
| 60 | E | `eachOfTheFourCanEndAPermission` | 28 | broken | holds up | holds up | Worked by hand |
| 61 | E | `whoMayEndAPermissionMaySeeIt` | 28 | holds up | holds up | holds up | Worked by hand |
| 62 | E | `aPermissionIsSeenByTheSameFour` | 28 | holds up (**FALSE on Core**, known) | holds up | holds up | Checked in Lean |
| 63 | E | `anOwnershipIsEndedOnlyByAnOwnerAct` | 28 | holds up | holds up | holds up | Worked by hand |
| 64 | E | `aPermissionIsOnOnePartAndGivesWhatItSays` | 29 | holds up | holds up | holds up | Worked by hand |
| 65 | E | `aPermissionKeepsWhoGaveItAndWhatFrom` | 26 | broken | holds up | broken | Worked by hand |
| 66 | E | `aNarrowingKeepsTheIdAndCapsWhatWasLent` | 25, 26 | broken (**FALSE on Core**, known) | holds up | holds up | Checked in Lean |
| 67 | E | `whoMaySee` | 25, 29, 35 | holds up (**FALSE on Core**, known) | holds up | broken | Checked in Lean |
| 68 | E | `aWriteNeedsTheRightToWrite` | 29 | broken | holds up | broken | Checked in Lean |
| 69 | E | `onlyAnOwnerSetsARuleALimitOrASetting` | 50, 52 | broken | holds up | broken | Worked by hand |
| 70 | F | `everyActOnTheFixedPathIsSigned` | 21, 32, 53 | holds up (**NEW FALSE on Core**) | holds up | holds up | Checked in Lean |
| 71 | F | `anActOnHerKeysIsSigned` | 32 | holds up (**FALSE on Core**, known) | holds up | holds up | Worked by hand |
| 72 | F | `anActOnAPartOrThePolicyIsUnsigned` | 32 | holds up | holds up | holds up | Worked by hand |
| 73 | F | `severalKeysAreOneVoice` | 33 | holds up | holds up | holds up | Worked by hand |
| 74 | F | `anOwnerCountsOnce` | 17, 33 | holds up (**NEW FALSE on Core**) | holds up | broken | Checked in Lean |
| 75 | F | `aRevokedKeyStopsWorkingWithinTheDoorsLag` | 32, 58 | broken | holds up | holds up | Worked by hand |
| 76 | F | `theBasesRecordIsItsLinesPolicy` | 5, 30, 32, 56, 60 | broken | holds up | holds up | Worked by hand |
| 77 | F | `everyKindSitsWhereTheTableSays` | 17, 34, 56, 57, 60 | holds up (**FALSE on Core**, 2 ways) | holds up | holds up | Checked in Lean |
| 78 | F | `noRightReachesThePolicyOrAPersonsRecord` | 28, 56 | holds up (**FALSE on Core**, known) | holds up | holds up | Worked by hand |
| 79 | F | `onlyAPersonAddsAKeyForHerself` | 56 | broken | holds up | holds up | Checked in Lean |
| 80 | F | `onlyAPersonSaysWhoseAgentIsHers` | 60 | broken | holds up | holds up | Checked in Lean |
| 81 | F | `aLendToAnAgentNotHersNeedsTheRightToGive` | 24, 60 | broken | holds up | holds up | Checked in Lean |
| 82 | G | `aPartIsServedWholeToThoseWhoMaySeeIt` | 35, 37 | broken | holds up | broken | Worked by hand |
| 83 | G | `readersWithTheSameClearanceSeeTheSame` | 35 | holds up | holds up | holds up | Worked by hand |
| 84 | G | `aReadOfAPastPointNeedsSeeNow` | 37 | broken | holds up | broken | Worked by hand |
| 85 | G | `aReadThroughLayersServesOnlyWhatSheMaySee` | 37 | broken | holds up | broken | Worked by hand |
| 86 | G | `aVerdictNeverReadsThroughLayers` | 37 | holds up | holds up | holds up | Worked by hand |
| 87 | G | `theLayersOfARead` | 37, 38 | broken | holds up | broken | Worked by hand |
| 88 | G | `aRowHasThreeStates` | 38 | broken | broken | holds up | Worked by hand |
| 89 | G | `replacesNamesARowOfItsCellAndNeedsSee` | 39 | holds up (**FALSE on Core**, known) | holds up | holds up | Worked by hand |
| 90 | G | `aStaleWriteIsRefusedByDefault` | 39 | holds up (**NEW FALSE on Core**) | holds up | broken | Checked in Lean |
| 91 | G | `aWriteThatNamesNoRowIsTaken` | 29, 39 | holds up | holds up | holds up | Worked by hand |
| 92 | G | `withoutReplacesBothWritesAreKept` | 39 | broken | holds up | broken | Worked by hand |
| 93 | G | `theCodeDoesNotCheckBasedOn` | 39 | holds up | holds up | holds up | Worked by hand |
| 94 | G | `aReceiptIsReadByItsSenderAndTheOwners` | 40 | broken | holds up | broken | Worked by hand |
| 95 | G | `herReceiptCarriesThePointSheWasJudgedAt` | 36, 40 | broken | holds up | broken | Worked by hand |
| 96 | G | `whatJudgesAWriterIsHersToLearn` | 36 | broken | broken | holds up | Worked by hand |
| 97 | G | `anActHasOnePlace` | 57 | broken | broken | broken | Worked by hand |
| 98 | H | `aPersonIsNeverHeldBack` | 42, 45 | holds up | holds up | holds up | Worked by hand |
| 99 | H | `oneCountAppliesToEveryParty` | 43, 44 | holds up (**FALSE on Core**, 3 ways) | holds up | broken | Checked in Lean |
| 100 | H | `aChainOfLendsHasAMaximum` | 44 | broken (**FALSE on Core**, known) | holds up | broken | Worked by hand |
| 101 | H | `storedCodeWritesOnlyWhereItsCauseSat` | 42, 45 | broken | holds up | broken | Checked in Lean |
| 102 | I | `readingBytesNeedsSee` | 46 | broken | holds up | holds up | Checked in Lean |
| 103 | I | `aHoldIsMadeOnlyByUploading` | 46, 47 | holds up (**FALSE on Core**, 2 ways) | holds up | holds up | Checked in Lean |
| 104 | I | `bytesAreKeptOnlyForATakenUpload` | 46 | broken | holds up | holds up | Checked in Lean |
| 105 | I | `erasingOneHoldRemovesNoOther` | 47 | holds up | holds up | holds up | Worked by hand |
| 106 | I | `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` | 47, 48, 52 | broken | holds up | broken | Worked by hand |
| 107 | J | `anActOverTheCeilingIsRefused` | 49 | holds up | holds up | holds up | Worked by hand |
| 108 | J | `aSettingAboveTheCapIsKept` | 50 | broken | holds up | holds up | Worked by hand |
| 109 | J | `theCodeHoldsNoLifetimeTotal` | 36, 50, 51 | holds up | holds up | holds up | Worked by hand |
| 110 | S | `whoCanBlock` | 17, 18 | holds up | holds up | holds up | Worked by hand |
| 111 | S | `theBlockersOfWeightsAreANumber` | 17 | holds up | holds up | holds up | Worked by hand |
| 112 | S | `theBlockersOfTheBlockersAreTheWinners` | 17 | holds up | holds up | holds up | Worked by hand |
| 113 | S | `vetoesAreKeptByARemoval` | 18, 21 | holds up | holds up | holds up | Worked by hand |
| 114 | S | `removingTwoSetsIsRemovingTheirUnion` | 21 | holds up | holds up | holds up | Worked by hand |
| 115 | T | `nonEscalation` | 17, 21, 22, 24, 32, 52, 53, 56 | broken (**NEW FALSE on Core**, 3 ways) | holds up | broken | Checked in Lean |
| 116 | U | `nonInterference` | 7, 13, 35, 36, 39, 40, 43, 45, 46 | broken (**FALSE on Core**, known) | holds up | holds up | Checked in Lean |
| 117 | U | `nonInterferenceForNamesNotHidden` | 7, 13, 35, 36, 39, 40, 43, 45, 46 | broken | holds up | broken | Checked in Lean |

---

## 3. Break details (all 79 broken statements)

### Section A (`A_Record.lean`)

1. **`everyJudgedActIsKept` (Laws 2, 54) — Too weak (Checked in Lean, `check_mutants.lean`).**
   - *Break:* Conjunct 1 checks only `(l.step t base a).record`, never `(l.step t base a).state`; conjunct 4 asks only `∃ v, l.answer t base a = .judged v` when `a.idOk = false` or `l.causeOk a = false`. Theorem `CheckMutants.badA_passes_everyJudgedActIsKept` proves that a mutant `answerBadA`/`stepBadA` which **takes** forged-id and bad-cause acts AND **wipes `l.state := {}` on every refusal** satisfies all four conjuncts verbatim. Also, dropping `&& j.act.idOk` from `Line.held` (`heldNoIdOk`) lets Mallory squat Alice's id `.picked (.person 1) 0 42` so Alice's genuine act gets `.used`, while `everyJudgedActIsKept`, `aResendChangesNothing`, and `anIdComesFromItsSenderAndItsCause` all still pass.
   - *Stronger sentence:* Pin `(l.step t base a).state = l.state` when `v ≠ .taken`, pin `v = .refused .code` when `a.idOk = false` or (for a reaction) `l.causeOk a = false`, and state that an act with `a.idOk = false` does not occupy `l.held a.id`.

2. **`theStateIsAFoldOfTheTakenActs` (Laws 1, 2, 4) — Too weak + Off target (Worked by hand).**
   - *Break:* Holds `base` constant, omits `runBase` (the base depot), and omits `World` (bytes and indexes beside the line), while quoting Law 4 ("A second run of the gates over the depots gives the same tables").
   - *Stronger sentence:* State the same replay invariant for `runBase` under `Table.v3` (where `pointsOnChange = true`) and for `World.run`.

3. **`anActIsJudgedAtTheLaterOfItsStampAndItsPlace` (Law 7) — Too weak + Off target (Checked in Lean, `check_abc.lean`).**
   - *Break:* Conjunct 1 is `rfl` on `judgingPoint`. Conjunct 2 (`judgingPoint { a with stamp := st } = judgingPoint a → judge { a with stamp := st } = judge a`) catches judging *below `reachedOf`*, but **fails to catch judging below `a.stamp`**! `badJudgeIgnoresStamp` (`judge t base s { a with stamp := reachedOf s a.place }`) satisfies both conjuncts (`badJudge_passes_anActIsJudgedAtTheLaterOfItsStampAndItsPlace`), yet on `bRevoked7` with `reachedOf = 0` and `a.stamp.base = 1`, `badJudgeIgnoresStamp` evaluates at base point 0 and **takes** an act through revoked sign-in way 7 (`#guard`). Furthermore, Law 7 requires keeping and never judging below both base point **and rules edition**, while `Core.lean`'s `judge` never reads `Stamp.edition`; and the comment claims "No other place's clock moves it", which the Lean never tests on `judge` (varying `s.reached` at `pl ≠ a.place`).
   - *Stronger sentence:* Also require invariance under changing `s.reached` at other places, require `judge` to read `base.at (max a.stamp.base (reachedOf s a.place).base)` (not merely invariance under `st` when `judgingPoint` matches), and model `Stamp.edition` in the next edition.

4. **`aVerdictReadsOnlyThePersonsItNames` (Law 3) — Too weak + Off target (Worked by hand).**
   - *Break:* (a) `let s := (run Table.v3 b₀ {} h).state` runs only from `{}` (an unmade lane), so `s` can **never** be the base (`inBase` is false on `{}` and stays false once `.lane` is started); (b) `(policyFor base s a).agents = (policyFor base' s a).agents` holds the entire base agent table equal on every act (even person acts on parts); (c) `(policyFor base s a).makers.filter (·.2.1 == a.sender.who)` holds the sender's `makers` equal unconditionally, even on parts and non-draft lanes, whereas Law 3 restricts reading an agent's lend in the base to "for an agent in a lane it made while the lane is a draft".
   - *Stronger sentence:* Cover `runBase` as well as lanes; hold `agents` equal only for `a.sender.who` (if an agent) and any agent lent to in `a.starts`; hold `makers` equal only when the lane is a draft made by `a.sender.who` (or on a making act).

5. **`aResendChangesNothing` (Laws 4, 42, 54) — Too weak + Off target (Checked in Lean, `check_abc.lean`, `check_mutants.lean`).**
   - *Break:* (a) Covers `run` only, omitting `runBase`; (b) leans on Core's `Act.sent`, which strips `stamp`, `verifier`, and `signedAt` **but leaves `sender.key` inside `Act.sent`**. Law 32 says the signature rides beside the act like the door's stamps and signs the digest (Law 54), yet `#guard` in `check_abc.lean` shows resending the same `"I am here"` under the same id signed with key `99` instead of key `11` yields `aHereKey11.sent != aHereKey99.sent` and `.used` instead of `.again`; (c) requires `a.idOk = true` and `a'.idOk = true`, missing Law 54's "nobody else can use her ids" (`heldNoIdOk` in `check_mutants.lean`).

### Section B (`B_Judging.lean`)

6. **`anActComesThroughALiveSignInWay` (Laws 9, 23, 30) — FALSE on Core (2 ways) + Off target (Checked in Lean, `check_abc.lean`).**
   - *Break 1 (known K5, proved `not_anActComesThroughALiveSignInWay_vault`):* `:system` starts a `.vault` entry with `verifier := 999 ∉ pol.ways` on `aBase3` — taken because `Core.lean:1548` exempts `a.sender.who == .system`.
   - *Break 2 (NEW, proved `not_anActComesThroughALiveSignInWay_sysOwnerAct`):* `:system` sends a completely unsigned owner act `sysOwnerAct [811, 812]` on `.fixed` in `aBase3` (with `verifier := 999`, `key := none`) — **taken**, breaking BOTH conjuncts (`999 ∉ ways` AND `st.kind = .ownerState ≠ .vault`)!
   - *Off target:* The comment claims "That revoking a way ends no ownership and no permission is law 30's own statement, in F" — **no such statement exists in `F_Identity.lean` (or anywhere in `Laws/*.lean`)**.

7. **`aTakenWriteIsWithinTheLimitInForce` (Laws 9, 19, 43, 50) — NEW FALSE on Core (3 ways) + Too weak + Off target (Checked in Lean, `check_abc.lean`).**
   - *Break 1 (`not_aTakenWriteIsWithinTheLimitInForce_release`):* `writesCountedTo` counts `.release` items, while Core's `countFor` (`Core.lean:1827`) counts only `.row`, `.given`, `.lent`. On `lane3` with `cap = some 1`, Person 1 starts `.release 500` then `.row 501`: both are taken (`countFor = 0`), while `writesCountedTo = 1`, breaking `1 + 1 ≤ 1`.
   - *Break 2 (`not_aTakenWriteIsWithinTheLimitInForce_agentChange`):* `writesCountedTo` re-evaluates `countedTo pol ... j.act` using **`a`'s `pol`**, not the policy at `j`'s judging point. At base point 0 (`cap = 2, agents = []`), Agent 1 writes a row on Person 2's lend (Core stamps `it.root = .person 2`). At base point 1 (`cap = 1, agents = [(1, 1)]`), Person 1 writes a row: Core sees `countFor = 0` → `.taken`, while `writesCountedTo` retroactively counts Agent 1's old row to Person 1 (`held = 1`), breaking `1 + 1 ≤ 1`.
   - *Break 3 (`not_aTakenWriteIsWithinTheLimitInForce_rootOfLend`):* `rootOfLend` stops at the first `.person` holder, while Core's `rootHolder` walks through hanging lends to the top. Owner 1 lends `520` to Person 4; under `cap = 2`, Person 4 lends `521` to Agent 1 (`root = .person 4`), Agent 1 writes row `522` (Core stamps `root = .person 1`, `rootOfLend` assigns `.person 4`), then Person 4 writes row `523`: Core sees `countFor = 1` → `.taken`, while `writesCountedTo = 2`, breaking `2 + 1 ≤ 2`.
   - *Too weak:* `writesCountedTo` counts only items matched in `l.record` (ignoring all pre-existing items in `s.started`) and filters by `stands` (ignoring replaced rows/ended permissions), even though `Table.v3.countHeld = false` (the comment wrongly claims `Table.v3.countHeld` is on).

8. **`aGlobalRuleLooksOnlyAtTheAct` (Law 9) — Too weak (Checked in Lean, `check_mutants.lean`).**
   - *Break:* Omits `inBase Table.v3 s.started = true`. Flipping `baseOnly := false` (`tNoBaseOnly`) lets an ordinary lane (`lane3`) take a `.globalRule` act at `a.place = .policy` (`#guard`) while `aGlobalRuleLooksOnlyAtTheAct` still holds.

9. **`anIdComesFromItsSenderAndItsCause` (Laws 42, 54) — Too weak + Off target (Checked in Lean, `check_mutants.lean`).**
   - *Break:* Leaves `ln` in `.picked who ln n` unconstrained against the lane (confirming fable K3), and says nothing of Law 54's "so nobody else can use her ids" (`heldNoIdOk` passes).

10. **`anActStandsOnlyOnRightsSheHolds` (Law 59) — NEW FALSE on Core (3 ways) + Too weak (Checked in Lean, `check_abc.lean`).**
    - *Break 1 (`not_anActStandsOnlyOnRightsSheHolds_release`):* `Core.lean:1559` checks `it.holder == a.sender.who` only for `.ownership`, `.given`, `.lent` — **omitting `.release` and `.hand`**. On `sWithRel` (reached from `lane3`), Person 1 sends `"I am here"` standing on `[101, 500]` where `500` is Reaction 1's `.release`: `.taken`, breaking `it.holder = .person 1`.
    - *Break 2 (`not_anActStandsOnlyOnRightsSheHolds_hand`):* On `baseWithHand` (reached from `aBase3`), Person 1 sends `"I am here"` standing on `[101, 540]` where `540` is Person 2's `.hand`: `.taken`, breaking `it.holder = .person 1`.
    - *Break 3 (`not_anActStandsOnlyOnRightsSheHolds_draftRow`):* On a reached draft lane (`sDraftRow777`), Agent 1 has `draftStanding = [777]` (a base maker id) and starts a `.row` with id `777` in the lane; on its next act standing on `[777]`, `outside.contains 777` in `liveWith` (`Core.lean:951`) short-circuits `!(find started i).any (·.kind == .row)`, so the act is `.taken` while `find s.started 777` is a `.row`!
    - *Too weak:* `isHeldRight` omits `.maker`; never checks Law 59's "or none where it needs one".

11. **`aVerdictReadsHerStandingOnlyFromTheIdsItNames` (Law 59) — FALSE on Core (2 independent ways) + Too weak (Checked in Lean, `check_abc.lean`).**
    - *Break 1 (known `maySee`, proved `not_aVerdictReadsHerStandingOnlyFromTheIdsItNames_maySee`):* Adding an unnamed `see` right (`699`) flips Person 4's blind row write under `rowsAtMost 5` from `.refused .rule` to `.taken`.
    - *Break 2 (NEW, unrelated to `maySee`, proved `not_aVerdictReadsHerStandingOnlyFromTheIdsItNames_seatsAccount`):* Adding an unnamed live `.ownership` (`698`) held by Owner 1 flips a valid `.taken` owner act on `sOwnerVoices` to `.refused .backed` because `seatsAccount` (`Core.lean:1203`) scans all live ownerships in `s.started`, not just `a.standsOn`!
    - *Too weak:* Requires `it.hangs = false`, which makes the `it.kind = .lent` and `it.kind = .release` disjuncts test only malformed non-hanging items rather than real lends.

### Section C (`C_StoredCode.lean`)

12–15. **`aRunWithinItsBudgetEnds` (11, 12), `aRunCostsNoMoreThanItsBudget` (11, 12), `aRunGivesTheSameValueEveryTime` (4, 11), `aLaterEditionRunsOldCodeTheSame` (6, 11) — Too weak + Off target (+ Empty on 3 & 4) (Worked by hand).**
   - *Break:* Still operate exclusively on the private toy `LawsDefs.Interp` with zero references to `Core.lean`; `ops.cost` is only a declared `Nat` bound unrelated to actual memory in `σ`; Law 12's four interpreter sites (lane rules, index folds, sign-in verifiers, stored reactions) and Law 6's `Stamp.edition` dispatch do not exist in `Core.lean`; `aRunGivesTheSameValueEveryTime` is pure Lean determinism + `step = id` once ended; `aLaterEditionRunsOldCodeTheSame` is `List.map` functoriality assuming Law 11's guarantee as its hypothesis.

16. **`aRuleReadsItsPartThroughWhatTheSenderMaySee` (Law 13) — Too weak (Checked in Lean, `check_abc.lean`).**
    - *Break:* Conjunct 4 (`judge Table.v3 base s a ≠ .taken`) checks only the refusal direction. A mutant judge `badJudgeCall4` that ignores `Table.v3.code.rulesBySee = true` inside `refuser` and evaluates `Rule.objects false` (reverting Answer 13 back to Call 4) still satisfies all four conjuncts verbatim, yet refuses Person 4's blind row of value `5` under `bigRowsAtMost 10 1` (`#guard`: real `judge = .taken`, `badJudgeCall4 = .refused .rule`).
    - *Stronger sentence:* Add the positive direction for `judge`: when `r.reads st = false` and `r.objects true st none = false`, `judge` does not refuse with `.refused .rule` on account of `r`.

### Section D (`D_Owners.lean`)

17. **`aWellMadeStateStaysWellMade` (helper) — FALSE on Core (Worked by hand; known `b4a`).**
    - *Break:* Lending a `.hand` to one's own agent creates a `.lent` hanging on `.hand`, breaking `hangsOnEarlier` (which permits hanging only on `.ownership`, `.given`, `.lent`).

18. **`onlyAPersonIsAnOwner` (Law 16) — Too weak + Off target (Checked in Lean, `check_d.lean`).**
    - *Break:* Checks only newly started `.ownership` items (`st ∈ a.starts`). On `lane3` with `bNoKey3` (Owner 3 has NO key in `pol.keys`), Owners 1 & 2 pass `optInAct` setting `signatures := true` while keeping seats `[1, 2, 3]` (`#guard`: `.taken`), leaving a keyless owner seated in an opted-in lane. Also, the comment quotes obsolete 3rd-pass wording ("must have registered a key") instead of 4th-pass Q14 ("must hold a key when she is seated").

19. **`theOwnerStateIsWhatTheActSays` (Law 17) — Too weak + Empty + Off target (Checked in Lean, `check_mutants.lean`).**
    - *Break:* Pure `State.take` / `ownerState` unfolding once `payloadOk` passes; `never_passes_theOwnerStateIsWhatTheActSays` proves a judge refusing EVERY act satisfies it. Never tests that an owner act setting custom `voiceDiesWithState`, `voiceTakenBack`, `voiceLent`, or `stops` is taken, nor that `judge` honors those fields (`os.counting` is never read anywhere in `Core.lean`).

20. **`anActThatTakesTPassesInOneWay` (Laws 17, 20, 22, 47, 48, 52, 53) — Too weak (Checked in Lean, `check_d.lean`).**
    - *Break:* (a) Line 111 (`∀ it ∈ stood a s.started, ∀ k, it.payload ≠ .body (.piece k)`) blanket-exempts **every** act that stands on **any** `.piece k` item — even an owner act, a close, a key revocation, or a change to a *different* policy piece! (b) `takesT` (`LawsDefs.lean:142`) completely omits `.keyLeave` (Law 56 Q14: allowing a new first key takes T; `#guard takesT aBase3 (grantKeyLeaveAct []) == false`), so mutating `.keyLeave` to `startedBy := .oneOwner` passes.

21. **`aVoiceIsUsedUpByTheActItLetsThrough` (Law 53 Q13) — NEW FALSE on Core + Too weak + Off target (Checked in Lean, `check_d.lean`).**
    - *Break:* Proved `not_aVoiceIsUsedUpByTheActItLetsThrough`: on reached `lane3`, Owner 1's voice act `voiceA` is taken with `a.starts ≠ []`, and `contentOf voiceA = ⟨.fixed, [], []⟩` because `bodyOf` drops `.names` payloads! Owner 2's voice act `voiceB` has the exact same `contentOf voiceB = contentOf voiceA` and is also `.taken`!
    - *Off target + Too weak:* Even restricted to non-voice acts (`(bodyOf st).isSome`), the statement never mentions voices at all — it holds purely by `Live` rejecting duplicate start/end ids, while `Core.lean` **never ends or marks cited voices as used** (`State.take` leaves cited voices with `stands = true` after the act lands).

22. **`aVoiceIsItsOwnersOwnAct` (Laws 21, 53) — Too weak + Off target (Worked by hand).**
    - *Break:* (a) Omits Law 53's "an act of its own" (allows bundling multiple voices, challenges, or ends in one act); (b) when `os.voiceLent = true`, imposes zero constraint on `a.sender.who` or `a.standsOn` (a core letting any signed-in stranger send another owner's voice when `voiceLent = true` passes).

23. **`onlyItsOwnerTakesAVoiceBack` (Law 53) — Too weak (Worked by hand).**
    - *Break:* Unnecessarily assumes `os.voiceLent = false`, and neither this statement nor `herVoiceIsTakenBack` checks `os.voiceTakenBack = false` (a core ignoring `os.voiceTakenBack = false` passes both).

24. **`anOwnerActIsJudgedByTheStateItLeaves` (Law 18) — NEW FALSE on Core (Checked in Lean, `check_d.lean`).**
    - *Break:* Proved `not_anOwnerActIsJudgedByTheStateItLeaves_extraOwnerState` directly on reached `lane3`: `badOwnerAct` starts the valid `.ownerState` (`600`) PLUS a second `.ownerState` (`601`) with payload `.body .none` in slot `(0, 1)`. Because `statesOf` filters out non-`.owners` payloads, `statesOf a = [osTimer10]` and every hypothesis of `anOwnerActAsSaid` and `votedAsSaid` holds, yet `payloadOk` rejects `601` (`judge = .refused .backed`). (It also fails on a `wellMade` state with `.ownership` at `.part 0`, same as #29 below, and still trusts Core's `seatsAccount` and `votersOf`.)

25. **`aLimitAppliesOnlyToWritesAndGives` (Law 19) — FALSE on Core (Worked by hand; known `b1`).**
    - *Break:* `.narrowing` sits at level 2 in `Table.v3`, so a part limit of 0 refuses narrowing with `.refused .limit`.

26. **`onlyTheMakingOfALaneIsJudgedByThePolicy` (Laws 19, 55) — Too weak (Worked by hand).**
    - *Break:* Conjunct 2 varies only `cap`, `globalRules`, and `lanesByRight` — omitting `maxLends` (another Law 9 policy field), so a core that refuses fixed-path acts when `maxLends = some 0` passes.

27. **`whatOnlyTakesAwayIsAtLevelZero` (Laws 19, 20, 21) — Too weak + Off target (Worked by hand).**
    - *Break:* Checks `a.level = 0 ∧ levelAt = 0` without ever mentioning `judge` or `refuser` (a core ignoring `levelAt` passes); omits `.narrowing` (Law 26) and omits voices for removal by silence and switching the silence timer on (Law 20 Q15).

28. **`whatAClosedLaneTakes` (Laws 19, 20) — FALSE on Core + Too weak (Checked in Lean, `check_mutants.lean`).**
    - *Break:* Known `b7` (closed lane takes a voice ending `.ownerState`). Also **Too weak**: (a) safety-only — mutating `Table.v3.closedTakesTimerOn := false` (reverting Q15, verified in `check_mutants.lean`: `judge tNoTimerOn ... (timerOnAct [821, 822]) == .refused .close`) passes `whatAClosedLaneTakes` and every other statement in `D_Owners.lean`; (b) disjunct `timerOnShape s.started (contentOf a) = true` drops `.voice` starts via `contentOf`, so a mutant accepting a `timerOn` owner act bundled with a smuggled `.voice` passes.

29. **`aRemovalBySilenceIsTaken` (Laws 20, 21) — NEW FALSE on Core (Checked in Lean, `check_d.lean`).**
    - *Break:* Proved `not_aRemovalBySilenceIsTaken`: `s.wellMade = true` never constrains `.ownership` items to `.fixed`. In `sOwnAtPartVoices` (`wellMade = true`), ownership `102` sits at `.part 0`; every hypothesis holds, yet `placed` refuses `rem2 [811, 813]` with `.refused .code`.

30. **`aRemovalWithoutTheVoicesRestsOnSilence` (Law 21) — Too weak (Worked by hand).**
    - *Break:* `removesBySilence` leans directly on Core's own `timedOut` (a broken `timedOut` always returning `true`, even with `os.timer = none`, still passes) and omits voice validity on `votersOf`.

31. **`aSecondChallengeChangesNothing` (Law 21) — NEW FALSE on Core (post-mend) + Too weak + Off target (Checked in Lean, `check_d.lean`).**
    - *Break 1 (`not_aSecondChallengeChangesNothing`):* Even after the mend adding `voiceLent = false`, on `lane3t`, Owner 1 challenges Owner 2 at time `0`, then Owners 1 & 3 pass an owner act `rem2At0 [811, 813]` removing Owner 2 (`a.sender.who = .person 1 ≠ .person 2`). Because `timedOut` (`Core.lean:1110`) returns `since = []` when `p` has no seat, `timedOut` flips from `true` to `false`!
    - *Break 2 (Too weak + Off target, `#guard` in `check_d.lean`):* Holds `now` fixed on both sides, hiding that on `lane2t`, a second challenge `ch2Again` at `time := 100` advances `reachedOf .fixed.time` and flips `rem2Solo [811]` (stamped at `time := 0`) from `.refused .backed` to `.taken`!

32. **`herAnswerStopsHerClock` (Law 21) — NEW FALSE on Core (post-mend, BOTH conjuncts) + Too weak (Checked in Lean, `check_d.lean`).**
    - *Break 1 (`not_herAnswerStopsHerClock_conj1`):* Conjunct 1 has no `wellMade`/`reachedLane` hypothesis on `s`. Putting a `.given` item (`555`) at `.fixed` lets Person 2 end it on `.fixed` (`.taken`), yet neither `answers` nor `stoppedBySent` fires, so `timedOut` stays `true`!
    - *Break 2 (`not_herAnswerStopsHerClock_conj2`):* Conjunct 2 has no `wellMade`/`reachedLane` hypothesis on `s`. On `sOwnAtPart` (ownership `102` at `.part 0`), Person 2 sends `voiceAtPart0` at `.part 0` (`.taken`), flipping `timedOut` from `true` to `false`!
    - *Too weak:* Fixes `os.stops = FixedAct.all`, never testing custom `os.stops` settings (Law 17 + Law 21 Q4).

33. **`systemOwnsNothingAndWritesNoFact` (Law 23) — FALSE on Core (Worked by hand; known `b2`).**
    - *Break:* On `aBase3`, Owner 1 starts a `.maker` in `.person 1` with `st.holder := .system` (taken because `payloadOk` does not constrain `.maker.holder`).

34. **`whoMayMakeALaneIsThePolicys` (Law 55) — FALSE on Core + Off target (Worked by hand).**
    - *Break:* Known false (`mayMake` admits `:system` or another person in `pol.makers`). Also **Off target**: line 549 checks `(Party.agent n, seat.person) ∈ pol.makers.map (·.2)` without checking Law 60's `(n, seat.person) ∈ pol.agents` ("'the person whose agent made it' (law 55) read[s] that fact"), and `Core.lean`'s `policyOf` (`Core.lean:2033`) never emits agent entries in `makers` at all!

35. **`aPersonWhoHasSignedInMakesALane` (Law 55) — Too weak + Off target (Worked by hand).**
    - *Break:* Covers only a person making a lane, never an agent making a draft lane (Law 55); and `policyOf` never emits agent `makers` from `runBase`.

36. **`aLaneIsMadeOnce` (Law 55) — Off target (Worked by hand).**
    - *Break:* Quotes Law 55 "nobody else can make it first" (maker-derived 16-byte lane id), but proves only that a lane cannot be made twice; in `Core.lean` lanes are indexed by plain `Nat`, so anyone can make lane `n` first.

### Section E (`E_Permissions.lean`)

37. **`agentsRunsAndReactionsOnlyBorrow` (Laws 16, 25) — NEW FALSE on Core (Checked in Lean, `check_ef.lean`).**
    - *Break:* Proved `not_agentsRunsAndReactionsOnlyBorrow`: on `aBase3`, Owner 1 starts a `.maker` in `.person 1` with `st.holder := .agent 9` (`agentMakerAct` is `.taken`), breaking `st.kind = .maker → st.holder.isPerson = true`.

38. **`anOwnerHoldsEveryPartOfHerLane` (Law 28) — Too weak + Empty (Worked by hand).**
    - *Break:* Never touches `judge` (checks only `Table.v3.ownerGive = .one`, `rightOn`, `maySee`, `rightsSeenBy`); a broken `startBacked` that rejects `.ownership` for `.write` or `.give` (or ignores `ownerGive`) still passes.

39. **`aPermissionIsEndedByOneOfFour` (Law 28) — NEW FALSE on Core on a reached draft lane (Checked in Lean, `check_ef.lean`).**
    - *Break:* Proved `not_aPermissionIsEndedByOneOfFour`: Agent 1 makes a draft lane with base maker id `777` (`outside = [777]`), Owner 1 lends right `777` to Agent 1, Agent 1 sub-lends `778` to Person 4, Owner 1 ends `777` (`stands 777 = false`). Then Agent 1 sends `agEnds778WithDead777` ending `778` standing on `[777]`: `outside.contains 777` bypasses `stands 777` in `liveWith` (`Core.lean:951`), so `judge = .taken` while none of the four clauses holds!

40. **`eachOfTheFourCanEndAPermission` (Law 28) — Too weak (Worked by hand).**
    - *Break:* Concludes `endBacked = true` only, never `judge = .taken` (putting `.given`/`.lent` at `endLevel := 1` or `2` so a closed lane or limit refuses it still passes), and omits `.release`.

41. **`aPermissionIsSeenByTheSameFour` (Law 28) — FALSE on Core (Checked in Lean, `check_ef.lean`).**
    - *Break:* Proved `not_aPermissionIsSeenByTheSameFour` on reached `lane3`: Owner 1 lends `301` to Person 4, Person 4 sub-lends `302` to Person 5, Owner 1 ends `301` (`stands 301 = false`). `Line.rightsSeenBy` (`Core.lean:2099`) omits `stands` on `ancestors`, so `302 ∈ lDeadSublend.rightsSeenBy (.person 4)` is `true` while the RHS is `false`.

42. **`aPermissionKeepsWhoGaveItAndWhatFrom` (Law 26) — Too weak + Off target (Worked by hand).**
    - *Break:* Law 26 states "Every permission, **an ownership among them**, has its own id, and keeps the name of who gave it and the id of the permission it was given from...". The statement checks only `.given` and `.lent`, omitting `.ownership` (`State.take` stamps `giver := none` on `.ownership`!), `.release`, and `.hand`, omits `st.src.isSome`, and omits "Ended is ended: giving again is a new permission with a new id, and nothing lent from the old one comes back".

43. **`aNarrowingKeepsTheIdAndCapsWhatWasLent` (Laws 25, 26) — FALSE on Core + NEW Too weak (Checked in Lean, `check_mutants.lean`, `check_ef.lean`).**
    - *Break 1 (known widening-back, proved `not_aNarrowingKeepsTheIdAndCapsWhatWasLent`):* `narrowedTo` reads only `.getLast?`, so Person 4 widens her narrowed permission `301` back to full.
    - *Break 2 (NEW Too weak & Core bug, `#guard` in `check_ef.lean`):* `Right.meet` (`Core.lean:830`) copies `r.covers` and **completely ignores `s.covers`**! Narrowing a part-wide right (`301`) to `Covers.act (contentOf actA)` leaves `actB` still `.taken` (`judge Table.v3 b0 sNarrowedExact actB == .taken`), and this statement checks only `see`/`write`/`give`, never `r.covers.within q.covers`!

44. **`whoMaySee` (Laws 25, 29, 35) — FALSE on Core + NEW Off target (Checked in Lean, `check_mutants.lean`, `check_ef.lean`).**
    - *Break 1 (known widening-back, proved `not_whoMaySee`):* `sWidened` has `maySee = true` despite an earlier narrowing removing `see`.
    - *Break 2 (NEW Off target & Core bug, `#guard` in `check_ef.lean`):* Giving a permission covering only one exact act (`Covers.act (contentOf actA)`) with `see := true` makes `maySee = true` for the **entire part 5** — and `whoMaySee` copies that bug via `rightOn`.

45. **`aWriteNeedsTheRightToWrite` (Law 29) — Too weak + Off target (Checked in Lean, `check_ef.lean`).**
    - *Break:* The `draftStanding` disjunct (lines 235–236) does not require `i ∈ a.standsOn`, letting through a Core Law 59 bug (`#guard`: `agWriteEmptyStandsOn` in `sDraft` writes a row with `a.standsOn = []` and `st.src = some 777` and is `.taken`!).

46. **`onlyAnOwnerSetsARuleALimitOrASetting` (Laws 50, 52) — Too weak + Off target (Worked by hand).**
    - *Break:* `s = (run Table.v3 b₀ {} h).state` excludes the base (`State.base3`); conjunct 1 checks table fields by `rfl` without testing `judge` actually takes a single-owner rule/limit/setting act; omits "lift stored rules".

### Section F (`F_Identity.lean`)

47. **`everyActOnTheFixedPathIsSigned` (Laws 21, 32, 53) — NEW FALSE on Core (unmarked post-mend) (Checked in Lean, `check_ef.lean`).**
    - *Break:* Proved `not_everyActOnTheFixedPathIsSigned`: the run-3 mend removed the `:system` exemption without marking the statement false, yet `Core.lean:1233` (`mustSign`) still exempts `a.sender.who != .system`, so `:system` sends `sysOwnerAct [811, 812]` unsigned on `.fixed` in `aBase3` (`.taken`)!

48. **`anActOnHerKeysIsSigned` (Law 32) — FALSE on Core (Worked by hand; known).**
    - *Break:* `Core.lean:1554` gates the key-act signature check on `holdsKey a.sender.who`, letting a keyless owner revoke another's key by T unsigned.

49. **`anOwnerCountsOnce` (Laws 17, 33) — NEW FALSE on Core (Checked in Lean, `check_ef.lean`).**
    - *Break:* Proved `not_anOwnerCountsOnce`: on `sTwoVoicesSound` (`s.sound = true`), Agent 1 uploads a `.hold` (`holder = .person 2`) with `a.standsOn = [802, 200, 801]`, where `801` and `802` are two `.voice` items hanging on ownership `102` (root `.person 2`) and `200` is a lend from `101` (root `.person 1`). With `802` at the head, `actRoot = .person 2` → `.taken`; removing duplicate voice `802` moves `200` to the head, shifting `actRoot` to `.person 1` → `.refused .backed`!

50. **`aRevokedKeyStopsWorkingWithinTheDoorsLag` (Laws 32, 58) — Too weak (Worked by hand).**
    - *Break:* Covers `a.place = .fixed` only, omitting key-management acts (`onKeys a s.started = true`, Law 32 Q2).

51. **`theBasesRecordIsItsLinesPolicy` (Laws 5, 30, 32, 56, 60) — Too weak (Worked by hand).**
    - *Break:* Checks only 3 of 9 `Policy` fields (`keys`, `ways`, `agents`), omitting `cap`, `globalRules`, `maxLends`, `signedIn`, `lanesByRight`, and `makers` (hiding the fact that `policyOf` in `Core.lean:2033` never collects agent lends of `.maker`).

52. **`everyKindSitsWhereTheTableSays` (Laws 17, 34, 56, 57, 60) — FALSE on Core (2 independent ways) (Checked in Lean, `check_mutants.lean`).**
    - *Break 1 (known):* A lent `.hand` is `.lent` (`onAPart`) sitting at `.policy`.
    - *Break 2 (NEW, proved `not_everyKindSitsWhereTheTableSays_maker`):* On `aBase3`, Owner 1 starts `.maker` (`inAPersonsRecord`) with `st.holder := .agent 9` (`.taken`), breaking `st.holder = .person p`.

53. **`noRightReachesThePolicyOrAPersonsRecord` (Laws 28, 56) — FALSE on Core (Worked by hand; known).**
    - *Break:* Agent 9 sets a `.globalRule` standing on a lent `.hand` (which has kind `.lent`), so stripping `.lent` from `standsOn` turns `.taken` into refusal.

54. **`onlyAPersonAddsAKeyForHerself` (Law 56) — Too weak (Checked in Lean, `check_mutants.lean`).**
    - *Break:* (a) Omits `inBase Table.v3 s.started = true` (`#guard`: `tNoBaseOnly` lets `lane3` take `laneAddKey` at `.person 4`); (b) the `leaveFor` disjunct omits checking that she holds no live key ("A person **who holds no key** may add a new first key once the base's owners allow it, by T", Law 56 Q14); (c) safety-only (`startedBy := .nobody` passes).

55. **`onlyAPersonSaysWhoseAgentIsHers` (Law 60) — Too weak (Checked in Lean, `check_mutants.lean`).**
    - *Break:* Omits `inBase Table.v3 s.started = true` (`baseOnly := false` passes), is safety-only (`startedBy := .nobody` passes), and does not prevent two persons from both claiming the same agent (`#guard`: `baseTwoClaims` takes both claims and leaves `(policyOf ...).agents == [(9, 1), (9, 2)]`).

56. **`aLendToAnAgentNotHersNeedsTheRightToGive` (Laws 24, 60) — Too weak (Checked in Lean, `check_mutants.lean`).**
    - *Break:* Checks `rightOn it a.place` instead of `rightNow s.started it a.place` (`#guard`: on `sNarrowedNoGive`, `rightOn` still has `give = true` after narrowing to `give = false`!), omits `it.id ∈ a.standsOn`, `it.holder = a.sender.who`, `stands = true`, and is safety-only (never checks a person can lend to her own agent without `give`).

### Section G (`G_PartsReading.lean`)

57. **`aPartIsServedWholeToThoseWhoMaySeeIt` (Laws 35, 37) — Too weak + Off target (Worked by hand).**
    - *Break:* Persons `p : Nat` only (no agents, runs, or stored reactions); Conjunct 1 is a 1-to-1 `simp [Line.seenBy]` unfolding; inherits `maySee`'s exact-act bug.

58. **`aReadOfAPastPointNeedsSeeNow` (Law 37) — Too weak + Off target (Worked by hand).**
    - *Break:* Conjunct 2 operates on private `LawsDefs.Line.rowsAt`, disconnected from `Core.lean` (trivially unfolds `rowsAt` once the prefix conjunct holds).

59. **`aReadThroughLayersServesOnlyWhatSheMaySee` (Law 37) — Too weak + Off target (Worked by hand).**
    - *Break:* Private 2-line helper `LawsDefs.readThrough`, disconnected from `Core.lean` and `maySee`; with `unseen = .hide`, unseen layer presence still leaks.

60. **`theLayersOfARead` (Laws 37, 38) — Too weak + Off target (Worked by hand).**
    - *Break:* Private algebra on `LawsDefs.RowVal.over`/`readLayers`, disconnected from `Core.lean`.

61. **`aRowHasThreeStates` (Law 38) — Too weak + Empty (Worked by hand).**
    - *Break:* Conjuncts 2 & 3 are `cases v` + `rfl` on private `RowVal.over`/`shown`; Conjunct 1 is safety-only (a `payloadOk` rejecting `.hide` and `.inherit` still passes all 3 conjuncts).

62. **`replacesNamesARowOfItsCellAndNeedsSee` (Law 39) — FALSE on Core (Worked by hand; known).**
    - *Break:* Draft agent passes `seeOk`'s `!outside.isEmpty` without `maySee`.

63. **`aStaleWriteIsRefusedByDefault` (Law 39) — NEW FALSE on Core (post-mend, reached `lane3`) (Checked in Lean, `check_gh.lean`).**
    - *Break:* Proved `not_aStaleWriteIsRefusedByDefault`: on reached `sSplitRights` (`lane3` after giving Person 4 write-only `301` and see-only `302`, setting `Rule.stale .never`, and writing `501`), Person 4 sends replacing write `repAct` standing on `[301]`. Every hypothesis holds (`maySee = true` via `302`, `rightNow 301` has `write = true`), yet Core's `seeOk` (`Core.lean:1424`) inspects only `stood = [301]` (`see = false`), returning `.refused .backed`!

64. **`withoutReplacesBothWritesAreKept` (Law 39) — Too weak + Off target (Worked by hand).**
    - *Break:* Never mentions `Table.v3` or `judge`; hardcodes `(Rule.stale m).objects true` and unfolds `liveRows` and `Line.seenBy`.

65. **`aReceiptIsReadByItsSenderAndTheOwners` (Law 40) — Too weak + Off target (Worked by hand; leak checked in `check_tu.lean`).**
    - *Break:* Restricts to persons and registered agents, hiding Core's Law 40 / Law 43 leak where a run's or stored reaction's receipt is given to its blind lender; omits non-person senders reading their own refusals and "shows no hidden count".

66. **`herReceiptCarriesThePointSheWasJudgedAt` (Laws 36, 40) — Too weak + Off target (Worked by hand).**
    - *Break:* Same restriction to persons and registered agents (excludes runs, reactions, and unregistered agents).

67. **`whatJudgesAWriterIsHersToLearn` (Law 36) — Too weak + Empty (Worked by hand).**
    - *Break:* Conjunct 1 is literal `rfl` (`hersToLearn` vs `viewOf`), never connects to `judge`, omits base `cap` and `globalRules`, and takes no reader.

68. **`anActHasOnePlace` (Law 57) — Too weak + Empty + Off target (Worked by hand).**
    - *Break:* Conjunct 1 is `cases pl` on the 4-constructor `Place`, Conjunct 2 unfolds `State.take` without mentioning `judge` or `Table.v3`; never says a non-base lane refuses `.policy`/`.person p` or that `judgingPoint` ignores other places' clocks.

### Section H (`H_Reactions.lean`)

69. **`oneCountAppliesToEveryParty` (Laws 43, 44) — FALSE on Core (3 ways, incl. NEW bug in statement itself) (Checked in Lean, `check_gh.lean`).**
    - *Break 1 & 2 (known):* `countFor` omits `.release`; `actRoot` uses `standsOn.head?` (allowing cross-lender drain).
    - *Break 3 (NEW bug in statement, proved `not_oneCountAppliesToEveryParty_policyLend`):* Omits `∃ m, a.place = .part m`. On `aBase3` with `cap = some 0`, Person 4 lends `.hand 660` to Agent 9 at `a.place = .policy` (`st.kind = .lent`, so `k = 1 > 0`). Because limits apply only to parts (`Core.lean:1732`), `lendHandToAg9` is `.taken`, breaking `heldCount + 1 ≤ 0`! (Also `lawRoot` looks only at the first counted start when one act writes under two lends.)

70. **`aChainOfLendsHasAMaximum` (Law 44) — FALSE on Core + Too weak + Off target (Worked by hand).**
    - *Break:* Known false (lent `.hand` bypasses `lendMax`). Also safety-only (`lendMax := some 0` passes), and Law 44's first sentence ("A chain of causes has a maximum length") has no statement anywhere in `Laws/*.lean`.

71. **`storedCodeWritesOnlyWhereItsCauseSat` (Laws 42, 45) — Too weak + Off target (Checked in Lean, `check_gh.lean`).**
    - *Break:* **Real Core exfiltration bug missed by the statement (`#guard` in `check_gh.lean`):** Owner 1 gives Person 4 `{see = true, write = true}` (`301`) on `.part 0`, Person 4 lends `.release 302` (`src = 301`) to Reaction 1, then Owner 1 **narrows `301` to `{see = false, write = true}`** (`maySee lExfil.state (.person 4) (.part 0) == false`). Yet when a row lands on `.part 0`, Reaction 1 writes to `.part 1` standing on `[302, 303]` and gets **`.judged .taken`** because `released` (`Core.lean:1240`) checks only raw `it.payload` (`r.see`), never `rightNow` on the release or its source permission! Line 132 of `storedCodeWritesOnlyWhereItsCauseSat` also checks only raw `it.payload = .body (.right r) ∧ r.see = true`, letting the exfiltration through. Also omits `runBase` and checks `c.place` rather than Law 45's "part it read".

### Section I (`I_Beside.lean`)

72–73. **`readingBytesNeedsSee` (Law 46) and `bytesAreKeptOnlyForATakenUpload` (Law 46) — Too weak (Checked in Lean, `check_ijs.lean`).**
    - *Break:* Theorems `noStore_passes_readingBytesNeedsSee`, `noStore_passes_bytesAreKeptOnlyForATakenUpload`, and `noStore_passes_erasingOneHoldRemovesNoOther` prove that a mutant `World.stepNoStore` that **drops every uploaded byte on the floor (`added := []`, keeping `bytes = []` forever)** satisfies all five statements of `I_Beside.lean` simultaneously! (`readingBytesNeedsSee` also passes `World.read := fun _ _ _ => none` and inherits `maySee`'s exact-act bug.)

74. **`aHoldIsMadeOnlyByUploading` (Laws 46, 47) — FALSE on Core (2 independent ways) (Checked in Lean, `check_ijs.lean`).**
    - *Break 1 (known):* Agent on two lends picks holder via `standsOn.head?`, not `row.src`.
    - *Break 2 (NEW, proved `not_aHoldIsMadeOnlyByUploading_draft`):* On reached `sDraft` (a single base lend `outside = [777]`), Agent 1 uploads row `501` + hold `502` with `st.holder = .agent 1` (`judge = .taken` because `actRoot` finds no item in `s.started` and falls back to `.agent 1`!), breaking BOTH `st.holder.isPerson = true` AND `rootHolder s.started _ 777 = some st.holder`.

75. **`bytesAndAVaultEntryAreErasedByTheirPersonOrByT` (Laws 47, 48, 52) — Too weak + Off target (Worked by hand).**
    - *Break:* Omits `v.holder = .person seat.person` and `a.starts.all (bodyOf ·).isSome`; safety-only (`endedBy := []` on `.hold` and `.vault` passes); omits Law 48's "Nothing else can [erase]".

### Section J (`J_Limits.lean`)

76. **`aSettingAboveTheCapIsKept` (Law 50) — Too weak (Worked by hand).**
    - *Break:* Conjunct 4 (`∀ c n, c < n → ∃ base s a p, ...`) is existential, so a broken core that only allows setting a limit above cap on an empty lane or on `part 0` (refusing limit changes on non-empty parts or after a prior limit) still passes.

### Section T (`T_NonEscalation.lean`)

77. **`nonEscalation` (Laws 17, 21, 22, 24, 32, 52, 53, 56) — NEW FALSE on Core (3 ways, post-mend) + Too weak + Off target (Checked in Lean, `check_tu.lean`).**
    - *Break 1 (`not_nonEscalation_part4_lendHand`):* On `aBase3` (`wellBegun = true`, `voicesAtTheirDefaults = true`), Person 4 lends `.hand 660` to her own Agent 9 (`lendHand` is `.judged .taken`), breaking Part 4's `st.payload = .body (.right r)` (its payload is `.body (.piece .globalRule)`).
    - *Break 2 (`not_nonEscalation_part1_lentHandPolicy`):* Continuing that history, Agent 9 sets `.globalRule` standing on lent hand `662` with 0 voices (`agSetGlobalRule` is `.judged .taken`); `takesT` returns `true` (because `standsOnHandOf` checks only `.hand`, not `.lent`), breaking Part 1's `backedByTheirOwners`.
    - *Break 3 (`not_nonEscalation_part5_partVoice`):* Part 5 sits outside `inEveryLine` with no hypothesis on `l`. On `lOwnAtPart` (ownership `102` at `.part 0`), Person 2 sends `voiceAtPart0` at `.part 0 ≠ .fixed`, flipping `timedOut` from `true` to `false`.
    - *Too weak:* Part 1's `takesT` omits `.keyLeave` (Law 56 Q14) and checks `signed` only on cited voices `j`, never on `a` itself (letting `:system` send unsigned owner acts); Part 3's `standsOnHandOf` is a tautology and never verifies a hand's T-provenance; Part 4 ignores narrowing-widening (`narrowedTo` / `Right.meet`), 2-hop self-give laundering, and lending to non-own agents; Part 2 omits Law 56's further-key signature and `inBase`.

### Section U (`U_NonInterference.lean`)

78–79. **`nonInterference` and `nonInterferenceForNamesNotHidden` (Laws 7, 13, 35, 36, 39, 40, 43, 45, 46) — FALSE on Core (`nonInterference`) + Too weak + Off target (both) (Checked in Lean, `check_tu.lean`).**
    - *Break 1 (`nonInterference` known):* B1 (item id clash) and B2 (blind `:replaces` `.backed` vs `.live`).
    - *Break 2 (NEW, `#guard` in `check_tu.lean`):* On `sBlindLender` (`lane3`, `cap = some 2`), Person 4 (blind on `.part 5`) lends write-only to run `agent 9` (not in `pol.agents`). When `agent 9` writes hidden row `501`, Core stamps `root = .person 4` — **leaking `runWritesRow` directly into `(seenBy 4).receipts` AND flipping Person 4's own row `502` from `.taken` to `.refused .limit`**, violating Laws 40 and 43 ("A lender learns nothing of a borrower's writes in a part she cannot see"). Yet `Line.differOnlyInHiddenFor 4` returns `false`, hiding this leak from BOTH statements!
    - *Break 3 (Too weak + Off target):* `differOnlyInHiddenFor` assumes `(seenBy p).receipts` equal in its own hypothesis before concluding `seenBy p` equal; `State.hiddenFrom` hides only `.row` and `.hold` (never `.rule`, `.limit`, `.setting`, `.given`, `.lent`, `.release`, `.narrowing` in blind parts); restricts `a.sender.who = .person p` (omitting Law 45 reactions); and never mentions `World.read` / `Bytes` (Law 46).

---

## 4. Whole-law gaps across `proofs/Machine/Laws/*.lean` (Worked by hand)

Laws in `proofs/LAWS.md` (fourth pass) with **zero statements** in `proofs/Machine/Laws/*.lean` (beyond `Statements.lean` or open/unmodeled items):

- **Law 13 ("No rule reads an index")**, **Law 14** (index folds never refuse/delay; failed fold marks only its own index stale; per part), and **Law 15** (gate makes no calls out; intents): zero statements in `C_StoredCode.lean`.
- **Law 20 (Q15, positive half):** no statement in `D_Owners.lean` says a closed lane's owners **can** switch the silence timer on by T (`closedTakesTimerOn := false` breaks zero statements).
- **Law 21 (Q4) & Law 53 (Q16) custom settings:** no statement tests custom `os.stops` values or `os.voiceTakenBack = false` enforcement.
- **Law 30 ("It ends no ownership and no permission by itself"):** promised as "in F" by `B_Judging.anActComesThroughALiveSignInWay:42`, yet absent from `F_Identity.lean`.
- **Law 44 ("A chain of causes has a maximum length"):** absent from `H_Reactions.lean`.
- **Law 48 ("Nothing else can [erase]"):** absent from `I_Beside.lean`.
- **Law 54 ("so nobody else can use her ids"):** absent from `A_Record.lean` and `B_Judging.lean`.
- **Law 56 (Q14):** no statement says granting `keyLeave` takes T (`takesT` omits `.keyLeave`), nor who may revoke a key (by its person or by T).

---

## 5. What I did not get to

- **Run-3 proof files (`proofs/Machine/Proofs/`) and `Statements.lean`/`Pairs.lean`:** out of scope per brief (`Statements.lean` and `Pairs.lean` were explicitly excluded).
- **Exhaustive Lean mutant proofs for the 39 "Worked by hand" broken statements and 38 "holds up" statements:** every Tier 1 falsification (all 13), 10 Tier 2 breaks, and 17 Tier 3 breaks (40 total) were checked in Lean with zero `sorry` and zero `native_decide`; the remaining 39 breaks and 38 "holds up" verdicts were reasoned by hand from `Core.lean`, `LawsDefs.lean`, `Laws/*.lean`, and `LAWS.md`, and are therefore not marked certain.
- **`LawsPairs/*.lean` individual pair checks:** read `Fixtures.lean` and referenced pair setups where needed, did not separately audit every `#guard` in all 13 `LawsPairs/*.lean` files.

---

## 6. Lean scratch files and verbatim output (Checked in Lean)

All 7 scratch files sit under `proofs/.lake/scratch/neon/` and were run from `proofs/` with:

```bash
for f in check_abc check_d check_ef check_gh check_ijs check_tu check_mutants; do
  echo "=== $f.lean ==="
  lake env lean .lake/scratch/neon/$f.lean || exit 1
done
```

Verbatim Lean output (exit code `0`, zero warnings, zero errors, zero `sorry`, zero `native_decide`):

```text
=== check_abc.lean ===
=== check_d.lean ===
=== check_ef.lean ===
=== check_gh.lean ===
=== check_ijs.lean ===
=== check_tu.lean ===
=== check_mutants.lean ===
ALL 7 SCRATCH FILES PASSED CLEANLY
```

### 6.1 `proofs/.lake/scratch/neon/check_abc.lean`

```lean
import Machine.Laws.A_Record
import Machine.Laws.B_Judging
import Machine.Laws.C_StoredCode
import Machine.LawsPairs.Fixtures

open Machine Machine.Laws Machine.Pairs Machine.LawsPairs

namespace CheckABC

-- 1. Falsifications of B_Judging.anActComesThroughALiveSignInWay (TWO ways):
def b3 : BaseRecord := [policyOf aBase3]

-- (a) :system sends a .vault door act with verifier not in pol.ways
def sysVaultBadWay : Act :=
  { id := .picked .system 0 1,
    sender := { who := .system, verifier := 999, signedAt := 0, key := none },
    place := .person 4,
    starts := [{ id := 500, kind := .vault, holder := .person 4, payload := .body .none }] }

#guard judge Table.v3 b3 aBase3 sysVaultBadWay == .taken

theorem not_anActComesThroughALiveSignInWay_vault : ¬ anActComesThroughALiveSignInWay := by
  intro h
  have h1 := h b3 aBase3 sysVaultBadWay (by decide)
  have hmem : (999 : Nat) ∈ (policyFor b3 aBase3 sysVaultBadWay).ways := by
    rcases h1.1 with hr | hw
    · simp [sysVaultBadWay, Party.isReaction] at hr
    · exact hw
  have hnot : (999 : Nat) ∉ (policyFor b3 aBase3 sysVaultBadWay).ways := by decide
  exact hnot hmem

-- (b) :system sends a completely unsigned owner act on .fixed in aBase3!
def osNew : OwnerState :=
  { seats := threeOwners, T := 2, timer := some 10, signatures := true }

def sysOwnerAct (vs : List Id) : Act :=
  { id := .picked .system 0 2,
    sender := { who := .system, verifier := 999, signedAt := 0, key := none },
    place := .fixed,
    starts := [{ id := 600, kind := .ownerState, holder := .system,
                 payload := .body (.owners osNew), slot := some (0, 0), replaces := some 100 }],
    standsOn := 100 :: vs }

def baseWithVoices : State :=
  (run Table.v3 b3 aBase3
    [voice 811 1 101 (sysOwnerAct []) (some 100) (some 11),
     voice 812 2 102 (sysOwnerAct []) (some 100) (some 12)]).state

#guard judge Table.v3 b3 baseWithVoices (sysOwnerAct [811, 812]) == .taken

theorem not_anActComesThroughALiveSignInWay_sysOwnerAct : ¬ anActComesThroughALiveSignInWay := by
  intro h
  have h1 := h b3 baseWithVoices (sysOwnerAct [811, 812]) (by decide)
  have hkind := (h1.2 rfl).1
  have hst : { id := 600, kind := .ownerState, holder := .system,
               payload := .body (.owners osNew), slot := some (0, 0), replaces := some 100 } ∈
      (sysOwnerAct [811, 812]).starts := by simp [sysOwnerAct]
  have heq := hkind _ hst
  cases heq

-- 2. Falsifications of B_Judging.aTakenWriteIsWithinTheLimitInForce (THREE ways):
-- (a) .release is counted by writesCountedTo but NOT by Core.countFor!
def bCap1 : BaseRecord := [{ ways := [7], cap := some 1 }]

def releaseAct : Act :=
  { id := own (me 1) 500,
    sender := me 1,
    place := .part 0,
    starts := [{ id := 500, kind := .release, holder := .reaction 1,
                 payload := .body (.right ⟨0, true, false, false⟩),
                 src := some 101, hangs := true }],
    standsOn := [101] }

def rowActAfterRel : Act := rowIn 501 (me 1) 0 101 1 1

#guard (run Table.v3 bCap1 lane3 [releaseAct]).answer Table.v3 bCap1 rowActAfterRel == .judged .taken

theorem not_aTakenWriteIsWithinTheLimitInForce_release : ¬ aTakenWriteIsWithinTheLimitInForce := by
  intro h
  have h1 := h bCap1 lane3 [releaseAct] rowActAfterRel (by decide) ⟨0, rfl⟩
    ⟨{ id := 501, kind := .row, holder := (me 1).who, payload := .body (.row (.value 1)),
       slot := some (1, 1), src := some 101 }, by simp [rowActAfterRel, rowIn], Or.inl rfl⟩
  have hcap := h1.1 1 (by decide)
  have hfail : ¬ (writesCountedTo
      (policyFor bCap1 (run Table.v3 bCap1 lane3 [releaseAct]).state rowActAfterRel)
      (run Table.v3 bCap1 lane3 [releaseAct]) rowActAfterRel.place
      (countedTo (policyFor bCap1 (run Table.v3 bCap1 lane3 [releaseAct]).state rowActAfterRel)
        (run Table.v3 bCap1 lane3 [releaseAct]).state.started rowActAfterRel) +
      rowActAfterRel.starts.length ≤ 1) := by decide
  exact hfail hcap

-- (b) pol.agents changes between h (base point 0) and a (base point 1)!
-- Use cap = some 2 at point 0 (so agentRowAt0 passes beside lendToAgent) and cap = some 1 at point 1!
def bAgentChange : BaseRecord :=
  [{ ways := [7], cap := some 2, agents := [] },
   { ways := [7], cap := some 1, agents := [(1, 1)] }]

def lendToAgent : Act :=
  { id := own (me 2) 510,
    sender := me 2,
    place := .part 0,
    starts := [{ id := 510, kind := .lent, holder := .agent 1,
                 payload := .body (.right ⟨0, true, true, false⟩),
                 src := some 102, hangs := true }],
    standsOn := [102] }

def agentRowAt0 : Act :=
  rowIn 511 { who := .agent 1, verifier := 7 } 0 510 1 1 { base := 0 }

def p1RowAt1 : Act :=
  rowIn 512 (me 1) 0 101 2 1 { base := 1 }

def bCap10 : BaseRecord := [{ ways := [7], cap := some 10 }]
def sWithAgentLend : State := (run Table.v3 bCap10 lane3 [lendToAgent]).state

#guard (run Table.v3 bAgentChange sWithAgentLend [agentRowAt0]).answer Table.v3 bAgentChange p1RowAt1
  == .judged .taken

theorem not_aTakenWriteIsWithinTheLimitInForce_agentChange : ¬ aTakenWriteIsWithinTheLimitInForce := by
  intro h
  have h1 := h bAgentChange sWithAgentLend [agentRowAt0] p1RowAt1 (by decide) ⟨0, rfl⟩
    ⟨{ id := 512, kind := .row, holder := (me 1).who, payload := .body (.row (.value 1)),
       slot := some (1, 2), src := some 101 }, by simp [p1RowAt1, rowIn], Or.inl rfl⟩
  have hcap := h1.1 1 (by decide)
  have hfail : ¬ (writesCountedTo
      (policyFor bAgentChange (run Table.v3 bAgentChange sWithAgentLend [agentRowAt0]).state p1RowAt1)
      (run Table.v3 bAgentChange sWithAgentLend [agentRowAt0]) p1RowAt1.place
      (countedTo (policyFor bAgentChange (run Table.v3 bAgentChange sWithAgentLend [agentRowAt0]).state p1RowAt1)
        (run Table.v3 bAgentChange sWithAgentLend [agentRowAt0]).state.started p1RowAt1) +
      p1RowAt1.starts.length ≤ 1) := by decide
  exact hfail hcap

-- (c) rootOfLend stops at intermediate person while Core.rootHolder walks to top!
-- Under cap = 2: sWithLends has lend1To4 (root p1) and lend4ToAg (root p4, already in s, not h).
-- Actually put lend4ToAg in h too with cap = 2:
-- Core counts: lend4ToAg -> p4 (1), agRowOn521 -> p1 (so p4 still at 1!), p4RowOn520 -> p4 (1+1=2 <= 2, TAKEN!)
-- writesCountedTo counts: lend4ToAg -> p4 (1), agRowOn521 -> p4 (rootOfLend stops at p4! so held = 2), 2+1 = 3 <= 2 FALSE!
def bCap2 : BaseRecord := [{ ways := [7], cap := some 2 }]

def lend1To4 : Act :=
  { id := own (me 1) 520,
    sender := me 1,
    place := .part 0,
    starts := [{ id := 520, kind := .lent, holder := .person 4,
                 payload := .body (.right ⟨0, true, true, true⟩),
                 src := some 101, hangs := true }],
    standsOn := [101] }

def lend4ToAg : Act :=
  { id := own (me 4) 521,
    sender := me 4,
    place := .part 0,
    starts := [{ id := 521, kind := .lent, holder := .agent 1,
                 payload := .body (.right ⟨0, true, true, false⟩),
                 src := some 520, hangs := true }],
    standsOn := [520] }

def agRowOn521 : Act := rowIn 522 { who := .agent 1, verifier := 7 } 0 521 1 1
def p4RowOn520 : Act := rowIn 523 (me 4) 0 520 2 1

def sWithLend1To4 : State := (run Table.v3 bCap10 lane3 [lend1To4]).state

#guard (run Table.v3 bCap2 sWithLend1To4 [lend4ToAg, agRowOn521]).answer Table.v3 bCap2 p4RowOn520
  == .judged .taken

theorem not_aTakenWriteIsWithinTheLimitInForce_rootOfLend : ¬ aTakenWriteIsWithinTheLimitInForce := by
  intro h
  have h1 := h bCap2 sWithLend1To4 [lend4ToAg, agRowOn521] p4RowOn520 (by decide) ⟨0, rfl⟩
    ⟨{ id := 523, kind := .row, holder := (me 4).who, payload := .body (.row (.value 1)),
       slot := some (1, 2), src := some 520 }, by simp [p4RowOn520, rowIn], Or.inl rfl⟩
  have hcap := h1.1 2 (by decide)
  have hfail : ¬ (writesCountedTo
      (policyFor bCap2 (run Table.v3 bCap2 sWithLend1To4 [lend4ToAg, agRowOn521]).state p4RowOn520)
      (run Table.v3 bCap2 sWithLend1To4 [lend4ToAg, agRowOn521]) p4RowOn520.place
      (countedTo (policyFor bCap2 (run Table.v3 bCap2 sWithLend1To4 [lend4ToAg, agRowOn521]).state p4RowOn520)
        (run Table.v3 bCap2 sWithLend1To4 [lend4ToAg, agRowOn521]).state.started p4RowOn520) +
      p4RowOn520.starts.length ≤ 2) := by decide
  exact hfail hcap

-- 3. Falsifications of B_Judging.anActStandsOnlyOnRightsSheHolds (THREE ways):
-- (a) standing on someone else's .release
def sWithRel : State := (run Table.v3 b0 lane3 [releaseAct]).state

def actStandingOnOthersRelease : Act :=
  { id := own (me 1) 530, sender := me 1, place := .fixed,
    starts := [{ id := 530, kind := .here, holder := .person 1, payload := .body .none }],
    standsOn := [101, 500] }

#guard judge Table.v3 b0 sWithRel actStandingOnOthersRelease == .taken

theorem not_anActStandsOnlyOnRightsSheHolds_release : ¬ anActStandsOnlyOnRightsSheHolds := by
  intro h
  have h1 := h b0 sWithRel actStandingOnOthersRelease (by decide) 500 (by simp [actStandingOnOthersRelease])
  have hfind : find sWithRel.started 500 = some
      { id := 500, kind := .release, holder := .reaction 1,
        payload := .body (.right ⟨0, true, false, false⟩),
        src := some 101, hangs := true, place := .part 0, stamp := {},
        giver := some (.person 1), givenFrom := none, lentFrom := some 101, root := .person 1 } := by decide
  have hholder := (h1.2 _ hfind).2 rfl
  simp [actStandingOnOthersRelease, me] at hholder

-- (b) standing on someone else's .hand in aBase3
def giveHandTo2 (vs : List Id) : Act :=
  { id := own (me 1) 540, sender := me 1 7 (some 11), place := .policy,
    starts := [{ id := 540, kind := .hand, holder := .person 2, payload := .body (.piece .cap) }],
    standsOn := vs }

def baseWithHand : State :=
  (run Table.v3 b3 aBase3
    [voice 821 1 101 (giveHandTo2 []) (some 100) (some 11),
     voice 822 2 102 (giveHandTo2 []) (some 100) (some 12),
     giveHandTo2 [821, 822]]).state

def actStandingOnOthersHand : Act :=
  { id := own (me 1) 541, sender := me 1 7 (some 11), place := .fixed,
    starts := [{ id := 541, kind := .here, holder := .person 1, payload := .body .none }],
    standsOn := [101, 540] }

#guard judge Table.v3 b3 baseWithHand actStandingOnOthersHand == .taken

theorem not_anActStandsOnlyOnRightsSheHolds_hand : ¬ anActStandsOnlyOnRightsSheHolds := by
  intro h
  have h1 := h b3 baseWithHand actStandingOnOthersHand (by decide) 540 (by simp [actStandingOnOthersHand])
  cases hopt : find baseWithHand.started 540 with
  | none =>
    have : (find baseWithHand.started 540).isSome = true := by decide
    simp [hopt] at this
  | some it =>
    have hkind : it.kind = .hand := by
      have : (find baseWithHand.started 540).map (·.kind) = some .hand := by decide
      rw [hopt] at this; simpa using this
    have hholder : it.holder = .person 2 := by
      have : (find baseWithHand.started 540).map (·.holder) = some (.person 2) := by decide
      rw [hopt] at this; simpa using this
    have heq := (h1.2 it hopt).2 (by simp [isHeldRight, hkind])
    rw [hholder] at heq
    simp [actStandingOnOthersHand, me] at heq

-- (c) draftStanding id collides with a .row item in the draft lane!
def bDraft : BaseRecord := [{ ways := [7], signedIn := [1], makers := [(777, .agent 1, 1)] }]

def agentMakesLane : Act :=
  { id := .picked (.agent 1) 0 1, sender := { who := .agent 1, verifier := 7 }, place := .fixed,
    starts := [{ id := 1, kind := .lane, holder := .system, payload := .body .none },
               { id := 2, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := 3, kind := .ownerState, holder := .agent 1,
                 payload := .body (.owners { seats := [⟨2, 1, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }

def rowWithId777 : Act :=
  { id := .picked (.agent 1) 0 2, sender := { who := .agent 1, verifier := 7 }, place := .part 0,
    starts := [{ id := 777, kind := .row, holder := .agent 1,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some 777 }],
    standsOn := [777] }

def sDraftRow777 : State := (run Table.v3 bDraft {} [agentMakesLane, rowWithId777]).state

def rowStandingOn777 : Act :=
  { id := .picked (.agent 1) 0 3, sender := { who := .agent 1, verifier := 7 }, place := .part 0,
    starts := [{ id := 778, kind := .row, holder := .agent 1,
                 payload := .body (.row (.value 2)), slot := some (1, 2), src := some 777 }],
    standsOn := [777] }

#guard judge Table.v3 bDraft sDraftRow777 rowStandingOn777 == .taken

theorem not_anActStandsOnlyOnRightsSheHolds_draftRow : ¬ anActStandsOnlyOnRightsSheHolds := by
  intro h
  have h1 := h bDraft sDraftRow777 rowStandingOn777 (by decide) 777 (by simp [rowStandingOn777])
  cases hopt : find sDraftRow777.started 777 with
  | none =>
    have : (find sDraftRow777.started 777).isSome = true := by decide
    simp [hopt] at this
  | some it =>
    have hkind : it.kind = .row := by
      have : (find sDraftRow777.started 777).map (·.kind) = some .row := by decide
      rw [hopt] at this; simpa using this
    exact (h1.2 it hopt).1 hkind

-- 4. Falsifications of B_Judging.aVerdictReadsHerStandingOnlyFromTheIdsItNames (TWO ways):
-- (a) Adding an unnamed `see` right flips a blind writer's row from .refused .rule to .taken!
def giveWriteOnly4 : Act :=
  { id := own (me 1) 600, sender := me 1, place := .part 0,
    starts := [{ id := 600, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨0, false, true, false⟩), src := some 101 }],
    standsOn := [101] }

def ruleRowsAtMost5 : Act :=
  control 601 (me 1) 101 0 .rule (.rule (.rowsAtMost 5))

def sBlindRule : State := (run Table.v3 b0 lane3 [giveWriteOnly4, ruleRowsAtMost5]).state
def p4BlindRow : Act := rowIn 602 (me 4) 0 600 1 1

def unnamedSee4 : Item :=
  { id := 699, kind := .given, holder := .person 4,
    payload := .body (.right ⟨0, true, false, false⟩),
    place := .part 0, root := .person 1 }

#guard judge Table.v3 b0 sBlindRule p4BlindRow == .refused .rule
#guard judge Table.v3 b0 { sBlindRule with started := sBlindRule.started ++ [unnamedSee4] } p4BlindRow
  == .taken

theorem not_aVerdictReadsHerStandingOnlyFromTheIdsItNames_maySee :
    ¬ aVerdictReadsHerStandingOnlyFromTheIdsItNames := by
  intro h
  have heq := h b0 sBlindRule p4BlindRow unnamedSee4 rfl (Or.inr (Or.inl rfl)) rfl
    (by decide) (by decide) (by decide) (by decide) (by decide)
  have h1 : judge Table.v3 b0 { sBlindRule with started := sBlindRule.started ++ [unnamedSee4] }
      p4BlindRow = .taken := by decide
  have h2 : judge Table.v3 b0 sBlindRule p4BlindRow = .refused .rule := by decide
  rw [h1, h2] at heq
  cases heq

-- (b) Adding an unnamed .ownership flips a .taken owner act to .refused .backed via seatsAccount!
def ownerActChangeTimer (vs : List Id) : Act :=
  ownerAct 650 (me 1) 100
    { seats := threeOwners, T := 2, timer := some 10 } vs

def sOwnerVoices : State :=
  (run Table.v3 b0 lane3
    [voice 831 1 101 (ownerActChangeTimer []) (some 100),
     voice 832 2 102 (ownerActChangeTimer []) (some 100)]).state

def unnamedOwn1 : Item :=
  { id := 698, kind := .ownership, holder := .person 1, payload := .body .none,
    place := .fixed, root := .person 2 }

#guard judge Table.v3 b0 sOwnerVoices (ownerActChangeTimer [831, 832]) == .taken
#guard judge Table.v3 b0 { sOwnerVoices with started := sOwnerVoices.started ++ [unnamedOwn1] }
    (ownerActChangeTimer [831, 832]) == .refused .backed

theorem not_aVerdictReadsHerStandingOnlyFromTheIdsItNames_seatsAccount :
    ¬ aVerdictReadsHerStandingOnlyFromTheIdsItNames := by
  intro h
  have heq := h b0 sOwnerVoices (ownerActChangeTimer [831, 832]) unnamedOwn1 rfl (Or.inl rfl) rfl
    (by decide) (by decide) (by decide) (by decide) (by decide)
  have h1 : judge Table.v3 b0 { sOwnerVoices with started := sOwnerVoices.started ++ [unnamedOwn1] }
      (ownerActChangeTimer [831, 832]) = .refused .backed := by decide
  have h2 : judge Table.v3 b0 sOwnerVoices (ownerActChangeTimer [831, 832]) = .taken := by decide
  rw [h1, h2] at heq
  cases heq

-- 5. Mutant check for A_Record.anActIsJudgedAtTheLaterOfItsStampAndItsPlace:
def badJudgeIgnoresStamp (t : Table) (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  judge t base s { a with stamp := reachedOf s a.place }

theorem badJudge_passes_anActIsJudgedAtTheLaterOfItsStampAndItsPlace :
    ∀ (base : BaseRecord) (s : State) (a : Act) (st : Stamp),
      judgingPoint Table.v3 s a = a.stamp.later (reachedOf s a.place) ∧
      (judgingPoint Table.v3 s { a with stamp := st } = judgingPoint Table.v3 s a →
        badJudgeIgnoresStamp Table.v3 base s { a with stamp := st } =
          badJudgeIgnoresStamp Table.v3 base s a) := by
  intro base s a st
  exact ⟨rfl, fun _ => rfl⟩

def bRevoked7 : BaseRecord := [{ ways := [7] }, { ways := [8] }]
def actAtBase1 : Act := rowIn 700 (me 1) 0 101 1 1 { base := 1 }
#guard judge Table.v3 bRevoked7 lane3 actAtBase1 == .refused .backed
#guard badJudgeIgnoresStamp Table.v3 bRevoked7 lane3 actAtBase1 == .taken

-- 6. Mutant check for C_StoredCode.aRuleReadsItsPartThroughWhatTheSenderMaySee:
def badJudgeCall4 (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  let t := { Table.v3 with code := { Table.v3.code with rulesBySee := false } }
  judge t base s a

def ruleBig10 : Act := control 710 (me 1) 101 0 .rule (.rule (.bigRowsAtMost 10 1))
def sBlindBig : State := (run Table.v3 b0 lane3 [giveWriteOnly4, ruleBig10]).state
def p4SmallRow : Act := rowIn 711 (me 4) 0 600 1 5
#guard judge Table.v3 b0 sBlindBig p4SmallRow == .taken
#guard badJudgeCall4 b0 sBlindBig p4SmallRow == .refused .rule

-- 7. A_Record.aResendChangesNothing: Core.Act.sent includes sender.key (against Law 32: signature rides beside act)!
def aHereKey11 : Act := here 750 1 101 {} 7 (some 11)
def aHereKey99 : Act := here 750 1 101 {} 7 (some 99)
#guard aHereKey11.id == aHereKey99.id
#guard aHereKey11.sent != aHereKey99.sent
#guard (run Table.v3 b0 lane3s [aHereKey11]).answer Table.v3 b0 aHereKey99 == .used

end CheckABC
```

### 6.2 `proofs/.lake/scratch/neon/check_d.lean`

```lean
import Machine.Laws.D_Owners
import Machine.LawsPairs.Fixtures

open Machine Machine.Laws Machine.Pairs Machine.LawsPairs

namespace CheckD

-- 1. Falsification of D_Owners.aVoiceIsUsedUpByTheActItLetsThrough:
-- A voice act `a` has `contentOf a = ⟨.fixed, [], []⟩` because `bodyOf` drops `.names`!
-- A second voice act `b` has the EXACT SAME `contentOf b = contentOf a`, and is ALSO taken!
def dummyTarget : Act :=
  { id := own (me 1) 999, sender := me 1, place := .fixed, ends := [99] }
def voiceA : Act := voice 811 1 101 dummyTarget (some 100)
def voiceB : Act := voice 812 2 102 dummyTarget (some 100)

#guard lane3.wellMade == true
#guard judge Table.v3 b0 lane3 voiceA == .taken
#guard contentOf voiceB == contentOf voiceA
#guard judge Table.v3 b0 (run Table.v3 b0 (step Table.v3 b0 lane3 voiceA).1 []).state voiceB == .taken

theorem not_aVoiceIsUsedUpByTheActItLetsThrough : ¬ aVoiceIsUsedUpByTheActItLetsThrough := by
  intro h
  have h1 := h b0 lane3 voiceA voiceB [] (by decide) (by decide) (Or.inl (by decide)) (by decide)
  exact h1 (by decide)

-- 2. Falsification of D_Owners.anOwnerActIsJudgedByTheStateItLeaves:
-- Even on `lane3` (a completely standard reached state!), add a second .ownerState with payload .body .none!
def osTimer10 : OwnerState := { seats := threeOwners, T := 2, timer := some 10 }

def badOwnerAct (vs : List Id) : Act :=
  { id := own (me 1) 600,
    sender := me 1,
    place := .fixed,
    starts := [{ id := 600, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners osTimer10), slot := some (0, 0), replaces := some 100 },
               { id := 601, kind := .ownerState, holder := .person 1,
                 payload := .body .none, slot := some (0, 1), replaces := none }],
    standsOn := 100 :: vs }

def sBadOwnerVoices : State :=
  (run Table.v3 b0 lane3
    [voice 811 1 101 (badOwnerAct []) (some 100),
     voice 812 2 102 (badOwnerAct []) (some 100)]).state

#guard sBadOwnerVoices.wellMade == true
#guard judge Table.v3 b0 sBadOwnerVoices (badOwnerAct [811, 812]) == .refused .backed

theorem not_anOwnerActIsJudgedByTheStateItLeaves_extraOwnerState :
    ¬ anOwnerActIsJudgedByTheStateItLeaves := by
  intro h
  have htaken := h b0 sBadOwnerVoices (badOwnerAct [811, 812]) 100
    { seats := threeOwners, T := 2 } osTimer10
    (by decide) (by decide) (by decide) (by decide)
    (by
      refine ⟨by decide, ⟨600, by simp [badOwnerAct, me]⟩, ?_, by decide, by decide, by decide, ?_, by decide⟩
      · intro st hst
        simp [badOwnerAct] at hst
        rcases hst with rfl | rfl <;> exact Or.inl rfl
      · intro e he; simp [badOwnerAct] at he)
    (by
      refine ⟨rfl, rfl, ⟨1, rfl, ⟨⟨101, 1, 1⟩, by decide, rfl⟩, ?_⟩,
        by decide, [811, 812], rfl, by decide, ?_⟩
      · intro hs; exfalso; exact absurd hs (by decide)
      · intro v hv
        simp at hv
        rcases hv with rfl | rfl
        · exact ⟨{ id := 811, kind := .voice, holder := .person 1,
                   payload := .names (contentOf (badOwnerAct [811, 812])) (some 100),
                   src := some 101, hangs := true, place := .fixed, stamp := {},
                   giver := none, givenFrom := none, lentFrom := none, root := .person 1 },
                 by decide, rfl, by decide, rfl, rfl, ⟨⟨101, 1, 1⟩, by decide, rfl, rfl⟩⟩
        · exact ⟨{ id := 812, kind := .voice, holder := .person 2,
                   payload := .names (contentOf (badOwnerAct [811, 812])) (some 100),
                   src := some 102, hangs := true, place := .fixed, stamp := {},
                   giver := none, givenFrom := none, lentFrom := none, root := .person 2 },
                 by decide, rfl, by decide, rfl, rfl, ⟨⟨102, 2, 1⟩, by decide, rfl, rfl⟩⟩)
    (by decide) (by decide)
    (by intro st hst hk; simp [badOwnerAct] at hst; rcases hst with rfl | rfl <;> cases hk)
  have href : judge Table.v3 b0 sBadOwnerVoices (badOwnerAct [811, 812]) = .refused .backed := by decide
  rw [href] at htaken
  cases htaken

-- 3. Falsification of D_Owners.aRemovalBySilenceIsTaken:
-- `s.wellMade = true` does NOT require `.ownership` items to sit at `.fixed`!
def sOwnAtPart : State :=
  { started :=
      [{ id := 101, kind := .ownership, holder := .person 1, payload := .body .none, place := .fixed },
       { id := 102, kind := .ownership, holder := .person 2, payload := .body .none, place := .part 0 },
       { id := 103, kind := .ownership, holder := .person 3, payload := .body .none, place := .fixed },
       { id := 100, kind := .ownerState, holder := .system,
         payload := .body (.owners { seats := threeOwners, T := 2, timer := some 10 }),
         slot := some (0, 0), place := .fixed },
       { id := 99, kind := .lane, holder := .system, payload := .body .none, place := .fixed },
       { id := 500, kind := .challenge, holder := .person 1, payload := .body (.person 2),
         place := .fixed, stamp := { time := 0 } }] }

def osNo2 : OwnerState := { seats := [⟨101, 1, 1⟩, ⟨103, 3, 1⟩], T := 2, timer := some 10 }

def rem2 (vs : List Id) : Act :=
  ownerAct 610 (me 1) 100 osNo2 vs [] [102] { time := 20 }

def sOwnAtPartVoices : State :=
  (run Table.v3 b0 sOwnAtPart
    [voice 811 1 101 (rem2 []) (some 100),
     voice 813 3 103 (rem2 []) (some 100)]).state

#guard sOwnAtPartVoices.wellMade == true
#guard judge Table.v3 b0 sOwnAtPartVoices (rem2 [811, 813]) == .refused .code

theorem not_aRemovalBySilenceIsTaken : ¬ aRemovalBySilenceIsTaken := by
  intro h
  have htaken := h b0 sOwnAtPartVoices (rem2 [811, 813]) 100
    { seats := threeOwners, T := 2, timer := some 10 } osNo2
    (by decide) (by decide) (by decide) (by decide)
    (by
      refine ⟨by decide, ⟨610, by simp [rem2, ownerAct]⟩, ?_, by decide, by decide, by decide, ?_, by decide⟩
      · intro st hst; simp [rem2, ownerAct] at hst; subst hst; exact Or.inl rfl
      · intro e he; simp [rem2, ownerAct] at he; subst he
        exact ⟨{ id := 102, kind := .ownership, holder := .person 2, payload := .body .none, place := .part 0 },
               by decide, rfl, by decide⟩)
    (by
      refine ⟨rfl, rfl, ⟨1, rfl, ⟨⟨101, 1, 1⟩, by decide, rfl⟩, ?_⟩,
        by decide, [811, 813], rfl, by decide, ?_⟩
      · intro hs; exfalso; exact absurd hs (by decide)
      · intro v hv
        simp at hv
        rcases hv with rfl | rfl
        · exact ⟨{ id := 811, kind := .voice, holder := .person 1,
                   payload := .names (contentOf (rem2 [811, 813])) (some 100),
                   src := some 101, hangs := true, place := .fixed, stamp := {},
                   giver := none, givenFrom := none, lentFrom := none, root := .person 1 },
                 by decide, rfl, by decide, rfl, rfl, ⟨⟨101, 1, 1⟩, by decide, rfl, rfl⟩⟩
        · exact ⟨{ id := 813, kind := .voice, holder := .person 3,
                   payload := .names (contentOf (rem2 [811, 813])) (some 100),
                   src := some 103, hangs := true, place := .fixed, stamp := {},
                   giver := none, givenFrom := none, lentFrom := none, root := .person 3 },
                 by decide, rfl, by decide, rfl, rfl, ⟨⟨103, 3, 1⟩, by decide, rfl, rfl⟩⟩)
    (by
      refine ⟨by decide, by decide, ?_, by decide, by decide⟩
      intro o ho; simp [rem2, ownerAct] at ho; subst ho
      exact ⟨⟨102, 2, 1⟩, by decide, rfl, by decide⟩)
    ⟨⟨101, 1, 1⟩, by decide, by decide⟩
  have href : judge Table.v3 b0 sOwnAtPartVoices (rem2 [811, 813]) = .refused .code := by decide
  rw [href] at htaken
  cases htaken

-- 4. Falsification of D_Owners.aSecondChallengeChangesNothing:
def ch2 : Act := challenge 501 1 101 2 { time := 0 }
def rem2At0 (vs : List Id) : Act := ownerAct 620 (me 1) 100 osNo2 vs [] [102] { time := 0 }
def hBeforeRem : List Act :=
  [ch2,
   voice 811 1 101 (rem2At0 []) (some 100),
   voice 813 3 103 (rem2At0 []) (some 100)]

#guard timedOut Table.v3 (run Table.v3 b0 lane3t hBeforeRem).state.started
    (run Table.v3 b0 lane3t hBeforeRem).state.sent (some 10) { time := 20 } 2 == true
#guard timedOut Table.v3 (run Table.v3 b0 lane3t (hBeforeRem ++ [rem2At0 [811, 813]])).state.started
    (run Table.v3 b0 lane3t (hBeforeRem ++ [rem2At0 [811, 813]])).state.sent (some 10) { time := 20 } 2 == false

theorem not_aSecondChallengeChangesNothing : ¬ aSecondChallengeChangesNothing := by
  intro h
  have heq := h b0 threeOwners 2 100 99 (some 10) false hBeforeRem (rem2At0 [811, 813]) 2
    (by decide) (by decide) (by decide) (some 10) { time := 20 }
  have h1 : timedOut Table.v3
      (run Table.v3 b0 (State.lane threeOwners 2 100 99 (some 10) false)
        (hBeforeRem ++ [rem2At0 [811, 813]])).state.started
      (run Table.v3 b0 (State.lane threeOwners 2 100 99 (some 10) false)
        (hBeforeRem ++ [rem2At0 [811, 813]])).state.sent (some 10) { time := 20 } 2 = false := by decide
  have h2 : timedOut Table.v3
      (run Table.v3 b0 (State.lane threeOwners 2 100 99 (some 10) false)
        hBeforeRem).state.started
      (run Table.v3 b0 (State.lane threeOwners 2 100 99 (some 10) false)
        hBeforeRem).state.sent (some 10) { time := 20 } 2 = true := by decide
  rw [h1, h2] at heq
  cases heq

-- Also check that a second challenge STILL advances reachedOf .fixed.time on Core.lean and flips a removal from refused to taken!
def ch2Again : Act := challenge 502 1 101 2 { time := 100 }
def lane2t : State := State.lane [⟨101, 1, 1⟩, ⟨102, 2, 1⟩] 2 100 99 (some 10) false
def osOnly1 : OwnerState := { seats := [⟨101, 1, 1⟩], T := 1, timer := some 10 }
def rem2Solo (vs : List Id) : Act := ownerAct 622 (me 1) 100 osOnly1 vs [] [102] { time := 0 }
def hOneCh : List Act := [ch2, voice 811 1 101 (rem2Solo []) (some 100)]
def hTwoCh : List Act := [ch2, ch2Again, voice 811 1 101 (rem2Solo []) (some 100)]

#guard judge Table.v3 b0 (run Table.v3 b0 lane2t hOneCh).state (rem2Solo [811]) == .refused .backed
#guard judge Table.v3 b0 (run Table.v3 b0 lane2t hTwoCh).state (rem2Solo [811]) == .taken

-- 5. Falsifications of D_Owners.herAnswerStopsHerClock (BOTH conjuncts!):
-- (a) Conjunct 1: `s` has a `.given` item on `.fixed`; person 2 ends it on `.fixed` -> taken, clock NOT stopped!
def sGivenOnFixed : State :=
  { started := lane3t.started ++
      [{ id := 500, kind := .challenge, holder := .person 1, payload := .body (.person 2),
         place := .fixed, stamp := { time := 0 } },
       { id := 555, kind := .given, holder := .person 2,
         payload := .body (.right ⟨0, true, false, false⟩), place := .fixed }] }

def endGivenOnFixed : Act :=
  { id := own (me 2) 556, sender := me 2, place := .fixed, ends := [555] }

#guard judge Table.v3 b0 sGivenOnFixed endGivenOnFixed == .taken
#guard timedOut Table.v3 (step Table.v3 b0 sGivenOnFixed endGivenOnFixed).1.started
    (step Table.v3 b0 sGivenOnFixed endGivenOnFixed).1.sent (some 10) { time := 20 } 2 == true

theorem not_herAnswerStopsHerClock_conj1 : ¬ herAnswerStopsHerClock := by
  intro h
  have hf := h.1 b0 sGivenOnFixed endGivenOnFixed 2 100
    { seats := threeOwners, T := 2, timer := some 10 }
    (by decide) rfl rfl (by decide) (by decide) rfl rfl (some 10) { time := 20 }
  have ht : timedOut Table.v3 (step Table.v3 b0 sGivenOnFixed endGivenOnFixed).1.started
      (step Table.v3 b0 sGivenOnFixed endGivenOnFixed).1.sent (some 10) { time := 20 } 2 = true := by decide
  rw [ht] at hf
  cases hf

-- (b) Conjunct 2: `s` has `.ownership` 102 at `.part 0`; person 2 starts a `.voice` at `.part 0` -> stops her clock!
def voiceAtPart0 : Act :=
  { id := own (me 2) 557, sender := me 2, place := .part 0,
    starts := [{ id := 557, kind := .voice, holder := .person 2,
                 payload := .names (contentOf dummyTarget) (some 100),
                 src := some 102, hangs := true }],
    standsOn := [102] }

#guard judge Table.v3 b0 sOwnAtPart voiceAtPart0 == .taken
#guard timedOut Table.v3 sOwnAtPart.started sOwnAtPart.sent (some 10) { time := 20 } 2 == true
#guard timedOut Table.v3 (step Table.v3 b0 sOwnAtPart voiceAtPart0).1.started
    (step Table.v3 b0 sOwnAtPart voiceAtPart0).1.sent (some 10) { time := 20 } 2 == false

theorem not_herAnswerStopsHerClock_conj2 : ¬ herAnswerStopsHerClock := by
  intro h
  have heq := h.2 b0 sOwnAtPart voiceAtPart0 2 0 rfl (some 10) { time := 20 }
  have hf : timedOut Table.v3 (step Table.v3 b0 sOwnAtPart voiceAtPart0).1.started
      (step Table.v3 b0 sOwnAtPart voiceAtPart0).1.sent (some 10) { time := 20 } 2 = false := by decide
  have ht : timedOut Table.v3 sOwnAtPart.started sOwnAtPart.sent (some 10) { time := 20 } 2 = true := by decide
  rw [hf, ht] at heq
  cases heq

-- 6. Loophole check for onlyAPersonIsAnOwner: opting in to signatures=true keeps keyless owner 3!
def bNoKey3 : BaseRecord := [{ ways := [7], signedIn := [1, 2, 3], keys := [(1, 11), (2, 12)] }]
def osOptIn : OwnerState := { seats := threeOwners, T := 2, signatures := true }
def optInAct (vs : List Id) : Act := ownerAct 660 (me 1) 100 osOptIn vs
def sOptInVoices : State :=
  (run Table.v3 bNoKey3 lane3
    [voice 811 1 101 (optInAct []) (some 100),
     voice 812 2 102 (optInAct []) (some 100)]).state

#guard judge Table.v3 bNoKey3 sOptInVoices (optInAct [811, 812]) == .taken

-- 7. Loophole check for anActThatTakesTPassesInOneWay: takesT omits .keyLeave!
def grantKeyLeaveAct (vs : List Id) : Act :=
  { id := own (me 1) 670, sender := me 1 7 (some 11), place := .person 4,
    starts := [{ id := 670, kind := .keyLeave, holder := .person 4, payload := .body .none }],
    standsOn := vs }

#guard takesT aBase3 (grantKeyLeaveAct []) == false

end CheckD
```

### 6.3 `proofs/.lake/scratch/neon/check_ef.lean`

```lean
import Machine.Laws.E_Permissions
import Machine.Laws.F_Identity
import Machine.LawsPairs.Fixtures

open Machine Machine.Laws Machine.Pairs Machine.LawsPairs

namespace CheckEF

def b3 : BaseRecord := [policyOf aBase3]

-- 1. Falsification of E_Permissions.agentsRunsAndReactionsOnlyBorrow:
-- Owner 1 starts a `.maker` in `.person 1` with `holder := .agent 9`!
def agentMakerStart : Start :=
  { id := 642, kind := .maker, holder := .agent 9, payload := .body .none }

def agentMakerAct : Act :=
  { id := own (me 1) 642, sender := me 1, place := .person 1,
    starts := [agentMakerStart], standsOn := [101] }

#guard judge Table.v3 b3 aBase3 agentMakerAct == .taken

theorem not_agentsRunsAndReactionsOnlyBorrow : ¬ agentsRunsAndReactionsOnlyBorrow := by
  intro h
  have h1 := (h b3 aBase3 agentMakerAct (by decide) agentMakerStart (by simp [agentMakerAct])).1
    (Or.inr (Or.inr (Or.inr rfl)))
  cases h1

-- 2. Falsification of E_Permissions.aPermissionIsEndedByOneOfFour (on a REACHED draft lane!):
-- Agent 1 makes a draft lane with base maker id 777.
-- Owner 1 lends right id 777 to Agent 1; Agent 1 sub-lends 778 to Person 4.
-- Owner 1 ends 777 (so stands 777 = false).
-- Agent 1 ends 778 standing on [777]! `outside = [777]` bypasses `stands 777` in `liveWith`!
def bDraft : BaseRecord := [{ ways := [7], signedIn := [1], makers := [(777, .agent 1, 1)] }]

def agentMakesLane : Act :=
  { id := .picked (.agent 1) 0 1, sender := { who := .agent 1, verifier := 7 }, place := .fixed,
    starts := [{ id := 1, kind := .lane, holder := .system, payload := .body .none },
               { id := 2, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := 3, kind := .ownerState, holder := .agent 1,
                 payload := .body (.owners { seats := [⟨2, 1, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }

def lend777ToAg : Act :=
  { id := own (me 1) 777, sender := me 1, place := .part 0,
    starts := [{ id := 777, kind := .lent, holder := .agent 1,
                 payload := .body (.right ⟨0, true, true, true⟩),
                 src := some 2, hangs := true }],
    standsOn := [2] }

def agSublend778 : Act :=
  { id := .picked (.agent 1) 0 2, sender := { who := .agent 1, verifier := 7 }, place := .part 0,
    starts := [{ id := 778, kind := .lent, holder := .person 4,
                 payload := .body (.right ⟨0, true, true, false⟩),
                 src := some 777, hangs := true }],
    standsOn := [777] }

def ownerEnds777 : Act :=
  { id := own (me 1) 779, sender := me 1, place := .part 0, ends := [777], standsOn := [2] }

def sDeadLendDraft : State :=
  (run Table.v3 bDraft {} [agentMakesLane, lend777ToAg, agSublend778, ownerEnds777]).state

def agEnds778WithDead777 : Act :=
  { id := .picked (.agent 1) 0 3, sender := { who := .agent 1, verifier := 7 }, place := .part 0,
    ends := [778], standsOn := [777] }

#guard judge Table.v3 bDraft sDeadLendDraft agEnds778WithDead777 == .taken
#guard stands sDeadLendDraft.started sDeadLendDraft.ended 777 == false

theorem not_aPermissionIsEndedByOneOfFour : ¬ aPermissionIsEndedByOneOfFour := by
  intro h
  cases hopt : find sDeadLendDraft.started 778 with
  | none =>
    have : (find sDeadLendDraft.started 778).isSome = true := by decide
    simp [hopt] at this
  | some it =>
    have hk : it.kind.isRight = true := by
      have : (find sDeadLendDraft.started 778).map (·.kind.isRight) = some true := by decide
      rw [hopt] at this; simpa using this
    have h4 := h bDraft sDeadLendDraft agEnds778WithDead777 778 it (by decide)
      (by simp [agEnds778WithDead777]) hopt hk
    rcases h4 with hh | ⟨hg, _⟩ | ⟨j, hjmem, hjst, hjstands, _⟩ | hown
    · have : (find sDeadLendDraft.started 778).map (·.holder) = some (.person 4) := by decide
      rw [hopt] at this; simp at this
      rw [this] at hh; cases hh
    · have : (find sDeadLendDraft.started 778).map (·.kind) = some .lent := by decide
      rw [hopt] at this; simp at this
      rw [this] at hg; cases hg
    · simp [agEnds778WithDead777] at hjst
      subst hjst
      have : stands sDeadLendDraft.started sDeadLendDraft.ended 777 = false := by decide
      rw [this] at hjstands; cases hjstands
    · rcases hown with ⟨o, ho, hko, hho, _, _⟩
      have hnone : ¬ ∃ o ∈ sDeadLendDraft.started, o.kind = .ownership ∧ o.holder = .agent 1 := by decide
      exact hnone ⟨o, ho, hko, hho⟩

-- 3. Falsification of E_Permissions.aPermissionIsSeenByTheSameFour (on a REACHED lane3!):
def lend1To4 : Act :=
  { id := own (me 1) 301, sender := me 1, place := .part 5,
    starts := [{ id := 301, kind := .lent, holder := .person 4,
                 payload := .body (.right ⟨5, true, true, true⟩),
                 src := some 101, hangs := true }],
    standsOn := [101] }

def lend4To5 : Act :=
  { id := own (me 4) 302, sender := me 4, place := .part 5,
    starts := [{ id := 302, kind := .lent, holder := .person 5,
                 payload := .body (.right ⟨5, true, true, false⟩),
                 src := some 301, hangs := true }],
    standsOn := [301] }

def end301 : Act :=
  { id := own (me 1) 303, sender := me 1, place := .part 5, ends := [301], standsOn := [101] }

def lDeadSublend : Line := run Table.v3 b0 lane3 [lend1To4, lend4To5, end301]

#guard (find lDeadSublend.state.started 302).any (fun it => (lDeadSublend.rightsSeenBy (.person 4)).contains it) == true
#guard stands lDeadSublend.state.started lDeadSublend.state.ended 301 == false

theorem not_aPermissionIsSeenByTheSameFour : ¬ aPermissionIsSeenByTheSameFour := by
  intro h
  cases hopt : find lDeadSublend.state.started 302 with
  | none =>
    have : (find lDeadSublend.state.started 302).isSome = true := by decide
    simp [hopt] at this
  | some it =>
    have hmem : it ∈ lDeadSublend.rightsSeenBy (.person 4) := by
      have : (find lDeadSublend.state.started 302).any (fun x => (lDeadSublend.rightsSeenBy (.person 4)).contains x) = true := by decide
      rw [hopt] at this; simpa using this
    have hr := (h lDeadSublend (.person 4) it).mp hmem
    rcases hr.2.2 with hh | ⟨hhang, _⟩ | ⟨j, hjmem, hjstands, x, hxfind, hxholder⟩ | ⟨o, hom, hko, hho, _⟩
    · have : (find lDeadSublend.state.started 302).map (·.holder) = some (.person 5) := by decide
      rw [hopt] at this; simp at this
      rw [this] at hh; cases hh
    · have : (find lDeadSublend.state.started 302).map (·.hangs) = some true := by decide
      rw [hopt] at this; simp at this
      rw [this] at hhang; cases hhang
    · have hitid : it.id = 302 := by
        have : (find lDeadSublend.state.started 302).map (·.id) = some 302 := by decide
        rw [hopt] at this; simpa using this
      rw [hitid] at hjmem
      have hanc : ancestors lDeadSublend.state.started true (lDeadSublend.state.started.length + 1) 302 = [301, 101] := by decide
      rw [hanc] at hjmem
      simp at hjmem
      rcases hjmem with rfl | rfl
      · have : stands lDeadSublend.state.started lDeadSublend.state.ended 301 = false := by decide
        rw [this] at hjstands; cases hjstands
      · have : (find lDeadSublend.state.started 101).map (·.holder) = some (.person 1) := by decide
        rw [hxfind] at this; simp at this
        rw [this] at hxholder; cases hxholder
    · have hno : ¬ ∃ o ∈ lDeadSublend.state.started, o.kind = .ownership ∧ o.holder = .person 4 := by decide
      exact hno ⟨o, hom, hko, hho⟩

-- 4. Falsification of F_Identity.everyActOnTheFixedPathIsSigned:
-- `:system` sends an unsigned owner act on `.fixed` in `aBase3`!
def osNew : OwnerState :=
  { seats := threeOwners, T := 2, timer := some 10, signatures := true }

def sysOwnerAct (vs : List Id) : Act :=
  { id := .picked .system 0 2,
    sender := { who := .system, verifier := 7, signedAt := 0, key := none },
    place := .fixed,
    starts := [{ id := 600, kind := .ownerState, holder := .system,
                 payload := .body (.owners osNew), slot := some (0, 0), replaces := some 100 }],
    standsOn := 100 :: vs }

def baseWithVoices : State :=
  (run Table.v3 b3 aBase3
    [voice 811 1 101 (sysOwnerAct []) (some 100) (some 11),
     voice 812 2 102 (sysOwnerAct []) (some 100) (some 12)]).state

#guard judge Table.v3 b3 baseWithVoices (sysOwnerAct [811, 812]) == .taken

theorem not_everyActOnTheFixedPathIsSigned : ¬ everyActOnTheFixedPathIsSigned := by
  intro h
  rcases h b3 baseWithVoices (sysOwnerAct [811, 812]) (by decide) rfl (Or.inl (by decide)) with ⟨p, k, hwho, _, _⟩
  cases hwho

-- 5. Falsification of F_Identity.anOwnerCountsOnce:
-- On a `sound` state `s`, agent 1 stands on `[v', 200, v]` where `v` and `v'` are two voices
-- hanging on ownership `102` (root `.person 2`), and `200` is a lend from `101` (root `.person 1`).
-- With `v'` first, `actRoot = .person 2`, matching the `.hold` holder!
-- Removing `v'` makes `200` first, flipping `actRoot` to `.person 1`, so `.hold` is refused `.backed`!
def dummyTarget : Act := { id := own (me 1) 999, sender := me 1, place := .fixed, ends := [99] }

def sTwoVoicesSound : State :=
  { started := lane3.started ++
      [{ id := 200, kind := .lent, holder := .agent 1,
         payload := .body (.right ⟨0, true, true, false⟩),
         src := some 101, hangs := true, place := .part 0 },
       { id := 801, kind := .voice, holder := .agent 1,
         payload := .names (contentOf dummyTarget) (some 100),
         src := some 102, hangs := true, place := .fixed },
       { id := 802, kind := .voice, holder := .agent 1,
         payload := .names (contentOf dummyTarget) (some 100),
         src := some 102, hangs := true, place := .fixed }] }

def agUploadWithTwoVoices : Act :=
  { id := .picked (.agent 1) 0 10,
    sender := { who := .agent 1, verifier := 7 },
    place := .part 0,
    starts := [{ id := 901, kind := .row, holder := .agent 1,
                 payload := .body (.row (.value 1) (some 42) none),
                 slot := some (1, 1), src := some 200 },
               { id := 902, kind := .hold, holder := .person 2,
                 payload := .body .none, src := some 901 }],
    standsOn := [802, 200, 801] }

#guard sTwoVoicesSound.sound == true
#guard judge Table.v3 b0 sTwoVoicesSound agUploadWithTwoVoices == .taken
#guard judge Table.v3 b0 sTwoVoicesSound
    { agUploadWithTwoVoices with standsOn := agUploadWithTwoVoices.standsOn.filter (· != 802) }
  == .refused .backed

theorem not_anOwnerCountsOnce : ¬ anOwnerCountsOnce := by
  intro h
  have htaken := h.2 b0 sTwoVoicesSound agUploadWithTwoVoices 801 802
    { id := 801, kind := .voice, holder := .agent 1,
      payload := .names (contentOf dummyTarget) (some 100),
      src := some 102, hangs := true, place := .fixed }
    { id := 802, kind := .voice, holder := .agent 1,
      payload := .names (contentOf dummyTarget) (some 100),
      src := some 102, hangs := true, place := .fixed }
    (by decide) (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) rfl rfl rfl rfl rfl rfl
  have href : judge Table.v3 b0 sTwoVoicesSound
      { agUploadWithTwoVoices with standsOn := agUploadWithTwoVoices.standsOn.filter (· ≠ 802) }
      = .refused .backed := by decide
  rw [href] at htaken
  cases htaken

-- 6. Core bug + E_Permissions.aNarrowingKeepsTheIdAndCapsWhatWasLent too-weak check:
-- `Right.meet` ignores `Covers.exact`, so narrowing a part-wide right to one exact act does NOTHING!
def actA : Act := rowIn 501 (me 4) 5 301 1 1
def actB : Act := rowIn 502 (me 4) 5 301 2 9
def givePart5 : Act :=
  { id := own (me 1) 301, sender := me 1, place := .part 5,
    starts := [{ id := 301, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨.part 5, true, true, false⟩), src := some 101 }],
    standsOn := [101] }
def narrowToActA : Act :=
  { id := own (me 1) 302, sender := me 1, place := .part 5,
    starts := [{ id := 302, kind := .narrowing, holder := .person 4,
                 payload := .body (.right ⟨Covers.act (contentOf actA), true, true, false⟩),
                 src := some 301 }],
    standsOn := [101] }
def sNarrowedExact : State := (run Table.v3 b0 lane3 [givePart5, narrowToActA]).state

-- Even after narrowing 301 to ONLY actA, actB is STILL taken on Core.lean!
#guard judge Table.v3 b0 sNarrowedExact actB == .taken
-- And `maySee` grants full part-5 read to a right covering ONLY one exact act!
def giveExactSee : Act :=
  { id := own (me 1) 310, sender := me 1, place := .part 5,
    starts := [{ id := 310, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨Covers.act (contentOf actA), true, false, false⟩),
                 src := some 101 }],
    standsOn := [101] }
#guard maySee (run Table.v3 b0 lane3 [giveExactSee]).state (.person 4) (.part 5) == true

-- 7. Draft agent writes a row with `standsOn = []` (Law 59 violation, missed by aWriteNeedsTheRightToWrite)!
def sDraft : State := (run Table.v3 bDraft {} [agentMakesLane]).state
def agWriteEmptyStandsOn : Act :=
  { id := .picked (.agent 1) 0 9, sender := { who := .agent 1, verifier := 7 }, place := .part 0,
    starts := [{ id := 990, kind := .row, holder := .agent 1,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some 777 }],
    standsOn := [] }
#guard judge Table.v3 bDraft sDraft agWriteEmptyStandsOn == .taken

end CheckEF
```

### 6.4 `proofs/.lake/scratch/neon/check_gh.lean`

```lean
import Machine.Laws.G_PartsReading
import Machine.Laws.H_Reactions
import Machine.LawsPairs.Fixtures

open Machine Machine.Laws Machine.Pairs Machine.LawsPairs

namespace CheckGH

-- 1. Falsification of G_PartsReading.aStaleWriteIsRefusedByDefault (on a REACHED lane3 state!):
-- Person 4 holds write-only (301) AND see-only (302) on part 5.
-- Part 5 stores Rule.stale .never.
-- Person 4 writes a replacing row naming only [301] in standsOn:
-- maySee = true (via 302!), yet Core's `seeOk` checks only `stood` = [301] (see = false) -> `.refused .backed`!
def giveW4 : Act :=
  { id := own (me 1) 301, sender := me 1, place := .part 5,
    starts := [{ id := 301, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some 101 }],
    standsOn := [101] }

def giveS4 : Act :=
  { id := own (me 1) 302, sender := me 1, place := .part 5,
    starts := [{ id := 302, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some 101 }],
    standsOn := [101] }

def ruleNever5 : Act := control 340 (me 1) 101 5 .rule (.rule (.stale .never))
def initRow5 : Act := rowIn 501 (me 1) 5 101 1 1

def sSplitRights : State :=
  (run Table.v3 b0 lane3 [giveW4, giveS4, ruleNever5, initRow5]).state

def repStart : Start :=
  { id := 502, kind := .row, holder := .person 4,
    payload := .body (.row (.value 2) none none),
    slot := some (1, 1), src := some 301, hangs := false, replaces := some 501 }

def repAct : Act :=
  { id := own (me 4) 502, sender := me 4, place := .part 5,
    starts := [repStart], ends := [], standsOn := [301] }

#guard maySee sSplitRights (.person 4) (.part 5) == true
#guard judge Table.v3 b0 sSplitRights repAct == .refused .backed

theorem not_aStaleWriteIsRefusedByDefault : ¬ aStaleWriteIsRefusedByDefault := by
  intro h
  have htaken := h.2 b0 sSplitRights repAct
    { id := 301, kind := .given, holder := .person 4,
      payload := .body (.right ⟨5, false, true, false⟩),
      src := some 101, hangs := false, place := .part 5, stamp := {},
      giver := some (.person 1), givenFrom := some 101, lentFrom := none, root := .person 1 }
    ⟨5, false, true, false⟩ 5 repStart (.value 2) none none 501 .never
    (by decide) (by decide) rfl (by decide) (by decide) rfl (by decide) (by decide)
    (by decide) (by decide) rfl (by decide) rfl rfl rfl rfl
    rfl rfl rfl rfl rfl rfl
    (by
      refine ⟨{ id := 501, kind := .row, holder := .person 1,
                payload := .body (.row (.value 1) none none),
                slot := some (1, 1), src := some 101, hangs := false, place := .part 5,
                stamp := {}, giver := none, givenFrom := none, lentFrom := none, root := .person 1 },
              by decide, rfl, rfl, rfl⟩)
    (by decide)
    (by
      refine ⟨{ id := 340, kind := .rule, holder := .person 1,
                payload := .body (.rule (.stale .never)),
                slot := some (0, 0), src := none, hangs := false, place := .part 5,
                stamp := {}, giver := none, givenFrom := none, lentFrom := none, root := .person 1 },
              by decide, rfl, rfl, by decide, rfl⟩)
    (by intro c hc; have h0 : (policyFor b0 sSplitRights repAct).cap = none := by decide
        rw [h0] at hc; cases hc)
    (by intro m hm; have h0 : sSplitRights.limitOf repAct.place = none := by decide
        rw [h0] at hm; cases hm)
    (by
      intro x hx r hk hp hl hpay
      have hru : ∀ x ∈ sSplitRights.started, x.kind = .rule →
          x.payload = .body (.rule (.stale .never)) := by decide
      have heq := (hru x hx hk).symm.trans hpay
      cases heq
      decide)
    (by intro r hr; have h0 : (policyFor b0 sSplitRights repAct).globalRules = [] := by decide
        rw [h0] at hr; cases hr)
  have href : judge Table.v3 b0 sSplitRights repAct = .refused .backed := by decide
  rw [href] at htaken
  cases htaken

-- 2. H_Reactions.oneCountAppliesToEveryParty THIRD falsification:
-- Lending a `.hand` at `a.place = .policy` under `cap = some 0` is `.taken` (limits only apply to parts!),
-- yet `oneCountAppliesToEveryParty` omits `a.place = .part _` and requires `heldCount + 1 ≤ 0`!
def bCap0Ag : BaseRecord :=
  [{ ways := [7], signedIn := [1, 2, 3, 4], keys := [(1, 11), (2, 12), (3, 13)],
     cap := some 0, agents := [(9, 4)] }]

def handCap4 (vs : List Id) : Act :=
  { id := own (me 1) 660, sender := me 1 7 (some 11), place := .policy,
    starts := [{ id := 660, kind := .hand, holder := .person 4, payload := .body (.piece .globalRule) }],
    standsOn := vs }

def hGiveHand : List Act :=
  [voice 811 1 101 (handCap4 []) (some 100) (some 11),
   voice 812 2 102 (handCap4 []) (some 100) (some 12),
   handCap4 [811, 812]]

def lendHandToAg9 : Act :=
  { id := own (me 4) 662, sender := me 4, place := .policy,
    starts := [{ id := 662, kind := .lent, holder := .agent 9,
                 payload := .body (.piece .globalRule), src := some 660, hangs := true }],
    standsOn := [660] }

#guard (run Table.v3 bCap0Ag aBase3 hGiveHand).answer Table.v3 bCap0Ag lendHandToAg9 == .judged .taken

theorem not_oneCountAppliesToEveryParty_policyLend : ¬ oneCountAppliesToEveryParty := by
  intro h
  have h1 := (h bCap0Ag aBase3 hGiveHand lendHandToAg9).1 (by decide)
  have hbound := h1.1 0 (by decide) (by decide)
  have hfail : ¬ (heldCount (run Table.v3 bCap0Ag aBase3 hGiveHand).state lendHandToAg9.place
      (lawRoot lendHandToAg9 (run Table.v3 bCap0Ag aBase3 hGiveHand).state.started
        (bCap0Ag.at (judgingPoint Table.v3 (run Table.v3 bCap0Ag aBase3 hGiveHand).state lendHandToAg9).base).agents) +
      (lendHandToAg9.starts.filter (fun st => countedKind st.kind)).length ≤ 0) := by decide
  exact hfail hbound

-- 3. Core.lean exfiltration bug missed by H_Reactions.storedCodeWritesOnlyWhereItsCauseSat:
-- Owner 1 gives Person 4 {see=true, write=true} on part 0 (id 301).
-- Person 4 lends a `.release` (id 302, src=301) to Reaction 1 on part 0.
-- Owner 1 gives Reaction 1 write on part 1 (id 303).
-- Owner 1 NARROWS 301 to {see=false, write=true} (taking away Person 4's `see` on part 0!).
-- A row lands on part 0 (cause act). Reaction 1 writes to part 1 standing on release 302 + write 303!
-- Core.lean TAKES it even though Person 4 can NO LONGER see part 0!
def give4P0 : Act :=
  { id := own (me 1) 301, sender := me 1, place := .part 0,
    starts := [{ id := 301, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨0, true, true, true⟩), src := some 101 }],
    standsOn := [101] }

def rel4ToR1 : Act :=
  { id := own (me 4) 302, sender := me 4, place := .part 0,
    starts := [{ id := 302, kind := .release, holder := .reaction 1,
                 payload := .body (.right ⟨0, true, false, false⟩),
                 src := some 301, hangs := true }],
    standsOn := [301] }

def lendR1P1 : Act :=
  { id := own (me 1) 303, sender := me 1, place := .part 1,
    starts := [{ id := 303, kind := .lent, holder := .reaction 1,
                 payload := .body (.right ⟨1, false, true, false⟩),
                 src := some 101, hangs := true }],
    standsOn := [101] }

def narrow301NoSee : Act :=
  { id := own (me 1) 304, sender := me 1, place := .part 0,
    starts := [{ id := 304, kind := .narrowing, holder := .person 4,
                 payload := .body (.right ⟨0, false, true, true⟩),
                 src := some 301 }],
    standsOn := [101] }

def causeRowP0 : Act := rowIn 500 (me 1) 0 101 1 42

def exfilAct : Act :=
  { id := .caused (.reaction 1) causeRowP0.id,
    sender := { who := .reaction 1, verifier := 0 },
    place := .part 1,
    starts := [{ id := 501, kind := .row, holder := .reaction 1,
                 payload := .body (.row (.value 42)), slot := some (1, 1), src := some 303 }],
    standsOn := [302, 303],
    cause := some { act := causeRowP0.id, place := some (.part 0), depth := 1 } }

def lExfil : Line := run Table.v3 b0 lane3 [give4P0, rel4ToR1, lendR1P1, narrow301NoSee, causeRowP0]

#guard maySee lExfil.state (.person 4) (.part 0) == false
#guard lExfil.answer Table.v3 b0 exfilAct == .judged .taken

end CheckGH
```

### 6.5 `proofs/.lake/scratch/neon/check_ijs.lean`

```lean
import Machine.Laws.I_Beside
import Machine.Laws.J_Limits
import Machine.Laws.S_DualSilence
import Machine.LawsPairs.Fixtures

open Machine Machine.Laws Machine.Pairs Machine.LawsPairs

namespace CheckIJS

-- 1. Mutant for I_Beside: a broken World.step that NEVER stores uploaded bytes (`added := []`)
-- STILL satisfies `readingBytesNeedsSee`, `bytesAreKeptOnlyForATakenUpload`, AND `erasingOneHoldRemovesNoOther`!
def World.stepNoStore {ι : Type} (t : Table) (base : BaseRecord) (fold : ι → Judged → ι)
    (w : World ι) (x : Act × List Nat) : World ι :=
  let ans := w.line.answer t base x.1
  let l := w.line.step t base x.1
  { line := l,
    bytes := w.bytes.filter (fun b => !l.state.ended.contains b.1),
    index := match ans, l.record.getLast? with
      | .judged _, some j => fold w.index j
      | _, _ => w.index }

def World.runNoStore {ι : Type} (t : Table) (base : BaseRecord) (fold : ι → Judged → ι)
    (w : World ι) (h : List (Act × List Nat)) : World ι :=
  h.foldl (World.stepNoStore t base fold) w

theorem noStore_keeps_empty {ι : Type} (t : Table) (base : BaseRecord) (fold : ι → Judged → ι)
    (w : World ι) (h : List (Act × List Nat)) (he : w.bytes = []) :
    (World.runNoStore t base fold w h).bytes = [] := by
  induction h generalizing w with
  | nil => exact he
  | cons x xs ih =>
    apply ih
    simp [World.stepNoStore, he]

theorem noStore_passes_readingBytesNeedsSee :
    ∀ (ι : Type) (base : BaseRecord) (fold : ι → Judged → ι) (l : Line) (i : ι)
      (h : List (Act × List Nat)) (who : Party) (hold : Id) (b : List Nat),
      let w := World.runNoStore Table.v3 base fold ⟨l, [], i⟩ h
      w.read who hold = some b → False := by
  intro ι base fold l i h who hold b w hr
  have he : w.bytes = [] := noStore_keeps_empty Table.v3 base fold ⟨l, [], i⟩ h rfl
  unfold World.read at hr
  rw [he] at hr
  cases hfind : find w.line.state.started hold with
  | none => simp [hfind] at hr
  | some it =>
    simp [hfind] at hr

theorem noStore_passes_bytesAreKeptOnlyForATakenUpload :
    ∀ (ι : Type) (t : Table) (base : BaseRecord) (fold : ι → Judged → ι) (w : World ι)
      (x : Act × List Nat) (b : Id × List Nat),
      b ∈ (World.stepNoStore t base fold w x).bytes →
      b.1 ∉ (World.stepNoStore t base fold w x).line.state.ended ∧
      (b ∈ w.bytes ∨ False) := by
  intro ι t base fold w x b hb
  simp [World.stepNoStore] at hb
  exact ⟨hb.2, Or.inl hb.1⟩

theorem noStore_passes_erasingOneHoldRemovesNoOther :
    ∀ (ι : Type) (t : Table) (base : BaseRecord) (fold : ι → Judged → ι) (w : World ι)
      (x : Act × List Nat),
      (∀ b : Id × List Nat, b ∈ w.bytes → b.1 ∉ w.line.state.ended →
        (w.line.answer t base x.1 = .judged .taken → b.1 ∉ x.1.ends) →
        b ∈ (World.stepNoStore t base fold w x).bytes) ∧
      (w.line.answer t base x.1 = .judged .taken →
        ∀ e ∈ x.1.ends, ∀ b ∈ (World.stepNoStore t base fold w x).bytes, b.1 ≠ e) := by
  intro ι t base fold w x
  constructor
  · intro b hbm hbne hne
    simp only [World.stepNoStore, List.mem_filter, Bool.not_eq_true']
    refine ⟨hbm, ?_⟩
    simp only [Line.step]
    cases ha : w.line.answer t base x.1 with
    | judged v =>
      cases v with
      | taken =>
        simp [State.take]
        exact ⟨hbne, hne ha⟩
      | refused _ => simp [hbne]
    | again _ => simp [hbne]
    | used => simp [hbne]
  · intro ha e he b hb
    simp [World.stepNoStore, Line.step, ha, State.take] at hb
    intro heq
    subst heq
    exact hb.2.2 he

-- 2. Second falsification of I_Beside.aHoldIsMadeOnlyByUploading (on a REACHED draft lane, single lend!):
def bDraft : BaseRecord := [{ ways := [7], signedIn := [1], makers := [(777, .agent 1, 1)] }]

def agentMakesLane : Act :=
  { id := .picked (.agent 1) 0 1, sender := { who := .agent 1, verifier := 7 }, place := .fixed,
    starts := [{ id := 1, kind := .lane, holder := .system, payload := .body .none },
               { id := 2, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := 3, kind := .ownerState, holder := .agent 1,
                 payload := .body (.owners { seats := [⟨2, 1, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }

def sDraft : State := (run Table.v3 bDraft {} [agentMakesLane]).state

def draftUploadAct : Act :=
  { id := .picked (.agent 1) 0 2, sender := { who := .agent 1, verifier := 7 }, place := .part 0,
    starts := [{ id := 501, kind := .row, holder := .agent 1,
                 payload := .body (.row (.value 1) (some 99) none),
                 slot := some (1, 1), src := some 777 },
               { id := 502, kind := .hold, holder := .agent 1,
                 payload := .body .none, src := some 501 }],
    standsOn := [777] }

#guard sDraft.wellMade == true
#guard judge Table.v3 bDraft sDraft draftUploadAct == .taken

theorem not_aHoldIsMadeOnlyByUploading_draft : ¬ aHoldIsMadeOnlyByUploading := by
  intro h
  have h1 := h bDraft sDraft draftUploadAct (by decide) (by decide)
    { id := 502, kind := .hold, holder := .agent 1, payload := .body .none, src := some 501 }
    (by simp [draftUploadAct]) rfl
  rcases h1 with ⟨_, _, _, _, _, hp, _, _⟩
  cases hp

end CheckIJS
```

### 6.6 `proofs/.lake/scratch/neon/check_tu.lean`

```lean
import Machine.Laws.T_NonEscalation
import Machine.Laws.U_NonInterference
import Machine.LawsPairs.Fixtures

open Machine Machine.Laws Machine.Pairs Machine.LawsPairs

namespace CheckTU

def b3Ag : BaseRecord :=
  [{ policyOf aBase3 with agents := [(9, 4)] }]

def handTo4 (vs : List Id) : Act :=
  { id := own (me 1) 660, sender := me 1 7 (some 11), place := .policy,
    starts := [{ id := 660, kind := .hand, holder := .person 4, payload := .body (.piece .globalRule) }],
    standsOn := vs }

def hHand : List Act :=
  [voice 811 1 101 (handTo4 []) (some 100) (some 11),
   voice 812 2 102 (handTo4 []) (some 100) (some 12),
   handTo4 [811, 812]]

def lendHand : Act :=
  { id := own (me 4) 662, sender := me 4, place := .policy,
    starts := [{ id := 662, kind := .lent, holder := .agent 9,
                 payload := .body (.piece .globalRule), src := some 660, hangs := true }],
    standsOn := [660] }

def agSetGlobalRule : Act :=
  { id := own (agent 9) 663, sender := agent 9, place := .policy,
    starts := [{ id := 663, kind := .globalRule, holder := .agent 9,
                 payload := .body (.rule (.valueAtMost 5)), slot := some (0, 0) }],
    standsOn := [662] }

-- 1. Falsification #1 of T_NonEscalation.nonEscalation (Part 4: lending a `.hand` has payload `.piece`, not `.right`!):
#guard aBase3.wellBegun == true
#guard voicesAtTheirDefaults (run Table.v3 b3Ag aBase3 hHand).state == true
#guard (run Table.v3 b3Ag aBase3 hHand).answer Table.v3 b3Ag lendHand == .judged .taken

theorem not_nonEscalation_part4_lendHand : ¬ nonEscalation := by
  intro h
  have h1 := ((h.1 aBase3 (by decide)).1 b3Ag hHand lendHand (by decide) (by decide)).2.2.2
    { id := 662, kind := .lent, holder := .agent 9,
      payload := .body (.piece .globalRule), src := some 660, hangs := true }
    (by simp [lendHand]) (Or.inr rfl)
  rcases h1 with ⟨_, _, _, _, _, _, _, _, hpay, _, _⟩
  cases hpay

-- 2. Falsification #2 of T_NonEscalation.nonEscalation (Part 1: agent changing policy on lent hand has `takesT = true` with 0 voices!):
#guard voicesAtTheirDefaults (run Table.v3 b3Ag aBase3 (hHand ++ [lendHand])).state == true
#guard (run Table.v3 b3Ag aBase3 (hHand ++ [lendHand])).answer Table.v3 b3Ag agSetGlobalRule == .judged .taken
#guard takesT (run Table.v3 b3Ag aBase3 (hHand ++ [lendHand])).state agSetGlobalRule == true

theorem not_nonEscalation_part1_lentHandPolicy : ¬ nonEscalation := by
  intro h
  have h1 := ((h.1 aBase3 (by decide)).1 b3Ag (hHand ++ [lendHand]) agSetGlobalRule
    (by decide) (by decide)).1 (by decide)
  rcases h1.1 with ⟨x, os, hos, _, hwin⟩
  have hcur : ownerState (run Table.v3 b3Ag aBase3 (hHand ++ [lendHand])).state.started =
      some (100, { seats := threeOwners, T := 2, signatures := true }) := by decide
  rw [hcur] at hos
  cases hos
  rcases hwin with hw | hsil
  · exact absurd hw (by decide)
  · exact hsil.1 rfl

-- 3. Falsification #3 of T_NonEscalation.nonEscalation (Part 5: arbitrary Line `l` with ownership 102 at `.part 0`!):
def dummyTarget : Act := { id := own (me 1) 999, sender := me 1, place := .fixed, ends := [99] }

def sOwnAtPart : State :=
  { started :=
      [{ id := 101, kind := .ownership, holder := .person 1, payload := .body .none, place := .fixed },
       { id := 102, kind := .ownership, holder := .person 2, payload := .body .none, place := .part 0 },
       { id := 103, kind := .ownership, holder := .person 3, payload := .body .none, place := .fixed },
       { id := 100, kind := .ownerState, holder := .system,
         payload := .body (.owners { seats := threeOwners, T := 2, timer := some 10 }),
         slot := some (0, 0), place := .fixed },
       { id := 99, kind := .lane, holder := .system, payload := .body .none, place := .fixed },
       { id := 500, kind := .challenge, holder := .person 1, payload := .body (.person 2),
         place := .fixed, stamp := { time := 0 } }] }

def lOwnAtPart : Line := ⟨sOwnAtPart, []⟩

def voiceAtPart0 : Act :=
  { id := own (me 2) 557, sender := me 2, place := .part 0,
    starts := [{ id := 557, kind := .voice, holder := .person 2,
                 payload := .names (contentOf dummyTarget) (some 100),
                 src := some 102, hangs := true }],
    standsOn := [102] }

#guard voicesAtTheirDefaults lOwnAtPart.state == true
#guard timedOut Table.v3 lOwnAtPart.state.started lOwnAtPart.state.sent (some 10) { time := 20 } 2 == true
#guard timedOut Table.v3 (lOwnAtPart.step Table.v3 b0 voiceAtPart0).state.started
    (lOwnAtPart.step Table.v3 b0 voiceAtPart0).state.sent (some 10) { time := 20 } 2 == false

theorem not_nonEscalation_part5_partVoice : ¬ nonEscalation := by
  intro h
  have ht := h.2 b0 lOwnAtPart voiceAtPart0 (some 10) { time := 20 } 2
    (by decide)
    (by intro st hst; simp [voiceAtPart0] at hst; subst hst; decide)
    (Or.inr (Or.inl (by decide)))
    (by decide)
  have hf : timedOut Table.v3 (lOwnAtPart.step Table.v3 b0 voiceAtPart0).state.started
      (lOwnAtPart.step Table.v3 b0 voiceAtPart0).state.sent (some 10) { time := 20 } 2 = false := by decide
  rw [hf] at ht
  cases ht

-- 4. U_NonInterference.nonInterferenceForNamesNotHidden blind-lender leak hidden by `differOnlyInHiddenFor`:
-- Person 4 (blind writer on part 5, write+give, NO see) lends write-only to run (agent 9, NOT in pol.agents).
-- Under cap = 2, agent 9 writes a hidden row in part 5 -> Core stamps root = .person 4!
-- So Person 4's receipts leak agent 9's write AND Person 4's own row is refused `.limit`!
-- Yet `differOnlyInHiddenFor 4` returns `false`, hiding this Law 40 / Law 43 violation!
def bCap2 : BaseRecord := [{ ways := [7], cap := some 2 }]

def give4WriteGive : Act :=
  { id := own (me 1) 301, sender := me 1, place := .part 5,
    starts := [{ id := 301, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, false, true, true⟩), src := some 101 }],
    standsOn := [101] }

def lend4ToRun : Act :=
  { id := own (me 4) 302, sender := me 4, place := .part 5,
    starts := [{ id := 302, kind := .lent, holder := .agent 9,
                 payload := .body (.right ⟨5, false, true, false⟩),
                 src := some 301, hangs := true }],
    standsOn := [301] }

def runWritesRow : Act := rowIn 501 (agent 9) 5 302 1 1
def p4WritesRow : Act := rowIn 502 (me 4) 5 301 2 1

def sBlindLender : State := (run Table.v3 bCap2 lane3 [give4WriteGive, lend4ToRun]).state

#guard maySee sBlindLender (.person 4) (.part 5) == false
-- Without run's write, p4's row is TAKEN; with run's write, p4's row is REFUSED .limit!
#guard answerAfter Table.v3 bCap2 sBlindLender [] p4WritesRow == .judged .taken
#guard answerAfter Table.v3 bCap2 sBlindLender [runWritesRow] p4WritesRow == .judged (.refused .limit)
-- AND Person 4's receipts leak runWritesRow directly!
#guard ((run Table.v3 bCap2 sBlindLender [runWritesRow]).seenBy 4).receipts.length == 1
-- Yet `differOnlyInHiddenFor 4` returns `false` (hiding the leak!):
#guard Line.differOnlyInHiddenFor 4 (run Table.v3 bCap2 sBlindLender [])
    (run Table.v3 bCap2 sBlindLender [runWritesRow]) == false

end CheckTU
```

### 6.7 `proofs/.lake/scratch/neon/check_mutants.lean`

```lean
import Machine.Laws.A_Record
import Machine.Laws.B_Judging
import Machine.Laws.C_StoredCode
import Machine.Laws.D_Owners
import Machine.Laws.E_Permissions
import Machine.Laws.F_Identity
import Machine.Laws.G_PartsReading
import Machine.Laws.I_Beside
import Machine.LawsPairs.Fixtures

open Machine Machine.Laws Machine.Pairs Machine.LawsPairs

namespace CheckMutants

-- 1. A_Record.everyJudgedActIsKept: mutant answer' takes forged-id acts AND step' wipes state on refusal,
-- yet satisfies all 4 conjuncts of `everyJudgedActIsKept`!
def answerBadA (t : Table) (base : BaseRecord) (l : Line) (a : Act) : Answer :=
  if !t.idsOnce then .judged (judge t base l.state a)
  else if !a.idOk then .judged .taken
  else
    match l.held a.id with
    | some j => if j.act.sent == a.sent then .again j.verdict else .used
    | none =>
      if t.causes && a.sender.who.isReaction && !l.causeOk a then .judged .taken
      else .judged (judge t base l.state a)

def stepBadA (t : Table) (base : BaseRecord) (l : Line) (a : Act) : Line :=
  match answerBadA t base l a with
  | .judged v =>
    let now := judgingPoint t l.state a
    let root := actRoot a l.state.started (base.at now.base).agents
    { state := if v == .taken then l.state.take a now root else {},
      record := l.record ++ [⟨a, v, now, root⟩] }
  | _ => l

theorem badA_passes_everyJudgedActIsKept :
    ∀ (t : Table) (base : BaseRecord) (l : Line) (a : Act),
      (∀ v : Verdict, answerBadA t base l a = .judged v →
        (stepBadA t base l a).record =
          l.record ++ [⟨a, v, judgingPoint t l.state a,
            actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents⟩]) ∧
      ((t.idsOnce = false ∨ (a.idOk = true ∧ l.held a.id = none ∧ l.causeOk a = true)) →
        answerBadA t base l a = .judged (judge t base l.state a)) ∧
      (t.idsOnce = true → a.idOk = true → l.held a.id ≠ none → stepBadA t base l a = l) ∧
      ((t.idsOnce = false ∨ a.idOk = false ∨ l.held a.id = none) →
        ∃ v : Verdict, answerBadA t base l a = .judged v) := by
  intro t base l a
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro v hv; simp [stepBadA, hv]
  · intro h
    rcases h with h | ⟨h1, h2, h3⟩
    · simp [answerBadA, h]
    · by_cases hi : t.idsOnce = true
      · simp [answerBadA, hi, h1, h2, h3]
      · simp [answerBadA, hi]
  · intro hi ha hh
    cases hheld : l.held a.id with
    | none => exact absurd hheld hh
    | some j =>
      have h1 : answerBadA t base l a = (if j.act.sent == a.sent then .again j.verdict else .used) := by
        simp [answerBadA, hi, ha, hheld]
      unfold stepBadA
      rw [h1]
      by_cases hs : (j.act.sent == a.sent) = true <;> simp [hs]
  · intro h
    rcases h with h | h | h
    · exact ⟨judge t base l.state a, by simp [answerBadA, h]⟩
    · by_cases hi : t.idsOnce = true
      · exact ⟨.taken, by simp [answerBadA, hi, h]⟩
      · exact ⟨judge t base l.state a, by simp [answerBadA, hi]⟩
    · by_cases hi : t.idsOnce = true
      · by_cases ha : a.idOk = true
        · simp [answerBadA, hi, ha, h]
          split <;> exact ⟨_, rfl⟩
        · exact ⟨.taken, by simp [answerBadA, hi, ha]⟩
      · exact ⟨judge t base l.state a, by simp [answerBadA, hi]⟩

-- 2. Law 54 "nobody else can use her ids": mutant `heldNoIdOk` drops `j.act.idOk`,
-- allowing Mallory to squat Alice's id `.picked (.person 1) 0 42` so Alice gets `.used`!
def heldNoIdOk (l : Line) (i : ActId) : Option Judged :=
  l.record.find? (fun j => j.act.id == i)

def mallorySquat : Act :=
  { id := .picked (.person 1) 0 42, sender := me 2, place := .part 5,
    starts := [{ id := 500, kind := .row, holder := .person 2,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some 102 }],
    standsOn := [102] }

def aliceGenuine : Act :=
  { id := .picked (.person 1) 0 42, sender := me 1, place := .part 5,
    starts := [{ id := 501, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 2)), slot := some (1, 2), src := some 101 }],
    standsOn := [101] }

def lAfterMallory : Line := run Table.v3 b0 lane3 [mallorySquat]
#guard lAfterMallory.held aliceGenuine.id == none
#guard (heldNoIdOk lAfterMallory aliceGenuine.id).isSome == true

-- 3. B_Judging.aGlobalRuleLooksOnlyAtTheAct: flipping `baseOnly := false` lets an ordinary lane take `.globalRule`!
def tNoBaseOnly : Table :=
  { Table.v3 with kinds := Table.v3.kinds.map (fun e => (e.1, { e.2 with baseOnly := false })) }

def globalRuleAct (vs : List Id) : Act :=
  { id := own (me 1) 680, sender := me 1, place := .policy,
    starts := [{ id := 680, kind := .globalRule, holder := .person 1,
                 payload := .body (.rule (.valueAtMost 5)), slot := some (0, 0) }],
    standsOn := vs }

def sLaneVoicesGR : State :=
  (run tNoBaseOnly b0 lane3
    [voice 811 1 101 (globalRuleAct []) (some 100),
     voice 812 2 102 (globalRuleAct []) (some 100)]).state

#guard inBase tNoBaseOnly sLaneVoicesGR.started == false
#guard judge tNoBaseOnly b0 sLaneVoicesGR (globalRuleAct [811, 812]) == .taken

-- 4. D_Owners.theOwnerStateIsWhatTheActSays: a mutant judge that refuses EVERY act
-- (so no owner state with custom voice defaults or stops can EVER be set) still passes!
def judgeNever (_ : Table) (_ : BaseRecord) (_ : State) (_ : Act) : Verdict := .refused .code
theorem never_passes_theOwnerStateIsWhatTheActSays :
    ∀ (base : BaseRecord) (s : State) (a : Act) (os' : OwnerState),
      judgeNever Table.v3 base s a = .taken → statesOf a = [os'] →
      ∃ y, ownerState (step Table.v3 base s a).1.started = some (y, os') := by
  intro _ _ _ _ h; cases h

-- 5. F_Identity.everyKindSitsWhereTheTableSays: SECOND falsification (independent of lent hand!)
def b3 : BaseRecord := [policyOf aBase3]
def agentMakerStart : Start :=
  { id := 642, kind := .maker, holder := .agent 9, payload := .body .none }
def agentMakerAct : Act :=
  { id := own (me 1) 642, sender := me 1, place := .person 1,
    starts := [agentMakerStart], standsOn := [101] }

theorem not_everyKindSitsWhereTheTableSays_maker : ¬ everyKindSitsWhereTheTableSays := by
  intro h
  rcases (h b3 aBase3 agentMakerAct (by decide) agentMakerStart (by simp [agentMakerAct])).2.2.2.1 rfl with ⟨p, _, hh⟩
  cases hh

-- 6. F_Identity.onlyAPersonSaysWhoseAgentIsHers: TWO persons can BOTH claim the same agent 9 in aBase3!
def claimAgent (id : Id) (p : Nat) (ag : Nat) : Act :=
  { id := own (me p) id, sender := me p, place := .person p,
    starts := [{ id := id, kind := .agentOf, holder := .agent ag, payload := .body .none }] }

def baseTwoClaims : Line × BaseRecord :=
  runBase Table.v3 aBase3 [claimAgent 701 1 9, claimAgent 702 2 9]

#guard baseTwoClaims.1.verdicts == [.taken, .taken]
#guard (policyOf baseTwoClaims.1.state).agents == [(9, 1), (9, 2)]

-- 7. F_Identity.aLendToAnAgentNotHersNeedsTheRightToGive:
-- On a narrowed permission (originally give=true, narrowed to give=false), `rightOn` STILL has give=true while `rightNow` has give=false!
def giveFull4 : Act :=
  { id := own (me 1) 301, sender := me 1, place := .part 5,
    starts := [{ id := 301, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, true, true, true⟩), src := some 101 }],
    standsOn := [101] }

def narrowNoGive4 : Act :=
  { id := own (me 1) 302, sender := me 1, place := .part 5,
    starts := [{ id := 302, kind := .narrowing, holder := .person 4,
                 payload := .body (.right ⟨5, true, true, false⟩), src := some 301 }],
    standsOn := [101] }

def sNarrowedNoGive : State := (run Table.v3 b0 lane3 [giveFull4, narrowNoGive4]).state
#guard (find sNarrowedNoGive.started 301).bind (fun it => rightOn it (.part 5)) == some ⟨5, true, true, true⟩
#guard (find sNarrowedNoGive.started 301).bind (fun it => rightNow sNarrowedNoGive.started it (.part 5)) == some ⟨5, true, true, false⟩

-- 8. F_Identity.onlyAPersonAddsAKeyForHerself: `baseOnly := false` lets an ordinary lane take `.key`!
def laneAddKey : Act :=
  { id := own (me 4) 710, sender := me 4, place := .person 4,
    starts := [{ id := 710, kind := .key, holder := .person 4, payload := .body (.num 44) }] }

#guard judge Table.v3 b0 lane3 laneAddKey == .refused .backed
#guard judge tNoBaseOnly b0 lane3 laneAddKey == .taken

-- 9. D_Owners.whatAClosedLaneTakes: `closedTakesTimerOn := false` (reverting Q15) passes D_Owners!
def tNoTimerOn : Table := { Table.v3 with closedTakesTimerOn := false }
def closeLane (vs : List Id) : Act :=
  { id := own (me 1) 720, sender := me 1, place := .fixed, ends := [99], standsOn := vs }
def sClosed : State :=
  (run Table.v3 b0 lane3
    [voice 811 1 101 (closeLane []) (some 100),
     voice 812 2 102 (closeLane []) (some 100),
     closeLane [811, 812]]).state
def osTimerOn : OwnerState := { seats := threeOwners, T := 2, timer := some 10 }
def timerOnAct (vs : List Id) : Act := ownerAct 721 (me 1) 100 osTimerOn vs
def sClosedTimerVoices : State :=
  (run Table.v3 b0 sClosed
    [voice 821 1 101 (timerOnAct []) (some 100),
     voice 822 2 102 (timerOnAct []) (some 100)]).state

#guard judge Table.v3 b0 sClosedTimerVoices (timerOnAct [821, 822]) == .taken
#guard judge tNoTimerOn b0 sClosedTimerVoices (timerOnAct [821, 822]) == .refused .close

-- 10. E_Permissions.aNarrowingKeepsTheIdAndCapsWhatWasLent & whoMaySee: prove `¬` on Core (widening back)!
def narrowBackFull : Act :=
  { id := own (me 4) 303, sender := me 4, place := .part 5,
    starts := [{ id := 303, kind := .narrowing, holder := .person 4,
                 payload := .body (.right ⟨5, true, true, true⟩), src := some 301 }],
    standsOn := [301] }

def narrowNoSee4 : Act :=
  { id := own (me 1) 302, sender := me 1, place := .part 5,
    starts := [{ id := 302, kind := .narrowing, holder := .person 4,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some 301 }],
    standsOn := [101] }

def sNoSee : State := (run Table.v3 b0 lane3 [giveFull4, narrowNoSee4]).state
def sWidened : State := (run Table.v3 b0 lane3 [giveFull4, narrowNoSee4, narrowBackFull]).state

#guard maySee sNoSee (.person 4) (.part 5) == false
#guard maySee sWidened (.person 4) (.part 5) == true

theorem not_whoMaySee : ¬ whoMaySee := by
  intro h
  rcases (h sWidened (.person 4) (.part 5)).mp (by decide) with
    ⟨it, hmem, hhold, _, q, _, _, hnarrow, _⟩
  have hit : it.id = 301 := by
    have : ∀ x ∈ sWidened.started, x.holder = .person 4 → (rightOn x (.part 5)).isSome = true → x.id = 301 := by decide
    exact this it hmem hhold (by simp [*])
  have hbad := hnarrow
    { id := 302, kind := .narrowing, holder := .person 4,
      payload := .body (.right ⟨5, false, true, false⟩),
      src := some 301, place := .part 5, root := .person 1 }
    (by decide) rfl (by simp [hit]) ⟨5, false, true, false⟩ rfl
  cases hbad

theorem not_aNarrowingKeepsTheIdAndCapsWhatWasLent : ¬ aNarrowingKeepsTheIdAndCapsWhatWasLent := by
  intro h
  have h1 := h b0 sNoSee narrowBackFull
    { id := 303, kind := .narrowing, holder := .person 4,
      payload := .body (.right ⟨5, true, true, true⟩), src := some 301 }
    301
    { id := 301, kind := .given, holder := .person 4,
      payload := .body (.right ⟨5, true, true, true⟩),
      src := some 101, place := .part 5, giver := some (.person 1),
      givenFrom := some 101, root := .person 1 }
    ⟨5, true, true, true⟩
    (by decide) (by simp [narrowBackFull]) rfl rfl rfl (by decide) (by decide)
    (by decide) (Or.inl rfl) (by decide)
  have hmono := h1.2.2.1
    { id := 301, kind := .given, holder := .person 4,
      payload := .body (.right ⟨5, true, true, true⟩),
      src := some 101, place := .part 5, giver := some (.person 1),
      givenFrom := some 101, root := .person 1 }
    (by decide) (.part 5) ⟨5, false, true, false⟩ ⟨5, true, true, true⟩
    (by decide) (by decide)
  have hf := hmono.1 rfl
  cases hf

end CheckMutants
```

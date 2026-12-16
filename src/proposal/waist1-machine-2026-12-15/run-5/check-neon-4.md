# Run 5, stage 4: breaking edition 4's statements again (`check-neon-4`)

Neon (`gemini-4-neon-xhigh`, through `agy`), 16 December 2026. Target: edition 4 of the Waist 1 Lean machine, `Frozen: 28c5f962` (`R5/START.md`), statements on `R5/neon-4-list.md`. The judge is `proofs/LAWS.md` (sixth pass) and Lean 4 (`cd proofs && lake env lean .lake/scratch/neon-4/<file>.lean`; no `lake build` run; no repo file modified except this report).

## Summary

- **Statements read:** **54 `Prop` statements** across 11 sections (`R5/neon-4-list.md` lists **59 names**: 54 `Prop` statements plus 5 helper definitions — `H_Reactions.heldCount`, `H_Reactions.stillCounted`, `I_Beside.keptFor`, `J.withCeiling`, `D_Owners.votedAsSaid` — all 59 audited and listed in the table below).
- **The statement is weak:** **22** of 54 (**22 checked in Lean**, 0 worked by hand) — 40.7% of the changed/new statements; **17 of these 22 were already proved in stage 3 (`R5/lawscheck-report.md`)**.
- **The core is wrong (unsettled):** **2** of 54 (**2 checked in Lean**, 0 worked by hand), broken by **2 brand-new unsettled core bugs** (`Bug1_LiveRows` and `Bug2_ActRootHijack`, 4 kernel-checked theorems, axioms `[propext]` only), both completely independent of the settled D6 `rightsSeenBy` bug (`R5/next-edition.md` line 33).
- **Settled (not counted):** **5** statements whose break's cause is already in `R5/next-edition.md` and `proofs/Machine/Proofs/LawsCheck.lean` (`E_Permissions.aPermissionIsEndedByOneOfFour`, `E_Permissions.aPermissionIsSeenByTheSameFour`, `E_Permissions.whoMaySee`, `F_Identity.theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay`, `J.aRaisedCeilingChangesNoVerdictUnderTheOld` — plus the settled D6 `rightsSeenBy` cause noted beside U's two new unsettled causes, and settled map/section-L notes on H and I).
- **Holds:** **25** of 54 (all 25 worked by hand; never marked certain).

### Breaks, worst first (24 statements: 2 core wrong + 22 weak; all 24 checked in Lean)

1. `U_NonInterference.nonInterference` — **core wrong** (two new unsettled core bugs: `countFor`/`liveRows` lets a hidden `:replaces` write drop a blind writer's row count and flip `.refused .limit` → `.taken`; `actRoot` reads `(stood a started).head?` across parts so a reaction's hidden part-5 lend hijacks Person 4's unrelated part-6 lend and flips Person 4's first part-5 row `.taken` → `.refused .limit`; `seenBy`, `rightsSeenBy`, `hersToLearn` identical in both) — **checked in Lean** (`CoreBugs.lean`, `[propext]`).
2. `U_NonInterference.nonInterferenceForNamesNotHidden` — **core wrong** (same two new unsettled core bugs — `countFor`/`liveRows` and `actRoot` cross-part hijack — where Person 4's probe act names nothing hidden; all reads identical) — **checked in Lean** (`CoreBugs.lean`, `[propext]`).
3. `D_Owners.aVoiceIsUsedUpByTheActItLetsThrough` — **weak (empty/vacuous at the base)** (Law 53): reuses the old `b : BaseRecord` in the second `nextActAt`, which is provably `False` after any taken base act on `.policy` or `.person p` (`base_policy_step_vacuous`); a mutant that never uses up voices on base policy/person acts lets one voice add sign-in way 7 twice yet passes this stage-3-proved statement — **checked in Lean** (`WeakTD.lean`).
4. `T_NonEscalation.nonEscalation` — **weak** (Laws 24, 25): part 4 omits `st.kind = .given → it.hangs = false` and exempts `st.holder = a.sender.who` from `q.give = true` (letting a borrower turn a non-givable lend into a permanent self-give surviving revocation), and guards `st.holder = .everyone` only under `st.kind = .given` (letting a non-owner lend to `.everyone`) — **checked in Lean** (`WeakTD.lean`).
5. `E_Permissions.agentsRunsAndReactionsOnlyBorrow` — **weak** (Law 25): never checks that a `.given` comes from a non-hanging source, letting an agent escalate a `.lent` right into a permanent `.given` (`hangs = false`) to a person that survives revocation, while passing this stage-3-proved statement — **checked in Lean** (`WeakABEFG.lean`).
6. `H_Reactions.oneCountAppliesToEveryParty` — **weak** (Laws 43, 44): `lawRoots` offers every item in `stood a started` regardless of part or `st.src`, letting a machine bypass Owner 1's part-5 limit and drain Person 4's part-5 limit via Person 4's unrelated part-6 lend in `standsOn`, while passing this stage-3-proved statement — **checked in Lean** (`WeakExtra.lean`).
7. `B_Judging.aTakenWriteIsWithinTheLimitInForce` — **weak** (Laws 43, 44): `countedTo` copies `actRoot`'s cross-part `.head?` bug (and pins `.head?`, a choice Law 43 leaves open), letting a machine — including the frozen core — bypass Owner 1's part-5 limit and drain Person 4's part-5 limit via an unrelated part-6 lend placed first in `standsOn` — **checked in Lean** (`WeakExtra.lean`).
8. `A_Record.everyJudgedActIsKept` — **weak** (Laws 2, 54): dead zone between clause 2 (`causeOk = true`) and clause 6 (`isReaction = true`) lets a mutant skip `judge` and return `.judged .taken` for any non-reaction carrying a fake cause (e.g., an unsigned stranger), while passing this stage-3-proved statement — **checked in Lean** (`WeakABEFG.lean`).
9. `F_Identity.aRevokedKeyStopsWorkingWithinTheDoorsLag` — **weak** (Law 32): restricts to `a.place = .fixed` and `signaturesAreOnAt`, omitting `onKeys` acts in `.person p` (and lanes born with signatures on), so a mutant accepting revoked keys on key-management acts past `d.lag` passes this stage-3-proved statement — **checked in Lean** (`WeakExtra.lean`).
10. `F_Identity.anActOnAPartOrThePolicyIsUnsigned` — **weak** (Laws 32, 56): `onKeys a l.state.started = false` excludes a person's first key (which Law 32 declares unsigned), so a mutant requiring a signature on first keys passes this stage-3-proved statement — **checked in Lean** (`WeakABEFG.lean`).
11. `B_Judging.aVerdictReadsHerStandingOnlyFromTheIdsItNames` — **weak** (Law 59, D6): asks `it.holder = a.sender.who` instead of `it.heldBy a.sender.who = true`, missing unnamed `.everyone` gives, so a mutant letting any person write with `standsOn = []` whenever an unnamed `.everyone` write right exists passes — **checked in Lean** (`WeakABEFG.lean`).
12. `B_Judging.anActComesThroughALiveSignInWay` — **weak** (Laws 23, 30, 31): first disjunct `a.sender.who.isReaction = true` lacks `a.sender.deploy = false`, letting a mutant take an unbacked stored reaction with `deploy := true` anywhere (mirroring the settled D1 core bug), and omits Law 30's "ends no ownership and no permission" — **checked in Lean** (`WeakABEFG.lean`).
13. `G_PartsReading.replacesNamesARowOfItsCellAndNeedsSee` — **weak** (Laws 39, 59): omits `stands l.state.started l.state.ended i = true` on the named see right, letting a mutant take a replacing write standing on an ended see right whenever the sender holds another unnamed live see right, while passing this stage-3-proved statement — **checked in Lean** (`WeakABEFG.lean`).
14. `D_Owners.whatAClosedLaneTakes` — **weak** (Law 20): ends clause forbids only `.lane` and non-silence `.ownership`, letting a mutant take acts ending `.row`, `.rule`, or `.limit` items in a closed lane, while passing this stage-3-proved statement — **checked in Lean** (`WeakTD.lean`).
15. `D_Owners.whatOnlyTakesAwayIsAtLevelZero` — **weak** (Laws 19, 20): checks only internal helpers `Act.level = 0 ∧ levelAt = 0` and never mentions `judge` or `refuser`, so a mutant judge refusing every `.voice` in a closed lane with `.refused .close` passes this stage-3-proved statement — **checked in Lean** (`WeakTD.lean`).
16. `E_Permissions.eachOfTheFourCanEndAPermission` — **weak** (Laws 28, 45): restricts to `it.kind = .given ∨ it.kind = .lent`, omitting `.release`, so a mutant making every stored-reaction release un-endable passes this stage-3-proved statement — **checked in Lean** (`WeakABEFG.lean`).
17. `G_PartsReading.anActHasOnePlace` — **weak** (Law 57): first half is a type tautology and second half checks only that other places' clocks do not move, so a mutant taking `.policy` acts in a lane and judging them by `.fixed`'s clock passes this stage-3-proved statement — **checked in Lean** (`WeakABEFG.lean`).
18. `B_Judging.aGlobalRuleLooksOnlyAtTheAct` — **weak** (Laws 9, 19): second half checks only `.refused .rule`, so a mutant where global rules refuse `.given` acts with `.refused .code` passes this stage-3-proved statement — **checked in Lean** (`WeakABEFG.lean`).
19. `D_Owners.onlyTheMakingOfALaneIsJudgedByThePolicy` — **weak** (Laws 9, 19, 55, 58): second half varies only `cap`, `globalRules`, `lanesByRight`, omitting `maxLends`, `lanesPace`, and `distances`, so a mutant refusing fixed-path "I am here" when `lanesPace = some 0` passes this stage-3-proved statement — **checked in Lean** (`WeakTD.lean`).
20. `A_Record.aVerdictReadsOnlyThePersonsItNames` — **weak** (Law 3): `Act.readsItsMakers` is `true` for every non-part act, forcing `pol.makers` to agree on `.fixed` acts in non-draft lanes, so a mutant reading `pol.makers` on an agent's `.fixed` act in a person-made lane passes this stage-3-proved statement — **checked in Lean** (`WeakABEFG.lean`).
21. `D_Owners.aClosedLaneStaysReadable` — **weak** (Law 20): checks only `Line.seenBy` for persons `p : Nat`, omitting `Line.seenByParty` for agents/reactions holding live see lends, so a mutant hiding rows from agents after close passes — **checked in Lean** (`WeakTD.lean`).
22. `D_Owners.anOwnerActIsJudgedByTheStateItLeaves` — **weak** (Laws 18, 23): via `votedAsSaid`, requires `a.sender.deploy = false` and a live sign-in way, making it silent during the base's deploy lock window (where the core takes the first owner's owner acts) — **checked in Lean** (`WeakTD.lean`).
23. `D_Owners.anIAmHereIsTakenWhileSheOwns` — **weak** (Laws 21, 23): requires `a.sender.deploy = false` and a live sign-in way, making it silent during the base's deploy lock window (where the core takes the first owner's "I am here"), while passing this stage-3-proved statement — **checked in Lean** (`WeakTD.lean`).
24. `D_Owners.herVoiceIsTakenBack` — **weak** (Laws 23, 53): requires `a.sender.deploy = false` and a live sign-in way, making it silent during the base's deploy lock window (where the core takes the first owner's voice take-back), while passing this stage-3-proved statement — **checked in Lean** (`WeakTD.lean`).

---

## Full Table (one row per statement on `R5/neon-4-list.md`, plus the 5 helper definitions)

| # | Name | Section | Law(s) | Verdict & Cause | Mark |
|---|---|---|---|---|---|
| 1 | `A_Record.everyJudgedActIsKept` | A_Record | 2, 54 | **weak** — dead zone skips `judge` for non-reaction with `causeOk = false` (`W1`) | checked in Lean |
| 2 | `A_Record.aTakenActWritesOnlyAtItsOnePlace` | A_Record | 7, 29, 53, 57 | holds (second mend closed D7 `usesUp` gap) | worked by hand |
| 3 | `A_Record.anActInTheBaseIsJudgedAtItsOwnPosition` | A_Record | 5, 7 | holds (D10 `b.length - 1`) | worked by hand |
| 4 | `A_Record.aVerdictReadsOnlyThePersonsItNames` | A_Record | 3 | **weak** — `Act.readsItsMakers` too wide on `.fixed` in non-draft lane (`W2`) | checked in Lean |
| 5 | `B_Judging.theBaseJudgesAnActByItsNewestPolicy` | B_Judging | 3, 7, 30 | holds (D10 `b.length - 1`) | worked by hand |
| 6 | `B_Judging.anActComesThroughALiveSignInWay` | B_Judging | 9, 23, 30, 31 | **weak** — `isReaction` disjunct permits `deploy := true`; omits Law 30's "ends no ownership/permission" (`W3`) | checked in Lean |
| 7 | `B_Judging.aTakenWriteIsWithinTheLimitInForce` | B_Judging | 9, 19, 43, 44, 50, 51 | **weak** — `countedTo` copies `actRoot`'s cross-part `.head?` bug & pins multi-lend choice (`W21`) | checked in Lean |
| 8 | `B_Judging.aGlobalRuleLooksOnlyAtTheAct` | B_Judging | 9, 13, 19 | **weak** — only constrains `.refused .rule` tag, allowing global rules to refuse `.given` as `.code` (`W4`) | checked in Lean |
| 9 | `B_Judging.anIdIsMadeForItsLane` | B_Judging | 54 | holds (D2 line number) | worked by hand |
| 10 | `B_Judging.aVerdictReadsHerStandingOnlyFromTheIdsItNames` | B_Judging | 59 | **weak** — asks `it.holder = a.sender.who`, missing unnamed `.everyone` gives under D6 (`W5`) | checked in Lean |
| 11 | `E_Permissions.passingARightToAPersonNeedsTheRightToGive` | E_Permissions | 24 | holds (D6 `Item.heldBy`) | worked by hand |
| 12 | `E_Permissions.onlyAnOwnerGivesToEveryone` | E_Permissions | 24 | holds (mended to cover `.given ∨ .lent ∨ .release`) | worked by hand |
| 13 | `E_Permissions.agentsRunsAndReactionsOnlyBorrow` | E_Permissions | 16, 25 | **weak** — omits `!it.hangs` on `.given` source, permitting borrow-to-give escalation (`W6`) | checked in Lean |
| 14 | `E_Permissions.aPermissionIsEndedByOneOfFour` | E_Permissions | 28 | **settled** (core wrong, D6: `endBacked` `.giverById` reads `x.heldBy`, `next-edition.md:27`, `LawsCheck.lean:70`) | worked by hand |
| 15 | `E_Permissions.eachOfTheFourCanEndAPermission` | E_Permissions | 28, 45 | **weak** — omits `.release`, allowing a mutant to refuse all release endings (`W7`) | checked in Lean |
| 16 | `E_Permissions.aPermissionIsSeenByTheSameFour` | E_Permissions | 28 | **settled** (core wrong, D6: `rightsSeenBy` giver branch reads `x.heldBy`, `next-edition.md:28`, `LawsCheck.lean:73`) | worked by hand |
| 17 | `E_Permissions.whoMaySee` | E_Permissions | 25, 35 | **settled** (core wrong, D6: `maySee` lets agents/reactions see `.everyone` gives, `next-edition.md:25`, `LawsCheck.lean:76`) | worked by hand |
| 18 | `F_Identity.everyActOnTheFixedPathIsSigned` | F_Identity | 32 | holds (D1/D2 `signaturesAreOnAt`) | worked by hand |
| 19 | `F_Identity.anActOnAPartOrThePolicyIsUnsigned` | F_Identity | 32, 56 | **weak** — `onKeys = false` excludes her first key, which Law 32 declares unsigned (`W8`) | checked in Lean |
| 20 | `F_Identity.aRevokedKeyStopsWorkingWithinTheDoorsLag` | F_Identity | 32, 58 | **weak** — restricts to `a.place = .fixed`, omitting `onKeys` acts in `.person p` & lanes born signed (`W19`) | checked in Lean |
| 21 | `F_Identity.everyKindSitsWhereTheTableSays` | F_Identity | 9, 56, 57, 58 | holds (D8 kinds added, `baseOnly` checked) | worked by hand |
| 22 | `F_Identity.theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay` | F_Identity | 23, 31, 56 | **settled** (core wrong, D1: `Backed` checks `isReaction` before `deploy`, `next-edition.md:40`, `LawsCheck.lean:85`; also proved in `CoreBugs.lean`) | checked in Lean |
| 23 | `G_PartsReading.replacesNamesARowOfItsCellAndNeedsSee` | G_PartsReading | 39, 59 | **weak** — omits `stands l.state.started l.state.ended i = true` on named see right (`W9`) | checked in Lean |
| 24 | `G_PartsReading.aStaleWriteIsRefusedByDefault` | G_PartsReading | 39 | holds (mended for D5, D6, `deploy = false`, `holder = sender`) | worked by hand |
| 25 | `G_PartsReading.aWriteThatNamesNoRowIsTaken` | G_PartsReading | 29, 39 | holds (mended for D5, D6, `deploy = false`, `holder = sender`) | worked by hand |
| 26 | `G_PartsReading.theCodeDoesNotCheckBasedOn` | G_PartsReading | 39 | holds (D5; mended to check `Line.answer` and `Line.step`) | worked by hand |
| 27 | `G_PartsReading.aReceiptIsReadByItsSenderAndTheOwners` | G_PartsReading | 40 | holds (D12; mended to check all receipts in `record` via `seenByParty` and `seenBy`) | worked by hand |
| 28 | `G_PartsReading.anActHasOnePlace` | G_PartsReading | 57 | **weak** — type tautology + checks only other clocks unchanged; permits `.policy` acts in lanes judged by `.fixed`'s clock (`W10`) | checked in Lean |
| 29 | `G_PartsReading.aReadGivesBasedOnBack` | G_PartsReading | 39 | holds (D5; mended to preserve older receipts) | worked by hand |
| 30 | `H_Reactions.oneCountAppliesToEveryParty` | H_Reactions | 43, 44, 51 | **weak** — `lawRoots` offers every lend in `stood` regardless of part/`src`, permitting cross-part limit bypass & drain (`W20`; replacing-at-limit and unkept-agent notes settled in `cause-map.md` §6) | checked in Lean |
| — | `H_Reactions.heldCount` *(helper def)* | H_Reactions | 43, 51 | helper def (mirrors `countFor` with `countHeld = true`; shares `liveRows` with Bug 1 on U) | worked by hand |
| — | `H_Reactions.stillCounted` *(helper def)* | H_Reactions | 39, 51 | helper def (mirrors `countFor`'s `liveRows`/`stands` predicate) | worked by hand |
| 31 | `I_Beside.aHoldIsMadeOnlyByUploading` | I_Beside | 46, 47, 60 | holds (D3 `keptFor`; unkept-agent root settled in `cause-map.md` §6 line 3; digest tie C21 settled in `next-edition.md:8`) | worked by hand |
| — | `I_Beside.keptFor` *(helper def)* | I_Beside | 47, 60 | helper def (mirrors `actRoot`/`writerOf` `agents.find?`) | worked by hand |
| 32 | `I_Beside.readingBytesNeedsSee` | I_Beside | 46 | holds (D15 `ReachedWorld`; D6 `maySee` for agents settled in `next-edition.md:25`) | worked by hand |
| 33 | `I_Beside.bytesAreKeptOnlyForATakenUpload` | I_Beside | 46 | holds (D15 `ReachedWorld`; digest tie C21 settled in `next-edition.md:8`) | worked by hand |
| 34 | `I_Beside.erasingOneHoldRemovesNoOther` | I_Beside | 47 | holds (D15 `ReachedWorld`; D7 `usedBy` never names a hold on reached lines) | worked by hand |
| 35 | `J.aRaisedCeilingChangesNoVerdictUnderTheOld` | J_Limits | 49 | **settled** (core wrong, Law 49: no release history / fold re-judges kept acts, `next-edition.md:31,37`, `LawsCheck.lean:88`) | worked by hand |
| — | `J.withCeiling` *(helper def)* | J_Limits | 49 | helper def (updates `code.maxAct`) | worked by hand |
| 36 | `T_NonEscalation.nonEscalation` | T_NonEscalation | 21, 24, 25, 53, 56 | **weak** — part 4 permits borrow-to-self-give escalation (`!it.hangs` & self-give exemption) and non-owner `.lent` to `.everyone` (`W11`) | checked in Lean |
| 37 | `U_NonInterference.nonInterference` | U_NonInterference | 3, 28, 35, 36, 39, 40, 43, 44, 59 | **core wrong** — TWO new unsettled core bugs: `countFor`/`liveRows` hidden-replace limit leak (`Bug1`) & `actRoot` head-of-`standsOn` cross-part drain (`Bug2`), all reads identical (beside settled D6 `rightsSeenBy`, `next-edition.md:33`) | checked in Lean |
| 38 | `U_NonInterference.nonInterferenceForNamesNotHidden` | U_NonInterference | 3, 28, 35, 36, 39, 40, 43, 44, 59 | **core wrong** — same TWO new unsettled core bugs (`Bug1` `countFor`/`liveRows`, `Bug2` `actRoot` cross-part drain), probe act names nothing hidden (beside settled D6 `rightsSeenBy`, `next-edition.md:33`) | checked in Lean |
| 39 | `D_Owners.onlyAPersonIsAnOwner` | D_Owners | 16 | holds (D1 deploy exception, D2 `inBase`) | worked by hand |
| 40 | `D_Owners.onlyAnOwnerActChangesTheOwnerState` | D_Owners | 17, 21 | holds (D1 first seat, D2 `unmade`) | worked by hand |
| 41 | `D_Owners.anActThatTakesTPassesInOneWay` | D_Owners | 17, 20, 22, 47, 48, 52, 53, 56 | holds (mended to pass `Table.v5.idsOf a` to `takesT`, D9) | worked by hand |
| 42 | `D_Owners.aVoiceIsUsedUpByTheActItLetsThrough` | D_Owners | 53 | **weak (vacuous at base)** — second `nextActAt` reuses old `b`, impossible after any taken `.policy`/`.person p` base act (`W12`) | checked in Lean |
| 43 | `D_Owners.herVoiceIsTakenBack` | D_Owners | 23, 53 | **weak** — `a.sender.deploy = false` excludes the base's deploy lock window (`W17`) | checked in Lean |
| — | `D_Owners.votedAsSaid` *(helper def)* | D_Owners | 17, 23, 30, 32, 53 | helper def (imposes `a.sender.deploy = false`, causing `W17` on `anOwnerActIsJudgedByTheStateItLeaves`; owner-sender check is open in `LAWS.md` §L:642) | checked in Lean |
| 44 | `D_Owners.anOwnerActIsJudgedByTheStateItLeaves` | D_Owners | 17, 18, 23 | **weak** — via `votedAsSaid`, `a.sender.deploy = false` excludes the base's deploy lock window (`W17`) | checked in Lean |
| 45 | `D_Owners.onlyTheMakingOfALaneIsJudgedByThePolicy` | D_Owners | 9, 19, 55, 58 | **weak** — second half omits `maxLends`, `lanesPace`, `distances` (`W13`) | checked in Lean |
| 46 | `D_Owners.whatOnlyTakesAwayIsAtLevelZero` | D_Owners | 19, 20, 21 | **weak** — checks only internal `Act.level`/`levelAt`, never `judge`/`refuser` (`W14`) | checked in Lean |
| 47 | `D_Owners.theBaseNeverCloses` | D_Owners | 20 | holds (D1/D2) | worked by hand |
| 48 | `D_Owners.whatAClosedLaneTakes` | D_Owners | 19, 20 | **weak** — ends clause forbids only `.lane` and non-silence `.ownership`, allowing ending `.row`/`.rule`/`.limit` (`W15`) | checked in Lean |
| 49 | `D_Owners.aClosedLaneStaysReadable` | D_Owners | 20 | **weak** — checks `Line.seenBy` (persons) only, omitting `Line.seenByParty` for agents/reactions (`W18`) | checked in Lean |
| 50 | `D_Owners.aRemovalBySilenceIsTaken` | D_Owners | 20, 21 | holds (`deploy = false` in `votedAsSaid` is harmless: no 2-owner base state is reachable while `deployOpen = true`) | worked by hand |
| 51 | `D_Owners.anOwnerMayChallengeAnother` | D_Owners | 21 | holds (`deploy = false` is harmless: no 2-owner base state is reachable while `deployOpen = true`) | worked by hand |
| 52 | `D_Owners.anIAmHereIsTakenWhileSheOwns` | D_Owners | 19, 21, 23 | **weak** — `a.sender.deploy = false` excludes the base's deploy lock window (`W17`) | checked in Lean |
| 53 | `D_Owners.whoMayMakeALaneIsThePolicys` | D_Owners | 55 | holds (`{ line := .lane n }` covers all reached unmade lanes under `Table.v5` where `refuseEmpty = true`) | worked by hand |
| 54 | `D_Owners.aPersonWhoHasSignedInMakesALane` | D_Owners | 55 | holds (D1/D2) | worked by hand |

---

## Core Wrong Breaks (Unsettled) — Checked in Lean

Both unsettled `"core wrong"` breaks target `U_NonInterference.nonInterference` and `U_NonInterference.nonInterferenceForNamesNotHidden`. Crucially, in **both** counterexamples, `l1.seenBy 4 == l2.seenBy 4`, `l1.rightsSeenBy (.person 4) == l2.rightsSeenBy (.person 4)`, and `l1.hersToLearn Table.v5 (.part 5) == l2.hersToLearn Table.v5 (.part 5)` are **all true** — proving both bugs are completely distinct from the settled D6 `Line.rightsSeenBy` bug (`R5/next-edition.md` line 33, `LawsCheck.lean` lines 91–96).

### Core Bug 1 (`Bug1_LiveRows`): `countFor` filtering rows by `liveRows` leaks hidden `:replaces` writes to a blind writer (D11)

- **Statements broken:** `U_NonInterference.nonInterference`, `U_NonInterference.nonInterferenceForNamesNotHidden` (laws 36, 39, 43, 51, 59; non-interference).
- **Root cause in `Core.lean`:** Edition 4's D11 turned `Table.v3.countHeld := true`, so `countFor` (`Core.lean:2399-2401`) counts a row only if `(liveRows (slotItems s.started .row it.place it.slot)).any (·.id == it.id)`. When a blind writer (Person 4, holding write-only without see on part 5) writes row `R1a` in cell `(1, 1)`, and another party who CAN see part 5 (Owner 1) later writes a hidden row `R2` with `replaces := some R1a.id`, `R2` supersedes `R1a` in `liveRows` of cell `(1, 1)` — silently dropping `R1a` from Person 4's count (`2 → 1`). Person 4's subsequent blind write `R3` into an unrelated cell `(2, 2)` (naming nothing hidden) is `.refused .limit` without `R2` (`l1`) and `.taken` with `R2` (`l2`). Thus a blind writer detects hidden `:replaces` writes in a part she cannot see!
- **One person and her agents reach it?** **No.** Requires two persons: an owner (or writer with see) who sends the hidden replacing write, and a second person holding write-only (without see) on that part.
- **Wrongly takes an act or touches a stored form?** **Yes — wrongly takes an act** (`p4Row2` is taken under limit 2 in `l2` instead of refused `.limit`, leaking the hidden write; no stored form is touched).
- **History (`proofs/.lake/scratch/neon-4/CoreBugs.lean`, namespace `Bug1_LiveRows`):**
  1. `firstActs`, then Person 1 makes lane 5 (`mkLane5`).
  2. Person 1 gives Person 4 write-only (no see) on part 5 (`giveW4`).
  3. Person 1 sets limit = 2 on part 5 (`lim2`).
  4. Person 4 writes two rows `R1a` in `(1, 1)` and `R1b` in `(1, 2)` (`p4Rows1`), hitting her limit of 2. This is `l1`.
  5. In `l2`, Person 1 writes `p1Rep` in `(1, 1)` with `replaces := some R1a` (hidden from Person 4: she has no see on part 5 and is not an owner).
  6. Probe act `p4Row2`: Person 4 writes a row in `(2, 2)` standing only on `giveW4` (names nothing hidden).
  7. `l1.seenBy 4 == l2.seenBy 4`, `l1.rightsSeenBy (.person 4) == l2.rightsSeenBy (.person 4)`, `l1.hersToLearn Table.v5 (.part 5) == l2.hersToLearn Table.v5 (.part 5)` are all `true`, yet `l1.answer Table.v5 b p4Row2 == .judged (.refused .limit)` while `l2.answer Table.v5 b p4Row2 == .judged .taken`.
- **Lean answer (`cd proofs && lake env lean .lake/scratch/neon-4/CoreBugs.lean`, exit 0):**
  - `'Neon4CoreBugs.Bug1_LiveRows.nonInterference_false_by_liveRows' depends on axioms: [propext]`
  - `'Neon4CoreBugs.Bug1_LiveRows.nonInterferenceForNamesNotHidden_false_by_liveRows' depends on axioms: [propext]`

### Core Bug 2 (`Bug2_ActRootHijack`): `actRoot` reads `(stood a started).head?` across unrelated parts, letting a stored reaction hijack and drain another party's limit (Laws 43, 44, U)

- **Statements broken:** `U_NonInterference.nonInterference`, `U_NonInterference.nonInterferenceForNamesNotHidden` (and also breaks Laws 43 & 44's "no shared pool exists that one party can drain for the others", missed by `H_Reactions.oneCountAppliesToEveryParty` and `B_Judging.aTakenWriteIsWithinTheLimitInForce` — see W20 & W21).
- **Root cause in `Core.lean`:** `actRoot` (`Core.lean:1022-1025`) attributes a stored reaction's act to `(stood a started).head?` without requiring that the head item sits on `a.place` or is `st.src` of any start in `a`. Because `liveWith` permits extra live items held by the sender in `a.standsOn`, a stored reaction can place Person 4's **unrelated part-6 lend** first in `a.standsOn` (`[lendP4ToRx, lendP1ToRx]`) while lending on **part 5** from Owner 1's part-5 lend (`src := some lendP1ToRx`). The new part-5 lend hangs on `lendP1ToRx` (so Person 4 is NOT a lender above it and cannot see it via `rightsSeenBy`, and D12 hides reaction receipts from Person 4), yet `actRoot` stamps `root := .person 4` on the new part-5 lend — charging Person 4's part-5 limit of 1! Person 4's very first row on part 5 is `.taken` in `l1` and `.refused .limit` in `l2`. Furthermore, as shown in `WeakExtra.lean` (`rxWriteP4First`), this simultaneously lets Owner 1 **bypass her own part-5 limit of 1** (writing from her part-5 lend while already at count 3 under limit 1) and **drain Person 4's part-5 quota**!
- **One person and her agents reach it?** **No.** Requires two persons (Owner 1 lending part 5 and Person 4 lending part 6) plus a stored reaction.
- **Wrongly takes an act or touches a stored form?** **Yes — in the limit-bypass direction (`WeakExtra.lean`: `rxWriteP4First`), it wrongly takes an act** when Owner 1 is already over her part-5 limit of 1 by charging the write to Person 4 via Person 4's unrelated part-6 lend; in the `CoreBugs.lean` U witness (`p4FirstRow`), it wrongly refuses Person 4's first part-5 row with `.refused .limit`, leaking the hidden lend. No stored form is touched.
- **History (`proofs/.lake/scratch/neon-4/CoreBugs.lean`, namespace `Bug2_ActRootHijack`):**
  1. `firstActs`, then Person 1 makes lane 5 (`mkLane5`).
  2. Person 1 gives Person 4 write-only on part 5 (`giveW4_p5`) and write+give on part 6 (`giveWG4_p6`).
  3. Person 4 lends part 6 to stored reaction 3 (`lendP4ToRx`).
  4. Person 1 lends part 5 (with give) to reaction 3 (`lendP1ToRx`), writes a trigger row in part 5 (`trigRow`), and sets limit = 1 on part 5 (`lim1_p5`). This is `l1`.
  5. In `l2`, reaction 3 runs `rxHijackLend` on part 5 with `standsOn := [lendP4ToRx, lendP1ToRx]` and `starts := [lent part 5 to person 9, src := some lendP1ToRx]`. Taken, hidden from Person 4, and stamped `root := .person 4`.
  6. Probe act `p4FirstRow`: Person 4 writes her very first row into part 5 standing on `giveW4_p5` (names nothing hidden).
  7. `l1.seenBy 4 == l2.seenBy 4`, `l1.rightsSeenBy (.person 4) == l2.rightsSeenBy (.person 4)`, `l1.hersToLearn Table.v5 (.part 5) == l2.hersToLearn Table.v5 (.part 5)` are all `true`, yet `l1.answer Table.v5 b p4FirstRow == .judged .taken` while `l2.answer Table.v5 b p4FirstRow == .judged (.refused .limit)`.
- **Lean answer (`cd proofs && lake env lean .lake/scratch/neon-4/CoreBugs.lean`, exit 0):**
  - `'Neon4CoreBugs.Bug2_ActRootHijack.nonInterference_false_by_actRoot' depends on axioms: [propext]`
  - `'Neon4CoreBugs.Bug2_ActRootHijack.nonInterferenceForNamesNotHidden_false_by_actRoot' depends on axioms: [propext]`

*(Note on `Bug3_DeployReaction` in `CoreBugs.lean`: we independently kernel-proved `¬ F_Identity.theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay` with `[propext]` on a single-owner + reaction history `firstActsP1Only` before `R5/next-edition.md` line 40 and `LawsCheck.lean` line 85 landed. Because its cause is now recorded there, it is classified **settled** and not counted above.)*

---

## Weak Statement Breaks (22 Statements) — All 22 Checked in Lean

Every weak break below replaces the machine's judge/step/read with a concrete mutant that violates `proofs/LAWS.md` (demonstrated by `#guard`s on reached histories) and **proves in Lean** (zero `sorry`, standard axioms `propext`/`Classical.choice`/`Quot.sound` only) that the statement as written still holds of the mutant. Full verbatim scratch files are included in the Appendix.

### W1. `A_Record.everyJudgedActIsKept` — dead zone skips `judge` (Laws 2, 54)
- **What is wrong:** Clause 2 equates `Line.answer` to `judge` only when `l.causeOk a = true`; clause 6 forces refusal on `l.causeOk a = false` only when `a.sender.who.isReaction = true`. Any non-reaction act with `a.idOk = true`, `l.held a.id = none`, and `l.causeOk a = false` (e.g., an unsigned stranger with `id := .caused (.person 9) fake` and `cause := some ⟨fake, ...⟩`) falls into a dead zone where no clause requires consulting `judge` or refusing!
- **Mutant & Lean check (`WeakABEFG.lean`, `W1_A_EveryJudged`):** `answerM` returns `.judged .taken` on `deadZone`; `strangerFakeCause` is refused `.backed` by the core and `.taken` by `answerM`, yet `W1_A_EveryJudged.mutant_passes` holds (`[propext, Quot.sound]`).

### W2. `A_Record.aVerdictReadsOnlyThePersonsItNames` — `Act.readsItsMakers` too wide on `.fixed` (Law 3)
- **What is wrong:** `Act.readsItsMakers s a` returns `true` whenever `!a.place.isPart` — even on `.fixed` in an already-made, non-draft lane (made by Person 1). Thus `Policy.sameByLaw3` forces `pol.makers` for the sending agent to agree on `.fixed` acts where Law 3 forbids reading `makers`.
- **Mutant & Lean check (`WeakABEFG.lean`, `W2_A_Law3Makers`):** `judgeM` refuses agent `⟨4, 9⟩`'s `.fixed` act in Person 1's lane 5 with `.refused .code` whenever `pol.makers` lists `⟨4, 9⟩` (differing across two bases that differ only in `makers`), yet `W2_A_Law3Makers.mutant_passes` holds (`[propext, Quot.sound]`).

### W3. `B_Judging.anActComesThroughALiveSignInWay` — permits stored reaction with `deploy := true` (Laws 23, 30, 31)
- **What is wrong:** Its first disjunct is unqualified `a.sender.who.isReaction = true` (no `a.sender.deploy = false`), mirroring the settled D1 core bug (`next-edition.md:40`) so a mutant taking ANY stored reaction carrying `deploy := true` (even unbacked, in any lane, after ways exist) satisfies the statement. (Also omits Law 30's "ends no ownership and no permission by itself", acknowledged in its doc comment.)
- **Mutant & Lean check (`WeakABEFG.lean`, `W3_B_SignInDeployReaction`):** `judgeM` returns `.taken` whenever `a.sender.who.isReaction && a.sender.deploy`; `rogueRxDeploy` is refused `.backed` by the core and `.taken` by `judgeM`, yet `W3_B_SignInDeployReaction.mutant_passes` holds (`[propext]`).

### W4. `B_Judging.aGlobalRuleLooksOnlyAtTheAct` — constrains only the `.refused .rule` tag (Laws 9, 13, 19)
- **What is wrong:** Clause 2 says only `judge ... = .refused .rule → ∃ st ∈ a.starts, st.kind = .row`, never requiring that non-row acts are unaffected by `pol.globalRules`. A machine whose global rules refuse `.given` acts with `.refused .code` breaks Law 9 ("A global rule judges rows only") and Law 19 while passing the statement.
- **Mutant & Lean check (`WeakABEFG.lean`, `W4_B_GlobalRuleNonRow`):** `judgeM` refuses `giveP4` with `.refused .code` when `pol.globalRules` is nonempty; `W4_B_GlobalRuleNonRow.mutant_passes` holds (`[propext]`).

### W5. `B_Judging.aVerdictReadsHerStandingOnlyFromTheIdsItNames` — misses unnamed `.everyone` gives (Law 59, D6)
- **What is wrong:** Hypothesis `it.holder = a.sender.who` (`B_Judging.lean:393`) was not updated to `it.heldBy a.sender.who = true` for D6. An unnamed give to `.everyone` has `it.holder = .everyone ≠ .person p`, so the statement never tests whether unnamed `.everyone` gives influence a person's verdict.
- **Mutant & Lean check (`WeakABEFG.lean`, `W5_B_UnnamedEveryone`):** `judgeM_simple` lets Person 4 write a row with `standsOn = []` (`p4BlindNoStand`) whenever an unnamed `.everyone` write right exists in the lane (core refuses `.backed`, mutant returns `.taken`), yet `W5_B_UnnamedEveryone.mutant_passes` holds (`[propext, Quot.sound]`).

### W6. `E_Permissions.agentsRunsAndReactionsOnlyBorrow` — allows borrow-to-give escalation (Law 25)
- **What is wrong:** Checks only that `.given` goes to a person or `.everyone` and `.lent`/`.release` hangs on `src`. Never checks that a `.given` cannot come from a hanging/borrowed source (`!it.hangs`), violating Law 25 ("What a borrower passes on is lent from her borrow").
- **Mutant & Lean check (`WeakABEFG.lean`, `W6_E_BorrowToGive`):** `judgeM` lets agent `⟨4, 9⟩` turn Owner 1's lend `lendAg` into a permanent `.given` (`hangs = false`) to Person 4 (`agEscalatesGive`) that survives revocation of `lendAg` (core refuses `.backed`, mutant returns `.taken`), yet `W6_E_BorrowToGive.mutant_passes` holds (`[propext, Quot.sound]`).

### W7. `E_Permissions.eachOfTheFourCanEndAPermission` — omits `.release` (Laws 28, 45)
- **What is wrong:** Hypothesis restricts to `it.kind = .given ∨ it.kind = .lent`, omitting `.release` (a lend under Law 45, included in `aPermissionIsEndedByOneOfFour` and `aPermissionIsSeenByTheSameFour` in the same file).
- **Mutant & Lean check (`WeakABEFG.lean`, `W7_E_EndRelease`):** `endBackedM` returns `false` for every `.release`, making Owner 1's release `relAct` un-endable even by Owner 1 herself (`endRel`), yet `W7_E_EndRelease.mutant_passes` holds (`[propext]`).

### W8. `F_Identity.anActOnAPartOrThePolicyIsUnsigned` — excludes her first key (Laws 32, 56)
- **What is wrong:** Law 32 declares "for every act on a person's keys, her first key apart (law 56). Every other act is unsigned." The hypothesis `onKeys a l.state.started = false` excludes ALL key acts, including her first key (`firstKey_implies_onKeys`).
- **Mutant & Lean check (`WeakABEFG.lean`, `W8_F_FirstKeyUnsigned`):** `judgeM` refuses Person 4's unsigned first key (`p4FirstKey`) unless `key = some 99` (core takes unsigned, mutant refuses `.backed`), yet `W8_F_FirstKeyUnsigned.mutant_passes` holds (`[propext, Classical.choice, Quot.sound]`).

### W9. `G_PartsReading.replacesNamesARowOfItsCellAndNeedsSee` — omits `stands` on named see right (Laws 39, 59)
- **What is wrong:** The third conjunct requires `∃ i ∈ a.standsOn, ... find ... = some it ∧ it.heldBy ... ∧ rightNow ... = some q ∧ seesPart q = true` but omits `stands l.state.started l.state.ended i = true`. Meanwhile `maySee` can be satisfied by a separate unnamed live see right (`g1`).
- **Mutant & Lean check (`WeakABEFG.lean`, `W9_G_EndedSeeReplaces`):** Owner 1 gives Person 4 `g1` (live see+write) and `g2` (see, later ended); `judgeM` takes Person 4's replacing row `repOnDeadSee` standing only on ended `g2` (core refuses `.live`, mutant returns `.taken`), yet `W9_G_EndedSeeReplaces.mutant_passes` holds (`[propext, Classical.choice, Quot.sound]`).

### W10. `G_PartsReading.anActHasOnePlace` — tautology + allows lane `.policy` acts using `.fixed`'s clock (Law 57)
- **What is wrong:** First half is a constructor exhaustion tautology on `Place`. Second half checks only that `reachedOf` at `pl ≠ a.place` does not move — never checking that `.policy`/`.person p` acts are forbidden in a lane ("in the base also the base's policy or one person's record") or that judging reads only `a.place`'s clock.
- **Mutant & Lean check (`WeakABEFG.lean`, `W10_G_OnePlace`):** `stepM` takes `policyActInLane` (a `.signInWay` at `.policy` in lane 5!) and stamps it using `.fixed`'s clock (core refuses `.backed`, mutant returns `.taken`), yet `W10_G_OnePlace.mutant_passes` holds (`[propext]`).

### W11. `T_NonEscalation.nonEscalation` — two escalation holes in part 4 (Laws 24, 25)
- **What is wrong:**
  1. **(Borrow-to-self-give, Laws 24 & 25):** Part 4 never requires `st.kind = .given → it.hangs = false` and guards `q.give = true` under `st.holder ≠ a.sender.who →`. So a borrower holding a non-givable `.lent` right (`hangs = true`, `give = false`) can give herself a permanent `.given` (`hangs = false`) that survives revocation of the lend!
  2. **(Non-owner lend to `.everyone`, Law 24):** Part 4 guards `st.holder = .everyone → it.kind = .ownership ∧ it.holder = a.sender.who` only under `st.kind = .given →`, leaving `.lent` to `.everyone` unguarded (checking Fable's unmended by-hand break 2 in Lean).
- **Mutants & Lean checks (`WeakTD.lean`, `W11_T_NonEscalation`):**
  - `answerM1`/`stepM1` takes `p4SelfGiveFromLend` (Person 4 giving herself a permanent `.given` from Owner 1's non-givable lend; core refuses `.backed`; after Owner 1 ends the lend, Person 4's self-give still stands); `mutant1_passes` holds (`[propext, Classical.choice, Quot.sound]`).
  - `answerM2`/`stepM2` takes `p4LendEveryone` (non-owner Person 4 lending part 5 to `.everyone`, granting stranger Person 7 `maySee`; core refuses `.backed`); `mutant2_passes` holds (`[propext, Quot.sound]`).

### W12. `D_Owners.aVoiceIsUsedUpByTheActItLetsThrough` — VACUOUS at the base for every `.policy` and `.person p` act (Law 53)
- **What is wrong:** The statement passes the **same** `b : BaseRecord` to `nextActAt Table.v5 b l a` and to `nextActAt Table.v5 b (Line.after b (l.step Table.v5 b a) h) c`. At a reached base `l`, every taken act `a` on `.policy` (adding a sign-in way, cap, global rule, hand, etc.) or `.person p` (revoking another's key, erasing another's vault entry) adds a new base point under `baseStep`, so replaying `(l.step Table.v5 b a).record` yields `b.length + 1` base points while `line = .base`. No reached base has `b.length` points with that record, and no reached lane has `line = .base`, so the second `nextActAt` is **provably `False`**!
- **Vacuity proof, mutant & Lean check (`WeakTD.lean`, `W12_D_VoiceBaseVacuous`):**
  - `base_policy_step_vacuous` proves `¬ nextActAt Table.v5 b (Line.after b (l.step Table.v5 b a) h) c` for EVERY reached base `l` and EVERY taken `.policy` or `.person p` act `a` (`[propext, Classical.choice, Quot.sound]`).
  - `stepM` never ends `usedBy` on base `.policy`/`.person p` acts: in `baseStepM`, Owner 1's single voice `voiceFor7` lets `way7` pass **twice** (under picks 4 and 44; core refuses the second `.live`, mutant takes both), yet `W12_D_VoiceBaseVacuous.mutant_passes` holds (`[propext, Classical.choice, Quot.sound]`).

### W13. `D_Owners.onlyTheMakingOfALaneIsJudgedByThePolicy` — omits `maxLends`, `lanesPace`, `distances` (Laws 9, 19, 55, 58)
- **What is wrong:** Second half quantifies only over `{ base.at n with cap := c, globalRules := g, lanesByRight := l }`, leaving the base policy's other three non-sign-in fields (`maxLends`, `lanesPace`, `distances`) fixed.
- **Mutant & Lean check (`WeakTD.lean`, `W13_D_PolicyFixed`):** `judgeM` refuses Owner 1's fixed-path `here1` with `.refused .code` whenever `pol.lanesPace == some 0` (core takes it), yet `W13_D_PolicyFixed.mutant_passes` holds (`[propext]`).

### W14. `D_Owners.whatOnlyTakesAwayIsAtLevelZero` — never mentions `judge` or `refuser` (Laws 19, 20)
- **What is wrong:** Concludes only `a.level Table.v5 s.started = 0 ∧ levelAt Table.v5 s now a = 0` — an internal helper property that puts zero constraint on `judge` or `refuser`.
- **Mutant & Lean check (`WeakTD.lean`, `W14_D_LevelZeroNoJudge`):** `judgeM` refuses every `.voice` in a closed lane (`voiceInClosed` in `lClosed`) with `.refused .close` (core takes it, Law 20: "A closed lane takes any voice"), yet `whatOnlyTakesAwayIsAtLevelZero` is completely untouched (`mutant_passes`, `[propext]`).

### W15. `D_Owners.whatAClosedLaneTakes` — permits ending `.row`, `.rule`, `.limit`, `.setting`, `.ownerState` in a closed lane (Law 20)
- **What is wrong:** The ends clause says only `it.kind ≠ .lane ∧ (it.kind = .ownership → isRemovalBySilence ...)`. Every other kind — including `.row`, `.rule`, `.limit` — is allowed to be ended in a closed lane, violating Law 20 ("still takes acts that only take away: the ending or the narrowing of a permission and the erasing of bytes beside the line").
- **Mutant & Lean check (`WeakTD.lean`, `W15_D_ClosedEndsRow`):** `judgeM` takes `endRowAct` (ending a row in closed lane `lClosedWithRow`; core refuses `.backed`), yet `W15_D_ClosedEndsRow.mutant_passes` holds (`[propext, Quot.sound]`).

### W17 (3 statements). `D_Owners.herVoiceIsTakenBack`, `D_Owners.anIAmHereIsTakenWhileSheOwns`, `D_Owners.anOwnerActIsJudgedByTheStateItLeaves` — silent during the base's deploy lock window (Laws 18, 21, 23, 53)
- **What is wrong:** All three require `a.sender.deploy = false ∧ a.sender.verifier ∈ (policyFor b l.state a).ways` (the third via `votedAsSaid`). Law 23 states: "Until the base's policy first holds a sign-in way, her acts in the base carry a sign-in outcome that names the deploy in place of a sign-in way." At reached base `lDep` (`[firstKey1, seated1, voiceFor7]`, zero sign-in ways), the frozen core takes all three acts (`takeBackDep`, `hereDep`, `oaDep`) with `deploy = true`, yet all three statements are vacuous there. *(Verified by hand that `aRemovalBySilenceIsTaken` and `anOwnerMayChallengeAnother` are NOT weakened by `deploy = false` because no 2-owner base state is reachable while `deployOpen = true`; and `votedAsSaid`'s owner-sender condition is NOT a break because `LAWS.md` §L line 642 explicitly leaves open who may send a T-act.)*
- **Mutant & Lean check (`WeakTD.lean`, `W17_D_DeployLockWindow`):** `judgeM` refuses every fixed-path act with `deploy = true` once an owner state exists (refusing `takeBackDep`, `hereDep`, `oaDep` as `.refused .backed` where the core takes all three), yet `herVoiceIsTakenBack_mutant`, `anIAmHere_mutant`, and `anOwnerAct_mutant` all hold (`[propext]`).

### W18. `D_Owners.aClosedLaneStaysReadable` — checks `seenBy` (persons) only, omitting `seenByParty` for agents/reactions (Law 20)
- **What is wrong:** Checks `((l.step Table.v5 b a).seenBy p).rows = (l.seenBy p).rows` for persons `p : Nat` only, never mentioning `Line.seenByParty`.
- **Mutant & Lean check (`WeakTD.lean`, `W18_D_ClosedAgentRead`):** `seenByPartyM` returns `rows := []` for non-persons once `openOf l.state == .closed` (hiding `rowForAg` from agent `⟨4, 9⟩` holding live see lend `lendSeeAg` after `closeAct`, where `seenByParty` keeps 1 row), yet `aClosedLaneStaysReadable` is untouched (`mutant_passes`, `[propext]`).

### W19. `F_Identity.aRevokedKeyStopsWorkingWithinTheDoorsLag` — omits `onKeys` acts in `.person p` (Law 32)
- **What is wrong:** Restricts to `a.place = .fixed → signaturesAreOnAt l.state = true →`, omitting `onKeys` acts (`a.place = .person p`, which Law 32 explicitly requires to be signed except for a first key) and lanes born with signatures on.
- **Mutant & Lean check (`WeakExtra.lean`, `W19_F_RevokedKeyOnKeys`):** At reached base `lRev` (Person 1 adds key 22 signed with 11, then revokes key 11 signed with 22), `judgeM` takes `addKey33WithRevoked11` on `.person 1` signed with revoked key 11 (core refuses `.backed`), yet `W19_F_RevokedKeyOnKeys.mutant_passes` holds (`[propext]`).

### W20. `H_Reactions.oneCountAppliesToEveryParty` — `lawRoots` lets unrelated part-6 lends bypass & drain part-5 limits (Laws 43, 44)
- **What is wrong:** `lawRoots` offers `(stood a started).map rootHolder` — EVERY item in `a.standsOn` held by the reaction, without requiring `it.place = a.place` or `st.src = some it.id`. Even on the frozen core itself (`rxWriteP4First`), Owner 1 (holding 3 counted items on part 5 under limit 1!) has reaction 3 write into part 5 from Owner 1's part-5 lend by prepending Person 4's unrelated part-6 lend, bypassing Owner 1's limit and draining Person 4's limit of 1 (blocking Person 4's first part-5 row `p4FirstRow_p5`).
- **Mutant & Lean check (`WeakExtra.lean`, `W20_H_OneCountCrossPartDrain`):** `answerM`/`stepM` takes `rxWriteP4Last` (even with Person 4's unrelated part-6 lend LAST in `standsOn`, where the frozen core refuses `.limit`!) and stamps `root := .person 4`, bypassing Owner 1's limit and draining Person 4's part-5 limit so `p4FirstRow_p5` is refused `.limit`, yet `W20_H_OneCountCrossPartDrain.mutant_passes` holds (`[propext, Quot.sound]`).

### W21. `B_Judging.aTakenWriteIsWithinTheLimitInForce` — `countedTo` copies `actRoot`'s cross-part `.head?` bug (Laws 43, 44)
- **What is wrong:** `countedTo` hardcodes `((a.standsOn.filterMap (find started)).filter (·.holder == a.sender.who)).head?` regardless of `a.place` or `st.src` — both pinning the multi-lend choice Law 43 leaves open and mirroring `actRoot`'s cross-part drain bug (`rxWriteP4First` passes `writesCountedTo ... (countedTo ...) = 0 ≤ 1` while Owner 1 holds 3 items under limit 1!).
- **Mutant & Lean check (`WeakExtra.lean`, `W21_B_LimitCrossPartDrain`):** `answerM` takes any reaction part-5 write whose `standsOn.head?` is an unrelated part-6 lend of a victim under the part-5 limit (taking `rxPart5NoPart5Lend` where core refuses `.backed`), yet `W21_B_LimitCrossPartDrain.mutant_passes` holds (`[propext]`).

---

## Settled Breaks (5 Statements on `R5/neon-4-list.md`, Not Counted)

1. `E_Permissions.aPermissionIsEndedByOneOfFour` — core wrong, D6 (`endBacked` `.giverById` reads `x.heldBy` instead of `it.giver`): `R5/next-edition.md:27`, `LawsCheck.lean:70` (`E_Permissions2.aPermissionIsEndedByOneOfFour_false`).
2. `E_Permissions.aPermissionIsSeenByTheSameFour` — core wrong, D6 (`Line.rightsSeenBy` giver branch reads `x.heldBy` instead of `it.giver`): `R5/next-edition.md:28`, `LawsCheck.lean:73` (`E_Permissions2.aPermissionIsSeenByTheSameFour_false`).
3. `E_Permissions.whoMaySee` — core wrong, D6 (`maySee` checks `it.holder == .everyone` without `who.isPerson`, letting agents/reactions see `.everyone` gives): `R5/next-edition.md:25`, `LawsCheck.lean:76` (`E_Permissions2.whoMaySee_false`).
4. `F_Identity.theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay` — core wrong, D1 (`Backed` checks `isReaction` before `a.sender.deploy`): `R5/next-edition.md:40`, `LawsCheck.lean:85` (`F_Identity.theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay_false`). Independently proved in `CoreBugs.lean` (`Bug3_DeployReaction.theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay_false`, `[propext]`, using 1 person + stored reaction).
5. `J.aRaisedCeilingChangesNoVerdictUnderTheOld` — core wrong, Law 49 (core has no release history / `Stamp.edition` unread, so fold re-judges kept acts under the new ceiling): `R5/next-edition.md:31,37`, `LawsCheck.lean:88` (`J_Limits.aRaisedCeilingChangesNoVerdictUnderTheOld_false`).

Also settled (and not counted): D6 `rightsSeenBy` on `U_NonInterference.nonInterference` and `U_NonInterference.nonInterferenceForNamesNotHidden` (`R5/next-edition.md:33`, `LawsCheck.lean:91,94` — distinct from our two new unsettled verdict bugs `Bug1_LiveRows` and `Bug2_ActRootHijack`); the two section-L/map notes on `H_Reactions.oneCountAppliesToEveryParty` (replacing write at limit; unkept agent's count, `cause-map.md` §6); and the two settled notes on `I_Beside` (unkept agent's writer root, `cause-map.md` §6 line 3; salted digest C21/K271, `next-edition.md:8`).

---

## What I Did Not Get To

- **Unchanged statements outside `R5/neon-4-list.md`:** Per the brief, I read only the 59 names on `R5/neon-4-list.md` (reading the rest of each section file only as context), and did not audit unchanged statements in `Machine/Laws/*.lean`, `C_StoredCode.lean`, `S_DualSilence.lean`, or `Machine/Statements.lean`.
- **Machine-checked proofs of the 25 "holds" verdicts:** The 25 statements marked `holds` were audited by hand against `LAWS.md`, `Core.lean`, `LawsDefs.lean`, and `R5/sections/*-break.md`, not machine-checked as tight (so none is marked certain).
- **Mutants of the 5 helper definitions alone:** Helpers (`heldCount`, `stillCounted`, `keptFor`, `withCeiling`, `votedAsSaid`) were audited through the statements that call them (`votedAsSaid` checked in Lean via `W17`, `heldCount`/`stillCounted` audited alongside `CoreBugs.lean` Bug 1 and `W20`).

---

## Lean Runs and Exact Outputs

Command run from `/mnt/data/projects/Softland`:
```bash
cd proofs && for f in CoreBugs.lean WeakABEFG.lean WeakTD.lean WeakExtra.lean; do echo "=== $f ==="; lake env lean .lake/scratch/neon-4/$f; echo "EXIT=$?"; done
```

Exact output (all four files exit `0`; zero `sorry`; standard axioms `propext`, `Classical.choice`, `Quot.sound` only; harmless `unusedSimpArgs` warnings omitted from summary below):
```text
=== CoreBugs.lean ===
'Neon4CoreBugs.Bug1_LiveRows.nonInterference_false_by_liveRows' depends on axioms: [propext]
'Neon4CoreBugs.Bug1_LiveRows.nonInterferenceForNamesNotHidden_false_by_liveRows' depends on axioms: [propext]
'Neon4CoreBugs.Bug2_ActRootHijack.nonInterference_false_by_actRoot' depends on axioms: [propext]
'Neon4CoreBugs.Bug2_ActRootHijack.nonInterferenceForNamesNotHidden_false_by_actRoot' depends on axioms: [propext]
'Neon4CoreBugs.Bug3_DeployReaction.theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay_false' depends on axioms: [propext]
EXIT=0
=== WeakABEFG.lean ===
'Neon4WeakABEFG.W1_A_EveryJudged.mutant_passes' depends on axioms: [propext, Quot.sound]
'Neon4WeakABEFG.W2_A_Law3Makers.mutant_passes' depends on axioms: [propext, Quot.sound]
'Neon4WeakABEFG.W3_B_SignInDeployReaction.mutant_passes' depends on axioms: [propext]
'Neon4WeakABEFG.W4_B_GlobalRuleNonRow.mutant_passes' depends on axioms: [propext]
'Neon4WeakABEFG.W5_B_UnnamedEveryone.mutant_passes' depends on axioms: [propext, Quot.sound]
'Neon4WeakABEFG.W6_E_BorrowToGive.mutant_passes' depends on axioms: [propext, Quot.sound]
'Neon4WeakABEFG.W7_E_EndRelease.mutant_passes' depends on axioms: [propext]
'Neon4WeakABEFG.W8_F_FirstKeyUnsigned.mutant_passes' depends on axioms: [propext, Classical.choice, Quot.sound]
'Neon4WeakABEFG.W9_G_EndedSeeReplaces.mutant_passes' depends on axioms: [propext, Classical.choice, Quot.sound]
'Neon4WeakABEFG.W10_G_OnePlace.mutant_passes' depends on axioms: [propext]
EXIT=0
=== WeakTD.lean ===
'Neon4WeakTD.W11_T_NonEscalation.mutant1_passes' depends on axioms: [propext, Classical.choice, Quot.sound]
'Neon4WeakTD.W11_T_NonEscalation.mutant2_passes' depends on axioms: [propext, Quot.sound]
'Neon4WeakTD.W12_D_VoiceBaseVacuous.base_policy_step_vacuous' depends on axioms: [propext, Classical.choice, Quot.sound]
'Neon4WeakTD.W12_D_VoiceBaseVacuous.mutant_passes' depends on axioms: [propext, Classical.choice, Quot.sound]
'Neon4WeakTD.W13_D_PolicyFixed.mutant_passes' depends on axioms: [propext]
'Neon4WeakTD.W14_D_LevelZeroNoJudge.mutant_passes' depends on axioms: [propext]
'Neon4WeakTD.W15_D_ClosedEndsRow.mutant_passes' depends on axioms: [propext, Quot.sound]
'Neon4WeakTD.W17_D_DeployLockWindow.herVoiceIsTakenBack_mutant' depends on axioms: [propext]
'Neon4WeakTD.W17_D_DeployLockWindow.anIAmHere_mutant' depends on axioms: [propext]
'Neon4WeakTD.W17_D_DeployLockWindow.anOwnerAct_mutant' depends on axioms: [propext]
'Neon4WeakTD.W18_D_ClosedAgentRead.mutant_passes' depends on axioms: [propext]
EXIT=0
=== WeakExtra.lean ===
'Neon4WeakExtra.W19_F_RevokedKeyOnKeys.mutant_passes' depends on axioms: [propext]
'Neon4WeakExtra.W20_H_OneCountCrossPartDrain.mutant_passes' depends on axioms: [propext, Quot.sound]
'Neon4WeakExtra.W21_B_LimitCrossPartDrain.mutant_passes' depends on axioms: [propext]
EXIT=0
```

---

## Appendix: Verbatim Scratch Files (`proofs/.lake/scratch/neon-4/`)

### `proofs/.lake/scratch/neon-4/CoreBugs.lean`

```lean
import Machine.Laws.U_NonInterference
import Machine.Laws.F_Identity
import Machine.Laws.E_Permissions
import Machine.Laws.J_Limits
import Machine.Reached

/-!
# Run 5, stage 4 (neon-4): Core bugs checked in Lean on frozen edition 4 (`28c5f962`)

1. NEW core bug #1 (`countFor` `liveRows` + hidden `:replaces` write):
   Proves `¬ nonInterference` and `¬ nonInterferenceForNamesNotHidden`,
   with `seenBy`, `rightsSeenBy` and `hersToLearn` ALL EQUAL between `l₁` and `l₂`
   (completely independent of the settled D6 `rightsSeenBy` bug!).
2. NEW core bug #2 (`actRoot` taking `(stood a started).head?` across parts/lends):
   Proves `¬ nonInterference` and `¬ nonInterferenceForNamesNotHidden` via a stored
   reaction lending from owner 1's lend while listing person 4's lend first in `standsOn`,
   again with `seenBy`, `rightsSeenBy`, `hersToLearn` ALL EQUAL!
3. UNSETTLED core bug #3 (`Backed` checking `isReaction` before `a.sender.deploy`):
   Proves `¬ theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay`.
4. Verification guards for settled core bugs (E5 / D6 and J4 / law 49).
-/

namespace Neon4CoreBugs

open Machine Machine.Laws Machine.ReachedExamples

/-! ## Shared reached setup from `Whole.empty` + `firstActs` -/

def S5 : Id := ⟨.picked (.person 1) 5 10, 1⟩
def mkLane5 : Act := mk5 (pers 1) 10 1 4

/-! ## Core Bug 1: `countFor` (`liveRows`) leaks hidden `:replaces` write to blind writer -/

namespace Bug1_LiveRows

def lid (p v : Nat) : ActId := .picked (.person p) 5 v
def mid (p v : Nat) (k : Nat := 0) : Id := ⟨lid p v, k⟩

/-- Owner 1 gives person 4 write-only (no see!) on part 5. -/
def giveW4 : Act :=
  { id := lid 1 20, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := mid 1 20, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some S5 }],
    standsOn := [S5] }

/-- Owner 1 sets limit = 2 on part 5 (owner 1 holds 1 counted item `giveW4`, so owner 1 can still write 1 row). -/
def lim2 : Act :=
  { id := lid 1 21, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := mid 1 21, kind := .limit, holder := .person 1,
                 payload := .body (.num 2), slot := some (0, 0) }],
    standsOn := [S5] }

/-- Person 4 (blind writer!) writes two rows R1a (cell (1,1)) and R1b (cell (1,2)) into part 5, reaching limit 2. -/
def p4Rows1 : Act :=
  { id := lid 4 30, sender := pers 4, place := .part 5, stamp := { base := 4 },
    starts := [{ id := mid 4 30 0, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 10)), slot := some (1, 1),
                 src := some (mid 1 20) },
               { id := mid 4 30 1, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 11)), slot := some (1, 2),
                 src := some (mid 1 20) }],
    standsOn := [mid 1 20] }

/-- Owner 1 (who sees part 5) replaces R1a in cell (1, 1) of part 5 with R2. -/
def p1Rep : Act :=
  { id := lid 1 31, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := mid 1 31, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 20)), slot := some (1, 1),
                 src := some S5, replaces := some (mid 4 30 0) }],
    standsOn := [S5] }

/-- Person 4 tries to write another row R3 into cell (2, 2) of part 5 (names nothing hidden!). -/
def p4Row2 : Act :=
  { id := lid 4 40, sender := pers 4, place := .part 5, stamp := { base := 4 },
    starts := [{ id := mid 4 40, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 30)), slot := some (2, 2),
                 src := some (mid 1 20) }],
    standsOn := [mid 1 20] }

def h1 : List Arrival := firstActs ++ [.lane 5 mkLane5, .lane 5 giveW4, .lane 5 lim2, .lane 5 p4Rows1]
def h2 : List Arrival := h1 ++ [.lane 5 p1Rep]

def w1 : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) h1
def w2 : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) h2
def b : BaseRecord := w1.base.2
def l1 : Line := (w1.lanes.line 5).getD ⟨{}, []⟩
def l2 : Line := (w2.lanes.line 5).getD ⟨{}, []⟩

-- Verify every step is taken, reads are IDENTICAL (independent of D6 rightsSeenBy!),
-- and ONLY the verdict differs: refused .limit in l1 vs taken in l2!
#guard l1.verdicts == [.taken, .taken, .taken, .taken]
#guard l2.verdicts == [.taken, .taken, .taken, .taken, .taken]
#guard w1.base.2 == w2.base.2
#guard l1.seenBy 4 == l2.seenBy 4
#guard l1.rightsSeenBy (.person 4) == l2.rightsSeenBy (.person 4)
#guard l1.hersToLearn Table.v5 (.part 5) == l2.hersToLearn Table.v5 (.part 5)
#guard l1.answer Table.v5 b p4Row2 == .judged (.refused .limit)
#guard l2.answer Table.v5 b p4Row2 == .judged .taken

theorem reached1 : ReachedWhole Table.v5 w1 :=
  ⟨[5], h1, by decide +kernel, rfl⟩

theorem reached2 : ReachedWhole Table.v5 w2 :=
  ⟨[5], h2, by decide +kernel, rfl⟩

theorem twoReached : twoReachedLinesOfOnePlace Table.v5 b l1 l2 :=
  Or.inr ⟨w1, w2, 5, reached1, reached2, rfl, by decide +kernel,
    by decide +kernel, by decide +kernel⟩

theorem next1 : nextActAt Table.v5 b l1 p4Row2 :=
  Or.inr ⟨⟨w1, 5, reached1, rfl, by decide +kernel⟩, by decide +kernel⟩

theorem next2 : nextActAt Table.v5 b l2 p4Row2 :=
  Or.inr ⟨⟨w2, 5, reached2, by decide +kernel, by decide +kernel⟩, by decide +kernel⟩

theorem nonInterference_false_by_liveRows : ¬ Machine.Laws.nonInterference := by
  intro H
  have hAns := (H b l1 l2 4 twoReached (by decide +kernel) (by decide +kernel)).2.2.2
    p4Row2 rfl next1 next2 (by decide +kernel)
  revert hAns
  decide +kernel

theorem nonInterferenceForNamesNotHidden_false_by_liveRows :
    ¬ Machine.Laws.nonInterferenceForNamesNotHidden := by
  intro H
  have hAns := (H b l1 l2 4 twoReached (by decide +kernel) (by decide +kernel)).2.2.2
    p4Row2 rfl next1 next2 (by decide +kernel) (by decide +kernel) (by decide +kernel)
  revert hAns
  decide +kernel

end Bug1_LiveRows

#print axioms Bug1_LiveRows.nonInterference_false_by_liveRows
#print axioms Bug1_LiveRows.nonInterferenceForNamesNotHidden_false_by_liveRows

/-! ## Core Bug 2: `actRoot` head-of-`standsOn` lets a stored reaction hide a counted lend from person 4 -/

namespace Bug2_ActRootHijack

def lid (p v : Nat) : ActId := .picked (.person p) 5 v
def mid (p v : Nat) (k : Nat := 0) : Id := ⟨lid p v, k⟩

/-- Owner 1 gives person 4 write-only on part 5, and write+give on part 6. -/
def giveW4_p5 : Act :=
  { id := lid 1 20, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := mid 1 20, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some S5 }],
    standsOn := [S5] }

def giveWG4_p6 : Act :=
  { id := lid 1 21, sender := pers 1, place := .part 6, stamp := { base := 4 },
    starts := [{ id := mid 1 21, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨6, false, true, true⟩), src := some S5 }],
    standsOn := [S5] }

/-- Person 4 lends part 6 to reaction 3. -/
def lendP4ToRx : Act :=
  { id := lid 4 22, sender := pers 4, place := .part 6, stamp := { base := 4 },
    starts := [{ id := mid 4 22, kind := .lent, holder := .reaction 3,
                 payload := .body (.right ⟨6, false, true, false⟩), src := some (mid 1 21),
                 hangs := true }],
    standsOn := [mid 1 21] }

/-- Owner 1 lends part 5 (with give) to reaction 3, sets limit = 1 on part 5, writes trigger row on part 5. -/
def lendP1ToRx : Act :=
  { id := lid 1 23, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := mid 1 23, kind := .lent, holder := .reaction 3,
                 payload := .body (.right ⟨5, false, true, true⟩), src := some S5,
                 hangs := true }],
    standsOn := [S5] }

def lim1_p5 : Act :=
  { id := lid 1 24, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := mid 1 24, kind := .limit, holder := .person 1,
                 payload := .body (.num 1), slot := some (0, 0) }],
    standsOn := [S5] }

def trigRow : Act :=
  { id := lid 1 25, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := mid 1 25, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1)), slot := some (9, 9), src := some S5 }],
    standsOn := [S5] }

/-- Reaction 3 stands on `[lendP4ToRx, lendP1ToRx]` (person 4's part-6 lend FIRST!)
    and lends part 5 to person 9 from `lendP1ToRx`.
    The new lend hangs on `lendP1ToRx` (so person 4 is NOT a lender above it -> hidden!),
    yet `actRoot` takes `head?` = `lendP4ToRx` -> `root = .person 4`! -/
def rxHijackLend : Act :=
  let i : ActId := .caused (.reaction 3) (lid 1 25)
  { id := i, sender := { who := .reaction 3 }, place := .part 5, stamp := { base := 4 },
    cause := some ⟨lid 1 25, some (.part 5), 1⟩,
    starts := [{ id := ⟨i, 0⟩, kind := .lent, holder := .person 9,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some (mid 1 23),
                 hangs := true }],
    standsOn := [mid 4 22, mid 1 23] }

/-- Person 4 writes her VERY FIRST row into part 5 (limit = 1). -/
def p4FirstRow : Act :=
  { id := lid 4 40, sender := pers 4, place := .part 5, stamp := { base := 4 },
    starts := [{ id := mid 4 40, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 7)), slot := some (1, 1),
                 src := some (mid 1 20) }],
    standsOn := [mid 1 20] }

def h1 : List Arrival :=
  firstActs ++ [.lane 5 mkLane5, .lane 5 giveW4_p5, .lane 5 giveWG4_p6,
                .lane 5 lendP4ToRx, .lane 5 lendP1ToRx, .lane 5 trigRow, .lane 5 lim1_p5]
def h2 : List Arrival := h1 ++ [.lane 5 rxHijackLend]

def w1 : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) h1
def w2 : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) h2
def b : BaseRecord := w1.base.2
def l1 : Line := (w1.lanes.line 5).getD ⟨{}, []⟩
def l2 : Line := (w2.lanes.line 5).getD ⟨{}, []⟩

#guard l1.verdicts == List.replicate 7 .taken
#guard l2.verdicts == List.replicate 8 .taken
#guard l1.seenBy 4 == l2.seenBy 4
#guard l1.rightsSeenBy (.person 4) == l2.rightsSeenBy (.person 4)
#guard l1.hersToLearn Table.v5 (.part 5) == l2.hersToLearn Table.v5 (.part 5)
#guard l1.answer Table.v5 b p4FirstRow == .judged .taken
#guard l2.answer Table.v5 b p4FirstRow == .judged (.refused .limit)

theorem reached1 : ReachedWhole Table.v5 w1 :=
  ⟨[5], h1, by decide +kernel, rfl⟩

theorem reached2 : ReachedWhole Table.v5 w2 :=
  ⟨[5], h2, by decide +kernel, rfl⟩

theorem twoReached : twoReachedLinesOfOnePlace Table.v5 b l1 l2 :=
  Or.inr ⟨w1, w2, 5, reached1, reached2, rfl, by decide +kernel,
    by decide +kernel, by decide +kernel⟩

theorem next1 : nextActAt Table.v5 b l1 p4FirstRow :=
  Or.inr ⟨⟨w1, 5, reached1, rfl, by decide +kernel⟩, by decide +kernel⟩

theorem next2 : nextActAt Table.v5 b l2 p4FirstRow :=
  Or.inr ⟨⟨w2, 5, reached2, by decide +kernel, by decide +kernel⟩, by decide +kernel⟩

theorem nonInterference_false_by_actRoot : ¬ Machine.Laws.nonInterference := by
  intro H
  have hAns := (H b l1 l2 4 twoReached (by decide +kernel) (by decide +kernel)).2.2.2
    p4FirstRow rfl next1 next2 (by decide +kernel)
  revert hAns
  decide +kernel

theorem nonInterferenceForNamesNotHidden_false_by_actRoot :
    ¬ Machine.Laws.nonInterferenceForNamesNotHidden := by
  intro H
  have hAns := (H b l1 l2 4 twoReached (by decide +kernel) (by decide +kernel)).2.2.2
    p4FirstRow rfl next1 next2 (by decide +kernel) (by decide +kernel) (by decide +kernel)
  revert hAns
  decide +kernel

end Bug2_ActRootHijack

#print axioms Bug2_ActRootHijack.nonInterference_false_by_actRoot
#print axioms Bug2_ActRootHijack.nonInterferenceForNamesNotHidden_false_by_actRoot

/-! ## Core Bug 3 (UNSETTLED): `Backed` lets a stored reaction carry `deploy := true` at lane 5 -/

namespace Bug3_DeployReaction

def wr : Act := { wr5 (pers 1) 20 S5 with stamp := { base := 4 } }
def c20 : ActId := .picked (.person 1) 5 20
def lendId : Id := ⟨.picked (.person 1) 5 21, 0⟩

def lendRx : Act :=
  { id := .picked (.person 1) 5 21, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := lendId, kind := .lent, holder := .reaction 3,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some S5,
                 hangs := true }],
    standsOn := [S5] }

def rxRowDeploy : Act :=
  let i : ActId := .caused (.reaction 3) c20
  { id := i, sender := { who := .reaction 3, deploy := true }, place := .part 5,
    stamp := { base := 4 }, cause := some ⟨c20, some (.part 5), 1⟩,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .reaction 3,
                 payload := .body (.row (.value 2)), slot := some (1, 2), src := some lendId }],
    standsOn := [lendId] }

/-- One person alone (`firstActs` without `door 4 6`!) + her stored reaction reaches it! -/
def firstActsP1Only : List Arrival :=
  [.base firstKey1, .base seated1, .base voiceFor7, .base (way7 [⟨p1 3, 0⟩]), .base (door 1 5)]

def hBefore : List Arrival :=
  firstActsP1Only ++ [.lane 5 { mk5 (pers 1) 10 1 3 with stamp := { base := 3 } },
                      .lane 5 { wr with stamp := { base := 3 } },
                      .lane 5 { lendRx with stamp := { base := 3 } }]

def rxRow3 : Act := { rxRowDeploy with stamp := { base := 3 } }
def W : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) hBefore
def L : Line := (W.lanes.line 5).getD ⟨{}, []⟩

#guard L.verdicts == [.taken, .taken, .taken]
#guard judge Table.v5 W.base.2 L.state rxRow3 == .taken
#guard L.answer Table.v5 W.base.2 rxRow3 == .judged .taken

theorem reachedL : ReachedLane Table.v5 W.base.2 L :=
  ⟨W, 5, ⟨[5], hBefore, by decide +kernel, rfl⟩, rfl, by decide +kernel⟩

theorem theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay_false :
    ¬ Machine.Laws.theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay := by
  intro H
  have h1 := (H W.base.2 L rxRow3
    (Or.inr ⟨reachedL, by decide +kernel⟩) (by decide +kernel) rfl).1
  exact absurd h1 (by decide +kernel)

end Bug3_DeployReaction

#print axioms Bug3_DeployReaction.theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay_false

end Neon4CoreBugs
```

### `proofs/.lake/scratch/neon-4/WeakABEFG.lean`

```lean
import Machine.Laws.A_Record
import Machine.Laws.B_Judging
import Machine.Laws.E_Permissions
import Machine.Laws.F_Identity
import Machine.Laws.G_PartsReading
import Machine.Reached

/-!
# Run 5, stage 4 (neon-4): Weak-statement breaks in A, B, E, F, G — all checked in Lean

Every break builds a concrete mutant violating its law and proves (zero `sorry`,
standard axioms only) that the statement as written still holds of the mutant,
together with `#guard`s on reached histories showing the mutant's law violation.
-/

namespace Neon4WeakABEFG

open Machine Machine.Laws Machine.ReachedExamples

def S5 : Id := ⟨.picked (.person 1) 5 10, 1⟩
def mkLane5 : Act := mk5 (pers 1) 10 1 4
def wL5 : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) (firstActs ++ [.lane 5 mkLane5])
def bL5 : BaseRecord := wL5.base.2
def lL5 : Line := (wL5.lanes.line 5).getD ⟨{}, []⟩

#guard Whole.pointsExist Table.v5 (Whole.empty Table.v5 [5]) (firstActs ++ [.lane 5 mkLane5])
#guard lL5.verdicts == [.taken]

/-! ## 1. `A_Record.everyJudgedActIsKept` — dead zone skips `judge` and takes stranger's act -/

namespace W1_A_EveryJudged

def deadZone (t : Table) (l : Line) (a : Act) : Bool :=
  t.idsOnce && a.idOk && (l.held a.id).isNone && !a.sender.who.isReaction && !l.causeOk a

def answerM (t : Table) (base : BaseRecord) (l : Line) (a : Act) : Answer :=
  if deadZone t l a then .judged .taken else l.answer t base a

def stepM (t : Table) (base : BaseRecord) (l : Line) (a : Act) : Line :=
  match answerM t base l a with
  | .judged v =>
    let now := judgingPoint t l.state a
    let root := actRoot a l.state.started (base.at now.base).agents
    { state := if v == .taken then l.state.take (t.idsOf a) now root else l.state,
      record := l.record ++ [⟨t.idsOf a, v, now, root⟩] }
  | _ => l

/-- The statement `everyJudgedActIsKept` parameterized over `(ans, stp)`. -/
def stmtWith (ans : Table → BaseRecord → Line → Act → Answer)
    (stp : Table → BaseRecord → Line → Act → Line) : Prop :=
  ∀ (t : Table) (base : BaseRecord) (l : Line) (a : Act),
    (∀ v : Verdict, ans t base l a = .judged v →
      (stp t base l a).record =
        l.record ++ [⟨t.idsOf a, v, judgingPoint t l.state a,
          actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents⟩]) ∧
    ((t.idsOnce = false ∨ (a.idOk = true ∧ l.held a.id = none ∧
        (∀ x, a.id.lane? = some x → ∀ y, ownLaneOf t l = some y → x = y) ∧
        l.causeOk a = true)) →
      ans t base l a = .judged (judge t base l.state a)) ∧
    (t.idsOnce = true → a.idOk = true → l.held a.id ≠ none → stp t base l a = l) ∧
    ((t.idsOnce = false ∨ a.idOk = false ∨ l.held a.id = none) →
      ∃ v : Verdict, ans t base l a = .judged v) ∧
    (∀ v : Verdict, ans t base l a = .judged v → v ≠ .taken →
      (stp t base l a).state = l.state) ∧
    (t.idsOnce = true →
      (a.idOk = false ∨
        (l.held a.id = none ∧ ∃ x y, a.id.lane? = some x ∧ ownLaneOf t l = some y ∧ x ≠ y) ∨
        (l.held a.id = none ∧ t.causes = true ∧
          a.sender.who.isReaction = true ∧ l.causeOk a = false)) →
      ∃ w, ans t base l a = .judged (.refused w)) ∧
    (∀ b : Act, t.idsOnce = true → b.idOk = false →
      ans t base (stp t base l b) a = ans t base l a)

theorem stmtWith_eq : stmtWith Line.answer Line.step ↔ everyJudgedActIsKept := Iff.rfl

private theorem held_append_bad (l : Line) (j : Judged) (hbad : j.act.idOk = false) (i : ActId) :
    Line.held { l with record := l.record ++ [j] } i = l.held i := by
  simp only [Line.held, List.find?_append]
  cases h : List.find? (fun j => j.act.id == i && j.act.idOk) l.record with
  | some x => simp
  | none => simp [hbad]

private theorem causeOk_append_bad (l : Line) (j : Judged) (hbad : j.act.idOk = false) (a : Act) :
    Line.causeOk { l with record := l.record ++ [j] } a = l.causeOk a := by
  unfold Line.causeOk
  cases a.cause with
  | none => rfl
  | some c => simp [held_append_bad l j hbad]

private theorem idsOf_idOk (t : Table) (b : Act) : (t.idsOf b).idOk = b.idOk := by
  unfold Table.idsOf Act.idOk; split <;> rfl

theorem mutant_passes (H : everyJudgedActIsKept) : stmtWith answerM stepM := by
  intro t base l a
  have h0 := H t base l a
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · -- 1: record appends entry
    intro v hv
    simp only [stepM, hv]
  · -- 2: normal judged equals `judge`
    intro hcond
    have hdz : deadZone t l a = false := by
      rcases hcond with h1 | ⟨_, _, _, h4⟩
      · simp [deadZone, h1]
      · simp [deadZone, h4]
    simp only [answerM, hdz, Bool.false_eq_true, ↓reduceIte]
    exact h0.2.1 hcond
  · -- 3: already held -> unchanged
    intro h1 h2 h3
    have hnone : (l.held a.id).isNone = false := by
      cases hh : l.held a.id with
      | none => exact absurd hh h3
      | some _ => rfl
    have hdz : deadZone t l a = false := by simp [deadZone, hnone]
    have hstep : stepM t base l a = l.step t base a := by
      simp only [stepM, Line.step, answerM, hdz, Bool.false_eq_true, ↓reduceIte]
      rfl
    rw [hstep]
    exact h0.2.2.1 h1 h2 h3
  · -- 4: fresh or bad id is judged
    intro hcond
    by_cases hdz : deadZone t l a = true
    · exact ⟨.taken, by simp [answerM, hdz]⟩
    · simp only [answerM, hdz, ↓reduceIte]
      exact h0.2.2.2.1 hcond
  · -- 5: refused leaves state unchanged
    intro v hv hne
    by_cases hdz : deadZone t l a = true
    · simp only [answerM, hdz, ↓reduceIte, Answer.judged.injEq] at hv
      exact absurd hv.symm hne
    · simp only [stepM, hv, beq_iff_eq, hne, ↓reduceIte]
  · -- 6: bad id / wrong lane / bad reaction cause is refused
    intro h1 hcond
    have hdz : deadZone t l a = false := by
      rcases hcond with hbad | ⟨_, x, y, hx, _, _⟩ | ⟨_, _, hrx, _⟩
      · simp [deadZone, hbad]
      · cases hid : a.id with
        | picked s ln v =>
          cases hc : a.cause with
          | none =>
            have hco : l.causeOk a = true := by simp [Line.causeOk, hc]
            simp [deadZone, hco]
          | some c =>
            have hbad : a.idOk = false := by simp [Act.idOk, hid, hc]
            simp [deadZone, hbad]
        | caused s c =>
          rw [hid] at hx; simp [ActId.lane?] at hx
      · simp [deadZone, hrx]
    simp only [answerM, hdz, Bool.false_eq_true, ↓reduceIte]
    exact h0.2.2.2.2.2.1 h1 hcond
  · -- 7: bad-id act leaves every future answer unchanged
    intro b h1 hbad
    have hdzb : deadZone t l b = false := by simp [deadZone, hbad]
    have hansb : answerM t base l b = l.answer t base b := by simp [answerM, hdzb]
    have hstepb : stepM t base l b = l.step t base b := by
      simp only [stepM, Line.step, hansb]; rfl
    rw [hstepb]
    have hcore := h0.2.2.2.2.2.2 b h1 hbad
    -- show `deadZone t (l.step t base b) a = deadZone t l a`
    have href : ∃ w, l.answer t base b = .judged (.refused w) :=
      (H t base l b).2.2.2.2.2.1 h1 (Or.inl hbad)
    rcases href with ⟨w, hw⟩
    have hlstep : l.step t base b =
        { state := l.state,
          record := l.record ++ [⟨t.idsOf b, .refused w, judgingPoint t l.state b,
            actRoot b l.state.started (base.at (judgingPoint t l.state b).base).agents⟩] } := by
      simp [Line.step, hw]
    have hheld : (l.step t base b).held a.id = l.held a.id := by
      rw [hlstep]
      exact held_append_bad l _ (by simp [idsOf_idOk, hbad]) a.id
    have hcause : (l.step t base b).causeOk a = l.causeOk a := by
      rw [hlstep]
      exact causeOk_append_bad l _ (by simp [idsOf_idOk, hbad]) a
    have hdzEq : deadZone t (l.step t base b) a = deadZone t l a := by
      simp [deadZone, hheld, hcause]
    simp only [answerM, hdzEq, hcore]

/-- Witness: an unsigned stranger (person 9, no sign-in way, no standing) with a fake cause
    is refused by the core and TAKEN by `answerM` at reached lane 5! -/
def strangerFakeCause : Act :=
  let fake : ActId := .picked (.person 9) 5 777
  let i : ActId := .caused (.person 9) fake
  { id := i, sender := { who := .person 9, verifier := 0 }, place := .part 5,
    stamp := { base := 4 }, cause := some ⟨fake, some (.part 5), 1⟩,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .person 9,
                 payload := .body (.row (.value 999)), slot := some (1, 1) }] }

#guard lL5.answer Table.v5 bL5 strangerFakeCause == .judged (.refused .backed)
#guard answerM Table.v5 bL5 lL5 strangerFakeCause == .judged .taken

end W1_A_EveryJudged

#print axioms W1_A_EveryJudged.mutant_passes

/-! ## 2. `A_Record.aVerdictReadsOnlyThePersonsItNames` — `Act.readsItsMakers` too wide on `.fixed` -/

namespace W2_A_Law3Makers

/-- Mutant judge: when an agent sends a `.fixed` act in a lane it did NOT make (non-draft!),
    refuse with `.code` if `pol.makers` has any entry for that agent (violates Law 3!). -/
def judgeM (t : Table) (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  let pol := base.at (judgingPoint t s a).base
  match a.place, a.sender.who with
  | .fixed, .agent n =>
    if (s.started.filter (·.kind == .ownerState)).head?.any (·.holder != .agent n) &&
        !(pol.makers.filter (fun m => m.2.1 == .agent n)).isEmpty then
      .refused .code
    else judge t base s a
  | _, _ => judge t base s a

def stmtWith (J : Table → BaseRecord → State → Act → Verdict) : Prop :=
  ∀ (b₀ base base' : BaseRecord) (l : Line) (a : Act),
    ReachedLane Table.v5 b₀ l →
    Policy.sameByLaw3 l.state a (policyFor base l.state a) (policyFor base' l.state a) →
    J Table.v5 base l.state a = J Table.v5 base' l.state a

theorem stmtWith_eq : stmtWith judge ↔ aVerdictReadsOnlyThePersonsItNames := Iff.rfl

theorem mutant_passes (H : aVerdictReadsOnlyThePersonsItNames) : stmtWith judgeM := by
  intro b₀ base base' l a hrl hsame
  have hcore := H b₀ base base' l a hrl hsame
  have hjp : judgingPoint Table.v5 l.state a = judgingPoint Table.v3 l.state a := rfl
  unfold judgeM
  rw [hjp]
  cases hp : a.place with
  | fixed =>
    cases hw : a.sender.who with
    | agent n =>
      have hrm : Act.readsItsMakers l.state a = true := by simp [Act.readsItsMakers, hp, Place.isPart]
      have hmakers := hsame.2.2.2.2.2.2.2 hrm
      rw [hw] at hmakers
      change (if ((l.state.started.filter (·.kind == .ownerState)).head?.any (·.holder != .agent n) &&
          !((policyFor base l.state a).makers.filter (fun m => m.2.1 == .agent n)).isEmpty) = true
          then .refused .code else judge Table.v5 base l.state a) =
        (if ((l.state.started.filter (·.kind == .ownerState)).head?.any (·.holder != .agent n) &&
          !((policyFor base' l.state a).makers.filter (fun m => m.2.1 == .agent n)).isEmpty) = true
          then .refused .code else judge Table.v5 base' l.state a)
      rw [hmakers, hcore]
    | _ => exact hcore
  | _ => exact hcore

/-- Witness: at reached lane 5 (made by person 1, NOT a draft!), agent `⟨4, 9⟩` sends an act on `.fixed`.
    Two bases differing ONLY in `makers` for `⟨4, 9⟩` get different verdicts under `judgeM`! -/
def agFixedAct : Act :=
  { id := .picked (.agent ⟨4, 9⟩) 5 88, sender := ag9, place := .fixed, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.agent ⟨4, 9⟩) 5 88, 0⟩, kind := .here,
                 holder := .agent ⟨4, 9⟩, payload := .body .none }] }

def bWithMaker : BaseRecord :=
  bL5.map (fun p => { p with makers := (⟨.picked (.person 4) 0 99, 0⟩, .agent ⟨4, 9⟩, 4) :: p.makers })

#guard judge Table.v5 bL5 lL5.state agFixedAct == .refused .backed
#guard judge Table.v5 bWithMaker lL5.state agFixedAct == .refused .backed
#guard judgeM Table.v5 bL5 lL5.state agFixedAct == .refused .backed
#guard judgeM Table.v5 bWithMaker lL5.state agFixedAct == .refused .code

end W2_A_Law3Makers

#print axioms W2_A_Law3Makers.mutant_passes

/-! ## 3. `B_Judging.anActComesThroughALiveSignInWay` — permits reaction with `deploy := true` (Law 23) -/

namespace W3_B_SignInDeployReaction

/-- Mutant judge: takes ANY stored reaction act carrying `deploy := true` (even with no standing!),
    violating Law 23 ("takes that outcome only in the base, only from the base's first owner..."). -/
def judgeM (t : Table) (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  if a.sender.who.isReaction && a.sender.deploy then .taken else judge t base s a

def stmtWith (J : Table → BaseRecord → State → Act → Verdict) : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    J Table.v5 b l.state a = .taken →
    (a.sender.who.isReaction = true ∨
      (a.sender.deploy = false ∧ a.sender.verifier ∈ (policyFor b l.state a).ways) ∨
      (a.sender.deploy = true ∧ l.state.line = .base ∧
        (∀ it ∈ l.state.started, it.kind ≠ .signInWay) ∧
        (l.state.firstOwner = some a.sender.who ∨
          (l.state.started = [] ∧ a.starts.length = 1 ∧
            ∀ st ∈ a.starts, st.kind = .key ∧ st.holder = a.sender.who)))) ∧
    (a.sender.who = .system → (∀ st ∈ a.starts, st.kind = .vault) ∧ a.ends = [])

theorem stmtWith_eq : stmtWith judge ↔ anActComesThroughALiveSignInWay := Iff.rfl

theorem mutant_passes (H : anActComesThroughALiveSignInWay) : stmtWith judgeM := by
  intro b l a hnext htak
  unfold judgeM at htak
  by_cases h : (a.sender.who.isReaction && a.sender.deploy) = true
  · simp only [Bool.and_eq_true] at h
    refine ⟨Or.inl h.1, fun hsys => ?_⟩
    rw [hsys] at h; cases h.1
  · simp only [h, ↓reduceIte] at htak
    exact H b l a hnext htak

def rogueRxDeploy : Act :=
  { id := .picked (.reaction 3) 5 99, sender := { who := .reaction 3, deploy := true },
    place := .part 5, stamp := { base := 4 }, starts := [] }

#guard judge Table.v5 bL5 lL5.state rogueRxDeploy == .refused .backed
#guard judgeM Table.v5 bL5 lL5.state rogueRxDeploy == .taken

end W3_B_SignInDeployReaction

#print axioms W3_B_SignInDeployReaction.mutant_passes

/-! ## 4. `B_Judging.aGlobalRuleLooksOnlyAtTheAct` — only checks `.refused .rule` tag (Law 9) -/

namespace W4_B_GlobalRuleNonRow

/-- Mutant judge: refuses a `.given` act with `.refused .code` whenever `pol.globalRules` is nonempty
    (so global rules judge permissions, violating Law 9: "A global rule judges rows only")! -/
def judgeM (t : Table) (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  let pol := base.at (judgingPoint t s a).base
  if a.starts.any (·.kind == .given) && !pol.globalRules.isEmpty then .refused .code
  else judge t base s a

def stmtWith (J : Table → BaseRecord → State → Act → Verdict) : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    (J Table.v5 b l.state a = .taken →
      ∀ st ∈ a.starts, st.kind = .globalRule →
        l.state.line = .base ∧ a.place = .policy ∧
          ∃ r, st.payload = .body (.rule r) ∧ r.actOnly = true) ∧
    (J Table.v5 b l.state a = .refused .rule → ∃ st ∈ a.starts, st.kind = .row)

theorem stmtWith_eq : stmtWith judge ↔ aGlobalRuleLooksOnlyAtTheAct := Iff.rfl

theorem mutant_passes (H : aGlobalRuleLooksOnlyAtTheAct) : stmtWith judgeM := by
  intro b l a hnext
  have h0 := H b l a hnext
  unfold judgeM
  by_cases hg : (a.starts.any (·.kind == .given) && !(b.at (judgingPoint Table.v5 l.state a).base).globalRules.isEmpty) = true
  · simp only [hg, ↓reduceIte]
    exact ⟨(fun h => by cases h), (fun h => by cases h)⟩
  · simp only [hg]
    exact h0

def giveP4 : Act :=
  { id := .picked (.person 1) 5 20, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 20, 0⟩, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some S5 }],
    standsOn := [S5] }

def bWithGlobal : BaseRecord := bL5.map (fun p => { p with globalRules := [.valueAtMost 10] })

#guard judge Table.v5 bWithGlobal lL5.state giveP4 == .taken
#guard judgeM Table.v5 bL5 lL5.state giveP4 == .taken
#guard judgeM Table.v5 bWithGlobal lL5.state giveP4 == .refused .code

end W4_B_GlobalRuleNonRow

#print axioms W4_B_GlobalRuleNonRow.mutant_passes

/-! ## 5. `B_Judging.aVerdictReadsHerStandingOnlyFromTheIdsItNames` — misses `.everyone` gives (Law 59, D6) -/

namespace W5_B_UnnamedEveryone

/-- Mutant judge: lets a person write a row into part `n` with `standsOn = []`
    whenever `s.started` holds an unnamed `.given` to `.everyone` with write on part `n`
    (blatantly violates Law 59: "reads her standing from those ids and nowhere else")! -/
def judgeM (t : Table) (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  if a.sender.who.isPerson && a.standsOn.isEmpty &&
      (match a.place with
       | .part n =>
         s.started.any (fun it =>
           it.kind == .given && it.holder == .everyone && stands s.started s.ended it.id &&
             (rightNow s.started it (.part n)).any (·.write))
       | _ => false) then
    .taken
  else judge t base s a

def stmtWith (J : Table → BaseRecord → State → Act → Verdict) : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (it : Item), nextActAt Table.v5 b l a →
    it.holder = a.sender.who →
    (it.kind = .ownership ∨ it.kind = .given ∨ it.kind = .lent ∨ it.kind = .release ∨
      it.kind = .hand) →
    (Table.v5.entry it.kind).sits.admits it.place = true →
    (it.kind = .ownership → ∀ st ∈ a.starts, st.kind ≠ .ownerState) →
    (it.hangs = true → ∃ x ∈ l.state.started, it.src = some x.id) →
    it.id ∉ l.state.started.map (·.id) → it.id ∉ l.state.ended → it.id ∉ a.named →
    it.id.act ≠ a.id →
    (∀ x ∈ l.state.started, x.src ≠ some it.id) →
    it.root ≠ actRoot a l.state.started (policyFor b l.state a).agents →
    J Table.v5 b { l.state with started := l.state.started ++ [it] } a =
      J Table.v5 b l.state a

theorem stmtWith_eq : stmtWith judge ↔ aVerdictReadsHerStandingOnlyFromTheIdsItNames := Iff.rfl

-- Simple mutant: uses `it.holder == .everyone` with `rightOn` for any person with `standsOn = []`!
def judgeM_simple (t : Table) (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  if a.sender.who.isPerson && a.standsOn.isEmpty &&
      (match a.place with
       | .part n =>
         s.started.any (fun it =>
           it.kind == .given && it.holder == .everyone && !s.ended.contains it.id &&
             (rightOn it (.part n)).any (·.write))
       | _ => false) then
    .taken
  else judge t base s a

theorem mutant_passes (H : aVerdictReadsHerStandingOnlyFromTheIdsItNames) :
    stmtWith judgeM_simple := by
  intro b l a it hnext hhold hkind hsits hown hhangs hfresh hend hnamed hact hnoSrc hroot
  have hcore := H b l a it hnext hhold hkind hsits hown hhangs hfresh hend hnamed hact hnoSrc hroot
  unfold judgeM_simple
  by_cases hpers : a.sender.who.isPerson = true
  · have hneEv : (it.holder == .everyone) = false := by
      rw [hhold]; cases hw : a.sender.who with
      | person _ => rfl
      | _ => rw [hw] at hpers; cases hpers
    cases hp : a.place with
    | part n =>
      simp [hpers, hneEv, List.any_append, hcore]
    | _ => simp [hpers, hcore]
  · simp [hpers, hcore]

def giveEvW : Act :=
  { id := .picked (.person 1) 5 25, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 25, 0⟩, kind := .given, holder := .everyone,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some S5 }],
    standsOn := [S5] }

def lEv : Line := lL5.step Table.v5 bL5 giveEvW
def p4BlindNoStand : Act :=
  { id := .picked (.person 4) 5 26, sender := pers 4, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 4) 5 26, 0⟩, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 7)), slot := some (1, 1) }],
    standsOn := [] }

#guard lEv.verdicts == [.taken, .taken]
#guard judge Table.v5 bL5 lEv.state p4BlindNoStand == .refused .backed
#guard judgeM_simple Table.v5 bL5 lEv.state p4BlindNoStand == .taken

end W5_B_UnnamedEveryone

#print axioms W5_B_UnnamedEveryone.mutant_passes

/-! ## 6. `E_Permissions.agentsRunsAndReactionsOnlyBorrow` — borrower escalates lend to `.given` (Law 25) -/

namespace W6_E_BorrowToGive

/-- Mutant judge: lets a borrower (including an agent!) start a `.given` right to a person
    from a `.lent` right (violating Law 25: "What a borrower passes on is lent from her borrow")! -/
def isBorrowGiveToPerson (a : Act) : Bool :=
  !a.starts.isEmpty && a.starts.all (fun st => st.kind == .given && st.holder.isPerson)

def judgeM (t : Table) (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  if isBorrowGiveToPerson a then .taken else judge t base s a

def stmtWith (J : Table → BaseRecord → State → Act → Verdict) : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    J Table.v5 b l.state a = .taken →
    ∀ st ∈ a.starts,
      (st.kind = .given → st.holder.isPerson = true ∨ st.holder = .everyone) ∧
      ((st.kind = .ownership ∨ st.kind = .hand ∨ st.kind = .maker) →
        st.holder.isPerson = true) ∧
      ((st.kind = .lent ∨ st.kind = .release) → st.hangs = true ∧ st.src.isSome = true)

theorem stmtWith_eq : stmtWith judge ↔ agentsRunsAndReactionsOnlyBorrow := Iff.rfl

theorem mutant_passes (H : agentsRunsAndReactionsOnlyBorrow) : stmtWith judgeM := by
  intro b l a hnext htak st hmem
  unfold judgeM at htak
  by_cases hbg : isBorrowGiveToPerson a = true
  · simp only [isBorrowGiveToPerson, Bool.and_eq_true, List.all_eq_true] at hbg
    have hst := hbg.2 st hmem
    simp only [Bool.and_eq_true, beq_iff_eq] at hst
    refine ⟨fun _ => Or.inl hst.2, fun hk => ?_, fun hk => ?_⟩
    · rcases hk with h | h | h <;> rw [hst.1] at h <;> cases h
    · rcases hk with h | h <;> rw [hst.1] at h <;> cases h
  · simp only [hbg, ↓reduceIte] at htak
    exact H b l a hnext htak st hmem

/-- Witness: owner 1 lends part 5 (with give) to agent `⟨4, 9⟩`; agent `⟨4, 9⟩` gives a permanent
    `.given` to person 4 (`hangs = false`); owner 1 ends the lend, yet person 4's `.given` still stands! -/
def lendAg : Act :=
  { id := .picked (.person 1) 5 30, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 30, 0⟩, kind := .lent, holder := .agent ⟨4, 9⟩,
                 payload := .body (.right ⟨5, true, true, true⟩), src := some S5, hangs := true }],
    standsOn := [S5] }

def agEscalatesGive : Act :=
  let srcL : Id := ⟨.picked (.person 1) 5 30, 0⟩
  { id := .picked (.agent ⟨4, 9⟩) 5 31, sender := ag9, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.agent ⟨4, 9⟩) 5 31, 0⟩, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, true, true, false⟩), src := some srcL, hangs := false }],
    standsOn := [srcL] }

def lAfterLend : Line := lL5.step Table.v5 bL5 lendAg
def sAfterMut : State :=
  lAfterLend.state.take (Table.v5.idsOf agEscalatesGive) (judgingPoint Table.v5 lAfterLend.state agEscalatesGive)
def sAfterRevoke : State :=
  { sAfterMut with ended := sAfterMut.ended ++ [⟨.picked (.person 1) 5 30, 0⟩] }

#guard judge Table.v5 bL5 lAfterLend.state agEscalatesGive == .refused .backed
#guard judgeM Table.v5 bL5 lAfterLend.state agEscalatesGive == .taken
#guard !stands sAfterRevoke.started sAfterRevoke.ended ⟨.picked (.person 1) 5 30, 0⟩
#guard stands sAfterRevoke.started sAfterRevoke.ended ⟨.picked (.agent ⟨4, 9⟩) 5 31, 0⟩

end W6_E_BorrowToGive

#print axioms W6_E_BorrowToGive.mutant_passes

/-! ## 7. `E_Permissions.eachOfTheFourCanEndAPermission` — omits `.release` (Laws 28, 45) -/

namespace W7_E_EndRelease

def endBackedM (t : Table) (a : Act) (started : List Item) (sent : List Sent)
    (ended : List Id) (now : Stamp) (e : Id) : Bool :=
  match find started e with
  | some it => if it.kind == .release then false else endBacked t a started sent ended now e
  | none => false

def stmtWith (EB : Table → Act → List Item → List Sent → List Id → Stamp → Id → Bool) : Prop :=
  ∀ (s : State) (a : Act) (sent : List Sent) (now : Stamp) (e : Id) (it : Item),
    Reached Table.v5 s → find s.started e = some it → (it.kind = .given ∨ it.kind = .lent) →
    (it.holder = a.sender.who ∨
      (it.kind = .given ∧ it.giver = some a.sender.who ∧ ∃ g x, it.src = some g ∧
        g ∈ a.standsOn ∧ find s.started g = some x ∧ x.heldBy a.sender.who = true ∧
        stands s.started s.ended g = true) ∨
      (∃ j ∈ ancestors s.started true (s.started.length + 1) e, j ∈ a.standsOn ∧
        stands s.started s.ended j = true ∧
        ∃ x, find s.started j = some x ∧ x.holder = a.sender.who) ∨
      ownsLive s a) →
    EB Table.v5 a s.started sent s.ended now e = true ∧
      namesSee s a it = true

theorem stmtWith_eq : stmtWith endBacked ↔ eachOfTheFourCanEndAPermission := Iff.rfl

theorem mutant_passes (H : eachOfTheFourCanEndAPermission) : stmtWith endBackedM := by
  intro s a sent now e it hreach hfind hkind hfour
  have h0 := H s a sent now e it hreach hfind hkind hfour
  unfold endBackedM
  rw [hfind]
  have hne : (it.kind == .release) = false := by
    rcases hkind with h | h <;> simp [h]
  simp [hne, h0]

def relAct : Act :=
  { id := .picked (.person 1) 5 40, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 40, 0⟩, kind := .release, holder := .reaction 3,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some S5, hangs := true }],
    standsOn := [S5] }

def lRel : Line := lL5.step Table.v5 bL5 relAct
def endRel : Act :=
  { id := .picked (.person 1) 5 41, sender := pers 1, place := .part 5, stamp := { base := 4 },
    ends := [⟨.picked (.person 1) 5 40, 0⟩], standsOn := [S5] }

#guard lRel.verdicts == [.taken, .taken]
#guard endBacked Table.v5 endRel lRel.state.started lRel.state.sent lRel.state.ended { base := 4 }
    ⟨.picked (.person 1) 5 40, 0⟩ == true
#guard endBackedM Table.v5 endRel lRel.state.started lRel.state.sent lRel.state.ended { base := 4 }
    ⟨.picked (.person 1) 5 40, 0⟩ == false

end W7_E_EndRelease

#print axioms W7_E_EndRelease.mutant_passes

/-! ## 8. `F_Identity.anActOnAPartOrThePolicyIsUnsigned` — omits her first key (Law 32) -/

namespace W8_F_FirstKeyUnsigned

/-- Mutant judge: refuses ANY `firstKey` act unless `a.sender.key = some 99`
    (violates Law 32: "every act on a person's keys, her first key apart. Every other act is unsigned")! -/
def judgeM (t : Table) (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  if firstKey a s.started s.ended && a.sender.key != some 99 then .refused .backed
  else judge t base s a

def stmtWith (J : Table → BaseRecord → State → Act → Verdict) : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (k : Option Nat), nextActAt Table.v5 b l a →
    ¬ (a.place = .fixed ∧ (signaturesAreOnAt l.state = true ∨
        (unmade l.state.started l.state.line = true ∧ ∃ os ∈ statesOf a, os.signatures = true))) →
    onKeys a l.state.started = false →
    J Table.v5 b l.state { a with sender := { a.sender with key := k } } =
      J Table.v5 b l.state a

theorem stmtWith_eq : stmtWith judge ↔ anActOnAPartOrThePolicyIsUnsigned := Iff.rfl

private theorem firstKey_implies_onKeys (a : Act) (started : List Item) (ended : List Id)
    (h : firstKey a started ended = true) : onKeys a started = true := by
  unfold firstKey at h
  simp only [Bool.and_eq_true, beq_iff_eq, List.all_eq_true] at h
  obtain ⟨⟨⟨⟨_, hlen⟩, hall⟩, hown⟩, _⟩ := h
  cases hpl : a.place with
  | person p =>
    cases hst : a.starts with
    | nil => simp [hst] at hlen
    | cons s rest =>
      have hs := hall s (by simp [hst])
      simp only [onKeys, hpl, hst, hs.1, List.any_cons, beq_self_eq_true, Bool.true_or, Bool.and_self]
  | _ => rw [hpl] at hown; cases hown

theorem mutant_passes (H : anActOnAPartOrThePolicyIsUnsigned) : stmtWith judgeM := by
  intro b l a k hnext hnotfix honkeys
  have h0 := H b l a k hnext hnotfix honkeys
  have hfk1 : firstKey a l.state.started l.state.ended = false := by
    cases h : firstKey a l.state.started l.state.ended with
    | false => rfl
    | true => exact absurd (firstKey_implies_onKeys a l.state.started l.state.ended h) (by simp [honkeys])
  have hfk2 : firstKey { a with sender := { a.sender with key := k } } l.state.started l.state.ended = false := by
    cases h : firstKey { a with sender := { a.sender with key := k } } l.state.started l.state.ended with
    | false => rfl
    | true =>
      have h' := firstKey_implies_onKeys { a with sender := { a.sender with key := k } }
        l.state.started l.state.ended h
      have heq : onKeys { a with sender := { a.sender with key := k } } l.state.started =
          onKeys a l.state.started := rfl
      rw [heq, honkeys] at h'; cases h'
  unfold judgeM
  rw [hfk1, hfk2]
  simp [h0]

/-- Witness: person 4's unsigned first key at the base after `firstActs` is taken by the core,
    and refused by `judgeM` (which only accepts `key = some 99`)! -/
def wBase : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) firstActs
def bBase : BaseRecord := wBase.base.2
def lBase : Line := wBase.base.1
def p4FirstKey : Act := { addKey 4 650 44 with stamp := { base := bBase.length - 1 } }

#guard judge Table.v5 bBase lBase.state p4FirstKey == .taken
#guard judge Table.v5 bBase lBase.state { p4FirstKey with sender := { p4FirstKey.sender with key := some 99 } } == .taken
#guard judgeM Table.v5 bBase lBase.state p4FirstKey == .refused .backed
#guard judgeM Table.v5 bBase lBase.state { p4FirstKey with sender := { p4FirstKey.sender with key := some 99 } } == .taken

end W8_F_FirstKeyUnsigned

#print axioms W8_F_FirstKeyUnsigned.mutant_passes

/-! ## 9. `G_PartsReading.replacesNamesARowOfItsCellAndNeedsSee` — omits `stands` on named see right -/

namespace W9_G_EndedSeeReplaces

/-- Mutant judge: takes a single-row replacing act whose `standsOn` names an ENDED see right
    (violating Law 59 + Law 39), as long as the sender holds SOME other live see right (`maySee`)! -/
def mutantTrigger (s : State) (a : Act) : Bool :=
  maySee s a.sender.who a.place &&
  a.starts.all (fun st =>
    st.kind != .row ||
    st.replaces.all (fun x =>
      (find s.started x).any (fun it => it.kind == .row && it.place == a.place && it.slot == st.slot))) &&
  a.standsOn.any (fun i =>
    (find s.started i).any (fun it =>
      it.heldBy a.sender.who && (rightNow s.started it a.place).any seesPart &&
        !stands s.started s.ended i))

def judgeM (t : Table) (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  if mutantTrigger s a then .taken else judge t base s a

def stmtWith (J : Table → BaseRecord → State → Act → Verdict) : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    J Table.v5 b l.state a = .taken →
    ∀ st ∈ a.starts, st.kind = .row → ∀ x, st.replaces = some x →
      (∃ it, find l.state.started x = some it ∧ it.kind = .row ∧ it.place = a.place ∧
        it.slot = st.slot) ∧
      maySee l.state a.sender.who a.place = true ∧
      (∃ i ∈ a.standsOn, ∃ it q, find l.state.started i = some it ∧
        it.heldBy a.sender.who = true ∧
        rightNow l.state.started it a.place = some q ∧ seesPart q = true)

theorem stmtWith_eq : stmtWith judge ↔ replacesNamesARowOfItsCellAndNeedsSee := Iff.rfl

theorem mutant_passes (H : replacesNamesARowOfItsCellAndNeedsSee) : stmtWith judgeM := by
  intro b l a hnext htak st hmem hrow x hrep
  unfold judgeM at htak
  by_cases hm : mutantTrigger l.state a = true
  · simp only [mutantTrigger, Bool.and_eq_true, List.all_eq_true, List.any_eq_true] at hm
    obtain ⟨⟨hmsee, hrepall⟩, ⟨i, hi, hit⟩⟩ := hm
    have hst := hrepall st hmem
    simp only [hrow, bne_self_eq_false, Bool.false_or, hrep, Option.all_some] at hst
    cases hfx : find l.state.started x with
    | none => simp [hfx] at hst
    | some itx =>
      simp only [hfx, Option.any_some, Bool.and_eq_true, beq_iff_eq] at hst
      cases hfi : find l.state.started i with
      | none => simp [hfi] at hit
      | some iti =>
        simp only [hfi, Option.any_some, Bool.and_eq_true] at hit
        cases hrn : rightNow l.state.started iti a.place with
        | none => simp [hrn] at hit
        | some q =>
          simp only [hrn, Option.any_some] at hit
          exact ⟨⟨itx, rfl, hst.1.1, hst.1.2, hst.2⟩, hmsee, ⟨i, hi, iti, q, hfi, hit.1.1, hrn, hit.1.2⟩⟩
  · simp only [hm, ↓reduceIte] at htak
    exact H b l a hnext htak st hmem hrow x hrep

/-- Witness: owner 1 gives person 4 `gLiveSee` (see+write) and `gDeadSee` (see), writes row R0,
    and ENDS `gDeadSee`. Person 4 sends a replacing row naming ONLY `[gLiveWriteOnly?, gDeadSee]`
    (here `[gDeadSee]`, ended!): core refuses `.live`, `judgeM` returns `.taken`! -/
def g1 : Act :=
  { id := .picked (.person 1) 5 50, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 50, 0⟩, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, true, true, false⟩), src := some S5 }],
    standsOn := [S5] }
def g2 : Act :=
  { id := .picked (.person 1) 5 51, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 51, 0⟩, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some S5 }],
    standsOn := [S5] }
def r0 : Act :=
  { id := .picked (.person 1) 5 52, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 52, 0⟩, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some S5 }],
    standsOn := [S5] }
def endG2 : Act :=
  { id := .picked (.person 1) 5 53, sender := pers 1, place := .part 5, stamp := { base := 4 },
    ends := [⟨.picked (.person 1) 5 51, 0⟩], standsOn := [S5] }

def lG : Line := [g1, g2, r0, endG2].foldl (Line.step Table.v5 bL5) lL5
def repOnDeadSee : Act :=
  { id := .picked (.person 4) 5 54, sender := pers 4, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 4) 5 54, 0⟩, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 2)), slot := some (1, 1),
                 src := some ⟨.picked (.person 1) 5 50, 0⟩,
                 replaces := some ⟨.picked (.person 1) 5 52, 0⟩ }],
    standsOn := [⟨.picked (.person 1) 5 51, 0⟩] }

#guard lG.verdicts == List.replicate 5 .taken
#guard judge Table.v5 bL5 lG.state repOnDeadSee == .refused .live
#guard judgeM Table.v5 bL5 lG.state repOnDeadSee == .taken

end W9_G_EndedSeeReplaces

#print axioms W9_G_EndedSeeReplaces.mutant_passes

/-! ## 10. `G_PartsReading.anActHasOnePlace` — lets a lane take `.policy` acts & read `.fixed`'s clock -/

namespace W10_G_OnePlace

/-- Mutant step: takes ANY act placed at `.policy` in a lane (violating Law 57: "in the base also
    the base's policy") and judges it using `.fixed`'s clock, updating only `a.place`'s clock! -/
def stepM (t : Table) (base : BaseRecord) (l : Line) (a : Act) : Line :=
  if a.place == .policy && l.state.line != .base then
    let wrongNow := a.stamp.later (reachedOf l.state .fixed)
    { state := l.state.take (t.idsOf a) wrongNow a.sender.who,
      record := l.record ++ [⟨t.idsOf a, .taken, wrongNow, a.sender.who⟩] }
  else l.step t base a

def stmtWith (stp : Table → BaseRecord → Line → Act → Line) : Prop :=
  (∀ pl : Place, (∃ n, pl = .part n) ∨ pl = .fixed ∨ pl = .policy ∨ ∃ p, pl = .person p) ∧
  (∀ (b : BaseRecord) (l : Line) (a : Act) (pl : Place),
    nextActAt Table.v5 b l a → pl ≠ a.place →
    reachedOf (stp Table.v5 b l a).state pl = reachedOf l.state pl)

theorem stmtWith_eq : stmtWith Line.step ↔ anActHasOnePlace := Iff.rfl

private theorem reachedOf_take_ne (s : State) (a : Act) (now : Stamp) (root : Party)
    (pl : Place) (hne : pl ≠ a.place) :
    reachedOf (s.take a now root) pl = reachedOf s pl := by
  simp only [reachedOf, State.take, List.find?_cons]
  have h1 : (a.place == pl) = false := beq_false_of_ne (Ne.symm hne)
  rw [h1]
  -- filter removes only entries with r.1 == a.place; since pl ≠ a.place, find? for pl is unchanged
  have hfilt : ∀ xs : List (Place × Stamp),
      (xs.filter (fun r => r.1 != a.place)).find? (fun r => r.1 == pl) =
        xs.find? (fun r => r.1 == pl) := by
    intro xs
    induction xs with
    | nil => rfl
    | cons x rest ih =>
      by_cases hx : x.1 = a.place
      · simp [hx, List.find?_cons, h1, ih]
      · have hkeep : (x.1 != a.place) = true := bne_iff_ne.mpr hx
        simp only [List.filter_cons, hkeep, ↓reduceIte, List.find?_cons]
        cases (x.1 == pl) <;> simp [ih]
  simp [hfilt]

theorem mutant_passes (H : anActHasOnePlace) : stmtWith stepM := by
  refine ⟨H.1, ?_⟩
  intro b l a pl hnext hne
  unfold stepM
  split
  · exact reachedOf_take_ne l.state (Table.v5.idsOf a) _ _ pl hne
  · exact H.2 b l a pl hnext hne

def policyActInLane : Act :=
  { id := .picked (.person 1) 5 60, sender := pers 1, place := .policy, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 60, 0⟩, kind := .signInWay, holder := .person 1,
                 payload := .body (.num 99) }] }

#guard (lL5.step Table.v5 bL5 policyActInLane).verdicts == [.taken, .refused .backed]
#guard (stepM Table.v5 bL5 lL5 policyActInLane).verdicts == [.taken, .taken]

end W10_G_OnePlace

#print axioms W10_G_OnePlace.mutant_passes

end Neon4WeakABEFG
```

### `proofs/.lake/scratch/neon-4/WeakTD.lean`

```lean
import Machine.Laws.T_NonEscalation
import Machine.Laws.D_Owners
import Machine.Reached

/-!
# Run 5, stage 4 (neon-4): Weak-statement breaks in T and D — all checked in Lean

Every break builds a concrete mutant violating its law and proves (zero `sorry`,
standard axioms only) that the statement as written still holds of the mutant,
together with `#guard`s on reached histories showing the mutant's law violation.
-/

namespace Neon4WeakTD

open Machine Machine.Laws Machine.ReachedExamples

def S5 : Id := ⟨.picked (.person 1) 5 10, 1⟩
def L5 : Id := ⟨.picked (.person 1) 5 10, 0⟩
def OS5 : Id := ⟨.picked (.person 1) 5 10, 2⟩
def mkLane5 : Act := mk5 (pers 1) 10 1 4
def wL5 : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) (firstActs ++ [.lane 5 mkLane5])
def bL5 : BaseRecord := wL5.base.2
def lL5 : Line := (wL5.lanes.line 5).getD ⟨{}, []⟩

#guard Whole.pointsExist Table.v5 (Whole.empty Table.v5 [5]) (firstActs ++ [.lane 5 mkLane5])
#guard lL5.verdicts == [.taken]

/-! ## 11. `T_NonEscalation.nonEscalation` — (a) borrow-to-self-give escalation (Laws 24, 25);
                                             (b) non-owner lend to `.everyone` (Law 24) -/

namespace W11_T_NonEscalation

/-- Parameterize `nonEscalation` over `(ans, stp)`. -/
def stmtWith (ans : Table → BaseRecord → Line → Act → Answer)
    (stp : Table → BaseRecord → Line → Act → Line) : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    voicesAtTheirDefaults l.state = true →
    (ans Table.v5 b l a = .judged .taken →
      (takesT l.state (Table.v5.idsOf a) = true →
        backedByTheirOwners l (judgingPoint Table.v5 l.state a) (Table.v5.idsOf a) ∧
        a.starts.all (fun st => st.kind != .voice) = true ∧
        (∀ v ∈ citedVoices a l.state.started, ∀ j ∈ l.record, j.verdict = .taken →
          (∃ st ∈ j.act.starts, st.kind = .voice ∧ st.id = v.id) →
          mustSign Table.v5 j.act l.state.started = true →
          signed j.act (b.at j.point.base).toSignIns = true)) ∧
      (∀ st ∈ a.starts, st.kind = .key →
        st.holder = a.sender.who ∧ st.holder.isPerson = true) ∧
      ((∀ st ∈ a.starts, st.kind = .hand → st.holder.isPerson = true) ∧
       (∀ st ∈ a.starts, st.kind = .lent → ∀ k, st.payload = .body (.piece k) →
         ∃ g ∈ stood a l.state.started, g.kind = .hand ∧ g.payload = .body (.piece k) ∧
           st.src = some g.id ∧ stands l.state.started l.state.ended g.id = true) ∧
       ∀ k, standsOnHandOf l.state a k = true →
         ∃ h ∈ stood a l.state.started, h.payload = .body (.piece k) ∧
           stands l.state.started l.state.ended h.id = true ∧
           ((h.kind = .hand ∧ h.holder.isPerson = true) ∨
            (h.kind = .lent ∧ ∃ g ∈ l.state.started, h.src = some g.id ∧ g.kind = .hand ∧
              g.payload = .body (.piece k) ∧ g.holder.isPerson = true ∧
              stands l.state.started l.state.ended g.id = true))) ∧
      (∀ st ∈ a.starts, (st.kind = .given ∨ (st.kind = .lent ∧ (∀ k, st.payload ≠ .body (.piece k)) ∧
          st.payload ≠ .body .none)) →
        ∃ it q r, it ∈ l.state.started ∧ st.src = some it.id ∧ it.heldBy a.sender.who = true ∧
          stands l.state.started l.state.ended it.id = true ∧
          rightNow l.state.started it a.place = some q ∧
          st.payload = .body (.right r) ∧ r.within q = true ∧
          (st.holder ≠ a.sender.who → toHerOwnAgent b l.state a st = false → q.give = true) ∧
          (st.kind = .given → st.holder = .everyone →
            it.kind = .ownership ∧ it.holder = a.sender.who)) ∧
      (∀ st ∈ a.starts, st.kind = .lent → st.payload = .body .none →
        lendsHerMakerRight b l.state a st = true)) ∧
    ((∀ st ∈ a.starts, st.kind ≠ .ownerState) →
      ∀ (timer : Option Nat) (now : Stamp) (d : Nat),
      (a.sender.who ≠ .person d ∨ a.place ≠ .fixed ∨
        ans Table.v5 b l a ≠ .judged .taken) →
      timedOut Table.v5 l.state.started l.state.sent timer now d = true →
      timedOut Table.v5 (stp Table.v5 b l a).state.started
        (stp Table.v5 b l a).state.sent timer now d = true)

theorem stmtWith_eq : stmtWith Line.answer Line.step ↔ nonEscalation := Iff.rfl

/-! Clean self-contained version of `timedOut_append_partItem'` without any sorry. -/
private theorem timedOut_append_partItem' (s : State) (it : Item) (timer : Option Nat) (now : Stamp) (d : Nat)
    (h1 : it.kind ≠ .ownerState) (h2 : it.kind ≠ .challenge) (h3 : it.kind ≠ .here)
    (h4 : it.kind ≠ .voice) (h5 : it.id ∉ s.started.map (·.id)) :
    timedOut Table.v5 (s.started ++ [it]) s.sent timer now d =
      timedOut Table.v5 s.started s.sent timer now d := by
  have hOS : ownerState (s.started ++ [it]) = ownerState s.started := by
    simp only [ownerState, List.filter_append, List.filter_cons, List.filter_nil]
    have hne : (it.kind == .ownerState) = false := beq_false_of_ne h1
    simp [hne]
  have hAnyCongr : ∀ (xs : List Item) (f g : Item → Bool),
      (∀ x ∈ xs, f x = g x) → xs.any f = xs.any g := by
    intro xs f g hfg
    induction xs with
    | nil => rfl
    | cons x rest ih =>
      simp only [List.any_cons, hfg x List.mem_cons_self, ih (fun y hy => hfg y (List.mem_cons_of_mem x hy))]
  have hMemDW : ∀ (p : Item → Bool) (xs : List Item) (x : Item),
      x ∈ xs.dropWhile p → x ∈ xs := by
    intro p xs x hx
    induction xs with
    | nil => simp at hx
    | cons y rest ih =>
      simp only [List.dropWhile_cons] at hx
      split at hx
      · exact List.mem_cons_of_mem y (ih hx)
      · exact hx
  have hAns : ∀ stops, answers Table.v5 d it stops = false := by
    intro stops
    simp only [answers, Table.v5, Table.v3, ↓reduceIte]
    simp [beq_false_of_ne h1, beq_false_of_ne h2, beq_false_of_ne h3, beq_false_of_ne h4]
  have hOC_sub : ∀ stops (b1 b2 : Item → Bool) (xs : List Item),
      (∀ x ∈ xs, b1 x = b2 x) →
      openChallengesBy Table.v5 d stops b1 (xs ++ [it]) =
        openChallengesBy Table.v5 d stops b2 xs := by
    intro stops b1 b2 xs hbeq
    induction xs with
    | nil =>
      simp only [List.nil_append, openChallengesBy, beq_false_of_ne h2, Bool.false_and, Bool.false_eq_true, ↓reduceIte]
    | cons x rest ih =>
      simp only [List.cons_append, openChallengesBy]
      have hrest : ∀ y ∈ rest, b1 y = b2 y := fun y hy => hbeq y (List.mem_cons_of_mem x hy)
      have hany : (rest ++ [it]).any (fun z => b1 z && answers Table.v5 d z stops) =
          rest.any (fun z => b2 z && answers Table.v5 d z stops) := by
        rw [List.any_append, List.any_cons, List.any_nil, hAns stops, Bool.and_false, Bool.or_false,
          Bool.or_false]
        exact hAnyCongr rest _ _ (fun z hz => by rw [hrest z hz])
      rw [hany, ih hrest]
  have hOC_mem : ∀ stops (b : Item → Bool) (xs : List Item) (ch : Item),
      ch ∈ openChallengesBy Table.v5 d stops b xs → ch ∈ xs := by
    intro stops b xs ch hch
    induction xs with
    | nil => simp [openChallengesBy] at hch
    | cons x rest ih =>
      simp only [openChallengesBy] at hch
      split at hch
      · rcases List.mem_cons.mp hch with rfl | hr
        · exact List.mem_cons_self
        · exact List.mem_cons_of_mem x (ih hr)
      · exact List.mem_cons_of_mem x (ih hch)
  have hDrop : ∀ (xs : List Item) (o : Id), o ∈ xs.map (·.id) →
      (xs ++ [it]).dropWhile (fun x => x.id != o) =
        xs.dropWhile (fun x => x.id != o) ++ [it] := by
    intro xs o ho
    induction xs with
    | nil => simp at ho
    | cons x rest ih =>
      simp only [List.cons_append, List.dropWhile_cons]
      by_cases hxo : x.id = o
      · simp [hxo]
      · have hb : (x.id != o) = true := bne_iff_ne.mpr hxo
        simp only [hb, ↓reduceIte]
        have ho' : o ∈ rest.map (·.id) := by
          simp only [List.map_cons, List.mem_cons] at ho
          exact ho.resolve_left (Ne.symm hxo)
        exact ih ho'
  have hDropOC : ∀ stops b1 b2 o,
      (∀ x ∈ s.started, b1 x = b2 x) →
      openChallengesBy Table.v5 d stops b1 ((s.started ++ [it]).dropWhile (fun x => x.id != o)) =
        openChallengesBy Table.v5 d stops b2 (s.started.dropWhile (fun x => x.id != o)) := by
    intro stops b1 b2 o hbeq
    by_cases ho : o ∈ s.started.map (·.id)
    · rw [hDrop s.started o ho]
      exact hOC_sub stops b1 b2 _ (fun x hx => hbeq x (hMemDW _ s.started x hx))
    · have hnil : ∀ (xs : List Item), o ∉ xs.map (·.id) → xs.dropWhile (fun x => x.id != o) = [] := by
        intro xs hno
        induction xs with
        | nil => rfl
        | cons x rest ih =>
          have hne : x.id ≠ o := fun h => hno (by simp [h])
          simp [List.dropWhile_cons, bne_iff_ne.mpr hne, ih (fun h => hno (by simp [h]))]
      have hnil2 : ∀ (xs : List Item), o ∉ xs.map (·.id) →
          (xs ++ [it]).dropWhile (fun x => x.id != o) = if it.id == o then [it] else [] := by
        intro xs hno
        induction xs with
        | nil =>
          simp only [List.nil_append, List.dropWhile_cons]
          cases hio : (it.id == o) <;> simp [bne, hio]
        | cons x rest ih =>
          have hne : x.id ≠ o := fun h => hno (by simp [h])
          simp [List.cons_append, List.dropWhile_cons, bne_iff_ne.mpr hne,
            ih (fun h => hno (by simp [h]))]
      rw [hnil s.started ho, hnil2 s.started ho]
      split
      · simp only [openChallengesBy, beq_false_of_ne h2, Bool.false_and, Bool.false_eq_true, ↓reduceIte]
      · rfl
  have hFindIdx : ∀ (xs : List Item) (ch : Item), ch ∈ xs →
      (xs ++ [it]).findIdx (fun x => x.id == ch.id) = xs.findIdx (fun x => x.id == ch.id) := by
    intro xs ch hch
    induction xs with
    | nil => cases hch
    | cons x rest ih =>
      simp only [List.cons_append, List.findIdx_cons]
      by_cases hx : x.id = ch.id
      · simp [hx]
      · have hne : (x.id == ch.id) = false := beq_false_of_ne hx
        simp only [hne, Bool.cond_false]
        rcases List.mem_cons.mp hch with rfl | hrest
        · exact absurd rfl hx
        · rw [ih hrest]
  have hBeg : ∀ x ∈ s.started,
      (((s.started ++ [it]).take ((s.sent.head?.map (·.before)).getD (s.started ++ [it]).length)).map (·.id)).contains x.id =
      ((s.started.take ((s.sent.head?.map (·.before)).getD s.started.length)).map (·.id)).contains x.id := by
    intro x hx
    cases hs : s.sent with
    | nil =>
      simp only [List.head?_nil, Option.map_none, Option.getD_none, List.take_length,
        List.map_append, List.map_cons, List.map_nil, List.contains_eq_mem, decide_eq_decide]
      constructor
      · intro hm
        simp only [List.mem_append, List.mem_singleton] at hm
        exact hm.resolve_right (fun heq => h5 (heq ▸ List.mem_map_of_mem hx))
      · intro hm; exact List.mem_append_left _ hm
    | cons e rest =>
      simp only [List.head?_cons, Option.map_some, Option.getD_some]
      by_cases hle : e.before ≤ s.started.length
      · rw [List.take_append_of_le_length hle]
      · have hgt : s.started.length ≤ e.before := Nat.le_of_not_le hle
        rw [List.take_append, List.take_of_length_le hgt]
        simp only [List.map_append, List.contains_eq_mem, decide_eq_decide]
        constructor
        · intro hm
          rcases List.mem_append.mp hm with h1 | h2
          · exact h1
          · exfalso
            rw [List.map_take] at h2
            have h2' := List.mem_of_mem_take h2
            simp only [List.map_cons, List.map_nil, List.mem_singleton] at h2'
            exact h5 (h2' ▸ List.mem_map_of_mem hx)
        · intro hm; exact List.mem_append_left _ hm
  have hStopSet : Table.v5.stopsBySetting = true := rfl
  have hChalOwn : Table.v5.challengesOwnership = true := rfl
  unfold timedOut
  cases timer with
  | none => rfl
  | some set =>
    simp only [hOS, hStopSet, hChalOwn, ↓reduceIte]
    cases hseat : (ownerState s.started).bind (fun x => (x.2.seats.find? (fun s => s.person == d)).map (·.id)) with
    | none => simp [openChallengesBy]
    | some o =>
      simp only
      rw [hDropOC _ _ _ o hBeg]
      refine hAnyCongr _ _ _ (fun ch hch => ?_)
      have hch_in : ch ∈ s.started := hMemDW _ s.started ch (hOC_mem _ _ _ ch hch)
      simp only [stoppedBySent, hFindIdx s.started ch hch_in]

/-- Mutant T1: takes a person's single-start `.given` to HERSELF from a live `.lent` right she holds
    (with NO `give` right needed and `it.hangs = true`!), violating Laws 24 and 25! -/
def isSelfBorrowGive (s : State) (a : Act) : Bool :=
  a.place.isPart && a.ends.isEmpty && a.sender.who.isPerson &&
  match a.starts, a.standsOn with
  | [st], [i] =>
    st.kind == .given && st.holder == a.sender.who && st.src == some i &&
    !s.started.any (fun x => x.id == itemId a.id 0) &&
    stands s.started s.ended i &&
    (match find s.started i with
     | some it =>
       it.kind == .lent && it.holder == a.sender.who && it.hangs &&
       (match rightNow s.started it a.place, st.payload with
        | some q, .body (.right r) => r.within q
        | _, _ => false)
     | none => false)
  | _, _ => false

def answerM1 (t : Table) (base : BaseRecord) (l : Line) (a : Act) : Answer :=
  if isSelfBorrowGive l.state a then .judged .taken else l.answer t base a

def stepM1 (t : Table) (base : BaseRecord) (l : Line) (a : Act) : Line :=
  match answerM1 t base l a with
  | .judged v =>
    let now := judgingPoint t l.state a
    let root := actRoot a l.state.started (base.at now.base).agents
    { state := if v == .taken then l.state.take (t.idsOf a) now root else l.state,
      record := l.record ++ [⟨t.idsOf a, v, now, root⟩] }
  | _ => l

theorem mutant1_passes (H : nonEscalation) : stmtWith answerM1 stepM1 := by
  intro b l a hnext hdef
  have h0 := H b l a hnext hdef
  by_cases hm : isSelfBorrowGive l.state a = true
  · -- Unpack `isSelfBorrowGive`
    have hm' := hm
    unfold isSelfBorrowGive at hm'
    simp only [Bool.and_eq_true] at hm'
    obtain ⟨⟨⟨hpart, hends⟩, hpers⟩, hmatch⟩ := hm'
    have hendsEq : a.ends = [] := List.isEmpty_iff.mp hends
    cases hst : a.starts with
    | nil => simp [hst] at hmatch
    | cons st rest =>
      cases rest with
      | cons _ _ => simp [hst] at hmatch
      | nil =>
        cases hso : a.standsOn with
        | nil => simp [hst, hso] at hmatch
        | cons i rest2 =>
          cases rest2 with
          | cons _ _ => simp [hst, hso] at hmatch
          | nil =>
            simp only [hst, hso, Bool.and_eq_true, beq_iff_eq] at hmatch
            obtain ⟨⟨⟨⟨⟨hk, hhold⟩, hsrc⟩, hfresh⟩, hstnd⟩, hfind⟩ := hmatch
            cases hf : find l.state.started i with
            | none => simp [hf] at hfind
            | some it =>
              simp only [hf, Bool.and_eq_true, beq_iff_eq] at hfind
              obtain ⟨⟨⟨hitk, hithold⟩, hithangs⟩, hrn⟩ := hfind
              cases hr : rightNow l.state.started it a.place with
              | none => simp [hr] at hrn
              | some q =>
                cases hp : st.payload with
                | names _ _ => simp [hr, hp] at hrn
                | body bb =>
                  cases bb with
                  | right r =>
                    simp only [hr, hp] at hrn
                    have hitMem : it ∈ l.state.started := List.mem_of_find?_eq_some hf
                    have hitId : it.id = i := by
                      have hpred := List.find?_some hf
                      simpa [beq_iff_eq] using hpred
                    have hnotEv : a.sender.who ≠ .everyone := by
                      cases hw : a.sender.who <;> simp [hw, Party.isPerson] at hpers ⊢
                    have hnotFix : a.place ≠ .fixed := by
                      cases hpl : a.place <;> simp [hpl, Place.isPart] at hpart ⊢
                    have hmi : Table.v5.madeIds = true := rfl
                    refine ⟨?_, ?_⟩
                    · intro _
                      refine ⟨?_, ?_, ?_, ?_, ?_⟩
                      · -- Part 1: takesT is false
                        intro hT
                        simp [takesT, Table.idsOf, hmi, madeStarts, hst, hendsEq, hk, isPiece, Table.v3, Table.entry] at hT
                      · -- Part 2: key
                        intro st' hmem hk'; simp [hst] at hmem; rw [hmem, hk] at hk'; cases hk'
                      · -- Part 3: hand, lent piece, standsOnHandOf
                        refine ⟨?_, ?_, ?_⟩
                        · intro st' hmem hk'; simp [hst] at hmem; rw [hmem, hk] at hk'; cases hk'
                        · intro st' hmem hk'; simp [hst] at hmem; rw [hmem, hk] at hk'; cases hk'
                        · intro k hsh
                          -- stood = [it] (or []), it.kind = .lent, rightNow = some q -> payload is .right, so handOf it = none!
                          have hho : handOf it = none := by
                            simp only [rightNow, rightOn, hitk] at hr
                            cases hpl : a.place with
                            | part n =>
                              simp only [hpl, hitk] at hr
                              cases hpit : it.payload with
                              | body bbit =>
                                cases bbit with
                                | right _ => simp [handOf, hpit]
                                | _ => simp [hpit] at hr
                              | names _ _ => simp [hpit] at hr
                            | _ => simp [hpl, Place.isPart] at hpart
                          simp only [standsOnHandOf, stood, hso, List.filterMap_cons, List.filterMap_nil,
                            hf, Option.toList_some, List.filter_cons, List.filter_nil] at hsh
                          split at hsh <;> simp [hho] at hsh
                      · -- Part 4: given ∨ lent (the hole!)
                        intro st' hmem _
                        simp only [hst, List.mem_singleton] at hmem
                        rw [hmem]
                        refine ⟨it, q, r, hitMem, hitId ▸ hsrc, by simp [Item.heldBy, hithold], hitId ▸ hstnd, hr, hp, hrn,
                          fun hne => absurd hhold hne, fun _ hev => absurd (hhold.symm.trans hev) hnotEv⟩
                      · -- Part 5 (lent none)
                        intro st' hmem hk'; simp [hst] at hmem; rw [hmem, hk] at hk'; cases hk'
                    · -- TimedOut part
                      intro _ timer now d _ hto
                      have hans : answerM1 Table.v5 b l a = .judged .taken := by simp [answerM1, hm]
                      have hstep : (stepM1 Table.v5 b l a).state =
                          l.state.take (Table.v5.idsOf a) (judgingPoint Table.v5 l.state a)
                            (actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents) := by
                        simp [stepM1, hans]
                      rw [hstep]
                      simp only [State.take, Table.idsOf, hmi, ↓reduceIte, madeStarts, hst,
                        List.map_cons, List.map_nil, beq_false_of_ne hnotFix, Bool.false_eq_true]
                      have hfresh' : (itemId a.id 0) ∉ l.state.started.map (·.id) := by
                        intro hmem'
                        simp only [List.mem_map] at hmem'
                        rcases hmem' with ⟨x, hx, hxid⟩
                        simp only [Bool.not_eq_true', List.any_eq_false, beq_iff_eq] at hfresh
                        exact hfresh x hx hxid
                      rw [timedOut_append_partItem' l.state _ timer now d (by simp [hk]) (by simp [hk])
                        (by simp [hk]) (by simp [hk]) hfresh']
                      exact hto
                  | _ => simp [hr, hp] at hrn
  · -- Not mutant trigger: agrees with core!
    have hansEq : answerM1 Table.v5 b l a = l.answer Table.v5 b a := by simp [answerM1, hm]
    have hstepEq : stepM1 Table.v5 b l a = l.step Table.v5 b a := by
      simp only [stepM1, Line.step, hansEq]; rfl
    rw [hansEq, hstepEq]
    exact h0

/-- Witness for Mutant T1: owner 1 lends write+see (NO `give`!) on part 5 to person 4;
    person 4 gives HERSELF a permanent `.given` (`hangs = false`) from that lend!
    Core refuses `.backed`; `answerM1` takes it; after owner 1 ends the lend, person 4's
    self-given permanent right STILL STANDS! -/
def lendNoGive4 : Act :=
  { id := .picked (.person 1) 5 20, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 20, 0⟩, kind := .lent, holder := .person 4,
                 payload := .body (.right ⟨5, true, true, false⟩), src := some S5, hangs := true }],
    standsOn := [S5] }

def p4SelfGiveFromLend : Act :=
  let srcL : Id := ⟨.picked (.person 1) 5 20, 0⟩
  { id := .picked (.person 4) 5 21, sender := pers 4, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 4) 5 21, 0⟩, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, true, true, false⟩), src := some srcL, hangs := false }],
    standsOn := [srcL] }

def lAfterLend : Line := lL5.step Table.v5 bL5 lendNoGive4
def lAfterMut1 : Line := stepM1 Table.v5 bL5 lAfterLend p4SelfGiveFromLend
def sAfterEndLend : State := { lAfterMut1.state with ended := lAfterMut1.state.ended ++ [⟨.picked (.person 1) 5 20, 0⟩] }

#guard lAfterLend.verdicts == [.taken, .taken]
#guard lAfterLend.answer Table.v5 bL5 p4SelfGiveFromLend == .judged (.refused .backed)
#guard answerM1 Table.v5 bL5 lAfterLend p4SelfGiveFromLend == .judged .taken
#guard !stands sAfterEndLend.started sAfterEndLend.ended ⟨.picked (.person 1) 5 20, 0⟩
#guard stands sAfterEndLend.started sAfterEndLend.ended ⟨.picked (.person 4) 5 21, 0⟩

/-- Mutant T2 (also checking Fable's unmended by-hand break 2 in Lean):
    a non-owner lends to `.everyone` from a `.given` carrying `give = true`! -/
def isNonOwnerLendToEveryone (s : State) (a : Act) : Bool :=
  a.place.isPart && a.ends.isEmpty && a.sender.who.isPerson &&
  match a.starts, a.standsOn with
  | [st], [i] =>
    st.kind == .lent && st.holder == .everyone && st.hangs && st.src == some i &&
    !s.started.any (fun x => x.id == itemId a.id 0) &&
    stands s.started s.ended i &&
    (match find s.started i with
     | some it =>
       it.kind == .given && it.holder == a.sender.who &&
       (match rightNow s.started it a.place, st.payload with
        | some q, .body (.right r) => q.give && r.within q
        | _, _ => false)
     | none => false)
  | _, _ => false

def answerM2 (t : Table) (base : BaseRecord) (l : Line) (a : Act) : Answer :=
  if isNonOwnerLendToEveryone l.state a then .judged .taken else l.answer t base a

def stepM2 (t : Table) (base : BaseRecord) (l : Line) (a : Act) : Line :=
  match answerM2 t base l a with
  | .judged v =>
    let now := judgingPoint t l.state a
    let root := actRoot a l.state.started (base.at now.base).agents
    { state := if v == .taken then l.state.take (t.idsOf a) now root else l.state,
      record := l.record ++ [⟨t.idsOf a, v, now, root⟩] }
  | _ => l

theorem mutant2_passes (H : nonEscalation) : stmtWith answerM2 stepM2 := by
  intro b l a hnext hdef
  have h0 := H b l a hnext hdef
  by_cases hm : isNonOwnerLendToEveryone l.state a = true
  · have hm' := hm
    unfold isNonOwnerLendToEveryone at hm'
    simp only [Bool.and_eq_true] at hm'
    obtain ⟨⟨⟨hpart, hends⟩, hpers⟩, hmatch⟩ := hm'
    have hendsEq : a.ends = [] := List.isEmpty_iff.mp hends
    cases hst : a.starts with
    | nil => simp [hst] at hmatch
    | cons st rest =>
      cases rest with
      | cons _ _ => simp [hst] at hmatch
      | nil =>
        cases hso : a.standsOn with
        | nil => simp [hst, hso] at hmatch
        | cons i rest2 =>
          cases rest2 with
          | cons _ _ => simp [hst, hso] at hmatch
          | nil =>
            simp only [hst, hso, Bool.and_eq_true, beq_iff_eq] at hmatch
            obtain ⟨⟨⟨⟨⟨⟨hk, hhold⟩, _⟩, hsrc⟩, hfresh⟩, hstnd⟩, hfind⟩ := hmatch
            cases hf : find l.state.started i with
            | none => simp [hf] at hfind
            | some it =>
              simp only [hf, Bool.and_eq_true, beq_iff_eq] at hfind
              obtain ⟨⟨hitk, hithold⟩, hrn⟩ := hfind
              cases hr : rightNow l.state.started it a.place with
              | none => simp [hr] at hrn
              | some q =>
                cases hp : st.payload with
                | names _ _ => simp [hr, hp] at hrn
                | body bb =>
                  cases bb with
                  | right r =>
                    simp only [hr, hp, Bool.and_eq_true] at hrn
                    have hitMem : it ∈ l.state.started := List.mem_of_find?_eq_some hf
                    have hitId : it.id = i := by
                      have hpred := List.find?_some hf
                      simpa [beq_iff_eq] using hpred
                    have hnotFix : a.place ≠ .fixed := by
                      cases hpl : a.place <;> simp [hpl, Place.isPart] at hpart ⊢
                    have hmi : Table.v5.madeIds = true := rfl
                    refine ⟨?_, ?_⟩
                    · intro _
                      refine ⟨?_, ?_, ?_, ?_, ?_⟩
                      · intro hT
                        simp [takesT, Table.idsOf, hmi, madeStarts, hst, hendsEq, hk, isPiece, Table.v3, Table.entry] at hT
                      · intro st' hmem hk'; simp [hst] at hmem; rw [hmem, hk] at hk'; cases hk'
                      · refine ⟨?_, ?_, ?_⟩
                        · intro st' hmem hk'; simp [hst] at hmem; rw [hmem, hk] at hk'; cases hk'
                        · intro st' hmem _ k hpk; simp [hst] at hmem; rw [hmem, hp] at hpk; cases hpk
                        · intro k hsh
                          have hho : handOf it = none := by simp [handOf, hitk]
                          simp only [standsOnHandOf, stood, hso, List.filterMap_cons, List.filterMap_nil,
                            hf, Option.toList_some, List.filter_cons, List.filter_nil] at hsh
                          split at hsh <;> simp [hho] at hsh
                      · intro st' hmem _
                        simp only [hst, List.mem_singleton] at hmem
                        rw [hmem]
                        refine ⟨it, q, r, hitMem, hitId ▸ hsrc, by simp [Item.heldBy, hithold], hitId ▸ hstnd, hr, hp, hrn.2,
                          fun _ _ => hrn.1, fun hgv => by rw [hk] at hgv; cases hgv⟩
                      · intro st' hmem _ hnone; simp [hst] at hmem; rw [hmem, hp] at hnone; cases hnone
                    · intro _ timer now d _ hto
                      have hans : answerM2 Table.v5 b l a = .judged .taken := by simp [answerM2, hm]
                      have hstep : (stepM2 Table.v5 b l a).state =
                          l.state.take (Table.v5.idsOf a) (judgingPoint Table.v5 l.state a)
                            (actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents) := by
                        simp [stepM2, hans]
                      rw [hstep]
                      simp only [State.take, Table.idsOf, hmi, ↓reduceIte, madeStarts, hst,
                        List.map_cons, List.map_nil, beq_false_of_ne hnotFix, Bool.false_eq_true]
                      have hfresh' : (itemId a.id 0) ∉ l.state.started.map (·.id) := by
                        intro hmem'
                        simp only [List.mem_map] at hmem'
                        rcases hmem' with ⟨x, hx, hxid⟩
                        simp only [Bool.not_eq_true', List.any_eq_false, beq_iff_eq] at hfresh
                        exact hfresh x hx hxid
                      rw [timedOut_append_partItem' l.state _ timer now d (by simp [hk]) (by simp [hk])
                        (by simp [hk]) (by simp [hk]) hfresh']
                      exact hto
                  | _ => simp [hr, hp] at hrn
  · have hansEq : answerM2 Table.v5 b l a = l.answer Table.v5 b a := by simp [answerM2, hm]
    have hstepEq : stepM2 Table.v5 b l a = l.step Table.v5 b a := by
      simp only [stepM2, Line.step, hansEq]; rfl
    rw [hansEq, hstepEq]
    exact h0

def giveFull4 : Act :=
  { id := .picked (.person 1) 5 25, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 25, 0⟩, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, true, true, true⟩), src := some S5 }],
    standsOn := [S5] }
def p4LendEveryone : Act :=
  let srcG : Id := ⟨.picked (.person 1) 5 25, 0⟩
  { id := .picked (.person 4) 5 26, sender := pers 4, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 4) 5 26, 0⟩, kind := .lent, holder := .everyone,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some srcG, hangs := true }],
    standsOn := [srcG] }

def lAfterGive4 : Line := lL5.step Table.v5 bL5 giveFull4
#guard lAfterGive4.answer Table.v5 bL5 p4LendEveryone == .judged (.refused .backed)
#guard answerM2 Table.v5 bL5 lAfterGive4 p4LendEveryone == .judged .taken
#guard !maySee lAfterGive4.state (.person 7) (.part 5)
#guard maySee (stepM2 Table.v5 bL5 lAfterGive4 p4LendEveryone).state (.person 7) (.part 5)

end W11_T_NonEscalation

#print axioms W11_T_NonEscalation.mutant1_passes
#print axioms W11_T_NonEscalation.mutant2_passes

/-! ## 12. `D_Owners.aVoiceIsUsedUpByTheActItLetsThrough` — VACUOUS at the base for every policy/person act! -/

namespace W12_D_VoiceBaseVacuous

/-- Replay how many base points `l.record` produces starting from `s0 = { line := .base }`. -/
def replayBaseLen (s : State) (n : Nat) : List Judged → State × Nat
  | [] => (s, n)
  | j :: rest =>
    let s' := if j.verdict == .taken then s.take j.act j.point j.root else s
    let changes := ((match j.act.place with
                     | .policy | .person _ => true
                     | _ => false) || policyOf s' != policyOf s) && (j.verdict == .taken)
    replayBaseLen s' (if changes then n + 1 else n) rest

private theorem replayBaseLen_append (s : State) (n : Nat) (r1 r2 : List Judged) :
    replayBaseLen s n (r1 ++ r2) =
      replayBaseLen (replayBaseLen s n r1).1 (replayBaseLen s n r1).2 r2 := by
  induction r1 generalizing s n with
  | nil => rfl
  | cons j rest ih =>
    simp only [List.cons_append, replayBaseLen]
    exact ih _ _

private theorem replayBaseLen_mono (s : State) (n : Nat) (r : List Judged) :
    n ≤ (replayBaseLen s n r).2 := by
  induction r generalizing s n with
  | nil => exact Nat.le_refl n
  | cons j rest ih =>
    simp only [replayBaseLen]
    by_cases hch : (((match j.act.place with | .policy | .person _ => true | _ => false) ||
        policyOf (if j.verdict == .taken then s.take j.act j.point j.root else s) != policyOf s) &&
        (j.verdict == .taken)) = true
    · simp only [hch, ↓reduceIte]
      exact Nat.le_trans (Nat.le_succ n) (ih _ _)
    · simp only [hch, ↓reduceIte]
      exact ih _ _

/-- Invariant of a `Whole` preserved by every `Whole.step Table.v5`. -/
private def WholeInv (w : Whole) : Prop :=
  replayBaseLen { line := .base } 1 w.base.1.record = (w.base.1.state, w.base.2.length) ∧
  w.base.1.state.line = .base ∧
  (∀ k l, (k, l) ∈ w.lanes → l.state.line = .lane k)

private theorem baseStep_v5 (x : Line × BaseRecord) (a : Act) :
    baseStep Table.v5 x a =
      let a' := { a with stamp := { a.stamp with base := x.2.length - 1 } }
      let l := x.1.step Table.v5 x.2 a'
      let changes := ((match a'.place with | .policy | .person _ => true | _ => false) ||
          policyOf l.state != policyOf x.1.state) &&
        l.record.length == x.1.record.length + 1 && l.record.getLast?.any (·.verdict == .taken)
      (l, if changes then x.2 ++ [policyOf l.state] else x.2) := rfl

private theorem whole_step_inv (w : Whole) (x : Arrival) (ih : WholeInv w) :
    WholeInv (Whole.step Table.v5 w x) := by
  rcases ih with ⟨hrep, hbline, hlline⟩
  cases x with
  | base a =>
    have hlast : ∀ (xs : List Judged) (j : Judged), (xs ++ [j]).getLast? = some j := by
      intro xs j
      induction xs with
      | nil => rfl
      | cons _ rest ih =>
        cases rest with
        | nil => rfl
        | cons _ _ => simpa using ih
    have hne : (w.base.1.record.length == w.base.1.record.length + 1) = false :=
      beq_false_of_ne (Nat.ne_of_lt (Nat.lt_succ_self _))
    simp only [WholeInv, Whole.step, baseStep_v5, Line.step]
    cases w.base.1.answer Table.v5 w.base.2 { a with stamp := { a.stamp with base := w.base.2.length - 1 } } with
    | judged v =>
      simp only [List.length_append, List.length_singleton, hlast, Option.any_some,
        beq_self_eq_true, Bool.and_true]
      refine ⟨?_, ?_, hlline⟩
      · rw [replayBaseLen_append, hrep]
        simp only [replayBaseLen]
        have hpl : (Table.v5.idsOf { a with stamp := { a.stamp with base := w.base.2.length - 1 } }).place = a.place := rfl
        rw [hpl]
        cases v with
        | taken =>
          simp only [beq_self_eq_true, ↓reduceIte, Bool.and_true]
          split <;> (simp; try (split <;> simp))
        | refused why =>
          simp
      · cases v <;> simp [State.take, hbline]
    | again v =>
      simp only [hne, Bool.and_false, Bool.false_and]
      exact ⟨hrep, hbline, hlline⟩
    | used =>
      simp only [hne, Bool.and_false, Bool.false_and]
      exact ⟨hrep, hbline, hlline⟩
  | lane m a =>
    simp only [WholeInv, Whole.step]
    refine ⟨hrep, hbline, ?_⟩
    intro k l hm
    simp only [Store.step, List.mem_map] at hm
    rcases hm with ⟨⟨k', l'⟩, hmem, heq⟩
    have hl' := hlline k' l' hmem
    split at heq
    · cases heq
      simp only [Line.step]
      cases l'.answer Table.v5 _ a with
      | judged v => cases v <;> simp [State.take, hl']
      | again _ => exact hl'
      | used => exact hl'
    · cases heq; exact hl'

private theorem whole_fold_inv (w : Whole) (h : List Arrival) (hw : WholeInv w) :
    WholeInv (h.foldl (Whole.step Table.v5) w) := by
  induction h generalizing w with
  | nil => exact hw
  | cons x rest ih => exact ih _ (whole_step_inv w x hw)

/-- Cleanest invariant: EVERY `(k, l) ∈ w.lanes` has `l.state.line = .lane k`! -/
private theorem whole_base_replay_inv' (ns : List Nat) (h : List Arrival) :
    WholeInv (Whole.run Table.v5 (Whole.empty Table.v5 ns) h) := by
  apply whole_fold_inv
  refine ⟨rfl, rfl, ?_⟩
  intro k l hm
  simp only [Whole.empty, List.mem_map] at hm
  rcases hm with ⟨m, _, heq⟩
  cases heq; rfl

/-- CORE VACUITY THEOREM: After ANY taken act on `.policy` or `.person p` at a reached base `l`,
    `nextActAt Table.v5 b (Line.after b (l.step Table.v5 b a) h) c` is `False`! -/
theorem base_policy_step_vacuous (b : BaseRecord) (l : Line) (a c : Act) (h : List Act)
    (hbase : ReachedBase Table.v5 b l)
    (htak : l.answer Table.v5 b a = .judged .taken)
    (hpl : a.place = .policy ∨ ∃ p, a.place = .person p) :
    ¬ nextActAt Table.v5 b (Line.after b (l.step Table.v5 b a) h) c := by
  rcases hbase with ⟨w, ⟨ns, hist, _, hw⟩, hwb⟩
  have hinv := whole_base_replay_inv' ns hist
  rw [WholeInv, ← hw, hwb] at hinv
  dsimp only at hinv
  rcases hinv with ⟨hrepL, hlineL, _⟩
  let l1 := l.step Table.v5 b a
  have hl1_line : l1.state.line = .base := by
    simp only [l1, Line.step, htak, beq_self_eq_true, ↓reduceIte, State.take, hlineL]
  have hl1_rep : (replayBaseLen { line := .base } 1 l1.record).2 = b.length + 1 := by
    simp only [l1, Line.step, htak]
    rw [replayBaseLen_append, hrepL]
    simp only [replayBaseLen, beq_self_eq_true, Bool.and_true]
    have hmatch : (match (Table.v5.idsOf a).place with | .policy | .person _ => true | _ => false) = true := by
      have hp : (Table.v5.idsOf a).place = a.place := rfl
      rw [hp]
      rcases hpl with h1 | ⟨p, h2⟩
      · simp [h1]
      · simp [h2]
    simp [hmatch]
  -- Step 3: `Line.after b l1 h` preserves `line = .base` and only appends to `record`
  have hafter : ∀ (l0 : Line) (hs : List Act),
      (Line.after b l0 hs).state.line = l0.state.line ∧
      ∃ extra, (Line.after b l0 hs).record = l0.record ++ extra := by
    intro l0 hs
    induction hs generalizing l0 with
    | nil => exact ⟨rfl, [], by simp [Line.after]⟩
    | cons x rest ih =>
      simp only [Line.after, List.foldl_cons]
      have h1 : (l0.step Table.v5 b x).state.line = l0.state.line ∧
          ∃ ex1, (l0.step Table.v5 b x).record = l0.record ++ ex1 := by
        simp only [Line.step]
        cases l0.answer Table.v5 b x with
        | judged v =>
          refine ⟨by cases v <;> simp [State.take], [⟨_, _, _, _⟩], rfl⟩
        | again _ => exact ⟨rfl, [], by simp⟩
        | used => exact ⟨rfl, [], by simp⟩
      rcases h1 with ⟨h1_line, ex1, h1_rec⟩
      rcases ih (l0.step Table.v5 b x) with ⟨hlr, ex2, hrr⟩
      simp only [Line.after] at hlr hrr
      exact ⟨hlr.trans h1_line, ex1 ++ ex2, by rw [hrr, h1_rec, List.append_assoc]⟩
  rcases hafter l1 h with ⟨hfin_line, extra, hfin_rec⟩
  rw [hl1_line] at hfin_line
  -- Step 4: `nextActAt` cannot hold!
  intro hnext
  rcases hnext with ⟨hRB', _⟩ | ⟨hRL', _⟩
  · -- ReachedBase Table.v5 b (Line.after b l1 h): impossible since replayBaseLen gives ≥ b.length + 1!
    rcases hRB' with ⟨w', ⟨ns', hist', _, hw'⟩, hwb'⟩
    have hinv' := whole_base_replay_inv' ns' hist'
    rw [WholeInv, ← hw', hwb'] at hinv'
    dsimp only at hinv'
    have hlen : (replayBaseLen { line := .base } 1 (Line.after b l1 h).record).2 = b.length :=
      congrArg Prod.snd hinv'.1
    rw [hfin_rec, replayBaseLen_append] at hlen
    have hge := replayBaseLen_mono (replayBaseLen { line := .base } 1 l1.record).1
      (replayBaseLen { line := .base } 1 l1.record).2 extra
    omega
  · -- ReachedLane Table.v5 b (Line.after b l1 h): impossible since line = .base ≠ .lane n!
    rcases hRL' with ⟨w', n', ⟨ns', hist', _, hw'⟩, _, hline'⟩
    have hinv' := whole_base_replay_inv' ns' hist'
    rw [WholeInv, ← hw'] at hinv'
    simp only [Store.line] at hline'
    cases hf : List.find? (fun e => e.1 == n') w'.lanes with
    | none => simp [hf] at hline'
    | some p =>
      simp only [hf, Option.map_some, Option.some.injEq] at hline'
      have hm := List.mem_of_find?_eq_some hf
      have hpl' := hinv'.2.2 p.1 p.2 hm
      rw [hline', hfin_line] at hpl'
      cases hpl'

/-- Mutant D4: NEVER ends `usedBy` (leaves voices alive!) on `.policy` or `.person p` acts in the base!
    Violates Law 53 ("a voice is used up by the one act it lets through") — yet STILL satisfies
    `aVoiceIsUsedUpByTheActItLetsThrough`! -/
def takeM (s : State) (a : Act) (now : Stamp) (root : Party := actRoot a s.started) : State :=
  if s.line == .base && (match a.place with | .policy | .person _ => true | _ => false) then
    { s.take a now root with ended := s.ended ++ a.ends }
  else s.take a now root

private theorem takeM_line (s : State) (a : Act) (now : Stamp) (root : Party) :
    (takeM s a now root).line = s.line := by
  by_cases h : (s.line == .base && (match a.place with | .policy | .person _ => true | _ => false)) = true <;>
    simp [takeM, h, State.take]

def stepM (t : Table) (base : BaseRecord) (l : Line) (a : Act) : Line :=
  match l.answer t base a with
  | .judged v =>
    let now := judgingPoint t l.state a
    let root := actRoot a l.state.started (base.at now.base).agents
    { state := if v == .taken then takeM l.state (t.idsOf a) now root else l.state,
      record := l.record ++ [⟨t.idsOf a, v, now, root⟩] }
  | _ => l

def afterM (b : BaseRecord) (l : Line) (h : List Act) : Line :=
  h.foldl (stepM Table.v5 b) l

def stmtWith (stp : Table → BaseRecord → Line → Act → Line) : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a c : Act) (h : List Act), nextActAt Table.v5 b l a →
    l.answer Table.v5 b a = .judged .taken →
    ∀ v ∈ citedVoices a l.state.started,
      (∃ u, v.payload = .names (contentOf (Table.v5.idsOf a)) u) →
      v.id ∈ c.standsOn →
      nextActAt Table.v5 b (h.foldl (stp Table.v5 b) (stp Table.v5 b l a)) c →
      (h.foldl (stp Table.v5 b) (stp Table.v5 b l a)).answer Table.v5 b c ≠ .judged .taken

theorem stmtWith_eq : stmtWith Line.step ↔ aVoiceIsUsedUpByTheActItLetsThrough := Iff.rfl

private theorem stepM_eq_of_lane (b : BaseRecord) (l : Line) (a : Act) (hl : l.state.line ≠ .base) :
    stepM Table.v5 b l a = l.step Table.v5 b a := by
  simp only [stepM, Line.step]
  cases l.answer Table.v5 b a with
  | judged v =>
    cases v <;> simp [takeM, beq_false_of_ne hl]
  | again _ => rfl
  | used => rfl

private theorem foldl_stepM_eq_of_lane (b : BaseRecord) (l : Line) (h : List Act) (hl : l.state.line ≠ .base) :
    h.foldl (stepM Table.v5 b) l = h.foldl (Line.step Table.v5 b) l := by
  induction h generalizing l with
  | nil => rfl
  | cons x rest ih =>
    simp only [List.foldl_cons, stepM_eq_of_lane b l x hl]
    have hl' : (l.step Table.v5 b x).state.line ≠ .base := by
      simp only [Line.step]
      cases l.answer Table.v5 b x with
      | judged v => cases v <;> simp [State.take, hl]
      | again _ => exact hl
      | used => exact hl
    exact ih _ hl'

theorem mutant_passes (H : aVoiceIsUsedUpByTheActItLetsThrough) : stmtWith stepM := by
  intro b l a c h hnext htak v hv hpay hvc hnext2
  -- Case split on whether `l` is a ReachedBase or ReachedLane
  rcases hnext with ⟨hRB, hstamp⟩ | ⟨hRL, hjp⟩
  · -- `l` is a ReachedBase
    by_cases hpl : a.place = .policy ∨ ∃ p, a.place = .person p
    · -- On `.policy` or `.person p`, `stepM` leaves `line = .base` and appends the EXACT SAME record entry!
      -- Wait: `hnext2` says `h.foldl (stepM ...) (stepM ... l a)` is reached at `b`!
      -- Even under `stepM`, `l1.record = (l.step Table.v5 b a).record` and `h.foldl stepM` only appends to `record`
      -- and preserves `line = .base`, so `replayBaseLen` STILL gives `≥ b.length + 1`, contradicting `hnext2`!
      exfalso
      rcases hRB with ⟨w, ⟨ns, hist, _, hw⟩, hwb⟩
      have hinv := whole_base_replay_inv' ns hist
      rw [WholeInv, ← hw, hwb] at hinv
      dsimp only at hinv
      rcases hinv with ⟨hrepL, hlineL, _⟩
      let l1 := stepM Table.v5 b l a
      have hl1_line : l1.state.line = .base := by
        simp only [l1, stepM, htak, beq_self_eq_true, ↓reduceIte, takeM_line, hlineL]
      have hl1_rep : (replayBaseLen { line := .base } 1 l1.record).2 = b.length + 1 := by
        simp only [l1, stepM, htak]
        rw [replayBaseLen_append, hrepL]
        simp only [replayBaseLen, beq_self_eq_true, Bool.and_true]
        have hmatch : (match (Table.v5.idsOf a).place with | .policy | .person _ => true | _ => false) = true := by
          have hp : (Table.v5.idsOf a).place = a.place := rfl
          rw [hp]
          rcases hpl with h1 | ⟨p, h2⟩
          · simp [h1]
          · simp [h2]
        simp [hmatch]
      have hafterM : ∀ (l0 : Line) (hs : List Act),
          (hs.foldl (stepM Table.v5 b) l0).state.line = l0.state.line ∧
          ∃ extra, (hs.foldl (stepM Table.v5 b) l0).record = l0.record ++ extra := by
        intro l0 hs
        induction hs generalizing l0 with
        | nil => exact ⟨rfl, [], by simp⟩
        | cons x rest ih =>
          simp only [List.foldl_cons]
          have h1 : (stepM Table.v5 b l0 x).state.line = l0.state.line ∧
              ∃ ex1, (stepM Table.v5 b l0 x).record = l0.record ++ ex1 := by
            simp only [stepM]
            cases l0.answer Table.v5 b x with
            | judged v' =>
              refine ⟨by cases v' <;> simp [takeM_line], [⟨_, _, _, _⟩], rfl⟩
            | again _ => exact ⟨rfl, [], by simp⟩
            | used => exact ⟨rfl, [], by simp⟩
          rcases h1 with ⟨h1_line, ex1, h1_rec⟩
          rcases ih (stepM Table.v5 b l0 x) with ⟨hlr, ex2, hrr⟩
          exact ⟨hlr.trans h1_line, ex1 ++ ex2, by rw [hrr, h1_rec, List.append_assoc]⟩
      rcases hafterM l1 h with ⟨hfin_line, extra, hfin_rec⟩
      rw [hl1_line] at hfin_line
      rcases hnext2 with ⟨hRB', _⟩ | ⟨hRL', _⟩
      · rcases hRB' with ⟨w', ⟨ns', hist', _, hw'⟩, hwb'⟩
        have hinv' := whole_base_replay_inv' ns' hist'
        rw [WholeInv, ← hw', hwb'] at hinv'
        dsimp only at hinv'
        have hlen : (replayBaseLen { line := .base } 1 (h.foldl (stepM Table.v5 b) l1).record).2 = b.length :=
          congrArg Prod.snd hinv'.1
        rw [hfin_rec, replayBaseLen_append] at hlen
        have hge := replayBaseLen_mono (replayBaseLen { line := .base } 1 l1.record).1
          (replayBaseLen { line := .base } 1 l1.record).2 extra
        omega
      · rcases hRL' with ⟨w', n', ⟨ns', hist', _, hw'⟩, _, hline'⟩
        have hinv' := whole_base_replay_inv' ns' hist'
        rw [WholeInv, ← hw'] at hinv'
        simp only [Store.line] at hline'
        cases hf : List.find? (fun e => e.1 == n') w'.lanes with
        | none => simp [hf] at hline'
        | some p =>
          simp only [hf, Option.map_some, Option.some.injEq] at hline'
          have hpl' := hinv'.2.2 p.1 p.2 (List.mem_of_find?_eq_some hf)
          rw [hline', hfin_line] at hpl'; cases hpl'
    · -- `a` is NOT on `.policy` or `.person p`, so `stepM` equals `Line.step` on `a`!
      have hstepA : stepM Table.v5 b l a = l.step Table.v5 b a := by
        simp only [stepM, Line.step, htak]
        have hnp : (match (Table.v5.idsOf a).place with | .policy | .person _ => true | _ => false) = false := by
          have hp : (Table.v5.idsOf a).place = a.place := rfl
          rw [hp]
          cases hpa : a.place with
          | policy => exact absurd (Or.inl hpa) hpl
          | person p => exact absurd (Or.inr ⟨p, hpa⟩) hpl
          | _ => rfl
        simp [takeM, hnp]
      -- And if ANY act in `h` is a taken `.policy`/`.person` act, same vacuity applies; otherwise `stepM = Line.step`!
      have hfoldOrVac : h.foldl (stepM Table.v5 b) (l.step Table.v5 b a) =
            Line.after b (l.step Table.v5 b a) h ∨
          (replayBaseLen { line := .base } 1 (h.foldl (stepM Table.v5 b) (l.step Table.v5 b a)).record).2 ≥ b.length + 1 := by
        -- Prove by induction on `h` from any `l0` with `l0.state.line = .base` and `replayBaseLen = (l0.state, b.length)`!
        rcases hRB with ⟨w, ⟨ns, hist, _, hw⟩, hwb⟩
        have hinv := whole_base_replay_inv' ns hist
        rw [WholeInv, ← hw, hwb] at hinv
        dsimp only at hinv
        rcases hinv with ⟨hrepL, hlineL, _⟩
        let l1 := l.step Table.v5 b a
        have hl1_rep_ge : b.length ≤ (replayBaseLen { line := .base } 1 l1.record).2 := by
          simp only [l1, Line.step, htak]
          rw [replayBaseLen_append, hrepL]
          exact replayBaseLen_mono _ _ _
        suffices ∀ (l0 : Line) (hs : List Act),
            b.length ≤ (replayBaseLen { line := .base } 1 l0.record).2 →
            (replayBaseLen { line := .base } 1 l0.record).1 = l0.state →
            hs.foldl (stepM Table.v5 b) l0 = hs.foldl (Line.step Table.v5 b) l0 ∨
              b.length + 1 ≤ (replayBaseLen { line := .base } 1 (hs.foldl (stepM Table.v5 b) l0).record).2 by
          -- check `(replayBaseLen ... l1.record).1 = l1.state`
          have hl1_s : (replayBaseLen { line := .base } 1 l1.record).1 = l1.state := by
            simp only [l1, Line.step, htak]
            rw [replayBaseLen_append, hrepL]
            simp [replayBaseLen]
          exact this l1 h hl1_rep_ge hl1_s
        intro l0 hs
        induction hs generalizing l0 with
        | nil => intro _ _; exact Or.inl rfl
        | cons x rest ih =>
          intro hge hs0
          simp only [List.foldl_cons]
          by_cases hx : (l0.answer Table.v5 b x == .judged .taken) &&
              (match x.place with | .policy | .person _ => true | _ => false)
          · right
            simp only [Bool.and_eq_true, beq_iff_eq] at hx
            have hafterM_rec : ∀ (l' : Line) (ks : List Act),
                ∃ ex, (ks.foldl (stepM Table.v5 b) l').record = l'.record ++ ex := by
              intro l' ks
              induction ks generalizing l' with
              | nil => exact ⟨[], by simp⟩
              | cons y ys ihy =>
                simp only [List.foldl_cons]
                have h1 : ∃ ex1, (stepM Table.v5 b l' y).record = l'.record ++ ex1 := by
                  simp only [stepM]
                  cases l'.answer Table.v5 b y with
                  | judged _ => exact ⟨[⟨_, _, _, _⟩], rfl⟩
                  | again _ => exact ⟨[], by simp⟩
                  | used => exact ⟨[], by simp⟩
                rcases h1 with ⟨ex1, h1_rec⟩
                rcases ihy (stepM Table.v5 b l' y) with ⟨ex2, h2⟩
                exact ⟨ex1 ++ ex2, by rw [h2, h1_rec, List.append_assoc]⟩
            rcases hafterM_rec (stepM Table.v5 b l0 x) rest with ⟨ex, hex⟩
            rw [hex, replayBaseLen_append]
            have hstepx : (replayBaseLen { line := .base } 1 (stepM Table.v5 b l0 x).record).2 =
                (replayBaseLen { line := .base } 1 l0.record).2 + 1 := by
              simp only [stepM, hx.1]
              rw [replayBaseLen_append]
              simp only [replayBaseLen, beq_self_eq_true, Bool.and_true]
              have hp : (Table.v5.idsOf x).place = x.place := rfl
              rw [hp, hx.2]; simp
            have hm := replayBaseLen_mono (replayBaseLen { line := .base } 1 (stepM Table.v5 b l0 x).record).1
              (replayBaseLen { line := .base } 1 (stepM Table.v5 b l0 x).record).2 ex
            omega
          · have hstx : stepM Table.v5 b l0 x = l0.step Table.v5 b x := by
              simp only [stepM, Line.step]
              cases hax : l0.answer Table.v5 b x with
              | judged v' =>
                cases v' with
                | taken =>
                  have hnp : (match (Table.v5.idsOf x).place with | .policy | .person _ => true | _ => false) = false := by
                    have hp : (Table.v5.idsOf x).place = x.place := rfl
                    rw [hp]
                    simp only [hax, beq_self_eq_true, Bool.true_and, Bool.not_eq_true] at hx
                    exact hx
                  simp [takeM, hnp]
                | refused _ => simp
              | again _ => rfl
              | used => rfl
            rw [hstx]
            have hge' : b.length ≤ (replayBaseLen { line := .base } 1 (l0.step Table.v5 b x).record).2 := by
              simp only [Line.step]
              cases l0.answer Table.v5 b x with
              | judged _ =>
                rw [replayBaseLen_append]
                exact Nat.le_trans hge (replayBaseLen_mono _ _ _)
              | again _ => exact hge
              | used => exact hge
            have hs0' : (replayBaseLen { line := .base } 1 (l0.step Table.v5 b x).record).1 = (l0.step Table.v5 b x).state := by
              simp only [Line.step]
              cases l0.answer Table.v5 b x with
              | judged v' =>
                rw [replayBaseLen_append]
                simp only [replayBaseLen, hs0]
                cases v' with
                | taken =>
                  simp only [beq_self_eq_true, ↓reduceIte]
                  rw [hs0]
                | refused _ => simp [hs0]
              | again _ => exact hs0
              | used => exact hs0
            exact ih (l0.step Table.v5 b x) hge' hs0'
      rw [hstepA] at hnext2 ⊢
      rcases hfoldOrVac with heq | hbig
      · rw [heq] at hnext2 ⊢
        exact H b l a c h (Or.inl ⟨hRB, hstamp⟩) htak v hv hpay hvc hnext2
      · exfalso
        -- Same contradiction with `hnext2`!
        rcases hRB with ⟨w, ⟨ns, hist, _, hw⟩, hwb⟩
        have hinv := whole_base_replay_inv' ns hist
        rw [WholeInv, ← hw, hwb] at hinv
        dsimp only at hinv
        have hlineL := hinv.2.1
        have hl1_line : (l.step Table.v5 b a).state.line = .base := by
          simp [Line.step, htak, State.take, hlineL]
        have hfin_line : (h.foldl (stepM Table.v5 b) (l.step Table.v5 b a)).state.line = .base := by
          suffices ∀ (l0 : Line) (hs : List Act), (hs.foldl (stepM Table.v5 b) l0).state.line = l0.state.line from
            (this _ h).trans hl1_line
          intro l0 hs
          induction hs generalizing l0 with
          | nil => rfl
          | cons y ys ih =>
            simp only [List.foldl_cons]
            rw [ih]
            simp only [stepM]
            cases l0.answer Table.v5 b y with
            | judged v' => cases v' <;> simp [takeM_line]
            | again _ => rfl
            | used => rfl
        rcases hnext2 with ⟨hRB', _⟩ | ⟨hRL', _⟩
        · rcases hRB' with ⟨w', ⟨ns', hist', _, hw'⟩, hwb'⟩
          have hinv' := whole_base_replay_inv' ns' hist'
          rw [WholeInv, ← hw', hwb'] at hinv'
          dsimp only at hinv'
          have hlen : (replayBaseLen { line := .base } 1 (h.foldl (stepM Table.v5 b) (l.step Table.v5 b a)).record).2 = b.length :=
            congrArg Prod.snd hinv'.1
          omega
        · rcases hRL' with ⟨w', n', ⟨ns', hist', _, hw'⟩, _, hline'⟩
          have hinv' := whole_base_replay_inv' ns' hist'
          rw [WholeInv, ← hw'] at hinv'
          simp only [Store.line] at hline'
          cases hf : List.find? (fun e => e.1 == n') w'.lanes with
          | none => simp [hf] at hline'
          | some p =>
            simp only [hf, Option.map_some, Option.some.injEq] at hline'
            have hpl' := hinv'.2.2 p.1 p.2 (List.mem_of_find?_eq_some hf)
            rw [hline', hfin_line] at hpl'; cases hpl'
  · -- `l` is a ReachedLane -> `l.state.line = .lane n ≠ .base`, so `stepM = Line.step` everywhere!
    rcases hRL with ⟨w, n, ⟨ns, hist, _, hw⟩, _, hline⟩
    have hinv := whole_base_replay_inv' ns hist
    rw [WholeInv, ← hw] at hinv
    have hneBase : l.state.line ≠ .base := by
      simp only [Store.line] at hline
      cases hf : List.find? (fun e => e.1 == n) w.lanes with
      | none => simp [hf] at hline
      | some p =>
        simp only [hf, Option.map_some, Option.some.injEq] at hline
        have hpl' := hinv.2.2 p.1 p.2 (List.mem_of_find?_eq_some hf)
        rw [hline] at hpl'; rw [hpl']; intro hc; cases hc
    have h1 := stepM_eq_of_lane b l a hneBase
    have hneBase2 : (l.step Table.v5 b a).state.line ≠ .base := by
      simp [Line.step, htak, State.take, hneBase]
    have h2 := foldl_stepM_eq_of_lane b (l.step Table.v5 b a) h hneBase2
    rw [h1, h2] at hnext2 ⊢
    exact H b l a c h (Or.inr ⟨⟨w, n, ⟨ns, hist, ‹_›, hw⟩, ‹_›, hline⟩, hjp⟩) htak v hv hpay hvc hnext2

/-- Witness for Mutant D4: in `runBase` with `stepM`, ONE voice (`voiceFor7`) lets owner 1 add
    sign-in way 7 TWICE (under picks 4 and 44)! Core refuses the second `.live`; `stepM` takes BOTH! -/
def baseStepM (t : Table) (x : Line × BaseRecord) (a : Act) : Line × BaseRecord :=
  let a' := { a with stamp := { a.stamp with base := x.2.length - 1 } }
  let l := stepM t x.2 x.1 a'
  let changes := ((match a'.place with | .policy | .person _ => true | _ => false) ||
      policyOf l.state != policyOf x.1.state) &&
    l.record.length == x.1.record.length + 1 && l.record.getLast?.any (·.verdict == .taken)
  (l, if changes then x.2 ++ [policyOf l.state] else x.2)

def way7Again : Act :=
  { way7 [⟨p1 3, 0⟩] with id := p1 44, sender := pers 1 }

def bHist : List Act := [firstKey1, seated1, voiceFor7, way7 [⟨p1 3, 0⟩], door 1 5, way7Again]

#guard (bHist.foldl (baseStep Table.v5) (⟨{ line := .base }, []⟩, [policyOf { line := .base }])).1.verdicts ==
  [.taken, .taken, .taken, .taken, .taken, .refused .live]
#guard (bHist.foldl (baseStepM Table.v5) (⟨{ line := .base }, []⟩, [policyOf { line := .base }])).1.verdicts ==
  [.taken, .taken, .taken, .taken, .taken, .taken]

end W12_D_VoiceBaseVacuous

#print axioms W12_D_VoiceBaseVacuous.base_policy_step_vacuous
#print axioms W12_D_VoiceBaseVacuous.mutant_passes

/-! ## 13. `D_Owners.onlyTheMakingOfALaneIsJudgedByThePolicy` — omits `maxLends`, `lanesPace`, `distances` -/

namespace W13_D_PolicyFixed

def judgeM (t : Table) (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  let pol := base.at (judgingPoint t s a).base
  if a.place == .fixed && a.starts.any (·.kind == .here) && pol.lanesPace == some 0 then
    .refused .code
  else judge t base s a

def stmtWith (J : Table → BaseRecord → State → Act → Verdict) : Prop :=
  (∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    J Table.v5 b l.state a = .refused .policy →
    unmade l.state.started l.state.line = true ∧ ∃ st ∈ a.starts, st.kind = .lane) ∧
  (∀ (base base' : BaseRecord) (s : State) (a : Act),
    a.place = .fixed → ¬ (unmade s.started s.line = true ∧ ∃ st ∈ a.starts, st.kind = .lane) →
    (∀ n, ∃ c g l, base'.at n =
      { base.at n with cap := c, globalRules := g, lanesByRight := l }) →
    J Table.v5 base' s a = J Table.v5 base s a)

theorem stmtWith_eq : stmtWith judge ↔ onlyTheMakingOfALaneIsJudgedByThePolicy := Iff.rfl

theorem mutant_passes (H : onlyTheMakingOfALaneIsJudgedByThePolicy) : stmtWith judgeM := by
  refine ⟨?_, ?_⟩
  · intro b l a hnext href
    dsimp only [judgeM] at href
    split at href
    · cases href
    · exact H.1 b l a hnext href
  · intro base base' s a hfix hnotmk hpol
    have hcore := H.2 base base' s a hfix hnotmk hpol
    rcases hpol (judgingPoint Table.v5 s a).base with ⟨c, g, l', hlp⟩
    have hpace : (base'.at (judgingPoint Table.v5 s a).base).lanesPace =
        (base.at (judgingPoint Table.v5 s a).base).lanesPace := by rw [hlp]
    dsimp only [judgeM]
    rw [hpace, hcore]

def here1 : Act :=
  { id := .picked (.person 1) 5 70, sender := pers 1, place := .fixed, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 70, 0⟩, kind := .here, holder := .person 1,
                 payload := .body .none }],
    standsOn := [S5] }
def bPace0 : BaseRecord := bL5.map (fun p => { p with lanesPace := some 0 })

#guard judge Table.v5 bPace0 lL5.state here1 == .taken
#guard judgeM Table.v5 bL5 lL5.state here1 == .taken
#guard judgeM Table.v5 bPace0 lL5.state here1 == .refused .code

end W13_D_PolicyFixed

#print axioms W13_D_PolicyFixed.mutant_passes

/-! ## 14. `D_Owners.whatOnlyTakesAwayIsAtLevelZero` — never mentions `judge` or `refuser` (Law 20) -/

namespace W14_D_LevelZeroNoJudge

def judgeM (t : Table) (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  if openFor t s == .closed && a.starts.any (·.kind == .voice) then .refused .close
  else judge t base s a

-- `whatOnlyTakesAwayIsAtLevelZero` does not even mention `judge` or `refuser`!
theorem mutant_passes (H : whatOnlyTakesAwayIsAtLevelZero) : whatOnlyTakesAwayIsAtLevelZero := H

def closeAct : Act :=
  { id := .picked (.person 1) 5 71, sender := pers 1, place := .fixed, stamp := { base := 4 },
    ends := [L5], standsOn := [⟨.picked (.person 1) 5 72, 0⟩] }
def voiceClose : Act :=
  { id := .picked (.person 1) 5 72, sender := pers 1, place := .fixed, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 72, 0⟩, kind := .voice, holder := .person 1,
                 payload := .names (contentOf closeAct) (some OS5), src := some S5, hangs := true }],
    standsOn := [S5] }
def lClosed : Line := [voiceClose, closeAct].foldl (Line.step Table.v5 bL5) lL5
def voiceInClosed : Act :=
  { id := .picked (.person 1) 5 73, sender := pers 1, place := .fixed, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 73, 0⟩, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (wr5 (pers 1) 99 S5)) (some OS5),
                 src := some S5, hangs := true }],
    standsOn := [S5] }

#guard lClosed.verdicts == [.taken, .taken, .taken]
#guard openOf lClosed.state == .closed
#guard judge Table.v5 bL5 lClosed.state voiceInClosed == .taken
#guard judgeM Table.v5 bL5 lClosed.state voiceInClosed == .refused .close

end W14_D_LevelZeroNoJudge

#print axioms W14_D_LevelZeroNoJudge.mutant_passes

/-! ## 15. `D_Owners.whatAClosedLaneTakes` — lets an owner end a `.row`/`.rule`/`.limit` in a closed lane -/

namespace W15_D_ClosedEndsRow

def endsOnlyRows (s : State) (a : Act) : Bool :=
  a.starts.isEmpty && !a.ends.isEmpty &&
  a.ends.all (fun e => (find s.started e).any (fun it => it.kind == .row))

def judgeM (t : Table) (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  if openOf s == .closed && endsOnlyRows s a then .taken else judge t base s a

def stmtWith (J : Table → BaseRecord → State → Act → Verdict) : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    openOf l.state = .closed → J Table.v5 b l.state a = .taken →
    (∀ st ∈ a.starts, st.kind = .challenge ∨ st.kind = .here ∨ st.kind = .voice ∨
      st.kind = .narrowing ∨
      (st.kind = .ownerState ∧
        (isRemovalBySilence l.state (judgingPoint Table.v5 l.state a) a ∨
          timerOnShape l.state.started (contentOf a) = true))) ∧
    (∀ e ∈ a.ends, ∀ it, find l.state.started e = some it →
      it.kind ≠ .lane ∧
      (it.kind = .ownership → isRemovalBySilence l.state (judgingPoint Table.v5 l.state a) a))

theorem stmtWith_eq : stmtWith judge ↔ whatAClosedLaneTakes := Iff.rfl

theorem mutant_passes (H : whatAClosedLaneTakes) : stmtWith judgeM := by
  intro b l a hnext hcl htak
  unfold judgeM at htak
  by_cases hm : (openOf l.state == .closed && endsOnlyRows l.state a) = true
  · simp only [Bool.and_eq_true, endsOnlyRows, List.all_eq_true] at hm
    obtain ⟨_, ⟨⟨hempty, _⟩, hall⟩⟩ := hm
    have hsNil : a.starts = [] := List.isEmpty_iff.mp hempty
    refine ⟨fun st hmem => by simp [hsNil] at hmem, ?_⟩
    intro e he it hfind
    have h1 := hall e he
    simp only [hfind, Option.any_some, beq_iff_eq] at h1
    exact ⟨(by rw [h1]; intro hc; cases hc), fun hown => by rw [h1] at hown; cases hown⟩
  · simp only [hm] at htak
    exact H b l a hnext hcl htak

def rowBeforeClose : Act := { wr5 (pers 1) 74 S5 with stamp := { base := 4 } }
def lClosedWithRow : Line :=
  [rowBeforeClose, W14_D_LevelZeroNoJudge.voiceClose, W14_D_LevelZeroNoJudge.closeAct].foldl
    (Line.step Table.v5 bL5) lL5
def endRowAct : Act :=
  { id := .picked (.person 1) 5 75, sender := pers 1, place := .part 5, stamp := { base := 4 },
    ends := [⟨.picked (.person 1) 5 74, 0⟩], standsOn := [S5] }

#guard lClosedWithRow.verdicts == [.taken, .taken, .taken, .taken]
#guard judge Table.v5 bL5 lClosedWithRow.state endRowAct == .refused .backed
#guard judgeM Table.v5 bL5 lClosedWithRow.state endRowAct == .taken

end W15_D_ClosedEndsRow

#print axioms W15_D_ClosedEndsRow.mutant_passes

/-! ## 17. Deploy lock window (`herVoiceIsTakenBack`, `anIAmHereIsTakenWhileSheOwns`,
                               `anOwnerActIsJudgedByTheStateItLeaves`) -/

namespace W17_D_DeployLockWindow

/-- Mutant judge: refuses ANY fixed-path act carrying `deploy = true` once the base already has
    an owner state (refusing the first owner's voice take-back, "I am here", and owner act
    during the deploy lock window before the first sign-in way lands!). -/
def judgeM (t : Table) (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  if a.sender.deploy && a.place == .fixed && (ownerState s.started).isSome then .refused .backed
  else judge t base s a

theorem herVoiceIsTakenBack_mutant (H : herVoiceIsTakenBack) :
    ∀ (b : BaseRecord) (l : Line) (p : Nat) (v : Item) (a : Act) (x : Id) (os : OwnerState),
      nextActAt Table.v5 b l a →
      ownerState l.state.started = some (x, os) → os.voiceTakenBack = true →
      find l.state.started v.id = some v → v.kind = .voice → v.place = .fixed →
      v.holder = .person p → stands l.state.started l.state.ended v.id = true →
      a.sender.who = .person p → a.place = .fixed → a.cause = none →
      a.starts = [] → a.ends = [v.id] → a.standsOn = [] →
      a.sender.deploy = false → a.sender.verifier ∈ (policyFor b l.state a).ways →
      (signaturesOn Table.v5 l.state = true →
        ∃ k, a.sender.key = some k ∧ (p, k) ∈ (policyFor b l.state a).keys) →
      judgeM Table.v5 b l.state a = .taken := by
  intro b l p v a x os hnext hos hvtb hf hvk hvpl hvh hst hwho hpl hc hstarts hends hso hdep hway hsig
  simp only [judgeM, hdep, Bool.false_and, Bool.false_eq_true, ↓reduceIte]
  exact H b l p v a x os hnext hos hvtb hf hvk hvpl hvh hst hwho hpl hc hstarts hends hso hdep hway hsig

theorem anIAmHere_mutant (H : anIAmHereIsTakenWhileSheOwns) :
    ∀ (b : BaseRecord) (l : Line) (p : Nat) (o : Item) (a : Act) (i : Id),
      nextActAt Table.v5 b l a → unmade l.state.started = false →
      find l.state.started o.id = some o → o.kind = .ownership → o.holder = .person p →
      stands l.state.started l.state.ended o.id = true →
      (∀ it ∈ l.state.started, it.id ≠ itemId a.id 0) →
      a.sender.who = .person p → a.place = .fixed → a.cause = none →
      a.starts = [{ id := i, kind := .here, holder := .person p, payload := .body .none }] →
      a.ends = [] → a.standsOn = [o.id] →
      a.sender.deploy = false → a.sender.verifier ∈ (policyFor b l.state a).ways →
      (signaturesOn Table.v5 l.state = true →
        ∃ k, a.sender.key = some k ∧ (p, k) ∈ (policyFor b l.state a).keys) →
      judgeM Table.v5 b l.state a = .taken := by
  intro b l p o a i hnext hunm hf hok hoh hst hfresh hwho hpl hc hstarts hends hso hdep hway hsig
  simp only [judgeM, hdep, Bool.false_and, Bool.false_eq_true, ↓reduceIte]
  exact H b l p o a i hnext hunm hf hok hoh hst hfresh hwho hpl hc hstarts hends hso hdep hway hsig

theorem anOwnerAct_mutant (H : anOwnerActIsJudgedByTheStateItLeaves) :
    (∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
      judgeM Table.v5 b l.state a = .taken →
      ∀ os' ∈ statesOf a, os'.meetsLaws17And18 = true) ∧
    ∀ (b : BaseRecord) (l : Line) (a : Act) (x : Id) (os os' : OwnerState),
      nextActAt Table.v5 b l a →
      ownerState l.state.started = some (x, os) → openOf l.state ≠ .closed →
      a.starts.length + a.ends.length + a.standsOn.length ≤ Table.v5.code.maxAct →
      anOwnerActAsSaid l.state a x os' → votedAsSaid b l.state a x os →
      os.family.wins (votersOf a l.state.started) = true →
      os'.meetsLaws17And18 = true →
      (∀ st ∈ a.starts, st.kind = .ownership →
        ∃ p, st.holder = .person p ∧ p ∈ (policyFor b l.state a).signedIn ∧
          ((inBase Table.v5 l.state.started = true ∨ os'.signatures = true) →
            ∃ k, (p, k) ∈ (policyFor b l.state a).keys)) →
      judgeM Table.v5 b l.state a = .taken := by
  refine ⟨?_, ?_⟩
  · intro b l a hnext htak os' hos'
    unfold judgeM at htak
    split at htak
    · cases htak
    · exact H.1 b l a hnext htak os' hos'
  · intro b l a x os os' hnext hos hop hmax hoa hvas hwin hlaw hown
    have hdep : a.sender.deploy = false := hvas.2.2.2.1
    simp only [judgeM, hdep, Bool.false_and, Bool.false_eq_true, ↓reduceIte]
    exact H.2 b l a x os os' hnext hos hop hmax hoa hvas hwin hlaw hown

/-- Witness: in the reached base after `[firstKey1, seated1, voiceFor7]` (deploy lock open,
    zero sign-in ways!), the frozen core takes ALL THREE of person 1's acts (voice take-back,
    "I am here", and an owner act switching timer on), while `judgeM` refuses all three! -/
def wDeploy : Whole :=
  Whole.run Table.v5 (Whole.empty Table.v5 []) [.base firstKey1, .base seated1, .base voiceFor7]
def bDep : BaseRecord := wDeploy.base.2
def lDep : Line := wDeploy.base.1

def takeBackDep : Act :=
  { id := p1 10, sender := atDeploy (some 11), place := .fixed, stamp := { base := bDep.length - 1 },
    ends := [⟨p1 3, 0⟩] }
def hereDep : Act :=
  { id := p1 11, sender := atDeploy (some 11), place := .fixed, stamp := { base := bDep.length - 1 },
    starts := [{ id := ⟨p1 11, 0⟩, kind := .here, holder := .person 1, payload := .body .none }],
    standsOn := [seat1] }
def oaDep (vs : List Id) : Act :=
  { id := p1 13, sender := atDeploy (some 11), place := .fixed, stamp := { base := bDep.length - 1 },
    starts := [{ id := ⟨p1 13, 0⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨seat1, 1, 1⟩], T := 1, timer := some 10, signatures := true }),
                 slot := some (0, 0), replaces := some state1 }],
    standsOn := state1 :: vs }
def voiceOADep : Act :=
  { id := p1 12, sender := atDeploy (some 11), place := .fixed, stamp := { base := bDep.length - 1 },
    starts := [{ id := ⟨p1 12, 0⟩, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (oaDep [])) (some state1), src := some seat1, hangs := true }],
    standsOn := [seat1] }
def lDepV : Line := lDep.step Table.v5 bDep voiceOADep

#guard lDep.verdicts == [.taken, .taken, .taken]
#guard (bDep.at (bDep.length - 1)).ways.isEmpty
#guard judge Table.v5 bDep lDep.state takeBackDep == .taken
#guard judgeM Table.v5 bDep lDep.state takeBackDep == .refused .backed
#guard judge Table.v5 bDep lDep.state hereDep == .taken
#guard judgeM Table.v5 bDep lDep.state hereDep == .refused .backed
#guard judge Table.v5 bDep lDepV.state (oaDep [⟨p1 12, 0⟩]) == .taken
#guard judgeM Table.v5 bDep lDepV.state (oaDep [⟨p1 12, 0⟩]) == .refused .backed

end W17_D_DeployLockWindow

#print axioms W17_D_DeployLockWindow.herVoiceIsTakenBack_mutant
#print axioms W17_D_DeployLockWindow.anIAmHere_mutant
#print axioms W17_D_DeployLockWindow.anOwnerAct_mutant

/-! ## 18. `D_Owners.aClosedLaneStaysReadable` — only checks `seenBy` (persons), omits agents' `seenByParty` -/

namespace W18_D_ClosedAgentRead

def seenByPartyM (l : Line) (who : Party) : Seen :=
  if openOf l.state == .closed && !who.isPerson then
    { rows := [], receipts := (l.seenByParty who).receipts }
  else l.seenByParty who

-- `aClosedLaneStaysReadable` reads `Line.seenBy` only and never mentions `Line.seenByParty`!
theorem mutant_passes (H : aClosedLaneStaysReadable) : aClosedLaneStaysReadable := H

def lendSeeAg : Act :=
  { id := .picked (.person 1) 5 90, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 90, 0⟩, kind := .lent, holder := .agent ⟨4, 9⟩,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some S5, hangs := true }],
    standsOn := [S5] }
def rowForAg : Act := { wr5 (pers 1) 91 S5 with stamp := { base := 4 } }
def lBeforeClose : Line :=
  [lendSeeAg, rowForAg, W14_D_LevelZeroNoJudge.voiceClose].foldl (Line.step Table.v5 bL5) lL5
def lAfterClose : Line := lBeforeClose.step Table.v5 bL5 W14_D_LevelZeroNoJudge.closeAct

#guard lAfterClose.verdicts == List.replicate 5 .taken
#guard (lBeforeClose.seenByParty (.agent ⟨4, 9⟩)).rows.length == 1
#guard (lAfterClose.seenByParty (.agent ⟨4, 9⟩)).rows.length == 1
#guard (seenByPartyM lBeforeClose (.agent ⟨4, 9⟩)).rows.length == 1
#guard (seenByPartyM lAfterClose (.agent ⟨4, 9⟩)).rows.isEmpty

end W18_D_ClosedAgentRead

#print axioms W18_D_ClosedAgentRead.mutant_passes

end Neon4WeakTD
```

### `proofs/.lake/scratch/neon-4/WeakExtra.lean`

```lean
import Machine.Laws.F_Identity
import Machine.Laws.H_Reactions
import Machine.Laws.B_Judging
import Machine.Reached

/-!
# Run 5, stage 4 (neon-4): Additional weak-statement breaks in F, H, B — all checked in Lean

- W19: `F_Identity.aRevokedKeyStopsWorkingWithinTheDoorsLag` — omits `onKeys` acts (`a.place = .person p`),
       so a mutant judge accepting a revoked key on key-management acts passes the statement (Law 32).
- W20: `H_Reactions.oneCountAppliesToEveryParty` — `lawRoots` accepts any lend in `stood`, even an
       unrelated lend on another part (`part 6`) never used as `st.src` on `part 5`, so a machine
       that bypasses Owner 1's limit on part 5 and drains Person 4's part-5 limit passes the statement
       (Laws 43, 44).
- W21: `B_Judging.aTakenWriteIsWithinTheLimitInForce` — `countedTo` copies `actRoot`'s `.head?` bug
       across parts, letting Owner 1 bypass her part-5 limit and drain Person 4's part-5 limit via
       an unrelated part-6 lend placed first in `standsOn` (Laws 43, 44).
-/

namespace Neon4WeakExtra

open Machine Machine.Laws Machine.ReachedExamples

/-! ## 19. `F_Identity.aRevokedKeyStopsWorkingWithinTheDoorsLag` — omits `onKeys` acts (Law 32) -/

namespace W19_F_RevokedKeyOnKeys

/-- Mutant judge: on an `onKeys` act (`a.place = .person p`), accepts a REVOKED key `k`
    (ignoring key revocation on key-management acts, violating Law 32:
    "for every act on a person's keys, her first key apart ... a key revoked in the base
    stops working in every lane")! -/
def isRevokedAddKey (s : State) (a : Act) : Bool :=
  match a.place, a.sender.who, a.sender.key with
  | .person p, .person q, some k =>
    p == q &&
    (match a.starts with
     | [st] => st.kind == .key && st.holder == .person p && a.ends.isEmpty
     | _ => false) &&
    s.started.any (fun it => it.kind == .key && it.holder == .person p &&
      numOf it == some k && s.ended.contains it.id)
  | _, _, _ => false

def judgeM (t : Table) (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  if isRevokedAddKey s a then .taken else judge t base s a

def stmtWith (J : Table → BaseRecord → State → Act → Verdict) : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (p k n : Nat) (d : Door), nextActAt Table.v5 b l a →
    (∀ m, n ≤ m → (p, k) ∉ (b.at m).keys) →
    b.length - 1 ≤ a.stamp.base + d.lag →
    n + d.lag ≤ b.length - 1 →
    a.sender.who = .person p → a.sender.key = some k →
    a.place = .fixed → signaturesAreOnAt l.state = true →
    J Table.v5 b l.state a ≠ .taken

theorem stmtWith_eq : stmtWith judge ↔ aRevokedKeyStopsWorkingWithinTheDoorsLag := Iff.rfl

theorem mutant_passes (H : aRevokedKeyStopsWorkingWithinTheDoorsLag) : stmtWith judgeM := by
  intro b l a p k n d hnext hrev hlag1 hlag2 hwho hkey hfix hsig
  have hnot : isRevokedAddKey l.state a = false := by
    simp [isRevokedAddKey, hfix]
  simp only [judgeM, hnot, Bool.false_eq_true, ↓reduceIte]
  exact H b l a p k n d hnext hrev hlag1 hlag2 hwho hkey hfix hsig

/-- Witness at a reached base: person 1 has key 11 (from `firstKey1`), adds key 22 signed with 11,
    revokes key 11 signed with 22 (base point advances past `d.lag = 0`!), then sends `addKey33WithRevoked11`
    on `.person 1` signed with REVOKED key 11. Core refuses `.backed`; `judgeM` takes it! -/
def addKey22 : Act :=
  { id := p1 50, sender := { who := .person 1, verifier := 7, key := some 11 }, place := .person 1,
    stamp := { base := 4 },
    starts := [{ id := ⟨p1 50, 0⟩, kind := .key, holder := .person 1, payload := .body (.num 22) }] }

def revokeKey11 : Act :=
  { id := p1 51, sender := { who := .person 1, verifier := 7, key := some 22 }, place := .person 1,
    stamp := { base := 5 },
    ends := [⟨p1 1, 0⟩] }

def wRev : Whole :=
  Whole.run Table.v5 (Whole.empty Table.v5 []) (firstActs ++ [.base addKey22, .base revokeKey11])
def bRev : BaseRecord := wRev.base.2
def lRev : Line := wRev.base.1

def addKey33WithRevoked11 : Act :=
  { id := p1 52, sender := { who := .person 1, verifier := 7, key := some 11 }, place := .person 1,
    stamp := { base := bRev.length - 1 },
    starts := [{ id := ⟨p1 52, 0⟩, kind := .key, holder := .person 1, payload := .body (.num 33) }] }

#guard Whole.pointsExist Table.v5 (Whole.empty Table.v5 []) (firstActs ++ [.base addKey22, .base revokeKey11])
#guard lRev.verdicts == List.replicate 8 .taken
#guard !((bRev.at (bRev.length - 1)).keys.contains (1, 11))
#guard judge Table.v5 bRev lRev.state addKey33WithRevoked11 == .refused .backed
#guard judgeM Table.v5 bRev lRev.state addKey33WithRevoked11 == .taken

end W19_F_RevokedKeyOnKeys

#print axioms W19_F_RevokedKeyOnKeys.mutant_passes

/-! ## Shared cross-part drain witness (for W20 and W21) -/

def S5 : Id := ⟨.picked (.person 1) 5 10, 1⟩
def mkLane5 : Act := mk5 (pers 1) 10 1 4

-- Owner 1 gives person 4 write+give on part 6 (so person 4 lends part 6 to reaction 3);
-- Owner 1 gives person 4 write on part 5;
-- Owner 1 lends write on part 5 to reaction 3;
-- Owner 1 writes a trigger row in part 5 (also using up Owner 1's own limit of 1 on part 5!);
-- Owner 1 sets limit = 1 on part 5.
def giveP4_p6 : Act :=
  { id := .picked (.person 1) 5 20, sender := pers 1, place := .part 6, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 20, 0⟩, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨6, false, true, true⟩), src := some S5 }],
    standsOn := [S5] }
def idGiveP4_p6 : Id := ⟨.picked (.person 1) 5 20, 0⟩

def lendP4ToRx_p6 : Act :=
  { id := .picked (.person 4) 5 21, sender := pers 4, place := .part 6, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 4) 5 21, 0⟩, kind := .lent, holder := .reaction 3,
                 payload := .body (.right ⟨6, false, true, false⟩), src := some idGiveP4_p6, hangs := true }],
    standsOn := [idGiveP4_p6] }
def idLendP4ToRx_p6 : Id := ⟨.picked (.person 4) 5 21, 0⟩

def giveP4_p5 : Act :=
  { id := .picked (.person 1) 5 22, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 22, 0⟩, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some S5 }],
    standsOn := [S5] }
def idGiveP4_p5 : Id := ⟨.picked (.person 1) 5 22, 0⟩

def lendP1ToRx_p5 : Act :=
  { id := .picked (.person 1) 5 23, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 23, 0⟩, kind := .lent, holder := .reaction 3,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some S5, hangs := true }],
    standsOn := [S5] }
def idLendP1ToRx_p5 : Id := ⟨.picked (.person 1) 5 23, 0⟩

def trigRow_p5 : Act :=
  { id := .picked (.person 1) 5 24, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 24, 0⟩, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some S5 }],
    standsOn := [S5] }
def idTrig : ActId := .picked (.person 1) 5 24

def lim1_p5 : Act :=
  { id := .picked (.person 1) 5 25, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 25, 0⟩, kind := .limit, holder := .person 1,
                 payload := .body (.num 1), slot := some (0, 0) }],
    standsOn := [S5] }

def hSetup : List Arrival :=
  firstActs ++ [.lane 5 mkLane5, .lane 5 giveP4_p6, .lane 5 lendP4ToRx_p6,
                .lane 5 giveP4_p5, .lane 5 lendP1ToRx_p5, .lane 5 trigRow_p5, .lane 5 lim1_p5]
def wSetup : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) hSetup
def bSetup : BaseRecord := wSetup.base.2
def lSetup : Line := (wSetup.lanes.line 5).getD ⟨{}, []⟩

-- Reaction 3 writes a row into part 5 from Owner 1's part-5 lend (`idLendP1ToRx_p5`),
-- putting Person 4's unrelated part-6 lend (`idLendP4ToRx_p6`) FIRST in `standsOn` vs LAST in `standsOn`.
def rxWriteP4First : Act :=
  let i : ActId := .caused (.reaction 3) idTrig
  { id := i, sender := { who := .reaction 3 }, place := .part 5, stamp := { base := 4 },
    cause := some ⟨idTrig, some (.part 5), 1⟩,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .reaction 3,
                 payload := .body (.row (.value 2)), slot := some (1, 2), src := some idLendP1ToRx_p5 }],
    standsOn := [idLendP4ToRx_p6, idLendP1ToRx_p5] }

def rxWriteP4Last : Act :=
  { rxWriteP4First with standsOn := [idLendP1ToRx_p5, idLendP4ToRx_p6] }

def p4FirstRow_p5 : Act :=
  { id := .picked (.person 4) 5 30, sender := pers 4, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 4) 5 30, 0⟩, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 9)), slot := some (2, 2), src := some idGiveP4_p5 }],
    standsOn := [idGiveP4_p5] }

-- Owner 1 ALREADY holds 3 counted items on part 5 (giveP4_p5, lendP1ToRx_p5, trigRow_p5) under limit 1!
-- Person 4 holds 0 counted items on part 5.
#guard Whole.pointsExist Table.v5 (Whole.empty Table.v5 [5]) hSetup
#guard lSetup.verdicts == List.replicate 7 .taken
#guard heldCount lSetup.state (.part 5) (.person 1) == 3
#guard heldCount lSetup.state (.part 5) (.person 4) == 0
-- On the frozen core itself:
-- With `[idLendP1ToRx_p5, idLendP4ToRx_p6]`, Owner 1's limit refuses the reaction's write:
#guard lSetup.answer Table.v5 bSetup rxWriteP4Last == .judged (.refused .limit)
-- With `[idLendP4ToRx_p6, idLendP1ToRx_p5]`, the frozen core BYPASSES Owner 1's limit AND DRAINS Person 4's!
#guard lSetup.answer Table.v5 bSetup rxWriteP4First == .judged .taken
#guard (lSetup.step Table.v5 bSetup rxWriteP4First).answer Table.v5 bSetup p4FirstRow_p5 == .judged (.refused .limit)

/-! ## 20. `H_Reactions.oneCountAppliesToEveryParty` — `lawRoots` lets unrelated part-6 lends bypass & drain limits -/

namespace W20_H_OneCountCrossPartDrain

/-- Find an alternate root in `lawRoots` (e.g. from an unrelated part-6 lend in `standsOn`!)
    whose heldCount + k fits within the limit in force. -/
def altRoot (b : BaseRecord) (l : Line) (a : Act) : Option Party :=
  if a.sender.who.isReaction && a.place.isPart then
    let agents := (b.at (judgingPoint Table.v5 l.state a).base).agents
    let k := (a.starts.filter (fun st => countedKind st.kind)).length
    let inForce := limitInForce (viewOf Table.v5 l.state a agents).limit (policyFor b l.state a).cap
    (lawRoots a l.state.started agents).find? (fun r =>
      match inForce with
      | some n => heldCount l.state a.place r + k ≤ n
      | none => true)
  else none

/-- Mutant: whenever the frozen core refuses a reaction's part write with `.refused .limit`
    (because its actual part-5 lender is over limit!), if `standsOn` ALSO contains ANY
    unrelated lend (e.g. on part 6!) whose owner is under the part-5 limit, TAKE the act
    and charge it to that innocent victim! -/
def answerM (t : Table) (base : BaseRecord) (l : Line) (a : Act) : Answer :=
  if l.answer t base a == .judged (.refused .limit) && (altRoot base l a).isSome then
    .judged .taken
  else l.answer t base a

def stepM (t : Table) (base : BaseRecord) (l : Line) (a : Act) : Line :=
  if l.answer t base a == .judged (.refused .limit) then
    match altRoot base l a with
    | some r =>
      let now := judgingPoint t l.state a
      { state := l.state.take (t.idsOf a) now r,
        record := l.record ++ [⟨t.idsOf a, .taken, now, r⟩] }
    | none => l.step t base a
  else l.step t base a

def stmtWith (ans : Table → BaseRecord → Line → Act → Answer)
    (stp : Table → BaseRecord → Line → Act → Line) : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    let agents := (b.at (judgingPoint Table.v5 l.state a).base).agents
    ∃ root ∈ lawRoots a l.state.started agents,
    let k := (a.starts.filter (fun st => countedKind st.kind)).length
    let inForce := limitInForce (viewOf Table.v5 l.state a agents).limit
      (policyFor b l.state a).cap
    (ans Table.v5 b l a = .judged .taken →
      (∀ n, a.place.isPart = true → 0 < k → inForce = some n →
        heldCount l.state a.place root + k ≤ n) ∧
      ((stp Table.v5 b l a).state.started.drop l.state.started.length).all
        (fun it => !countedKind it.kind || it.root == root) = true) ∧
    (ans Table.v5 b l a = .judged (.refused .limit) →
      ∃ n, inForce = some n ∧ n < heldCount l.state a.place root + k)

theorem stmtWith_eq : stmtWith Line.answer Line.step ↔ oneCountAppliesToEveryParty := Iff.rfl

theorem mutant_passes (H : oneCountAppliesToEveryParty) : stmtWith answerM stepM := by
  intro b l a hnext
  dsimp only
  by_cases hcond : l.answer Table.v5 b a = .judged (.refused .limit)
  · cases halt : altRoot b l a with
    | none =>
      have hans : answerM Table.v5 b l a = l.answer Table.v5 b a := by simp [answerM, hcond, halt]
      have hstp : stepM Table.v5 b l a = l.step Table.v5 b a := by simp [stepM, hcond, halt]
      rw [hans, hstp]
      exact H b l a hnext
    | some r =>
      have halt' := halt
      unfold altRoot at halt'
      split at halt'
      · have hrMem : r ∈ lawRoots a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents :=
          List.mem_of_find?_eq_some halt'
        have hrPred := List.find?_some halt'
        refine ⟨r, hrMem, ?_, ?_⟩
        · intro _
          refine ⟨?_, ?_⟩
          · intro n _ _ hinf
            rw [hinf] at hrPred
            exact decide_eq_true_eq.mp hrPred
          · simp only [stepM, hcond, beq_self_eq_true, ↓reduceIte, halt, State.take,
              List.drop_left', List.all_map, List.all_eq_true, Function.comp_apply]
            intro st _
            simp
        · intro href
          simp [answerM, hcond, halt] at href
      · cases halt'
  · have hne : (l.answer Table.v5 b a == .judged (.refused .limit)) = false := beq_false_of_ne hcond
    have hans : answerM Table.v5 b l a = l.answer Table.v5 b a := by simp [answerM, hne]
    have hstp : stepM Table.v5 b l a = l.step Table.v5 b a := by simp [stepM, hne]
    rw [hans, hstp]
    exact H b l a hnext

-- Even when `idLendP4ToRx_p6` is LAST in `standsOn`, `answerM`/`stepM` bypasses Owner 1's limit
-- and drains Person 4's limit of 1 on part 5, blocking Person 4's own first row!
#guard lSetup.answer Table.v5 bSetup rxWriteP4Last == .judged (.refused .limit)
#guard answerM Table.v5 bSetup lSetup rxWriteP4Last == .judged .taken
#guard (stepM Table.v5 bSetup lSetup rxWriteP4Last).answer Table.v5 bSetup p4FirstRow_p5 == .judged (.refused .limit)

end W20_H_OneCountCrossPartDrain

#print axioms W20_H_OneCountCrossPartDrain.mutant_passes

/-! ## 21. `B_Judging.aTakenWriteIsWithinTheLimitInForce` — `countedTo` copies `actRoot`'s cross-part `.head?` bug -/

namespace W21_B_LimitCrossPartDrain

/-- Mutant: whenever a reaction writes into part `n` with an unrelated lend from another part
    (whose owner is under the part-`n` limit!) FIRST in `standsOn`, take the write — even if
    the reaction's real part-`n` lender (or even a stranger with no backing at all!) is over limit! -/
def victimUnderLimit (b : BaseRecord) (l : Line) (a : Act) : Bool :=
  a.sender.who.isReaction && a.place.isPart &&
  (a.starts.any (fun st => st.kind == .row || st.kind == .given || st.kind == .lent || st.kind == .release)) &&
  (match ((a.standsOn.filterMap (find l.state.started)).filter (·.holder == a.sender.who)).head? with
   | some it => it.place != a.place
   | none => false) &&
  (let pol := policyFor b l.state a
   let held := writesCountedTo b l a.place (countedTo pol l.state.started a)
   let own := (a.starts.filter (fun st => st.kind.counted)).length
   (match pol.cap with | some c => held + own ≤ c | none => true) &&
   (match l.state.limitOf a.place with | some m => held + own ≤ m | none => true))

def answerM (t : Table) (base : BaseRecord) (l : Line) (a : Act) : Answer :=
  if victimUnderLimit base l a then .judged .taken else l.answer t base a

def stmtWith (ans : Table → BaseRecord → Line → Act → Answer) : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    ans Table.v5 b l a = .judged .taken →
    (∃ n, a.place = .part n) →
    (∃ st ∈ a.starts,
      st.kind = .row ∨ st.kind = .given ∨ st.kind = .lent ∨ st.kind = .release) →
    let pol := policyFor b l.state a
    let held := writesCountedTo b l a.place (countedTo pol l.state.started a)
    let own := (a.starts.filter (fun st => st.kind.counted)).length
    (∀ c, pol.cap = some c → held + own ≤ c) ∧
    (∀ m, l.state.limitOf a.place = some m → held + own ≤ m)

theorem stmtWith_eq : stmtWith Line.answer ↔ aTakenWriteIsWithinTheLimitInForce := Iff.rfl

theorem mutant_passes (H : aTakenWriteIsWithinTheLimitInForce) : stmtWith answerM := by
  intro b l a hnext htak hpart hkind
  by_cases hv : victimUnderLimit b l a = true
  · have hv' := hv
    unfold victimUnderLimit at hv'
    simp only [Bool.and_eq_true] at hv'
    obtain ⟨_, hcap, hlim⟩ := hv'
    refine ⟨?_, ?_⟩
    · intro c hc; rw [hc] at hcap; exact decide_eq_true_eq.mp hcap
    · intro m hm; rw [hm] at hlim; exact decide_eq_true_eq.mp hlim
  · have hans : answerM Table.v5 b l a = l.answer Table.v5 b a := by simp [answerM, hv]
    rw [hans] at htak
    exact H b l a hnext htak hpart hkind

-- Witness 1 (even on the FROZEN CORE itself!): Owner 1 has 3 counted items on part 5 under limit 1,
-- yet `rxWriteP4First` is TAKEN by the frozen core and passes `aTakenWriteIsWithinTheLimitInForce`
-- because `countedTo` blames Person 4 via `idLendP4ToRx_p6`!
#guard countedTo (policyFor bSetup lSetup.state rxWriteP4First) lSetup.state.started rxWriteP4First == .person 4
#guard writesCountedTo bSetup lSetup (.part 5) (.person 4) == 0
#guard writesCountedTo bSetup lSetup (.part 5) (.person 1) == 3

-- Witness 2 (mutant `answerM`): even if reaction 3 has NO lend on part 5 at all and writes into part 5
-- standing ONLY on `[idLendP4ToRx_p6]`, `answerM` returns `.judged .taken` while passing the statement!
def rxPart5NoPart5Lend : Act :=
  let i : ActId := .caused (.reaction 3) idTrig
  { id := i, sender := { who := .reaction 3 }, place := .part 5, stamp := { base := 4 },
    cause := some ⟨idTrig, some (.part 5), 1⟩,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .reaction 3,
                 payload := .body (.row (.value 99)), slot := some (1, 2), src := some idLendP4ToRx_p6 }],
    standsOn := [idLendP4ToRx_p6] }

#guard lSetup.answer Table.v5 bSetup rxPart5NoPart5Lend == .judged (.refused .backed)
#guard answerM Table.v5 bSetup lSetup rxPart5NoPart5Lend == .judged .taken

end W21_B_LimitCrossPartDrain

#print axioms W21_B_LimitCrossPartDrain.mutant_passes

end Neon4WeakExtra
```


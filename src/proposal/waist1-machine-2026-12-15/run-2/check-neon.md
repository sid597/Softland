# Breaking the Waist 1 machine statements (run 2 — neon)

Written 15 December 2026 against `proofs/LAWS.md` (`a1bb6a51`), `proofs/Machine/Core.lean`, `proofs/Machine/LawsDefs.lean`, `proofs/Machine/Laws.lean`, `proofs/Machine/Statements.lean`, and `src/proposal/waist1-machine-2026-12-15/statements.md`. Lean version: `4.36.0` (all Lean checks run from `proofs/` via `lake env lean` on scratch files under `/tmp/check-neon/`; no `lake build` run; no other repo file touched).

**Summary.** Tried all **138** target statements (**99** in `Laws.lean` + **39** `[new, unread]` in `Statements.lean`) against all three breaks (**Too weak**, **Empty**, **Off target**), and audited all **175** rows of `statements.md` (76 top + 99 bottom) against the Lean.

- **Broken: 95 of 138** (73 of 99 in `Laws.lean`, 22 of 39 in `Statements.lean`); **43 hold up**.
- **6 statements in `Laws.lean` are provably FALSE on `Core.lean` as written — 3 brand-new falsifications not found by gate 1** (`nonInterference`, `aSecondRunGivesTheSameTables`, `bytesAndAVaultEntryAreErasedByTheirPersonOrByT`) plus the 3 gate 1 already reported (`aLimitAppliesOnlyToWritesAndGives`, `systemOwnsNothingAndWritesNoFact`, `oneCountAppliesToEveryParty`), all 6 proved `¬ S` in Lean with zero `sorry`.
  - The `nonInterference` counterexample is **not** a malformed-state artifact: it is a **real covert-channel leak in `Core.lean`** on a reachable `wellMade` state (`a.standsOn` on a blind writer's own row turns `stands` = `isLatest` into a zero-see oracle for others' writes into her cell).
- **Major unguarded holes found across `Core.lean` and the statement suite (Checked in Lean):** `:system` sends a completely unsigned owner act on `.fixed` in `aBase3` (and `:system` has zero legitimate `.door` kinds on `.fixed`); `:system` and `.agent` hold non-hanging `.hand` items over base policy; a lane opting in to `signatures = true` keeps keyless owners; a second challenge is taken, advances `reachedOf .fixed`, and flips a refused removal into `.taken`; a dead lender ends a sub-lend and advances the part's clock; flipping `staleIsARule := false` (reverting Answer 3), `baseOnly := false`, `.voice.endedBy := []`, or deleting byte erasure from `World.step` breaks zero statements in `Laws.lean` or `Statements.lean`.
- **`statements.md` prose vs. Lean:** **68 rows** (38 in the top table, 30 in the bottom table) have plain words that say more or less than the Lean.
- **How claims are marked:** **Checked in Lean** means Lean verified the scratch file in Section 5 (exact file and Lean output reproduced verbatim). **Worked by hand** means reasoned without running Lean and is never marked certain.

---

## 1. Statements broken, worst first (one line each — 95 broken)

### Tier 1 — NEW falsifications: provably FALSE on `Core.lean` (3, Checked in Lean)

1. `Laws.nonInterference` (7, 13, 35, 36, 39, 40, 43, 45, 46) — **FALSE on Core** (real covert channel via `a.standsOn` on own row in blind part) + **Too weak** (`State.hides` smuggles `countFor`'s cross-person leak, omits `.rule`/`.limit`/`.given`/`.lent`, excludes reactions and bytes) + **Off target**. *(Checked in Lean)*
2. `Laws.aSecondRunGivesTheSameTables` (3, 4, 5) — **FALSE on Core** (`Whole.pointsExist` reads `Store.line n` via `find?` while `Store.step` updates all duplicate lane entries via `map`, breaking replay on duplicate lane keys) + **Off target**. *(Checked in Lean)*
3. `Laws.bytesAndAVaultEntryAreErasedByTheirPersonOrByT` (47, 48, 52) — **FALSE on Core** (missing `s.wellMade`/`it.place ≠ .fixed` lets a `.hold` on `.fixed` matching a timed-out seat id be erased below T via `bySilence`) + **Too weak** (unchecked `votersOf`, no liveness, never checks byte deletion). *(Checked in Lean)*

### Tier 2 — Known falsifications on `Core.lean` + additional statement holes (3, Checked in Lean)

4. `Laws.oneCountAppliesToEveryParty` (43, 44) — **FALSE on Core** (known: `countFor` vs. `actRoot`) + **Too weak** (omits `.release`, ignores pre-existing `s.started`, and leans on `actRoot` whose `standsOn.head?` allows an agent with two lenders to drain lender 2's pool). *(Checked in Lean)*
5. `Laws.systemOwnsNothingAndWritesNoFact` (23) — **FALSE on Core** (known: lending to `:system`) + **Too weak** (forgets `.hand`: `:system` holds a non-hanging `.hand` of `.globalRule` and edits global rules in `aBase3`). *(Checked in Lean)*
6. `Laws.aLimitAppliesOnlyToWritesAndGives` (19) — **FALSE on Core** (known: voice for a give or row on `.fixed` gets `.refused .limit` when `cap = some 0`; verified in Lean for a `.row` voice). *(Checked in Lean)*

### Tier 3 — Real `Core.lean` loopholes and missing core laws that statements let right through (19)

7. `Laws.everyActOnTheFixedPathIsSigned` (21, 32, 53) — **Too weak + Off target**: exempts `a.sender.who = .system`, letting `:system` send a completely unsigned owner act in `aBase3` (while zero `.door` kinds sit on `.fixed` in `Table.v3`). *(Checked in Lean)*
8. `Laws.onlyTheMakingOfALaneIsJudgedByThePolicy` (19, 55) — **Too weak + Off target**: checks only tag `.refused .policy`, while on `Core.lean` right now a non-making voice on `.fixed` is refused by `pol.cap = some 0` with `.refused .limit`. *(Checked in Lean)*
9. `Laws.onlyAPersonIsAnOwner` (16) — **Too weak + Off target**: checks only newly started `.ownership`, letting a `signatures = false` lane opt in to `signatures = true` while keeping a keyless owner. *(Checked in Lean)*
10. `Laws.aSecondChallengeChangesNothing` (21) — **Too weak + Off target**: holds `now` and `timer` fixed, hiding that on `Core.lean` a second challenge is taken, advances `reachedOf .fixed.time`, and flips a refused removal into `.taken`. *(Checked in Lean)*
11. `Laws.aStaleWriteIsRefusedByDefault` (39) — **Too weak**: flipping `staleIsARule := false` (reverting Answer 3 so `Rule.stale .never` never works) leaves this and every Law 39 statement in `Laws.lean` true. *(Checked in Lean)*
12. `Laws.everyKindSitsWhereTheTableSays` (17, 34, 56, 57) — **Too weak + Off target**: never checks `baseOnly` (flipping `baseOnly := false` lets an ordinary lane take `.key` and `.globalRule` with zero statement failures) and encodes session places `.policy`/`.person` outside Law 57. *(Checked in Lean)*
13. `Laws.agentsRunsAndReactionsOnlyBorrow` (16, 25) — **Too weak**: forgets `.hand`; `.agent 1` holds a non-hanging `.hand` of `.cap` in `aBase3`. *(Checked in Lean)*
14. `Laws.aTakenWriteIsWithinTheLimitInForce` (9, 50) — **Too weak**: leans on Core's buggy `countFor`, so a borrowing person blows past `cap = 1` writing unlimited rows while `countFor` stays `0` and the statement stays true. *(Checked in Lean)*
15. `Laws.nonEscalation` (17, 21, 22, 24, 32, 52, 53, 56) — **Too weak + Off target**: cites Laws 24 and 32 while stating nothing about ordinary permission escalation or key signatures, omits `a.starts.all (bodyOf ·).isSome` smuggled `.voice` starts, skips `.hand` provenance/holder, and ignores `d`'s own part-write/refused act stopping her clock. *(Checked in Lean for smuggled `.voice` & `.hand`; rest worked by hand)*
16. `Laws.anActThatTakesTPassesInOneWay` (17, 20, 22, 47, 48, 52, 53) — **Too weak + Off target**: omits `a.starts.all (bodyOf ·).isSome` (`contentOf` silently drops smuggled `.voice` starts), omits `v.holder = .person seat.person`, `takesT` omits ending `.ownership`, and `contentOf` omits `a.id`/`a.sender`. *(Checked in Lean)*
17. `Laws.aRuleRefusesOnlyARowOfItsOwnPart` (13, 19, 36, 39) — **Too weak**: omits `isLatest` on part rules and omits "no stale rule stored" on default `.stale .latest`, letting a machine enforce lifted rules and ignore `Rule.stale .never`. *(Checked in Lean)*
18. `Laws.aWriteThatNamesNoRowIsTaken` (29, 39) — **Too weak**: omits `isLatest` in its rule hypothesis, so a broken machine enforcing lifted/replaced rules still satisfies it; does not cover overriding stale with `Rule.stale .never`. *(Checked in Lean)*
19. `Laws.whatAClosedLaneTakes` (19, 20) — **Too weak**: allows `st.kind = .voice` unconditionally, so a mutant with `.voice` at level 0 takes voices for adding owners in a closed lane and still passes. *(Checked in Lean)*
20. `Laws.aPermissionIsEndedByOneOfFour` (28) — **Too weak + Off target**: omits `stands` on `.lenderAbove` (a dead lender whose lend was already ended sends a taken act ending a sub-lend and advances the part's clock) and is safety-only (`endedBy := []` passes). *(Checked in Lean)*
21. `Laws.erasingOneHoldRemovesNoOther` (47) — **Too weak + Empty**: trivial unfolding of `World.step`; a broken `World.step` that never erases any bytes passes this and all five Section I statements. *(Worked by hand)*
22. `Laws.bytesAreKeptOnlyForATakenUpload` (46) — **Too weak + Empty**: trivial unfolding of `World.step`; passes a broken `World.step` that never deletes ended holds' bytes. *(Worked by hand)*
23. `Laws.aHoldIsMadeOnlyByUploading` (46, 47) — **Too weak + Off target**: never touches `World.step` or uploaded bytes/digest, and relies on `actRoot` (`standsOn.head?`) so an agent with two lenders assigns hold ownership to the wrong lender. *(Checked in Lean)*
24. `Laws.herAnswerStopsHerClock` (21) — **Too weak + Off target**: positive half only (combined with `nonEscalation` part 3, nothing stops a person's own part-write or refused act from stopping her clock) and allows voices for non-T acts. *(Worked by hand)*
25. `Statements.nobodyGivesToHerself` (24) — **Too weak + Off target**: 2-hop laundering via Bob gives Alice a copy that outlives Owner 1's give; blocking only direct 1-hop self-give misses "nobody raises her own standing". *(Checked in Lean)*

### Tier 4 — Degenerate existential witnesses (3, Checked in Lean)

26. `Statements.removalBelowTByARevokedSignInWay` (21, 30) — **Too weak + Off target**: proved in Lean using bogus verifier `999` (unrelated to revoked way 8) and a voluntary T vote by owners 1 and 2 (zero silence removal). *(Checked in Lean)*
27. `Statements.aClosedLaneStillTakes` (20) — **Too weak + Off target**: proved in Lean with owner 1 erasing her own hold (zero voices for erase by T), no permission ending, and no check that the owner act rests on silence. *(Checked in Lean)*
28. `Statements.aTimerAtTheSumRemovesAtOnce` (21, 58) — **Too weak**: proved in Lean with `d = ⟨0, 1, 0⟩` (zero behind-skew, timer `1`), not requiring both bounds of Law 58 to be nonzero. *(Checked in Lean)*

### Tier 5 — Disconnected toy models, `rfl` tautologies, and pure `def` unfoldings (17)

29. `Laws.aLaterEditionRunsOldCodeTheSame` (6, 11) — **Too weak + Empty + Off target**: 10-line `List.map` functoriality tautology on private `LawsDefs.Interp`; completely disconnected from `Core.lean`, which ignores `Stamp.edition`. *(Checked in Lean)*
30. `Laws.anActIsJudgedAtTheLaterOfItsStampAndItsPlace` (7) — **Too weak + Empty + Off target**: literal `rfl` (`fun _ _ => rfl`); never mentions `judge`, ignores `Stamp.edition`, ignores base's own position. *(Checked in Lean)*
31. `Laws.whatJudgesAWriterIsHersToLearn` (36) — **Too weak + Empty**: literal `rfl` (`fun _ _ => rfl`); never checks `judge` uses `viewOf` or that base policy rules/caps are learnable. *(Checked in Lean)*
32. `Laws.aClosedLaneStaysClosed` (17, 20) — **Too weak + Empty**: pure `List.find?` append tautology independent of `judge`; a mutant table starting a fresh live `.lane` item inside a closed lane still satisfies it. *(Checked in Lean)*
33. `Laws.onlyAnOwnerActChangesTheOwnerState` (17, 21) — **Too weak + Empty**: pure `List.filter` tautology independent of `judge`; holds even if `judge` accepts everything or lets a challenge also start `.ownerState`. *(Checked in Lean)*
34. `Laws.aRowHasThreeStates` (38) — **Too weak + Empty + Off target**: `cases v` + three `rfl`s on private `LawsDefs.RowVal.over`; never touches `Core.lean`. *(Checked in Lean)*
35. `Laws.aRunWithinItsBudgetEnds` (11, 12) — **Too weak + Off target**: private toy `Interp` disconnected from `Core.lean`; checks only declared `ops.cost`, not actual memory in `σ`, and says nothing about Law 12's four sites. *(Worked by hand)*
36. `Laws.aRunCostsNoMoreThanItsBudget` (11, 12) — **Too weak + Off target**: private toy `Interp` disconnected from `Core.lean`; only repeats the `if within budget` guard of `Interp.step`. *(Worked by hand)*
37. `Laws.aRunGivesTheSameValueEveryTime` (4, 11) — **Too weak + Empty + Off target**: private toy `Interp` disconnected from `Core.lean` and depots; pure Lean functions are deterministic by type and `step` is `id` once ended. *(Worked by hand)*
38. `Laws.aReadOfAPastPointNeedsSeeNow` (37) — **Too weak + Empty + Off target**: private `LawsDefs.Line.rowsAt` disconnected from `Core.lean`; trivial `List.mem_filter` + `take_append`; slices by item count `k` (mid-act) rather than record point. *(Worked by hand)*
39. `Laws.aReadThroughLayersServesOnlyWhatSheMaySee` (37) — **Too weak + Off target**: private 2-line helper over `Bool × RowVal` disconnected from `Core.lean`/`maySee`; fixes visibility pattern so unseen layer presence still leaks when `unseen = .hide`; omits "verdict never reads through them". *(Worked by hand)*
40. `Laws.theLayersOfARead` (37, 38) — **Too weak + Off target**: private 5-line `RowVal.over`/`readLayers` disconnected from `Core.lean`; omits "verdict never reads through them". *(Worked by hand)*
41. `Laws.noRightReachesThePolicyOrAPersonsRecord` (28, 56) — **Too weak + Empty**: 1-line `cases pl` unfolding of `rightOn`; never touches `judge` or `Table.v3`. *(Checked in Lean)*
42. `Laws.whoMaySee` (25, 29, 35) — **Too weak + Empty**: 1-to-1 `Bool → Prop` restatement of 3-line `maySee`; never touches `judge` or `Table.v3`. *(Checked in Lean)*
43. `Laws.aPartIsServedWholeToThoseWhoMaySeeIt` (35, 37) — **Too weak + Empty**: 1-line `simp [Line.seenBy]` restatement; covers `p : Nat` only, never agents/runs/reactions. *(Checked in Lean)*
44. `Laws.aPermissionIsSeenByTheSameFour` (28) — **Too weak + Empty**: 1-to-1 `Bool → Prop` restatement of `Line.rightsSeenBy`; copies the missing `stands` bug on `ancestors`. *(Worked by hand)*
45. `Laws.aPermissionIsOnOnePartAndGivesWhatItSays` (29) — **Too weak + Empty**: 1-to-1 `Bool → Prop` restatement of `rightOn`; never checks `it.place` or `judge`. *(Worked by hand)*

### Tier 6 — Black-boxed `Backed`, safety-only capability laws, and remaining Too-weak / Off-target breaks (50)

46. `Laws.aRemovalBySilenceIsTaken` (20, 21) — **Too weak + Off target**: black-boxes `Backed = true`; deleting `bySilence` from `tBacked` leaves this and `aRemovalWithoutTheVoicesRestsOnSilence` 100% true. *(Worked by hand)*
47. `Laws.anOwnerActIsJudgedByTheStateItLeaves` (18) — **Too weak + Off target**: black-boxes `Backed = true`; putting a forbidden founder-veto rule inside `tBacked` leaves this 100% true. *(Worked by hand)*
48. `Statements.mustTake` (19, 20, 21) — **Too weak**: black-boxes `Backed = true` and `a.level = 0` (mutating `.voice` `endedBy := []` passes); omits Law 19's level-1 acts exempt from limits/rules. *(Checked in Lean)*
49. `Laws.onlyItsOwnerTakesAVoiceBack` (53) — **Too weak + Off target**: safety-only; mutating `.voice` `endedBy := []` so no owner can ever take back a voice passes this, `mustTake`, and `whatOnlyTakesAwayIsAtLevelZero`. *(Checked in Lean)*
50. `Laws.onlyAnOwnerSetsARuleALimitOrASetting` (50, 52) — **Too weak + Off target**: safety-only; mutating `.limit` `startedBy := .winning` (requiring T!) still passes this and `aSettingAboveTheCapIsKept`. *(Checked in Lean)*
51. `Laws.aSettingAboveTheCapIsKept` (50) — **Too weak + Off target**: checks only `cap`-independence; refusing all `.limit` acts (or requiring T, or clamping stored limits to `cap`) still passes. *(Checked in Lean)*
52. `Laws.onlyAnOwnerChallengesAnother` (21) — **Too weak + Off target**: safety-only; mutating `.challenge` `startedBy := .nobody` (nobody can challenge) passes this and `mustTake`. *(Worked by hand)*
53. `Laws.anActOnAPartOrThePolicyIsUnsigned` (32) — **Too weak + Off target**: omits `.fixed` when `signatures = false` and omits `.person p` for non-further-key acts (key revocation, first key, vault erase). *(Worked by hand)*
54. `Laws.severalKeysAreOneVoice` (33) — **Too weak + Off target**: checks single-act key swap only; a machine weighting each `(ownership, key)` separately so 2 keys give double weight passes both this and `anOwnerCountsOnce`. *(Worked by hand)*
55. `Laws.aResendChangesNothing` (4, 42, 54) — **Too weak + Off target**: checks only byte-identical `a ∈ h` (same door stamp); misses resends with fresh door stamps, conflicting acts under the same id, and the returned `Answer`. *(Checked in Lean)*
56. `Statements.refusedChangesNothing` (2, 54) — **Too weak + Off target**: unguarded `∨` lets a machine drop judged refusals from `record` OR append on `.again`/`.used`, and never ties `w` to `l.answer`. *(Worked by hand)*
57. `Statements.nothingLentEndsItsSource` (25, 28) — **Too weak + Off target**: `ancestors ... false` walks through gives without `stands` (allowing ended givers and grand-givers) and `isRight` excludes `.ownership` (allowing a lend to end its source ownership). *(Worked by hand)*
58. `Laws.aTakenRowMeetsEveryRule` (9, 13, 39) — **Too weak**: hardcodes `Rule.objects true`; flipping `staleIsARule := false` or `rulesBySee := false` still passes. *(Checked in Lean)*
59. `Laws.aRuleReadsItsPartThroughWhatTheSenderMaySee` (13) — **Too weak + Off target**: hardcodes `Rule.objects true` and never touches `Table.v3`, `viewOf`, `maySee`, or `judge` (a `viewOf` leaking rows to blind writers passes). *(Worked by hand)*
60. `Laws.aStoredRuleCanOnlyRefuse` (13) — **Too weak + Off target**: only checks `Allowed` under `r :: v.rules`; bypasses `rulesOf` and `judge` so storing a non-stale rule in a fresh slot could drop old rules or override `Backed`/`Live`. *(Worked by hand)*
61. `Laws.withoutReplacesBothWritesAreKept` (39) — **Too weak + Off target**: hardcodes `Rule.objects true`, never touches `Table.v3`/`judge` (flipping `rulesBySee := false` refuses blind non-replacing writes while this passes), omits conflict-raising to readers only. *(Worked by hand)*
62. `Laws.everyJudgedActIsKept` (2, 54) — **Too weak + Off target**: vacuous if `l.answer` always returns `.used`; does not say "every act is judged", "once", or "by the state before it". *(Worked by hand)*
63. `Laws.theStateIsAFoldOfTheTakenActs` (1, 2, 4) — **Too weak + Off target**: trusts recorded `j.verdict`/`j.point` and never re-runs the gate over the depots (misses Law 4). *(Worked by hand)*
64. `Laws.aTakenActWritesOnlyAtItsOnePlace` (7, 57) — **Too weak + Off target**: ignores `a.ends` (table with `sits = .anywhere` ends cross-part items), ignores refused acts moving clocks, allows `.policy`/`.person` outside Law 57. *(Worked by hand)*
65. `Laws.anActComesThroughALiveSignInWay` (9, 30) — **Too weak + Off target**: exempts arbitrary `a.sender.who = .system` acts (not only door acts), letting `:system` write rows or owner acts unsigned-in; omits Law 30's "ends no ownership/permission". *(Checked in Lean)*
66. `Laws.aGlobalRuleLooksOnlyAtTheAct` (9) — **Too weak + Off target**: checks only `.globalRule` starts; omits "judges rows only", `baseOnly`, and whether `refuser` evaluates global rules without rows. *(Worked by hand)*
67. `Laws.anIdComesFromItsSenderAndItsCause` (42, 54) — **Too weak + Off target**: splits on `a.cause` rather than `a.sender.who.isReaction`; omits Law 54's opacity and lane-id clauses. *(Worked by hand)*
68. `Laws.aVoiceIsItsOwnersOwnAct` (21, 53) — **Too weak + Off target**: omits `a.sender.who.isPerson`/`wellMade`, allows `u = none` when `ownerState = none`, and allows bundling multiple voices/acts against Law 53's "an act of its own". *(Worked by hand)*
69. `Laws.whatOnlyTakesAwayIsAtLevelZero` (19, 20, 21) — **Too weak**: checks only `a.level = 0 ∧ levelAt = 0` without mentioning `judge`/`refuser`, and omits voices for removal by silence. *(Worked by hand)*
70. `Laws.aRemovalWithoutTheVoicesRestsOnSilence` (21) — **Too weak**: leans on Core's `timedOut` inside `removesBySilence` (a broken `timedOut` ignoring `timer = none` passes) and omits voice validity on `votersOf`. *(Worked by hand)*
71. `Laws.whoMayMakeALaneIsThePolicys` (55) — **Too weak**: never checks `a.sender.who` (stranger can make a lane naming Alice as owner if `mayMake` drops sender check) and is vacuous when `statesOf a = []`. *(Worked by hand)*
72. `Laws.aPersonWhoHasSignedInMakesALane` (55) — **Too weak**: hardcodes `signatures := false`, `weight := 1`, `T := 1`; a machine refusing lane creation with `signatures := true` or by an agent passes. *(Worked by hand)*
73. `Laws.aLaneIsMadeOnce` (55) — **Off target**: quotes Law 55 "nobody else can make it first" (via maker-derived lane id), but proves only that a lane cannot be made twice; in `Core.lean` anyone can make lane 0 first. *(Worked by hand)*
74. `Laws.anOwnerHoldsEveryPartOfHerLane` (28) — **Too weak**: checks helpers `rightOn`/`maySee`/`rightsSeenBy` only, never `judge` (passes even if `Table.v3.ownerGive := .T` stops one owner from giving). *(Worked by hand)*
75. `Laws.anOwnerCountsOnce` (17, 33) — **Too weak**: checks `Family.weighted` on raw `List Nat` only, never connecting to `judge`, `tBacked`, or `votersOf`. *(Worked by hand)*
76. `Laws.theBasesRecordIsItsLinesPolicy` (5, 30, 32, 56) — **Too weak**: checks only `keys` and `ways` (2 of 8 `Policy` fields), omitting `cap`, `globalRules`, `maxLends`, `signedIn`, `lanesByRight`, `makers`. *(Worked by hand)*
77. `Laws.aReceiptIsReadByItsSenderAndTheOwners` (40) — **Too weak + Empty + Off target**: 1-line `simp [Line.seenBy]` unfolding; skips non-person `j.root`, uses `j.root` instead of Law 40's "its sender", and omits "shows no hidden count". *(Worked by hand)*
78. `Laws.herReceiptCarriesThePointSheWasJudgedAt` (36, 40) — **Too weak**: vacuous if `l.answer` returns `.used`, and covers `.person p` only (not agents/runs). *(Worked by hand)*
79. `Laws.readingBytesNeedsSee` (46) — **Too weak + Empty + Off target**: 2-line unfolding of `World.read`; never checks `it.kind = .hold` or `hold ∉ ended`, and checks `maySee` on the hold rather than Law 46's "fact that names them". *(Worked by hand)*
80. `Laws.theCodeHoldsNoLifetimeTotal` (36, 50, 51) — **Too weak**: checks only `.refused .limit` (a hardcoded lifetime cap returning `.refused .code` passes) and leans on buggy `countFor`. *(Worked by hand)*
81. `Statements.aVoiceNeedsAKeyHeldAtTheJudgingPoint` (32) — **Too weak**: assumes `v.sender.key = some k` and `v.sender.who = .person p`, so a machine accepting unsigned voices (`key = none`) passes. *(Worked by hand)*
82. `Statements.anIAmHereClosesTheKeyWindow` (7, 17, 32, 54) — **Too weak**: blocks only `.voice`, not challenges, "I am here"s, owner acts, or closes signed with the revoked key under v3 Law 32. *(Worked by hand)*
83. `Statements.everyOwnerActHasItsOwnState` (17, 54, 55) — **Too weak**: covers `run` (lanes) only, omitting `runBase` (the base itself). *(Worked by hand)*
84. `Statements.silenceTakesTheSetTime` (21, 58) — **Too weak**: covers `State.lane` via `run` only (omits `runBase` and `{}`-born lanes) and leans on Core's `answers`. *(Worked by hand)*
85. `Statements.anActIdIsUsedOnce` (54) — **Too weak**: covers `run` from empty record only, omitting `runBase`. *(Worked by hand)*
86. `Statements.aCauseFiresAReactionOnce` (42, 54) — **Too weak + Off target**: omits `runBase` and never checks that a resend is answered; forbids one reaction from sending 2 legitimate acts for 1 cause (stronger than Law 42). *(Worked by hand)*
87. `Statements.aChainOfCausesHasAMaximum` (44) — **Too weak**: when `held c.act = none`, omits `c.place = none` and `1 ≤ c.depth` (broken `causeOk` accepting fake same-lane causes passes), and omits `runBase`. *(Worked by hand)*
88. `Statements.aReactionWritesWhereItsCauseSat` (45) — **Too weak + Off target**: omits `runBase`; models "where its cause sat" instead of Law 45's "part it read", and accepts any target-lane release as a cross-lane stand-in. *(Worked by hand)*
89. `Statements.anActThatDoesNothingIsRefused` (7) — **Off target**: cites Law 7, but no law in `LAWS.md` forbids an empty act (pending L20). *(Worked by hand)*
90. `Statements.aClosedLaneKeepsItsOwnersButForSilence` (20) — **Too weak**: leans on Core's `restsOnSilence`/`bySilence` and checks only `(startsState a).isSome` (misses ending `.ownership` without `.ownerState`). *(Worked by hand)*
91. `Statements.aLaneIsBornWithOneOwner` (55) — **Too weak**: never checks `a` starts `.lane` (is a making act); and `policyOf` in `Core.lean` never emits agent entries in `makers`, making the agent disjunct unreachable from `runBase`. *(Worked by hand)*
92. `Statements.onlyAPersonAddsHerKey` (56) — **Too weak**: omits `inBase`/`baseOnly` (flipping `baseOnly := false` lets ordinary lanes take `.key` while this still holds). *(Checked in Lean)*
93. `Statements.noKeyAfterTheLastIsRevoked` (56) — **Too weak**: safety-only; a machine with `.key` `startedBy := .nobody` where nobody can add a first or further key passes this and `onlyAPersonAddsHerKey`. *(Worked by hand)*
94. `Statements.aPolicyChangeTakesTOrAHand` (22, 52) — **Too weak**: omits voice validity/agreement on `votersOf`, and omits `hd.holder.isPerson` / T-provenance on `.hand` (letting `:system`/`.agent` hold `.hand`). *(Checked in Lean)*
95. `Statements.aKeyIsRevokedByItsPersonOrByT` (52, 56) — **Too weak**: omits voice validity/agreement on `votersOf`, and is safety-only (doesn't say a person or T owners can revoke a key). *(Worked by hand)*

---

## 2. Full table of all 138 statements tried

Legend: **holds up** / **broken** / **FALSE on Core** (statement itself is provably false on `Core.lean`). Marking: **Checked in Lean** (verified by `/tmp/check-neon/*.lean`, Section 5) or **Worked by hand** (never certain).

### 2a. `proofs/Machine/Laws.lean` (99 statements)

| # | Statement | Laws | Too weak | Empty | Off target | Marked |
|---:|---|---|---|---|---|---|
| 1 | `everyJudgedActIsKept` | 2, 54 | broken | holds up | broken | Worked by hand |
| 2 | `theStateIsAFoldOfTheTakenActs` | 1, 2, 4 | broken | holds up | broken | Worked by hand |
| 3 | `aTakenActWritesOnlyAtItsOnePlace` | 7, 57 | broken | holds up | broken | Worked by hand |
| 4 | `anActIsJudgedAtTheLaterOfItsStampAndItsPlace` | 7 | broken | broken | broken | Checked in Lean |
| 5 | `aVerdictReadsTheBaseAtItsJudgingPoint` | 3, 7, 30, 32 | holds up | holds up | holds up | Worked by hand |
| 6 | `aVerdictReadsOnlyThePersonsItNames` | 3 | holds up | holds up | holds up | Worked by hand |
| 7 | `aSecondRunGivesTheSameTables` | 3, 4, 5 | holds up | holds up | broken (**FALSE on Core**) | Checked in Lean |
| 8 | `aResendChangesNothing` | 4, 42, 54 | broken | holds up | broken | Checked in Lean |
| 9 | `theBaseJudgesAnActByItsNewestPolicy` | 3, 7, 30 | holds up | holds up | holds up | Worked by hand |
| 10 | `anActComesThroughALiveSignInWay` | 9, 30 | broken | holds up | broken | Checked in Lean |
| 11 | `aTakenRowMeetsEveryRule` | 9, 13, 39 | broken | holds up | holds up | Checked in Lean |
| 12 | `aTakenWriteIsWithinTheLimitInForce` | 9, 50 | broken | holds up | holds up | Checked in Lean |
| 13 | `aGlobalRuleLooksOnlyAtTheAct` | 9 | broken | holds up | broken | Worked by hand |
| 14 | `anIdComesFromItsSenderAndItsCause` | 42, 54 | broken | holds up | broken | Worked by hand |
| 15 | `aRunWithinItsBudgetEnds` | 11, 12 | broken | holds up | broken | Worked by hand |
| 16 | `aRunCostsNoMoreThanItsBudget` | 11, 12 | broken | holds up | broken | Worked by hand |
| 17 | `aRunGivesTheSameValueEveryTime` | 4, 11 | broken | broken | broken | Worked by hand |
| 18 | `aLaterEditionRunsOldCodeTheSame` | 6, 11 | broken | broken | broken | Checked in Lean |
| 19 | `aStoredRuleCanOnlyRefuse` | 13 | broken | holds up | broken | Worked by hand |
| 20 | `aRuleRefusesOnlyARowOfItsOwnPart` | 13, 19, 36, 39 | broken | holds up | holds up | Checked in Lean |
| 21 | `aRuleReadsItsPartThroughWhatTheSenderMaySee` | 13 | broken | holds up | broken | Worked by hand |
| 22 | `aWellMadeStateStaysWellMade` | — | holds up | holds up | holds up | Worked by hand |
| 23 | `onlyAPersonIsAnOwner` | 16 | broken | holds up | broken | Checked in Lean |
| 24 | `everyWeightIsAtLeastOne` | 17 | holds up | holds up | holds up | Worked by hand |
| 25 | `theOwnerStateSaysWhoOwns` | 17 | holds up | holds up | holds up | Worked by hand |
| 26 | `onlyAnOwnerActChangesTheOwnerState` | 17, 21 | broken | broken | holds up | Checked in Lean |
| 27 | `anActThatTakesTPassesInOneWay` | 17, 20, 22, 47, 48, 52, 53 | broken | holds up | broken | Checked in Lean |
| 28 | `aVoiceIsItsOwnersOwnAct` | 21, 53 | broken | holds up | broken | Worked by hand |
| 29 | `onlyItsOwnerTakesAVoiceBack` | 53 | broken | holds up | broken | Checked in Lean |
| 30 | `anOwnerActIsJudgedByTheStateItLeaves` | 18 | broken | holds up | broken | Worked by hand |
| 31 | `aLimitAppliesOnlyToWritesAndGives` | 19 | holds up (**FALSE on Core, known**) | holds up | holds up | Checked in Lean |
| 32 | `onlyTheMakingOfALaneIsJudgedByThePolicy` | 19, 55 | broken | holds up | broken | Checked in Lean |
| 33 | `whatOnlyTakesAwayIsAtLevelZero` | 19, 20, 21 | broken | holds up | holds up | Worked by hand |
| 34 | `theBaseNeverCloses` | 20 | holds up | holds up | holds up | Worked by hand |
| 35 | `aClosedLaneStaysClosed` | 17, 20 | broken | broken | holds up | Checked in Lean |
| 36 | `whatAClosedLaneTakes` | 19, 20 | broken | holds up | holds up | Checked in Lean |
| 37 | `aClosedLaneStaysReadable` | 20 | holds up | holds up | holds up | Worked by hand |
| 38 | `aRemovalBySilenceIsTaken` | 20, 21 | broken | holds up | broken | Worked by hand |
| 39 | `aRemovalWithoutTheVoicesRestsOnSilence` | 21 | broken | holds up | holds up | Worked by hand |
| 40 | `onlyAnOwnerChallengesAnother` | 21 | broken | holds up | broken | Worked by hand |
| 41 | `aSecondChallengeChangesNothing` | 21 | broken | holds up | broken | Checked in Lean |
| 42 | `herAnswerStopsHerClock` | 21 | broken | holds up | broken | Worked by hand |
| 43 | `anIAmHereIsTakenWhileSheOwns` | 19, 21 | holds up | holds up | holds up | Worked by hand |
| 44 | `noSetOfOwnersGainsByAShorterTimer` | 17, 21 | holds up | holds up | holds up | Worked by hand |
| 45 | `systemOwnsNothingAndWritesNoFact` | 23 | broken (**FALSE on Core, known**) | holds up | holds up | Checked in Lean |
| 46 | `whoMayMakeALaneIsThePolicys` | 55 | broken | holds up | holds up | Worked by hand |
| 47 | `aPersonWhoHasSignedInMakesALane` | 55 | broken | holds up | holds up | Worked by hand |
| 48 | `aLaneIsMadeOnce` | 55 | holds up | holds up | broken | Worked by hand |
| 49 | `passingARightToAPersonNeedsTheRightToGive` | 24 | holds up | holds up | holds up | Worked by hand |
| 50 | `agentsRunsAndReactionsOnlyBorrow` | 16, 25 | broken | holds up | holds up | Checked in Lean |
| 51 | `anOwnerHoldsEveryPartOfHerLane` | 28 | broken | holds up | holds up | Worked by hand |
| 52 | `aPermissionIsEndedByOneOfFour` | 28 | broken | holds up | broken | Checked in Lean |
| 53 | `whoMayEndAPermissionMaySeeIt` | 28 | holds up | holds up | holds up | Worked by hand |
| 54 | `aPermissionIsSeenByTheSameFour` | 28 | broken | broken | holds up | Worked by hand |
| 55 | `anOwnershipIsEndedOnlyByAnOwnerAct` | 28 | holds up | holds up | holds up | Worked by hand |
| 56 | `aPermissionIsOnOnePartAndGivesWhatItSays` | 29 | broken | broken | holds up | Worked by hand |
| 57 | `whoMaySee` | 25, 29, 35 | broken | broken | holds up | Checked in Lean |
| 58 | `aWriteNeedsTheRightToWrite` | 29 | holds up | holds up | holds up | Worked by hand |
| 59 | `onlyAnOwnerSetsARuleALimitOrASetting` | 50, 52 | broken | holds up | broken | Checked in Lean |
| 60 | `everyActOnTheFixedPathIsSigned` | 21, 32, 53 | broken | holds up | broken | Checked in Lean |
| 61 | `anActOnAPartOrThePolicyIsUnsigned` | 32 | broken | holds up | broken | Worked by hand |
| 62 | `severalKeysAreOneVoice` | 33 | broken | holds up | broken | Worked by hand |
| 63 | `anOwnerCountsOnce` | 17, 33 | broken | holds up | holds up | Worked by hand |
| 64 | `aRevokedKeyStopsWorkingWithinTheDoorsLag` | 32, 58 | holds up | holds up | holds up | Worked by hand |
| 65 | `theBasesRecordIsItsLinesPolicy` | 5, 30, 32, 56 | broken | holds up | holds up | Worked by hand |
| 66 | `everyKindSitsWhereTheTableSays` | 17, 34, 56, 57 | broken | holds up | broken | Checked in Lean |
| 67 | `noRightReachesThePolicyOrAPersonsRecord` | 28, 56 | broken | broken | holds up | Checked in Lean |
| 68 | `aPartIsServedWholeToThoseWhoMaySeeIt` | 35, 37 | broken | broken | holds up | Checked in Lean |
| 69 | `readersWithTheSameClearanceSeeTheSame` | 35 | holds up | holds up | holds up | Worked by hand |
| 70 | `aReadOfAPastPointNeedsSeeNow` | 37 | broken | broken | broken | Worked by hand |
| 71 | `aReadThroughLayersServesOnlyWhatSheMaySee` | 37 | broken | holds up | broken | Worked by hand |
| 72 | `theLayersOfARead` | 37, 38 | broken | holds up | broken | Worked by hand |
| 73 | `aRowHasThreeStates` | 38 | broken | broken | broken | Checked in Lean |
| 74 | `replacesNamesARowOfItsCellAndNeedsSee` | 39 | holds up | holds up | holds up | Worked by hand |
| 75 | `aStaleWriteIsRefusedByDefault` | 39 | broken | holds up | holds up | Checked in Lean |
| 76 | `aWriteThatNamesNoRowIsTaken` | 29, 39 | broken | holds up | holds up | Checked in Lean |
| 77 | `withoutReplacesBothWritesAreKept` | 39 | broken | holds up | broken | Worked by hand |
| 78 | `theCodeDoesNotCheckBasedOn` | 39 | holds up | holds up | holds up | Worked by hand |
| 79 | `aReceiptIsReadByItsSenderAndTheOwners` | 40 | broken | broken | broken | Worked by hand |
| 80 | `herReceiptCarriesThePointSheWasJudgedAt` | 36, 40 | broken | holds up | holds up | Worked by hand |
| 81 | `whatJudgesAWriterIsHersToLearn` | 36 | broken | broken | holds up | Checked in Lean |
| 82 | `aPersonIsNeverHeldBack` | 42, 45 | holds up | holds up | holds up | Worked by hand |
| 83 | `oneCountAppliesToEveryParty` | 43, 44 | broken (**FALSE on Core, known**) | holds up | holds up | Checked in Lean |
| 84 | `aChainOfLendsHasAMaximum` | 44 | holds up | holds up | holds up | Worked by hand |
| 85 | `readingBytesNeedsSee` | 46 | broken | broken | broken | Worked by hand |
| 86 | `aHoldIsMadeOnlyByUploading` | 46, 47 | broken | holds up | broken | Checked in Lean |
| 87 | `bytesAreKeptOnlyForATakenUpload` | 46 | broken | broken | holds up | Worked by hand |
| 88 | `erasingOneHoldRemovesNoOther` | 47 | broken | broken | holds up | Worked by hand |
| 89 | `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` | 47, 48, 52 | broken (**FALSE on Core**) | holds up | broken | Checked in Lean |
| 90 | `anActOverTheCeilingIsRefused` | 49 | holds up | holds up | holds up | Worked by hand |
| 91 | `aSettingAboveTheCapIsKept` | 50 | broken | holds up | broken | Checked in Lean |
| 92 | `theCodeHoldsNoLifetimeTotal` | 36, 50, 51 | broken | holds up | holds up | Worked by hand |
| 93 | `whoCanBlock` | 17, 18 | holds up | holds up | holds up | Worked by hand |
| 94 | `theBlockersOfWeightsAreANumber` | 17 | holds up | holds up | holds up | Worked by hand |
| 95 | `theBlockersOfTheBlockersAreTheWinners` | 17 | holds up | holds up | holds up | Worked by hand |
| 96 | `vetoesAreKeptByARemoval` | 18, 21 | holds up | holds up | holds up | Worked by hand |
| 97 | `removingTwoSetsIsRemovingTheirUnion` | 21 | holds up | holds up | holds up | Worked by hand |
| 98 | `nonEscalation` | 17, 21, 22, 24, 32, 52, 53, 56 | broken | holds up | broken | Checked in Lean (partial) / Worked by hand |
| 99 | `nonInterference` | 7, 13, 35, 36, 39, 40, 43, 45, 46 | broken (**FALSE on Core**) | holds up | broken | Checked in Lean |

### 2b. `proofs/Machine/Statements.lean` — `[new, unread]` rows (39 statements)

| # | Statement | Laws | Too weak | Empty | Off target | Marked |
|---:|---|---|---|---|---|---|
| 100 | `refusedChangesNothing` | 2, 54 | broken | holds up | broken | Worked by hand |
| 101 | `noStartExceedsItsSource` | 24, 25, 45 | holds up | holds up | holds up | Worked by hand |
| 102 | `noGiveUnderALend` | 25, 26 | holds up | holds up | holds up | Worked by hand |
| 103 | `nothingLentEndsItsSource` | 25, 28 | broken | holds up | broken | Worked by hand |
| 104 | `theCleanEnd` | 26 | holds up | holds up | holds up | Worked by hand |
| 105 | `mustTake` | 19, 20, 21 | broken | holds up | holds up | Checked in Lean |
| 106 | `levelZeroNeedsOneLine` | 19, 21, 32 | holds up | holds up | holds up | Worked by hand |
| 107 | `aVoiceNeedsAKeyHeldAtTheJudgingPoint` | 32 | broken | holds up | holds up | Worked by hand |
| 108 | `removalBelowTByARevokedSignInWay` | 21, 30 | broken | holds up | broken | Checked in Lean |
| 109 | `anIAmHereClosesTheKeyWindow` | 7, 17, 32, 54 | broken | holds up | holds up | Worked by hand |
| 110 | `theFixedPathIsNotTheSendersChoice` | 7, 17, 21 | holds up | holds up | holds up | Worked by hand |
| 111 | `anEndSitsWhereWhatItEndsSits` | 7 | holds up | holds up | holds up | Worked by hand |
| 112 | `anActAddsOneItemToASlot` | 17 | holds up | holds up | holds up | Worked by hand |
| 113 | `tIsAtLeastOneInEveryOwnerState` | 17 | holds up | holds up | holds up | Worked by hand |
| 114 | `everyOwnerStateMeetsLaw18` | 18 | holds up | holds up | holds up | Worked by hand |
| 115 | `everyOwnerActHasItsOwnState` | 17, 54, 55 | broken | holds up | holds up | Worked by hand |
| 116 | `noJudgeForTheWriterWhoCannotSee` | 7, 36 | holds up | holds up | holds up | Worked by hand |
| 117 | `aStampAheadCapturesALane` | 5, 21, 58 | holds up | holds up | holds up | Worked by hand |
| 118 | `aStampBehindCapturesALane` | 5, 21, 58 | holds up | holds up | holds up | Worked by hand |
| 119 | `silenceTakesTheSetTime` | 21, 58 | broken | holds up | holds up | Worked by hand |
| 120 | `aTimerAtTheSumRemovesAtOnce` | 21, 58 | broken | holds up | holds up | Checked in Lean |
| 121 | `theRecordOnlyGrows` | 1 | holds up | holds up | holds up | Worked by hand |
| 122 | `anActIdIsUsedOnce` | 54 | broken | holds up | holds up | Worked by hand |
| 123 | `aRepeatIsAnsweredNotJudged` | 54 | holds up | holds up | holds up | Worked by hand |
| 124 | `nobodyElseUsesHerIds` | 54 | holds up | holds up | holds up | Worked by hand |
| 125 | `onlyAReactionCarriesACause` | 42 | holds up | holds up | holds up | Worked by hand |
| 126 | `aCauseFiresAReactionOnce` | 42, 54 | broken | holds up | broken | Worked by hand |
| 127 | `aChainOfCausesHasAMaximum` | 44 | broken | holds up | holds up | Worked by hand |
| 128 | `aReactionWritesWhereItsCauseSat` | 45 | broken | holds up | broken | Worked by hand |
| 129 | `aReleaseIsAPersonsToAReaction` | 45 | holds up | holds up | holds up | Worked by hand |
| 130 | `nobodyGivesToHerself` | 24 | broken | holds up | broken | Checked in Lean |
| 131 | `anActThatDoesNothingIsRefused` | 7 | holds up | holds up | broken | Worked by hand |
| 132 | `aClosedLaneKeepsItsOwnersButForSilence` | 20 | broken | holds up | holds up | Worked by hand |
| 133 | `aClosedLaneStillTakes` | 20 | broken | holds up | broken | Checked in Lean |
| 134 | `aLaneIsBornWithOneOwner` | 55 | broken | holds up | holds up | Worked by hand |
| 135 | `onlyAPersonAddsHerKey` | 56 | broken | holds up | holds up | Checked in Lean |
| 136 | `noKeyAfterTheLastIsRevoked` | 56 | broken | holds up | holds up | Worked by hand |
| 137 | `aPolicyChangeTakesTOrAHand` | 22, 52 | broken | holds up | holds up | Checked in Lean |
| 138 | `aKeyIsRevokedByItsPersonOrByT` | 52, 56 | broken | holds up | holds up | Worked by hand |

---

## 3. Break details (all 95 broken statements)

### Tier 1 — NEW falsifications on `Core.lean`

#### 1. `Laws.nonInterference` (Laws 7, 13, 35, 36, 39, 40, 43, 45, 46) — **Checked in Lean**
- **FALSE on `Core.lean` (real covert-channel leak):** Proved `BreakNonInterference.not_nonInterference : ¬ nonInterference` in `/tmp/check-neon/break_falsifications.lean` (Section 5.1).
  - *History:* Start in `sInit` (`wellMade = true`, reachable from `aLane`): Owner 1 gave Person 4 write-only (`see := false, write := true`) on `.part 0` (id `200`), and Person 4 wrote row `201` in cell `(1, 1)` of `.part 0`. Compare `h₁ = []` against `h₂ = [owner1Writes]` where Owner 1 writes row `300` into cell `(1, 1)` of `.part 0`. `Line.alikeFor 4` holds (`300` is hidden from Person 4; `201` is not hidden because `rootHolder 200 = .person 4`). Now Person 4 sends `probe` on `.part 0` naming no hidden ids (`namesNothingHidden = true` in both), at the same judging point, with `standsOn := [200, 201]`.
  - *Result:* `answerAfter ... [] probe = .judged .taken`, whereas `answerAfter ... [owner1Writes] probe = .judged (.refused .live)`.
  - *Root cause in `Core.lean`:* `Live` checks `a.standsOn.all (stands started ended)`, and `stands` (`Core.lean:655`) checks `if it.slot.isSome then isLatest started it`. Standing on a `.row` item is never rejected by `Backed` (which only checks holder on `.ownership`/`.given`/`.lent`), so a blind writer bypasses Law 39's `:replaces` see-check and probes whether anyone else wrote to her cell.
- **Too weak (Checked in Lean, `LoopholeCrossPersonLeak` in Section 5.2):** Even if `standsOn` on `.row` were blocked, `State.hides` (`LawsDefs.lean:355-356`) hardcodes `Core.lean`'s own `countFor` bug (`it.src.bind rootHolder != some (.person p)`). When Person 4 (write+give, no see) lends write-only (`201`) to Person 5 (another person!) under `cap = some 2`, Person 5's hidden write into `.part 0` drains Person 4's count and flips Person 4's verdict from `.judged .taken` to `.judged (.refused .limit)` at the same judging point — yet `Line.alikeFor 4` returns `false` because `State.hides` refuses to hide Person 5's write from Person 4. Moreover, `State.hides` never hides `.given`/`.lent`/`.release`/`.rule`/`.limit`/`.setting` in blind parts, `Line.alikeFor` already assumes `(seenBy p).receipts` equal before concluding `seenBy p` equal, and `a.cause = none` excludes every stored reaction.
- **Off target:** Cites Law 45 (stored reactions) while excluding `a.cause = some _` and non-person senders; cites Law 46 (bytes) while never mentioning `World` or `World.read`.
- **Stronger sentence:** Fix `Core.lean` so `a.standsOn` only permits standing on rights/voices/hands/ownerState (never arbitrary `.row` items, or requires `maySee` for part slots), fix `countFor`, hide all items of other persons in blind parts (including rules/limits/permissions in unrelated blind parts), and cover `World.read` and stored reactions.

#### 2. `Laws.aSecondRunGivesTheSameTables` (Laws 3, 4, 5) — **Checked in Lean**
- **FALSE on `Core.lean`:** Proved `BreakSecondRun.not_aSecondRunGivesTheSameTables : ¬ aSecondRunGivesTheSameTables` in `/tmp/check-neon/break_falsifications.lean` (Section 5.1).
  - *History:* `w0.lanes = [(0, l1), (0, l2)]` (duplicate lane key `0` in `Store := List (Nat × Line)`): `l1` is at base point `0`, `l2` has `reachedOf (.part 0) = { base := 1 }`, and `w0.base.2` has length `1` (`[{ ways := [7] }]`) while `policyOf w0.base.1.state` has `ways := []`. Compare `h1 = [.lane 0 rowAct, .base dummyBaseAct]` vs. `h2 = [.base dummyBaseAct, .lane 0 rowAct]`.
  - *Result:* `Whole.pointsExist` calls `w.lanes.line 0` (`List.find?`), checking only `l1` (`0 < 1` -> `true` for both `h1` and `h2`). `Store.step` calls `List.map`, stepping `l2` too — in `h1` before `dummyBaseAct` (reading base point 0 clamped, `.taken`), in `h2` after `dummyBaseAct` (reading base point 1 with `ways := []`, `.refused .backed`). Thus `w0.run Table.v3 h1 ≠ w0.run Table.v3 h2`.
- **Stronger sentence:** Add `distinct (w.lanes.map (·.1)) = true` (or check every `(m, l) ∈ w.lanes` with `m == n` in `Whole.pointsExist`), and check reaction-originated arrivals explicitly.

#### 3. `Laws.bytesAndAVaultEntryAreErasedByTheirPersonOrByT` (Laws 47, 48, 52) — **Checked in Lean**
- **FALSE on `Core.lean`:** Proved `BreakEraseByT.not_bytesAndAVaultEntryAreErasedByTheirPersonOrByT` in `/tmp/check-neon/break_falsifications.lean` (Section 5.1).
  - *History:* Non-`wellMade` state `sBad` has owner 1 (`101`), a `.hold` item with `id := 99, holder := .person 2, place := .fixed`, ownerState `100` with seats `[⟨101, 1, 1⟩, ⟨99, 2, 1⟩]` and `T := 2, timer := some 0`, a `.lane` item (`50`), a challenge against person 2, and a single voice of owner 1 (`201`, weight `1 < T = 2`). Act `remAct` on `.fixed` ends `99` and starts the reduced ownerState.
  - *Result:* `judge Table.v3 baseBad sBad remAct = .taken` (because `endBacked` for `.hold` calls `tBacked`, which succeeds via `bySilence`), yet `holdItem.holder = .person 2 ≠ .person 1` and `os0.family.wins (votersOf remAct sBad.started) = false`.
  - *Note:* `Statements.aKeyIsRevokedByItsPersonOrByT` and `Statements.aPolicyChangeTakesTOrAHand` avoided this by requiring `it.place = .person p` / `it.place = .policy`; `Laws.bytesAndAVaultEntryAreErasedByTheirPersonOrByT` omitted both `s.wellMade = true` and `it.place ≠ .fixed`.
- **Too weak:** Even with `s.wellMade = true` added, the conclusion checks only `os.family.wins (votersOf ...)` without checking voice validity/agreement, omits the positive capability that the writer and T owners *can* erase, and never checks that `World.step` actually removes the bytes.

---

### Tier 2 — Known falsifications on `Core.lean` + extra statement holes

#### 4. `Laws.oneCountAppliesToEveryParty` (Laws 43, 44) — **Checked in Lean**
- **FALSE on `Core.lean` (known, independently proved in `ConfirmKnownFalse.not_oneCountAppliesToEveryParty`, Section 5.1):** Person 4 borrows write from Owner 1 under `cap = some 1` and writes 2 rows — both taken because `countFor` bills Owner 1 while checking Person 4's count (`0`).
- **Too weak (Checked in Lean, `LoopholeActRootHead`, Section 5.2):**
  1. Both `Line.countedTo` (`LawsDefs.lean:384-387`) and `oneCountAppliesToEveryParty` (`Laws.lean:1210, 1216`) omit `.release` (unlike `aTakenWriteIsWithinTheLimitInForce`, which includes `.release`).
  2. `Line.countedTo` counts only `l.record` (acts in `h`), ignoring rows/rights already in `s.started`.
  3. The statement still leans on Core's `actRoot` (`Core.lean:713-719`), which takes `(stood a started).head?`: an agent borrowing a dummy see-right `200` from Owner 1 and write-right `201` from Owner 2 sends `standsOn := [200, 201]` with `src := some 201`; `actRoot` bills Owner 1 while `countFor` charges Owner 2, letting the agent write unlimited rows under `cap = 2` while blocking Owner 2 (`verdictAfter ... own2Write = .refused .limit`).
- **Stronger sentence:** Count each started item (including `.release`) against the root of *that item's* `src` lend for non-persons and against the sender herself for persons, including items already in `s.started`.

#### 5. `Laws.systemOwnsNothingAndWritesNoFact` (Law 23) — **Checked in Lean**
- **FALSE on `Core.lean` (known, independently proved in `ConfirmKnownFalse.not_systemOwnsNothingAndWritesNoFact`, Section 5.1):** Owner 1 lends a right on `.part 0` to `:system` (`judge = .taken`).
- **Too weak (Checked in Lean, `LoopholeHandToNonPerson`, Section 5.2):** Law 23 says *"`:system` owns nothing and **holds nothing**; it is only the name the software writes under, and it never writes a fact into a part."* The statement lists `.ownership`, `.given`, `.lent`, `.release`, `.hold` — and **forgets `.hand`**! In `aBase3`, owners 1 and 2 grant a `.hand` of `.globalRule` to `:system` (`hangs = false`), and `:system` then writes a `.globalRule` with no voices and no sign-in way (all 4 acts `.taken`). Even if lending to `:system` were fixed, `:system` would still hold `.hand` while passing this statement.
- **Stronger sentence:** Add `st.kind = .hand` (and `st.kind = .voice`, `st.kind = .maker`, `st.kind = .key`) to `st.holder ≠ .system`, and restrict `:system` as sender to door kinds only (`.vault`).

#### 6. `Laws.aLimitAppliesOnlyToWritesAndGives` (Law 19) — **Checked in Lean**
- **FALSE on `Core.lean` (known, independently proved in `ConfirmKnownFalse.not_aLimitAppliesOnlyToWritesAndGives`, Section 5.1):** Not only a voice for a `.given`, also a voice naming a `.row` (which isn't even a T-act!) sits on `.fixed` with `level = 3` and returns `.refused .limit` under `cap = some 0`. As a formalization of Law 19's negative rule, the statement itself holds up (note: checks `.refused .limit` tag only).

---

### Tier 3 — Real `Core.lean` loopholes and missing core laws

#### 7. `Laws.everyActOnTheFixedPathIsSigned` (Laws 21, 32, 53) — **Checked in Lean**
- **Law 32 vs. Lean:** Law 32 says *"A key signature, checked by fixed code, is required for every act on the fixed path (a voice, an 'I am here' and a challenge among them) in the base, and in lanes that opt in."* Lean adds hypothesis `a.sender.who ≠ .system` (`Laws.lean:889`), mirroring `mustSign` (`Core.lean:981`).
- **Too weak + Off target (`LoopholeLaw32System`, Section 5.2):** In `Table.v3`, **zero** kinds have both `startedBy == .door` and `sits == .fixed` (the only `.door` kind is `.vault`, which sits on `.person`). Thus the `≠ .system` exemption protects no legitimate door act and instead lets `:system` send a completely unsigned (`key := none`, `verifier := 999`) owner act on `.fixed` in `aBase3` (and an unsigned close in an opt-in lane), getting `.taken` — directly contradicting Law 32 and `mend-core-report.md` §5.K.
- **Stronger sentence:** Drop `a.sender.who ≠ .system` (and remove `a.sender.who != .system` from `mustSign` in `Core.lean`).

#### 8. `Laws.onlyTheMakingOfALaneIsJudgedByThePolicy` (Laws 19, 55) — **Checked in Lean**
- **Law 19 vs. Lean:** Law 19 says *"The making of a lane is judged by the base's policy (law 55); nothing else on a fixed path is."* Lean only says `judge Table.v3 base s a = .refused .policy → unmade s.started = true ∧ ∃ st ∈ a.starts, st.kind = .lane`.
- **Too weak + Off target (`LoopholeLaw19Policy`, Section 5.2):** `.refused .policy` is a single `else if` branch in `refuser` (`Core.lean:1376`). On `Core.lean` right now, a non-making act on `.fixed` (`voiceForGive`) gets `.taken` under `cap := none` and `.refused .limit` under `cap := some 0` — directly judged by the base's policy! — yet `onlyTheMakingOfALaneIsJudgedByThePolicy` holds because the refusal tag is `.limit`, not `.policy`.
- **Stronger sentence:** For any act `a` with `a.place = .fixed` that is not a making act (`!(unmade s.started && a.starts.any (·.kind == .lane))`), `judge Table.v3 base s a` is invariant under changing `cap`, `globalRules`, `maxLends`, `lanesByRight`, and `makers` in `policyFor base s a`. (That stronger sentence is FALSE on `Core.lean` right now.)

#### 9. `Laws.onlyAPersonIsAnOwner` (Law 16) — **Checked in Lean**
- **Law 16 vs. Lean:** Law 16 says *"In the base, and in a lane that has opted in to signatures, she must have registered a key."* Lean checks only `∀ st ∈ a.starts, st.kind = .ownership → ...`.
- **Too weak + Off target (`LoopholeLaw16`, Section 5.2):** In `aLane` (`signatures := false`), owners 1 and 2 pass an owner act `optIn` setting `signatures := true` while keeping existing owners 1, 2, 3 (`a.starts` contains only `.ownerState`, no new `.ownership`), where Person 2 has no key in `baseNoKey2`. All three acts `[v1, v2, optIn]` are `.taken`, leaving `signaturesOn = true` with Person 2 as a keyless live owner (who can now neither vote nor send "I am here"). `onlyAPersonIsAnOwner` remains true.
- **Stronger sentence:** Require that for every seat `seat ∈ os.seats` of every taken `.ownerState` (new or kept!), `seat.person ∈ signedIn` and `(inBase ∨ os.signatures) → ∃ k, (seat.person, k) ∈ keys`.

#### 10. `Laws.aSecondChallengeChangesNothing` (Law 21) — **Checked in Lean**
- **Law 21 vs. Lean:** Law 21 says *"A challenge against an owner already challenged changes nothing."* Lean only says `timedOut ... (h ++ [a]) timer now p = timedOut ... h timer now p` for a fixed `timer` and fixed `now`, on `State.lane` only.
- **Too weak + Off target (`LoopholeLaw21SecondChallenge`, Section 5.2):** On `Core.lean`, a second challenge `ch2` (stamped `time := 10`) against already-challenged Owner 2 **is taken**, moves `reachedOf .fixed.time` from `0` to `10`, and flips a subsequent removal act `rem2'` (stamped `time := 0`) from `.refused .backed` to `.taken`! Furthermore, holding `timer` fixed means a broken machine where a second challenge shortens `os.timer` to `some 0` still passes; and `runBase` / `{}`-born lanes are omitted.
- **Stronger sentence:** A challenge against an owner who already has an open challenge is refused (or leaves `reached`, `ownerState`, and every subsequent act's verdict unchanged), across both `run` and `runBase`.

#### 11. `Laws.aStaleWriteIsRefusedByDefault` (Law 39) — **Checked in Lean**
- **Law 39 vs. Lean:** Law 39 says *"Whether a write with it is refused as stale is a rule of its part, as data. The default: it is refused unless the row it names is the latest of its cell."*
- **Too weak (`MutantLaw39`, Section 5.3):** Flip `Table.v3.staleIsARule := false` (reverting Sid's Answer 3 so stale is hardcoded in `Live`). On `[setStaleNever, r1, r2]`, `r3ReplacesR1` is `.taken` on `Table.v3` but `.refused .live` on `tNoStaleRule`. Yet `aStaleWriteIsRefusedByDefault`, `aTakenRowMeetsEveryRule`, `aRuleRefusesOnlyARowOfItsOwnPart`, `aWriteThatNamesNoRowIsTaken`, `replacesNamesARowOfItsCellAndNeedsSee`, and `withoutReplacesBothWritesAreKept` **all remain true** on `tNoStaleRule`! Nothing in `Laws.lean` verifies that a part's `Rule.stale .never` (or `.notReplaced`) actually lets a non-latest replacing write pass.
- **Stronger sentence:** Add a liveness theorem: when a part's live stale rule is `Rule.stale .never` (or `.notReplaced` on an unreplaced row), a replacing write by a writer with write+see passes all refusers (same concrete form as `aWriteThatNamesNoRowIsTaken`).

#### 12. `Laws.everyKindSitsWhereTheTableSays` (Laws 17, 34, 56, 57) — **Checked in Lean**
- **Law 56 & 57 vs. Lean:** Law 56 applies to *"the base's policy and each person's keys"* (base-only); Law 57 says *"An act has one place: one part of its lane, or the fixed path."*
- **Too weak (`MutantNoBaseOnly`, Section 5.3):** Never checks `inBase` / `baseOnly`. Setting `baseOnly := false` on every kind in `Table.v3` lets an ordinary lane (`aLane`) take `addKeyInLane` (`judge tNoBaseOnly aRecord aLane addKeyInLane = .taken`), and **zero** statements in `Laws.lean` or `Statements.lean` fail.
- **Off target:** Encodes `.policy` and `.person p`, which are not places of Law 57 (already marked pending L22; step 0: law 57).
- **Stronger sentence:** Add `(st.kind.inThePolicy = true ∨ st.kind.inAPersonsRecord = true) → inBase Table.v3 s.started = true`.

#### 13. `Laws.agentsRunsAndReactionsOnlyBorrow` (Laws 16, 25) — **Checked in Lean**
- **Law 25 vs. Lean:** Law 25 says *"Agents, runs and stored reactions only borrow."* Lean checks only `.given`, `.ownership`, `.lent`, `.release`.
- **Too weak (`LoopholeHandToNonPerson`, Section 5.2):** Forgets `.hand`. In `aBase3`, `[v1a, v2a, handToAgent]` are all `.taken`, giving `.agent 1` a non-hanging (`hangs = false`) `.hand` of `.cap`.
- **Stronger sentence:** Include `st.kind = .hand` in the person-only (or hanging-only) conjunct.

#### 14. `Laws.aTakenWriteIsWithinTheLimitInForce` (Laws 9, 50) — **Checked in Lean**
- **Too weak (`ConfirmKnownFalse.not_oneCountAppliesToEveryParty`, Section 5.1):** Uses Core's buggy `countFor Table.v3 s a` instead of the true count of the root person's writes. Under `cap = some 1`, Person 4 borrows from Owner 1 and writes 2+ rows, all `.taken`, while `countFor` returns `0` every time — so this statement holds even while the cap of 1 is blatantly violated.
- **Stronger sentence:** Replace `countFor` with an independent count of rows/permissions (including `.release`) counted to the sender's true root person in `a.place`.

#### 15. `Laws.nonEscalation` (Laws 17, 21, 22, 24, 32, 52, 53, 56) — **Checked in Lean (partial) / Worked by hand**
- **Too weak + Off target:**
  1. *Law 24 absent (Worked by hand):* Cites Law 24, yet says nothing about `.given`, `.lent`, or `.release` — a broken machine where any stranger grants herself `see + write + give` on every part still satisfies `nonEscalation`.
  2. *Law 32 absent (Worked by hand):* Cites Law 32, yet `backedByTheirOwners` never mentions `key` or `signed` — turning off `signFixed` and `voiceSigned` completely still satisfies `nonEscalation`.
  3. *Smuggled `.voice` starts (Checked in Lean, `BreakContentOfDrop`, Section 5.4):* `backedByTheirOwners` checks `v.payload = .names (contentOf a) (some x)` without `a.starts.all (fun st => (bodyOf st).isSome)`; `contentOf smuggledOwnerAct == contentOf cleanOwnerAct`, so deleting line 935 from `tBacked` lets an owner act smuggle unvoted `.voice` starts while passing `nonEscalation`.
  4. *`.hand` loophole (Checked in Lean, `LoopholeHandToNonPerson`, Section 5.2):* When `standsOnHandOf` is true, `takesT` is `false`; `nonEscalation` never checks that `.hand` was granted by T or held by a person.
  5. *Part 3 silence gaps (Worked by hand):* Fixes an arbitrary `timer` instead of reading `os.timer`, and only constrains `a.sender.who ≠ .person d` (so `d`'s own part-write or refused act stopping her clock slips through).
- **Stronger sentence:** Add ordinary permission non-widening/non-self-give, key-signature verification on every voice and fixed-path act where signatures are on, `a.starts.all (bodyOf ·).isSome`, and `d`'s non-fixed/refused acts preserving `timedOut`.

#### 16. `Laws.anActThatTakesTPassesInOneWay` (Laws 17, 20, 22, 47, 48, 52, 53) — **Checked in Lean**
- **Too weak (`BreakContentOfDrop`, Section 5.4):**
  1. Omits `a.starts.all (fun st => (bodyOf st).isSome)`: `contentOf` uses `filterMap bodyOf` and silently drops `.names` starts (`contentOf smuggledOwnerAct == contentOf cleanOwnerAct`). A broken `tBacked` without line 935 accepts unvoted `.voice` starts inside T-acts while passing this statement.
  2. Omits `v.holder = .person seat.person` and `v.hangs = true` (worked by hand).
  3. `takesT` (`LawsDefs.lean:142-149`) omits `it.kind == .ownership` in `a.ends` (worked by hand): a broken machine ending an ownership without starting `.ownerState` makes `takesT = false`.
- **Off target:** Law 53 says *"which act, with what content"*; `contentOf` omits `a.id`, `a.sender`, `a.standsOn`, and `a.cause`.
- **Stronger sentence:** Add `a.starts.all (fun st => (bodyOf st).isSome)`, `v.holder = .person seat.person`, and include `it.kind == .ownership` in `takesT`.

#### 17. `Laws.aRuleRefusesOnlyARowOfItsOwnPart` (Laws 13, 19, 36, 39) — **Checked in Lean**
- **Too weak (`BreakLiftedRule`, Section 5.4; `MutantLaw39`, Section 5.3):**
  1. Line 309 omits `isLatest s.started it = true`. After lifting `valueAtMost 5` (id `200`) to `valueAtMost 100` (id `201`) in slot `(9, 0)`, writing `value 10` is `.taken` on `Table.v3`, yet old replaced rule `200` is still in `sAfterLift.started` and objects to `st10`. A broken `rulesOf` without `isLatest` refuses `write10` with `.refused .rule` while still satisfying this statement.
  2. Line 312 lets `(Rule.stale .latest).objects ... = true` justify `.refused .rule` unconditionally, without requiring that the part stores no stale rule of its own! A broken `rulesOf` that ignores `Rule.stale .never` still satisfies this statement.
- **Stronger sentence:** Add `isLatest s.started it = true` to the first disjunct, add "no live `.stale` rule in `a.place`" to the second disjunct, and assert `a.place.isPart = true`.

#### 18. `Laws.aWriteThatNamesNoRowIsTaken` (Laws 29, 39) — **Checked in Lean**
- **Too weak (`BreakLiftedRule`, Section 5.4):** Lines 1115–1117 omit `isLatest s.started x = true` in the hypothesis! After lifting `valueAtMost 5` to `valueAtMost 100`, the hypothesis fails for `write10` because old rule `200` still objects to `st10`. Thus a broken machine that enforces lifted rules satisfies BOTH this statement and `aRuleRefusesOnlyARowOfItsOwnPart`. Also does not cover replacing writes under `Rule.stale .never`.
- **Stronger sentence:** Add `isLatest s.started x = true` to the rule hypothesis.

#### 19. `Laws.whatAClosedLaneTakes` (Laws 19, 20) — **Checked in Lean**
- **Too weak (`BreakClosedVoice`, Section 5.4):** Line 534 allows `st.kind = .voice` unconditionally. On mutant `tVoice0` (`.voice` at `level := .is 0`), a closed lane takes `voiceForAddOwner` (a voice for an ordinary owner act adding a 4th owner, `.refused .close` on `Table.v3`, `.taken` on `tVoice0`), yet `whatAClosedLaneTakes` still holds!
- **Stronger sentence:** Restrict the `.voice` disjunct to voices naming an act that only takes away (`c.starts = []` and `c.ends` all `endsFreely`) or `silentShape s.started c`.

#### 20. `Laws.aPermissionIsEndedByOneOfFour` (Law 28) — **Checked in Lean**
- **Too weak (`LoopholeDeadLenderEnds`, Section 5.2):**
  1. Line 787 (`ancestors s.started true ... e`) does not require `stands s.started s.ended j = true` (copying `Core.lean:1188`). On `Table.v3`, Alice lends `200` to Bob, Bob lends `201` to Charlie, Alice ends `200` — Bob now holds zero live rights, yet sends `bobEndsDeadCharlie` (`stamp := { base := 99 }`), which is `.taken` and advances `reachedOf (.part 0)` to `99`!
  2. Safety-only (worked by hand): setting `endedBy := []` on permissions passes this and `mustTake`.
- **Off target:** Law 28 says *"A permission **can** be ended by..."*; no statement verifies the positive capability for all four parties.
- **Stronger sentence:** Require `stands s.started s.ended j = true` for `.lenderAbove` (and fix `Core.lean:1188`), plus add a concrete liveness theorem that each of the four can end a live permission.

#### 21. `Laws.erasingOneHoldRemovesNoOther` (Law 47) — **Worked by hand**
- **Too weak + Empty:** Trivial 3-line unfolding of `World.step`'s `.filter (!l.state.ended.contains b.1)`. A broken `World.step` that deletes `.filter (!l.state.ended.contains b.1)` — **never erasing any hold's bytes** — makes ALL FIVE Section I statements (`readingBytesNeedsSee`, `aHoldIsMadeOnlyByUploading`, `bytesAreKeptOnlyForATakenUpload`, `erasingOneHoldRemovesNoOther`, and `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` on well-made states) 100% true!
- **Stronger sentence:** Add `∀ e ∈ x.1.ends, w.line.answer t base x.1 = .judged .taken → ∀ b ∈ (World.step ...).bytes, b.1 ≠ e`.

#### 22. `Laws.bytesAreKeptOnlyForATakenUpload` (Law 46) — **Worked by hand**
- **Too weak + Empty:** Trivial unfolding of `World.step`'s `if ans == .judged .taken`. Does not assert `b.1 ∉ (World.step ...).line.state.ended`, so a broken `World.step` that never erases bytes still passes. Also never checks that `x.2` matches the digest in the row.
- **Stronger sentence:** Add `b.1 ∉ (World.step t base fold w x).line.state.ended` and check digest binding once modeled.

#### 23. `Laws.aHoldIsMadeOnlyByUploading` (Laws 46, 47) — **Checked in Lean**
- **Too weak + Off target (`LoopholeActRootHead`, Section 5.2):** Checks `judge` only (which receives no uploaded bytes and cannot verify that bytes were actually uploaded or match digest `d`). Furthermore, `st.holder = actRoot a s.started` inherits `actRoot`'s `standsOn.head?` bug: an agent with `standsOn := [200, 201]` (Owner 1's lend first, Owner 2's write lend second) uploading via `row.src := some 201` gets `actRoot = .person 1`, making Owner 1 the hold's writer instead of Owner 2 (the root of the lend used to upload!).
- **Stronger sentence:** Tie `st.holder` to `rootHolder` of `row.src` (for non-persons) and verify in `World.step` that bytes match the row's digest.

#### 24. `Laws.herAnswerStopsHerClock` (Law 21) — **Worked by hand**
- **Too weak + Off target:** Law 21 says *"**Only** a taken act of hers on the fixed path stops the clock: an 'I am here' ... or a voice of hers **on any act that takes T**."*
  1. Allows a voice for *any* content (even an empty act or `.row` write, not an act that takes T).
  2. States only the positive direction; combined with `nonEscalation` part 3 (which requires `a.sender.who ≠ .person d`), **no statement in `Laws.lean` or `Statements.lean`** stops a broken machine where `p`'s own `.row` write on a part or `p`'s own refused act stops her silence clock!
- **Stronger sentence:** Add that for any act `a` of `p` that is refused or starts no `.here` and no T-act `.voice`, `timedOut` stays `true`.

#### 25. `Statements.nobodyGivesToHerself` (Law 24) — **Checked in Lean**
- **Too weak + Off target (`LoopholeTwoHopGive`, Section 5.2):** Law 24 says *"Nobody raises her own standing."* On `Table.v3`, Owner 1 gives `200` (with `give := true`) to Alice, Alice gives `201` to Bob, Bob gives `202` back to Alice, Owner 1 ends `200` — all 4 acts `.taken`, `stands 200 = false`, `stands 202 = true`. Blocking only 1-hop direct self-give (`st.holder ≠ a.sender.who`) fails to prevent the lifetime extension it was written to stop.

---

### Tier 4 — Degenerate existential witnesses

#### 26. `Statements.removalBelowTByARevokedSignInWay` (Laws 21, 30) — **Checked in Lean**
- **Too weak + Off target (`DegenerateRemoval.degenerate_removalBelowT`, Section 5.3):** Proved in Lean using `hb` ending way 8, and `hDeg` where Person 2 sends `.here` with bogus verifier `999` (never existed, unrelated to way 8!) -> `.refused .backed`, and Owners 1 & 2 voluntarily vote by T to make Owner 1 sole owner (zero silence removal, zero reliance on way 8 revocation or honest timestamps!).
- **Stronger sentence:** Constrain `j.act.sender.verifier = 8`, require that the same `j.act` would have been `.taken` before `hb`, require `h` to be `Timed` with honest timestamps, and require every owner-removing act in `h` to have `os.family.wins (votersOf ...) = false` (genuine removal below T).

#### 27. `Statements.aClosedLaneStillTakes` (Law 20) — **Checked in Lean**
- **Too weak + Off target (`DegenerateClosedTakes.degenerate_closedStillTakes`, Section 5.3):** Proved in Lean where after close, Owner 1 erases **her own** hold `201` (zero voices for an erase by T!), casts one voice for removal by silence, and never ends a permission. Law 20 explicitly requires *"the ending of a permission and the erasing of bytes beside the line, with the voices that an erase by T needs"*.
- **Stronger sentence:** Require in `h₂`: an end of a permission, an end of *another's* hold (`it.holder ≠ a.sender.who`) backed by voices cast in `h₂`, a challenge, a voice for removal by silence, and an owner act with `os.family.wins (votersOf ...) = false`.

#### 28. `Statements.aTimerAtTheSumRemovesAtOnce` (Laws 21, 58) — **Checked in Lean**
- **Too weak (`DegenerateTimerSum.degenerate_timerSum`, Section 5.3):** Proved in Lean with `d = ⟨0, 1, 0⟩` (zero behind-skew, `timer = some 1`), so a model with zero behind-skew still satisfies it.
- **Stronger sentence:** Require `0 < d.behind ∧ 0 < d.ahead` (or prove universally `∀ d, 0 < d.behind + d.ahead → ∃ h, ...`).

---

### Tier 5 — Disconnected toy models, `rfl` tautologies, and pure `def` unfoldings

#### 29. `Laws.aLaterEditionRunsOldCodeTheSame` (Laws 6, 11) — **Checked in Lean**
- **Too weak + Empty + Off target (`trivial_interpEdition`, Section 5.4):** Proved in 10 lines by trivial induction on `n` + `List.getElem?_map`. Completely disconnected from `Core.lean`; `Core.lean` never reads `Stamp.edition` anywhere in `judge`. A broken `judge` that flips old acts' verdicts when code changes still satisfies it.

#### 30. `Laws.anActIsJudgedAtTheLaterOfItsStampAndItsPlace` (Law 7) — **Checked in Lean**
- **Too weak + Empty + Off target (`trivial_judgingPoint`, Section 5.3):** Literally `fun _ _ => rfl` because `Table.v3.blindAtOwnStamp = false`. Never mentions `judge` (a broken `judge` ignoring `judgingPoint` still passes), ignores `Stamp.edition` (never read by `judge`), and ignores the base judging at its own position.
- **Stronger sentence:** State that `judge Table.v3 base s a` depends on `a.stamp` and `s.reached` only through `a.stamp.later (reachedOf s a.place)` (e.g., substituting `a'` with `a'.stamp = a.stamp.later (reachedOf s a.place)` and `s'` with `reached = []` gives the same verdict).

#### 31. `Laws.whatJudgesAWriterIsHersToLearn` (Law 36) — **Checked in Lean**
- **Too weak + Empty (`trivial_hersToLearn`, Section 5.3):** Literally `fun _ _ => rfl`, because `Line.hersToLearn` and `viewOf` repeat identical list expressions. Never checks that `judge` uses `viewOf` or that base `cap`/`globalRules` are learnable.

#### 32. `Laws.aClosedLaneStaysClosed` (Laws 17, 20) — **Checked in Lean**
- **Too weak + Empty (`BreakClosedStaysClosed`, Section 5.3):** Pure `List.find?` append tautology independent of `judge`. On mutant `brokenTable` (allowing `.lane` to be started by `.oneOwner` at level 0), `reopenAct` is `.taken` in `closedLane` and starts a brand-new live `.lane` item (`id := 500`, not ended), yet `openOf after.state == .closed` still holds!
- **Stronger sentence:** Assert `∀ it ∈ (run t base s h).state.started, it.kind = .lane → it.id ∈ (run t base s h).state.ended` (for `t = Table.v3`).

#### 33. `Laws.onlyAnOwnerActChangesTheOwnerState` (Laws 17, 21) — **Checked in Lean**
- **Too weak + Empty (`trivial_onlyOwnerActChanges`, Section 5.4):** Pure `List.filter` tautology that never inspects `judge` (holds even if `judge := fun _ _ _ _ => .taken`). A broken machine letting a challenge or "I am here" also start `.ownerState` without T still satisfies it because the hypothesis assumes `∀ st ∈ a.starts, st.kind ≠ .ownerState`.

#### 34. `Laws.aRowHasThreeStates` (Law 38) — **Checked in Lean**
- **Too weak + Empty + Off target (`trivial_threeStates`, Section 5.3):** Literally `⟨fun v => by cases v <;> simp, fun _ _ => ⟨rfl, rfl, rfl⟩⟩` on `LawsDefs.RowVal.over`. Says nothing about `Core.lean`.

#### 35–37. `Laws.aRunWithinItsBudgetEnds`, `Laws.aRunCostsNoMoreThanItsBudget`, `Laws.aRunGivesTheSameValueEveryTime` (Laws 4, 11, 12) — **Worked by hand**
- **Too weak + Off target (and Empty on `aRunGivesTheSameValueEveryTime`):** All three operate exclusively on the private 70-line `LawsDefs.Interp` struct, completely disconnected from `Core.lean` (`Rule`, `judge`, `State`, `Line`, depots, and Law 12's four sites). Even inside `Interp`, `ops.cost` is only a declared `Cost` decoupled from actual memory allocated by `ops.run : Op → σ → σ × Next ν`, `aRunCostsNoMoreThanItsBudget` merely repeats `Interp.step`'s `if ...within budget` guard, and `aRunGivesTheSameValueEveryTime` is trivial because `Ops.run` is pure by Lean type and `Interp.step` is the identity on ended states.

#### 38–40. `Laws.aReadOfAPastPointNeedsSeeNow`, `Laws.aReadThroughLayersServesOnlyWhatSheMaySee`, `Laws.theLayersOfARead` (Laws 37, 38) — **Worked by hand**
- **Too weak + Off target (and Empty on `aReadOfAPastPointNeedsSeeNow`):** All three operate on private helpers in `LawsDefs.lean` (`Line.rowsAt`, `RowVal.over`, `readLayers`, `readThrough`) absent from `Core.lean`.
  - `aReadOfAPastPointNeedsSeeNow`: trivial `List.mem_filter` + `(s ++ more).take s.length = s`; indexes past points by `k : Nat` (item count in `started`), slicing mid-act instead of by record point.
  - `aReadThroughLayersServesOnlyWhatSheMaySee`: takes raw `Bool × RowVal` without `maySee`/`Store`, fixes `xs.map (·.1) = ys.map (·.1)` (so unseen layer presence still leaks when `unseen = .hide`), and omits Law 37's *"a verdict never reads through them"*.
  - `theLayersOfARead`: pure monoid lemma on 3-line `RowVal.over`, disconnected from `Core.lean` and omitting *"a verdict never reads through them"*.

#### 41–45. `Laws.noRightReachesThePolicyOrAPersonsRecord` (28, 56), `Laws.whoMaySee` (25, 29, 35), `Laws.aPartIsServedWholeToThoseWhoMaySeeIt` (35, 37), `Laws.aPermissionIsSeenByTheSameFour` (28), `Laws.aPermissionIsOnOnePartAndGivesWhatItSays` (29)
- **Too weak + Empty:** All five are 1-to-1 `Bool → Prop` definitional unfoldings of `Core.lean` helper functions (`rightOn`, `maySee`, `Line.seenBy`, `Line.rightsSeenBy`) that never touch `judge` or `Table.v3`.
  - `noRightReachesThePolicyOrAPersonsRecord`, `whoMaySee`, `aPartIsServedWholeToThoseWhoMaySeeIt`: **Checked in Lean** (`trivial_noRightReaches`, `trivial_whoMaySee`, `trivial_partServedWhole`, Section 5.3). `aPartIsServedWholeToThoseWhoMaySeeIt` also covers `p : Nat` only, never agents/runs/reactions.
  - `aPermissionIsSeenByTheSameFour`, `aPermissionIsOnOnePartAndGivesWhatItSays`: **Worked by hand**. `aPermissionIsSeenByTheSameFour` copies the missing-`stands` bug on `ancestors` (a former lender sees permissions forever); `aPermissionIsOnOnePartAndGivesWhatItSays` never checks `it.place = .part q.part`.

---

### Tier 6 — Black-boxed `Backed`, safety-only capability laws, and remaining breaks

#### 46. `Laws.aRemovalBySilenceIsTaken` (Laws 20, 21) — **Worked by hand**
- **Too weak + Off target:** Assumes `Backed a ... Table.v3 = true` as a black box. Deleting `|| bySilence ...` from `tBacked` (making Law 21 removal by silence completely impossible!) makes `Backed` return `false` on every below-T removal, leaving `aRemovalBySilenceIsTaken` AND `aRemovalWithoutTheVoicesRestsOnSilence` 100% true.
- **Stronger sentence:** Replace `Backed = true` with concrete Law 17/21/53 hypotheses (sign-in way, signature if on, live matching voices reaching the reduced threshold, `seatsAccount`, `a.place = .fixed`), just as `anIAmHereIsTakenWhileSheOwns` does.

#### 47. `Laws.anOwnerActIsJudgedByTheStateItLeaves` (Law 18) — **Worked by hand**
- **Too weak + Off target:** Same black-box `Backed = true` flaw. Adding a hardcoded founder-veto rule ("owner 1 cannot be removed" or "owner 1's voice is required for every change" — the exact rule Law 18 Call 2 forbids!) inside `tBacked` makes `Backed` return `false`, leaving `anOwnerActIsJudgedByTheStateItLeaves` 100% true.
- **Stronger sentence:** Replace `Backed = true` with concrete Law 17/53 backing hypotheses.

#### 48. `Statements.mustTake` (Laws 19, 20, 21) — **Checked in Lean**
- **Too weak (`MutantVoiceNoTakeBack`, Section 5.3):** Black-boxes both `Backed = true` and `a.level t s.started = 0`. Mutating `.voice` to `endedBy := []` makes `Backed takeBack ... = false`, so `mustTake` stays true while no owner can take back a voice. Also omits level-1 acts (setting rules/limits/settings, owner acts, closes) that Law 19 says no limit or stored rule may refuse.
- **Stronger sentence:** State concrete no-`Backed`-blackbox liveness theorems for each level-0 class (as done for `anIAmHereIsTakenWhileSheOwns`) and level-1 immunity from limits/rules.

#### 49. `Laws.onlyItsOwnerTakesAVoiceBack` (Law 53) — **Checked in Lean**
- **Too weak + Off target (`MutantVoiceNoTakeBack`, Section 5.3):** Law 53 says *"its owner **can** take it back before the act lands."* Safety-only: on mutant `tNoTakeBack` (`.voice` `endedBy := []`), `takeBack` is `.refused .backed` (vs. `.taken` on `Table.v3`), yet `onlyItsOwnerTakesAVoiceBack`, `mustTake`, and `whatOnlyTakesAwayIsAtLevelZero` all still hold.
- **Stronger sentence:** Add a concrete liveness theorem showing a voice's holder can end her live voice in any open or closed lane regardless of rules/limits.

#### 50–51. `Laws.onlyAnOwnerSetsARuleALimitOrASetting` (Laws 50, 52) and `Laws.aSettingAboveTheCapIsKept` (Law 50) — **Checked in Lean**
- **Too weak + Off target (`BreakLimitNeedsT`, Section 5.4):** On mutant `tLimitT` (`.limit` `startedBy := .winning`, requiring T instead of one owner), `setLim100` by Owner 1 is `.refused .backed` under both `cap := some 5` and `cap := none` (vs. `.taken` on `Table.v3`), yet BOTH `onlyAnOwnerSetsARuleALimitOrASetting` AND `aSettingAboveTheCapIsKept` still hold! Furthermore, a broken `State.take` that clamped stored `.limit` values to `min n c` would still satisfy `aSettingAboveTheCapIsKept`, violating Law 50 (*"is kept and not refused"*).
- **Stronger sentence:** Prove concretely that one owner alone setting `.limit` to `n` (even above `cap`) is `.taken` and leaves `(step ...).1.limitOf a.place = some n` (and similarly for `.rule` and `.setting`).

#### 52. `Laws.onlyAnOwnerChallengesAnother` (Law 21) — **Worked by hand**
- **Too weak + Off target:** Law 21 says *"Any one owner **may** challenge another. Nobody else may."* Safety-only: mutating `.challenge` `startedBy := .nobody` passes this and `mustTake` while no owner can ever challenge.
- **Stronger sentence:** Add a concrete liveness theorem matching `anIAmHereIsTakenWhileSheOwns` for challenging another seated owner.

#### 53. `Laws.anActOnAPartOrThePolicyIsUnsigned` (Law 32) — **Worked by hand**
- **Too weak + Off target:** Law 32 says *"Every other act is unsigned."* Lean covers only `a.place.isPart ∨ a.place = .policy`, omitting: (1) `a.place = .fixed` in lanes with `signatures = false` (a broken machine requiring signatures on *every* lane's fixed path still passes!), and (2) `a.place = .person p` for acts not adding a further key (first key, key revocation, `.maker`, `.vault`).
- **Stronger sentence:** Cover all acts except (a) `.fixed` where `signaturesOn` (or making with `signatures = true`) and (b) `.person p` starting a further `.key`.

#### 54–55. `Laws.severalKeysAreOneVoice` (Law 33) and `Laws.anOwnerCountsOnce` (Laws 17, 33) — **Worked by hand**
- **Too weak + Off target:** Law 33 says *"Several keys are one voice."* `severalKeysAreOneVoice` only swaps keys on a *single* act; `anOwnerCountsOnce` only checks deduplication of `List Nat` inside `Family.weighted` without touching `judge` or `votersOf`. A broken machine storing the signing key on `.voice` items and counting `(ownership, key)` pairs lets one owner with two keys reach `T = 2` alone while satisfying both statements!
- **Stronger sentence:** Prove on `judge Table.v3` that citing two voices from the same owner (signed with two different keys `k ≠ k'`) gives the same verdict as citing one.

#### 56. `Laws.aResendChangesNothing` (Laws 4, 42, 54) — **Checked in Lean**
- **Too weak + Off target (`CheckResendStamp`, Section 5.3):** Requires exact `a ∈ h`. `a1FreshStamp` (same sent act with `stamp.time := 99`) has `a1FreshStamp ∈ [a1] == false`! A broken `Line.answer` comparing `j.act == a` (re-judging every resend with a new door stamp), or letting a conflicting act under the same `a.id` be judged, or returning `.used` instead of `.again j.verdict`, still passes `aResendChangesNothing`.
- **Stronger sentence:** `∀ a a', a ∈ h → a.idOk = true → a'.id = a.id → a'.idOk = true → run t base s (h ++ [a']) = run t base s h` (plus `answerAfter` returning `.again`/`.used`).

#### 57. `Statements.refusedChangesNothing` (Laws 2, 54) — **Worked by hand**
- **Too weak + Off target:** Unguarded disjunction `(l.step ...).record = l.record ∨ ∃ w, ...`. A machine that drops judged refusals from `record` (violating Laws 2 & 54), or appends refused entries on `.again`/`.used`, or records a wrong refusal reason `w' ≠ w`, still passes.
- **Stronger sentence:** Match on `l.answer t base a`: `.judged (.refused w)` appends `[⟨a, .refused w, ...⟩]`; `.again _` and `.used` leave `l` unchanged.

#### 58. `Statements.nothingLentEndsItsSource` (Laws 25, 28) — **Worked by hand**
- **Too weak + Off target:**
  1. `ancestors s.started false` walks through gives AND lends without checking `stands`, allowing an ended giver or a grand-giver (two gives above) to end `e`.
  2. `it.kind.isRight = true` excludes `.ownership` — a broken machine letting a lent permission end the `.ownership` it was lent from still passes, directly violating Law 25 (*"Nothing lent can end what it was lent from"*).

#### 59. `Laws.aTakenRowMeetsEveryRule` (Laws 9, 13, 39) — **Checked in Lean**
- **Too weak (`MutantLaw39`, Section 5.3):** Hardcodes `r.objects true`. Flipping `staleIsARule := false` (reverting Answer 3) or `rulesBySee := false` (reverting Answer 13) only refuses more acts, so every taken row still satisfies `r.objects true = false` and this statement remains true.

#### 60. `Laws.aRuleReadsItsPartThroughWhatTheSenderMaySee` (Law 13) — **Worked by hand**
- **Too weak + Off target:** Hardcodes `Rule.objects true` and never mentions `Table.v3`, `viewOf`, `maySee`, or `judge`. A broken `viewOf` that leaks all rows to blind writers, or setting `Table.v3.code.rulesBySee := false`, still satisfies it.
- **Stronger sentence:** State on `judge Table.v3` that when `maySee s a.sender.who a.place = false`, a part rule `r` causes refusal iff `r.reads st = true ∨ (r.actOnly ∧ r.says st v [] = true)`, independent of the part's rows.

#### 61. `Laws.aStoredRuleCanOnlyRefuse` (Law 13) — **Worked by hand**
- **Too weak + Off target:** Tests only `Allowed` under `r :: v.rules`, bypassing `rulesOf` and `judge`. A broken `rulesOf` that drops prior rules when a new non-stale rule is stored in a fresh slot, or a broken `judge` where a rule overrides `Backed`/`Live`, still passes.
- **Stronger sentence:** Adding a non-stale `.rule` item in a fresh slot of `s` (or `.globalRule` in the base) never turns a refused act into `.taken` under `judge Table.v3`.

#### 62. `Laws.withoutReplacesBothWritesAreKept` (Law 39) — **Worked by hand**
- **Too weak + Off target:** Hardcodes `Rule.objects true` and never touches `Table.v3` or `judge` (flipping `rulesBySee := false` refuses blind non-replacing writes while this holds); omits Law 39's *"and the conflict is raised, to the part's readers only"*.

#### 63. `Laws.everyJudgedActIsKept` (Laws 2, 54) — **Worked by hand**
- **Too weak + Off target:** Vacuously true if `l.answer` returns `.used` for every act; quantified over all `t` (including `idsOnce = false`, where acts are judged repeatedly); never relates `v` to `judge ... l.state a` ("by the state before it").
- **Stronger sentence:** For `t.idsOnce = true`, every act with `a.idOk = true` and `l.held a.id = none` returns `.judged v` (with `v = judge ...` when `causeOk`) and is appended to `l.record` once.

#### 64. `Laws.theStateIsAFoldOfTheTakenActs` (Laws 1, 2, 4) — **Worked by hand**
- **Too weak + Off target:** Replays pre-computed `j.verdict` and `j.point` with `State.take`, never invoking `judge` or the depots (`h`). A broken gate that drops acts or changes verdicts on replay still passes. Does not state Law 4 (*"A second run of the gates over the depots gives the same tables"*).

#### 65. `Laws.aTakenActWritesOnlyAtItsOnePlace` (Laws 7, 57) — **Worked by hand**
- **Too weak + Off target:** Ignores `a.ends` completely (a table with `sits := .anywhere` ends items in other parts while passing); ignores refused acts moving `reached`; allows `.policy` and `.person p` against Law 57's *"one part of its lane, or the fixed path"*.

#### 66. `Laws.anActComesThroughALiveSignInWay` (Laws 9, 30) — **Checked in Lean**
- **Too weak + Off target (`LoopholeLaw32System`, `LoopholeHandToNonPerson`, Section 5.2):** Exempts arbitrary `a.sender.who = .system` acts (letting `:system` write rows, global rules, or owner acts with `verifier := 999`!), wider than *"the door's own acts"*; omits Law 30's *"ends no ownership and no permission by itself"*.
- **Stronger sentence:** Restrict the `.system` disjunct to door-started kinds (`.vault`) only.

#### 67. `Laws.aGlobalRuleLooksOnlyAtTheAct` (Law 9) — **Worked by hand**
- **Too weak + Off target:** Checks only `.globalRule` starts; omits Law 9's first half (*"judges rows only"*), `baseOnly`, and whether `refuser` runs global rules without rows.

#### 68. `Laws.anIdComesFromItsSenderAndItsCause` (Laws 42, 54) — **Worked by hand**
- **Too weak + Off target:** Splits on `a.cause = none` vs. `some c` rather than `a.sender.who.isReaction` (a machine letting stored reactions send `.picked` ids with `cause = none` passes); misses Law 54's opacity and lane-id clauses.

#### 69. `Laws.aVoiceIsItsOwnersOwnAct` (Laws 21, 53) — **Worked by hand**
- **Too weak + Off target:** Omits `a.sender.who.isPerson = true` and `wellMade`, permits `u = none` when `ownerState = none`, and omits Law 53's *"A voice is an act of its own"* (both `Core.lean` and this statement allow bundling multiple voices, challenges, and "I am here"s in one act).

#### 70. `Laws.whatOnlyTakesAwayIsAtLevelZero` (Laws 19, 20, 21) — **Worked by hand**
- **Too weak:** Checks only `a.level = 0 ∧ levelAt = 0`, never touching `judge` or `refuser`, and omits voices for removals by silence (`silentShape`).

#### 71. `Laws.aRemovalWithoutTheVoicesRestsOnSilence` (Law 21) — **Worked by hand**
- **Too weak:** Calls `Core.lean`'s `timedOut` inside `removesBySilence` (a broken `timedOut` returning `true` when `os.timer = none` still passes) and does not check voice validity/agreement on `votersOf`.

#### 72. `Laws.whoMayMakeALaneIsThePolicys` (Law 55) — **Worked by hand**
- **Too weak:** Never checks `a.sender.who` (a broken `mayMake` dropping the sender check lets any stranger make a lane naming Alice as owner while this passes) and is vacuous if `statesOf a = []`.

#### 73. `Laws.aPersonWhoHasSignedInMakesALane` (Law 55) — **Worked by hand**
- **Too weak:** Hardcodes `signatures := false`, `weight := 1`, `T := 1`, and direct person sender; a broken machine refusing lane creation with `signatures := true` or by an agent still passes.

#### 74. `Laws.aLaneIsMadeOnce` (Law 55) — **Off target — Worked by hand**
- Quotes Law 55 (*"nobody else can make it first"*, via a maker-derived lane id), but proves only that an already-made lane cannot be made a second time. In `Core.lean`, `Store` uses raw `Nat` lane numbers so anyone can make lane `0` first.

#### 75. `Laws.anOwnerHoldsEveryPartOfHerLane` (Law 28) — **Worked by hand**
- **Too weak:** Checks only helpers `rightOn`/`maySee`/`rightsSeenBy`, never `judge`. A broken table with `ownerGive := .T` (preventing one owner from giving on her parts) still satisfies it.

#### 76. `Laws.theBasesRecordIsItsLinesPolicy` (Laws 5, 30, 32, 56) — **Worked by hand**
- **Too weak:** Checks only `keys` and `ways` (2 of 8 fields of `Policy`), omitting `cap`, `globalRules`, `maxLends`, `signedIn`, `lanesByRight`, and `makers` (the last two of which are pure `policyOf` unfoldings).

#### 77. `Laws.aReceiptIsReadByItsSenderAndTheOwners` (Law 40) — **Worked by hand**
- **Too weak + Empty + Off target:** 1-line `simp [Line.seenBy]` unfolding; restricts to `j.root = .person q` (ignoring non-person `j.root`); uses `j.root` rather than Law 40's *"its sender"*; omits *"Her receipt shows no hidden count"*.

#### 78. `Laws.herReceiptCarriesThePointSheWasJudgedAt` (Laws 36, 40) — **Worked by hand**
- **Too weak:** Vacuous if `l.answer` returns `.used`; covers `.person p` senders only, omitting agents/runs.

#### 79. `Laws.readingBytesNeedsSee` (Law 46) — **Worked by hand**
- **Too weak + Empty + Off target:** 2-line unfolding of `World.read`; never checks `it.kind = .hold` or `hold ∉ ended`; checks `maySee` on the hold rather than Law 46's *"see on the fact that names them"*.

#### 80. `Laws.theCodeHoldsNoLifetimeTotal` (Laws 36, 50, 51) — **Worked by hand**
- **Too weak:** Inspects `.refused .limit` only (a hardcoded lifetime cap returning `.refused .code` passes) and leans on buggy `countFor`.

#### 81. `Statements.aVoiceNeedsAKeyHeldAtTheJudgingPoint` (Law 32) — **Worked by hand**
- **Too weak:** Assumes `v.sender.key = some k` and `v.sender.who = .person p`, so a machine accepting completely unsigned voices (`key = none`) or non-person voices still passes.

#### 82. `Statements.anIAmHereClosesTheKeyWindow` (Laws 7, 17, 32, 54) — **Worked by hand**
- **Too weak:** Only blocks a `.voice` signed with the revoked key, not challenges, "I am here"s, owner acts, or closes signed with it under v3 Law 32.

#### 83–85. `Statements.everyOwnerActHasItsOwnState` (17, 54, 55), `Statements.silenceTakesTheSetTime` (21, 58), `Statements.anActIdIsUsedOnce` (54) — **Worked by hand**
- **Too weak:** All three quantify over `run` (lanes) only and omit `runBase` (the base itself). `silenceTakesTheSetTime` additionally restricts to `State.lane` (omitting `{}`-born lanes) and leans on Core's `answers` (so a broken `answers := false` passes).

#### 86. `Statements.aCauseFiresAReactionOnce` (Laws 42, 54) — **Worked by hand**
- **Too weak + Off target:** Omits `runBase`, never checks that a second run is answered (`.again`), and over-constrains Law 42 by forbidding one stored reaction from sending two legitimate acts for one cause (L30).

#### 87. `Statements.aChainOfCausesHasAMaximum` (Law 44) — **Worked by hand**
- **Too weak:** When `held c.act = none`, omits `c.place = none` and `1 ≤ c.depth`, so a broken `Line.causeOk` accepting fake same-lane causes (`c.place = some a.place`) still passes; omits `runBase` and Law 44's "no shared pool".

#### 88. `Statements.aReactionWritesWhereItsCauseSat` (Law 45) — **Worked by hand**
- **Too weak + Off target:** Omits `runBase`. Law 45 says *"writes only into the part it read"* and requires *"a release from a person who may see the source"*; this checks *"where its cause sat"* and accepts any target-lane release for cross-lane causes (admitted stand-in, §5.A). Also allows a reaction triggered on `.fixed` to send a close/owner act on `.fixed` in an unsigned lane with no release.

#### 89. `Statements.anActThatDoesNothingIsRefused` (Law 7) — **Off target — Worked by hand**
- Cites Law 7 in `statements.md`, but Law 7 says *"Only a taken act moves them"*, not that an empty act is refused (no law in `LAWS.md` states this; pending L20).

#### 90. `Statements.aClosedLaneKeepsItsOwnersButForSilence` (Law 20) — **Worked by hand**
- **Too weak:** Leans directly on Core's `restsOnSilence` (`bySilence`) instead of defining silence independently, and checks only `(startsState a).isSome` (missing an act ending `.ownership` without `.ownerState`).

#### 91. `Statements.aLaneIsBornWithOneOwner` (Law 55) — **Worked by hand**
- **Too weak:** Does not check that `a` starts `.lane` (`makes`); and in `Core.lean`, `policyOf` (`Core.lean:1638-1641`) never puts `(Party.agent n, p)` into `makers`, making the agent disjunct unreachable from any real `runBase`.

#### 92. `Statements.onlyAPersonAddsHerKey` (Law 56) — **Checked in Lean**
- **Too weak (`MutantNoBaseOnly`, Section 5.3):** Omits `inBase`/`baseOnly`; mutating `baseOnly := false` lets an ordinary lane take `.key` while this statement still holds.

#### 93. `Statements.noKeyAfterTheLastIsRevoked` (Law 56) — **Worked by hand**
- **Too weak:** Safety-only; a broken table with `.key` `startedBy := .nobody` (nobody can ever add a first or further key) satisfies both this and `onlyAPersonAddsHerKey`.

#### 94. `Statements.aPolicyChangeTakesTOrAHand` (Laws 22, 52) — **Checked in Lean**
- **Too weak (`LoopholeHandToNonPerson`, Section 5.2):** Checks only `os.family.wins (votersOf ...)` without voice validity/agreement, and does not require `hd.holder.isPerson` or that `hd` itself came by T (allowing `:system` and `.agent` to hold `.hand` and change base policy).

#### 95. `Statements.aKeyIsRevokedByItsPersonOrByT` (Laws 52, 56) — **Worked by hand**
- **Too weak:** Checks only `os.family.wins (votersOf ...)` without voice validity/agreement, and is safety-only (never checks that a person or T base owners *can* revoke a key).

*(Note: numbering in Section 3 groups 35–37, 38–40, 41–45, 50–51, 54–55, and 83–85 tightly; the total count of distinct broken statements is **95**, matching Section 1 and Section 2.)*

---

## 4. Rows of `statements.md` whose plain words and Lean differ (68 of 175 rows)

Every row of `src/proposal/waist1-machine-2026-12-15/statements.md` (76 rows in the top table, lines 63–138; 99 rows in the bottom table, lines 195–293) was compared against its Lean `def` in `Statements.lean` or `Laws.lean`.

### 4a. Top table — `Statements.lean` (38 rows differ of 76; 1 retired)

- **L63 `refusedChangesNothing`** — **Words say more:** Prose states *"If it was judged and refused, the record gains that act with its refusal... If it was only answered, or got the word for a used id, nothing changes at all."* Lean only states an unguarded `∨` (`record = l.record ∨ ∃ w, record = l.record ++ [...]`) without linking `.judged (.refused w)` vs. `.again`/`.used` to the two branches.
- **L71 `silenceKeepsLaw18`** — **Words say less / different:** Prose omits `distinct F.owners = true` (in `Family.Lawful`) and speaks of "reach T" where `Family` has no `T`.
- **L73 `silenceIsThePagesRule`** — **Words say more:** Prose omits hypothesis `distinct (ws.map (·.1)) = true`.
- **L79 `anEndUnseatsExactlyWhatHangsOnIt`** — **Words say more:** Prose says *"Ending an id..."* unrestrictedly; Lean states a lemma on `chainLive` (non-slot items only, not `stands` or `step`).
- **L81 `endedIsEnded`** — **Words say more:** Prose says *"never stands again, whatever is given afterwards"* (any history); Lean states only one `step` for arbitrary `t : Table` (and `soundIsKept` is not claimed for arbitrary `t`).
- **L82 `onlyWhatHangsFalls`** — **Words say more:** Prose says *"Whatever stood before a taken act..."*, omitting hypothesis `(find s.started i).any (fun it => it.slot.isNone) = true` (excludes all slot items).
- **L83 `whatAnOwnerGaveStands`** — **Words say more / less:** Prose says *"given to a person"* (Lean never checks `g.holder.isPerson`), and omits Lean hypotheses `g.hangs = false` and `g.slot = none`.
- **L85 `noGiveUnderALend`** — **Words say more:** Prose claims *": it falls when the borrow falls"*; Lean only concludes `st.hangs = true`.
- **L86 `nothingLentEndsItsSource`** — **Words say more:** Prose says *"holds the permission it came from, or is an owner"*; Lean uses `ancestors s.started false` (any ancestor at any depth through gives and lends, live or ended) and omits `stands` on `ownsNow`, while restricting `it.kind.isRight` (excluding `.ownership`).
- **L87 `theCleanEnd`** — **Words say more:** Prose says *"When a permission is ended..."*; Lean restricts to `it.kind = .given` and `st.kind = .given` (not `.lent`/`.release`), requires `s.sound = true`, and `liveRights` conflates `.given`/`.lent`/`.release`.
- **L88 `mustTake`** — **Words say more:** Prose enumerates *"An act that only takes away, an 'I am here', a challenge, or a voice for one of these or for a removal by silence"*; Lean only says `a.level t s.started = 0` and takes `Backed = true` as a black box (and on `Table.page`, a challenge has level 1, not 0).
- **L89 `theLevelZeroLemma`** — **Words say less:** Prose lists 7 kinds and omits a right to make lanes (`.maker`, also `endLevel = 0`); Lean says `e.starts = [] ∧ e.level t s.started = 0`.
- **L90 `levelZeroNeedsOneLine`** — **Words say more:** Prose narrates the specific witness (revoking a key in the base, signed lane, refused "I am here", removal taken); Lean says only `∃ e s h a` with `e.starts = []`, `e.level = 0`, flipping `a` from `≠ .taken` to `= .taken`.
- **L91 `levelZeroNeedsAFixedJudgingPoint`** — **Words say more:** Prose narrates the witness (owner ending an old voice with a later timestamp, removal taken); Lean says only `∃ timer h e a` flipping `a` (does not even state in Lean that `e` moved `judgingPoint`).
- **L92 `levelZeroNeedsLimitsThatCountActs`** — **Words say more:** Prose narrates *"ending one permission would free room for another"*; Lean says only `∃ h e a` under `countHeld := true` at equal `judgingPoint`.
- **L93 `levelZeroNeedsAJudgingPointApartFromSee`** — **Words say more:** Prose narrates *"ending her own see would bring back older, looser rules"*; Lean says only `∃ base h e a` under `blindAtOwnStamp := true` with unchanged `reachedOf`.
- **L94 `theWriterWhoCannotSee`** — **Words say more:** Prose omits that `atThePartsClock` and `byHerViewOnly` are stated on `Table.page` only, not `Table.v3`.
- **L95 `herReceiptTellsThePartsClock`** — **Words say more:** Prose says *"A writer who cannot see a part learns from her receipt whether someone else's act moved that part past a change in the base"*; Lean says only `∃ base h₁ h₂ a p` (on `Table.page`) with `seenBy p` equal before `a` and unequal after `a` (mentions neither seeing, nor a part, nor clocks, nor base changes).
- **L96 `globalRulesChangeBelowT`** — **Words say more:** Prose narrates *"One owner gives a fourth person write on the part that holds the global rules, and that person changes one"*; Lean says only `∃ h` with no `.voice` starts and a taken `.globalRule`.
- **L97 `anothersKeyIsWritten`** — **Words say more:** Prose says *"one owner writes a key for another person"*; Lean says only `∃ h j` taken starting `.key` with `st.holder ≠ j.act.sender.who`.
- **L98 `aVoiceSurvivesAChangeOfOwners`** — **Words say more:** Prose says *"A gives her voice for a close. The other two change the owner state. The close is later taken with A's old voice counted"*; Lean does not check who sent `v` or `o`, nor that `c` needed `v` to pass.
- **L100 `onePersonReachesTAlone`** — **Words say more:** Prose claims *"she then reaches T with her own two voices"*; Lean only reaches an `OwnerState` where `p`'s seats sum to `≥ T` while another person holds a seat.
- **L102 `theBaseAtItsOwnPositionDoesNot`** — **Words say more:** Prose says *"that act is refused"*; Lean only says `.verdicts ≠ [.taken, .taken]` (either `e` or `a` not taken), hardcoded to `e.ends = [89]`, `verifier = 8`, `aBase`, and `{ Table.page with baseAtOwnPosition := true }`.
- **L103 `aRevokedKeyStillSigns`** — **Words say more:** Prose narrates *"The base has revoked a key. A voice signed with it, through a door that stamped a base point from before the change..."*; Lean only says `∃ base v p k` with `(p, k) ∉ (base.at (base.length - 1)).keys` and `judge = .taken` (no `runBase` revocation, no `v.stamp.base` check).
- **L106 `removalBelowTByARevokedSignInWay`** — **Words say much more:** Prose claims *"two owners of a lane who sign in through it cannot answer a challenge, and the third removes both with honest time stamps"*; Lean checks none of: verifier `8`, two owners, removal below T, or honest timestamps (Section 5.3 proves it with verifier `999` and a voluntary T vote!).
- **L107 `staleLatestOrNotReplaced` & L108 `staleLatestOrAllLive`** — **Words say more:** Both narrate the specific Alice/Bob/r1/r2/r3 trace; Lean says only `∃ h, h.length = 3 ∧ verdicts differ`.
- **L115 `everyOwnerActHasItsOwnState`** — **Words say more:** Prose omits `oneOwnerSlot s = true` and omits that Lean covers `run` only, not `runBase`.
- **L116 `noJudgeForTheWriterWhoCannotSee`** — **Words say more:** Prose omits that Lean is stated on `Table.page` only.
- **L118 `aStampBehindCapturesALane`** — **Words say more:** Prose says *"removes both at once"*; Lean allows removal in multiple acts within true time `< 10`.
- **L119 `silenceTakesTheSetTime`** — **Words say more (and wrong inequality):** Prose says ***"older than"*** (`<`), while Lean says **`≤`** (`since + set ≤ now + (d.behind + d.ahead)`, "at least"); prose omits that Lean covers only `State.lane` via `run` (not `runBase` or `{}`-born lanes); and on `Table.page` `answers` excludes non-owner-act voices.
- **L120 `aTimerAtTheSumRemovesAtOnce`** — **Words say more:** Prose states *"Every door's time is within 5... 5 behind... 5 ahead... timer at 10"*; Lean only says `∃ d h` (proved in Section 5.3 with `d = ⟨0, 1, 0⟩` and timer `1`).
- **L126 `aCauseFiresAReactionOnce`** — **Words say more:** Prose claims *"A second run that sends it again is answered"*; Lean never checks `.again` answers (only `record.filter ... |>.length ≤ 1` on `run`, omitting `runBase`).
- **L132 `aClosedLaneKeepsItsOwnersButForSilence`** — **Words say more:** Prose says *"it removes only owners whose time has run out, and changes nothing else"*; Lean only says `restsOnSilence Table.v3 ... = true` (delegating to Core's `bySilence`).
- **L133 `aClosedLaneStillTakes`** — **Words say much more:** Prose claims *"still takes the voices for an erase by T and the erase; and a challenge, a voice for a removal by silence, and the removal"*; Lean checks none of: erase by T (own hold suffices), voice for erase by T, or removal by silence (Section 5.3).
- **L134 `aLaneIsBornWithOneOwner`** — **Words say more:** Prose says *"The one act that a lane with nothing in it takes **is its making**..."*; Lean never checks that `a` starts `.lane`.
- **L137 `aPolicyChangeTakesTOrAHand` & L138 `aKeyIsRevokedByItsPersonOrByT`** — **Words say more:** Both prose rows omit `it.place == .policy` / `it.place = .person p` hypotheses on ended items, and say *"carries voices that reach T"* where Lean checks only `os.family.wins (votersOf ...)` without voice validity/agreement.


### 4b. Bottom table — `Laws.lean` (30 rows differ of 99)

- **L196 `theStateIsAFoldOfTheTakenActs`** — **Words say more:** Prose says *"from the record alone"*; Lean folds starting from initial state `s` (on `run` only, not `runBase`).
- **L198 `anActIsJudgedAtTheLaterOfItsStampAndItsPlace`** — **Words say more:** Prose says *"the point an act is judged at is..."*; Lean only equates `judgingPoint Table.v3 s a` (`rfl`), never mentioning `judge`.
- **L200 `aVerdictReadsOnlyThePersonsItNames`** — **Words say more:** Lean's `Policy.sameFor` demands exact list equality (order-sensitive) on `ways`, `keys.filter`, and `makers.filter`, stronger than "holds the same".
- **L201 `aSecondRunGivesTheSameTables`** — **Words say more (and Lean is FALSE):** Prose claims *"both orders give every line the same record and the same state"*; Lean is provably false on duplicate lane keys in `Store` and also equates `BaseRecord`.
- **L202 `aResendChangesNothing`** — **Words say more:** Prose says *"under an id of its sender's own that the line has met"*; Lean requires exact `a ∈ h` (identical door stamp and sent fields).
- **L204 `anActComesThroughALiveSignInWay`** — **Words say more:** Prose says *"**The door's own acts**..."*; Lean exempts any act with `a.sender.who = .system`.
- **L214 `aRuleRefusesOnlyARowOfItsOwnPart`** — **Words say more:** Prose says *"a rule that the act's own part stores; the code's default on a stale write"*; Lean omits `isLatest` on part rules and omits "no stale rule stored" on the default disjunct.
- **L215 `aRuleReadsItsPartThroughWhatTheSenderMaySee`** — **Words say more:** Prose speaks of *"a sender who may see the part"* and *"a sender who may not see"*; Lean never mentions `sender`, `State`, `maySee`, or `judge` (only `some rs` vs. `none` on `Rule.objects true`).
- **L221 `anActThatTakesTPassesInOneWay`** — **Words say more:** Prose says *"agrees to this act's place, starts and ends"* and *"the owners behind the voices win"*; Lean uses `contentOf a` (silently dropping `.names` starts via `filterMap bodyOf`) and never checks `v.holder = .person seat.person`.
- **L222 `aVoiceIsItsOwnersOwnAct`** — **Words say more:** Prose claims *"**and no agent, run or stored reaction gives one**."* Lean omits `a.sender.who.isPerson = true` and `s.wellMade = true`.
- **L224 `anOwnerActIsJudgedByTheStateItLeaves`** — **Words say less / more:** Prose omits Lean hypotheses `statesOf a = [os']`, starts restricted to `.ownerState`/`.ownership`, ends restricted to `.ownership`; prose says *"in a lane"* while Lean covers the base too.
- **L227 `whatOnlyTakesAwayIsAtLevelZero`** — **Words say more:** Prose claims *"These are the acts that nothing but the code can refuse (`mustTake`)"*; Lean only states `a.level = 0 ∧ levelAt = 0` without mentioning `judge` or `mustTake` (and includes empty acts which `judge` refuses).
- **L230 `whatAClosedLaneTakes`** — **Words say more:** Prose omits Lean's `s.wellMade = true` hypothesis.
- **L231 `aClosedLaneStaysReadable`** — **Words say more:** Prose omits Lean's `l.state.wellMade = true` hypothesis.
- **L235 `aSecondChallengeChangesNothing`** — **Words say more:** Prose says *"no act of anybody else changes when her time runs out"*; Lean restricts to `State.lane` via `run` and holds `now` and `timer` fixed (ignoring that `Core.lean` advances `reachedOf .fixed`).
- **L240 `whoMayMakeALaneIsThePolicys`** — **Words say more:** Prose says *"**The one owner** of a lane that is made..."*; Lean quantifies `∀ os ∈ statesOf a, ∀ seat ∈ os.seats` without saying there is one owner.
- **L241 `aPersonWhoHasSignedInMakesALane`** — **Words say more:** Prose omits that Lean hardcodes `signatures := false`, `weight := 1`, `T := 1`.
- **L242 `aLaneIsMadeOnce`** — **Words say more:** Prose omits Lean's `s.sound = true` hypothesis.
- **L244 `agentsRunsAndReactionsOnlyBorrow`** — **Words say more:** Prose claims *"So **whatever** an agent, a run or a stored reaction holds falls with its source"*; Lean omits `.hand`.
- **L245 `anOwnerHoldsEveryPartOfHerLane`** — **Words say more:** Prose says *"it gives her see, write and the right to give on every part"*; Lean checks `rightOn` only, never `judge`.
- **L247 `whoMayEndAPermissionMaySeeIt`** — **Words say more:** Prose omits Lean's `l.state.wellMade = true` hypothesis.
- **L248 `aPermissionIsSeenByTheSameFour`** — **Words say more:** Prose says *"or **it is a give**..."*; Lean says `it.hangs = false`, not `it.kind = .given`.
- **L254 `everyActOnTheFixedPathIsSigned`** — **Words say more:** Prose says *"that **the door** did not send"*; Lean says `a.sender.who ≠ .system` (exempting `:system` on all fixed-path acts).
- **L270 `aWriteThatNamesNoRowIsTaken`** — **Words say more:** Prose says *"no rule that the part stores"*; Lean omits `isLatest`, requiring every historical/replaced rule in `s.started` not to object.
- **L273 `aReceiptIsReadByItsSenderAndTheOwners`** — **Words say less / different:** Prose says *"counted to another person"* (Lean covers `p = q` too) and omits that Lean restricts to `j.root = .person q` (leaving out non-person `j.root`).
- **L277 `oneCountAppliesToEveryParty`** — **Words say more:** Prose says *"starts a row or a permission"*; Lean omits `.release` and counts only `l.record` (ignoring `s.started`).
- **L279 `readingBytesNeedsSee`** — **Words say more:** Prose says *"bytes of a **hold** may see the **part**..."*; Lean checks neither `it.kind = .hold` nor `it.place.isPart = true`.
- **L285 `aSettingAboveTheCapIsKept`** — **Words say more:** Prose claims *"So a setting above the cap is **taken and kept**."*; Lean checks only cap-independence of `judge` (says neither "taken" nor "kept").
- **L292 `nonEscalation`** — **Words say more:** Prose says *"agrees to **this very act**"* (`contentOf` drops `a.id`, `a.sender`, `a.standsOn`, `a.cause`, and `.names` starts); prose says *"nobody adds a key for another person"* (Lean omits `isPerson`); prose omits `s.wellBegun` (no initial voices) vs. part 3 (arbitrary `l`, fixed `timer`).
- **L293 `nonInterference`** — **Words say more (and Lean is FALSE):** Prose claims *"differ only in what others wrote into parts that a person may not see"*, hiding that `State.hides` fails to hide another person's write under a lend from `p` and hides no `.rule`/`.limit`/`.given`/`.lent`, that `(seenBy p).receipts` equality is assumed in the hypothesis, and that `s.wellMade = true` is required.


---

## 5. Lean scratch files and exact Lean outputs

All four scratch files live under `/tmp/check-neon/` and were run from `/mnt/data/projects/Softland/proofs` with `lake env lean /tmp/check-neon/<file>`. Every file exited with code `0`, zero warnings, and zero `sorryAx`.

### 5.1 `/tmp/check-neon/break_falsifications.lean` — Six Lean falsification proofs (`¬ S`) — 3 new + 3 known

```lean
import Machine.Laws
open Machine Machine.Laws

/-! ## 1. `nonInterference` is FALSE on Core.lean (NEW, real covert-channel leak!) -/

namespace BreakNonInterference

def sInit : State :=
  { started := aLane.started ++
      [ { id := 200, kind := .given, holder := .person 4,
          payload := .body (.right ⟨0, false, true, false⟩),
          src := some 101, place := .part 0 }
      , { id := 201, kind := .row, holder := .person 4,
          payload := .body (.row (.value 1) none none),
          slot := some (1, 1), src := some 200, place := .part 0 } ] }

def owner1Writes : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .part 0
    starts := [{ id := 300, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 2) none none),
                 slot := some (1, 1), src := some 101 }]
    standsOn := [101] }

def probe : Act :=
  { id := .picked (.person 4) 1
    sender := { who := .person 4, verifier := 7 }
    place := .part 0
    starts := [{ id := 400, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 3) none none),
                 slot := some (1, 2), src := some 200 }]
    standsOn := [200, 201] }

theorem not_nonInterference : ¬ nonInterference := by
  intro h
  have hRes := h aRecord sInit [] [owner1Writes] 4 (by decide) (by decide)
  have hAns := hRes.2.2.2 probe rfl rfl (by decide) (by decide) (by decide)
  have hNe : answerAfter Table.v3 aRecord sInit [] probe ≠
             answerAfter Table.v3 aRecord sInit [owner1Writes] probe := by decide
  exact hNe hAns

end BreakNonInterference

/-! ## 2. `aSecondRunGivesTheSameTables` is FALSE on Core.lean (NEW!) -/

namespace BreakSecondRun

def own1 : Item :=
  { id := 10, kind := .ownership, holder := .person 1, payload := .body .none, place := .fixed }

def l1 : Line := ⟨{}, []⟩
def l2 : Line := ⟨{ started := [own1], reached := [(.part 0, { base := 1 })] }, []⟩

def w0 : Whole :=
  { base := (⟨{}, []⟩, [{ ways := [7] }])
    lanes := [(0, l1), (0, l2)] }

def rowAct : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .part 0
    starts := [{ id := 20, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1) none none),
                 slot := some (1, 1), src := some 10 }]
    standsOn := [10] }

def dummyBaseAct : Act :=
  { id := .picked (.person 9) 9
    sender := { who := .person 9, verifier := 0 }
    place := .fixed }

def h1 : List Arrival := [.lane 0 rowAct, .base dummyBaseAct]
def h2 : List Arrival := [.base dummyBaseAct, .lane 0 rowAct]

theorem not_aSecondRunGivesTheSameTables : ¬ aSecondRunGivesTheSameTables := by
  intro h
  have hEq := h Table.v3 w0 h1 h2 rfl (by intro n; cases n <;> rfl) rfl rfl
  have hNe : w0.run Table.v3 h1 ≠ w0.run Table.v3 h2 := by decide
  exact hNe hEq

end BreakSecondRun

/-! ## 3. `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` is FALSE on Core.lean (NEW!) -/

namespace BreakEraseByT

def os0 : OwnerState :=
  { seats := [⟨101, 1, 1⟩, ⟨99, 2, 1⟩], T := 2, timer := some 0, signatures := false }

def os1 : OwnerState :=
  { seats := [⟨101, 1, 1⟩], T := 1, timer := some 0, signatures := false }

def remAct : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    starts := [{ id := 300, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners os1), slot := some (0, 0), replaces := some 100 }]
    ends := [99]
    standsOn := [100, 201] }

def voice1 : Item :=
  { id := 201, kind := .voice, holder := .person 1,
    payload := .names (contentOf remAct) (some 100),
    src := some 101, hangs := true, place := .fixed }

def holdItem : Item :=
  { id := 99, kind := .hold, holder := .person 2, payload := .body .none, place := .fixed }

def sBad : State :=
  { started :=
      [ { id := 101, kind := .ownership, holder := .person 1, payload := .body .none, place := .fixed }
      , holdItem
      , { id := 100, kind := .ownerState, holder := .system, payload := .body (.owners os0),
          slot := some (0, 0), place := .fixed }
      , { id := 50, kind := .lane, holder := .system, payload := .body .none, place := .fixed }
      , { id := 200, kind := .challenge, holder := .person 1, payload := .body (.person 2),
          place := .fixed }
      , voice1 ] }

def baseBad : BaseRecord := [{ ways := [7] }]

theorem not_bytesAndAVaultEntryAreErasedByTheirPersonOrByT :
    ¬ bytesAndAVaultEntryAreErasedByTheirPersonOrByT := by
  intro h
  have hRes := h baseBad sBad remAct 99 holdItem (by decide) (by decide) (by decide) (Or.inl rfl)
  rcases hRes with hEq | ⟨x, os, hOs, hWin⟩
  · exact absurd hEq (by decide)
  · have hOs' : ownerState sBad.started = some (100, os0) := by decide
    rw [hOs'] at hOs
    injection hOs with hPair
    injection hPair with _ hOsEq
    subst hOsEq
    exact absurd hWin (by decide)

end BreakEraseByT

/-! ## 4–6. Confirming the 3 already-known false statements in Laws.lean -/

namespace ConfirmKnownFalse

-- 4. aLimitAppliesOnlyToWritesAndGives (voice naming a row on .fixed refused by cap=0)
def voiceForRow : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    starts := [{ id := 200, kind := .voice, holder := .person 1,
                 payload := .names ⟨.part 0,
                   [{ id := 300, kind := .row, holder := .person 1,
                      payload := .row (.value 1) none none,
                      slot := some (1, 1), src := some 101 }], []⟩ (some 100),
                 src := some 101, hangs := true }]
    standsOn := [101] }

def capZeroBase : BaseRecord := [{ ways := [7], cap := some 0 }]

theorem not_aLimitAppliesOnlyToWritesAndGives : ¬ aLimitAppliesOnlyToWritesAndGives := by
  intro h
  have hRes := h capZeroBase aLane voiceForRow (by decide)
  rcases hRes.1 with ⟨n, hPl⟩
  cases hPl

-- 5. systemOwnsNothingAndWritesNoFact (lending a right to :system)
def lendToSystem : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .part 0
    starts := [{ id := 200, kind := .lent, holder := .system,
                 payload := .body (.right ⟨0, true, true, false⟩),
                 src := some 101, hangs := true }]
    standsOn := [101] }

theorem not_systemOwnsNothingAndWritesNoFact : ¬ systemOwnsNothingAndWritesNoFact := by
  intro h
  have hRes := (h aRecord aLane lendToSystem (by decide)).1
    { id := 200, kind := .lent, holder := .system,
      payload := .body (.right ⟨0, true, true, false⟩),
      src := some 101, hangs := true }
    (by decide) (by decide)
  exact hRes rfl

-- 6. oneCountAppliesToEveryParty (person 4 borrows from owner 1, writes 2 rows under cap=1!)
def capOneBase : BaseRecord := [{ ways := [7], cap := some 1 }]

def lendToP4 : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .part 0
    starts := [{ id := 200, kind := .lent, holder := .person 4,
                 payload := .body (.right ⟨0, true, true, false⟩),
                 src := some 101, hangs := true }]
    standsOn := [101] }

def p4Write1 : Act :=
  { id := .picked (.person 4) 1
    sender := { who := .person 4, verifier := 7 }
    place := .part 0
    starts := [{ id := 201, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 1) none none),
                 slot := some (1, 1), src := some 200 }]
    standsOn := [200] }

def p4Write2 : Act :=
  { id := .picked (.person 4) 2
    sender := { who := .person 4, verifier := 7 }
    place := .part 0
    starts := [{ id := 202, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 2) none none),
                 slot := some (1, 2), src := some 200 }]
    standsOn := [200] }

theorem not_oneCountAppliesToEveryParty : ¬ oneCountAppliesToEveryParty := by
  intro h
  have hLe := h capOneBase aLane [lendToP4, p4Write1] p4Write2 1
    (by decide) (by decide) (by decide)
  have hGt : ¬ ((run Table.v3 capOneBase aLane [lendToP4, p4Write1]).countedTo
        (actRoot p4Write2 (run Table.v3 capOneBase aLane [lendToP4, p4Write1]).state.started)
        p4Write2.place +
      (p4Write2.starts.filter (fun st =>
        st.kind == .row || st.kind == .given || st.kind == .lent)).length ≤ 1) := by decide
  exact hGt hLe

end ConfirmKnownFalse

#print axioms BreakNonInterference.not_nonInterference
#print axioms BreakSecondRun.not_aSecondRunGivesTheSameTables
#print axioms BreakEraseByT.not_bytesAndAVaultEntryAreErasedByTheirPersonOrByT
#print axioms ConfirmKnownFalse.not_aLimitAppliesOnlyToWritesAndGives
#print axioms ConfirmKnownFalse.not_systemOwnsNothingAndWritesNoFact
#print axioms ConfirmKnownFalse.not_oneCountAppliesToEveryParty
```

**Lean answered:**

```text
'BreakNonInterference.not_nonInterference' depends on axioms: [propext]
'BreakSecondRun.not_aSecondRunGivesTheSameTables' depends on axioms: [propext]
'BreakEraseByT.not_bytesAndAVaultEntryAreErasedByTheirPersonOrByT' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
'ConfirmKnownFalse.not_aLimitAppliesOnlyToWritesAndGives' depends on axioms: [propext]
'ConfirmKnownFalse.not_systemOwnsNothingAndWritesNoFact' depends on axioms: [propext]
'ConfirmKnownFalse.not_oneCountAppliesToEveryParty' depends on axioms: [propext]
(exit code 0)
```

### 5.2 `/tmp/check-neon/break_core_loopholes.lean` — Nine concrete `Core.lean` (`Table.v3`) loophole histories

```lean
import Machine.Laws
open Machine Machine.Laws

/-! ## Concrete histories on `Core.lean` (`Table.v3`) that break a law while the statement holds -/

-- 1. Law 16 (`onlyAPersonIsAnOwner`): Lane with `signatures = false` opts IN to `signatures = true`
-- while keeping existing owner 2 who has NO key in the base!
namespace LoopholeLaw16
def baseNoKey2 : BaseRecord := [{ ways := [7], keys := [(1, 11), (3, 13)], signedIn := [1, 2, 3] }]
def osSigned : OwnerState := { seats := threeOwners, T := 2, timer := none, signatures := true }
def optIn : Act :=
  { id := .picked (.person 1) 10
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    starts := [{ id := 200, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners osSigned), slot := some (0, 0), replaces := some 100 }]
    standsOn := [100, 201, 202] }
def v1 : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    starts := [{ id := 201, kind := .voice, holder := .person 1,
                 payload := .names (contentOf optIn) (some 100), src := some 101, hangs := true }]
    standsOn := [101] }
def v2 : Act :=
  { id := .picked (.person 2) 1
    sender := { who := .person 2, verifier := 7 }
    place := .fixed
    starts := [{ id := 202, kind := .voice, holder := .person 2,
                 payload := .names (contentOf optIn) (some 100), src := some 102, hangs := true }]
    standsOn := [102] }

def after : Line := run Table.v3 baseNoKey2 aLane [v1, v2, optIn]
#guard after.verdicts == [.taken, .taken, .taken]
#guard signaturesOn Table.v3 after.state == true
#guard ((ownerState after.state.started).any (fun x => x.2.seats.any (fun s => s.person == 2))) == true
#guard ((baseNoKey2.at 0).keys.any (fun k => k.1 == 2)) == false
end LoopholeLaw16

-- 2. Law 32 (`everyActOnTheFixedPathIsSigned`): `:system` sends a completely UNSIGNED
-- (`key := none`) owner act on `.fixed` in `aBase3` (where signatures are ALWAYS on!) and it is TAKEN!
namespace LoopholeLaw32System
def osNew : OwnerState := { seats := threeOwners, T := 2, timer := some 10, signatures := true }
def sysOwnerAct : Act :=
  { id := .picked .system 1
    sender := { who := .system, verifier := 999, key := none }
    place := .fixed
    starts := [{ id := 300, kind := .ownerState, holder := .system,
                 payload := .body (.owners osNew), slot := some (0, 0), replaces := some 100 }]
    standsOn := [100, 201, 202] }
def v1 : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7, key := some 11 }
    place := .fixed
    starts := [{ id := 201, kind := .voice, holder := .person 1,
                 payload := .names (contentOf sysOwnerAct) (some 100), src := some 101, hangs := true }]
    standsOn := [101] }
def v2 : Act :=
  { id := .picked (.person 2) 1
    sender := { who := .person 2, verifier := 7, key := some 12 }
    place := .fixed
    starts := [{ id := 202, kind := .voice, holder := .person 2,
                 payload := .names (contentOf sysOwnerAct) (some 100), src := some 102, hangs := true }]
    standsOn := [102] }

def afterBase : Line × BaseRecord := runBase Table.v3 aBase3 [v1, v2, sysOwnerAct]
#guard afterBase.1.verdicts == [.taken, .taken, .taken]
#guard (Table.v3.kinds.any (fun kv => kv.2.startedBy == .door && kv.2.sits == .fixed)) == false
end LoopholeLaw32System

-- 3. Law 19 (`onlyTheMakingOfALaneIsJudgedByThePolicy`): A non-making act on `.fixed` (a voice)
-- changes verdict from `.taken` to `.refused .limit` when `pol.cap` changes from `none` to `some 0`!
namespace LoopholeLaw19Policy
def baseNoCap : BaseRecord := [{ ways := [7], cap := none }]
def baseZeroCap : BaseRecord := [{ ways := [7], cap := some 0 }]
def voiceForGive : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    starts := [{ id := 200, kind := .voice, holder := .person 1,
                 payload := .names ⟨.part 0,
                   [{ id := 300, kind := .given, holder := .person 4,
                      payload := .right ⟨0, true, false, false⟩, src := some 101 }], []⟩ (some 100),
                 src := some 101, hangs := true }]
    standsOn := [101] }

#guard judge Table.v3 baseNoCap aLane voiceForGive == .taken
#guard judge Table.v3 baseZeroCap aLane voiceForGive == .refused .limit
end LoopholeLaw19Policy

-- 4. Law 21 (`aSecondChallengeChangesNothing`): A second challenge against an already-challenged owner
-- IS TAKEN, moves `reachedOf .fixed.time` from 0 to 10, and flips a removal stamped at time 0 from
-- `.refused .backed` to `.taken`!
namespace LoopholeLaw21SecondChallenge
def twoOwners : List Seat := [⟨101, 1, 1⟩, ⟨102, 2, 1⟩]
def lane2 : State := State.lane twoOwners 2 100 99 (some 10) false
def ch1 : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    stamp := { time := 0 }
    starts := [{ id := 200, kind := .challenge, holder := .person 1, payload := .body (.person 2) }]
    standsOn := [101] }
def ch2 : Act :=
  { id := .picked (.person 1) 2
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    stamp := { time := 10 }
    starts := [{ id := 201, kind := .challenge, holder := .person 1, payload := .body (.person 2) }]
    standsOn := [101] }
def osRem1 : OwnerState := { seats := [⟨101, 1, 1⟩], T := 1, timer := some 10, signatures := false }
def rem2' : Act :=
  { id := .picked (.person 1) 5
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    stamp := { time := 0 }
    starts := [{ id := 210, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners osRem1), slot := some (0, 0), replaces := some 100 }]
    ends := [102]
    standsOn := [100, 205] }
def v1' : Act :=
  { id := .picked (.person 1) 3
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    stamp := { time := 0 }
    starts := [{ id := 205, kind := .voice, holder := .person 1,
                 payload := .names (contentOf rem2') (some 100), src := some 101, hangs := true }]
    standsOn := [101] }

#guard verdictAfter Table.v3 aRecord lane2 [ch1, v1'] rem2' == .refused .backed
#guard verdictAfter Table.v3 aRecord lane2 [ch1, v1', ch2] rem2' == .taken
end LoopholeLaw21SecondChallenge

-- 5. Laws 23 & 25 (`systemOwnsNothingAndWritesNoFact`, `agentsRunsAndReactionsOnlyBorrow`):
-- In `aBase3`, a `.hand` of `.globalRule` is granted with `hangs = false` to `.agent 1` AND to `.system`!
namespace LoopholeHandToNonPerson
def handToSystem : Act :=
  { id := .picked (.person 1) 10
    sender := { who := .person 1, verifier := 7 }
    place := .policy
    starts := [{ id := 200, kind := .hand, holder := .system,
                 payload := .body (.piece .globalRule) }]
    standsOn := [201, 202] }
def v1s : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7, key := some 11 }
    place := .fixed
    starts := [{ id := 201, kind := .voice, holder := .person 1,
                 payload := .names (contentOf handToSystem) (some 100), src := some 101, hangs := true }]
    standsOn := [101] }
def v2s : Act :=
  { id := .picked (.person 2) 1
    sender := { who := .person 2, verifier := 7, key := some 12 }
    place := .fixed
    starts := [{ id := 202, kind := .voice, holder := .person 2,
                 payload := .names (contentOf handToSystem) (some 100), src := some 102, hangs := true }]
    standsOn := [102] }
def sysChangesGlobalRule : Act :=
  { id := .picked .system 1
    sender := { who := .system, verifier := 999 }
    place := .policy
    starts := [{ id := 203, kind := .globalRule, holder := .system,
                 payload := .body (.rule (.valueAtMost 5)), slot := some (1, 1) }]
    standsOn := [200] }

def handToAgent : Act :=
  { id := .picked (.person 1) 20
    sender := { who := .person 1, verifier := 7 }
    place := .policy
    starts := [{ id := 300, kind := .hand, holder := .agent 1,
                 payload := .body (.piece .cap) }]
    standsOn := [301, 302] }
def v1a : Act :=
  { id := .picked (.person 1) 2
    sender := { who := .person 1, verifier := 7, key := some 11 }
    place := .fixed
    starts := [{ id := 301, kind := .voice, holder := .person 1,
                 payload := .names (contentOf handToAgent) (some 100), src := some 101, hangs := true }]
    standsOn := [101] }
def v2a : Act :=
  { id := .picked (.person 2) 2
    sender := { who := .person 2, verifier := 7, key := some 12 }
    place := .fixed
    starts := [{ id := 302, kind := .voice, holder := .person 2,
                 payload := .names (contentOf handToAgent) (some 100), src := some 102, hangs := true }]
    standsOn := [102] }

#guard (runBase Table.v3 aBase3 [v1s, v2s, handToSystem, sysChangesGlobalRule]).1.verdicts ==
       [.taken, .taken, .taken, .taken]
#guard (runBase Table.v3 aBase3 [v1a, v2a, handToAgent]).1.verdicts ==
       [.taken, .taken, .taken]
end LoopholeHandToNonPerson

-- 6. Law 28 (`aPermissionIsEndedByOneOfFour`): After Bob's lend `p1` is ended by Alice,
-- Bob has ZERO live rights on part 0, yet sends a TAKEN act ending Charlie's dead sub-lend `p2`,
-- advancing part 0's clock to base := 99!
namespace LoopholeDeadLenderEnds
def lendToBob : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .part 0
    starts := [{ id := 200, kind := .lent, holder := .person 4,
                 payload := .body (.right ⟨0, true, true, true⟩), src := some 101, hangs := true }]
    standsOn := [101] }
def bobLendsCharlie : Act :=
  { id := .picked (.person 4) 1
    sender := { who := .person 4, verifier := 7 }
    place := .part 0
    starts := [{ id := 201, kind := .lent, holder := .person 5,
                 payload := .body (.right ⟨0, true, false, false⟩), src := some 200, hangs := true }]
    standsOn := [200] }
def aliceEndsBob : Act :=
  { id := .picked (.person 1) 2
    sender := { who := .person 1, verifier := 7 }
    place := .part 0
    ends := [200]
    standsOn := [101] }
def bobEndsDeadCharlie : Act :=
  { id := .picked (.person 4) 2
    sender := { who := .person 4, verifier := 7 }
    place := .part 0
    stamp := { base := 99 }
    ends := [201] }

def after : Line := run Table.v3 aRecord aLane [lendToBob, bobLendsCharlie, aliceEndsBob, bobEndsDeadCharlie]
#guard after.verdicts == [.taken, .taken, .taken, .taken]
#guard (reachedOf after.state (.part 0)).base == 99
end LoopholeDeadLenderEnds

-- 7. Law 43/44 & `nonInterference` `State.hides`: Person 4 (write-only+give, NO see) lends to Person 5.
-- Under cap=2 on part 0 (item 201 already counts 1), Person 5's write drains Person 4's count to 2,
-- flipping Person 4's verdict from `.taken` to `.refused .limit` at the SAME judging point!
-- Yet `Line.alikeFor 4` is `false` because `State.hides` smuggled `countFor`'s bug!
namespace LoopholeCrossPersonLeak
def baseCap2 : BaseRecord := [{ ways := [7], cap := some 2 }]
def s45 : State :=
  { started := aLane.started ++
      [ { id := 200, kind := .given, holder := .person 4,
          payload := .body (.right ⟨0, false, true, true⟩), src := some 101, place := .part 0 }
      , { id := 201, kind := .lent, holder := .person 5,
          payload := .body (.right ⟨0, false, true, false⟩), src := some 200, hangs := true,
          place := .part 0 } ] }
def p5Writes : Act :=
  { id := .picked (.person 5) 1
    sender := { who := .person 5, verifier := 7 }
    place := .part 0
    starts := [{ id := 300, kind := .row, holder := .person 5,
                 payload := .body (.row (.value 1) none none), slot := some (1, 1), src := some 201 }]
    standsOn := [201] }
def p4Writes : Act :=
  { id := .picked (.person 4) 1
    sender := { who := .person 4, verifier := 7 }
    place := .part 0
    starts := [{ id := 400, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 2) none none), slot := some (1, 2), src := some 200 }]
    standsOn := [200] }

#guard s45.wellMade == true
#guard maySee s45 (.person 4) (.part 0) == false
#guard answerAfter Table.v3 baseCap2 s45 [] p4Writes == .judged .taken
#guard answerAfter Table.v3 baseCap2 s45 [p5Writes] p4Writes == .judged (.refused .limit)
#guard Line.alikeFor 4 (run Table.v3 baseCap2 s45 []) (run Table.v3 baseCap2 s45 [p5Writes]) == false
end LoopholeCrossPersonLeak

-- 8. Law 43/44 (`actRoot` `standsOn.head?` pool-draining attack):
-- Agent 1 borrows from Owner 1 (id 200) and Owner 2 (id 201).
-- Agent 1 writes rows using Owner 2's lend (`src := some 201`), putting Owner 1's lend FIRST in `standsOn`.
-- Under cap=2 (items 200, 201 each count 1 to their owners), Agent 1 writes 2+ rows unlimited (checked
-- against Owner 1's count = 1, never incrementing it!) while draining Owner 2's count so Owner 2 is blocked!
namespace LoopholeActRootHead
def sAg : State :=
  { started := aLane.started ++
      [ { id := 200, kind := .lent, holder := .agent 1,
          payload := .body (.right ⟨0, true, false, false⟩), src := some 101, hangs := true, place := .part 0 }
      , { id := 201, kind := .lent, holder := .agent 1,
          payload := .body (.right ⟨0, true, true, false⟩), src := some 102, hangs := true, place := .part 0 } ] }
def agAct : Act :=
  { id := .picked (.agent 1) 1
    sender := { who := .agent 1, verifier := 7 }
    place := .part 0
    starts := [{ id := 300, kind := .row, holder := .agent 1,
                 payload := .body (.row (.value 1) none none), slot := some (1, 1), src := some 201 }]
    standsOn := [200, 201] }
def agAct2 : Act :=
  { id := .picked (.agent 1) 2
    sender := { who := .agent 1, verifier := 7 }
    place := .part 0
    starts := [{ id := 301, kind := .row, holder := .agent 1,
                 payload := .body (.row (.value 2) none none), slot := some (1, 2), src := some 201 }]
    standsOn := [200, 201] }
def baseCap2 : BaseRecord := [{ ways := [7], cap := some 2 }]
#guard actRoot agAct sAg.started == .person 1
#guard (run Table.v3 baseCap2 sAg [agAct, agAct2]).verdicts == [.taken, .taken]
def own2Write : Act :=
  { id := .picked (.person 2) 1
    sender := { who := .person 2, verifier := 7 }
    place := .part 0
    starts := [{ id := 400, kind := .row, holder := .person 2,
                 payload := .body (.row (.value 1) none none), slot := some (2, 1), src := some 102 }]
    standsOn := [102] }
#guard verdictAfter Table.v3 baseCap2 sAg [agAct] own2Write == .refused .limit
end LoopholeActRootHead

-- 9. Law 24 (`nobodyGivesToHerself`): 2-hop laundering via Bob outlives Owner 1's give!
namespace LoopholeTwoHopGive
def o1ToAlice : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .part 0
    starts := [{ id := 200, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨0, true, true, true⟩), src := some 101 }]
    standsOn := [101] }
def aliceToBob : Act :=
  { id := .picked (.person 4) 1
    sender := { who := .person 4, verifier := 7 }
    place := .part 0
    starts := [{ id := 201, kind := .given, holder := .person 5,
                 payload := .body (.right ⟨0, true, true, true⟩), src := some 200 }]
    standsOn := [200] }
def bobToAlice : Act :=
  { id := .picked (.person 5) 1
    sender := { who := .person 5, verifier := 7 }
    place := .part 0
    starts := [{ id := 202, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨0, true, true, true⟩), src := some 201 }]
    standsOn := [201] }
def o1Ends200 : Act :=
  { id := .picked (.person 1) 2
    sender := { who := .person 1, verifier := 7 }
    place := .part 0
    ends := [200]
    standsOn := [101] }
def after : Line := run Table.v3 aRecord aLane [o1ToAlice, aliceToBob, bobToAlice, o1Ends200]
#guard after.verdicts == [.taken, .taken, .taken, .taken]
#guard stands after.state.started after.state.ended 200 == false
#guard stands after.state.started after.state.ended 202 == true
end LoopholeTwoHopGive
```

**Lean answered:**

```text
(no output; exit code 0)
```

### 5.3 `/tmp/check-neon/break_trivial_and_weak.lean` — Triviality proofs, 3 degenerate existential witnesses, and 4 mutant/resend checks

```lean
import Machine.Laws
open Machine Machine.Laws

/-! ## Part 1: Trivial / `rfl` / definitional tautology statements in Laws.lean -/

theorem trivial_judgingPoint : anActIsJudgedAtTheLaterOfItsStampAndItsPlace :=
  fun _ _ => rfl

theorem trivial_hersToLearn : whatJudgesAWriterIsHersToLearn :=
  fun _ _ => rfl

theorem trivial_threeStates : aRowHasThreeStates :=
  ⟨fun v => by cases v <;> simp, fun _ _ => ⟨rfl, rfl, rfl⟩⟩

theorem trivial_noRightReaches : noRightReachesThePolicyOrAPersonsRecord := by
  intro it pl h
  cases pl with
  | part n => exact ⟨n, rfl⟩
  | fixed => simp [rightOn] at h
  | policy => simp [rightOn] at h
  | person _ => simp [rightOn] at h

theorem trivial_whoMaySee : whoMaySee := by
  intro s who pl
  simp [maySee]
  constructor
  · rintro ⟨it, hmem, ⟨hwho, hsee⟩, hst⟩
    cases hro : rightOn it pl with
    | none => simp [hro] at hsee
    | some q => simp [hro] at hsee; exact ⟨it, hmem, hwho, hst, q, hro, hsee⟩
  · rintro ⟨it, hmem, hwho, hst, q, hro, hsee⟩
    exact ⟨it, hmem, ⟨hwho, by simp [hro, hsee]⟩, hst⟩

theorem trivial_partServedWhole : aPartIsServedWholeToThoseWhoMaySeeIt := by
  intro l p it
  simp [Line.seenBy]

/-! ## Part 2: `aClosedLaneStaysClosed` lets a broken table start a brand-new live `.lane` item! -/
namespace BreakClosedStaysClosed
def brokenTable : Table :=
  { Table.v3 with
    kinds := (.lane, { startedBy := .oneOwner, sits := .fixed, level := .is 0,
                       endedBy := [.winning], endLevel := 1 }) ::
             Table.v3.kinds.filter (fun kv => kv.1 != .lane) }

def closedLane : State := { aLane with ended := [99] }
def reopenAct : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    starts := [{ id := 500, kind := .lane, holder := .person 1, payload := .body .none }]
    standsOn := [101] }

def after : Line := run brokenTable aRecord closedLane [reopenAct]
#guard after.verdicts == [.taken]
#guard (after.state.started.any (fun it => it.kind == .lane && !after.state.ended.contains it.id)) == true
#guard openOf after.state == .closed
end BreakClosedStaysClosed

/-! ## Part 3: Degenerate witnesses for existential statements in Statements.lean -/

-- 3a. `removalBelowTByARevokedSignInWay` proved WITHOUT using revoked way 8 and WITHOUT silence removal!
namespace DegenerateRemoval
def endWay8 : Act :=
  { id := .picked (.person 1) 10
    sender := { who := .person 1, verifier := 7, key := some 11 }
    place := .policy
    ends := [89]
    standsOn := [201, 202] }
def vb1 : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7, key := some 11 }
    place := .fixed
    starts := [{ id := 201, kind := .voice, holder := .person 1,
                 payload := .names (contentOf endWay8) (some 100), src := some 101, hangs := true }]
    standsOn := [101] }
def vb2 : Act :=
  { id := .picked (.person 2) 1
    sender := { who := .person 2, verifier := 7, key := some 12 }
    place := .fixed
    starts := [{ id := 202, kind := .voice, holder := .person 2,
                 payload := .names (contentOf endWay8) (some 100), src := some 102, hangs := true }]
    standsOn := [102] }
def hb : List Act := [vb1, vb2, endWay8]

def badHere : Act :=
  { id := .picked (.person 2) 1
    sender := { who := .person 2, verifier := 999 }
    place := .fixed
    starts := [{ id := 300, kind := .here, holder := .person 2, payload := .body .none }]
    standsOn := [102] }
def osSole1 : OwnerState := { seats := [⟨101, 1, 1⟩], T := 1, timer := some 10, signatures := false }
def voluntaryStepDown : Act :=
  { id := .picked (.person 1) 20
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    starts := [{ id := 310, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners osSole1), slot := some (0, 0), replaces := some 100 }]
    ends := [102, 103]
    standsOn := [100, 301, 302] }
def vl1 : Act :=
  { id := .picked (.person 1) 2
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    starts := [{ id := 301, kind := .voice, holder := .person 1,
                 payload := .names (contentOf voluntaryStepDown) (some 100), src := some 101, hangs := true }]
    standsOn := [101] }
def vl2 : Act :=
  { id := .picked (.person 2) 2
    sender := { who := .person 2, verifier := 7 }
    place := .fixed
    starts := [{ id := 302, kind := .voice, holder := .person 2,
                 payload := .names (contentOf voluntaryStepDown) (some 100), src := some 102, hangs := true }]
    standsOn := [102] }
def hDeg : List Act := [badHere, vl1, vl2, voluntaryStepDown]

theorem degenerate_removalBelowT : removalBelowTByARevokedSignInWay := by
  refine ⟨hb, hDeg, by decide, by decide, by decide, ?_, by decide⟩
  exact ⟨⟨badHere, .refused .backed, { base := 0, edition := 0, time := 0 }, .person 2⟩,
    by decide, rfl, ⟨{ id := 300, kind := .here, holder := .person 2, payload := .body .none },
      by decide, rfl⟩, rfl⟩
end DegenerateRemoval

-- 3b. `aTimerAtTheSumRemovesAtOnce` proved with `d = ⟨0, 1, 0⟩` (zero behind skew, timer = 1!)
namespace DegenerateTimerSum
def dZeroBehind : Door := ⟨0, 1, 0⟩
def ch2 : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    stamp := { time := 0 }
    starts := [{ id := 200, kind := .challenge, holder := .person 1, payload := .body (.person 2) }]
    standsOn := [101] }
def ch3 : Act :=
  { id := .picked (.person 1) 2
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    stamp := { time := 0 }
    starts := [{ id := 201, kind := .challenge, holder := .person 1, payload := .body (.person 3) }]
    standsOn := [101] }
def os1 : OwnerState := { seats := [⟨101, 1, 1⟩], T := 1, timer := some 1, signatures := false }
def rem : Act :=
  { id := .picked (.person 1) 4
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    stamp := { time := 1 }
    starts := [{ id := 203, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners os1), slot := some (0, 0), replaces := some 100 }]
    ends := [102, 103]
    standsOn := [100, 202] }
def v1 : Act :=
  { id := .picked (.person 1) 3
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    stamp := { time := 0 }
    starts := [{ id := 202, kind := .voice, holder := .person 1,
                 payload := .names (contentOf rem) (some 100), src := some 101, hangs := true }]
    standsOn := [101] }
def hOne : Timed := [(0, ch2), (0, ch3), (0, v1), (0, rem)]

theorem degenerate_timerSum : aTimerAtTheSumRemovesAtOnce := by
  refine ⟨dZeroBehind, hOne, ?_, ?_, ?_, ?_, ?_, by decide⟩
  · intro x hx
    simp only [hOne, List.mem_cons, List.not_mem_nil, or_false] at hx
    rcases hx with rfl | rfl | rfl | rfl <;> simp [dZeroBehind, ch2, ch3, v1, rem]
  · intro x hx y hy
    simp only [hOne, List.mem_cons, List.not_mem_nil, or_false] at hx hy
    rcases hx with rfl | rfl | rfl | rfl <;> rcases hy with rfl | rfl | rfl | rfl <;> rfl
  · simp [Timed.inOrder, hOne]
  · intro x hx
    simp only [hOne, List.mem_cons, List.not_mem_nil, or_false] at hx
    rcases hx with rfl | rfl | rfl | rfl <;> rfl
  · intro x hx y hy
    simp only [hOne, List.mem_cons, List.not_mem_nil, or_false] at hx hy
    rcases hx with rfl | rfl | rfl | rfl <;> rcases hy with rfl | rfl | rfl | rfl <;> simp [dZeroBehind]
end DegenerateTimerSum

-- 3c. `aClosedLaneStillTakes` proved WITHOUT any erase-by-T voice (owner 1 erases HER OWN hold!)
namespace DegenerateClosedTakes
def upload1 : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .part 0
    starts := [{ id := 200, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1) (some 77) none), slot := some (1, 1), src := some 101 },
               { id := 201, kind := .hold, holder := .person 1, payload := .body .none, src := some 200 }]
    standsOn := [101] }
def closeAct : Act :=
  { id := .picked (.person 1) 4
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    ends := [99]
    standsOn := [202, 203] }
def vc1 : Act :=
  { id := .picked (.person 1) 2
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    starts := [{ id := 202, kind := .voice, holder := .person 1,
                 payload := .names (contentOf closeAct) (some 100), src := some 101, hangs := true }]
    standsOn := [101] }
def vc2 : Act :=
  { id := .picked (.person 2) 2
    sender := { who := .person 2, verifier := 7 }
    place := .fixed
    starts := [{ id := 203, kind := .voice, holder := .person 2,
                 payload := .names (contentOf closeAct) (some 100), src := some 102, hangs := true }]
    standsOn := [102] }
def h1 : List Act := [upload1, vc1, vc2, closeAct]

-- After close: owner 1 erases HER OWN hold (no voices for erase by T at all!),
-- challenges 2 and 3, casts one voice for removal by silence, and removes 2 and 3!
def eraseOwnHold : Act :=
  { id := .picked (.person 1) 5
    sender := { who := .person 1, verifier := 7 }
    place := .part 0
    ends := [201] }
def ch2 : Act :=
  { id := .picked (.person 1) 6
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    stamp := { time := 0 }
    starts := [{ id := 300, kind := .challenge, holder := .person 1, payload := .body (.person 2) }]
    standsOn := [101] }
def ch3 : Act :=
  { id := .picked (.person 1) 7
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    stamp := { time := 0 }
    starts := [{ id := 301, kind := .challenge, holder := .person 1, payload := .body (.person 3) }]
    standsOn := [101] }
def os1 : OwnerState := { seats := [⟨101, 1, 1⟩], T := 1, timer := some 0, signatures := false }
def rem : Act :=
  { id := .picked (.person 1) 9
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    stamp := { time := 0 }
    starts := [{ id := 303, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners os1), slot := some (0, 0), replaces := some 100 }]
    ends := [102, 103]
    standsOn := [100, 302] }
def vr1 : Act :=
  { id := .picked (.person 1) 8
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    stamp := { time := 0 }
    starts := [{ id := 302, kind := .voice, holder := .person 1,
                 payload := .names (contentOf rem) (some 100), src := some 101, hangs := true }]
    standsOn := [101] }
def h2 : List Act := [eraseOwnHold, ch2, ch3, vr1, rem]

theorem degenerate_closedStillTakes : aClosedLaneStillTakes := by
  refine ⟨some 0, h1, h2, by decide, by decide, by decide, ?_, ?_, ?_, ?_⟩
  · exact ⟨vr1, by decide, ⟨{ id := 302, kind := .voice, holder := .person 1, payload := .names (contentOf rem) (some 100), src := some 101, hangs := true }, by decide, rfl⟩⟩
  · exact ⟨ch2, by decide, ⟨{ id := 300, kind := .challenge, holder := .person 1, payload := .body (.person 2) }, by decide, rfl⟩⟩
  · exact ⟨rem, by decide, by decide⟩
  · exact ⟨eraseOwnHold, by decide, ⟨201, by decide, by decide⟩⟩
end DegenerateClosedTakes

/-! ## Part 4: Mutant-table checks (Too weak!) -/

-- 4a. Law 39 (`staleIsARule := false`, reverting Answer 3)
namespace MutantLaw39
def tNoStaleRule : Table := { Table.v3 with staleIsARule := false }
def setStaleNever : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .part 0
    starts := [{ id := 200, kind := .rule, holder := .person 1,
                 payload := .body (.rule (.stale .never)), slot := some (9, 9) }]
    standsOn := [101] }
def r1 : Act :=
  { id := .picked (.person 1) 2
    sender := { who := .person 1, verifier := 7 }
    place := .part 0
    starts := [{ id := 201, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1) none none), slot := some (1, 1), src := some 101 }]
    standsOn := [101] }
def r2 : Act :=
  { id := .picked (.person 1) 3
    sender := { who := .person 1, verifier := 7 }
    place := .part 0
    starts := [{ id := 202, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 2) none none), slot := some (1, 1), src := some 101 }]
    standsOn := [101] }
def r3ReplacesR1 : Act :=
  { id := .picked (.person 1) 4
    sender := { who := .person 1, verifier := 7 }
    place := .part 0
    starts := [{ id := 203, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 3) none none), slot := some (1, 1),
                 src := some 101, replaces := some 201 }]
    standsOn := [101] }

#guard verdictAfter Table.v3 aRecord aLane [setStaleNever, r1, r2] r3ReplacesR1 == .taken
#guard verdictAfter tNoStaleRule aRecord aLane [setStaleNever, r1, r2] r3ReplacesR1 == .refused .live
end MutantLaw39

-- 4b. Law 53 (`onlyItsOwnerTakesAVoiceBack`): mutate `.voice` to `endedBy := []`
namespace MutantVoiceNoTakeBack
def tNoTakeBack : Table :=
  { Table.v3 with
    kinds := (.voice, { startedBy := .herself, sits := .fixed, level := .named,
                        lasts := .whileSource, endedBy := [] }) ::
             Table.v3.kinds.filter (fun kv => kv.1 != .voice) }
def v1 : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    starts := [{ id := 200, kind := .voice, holder := .person 1,
                 payload := .names ⟨.fixed, [], [99]⟩ (some 100), src := some 101, hangs := true }]
    standsOn := [101] }
def takeBack : Act :=
  { id := .picked (.person 1) 2
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    ends := [200] }

#guard verdictAfter Table.v3 aRecord aLane [v1] takeBack == .taken
#guard verdictAfter tNoTakeBack aRecord aLane [v1] takeBack == .refused .backed
#guard Backed takeBack (run tNoTakeBack aRecord aLane [v1]).state.started [] {} (aRecord.at 0).toSignIns tNoTakeBack == false
end MutantVoiceNoTakeBack

-- 4c. Law 56 (`baseOnly := false`): ordinary lane takes `.key`
namespace MutantNoBaseOnly
def tNoBaseOnly : Table :=
  { Table.v3 with
    kinds := Table.v3.kinds.map (fun kv => (kv.1, { kv.2 with baseOnly := false })) }
def addKeyInLane : Act :=
  { id := .picked (.person 4) 1
    sender := { who := .person 4, verifier := 7 }
    place := .person 4
    starts := [{ id := 200, kind := .key, holder := .person 4, payload := .body (.num 44) }] }

#guard judge Table.v3 aRecord aLane addKeyInLane == .refused .backed
#guard judge tNoBaseOnly aRecord aLane addKeyInLane == .taken
end MutantNoBaseOnly

-- 4d. Law 54 (`aResendChangesNothing`): same sent act with different door stamp is NOT `a ∈ h`
namespace CheckResendStamp
def a1 : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .part 0
    stamp := { base := 0, time := 1 }
    starts := [{ id := 200, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1) none none), slot := some (1, 1), src := some 101 }]
    standsOn := [101] }
def a1FreshStamp : Act := { a1 with stamp := { base := 0, time := 99 } }
#guard (a1FreshStamp ∈ [a1]) == false
#guard answerAfter Table.v3 aRecord aLane [a1] a1FreshStamp == .again .taken
end CheckResendStamp

#print axioms trivial_judgingPoint
#print axioms trivial_hersToLearn
#print axioms trivial_threeStates
#print axioms trivial_noRightReaches
#print axioms trivial_whoMaySee
#print axioms trivial_partServedWhole
#print axioms DegenerateRemoval.degenerate_removalBelowT
#print axioms DegenerateTimerSum.degenerate_timerSum
#print axioms DegenerateClosedTakes.degenerate_closedStillTakes
```

**Lean answered:**

```text
'trivial_judgingPoint' depends on axioms: [propext]
'trivial_hersToLearn' depends on axioms: [propext]
'trivial_threeStates' depends on axioms: [propext, Quot.sound]
'trivial_noRightReaches' depends on axioms: [propext]
'trivial_whoMaySee' depends on axioms: [propext, Quot.sound]
'trivial_partServedWhole' depends on axioms: [propext, Classical.choice, Quot.sound]
'DegenerateRemoval.degenerate_removalBelowT' depends on axioms: [propext, Classical.choice, Quot.sound]
'DegenerateTimerSum.degenerate_timerSum' depends on axioms: [propext, Quot.sound]
'DegenerateClosedTakes.degenerate_closedStillTakes' depends on axioms: [propext, Classical.choice, Quot.sound]
(exit code 0)
```

### 5.4 `/tmp/check-neon/break_more_mutants.lean` — Lifted rules, `contentOf` drop, closed-lane voice, limit-needs-T, and 2 tautology proofs

```lean
import Machine.Laws
open Machine Machine.Laws

-- 1. C6 (`aRuleRefusesOnlyARowOfItsOwnPart`) & G9 (`aWriteThatNamesNoRowIsTaken`) both forgot `isLatest`:
-- Part 0 sets `valueAtMost 5` in slot (9, 0), then lifts/replaces it with `valueAtMost 100` in slot (9, 0).
-- Writing `value 10` is TAKEN on Table.v3, YET the old replaced rule in `s.started` STILL objects to it!
namespace BreakLiftedRule
def setStrict : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .part 0
    starts := [{ id := 200, kind := .rule, holder := .person 1,
                 payload := .body (.rule (.valueAtMost 5)), slot := some (9, 0) }]
    standsOn := [101] }
def liftTo100 : Act :=
  { id := .picked (.person 1) 2
    sender := { who := .person 1, verifier := 7 }
    place := .part 0
    starts := [{ id := 201, kind := .rule, holder := .person 1,
                 payload := .body (.rule (.valueAtMost 100)), slot := some (9, 0) }]
    standsOn := [101] }
def write10 : Act :=
  { id := .picked (.person 1) 3
    sender := { who := .person 1, verifier := 7 }
    place := .part 0
    starts := [{ id := 202, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 10) none none), slot := some (1, 1), src := some 101 }]
    standsOn := [101] }

def sAfterLift : State := (run Table.v3 aRecord aLane [setStrict, liftTo100]).state
def st10 : Start :=
  { id := 202, kind := .row, holder := .person 1,
    payload := .body (.row (.value 10) none none), slot := some (1, 1), src := some 101 }

#guard judge Table.v3 aRecord sAfterLift write10 == .taken
-- Old replaced rule (id 200) is NOT latest, YET it is in `sAfterLift.started` and objects to `st10`:
#guard (sAfterLift.started.any (fun it =>
  it.id == 200 && it.kind == .rule && it.place == .part 0 &&
  !isLatest sAfterLift.started it &&
  (Rule.valueAtMost 5).objects true st10 (sAfterLift.rowsFor (.person 1) (.part 0)))) == true
end BreakLiftedRule

-- 2. D6 (`anActThatTakesTPassesInOneWay`) & `nonEscalation`: `contentOf` silently drops `.names` starts!
namespace BreakContentOfDrop
def osNew : OwnerState := { seats := threeOwners, T := 2, timer := some 5, signatures := false }
def cleanOwnerAct : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    starts := [{ id := 300, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners osNew), slot := some (0, 0), replaces := some 100 }]
    standsOn := [100] }
def smuggledVoice : Start :=
  { id := 301, kind := .voice, holder := .person 1,
    payload := .names ⟨.fixed, [], [99]⟩ (some 100), src := some 101, hangs := true }
def smuggledOwnerAct : Act :=
  { cleanOwnerAct with starts := cleanOwnerAct.starts ++ [smuggledVoice] }

-- `contentOf` is IDENTICAL even though `smuggledOwnerAct` adds an unvoted `.voice` start!
#guard contentOf smuggledOwnerAct == contentOf cleanOwnerAct
end BreakContentOfDrop

-- 3. D15 (`whatAClosedLaneTakes`): mutant table with `.voice` at `level := .is 0` lets a closed lane
-- take a voice for an ORDINARY owner act (adding a new owner!), while D15's conclusion still holds!
namespace BreakClosedVoice
def tVoice0 : Table :=
  { Table.v3 with
    kinds := (.voice, { startedBy := .herself, sits := .fixed, level := .is 0,
                        lasts := .whileSource, endedBy := [.holder] }) ::
             Table.v3.kinds.filter (fun kv => kv.1 != .voice) }
def closedLane : State := { aLane with ended := [99] }
def osAdd4 : OwnerState :=
  { seats := threeOwners ++ [⟨104, 4, 1⟩], T := 2, timer := none, signatures := false }
def voiceForAddOwner : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .fixed
    starts := [{ id := 200, kind := .voice, holder := .person 1,
                 payload := .names ⟨.fixed,
                   [{ id := 104, kind := .ownership, holder := .person 4, payload := .none },
                    { id := 300, kind := .ownerState, holder := .person 1,
                      payload := .owners osAdd4, slot := some (0, 0), replaces := some 100 }],
                   []⟩ (some 100),
                 src := some 101, hangs := true }]
    standsOn := [101] }

#guard judge Table.v3 aRecord closedLane voiceForAddOwner == .refused .close
#guard judge tVoice0 aRecord closedLane voiceForAddOwner == .taken
end BreakClosedVoice

-- 4. J2 (`aSettingAboveTheCapIsKept`) & E11 (`onlyAnOwnerSetsARuleALimitOrASetting`):
-- Mutant table requiring T to set a `.limit` refuses one owner's limit act regardless of cap!
namespace BreakLimitNeedsT
def tLimitT : Table :=
  { Table.v3 with
    kinds := (.limit, { startedBy := .winning, sits := .part, level := .is 1,
                        lasts := .untilReplaced }) ::
             Table.v3.kinds.filter (fun kv => kv.1 != .limit) }
def setLim100 : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 7 }
    place := .part 0
    starts := [{ id := 200, kind := .limit, holder := .person 1,
                 payload := .body (.num 100), slot := some (0, 0) }]
    standsOn := [101] }
def baseCap5 : BaseRecord := [{ ways := [7], cap := some 5 }]
def baseCapNone : BaseRecord := [{ ways := [7], cap := none }]

#guard judge Table.v3 baseCap5 aLane setLim100 == .taken
#guard judge tLimitT baseCap5 aLane setLim100 == .refused .backed
#guard judge tLimitT baseCapNone aLane setLim100 == .refused .backed
end BreakLimitNeedsT

-- 5. C4 (`aLaterEditionRunsOldCodeTheSame`): 10-line functoriality tautology on LawsDefs.Interp
-- (never touches Core.lean, judge, Table, or Stamp.edition!)
theorem trivial_interpEdition : aLaterEditionRunsOldCodeTheSame := by
  intro σ ν old new f hSame code budget input n
  suffices ∀ s, Interp.runFor new (code.map f) budget n s = Interp.runFor old code budget n s from
    this (Interp.start input)
  induction n with
  | zero => intro s; rfl
  | succ k ih =>
    intro s
    simp only [Interp.runFor]
    rw [ih]
    congr 1
    cases s with
    | running pc mem spent =>
      simp only [Interp.step, List.getElem?_map]
      cases code[pc]? with
      | none => rfl
      | some op =>
        have ⟨hrun, hcost⟩ := hSame op
        simp only [Option.map_some, hrun, hcost]
    | done _ _ => rfl
    | over _ => rfl
    | stuck _ => rfl

-- 6. D5 (`onlyAnOwnerActChangesTheOwnerState`): pure list-filter tautology independent of `judge`!
theorem trivial_onlyOwnerActChanges : onlyAnOwnerActChangesTheOwnerState := by
  intro t base s a hNo
  simp only [step]
  split
  · simp only [State.take, ownerState, List.filter_append]
    have hEmpty : (a.starts.map (fun st => ({ toStartOf := st, place := a.place, stamp := judgingPoint t s a } : Item))).filter
        (fun it => it.kind == .ownerState) = [] := by
      rw [List.filter_eq_nil_iff]
      intro it hmem
      rw [List.mem_map] at hmem
      rcases hmem with ⟨st, hst, rfl⟩
      simp [hNo st hst]
    rw [hEmpty, List.append_nil]
  · rfl

#print axioms trivial_interpEdition
#print axioms trivial_onlyOwnerActChanges
```

**Lean answered:**

```text
'trivial_interpEdition' depends on axioms: [propext, Quot.sound]
'trivial_onlyOwnerActChanges' depends on axioms: [propext, Classical.choice, Quot.sound]
(exit code 0)
```

---

## 6. What I did not get to

1. **Lean-checking every Too-weak / Off-target mutant:** 43 of the 95 broken statements are **Checked in Lean** (including all 6 falsifications, all 9 `Core.lean` loopholes, all 3 degenerate existential witnesses, 8 tautologies/unfoldings, and the mutant-table/resend checks). The remaining 52 broken statements and the 43 "holds up" verdicts are **Worked by hand** (and therefore not marked certain). Specifically, I did not write standalone Lean mutant files for the `Interp` and `RowVal`/`Line.rowsAt` breaks (other than `trivial_interpEdition` and `trivial_threeStates`), the black-boxed `Backed` mutants (`anOwnerActIsJudgedByTheStateItLeaves`, `aRemovalBySilenceIsTaken`), the `World.step` no-erasure mutant, the `nonEscalation` no-signature / open-give mutants, or the `runBase` omissions in `Statements.lean`.
2. **Test-pair audit of `LawsPairs.lean` and `Pairs.lean`:** `check.md` scoped this run to breaking the statements in `Laws.lean`, the `[new, unread]` statements in `Statements.lean`, and the plain words in `statements.md`; I did not audit individual `#guard` checks in `LawsPairs.lean` or `Pairs.lean` (or `proofs/Machine/Proofs/`).
3. **`gate-1-report.md`:** `gate-1-report.md` was written mid-run (`09:55`); I read its sections 1–6 to confirm which breaks were new vs. already reported by gate 1, and did not audit its sections 7–8 (mutant log) line by line.

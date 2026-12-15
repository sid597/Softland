# Faults of run 3

Made by stage 0b from `R3/ledger.md` (its 79 rows marked `fault`, minus run 4's K180, K235 and K247) and from `R3/sitting-2-answers.md` (Q1 to Q16), against the laws of the fourth pass in `proofs/LAWS.md`. Copying and sorting only: "not said" is written where a row or its source does not say a thing. `R2` is `src/proposal/waist1-machine-2026-12-15/run-2`, `R3` is `src/proposal/waist1-machine-2026-12-15/run-3`.

How to read it. A ledger row that is two kinds of fault is two rows, so one ledger id can stand in two or three tables. The column "whose, from" says what said whose it is (the row's note, or the source's own words); where it quotes the source and not the note, a session that doubts it should read the source. The smallest case is the place in the source where the ledger found the point (`path:line`); for `check-neon.md` rows it adds the line of the break's detail in section 3, and the histories are in section 5. "The check" is a statement by its Lean name and section, a harness difference, or "none yet" (stage 1's guards and stage 2's pairs will be the check). Rows from an answer have ledger id `Qn`; where a ledger row already holds the same point the answer is added to that row's "answer" column and no new row is made. Q8 and Q16 give no row of their own: the answers file names no change of the core, a statement or a build under them (Q8 is eight lines of `LAWS.md`; Q16 is six lines whose content is Q4, Q9 and Q11 row 3).

**Counts.** 121 rows in all.

- Core (`Core.lean` must change): 30
- Statement, section A: 1
- Statement, section B: 4
- Statement, section C: 1
- Statement, section D: 11
- Statement, section E: 3
- Statement, section F: 5
- Statement, section G: 5
- Statement, section H: 1
- Statement, section I: 5
- Statement, section J: 0
- Statement, section not said: 2
- Statement, section S (dual game): 0
- Statement, section T (non-escalation): 1
- Statement, section U (non-interference): 1
- Build B: 5
- Build C: 4
- Build D: 2
- Build E: 1
- Build F: 4
- Harness: 7
- Fusion: 4
- Page: 9
- Not said: 15
- Run 4's, not mended in this run: 3 (K180, K235, K247)

## Core (`Core.lean` must change)

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F001 | K025 | 45 (3, 15, 41) | Stored code run by the core writes only inside its lane; a write into another lane goes as an intent that a worker with a right there performs. The Lean moves from release B to C. | none yet | proofs/PASS-3.md:394 (Added when the mend of the core and the builds returned) | Q7 | note |
| F002 | K032 | 21, 26 | A challenge is against one ownership, by its id; a removed and re-seated owner is a new ownership and an old challenge does not reach it. (The Lean reads it two ways.) | none yet | proofs/PASS-3.md:482 (The list, continued) | - | source (the Lean reads it two ways); the note says "C follows" |
| F003 | K061 | 53 | A voice names the owner state it was given under; a stale voice is kept, counts for nothing, and still stops her clock. | none yet | R2/mend-core-report.md:215 (§5 item E) | - | note, source (mend-core §5 E) |
| F004 | K066 | 17, 32, 33, 55 | The making act is on the fixed path: signed when the lane is born with signatures on; an agent has no key and cannot make such a lane. | none yet | R2/mend-core-report.md:243 (§5 item J) | - | note, source (mend-core §5 J) |
| F005 | K079 | 43, 44 | One count applies to every party: the judge counts a thing to the same root it holds the act against, and the record counts to that root too (no borrower unlimited, no lender drained by a borrower). | oneCountAppliesToEveryParty (B) | R2/gate-1-report.md:299 (§3 Three statements that the core breaks) | Q1, Q5, Q12 | note ("waits on Q1 and Q5"); Q12 holds the same point (count goes to the person whose agent it is) |
| F006 | K080 | 23 | `:system` owns nothing and writes no fact: a right lent to `:system` is not taken and nothing is written under it. | systemOwnsNothingAndWritesNoFact (D) | R2/gate-1-report.md:311 (§3 Three statements that the core breaks) | - | source (gate 1 §3), note |
| F007 | K081 | 19 | A lane limit applies only to ordinary writes and gives; a voice naming a give is not refused in a limit's name on the fixed path. | aLimitAppliesOnlyToWritesAndGives (D) | R2/gate-1-report.md:314 (§3 Three statements that the core breaks) | - | source (gate 1 §3), note |
| F008 | K090 | 25 | An agent only borrows: a hand of the policy given to an agent is refused; it borrows the hand from a person who holds it. | none yet | R2/gate-1-report.md:367 (§4 Questions that the laws do not answer) | - | note |
| F009 | K100 | 26, 28 | A permission keeps its giver's name, so "ended by its giver" can be read. | none yet (cannot be stated on the core) | R2/gate-1-report.md:383 (§4 Sentences that cannot be stated on this core) | Q11 (row 4: a permission keeps two ids, given from and lent from) | note; Q11 row 4 holds the same point |
| F010 | K122 | 17, 59 (7, 13, 35, 36, 39, 40, 43, 45, 46) | An act stands only on a right, a hand, a voice, an ownership or the owner state, never on a row; how the act names it is Q1 A. | nonInterference (U) | R2/proofs-report-2-EZ.md:149 (§4.3) | Q1 | note |
| F011 | K123 | 40, 43 | A lender's count is not used up by a borrower's writes in a part she cannot see: the count goes to the person whose agent it is. | nonInterference (U) | R2/check-neon.md:20; §3 break detail, line 291 (§1 Tier 1 — NEW falsifications) | Q12 | note ("closed by Q12"); second channel of the same check |
| F012 | K127 | 23 | A hand of the global rules given to `:system` is refused; `:system` does not change them. | systemOwnsNothingAndWritesNoFact (D) | R2/check-neon.md:27; §3 break detail, line 325 (§1 Tier 2 — Known falsifications) | - | note ("the core's and the statement's") |
| F013 | K130 | 19, 55 | A lane limit (cap) does not refuse a non-making voice on the fixed path under `.limit`; only ordinary writes and gives. Same point as K081. | onlyTheMakingOfALaneIsJudgedByThePolicy (D) | R2/check-neon.md:33; §3 break detail, line 342 (§1 Tier 3 — Real Core.lean loopholes) | - | note ("Law 19; the statement's too"); source (FALSE on Core) |
| F014 | K171 | 24, 60 | Her own agent: a lend to an agent needs the right to give unless the agent is the lender's own, which the base keeps as a fact of its own set only by her. Until it is kept, a lend to an agent is a lend to someone else's agent. | none yet | branch path2/stands: R2/builds/B-report.md:169 (For Sid) | Q5 | note |
| F015 | K172 | 45 | A release is sent by a person and its holder is stored code; the Lean checks neither. | none yet | branch path2/stands: R2/builds/B-report.md:172 (For Sid) | - | source (B-report: "the Lean does not check"), note |
| F016 | K197 | 44 | A chain of causes has a maximum length; the Lean's default (0) and D's (none) disagree. The number is not said. | none yet | branch path2/line-editions: R2/builds/D-report.md:182 (For Sid) | - | source (D-report), note |
| F017 | Q1 | 59 | An act names the ids it stands on (her permission, her ownership); the verdict reads only those; a refusal names the right she holds. Reads are not acts. | none yet | R3/sitting-2-answers.md:38 | Q1 | answer |
| F018 | Q2 | 32, 36, 57 | One place per act, of four kinds (a part, the fixed path, the base's policy, one person's keys), carried by every act as one field; an act on a person's keys is signed by a key of hers, her first key apart. | none yet | R3/sitting-2-answers.md:51 | Q2 | answer |
| F019 | Q3 | 22, 28, 52 | Changing the base's policy, handing a piece of it and revoking another person's key take T, always, in the code; giving a permission stays a default a lane may raise. | none yet | R3/sitting-2-answers.md:61 | Q3 | answer |
| F020 | Q4 | 17, 21 | Any taken act of hers on the fixed path stops a challenged owner's clock; this is the default of a setting of the owner state, not a rule in the code. | none yet | R3/sitting-2-answers.md:70 | Q4 | answer |
| F021 | Q6 | 3, 55 | The making act lends nothing; while the lane is a draft the agent's standing in it is read from its lend in the base, and ends when that lend ends or the draft is taken over. | none yet | R3/sitting-2-answers.md:90 | Q6 | answer |
| F022 | Q11 row 1 | 38 | A slot says `hide` or `inherit`. | none yet | R3/sitting-2-answers.md:133 | Q11 | answer |
| F023 | Q11 row 2 | 5, 7 | A base point counts the base's taken acts that changed the policy or a person's record. | none yet | R3/sitting-2-answers.md:133 | Q11 | answer |
| F024 | Q11 row 3 | 17, 20, 21, 53 | The owner state holds seats, timer, signatures and how voices are counted as a value, plus law 53's three voice defaults and what stops a challenged owner's clock. | none yet | R3/sitting-2-answers.md:133 | Q11 | answer |
| F025 | Q11 row 4 | 26, 29 | What a permission covers is one value (a part by default; one exact act as one value of it). | none yet | R3/sitting-2-answers.md:133 | Q11 | answer |
| F026 | Q11 row 5 | 25, 26 | When an owner narrows a permission, what was lent from it stays, capped to what is left, and the permission keeps its id; ending stays the way to drop every lend. | none yet | R3/sitting-2-answers.md:133 | Q11 | answer |
| F027 | Q12 | 40, 43 | An agent's refusals go to the person whose agent it is, not to the person at the root of the lend (its count: see K079, K123). | none yet | R3/sitting-2-answers.md:153 | Q12 | answer |
| F028 | Q13 | 53 | A voice is used up when the act it lets through is taken, whoever sends that act. | none yet | R3/sitting-2-answers.md:161 | Q13 | answer |
| F029 | Q14 | 16, 56 | By default the base's owners may let a person who holds no key add a new first key, by T; a backup key set aside in advance stays the way that needs nobody. | none yet | R3/sitting-2-answers.md:167 | Q14 | answer |
| F030 | Q15 | 20 | In a closed lane the owners may still switch the silence timer on, by T. | none yet | R3/sitting-2-answers.md:175 | Q15 | answer |
| F122 | K249 | 54, 42 | An act's id names one act: two acts on two lanes never share an id (Q9: one hash of the sender, the lane and her value), so two firings of one stored reaction from two causes get two ids and both are judged. | `stamped_reactions_collide` (checked in Lean) | R3/check-fusion.md §1.3 and its Lean in §3 (`proofs/.lake/scratch/fusion/`) | Q9 | runner, from 0c |

## Statement, section A

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F031 | K117 | 3, 4, 5 | `aSecondRunGivesTheSameTables` is false: with two lanes under one number, a row judged at a base point the base does not have gives two runs that differ; `pointsExist` asks only the first lane's base point. | aSecondRunGivesTheSameTables (A) | R2/proofs-report-2-AD.md:123 (§4 The three that are false) | - | note, source (AD §4: "the statement, not the law") |

## Statement, section B

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F032 | K126 | 43, 44 | `oneCountAppliesToEveryParty` is too weak: it omits releases and earlier starts and leans on `actRoot`. | oneCountAppliesToEveryParty (B) | R2/check-neon.md:26; §3 break detail, line 317 (§1 Tier 2 — Known falsifications) | Q12 | note ("the statement's (stage 2)"); Q12 holds the count point |
| F033 | K136 | 9, 50 | `aTakenWriteIsWithinTheLimitInForce` is too weak: it leans on the core's `countFor`; it needs a count of its own. | aTakenWriteIsWithinTheLimitInForce (B, Laws.lean:202) | R2/check-neon.md:39; §3 break detail, line 373 (§1 Tier 3 — Real Core.lean loopholes) | - | note |
| F034 | Q9 | 54 | Statement: the act id is 16 bytes, one hash of the sender, the lane and her pick; her pick rides beside; the lane is not inside the id. | none yet | R3/sitting-2-answers.md:116 | Q9 | answer |
| F035 | Q11 row 2 | 5, 7 | Statement: a base point counts the base's taken acts that changed the policy or a person's record. | none yet | R3/sitting-2-answers.md:133 | Q11 | answer |

## Statement, section C

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F036 | K139 | 13, 19, 36, 39 | `aRuleRefusesOnlyARowOfItsOwnPart` is too weak: omits `isLatest` on part rules and "no stale rule stored" on the default `.stale .latest`. | aRuleRefusesOnlyARowOfItsOwnPart (C) | R2/check-neon.md:42; §3 break detail, line 394 (§1 Tier 3 — Real Core.lean loopholes) | - | source |

## Statement, section D

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F037 | K127 | 23 | `systemOwnsNothingAndWritesNoFact` is too weak: it forgets `.hand`, so `:system` holds a hand of the global rules. | systemOwnsNothingAndWritesNoFact (D) | R2/check-neon.md:27; §3 break detail, line 325 (§1 Tier 2 — Known falsifications) | - | note ("the core's and the statement's") |
| F038 | K130 | 19, 55 | `onlyTheMakingOfALaneIsJudgedByThePolicy` checks only the tag `.refused .policy`, so a cap that refuses under `.limit` passes it. | onlyTheMakingOfALaneIsJudgedByThePolicy (D) | R2/check-neon.md:33; §3 break detail, line 342 (§1 Tier 3 — Real Core.lean loopholes) | - | source |
| F039 | K132 | 21 | `aSecondChallengeChangesNothing` holds `now` and `timer` fixed, so it hides that a second challenge is taken, moves the fixed path's time and flips a refused removal to taken. (Core: not said.) | aSecondChallengeChangesNothing (D) | R2/check-neon.md:35; §3 break detail, line 352 (§1 Tier 3 — Real Core.lean loopholes) | - | source ("Too weak + Off target"); note says only "Law 21" |
| F040 | K138 | 17, 20, 22, 47, 48, 52, 53 | `anActThatTakesTPassesInOneWay` omits smuggled `.voice` starts, the holder (`v.holder = .person seat.person`) and the ending of an ownership in `takesT`; the `contentOf` piece is Q13's. | anActThatTakesTPassesInOneWay (D) | R2/check-neon.md:41; §3 break detail, line 386 (§1 Tier 3 — Real Core.lean loopholes) | Q13 | note |
| F041 | K141 | 19, 20 | `whatAClosedLaneTakes` allows `.voice` unconditionally, so a mutant that takes voices for adding owners in a closed lane passes; it must also take the silence timer switched on by T (Q15). | whatAClosedLaneTakes (D) | R2/check-neon.md:44; §3 break detail, line 404 (§1 Tier 3 — Real Core.lean loopholes) | Q15 | note ("with K021"); Q15 holds the closed-lane point |
| F042 | K146 | 21 | `herAnswerStopsHerClock` is positive half only: nothing stops a person's own part-write or refused act stopping her clock; it allows voices for non-T acts. | herAnswerStopsHerClock (D) | R2/check-neon.md:49; §3 break detail, line 427 (§1 Tier 3 — Real Core.lean loopholes) | Q4 | note ("waits on Q4") |
| F043 | Q3 | 22, 52 | Statement: changing the base's policy, handing a piece of it and revoking another person's key take T in the code; giving a permission is a default a lane may raise. | none yet | R3/sitting-2-answers.md:61 | Q3 | answer |
| F044 | Q6 | 55 | Statement: the making act lends nothing; the agent's standing in a draft lane is read from its lend in the base. | none yet | R3/sitting-2-answers.md:90 | Q6 | answer |
| F045 | Q11 row 3 | 17, 21, 53 | Statement: the owner state's form (seats, timer, signatures, voice counting, the three voice defaults, what stops a challenged owner's clock). | none yet | R3/sitting-2-answers.md:133 | Q11 | answer |
| F046 | Q13 | 53 | Statement: a voice is used up when its act is taken, whoever sends it (the part of K138 not in `contentOf`). | none yet | R3/sitting-2-answers.md:161 | Q13 | answer |
| F047 | Q14 | 16 | Statement: a person who holds no key may add a new first key once the base's owners allow it, by T; a pre-set backup key needs nobody. | none yet | R3/sitting-2-answers.md:167 | Q14 | answer |

## Statement, section E

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F048 | K142 | 7, 28 | `aPermissionIsEndedByOneOfFour` omits `stands` on `.lenderAbove` (a dead lender ends a sub-lend and moves the part's clock) and is safety-only. | aPermissionIsEndedByOneOfFour (E) | R2/check-neon.md:45; §3 break detail, line 408 (§1 Tier 3 — Real Core.lean loopholes) | - | source |
| F049 | Q11 row 4 | 26, 29 | Statement: what a permission covers is one value; a permission keeps two ids. | none yet | R3/sitting-2-answers.md:133 | Q11 | answer |
| F050 | Q11 row 5 | 25, 26 | Statement: narrowing a permission leaves what was lent from it, capped to what is left, under the same permission id. | none yet | R3/sitting-2-answers.md:133 | Q11 | answer |

## Statement, section F

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F051 | K129 | 21, 32, 53 (note: 23, 32) | `everyActOnTheFixedPathIsSigned` exempts `a.sender.who = .system`, letting `:system` send an unsigned owner act. (Core: not said.) | everyActOnTheFixedPathIsSigned (F) | R2/check-neon.md:32; §3 break detail, line 337 (§1 Tier 3 — Real Core.lean loopholes) | - | source ("Too weak + Off target"); note says only "Laws 23, 32" |
| F052 | K134 | 17, 34, 56, 57 (note: 9, 56) | `everyKindSitsWhereTheTableSays` never checks `baseOnly` (a lane that is not the base takes a key and a global rule) and encodes session places outside law 57. | everyKindSitsWhereTheTableSays (F) | R2/check-neon.md:37; §3 break detail, line 362 (§1 Tier 3 — Real Core.lean loopholes) | Q2 | note ("its places wait on Q2") |
| F053 | Q2 | 32 | Statement: an act on a person's keys is signed by a key of hers, her first key apart. | none yet | R3/sitting-2-answers.md:51 | Q2 | answer |
| F054 | Q10 | 32 | Statement: where signatures are on, the signature rides beside the act, names the key and signs the act id's digest; the scheme is a value of the key. | none yet | R3/sitting-2-answers.md:125 | Q10 | answer |
| F055 | Q14 | 56 | Statement: a person with no key may add a new first key once the base's owners allow it (law 56). | none yet | R3/sitting-2-answers.md:167 | Q14 | answer |

## Statement, section G

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F056 | K133 | 39 | `aStaleWriteIsRefusedByDefault` stays true when `staleIsARule := false`: it does not tell a rule of the part from a rule in the code. | aStaleWriteIsRefusedByDefault (G) | R2/check-neon.md:36; §3 break detail, line 357 (§1 Tier 3 — Real Core.lean loopholes) | - (answer 3 of the first sitting) | note |
| F057 | K140 | 29, 39 | `aWriteThatNamesNoRowIsTaken` omits `isLatest` in its rule hypothesis and does not cover `Rule.stale .never` overriding stale. | aWriteThatNamesNoRowIsTaken (G) | R2/check-neon.md:43; §3 break detail, line 400 (§1 Tier 3 — Real Core.lean loopholes) | - | source |
| F058 | Q2 | 36 (57) | Statement: an act's place is one of four kinds (law 57 has no section letter in `Laws.lean`). | none yet | R3/sitting-2-answers.md:51 | Q2 | answer |
| F059 | Q11 row 1 | 38 | Statement: a slot says `hide` or `inherit`. | none yet | R3/sitting-2-answers.md:133 | Q11 | answer |
| F060 | Q12 | 40 | Statement: an agent's refusals go to the person whose agent it is. | none yet | R3/sitting-2-answers.md:153 | Q12 | answer |

## Statement, section H

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F061 | Q7 | 45 | Statement: stored code run by the core writes only into its own lane; a write into another lane goes as an intent. | none yet | R3/sitting-2-answers.md:99 | Q7 | answer |

## Statement, section I

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F062 | K121 | 47, 48, 52 | `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` is false on a state that is not well made (a hold on the fixed path): add "it does not sit on the fixed path". | bytesAndAVaultEntryAreErasedByTheirPersonOrByT (I) | R2/proofs-report-2-EZ.md:128 (§4.2) | - | note, source (EZ §4.2) |
| F063 | K125 | 47, 48, 52 | The same statement never checks that bytes are deleted, nor voters, nor liveness. | bytesAndAVaultEntryAreErasedByTheirPersonOrByT (I) | R2/check-neon.md:22; §3 break detail, line 306 (§1 Tier 1 — NEW falsifications) | - | note ("the statement's (stage 2)") |
| F064 | K143 | 47 | `erasingOneHoldRemovesNoOther` is empty: a `World.step` that never erases bytes passes it. | erasingOneHoldRemovesNoOther (I) | R2/check-neon.md:46; §3 break detail, line 415 (§1 Tier 3 — Real Core.lean loopholes) | - | source |
| F065 | K144 | 46 | `bytesAreKeptOnlyForATakenUpload` is empty: a `World.step` that never deletes ended holds' bytes passes it. | bytesAreKeptOnlyForATakenUpload (I) | R2/check-neon.md:47; §3 break detail, line 419 (§1 Tier 3 — Real Core.lean loopholes) | - | source |
| F066 | K145 | 46, 47 | `aHoldIsMadeOnlyByUploading` never touches `World.step` or uploaded bytes or the digest; (the wrong lender is K079). | aHoldIsMadeOnlyByUploading (I) | R2/check-neon.md:48; §3 break detail, line 423 (§1 Tier 3 — Real Core.lean loopholes) | - | source |

## Statement, section J

No row.


## Statement, section not said

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F067 | Q1 | 59 | Statement: an act names the ids it stands on and the verdict reads only those (law 59 has no section letter in `Laws.lean`). | none yet | R3/sitting-2-answers.md:38 | Q1 | answer |
| F068 | Q5 | 60 | Statement: whose agent an agent is is a fact of the base that only that person sets, apart from her lends (law 60 has no section letter). | none yet | R3/sitting-2-answers.md:79 | Q5 | answer |

## Statement, section S (dual game)

No row.


## Statement, section T (non-escalation)

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F069 | K137 | 17, 21, 22, 24, 32, 52, 53, 56 | `nonEscalation` cites laws 24 and 32 and does not state them; omits smuggled `.voice` starts and `.hand` provenance/holder; ignores her own part-write or refused act stopping her clock. | nonEscalation (T) | R2/check-neon.md:40; §3 break detail, line 377 (§1 Tier 3 — Real Core.lean loopholes) | Q4 | note ("her own clock waits on Q4") |

## Statement, section U (non-interference)

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F070 | K123 | 7, 13, 35, 36, 39, 40, 43, 45, 46 | `nonInterference` is too weak: `State.hides` smuggles `countFor`'s cross-person leak, omits `.rule`/`.limit`/`.given`/`.lent`, excludes reactions and bytes. | nonInterference (U) | R2/check-neon.md:20; §3 break detail, line 291 (§1 Tier 1 — NEW falsifications) | - | note ("the statement's gaps are stage 2's") |

## Build B

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F071 | K171 | 24, 60 | B asks `:own-agent?` and defaults it to yes; whose agent an agent is must be read from the base's fact (Q5). | none yet | branch path2/stands: R2/builds/B-report.md:169 (For Sid) | Q5 | note |
| F072 | K175 | 28 | "The same four can see it" (an owner's permission) is not written in B. | none yet | branch path2/stands: R2/builds/B-report.md:187 (For Sid) | - | note ("not built in B") |
| F073 | K222 | 24 | A lend to herself: B refuses it; no law refuses it (it hangs and raises nothing); B follows. | harness difference (G-report) | branch path2/conformance: R2/builds/G-report.md:736 (For Sid / Differences where the laws do not say which side is right) | - | note ("B follows") |
| F074 | K223 | 24 | An empty right passed to another person by one who may not give: B takes it; passing needs the right to give whatever is passed; B follows. | harness difference (G-report) | branch path2/conformance: R2/builds/G-report.md:739 (For Sid / Differences where the laws do not say which side is right) | - | note ("B follows") |
| F075 | Q1 | 59 | An act names the ids it stands on and the verdict reads only those; B and C mend the differences of that cause to it. (OPENER stage 2 says B and C; the answer does not.) | none yet | R3/sitting-2-answers.md:38 | Q1 | OPENER stage 2 and answer |

## Build C

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F076 | K032 | 21, 26 | A challenge is against one ownership by its id; C follows. | none yet | proofs/PASS-3.md:482 (The list, continued) | - | note ("C follows"); the Lean is a core row |
| F077 | K183 | 53 | A voice taken back after its act lands: C refuses it ("before the act lands"). | none yet | branch path2/voices: R2/builds/C-report.md:150 (For Sid) | - | note ("C refuses a take-back after it") |
| F078 | K229 | 21, 53 | Two "I am here"s or two challenges in one act: C refuses it; no law does; C follows the machine. | harness difference (G-report) | branch path2/conformance: R2/builds/G-report.md:756 (For Sid / Differences where the laws do not say which side is right) | - | note ("C follows") |
| F079 | Q1 | 59 | An act names the ids it stands on and the verdict reads only those; B and C mend the differences of that cause to it. (OPENER stage 2 says B and C; the answer does not.) | none yet | R3/sitting-2-answers.md:38 | Q1 | OPENER stage 2 and answer |

## Build D

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F080 | K030 | 4, 6 | The door stamps only a rules edition every gate holds; a gate that meets an edition it does not hold stops its line and does not refuse. D refuses today. | none yet | proofs/PASS-3.md:441 (The list, continued) | - | note ("D refuses today") |
| F081 | K197 | 44 | D has no maximum on a chain of causes; the Lean's default is 0 (the number is not said). | none yet | branch path2/line-editions: R2/builds/D-report.md:182 (For Sid) | - | note |

## Build E

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F082 | K208 | - (word "layer") | E's names use "layer" for one part of one lane as a read meets it; `src-store/CLAUDE.md` asks the store not to use the word for its unit; E's names change at the join. | none yet | branch path2/read-cover-fence: R2/builds/E-report.md:144 (For Sid) | Q8 (law 37's own "layers") | note |

## Build F

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F083 | K210 | 22, 28, 52, 56 | F's table needs a column of its own for one owner's give, apart from the holder's right to give (`:give`). | none yet | branch path2/allowed-intents: R2/builds/F-report.md:123 (For Sid) | Q3 | note |
| F084 | K217 | 55, 58 | Two numbers of the policy have no kind in F's table: the pace of making lanes and a door's distances. | none yet | branch path2/allowed-intents: R2/builds/F-report.md:152 (For Sid, item 4) | - | note |
| F085 | K220 | 20 | Law 20 cannot tell a removal by silence from another owner act after close from the act alone; it reads the owner state's form. | none yet | branch path2/allowed-intents: R2/builds/F-report.md:165 (For Sid) | Q11 (row 3) | note |
| F086 | K227 | 19 | End level: F gives 1, the machine 0, for the eight kinds nobody may end (and a voice for a removal by silence); F follows the machine. | harness difference (G-report) | branch path2/conformance: R2/builds/G-report.md:750 (For Sid / Differences where the laws do not say which side is right) | - | note ("F follows the machine") |

## Harness

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F087 | K177 | 24 | B's assumptions 1 to 5 are each a reading of law 24 or of an input; "the harness holds each reading" (the note names no change). | none yet | branch path2/stands: R2/builds/B-report.md:198 (For Sid) | - | note |
| F088 | K192 | 16, 20, 21, 53 | Assumed beyond the table of inputs (`:borrows-from?`, `:base?`, the act's form, "open", ownerships as seats, law 16 for new owners only, a second challenge being taken); "the harness holds each". | none yet | branch path2/voices: R2/builds/C-report.md:185 (For Sid) | - | note |
| F089 | K233 | 9, 22, 44, 55 | The harness holds no act of the base (sign-in way, cap, global rule, longest chain, who may make lanes, a hand, a right to make lanes); it holds the base as a record of policies. | none yet | branch path2/conformance: R2/builds/G-report.md:772 (For Sid / Kinds of act the whole run could not judge) | Q2 | note ("waits on Q2") |
| F090 | K234 | 16, 30 | The harness's step reads the sign-in way's standing at the judging point from the base's policy (the check itself is run 4's). | harness difference "sign-in" (G-report) | branch path2/conformance: R2/builds/G-report.md:777 (For Sid / Kinds of act the whole run could not judge) | - | note |
| F091 | K236 | 7 | The harness compares the time of a judging point in a part (D). | none yet | branch path2/conformance: R2/builds/G-report.md:787 (For Sid / What the harness does not compare) | - | note |
| F092 | K237 | 40 | The harness compares the receipt of a taken act (E). | none yet | branch path2/conformance: R2/builds/G-report.md:788 (For Sid / What the harness does not compare) | - | note |
| F093 | K238 | - | The harness compares `allowed` for an act that Live or Backed refuses or a check of D or C turns away (F): 11,146 of 30,000 questions. | none yet | branch path2/conformance: R2/builds/G-report.md:789 (For Sid / What the harness does not compare) | - | note |

## Fusion

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F094 | K033 | 49 | The stored rules of one part, the owners of one lane and the dead lends a party holds have no ceiling; the mend is the tallies kept at write (K160, fusion option B), not a ceiling on seats; under Q1 A no dead lend is walked. | none yet | proofs/PASS-3.md:495 (Added when the fusion returned) | Q1 | note |
| F095 | K152 | 28, 49 | Dead-parent `.lent` items in ambient `maySee` are unbounded (`¬ ActBounded` at `Table.v3`); under Q1 A the walk goes away. | `ActBounded` at `Table.v3` (Lean) | R2/fusion-report.md:195 (§7 table #3, detail 3 (:209)) | Q1 | note |
| F096 | K155 | 13, 49 | Distinct active `.rule` slots on one place (and `.globalRule` on the base) are unbounded; a ceiling on the rule slots of one place, its number in the base's policy. | `ActBounded` at `Table.v3` (Lean, worked by hand) | R2/fusion-report.md:196 (§7 table #4, detail 4 (:215)) | - | note |
| F097 | K158 | 17, 49 | `OwnerState.seats` fanout is unbounded: no small act reads every seat; a ceiling on seats (number in the base's policy) or tallies kept at write; the second keeps large lanes open. | `ActBounded` at `Table.v3` (Lean) | R2/fusion-report.md:197 (§7 table #5, detail 5 (:219)) | - | note |

## Page

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F098 | K018 | 7, 21 | An act that starts nothing and ends nothing is refused for its form (as the machine page stood, anyone signed in could move a place's clock). (Core: not said.) | none yet | proofs/PASS-3.md:343 (After the third pass / The list) | - | source ("as the machine page stood") |
| F099 | K053 | 23, 54, 55 | The making act is sent by the maker, not `:system`; `shapes.md` entry 5 of 2 December has it as `:system` (a session's form). | none yet | R2/shapes.md:886 (§16 Where two laws … do not agree) | - | note ("premise mended"), source (shapes.md §16) |
| F100 | K185 | 53 | The brief's line "the owner state it stands on" in the content of an act is mended; the code and the Lean are right (content is place, starts and ends). | none yet | branch path2/voices: R2/builds/C-report.md:157 (For Sid) | - | note ("the brief's line is mended") |
| F101 | K211 | 48 | A vault entry sits beside the lines (law 48); "she has signed in" sits in her record; MACHINE.md §11, `shapes.md` §7 and `Core.lean` differ. Where that record sits waits on Q2. | none yet | branch path2/allowed-intents: R2/builds/F-report.md:135 (For Sid, item 2) | Q2 | note |
| F102 | K212 | 19, 21 | A challenge is on the fixed path, level 0; MACHINE.md §6 says level 1; the machine's page follows. | none yet | branch path2/allowed-intents: R2/builds/F-report.md:138 (For Sid, item 2) | - | note |
| F103 | K213 | 30 | A sign-in way is an item ended by T or its handed holder; `shapes.md` has it replaced by a new value and follows `Table.v3`. | none yet | branch path2/allowed-intents: R2/builds/F-report.md:141 (For Sid, item 2) | - | note |
| F104 | K214 | 39 | A row's `:lasts` is "until replaced" (the core); MACHINE.md has "-"; the machine's page follows the core. | none yet | branch path2/allowed-intents: R2/builds/F-report.md:144 (For Sid, item 2) | - | note |
| F105 | K242 | 54 | `MACHINE.md` §14 says the machine falls if a check needs a fourth thing beside started, ended and reached; law 54 makes the line keep its act ids, a fourth thing; the page names it. | none yet | R2/MORNING.md:177 (The machine's own test fired) | - | note |
| F106 | K240 | - | Where a statement's plain words (`statements.md`) say more than its law, the words follow the law (the page part of the 68 rows). | none yet | R2/MORNING.md:14 (The one thing to know first) | - | note |

## Not said

| id | ledger id | laws | what the law asks | the check that shows it | where its smallest case is | answer | whose, from |
|---|---|---|---|---|---|---|---|
| F107 | K019 | 49 | [whose: not said] Depth and size of an act are checked first, at the door; a thing that breaks them is turned away and is not an act (a refused act took 32 s; a refused thing 600 sets deep is kept and cannot be written). | none yet | proofs/PASS-3.md:347 (After the third pass / The list) | - | note says "at the door"; source says "today" |
| F108 | K023 | 2, 54 | [whose: build, letter not said; also law 2 wording] A refused act uses up its id; the same act sent again is answered with its refusal and not judged again. | none yet | proofs/PASS-3.md:371 (After the third pass / The list) | - | note ("Builds drop the input that turns it off") |
| F109 | K083 | 13, 39 | [whose: statement, section C or G not said] A part that stores its own rule on a stale write has changed a setting, not a rule that refuses; the default is the first value in the part's slot; "the statement is mended". | none yet | R2/gate-1-report.md:328 (§4 Two laws that clash) | - | note |
| F110 | K087 | 35, 36, 40 | [whose: not said] A verdict says the same word for an id that is hidden from her and an id that does not exist. | none yet | R2/gate-1-report.md:350 (§4 Questions that the laws do not answer) | - | note |
| F111 | K088 | 36, 42 | [whose: not said] "Only a stored reaction carries a cause" is checked before the cause is held against the record. | none yet | R2/gate-1-report.md:355 (§4 Questions that the laws do not answer) | - | note ("the mend is the report's") |
| F112 | K207 | 37 | [whose: statement or page, not said] "A stack with a layer repeated reads the same" holds only when the copy sits below; the sentence is narrowed to what holds. | none yet | branch path2/read-cover-fence: R2/builds/E-report.md:139 (For Sid) | - | note |
| F113 | K209 | 34-40 | [whose: build E per source; "no build wrote" per source; not said] The gate's parts of laws 37, 39, 40 that no build wrote (`:replaces` needing see, stale refusal, "a verdict never reads through them", "she can raise it"). | none yet | branch path2/read-cover-fence: R2/builds/E-report.md:148 (For Sid) | - | note ("See K122") |
| F114 | K225 | 2, 4 | [whose: not said (machine vs builds D and level 2)] One order of checks, the machine page's, so a refusal carries one name. | harness difference (G-report) | branch path2/conformance: R2/builds/G-report.md:745 (For Sid / Differences where the laws do not say which side is right) | - | note |
| F115 | K231 | 55 | [whose: build, letter not said] No build judges the making act's shape (one "open", one ownership, one owner state of one seat); its lend waits on Q6. | none yet | branch path2/conformance: R2/builds/G-report.md:764 (For Sid / Kinds of act the whole run could not judge) | Q6 | note |
| F116 | K232 | 22, 48, 55 | [whose: build, letter not said] Not built: a vault entry, a change of the base's policy by its hand, the end of a hand or of a right to make lanes. | none yet | branch path2/conformance: R2/builds/G-report.md:769 (For Sid / Kinds of act the whole run could not judge) | - | note |
| F117 | K240 | - | [whose: statement, section not said] Where a statement's plain words carry the law and the Lean says less, the Lean statement is mended (68 of 175 rows of `statements.md`; stage 2). | none yet | R2/MORNING.md:14 (The one thing to know first) | - | note |
| F118 | Q9 | 54 | [whose: core or statement, not said (act form is run 4's brief A)] Act id of 16 bytes: one hash of the sender, the lane and a value she picks; her pick rides beside; the lane is not written inside; the digest beside it covers what she sent without the door's stamps. | none yet | R3/sitting-2-answers.md:116 | Q9 | answer does not say |
| F119 | Q10 | 32 | [whose: core or statement, not said] Where signatures are on, the signature rides beside the act and says which key; it signs Q9's digest; the scheme is a value of the key; the first edition ships one. | none yet | R3/sitting-2-answers.md:125 | Q10 | answer does not say |
| F120 | Q11 row 6 | - | [whose: core or build, not said] The act's list of fields is number 1, made again. | none yet | R3/sitting-2-answers.md:133 | Q11 | answer does not say |
| F121 | Q2 | 32, 36, 57 | [whose: build, not said] The four kinds of place in one field of an act (builds that carry a place: not said which). | none yet | R3/sitting-2-answers.md:51 | Q2 | answer does not say |

## Run 4's, not mended in this run

| ledger id | laws | the point | why it is run 4's |
|---|---|---|---|
| K180 | 32, 20 | Whether the line is the base: C takes `:base?` as an input (brief H, the join). | `C-report.md:138`; the ledger note says run 4's |
| K235 | 32 | A check of a key signature: brief A writes it and brief H's gate calls it with the base's key. | `G-report.md:779`; the ledger note says run 4's |
| K247 | 58 | `rama-pitfalls` verdict NEEDS-REVISION: ceilings with no number (its ceilings part is K033's, run 3), and a stamp ahead of a task's copy of the base (law 58 "only a door appends"); brief H. | `MORNING.md:391`; the ledger note says run 4's |

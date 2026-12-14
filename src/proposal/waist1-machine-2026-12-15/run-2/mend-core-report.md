# The machine and its Lean core, brought in line with the third pass — report

Written 15 December 2026 by the session that did step 2a of run 2, from
[mend-core.md](mend-core.md) and [mend-list.md](mend-list.md). Every line is a
session's. The authority was `proofs/LAWS.md` as committed in `a1bb6a51`
("v3"). Nothing here is proved: the proofs are the next session's.

## 1. Result

**Done.** `lake build Machine.Core Machine.Statements Machine.Pairs` is green.
The three files hold no `sorry`, `axiom`, `partial`, `opaque` or
`native_decide`.

| File | Lines | What it holds now |
|---|---:|---|
| `proofs/Machine/Core.lean` | 1,999 | The machine. `Table.v3` is the laws of the third pass; `Table.page` is the laws before it |
| `proofs/Machine/Statements.lean` | 1,045 | 75 statements: 43 stand, 13 restated, 19 new. 1 was retired |
| `proofs/Machine/Pairs.lean` | 1,779 | A test pair for each: 459 checks, all passing |
| `proofs/MACHINE.md` | | Follows the Lean, section by section; new §18, "In symbols" |
| `../statements.md` | | The table for Sid, with the new column |

**`Table.page` is untouched as a value.** The text of its definition is the
same, byte for byte. Every field added for the third pass is off unless a
table names it, and `Table.v3` names every field. Section 7 says how this was
checked.

**`Table.machine` is gone.** It was the proposal written before the third
pass. No statement needs it as a value of its own, so it became `Table.v3`:
every statement that said `Table.machine` now says `Table.v3`.

**Three statements were false of the third pass as they were written**, and
are restated or retired for it. Each had "an act that the three functions
would take" where law 54 needs "an act that the line takes": an act whose id
is used is not taken, whatever its merits. They are `aTakenActIsNotTakenAgain`
(retired), `anIAmHereClosesTheKeyWindow` and `everyOwnerActHasItsOwnState`.
The same change was made inside `silenceTakesTheSetTime`.

**One thing found by running it, for P15:** under P15's option A (signing in
gives a key whenever she holds none) the level-0 lemma fails in one line.
Revoking her last key only takes away, and it turns her refused act, an
unsigned new key, into a taken one. A test pair shows it. Under the stricter
reading that the Lean takes, the lemma holds.

## 2. The mend list, item by item

"§" is a section of `MACHINE.md`. Names in code type are definitions of
`Core.lean`.

| Item | Result | Definitions | Sections |
|---|---|---|---|
| 0. The table for v3 | **Done.** `Table.v3` names every field. `Table.page` unchanged. `Table.machine` became `Table.v3`. Where v3 leaves a thing to data it is a field of the table or of the policy | `Table.v3`, `Table`, `Code`, `Policy`, `SignIns` | header, §11, §12, §16 |
| 1. The line keeps its act ids | **Done.** An id has two halves; the step reads the record before the three functions; a repeat is answered, another thing gets a word; an id that does not carry its sender is refused and uses no id | `ActId`, `Act.id`, `Act.idOk`, `Act.sent`, `Answer`, `Line.held`, `Line.answer`, `Line.step`, `replies`, `World.step`, field `idsOnce` | §1, §2, §3, §4, §5, §14 |
| 2. The cause | **Done, and one part differently.** The stamp holds the cause's id, the place it sat in or "another lane", and the chain's length. Checked: only a stored reaction carries one; the chain has a maximum; the id comes from the cause; the stamp is true to the record where the cause is in the same line. **Differently:** a cause in another lane is believed, but the act still has to stand on a release (section 5, A) | `Party.reaction`, `Cause`, `Act.cause`, `Act.depth`, `Line.causeOk`, `caused`, `released`, `releasedHere`, `Kind.release`, `Code.maxCauses`, field `causes` | §2, §4, §5, §11, §13 |
| 3. An act that does nothing | **Done.** Refused in the code's name. Pending L20 | `Code.refuseEmpty`, `refuser` | §6 |
| 4. Stale is a rule of the part | **Done.** A refuser of rows in Allowed. The code's default is a field; a part's own rule replaces it. The three meanings of run 1 are values of the rule, and a fourth, "never", is what Live now asks. `:replaces` still names a row of its own cell (Live) and needs see (Backed) | `Stale.never`, `Rule.stale`, `staleUnder`, `Rule.objects`, `Rule.says`, `Rule.reads`, `rulesOf`, `viewOf`, `namesOk`, `Live`, `Table.staleInLive`, field `staleIsARule` | §5, §6, §7 |
| 5. A closed lane | **Done.** Close does not refuse a challenge (level 0 in the table), a voice for a removal by silence (level 0 by its shape), or the removal (level 0 when it rests on silence). Every other owner act is refused by close | `silentShape`, `contentLevel`, `restsOnSilence`, `levelAt`, `Table.v3`'s row for a challenge, field `closedTakesSilence` | §6 |
| 6. Making a lane | **Done, with two things differently and one not done.** A line with nothing on its fixed path is a lane not made yet. The making act starts its "open", one ownership and the first owner state; the base's policy judges it. **Differently:** the lane's id is the id of its making act, and no second id is carried. "The lane's settings" are the fields of its first owner state. **Not done:** a lend inside the making act (section 5, H) | `unmade`, `inBase`, `makes`, `Starter.making`, `mayMake`, `Open.unmade`, `openFor`, `Why.policy`, `Policy.lanesByRight`, `Policy.makers`, `Kind.lanesBy`, `Kind.maker`, field `lanesAreMade` | §5, §6, §11 |
| 7. The base's own kinds | **Done.** The policy and a person's record are two places of the base. A change to the policy takes T or a hand of that piece. A key is added by its person, the first by signing in and a further one signed; revoked by her or by T. "First" is first ever, as a field (P15) | `Place.policy`, `Place.person`, `Sits.policy`, `Sits.person`, `placed`, `Kind.hand`, `Body.piece`, `isPiece`, `Starter.winningOrHanded`, `Ender.handed`, `Starter.ownKey`, `State.base3`, `policyOf`, field `firstKeyEver` | §2, §5, §8, §11 |
| 8. The door | **Done.** §13 is law 58's four. No verdict reads them. `silenceTakesTheSetTime` has both distances; a new statement holds P16's trace | `Door`; in `Statements.lean`: `Timed.within`, `silenceTakesTheSetTime`, `aTimerAtTheSumRemovesAtOnce` | §9, §13 |
| 9. Lines of the third pass | See the next table | | |
| 10. The dual game | **Done.** No check reads it. Test pairs check the weighted form on three families | `Family.blockers`, `blockersT` | §2, §9, §18 |
| 11. The statements | **Done.** Section 3 | | |
| 12. "In symbols" | **Done.** §18. Each line names its definition; Backed is whole. Four things of the draft are left out, with the reason, because no definition mirrors them | | §18 |
| 13. The laws that step 0 failed | **Done.** Law 21: a field with both values (`anyFixedActAnswers`). Law 52: the list is a column of the table, and one field (`ownerGive`). Law 55: followed. Law 57: the place stays. Law 58: nothing is stated of "no gate can check them" | `Table.anyFixedActAnswers`, `Power`, `Table.ownerGive` | §8, §9, §12, §13 |

**Law 52's "number for each power", done differently.** The mend list asks
for a number in the table. The Lean holds two values, "one owner alone" and
"T": for each kind, the table's row says which one starts it and which one
ends it, and `ownerGive` holds the one power that is not the start or the end
of a kind. A threshold of another size is not built; section L leaves it open.

**Item 9, line by line**

| Law | Result |
|---|---|
| 53: one way for every T-act | Already: every T-act passes through `tBacked` |
| 53: a voice keeps its owner state, apart | **Done.** `Payload.names` holds what it agrees to (`Content`: place, starts, ends) and, apart, the state it is given under. The gate refuses a voice unless that state is the current one (`voiceKeepsState`) |
| 53: three defaults | **Done, two of them differently.** "Dead once that state is replaced" is the field `voiceDiesWithState`. "Its owner can take it back" and "it cannot be lent" are the voice's own row in the table: its `endedBy` holds its holder, and its `startedBy` is `herself`. A second value of the last is not built (section 5, G) |
| 21, 32: an "I am here", a voice and a challenge are signed | **Done.** `mustSign`: every act on the fixed path, where signatures are on (`signFixed`) |
| 21: an "I am here" exists with the timer off; only her "I am here" or her voice stops her clock | Already |
| 13: a rule reads through what the sender may see | **Done.** `Rule.objects`, with `Code.rulesBySee`. A third form of rule, `bigRowsAtMost`, reads its part only on some acts and shows the difference from call 4 |
| 18: counted by person | Already (`Code.perPerson`). Now a statement too |
| 7: the base at its own position; sign-in and keys at the judging point | Already |
| 26, 28: the id it was given from; who ends and sees it | Ending: already. Seeing: **done**, as a read (`Line.rightsSeenBy`) |
| 43, 50: per root person and part; the lower of limit and cap; a setting above the cap is kept | Already. A stored reaction's acts count to its root person; a pair shows it |
| 44: a chain of lends | **Done.** The number is in the policy (`SignIns.maxLends`, kind `lendMax`) under a ceiling in the code (`Table.maxChain`); `lendMax` takes the lower |
| 45: a release is lent, and ends with its see | **Done.** Kind `release`, lent as any right |
| 46, 47: the writer is the root person; bytes for a refused act start no hold | Already. `World.step` now also keeps no bytes for an act that is only answered |
| 19: erasing a vault entry and revoking a key only take away | **Done.** Level 0 in the table |
| 9: a global rule judges rows only and looks only at the act | **Done.** It is given no rows, and the base stores none that reads a part (`Code.globalByAct`) |
| 36: what judges a writer is hers to learn | **Done**, as a read: `Line.hersToLearn` gives the limit and the rules that look only at the act; her receipt carries the point (section 6) |

## 3. Every statement that changed

The old sentences are those of `statements.md` before this change.

**Retired (1)**

| Statement | Old sentence | Why |
|---|---|---|
| `aTakenActIsNotTakenAgain` | An act that was taken, and started or ended something, is refused if it is sent again | Law 54 says more: `anActIdIsUsedOnce`, `aRepeatIsAnsweredNotJudged`. As written it is false of a table that reads the record first (a test pair shows it) |

**Restated (13)**

| Statement | Old sentence | New sentence |
|---|---|---|
| `refusedChangesNothing` | A refused act changes nothing that a later verdict reads | An act that the line does not take leaves started, ended and every clock as they were. If it was judged and refused, the record gains that act with its refusal. If it was answered or got the word, nothing changes |
| `noStartExceedsItsSource` | Every permission that is given or lent comes from a live permission its sender holds, and is no wider | The same, with a release counted |
| `noGiveUnderALend` | Whatever is passed on from something borrowed is itself lent | The same, with a release counted |
| `nothingLentEndsItsSource` | Whoever ends a permission holds it, or holds the permission it came from, or is an owner | The same, with a release counted |
| `theCleanEnd` | Ending a permission and giving the same one again brings back the live permissions exactly when nothing had been lent from the old one. "This is the case where law 52's 'what another owner can undo' is true" | The same, with a release counted among the live permissions. The sentence about law 52 is dropped: the law dropped its reason |
| `mustTake` | An act that only takes away, or an "I am here", from a sender whose sign-in holds, with the standing for it, within the ceilings, is taken whatever rules, limits or close | The same, and it has to start or end something (L20). A challenge is of level 0 now. `Live` is asked without "stale" |
| `levelZeroNeedsOneLine` | Across two lines it fails: one base owner ends a sign-in way, and a removal that the lane had refused is taken | Across two lines it fails: in the base a person revokes her own key, and in a lane with signatures on her "I am here" is refused and a removal of her is taken |
| `aVoiceNeedsAKeyHeldAtTheJudgingPoint` | Where signatures are on, a voice signed with a key the base does not hold at the judging point is refused | The same. "Signatures are on" is false of a lane that is not made yet |
| `removalBelowTByARevokedSignInWay` | After one base owner ends a sign-in way, two owners who sign in through it cannot answer, and the third removes both | The same, after the base's owners end the way by T |
| `anIAmHereClosesTheKeyWindow` | Once an "I am here" stamped after the revocation is taken, no voice signed with the key is taken | The same, with "the line has taken" for "is taken" |
| `everyOwnerStateMeetsLaw18` | In every owner state that is reached the owners can reach T, and with two or more ownerships none reaches it alone | The same, and no person holds two ownerships in any owner state that is reached |
| `everyOwnerActHasItsOwnState` | Every owner act that is taken stands on the current owner state and names it; no two had the same one | The same, the making of a lane apart; and "that the line takes" for the second half |
| `silenceTakesTheSetTime` | If no stamp is ahead and none is more than d behind, an owner is removed without enough voices only after a challenge at least the set time less d before, with no "I am here" of hers in between | If every stamp is within law 58's two distances, only after a challenge older than the set time less their sum, with no answer of hers in between: no "I am here" and no voice |

**New (19).** Their sentences are in `statements.md`: `aTimerAtTheSumRemovesAtOnce`
(P16); `theRecordOnlyGrows`, `anActIdIsUsedOnce`, `aRepeatIsAnsweredNotJudged`,
`nobodyElseUsesHerIds` (law 54); `onlyAReactionCarriesACause`,
`aCauseFiresAReactionOnce`, `aChainOfCausesHasAMaximum`,
`aReactionWritesWhereItsCauseSat`, `aReleaseIsAPersonsToAReaction` (laws 42,
44, 45); `nobodyGivesToHerself` (law 24); `anActThatDoesNothingIsRefused`
(L20); `aClosedLaneKeepsItsOwnersButForSilence`, `aClosedLaneStillTakes`
(law 20); `aLaneIsBornWithOneOwner` (law 55); `onlyAPersonAddsHerKey`,
`noKeyAfterTheLastIsRevoked`, `aPolicyChangeTakesTOrAHand`,
`aKeyIsRevokedByItsPersonOrByT` (laws 22, 52, 56).

**Stand (43).** 32 have the Lean text they had. 11 changed only in the name of
the table, `Table.machine` to `Table.v3`: `soundIsKept`, `theLevelZeroLemma`,
the three `levelZeroNeeds…` that are not restated, `aRevokedKeyStillSigns`,
`captureByATimeStampAhead`, `theFixedPathIsNotTheSendersChoice`,
`anEndSitsWhereWhatItEndsSits`, `anActAddsOneItemToASlot`,
`tIsAtLeastOneInEveryOwnerState`. All of these have to be proved again for
`Table.v3`. Seven rows of words were corrected where the Lean said less; they
are marked in `statements.md`.

**Pending marks.** L20: `mustTake`, `anActThatDoesNothingIsRefused`. L23: the
two on a closed lane. L24 with step 0, law 52: `aPolicyChangeTakesTOrAHand`.
L25: `refusedChangesNothing`. L26: the four on the cause. P15:
`noKeyAfterTheLastIsRevoked`, `theLevelZeroLemma`. P16:
`silenceTakesTheSetTime` (also step 0, law 21), `aTimerAtTheSumRemovesAtOnce`.
Section L: `anEndSitsWhereWhatItEndsSits`, `removalBelowTByARevokedSignInWay`,
`aChainOfCausesHasAMaximum`. Step 0: `aLaneIsBornWithOneOwner` (law 55),
`aKeyIsRevokedByItsPersonOrByT` (law 52).

## 4. The proofs: what no longer builds, and why

`lake build Machine` stops at two files. The other ten cannot be reached until
`Basic.lean` builds, since each imports it. For those the table says what each
rests on that changed, read from the names it uses. This is the next session's
starting point.

| File | State | What changed under it |
|---|---|---|
| `Basic.lean` | **fails**, four errors | Line 38, `judge_taken_iff`: `judge` now asks `liveWith t.staleInLive` (was `t.stale`), `openFor t s` (was `openOf s`) and `levelAt t s now a` (was `a.level t s.started`). Lines 329 to 337: `Line.step` goes through `Line.answer` and is no longer `Machine.step` by `rfl` |
| `Found.lean` | **fails**, three errors | `Table.machine` is gone. `old` is now `beforeMend .v3`; `nowHere` and `closeWithB` carry keys |
| `Chains.lean` | not reached | Reads rows of `Table.machine`. `startBacked` (new lines for birth, law 52's number, the longest chain of lends), `payloadOk` (new kinds; the voice's case), `tBacked` (how a voice is tied to its state), `placed` (a person's record), and `Payload.names`, which now takes two things |
| `Shape.lean` | not reached | `refusedChangesNothing` is restated on the line. `aTakenActIsNotTakenAgain` is retired. The others are unchanged, but `run` now goes through `Line.answer`, and `World.step` changed |
| `Silence.lean` | not reached | Nothing: no definition it uses changed |
| `Grounding.lean` | not reached | `soundIsKept` for `Table.v3` (five new kinds). Three statements now say `Kind.isRight` |
| `CleanEnd.lean` | not reached | `liveRights` and `lentUnder` count a release; `Table.v3` |
| `Floor.lean` | not reached | `mustTake` restated. `theLevelZeroLemma` for `Table.v3`: `Backed` has three new lines (signature on the fixed path, the cause, no give to herself) and `refuser` two (an empty act, the policy on a making act). `levelZeroNeedsOneLine` has a new witness: `dropKey`, `lane2`, `hDrop`, `removeB` |
| `Findings.lean` | not reached | The eleven statements on `Table.page` have the text they had; `judge` and `Backed` unfold differently. `removalBelowTByARevokedSignInWay` has a new witness: `passBase endWay`, `hRevoked`, `removeBC [363] 10`. `aVoiceNeedsAKeyHeldAtTheJudgingPoint` has a new hypothesis |
| `Mend.lean` | not reached | Uses `Table.machine` 21 times. Three statements restated |
| `Timed.lean` | not reached | `Timed.near` is replaced by `Timed.within` with a `Door`. `answers` has one more case. `silenceTakesTheSetTime` restated |
| `Check.lean` | not reached | It asks for 57 proofs. There are 75 statements |

Fixtures of `Pairs.lean` that proofs name and that changed: `recA` and `recB`
are gone (use `rec0`, `rec1`, `recW`); `hRevoked` stamps base point 3;
`nowHere`, `closeWithB` and `signedVoice`'s companions carry keys; every act's
id is now an `ActId` (`own s n`); `voice` passes the owner state apart from
the content.

Witnesses for the new statements that say "there is": `aClosedLaneStillTakes`:
timer `some 10`, `hShut`, `hStill`. `aTimerAtTheSumRemovesAtOnce`: distances 5
and 5, `allAt 5 (timedRemoval 0 10)`. `levelZeroNeedsOneLine`: `dropKey`,
`lane2`, `hDrop`, `removeB [363] 10`. `removalBelowTByARevokedSignInWay`:
`passBase endWay`, then `hRevoked ++ [removeBC [363] 10]`.

## 5. What the machine could not follow, clashes, and questions

None of these is settled here. Each says what was found and what the Lean does
meanwhile.

**A. Laws 3 and 45: the release for a write to another lane.** Law 45 asks a
release "from a person who may see the source", lent, ending with that see. So
it sits in the source's lane. The act lands in another lane. That lane's gate
reads only its own past (law 3), and the source lane's gate never judges the
act. No gate can check that release.
*Meanwhile:* the gate of the lane the act lands in asks for a live release
that the reaction holds *in that lane*, from whatever part. It is a stand-in:
it is the one thing that gate can read. The other reading is that only the
core's runner checks it, in the source's lane, as L26 has the runner believed
for the stamp. That reading asks nothing of the gate. Inside one lane the Lean
asks for a release from the very part the cause sat in.

**B. Law 54: what the digest covers.** The law says "the digest of what was
sent". *Meanwhile:* what was sent is the act without the door's stamp and
without the sign-in outcome, so the same act through another door is the same
act.

**C. Laws 54 and 42: a caused act that is refused uses its id.** If the stamp
on a reaction's act is not true to the record, the act is refused and its id,
which comes from the cause, is used. The true act for that cause then gets the
word for a used id. Only the core's runner sends such acts.

**D. Law 42: one cause, one act.** The id's value is the cause, so one
reaction sends one act for one cause. A reaction that should send two needs an
index in the value.

**E. Law 53: how a voice keeps its owner state.** *Meanwhile:* the voice says
the state and the gate refuses it unless that state is the current one. The
other way is that the gate writes the state itself; then a voice written
before a change of owners would count under the new state. A refused voice
does not stop her clock.

**F. Law 53: whether a voice names the act's id.** "Which act, with what
content." *Meanwhile:* it names the content only. If it named the id, it would
fix who sends the act, which section L leaves open.

**G. Law 53: a lent voice.** The third default is the voice's row (the owner
herself starts it). No second value is built: no page says what right is lent,
nor whether a voice given by her agent answers a challenge for her.

**H. Laws 55 and 57: a lend inside the making act.** Law 55 lets the making
act lend to the agent that asked. A lend sits on a part and the making act on
the fixed path, and the lane has no ownership to lend from until the act is
taken. *Meanwhile:* the making act lends nothing; the owner lends in a second
act.

**I. Law 55: whose agent, and who gives the right.** The lane reads from the
base, at the judging point, the rights to make lanes and the person at the
root of each (`Policy.makers`). The base's line has an act by which one owner
gives a person the right. Law 55 does not say who gives it, and law 52 has no
line for it. It has no act by which a person lends that right to her agent:
where that lend sits is on no page. A pair runs an agent's making act on a
base record written by hand.

**J. Laws 32 and 55: is a making act signed?** *Meanwhile:* when the lane is
born with signatures on.

**K. Law 32 and "who may send an act that takes T" (section L).** Every act on
the fixed path is signed where signatures are on. So there the owner act and
the close need a key of whoever sends them: only a person with a key in the
base can send one.

**L. P15 and the level-0 lemma.** Section 1.

**M. Laws 39 and 13.** "Once taken it supersedes every earlier row" sits
inside law 39's default, but a stored rule can only refuse. *Meanwhile:* which
rows a replacing write supersedes is not the part's rule; only the refusal is.

**N. Law 21 (step 0): "any taken act of hers on the fixed path".** An owner
act or a close that she sends leaves no item of hers in the three components.
*Meanwhile:* the wider value of the field counts her own challenge and no
more.

**O. Law 19 and the level of a voice.** A voice takes the level of the act it
names. A voice for an act of level 2 or 3 is then reached by limits, though it
sits on the fixed path. Under `Table.v3` no act that takes T is above level 1;
where giving from an ownership takes T, a voice for a give is at level 2.

**P. Laws 24 and 26: a copy through another person.** A give stands on its
own. A holder with the right to give can give to a second person, who gives
the same right back; that copy is one her own giver cannot end. The machine
refuses only the give to herself (section 6).

**Q. Law 22 (L24): passing a hand on.** Not built. A hand is ended by its
holder or by any one owner of the base.

**R. The vault entry.** It stands for "she has signed in" and sits in her
record. Erasing it does not undo that she has signed in.

**S. Law 9's list.** It says the policy holds sign-in ways, caps and global
rules. Laws 44 and 55 add the longest chain of lends and who may make a lane.
The Lean's policy holds all five.

**T. Law 45: "out to the network", and where a release leads.** The network is
not in the model. A release says where it is from and not where it leads.

**U. Law 44's two numbers.** `Table.v3` has 8 for the code's ceiling on a
chain of lends and 8 for the longest chain of causes. Both are this session's.
No law gives either, nothing is claimed for them, and the statement about a
chain of causes holds for every number.

**V. L22: where the base's own kinds sit.** Two places of the base, the policy
and a person's record. An act that adds a first key is not on the fixed path
and is not signed. Revoking a key is not signed either, which is P15's first
trace.

## 6. Points raised by other sessions during the mend

The main session passed these on. Each was checked against the core.

| Point | What the core did | Now |
|---|---|---|
| Law 45: a cause in another lane was believed with no release | True | **Mended.** The act has to stand on a live release that it holds in the lane it lands in. Pairs show both sides. It is a stand-in (section 5, A). A cause in another place of the same lane already needed a release from that place: `caused`, `released` |
| Law 44: "no maximum" or 8 for a chain of causes | 8, marked as a session's | Kept. The comment on `Code.maxCauses`, the note on `Table.v3`, §12 and section 5, U say that the number is a session's and nothing is claimed for it |
| Law 24: lending to any agent without the right to give | True. The machine keeps no record of whose an agent is | **Not mended; said.** A comment in `startBacked`, the row of `noStartExceedsItsSource`, §5 and a pair say that "one's own agent or run" is not checked and that law 24's sentence is not claimed |
| Law 45: a release from an agent, or to an agent | True | **Mended.** A release is sent by a person and goes to a stored reaction. New statement `aReleaseIsAPersonsToAReaction`, with pairs |
| Law 24: a person gives herself a give | True | **Mended.** It never widens her rights: the copy is no wider than what it is made from. It widens its lifetime: a give stands on its own, so the copy outlives the permission it was made from, and the person who gave her that one can no longer end it. A pair shows it on `Table.page`. On `Table.v3` nobody gives to herself (`noSelfGive`, statement `nobodyGivesToHerself`). That this is what "nobody raises her own standing" asks is this session's reading. Lending to herself is left: a lend falls with its source |
| Law 40: the receipt goes to the root person, not the sender | True. It is the first session's choice | **Not mended; said.** The comment on `Seen`, the rows of item 5, §10 and a pair say that the receipt goes to the root person the act is counted to, which is wider than law 40's word. Law 43 has her answer for what her agents do, and the statements of item 5 take a person's view with it |
| Law 36: the count is not on its list | True. `View` is what the refusers are given, and it was described as what she may learn | **Mended in words, and a read added.** The comment on `View` and §5 say that the view is the judge's input and that the count is not law 36's. `Line.hersToLearn` gives exactly law 36's first two things; her receipt carries the third |

## 7. How it was checked

- **The build.** `lake build Machine.Core Machine.Statements Machine.Pairs`
  is green; 459 `#guard` checks pass. The five forbidden words were searched
  for in the three files: none.
- **`Table.page`.** Its definition is the same text. Of the 35 checks of the
  first run that used it, 31 are in the new file word for word; the other
  four used a name that is gone, or ran the old machine beside a page base,
  and each has its replacement. And the core as it stood before this change
  was run beside the new one, in a scratch copy outside the repository, on
  `Table.page` and the three variants of it that statements use: 400,000
  histories, 2.1 million acts, 966,583 of them taken, over seven first states
  and eight base records. Verdicts, the three components and the base's
  record were the same every time. A planted difference was found at once.
- **The pairs bite.** 81 mutants of `Core.lean` were built in a scratch copy,
  each with one check of this change weakened. Three survived the first run:
  a second making act that keeps the lane's owner; a row that names a row of
  another cell; and, after a later change, a person's act with a cause. A pair
  was added for each. All 81 now fail the pairs.
- **A search for a broken statement.** The new statements about `Table.v3`,
  `mustTake` and the level-0 lemma were written as checks and run at every
  step of 100,000 histories (637,000 acts, 214,000 taken) cut from the pairs'
  histories. None broke. With P15's other reading switched on, the search
  found the break at once. This is a search, not a proof.
- **Not checked.** No statement is proved. The statements were read against
  the definitions by one session. `lake build Machine` is red (section 4), as
  the brief expects.

## 8. Files

Changed: `proofs/Machine/Core.lean`, `proofs/Machine/Statements.lean`,
`proofs/Machine/Pairs.lean`, `proofs/MACHINE.md`,
`src/proposal/waist1-machine-2026-12-15/statements.md`. Written: this report.
Nothing was staged or committed. `proofs/LAWS.md`, `proofs/PASS-3.md`,
`proofs/Machine/Proofs/` and `proofs/Machine.lean` were not touched. The
scratch copies are outside the repository and are not needed again.

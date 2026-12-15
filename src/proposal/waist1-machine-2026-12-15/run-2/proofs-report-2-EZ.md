# The proof loop, run 2: sections E to the end of `Laws.lean` — report

Written 15 December 2026 by the session that proved the second half of
`proofs/Machine/Laws.lean`, from [proofs.md](proofs.md) and the main
session's split (sections E, F, G, H, I, J, "The dual game and silence",
"Non-escalation", "Non-interference"). Every line is a session's. A theorem
here is about the model of `Core.lean`; it says nothing of whether the store
does what the model does.

## 1. Result

51 statements in this half. **48 proved, 0 stuck, 3 false.**

- Proved: every one by a theorem `Machine.Proofs.Laws.<name>` of exactly the
  statement's type (checked with `example : Machine.Laws.x :=
  Machine.Proofs.Laws.x` for all 48).
- False: `oneCountAppliesToEveryParty` (known from gate 1),
  `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` and `nonInterference`
  (both new). Each has a checked theorem `Machine.Proofs.Laws.<name>_false :
  ¬ Machine.Laws.<name>` that runs the history by the kernel.
- `#print axioms`, run on all 48 proofs, the 3 refutations and the two extra
  theorems below: nothing beyond `propext`, `Classical.choice`, `Quot.sound`
  (32 use all three, 7 `propext` and `Quot.sound`, 9 `propext` alone). No
  `sorry`, `axiom`, `admit` or `native_decide` in any `EZ` file.
- Every file builds alone with `lake build Machine.Proofs.Laws.<File>` from
  `proofs/`. I did not write `LawsCheck.lean`, did not touch
  `proofs/Machine.lean`, and ran no whole build and no fresh copy.
- `Laws.lean`, `LawsDefs.lean`, `LawsPairs.lean`, `Core.lean` and
  `Statements.lean` did not change while I worked (same md5 at the start and
  the end).

**One dependency on the other half.** `nonEscalation` is proved in
`EZNonEscalation.lean` as `nonEscalation_of_wellMade aWellMadeStateStaysWellMade`:
my proof of it (`EZEscalation.lean`) takes section D's
`Laws.aWellMadeStateStaysWellMade` as a hypothesis, and the other half's
`ADWellMade.lean` proves that. `EZNonEscalation.lean` is the only `EZ` file
that imports an `AD` file; it built green against `ADWellMade.lean` as it stood
when I finished, and its `#print axioms` is clean. If the check should not
mix the halves, drop that file and glue the two in `LawsCheck.lean`.

## 2. Files

All under `proofs/Machine/Proofs/Laws/`:

| File | Holds |
|---|---|
| `EZBasic.lean` | lemmas: what a give, a lend, a write, a one-owner start, an owner-act start ask; parts of a well-made state |
| `EZPermissions.lean` | section E |
| `EZIdentity.lean` | section F, but the two about keys |
| `EZKeys.lean` | `anActOnAPartOrThePolicyIsUnsigned`, `severalKeysAreOneVoice` |
| `EZReading.lean` | section G, but the two below |
| `EZWrite.lean` | `aWriteThatNamesNoRowIsTaken` |
| `EZBasedOn.lean` | `theCodeDoesNotCheckBasedOn` |
| `EZCongruence.lean` | `aSettingAboveTheCapIsKept`, `aPersonIsNeverHeldBack`, `judge_eq` |
| `EZLimits.lean` | `aChainOfLendsHasAMaximum`, section I but one, `anActOverTheCeilingIsRefused`, `theCodeHoldsNoLifetimeTotal`, `oneCountAppliesToEveryParty_false` |
| `EZSilence.lean` | the dual game and silence |
| `EZEscalation.lean` | `nonEscalation`'s three parts; `nonEscalation_of_wellMade` |
| `EZNonEscalation.lean` | `nonEscalation` (imports `ADWellMade`) |
| `EZFalse.lean` | `bytesAndAVaultEntryAreErasedByTheirPersonOrByT_false`, `nonInterference_false`, and `bytesAndAVaultEntryAreErasedOffTheFixedPath` |

## 3. Every statement

| Section | Statement | State | Why it holds, or the history against it |
|---|---|---|---|
| E | `passingARightToAPersonNeedsTheRightToGive` | proved | `.give` asks a source with `give`; `.lend` to a person asks it too |
| E | `agentsRunsAndReactionsOnlyBorrow` | proved | `.give` asks a person holder, `.ownerAct` a seat's person; a lent right and a release last `whileSource`, so they hang on a source |
| E | `anOwnerHoldsEveryPartOfHerLane` | proved | `rightOn` of an ownership; in a well-made state an ownership is in no slot, so it stands only unended, which makes her `owner` in `rightsSeenBy` |
| E | `aPermissionIsEndedByOneOfFour` | proved | the `endedBy` lists of `given` (holder, giverById, oneOwner) and `lent`/`release` (holder, lenderAbove, oneOwner) are the four, said out |
| E | `whoMayEndAPermissionMaySeeIt` | proved | from the one above: each of the four passes a clause of `rightsSeenBy`; a give does not hang in a well-made state |
| E | `aPermissionIsSeenByTheSameFour` | proved | `rightsSeenBy`'s filter, said out |
| E | `anOwnershipIsEndedOnlyByAnOwnerAct` | proved | an ownership's only ender is `.ownerAct` |
| E | `aPermissionIsOnOnePartAndGivesWhatItSays` | proved | `rightOn` by cases |
| E | `whoMaySee` | proved | `maySee` said out |
| E | `aWriteNeedsTheRightToWrite` | proved | a row is `.write`: its source is stood on, held by the sender, writes on the place; `Live` makes it stand |
| E | `onlyAnOwnerSetsARuleALimitOrASetting` | proved | the three are `.oneOwner`: `ownsNow`, with `Live` for "stands" |
| F | `everyActOnTheFixedPathIsSigned` | proved | `signaturesOn` with a made line is `mustSign`'s condition, and a line that is not made has no owner state; `Backed` then asks `signed` |
| F | `anActOnAPartOrThePolicyIsUnsigned` | proved | the key is read only through `signed`; on a part or in the policy `mustSign` is off, and an act that `placed` passes starts no voice and no key there |
| F | `severalKeysAreOneVoice` | proved | both keys sign, so `signed` is `true` for both, and the judge reads the key through nothing else |
| F | `anOwnerCountsOnce` | proved | `weightOf` reads membership only |
| F | `aRevokedKeyStopsWorkingWithinTheDoorsLag` | proved | the judging point's base is at least the stamp's, hence past `n`; `mustSign` holds, and the base holds the key no more there |
| F | `theBasesRecordIsItsLinesPolicy` | proved | `baseStep` appends the policy of its new state; `policyOf`'s keys and ways said out |
| F | `everyKindSitsWhereTheTableSays` | proved | `placed` with each kind's `sits`; a row lasts `untilReplaced`, so it has a slot |
| F | `noRightReachesThePolicyOrAPersonsRecord` | proved | `rightOn` is `none` off a part |
| G | `aPartIsServedWholeToThoseWhoMaySeeIt` | proved | `seenBy`'s filter |
| G | `readersWithTheSameClearanceSeeTheSame` | proved | the same filter |
| G | `aReadOfAPastPointNeedsSeeNow` | proved | a step only appends, so the first `length` items are the old line |
| G | `aReadThroughLayersServesOnlyWhatSheMaySee` | proved | induction over the two stacks |
| G | `theLayersOfARead` | proved | `over` by cases; induction for the stack and for `find?` |
| G | `aRowHasThreeStates` | proved | by cases |
| G | `replacesNamesARowOfItsCellAndNeedsSee` | proved | `namesOk` with `never`; a row's naming is `.may`, which asks see among what she stands on |
| G | `aStaleWriteIsRefusedByDefault` | proved | the part's rules then hold `stale latest` (its own or the default); a row puts the act at level 3, no removal by silence starting a row; that rule does not object only to the latest of the cell |
| G | `aWriteThatNamesNoRowIsTaken` | proved | built through `Live`, `Backed` and the nine refusers, one by one |
| G | `withoutReplacesBothWritesAreKept` | proved | `staleUnder`/`reads` with no `replaces`; `liveRows` over a reversed list |
| G | `theCodeDoesNotCheckBasedOn` | proved | every function the judge runs on a start reads its `:based-on` nowhere, and with no voice cited `tBacked` reads no content |
| G | `aReceiptIsReadByItsSenderAndTheOwners` | proved | `seenBy`'s receipt filter |
| G | `herReceiptCarriesThePointSheWasJudgedAt` | proved | `Line.step` appends her entry; a person's root is herself |
| G | `whatJudgesAWriterIsHersToLearn` | proved | `rfl` |
| H | `aPersonIsNeverHeldBack` | proved | with no cause, `causeOk` and `caused` are true and the sender clause does not read `causes`; the functions that walk a list are shown alike across the two tables by their own inductions |
| H | `oneCountAppliesToEveryParty` | **false** | see 4.1 |
| H | `aChainOfLendsHasAMaximum` | proved | `.lend` asks `chainLength + 1 ≤ lendMax`, the lower of the two numbers |
| I | `readingBytesNeedsSee` | proved | `World.read` said out |
| I | `aHoldIsMadeOnlyByUploading` | proved | `.upload`, with `holdOfRoot` on |
| I | `bytesAreKeptOnlyForATakenUpload` | proved | `World.step` adds bytes only on `judged taken` |
| I | `erasingOneHoldRemovesNoOther` | proved | `World.step` drops only ended ids, and a step ends only what it names |
| I | `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` | **false** | see 4.2 |
| J | `anActOverTheCeilingIsRefused` | proved | the first refuser |
| J | `aSettingAboveTheCapIsKept` | proved | an act that only sets limits is at level 1 at most; below level 2 no refuser reads the cap, and `Backed` reads the policy's sign-in part only |
| J | `theCodeHoldsNoLifetimeTotal` | proved | a refusal in a limit's name comes from the limit refuser, whose number is one of its two |
| Dual | `whoCanBlock` | proved | monotone: the owners outside `B` win exactly when some winning set misses `B` |
| Dual | `theBlockersOfWeightsAreANumber` | proved | the weight outside `B` and the weight of `B` make the whole |
| Dual | `theBlockersOfTheBlockersAreTheWinners` | proved | the owners outside "the owners outside `S`" are `S`'s owners, and the weight reads membership |
| Dual | `vetoesAreKeptByARemoval` | proved | those who remain outside `B` are fewer, and the owner of `B` who remains keeps `R` from winning by its whole |
| Dual | `removingTwoSetsIsRemovingTheirUnion` | proved | filters compose; the middle case of the silence's wins implies the last |
| — | `nonEscalation` | proved, with section D | see 5 |
| — | `nonInterference` | **false** | see 4.3 |

## 4. The three that are false

### 4.1 `oneCountAppliesToEveryParty` (laws 43, 44)

`oneCountAppliesToEveryParty_false`. Gate 1's "break": in `lane3` with
`b0`, A sets a limit of 2 on part 5 and lends D write there (`limit2`,
`lendW`); D writes rows into cells 1 and 2; her row into cell 3 is taken,
though the record counts two to her and it starts a third. The judge counts
D's rows to A (the root of the right they were written under) and holds D
against her own count, which stays 0. Fault, as gate 1 says: the core.

### 4.2 `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` (laws 47, 48, 52)

`bytesAndAVaultEntryAreErasedByTheirPersonOrByT_false` (`EZFalse.lean`,
namespace `HoldOnTheFixedPath`). The statement is claimed for every state.
The state: an owner state of seats 201 (person 1) and 202 (person 2), T 2,
timer 0; an ownership 202 of person 2; an open challenge against person 1; a
voice of person 2 for the act; and **a hold of person 3's bytes on the fixed
path under the id 201**. Person 2's removal by silence of seat 201 ends id
201, and `find` gives the hold: the act is taken (`Table.v3`, `b0`), its
sender is not the hold's holder, and the voices behind it (202 alone) do not
win in the full family.

The state is not well made (seat 201 has no ownership item) and no run from a
well-made state puts a hold on the fixed path: a hold sits on a part. As far
as I can tell **the statement is at fault**, not the law or the core: it
lacks what `aKeyIsRevokedByItsPersonOrByT` has, where the thing sits. With
"it does not sit on the fixed path" added, it is proved
(`bytesAndAVaultEntryAreErasedOffTheFixedPath`, not a statement of
`Laws.lean`): a removal starts an owner state, so it sits on the fixed path,
and an end sits where what it ends sits.

### 4.3 `nonInterference` (laws 7, 13, 35, 36, 39, 40, 43, 45, 46)

`nonInterference_false` (`EZFalse.lean`, namespace
`HerRowInAPartSheCannotSee`). In `lane3` with `b0`:

- `h₂`: A gives D write on part 5 without see (`giveW`); D writes row 501
  into cell (1, 1).
- `h₁`: the same, then A writes row 502 into the same cell. Row 502 is
  hidden from D (not counted to her, in a part she may not see).
- D's act: row 503 into cell (1, 2), standing on her right 320 **and on her
  own row 501**.

The two lines are alike for D (`Line.alikeFor`), the state is well made, her
act carries no cause, names nothing hidden in either line, and is judged at
the same point (every clock is at zero). After `h₂` it is taken; after `h₁`
it is refused in `Live`: row 501 sits in a slot, a slot item "stands" while
it is the latest of its cell, and A's hidden row ended that. So D learns from
her verdict that someone wrote into a cell of a part she may not see.

Fault, as far as I can tell: **the core, or the statement, not the law.**
`Backed` lets an act stand on any item (it checks the holder only of an
ownership or a permission), and `stands` reads a slot item's cell whole, the
rows she may not see among them. A core that refused to stand on a row, or
that judged "stands" through what she may see, would not break; a statement
whose `namesNothingHidden` also kept out ids whose standing hidden items
change would not claim it. Gate 1's search (7.6 million acts) did not stand
on a row. Which way to go is not mine to decide.

## 5. `nonEscalation`

Proved in three parts (`EZEscalation.lean`):

1. **An act that takes T passes on its owners' own voices**
   (`backed_of_kept`). Every case of `takesT` needs `tBacked`
   (`takesT_tBacked`: a hand and a non-making owner state are `.winning`; a
   piece without a hand stood on is `.winningOrHanded`; the end of a lane, of
   another's hold, vault entry or key, or of a piece without a hand, has only
   `winning` left). `tBacked` gives the current owner state, each cited voice
   naming this act's content under it, its source a seat, and wins or
   `bySilence`, which is `removesBySilence` (`removes_of_bySilence`). Two
   invariants of every line from a well-begun state supply the rest:
   `VoicesKept` (every voice was started by a taken act of its holder in the
   record, from an ownership of hers; proved here over `Line.step`, for
   lanes and for the base's line) and **well-made** (the owner state says who
   owns, so the seat of the voice's ownership is its holder's). The second is
   `Laws.aWellMadeStateStaysWellMade` of section D.
2. **Nobody adds a key for another** (`nonEscalation_keys`): `.ownKey`.
3. **Nobody puts off another's removal by silence**
   (`nonEscalation_silence`): an "I am here" and a voice are held by their
   act's sender, so an act of hers alone can answer a challenge against her;
   other items only append, and an open challenge stays open.

### 4.4 Against `check-neon.md`

`check-neon.md` (section 5.1) reports the same two as false, with the same
shape of history: a hold on the fixed path under a timed-out seat's id, and a
writer who cannot see standing on her own row. My two histories were found
and checked here on their own, before its message reached me. Neither
statement is proved in this half, so the two checks do not contradict each
other.

## 6. Notes for the main session

- `theCodeDoesNotCheckBasedOn`, `aPersonIsNeverHeldBack` and
  `anActOnAPartOrThePolicyIsUnsigned` needed the judge compared on two inputs.
  `rfl` does not cross a recursive function of the table or the act
  (`openChallenges`, and through it `timedOut`, `bySilence`, `tBacked`), so
  those are shown alike by their own inductions first (`EZCongruence.lean`).
- The proofs of `whoMayEndAPermissionMaySeeIt` and
  `anOwnerHoldsEveryPartOfHerLane` use the statements' `wellMade` hypothesis
  only for "an ownership and a give sit in no slot and a give does not hang".
- Before the message that nothing is to be written outside the repository, I
  wrote one file of md5 sums into this session's scratch folder under
  `/tmp/claude-1000/`; nothing else outside `/mnt/data/projects/Softland`.
  Two scratch `.lean` files I made under `proofs/Machine/Proofs/Laws/` while
  working are deleted.
- No command blocked.

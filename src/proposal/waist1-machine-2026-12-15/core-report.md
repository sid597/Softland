# The Lean core of the machine — report

Written 15 December 2026 by the session that built it, from a brief that Sid
pasted. Every line is a session's. The base was
[MACHINE.md](../../../proofs/MACHINE.md) at commit `6c953f86`, with
[LAWS.md](../../../proofs/LAWS.md) as the authority and
[PASS-3.md](../../../proofs/PASS-3.md) left unsettled.

## 1. What was built

| File | Lines | What it holds |
|---|---:|---|
| `proofs/Machine/Core.lean` | 1,195 | The machine of `MACHINE.md` §3 to §9. Definitions only. |
| `proofs/Machine/Statements.lean` | 517 | 46 statements for §16 items 1 to 8, each a named `Prop`. No proofs. |
| `proofs/Machine/Pairs.lean` | 630 | A test pair for each statement: 138 checks by evaluation. |
| `proofs/Machine.lean` | 3 | The library's root. |
| `proofs/lakefile.toml` | +3 | One library, `Machine`. Nothing else changed. |
| [statements.md](statements.md) | | The table for Sid. |

`MACHINE.md` estimated the core at about 330 lines. It is 1,195. The weight is
in Backed: who backs each kind of start and end, voices and their content, and
removal by silence.

**Defined in `Core.lean`:** stamps and "later of"; winning families, the
weighted instance, the silence operation and law 21's own rule beside it;
parties, places, rights; kinds, payloads, items; the three components; an act;
the table as plain data with `Table.machine` (§11) and `Table.page` (the page
as written); the folds (latest of a slot, live rows of a cell, the owner
state, whether a chain is live, what hangs under an id, the root holder); Live,
Backed, Allowed; levels; the judging point; step and run; the base as a line
that reads its own record; what a person may see; a world with bytes and an
index of any type beside the line; several lanes; first states for a lane and
for the base.

## 2. What was checked, and what was not

- `lake build Machine` is green. `lake build Softland m0 m1` is green (90
  jobs), so the old targets still build.
- No `sorry`, no `axiom`, no `partial`, no `opaque`, no `native_decide` in the
  four files (searched). `#print axioms` on `judge`, `run`, `runBase` and the
  statements shows `propext` only, which is Lean's own and comes with derived
  equality.
- The machine runs histories: all 138 `#guard` lines of `Pairs.lean` evaluate
  to true during the build.
- **The pairs bite.** Twelve mutants of `Core.lean` were built in a scratch
  copy, each with one check weakened (a voice at level 1, a give from a lend,
  a start wider than its source, the latest-of-slot check, limits, silence
  without "R itself", the chain walk, close reaching level 0, the set time, the
  owner state not named, the sign-in check, counting per person). Eleven failed
  the pairs at once. The twelfth passed, a guard was added for it, and it then
  failed. The mutants are not in the repo.
- **Not checked:** no statement is proved. Each was read against the
  definitions by hand, and that reading found two that were false as first
  written (the level-0 lemma without a well-formed state; "the state only
  grows" under one variant table) and both were mended. Others may still be
  false. The second session finds that out.

## 3. Where a definition differs from `MACHINE.md`

`MACHINE.md` is changed in the same commit at each of these places.

| § | The page said | The core does | Why |
|---|---|---|---|
| 5 Live | "The chain has a maximum length (L6)" | The maximum is a field of the table, checked in Backed when a lend is started | Live's inputs are the act, started and ended. A maximum is neither. The walk itself needs none: a chain is never longer than the list of items. |
| 5 Live | — | A slot item an act stands on (the owner state) is live while it is the latest of its slot | Slot items never enter `ended` (§7), so "started and not ended" says nothing of them. §8 already meant this. |
| 5 Backed | Inputs: the act; started; ended; the base's sign-in ways and keys at the judging point; the table | Adds the judging point itself | Silence asks whether a set time has run out "now". The list held only the base's record at that point. |
| 5 Backed, 6 | Law 21's "changes nothing else" is a check of the code, in Allowed | It is in Backed | Only Backed knows that an owner act rests on silence and not on voices that reach T. An owner act with enough voices may change anything. |
| 5 Backed | "The sender is who the act says" | The door's own acts, sent as `:system`, carry no sign-in | The door starts the vault entry (§11) and has no sign-in way. |
| 5 Allowed | Inputs: the act; her view; "open"; the policy; the persons; the constants | Adds the act's level | The level of an end is the level of the kind of the item it ends: a fold of started and the table, and neither was in the list. |
| 3 | Item fields end with "its stamp" | Adds the item of its slot that it named as the latest; the stamp is the judging point | §7 and §9 need both. |
| 4 | The act's fields | Adds the key she signs with | §5 asks for it. |
| 4 | Sender carries the sign-in outcome's base point | Carried, read by no check | §5 reads the base at the judging point. |
| 8 | A voice names "kind, payload, the owner state it stands on" | It names the act's place, what it starts and ends, and the owner state | An owner act starts several items and ends several ids. |
| 9 | — | An answer counts once taken; ending the voice later does not open the challenge again | Otherwise ending a voice, a level-0 act, could make a refused removal taken, against the level-0 lemma. |
| 16 | Core about 330 lines | 1,195 | As above. |

One more parameter is not a change to the page. `Live` is exactly §5's. The
core's `liveWith` takes the meaning of "stale" (P5) so that item 8 can run the
other two meanings; `Live` is `liveWith` at §7's meaning, and the step reads
the meaning from the table.

## 4. The test of `MACHINE.md` §14

"The machine falls if a law's check needs a fourth function, an input outside
the lists of §5, or a fourth component in §3."

- **A fourth function:** none was needed.
- **An input outside the lists of §5:** two, both in the table above: the
  judging point for Backed, the act's level for Allowed. Both are folds of
  what the machine already holds, so nothing new is read from outside. By the
  letter of §14 the lists were wrong as written; the page now has the wider
  lists. Whether that counts as the machine standing is not this session's to
  say.
- **A fourth component:** one check needs it, and it is not in the machine.
  "An act id is used once" (L18): a refused act leaves no mark in started,
  ended or reached, and an act that only ends ids leaves none of its own id.
  The core states what the three components can hold (`anIdStartsOnce`,
  `aTakenActIsNotTakenAgain`), and `Pairs.lean` shows two taken acts that carry
  one act id. Holding L18 needs the judge to read the record of act ids, or an
  act id that is tied to the ids it starts with every act starting one.

## 5. Laws that could not be stated on the machine

- **Law 45**, "stored code run by the core writes only into the part it read".
  The act of §4 does not carry the part its cause read, so the check has
  nothing to read. A release is in the core only as a lent right.
- **Law 44**, a maximum length for a chain of causes, and the cause half of
  **law 42**. The act carries no cause. (L6's chain of lends is in the core.)
- **L18**, as in section 4.

Laws about the door, the interpreter and folds (5, 11, 12, 14, 15, 49's flood
control) are outside a judge by their nature and were not attempted.

## 6. Found by running it

- **An act that starts nothing and ends nothing is taken**, from anyone who
  has signed in, and moves the clock of its place. Nothing in §5 refuses it.
  With P1 in mind: a stranger can move a part's clock past a base change.
- **The capture of P14 can ride on an act that only takes away.** An owner
  ends an old voice of her own with a time stamp ahead. That is a level-0 act,
  which nothing may refuse and which P14 says flood control must never drop.
  It moves the fixed path's clock, and her removal of the others, stamped
  honestly, is then taken (`levelZeroNeedsAFixedJudgingPoint`). A bound on the
  door's time has to cover level-0 acts too.
- **§11's "whoever W handed the part to" has no row that hands.** The core
  recognises a hand as a right that comes from an owner state, and no entry
  starts one. On `Table.machine` only W changes a global rule until P7 is
  answered.
- **Anyone may send a T-act.** §5 asks only that its voices win. The core
  follows the page.

## 7. A session's choices where the pages are silent

None of these is a choice for someone who uses Softland: all of it is a model.
Each is the smallest reading that let the traces run, and each is this
session's.

- The owner state stores weights and T, as law 17 says. The winning family is
  derived from it, over ownership ids. A family in general is a function, used
  by the statements of item 2. Storing winning sets (a seed of §17) would be a
  further table value; it is not built.
- A limit refuses when the count of the root person in the part, plus the
  items the act starts, exceeds the lower of the lane's limit and the base's
  cap.
- Two forms of stored rule: one that looks only at the act, one that reads the
  part. P10's two options agree on both, so there is no switch for P10.
- "One's own agent" (law 24) is not checked: no page records whose an agent is.
- `Table.page`, where `LAWS.md` is silent: a give is ended by its giver while
  she holds a live right that covers it (law 28 "while her own still stands",
  by name); keys, sign-in ways and caps are written like any row of a part of
  the base, and one owner may end a key or a sign-in way (P7's "if keys sit in
  an ordinary part").
- `Table.page` is the page as written only for L1, L2, L3, L4, L6, L17, P2,
  P4, P6 and P7. For L5, L7, L13, P10, P11 and P13 it behaves as the machine
  does: the page gives no second reading that could be run.
- "I am here" is unsigned on both tables and exists with the timer off (P3
  open).
- Two fields of the table are on no page: limits that count what is held, and
  a blind writer judged at her own stamp. They exist only so that the
  counterexamples for the dropped hypotheses of the level-0 lemma run.

## 8. For the session that proves

- A statement that begins `∀ t ∈ [Table.machine, Table.page]` reads table
  entries and is claimed for those two values only. `∀ t` is claimed for every
  table.
- `State.sound` is the decidable well-formedness that several statements
  assume. It mentions no judge.
- The most intricate are `theCleanEnd` and `theLevelZeroLemma`. Expect a
  missing hypothesis there before anywhere else.
- Each existence statement has its witness in `Pairs.lean`:

| Statement | Witness in `Machine.Pairs` |
|---|---|
| `levelZeroNeedsOneLine`, `removalBelowTByARevokedSignInWay` | `revoke`, `lane3t`, `hRevoked`, `removeBC [363] 10` |
| `levelZeroNeedsAFixedJudgingPoint` | `hClock`, `eClock`, `removeBC [363] 5` |
| `levelZeroNeedsLimitsThatCountActs` | `hHeld`, `eHeld`, `g4` |
| `levelZeroNeedsAJudgingPointApartFromSee` | `b2`, `hBlind`, `eBlind`, `blindRow` |
| `theWriterWhoCannotSee`, `herReceiptTellsThePartsClock` | `b5`, `hSeen₁`, `hSeen₂`, `blindRow` |
| `globalRulesChangeBelowT` | `hand`, `newRule` |
| `anothersKeyIsWritten` | `writeKey` |
| `aVoiceSurvivesAChangeOfOwners` | `hSurvives false` |
| `onePersonReachesTAlone` | `hTwice.take 3` |
| `theBaseReadsItsOwnPast` | `revoke`, `late` |
| `aRevokedKeyStillSigns` | `bKey`, `signedVoice` |
| `captureByATimeStampAhead` | `hCapture 10` |
| `staleLatestOrNotReplaced`, `staleLatestOrAllLive` | `[r1, r2, r3 501]`, `[r1, r2, r3 502]` |

## 9. Beyond the brief

- `proofs/Machine.lean`, the root file that Lake needs for the library.
- `State.sound`, and the statement `soundIsKept`, which §16 does not list.
- Statements beside §16's list where a finding needed its closing half:
  `theGateEndsOnlyWhatIsNamed`, `onlyWhatHangsFalls`,
  `theBaseAtItsOwnPositionDoesNot`, `aVoiceNeedsAKeyHeldAtTheJudgingPoint`,
  `herReceiptTellsThePartsClock`.
- The two variant fields of the table (section 7).
- One paragraph in `NOW.md` under "Machine under the laws".

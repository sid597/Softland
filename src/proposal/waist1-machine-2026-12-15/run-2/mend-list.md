# Run 2, step 1: what the machine page and the Lean must change

Written 15 December 2026 by the main session of run 2, from
[sort.md](sort.md). Every line is a session's. "v3" is `proofs/LAWS.md` as
committed in `a1bb6a51`; it is the authority, and where this list and that
page differ the page stands and the difference is reported.

Each item says what has to become true and which law forces it. How it is
written in Lean is the mending session's to choose. `MACHINE.md` follows the
Lean in the same change, section by section.

## 0. The table value for v3

- `Table.page` stays exactly as it is. It is the record of the laws of
  `4f2c7972` and of their checked clashes, and the statements of items 5 to 8
  stay stated against it.
- A value for v3 is added, `Table.v3`. Statements about "the machine" are
  claimed for it. `Table.machine`, the proposal that was written before the
  third pass, either becomes that value or is kept beside it only if a
  statement still needs it; the report says which and why.
- Every reading that v3 leaves to data is a field of the table or of the
  policy, with v3's default as its value, never a branch in a function. A
  default that v3 says "may become a setting" (law 53's three) is a field
  too.

## 1. The line keeps its act ids (law 54, answer 8; finding a)

- An act's id is made of two halves: its sender, and a value she picks. The
  gate refuses an act whose id does not carry its own sender. For a stored
  reaction the value comes from its cause (item 2). A lane's id is made the
  same way from its maker (item 6).
- The line keeps, for every act it has judged, taken or refused: the id, the
  digest of what was sent, and the verdict.
- An act that arrives under an id the line already holds is not judged. If
  its digest is the one kept, it is answered with the kept verdict. If not,
  it gets a word of its own and changes nothing.
- So a refused act changes one thing: its id is used. Nothing else moves.
- `MACHINE.md` §3 gains the record as a fourth thing; §4 gains the two
  halves and the digest; §5 says that the step reads the record before any
  of the three functions, and that the three functions still read only
  started, ended and reached; §14 says plainly that its own test fired on
  the letter (a fourth component) and what still holds.
- Statements this touches: `refusedChangesNothing` (restated),
  `aTakenActIsNotTakenAgain` (law 54 says more now), and the sentence "an
  act id is used once in a line", which becomes stateable.

## 2. An act sent by a stored reaction carries its cause (laws 42, 44, 45; finding b)

- §4: an act carries no cause when a person, an agent or a run sends it
  (law 42). When the core's runner sends it for a stored reaction, the
  runner stamps the cause on it. The model's stamp holds three things: the
  id of the act that fired the reaction, the place that act sat in, and how
  long the chain of causes is so far.
- Checks that become possible: the chain is no longer than a maximum
  (law 44); a reaction's act sits in the place of its cause unless it stands
  on a release (law 45); an act with a cause is sent by a stored reaction
  and by nobody else; its id's value is made from the cause, so the same
  cause never gives two acts (law 42).
- Where the cause is in the same line, the gate can read it from the record
  of item 1 and need not believe the stamp. Across lanes it cannot (law 3),
  so the stamp is believed as a door's is.
- What the stamp holds is a session's choice until L26 is answered. The
  statements rest on it and are marked pending L26. Law 44's number is open
  in section L ("the mechanisms for laws 43 and 44"): the maximum is a field
  with no value claimed for it.

## 3. An act that does nothing is refused (finding c)

- An act that starts nothing and ends nothing is refused in the code's name,
  so nobody without standing moves a place's clock (law 7: only a taken act
  moves it). An "I am here" starts its mark, so it is not such an act.
- No law says this. It rests on L20 and is marked so.

## 4. "Stale" is a rule of the part (law 39, answer 3)

- Whether a write with `:replaces` is refused as stale is data of its part,
  with a default: refused unless the row it names is the latest of its cell;
  once taken it supersedes every earlier row of that cell.
- It is a refuser of rows in Allowed, at the reach of rules, and no longer a
  check of Live. `:replaces` still names one row of its own cell and needs
  see, in the code (law 39's first sentence).
- The three meanings of run 1 (`latest`, `notReplaced`, `allLive`) stay as
  values that a part's rule may take: item 8's two statements show that they
  differ, which is why it is data.
- `:based-on` is kept on the act and read by no check of the code.

## 5. A closed lane (law 20, answers 12 and call 8)

- A closed lane takes acts that only take away, the erasing of bytes with
  the voices an erase by T needs, and removal by silence.
- For removal by silence to work there, close does not refuse: a challenge,
  an "I am here", a voice for a removal by silence, a voice for an act that
  only takes away, and the owner act that removes by silence. It refuses
  every other change to the owners, and the timer's setting cannot change
  after close.
- §6's table of reach (close: 1 to 3) has to say this. The reading of "still
  works" is L23.
- Open in section L and left alone: a closed lane whose timer was off at
  close and whose quorum is gone.

## 6. Making a lane (laws 3, 19, 55, answer 6)

- Who may make a lane is the base's policy, as data: by default any person
  who has signed in; the base's owners can narrow it to persons who hold a
  right given in the base.
- The making act sits on the fixed path and is judged by the base's policy
  at the judging point. It is the one act on a fixed path that the policy
  judges (law 19).
- The lane is born with one owner: the person who made it, or the person at
  the root of the lend of the agent that made it. Its id is made from its
  maker. The making act may also lend to the agent that asked and say the
  lane's settings.
- No count of lanes is read by a verdict.

## 7. The base's own kinds (laws 22, 52, 56, answer 4)

- The policy (sign-in ways, caps, global rules) and each person's keys are
  kinds of their own and not parts: no right of law 28 reaches them, an
  owner's included.
- A change to the policy takes T of the base's owners, unless by T they
  handed that piece to someone. A hand needs a row in the table: started by
  T, held by a party, it lets its holder change that one piece. The model
  treats it as a given right on that piece, ended as law 28 ends a given
  right (L24).
- Keys: only a person adds a key for herself. Her first key is added by
  signing in; a further key is signed by a key she already holds. A key is
  revoked by its person, or by the base's owners by T. Several keys are one
  voice (law 33).
- When her last key is revoked, the law does not say whether signing in
  opens the way again (P15). The Lean takes the stricter reading, "first"
  means first ever, and every statement that rests on it is pending P15.
- Where these acts sit: law 57 gives an act a part or the fixed path, law 56
  says they are not parts, and law 32 asks a key signature on the base's
  fixed path, which a first key cannot have. The model gives them a place of
  their own in the base, judged at the act's own position (law 7), and says
  so (L22).
- Law 52's list is a column of defaults with no reason behind it. Revoking
  another's key and handing a piece of the policy are among what takes T.

## 8. The door (law 58, answers 14 and 15; finding d)

- §13 becomes law 58's four assumptions, in its order: only a door appends;
  the time a door stamps is within a set distance of the time the act
  reaches the depot, behind as well as ahead; the base point it stamps is at
  most a set distance behind; its pacing leaves each person room for acts
  that only take away and for an "I am here". The distances are data.
- No gate can check them, so no verdict reads them. Each statement about
  time or freshness carries the assumption it uses as a hypothesis, with
  the two distances as numbers.
- `silenceTakesTheSetTime` is restated with both distances: under them, an
  owner is removed without enough voices only after a challenge against her
  that was open for at least the set time less the sum of the two, with no
  answer of hers taken in between.
- `aStampAheadCapturesALane` and `aStampBehindCapturesALane` stay. They show
  what each bound is for.
- New, for P16: a history inside both bounds in which a timer set at the sum
  of the two distances removes an owner at once.

## 9. Lines of the third pass that the Lean has to follow

Each is checked against `Table.v3`; where the pre-third-pass table already
did it, the report says "already".

- Law 53 (answer 1): every act that takes T passes one way. A voice is kept
  with the owner state it was given under, apart from what it agrees to.
  Three defaults, each a field: it is dead once that state is replaced; its
  owner can take it back before the act lands; it cannot be lent.
- Laws 21 and 32 (answer 2): an "I am here", a voice and a challenge are
  signed wherever signatures are on; an "I am here" exists with the timer
  off; only a taken "I am here" of hers or a taken voice of hers stops her
  clock. Whether her own challenge of another stops it is open (section L).
- Law 13 (answer 13): a stored rule reads its part through what the act's
  sender may see. An act on which it reads outside that is refused; on every
  other act it runs for every sender. To show the difference from call 4, a
  rule that reads its part only on some acts is needed.
- Law 18 (list 3): owners are counted by person, and a person holds one
  ownership in a lane at a time.
- Law 7 (list 3): in the base an act is judged at its own position. Sign-in
  standing and keys are read at the judging point (laws 3, 30, 32).
- Laws 26 and 28 (list 3): a permission keeps the id of the one it was given
  from; its giver may end it while that one stands; holder, giver, lender
  above and, for an ordinary one, any one owner can end it and see it.
- Laws 43 and 50 (list 3): the count is per root person and part; the limit
  in force is the lower of the lane's and the base's cap at the judging
  point; a setting above the cap is kept.
- Law 44 (list 3): a chain of lends has a maximum, a number in the policy
  under a ceiling in the code.
- Law 45 (list 3): a release is lent, and ends when the see it was lent from
  ends. A person is never held back by it.
- Laws 46 and 47 (list 3): the writer of bytes that an agent or a run
  uploaded is the root person; bytes for a refused act start no hold.
- Law 19 (list 3): erasing a vault entry and revoking a key are acts that
  only take away.
- Law 9 (stated): a global rule judges rows only and looks only at the act.
- Law 36 (stated): what judges a writer is hers to learn.

## 10. The dual game (finding m)

- Beside a winning family W, the core defines its blockers,
  `W* = { B : O∖B ∉ W }`, with the weighted form `T* = w(O) − T + 1`. No
  check of the judge reads it. Gate 1 states what holds of it.

## 11. The statements

For each of the 57 in `Statements.lean`, read the Lean against v3 and
against its plain words in `statements.md`, and say one of:

- **stands**: true of v3 as stated, and its words say what the Lean says;
- **restated**: the sentence changes. The old one is kept under its name with
  a suffix if a proof of it is worth keeping, or dropped;
- **retired**: v3 makes it empty or false, or a law now says more. The row
  stays in `statements.md` with the reason.

Every new or restated statement is marked **[new, unread]** and has a test
pair. Where the Lean says less than the words, the words change, never the
other way without a note. A first reading, to be checked and not trusted:

| Statement | First reading |
|---|---|
| `refusedChangesNothing` | restated (item 1) |
| `aTakenActIsNotTakenAgain` | retired or kept as a corollary of the law-54 sentence |
| `theCleanEnd` | stands; its words lose "law 52's what another owner can undo", which the laws dropped |
| `mustTake` | stands; check it against items 3, 5 and 7 |
| `levelZeroNeedsOneLine` | restated: ending a sign-in way takes T in the base now. It still shows the lemma needs one line |
| `theWriterWhoCannotSee`, `herReceiptTellsThePartsClock`, `noJudgeForTheWriterWhoCannotSee` | stand as facts. Law 36 now says they are hers to learn, so the words stop calling them a finding against the page |
| `globalRulesChangeBelowT`, `anothersKeyIsWritten`, `aVoiceSurvivesAChangeOfOwners`, `onePersonReachesTAlone`, `theBaseReadsItsOwnPast`, `staleLatestOrNotReplaced`, `staleLatestOrAllLive` | stand on `Table.page`, as the record. Each needs its other half on `Table.v3`: the same history, refused or taken as v3 says |
| `noVoiceInAClosedLane` | stands on `Table.page`; on v3 it is false by law 20 (item 5) |
| `aRevokedKeyStillSigns` | stands on `Table.page`; on v3 the window is closed by an "I am here" or bounded by law 58 |
| `captureByATimeStampAhead`, `aStampAheadCapturesALane`, `aStampBehindCapturesALane` | stand, as what happens outside law 58 |
| `removalBelowTByARevokedSignInWay` | stands; open in section L, so pending |
| `silenceTakesTheSetTime` | restated (item 8) |
| `anEndSitsWhereWhatItEndsSits` | stands; pending on section L, "where an act that takes T sits" |
| `everyOwnerStateMeetsLaw18` | restated: counted by person |
| `anIAmHereClosesTheKeyWindow`, `theFixedPathIsNotTheSendersChoice`, `anActAddsOneItemToASlot`, `tIsAtLeastOneInEveryOwnerState`, `everyOwnerActHasItsOwnState` | expected to stand; check each against items 1, 6 and 7 |

## 12. "In symbols"

`MACHINE.md` gains a last section, "In symbols": the machine on one page of
notation, each line naming the `Core.lean` definition it mirrors, so that the
page is a view of the Lean and not a third copy of the machine.

- Start from [in-symbols-draft.md](in-symbols-draft.md), which is out of
  date in the places it lists. Hold every line against its definition.
- Backed is shown whole. The core's weight is there (1,195 lines against an
  estimate of 330), and a page that squeezes Backed to two lines hides the
  machine.
- A name of known math stays only where it says which facts come free, with
  the fact beside it.
- The dual game is on it (item 10).

## 13. The laws that step 0 failed

[check-laws-v3.md](check-laws-v3.md) held each changed law against the
record of what was put to Sid. Five laws fail. `LAWS.md` changes only on his
word, so the Lean still follows each as written; a statement that rests on
the failed part is marked pending, "step 0: law n".

- **Law 21 says less.** What was stated to him: any taken act of hers on the
  fixed path answers a challenge. The law keeps an "I am here" or a voice.
  Which acts answer is a field of the table with both values, so that both
  can be run; the statements are claimed for the law's value and pending.
- **Law 52 says more.** It calls "give a permission" a default, where law 28
  says it as a rule, and it calls three things defaults that laws 22 and 56
  say as rules: a change to the policy by T, the handing of a piece by T,
  and the revoking of another's key by T. The Lean holds each as a number in
  the table with law 52's value, and marks what rests on it pending.
- **Law 55 says less.** It drops what was put to him: a lane that an agent
  makes is a draft, and a draft is never taken over. The Lean follows the
  law; statements on a lane made by an agent are pending.
- **Law 57 says more.** He answered "one act, one part"; "or the fixed path"
  was not in the question. Law 7 already gives the fixed path a clock of its
  own, so the place stays in the Lean; a statement of law 57 itself is
  pending.
- **Law 58 says more.** "And no gate can check them" was never put to him.
  The four assumptions stand as hypotheses; nothing is stated of that
  clause.

The same check found that laws 36 and 56 clash as written (L22 of
`PASS-3.md`), and that law 9's list of what the policy holds is short of
laws 44 and 55.

## Pending marks

A statement is pending only for one of these: a matter that `LAWS.md`
section L lists as not on the page; a new question of `PASS-3.md` ("After
the third pass", P15, P16 and L20 to L26); a law that
`check-laws-v3.md` fails (item 13). The mark names which.

# 4 Forms — the statements again, in a few fixed words

Provisional, RUN 1, 10 December 2026. A session's; nothing here is agreed
([WORK.md](../WORK.md)). Each entry is the form of one id at its version. A
name in backticks is a definition in `proofs/Softland/Theory.lean`, which
compiles. The page is made to be read alone: an entry uses only the words
fixed below. What the forms found against the statements is in
[findings/forms.md](findings/forms.md), X60 to X76.

## The fixed words

### Five kinds of sentence

- **Never / always.** After no history from inside (after every one), whoever
  sent its acts. *A line never loses an act.*
- **Each act.** One step: the state before, the act, the state after; said of
  every act from inside at every state reached. *Each act that changes what a
  layer says is sent by a party that may change it.* Added to the seeds' four:
  S24@1 speaks of who sent a step, and no state holds that.
- **Can alone / can always alone.** The named parties have a history of their
  own acts that ends there; "always": from every state that any history from
  inside, sent by anyone, has led to. *Whoever may change a thing can always,
  alone, make it say a new value.* `Machine.Can` counts every sender, so here
  the parties are named.
- **The same.** The answers do not change when something that should not
  matter does: how acts of different layers fell between each other (*in any
  order*); which party of a kind is which (*under other names*, added for
  F3@1 and S39@1); the code, for acts of kinds sent before it changed (*after
  a deploy*, added for S66@1).
- **Cannot tell.** Two histories that differ only in what a party may not see
  leave her finding out the same. *Whatever others do in a layer she may not
  see, her reads are the same.*

### What a design answers

| Word | One line | Example | Needed by |
|---|---|---|---|
| **party**, of five kinds | person, agent, run, the software's name, whoever deploys; an id says its kind and no more | an agent | F3@1; the last two kinds: S58@1, S19@1 |
| **act**, its **sender**, **from inside** | every act names who sent it; from inside means sent with no deploy | a person's act is from inside, a deploy is not | seeds |
| **first start** | the state that whoever deploys brings; every history starts there | the state before anyone has entered | F2@1 |
| **layer**; **G**; **K**; **own**; **here** | a body of things; G is the common layer; K is the code, outside, changed only by a deploy; each party has a layer of its own; here means the party has entered | a person's own layer | S1@1, S19@1, S13@1 |
| **line**; **names** | a layer's own acts in order; an act can name an earlier act | a reply names its ask | F4@1, S51@1 |
| **thing**; **says** | a named place in a layer; there the layer says a value, or "nothing here", or is silent; no form looks inside a value | at the thing `x`, G says the value 7 | S2@1, S6@1 |
| **rests on**; **a read from** | A rests on B when a read from A looks through B, nearest first | her own layer rests on G | S4@1, F5@1 |
| **may** see, change, give | what a party is allowed with a thing of a layer; where the line is still empty, the design's rule for who may start it | she may change one thing of G | seeds; give: S28@1; see: S34@1 |
| **came from**; **lent** | whom a "may" was given by; lent: it lasts only while a lender's lasts | an agent's "may" is lent by its person | S30@1, S59@1 |
| **answers for** | the party that is asked about a layer, and replies | | S16@1, S52@1 |
| **heard / refused** | the verdict on an act, by the state before it | | S33@1, F2@1 |
| **shown** | the party can read the act without asking anyone | the asker is shown the reply | S23@1, S56@1 |
| **decides by** | the software's verdicts depend on what a layer says at a thing | a number that an act must stay under | seeds |
| **ask**; **reply** | an ask is put to a layer; a reply is of three kinds: *there* (it names where), *make here* (it names on what), *needs code* | | S15@1, S52@1 |
| **deploy** | a change of machine by whoever deploys: another step over the same states and acts | | S66@1 |

The one word for the software and its keepers together is not used. Its five
jobs have five words: may change; rests on (has it without asking); decides
by; the software's name; answers for (X2). The seeds' pieces are kept; their
two walls are two forms, `NoWallAround` and `DecidedByIsFixed`.

## What the forms settle

- **"Can" by whom.** A "can" names its parties and they act alone: the others
  may have done anything before, and are still meanwhile. A "never" names
  nobody. What some parties cannot do is two "each act" sentences: a thing
  changes only by one who may, and a "may" is given only by one who holds it.
  Only together do they give "alone, never" (`outsiders_alone_never`,
  proved). No sentence says "can, whatever the others do meanwhile" (X64).
- **A first.** No exception to "judged by the state before". Where a layer's
  line is empty, "may" is the design's rule for who may start it; the first
  start is a state that whoever deploys brings (X76).
- **Read, run, decided by.** Three places a value goes: what a party is shown
  ("cannot tell"); what a run sends (a run only borrows, and the value stays
  opaque); a verdict ("decides by": the inside can set it, and a verdict
  really changes with it) (X62).
- **A choice that is theirs** is a sentence about a setting (`TheirsToSet`).
  A "never" speaks of all histories, so it holds whatever is set.
- **Whoever deploys** is a party of its own kind: it sends nothing from
  inside and answers for K. A deploy is another design over the same states
  and acts, asked to keep the old answers and take nothing from the inside.

## The statements in these words

Of 67 statements and 5 foundations, 68 have a form. Four have none: S5, S9,
S41, S42. Eight are split, marked "two forms", "three forms" or "half".

- **S1@1** · two forms; the statement does not choose (X60). *Always:* the own
  layer of every party that is here rests on G, and she may see all of G
  (`EveryoneRestsOnGround`). Or she *can always, alone,* bring that about
  (`AnyoneCanRestOnGround`).
- **S2@1** · two forms (X62). Read or run: the parties inside *can always*
  make G say any value at the thing (`InsideCanAlways`). Decided by: the same,
  and a verdict really changes with it (`DecidedByIsData`, `ReallyDecidesBy`).
- **S3@1** · *can always alone:* each party that may change a thing of G can
  make G say any value there, or "nothing here" (`ThoseWhoMayCan`); a person
  can lend that to an agent (`CanLend`). How many they are is in no form.
- **S4@1** · *can always alone:* a party that may change nothing of G can make
  her own layer rest on G and add to it (`AnyoneCanRestOnGround`,
  `CanAddToOwn`).

- **S5@1** · no form: it speaks of every thing that could ever be made, the
  wider aim.
- **S6@1** · by the shape of the questions: a tool's code, and what it needs
  and makes, are values that layers say at things. A value is opaque.
- **S7@1** · the form of S12@1.
- **S8@1** · three forms. *Each act:* what a layer says changes only by a
  sender who may change it (`OnlyWithStanding`). *The same under other names:*
  what a party can do depends on its kind and its "may"s, not on which party
  it is (`NothingByName`). The "may"s are set from inside, by those who hold
  them (`CanGive`, `GivenByAHolder`).
- **S9@1** · no form of its own (X63). Three readings are S24@1, S50@1 and
  S66@1. A fourth is no statement's: *each act* sent by another party leaves
  her reads as they were (`OwnReadsMoveOnlyByOwnActs`).
- **S10@1** · half; on trial. *Always:* whoever may change the things of G
  that guard it is the software's name (`OnlyKindMay`). The other half is
  true of every design.
- **S11@1** · three forms (X1). From the first start the parties inside *can*
  make G say any value at any thing (`InsideCan`). Whatever any one act, also
  one from outside, would make G say or allow in G, they can bring about
  (`NoWallAround`). They can add to what the software decides by
  (`CanComeToBeDecidedBy`).
- **S12@1** · *can always alone:* a person who is here can make her own layer
  say any value at any thing where it is silent; after any number of such
  acts, one more (`CanAddToOwn`).
- **S13@1** · *each act* at which a person enters: after it she may do every
  deed in her own layer, she answers for it, and nobody else may do anything
  in it (`EntryGivesOwnLayer`). From then on, S12@1.

- **S14@1** · *can always alone:* a party that is here has an act that puts an
  ask to any layer but her own, and it is heard (`CanAlwaysAsk`). That asks
  are of one kind for every pair of layers is the shape of the questions.
- **S15@1** · the same, to a layer that her own layer rests on.
- **S16@1** · the form of S52@1; and *always:* whoever answers for a layer may
  see all of it (`WhoAnswersSees`).
- **S17@1** · the shape of a reply: *there* names a layer and a thing, *make
  here* names the layer to make it on, *needs code* names nothing; none
  carries a value. A reply that is heard names its ask (`ReplyNamesItsAsk`).
- **S18@1** · the form of S52@1; the sorting stays on the line. Only who is
  shown it differs from S16@1 (X72).
- **S19@1** · *can always alone:* a party that answers for G can put an ask to
  K (`CanAlwaysAsk`); it is shown to the party that answers for K, which is
  whoever deploys (`AskIsShown`).
- **S20@1** · down: S15@1. Up: S52@1, and *each act* that is heard and names
  an ask is shown to the sender of that ask (`AnswerIsShown`).
- **S21@1** · an ask not replied *there* stays on its line and stays shown
  (F1@1, `RoadStaysShown`), and S52@1 still holds of it. What kinds of talk
  follow is in no form.
- **S22@1** · *can alone:* a person can lend an agent what she may, and make
  it answer for a layer she answers for (`CanLend`, `AgentCanAnswerFor`). The
  sentences on asks and replies then hold of the agent.
- **S23@1** · half. How short a message is has no form. The rest is F1@1 and
  S51@1, and: what a party was shown of asks and replies stays shown
  (`RoadStaysShown`).

- **S24@1** · two forms that hold or fail apart (X61). *Each act:* if what G
  says at a thing differs after it from before, the sender might change that
  thing, judged before (`OnlyWithStanding`). *Each act:* a "may" that a party
  has after it and not before is one the sender had before
  (`GivenByAHolder`). Together: those who may not never change the thing by
  acts of their own, and never come to be allowed to.
- **S25@1** · two forms. Read: *always*, where none of her nearer layers says
  anything at a thing, a read from her own layer gives what G says now
  (`GroundReachesAll`). Decided by: no form while layers have no order
  between them (X66).
- **S26@1** · *can always alone:* a party can make her own layer say a value
  at a thing, which covers what G says there (`CanAddToOwn`), and can make it
  silent there again (`CanTakeBackOwn`) (X74).
- **S27@1** · *can:* she, with those who may change G at that thing, can
  bring it about that G says the value her own layer says (`CanMoveToGround`).
- **S28@1** · *can always alone:* a party that may change a thing of G and may
  give there can make any other party that is here able to change it
  (`CanGive`).
- **S29@1** · a case of S31@1: no act leaves its sender with a "may" she did
  not have before (`nobody_raises_herself`, proved).
- **S30@1** · *always:* the chain of whom a "may" came from ends at a person
  who has it from nobody (`TiesBackToAPerson`).
- **S31@1** · the second form of S24@1 (`GivenByAHolder`); and at a person's
  entry nobody else may do anything in her own layer (`EntryGivesOwnLayer`).
- **S32@1** · *always:* every "may" of an agent is lent to it by someone
  (`BorrowersOnlyBorrow`); what it passes on, it had (`GivenByAHolder`). That
  a lent "may" ends with its lender's is not in this statement (X69).
- **S33@1** · *each act*, heard or refused, is put on its line
  (`EveryActKept`). A refused one changes nothing else, and is shown to those
  who answer for its layer (`RefusedChangesNothing`, `RefusedIsRaised`).
- **S34@1** · *cannot tell*, for every party and layer: two histories that
  differ only in others' acts on that layer's line, along neither of which she
  may see anything of it, leave her reads, the acts she is shown and the
  verdicts on her own acts the same (`NothingExposed`). *Always:* she is shown
  an act only if she sent it, may see its layer, answers for the layer it
  asks, or it names an act of hers (`ShownOnlyIfHers`) (X73).
- **S35@1** · not about one design's histories: it compares designs. On one
  design, once the "never" sentences are listed: each act that only the
  outside can send would, opened to the inside, break one (`TightWall`) (X67).
- **S36@1** · *can:* two parties that are here can, between them, make the
  first one's own layer rest on the second one's (`CanRestOnAnother`).
- **S37@1** · *always:* every "may" in a layer ties back to a party that
  answers for that layer (`TiesBackToWhoAnswers`). So a "may" that came in
  with a thing from elsewhere has ended or been given again.
- **S38@1** · the denial of S11@1's first form: what G says changes only by a
  deploy. Not carried (X3).
- **S39@1** · *the same under other names*, no party left out: none has power
  by its name, the software's name included (`NothingByName`).
- **S40@1** · about a setting, not about histories. For each question marked
  as theirs: the software decides by what their layer says at a thing, and
  each party that answers for that layer can always, alone, set it to any
  value of a range (`TheirsToSet`). Range and first value are the design's.
- **S41@1** · no form here: it speaks of two machines, and this is one.
- **S42@1** · no form: the wider aim. Its part here is S11@1 and S35@1.

- **S43@1** · no form of its own (X61): it is S24@1, S33@1 and S30@1 said of
  one act, and that nothing from inside is sent under the software's name
  (`InsideIsPeopleAgentsRuns`).
- **S44@1** · *can always alone:* where a party may change a thing of G and
  some other party inside may give there, those others can bring it about that
  she no longer may, if she is still (`OthersCanEnd`) (X64).
- **S45@1** · S28@1, and the other party comes to no "may" over any other
  thing of G (`CanGiveJustThis`).
- **S46@1** · *can always alone:* those who may change G can reach a state in
  which some parties read a new value at a thing, while G says what it said
  and every other party reads what she read (`CanBeTriedFirst`).
- **S47@1** · a case of S3@1: one who may change G can make it say again what
  it said before, which is still on the line (`RecordGrows`).
- **S48@1** · S59@1 at a run; and a run changes a layer only where it may
  (`OnlyWithStanding`).
- **S49@1** · *the same in any order:* histories that leave every layer with
  the same line leave every answer the same, so which version of a thing
  judged an act can be read off the lines (`SameInAnyOrder`).
- **S50@1** · *always:* for each thing of G, some party that is here and can
  send from inside may change it (`SomeoneInsideMay`), and the parties inside
  can make G say any value there (`InsideCanAlways`).
- **S51@1** · F1@1; and a reply that is heard names its ask, which is already
  on its line (`ReplyNamesItsAsk`).
- **S52@1** · *can always:* for every ask on the record and each of the three
  kinds, some party that answers for the asked layer has an act from inside
  that replies in that kind and is heard (`CanAlwaysReply`). The weaker form
  is `CanReplyWhileAnswered` (X65).
- **S53@1** · *each act* that is heard names only acts already on their lines
  (`NamesOnlyEarlier`); an ask passed down is never put to a layer that an ask
  above it was put to or came from (`NoChainRevisits`) (X68).
- **S54@1** · *each act* that is an ask leaves what every layer says, what
  every read gives and who may what as they were (`AskChangesNothing`).
- **S55@1** · S34@1 with the asker as the party and the asked layer as the
  layer; and the shape of a reply (S17@1): it names, and carries no value.
- **S56@1** · *each act* that is heard and names an ask is shown, after it, to
  the sender of that ask (`AnswerIsShown`).

S57 to S67 are on trial: each says what one design answers.

- **S57@1** · at the first start: G is one layer; only the software's name may
  change the things of G that guard it (`OnlyKindMay`); one person may see,
  change and give in the rest.
- **S58@1** · no act from inside is sent under the software's name
  (`InsideIsPeopleAgentsRuns`).
- **S59@1** · *always:* every "may" of an agent or a run is lent, and at each
  moment some lender of it still has it (`BorrowersOnlyBorrow`,
  `LentIsCapped`).
- **S60@1** · *always:* some party holds the highest "may" in a layer,
  counting also one that cannot send from inside (`SomeoneMay`); one such
  party can, alone, end another's (`AnyOneCanEnd`).
- **S61@1** · any act that changes a layer's limits is sent under the
  software's name (`OnlyKindChanges`).
- **S62@1** · *each act* that changes what a layer rests on, who may read its
  line, or its marked things is sent by one who holds the highest "may" there
  (`OnlyWith`, `BelowOnlyWith`).
- **S63@1** · *always:* a party that may do a deed with one thing of a layer
  may do it with every thing of it (`StandingIsWholeLayer`).
- **S64@1** · F5@1; and *each act* at which a party enters leaves her own
  layer resting on nothing (`NewLayerRestsOnNothing`).
- **S65@1** · *always:* the software decides by nothing that it did not decide
  by at the first start (`DecidedByIsFixed`).
- **S66@1** · *the same after a deploy:* for acts of the kinds sent before it,
  the step and the verdict are as they were (`KeepsOldAnswers`;
  `old_record_runs_the_same`, proved).
- **S67@1** · lines only grow (`RecordGrows`); to retire a thing is to say
  "nothing here"; `CanTakeBackOwn` does not hold.

- **F1@1** · *each act:* every line after it begins with the line before it,
  and the act is at the end of its own line (`RecordGrows`, `EveryActKept`).
  One line for each layer (X66).
- **F2@1** · by the shape of the questions: the step and the verdict take the
  state before and the act, and nothing else. A refused act changes nothing
  but the record (`RefusedChangesNothing`).
- **F3@1** · *the same under other names*, the few named parties left where
  they are (`NothingByName`).
- **F4@1** · *the same in any order* (`SameInAnyOrder`); *each act* changes
  only its own layer and names only what is already on the record
  (`ActsChangeOnlyTheirLayer`, `NamesOnlyEarlier`).
- **F5@1** · *always:* a read from a layer gives, at each thing, what the
  nearest layer that says anything says there (`ReadIsNearestFirst`).

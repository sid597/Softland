# Findings — what the forms of RUN 2 found against the statements

RUN 2, 11 December 2026. Made while putting the statements, as Sid set them
that day, into the fixed words of [4-forms.md](../4-forms.md) and into Lean
(`proofs/Softland/Theory.lean`). A finding names the ids it is about, says
what was found, how it is known, and what the session proposes. Nothing here
changes a statement: only Sid's word does. A name in backticks is a
definition in `Theory.lean`. "The joint check" is
[joint-check.md](../joint-check.md).

How each is known: by reasoning from the statements and the forms, with the
short history given. None was run against the store, and no code of the store
was read. Of RUN 1's findings, X60 to X101 were held to the new forms; the
forms page names the finding at each entry it changed. Two are carried, not
answered: X69 (W4, step 4, needs what only S59 says) and the third part of
X101 (is a refused ask still an ask?).

### X102 · against S44@2 S73@1 W3@1 · open

**With exactly two holders, "the others can end her" and "one alone cannot"
cannot both be so.** S73's form is a "never alone": where two hold a layer,
no history sent by one of them ends with the other not holding it, or with
the layer closed. The weaker reading, that only the closing act needs every
holder, does not give it: one holder ends the other, is then the only holder,
and closes the layer on purpose. That is the history he judged in A4, done in
two steps. So under S73 a holder is never ended by one other holder alone:
the number is at least 2 wherever a layer has two holders. Then with two
holders "the others" are one, fewer than the number, and S44's first sentence
has nothing to say. Both hold only from three holders on.

- Known by: `OneAloneCannot` and `EnoughCanEnd` taken together at a layer
  with holders p and q and number 1.
- What it changes: the orchestrator's reading "whether one can still take a
  layer from the other when there are two is exactly what the default of the
  number decides" does not stand. S73 has decided it; the number's range
  starts at 2. The reading "the layer is closed only by all of them" is not
  forced either: the form says that one alone cannot, and as many as the
  number could end the rest and then close. And W3, step 4, read as "one
  holder ends the other holder", cannot run in any design that holds S73. The walk's form runs it as: the
  holders end what a third party, who does not hold the layer, may.
- Proposed: his word on W3, step 4. Either it is the ending of a maintainer
  who does not hold the base (as formed), or the walk starts with three
  holders. And S44 says "where there are that many others".
- After the third ask (11 December): that the number is at least 2 where two
  hold is now a sentence of its own, `NumberAtLeastTwo`; "one alone cannot"
  is said from a state where no other holder has said anything, and is
  proved from the sentences on voices (X117).

### X103 · against S44@2 S28@1 S73@1 · open

**"It takes so many of them" also binds letting a holder in, and lowering the
number.** If one holder alone may let new holders in, she lets in as many as
the number asks and they end a third holder together: one of the old holders
and her newcomers. The form of S44 counts only those who held the layer at
the start (`FewerCannotEnd`), so it forbids this, and any design that holds
it must ask the number (or all holders, when they are fewer) for letting a
holder in and for lowering the number. S28 is not touched: giving a "may" to
change a thing is not letting a holder in.

- Known by: the history above, with number 2 and holders p, q: p lets r in,
  p and r end q.
- Proposed: keep the form. If he wants a single holder to be able to let
  holders in, S73 guards only against one party and its agents, and the
  weaker form is `OneAloneCannot` alone. It can be the layer's own setting
  (S40) with the strict rule as the default.
- After the third ask: `FewerCannotEnd` is gone. What it asked is now said
  act by act: `LetInOnlyByTheNumber`, `NumberLoweredOnlyByTheNumber` (X117).

### X104 · against S25@2 S49@1 S70@1 F4@1 · open

**Which "now" of the base judges an act of another layer.** S25 says that
what the software decides by reaches every layer and nobody stays behind. F4
says layers have no order between them. Take a thing of the base that really
decides an act of another layer, as S70 asks, and change it. Put the change
before the act, or after it: the lines are the same and the verdict differs.
So `SameInAnyOrder` fails, unless the verdict is read at a point of the
base's line that is named on the act's own line. But then a layer whose line
names an old point is judged by the old value until something on its line
names a newer one: it stays behind. It is sharpest for a first act, such as
an entry judged by a sign-in way: its line is empty, so nothing on it names
any point.

- Known by: the two histories above; the mathematics is in the map, group E
  (CALM; invariant confluence).
- What the forms do: S25's sentence is about reads only
  (`DecidedByReachesAll`), which is safe. For verdicts no sentence is in the
  theory, and the theory can be held with that half empty.
- Proposed: his, as one of two. (a) F4 stands without exception: each act
  names the point of the base that judges it, never older than one its line
  already named; the software can always bring any line up, and no holder
  can stop that; "nobody stays behind" then means "is brought up, and never
  goes back". (b) F4 gets one exception: changes to what the software decides
  by are ordered against every line. It cannot be a setting of a layer.
- Taken into the theory as way (a) by the orchestrator on 11 December; way
  (b) stays his to choose. The new sentences, with one new question of a
  design (`judgedAt`: the point of the base's line at which an act is
  judged): `JudgedAtItsPoint` (the verdict on an act of another layer leans
  on the base only through what the base said at that point, never on what
  it says now); `PointNeverGoesBack` (the point is moved only by acts on the
  layer's own line, and never back); `CanAlwaysBringUp` (someone inside who
  holds the base can, alone, bring any layer that someone holds to where the
  base's line now ends); `DecidesAtThePoint` (it is not empty).
- What way (a) cannot do. A first act has no line behind it, so no sentence
  can make it be judged at a newer point than the one it carries, and nobody
  can bring up a layer for every person who may yet enter. A design that
  hears every entry is not touched: there is no verdict to be behind on. A
  sign-in way can reach everyone under (a) only as something the software
  reads before the act is sent (the read half, and "a sender is who the act
  says", which is outside this work), not as a verdict on the entry.
- What it costs. Until her line is brought up, a party reads the new value
  (the read half says "now") and is judged by the old one (the verdict half
  says "at her point").
- After the third ask: `Alike` now compares the point at which each act is
  judged, so "which point judged an act can be read off the lines" follows
  from `SameInAnyOrder` as its words say.

### X105 · against S25@2 S46@1 · open

**A change to what the software decides by cannot be tried first.** To try a
change is for some to have it before it reaches everyone. S25 says that for
this kind of thing nobody is behind anybody. So `CanBeTriedFirst` is said
only of things the software does not decide by. A new sign-in way or a new
limit reaches everyone in the act that sets it.

- Known by: `DecidedByReachesAll` and `CanBeTriedFirst` at one thing.
- Proposed: say so in S46, or give this kind of change another guard (for
  example, that it takes the number of the base's holders).

### X106 · against S72@1 S12@1 S26@2 S36@1 S1@1 · open

**Once closing a lane is hers to choose, every "can always" about it needs
"while it is not closed".** Five sentences were changed for it
(`CanAddToOwn`, `CanTakeBackOwn`, `AnyoneCanRestOnGround`,
`CanRestOnAnother`, `CanBeTriedFirst`). And the reading of "closed for good"
as "nothing ever again changes what the layer says or who may what in it" is
two things. If "may see" is counted, a layer whose seeing can still be lent
is never closed, and the history he judged in A4 slips past the sentence. The
form counts what it says, who may change or give in it, and who holds it.

- Known by: `HoldersCanClose` against each of the five as RUN 1 had them.
- Proposed: S12 and S26 say "while her layer is not closed". After a person
  has closed her own layer she can still make a further one (`CanMakeALayer`).
- After the third ask: the same five sentences are also said "while she
  holds her own layer" (X116).

### X107 · against S34@2 S36@1 S45@1 F4@1 F5@1 · open

**When a "may see" ends.** Three forms pull here. A read from a layer goes
through what it rests on (F5). An act changes only its own layer (F4), so
ending her seeing, an act on the other layer's line, cannot change what her
layer rests on. And after her seeing ended she must not tell what happens
there (S34). All three hold only if a read takes from beneath only what the
reader may see. So `ReadIsNearestFirst` is said only where the layer's
holders may see what it rests on, and `NothingExposed` binds the rest. Three
things are then open, and no statement chooses:

- what she keeps after her seeing ends: nothing, or what the layer said at
  the point where it ended (the form of S34 allows both and forbids anything
  later);
- what a party who is newly let in may read of the time before (X73's second
  sentence);
- secrecy between parts of one layer: S34 is said of a layer, and a party who
  may see one thing of a layer may be shown every act on its line (X97).

No must-hold statement says that a "may see" can be ended at all; W6 does not
ask it.

- Proposed: the first two are choices of the layer that is read, each with a
  default (S40): keep nothing; read from now on. The third waits on X24.

### X108 · against S30@1 S37@1 S44@2 · open

**"Ties back to a person", as formed, makes what a removed party gave fall.**
`TiesBackToAPerson` follows the chain through parties who each still have the
"may". So when a holder is ended, or a "may" is taken back, everything given
from it must end in the same act or be taken over by one who still holds.
That answers X50 by S30 and not by S37. His words for S30 are about tracing
back ("who created the group, invited who, who gave the permission"), which
is the weaker sentence: each "may" has a chain of who gave it that ends at a
person, whether or not they still hold it.

- Known by: the definition of `TiesTo`; kept from RUN 1.
- Proposed: his word on which it is. The form is kept as it was. If it is
  the weaker one, X50 is a real question for S37: at a removal, is what the
  removed one gave put before those who remain?

### X109 · against S71@1 S45@1 S22@1 S52@2 · open

**"Those who answer for the base are those who maintain it", taken exactly.**
As an "exactly when" it makes a party with a "may" over one thing of the base
one who answers for all of it: she is shown every ask put to the base and can
reply to each. And two words are kept apart that his pages use together. To
answer for a layer is to be asked and to reply; an agent can. To hold a layer
is to be one of the voices its number counts; only a person does, or one
owner and her agent would be two voices and S73 would fail. His "receiving
agent hold their layer" (S22) is the first.

- Proposed: keep both words. If a party over a part should answer only for
  that part, "answers for" needs the grain of S45, with X24.

### X110 · against S50@2 S69@1 S71@1 S39@2 S43@2 F3@1 · open

**The software's name: three readings held to the forms.**

- "A party that cannot send from inside is never the someone who can
  maintain" does not do the work where the software writes an entry under its
  name: that act is from inside, so the name can send from inside. The form
  says who counts by kind: a person or an agent that is here.
- "Only a name" is two sentences that hold or fail apart: the name answers
  for no layer and holds none; and nothing is behind the name alone. The
  second has to leave out a layer not yet begun (the name may be the one that
  starts a person's layer at her entry) and a layer closed for good.
- The form of S43 is stricter than its words: no act under the software's
  name ever changes what the base says. If the software is to write anything
  into the base after the first start, this form forbids it.
- Forced by S69 and S50 at the very first state: the first start brings a
  person who is here and holds the base. She is named by the first start and
  not by the record, so the "few names" of F3 are the software's name,
  whoever deploys, and her (X57).
- Proposed: none needs his word, unless the software should write in the
  base. `NoWallAround`, which the orchestrator called near S69, asks more
  than S69 (a "may" for a party that is not here) and is not in the theory.

### X111 · against S75@1 S62@1 S36@1 · open

**What "can choose to stay at a point" leaves open.** The form says the least:
a layer's holders can make it stay where the base's line now ends, and can
make it follow again. Not said: whether it can go back to an earlier point;
which holders choose where there are several (the form says "its holders,
alone", so all together can; whether one can is the layer's); and what a
layer reads that follows a second layer which itself stays at a point of the
base. The form takes "rests on" as every layer a read looks through, each
with the reading layer's own choice.

- Proposed: the first and second are the layer's own settings (S40). The
  third is one answer for all, with X14.

### X112 · against S52@2 S19@1 S18@1 · open

**A reply "needs code" from the base takes two acts.** If that reply names the
request that went to the code (X101), the request is sent first. So "can
always be given" is, for this kind, "those who answer can, alone, come to
where it can be given" and not "one act that is heard now"
(`CanReplyWhileAnswered`). For a layer other than the base nothing ties
"needs code" to a request further down: S53 lets it pass the ask down, and no
statement asks that it does.

- Proposed: say whether a user's layer that replies "needs code" must pass
  the need down itself, or whether the asker does.
- After the third ask: the request to the code that the reply names must
  itself name the ask replied to (`NeedsCodeNamesARequest`), as W9 has it.

### X113 · against S29@1 S31@1 S13@2 S33@1 · open

**"A first" is not "the line was empty": a mend of four of this run's own
sentences.** As committed in `a210f742`, a party could come to hold a layer
with no holder's act only if the layer's line was empty. But a refused act
is kept on the line of the layer it was for (S33). So a stranger writes to a
person's own layer before she enters: refused, and on that line. Her entry
then makes her hold a layer whose line is not empty, by an act of one who
did not hold it, and the sentence was broken by a history that S13 must
allow. The sentences now say "nobody held the layer before":
`HoldingGivenByAHolder`, `LayerDeedsAreHolders`, `NothingComesAlong`,
`SoftwareIsOnlyAName`.

- Known by: the history above, three acts, on the smallest design of the
  joint check. The joint check had called that design sound.
- Proposed: none for him. For the builder: a first is told by who holds the
  layer, never by its line.
- After the third ask: the joint check was wrong about that design a second
  time, for a different reason (X116).

### X114 · against S40@1 S44@2 · open

**The sentence for "theirs to set" fits none of the choices the theory
forces.** `TheirsToSet` says that each party that answers for a layer can,
alone, set the thing. The number of S44 must not be lowered by one party
alone (`FewerCannotEnd`), and an agent that answers for a layer is no holder.
So the number, and every other choice that guards holders against each
other, is theirs in another way: set by as many holders as it takes. A
second sentence was added for it, `LayersToSet`, which names the question,
its range and the parties it takes. On the smallest design the list for
`TheirsToSet` itself is empty (the joint check, "Theirs").

- Proposed: S40 says "set by those of the layer that it takes" where a
  choice guards its holders against each other.
- After the third ask: the sentence that keeps one party from lowering the
  number alone is now `NumberLoweredOnlyByTheNumber` (X117).

### X115 · against S35@1 S58@2 · open

**Held to the smallest design, S35's sentence has rows with no "never".** That
design keeps no act outside at all: the outside brings the first start and
deploys, and neither is an act (the joint check, "The two lists"). For a
mend that keeps acts outside, three kinds have no "never" that needs them
there. An act under the software's name: S71 already gives the name no
standing, so such an act is judged like any other and refused; nothing
must-hold is broken by letting it be sent from inside. That is S58, on
trial: by S35 it is a rule with no reason. A reply from whoever answers for
the code: it is a message, not a deploy. And an act that makes a party hold
a layer over the heads of its holders: it breaks S29 and S73, but those are
"each act" and "never alone" sentences, and `TightWall` takes only "never".

- Proposed: the mend keeps neither of the first two outside. For the third,
  `TightWall`'s list should take sentences of every kind, said as "no line
  ever holds an act that broke it"; that needs a design to answer what each
  act on a line did, which the questions do not ask today.

### X116 · against S44@2 S12@1 S13@2 S75@1 F5@1 · open

**No design could hold the theory as it was written: a layer that nobody
holds, and a person who no longer holds her own.** Found by the blind reader
of the Lean, at `HoldersCanEnd`; checked against the Lean by the
orchestrator. That sentence had no condition that someone holds the layer.
Where nobody does, "its holders, alone" is the empty history, so it said
that nobody may change or give anything there. Then nobody can start a
layer: a person who comes to hold one may do every deed in it
(`HolderMayAll`), and must have had each before (`GivenByAHolder`). The joint
check had called the smallest design sound.

- Mended, each now said of a layer that someone holds: `HoldersCanEnd`,
  `CanStayOrFollow` (it forced a holder on every layer that rests on the
  base), `ReadIsNearestFirst` (with no holder its condition was empty and
  the read had to take everything beneath), `NothingComesAlong` (first
  half).
- Found on looking again, a sibling. A person can be ended as a holder of
  her own layer by holders she let into it (`EnoughCanEnd`). Five sentences
  said what she can always do with her own layer and now say "while she
  holds it": `CanAddToOwn`, `CanTakeBackOwn`, `AnyoneCanRestOnGround`,
  `CanRestOnAnother`, `CanBeTriedFirst`. And what she can find out is what a
  read gives from each layer she holds, not from "her own" whoever holds it
  (`SeesSame`).
- Smaller, from the same reading: nobody's own layer is the base or the code
  (`OwnIsOnesOwn`); "differ only in what the base says there" now names all
  that stays the same and all that may differ (`DifferOnlyAt`,
  `DifferOnlyAtThePoint`).
- Proposed, his: may the holders a person let into her own layer end her
  holding of it? By S44 as formed, yes. If not, S44 needs "but for a
  person's own layer", and S13 says that she holds it for good.

### X117 · against S44@2 S73@1 S72@1 · open

**"It takes the number" was broken by the last voice.** Found by the
orchestrator, from the blind reader's line on `OneAloneCannot`. The two
sentences said "never alone" from every state reached. Take a design in
which as many holders as the number end a third one's holding. Each act has
one sender. In the state just before the act that ends her, she still holds
the layer, and one party, alone, with one act, ends her. So both sentences
failed there, and all could hold only where no layer ever has more holders
than its number. The same for closing.

- Mended: what the product means is that it takes so many voices, and a
  voice already given counts. A design now answers which acts are voices
  (`voice`; "close" was there). Four sentences of the kind "each act", for
  ending a holder, letting one in, lowering the number and closing: the act
  that does it has as many voices behind it as the number, each of a party
  that holds the layer when that act is judged (`EndedOnlyByTheNumber`,
  `LetInOnlyByTheNumber`, `NumberLoweredOnlyByTheNumber`,
  `ClosedOnlyByTheNumber`), and `NumberAtLeastTwo`. `FewerCannotEnd` is gone.
- For ending a holder the form does not let "all the others" do when they
  are fewer than the number: with two holders that is one alone, which S73
  forbids. For the other three every holder will do. Closing is not asked of
  every holder where they are more than the number: as many as the number
  could end the rest and then close.
- "One alone cannot" follows and is proved in Lean for every design
  (`one_alone_cannot`): from a state where no holder but the first has said
  anything about the layer, she and any parties that do not hold it never
  end another's holding and never close the layer.
- What the sentences fix: a voice of one who no longer holds the layer does
  not count. What they leave to a design: whether a voice can be taken back;
  whether a voice counts once or for as long as it is on the line; whether a
  voice sent before its sender held the layer counts; what raising the
  number takes.
- The weak point, for him: if a voice counts for as long as it is on the
  line, one holder can finish alone, much later, what another once began and
  let lie. The theory cannot say "a voice counts once" today: that needs a
  design to answer what each act on a line did, which was left out on
  purpose (X115).
- Proposed: the mend counts a voice once, for the deed it was given for,
  until that deed is done or its sender no longer holds the layer.


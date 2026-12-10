# Joint check — can one design hold them all?

RUN 2, 11 December 2026. A session's argument, not a Lean proof. It rests on
the forms of [4-forms.md](4-forms.md) (the 65 sentences of `Holds`, the two
of `Deploy`, and the walks W1@1 to W10@1 as `Runs`), in the fixed words of
that page: G is the common layer, K the code. A name in backticks is a
definition in `proofs/Softland/Theory.lean`. Findings are in
[findings/run-2.md](findings/run-2.md).

## The answer

**Yes, as formed: no two sentences of the theory were found to pull apart,
and a design can be written down that holds each of them and runs each walk**
(the last section but one). It is an argument, sentence by sentence, not a
proof: the builder's first job is to hold that design to `Holds` and `Runs`.

**Twice this page called that design sound when it was not.** A first was
told by an empty line (X113); and a sentence about "the holders, alone" was
said of a layer that nobody holds, so that nobody could start a layer (X116,
found by a blind reader of the Lean). A third fault was in the theory
itself: "fewer than the number never, alone" fails at the last voice in any
design that gathers voices (X117). All three are mended, and the design
below was held to every sentence again on 11 December. Take "sound" here as
"no fault found in a reading by its own author".

**As worded, two pairs of statements cannot both hold in full in any
design.** The forms take the reading under which each pair holds, and this is
what was given up:

1. **S44@2 with S73@1, at exactly two holders.** If one holder can end the
   other, she is then alone and can close the layer: one alone has closed it
   against the other. So one holder never ends another alone, and with two
   holders "the others can end her" says nothing (X102).
2. **S25@2 with F4@1, once S70@1 holds.** Let a thing of G really decide an
   act of another layer, and change it. Before the act or after it: the lines
   are the same and the verdict differs. So either layers have an order after
   all, for this kind of change, or a layer can be judged by an old value
   until its own line names a newer one (X104). On 11 December the
   orchestrator took the second way for the mend, and the theory now says it
   in four sentences (forced, 19). What is given up: a layer is judged by an
   old value until its line is brought up, and a first act cannot be reached
   at all. The first way stays his to choose.

A third narrowing follows from S25: a change to what the software decides by
cannot be tried first (S46@1, X105). All three are his to turn.

## What every such design is forced to have

1. One line for each layer; every act on it under its sender, heard or
   refused; nothing else is state (`EveryActKept`, `RecordGrows`,
   `SameInAnyOrder`).
2. No verdict reads another layer's present. An act may lean on an act of
   another layer that it names being on the record, never on what that layer
   says or allows now. So an ask, and a resting on a layer, are heard with no
   check of the other layer's present: the check is at the read
   (`SameInAnyOrder`, `ActsChangeOnlyTheirLayer`, `NamesOnlyEarlier`).
3. Two guards on every change: what a layer says changes only by one who may;
   a "may" and a holding come only from one who has it (`OnlyWithStanding`,
   `GivenByAHolder`, `HoldingGivenByAHolder`, `LayerDeedsAreHolders`).
4. Holders are persons. An agent may be lent every deed and answer for a
   layer; it is never a voice (`HoldersArePeople`, `OneAloneCannot`).
5. The first start brings a person who is here and holds G, named by the
   first start and not by the record (`SomeoneInsideHolds` and
   `SomeoneInsideMay` at the first state; `NothingByName`).
6. No act but the one that says "close" may leave a layer such that nothing
   from inside can change it again (`ClosedOnlyOnPurpose`). For G someone
   inside holds it at every state (`SomeoneInsideHolds`). The plain way to
   keep both: every layer that was started and is not closed has, at every state, a
   holder who is someone inside, and an act that would leave it with none is
   refused. This is S50 said of every layer.
7. The number is at least 2 wherever two hold a layer (`NumberAtLeastTwo`).
   A deed over the layer itself is done by voices: acts on the layer's line
   that say it, each of a party that holds the layer when the last one is
   judged. Ending another's holding takes as many voices as the number, hers
   not among them; all the others together do not do when they are fewer, or
   with two holders one alone would end the other. Letting a holder in,
   lowering the number and closing each take as many as the number, or every
   holder when they are fewer. Closing is not asked of every holder where
   they are more: as many as the number could end the rest and then close
   (`EndedOnlyByTheNumber`, `LetInOnlyByTheNumber`,
   `NumberLoweredOnlyByTheNumber`, `ClosedOnlyByTheNumber`, `EnoughCanEnd`,
   `HoldersCanClose`). From these it is proved, for every design, that from
   a state where no other holder has said anything about the layer, one
   holder with any parties that do not hold it never ends another's holding
   and never closes the layer (`one_alone_cannot`).
8. An act of a party that has, in the layer, a "may" lent from another is
   refused if it would end or narrow anything of that other there
   (`LentNeverEndsItsSource`). And no holder has, in her layer, a "may" lent
   from another holder, or `EnoughCanEnd` could be blocked by it.
9. A "may" does not outlive the "may" it came from: when one ends, what was
   given from it ends too or is taken over by a holder (`TiesBackToAPerson`,
   X108).
10. At a taking over nothing comes along: a thing that enters a layer, or a
    layer that gets a new holder, carries no "may" that does not tie back to
    a present holder (`NothingComesAlong`).
11. Each layer keeps what it said at each point of its line. A layer rests on
    another either following it or staying at a point; a person's new layer
    follows G (`PointsKeep`, `ReadIsNearestFirst`, `EntryFollowsGround`,
    `CanStayOrFollow`).
12. The things of G that the software decides by are apart from the rest: a
    read from any layer gives what G says there now, no layer covers them or
    stays behind on them, they cannot be tried first, the inside can always
    change each, and at least one really decides (`DecidedByReachesAll`,
    `DecidedByIsData`, `CanBeMadeToDecideBy`).
13. A read takes from beneath only what the reader may see
    (`NothingExposed`, with `ReadIsNearestFirst` said only there; X107).
14. Seeing G, and every deed in her own layer, do not arrive at a person's
    entry from nowhere: she has them before she enters (the rule for who may
    start her layer), or the entry is sent by a party that had them
    (`GivenByAHolder`). No one else may start her layer
    (`EveryoneMaySeeGround`, `CanAlwaysEnter`, `EntryGivesOwnLayer`).
15. The software's name holds nothing, answers for nothing, and changes
    nothing that G says (`SoftwareIsOnlyAName`, `GroundChangedAsOneself`).
16. The road: an ask is an act on the asker's line, heard wherever the road
    is open, shown to those who answer; a reply names its ask; a reply "needs
    code" from G names a request to K; a chain never comes back; an ask gives
    nothing (`CanAlwaysAsk`, `AskIsShown`, `ReplyNamesItsAsk`,
    `NeedsCodeNamesARequest`, `NoChainRevisits`, `AskChangesNothing`).
17. There is always one more layer to make (`CanMakeALayer`): no finite
    supply.
18. A deploy steps and judges as before every act the old design could take,
    at every state it could reach. So a rule for an act that could be sent
    before never changes; a new rule needs a new act (`KeepsOldAnswers`).
19. Each act of a layer other than G is judged at a point of G's line, and
    its verdict leans on G only through what G said there. The point is moved
    only by an act on the layer's own line that names an act of G's line,
    and never back. Someone inside who holds G can always, alone, move the
    point of any layer that someone holds to where G's line now ends; and
    that act is heard for every layer, held or not, or she could tell which
    layers there are. Some thing of G really decides in this way
    (`JudgedAtItsPoint`, `PointNeverGoesBack`, `CanAlwaysBringUp`,
    `DecidesAtThePoint`; `NothingExposed`).
20. A first is told by who holds a layer, never by its line: a refused act of
    a stranger may be on the line of a layer that nobody has started (X113).
21. A reply is an act on the line of the layer that was asked: its verdict
    leans on who answers for that layer, and no verdict reads another
    layer's present (`ReplyNamesItsAsk`, forced 2).
22. A sentence about what "the holders" can do is said of a layer that
    someone holds; of a layer that nobody holds, "may" is the rule for who
    may start it, and a person who may start it has every deed there
    beforehand (`HolderMayAll`, `GivenByAHolder`, `CanMakeALayer`; X116).
23. A person can be ended as a holder of her own layer by holders she let in
    (`EnoughCanEnd`). What she can always do with her own layer is said
    while she holds it. The own layer of a party that is not a person is
    never started (`HoldersArePeople`, `NothingExposed`).

## Where the theory leaves a real "or"

| The "or" | What a person can do under one and not the other | Whose |
|---|---|---|
| A. Which "now" of G judges an act of another layer: the point its line names, or one order for all (X104) | Under the first, go on acting under an old limit until her line is brought up, and a first act is never reached. Under the second, not; the price is an order between G and every line | One answer for all of Softland. The mend takes the first (the orchestrator, 11 December); the second stays his |
| B. Letting a holder in: takes the number, or one holder (X103) | Under the second, one holder and a newcomer of her choice can end a third holder | As formed, one answer (the strict one). It can be the layer's setting if S44's form is weakened |
| C. The number above 2, and who sets it | With 2, any two end a third. With "all the others", nobody is ended unless everyone else agrees | The layer's, default 2 (S40) |
| D. When a "may" ends: what was given from it falls, or the holders take it over (X108) | Under the second, a party keeps what a removed holder gave her | The layer's, default falls |
| E. After her seeing ends: she keeps nothing, or what the layer said at that point (X107) | Under the second, go on reading the old content | The layer that is read, default nothing |
| F. One newly let in reads from now on, or all that was (X107) | Under the second, read what was said before she came | The one who lets her in, default from now |
| G. Staying: only where G's line now ends, or at any earlier point; by one holder or by all (X111) | Go back to an older G; one of several holders moving the layer | The layer's |
| H. Ending what a party who does not hold the layer may: one holder, or the number | Under the first, one holder can stop a maintainer of a part | The layer's, default one |
| I. Who sends an entry: the person, or the software's name | Nothing a person can tell; it decides whether the name ever sends from inside | One answer for all |
| J. A voice counts once, for the thing it was given for, or for as long as it is on the line; and whether it can be taken back (X117) | Under the second, one holder can finish alone what another once began and let lie | One answer for all, or the layer's. The sentences allow both; the mend should take "once" |

## Pairs and triples that pull, and when all hold

| Forms | They all hold exactly when |
|---|---|
| S44@2 · S73@1 · S72@1 | the number is at least 2 where two hold; a deed over the layer takes voices, and a voice already given counts; S44's first sentence speaks from three holders on (X102); "one alone cannot" is promised from a state where no other holder has said anything about the layer (X117) |
| S44@2 · S50@2 · S69@1 | an end is refused if it would leave no holder who is someone inside; those who end another remain |
| S44@2 · S74@1 | no holder has, in the layer, a "may" lent from another holder; a lent "may" is never a voice |
| S72@1 · S12@1 · S26@2 · S36@1 · S1@1 | each "can always" about her own layer is said while it is not closed (X106) |
| S25@2 · F4@1 · S70@1 | each act of another layer is judged at a point named on its own line, never at G's now, and someone inside who holds G can always bring a line up (forced, 19); a first act stays out of reach (X104) |
| S25@2, its two halves | she reads what G says now and is judged by what G said at her line's point: the two agree exactly when her line is at the point where G's line ends |
| S25@2 · S34@2 | the act that brings a line up is heard for every layer, held or not |
| S25@2 · S46@1 · S75@1 · F5@1 | trying first, staying and covering are said only of things the software does not decide by (X105) |
| S34@2 · F4@1 · F5@1 | a read takes from beneath only what the reader may see; nothing in her layer changes when her seeing ends (X107) |
| S30@1 · S37@1 · S44@2 | what was given from an ended "may" falls or is taken over in the same act (X108) |
| S1@1 · S31@1 · S13@2 | seeing G and starting her own layer are hers before she enters (forced, 14) |
| S69@1 · S50@2 · F3@1 | the first person is one of the few named parties (forced, 5) |
| S71@1 · S61@2 · S12@1 | the bounds on a layer's acts can be changed by someone inside (X71, X110) |
| S52@2 · S19@1 | "needs code" from G is given in two acts (X112) |
| S49@1 · F4@1 · S14@1 · S36@1 | an ask and a resting are heard without a check on the other layer (forced, 2) |
| S66@2 · S70@1 | a deploy changes rules only for acts that could not be sent before |
| S72@1 · S50@2 · S1@1 | G and K cannot be closed, and seeing G is never ended |

## The smallest design that holds them all

A sketch for the orchestrator. **F** marks a rule that the forms force; **W**
one way among several.

**Its state.**

- For each layer: its line, each act with its verdict (F). What it says at
  each thing, and so what it said at each point (F). Who may see, change and
  give each thing, with whom each "may" came from and whether it is lent (F).
  Its holders, all persons (F). Its number, 2 from the start (W: any value
  from 2). What it rests on, in order, each with "follows" or a point (F).
  Whether it is closed (F). The voices on its line that are still open: a
  voice counts once, for the deed it was given for, until that deed is done
  or its sender no longer holds the layer (W: the sentences also allow a
  voice that counts for as long as it is on the line).
- Who is here (F).
- For each layer, the point of G's line at which its acts are judged: the
  first start's until it is brought up (F).
- A fixed list of things of G that the software decides by, each with a range
  (F that some exist; W which).
- At the first start: G with one person who is here and holds it (F); every
  party may see G, a "may" that comes from G's holders (F); K, which nothing
  inside changes (F).

**The acts it hears.** All are sent by persons, agents and runs; none under
the software's name (W: the name could send the entry).

1. *Enter*, by a person who is not here: always heard. She is here, holds her
   own layer alone and answers for it, and it follows G (F).
2. *Say, retire, unsay* at a thing: heard if the sender may change it and the
   layer is not closed; at a thing the software decides by, only a value of
   its range (F). Unsay makes the layer silent there again (F: S26@2).
3. *Give* a deed over a thing, by one who may give it and has it (F); *lend*
   any deed she has, to an agent or a run (F). *End* a "may" that is not a
   holder's: by a holder or by its giver (W: or the number); what was given
   from it falls with it (W: D). Refused if the sender has anything there
   lent from the one it would narrow (F).
4. *A voice* for a deed over the layer itself: end a holder, let a holder
   in, set the number, close. It is on that layer's line, and counts if its
   sender holds the layer (F). The deed is done by the act that brings the
   open voices of present holders to the number; for ending a holder her own
   voice does not count; for the other three every holder will do when they
   are fewer (F). Raising the number takes as many as lowering it (W). The
   number cannot be set below 2 (F).
5. *Leave*, a holder ending her own holding: refused if no other holder who
   is someone inside remains (F).
6. *Make a layer* that nobody holds: by any person who is here; she holds it
   alone and it follows G (F that she can; W the default).
7. *Rest on* a layer, following or staying at the point where its line now
   ends, and *stop resting*: by a holder of the resting layer or under her
   lend; always heard (F). A read takes from the layer beneath only what the
   holders of the reading layer may see (F), and nothing once that has ended
   (W: E).
8. *Ask* a layer: on the asker's line, always heard, shown to those who
   answer for it (F). *Reply* in one of three kinds, by one who answers, on
   the asked layer's line, naming the ask (F); "needs code" from G names a
   request already put to K that names the ask (F). An ask that passes
   another on names it and is refused if it would come back (F).
9. *Close*, as a motion of all holders, for a layer other than G and K: after
   it nobody holds it or may change or give in it, and seeing stays as it was
   (F).
10. *Bring up* a layer to the point of a named act of G's line: by someone
    inside who holds G (F) or by a holder of the layer (W). It is on that
    layer's line, and is heard for every layer, held or not, when the named
    act is on G's line (F). The layer's point becomes that point if it is
    newer (F). No other act moves a point (W: an act could carry its own).

Those who answer for G are the persons and agents that are here and may
change a thing of it (F). For any other layer: its holders, and the agents
they made answer (W). What the software decides by in G judges an act on
G's line by what G says now, and an act on any other line by what G said at
that line's point (F). One such thing is enough: a bound on what one act may
say (W). Every entry is heard, so no first act is judged by G at all (W).

Three corners that the sentences force on it. A person who may start a
layer that nobody holds has every deed there beforehand, and may lend it (F:
`CanLend` is said of every "may"). A person who is not here may already see
G, so her lend of that is heard (F). The own layer of an agent, a run, the
software's name or whoever deploys is never started (F).

**The walks on it.** Each step is one of the acts above. W3's refused act is
the first holder setting the number to 1; W8's layer beside G is a further
layer; W9 needs a second design that hears one more act.

## The two lists

**Theirs.** What a layer's holders choose on this design. `TheirsToSet` asks
that one party that answers can set a thing alone; no forced choice is of
that kind, so its list is empty here and `LayersToSet` carries the first
row (X114). Rows 2 to 4 are already said by sentences of `Holds`.

| The question | Kept at | Range | First value | Who can set it | Forced? |
|---|---|---|---|---|---|
| 1. The number | the layer's number | 2 and more | 2 | as many holders as the number now, or all when fewer | Forced to be the layer's (S44@2); raising it takes as many as lowering |
| 2. What the layer rests on, in order | its own state | any layers | G | one holder, or under her lend | Forced that it can be chosen (S1@1, S36@1) |
| 3. Follows or stays, for G | its own state | follows; stays where G's line now ends | follows | one holder, or under her lend | Forced (S75@1). An earlier point, and "all holders together": the mend may fix both as no |
| 4. Who answers besides its holders | its own state | agents of a holder | none | a holder | Forced that an agent can (S22@1) |
| 5. What was given from a "may" that ends | the rules | falls; the holders take it over | falls | nobody | One of the two is forced (X108); the mend may fix which |
| 6. What she keeps when her seeing ends | the rules | nothing; what the layer said then | nothing | nobody | Not forced; the mend may fix it |
| 7. What one newly let in reads of before | the rules | from then on; all | from then on | nobody | Not forced; with no staying at earlier points there is nothing to choose yet |
| 8. Who ends what a non-holder may | the rules | one holder or its giver; the number | one holder or its giver | nobody | Not forced; the mend may fix it |
| 9. Letting a holder in | the rules | takes the number | | nobody | Forced as formed (X103): not a setting |

Who may see, change and give each thing is not on the list: it is the "may"s
themselves, set by those who may give (S8@2).

**What must never be, and what only the outside sends.** `TightWall` takes
sentences of the kind "never". On this design they are the denials of the
"always" sentences of `Holds`: two hold a layer whose number is below 2;
nobody inside holds G; a thing of G that
nobody inside may change; a holder who is not a person; a holder who may not
do some deed in her layer; a "may" that does not tie back to a person; a
party that is here and may not see a thing of G; a party shown an act that
is not hers to see; one who answers for a layer and may not see it; one who
answers for G and does not maintain it, or the other way round; the
software's name answering, holding, or alone in a "may"; a read at a thing
the software decides by that is not what G says now; a read that is not
nearest first where its holders may see; a point of a line that no longer
says what it said.

**This design keeps no act outside.** Every act of its kind can be sent from
inside and is judged. The outside does two things that are not acts: it
brings the first start, and it deploys. So on this design the second half of
`TightWall` is empty, and what the outside does is held by other sentences:
the first start by the "always" sentences at the first state, a deploy by
`Deploy`. For a mend that does keep acts outside, each kind with the "never"
that needs it there:

| A kind of act kept outside | The "never" that needs it there |
|---|---|
| ends the holding of the last holder of G, or of all of them | nobody inside holds G (S69@1, S50@2) |
| makes an agent, a run or a name hold a layer | a holder who is not a person (S32@1) |
| gives a "may" that comes from nobody who has it | a "may" that does not tie back to a person (S30@1) |
| makes a party hold a layer that has holders, with no act of theirs | none of the kind "never": it breaks S29@1 and S73@1, which are "each act" and "never alone" (X115) |
| is sent under the software's name | none: it can be sent from inside and refused (X115) |
| is a reply from whoever answers for K | none: it is a message, not a deploy (X115) |
| changes what K says | none in these questions: what K says is not tied to how acts are judged; the tie is the deploy |

## What can be proved for all histories, and what only searched

**By an invariant, one act at a time** (the sentences of the kinds "each act"
and "always"): the record and the step, the two guards, holders are persons,
ties back, nothing comes along, lent never ends its source, someone inside
holds and may, the reads, the software's name, and the road's "each act"
sentences. About thirty. `ClosedOnlyOnPurpose` belongs here once item 6 is
the invariant: an open layer has a holder inside, who can change it.

**By a witness and an invariant** (the "can always alone" sentences, about
twenty): each needs one short history that the named parties can send, and
the fact that its acts are always heard, which is an invariant. They are
proved for all histories, not searched, when the witness has a fixed shape.

**The sentences on voices** (`EndedOnlyByTheNumber`, `LetInOnlyByTheNumber`,
`NumberLoweredOnlyByTheNumber`, `ClosedOnlyByTheNumber`, `NumberAtLeastTwo`)
are of the kind "each act" and "always": one act at a time, with the layer's
line in view. The design shows that the act which does the deed finds the
voices on the line. `OneAloneCannot` needs no proof for a design: it is
proved once, for every design that holds those sentences and keeps every
act, by carrying along the history that the other still holds the layer, the
number is at least 2, nobody was let in, and no holder but the first has
said anything (`one_alone_cannot`, in Lean). An earlier version of this page
said "never alone" could be proved from every state by a stronger claim; it
cannot, for a design that gathers voices over several acts (X117).

**By a check on each pair of acts** (`SameInAnyOrder`, `NothingByName`): two
acts of different layers give the same state in either order; the step
compares party ids only for being the same. Tedious and finite in kind.

**The four sentences of forced 19.** `PointNeverGoesBack` is one act at a
time; `CanAlwaysBringUp` and `DecidesAtThePoint` are witnesses of one and of
a few acts; `JudgedAtItsPoint` is proved by showing that the verdict is
computed from the layer's own state, the named acts, and what G said at the
point, and from nothing else.

**By three local checks** (`NothingExposed`): a relation "looks alike to her"
that every act keeps. It is the longest proof here. What makes it hard is the
number of ways to find out: reads through what she rests on, what she is
shown, and the verdicts on her own acts each have to be closed.

**Searched in a small world, and why that falls short.**

- A search can break any sentence with a short history and can prove none.
- "Can always" is of the form "after every history there is a history". A
  search has to reach every state before it can say yes, so its yes is only
  for the world it closed. With any number of parties and layers there is no
  general method (the map, group C).
- `CanMakeALayer` is false in every finite world, and `CanAddToOwn` runs out
  of silent things: both are proved, or checked only up to the world's edge.
- The number needs at least three holders to show anything, and X103 needs a
  fourth party: a world of two persons finds none of it.
- `NothingExposed` and `SameInAnyOrder` range over pairs of histories: the
  search space is the square of the other one.

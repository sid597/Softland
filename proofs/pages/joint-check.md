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
   until its own line names a newer one (X104). The theory holds S25 for
   reads and has no sentence for verdicts.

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
   keep both: every layer that is begun and not closed has, at every state, a
   holder who is someone inside, and an act that would leave it with none is
   refused. This is S50 said of every layer.
7. The number is at least 2 wherever two hold a layer. Ending a holder,
   letting one in and lowering the number each take as many holders as the
   number, or all of them when they are fewer. Closing takes at least that
   many: the forms do not force "all", since as many as the number could end
   the rest and then close. So a deed over the layer itself is done in parts:
   one holder proposes, others join, and the act that brings the count up
   takes effect (`OneAloneCannot`, `FewerCannotEnd`, `EnoughCanEnd`,
   `HoldersCanClose`).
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

## Where the theory leaves a real "or"

| The "or" | What a person can do under one and not the other | Whose |
|---|---|---|
| A. Which "now" of G judges an act of another layer: the point its line names, or one order for all (X104) | Under the first, go on acting under an old sign-in way or limit until her line is brought up. Under the second, not; the price is an order between G and every line | One answer for all of Softland |
| B. Letting a holder in: takes the number, or one holder (X103) | Under the second, one holder and a newcomer of her choice can end a third holder | As formed, one answer (the strict one). It can be the layer's setting if S44's form is weakened |
| C. The number above 2, and who sets it | With 2, any two end a third. With "all the others", nobody is ended unless everyone else agrees | The layer's, default 2 (S40) |
| D. When a "may" ends: what was given from it falls, or the holders take it over (X108) | Under the second, a party keeps what a removed holder gave her | The layer's, default falls |
| E. After her seeing ends: she keeps nothing, or what the layer said at that point (X107) | Under the second, go on reading the old content | The layer that is read, default nothing |
| F. One newly let in reads from now on, or all that was (X107) | Under the second, read what was said before she came | The one who lets her in, default from now |
| G. Staying: only where G's line now ends, or at any earlier point; by one holder or by all (X111) | Go back to an older G; one of several holders moving the layer | The layer's |
| H. Ending what a party who does not hold the layer may: one holder, or the number | Under the first, one holder can stop a maintainer of a part | The layer's, default one |
| I. Who sends an entry: the person, or the software's name | Nothing a person can tell; it decides whether the name ever sends from inside | One answer for all |

## Pairs and triples that pull, and when all hold

| Forms | They all hold exactly when |
|---|---|
| S44@2 · S73@1 · S72@1 | the number is at least 2 where two hold; S44's first sentence then speaks from three holders on (X102) |
| S44@2 · S50@2 · S69@1 | an end is refused if it would leave no holder who is someone inside; those who end another remain |
| S44@2 · S74@1 | no holder has, in the layer, a "may" lent from another holder; a lent "may" is never a voice |
| S72@1 · S12@1 · S26@2 · S36@1 · S1@1 | each "can always" about her own layer is said while it is not closed (X106) |
| S25@2 · F4@1 · S70@1 | the verdict half of S25 is left out, or one of the two ways of A is taken (X104) |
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
  Whether it is closed (F). The motions of its holders that are open, each
  with who has joined (W: any way of counting voices).
- Who is here (F).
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
4. *Propose* and *join* a deed over the layer itself: let a holder in, end a
   holder, set the number, close. It takes effect at the act that brings the
   joined holders to the number, or to all of them when they are fewer;
   ending a holder counts only the others (F). Closing takes all (W: at
   least the number). The number cannot be set below 2 (F).
5. *Leave*, a holder ending her own holding: refused if no other holder who
   is someone inside remains (F).
6. *Make a layer* that is not begun: by any person who is here; she holds it
   alone and it follows G (F that she can; W the default).
7. *Rest on* a layer, following or staying at the point where its line now
   ends, and *stop resting*: by a holder of the resting layer or under her
   lend; always heard (F). A read takes from the layer beneath only what the
   holders of the reading layer may see (F), and nothing once that has ended
   (W: E).
8. *Ask* a layer: on the asker's line, always heard, shown to those who
   answer for it (F). *Reply* in one of three kinds, by one who answers,
   naming the ask (F); "needs code" from G names a request already put to K
   (F). An ask passed down names the one above and is refused if it would
   come back (F).
9. *Close*, as a motion of all holders, for a layer other than G and K: after
   it nobody holds it or may change or give in it, and seeing stays as it was
   (F).

Those who answer for G are the persons and agents that are here and may
change a thing of it (F). For any other layer: its holders, and the agents
they made answer (W). What the software decides by in G judges acts on G's
own line only (W: this is where A is not yet chosen).

**The walks on it.** Each step is one of the acts above. W3's refused act is
the first holder setting the number to 1; W8's layer beside G is a further
layer; W9 needs a second design that hears one more act.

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

**By induction on the history with a stronger claim** (the two "never alone"
sentences, `FewerCannotEnd` and `OneAloneCannot`): the claim to carry is that
at every step the holders among the named parties are fewer than the number.

**By a check on each pair of acts** (`SameInAnyOrder`, `NothingByName`): two
acts of different layers give the same state in either order; the step
compares party ids only for being the same. Tedious and finite in kind.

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

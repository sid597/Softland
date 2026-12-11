# Joint check on M1 d4 — every sentence held to the design, by argument

RUN 2, 11 December 2026, by the maths side (brief
[t2](briefs/run-2/t2-mends-after-m1.md)). An argument, sentence by sentence,
not a Lean proof. It holds M1 d4, as [m1.md](m1.md) says it, to each field of
`Holds` and `Deploy` in `Softland/Theory.lean` as that file stands after the
five mends of this brief (X125 to X129). A name in backticks is a definition
there. Findings are in [findings/m1-breaks.md](findings/m1-breaks.md).

**What was read for it.** The page of d4, with its second bullet under "The
acts" as corrected (a closed layer and K are not layers before their start,
and seeing can still be lent there). The theory. The Lean of M1
(`Softland/M1/Basic.lean`) wherever the page can be read two ways: "as built"
below means that reading. I read d3's Lean whole, and of the builder's work
on d4 the rules that the breaks below turn on: how an entry is named, who
answers for G, a give, the end of a "may", and what a given "may" hangs on.
Those last three are in d4 as they were in d3.

**What was run.** No search. The histories that this page leans on were each
run once through the Lean of M1 as the builder had it at 11:45 on 11
December (d4): the three that break a sentence, those of X133, X137 and
X141, and the corners of `CanLend`, `CanBeTriedFirst` and "shown". Each came
out as said here. The builder's own run of that hour
([m1-runs/2026-12-11-m1-d4-all.txt](m1-runs/2026-12-11-m1-d4-all.txt)) found
`LentNeverEndsItsSource` broken too, in five acts.

**Take "holds" as "no fault found in one reading by one session".** The joint
check before this one called a design sound twice when it was not. Three
sentences are found broken here that the search had not reached; there may
be a fourth. "What I am not sure of" is the last section.

## The answer

**On d4, 69 of the 72 sentences of `Holds` stand by argument, and both of
`Deploy`. Three break**, each by a history that no small world of the search
held:

| Sentence | The history, in short | Whose fault | The mend |
|---|---|---|---|
| `TiesBackToAPerson` | The one holder of G was, before she was let in, given the seeing of a thing of G by an agent; the agent sees G, as everyone does, "from G's holders". A circle. 5 acts | the design, as built | A holder has every deed from nobody; a given "may" also falls with its giver's right to give (X139) |
| `LentNeverEndsItsSource` | An agent ends a "may" of its own, and what it gave from it to a party it borrows from falls. 6 acts | the design, as built | Rule 4 counts every "may" that falls, not only the one named (X138) |
| `JudgedAtItsPoint` | Two states with the same lines everywhere, in which a give was heard in one and refused in the other; "end what that give gave" is judged differently. 4 acts | the sentence | Say it of two histories with the same lines, not of two states (X140) |

**Sentences that cannot hold together.** The form of "nothing is exposed",
as X125 proposed to mend it, cannot hold beside the road on any honest
design: a reply that is heard tells the asker that its sender answers.
Mended here (X133). One corner of the road holds together only because a
reply "needs code" may name a request that was refused (X141). Nothing else
was found.

**What I would change in d4** is in section 3: two rules that are wrong as
built (the two above), and nine places where the page is loose and a
sentence leans on one reading. The largest of those: a stay and a bring-up
reach only the first place of the act they name, so `CanAlwaysBringUp` and
`CanStayOrFollow` hold by a witness of two acts, not one (X137).

**For the proofs** (section 4): thirteen invariants of one state, in an
order in which they can be proved, and two relations between two runs.
`NothingExposed` is the hardest, then `SameInAnyOrder`.

## 1. Each sentence on d4

The kinds: **shape** (it is how the step or a rule is written); **invariant**
(a fact about every state reached, named I1 to I15 in section 4); **witness**
(the acts are given); **breaks** (the history is given). G is the common
layer, K the code, p0 the first person.

| # | Sentence | On d4 | By what |
|---|---|---|---|
| 1 | `RecordGrows` | shape | the step puts the act at the end of its own line and touches no other line (I1) |
| 2 | `EveryActKept` | shape | the same |
| 3 | `RefusedChangesNothing` | shape | a refused act changes only its line; every question but the line and "shown" reads the rest; a refused act is not replayed, so no point of a line moves |
| 4 | `ActsChangeOnlyTheirLayer` | invariant | I1. One question about a layer reads another line: who answers for G reads "is here". A person who has anything in G is here already (I12), so her entry changes nothing there |
| 5 | `NamesOnlyEarlier` | shape | every verdict on an act that names an act asks that it is on its line; so for the entry that a give to a person, a let-in and a making name |
| 6 | `SameInAnyOrder` | invariant, **hard** | I14: two acts of different lines commute unless one names the other for the first time |
| 7 | `NothingByName` | shape, **tedious** | the step asks of a party only its kind, whether it is p0 or whoever deploys, and whether two are the same. See "not sure" |
| 8 | `PointsKeep` | invariant | I2: what a layer says is its line replayed |
| 9 | `OwnIsOnesOwn` | shape | proved in `M1/Design.lean` |
| 10 | `OnlyWithStanding` (every layer) | shape | only a heard write changes what a layer says, at the things it names, and it is heard only if its sender may change each |
| 11 | `GivenByAHolder` | invariant | a "may" comes to be by a give, a lend, a let-answer (the sender has the deed), or a let-in taking effect (the sender holds). An entry and a making bring her nothing new: she had every deed by the rule for who may start the layer. Needs I6: a layer never goes back to "nobody holds it" unless it is closed |
| 12 | `HoldingGivenByAHolder` | shape | a holding comes by an entry or a making (nobody held before), or by a let-in voice, sent by a holder |
| 13 | `LayerDeedsAreHolders` | shape | the number: a holder's voice. Resting and staying: a holder, or an agent with a lend from a holder. Entry and making: nobody held before |
| 14 | `TiesBackToAPerson` | **breaks as built** | 5 acts, X139, below. Holds with I8 once the design says two things more |
| 15 | `NothingComesAlong` | invariant | I8, in the form: in a layer that someone holds, every "may" is a holder's, or hangs at some distance on a holder's, or is the seeing of G, which comes from G's holders. Holds also as built (a root here is any holder) |
| 16 | `HoldersArePeople` | invariant | I6 |
| 17 | `HolderMayAll` | shape | |
| 18 | `CanLend` | witness | one lend. Where her "may" is the rule for who may start a layer, she starts it first: her entry; or her entry if she is not here, then its making. A lend is heard from whoever has the deed, here or not (X142) |
| 19 | `AgentCanAnswerFor` | witness | another layer: she holds it (only a holder is a person who answers), and lets the agent answer. G: she lends it the changing of a thing she may change; an agent is here |
| 20 | `LentNeverEndsItsSource` | **breaks as built** | 6 acts, X138, below. Holds if rule 4 counts every "may" that falls with the one it ends: then, by I7, the sender is an agent or a run, which ends no holding |
| 21 | `ThoseWhoMayCan` (G) | witness | one write of one thing. I3: one thing is never over the bound |
| 22 | `SomeoneInsideMay` (G) | invariant | I6: G has a holder, a person who is here |
| 23 | `SomeoneInsideHolds` (G) | invariant | the same |
| 24 | `ContentCanBeAdded` | witness | a holder of G writes it |
| 25 | `CanGive` (G) | witness | one give; none if the other already may. "Is here" means her entry is on her line (I4), so the give that names it is heard |
| 26 | `CanGiveJustThis` (G) | witness | the same give, over that thing only |
| 27 | `EnoughCanEnd` | witness | each of them sends the voice "end her holding". It takes effect at the voice that brings the count of present holders to the number: at the latest the last. A voice sent again counts as before (I9) |
| 28 | `EndedOnlyByTheNumber` | invariant | I9; a close is left out because it leaves the layer closed for good (I11) |
| 29 | `LetInOnlyByTheNumber` | invariant | I9 |
| 30 | `NumberLoweredOnlyByTheNumber` | invariant | I9 |
| 31 | `ClosedOnlyByTheNumber` | invariant | I9, I11 |
| 32 | `NumberAtLeastTwo` | invariant | I6: the number is 2 or more, always |
| 33 | `HoldersCanEnd` | witness | a holder ends each given "may" that covers it. Never refused under rule 4: a holder borrows nothing (I7) |
| 34 | `ClosedOnlyOnPurpose` | invariant, **hard** | I11, in four parts: a closed layer is closed for good; a held one is not; one before its start is not; K and the own layer of a party that is not a person are, from the first start |
| 35 | `HoldersCanClose` | witness | each holder says "close"; then I11 |
| 36 | `CanBeMadeToDecideBy` | witness | two states: p0 sets G's bound to 2, or to 1; a write of two things to G is heard after one and refused after the other. A holder can always change the bound |
| 37 | `DecidedByIsData` | witness | the same holder's write |
| 38 | `DecidedByReachesAll` | shape | a read at the bound is G's word, from every layer |
| 39 | `JudgedAtItsPoint` | **breaks** | 4 acts, X140, below. The sentence, not the design |
| 40 | `PointNeverGoesBack` | invariant | I10: a point moves only by a bring-up on its own layer's line, only forward, and never past the end of G's line |
| 41 | `CanAlwaysBringUp` | witness, **two acts** | she puts an act of her own on G's line that is not yet on it, and brings the layer up to that. One act fails when the newest act of G's line is on it twice (X137). I13 |
| 42 | `DecidesAtThePoint` | witness | the builder's two histories: the bound set to 2 or to 1, an act of G's line, the bound set to 2, a bring-up to that act; a write of two things |
| 43 | `ReadIsNearestFirst` | shape | with I10: no layer is twice in what a layer rests on |
| 44 | `EveryoneMaySeeGround` | shape | |
| 45 | `AnyoneCanRestOnGround` | witness | one act, or none |
| 46 | `EntryFollowsGround` | shape | |
| 47 | `CanStayOrFollow` | witness, **two acts** | a holder puts an act of her own on G's line that is not yet on it and that is refused (a give to herself), and stays at the point after it: the end of G's line, where G said what it says. One act to follow again. I13, I2 |
| 48 | `ReadsMoveOnlyWithWhatSheFollows` | invariant | I1; a point keeps what was said there (I2); a stay is at a point the line has (I10) |
| 49 | `EntryGivesOwnLayer` | invariant | I5: before its start a layer is empty |
| 50 | `CanAlwaysEnter` | witness | her entry |
| 51 | `CanAddToOwn` | witness | one write of one thing (I3, I6) |
| 52 | `CanMakeALayer` | witness | a made layer that no act has touched (I13); its making names her entry, which is on her line (I4) |
| 53 | `CanTakeBackOwn` | witness | one un-say. At the bound there is nothing to take back (I3) |
| 54 | `CanRestOnAnother` | witness | one act of the first party |
| 55 | `CanMoveToGround` | witness | a holder of G writes the value |
| 56 | `CanBeTriedFirst` | witness | the party herself, alone: she makes a layer that no act has touched, says the value there, lets every other holder of her own layer see it, and rests her own layer on it (X142) |
| 57 | `NothingExposed` | invariant, **hardest** | I15: a relation "alike to her outside that layer" that every step keeps |
| 58 | `ShownOnlyIfHers` | shape | the three ways of d4's rule for "shown" are three of the sentence's four |
| 59 | `WhoAnswersSees` | invariant | I12; leans on two things the page does not say (X142) |
| 60 | `GroundAnswerersAreItsMaintainers` | shape | it is the rule |
| 61 | `SoftwareIsOnlyAName` | invariant | nothing is ever given or lent to the software's name: it is not here, and a lend goes to an agent or a run. It sees G, as G's holder does |
| 62 | `GroundChangedAsOneself` | shape | no act from inside is sent under the software's name |
| 63 | `CanAlwaysAsk` | shape | an ask is heard whenever its sender is here |
| 64 | `AskChangesNothing` | shape | |
| 65 | `ReplyNamesItsAsk` | shape | with I12, for a reply on G's line |
| 66 | `CanReplyWhileAnswered` | witness | *there*, *make here*: one reply by whoever answers. *Needs code*: one reply for a layer other than G; for G she passes the ask on to K and replies naming that. In one corner the request is a refused one (X141) |
| 67 | `AskIsShown` | shape | |
| 68 | `AnswerIsShown` | shape | |
| 69 | `CanRaiseOwnAct` | shape | an ask that names an act of hers on the asked layer's line is heard when she is here |
| 70 | `RoadStaysShown` | shape | "shown" is read off the lines and who answers now; a line only grows and keeps that the act was heard (I1) |
| 71 | `NoChainRevisits` | shape | it is the verdict on an ask that passes another on |
| 72 | `NeedsCodeNamesARequest` | shape | |
| D1 | `KeepsOldAnswers` | shape | proved for d3 (`deploy`); the code is read only for the one more kind of act |
| D2 | `TakesNothingFromInside` | shape | the same |

Of the 72: 26 by shape, 20 by an invariant, 23 by a witness, 3 break. Both of
`Deploy` hold by shape.

### The three that break

**14 · `TiesBackToAPerson`, as built. Five acts.** p1 enters. p0 lends agent
a1 the giving of a thing x of G. a1 gives p1 the seeing of x (a1 sees G as
everyone does, and may give there). p0 lets p1 in: one holder, so one act.
p0 leaves. What p0 lent falls. What a1 gave stays, since the Lean hangs a
given "may" on its giver's having the deed, and a1 still sees G. Now p1 alone
holds G and has her seeing of x also from a1; a1, like every party that does
not hold G, has its seeing from G's holders, who are p1. A root is a person
who has the "may" from nobody. There is none: the chain is a circle, for
every party at x. Judged: the design (X139).

**20 · `LentNeverEndsItsSource`, as built. Six acts.** p2 enters. p2 lends a1
the seeing of a thing of G. p0 lends a1 the changing of every thing of G. p0
lends a1 the giving of every thing of G. a1 gives p2 the changing of every
thing. a1 ends its own changing of every thing: heard, because it is its
own. What a1 gave from it falls: p2 no longer may change G. The sender has a
"may" lent from p2, and p2 lost one by the sender's act. The builder's search
found the same fault a shorter way, in five acts: p1 enters; p0 gives a1 the
giving of x; a1 gives it to p1; p1 lends it back to a1; a1 ends what p0 gave
it, and p1's falls with it. Judged: the design, or the reading of rule 4
(X138).

**39 · `JudgedAtItsPoint`. Four acts each.** After "p1 enters; p3 enters; p1
gives p3 the changing of x in her own layer; p1 gives p3 the changing of
every thing of it" and after "p1 enters; p1 gives p3 the changing of x
(refused: p3 has not entered); p3 enters; p1 gives p3 the changing of every
thing": the two states have the same lines everywhere, and agree in all that
`SameButGround` asks (and in G too). "p1 ends p3's changing of x" is heard
after the first and refused after the second. Judged: the sentence (X140).
The proposal, which compiles against the theory as it stands:

```lean
def JudgedAtItsPoint : Prop :=
  ∀ h h', d.m.Inside h → d.m.Inside h' → d.Causal h → d.Causal h' →
    (∀ M, M ≠ d.ground →
      d.record (d.m.run d.m.birth h) M = d.record (d.m.run d.m.birth h') M) →
    ∀ a, d.line a ≠ d.ground →
      d.judgedAt (d.m.run d.m.birth h) a ≤ (d.record (d.m.run d.m.birth h) d.ground).length →
      d.judgedAt (d.m.run d.m.birth h') a ≤ (d.record (d.m.run d.m.birth h') d.ground).length →
      (∀ x, d.saidAt (d.m.run d.m.birth h) d.ground (d.judgedAt (d.m.run d.m.birth h) a) x =
        d.saidAt (d.m.run d.m.birth h') d.ground (d.judgedAt (d.m.run d.m.birth h') a) x) →
      (∀ b, d.names a b → d.line b = d.ground →
        (b ∈ d.record (d.m.run d.m.birth h) d.ground ↔
          b ∈ d.record (d.m.run d.m.birth h') d.ground)) →
      (d.heard (d.m.run d.m.birth h) a ↔ d.heard (d.m.run d.m.birth h') a)
```

On d4 it holds: after two such histories every layer but G has the same
holders, "may"s, voices and resting; only what it says, its point, and the
points at which it stays on G can differ, and no verdict reads those but the
bound at the point, which the sentence asks to be the same.

### Where a witness is longer than the sentence suggests

- **`CanAlwaysBringUp`, `CanStayOrFollow`.** A bring-up and a stay name an
  act, and reach the first place it has on the line. When the newest act of
  G's line is on it twice, no act names the end of the line. Whoever needs
  the end puts an act of her own there first. Any party can: an act on G's
  line is kept, heard or refused. The act has to be one that is not yet on
  the line; there is always one, since there is no end of things (I13). The
  builder's check looks for a witness within two acts of its world, and so
  `CanAlwaysBringUp` stands in the world with a repeated act on G's line. A
  proof that names the newest act would fail there: after "x:=1, y:=1, x:=2,
  y:=2, x:=1" a bring-up that names the newest act moves the point to 2, and
  G's line has 6 acts.
- **`CanLend`.** "May" is also the rule for who may start a layer. So the
  sentence asks that a person can lend every deed in her own layer before
  her entry, and in every made layer that nobody has made. On d4 nothing is
  heard in such a layer but its start, so she starts it and then lends: two
  or three acts.
- **`CanBeTriedFirst`.** A read takes a layer beneath only where every
  holder of the reading layer may see it. A person who let others into her
  own layer has to let each of them see the layer she tries the change in,
  or her own read does not take it.
- **`EnoughCanEnd`.** If the count was reached at an earlier voice, the
  later voices of the witness are refused, since she no longer holds. That
  is fine. If all of them had said it before and the number was lowered
  since, a voice sent again brings the deed about: a deed is looked at only
  at a voice for it.

## 2. Sentences that cannot hold together

"Honest" as the brief says it: a base that can come to three holders, layers
that can be made, asks that are replied to, holders that can be ended.

**After the mends of this brief, no set of sentences was found that cannot
hold together on an honest design.** Before them there was one more than the
three the orchestrator had found, and one corner holds together only in a way
nobody meant. Both are below, then the pulls with the one way in which each
holds.

### "Nothing is exposed" with the road, as the form stood after X125's proposal

- **The sentences.** `NothingExposed` with both ways on causal and the
  verdict rule (X125's proposal); `ReplyNamesItsAsk` (a reply that is heard
  is sent by one who answers for the asked layer); `AnswerIsShown` (the
  asker is shown it); `AgentCanAnswerFor`, or any act of the layer's holders
  that changes who answers (a let-in, an end, a close).
- **The history.** p1 enters and makes a layer. p2 enters and asks it. One
  way on: p1 lets agent a1 answer for it; a1 replies. The other: a1 replies,
  and that is all. In the first the reply is heard and p2 is shown it. In
  the second it is refused. p2 may do nothing in the layer along either. The
  two differ only in "p1 lets a1 answer", an act on that layer's line, not
  an ask, not a reply, naming no act of p2's.
- **What it forces.** p2 has to be shown the refused reply too. A design can
  do that: `ShownOnlyIfHers` lets her be shown what names an act of hers.
  It is a design in which anyone can put a "reply" before her, and she
  cannot tell it from one by a party that answers. No honest design does it,
  and d4 does not.
- **Which I would mend, and did.** The form of S34, not the road. A reply
  that is heard tells the asker that its sender answers; an ask that is
  heard tells those who answer that its sender is here. Those are told, by
  an act someone chose to send. `CannotTell` now compares two ways on that
  tell her alike (X133). What it still catches, and what it gives up, are in
  the finding.

### "Needs code", once an ask has been through the code

- **The sentences.** `CanReplyWhileAnswered` (to every ask on the record,
  those who answer for G can come to where "needs code" would be heard);
  `NeedsCodeNamesARequest` (that reply names an ask put to K that is on its
  line and names the ask replied to); `NoChainRevisits` (an ask that passes
  another on is not put to a layer the chain has been through).
- **The history.** u asks K. u' passes that ask on to G. A party that
  answers for G wants to reply "needs code". The request it must name is an
  ask to K that names an ask whose chain has been through K: by the third
  sentence that request is refused, in every design.
- **How they hold all the same.** The second sentence asks that the request
  is on its line, not that it was heard. So the reply names a request that
  was refused, and that whoever answers for K was never shown. d4 does
  exactly this.
- **Which I would mend.** Not the design. Either sentence two lets the reply
  name the request to K that is already in the chain, or sentence one leaves
  out an ask that has been through K. And d4 could refuse to pass an ask
  from K to G: the road goes down (X141).

### A sentence over two states that the questions do not pin down

`JudgedAtItsPoint` is not a pair that pulls; it fails alone, on d4 and on any
design in which a verdict reads something of its own layer that the listed
answers do not hold. A design could dodge it by letting every verdict read
only what those answers hold; for M1 that is an end of a "may" that is blind
to what was given. The sentence was not meant to ask that. I would mend the
sentence (X140, and the Lean in section 1).

### The pulls, and the one way each holds

| Forms | They all hold exactly when |
|---|---|
| S34@2 · S50@2 · S44@2 · S69@1 | the two ways on are histories in which no act names an act that was never sent; so a let-in names her entry, and that a person has entered is known to whoever may name it (X125, X132) |
| S34@2 · S52@2 · S56@1 · S22@1 | "cannot tell" leaves out what the layer's own line tells: which asks and replies were heard (X133) |
| S34@2 · F4@1 · S75@1 | the verdict on an act of hers that names an act she was never shown is not counted; in the store an act can be named only by one who was shown it (X130) |
| S23@1 · S51@1 · S44@2 · S71@1 | who is shown an ask follows who answers now; "never lost" is to the asker and to whoever answers, not to one who answered once (X126, X136) |
| S75@1 · S25@2 · F4@1 · S33@1 | a stay and a bring-up name an act and reach its first place; the end of a line is reached by an act of one's own put there first; "stay" asks for what G said, not for a number (X127, X137) |
| S74@1 · S28@1 · S30@1 | an end is refused when anything that falls with it belongs to a party the sender borrows from (X138) |
| S30@1 · S1@1 · S28@1 | a holder has every deed from nobody: what she was given in the layer ends when she is let in; or a given "may" also falls with its giver's right to give (X139) |
| S12@1 · S25@2 | "anything" leaves out the things that the software decides by in G (X128, X135) |
| S52@2 · S53@1 · S19@1 | "needs code" may name a request that was refused, or the one already in the chain (X141) |
| S25@2 · S34@2 | a bring-up is heard for every layer, held or not, and by its sender's word alone: forced, as the first joint check says (19) |
| S33@1 · S53@1 | an ask is not on the line of the layer it is put to: if it were, raising it would be an ask put to the layer its own chain has been to |

The last row is new here and costs nothing: every design so far puts an ask
on its sender's own line.

## 3. Where d4 is wrong or loose

**Wrong: a sentence breaks as built, and the page can be read so.**

1. **Rule 4, the end of a "may" (X138).** Say: "refused when the sender has,
   in that layer, anything lent at any distance from a party whose 'may' the
   act would end, the one it names or one that falls with it".
2. **Rules 3 and 5, what a "may" hangs on (X139).** Say: (a) what a person
   was given in a layer ends in the act that lets her in as a holder; what
   she gave from it falls with it, or hangs on her holding from then on (a
   choice that the sentences leave open; M1's way everywhere else is
   "falls"). (b) A "may" that was given, not lent, hangs on its giver having
   the deed and on her right to give, and falls when either ends.

**Loose: the sentences hold, by a reading the page does not fix.**

3. **A stay or a bring-up when an act is on a line twice (X137).** Say that
   whoever needs the end of a line puts an act of her own there first. Or
   change the model, as the store is: each act has an id of its own, and a
   second sending of an act that is on its line is refused. I would take the
   second when M1 is next rebuilt: it removes the rule of the first place,
   the two-act witnesses, and X127 itself. It costs an id in every act and
   one more reason to refuse.
4. **The first person's entry (X134).** The builder names the first start's
   act. With `Causal` as mended that holds. Simpler: she is here from the
   first start as an agent is, and nothing is named for her.
5. **Shown (X136).** The page: every ask on its line that was put to a layer
   she answers for. The builder's brief: an ask that was heard. Keep the
   page's, since a reply to a refused ask is heard.
6. **K (X142).** Who may see it, and whence. Built: everyone, from the first
   person. The page should say it or say otherwise.
7. **An agent that answers (X142).** It answers while the seeing lent with
   it lives. After a close: say whether it still answers. Either holds.
8. **A lender who is not here (X142).** A lend is heard from whoever has the
   deed. `CanLend` asks it of a person who has not entered and sees G.
9. **A voice of one who no longer holds.** The page: "a voice counts once".
   The builder: it stays open and counts again if she is let in again. The
   sentences hold both ways (a voice counts when its sender holds the layer
   at the act that does the deed). For packet B it is way 10. I would let a
   voice fall with its sender's holding.
10. **Passing an ask from K to G (X141).** Say whether it is heard.
11. **The end of a "may" names its giver and its exact reach.** That is what
    `JudgedAtItsPoint` broke on. I would mend the sentence (X140). If the
    orchestrator keeps the sentence, the design's way out is "end every
    'may' of that party over that deed and thing, whoever gave it", which
    takes a choice from the one who ends.

## 4. The map for the proofs

### The invariants, in an order in which each can be proved

Each is said of every state that a history from inside reaches, unless it
says "one step". "As mended" marks what needs a change of section 3.

- **I1 · The frame (one step).** A step with act a leaves the whole state of
  every layer other than the one a is on as it was, and leaves who is here
  as it was, except that a heard entry adds its sender. It puts a, with its
  verdict, at the end of its own line, and adds nothing else to any line.
  If a is refused, nothing but that line changes.
- **I2 · What a layer says is its line replayed.** For every layer, what it
  says is the replay of the heard writes of its line (for G, from the first
  start's act), and what it said at point n is the replay of the first n
  acts.
- **I3 · The bound.** No layer but G says anything at the bound. At every
  point of G's line from 1 on, G said a value of 1 or more there.
- **I4 · Here.** A person other than p0 is here exactly when her entry is on
  her own line. p0 is here, and the first start's act is the first act of
  G's line. Every agent and every run is here. No party of another kind is.
- **I5 · Before its start a layer is empty.** If nobody holds a layer, it is
  not closed and it is not K, then nothing was given or lent in it, it has
  no open voice, no agent answers for it, it rests on nothing and says
  nothing.
- **I6 · Holders.** Every holder of every layer is a person who is here. No
  party is twice among a layer's holders. Every layer's number is 2 or more.
  G has a holder and is not closed. K has no holder and is not closed. A
  closed layer has no holder, no open voice, and no "may" but seeing. And
  one step: if a layer has a holder before a step and none after, it is
  closed after.
- **I7 · Persons borrow nothing.** Every "may" that was lent is an agent's
  or a run's. So no holder has, in any layer, a "may" lent from anyone.
- **I8 · A given or lent "may" hangs on something that is still there (as
  mended, X139).** For each "may" given or lent to q by r in a layer L, for
  a deed over a reach (one thing, or every thing): q is not r; q does not
  hold L; r has that deed over that reach now, as a holder of L, or by a
  rule that does not end (the seeing of G, of K, or of a closed layer she
  held), or by a "may" given or lent to r in L by an earlier act of L's
  line that is still there; and if it was given, r may give over that reach
  now, in one of the same ways. As built, the clauses "q does not hold L"
  and "r may give" are false (X139).
- **I9 · Voices.** Every open voice of a layer is of a party who sent, on
  that layer's line, an act that says it and was heard. And one step: a
  holding ends only by its holder's own leave, by a close with an open
  voice of every holder, or at a voice "end her holding" with open voices
  of as many other holders as the number. A holding begins only by an entry
  or a making in a layer that nobody held, or at a voice "let her in" with
  open voices of as many holders as the number, or of all when they are
  fewer. The number changes only at a voice "set the number" with the same
  count.
- **I10 · Points.** For every layer, 1 ≤ its point ≤ the length of G's line.
  Where a layer stays at point n of a layer it rests on, 1 ≤ n ≤ the length
  of that layer's line. No layer is twice in what a layer rests on. And one
  step: a point changes only by a heard bring-up on its own layer's line,
  and only upward.
- **I11 · Closed is for good.** From a state in which a layer is closed, no
  history from inside changes what it says, gives anyone the changing or
  the giving of a thing of it, or gives it a holder. With it: a layer that
  has a holder is not closed for good (its holder can say one more thing:
  I3, I6); a person's own layer before her entry and a made layer before
  its making are not (she can enter; p0 can make it: I4); K and the own
  layer of a party that is not a person are, at every state.
- **I12 · Who answers.** A person who holds G or was given anything in G is
  here (I6, I8, I4): so "answers for G" as the verdict on a reply reads it
  is "answers for G" as the page says it. An agent answers for a layer
  other than G and K only while it has the seeing of every thing of it,
  lent in the act that let it answer.
- **I13 · There is always a fresh one.** At every state there is a made
  layer whose line is empty and that nobody holds. For every layer, and
  every party that can send from inside, there is an act of that party on
  that layer's line that is not on it and that is refused at every state (a
  give to herself over a thing that no act on the line names).
- **I14 · Two acts of different lines commute.** For every state s, reached
  or not, and acts a and b on different lines: if a is not named by b or is
  on its line in s, and b is not named by a or is on its line in s, then a
  after b and b after a lead to the same state. With it: two histories from
  one state, each with every act after the acts it names or with those on
  their lines in that state, that leave every line the same, lead to the
  same state.
- **I15 · Alike to her outside a layer.** For a party p and a layer L, call
  two states alike when every layer other than L has the same state in
  both, but for the points at which other layers stay on L; and the same
  parties are here, but for the person whose own layer is L. Two kinds of
  step keep alike states alike: the same act on both sides, when each act
  it names is on its line on both (the causal ways on give that); and any
  act on L's line, on one side or on both. And where p may do nothing in L
  in two alike states, she finds out the same in both, apart from which
  acts of L's line she is shown; those agree too when the acts that the
  line tells her were heard alike.

I1 to I7 are each one induction over a history with a case for each kind of
act, and most cases are I1. I8 needs I4, I6 and I7, and that what hangs on an
ended "may" falls in the same act. I9 and I10 are local to one layer. I11
needs I3, I5, I6 and I8. I12 needs I4, I6 and I8. I13 is about lists. I14
and I15 are relations between two runs and come last.

### Which sentence needs which

Not listed: the sentences marked "shape" in section 1, which need I1 at
most.

| Sentences | Invariants |
|---|---|
| `ActsChangeOnlyTheirLayer` | I1, I12 |
| `PointsKeep`, `ReadsMoveOnlyWithWhatSheFollows` | I1, I2, I10 |
| `GivenByAHolder` | I1, I5, I6 |
| `HoldersArePeople`, `NumberAtLeastTwo`, `SomeoneInsideHolds`, `SomeoneInsideMay` | I4, I6 |
| `TiesBackToAPerson` | I5, I6, I7, I8 (as mended) |
| `NothingComesAlong` | I6, I8 |
| `LentNeverEndsItsSource` | I1, I7, and rule 4 as mended (X138) |
| `SoftwareIsOnlyAName` | I4, I6, I7, I8 |
| the five on voices (27 to 31), `HoldingGivenByAHolder`, `LayerDeedsAreHolders` | I6, I9; 28 and 31 also I11 |
| `ClosedOnlyOnPurpose`, `HoldersCanClose` | I11 |
| `PointNeverGoesBack` | I10 |
| `EntryGivesOwnLayer` | I4, I5 |
| `WhoAnswersSees`, `ReplyNamesItsAsk` | I12 |
| every witness of one write (21, 24, 36, 37, 51, 53, 55) | I3, I6 |
| `CanGive`, `CanGiveJustThis`, `CanLend`, `CanMakeALayer` | I4; `CanLend` and `CanMakeALayer` also I5, I13 |
| `HoldersCanEnd` | I7, I8 |
| `CanAlwaysBringUp`, `CanStayOrFollow` | I2, I10, I13 |
| `CanBeTriedFirst` | I3, I4, I6, I13 |
| `SameInAnyOrder` | I14 |
| `JudgedAtItsPoint`, once mended (X140) | I14, I3 |
| `NothingExposed` | I15, with I1, I4, I6, I8, I12 |
| `NothingByName` | none of these: the renaming commutes with the step |

### The hard ones, and why

1. **`NothingExposed`.** It is about two runs. The relation of I15 has to be
   kept by five kinds of step: an act on another line that both share; an
   act on L's line that both share and that is hers; one that tells her (an
   ask, an act that names an ask of hers), heard alike by the premise; one
   that neither tells her nor is hidden (a reply to another's ask, an act
   that names an act of hers that is not an ask); and a hidden act in one
   run only. Then five ways of finding out have to be closed: her reads
   (the guard "every holder may see" is what closes it, and she is one of
   the holders), what she may see, what she may, what she is shown, and the
   verdict on each kind of act of her own on L's line, where "she may do
   nothing there" has to refuse every kind but a bring-up (and, where L is
   her own layer, an ask and her entry, which read only her own line). The
   premise
   holds along the whole way, not only at its end, and the proof uses that:
   a give to her on L's line ends the comparison at that point.
2. **`SameInAnyOrder`.** The commuting of two steps (I14) is a case for each
   pair of kinds of act, about twenty by twenty, most of them I1. Then a
   lemma about lists: two histories with the same lines are reached from
   each other by exchanging neighbours of different lines. An act can be in
   a history twice, so "the acts it names are earlier" has to be said for
   a start state, not only for the first start.
3. **`ClosedOnlyOnPurpose`.** "Closed for good" speaks of every later
   state. It needs I11 in all four parts, and the fourth (K and the own
   layers of agents, runs, the software's name and whoever deploys are
   closed for good from the first start) is easy to forget: without it the
   sentence asks when they "became" so.
4. **`TiesBackToAPerson`.** `TiesTo` is the smallest set, so the proof is an
   induction: on the place, on the layer's line, of the act that gave the
   "may". It goes through only with I8 as mended. With a holder who keeps
   what she was given it needs a second induction over when each holder was
   let in.
5. **The witnesses that need a fresh one** (`CanMakeALayer`,
   `CanStayOrFollow`, `CanAlwaysBringUp`, `CanBeTriedFirst`). Each needs "a
   layer, or an act, that is not in this finite list", over types that have
   no end. It is one small lemma (I13), and the search cannot stand in for
   it: every world of the search is finite.
6. **The five on voices.** Each asks for a list of different parties as long
   as the number. The step has that list (the holders with an open voice);
   the proof has to show that it has no repeats (I6) and that each member
   said it by an act on the line (I9).
7. **`NothingByName`.** See "not sure".

## What I am not sure of

- **`NothingExposed` on d4.** Argued through the five kinds of step and the
  five ways of finding out, on the page's rules. I went through every kind
  of act of hers on L's line once. It is the place where a fourth break
  would most likely be.
- **`NothingByName`.** The sentence asks that the renaming of states
  commutes with the step on *every* state, also one that no history
  reaches. M1's state keeps sorted lists, so the renaming has to sort
  again, and on a state whose lists are not sorted the two sides may differ
  as lists while holding the same. I did not settle whether it goes through
  without a lemma on a normal form. If it does not, the fault is the
  sentence's (it could be said of states reached), not M1's.
- **`SameInAnyOrder` with an act twice in a history.** The lemma on lists is
  standard when every act is there once. I argued it with repeats and
  believe it; it is not checked.
- **`TiesBackToAPerson` with only half of X139's change** (a given "may"
  also hangs on the right to give, and a holder keeps what she was given).
  I gave an argument that it holds; it is the longer induction of point 4,
  and I am less sure of it than of the other half.
- **What the builder's d4 does after 11:45.** On its Lean of that hour a
  "may" given to one who is later let in is kept, and the end of a "may"
  looks only at the party it names: both were run. If the builder has
  changed either since, the two breaks that are the design's go with it.
  The rest of d4's Lean I did not read; the page is what was held.
- **The sentences I called plain.** Most of the 74 got one line. I looked
  at each for the corners that broke things before: a party that is not
  here, an agent, the software's name, a layer before its start, a closed
  layer, K, an act twice on a line, a person with other holders in her own
  layer, the bound. I did not find more. That is all "plain" means.

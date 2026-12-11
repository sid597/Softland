# Findings — the breaks the search found on M1, judged

RUN 2, 11 December 2026, by the session that carried the run on from
[run-2-handoff.md](../run-2-handoff.md). The search's output is
[m1-runs/2026-12-11-m1-all.txt](../m1-runs/2026-12-11-m1-all.txt): breaks in
14 sentences on M1 d3. Each break is judged here as one of three things: M1's
design is wrong, the sentence is wrong, or the check is. What was read for
it: the output, the Lean of each broken sentence (`Softland/Theory.lean`),
M1's verdict (`Softland/M1/Basic.lean`, `judge`), and the statement behind
each sentence. A name in backticks is a definition in `Theory.lean`.
Nothing here changes a statement: only Sid's word does.

## One root under ten of the fourteen

M1 d3 lets the verdict on an act look at another layer as it is now: whether
a party has entered (a fact of her own line), who holds the base now, who
answers for the asked layer now, whether the asker sees the asked layer now.
The theory forbids this twice. `SameInAnyOrder` (F4): two histories that
leave every line the same leave every answer the same, so a verdict may lean
on another line only through an act that it names. `NothingExposed` (S34):
what a party finds out, the verdicts on her own acts among it, does not turn
on acts in a layer where she may do nothing.

So the mend is one rule, not ten: **no verdict looks at another layer as it
is now. Where an act leans on another layer's line it names an act of that
line, and is refused unless that act is there.** M1 d4 ([m1.md](../m1.md))
is d3 with that rule carried through.

## Each break

| Sentence | The history, in short | Judged | The mend |
|---|---|---|---|
| `SomeoneInsideHolds`, `SomeoneInsideMay` | The first holder lets in a person who has never entered, then leaves: the base is held by nobody who is here | **Design.** S50 is his, and the history is the lock-out it names | A let-in names her entry: every holder is a person who is here |
| `SameInAnyOrder` (ground), `NothingExposed` (ground, lending, entering, road) | A give is heard only to a party that is here, so the verdict on her give tells her whether another has entered, and the order of two lines matters | **Design** | A give to a person names her entry. An agent or a run does not enter: it is here from the first start |
| `NothingExposed` (resting) | She makes the base stay at the point after another's entry: the verdict tells her whether that entry is there | **Sentence** (X125) | The form counts a verdict on an act that names what is not there; see X125, X130 |
| `ActsChangeOnlyTheirLayer`, `GivenByAHolder`, `SameInAnyOrder` (entering) | Entering changes what she may in every layer that nobody has made, because any person *who is here* may start one | **Design** | Any person may start a made layer; the making names her entry. In a layer that nobody holds, only the act that starts it is heard |
| `TiesBackToAPerson` | A holder gives herself what she holds; two parties give each other the right to give | **Design** | A give or a lend to oneself, or to a party that already has that "may" from nobody, is refused |
| `CanGive`, `CanGiveJustThis` | An agent that holds the right to give cannot give to a person | **Design.** `CanLend` asks that an agent can be lent every deed, the right to give among them, and `CanGive` asks that whoever may give can | Whoever has the deed and may give there can give: a person, an agent or a run |
| `AgentCanAnswerFor` | A person who answers for the base cannot, alone, make an agent answer for it when the agent has not entered | **Design** | As above: an agent does not enter |
| `CanAddToOwn` | She cannot say anything, in her own layer, at the thing that is the bound in the base | **Sentence** (X128) | It should leave out what the software decides by *in the common layer*, as its siblings do. Refusing the write is the honest answer: no read would ever give it |
| `CanRestOnAnother` | A layer cannot rest on itself | **Sentence** (X129) | The two parties differ |
| `CanRaiseOwnAct` | She can raise only an act that was refused, and not to a layer she cannot see | **Design.** S33 is the knock on a door she has no key to: "this user is trying to write this. Does she have an access or not" | An ask can name any act of the asker's that is on the asked layer's line, and is heard whether or not she sees the layer |
| `SameInAnyOrder` (road) | Who is shown an ask is fixed when it is put, so it turns on whether the ask or "let this agent answer" came first | **Design**, and X126 | Who is shown an ask is read off who answers now |
| `JudgedAtItsPoint` (ground, lending) | A bring-up on another layer's line is heard when its sender holds the base *now* | **Design** | Anyone may bring any layer up. It only moves a point forward, to a point the base's line has, which is what S25 wants of every layer |
| `JudgedAtItsPoint` (resting, road) | The same act of the base's line is second on it in one state and third in the other, and the bring-up names act *and place* | **Design** (a thing the builder filled in). The theory's "names" knows acts, not places | A stay and a bring-up name an act; the point is just after that act's first place on the line. See X127 |

Nothing was judged to be the check's fault. The checks that the builder ran
beside the sentences ("the bound left out", "two different parties", "an
agent that is here") stand, which is what marks those three as the
sentence's or the design's.

## What the judging found besides: findings

The search did not find these. They came from asking, of each mend, whether
the sentences can hold it. X125, X126 and X127 are places where sentences of
the theory cannot hold together in any design that S44 leaves honest (a base
that can come to three holders, of whom two end the third).

### X125 · against S34@2 S50@2 S44@2 S69@1 · closed

> Closed, 11 December 2026: the form is mended in `Theory.lean` (`CannotTell`, `SeesSame`, `Causal`), with X133's part. What the mend gives up stays open as X130 and X133.

**As formed, "nothing is exposed" hides that a person has entered, and S50
with S44 needs the base's holders to lean on it.** `CannotTell` takes two
ways on that are the same but for acts on a layer's line that others sent,
and asks that she find out the same after both, the verdict on each act of
her own among it. An entry is such an act: it is on the person's own line,
and nobody else may do anything there. The history: p0 and p3 hold the base;
p2 enters; p0 and p3 let p2 in; p2 and p3 end p0's holding (S44: two can end
the third). Take away p2's entry. If p2 is let in all the same, the base can
be left to holders who are not here (S50 broken: the search's own history).
If she is not, p0 still holds the base, and p0 can tell the two apart by
what she may. No design holds both.

What is wrong is the form, not S34: his words are "what is in a layer", and
that a person has signed in is not in her layer. And the second way on is
not a history that could happen: an act in it names an entry that was never
sent.

- Proposed: the two ways on are both histories in which every act comes
  after the acts it names (`Causal`, as in `SameInAnyOrder`); and the verdict
  on an act of hers counts only where the acts it names are on their lines
  after both ways or after neither (as `JudgedAtItsPoint` already says of
  the base). One ask to the maths side.
- What this gives up is X130.

### X126 · against S23@1 S51@1 S34@2 S44@2 S71@1 · closed

> Closed, 11 December 2026: `RoadStaysShown` is mended in `Theory.lean`. What it no longer promises stays open as X136.

**"What was shown stays shown" and "shown only what is hers" cannot both
hold once someone who answers is ended.** Three hold the base. An ask is put
to the base and is shown to the three (`AskIsShown`). Two end the third's
holding (S44). `RoadStaysShown`: she is still shown the ask.
`ShownOnlyIfHers`: she is shown it only if she sent it, may see the asker's
layer, answers for the base now, or it names an act of hers; none is so
(`GroundAnswerersAreItsMaintainers` says she no longer answers). And with
`SameInAnyOrder`, "stays shown" would have her shown asks that are put after
she was ended. The search did not reach it: no small world has both asks and
the ending of a holder.

- Proposed: who is shown an ask follows who answers now. "Never lost" (S51)
  is then: the asker is always shown her ask and what names it, and whoever
  answers for the layer is shown every ask ever put to it, also one put
  before she came. One who no longer answers is no longer shown them, as she
  keeps nothing else of the layer (way 3 of [m1.md](../m1.md)). One ask to
  the maths side.
- For packet B: whether a removed owner keeps the asks she was shown.

### X127 · against S75@1 F4@1 S49@1 · closed

> Closed, 11 December 2026: `CanStayOrFollow` is mended in `Theory.lean`, and M1 d5 gives each act an id (X137).

**"Stay at the point where the base's line now ends" cannot always be
named.** A stay names an act, and the point is just after it. The same act
can be on a line twice (every act that is sent is kept, a second sending
too). If the newest act of the base's line repeats an older one, the act
names the older point. Naming act and place, as d3 did, breaks
`JudgedAtItsPoint` (the search's history) and, with a repeat, `SameInAnyOrder`
(a stay that names the second place is refused before the repeat and heard
after it, in two histories with the same lines).

- Proposed: `CanStayOrFollow` asks for a point at which the base said what
  it says now, not for the number of that point. One ask to the maths side.
- For the spec: in the store an act has an id of its own and is never on a
  line twice. The model has no ids, so the repeat exists only there.

### X128 · against S12@1 · closed

> Closed, 11 December 2026: `CanAddToOwn` is mended in `Theory.lean`. X135 says what "anything" now leaves out.

**`CanAddToOwn` leaves out nothing.** It leaves out "what the software
decides by" in her own layer, where the software decides by nothing. Its
siblings say "in the common layer". As written it asks that she can say
something, in her own layer, at the thing that is the bound, which no read
would ever give (`DecidedByReachesAll`).

- Proposed: "that the software does not decide by in the common layer".

### X129 · against S36@1 · closed

> Closed, 11 December 2026: `CanRestOnAnother` is mended in `Theory.lean`.

**`CanRestOnAnother` does not ask that the two parties differ.** The blind
reader had flagged it. A layer does not rest on itself.

- Proposed: the two differ.

### X130 · against S34@2 F4@1 · open

**In the model an act can be named by guessing it.** An act is what it says,
so anyone can write down an act she was never shown and name it. A stay on a
layer she cannot see is then a question put to that layer: "is this act on
your line?", answered by the verdict. No rule of a design can close it
without looking at the other layer as it is now (whether she may see it),
which F4 forbids. X125's mend leaves such a verdict out of what "she finds
out" means, which is right only if, in the store, **an act can be named only
by one who was shown it**: its id cannot be guessed.

- For the spec, under "what is assumed": the id of an act is not guessable
  from what it says.
- It also asks: who is shown an entry (X132).

### X131 · against S14@1 S15@1 F4@1 · open

**An ask cannot be refused by whether she sees the layer now.** X120's mend
refused an ask to a layer she neither rests on nor sees. Whether she sees it
now is the other layer's present, and `CanAlwaysAsk` asks that the ask be
heard whenever she does see it. Both hold only if the ask is heard whatever
layer it is put to. It changes nothing there (S54) and is shown to those who
answer.

- M1 d4: an ask is heard when its sender is here. X120's position ("she
  cannot put a need to a layer she cannot see") falls with it.
- For packet B: anyone who is here can put a need to any layer.

### X132 · against S13@2 S28@1 S50@2 · open

**Whoever lets a person in, or gives her something, has to name her
entry.** Nothing can be given to a person before she has entered, and no one
who has not entered holds a layer. So the giver needs to know of her entry.
The model lets her name it freely (X130). In the store she has to have been
shown it. M1 shows an entry to its sender only.

- Waits on him, with X119: who is shown that a person has signed in. The
  holders of the base, everyone, or only those she tells.

## From the maths side, after the mends (brief t2)

X133 to X137 are what the five mends gave up or turned. X138 to X142 came
from holding M1 d4 to every sentence by argument
([joint-check-m1.md](../joint-check-m1.md)); the search had not reached them.
"As built" means the Lean of `Softland/M1/` where the page of d4 can be read
two ways.

### X133 · against S34@2 S52@2 S56@1 S22@1 · open

**What a layer's own line tells her is told, and the form counted it as
found out.** The mend of X125 as proposed (both ways on causal; the verdict
rule) still breaks on d4, and on any design that shows a reply only when it
was heard. p1 enters and makes a layer. p2 enters and asks that layer (every
ask is heard, X131). One way on: p1 lets an agent answer for the layer, and
the agent replies: heard, and p2 is shown the reply. The other: the same
reply without the letting: refused, and p2 is not shown it. The two differ
only in an act on that layer's line that p2 is not to find out about, and p2
tells them apart. Nothing is wrong with the design: a reply that is heard
tells the asker that its sender answers for the layer (`ReplyNamesItsAsk`),
and a design that showed her refused replies too would let anyone put a
"reply" before her. The same with an ask: a person's ask is heard only once
she has entered, so those who answer for the asked layer find out that she
has. On M1 as built for d4 that is a second history: "p1 enters; p1 asks the
base" against "p1 asks the base" alone, where p0 is shown the ask after the
first and not after the second.

- Mended in the theory: the two ways on tell her alike. Each ask on the
  layer's line, and each act on it that names an ask of hers, is heard in
  both or refused in both (`ToldTo`, `ToldAlike`). With the two parts of
  X125's proposal, this is `CannotTell` now.
- What the sentence still forbids, by two histories that it catches. Through
  what depends on what: p2 rests her layer on p1's, which she may not see;
  p1 says a value there, or does not; a design whose read takes what lies
  beneath without asking whether she may see it gives p2 two different
  reads. Across time: p2's seeing of the layer has ended; p1 says a value
  there, or does not; p2 puts an act of her own on that line (refused, and
  kept there) and makes her layer stay at the point after it; a design that
  reads the layer as it said at that point gives her the value in one and
  not in the other.
- What it gives up, beside X130: she finds out one party that answers for a
  layer by being replied to, and those who answer for a layer find out that
  an asker has entered. Both are told by an act that someone chose to send.
- Not taken, and stronger: to ask "heard alike" only of an ask put to a
  layer that she answers for. It holds on d4 too; it would make the sentence
  longer for little.
- For packet B, with X131: anyone can ask any layer, so anyone who is
  replied to learns of one party that it answers for that layer.

### X134 · against F4@1 S49@1 S34@2 M1@d4 · closed

> Closed, 11 December 2026: `Causal` is mended in `Theory.lean`. M1 keeps the first start's act as the first person's entry.

**"Every act comes after the acts it names" did not count what the first
start brought.** `Causal` asked that each named act be earlier *in the
history*. The first start's act is on the base's line and in no history from
inside. M1 d4, as it is being built, takes that act as the first person's
entry. So every history in which she is given something, is let in, or makes
a layer was not causal, and fell outside `SameInAnyOrder` and outside the
mended `CannotTell`.

- Mended in the theory: a named act is earlier in the history, or on its
  line at the first start. `SameInAnyOrder` now covers those histories; on
  d4 it holds of them for the same reason as of the others.
- For M1 d4, either way holds: the first person is here from the first start
  as an agent is, so an act that gives to her, lets her in, or is her making
  of a layer could name nothing.

### X135 · against S12@1 S25@2 S40@1 · open

**What "anything" in "she can add anything to her own layer" leaves out.**
`CanAddToOwn` now leaves out a thing that the software decides by in the
base (no layer covers it, so no read would ever give her word there:
`DecidedByReachesAll`) and, as before, one that it decides by in her own
layer (such a thing has a range: `TheirsToSet`). X128 named only the first.
On M1 the second leaves out nothing; it is kept so that a design with a
setting in a person's own layer is not asked to take any value there.

- For the spec: a write in another layer at a thing that the software
  decides by in the base is refused, not kept as a word that nothing reads.
  If a deploy adds a thing to those the software decides by, what layers
  already say there is covered from then on (S25).

### X136 · against S51@1 S23@1 S21@1 S52@2 · open

**"Never lost", as mended, and what it no longer promises.**
`RoadStaysShown` is now two sentences of the kind "each act". An ask that is
heard is shown, after it and after every later history, to its sender and to
whoever then answers for the layer it was put to. An act that is heard and
names an ask is shown, likewise, to that ask's sender. `AskIsShown` and
`AnswerIsShown` are its first moment and stand as they were;
`ShownOnlyIfHers` stands, and agrees with d4's rule for "shown".

- Given up: one who no longer answers for a layer keeps nothing of the asks
  put to it (way 14 of m1.md; for packet B). A reply stays shown to the
  asker; that it stays shown to anyone else is no longer said. Who may read
  the trail afterwards is still X119.
- The sentence is said of an ask that was *heard* (S51: "once taken"). The
  page of M1 shows those who answer every ask on its line; the builder's
  brief says "an ask that was heard". Both hold the sentence. They differ
  for a refused ask, and `CanReplyWhileAnswered` asks that a reply to every
  ask on the record be heard, a refused one too (X101, third part, still
  open). On M1 as built for d4, a person who has not entered asks the base:
  refused, and not shown to those who answer; a reply to it is heard all the
  same. Position: the page's way, so that whoever can reply to an ask can
  read it.
- `Softland/M0/Design.lean`: the proof `empty_roadStaysShown` went by the
  old shape and no longer compiles. The sentence is still empty on M0. The
  lines that replace it are in the report of brief t2.

### X137 · against S75@1 S25@2 F4@1 M1@d4 · closed

> Closed, 11 December 2026, by M1 d5: each act has an id of its own and a second sending is refused. The orchestrator took the second way offered here. A line can still end with a refused repeat, so `CanStayOrFollow` keeps its mended form.

**A point is named by an act, and with an act twice on a line that reaches
only first places.** X127 is right that the place where the base's line ends
cannot always be named. More is true on d4: what the base says *now* may
have been said at no place that can be named. The base's line: x:=1, y:=1,
x:=2, y:=2, and x:=1 again (the first of these, sent a second time). It now
says x=1 and y=2, and said so after none of the four first places. So "stay
at a point where the base said what it says now" (`CanStayOrFollow` as
mended) is not met by naming an act that is there, and "bring a layer up to
where the base's line now ends" (`CanAlwaysBringUp`, not mended) is not met
by naming the newest act.

- Both sentences hold on d4 all the same, by one more act: whoever is to
  stay or to bring up first puts an act of her own on the base's line that
  is not yet on it (S33 keeps it there, heard or refused) and names that.
  Its first place is the end of the line.
- For M1 d4, loose and not wrong: the page should say so, or the sentences
  will be built and proved with a witness of one act, which fails. Cleaner,
  and as the store is: each act carries an id of its own, and a second
  sending of an act that is on its line is refused (M0 has that third
  verdict, "repeat"). Then every act that was heard has one place, and X127
  with its rule of the first place goes away.

### X138 · against S74@1 M1@d4 · closed

> Closed, 11 December 2026, by M1 d5, rule 4: the second reading.

**An agent can end what it borrows from, by ending a "may" of its own.**
`LentNeverEndsItsSource` breaks on M1 as built, in six acts on the base. p2
enters, and lends agent a1 the seeing of a thing of the base (everyone may
see the base). p0, who holds the base, lends a1 the changing of every thing,
and the giving of every thing. a1 gives p2 the changing of every thing. a1
ends its own changing of every thing: heard, since it is its own; what a1
gave from it falls, and p2 no longer may change the base. The sender has a
"may" lent from p2, and p2 has lost one. The direct way, a1 ending what it
gave p2, is refused as rule 4 says. The builder's search on d4 found the same
fault in five acts (`LentNeverEndsItsSource`, worlds ground, lending and
agentGives): p0 gives a1 the giving of a thing; a1 gives it to p1; p1 lends
it back to a1; a1 ends what p0 gave it, and p1's falls with it.

- Judged: the design, or its building. Rule 4: "refused when the sender has
  anything lent from the party whose 'may' it would end". The Lean reads
  that as the party the act names. Read as "any party whose 'may' the act
  would end, also one that falls with it", the sentence holds.
- Proposed for d4: say the second reading in rule 4. Not taken: to weaken
  the form of S74 to "a 'may' that she does not have from the sender"; his
  words are "nothing that is lent can be used to end what it is lent from",
  and the form was made broad on purpose (every act of such a sender).

### X139 · against S30@1 S1@1 M1@d4 · closed

> Closed, 11 December 2026, by M1 d5, rules 3 and 5: both parts. What she gave from what ends at her let-in hangs on her holding from then on (the orchestrator's choice where the sentences leave it open: making someone a holder should not undo what she lent her agents). Ways 17 and 18 of m1.md, for packet B.

**A holder of the base who was given the seeing of it ties back to no one.**
`TiesBackToAPerson` breaks on M1 as built, in five acts. p1 enters. p0 lends
agent a1 the giving of a thing of the base. a1 gives p1 the seeing of that
thing (a1 sees the base as everyone does, and may give there). p0 lets p1
in, and leaves. What p0 lent falls. What a1 gave p1 stays: the Lean hangs a
given "may" on its giver's having the deed, and a1 still sees the base. Now
p1 alone holds the base, and has her seeing also from a1; a1 has its seeing,
as everyone has, from the base's holders, who are p1. No person has the
seeing of that thing from nobody: the chain is a circle.

- Judged: the design. Two things the page does not say. (1) A "may" that is
  given hangs on two things of its giver: that she has the deed, and that
  she may give. It falls when either ends. (2) One who comes to hold a layer
  has every deed there from nobody, so what she was given there ends in the
  act that lets her in ("there is nothing to give", as rule 3 says of a give
  to a holder).
- Proposed for d4: both. With (2) every holder is a root, and the proof of
  `TiesBackToAPerson` is an induction on the order in which "may"s were
  given, with no case for a holder who was given something. With (1) alone
  it also holds, by a longer argument.

### X140 · against S25@2 S49@1 F4@1 · closed

> Closed, 11 December 2026: `JudgedAtItsPoint` is mended in `Theory.lean` as proposed here, by the orchestrator from the Lean of joint-check-m1.md. M0's and M1's checks of it are brought to it by the builder.

**"The same in every layer but the base" does not fix the verdicts.**
`JudgedAtItsPoint` takes two states that agree, in every layer but the base,
on the lines, what is said, who may what, who holds and answers, the numbers
and the resting, and asks the same verdict on every act of another layer.
Two such states can differ in what those questions do not ask: which "may"s
were given, where two of them cover the same. p1 enters. She gives p3 the
changing of one thing of her own layer, and then the changing of every
thing of it. In one history p3 had entered before both gives. In the other
the first give came before p3's entry and was refused. The lines are the
same, and p3 may change every thing in both. "p1 ends p3's changing of that
one thing" is heard after the first and refused after the second: there is
nothing of that reach to end. The base is the same in both states: the break
has nothing to do with it.

- Judged: the sentence. It fails on any design in which a verdict reads
  something of its own layer that the listed answers do not hold.
- Proposed: say it of two histories, not of two states. Take two histories
  from inside, each with every act after the acts it names, that put the
  same acts in the same order on every line but the base's. For an act of
  another layer: if the base's line has the act's point in both, the base
  said the same there in both, and the acts of the base's line that it names
  are on that line in both or in neither, then it is heard in both or
  refused in both. On d4 this holds: after such histories every layer but
  the base is in the same state, but for what it says and its point, and no
  verdict reads those except the bound at the point.
- Not mended in `Theory.lean`: it is not one of the five. The Lean of the
  proposal is in joint-check-m1.md, and compiles against the theory.
- M1's check of this sentence compares the whole state of every layer but
  the base, which is more than `SameButGround` asks. So it stands in the
  search on d4, and cannot find this break.

### X141 · against S52@2 S53@1 S19@1 S18@1 M1@d5 · open

**"Needs code" can name a request that was refused.** Take an ask that was
put to the code and then passed on to the base. Whoever answers for the base
is to be able to reply "needs code" to it (`CanReplyWhileAnswered`); that
reply has to name an ask put to the code that names the ask replied to
(`NeedsCodeNamesARequest`); and an ask that passes another on is never put
to a layer that the chain has been through (`NoChainRevisits`). So the
request can only be one that was refused. The sentences allow it (the
request has to be on its line, not heard), and so does M1: the three hold
together only in that way.

- Proposed: his, and small. Either a reply "needs code" may name the request
  to the code that is already in the ask's chain, or "can always be given"
  leaves out an ask that has been through the code. And M1 should say
  whether an ask may be passed from the code to the base at all: the road
  goes down the dependency tree (S20).

### X142 · against S16@1 S30@1 S22@1 S46@1 M1@d4 · closed

> Closed, 11 December 2026, by M1 d5, which says each of the five on its page. That `CanBeTriedFirst` does not use the party who may change the base is the sentence's looseness and is kept for packet B's detail.

**What the page of M1 d4 leaves loose, where a sentence leans on it.** None
breaks a sentence as the builder filled it in for d3; each would if it were
filled in the other way.

- Who may see the code layer. `WhoAnswersSees` needs whoever deploys to see
  it, and `TiesBackToAPerson` needs that seeing to come from a person.
  Built: every party sees it, from the first person.
- An agent that was let answer for a layer answers only while the seeing
  lent with it lives (`WhoAnswersSees`). Whether it still answers after the
  layer is closed: either way holds.
- A lend needs nothing of the lender but the deed: a person who has not
  entered can lend an agent the seeing of the base (`CanLend` asks it).
- A read takes a layer beneath only where *every* holder of the reading
  layer may see it. So to try a change first (`CanBeTriedFirst`), a person
  whose own layer has other holders has to let each of them see the layer
  she tries it in. The sentence holds, by more acts than its words suggest.
  Its witness does not use the party who may change the base at all: that
  is a looseness of the sentence, not of M1.
- Shown: an ask that was heard, or every ask on its line (X136).

## The orchestrator's judgment of X133 to X142

11 December 2026. Each was read against the Lean and the design page.

| Finding | Judged | What was done |
|---|---|---|
| X133 | Agreed: the sentence. What an ask or a reply tells, its sender chose to tell | In `Theory.lean` (`ToldAlike`). For packet B with X131 |
| X134 | Agreed: the sentence | In `Theory.lean` (`Causal`) |
| X135 | Agreed | In `Theory.lean` (`CanAddToOwn`). For the spec: such a write is refused, not kept |
| X136 | Agreed, and one step further: an ask that is refused and can still be replied to is an ask that is heard | M1 d5 hears every ask, also from a person who is not here (way 19) |
| X137 | Agreed, the second way: ids | M1 d5. An act's identity and what it says were one thing on d4, and are two in the store |
| X138 | Agreed: the design. The builder's search found it too | M1 d5, rule 4 |
| X139 | Agreed: the design | M1 d5, rules 3 and 5 |
| X140 | Agreed: the sentence. It failed for a reason that has nothing to do with the base | In `Theory.lean` |
| X141 | His, and small: it stays open | Packet B's detail |
| X142 | Agreed: loose, not wrong | M1 d5 says each |

Of X125 to X132, three stay open for him: X130 (an act can be named only by
one who was shown it: for the spec), X131 (anyone can put a need to any
layer) and X132 (who is shown that a person has signed in).


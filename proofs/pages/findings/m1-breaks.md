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

### X125 · against S34@2 S50@2 S44@2 S69@1 · open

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

### X126 · against S23@1 S51@1 S34@2 S44@2 S71@1 · open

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

### X127 · against S75@1 F4@1 S49@1 · open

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

### X128 · against S12@1 · open

**`CanAddToOwn` leaves out nothing.** It leaves out "what the software
decides by" in her own layer, where the software decides by nothing. Its
siblings say "in the common layer". As written it asks that she can say
something, in her own layer, at the thing that is the bound, which no read
would ever give (`DecidedByReachesAll`).

- Proposed: "that the software does not decide by in the common layer".

### X129 · against S36@1 · open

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

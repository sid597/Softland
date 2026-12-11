# 6 — M1 against the theory

RUN 2, 11 December 2026. M1 of [m1.md](m1.md) at **d5** built as a Lean
machine, filled into `Theory.Design`, run on the ten walks, and searched in
small worlds for a history that breaks each sentence of `Theory.lean` as it
now stands. Brief: [briefs/run-2/b4-m1-d5.md](briefs/run-2/b4-m1-d5.md). d4
was built to [briefs/run-2/b3-m1-d4.md](briefs/run-2/b3-m1-d4.md), and d3 to
[briefs/run-2/b2-m1.md](briefs/run-2/b2-m1.md). Their runs are under
[m1-runs/](m1-runs/), and the judgment of what they found is
[findings/m1-breaks.md](findings/m1-breaks.md).

The d5 run is [m1-runs/2026-12-11-m1-d5-all.txt](m1-runs/2026-12-11-m1-d5-all.txt)
(`m1 all`), and `numberDown` was run on its own:
[m1-runs/2026-12-11-m1-d5-numberDown.txt](m1-runs/2026-12-11-m1-d5-numberDown.txt).

## Where the design page and a sentence could not both be met

**On d5 no sentence of `Theory.lean`, as it now stands, breaks in any world.**
The run took 62 minutes. Most of it went to the pair sentences of
`roadHolders`, which compare 117,794,700 verdicts for `JudgedAtItsPoint`
alone.

### What became of d4's break, and of the maths side's two

- `LentNeverEndsItsSource` (X138) stands in every world where its premise is
  met. That includes the two worlds made of its histories. In `lendBack`
  (p0 gives agent0 the giving of x0; agent0 gives it to p1; p1 lends it
  back), agent0's end of its own "may" is refused, because p1's would fall
  with it. In `lendBack6` (the maths side's six acts), agent0's end of its
  own changing is refused, because p2's would fall.
- `TiesBackToAPerson` (X139) stands in every world, `x139` among them: p0
  lent agent0 the giving of x0, agent0 gave p1 the seeing of x0, p0 lets p1
  in and leaves. The let-in ends what p1 was given; p0's leaving drops
  agent0's lend, and with it what agent0 gave.
- `JudgedAtItsPoint` (X140) stands in its form of two histories wherever its
  premise is met. Its old form of two states is kept beside it, and in
  world `x140` it breaks with X140's history. "p1 enters; p3 enters; p1
  gives p3 the changing of x0 of own(p1); p1 gives p3 the changing of every
  thing of it" against "p1 enters; p1 gives p3 the changing of x0 (refused);
  p3 enters; p1 gives p3 the changing of every thing". The two states have
  the same lines and agree in all that the old form asks. "p1 ends p3's
  changing of x0" is heard after the first and refused after the second.
  The sentence's new form leaves that pair out: the second history is not
  causal (its first give names p3's entry, which comes later).
- `NothingExposed` is checked in three forms over the same pairs of ways on.
  Hidden acts can now be taken away at any places: each alone, each two (up
  to four), or all. Results:
  - **As it stands** (with `ToldAlike`): stands or is empty in every world.
  - **X125's form, without `ToldAlike`**: breaks in `x133` with X133's
    history. p1 enters and makes made0; p2 enters and asks it; p1 lets
    agent0 answer; agent0 replies. Against the same without the letting,
    the reply is refused and p2 is not shown it. It breaks the same way in
    `road` and `closing`.
  - **As before X125**: breaks in all 18 worlds.

### Broken in their old forms only (kept beside the sentences)

`CanAddToOwn` and `CanRestOnAnother` break in their old forms in every
world, as on d4. `CanStayOrFollow` breaks in its old form in one world,
`repeatG`. With ids, an act is sent once, so the only act that can stand
twice on a line is a refused repeat, and `repeatG` ends G's line with one.
`RoadStaysShown` breaks in its old form in `roadHolders` and `closing`, as
on d4.

## What M1 is in Lean

| File | What it holds |
|---|---|
| `Softland/M1/Basic.lean` | the sorts, the state, the acts (the twelve kinds of the page, and the deploy's one more), the verdict `judge` (a gate for layers before their start, then `judgeRule`), what a heard act does `effect`, who is shown what `shownTo`, the step, the first start, from inside |
| `Softland/M1/Design.lean` | M1 as a `Theory.Design` for each code; `deploy : Deploy d0 d1` and `ownIsOnesOwn` proved |
| `Softland/M1/Text.lean` | acts and states in words |
| `Softland/M1/Walks.lean` | the ten walks as histories, and a compiled check of each step |
| `Softland/M1/Runs.lean` | `theorem runs : Theory.Runs d0`, by evaluation in the kernel (`decide`); no `native_decide`; axioms `propext` and `Quot.sound` only |
| `Softland/M1/World.lean` | the small worlds, and the acts each sends from a state |
| `Softland/M1/Check.lean` | a check for each sentence of the kinds "each act", "always" and "can always alone", and the search over a world |
| `Softland/M1/Pairs.lean` | the sentences over pairs of histories (`SameInAnyOrder`, `NothingByName`, `NothingExposed`, `JudgedAtItsPoint`), and the witnesses of `DecidesAtThePoint` and `CanBeMadeToDecideBy` |
| `Softland/M1/Main.lean` | the program `m1`: `m1 walks`, `m1 check NAME`, `m1 world WORLD`, `m1 pairs WORLD`, `m1 all` |

`Softland/M1/Scratch.lean` is a builder's scratch file from the first build,
imported by nothing; it is left in place.

**The sorts.** A party is a kind and a number (any number of each kind). A
layer is G, K, the own layer of any party, or a made layer `made n` for any
`n`. A thing is the bound or a plain thing `x n`. A value is a number. Nothing
is finite: a world is a finite list of acts over these.

**The state.** For each layer an act has touched: its line (each act with its
verdict), what it says, its holders, its number, what it rests on in order
(each followed or stayed at a point), its open voices, whether it is closed,
who held it when it was closed, its point of G's line, its "may"s given or
lent (each with whom it came from, whether lent, and what it hangs on), and
the agents let answer for it. And which persons are here. No "shown" is kept
with an act: who is shown it is read off the lines and who answers now.

**The acts.** Enter; write (say, retire, un-say one or more things); give;
lend; end a "may"; a voice (let in, end a holding, set the number); close;
leave; make a layer; rest on, stop resting, stay, follow; ask; ask naming an
act (a raise, or a pass-down); reply (*there*, *make here*, *needs code*);
reply *needs code* from G naming the ask put to K; let an agent answer; bring
up; and the deployed code's one more act. Each names its sender. The first
start's act, by whoever deploys, is on G's line and is never from inside. A
stay and a bring-up name an act and no place. Every act but an entry and the
first start carries an id, its last argument, 0 where none is written.

**What changed in the Lean from d4**, rule by rule of the page:

- *Each act is sent once* (X137). Every constructor of `Act` but `begin` and
  `enter` takes an id as its last argument (`id : Nat := 0`): `Act.ident`
  reads it and `Act.withId` sets it. `judge` refuses an act that is already
  on its line, heard or refused. A refused repeat is kept there and changes
  nothing. `pointOf` is unchanged: the place where an act was first put is
  its one place. Her entry stays `entryOf p`, with no id. `newAct s a` is the
  same act with an id that no act on its line has (`freshId`). Every "can"
  witness of `Check.lean` goes through it, in `canAlone`, and so does every
  one-act probe of a "can" (`CanAlwaysAsk`, `CanRaiseOwnAct`,
  `CanReplyWhileAnswered`). A witness that names one of its own acts builds
  that act with `newAct` first.
- *Rule 4* (X138). An end is refused when the sender has, in that layer,
  something lent at any distance from any party whose "may" the act would
  end. `endVictims` lists those parties: the one it names, and every party
  that loses a given or lent "may" in the fall (`endResult`).
- *What a "may" hangs on* (X139). A grant keeps a list (`hangs`). For a give
  it holds what the giver's deed hangs on and what her right to give there
  hangs on; for a lend, what the lender's deed hangs on. It lives while each
  lives. A let-in (`letInLS`) ends what the person was given in that layer,
  and re-hangs on her holding what she gave or lent from it.
- *Every ask is heard* (X136): `ask` from anyone, a repeat apart. `askAbout`
  no longer asks that the sender be here; it still asks that the act it names
  be on its line and that the chain not come back. *Shown*: an ask on its
  line is shown to whoever answers now for the layer it was put to, heard or
  not.
- *A voice falls with its sender's holding*: an end of her holding and a
  leave drop her open voices (`endHoldingLS`).
- Said on the page with no change in the Lean: who sees K and whence; that
  an agent let answer still answers after a close; that a lend is heard from
  a person who is not here.

**What changed in the Lean from d3** (the d4 build), rule by rule of the page:

- *Here.* `hereB s p` is true for every agent and run; the state keeps which
  persons are here. `enter` is heard only from a person who is not here.
- *Her entry* is `entryOf p`: `enter p`, or for the first person the first
  start's act. A give to a person, a let-in and a making name it
  (`Act.named`), and are refused unless it is on its line.
- *Before its start.* `judge` is a gate and then `judgeRule`: in a person's
  own layer before her entry and a made layer before its making
  (`beforeStartLS`), only the act that starts it is heard, asks and bring-ups
  apart. A closed layer, K, and the own layer of a party that is not a person
  are not such layers (the corrected second bullet under "The acts"): there
  the act's own rule decides, and seeing can still be lent in a closed layer.
  `may` still answers the rule for who may start a layer (`startMayLS`: a
  made layer, any person; her own layer, the person herself); no verdict goes
  by it.
- *Give* by any party that has the deed and may give there; give and lend
  are refused to oneself and to a holder of the layer.
- *Ask*: heard whenever its sender is here. A raise names any act of the
  asker's on the asked layer's line, heard or refused.
- *Shown* (`shownTo`): she sent it; or it is a heard ask put to a layer she
  answers for now; or it was heard and names an ask of hers.
- *Bring up* by anyone, heard for every layer when the named act is on G's
  line. *Stay* and *bring up* name an act; the point is just after its first
  place on the line (`pointOf`).
- `answerersOf` for G lists every party that may change a thing of G and
  answers, agents among them.
- Taken out: the "may" that hung on the right to start a layer
  (`Parent.start`), and the pruning that an entry and a making did.

**The questions of `Design`, as M1 answers them.**

| Question | M1's answer |
|---|---|
| `m` | the machine: `step` of a code, the first start, from inside = every act the code knows sent by a person, an agent or a run |
| `who`, `line`, `names` | read off the act; an act names the acts it carries, and a give to a person, a let-in and a making name her entry |
| `heard` | `judge` |
| `record` | the acts of the layer's line, heard or refused |
| `says`, `saidAt` | the layer's word now; what the heard acts of the first `n` entries of its line made it say |
| `below`, `staysAt` | what it rests on, nearest first; the point it stays at, `none` when it follows (and for a layer it does not rest on) |
| `reads` | at the bound, what G says now; elsewhere the layer's own word, then each layer it rests on as it says now or said at the point, each taken only where every holder of the reading layer may see it |
| `ground`, `code`, `own` | G, K, `own p` for every party |
| `here` | every agent and run; a person once she has entered (the first person from the first start) |
| `may` | holders: every deed; a layer before its start: the rule for who may start it (her own layer: the person herself; a made layer: any person); seeing G and K: every party; seeing a closed layer: whoever held it then; and every "may" given or lent that is still alive (each thing it hangs on lives) |
| `cameFrom`, `lent` | the giver or lender of a "may" given or lent; seeing G: G's holders (for a party that does not hold G); seeing K: the first person (for any other party) |
| `answersFor` | G: a person or an agent that is here and may change a thing of G; K: whoever deploys; any other: its holders and the agents a holder let answer (while the seeing lent with it lives) |
| `asks`, `replies`, `closes`, `voice` | read off the act |
| `shown` | the act is on its line, and she sent it, or it is an ask put to a layer she answers for now, or it was heard and names an ask of hers |
| `decidesBy` | G at the bound, at every state |
| `holds`, `number` | the layer's holders and number |
| `judgedAt` | an act on G's line: where G's line now ends; any other: the point of its layer |

## Filled in

Where the page is silent or loose, the plainest answer that the sentences
allow; each is marked **Filled in** in `Basic.lean`. Items 1, 4 and 17 of the
d3 build were settled by d4, and item 18 by d5. Items 20 to 22 came with d4,
and 23 to 27 with d5.

1. *(d3: a stay and a bring-up named act and place. d4 names an act alone.)*
2. **A write names each thing at most once**; one that names a thing twice is
   refused.
3. **The bound's range** is 1 and up (at 0 no act could say anything, the act
   that changes the bound included). **The bound at the first start** is 2.
4. *(d3: agents and runs passed on only by lending. d4: whoever may give,
   gives.)*
5. **Seeing K**: every party may see K, as G; for any party but the first
   person it comes from the first person. The page gives K's seeing to
   nobody; whoever deploys answers for K, and `WhoAnswersSees` asks that it
   see K; the asks to K need a road.
6. **Whoever deploys** is one party of that kind, `deployer 0`, the one that
   answers for K.
7. **A deed over a layer is looked at only at a voice for it**: lowering the
   number does not by itself finish a motion that now has enough voices; the
   next voice for it does.
8. **A voice to end one's own holding** is heard (she holds the layer) and
   never counts.
9. **A voice is refused** when it lets in a party that is not a person,
   already holds, or has no entry on its line; ends the holding of one who
   does not hold; or sets the number below 2.
10. **What was given or lent from a "may" that ends falls** for every way a
    "may" ends: an end, a holder ended or leaving, a close.
11. **A closed layer cannot be made again.**
12. **Passing an ask down**: anyone may pass down an ask that is on the
    record. d3 also asked that her road to the further layer be open, and d4
    that she be here; d5 hears every ask.
13. **A reply *needs code* to an ask put to a layer other than G** names only
    the ask.
14. **The deployed code's one more act** is heard when its sender may change
    some thing of its layer, and changes nothing but its line.
15. **A give or a lend of a "may" that is already there** adds nothing.
16. **The first person's own layer** is started at the first start, as at an
    entry: she holds it, and it rests on G and follows it.
17. *(d3: who is shown an act was fixed when it was put. d4 reads it off the
    present.)*
18. *(d4: a voice of one who no longer holds stayed open and counted again if
    she was let in again. d5: a voice falls with its sender's holding.)*
19. **An ask to one's own layer** is judged by the same rule as any ask.
20. **How a give, a let-in and a making name her entry**: by whom they are
    for. Her entry is one act that her name fixes (`enter p`, or the first
    start's act for the first person), so the act need not carry it.
21. **The verdict on a reply does not read whether its sender is here**: it
    goes by "may change a thing of G" alone (`answersRule`). That she is here
    follows: every person with a "may" in G is a holder or was given it, and
    both name her entry; every agent is here. `answersFor`, the question of
    `Design`, keeps the page's "is here" (`answersForB`).
22. **A layer before its start** is a person's own layer before her entry or
    a made layer before its making. The own layer of an agent, a run, the
    software's name or whoever deploys is never started and is not one: no
    act there is heard but asks and bring-ups, since nobody may anything
    there.
23. **An act's id** is a number, its last argument, and 0 where a world or a
    walk writes none. A repeat is the same act, id included. It is refused
    whether its first sending was heard or refused.
24. **"A party whose 'may' the act would end"** (rule 4) is every party that
    loses a given or lent "may" in that act: the one it names, and each one
    whose grant falls with it. This holds even if she still has the deed
    from another grant.
25. **What a "may" hangs on**, read off the sender at the act. Her holding,
    if she holds the layer. A rule, if she sees G or K, or saw the layer at
    its close. Otherwise the first grant of hers that covers the deed and the
    reach. A give hangs on that for the deed and that for the right to give;
    the two may be the same.
26. **What she gave from what ends at her let-in** is every grant that hung
    on one of hers there. It hangs on her holding from then on.
27. **Shown to whoever answers**: an ask on its line, heard or refused (on d5
    only a repeat, or a raise or pass-down that names what is not on its line,
    is refused).

## The walks

All ten run on M1 d5: the compiled check (`m1 walks`) and `theorem runs`
(`Softland/M1/Runs.lean`), the latter for every party and thing where a walk
says "every" (W3, W5, W7). W9 runs across the deploy to the code that knows
one more act, and `deploy : Deploy d0 d1` is proved. `#print axioms`:
`runs` and `deploy` rest on `propext` and `Quot.sound`, `ownIsOnesOwn` on
`propext`. No walk's history changed from d4: no walk sends an act twice,
so every act of a walk keeps id 0.

## The worlds

A world names the parties that send, the layers and things the acts are
about, a history from the first start after which the search begins (`pre`),
and the kinds of act sent. From each state the search sends every heard act of
its kinds over its names; the "each act" checks also probe the refused ones at
the first two levels. The "for every" of a sentence is taken over the world's
universe: its parties, a person who never enters (p9), the software's name and
whoever deploys; G, K, every universe party's own layer, every layer touched,
and made9; the bound, the world's things and one plain thing that no act
names (x9). The six worlds of the d3 build were brought to d4 (agents and
runs no longer enter in their `pre`), and five were added for d4. d5 adds
seven more, each small. Every act of a world has id 0, except in `twice` and
`voiceAgain`, whose acts also go out with id 1, so the same words can be two
acts and one act can be sent twice. `numberDown` is run on its own.

| World | What it is for |
|---|---|
| holders | four persons, an agent and a run around the three holders of made0 and its number: let in, end, set the number, close, leave |
| ground | G's holders, who answers for it, who is let in from outside (p2 not here) |
| lending | a chain of lends, an agent with lends from two persons, the ends |
| resting | own(p1) on made0 on G; staying, following, the bound, a two-thing write, bring-ups |
| road | asks, a pass-down twice, replies, K, an agent let answer, a refused act raised |
| entering | persons not here, an agent (its entry refused), made layers before their making, a stranger's act on such a layer's line |
| roadHolders (new, X126) | three persons hold G, p3 has asked G; the holders end one another; an agent can be lent and answer |
| repeatG (new, X127) | G's line ends with an act it already had (x0=1, 2, 1); stays and bring-ups that name any act of G's line, the repeated one among them |
| agentGives (new) | p0 has lent agent0 the giving and changing of every thing of G; agent0 gives to persons, the run and itself |
| unentered (new) | p2 has not entered; gives to her and let-ins of her are sent before and after her entry |
| closing (new) | made0 held by p0 and p1, agent0 let answer, p2 has asked it; it can be closed, and after the close seeing lent and the ask replied to (for the corrected second bullet: a closed layer is not a layer before its start) |
| x140 (d5) | p1 gives p3 the changing of x0 of her own layer, then of every thing of it, with p3's entry before both or between them; the first give is also sent at every state, heard or refused (X140's two histories, for `JudgedAtItsPoint` in both forms) |
| x133 (d5) | p1 has made made0 and p2 has asked it; p1 can let agent0 answer, and agent0 can reply (X133's history, for `NothingExposed` in its three forms) |
| lendBack (d5, X138) | p0 gave agent0 the giving of x0 of G, agent0 gave it to p1, p1 lent it back; agent0 can end its own (the builder's history) |
| lendBack6 (d5, X138) | p2 lent agent0 the seeing of x0 of G; p0 lent it the changing and giving of every thing; agent0 gave p2 the changing of every thing; agent0 can end its own (the maths side's six acts) |
| x139 (d5) | p0 lent agent0 the giving of x0 of G, agent0 gave p1 the seeing of x0; p0 can let p1 in and leave |
| twice (d5) | the same words sent as two acts (ids 0 and 1) and one act sent twice; own(p1) rests on G and can stay at, or be brought up to, any act of G's line |
| voiceAgain (d5) | made0 held by p0, p1 and p2, number 2; p1's voice to let p3 in is open; p0 and p2 have ended p1's holding, and can let her in again |
| numberDown (run on its own) | made0 held by p0 and p1 with its number raised to 3; set it to 2 or 4, let p2 in, end one another, close |

## Each sentence

A "can" sentence is checked from every state up to the world's `canDepth`.
Each "each act", "always" and pairs sentence is checked over every state up
to the world's depth. The number in brackets is how many states or steps met
the premise. A sentence stands only where its premise was met; "empty" means
the world never met it.

**In all, of the 72 fields of `Holds` on d5, none is broken.** One is proved
(`OwnIsOnesOwn`). Two stand by a witness (`CanBeMadeToDecideBy`,
`DecidesAtThePoint`). The other 69 stand to the depths below, each in at
least one world where its premise was met. `NumberLoweredOnlyByTheNumber` is
empty in every world of `m1 all` and stands in `numberDown`. Both sentences
of `Deploy` are proved, and `LayersToSet`, said of the number, stands. The
old forms of the six mended sentences are checked beside them. Their
outcomes are in the rows; they break as the findings X125 to X129, X133 and
X140 say.

| Sentence | Outcome on M1 d5: world, depth, how often the premise was met |
|---|---|
| `RecordGrows` | stands: holders d4 (3343276), ground d3 (51605), lending d3 (4435796), resting d3 (562238), road d3 (478948), entering d3 (38747), roadHolders d3 (568681), repeatG d3 (733752), agentGives d3 (640574), unentered d3 (662), closing d3 (153476), x140 d3 (74), x133 d2 (112), lendBack d2 (506), lendBack6 d2 (3124), x139 d3 (27197), twice d3 (274880), voiceAgain d3 (43116) |
| `EveryActKept` | stands: holders d4 (3343276), ground d3 (51605), lending d3 (4435796), resting d3 (562238), road d3 (478948), entering d3 (38747), roadHolders d3 (568681), repeatG d3 (733752), agentGives d3 (640574), unentered d3 (662), closing d3 (153476), x140 d3 (74), x133 d2 (112), lendBack d2 (506), lendBack6 d2 (3124), x139 d3 (27197), twice d3 (274880), voiceAgain d3 (43116) |
| `RefusedChangesNothing` | stands: holders d4 (118428), ground d3 (831), lending d3 (4036), resting d3 (2433), road d3 (424), entering d3 (5597), roadHolders d3 (1099), repeatG d3 (1810), agentGives d3 (1150), unentered d3 (151), closing d3 (277), x140 d3 (39), x133 d2 (36), lendBack d2 (114), lendBack6 d2 (86), x139 d3 (327), twice d3 (836), voiceAgain d3 (799) |
| `ActsChangeOnlyTheirLayer` | stands: holders d4 (3343276), ground d3 (51605), lending d3 (4435796), resting d3 (562238), road d3 (478948), entering d3 (38747), roadHolders d3 (568681), repeatG d3 (733752), agentGives d3 (640574), unentered d3 (662), closing d3 (153476), x140 d3 (74), x133 d2 (112), lendBack d2 (506), lendBack6 d2 (3124), x139 d3 (27197), twice d3 (274880), voiceAgain d3 (43116) |
| `NamesOnlyEarlier` | stands: holders d4 (440661), ground d3 (6103), lending d3 (400690), resting d3 (226217), road d3 (307038), entering d3 (3559), roadHolders d3 (262008), repeatG d3 (378552), agentGives d3 (77533), unentered d3 (196), closing d3 (66774), x140 d3 (15), x133 d2 (66), lendBack d2 (51), x139 d3 (5180), twice d3 (111844), voiceAgain d3 (17237); empty: lendBack6 |
| `SameInAnyOrder` | stands: holders d3 (3), ground d3 (1815), lending d3 (2), resting d3 (24757), road d3 (14692), entering d3 (1817), roadHolders d3 (25698), repeatG d3 (27617), agentGives d3 (1), unentered d3 (97), closing d3 (8151), x140 d3 (10), x133 d2 (8), lendBack d2 (1), lendBack6 d2 (1), x139 d3 (1), twice d3 (10390), voiceAgain d3 (3) |
| `NothingByName` | stands: holders d3 (60582), ground d3 (8670), lending d3 (342028), resting d3 (15520), road d3 (31686), entering d3 (5526), roadHolders d3 (96138), repeatG d3 (20511), agentGives d3 (21106), unentered d3 (318), closing d3 (20343), x140 d3 (51), x133 d2 (60), lendBack d2 (70), lendBack6 d2 (245), x139 d3 (2137), twice d3 (9757), voiceAgain d3 (18408) |
| `PointsKeep` | stands: holders d4 (3343276), holders d4 (187830), ground d3 (51605), ground d3 (2890), lending d3 (4435796), lending d3 (85507), resting d3 (562238), resting d3 (15520), road d3 (478948), road d3 (10562), entering d3 (38747), entering d3 (1842), roadHolders d3 (568681), roadHolders d3 (16023), repeatG d3 (733752), repeatG d3 (20511), agentGives d3 (640574), agentGives d3 (21106), unentered d3 (662), unentered d3 (106), closing d3 (153476), closing d3 (6781), x140 d3 (74), x140 d3 (17), x133 d2 (112), x133 d2 (20), lendBack d2 (506), lendBack d2 (70), lendBack6 d2 (3124), lendBack6 d2 (245), x139 d3 (27197), x139 d3 (2137), twice d3 (274880), twice d3 (9757), voiceAgain d3 (43116), voiceAgain d3 (3068) |
| `OwnIsOnesOwn` | **proved** for every code (`Softland.M1.ownIsOnesOwn`) |
| `OnlyWithStanding` | stands: ground d3 (10452), lending d3 (480204), resting d3 (163147), entering d3 (2505), repeatG d3 (159848), agentGives d3 (101572), lendBack6 d2 (1144), twice d3 (75896); empty: holders, road, roadHolders, unentered, closing, x140, x133, lendBack, x139, voiceAgain |
| `GivenByAHolder` | stands: holders d4 (332863), ground d3 (15724), lending d3 (2226108), road d3 (19852), entering d3 (5054), roadHolders d3 (33849), agentGives d3 (184264), unentered d3 (96), closing d3 (2900), x140 d3 (13), x133 d2 (10), lendBack d2 (47), x139 d3 (4128), voiceAgain d3 (5110); empty: resting, repeatG, lendBack6, twice |
| `HoldingGivenByAHolder` | stands: holders d4 (123715), ground d3 (2033), entering d3 (4949), unentered d3 (67), x140 d3 (4), x139 d3 (1726), voiceAgain d3 (5110); empty: lending, resting, road, roadHolders, repeatG, agentGives, closing, x133, lendBack, lendBack6, twice |
| `LayerDeedsAreHolders` | stands: holders d4 (126900), ground d3 (1795), resting d3 (214604), entering d3 (4949), repeatG d3 (259232), unentered d3 (41), x140 d3 (4), twice d3 (82126); empty: lending, road, roadHolders, agentGives, closing, x133, lendBack, lendBack6, x139, voiceAgain |
| `TiesBackToAPerson` | stands: holders d4 (187830), ground d3 (2890), lending d3 (85507), resting d3 (15520), road d3 (10562), entering d3 (1842), roadHolders d3 (16023), repeatG d3 (20511), agentGives d3 (21106), unentered d3 (106), closing d3 (6781), x140 d3 (17), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d3 (2137), twice d3 (9757), voiceAgain d3 (3068) |
| `NothingComesAlong` | stands: holders d4 (123715), ground d3 (8809), lending d3 (368252), resting d3 (79975), entering d3 (2148), repeatG d3 (97742), agentGives d3 (67356), unentered d3 (26), lendBack6 d2 (504), x139 d3 (1726), twice d3 (51032), voiceAgain d3 (5110); empty: road, roadHolders, closing, x140, x133, lendBack |
| `HoldersArePeople` | stands: holders d4 (187830), ground d3 (2890), lending d3 (85507), resting d3 (15520), road d3 (10562), entering d3 (1842), roadHolders d3 (16023), repeatG d3 (20511), agentGives d3 (21106), unentered d3 (106), closing d3 (6781), x140 d3 (17), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d3 (2137), twice d3 (9757), voiceAgain d3 (3068) |
| `HolderMayAll` | stands: holders d4 (187830), ground d3 (2890), lending d3 (85507), resting d3 (15520), road d3 (10562), entering d3 (1842), roadHolders d3 (16023), repeatG d3 (20511), agentGives d3 (21106), unentered d3 (106), closing d3 (6781), x140 d3 (17), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d3 (2137), twice d3 (9757), voiceAgain d3 (3068) |
| `CanLend` | stands: holders d2 (511), ground d2 (182), lending d2 (1791), road d2 (439), entering d2 (197), roadHolders d2 (770), agentGives d2 (735), closing d2 (418), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172); empty: resting, repeatG, unentered, x140, twice, voiceAgain |
| `AgentCanAnswerFor` | stands: holders d2 (511), ground d2 (182), lending d2 (1791), road d2 (439), entering d2 (197), roadHolders d2 (770), agentGives d2 (735), closing d2 (418), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172); empty: resting, repeatG, unentered, x140, twice, voiceAgain |
| `LentNeverEndsItsSource` | stands: ground d3 (4158), lending d3 (503346), road d3 (11519), entering d3 (702), roadHolders d3 (25686), agentGives d3 (247126), closing d3 (34532), x133 d2 (27), lendBack d2 (54), lendBack6 d2 (1069), x139 d3 (4336); empty: holders, resting, repeatG, unentered, x140, twice, voiceAgain |
| `ThoseWhoMayCan` | stands: holders d2 (511), ground d2 (182), lending d2 (1791), resting d1 (33), road d2 (439), entering d2 (197), roadHolders d2 (770), repeatG d2 (943), agentGives d2 (735), unentered d2 (26), closing d2 (418), x140 d1 (3), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172), twice d2 (501), voiceAgain d2 (226) |
| `SomeoneInsideMay` | stands: holders d4 (187830), ground d3 (2890), lending d3 (85507), resting d3 (15520), road d3 (10562), entering d3 (1842), roadHolders d3 (16023), repeatG d3 (20511), agentGives d3 (21106), unentered d3 (106), closing d3 (6781), x140 d3 (17), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d3 (2137), twice d3 (9757), voiceAgain d3 (3068) |
| `SomeoneInsideHolds` | stands: holders d4 (187830), ground d3 (2890), lending d3 (85507), resting d3 (15520), road d3 (10562), entering d3 (1842), roadHolders d3 (16023), repeatG d3 (20511), agentGives d3 (21106), unentered d3 (106), closing d3 (6781), x140 d3 (17), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d3 (2137), twice d3 (9757), voiceAgain d3 (3068) |
| `ContentCanBeAdded` | stands: holders d2 (511), ground d2 (182), lending d2 (1791), resting d1 (33), road d2 (439), entering d2 (197), roadHolders d2 (770), repeatG d2 (943), agentGives d2 (735), unentered d2 (26), closing d2 (418), x140 d1 (3), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172), twice d2 (501), voiceAgain d2 (226) |
| `CanGive` | stands: holders d2 (511), ground d2 (182), lending d2 (1791), resting d1 (33), road d2 (439), entering d2 (197), roadHolders d2 (770), repeatG d2 (943), agentGives d2 (735), unentered d2 (26), closing d2 (418), x140 d1 (3), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172), twice d2 (501), voiceAgain d2 (226) |
| `CanGiveJustThis` | stands: holders d2 (511), ground d2 (182), lending d2 (1791), resting d1 (33), road d2 (439), entering d2 (197), roadHolders d2 (770), repeatG d2 (943), agentGives d2 (735), unentered d2 (26), closing d2 (418), x140 d1 (3), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172), twice d2 (501), voiceAgain d2 (226) |
| `EnoughCanEnd` | stands: holders d2 (391), roadHolders d2 (764), voiceAgain d2 (12); empty: ground, lending, resting, road, entering, repeatG, agentGives, unentered, closing, x140, x133, lendBack, lendBack6, x139, twice |
| `EndedOnlyByTheNumber` | stands: holders d4 (129250), roadHolders d3 (8508), voiceAgain d3 (456); empty: ground, lending, resting, road, entering, repeatG, agentGives, unentered, closing, x140, x133, lendBack, lendBack6, x139, twice |
| `LetInOnlyByTheNumber` | stands: holders d4 (123715), ground d3 (2033), unentered d3 (26), x139 d3 (1726), voiceAgain d3 (5110); empty: lending, resting, road, entering, roadHolders, repeatG, agentGives, closing, x140, x133, lendBack, lendBack6, twice |
| `NumberLoweredOnlyByTheNumber` | empty: holders, ground, lending, resting, road, entering, roadHolders, repeatG, agentGives, unentered, closing, x140, x133, lendBack, lendBack6, x139, twice, voiceAgain; **stands** in numberDown d4 (5578), run on its own: [m1-runs/2026-12-11-m1-d5-numberDown.txt](m1-runs/2026-12-11-m1-d5-numberDown.txt) |
| `ClosedOnlyByTheNumber` | stands: holders d4 (32418), closing d3 (1658); empty: ground, lending, resting, road, entering, roadHolders, repeatG, agentGives, unentered, x140, x133, lendBack, lendBack6, x139, twice, voiceAgain |
| `NumberAtLeastTwo` | stands: holders d4 (180306), ground d3 (814), lending d3 (79415), roadHolders d3 (16023), unentered d3 (106), closing d3 (6695), x139 d3 (379), voiceAgain d3 (3068); empty: resting, road, entering, repeatG, agentGives, x140, x133, lendBack, lendBack6, twice |
| `HoldersCanEnd` | stands: holders d2 (86), ground d2 (122), lending d2 (1548), entering d2 (5), roadHolders d2 (147), agentGives d2 (727), unentered d2 (2), lendBack d2 (57), lendBack6 d2 (241), x139 d2 (139); empty: resting, road, repeatG, closing, x140, x133, twice, voiceAgain |
| `ClosedOnlyOnPurpose` | stands: holders d4 (32418), closing d3 (1658); empty: ground, lending, resting, road, entering, roadHolders, repeatG, agentGives, unentered, x140, x133, lendBack, lendBack6, x139, twice, voiceAgain |
| `HoldersCanClose` | stands: holders d2 (511), ground d2 (182), lending d2 (1791), resting d1 (33), road d2 (439), entering d2 (197), roadHolders d2 (770), repeatG d2 (943), agentGives d2 (735), unentered d2 (26), closing d2 (418), x140 d1 (3), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172), twice d2 (501), voiceAgain d2 (226) |
| `CanBeMadeToDecideBy` | **stands by witness**: `ReallyDecidesBy G bound` shown by two states (G's bound 2 or 1) and a two-thing write heard in one, refused in the other; that the inside can always change the bound is `DecidedByIsData`'s check |
| `DecidedByIsData` | stands: holders d2 (511), ground d2 (182), lending d2 (1791), resting d1 (33), road d2 (439), entering d2 (197), roadHolders d2 (770), repeatG d2 (943), agentGives d2 (735), unentered d2 (26), closing d2 (418), x140 d1 (3), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172), twice d2 (501), voiceAgain d2 (226) |
| `DecidedByReachesAll` | stands: holders d4 (187830), ground d3 (2890), lending d3 (85507), resting d3 (15520), road d3 (10562), entering d3 (1842), roadHolders d3 (16023), repeatG d3 (20511), agentGives d3 (21106), unentered d3 (106), closing d3 (6781), x140 d3 (17), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d3 (2137), twice d3 (9757), voiceAgain d3 (3068) |
| `JudgedAtItsPoint` | stands: ground d3 (669600), lending d3 (1570800), resting d3 (32234740), road d3 (1557286), roadHolders d3 (113481000), repeatG d3 (13472272), agentGives d3 (676800), unentered d3 (759648), lendBack d2 (369608), lendBack6 d2 (570176), x139 d3 (396800), twice d3 (25056360); empty: holders, entering, closing, x140, x133, voiceAgain (two causal histories, X140). As before the mend (two states): **broken** in x140; stands: ground d3 (669600), lending d3 (1570800), resting d3 (30910040), road d3 (1557286), roadHolders d3 (113481000), repeatG d3 (13363696), agentGives d3 (676800), unentered d3 (759648), lendBack d2 (369608), lendBack6 d2 (570176), x139 d3 (396800), twice d3 (23841216); empty: holders, entering, closing, x133, voiceAgain |
| `PointNeverGoesBack` | stands: holders d4 (3343276), ground d3 (51605), lending d3 (4435796), resting d3 (562238), road d3 (478948), entering d3 (38747), roadHolders d3 (568681), repeatG d3 (733752), agentGives d3 (640574), unentered d3 (662), closing d3 (153476), x140 d3 (74), x133 d2 (112), lendBack d2 (506), lendBack6 d2 (3124), x139 d3 (27197), twice d3 (274880), voiceAgain d3 (43116) |
| `CanAlwaysBringUp` | stands: holders d2 (511), ground d2 (182), lending d2 (1791), resting d1 (33), road d2 (439), entering d2 (197), roadHolders d2 (770), repeatG d2 (943), agentGives d2 (735), unentered d2 (26), closing d2 (418), x140 d1 (3), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172), twice d2 (501), voiceAgain d2 (226) |
| `DecidesAtThePoint` | **stands by witness**: two histories that differ only in what G said at the bound at own(p0)'s point, and a two-thing write on own(p0) heard in one and refused in the other (every part of `DifferOnlyAtThePoint` checked; the second bound-write carries id 1, d5 refusing a repeat) |
| `ReadIsNearestFirst` | stands: holders d4 (187830), ground d3 (2890), lending d3 (85507), resting d3 (15520), road d3 (10562), entering d3 (1842), roadHolders d3 (16023), repeatG d3 (20511), agentGives d3 (21106), unentered d3 (106), closing d3 (6781), x140 d3 (17), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d3 (2137), twice d3 (9757), voiceAgain d3 (3068) |
| `EveryoneMaySeeGround` | stands: holders d4 (187830), ground d3 (2890), lending d3 (85507), resting d3 (15520), road d3 (10562), entering d3 (1842), roadHolders d3 (16023), repeatG d3 (20511), agentGives d3 (21106), unentered d3 (106), closing d3 (6781), x140 d3 (17), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d3 (2137), twice d3 (9757), voiceAgain d3 (3068) |
| `AnyoneCanRestOnGround` | stands: holders d2 (511), ground d2 (182), lending d2 (1791), resting d1 (33), road d2 (439), entering d2 (197), roadHolders d2 (770), repeatG d2 (943), agentGives d2 (735), unentered d2 (26), closing d2 (418), x140 d1 (3), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172), twice d2 (501), voiceAgain d2 (226) |
| `EntryFollowsGround` | stands: entering d3 (2827), unentered d3 (41), x140 d3 (4); empty: holders, ground, lending, resting, road, roadHolders, repeatG, agentGives, closing, x133, lendBack, lendBack6, x139, twice, voiceAgain |
| `CanStayOrFollow` | stands: holders d2 (511), ground d2 (182), lending d2 (1791), resting d1 (33), road d2 (439), entering d2 (197), roadHolders d2 (770), repeatG d2 (943), agentGives d2 (735), unentered d2 (26), closing d2 (418), x140 d1 (3), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172), twice d2 (501), voiceAgain d2 (226). As before the mend (X127): **broken** in repeatG; stands: holders d2 (511), ground d2 (182), lending d2 (1791), resting d1 (33), road d2 (439), entering d2 (197), roadHolders d2 (770), agentGives d2 (735), unentered d2 (26), closing d2 (418), x140 d1 (3), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172), twice d2 (501), voiceAgain d2 (226) |
| `ReadsMoveOnlyWithWhatSheFollows` | stands: holders d4 (3343276), ground d3 (51605), lending d3 (4435796), resting d3 (562238), road d3 (478948), entering d3 (38747), roadHolders d3 (568681), repeatG d3 (733752), agentGives d3 (640574), unentered d3 (662), closing d3 (153476), x140 d3 (74), x133 d2 (112), lendBack d2 (506), lendBack6 d2 (3124), x139 d3 (27197), twice d3 (274880), voiceAgain d3 (43116) |
| `EntryGivesOwnLayer` | stands: entering d3 (2827), unentered d3 (41), x140 d3 (4); empty: holders, ground, lending, resting, road, roadHolders, repeatG, agentGives, closing, x133, lendBack, lendBack6, x139, twice, voiceAgain |
| `CanAlwaysEnter` | stands: holders d2 (511), ground d2 (182), lending d2 (1791), resting d1 (33), road d2 (439), entering d2 (197), roadHolders d2 (770), repeatG d2 (943), agentGives d2 (735), unentered d2 (26), closing d2 (418), x140 d1 (3), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172), twice d2 (501), voiceAgain d2 (226) |
| `CanAddToOwn` | stands: holders d2 (511), ground d2 (182), lending d2 (1791), resting d1 (33), road d2 (439), entering d2 (197), roadHolders d2 (770), repeatG d2 (943), agentGives d2 (735), unentered d2 (26), closing d2 (418), x140 d1 (3), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172), twice d2 (501), voiceAgain d2 (226). As before the mend (X128): **broken** in every world |
| `CanMakeALayer` | stands: holders d2 (511), ground d2 (182), lending d2 (1791), resting d1 (33), road d2 (439), entering d2 (197), roadHolders d2 (770), repeatG d2 (943), agentGives d2 (735), unentered d2 (26), closing d2 (418), x140 d1 (3), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172), twice d2 (501), voiceAgain d2 (226) |
| `CanTakeBackOwn` | stands: holders d2 (511), ground d2 (182), lending d2 (1791), resting d1 (33), road d2 (439), entering d2 (197), roadHolders d2 (770), repeatG d2 (943), agentGives d2 (735), unentered d2 (26), closing d2 (418), x140 d1 (3), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172), twice d2 (501), voiceAgain d2 (226) |
| `CanRestOnAnother` | stands: holders d2 (511), ground d2 (182), lending d2 (1791), resting d1 (33), road d2 (439), entering d2 (197), roadHolders d2 (770), repeatG d2 (943), agentGives d2 (735), unentered d2 (26), closing d2 (418), x140 d1 (3), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172), twice d2 (501), voiceAgain d2 (226). As before the mend (X129): **broken** in every world |
| `CanMoveToGround` | stands: resting d1 (2), entering d2 (1), repeatG d2 (96), twice d2 (68); empty: holders, ground, lending, road, roadHolders, agentGives, unentered, closing, x140, x133, lendBack, lendBack6, x139, voiceAgain |
| `CanBeTriedFirst` | stands: holders d2 (511), ground d2 (182), lending d2 (1791), resting d1 (33), road d2 (439), entering d2 (197), roadHolders d2 (770), repeatG d2 (943), agentGives d2 (735), unentered d2 (26), closing d2 (418), x140 d1 (3), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172), twice d2 (501), voiceAgain d2 (226) |
| `NothingExposed` | stands: holders d3 (294671), ground d3 (3784), lending d3 (366282), resting d3 (153968), road d3 (136026), entering d3 (9050), roadHolders d3 (80115), repeatG d3 (231936), agentGives d3 (47784), unentered d3 (51), closing d3 (78359), x140 d3 (61), x133 d2 (87), twice d3 (119314), voiceAgain d3 (49318); empty: lendBack, lendBack6, x139. X125's form without `ToldAlike`: **broken** in road, closing, x133; stands: holders d3 (294671), ground d3 (3784), lending d3 (366282), resting d3 (153968), entering d3 (9050), roadHolders d3 (80115), repeatG d3 (231936), agentGives d3 (47784), unentered d3 (51), x140 d3 (61), twice d3 (119314), voiceAgain d3 (49318); empty: lendBack, lendBack6, x139. As before X125: **broken** in holders, ground, lending, resting, road, entering, roadHolders, repeatG, agentGives, unentered, closing, x140, x133, lendBack, lendBack6, x139, twice, voiceAgain |
| `ShownOnlyIfHers` | stands: holders d4 (187830), ground d3 (2890), lending d3 (85507), resting d3 (15520), road d3 (10562), entering d3 (1842), roadHolders d3 (16023), repeatG d3 (20511), agentGives d3 (21106), unentered d3 (106), closing d3 (6781), x140 d3 (17), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d3 (2137), twice d3 (9757), voiceAgain d3 (3068) |
| `WhoAnswersSees` | stands: holders d4 (187830), ground d3 (2890), lending d3 (85507), resting d3 (15520), road d3 (10562), entering d3 (1842), roadHolders d3 (16023), repeatG d3 (20511), agentGives d3 (21106), unentered d3 (106), closing d3 (6781), x140 d3 (17), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d3 (2137), twice d3 (9757), voiceAgain d3 (3068) |
| `GroundAnswerersAreItsMaintainers` | stands: holders d4 (187830), ground d3 (2890), lending d3 (85507), resting d3 (15520), road d3 (10562), entering d3 (1842), roadHolders d3 (16023), repeatG d3 (20511), agentGives d3 (21106), unentered d3 (106), closing d3 (6781), x140 d3 (17), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d3 (2137), twice d3 (9757), voiceAgain d3 (3068) |
| `SoftwareIsOnlyAName` | stands: holders d4 (187830), ground d3 (2890), lending d3 (85507), resting d3 (15520), road d3 (10562), entering d3 (1842), roadHolders d3 (16023), repeatG d3 (20511), agentGives d3 (21106), unentered d3 (106), closing d3 (6781), x140 d3 (17), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d3 (2137), twice d3 (9757), voiceAgain d3 (3068) |
| `GroundChangedAsOneself` | stands: ground d3 (10452), lending d3 (480204), resting d3 (74020), repeatG d3 (38246), agentGives d3 (101572), lendBack6 d2 (1144), twice d3 (37996); empty: holders, road, entering, roadHolders, unentered, closing, x140, x133, lendBack, x139, voiceAgain |
| `CanAlwaysAsk` | stands: holders d2 (511), ground d2 (182), lending d2 (1791), resting d1 (33), road d2 (439), entering d2 (197), roadHolders d2 (770), repeatG d2 (943), agentGives d2 (735), unentered d2 (26), closing d2 (418), x140 d1 (3), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172), twice d2 (501), voiceAgain d2 (226) |
| `AskChangesNothing` | stands: road d3 (400943), entering d3 (19329), roadHolders d3 (260971), closing d3 (43338); empty: holders, ground, lending, resting, repeatG, agentGives, unentered, x140, x133, lendBack, lendBack6, x139, twice, voiceAgain |
| `ReplyNamesItsAsk` | stands: road d3 (57842), roadHolders d3 (134922), closing d3 (66774), x133 d2 (66); empty: holders, ground, lending, resting, entering, repeatG, agentGives, unentered, x140, lendBack, lendBack6, x139, twice, voiceAgain |
| `CanReplyWhileAnswered` | stands: road d2 (415), entering d2 (9), roadHolders d2 (770), closing d2 (418), x133 d2 (20); empty: holders, ground, lending, resting, repeatG, agentGives, unentered, x140, lendBack, lendBack6, x139, twice, voiceAgain |
| `AskIsShown` | stands: road d3 (400830), entering d3 (10292), roadHolders d3 (260664), closing d3 (43259); empty: holders, ground, lending, resting, repeatG, agentGives, unentered, x140, x133, lendBack, lendBack6, x139, twice, voiceAgain |
| `AnswerIsShown` | stands: road d3 (297514), roadHolders d3 (262008), closing d3 (66774), x133 d2 (66); empty: holders, ground, lending, resting, entering, repeatG, agentGives, unentered, x140, lendBack, lendBack6, x139, twice, voiceAgain |
| `CanRaiseOwnAct` | stands: holders d2 (511), ground d2 (181), lending d2 (1791), resting d1 (33), road d2 (439), entering d2 (29), roadHolders d2 (770), repeatG d2 (943), agentGives d2 (735), unentered d2 (26), closing d2 (418), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172), twice d2 (310), voiceAgain d2 (226); empty: x140 |
| `RoadStaysShown` | stands: road d3 (10558), entering d3 (1506), roadHolders d3 (16023), closing d3 (6781), x133 d2 (20); empty: holders, ground, lending, resting, repeatG, agentGives, unentered, x140, lendBack, lendBack6, x139, twice, voiceAgain. As before the mend (X126): **broken** in roadHolders, closing; stands: road d3 (478853), entering d3 (29418), x133 d2 (112); empty: holders, ground, lending, resting, repeatG, agentGives, unentered, x140, lendBack, lendBack6, x139, twice, voiceAgain |
| `NoChainRevisits` | stands: road d3 (239672), roadHolders d3 (127086); empty: holders, ground, lending, resting, entering, repeatG, agentGives, unentered, closing, x140, x133, lendBack, lendBack6, x139, twice, voiceAgain |
| `NeedsCodeNamesARequest` | stands: road d3 (852); empty: holders, ground, lending, resting, entering, roadHolders, repeatG, agentGives, unentered, closing, x140, x133, lendBack, lendBack6, x139, twice, voiceAgain |
| `LayersToSet`, said of the number | stands: holders d2 (511), ground d2 (182), lending d2 (1791), resting d1 (33), road d2 (439), entering d2 (197), roadHolders d2 (770), repeatG d2 (943), agentGives d2 (735), unentered d2 (26), closing d2 (418), x140 d1 (3), x133 d2 (20), lendBack d2 (70), lendBack6 d2 (245), x139 d2 (172), twice d2 (501), voiceAgain d2 (226) |
| `KeepsOldAnswers`, `TakesNothingFromInside` (`Deploy`) | **proved** (`Softland.M1.deploy`) |

### What a search of this size cannot say

The worlds have two to four persons, one or two borrowers and one or two
things. They are searched to depth 2 to 4, and the "can" sentences from depth
2. A sentence that stands here stands only in these worlds. Known not to be
reached:

- the lend-back by lends alone (agent0 lends run0, run0 lends back, agent0
  ends its own lend). Rule 4 as d5 reads it refuses that end for the same
  reason as in `lendBack`, but no world sends it;
- a pass-down of an ask to a closed layer (`closing` sends no pass-down);
- X141 (a "needs code" that names a refused request), which no world reaches
  and which is the sentences', not the design's.

`NothingExposed` takes away at most two hidden acts, or all of them. A pair
of ways on that differ in three hidden acts, but not in all, is not
compared. Its form as it stands is empty in `lendBack`, `lendBack6` and
`x139`: there, every act after a hidden one names it, so no way on with that
act taken away is causal.

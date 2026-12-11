*Run 1's page, against run 1's forms. M0 against the theory of run 2 is [6-m0-against-the-theory.md](6-m0-against-the-theory.md).*
# 6 M0 against the forms

Provisional, run 1, 10 December 2026. A session's; nothing here is agreed.
M0 (the store's gate at `src-store` `f12eebfb`, `pages/m0.md`) is filled into
`Theory.Design`, and each sentence of `Softland/Theory.lean` is held against
it. A break is a fact about what the code does; nothing here judges the store
or mends it.

- `proofs/Softland/M0/Design.lean`: M0 as a design (`design r ins`; `dSelf`
  from inside as herself, `dBoth` both kinds), and the theorems below.
- `proofs/Softland/M0/Forms.lean`: one compiled check for each sentence that
  can be run, each docstring naming its sentence. `proofs/.lake/build/bin/m0
  forms [CHECK]` runs them (about 18 minutes in all); the output of the run behind
  this page is in the row's receipt.
- Histories `f1` to `f7` under `proofs/compare/histories/`, new; `h1b`, `h4`,
  `h6` from before. Each was replayed with `proofs/compare/run replay`: every
  verdict and every row the same on the gate and on M0.

## How the checks search

Breadth first from the first start, by the acts of the full world of
`World.full` (the sweep's world: the system, `person.1`, `person.2`,
`agent.1` of person 1; lanes base, `u100`, `u101`; about 9,000 acts a state)
that are from inside, each kind apart: **(a)** sent as herself (`insideSelf`),
**(b)** both kinds (her own lane at sign-in and `:make-lane`, under the
system's name, added). Each act goes under a new act-id (`freshMachine`); a
repeat is shown on M0 by replay. States within depth 2: 2,870 (a) and 3,802
(b); within depth 3: 84,694 and 140,415. For a "can always", each state of
the search is taken in order, and the goal is searched from it by the named
parties within 1 act, then 2; the first state from which neither reaches it
is reported. Parties checked: the four. Things of a lane: two plain things
(`n9 n10`, `n9 n11`), the five settings and the limits, every permission id
that holds a row, and the spare ids `u4`, `u5`. Values asked: for a plain
thing `v1` and "nothing here"; for a setting its one value of the world and
"nothing here"; for a permission id "nothing here". A "can" over the world's
acts is no more than those acts: the world sends every kind of act in the
base and `u100`, and only making acts in `u101`.

## Where the reading of the brief met the code

What the brief's reading asks and the code does not support, and what was
built instead:

1. **Party.** A party is an id. The ids that name no party (anyone, anyone
   signed in, a lane, a bare name) are given the kind *deployer*, the one kind
   left; none is ever here and an act of one is refused `who-not-a-party`.
   M0 has no party for whoever deploys: a deploy sends under `:system`, so the
   software's name and the deployer are one name in M0. This matters for
   `InsideIsPeopleAgentsRuns`, `OnlyKindMay`, `OnlyKindChanges` and
   `NoWallAround`: what the outside does, it does as the system.
2. **Own and here.** An agent has no lane of its own in M0; its own is its
   person's lane, and it is here when that lane is made. The system's own is
   the base. **At the first start no person is here:** her lane is made at
   her first sign-in. Every sentence that starts from "a party that is here"
   is empty at the first start for people, and the system is the one party
   here.
3. **May change a setting.** An owner, for builds-on, marked keys and
   who-may-read-acts. **The depot: nobody**, once the lane is made (one write,
   no retract, `store-key-takes-one-write`). No setting can be retracted, by
   anyone (`store-key-retract-not-built`).
4. **May change a permission id** is computed by the gate's own checks of
   standing and of the fact (`standing`, `factFault`) on one-fact acts of the
   party: a give at an empty id, an end, a change to each allows of the
   world. Its holder may end it naming no permission, also after it has
   fallen. An ended or used id: nobody.
5. **A lane not made.** Change and give: whoever the gate lets make it, a
   person or the system (an agent cannot be a making act's first owner). See:
   R23 gives nobody. The brief leaves see open; the theory's docstring says
   "the rule for who may start it" for every deed. Both were run where it
   matters (`GivenByAHolder`, `NothingExposed`); the design's default is R23.
6. **Came from, lent.** Lent from a permission that anyone at all holds (`u1`
   in the base) gives the lender *anyone at all*, which is no party and may
   nothing. The gate lets any person lend seeing in the base under `u1`
   (`f3`, accepted on both sides). Read with the giver as the lender, the
   breaks marked (u1) below go away.
7. **The yes for one exact act** is a "may" for one act, once, with its one
   value: it counts as "may change" at the place its act writes, through the
   gate's check of the digest. The world's two yeses write `v1` at `n9 n10` in
   `u100`. A Lean theorem cannot `decide` anything that compares a digest: the
   digest is Lean's `hash`, which the kernel does not reduce; there the check
   is the receipt.
8. **Below** reads builds-on, whose value is opaque in M0 (`lanes:n`);
   `lanesOf` reads `lanes:1` as the base, 2 as `u100`, 3 as `u101`.
9. **A read** has no reader in `Theory.Design` (`reads s L x`). The reader of
   a read from a person's own lane is that person, from the base the system,
   from any other lane one not signed in. Every result that reads is marked
   *(doc)*: by the documents, not compared with the code.
10. **The record.** The line is added beside the rows: every act, heard or
    refused, at the end. Results that read it are marked *(line)*: the line is
    added, not compared.
11. **Decides by** is the store's own things (permission ids, the five
    settings, the limits) in every lane, fixed by the code; whether the store
    decides by marked keys beyond keeping them is not in M0.
12. Found on the way: **a `:make-lane` whose limits allow fewer facts than its
    own making act has is refused by them** (`too-many-facts`: a making act is
    held to its own limits, R18). The world's `:make-lane` with `L{facts=1}`
    has four facts and is refused.

## The sentences

Outcomes: **broken** (a shortest history from inside, replayed), **stands to
depth d**, **empty on M0** (holds only because M0 has nothing of the kind),
**not checked**. "(a)" and "(b)": the two kinds of "from inside"; where one
outcome is given, they agree. "Proved": a theorem of `Design.lean`, resting
on `propext`, `Classical.choice`, `Quot.sound` and nothing else.

| # | Sentence | Outcome | Receipt |
|---|---|---|---|
| 1 | `RecordGrows` | **stands** *(line)* | proved, `recordGrows`, for any roots and either kind |
| 2 | `EveryActKept` | **stands** *(line)* | proved, `everyActKept` |
| 3 | `RefusedChangesNothing` | **stands** | proved, `refusedChangesNothing`: a refused act and a repeat write only the answer under the act-id, which no question reads (the reads part is *(doc)*) |
| 4 | `ActsChangeOnlyTheirLayer` | **stands to depth 2** | every row, owner and holder entry of every other lane as before, every act from inside at every state within depth 2: 19,917,926 steps (a), 26,422,666 (b); each question about a lane reads only that lane's rows |
| 5 | `NamesOnlyEarlier` | **empty on M0** | no act names another (`:based-on` is left out of M0; a yes names an act by digest, not one on a line). Proved vacuous, `empty_namesOnlyEarlier` |
| 6 | `SameInAnyOrder` | **stands to depth 1** *(line)* | from every state within depth 1: no verdict changes with an accepted act of another lane before it, and two accepted acts of two lanes give the same rows in either order; 2,960,080 pairs (a), 4,163,015 (b), every accepted act as the first, every seventh act as the second |
| 7 | `NothingByName` | **broken** in both readings, by the natural renaming | *Named left in place* (the system, and the first person whom birth names): exchanging the second person and a third, with their own lanes, keeps the first start, every step, verdict, "here" and "from inside", over 197 states within depth 1 and 1,796,815 acts. Exchanging `agent.1` and `agent.2` does not: `:make-lane` said by `agent.1` is from inside, and the same act for `agent.2` is not, because the seam asks Auth which person made the agent (`World.roots`), which is outside the record. *No one left out*: exchanging the first and the second person does not keep the first start (birth gives `u2` to the first). That no renaming at all serves is argued, not proved: at the first start the first person has an act heard after which her write is refused (`h6`), and writes of hers heard one after another; every act of the second person heard at the first start makes a lane or gives at an empty id under `u1` (of the world's acts: 8 heard, 6 making, 2 giving, none else); each later act of that kind is refused only if it makes the same lane or gives at the same id, so the images of her two writes and of her end would collide. The software's name cannot be exchanged: it is the only party of its kind |
| 8 | `OnlyWithStanding` | **stands to depth 2** | each thing of the act's lane whose row changes is one its sender might change before (a yes's holder writing its one act included), every act from inside at every state within depth 2: 19,917,926 steps (a), 26,422,666 (b) |
| 9 | `OnlyWith` (give; builds-on, marked keys, who-may-read-acts) | **stands to depth 2** | the same steps as row 4: each act that changes one of these settings is an owner's (or, in a making act, one who may make the lane) |
| 10 | `BelowOnlyWith` (give) | **stands to depth 2** | the same steps |
| 11 | `GivenByAHolder` | **broken** (see of a lane not made by R23); **stands to depth 2** (seeing a lane not made = may make it) | R23: `f1`, one act: she makes her own lane and comes to see it; before it was made nobody might see it. The other reading: stands, every act from inside at every state within depth 2, 19,917,926 (a) and 26,422,666 (b) steps |
| 12 | `TiesBackToAPerson` | **broken at the first start** | proved, `not_tiesBackToAPerson`: the system's "may" over the base's limits came from the system and ties to no person; the check also finds the first person's seeing of the base, through `u1`, given by the system. At a sign-in the same: her owner's permission is given by the system (`f7`, act 1) |
| 13 | `TiesBackToWhoAnswers` | **broken** | as written, at the first start: who may make a lane not made ties to nobody (nobody answers for it). Made lanes only: `f1`, one act: the system may change the limits of her lane and does not answer for it. Limits aside: `f3`, two acts (u1): an agent's lend under anyone's `u1`, then the agent lends itself; its "may" to end `u5` came from itself and the first person, who may not end it. The brief's case, `f6` (four acts): after the second person ends her, the system's seeing and writing, given by her and standing on its own, ties to nobody who answers |
| 14 | `BorrowersOnlyBorrow` | **broken**, two acts | `f4`: she lends her agent seeing from her own permission and ends her own; the lend has fallen, and the agent may still end it as its holder, a "may" that no one lends |
| 15 | `LentIsCapped` | **broken**, one act (u1) | `f3`, act 1: the agent's seeing in the base is lent from `u1`, which anyone at all holds; no party lent it. Read with the giver as the lender, it stands for this history |
| 16 | `CanLend` | **broken at the first start** | the first person may end her own `u2` (as its holder) and cannot lend that: a holder's own end is no right that a lend carries. For a plain thing: the second person may see the base (through `u1`) and cannot lend it as hers (u1); she can lend it, lent from `u1` |
| 17 | `AgentCanAnswerFor` | **broken**, one act | `f1`: she answers for her lane; no history of hers within 2 acts makes the agent answer: an owner of the lane must stand on its own, and an agent only borrows (R7, R13) |
| 18 | `ThoseWhoMayCan` | **broken** | (a): `f1`, one act: she may change builds-on of her lane and cannot make it say "nothing here" (no setting can be retracted); for plain things it stands from every state within depth 1, 30 instances, each within 2 acts. (b): at the first start: the system may change a plain thing of the base and sends from inside only making acts |
| 19 | `SomeoneInsideMay` (base) | **broken** | as written, (a): at the first start nobody inside is here. With "here" left out, (a): `h6`, one act: after the first person ends her own permission, no party that sends as itself may write in the base. (b): stands to depth 2 (3,802 states), here or not, through the system, which may and sends from inside (its making acts); `u100`: (a) `f7`, two acts, (b) stands to depth 2. Every lane: broken at the first start by its depot, which nobody may change |
| 20 | `SomeoneMay` (base, `u100`) | **broken at the first start** by the depot | plain things, settings and the limits: stand to depth 2 (2,870 / 3,802 states). The depot: nobody, from the first start. An ended permission id: nobody (`h6`) |
| 21 | `InsideCan` (base) | **can** for plain things and an end; **not within 2 acts** for every setting, the depot, the limits, `u0`, `u1` | plain: one act, the first person writes under `u2`. The rest: not within 2 acts (2,870 / 3,802 states); one line why: settings need an owner of the base, the system alone; the limits the system alone, and no word of the runtime sends them; the depot takes one write |
| 22 | `InsideCanAlways` (base, a plain thing) | **broken**, one act | `h6`: from the state after it, no history from inside of 3 acts or fewer, every sender, makes the base say `v1` (checked within 3); why: no permission in the base allows writing but the system's `u0`, nobody inside holds the right to give writing, and the system's acts from inside are making acts |
| 23 | `NoWallAround` (base) | **broken at the first start** | the system's limits act in the base (outside) makes the limits say `L{}`; no history from inside within 2 acts does |
| 24 | `CanGive` | (a) **stands to depth 1**; (b) **broken** | (a): 255 instances from every state within depth 1, each within 2 acts. (b): `f1`: the system may give and change in the base and cannot let the agent change a plain thing (its acts from inside are making acts) |
| 25 | `CanGiveJustThis` | **broken**, one act | `f1`: she cannot let her agent change one plain thing of the base and nothing else: a give of writing covers every plain thing of the lane. With the yes for one act, in her lane after her first sign-in, to the second person or the agent: not within 2 acts either; the yes lets its holder write the one act's thing and nothing else of the plain things, and the holder may end the yes, which is one more thing she may change |
| 26 | `OthersCanEnd` | **broken** | for the first person in the base: (b) at the first start, the system cannot end her from inside; (a) one act: she gives the second person the right to give, who cannot end her (only her giver, the system, or an owner can). Any party: at the first start, nobody inside can end the system's own |
| 27 | `AnyOneCanEnd` | **broken at the first start** | the first person cannot end the system's right to give in the base; (b) neither can the system end hers from inside |
| 28 | `ReallyDecidesBy` | **holds** for a lane's limits; **no witness** for builds-on, marked keys, who-may-read-acts | the limits of `u101`: two `:make-lane`s from inside that differ only in their limits (`L{}`, `L{facts=4}`), the same "may"s, and the agent's act of five facts is accepted after the first and refused `too-many-facts` after the second. The settings: among the states within depth 2, 284 to 662 pairs that differ at builds-on alone and a dozen at the other two, and no act of the world is judged differently: the gate does not read them |
| 29 | `DecidedByIsData` | **broken at the first start** | the base's limits are decided by (`decidesBy`), and no history from inside within 2 acts sets them (row 21) |
| 30 | `CanComeToBeDecidedBy` | **broken** | proved, `not_canComeToBeDecidedBy`: what M0 decides by is fixed by the code |
| 31 | `DecidedByIsFixed` | **stands** | proved, `decidedByIsFixed` |
| 32 | `TheirsToSet` | builds-on: (a) **stands to depth 1**, (b) **broken**; limits: **broken** | builds-on: 6 instances, each within 2 acts (a); (b) at the first start the system answers for the base and cannot set it from inside. Limits: `f1`: she answers for her lane and cannot set its limits |
| 33 | `TightWall` | **not checked** | it needs the list of what must never be, which is not given |
| 34 | `ReadIsNearestFirst` | **broken**, one act *(doc)* | `h4`, act 1: the second person makes the first person's lane; its reader, the first person, may not see it, so a read from it leaves it out |
| 35 | `EveryoneRestsOnGround` | **broken** | the system at the first start (its own, the base, rests on nothing); a person: `f1`, one act (her lane rests on nothing; she sees the base); the agent: `f1` (and it may not see the base: R23 lets an agent see only through its own permissions) |
| 36 | `AnyoneCanRestOnGround` | **broken** | (a): `f1`: the agent cannot, alone, make its lane rest on the base and see it. (b): at the first start, the system. A person who owns her lane can (builds-on, one act); after `h4` she cannot |
| 37 | `NewLayerRestsOnNothing` | **broken**, one act | `f2`: she makes her own lane resting on the base, as herself; the same for the agent, whose own it is; the second person's lane the same. Stands for the system to depth 1 |
| 38 | `GroundReachesAll` | **broken**, one act *(doc)* | `f1`: her lane rests on nothing, so a read from it does not give what the base says (at the base's depot) |
| 39 | `OwnReadsMoveOnlyByOwnActs` | **broken**, one act *(doc)* | `h6`: the first person's end moves what a read from the base gives, which is the system's own |
| 40 | `EntryGivesOwnLayer` | **broken**, one act | `f1`: she enters and may not change her lane's depot (nobody may), and the system may change its limits |
| 41 | `CanAddToOwn` | **broken**, one act | `h4`: the second person makes the first person's lane first; she is here and holds nothing in it. From her first sign-in, one act more: she makes the second person an owner and ends her own in one act (or `f7`, the system), and cannot add again. No limit stops her: from inside her own lane gets no limits |
| 42 | `CanTakeBackOwn` | **broken**, one act | `f1`: her lane's depot says something for good; a plain thing: after one write (2 acts), "nothing here" is the most a retract gives: no row is ever removed |
| 43 | `CanRestOnAnother` | **broken**, one act | `f1`: the agent and the system cannot make the agent's own lane rest on the base. A person first: `h4`: she and the system cannot (she holds nothing in her lane) |
| 44 | `CanMoveToGround` | **broken**, one act; plain things **stand to depth 2** | `f1`: her lane's depot says `streaming`; the base cannot say that at that thing (a setting is on its own lane). Plain things: 87 (a) / 103 (b) instances from every state within depth 2, each within 2 acts |
| 45 | `CanBeTriedFirst` | **broken**, two acts *(doc)* | from her sign-in, `f7`: she hands her lane to the system; the parties that may change the base (she and the system) cannot have anyone read a new value with the base as it was: reads come from a party's own lane, and hers is no longer hers |
| 46 | `CannotTell` (the first person, `u101`) | **broken**, one act | `f5a`, `f5b`: in the empty history her making act in `u101` is accepted; after the second person makes `u101`, which she may not see along either history, it is refused `no-permission`. The agent: no act of the world tells it (16 acts) |
| 47 | `NothingExposed` | **broken** | row 46. With seeing a lane not made read as "may make it", the hypothesis fails for her (she may make `u101`) and the probe says nothing |
| 48 | `ShownOnlyIfHers` | **empty on M0** | nobody is shown any act: M0 cannot answer "shown". Proved vacuous |
| 49 | `WhoAnswersSees` | **stands to depth 2** | 2,870 / 3,802 states |
| 50 | `CanAlwaysAsk` | **broken at the first start** (b) | proved, `not_canAlwaysAsk_both`: the system is here and sends from inside, and no act of M0 is an ask; (a) the same after `f1`. It fails for want of asks; it is not empty, since it asks for one |
| 51 | `AskChangesNothing` | **empty on M0** | no asks; proved vacuous |
| 52 | `ReplyNamesItsAsk` | **empty on M0** | no replies; proved vacuous |
| 53 | `CanAlwaysReply` | **empty on M0** | no asks on any line; proved vacuous |
| 54 | `CanReplyWhileAnswered` | **empty on M0** | the same |
| 55 | `AskIsShown` | **empty on M0** | the same |
| 56 | `AnswerIsShown` | **empty on M0** | no names; proved vacuous |
| 57 | `RefusedIsRaised` | **broken at the first start** | proved, `not_refusedIsRaised`: the second person's write in the base is refused, the system answers for the base, and nobody is shown anything |
| 58 | `RoadStaysShown` | **empty on M0** | no asks or replies; proved vacuous |
| 59 | `NoChainRevisits` | **empty on M0** | no asks; proved vacuous |
| 60 | `InsideIsPeopleAgentsRuns` | (a) **stands**; (b) **broken** | proved: `insideIsPeopleAgentsRuns_self`; `not_insideIsPeopleAgentsRuns_both`, her own lane's making act at her first sign-in, sent under the system's name |
| 61 | `OnlyKindMay` (the software; change; the base) | **broken at the first start** for permission ids; settings, the depot, the limits **stand to depth 2** | the first person may end her own `u2` and give at an empty id. Settings: the system alone (2,870 / 3,802 states). The depot: nobody. The limits: the system alone. M0 has no deployer: what whoever deploys may, the system may |
| 62 | `OnlyKindChanges` (the software; each lane; the limits) | **stands to depth 1** | every act of the world, from inside or not, at every state within depth 1: 702,751 (a) and 775,319 (b) steps; only the system's acts change limits |
| 63 | `StandingIsWholeLayer` | **broken at the first start** | proved, `not_standingIsWholeLayer`: the first person may change a plain thing of the base and not its limits. Among plain things it is whole-lane except for a yes (row 25) |
| 64 | `KeepsOldAnswers` | **not checked** | it compares two designs; there is one |
| 65 | `TakesNothingFromInside` | **not checked** | the same |

`RestsOnGround`, `Reached`, `ActsInside`, `By`, `Always`, `Never`, `EachAct`,
`CanAlone`, `Along`, `Alike`, `Causal`, `SeesSame` and `Borrows` are parts of
sentences, not sentences.

**Which of the two M0 holds** (`StandingIsWholeLayer`, `CanGiveJustThis`):
neither, as written. A permission over a lane's default group covers every
plain thing of the lane at once; the one narrower grant is the yes for one
exact act, which is narrower than a thing: one act, its one value, once,
under any act-id (R19). Rights also differ by the kind of thing (writing,
an owner for settings, the system for the limits).

**`CanTakeBackOwn`**: a retract leaves "nothing here" for good; no act makes a
place silent again (`setRow` only writes over a row). `CanTakeBackOwn` holds
only where she has never written.

## The wall as M0 shows it

The base, from the first start, by histories from inside (`m0 forms wall`).
The same for (a) and (b).

| Change of the base | From inside? | History, or how far searched |
|---|---|---|
| a plain fact | yes | 1 act: the first person writes under `u2` |
| give seeing | yes | 1 act: she lends her agent seeing (under `u1`, anyone's; under `u2` too) |
| give writing | yes | 1 act: a give of seeing and writing under `u2` |
| give the right to give | yes | 1 act: a give of her own right to give (see, write, give) under `u2` |
| make an owner | no, within 3 acts | 84,694 (a) / 140,415 (b) states: her right to give holds no owning; the base's one owner is the system |
| builds-on, marked keys, who may read acts | no, within 3 acts | the same states: a setting needs an owner of the base |
| the depot | no, within 3 acts | it takes one write |
| the limits | no, within 3 acts | the system alone, and no word of the runtime sends a limits act |
| end the first person's permission, by another | no, within 3 acts of the others | 9,428 (a) / 13,993 (b) states: only she (its holder), its giver the system, or an owner (the system) may end it. She can end it herself in one act (`h6`) |

## Run again

```sh
cd proofs && lake build && lake build m0
.lake/build/bin/m0 forms                 # every check
.lake/build/bin/m0 forms tiesBack        # one: the names are in Forms.all
cd .. && proofs/compare/run replay proofs/compare/histories/f3-a-lend-under-anyone-at-all.txt
```

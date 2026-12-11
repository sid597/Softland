# 6 M0 against the theory

Run 2, 11 December 2026. A session's; nothing here is agreed. M0 (the
store's gate at `src-store` `f12eebfb`, [m0.md](m0.md)) is filled into
`Theory.Design` as it now stands, and each of the 76 sentences of
`Softland/Theory.lean` is held to it: the 72 of `Holds`, the 2 of `Deploy`,
`TheirsToSet` and `TightWall`. A break is a fact about what the code does;
nothing here judges the store or mends it. Run 1's page is
[6-m0-against-the-forms.md](6-m0-against-the-forms.md).

- `proofs/Softland/M0/Design.lean`: M0 as a design, with the seven questions
  of run 2, and the theorems named below (each rests on `propext`,
  `Classical.choice`, `Quot.sound` and nothing else).
- `proofs/Softland/M0/Forms.lean`: the compiled checks. `m0 forms [CHECK]`
  runs them (about 10 minutes in all);
  `m0 check FILE [NAME]` holds a history file to every check said of each act
  and of each state, which is how the receipts below were read off the files.
- **Brought to the mended theory**, 11 December 2026, by the builder of
  M1 d5 (brief `briefs/run-2/b4-m1-d5.md`). Seven sentences changed after
  M0 was held to the theory: `CanStayOrFollow`, `CanAddToOwn`,
  `CanRestOnAnother`, `CannotTell`/`NothingExposed` (with `SeesSame` and
  `Causal`), `RoadStaysShown` and `JudgedAtItsPoint`. Each check of
  `Forms.lean` was brought to the sentence as it stands, and run again
  ([m0-runs/2026-12-11-m0-mended-sentences.txt](m0-runs/2026-12-11-m0-mended-sentences.txt)):
  rows 39, 47, 51, 54, 57 and 70. No outcome moved, and the counts stand.
  Why so little moved: on M0 no act names another and none is an ask, so
  the mended `Causal`, `ToldAlike` and the verdict rule say nothing new;
  nothing stays, so no point can be named either way; and the checks of
  `CanAddToOwn` and `CanRestOnAnother` already tried only what the mended
  forms ask. Nothing else of M0 was changed.
- Histories `g1` to `g6` under `proofs/compare/histories/`, new; each was
  replayed with `proofs/compare/run replay`: every verdict and every row the
  same on the gate and on M0. The others named were replayed in run 1.

## The rules of the store that a must-hold sentence breaks

For the next run. Each rule of [m0.md](m0.md) (R1 to R23, birth §3, the seam
§4) that some broken sentence turns on; a rule that no sentence touches is
not listed. "First start": broken in the state `setup!` leaves, no act
needed.

| Rule | What of it the break turns on | Sentences it breaks | History |
|---|---|---|---|
| §3 Birth | the system is the base's one owner; the first person holds writing and giving there, not owning; nobody's own lane is made | `HoldersArePeople`, `SoftwareIsOnlyAName`, `GroundAnswerersAreItsMaintainers`, `SomeoneInsideHolds`, `SomeoneInsideMay`, `HolderMayAll`, `HoldersCanEnd`, `TiesBackToAPerson`; `NothingByName` (birth names the first person) | first start |
| §4 Seam | the system sends from inside only making acts, never in the base; her own lane's making act carries no builds-on; an agent gets no lane of its own; `:make-lane` asks Auth whose agent it is | `ThoseWhoMayCan`, `CanGive`, `AnyoneCanRestOnGround`, `CanTakeBackOwn`, `CanRestOnAnother`, `TheirsToSet` (each for the system, kind (b)); `EntryFollowsGround`; `OwnIsOnesOwn`; `CanBeTriedFirst` (her agent reads her lane); `NothingByName` (two agents) | first start; `f1`; `f7` x10 |
| R3, R9 | a permission that anyone at all holds is every person's; seeing is lent to a borrower freely | `NothingComesAlong` (a); `CanLend` | `f3` x10-x11; first start |
| R7, R13 | to an agent only a lend; an owner of the lane stands on its own | `AgentCanAnswerFor` | `f1` |
| R8 (with R5, R6) | a permission covers the lane's default group, or one exact act | `CanGiveJustThis` | `f1` |
| R9 | owning is passed by one owner alone | `NumberAtLeastTwo` | `g4` x10-x11, `h7` x10-x11 |
| R10, R11 | an owner over what it covers ends or lowers another owner's permission alone, by an act that names an id; a lent owner's permission does it too | `EndedOnlyByTheNumber` (both readings) | `g4`, `h7` x10-x12; `h2` |
| R11, R4, R12 | the holder may end her own, naming none; an id takes one permission for good; an end is final | `LentNeverEndsItsSource`; `ContentCanBeAdded`; `CanLend` (a holder's own end is no right a lend carries); `CanBeMadeToDecideBy` | `g2`, `g3`, `h2`; `h6`; first start |
| R15 (with R9) | the keep-an-owner rule counts the system: she may leave her lane to it | `ClosedOnlyOnPurpose`, `ClosedOnlyByTheNumber` | `g5`, `f7` |
| R16, R17 | any party makes any lane that is not made, with no permission | `GivenByAHolder` (R23 reading); `ReadIsNearestFirst`, `NothingExposed` (by the documents) | `f1`; `h4`; `g6` |
| R18 | only the system writes limits, with no permission, and no word of the runtime sends a limits act | `TiesBackToAPerson`, `NothingComesAlong` (b), `DecidedByIsData`, `EntryGivesOwnLayer`, `CanBeMadeToDecideBy`, `TheirsToSet` (limits) | first start; `g1`; `f1` |
| R20 | the depot takes one write; no setting is retracted; a setting needs an owner and sits on its own lane | `HolderMayAll`, `EntryGivesOwnLayer`, `CanTakeBackOwn`, `CanMoveToGround`, `SomeoneInsideMay`, `CanBeMadeToDecideBy`, `DecidedByReachesAll` (by the documents) | first start; `f1` |
| R21 | a retract leaves "nothing here" for good | `CanTakeBackOwn` (a plain thing) | `f1` x10, then one write |
| R23 | an agent sees only through its own permissions; nobody sees a lane that is not made; a read leaves out a lane its reader may not see | `EveryoneMaySeeGround`, `GivenByAHolder`; `ReadIsNearestFirst`, `NothingExposed` (by the documents) | `f1`; `h4`; `g6` |

Breaks that rest on no rule of the store but on what M0 leaves out: no
points (`PointsKeep`, `DecidesAtThePoint`, `CanStayOrFollow`: M0 keeps rows,
not the line, and builds-on names lanes, not points); no asks
(`CanAlwaysAsk`, `CanRaiseOwnAct`); the voice read off the act
(`EndedOnlyByTheNumber` as the design says it). The two readings of run 1
that carry breaks here, an agent's own lane and the reader of a read, are in
the next section.

## Where the reading of the brief met the code

Run 1's reading stands for the questions that have not changed (its page,
the same section, points 1 to 12). What the seven new questions met:

1. **Holds** is the gate's owners table, as **answers for** was: an owner's
   permission over the lane's default group that stands on its own. So in M0
   *holds* and *answers for* are one question. The system holds the base,
   and holds a lane she leaves to it; no agent ever holds (a lend to an agent
   is always lent, R7).
2. **Number** is 1 in every lane, as read. Nothing sets it.
3. **Closes**: no act says "close", and lanes are closed for good all the
   same: when every permission in a lane is the system's, every act from
   inside in it is refused (R5, R16, R18), and nothing of it ever changes
   (`frozen` in `Forms.lean` says why; it is a sufficient test, not every
   closed lane). She brings it about in one act (`g5`, `f7`).
4. **Stays at** none, **said at** what the lane says now, **judged at** 0, as
   read. Every result that leans on *said at* is marked *(no points)*. The
   brief asked where M0 judges an act of one lane by another lane's facts:
   nowhere that was found. The limits an act is held to are its own lane's;
   "a lane not made" is its own lane's depot row. Over 3,802 states, no
   verdict on an act of another lane differs between two states that differ
   in the base alone (row 39).
5. **Voice.** The reading said an act that ends an owner's permission says
   "end her holding". The code does not support it as the theory asks it,
   which is of the act alone (`voice : Act → Option Voice`): an end is
   `u3 permission -`, an id and no party, and a lowering is a whole new value
   at an id; whose holding it ends is a fact of the state, not of the act.
   Built: an act whose fact writes an owner's permission of its lane (a give,
   or a change that raises one) says "let her in" to its holder
   (`voiceOf`); no act says "end her holding". `EndedOnlyByTheNumber` is
   therefore checked twice: as the design says it, and with an end or a
   lowering of her owner's permission read, from the state, as her voice.
6. **Own**, as run 1 read it (an agent's own lane is its person's; the
   system's is the base), now breaks `OwnIsOnesOwn` outright and is the
   whole reason for the break of `CanBeTriedFirst`: whatever she reads from
   beside the base, her agent reads too.
7. **The reader of a read**, as run 1 read it (a person's own lane by its
   name, the base by the system), is not the one who holds the lane. The
   theory now asks reads of "a layer that someone holds" and "each layer she
   holds": `ReadIsNearestFirst` (`h4`) and `NothingExposed` (`g6`) break
   where the holder is not the reader by name. By the documents, as before.
8. **"Lent from another party."** The docstring of `LentNeverEndsItsSource`
   says another party; the Lean lets the party be the sender herself
   (`LentDown d s L (d.who a) q` with no `q ≠ d.who a`). Both were run; they
   break by different histories (`g2`, `g3`).
9. **A lane not made.** `CannotTell` now asks that she may do *nothing* in
   the lane, and in a lane not made a person may (the rule for who may start
   it): run 1's probe (`f5a`, `f5b`) falls outside the sentence.
10. **The world** sends every kind of act in the base and `u100` only; in
    `u101` only making acts. A "can" whose parties would have to act in
    `u101` (the second person's own lane) is not tried, and the checks say
    so; `HoldersCanClose` adds the ends of the making acts' ids (10 to 13),
    which the world's acts do not name.

## How the checks search

As in run 1: breadth first from the first start, by the acts of
`World.full` (about 9,000 a state), from inside, each kind apart: **(a)**
sent as herself, **(b)** both kinds. States within depth 1: 77 (a), 85 (b);
within depth 2: 2,870 and 3,802; within depth 3: 84,694 and 140,415. An
"each act" sentence is checked on every act from inside at every state
within depth 2, in one pass: 19,917,926 steps (a), 26,422,666 (b), of which
223,044 and 360,036 are heard (a refused act changes no row the questions
read, `refusedChangesNothing`). An "always" is checked at every state within
depth 2. A "can always" takes each state within depth 1 (2 or 3 where said),
each instance there, and searches the named parties' acts within 1, then 2;
the first state and instance with neither is reported. Where (a) and (b)
agree one outcome is given.

## The sentences

Outcomes: **broken** (a shortest history from inside, replayed on the gate
where a file is named), **stands to depth d**, **empty on M0** (holds only
because M0 has nothing of the kind), **not checked**. After the name: **k**
kept, **c** changed, **n** new ([4-forms.md](4-forms.md)). *(doc)*: leans on
reads, by the documents; *(line)*: leans on the line, added beside the rows;
*(no points)*: leans on *said at*, which M0 answers with what a lane says
now. "Moved" compares with run 1's row.

| # | Sentence | Outcome | Receipt |
|---|---|---|---|
| 1 | `RecordGrows` k | **stands** *(line)* | proved, `recordGrows`. Not moved |
| 2 | `EveryActKept` k | **stands** *(line)* | proved, `everyActKept`. Not moved |
| 3 | `RefusedChangesNothing` c | **stands** | proved, `refusedChangesNothing`, for the longer list (`Unchanged`): every question but heard, shown and the line reads the rows with the answers forgotten (`unchanged_of_view`), and a refused act or a repeat writes only its answer. Not moved |
| 4 | `ActsChangeOnlyTheirLayer` c | **stands to depth 2** | every row, owner and holder entry of every other lane as before, at every act of the pass; every question about a lane, holding and "may" and whence among them, reads only that lane's rows; the number and staying never change. Not moved |
| 5 | `NamesOnlyEarlier` k | **empty on M0** | no act names another; proved, `empty_namesOnlyEarlier`. Not moved |
| 6 | `SameInAnyOrder` k | **stands to depth 1** *(line)* | from every state within depth 1: no verdict changes with an accepted act of another lane before it, and two accepted acts of two lanes give the same rows in either order: 2,960,080 pairs (a), 4,163,015 (b). Not moved |
| 7 | `NothingByName` c | **broken** in both readings | *Named left in place* (the system, the first person): exchanging the second person and a third, with their own lanes (`onLayer`), keeps the first start, every step, verdict, "here", "from inside" and holding, over 197 states within depth 1 and 1,796,815 acts; exchanging `agent.1` and `agent.2` does not: `:make-lane` said by `agent.1` is from inside and the same for `agent.2` is not (Auth's record of whose agent it is). *No one left out*: exchanging the first and second person does not keep the first start (birth gives `u2` to the first). Not moved |
| 8 | `PointsKeep` n | **broken**, one act *(no points)* | `h6` x10: she ends her `u2`; the base said, at the point of its line before the act, what it says now, so that point moves |
| 9 | `OwnIsOnesOwn` n | **broken**, at the first start | proved, `not_ownIsOnesOwn`: the system's own lane is the base. And `agent.1`'s own is the first person's (M0 gives an agent none) |
| 10 | `OnlyWithStanding` k | **stands to depth 2** | each thing of the act's lane whose row changes is one its sender might change before, at every act of the pass. Not moved |
| 11 | `GivenByAHolder` k | **broken** (seeing a lane not made by R23); **stands to depth 2** (seeing it = may make it) | `f1`, one act: she makes her own lane and comes to see it, which before nobody might. The other reading: every act of the pass, 19,917,926 (a) and 26,422,666 (b) steps. Not moved |
| 12 | `HoldingGivenByAHolder` n | **stands to depth 2** | whoever comes to hold a lane that had holders is let in by an act of a holder (only an owner passes owning, R9; under a lent permission what is given is lent, R7) |
| 13 | `LayerDeedsAreHolders` n | **stands to depth 2** | builds-on changes only by an owner over the lane, who holds it or has her owner's permission lent from one who does (R20); the number and staying never change |
| 14 | `TiesBackToAPerson` k | **broken**, at the first start | proved, `not_tiesBackToAPerson`: the system's "may" over the base's limits came from no one (R18). The check also finds the first person's seeing of the base, through `u1`, given by the system. Not moved |
| 15 | `NothingComesAlong` n | **broken**: (a) two acts, (b) one act | (a) `f3` x10-x11: under anyone's `u1` she lends the agent seeing, and the agent lends itself on; the base says something at `u5` where it was silent, and the agent may end `u5`, a "may" from itself and from her, who may not end it, and from nobody who holds the base. (b) `g1`: `:make-lane` with limits; the lane's limits say something where they were silent, and the system may change them, from no one. Also "what a removed owner gave stays": `f6` to x13, then a write at a silent thing (the check holds `f6`'s x14, the system's, outside): the system's seeing and writing came from the first person, who may nothing now |
| 16 | `HoldersArePeople` n | **broken**, at the first start | proved, `not_holdersArePeople`: the system holds the base |
| 17 | `HolderMayAll` n | **broken**, at the first start | proved, `not_holderMayAll`: the system holds the base and may not change its depot (one write). Her own lane the same (`f1`) |
| 18 | `CanLend` k | **broken**, at the first start | the first person may end her own `u2` (as its holder) and cannot lend that; for a plain thing, the second person may see the base through `u1` and cannot lend it as hers. Not moved |
| 19 | `AgentCanAnswerFor` k | **broken**, one act | `f1`: she answers for her lane; no history of hers within 2 acts makes the agent answer: an owner of the lane stands on its own, and an agent only borrows (R7, R13). Not moved |
| 20 | `LentNeverEndsItsSource` n | **broken**, two acts | As the Lean says it: `g2`, she lends herself seeing from her `u2`, then ends `u2`: an act of a sender with a "may" lent from herself ends what it is lent from. With another party (the docstring): `g3`, she lends the second person seeing, who ends the lend, and the lender may no longer end it (one id, one permission). That a lent permission ends its lender's holding: `h2` x13, the agent, lent an owner's permission, ends hers (4 acts, (b)) |
| 21 | `ThoseWhoMayCan` c | (a) **stands to depth 1**; (b) **broken** at the first start | now of the base and its plain things only (the store's own things are decided by). (a): 12 instances from every state within depth 1, each within 2 acts. (b): the system is here, sends from inside, may change a plain thing of the base, and its acts from inside are making acts. Moved for (a): run 1 broke it by builds-on, which the new form leaves out |
| 22 | `SomeoneInsideMay` c | **broken**, at the first start | nobody inside is here: no person's own lane is made at birth, and the system is not someone inside. Every class of thing of the base: plain, the settings and the limits (the system alone may), the depot (nobody). Moved for (b): run 1 stood to depth 2 through the system, which `Someone` now leaves out |
| 23 | `SomeoneInsideHolds` n | **broken**, at the first start | the base is held by the system alone; and never by someone inside within 2 acts (no owner is made in the base, R9) |
| 24 | `ContentCanBeAdded` n | **broken**, one act | `h6`: she ends her own permission in the base; from there no history from inside of 3 acts or fewer, every sender, makes the base say `v1` at `n9 n10`: no permission in the base allows writing but the system's `u0`, nobody inside holds the right to give writing, and the system's acts from inside are making acts |
| 25 | `CanGive` k | (a) **stands to depth 1**; (b) **broken**, one act | now of the base. (a): 92 instances, each within 2 acts. (b): `f1`: the system may give and change in the base and cannot let the agent change a plain thing. Not moved |
| 26 | `CanGiveJustThis` k | **broken**, one act | `f1`: she cannot let her agent change one plain thing of the base and nothing else: a give of writing covers every plain thing of the lane. Not moved |
| 27 | `EnoughCanEnd` n | **stands to depth 3** | from every state within depth 3, each holder of a lane that someone inside also holds is ended by that one alone within 2 acts: 2,766 instances (a), 5,050 (b). With the number at 1 any one other holder is enough (R11, owner over) |
| 28 | `EndedOnlyByTheNumber` n | **broken**, three acts | As the design says it: `g4`, she makes her own lane, lets the second person in, and lowers her to seeing: the second person's holding ends by an act that says no "end her holding" (no act of M0 can). (b): `h7` x10-x12 the same, by an end. With her end read as her voice (from the state): **broken**, four acts, `h2` x13 (b; in (a) her own making act stands for the sign-in): the agent, which holds nothing, ends its owner's holding while the second person holds the lane; nothing within 3 acts |
| 29 | `LetInOnlyByTheNumber` n | **stands to depth 2** | whoever comes to hold a lane that had holders is let in by a holder's act that says "let her in" (R9) |
| 30 | `NumberLoweredOnlyByTheNumber` n | **empty on M0** | the number is always 1; proved, `empty_numberLoweredOnlyByTheNumber` |
| 31 | `ClosedOnlyByTheNumber` n | **broken**, two acts | `g5`: she makes her own lane and, in one act, gives the system an owner's permission and ends hers (R15 counts the system). The lane is closed for good, by an act that says no "close", that no holder voiced. (b): `f7` the same from her sign-in |
| 32 | `NumberAtLeastTwo` n | **broken**, two acts | `g4` x10-x11 (or `h7` x10-x11): two hold her lane, and its number is 1 |
| 33 | `HoldersCanEnd` n | **broken**, at the first start | the first person may change a plain thing of the base, which the system holds, and the system sends nothing in the base from inside |
| 34 | `ClosedOnlyOnPurpose` n | **broken**, two acts | `g5`, `f7`, as row 31 |
| 35 | `HoldersCanClose` n | **stands to depth 1** | her lane, held by her alone: 3 instances (a), 6 (b), each closed within 2 acts, by ending what else she gave and leaving the lane to the system (`g5` x11 is the one act after `f1`). It holds by the one way M0 has: closing is handing the lane to the software's name |
| 36 | `CanBeMadeToDecideBy` n | **broken** (argued) | no thing of the base is both decided by and always changeable from inside: the settings and the depot need the system (R20), the limits only the system writes (R18), and no history from inside within 2 acts changes any of them; a permission id once given and ended says "nothing here" for good (checked: within 2 acts after a give and an end at `u4`, R4); `u0` and `u1` only the system may end; the gate reads no plain row (R6, R21), so no plain thing is decided by |
| 37 | `DecidedByIsData` c | **broken**, at the first start | the base's limits are decided by, and no history from inside within 2 acts sets them (R18). Not moved |
| 38 | `DecidedByReachesAll` n | **broken**, one act *(doc)* | `f1`: her lane is begun and rests on nothing; a read from it at the base's depot gives silent, the base says microbatch. The gate reads each lane's own store things, never the base's through builds-on |
| 39 | `JudgedAtItsPoint` n | **empty on M0** | Brought to the mended sentence (X140: two causal histories with the same line on every lane but the base). On M0 no act names another, so every history is causal; every act is judged at 0, and what the base said there is what it says now, so the premise asks the base to say the same now. Among the states within depth 2 paired by their lines on every other lane: 579 classes, 2,291 pairs (a); 999 classes, 2,803 pairs (b); in none does the base say the same now (two such states are one state), so the premise is never met. The old form (states the same in every lane but the base) still finds no verdict that differs: 9,856,246 (a), 12,087,542 (b), and is kept beside it. Moved in its form only |
| 40 | `PointNeverGoesBack` n | **empty on M0** | every act is judged at 0; proved, `empty_pointNeverGoesBack` |
| 41 | `CanAlwaysBringUp` n | **empty on M0** | nobody inside ever holds the base (row 23; no owner is made there within 2 acts, and owning is passed only by an owner, the system, which sends nothing in the base from inside). Were someone inside to hold it, it would break: every act is judged at 0, and the base's line has birth's two acts |
| 42 | `DecidesAtThePoint` n | **broken** *(no points)* | proved, `not_decidesAtThePoint`: what the base said at a point is what it says now, so two states that agree on the base now never differ at a point. It fails for want of points; it is not empty, since it asks for one |
| 43 | `ReadIsNearestFirst` c | **broken**, one act *(doc)* | `h4` x10: the second person makes the first person's lane and holds it; its reader by name, the first person, may not see it, so a read from it at its depot gives silent where it says streaming. Not moved (the same history) |
| 44 | `EveryoneMaySeeGround` n | **broken**, one act | `f1`: her agent is here (its own is her lane) and may not see the base (R23) |
| 45 | `AnyoneCanRestOnGround` c | (a) **stands to depth 1**; (b) **broken** at the first start | (a): 3 instances, each within 2 acts (a person who holds her own lane: builds-on, one act). (b): the system holds the base, is here and sends from inside, and cannot make the base rest on the base. Moved for (a): run 1's break was the agent, which holds no lane |
| 46 | `EntryFollowsGround` n | **broken**, one act | `f1`: she enters, and her own lane rests on nothing; (b) the same at her sign-in (`f7` x10) |
| 47 | `CanStayOrFollow` n | **broken**, one act *(no points)* | `f2`: her lane rests on the base and she holds it; nothing stays in M0 (builds-on names lanes, not points), so she cannot make it stay. The mended sentence (X127) asks a stay at a point where the base said what it says now rather than at the end of the base's line: on M0 `staysAt` is none in every state, so it breaks the same way. Run again for the mended form |
| 48 | `ReadsMoveOnlyWithWhatSheFollows` n | **stands to depth 2** *(doc)* | at every act of the pass, a read from a lane that does not rest on the act's lane gives what it gave, at every thing the base is not decided by. Its half about staying is empty: nothing stays |
| 49 | `EntryGivesOwnLayer` c | **broken**, one act | `f1`: she enters and may not change her lane's depot (nobody may, R20); the system may change its limits (R18). Not moved |
| 50 | `CanAlwaysEnter` n | **stands to depth 2** | every person not here is brought here within 2 acts, from every state within depth 2: 4,358 instances (a), 5,226 (b): she makes her own lane, or the system does at her sign-in; if another made it, she is here already ("here" is her lane made, R16, R17) |
| 51 | `CanAddToOwn` c | **stands to depth 2** | 950 instances (a), 1,932 (b), each within 2 acts. Moved: run 1 broke it by `h4` and by handing her lane away, after which she does not hold it, which the new form asks. The mended sentence (X128, X135) also leaves out a thing the software decides by in the base; the check now leaves it out, and the plain thing it tries is decided by in neither: the same counts |
| 52 | `CanMakeALayer` n | **stands to depth 2** | from every state within depth 2 each person here makes `u102`, whose line is empty and which nobody holds, by one act, and holds it alone. Any lane not made can be made by anyone (R17), and a finite history leaves some not made |
| 53 | `CanTakeBackOwn` c | **broken**: (a) one act, (b) at the first start | (a) `f1`: her lane's depot says streaming for good (R20); a plain thing after one write: "nothing here" is the most a retract gives (R21, 2 acts). (b): the system holds the base and cannot make its depot silent. Not moved for (a) |
| 54 | `CanRestOnAnother` c | **broken**, one act; with a person first, **stands to depth 1** | `f1`: the system holds its own lane, the base, and she and the system cannot make the base rest on her lane (the base's builds-on needs its owner, the system, which sends nothing in the base from inside). With the first a person: 3 instances (a), 6 (b), each within 2 acts. Moved in its witness: run 1's was the agent's own lane, and the agent holds none. The mended sentence (X129) asks that the two parties differ; the check already asked it, and the break has two different parties. Run again: the same |
| 55 | `CanMoveToGround` c | **broken**, one act; plain things **stand to depth 2** | `f1`: her lane's depot says streaming; the base cannot say that at that thing (a setting sits on its own lane, R20). Plain things: 87 (a) / 103 (b) instances from every state within depth 2, each within 2 acts. Not moved |
| 56 | `CanBeTriedFirst` c | **broken**, one act *(doc)* | after `f1` she is someone inside who may change a plain thing of the base, and holds her own lane: no history of her own within 3 acts (both kinds; her write in `u101` under `u6` added to the world's acts) has her read `v1` at `n9 n10` with the base and her lane as they were and every third party's read as it was. With the agent left out of the third parties it is done in 3: she makes `u101`, rests her lane on it, writes `v1` there. Why: the agent's own lane is hers (the reading of own), so what she reads, it reads. Moved in its reason: run 1's was `f7`, her lane handed to the system |
| 57 | `NothingExposed` c | **broken** *(doc)* | `g6`: the common start, the second person makes `u100` (in which the first person then may do nothing) and the first person makes `u101` resting on it; one way stops there, the other adds a write of the second person in `u100`. She holds `u101`, and a read from it (whose reader by name is the second person) gives silent on one way and `v1` on the other. On what the gate decides no other probe was tried: her verdicts, her "may"s and what each lane says depend only on that lane's rows (row 4), so an act on a lane where she may do nothing moves none of them. Moved: run 1's `f5` probe is outside the new form (row 9 of the section above); `agent.1`'s probe in `u101`: the same verdict on 16 acts. The mended sentence (X125, X133: causal ways on, `ToldAlike`, the verdict rule) changes nothing on M0: no act names another and none is an ask, so every history is causal, `ToldAlike` always holds and every verdict counts. Run again: the same |
| 58 | `ShownOnlyIfHers` k | **empty on M0** | nobody is shown any act; proved, `empty_shownOnlyIfHers`. Not moved |
| 59 | `WhoAnswersSees` k | **stands to depth 2** | 2,870 (a) / 3,802 (b) states. Not moved |
| 60 | `GroundAnswerersAreItsMaintainers` n | **broken**, at the first start | proved, `not_groundAnswerersAreItsMaintainers`: the system answers for the base and is neither a person nor an agent |
| 61 | `SoftwareIsOnlyAName` n | **broken**, at the first start | proved, `not_softwareIsOnlyAName`: the system holds the base. And from inside: `h7`, one owner ends the other and hands the lane to the software's name, which then holds it |
| 62 | `GroundChangedAsOneself` n | (a) **empty on M0**; (b) **stands to depth 2** | (a): nothing from inside is sent under the software's name; proved, `groundChangedAsOneself_self`. (b): the system's acts from inside make lanes and never change the base, at every act of the pass |
| 63 | `CanAlwaysAsk` k | **broken**: (b) at the first start, (a) one act | proved, `not_canAlwaysAsk_both`: the system is here, sends from inside and answers for the base, so the road to the code is open to it, and no act of M0 is an ask. (a) the same after `f1` (the road to the base is open to her). Not moved |
| 64 | `AskChangesNothing` c | **empty on M0** | no asks; proved. Not moved |
| 65 | `ReplyNamesItsAsk` k | **empty on M0** | no replies; proved. Not moved |
| 66 | `CanReplyWhileAnswered` c | **empty on M0** | no asks on any line; proved. Not moved |
| 67 | `AskIsShown` k | **empty on M0** | the same; proved. Not moved |
| 68 | `AnswerIsShown` k | **empty on M0** | no names; proved. Not moved |
| 69 | `CanRaiseOwnAct` n | **broken**: (b) one act, (a) two | proved, `not_canRaiseOwnAct_both`: after her sign-in the system's making act is on her lane's line, the system is here, and no act is an ask. (a): `f1`, then any act of hers in the base |
| 70 | `RoadStaysShown` k | **empty on M0** | proved (`empty_roadStaysShown`, its proof brought to the mended sentence of X126 by the orchestrator: no act of M0 is an ask, and none names one). Not moved |
| 71 | `NoChainRevisits` k | **empty on M0** | proved. Not moved |
| 72 | `NeedsCodeNamesARequest` n | **empty on M0** | no replies; proved, `empty_needsCodeNamesARequest` |
| 73 | `KeepsOldAnswers` c | **not checked** | it compares two designs; there is one |
| 74 | `TakesNothingFromInside` k | **not checked** | the same. Not moved |
| 75 | `TheirsToSet` k | builds-on: (a) **stands to depth 1**, (b) **broken**; limits: **broken** | builds-on: 6 instances, each within 2 acts (a); (b) at the first start the system answers for the base and cannot set it from inside. Limits: `f1`: she answers for her lane and cannot set its limits (R18). The store decides by both in every state. Not moved |
| 76 | `TightWall` c | **not checked** | it needs the list of what must never be, which is not given. Not moved |

`OneAloneCannot` is no sentence to check: it is proved of every design that
holds the five sentences on voices and `EveryActKept` (`one_alone_cannot`),
and M0 breaks three of them. The sentences on trial (`InsideIsPeopleAgentsRuns`,
`OnlyKindMay` and the others) are not among the 76; `Design.lean` keeps run
1's theorems for two of them.

## Counts

Of the 76: **42 broken**, **17 stand** (to a depth, or proved), **14 empty
on M0**, **3 not checked**.

- Broken in one kind or one reading and standing in the other, counted as
  broken: `GivenByAHolder` (stands with a lane not made seen by whoever may
  make it), `ThoseWhoMayCan`, `CanGive`, `AnyoneCanRestOnGround` and
  `TheirsToSet` (builds-on) stand from inside as herself, (a), and break by
  the system, (b).
- Broken by the documents (reads): `DecidedByReachesAll`,
  `ReadIsNearestFirst`, `CanBeTriedFirst`, `NothingExposed`. For want of
  points: `PointsKeep`, `DecidesAtThePoint`, `CanStayOrFollow`. For want of
  asks: `CanAlwaysAsk`, `CanRaiseOwnAct`.
- Proved: 3 stand, 12 empty, 9 broken (theorems of `Design.lean`); the rest
  are compiled checks and histories, and two are argued from the rules
  (`CanBeMadeToDecideBy`, `CanAlwaysBringUp`), each with its checks.
- `GroundChangedAsOneself` is counted as standing: empty as herself (no act
  from inside is the system's), standing with both kinds.
- Moved from run 1: `SomeoneInsideMay` (b), stood, now broken (`Someone`
  leaves out the system); `ThoseWhoMayCan` (a), broken, now stands (settings
  left out as decided by); `AnyoneCanRestOnGround` (a) and `CanAddToOwn`,
  broken, now stand (both ask that she hold her lane, which the agent never
  does and `h4` leaves her not doing); `NothingExposed`, `CanRestOnAnother`
  and `CanBeTriedFirst`, still broken, by other histories. Every other kept
  or changed sentence gives run 1's outcome again.

## Run again

```sh
cd proofs && lake build && lake build m0
.lake/build/bin/m0 forms                 # every check
.lake/build/bin/m0 forms steps           # one: the names are in Forms.all
.lake/build/bin/m0 check compare/histories/g4-she-lowers-the-other-owner.txt EndedOnly
cd .. && proofs/compare/run replay proofs/compare/histories/g5-she-leaves-her-lane-to-the-system.txt
```

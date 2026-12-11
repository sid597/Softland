# 6 — M1 against the theory

RUN 2, 11 December 2026. M1 of [m1.md](m1.md) at **d4** built as a Lean
machine, filled into `Theory.Design`, run on the ten walks, and searched in
small worlds for a history that breaks each sentence. Brief:
[briefs/run-2/b3-m1-d4.md](briefs/run-2/b3-m1-d4.md) (d3 was built to
[briefs/run-2/b2-m1.md](briefs/run-2/b2-m1.md); its run and the judgment of its
14 breaks are [m1-runs/2026-12-11-m1-all.txt](m1-runs/2026-12-11-m1-all.txt)
and [findings/m1-breaks.md](findings/m1-breaks.md)).

The run: [m1-runs/2026-12-11-m1-d4-all.txt](m1-runs/2026-12-11-m1-d4-all.txt)
(`m1 all`, 9 min 33 s), and one world run on its own,
[m1-runs/2026-12-11-m1-d4-numberDown.txt](m1-runs/2026-12-11-m1-d4-numberDown.txt).
The five sentences that the maths side is mending were checked against
`Theory.lean` as it stood during the run (sha1 `1fe26e68`, the mended text
in place). Its report, `briefs/run-2/t2-report.md`, was not yet written. If
that text changes again, those five checks must be brought to it.

## Where the design page and a sentence could not both be met

One sentence breaks on d4 as `Theory.lean` now has it. Five others broke in
their old forms and stand in the forms the maths side is giving them; they
are listed second.

### `LentNeverEndsItsSource` breaks: an agent ends its own "may", and what it gave falls with it

World `ground`, five acts from the first start, each heard:

1. p1 enters.
2. p0 (who holds G) gives agent0 the giving of x0 of G.
3. agent0 gives p1 the giving of x0 of G (d4: whoever may give, gives).
4. p1 lends agent0 the giving of x0 of G. agent0 now has a "may" lent from p1.
5. agent0 ends its own giving of x0 of G, the one from p0 (rule 4: the one
   who has a "may" can end it).

After 5, p1 may no longer give x0: her "may" was given from agent0's, which
ended, and rule 4 says what was given from it falls. Agent0 had something
lent from p1, and its act took a "may" from her. The same break is found in
`lending` (agent0 gives p2) and in `agentGives` (with change).

**What I think is wrong: the design.** Rule 4 refuses an end "when the
sender has, in that layer, anything lent at any distance from the party whose
'may' it would end". It looks only at the party named in the act, here
agent0 itself, and not at the parties whose "may" falls with it. The refusal
should be over every party whose "may" ends in that act, the ones it falls
from included. This is not new to d4: on d3, agent0 lends run0, run0 lends
back to agent0, and agent0 ends its own lend from p0. That history is four
acts deep after a lend, and d3's worlds did not reach it. d4 lets an agent
give, so the `ground` world reaches it at depth 4.

### Broken in their old forms, standing in the mended forms

The maths side's report (`briefs/run-2/t2-report.md`) was not there when
this run was made. Its mended text was already in `Theory.lean`, and the
checks follow that text. Each old form is kept as a check beside the new one
("…, as before the mend").

| Sentence | Old form on d4 | Mended form on d4 |
|---|---|---|
| `CanAddToOwn` (X128) | broken in every world: she cannot say anything at the bound in her own layer | stands in every world |
| `CanRestOnAnother` (X129) | broken in every world: p0's own layer cannot rest on itself | stands in every world |
| `CanStayOrFollow` (X127) | broken wherever G's line ends with a repeated act. In `repeatG`, G's line ends x0=1, x0=2, x0=1, and own(p1) cannot stay at point 4. In `unentered` it is two "end p0's holding" voices; in `ground`, two equal writes; in `roadHolders`, two equal lends | stands in every world. The witness: a holder sends G an un-say of a thing that no act names, heard or refused, and stays after it |
| `RoadStaysShown` (X126) | broken in `roadHolders`: p0 and p2 end p1's holding of G after p3's ask to G, and p1 is no longer shown it. Broken in `closing`: p0 ends the seeing lent to agent0, so agent0 no longer answers for made0 and no longer sees p2's ask | stands in `road`, `entering`, `roadHolders`, `closing`; empty in the worlds with no ask |
| `NothingExposed` (X125) | broken in every world. In `ground`, p0 tells by the verdict on her give to p1 whether p1 has entered. In `road`, `roadHolders` and `closing`, whoever answers for the asked layer tells whether p1 has entered by whether her ask is shown | stands in eight worlds; empty in `resting`, `roadHolders` and `closing`. There every act after a hidden entry names that entry, so hiding it leaves a history that is not causal |

**`Causal` and the first start (resolved by the mend).** On d4 the first
person's entry is the first start's act. That act is on G's line from the
first start and is in no history. `Theory.Causal` as it stood before the mend
asked that each named act be earlier *in the history*, so no history in which
p0 makes a layer or is given something was causal. `SameInAnyOrder` was
therefore empty in `holders`, `resting`, `repeatG` and `closing`. The mended
`Causal` counts an act that is on its line at the first start, and with it
`SameInAnyOrder` stands in every world. (`causal` in `Pairs.lean` still takes
the old reading as an option, `fromStart := false`. `m1 all` no longer runs
it.)

### What the corrected second bullet does

A closed layer is not a layer before its start. In `closing`, after p0 and
p1 close made0, agent0 (still let answer) can reply to p2's ask
(`CanReplyWhileAnswered` stands). Checked by hand on the history "p1 enters;
p0 makes made0; p0 lets p1 in; p0 and p1 close made0": p0 lending run0 the
seeing of x0 is heard, and so is p1 lending agent0 the seeing of every
thing, while a write by p0 is refused. In `closing` itself agent0 already has
that seeing, so `CanLend` there holds without a lend. Built as the brief
first read ("a layer that nobody holds"), both would have broken.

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
| `Softland/M1/Main.lean` | the program `m1`: `m1 walks`, `m1 check NAME`, `m1 world WORLD`, `m1 all` |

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
the agents let answer for it. And which persons are here. d4 keeps no "shown"
with an act: who is shown it is read off the lines and who answers now.

**The acts.** Enter; write (say, retire, un-say one or more things); give;
lend; end a "may"; a voice (let in, end a holding, set the number); close;
leave; make a layer; rest on, stop resting, stay, follow; ask; ask naming an
act (a raise, or a pass-down); reply (*there*, *make here*, *needs code*);
reply *needs code* from G naming the ask put to K; let an agent answer; bring
up; and the deployed code's one more act. Each names its sender. The first
start's act, by whoever deploys, is on G's line and is never from inside. A
stay and a bring-up name an act and no place.

**What changed in the Lean from d3**, rule by rule of the page:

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
| `may` | holders: every deed; a layer before its start: the rule for who may start it (her own layer: the person herself; a made layer: any person); seeing G and K: every party; seeing a closed layer: whoever held it then; and every "may" given or lent and not ended |
| `cameFrom`, `lent` | the giver or lender of a "may" given or lent; seeing G: G's holders (for a party that does not hold G); seeing K: the first person (for any other party) |
| `answersFor` | G: a person or an agent that is here and may change a thing of G; K: whoever deploys; any other: its holders and the agents a holder let answer (while the seeing lent with it lives) |
| `asks`, `replies`, `closes`, `voice` | read off the act |
| `shown` | the act is on its line, and she sent it, or it is a heard ask put to a layer she answers for now, or it was heard and names an ask of hers |
| `decidesBy` | G at the bound, at every state |
| `holds`, `number` | the layer's holders and number |
| `judgedAt` | an act on G's line: where G's line now ends; any other: the point of its layer |

## Filled in

Where the page is silent or loose, the plainest answer that the sentences
allow; each is marked **Filled in** in `Basic.lean`. Items 1, 4 and 17 of the
d3 build are gone (d4 settles them); 20 to 22 are new.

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
12. **Passing an ask down**: anyone who is here may pass down an ask that is
    on the record (d3 also asked that her road to the further layer be open;
    d4 hears every ask of one who is here).
13. **A reply *needs code* to an ask put to a layer other than G** names only
    the ask.
14. **The deployed code's one more act** is heard when its sender may change
    some thing of its layer, and changes nothing but its line.
15. **A give or a lend of a "may" that is already there** adds nothing.
16. **The first person's own layer** is started at the first start, as at an
    entry: she holds it, and it rests on G and follows it.
17. *(d3: who is shown an act was fixed when it was put. d4 reads it off the
    present.)*
18. **A voice of one who no longer holds** stays open and counts again if she
    is let in again (the page: "counting only those who hold the layer at that
    act").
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

## The walks

All ten run on M1 d4: the compiled check (`m1 walks`) and `theorem runs`
(`Softland/M1/Runs.lean`), the latter for every party and thing where a walk
says "every" (W3, W5, W7). W9 runs across the deploy to the code that knows
one more act, and `deploy : Deploy d0 d1` is proved. `#print axioms`:
`runs` and `deploy` rest on `propext` and `Quot.sound`, `ownIsOnesOwn` on
`propext`. No walk's history changed from d3: the entries of agents were
never in a walk, and every give, let-in and making in a walk comes after the
entry it names.

## The worlds

A world names the parties that send, the layers and things the acts are
about, a history from the first start after which the search begins (`pre`),
and the kinds of act sent. From each state the search sends every heard act of
its kinds over its names; the "each act" checks also probe the refused ones at
the first two levels. The "for every" of a sentence is taken over the world's
universe: its parties, a person who never enters (p9), the software's name and
whoever deploys; G, K, every universe party's own layer, every layer touched,
and made9; the bound, the world's things and one plain thing that no act
names (x9). The six worlds of the d3 build are kept, brought to d4 (agents and
runs no longer enter in their `pre`); five are new.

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

## Each sentence

A "can" sentence is checked from every state up to the world's `canDepth`.
Each "each act", "always" and pairs sentence is checked over every state up
to the world's depth. The number in brackets is how many states or steps met
the premise. A sentence stands only where its premise was met; "empty" means
the world never met it.

**In all, of the 72 fields of `Holds`:** one is **broken**
(`LentNeverEndsItsSource`; a design break, see the first section). Five stand
only in their mended forms (`CanAddToOwn`, `CanRestOnAnother`,
`CanStayOrFollow`, `RoadStaysShown`, `NothingExposed`); their old forms break.
One is proved (`OwnIsOnesOwn`). Two stand by a witness
(`CanBeMadeToDecideBy`, `DecidesAtThePoint`). The other 63 stand to the
depths below, each in at least one world where its premise was met, and none
is empty in every world. `NumberLoweredOnlyByTheNumber` was empty in every
world of `m1 all` and stands in `numberDown`. Both sentences of `Deploy` are
proved. `LayersToSet`, said of the number, stands.

No check beside a sentence breaks. The variants that only mattered for d3's
breaks are removed, since on d4 they could not differ from their sentence:
"no give to oneself", "unstarted made layers apart", "an agent that is here",
"a person who may give", "refused acts only". The old forms of the five
sentences being mended are kept beside the new ones.

| Sentence | Outcome on M1 d4: world, depth, how often the premise was met |
|---|---|
| `RecordGrows` | stands: holders d4 (4997672), ground d3 (67055), lending d3 (4935736), resting d3 (715403), road d3 (549659), entering d3 (20766), roadHolders d3 (734838), repeatG d3 (1004612), agentGives d3 (757721), unentered d3 (1158), closing d3 (213421) |
| `EveryActKept` | stands: holders d4 (4997672), ground d3 (67055), lending d3 (4935736), resting d3 (715403), road d3 (549659), entering d3 (20766), roadHolders d3 (734838), repeatG d3 (1004612), agentGives d3 (757721), unentered d3 (1158), closing d3 (213421) |
| `RefusedChangesNothing` | stands: holders d4 (61411), ground d3 (820), lending d3 (3998), resting d3 (2445), road d3 (405), entering d3 (3323), roadHolders d3 (1057), repeatG d3 (1798), agentGives d3 (1128), unentered d3 (147), closing d3 (240) |
| `ActsChangeOnlyTheirLayer` | stands: holders d4 (4997672), ground d3 (67055), lending d3 (4935736), resting d3 (715403), road d3 (549659), entering d3 (20766), roadHolders d3 (734838), repeatG d3 (1004612), agentGives d3 (757721), unentered d3 (1158), closing d3 (213421) |
| `NamesOnlyEarlier` | stands: holders d4 (741921), ground d3 (8706), lending d3 (450390), resting d3 (275775), road d3 (341138), entering d3 (2356), roadHolders d3 (321865), repeatG d3 (497824), agentGives d3 (95314), unentered d3 (284), closing d3 (90582) |
| `SameInAnyOrder` | stands: holders d3 (3), ground d3 (2161), lending d3 (2), resting d3 (27980), road d3 (15794), entering d3 (731), roadHolders d3 (29729), repeatG d3 (34687), agentGives d3 (1), unentered d3 (109), closing d3 (9851) (with the mended `Causal`, which counts the first start's act; under the old `Causal` it was empty in holders, resting, repeatG and closing, an intermediate run) |
| `NothingByName` | stands: holders d3 (68472), ground d3 (10059), lending d3 (362212), resting d3 (18279), road d3 (34686), entering d3 (3000), roadHolders d3 (112920), repeatG d3 (25033), agentGives d3 (23007), unentered d3 (474), closing d3 (24591) |
| `PointsKeep` | stands: holders d4 (4997672), holders d4 (239908), ground d3 (67055), ground d3 (3353), lending d3 (4935736), lending d3 (90553), resting d3 (715403), resting d3 (18279), road d3 (549659), road d3 (11562), entering d3 (20766), entering d3 (1000), roadHolders d3 (734838), roadHolders d3 (18820), repeatG d3 (1004612), repeatG d3 (25033), agentGives d3 (757721), agentGives d3 (23007), unentered d3 (1158), unentered d3 (158), closing d3 (213421), closing d3 (8197) |
| `OwnIsOnesOwn` | **proved** for every code (`Softland.M1.ownIsOnesOwn`) |
| `OnlyWithStanding` | stands: ground d3 (12200), lending d3 (510068), resting d3 (198269), entering d3 (1883), repeatG d3 (225297), agentGives d3 (113046); empty: holders, road, roadHolders, unentered, closing |
| `GivenByAHolder` | stands: holders d4 (456566), ground d3 (19042), lending d3 (2373158), road d3 (21740), entering d3 (3608), roadHolders d3 (40563), agentGives d3 (204113), unentered d3 (110), closing d3 (3332); empty: resting, repeatG |
| `HoldingGivenByAHolder` | stands: holders d4 (169950), ground d3 (2494), entering d3 (2584), unentered d3 (113); empty: lending, resting, road, roadHolders, repeatG, agentGives, closing |
| `LayerDeedsAreHolders` | stands: holders d4 (159510), ground d3 (2155), resting d3 (251997), entering d3 (2584), repeatG d3 (317842), unentered d3 (85); empty: lending, road, roadHolders, agentGives, closing |
| `TiesBackToAPerson` | stands: holders d4 (239908), ground d3 (3353), lending d3 (90553), resting d3 (18279), road d3 (11562), entering d3 (1000), roadHolders d3 (18820), repeatG d3 (25033), agentGives d3 (23007), unentered d3 (158), closing d3 (8197) |
| `NothingComesAlong` | stands: holders d4 (169950), ground d3 (10434), lending d3 (391460), resting d3 (97572), entering d3 (1558), repeatG d3 (124506), agentGives d3 (75022), unentered d3 (28); empty: road, roadHolders, closing |
| `HoldersArePeople` | stands: holders d4 (239908), ground d3 (3353), lending d3 (90553), resting d3 (18279), road d3 (11562), entering d3 (1000), roadHolders d3 (18820), repeatG d3 (25033), agentGives d3 (23007), unentered d3 (158), closing d3 (8197) |
| `HolderMayAll` | stands: holders d4 (239908), ground d3 (3353), lending d3 (90553), resting d3 (18279), road d3 (11562), entering d3 (1000), roadHolders d3 (18820), repeatG d3 (25033), agentGives d3 (23007), unentered d3 (158), closing d3 (8197) |
| `CanLend` | stands: holders d2 (532), ground d2 (193), lending d2 (1829), road d2 (458), entering d2 (107), roadHolders d2 (838), agentGives d2 (757), closing d2 (464); empty: resting, repeatG, unentered |
| `AgentCanAnswerFor` | stands: holders d2 (532), ground d2 (193), lending d2 (1829), road d2 (458), entering d2 (107), roadHolders d2 (838), agentGives d2 (757), closing d2 (464); empty: resting, repeatG, unentered |
| `LentNeverEndsItsSource` | **broken** in ground, lending, agentGives; stands: road d3 (12782), entering d3 (630), roadHolders d3 (29586), closing d3 (46481); empty: holders, resting, repeatG, unentered. **Broken**: see the first section. Design |
| `ThoseWhoMayCan` | stands: holders d2 (532), ground d2 (193), lending d2 (1829), resting d1 (34), road d2 (458), entering d2 (107), roadHolders d2 (838), repeatG d2 (1059), agentGives d2 (757), unentered d2 (30), closing d2 (464) |
| `SomeoneInsideMay` | stands: holders d4 (239908), ground d3 (3353), lending d3 (90553), resting d3 (18279), road d3 (11562), entering d3 (1000), roadHolders d3 (18820), repeatG d3 (25033), agentGives d3 (23007), unentered d3 (158), closing d3 (8197) |
| `SomeoneInsideHolds` | stands: holders d4 (239908), ground d3 (3353), lending d3 (90553), resting d3 (18279), road d3 (11562), entering d3 (1000), roadHolders d3 (18820), repeatG d3 (25033), agentGives d3 (23007), unentered d3 (158), closing d3 (8197) |
| `ContentCanBeAdded` | stands: holders d2 (532), ground d2 (193), lending d2 (1829), resting d1 (34), road d2 (458), entering d2 (107), roadHolders d2 (838), repeatG d2 (1059), agentGives d2 (757), unentered d2 (30), closing d2 (464) |
| `CanGive` | stands: holders d2 (532), ground d2 (193), lending d2 (1829), resting d1 (34), road d2 (458), entering d2 (107), roadHolders d2 (838), repeatG d2 (1059), agentGives d2 (757), unentered d2 (30), closing d2 (464) |
| `CanGiveJustThis` | stands: holders d2 (532), ground d2 (193), lending d2 (1829), resting d1 (34), road d2 (458), entering d2 (107), roadHolders d2 (838), repeatG d2 (1059), agentGives d2 (757), unentered d2 (30), closing d2 (464) |
| `EnoughCanEnd` | stands: holders d2 (409), roadHolders d2 (832); empty: ground, lending, resting, road, entering, repeatG, agentGives, unentered, closing |
| `EndedOnlyByTheNumber` | stands: holders d4 (161148), roadHolders d3 (9570); empty: ground, lending, resting, road, entering, repeatG, agentGives, unentered, closing |
| `LetInOnlyByTheNumber` | stands: holders d4 (169950), ground d3 (2494), unentered d3 (28); empty: lending, resting, road, entering, roadHolders, repeatG, agentGives, closing |
| `NumberLoweredOnlyByTheNumber` | empty: holders, ground, lending, resting, road, entering, roadHolders, repeatG, agentGives, unentered, closing; stands in numberDown d4 (9080), run on its own: [m1-runs/2026-12-11-m1-d4-numberDown.txt](m1-runs/2026-12-11-m1-d4-numberDown.txt) |
| `ClosedOnlyByTheNumber` | stands: holders d4 (39438), closing d3 (1918); empty: ground, lending, resting, road, entering, roadHolders, repeatG, agentGives, unentered |
| `NumberAtLeastTwo` | stands: holders d4 (231688), ground d3 (859), lending d3 (84309), roadHolders d3 (18820), unentered d3 (158), closing d3 (8107); empty: resting, road, entering, repeatG, agentGives |
| `HoldersCanEnd` | stands: holders d2 (86), ground d2 (128), lending d2 (1576), entering d2 (5), roadHolders d2 (153), agentGives d2 (749), unentered d2 (2); empty: resting, road, repeatG, closing |
| `ClosedOnlyOnPurpose` | stands: holders d4 (39438), closing d3 (1918); empty: ground, lending, resting, road, entering, roadHolders, repeatG, agentGives, unentered |
| `HoldersCanClose` | stands: holders d2 (532), ground d2 (193), lending d2 (1829), resting d1 (34), road d2 (458), entering d2 (107), roadHolders d2 (838), repeatG d2 (1059), agentGives d2 (757), unentered d2 (30), closing d2 (464) |
| `CanBeMadeToDecideBy` | **stands by witness**: `ReallyDecidesBy G bound` shown by two states (G's bound 2 or 1) and a two-thing write heard in one, refused in the other; that the inside can always change the bound is `DecidedByIsData`'s check |
| `DecidedByIsData` | stands: holders d2 (532), ground d2 (193), lending d2 (1829), resting d1 (34), road d2 (458), entering d2 (107), roadHolders d2 (838), repeatG d2 (1059), agentGives d2 (757), unentered d2 (30), closing d2 (464) |
| `DecidedByReachesAll` | stands: holders d4 (239908), ground d3 (3353), lending d3 (90553), resting d3 (18279), road d3 (11562), entering d3 (1000), roadHolders d3 (18820), repeatG d3 (25033), agentGives d3 (23007), unentered d3 (158), closing d3 (8197) |
| `JudgedAtItsPoint` | stands: ground d3 (671200), lending d3 (1573200), resting d3 (31233902), road d3 (1692318), roadHolders d3 (130774455), repeatG d3 (23307000), agentGives d3 (678400), unentered d3 (756936); empty: holders, entering, closing (empty where G's line does not move) |
| `PointNeverGoesBack` | stands: holders d4 (4997672), ground d3 (67055), lending d3 (4935736), resting d3 (715403), road d3 (549659), entering d3 (20766), roadHolders d3 (734838), repeatG d3 (1004612), agentGives d3 (757721), unentered d3 (1158), closing d3 (213421) |
| `CanAlwaysBringUp` | stands: holders d2 (532), ground d2 (193), lending d2 (1829), resting d1 (34), road d2 (458), entering d2 (107), roadHolders d2 (838), repeatG d2 (1059), agentGives d2 (757), unentered d2 (30), closing d2 (464) |
| `DecidesAtThePoint` | **stands by witness**: two histories that differ only in what G said at the bound at own(p0)'s point, and a two-thing write on own(p0) heard in one and refused in the other (every part of `DifferOnlyAtThePoint` checked) |
| `ReadIsNearestFirst` | stands: holders d4 (239908), ground d3 (3353), lending d3 (90553), resting d3 (18279), road d3 (11562), entering d3 (1000), roadHolders d3 (18820), repeatG d3 (25033), agentGives d3 (23007), unentered d3 (158), closing d3 (8197) |
| `EveryoneMaySeeGround` | stands: holders d4 (239908), ground d3 (3353), lending d3 (90553), resting d3 (18279), road d3 (11562), entering d3 (1000), roadHolders d3 (18820), repeatG d3 (25033), agentGives d3 (23007), unentered d3 (158), closing d3 (8197) |
| `AnyoneCanRestOnGround` | stands: holders d2 (532), ground d2 (193), lending d2 (1829), resting d1 (34), road d2 (458), entering d2 (107), roadHolders d2 (838), repeatG d2 (1059), agentGives d2 (757), unentered d2 (30), closing d2 (464) |
| `EntryFollowsGround` | stands: entering d3 (1398), unentered d3 (85); empty: holders, ground, lending, resting, road, roadHolders, repeatG, agentGives, closing |
| `CanStayOrFollow` | stands: holders d2 (532), ground d2 (193), lending d2 (1829), resting d1 (34), road d2 (458), entering d2 (107), roadHolders d2 (838), repeatG d2 (1059), agentGives d2 (757), unentered d2 (30), closing d2 (464) (mended form, X127). The old form is **broken** in ground, lending, roadHolders, repeatG, agentGives and unentered |
| `ReadsMoveOnlyWithWhatSheFollows` | stands: holders d4 (4997672), ground d3 (67055), lending d3 (4935736), resting d3 (715403), road d3 (549659), entering d3 (20766), roadHolders d3 (734838), repeatG d3 (1004612), agentGives d3 (757721), unentered d3 (1158), closing d3 (213421) |
| `EntryGivesOwnLayer` | stands: entering d3 (1398), unentered d3 (85); empty: holders, ground, lending, resting, road, roadHolders, repeatG, agentGives, closing |
| `CanAlwaysEnter` | stands: holders d2 (532), ground d2 (193), lending d2 (1829), resting d1 (34), road d2 (458), entering d2 (107), roadHolders d2 (838), repeatG d2 (1059), agentGives d2 (757), unentered d2 (30), closing d2 (464) |
| `CanAddToOwn` | stands: holders d2 (532), ground d2 (193), lending d2 (1829), resting d1 (34), road d2 (458), entering d2 (107), roadHolders d2 (838), repeatG d2 (1059), agentGives d2 (757), unentered d2 (30), closing d2 (464) (mended form, X128). The old form is **broken in every world** |
| `CanMakeALayer` | stands: holders d2 (532), ground d2 (193), lending d2 (1829), resting d1 (34), road d2 (458), entering d2 (107), roadHolders d2 (838), repeatG d2 (1059), agentGives d2 (757), unentered d2 (30), closing d2 (464) |
| `CanTakeBackOwn` | stands: holders d2 (532), ground d2 (193), lending d2 (1829), resting d1 (34), road d2 (458), entering d2 (107), roadHolders d2 (838), repeatG d2 (1059), agentGives d2 (757), unentered d2 (30), closing d2 (464) |
| `CanRestOnAnother` | stands: holders d2 (532), ground d2 (193), lending d2 (1829), resting d1 (34), road d2 (458), entering d2 (107), roadHolders d2 (838), repeatG d2 (1059), agentGives d2 (757), unentered d2 (30), closing d2 (464) (mended form, X129). The old form is **broken in every world** |
| `CanMoveToGround` | stands: resting d1 (2), entering d2 (1), repeatG d2 (102); empty: holders, ground, lending, road, roadHolders, agentGives, unentered, closing |
| `CanBeTriedFirst` | stands: holders d2 (532), ground d2 (193), lending d2 (1829), resting d1 (34), road d2 (458), entering d2 (107), roadHolders d2 (838), repeatG d2 (1059), agentGives d2 (757), unentered d2 (30), closing d2 (464) |
| `NothingExposed` | stands: holders d3 (129000), ground d3 (9712), lending d3 (781020), road d3 (112027), entering d3 (3884), repeatG d3 (99535), agentGives d3 (105840), unentered d3 (126); empty: resting, roadHolders, closing (mended form, X125). The old form is **broken in every world**: see the first section |
| `ShownOnlyIfHers` | stands: holders d4 (239908), ground d3 (3353), lending d3 (90553), resting d3 (18279), road d3 (11562), entering d3 (1000), roadHolders d3 (18820), repeatG d3 (25033), agentGives d3 (23007), unentered d3 (158), closing d3 (8197) |
| `WhoAnswersSees` | stands: holders d4 (239908), ground d3 (3353), lending d3 (90553), resting d3 (18279), road d3 (11562), entering d3 (1000), roadHolders d3 (18820), repeatG d3 (25033), agentGives d3 (23007), unentered d3 (158), closing d3 (8197) |
| `GroundAnswerersAreItsMaintainers` | stands: holders d4 (239908), ground d3 (3353), lending d3 (90553), resting d3 (18279), road d3 (11562), entering d3 (1000), roadHolders d3 (18820), repeatG d3 (25033), agentGives d3 (23007), unentered d3 (158), closing d3 (8197) |
| `SoftwareIsOnlyAName` | stands: holders d4 (239908), ground d3 (3353), lending d3 (90553), resting d3 (18279), road d3 (11562), entering d3 (1000), roadHolders d3 (18820), repeatG d3 (25033), agentGives d3 (23007), unentered d3 (158), closing d3 (8197) |
| `GroundChangedAsOneself` | stands: ground d3 (12200), lending d3 (510068), resting d3 (88595), repeatG d3 (75099), agentGives d3 (113046); empty: holders, road, entering, roadHolders, unentered, closing |
| `CanAlwaysAsk` | stands: holders d2 (532), ground d2 (193), lending d2 (1829), resting d1 (34), road d2 (458), entering d2 (107), roadHolders d2 (838), repeatG d2 (1059), agentGives d2 (757), unentered d2 (30), closing d2 (464) |
| `AskChangesNothing` | stands: road d3 (462766), entering d3 (7872), roadHolders d3 (341970), closing d3 (65576); empty: holders, ground, lending, resting, repeatG, agentGives, unentered |
| `ReplyNamesItsAsk` | stands: road d3 (63460), roadHolders d3 (168360), closing d3 (90582); empty: holders, ground, lending, resting, entering, repeatG, agentGives, unentered |
| `CanReplyWhileAnswered` | stands: road d2 (428), entering d2 (5), roadHolders d2 (838), closing d2 (464); empty: holders, ground, lending, resting, repeatG, agentGives, unentered |
| `AskIsShown` | stands: road d3 (462670), entering d3 (4677), roadHolders d3 (341705), closing d3 (65512); empty: holders, ground, lending, resting, repeatG, agentGives, unentered |
| `AnswerIsShown` | stands: road d3 (329576), roadHolders d3 (321865), closing d3 (90582); empty: holders, ground, lending, resting, entering, repeatG, agentGives, unentered |
| `CanRaiseOwnAct` | stands: holders d2 (532), ground d2 (192), lending d2 (1829), resting d1 (34), road d2 (458), entering d2 (23), roadHolders d2 (838), repeatG d2 (1059), agentGives d2 (757), unentered d2 (30), closing d2 (464) |
| `RoadStaysShown` | stands: road d3 (11552), entering d3 (648), roadHolders d3 (18820), closing d3 (8197); empty: holders, ground, lending, resting, repeatG, agentGives, unentered (mended form, X126, checked at every state reached). The old form is **broken** in roadHolders and closing |
| `NoChainRevisits` | stands: road d3 (266116), roadHolders d3 (153505); empty: holders, ground, lending, resting, entering, repeatG, agentGives, unentered, closing |
| `NeedsCodeNamesARequest` | stands: road d3 (904); empty: holders, ground, lending, resting, entering, roadHolders, repeatG, agentGives, unentered, closing |
| `LayersToSet`, said of the number | stands: holders d2 (532), ground d2 (193), lending d2 (1829), resting d1 (34), road d2 (458), entering d2 (107), roadHolders d2 (838), repeatG d2 (1059), agentGives d2 (757), unentered d2 (30), closing d2 (464) |
| `KeepsOldAnswers`, `TakesNothingFromInside` (`Deploy`) | **proved** (`Softland.M1.deploy`) |

### What a search of this size cannot say

The worlds have two to four persons, one or two borrowers and one or two
things, and are searched to depth 3 or 4 ("can" sentences from depth 2). A
sentence that stands here stands only in these worlds. Two cases known not to
be reached: the `LentNeverEndsItsSource` break by lends alone (agent0 lends
run0, run0 lends back, agent0 ends its own lend: argued above, not run), and
a pass-down of an ask to a closed layer (`closing` sends no pass-down).


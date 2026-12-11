# 6 — M1 against the theory

RUN 2, 11 December 2026. M1 of [m1.md](m1.md) (d3) built as a Lean machine,
filled into `Theory.Design`, run on the ten walks, and searched in small
worlds for a history that breaks each sentence. Brief:
[briefs/run-2/b2-m1.md](briefs/run-2/b2-m1.md). Work in progress: the page is
brought up to date as the checks run.

## Where the design page and a sentence could not both be met

(being filled in as the checks run)

## What M1 is in Lean

| File | What it holds |
|---|---|
| `Softland/M1/Basic.lean` | the sorts, the state, the acts (the twelve kinds of the page, and the deploy's one more), the verdict `judge`, what a heard act does `effect`, the step, the first start, from inside |
| `Softland/M1/Design.lean` | M1 as a `Theory.Design` for each code; `deploy : Deploy d0 d1` and `ownIsOnesOwn` proved |
| `Softland/M1/Text.lean` | acts and states in words |
| `Softland/M1/Walks.lean` | the ten walks as histories, and a compiled check of each step |
| `Softland/M1/Runs.lean` | `theorem runs : Theory.Runs d0`, by evaluation in the kernel (`decide`); no `native_decide`; axioms `propext` and `Quot.sound` only |
| `Softland/M1/World.lean` | the small worlds, and the acts each sends from a state |
| `Softland/M1/Check.lean` | a check for each sentence of the kinds "each act", "always" and "can always alone", and the search over a world |
| `Softland/M1/Pairs.lean` | the sentences over pairs of histories (`SameInAnyOrder`, `NothingByName`, `NothingExposed`, `JudgedAtItsPoint`), and the witnesses of `DecidesAtThePoint` and `CanBeMadeToDecideBy` |
| `Softland/M1/Main.lean` | the program `m1`: `m1 walks`, `m1 check NAME`, `m1 world WORLD`, `m1 all` |

**The sorts.** A party is a kind and a number (any number of each kind). A
layer is G, K, the own layer of any party, or a made layer `made n` for any
`n`. A thing is the bound or a plain thing `x n`. A value is a number. Nothing
is finite: a world is a finite list of acts over these.

**The state.** For each layer an act has touched: its line (each act with its
verdict and who was shown it), what it says, its holders, its number, what it
rests on in order (each followed or stayed at a point), its open voices,
whether it is closed, who held it when it was closed, its point of G's line,
its "may"s given or lent (each with whom it came from, whether lent, and what
it hangs on), and the agents let answer for it. And who is here.

**The acts.** Enter; write (say, retire, un-say one or more things); give;
lend; end a "may"; a voice (let in, end a holding, set the number); close;
leave; make a layer; rest on, stop resting, stay, follow; ask; ask naming an
act (a raise, or a pass-down); reply (*there*, *make here*, *needs code*);
reply *needs code* from G naming the ask put to K; let an agent answer; bring
up; and the deployed code's one more act. Each names its sender. The first
start's act, by whoever deploys, is on G's line and is never from inside.

**The questions of `Design`, as M1 answers them.**

| Question | M1's answer |
|---|---|
| `m` | the machine: `step` of a code, the first start, from inside = every act the code knows sent by a person, an agent or a run |
| `who`, `line`, `names` | read off the act; an act names the acts it carries |
| `heard` | `judge` |
| `record` | the acts of the layer's line, heard or refused |
| `says`, `saidAt` | the layer's word now; what the heard acts of the first `n` entries of its line made it say |
| `below`, `staysAt` | what it rests on, nearest first; the point it stays at, `none` when it follows (and for a layer it does not rest on) |
| `reads` | at the bound, what G says now; elsewhere the layer's own word, then each layer it rests on as it says now or said at the point, each taken only where every holder of the reading layer may see it |
| `ground`, `code`, `own` | G, K, `own p` for every party |
| `here` | the list of who is here |
| `may` | holders: every deed; where nobody holds a layer: the rule for who may start it (her own layer: the person herself; a made layer: any person who is here); seeing G and K: every party; seeing a closed layer: whoever held it then; and every "may" given or lent and not ended |
| `cameFrom`, `lent` | the giver or lender of a "may" given or lent; seeing G: G's holders (for a party that does not hold G); seeing K: the first person (for any other party) |
| `answersFor` | G: a person or an agent that is here and may change a thing of G; K: whoever deploys; any other: its holders and the agents a holder let answer (while the seeing lent with it lives) |
| `asks`, `replies`, `closes`, `voice` | read off the act |
| `shown` | the party is among those an entry of the act was shown to when it was put on its line |
| `decidesBy` | G at the bound, at every state |
| `holds`, `number` | the layer's holders and number |
| `judgedAt` | an act on G's line: where G's line now ends; any other: the point of its layer |

No question has gone without a natural answer on M1. Two are answered by
reading the page closely rather than by a line of it: `shown` (stored when the
act is put on its line, so that what was shown stays shown) and `judgedAt` for
an act on G's line (G now, as rule 2 says of the bound).

## Filled in

Where the page is silent or loose, the plainest answer that the sentences
allow; each is marked **Filled in** in `Basic.lean`.

1. **How an act names another**: it carries it. A stay and a bring-up carry
   the named act and its place on that line (`n`: the point just after the
   `n`-th act). An act sent twice is the same act twice on a line; naming by
   place keeps a stay at the point the sender meant.
2. **A write names each thing at most once**; one that names a thing twice is
   refused.
3. **The bound's range** is 1 and up (at 0 no act could say anything, the act
   that changes the bound included). **The bound at the first start** is 2.
4. **Agents and runs pass on only by lending**: a give is sent by a person.
   (The page: "an agent passes on only by lending"; a run is taken the same.)
5. **Seeing K**: every party may see K, as G; for any party but the first
   person it comes from the first person. The page gives K's seeing to
   nobody; whoever deploys answers for K, and `WhoAnswersSees` asks that it
   see K; the asks to K need a road. (Taking it from G's holders, as for G,
   would make an act on G's line change whence a "may" of K comes.)
6. **Whoever deploys** is one party of that kind, `deployer 0`, the one that
   answers for K.
7. **A deed over a layer is looked at only at a voice for it**: lowering the
   number does not by itself finish a motion that now has enough voices; the
   next voice for it does.
8. **A voice to end one's own holding** is heard (she holds the layer) and
   never counts.
9. **A voice is refused** when it lets in a party that is not a person or
   already holds, ends the holding of one who does not hold, or sets the
   number below 2.
10. **What was given or lent from a "may" that ends falls** for every way a
    "may" ends: an end, a holder ended or leaving, a close, and the end of the
    right to start a layer when it is made or she enters.
11. **A closed layer cannot be made again.**
12. **Passing an ask down**: anyone whose road to the further layer is open
    may pass down an ask that is on the record.
13. **A reply *needs code* to an ask put to a layer other than G** names only
    the ask.
14. **The deployed code's one more act** is heard when its sender may change
    some thing of its layer, and changes nothing but its line.
15. **A give or a lend of a "may" that is already there** adds nothing.
16. **The first person's own layer** is started at the first start, as at an
    entry: she holds it, and it rests on G and follows it.
17. **Who is shown an act** is fixed when it is put on its line: its sender;
    for a heard ask, those who answer for the asked layer then; for a heard act
    naming an ask, that ask's sender. A refused ask is shown to its sender
    only.
18. **A voice of one who no longer holds** stays open and counts again if she
    is let in again (the page: "counting only those who hold the layer at that
    act").
19. **An ask to one's own layer** is judged by the same rule as any ask.

## The walks

All ten run on M1: the compiled check (`m1 walks`) and `theorem runs`
(`Softland/M1/Runs.lean`), the latter for every party and thing where a walk
says "every" (W3, W5, W7). W9 runs across the deploy to the code that knows
one more act, and `deploy : Deploy d0 d1` is proved.

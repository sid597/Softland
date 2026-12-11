# 7 — M1 proved: the seven sentences that rest on the shape of the step

RUN 2, 11 December 2026. The first proofs about M1 at **d5** that hold for
**every** history, and not only in the small worlds of the search
([6-m1-against-the-theory.md](6-m1-against-the-theory.md)). Brief:
[briefs/run-2/p1-proofs-foundations.md](briefs/run-2/p1-proofs-foundations.md).

Each theorem is about `design c` for every code `c`, so about `d0` (before a
deploy) and `d1` (after it). `lake build` passes for the whole tree with them.
None holds a `sorry`, none uses `native_decide`, and no axiom is added. No
library is used beyond Lean's own. `Softland/M1/Basic.lean`, `Design.lean` and
`Theory.lean` are unchanged. The one line added outside the new files is
`import Softland.M1.Proofs.Foundations` at the end of `Softland.lean`.

## The seven

All seven are proved. Each is in `Softland/M1/Proofs/Foundations.lean`, which
ends with `#print axioms` for each one.

| Sentence | Theorem | Rests on | What the proof uses |
|---|---|---|---|
| `RecordGrows` | `recordGrows` | `propext`, `Quot.sound` | I1 (`step_line`) |
| `EveryActKept` | `everyActKept` | `propext`, `Quot.sound` | I1 (`step_line`) |
| `RefusedChangesNothing` | `refusedChangesNothing` | `propext`, `Quot.sound` | I1 (`step_refused`), the answers that read no line's end (`Reads.lean`), and `StaysOnLine` |
| `NamesOnlyEarlier` | `namesOnlyEarlier` | `propext`, `Quot.sound` | the verdict alone: each kind of act that names an act asks for it with `onLine` |
| `OnlyWithStanding L`, every `L` | `onlyWithStanding` | `propext`, `Classical.choice`, `Quot.sound` | I1, and that only a heard write changes what a layer says, and only at the things it names (`says_step_of_ne`) |
| `PointsKeep` | `pointsKeep` | `propext`, `Quot.sound` | I2 (`SaysReplayed`) for the first half, I1 for the second |
| `ActsChangeOnlyTheirLayer` | `actsChangeOnlyTheirLayer` | `propext`, `Quot.sound` | I1 (`step_get_ne`), and for "who answers for G" `PresentHere` with `here_of_answersRule_ground` |

The axioms are those `#print axioms` gives; all are among Lean's three
standard ones. `Classical.choice` enters `onlyWithStanding` through one proof by
contradiction; it could be taken out if it matters.

### The clause that leaned on who is here

`ActsChangeOnlyTheirLayer` says that an act leaves who answers for every other
layer as it was. For G, M1 answers "a person or an agent that is here and may
change a thing of G". An entry is on the person's own line, not on G's, and it
makes her here. So the sentence needs that an entry never makes her answer for
G. The proof: a heard entry needs that she was not here
(`judgeRule`, `.enter`); and a person who may change a thing of G holds G or
was given a "may" in it, and such a person is here (`PresentHere`). So before
her entry she did not answer for G by the rule that the verdict reads
(`answersRule`), and after it she does not either, because her entry changes
nothing in G.

`PresentHere` is proved for every layer, not only for G: a person who holds a
layer, or was given or lent anything in it, is here. It holds because every
act that can make a person a holder or give her something names her entry and
asks that it be on its line (a give to a person, a let-in, a making), or is
her entry itself; a lend goes only to an agent or a run; and a person whose
entry is on its line is here (`HereRule`).

## The invariants proved

In `Softland/M1/Proofs/Invariants.lean`. Each holds at the first start and is
kept by every step, from inside or not; `inv_of_reach` gives all four at every
state a history from inside reaches, and `inv_run` after any history at all.

- `SaysReplayed`: **I2**. What a layer says is, as a list and not only thing
  by thing, `replay` of its line. (What it said at point `n` is `replay` of
  the first `n` acts by the definition of `saidAtB`; nothing to prove.)
- `StaysOnLine`: the part of **I10** that is needed. Where a layer stays at
  point `n` of a layer it rests on, `n` is at most the length of that layer's
  line.
- `HereRule`: half of **I4**. The first person is here, and a person whose
  entry is on its line is here.
- `PresentHere`: what **I12** leans on, as above.

## Lemmas that later proofs can stand on

**The state** (`State.lean`), for every state, sorted or not:
`St.get_set`, `St.get_set_self`, `St.get_set_ne`, `St.get_modify`,
`St.get_modify_self`, `St.get_modify_ne`, `St.set_here`, `St.modify_here`,
`St.get_with_here`, `find_insertL`, `mem_insertP`, `lookupS_setSays_ne`,
`lookupS_applyCh_of_not_mem`, `replay_append`, `firstPlace_le`, `pointOf_le`,
`pruneGs_sub`, `prune_grants_sub`, and the `prune_*` field lemmas.

**I1, the frame** (`Frame.lean`):
- `step_eq` (a step unfolded), `step_get_ne` (no layer but the act's own
  changes), `step_line` (its line gains the act and its verdict, no other
  line gains anything), `step_refused` (a refused act changes nothing but its
  line), `onLine_step` (an act is on its line after a step iff it was, or it
  is the act), `step_says`, `says_step_of_ne` (what a layer says moves only at
  a heard write that names the thing).
- Within one effect: `effect_onlyAt` (an effect changes only the act's own
  layer), `effect_line` (no effect touches a line), `effect_says`,
  `effect_write_says`, `effect_here`, `effect_enter_here`, and the general
  `effect_keeps`: every act that is not one of the seven in `Act.shapes`
  (write, entry, making, rest on, stop resting, stay, follow) keeps whatever
  a layer's line, what it says and what it rests on decide.
- The tools: `OnlyAt` and `Keeps` (with `refl`, `trans`, `set`, `modify`),
  `addGrant_cases`, `voiceEffect_cases`, `closeEffect_cases`.

**Reached states** (`Invariants.lean`): `birth_get`, `birth_here`,
`judge_begin`, `judgeRule_of_judge`, `effect_below`, `step_below`,
`line_length_le_step`, `Present`, `effect_present` (whoever a heard act makes
present in a layer was present before, or her entry was on its line, or the
act is her entry), `step_here`, `here_step` (nobody stops being here),
`here_step_enter`, `step_present`, `hereB_iff`, `not_person_of_borrows`, the
four invariants with their `_birth` and `_step`, and `Inv`, `inv_step`,
`inv_run`, `inv_of_reach`.

**Two states that differ only in their lines** (`Reads.lean`): `offLine`,
`keeps_fields`, `mayB_of_keeps`, `maySomeB_of_keeps`, `holdsB_of_keeps`,
`cameFromB_of_keeps`, `lentB_of_keeps`, `answersRule_of_keeps`,
`answersForB_of_keeps`, `saysB_of_keeps`, `saidAtB_of_prefix`,
`beneath_of_keeps`, `readsB_of_keeps`; and `here_of_answersRule_ground`.

## Where the Lean of d5 differs from the map of joint-check-m1.md

The map (section 4) was written of d4. Against d5 as built:

1. **I1 holds as the map says**, on d5 too: ids and the refusal of a repeat
   change no part of the frame. One thing the map does not say: an act
   refused as a repeat is still put on its line again (the line then holds
   the same act twice, the second refused). `EveryActKept` asks exactly that.
2. **I2 is stronger on d5 than it needs to be said.** What a layer says is the
   replay of its line as the same list, not only at each thing. The proof
   uses that, because `setSays` reads the order of the list when it un-says
   (see "Definitions" below).
3. **"No answer but the lines reads a line's end"** (the brief's note on
   `RefusedChangesNothing`): on d5 the one answer in `Unchanged` that reads a
   line is a read, through a layer that stays at a point (`beneath`,
   `saidAtB`). It is safe because a stay is set by `pointOf`, which is never
   past the end of the line (`pointOf_le`), and lines only grow. The map puts
   this under I10 as "1 ≤ n ≤ the length of that layer's line"; only the
   upper bound is needed, and only it is proved. A stay of 0 is possible as
   built (`pointOf` gives 0 for an act that is not on the line), but the
   verdict on a stay asks that the act be on its line, so no heard stay sets
   it; nothing here needs that.
4. **I4 is used in one direction only.** The map says a person other than
   the first is here *exactly when* her entry is on her own line. Only "entry
   on its line, then here" is proved, with the first person here. On d5 an
   entry can be on its line refused (a repeat, or a person already here); the
   direction proved holds all the same.
5. **I12 needs neither I6 nor I8 on d5.** The map derives "a person who holds
   G or was given anything in G is here" from I6, I8 and I4. On d5 it follows
   from the verdicts alone (give, let-in and making each ask that her entry
   be on its line; a lend goes only to an agent or a run) and the half of I4
   above, and it holds for every layer, not only G.
6. The map's "(as mended)" marks for I8 (X139) concern clauses that these
   seven sentences do not use; nothing here checks them.

## Definitions that made a proof harder than it should be

None blocked a proof. Two are worth knowing before the next proofs:

- **`setSays` and `insertL` assume a sorted list, and the derived `Ord` has
  no laws in Lean's own library.** `lookupS (setSays x v l) x = v` holds for
  any list when `v` is a value or "nothing here", but when `v` is silent it
  holds only if `l` has no second entry for `x`, which needs `l` sorted, and
  so needs that `compare` on `Thing` is a strict order. A later proof of a
  "can" that un-says a thing will need either those laws, proved by hand for
  `Thing`, or to go through `replay`, as here. `St.get` is not touched by
  this: `find_insertL` holds for any list.
- **`answersFor` for G reads who is here, which lives outside every layer.**
  That is why the last clause of `ActsChangeOnlyTheirLayer` needs an
  invariant at all. As built it is right, and `PresentHere` closes it; no
  change is asked for.

## What is not here

Every other sentence of `Theory.lean`, on M1, is still held only by the
search. `README.md` still says "Nothing is proved of every history yet"; it
is out of date with this page, and this prover was not to change it.

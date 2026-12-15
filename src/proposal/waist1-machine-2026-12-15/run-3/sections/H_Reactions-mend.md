# H_Reactions: the statements mended (stage 2)

Against the frozen core `d7a609cc`. Judge (`timeout 900 lake build Machine.Laws.H_Reactions
Machine.LawsPairs.H_Reactions`, from `proofs/`): clean, 15 jobs, after the break too. No proofs.

| statement | laws | row |
|---|---|---|
| `aPersonIsNeverHeldBack` | 42, 45 | unchanged: neon and the breaker held it up |
| `oneCountAppliesToEveryParty` | 43, 44 | mended (below); pending section L ("finer counts", "the mechanisms for laws 43 and 44") |
| `aChainOfLendsHasAMaximum` | 44 | unchanged in its sentence; marked false on the frozen core after the break; pending section L |
| `storedCodeWritesOnlyWhereItsCauseSat` | 42, 45 | **new** (F061, Q7 forced); mended after the break |

## `oneCountAppliesToEveryParty`

- Neon 1: `.release` counts (`countedKind`: row, given, lent, release; law 19 "the giving of
  permissions", law 45 "the release is lent"). Neon 2: the count is read from the state
  (`heldCount`), so what the line began with counts. Neon 3: mended in the core by edition 2
  (items keep `root`), and in the statement by `lawRoot` (after the break).
- Conjuncts: a taken act is within the limit for its root's count; a refusal by the limit has its
  root's count over it; what a taken act starts of the counted kinds is counted to its root.

## New statements and definitions

- `storedCodeWritesOnlyWhereItsCauseSat`: a taken act with a cause is a reaction's; the line holds
  its cause, taken, in this lane at `pl`; it sits at `pl`, or stands on a live, lent release from a
  see on `pl` that a person gave. "The part it read" = the cause's part: the core keeps no read.
- `countedKind`, `lawRoot`, `heldCount` (definitions the statements use).

## What the core still needs (edition 3)

- `countFor` counts no release (`Core.lean:1823`; also `Line.countedTo`, `LawsDefs.lean:385`).
  Pair: `[limit2, install 330, release 332, install 331] == [T, T, T, T]`.
- `actRoot` takes the first thing the sender stands on, a lend on another part included: `hDrain`
  counts agent 9's rows on A's lend to B, and B's own row is refused.
- A lend of a piece (a hand lent to one's agent) meets no `lendMax` (`startBacked`, `.piece` arm).
- The core reads neither `hangs` nor `giver` of a release it is stood on (only when one starts).

## After the break (`H_Reactions-break.md`, three checked in Lean; no disagreement)

1. `storedCodeWritesOnlyWhereItsCauseSat` false on any starting state: **mended**. A hypothesis
   that every release the starting state holds hangs and was given by a person (what `payloadOk`
   asks when one starts). Also took the breaker's hand point: the line holds the cause, taken, at
   `pl`. Pairs: the cause held at part 5; the starting state's releases meet the hypothesis.
2. `aChainOfLendsHasAMaximum` false (a lend of a piece): **kept**, the docstring marks it false on
   the frozen core; the fault goes to edition 3.
3. `oneCountAppliesToEveryParty` too weak: **mended both**. (a) A conjunct for a refusal by the
   limit: the root's own count with what it starts is over the limit, so a shared-pool gate fails
   it. (b) The root is `lawRoot`: a person; an agent per the base (law 60); otherwise the root of
   the lend its first counted start writes under (`src`). Now false of the core on `hDrain` too
   (pair: `lawRoot` gives A, the record has B), written in its docstring.

## After neon (`check-neon-2.md` items 69-71; two checked in Lean)

- `oneCountAppliesToEveryParty`, breaks 1 and 2 (release not counted, `actRoot`): **1, already settled** (proved false in `lawscheck-report.md`, same causes).
- `oneCountAppliesToEveryParty`, break 3 (a lend at the policy under cap 0 is taken): **3, mended**. Conjunct 1 asks `a.place.isPart` (a limit is per part, law 19); pair: `lendHandToAg9` taken at the policy, a row in a part refused under the same cap.
- `storedCodeWritesOnlyWhereItsCauseSat` (release whose source right was narrowed to no see): **3, mended, and 2**. The release's giver may see the cause's part now (`maySee`), and its source right still gives see (`rightNow`). The core's `released` takes it, so the statement is now false on the frozen core, marked in its doc; pair `hExfil`; a line in `next-edition.md`.
- Worked by hand, left: `lawRoot` reads the first counted start only (section L "finer counts"); law 44's chain of causes is `Statements.aChainOfCausesHasAMaximum`, outside this file.

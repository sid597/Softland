# H_Reactions: the statements mended (stage 2)

Against the frozen core `d7a609cc`. Judge: `timeout 900 lake build Machine.Laws.H_Reactions
Machine.LawsPairs.H_Reactions` from `proofs/`: clean (15 jobs). No proofs written.

## One row per statement

| statement | laws | row |
|---|---|---|
| `aPersonIsNeverHeldBack` | 42, 45 | unchanged: neon held it up; edition 2 (f111) holds only a reaction's cause against the record, which the statement already allows for |
| `oneCountAppliesToEveryParty` | 43, 44 | mended, all three of neon's points (below); pending section L ("finer counts", "the mechanisms for laws 43 and 44") |
| `aChainOfLendsHasAMaximum` | 44 | unchanged: neon held it up; release counted as a lend already; pending section L |
| `storedCodeWritesOnlyWhereItsCauseSat` | 42, 45 | **new** (fault F061, Q7 forced): a taken act with a cause is a reaction's, its cause sat in this lane, and it sits in its cause's place or stands on a live, lent release from a see on that place that a person gave |

## `oneCountAppliesToEveryParty`, how it was mended

- The root is now the law's, the one the step stamps: `actRoot` with the base's `agents` at the
  judging point (law 60), not `actRoot` with none.
- The count is read from the line's state (`it.root == root`, the place, the counted kinds), so
  what the state the line began in holds is counted too (neon's point 2); it no longer reads
  `Line.countedTo`, which sees only the record.
- `.release` counts (new `Laws.countedKind`: row, given, lent, release), law 19 "the giving of
  permissions", law 45 "the release is lent" (neon's point 1).
- A second conjunct: what the act starts is counted to that root and no one else.
- Neon's point 3 (an agent on two lenders drains the second): mended in the core by edition 2
  (items keep `root`, `countFor` counts by it), so count and charge are the same root. Which of
  two lenders is the root for a run or a reaction stays the first: section L "finer counts".
- Pairs: the limit2 histories kept; hypotheses held together on D's second row (taken, limit 2,
  count 1, counted to her); a count the line began with refuses D's third row; a reaction's lends
  counted to A (third refused).

## New statements

- `storedCodeWritesOnlyWhereItsCauseSat` (laws 42, 45). Pairs: `fired` taken in its cause's part;
  a write into part 6 taken on A's release from part 5, refused with none; `fromAfar` (cause in
  another lane, on a release) refused. "The part it read" is read as the part of the cause: the
  core holds no record of a read (neon's "off target" on the old `aReactionWritesWhereItsCauseSat`
  stands against the core, not this file). The network: outside a judge.
- `countedKind` (a definition the statement uses).

## What the core still needs (edition 3)

- **`countFor` counts no release** (`Core.lean:1823`). So `oneCountAppliesToEveryParty` is false
  of the frozen core: pair `[limit2, install 330, release 332, install 331] == [T, T, T, T]` shows
  A's release uses none of her count of 2. The judge already refuses a release at a full count,
  so only the count is short. The same fix belongs in `Line.countedTo` (`LawsDefs.lean:385`).
- `storedCodeWritesOnlyWhereItsCauseSat` asks that the release hangs and that a person gave it;
  F015's guard says `payloadOk` asks both. Not proved here.
- Law 41's "installed" and law 43's "a lender learns nothing" are not in this file (gate 1: the
  core has no install act; the second is U_NonInterference's).

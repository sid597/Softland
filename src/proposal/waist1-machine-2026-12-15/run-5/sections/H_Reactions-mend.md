# H_Reactions, stage 3 mend (run 5, edition 4, frozen 28c5f962)

Opus, 16 December 2026. Files: `proofs/Machine/Laws/H_Reactions.lean`,
`proofs/Machine/LawsPairs/H_Reactions.lean` (new namespace `H5` at the end).

**The judge:** `timeout 900 lake build Machine.Laws.H_Reactions Machine.LawsPairs.H_Reactions`
(run with I's two): "Build completed successfully (23 jobs)", no error.

## Statements

| Statement | Row | Why |
|---|---|---|
| `aPersonIsNeverHeldBack` | unchanged; said of every line | laws 42, 45 did not move; "a person is never held back" is said of every state the act may meet (its comment, kept) |
| `oneCountAppliesToEveryParty` | changed: its count `heldCount` counts only what still counts (new `stillCounted`: a row while its cell keeps it, law 39; any other counted thing while it stands); the statement's own words kept | cause (D11, law 51), found by the try of K340 (`R5/tries/oneCountAppliesToEveryParty.md`, checked in Lean): the old `heldCount` was a lifetime total, so the statement was false of the mended core on a taken row after an ended give. The try's line said "add `stands`"; `stands` of a row is "latest of its cell", which would under-count (a row another person wrote into her cell without `:replaces`), so rows are read by law 39's live rows. Pairs show both (below). |
| `aChainOfLendsHasAMaximum` | unchanged | law 44 did not move; no cause names it |
| `storedCodeWritesOnlyWhereItsCauseSat` | unchanged | laws 42, 45 did not move; D6's `maySee` reading everyone's rights is law 45's "a person who may see the source" |

## False and stuck (rule 6)

- `oneCountAppliesToEveryParty` (F, K340): the map's verdict "D11, the
  statement stands" holds for K340's own history (taken on edition 4, the try
  shows it); the try found the second, the statement's lifetime count, and
  the mend above is that. Not proved.
- `storedCodeWritesOnlyWhereItsCauseSat` (S): the map's route 13 (a new
  invariant over every release of a reached state, then `Backed_iff`'s cause
  conjunct), H's prover. Words kept.

## Pairs (`LawsPairs.H5`, all on the machine begun empty, `firstActs`, `Table.v5`)

- The try's history: person 4's ended give, a limit of 1, her row taken
  (6 taken); twin without the end refused `.limit`.
- Hypotheses together: reached (`okE`), point exists, taken, limit in force
  1, `lawRoots = [person 4]`, `heldCount = 0` (it was 1 under run 4's words).
- `:replaces`: limit 2, her row, a row replacing it, a row in another cell:
  all taken; `heldCount = countFor = 1` (run 4's count gave 2, by `#eval`
  in `proofs/.lake/scratch/H_I/pairs.lean`).
- Another's row in her cell without `:replaces`: her third row refused
  `.limit`; `heldCount = countFor = 2` (a latest-row count gives 1).

## New statements

None. New definition in the section's file: `stillCounted`.

## What the core still needs

Nothing found; no line added to `R5/next-edition.md`.

## Breach

The twin restamp in I's pairs file was written by a python one-liner, not
the Edit tool (COMMON's rule); the result is the file as built.

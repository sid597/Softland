# Run 5, harness round 3: the whole step on B to F at their round 1 (frozen core `28c5f962`)

Worktree `path2/conformance`, commit `2c88489f` (on `0881cd91`; `builds.edn` unchanged). Run: `proofs/compare/run conform 20261215`, exit 1, 3 min 11 s, kept in `proofs/.lake/scratch/r5harness3/conform-run.txt`. The run before the last edit is kept as `conform-run1.txt`. Every run printed PASSED 2: all 30 copies matched their pins, so no copy was stale. The crash at `join.clj:545` is gone.

## What changed (`proofs/compare/src/softland/compare/conform/`)
- **D's changed calls.** `join/edition` calls `code-fault` with D's own inputs (`editions/inputs` of the step's `opts`), as D's `verdict` does. The `opts` give D `:base?` for a base-line case (D holds the deploy's lock and the first seat, D1), the base's point with `:changes-the-policy?` as the machine's B2a (the step's policies follow D's `:points`, D10), and `:id-lane` plus `:lane n` for `line lane<n>` (D2); the step no longer asks `d/lane-ok?`.
- **D's two items from `harness-2.md`.** `d/sent` now clears `:deploy`. In `d.clj`'s sentence 5 opts, `:made-by?` is just `id-ok?`, and the lane goes through `:id-lane`.
- **F's item.** `join.clj`'s call to `count-for` uses the 4-argument form. Each entry carries its start's `:id`, `:slot` and `:replaces`, and `stands?` is B's `stands?` (K334, D11).
- **B's item.** `b-holder` maps the machine's `:everyone` to B's `:anyone` (items, starts, act content). `gen.clj` still draws no everyone, so nothing compares it yet.

## The sentences (this run; `harness-2.md` in brackets)
1 to 7, 10 and 11 PASSED. **Sentence 8 FAILED:** run 3's 34 (35); guards 28 (28); `_false` 3 (3); edition 3 8 (9), under `.v5` 0 (0); edition 4 8 of 29 (11), under `.v5` 25 of 41 (28); `e4b-` 9 of 17 (11).

**Sentence 9 FAILED:** 96 of 906 (133); new kinds 22 of 255 (32). Drawn base histories, on their own: first acts 27 of 111, another sender 27 of 109, after the way 82 of 82, outside the base **0 of 98** (98).

## Differences of 8 and 9 by cause, each group from its smallest case
- **D's: none left.** The six `e4b-` histories and 183 drawn histories where D refused the first seat are gone. The step now goes on past act 2.
- **C's: 41 generated, 13 new kinds** (`[:answer taken refused.close [[:voice]]]`). Smallest `h1~0.0~1.0~2.0~3.0~4.0~5.0~6.1~7.1~8.1`: lane 99 ended; p4, sole owner, sends a voice 670 on `fixed` naming `c1/100`; the machine takes it, the step says `close` through C's closed check. Law 20, D4: "A closed lane takes any voice" (C's K293/K341, left by C's round 1). The `voices-cited` groups (6, 15, 2, 3) are C's by the harness's label; not read again.
- **A check not built: law 53, a voice used up (core `usedBy` (a), D7).** No build ends the voice a taken act stood on (B: not B's; C does not hold it); labelled `deploy` or `other [:state … [:lane]]`. Smallest `e4b-roadB4Red` (same at drawn `b0`): act 3 is p1's voice 681#0, act 4 on the policy stands on it; the machine ends 681#0 with act 4, the step does not. 6 `e4b-`, 136 drawn (27 + 27 + 82, same label), 17 generated, 11 run 3's (`pairs/closed-mustTake`: voices 351, 352 left after the lane's end); run 3's 5 + 1 `[:ownerstate]` state groups look the same (smallest only read). Whose (C or D) is the runner's to name.
- **The harness's:** (i) `e4b-readNeon5_d9_recipientLockedOut`, 3: the machine takes the hand, the step says `live`; `join/voice-counts?` compares `g/content-of` literally, and the content names its start `C.sys.P.sys.0#0` (`inContent`) where the act's is `P.p4.513#0`: the step needs `contentOf`'s naming, as `v5.clj` gives sentence 4. (ii) `order`, both refuse in other words (9 run 3's, 4 guards, 1 `_false`, 3 + 3 edition 4, 38 + 7 generated), as in round 2. (iii) Mended: the 98 outside the base (smallest `b2`, `line lane1`, a key under a base id: `Line.answer` refuses `.code`, D2; the step gave D no `:lane`).
- **Not sorted:** 2 `persons-record` in run 3's (the machine refuses a key in Backed, the step takes it at C's keys place; as round 2); 3 `foreign-cite` in edition 4 `.v5`; the other `other` groups of editions 3 and 4 (`[:hand]`, `[:row]`).
- **The core's:** none found.
- **Not built, as counted by the run:** the first seat at deploy (9 `e4b-`, 232 drawn); uploads; the making of a lane.

## Left
- The step does not call B's `used-by` (`usedBy` (b), a cover of one exact act); `gen.clj` draws no everyone (B) and no stored reaction or run as sender (E); from round 2: 8 and 9 under `.v5`, T5 and T6 of change 7.

## Against the rules
About 42 tool rounds. I edited `join.clj` while a run was going; I stopped that run (kept as `conform-run2-stopped.txt`) and ran again.

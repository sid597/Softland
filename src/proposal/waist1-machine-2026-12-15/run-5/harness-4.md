# Run 5, harness round 4 (the last of this run): the step ends what a taken act uses up (frozen core `28c5f962`)

Worktree `path2/conformance`, commit `c31fb0e5` (on `528d6091`, C pinned at its round 2, `6872e21e`). No build's code changed. Run: `proofs/compare/run conform 20261215`, kept in `proofs/.lake/scratch/r5harness4/`. `conform-run1.txt`: the stale copy of C's `voices.clj` (no `used-by`) failed to compile before `main` could rewrite it, so I wrote C's four files from `git show 6872e21e:<path>`. `conform-run2.txt`: items (1) to (3) only. `conform-run.txt` (read this one): with the `forContent` mend below. Each run printed PASSED 2: all 30 copies match.

## What changed (`join.clj`, `v5.clj`)
- **(1) C's `used-by`.** For a taken act, `join/used-up` calls `(voices/used-by (c/judged cs) ca)` on the line before the act. `ca` is `c/c-act` with its `:stands`, and its own starts are named as the content names them. `run-history` ends those ids with the act. Checked by reading: `c/c-act` passes the case act's `:stands` unchanged, and the generator's voice acts stand on their sender's ownership (`gen.clj` 365 to 373).
- **(2) B's `used-by`.** On a part, `(stands/used-by (b/seen cs) act part bo)`. The act carries `:who :stands :ends :digest :content`, and `:srcs` are the `:src` of its writes by F's table. `bo` is the one `standing` builds. Its ids are ended too.
- **(3) `voice-counts?` in the machine's naming.** `v5/in-content-naming` writes the act's own i-th body start as `C.sys.P.sys.0#<i>`, but only for text ids (`.v5`); under `.v3` it changes nothing. Also mended in `conform-run.txt`: `contentOf` holds a start of the sender's own that does not name its holder as `:system` (`forContent`, D9, K347, C's `for-content`), and the step compared that holder literally. This mend cleared every `voices-cited` group except 3 in edition 4 `.v5`.

## The sentences (this run; `harness-3.md` in brackets)
1 to 7, 10 and 11 PASSED. **Sentence 8 FAILED:** run 3's 5 of 222 (34); guards 4 (28); `_false` 1 (3); edition 3: 0 (8), under `.v5` 0 (0); edition 4: 3 of 29 (8), under `.v5` 15 of 41 (25); `e4b-` 6 of 17 (9).
**Sentence 9 FAILED:** 18 of 906 (96); new kinds 3 of 255 (22). Drawn base histories: first acts 0 of 111 (27), another sender 0 of 109 (27), after the way 0 of 82 (82), outside the base 0 of 98 (0).

## Differences left, by cause (each group from its smallest case)
- **Law 53 (a check not built in round 3): none left.** The 6 `e4b-`, the 136 drawn, the 17 generated and the 11 + 6 in run 3's are gone, including `e4b-roadB4Red` and `pairs/closed-mustTake`. B's part (a cover of one exact act) is called, but no group of this run isolates it, so its own effect is not counted.
- **C's: none found.** C's closed-lane group (13 new kinds) is gone.
- **The harness's:** (i) `order`, where both sides refuse in other words: run 3's 3, guards 4, `_false` 1, edition 4: 3, `.v5` 3, generated 18, new kinds 3. That is all of sentence 9. (ii) `e4b-readNeon5_d9_recipientLockedOut`, 3 histories: act 3, p4's hand on the policy standing on two voices for c1. The machine takes it; the step now says `backed` (was `live`). `voice-counts?` now matches, but C's `judge` still gets the act in its own naming (`P.p4.513#0`), not `contentOf`'s. The step needs `in-content-naming` on the `ca` it gives `voices/judge`, as it does for `used-by`. (iii) Edition 4 `.v5` histories are still judged under `.v3`: `other` 6, smallest `e4v5-readFable2Red` act 1, a row on part 5 that the machine refuses `backed` and the step takes. `voices-cited` 3 (taken / `backed`, not read). These belong with T5 and T6 of change 7.
- **D's, by the harness's label (not read further):** `persons-record` 1, `e4b-roadB4Twin-2` act 5: p1's second key on rec1, way 7. The machine takes it; the step says `code` ("D's `:kinds` has no place for a key").
- **Not sorted:** `uncited-ownership` 2, `e4b-roadB4Red-2` act 6: p1 ends the sign-in way `P.p1.665#0` on the policy, standing only on her voice 682#0 for that end. The machine takes it; the step says `backed`. B or C reads her standing from the line. `persons-record` 2 in run 3's (as round 2). `foreign-cite` 3 in edition 4 `.v5`.
- **The core's:** none found.
- **Not built, as counted:** the first seat at deploy (9 `e4b-`, 232 drawn), uploads, the making of a lane, a vault entry (3 `e4b-`, newly reached now that act 3 is compared).

## Left
C's `judge` input in `contentOf`'s naming (harness (ii)); the `order` causes; 8 and 9 under `.v5` (T5, T6); `gen.clj` draws no everyone (B) and no stored reaction or run as sender (E).

## Against the rules
A third run, beyond the two asked, for the `forContent` mend to `voice-counts?` (part of item (3): `contentOf` is both the naming and the holder). I wrote C's pinned copies by hand before the second run. About 30 tool rounds.

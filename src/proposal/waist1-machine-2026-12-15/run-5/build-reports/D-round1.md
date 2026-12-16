# Run 5, stage 5, build D, round 1 (frozen core 28c5f962; harness 65fbfa12)

**Sentence 5, before:** PASSED, 0 of 60,000 under `.v5` and 0 under `.v3` (R5/harness-table.md). **After:** the same: `proofs/compare/run build D /mnt/data/projects/Softland-path2-line-editions`, run from the conformance worktree, printed "0 answered otherwise than the machine" under `Table.v5` and under `Table.v3`, and 0 on the 2,485 new-kind cases (agents 1496, draft 1305, narrowing 901), ending "PASSED 5". D's proof (`clojure -M:store -m softland.store.editions-proof`): 19 of 19 passed, 41 of 41 copies went red (it was 16 of 16 and 33 of 33).

The generated cases do not reach the base (the harness passes `:base? false`), so this round mends the edition 4 causes D's code meets by reading the core. Each is shown by a new sentence or a changed one of D's proof, not by the harness.

## Causes mended
- **D1, the base's first acts (F1, laws 16, 23, 56).** `naming-kept?` refused the base's first owner state with `:slot`, because it names no state and the act makes no lane. New `deploy-open?` (the base, and it has never started a sign-in way), `first-owner` (the holder of the base's first item, if that item is a key) and `first-seat?` (the machine's `firstSeat`: lock open, nothing on the fixed path, she is the first owner, the act ends nothing and starts one ownership she holds and one owner state). In that act an owner state going into an empty slot may name none. Whom the state seats, and the sign-in test with the deploy stamp, are left to the edition (`Backed`, B's). The frame takes no outcome itself. New input `:kind-words` gives the table's words. Sentence 17 has the four acts taken and five that must not open: after a way, from B, in a lane, with no key, with a third start. 2 red copies.
- **D2, which line (K249, K269, K286, K332; law 54).** D now holds the lane itself, after the record and before the edition stop, as `Line.answer` does. New inputs: `:lane` (a lane's number), `:base-lane` (default 0) and `:id-lane` (default: none, so nothing is asked). A line that does not say which it is reads the lane of its first taken picked id. A mismatch is `[:refused :lane]`, judged, and uses its id. Sentence 18 shows it, including `[:again …]` for a held id whatever its lane. 3 red copies.
- **D10, the base's own point (K200, K344; laws 5, 7).** D read the gate's `:position`, and its own proof passed one past the newest point (`count pols`), which is the fault D10 names. Now the line counts `:points`. A base act is judged at the newest point that exists (`base-point`), and `adds-a-point?` adds the next point after a taken act in the policy or a person's record. Two new inputs: `:changes-the-policy?` (the machine's B2a, default never) and `:points-on-change?` (default true, as in `Table.v3`). `:position` is gone. Sentence 4 and `run-base` follow. 2 red copies.
- **D6 in `liveWith` (law 24).** An item held by `:everyone` is stood on by any sender (`live/everyone`). Sentence 19, 1 red copy.

## The list (rule 8), 26 rows
- Done this round: K200, K344 (D10); K249, K269, K286, K332 (D2); F1 (D1, D's half).
- Already so: K023, K194 (s3); K168 (s2); K030, K198 (s6); K197 (s14, 8); K196 (`cause-in-its-place?`, s14); K199 (s4); K201 (s13); K294, K309 (`:outside`); K338 (`:names-hers?`, run 4 round 3).
- Left, as the list says: K225 (the order of checks; the cause test is still asked after the edition stop), K236 (no time in a part; the harness does not compare it), K327 (`placed?`, run 4 round 4).
- Followed through the harness, which D reads as given: K263, K312, K271 (digests), K283 (item ids, T1).

## Differences left
None in sentence 5.

## The harness's (sent, not mended)
- `d.clj` `sent` drops `:n :stamp :way :at :key` but not `:deploy`, while `Act.sent` clears the deploy outcome (D1). Smallest case: in the base, an act taken without the outcome, sent again unchanged but with `deploy=1`. The machine answers `.again`, and D through the harness answers `[:used]`. It is not reached today (`:base? false`).
- `d.clj:143` puts the lane test (`lane-ok?`) into `:made-by?`, so it is asked before the record. Smallest case: in lane 5, an act under id (p, k, lane 0) is refused; the same act is sent again. The machine answers `.again (refused code)`, and D through the harness answers `[:judged [:refused :not-her-id]]`. The fix is to pass `:id-lane` and `:lane` and drop `lane-ok?` from `:made-by?`. A base case would also need `:base? true` and the machine's `:changes-the-policy?`.

## For a third round
Nothing of D's own. The harness's road (b) on the Clojure side, so that the base's first acts reach D (law 23: "The gate takes that outcome only in the base, only from the base's first owner").

## Commits
The one after `b980d645` on `path2/line-editions`: `editions.clj`, `live.clj`, `editions_proof.clj`, this report.

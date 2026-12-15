# Stage 5, after the freeze: the harness on the frozen core (af839ec6)

Branch `path2/conformance`, commit `176c2c11`. The core was taken with `git archive af839ec6 proofs/Machine proofs/Machine.lean | tar -x`. `lake build Conform machine`: "Build completed successfully (47 jobs)". `machine pairs`: exit 0, every history reads back as itself. The run is `proofs/compare/run conform 20261215`, kept in `proofs/compare/conform-run.txt` (exit 1). `builds.edn` points at the branch heads, which have not moved: B 32b304ff, C 5fdc4469, D 79eb5719, E d0e6e351, F ca202874.

## The command for a builder

    proofs/compare/run build <B|C|D|E|F> <path of the build's worktree> [SEED]

It is the same command as in run 3 (`R3/harness.md`). It also writes `out/<X>/v5.txt`: one line for each case where the machine's verdicts differ between `Table.v5` and `Table.v3`. Those cases are never counted as the build's differences. Tried on B: `proofs/compare/run build B /mnt/data/projects/Softland-path2-stands` took 11.8 s and printed FAILED 3, the same as in the whole run. `out/B/v5.txt` has 185 lines.

## Which table, and why

The builds are compared under **`Table.v3`**. Under `Table.v5` the gate makes an item's id from its act's id and index, and the agent's id carries its person (laws 54 and 60). That making is the door's work (brief A, which is the store track's), not the work of B to F. The builds and the generated cases write an item id the way the act chose it. `.v5` is not a restriction of `.v3` (`Table.v5`'s comment; `R4/core-read-fable.md`, `V5V3.lean`), so the cases where the two tables differ are counted on their own:

- **Sentences 3 to 7:** each act is judged on the case's state under both tables. 10,985 cases differ (`out/v5-conform.txt`). The step's prefix cases are included in this count.
- **Sentence 8:** each history is run under `.v3`, and under `.v5` with every later reference carried to the made id (`toV5`). 92 of the 463 histories differ (`machine pairs` stderr): 41 of run 3's, 23 of edition 2's guards, 6 `_false`, 18 of edition 3 and 4 of the `.v5` guards. Most cases go from `refused.live` under `.v3` to `refused.backed` under `.v5`. I did not sort them by cause.

## What changed in `Conform/` and why

- `Text.lean`:
  - Fifth-pass ids are read and written, and the Clojure reader `text.clj` reads the same forms:
    - An item id: `n` is `Id.ofNat n`; an id the gate made is `<act id>#<index>`.
    - An agent: `a<value>` is made from no person; `a<person>_<value>` is made from her.
    - `agents=<agent>:<person>` holds `AgentId`s. `makers=` and seats take `Id`s.
  - A digest is its code with `.` between the numbers (C16). An exact cover is written `<part>x<code>`.
  - A voice's body is `voicefor/<code>/<under>`.
  - A `sent` line carries `Sent.acts` as `<c>:<party>,…` (C15). `y` stands for `other`, in owner settings too. Without `y`, readNeon8aRed did not read back.
- `Ask.lean`:
  - Every question parses ids with `parseId`.
  - C's `wins`, `silence` and `page` questions read each seat, named by its ownership id, as the seat's person. The frozen core's `family` is by person. Without this, C showed 13,866 "other" differences, all the harness's own.
- `Main.lean`:
  - `toV5` and `v5Differs` added. `MACHINE_V5` logs the cases where the two tables differ.
  - `pairs` adds edition 3 and counts the histories where `.v5` and `.v3` differ.
- `Edition2H.lean`, `FalseH.lean`: the forced type changes (`Id.ofNat`, `AgentId`).
- `Edition3H.lean` (new; the list was written by a subagent, and I built it and checked that it reads back):
  - 123 guard histories on `.v3` (`e3-`) and 12 on `.v5` (`e3v5-`). Sentence 8 judges the `.v5` ones under `.v3`.
  - 40 guards are left out (`leftOut`): `runBase`, variant tables and `#check_failure`.
  - k313 and law60 run on the base's own line, so they are left out. They are not in `v5Histories`.
- Clojure:
  - `b.clj` and `e.clj` match the base's `agents=` record by the agent's whole id (`t/agent-key`), not by the number at its end.
  - `main.clj` counts `e3-` and `e3v5-` on their own.
- **E's input (laws 40, 43, 60; K255, K310)** stays as round 1 made it: the base's record (`agents=`, first claim), never the root of the agent's lend. It now uses the whole agent id.
  - E reads the first policy. The core reads the policy at the judging point. Every generated case has one policy, so this changes nothing in this run.

## The ten sentences, beside run 3's last

| # | Run 3, last | Now (frozen core) |
|---|---|---|
| 1, 2 | PASSED | PASSED, PASSED (18 files) |
| 3 B | PASSED, 0 | FAILED, 37 (19 on new kinds): other 31, empty-right 3, lend-not-hers 3 |
| 4 C | PASSED, 0 | **PASSED, 0** (0 of the 2,477 new-kind cases differ) |
| 5 D | PASSED, 0 | FAILED, 883 (631 on new kinds): draft-live 572, other 275, order 36 |
| 6 E | 563 | FAILED, 158 (95 on new kinds): agent-receipt 154, other 4 |
| 7 F | 80, table 0 fields | FAILED, 2 (both on new kinds): making-seat 2 |
| 8 | 12 | 19 + 18 + 13, and 32 of edition 3's 96, and 0 of the 6 `.v5` guards |
| 9 | 375 | 406 of 906, plus 198 of 252 on new kinds |
| 10 | PASSED | PASSED |

- **Sentence 8, run 3's 222 histories (19):** order 13, sign-in 2, persons-record 2, replaces-blind 1, uncited-ownership 1.
- **Sentence 8, edition 3's 32:** other 12, draft-live 7, order 3 or more, sign-in 1. The rest are in `conform-run.txt` from line 1032 and are not sorted further.
- **Sentence 9, the 406:** sign-in 211, order 106, foreign-cite 20, voices-cited 17, other 15, part-mismatch 10, two-of-a-mark 9, count 8, uncited-ownership 6, self-lend 4.
- **Sentence 9, the 198 on new kinds:** sign-in 44. The rest are in the run.
- **B's 31 "other":** 11 are run 4's draft "names what is not started". The rest are ends that the frozen core now refuses (law 59: an end that is not hers is answered "not there"). I worked this from the smallest cases and did not check each one.
- **E's 154:** `seenBy` and the base's record (map C12). The frozen core should have closed this. I did not check why it is still there.

## In the whole step, where a check is not built yet (counted apart)

- **The sign-in:** 3 in sentence 8 (2 in run 3's histories, 1 in edition 3's). 211 in sentence 9, and 44 more on new kinds.
- **A key's signature:** the run names no such cause, so it is not counted. This count is open.
- **The making of a lane, not built:** 49 in sentence 8 (25, 7, 5 and 12 by kind), 0 in sentence 9.
- **Also not built:** uploads, 15 in sentence 8 and 258 + 37 in sentence 9, and one change of the policy by its hand.

## The harness rows of `R4/builds-lists.md`

- **Mended here:**
  - K269 and K283: act ids and item ids as the frozen core models them, both sides of the case text.
  - K249: an act id with a lane.
  - K255 and K310: the record, by the whole agent id.
  - K253 and K315: an agent made from her person can be read and written.
  - The generator still draws `aN` (no person). Making ids in the generated cases is left to brief A's door.
- **Taken earlier, standing:** K226, K254, K225.
- **Left as the list says:** K233 in part, K234, K235, K231, K232, K230, K236, K237, K238, K177, K192, K221.
- **Followed, not mended:** K313. A second claim is still among the generated cases, and the machine reads the first.

Not done, for lack of budget:
- The v5/v3 differences are not sorted by cause.
- B's "other" and E's 154 are not checked in Lean.
- `proofs/pairs.err` and the Bash `sed -i` (one line, `Id.run` to `_root_.Id.run`) went against COMMON's rules. The `sed -i` should have been an Edit, and `pairs.err` is left in the worktree, not committed.

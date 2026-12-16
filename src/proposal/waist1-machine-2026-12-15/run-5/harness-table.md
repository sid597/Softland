# Run 5, change 7: the builds held under `Table.v5` (`5-table.md`)

Worktree `path2/conformance`, commit `65fbfa12` (on `26d21f7c`). Frozen core `28c5f962`. Run: `proofs/compare/run conform 20261215`, output kept in `proofs/.lake/scratch/r5table/conform-run.txt` (3 min 8 s).

## A's commit
`builds.edn` `:A` pinned at `c65e9157c5633a8b344939a996787e899e8917ce` ("A2 part 2 done", head of `path2/act-door` as the runner named it; not merged), 12 files hashed with `git show c65e9157:<path> | sha256sum`. At `c65e9157` the rule `:signed-in-is-the-sender` is gone from `declaration/rule-checks`; `stray-reason` now refuses `:sender-not-who-signed-in` itself, so `a_door.clj` takes the rule when it exists, else nothing more. `write-copies!` now rewrites a copy whose bytes are not the file `builds.edn` names (it only wrote missing ones): the run wrote A's 9 changed files. Sentence 2 PASSED (30 files); sentence 11 PASSED (`A-PASSED`).

## T1 to T7
- **T1 the ids: done**, in `conform/v5.clj` `case->v5`: an act's i-th start gets `<act id>#<i>`, the machine's text of the pair (`Text.lean` `idText`). The output shows them (e.g. `id=P.p2.901#0`, `src=P.p2.901#0`, run file line 179). The state's ids stay numbers (the deploy's). The mapping to A's hash is by the pair *in principle*; the builds get the pair's text, not A's hash (see T5).
- **T2 the names: done** as one pass over the drawn case, not inside the generator's draws: stands, ends, `based=`, `src`, `replaces`, an owner state's seats, a voice's content (its starts, ends) and its `under`. A case that asks `run` carries across acts as `toV5` does; any other case carries each act's own names only (the `else` branch of `v5Differs` carried none). A number written twice in one act names its first start. While shrinking, each smaller case is carried again, so the indexes are made again. `gen.clj` still draws `:fresh` numbers.
- **T3 the agents: done** in the same pass: `:agent.N` becomes `:agent.<p>_N`. `p` is the first person the base's `agents=` names for N; when no one claims it, person 1, which is a default I chose. The record's claims and the makers are carried. The generator does not stop drawing an agent's start sent by another: under `.v5` the machine refuses it, and the build is compared on that.
- **T4 the machine: done.** `Ask.lean`: `tbl` comes from a class `AskTable`. `machine ask v5` and `machine table v5` ask `Table.v5`; plain `ask` and `table` stay `.v3`. `machine.clj` has `*table*`. The `MACHINE_V5` count is left in place (no longer read by sentences 3 to 7).
- **T5 two processes: not done.** The cases do not go through A's JVM. B to F read `<act>#<i>`, which is the pair A's `item-id` hashes, not A's hash itself. A build that relied on the form of A's id would not show here. Left for the next step.
- **T6 string ids: not read; tried by running.** No build threw on a string id (B, C, D, E show 0 differences under `.v5`; F's causes are the same three as under `.v3`). I did not read B to F for sorting or arithmetic on ids.
- **T7 A's commit: done** (above).

## Each sentence, under `.v5` (decides) and `.v3` (counted apart)
| # | `.v5` | `.v3` |
|---|---|---|
| 3 B | PASSED, 0 of 138,053 questions | 0 |
| 4 C | **PASSED, 0** of 67,468 | 376 (`tbacked` other 289, uncited-voices 87, as at `26d21f7c`) |
| 5 D | PASSED, 0 of 60,000 | 0 |
| 6 E | PASSED, 0 of 51,364 | 0 |
| 7 F | FAILED, 3,086 in 4 kinds; table 6 fields against `.v5` | 3,086; table 6 fields against `.v3` |

Sentences 1, 2, 10, 11 PASSED. Sentences 8 and 9 are untouched by this step: they still run under `.v3` and FAIL as at `26d21f7c`. I did not compare their numbers line by line. The red runs end in `IndexOutOfBoundsException` at `join/policy-at` (join.clj:79). The run at `26d21f7c` (`r5harness/conform-run-2.txt`) ends the same way, so this step did not cause it.

## Each build's `.v5` differences by cause
Only F has any. The causes are the harness's own sort; I did not shrink them by hand this step.
- 2,627 silent-voice-level: **the core's edition 4** (D4, law 20: a voice at level 0). F is to follow it.
- 391 other: mostly `none`/`close` on a voice (K341), as at `26d21f7c`. Not read.
- 68 count: **the core's** D11 (`countHeld`, `liveRows`). F is to follow it.
- Table:
  - `lanes-pace`/`lanespace` and `door-distances`/`doordistances` (4 fields) are **the harness's**: names still to map.
  - `narrowing` and `voice` levels (2 fields) are **F's**, against D4.

**C, 376 to 0.** Under `.v5` the machine agrees with C on every `tbacked` case where `.v3` did not. So the 376 rest on what `.v3` and `.v5` judge differently (made ids, agents), not on C. Assumed, not checked by hand.

## Left
- T5 (A's JVM gives the ids) and a read of B to F for T6.
- The generator's side of the base's first acts: `gen.clj` draws no base line and no case that asks the deploy's lock. `join/policy-at` does not run a base line, so the 17 `e4b-` histories are counted and not compared. Not started.
- The red runs' crash at `join/policy-at`.
- Sentence 8 and 9 under `.v5`.

## Against the rules
One doc-comment line of `Ask.lean` was changed with `sed -i`, not with the Edit tool. About 65 tool rounds, against 60.

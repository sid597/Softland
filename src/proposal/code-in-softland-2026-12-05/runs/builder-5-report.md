# Builder 5's report: the bench for the trial

Done: the bench, the files' side, the tasks and their checks.
`runs/trial/BENCH-READY.md` holds how to use them and what was run.

**Store's side (ran 20:01-20:02, runtime of port 8900, own sign-in).**
`base` = "kept" at `26937a0e`, cut B (core's `import!`): 135 files, 112 acts
accepted, 28,239 facts. `edges` on `base`: builder 2's 30,700 edges joined
by builder 1's `x1.cutc` functions, 30,653 things, 361 acts accepted.
`t0`..`t3` on `base`; one run per task, kept by session id between calls.

**Bench (`bin/x1s`, `src/x1/b5/bench.clj`).** All 13 calls, one JVM a
call (6-16 s). Checked on `t0`: every call once; a set-part twice (the
second's `:replaces` names the first's fact, read back from the lane's
acts); add and drop; `out` then `compare!`: t0 134 same + 1 changed (the
change left there); **t1 untouched 135 of 135**. `files`/`scan` read the
whole lanes (16 range reads, 28,239 places, 5.1 MB) and say so; `uses`/
`used-by` answer from the subject's edges and say so. No cache.

**Files' side.** `scratchpad/trial/f/t1..t3`: `git archive` of "kept",
`git init`, one commit (author `trial <trial@example.invalid>`), 135 files.

**Checks on untouched trees: all NOT DONE**, for the task's own reasons
(t1: max-facts 256, 51 lines state the old limit; t2: `whoami` is
`:command-not-known`, not listed; t3: old name on 14 lines, new one not
defined). The proofs pass on the untouched tree: 125/0, 754/0, 297/0,
75/0; `read-path-pure-proof` takes 382-429 s under tonight's load, so a
check takes about 8 minutes. Controls: check 2 on a copy with one entry
added passes all but the proofs (not run); check 3 on a copy renamed with
perl: **DONE**, proofs passing (429 s for read-path).

**Task 1 (ran, then read).** With only the def at 300, pure-proof has 6
FAILED (748 PASSED); the other three pass. Two numbers depend on the limit
by a sentence: `max-act-bytes` ("is `max-facts` times (65,536 + 8,192)")
and the read path's `:run-start-places` ("whole in one call"); the check
holds both derivations. `door_proof.clj` holds "300 facts" to be too many:
wrong at exactly the new limit (a Rama proof; not run by the check). 256 is
also `max-id-text` and several other bounds, so a blind replace breaks
them. The check's "no sentence says 256" is 11 patterns from my reading: a
paraphrase it does not know passes.

**Wall: the runtime on 8900 was OOM-killed at about 20:32** (dmesg), and
its in-process store with every lane of the bench; my control's proofs ran
then and were part of the memory pressure. I start no runtime: when one
listens on 8900 again, `scratchpad/b5/resetup.sh` makes the store's side
again (about 70 s). Restarted by the orchestrator at 20:40; `resetup.sh` ran
20:41-20:42; untouched t1 out = 135 of 135; part ids unchanged (fixed seed),
lane ids new.

**Other walls and departures.** `time` is not installed (first setup failed,
rerun). The trial began (t1, 20:25) before BENCH-READY was written; my
lines in the bench log (t0, and one t1 `out` at 20:05) are left in place.
I added `.cpcache/` to `.git/info/exclude` in the three folders.

**Files made.** `src/x1/b5/bench.clj`; `bin/x1s`; `runs/trial/TASKS.md`,
`BENCH-READY.md`, `check-t1.sh`, `check-t2.sh`, `check-t3.sh`,
`proofs-of.sh`; `runs/builder-5-notes.md`, this report. Scratch:
`scratchpad/b5/` (state, outputs, control copies), `scratchpad/trial/f/`,
`scratchpad/trial/s/check-home`.

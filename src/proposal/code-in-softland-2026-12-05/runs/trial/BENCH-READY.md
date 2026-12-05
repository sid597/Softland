# The bench is ready (builder 5, 5 December 2026)

**First: the runtime on port 8900 died at about 20:32 UTC** (ran: the
kernel's log says "Memory cgroup out of memory: Killed process 14608
(java)", builder 3's runtime; the bench log has `could not connect` from
20:32:28). It ran on an in-process cluster, so its store went with it:
`base`, `edges`, `t0`..`t3` and anything the trial's agent of the store had
written in `t1` are gone. My proofs (a check, about 1.3 GB) were running
then, beside the trial's and other builders' JVMs: I may have been part of
the pressure. When a runtime listens on 8900 again, run
`/tmp/claude-0/s/224808294213/scratchpad/b5/resetup.sh` (about 70 s): it
sets the old state aside and makes the store's side and the signed-in
folder of check 2 again. Until then the bench and check 2 cannot run;
checks 1 and 3 do not need the runtime.

**20:42 UTC: the bench is up again** on the new runtime (see the first
lines under "For the orchestrator").

The trial's tasks: [TASKS.md](TASKS.md), the same words for both agents.
Each task's check: `runs/trial/check-t1.sh <tree>`, `check-t2.sh <tree>`,
`check-t3.sh <tree>` (paths from the experiment's folder,
`src/proposal/code-in-softland-2026-12-05/`). A check prints DONE, or NOT
DONE with its reasons. It runs the store's four pure proofs, which take
about 6 to 7 minutes on this machine as it is loaded tonight
(`read-path-pure-proof` alone took 382 s on an untouched tree).

## For the agent of the store

You have no files of the code. The code is in Softland's store, on the
runtime at port 8900: "kept" at commit `26937a0e`, one thing for each file
and one for each part of a file (a top-level form, or the gap between two
forms; a markdown section; a run of lines). You read it, change it and
bring it out with one command line, `bin/x1s`, in the experiment's folder:

```sh
B=/home/user/Softland/src/proposal/code-in-softland-2026-12-05/bin/x1s
export X1S_TASK=t1        # t1, t2 or t3: the task's lane; every call reads and writes there
```

Each call is one JVM and takes 6 to 16 seconds. Each call reads the store;
nothing is kept between calls. Each call appends one line to the bench's
log (what it read and wrote, and its time): you need not look at it.

| call | example |
|---|---|
| the paths under a prefix, with parts and bytes | `$B files src-store/softland/store/gate` |
| the parts of one file in order: number, row, kind, bytes, id, name | `$B parts src-store/softland/store/gate/stamp.clj` |
| the text of one part, by id | `$B part 999301c0-d5f3-3d18-7820-b33d547ed857` |
| the text of one part, by file and name (n-th if several) | `$B part src-store/softland/store/gate/stamp.clj next-stamp` |
| the parts that have a name, in every file | `$B named next-stamp` |
| what a definition uses inside "kept" | `$B uses softland.store.gate.stamp/next-stamp` |
| the definitions that use it | `$B used-by softland.store.gate.stamp/next-stamp` |
| every part whose text matches a regex (Java syntax), with the lines | `$B scan 'next-stamp' src-store` |
| a part's text becomes a file's content | `$B set-part <id> new-text.clj` |
| new parts after a part, cut from a file | `$B add-part src-command/softland/command/main.clj after <id> new-form.clj` |
| take a part out | `$B drop-part <id>` |
| the tree, through your task's lane then the base, into a folder | `$B out /tmp/claude-0/s/224808294213/scratchpad/trial/s/out-t1-a` |
| the store's four pure proofs in a folder | `$B check /tmp/claude-0/s/224808294213/scratchpad/trial/s/out-t1-a` |

What to know:

- `files` and `scan` read the whole of the lanes (16 reads, about 5 MB):
  the store has no read by a prefix of a path or by text. They say so.
- `uses` and `used-by` answer from the relations of the code as it was at
  the commit: a change you make does not change them. They say so.
- `set-part`: give a file that holds the whole new text of the part. A
  form's part holds no newline after its last bracket (the gap after it
  does): one last newline of your file is left out. When the new text is
  one form, the part's kind and name follow it (a renamed `defn` is found by
  `named` under its new name).
- `add-part`: the file may hold one form or several; they are cut as the
  store cuts Clojure, and a blank line is put between them and the part you
  name. `drop-part` leaves the gaps on each side of the part.
- Change the code only with `set-part`, `add-part` and `drop-part`. To see
  whether the task is done, bring the tree out into a new folder under
  `/tmp/claude-0/s/224808294213/scratchpad/trial/s/` and run the task's check
  on it, e.g.
  `bash /home/user/Softland/src/proposal/code-in-softland-2026-12-05/runs/trial/check-t1.sh /tmp/claude-0/s/224808294213/scratchpad/trial/s/out-t1-a`.
  Do not edit the folder that `out` made: what counts is what the store holds.

## For the agent of the files

Three folders, one for each task, each a copy of "kept" at `26937a0e` with
a git repository of one commit, so that `git diff` shows what you changed:

- task 1: `/tmp/claude-0/s/224808294213/scratchpad/trial/f/t1`
- task 2: `/tmp/claude-0/s/224808294213/scratchpad/trial/f/t2`
- task 3: `/tmp/claude-0/s/224808294213/scratchpad/trial/f/t3`

Work with your usual tools in the folder of the task. The tasks are in
`TASKS.md`; to see whether one is done, run its check on its folder, e.g.
`bash /home/user/Softland/src/proposal/code-in-softland-2026-12-05/runs/trial/check-t1.sh /tmp/claude-0/s/224808294213/scratchpad/trial/f/t1`.
Commit nothing; the diff is the record.

## For the orchestrator

- **20:41-20:42 UTC, made again** (`resetup.sh`, ran) on the restarted 8900: `base` (135 files, 112 acts accepted, 28,239 facts), `edges` (30,653 things, 361 acts accepted), `t0`..`t3` empty, one run per task, and the check-2 folder signed in anew (`who` there answers with a new agent).
- Ran: `out` of untouched `t1` then `compare!`: **135 of 135** the same as git's ids. The lane ids are all new (in `scratchpad/b5/home/x1s-state.edn`); `t0`'s test change is gone.
- The part and file ids are **not** new: arm K draws them from a fixed seed in path order (`x1.cut/arm-k-ids`, seed 20261205), and edge ids are made from their ends, so they are the same as before the kill (ran: `next-stamp` is `999301c0-…` again). An id an agent noted before 20:32 still names the same part; only what was written in the lanes is lost.

What a run printed, what I read in source, and what I judge are marked.
The notebook is `runs/builder-5-notes.md`.

**The store's side (ran, 20:01-20:02).** On the runtime of port 8900, under
the bench's own sign-in (agent "bench", `SOFTLAND_HOME`
`scratchpad/b5/home`): `base` = "kept" at `26937a0e`, cut B, arm K, by the
core's `import!`: 135 files, 112 acts, 112 accepted, 28,239 facts. `edges`
builds on `base`: builder 2's 30,700 edges joined to `base`'s parts by
builder 1's `x1.cutc` (`part-index`, `join-edge`, `edge-id`), 30,700 joined,
30,653 things, 361 acts, 361 accepted. `t0`..`t3` each build on `base`. Each
task has a run of its own, lent its lane, `base` and `edges`; the lane and
run ids are in `scratchpad/b5/home/x1s-state.edn` (ids only, nothing that
the store holds).

**What I ran to check the bench (t0, 20:02-20:05).** Every call once:
`files`, `parts`, `part` by id and by name, `named`, `uses`, `used-by`,
`scan`, `set-part` twice on one part (the second replaces the first's fact),
`add-part` (a gap and a `defn`), `drop-part` of both, `out`. Then the core's
`compare!` (`bin/x1s bench-compare <dir>`): t0, with its one change left in,
134 same and 1 differing (`gate/stamp.clj`); **t1 untouched: 135 of 135
the same as git's ids.** A call takes 6 to 16 s wall clock; `files` and
`scan` read 16 ranges, 28,239 places, 5.1 MB. `check` on the untouched tree
from `out`: act-proof 125 PASSED / 0 FAILED, pure-proof 754/0,
read-path-pure-proof 297/0 (382 s), permission-proof 75/0.

**The three checks on an untouched tree** (ran 20:20, with
`CHECK_NO_PROOFS=1`, on `trial/f/t1..t3`; the proofs of those same bytes are
the run above, which passes): all three NOT DONE.

- t1: "max-facts is 256, not 300"; "51 lines still state the old limit or
  a number made from it" (listed).
- t2: `whoami` exits 2 with `{:could-not :read-the-command :why
  :command-not-known ...}`; the command line given no command does not list
  it; no entry `"whoami"` in its list of commands. (`who` prints the
  agent's hello, exit 0.)
- t3: the old name stands on 14 lines (definition, 2 uses in code, 8 in
  `pure_proof.clj`, 4 sentences in two READMEs); `following-stamp` not
  defined. The keyword `:next-stamp` (2 lines, a key of the judge's form in
  `test-store`, another thing) is not counted.

**Controls that a done task passes** (ran): check 3 on a copy renamed with
one perl substitution (`next-stamp` -> `following-stamp`, the keyword
`:next-stamp` left): **DONE**, proofs 125/0, 754/0, 297/0 (429 s), 75/0.
Check 2 on a copy with one entry `"whoami"` (`:does who!`) added to
`commands`, run with `CHECK_NO_PROOFS=1`: `whoami` printed what `who`
printed, listed, entry there; its one reason "the proofs were not run". No
control for check 1 (a whole done task 1 is the trial's work).

**What I found about task 1** (ran, then read; details in the notebook):

- Ran: with only `(def max-facts 300)` changed, act-, read-path- and
  permission-proof pass as before; **pure-proof: 748 PASSED, 6 FAILED** (the
  seven limits; "257 facts"; "257 facts, each with a value over the bound";
  the maker's digest of refused acts; "a thing refused store-key-not-known
  ..."; "no act: 257 facts ..."). So the four pure proofs alone see six of
  the places, all checks of the number in `pure_proof.clj`.
- Read: the limit has two numbers that depend on it by a sentence only.
  `max-act-bytes` (18,874,368) says in its docstring that it **is**
  `max-facts` times (65,536 + 8,192); at 300 it is 22,118,400, or the
  docstring stops deriving it, and 18,874,368 stands in READMEs and in
  `pure_proof.clj`'s 288-fact act built to land on it exactly. The read
  path's `:run-start-places` is 256 "so an entity that one act wrote is
  whole in one call". The check holds both: a derivation still stated must
  hold.
- Read: sentences in `src-store/softland/store/README.md` (390-394, 834,
  1421), `test-store/softland/store/README.md` 103, `query.clj` 54; labels
  and code in `pure_proof.clj`, `module_proof.clj`, `door_proof.clj`. In
  `door_proof.clj` 1008, "300 facts that each hold a value" is held to be
  `:too-many-facts`: at the new limit that act is accepted, so the door's
  proof goes wrong at exactly 300. The door and module proofs are Rama
  proofs and the check does not run them; their lines are in its patterns.
- Read: 256 has other uses that a blind replace breaks: `max-id-text` (the
  fifth of the seven limits), ids "of 256 characters", the wire's
  `max-text`, the runtime's `max-waiting` and watches, 256 KiB weights,
  Auth's texts.
- Judged: the check's "no sentence says 256" is a list of 11 patterns plus
  the two derivations, made from reading the tree; a paraphrase it does not
  know passes it.

**For the trial's reading.** The bench's log is
`/tmp/claude-0/s/224808294213/scratchpad/trial/s/bench-log.edn`, one EDN map
a call: `:time :task :call :args :reads :read-kinds :places :read-bytes
:wrote-facts :wrote-bytes :answers :result :ms` (`check` adds `:proofs`).
Its first lines are mine, from the check of the bench: every line with
`:task "t0"`, and the one `t1` line before 20:06 (an `out` of the untouched
lane). I left them in place: the trial had begun writing to the same file
when I came to move them (its first `t1` call is at 20:25), and a rewrite
could lose one of its lines.
The lane `t0` holds my test change; `t1`..`t3` are untouched.

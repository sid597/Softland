Written on 17 December 2026, after `D1 done:` (`3c5710ca` on `path2/deploy`), its review (`RD1`, `25a256dc` on `cloud/rd1`) and the cut for act 1 (`R5/ACT-1-CUT.md`). It mends what that review found in the deploy and the cut sorted before act 1, and nothing else.

Started by `launch D1m`, on Sid's machine, which opens it in pi on Sid's word of 17 December (it was written for opus at effort xhigh, and `LAUNCH_AGENT=claude launch D1m` starts it so). It works in the worktree `/mnt/data/projects/Softland-path2-deploy` on `path2/deploy`. The rehearsal's clusters live under `/mnt/data/projects/research/softland/deploy-rehearsal/` and nowhere else. It can run beside `C2b` and `RC2a`.

# Run 5 · D1m: the deploy's mend before act 1

## The goal

With one node and one copy, the backup is the store's only second copy,
and the steps of the deploy are followed once, by hand, on a machine
that has never run them. `RD1` showed that the program that runs the
node can reach another cluster, that a copy of the depots can be put
back wrong with no word, and that the steps stop on a new machine. Mend
the six things below, each shown red first with `RD1`'s own probe where
it has one, then green, and leave the steps as a page that can be
followed cold.

Paths are from `/mnt/data/projects/Softland-path2-deploy`; `R5` is
`src/proposal/waist1-machine-2026-12-15/run-5`.

Work in this one session. Start no subagent. Load the `rama` and
`rama-pitfalls` skills before any Rama is read or written.

## What exists

- **`D1`'s work**, on this branch: `bin/store-node`,
  `src-store/softland/store/depots_copy.clj`, `ops/store-worker.yaml`,
  `test-store/softland/store/node_hand.clj`, `R5/deploy-steps.md`,
  `R5/deploy-report.md`, `R5/rehearsal/`. `R5/D1-rehearsal-cluster.md`
  on `main` is its brief: what Sid decided, how the rehearsal's nodes
  were brought up, and "What not to touch", all of which holds here
  too.
- **`RD1`'s report and probes**, not on `main` yet:
  `git show origin/cloud/rd1:src/proposal/waist1-machine-2026-12-15/run-5/reviews/rd1/RD1-report.md`,
  and beside it `rd1_probe_store_node.sh`, `rd1_probe_depots_copy.clj`
  and `rd1_audit_logs.py`. If the ref is not there: `git fetch origin
  cloud/rd1`. Copy them to
  `/mnt/data/projects/research/softland/deploy-rehearsal/d1m/rd1/` and
  run them from there, unedited.
- **The cut**: `R5/ACT-1-CUT.md` on `main`. Its rows "On the deploy"
  are this page's six. Its list "After act 1" holds the rest of `RD1`.
- The store on this branch is `b19682b1`'s. The store's mend (`H4m`)
  is not here and is not needed here: nothing below depends on the
  judge.

## The work

Each item: the red first, kept; the mend; the green, kept; and where a
real node is needed to show it, on a real one-node cluster of the
rehearsal.

1. **A root reaches its own cluster and no other** (`RD1` 1).
   `bin/store-node` marks a folder, but every root speaks to
   `localhost` on the same ports. So `up` on a second root passes its
   port checks on the first root's listeners and joins that cluster,
   and `destroy`, `launch` and `update` on a root that is not up act on
   whichever conductor listens. No command may act on a cluster that is
   not its root's: hold that in the program, not in a line of the
   steps. A node that hangs in an update must be endable by a command
   of its own root, after the depots' copy is taken (step 11 has no way
   today). Then steps 5, 9 and 11 say in order what is stopped before a
   second root is started on the one machine. Red: `RD1`'s probes 1A
   and 1B.
2. **A copy says what it holds, and `put-back` holds it to that**
   (`RD1` 2, and the first half of 5). A copy ends with a list written
   last and in one move: which store it is of, the partitions of each
   depot, the first and last offset of each, and each file with its
   size and digest. Until that list is written the copy is not one.
   `put-back` refuses, with a word and before it appends anything to
   either depot: a folder that is not there or has no list; a file
   that is missing, short or changed; a partition that is missing; a
   first file that does not begin where the list says; files of
   another store; a store that is not empty in either depot. A copy
   into a folder that holds another store's copy is refused. The order
   that makes a copy whole (the lanes' ends first, the base's after)
   stays, and the list is what shows that both reads finished. The
   steps say how a copy leaves the machine so that only a finished one
   does. Red: `RD1`'s probes A to F.
3. **A copy of large acts** (`RD1` 3). The copy holds 20,000 things of
   each partition in memory, on 32 threads at once, and reads 500 in
   one call; `put-back` thaws a whole file. Bound what is held by
   bytes, not by count, and bound how many partitions are read at
   once, so that a copy and a put-back of acts at the door's ceilings
   (`src-store/softland/store/door/ceilings.clj`) run in the heap that
   the steps give them. Red: a store that holds enough acts near the
   ceiling to fail today's copy.
4. **`put-back` is done when the store has judged what was put back**
   (`RD1` 5, the second half). Today it ends when the appends are
   acknowledged, and a writer let in then meets tables half made. The
   step ends on a check that fails until both gates have gone through
   what was appended; whether `put-back` waits itself or the step ends
   on `node-hand hold` is yours. The steps let no writer in before it.
5. **The worker's stack** (`RD1` 8). `act.clj` (the note above the
   depth's bound) says a task's thread takes the JVM's default stack
   unless `-Xss` names another, and that 2 MiB keeps more than half
   free at the deepest act the door lets in. Name it in
   `ops/store-worker.yaml`, and for the copy's own JVM. Show the
   deepest act the door lets in taken through the node, copied and put
   back.
6. **The steps run on a new machine** (`RD1` 4). Follow
   `R5/deploy-steps.md` from a bare image of the system Sid will rent
   (say which you took) with nothing but what step 0 installs and no
   `.m2` of this machine: the limit on open files, with the number the
   node really holds open under load and where it is set; the tools
   step 0 must install; the Rama zip among what step 1 copies; steps 8
   and 9 as commands that run there as written, with no placeholder.
   Every step, from the bare image to a store that takes an act and a
   copy put back.

Beside the six, in the steps' text only: a second run is started with
the store's number of tasks (`RD1` 9); "any number of tasks" becomes
what was run (a power of two, and only down); each number in the steps
that the rehearsal's logs do not hold (`rd1_audit_logs.py` lists them)
is corrected from the logs or taken out.

## Not here

- The rest of `RD1`, which the cut puts after act 1: `store-node`'s
  false success of an update, the rotated log in `stop`, a backup whose
  copy fails, the memory setting checked by number (`RD1` 6); a guard
  in `second_run.clj` (9); the report's own numbers (10); the gaps of
  `node-hand` and the smaller faults (11); starting the node again
  after the machine restarts.
- `D2`'s: Auth's module and its memory setting, Store with Auth and the
  runtime measured together, the size of the machine, one act at each
  of the door's ceilings on the mended store, `setup` and `serve`.
- A fault you find that is not in this page: report it with the test
  of the cut it meets, or "later". Mend it only if one of the six
  cannot be shown without it, and say so.

## What done is

- Commits on `path2/deploy`, in its worktree, by concern. The last
  one's message begins `D1m done:`. Nothing merged, nothing pushed.
- Each of the six shown red and then green, the outputs kept under
  `/mnt/data/projects/research/softland/deploy-rehearsal/d1m/`, with
  the command beside each. `RD1`'s probes 1A, 1B and A to F fail to
  break what they broke.
- `R5/deploy-steps.md` followed once from the bare image, each step
  beside the command that ran and what it printed.
- A section "D1m" in `R5/deploy-report.md`: the six, each with its red
  and green; every change beyond this page; each choice made for
  someone who runs Softland and where it lives; what `D2` must run
  again; what you found and did not mend, sorted by the cut's tests.
- Every process and container you started is stopped, by its id. The
  folders stay.
- Your last reply, in at most ten lines: each of the six, done or not;
  what comes to Sid. By the cut a mend gets no review of its own: it
  is held by `RD1`'s probes run again and by the next review that runs
  anyway.

## What comes to Sid

Findings with your position, not picks. Anything that would cost
money, or touch a folder outside the worktree and the rehearsal's, is
asked before it is done; this session refuses what would be asked, so
such a step is left and reported.

## What not to touch

- Everything under "What not to touch" in `R5/D1-rehearsal-cluster.md`
  holds: `/mnt/data/rama` is not a scratch folder; every command that
  starts, stops, deploys, destroys, backs up or restores names the
  rehearsal's root in the command itself; stop only what you started;
  take no port that something already holds; the one lock for each
  step that loads the machine; no `rm`, no `git checkout`, `restore`,
  `reset` or `clean`; nothing kept under `/tmp`; zsh.
- **Item 1 is about a command reaching the wrong cluster.** Show its
  red inside the rehearsal's own containers or against listeners you
  started yourself, never against a cluster of this machine that you
  did not start.
- `path2/module`, `path2/callers`, `main` and their worktrees: read
  them, change none. Commit only on `path2/deploy`, your own paths by
  name: `git add -- <path> && git commit -m "…" -- <path>`. No push, no
  merge, no attribution line of any kind.
- `proofs/LAWS.md`, `proofs/PASS-3.md`, any "Decisions of …" section.
- Never read `src/app/server/env.clj` or a `.env` file.

Written on 17 December 2026, after `H3 done:` (`b19682b1`), on Sid's word to split the rehearsal (`R5/drafts/D-rehearsal.md`) and start now the half that needs the store alone. The other half, `D2`, waits on the callers and on Sid's merges, and has no prompt yet.

Model opus, effort xhigh. Started by `launch D1`, which makes the worktree `/mnt/data/projects/Softland-path2-deploy` on a new branch `path2/deploy` from `b19682b1`. The cluster of the rehearsal lives under `/mnt/data/projects/research/softland/deploy-rehearsal/` and nowhere else. It runs beside `H4a` (in `path2/module`'s worktree) and the reviews (in scratch copies).

# Run 5 · D1: the store alone on a real cluster, thrown away at the end

## The goal

The first kept act cannot be undone, and the store has only ever run on
Rama's in-process cluster. Run the store's module as it is at
`b19682b1` on a real Rama 1.6.0 cluster of one node with 32 tasks, on
this machine, and throw the cluster away. By the end each of these has
run once, with the command and what it printed:

- the launch, with the memory setting it needs;
- a module update and a restart of the workers, with acts arriving;
- a second run of the gates over the same depots;
- a backup taken and restored.

`setup`, `serve`, a sign-in and the first acts through the callers are
`D2`'s. Nothing here is launched for real data, and nothing is kept.

Paths are from `/mnt/data/projects/Softland`; `R4` and `R5` are
`src/proposal/waist1-machine-2026-12-15/run-4` and `run-5`.

Work in this one session. Start no subagent. Load the `rama` and
`rama-pitfalls` skills before any Rama is read or written.

## What Sid decided

- **32 tasks** (16 December, sitting 3), as a setting of the launch.
  The number is written nowhere in the module's code.
- **One node, one copy, the free licence, and daily backups kept off
  the machine** (17 December, `R5/drafts/D-rehearsal.md`). With one
  copy, the backup is the store's only second copy.
- **The memory outside the heap is set at the launch and again at
  every update** (`R5/later.md`, "Steps of a deploy").
- Nothing here spends money: every step runs on this machine.

## What exists

- **The store at `b19682b1`.** `src-store/softland/store/module.clj`
  and `module/README.md` ("Failure", "Starting a second run",
  "Launching"). The module has 15 tables
  (`src-store/softland/store/record/tables.clj`).
- **The proofs' hands.** `test-store/softland/store/cluster_hand.clj`
  and `hand.clj` open a door on a cluster, send acts, read every table
  on every task, and hold the tables to what the pure step makes of the
  two depots (`gates_proof.clj` uses them). They have only been given
  an in-process cluster. Whether they take a cluster manager of a real
  one is yours to find.
- **The two-node probe.** `R4/night/two-nodes.md`: about 1 MiB of
  memory outside the heap for each table on each task; with 13 tables
  and 32 tasks a launch passed at Rama's default of 500 MB and an
  update failed, with the store closed to writes for about 11 minutes;
  the setting is `worker.max.direct.memory.size`, given with
  `--configOverrides`, and it cannot be raised through
  `worker.child.opts`. Its files:
  `src/proposal/path2-module-probes-2026-12-15/two-node/` on
  `path2/module-probes` (worktree
  `/mnt/data/projects/Softland-path2-module-probes`), with a README;
  the release it unpacked and its nodes' folders under
  `/mnt/data/projects/research/softland/path2-module/two-node/`; the
  Docker image `n3-rama-node:1`, still on this machine.
- **The deploy branch**, `fix/auth-and-deploy-readiness` (`fcffdef8`,
  13 December, not merged, written before the act's form changed):
  `bin/land deploy runtime` (it says `--tasks 4` and launches Store and
  Auth), `bin/softland-node`, `docs/deploy-readiness.md`, and
  `softland-modules-jar` in `src-build/build.clj`. It has never run on
  a conductor's cluster.
- **Rama 1.6.0**: `/mnt/data/rama/rama-1.6.0.zip`. Copy it; see "What
  not to touch" for the rest of that folder.
- Other programs run on this machine now: three or four sessions with
  their JVMs and in-process clusters, and a set of Supabase containers.
  The machine has 24 threads and 62 GiB.

## The work

0. **Say what you start from.** The worktree's commit; how the cluster
   will be brought up (containers, as the probe did, or a folder of its
   own with its own ports); its ports, held against what already
   listens here; how much memory it may take. Keep the whole rehearsal
   under about 12 GiB unless a step shows that it needs more, and say
   so when it does.
1. **The jar and the launch.** A jar of the store's module from this
   branch's `src-store`, and a launch command with the number of tasks
   as a setting. Bring over from `fcffdef8` only what this needs, by
   hand; merge nothing. Auth's module is `D2`'s.
2. **The memory, red first.** Launch at Rama's default and do one
   module update; keep what happened. Then find a value at which a
   launch, an update and a restart of the workers each pass, and say
   how you chose it and with what margin. The probe's rule of thumb
   gives about 480 MiB for 15 tables on 32 tasks, and more during an
   update; that is an estimate, and yours is the measurement.
3. **Acts on the real cluster.** Through the door, with the hands'
   acts: the base's first acts and a few thousand things over enough
   lanes that every task holds some. Then every table on every task
   held to what the pure step makes of the two depots. If the hands
   cannot drive a real cluster, say what stands in the way and what it
   would take, and go on with what can run.
4. **An update and a restart while acts arrive.** The same comparison
   after each. Say how long the store took no writes.
5. **A second run.** A second module over the same depots with the
   same number of tasks: the same tables. Say what memory two modules
   need together.
6. **A backup, restored.** The draft left this out; with one copy it
   is on the road to act 1.
   - Read what Rama's documentation gives for a backup. `bin/land` has
     `backup` and `restore-drill` from July as an example of one way,
     not as the way.
   - Take a backup while acts arrive, and one with the workers
     stopped. For each: throw the cluster's data away, restore into an
     empty root, start, and hold every table to what the pure step
     makes of the restored depots.
   - One thing to look for by name. A lane's act carries the base
     point its door saw. A backup that holds the base's depot from an
     earlier moment than a lane's could restore an act whose base
     point the base no longer has: it would wait in its lane for ever,
     or be judged at a point that later means another policy. Whether
     a backup of a running node can come out like this has not been
     run; it is a session's reasoning. Show it or rule it out.
   - Say which way of taking a backup you would give Sid, and what a
     restore costs in time.
7. **Stop** every process and every container you started, by its id.
   Leave the folders.

Note beside each step how long it took.

## What done is

- `R5/deploy-steps.md` on `path2/deploy`: the steps of the real deploy
  that this half covers, in order, each beside the command that ran
  and what it printed, with the places marked where `D2` adds its own.
- `R5/deploy-report.md` on `path2/deploy`: each step, ran or not; the
  red runs; the memory value and how it was found; what the node needs
  in memory in all (Sid chooses a machine by it); the backup, with your
  position; each choice made for someone who runs Softland; where a
  run differs from `R4/night/two-nodes.md`; what `D2` must run again
  if the mend on `path2/module` changes the tables.
- Commits on `path2/deploy`, in its worktree, by concern. The last
  one's message begins `D1 done:`. Nothing merged, nothing pushed.
- A session does not judge its own build: a fresh session of another
  model reads this before the real deploy, and your last reply says so.
- Your last reply: each step ran or not, the memory value, the backup
  in one line, and what stands between this and `D2`, in at most ten
  lines.

## What comes to Sid

Findings with your position, not picks: the memory setting; how a
backup is taken and how a restore is done; the size of the machine.
Anything that would cost money, or that would touch a folder outside
the two named above, is asked before it is done; this session refuses
what would be asked, so such a step is left and reported.

## What not to touch

- **`/mnt/data/rama` is not a scratch folder.** It holds 5 GB of data
  from July and 8 GB of backups. Copy the zip out of it and do nothing
  else there. `bin/land` takes that folder as its root when
  `LAND_RAMA_ROOT` is not set: never run it, or Rama's own `rama`
  command, against that root. Every command that starts, stops,
  deploys, backs up or restores names the rehearsal's root in the
  command itself. Before the first start, print the root and stop if
  it is not under
  `/mnt/data/projects/research/softland/deploy-rehearsal/`.
- **Other programs.** Stop only what you started, by its id. No
  `docker system prune`, no removing an image, a volume or a network
  that this session did not make; the Supabase containers and
  `n3-rama-node:1` stay. Take no port that something already holds.
- **The one lock.** Each step that loads the machine (a start of the
  cluster, a launch, an update, a restart, a run of acts, a restore)
  is one command behind
  `flock src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`,
  so that it does not run beside another session's proof with a time
  limit. Do not hold the lock while the cluster only stands.
- `path2/module` and its worktree (`H4a` writes there now),
  `path2/callers`, `path2/module-probes`, `fix/auth-and-deploy-readiness`:
  read them, change none. A change one of them needs is a line of your
  report. Commit only on `path2/deploy`.
- `proofs/LAWS.md` and `proofs/PASS-3.md`: no session writes a law or
  answers a question. No "Decisions of …" section of
  `src-store/README.md`. `R5/drafts/D-rehearsal.md` stays as it is.
- Before a commit read `git log --oneline -3` and `git status --short`,
  and put your path in the commit itself: `git add -- <path> && git
  commit -m "…" -- <path>`. No push, no merge, no attribution line of
  any kind.
- No `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`, `git
  reset`, `git clean`, `git branch -d` or `-D`, `git stash drop` or
  `clear`. Sid's settings ask about each, and this session refuses what
  they would ask, so such a command stops your step. "Throw the data
  away" means a new empty folder beside the old one, not a delete.
  Nothing you want kept goes under `/tmp`.
- The shell is zsh: an unquoted variable is not split into words. Edit
  no source while a sequence of proofs still has one to start. Never
  open a file under a `runs/` folder whose name begins `raw-`. Never
  read `src/app/server/env.clj` or a `.env` file; name an environment
  symbol, never its value.

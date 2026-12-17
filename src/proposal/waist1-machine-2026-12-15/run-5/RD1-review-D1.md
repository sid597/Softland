Written on 17 December 2026, after `D1 done:` (`3c5710ca` on `path2/deploy`). `D1` ran the store alone on a real one-node cluster and wrote the steps of a deploy. Its last reply asks that a session of another model read the steps and the report before the real deploy. This is that read.

Run on a model other than `opus`, in one session, with no subagent. It is a review by reading: it needs no cluster. In a cloud clone, read `R5/CLOUD.md` first.

# RD1 · Read the rehearsal before anyone deploys from it

## The goal

Sid will deploy the first kept store from `R5/deploy-steps.md`, on a
machine he has not rented yet, with one copy of the data and a daily
backup. Find what would go wrong if he followed those steps as written,
and what the rehearsal claims without having shown it. A review's job
is to break the change, not to confirm it
(`.claude/skills/staff-product-architect.md`).

Paths are from `/mnt/data/projects/Softland`; `R4` and `R5` are
`src/proposal/waist1-machine-2026-12-15/run-4` and `run-5`.

## What exists

- The diff: `git diff b19682b1..3c5710ca` on `path2/deploy`, 36 files.
  The deploy: `bin/store-node`, `ops/store-worker.yaml`, `ops/rama.yaml`.
  Two new files of the store itself:
  `src-store/softland/store/second_run.clj` and `depots_copy.clj`. The
  hand that drives a real node: `test-store/softland/store/node_hand.clj`.
  The rehearsal's scripts: `R5/rehearsal/`.
- `D1`'s own account: `R5/deploy-report.md` and `R5/deploy-steps.md` at
  `3c5710ca`. Its prompt: `R5/D1-rehearsal-cluster.md` on `main`.
- The rehearsal's logs, 99 files, named by step:
  `/mnt/data/projects/research/softland/deploy-rehearsal/logs/`
  (in a cloud clone, `R5/reviews/d1-logs/`).
- What Sid decided: `R5/drafts/D-rehearsal.md`, "What Sid decided" (one
  node, one copy, 32 tasks, daily backups off the machine, where the
  owner's key is kept). The module's own notes:
  `src-store/softland/store/module/README.md`. The earlier probe:
  `R4/night/two-nodes.md`.

## Already known (do not spend time finding these again)

`D1` says these itself: Auth's module, its memory and its backup were
not in the rehearsal; no start after a reboot, no power loss and no
second machine were run; Rama's ports take no login, so the node needs
a firewall; where the daily copy goes is not decided; the rehearsal ran
on `b19682b1`, before the mends of the store.

## Where to look first

These are leads, not the boundary of the review.

1. **The steps, followed cold.** Read `deploy-steps.md` as someone who
   has only that page and a new machine. A step that needs something
   the page does not give; a command that differs from what the script
   or the log shows; a step whose failure would look like success; the
   order in which a mistake cannot be undone.
2. **The copy of the two depots** (`depots_copy.clj`): "the lanes'
   first, so that no copied act names a base point the copy lacks".
   - Is that order enough? Acts that arrive while the base's depot is
     being copied; a lane whose acts sit in more than one partition; a
     thing that is no act; an act that waits.
   - The restore: is anything stamped anew (the door's time, the base
     point, the act id), and is a lane's order kept? What does a
     restore run twice, or cut off half way, leave?
   - The report says a copy "comes back on any number of tasks". The
     number of tasks is fixed for a module's life: what does that claim
     rest on, and was it run?
   - What the copy does not hold: Auth, the tables, anything else a
     restored store needs.
3. **The memory.** 1,536 MB outside the heap for each worker, from a
   red at 500, a hang at 700 and a pass at 900. Is the margin argued or
   guessed? Does `bin/store-node` give the setting at the launch and at
   every update, and is there a road by which an update runs without
   it?
4. **`bin/store-node`.** Can any of its commands reach a folder it was
   not given, the July data under `/mnt/data/rama` first of all? What
   does it do when a step is cut off and run again?
5. **`second_run.clj` is new source of the store, on the deploy's
   branch.** The store's mend is being written on `path2/module` now.
   Does this file change anything a gate does, and will the two
   branches meet without a conflict?
6. **The claims against the logs.** Take the report's "At the top" and
   its table of steps, and find each number in a log. A claim with no
   log, a log that says something else, a comparison that could not
   have failed.
7. **The machine.** "4 cores, 16 GB, 100 GB of disk": Rama's peak was
   measured; Auth's and the runtime's share are estimates. Is the sum
   safe for a store that must not fall over during an update?

## What to give back

- Mark each finding `[run]`, with the command and what it printed, or
  `[read]`, with file and line. Keep any script you write.
- Change no file of the repository that exists. Never read
  `src/app/server/env.clj` or a `.env` file.
- Your last reply, and a copy of it at
  `/mnt/data/projects/research/softland/reviews/rd1/RD1-report.md`
  (in a cloud clone, where `R5/CLOUD.md` says):
  1. the verdict: deploy from these steps, deploy after named changes,
     or do not deploy from them;
  2. the findings, worst first, each with its mark, file and line, what
     goes wrong and how to see it;
  3. what held;
  4. the lines to add to `D2`'s prompt and to `deploy-steps.md`;
  5. what you ran, what you read, and what you did not check.

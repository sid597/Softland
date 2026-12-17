DRAFT of 16 December, written before sitting 3 and not started. Before it is used: fill each `[SID: …]`; append `drafts/LAST-SECTION.md`; add `D` to `R5/launch` with its worktree and the research folder; read it again against what H and the callers reported; move it out of `drafts/`.

Model opus, effort xhigh. Started by the launcher (`launch D`), which sends `Read and execute src/proposal/waist1-machine-2026-12-15/run-5/D-rehearsal.md`. Waits on: run 5's three parts and the callers' two done and read by a fresh session; Sid's merges.

# D · Rehearse the deploy and the first act, and keep nothing

## The goal

The first kept act cannot be undone: its form, its ids and the number
of tasks stay. Before Sid deploys, run the whole road once on a
cluster that is thrown away, so that he deploys from a list of steps
that each ran. Nothing is launched for real data, and nothing is kept.

Paths are from `/mnt/data/projects/Softland`; `R4` and `R5` are
`src/proposal/waist1-machine-2026-12-15/run-4` and `run-5`.

Work in this one session. Start no subagent.

## What Sid decided

- 32 tasks (16 December, sitting 3, C1), given as a setting of the
  launch. The memory outside the heap is set at the launch and again
  at every update (`R4/night/two-nodes.md`; `R5/later.md`, "Steps of
  a deploy").
- **B8 (Sid locked, 17 December):** `run end` also sends an
  end-permission act in the store for what was lent to that run (Law 25
  then cascades and ends anything the run sub-lent; detached long-lived
  work borrows from a long-lived permission, never from a temporary run).
- **First experiment topology & backups (Sid locked, 17 December):** 1
  node (1 copy, 32 tasks, free Rama license; replication factor scales
  later via `rama scaleExecutors` without rebuilding Act 1) + automated
  daily off-machine backups of Rama's data/depot directory, on a Linux
  VM (GCP Compute Engine if family-manager AI Ultra credits activate,
  else a Linux VPS).
- **Owner private key at deploy (Sid locked, 17 December):** active
  Ed25519 private key written only to a `root`-owned `chmod 600` path
  (or offline USB path via `--key-out`, never readable by `sid`-user
  agents, never in git, never in Softland, never in logs/CLI args),
  plus a spare key printed once for offline paper/USB backup; migrates
  to WebAuthn Passkeys after Act 1 (`R5/later.md`).

## What exists

- `fix/auth-and-deploy-readiness` (`fcffdef8`), not merged:
  `docs/deploy-readiness.md`, `bin/land deploy` (it says `--tasks 4`),
  `bin/softland-node`. It has never run on a conductor's cluster.
- `R4/builds/H-tasks.md` and `R4/night/two-nodes.md`: the number of
  tasks measured; `worker.max.direct.memory.size` has to be raised,
  with `--configOverrides`, at the launch and again at every update.
  The two-node probe on `path2/module-probes` shows a cluster brought
  up in containers on this machine.
- `R4/review-fix-branches.md`, "The key" and A-1: `SOFTLAND_EMAIL_KEY`
  is read from the environment only; nothing refuses a `serve` whose
  key differs from `setup`'s. Name the symbol, never its value.
- Rama 1.6.0: `/mnt/data/rama/rama-1.6.0.zip`. Work on a copy under
  `/mnt/data/projects/research/softland/deploy-rehearsal/`.
- `src/proposal/OPEN-FOR-SID.md`, B8.

## The work

1. Bring the deploy branch in line with `main` as merged, on a branch
   of your own (`path2/deploy`): his number of tasks in place of 4,
   the memory setting, the new act form, the base's first acts in
   `setup`.
2. On a throwaway cluster on this machine: deploy, `setup`, `serve`
   with a key made for the rehearsal, a first sign-in through the
   stand-in for Google, the base's first acts, her making act, one
   write, one read. Then a module update, a restart of the workers,
   and the same read.
3. A second run of the gates over the rehearsal's depots: the same
   tables.
4. Stop the cluster and every process you started, by its id.

## What done is

- `R5/deploy-steps.md`: the steps Sid runs for the real deploy, in
  order, each beside the command that ran in the rehearsal and what it
  printed; what only he can do (the Google client id and the HTTPS
  origin; setting the key; the push); what the rehearsal does not show
  (a second machine, real copies, a backup restored).
- Commits on `path2/deploy`, in its worktree. Nothing merged, nothing
  pushed, nothing deployed for real data.
- Your last reply: each step ran or not, and what stands between this
  and the real deploy, in at most ten lines.

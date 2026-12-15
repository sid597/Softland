After a compaction, read OPENER.md, then this file, then MORNING.md, and go on from there.

# Run 2 of the Waist 1 work: the state

Started 15 December 2026, from the prompt that Sid pasted (`OPENER.md`, word
for word). This file is the state. It is updated after each step and each
reply of a subagent. All files named without a folder are in this one,
`src/proposal/waist1-machine-2026-12-15/run-2/`.

## At the start

- Tree: clean apart from `proofs/Softland/M1/Scratch.lean` (untracked, not
  this run's). `main` at `d62c5b20`. `proofs/LAWS.md` last changed in
  `a1bb6a51`.
- No `check-*.md` from neon or carbon was on disk.
- agy smoke test: printed OK. It also printed a warning: `--mode auto` is
  not available on this machine (AppArmor restricts unprivileged user
  namespaces), and agy went on in its default mode. A second test in that
  mode wrote a file and ran `lake --version`, so the two briefs can run. No
  sandbox stands behind them: after each agy run, `git status` is read to
  see that it changed only its own files. The fix agy names needs `sudo` and
  is Sid's.

## The briefs, and what each waits for

| Brief | For | Waits for | Writes |
|---|---|---|---|
| `check-laws.md` | opus, xhigh | nothing | `check-laws-v3.md` |
| `gather-math.md` | opus, high | nothing | `math-sources.md` |
| `seeds.md` | fable, high | `math-sources.md` | `seeds-in-symbols.md` |
| `mend-core.md` | fable, xhigh | `mend-list.md` | `proofs/MACHINE.md`, `proofs/Machine/{Core,Statements,Pairs}.lean`, `../statements.md`, `mend-core-report.md` |
| `reprove.md` | opus, high | mend-core's reply | `proofs/Machine/Proofs/`, `reprove-report.md` |
| `reconcile.md` | fable, xhigh, rama skill | `mend-list.md` to start; `mend-core-report.md` before it ends | `reconcile-report.md`, `builds/A.md` to `H.md`, `shapes.md`, a paragraph at the top of `proofs/PATH2-BUILD-SPEC.md` |
| `gate-1.md` | fable, max | mend-core's reply | `proofs/Machine/{Laws,LawsDefs,LawsPairs}.lean`, a section of `../statements.md`, `gate-1-report.md` |
| `fusion.md` | carbon, through agy | mend-core's reply | `proofs/Fusion/`, `fusion-report.md` |
| `check.md` | neon, through agy | gate-1's reply | `check-neon.md` |
| `proofs.md` | opus, high | gate-1's reply and the reprove's reply | `proofs/Machine/Proofs/Laws/`, `proofs/Machine/Proofs/LawsCheck.lean`, `proofs-report-2.md` |
| `builds/B.md` to `F.md` | opus, high, one worktree each (`/mnt/data/projects/Softland-path2-<name>`) | reconcile's reply | branches `path2/stands`, `path2/voices`, `path2/line-editions`, `path2/read-cover-fence`, `path2/allowed-intents`; a report each on its branch, `builds/<letter>-report.md` |
| `builds/G.md` | opus, max, a worktree | the five builds, and the mended core committed on `main` | branch `path2/conformance`, the harness, its report |
| `builds/A.md`, `builds/H.md` | not run in this run | Sid: `shapes.md`, the number of tasks | — |

At most four run at a time.

## The order, and where it stands

| Step | What | State |
|---|---|---|
| 0 | the laws held against the record | **done**: 5 laws and 5 lines of K and L fail |
| 1 | every finding sorted: `sort.md`, `mend-list.md`, `reconcile-inputs.md`, `in-symbols-draft.md`, and `proofs/PASS-3.md` "After the third pass" | **done** |
| 2a | mend-core | **done**, committed in `74459f92`: 75 statements (43 stand, 13 restated, 19 new; 1 retired), 459 pair checks, `Table.v3`, MACHINE.md §18 |
| 2b | reprove | **done**: `lake build Machine` is green, 75 statements proved, 0 stuck or false; the main thread rebuilt it |
| 3 | the briefs: reconcile, gate-1, proofs, check, fusion; the seeds page | briefs **written** and committed (`f1e68273`); the seeds page **done** |
| 4 | the chain | **ended.** Reconcile, builds B to F, the harness G (red), gate 1, carbon's fusion, neon's check and the proof loop are all done. Nothing is running |

Committed so far: `3842678e` (steps 0 and 1).

## What ran

- **Step 0** (opus, xhigh). Report: `check-laws-v3.md`. Fails: law 21 (says
  less), 52 (says more), 55 (says less), 57 (says more), 58 (says more);
  section K's lines of 7 October and 2 December and its "(stated)" tag on
  law 21; two lines of section L. Also found: laws 36 and 56 clash; law 9's
  list is short. All of it is in `MORNING.md`. `LAWS.md` is unchanged.
- **The math sources** (opus, high). `math-sources.md`, 153 KB, copied word
  for word from the record with ids. Not found there: any proof of replay
  under interleavings or of non-escalation, any statement of carbon's
  fusion beyond a goal, a stated frame lemma.
- **Step 1** (main thread). Every finding a to n is placed in `sort.md`.
  New for Sid in `proofs/PASS-3.md`: P15, P16, L20 to L26.
- **Step 2a** started with `mend-list.md` complete and `check-laws-v3.md` on
  disk.
- **The seeds page** started beside it.
- **Reconcile** started while the mend still ran (see the choices below).
- **The seeds page** (fable, high) returned: `seeds-in-symbols.md`, 340
  lines against a brief that asked for about 300. 30 entries: 12 forming,
  18 seeds. Its own findings, marked as its own and not proved: no source
  defines the overlay used in the claim that picking a winner commutes with
  putting layers together, and the two sides of that dispute differ on
  whether an overlaid inherit carries the upper or the lower act's time.

- **Reconcile** (fable, xhigh) returned: `reconcile-report.md`,
  `shapes.md`, `builds/A.md` to `H.md`, a paragraph at the top of
  `proofs/PATH2-BUILD-SPEC.md`. Ready: B to F. G after them and after the
  mended core is on `main`. A and H wait for Sid. It did not hold its pages
  against `mend-core-report.md` (not on disk when it ended), only against
  `Core.lean` mid-mend; its report's last section says what to hold again.
  Brief F was re-scoped (the outbox is gone under law 15; F builds Allowed,
  the table of kinds and the intents fold). All of it is in `MORNING.md`.
- **Builds B, C, D** started, each from its brief, each making its own
  worktree.

- **Build D** (opus, high) returned: branch `path2/line-editions`, worktree
  `/mnt/data/projects/Softland-path2-line-editions`, code in `7e4859cb`,
  report in `02951cc2` (`builds/D-report.md` on that branch). 16 sentences
  pass; 28 copies with one rule taken out each failed its check. One
  missing shape (the record keeps no chain for an act) and two points
  where the Lean and the laws differ, in `MORNING.md`. The law-45 point was
  sent to mend-core, which was still running.
- **Build E** started in the slot D left.
- **Build B** (opus, high) returned: branch `path2/stands`, worktree
  `/mnt/data/projects/Softland-path2-stands`, code in `9c46e7d4`, report in
  `d7480be7` (`builds/B-report.md` on that branch). 14 sentences pass, 12
  shown red once, 10,000 generated histories. Two missing shapes (how a
  stored reaction is written as a party; a release names no target) and
  three places where the Lean and laws 24 and 45 differ, in `MORNING.md`.
  The three were sent to mend-core, which was still running.
- **Build F** started in the slot B left.
- **Build C** (opus, high) returned: branch `path2/voices`, worktree
  `/mnt/data/projects/Softland-path2-voices`, code in `56bede8d`, report in
  `097a5609` (`builds/C-report.md` on that branch). 14 sentences pass, each
  shown red; 37 copies with one rule taken out failed. Three missing
  shapes and one finding for Sid (a challenge sent with the timer off), in
  `MORNING.md`. Its slot stays empty: everything else waits for mend-core.
- **Build E** (opus, high) returned: branch `path2/read-cover-fence`,
  worktree `/mnt/data/projects/Softland-path2-read-cover-fence`, code in
  `0663b086`, report in `d640bed7` (`builds/E-report.md` on that branch).
  12 sentences pass, each shown red once. One missing shape and six points
  for Sid, in `MORNING.md`. Two of them (laws 36 and 40 against the Lean)
  were sent to mend-core.
- **Build F** (opus, high) returned: branch `path2/allowed-intents`,
  worktree `/mnt/data/projects/Softland-path2-allowed-intents`, code in
  `7937ab08`, report in `f0103f1f` (`builds/F-report.md` on that branch).
  17 sentences pass, 16 shown red. One missing shape and one finding for
  Sid (two workers on one intent), in `MORNING.md`.
- **All five builds are done.** Only mend-core is running. The harness G
  waits for the mended core to be committed on `main`.

- **Mend-core** (fable, xhigh) returned after 86 minutes: done. The main
  thread rebuilt its three files (green) and committed them with
  `MACHINE.md`, `statements.md` and its report in `74459f92`. Its report's
  section 5 holds twenty-two points; the ones that are law questions went
  into `proofs/PASS-3.md` (P17, L27 to L31) and the rest into `MORNING.md`.
  Section 6 answers the seven points the main thread passed on from builds
  B, D and E: three mended with pairs, four said and not mended.
- **Reconcile's last table, held against the mend's report** by the main
  thread, from the report's summary and sections 2, 5 and 6, not line by
  line against the core. The three late mends (a cause in another lane
  needs a release; a release is a person's to a stored reaction; nobody
  gives to herself) are what builds B and D already did from the laws. The
  harness was told of them. Nothing else in that table moved.
- **Started together,** four at a time: the reprove (opus, high), gate 1
  (fable, max), the harness G (opus, max), and carbon's fusion through agy
  in the background.

- **The reprove** (opus, high) returned after 20 minutes: green. All 75
  statements are proved, none stuck or false, on Lean's three axioms only.
  The main thread ran `lake build Machine` itself: "75 statements proved, 0
  stuck or false, of 75". Step 2 is complete. `Check.lean` now holds a
  stuck list (empty) and prints both counts. Three notes for Sid in
  `reprove-report.md`, section 5, are in `MORNING.md`.

- **The harness G** (opus, max) returned after 82 minutes: branch
  `path2/conformance`, worktree `/mnt/data/projects/Softland-path2-conformance`,
  harness in `6beb786e` and `ffa144b5`, report in `8d6fc5b2`
  (`builds/G-report.md` on that branch). Sentences 1, 2 and 10 pass; 3 to 9
  fail on real differences between the builds and the Lean. It fixed
  nothing. As the opener says for a loop that returns with a clash, the
  store branch stops here and it is all in `MORNING.md`. What no law
  decides went into `proofs/PASS-3.md` (P18, L32).

- **09:45 IST, Sid asked why the proof loop had not started.** It waited
  on gate 1's reply, and gate 1 (fable, max) had by then run five hours
  twenty minutes; from 05:48 to 09:44 only gate 1 and carbon ran, two slots
  stood empty, and the main thread did not look at them. Gate 1's three
  Lean files were on disk and built green (99 statements). So, without
  waiting for its reply:
  - gate 1 was told to stop: no more mutant runs, no more changes to its
    Lean files, write the report and reply;
  - neon's check was started through agy (log `agy-neon.log`);
  - the proof loop was started as two sessions (opus, high) over two
    halves of `Laws.lean`: sections A to D (proof files `AD*.lean`, report
    `proofs-report-2-AD.md`) and E to the end (`EZ*.lean`,
    `proofs-report-2-EZ.md`), both under `proofs/Machine/Proofs/Laws/`.
    Neither writes `LawsCheck.lean` or touches `proofs/Machine.lean`.
  - For the minutes until gate 1 replies, five sessions run and not four.

- **Gate 1** (fable, max) replied after five hours thirty-one minutes:
  99 statements in `proofs/Machine/Laws.lean`, 446 `#guard` checks in
  `LawsPairs.lean`, 30 pending, 95 pairs shown to bite by 124 breaks of the
  core in a copy outside the repository. Three statements are false of the
  core (laws 19, 23, 43/44); the two proof sessions were told which. Two
  more clashes and nine questions, in `MORNING.md`. Its scratch is at
  `/mnt/data/projects/research/softland/waist1-gate-1-2026-12-15/`.
  Four sessions run now: carbon, neon, and the two halves of the proof
  loop.

- **Carbon's fusion** exited at 10:16 after 5 h 50 min, exit code 0.
  `git status` showed only its own files changed (`proofs/Fusion.lean`,
  `proofs/Fusion/`, `fusion-report.md`, its log). The main thread ran
  `lake build Fusion` (green) and `#print axioms` on seven main theorems
  (Lean's three only), then committed. No open goals. Its findings are in
  `MORNING.md`; the one for the laws page is L33 of `proofs/PASS-3.md`.

- **The proof loop, sections A to D** (opus, high) replied after 27
  minutes: 48 statements, 45 proved, 0 stuck, 3 false, each false one with
  a checked theorem `Machine.Proofs.Laws.<name>_false`. Seven files
  `AD*.lean` under `proofs/Machine/Proofs/Laws/`, each built on its own;
  report `proofs-report-2-AD.md`. Two of the false ones are gate 1's
  (laws 19, 23). The third is new: `aSecondRunGivesTheSameTables`, where
  the prover holds the statement at fault and not the law. Committed; the
  check over both halves comes when the other half replies.

- **Neon's check** exited at 10:20 after 30 minutes, exit code 0.
  `git status` showed only `check-neon.md` and its log. 138 statements
  tried, 95 reported broken; six false of the core with Lean that checks,
  three of them new (`nonInterference`, `aSecondRunGivesTheSameTables`,
  `bytesAndAVaultEntryAreErasedByTheirPersonOrByT`). The proof session on
  E to the end was told of the two in its half. The main thread did not
  check neon's claims one by one. In `MORNING.md`, at the top.

- **The proof loop, section E to the end** (opus, high) replied after 31
  minutes: 51 statements, 48 proved, 0 stuck, 3 false. Thirteen files
  `EZ*.lean`; report `proofs-report-2-EZ.md`. It found both of neon's new
  breaks in its half before it was told, and proved neither statement.
- **The check over both halves** was written by the main thread, not by a
  proof session: `proofs/Machine/Proofs/LawsCheck.lean`, the pattern of
  `Check.lean` with the six false statements listed, and three import lines
  in `proofs/Machine.lean`. Resuming a session for fifty lines would have
  cost its whole context again. `lake build Machine`: green, "75
  statements proved, 0 stuck or false, of 75" and "93 statements of the
  laws proved, 6 stuck or false, of 99".

## How the run ended (15 December, about 10:25 IST)

Nothing is running. Everything is committed on `main`, files by name, and
nothing is pushed or merged.

- **Ran:** every brief in the table above but `builds/A.md` and
  `builds/H.md`, which wait for Sid.
- **Ran through agy:** carbon's fusion (5 h 50 min) and neon's check (30
  min), both in agy's default mode, since `--mode auto` is not available on
  this machine. Each changed only its own files.
- **Stopped by its own result:** the store branch, at the harness, which is
  red.
- **What cost time:** gate 1 ran five and a half hours. About three and a
  half of them were three shell commands in a scratch folder outside the
  repository, each waiting on an approval; and from 05:48 to 09:44 the main
  thread did not look at it while two slots stood empty. A brief should not
  send a session outside the repository, and a long session needs a time
  after which the main thread looks.
- **Branches and worktrees this run made, all local:** `path2/stands`,
  `path2/voices`, `path2/line-editions`, `path2/read-cover-fence`,
  `path2/allowed-intents`, `path2/conformance`, each at
  `/mnt/data/projects/Softland-path2-<last word>`.
- **Scratch outside the repository:**
  `/mnt/data/projects/research/softland/waist1-gate-1-2026-12-15/` (gate
  1's checker and broken copies) and `/tmp/check-neon/` (neon's files; lost
  at a restart, and copied whole into `check-neon.md`, section 5).

How the run was run, with each session's tokens and what to change, is
[workflow.md](workflow.md), written at Sid's word after it ended.

## What comes next, none of it started

1. Sid reads `MORNING.md`.
2. A mend of the core for the laws it breaks (19, 23, 43/44, the leak
   across a part) and of the statements against `check-neon.md`, then the
   proofs again.
3. P18 (what an act stands on), then a mend of builds B to F against the
   harness's list.
4. Briefs A and H, after `shapes.md`.

## Choices of this session that the opener did not make

- The new statements of gate 1 go in files of their own
  (`proofs/Machine/Laws.lean` and beside it), with a check of their own, so
  that the 57 statements stay green whatever gate 1 adds. Gate 1 then needs
  only the mended core and runs beside the reprove.
- Carbon's fusion waits for the mended core, not only for its brief: it is
  stated against `Core.lean`. It has a Lake library of its own, `Fusion`,
  which this session added to `proofs/lakefile.toml` with an empty root.
- Reconcile was started before mend-core replied, to give the builds the
  night. It takes the machine from `mend-list.md`, and holds its shapes
  against `mend-core-report.md` and the mended page before it ends.
- The seeds page is written by a subagent from a brief (`seeds.md`), so
  that the 153 KB of sources stay out of the main thread.
- A subagent neither stages nor commits. The main thread commits, files by
  name. The builders of step 4 commit in their own worktrees, on their own
  branches.
- Reconcile writes the briefs A to H as files under `builds/`. A and H are
  written and not run: the act's stored form and the number of tasks are
  Sid's.

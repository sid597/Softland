# Stage 2: mend one build against the harness (opus, high)

Read `R3/briefs/COMMON.md` first. Your build (B, C, D, E or F), its
worktree and its branch are named in the sentence that started you.

| Build | Worktree | Branch | `G-report.md` lines |
|---|---|---|---|
| B | `/mnt/data/projects/Softland-path2-stands` | `path2/stands` | 267-373 |
| C | `/mnt/data/projects/Softland-path2-voices` | `path2/voices` | 374-441 |
| D | `/mnt/data/projects/Softland-path2-line-editions` | `path2/line-editions` | 442-480 |
| E | `/mnt/data/projects/Softland-path2-read-cover-fence` | `path2/read-cover-fence` | 481-510 |
| F | `/mnt/data/projects/Softland-path2-allowed-intents` | `path2/allowed-intents` | 511-569 |

You work only in your own worktree: every command starts with
`cd <your worktree> &&`, since the shell goes back to the main tree after
each command, and you write nowhere else. You read the main tree.

## Goal

The machine, frozen in Lean, is the reference. Mend each difference between
your build and the machine where the law backs the machine, until your own
sentence of the harness is green.

## What exists

- Your section of `G-report.md` (lines above), read on the conformance
  branch: `git -C /mnt/data/projects/Softland-path2-conformance show
  HEAD:src/proposal/waist1-machine-2026-12-15/run-2/builds/G-report.md`.
  Each difference by cause, with its smallest case and the side the law
  backs.
- `R3/harness.md` (main tree): the one command that runs your sentence
  from your worktree, and your differences on the frozen core.
- `R3/faults.md` (main tree), your heading "Build X", and the "Not said"
  rows that `R3/guards-report.md` gives to your build.
- The laws: `proofs/LAWS.md` (main tree) at its fourth pass. Law 59
  answers P18 (Sid's Q1): an act names the ids it stands on, and a verdict
  reads only those. B and C mend the differences of that cause to it.
- The frozen core: the commit at the top of `R3/START.md`;
  `R3/mend-report.md` says what changed in it.

## The work

Mend the build's code on your branch. Run the harness command for your
build; mend; run again. A difference that waits on a question no answer has
reached is left as it is and listed apart. A difference where you hold the
law backs the build, not the machine, is left and listed with the law's
words. Commit in your worktree, files by name, no attribution line. No
`git merge`, no push.

## The judge

Your own sentence of the harness, by the command in `R3/harness.md`:
green, apart from the differences you list as waiting on a question or
backed by the law against the machine.

## Files you may write

Files of your build in your worktree, and its report
`src/proposal/waist1-machine-2026-12-15/run-3/builds/X-report.md` in your
worktree, on your branch.

## Done

`X-report.md` (at most 40 lines): the sentence's result before and after,
each cause mended and how, each difference left and why (question, or the
law against the machine), the commits.

## Budget

20 minutes, 30 tool rounds.

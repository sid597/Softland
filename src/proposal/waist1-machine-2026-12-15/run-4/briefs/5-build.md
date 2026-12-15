# Stage 5: mend one build to the machine (opus, high; 30 minutes, 40 tool rounds)

Read `R4/briefs/COMMON.md` first. Your build's letter, and one of the two
lines below, are in the sentence that started you.

| Build | Worktree | Branch |
|---|---|---|
| B | `/mnt/data/projects/Softland-path2-stands` | `path2/stands` |
| C | `/mnt/data/projects/Softland-path2-voices` | `path2/voices` |
| D | `/mnt/data/projects/Softland-path2-line-editions` | `path2/line-editions` |
| E | `/mnt/data/projects/Softland-path2-read-cover-fence` | `path2/read-cover-fence` |
| F | `/mnt/data/projects/Softland-path2-allowed-intents` | `path2/allowed-intents` |

- **"Now. Only: <ledger ids>."** Before the freeze, on edition 2's harness:
  make only the rows named (for F, K218: a limit counts items started).
  First look at your branch's log: if another session has made it, say so
  and do not make it again.
- **"After the freeze."** The harness is on the frozen core
  (`R4/harness.md`); mend your build to it.

You work only in your own worktree: every command starts with
`cd <your worktree> &&`, since the shell goes back to the main tree after
each command, and you write nowhere else. You read the main tree.

## Goal

The machine, frozen in Lean, is the reference. Mend each difference between
your build and the machine where the law backs the machine, until your own
sentence of the harness is green.

## What exists

- **Your list:** `R4/builds-lists.md` (main tree), your heading. Every row
  on it binds you, whatever its mark (rule 8): a fault to mend, a default
  to take, a point to leave as it is, a change of the core to follow. Each
  names its line in `R3/ledger.md`.
- `R4/harness.md` (main tree): the one command that runs your sentence from
  your worktree (`proofs/compare/run build <X> <worktree>`, in the
  conformance worktree), and your differences on the frozen core, those on
  cases with agents, draft lanes or narrowings counted on their own.
- `R4/mend-report.md` (main tree): what changed in the core, cause by
  cause. The laws: `proofs/LAWS.md` at its fifth pass.
- Your report of run 3, on your branch:
  `src/proposal/waist1-machine-2026-12-15/run-3/builds/<X>-report.md`.

## The work

Run your sentence; mend your build's code; run again. A difference is
never left as "waiting on a question" when a row of your list settles it:
take the row. A difference no row settles, where you hold the law backs the
build and not the machine, is left and listed with the law's words: the
runner takes it to the ledger. Commit in your worktree, files by name, as
`COMMON.md` says (rule 14). No `git merge`, no push.

## The judge

Your own sentence of the harness, by the command in `R4/harness.md`, run by
you: green, apart from the differences you list with the law's words.

## Files you may write

Files of your build in your worktree, and its report
`src/proposal/waist1-machine-2026-12-15/run-4/build-reports/<X>-report.md`
in your worktree, on your branch (not `run-4/builds/`, which is the store
track's on `main`).

## Done

`<X>-report.md` (at most 40 lines): the sentence's result before and
after, those on the new cases counted apart; each row of your list: done,
already so, or not, and why; each cause mended and how; each difference
left, with the law's words; the commits.

## Recorded

Rule 8: every row of your list, with what became of it.

## Reply

At most ten lines: the sentence before and after, rows done of your list's
count, differences left, the commits, `git status` of your worktree.

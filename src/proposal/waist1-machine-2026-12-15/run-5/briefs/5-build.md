# Stage 5: one round of one build against the machine (opus, high; 30 minutes, 50 tool rounds)

Read `R5/briefs/COMMON.md` first. The sentence that started you gives
your build's letter, your round (1 or 2), and the worktree and branch the
runner made for this round.

| Build | Branch of run 4 | Worktree of run 4 |
|---|---|---|
| B | `path2/stands` | `/mnt/data/projects/Softland-path2-stands` |
| C | `path2/voices` | `/mnt/data/projects/Softland-path2-voices` |
| D | `path2/line-editions` | `/mnt/data/projects/Softland-path2-line-editions` |
| E | `path2/read-cover-fence` | `/mnt/data/projects/Softland-path2-read-cover-fence` |
| F | `path2/allowed-intents` | `/mnt/data/projects/Softland-path2-allowed-intents` |

A round of a build is made on its own branch in its own worktree. If the
sentence that started you names another, that one stands. You work only
there: every command starts with `cd <your worktree> &&`, since the shell
goes back to the main tree after each command, and you write nowhere
else. You read the main tree.

## Goal

The machine, frozen in Lean (edition 4), is the reference, under the
table the statements are proved of (change 7). Mend each difference
between your build and the machine where the law backs the machine, until
your own sentence of the harness is green. **Each build has two rounds
(change 4).** In round 2 you take what round 1 left. What a third round
would mend is a line in your report under "For a third round", with the
law's words and the smallest case: it is not a round.

## What exists

- **Your list:** `R5/builds-lists.md` (main tree), your heading. Every row
  on it binds you, whatever its mark (rule 8): a fault to mend, a default
  to take, a point to leave as it is, a change of the core to follow. Each
  names its line in `R3/ledger.md` or its file.
- `R5/harness.md` and `R5/harness-table.md` (main tree): the one command
  that runs your sentence from your worktree (`proofs/compare/run build
  <X> <worktree>`, run in the conformance worktree), your differences on
  the frozen core under `.v5` and `.v3`, and those on new kinds of case
  (the base's first acts, agents, draft lanes, narrowings) counted on
  their own.
- `R5/mend-report.md` (main tree): what changed in the core, cause by
  cause, and the base's first acts as the core judges them. The laws:
  `proofs/LAWS.md` at its sixth pass.
- Your report of run 4, on your branch:
  `src/proposal/waist1-machine-2026-12-15/run-4/build-reports/<X>-report.md`;
  in round 2, your round 1 report.

## The work

Run your sentence; mend your build's code; run again. A difference is
never left as "waiting on a question" when a row of your list settles it:
take the row. A difference no row settles, where you hold the law backs
the build and not the machine, is left and listed with the law's words:
the runner takes it to the ledger. A difference you hold to be the
harness's is shown on its smallest case and sent in your report, not
mended in the harness. Commit in your worktree, files by name, as
`COMMON.md` says (rule 14). No `git merge`, no push.

## The judge

Your own sentence of the harness, by the command in `R5/harness.md`, run
by you: green under the table the statements are proved of, apart from
the differences you list with the law's words.

## Files you may write

Files of your build in your worktree, and its report
`src/proposal/waist1-machine-2026-12-15/run-5/build-reports/<X>-round<N>.md`
in your worktree, on your branch.

## Done

`<X>-round<N>.md` (at most 40 lines): the sentence's result before and
after, under `.v5` and `.v3`, those on the new kinds counted apart; each
row of your list: done, already so, or not, and why; each cause mended and
how; each difference left, with the law's words; the harness's, with the
smallest case; "For a third round"; the commits.

## Recorded

Rule 8: every row of your list, with what became of it. Change 4: this
round's number, and what is left for a third.

## Reply

At most ten lines: the round, the sentence before and after, rows done of
your list's count, differences left, the harness's, the commits,
`git status` of your worktree.

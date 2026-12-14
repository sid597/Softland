After a compaction, read OPENER.md, then this file, then MORNING.md, and go on from there.

# Run 2 of the Waist 1 work: the state

Started 15 December 2026, from the prompt that Sid pasted (`OPENER.md`, word
for word). This file is the state. It is updated after each step and each
reply of a subagent.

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

## The order

| Step | What | Who | Waits for | State |
|---|---|---|---|---|
| 0 | `check-laws.md` → `check-laws-v3.md` | subagent, opus xhigh | nothing | **done**: 5 laws and 5 lines of K and L fail |
| — | `gather-math.md` → `math-sources.md` (the source passages for finding m) | subagent, opus high | nothing | **done**: all 8 items found, 174 passages |
| 1 | sort findings a to n → `sort.md`, `mend-list.md`, `reconcile-inputs.md`, `in-symbols-draft.md`, and `proofs/PASS-3.md` "After the third pass" | main thread | nothing | **done** |
| 2a | `mend-core.md` → MACHINE.md, Core/Statements/Pairs.lean, statements.md, `mend-core-report.md` | subagent, fable xhigh | step 1 | **running** |
| 2b | `reprove.md` → `lake build Machine` green, `reprove-report.md` | subagent, opus high | 2a | not started |
| 3 | the briefs: reconcile, gate-1, proofs, check, fusion, seeds-in-symbols | main thread | steps 0 and 1 | in hand |
| 4 | the chain | subagents and agy | step 3, and 2a | not started |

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

## Choices of this session that the opener did not make

- The new statements of gate 1 go in files of their own
  (`proofs/Machine/Laws.lean` and beside it), with a check of their own, so
  that the 57 statements stay green whatever gate 1 adds. Gate 1 then needs
  only the mended core and can run beside the reprove.
- Carbon's fusion waits for the mended core, not only for its brief: it is
  stated against `Core.lean`.
- A subagent neither stages nor commits. The main thread commits, files by
  name.

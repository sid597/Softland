Model opus, effort high. Start it with its launcher: `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-5/launch V` (`launch V --print` shows the command and starts nothing). The launcher starts Claude Code in auto mode, with build C's worktree and the conformance worktree among its working directories and with settings for this session alone that refuse a question nobody answers (`denyInsteadOfPrompting`), and sends the line `Read and execute src/proposal/waist1-machine-2026-12-15/run-5/V-voices-two-checks.md`. It waits on nothing. It runs beside A2.

# V · Build C: an "I am here" and a challenge stand on an ownership

## The goal

The harness holds the store's pieces against the Lean machine. After
the night of 16 December one history is left that differs in the whole
step (h326, and its twin n326), and its cause is build C. An "I am
here" from a person who holds a seat, sent standing on nothing, is
taken by C and refused by the machine: the machine reads her standing
only from the ids the act names (law 59), and C reads her seat in the
owner state. C's check of a challenge is written the same way; no run
has shown it. Mend both, so that the whole step differs nowhere.

Paths are from `/mnt/data/projects/Softland`; `R4` and `R5` are
`src/proposal/waist1-machine-2026-12-15/run-4` and `run-5`.

Work in this one session. Start no subagent.

## What exists

- The finding: `R4/night/sign-in.md`, "What is left, by Round 3's
  causes", (b). Its trace is `proofs/.lake/scratch/n2/h326.clj` and
  `h326-out.txt`, in the conformance worktree.
- Build C: the worktree `/mnt/data/projects/Softland-path2-voices`,
  branch `path2/voices` at `e4b58322`.
  `src-store/softland/store/gate/silence.clj`: `challenge-checks` and
  `here-checks`, each with `:not-an-owner` read from `seat-of-person`.
  Its proof: `test-store/softland/store/voices_proof.clj`. Its reports:
  `R4/build-reports/C-report.md` on that branch.
- The machine's rule, frozen at `af839ec6` (read it, change nothing):
  in `proofs/Machine/Core.lean`, `.here` is started by `herself` and a
  challenge by `oneOwner`, and both are `ownsNow`: the act stands on an
  ownership she holds.
- The harness: the worktree
  `/mnt/data/projects/Softland-path2-conformance`, branch
  `path2/conformance` at `66888705`. `R4/harness.md`, "The command for
  a builder": `proofs/compare/run build C <C's worktree>`. The whole
  run: `proofs/compare/run conform 20261215`, kept in
  `proofs/compare/conform-run.txt`. `proofs/compare/builds.edn` names
  the commit of each build that the whole run reads.

## The work

1. Before any change, run the builder's command for C and the whole
   run, and check that they print what `R4/night/sign-in.md` says
   (sentence 4 passes; sentence 9 differs on 1 of 906 and 1 of 255). If
   they do not, stop and say so.
2. Red first: a sentence in C's proof for each of the two checks, seen
   to fail. For the challenge, write the history that shows it.
3. The mend, in C's files: each check reads an ownership she holds
   among the ids the act stands on.
4. Find why sentence 4's 10,000 cases of C did not show this. If the
   cause is the harness's generator, it is a line on your page, not a
   change to the generator.
5. Point `builds.edn` at C's new commit and run the whole run again.

## What done is

- Commits on `path2/voices`, in its worktree. C's proof passes, with
  the two new sentences, each shown red once.
- One commit on `path2/conformance`, of `proofs/compare/builds.edn`
  and the kept run and of nothing else.
- `R5/V-report.md`, committed on `main` by its path: the counts before
  and after, each beside its command and the file that shows it; the
  challenge's history; why sentence 4 missed it; what was checked and
  what was assumed. If the mend makes another history differ, say
  which and stop there.
- Your last reply: sentence 9's count before and after, and the
  commits, in at most ten lines.

## What not to touch

- `proofs/Machine/` and `proofs/LAWS.md`. The harness's source and its
  generator. The branches and worktrees of builds A, B, D, E and F.
- `NOW.md`, `R3/ROADMAP.md`, the other files under `R4/` and `R5/`.
- Other sessions commit on `main` while you work. Before your commit
  there read `git log --oneline -3` and `git status --short`, and put
  your path in the commit itself: `git add -- <path> && git commit -m
  "…" -- <path>`. No push, no merge, no attribution line of any kind.
- No `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`, `git
  reset`, `git clean`, `git branch -d` or `-D`, `git stash drop` or
  `clear`. Sid's settings ask about each, and this session refuses what
  they would ask, so such a command stops your step. A scratch file is
  left or written over. Nothing you want kept goes under `/tmp`.
- The shell is zsh: an unquoted variable is not split into words. Edit
  no source while a run of the harness still has a step to start. Never
  open a file under a `runs/` folder whose name begins `raw-`. Never
  read `src/app/server/env.clj` or a `.env` file; name an environment
  symbol, never its value.

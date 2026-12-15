# Rules for every worker of run 4

Read this before your brief. Paths are from `/mnt/data/projects/Softland`.
`R3` is `src/proposal/waist1-machine-2026-12-15/run-3`, `R4` is
`src/proposal/waist1-machine-2026-12-15/run-4`. The spec of the run is
`R4/OPENER.md`; your brief says what of it you need.

**Three commits.** Edition 2 of the core: `d7a609cc`. The start of run 4:
`d790c4b7`. The frozen core of run 4 (edition 3): the commit on the line
"Frozen core:" at the top of `R4/START.md`. Read it there; no brief holds it.

## What you never do (rule 11)

Nothing is written outside the repository or a build's own worktree. No
worker runs `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`,
`git reset`, `git clean`, `git push`, `git merge`, `git branch -d` or `-D`,
`git stash drop` or `clear`. A scratch file is left or written over.
Scratch Lean goes under `proofs/.lake/scratch/`. A command that has not
returned after ten minutes is taken as blocked: say so in your reply and go
on. Each of these commands is refused in this run without a question, and
your work stops on it.

- Write a file with the Write or Edit tool, never through a shell heredoc.
  Write only the files your brief lists.
- **A worker in the main tree neither stages nor commits.** The runner
  commits. A builder commits only in its own worktree, and so (rule 14):
  read `git log --oneline -3` first, then
  `git add -- <paths> && git commit -m "…" -- <paths>`, the paths named in
  the commit itself. Never `git add -A`, never a bare `git commit`, no
  attribution line, no `git merge` between branches, no push.
- Never read `src/app/server/env.clj` or a `.env` file.
- Do not touch `proofs/LAWS.md`, `proofs/PASS-3.md`, `proofs/Fusion/`,
  older trees under `proofs/` that your brief does not name, or the
  branches `fix/auth-before-first-act`, `fix/auth-and-deploy-readiness`,
  `fix/store-confirmed-bugs`.

**The store's track** runs beside this run, in other sessions. These paths
are theirs: anything under `src-store/` on `main`; `R4/track-s/`,
`R4/shapes.md`, `R4/builds/`, `R4/H-design.md`,
`R4/review-fix-branches.md`; the branches `path2/act-door` and
`path2/module-probes` and their worktrees. If one shows in `git status`, it
is not your breach: leave it, never stage it, and read it only where your
brief says so.

## After the freeze

Nobody changes `proofs/Machine/Core.lean`, `LawsDefs.lean`, `Reached.lean`
or `Edition3Pairs.lean` (rule 2). A change the core still needs is a line
in `R4/next-edition.md`, and is not made. Many workers add lines, so:
Read the file's last lines, then append with the Edit tool (old text: the
file's last line; new text: that line and yours below it). If the Edit
fails because the file changed, read again and retry. One line each, in
this form:

`- <your label> · <section or stage> · law N · <cause: the map's id, or new> · <what is wrong, in one sentence, with the Lean name or the smallest history> · in the readers' diff: yes/no · one person and her agents reach it: yes/no/not checked`

"In the readers' diff" is yes when the definition at fault is one the
stage 1 mend changed (`git diff d7a609cc <frozen> -- proofs/Machine/Core.lean proofs/Machine/LawsDefs.lean`
shows it). These two tags are what the run records under rule 3.

## What every breaker and prover is given (rule 6)

What is known goes to every breaker and prover. `R4/cause-map.md` and
LawsCheck's list (`proofs/Machine/Proofs/LawsCheck.lean`, and its report)
are inputs to each: a break whose cause is on the map is already settled
and is not a break. Neon gets both.

## How a break is counted (rule 7)

Breaks are counted in two kinds. **"The statement is weak"**: it says less
than its law, is empty, or is off its law. **"The core is wrong"**: the
statement says what the law says and the core breaks it. A breaker reads
only statements whose text changed in this run or that are new. Its effort
is not lowered to save tokens: the breaker is the only check that a
statement says what its law says. Recorded: both counts, for fable and for
neon, each with how many were checked in Lean.

A claim is **checked in Lean** only when a scratch file shows it, run with
`lake env lean`; otherwise it is **worked by hand**, with its steps.

## What reaches Sid (rule 13)

A claim reaches Sid's page only beside what shows it: the output of a
command the runner ran, or a ledger row. Run 3's page said two sets of
differences waited on him; the ledger had settled both. So in your report,
say for each claim what shows it (a command and its output, a file and
line, a ledger id), or that you assumed it.

## The tools

- The shell is zsh: an unquoted `$var` is not split into words. A loop
  that needs splitting runs as `bash -c '...'`.
- Lean, from `proofs/`: `timeout 900 lake build <Module>` for a module;
  `lake env lean <file>` for one file against the built library, nothing
  written. Write a whole file, then build it; do not edit and build line by
  line. No `sorry`, no `native_decide`, no new `axiom` in anything kept.
- `R4/core-digest.md`: every definition of `Core.lean` and `LawsDefs.lean`
  with its line (the runner writes it again at the freeze). Read `Core.lean`
  only in the windows you need.
- **Budget:** your brief gives minutes and tool rounds. When either is
  spent, stop and reply with what you have.
- **Your reply** is at most ten lines, unless your brief gives a schema:
  what you wrote, what the judge said, what is left. The detail goes in the
  file your brief names.

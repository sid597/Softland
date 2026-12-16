# Rules for every worker of run 5

Read this before your brief. Paths are from `/mnt/data/projects/Softland`.
`R3`, `R4`, `R5` are `src/proposal/waist1-machine-2026-12-15/run-3`,
`run-4`, `run-5`. The spec of the run is `R5/M-edition-4.md`, read with
`R4/OPENER.md` (run 4's spec, which holds with `R5` for `R4`, edition 4 for
edition 3, `Edition4Pairs.lean` for `Edition3Pairs.lean`, `af839ec6` for
`d7a609cc`). Your brief says what of them you need.

**Three commits.** Edition 3 of the core, frozen by run 4: `af839ec6`. The
start of run 5: `10603f31`. The frozen core of run 5 (edition 4): the id on
the first line of `R5/START.md`, written `Frozen: <id>`. Read it there; no
brief holds it. Before that line exists, the core is not frozen.

## What you never do (rule 11)

Nothing is written outside the repository or a build's own worktree. No
worker runs `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`,
`git reset`, `git clean`, `git push`, `git merge`, `git branch -d` or `-D`,
`git stash drop` or `clear`. Each is refused in this run without a
question, and your step stops on it. A scratch file is left or written
over. Scratch Lean goes under `proofs/.lake/scratch/<your step>/`. Nothing
goes under `/tmp`, nor a session's scratchpad. A command that has not
returned after ten minutes is taken as blocked: say so and go on.

- Write a file with the Write or Edit tool, never through a shell heredoc,
  `sed -i`, `printf >` or a python one-liner. Write only the files your
  brief lists. (Run 4's workers broke this nine times.)
- **A worker in the main tree neither stages nor commits.** The runner
  commits. A builder commits only in its own worktree, and so (rule 14):
  read `git log --oneline -3` first, then
  `git add -- <paths> && git commit -m "…" -- <paths>`, the paths named in
  the commit itself. Never `git add -A`, never a bare `git commit`, no
  attribution line of any kind, no `git merge` between branches, no push.
- Never read `src/app/server/env.clj` or a `.env` file; name an environment
  symbol, never its value.
- Never open a file under a `runs/` folder whose name begins `raw-`. A
  proof that needs a cluster runs behind the one lock, with `flock`:
  `src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`.

## What not to touch

- The store sessions' branches `path2/act-door`, `path2/module`,
  `path2/callers` and `path2/store`, and their worktrees. Read
  `path2/act-door` only with `git show path2/act-door:<path>` from the main
  tree. The builds B to F are touched only in their two rounds, each in its
  own worktree.
- `proofs/LAWS.md` and `proofs/PASS-3.md`: no session writes a law or
  answers a question. No "Decisions of …" section of `src-store/README.md`.
  `proofs/Fusion/`; the older trees under `proofs/` your brief does not
  name; the branches `fix/auth-before-first-act`,
  `fix/auth-and-deploy-readiness`, `fix/store-confirmed-bugs`.
- Other sessions' files. These paths are theirs, and in `git status` they
  are not your breach: leave them, never stage them, read them only where
  your brief says: anything under `src-store/`; `R4/track-s/`,
  `R4/shapes.md`, `R4/builds/`, `R4/H-design.md`,
  `R4/review-fix-branches.md`; `R5/A2-*`, `R5/S-*`, `R5/C-*`,
  `R5/H-design-note.md`; `proofs/All.lean`,
  `proofs/Softland/M1/Scratch.lean`,
  `src/proposal/waist1-laws-graph-2026-12-16/`. A change another
  session's file needs is reported, not made.

## After the freeze

Nobody changes `proofs/Machine/Core.lean`, `LawsDefs.lean`,
`Reached.lean`, `Contract.lean`, `NextAct.lean` or `Edition4Pairs.lean`
(rule 2). A change still needed is a line in `R5/next-edition.md`, and is
not made. Many workers add lines, so: read the file's last lines, then
append with the Edit tool (old text: the file's last line; new text: that
line and yours below it). If the Edit fails because the file changed, read
again and retry. One line each, in this form:

`- <your label> · <section or stage> · law N · <cause: the map's id, or new> · <what is wrong, in one sentence, with the Lean name or the smallest history> · in the readers' diff: yes/no · one person and her agents reach it: yes/no/not checked · wrongly takes an act or touches a stored form: yes/no`

"In the readers' diff" is yes when the definition at fault is one the
stage 1 mend changed (`git diff af839ec6 <frozen> -- proofs/Machine/Core.lean proofs/Machine/LawsDefs.lean`
shows it). The last two tags are the cut of 16 December (`R3/ROADMAP.md`):
a fault holds act 1 only if one person and her agents reach it and it
wrongly takes an act or touches a stored form. These tags are what the
run records under rule 3 and what Sid's page sorts by.

## A proof that ran out of memory or time (change 6)

A proof that died by evaluation (`decide +kernel`, `native_decide`, a
`#eval` of a long history, exit 137, the kernel's deadline) is not tried
the same way again, by you or by a later tier. It goes through the
contract (`proofs/Machine/Contract.lean`) or an invariant of
`Reached.lean`, or it is listed with what it needs (the lemma, the
invariant, the bound). Run 4 lost eleven of the older proofs and one
`_false` theorem this way. A run of Lean that passes 30 GB or ten minutes
is stopped and counted as this.

## What every breaker and prover is given (rule 6)

What is known goes to every breaker and prover. `R5/cause-map.md`,
`R5/next-edition.md` and LawsCheck's list
(`proofs/Machine/Proofs/LawsCheck.lean`, and its report) are inputs to
each: a break whose cause is on them is already settled and is not a
break. Neon gets them too.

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
command the runner ran, or a ledger row. So in your report, say for each
claim what shows it (a command and its output, a file and line, a ledger
id), or that you assumed it.

## The tools

- The shell is zsh: an unquoted `$var` is not split into words. A loop
  that needs splitting runs as `bash -c '...'`.
- Lean, from `proofs/`: `timeout 900 lake build <Module>` for a module;
  `lake env lean <file>` for one file against the built library, nothing
  written. Write a whole file, then build it; do not edit and build line
  by line. No `sorry`, no `native_decide`, no new `axiom` in anything kept.
- `R5/core-digest.md`: every definition of `Core.lean` and `LawsDefs.lean`
  with its line (of edition 3 until the freeze; the runner writes it again
  then). Read `Core.lean` only in the windows you need.
- Ledger rows: `R3/ledger.md`, row K*n* at line 41 + *n* (K001 to K350);
  "Run 4's rows" from line 412.
- Run 5's proofs go in `proofs/Machine/Proofs/Ed4/`, namespace
  `Machine.Proofs.Ed4.<…>`. Run 4's, under `Proofs/Ed3/`, are copied from,
  never changed.
- **Budget:** your brief gives minutes and tool rounds. When either is
  spent, stop and reply with what you have.
- **Your reply** is at most ten lines, unless your brief gives a schema:
  what you wrote, what the judge said, what is left. The detail goes in
  the file your brief names.

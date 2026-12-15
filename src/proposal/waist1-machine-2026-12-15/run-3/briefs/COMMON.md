# Rules for every worker of run 3

Read this before your brief. Paths are from `/mnt/data/projects/Softland`.
`R2` is `src/proposal/waist1-machine-2026-12-15/run-2`, `R3` is
`src/proposal/waist1-machine-2026-12-15/run-3`.

- **Never run** `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`,
  `git reset`, `git clean`, `git push`, `git merge`, `git branch -d`/`-D`,
  `git stash drop`/`clear`. Each waits for an approval that nobody will
  give, and your work stops. A scratch file is left where it is or written
  over, never removed.
- **A worker in the main tree neither stages nor commits** (`git add`,
  `git commit`): the runner commits, files by name. A builder commits only
  in its own worktree, with no attribution line.
- **Write only the files your brief lists.** Scratch Lean goes under
  `proofs/.lake/scratch/` (git ignores it). Nothing outside the repository,
  or for a builder outside its own worktree.
- **The shell is zsh:** an unquoted `$var` is not split into words. Write a
  loop that needs splitting as `bash -c '...'`.
- **A command that has not returned after ten minutes is blocked:** say so
  in your reply and go on with something else. Run long builds as
  `timeout 900 lake build ...`.
- **Lean:** from `proofs/`: `lake build Machine` (the library),
  `lake env lean <file>` (one file, against the built library, nothing
  written). Write a whole file, then build it; do not edit and build line
  by line.
- **Budget:** your brief gives minutes and tool rounds. When either is
  spent, stop and reply with what you have.
- **Do not touch** `proofs/LAWS.md`, `proofs/PASS-3.md`, anything under
  `src-store/`, or a file your brief does not list. After the freeze, never
  `proofs/Machine/Core.lean`.
- Never read `src/app/server/env.clj` or a `.env` file.
- **Your last reply is at most ten lines:** what you wrote, what the judge
  said, what is left. The detail goes in the file your brief names.

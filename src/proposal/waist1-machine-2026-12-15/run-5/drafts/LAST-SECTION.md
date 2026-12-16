The last section of each draft in this folder. Append it, and add to its first lines what that prompt alone must leave alone.

## What not to touch

- `proofs/LAWS.md` and `proofs/PASS-3.md`: no session writes a law or
  answers a question. No "Decisions of …" section of
  `src-store/README.md`.
- The files, branches and worktrees of every other session. A change
  that another session's file needs is reported, not made.
- Other sessions commit on `main` while you work. Before a commit
  there read `git log --oneline -3` and `git status --short`, and put
  your path in the commit itself: `git add -- <path> && git commit -m
  "…" -- <path>`. No push, no merge, no attribution line of any kind.
- No `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`, `git
  reset`, `git clean`, `git branch -d` or `-D`, `git stash drop` or
  `clear`. Sid's settings ask about each, and this session refuses what
  they would ask, so such a command stops your step. A scratch file is
  left or written over. Nothing you want kept goes under `/tmp`.
- The shell is zsh: an unquoted variable is not split into words. A
  proof that needs a cluster runs behind the one lock, with `flock`:
  `src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`.
  Edit no source while a sequence of proofs still has one to start.
  Never open a file under a `runs/` folder whose name begins `raw-`.
  Never read `src/app/server/env.clj` or a `.env` file; name an
  environment symbol, never its value.

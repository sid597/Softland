Model opus, effort xhigh. Start it with its launcher: `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-4/track-s/launch S4` (`launch S4 --print` shows the command and starts nothing). The launcher starts Claude Code in auto mode, with the two branches' worktrees among its working directories and with settings for this session alone that refuse a question nobody answers (`denyInsteadOfPrompting`), and sends the line `Read and execute src/proposal/waist1-machine-2026-12-15/run-4/track-s/S4-review-fix-branches.md`. It waits on nothing. It runs beside run 4 and beside S1 and S3. S2 waits on its page.

# S4 · Review two branches that stand before the first kept act

## The goal

Two branches hold changes to the code that runs. Neither is merged, and
neither has been read by a session other than the one that wrote it. Break
each, so that Sid can merge it or turn it with a review in hand. A
review's job is to break the change, not to confirm it
(`.claude/skills/staff-product-architect.md` gives the perspective).

One page comes out: `R4/review-fix-branches.md`. Paths are from
`/mnt/data/projects/Softland`; `R3` and `R4` are
`src/proposal/waist1-machine-2026-12-15/run-3` and `run-4`.

## The two branches

**1. `fix/store-confirmed-bugs`** (`e2aec3b8`; one commit, 25 files;
worktree `/mnt/data/projects/Softland-fix-store-confirmed-bugs`). Four
mends of faults found in the store as built: the bits of a number as it
arrives; the author's standing checked before a stale `:replaces`; a
holder's run; an act that reaches the other gate. Its page:
`src-store/README.md` on that branch, "Mends of 13 December 2026", which
holds three rules that a session made and that are Sid's to turn. It was
reported green (nine store proofs, 4,126 checks) and was not run again
since.

Why it matters now: brief A (the act and its door) is built on top of this
branch, because the branch changes four of A's source files and both of
its proofs, and S2 starts only once your page is on `main`: a break you
find in a file that A changes is fixed, on Sid's word, before A builds on
it. Brief H rewrites three more of the files it changes.

**2. `fix/auth-before-first-act`** (`e3f9f98e`; two commits, 31 files;
worktree `/mnt/data/projects/Softland-fix-auth-before-first-act`). The two
faults of the sign-in that are due before the first kept act
(`src/proposal/OPEN-FOR-SID.md`, A9 and B3a): a session named at the first
entering, and an email hashed with no secret. It was not run again since
it was written.

## What exists

- `proofs/LAWS.md`, fifth pass: the authority on what the store must do.
  Laws 30 to 33, 56 and 60 for the sign-in and keys. For the store
  branch's mends, law 49 (a ceiling before the depot) and law 39
  (`:replaces`) to begin with; find the laws the other two touch.
- `NOW.md`, section 3, the rows for both branches: what each claims, and
  what the store branch leaves open (a BigDecimal's hash as a key of a map
  or a set; the order of the checks on a change of permission).
- `src-store/CLAUDE.md`, `src-store/README.md`, `src-runtime/README.md`,
  `src-auth/README.md`.
- The roadmap, `R3/ROADMAP.md`: where each branch sits on the road.

## The work

For each branch, from its diff against the commit it left `main` at:

- What it changes, mend by mend, in a few lines each.
- Try to break each mend: an input the mend does not cover, a path around
  it, a proof that passes for the wrong reason, a check that was moved and
  now lets something through. A break is shown by a run, or marked as read
  in the code and not run.
- Run its proofs again, in its own worktree, and give what each printed.
  The pure ones: `clojure -M:store -m <namespace>`. A proof that needs the
  cluster runs behind the one lock, with `flock`:
  `src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`.
- Hold each mend against the laws at their fifth pass: does a law now ask
  for something else.
- For the store branch: the three session rules, each with what it
  chooses, who could rightly want it otherwise, and your position; and,
  for each of the four mends, which brief carries it once the store is
  built again (A, one of B to F, or H), so that a mend in a file H
  rewrites is not lost.
- For the auth branch: what a first sign-in does after the change, step by
  step; what still names a person; what the secret is called (the symbol
  only) and what happens when it is not set or is changed.

## What done is

- `R4/review-fix-branches.md`, committed on `main` by its path. For each
  branch: a verdict (ready for Sid to merge; ready after the named
  changes; not ready), the breaks worst first, and what was run.
- Nothing on either branch is changed. A fix is proposed in the page, not
  made.
- Your last reply: the two verdicts and the worst break of each, in at
  most ten lines.

## What not to touch

- Both branches and their worktrees, but for running proofs there. No
  commit on them.
- `proofs/`, `NOW.md`, `R3/ROADMAP.md`, the files of run 4's runner under
  `R4/`, and the other files under `R4/track-s/`.
- Other sessions commit on `main` while you work. Before your commit read
  `git log --oneline -3` and `git status --short`, and put your path in
  the commit itself: `git add -- <path> && git commit -m "…" -- <path>`.
  A bare `git commit` after `git add` takes whatever another session
  staged a moment before. No push, no merge, no attribution line.
- No `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`, `git reset`,
  `git clean`, `git branch -d` or `-D`, `git stash drop` or `clear`. Sid's
  settings ask about each, and this session refuses what they would ask,
  so such a command stops your step. A scratch file is left or written
  over.
- The shell is zsh. Never open a file under a `runs/` folder whose name
  begins `raw-`. Never read `src/app/server/env.clj` or a `.env` file;
  name an environment symbol, never its value.

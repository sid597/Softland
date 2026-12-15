# Stage 0: the tree (sonnet, high; 15 minutes, 40 tool rounds)

Paths are from `/mnt/data/projects/Softland`. `R3` is
`src/proposal/waist1-machine-2026-12-15/run-3`, `R4` is
`src/proposal/waist1-machine-2026-12-15/run-4`. Read
`R3/briefs/COMMON.md` first: its rules hold for you (never `rm`,
`git checkout`, `git restore`, `git reset`, `git clean`, `git push`,
`git merge`; never stage or commit; the shell is zsh; never read
`src/app/server/env.clj` or a `.env` file).

## What to do

1. `git status --short` and `git log --oneline -3`. The tree should be clean
   apart from `proofs/Softland/M1/Scratch.lean` and paths of the store's
   track, which other sessions may be writing: anything under `src-store/`,
   `R4/track-s/`, `R4/shapes.md`, `R4/builds/`, `R4/H-design.md`,
   `R4/review-fix-branches.md`, and the files of briefs A and H. Files under
   `R4/` that the runner wrote (`START.md`, `briefs/`) are the run's own.
   Name anything else.
2. From `proofs/`: `timeout 900 lake build Machine`. Green or not, and the
   counts it shows against run 3's: of the laws' 120 statements, 73 proved,
   39 proved false (each with a `_false` theorem in
   `Proofs/LawsCheck.lean`), 8 stuck; of the older 75, 64 proved and 11
   stuck or false (`Proofs/Check.lean`); the 69 guards of
   `Edition2Pairs.lean` passing. Read the counts from what the build prints
   and from the check files' lists; say which you counted by hand.
3. `R4/core-digest.md`: `R3/tools/digest.py` writes `R3/core-digest.md`,
   which is run 3's record and is not written over. Copy the script to
   `R4/tools/digest.py` with its output set to `R4/core-digest.md` (its
   paths are relative to the script's own folder), run the copy, and check
   the output names `Core.lean` and `LawsDefs.lean` and is not empty.

## Write

Only `R4/tools/digest.py` and `R4/core-digest.md`.

## Reply

At most ten lines: the status (and any path that is neither the run's nor
the store track's), the build's result with the counts and how each was
read, the digest's line count.

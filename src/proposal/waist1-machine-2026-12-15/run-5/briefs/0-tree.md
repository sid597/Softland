# Stage 0: the tree (sonnet, high; 15 minutes, 40 tool rounds)

Paths are from `/mnt/data/projects/Softland`. `R4` is
`src/proposal/waist1-machine-2026-12-15/run-4`, `R5` is
`src/proposal/waist1-machine-2026-12-15/run-5`. Read `R4/briefs/COMMON.md`
first: its rules hold for you (never `rm`, `rmdir`, `unlink`,
`git checkout`, `git restore`, `git reset`, `git clean`, `git push`,
`git merge`, `git stash drop`; never stage or commit; the shell is zsh, an
unquoted variable is not split; never read `src/app/server/env.clj` or a
`.env` file). Write files with the Write tool, never a shell heredoc.

## What to do

1. `git status --short` and `git log --oneline -3`. Expected: clean apart
   from `?? proofs/All.lean`, `?? proofs/Softland/M1/Scratch.lean` and
   `?? src/proposal/waist1-laws-graph-2026-12-16/part-2/shots/` (other
   sessions'), and the run's own files under `R5/` (`START.md`,
   `briefs/`, and whatever the briefs session is writing under
   `R5/briefs/` and `R5/builds-lists.md`). Paths of the store's track
   (`src-store/`, `R4/track-s/`, `R4/shapes.md`, `R4/builds/`,
   `R4/H-design.md`, `R5/A2-*`, `R5/S-*`, `R5/C-*`) are other sessions'.
   Name anything else.
2. From `proofs/`: `timeout 900 lake build Machine`. Green or not, and the
   counts it shows against run 4's frozen edition 3 (`af839ec6`): of the
   laws' 121 statements, 95 proved, 10 proved false (each with a `_false`
   theorem in `Machine/Proofs/LawsCheck.lean`), 16 stuck; of the older 75,
   53 proved (`Machine/Proofs/Check.lean`); the guards of
   `Machine/Edition2Pairs.lean` (69) and `Machine/Edition3Pairs.lean` (126
   `#guard` lines) passing. Read the counts from what the build prints
   (LawsCheck and Check each log one line) and say which you counted by
   hand. Say whether `Machine/Core.lean`, `LawsDefs.lean`, `Reached.lean`,
   `Contract.lean`, `NextAct.lean` are unchanged since `af839ec6`
   (`git diff --stat af839ec6 -- <those paths>`).
3. `R5/core-digest.md`: copy `R4/tools/digest.py` to `R5/tools/digest.py`
   with its output set to `R5/core-digest.md` (its paths are relative to
   the script's own folder; change only what must change), run the copy,
   and check the output names `Core.lean` and `LawsDefs.lean` and is not
   empty. `R4/core-digest.md` is run 4's record and is not written over.

## Write

Only `R5/tools/digest.py` and `R5/core-digest.md`.

## Reply

At most ten lines: the status (and any path that is neither the run's nor
another session's as listed), the build's result with the counts and how
each was read, whether the five core files are unchanged since `af839ec6`,
the digest's line count.

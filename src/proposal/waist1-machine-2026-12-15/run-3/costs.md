# Run 3: costs against the targets

Read at 16:29 IST on 15 December 2026 with `tools/usage.py`, over the task
folder of the runner's session (93 worker transcripts) and the runner's own
transcript (`--main`). Output counts thinking. Gemini from `agy usage`
before and after neon's one run (`costs-agy.txt`).

| | Run 2 | Target for run 3 | Run 3 | Held? |
|---|---:|---:|---:|---|
| Fable output | 1,722,877 | under 300,000 | 776,173 | no |
| Opus output (workers 1,916,351; runner 248,459) | 1,636,565 | under 2,000,000 | 2,164,810 | no, by 8% |
| Cache read, all Claude sessions | 373 million | under 250 million | 357 million | no |
| Longest single worker session | 5 h 31 min | under 60 min | 61 min, wall span of a session resumed several times | no, by 1 min |
| Longest time a slot stood empty with work ready | 3 h 56 min | under 15 min | 29 min (14:41 to 15:10) | no |
| Clock, start to end | 7 h 48 min | under 4 h 30 min | about 2 h 55 min (13:52 to about 16:47) | yes |
| Statements broken at the breaker's last round | 69% | under 20% | 68% (neon: 79 of 117; 40 checked in Lean, 34%) | no |
| Gemini's week used | not measured | one neon run | 1 point (8% left before, 7% after) | yes |

Sonnet output, which has no target: 570,364. Worker waits on an approval:
none. The runner waited about 40 minutes on one approval (below).

## Why each missed target was missed

- **Fable output.** Thirteen section breakers at high effort, the core's
  guard writer and its mending round, and the fable session that closed the
  core's last two items: 15 fable sessions, from 30,313 to 139,382 output
  each, the guard writer the largest. The target assumed less than half
  of that for the same steps.
- **Opus output.** The neon round sent eleven sections back for one more
  mend and proof. Six sections also needed a second loop each because
  their statements were claimed of every state and failed only on states
  no lane reaches. With "a reached state" as the default form of a
  statement, most of those loops would not have run (ledger K250 on).
- **Cache read.** The runner alone read 114 million over 330 turns, each
  over a context that only grew. Resumed menders also re-read
  contexts of 100,000 to 230,000 tokens at each round.
- **Longest session.** The 61 minutes is the wall span of a mender resumed
  for four rounds, not one continuous run.
- **Empty slot.** The core's mend returned at 14:41. The runner was then
  inside one shell call, writing five briefs as one heredoc, which waited
  about 40 minutes for Sid's approval. The session was started without the
  opener's `denyInsteadOfPrompting`; the setting was added on Sid's word at
  15:21 (`START.md`).
- **Breaker's last round.** Neon broke 68% against fable's 49% (39%
  checked in Lean). Neon did not read the proof files, so part of its 40
  Lean-checked breaks were statements already proved false on the core;
  the menders sorted them: about 17 already settled, 7 new falsities on
  the core, 27 statements mended, 8 where neon was judged wrong. A breaker
  from another vendor still found about a third of the statements weak
  after fable had passed them. That is the number the opener asked for.

## What the cheaper way of working returned

- Tier 1 (sonnet) closed: S whole, H whole, 7 of 8 of A, 7 of E's 14,
  11 of G's 16, 5 of C's 7, 5 of I's, 2 of J's 3, the T statement, 5 of
  D's first 13, 2 of D's last 18. Opus took everything sonnet left.
- The pilot (E) closed 7 of 14 at tier 1: not under half, so sonnet stayed
  first, as rule 10 says.
- Cap of six lifted on Sid's word at 15:29; up to 17 workers ran at once.

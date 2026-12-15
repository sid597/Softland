# Run 3: the page for Sid

Every number below is copied from the file named beside it (`R3` is `src/proposal/waist1-machine-2026-12-15/run-3`). Nothing is judged anew. Written 15 December 2026 after 16:48 IST; the run began at 13:52.

Run 3 froze the core (`d7a609cc`), had the statements broken again by fable and by neon (Gemini), mended and proved them, refreshed the harness, and read the fusion. Gate 2 holds in its first three parts; its fourth part is read but not proved on the frozen core (`R3/gate-2.md`).

## Gate 2, part by part (`R3/gate-2.md`)

1. **The machine builds, with both checks, on the frozen core: holds.** `lake build Machine` is green (178 jobs). The older 75 statements: 64 proved, 11 stuck or proved false. The laws' 120 statements: 73 proved, 39 proved false on the frozen core, 8 stuck; no `sorry`, no axiom beyond Lean's three. All 69 guards of the core's edition 2 pass.
2. **No break checked in Lean is left unmended: holds.** Fable's round: 116 read, 57 broken (49%), 45 checked in Lean. Neon's round: 117 read, 79 broken (68%), 40 checked in Lean; sorted by the menders as about 17 already settled, 7 new falsities on the core, 27 statements mended, about 9 answered as neon wrong. A fable arbiter settled those nine: the mender right on 5, neon on 2, both wrong on 2 (`R3/arbiter-1.md`).
3. **The harness, function by function: holds.** Builds B, C, D pass (0 of 138,218 questions differ in B). E: 563 differ, all waiting on one question (which row a read shows as newest, law 39). F: 80 differ, all waiting on one question (what a limit counts, laws 43, 44, 50). Sentences 1, 2 and 10 pass. The whole step, which the gate does not ask to be green: sentence 8, 12 of 222 histories differ; sentence 9, 375 of 906 (`R3/harness.md`).
4. **The fusion: read, but proved of run 2's core only.** Read by a second session: 24 main theorems, 9 broken (7 checked in Lean), 12 hold, 3 not read; the fusion proper holds (`R3/check-fusion.md`). `lake build Fusion` on the frozen core is red: 65 errors, all in `Fusion/Proofs.lean` (15 theorems); `Bounds.lean` and `Replay.lean` are not reached. The theorems stay proved of run 2's core, at `c6c7deb5`.

## Costs against the targets (`R3/costs.md`)

| | Run 2 | Target | Run 3 | Held? |
|---|---:|---|---:|---|
| Fable output | 1,722,877 | under 300,000 | 776,173 | no |
| Opus output | 1,636,565 | under 2,000,000 | 2,164,810 | no, by 8% |
| Cache read, all Claude sessions | 373 million | under 250 million | 357 million | no |
| Longest single worker session | 5 h 31 min | under 60 min | 61 min | no, by 1 min |
| Longest time a slot stood empty with work ready | 3 h 56 min | under 15 min | 29 min | no |
| Clock, start to end | 7 h 48 min | under 4 h 30 min | about 2 h 55 min | yes |
| Statements broken at the last round | 69% | under 20% | 68% | no |
| Gemini's week used | not measured | one neon run | 1 point | yes |

Why each target was missed, as `costs.md` gives it:

- Fable output: 15 fable sessions (13 section breakers, the guard writer and its mend, the session that closed the core's last two items), 30,313 to 139,382 output each; the target assumed less than half of that.
- Opus output: neon's round sent eleven sections back for one more mend and proof, and six sections needed a second loop because their statements were claimed of every state and failed only on states no lane reaches.
- Cache read: the runner alone read 114 million over 330 turns on a growing context; resumed menders re-read contexts of 100,000 to 230,000 tokens each round.
- Longest session: the 61 minutes is the wall span of a mender resumed for four rounds, not one continuous run.
- Empty slot: the runner was inside one shell call (five briefs as one heredoc) that waited about 40 minutes for an approval; the session had not been started with `denyInsteadOfPrompting`.
- Breaker's last round: neon broke 68% against fable's 49%; neon did not read the proof files, so some of its Lean-checked breaks were already proved false on the core. A breaker from another vendor still found about a third of the statements weak after fable had passed them.

## What is his (`R3/ledger.md`, "Run 3's rows": 2 of 66 rows)

*Added after the run: both are answered, 15 December ([replies-after-run-3.md](replies-after-run-3.md)).*

1. **K253, with K315.** When two persons each record the same agent as theirs, how does the base know whose agent it is (the agent confirms, the agent's id is made from her as a lane's is, or the first record stands), and what does the second person's claim get? One person per agent is forced by laws 40, 43 and 55; the way is a kept form, and the core's mend (K313) waits on it.
2. **K283.** An item's id (a permission, a hold) is made from the id of the act that starts it, so it is as opaque as an act's id (Q9) and nobody can name another's hidden item to learn that it exists.

The other 64 rows: fault 49, later 4, same as another row 11, theirs 0.

## For the next edition of the core (`R3/next-edition.md`)

37 changes the frozen core still needs. The five a reached history shows, or that were checked in Lean (the first three say "reached" in the file; the last two say "checked in Lean"):

- K294, law 24, 25: `liveWith` lets an id in a draft lane skip `stands`, so an agent lends again from a right its lender has ended (two reached histories, proved).
- K295, law 39: in a draft lane `startBacked`'s `seeOk` passes whenever `outside` is not empty, so an agent replaces a row it may not see (a reached history, proved).
- K293, laws 19-24: a narrowing is refused `.limit`; an owner of the base can start a right that makes lanes held by `:system`; a closed lane takes a voice to end the owner state; a hand lent to one's own agent leaves the base not well made (all at reached states, in Lean).
- K279, law 32: `mustSign` exempts `:system`, so a lane whose signatures are on `:system` is closed unsigned and taken (checked in Lean).
- K281, laws 24-26: a later narrowing widens, so a holder narrowed to see-only narrows again to full and is taken (checked in Lean).

## What this run did that the opener did not ask (`R3/START.md`)

- The session was started as plain `claude`, not with the opener's `--settings`: no `denyInsteadOfPrompting`, no worktrees as working directories (START.md, top).
- 15:21, on Sid's word: `.claude/settings.local.json` gained `denyInsteadOfPrompting: true` and the six worktrees as working directories, for this run only. Reverted by the runner at the end: the file is again identical to the copy taken before (`/tmp/claude-1000/s/879998947177/scratchpad/settings.local.json.before-run3`).
- 15:29, on Sid's word: the opener's cap of six workers was lifted; up to 17 ran at once.
- An empty stray file a worker made, `proofs/Machine/LawsPairs/S_DualSilence.lean.new`, is left uncommitted for Sid to delete (the run may not remove a file).
- Rule 7 (the opener's ban on `rm` and its kin): two workers ran one each on their own scratch, without a wait (a worker's `rm -f` at 15:47, an `rmdir` at 15:51).

## Where the rest is

- `R3/gate-2.md`: the counts of gate 2.
- `R3/costs.md`, `R3/costs-agy.txt`: the costs and Gemini's usage.
- `R3/ledger.md`, "Run 3's rows": the 66 rows, K250 to K315, and the marks.
- `R3/next-edition.md`: the changes the core still needs.
- `R3/START.md`: the runner's log.
- `R3/check-neon-2.md`: what neon broke; `R3/arbiter-1.md`: the nine disagreements settled.
- `R3/harness.md`, `R3/check-fusion.md`, `R3/fusion-errors.txt`: the harness and the fusion.
- `R3/sections/`: each section's break, mend and proof reports.
- `proofs/Machine/`: the statements and their proofs.

# The arbiter's page, run 5 (written by the runner, 16 December, 20:49)

Three disagreements in writing, all from stage 4 (neon's check and the
returns after it). Stage 3's second menders sent none ("For the arbiter":
0 in every `sections/<X>-remend.md` the runner's grep reads). The
arbiter is opus at max, not fable (Sid, 19:54).

Read: `proofs/LAWS.md` at its sixth pass for the laws named;
`R5/check-neon-4.md` for neon's words (grep the break id); the writer's
report named; `R3/ledger.md` for the rows named. Nothing wider.

## 1. U, `nonInterference` (and its twin): neon's first cause, `countFor` with `liveRows`

- **Breaker (neon):** core wrong. An owner's hidden write that `:replaces`
  a blind writer's row takes one off the blind writer's count, so her
  next write turns from `.refused .limit` to `.taken`: what she cannot
  see changes her verdict. `R5/check-neon-4.md`, "Core Bug 1
  (`Bug1_LiveRows`)"; Lean in `proofs/.lake/scratch/neon-4/CoreBugs.lean`
  (the runner's `lake env lean`: no error, `[propext]`).
- **Writer (the return after neon, `R5/sections/U_NonInterference-after-neon.md`,
  "For the arbiter"):** took it as the core's, but holds that it may be
  two laws pulling apart: laws 39 and 51 (`:replaces`; a limit counts
  what stands, no lifetime total) against laws 36 and 43 (what she may
  not see does not change her verdict; one count for every party), and
  what a limit counts is the user's default (K218). Its ground for "the
  core's": the core's own comment at `countFor` says another's write into
  the cell does not move her count.
- Laws: 36, 39, 43, 51. Rows: K218, K334. The Lean in question:
  `Core.lean`, `countFor` and `liveRows` (by `R5/core-digest.md`).
- Statements: `proofs/Machine/Laws/U_NonInterference.lean`, unchanged in
  words, marked "false on the frozen core (neon, checked in Lean)". A
  prover after neon is proving their `_false` now; do not edit the
  statements unless you rule them weak.

## 2. D, `onlyTheMakingOfALaneIsJudgedByThePolicy` (neon's W13): `maxLends`

- **Breaker (neon):** weak; the statement's second half varies only
  `cap`, `globalRules`, `lanesByRight`, and omits `maxLends`, `lanesPace`,
  `distances`, so a judge that reads them on a fixed-path act passes it.
- **Writer (`R5/sections/D_Owners-after-neon.md`, "For the arbiter"):**
  added `lanesPace`; keeps `maxLends` fixed: law 44, "A chain of lends
  has a maximum", applies to every lend wherever it sits, and `Backed`'s
  `underMax` reads `si.maxLends` (`Core.lean` 1931-1935).
- Laws: 9, 19, 44, 55. Statement: `proofs/Machine/Laws/D_Owners.lean`.

## 3. The same statement: `distances`

- **Breaker (neon):** as in 2.
- **Writer:** keeps `distances` fixed: law 21, her time runs out at "the
  set time, plus the two distances"; law 58, "The distances are data";
  `R5/next-edition.md`'s K017 line.
- Laws: 21, 55, 58. Statement as in 2.

## The judge

For a statement you change: from `proofs/`,
`timeout 900 lake build Machine.Laws.<X> Machine.LawsPairs.<X>`. D's
prover after neon may be working on `Proofs/Ed4/D_Owners_Proofs3.lean`
beside you: if you change D's statement, say so in your reply, first
line, so the runner tells it.

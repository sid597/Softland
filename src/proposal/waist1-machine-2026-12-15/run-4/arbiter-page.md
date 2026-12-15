# Run 4: the arbiter's page

Written by the runner at 23:41 on 15 December 2026, from every report of
run 4 that has a section "For the arbiter" or marks a break "held wrong"
(`grep -il arbiter R4/sections/*.md`, `R4/mend-report.md`). The frozen core
is `af839ec6` (the line "Frozen core:" of `R4/START.md`). The laws are
`proofs/LAWS.md` at its fifth pass. Two points, and no more: every other
report says "none" for the arbiter (D, E and F's second mends; B, D, E, F, G,
A, H, J, T and U after neon).

## 1. Neon's B8c of stage 1, held wrong by the mender (law 21)

- **The break:** neon's read of the mended core, `R4/core-read-neon.md`,
  break B8, part c, with its guard in
  `proofs/.lake/scratch/neon-read/BreakGuards.lean`.
- **The mender's answer, in writing** (`R4/mend-report.md`, the table of
  the mend after the read, row "neon B8c"): "Law 21 lists 'a voice of hers'
  apart from 'a challenge, an owner act or a close that she sends': a voice
  of hers that her agent sends where `voiceLent` is on is still hers, and
  stops her clock. Edition 2 read it the same, by holder."
- **What is asked:** which reading law 21 gives, by its words; if neon's,
  what the core must change (a line for `R4/next-edition.md`; the core is
  frozen and is not changed now), and whether any statement of the laws says
  the mender's reading and so is weak.

## 2. A reading of law 26 (an ownership's giver), from E's mend after neon

- **Where:** `R4/sections/E_Permissions-after-neon.md`, "For the arbiter":
  law 26 says "every permission, an ownership among them, … keeps the name
  of who gave it"; the frozen core keeps `giver = none` for an ownership
  (`Core.lean:2325`; `isPermission` leaves it out). Who gives an ownership
  (the maker of the lane, or T of the owners in an owner act) and what it is
  "given from" is not settled by the law's words. Not checked in Lean and not
  stated.
- **What is asked:** is this a fault of the core against law 26 (then a
  line for `R4/next-edition.md`, with the smallest history, checked in Lean
  if it can be), a statement that is weak (E's `aPermissionKeepsWhoGaveItAndWhatFrom`
  says it only of give, lend, release and hand), or a place where the law is
  silent and the point is Sid's (then a row for the ledger, which the runner
  adds)?

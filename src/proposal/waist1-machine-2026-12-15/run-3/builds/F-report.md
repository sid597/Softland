# Build F, run 3 stage 2: mended against the frozen core (d7a609cc)

Judge: `proofs/compare/run build F <this worktree>` (sentence 7), seed 20261215.

- **Before:** FAILED. Table 26 entries / 11 fields differ (`agentof`, `keyleave`, `narrowing` absent; 8 end levels 1 vs 0); 871 of 60,000 differ: silent-voice-level 618, making-seat 164, count 80, other 9.
- **After:** FAILED. Table 3 fields differ (harness words, below); 707 of 60,000 differ: silent-voice-level 618, count 80, other 9.

## Mended
- **Table (F086, law 19):** the three new kinds added (`:agentof` law 60, `:keyleave` law 56, `:narrowing` laws 26/28), named as the harness reads `Table.v3` (it has no `fk` mapping for them); the end level of the eight kinds nobody ends is now 0, as the machine. New words `:her-own-record`, `:one-who-may-end`, `:the-record-owner`.
- **making-seat, 164 -> 0 (laws 55, 16):** `policy-objects` now reads the seats of the owner state the making starts: each one owner must be the sender or the person at the root of the sender (`:root`), signed in (`:signed-in?`, new input, default yes), and, where the policy narrowed making, hold the right (asked of the seat's person, as `mayMake`). New input `:person-of` (a seat's person as a party).
- **Shapes of law 20 (code only, not yet judged):** `level` takes an optional `given` with `:silent-shape?` and `:timer-on-shape?` (a voice for such an act is level 0, `contentLevel`); `close-word` takes `:timer-on?` and `:close-takes` holds `:timer-on` (`closedTakesTimerOn`).

## Left
- **Table, 3 fields:** `started-by`/`ended-by` of `agentof` and `narrowing`: the harness's `words` in `conform/f.clj` has no F word for `ownrecord`, `mayend`, `recordowner` and prints `"machine:..."`. Harness gap, not a build difference.
- **silent-voice-level, 618:** the harness asks `(allowed/level in act)` with no state; the shape needs the owner state the voice's act replaces (F085). F now takes the shape in `given`; the harness must pass it (`silent` of the view) to the level question.
- **other, 9:** the timer-on shape (`closedTakesTimerOn`, law 20): the machine lets a voice for, and the owner act that only switches the silence timer on, through a closed lane. F takes `:timer-on?`/`:timer-on-shape?` now; the view prints no timer-on bit, so the harness cannot pass it.
- **count, 80 (question):** what a limit counts (items an act starts, a hold among them, vs acts) is open: law 43, "Finer counts stay open (section L)"; G-report "For Sid". F still counts acts.

## F's own proof (`clojure -M:store -m softland.store.allowed-proof`)
13 of 13 before; 11 of 13 after the first commit; 13 of 13 after the second. Cause of both reds: one thing, not the end level. `seat-persons` destructured the owner state as `[:owners os]`, and F's own form is `{:seats [party] :T}`, so it threw on every making (sentences 3 and 10 both make a lane). Code mended: it reads both forms, a seat as a party or as a seat record `{:person n}`. Proof mended to the law, sentence 10: `(making ada)` sat the agent in the seat; law 55, "A lane is born with one owner: the person who made it, or the person whose agent made it", so an agent's making now seats ann (`making ada ann`). Two lines added: a lane whose one owner is neither the maker nor the person at her root is refused by the policy.

## The last run (harness 41b37d86): 81 = count 80 + 1 other
The one "other" (case f5256): the owner act that only switches the silence timer on (`owners/1/-` to `owners/1/8`, same seats), in a closed lane. The machine takes it (`levelAt`, `closedTakesTimerOn`, law 20); F refuses with close because it is not told the shape. F already takes it (`:timer-on?` in `given`, close word `:timer-on`). The harness is at fault: `Ask.lean` prints `timeron` only for what a voice names, and `f.clj` passes only `:timer-on-shape?` for voices; for the act itself it passes nothing (it passes `rests`, which covers silence only). Mend, the harness's: a bit for the act's own `timerOnShape`, passed as `:timer-on?`. F is not changed; proof 13 of 13.

## Commits
On `path2/allowed-intents`: f924cb8a (the mend), and the proof mend after it (allowed.clj, allowed_proof.clj, this report). The harness is unchanged by the second: 707, table 3 fields.

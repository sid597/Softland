# Run 5, for Sid: the core's fourth edition (16 December 2026)

Each claim is copied from the file named beside it (`R3` and `R5` are `src/proposal/waist1-machine-2026-12-15/run-3` and `run-5`). Nothing here was judged anew.

**1.** Run 5 mended the core to edition 4 (frozen at `28c5f962`), proved and broke its statements, built B to F again and ran the harness. Edition 4 does not meet "The goal": the machine and the harness each fail their line, and 8 of the 10 cost rows missed their target (`R5/gate.md`, `R5/costs.md`).

## 2. The two lines (`R5/gate.md`)

- **The machine: does not hold.** `timeout 1500 lake build Machine` from `proofs/`, exit 0, 20:55: 92 statements of the laws proved, 12 proved false, 21 stuck, of 125. The older 75: 46 proved. Targets were 0 false, under 8 stuck, 64 or more of the older. Of the 12 false, 10 name the core and 2 say the statement is the one to change.
- **The harness: does not hold.** `proofs/compare/run conform` at `c31fb0e5`, 20:44: sentences 1 to 7, 10 and 11 pass; 8 and 9 fail (18 of 906 histories of the whole step differ). `harness-4.md` sorts none of the differences as the core's.

## 3. The breakers' counts (`R5/costs.md`, rule 7)

| | the statement is weak | the core is wrong |
|---|---|---|
| Fable's section breakers | 22 (13 checked in Lean, 9 by hand) | 1 (F), checked in Lean |
| Neon's check (`check-neon-4.md`) | 22 of 54 read, all 22 checked in Lean | 2 (U's two), both checked in Lean |

## 4. Faults found after the freeze (`R3/ledger.md`, "Run 5's rows")

47 faults (the ledger worker's count, as `R5/START.md` 21:02 logs it). The cut of 16 December: a fault holds act 1 only if one person and her agents reach it and it wrongly takes an act or touches a stored form. The tags are the sources'; the ledger's tables:

**Hold act 1 (both yes)**
- K386: `Backed` reads a stored reaction before `deploy`. After `firstActs`, person 1 makes lane 5, writes a row, lends write to reaction 3; its row with `deploy := true` is taken. Takes an act.
- K405 (same as K211): the vault entry of the base's first acts 5 and 6 is kept as an item of the base's line, sent by `:system`. Touches a stored form.
- Found before the freeze, same tags: K355 (a lane's id from its maker and pick, brief H's gate) and K397 (mended in the core).

**Stand before the second person (a tag is no)**
- K373: `endBacked` reads who holds the source (E5). Takes an act.
- K374: `rightsSeenBy` reads `heldBy` (E5, U5). A leak.
- K381: a give to everyone from a source that hangs; no reached state.
- K383: no verdict reads the release that judged an act (lane 5, 16 acts then a row, `maxAct` 16 against 20). Reach yes, takes no act with one table.
- K387: `actRoot` reads `.head?` across parts; reaction 3's row taken over owner 1's limit of 1. Takes an act.
- K388: `countFor`'s `liveRows` drops a row another supersedes. Takes an act.
- K375: the lemma `theLevelZeroLemma` on `Table.v3`; by hand, reach not checked, takes none.

**Not checked (a tag is not checked)**
- K404 the core or D's part 2 (a fixed act starting a lend; no history yet); K406 the store, no gate of `act.clj`'s first acts; K407 the store, a hand given to everyone; K417 build C's deploy lock; K418 the base's first acts reach no build; K432 p1's second key, way 7; K433 p1 ends a sign-in way on her own voice.
- The ledger adds: K406, K418 and K433 are on the road of the base's first acts, which the cut puts before act 1 whatever their second tag.
- The rest of the 47 take no act and keep no form (statements, lemmas, pairs, proofs, the harness's own, law 28's wording K394).

## 5. Costs against the targets (`R5/costs.md`, read at 20:59; M2 still running)

| | Run 4 | Target | Run 5 | Held |
|---|---:|---:|---:|---|
| Statements proved false | 10 | 0 | 12 of 125 | no |
| Stuck, of the laws' statements | 16 | under 8 | 21 | no |
| The older 75, proved | 53 | 64 or more | 46 | no |
| Fable output | 1,086,468 | under 600,000 | 669,643 | no |
| Opus output | 3,439,759 | under 2,500,000 | 2,598,979 | no |
| Cache read, all Claude sessions | 539,671,872 | under 350 million | 476,188,565 | no |
| M1's cache read | 92.6 million, one runner | under 40 million | 16,961,424, 115 turns | yes |
| M2's cache read | (same) | under 40 million | 45,626,839, 209 turns, a lower bound | no |
| Longest empty slot with work ready | 35 min | under 15 min | 1.6 min | yes |
| Weak at the breaker's last round | 18% | under 20% | 40.7% (neon, 22 of 54) | no |

Why each was missed, as `costs.md` gives it:
- False 12: the core's D6 five times, D1 twice, law 49's fold, `actRoot` across parts twice; neon's check and the arbiter took the count from 9 to 12.
- Stuck 21: 18 before neon; neon and the arbiter put three more back; four need one invariant, `whatHangsHangsOnAnEarlierSource Table.v5`, which no session proved; the runner ran no further tier, given Sid's word on tokens.
- Older 75, 46: the core's D6 and D7 took seven out, each listed with what it needs (`older-report.md`).
- Fable 669,643: the cause map 118,681, the read of the core 74,173 and the nine section breakers 476,674 make 669,528.
- Opus 2,598,979: 4.0% over; the stuck tier's second try and the arbiter (125,090) moved to opus on Sid's word.
- Cache read 476.2 million: the workflow of 54 agents 223 million and M1's ten tries with its other workers 89 million are most of the miss.
- M2's own 45.6 million: about 218,000 read per turn; M2 ran each judge itself and wrote `START.md`; still running.
- Weak 40.7%: 17 of neon's 22 were statements already proved in stage 3; the proof stood and the statement said less than its law.

## 6. What is left for an edition 5 (`R5/next-edition.md`)

41 lines (lines 5 to 45): 21 before the freeze, 20 after. Holding act 1 by the cut (both tags yes), 2:
- Line 9, K355 (K280, second half): a lane's id is a number, not made from its maker and her pick, so `aLaneIsMadeOnce` stays half said.
- Line 40, K386: `Backed`'s sign-in test passes a stored reaction before it reads `a.sender.deploy`; the fix is one test.

## 7. What is his (`R3/ledger.md`)

None. The ledger's his rows: 0 (fault 59, theirs 3, later 20, same as another row 28, of 110). The nearest: law 28's wording (K394), his to land in `LAWS.md` and holding no pick; and section L's open line on an agent nobody keeps and on a run's root (K393, K395), which wait for the runners.

**The runner's answer to his question, not a decision.** He asked, in his words: "fable as subagent per pipeline which i donot think is good it just again 20% of my limit was fable really needde??? fable-high is same as opus-max on benchmarks was there any benifit to it?" The fable breakers found weak statements (section 3: 22) and one core fault, and none of it needed fable as such; what found them was a separate breaking session. For edition 5 the runner's view is opus at max as the breaker, neon kept as the check from another vendor, no fable. Fable's output this run is in `costs.md` (669,643).

## 8. What this run did that `M-edition-4.md` did not ask (`R5/START.md`)

- On Sid's word (19:54, "its taking tooo much tokens ... yes switch to opus-max"): the stuck tier's second try and the arbiter ran on opus at max, not fable; the workflow's `stuck2` fable session was stopped by its id.
- Runner's pick, given that word on tokens (not his word on this): no further tier for the stuck or the older 75; the returns after neon went to three fresh sessions, not nine.
- Runner's pick: K280's second half left out of the mend and put on `next-edition.md` (it changes every history that makes a lane; `faults-before-act-1.md` had placed it in edition 4); also kept the map's three picks, D10, D6 (a lend from a right everyone holds is refused) and D7.
- Not as the page asked: the runner corrected three lines of `gate.md` with a Python heredoc, against rule 11 (20:53 to 20:58 entry).
- Two runners, M1 (stages 0 and 1) and M2 (stages 2 to 6).
- The forms (`forms.md`, by hand): of the 38 fields of `Act` the core reads, 18 kept, 15 kept otherwise, 5 not kept; 55 laws statable on the forms, 4 not (8, 14, 15, 41); one gap neither store lists, V1 (K405).

## 9. Where the rest is

- `R5/START.md`: the runners' log, step by step.
- `R5/gate.md`: the two lines; `R5/costs.md`: costs, changes, rules and the `usage.py` output.
- `R3/ledger.md`, "Run 5's rows": K351 to K460.
- `R5/next-edition.md`: what edition 4 leaves out; `R5/forms.md`: the core's act against the act as built.
- `R5/arbiter.md`, `R5/check-neon-4.md`, `R5/harness-4.md`, `R5/lawscheck-report.md`, `R5/older-report.md`, `R5/sections/`: the judges and the sections.

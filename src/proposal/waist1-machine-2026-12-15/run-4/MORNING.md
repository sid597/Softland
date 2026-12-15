# Run 4: the page for Sid

Every claim is copied from the file named beside it (rule 13). Paths are from `src/proposal/waist1-machine-2026-12-15`; `R4` is `run-4`, `R3` is `run-3`. Frozen core: `af839ec6`. Times are 15 December, IST.

## 1. In two lines

Run 4 mended the core by cause (edition 3, frozen), had it read and its 121 statements of the laws proved, broken and mended, ran the harness against it, and checked the forms (`R4/START.md`, `R4/gate-2.md`).
**Gate 2 does not hold:** 10 statements are proved false of the frozen core, 16 are stuck, and one build (F) differs from the machine on its table; the forms line is a list for your yes (`R4/gate-2.md`).

## 2. Gate 2, its three lines (all from `R4/gate-2.md`; counts are the runner's, not recounted)

| Line | Holds? | Number and the command it came from |
|---|---|---|
| Machine | **does not** | `lake build Machine`, 23:44: "95 statements of the laws proved, 10 proved false, 16 stuck, of 121"; "53 statements proved, 22 stuck or false, of 75" (run 3: 64 of 75). All 10 false are at a state a lane reaches. |
| Harness | **does not, by one sentence** | `proofs/compare/run conform 20261215` at `8302e449`, 22:39: passed 1, 2, 3 (B), 4 (C), 5 (D), 6 (E), 10, 11; 7 (F) failed on its table alone (0 answered otherwise of 60,000; F holds two kinds the machine's table lacks, K217); 8 and 9: 290 histories differ, every group headed "sign-in" (a check not built). |
| Forms | **a list for your yes** (`gate-2.md` gives no pass or fail) | `R4/forms.md`, by hand from the source, not in Lean: laws 1 to 60 without 10: 54 stated on the forms the core holds, 5 not (8, 14, 15, 31, 41); of 34 fields of `Act`, 18 kept, 11 kept in another form (K346 to K348), 5 not kept; one gap `shapes.md` does not list: a voice's whole content. |

Rule 1's counts of the 39 false statements of run 3 are given at two times (`R4/costs.md`, "Rule 1"): at 22:22 (91 proved, 10 false, 20 stuck) 18 proved, 8 proved false again, 13 stuck; at 23:44 (95, 10, 16) not recounted.

## 3. The breakers' counts (`R4/costs.md` "Rule 7" and "Rule 3"; `R4/check-neon-3.md`; `R4/arbiter.md`)

| | The statement is weak | The core is wrong | Checked in Lean |
|---|---|---|---|
| Fable, the section breakers | 36 | 3 | weak 28 (8 by hand); core 3 of 3 |
| Neon's check, the last round | **20 of 109 statements read = 18%** (target under 20%, the number that holds the second person) | 0 unsettled | 20 of 20 |
| Readers of the core before the freeze (rule 3) | not counted (they read the core) | fable 4, neon 15 | fable 3 (1 by hand); neon 15 of 15 |
| The arbiter (neon's B8c) | 0 | 1 (the breaker right; K349) | in Lean, from a hand-made state |

The 20 weak after neon were mended and proved again (`R4/START.md` 23:36 to 23:44).

## 4. Faults of the core found after the freeze

Whether such a fault holds act 1 is yours: this list settles nothing. "Reach" is whether one person and her agents reach it (`R3/ledger.md`, "Run 4's rows"; `R4/next-edition.md`).

| Row | Fault, with its smallest history | Reach |
|---|---|---|
| K334 | A lifetime count: lane 5, limit 2; give, end, give, end, give: the third give is refused though only the limit stands | yes (one owner alone) |
| K336 (two statements) | A stored reaction's refused row is read by the lender: `U4.hB ++ [lendR, reactRow]` against `U4.hB ++ [lendR]` | no |
| K337 | An owner act whose start was sent with another id than the made one is taken: lane 5 of `T4`, `h0 ++ [vote ownerAct]`, `ownerAct` | yes (person 1 alone) |
| K338 | A refusal's words move with a right she holds and the act does not name: person 1 gives 4 write of part 5, 1's row, 4 ends it naming only the write | not checked (two persons) |
| K339 | A voice is not used up: lane 5 of `D4.hO`, person 1 writes row 45 then the same as 46, both taken | yes (person 1 alone) |
| K340 | The limit's refuser counts every start of the act: made by 1, give part 5 to 4, limit 1, 4 uploads: refused | not checked (two persons) |
| K341 | A closed lane takes a voice for an "I am here": lane 5 of `D4`, close under `.v5`, then the voice, taken | not checked (closed by two owners) |
| K342 | A lend of see hanging on the lane's open: the close takes one row from its reader (table `tW`) | no (a second person reads) |
| K343 | An act that takes T passes one way: lane 5 of `T4`, `h0 ++ [vote shutH]`, `shutH`, taken | yes (person 1 alone) |
| K329 | No read of one exact act (law 29); shown by E's mend | no |
| K332 | The lane inside a picked id is the line's first, not the act's (law 54): `ReachedExamples.hWrite`, `LawsPairs.B4` | yes |
| K344, K347, K348 | A base act's kept point does not exist when judged (`#eval` only); a row's holder may differ from its sender; `basedOn` kept per row inside the content (the last two by hand, to check) | not checked |
| K319 | A challenge is held against a seat, not the person (laws 18, 21); `Reseat.lean` | no |
| K349 | Law 21 reads the act's sender, the core a voice's holder: where voices are lent, her agent's voice stops her clock; owner 2 challenges owner 1, agent 9's voice taken, `timedOut` true to false (`proofs/.lake/scratch/arbiter/Arbiter.lean`, a hand-made state) | not checked |

The mend is the core's for K334, K336, K338, K340, K341, K349 and the statement's for K337, K339, K342, K343 (`R3/ledger.md`; K343's row says what of it is the core's: the arbiter's page did not hold it).

## 5. Costs against the targets (`R4/costs.md`, read at 23:48; every total is a lower bound, the runner and one ledger session still ran)

| | Run 3 | Target | Run 4 | Held? |
|---|---:|---:|---:|---|
| Fable output | 776,173 | under 500,000 | 1,086,468 | no |
| Opus output | 2,164,810 | under 2,500,000 | 3,439,759 | no, by 38% |
| Cache read, all Claude sessions | 357 million | under 200 million | 539,671,872 | no |
| Runner's cache read (rule 9) | 114 million, 330 turns | under 30 million | 92,597,230, 303 turns | no |
| Longest worker session | 61 min | under 60 | 31.9 min (Claude); neon's agy run about 71 min | yes for Claude, no if neon counts |
| Longest empty slot | 29 min | under 15 | 35 min (23:00 to 23:35) | no |
| Clock | 2 h 57 | under 5 h 30 | at least 4 h 41 | yes |
| Weak at the breaker's last round | 68% | under 20% | 18% (neon) | yes |
| Proved false of the core | 39 | 0 | 10 | no |
| Gemini's week used | 1 point | two neon runs | 1 point over both | yes |

Why each missed (`costs.md`): **fable**, the cause map, the read, the ten breakers (548,746) and the arbiter come to 835,268 alone, and two sessions outside the target's list (the stuck tier 213,720; `stuck2:D` 37,480) were added. **Opus**, stage 5's 29 sessions made 829,072 and ran seven harness rounds after the freeze, builds B, C, D, F three or four rounds each, which the target did not hold. **Cache read**, 119 sessions each re-reading its context; the target was set on run 3's 93 workers and did not count the added tiers. **Runner's cache read**, one 282-minute session whose context only grew, and it ran each judge itself; down 19% on run 3. **Empty slot**, no Claude worker ran while neon's check ran in agy (22:24 to 23:35); whether work was ready is the runner's call and the files do not settle it. **Proved false, 10**, found by provers and breakers after the freeze (`R4/lawscheck-report.md`).

## 6. For the next edition (`R4/next-edition.md`)

27 lines. Five that one person and her agents reach, one line each (chosen from the lines tagged "yes", those "alone" first; the file tags five more "yes": lines 9, 10, 11, 18, 20):
- Line 19 (K334): a lifetime count refuses a give though only the limit stands (one owner alone).
- Line 23 (K337): an owner act sent with another id than the made one is taken on its owner's voice (person 1 alone).
- Line 25 (K339): a voice is not used up by an act that takes no T (person 1 alone).
- Line 29 (K343): a close that also starts an "I am here" of hers with a `.names` payload is taken on her voice and takes T (person 1 alone).
- Line 17 (K332): the lane in a picked id is checked against the line's first, so "this lane" cannot be said.

## 7. What is yours (`R3/ledger.md`, "His rows"; one row)

- **K318:** when an agent uploads bytes on someone else's lend, whose bytes are they to erase as their writer: the lender's, as law 47 says now, or the agent's person's, as section L still lists it open?

The arbiter's law 26 point (who gives an ownership) was first marked yours and was turned to "later" by the tests (K350: the law is silent; the ownership's id already holds the act that started it; `R3/ledger.md`). Run 4's rows by mark: his 1, fault 25, later 6, same as another 3 (the ledger's count of K316 to K348 plus K349 and K350).

## 8. What this run did that the opener did not ask (`R4/START.md`, `R4/costs.md`)

- 20:02: the made-ids fork is a field of the table, `Table.madeIds`, off in `Table.v3` and on in `Table.v5`; the other road moved 1340 older guards. **Yours to turn.**
- 21:22: every statement is said of `Table.v5`, not only those whose law turns on ids; `nextActAt` moved to `proofs/Machine/NextAct.lean`. **Yours to turn.**
- 21:30: the builds are held under `Table.v3`; under `.v5` the gate makes the ids, which is brief A's door. **Yours to turn.**
- 22:04 to 22:24: LawsCheck brought up to date with run 3's proof files taken out of what `Machine` builds; an extra fable tier on the stuck statements (`costs.md` names it as outside its list); a fresh session to make the older 75's chain build again.
- 23:36 on: after neon, seven menders and six provers on the 20 weak statements, then the arbiter and ledger rows K349 and K350.

## 9. Where the rest is

- `R4/gate-2.md` (the three lines), `R4/START.md` (the runner's log), `R4/costs.md` (the table and the rules).
- `R4/arbiter.md`, `R4/arbiter-page.md`; `R4/next-edition.md` (27 lines); `R4/forms.md`; `R4/harness.md`.
- `R4/lawscheck-report.md`, `R4/check-neon-3.md`, `R4/core-read-fable.md`, `R4/core-read-neon.md`: the statements and the readers.
- `R3/ledger.md`, "Run 4's rows": K316 to K350.

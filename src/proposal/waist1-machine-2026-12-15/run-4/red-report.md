# Run 4, stage 1: the red guards of edition 3

File: `proofs/Machine/Edition3Pairs.lean` (imports only `Machine.LawsPairs.Fixtures`; histories from proofs and pair files are copied in, so it does not fall when they fall at the mend). Not in `Machine.lean`.
Shown by one run on edition 2, from `proofs/`: `lake env lean Machine/Edition3Pairs.lean`, exit 1, output kept at `proofs/.lake/scratch/red/run.txt`; guard-by-guard pass/fail at `proofs/.lake/scratch/red/table.txt`. Verdicts behind the doubtful rows were printed by `#eval` (`.lake/scratch/red/check.lean`, `check2.lean`).
46 guards (42 red, 4 pass today) and 45 twins (law 54 has two reds and one twin). **42 red fail: 36 by evaluation, 6 by not compiling. All 45 twins pass.** Fail is fail on line L; "eval" = `#guard` did not evaluate to true; "shape" = fails by not compiling (proposed shape in a comment above it).

| ledger id | law | guard : line | on edition 2 | twin : line |
|---|---|---|---|---|
| K252 | 59, 13, 36 | k252Red : 85 | eval (taken with the unnamed see, refused `.rule` without) | k252Twin : 90 pass |
| K255 | 40, 43, 60 | k255Red : 114 | eval (D's row `.limit` after the agent's row; D reads its receipt) | k255Twin : 121 pass |
| K256 | 18, 49 | k256Guard : 137 | passes today: `.v3` refuses a second seat (`.code`); held because law 49's bound rests on it | k256Twin : 145 pass |
| K263 | 26, 29, 54 | k263Red : 161 | shape: `Digest.hash` (no text) | k263Twin : 167 pass |
| K264 | 21 | k264Guard : 180 | passes today: a row in a part does not stop the clock; no history found where `answers` and Q4 (b) differ | k264Twin : 185 pass |
| K265 | 29 | k265Red : 203 | eval (exact-act see lets her see part 5) | k265Twin : 208 pass |
| K267 | 24, 25, 28 | k267Red : 220 | eval | k267Twin : 226 pass |
| K268 | 40, 43 (LawsDefs) | k268Red : 240 | eval (`State.hides` reads the lend's root) | k268Twin : 245 pass |
| K270 | 49, 51 | k270Red : 259 | shape: `Code.turnMax` | k270Twin : 264 pass |
| K271 | 54 | k271Guard : 279 | passes today: a reused item id is refused `.live`; held for the item-id mend | k271Twin : 286 pass |
| K271 | 46 | k271bRed : 297 | shape: `bytesDigest` | k271bTwin : 302 pass |
| K273 | 43, 44 | k273Red : 314 | eval (`[T, T, T, T]`) | k273Twin : 318 pass |
| K275 | 3, 60 | k275Red : 328 | eval (`sameFor` ignores `agents`) | k275Twin : 332 pass |
| K276 | 23, 59 | k276Guard : 351 | passes today: lend and release to `:system` refused; hashed id is K286 and law 54's | k276Twin : 355 pass |
| K277 | 36 | k277Red : 376 | shape: `Line.hersToLearnAt` with cap and global rules | k277Twin : 380 pass |
| K277 | 40 | k277bRed : 390 | shape: `Line.seenByParty` (a read for an agent) | k277bTwin : 396 pass |
| K280 | 53 | k280Red : 409 | eval (a voice act with an "I am here" in it is taken) | k280Twin : 413 pass |
| K281 | 25, 26 | k281Red : 426 | eval | k281Twin : 432 pass |
| K282 | 39 | k282Red : 445 | eval (`.backed` for 500, `.live` for 999) | k282Twin : 449 pass |
| K286 | 54 | k286Red : 462 | eval (rows under lanes 3 and 7 both taken) | k286Twin : 466 pass |
| K287 | 44 | k287Red : 485 | eval (state with a hand put in by hand) | k287Twin : 489 pass |
| K289 | 25 | k289Red : 502 | eval | k289Twin : 506 pass |
| K290 | 32, 56 | k290Red : 520 | eval | k290Twin : 525 pass |
| K291 | 59 | k291Red : 537 | eval (reached: B's release named by A) | k291Twin : 541 pass |
| K293 | 19 | k293aRed : 555 | eval (narrowing refused `.limit`) | k293aTwin : 562 pass |
| K293 | 23 | k293bRed : 567 | eval | k293bTwin : 571 pass |
| K293 | 20 | k293cRed : 579 | eval | k293cTwin : 583 pass |
| K293 | 22, 24 | k293dRed : 597 | eval (all taken, base not well made) | k293dTwin : 602 pass |
| K294 | 25 | k294Red : 620 | eval | k294Twin : 626 pass |
| K295 | 39 | k295Red : 644 | eval | k295Twin : 648 pass |
| K296 | 53 | k296Red : 658 | eval (two voices, one `contentOf`) | k296Twin : 663 pass |
| K305 | 47 | k305Red : 689 | eval | k305Twin : 694 pass |
| K306 | 45 | k306Red : 729 | eval | k306Twin : 733 pass |
| K307 | 25, 29 | k307Red : 746 | eval (`Right.meet`) | k307Twin : 750 pass |
| K307 | 59 | k307bRed : 760 | eval (draft write naming nothing) | k307bTwin : 764 pass |
| K308 | 56 (LawsDefs) | k308Red : 776 | eval (a first key does not take T) | k308Twin : 780 pass |
| K309 | 59 | k309Red : 803 | eval (`[T, T]`) | k309Twin : 807 pass |
| K309 | 59 | k309bRed : 824 | eval (unreached state: an ownership put in by hand) | k309bTwin : 828 pass |
| K311 | 22 (LawsDefs) | k311Red : 847 | eval (`standsOnHandOf` false, `takesT` true) | k311Twin : 854 pass |
| K312 | 32, 54 | k312Red : 866 | eval (`.used`) | k312Twin : 873 pass |
| K313 | 60 | k313Red : 884 | eval (policy holds `(9, 1)` and `(9, 2)`) | k313Twin : 890 pass |
| ne32 | 21 (Q4 b) | ne32Red : 919 | eval (taken, still timed out) | ne32Twin : 923 pass |
| 5th pass | 60 | law60Red : 932 | eval (second person's record taken) | law60Twin : 936 pass |
| 5th pass | 54 | law54Red : 952 | eval (B's item id 500 refused `.live`) | law54Twin : 971 pass |
| 5th pass | 54 | law54bRed : 964 | shape: `itemId : ActId → Nat → Id` | (law54Twin) |
| 5th pass | 59 | law59Red : 987 | eval (`.backed`, `.backed`, `.live`) | law59Twin : 991 pass |

`ne32` is next-edition.md line 32 (`stoppedBySent`), the one line with no row: the ledger's line numbers from 22 to 32 are one above the file's.

## Faults with no guard, and why

- **K269** (law 54, P18): edition 2's `ActId` already holds sender, lane and value (fourth pass), so "act ids that are not plain numbers" holds; what is left of P18 (item ids, the leak through a named id) is law54Red, law54bRed and law59Red.
- **K292** (law 3, `placed`): the break is at a state no history reaches, and no witness of it is in the sources this brief names; a guard on a made-up state would check my own state, not the fault.
- Halves of rows with no guard: K276 and K286, the sign-in way of `:system` (law 5); K280, law 55's lane id; K277, the hidden count, "she can raise it" and layers in a line's read; K281, a narrowing of an ended permission; K295, a lend that hangs on itself (no acyclicity in `State.sound`); K264, the four kinds read through `answers` (no history found where they differ from Q4 b).

## What I assumed

- The law's words are quoted as the ledger's rows quote them, plus `LAWS.md` lines 859-860 for the fifth pass; I did not read the rest of `LAWS.md`.
- `maxLends` is law 44's ceiling (K287), and lane 0 is the lane of every fixture (K286's twin).
- k264Guard and k256Guard hold what edition 2 already does; they bite only if the mend undoes it.

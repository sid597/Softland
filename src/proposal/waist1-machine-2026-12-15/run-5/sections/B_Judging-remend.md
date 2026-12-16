# B_Judging, stage 3 remend (run 5, on `Frozen: 28c5f962`)

Break taken: `B_Judging.aVerdictReadsHerStandingOnlyFromTheIdsItNames: weak`
(both of the breaker's weaknesses of this statement; one checked in Lean, one by hand).

- **Mended (checked break).** The breaker's give of hers on the fixed path (the seat act goes `.taken` -> `.refused .backed`, `firstSeat`'s "nothing on its fixed path") is shut out by a new hypothesis, the table's own word: `(Table.v5.entry it.kind).sits.admits it.place = true`. Law 59: "a verdict reads her standing from those ids and nowhere else"; an item where its kind never sits is no standing of hers.
- **Mended (by-hand break, same statement).** The carve-out `it.kind = .ownership → a.place ≠ .fixed` left out every act on the fixed path (a voice, a challenge). It is now `it.kind = .ownership → ∀ st ∈ a.starts, st.kind ≠ .ownerState`: only an act that starts an owner state, where law 17's `seatsAccount` asks for every live ownership.
- Marked core: 0. For the arbiter: 0.

Pairs (`LawsPairs/B_Judging.lean`, end of `Machine.LawsPairs.B5`, from the empty base via a local `wK`, not `wE`):
(1) the breaker's history: seat act after `firstKey1` taken; with `giveFixed` refused `.backed`; with it on part 5 taken; `giveFixed` fails `admits`, on part 5 passes.
(2) her voice for way 7 after her seat (on the fixed path, no owner state started) with an unseated `ownAdded`: every new hypothesis holds, root differs, verdict `.taken` both ways (now inside the statement); the seat act, which starts an owner state, is moved by `ownAdded` (not `.taken`) and is left out by the new carve-out.
Also a guard that run 4's K338 pair's give sits where a give sits.

Judge: `timeout 900 lake build Machine.Laws.B_Judging Machine.LawsPairs.B_Judging` from `proofs/`: "Build completed successfully (19 jobs)" (second run; the first failed on two of the new guards, which ran on `wE`, the first acts prepended). Only warning: `Reached.lean:283`, an unused simp argument, not this step's.

Assumed, not shown: the breaker's by-hand reading that no other reader of `started` on the judge's path is moved by an added item once it sits where its table row says (`seesItem`'s ownership test is off the judge's path by D13). The prover will find out.

Recorded (rule 7): of the breaker's checked breaks (1): mended 1, marked core 0, to the arbiter 0. The by-hand break of the same statement: mended.

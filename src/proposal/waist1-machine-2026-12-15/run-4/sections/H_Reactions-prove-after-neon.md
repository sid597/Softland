# H_Reactions: prove after neon. Only: storedCodeWritesOnlyWhereItsCauseSat

No file written (nothing closed). LawsCheck's H row is reworded with where it stands. Judge: `timeout 1800 lake build Machine.Proofs.LawsCheck` green (94 proved, 10 false, 17 stuck, of 121).

## Not closed (1)

- **storedCodeWritesOnlyWhereItsCauseSat** (mended to ask `seesPart`): not begun in Lean; budget went to A and J. Worked by hand, the route, against the frozen core:
  - From `Line.answer` taken for a reaction: `causeOk` (`Core.lean:2380`) gives `l.held c.act = some j`, `j.verdict = .taken`, `c.place = some j.act.place`; `caused` in `Backed` (`Core.lean:1572`) gives `a.place = pl ∨ released a started pl`.
  - `released` (`Core.lean:1542`) gives a release `it ∈ stood a started` (so in started, its id among `standsOn`, its holder the sender), payload `.right r` with `pl = .part r.part` and `seesPart (narrowedTo started it r)` (which also gives `r.see`, as each narrowing only meets), and `src = some j`, `find started j = some x`, `rightNow started x pl` seesPart. `liveWith` gives `stands it.id`.
  - Left: (1) an invariant of reached states, by `reached_of_step`: every release hangs, its giver is a person `p`, and `find` of its src is an item `p` holds, of no slot (at the start: `lend_source`, `srcItem_mem`, `take_started`'s giver; kept because `find (S ++ N) j = find S j`); run 3's `RelOk` (`Proofs/Laws/H_Reactions_Proofs.lean:129`) carries its first two parts. (2) `chainLive` monotone in fuel, so the release standing (it hangs on `j`) makes `x` stand; with (1) that is `maySee l.state (.person p) pl`.
  - No counterexample sought; I believe it true.

## Recorded

- Rule 4: none proved false. Rule 5: no proof. Rule 2: no line added to `next-edition.md`.

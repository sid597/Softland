# aClosedLaneStaysReadable (D, law 20, K342): try on the mended core

**Statement.** `Laws/D_Owners.lean:366`, said of every table. **Restatement** (the map's, K342:
the mend is the statement's): the same with `Table.v5` for `t`, `aClosedLaneStaysReadable'`
(scratch file, line 12).

**Run 4's history on the mended core.** Run 4's history starts from `Whole.begin dD`, which is
no reached start in edition 4 (D1), so I rebuilt it as a reached one: `Whole.empty`, the base's
`firstActs`, lane 5 made at the base's newest point, ids picked at lane 5 (same acts, same order:
`hO`, a lend of see of part 5 to person 5 hanging on the lane's "open" (`LANE`), a row, both
owners' voices, the close). Checked by `#eval` (the scratch file's output):
- under `tW` (`Table.v5` with the lend started by any owner): all 8 acts taken; person 5 reads
  1 row before the close, 0 after. Still false of every table, as run 4 said.
- under `Table.v5`: the lend on `LANE` is **refused** (`.backed`), the rest taken; person 5 reads
  0 rows before and after. The history is refused: it does not break the restatement.
- control under `Table.v5`: the lend hung on the ownership `S`: 1 row before and after.

**Verdict: not closed** (not proved, not found false). No other history found: a right (given or
lent) hangs only on a stood item that holds a right (`rightOn` is some only of ownership,
given, lent), on a hand, or on a maker, and the `Table.v5` entries of ownership, hand and maker
do not last `whileSource`, so no right's chain passes through a lane item.
**Where it stuck:** the proof is one invariant of every reached state of `Table.v5`, which needs
`Contract.lean` (`Backed_starts`, `startBacked_hangs`, `judge_taken_backed`), and `Contract.lean`
does not build yet (errors at lines 240, 246, 456, 462), so `reached_of_step` of
`Proofs/Ed3/Reached_Proofs.lean` cannot be imported either. The invariant `I(s)`: every started
item of kind given or lent that hangs has a source `j` whose item `find s.started j` is of kind
ownership, given, lent, hand or maker, and one of those that hangs is a given or a lent. Then the
step is run 3's `stands_end_lanes` (`Proofs/Laws/D_Owners_Proofs2.lean`, the lemma before
`aClosedLaneStaysReadable`): `chainLive` is the same after ending lane items, and the rest of that
proof carries over (`take_started`, `take_ended`, `List.filter_congr`, `maySee`). `find` returns
the first item of an id, so distinct ids are not needed to say that an ended lane id is no chain
node.

Scratch: `proofs/.lake/scratch/try5/aClosedLaneStaysReadable.lean` (runs with
`lake env lean`; no `sorry`; evaluation only, no proof in it).

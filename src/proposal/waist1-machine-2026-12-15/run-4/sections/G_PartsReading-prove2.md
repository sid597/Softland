# G_PartsReading, tier 2 (opus, high): prove report

File: `proofs/Machine/Proofs/Ed3/G_PartsReading_Proofs2.lean`, namespace
`Machine.Proofs.Ed3.G_PartsReading2`. Given: theCodeDoesNotCheckBasedOn and
aVerdictNeverReadsThroughLayers.

**Judge.** From `proofs/`: `timeout 900 lake build Machine.Proofs.Ed3.G_PartsReading_Proofs2`
gave "Build completed successfully (17 jobs)". `grep -nE "sorry|native_decide|axiom"` finds only the
header comment. `lake env lean .lake/scratch/G_PartsReading/Axioms2.lean` (`#print axioms`) gives only
`propext`, `Classical.choice`, `Quot.sound`.

**Proved: theCodeDoesNotCheckBasedOn.** Goes through the contract: yes, for the made ids
(`idsOf_standsOn`, `idsOf_place`). The rest is a congruence of the frozen judge, built function by
function (run 2's `EZBasedOn`, carried to edition 3). `judge_bo`: for any table, base and state, the
verdict on `a.withBasedOn f` equals the verdict on `a` when no item that `a` stands on is a voice
and none covers one exact act as it stands now (`coversExactNow`). The statement's `givesExactRight`
proviso is not used. What edition 3 needed beyond run 2's proof:
- the made ids: `idsOf_wbo` (`t.idsOf (a.withBasedOn f) = (t.idsOf a).withBasedOn g` for a `g` on the made ids, through `madeStarts_bo`);
- the judge's voice check: true for both acts when nothing they stand on is a voice (`allNotVoice`);
- the exact-act test in `startBacked`'s `writeOk`: `writeOk_bo`. An item in `stood` comes from `standsOn`, its `rightNow` covers a part, and `Right.reaches` is `true` for a part cover;
- `holdRow`/`writerOf` (the hold's row keeps its `src`), `timerOnShape (contentOf …)`, `Rule.objects` on a stale rule, and `namesHers`, `placed`, `onKeys`, `firstKey`, `sent`, `outside` and `roots`.
`nextActAt` is not used: the statement holds of every state and table under its proviso.

**Not closed: aVerdictNeverReadsThroughLayers** (its first conjunct; tier 1 proved the second,
`aVerdictNeverReadsThroughLayers_2`). Not begun in Lean in this tier: the budget went to the first
statement. Where it is stuck: same as tier 1. It needs the judge to give the same verdict over
`started ++ extra`. The fuel `started.length + 1` of `rightNow`/`ancestors`/`chainLength`/`rootHolder`
grows with `extra`, so the walks agree only if no lend hangs in a cycle at a reached state.
`Reached_Proofs.lean` gives no invariant for that (I assumed this from tier 1's report and did not
check it again). No break was found (`G_PartsReading-break.md`, a search of 19440 rows). No falsity found.

Proved false: none. Lines added to `next-edition.md`: none. Unreached-state falsities (rule 4):
none. Contract (rule 5): theCodeDoesNotCheckBasedOn yes.

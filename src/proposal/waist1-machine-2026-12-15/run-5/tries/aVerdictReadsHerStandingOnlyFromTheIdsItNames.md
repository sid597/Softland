# Try: `aVerdictReadsHerStandingOnlyFromTheIdsItNames` (B, law 59, K338), on the mended core

**Statement.** `Laws/B_Judging.lean:339`, unchanged since run 4: at a reached lane, one more item of hers
(ownership, give, lend, release or hand) that the act does not name, that nothing hangs on, and that is
counted to another root, leaves `judge Table.v5` as it was. The map's line: "the statement stands" (D13).
No restatement was needed for run 4's history; see below for the one the new break needs.

**Run 4's history on the mended core: refused (it no longer breaks).** `hStand` (person 1 gives person 4
the write of part 5, writes row R1; person 4 ends R1 naming only the write) and the same with `giveSee`
before the end both give `.refused .live`, with and without the see (`#eval`, from the empty base's
`firstActs`, lane 5 made at point 4). D13 (`namesSee`, `judge`'s test of what an act ends) closes
run 4's break; it matches `k338Red` of `Edition4Pairs.lean`.

**Verdict: still false, by another history, checked in Lean.** Law 17 is read from every live ownership of
the state: `seatsAccount` (`Core.lean:1613`), `own.all (seat or ended by the act)`. Lane 5 is made by
person 1 (owner, T 1); her voice names `timerAct` (an owner act, the same one seat, timer 5, standing on
the state `X0` and the voice): taken. Add `extra`, an ownership held by person 1, id fresh and unnamed,
`hangs := false`, `root := .system`: every hypothesis of the statement holds, and the owner act is
`.refused .backed` (`seatsAccount` finds a live ownership that is no seat and not ended). The same state
without `extra` gives `.taken`. `judge` reads her ownership from the state here, not from an id the act names.
- `aVerdictReadsHerStandingOnlyFromTheIdsItNames_false` in the scratch file, `lake env lean`: no error,
  `#print axioms`: `[propext]`. The reached line is shown by `decide +kernel`, as in run 4's proofs; no step
  died by evaluation (0.6 s).

**What it means for the statement (weak, not the core).** Law 59 says her standing is read from the named
ids; law 17 says an owner act accounts for every live ownership. The two meet only at `.ownership`, and the
extended state is no reached state (an ownership that is no seat of the lane's owner state is not
well-made). Smallest fix of the statement, one line: drop `it.kind = .ownership` from the kinds (or add
`∃ os, ... seat of it`; the first is leaner). Not tried: whether the statement without `.ownership` is
provable; I read `judge`/`Backed`/`viewOf`/`refuser` for other readers of her items by holder and found none
(`stood` reads named ids; `countFor` the root, excluded; `deployOpen`, `firstOwner` read other kinds), but
the proof is a congruence of the judge (the same lemma as stuck 2 of the map) and was not begun.

Scratch: `proofs/.lake/scratch/try5/aVerdictReadsHerStanding.lean`.

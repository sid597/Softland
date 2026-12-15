# Section C_StoredCode: prove (first try, sonnet, 40 rounds)

File: `proofs/Machine/Proofs/Laws/C_StoredCode_Proofs.lean`. Judge: `lake build
Machine.Proofs.Laws.C_StoredCode_Proofs` clean, no `sorry`, no axiom.

## Proved (5 of 7)
- `aRunWithinItsBudgetEnds`, `aRunCostsNoMoreThanItsBudget`,
  `aRunGivesTheSameValueEveryTime`, `aLaterEditionRunsOldCodeTheSame`: the four
  Interp statements. They use no constant of the core and go through as they
  stand (run-2 proofs copied from `ADCode.lean`, unchanged in substance).
- `aRuleRefusesOnlyARowOfItsOwnPart`: proved, the new conjunct `∃ n, a.place =
  .part n` included. It holds on the core: a row's entry is `lasts := .untilReplaced`
  (so `startBacked` needs `¬hangs`), `sits := .part`, so `placed` forces a part
  (lemma `row_in_part`). The three rule sources come from `rulesOf` as before.

## Proved false
None found.

## Not closed
- `aStoredRuleCanOnlyRefuse`: second conjunct (one more global rule) is proved as
  the lemma `judge_global` (not stated as the conjunct; `base.map` on an empty base
  is handled). The first conjunct (a fresh rule item in `s.started`) is not tried:
  it needs that `judge` reads nothing of a fresh `.rule` item except through
  `rulesOf` (find, stood, placed, ownerState, countFor, isLatest ... each to be
  shown), a long proof. Not started for budget.
- `aRuleReadsItsPartThroughWhatTheSenderMaySee`: not assembled into the theorem.
  Done as lemmas: `rule_none_says` (the fifth part: objects none = true gives some
  rows with `says`; built from a dummy item, all four rule forms),
  `judge_rule`, `refuser_rule_hit`, `row_in_part`. Left: the first three
  conjuncts (`rulesBySee` rfl; `viewOf` rows probably rfl; the four old facts of
  conjunct 3, old proof in `ADCode.lean` should port) and the last conjunct
  (`judge ≠ .taken`). For the last: needs `3 ≤ levelAt Table.v3 s now a` for an act
  that starts a row (`restsOnSilence` false since a lone row start has no owner
  state; `timerOnShape` false since the content's only start is a row; row level
  3). A first draft of `level_ge3` hit a heartbeat timeout at `simp [Table.v3,
  Table.entry]` (use `rfl`/`decide` for `(Table.v3.entry .row).level = .is 3`).
  Then `refuser = none` contradicts `ruleHit` by `refuser_eq` (in the file).

## Notes for the next file
Helpers in namespace `Machine.Proofs.Laws.CS`: `refuser_eq` (rfl form of the
refuser chain, with `ownersBack`, `limitHit`, `ruleHit`), `refuser_global`,
`judge_global`, `judge_rule`, `refuser_rule_hit`. `split` on `judge`/`refuser`
picks the wrong `if`; case on named conditions with `by_cases` and `simp only [h,
↓reduceIte]`, generalizing `outside` and `os`. No core change needed.

## Second try (opus): `C_StoredCode_Proofs2.lean`, judge clean, no `sorry`, axioms propext/choice/Quot.sound
- `aRuleReadsItsPartThroughWhatTheSenderMaySee`: proved. Conjuncts 1-2 `rfl`; conjunct 3 ported from
  `ADCode.lean` plus `rule_none_says`; the last via `level_ge3` (a row start with a row payload: no
  silence rest since `bySilence` needs one start and `startsState` of a lone row is `none`; no timer-on
  shape since `contentOf` keeps the row; `(Table.v3.entry .row).level = .is 3` by `rfl`; `maxOf_ge`),
  then `judge_taken` (refuser `none`) and `refuser_none_noHit` contradict `ruleHit`.
- `aStoredRuleCanOnlyRefuse`: proved false (`aStoredRuleCanOnlyRefuse_false`). The statement is over
  every state; one may hold an item `{id 1, given, hangs, src 2}` naming the fresh rule's id 2 before it
  is started. An act from `.system` in `.part 0` standing on 1, starting and ending nothing: `.refused
  .live` before (chain of 1 not live), `.refused .code` after storing rule 2 (chain live; empty act).
  Both by `decide +kernel` (`cx_before`, `cx_after`). For the mender: say it of reached states (as
  A_Record/E_Permissions were remended), or add that no item of `s.started` has `src`/`replaces` =
  `it.id`; the positive proof on that form is still the long one (every read of `started` in `judge`
  unchanged by a fresh rule item outside its slot, except `rulesOf`). No core change needed.

## Third try (opus), on the restated form: `C_StoredCode_Proofs3.lean`, judge clean, no `sorry`, axioms propext/choice/Quot.sound
- `C_StoredCode_Proofs2.lean`: only the old form's negation taken out (`cxY`..`cx_after`,
  `aStoredRuleCanOnlyRefuse_false`, its line in the header); it builds again.
- `aStoredRuleCanOnlyRefuse`: still false (`aStoredRuleCanOnlyRefuse_false`, all hypotheses by `decide`).
  New road: `chainLength` walks with fuel `started.length + 1`, so one more item lengthens the
  chain of a lend that hangs on itself (`{id 20, lent, hangs, src 20}`). An agent's draft (first
  owner state held by `.agent 7`, base `makers := [(20, .agent 7, 1)]`, so `outside = [20]` and 20
  need not stand) lends from 20 under `maxLends := some 4`: before, chain 3, `3 + 1 ≤ 4`, `.taken`;
  after storing rule 99 in a fresh slot, chain 4, `.refused .backed` (`cy_before`, `cy_after`).
- No lane reaches it (a lend hangs on an item started before it). For the mender: say it of
  reached states, or add that every item that hangs names one started before it (no cycle);
  then the fuel reads (`chainLength`, `chainLive`, `ancestors` in `seesItem`/`rightNow`/`endBacked`,
  `rootHolder`) give the same on both sides. The other reads of `started` I looked at (filters by
  kind, `find` of ids other than the rule's, `maySee`'s `rightOn` of a rule = none, `findIdx`/
  `dropWhile` positions, voice content ends: rule `endLevel` 0) do not move. The positive proof on
  such a form is still the long one, not started. No change to `Core.lean` asked.

## After neon: the fifth part (2026-12-15)

- `aRuleReadsItsPartThroughWhatTheSenderMaySee`: **proved** with its fifth conjunct, in place in `C_StoredCode_Proofs2.lean`. New lemmas `refuser_rule_ruleHit` (a refuser's `.rule` is a rule hit) and `judge_rule` (`judge`'s `.refused .rule` is the refuser's; the live and backed branches give `.live`, `.backed` or `.code`). The hit's row start, its rule of `rulesOf` (`viewOf`'s rows are `rowsFor` by `rfl`) or global rule (`globalByAct` gives `none`) is the witness. Axioms: propext, Classical.choice, Quot.sound. Judge: `lake build Machine.Proofs.Laws.C_StoredCode_Proofs2 Machine.Proofs.Laws.C_StoredCode_Proofs3` passes.

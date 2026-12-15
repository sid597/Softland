# Fusion and Replay Report (Run 2)

## Scope and Epistemic Tags

**Model boundary (`[checked in Lean]` vs. `main`):** Every theorem in [Fusion.lean](file:///mnt/data/projects/Softland/proofs/Fusion.lean) and `proofs/Fusion/*.lean` is a formal statement connecting two Lean models:
1. the fold machine in [Core.lean](file:///mnt/data/projects/Softland/proofs/Machine/Core.lean), and
2. the point-keyed table store and multi-line event system defined in `proofs/Fusion/`.

Nothing in `Fusion` claims or proves that the Clojure/Rama store currently on `main` implements `Fusion`'s table store (`[worked by hand — not marked certain]`).

**Claim tags:** Every claim in this report is marked either:
- **`[checked in Lean]`** — machine-checked by `lake build Fusion` (Lean `v4.36.0`) with zero `sorry`, zero `axiom`, zero `partial`, zero `opaque`, zero `native_decide`, and zero warnings (depending only on Lean's standard core axioms `propext`, `Quot.sound`, and `Classical.choice`); or
- **`[worked by hand — not marked certain]`** — architectural interpretation, comparison, or proposed store/law remedy outside the Lean theorem statements, explicitly not marked certain.

---

## 1. Build Summary and Architecture

- **Library:** [Fusion.lean](file:///mnt/data/projects/Softland/proofs/Fusion.lean) (16,340 lines across 8 modules, importing only `Machine.Core` from `Machine`) (`[checked in Lean]`):
  - [Query.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Query.lean) (426 lines): Free point-read query monad `Query`, read/write footprints, `RowStep`, universal frame lemmas, and disjoint-footprint commutation.
  - [Tables.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Tables.lean) (1,736 lines): 27 point-keyed `LaneKey` row families, 2 versioned `BaseKey` snapshot families (`PolicyScalars`, `PersonStanding`), intra-act write overlay (`readOverlay`, `putWrite`), point-read judge (`tableJudge`, `tableAnswer`), step updates (`laneStepQuery`, `TableLine.step`, `tableBaseStep`), and boundedness definitions (`actSize`, `stepReads`, `stepWrites`, `stepWork`, `ActBounded`).
  - [FoldSpec.lean](file:///mnt/data/projects/Softland/proofs/Fusion/FoldSpec.lean) (657 lines): Exact fold specification `foldLaneVal` for every row key, `MatchesFold`, and `tableWf` (`wf_v3`, `wf_page`).
  - [Invariants.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Invariants.lean) (477 lines): Reachable fold-state well-formedness (`PrefixChain`, `StateWf`) proving unique item IDs and well-founded lend chains along taken histories.
  - [Updates.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Updates.lean) (2,685 lines): Preservation of `MatchesFold` across every `start*` and `pushEndWrites` row update, plus `BaseMatches` for incremental Base policy snapshots.
  - [Proofs.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Proofs.lean) (2,559 lines): Query-by-query equivalence (`tableJudge_eq_judge`, `tableAnswer_eq_answer`) and full-history fusion (`fusion_run`, `fusion_verdicts`, `fusion_tables`, `fusion_replies`, `fusion_runBase`).
  - [Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean) (4,467 lines): Intra-lane commutation from `RowStep.commute_of_disjoint`, positive constant-work bounds under `Table.v3`, and universal (`∀ n : Nat`) unboundedness and fold-vs-table separation theorems.
  - [Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean) (3,315 lines): Multi-line + Base + core-runner transition system `sysEventStep`, pairwise cross-component commutation derived from `RowStep.commute_of_disjoint`, runner/reaction idempotence, full interleaving confluence (`replay_interleaving_confluence`), equivalence to `Machine/Core.lean` (`replay_matches_fold_machine`), and sharpness counterexamples.

---

## 2. The Table Store and Definition of Boundedness

### Point-keyed tables (`[checked in Lean]`)

In [Tables.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Tables.lean#L257-L338), the judge's state is decomposed into point-readable keys `TableKey = LaneKey ⊕ BaseKey`:

1. **`LaneKey` (27 row families per line):**
   - *Item & lend-chain rows:* `.item id` (`Option Item`), `.itemMeta id` (`Option (Party × Nat)` storing `(rootHolder, chainDepth)` at start time), `.ended id` (`Bool`), `.actHeld actId` (`Option Judged`), `.hasItems` (`Bool`).
   - *Place & cell rows:* `.slotLatest (place, slot)` (`Option Item`), `.rowReplaced (place, row)` (`Bool`), `.cellLive (place, row, col)` (`CellState`: `.empty`, `.single id`, `.multi`), `.rowCount place` (`Nat`), `.limit place` (`Option Nat`), `.reached place` (`Stamp`), `.quota (rootPerson, place)` (`Nat`).
   - *Rule & right index rows:* `.placeRuleSlots place` (`List (Option (Nat × Nat))`), `.slotRule (place, slot)` (`Option Rule`), `.rightsByHolderPart (holder, place)` (`List Id`).
   - *Fixed-place governance rows:* `.ownerState` (`Option (Id × OwnerState)`), `.openItem` (`Option Item`), `.laneItem` (`Option Item`), `.transferItem` (`Option Item`), `.closingId` (`Option Id`), `.challenge targetPerson` (`Option Nat`, earliest open challenge timestamp against `targetPerson`).
   - *Base-line materialization rows (used when a line is Base):* `.baseWays`, `.baseMaxLends`, `.baseCap`, `.baseGlobalRules`, `.baseLanesByRight`, `.personSignedIn person`, `.liveKeys person`, `.personMakers person`.
2. **`BaseKey` (2 versioned snapshot families at Base point `pt : Nat`):**
   - `.policy pt` (`PolicyScalars`: person-independent scalars `ways`, `maxLends`, `cap`, `globalRules`, `lanesByRight` at Base index `pt`).
   - `.person pt p` (`PersonStanding`: person `p`'s `signedIn`, `keys`, and `makersFor` at Base index `pt`).

Within a single act, `laneStepQuery` ([Tables.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Tables.lean#L1549)) judges the act via `tableAnswer` and, when `.judged .taken`, folds `pushStartWrites` over `a.starts` and `pushEndWrites` over `a.ends` using `readOverlay` / `putWrite` ([Tables.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Tables.lean#L84-L102)) so multiple starts/ends in the same act see preceding writes of that act while emitting a deduplicated list of `RowWrite`s (`[checked in Lean]`).

### What "bounded" counts, and against what (`[checked in Lean]`)

In [Tables.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Tables.lean#L1702-L1736):
- **`actSize a : Nat`** ([Tables.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Tables.lean#L1705)) counts the syntactic payload of one act `a`:
  $$1 + |a.\text{starts}| + |a.\text{ends}| + |a.\text{standsOn}| + \sum_{st \in a.\text{starts}} \text{contentSize}(st.\text{payload}),$$
  where `contentSize` adds `|os.seats|` for `.owners os` and `|under|` for `.names _ under`. It depends **only** on the act `a`, never on history length or table size (`[checked in Lean]`).
- **`stepReads t bt tl a : Nat`** ([Tables.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Tables.lean#L1714)) is `((laneStepQuery t a).reads (tableEnv bt tl)).length`: the exact number of `Query.read` row lookups performed during both judging and row-write generation (`[checked in Lean]`).
- **`stepWrites t bt tl a : Nat`** ([Tables.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Tables.lean#L1719)) is `((laneStepQuery t a).writes (tableEnv bt tl)).length`: the exact number of `RowWrite`s emitted (`[checked in Lean]`).
- **`stepWork t bt tl a : Nat`** ([Tables.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Tables.lean#L1724)) is `stepReads t bt tl a + stepWrites t bt tl a` (`[checked in Lean]`).
- **`ActBounded t P : Prop`** ([Tables.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Tables.lean#L1732)) states that there exists a function `bound : Nat → Nat` depending **only** on `actSize a` such that for every reachable configuration `(bt, tl)` satisfying `P bt tl` and every act `a`, `stepWork t bt tl a ≤ bound (actSize a)` (`[checked in Lean]`).

---

## 3. Theorems Proved, in Plain Words

Every theorem below is **`[checked in Lean]`**.

### A. Footprints and Universal Frame Lemma ([Query.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Query.lean))

1. **`Query.frame`** ([Query.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Query.lean#L188)): If two table states `env₁` and `env₂` agree on every key in a query `q`'s read footprint `q.reads env₁`, then `q.eval env₁ = q.eval env₂` and `q.reads env₁ = q.reads env₂`.
2. **`Query.eval_mapKeys`** & **`Query.reads_mapKeys`** ([Query.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Query.lean#L208-L216)): Embedding a sub-query into a larger key space via `Query.mapKeys` evaluates identically against the projected sub-environment and maps its read footprint functorially by `List.map`.
3. **`applyEnv_frame`** ([Query.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Query.lean#L262)): Applying a list of row writes `ws` leaves every key `k ∉ ws.map (·.1)` unchanged.
4. **`applyEnv_comm`** ([Query.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Query.lean#L321)): Two write batches `ws₁` and `ws₂` whose written keys are disjoint commute on every environment (`applyEnv (applyEnv env ws₁) ws₂ = applyEnv (applyEnv env ws₂) ws₁`).
5. **`RowStep.frame`** ([Query.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Query.lean#L368)): For any transition `s : RowStep K V α`, if two states agree on `s.rdFootprint env₁`, then `s` returns the exact same answer (`s.answer`), emits the exact same row writes (`s.writes`), and reads the exact same keys (`s.rdFootprint`) in both states.
6. **`RowStep.write_frame`** ([Query.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Query.lean#L378)): Any key outside `s.wrFootprint env` has the exact same value in `s.exec env` as in `env`.
7. **`RowStep.commute_of_disjoint`** ([Query.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Query.lean#L389)): If `s₁`'s write footprint at `env` is disjoint from `s₂`'s read footprint at `env`, `s₂`'s write footprint at `env` is disjoint from `s₁`'s read footprint at `env`, and `s₁` and `s₂`'s write footprints at `env` are disjoint from each other, then executing `s₁` then `s₂` produces the exact same resulting state, and the exact same per-step answers, as executing `s₂` then `s₁`.

### B. Fold Specification, Invariants, and Fusion ([FoldSpec.lean](file:///mnt/data/projects/Softland/proofs/Fusion/FoldSpec.lean), [Invariants.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Invariants.lean), [Updates.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Updates.lean), [Proofs.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Proofs.lean))

8. **`wf_v3`** & **`wf_page`** ([FoldSpec.lean](file:///mnt/data/projects/Softland/proofs/Fusion/FoldSpec.lean#L114-L116)): Both `Table.v3` and `Table.page` satisfy the structural table well-formedness predicate `tableWf`.
9. **`cellLive_eq_single_iff`** ([FoldSpec.lean](file:///mnt/data/projects/Softland/proofs/Fusion/FoldSpec.lean#L307)), **`foldSlotRules_eq_filtered`** ([FoldSpec.lean](file:///mnt/data/projects/Softland/proofs/Fusion/FoldSpec.lean#L404)), **`foldGlobalRules_eq_filtered`** ([FoldSpec.lean](file:///mnt/data/projects/Softland/proofs/Fusion/FoldSpec.lean#L503)), **`minChallengeTime_any_le`** ([FoldSpec.lean](file:///mnt/data/projects/Softland/proofs/Fusion/FoldSpec.lean#L596)): Exact algebraic equivalences connecting cell-uniqueness states, active per-slot rule maps, global rules, and earliest open challenge timestamps to `Machine/Core.lean`'s list scans.
10. **`PrefixChain.chain_props`** ([Invariants.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Invariants.lean#L133)), **`PrefixChain.rootHolder_snoc_old`** ([Invariants.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Invariants.lean#L376)), **`PrefixChain.chainLength_snoc_old`** ([Invariants.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Invariants.lean#L427)): In any well-formed state, item IDs are unique (`PrefixChain.nodup`), every `.lent` item points strictly backward to an older right item, and appending new items never alters the `rootHolder` or `chainLength` of existing items.
11. **`pushStartWrites_matches`** & **`pushEndWrites_matches`** ([Updates.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Updates.lean#L1365-L1459)): Each single item start and item end updates all 27 `LaneKey` families in exact lockstep with `foldLaneVal`.
12. **`ofState_matchesFold`** ([Updates.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Updates.lean#L2020)) & **`ofBaseRecord_matches`** ([Updates.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Updates.lean#L2469)): Materializing initial `LaneTables` from any `PrefixChain` bootstrap state `s` satisfies `MatchesFold`, and materializing `BaseTables` from any `BaseRecord` satisfies `BaseMatches`.
13. **`pushSnapshot_matches`** ([Updates.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Updates.lean#L2558)) & **`tableInitBase_matches`** ([Updates.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Updates.lean#L2629)): Appending one Base policy snapshot by writing `PolicyScalars` and only newly/previously active persons' `PersonStanding` rows preserves `BaseMatches` for all points and all persons.
14. **`tableJudge_eq_judge`** ([Proofs.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Proofs.lean#L1650)) & **`tableAnswer_eq_answer`** ([Proofs.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Proofs.lean#L1699)): For every `tableWf` table, matching environment, well-formed state, and act `a`, the point-read judge `tableJudge` and pre-judge `tableAnswer` return the exact same `Verdict` and `Answer` as `Machine/Core.lean`'s `judge` and `Line.answer`.
15. **`take_preserves_stateWf`** ([Proofs.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Proofs.lean#L1769)): Whenever `Line.answer t base l a = .judged .taken` on a `StateWf` state `l.state`, `l.state.take a (judgingPoint t l.state a)` preserves `StateWf`.
16. **`step_fusion`** ([Proofs.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Proofs.lean#L2225)) & **`fusion_runFrom`** ([Proofs.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Proofs.lean#L2259)): One step — and by induction any finite history — preserves `MatchesFold`, `StateWf`, and record equality between `TableLine.step` and `Line.step`.
17. **`fusion_run`** ([Proofs.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Proofs.lean#L2282)), **`fusion_verdicts`** ([Proofs.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Proofs.lean#L2290)), **`fusion_tables`** ([Proofs.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Proofs.lean#L2297)), **`fusion_replies`** ([Proofs.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Proofs.lean#L2305)): For every `tableWf` table `t`, `BaseRecord` `base`, `StateWf` initial state `s`, and history `h : List Act`:
    - `(tableRun t base s h).record = (run t base s h).record`,
    - `(tableRun t base s h).verdicts = (run t base s h).verdicts`,
    - `∀ k : LaneKey, (tableRun t base s h).tables.get k = foldLaneVal t (run t base s h) k`, and
    - `tableReplies t base s h = replies t base s h`.
18. **`tableBaseStep_fusion`** ([Proofs.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Proofs.lean#L2433)) & **`fusion_runBase`** ([Proofs.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Proofs.lean#L2503)): For every `tableWf` table `t`, `StateWf` Base bootstrap state `s`, and Base history `h : List Act`, running Base on incremental `LaneTables` + `BaseTables` produces the exact same Base record, matches `foldLaneVal` on every `LaneKey`, and matches `PolicyScalars.ofPolicy` and `PersonStanding.ofPolicy` at every Base point against `runBase t s h`.
19. **`fusion_run_v3_empty`**, **`fusion_replies_v3_empty`**, **`fusion_runBase_v3_empty`**, **`fusion_run_page_empty`** ([Proofs.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Proofs.lean#L2541-L2555)): Direct specializations of the fusion theorems to `Table.v3` and `Table.page` from empty state `{}`.

### C. Intra-Lane Commutation, Positive Bounds, and Unboundedness Witnesses ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean))

20. **`same_lane_disjoint_footprints_commute`** ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L544)): For any two acts `a₁, a₂` on the **same** lane whose `laneStepQuery` read/write footprints are mutually disjoint at `(bt, tl)`, `TableLine` produces identical `LaneTables` and identical per-act answers in either order (`a₁` then `a₂`, or `a₂` then `a₁`), derived directly from `RowStep.commute_of_disjoint`.
21. **`disjoint_part_appends_commute_v3`** ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L1496)): For **every** `BaseRecord` `base`, **every** prefix history `h : List Act` under `Table.v3`, any two distinct parts `p₁ ≠ p₂`, distinct senders, distinct row IDs, and distinct cell coordinates where neither part has a quota `limit` or active `placeRuleSlots`, appending a row to `.part p₁` and appending a row to `.part p₂` have provably disjoint footprints and commute on `LaneTables` and answers.
22. **`disjoint_parts_row_writes_commute`** ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L1653)): Concrete executable instance of `same_lane_disjoint_footprints_commute` on a reachable `Table.v3` lane with two parts, where both acts are `.judged .taken` and commute to identical `LaneTables`.
23. **`stepWork_duplicate_id_eq_one`** ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L1740)) & **`stepWork_bad_person_id_v3_eq_one`** ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L1773)): Every duplicate act ID (`!a.idOk = false`, `actHeld` hit) performs `stepWork = 1` (1 point read, 0 writes), and every act with an unowned sender ID (`!a.idOk = true`) performs `stepWork = 0` or `1` (`stepReads = 0`), independent of history length.
24. **`v3_chainLength_le_eight`** ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L2092)) & **`v3_tableStands_reads_le_twenty`** ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L2141)): Across **every** reachable `Table.v3` history `h` from empty state `{}` (for any `BaseRecord`), every started item has `chainLength ≤ 8` (enforced by `maxChain = some 8` and stored `itemMeta`), and `tableStands` performs at most `20` table reads (`≤ 2 * 9 + 2`).
25. **`unbounded_lend_chain_page`** ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L2457)) & **`not_actBounded_page`** ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L2619)): Under `Table.page` (`maxChain = none`), `∀ n : Nat`, a reachable `n`-lend chain causes a constant-size probe act (`actSize = 2`) to perform `stepReads > n` (and `stepWork > n`), proving `¬ ActBounded Table.page ReachablePage`.
26. **`unbounded_dead_lends_maySee_v3`** ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L3172)) & **`not_actBounded_v3_from_empty`** ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L3557)): Under `Table.v3` starting from empty `{}` (`ReachableV3`), `∀ n : Nat`, repeatedly giving, lending to a reader, and ending only the parent `.given` right leaves `n` dead `.lent` items in `rightsByHolderPart`, forcing a constant-size blind write (`actSize = 2`, checking `maySee`) to perform `stepReads > n`, proving `¬ ActBounded Table.v3 ReachableV3`.
27. **`unbounded_rule_slots_v3`** ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L3835)): Under `Table.v3` from empty `{}`, `∀ n : Nat`, installing `n` rules in distinct slots `some (i + 1, 0)` on `.part 1` causes a constant-size taken row act (`actSize = 2`) to evaluate all `n` active rules and perform `stepReads > n`.
28. **`lawfulState_unbounded_seats_v3`** ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L4205)): Under `Table.v3`, `∀ n : Nat`, there is a `StateWf` lane state with `n` distinct owner seats on which a constant-size probe act (`actSize = 1`) on `.fixed` performs `stepReads > n`.
29. **`unbounded_challenges_fold_vs_table_v3`** ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L4415)): Under `Table.v3`, `∀ n : Nat`, a reachable history of `n` challenges against an owner grows `Core.openChallenges` to length `≥ n`, whereas `Fusion`'s `tableJudge` reads `.challenge p` in `O(1)` (`stepReads ≤ 25` for all `n`).

### D. Multi-Line, Base, and Core Runner Replay ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean))

30. **`tableJudgingPoint_base_le`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L549)) & **`laneStepQuery_baseReads_le`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L571)): Every `BaseKey` read by `laneStepQuery t a` has Base snapshot index `≤ max a.stamp.base (reached a.place).base`.
31. **`stampReaction_idOk`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L695)): Every reaction act stamped by the core's runner (`stampReaction`) carries a deterministic ID `(Party.reaction spec.reactionId, srcLid * 2^32 + idx * 2^16 + k)` owned by its reaction sender (`idOk = true`).
32. **`baseStep_rdFootprint_in`**, **`baseStep_wrFootprint_in`**, **`laneStep_rdFootprint_in`**, **`laneStep_wrFootprint_in`**, **`runnerStep_rdFootprint_in`**, **`runnerStep_wrFootprint_in`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L1038-L1134)): Tight read and write footprint enclosures for `.base a`, `.lane lid a`, and `.runner srcLid idx` steps of `sysEventStep`.
33. **`commute_diff_lanes`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L1152)): Steps on distinct lanes `lid₁ ≠ lid₂` have disjoint read/write footprints and commute (`execEvent`), proved directly from `RowStep.commute_of_disjoint`.
34. **`commute_base_and_lane`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L1187)): When a lane act's effective Base judging point `max aL.stamp.base (env (.lane lid (.reached aL.place))).base` is strictly below `env .baseTip`, `.base aB` (which writes snapshots only at `env .baseTip` and `.baseLine` / `.baseTip` / `.baseRecord` / `.baseActivePersons`) and `.lane lid aL` have disjoint footprints and commute, proved directly from `RowStep.commute_of_disjoint`.
35. **`commute_runner_and_base`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L1217)), **`commute_runner_and_lane`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L1244)), **`commute_diff_runners`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L1273)): Whenever `.runner srcLid idx` points to an already-recorded entry (`idx < env (.laneRecLen srcLid)`), it commutes with every `.base a` step, every `.lane lid a` step (even on `srcLid` itself, since `.lane` appends only at index `env (.laneRecLen srcLid) > idx`), and every other `.runner src₂ idx₂` with `(srcLid, idx) ≠ (src₂, idx₂)`, all proved directly from `RowStep.commute_of_disjoint`.
36. **`runner_step_idempotent`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L1307)): Firing `.runner srcLid idx` twice in a row equals firing it once (`execEvent (execEvent env (.runner srcLid idx)) (.runner srcLid idx) = execEvent env (.runner srcLid idx)`).
37. **`reaction_redelivery_idempotent`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L1335)): Under any table with `idsOnce = true` (including `Table.v3`), re-delivering an already-recorded reaction act `r` (`r.idOk = true`, `env (.lane dst (.actHeld r.id)) = some j`, `j.act.sent = r.sent`) is a strict state no-op (`execEvent env (.lane dst r) = env`) and replies `.again j.verdict`, proved via `RowStep.write_frame`.
38. **`execEvent_preserves_sysReady`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L1618)), **`execTrace_bubble_base`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L1807)), **`execTrace_bubble_lane`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L1892)): Any `SysReady` event preserves Base tip monotonicity, lane record lengths, and lane `reached.base < baseTip` invariants; consequently any `.base b` event can be bubbled past any causally independent prefix of non-base events, and any `.lane lid a` event can be bubbled past events of other lanes and runners.
39. **`replay_matches_fold_machine`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L2911)): For **every** `tableWf` table `t`, `StateWf` Base bootstrap state `baseInit`, family of `StateWf` lane initial states `laneInit : Nat → State`, reaction specification `outboxFor`, and `ValidInterleaving` trace `tr`:
    - the Base record `(execTrace t outboxFor env₀ tr) .baseRecord` equals `(runBase t baseInit (projBase tr)).1.record`; and
    - for every lane `lid : Nat`, the lane's record `extractLaneRecord (execTrace t outboxFor env₀ tr) lid` equals `(run t (runBase t baseInit (projBase tr)).2 (laneInit lid) (projLane lid tr)).record`.
40. **`replay_interleaving_confluence`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L3162)) & **`replay_interleaving_confluence_v3_empty`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L3195)): Any two valid interleavings `tr₁` and `tr₂` with the same Base projection (`projBase tr₁ = projBase tr₂`) and the same per-lane projections (`∀ lid, projLane lid tr₁ = projLane lid tr₂`) — regardless of how Base acts, lane acts across arbitrarily many lanes, and duplicate or reordered `.runner` firings are interleaved — produce the **exact same Base record** and **exact same record on every lane `lid`**.
41. **`premature_base_point_changes_record`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L3256)): Sharpness witness under `Table.v3`: if a lane act stamped with `base := 1` is judged *before* Base point `1` exists (violating Law 5), the lane refuses the act, whereas judging it after Base point `1` exists takes the act — yielding different lane records despite identical per-line projections.
42. **`same_lane_reorder_changes_record`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L3298)): Sharpness witness under `Table.v3`: swapping two causally dependent acts on the same lane (making the lane vs. giving a right in it) changes the lane's verdicts from `[.taken, .taken]` to `[.refused .unbacked, .taken]`.

---

## 4. Universal Theorems vs. Concrete Witness Examples

### Proved universally for every history / trace / bound `n` (`[checked in Lean]`)

- **All fusion theorems:** `fusion_run`, `fusion_verdicts`, `fusion_tables`, `fusion_replies`, `fusion_runBase` hold universally for **every** `h : List Act`, **every** `tableWf` table `t` (including `Table.v3` and `Table.page`), **every** `BaseRecord`, and **every** `StateWf` bootstrap state (`[checked in Lean]`).
- **All frame and commutation theorems:** `Query.frame`, `RowStep.frame`, `RowStep.write_frame`, `RowStep.commute_of_disjoint`, `same_lane_disjoint_footprints_commute`, `disjoint_part_appends_commute_v3`, `commute_diff_lanes`, `commute_base_and_lane`, `commute_runner_and_base`, `commute_runner_and_lane`, `commute_diff_runners`, `runner_step_idempotent`, `reaction_redelivery_idempotent` hold universally for all environments, tables, acts, and histories meeting their hypotheses (`[checked in Lean]`).
- **All replay confluence theorems:** `replay_matches_fold_machine`, `replay_interleaving_confluence`, and `replay_interleaving_confluence_v3_empty` hold universally for **all** finite traces `tr, tr₁, tr₂ : List SysEvent`, **all** lane counts (`∀ lid : Nat`), and **all** runner outbox specifications (`[checked in Lean]`).
- **All positive bounds and unboundedness theorems:** `stepWork_duplicate_id_eq_one`, `stepWork_bad_person_id_v3_eq_one`, `v3_chainLength_le_eight`, `v3_tableStands_reads_le_twenty`, `unbounded_lend_chain_page`, `not_actBounded_page`, `unbounded_dead_lends_maySee_v3`, `not_actBounded_v3_from_empty`, `unbounded_rule_slots_v3`, `lawfulState_unbounded_seats_v3`, and `unbounded_challenges_fold_vs_table_v3` are all universally quantified (`∀ h` or `∀ n : Nat`) (`[checked in Lean]`).

### Proved as concrete executable witness examples (`[checked in Lean]`)

Only three theorems are existential/counterexample witnesses evaluated on concrete acts and states (using `decide`, never `native_decide`):
1. `disjoint_parts_row_writes_commute` ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L1653)) — paired with the universally quantified `disjoint_part_appends_commute_v3` ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L1496)) (`[checked in Lean]`).
2. `premature_base_point_changes_record` ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L3256)) — counterexample showing Law 5's base-point existence precondition cannot be dropped (`[checked in Lean]`).
3. `same_lane_reorder_changes_record` ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L3298)) — counterexample showing per-lane ordering cannot be dropped when footprints overlap (`[checked in Lean]`).

---

## 5. Open or Unproved Goals

**None (`[checked in Lean]`).** Every target theorem and helper lemma in `Fusion` is completely proved, with zero unproved `Prop` stubs and zero `sorry`s.

---

## 6. Which Interleavings Are Meant, and What Is Assumed of Base Points

### System events and projections (`[checked in Lean]`)

In [Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L779-L876), a global execution schedule is a finite trace `tr : List SysEvent` over three kinds of transitions:
1. **`SysEvent.base a`** — Base judges act `a` (stamping `a.stamp.base := env .baseTip` when `t.baseAtOwnPosition = true`, as in `Table.v3`), updates Base's own `LaneKey` rows and `.baseRecord`, writes immutable Base snapshot rows `.policy L` and `.person L p` at `L = env .baseTip`, and advances `.baseTip` to `L + 1`.
2. **`SysEvent.lane lid a`** — Lane `lid : Nat` judges act `a` (which may be either an external act or a reaction act stamped by the core's runner), updates only `(.lane lid k)` rows, and if judged appends `some j` at `.laneRec lid idx` and increments `.laneRecLen lid`.
3. **`SysEvent.runner srcLid idx`** — The core's runner reads `.laneRec srcLid idx`; if `some j` with `j.verdict == .taken`, it stamps outgoing reaction acts via `stampReactions outboxFor srcLid idx j` and writes `.runnerOutbox srcLid idx`.

For any trace `tr`:
- **`projBase tr : List Act`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L867)) extracts the ordered list of acts in `.base a` events.
- **`projLane lid tr : List Act`** ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L872)) extracts the ordered list of acts in `.lane lid a` events for lane `lid`.

Two traces `tr₁` and `tr₂` represent **interleavings of the same per-line histories** when `projBase tr₁ = projBase tr₂` and `∀ lid, projLane lid tr₁ = projLane lid tr₂`. Note that `.runner srcLid idx` events may appear in completely different counts and positions in `tr₁` and `tr₂` (`[checked in Lean]`).

### Preconditions on each step (`SysReady` / `ValidInterleaving`, `[checked in Lean]`)

`ValidInterleaving t env tr` ([Replay.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Replay.lean#L1359-L1375)) holds when at each step `ev` in `tr`, the current state `env` satisfies `SysReady t env ev`:
1. **For `.lane lid a` (Law 5 — base-point existence):**
   - `a.stamp.base < env .baseTip`: the base point stamped on `a` already exists in Base when `a` is judged; and
   - `(env (.lane lid (.reached a.place))).base < env .baseTip`: the Base watermark already reached at `a.place` is also below `env .baseTip`. (At initialization `initSysEnv` sets `env₀ .baseTip = 1` for Base's bootstrap snapshot `0` and all initial `reached.base = 0 < 1`; `execEvent_preserves_sysReady` proves inductively that every valid step preserves `(reached p).base < env .baseTip` for every lane and place.)
2. **For `.base a`:**
   - When `t.baseAtOwnPosition = true` (including `Table.v3`), **no assumption** on `a.stamp.base` is needed (`True`), because Base stamps its own position `L = env .baseTip` (Law 7 / L2) and reads only snapshots `< L` (`min pt (L - 1)`).
   - When `t.baseAtOwnPosition = false` (e.g. `Table.page`), `a.stamp.base < env .baseTip`.
3. **For `.runner srcLid idx`:**
   - `idx < env (.laneRecLen srcLid)`: the runner fires only on a record index `idx` that `srcLid` has already judged.

Why this makes Base and lanes commute (`[checked in Lean]`): By `laneStepQuery_baseReads_le`, judging `.lane lid a` reads Base snapshots only at indices `≤ max a.stamp.base (reached a.place).base < env .baseTip`. Meanwhile `.base aB` writes Base snapshots **only** at index `env .baseTip` and never mutates snapshots `< env .baseTip`. Thus their read/write footprints on `SysKey` are disjoint, and `RowStep.commute_of_disjoint` yields `commute_base_and_lane` without re-proving judge internals (`[checked in Lean]`).

**Note on reaction delivery (`[worked by hand — not marked certain]`):** In `Replay.lean`, `.runner srcLid idx` populates `.runnerOutbox srcLid idx` (stamping each reaction act with `base := j.at.base`, which already satisfies `< env .baseTip`), while delivery of a stamped reaction act `r` to its destination lane `dst` appears in the trace as a `.lane dst r` event (so its arrival position relative to other acts on `dst` is part of `projLane dst tr`, matching Law 3's rule that lanes have no cross-lane order until acts arrive at a target lane). Re-firing `.runner` is idempotent (`runner_step_idempotent`, `[checked in Lean]`), and re-delivering an already-judged reaction act `r` is a state and record no-op (`reaction_redelivery_idempotent`, `[checked in Lean]`).

---

## 7. Where the Fold Cannot Be Bounded, and What Would Bound It

`Fusion/Bounds.lean` separates two phenomena:
- **Type I (Fold scan already eliminated by `Fusion`'s tables):** `Machine/Core.lean` scans full history, while `Fusion`'s point-keyed tables bound the work under `Table.v3`.
- **Type II (Intrinsic unboundedness in `Machine/Core.lean`'s semantics even at `Table.v3`):** Even with point-keyed tables, `Machine/Core.lean` requires inspecting an unbounded set of live/unreaped items on a reachable `Table.v3` history, so **no** faithful point-read table store can satisfy `ActBounded Table.v3 ReachableV3` unless the store maintains richer materialized indexes or `Code`/laws add a ceiling.

| # | Mechanism | Status in `Core.lean` fold | Status in `Fusion` tables at `Table.v3` | Lean theorem (`∀ n : Nat` / `∀ h`) |
|---|---|---|---|---|
| 1 | Open challenges (`timedOut`) | Unbounded `Θ(n)` scan of `started` (`[checked in Lean]`) | **Bounded `O(1)`** (1 read of `.challenge p : Option Nat`, `stepReads ≤ 25`) (`[checked in Lean]`) | `unbounded_challenges_fold_vs_table_v3` ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L4415)) |
| 2 | Lend-chain walk (`stands`, `rootHolder`, `chainLength`) | Unbounded `Θ(n)` when `maxChain = none` (`Table.page`); `O(maxChain)` at `Table.v3` (`[checked in Lean]`) | **Bounded `≤ 20` reads** at `Table.v3` (`maxChain = some 8` + stored `.itemMeta`); unbounded at `Table.page` (`[checked in Lean]`) | `v3_chainLength_le_eight` ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L2092)), `v3_tableStands_reads_le_twenty` ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L2141)), `unbounded_lend_chain_page` ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L2457)), `not_actBounded_page` ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L2619)) |
| 3 | Dead-parent `.lent` items in ambient `maySee` | Unbounded `Θ(n)` scan (`[checked in Lean]`) | **Unbounded `stepReads > n`** for `actSize = 2` (`¬ ActBounded Table.v3 ReachableV3`) (`[checked in Lean]`) | `unbounded_dead_lends_maySee_v3` ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L3172)), `not_actBounded_v3_from_empty` ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L3557)) |
| 4 | Distinct active `.rule` slots on one place (`refuser`) | Unbounded `Θ(n)` scan (`[checked in Lean]`) | **Unbounded `stepReads > n`** for `actSize = 2` (`[checked in Lean]`) | `unbounded_rule_slots_v3` ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L3835)) |
| 5 | `OwnerState.seats` fanout (`tBacked`, `bySilence`, `maySee`, `giverByName`) | Unbounded `Θ(n)` scan (`[checked in Lean]`) | **Unbounded `stepReads > n`** for `actSize = 1` on `StateWf` (`[checked in Lean]`) | `lawfulState_unbounded_seats_v3` ([Bounds.lean](file:///mnt/data/projects/Softland/proofs/Fusion/Bounds.lean#L4205)) |

### Details and what the store or laws would have to keep to bound each

1. **Open challenges (`unbounded_challenges_fold_vs_table_v3`):**
   - *Why the fold scans (`[checked in Lean]`):* `Core.openChallenges` filters all `.challenge` items in `started` not in `ended` targeting person `p`, then checks `.any (now.time ≥ it.stamp.time + wait)`.
   - *How `Fusion` bounds it (`[checked in Lean]`):* Because `∃ it, now.time ≥ it.stamp.time + wait` is equivalent to `now.time ≥ (min_it it.stamp.time) + wait` (`minChallengeTime_any_le`), storing only the minimum open challenge timestamp in `LaneKey.challenge p : Option Nat` reduces `tableTimedOut` to 1 point read (note: when challenges can be ended individually, maintaining the minimum on end requires storing the active challenge timestamps or a min-multiset per challenged owner; under `Table.v3`, challenges end only when `.ownerState` is replaced, which wipes all open challenges at once — `startGov` resets `.challenge` on `.ownerState` replacement, `[checked in Lean]`).

2. **Lend chains (`unbounded_lend_chain_page` vs. `v3_tableStands_reads_le_twenty`):**
   - *Why `Table.page` is unbounded and `Table.v3` is bounded (`[checked in Lean]`):* With `maxChain = none` (`Table.page`), an `n`-hop lend chain requires `> n` `.item` and `.ended` reads to verify `stands` because an ancestor `n` hops up might have ended. Under `Table.v3`, `Code.maxChain = some 8` rejects any `.lent` start whose parent has `chainDepth ≥ 8`, and `Fusion` materializes `(rootHolder, chainDepth)` in `LaneKey.itemMeta id` at start time, bounding `tableRootHolder` and `tableChainLength` to 1 read and `tableStands` to `≤ 20` reads (`[checked in Lean]`).
   - *If `maxChain` were removed (`[worked by hand — not marked certain]`):* Bounding `stands` without a chain-depth cap would require materializing each right's ancestor ID list at start time (still proportional to chain depth) or eagerly propagating ancestor revocation downward along `parent → children` edges — which shifts work to revocation fanout unless fanout per right is also capped.

3. **Dead-parent `.lent` accumulation in ambient `maySee` (`unbounded_dead_lends_maySee_v3`, `not_actBounded_v3_from_empty`):**
   - *Why it is unbounded at `Table.v3` (`[checked in Lean]`):* When Alice starts a `.given` right `g`, lends `l` from `g` to Bob, and then **ends `g` without ending `l`**, `l` is dead (`stands` is `false`), yet `l.id ∉ ended`. Repeating this `n` times accumulates `n` dead `.lent` IDs in Bob's `(Bob, part)` right index. Unlike write backing (which only checks rights explicitly cited in `a.standsOn`, capped at `maxCauses = 8`), `startBacked` checks whether the sender **may see** the place (`tableMaySee`) by scanning ambient rights held by `(a.sender.who, a.place)` whenever the sender does not cite a `see` right or hold ownership. A blind write act (`standsOn = []`, `actSize = 2`) therefore walks all `n` dead `.lent` entries before discovering none stands (`stepReads > n`).
   - *What would bound it (`[worked by hand — not marked certain]`):*
     - **Option A (Law / witness symmetry):** Require non-owner acts on non-open places to cite their `see` right in `standsOn` (just as they already cite their `write` right in `standsOn`), eliminating the ambient `(holder, place)` scan from `judge` altogether (`O(maxCauses)` point reads).
     - **Option B (Store cascade + fanout cap):** Track `children : Id → List Id` on rights and cascade-remove descendant `.lent` IDs from `rightsByHolderPart` when an ancestor right ends. Note that to keep the *end* act bounded as well, `Code` would also need a cap on live outgoing lends per parent right (distinct from `Policy.maxLends`, which is optional and dynamic).

4. **Distinct active `.rule` slots per place (`unbounded_rule_slots_v3`):**
   - *Why it is unbounded at `Table.v3` (`[checked in Lean]`):* `.rule` has `lasts := .untilReplaced`, which replaces only previous `.rule` items in the **same** `(place, slot)`. Because `slot : Option (Nat × Nat)` is unconstrained for `.rule` (unlike `.ownerState`, which requires `slot == some (0, 0)`), an owner can start `n` rules in distinct slots `some (1, 0), …, some (n, 0)` on `.part 1`. Every subsequent taken act (`actSize = 2`) on `.part 1` must run `tableRefuser` across all `n` live slots (`stepReads > n`). The same applies to `.globalRule` slots on Base (`[worked by hand — not marked certain]`).
   - *What would bound it (`[worked by hand — not marked certain]`):* Either (a) enforce `maxRuleSlots : Option Nat` per place (and on Base for `.globalRule`) in `Code`, checked against `(placeRuleSlots place).length` at rule start, or (b) restrict `.rule` / `.globalRule` to a single slot `some (0, 0)` (or a fixed small slot range `slot.1 < K`).

5. **`OwnerState.seats` fanout (`lawfulState_unbounded_seats_v3`):**
   - *Why it is unbounded at `Table.v3` (`[checked in Lean]`):* `Code` caps `maxAct = some 16` and `maxCauses = some 8`, and `actSize` counts `|os.seats|` on the act that *starts* `.ownerState`, **not** on later acts that *read* `.ownerState`. Because `n` ownership items can be started across `⌈n / 15⌉` acts and bundled into one `.ownerState` (using a `Start` of size `O(n)` once), any subsequent small act (`actSize = 1`) on `.fixed` scans `os.seats` in `tableMaySee`, `tableTBacked`, `tableBySilence`, and `tableGiverByName`, performing `stepReads > n`.
   - *What would bound it (`[worked by hand — not marked certain]`):*
     - **Option A (`Code` ceiling):** Add `maxSeats : Option Nat` (e.g. in `Code`) bounding `os.seats.length`.
     - **Option B (Point-indexed seat & tally tables):** Store active seat membership in point-keyed rows `(ownerStateId, person) → Bool` and `(ownerStateId, ownershipId) → Option Person` (making `maySee` and `giverByName` `O(1)` point reads, and `tBacked` `O(|a.standsOn|) = O(maxCauses)` point reads instead of `O(|os.seats|)`). Only `bySilence` (counting unchallenged seats that have not voiced opposition) would remain: keeping `bySilence` `O(1)` additionally requires maintaining a live `unvoicedUnchallengedSeats : Nat` counter updated when a challenge starts or a voice is cast (`[worked by hand — not marked certain]`).

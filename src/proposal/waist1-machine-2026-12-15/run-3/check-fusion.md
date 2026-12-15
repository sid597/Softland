# Stage 0c: the fusion's statements, broken (run 3)

**Count.** 24 rows of main theorems (section 2). **9 broken** (2 too weak, 7 off
target, 0 empty), 12 hold, 3 not read. 7 of the 9 breaks are **checked in
Lean** (4 scratch files, all `exit=0`, no `sorryAx`); 2 are **worked by hand**.
No hypothesis set was found empty: every main theorem's hypotheses hold of
some history (the run-2 witnesses and the scratch files below instantiate
them). The fusion proper (`fusion_run` family, `tableJudge_eq_judge`) holds
and says what it claims. The breaks sit in the replay's runner and reactions,
in what "bounded" counts, and in what the report says three theorems prove.

Scratch: `proofs/.lake/scratch/fusion/{Runner,Base,Measure,Statements}.lean`,
each run from `proofs/` with `lake env lean <file>` against the built
`Fusion` oleans of run 2. No Lean file of the fusion was changed.

## 1. Broken theorems, worst first

### 1.1 `replay_matches_fold_machine`, `replay_interleaving_confluence` (and `commute_runner_*`): too weak on reactions. Checked in Lean.

The runner's outbox is read by no step. `sysEventStep (.runner …)` writes
`.runnerDone` and `.runnerOutbox`; no `.base` or `.lane` step reads either
key, and nothing ties a `.lane dst r` event to an outbox entry.
`ValidInterleaving` asks of a `.lane` event only `a.stamp.base < baseTip`. So
both theorems hold of a system that drops every reaction, and of one that
delivers "reactions" no runner produced. Law 41 ("the core runs a stored
reaction when an act lands") and law 42 are not stated anywhere in the
replay. The confluence's "regardless of how … duplicate or reordered
`.runner` firings are interleaved" holds because the runner is disconnected:
`commute_runner_and_base`, `commute_runner_and_lane`, `commute_diff_runners`
and `runner_step_idempotent` are true for that reason too. The last of these
holds through a stored `runnerDone` flag, not through the id from the cause
that law 42 names.

Smallest case (`Runner.lean`, `runner_outbox_never_delivered`):
`tr = [.base B, .lane 0 M, .runner 0 0]` from `initSysEnv Table.v3
v3WayOnlyBaseInit`, with a stored reaction `outFire` that sends `rAct` to
lane 1. The trace is a `ValidInterleaving`. The outbox of `(0, 0)` is
`[(1, rAct)]`, and lane 1's record is `[]`. All three facts are drawn from
`replay_matches_fold_machine` itself. `reaction_without_runner`: `[.lane 1
rAct]`, a reaction-sender act with no runner event at all, is valid too.

What the law asks: for every taken entry whose stored reaction sends `r` to
`dst`, `r` (stamped, law 42) arrives at `dst` exactly once. Every `.lane`
event of a reaction sender comes from some fired outbox.

### 1.2 `reaction_redelivery_idempotent`, `stampReaction_idOk`: off target. The system's runner does not stamp. Checked in Lean.

`stampReaction` / `stampReactions` are defined, and `stampReaction_idOk` is
proved, but `sysEventStep` never calls them: the runner writes
`outboxFor srcLid j` raw (`Replay.lean` lines 835–840), with
`outboxFor : Nat → Judged → List (Nat × Act)` quantified over everything.
The report's §6 sentence "it stamps outgoing reaction acts via `stampReactions
outboxFor srcLid idx j`" is false of the code. Its §3.31 id encoding
(`srcLid * 2^32 + idx * 2^16 + k`) is not the code either: the code uses
`.caused (.reaction rxId) j.act.id`. `reaction_redelivery_idempotent` needs
`a.idOk = true`, which the runner's actual output need not meet.

Smallest case (`runner_output_redelivered_twice`): the trace of 1.1 followed by
`.lane 1 rAct, .lane 1 rAct`, with `rAct` the very act the runner put in the
outbox (`cause = none`, `idOk = false`). It is a `ValidInterleaving`. Lane 1
records it twice: `[.refused .code, .refused .code]`. The "second run does not
fire it twice" of law 42 is not delivered for what this runner sends.

### 1.3 `stampReaction` itself: two causes on two lanes collapse to one reaction. Checked in Lean.

`stampReaction` makes the id from the stored reaction and the cause's act id
only. Law 54 keeps an id once *per line*, so two different acts on two lanes
may share an id. One stored reaction fired by each gets one id and, when
`Act.sent` drops the stamp, one `sent`. At the target the second is answered
`.again` and never judged.

Smallest case (`stamped_reactions_collide`): `jOn0` and `jOn2` (the same act
judged on lanes 0 and 2 at different points), and `spec7` targeting lane 1.
The two stamped acts differ (`≠`), have equal ids, and
`Machine.run Table.v3 v3DemoBase {} [r₀, r₂]` records one entry. The root is
in `Machine/Core.lean` (`ActId.caused` carries no lane of the cause, and
`Cause.place` is `none` across lanes). The fusion inherits it the moment the
runner is wired to `stampReactions`. **A fault for the core's list, not only
the fusion's.**

### 1.4 `lawfulState_unbounded_seats_v3`: off target. Checked in Lean (the statement as Lean holds it).

Report §3.28 and the row 5 of §7: "there is a `StateWf` lane state with `n`
seats on which a constant-size probe act (`actSize = 1`) on `.fixed` performs
`stepReads > n`". The Lean (`Statements.lean`, `#check`) is
`lawfulState Table.v3.code (nSeatsOwnerState n) = true ∧ (nSeatsOwnerState
n).seats.length = n + 1`. That is all. There is no lane state, no `StateWf`,
no reachability and no `stepReads`. The docstring's "successive owner acts can
grow `os.seats` to any n + 1" is not proved. Type II mechanism 5 of §7 is
therefore **unproved**. No other theorem in `Bounds.lean` after line 3835
covers it (`grep -n "^theorem"`: only 3835, 4205, 4240, 4415).

### 1.5 `ActBounded` / `stepWork`, and every "bounded" verdict built on them: too weak as a measure. Checked in Lean.

`stepWork` counts *keys read and written by `laneStepQuery`*. It counts no
value size and no computation over a value, and no step other than the lane
step.

- Global rules ride in one read of `.policy pt` and a `.valueAtMost` rule is
  checked with no read (`Measure.lean`, `global_rules_cost_no_reads`). On a
  `ReachableV3` lane: 0 rules gives taken with the same `stepReads` as 40
  quiet rules (36 both). One objecting rule alone gives the same `stepReads`
  as 40 quiet rules followed by that rule, and both are refused `.rule`, so
  all 41 were checked. Rules on the Base cost the lane act nothing in this
  measure. The report's "the same applies to `.globalRule` slots on Base"
  (§7 item 4) is false *in its own measure*, and true only of real work.
- The Base step is measured by nothing. One empty Base act writes one
  person-snapshot row per person ever active: 0, 5 and 12 rows for 0, 5 and 12
  persons (`Base.lean`, `base_step_writes_every_active_person`). No theorem
  bounds `sysEventStep (.base …)`.
- Worked by hand: `BaseTables.get (.person pt p)` is
  `latestAtOrBefore … (personRevs p)`, a filter over that person's whole
  revision list, counted as one read. A sorted-map floor lookup would justify
  it, but nothing in the model says so.

So `ActBounded t P` could hold of a store with unbounded work, and the
"Bounded O(1)" / "Bounded ≤ 20 reads" cells of §7 bound key lookups, not
work. The negative results (`stepReads > n`) keep their force: more reads is
real work.

### 1.6 `unbounded_challenges_fold_vs_table_v3`: off target. Checked in Lean (the statement).

Report §3.29: "`tableJudge` reads `.challenge p` in O(1) (`stepReads ≤ 25`
for all n)". The Lean counts the reads of `tableTimedOut` alone (`= 1`), not
`stepReads` of any act. On the fold side it states only that
`openChallenges` has length `n`; the fold's work is not modelled. It is one
history family (`v3ChallengeHist n` from `v3TwoOwnerInit`), not every
history.

### 1.7 `not_actBounded_v3_from_empty`, `not_actBounded_page`, `unbounded_*` as the report reads them: off target. Worked by hand.

The Lean shows that *this store's* `laneStepQuery` is unbounded on those
histories. The report §7 calls Type II "intrinsic unboundedness in
`Machine/Core.lean`'s semantics" and says "**no** faithful point-read table
store can satisfy `ActBounded Table.v3 ReachableV3`". Nothing quantifies over
stores. The report's own Option B for dead lends (cascade on end) is a store
it does not rule out. The theorem says "this store", and the report says
"every store".

### 1.8 `premature_base_point_changes_record`: off target. The claim holds when run. Checked in Lean.

The claim is that the premature schedule "yields different lane records". The
Lean never executes `trPremature`. It shows the trace is invalid, and it runs
the *fold machine* against `runBase … []`, which gives `[.refused .code]`.
Executed in the table system (`Base.lean`, `premature_trace_executed`), lane 0
gives `[.refused .backed]`, where the valid trace gives `[.taken]`. So the
sharpness claim is true, but with a different reason than the one the Lean
states. That difference matters. Where the fold machine refuses an act whose
base point does not exist (`.code`), the table system reads the default `{}`
snapshot for a point not yet written and refuses on backing. The system has
no check that a base point exists. Only `ValidInterleaving` keeps that case
out.

### 1.9 `same_lane_reorder_changes_record`, `disjoint_part_appends_commute_v3`: the report misstates the Lean. Worked by hand (read side by side).

- §3.42 gives the swapped verdicts as `[.refused .unbacked, .taken]`. The
  Lean says `[.refused .live, .taken]`. The theorem is about `Machine.run`
  only: no table system and no trace. It shows that the fold machine is order
  dependent, not that the replay needs per-lane order.
- §3.21 says the theorem assumes "neither part has a quota `limit` or active
  `placeRuleSlots`, distinct senders, distinct cell coordinates". The Lean has
  none of these hypotheses (only fresh distinct row ids, distinct act ids,
  distinct parts, and sources that are not rows of the other part). The
  theorem is stronger than the report says. It holds.

## 2. Every main theorem

| # (report §3) | Theorem | Verdict | Mark |
|---|---|---|---|
| 1–7 | `Query.frame`, `eval/reads_mapKeys`, `applyEnv_frame/comm`, `RowStep.frame/write_frame/commute_of_disjoint` | holds | statements read; generic, no break found |
| 8 | `wf_v3`, `wf_page` | holds (`tableWf` excludes `countHeld` tables; a scope, not a break) | read |
| 9–13 | FoldSpec equivalences, `PrefixChain.*`, `push*Writes_matches`, `ofState_matchesFold`, `ofBaseRecord_matches`, `pushSnapshot_matches`, `tableInitBase_matches` | not read | — |
| 14 | `tableJudge_eq_judge`, `tableAnswer_eq_answer` | holds | statement read; hypotheses met by every `fusion_run` use |
| 15–17 | `take_preserves_stateWf`, `step_fusion`, `fusion_runFrom`, `fusion_run/verdicts/tables/replies` | holds | statements read; universal over history, base record and `StateWf` start |
| 18–19 | `tableBaseStep_fusion`, `fusion_runBase`, `*_empty` | holds | statements read |
| 20 | `same_lane_disjoint_footprints_commute` | holds (tables and answers commute, the record order does not, as stated) | read |
| 21–22 | `disjoint_part_appends_commute_v3`, `disjoint_parts_row_writes_commute` | holds; report misstates hypotheses (1.9) | hand |
| 23 | `stepWork_duplicate_id_eq_one`, `stepWork_bad_person_id_v3_eq_one` | holds in its measure; measure too weak (1.5) | read |
| 24 | `v3_chainLength_le_eight`, `v3_tableStands_reads_le_twenty` | holds in its measure; "≤ 20 reads" bounds lookups, not work (1.5) | read |
| 25 | `unbounded_lend_chain_page`, `not_actBounded_page` | holds of this store; report's "intrinsic" reading off target (1.7) | hand |
| 26 | `unbounded_dead_lends_maySee_v3`, `not_actBounded_v3_from_empty` | holds of this store; report's "no faithful store can" off target (1.7) | hand |
| 27 | `unbounded_rule_slots_v3` | holds of this store | statement not read in full |
| 28 | `lawfulState_unbounded_seats_v3` | **broken, off target** (1.4) | Lean |
| 29 | `unbounded_challenges_fold_vs_table_v3` | **broken, off target** (1.6) | Lean |
| — | `ActBounded` / `stepWork` (the definition every row 23–29 rests on) | **broken, too weak** (1.5) | Lean |
| 30, 32 | `tableJudgingPoint_base_le`, `laneStepQuery_baseReads_le`, footprint enclosures | not read | — |
| 31 | `stampReaction_idOk` | **broken, off target**: unused by the step (1.2); ids collide across lanes (1.3) | Lean |
| 33–34 | `commute_diff_lanes`, `commute_base_and_lane` | holds | read |
| 35–36 | `commute_runner_*`, `runner_step_idempotent` | true only because the runner is disconnected (1.1) | Lean (via 1.1) |
| 37 | `reaction_redelivery_idempotent` | **broken, off target** (1.2) | Lean |
| 38 | `execEvent_preserves_sysReady`, `execTrace_bubble_*` | holds | read; used in `Runner.lean` |
| 39–40 | `replay_matches_fold_machine`, `replay_interleaving_confluence(_v3_empty)` | **broken, too weak** on reactions (1.1) | Lean |
| 41 | `premature_base_point_changes_record` | **broken, off target**; the claim holds when run, with a different reason (1.8) | Lean |
| 42 | `same_lane_reorder_changes_record` | **broken, off target**: fold-machine only; the report misquotes the verdict (1.9) | hand |

Broken rows: 28, 29, `ActBounded`, 31, 37, 39–40, 41, 42, and the reading of
25–26 counted once as 1.7 (9 breaks). Not read: 9–13, 30/32, 27 in full.

## 3. The Lean of each checked claim

Run from `proofs/`: `lake env lean .lake/scratch/fusion/<file>`. Every theorem
prints `depends on axioms: [propext]` or `[propext, Classical.choice,
Quot.sound]`, and none prints `sorryAx`.

### `Runner.lean`

```lean
import Fusion

/-! Stage 0c, run 3: the replay's runner and the reactions it is said to send.
Every fact below is drawn from `replay_matches_fold_machine` itself, or by
`decide` on the fold machine. -/

namespace Fusion
open Machine

/-- What the runner's outbox holds: an act from a stored reaction (sender
`.reaction 7`) with no cause and an id that is not its own (law 42 says the
core stamps the cause and makes the id from it). -/
def rAct : Act :=
  { id := .picked (.person 2) 5, sender := { who := .reaction 7 }, place := .fixed }

/-- A stored reaction that answers every taken act with `rAct` sent to lane 1. -/
def outFire : Nat → Judged → List (Nat × Act) := fun _ _ => [(1, rAct)]

theorem tipEq (t : Table) (outboxFor : Nat → Judged → List (Nat × Act))
    (env : SysEnv) (b : Act) :
    execEvent t outboxFor env (.base b) .baseTip = env .baseTip + 1 := by
  dsimp only [execEvent, RowStep.exec, sysEventStep]
  simp only [Query.eval_bind_monad, Query.eval_read, Query.eval_pure_monad,
    applyEnv_append, applyEnv_cons, applyEnv_nil, writeEnv_self]

theorem extract_len_le (env : SysEnv) (lid : Nat) :
    (extractLaneRecord env lid).length ≤ env (.laneRecLen lid) := by
  unfold extractLaneRecord
  exact Nat.le_trans (List.length_filterMap_le _ _) (by simp)

abbrev env0 : SysEnv := initSysEnv Table.v3 v3WayOnlyBaseInit (fun _ => {})
abbrev B : Act := v3BaseBootstrapWayAndVaultAct
abbrev M : Act := v3MakeLaneAtBase1Act

theorem valid2 : ValidInterleaving Table.v3 outFire env0 [.base B, .lane 0 M] := by
  apply ValidInterleaving.base
  apply ValidInterleaving.lane
  · rw [tipEq]; decide
  · exact ValidInterleaving.nil

theorem lane0_len : 0 < execTrace Table.v3 outFire env0 [.base B, .lane 0 M] (.laneRecLen 0) := by
  have hrep := replay_matches_fold_machine wf_v3 outFire v3WayOnlyBaseInit_wf
    (fun _ => StateWf.empty) (fun _ _ => rfl) valid2
  have h := hrep.2.2.1 0
  have hlen : 0 < (extractLaneRecord (execTrace Table.v3 outFire env0 [.base B, .lane 0 M]) 0).length := by
    rw [h]; decide
  exact Nat.lt_of_lt_of_le hlen (extract_len_le _ 0)

/-- The tail `rest` after the runner fired can be anything valid. -/
theorem valid_with_runner (rest : List SysEvent)
    (hrest : ValidInterleaving Table.v3 outFire
      (execTrace Table.v3 outFire env0 [.base B, .lane 0 M, .runner 0 0]) rest) :
    ValidInterleaving Table.v3 outFire env0 ([.base B, .lane 0 M, .runner 0 0] ++ rest) := by
  apply ValidInterleaving.base
  apply ValidInterleaving.lane
  · rw [tipEq]; decide
  · apply ValidInterleaving.runner
    · exact lane0_len
    · exact hrest

/-- **Break 1.** Lane 0 takes an act, the runner fires on it and its outbox
holds a reaction for lane 1, and lane 1 never receives it: the trace is a
`ValidInterleaving`, so `replay_matches_fold_machine` and the confluence accept
a system that drops every reaction. -/
theorem runner_outbox_never_delivered :
    let tr : List SysEvent := [.base B, .lane 0 M, .runner 0 0]
    ValidInterleaving Table.v3 outFire env0 tr ∧
    (execTrace Table.v3 outFire env0 tr) (.runnerOutbox 0 0) = [(1, rAct)] ∧
    extractLaneRecord (execTrace Table.v3 outFire env0 tr) 1 = [] := by
  dsimp only
  have hv : ValidInterleaving Table.v3 outFire env0 [.base B, .lane 0 M, .runner 0 0] := by
    simpa using valid_with_runner [] ValidInterleaving.nil
  have hrep := replay_matches_fold_machine wf_v3 outFire v3WayOnlyBaseInit_wf
    (fun _ => StateWf.empty) (fun _ _ => rfl) hv
  refine ⟨hv, ?_, ?_⟩
  · rw [(hrep.2.2.2.2 0 0 (by simp)).2]
    decide
  · rw [hrep.2.2.1 1]
    decide

/-- **Break 2.** The act the runner put in the outbox is delivered to lane 1
twice (nothing ties a `.lane` event to an outbox), and lane 1 records it twice:
the runner's output is not stamped (`stampReactions` is never called by
`sysEventStep`), so `reaction_redelivery_idempotent`'s `idOk` hypothesis does
not hold of what the runner sends. -/
theorem runner_output_redelivered_twice :
    let tr : List SysEvent := [.base B, .lane 0 M, .runner 0 0, .lane 1 rAct, .lane 1 rAct]
    ValidInterleaving Table.v3 outFire env0 tr ∧
    rAct.cause = none ∧ rAct.idOk = false ∧
    (extractLaneRecord (execTrace Table.v3 outFire env0 tr) 1).map (·.verdict) =
      [.refused .code, .refused .code] := by
  dsimp only
  have hv : ValidInterleaving Table.v3 outFire env0
      [.base B, .lane 0 M, .runner 0 0, .lane 1 rAct, .lane 1 rAct] := by
    have hr0 : SysReady env0 := by
      refine ⟨Nat.le_refl 1, ?_⟩
      intro lid pl
      have hm := ofState_matchesFold Table.v3 ({} : State) StateWf.empty.chain (.reached pl)
      dsimp only [env0, initSysEnv]
      rw [hm]
      exact Nat.zero_lt_one
    have hr1 := (execEvent_preserves_sysReady Table.v3 outFire hr0).1 B
    have hr2 := (execEvent_preserves_sysReady Table.v3 outFire hr1).2.1 0 M
      (by rw [tipEq]; decide)
    have hr3 := (execEvent_preserves_sysReady Table.v3 outFire hr2).2.2 0 0
    have this := valid_with_runner [.lane 1 rAct, .lane 1 rAct] (by
      apply ValidInterleaving.lane
      · show 0 < _
        exact Nat.lt_of_lt_of_le Nat.zero_lt_one hr3.1
      · apply ValidInterleaving.lane
        · show 0 < _
          have hr4 := (execEvent_preserves_sysReady Table.v3 outFire hr3).2.1 1 rAct
            (Nat.lt_of_lt_of_le Nat.zero_lt_one hr3.1)
          exact Nat.lt_of_lt_of_le Nat.zero_lt_one hr4.1
        · exact ValidInterleaving.nil)
    simpa using this
  have hrep := replay_matches_fold_machine wf_v3 outFire v3WayOnlyBaseInit_wf
    (fun _ => StateWf.empty) (fun _ _ => rfl) hv
  refine ⟨hv, rfl, by decide, ?_⟩
  rw [hrep.2.2.1 1]
  decide

/-- A "reaction" with no runner event at all is a valid trace too. -/
theorem reaction_without_runner :
    ValidInterleaving Table.v3 outFire env0 [.lane 1 rAct] :=
  ValidInterleaving.lane (by decide) ValidInterleaving.nil

/-! **Break 3.** `stampReaction` (unused by the system step) makes a reaction's
id from the stored reaction and the cause's act id only. Two firings of one
stored reaction, caused by two acts that hold the same id on two different
lanes (law 54 keeps an id once per line, not across lines), get one id and one
`sent`; at the target lane the second is answered `.again` and never judged. -/

def spec7 : ReactionSpec := { rxId := 7, targetLane := 1, place := .fixed }
def jOn0 : Judged := ⟨v3MakeOpenLaneAct, .taken, {}, .person 1⟩
def jOn2 : Judged := ⟨v3MakeOpenLaneAct, .taken, { time := 5 }, .person 1⟩

theorem stamped_reactions_collide :
    (stampReaction 0 jOn0 spec7).2 ≠ (stampReaction 2 jOn2 spec7).2 ∧
    (stampReaction 0 jOn0 spec7).2.id = (stampReaction 2 jOn2 spec7).2.id ∧
    (Machine.run Table.v3 v3DemoBase {}
      [(stampReaction 0 jOn0 spec7).2, (stampReaction 2 jOn2 spec7).2]).record.length = 1 := by
  decide

end Fusion

#print axioms Fusion.runner_outbox_never_delivered
#print axioms Fusion.runner_output_redelivered_twice
#print axioms Fusion.reaction_without_runner
#print axioms Fusion.stamped_reactions_collide
```

Lean answered (`exit=0`):

```
'Fusion.runner_outbox_never_delivered' depends on axioms: [propext, Classical.choice, Quot.sound]
'Fusion.runner_output_redelivered_twice' depends on axioms: [propext, Classical.choice, Quot.sound]
'Fusion.reaction_without_runner' depends on axioms: [propext]
'Fusion.stamped_reactions_collide' depends on axioms: [propext]
```

### `Base.lean`

```lean
import Fusion

namespace Fusion
open Machine

/-! Stage 0c, run 3: what the replay's Base step costs, and the premature
schedule the sharpness witness names but does not run. -/

/-- A Base bootstrap state in which persons `0 … n-1` each hold a vault. -/
def nPersonBase (n : Nat) : State :=
  { started := (List.range n).map (fun i =>
      { id := i + 1, kind := .vault, holder := .person i, place := .person i, payload := .body .none }) }

/-- An empty Base act: it names no person, starts and ends nothing. -/
def emptyBaseAct : Act :=
  { id := .picked .system 50, sender := { who := .system }, place := .fixed }

def personSnapWrites (ws : List SysWrite) : Nat :=
  (ws.filter (fun w => match w.1 with
    | .baseSnap (.person _ _) => true
    | _ => false)).length

/-- **Base fan-out.** One empty Base act writes one person-snapshot row per
person ever active on Base: 0 rows with no persons, 5 with five, 12 with twelve.
`ActBounded` and every bound theorem measure `laneStepQuery` only; the Base step
of `sysEventStep` is measured by nothing. -/
theorem base_step_writes_every_active_person :
    personSnapWrites ((sysEventStep Table.v3 (fun _ _ => []) (.base emptyBaseAct)).writes
      (initSysEnv Table.v3 (nPersonBase 0) (fun _ => {}))) = 0 ∧
    personSnapWrites ((sysEventStep Table.v3 (fun _ _ => []) (.base emptyBaseAct)).writes
      (initSysEnv Table.v3 (nPersonBase 5) (fun _ => {}))) = 5 ∧
    personSnapWrites ((sysEventStep Table.v3 (fun _ _ => []) (.base emptyBaseAct)).writes
      (initSysEnv Table.v3 (nPersonBase 12) (fun _ => {}))) = 12 := by
  decide +kernel

/-- **The premature schedule, run.** `premature_base_point_changes_record`
proves the premature trace invalid and runs the fold machine against an empty
Base, but never executes the premature trace in the table system. Here it is
executed: lane 0 refuses (`.backed`, where the fold machine against Base
without point 1 says `.code`), and the valid trace takes. -/
theorem premature_trace_executed :
    (extractLaneRecord (execTrace Table.v3 (fun _ _ => [])
      (initSysEnv Table.v3 v3WayOnlyBaseInit (fun _ => {}))
      [.lane 0 v3MakeLaneAtBase1Act, .base v3BaseBootstrapWayAndVaultAct]) 0).map (·.verdict) =
      [.refused .backed] := by
  decide +kernel

end Fusion

#print axioms Fusion.base_step_writes_every_active_person
#print axioms Fusion.premature_trace_executed

open Fusion Machine in
#eval (extractLaneRecord (execTrace Table.v3 (fun _ _ => [])
      (initSysEnv Table.v3 v3WayOnlyBaseInit (fun _ => {}))
      [.lane 0 v3MakeLaneAtBase1Act, .base v3BaseBootstrapWayAndVaultAct]) 0).map (·.verdict)
open Fusion Machine in
#eval (extractLaneRecord (execTrace Table.v3 (fun _ _ => [])
      (initSysEnv Table.v3 v3WayOnlyBaseInit (fun _ => {}))
      [.base v3BaseBootstrapWayAndVaultAct, .lane 0 v3MakeLaneAtBase1Act]) 0).map (·.verdict)
open Fusion Machine in
#eval (Machine.run Table.v3 (Machine.runBase Table.v3 v3WayOnlyBaseInit [v3BaseBootstrapWayAndVaultAct]).2 {}
      [v3MakeLaneAtBase1Act]).record.map (·.verdict)
```

Lean answered (`exit=0`):

```
'Fusion.base_step_writes_every_active_person' depends on axioms: [propext]
'Fusion.premature_trace_executed' depends on axioms: [propext]
[Machine.Verdict.refused (Machine.Why.backed)]
[Machine.Verdict.taken]
[Machine.Verdict.taken]
```

### `Measure.lean`

```lean
import Fusion

namespace Fusion
open Machine

/-! Stage 0c, run 3: what `stepWork` counts. A rule held in the Base's policy
is read in the one read of `.policy pt`; a `.valueAtMost` rule is then checked
with no read at all. So the work of judging grows with the number of global
rules while `stepReads` does not move. -/

def rulesBase (rs : List Rule) : BaseRecord :=
  [{ ways := [0], signedIn := [1], keys := [], makers := [(Party.person 1, 1)],
     globalRules := rs }]

def laneUnder (rs : List Rule) : TableLine :=
  tableRun Table.v3 (rulesBase rs) {} [v3MakeOpenLaneAct, v3GivePart0WriteAct, v3GivePart1WriteAct]

def quiet (k : Nat) : List Rule := List.replicate k (.valueAtMost 1000)

/-- Zero rules, or forty rules none of which object: the same reads, and taken.
One objecting rule alone, or forty quiet rules and then the objecting one: the
same reads, and refused by the rule, so all forty-one were checked. -/
theorem global_rules_cost_no_reads :
    let rd := fun rs => (stepReads Table.v3 (laneUnder rs).tables
      (BaseTables.ofBaseRecord (rulesBase rs)) v3WritePart0Act).length
    let ans := fun rs => ((laneUnder rs).step Table.v3
      (BaseTables.ofBaseRecord (rulesBase rs)) v3WritePart0Act).2
    ReachableV3 (laneUnder (quiet 40 ++ [.valueAtMost 0])).tables ∧
    ans [] = .judged .taken ∧
    ans (quiet 40) = .judged .taken ∧
    ans (quiet 40 ++ [.valueAtMost 0]) = .judged (.refused .rule) ∧
    rd [] = rd (quiet 40) ∧
    rd [.valueAtMost 0] = rd (quiet 40 ++ [.valueAtMost 0]) := by
  refine ⟨⟨_, _, rfl⟩, ?_⟩
  decide +kernel

end Fusion

#print axioms Fusion.global_rules_cost_no_reads

```

Lean answered (`exit=0`):

```
'Fusion.global_rules_cost_no_reads' depends on axioms: [propext]
```

### `Statements.lean`

```lean
import Fusion
/-! Stage 0c, run 3: the statements as Lean holds them, beside what the report says they prove. -/
open Fusion Machine
-- Report §3.28: "a StateWf lane state with n seats on which a probe act performs stepReads > n".
#check @lawfulState_unbounded_seats_v3
-- Report §3.29: "stepReads ≤ 25 for all n".
#check @unbounded_challenges_fold_vs_table_v3
-- Report §3.41: "yielding different lane records" for the premature schedule.
#check @premature_base_point_changes_record
-- The ActBounded measure: a count of keys, not of what is read or computed.
#print ActBounded
#print stepWork
```

Lean answered (`exit=0`):

```
lawfulState_unbounded_seats_v3 : ∀ (n : Nat),
  lawfulState Table.v3.code (nSeatsOwnerState n) = true ∧ (nSeatsOwnerState n).seats.length = n + 1
unbounded_challenges_fold_vs_table_v3 : ∀ (n : Nat) (now : Stamp),
  have l := run Table.v3 v3DemoBase v3TwoOwnerInit (v3ChallengeHist n);
  have tb := (tableRun Table.v3 v3DemoBase v3TwoOwnerInit (v3ChallengeHist n)).tables;
  have bt := BaseTables.ofBaseRecord v3DemoBase;
  (openChallenges Table.v3 2 l.state.started).length = n ∧
    (Query.reads (tableEnv tb bt) (tableTimedOut (some 10) now 2)).length = 1 ∧
      Query.eval (tableEnv tb bt) (tableTimedOut (some 10) now 2) = timedOut Table.v3 l.state.started (some 10) now 2
premature_base_point_changes_record : have out0 := fun x x_1 => [];
have env0 := initSysEnv Table.v3 v3WayOnlyBaseInit fun x => { };
have trValid := [SysEvent.base v3BaseBootstrapWayAndVaultAct, SysEvent.lane 0 v3MakeLaneAtBase1Act];
have trPremature := [SysEvent.lane 0 v3MakeLaneAtBase1Act, SysEvent.base v3BaseBootstrapWayAndVaultAct];
projBase trValid = projBase trPremature ∧
  (∀ (lid : Nat), projLane lid trValid = projLane lid trPremature) ∧
    ValidInterleaving Table.v3 out0 env0 trValid ∧
      ¬ValidInterleaving Table.v3 out0 env0 trPremature ∧
        List.map (fun x => x.verdict) (extractLaneRecord (execTrace Table.v3 out0 env0 trValid) 0) = [Verdict.taken] ∧
          List.map (fun x => x.verdict)
              (run Table.v3 (runBase Table.v3 v3WayOnlyBaseInit []).snd { } [v3MakeLaneAtBase1Act]).record =
            [Verdict.refused Why.code]
def Fusion.ActBounded : Table → (LaneTables → Prop) → Prop :=
fun t P => ∃ bound, ∀ (tb : LaneTables) (bt : BaseTables) (a : Act), P tb → stepWork t tb bt a ≤ bound (actSize a)
def Fusion.stepWork : Table → LaneTables → BaseTables → Act → optParam Bool true → Nat :=
fun t tb bt a clamped => (stepReads t tb bt a clamped).length + (stepWrites t tb bt a clamped).length
```


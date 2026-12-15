# Section A (the record, laws 1-4): proofs, first try

Frozen core `d7a609cc`. Judge: `timeout 900 lake build Machine.Proofs.Laws.A_Record_Proofs Machine.Proofs.Laws.A_Record_Proofs2 Machine.Proofs.Laws.A_Record_Proofs3`: clean, no `sorry`, no new `axiom`. Each file imports only `Machine.Laws.A_Record`; none of the old `AD*` proofs is used.

## Proved (7 of 8)

In `proofs/Machine/Proofs/Laws/A_Record_Proofs.lean` (namespace `Machine.Proofs.Laws`):
- `everyJudgedActIsKept`: all four conjuncts, by unfolding `Line.answer` and `Line.step`.
- `theStateIsAFoldOfTheTakenActs`: the fold by induction on the history (invariant `state = fold of the taken record`); the gate run again over the record's acts by induction on the reversed history (a step either leaves the line as it was or appends exactly the act).
- `aTakenActWritesOnlyAtItsOnePlace`: all three conjuncts. The `ends` conjunct comes from `placed` (taken implies `Backed` implies `placed`) and a `decide` that no kind of `v3` or `page` sits `.anywhere`.
- `anActIsJudgedAtTheLaterOfItsStampAndItsPlace`: the second part closes by `rfl` after rewriting the point: no function `judge` calls reads `a.stamp` except through `judgingPoint` (and `a.stamp.base` only when `signInAtJudging` is off).
- `aVerdictReadsTheBaseAtItsJudgingPoint`: one `simp only`.
- `aResendChangesNothing`: held ids stay held; a resend finds its id held, so `Line.step` leaves the line as it was and the answer is `.again`/`.used`.

In `A_Record_Proofs2.lean`:
- `aSecondRunGivesTheSameTables`: normal form theorem (`normal`): `w.run t h` is the base's acts folded in order, and each lane's acts folded in order against the base's final record. Needs only that a lane that finds its point reads the same policy in any longer record (`step_ext`; the base record only grows by appending, `baseStep_prefix`), with distinct lane numbers (`nodup_fst`, `lane_ok`) so that `pointsExist`' first-line test covers every line under the number. The stamp's base never exceeds the judging point's, so `signInAtJudging = false` (page) is covered too.

## Proved false

None.

## Not closed

- `aVerdictReadsOnlyThePersonsItNames` (law 3). `A_Record_Proofs3.lean` holds the part that builds: `judgeWith`, `judge_v3` (rfl), `payloadOk_congr`, `startBacked_congr`, `backed_congr` (ported to the frozen `Backed` with `sent`, `outside` and the new `signFixed`/`onKeys` conjunct), and the filter lemmas (`contains_of_filter`, `any_of_filter`, `makers_of_filter` for the new `(id, party, person)` makers). Still to do, in this order:
  1. `draftStanding pol s a = draftStanding pol' s a` from the `makers` filter by sender (`List.filter_filter`), so `outside` agrees for `liveWith` and `Backed`.
  2. The hypothesis of `backed_congr` for an act on a part. **Care:** `placed` now has a second way to pass, `st.hangs && src found at the place`, so a start on a part need not be of a kind that sits on a part (old `part_starts` is not enough). Either show that such a start has `lasts` other than `whileSource` for kinds `voice`/`ownKey`-started, so that `startBacked` is false under both policies, or show the kinds that hang are the lends. Needs a `decide` over `Kind` for `lasts = .whileSource`.
  3. `refuser_congr` for the new `refuser` (ownership test over `signedIn`/`keys`, `mayMake` only when `a.starts.any lane`, `cap`, `globalRules`); `viewOf ... pol.agents` agrees by the `agents` hypothesis.
  4. The main proof as the old `ADPersons.lean`, with the part case and the non-part case. I did not find a reason the statement is false; if step 2 fails for a hanging non-part kind, that is a finding for the statement.

# Second try (opus): `aVerdictReadsOnlyThePersonsItNames` proved false

`proofs/Machine/Proofs/Laws/A_Record_Proofs4.lean`, `theorem aVerdictReadsOnlyThePersonsItNames_false : ¬ Machine.Laws.aVerdictReadsOnlyThePersonsItNames` (namespace `Machine.Proofs.Laws.AR4`). Judge: the four files build clean; axioms `[propext]` only; no `sorry`. Proofs3 is untouched and not used.

- **Witness.** Person 1 (key 7) sends an act on `.part 0` that starts one voice. The voice hangs (`src := 1`) on her ownership, which sits at `.part 0` in the state. The voice names an owner state in the state (`voiceKeepsState`), and its content starts an owner state, so `voiceSigned` holds (the state is the base). The two policies differ only in her keys (`[(1,7)]` against `[]`), which `sameFor []` allows for an act on a part; agents and makers are equal. `judge` gives `.taken` and `.refused .backed` (both by `decide`).
- **Why.** Step 2 of the first try fails as it feared: `placed` passes a start whose source sits at the act's place, of any kind. The only `whileSource` kinds of `v3` are `lent`, `release` and `voice`, and a voice's payload reads `signed` (and its starter is `herself`, not `ownKey`). So `Backed` reads the sender's keys on a part.
- **The state is `State.sound` but not reached by a run**: a taken ownership sits on the fixed path (`ownership` lasts `.once`, so it never hangs, and `placed` puts it at `.fixed`), and a voice may hang only on an ownership. So in a reached state the law may still hold.
- **For the next edition** (a statement or core call, not this session's): either (a) the statement takes a hypothesis that the state is reached (or that every ownership sits at `.fixed`), or (b) `placed`'s hang path is narrowed to the lends its comment names ("a lend sits where what it is lent from sits": `st.kind == .lent || st.kind == .release`), after which the first try's steps 1-4 should close (a voice on a part then fails `placed` under both policies). (b) matches the comment; (a) keeps the core.

# Third try (opus): `aVerdictReadsOnlyThePersonsItNames` proved, of a reached state

The statement now reads `s := (run Table.v3 b₀ {} h).state` (remend `c07bb160`). `A_Record_Proofs4.lean` is written anew (the old negation is gone; it used an unreached state): `theorem Machine.Proofs.Laws.aVerdictReadsOnlyThePersonsItNames`. It imports `A_Record_Proofs3` and uses its `judge_v3`, `startBacked_congr`, `contains_of_filter`, `any_of_filter` and `makers_of_filter` unchanged. Judge: `timeout 900 lake build Machine.Proofs.Laws.A_Record_Proofs Machine.Proofs.Laws.A_Record_Proofs2 Machine.Proofs.Laws.A_Record_Proofs3 Machine.Proofs.Laws.A_Record_Proofs4` builds clean, with no `sorry`. Axioms: `propext`, `Classical.choice`, `Quot.sound`.

- **Invariant (`NoOwnPart`, `run_inv`).** In a reached state every ownership sits at `.fixed`. A taken act is `Backed`, so it is `placed` and each start is `startBacked`. A start that hangs lasts `.whileSource` (`startBacked_hangs`), and an ownership does not, so it passes `placed` only by its kind's `sits = .fixed`. The proof is by induction over the history, through `Line.step` (`answer_taken`, `judge_taken`).
- **Step 2, closed.** On a part, a voice passes `placed` only by hanging on an item that sits at the part. Its `payloadOk` asks that this item be an ownership, and by the invariant none is there, so `startBacked` is false under every record (`startBacked_voice_part`). A kind started by `ownKey` sits in `.person`, so the second conjunct of `placed` fails on a part (`ownKey_v3`, `decide`). `mustSign` and `onKeys` are false on a part. So `Backed` agrees (`backed_congr2`, which takes per-start equality of `startBacked`).
- **Step 1.** `draftStanding` agrees from the sender filter of `makers` (`draft_congr`, `List.filter_filter`).
- **Step 3.** `refuser` is rewritten by `rfl` as `refuserW`, with the ownership test (`ownOk`) and the lane-making test as two `Bool` values (`refuser_eq`). On a part, a backed act starts no ownership and no lane (`part_backed_starts`), so both values are fixed. Off a part, each owner and each seat is in `a.persons`, and `mayMake` reads the sender's makers and each seat's.
- **Step 4.** The main proof follows the old `ADPersons`, with a part case and a non-part case. `viewOf` agrees by the `agents` hypothesis.

So the second prover's finding holds only for unreached states. For the next edition, option (b) (narrowing `placed`'s hang path to lends) is still the cleaner core: the law then holds without the reached-state hypothesis. That is a core call, not made here.

# After neon (opus): the three changed statements proved again

Edited in place in `A_Record_Proofs.lean`; nothing else in it changed. It now also imports `Machine.Pairs` and `Machine.LawsPairs.Fixtures` (for the witness). Judge: `timeout 900 lake build Machine.Proofs.Laws.A_Record_Proofs Machine.Proofs.Laws.A_Record_Proofs2 Machine.Proofs.Laws.A_Record_Proofs3 Machine.Proofs.Laws.A_Record_Proofs4` builds clean, no `sorry`. Axioms: `propext`, `Quot.sound` at most.

- `everyJudgedActIsKept`: **proved**, all seven conjuncts. The new three: a judged non-taken verdict leaves the state (unfold `Line.step`); the forged-id or false-cause reaction gets `.refused .code` (unfold `Line.answer`); an act whose id is not its sender's own adds a record entry that `Line.held` never finds (`held_append_bad`), and the answer reads only the state and `held` (`answer_congr`), so every later answer is as before.
- `anActIsJudgedAtTheLaterOfItsStampAndItsPlace`: **proved**, all four conjuncts. Base: `judge` reads the base only at `(judgingPoint …).base` for `v3` (`signInAtJudging` is on), so one `simp only` with the hypothesis. Other clocks: `reached` is read only through `reachedOf`, so the judging point agrees and the rest closes by `rfl`.
- `aResendChangesNothing`: **proved false**, `theorem aResendChangesNothing_false : ¬ Machine.Laws.aResendChangesNothing`. Witness is the pair's: `hereA` on `lane3s` under `[pol0]`, sent again as `hereA99` (key 99). The `.used`/digest check is by `decide`. The old proof is gone; it proved the `Act.sent` form.

For stage 3: the theorem `Machine.Proofs.Laws.aResendChangesNothing` no longer exists; its place is `aResendChangesNothing_false`.

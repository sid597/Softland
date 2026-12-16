# Stage 3, the stuck tier, tier 1 (opus, max), on `Frozen: 28c5f962`

Mine: the map's rows 2 to 6 (`R5/cause-map.md`, "The 16 stuck"): aStoredRuleCanOnlyRefuse,
anOwnerActIsJudgedByTheStateItLeaves, aWellMadeStateStaysWellMade, aRemovalBySilenceIsTaken,
theOwnerStateSaysWhoOwns.

**Times (change 5).** Start `Wed Dec 16 07:51:41 PM IST 2026`; end `date` after this page (see the reply;
the last check ran at 20:07:09). Neon's times: not known to this step (not read).

**Judge.** From `proofs/`: `timeout 900 lake build Machine.Proofs.Ed4.Stuck_Proofs` printed
"Build completed successfully (19 jobs)"; one linter warning (`if_true` deprecated, line 581).
`lake env lean .lake/scratch/stuck5/Axioms.lean` (`#print axioms` of `theOwnerStateSaysWhoOwns_holds`,
`anOwnerActIsJudgedByTheStateItLeaves_taken`, `inv_reached`): only `propext`, `Classical.choice`,
`Quot.sound`. `grep -nE "sorry|native_decide|^axiom"` on the file: only the header's sentence (line 24).
`git diff --stat 28c5f962` on the six frozen files: empty.

File: `proofs/Machine/Proofs/Ed4/Stuck_Proofs.lean`, namespace `Machine.Proofs.Ed4.Stuck`.

## Proved: 1 of 5

- **theOwnerStateSaysWhoOwns** (row 6), as `Stuck.theOwnerStateSaysWhoOwns_holds`. Contract: **yes**.
  By `reached_of_step` over `Inv`: every item has its shape (`shaped_step`, had), the ids differ, every
  ended id is a started one, every narrowing names a given, lent or release item, and `ownersAsSaid`.
  A taken act that starts an owner state: the last one it starts is the owner state after it, and its
  `seatsAccount` (from `payloadOk`), with ids that differ and start ids that are new, gives both halves.
  One that starts none: it starts no ownership (starter `.ownerAct`), ends none (ender `.ownerAct`), and
  uses none up (D7's `usedBy` takes voices and rights whose cover is one exact act; an ownership does
  not hang and no narrowing names it, so its right covers its whole part). Contract lemmas used:
  `Line.step_state`, `judge_taken_live`, `judge_taken_backed`, `liveWith_starts_new`,
  `liveWith_distinct`, `liveWith_ends_live`, `Backed_starts`, `Backed_ends`, `startBacked_payloadOk`,
  `startBacked_starterOk`, `endBacked_iff`, `take_started`, `take_ended`, `mem_take_started`.
  **Lemmas the contract lacked, proved in the file** (names it could take): `starter_ownership`,
  `ender_ownership`, `startsState_some`, `payloadOk_ownerState`, `payloadOk_narrowing`, `mem_usedBy`,
  `own_not_usedBy`, `taken_lawful`, `statesOf_idsOf`; and `inv_reached` (the five-part invariant at
  every reached state of `Table.v5`), which the rows below can use.

## Proved in part

- **anOwnerActIsJudgedByTheStateItLeaves**: its first half, as
  `Stuck.anOwnerActIsJudgedByTheStateItLeaves_taken` (run 4's `D_Owners3` proof brought to edition 4
  with `taken_lawful`, `statesOf_idsOf`, `lawfulState_v5_meets`). Contract: yes
  (`judge_taken_refusal`, `refuser_none_iff`, `codeObjects`).

## Left: 4, each with what it needs (none for memory or time)

- **aStoredRuleCanOnlyRefuse** (row 2), the first half (the second is C's
  `aStoredRuleCanOnlyRefuse_global`). Needs: (1) `whatHangsHangsOnAnEarlierSource Table.v5`
  (`Reached.lean:250`) proved, to feed C tier 2's fuel lemmas (`chainLive_append_len`,
  `ancestors_append_len`, `rootHolder_append_len`, `Ed4/C_StoredCode_Proofs2.lean`); `inv_reached`
  gives the distinct ids, not this; (2) an argument for `ancestors _ false` (hangOnly off), which
  `hangsOnEarlier` does not bound; (3) the congruence: for `it` as the statement gives it,
  `judge Table.v5 b {s with started := s.started ++ [it]} a` is `judge Table.v5 b s a` or
  `.refused .rule`, read by read (only `ruleObjects` reads `rulesOf`). Not begun here.
- **anOwnerActIsJudgedByTheStateItLeaves** (row 3), the second half: a full positive verdict,
  `judge_taken_iff` built forward. `refusedLive_eq_false_iff` with `tBacked` from the `wins` hypothesis
  (`tBacked_iff`); `Backed_iff`'s conjuncts: the owner state's start by `.winning`
  (`starterOk_winning`), its `seatsAccount`, which needs the old live ownerships to be the old seats,
  that is `ownersAsSaid` (now `theOwnerStateSaysWhoOwns_holds`), each ownership start by
  `starterOk_ownerAct`, each end by `.ownerAct`; then `refuser_none_iff`: `codeObjects` needs the
  converse of `lawfulState_v5_meets` (`meetsLaws17And18 → lawfulState`) and `oncePerSlot`.
  **Not checked:** whether `ruleObjects` lets a global rule refuse an owner act on the fixed path; if it
  does, the statement is false.
- **aRemovalBySilenceIsTaken** (row 5): as row 3, with level 0 (`levelAt_of_levelZero`,
  `levelAt_zero_iff`, through `restsOnSilence`), `tBacked` through `bySilence` (a lemma
  `removesBySilence … os → bySilence … = true`), and the new owner state's lawfulness from
  `os.meetsLaws17And18` with T' = min(T, weight left) (the breaker's by-hand argument,
  `D_Owners-break.md`). The same global-rule question, not checked.
- **aWellMadeStateStaysWellMade** (row 4): `inv_reached` gives the shapes, distinct ids, ended ids
  started (two clauses of `State.sound`) and `ownersAsSaid`. Left: `State.sound`'s third clause (a
  hanging item's src is found; the slot clause), `hangsOnEarlier s.started []`
  (`whatHangsHangsOnAnEarlierSource`; run 4's `Ed3/Invariants.lean` `sound_take`, lines 1 to 420, is
  the road), `oneOwnerSlot`, and distinct seat persons (`taken_lawful` with `perPerson`, in `inv_take`'s
  case that starts an owner state).

## Recorded

Rule 5: 1 proof and 1 half, both through the contract (lemmas above). Change 6: nothing died by
evaluation; no step used `decide` on a history. Rule 2: no line added to `next-edition.md` (nothing
found false). Rule 4: none proved false. Rule 11: files written with Write and Edit only; scratch under
`proofs/.lake/scratch/stuck5/` (made with `mkdir -p`). Budget: about 17 of 45 minutes, 49 of 50 tool
rounds (the binding limit).

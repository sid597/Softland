# Stage 2, section F (Identity): the statements broken

Frozen core d7a609cc (`Core.lean` and `LawsDefs.lean` show no difference from
it in the working tree). Statements read: **12**, all of
`proofs/Machine/Laws/F_Identity.lean`.

Broken, **checked in Lean: 5** (`proofs/.lake/scratch/F_Identity/check.lean`,
`lake env lean` from `proofs/`: no error, every `#guard` passes, five theorems
`¬ Laws.X`, each on `native_decide` only):

1. `theBasesRecordIsItsLinesPolicy`: false. Off target against law 7.
2. `everyKindSitsWhereTheTableSays`: false on the frozen core. A lend of a hand
   sits in the policy.
3. `noRightReachesThePolicyOrAPersonsRecord` (second conjunct): false on the
   frozen core. An agent sets a global rule standing on a lent hand.
4. `anActOnHerKeysIsSigned`: false on the frozen core. The statement is the
   law's sentence; the core falls short of it. This is the history the mender
   asked a breaker for.
5. `onlyAPersonSaysWhoseAgentIsHers` (second conjunct): false on a state that
   is not sound. The statement has no hypothesis on the state.

Broken, **worked by hand: 4 more** (not for the mender until checked):
`aLendToAnAgentNotHersNeedsTheRightToGive` (too weak),
`onlyAPersonAddsAKeyForHerself` (too weak, in one clause),
`everyActOnTheFixedPathIsSigned` and `anActOnAPartOrThePolicyIsUnsigned` (both
pin one reading the law leaves open). Also by hand: a second weakness of
`theBasesRecordIsItsLinesPolicy`.

Holds, as far as I read: `severalKeysAreOneVoice`, `anOwnerCountsOnce`,
`aRevokedKeyStopsWorkingWithinTheDoorsLag`.

What I did not do. I read these windows of `Core.lean`: `Party`, `Place`,
`Kind`, `Sender`, `Act`, the table types, `signed`, `placed`, `mustSign`,
`codeEnders`, `leaveFor`, `payloadOk`, `endBacked`, `startBacked`, `onKeys`,
`holdsKey`, `Backed`, `judgingPoint`, `BaseRecord.at`, `judge`, `policyOf`,
`baseStep`, `runBase`, `tBacked`, `Table.v3`. I did not read `refuser`,
`Allowed`, `viewOf`, `mayMake`, `liveWith` or `State.take`. So every "holds"
below is a reading of `Backed` and its parts, not a proof: a read of the key
in a refuser would break `anActOnAPartOrThePolicyIsUnsigned` and
`severalKeysAreOneVoice`, and I did not look. The mender's `:system` history
against `everyActOnTheFixedPathIsSigned` was not run again here.

## One row per statement

| statement | verdict | way | mark | smallest case |
|---|---|---|---|---|
| `everyActOnTheFixedPathIsSigned` | false on the core by the mender's `:system` close (not rerun). Beyond that: pins a choice | off target (pins) | by hand | The disjunct `unmade s.started ∧ ∃ os ∈ statesOf a, os.signatures` asks a signature on the act that makes a lane born with signatures on. `mustSign` (Core:1228) says of this "a session's reading: the law does not say". Law 32 says "in lanes that opt in"; whether the making act is already in such a lane is not said. The hypotheses otherwise match `mustSign` exactly (`signaturesOn` true gives `¬ unmade`, so the `else` branch). |
| `anActOnHerKeysIsSigned` | **false on the frozen core**; the sentence is the law's | the core, not the statement | **checked** | In the base: A drops her own key 91, signed. B and C give signed voices to the revoking of B's key 92. A, who holds no live key, sends it **unsigned**: taken. `Backed` (Core:1554) asks a signature on a keys act only when `holdsKey sender`; law 32 lets off only "her first key". The state is sound and reached by `runBase`. (D, who owns nothing, cannot do it: her act is refused `.live`, since she may not see B's key.) |
| `anActOnAPartOrThePolicyIsUnsigned` | holds on my reading of `Backed`; pins the same choice as the first row | off target (pins) | by hand | Its first hypothesis leaves the making act of a signed lane out of "every other act", the same session's reading. The four readers of `signed` under `Backed` (`mustSign`, the keys guard, `voiceSigned` in `payloadOk`, `ownKey` in `startBacked`) are all shut out by its two hypotheses: a voice is taken only where an owner state is started, so `voiceSigned` true gives `signaturesOn`; a key start outside a person's record fails `placed` with or without a key. |
| `severalKeysAreOneVoice` | holds | - | by hand | Both keys make `signed` true and nothing else in `Backed` reads the key. That it says nothing of weight is right: the second conjunct of `anOwnerCountsOnce` carries that. |
| `anOwnerCountsOnce` | holds | - | not empty: checked | The second conjunct's hypotheses can hold: voices 811 and 812 of A and 813 of B close `lane3`, and so do 811 and 813 (two `#guard`s). A core that counted A twice would take `cl [811, 812]`, and the conjunct then asks that `cl [811]` be taken, which it is not. |
| `aRevokedKeyStopsWorkingWithinTheDoorsLag` | holds | - | by hand | The two inequalities give `n ≤ a.stamp.base`; the judging point is at or after the act's stamp; so `policyFor` holds no `(p, k)`, `signed` is false, and `mustSign` is true (fixed, signatures on, a person). It covers only the fixed path where signatures are on; a revoked key on a keys act or on a making act is covered by the conclusions of the first two rows and of `onlyAPersonAddsAKeyForHerself`, which name `policyFor`. |
| `theBasesRecordIsItsLinesPolicy` | **false** | off target | **checked** | First conjunct: `(runBase Table.v3 s h).2.length = h.length + 1`. `Table.v3` has `pointsOnChange := true` (Core:2273): `baseStep` adds a point only for a taken act in the policy or a person's record. `runBase .v3 aBase3 [dropKey]` (refused) has 1 point, not 2; so has `[hand]` (taken, on a part). Law 7: "A base point counts the base's taken acts that changed its policy or a person's record." The statement's own pair says it: `(runBase .v3 aBase3 [dropKeyS, dropKeyS]).2.length == 2`, two acts and two points. |
| the same, second weakness | too weak | too weak | by hand | Only the count and the newest point are said. A `runBase` that rewrote every older point (say, to the first policy) keeps the length and the newest point, and an act stamped at an older point then reads a revoked key as held: "from that point on" is broken. Wanted: the record of `h` is a prefix of the record of `h ++ [a]`. |
| `everyKindSitsWhereTheTableSays` | **false on the frozen core** | off target | **checked** | First conjunct, `st.kind.onAPart → ∃ n, a.place = .part n`, with `.lent` in `onAPart`. D holds a hand of the global rules (by T), says agent 9 is hers, and lends the hand to it: kind `lent`, payload `.piece .globalRule`, place `.policy`, **taken**. `placed` (Core:1017) lets a lend sit where what it is lent from sits, and `startBacked`'s `.lend` branch (Core:1473) takes a hand lent to one's own agent. The 26 kinds are all covered by the statement's seven clauses (counted by hand). |
| `noRightReachesThePolicyOrAPersonsRecord` | **false on the frozen core** (second conjunct) | off target | **checked** | Agent 9 sets a global rule in the policy standing only on the lent hand 671: taken (`winningOrHanded`, Core:1497, takes a `.lent` of the piece). The statement's filter drops every `.lent` id; with 671 dropped the act stands on nothing and is refused. A lent hand is of kind `lent` and is not a permission of law 28. First conjunct (`rightOn`): holds. |
| `onlyAPersonAddsAKeyForHerself` | holds, weak in one clause | too weak | by hand | "Her first key by signing in": the second disjunct (never held a key) does not say she signed in. `Backed` asks `si.ways.contains a.sender.verifier` of every person; if another section states that, nothing is missing here. The third disjunct lacks "holds no live key", but `anActOnHerKeysIsSigned` covers that case. Law 56's third line (who revokes a key) has no statement in this file, as the mender says. |
| `onlyAPersonSaysWhoseAgentIsHers` | **false on a state that is not sound** (second conjunct) | off target (no hypothesis on `s`) | **checked** | `endBacked` reads `find started e`, the first item under an id; the statement speaks of every item under it. `s5`: the base after `giveMaker`, with a second item under id 641, an `agentOf` in B's record. D ends her right 641 in her own record: taken. The `agentOf` item is in `s5.started`, its id is ended, it sits in person 2's record and the sender is person 4. On sound states I found no break: `ownRecord` and `recordOwner` give both conjuncts. |
| `aLendToAnAgentNotHersNeedsTheRightToGive` | too weak | too weak | by hand | The conclusion is `∃ it ∈ s.started, st.src = some it.id ∧ rightOn it a.place = some g ∧ g.give`. The core (Core:1456 to 1470) asks more: the source is one she stands on and holds (`stood`), and `give` is read from `rightNow`, after narrowing and the caps of the lends above (laws 25, 26). A core that let her name anybody's permission as `src`, or one narrowed to no `give`, makes the statement true and breaks law 24 ("comes only from someone who holds it"). The plain words say "stands on a source"; the Lean does not. Wanted: `it.id ∈ a.standsOn`, `it.holder = a.sender.who`, and `rightNow s.started it a.place`. |

## For the mender and the next edition

- **Three statements are false as written, on sound, reached states**
  (`theBasesRecordIsItsLinesPolicy`, `everyKindSitsWhereTheTableSays`,
  `noRightReachesThePolicyOrAPersonsRecord`). No proof of them exists.
- The second and third turn on one thing: **a hand lent to one's own agent**
  is an item of kind `lent` that sits in the policy and backs a change to the
  policy. Either the statements leave a lend of a piece out (a lend sits where
  its source sits; the filter keeps a `.lent` whose payload is a piece), or
  the core is wrong to take it. Which is the law's is not mine to pick: laws
  22, 24 and 60 are read by the core's comment (Core:1330, 1473) to allow it,
  and laws 34 and 56 do not say where such a lend sits.
- **`anActOnHerKeysIsSigned`** stays as it is. The core's guard at Core:1554
  should let off only an act that starts her first key, as the mender wrote.
- **Soundness.** None of the ten statements about `judge` has a hypothesis on
  `s`. One is checked false on an unsound state; the others were not tried.
  `State.sound s = true` (or a reached state) is likely needed by more.

## The Lean of each checked break

`proofs/.lake/scratch/F_Identity/check.lean`, whole. Lean answered with the
five `#print axioms` lines and nothing else (no error, no failed `#guard`).

```lean
import Machine.Laws.F_Identity
import Machine.LawsPairs.F_Identity

open Machine Machine.Pairs Machine.LawsPairs

namespace FBreak

/-! ### 1. theBasesRecordIsItsLinesPolicy: false. -/
#guard base3 [dropKey] == [R .backed] && (runBase .v3 aBase3 [dropKey]).2.length == 1
#guard base3 [hand] == [T] && (runBase .v3 aBase3 [hand]).2.length == 1

theorem theBasesRecord_false : ¬ Laws.theBasesRecordIsItsLinesPolicy := fun h =>
  absurd (h.1 aBase3 [dropKey]).1 (by native_decide)

/-! ### 2. anActOnHerKeysIsSigned: false on the frozen core. -/
def dropA : Act := { endOf 701 (me 1 7 (some 11)) (.person 1) [91] with id := own (me 1) 701 }
def h2 : List Act :=
  [dropA, voice 684 2 102 (revokeB []) (some 100) (some 12),
   voice 683 3 103 (revokeB []) (some 100) (some 13)]
#guard base3 (h2 ++ [revokeB [684, 683]]) == [T, T, T, T]
def L2 := runBase .v3 aBase3 h2
def a2 : Act := (revokeB [684, 683]).atBasePoint L2.2.length
#guard judge .v3 L2.2 L2.1.state a2 == T && a2.sender.key == none && L2.1.state.sound

theorem anActOnHerKeys_false : ¬ Laws.anActOnHerKeysIsSigned := fun h => by
  obtain ⟨p, k, _, hk, _⟩ := h L2.2 L2.1.state a2 (by native_decide) (by native_decide)
    (Or.inr (by native_decide))
  have hn : a2.sender.key = none := by native_decide
  rw [hn] at hk
  cases hk

/-! ### 3. everyKindSitsWhereTheTableSays: false on the frozen core. -/
def lendHand : Act :=
  { id := own (me 4) 671, sender := me 4, place := .policy,
    starts := [{ id := 671, kind := .lent, holder := .agent 9, payload := .body (.piece .globalRule),
                 src := some 660, hangs := true }],
    standsOn := [660] }
def h3 : List Act := passBase (handTo 660 (.person 4) .globalRule) ++ [agentIsHers 670 4 9]
#guard base3 (h3 ++ [lendHand]) == [T, T, T, T, T]
def L3 := runBase .v3 aBase3 h3
def a3 : Act := lendHand.atBasePoint L3.2.length
#guard judge .v3 L3.2 L3.1.state a3 == T && L3.1.state.sound

theorem everyKindSits_false : ¬ Laws.everyKindSitsWhereTheTableSays := fun h => by
  obtain ⟨st, hst, hk⟩ : ∃ st ∈ a3.starts, st.kind = .lent := by native_decide
  obtain ⟨n, hn⟩ := (h L3.2 L3.1.state a3 (by native_decide) st hst).1
    (Or.inl (by rw [hk]; rfl))
  have hp : a3.place = .policy := by native_decide
  rw [hp] at hn
  cases hn

/-! ### 4. noRightReachesThePolicyOrAPersonsRecord, second conjunct: false on
the frozen core. -/
def L4 := runBase .v3 aBase3 (h3 ++ [lendHand])
def a4 : Act := (setRule 672 (Pairs.agent 9) [671]).atBasePoint L4.2.length
#guard base3 (h3 ++ [lendHand, setRule 672 (Pairs.agent 9) [671]]) == [T, T, T, T, T, T]
#guard judge .v3 L4.2 L4.1.state a4 == T && L4.1.state.sound

theorem noRightReaches_false : ¬ Laws.noRightReachesThePolicyOrAPersonsRecord := fun h =>
  absurd (h.2 L4.2 L4.1.state a4 (Or.inl (by native_decide)) (by native_decide))
    (by native_decide)

/-! ### 5. onlyAPersonSaysWhoseAgentIsHers, second conjunct: false on a state
that is not sound. -/
def s5 : State :=
  let s := (runBase .v3 aBase3 [giveMaker]).1.state
  match find s.started 641 with
  | some it => { s with started := s.started ++
      [{ it with kind := .agentOf, holder := .agent 9, place := .person 2 }] }
  | none => s
def end5 : Act := endOf 673 (me 4) (.person 4) [641]
#guard judge .v3 b0 s5 end5 == T && !s5.sound

theorem onlyAPersonSays_false_unsound : ¬ Laws.onlyAPersonSaysWhoseAgentIsHers := fun h => by
  obtain ⟨it, hmem, hid, hk, hpl⟩ : ∃ it ∈ s5.started,
      it.id ∈ end5.ends ∧ it.kind = .agentOf ∧ it.place = .person 2 := by native_decide
  obtain ⟨p, hp, hs⟩ := (h b0 s5 end5 (by native_decide)).2 it hmem hid hk
  rw [hpl] at hp
  cases hp
  exact absurd hs (by native_decide)

/-! ### 6. anOwnerCountsOnce, second conjunct: not empty. -/
#guard verdicts .v3 b0 lane3
  [voice 811 1 101 (cl []) (some 100), voice 812 1 101 (cl []) (some 100),
   voice 813 2 102 (cl []) (some 100), cl [811, 812, 813]] == [T, T, T, T]
#guard verdicts .v3 b0 lane3
  [voice 811 1 101 (cl []) (some 100), voice 812 1 101 (cl []) (some 100),
   voice 813 2 102 (cl []) (some 100), cl [811, 813]] == [T, T, T, T]

end FBreak
```

Two probe files sit beside it (`probe.lean`, `probe2.lean`): the `#eval`s
that led here, the refused D history among them. They hold no claim that is
not in `check.lean`.

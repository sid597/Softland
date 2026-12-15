# D_Owners: the break of the statements (stage 2)

Frozen core d7a609cc; `proofs/Machine/Laws/D_Owners.lean` as the mend left it (8653f8c7).
Judge: `lake env lean .lake/scratch/D_Owners/break.lean` from `proofs/`, clean: every `#guard`
passes and every `theorem bN : ¬ Laws.<statement>` below is accepted (by `native_decide`).

**Read: 31 statements. Broken: 10 checked in Lean (9 with a refutation of the statement itself,
1 with a history), 4 by hand.** 17 hold as far as I could push them.

What the checked breaks are, in three groups:

- **False on the frozen core, at a state that is reached** (6): `aLimitAppliesOnlyToWritesAndGives`,
  `systemOwnsNothingAndWritesNoFact`, `aWellMadeStateStaysWellMade`, `whatAClosedLaneTakes`,
  `aSecondChallengeChangesNothing`, `herAnswerStopsHerClock`. In the first three the core does
  what the law forbids, so the mend is the core's or `LawsDefs`'s (next edition), not the
  statement's. In the last three the statement claims more than the core of edition 2 does
  (a lane that chose `voiceLent`; a voice for an act nobody can send).
- **False only at a well-made state that no history reaches** (3): `anActThatTakesTPassesInOneWay`,
  `herVoiceIsTakenBack`, `aClosedLaneStaysClosed` part 2. `State.wellMade` does not say that a
  voice sits on the fixed path, that a voice is held by the holder of the ownership it hangs on,
  or that a line has one "open". `LawsDefs` is frozen, so each statement needs the hypothesis
  itself, or these go to the next edition of `wellMade`.
- **Too weak** (1): `whoMayMakeALaneIsThePolicys`.

## One row per statement

| # | statement | verdict | way | mark | smallest case |
|---|---|---|---|---|---|
| 1 | `aWellMadeStateStaysWellMade` | **broken** | false on the core | Lean `b4a` | The base's first state `aBase3` is well made. The owners hand the global rules to person 4 by T; she lends the hand to her own agent 9 (`lendHand`, taken: laws 22, 24, 60). The state is no longer well made: `hangsOnEarlier` lets a thing hang only on an ownership, a given or a lent, and this lend hangs on a hand. From then on every statement that asks `s.wellMade` says nothing of that base. |
| 2 | `onlyAPersonIsAnOwner` | holds | | by hand | The key is asked by the signatures of the state the act says, not of the current one: the mender's stated reading of "when she is seated". Not broken; a choice the law's words allow. |
| 3 | `everyWeightIsAtLeastOne` | holds | | by hand | `refuser` checks `lawfulState` on every state an act says, the making act's too. |
| 4 | `theOwnerStateSaysWhoOwns` | holds | | by hand | Not reached by row 1's history (`ownersAsSaid` stays true there). |
| 5 | `theOwnerStateIsWhatTheActSays` | holds | | by hand | |
| 6 | `onlyAnOwnerActChangesTheOwnerState` | holds | | by hand | |
| 7 | `anActThatTakesTPassesInOneWay` | **broken** | false at a well-made state; and empty for a base with a lent hand | Lean `b4b`, guard | (a) `sBad`: `lane3` with two voice items for the close put in, the first hanging on A's ownership 101 and held by person 9. Well made; the close is taken (the core reads only `v.src`); the conclusion's `v.holder = .person seat.person` is false. (b) After row 1's history the agent changes a global rule on the lent hand with no voice (taken, lawful), `takesT` says it takes T (`standsOnHandOf` reads only kind `hand`, not a lend of one), and only the lost `wellMade` keeps the statement from being false there: `takesT` is off target for a lent hand. |
| 8 | `aVoiceIsUsedUpByTheActItLetsThrough` | holds | | by hand | Follows from `liveWith` (a started id is never new again, an ended id is never ended again). It is the law's sentence only together with row 7's "agrees to this act's content". |
| 9 | `aVoiceIsItsOwnersOwnAct` | broken | too weak | by hand | Where `voiceLent = true` nothing is said of the sender: a core that let anyone who has signed in send another owner's voice there makes it true. The core asks a lend from that ownership (`voiceLentBy`); the statement could say `∃ l, l.kind = .lent ∧ l.src = st.src ∧ l.id ∈ a.standsOn ∧ l.holder = a.sender.who`. |
| 10 | `onlyItsOwnerTakesAVoiceBack` | broken | too weak | by hand | No statement of D says that where `voiceTakenBack = false` nobody takes a voice back: a core that ignored the value makes this one and row 11 true. |
| 11 | `herVoiceIsTakenBack` | **broken** | false at a well-made state | Lean `b5` | `sV`: `lane3` with a voice of person 1 that sits in part 5. Well made, the voice stands, every hypothesis holds; her taking back on the fixed path is refused `.code` (`placed`). Needs `v.place = .fixed`. |
| 12 | `anOwnerActIsJudgedByTheStateItLeaves` | broken | too weak | by hand | The hypotheses still take two of the core's own checks on trust: `seatsAccount` (in `anOwnerActAsSaid`) and `votersOf` (in "the voices win"). A core whose `seatsAccount` is `false` takes no owner act and makes it true. Otherwise I walked `liveWith`, `Backed` and `refuser` for it and found no refusal the hypotheses leave open. |
| 13 | `aLimitAppliesOnlyToWritesAndGives` | **broken** | false on the core; the core breaks law 19 | Lean `b1` | `lane3`; A gives D a right on part 5 (301); A sets part 5's limit to 0; D narrows her own 301 to see alone: refused `.limit`. The act starts one narrowing, which only takes away (law 26). The table gives `narrowing` level 2, so limits reach it (and a closed lane refuses it). |
| 14 | `onlyTheMakingOfALaneIsJudgedByThePolicy` | holds | | by hand | The longest chain of lends is read only by a lend, which sits in a part or the policy, never on the fixed path. |
| 15 | `whatOnlyTakesAwayIsAtLevelZero` | holds | | by hand | It is about the level only, as the mender says; no statement of D turns level 0 into "taken" (`mustTake` is not in `Laws/`). |
| 16 | `theBaseNeverCloses` | holds | | by hand | |
| 17 | `aClosedLaneStaysClosed` | **broken** | part 2 false at a well-made state | Lean `b6` | `s2`: `lane3` with a second "open" (999) and the first (99) ended. Well made, `openOf = .closed`, and with the empty history the "open" 999 is not ended. `wellMade` does not say one "open". |
| 18 | `whatAClosedLaneTakes` | **broken** | false on the core, at a reached state | Lean `b7` | `lane3` closed by T. Owner A gives a voice for the act "end the owner state 100" (fixed path, no starts, ends `[100]`): taken. `contentLevel` is 0 because no kind but ownership, lane and sign-in way has an end level, though nobody can end an owner state. The statement lets a voice through only for ends that are `endsFreely`. The same for a voice that names the end of a challenge or an "I am here". |
| 19 | `aClosedLaneStaysReadable` | holds | | by hand | |
| 20 | `aRemovalBySilenceIsTaken` | broken | too weak | by hand | As row 12: `seatsAccount` and `votersOf` on trust. The state it leaves is lawful whenever the old one is (worked: if T' is the rest's weight and one seat reaches it, the others weigh 0). |
| 21 | `aRemovalWithoutTheVoicesRestsOnSilence` | holds | | by hand | |
| 22 | `onlyAnOwnerChallengesAnother` | holds | | by hand | |
| 23 | `anOwnerMayChallengeAnother` | holds | | by hand | |
| 24 | `aSecondChallengeChangesNothing` | **broken** | false on the core where the lane chose `voiceLent` | Lean `b8` | `lane3`; by T the owners set `voiceLent := true`; A lends from her ownership to agent 9; B challenges A; agent 9 sends a voice of A's on the lend. The sender is not person 1, a challenge against her is open, and her clock stops: `timedOut` goes from true to false (timer 0, time 100). Law 21 counts "a voice of hers"; the statement says "no act of anybody else". |
| 25 | `herAnswerStopsHerClock` | **broken** | part 1 false on the core where the lane chose `voiceLent` | Lean `b9` | Same lane; B lends from her ownership to person 1; B challenges A; A sends a voice of B's on the lend: a taken act of A's on the fixed path, `stops` the default before and after, and A's time has still run out (the item is B's, so it answers nothing for A). Either the core breaks "any taken act of hers on the fixed path stops the clock", or the statement has to leave this act out. |
| 26 | `anIAmHereIsTakenWhileSheOwns` | holds | | by hand | It asks no `wellMade`; I found no state that refuses it. |
| 27 | `noSetOfOwnersGainsByAShorterTimer` | holds | | by hand | |
| 28 | `systemOwnsNothingAndWritesNoFact` | **broken** | false on the core; the core breaks law 23 | Lean `b2` | `aBase3`; owner A starts, in her own record, a right to make lanes whose holder is `:system` (`sysMaker`): taken. `payloadOk` asks nothing of a maker's holder, and `placed` sends a holder that is no person to the sender's record. (`policyOf` then reads no makers row from it.) |
| 29 | `whoMayMakeALaneIsThePolicys` | **broken** | too weak | Lean guard (the verdict); that the statement holds of it, by hand | With a base record that holds the row `(:system, 4)`, `:system` makes a lane whose one owner is person 4: taken. With the row `(person 2, 4)`, person 2 does. Law 55: "the person who made it, or the person whose agent made it". The statement's second disjunct asks only that the base holds the sender as making lanes for her, whoever the sender is; it should ask an agent. Not checked: whether a base that is reached can hold such a row. |
| 30 | `aPersonWhoHasSignedInMakesALane` | holds | | by hand | Not run. |
| 31 | `aLaneIsMadeOnce` | holds | | by hand | |

## Not said by any statement of D (by hand)

- Law 20, "its owners may still switch the silence timer on, by T": only the negative side is
  said (`whatAClosedLaneTakes` lets it through). A core that refused it in a closed lane makes
  every statement of D true.
- Law 18's two bullets and "a person holds one ownership", as safety: `meetsLaws17And18` is used
  only as a hypothesis (rows 12, 20). D says of a reached owner state only that weights are at
  least 1. If `Statements.lean` does not say the rest, nothing does.
- Law 53, the value `voiceTakenBack = false` (row 10).

## For the next edition (the mender changes neither file)

- `Core.lean`: `narrowing` at level 2 (row 13); `payloadOk` on a maker's holder (row 28);
  `contentLevel` for an end nobody can make (row 18); what a lent voice does to the clock of the
  one who sends it and of the one who holds it (rows 24, 25).
- `LawsDefs.lean`: `hangsOnEarlier` and a lend of a hand (row 1); `standsOnHandOf` and a lend of
  a hand (row 7b); `wellMade` on where a voice sits, who holds it, and one "open" (rows 7a, 11, 17).

## The Lean of the checked breaks

`proofs/.lake/scratch/D_Owners/break.lean`, whole. `b1 … b9` are the refutations; the `#guard`s
after the `#eval`s say the same as histories.

```lean
import Machine.Laws.D_Owners
import Machine.LawsPairs.Fixtures

namespace Machine.LawsPairs
open Machine.Pairs

/-! Scratch of the breaker of D_Owners. Frozen core d7a609cc. -/

#eval lane3 == State.lane threeOwners 2 100 99

/-! B1. aLimitAppliesOnlyToWritesAndGives: a narrowing is refused in a limit's name -/
def nar : Act :=
  { id := own (me 4) 380, sender := me 4, place := .part 5,
    starts := [{ id := 380, kind := .narrowing, holder := .person 4,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some 301 }] }
def hLim : List Act := [g1, control 340 (me 1) 101 5 .limit (.num 0)]
#eval verdicts .v3 b0 lane3 (hLim ++ [nar])
#eval verdicts .v3 b0 lane3 [g1, nar]
theorem b1 : ¬ Laws.aLimitAppliesOnlyToWritesAndGives := fun h =>
  absurd (h b0 (stateOf hLim) nar (by native_decide)).2 (by native_decide)

/-! B2. systemOwnsNothingAndWritesNoFact: an owner of the base starts a right to make
lanes held by `:system`, in her own record -/
def sm : Start := { id := 641, kind := .maker, holder := .system, payload := .body .none }
def sysMaker : Act :=
  { id := own (me 1) 641, sender := me 1, place := .person 1, starts := [sm], standsOn := [101] }
#eval base3 [sysMaker]
#eval judge .v3 b0 aBase3 sysMaker
#eval (policyOf (runBase .v3 aBase3 [sysMaker]).1.state).makers
theorem b2 : ¬ Laws.systemOwnsNothingAndWritesNoFact := fun h =>
  (h b0 aBase3 sysMaker (by native_decide)).1 sm (List.Mem.head _) (by decide) rfl

/-! B3. whoMayMakeALaneIsThePolicys: `:system` makes a lane for person 4 -/
def sysS : Sender := { who := .system }
def sysMake (s : Sender) : Act :=
  { id := own s 10, sender := s, place := .fixed,
    starts := [{ id := 10, kind := .lane, holder := .person 4, payload := .body .none },
               { id := 11, kind := .ownership, holder := .person 4, payload := .body .none },
               { id := 12, kind := .ownerState, holder := s.who,
                 payload := .body (.owners { seats := [⟨11, 4, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }
def polSys (who : Party) : BaseRecord := [{ pol0 with makers := [(900, who, 4)] }]
#eval judge .v3 (polSys .system) {} (sysMake sysS)
#eval judge .v3 (polSys (.reaction 3)) {} (sysMake (reaction 3))
#eval judge .v3 (polSys (.person 2)) {} (sysMake (me 2))
#eval judge .v3 b0 {} (sysMake (me 2))

/-! B4. the well-made state: a lend of a hand; a voice held by another -/
def bAg : BaseRecord := [{ pol0 with agents := [(9, 4)] }]
def lendHand : Act :=
  { id := own (me 4) 662, sender := me 4, place := .policy,
    starts := [{ id := 662, kind := .lent, holder := .agent 9,
                 payload := .body (.piece .globalRule), src := some 660, hangs := true }],
    standsOn := [660] }
def hHand : List Act := passBase (handTo 660 (.person 4) .globalRule) ++ [lendHand]
def agRule : Act := setRule 663 (agent 9) [662]
#eval verdicts .v3 bAg aBase3 (hHand ++ [agRule])
#eval (aBase3.wellMade, (run .v3 bAg aBase3 hHand).state.wellMade,
  takesT (run .v3 bAg aBase3 hHand).state agRule)
theorem b4a : ¬ Laws.aWellMadeStateStaysWellMade := fun h =>
  absurd ((h aBase3 (by native_decide)).1 bAg hHand) (by native_decide)

def vItem (id : Id) (p : Nat) (seat : Id) (target : Act) (pl : Place := .fixed) : Item :=
  { id := id, kind := .voice, holder := .person p, payload := .names (contentOf target) (some 100),
    src := some seat, hangs := true, place := pl }
def sBad : State :=
  { lane3 with started := lane3.started ++ [vItem 901 9 101 (cl []), vItem 902 2 102 (cl [])] }
#eval (sBad.wellMade, judge .v3 b0 sBad (cl [901, 902]), takesT sBad (cl [901, 902]))
#eval (citedVoices (cl [901, 902]) sBad.started).map (fun v =>
  threeOwners.any (fun seat => v.src == some seat.id && v.holder == .person seat.person))

/-! B5. herVoiceIsTakenBack: a voice that sits in a part -/
def sV : State :=
  { lane3 with started := lane3.started ++ [vItem 901 1 101 (cl []) (.part 5)] }
def tb : Act := endOf 353 (me 1) .fixed [901]
#eval (sV.wellMade, judge .v3 b0 sV tb, stands sV.started sV.ended 901,
  signaturesOn .v3 sV, ownerState sV.started == some (100, os3 2))

/-! B6. aClosedLaneStaysClosed, part 2: two "open"s -/
def lane2 : Item := { id := 999, kind := .lane, holder := .system, payload := .body .none, place := .fixed }
def s2 : State := { lane3 with started := lane3.started ++ [lane2], ended := [99] }
#eval (s2.wellMade, openOf s2 == .closed, s2.ended.contains 999)
theorem b6 : ¬ Laws.aClosedLaneStaysClosed := fun h =>
  absurd (h.2 b0 s2 [] (by native_decide) (by native_decide) lane2 (by native_decide) rfl)
    (by native_decide)

/-! B7. whatAClosedLaneTakes: a voice for an act that ends the owner state -/
def sC : State := (run .v3 b0 lane3
  [voice 351 1 101 (cl []) (some 100), voice 352 2 102 (cl []) (some 100), cl [351, 352]]).state
def endState : Act := endOf 372 (me 1) .fixed [100]
def vEnd : Act := voice 371 1 101 endState (some 100)
#eval (sC.wellMade, openOf sC == .closed, judge .v3 b0 sC vEnd)
#eval ((contentOf endState).starts.isEmpty, (find sC.started 100).map (·.kind.endsFreely),
  silentShape sC.started (contentOf endState), timerOnShape sC.started (contentOf endState),
  timerOnShape sC.started (contentOf vEnd), vEnd.ends.isEmpty)
#eval judge .v3 b0 sC (voice 373 1 101 (endOf 374 (me 1) .fixed [351]) (some 100))

/-! B8. aSecondChallengeChangesNothing, herAnswerStopsHerClock: a lent voice -/
def osL : OwnerState := { os3 2 with voiceLent := true }
def lentOn (v : List Id) : Act := ownerAct 800 (me 1) 100 osL v
def lendOwn : Act := lend 320 (me 1) 101 (.agent 9) ⟨5, false, true, false⟩
def hL : List Act := passTwo lentOn ++ [lendOwn, challenge 361 2 102 1]
def lentVoice : Act :=
  { id := own (agent 9) 390, sender := agent 9, place := .fixed,
    starts := [{ id := 390, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (cl [])) (some 800), src := some 101, hangs := true }],
    standsOn := [320] }
def clockOf (h : List Act) (p : Nat) : Bool :=
  timedOut .v3 (run .v3 b0 lane3 h).state.started (run .v3 b0 lane3 h).state.sent (some 0)
    { time := 100 } p
#eval verdicts .v3 b0 lane3 (hL ++ [lentVoice])
#eval (clockOf hL 1, clockOf (hL ++ [lentVoice]) 1)
theorem b8 : ¬ Laws.aSecondChallengeChangesNothing := fun h =>
  absurd (h b0 threeOwners 2 100 99 none false hL lentVoice 1 (by decide) (by native_decide)
    (some 0) { time := 100 }) (by native_decide)

def hP : List Act :=
  passTwo lentOn ++ [lend 321 (me 2) 102 (.person 1) ⟨5, false, true, false⟩, challenge 361 2 102 1]
def otherVoice : Act :=
  { id := own (me 1) 391, sender := me 1, place := .fixed,
    starts := [{ id := 391, kind := .voice, holder := .person 2,
                 payload := .names (contentOf (cl [])) (some 800), src := some 102, hangs := true }],
    standsOn := [321] }
#eval verdicts .v3 b0 lane3 (hP ++ [otherVoice])
#eval (clockOf hP 1, clockOf (hP ++ [otherVoice]) 1)
theorem b9 : ¬ Laws.herAnswerStopsHerClock := fun h =>
  absurd (h.1 b0 (stateOf hP) otherVoice 1 800 osL (by native_decide) rfl (by native_decide)
    (by native_decide) rfl rfl (some 0) { time := 100 }) (by native_decide)

/-! The same, as guards and as refutations of the statements -/
#guard verdicts .v3 b0 lane3 (hLim ++ [nar]) == [T, T, R .limit]
#guard base3 [sysMaker] == [T] && judge .v3 b0 aBase3 sysMaker == T
#guard judge .v3 (polSys .system) {} (sysMake sysS) == T &&
  judge .v3 (polSys (.person 2)) {} (sysMake (me 2)) == T
#guard verdicts .v3 bAg aBase3 (hHand ++ [agRule]) == [T, T, T, T, T] && aBase3.wellMade &&
  !(run .v3 bAg aBase3 hHand).state.wellMade && takesT (run .v3 bAg aBase3 hHand).state agRule
#guard sBad.wellMade && judge .v3 b0 sBad (cl [901, 902]) == T && takesT sBad (cl [901, 902])
#guard sV.wellMade && judge .v3 b0 sV tb == R .code
#guard s2.wellMade && openOf s2 == .closed && !s2.ended.contains 999
#guard sC.wellMade && openOf sC == .closed && judge .v3 b0 sC vEnd == T
#guard verdicts .v3 b0 lane3 (hL ++ [lentVoice]) == [T, T, T, T, T, T] &&
  clockOf hL 1 && !clockOf (hL ++ [lentVoice]) 1
#guard verdicts .v3 b0 lane3 (hP ++ [otherVoice]) == [T, T, T, T, T, T] &&
  clockOf (hP ++ [otherVoice]) 1

theorem b4b : ¬ Laws.anActThatTakesTPassesInOneWay := fun h => by
  obtain ⟨x, os, hos, _, hv, _⟩ := h b0 sBad (cl [901, 902]) (by native_decide)
    (by native_decide) (Or.inl (by native_decide))
  have e : ownerState sBad.started = some (100, os3 2) := by native_decide
  rw [e] at hos
  cases hos
  exact absurd (hv (vItem 901 9 101 (cl [])) (by native_decide)).2.2.2 (by native_decide)

theorem b5 : ¬ Laws.herVoiceIsTakenBack := fun h =>
  absurd (h b0 sV 1 (vItem 901 1 101 (cl []) (.part 5)) tb 100 (os3 2) (by native_decide)
    (by native_decide) rfl (by native_decide) rfl rfl (by native_decide) rfl rfl rfl rfl rfl rfl
    (by native_decide) (fun hs => absurd hs (by native_decide))) (by native_decide)

def vEndStart : Start :=
  { id := 371, kind := .voice, holder := .person 1,
    payload := .names (contentOf endState) (some 100), src := some 101, hangs := true }
theorem hsome100 : (find sC.started 100).isSome = true := by native_decide
theorem b7 : ¬ Laws.whatAClosedLaneTakes := fun h => by
  have h1 := (h b0 sC vEnd (by native_decide) (by native_decide) (by native_decide)).1
    vEndStart (by native_decide)
  rcases h1 with h1 | h1 | ⟨_, c, u, hp, hc⟩ | ⟨_, _, _, hne, _⟩ | h1
  · exact absurd h1 (by decide)
  · exact absurd h1 (by decide)
  · have hp' : Payload.names (contentOf endState) (some 100) = Payload.names c u := hp
    injection hp' with hc' _
    subst hc'
    rcases hc with ⟨_, hall⟩ | hs | ht
    · exact absurd (hall 100 (by native_decide) _ (Option.some_get hsome100).symm)
        (by native_decide)
    · exact absurd hs (by native_decide)
    · exact absurd ht (by native_decide)
  · exact hne rfl
  · exact absurd h1 (by native_decide)

#print axioms b1
end Machine.LawsPairs
```

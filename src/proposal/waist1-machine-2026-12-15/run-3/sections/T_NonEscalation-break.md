# Section T (Non-escalation): break of the mended statement, on the frozen core d7a609cc

Statements read: 1 (`nonEscalation`, five parts, with its pairs and the mender's report).
Broken: 1. **Checked in Lean: 2 breaks, each a proof of `¬ nonEscalation`** (the
statement as written is false on the frozen core, so no proof of it exists).
**By hand: 5 "too weak" claims**; for each the case is checked in Lean (the core
refuses it and the part's conclusion still holds of it, or the guard does not
see it), and only the step "a core that took it would still make the statement
true" is by hand.

Judge: `lake env lean .lake/scratch/T_NonEscalation/breaks.lean` from `proofs/`:
no error, every `#guard` passes, both theorems check. The theorems use
`native_decide` (the axioms printed are `propext` and the `native_decide`
ones): the evaluations are the compiler's, not the kernel's.

## One row per part

| Part | Verdict | Way | Mark | Smallest case |
|---|---|---|---|---|
| 5, removal by silence | **broken: false on the core** | off target (says more than law 21: it forbids the removal itself) | checked in Lean, `part5_false` | `lane3t` (A, B, C, timer 10). A challenges B and C at 0, gives her voice 363 for the removal, sends `removeBC [363] 10`. It is taken, A sent it, and B's time had run out at 10 before it and has not after it: B has no seat left, so `timedOut` reads no challenge (`since = []`). |
| 1, voices their owners sent | **broken: false on the core where `voiceLent` is on** | off target (pins law 53's third default, which the law makes a value of the owner state) | checked in Lean, `part1_false_where_voices_are_lent` | `lane3` with `voiceLent := true` in its owner state (well begun). A lends from her ownership 101 to agent 9; agent 9 sends voice 353 in A's name; B gives 352; `cl [353, 352]` is taken. The record holds no taken act of a person that started 353, which `backedByTheirOwners` asks. |
| 5, same setting | broken, same cause | off target | checked in Lean (`#guard`) | `lane3t` with `voiceLent := true`: A challenges B, B lends to agent 9, agent 9 gives a voice in B's name (taken). B's time had run out at 10 and has not after an act B did not send. |
| 1, the guard `takesT` | too weak | law 56: "a new first key once the base's owners allow it, by T" is not an act that takes T for the statement | guard checked in Lean (`isPiece .v3 .keyLeave = false`, `takesT aBase3 leave = false`, while the table's entry has `startedBy = .winning`); the mutant by hand | An act that only starts a `keyLeave`. A core that took it from one owner alone leaves all five parts true. |
| 1, the guard `takesT` | too weak | law 17: an ownership is ended or started only by the owner act; an act that ends an ownership and starts no owner state is not seen | guard checked in Lean (`takesT lane3 (endOf 309 (me 1) .fixed [102] [101]) = false`; the core refuses it, `R .backed`); the mutant by hand | A ends B's ownership 102 with no owner state. A core that took it leaves the statement true. |
| 4, gives and lends | too weak | law 24: "passing a right to another person needs the right to give it". Part 4 asks only `r.within q`, so a right with no give flag passes from a holder who has no give flag | case checked in Lean (core refuses, `R .backed`; `p4 = true`); the mutant by hand | A gives D see on part 5 with no right to give; D gives see to C. Same for D's lend of see to person C: lending "to one's own agent or run" is all that comes with holding, and part 4 does not say to whom a lend goes. |
| 4, gives and lends | too weak | law 24: "only from someone who holds it". Part 4 asks `it ∈ started` and `rightNow`, and neither reads `ended` | case checked in Lean (core refuses, `R .live`; 304 is in `ended`; `p4 = true`); the mutant by hand | A gives D see+give (304), A ends 304, D gives from 304. |
| 4, gives and lends | too weak | a `release` (law 45, "a lend of kind release") and a `maker` right are permissions passed on, and part 4 names only `.given` and `.lent` | by hand (read from the statement) | An act that starts a `release` with any `src`. |
| 2, keys | holds | | by hand | The base's keys are read by holder (`policyOf`), which is what part 2 pins; a slot does not displace another's key. Pairs show it is not empty. |
| 3, hands | holds | | by hand | `takesT` reads `standsOnHandOf` without asking the hand is live, and part 3 then asks a live hand of the same piece, so a dead hand is closed from both sides. |
| 1, content and signatures | holds as far as tried | | by hand | The signature clause reads `mustSign` on the current state; with `voiceDiesWithState := false` a voice outlives its owner state and the clause, and "given under the state that is current", would both pin a default. Not run. |

Not empty: the pairs show a taken act for every part.

## What goes back to the mender (checked only)

1. **Part 5 forbids the removal it is about.** Any taken act that takes d's
   seat out of the current owner state flips `timedOut` to false for her: the
   removal by silence itself, and an owner act by T that removes her. The law
   forbids neither. By hand, the same holds for an owner act by T that gives
   her a new ownership id (`challengesOwnership` drops the earlier challenges)
   or widens `stops`. All of these are owner acts and so in part 1. A mend
   that keeps the intent: part 5 speaks of acts that start no owner state, or
   concludes "still run out, or she holds no seat".
2. **Parts 1 and 5 pin "a voice cannot be lent".** Where the owner state says
   `voiceLent := true` the core takes an agent's voice in the owner's name
   (`voiceLentBy`), it counts toward T, and it stops her clock. The docstring
   marks "the three defaults of law 53" pending, but the statement is said of
   every well-begun state, this one included, so it is false and not only
   pending. Either the statement is said of owner states at the defaults, or
   "she sent it" becomes "she, or one who stood on a lend from her ownership
   where voices are lent" and part 5's "did not send herself" follows it.

The by-hand rows are for the runner: the give flag is E's statement
(`passingARightToAPersonNeedsTheRightToGive`, per the mender), so only the
ended source, the `keyLeave` guard and the bare end of an ownership are said
nowhere in this section.

## The Lean of the checked breaks

Whole file: `proofs/.lake/scratch/T_NonEscalation/breaks.lean` (94 lines;
`explore.lean` beside it is the first look, not the judge).

```lean
import Machine.Laws.T_NonEscalation
import Machine.LawsPairs.T_NonEscalation
open Machine Machine.Pairs Machine.LawsPairs Machine.Laws

/-! # Break 1: part 5 is false on the frozen core, at the removal by silence itself -/
def l3 : Line := run .v3 b0 lane3t ((hCapture 10).take 3)
def rm : Act := removeBC [363] 10
#guard l3.answer .v3 b0 rm == .judged .taken
#guard rm.sender.who == .person 1
#guard timedOut .v3 l3.state.started l3.state.sent (some 10) { time := 10 } 2
#guard !timedOut .v3 (l3.step .v3 b0 rm).state.started (l3.step .v3 b0 rm).state.sent (some 10) { time := 10 } 2

theorem part5_false : ¬ nonEscalation := by
  intro h
  unfold nonEscalation at h
  obtain ⟨_, h5⟩ := h
  have h' := h5 b0 l3 rm (some 10) { time := 10 } 2 (Or.inl (by native_decide)) (by native_decide)
  exact absurd h' (by native_decide)

/-! # Break 2: part 1 is false on the frozen core where the owner state lends voices -/
def lentOn (s : State) : State := { s with started := s.started.map (fun it =>
  match it.payload with
  | .body (.owners os) => { it with payload := .body (.owners { os with voiceLent := true }) }
  | _ => it) }
def lane3L : State := lentOn lane3
def agentVoice : Act :=
  { voice 353 1 101 (cl []) (some 100) with id := own (agent 9) 353, sender := agent 9, standsOn := [320] }
def hLent : List Act :=
  [lend 320 (me 1) 101 (.agent 9) ⟨5, true, true, true⟩, agentVoice, voice 352 2 102 (cl []) (some 100)]
#guard lane3L.wellBegun
#guard verdicts .v3 b0 lane3L (hLent ++ [cl [353, 352]]) == [T, T, T, T]
#guard !backed (run .v3 b0 lane3L hLent) {} (cl [353, 352])

theorem part1_false_where_voices_are_lent : ¬ nonEscalation := by
  intro h
  unfold nonEscalation at h
  obtain ⟨h1, _⟩ := h
  have hl := (h1 lane3L (by native_decide)).1 b0 hLent (cl [353, 352])
  dsimp only at hl
  have hb := ((hl (by native_decide)).1 (by native_decide)).1
  obtain ⟨x, os, _, hv, _⟩ := hb
  have D : ∃ v ∈ citedVoices (cl [353, 352]) (run .v3 b0 lane3L hLent).state.started,
      ∀ j ∈ (run .v3 b0 lane3L hLent).record,
        ¬ (j.verdict = .taken ∧ j.act.sender.who.isPerson = true ∧
            ∃ st ∈ j.act.starts, st.kind = .voice ∧ st.id = v.id) := by native_decide
  obtain ⟨v, hvmem, hno⟩ := D
  obtain ⟨_, _, seat, _, _, _, j, hj, hjt, hjs, hst⟩ := hv v hvmem
  exact hno j hj ⟨hjt, by rw [hjs]; rfl, hst⟩

-- the same setting, part 5: B's agent gives a voice in B's name and B's clock stops
def lane3tL : State := lentOn lane3t
def bAgentVoice : Act :=
  { voice 353 2 102 (cl []) (some 100) with id := own (agent 9) 353, sender := agent 9, standsOn := [320] }
def hB : List Act := [challenge 361 1 101 2, lend 320 (me 2) 102 (.agent 9) ⟨5, true, true, true⟩]
#guard lane3tL.wellBegun && verdicts .v3 b0 lane3tL (hB ++ [bAgentVoice]) == [T, T, T]
#guard (let l := run .v3 b0 lane3tL hB
  timedOut .v3 l.state.started l.state.sent (some 10) { time := 10 } 2 &&
  !timedOut .v3 (l.step .v3 b0 bAgentVoice).state.started (l.step .v3 b0 bAgentVoice).state.sent (some 10) { time := 10 } 2)
```

The cases behind the by-hand rows (same file, all `#guard`s pass):

```lean
/-! # Part 4: what its conclusion lets through (the Bool reading of part 4's body) -/
def p4 (l : Line) (a : Act) : Bool := a.starts.all (fun st => !(st.kind == .given || st.kind == .lent) ||
  l.state.started.any (fun it => st.src == some it.id && it.holder == a.sender.who &&
    (match rightNow l.state.started it a.place, st.payload with
     | some q, .body (.right r) => r.within q
     | _, _ => false)))
def gSee : Act := give 304 (me 1) 101 (.person 4) ⟨5, true, false, false⟩
def see : Right := ⟨5, true, false, false⟩
#guard verdicts .v3 b0 lane3 [gSee, give 306 (me 4) 304 (.person 3) see] == [T, R .backed]
#guard p4 (run .v3 b0 lane3 [gSee]) (give 306 (me 4) 304 (.person 3) see)
#guard verdicts .v3 b0 lane3 [gSee, lend 307 (me 4) 304 (.person 3) see] == [T, R .backed]
#guard p4 (run .v3 b0 lane3 [gSee]) (lend 307 (me 4) 304 (.person 3) see)
def endIt : Act := endOf 308 (me 1) (.part 5) [304] [101]
def dGives2 : Act := give 306 (me 4) 304 (.person 3) ⟨5, true, false, true⟩
#guard verdicts .v3 b0 lane3 [gGive, endIt, dGives2] == [T, T, R .live]
#guard (run .v3 b0 lane3 [gGive, endIt]).state.ended == [304]
#guard p4 (run .v3 b0 lane3 [gGive, endIt]) dGives2

/-! # Part 1's guard: what `takesT` leaves out -/
#guard !isPiece .v3 .keyLeave
#guard (Table.v3.entry .keyLeave).startedBy == .winning
def leave : Act :=
  { addKey 650 4 44 with
    starts := (addKey 650 4 44).starts.map (fun st => { st with kind := .keyLeave }) }
#guard !takesT aBase3 leave
#guard !takesT lane3 (endOf 309 (me 1) .fixed [102] [101])
#guard verdicts .v3 b0 lane3 [endOf 309 (me 1) .fixed [102] [101]] == [R .backed]
```

`p4` is this session's Bool reading of part 4's body, not a proved equal of it.

## Not got to

- `voiceDiesWithState := false` and `voiceTakenBack := false` against part 1
  (by reading, the first pins a default the same way `voiceLent` does).
- An owner act by T that re-seats d or widens `stops`, against part 5 (by
  reading it flips `timedOut` as the removal does; not run).
- Neon's rows and `R3/faults.md` for this section were not re-read: the
  mender's table was taken for what they said.

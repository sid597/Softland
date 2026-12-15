# B_Judging: the statements broken (stage 2)

Against the frozen core `d7a609cc`, `proofs/Machine/Laws/B_Judging.lean` as committed (`1737bf87`).
Judge: `lake env lean .lake/scratch/B_Judging/break.lean` from `proofs/`: no error, every `#guard` passes, the theorem `k1` is accepted (it uses `native_decide`).

**Statements read: 9. Broken: 5** (checked in Lean: 5; of these, one has its mutant worked by hand; three further points by hand only, listed under "By hand"). Four hold up in the time given (15 minutes): they were read against their laws and not broken, which is not a proof that they cannot be.

## One row per statement

| statement | verdict | way | mark | smallest case |
|---|---|---|---|---|
| `theBaseJudgesAnActByItsNewestPolicy` (3, 7, 30) | holds | | | not broken; it is an equation between two lines, and the base's record is pinned by `aBasePointCountsTheActsThatChangeThePolicy` |
| `anActComesThroughALiveSignInWay` (9, 23, 30) | **broken** | too weak | checked (K5) | The `:system` exemption (starts only vault entries, ends nothing) is exactly the door's act that signs a new person in. After way 8 is ended (`ways = [7]`), a `:system` act carrying way 8, or way 99 that never was one, starts a vault entry for person 5: taken, and `signedIn` becomes `[1,2,3,4,5]`. "Revoking it stops sign-ins through it from that point on" is not said of the one act that is a sign-in. Reading used: `Sender.verifier` on the door's act is the way she came through (the model has no other field for it). |
| `aTakenRowMeetsEveryRule` (9, 13, 39) | holds | | | not broken |
| `aTakenWriteIsWithinTheLimitInForce` (9, 19, 43, 50) | **broken twice** | off target (false as written); too weak | checked (K1, theorem; K2) | **K1:** it is said of every `Line`, reached or not, and its count reads the record while the core's reads the root stamped in the state. A line whose record says D sent the give that the state counts to A: D's row is taken, the statement's count is 1, the cap 1, and it asks 1 + 1 ≤ 1. `theorem k1 : ¬ aTakenWriteIsWithinTheLimitInForce`. It needs "a line that a history reaches" (`inEveryLine`, or `run`). **K2:** `countedTo` counts a run (an `.agent` the policy lists under no person; `Party`: "outside agents and runs are `agent`") and a stored reaction to themselves. Law 43: "for a run or a stored reaction, the person at the root of its lend". Under the cap of 1, D holds one write (her lend 302 to agent 9); the core refuses agent 9's row (`.limit`, root `.person 4`), and the statement's bound for it is 0 + 1 ≤ 1: a core that took it would still make the statement true. So a person passes any cap through her runs and reactions and the statement does not see it. |
| `aGlobalRuleLooksOnlyAtTheAct` (9) | holds | | | not broken; tried: a global rule sent to place `.policy` of a lane is refused (`.backed`), so `a.place = .policy` does not let a lane in |
| `anIdComesFromItsSenderAndItsCause` (42, 54) | **broken** | too weak | checked (K3) | `∃ ln n, a.id = .picked who ln n` leaves the lane free. Law 54: the id is "one hash of the sender, the lane and the value she picks". One line judges and takes two acts of A under the same value 500, one with lane 99 in its id and one with lane 0: on one lane, her one pick gave two ids. Over a `Line` the lane cannot be said (a line does not know its number); over `Store.step` it can. |
| `aBasePointCountsTheActsThatChangeThePolicy` (5, 7) | holds | | | not broken. It reads "changed its policy or a person's record" as "its place is the policy or a person's record": a taken act there that changes nothing still adds a point. That reading is the statement's choice, not marked pending. |
| `anActStandsOnlyOnRightsSheHolds` (59) | **broken** | too weak | conclusion checked (K4); the mutant by hand | It asks that a named id is started, not that it still stands. D's row naming her ended right 301: the core refuses it (`.live`), and the statement's conclusion, as a Bool, is true of it. A core whose `Live` did not read `ended` for `standsOn` would take it and the statement would hold: "refuses an act that names a right she does not hold" is not carried for a right that was ended (or whose chain is dead). |
| `aVerdictReadsHerStandingOnlyFromTheIdsItNames` (59) | **broken** | false on the frozen core (the mender's finding, confirmed); too weak | checked (K6) | With every hypothesis met (`#eval` gives `hangs = false`, new id, not named, another root) the unnamed see right 777 moves D's verdict from `.refused .rule` to `.taken`. And it is too weak: its kinds leave out ownership, which law 59 names ("her ownership"). An unnamed ownership of D's moves the same verdict to `.taken` and the statement says nothing of it. |

## By hand (not for the mender as checked claims)

- `aVerdictReadsHerStandingOnlyFromTheIdsItNames` speaks only of one more right being started. "Nowhere else" also covers an unnamed right of hers being ended (its id added to `ended`): not said.
- `anActStandsOnlyOnRightsSheHolds` does not say "or none where it needs one": no statement of this file says an act that names nothing is refused where it needs a right (the pair shows it by evaluation only). It may be E's; other sections were not read.
- `anIdComesFromItsSenderAndItsCause` says nothing of "an id is used once in a line" (answered again, or a word). It may be A's; other sections were not read.
- Statements 2, 3, 5, 8 and 9 are said of every `State`, and 6 of every `Line`, reached or not, as K1's is. Only K1 was shown false that way; the others were not tried.
- K2 for a stored reaction: the roots differ (`actRoot` gives `.person 1`, `countedTo` gives `.reaction 7`; the statement's count is 0 for the reaction and 1 for A), checked by `#eval`. The whole history under the cap was not built: with the cap of 1 the fixture's `aRow` is itself refused, so `fired` is refused for its cause, not for the limit.

## What Lean said of the `#eval` lines

```
l2r.verdicts                      [taken, refused limit]
l2r.answer fired                  judged (refused code)
(actRoot fired, countedTo fired)  (person 1, reaction 7)
(count to reaction 7, to person 1, fired.starts.length)   (0, 1, 1)
K6 (no extra right, +see 777, +ownership 778)             (refused rule, taken, taken)
K6 hypotheses (hangs, new id, not named, other root)      (false, true, true, true)
K5 base3 (passBase endWay)        [taken, taken, taken]
K5 ways after it                  some [7]
K5 sysVault 8, verdict            some taken
K5 signedIn after it              some [1, 2, 3, 4, 5]
K5 sysVault 99, verdict           some taken
```

## The Lean (`proofs/.lake/scratch/B_Judging/break.lean`)

```lean
import Machine.LawsDefs
import Machine.Pairs
import Machine.LawsPairs.Fixtures
import Machine.Laws.B_Judging
open Machine Machine.Pairs Machine.LawsPairs

-- K1
def l0 : Line := run .v3 bCap lane3 [g1]
def lForged : Line :=
  { l0 with record := l0.record.map (fun j => { j with act := { j.act with sender := me 4 } }) }
def aD : Act := rowIn 560 (me 4) 5 301 1
#guard lForged.answer .v3 bCap aD == .judged T
#guard (policyFor bCap lForged.state aD).cap == some 1
#guard Laws.writesCountedTo (policyFor bCap lForged.state aD) lForged aD.place
  (Laws.countedTo (policyFor bCap lForged.state aD) aD.sender.who) + aD.starts.length == 2

-- K2
def l2 : Line := run .v3 bCap lane3 [g1, g2]
def a9 : Act := rowIn 562 (agent 9) 5 302 2
#guard l2.verdicts == [T, T]
#guard l2.answer .v3 bCap a9 == .judged (R .limit)
#guard actRoot a9 l2.state.started (policyFor bCap l2.state a9).agents == .person 4
#guard Laws.countedTo (policyFor bCap l2.state a9) a9.sender.who == .agent 9
#guard Laws.writesCountedTo (policyFor bCap l2.state a9) l2 a9.place
  (Laws.countedTo (policyFor bCap l2.state a9) a9.sender.who) + a9.starts.length ≤ 1
#guard Laws.writesCountedTo (policyFor bCap l2.state a9) l2 a9.place (.person 4) == 1
#guard (run .v3 b0 lane3 [g1, g2]).answer .v3 b0 a9 == .judged T
def l2r : Line := run .v3 bCap lane3 hReact
#eval l2r.verdicts
#eval l2r.answer .v3 bCap fired
#eval (actRoot fired l2r.state.started (policyFor bCap l2r.state fired).agents,
  Laws.countedTo (policyFor bCap l2r.state fired) fired.sender.who)
#eval (Laws.writesCountedTo (policyFor bCap l2r.state fired) l2r fired.place (.reaction 7),
  Laws.writesCountedTo (policyFor bCap l2r.state fired) l2r fired.place (.person 1), fired.starts.length)

-- K3
#guard replies .v3 b0 lane3 [{ aRow with id := .picked (.person 1) 99 500 },
  { rowIn 530 (me 1) 5 101 2 with id := .picked (.person 1) 0 500 }] == [.judged T, .judged T]

-- K4
def holdsOf (base : BaseRecord) (s : State) (a : Act) : Bool :=
  a.standsOn.all (fun i =>
    ((find s.started i).isSome || (draftStanding (policyFor base s a) s a).contains i) &&
    (match find s.started i with
     | some it => it.kind != .row && (!Laws.isHeldRight it.kind || it.holder == a.sender.who)
     | none => true))
def sEnded : State := { stateOf [g1] with ended := (stateOf [g1]).ended ++ [301] }
#guard judge .v3 b0 (stateOf [g1]) aD == T
#guard judge .v3 b0 sEnded aD == R .live
#guard holdsOf b0 sEnded aD

-- K6
def wOnly := give 305 (me 1) 101 (.person 4) ⟨5, false, true, false⟩
def ruleRows := control 344 (me 1) 101 5 .rule (.rule (.rowsAtMost 9))
def sW2 := stateOf [ruleRows, wOnly]
def itSee : Item :=
  { id := 777, kind := .given, holder := .person 4,
    payload := .body (.right ⟨5, true, false, false⟩), place := .part 5, root := .person 1 }
def a572 := rowIn 572 (me 4) 5 305 1 3
def itOwn : Item := { Item.ownership ⟨778, 4, 1⟩ with root := .person 1 }
#eval (judge .v3 b0 sW2 a572, judge .v3 b0 { sW2 with started := sW2.started ++ [itSee] } a572,
  judge .v3 b0 { sW2 with started := sW2.started ++ [itOwn] } a572)
#eval (itSee.hangs, !(sW2.started.map (·.id)).contains 777, !a572.named.contains 777,
  itSee.root != actRoot a572 sW2.started (policyFor b0 sW2 a572).agents)

-- K5
def sysVault (way : Nat) : Act :=
  { id := .picked .system 0 900, sender := ⟨.system, way, 0, none⟩, place := .person 5,
    starts := [{ id := 900, kind := .vault, holder := .person 5, payload := .body (.num 1) }] }
#eval (runBase .v3 aBase3 (passBase endWay)).1.verdicts
#eval ((runBase .v3 aBase3 (passBase endWay)).2.getLast?.map (·.ways))
#eval (runBase .v3 aBase3 (passBase endWay ++ [sysVault 8])).1.verdicts.getLast?
#eval ((runBase .v3 aBase3 (passBase endWay ++ [sysVault 8])).2.getLast?.map (·.signedIn))
#eval (runBase .v3 aBase3 (passBase endWay ++ [sysVault 99])).1.verdicts.getLast?

-- K1 as a theorem
theorem k1 : ¬ Laws.aTakenWriteIsWithinTheLimitInForce := by
  intro h
  have h1 := (h bCap lForged aD (by native_decide) ⟨5, rfl⟩ (by native_decide)).1 1 (by native_decide)
  revert h1
  native_decide
```

## What the core still needs (for the next edition, not changed here)

- K3: nothing ties the lane inside a picked id to the lane the act arrives at.
- K5: `Backed` asks no way of a `:system` act, so the door's sign-in act is taken through an ended way.

## Left

`proofs/.lake/scratch/B_Judging/probe.lean` is the first probe (it has one syntax error in K6); it is left where it is, superseded by `break.lean`. Statements 1, 3, 5 and 7 were not tried with a mutant of the core.

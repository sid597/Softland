# E_Permissions: stage 3, break (fable)

Read: the 14 statements of `proofs/Machine/Laws/E_Permissions.lean` as the
file stands (every one said of `Table.v5`; the mend report still says `.v3`
for some, the runner turned them at 21:25), their pairs
(`LawsPairs/E_Permissions.lean`, section `E4`), laws 24 to 29, 50 and 52,
and the frozen core (`af839ec6`) in the windows the statements read.
`E_Permissions-mend.md` was read after the views below were formed.

## Counts (rule 7)

| | Count | Checked in Lean | By hand |
|---|---|---|---|
| Read | 14 | | |
| Holds (no break found) | 7 | 0 | 7 |
| The statement is weak | 7 | 5 | 2 |
| The core is wrong | 0 | 0 | 0 |
| Settled by the map, `next-edition.md` or LawsCheck | 0 | | |

Of the five checked: three are false at a line a history reaches (a theorem
`¬ statement` each), two have a clause that the definitions give for nothing
(a lemma each, of the clause alone).

Not settled, though three names are on LawsCheck's list (`whoMaySee`,
`aNarrowingKeepsTheIdAndCapsWhatWasLent`, `aWriteNeedsTheRightToWrite`,
`LawsCheck.lean:150-164`): those falsities are run 3's, on edition 2, by
causes C9 (the latest narrowing alone; `Right.meet` keeping the first cover)
and C3 (a draft write naming no id), both mended in edition 3. The three
breaks here are at edition 3's reached lines and by other causes; `grep` of
`R4/cause-map.md` for a narrowing's right not within what it narrows, and
for the act as sent against `idsOf`, finds no line (C9's "Must not open",
lines 552-556, does not name it).

What shows the checked claims: from `proofs/`,
`lake env lean .lake/scratch/E_Permissions/r4b-break.lean`, exit 0, output:

```
'R4B.whoMaySee_false' depends on axioms: [propext]
'R4B.aNarrowing_false' depends on axioms: [propext]
'R4B.aWrite_false' depends on axioms: [propext]
'R4B.ownerClause_forNothing' depends on axioms: [propext]
'R4B.coverClause_forNothing' depends on axioms: [propext]
```

No `sorry`, no `native_decide`; concrete facts by `decide +kernel`; every
`#guard` of the file passes. The evaluations that found them are in
`.lake/scratch/E_Permissions/r4b-eval.lean`.

## One row per statement

| Statement | Verdict | Way | Mark | Smallest case |
|---|---|---|---|---|
| passingARightToAPersonNeedsTheRightToGive | holds | by hand | | `startBacked`'s `.give` and `.lend` arms give a person only from `srcItem ∈ stood` with `rightNow … = some s`, `s.give`; a lend of a piece or of a maker goes to an agent only (`toOwnAgent`). `liveWith` gives `stands`. |
| agentsRunsAndReactionsOnlyBorrow | holds | by hand | | `.give` asks `.person _`; `.ownerAct` asks `st.holder == .person s.person`; `payloadOk` asks `isPerson` of a hand and a maker; `lasts = .whileSource` of lent and release asks `hangs && src.isSome`. |
| anOwnerHoldsEveryPartOfHerLane | **weak** (a clause for nothing) | checked in Lean (the clause); the mutant by hand | `ownerClause_forNothing` | Its first clause, `rightOn o (.part n) = some ⟨n, true, true, true⟩`, is true of every item of kind ownership in any state, standing or not: it is `rightOn`'s first line. So "writes … and can give on every part" (law 28) is said of nothing at the line: a core whose `rightNow` took write or give from an ownership (what `startBacked` reads) would still pass, since only see is said through `rightNow` (`maySee`). What it could say: `rightNow l.state.started o (.part n) = some ⟨n, true, true, true⟩`; the guard in the file shows it holds on the pairs' line `hG`. |
| aPermissionIsEndedByOneOfFour | holds | by hand | | `Table.v5`'s enders of given are holder, giverById, oneOwner; of lent and release holder, lenderAbove, oneOwner; each is a disjunct; `liveWith` gives the `stands` of what is named. |
| eachOfTheFourCanEndAPermission | **weak** (says less) | by hand | | It ends at `endBacked`. The judge also refuses an end of an item its sender may not see (`hiddenIsMissing`, `seesItem`). No statement of E says the four see it as the judge reads it: `aPermissionIsSeenByTheSameFour` is of `Line.rightsSeenBy`, the read. A core whose `seesItem` dropped the giver's line would refuse every giver's end as `.live`, against law 28's "can be ended … by its giver", and all of E would stand. Steps: (1) `judge`, fourth test of the first `if`; (2) `seesItem`'s permission arm is the only place the giver's see is; (3) the statement's conclusion names neither. Not checked: the mutant changes `judge`, so `Reached` too. |
| whoMayEndAPermissionMaySeeIt | holds | by hand | | Each ender of a given, lent or release with `liveWith` gives a line of `rightsSeenBy`'s filter (a give never hangs on a reached line: `lasts`). |
| aPermissionIsSeenByTheSameFour | holds | by hand | | The right side is `rightsSeenBy`'s filter clause by clause; it pins the read. True of every line, so the reached hypothesis is not used. |
| anOwnershipIsEndedOnlyByAnOwnerAct | holds | by hand | | An ownership's one ender is `.ownerAct`; the payload of the owner state is the same in `a` and `idsOf a`. |
| aPermissionIsOnOnePartAndGivesWhatItSays | **weak** (a clause for nothing) | checked in Lean (the clause); the mutant by hand | `coverClause_forNothing` | Clause 3 (K266) is proved by opening `Right.reaches` and `Covers.act` alone: nothing of `Content.digest`, `contentOf` or `Table.idsOf`. So it says that a cover made from an act reaches that act, and not law 29's "one exact act": a core whose digest was one value for every content, where a cover of one exact act reaches every act, still passes, and no other statement of E refuses it. The missing half: such a cover reaches no act whose content, as the gate reads it, differs. Clauses 1 and 2: no break found. |
| aPermissionKeepsWhoGaveItAndWhatFrom | **weak** (says less) | by hand, with a guard of the core's fact | | Law 26: "Every permission, an ownership among them, has its own id … and keeps the name of who gave it". The statement speaks of a give and a lend. A release (a permission in `isPermission` and in `rightsSeenBy`) and an ownership are not said. The core keeps a giver for a release and none for an ownership (`State.take`; the guard: after the making act, `S` is kept with `giver = none`). Whether law 26 asks a giver of an ownership is a reading, so this is not sent as checked. Its own clauses: no break found (`liveWith` gives that no item held the made id). |
| aNarrowingKeepsTheIdAndCapsWhatWasLent | **weak** (false; off its law) | checked in Lean | `aNarrowing_false`, two guards | Clause 4: person 1 gives person 4 see and write on one exact act of part 5 (cover `exact 5 [1]`), then narrows it with a right on another exact act of part 5 (`exact 5 [2]`). Taken. The covers do not meet, so `Right.meet` leaves no flag and keeps the cover `exact 5 [1]`, which is not within the narrowing's `exact 5 [2]`. The same with a right on part 6 (guard). Clause 3: a lend under `G`; `G` narrowed to `exact 5 [1]`; the lend narrowed with `exact 5 [2]`: the lend's cover goes from `[1]` to `[2]`, with no flag (guard). The right left gives nothing, so law 25 and 26 are kept by the core; the statement pins the cover of a right that has no flag. |
| whoMaySee | **weak** (false; off its law) | checked in Lean | `whoMaySee_false` | Person 1 gives person 4 see on part 5, then narrows that give with a right on part 6 (see, the whole part). Three acts, all taken, the narrowing sitting on part 5 (`placed`). The right side holds of the give: the narrowing's right has see and covers a whole part. `maySee` is false: nothing is left. The mend report assumed a narrowing on another part is hand-made only; a narrowing that sits on the part and names a right of another part is taken (`payloadOk`'s narrowing arm asks nothing of the right). |
| aWriteNeedsTheRightToWrite | **weak** (false; off its law) | checked in Lean | `aWrite_false` | Person 4 holds write on one exact act: the row `rowW` as the gate reads it (`Table.v5.idsOf rowW`). She sends `rowW` with its start under an id she wrote (999). The gate makes the id and takes the row (`judge` reads `idsOf a`). The statement asks `q.reaches a` of the act as sent, whose content holds 999: false; and the draft disjunct is empty. With `q.reaches (Table.v5.idsOf a)` this case holds. |
| onlyAnOwnerSetsARuleALimitOrASetting | holds | by hand | | Rule, limit and setting are `.oneOwner` and no piece of the policy, so `codeStarter` leaves them; `ownsNow` with `liveWith` is `ownsLive`. |

## For the mender

- `whoMaySee` and `aNarrowingKeepsTheIdAndCapsWhatWasLent` break from one
  fact: `payloadOk`'s narrowing arm asks nothing of the right a narrowing
  names (its part, or that it lies within what is left). The core's answer
  is safe (the meet leaves nothing), so both are the statements'. Whether
  the gate should refuse such a narrowing is a line for
  `R4/next-edition.md`; this brief does not let me write it.
- `whoMaySee`: ask of each narrowing that its right covers the permission's
  own part (`x.covers = .part q.part`, and `.part yr.part` above), not any
  whole part.
- `aNarrowingKeepsTheIdAndCapsWhatWasLent`: say the cover halves of clauses
  3 and 4 only of a right with a flag left. Worked by hand: where a flag is
  left every meet met, and `Covers.meet` gives a cover within both.
- A pair: the guard for `eachOfTheFourCanEndAPermission` (`E4`) calls
  `endBacked Table.v3` inside `tables.all`, so it never runs under `.v5`.
- The mend's assumption that no taken act narrows an ownership holds by
  hand: `payloadOk`'s narrowing arm asks a give, a lend or a release.

## The Lean of each checked break

Whole file: `proofs/.lake/scratch/E_Permissions/r4b-break.lean`. Fixtures
(`eD`, `h0`, `gSee`, `gFull`, `eGive`, `eLend`, `eNarrow`, `ok`, `wOf`,
`lineOf`, `vs`, `S`, `G`, `G2`) are the pairs' (`Machine.LawsPairs.E4`).

```lean
import Machine.Laws.E_Permissions
import Machine.LawsPairs.E_Permissions
open Machine Machine.LawsPairs.E4
namespace R4B

def t5 : Table := Table.v5

theorem reachedLane (h : List Act) (hok : ok t5 h = true)
    (hl : (wOf t5 h).lanes.line 5 = some (lineOf t5 h)) :
    ReachedLane t5 (wOf t5 h).base.2 (lineOf t5 h) := by
  simp only [ok, Bool.and_eq_true] at hok
  exact ⟨_, 5, ⟨eD, [5], h.map (.lane 5), hok.1, hok.2, rfl⟩, rfl, hl⟩

/-! 1. whoMaySee -/
def offPart : Right := ⟨6, true, false, false⟩
def hW : List Act := h0 ++ [gSee, eNarrow (pers 1) 50 G2 (.person 4) offPart [S]]
def sW : State := (lineOf t5 hW).state

example : vs t5 hW = [.taken, .taken, .taken] := by decide +kernel

theorem whoMaySee_false : ¬ Laws.whoMaySee := by
  intro h
  have hr : Reached t5 sW :=
    ⟨_, _, Or.inr (reachedLane hW (by decide +kernel) (by decide +kernel)), rfl⟩
  have hd : ∃ it ∈ sW.started, it.holder = .person 4 ∧
      stands sW.started sW.ended it.id = true ∧
      rightOn it (.part 5) = some Machine.LawsPairs.E4.see ∧
      (∀ n ∈ sW.started, n.kind = .narrowing → n.src = some it.id →
        n.payload = .body (.right offPart)) ∧
      ancestors sW.started true (sW.started.length + 1) it.id = [] := by decide +kernel
  obtain ⟨it, hmem, h1, h2, h3, h4, h5⟩ := hd
  have hm : maySee sW (.person 4) (.part 5) = true := by
    refine (h sW (.person 4) (.part 5) hr).mpr
      ⟨it, hmem, h1, h2, Machine.LawsPairs.E4.see, h3, rfl, rfl, ?_, ?_⟩
    · intro n hn hk hs x hx
      have hp := h4 n hn hk hs
      rw [hp] at hx
      cases hx
      exact ⟨rfl, rfl⟩
    · intro j hj
      rw [h5] at hj
      cases hj
  exact absurd hm (by decide +kernel)

/-! 2. aNarrowingKeepsTheIdAndCapsWhatWasLent, its last clause -/
def exA : Right := ⟨.exact 5 ⟨[1]⟩, true, true, false⟩
def exB : Right := ⟨.exact 5 ⟨[2]⟩, true, true, false⟩
def GE : Id := mid (pers 1) 24
def hE0 : List Act := h0 ++ [eGive (pers 1) 24 S (.person 4) exA]
def lE : Line := lineOf t5 hE0
def bE : BaseRecord := (wOf t5 hE0).base.2
def stE : Start :=
  { id := mid (pers 1) 50, kind := .narrowing, holder := .person 4, payload := .body (.right exB),
    src := some GE }
def nE : Act :=
  { id := aid (pers 1) 50, sender := pers 1, place := .part 5, starts := [stE], standsOn := [S] }

theorem aNarrowing_false : ¬ Laws.aNarrowingKeepsTheIdAndCapsWhatWasLent := by
  intro h
  have hnext : Laws.nextActAt t5 bE lE nE :=
    Or.inr ⟨reachedLane hE0 (by decide +kernel) (by decide +kernel), by decide +kernel⟩
  cases hf : find lE.state.started GE with
  | none => exact absurd hf (by decide +kernel)
  | some y =>
    have hk : (find lE.state.started GE).all (fun y => y.kind == .given) = true := by
      decide +kernel
    rw [hf] at hk
    have hy : y.kind = .given := by simpa using hk
    have h4 := (h bE lE nE stE GE y exB hnext (by decide +kernel) (List.mem_singleton.2 rfl)
      rfl rfl rfl (by decide +kernel) (by decide +kernel) hf (Or.inl hy)
      (by decide +kernel)).2.2.2
    have key : ∃ x ∈ (step t5 bE lE.state nE).1.started, x.id = GE ∧
        (rightNow (step t5 bE lE.state nE).1.started x (.part 5)).any
          (fun r => !r.covers.within exB.covers) = true := by decide +kernel
    obtain ⟨x, hx, hid, hr⟩ := key
    cases hrn : rightNow (step t5 bE lE.state nE).1.started x (.part 5) with
    | none => rw [hrn] at hr; simp at hr
    | some r =>
      have hw := (h4 x hx (Or.inl hid) (.part 5) r hrn).2.2.2
      rw [hrn] at hr
      simp [hw] at hr

-- the last clause again: `G` narrowed with a right on part 6
#guard
  let h := h0 ++ [gFull, eNarrow (pers 1) 50 G (.person 4) offPart [S]]
  ok t5 h && vs t5 h == [.taken, .taken, .taken] &&
    ((find (lineOf t5 h).state.started G).bind
      (fun it => rightNow (lineOf t5 h).state.started it (.part 5))).any
      (fun r => !r.covers.within offPart.covers)

-- the third clause: a lend `L` under `G`; `G` narrowed to exact A; `L` with exact B
def L : Id := mid (pers 4) 32
def hL0 : List Act :=
  h0 ++ [gFull, eLend (pers 4) 32 G (.agent ⟨4, 9⟩) full, eNarrow (pers 1) 50 G (.person 4) exA [S]]
def nL : Act := eNarrow (pers 1) 51 L (.agent ⟨4, 9⟩) exB [S]
#guard
  ok t5 (hL0 ++ [nL]) && vs t5 (hL0 ++ [nL]) == [.taken, .taken, .taken, .taken, .taken] &&
    ((find (lineOf t5 hL0).state.started L).bind
      (fun it => rightNow (lineOf t5 hL0).state.started it (.part 5))).map (·.covers) ==
      some (.exact 5 ⟨[1]⟩) &&
    ((find (lineOf t5 (hL0 ++ [nL])).state.started L).bind
      (fun it => rightNow (lineOf t5 (hL0 ++ [nL])).state.started it (.part 5))).map (·.covers) ==
      some (.exact 5 ⟨[2]⟩) &&
    !(Covers.exact 5 ⟨[2]⟩).within (.exact 5 ⟨[1]⟩)

/-! 3. aWriteNeedsTheRightToWrite -/
def GC : Id := mid (pers 1) 23
def rowSt : Start :=
  { id := 999, kind := .row, holder := .person 4, payload := .body (.row (.value 1)),
    slot := some (1, 1), src := some GC }
def rowW : Act :=
  { id := aid (pers 4) 60, sender := pers 4, place := .part 5, starts := [rowSt], standsOn := [GC] }
def cov : Covers := Covers.act (contentOf (t5.idsOf rowW))
def hR0 : List Act := h0 ++ [eGive (pers 1) 23 S (.person 4) ⟨cov, false, true, false⟩]
def lR : Line := lineOf t5 hR0
def bR : BaseRecord := (wOf t5 hR0).base.2

theorem aWrite_false : ¬ Laws.aWriteNeedsTheRightToWrite := by
  intro h
  have hnext : Laws.nextActAt t5 bR lR rowW :=
    Or.inr ⟨reachedLane hR0 (by decide +kernel) (by decide +kernel), by decide +kernel⟩
  have key : ∀ it ∈ lR.state.started, rowSt.src = some it.id →
      (rightNow lR.state.started it rowW.place).all (fun q => !q.reaches rowW) = true := by
    decide +kernel
  have hdraft :
      draftStanding (bR.at (judgingPoint Table.v5 lR.state rowW).base) lR.state rowW = [] := by
    decide +kernel
  rcases h bR lR rowW hnext (by decide +kernel) rowSt (List.mem_singleton.2 rfl) rfl with
    ⟨it, q, hmem, hsrc, _, _, _, hrn, _, hre⟩ | ⟨i, _, _, hi⟩
  · have hk := key it hmem hsrc
    rw [hrn] at hk
    simp [hre] at hk
  · rw [hdraft] at hi
    cases hi

-- the gate's own reading reaches it
example : Right.reaches ⟨cov, false, true, false⟩ (t5.idsOf rowW) = true := by decide +kernel

/-! 4. Clauses the definitions give for nothing -/
theorem ownerClause_forNothing (o : Item) (n : Nat) (h : o.kind = .ownership) :
    rightOn o (.part n) = some ⟨n, true, true, true⟩ := by
  simp [rightOn, h]

theorem coverClause_forNothing (t : Table) (r : Right) (x : Act)
    (h : r.covers = Covers.act (contentOf (t.idsOf x))) : r.reaches (t.idsOf x) = true := by
  simp [Right.reaches, h, Covers.act]

-- what the owner's clause could say holds on the pairs' line
#guard ((find (lineOf t5 hG).state.started S).bind
  (fun it => rightNow (lineOf t5 hG).state.started it (.part 77))) == some ⟨77, true, true, true⟩

/-! 5. By hand, with the core's fact: an ownership is kept with no giver -/
#guard ok t5 h0 && vs t5 h0 == [.taken] &&
  (find (lineOf t5 h0).state.started S).map (fun it => (it.kind, it.giver)) ==
    some (.ownership, none)

end R4B
```

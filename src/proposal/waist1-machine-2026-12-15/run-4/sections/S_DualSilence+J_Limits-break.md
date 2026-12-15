# S_DualSilence and J_Limits: stage 3, break

Statements read (rule 7): 3, all of J: `anActOverTheCeilingIsRefused`,
`aSettingAboveTheCapIsKept`, `theCodeHoldsNoLifetimeTotal`. None of S: its
five are unchanged in this run and were not named.

| | count | checked in Lean | worked by hand |
|---|---|---|---|
| holds | 1 statement | | 1 |
| the statement is weak | 3 breaks, in 2 statements | 2 | 1 |
| the core is wrong | 0 | 0 | 0 |
| settled by what is known | 1 | (the mender's guard) | |

Judge, from `proofs/`, each run once to the end with exit 0 and no error:

- `lake env lean ".lake/scratch/S_DualSilence+J_Limits/break-number.lean"`:
  every `#guard` passes; the two `#eval`s print `[taken, taken, taken, taken]`
  and `(taken, refused live)`.
- `lake env lean ".lake/scratch/S_DualSilence+J_Limits/mutant-total.lean"`:
  every `#guard` passes; `'JMutant.blind' depends on axioms: [propext,
  Quot.sound]`.

No file of the machine was changed. No line was added to
`R4/next-edition.md`: neither checked break is a fault of the core.

## One row per statement

| Statement | Verdict | The way | Mark | The smallest case |
|---|---|---|---|---|
| `anActOverTheCeilingIsRefused` (law 49) | holds | Read `judge` and `refuser` (`Core.lean` 2271, 2073): the ceiling is the refuser's first test, before any use of the view, the policy, "open" or the level, and `judge` reaches `.taken` only through `refuser = none`; `Table.idsOf` changes ids, not the three lengths. The Lean is run 3's, unchanged (the mend changed the comment only) | by hand | none found. Pairs: 16 things taken, 17 refused `.code`, under `.v5` and `.v3` (J4) |
| `aSettingAboveTheCapIsKept` (law 50), point 3 | **weak: off its law** (it is false at a reached lane, and the core is right there) | A history the hypotheses admit | **checked in Lean** (`break-number.lean`) | Lane 5 with two owners (1 and 4, T = 2). Owner 4 gives a voice for owner 1's limit of 9 on part 5. Owner 1's limit of 9 that names her ownership and that voice is `.taken`; the same act with `f = fun _ => 0` is `.refused .live` |
| `aSettingAboveTheCapIsKept` (law 50), point 5 with point 1 | **weak: says less than its law** ("any one owner") | A mutant, argued | by hand | A core in which a limit takes T: the table still says `.oneOwner` (point 1), and a lane with one owner, who is T alone, still witnesses point 5 |
| `theCodeHoldsNoLifetimeTotal` (law 51), points 2 and 3 | **weak: says less than its law** | A mutant of the core under which the statement still holds | **checked in Lean** (`mutant-total.lean`) | A judge that refuses, in the code's name, every give once the lane has started `N` gives, ended or not. `blind`: for every `N`, the statement of the core gives the statement of the mutant |
| `theCodeHoldsNoLifetimeTotal`, point 1 | **settled**, not counted | The line of `R4/next-edition.md` "S_DualSilence+J_Limits mend · stage 3 · laws 50, 51 · K270 (statement half; new to the map)": `countFor` counts what was started and ended since (C13's `countHeld := false`) | the mender's guard `hLife` (`LawsPairs/J_Limits.lean`, J4) | limit 2, give, end, give, end, give: `.refused .limit` with only the limit standing |

## The checked breaks, in words

### 1. `aSettingAboveTheCapIsKept`, point 3: the number is read, through a voice

Point 3 says: at a reached line, an act that only starts limits and ends
nothing gets the same verdict when any `f` is put over its numbers. Law 50
says less: a setting above the cap is not refused *for the cap*. It does not
say that no verdict depends on the number.

One does, and rightly. A voice agrees to one exact act (law 53; `contentOf`
keeps every start's body, so the number is in the content). The judge holds a
voice of another that the act names against the act's content (law 59, "the
voices it counts"; `judge`, the last round's clause from neon's B6c) and
answers `.live` when it does not agree. An owner's limit needs no voice, but
it may name one. So:

- lane 5, made by person 1; she adds person 4 as a second owner (her voice,
  then the owner act: T = 2, weights 1 and 1); owner 4 sends a voice for
  "owner 1's limit of 9 on part 5". All four acts are taken, under `.v5`
  and `.v3`, from a `Deploy.ok` deploy, with `pointsExist`.
- `a9` = that limit of 9, standing on her ownership and on owner 4's voice:
  `judge … a9 = .taken`.
- the statement's own map with `f = fun _ => 0`:
  `judge … = .refused .live`.

What the core does here is what the laws say: the voice was for 9, not for 0.
And the law's own claim holds in the same lane: without the voice, 9 and 0
are both taken (`#guard`s at the end of the file), by one owner of two.

For the mender: point 3 needs a hypothesis that takes the voice out (the act
names no voice of another; or it stands only on her live ownership), or it is
said as what law 50 says: the two numbers differ in nothing the judge reads
*but* the content a named voice agreed to. Point 2 (the cap is not read) is
not touched by this: no voice names the cap.

### 2. `theCodeHoldsNoLifetimeTotal`: a code that holds a lifetime total passes

What the three points pin of "the code holds no lifetime total for a lane":

1. a refusal in a *limit's* name comes from data and a count of what stands;
2. the *refuser's* code refusal reads no view;
3. in one lane, any number of *rows* of one person into one part are taken.

A total held by the code that is neither a limit refusal, nor inside
`refuser`, nor on rows, passes all three. The mutant: in `judge`, once the
lane has started `N` gives (ended or not), every further act that starts a
give is `.refused .code`. `Line.answer` and `Line.step` are copied word for
word over it, the statement is copied word for word over those (`stmtM N`),
and

    theorem blind (N : Nat) : theCodeHoldsNoLifetimeTotal → stmtM N

is proved with no `sorry` (axioms: `propext`, `Quot.sound`). Point 1: the
mutant's new refusal is `.code`, so a `.limit` refusal of the mutant is one of
the core. Point 2: the refuser is the same. Point 3: the witness history
starts only rows, on which the mutant's step is the core's (`foldM`).

That the mutant does what law 51 forbids is shown at a reached lane with
`N = 2`: lane 5, no limit, no cap; give, end it, give, end it. No give
stands. The third give is `.taken` by the core and `.refused .code` by the
mutant (`#guard`s at the end of the file).

The implication is the check because point 1 is false on the frozen core
(settled, above): the statement cannot be shown true of either. What is
shown is that it does not tell them apart.

For the mender: point 3 is the only point that speaks of the judge as a
whole, and it speaks of rows only. Either point 3 is said of every kind a
person may start in a part with no limit and no cap (a history of `n` taken
acts of one sender, of whatever kinds the lane's one fixed state lets her
start), or point 2 is said of the judge's code refusal and not the
refuser's alone (a `.refused .code` of `judge`, and of `Line.answer`, is the
same after any taken acts that leave what the act names unchanged).

## Worked by hand (not for the mender)

**`aSettingAboveTheCapIsKept`, "any one owner" (points 1 and 5).** Law 50's
first words are "Any one owner sets the lane's limits". Point 1 is the
table's data (`startedBy = .oneOwner`). Point 5 asks for *a* reached lane in
which one owner who stands on her live ownership sets `n` and is taken; the
pairs' witness is lane 5 with one owner, who alone is T. Steps: (a) take a
core in which `startBacked`'s `.oneOwner` arm asks `tBacked` when the owner
state has two seats or more; (b) point 1 reads the table only, so it holds;
(c) points 2, 3 and 4 do not read how a limit is backed; (d) point 5's
witness has one seat, so the arm is `ownsNow` as before and the act is taken.
So the statement holds of a core in which one owner of several cannot set a
limit. Not checked in Lean: it needs a proof of point 5 itself. The frozen
core does not do this: in `break-number.lean` one owner of two sets 9 and 0
alone and is taken, so a point 5 that asks for a lane with two owners has a
witness.

**Notes, not counted.**

- `anActOverTheCeilingIsRefused` counts starts, ends and ids stood on. The
  size of one start is not counted (an owner state of any number of seats is
  one start). Law 49 does not say what a ceiling on one act measures, so this
  is no break; the ceiling on one turn is C22, left out by the map.
- `theCodeHoldsNoLifetimeTotal`, point 1: "stands in that part now" is said
  as "started there and its id not in `ended`". A lend whose source was
  ended does not stand (`stands`) and its id is not in `ended`, so it is
  still a witness. With the count the next edition is expected to take
  (`countHeld := true`, which reads `stands`) the point holds either way.
- The direction "the lower of the two is in force and refuses" is not in J
  (point 1 says a limit refusal needs the lower to be passed, not that
  passing it refuses). The table of `3-sections.md` puts
  `aTakenWriteIsWithinTheLimitInForce` in B; not read here.

## What shows each claim (rule 13)

- "point 3 is false at a reached lane": `break-number.lean`, the `#guard`s
  `ok Table.v5 hist && vs Table.v5 hist == [T, T, T, T]`, the line found at
  lane 5, the judging point below `b5.length`, only limits started and
  nothing ended, `judge … a9 == .taken`,
  `judge … (mapped (fun _ => 0) a9) == .refused .live`. `ReachedLane` itself
  is shown as the pairs show it, by its Bool half (`jD.ok` and
  `Whole.pointsExist`); no term of the Prop was built.
- "the statement does not tell the mutant from the core": `blind`, compiled.
- "the mutant holds a lifetime total at a reached lane": the last `#guard`s
  of `mutant-total.lean`.
- "point 1 of law 51's statement is false on the frozen core": the mender's
  `hLife` guard and the line of `R4/next-edition.md`; not run again here.
- "the ceiling statement holds": read, not proved here; run 3's proof files
  were not opened.

## The Lean of each checked break

### `proofs/.lake/scratch/S_DualSilence+J_Limits/break-number.lean`

```lean
import Machine.LawsPairs.J_Limits
open Machine Machine.LawsPairs.J4
namespace JBreak

def sid : Id := mid (pers 1) 10 2      -- lane 5's first owner state
def O4 : Id := mid (pers 1) 51 0       -- person 4's ownership
def sid2 : Id := mid (pers 1) 51 1     -- the second owner state

def addOwner (on : List Id) : Act :=
  let i := aid (pers 1) 51
  { id := i, sender := pers 1, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .ownership, holder := .person 4, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨S, 1, 1⟩, ⟨⟨i, 0⟩, 4, 1⟩], T := 2 }),
                 slot := some (0, 0), replaces := some sid }],
    standsOn := on }
def vAdd : Act :=
  { id := aid (pers 1) 50, sender := pers 1, place := .fixed,
    starts := [{ id := mid (pers 1) 50, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (addOwner [])) (some sid), src := some S,
                 hangs := true }],
    standsOn := [S] }
def v4 (n : Nat) : Act :=
  { id := aid (pers 4) 60, sender := pers 4, place := .fixed,
    starts := [{ id := mid (pers 4) 60, kind := .voice, holder := .person 4,
                 payload := .names (contentOf (lim 20 5 n)) (some sid2), src := some O4,
                 hangs := true }],
    standsOn := [O4] }

def hist : List Arrival :=
  lane [mk (pers 1) 10 1, vAdd, addOwner [sid, mid (pers 1) 50], v4 9]
def a9 : Act := { lim 20 5 9 with standsOn := [S, mid (pers 4) 60] }
def mapped (f : Nat → Nat) (a : Act) : Act :=
  { a with starts := a.starts.map (fun st =>
      match st.payload with
      | .body (.num m) => { st with payload := .body (.num (f m)) }
      | _ => st) }
def b5 : BaseRecord := (W Table.v5 hist).base.2
def l5 : Line := lineOf Table.v5 hist

#guard ok Table.v5 hist && vs Table.v5 hist == [T, T, T, T]
#guard (W Table.v5 hist).lanes.line 5 == some l5
#guard (l5.state.started.filter (fun it =>
  it.kind == .ownership && !l5.state.ended.contains it.id)).map (·.holder) == [.person 1, .person 4]
#guard decide ((judgingPoint Table.v5 l5.state a9).base < b5.length)
#guard a9.starts.all (·.kind == .limit) && a9.ends == []
#guard judge Table.v5 b5 l5.state a9 == .taken
#guard judge Table.v5 b5 l5.state (mapped (fun _ => 0) a9) == .refused .live
#guard judge Table.v5 b5 l5.state (lim 20 5 9) == .taken
#guard judge Table.v5 b5 l5.state (lim 20 5 0) == .taken
#guard ok Table.v3 hist &&
  judge Table.v3 (W Table.v3 hist).base.2 (lineOf Table.v3 hist).state a9 == .taken &&
  judge Table.v3 (W Table.v3 hist).base.2 (lineOf Table.v3 hist).state
    (mapped (fun _ => 0) a9) == .refused .live
end JBreak
```

### `proofs/.lake/scratch/S_DualSilence+J_Limits/mutant-total.lean`

```lean
import Machine.LawsPairs.J_Limits
open Machine Machine.Laws
namespace JMutant

def judgeM (N : Nat) (t : Table) (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  if N ≤ (s.started.filter (fun it => it.kind == .given)).length &&
      a.starts.any (fun st => st.kind == .given) then .refused .code
  else judge t base s a

-- answerM, stepM: `Line.answer` and `Line.step` word for word over `judgeM`
-- stmtM N: `theCodeHoldsNoLifetimeTotal` word for word over `judgeM`, `stepM`
-- (both in the file)

theorem judgeM_rows {N : Nat} {t : Table} {b : BaseRecord} {s : State} {a : Act}
    (h : ∀ st ∈ a.starts, st.kind = .row) : judgeM N t b s a = judge t b s a := by
  have hg : a.starts.any (fun st => st.kind == .given) = false := by
    rw [List.any_eq_false]
    intro st hst
    simp [h st hst]
  simp [judgeM, hg]

theorem answerM_rows {N : Nat} {t : Table} {b : BaseRecord} {l : Line} {a : Act}
    (h : ∀ st ∈ a.starts, st.kind = .row) : answerM N t b l a = Line.answer t b l a := by
  unfold answerM Line.answer
  rw [judgeM_rows h]
  rfl

theorem stepM_rows {N : Nat} {t : Table} {b : BaseRecord} {l : Line} {a : Act}
    (h : ∀ st ∈ a.starts, st.kind = .row) : stepM N t b l a = Line.step t b l a := by
  unfold stepM Line.step
  rw [answerM_rows h]
  rfl

theorem foldM {N : Nat} {t : Table} {b : BaseRecord} :
    ∀ (h : List Act) (l : Line), (∀ a ∈ h, ∀ st ∈ a.starts, st.kind = .row) →
      h.foldl (stepM N t b) l = h.foldl (Line.step t b) l
  | [], _, _ => rfl
  | a :: h, l, H => by
    simp only [List.foldl_cons]
    rw [stepM_rows (H a (List.mem_cons_self ..))]
    exact foldM h _ (fun a' ha' => H a' (List.mem_cons_of_mem _ ha'))

theorem blind (N : Nat) : theCodeHoldsNoLifetimeTotal → stmtM N := by
  intro ⟨h1, h2, b, l, p, snd, hr, hl, hc, H⟩
  refine ⟨?_, h2, b, l, p, snd, hr, hl, hc, ?_⟩
  · intro b l a hn hj
    apply h1 b l a hn
    unfold judgeM at hj
    split at hj
    · cases hj
    · exact hj
  · intro n
    obtain ⟨h, hlen, hall, hv⟩ := H n
    refine ⟨h, hlen, hall, ?_⟩
    rw [foldM h l (fun a ha => (hall a ha).2.2.2)]
    exact hv

#print axioms blind   -- [propext, Quot.sound]

open Machine.LawsPairs.J4
def hTwo : List Act :=
  h0 ++ [jGive 30, jEnd 31 (mid (pers 1) 30), jGive 32, jEnd 33 (mid (pers 1) 32)]
def lTwo : Line := lineOf Table.v5 (lane hTwo)
def bTwo : BaseRecord := (W Table.v5 (lane hTwo)).base.2

#guard ok Table.v5 (lane (hTwo ++ [jGive 34])) && vs Table.v5 (lane hTwo) == [T, T, T, T, T]
#guard lTwo.state.limitOf (.part 5) == none && bTwo.all (·.cap == none)
#guard (lTwo.state.started.filter (fun it =>
  it.kind == .given && !lTwo.state.ended.contains it.id)).length == 0
#guard judge Table.v5 bTwo lTwo.state (jGive 34) == .taken
#guard judgeM 2 Table.v5 bTwo lTwo.state (jGive 34) == .refused .code
#guard (stepM 2 Table.v5 bTwo lTwo (jGive 34)).verdicts.getLast? == some (.refused .code)
end JMutant
```

## Recorded (rule 7)

J: weak 3 (2 checked in Lean, 1 by hand); core wrong 0 (0 checked in Lean);
settled by what is known 1 (the `next-edition.md` line for K270's statement
half, C13's `countFor`). S: nothing read.

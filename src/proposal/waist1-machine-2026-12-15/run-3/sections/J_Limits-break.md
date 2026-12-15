# Section J (Limits): the break of the mended statements

Core: frozen at d7a609cc. Statements: `proofs/Machine/Laws/J_Limits.lean` as committed after the mend.

**Statements read: 3. Broken: 2, both checked in Lean** (four mutants; three files under `proofs/.lake/scratch/J_Limits/`, each run with `lake env lean` from `proofs/`, each clean, each theorem on `propext` alone, every `#guard` passing). **By hand: 0 breaks**, two notes. No statement is false of the frozen core and none is empty.

| Statement | Law | Verdict | Way | Mark | Smallest case |
|---|---|---|---|---|---|
| `anActOverTheCeilingIsRefused` | 49 | holds | | | Notes 1 and 2 below, by hand, not breaks. |
| `aSettingAboveTheCapIsKept` | 50 | **broken** | too weak | checked in Lean (`wrap.lean`, mutant B) | A judge that refuses every act that starts a limit: `bigLimit` (owner 1 sets 9 in part 5) is refused `code` under a cap of 1 and under no cap, no limit is ever read back, and all three parts of the statement hold. Law 50's "any one owner sets the lane's limits" and "kept and not refused" are both gone. |
| `aSettingAboveTheCapIsKept`, third part | 50 | **broken**, light | too weak | checked in Lean (`kept.lean`, mutant D) | "Kept" is said of the state right after the setting act only. A step under which the next act that starts nothing wipes every limit passes: 9 is read after `bigLimit`, `none` after one idle act. |
| `theCodeHoldsNoLifetimeTotal` | 51 (36, 50) | **broken** | too weak | checked in Lean (`wrap.lean`, mutant A) | A judge that refuses everything, in the code's name, once the lane has started more than N things: of four rows by one person, with no limit and no cap, two are taken and two refused `code`. That is a lifetime total for a lane, held by the code. Both parts of the statement hold, and so do the other two statements of the section. |
| `theCodeHoldsNoLifetimeTotal`, first part | 51, 36, 50 | **broken** | too weak (the definitions give it) | checked in Lean (`lif.lean`, mutant C) | The number in force and the count are named by the core's own `limitInForce` and `countFor`. Put any two functions in their place, in the core and so in the statement: it holds. With "neither set gives 2" and "the count is everything the lane ever started", the first row into part 5 (no limit, no cap) is refused `limit`, and the statement is true of it. |

## What each break says, in plain words

**Mutant B (law 50).** The mender's table says neon's "refusing every limit act passes" is mended. It is not. Part 1 is two cells of the table, which the mutant does not touch. Part 2 says two bases that differ in the cap give the same verdict: two refusals are the same verdict. Part 3 starts from "the act is taken", which never holds. Nothing in the statement says that a limit set by one live owner **is taken**. `wrap_passes` proves it for every refusing predicate at once, so the judge that takes nothing at all (`PZ`) passes the whole section too. What the law asks: a part that says an act which only starts a limit in a part, sent by one owner who stands on her live ownership in an open lane, is taken, whatever the cap (`ownsLive` is already in `LawsDefs.lean`).

**Mutant A (law 51).** The mend's second part speaks of `refuser` alone. `judge` can refuse `code` before the refuser is asked, and any other name (`live`, `backed`, `close`, `policy`, `rule`) is not covered by either part. The mender wrote this under "what the core still needs". It needs no change to the core: it is a statement about `judge`, and it can be written against d7a609cc now. One form: for every n, with no limit in the part and no cap in the base, n rows of one person into one part are all taken (the pairs run it for 20; the law says it for every n). Mutant A fails that for n = 3.

**Mutant C (laws 50, 51, 36).** The doc comment says "with neither set no count refuses anything" and "a limit of another part refuses nothing here". The Lean says the first only through `limitInForce`, which is the core's, so a core whose `limitInForce none none` is a number of the code's own passes. The limit is read by `State.limitOf`, which is in `LawsDefs.lean`, so the part of the limit is pinned; the count is read by the core's `countFor`, so a count of the whole lane passes (law 36: counts are per part). The mender answered neon's "leans on `countFor`" with "the count is the core's definition". With a mutant in hand the point stands, and the mend added a second lean of the same kind (`limitInForce`). What would close it without settling section L: say the number in the statement's own words (n is the limit, or the cap, and is at most each one that is set; with neither set there is no n), and say of the count only what law 36 already fixes (it counts nothing started in another part).

**Mutant D (law 50), light.** If another section already says that what a line started is never taken away, this one falls to it. I did not read other sections. Within J, "kept" holds for one state.

## Notes on law 49, worked by hand, not breaks

1. `anActOverTheCeilingIsRefused` says one direction: over the number, never taken. A core with a lower ceiling than `maxAct` passes (it is `wrap_passes` with `P` = "more than one thing"). Law 49 does not forbid a lower ceiling, so this is not counted.
2. The number counts starts, ends and what is stood on. What is inside one start is under no ceiling in the core: one owner state with any number of seats is one thing. This is the core's, and near P18; the statement is true to the core as it is.

## Not broken, and why

- Empty: the pairs of `LawsPairs/J_Limits.lean` show every hypothesis met (16 and 17 things; `bigLimit` taken; a row refused `limit`; `refuser` saying `code`).
- Off target: the "pending P18" and "pending section L" marks are kept and say what is open. Part 1 of law 50's statement pins level 1 for a limit (close reaches the setting of a limit); that is the table's choice and is said as `Table.v3`'s.
- False of the core: none. Part 3 of law 50 holds for any place; part 1 of law 51 is the refuser's limit branch read back.

## The Lean of each checked break

`lake env lean .lake/scratch/J_Limits/wrap.lean` (mutants A, B, Z):

```lean
import Machine.Laws.J_Limits
import Machine.Pairs
import Machine.LawsPairs.Fixtures

/-! Section J, break 1: a judge that refuses more, in the code's name, passes
all three statements. `wrap P` is the frozen judge with one line put before
it. -/

namespace JBreak
open Machine Machine.Laws Machine.Pairs Machine.LawsPairs

abbrev Judge := Table → BaseRecord → State → Act → Verdict
abbrev Step := Table → BaseRecord → State → Act → State × Verdict

/-- The three statements of `Laws/J_Limits.lean`, word for word, with the
judge and the step as parameters. -/
def S49 (J : Judge) : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (a : Act),
    t.code.maxAct < a.starts.length + a.ends.length + a.standsOn.length →
    J t base s a ≠ .taken

def S50 (J : Judge) (ST : Step) : Prop :=
  ((Table.v3.entry .limit).startedBy = .oneOwner ∧ (Table.v3.entry .limit).level = .is 1) ∧
  (∀ (base base' : BaseRecord) (s : State) (a : Act),
    (∀ st ∈ a.starts, st.kind = .limit) → a.ends = [] →
    { policyFor base s a with cap := none } = { policyFor base' s a with cap := none } →
    J Table.v3 base s a = J Table.v3 base' s a) ∧
  (∀ (base : BaseRecord) (s : State) (a : Act) (n : Nat),
    (∀ st ∈ a.starts, st.kind = .limit) →
    a.starts.getLast?.map (·.payload) = some (.body (.num n)) →
    J Table.v3 base s a = .taken →
    (ST Table.v3 base s a).1.limitOf a.place = some n)

def S51 (J : Judge) : Prop :=
  (∀ (base : BaseRecord) (s : State) (a : Act), J Table.v3 base s a = .refused .limit →
    ∃ n, limitInForce (s.limitOf a.place) (policyFor base s a).cap = some n ∧
      n < countFor Table.v3 s a (policyFor base s a).agents + a.starts.length) ∧
  (∀ (a : Act) (v v' : View) (o : Open) (pol : Policy) (level : Nat) (c : Code),
    refuser a v o pol level c = some .code → refuser a v' o pol level c = some .code)

-- the parameters change nothing: with the frozen judge and step these are the
-- section's statements
example : S49 judge = anActOverTheCeilingIsRefused := rfl
example : S50 judge step = aSettingAboveTheCapIsKept := rfl
example : S51 judge = theCodeHoldsNoLifetimeTotal := rfl

/-- The mutant: where `P` says so the act is refused in the code's name;
otherwise the frozen judge. -/
def wrap (P : State → Act → Bool) (t : Table) (base : BaseRecord) (s : State) (a : Act) :
    Verdict :=
  if P s a then .refused .code else judge t base s a

/-- `step`, with the mutant judge. -/
def wrapStep (P : State → Act → Bool) (t : Table) (base : BaseRecord) (s : State) (a : Act) :
    State × Verdict :=
  let v := wrap P t base s a
  let now := judgingPoint t s a
  (if v == .taken then s.take a now (actRoot a s.started (base.at now.base).agents) else s, v)

/-- Whatever `P` is, each statement that holds of the frozen core holds of
the mutant. -/
theorem wrap_passes (P : State → Act → Bool) :
    (S49 judge → S49 (wrap P)) ∧ (S50 judge step → S50 (wrap P) (wrapStep P)) ∧
      (S51 judge → S51 (wrap P)) := by
  refine ⟨?_, ?_, ?_⟩
  · intro h t base s a hlt
    unfold wrap
    split
    · intro hc; cases hc
    · exact h t base s a hlt
  · intro h
    refine ⟨h.1, ?_, ?_⟩
    · intro base base' s a h1 h2 h3
      unfold wrap
      split
      · rfl
      · exact h.2.1 base base' s a h1 h2 h3
    · intro base s a n h1 h2 hJ
      by_cases hP : P s a = true
      · simp [wrap, hP] at hJ
      · have e : ∀ b, wrap P Table.v3 b s a = judge Table.v3 b s a := by
          intro b; simp [wrap, hP]
        have es : wrapStep P Table.v3 base s a = step Table.v3 base s a := by
          simp only [wrapStep, step, e]
        rw [es]
        exact h.2.2 base s a n h1 h2 ((e base).symm.trans hJ)
  · intro h
    refine ⟨?_, h.2⟩
    intro base s a hJ
    by_cases hP : P s a = true
    · simp [wrap, hP] at hJ
    · have e : wrap P Table.v3 base s a = judge Table.v3 base s a := by simp [wrap, hP]
      exact h.1 base s a (e.symm.trans hJ)

#print axioms wrap_passes

/-- A: the code holds a lifetime total for a lane: once the lane has started
more than `n` things, nothing more is taken (law 51 forbids it). -/
def PA (n : Nat) : State → Act → Bool := fun s _ => n < s.started.length
/-- B: no act that starts a limit is ever taken: no owner sets a limit, and
every setting is refused (law 50 forbids it). -/
def PB : State → Act → Bool := fun _ a => a.starts.any (·.kind == .limit)
/-- Z: nothing is ever taken. -/
def PZ : State → Act → Bool := fun _ _ => true

def runW (P : State → Act → Bool) (base : BaseRecord) : State → List Act → List Verdict
  | _, [] => []
  | s, a :: h => (wrapStep P .v3 base s a).2 :: runW P base (wrapStep P .v3 base s a).1 h

def rows4 : List Act := (List.range 4).map (fun c => rowIn (500 + c) (me 1) 5 101 c)

-- the frozen core takes the four rows, with no limit and no cap; mutant A,
-- with the code's total two above what the lane was made with, takes two
#guard runW (fun _ _ => false) b0 lane3 rows4 == [.taken, .taken, .taken, .taken]
#guard runW (PA (lane3.started.length + 1)) b0 lane3 rows4 ==
  [.taken, .taken, .refused .code, .refused .code]
-- the frozen core takes the owner's limit of 9 under a cap of 1; mutant B
-- refuses it, and under no cap as well
#guard judge .v3 bCap lane3 bigLimit == .taken
#guard wrap PB .v3 bCap lane3 bigLimit == .refused .code
#guard wrap PB .v3 b0 lane3 bigLimit == .refused .code
#guard (wrapStep PB .v3 bCap lane3 bigLimit).1.limitOf (.part 5) == none

end JBreak
```

Answer: `'JBreak.wrap_passes' depends on axioms: [propext]`, no error, every `#guard` passes.

`lake env lean .lake/scratch/J_Limits/lif.lean` (mutant C):

```lean
import Machine.Laws.J_Limits
import Machine.Pairs
import Machine.LawsPairs.Fixtures

/-! Section J, break 2: `theCodeHoldsNoLifetimeTotal` names the number in
force and the count by the core's own `limitInForce` and `countFor`. The
judge below is the frozen one with those two as parameters; the statement,
with the same two parameters, holds whatever they are. -/

namespace JBreakC
open Machine Machine.Laws Machine.Pairs Machine.LawsPairs

abbrev Lif := Option Nat → Option Nat → Option Nat
abbrev Cnt := Table → State → Act → List (Nat × Nat) → Nat

def osOf (a : Act) (c : Code) := if c.eachStart then statesOf a else (startsState a).toList

def k2 (a : Act) (c : Code) : Bool := c.refuseEmpty && a.starts.isEmpty && a.ends.isEmpty
def k3 (a : Act) (c : Code) : Bool := c.eachStart && !oncePerSlot a
def k4 (a : Act) (c : Code) : Bool := !(osOf a c).all (lawfulState c)
def k5 (a : Act) (o : Open) (pol : Policy) (c : Code) : Bool :=
  !a.starts.all (fun st =>
      st.kind != .ownership ||
        (match st.holder with
         | .person p =>
           pol.signedIn.contains p &&
             (!(o == .base || (osOf a c).any (·.signatures)) || pol.keys.any (fun k => k.1 == p))
         | _ => false))
def k6 (a : Act) (o : Open) (pol : Policy) : Bool :=
  o == .unmade && a.starts.any (fun st => st.kind == .lane) && !mayMake pol a
def k7 (o : Open) (level : Nat) : Bool := o == .closed && 1 ≤ level
def k8 (lif : Lif) (a : Act) (v : View) (pol : Policy) (level : Nat) : Bool :=
  2 ≤ level &&
      (match a.place with
       | .part _ => true
       | _ => false) &&
      (match lif v.limit pol.cap with
       | some n => n < v.count + a.starts.length
       | none => false)
def k9 (a : Act) (v : View) (pol : Policy) (level : Nat) (c : Code) : Bool :=
  3 ≤ level && a.starts.any (fun st =>
      st.kind == .row &&
        (v.rules.any (fun r => r.objects c.rulesBySee st v.rows) ||
          pol.globalRules.any (fun r =>
            r.objects c.rulesBySee st (if c.globalByAct then none else v.rows))))

/-- `refuser` of the frozen core, with `limitInForce` as the parameter `lif`. -/
def refuserC (lif : Lif) (a : Act) (v : View) (o : Open) (pol : Policy) (level : Nat) (c : Code) :
    Option Why :=
  if c.maxAct < a.starts.length + a.ends.length + a.standsOn.length then some .code
  else if k2 a c then some .code
  else if k3 a c then some .code
  else if k4 a c then some .code
  else if k5 a o pol c then some .code
  else if k6 a o pol then some .policy
  else if k7 o level then some .close
  else if k8 lif a v pol level then some .limit
  else if k9 a v pol level c then some .rule
  else none

theorem refuserC_real : refuserC limitInForce = refuser := by
  funext a v o pol level c; rfl

/-- `viewOf` of the frozen core, with `countFor` as the parameter `cnt`. -/
def viewOfC (cnt : Cnt) (t : Table) (s : State) (a : Act) (agents : List (Nat × Nat)) : View :=
  { rows := if maySee s a.sender.who a.place then
              some (s.started.filter (fun it => it.kind == .row && it.place == a.place))
            else none,
    rules := rulesOf t s a.place,
    limit := (s.started.filter (fun it =>
      it.kind == .limit && it.place == a.place)).getLast?.bind numOf,
    count := cnt t s a agents }

def liveNo (t : Table) (base : BaseRecord) (s : State) (a : Act) : Bool :=
  !liveWith t.staleInLive a s.started s.ended
      (if t.lanesAreMade then draftStanding (base.at (judgingPoint t s a).base) s a else []) ||
    (t.hiddenIsMissing &&
      !a.ends.all (fun e => (find s.started e).all (seesItem s a.sender.who)))

def backedNo (t : Table) (base : BaseRecord) (s : State) (a : Act) : Bool :=
  !Backed a s.started s.sent s.ended (judgingPoint t s a)
    (base.at (if t.signInAtJudging then (judgingPoint t s a).base else a.stamp.base)).toSignIns t
    (if t.lanesAreMade then draftStanding (base.at (judgingPoint t s a).base) s a else [])

/-- `judge` of the frozen core, with the two parameters. -/
def judgeC (lif : Lif) (cnt : Cnt) (t : Table) (base : BaseRecord) (s : State) (a : Act) :
    Verdict :=
  if liveNo t base s a then .refused .live
  else if backedNo t base s a then .refused (if placed t a s.started then .backed else .code)
  else
    match refuserC lif a (viewOfC cnt t s a (base.at (judgingPoint t s a).base).agents)
        (openFor t s) (base.at (judgingPoint t s a).base) (levelAt t s (judgingPoint t s a) a)
        t.code with
    | some w => .refused w
    | none => .taken

/-- With the core's own two functions it is the frozen judge. -/
theorem judgeC_real : judgeC limitInForce @countFor = judge := by
  funext t base s a; rfl

/-- `theCodeHoldsNoLifetimeTotal`, word for word, with the two parameters in
the judge and in the statement alike. -/
def S51C (lif : Lif) (cnt : Cnt) : Prop :=
  (∀ (base : BaseRecord) (s : State) (a : Act), judgeC lif cnt Table.v3 base s a = .refused .limit →
    ∃ n, lif (s.limitOf a.place) (policyFor base s a).cap = some n ∧
      n < cnt Table.v3 s a (policyFor base s a).agents + a.starts.length) ∧
  (∀ (a : Act) (v v' : View) (o : Open) (pol : Policy) (level : Nat) (c : Code),
    refuserC lif a v o pol level c = some .code → refuserC lif a v' o pol level c = some .code)

theorem S51C_real : S51C limitInForce @countFor = theCodeHoldsNoLifetimeTotal := by
  simp only [S51C, judgeC_real, refuserC_real]
  rfl

theorem refuserC_limit {lif : Lif} {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat}
    {c : Code} (h : refuserC lif a v o pol level c = some .limit) :
    ∃ n, lif v.limit pol.cap = some n ∧ n < v.count + a.starts.length := by
  have hc : k8 lif a v pol level = true := by
    unfold refuserC at h
    repeat' (split at h)
    all_goals first | assumption | cases h
  unfold k8 at hc
  simp only [Bool.and_eq_true] at hc
  obtain ⟨_, h3⟩ := hc
  split at h3
  · rename_i n hn
    exact ⟨n, hn, of_decide_eq_true h3⟩
  · cases h3

theorem refuserC_code {lif : Lif} {a : Act} {v v' : View} {o : Open} {pol : Policy} {level : Nat}
    {c : Code} (h : refuserC lif a v o pol level c = some .code) :
    refuserC lif a v' o pol level c = some .code := by
  unfold refuserC at h ⊢
  repeat' (split at h)
  all_goals first | (cases h; done) | simp [*]

/-- Whatever stands in the place of `limitInForce` and `countFor`, the
statement holds. -/
theorem C_passes (lif : Lif) (cnt : Cnt) : S51C lif cnt := by
  refine ⟨?_, fun a v v' o pol level c h => refuserC_code h⟩
  intro base s a h
  unfold judgeC at h
  split at h
  · cases h
  · split at h
    · split at h <;> cases h
    · split at h
      · rename_i w hw
        cases h
        exact refuserC_limit hw
      · cases h

#print axioms C_passes

/-- With neither a limit nor a cap set, a number of the code's own: 2. -/
def lifBad : Lif := fun l c =>
  match l, c with
  | none, none => some 2
  | l, c => limitInForce l c

/-- Everything the lane has ever started: in any part, by anyone, ended or
not. -/
def cntLane : Cnt := fun _ s _ _ => s.started.length

-- no limit in part 5 and no cap in the base; the frozen core takes the row;
-- the mutant refuses it in a limit's name, for a total the code holds
#guard lane3.limitOf (.part 5) == none && (policyFor b0 lane3 aRow).cap == none
#guard judge .v3 b0 lane3 aRow == .taken
#guard judgeC lifBad cntLane .v3 b0 lane3 aRow == .refused .limit
#guard judgeC (fun _ _ => some 0) @countFor .v3 b0 lane3 aRow == .refused .limit

theorem bad_passes : S51C lifBad cntLane := C_passes _ _

end JBreakC
```

Answer: `'JBreakC.C_passes' depends on axioms: [propext]`, no error, every `#guard` passes. `refuserC_real` and `judgeC_real` are by `rfl`: with the core's own two functions the copy is the frozen judge.

`lake env lean .lake/scratch/J_Limits/kept.lean` (mutant D):

```lean
import Machine.Laws.J_Limits
import Machine.Pairs
import Machine.LawsPairs.Fixtures

/-! Section J, break 3: "kept" is said of the next state only. -/

namespace JBreakD
open Machine Machine.Laws Machine.Pairs Machine.LawsPairs

/-- The mutant: an act that starts nothing, taken or refused, wipes every
limit the line holds. -/
def stepD (t : Table) (base : BaseRecord) (s : State) (a : Act) : State × Verdict :=
  if a.starts.isEmpty then
    ({ (step t base s a).1 with
        started := (step t base s a).1.started.filter (fun it => it.kind != .limit) },
      (step t base s a).2)
  else step t base s a

/-- The third part of `aSettingAboveTheCapIsKept`, with the step as a
parameter. -/
def kept (ST : Table → BaseRecord → State → Act → State × Verdict) : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (n : Nat),
    (∀ st ∈ a.starts, st.kind = .limit) →
    a.starts.getLast?.map (·.payload) = some (.body (.num n)) →
    judge Table.v3 base s a = .taken →
    (ST Table.v3 base s a).1.limitOf a.place = some n

example : aSettingAboveTheCapIsKept → kept step := fun h => h.2.2

theorem D_passes : kept step → kept stepD := by
  intro h base s a n h1 h2 hJ
  have hne : a.starts.isEmpty = false := by
    cases hs : a.starts with
    | nil => rw [hs] at h2; simp at h2
    | cons x xs => rfl
  have es : stepD Table.v3 base s a = step Table.v3 base s a := by simp [stepD, hne]
  rw [es]
  exact h base s a n h1 h2 hJ

#print axioms D_passes

def after : State := (step .v3 bCap lane3 bigLimit).1
def idle : Act := { aRow with starts := [] }

#guard after.limitOf (.part 5) == some 9
#guard (step .v3 bCap after idle).1.limitOf (.part 5) == some 9
#guard (stepD .v3 bCap after idle).1.limitOf (.part 5) == none

end JBreakD
```

Answer: `'JBreakD.D_passes' depends on axioms: [propext]`, no error, every `#guard` passes.

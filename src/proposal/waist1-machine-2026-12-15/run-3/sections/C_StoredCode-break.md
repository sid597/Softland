# Section C (stored code): the break of stage 2

Against the frozen core `d7a609cc` (`Core.lean` and `LawsDefs.lean` are
unchanged since). Statements read: **7**, all of
`proofs/Machine/Laws/C_StoredCode.lean`. No file of the machine was changed.

**Broken: 5 of 7, each checked in Lean.**

- **1 new:** `aRuleReadsItsPartThroughWhatTheSenderMaySee` is too weak, in two
  ways. Both go back to the mender.
- **4 known:** the four `Interp` statements use no constant of `Core.lean`, so
  they hold under every mutant of the core. The mender wrote the same (off the
  core, a need of the next edition). The check in Lean is new; there is
  nothing to mend in the statements on this core.
- **2 hold:** `aStoredRuleCanOnlyRefuse` and
  `aRuleRefusesOnlyARowOfItsOwnPart`. A search found no history that makes
  either false.

Worked by hand, not checked: what the section does not say at all (last part).

Scratch, both files run clean with `lake env lean` from `proofs/`:

- `proofs/.lake/scratch/C_StoredCode/Mutants.lean`: what each statement leans
  on, the two mutants, the proofs under them.
- `proofs/.lake/scratch/C_StoredCode/Search.lean`: the search for a false case
  of statements 5 and 6.

## One row per statement

| # | statement | laws | verdict | way | mark | smallest case |
|---|---|---|---|---|---|---|
| 1 | `aRunWithinItsBudgetEnds` | 11, 12 | broken, known | too weak: off the core | checked in Lean | uses 0 constants of `Core.lean`; any core makes it true |
| 2 | `aRunCostsNoMoreThanItsBudget` | 11, 12 | broken, known | too weak: off the core | checked in Lean | the same |
| 3 | `aRunGivesTheSameValueEveryTime` | 4, 11 | broken, known | too weak: off the core | checked in Lean | the same |
| 4 | `aLaterEditionRunsOldCodeTheSame` | 6, 11 | broken, known | too weak: off the core | checked in Lean | the same |
| 5 | `aStoredRuleCanOnlyRefuse` | 13 | holds | - | search, 0 false of 36,720 and of 680 | - |
| 6 | `aRuleRefusesOnlyARowOfItsOwnPart` | 13, 19, 36, 39 | holds | - | search, 0 false of 122 | - |
| 7 | `aRuleReadsItsPartThroughWhatTheSenderMaySee` | 13 | **broken, new** | too weak, twice (7a, 7b) | checked in Lean | 7a: rule `bigRowsAtMost 5 0`, a row of 3, a sender who may not see. 7b: D's row of 9 after `[dWrite, bigRule]` |

## Statement 7, break 7a: it does not tell answer 13 from call 4

**The law.** "An act on which it reads outside that is refused, and on every
other act it runs for every sender."

**What the statement says.** It ties `Rule.objects` to the core's own
`Rule.reads`: where `reads` is true she is refused, where it is false she gets
what a sender who sees gets. Nothing ties `reads` to what the rule really
reads. A core that says "reads" of a row on which the rule's answer does not
depend on the rows still makes every word true.

**The mutant.** `Rule.reads` gives `true` for `bigRowsAtMost` on every row.
That is call 4 for this form, the form the core's own comment calls "the form
that tells answer 13 from call 4". The third part of the statement holds of
the mutant word for word (`Mut.third`). The first two parts do not mention
`reads`.

**The smallest case.** Rule `bigRowsAtMost 5 0`, a row of value 3, a sender who
may write and may not see. The rule says nothing against the row whatever the
rows are (`saysNothing`, for every `rs`). The core lets her through. The
mutant refuses her. The law says the rule runs for her.

**Statements 5 and 6 do not catch it (worked by hand).** 5 only needs "one
more rule in the list can only add a refusal", true of any `objects`. 6 is
"refused in a rule's name, so some rule objects", true of any `objects`. A
statement that her answer does not depend on the rows would not catch it
either: the mutant's answer to her depends on no row.

**A sentence that catches it**, to add to the third part (holds of the core by
hand, form by form; fails of the mutant at the smallest case):

```lean
(r.objects Table.v3.code.rulesBySee st none = true → ∃ rs', r.says st v rs' = true)
```

In words: without the rows she is refused only on a row that the rule refuses
for some rows of the part.

## Statement 7, break 7b: "said of the machine", with no word of the judge

**The law.** "An act on which it reads outside that **is refused**."

**What the statement says.** Its docstring says "said of the machine". It
names `viewOf` and `Rule.objects` and never `judge` or `refuser` (`#deps`:
`judge=false refuser=false`). So it holds whatever the judge does with the
rules. No statement of the section says that an act a rule objects to is
refused: 5 says a rule can do no more than refuse, 6 says a refusal in a
rule's name has a rule behind it.

**The mutant.** `judgeN`: the core's judge, with every refusal in a rule's
name turned into "taken". No rule ever refuses.

- Statement 7 holds of it: `real7` proves the statement of the frozen core
  and uses nothing of the judge.
- Statement 6 holds of it with any conclusion: `sixN` (`judgeN` never gives
  `.refused .rule`).
- Statement 5 holds of it: `fiveN`, from the premise that on the core a new
  rule either leaves the verdict or turns a **taken** act into a refusal. The
  premise is not proved. The search found it in every case (0 of 36,720 and 0
  of 680 where another refusal turned into a rule's). So this third of 7b is
  worked by hand.

**The smallest case.** After `[dWrite, bigRule]`, D's row of 9 (`row 521 (me 4)
5 372 9`): the core refuses it in a rule's name, `judgeN` takes it (`#guard`).

**A sentence that catches it** (the search found no taken act among 536 with a
row that a rule objects to; not proved):

```lean
∀ (base : BaseRecord) (s : State) (a : Act) (st : Start), st ∈ a.starts → st.kind = .row →
  ((∃ it ∈ s.started, ∃ r, it.kind = .rule ∧ it.place = a.place ∧ isLatest s.started it = true ∧
      it.payload = .body (.rule r) ∧
      r.objects true st (s.rowsFor a.sender.who a.place) = true) ∨
    (∃ r ∈ (policyFor base s a).globalRules, r.objects true st none = true)) →
  judge Table.v3 base s a ≠ .taken
```

The prover has to check it where an act's level is below 3 (`levelAt`).

## Statements 1 to 4: off the core

`#deps` walks every constant a statement uses, through `Machine.*`
definitions, and counts those that `Core.lean` holds:

```
aRunWithinItsBudgetEnds:          judge=false refuser=false viewOf=false constants of Core.lean=0
aRunCostsNoMoreThanItsBudget:     judge=false refuser=false viewOf=false constants of Core.lean=0
aRunGivesTheSameValueEveryTime:   judge=false refuser=false viewOf=false constants of Core.lean=0
aLaterEditionRunsOldCodeTheSame:  judge=false refuser=false viewOf=false constants of Core.lean=0
aStoredRuleCanOnlyRefuse:         judge=true  refuser=true  viewOf=true  constants of Core.lean=833
aRuleRefusesOnlyARowOfItsOwnPart: judge=true  refuser=true  viewOf=true  constants of Core.lean=832
aRuleReadsItsPartThroughWhatTheSenderMaySee: judge=false refuser=false viewOf=true constants of Core.lean=290
```

A statement that uses no constant of the core is true of every core, so no
core that breaks laws 6, 11 or 12 can make it false. The mender's report says
the same and puts it with the next edition. I agree: the core holds no
interpreter, and there is no mend of the statement that would say more.

Worked by hand, on the four as claims about `Interp`:

- 1: holds of `Interp`. The hypothesis that no operation is free is not in the
  law ("bounded"); the docstring says so, and the pair with `opsFree` shows
  it is needed.
- 2: holds. "Spent" is the interpreter's own count of declared costs. Nothing
  says the bytes really held (the mender's point).
- 3: holds. For the same number of operations it is `rfl`; "none does I/O" is
  the type of `Ops.run`, as the docstring says.
- 4: the law's demand is its hypothesis. "An edition's operations keep their
  meaning and cost for good" is what `∀ op, new.run (f op) = old.run op ∧ …`
  assumes. An edition that changes a cost (`opsDear` of the pairs) is let
  through, since nothing in the core is an edition of operations.

## Statements 5 and 6: the search

`Search.lean` runs the frozen `judge Table.v3` over 5 states (`lane3`,
`sStale`, `sNever`, after `[dWrite, bigRule]`, after `[at5, r1, r2, limit2]`)
and 17 acts of the pairs.

- **5, first half.** A new rule item with id 900: place in part 5, part 6 or
  the fixed path; slot none, `(0,7)` or `(0,0)`; four rules, two of them on a
  stale write; `replaces` or `src` naming each started id; `hangs` both ways.
  36,720 cases meet the hypotheses. 34,368 leave the verdict. 2,352 turn a
  taken act into a refusal in a rule's name. 0 make the statement false.
- **5, second half.** One more global rule, on two bases: 680 cases, 619 the
  same, 61 taken to refused, 0 false.
- **6.** The same acts, each also moved to the fixed path, the policy, a
  person's record and parts 5 and 6, on three bases (two with a global rule):
  122 acts are refused in a rule's name, and the conclusion holds of all 122,
  "the act's place is a part" among it. The mender left that conjunct
  unchecked; the search did not break it.

A search is not a proof. The hypotheses of 5 hold together (the pairs'
`freshRule`, and 36,720 cases here), and 5 has teeth: 2,352 cases change a
verdict.

## What the section does not say (worked by hand)

- Law 13, "No rule reads an index": no statement. On this core it is the type
  of `Rule.says` (it is given the rows and nothing else), and the core holds
  no index.
- Law 12, where the interpreter runs: no statement. The same need as laws 11
  and 6.
- Laws 14 and 15: no statement, as the mender's report says.

## The Lean of the checked breaks

From `proofs/.lake/scratch/C_StoredCode/Mutants.lean`. Lean accepts the file
with two warnings (an unused simp argument) and no error.

```lean
/-! Statement 7 holds of the frozen core, with no word of the judge -/
theorem real7 : Machine.Laws.aRuleReadsItsPartThroughWhatTheSenderMaySee := by
  have hb : Table.v3.code.rulesBySee = true := by first | rfl | decide
  refine ⟨hb, fun _ _ _ => rfl, ?_⟩
  intro r st v d b rs h
  cases r with
  | valueAtMost n => simp [Rule.objects, Rule.reads, h, hb, Rule.actOnly, Rule.says]
  | rowsAtMost n => simp [Rule.objects, Rule.reads, h, hb, Rule.actOnly, Rule.says]
  | bigRowsAtMost o n =>
    cases v <;> simp [Rule.objects, Rule.reads, h, hb, Rule.actOnly, Rule.says] <;>
      (try (intros; omega))
  | stale m =>
    cases hr : st.replaces <;> cases m <;>
      simp [Rule.objects, Rule.reads, h, hb, hr, Rule.actOnly, Rule.says, staleUnder]

/-! 7a. A mutant of `Rule.reads`: `bigRowsAtMost` reads its part on every row. -/
namespace Mut
def reads (r : Rule) (st : Start) : Bool :=
  match r with
  | .valueAtMost _ => false
  | .rowsAtMost _ => true
  | .bigRowsAtMost _ _ => true
  | .stale m => st.replaces.isSome && m != .never

def objects (bySee : Bool) (r : Rule) (st : Start) (rows : Option (List Item)) : Bool :=
  match st.payload with
  | .body (.row val _ _) =>
    (match rows with
     | some rs => r.says st val rs
     | none => if r.actOnly then r.says st val [] else !bySee || reads r st)
  | _ => false

theorem third : ∀ (r : Rule) (st : Start) (v : RowVal) (d : Option Nat) (b : Option Id)
    (rs : List Item), st.payload = .body (.row v d b) →
    objects Table.v3.code.rulesBySee r st (some rs) = r.says st v rs ∧
    (reads r st = true → objects Table.v3.code.rulesBySee r st none = true) ∧
    (reads r st = false →
      objects Table.v3.code.rulesBySee r st none =
        objects Table.v3.code.rulesBySee r st (some rs)) ∧
    (r.actOnly = true → reads r st = false) := by
  have hb : Table.v3.code.rulesBySee = true := by first | rfl | decide
  intro r st v d b rs h
  cases r with
  | valueAtMost n => simp [objects, reads, h, hb, Rule.actOnly, Rule.says]
  | rowsAtMost n => simp [objects, reads, h, hb, Rule.actOnly, Rule.says]
  | bigRowsAtMost o n => simp [objects, reads, h, hb, Rule.actOnly, Rule.says]
  | stale m =>
    cases hr : st.replaces <;> cases m <;>
      simp [objects, reads, h, hb, hr, Rule.actOnly, Rule.says, staleUnder]
end Mut

#guard !(Rule.bigRowsAtMost 5 0).says (rowOf 3) (.value 3) []
#guard !(Rule.bigRowsAtMost 5 0).objects true (rowOf 3) none
#guard Mut.objects true (Rule.bigRowsAtMost 5 0) (rowOf 3) none

theorem saysNothing (rs : List Item) :
    (Rule.bigRowsAtMost 5 0).says (rowOf 3) (.value 3) rs = false := by
  simp [Rule.says]

/-! 7b. A mutant of the judge: no rule ever refuses. -/
def judgeN (t : Table) (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  match judge t base s a with
  | .refused .rule => .taken
  | v => v

theorem judgeN_never (t : Table) (base : BaseRecord) (s : State) (a : Act) :
    judgeN t base s a ≠ .refused .rule := by
  unfold judgeN
  split
  · intro h; cases h
  · rename_i hne; intro h; exact hne h

theorem sixN (P : Prop) (base : BaseRecord) (s : State) (a : Act) :
    judgeN Table.v3 base s a = .refused .rule → P :=
  fun h => absurd h (judgeN_never _ _ _ _)

theorem fiveN (base base' : BaseRecord) (s s' : State) (a : Act)
    (h : judge Table.v3 base' s' a = judge Table.v3 base s a ∨
      (judge Table.v3 base' s' a = .refused .rule ∧ judge Table.v3 base s a = .taken)) :
    judgeN Table.v3 base' s' a = judgeN Table.v3 base s a ∨
      judgeN Table.v3 base' s' a = .refused .rule := by
  rcases h with h | ⟨h1, h2⟩
  · left; simp [judgeN, h]
  · left; simp [judgeN, h1, h2]

#guard let s := (run .v3 b0 lane3 [dWrite, bigRule]).state
  judge .v3 b0 s (row 521 (me 4) 5 372 9) == R .rule &&
    judgeN .v3 b0 s (row 521 (me 4) 5 372 9) == T
```

What `Search.lean` printed:

```
(36720, [34368, 2352, 0, 0])   -- statement 5, first half: cases; same, taken→rule, other→rule, false
[]                             -- no case of the last two kinds
[619, 61, 0, 0]                -- statement 5, second half
(122, 0)                       -- statement 6: refused in a rule's name; of them false
(536, 0, [refused live, refused rule, refused code, refused backed])
                               -- acts with a row a rule objects to; of them taken; their verdicts
```

## What I did not do

- I read no other section. Whether a statement elsewhere (U's
  `nonInterference`, B's judging) says that a rule's objection is a refusal,
  I do not know; if one does, 7b is closed there and only the docstring of 7
  ("said of the machine") says too much.
- `fiveN`'s premise and the two sentences I propose are not proved, only
  searched.
- Budget: 14 tool rounds of 20.

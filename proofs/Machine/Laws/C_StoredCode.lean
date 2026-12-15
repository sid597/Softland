import Machine.LawsDefs
import Machine.Reached
import Machine.NextAct

namespace Machine.Laws

/-! ## C. Stored code (laws 6, 11 to 15)

Run 4 (rule 4, K262): a statement on the machine is said of the next act at a
reached line (`nextActAt`, `Machine/NextAct.lean`; the line is `Reached.lean`'s
one definition), under `Table.v5`, the table of the fifth pass. `Table.v3`
stays only in the older guards: `.v5` is not a restriction of `.v3`, so
nothing proved of `.v3` carries to `.v5`.

The core holds no interpreter (`LawsDefs.lean`, `Interp`). The four statements
of laws 11 and 12 are said of every set of operations, and of no state; they
stand off the core until the interpreters are in it (K274). Nothing is claimed
of which operations there are, which `LAWS.md` section L leaves open. -/

namespace StoredCode

/-- The rows a rule is given of the act's part (laws 13, 59): the part's rows
where a right that the act names, and its sender holds, sees the part, and
nothing otherwise. "What the act's sender may see" is read, as every part of a
verdict is, from the ids the act names and nowhere else (law 59, the core's
C4): a see right she holds and does not name gives a rule nothing. Run 3's
`State.rowsFor` asked every right she holds. -/
def rowsNamed (s : State) (a : Act) : Option (List Item) :=
  if (stood a s.started).any (fun it => (rightNow s.started it a.place).any seesPart) then
    some (s.started.filter (fun it => it.kind == .row && it.place == a.place))
  else none

end StoredCode

open StoredCode

/-- Laws 11, 12. "Each has a bounded cost in steps and bytes." A run within
its budget ends: where no operation is free, a run that is given a budget has
ended after at most as many operations as the budget has steps, and one more
to find that out. It has a value, or its next operation did not fit, or it has
no instruction. The law says "bounded"; that no operation costs nothing is
what ending needs, and is a hypothesis here. Said of every set of operations
and of no state: "each [operation] has a bounded cost" speaks of every
operation of every edition, whatever line runs it. -/
def aRunWithinItsBudgetEnds : Prop :=
  ∀ (σ ν : Type) (ops : Interp.Ops σ ν) (code : List ops.Op) (budget : Interp.Cost)
    (input : σ),
    (∀ op, 1 ≤ (ops.cost op).steps) →
    (Interp.runFor ops code budget (budget.steps + 1) (Interp.start input)).ended = true

/-- Laws 11, 12. "Each has a bounded cost in steps and bytes." However long a
run is let run, what it has spent is within its budget, in steps and in bytes.
Said of every set of operations and of no state ("each has a bounded cost"). -/
def aRunCostsNoMoreThanItsBudget : Prop :=
  ∀ (σ ν : Type) (ops : Interp.Ops σ ν) (code : List ops.Op) (budget : Interp.Cost)
    (input : σ) (n : Nat),
    (Interp.runFor ops code budget n (Interp.start input)).spent.within budget = true

/-- Laws 4, 11. "None does I/O." A run gives the same value every time: once
it has ended, letting it run longer changes nothing, so any two runs of the
same code on the same input within the same budget that have ended agree on
the value and on what was spent. That an operation reads nothing but what the
interpreter holds is the type of `Interp.Ops.run`. Said of every set of
operations and of no state ("none does I/O" speaks of every operation). -/
def aRunGivesTheSameValueEveryTime : Prop :=
  ∀ (σ ν : Type) (ops : Interp.Ops σ ν) (code : List ops.Op) (budget : Interp.Cost)
    (input : σ) (n m : Nat),
    (Interp.runFor ops code budget n (Interp.start input)).ended = true →
    (Interp.runFor ops code budget m (Interp.start input)).ended = true →
    Interp.runFor ops code budget n (Interp.start input) =
      Interp.runFor ops code budget m (Interp.start input)

/-- Laws 6, 11. "An edition's operations keep their meaning and cost for
good"; "every shipped rules edition stays runnable". A later edition that
holds every operation of an older one, with the meaning and the cost it had,
runs the older edition's code to the same value at the same cost, step for
step. Said of every two sets of operations and of no state ("for good",
"every shipped rules edition"). -/
def aLaterEditionRunsOldCodeTheSame : Prop :=
  ∀ (σ ν : Type) (old new : Interp.Ops σ ν) (f : old.Op → new.Op),
    (∀ op, new.run (f op) = old.run op ∧ new.cost (f op) = old.cost op) →
    ∀ (code : List old.Op) (budget : Interp.Cost) (input : σ) (n : Nat),
      Interp.runFor new (code.map f) budget n (Interp.start input) =
        Interp.runFor old code budget n (Interp.start input)

/-- Law 13; removed law 10; K083. "A stored rule can only refuse." On the
machine, at a reached line and the next act at it (K262: run 3's form, of
every state, was false only at a state no line reaches, a lend hanging on
itself): storing one more rule in a fresh slot of a place leaves the verdict
on that act as it was or turns it into a refusal in a rule's name; so does
giving the base one more global rule, at every point of its record. A rule on
a stale write is a setting of the part (law 39, answer 3, K083): the code's
default is the first value of that setting, so storing the part's first one
changes the setting and is not said here; a further one, beside a stored one,
only refuses. The new rule is new: no item of the line and no part of the act
(its starts as the gate makes their ids, its ends, what it stands on) names
its id. Claimed for `Table.v5`. -/
def aStoredRuleCanOnlyRefuse : Prop :=
  (∀ (b : BaseRecord) (l : Line) (a : Act) (it : Item) (r : Rule),
    nextActAt Table.v5 b l a →
    it.kind = .rule → it.payload = .body (.rule r) →
    it.id ∉ l.state.started.map (·.id) → it.id ∉ l.state.ended →
    (∀ x ∈ l.state.started, x.src ≠ some it.id ∧ x.replaces ≠ some it.id ∧
      x.givenFrom ≠ some it.id ∧ x.lentFrom ≠ some it.id) →
    slotItems l.state.started .rule it.place it.slot = [] →
    (r.isStale = false ∨
      ∃ x ∈ l.state.started, x.kind = .rule ∧ x.place = it.place ∧
        isLatest l.state.started x = true ∧ (ruleOf x).any Rule.isStale = true) →
    it.id ∉ a.ends → it.id ∉ a.standsOn →
    (∀ st ∈ (Table.v5.idsOf a).starts,
      st.id ≠ it.id ∧ st.replaces ≠ some it.id ∧ st.src ≠ some it.id) →
    judge Table.v5 b { l.state with started := l.state.started ++ [it] } a =
        judge Table.v5 b l.state a ∨
      judge Table.v5 b { l.state with started := l.state.started ++ [it] } a =
        .refused .rule) ∧
  (∀ (b : BaseRecord) (l : Line) (a : Act) (r : Rule),
    nextActAt Table.v5 b l a →
    judge Table.v5 (b.map (fun p => { p with globalRules := r :: p.globalRules })) l.state a =
        judge Table.v5 b l.state a ∨
      judge Table.v5 (b.map (fun p => { p with globalRules := r :: p.globalRules })) l.state a =
        .refused .rule)

/-- Laws 13, 19, 36, 39. "It judges only ordinary writes into its own part";
"every control that a verdict reads is in the owner state or belongs to one
part". The next act at a reached line, refused in a rule's name, is in a part
and starts a row, and a rule objects to that row which is one of three: a
rule that the act's own part stores and that is still the latest of its slot
(a rule lifted by a later one in its slot refuses nothing); the code's default
on a stale write (law 39), only where the part stores no rule on a stale write
of its own; or a global rule of the base at the point the act is judged at.
Each is run on the rows the act's sender is given by the rights she names
(`rowsNamed`, laws 13 and 59). A rule of another part refuses nothing here.
Claimed for `Table.v5`. -/
def aRuleRefusesOnlyARowOfItsOwnPart : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .refused .rule →
    (∃ n, a.place = .part n) ∧
    ∃ st ∈ a.starts, st.kind = .row ∧
      ((∃ it ∈ l.state.started, ∃ r, it.kind = .rule ∧ it.place = a.place ∧
          isLatest l.state.started it = true ∧ it.payload = .body (.rule r) ∧
          r.objects true st (rowsNamed l.state a) = true) ∨
        ((∀ it ∈ l.state.started, it.kind = .rule → it.place = a.place →
            isLatest l.state.started it = true → ∀ r, it.payload = .body (.rule r) →
              r.isStale = false) ∧
          (Rule.stale Table.v5.stale).objects true st (rowsNamed l.state a) = true) ∨
        (∃ r ∈ (b.at (judgingPoint Table.v5 l.state a).base).globalRules,
          r.objects true st none = true))

/-- Law 13, as answer 13 left it, read with law 59. "A rule reads its part
only through what the act's sender may see: an act on which it reads outside
that is refused, and on every other act it runs for every sender. A rule that
looks only at the act runs for every sender." What the sender may see, inside
a verdict, is what the rights her act names see (law 59: "a verdict reads her
standing from those ids and nowhere else"; the core's C4).

Six parts. (1) `Table.v5` runs its rules by what the sender may see. (2) At a
reached line, what the judge gives the refusers of the next act's part is
`rowsNamed`: the part's rows where a right the act names sees the part, and
nothing where none does. (3) For a row and a rule, run as `Table.v5` runs it:
a sender who is given the rows gets what the rule says of them; a sender who
is given none is refused if the rule reads the part on this row; if it does
not, the rule gives her what it gives a sender who sees; a rule that looks
only at the act reads the part on no row; and a sender given no rows is
refused only on a row that the rule refuses for some rows of the part (break
7a: "reads" is what the rule really reads). Part (3) is said of every rule and
row, and of no state: "on every other act it runs for every sender" and "a
rule that looks only at the act runs for every sender" speak of every act.
(4) The next act at a reached line that starts a row to which a latest rule of
its part, run on what she names, or a global rule objects is not taken (break
7b). (5) The next act at a reached line refused in a rule's name has a row to
which a rule of its part, on what she names, or a global rule objects as
`Table.v5` runs it (neon's second break, `badJudgeCall4`: a judge that runs
rules as call 4 did). So what a rule tells a sender whose act names no see of
the part is a function of the rule and of her act, never of the rows. (6)
"An act on which it reads outside that is refused": the next act at a reached
line that is given the part's rows (`rowsNamed` is `some`), whose sender may
not see the part (`maySee`, which asks that her rights stand), and one of
whose rows a rule of the part reads, is refused, and not in a rule's name: a
rule's words there would be said of rows she may not see. Run 4's breaker
(`C_StoredCode-break.md`): `rowsNamed` reads no end, so a see she names and
that has been ended still gives the rows; without (6), a judge that ran the
rules on them (refusing in the rule's name, or taking the act where none
objects) met parts (1) to (5). -/
def aRuleReadsItsPartThroughWhatTheSenderMaySee : Prop :=
  Table.v5.code.rulesBySee = true ∧
  (∀ (b : BaseRecord) (l : Line) (a : Act) (ag : List (AgentId × Nat)),
    nextActAt Table.v5 b l a →
    (viewOf Table.v5 l.state (Table.v5.idsOf a) ag).rows = rowsNamed l.state a) ∧
  (∀ (r : Rule) (st : Start) (v : RowVal) (d : Option Nat) (b : Option Id) (rs : List Item),
    st.payload = .body (.row v d b) →
    r.objects Table.v5.code.rulesBySee st (some rs) = r.says st v rs ∧
    (r.reads st = true → r.objects Table.v5.code.rulesBySee st none = true) ∧
    (r.reads st = false →
      r.objects Table.v5.code.rulesBySee st none =
        r.objects Table.v5.code.rulesBySee st (some rs)) ∧
    (r.actOnly = true → r.reads st = false) ∧
    (r.objects Table.v5.code.rulesBySee st none = true → ∃ rs', r.says st v rs' = true)) ∧
  (∀ (b : BaseRecord) (l : Line) (a : Act) (st : Start),
    nextActAt Table.v5 b l a → st ∈ a.starts → st.kind = .row →
    ((∃ it ∈ l.state.started, ∃ r, it.kind = .rule ∧ it.place = a.place ∧
        isLatest l.state.started it = true ∧ it.payload = .body (.rule r) ∧
        r.objects true st (rowsNamed l.state a) = true) ∨
      (∃ r ∈ (b.at (judgingPoint Table.v5 l.state a).base).globalRules,
        r.objects true st none = true)) →
    judge Table.v5 b l.state a ≠ .taken) ∧
  (∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .refused .rule →
    ∃ st ∈ a.starts, st.kind = .row ∧
      ((∃ r ∈ rulesOf Table.v5 l.state a.place,
          r.objects Table.v5.code.rulesBySee st (rowsNamed l.state a) = true) ∨
        (∃ r ∈ (b.at (judgingPoint Table.v5 l.state a).base).globalRules,
          r.objects Table.v5.code.rulesBySee st none = true))) ∧
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    (rowsNamed l.state a).isSome = true →
    maySee l.state a.sender.who a.place = false →
    (∃ st ∈ a.starts, st.kind = .row ∧
      ∃ r ∈ rulesOf Table.v5 l.state a.place, r.reads st = true) →
    ∃ w, judge Table.v5 b l.state a = .refused w ∧ w ≠ .rule

end Machine.Laws

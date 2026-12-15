import Machine.LawsDefs

namespace Machine.Laws

/-! ## C. Stored code (laws 6, 11 to 15)

The core holds no interpreter (`LawsDefs.lean`, `Interp`). The four statements
of laws 11 and 12 are said of every set of operations; nothing is claimed of
which operations there are, which `LAWS.md` section L leaves open. -/

/-- Laws 11, 12. "Each has a bounded cost in steps and bytes." A run within
its budget ends: where no operation is free, a run that is given a budget has
ended after at most as many operations as the budget has steps, and one more
to find that out. It has a value, or its next operation did not fit, or it has
no instruction. The law says "bounded"; that no operation costs nothing is
what ending needs, and is a hypothesis here. Claimed for every set of
operations. -/
def aRunWithinItsBudgetEnds : Prop :=
  ∀ (σ ν : Type) (ops : Interp.Ops σ ν) (code : List ops.Op) (budget : Interp.Cost)
    (input : σ),
    (∀ op, 1 ≤ (ops.cost op).steps) →
    (Interp.runFor ops code budget (budget.steps + 1) (Interp.start input)).ended = true

/-- Laws 11, 12. "Each has a bounded cost in steps and bytes." However long a
run is let run, what it has spent is within its budget, in steps and in bytes.
Claimed for every set of operations. -/
def aRunCostsNoMoreThanItsBudget : Prop :=
  ∀ (σ ν : Type) (ops : Interp.Ops σ ν) (code : List ops.Op) (budget : Interp.Cost)
    (input : σ) (n : Nat),
    (Interp.runFor ops code budget n (Interp.start input)).spent.within budget = true

/-- Laws 4, 11. "None does I/O." A run gives the same value every time: once
it has ended, letting it run longer changes nothing, so any two runs of the
same code on the same input within the same budget that have ended agree on
the value and on what was spent. That an operation reads nothing but what the
interpreter holds is the type of `Interp.Ops.run`. Claimed for every set of
operations. -/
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
step. Claimed for every two sets of operations. -/
def aLaterEditionRunsOldCodeTheSame : Prop :=
  ∀ (σ ν : Type) (old new : Interp.Ops σ ν) (f : old.Op → new.Op),
    (∀ op, new.run (f op) = old.run op ∧ new.cost (f op) = old.cost op) →
    ∀ (code : List old.Op) (budget : Interp.Cost) (input : σ) (n : Nat),
      Interp.runFor new (code.map f) budget n (Interp.start input) =
        Interp.runFor old code budget n (Interp.start input)

/-- Law 13; removed law 10; K083. "A stored rule can only refuse." On the
machine: storing one more rule in a fresh slot of a place leaves every verdict
as it was or turns it into a refusal in a rule's name; so does giving the base
one more global rule. A rule on a stale write is a setting of the part (law
39, answer 3, K083): the code's default is the first value of that setting, so
storing the part's first one changes the setting and is not said here; a
further one, beside a stored one, only refuses. The new rule is not one the
act names, nor one that an item of the state already hangs on (the prover's
`aStoredRuleCanOnlyRefuse_false`: no lane reaches such a state). Claimed for `Table.v3`. -/
def aStoredRuleCanOnlyRefuse : Prop :=
  (∀ (base : BaseRecord) (s : State) (a : Act) (it : Item) (r : Rule),
    it.kind = .rule → it.payload = .body (.rule r) →
    it.id ∉ s.started.map (·.id) → it.id ∉ s.ended →
    (∀ x ∈ s.started, x.src ≠ some it.id ∧ x.replaces ≠ some it.id ∧
      x.givenFrom ≠ some it.id ∧ x.lentFrom ≠ some it.id) →
    slotItems s.started .rule it.place it.slot = [] →
    (r.isStale = false ∨
      ∃ x ∈ s.started, x.kind = .rule ∧ x.place = it.place ∧ isLatest s.started x = true ∧
        (ruleOf x).any Rule.isStale = true) →
    it.id ∉ a.ends → it.id ∉ a.standsOn →
    (∀ st ∈ a.starts, st.id ≠ it.id ∧ st.replaces ≠ some it.id ∧ st.src ≠ some it.id) →
    judge Table.v3 base { s with started := s.started ++ [it] } a = judge Table.v3 base s a ∨
      judge Table.v3 base { s with started := s.started ++ [it] } a = .refused .rule) ∧
  (∀ (base : BaseRecord) (s : State) (a : Act) (r : Rule),
    judge Table.v3 (base.map (fun p => { p with globalRules := r :: p.globalRules })) s a =
        judge Table.v3 base s a ∨
      judge Table.v3 (base.map (fun p => { p with globalRules := r :: p.globalRules })) s a =
        .refused .rule)

/-- Laws 13, 19, 36, 39. "It judges only ordinary writes into its own part";
"every control that a verdict reads is in the owner state or belongs to one
part". An act that is refused in a rule's name is in a part and starts a row,
and a rule objects to that row which is one of three: a rule that the act's
own part stores and that is still the latest of its slot (a rule lifted by a
later one in its slot refuses nothing); the code's default on a stale write
(law 39), only where the part stores no rule on a stale write of its own; or a
global rule of the base at the point the act is judged at. A rule of another
part refuses nothing here. Claimed for `Table.v3`. -/
def aRuleRefusesOnlyARowOfItsOwnPart : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .refused .rule →
    (∃ n, a.place = .part n) ∧
    ∃ st ∈ a.starts, st.kind = .row ∧
      ((∃ it ∈ s.started, ∃ r, it.kind = .rule ∧ it.place = a.place ∧
          isLatest s.started it = true ∧ it.payload = .body (.rule r) ∧
          r.objects true st (s.rowsFor a.sender.who a.place) = true) ∨
        ((∀ it ∈ s.started, it.kind = .rule → it.place = a.place →
            isLatest s.started it = true → ∀ r, it.payload = .body (.rule r) →
              r.isStale = false) ∧
          (Rule.stale Table.v3.stale).objects true st (s.rowsFor a.sender.who a.place) =
            true) ∨
        (∃ r ∈ (policyFor base s a).globalRules, r.objects true st none = true))

/-- Law 13, as answer 13 left it. "A rule reads its part only through what the
act's sender may see: an act on which it reads outside that is refused, and on
every other act it runs for every sender. A rule that looks only at the act
runs for every sender." Said of the machine: `Table.v3` runs its rules by what
the sender may see; what the judge gives the refusers of the part's rows is
the part's rows where the sender may see the part, and nothing where she may
not; and for a row and a rule, run as `Table.v3` runs it: a sender who is
given the rows gets what the rule says of them; a sender who is given none is
refused if the rule reads the part on this row; if it does not, the rule gives
her what it gives a sender who sees; and a rule that looks only at the act
reads the part on no row; and a sender given no rows is refused only on a row
that the rule refuses for some rows of the part (break 7a: "reads" is what the
rule really reads). Last, on the judge: an act that starts a row to which a
latest rule of its part, or a global rule, objects is not taken (break 7b);
and an act refused in a rule's name has a row to which a rule of its part or a
global rule objects as `Table.v3` runs it, on what the sender may see (neon's
second break, `badJudgeCall4`: a judge that runs rules as call 4 did). So
what a rule tells a sender who may not see is a function of the rule and of
her act, never of the rows. -/
def aRuleReadsItsPartThroughWhatTheSenderMaySee : Prop :=
  Table.v3.code.rulesBySee = true ∧
  (∀ (s : State) (a : Act) (ag : List (AgentId × Nat)),
    (viewOf Table.v3 s a ag).rows =
      if maySee s a.sender.who a.place then
        some (s.started.filter (fun it => it.kind == .row && it.place == a.place))
      else none) ∧
  (∀ (r : Rule) (st : Start) (v : RowVal) (d : Option Nat) (b : Option Id) (rs : List Item),
    st.payload = .body (.row v d b) →
    r.objects Table.v3.code.rulesBySee st (some rs) = r.says st v rs ∧
    (r.reads st = true → r.objects Table.v3.code.rulesBySee st none = true) ∧
    (r.reads st = false →
      r.objects Table.v3.code.rulesBySee st none =
        r.objects Table.v3.code.rulesBySee st (some rs)) ∧
    (r.actOnly = true → r.reads st = false) ∧
    (r.objects Table.v3.code.rulesBySee st none = true → ∃ rs', r.says st v rs' = true)) ∧
  (∀ (base : BaseRecord) (s : State) (a : Act) (st : Start), st ∈ a.starts → st.kind = .row →
    ((∃ it ∈ s.started, ∃ r, it.kind = .rule ∧ it.place = a.place ∧
        isLatest s.started it = true ∧ it.payload = .body (.rule r) ∧
        r.objects true st (s.rowsFor a.sender.who a.place) = true) ∨
      (∃ r ∈ (policyFor base s a).globalRules, r.objects true st none = true)) →
    judge Table.v3 base s a ≠ .taken) ∧
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .refused .rule →
    ∃ st ∈ a.starts, st.kind = .row ∧
      ((∃ r ∈ rulesOf Table.v3 s a.place,
          r.objects Table.v3.code.rulesBySee st (s.rowsFor a.sender.who a.place) = true) ∨
        (∃ r ∈ (policyFor base s a).globalRules,
          r.objects Table.v3.code.rulesBySee st none = true))

end Machine.Laws

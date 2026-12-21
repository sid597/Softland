import Machine.LawsDefs

/-!
# Rule 9: a lend between two agents of one person

The page (`proposal/LANES-UNDER-LANES.md`, rule 9): "A lend between two agents
of one person is not a passing on." Today's core lends to an agent without a
right to give only when the sender is that agent's person (`startBacked`,
laws 24 and 60). An agent's sub-agent task needs a lend from the agent, so
the rule changes the core. `Machine/` is not changed: the rule is written
here, as one more way a start is backed (`agentLend`), and the judge that has
it (`judge9`) is today's `judge` with `Backed` read through it (`Backed9`).
Every other check is today's.

The model's reading of the rule, flagged in `A-report.md`:

- The lender and the holder are agents whose ids name one person (rule 9's
  hash, `AgentId.person`).
- The lend is from a right whose chain of lends has that person at its root
  (`rootHolder`). So the rule lets neither agent hold more than their person
  does (theorem 12). A right that came to the agent from another person's
  give is passed on only as today: with the right to give.
- Everything else a lend asks today is asked: it hangs on its source, the
  right is within the source's right now, and the chain stays under law 44's
  maximum.
- Only a lend of a right on a part. The lends of a hand and of a right to
  make lanes in the base (laws 22, 55) are not touched.

`judge9_eq`: on an act with no such lend, `judge9` is today's `judge`. It is
what keeps theorem 1.
-/

namespace Lanes

open Machine

/-- The sender and the holder of a start are agents of one person. -/
def sameAgents (a : Act) (st : Start) : Bool :=
  match a.sender.who, st.holder with
  | .agent m, .agent n => m.person == n.person
  | _, _ => false

/-- Rule 9: a lend from an agent to another agent of the same person, from a
right rooted at that person, needs no right to give. The rest is today's
`.lend` check (`startBacked`): the start hangs on a source the sender stands
on, the right is within that source's right now, nothing is lent from what
everyone holds, and the chain is under the maximum. -/
def agentLend (t : Table) (a : Act) (started : List Item) (si : SignIns) (st : Start) : Bool :=
  let mine := stood a started
  let srcItem := st.src.bind (fun i => mine.find? (fun it => it.id == i))
  let srcRight := srcItem.bind (fun it => rightNow started it a.place)
  st.kind == .lent && sameAgents a st &&
  st.hangs && st.src.isSome && st.slot.isNone && st.replaces.isNone &&
  (match st.payload, srcItem, srcRight with
   | .body (.right r), some it, some s =>
     it.holder != .everyone && r.within s &&
       (match lendMax t.maxChain si.maxLends with
        | some n => chainLength started it.id + 1 ≤ n
        | none => true) &&
       (match a.sender.who with
        | .agent m => rootHolder started (started.length + 1) it.id == some (.person m.person)
        | _ => false)
   | _, _, _ => false)

/-- The act has no lend between two agents of one person. -/
def noAgentLend (a : Act) : Bool :=
  a.starts.all (fun st => !(st.kind == .lent && sameAgents a st))

/-- Today's `Backed`, with rule 9's lend as one more way a start is backed. -/
def Backed9 (a : Act) (started : List Item) (sent : List Sent) (ended : List Id) (now : Stamp)
    (si : SignIns) (t : Table) (outside : List Id := []) (roots : List (Id × Nat) := [])
    (ln : LineOf := .notSaid) : Bool :=
  placed t a started &&
  a.sender.who != .everyone &&
  (a.sender.who != .system ||
    (a.ends.isEmpty && a.standsOn.isEmpty &&
      a.starts.all (fun st => (t.entry st.kind).startedBy == .door))) &&
  ((t.causes && a.sender.who.isReaction) ||
    (if a.sender.deploy then
       si.deployOpen &&
         ((si.firstOwner.isNone && firstKey a started ended) ||
           si.firstOwner == some a.sender.who)
     else si.ways.contains a.sender.verifier)) &&
  (!mustSign t a started ln || signed a si) &&
  (!(t.signFixed && onKeys a started) || signed a si || firstKey a started ended) &&
  (!t.causes || caused t a started) &&
  (!a.starts.any (·.kind == .voice) || (a.starts.length == 1 && a.ends.isEmpty)) &&
  a.starts.all (fun st => startBacked t a started sent ended now si st outside roots ln ||
    agentLend t a started si st) &&
  a.ends.all (endBacked t a started sent ended now)

/-- Today's `judge`, reading `Backed9`. -/
def judge9 (t : Table) (base : BaseRecord) (s : State) (a₀ : Act) : Verdict :=
  let a := t.idsOf a₀
  let now := judgingPoint t s a
  let pol := (base.at now.base).atDeploy s
  let si := (base.at (if t.signInAtJudging then now.base else a.stamp.base)).toSignIns.atDeploy s
  let roots := if t.lanesAreMade then draftPairs pol s a else []
  let outside := roots.map (·.1)
  let voiced := tBacked t a s.started s.sent now
  if !liveWith t.staleInLive a s.started s.ended outside || (!voiced && !namesHers s a outside) ||
      !a.standsOn.all (fun i => (find s.started i).all (fun it =>
        it.kind != .voice || it.holder == a.sender.who ||
          (match it.payload with
           | .names c _ => c == contentOf a
           | _ => false))) ||
      (t.hiddenIsMissing && !voiced &&
        !a.ends.all (fun e => (find s.started e).all (namesSee s a))) then
    .refused .live
  else if !Backed9 a s.started s.sent s.ended now si t outside roots s.line then
    .refused (if placed t a s.started then .backed else .code)
  else
    match refuser a (viewOf t s a pol.agents) (openFor t s) pol (levelAt t s now a) t.code with
    | some w => .refused w
    | none => .taken

/-! ## On an act with no such lend, it is today's judge -/

theorem all_or_false {α : Type} (l : List α) (f g : α → Bool) (h : ∀ x ∈ l, g x = false) :
    l.all (fun x => f x || g x) = l.all f := by
  induction l with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.all_cons, h x (List.Mem.head _), Bool.or_false,
      ih (fun y hy => h y (List.Mem.tail _ hy))]

theorem agentLend_none (t : Table) (a : Act) (started : List Item) (si : SignIns) (st : Start)
    (h : noAgentLend a = true) (hst : st ∈ a.starts) : agentLend t a started si st = false := by
  simp only [noAgentLend, List.all_eq_true] at h
  have hx := h st hst
  have hk : (st.kind == .lent && sameAgents a st) = false := by
    cases hc : (st.kind == .lent && sameAgents a st) <;> simp_all
  simp only [agentLend, hk, Bool.false_and]

theorem Backed9_eq (a : Act) (started : List Item) (sent : List Sent) (ended : List Id)
    (now : Stamp) (si : SignIns) (t : Table) (outside : List Id) (roots : List (Id × Nat))
    (ln : LineOf) (h : noAgentLend a = true) :
    Backed9 a started sent ended now si t outside roots ln =
      Backed a started sent ended now si t outside roots ln := by
  unfold Backed9 Backed
  rw [all_or_false _ _ _ (fun st hst => agentLend_none t a started si st h hst)]

theorem madeStarts_all (x : ActId) (p : Start → Bool) (hp : ∀ (st : Start) (i : Id), p { st with id := i } = p st) :
    ∀ (i : Nat) (sts : List Start), (madeStarts x i sts).all p = sts.all p
  | _, [] => rfl
  | i, st :: rest => by
    simp only [madeStarts, List.all_cons, hp, madeStarts_all x p hp (i + 1) rest]

theorem noAgentLend_idsOf (t : Table) (a : Act) : noAgentLend (t.idsOf a) = noAgentLend a := by
  unfold Table.idsOf
  split
  · exact madeStarts_all a.id _ (fun st i => rfl) 0 a.starts
  · rfl

theorem judge9_eq (t : Table) (base : BaseRecord) (s : State) (a : Act) (h : noAgentLend a = true) :
    judge9 t base s a = judge t base s a := by
  have h' : noAgentLend (t.idsOf a) = true := by rw [noAgentLend_idsOf]; exact h
  have hB := fun started sent ended now si outside roots ln =>
    Backed9_eq (t.idsOf a) started sent ended now si t outside roots ln h'
  simp only [judge9, judge, hB]
  rfl

end Lanes

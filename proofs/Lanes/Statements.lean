import Lanes.Flat

/-!
# Theorems 2 to 11: the statements (A1)

Each theorem of brief A, stated on the model of `Lanes/Model.lean`. The proofs
are `sorry` until part A2; none is proved here. Every assumption on the
machine is a hypothesis of the theorem that needs it, by its name on the page
(`M1`, `M2`); `target/scratch/lane-tree/A-assumptions.md` lists them with
the theorems that use them.

A statement "at the record" speaks of one step of stage 2: a lane as it
stands (`ll`) and one record of its log (`r`), with whatever the record says
it read. A statement "in the machine" speaks of every trace of the machine
from its first state (`Sys.init`), in any interleaving: the reads of stage 1
are separate events, any lane may move between any two of them, an act may
land twice, and any act may land before any other.
-/

namespace Lanes

open Machine

/-! ## Theorem 2: no loop -/

/-- **Theorem 2.** "Parents always have a lower level, in every reachable state,
under every interleaving." Every parent a lane lists is made, and its level is
lower. Needs M1: a making act's reading of a parent is what was kept there. -/
theorem thm2_parents_are_lower (t : Table) (evs : List Ev)
    (hM1 : Along M1 t Sys.init evs) :
    ∀ L p : LaneId, p ∈ ((Sys.run t Sys.init evs).lanes L).facts.parents →
      ((Sys.run t Sys.init evs).lanes p).facts.made = true ∧
      ((Sys.run t Sys.init evs).lanes p).facts.level <
        ((Sys.run t Sys.init evs).lanes L).facts.level := by
  sorry

/-- **Theorem 2, no loop.** No lane is its own ancestor. Needs M1. -/
theorem thm2_no_loop (t : Table) (evs : List Ev)
    (hM1 : Along M1 t Sys.init evs) :
    ∀ L : LaneId, ¬ ParentPath (Sys.run t Sys.init evs) L L := by
  sorry

/-- **Theorem 2, levels never change.** Once made, a lane keeps its level. Holds
of the judge with no assumption. -/
theorem thm2_level_is_kept (t : Table) (ll : LLine) (r : LRecord)
    (hmade : ll.facts.made = true) :
    (ll.step t r).facts.made = true ∧ (ll.step t r).facts.level = ll.facts.level := by
  sorry

/-! ## Theorem 3: a lane is a function of its own log -/

/-- **Theorem 3.** In every trace, what stage 2 has made of a lane is the judge
run over the part of its log it has judged. No condition on the order between
lanes, and no assumption on the machine. -/
theorem thm3_lane_is_its_log (t : Table) (evs : List Ev) (L : LaneId) :
    (Sys.run t Sys.init evs).lanes L =
      (LLine.empty L).run t (((Sys.run t Sys.init evs).log L).take
        ((Sys.run t Sys.init evs).done L)) := by
  sorry

/-- **Theorem 3, two interleavings.** "Any two interleavings with the same log
for each lane give the same records." For one lane it is enough that its own
log, and how far stage 2 has judged it, are the same. -/
theorem thm3_same_log_same_lane (t : Table) (evs₁ evs₂ : List Ev) (L : LaneId)
    (hlog : (Sys.run t Sys.init evs₁).log L = (Sys.run t Sys.init evs₂).log L)
    (hdone : (Sys.run t Sys.init evs₁).done L = (Sys.run t Sys.init evs₂).done L) :
    (Sys.run t Sys.init evs₁).lanes L = (Sys.run t Sys.init evs₂).lanes L := by
  rw [thm3_lane_is_its_log t evs₁ L, thm3_lane_is_its_log t evs₂ L, hlog, hdone]

/-! ## Theorem 4: a cut holds -/

/-- **Theorem 4, at the record.** "An act whose reading of a parent was taken
after a cut was kept there is not accepted on what was cut." The cut is the
end of `x` in the ancestor `P`, kept when `P`'s stage 2 had judged `n`
records of its log `logP`. Every reading of `P` the record holds was taken at
`P`'s position `n` or later and is what was kept there then (M1, for these
reads), and `x` lives at `P` alone. Then the record is not accepted on `x`,
nor on anything that hangs on `x`. Claimed for `Table.v5`, where an item's id
is made from its act's (law 54), so an ended id is never read standing
again. -/
theorem thm4_cut_holds (ll : LLine) (r : LRecord) (P : LaneId)
    (logP : List LRecord) (x : Id) (n : Nat)
    (hcut : x ∈ ((LLine.empty P).run Table.v5 (logP.take n)).line.state.ended)
    (hread : ∀ e ∈ r.reading.ancestors, e.lane = P →
      n ≤ e.pos ∧ e = ((LLine.empty P).run Table.v5 (logP.take e.pos)).view)
    (hxP : ∀ e ∈ r.reading.ancestors, e.lane ≠ P → ∀ g ∈ e.grants, g.id ≠ x)
    (hxL : find ll.line.state.started x = none) :
    ¬ ll.acceptedOn Table.v5 r x := by
  sorry

/-- **Theorem 4, in the machine.** "As a corollary under M1 and M2: no act that
arrives after the cut is." The cut is kept at `P` by the end of `pre`; the
arrival `k` comes after it, in `post`. Every record of arrival `k` that stage
2 judges is not accepted on `x`. `x` lives at `P` alone: no other lane ever
starts an item under its id. Claimed for `Table.v5`. -/
theorem thm4_no_act_arriving_after_a_cut (pre post : List Ev) (P : LaneId) (x : Id)
    (hM1 : Along M1 Table.v5 Sys.init (pre ++ post)) (hM2 : Along M2 Table.v5 Sys.init (pre ++ post))
    (hcut : x ∈ ((Sys.run Table.v5 Sys.init pre).lanes P).line.state.ended)
    (hxP : ∀ (evs : List Ev) (Q : LaneId), Q ≠ P →
      find ((Sys.run Table.v5 Sys.init evs).lanes Q).line.state.started x = none)
    (k : Nat) (j : Job)
    (hnew : (Sys.run Table.v5 Sys.init pre).jobOf k = none)
    (harr : (Sys.run Table.v5 Sys.init (pre ++ post)).jobOf k = some j)
    (hL : j.lane ≠ P) :
    ∀ (i : Nat) (r : LRecord), i < (Sys.run Table.v5 Sys.init (pre ++ post)).done j.lane →
      ((Sys.run Table.v5 Sys.init (pre ++ post)).log j.lane)[i]? = some r → r.job = k →
      ¬ ((LLine.empty j.lane).run Table.v5
          (((Sys.run Table.v5 Sys.init (pre ++ post)).log j.lane).take i)).acceptedOn Table.v5 r x := by
  sorry

/-! ## Theorem 5: rights only narrow -/

/-- **Theorem 5, what is held beneath.** "Nothing held beneath exceeds what its
giver held." A taken act that gives or lends, from a `[:beneath]` permission
read at an ancestor in force, gives no more than that permission as read.
Claimed for `Table.v5`, today's table; no assumption on the machine. -/
theorem thm5_nothing_beneath_exceeds_its_giver (ll : LLine) (r : LRecord) (n : Nat)
    (hplace : r.coreAct.place = .part n)
    (htaken : ll.answer Table.v5 r = .core (.judged .taken)) :
    ∀ e ∈ (ll.inForce r).getD [], ∀ g ∈ e.grants,
      find ll.line.state.started g.id = none →
      ∀ st ∈ r.coreAct.starts, (st.kind = .given ∨ st.kind = .lent) → st.src = some g.id →
      ∀ rs : Right, st.payload = .body (.right rs) →
        rs.within { covers := .part n, see := g.see, write := g.write, give := g.give } = true := by
  sorry

/-- **Theorem 5, what is lent beneath.** "Nothing lent beneath can end what it
was lent from." A taken act ends no permission of an ancestor. -/
theorem thm5_nothing_beneath_ends_above (t : Table) (ll : LLine) (r : LRecord)
    (htaken : ll.answer t r = .core (.judged .taken)) :
    ∀ x ∈ r.coreAct.ends, ∀ g ∈ ll.grantsFor r, g.id ≠ x := by
  sorry

/-- **Theorem 5, in the machine.** Judging in one lane changes no other lane. -/
theorem thm5_judging_leaves_other_lanes (t : Table) (σ : Sys) (L P : LaneId) (h : P ≠ L) :
    (σ.exec t (.judge L)).lanes P = σ.lanes P := by
  sorry

/-! ## Theorem 6: limits from every ancestor, a grant from any one -/

/-- **Theorem 6, the cap.** "The cap in force is never above any ancestor's cap
as read." For every ancestor in force, at every point of the base record the
core is given, and whatever the lane's own limit. -/
theorem thm6_cap_is_never_above_an_ancestors (ll : LLine) (r : LRecord) (es : List AncReading)
    (hes : ll.inForce r = some es) :
    ∀ e ∈ es, ∀ c, e.cap = some c → ∀ (k : Nat) (lim : Option Nat),
      ∃ m, limitInForce lim ((ll.baseFor r).at k).cap = some m ∧ m ≤ c := by
  sorry

/-- **Theorem 6, a grant from any one.** Every `[:beneath]` permission read at
any ancestor in force is given to the core for an act on a part. -/
theorem thm6_a_grant_from_any_one (ll : LLine) (r : LRecord) (es : List AncReading) (n : Nat)
    (hes : ll.inForce r = some es) (hplace : r.coreAct.place = .part n) :
    ∀ e ∈ es, ∀ g ∈ e.grants, g.toItem n ∈ ll.grantsFor r := by
  sorry

/-- **Theorem 6, a closed ancestor** (rule 5, call d). An ancestor in force that
was read closed refuses the act. A leave has no ancestor in force. -/
theorem thm6_a_closed_ancestor_refuses (t : Table) (ll : LLine) (r : LRecord)
    (es : List AncReading) (hes : ll.inForce r = some es)
    (hclosed : ∃ e ∈ es, e.closed = true) :
    ll.answer t r ≠ .core (.judged .taken) := by
  sorry

/-! ## Theorem 7: leaving is safe -/

/-- The same lane with one parent removed. -/
def LLine.withoutParent (ll : LLine) (p : LaneId) : LLine :=
  { ll with facts := { ll.facts with parents := ll.facts.parents.erase p } }

/-- The same reading, with the ancestor `P` read as having dropped `c`. -/
def Reading.withDrop (rd : Reading) (P c : LaneId) : Reading :=
  { rd with ancestors := rd.ancestors.map (fun e =>
      if e.lane = P then { e with dropped := c :: e.dropped } else e) }

/-- **Theorem 7, removing a parent raises no right.** With the parent removed,
the permissions read beneath and the rights to make lanes the core is given
are among those it had. (Limits and a closed parent are lifted: call e.) The
reading with the parent has to be whole. -/
theorem thm7_leaving_raises_no_right (ll : LLine) (r : LRecord) (p : LaneId)
    (hwhole : (ll.inForce r).isSome = true) :
    (∀ g ∈ (ll.withoutParent p).grantsFor r, g ∈ ll.grantsFor r) ∧
    (∀ (k : Nat) (m : MakerRight),
      m ∈ (((ll.withoutParent p).baseFor r).at k).makers → m ∈ ((ll.baseFor r).at k).makers) := by
  sorry

/-- **Theorem 7, being dropped raises no right.** An ancestor read as having
dropped a child gives no right that it did not give before. -/
theorem thm7_being_dropped_raises_no_right (ll : LLine) (r : LRecord) (P c : LaneId)
    (hwhole : (ll.inForce r).isSome = true) :
    (∀ g ∈ ll.grantsFor { r with reading := r.reading.withDrop P c }, g ∈ ll.grantsFor r) ∧
    (∀ (k : Nat) (m : MakerRight),
      m ∈ ((ll.baseFor { r with reading := r.reading.withDrop P c }).at k).makers →
        m ∈ ((ll.baseFor r).at k).makers) := by
  sorry

/-- **Theorem 7, no past answer changes.** A step only adds to the lane's
record (law 1); with `thm5_judging_leaves_other_lanes`, no other lane's
record moves either. -/
theorem thm7_no_past_answer_changes (t : Table) (ll : LLine) (r : LRecord) :
    ∃ ext, (ll.step t r).line.record = ll.line.record ++ ext := by
  sorry

/-- **Theorem 7, leaving asks no parent.** "A lane can always remove a parent by
its own fixed path, whatever state that parent is in": what the lane says to
a leave, and what it does with it, read nothing the record holds of any
ancestor. -/
theorem thm7_leaving_asks_no_parent (t : Table) (ll : LLine) (r : LRecord) (p : LaneId)
    (hop : r.op = .leave p) (anc : List AncReading) :
    ll.answer t { r with reading := { r.reading with ancestors := anc } } = ll.answer t r ∧
    ll.step t { r with reading := { r.reading with ancestors := anc } } = ll.step t r := by
  sorry

/-! ## Theorem 8: the epoch -/

/-- **Theorem 8, at the record.** "No act is accepted on a reading taken under
an older list of parents." A record whose epoch is not the lane's is not
taken, and the lane's state and facts do not move. -/
theorem thm8_an_old_epoch_takes_nothing (t : Table) (ll : LLine) (r : LRecord)
    (hepoch : r.reading.epoch ≠ ll.facts.epoch) :
    ll.answer t r ≠ .core (.judged .taken) ∧
    (ll.step t r).line.state = ll.line.state ∧ (ll.step t r).facts = ll.facts := by
  sorry

/-- **Theorem 8, the epoch counts every change.** In a made lane, a step that
leaves the epoch where it was leaves the parents where they were, and the
epoch never goes back. With M1 (stage 1 reads the lane's kept epoch when it
begins) and `thm8_an_old_epoch_takes_nothing`, an act that is taken was read
under the parents the lane has when it is judged. -/
theorem thm8_the_epoch_counts_every_change (t : Table) (ll : LLine) (r : LRecord)
    (hmade : ll.facts.made = true) :
    ll.facts.epoch ≤ (ll.step t r).facts.epoch ∧
    ((ll.step t r).facts.epoch = ll.facts.epoch → (ll.step t r).facts.parents = ll.facts.parents) := by
  sorry

/-! ## Theorem 9: an agent names one person -/

/-- **Theorem 9.** "An agent names one person, and no stamp can make it count
for another." Whatever the stamps say: the sender of an agent's act is the
agent made from the stamp's person and pick; whose agent each agent is, as
the core is given it, is the person in its id; and a judged act of agent `n`
is counted to `n`'s person. -/
theorem thm9_an_agent_names_one_person (t : Table) (ll : LLine) (r : LRecord) :
    (∀ n, r.coreAct.sender.who = .agent n →
      n = ⟨r.stamps.signedIn.person, r.stamps.signedIn.pick.getD 0⟩) ∧
    (∀ (k : Nat) (m : AgentId) (q : Nat), (m, q) ∈ ((ll.baseFor r).at k).agents → q = m.person) ∧
    (∀ j : Judged, (ll.step t r).line.record = ll.line.record ++ [j] →
      ∀ n, j.act.sender.who = .agent n → j.root = .person n.person) := by
  sorry

/-! ## Theorem 10: the door does not matter -/

/-- **Theorem 10.** "A record depends on the order of landing only." Send every
act through whichever door: the logs, and what stage 2 makes of them, are the
same. With theorem 3, a lane is a function of the order its records land
in. No assumption on the machine. -/
theorem thm10_the_door_does_not_matter (t : Table) (evs : List Ev) (f : Nat → Door) :
    (Sys.run t Sys.init (evs.map (Ev.viaDoor f))).log = (Sys.run t Sys.init evs).log ∧
    (Sys.run t Sys.init (evs.map (Ev.viaDoor f))).done = (Sys.run t Sys.init evs).done ∧
    (Sys.run t Sys.init (evs.map (Ev.viaDoor f))).lanes = (Sys.run t Sys.init evs).lanes := by
  sorry

/-! ## Theorem 11: the maker's standing -/

/-- **Theorem 11.** "The maker's standing ends with its right in the parent." In
a lane made under parents, an agent's standing as the maker of a draft
(`draftStanding`, today's draft standing in the general case, rule 8) is
read from the rights to make lanes read at those parents on this act. Once
the right `m` is ended at the parent `P`, kept when `P` had judged `n`
records, a record whose readings of `P` were taken at `n` or later and are
what was kept there (M1, for these reads) does not stand on `m`. Claimed for
`Table.v5`, as theorem 4. -/
theorem thm11_the_makers_standing_ends_with_its_right (ll : LLine) (r : LRecord)
    (P : LaneId) (logP : List LRecord) (m : Id) (n : Nat)
    (hmadeOn : ll.madeOnFor r ≠ [])
    (hcut : m ∈ ((LLine.empty P).run Table.v5 (logP.take n)).line.state.ended)
    (hread : ∀ e ∈ r.reading.ancestors, e.lane = P →
      n ≤ e.pos ∧ e = ((LLine.empty P).run Table.v5 (logP.take e.pos)).view)
    (hmP : ∀ e ∈ r.reading.ancestors, e.lane ≠ P → ∀ x ∈ e.makers, x.1 ≠ m) :
    ∀ (k : Nat) (s : State) (a : Act), m ∉ draftStanding (((ll.baseFor r).at k).atDeploy s) s a := by
  sorry

end Lanes

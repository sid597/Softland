import Lanes.Flat

/-!
# Theorems 2 to 12 and rule 1's maker check: the statements (A1)

Each theorem of brief A, stated on the model of `Lanes/Model.lean`. The proofs
are `sorry` until part A2; none is proved here, but `thm3_same_log_same_lane`,
which is the first statement of theorem 3 rewritten. Every assumption on the
machine is a hypothesis of the theorem that needs it, by its name on the page
(`M1`, `M2`); `target/scratch/lane-tree/A-assumptions.md` lists them, and
every other hypothesis, with the theorems that use them.

Restated after the two checks (`S-check-read.md`, `S-check-break.md`);
`A-report.md` says which finding each change answers.

A statement "at the record" speaks of one step of stage 2: a lane as it
stands (`ll`) and one record of its log (`r`), with whatever the record says
it read. A statement "in the machine" speaks of every trace of the machine
from its first state (`Sys.init`), in any interleaving: the reads of stage 1
are separate events, any lane may move between any two of them, an act may
land twice, and any act may land before any other.
-/

namespace Lanes

open Machine

/-! ## Rule 1: the maker's check -/

/-- **Rule 1.** "A lane names its parents in its making act, and its maker
holds a right to make lanes in each of them. It is one act." A record with
the make op that is taken in a lane not made yet is the act that makes the
lane; it names each parent once; for each it names a right to make lanes that
its sender holds there, as read at that parent, which is made. The lane is
then made with those parents, on those parents and on rights read there, at
the level rule 2 gives. That nothing is written in a parent is
`thm5_judging_leaves_other_lanes`. -/
theorem rule1_the_maker_holds_a_right_in_each_parent (t : Table) (ll : LLine) (r : LRecord)
    (ps : List LaneId) (hop : r.op = .make ps) (hunmade : ll.facts.made = false)
    (htaken : ll.answer t r = .core (.judged .taken)) :
    r.startsLane = true ∧ ps.Nodup ∧
    (∀ p ∈ ps, ∃ e, r.entry p = some e ∧ e.made = true ∧
      ∃ it ∈ e.items, it.id ∈ r.coreAct.standsOn ∧ it.heldBy r.coreAct.sender.who = true ∧
        makesLanes it = true) ∧
    (ll.step t r).facts.made = true ∧ (ll.step t r).facts.parents = ps ∧
    (ll.step t r).facts.madeOn = ps ∧
    (ll.step t r).facts.level = levelOf r.reading.ancestors ps ∧
    (∀ i ∈ (ll.step t r).facts.madeWith, ∃ p ∈ ps, ∃ e, r.entry p = some e ∧
      ∃ it ∈ e.items, it.id = i ∧ makesLanes it = true) := by
  sorry

/-- **Rule 1, no other act.** An act that starts a lane's "open" without the
make op, or the make op on an act that starts none, is refused. -/
theorem rule1_only_the_making_act_names_parents (t : Table) (ll : LLine) (r : LRecord)
    (h : r.startsLane ≠ r.op.isMake) :
    ll.answer t r ≠ .core (.judged .taken) := by
  sorry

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
of the judge with no assumption on the machine. -/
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

/-- **Theorem 4, at the record** (rule 6). "An act whose reading of a parent
was taken after a cut was kept there is not accepted on what was cut." The cut:
`x` stands at the ancestor `P` at no position of its log `logP` from `n` on
(ended, or fallen with what it was lent from, or replaced). Every reading of
`P` the record holds was taken at `P`'s position `n` or later and is what was
kept there then (M1, for these reads), and `x` lives at `P` alone. Then an act
whose standing reads `x`, by naming it or by naming what hangs on it, is not
taken. Claimed for `Table.v5`. -/
theorem thm4_cut_holds (ll : LLine) (r : LRecord) (P : LaneId)
    (logP : List LRecord) (x : Id) (n : Nat)
    (hcut : ∀ m, n ≤ m →
      stands ((LLine.empty P).run Table.v5 (logP.take m)).line.state.started
        ((LLine.empty P).run Table.v5 (logP.take m)).line.state.ended x = false)
    (hread : ∀ e ∈ r.reading.ancestors, e.lane = P →
      n ≤ e.pos ∧ e = ((LLine.empty P).run Table.v5 (logP.take e.pos)).viewFor r.act.standsOn)
    (hxP : ∀ e ∈ r.reading.ancestors, e.lane ≠ P → ∀ it ∈ e.items, it.id ≠ x)
    (hxL : find ll.line.state.started x = none) :
    x ∈ standingOf (ll.judgingState r) r.coreAct → ll.answer Table.v5 r ≠ .core (.judged .taken) := by
  sorry

/-- **Theorem 4, in the machine.** "As a corollary under M1 and M2: no act that
arrives after the cut is." `x` stands at `P` at no moment of the trace after
`pre`; it is an item of `P` (its act's id names `P`); the arrival `k` comes
after `pre`. Every record of arrival `k` that stage 2 judges, in a lane other
than `P`, is not taken if its standing reads `x`. Claimed for `Table.v5`. -/
theorem thm4_no_act_arriving_after_a_cut (pre post : List Ev) (P : LaneId) (x : Id)
    (hM1 : Along M1 Table.v5 Sys.init (pre ++ post)) (hM2 : Along M2 Table.v5 Sys.init (pre ++ post))
    (hcut : ∀ i ≤ post.length,
      stands ((Sys.run Table.v5 Sys.init (pre ++ post.take i)).lanes P).line.state.started
        ((Sys.run Table.v5 Sys.init (pre ++ post.take i)).lanes P).line.state.ended x = false)
    (hxP : x.act.lane? = some P)
    (k : Nat) (j : Job)
    (hnew : (Sys.run Table.v5 Sys.init pre).jobOf k = none)
    (harr : (Sys.run Table.v5 Sys.init (pre ++ post)).jobOf k = some j)
    (hL : j.lane ≠ P) :
    ∀ (i : Nat) (r : LRecord), i < (Sys.run Table.v5 Sys.init (pre ++ post)).done j.lane →
      ((Sys.run Table.v5 Sys.init (pre ++ post)).log j.lane)[i]? = some r → r.job = k →
      x ∈ standingOf (((LLine.empty j.lane).run Table.v5
          (((Sys.run Table.v5 Sys.init (pre ++ post)).log j.lane).take i)).judgingState r) r.coreAct →
      ((LLine.empty j.lane).run Table.v5
          (((Sys.run Table.v5 Sys.init (pre ++ post)).log j.lane).take i)).answer Table.v5 r ≠
        .core (.judged .taken) := by
  sorry

/-! ## Theorem 5: rights only narrow -/

/-- **Theorem 5, what is held beneath.** "Nothing held beneath exceeds what its
giver held." A taken act that gives or lends from an item read at an ancestor
gives no more than that item's right, as the act was judged. Claimed for
`Table.v5`, today's table; no assumption on the machine. -/
theorem thm5_nothing_beneath_exceeds_its_giver (ll : LLine) (r : LRecord)
    (htaken : ll.answer Table.v5 r = .core (.judged .taken)) :
    ∀ it ∈ ll.injected r, ∀ st ∈ r.coreAct.starts, (st.kind = .given ∨ st.kind = .lent) →
      st.src = some it.id → ∀ rs : Right, st.payload = .body (.right rs) →
        ∃ q, rightNow (ll.judgingState r).started it r.coreAct.place = some q ∧
          rs.within q = true := by
  sorry

/-- **Theorem 5, a lend is not given onward** (laws 25, 26). A permission read
at an ancestor that is lent there, and so hangs, is not given from beneath. -/
theorem thm5_a_lend_beneath_is_not_given_onward (ll : LLine) (r : LRecord)
    (htaken : ll.answer Table.v5 r = .core (.judged .taken)) :
    ∀ it ∈ ll.injected r, it.hangs = true →
      ∀ st ∈ r.coreAct.starts, st.kind = .given → st.src ≠ some it.id := by
  sorry

/-- **Theorem 5, what is lent beneath.** "Nothing lent beneath can end what it
was lent from." A taken act ends nothing read at an ancestor. -/
theorem thm5_nothing_beneath_ends_above (t : Table) (ll : LLine) (r : LRecord)
    (htaken : ll.answer t r = .core (.judged .taken)) :
    ∀ x ∈ r.coreAct.ends, x ∉ r.readIds := by
  sorry

/-- **Theorem 5, in the machine.** Judging in one lane changes no other lane. -/
theorem thm5_judging_leaves_other_lanes (t : Table) (σ : Sys) (L P : LaneId) (h : P ≠ L) :
    (σ.exec t (.judge L)).lanes P = σ.lanes P := by
  sorry

/-! ## Theorem 6: limits from every ancestor, a grant from any one -/

/-- **Theorem 6, the cap.** "The cap in force is never above any ancestor's cap
as read." For every ancestor in force, a parent that dropped the lane on the
way among them, at every point of the base record the core is given, and
whatever the lane's own limit. -/
theorem thm6_cap_is_never_above_an_ancestors (ll : LLine) (r : LRecord)
    (es : List (AncReading × Bool)) (hes : ll.inForce r = some es) :
    ∀ e ∈ es, ∀ c, e.1.cap = some c → ∀ (k : Nat) (lim : Option Nat),
      ∃ m, limitInForce lim ((ll.baseFor r).at k).cap = some m ∧ m ≤ c := by
  sorry

/-- **Theorem 6, a grant from any one.** Every `[:beneath]` permission read at
any ancestor that gives (reached on a path no parent has dropped) is given to
the core, as the same permission on the act's part. -/
theorem thm6_a_grant_from_any_one (ll : LLine) (r : LRecord) (es : List (AncReading × Bool))
    (n : Nat) (hes : ll.inForce r = some es) (hplace : r.coreAct.place = .part n)
    (hn : isReserved n = false) (hop : r.op.isMake = false) :
    ∀ e ∈ es, e.2 = true → ∀ it ∈ e.1.items, (it.kind = .given ∨ it.kind = .lent) →
      ∀ q : Right, it.payload = .body (.right q) → q.part = beneathPart →
        { it with payload := .body (.right (onPart q n)), place := .fixed } ∈ ll.injected r := by
  sorry

/-- **Theorem 6, a closed ancestor** (rule 5, call d). An act that does not
only take away, under an ancestor in force that was read closed, is refused.
A leave has no ancestor in force. -/
theorem thm6_a_closed_ancestor_refuses (t : Table) (ll : LLine) (r : LRecord)
    (es : List (AncReading × Bool)) (hes : ll.inForce r = some es)
    (hclosed : ∃ e ∈ es, e.1.closed = true) (hlevel : 1 ≤ ll.levelFor t r) :
    ll.answer t r ≠ .core (.judged .taken) := by
  sorry

/-- The same reading, with every ancestor read open. -/
def Reading.opened (rd : Reading) : Reading :=
  { rd with ancestors := rd.ancestors.map (fun e => { e with closed := false }) }

/-- **Theorem 6, what only takes away** (rule 5, call d: "but one that only
takes away"). An act at level 0 gets the answer it would get with every
ancestor open. -/
theorem thm6_what_only_takes_away_passes_a_closed_ancestor (t : Table) (ll : LLine)
    (r : LRecord) (hlevel : ll.levelFor t r = 0) :
    ll.answer t { r with reading := r.reading.opened } = ll.answer t r := by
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
every right on the act's part that the items given to the core hold, they held
with it; and the rights to make lanes the core is given are among those it
had. (Limits and a closed parent are lifted: call e.) The reading with the
parent has to be whole. -/
theorem thm7_leaving_raises_no_right (ll : LLine) (r : LRecord) (p : LaneId) (n : Nat)
    (hwhole : (ll.inForce r).isSome = true) (hplace : r.coreAct.place = .part n) :
    (∀ it ∈ (ll.withoutParent p).injected r, ∀ q, rightOn it (.part n) = some q →
      ∃ it' ∈ ll.injected r, it'.id = it.id ∧ rightOn it' (.part n) = some q) ∧
    (∀ (k : Nat) (m : MakerRight),
      m ∈ (((ll.withoutParent p).baseFor r).at k).makers → m ∈ ((ll.baseFor r).at k).makers) := by
  sorry

/-- **Theorem 7, being dropped raises no right.** An ancestor read as having
dropped a lane gives no right that it did not give before. Its limits stay. -/
theorem thm7_being_dropped_raises_no_right (ll : LLine) (r : LRecord) (P c : LaneId) (n : Nat)
    (hwhole : (ll.inForce r).isSome = true) (hplace : r.coreAct.place = .part n) :
    (∀ it ∈ ll.injected { r with reading := r.reading.withDrop P c }, ∀ q,
      rightOn it (.part n) = some q →
        ∃ it' ∈ ll.injected r, it'.id = it.id ∧ rightOn it' (.part n) = some q) ∧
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

/-- **Theorem 7, a leave removes the parent** (call e: "leaving frees a lane
from that parent's limits"). A taken leave leaves the parent out of the
lane's parents, which name each parent once, and moves the epoch. -/
theorem thm7_a_taken_leave_removes_the_parent (t : Table) (ll : LLine) (r : LRecord) (p : LaneId)
    (hop : r.op = .leave p) (hnodup : ll.facts.parents.Nodup)
    (htaken : ll.answer t r = .core (.judged .taken)) :
    p ∉ (ll.step t r).facts.parents ∧ (ll.step t r).facts.epoch = ll.facts.epoch + 1 := by
  sorry

/-- **Theorem 7, the owners leave** (rule 7, call e: "an agent cannot leave"). A
taken leave was sent by a person, does nothing else, and the owners' voices
that it stands on agree to it and win (T). -/
theorem thm7_only_the_owners_leave (t : Table) (ll : LLine) (r : LRecord) (p : LaneId)
    (hop : r.op = .leave p) (htaken : ll.answer t r = .core (.judged .taken)) :
    r.coreAct.sender.who.isPerson = true ∧ r.coreAct.starts = [] ∧ r.coreAct.ends = [] ∧
    tBacked t (t.idsOf r.sentAct) ll.line.state.started ll.line.state.sent
      (judgingPoint t ll.line.state (t.idsOf r.coreAct)) = true := by
  sorry

/-! ## Theorem 8: the epoch -/

/-- **Theorem 8, at the record** (rule 4). "No act is accepted on a reading
taken under an older list of parents." A record whose epoch is not the lane's
is not judged: it is answered to be sent again, the line (state and record,
so its id is not used) does not move, nor do the facts and the table. -/
theorem thm8_an_old_epoch_takes_nothing (t : Table) (ll : LLine) (r : LRecord)
    (hepoch : r.reading.epoch ≠ ll.facts.epoch) :
    ll.answer t r = .sendAgain ∧ (ll.step t r).line = ll.line ∧
    (ll.step t r).facts = ll.facts ∧ (ll.step t r).pols = ll.pols := by
  sorry

/-- **Theorem 8, the epoch counts every change.** A step that leaves the epoch
where it was leaves the parents where they were, and the epoch never goes
back; a lane not made yet has no parents. With M1 (stage 1 reads the lane's
kept epoch when it begins) and `thm8_an_old_epoch_takes_nothing`, an act that
is taken was read under the parents the lane has when it is judged. -/
theorem thm8_the_epoch_counts_every_change (t : Table) (ll : LLine) (r : LRecord)
    (hfresh : ll.facts.made = false → ll.facts.parents = []) :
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

/-- **Theorem 10, `:depot` picks the door** (rule 10). An act that comes to the
other door is not appended. -/
theorem thm10_the_depot_picks_the_door (t : Table) (σ : Sys) (k : Nat) (j : Job)
    (hdoor : j.door ≠ (σ.lanes j.lane).facts.depot) :
    σ.exec t (.arrive k j) = σ := by
  sorry

/-- **Theorem 10, a record does not depend on the door it came by.** No step
of the machine but the door's own reads which door an arrival came by: with
the door of any arrival changed, every other event leaves the same logs, the
same positions and the same lanes. With theorem 3, a lane is a function of
the order its records land in. -/
theorem thm10_a_record_does_not_depend_on_its_door (t : Table) (σ : Sys) (k : Nat) (d : Door)
    (e : Ev) (he : ∀ k' j, e ≠ .arrive k' j) :
    ((σ.withDoor k d).exec t e).log = (σ.exec t e).log ∧
    ((σ.withDoor k d).exec t e).done = (σ.exec t e).done ∧
    ((σ.withDoor k d).exec t e).lanes = (σ.exec t e).lanes := by
  sorry

/-! ## Theorem 11: the maker's standing -/

/-- **Theorem 11.** "The maker's standing ends with its right in the parent."
The right `m` the lane was made on stands at the parent `P` at no position of
its log from `n` on; every reading of `P` the record holds was taken at `n`
or later and is what was kept there (M1, for these reads); `m` lives at `P`
alone. Then an act whose standing reads `m` is not taken. Claimed for
`Table.v5`, as theorem 4. -/
theorem thm11_the_makers_standing_ends_with_its_right (ll : LLine) (r : LRecord)
    (P : LaneId) (logP : List LRecord) (m : Id) (n : Nat)
    (hmadeWith : m ∈ ll.facts.madeWith)
    (hcut : ∀ k, n ≤ k →
      stands ((LLine.empty P).run Table.v5 (logP.take k)).line.state.started
        ((LLine.empty P).run Table.v5 (logP.take k)).line.state.ended m = false)
    (hread : ∀ e ∈ r.reading.ancestors, e.lane = P →
      n ≤ e.pos ∧ e = ((LLine.empty P).run Table.v5 (logP.take e.pos)).viewFor r.act.standsOn)
    (hmP : ∀ e ∈ r.reading.ancestors, e.lane ≠ P → ∀ it ∈ e.items, it.id ≠ m)
    (hmL : find ll.line.state.started m = none) :
    m ∈ standingOf (ll.judgingState r) r.coreAct → ll.answer Table.v5 r ≠ .core (.judged .taken) := by
  sorry

/-- **Theorem 11, only the right it made the lane on** (rule 8). A right to make
lanes read at an ancestor gives a right on the act's part only if the lane was
made on it. The reading holds each id once. -/
theorem thm11_only_the_right_it_was_made_on (ll : LLine) (r : LRecord) (n : Nat)
    (hplace : r.coreAct.place = .part n) (hids : distinct r.readIds = true) :
    ∀ e ∈ r.reading.ancestors, ∀ it ∈ e.items, ∀ q : Right, it.payload = .body (.right q) →
      q.part = makerPart → ∀ it' ∈ ll.injected r, it'.id = it.id →
        (rightOn it' (.part n)).isSome = true → it.id ∈ ll.facts.madeWith := by
  sorry

/-- **Theorem 11, when none is left** (rule 8). "Read on every act at a parent
in `:made-on` that is still its parent. When none is left it has no such
standing, and nothing of the root's stands in for it." In a lane made under
parents, where every parent in `:made-on` is left or has dropped the lane:
no item the lane was made on gives a right on the act's part, and today's
draft standing reads nothing of the base. The rights the lane was made on are
read as rights to make lanes (M1 gives it). -/
theorem thm11_when_none_is_left_it_has_no_such_standing (ll : LLine) (r : LRecord) (n : Nat)
    (hplace : r.coreAct.place = .part n) (hmade : ll.facts.made = true)
    (hmadeOn : ll.facts.madeOn ≠ [])
    (hnone : ∀ e ∈ r.reading.ancestors, e.lane ∈ ll.facts.madeOn → e.lane ∈ ll.facts.parents →
      ll.id ∈ e.dropped)
    (hmaker : ∀ e ∈ r.reading.ancestors, ∀ it ∈ e.items, it.id ∈ ll.facts.madeWith →
      ∀ q : Right, it.payload = .body (.right q) → q.part = makerPart) :
    (∀ it ∈ ll.injected r, it.id ∈ ll.facts.madeWith → rightOn it (.part n) = none) ∧
    (∀ (k : Nat) (s : State) (a : Act), draftStanding (((ll.baseFor r).at k).atDeploy s) s a = []) := by
  sorry

/-! ## Theorem 12: a lend between two agents of one person -/

/-- **Theorem 12, not a passing on** (rule 9). A lend from agent `m` to agent
`n` of the same person, from a right `m` stands on whose chain has that
person at its root, is backed with no right to give: whatever the source's
`give`, the new judge's check of the start (`Backed9`) passes, where all else
a lend asks today holds. -/
theorem thm12_a_lend_between_agents_of_one_person_is_not_a_passing_on
    (t : Table) (a : Act) (started : List Item) (sent : List Sent) (ended : List Id) (now : Stamp)
    (si : SignIns) (outside : List Id) (roots : List (Id × Nat)) (ln : LineOf)
    (m n : AgentId) (st : Start) (it : Item) (r s : Right)
    (hfrom : a.sender.who = .agent m) (hto : st.holder = .agent n) (hsame : n.person = m.person)
    (hkind : st.kind = .lent) (hhangs : st.hangs = true) (hslot : st.slot = none)
    (hrepl : st.replaces = none) (hsrc : st.src = some it.id)
    (hstood : (stood a started).find? (fun x => x.id == it.id) = some it)
    (hpay : st.payload = .body (.right r)) (hnow : rightNow started it a.place = some s)
    (hwithin : r.within s = true) (hevery : it.holder ≠ .everyone)
    (hmax : ∀ k, lendMax t.maxChain si.maxLends = some k → chainLength started it.id + 1 ≤ k)
    (hroot : rootHolder started (started.length + 1) it.id = some (.person m.person)) :
    (startBacked t a started sent ended now si st outside roots ln ||
      agentLend t a started si st) = true := by
  sorry

/-- **Theorem 12, neither holds more than their person does.** A taken act of
agent `m` that lends to agent `n` of the same person, from a right with no
right to give (so that rule 9 is what let it through): the source's chain has
their person at its root; the lent right is within the source's right now;
and the source's right now has no see, write or give that a right above it
in its chain lacks. Claimed for `Table.v5`. -/
theorem thm12_neither_holds_more_than_their_person (ll : LLine) (r : LRecord)
    (htaken : ll.answer Table.v5 r = .core (.judged .taken))
    (m n : AgentId) (hfrom : r.coreAct.sender.who = .agent m)
    (st : Start) (hst : st ∈ r.coreAct.starts) (hkind : st.kind = .lent)
    (hto : st.holder = .agent n) (hsame : n.person = m.person) (rr : Right)
    (hpay : st.payload = .body (.right rr)) (i : Id) (hsrc : st.src = some i)
    (hnogive : ∀ x q, find (ll.judgingState r).started i = some x →
      rightNow (ll.judgingState r).started x r.coreAct.place = some q → q.give = false) :
    ∃ x q, find (ll.judgingState r).started i = some x ∧
      rightNow (ll.judgingState r).started x r.coreAct.place = some q ∧
      rr.within q = true ∧
      rootHolder (ll.judgingState r).started ((ll.judgingState r).started.length + 1) i =
        some (.person m.person) ∧
      ∀ j ∈ ancestors (ll.judgingState r).started true ((ll.judgingState r).started.length + 1) i,
        ∀ y qy, find (ll.judgingState r).started j = some y → rightOn y r.coreAct.place = some qy →
          (!q.see || qy.see) = true ∧ (!q.write || qy.write) = true ∧
            (!q.give || qy.give) = true := by
  sorry

end Lanes

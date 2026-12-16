import Machine.LawsDefs
import Machine.Reached
import Machine.NextAct

namespace Machine.Laws

/-! ## A. The record (laws 1 to 4)

Run 4 (rule 4, K262): a statement is said of reached states
(`Machine/Reached.lean`) unless its comment names the words of its law that
speak of every state. Every statement is said of `Table.v5`, the table of the
fifth pass, or of the table as a parameter where it holds of every table;
`Table.v3` stays only in the older guards (`.v5` is not a restriction of
`.v3`). The next act at a reached line is `nextActAt` (`Machine/NextAct.lean`).

Section A reads the record, the clocks and what a verdict reads. Most of its
laws speak of every line ("every act is judged once", "a verdict reads
only", "an act has one place"): those statements are said of every state,
and each comment names the words. Two are said of reached lines:
`aVerdictReadsOnlyThePersonsItNames` (a lane) and
`anActInTheBaseIsJudgedAtItsOwnPosition` (the base).

Run 5 (edition 4, frozen at `28c5f962`): three statements are said again,
each for a cause of the core (`R5/cause-map.md`): `everyJudgedActIsKept`
(D2, a line says which line it is), `aTakenActWritesOnlyAtItsOnePlace` (D7,
a taken act ends what it used; and law 57's sixth-pass words), and
`anActInTheBaseIsJudgedAtItsOwnPosition` (D10, law 5: a base act is stamped
at the newest point that exists). The others keep their words. -/

/-- **(Run 5, D2)** The lane a line holds a picked id's lane against (law 54:
"one hash of the sender, the lane and the value she picks"): a line that says
which it is, its own number, the base's being the code's one constant; a line
written by hand that does not say, the lane of its first taken id. -/
def ownLaneOf (t : Table) (l : Line) : Option Nat :=
  match l.state.line with
  | .base => some t.code.baseLane
  | .lane n => some n
  | .notSaid => l.laneOf

/-- Laws 2, 54. "Every act is judged once, by the state before it, and is kept
whether taken or refused." An act that the line judges is added to the record,
taken or refused, with its verdict, the point it was judged at and the root
person it is counted to (through the base's record of agents at that point,
law 60). What is kept is the act with the ids its items get (law 54, fifth
pass: an item's id is made from the act's id and its index; `Table.idsOf`),
so the record holds what the state started. "Judged by the state before it":
an act whose id is new to the line, its own and whose cause is true to the
record is judged by the three functions on the line's state as it stands,
and on nothing else; where the table keeps no ids, every act is. Stage 3
remend (break, checked in Lean: `everyJudgedActIsKept_false`): "new to the
line" includes its lane (law 54, "the lane is in the id"; C1): a picked id
of another lane than the line's ids is refused in the code's name, never
judged, and is among the refused below. **(Run 5, D2)** The line's lane is
the one it says it is (`ownLaneOf`): edition 3 held a picked id against
the lane of the line's first taken id, so at a lane with nothing taken yet
an id picked for another lane was judged; edition 4 refuses it there too,
and the old words, which asked only the first taken id's lane, claimed it
judged (`LawsPairs/A_Record.lean`, `A5`, checked in Lean). "Once": an
act under an id of its sender's own that the line holds is not judged again
and changes nothing. "Every act": any other act that arrives is judged, also
one under an id that is not its sender's own or with a cause that is not true
(how is the core's rule, L26), and so is kept; and it is refused, never
taken. A refused act leaves the state as it was. An act under an id that is
not its sender's own uses no id: after it, the line answers any act as it did
before (law 54, "nobody else can use her ids").
`refusedChangesNothing` lets a refused act leave the record as it was; this
does not. Said of every line and every table (rule 4): law 2's "every act is
judged once ... and is kept" is the line's own step, whatever the line holds;
nothing here reads what a lane can reach. **(Run 5, after neon, W1)** Neon
(checked in Lean, `WeakABEFG.lean`, `W1_A_EveryJudged`): "judged by the state
before it" was asked only of an act whose cause is true to the record, and
"refused" only of a stored reaction's, so an act of a person or an agent with
a cause the record does not hold fell between them: a line that took it
without judging passed. Every act the code's own checks let through is now
judged: only a stored reaction's cause is the code's to refuse (L26). -/
def everyJudgedActIsKept : Prop :=
  ∀ (t : Table) (base : BaseRecord) (l : Line) (a : Act),
    (∀ v : Verdict, l.answer t base a = .judged v →
      (l.step t base a).record =
        l.record ++ [⟨t.idsOf a, v, judgingPoint t l.state a,
          actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents⟩]) ∧
    ((t.idsOnce = false ∨ (a.idOk = true ∧ l.held a.id = none ∧
        (∀ x, a.id.lane? = some x → ∀ y, ownLaneOf t l = some y → x = y) ∧
        (t.causes = false ∨ a.sender.who.isReaction = false ∨ l.causeOk a = true))) →
      l.answer t base a = .judged (judge t base l.state a)) ∧
    (t.idsOnce = true → a.idOk = true → l.held a.id ≠ none → l.step t base a = l) ∧
    ((t.idsOnce = false ∨ a.idOk = false ∨ l.held a.id = none) →
      ∃ v : Verdict, l.answer t base a = .judged v) ∧
    (∀ v : Verdict, l.answer t base a = .judged v → v ≠ .taken →
      (l.step t base a).state = l.state) ∧
    (t.idsOnce = true →
      (a.idOk = false ∨
        (l.held a.id = none ∧ ∃ x y, a.id.lane? = some x ∧ ownLaneOf t l = some y ∧ x ≠ y) ∨
        (l.held a.id = none ∧ t.causes = true ∧
          a.sender.who.isReaction = true ∧ l.causeOk a = false)) →
      ∃ w, l.answer t base a = .judged (.refused w)) ∧
    (∀ b : Act, t.idsOnce = true → b.idOk = false →
      (l.step t base b).answer t base a = l.answer t base a)

/-- Laws 1, 2, 4. "A second run of the gates over the depots gives the same
tables." What the three functions read is a fold of the acts that the record
holds as taken, each at the point and counted to the root person the record
kept for it: the record alone gives the state back. And the gate run again
over the acts the record holds, in its order, gives the same line, record and
state: the verdicts and points kept are the gate's own, not trusted. Where
ids are made (`Table.v5`) the record holds the acts with their made ids, and
the gate run again makes the same ids (law 54: "the same act sent again gives
the same ids"). Said of every state and every table (rule 4): law 1's "an act
in a line is never erased" and law 2's "kept whether taken or refused" speak
of every line's record; a lane is the case. The base's own line is not
claimed here (a repeat it answers still adds a base point where
`pointsOnChange` is off). -/
def theStateIsAFoldOfTheTakenActs : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (h : List Act),
    (run t base s h).state =
      ((run t base s h).record.filter (fun j => j.verdict == .taken)).foldl
        (fun st j => st.take j.act j.point j.root) s ∧
    run t base s ((run t base s h).record.map (·.act)) = run t base s h

/-- **(Run 5, D7, second mend)** Whether the kept act `k` (`Table.v5.idsOf a`)
uses up the item `u`, asked of one id at a time. Law 53: "a voice is used up by
the one act it lets through": `u` is a voice `k` stands on whose content is
`k`. Law 29, a cover of one exact act lets that act through once: `u` is the
source of a start of `k` that is a write (not a permission, laws 24 and 26,
and not a narrowing, law 26: a lend, a give or a narrowing made from a cover
is not its use), `k` stands on it, its right now covers one exact act and
reaches `k`; or `u` is above that source in its chain of lends and its right
now covers that same exact act. -/
def usesUp (s : State) (k : Act) (u : Id) : Bool :=
  (k.standsOn.contains u &&
    (find s.started u).any (fun it => it.kind == .voice &&
      (match it.payload with
       | .names c _ => c == contentOf k
       | _ => false))) ||
  k.starts.any (fun st =>
    !isPermission st.kind && st.kind != .narrowing &&
    (match st.src with
     | some i =>
       k.standsOn.contains i &&
       (match find s.started i with
        | some iti =>
          (match rightNow s.started iti k.place with
           | some r =>
             (match r.covers with
              | .exact _ _ => true
              | .part _ => false) &&
             r.reaches k &&
             (u == i ||
               ((ancestors s.started true (s.started.length + 1) i).contains u &&
                 (find s.started u).any (fun x =>
                   (rightNow s.started x k.place).any (fun xr => xr.covers == r.covers))))
           | none => false)
        | none => false)
     | none => false))

/-- Laws 7, 57, 53. "An act has one place: one part of its lane or the lane's
fixed path, and in the base also the base's policy or one person's record,
which holds her keys (law 56), whose agents are hers (law 60) and her right
to make lanes (law 55). Each is judged at its own place" (sixth pass: "one
person's record" for "one person's keys"; the place is the same `.person p`,
so the words of the claim do not move for it); "each part keeps the newest base point and
rules edition it has judged by"; "the fixed path keeps its own"; law 21, "a
challenge starts at the later of that clock and its own door stamp". A taken
act starts its items at its own place, each with the point the act was
judged at; what it starts is what the act says, under the ids the table
gives them (law 54, fifth pass: `Table.idsOf`). Its place's clock becomes
that point, and no other place's clock moves; claimed for every table that
judges at the later of the stamp and the place's clock. What it ends sits at
its own place; claimed for `Table.v5` (a table
whose kinds sit anywhere is another machine). **(Run 5, D7; law 53, "a
voice is used up by the one act it lets through"; law 29, a cover of one
exact act lets that act through once)** Beside what it names, a taken act
ends what it used, all of it, and nothing else (`usesUp`): a voice it stands
on whose content is this act (as the record keeps it, `Table.v5.idsOf a`),
and a cover of this one exact act that a write of the act is made from, with
each right above it in its chain of lends that covers the same act; a lend, a
give or a narrowing made from a cover does not use it (laws 24, 26). Second
mend (break checked in Lean, `R5BreakA.mutant_passes`): the first mend's test
let a lend end the cover it was made from, and let nothing at all be ended
(`A5`, checked in Lean). What it used may sit at
another place (a voice on the fixed path, used by an act on the base's
policy): law 53 ends it there, and only it. Edition 3 ended only what the act
named, and the old words claimed that (`A5`, checked in Lean: the base's act
that adds sign-in way 7 ends her voice for it). The fixed path's record of its
taken acts (`sent`, law 21) is the fixed path's own: a taken act off the
fixed path leaves it as it was, and one on it adds one entry, its sender,
what it ended, the items started before it and what it was (C15); claimed
for every table (stage 3 remend, break checked in Lean: `stmt2_mutant`, a
step that also wrote a part's act into `sent`). A refused act moves no clock
and writes nothing; claimed for every table. Run 3's pending marks are
settled: law 57 now names the fixed path and the base's two places (Q2), and
law 55 says the making act lends nothing (Q6, L27). Said of every state
(rule 4): law 57's "an act has one place ... each is judged at its own
place" speaks of every act, at whatever state it meets. -/
def aTakenActWritesOnlyAtItsOnePlace : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (a : Act),
    ((t.blindAtOwnStamp = false → (step t base s a).2 = .taken →
      (∃ items : List Item, (step t base s a).1.started = s.started ++ items ∧
        items.map (·.toStartOf) = (t.idsOf a).starts ∧
        ∀ it ∈ items, it.place = a.place ∧ it.stamp = judgingPoint t s a) ∧
      reachedOf (step t base s a).1 a.place = judgingPoint t s a ∧
      ∀ pl, pl ≠ a.place → reachedOf (step t base s a).1 pl = reachedOf s pl) ∧
    (t = Table.v5 → (step t base s a).2 = .taken →
      (∃ used : List Id, (step t base s a).1.ended = s.ended ++ a.ends ++ used ∧
        (∀ u ∈ used, usesUp s (Table.v5.idsOf a) u = true) ∧
        ∀ u, usesUp s (Table.v5.idsOf a) u = true → u ∈ (step t base s a).1.ended) ∧
      ∀ e ∈ a.ends, ∀ it : Item, find s.started e = some it → it.place = a.place) ∧
    ((step t base s a).2 = .taken →
      (a.place ≠ .fixed → (step t base s a).1.sent = s.sent) ∧
      (a.place = .fixed → ∃ e : Sent, (step t base s a).1.sent = s.sent ++ [e] ∧
        e.who = a.sender.who ∧ e.ends = a.ends ∧ e.before = s.started.length ∧
        e.acts = fixedActsOf (t.idsOf a) s.started)) ∧
    ((step t base s a).2 ≠ .taken → (step t base s a).1 = s))

/-- Law 7. "And never judges below them: an act is judged at the later of its
own stamps and what its part has reached. The fixed path keeps its own." In
every state, the point an act is judged at is the later of its own stamp and
the clock of its own place. No other place's clock moves it, and nothing else
of the state does: not what its sender may see. And the verdict reads the
act's stamp only through that point: the same act under another stamp that
gives the same point gets the same verdict, whatever the base. The base is
read only at that point, never below the act's own stamp: two bases that hold
the same policy there give the same verdict. And no other place's clock moves
it: a state whose clocks differ only at other places gives the same verdict.
The rules edition is in the point but no verdict reads it: the core has one
edition of the rules. `theFixedPathIsNotTheSendersChoice` says it of a taken
act of the fixed path. Run 3's pending mark (L22, the base's policy and a
person's record as places) is settled by law 57 (Q2). Claimed for
`Table.v5`. Said of every state (rule 4): law 7's "never judges below them:
an act is judged at the later of its own stamps and what its part has
reached" speaks of every act, and what a verdict reads is the function's,
at any state. -/
def anActIsJudgedAtTheLaterOfItsStampAndItsPlace : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (st : Stamp),
    judgingPoint Table.v5 s a = a.stamp.later (reachedOf s a.place) ∧
    (judgingPoint Table.v5 s { a with stamp := st } = judgingPoint Table.v5 s a →
      judge Table.v5 base s { a with stamp := st } = judge Table.v5 base s a) ∧
    (∀ base' : BaseRecord,
      base'.at (judgingPoint Table.v5 s a).base = base.at (judgingPoint Table.v5 s a).base →
      judge Table.v5 base' s a = judge Table.v5 base s a) ∧
    (∀ r : List (Place × Stamp),
      reachedOf { s with reached := r } a.place = reachedOf s a.place →
      judge Table.v5 base { s with reached := r } a = judge Table.v5 base s a)

/-- Laws 7, 5 (K251, K344). "In the base, an act is judged at its own
position in the base's line"; "it stamps only a base point that exists". At a
reached base, the base point the door stamped on an act is not read: the act
is stamped with the base's own position, whatever the door said, and the line
judges that act. **(Run 5, D10)** The position is the newest point of the
base's record, `b.length - 1`, a point that exists (`b` is never empty at a
reached base: the empty machine holds one point); edition 3 stamped
`b.length`, a point that did not exist yet, which the record kept and which
read a newer policy once a later act added a point. That act is the next
act at the reached base (`nextActAt`, `NextAct.lean`). It is judged at that
position: the clock of its place in the base is never ahead of it, so the
point it is judged at is the position. Claimed for `Table.v5`, at a reached
base (`ReachedBase`, from the empty machine and the base's first acts, D1):
a base state made by hand could hold a clock ahead of its record. -/
def anActInTheBaseIsJudgedAtItsOwnPosition : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (n : Nat), ReachedBase Table.v5 b l →
    baseStep Table.v5 (l, b) { a with stamp := { a.stamp with base := n } } =
      baseStep Table.v5 (l, b) a ∧
    (baseStep Table.v5 (l, b) a).1 = l.step Table.v5 b (a.atBasePoint (b.length - 1)) ∧
    nextActAt Table.v5 b l (a.atBasePoint (b.length - 1)) ∧
    (judgingPoint Table.v5 l.state (a.atBasePoint (b.length - 1))).base = b.length - 1 ∧
    b.length - 1 < b.length

/-- Laws 3, 7, 30, 32, 60. "A verdict reads only its own lane's past, the
base's policy at the point the act is judged at"; "for an agent, whose agent
it is, as the base holds that fact at that point (law 60)"; "never judges
below them". Of the base, a verdict reads only what the base holds at the
point the act is judged at, the base's record of whose agent an agent is
among it (fifth pass, K250): two records of the base that hold the same at
that point give the same verdict. Which persons and agents of that point it
reads is `aVerdictReadsOnlyThePersonsItNames`. Claimed for `Table.v5`. Said
of every state (rule 4): law 3's "a verdict reads only" is what the
function reads, at any state. -/
def aVerdictReadsTheBaseAtItsJudgingPoint : Prop :=
  ∀ (base base' : BaseRecord) (s : State) (a : Act),
    policyFor base s a = policyFor base' s a →
    judge Table.v5 base s a = judge Table.v5 base' s a

/- **(Edition 4, D15)** `Act.agentsNamed` and `Act.readsItsMakers` moved,
unchanged, to `LawsDefs.lean` (namespace `Machine`), beside `Policy.sameFor`. -/

/-- Two policies agree on what law 3 lets a verdict on `a` in the state `s`
read of the base: the policy itself (the sign-in ways, the longest chain of
lends, the cap, the global rules, who may make a lane); for each person the
act names, unless it is on a part, her sign-in standing, her keys and the
rights to make lanes that end at her; for each agent the act names, whose
agent it is; and the rights to make lanes its sender holds, only where law 3
names them (`Act.readsItsMakers`). Stage 3 remend (break checked in Lean:
`stmt5_mutant`, a judge refusing a person's act on a part for a right to
make lanes she holds): run 4's first mend asked the sender's rights for
every act. After neon (break 12, checked in Lean: `judgeM_A`, a judge
refusing an agent's row on a part of a lane a person made, for a right to
make lanes the agent holds in the base): the stage 3 remend asked an agent's
rights at any place, since the relation did not see the lane; it now reads
the state. Edition 3's `Policy.sameFor` asked the whole record of agents to
agree; law 3 asks only the agents the act names. **(Edition 4, D15, K335)**
The definition moved to `LawsDefs.lean` as `Policy.sameFor`; the name is kept
so that A's statement reads as it did. **(Run 5, after neon, W2)** Neon
(checked in Lean, `WeakABEFG.lean`, `W2_A_Law3Makers`): `Act.readsItsMakers`
reads the rights to make lanes of any sender off a part, so an agent's act on
the fixed path of a lane a person made had its rights asked to agree, and a
judge refusing it for such a right passed. Law 3 names them for "a person who
signs or is named on the fixed path" and, for an agent, only "in a lane it
made while the lane is a draft (law 55)": `Act.readsItsMakersByLaw3`. The
frozen `Policy.sameFor` is left as it is; this relation is its copy with that
one test. -/
def Act.readsItsMakersByLaw3 (s : State) (a : Act) : Bool :=
  if a.sender.who.isPerson then !a.place.isPart
  else
    (s.started.filter (fun it => it.kind == .ownerState)).head?.all
      (fun it => it.holder == a.sender.who)

def Policy.sameByLaw3 (s : State) (a : Act) (x y : Policy) : Prop :=
  x.ways = y.ways ∧ x.maxLends = y.maxLends ∧ x.cap = y.cap ∧ x.globalRules = y.globalRules ∧
  x.lanesByRight = y.lanesByRight ∧
  (∀ p ∈ (if a.place.isPart then [] else a.persons),
    x.signedIn.contains p = y.signedIn.contains p ∧
    x.keys.filter (fun k => k.1 == p) = y.keys.filter (fun k => k.1 == p) ∧
    x.makers.filter (fun m => m.2.2 == p) = y.makers.filter (fun m => m.2.2 == p)) ∧
  (∀ n ∈ Act.agentsNamed a, x.agents.filter (fun m => m.1 == n) = y.agents.filter (fun m => m.1 == n)) ∧
  (Act.readsItsMakersByLaw3 s a = true →
    x.makers.filter (fun m => m.2.1 == a.sender.who) = y.makers.filter (fun m => m.2.1 == a.sender.who))

/-- Law 3 (fifth pass, K250). "… and, for a person who signs or is named on
the fixed path, her sign-in standing, her keys and any right to make lanes,
as the base holds them at that point (laws 16, 32, 55); for an agent, whose
agent it is, as the base holds that fact at that point (law 60); and, for an
agent in a lane it made while the lane is a draft, its lend in the base (law
55)." Of the base's record of persons a verdict reads nothing for an act on a
part. For any other act it reads only the persons the act names: its sender,
each person it starts an ownership for, and each person who holds a seat of
an owner state it says. Of the base's record of agents it reads only whose
agent each agent the act names is; and of the rights to make lanes, also
those its sender holds. Said of the next act at a reached lane (rule 4,
`ReachedLane`): law 3 speaks of a lane's verdict ("its own lane's past"); at
the base the record of persons is the base's own past. Run 3 said it of a
lane run from its empty line under one base; a state no run reaches (an
ownership at a part) breaks it. Claimed for `Table.v5`. **(Run 5)** Unchanged
in words. Law 16 at the sixth pass (the base's first owner is seated at
deploy, before the base holds a sign-in way) is read where its lock is: the
judge sets the lock from the state it is given (`State.deployOpen`,
`State.firstOwner`), never from the base's record, and it is off in a lane, so
at a lane her sign-in standing is still read only from the base's record.
`ReachedLane` is edition 4's (D1: from the empty machine, the base's first
acts among the arrivals); D15 moved `sameByLaw3`'s body to `Policy.sameFor`
unchanged. -/
def aVerdictReadsOnlyThePersonsItNames : Prop :=
  ∀ (b₀ base base' : BaseRecord) (l : Line) (a : Act),
    ReachedLane Table.v5 b₀ l →
    Policy.sameByLaw3 l.state a (policyFor base l.state a) (policyFor base' l.state a) →
    judge Table.v5 base l.state a = judge Table.v5 base' l.state a

/-- Laws 3, 4, 5. "Lanes have no order between them"; "a second run of the
gates over the depots gives the same tables"; "it stamps only a base point
that exists". The base and the lanes are run together, in any order that keeps
each line's own order. An act that the core's runner sends is an act of the
lane it lands in. If in both orders every act that arrives at a lane finds the
base point it is judged at, both orders give every line the same record and
the same state. `lanesDoNotReadEachOther` says this with the base standing
still; here the base moves. Each lane has its own number. Claimed for every
table. Said of every whole (rule 4): law 3's "lanes have no order between
them" speaks of any two orders, from wherever the machine stands. -/
def aSecondRunGivesTheSameTables : Prop :=
  ∀ (t : Table) (w : Whole) (h₁ h₂ : List Arrival),
    (w.lanes.map (·.1)).Nodup →
    h₁.filterMap Arrival.baseAct? = h₂.filterMap Arrival.baseAct? →
    (∀ n, h₁.filterMap (Arrival.laneAct? n) = h₂.filterMap (Arrival.laneAct? n)) →
    w.pointsExist t h₁ = true → w.pointsExist t h₂ = true →
    w.run t h₁ = w.run t h₂

/-- What a signature signs (laws 32, 54): what was sent, without the key the
signature says. -/
def Act.signedDigest (a : Act) : Act :=
  { a.sent with sender := { a.sent.sender with key := none } }

/-- Laws 2, 4, 42, 54. "So a second run does not fire it twice." On a second
run the core's runner sends again what it sent before. Whatever arrives later
under an id of its sender's own that the line has met, through a door that
stamped it anew or with other content, changes nothing: neither the record
nor the state. A refused act uses up its id too (laws 2 and 54, K023: run
3's pending mark L25 is settled). The same act is answered with the verdict
that was kept; another thing under that id gets a word. "The same act" is the
same digest of what was sent, with the ids its items get (law 54: "the same
act sent again gives the same ids"); the signature, and the key it says, ride
beside it (law 32), so the same act signed again with another key is the
same act. Claimed for every table that reads its record first. Said of every
state (rule 4): law 54's "an id is used once in a line" speaks of every
line. -/
def aResendChangesNothing : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (h : List Act) (a a' : Act),
    t.idsOnce = true → a.idOk = true → a ∈ h → a'.id = a.id → a'.idOk = true →
    run t base s (h ++ [a']) = run t base s h ∧
    ∃ j, (run t base s h).held a.id = some j ∧
      (run t base s h).answer t base a' =
        (if Act.signedDigest j.act == Act.signedDigest (t.idsOf a') then .again j.verdict
         else .used)

end Machine.Laws

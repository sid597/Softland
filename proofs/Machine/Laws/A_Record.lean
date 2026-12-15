import Machine.LawsDefs

namespace Machine.Laws

/-! ## A. The record (laws 1 to 4) -/

/-- Laws 2, 54. "Every act is judged once, by the state before it, and is kept
whether taken or refused." An act that the line judges is added to the record,
taken or refused, with its verdict, the point it was judged at and the root
person it is counted to (through the base's record of agents at that point,
law 60). "Judged by the state before it": an act whose id is new to the line,
its own and whose cause is true to the record is judged by the three
functions on the line's state as it stands, and on nothing else; where the
table keeps no ids, every act is. "Once": an act under an id of its sender's
own that the line holds is not judged again and changes nothing. "Every
act": any other act that arrives is judged, also one under an id that is not
its sender's own or with a cause that is not true (how is the core's rule,
L26), and so is kept; and it is refused, never taken. A refused act leaves
the state as it was. An act under an id that is not its sender's own uses no
id: after it, the line answers any act as it did before (law 54, "nobody
else can use her ids"; after neon, second round).
`refusedChangesNothing` lets a refused act leave the record as it was; this
does not. Claimed for every table. -/
def everyJudgedActIsKept : Prop :=
  ∀ (t : Table) (base : BaseRecord) (l : Line) (a : Act),
    (∀ v : Verdict, l.answer t base a = .judged v →
      (l.step t base a).record =
        l.record ++ [⟨a, v, judgingPoint t l.state a,
          actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents⟩]) ∧
    ((t.idsOnce = false ∨ (a.idOk = true ∧ l.held a.id = none ∧ l.causeOk a = true)) →
      l.answer t base a = .judged (judge t base l.state a)) ∧
    (t.idsOnce = true → a.idOk = true → l.held a.id ≠ none → l.step t base a = l) ∧
    ((t.idsOnce = false ∨ a.idOk = false ∨ l.held a.id = none) →
      ∃ v : Verdict, l.answer t base a = .judged v) ∧
    (∀ v : Verdict, l.answer t base a = .judged v → v ≠ .taken →
      (l.step t base a).state = l.state) ∧
    (t.idsOnce = true →
      (a.idOk = false ∨ (l.held a.id = none ∧ t.causes = true ∧
        a.sender.who.isReaction = true ∧ l.causeOk a = false)) →
      ∃ w, l.answer t base a = .judged (.refused w)) ∧
    (∀ b : Act, t.idsOnce = true → b.idOk = false →
      (l.step t base b).answer t base a = l.answer t base a)

/-- Laws 1, 2, 4. "A second run of the gates over the depots gives the same
tables." What the three functions read is a fold of the acts that the record
holds as taken, each at the point and counted to the root person the record
kept for it: the record alone gives the state back. And the gate run again
over the acts the record holds, in its order, gives the same line, record and
state: the verdicts and points kept are the gate's own, not trusted. Claimed
for every table, for a lane; the base's own line is not claimed here (a
repeat it answers still adds a base point where `pointsOnChange` is off). -/
def theStateIsAFoldOfTheTakenActs : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (h : List Act),
    (run t base s h).state =
      ((run t base s h).record.filter (fun j => j.verdict == .taken)).foldl
        (fun st j => st.take j.act j.point j.root) s ∧
    run t base s ((run t base s h).record.map (·.act)) = run t base s h

/-- Laws 7, 57 (**pending step 0: law 57**; the law's "or the fixed path" was
not put to Sid; and **L27**, which would let the making act start one lend on
a part). "An act has one place"; "each part keeps the newest base
point and rules edition it has judged by"; "the fixed path keeps its own";
law 21, "a challenge starts at the later of that clock and its own door
stamp". A taken act starts its items at its own place, each with the point the
act was judged at. Its place's clock becomes that point, and no other place's
clock moves; claimed for every table that judges at the later of the stamp and
the place's clock. What it ends sits at its own place, and nothing else is
ended; claimed for `Table.v3` and `Table.page` (a table whose kinds sit
anywhere is another machine). A refused act moves no clock and writes
nothing; claimed for every table. -/
def aTakenActWritesOnlyAtItsOnePlace : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (a : Act),
    ((t.blindAtOwnStamp = false → (step t base s a).2 = .taken →
      (∃ items : List Item, (step t base s a).1.started = s.started ++ items ∧
        items.map (·.toStartOf) = a.starts ∧
        ∀ it ∈ items, it.place = a.place ∧ it.stamp = judgingPoint t s a) ∧
      reachedOf (step t base s a).1 a.place = judgingPoint t s a ∧
      ∀ pl, pl ≠ a.place → reachedOf (step t base s a).1 pl = reachedOf s pl) ∧
    ((t = Table.v3 ∨ t = Table.page) → (step t base s a).2 = .taken →
      (step t base s a).1.ended = s.ended ++ a.ends ∧
      ∀ e ∈ a.ends, ∀ it : Item, find s.started e = some it → it.place = a.place) ∧
    ((step t base s a).2 ≠ .taken → (step t base s a).1 = s))

/-- Law 7 (**pending L22**, for the base's policy and a person's record, which
are places of a session's). "And never judges below them: an act is judged at
the later of its own stamps and what its part has reached. The fixed path
keeps its own." In every state, the point an act is judged at is the later of
its own stamp and the clock of its own place. No other place's clock moves it,
and nothing else of the state does: not what its sender may see. And the
verdict reads the act's stamp only through that point: the same act under
another stamp that gives the same point gets the same verdict, whatever the
base. The base is read only at that point, never below the act's own stamp:
two bases that hold the same policy there give the same verdict. And no other
place's clock moves it: a state whose clocks differ only at other places
gives the same verdict (after neon, second round). The rules edition is in
the point but no verdict reads it: the core has one edition of the rules.
`theFixedPathIsNotTheSendersChoice` says it of a taken act of the fixed path.
Claimed for `Table.v3`. -/
def anActIsJudgedAtTheLaterOfItsStampAndItsPlace : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (st : Stamp),
    judgingPoint Table.v3 s a = a.stamp.later (reachedOf s a.place) ∧
    (judgingPoint Table.v3 s { a with stamp := st } = judgingPoint Table.v3 s a →
      judge Table.v3 base s { a with stamp := st } = judge Table.v3 base s a) ∧
    (∀ base' : BaseRecord,
      base'.at (judgingPoint Table.v3 s a).base = base.at (judgingPoint Table.v3 s a).base →
      judge Table.v3 base' s a = judge Table.v3 base s a) ∧
    (∀ r : List (Place × Stamp),
      reachedOf { s with reached := r } a.place = reachedOf s a.place →
      judge Table.v3 base { s with reached := r } a = judge Table.v3 base s a)

/-- Laws 3, 7, 30, 32. "A verdict reads only its own lane's past, the base's
policy at the point the act is judged at"; "never judges below them". Of the
base, a verdict reads only what the base holds at the point the act is judged
at: two records of the base that hold the same at that point give the same
verdict. Claimed for `Table.v3`. -/
def aVerdictReadsTheBaseAtItsJudgingPoint : Prop :=
  ∀ (base base' : BaseRecord) (s : State) (a : Act),
    policyFor base s a = policyFor base' s a →
    judge Table.v3 base s a = judge Table.v3 base' s a

/-- Law 3. "… and, for a person who signs or is named on the fixed path, her
sign-in standing, her keys and any right to make lanes, as the base holds them
at that point." Of the base's record of persons a verdict reads nothing for an
act on a part. For any other act it reads only the persons the act names: its
sender, each person it starts an ownership for, and each person who holds a
seat of an owner state it says. Of the base's record of agents (law 60) it
may read all, and of the rights to make lanes, those its sender holds (law
55, an agent in its draft). Said of a state that a lane reaches: a history
run from the lane before its making act (the empty line), under any base
(after the second prover: a state no run reaches, an ownership at a part,
breaks it). Claimed for `Table.v3`. -/
def aVerdictReadsOnlyThePersonsItNames : Prop :=
  ∀ (b₀ base base' : BaseRecord) (h : List Act) (a : Act),
    let s := (run Table.v3 b₀ {} h).state
    Policy.sameFor (if a.place.isPart then [] else a.persons)
      (policyFor base s a) (policyFor base' s a) →
    (policyFor base s a).agents = (policyFor base' s a).agents →
    (policyFor base s a).makers.filter (fun m => m.2.1 == a.sender.who) =
      (policyFor base' s a).makers.filter (fun m => m.2.1 == a.sender.who) →
    judge Table.v3 base s a = judge Table.v3 base' s a

/-- Laws 3, 4, 5. "Lanes have no order between them"; "a second run of the
gates over the depots gives the same tables"; "it stamps only a base point
that exists". The base and the lanes are run together, in any order that keeps
each line's own order. An act that the core's runner sends is an act of the
lane it lands in. If in both orders every act that arrives at a lane finds the
base point it is judged at, both orders give every line the same record and
the same state. `lanesDoNotReadEachOther` says this with the base standing
still; here the base moves. Each lane has its own number. Claimed for every
table. -/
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

/-- Laws 4, 42, 54 (**pending L25**, for a refused act: that it uses up its
id). "So a second run does not fire it twice." On a second run
the core's runner sends again what it sent before. Whatever arrives later
under an id of its sender's own that the line has met, through a door that
stamped it anew or with other content, changes nothing: neither the record
nor the state. The same act is answered with the verdict that was kept;
another thing under that id gets a word. "The same act" is the same digest
of what was sent; the signature, and the key it says, ride beside it (law 32),
so the same act signed again with another key is the same act. **False on the
frozen core** (after neon, second round): `Act.sent` keeps `sender.key`, and
such an act gets `.used`; `next-edition.md`. Claimed for every table that
reads its record first. -/
def aResendChangesNothing : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (h : List Act) (a a' : Act),
    t.idsOnce = true → a.idOk = true → a ∈ h → a'.id = a.id → a'.idOk = true →
    run t base s (h ++ [a']) = run t base s h ∧
    ∃ j, (run t base s h).held a.id = some j ∧
      (run t base s h).answer t base a' =
        (if Act.signedDigest j.act == Act.signedDigest a' then .again j.verdict else .used)

end Machine.Laws

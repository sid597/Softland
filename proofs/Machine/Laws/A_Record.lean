import Machine.LawsDefs

namespace Machine.Laws

/-! ## A. The record (laws 1 to 4) -/

/-- Laws 2, 54. "Every act is judged once, by the state before it, and is kept
whether taken or refused." An act that the line judges is added to the record,
taken or refused, with its verdict, the point it was judged at and the root
person it is counted to. `refusedChangesNothing` lets a refused act leave the
record as it was; this does not. Claimed for every table. -/
def everyJudgedActIsKept : Prop :=
  ∀ (t : Table) (base : BaseRecord) (l : Line) (a : Act) (v : Verdict),
    l.answer t base a = .judged v →
    (l.step t base a).record =
      l.record ++ [⟨a, v, judgingPoint t l.state a, actRoot a l.state.started⟩]

/-- Laws 1, 2, 4. "A second run of the gates over the depots gives the same
tables." What the three functions read is a fold of the acts that the record
holds as taken, each at the point the record kept for it: the record alone
gives the tables back. Claimed for every table. -/
def theStateIsAFoldOfTheTakenActs : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (h : List Act),
    (run t base s h).state =
      ((run t base s h).record.filter (fun j => j.verdict == .taken)).foldl
        (fun st j => st.take j.act j.point) s

/-- Laws 7, 57 (**pending step 0: law 57**; the law's "or the fixed path" was
not put to Sid; and **L27**, which would let the making act start one lend on
a part). "An act has one place"; "each part keeps the newest base
point and rules edition it has judged by"; "the fixed path keeps its own";
law 21, "a challenge starts at the later of that clock and its own door
stamp". A taken act starts its items at its own place, each with the point the
act was judged at. Its place's clock becomes that point, and no other place's
clock moves. Claimed for every table that judges at the later of the stamp and
the place's clock. -/
def aTakenActWritesOnlyAtItsOnePlace : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (a : Act),
    t.blindAtOwnStamp = false → (step t base s a).2 = .taken →
    (step t base s a).1.started =
      s.started ++
        a.starts.map (fun st => { st with place := a.place, stamp := judgingPoint t s a }) ∧
    reachedOf (step t base s a).1 a.place = judgingPoint t s a ∧
    ∀ pl, pl ≠ a.place → reachedOf (step t base s a).1 pl = reachedOf s pl

/-- Law 7 (**pending L22**, for the base's policy and a person's record, which
are places of a session's). "And never judges below them: an act is judged at
the later of its own stamps and what its part has reached. The fixed path
keeps its own." In every state, the point an act is judged at is the later of
its own stamp and the clock of its own place. No other place's clock moves it,
and nothing else of the state does: not what its sender may see.
`theFixedPathIsNotTheSendersChoice` says it of a taken act of the fixed path.
Claimed for `Table.v3`. -/
def anActIsJudgedAtTheLaterOfItsStampAndItsPlace : Prop :=
  ∀ (s : State) (a : Act),
    judgingPoint Table.v3 s a = a.stamp.later (reachedOf s a.place)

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
seat of an owner state it says. Claimed for `Table.v3`. -/
def aVerdictReadsOnlyThePersonsItNames : Prop :=
  ∀ (base base' : BaseRecord) (s : State) (a : Act),
    Policy.sameFor (if a.place.isPart then [] else a.persons)
      (policyFor base s a) (policyFor base' s a) →
    judge Table.v3 base s a = judge Table.v3 base' s a

/-- Laws 3, 4, 5. "Lanes have no order between them"; "a second run of the
gates over the depots gives the same tables"; "it stamps only a base point
that exists". The base and the lanes are run together, in any order that keeps
each line's own order. An act that the core's runner sends is an act of the
lane it lands in. If in both orders every act that arrives at a lane finds the
base point it is judged at, both orders give every line the same record and
the same state. `lanesDoNotReadEachOther` says this with the base standing
still; here the base moves. Claimed for every table. -/
def aSecondRunGivesTheSameTables : Prop :=
  ∀ (t : Table) (w : Whole) (h₁ h₂ : List Arrival),
    h₁.filterMap Arrival.baseAct? = h₂.filterMap Arrival.baseAct? →
    (∀ n, h₁.filterMap (Arrival.laneAct? n) = h₂.filterMap (Arrival.laneAct? n)) →
    w.pointsExist t h₁ = true → w.pointsExist t h₂ = true →
    w.run t h₁ = w.run t h₂

/-- Laws 4, 42, 54 (**pending L25**, for a refused act: that it uses up its
id). "So a second run does not fire it twice." On a second run
the core's runner sends again what it sent before. An act that arrives again,
at any later point, under an id of its sender's own that the line has met,
changes nothing: neither the record nor the state. Claimed for every table
that reads its record first. -/
def aResendChangesNothing : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (h : List Act) (a : Act),
    t.idsOnce = true → a.idOk = true → a ∈ h →
    run t base s (h ++ [a]) = run t base s h

end Machine.Laws

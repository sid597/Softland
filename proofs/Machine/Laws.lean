import Machine.LawsDefs

/-!
# The laws of the third pass, stated on the machine

`proofs/LAWS.md` as committed in `a1bb6a51` ("v3"), law by law: each sentence
of a law that `Machine/Statements.lean` did not state, and that can be said of
the machine of `Machine/Core.lean`, is a named `Prop` here. None is proved
here. `Machine/LawsPairs.lean` holds a test pair for each;
`src/proposal/waist1-machine-2026-12-15/run-2/gate-1-report.md` has a row for
every law, with the old statements beside the new.

Every line is a session's. `proofs/LAWS.md` is the authority.

**How to read a comment.** Above each statement: the laws, the sentence it
states in quotes, and what it is claimed for: `Table.v3` alone, or every
table.

**Pending** marks a statement that rests on a matter that is not decided, and
names it: a line of `LAWS.md` section L; a question of `PASS-3.md`, "After the
third pass" (P15 to P18, L20 to L32); or a law that the check of the laws
against Sid's words failed ("step 0: law n", `run-2/check-laws-v3.md`). A
pending statement is written for the law as it stands.

**False of the core as it stands** marks three statements that say what their
law says and that the core breaks. `LawsPairs.lean` runs the history for each.
They are `aLimitAppliesOnlyToWritesAndGives` (law 19),
`systemOwnsNothingAndWritesNoFact` (law 23) and `oneCountAppliesToEveryParty`
(law 43).

**What a statement leans on.** A statement reads a state through the core's
own readers: `stands`, `ownerState`, `find`, `actRoot`, `countFor`, `timedOut`
and the like. It says nothing of whether such a reader is right, except where
it is about the reader itself: `anActIsJudgedAtTheLaterOfItsStampAndItsPlace`
(`judgingPoint`), `whoMaySee` (`maySee`),
`aPermissionIsOnOnePartAndGivesWhatItSays` (`rightOn`),
`aPermissionIsSeenByTheSameFour` (`Line.rightsSeenBy`),
`theBasesRecordIsItsLinesPolicy` (`policyOf`). Where a law is about what a
function of the core decides, the statement says it again in its own words
(`LawsDefs.lean`), so that a core in which that function was wrong would break
the statement.

The two that were asked for by name are at the end: `nonEscalation` and
`nonInterference`.
-/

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

/-! ## B. Judging (laws 5 to 9, 54) -/

/-- Laws 3, 7, 30. "In the base, an act is judged at its own position in the
base's line." Whatever base point its door stamped, an act of the base is
judged by the policy that the base holds when the act arrives, and by nothing
older: the base's line is what it would be if that policy were its whole
record. `theBaseAtItsOwnPositionDoesNot` is one case of it. Claimed for
`Table.v3`. -/
def theBaseJudgesAnActByItsNewestPolicy : Prop :=
  ∀ (s : State) (h : List Act) (a : Act),
    (runBase Table.v3 s (h ++ [a])).1 =
      (runBase Table.v3 s h).1.step Table.v3 [policyOf (runBase Table.v3 s h).1.state]
        (a.atBasePoint (runBase Table.v3 s h).2.length)

/-- Laws 9, 30. "The base's policy reaches every lane, and a lane can lift
none of it"; "revoking it stops sign-ins through it from that point on". In
every state of every line, an act that is taken came through a sign-in way
that the base holds at the point the act is judged at. The door's own acts and
the acts of a stored reaction sign in through no way. Claimed for
`Table.v3`. -/
def anActComesThroughALiveSignInWay : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    a.sender.who = .system ∨ a.sender.who.isReaction = true ∨
    a.sender.verifier ∈ (policyFor base s a).ways

/-- Laws 9, 13, 39. "The base's policy reaches every lane, and a lane can lift
none of it"; "a stored rule … judges only ordinary writes into its own part".
No rule objects to a row that is taken. Not a rule that its part stores and
that was not replaced, run on what the sender may see; not the code's default
on a stale write, where the part stores no rule of its own on one; and not a
global rule of the base at the point the act is judged at, which is given the
act alone. Claimed for `Table.v3`. -/
def aTakenRowMeetsEveryRule : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .row →
      (∀ it ∈ s.started, ∀ r, it.kind = .rule → it.place = a.place →
        isLatest s.started it = true → it.payload = .body (.rule r) →
        r.objects true st (s.rowsFor a.sender.who a.place) = false) ∧
      ((∀ it ∈ s.started, ∀ r, it.kind = .rule → it.place = a.place →
          isLatest s.started it = true → it.payload = .body (.rule r) → r.isStale = false) →
        (Rule.stale .latest).objects true st (s.rowsFor a.sender.who a.place) = false) ∧
      (∀ r ∈ (policyFor base s a).globalRules, r.objects true st none = false)

/-- Laws 9, 50 (**pending section L**: "finer counts … and what a limit may
count"). "A lane can lift none of it"; "the limit in force is the lower of
the lane's limit and the base's cap at the point the act is judged at". An
act that is taken and starts a row or a permission keeps its root person's
count in that part within the base's cap at the point it is judged at,
whatever the lane's limit says, and within the limit that was set last in its
own place. The count is the one the judge holds (`countFor`);
`oneCountAppliesToEveryParty` asks whether that is the right count. Claimed
for `Table.v3`. -/
def aTakenWriteIsWithinTheLimitInForce : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    (∃ st ∈ a.starts,
      st.kind = .row ∨ st.kind = .given ∨ st.kind = .lent ∨ st.kind = .release) →
    (∀ c, (policyFor base s a).cap = some c →
      countFor Table.v3 s a + a.starts.length ≤ c) ∧
    (∀ m, s.limitOf a.place = some m →
      countFor Table.v3 s a + a.starts.length ≤ m)

/-- Law 9. "A global rule judges rows only, and looks only at the act." The
base takes no global rule that would read a part. That a lane gives a global
rule no rows is in `aTakenRowMeetsEveryRule`. Claimed for `Table.v3`. -/
def aGlobalRuleLooksOnlyAtTheAct : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .globalRule →
      ∃ r, st.payload = .body (.rule r) ∧ r.actOnly = true

/-- Laws 42, 54 (**pending L26**, what the cause that the core stamps holds,
and **L30**, a reaction that sends two acts for one cause). "An act's id is
made from its sender and a value she picks; for a stored reaction the value
comes from its cause." An act that the line
takes carries its own sender in its id; with no cause the other half is a
value she picked; with a cause it is the id of the act that fired the
reaction. Claimed for `Table.v3`. -/
def anIdComesFromItsSenderAndItsCause : Prop :=
  ∀ (base : BaseRecord) (l : Line) (a : Act), l.answer Table.v3 base a = .judged .taken →
    a.id.sender = a.sender.who ∧
    (a.cause = none → ∃ n, a.id = .picked a.sender.who n) ∧
    (∀ c, a.cause = some c → a.id = .caused a.sender.who c.act)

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

/-- Law 13; removed law 10. "A stored rule can only refuse." Giving the
refusers one more rule of the part, or one more global rule of the base, never
turns an act that was refused into one that is allowed. This is said of the
refusers and what they are given. It is not said of a part's line: by law 39 a
part's own rule on a stale write takes the place of the code's default, so
storing one can let a write through that the default refused. Claimed for
every table. -/
def aStoredRuleCanOnlyRefuse : Prop :=
  ∀ (a : Act) (v : View) (o : Open) (pol : Policy) (level : Nat) (c : Code) (r : Rule),
    (Allowed a { v with rules := r :: v.rules } o pol level c = true →
      Allowed a v o pol level c = true) ∧
    (Allowed a v o { pol with globalRules := r :: pol.globalRules } level c = true →
      Allowed a v o pol level c = true)

/-- Laws 13, 19, 36, 39. "It judges only ordinary writes into its own part";
"every control that a verdict reads is in the owner state or belongs to one
part". An act that is refused in a rule's name starts a row, and a rule
objects to that row which is one of three: a rule that the act's own part
stores; the code's default on a stale write (law 39); or a global rule of the
base at the point the act is judged at. A rule of another part refuses
nothing here. Claimed for `Table.v3`. -/
def aRuleRefusesOnlyARowOfItsOwnPart : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .refused .rule →
    ∃ st ∈ a.starts, st.kind = .row ∧
      ((∃ it ∈ s.started, ∃ r, it.kind = .rule ∧ it.place = a.place ∧
          it.payload = .body (.rule r) ∧
          r.objects true st (s.rowsFor a.sender.who a.place) = true) ∨
        (Rule.stale .latest).objects true st (s.rowsFor a.sender.who a.place) = true ∨
        (∃ r ∈ (policyFor base s a).globalRules, r.objects true st none = true))

/-- Law 13, as answer 13 left it. "A rule reads its part only through what the
act's sender may see: an act on which it reads outside that is refused, and on
every other act it runs for every sender. A rule that looks only at the act
runs for every sender." For a row and a rule: a sender who may see the part is
given what the rule says of the part's rows; a sender who may not is refused
if the rule reads the part on this row; if it does not, the rule gives her
what it gives a sender who sees; and a rule that looks only at the act reads
the part on no row. So what a rule tells a sender who may not see is a
function of the rule and of her act, never of the rows. Said of the rule as
the third pass runs it (`Rule.objects true`). -/
def aRuleReadsItsPartThroughWhatTheSenderMaySee : Prop :=
  ∀ (r : Rule) (st : Start) (v : RowVal) (d : Option Nat) (b : Option Id) (rs : List Item),
    st.payload = .body (.row v d b) →
    r.objects true st (some rs) = r.says st v rs ∧
    (r.reads st = true → r.objects true st none = true) ∧
    (r.reads st = false → r.objects true st none = r.objects true st (some rs)) ∧
    (r.actOnly = true → r.reads st = false)

/-! ## D. Owners — the fixed path (laws 16 to 23, 52, 53, 55) -/

/-- A well-made state stays well made. A helper for the statements below that
ask it of a state: the ids differ, each item has the shape its kind lasts by,
what hangs comes from an earlier ownership or permission, the owner states sit
in one slot, and the owner state says who owns. Claimed for `Table.v3`. -/
def aWellMadeStateStaysWellMade : Prop :=
  ∀ s : State, s.wellMade = true →
    everyStateReached Table.v3 s (fun st => st.wellMade = true)

/-- Law 16. "Only a person is an owner. She must have signed in first … In the
base, and in a lane that has opted in to signatures, she must have registered
a key." An act that is taken and starts an ownership starts it for a person
who has signed in, as the base holds it at the point the act is judged at; and
in the base, or where an owner state that the act says has signatures on, the
base holds a key for her at that point. The base's first owner is in the
base's first state, which is given (law 23). Claimed for `Table.v3`. -/
def onlyAPersonIsAnOwner : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .ownership →
      ∃ p, st.holder = .person p ∧ p ∈ (policyFor base s a).signedIn ∧
        ((inBase Table.v3 s.started = true ∨ ∃ os ∈ statesOf a, os.signatures = true) →
          ∃ k, (p, k) ∈ (policyFor base s a).keys)

/-- Law 17. "Each owner's voice has a weight of at least 1." Every weight is
at least 1 in every owner state that is reached, if it is in the first.
`tIsAtLeastOneInEveryOwnerState` says the same of T. Claimed for `Table.v3`
and `Table.page`. -/
def everyWeightIsAtLeastOne : Prop :=
  ∀ t ∈ [Table.v3, Table.page], ∀ s : State,
    (∀ x os, ownerState s.started = some (x, os) → ∀ seat ∈ os.seats, 1 ≤ seat.weight) →
    everyOwnerStateReached t s (fun os => ∀ seat ∈ os.seats, 1 ≤ seat.weight)

/-- Law 17. "The owner act, which states the whole change at once: each
ownership it keeps, ends or starts, by its id." In every state that is reached
from a well-made one, the seats of the owner state are exactly the live
ownerships, each held by the seat's person. Claimed for `Table.v3`. -/
def theOwnerStateSaysWhoOwns : Prop :=
  ∀ s : State, s.wellMade = true →
    everyStateReached Table.v3 s (fun st => st.ownersAsSaid = true)

/-- Laws 17, 21. "A challenge or an 'I am here' does not change that state."
Only an act that starts an owner state changes the owner state. So a voice
that was given under it still counts after any number of challenges, "I am
here"s and other acts. Claimed for every table. -/
def onlyAnOwnerActChangesTheOwnerState : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (a : Act),
    (∀ st ∈ a.starts, st.kind ≠ .ownerState) →
    ownerState (step t base s a).1.started = ownerState s.started

/-- Laws 17, 20, 22, 47, 48, 52, 53 (**pending step 0: law 52**, for the acts
that law 52 lists as a default and laws 22 and 56 as a rule; **L24**, for the
hand; **section L**, "the three defaults of law 53", for a voice that is dead
once its owner state is replaced; **P18**: the voices are those the act stands
on). "Two acts pass only when the voices behind
them reach T"; "closing takes T"; "every act that takes T passes in one way …
It is taken only if the live voices that name it reach T, or the lower number
of law 21 for a removal by silence." An act that takes T (`takesT`: the owner
act and the close; the erasing of another's bytes or vault entry; a change to
a piece of the base's policy with no hand of it, and the handing of a piece;
the revoking of another's key) is taken only if every voice it cites is live,
agrees to this act's place, starts and ends, was given under the owner state
that is current, and comes from an ownership that holds a seat of that state;
and the owners behind the voices win, or the act is a removal by silence
(`removesBySilence`, which says what one is without the core's own check).
Claimed for `Table.v3`. -/
def anActThatTakesTPassesInOneWay : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    takesT s a = true →
    ∃ x os, ownerState s.started = some (x, os) ∧
      (∀ v ∈ citedVoices a s.started,
        stands s.started s.ended v.id = true ∧
        v.payload = .names (contentOf a) (some x) ∧
        ∃ seat ∈ os.seats, v.src = some seat.id) ∧
      (os.family.wins (votersOf a s.started) = true ∨
        removesBySilence s.started (judgingPoint Table.v3 s a) a os)

/-- Laws 21, 53 (**pending section L**: "the three defaults of law 53", for
"it cannot be lent" and for the owner state it is given under; **P18**, for
"stands on"). "A voice is an
act of its own, by one owner … A voice is kept with the owner state it was
given under … it cannot be lent." An act that is taken and starts a voice is
sent by the voice's holder; the voice hangs on a live ownership that the
sender holds and stands on; and it is given under the owner state that is
current. So nobody gives another owner's voice, and no agent, run or stored
reaction gives one. Claimed for `Table.v3`. -/
def aVoiceIsItsOwnersOwnAct : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .voice →
      st.holder = a.sender.who ∧ st.hangs = true ∧
      (∃ o ∈ s.started, st.src = some o.id ∧ o.kind = .ownership ∧
        o.holder = a.sender.who ∧ o.id ∈ a.standsOn ∧
        stands s.started s.ended o.id = true) ∧
      ∃ c u, st.payload = .names c u ∧ u = (ownerState s.started).map (·.1)

/-- Law 53 (**pending section L**: "the three defaults of law 53"). "Its owner
can take it back before the act lands." Only its holder ends a voice. That she
can, whatever rules, limits or close there are, is `mustTake` with
`whatOnlyTakesAwayIsAtLevelZero`; that the act then no longer passes on it is
`anActThatTakesTPassesInOneWay`, which asks that each voice is live. Claimed
for `Table.v3`. -/
def onlyItsOwnerTakesAVoiceBack : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (e : Id) (it : Item),
    judge Table.v3 base s a = .taken → e ∈ a.ends → find s.started e = some it →
    it.kind = .voice → it.holder = a.sender.who

/-- Law 18 (**pending section L**: "whether starting an ownership needs the
new owner's own voice"). "An owner act is judged by the state it leaves, in
every lane alike … Whether one owner's voice is needed for every change is the
owners'
own choice of weights and T. The code holds no rule on it." An owner act (it
starts one owner state, and besides only starts and ends ownerships) that is
live and backed, within the ceiling, in a lane that is not closed, is taken
whenever the state it leaves meets laws 17 and 18 and each owner it adds meets
law 16. The code refuses it for nothing else. What laws 17 and 18 ask is said
here without the core's own check (`OwnerState.meetsLaws17And18`), so a core
that held one rule more would break this. As `mustTake`, it is said of an act
that is live and backed: it says what the refusers may not do, and does not
say that `Backed` backs an owner act on voices that reach T. Claimed for
`Table.v3`. -/
def anOwnerActIsJudgedByTheStateItLeaves : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (x : Id) (os os' : OwnerState),
    ownerState s.started = some (x, os) → openOf s ≠ .closed →
    liveWith Table.v3.staleInLive a s.started s.ended = true →
    Backed a s.started s.ended (judgingPoint Table.v3 s a) (signInsFor Table.v3 base s a)
      Table.v3 = true →
    a.starts.length + a.ends.length + a.standsOn.length ≤ Table.v3.code.maxAct →
    statesOf a = [os'] →
    (∀ st ∈ a.starts, st.kind = .ownerState ∨ st.kind = .ownership) →
    (∀ e ∈ a.ends, (find s.started e).any (fun it => it.kind == .ownership) = true) →
    os'.meetsLaws17And18 = true →
    (∀ st ∈ a.starts, st.kind = .ownership →
      ∃ p, st.holder = .person p ∧ p ∈ (policyFor base s a).signedIn ∧
        ((inBase Table.v3 s.started = true ∨ os'.signatures = true) →
          ∃ k, (p, k) ∈ (policyFor base s a).keys)) →
    judge Table.v3 base s a = .taken

/-- Law 19. "A lane limit applies only to ordinary writes into parts and to
the giving of permissions … Neither applies to anything else: the fixed path
…" An act that is refused in a limit's name sits on a part and starts a row or
a permission.

**False of the core as it stands.** A voice takes the level of the act it
names, so a voice that names a give or a write is reached by the base's cap,
though it sits on the fixed path: with the cap at 0 it is refused in a limit's
name (`LawsPairs.lean`; the report of the mend names the seam, section 5, O).
Stated for `Table.v3`. -/
def aLimitAppliesOnlyToWritesAndGives : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .refused .limit →
    (∃ n, a.place = .part n) ∧
    ∃ st ∈ a.starts,
      st.kind = .row ∨ st.kind = .given ∨ st.kind = .lent ∨ st.kind = .release

/-- Laws 19, 55. "The making of a lane is judged by the base's policy
(law 55); nothing else on a fixed path is." Only an act that starts a lane's
"open", on a line that is not made yet, is refused in the name of the base's
policy on who may make a lane. Claimed for `Table.v3`. -/
def onlyTheMakingOfALaneIsJudgedByThePolicy : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .refused .policy →
    unmade s.started = true ∧ ∃ st ∈ a.starts, st.kind = .lane

/-- Laws 19, 20, 21 (**pending L24** and **L28**: that the ending of a hand of
the policy, and of a right to make lanes, only takes away). "An act that only
takes away (the ending of a permission, the erasing of bytes or of a vault
entry, the revoking of a key)"; "an 'I am
here', which nothing can refuse". These are the acts that `mustTake` speaks
of: an act that starts nothing but "I am here"s, challenges, and voices for
acts that only take away, and that ends only permissions, releases, holds on
bytes, voices, keys, hands, rights to make lanes and vault entries, is at
level 0, whatever point it is judged at. Claimed for `Table.v3`. -/
def whatOnlyTakesAwayIsAtLevelZero : Prop :=
  ∀ (s : State) (now : Stamp) (a : Act),
    (∀ st ∈ a.starts, st.kind = .here ∨ st.kind = .challenge ∨
      (st.kind = .voice ∧ ∃ c u, st.payload = .names c u ∧ c.starts = [] ∧
        ∀ e ∈ c.ends, ∀ it, find s.started e = some it → it.kind.endsFreely = true)) →
    (∀ e ∈ a.ends, ∀ it, find s.started e = some it → it.kind.endsFreely = true) →
    a.level Table.v3 s.started = 0 ∧ levelAt Table.v3 s now a = 0

/-- Law 20. "The base never closes." A line that has no "open" and is not a
lane waiting to be made never gets one: it stays the base, in every state that
is reached. Claimed for `Table.v3`. -/
def theBaseNeverCloses : Prop :=
  ∀ s : State, isBase s.started = true → unmade s.started = false →
    everyStateReached Table.v3 s (fun st => isBase st.started = true)

/-- Laws 17, 20. "The close, which closes the lane for good." A closed lane is
closed after every history. Claimed for every table. -/
def aClosedLaneStaysClosed : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (h : List Act),
    openOf s = .closed → openOf (run t base s h).state = .closed

/-- Laws 19, 20 (**pending L23**). "A closed lane … still takes acts that only
take away … Removal by silence still works in it; nothing else changes its
owners." What a closed lane does not take: an act that is taken in a closed,
well-made lane starts only voices, challenges and "I am here"s, unless it is a
removal by silence; and it ends no ownership, unless it is one. So it takes no
row, no new permission, no rule, limit or setting, and no owner act but a
removal by silence. Claimed for `Table.v3`. -/
def whatAClosedLaneTakes : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act),
    s.wellMade = true → openOf s = .closed → judge Table.v3 base s a = .taken →
    (∀ st ∈ a.starts, st.kind = .voice ∨ st.kind = .challenge ∨ st.kind = .here ∨
      isRemovalBySilence s (judgingPoint Table.v3 s a) a) ∧
    (∀ e ∈ a.ends, ∀ it, find s.started e = some it →
      it.kind ≠ .lane ∧
      (it.kind = .ownership → isRemovalBySilence s (judgingPoint Table.v3 s a) a))

/-- Law 20. "A closed lane stays readable." An act that only closes a lane
changes nobody's read: every person reads the rows she read before. Claimed
for every table. -/
def aClosedLaneStaysReadable : Prop :=
  ∀ (t : Table) (base : BaseRecord) (l : Line) (a : Act) (p : Nat),
    l.state.wellMade = true → a.starts = [] →
    (∀ e ∈ a.ends, (find l.state.started e).any (fun it => it.kind == .lane) = true) →
    ((l.step t base a).seenBy p).rows = (l.seenBy p).rows

/-- Laws 20, 21 (**pending L23**, for a closed lane). "Once her time has run
out, an owner act may remove her, and any other owner whose time has run out,
without their voices"; "removal by silence still works in it". An owner act
that is a removal by silence, that is live and backed and within the ceiling,
is taken in an open lane and in a closed one, if the owner state it is written
against meets laws 17 and 18 and it leaves an owner. `mustTake` does not reach
it: its level is 0 only because it is a removal by silence. As `mustTake`, it
is said of an act that is live and backed: it says that close and the other
refusers do not stop a removal by silence, and does not say that `Backed`
backs one. Claimed for `Table.v3`. -/
def aRemovalBySilenceIsTaken : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (x : Id) (os : OwnerState),
    ownerState s.started = some (x, os) → os.meetsLaws17And18 = true →
    liveWith Table.v3.staleInLive a s.started s.ended = true →
    Backed a s.started s.ended (judgingPoint Table.v3 s a) (signInsFor Table.v3 base s a)
      Table.v3 = true →
    a.starts.length + a.ends.length + a.standsOn.length ≤ Table.v3.code.maxAct →
    removesBySilence s.started (judgingPoint Table.v3 s a) a os →
    (∃ seat ∈ os.seats, seat.id ∉ a.ends) →
    judge Table.v3 base s a = .taken

/-- Law 21. "It needs the lower of T and the weight of the owners who remain.
T becomes that same number, and it changes nothing else: no weight, no other
ownership, no setting." An owner act that is taken on voices that do not win
is a removal by silence (`removesBySilence`): it ends only ownerships of
owners whose time has run out at the point it is judged at; it starts one
thing, the owner state, which is the old one with those seats gone and T the
lower of T and the weight of those who remain; and its voices win among those
who remain. Claimed for `Table.v3`. -/
def aRemovalWithoutTheVoicesRestsOnSilence : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (x : Id) (os : OwnerState),
    judge Table.v3 base s a = .taken →
    ownerState s.started = some (x, os) → (startsState a).isSome = true →
    os.family.wins (votersOf a s.started) = false →
    removesBySilence s.started (judgingPoint Table.v3 s a) a os

/-- Law 21 (**pending L32**: a challenge is against a person here, and not
against one ownership by its id; **P18**, for "stands on"). "Any one owner may
challenge another. Nobody else may." An act
that is taken and starts a challenge is sent by someone who stands on a live
ownership of her own, against another person, who holds a seat of the current
owner state. That she can, whatever rules, limits or close there are, is
`mustTake`. Claimed for `Table.v3`. -/
def onlyAnOwnerChallengesAnother : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .challenge →
      ownsLive s a ∧
      ∃ p, st.payload = .body (.person p) ∧ a.sender.who ≠ .person p ∧
        ∃ x os, ownerState s.started = some (x, os) ∧ ∃ seat ∈ os.seats, seat.person = p

/-- Law 21 (**pending L32**: a challenge is against a person here, so it
reaches her again if she is removed and seated anew). "A challenge against an
owner already challenged changes nothing."
In a lane, once a challenge against an owner is open, no act of anybody else
changes when her time runs out, whatever the timer is set to: not a second
challenge, and nothing else. Said of every history of a lane from its first
state. Claimed for `Table.v3`. -/
def aSecondChallengeChangesNothing : Prop :=
  ∀ (base : BaseRecord) (seats : List Seat) (T : Nat) (stateId laneId : Id)
    (timer₀ : Option Nat) (signatures : Bool) (h : List Act) (a : Act) (p : Nat),
    a.sender.who ≠ .person p →
    openChallenges Table.v3 p
      (run Table.v3 base (State.lane seats T stateId laneId timer₀ signatures) h).state.started
        ≠ [] →
    ∀ (timer : Option Nat) (now : Stamp),
      timedOut Table.v3
          (run Table.v3 base (State.lane seats T stateId laneId timer₀ signatures)
            (h ++ [a])).state.started timer now p =
        timedOut Table.v3
          (run Table.v3 base (State.lane seats T stateId laneId timer₀ signatures)
            h).state.started timer now p

/-- Law 21. "Only a taken act of hers on the fixed path stops the clock: an 'I
am here' … or a voice of hers on any act that takes T." After an act of hers
that is taken and starts an "I am here" or a voice, no challenge against her
is open: her time has not run out, whatever the timer and whatever the point.
That nobody else stops her clock is the third part of `nonEscalation`.
Claimed for `Table.v3`. -/
def herAnswerStopsHerClock : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (p : Nat),
    judge Table.v3 base s a = .taken → a.sender.who = .person p →
    (∃ st ∈ a.starts, st.kind = .here ∨ st.kind = .voice) →
    ∀ (timer : Option Nat) (now : Stamp),
      timedOut Table.v3 (step Table.v3 base s a).1.started timer now p = false

/-- Laws 19, 21 (**pending P18**: the act names the ownership it stands on).
"An 'I am here', which nothing can refuse while she is an
owner"; "an owner may send an 'I am here' whether the timer is on or off".
While her ownership stands, in a line that is made, an "I am here" of hers
that comes through a live sign-in way, and is signed with a key that the base
holds for her where signatures are on, is taken: in an open lane and a closed
one, whatever the timer, the rules and the limits. Claimed for `Table.v3`. -/
def anIAmHereIsTakenWhileSheOwns : Prop :=
  ∀ (base : BaseRecord) (s : State) (p : Nat) (o : Item) (a : Act) (i : Id),
    unmade s.started = false →
    find s.started o.id = some o → o.kind = .ownership → o.holder = .person p →
    stands s.started s.ended o.id = true →
    (∀ it ∈ s.started, it.id ≠ i) →
    a.sender.who = .person p → a.place = .fixed → a.cause = none →
    a.starts = [{ id := i, kind := .here, holder := .person p, payload := .body .none }] →
    a.ends = [] → a.standsOn = [o.id] →
    a.sender.verifier ∈ (policyFor base s a).ways →
    (signaturesOn Table.v3 s = true →
      ∃ k, a.sender.key = some k ∧ (p, k) ∈ (policyFor base s a).keys) →
    judge Table.v3 base s a = .taken

/-- Laws 17, 21. "By T, a lane's owners may switch on a silence timer with a
set time." No set of owners gains by a shorter timer: an owner act that
changes the timer's setting is taken only on voices that win under the owner
state it replaces. A set that wins can already end any ownership by an owner
act (`anOwnerActIsJudgedByTheStateItLeaves`), and a voice of hers stops her
clock (`herAnswerStopsHerClock`). Claimed for `Table.v3`. -/
def noSetOfOwnersGainsByAShorterTimer : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (x : Id) (os os' : OwnerState),
    judge Table.v3 base s a = .taken →
    ownerState s.started = some (x, os) → os' ∈ statesOf a → os'.timer ≠ os.timer →
    os.family.wins (votersOf a s.started) = true

/-- Law 23. "`:system` owns nothing and holds nothing; it is only the name the
software writes under, and it never writes a fact into a part." No act that is
taken starts an ownership, a permission, a release or a hold on bytes for
`:system`; and no act that `:system` sends starts a row.

**False of the core as it stands.** A holder lends a right to `:system`, as to
any agent, and an act sent under `:system`, which signs in through no way,
then writes a row on it (`LawsPairs.lean`). Stated for `Table.v3`. -/
def systemOwnsNothingAndWritesNoFact : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    (∀ st ∈ a.starts,
      (st.kind = .ownership ∨ st.kind = .given ∨ st.kind = .lent ∨ st.kind = .release ∨
        st.kind = .hold) → st.holder ≠ .system) ∧
    (a.sender.who = .system → ∀ st ∈ a.starts, st.kind ≠ .row)

/-- Law 55 (**pending step 0: law 55**, for a lane that an agent makes for its
person, where the law dropped "as drafts"; **L28**: who gives the right to
make lanes, and where its lend sits). "Who may make a lane is the base's
policy, as data … The base's
owners can narrow it to persons who hold a right given in the base." The one
owner of a lane that is made has signed in, as the base holds it at the point
the making act is judged at; and where the base's policy says so, she holds
the right to make lanes there. `aLaneIsBornWithOneOwner` says who sends the
act. Claimed for `Table.v3`. -/
def whoMayMakeALaneIsThePolicys : Prop :=
  ∀ (base : BaseRecord) (a : Act), judge Table.v3 base {} a = .taken →
    ∀ os ∈ statesOf a, ∀ seat ∈ os.seats,
      seat.person ∈ (policyFor base {} a).signedIn ∧
      ((policyFor base {} a).lanesByRight = true →
        (Party.person seat.person, seat.person) ∈ (policyFor base {} a).makers)

/-- Law 55. "By default any person who has signed in may." A person who has
signed in, through a live sign-in way, makes a lane whose one owner she is,
with any setting of the timer: on a line with nothing in it the act that
starts its "open", her ownership and the first owner state is taken. Where the
base's owners narrowed it, she holds the right. Claimed for `Table.v3`. -/
def aPersonWhoHasSignedInMakesALane : Prop :=
  ∀ (base : BaseRecord) (a : Act) (p : Nat) (i j k : Id) (timer : Option Nat),
    a.sender.who = .person p → a.place = .fixed → a.cause = none →
    a.starts =
      [{ id := i, kind := .lane, holder := .person p, payload := .body .none },
       { id := j, kind := .ownership, holder := .person p, payload := .body .none },
       { id := k, kind := .ownerState, holder := .person p,
         payload := .body (.owners ⟨[⟨j, p, 1⟩], 1, timer, false⟩), slot := some (0, 0) }] →
    a.ends = [] → a.standsOn = [] → i ≠ j → i ≠ k → j ≠ k →
    a.sender.verifier ∈ (policyFor base {} a).ways →
    p ∈ (policyFor base {} a).signedIn →
    ((policyFor base {} a).lanesByRight = true →
      (Party.person p, p) ∈ (policyFor base {} a).makers) →
    judge Table.v3 base {} a = .taken

/-- Law 55. "A lane is born with one owner … nobody else can make it first."
A lane is made once: an act that is taken and starts a lane's "open" does so
on a line that is not made yet, starts one, and leaves the lane open. Claimed
for `Table.v3`. -/
def aLaneIsMadeOnce : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act),
    s.sound = true → judge Table.v3 base s a = .taken →
    (∃ st ∈ a.starts, st.kind = .lane) →
    unmade s.started = true ∧
    (a.starts.filter (fun st => st.kind == .lane)).length = 1 ∧
    openOf (step Table.v3 base s a).1 = .open

/-! ## E. Permissions (laws 24 to 29, 50) -/

/-- Law 24. "Passing a right to another person needs the right to give it,
which a permission carries or not." An act that is taken and gives or lends a
right to a person comes from a right that its sender holds and that carries
the right to give. `noStartExceedsItsSource` says that the new right is no
wider; this says that the source may be passed on at all. Claimed for
`Table.v3`. -/
def passingARightToAPersonNeedsTheRightToGive : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, (st.kind = .given ∨ st.kind = .lent) → st.holder.isPerson = true →
      ∃ it q, it ∈ s.started ∧ st.src = some it.id ∧ it.holder = a.sender.who ∧
        rightOn it a.place = some q ∧ q.give = true

/-- Laws 16, 25. "Agents, runs and stored reactions only borrow." An act that
is taken gives a right, and starts an ownership, only for a person; and what
it lends, a release among it, hangs on the id it comes from. So whatever an
agent, a run or a stored reaction holds falls with its source. Claimed for
`Table.v3`. -/
def agentsRunsAndReactionsOnlyBorrow : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts,
      ((st.kind = .given ∨ st.kind = .ownership) → st.holder.isPerson = true) ∧
      ((st.kind = .lent ∨ st.kind = .release) → st.hangs = true ∧ st.src.isSome = true)

/-- Law 28. "An owner sees, writes and can give on every part of her lane, and
sees every permission in it." While her ownership stands, in a well-made
state, it gives her see, write and the right to give on every part; she may
see every part; and she sees every permission of the line. Claimed for every
well-made state. -/
def anOwnerHoldsEveryPartOfHerLane : Prop :=
  ∀ (l : Line) (o : Item) (p n : Nat),
    l.state.wellMade = true → o ∈ l.state.started → o.kind = .ownership →
    o.holder = .person p → stands l.state.started l.state.ended o.id = true →
    rightOn o (.part n) = some ⟨n, true, true, true⟩ ∧
    maySee l.state (.person p) (.part n) = true ∧
    ∀ it ∈ l.state.started,
      (it.kind = .given ∨ it.kind = .lent ∨ it.kind = .release) →
        it ∈ l.rightsSeenBy (.person p)

/-- Law 28 (**pending step 0: law 52**, which lists "end an ordinary
permission" as a default; **P18**, for the owner's "stands on"). "A permission
can be ended by its holder, by its
giver while the permission she gave it from still stands, by a lender above it
and, if it is an ordinary one, by any one owner." An act that is taken and
ends a permission is sent by its holder; or, for a give, by the holder of the
permission it was given from, which still stands; or by a holder of something
it hangs on, at any depth; or by someone who stands on a live ownership of her
own. `nothingLentEndsItsSource` says less: it lets a giver end a give after
her own permission has ended. Claimed for `Table.v3`. -/
def aPermissionIsEndedByOneOfFour : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (e : Id) (it : Item),
    judge Table.v3 base s a = .taken → e ∈ a.ends → find s.started e = some it →
    it.kind.isRight = true →
    it.holder = a.sender.who ∨
    (it.kind = .given ∧ ∃ g x, it.src = some g ∧ find s.started g = some x ∧
      x.holder = a.sender.who ∧ stands s.started s.ended g = true) ∨
    (∃ j ∈ ancestors s.started true (s.started.length + 1) e,
      ∃ x, find s.started j = some x ∧ x.holder = a.sender.who) ∨
    ownsLive s a

/-- Law 28. "The same four can see it." Whoever ends a permission could see
it: in a well-made line, the permission that a taken act ends is among those
its sender may see. It ties the judge to the read `Line.rightsSeenBy`. Claimed
for `Table.v3`. -/
def whoMayEndAPermissionMaySeeIt : Prop :=
  ∀ (base : BaseRecord) (l : Line) (a : Act) (e : Id) (it : Item),
    l.state.wellMade = true → judge Table.v3 base l.state a = .taken → e ∈ a.ends →
    find l.state.started e = some it → it.kind.isRight = true →
    it ∈ l.rightsSeenBy a.sender.who

/-- Law 28. "The same four can see it." A party sees a permission exactly when
she is one of the four who may end it: she holds it; or it does not hang (a
give) and she holds the permission it was given from, which still stands; or
she holds something it hangs on, at any depth; or she holds an ownership of
the line that is not ended. Nobody else sees it. It says what the read
`Line.rightsSeenBy` gives. Claimed for every line. -/
def aPermissionIsSeenByTheSameFour : Prop :=
  ∀ (l : Line) (who : Party) (it : Item),
    it ∈ l.rightsSeenBy who ↔
      (it ∈ l.state.started ∧ (it.kind = .given ∨ it.kind = .lent ∨ it.kind = .release) ∧
        (it.holder = who ∨
          (it.hangs = false ∧ ∃ g x, it.src = some g ∧ find l.state.started g = some x ∧
            x.holder = who ∧ stands l.state.started l.state.ended g = true) ∨
          (∃ j ∈ ancestors l.state.started true (l.state.started.length + 1) it.id,
            ∃ x, find l.state.started j = some x ∧ x.holder = who) ∨
          (∃ o ∈ l.state.started, o.kind = .ownership ∧ o.holder = who ∧
            o.id ∉ l.state.ended)))

/-- Law 28. "An ownership is ended only by an owner act." An act that is taken
and ends an ownership says an owner state in which that ownership holds no
seat. That such an act takes T, or rests on silence, is
`anActThatTakesTPassesInOneWay`. Claimed for `Table.v3`. -/
def anOwnershipIsEndedOnlyByAnOwnerAct : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (e : Id) (it : Item),
    judge Table.v3 base s a = .taken → e ∈ a.ends → find s.started e = some it →
    it.kind = .ownership →
    ∃ os, startsState a = some os ∧ ∀ seat ∈ os.seats, seat.id ≠ e

/-- Law 29. "See and write are separate rights, per part." A permission gives,
on the one part it names, the rights it says and no other, and on no other
place anything: see without write, and write without see, as it says. Nothing
but an ownership and a permission gives a right: a release gives none. What an
ownership gives is `anOwnerHoldsEveryPartOfHerLane`. Claimed for every
item. -/
def aPermissionIsOnOnePartAndGivesWhatItSays : Prop :=
  ∀ (it : Item) (pl : Place) (q : Right), it.kind ≠ .ownership →
    (rightOn it pl = some q ↔
      ((it.kind = .given ∨ it.kind = .lent) ∧ it.payload = .body (.right q) ∧
        pl = .part q.part))

/-- Laws 25, 29, 35. Who may see: a party may see a place exactly when she
holds a right that carries see on it and that still stands: an ownership or a
permission of her own, started and not ended, up its chain. It is what "may
see" means in every statement here, so it is said once. Claimed for every
state. -/
def whoMaySee : Prop :=
  ∀ (s : State) (who : Party) (pl : Place),
    maySee s who pl = true ↔
      ∃ it ∈ s.started, it.holder = who ∧ stands s.started s.ended it.id = true ∧
        ∃ q, rightOn it pl = some q ∧ q.see = true

/-- Law 29 (**pending P18**, for "and stands on"). "See and write are separate
rights, per part." A row that is taken
comes from a live right that its sender holds and stands on, and that carries
write on the act's own part. See does not back a write, and a right on another
part backs nothing here. That a writer with no see reads nothing of the part
is `aPartIsServedWholeToThoseWhoMaySeeIt`. Claimed for `Table.v3`. -/
def aWriteNeedsTheRightToWrite : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .row →
      ∃ it q, it ∈ s.started ∧ st.src = some it.id ∧ it.id ∈ a.standsOn ∧
        it.holder = a.sender.who ∧ stands s.started s.ended it.id = true ∧
        rightOn it a.place = some q ∧ q.write = true

/-- Laws 50, 52 (**pending step 0: law 52**; **P18**, for "stands on"). "Any
one owner sets the lane's limits"; "by default one owner alone can write the
lane's settings and limits, set and lift stored rules". An act that is taken
and sets a rule, a limit or a setting is sent by someone who stands on a live
ownership of her own. Nobody who only holds a permission sets one. Claimed for
`Table.v3`. -/
def onlyAnOwnerSetsARuleALimitOrASetting : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, (st.kind = .rule ∨ st.kind = .limit ∨ st.kind = .setting) →
      ownsLive s a

/-! ## F. Identity (laws 30 to 33, 56, 58) -/

/-- Laws 21, 32, 53. "A key signature, checked by fixed code, is required for
every act on the fixed path (a voice, an 'I am here' and a challenge among
them) in the base, and in lanes that opt in … the gate checks a signature
against the key the base holds at the point the act is judged at." Where
signatures are on, and for the act that makes a lane with signatures on, an
act on the fixed path that is taken and that the door did not send is sent by
a person and carries a key that the base holds for her at the point the act is
judged at. `aVoiceNeedsAKeyHeldAtTheJudgingPoint` says it of a voice. Claimed
for `Table.v3`. -/
def everyActOnTheFixedPathIsSigned : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    a.place = .fixed → a.sender.who ≠ .system →
    (signaturesOn Table.v3 s = true ∨
      (unmade s.started = true ∧ ∃ os ∈ statesOf a, os.signatures = true)) →
    ∃ p k, a.sender.who = .person p ∧ a.sender.key = some k ∧
      (p, k) ∈ (policyFor base s a).keys

/-- Law 32 (**pending L22**: the base's policy as a place is a session's).
"Every other act is unsigned." The verdict on an act that sits on
a part, or in the base's policy, is the same whatever key it carries. The act
that adds a further key sits in its person's own record and is signed
(law 56, L22): the law's "every other act" does not hold of it. Claimed for
`Table.v3`. -/
def anActOnAPartOrThePolicyIsUnsigned : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (k : Option Nat),
    (a.place.isPart = true ∨ a.place = .policy) →
    judge Table.v3 base s { a with sender := { a.sender with key := k } } =
      judge Table.v3 base s a

/-- Law 33. "Keys belong to a person … Several keys are one voice." Which of
her keys signs changes no verdict: the same act, signed with any two keys that
the base holds for its sender at the point it is judged at, gets the same
verdict. Claimed for `Table.v3`. -/
def severalKeysAreOneVoice : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (p k k' : Nat),
    a.sender.who = .person p →
    (p, k) ∈ (policyFor base s a).keys → (p, k') ∈ (policyFor base s a).keys →
    judge Table.v3 base s { a with sender := { a.sender with key := some k } } =
      judge Table.v3 base s { a with sender := { a.sender with key := some k' } }

/-- Laws 17, 33. "Weight belongs to the owner. Several keys are one voice." An
owner counts once: whether a set of owners wins depends only on who is in it,
not on how often, nor in what order. So two voices of one owner weigh what one
does. Claimed for every weighted family. -/
def anOwnerCountsOnce : Prop :=
  ∀ (ws : List (Nat × Nat)) (T : Nat) (S S' : List Nat),
    (∀ o, o ∈ S ↔ o ∈ S') →
    (Family.weighted ws T).wins S = (Family.weighted ws T).wins S'

/-- Laws 32, 58. "A key revoked in the base stops working in every lane"; "the
base point a door stamps is at most a set distance behind". Under law 58's
third assumption, with its distance `lag`: once the base has moved `lag`
points past the point from which it holds a key no more, no act on the fixed
path that is signed with that key is taken where signatures are on, in any
state of any lane. The distance is data, and the statement holds for every
value of it. Claimed for `Table.v3`. -/
def aRevokedKeyStopsWorkingWithinTheDoorsLag : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (p k n : Nat) (d : Door),
    (∀ m, n ≤ m → (p, k) ∉ (base.at m).keys) →
    base.length - 1 ≤ a.stamp.base + d.lag →
    n + d.lag ≤ base.length - 1 →
    a.sender.who = .person p → a.sender.key = some k →
    a.place = .fixed → signaturesOn Table.v3 s = true →
    judge Table.v3 base s a ≠ .taken

/-- Laws 5, 30, 32, 56. "A key revoked in the base stops working in every
lane"; "revoking it stops sign-ins through it from that point on". The base's
record has a point for the state it began from and one for each act that
arrived, and its newest point is the policy of its line as it stands. That
policy holds a key for a person exactly while the base's line holds one that
is started and not ended, and a sign-in way likewise. So from the point of the
act that ends a key or a way, the base holds it no more;
`aRevokedKeyStopsWorkingWithinTheDoorsLag` and
`anActComesThroughALiveSignInWay` say what follows in a lane. Claimed for
`Table.v3`. -/
def theBasesRecordIsItsLinesPolicy : Prop :=
  (∀ (s : State) (h : List Act),
    (runBase Table.v3 s h).2.length = h.length + 1 ∧
    (runBase Table.v3 s h).2.at h.length = policyOf (runBase Table.v3 s h).1.state) ∧
  (∀ (s : State) (p k : Nat),
    (p, k) ∈ (policyOf s).keys ↔
      ∃ it ∈ s.started, it.kind = .key ∧ it.holder = .person p ∧
        it.payload = .body (.num k) ∧ it.id ∉ s.ended) ∧
  (∀ (s : State) (w : Nat),
    w ∈ (policyOf s).ways ↔
      ∃ it ∈ s.started, it.kind = .signInWay ∧ it.payload = .body (.num w) ∧
        it.id ∉ s.ended)

/-- Laws 17, 34, 56, 57 (**pending L22**, and **step 0: law 57**: the two
places of the base are a session's; **L27**, which would let the making act
start one lend; **L28**, where a lend of the right to make lanes sits). "A
fact sits at `[lane part entity
key]`"; "the base's policy and each person's keys are kinds of their own and
not parts". An act that is taken starts each thing where its kind sits: a row,
a permission, a release, a hold on bytes, a rule, a limit and a setting on a
part; an ownership, an owner state, a lane's "open", a voice, a challenge and
an "I am here" on the fixed path; a piece of the base's policy and a hand of
one in the policy; a key, a right to make lanes and a vault entry in the
record of the person who holds it. And a row sits in a cell.
`theFixedPathIsNotTheSendersChoice` says the second of these. Claimed for
`Table.v3`. -/
def everyKindSitsWhereTheTableSays : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts,
      (st.kind.onAPart = true → ∃ n, a.place = .part n) ∧
      (st.kind.onFixedPath = true → a.place = .fixed) ∧
      (st.kind.inThePolicy = true → a.place = .policy) ∧
      (st.kind.inAPersonsRecord = true → ∃ p, a.place = .person p ∧ st.holder = .person p) ∧
      (st.kind = .row → st.slot.isSome = true)

/-- Laws 28, 56. "… kinds of their own and not parts, so law 28 does not reach
them." No ownership and no permission gives a right on the fixed path, on the
base's policy or on a person's record: a right is on a part. So an owner's
hold on every part of the base is no hold on its policy or on anyone's keys.
Claimed for every item. -/
def noRightReachesThePolicyOrAPersonsRecord : Prop :=
  ∀ (it : Item) (pl : Place), (rightOn it pl).isSome = true → ∃ n, pl = .part n

/-! ## G. Parts and reading (laws 34 to 40) -/

/-- Laws 35, 37. "A part is read whole. Whoever may see it reads all it ever
said"; "the store serves a part only to those who may see it". A person reads
a row exactly when the line has started it and she may see its part now.
Nothing that was ever said in a part she may see is kept from her, and nothing
of a part she may not see is served to her. Claimed for every line. -/
def aPartIsServedWholeToThoseWhoMaySeeIt : Prop :=
  ∀ (l : Line) (p : Nat) (it : Item),
    it ∈ (l.seenBy p).rows ↔
      (it ∈ l.state.started ∧ it.kind = .row ∧ maySee l.state (.person p) it.place = true)

/-- Law 35. "Readers with the same clearance see the same thing." Two persons
who may see the same places read the same rows. Claimed for every line. -/
def readersWithTheSameClearanceSeeTheSame : Prop :=
  ∀ (l : Line) (p q : Nat),
    (∀ pl, maySee l.state (.person p) pl = maySee l.state (.person q) pl) →
    (l.seenBy p).rows = (l.seenBy q).rows

/-- Law 37. "… at any past point. A read of a past point needs see now." A
read of a past point serves a row only to a person who may see its part now;
and after any act, the read of the point before it gives the rows that the
line held then, to exactly those who may see their parts after the act. The
core has no read of a past point; `Line.rowsAt` is one. Claimed for every
line and every table. -/
def aReadOfAPastPointNeedsSeeNow : Prop :=
  ∀ (l : Line) (p k : Nat),
    (∀ it ∈ l.rowsAt p k, maySee l.state (.person p) it.place = true) ∧
    (∀ (t : Table) (base : BaseRecord) (a : Act),
      (l.step t base a).rowsAt p l.state.started.length =
        l.state.started.filter (fun it =>
          it.kind == .row && maySee (l.step t base a).state (.person p) it.place))

/-- Law 37. "The store serves a part only to those who may see it, at every
hop of a read through layers." What a read through layers gives depends only
on the layers that the reader may see: two stacks with the same layers seen
and not seen, and the same rows in the layers she may see, give the same read.
It holds whatever stands in for a layer she may not see: the law does not say
whether the read stops there or skips it. Claimed for every stand-in. -/
def aReadThroughLayersServesOnlyWhatSheMaySee : Prop :=
  ∀ (unseen : RowVal) (xs ys : List (Bool × RowVal)),
    xs.map (·.1) = ys.map (·.1) → xs.filter (·.1) = ys.filter (·.1) →
    readThrough unseen xs = readThrough unseen ys

/-- Laws 37, 38. "Layers are put together at read." The laws of
`(M, ▷, inherit)`: `inherit` is the unit on both sides; putting one row over
another is associative; a stack of layers is read as its top over its rest;
and the read shows the topmost row that is not `inherit`. -/
def theLayersOfARead : Prop :=
  (∀ x : RowVal, RowVal.inherit.over x = x ∧ x.over .inherit = x) ∧
  (∀ x y z : RowVal, (x.over y).over z = x.over (y.over z)) ∧
  (∀ xs ys : List RowVal, readLayers (xs ++ ys) = (readLayers xs).over (readLayers ys)) ∧
  (∀ xs : List RowVal,
    readLayers xs = (xs.find? (fun x => x != .inherit)).getD .inherit)

/-- Law 38. "A fact row has three states: value, hide, inherit." A row is one
of the three, and a read tells them apart: over a value below it, a value
shows itself, `hide` shows nothing, and `inherit` shows the value below. -/
def aRowHasThreeStates : Prop :=
  (∀ v : RowVal, (∃ n, v = .value n) ∨ v = .hide ∨ v = .inherit) ∧
  (∀ n m : Nat,
    (RowVal.over (.value m) (.value n)).shown = some m ∧
    (RowVal.over .hide (.value n)).shown = none ∧
    (RowVal.over .inherit (.value n)).shown = some n)

/-- Law 39. "`:replaces` is optional, names one row of its cell and needs
see." A row that is taken and names a row names a row of its own cell, and its
sender may see the part. So a sender who may not see learns nothing of a cell
by naming a row in it: she is refused whatever it holds. Claimed for
`Table.v3`. -/
def replacesNamesARowOfItsCellAndNeedsSee : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .row → ∀ x, st.replaces = some x →
      (∃ it, find s.started x = some it ∧ it.kind = .row ∧ it.place = a.place ∧
        it.slot = st.slot) ∧
      maySee s a.sender.who a.place = true

/-- Law 39. "Whether a write with it is refused as stale is a rule of its
part, as data. The default: it is refused unless the row it names is the
latest of its cell." In a part that stores no rule of its own on a stale
write, or stores the default itself, a row that is taken and names a row names
the latest row of its cell. What a part's own rule does in its place is
`aTakenRowMeetsEveryRule`. Claimed for `Table.v3`. -/
def aStaleWriteIsRefusedByDefault : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    (∀ it ∈ s.started, ∀ r, it.kind = .rule → it.place = a.place →
      isLatest s.started it = true → it.payload = .body (.rule r) → r.isStale = true →
      r = .stale .latest) →
    ∀ st ∈ a.starts, st.kind = .row → ∀ x, st.replaces = some x →
      ((s.started.filter (fun it =>
        it.kind == .row && it.place == a.place && it.slot == st.slot)).getLast?.map (·.id)) =
        some x

/-- Laws 29, 39 (**pending P18**: the act names the right it stands on).
"Without `:replaces`, both writes are kept and the conflict
is raised." A row that names none is taken whatever its cell holds. Spelled
out: a party that is no stored reaction, and that came through a live sign-in
way, stands on a right of her own that still stands and carries write on a
part, in a line that is not closed. Her act starts one row there, under a new
id, into any cell, naming no row. The limit that was set last in the part and
the base's cap leave room for one more, and no rule that the part stores and
no global rule of the base objects to the row. Then the act is taken. Nothing
is asked of the rows that the cell holds. It is also the plain case of law 29:
a write on the right to write is taken. Claimed for `Table.v3`. -/
def aWriteThatNamesNoRowIsTaken : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (it : Item) (q : Right) (n : Nat) (st : Start)
    (v : RowVal) (d : Option Nat) (b : Option Id),
    openOf s ≠ .closed →
    find s.started it.id = some it → it.holder = a.sender.who →
    stands s.started s.ended it.id = true →
    rightOn it (.part n) = some q → q.write = true →
    a.sender.who ≠ .system → a.sender.who.isReaction = false → a.cause = none →
    a.sender.verifier ∈ (policyFor base s a).ways →
    a.place = .part n → a.starts = [st] → a.ends = [] → a.standsOn = [it.id] →
    st.kind = .row → st.payload = .body (.row v d b) → st.slot.isSome = true →
    st.src = some it.id → st.hangs = false → st.replaces = none →
    (∀ x ∈ s.started, x.id ≠ st.id) →
    (∀ c, (policyFor base s a).cap = some c → countFor Table.v3 s a + 1 ≤ c) →
    (∀ m, s.limitOf a.place = some m → countFor Table.v3 s a + 1 ≤ m) →
    (∀ x ∈ s.started, ∀ r, x.kind = .rule → x.place = a.place →
      x.payload = .body (.rule r) →
      r.objects true st (s.rowsFor a.sender.who a.place) = false) →
    (∀ r ∈ (policyFor base s a).globalRules, r.objects true st none = false) →
    judge Table.v3 base s a = .taken

/-- Law 39 (**pending L29**, for which rows a replacing write supersedes: it
is worked out at read, and `liveRows` is the core's reading of it). "Without
`:replaces`, both writes are kept and the conflict is
raised"; "once taken it supersedes every earlier row of that cell". No meaning
of "stale" objects to a row that names none, for any sender;
`aWriteThatNamesNoRowIsTaken` says that the judge then takes it. And of the
rows of a cell that a read shows as live: a row that names none joins them,
and a row that names one is then the only one. -/
def withoutReplacesBothWritesAreKept : Prop :=
  (∀ (m : Stale) (st : Start) (rows : Option (List Item)),
    st.replaces = none → (Rule.stale m).objects true st rows = false) ∧
  (∀ (rows : List Item) (r x : Item),
    r.replaces = none → (x ∈ liveRows (rows ++ [r]) ↔ x ∈ liveRows rows ∨ x = r)) ∧
  (∀ (rows : List Item) (r : Item),
    r.replaces.isSome = true → liveRows (rows ++ [r]) = [r])

/-- Law 39. "`:based-on` is kept on every act … The code does not check it."
The verdict on an act that stands on no voice is the same whatever
`:based-on` its rows carry, a row that does not exist among them. A voice
agrees to an act's whole content, the `:based-on` of its rows with it, so an
act that takes T is left out. Claimed for `Table.v3`. -/
def theCodeDoesNotCheckBasedOn : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (f : Id → Option Id),
    (∀ i ∈ a.standsOn, (find s.started i).all (fun it => it.kind != .voice) = true) →
    judge Table.v3 base s (a.withBasedOn f) = judge Table.v3 base s a

/-- Law 40. "A refused act is read by its sender and the lane's owners and by
nobody else." A person reads the receipt of an act that is counted to another
person exactly when she holds an ownership of the line that is not ended. For
a person's own act the root person is the sender. For an act of an agent, a
run or a stored reaction the machine gives the receipt to the person at the
root of its lend, which is wider than the law's word and is the first
session's choice. Claimed for every line. -/
def aReceiptIsReadByItsSenderAndTheOwners : Prop :=
  ∀ (l : Line) (p q : Nat) (j : Judged), j ∈ l.record → j.root = .person q →
    (j ∈ (l.seenBy p).receipts ↔
      (p = q ∨ ∃ o ∈ l.state.started,
        o.kind = .ownership ∧ o.holder = .person p ∧ o.id ∉ l.state.ended))

/-- Laws 36, 40. "What judges a writer is hers to learn, whether she sees the
part or not: … the point she was judged at." When the line judges an act of a
person, taken or refused, she reads its receipt, and the receipt carries the
point the act was judged at. Claimed for every table. -/
def herReceiptCarriesThePointSheWasJudgedAt : Prop :=
  ∀ (t : Table) (base : BaseRecord) (l : Line) (a : Act) (p : Nat) (v : Verdict),
    a.sender.who = .person p → l.answer t base a = .judged v →
    ⟨a, v, judgingPoint t l.state a, .person p⟩ ∈ ((l.step t base a).seenBy p).receipts

/-- Law 36. "What judges a writer is hers to learn, whether she sees the part
or not: its limits, its rules that look only at the act." What the read
`Line.hersToLearn` gives of a part is what the refusers are given of it for an
act there: its limit, and those of its rules that look only at the act. It
gives her no rule that reads the part, no row and no count. Claimed for
`Table.v3`. -/
def whatJudgesAWriterIsHersToLearn : Prop :=
  ∀ (l : Line) (a : Act),
    l.hersToLearn Table.v3 a.place =
      ((viewOf Table.v3 l.state a).limit,
       (viewOf Table.v3 l.state a).rules.filter Rule.actOnly)

/-! ## H. Reactions (laws 41 to 45) -/

/-- Laws 42, 45. "A person is never held back by this." An act that carries no
cause and is not a stored reaction's gets, from the line, the answer it would
get if no cause were ever checked: no release is asked of a person, an agent
or a run. Claimed for `Table.v3`. -/
def aPersonIsNeverHeldBack : Prop :=
  ∀ (base : BaseRecord) (l : Line) (a : Act),
    a.cause = none → a.sender.who.isReaction = false →
    l.answer Table.v3 base a = l.answer { Table.v3 with causes := false } base a

/-- Laws 43, 44 (**pending section L**: "finer counts", and "the mechanisms
for laws 43 and 44"). "One count applies to every party … What a person's
agents, runs and stored reactions do counts against her, the person at the
root of the lend, per part"; "no shared pool exists that one party can drain
for the others". An act that the line takes and that starts a row or a
permission is held against what the acts counted to the same root person have
started in that part: that count, with what the act starts, is within the
limit in force.

**False of the core as it stands.** The judge counts a thing to the root of
the right it was written under, and holds an act against the count of its
sender's own root. The two differ for a person who borrows, and for an agent
that stands on rights from two lenders: neither is ever limited, and what they
write uses up the lender's count (`LawsPairs.lean`). Stated for
`Table.v3`. -/
def oneCountAppliesToEveryParty : Prop :=
  ∀ (base : BaseRecord) (s : State) (h : List Act) (a : Act) (n : Nat),
    answerAfter Table.v3 base s h a = .judged .taken →
    (∃ st ∈ a.starts, st.kind = .row ∨ st.kind = .given ∨ st.kind = .lent) →
    limitInForce (viewOf Table.v3 (run Table.v3 base s h).state a).limit
      (policyFor base (run Table.v3 base s h).state a).cap = some n →
    (run Table.v3 base s h).countedTo
        (actRoot a (run Table.v3 base s h).state.started) a.place +
      (a.starts.filter (fun st =>
        st.kind == .row || st.kind == .given || st.kind == .lent)).length ≤ n

/-- Law 44 (**pending section L**: "the mechanisms for laws 43 and 44"; the
ceiling in `Table.v3` is a session's). "A chain of lends has a maximum length
too: its number is data in the base's policy, under a ceiling in the code."
Whatever the ceiling is, an act that is taken and lends a right, a release
among them, makes a chain of lends no longer than the ceiling, and no longer
than the number in the base's policy at the point the act is judged at, where
the policy holds one. Claimed for the table of the third pass with every
ceiling. -/
def aChainOfLendsHasAMaximum : Prop :=
  ∀ (c : Nat) (base : BaseRecord) (s : State) (a : Act),
    judge (v3WithMaxChain c) base s a = .taken →
    ∀ st ∈ a.starts, (st.kind = .lent ∨ st.kind = .release) →
      ∃ it ∈ s.started, st.src = some it.id ∧
        chainLength s.started it.id + 1 ≤ c ∧
        ∀ n, (policyFor base s a).maxLends = some n → chainLength s.started it.id + 1 ≤ n

/-! ## I. Beside the lines (laws 46 to 48) -/

/-- Law 46. "Reading the bytes needs see on the fact that names them." A party
who reads the bytes of a hold may see the part that the hold sits in. Claimed
for every line with what sits beside it. -/
def readingBytesNeedsSee : Prop :=
  ∀ (ι : Type) (w : World ι) (who : Party) (hold : Id) (b : List Nat),
    w.read who hold = some b →
    ∃ it, find w.line.state.started hold = some it ∧
      maySee w.line.state who it.place = true

/-- Laws 46, 47. "A hold on bytes is per part and is made only by uploading
them: naming a digest gives nothing"; "the writer of bytes that an agent or a
run uploaded is the person at the root of its lend". An act that is taken and
starts a hold starts, in the same act and so in the same part, the row that
names the bytes by their digest; and the hold is held by the root person the
act is counted to. Claimed for `Table.v3`. -/
def aHoldIsMadeOnlyByUploading : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .hold →
      st.holder = actRoot a s.started ∧
      ∃ row ∈ a.starts, row.kind = .row ∧ st.src = some row.id ∧
        ∃ v d b, row.payload = .body (.row v (some d) b)

/-- Law 46. "Naming a digest gives nothing"; "bytes uploaded for a refused act
start no hold". Bytes are kept only for a hold that a taken act starts, with
the bytes that came with that act: whatever is beside the line after an act
was there before it, or came with this act, which the line took and which
started that hold. Claimed for every table. -/
def bytesAreKeptOnlyForATakenUpload : Prop :=
  ∀ (ι : Type) (t : Table) (base : BaseRecord) (fold : ι → Judged → ι) (w : World ι)
    (x : Act × List Nat) (b : Id × List Nat),
    b ∈ (World.step t base fold w x).bytes →
    b ∈ w.bytes ∨
      (w.line.answer t base x.1 = .judged .taken ∧ b.2 = x.2 ∧
        ∃ st ∈ x.1.starts, st.kind = .hold ∧ st.id = b.1)

/-- Law 47. "Erasing one hold never removes another, in another part or in
another lane." The bytes of a hold that is not ended, and that an act does not
end by name, are still beside the line after the act. Claimed for every
table. -/
def erasingOneHoldRemovesNoOther : Prop :=
  ∀ (ι : Type) (t : Table) (base : BaseRecord) (fold : ι → Judged → ι) (w : World ι)
    (x : Act × List Nat) (b : Id × List Nat),
    b ∈ w.bytes → b.1 ∉ w.line.state.ended → b.1 ∉ x.1.ends →
    b ∈ (World.step t base fold w x).bytes

/-- Laws 47, 48, 52 (**pending step 0: law 52**). "The writer can erase her
own bytes, and the lane's owners can erase anyone's by T"; "a person erases
her own entry in the vault, and the base's owners can erase another's by T".
An act that is taken and ends a hold on bytes or a vault entry is sent by its
holder, or cites voices that win. Claimed for `Table.v3`. -/
def bytesAndAVaultEntryAreErasedByTheirPersonOrByT : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (e : Id) (it : Item),
    judge Table.v3 base s a = .taken → e ∈ a.ends → find s.started e = some it →
    (it.kind = .hold ∨ it.kind = .vault) →
    it.holder = a.sender.who ∨
    ∃ x os, ownerState s.started = some (x, os) ∧
      os.family.wins (votersOf a s.started) = true

/-! ## J. Limits (laws 49 to 51) -/

/-- Law 49 (**pending P18**: what an act stands on is counted). "The code
holds ceilings on one act." An act that starts, ends and stands on more things
than the code's ceiling is never taken, in any state and for any data. The
ceiling on one act is one number here. The law's ceiling on one turn, and the
flood that a door turns away, are outside a judge. Claimed for every
table. -/
def anActOverTheCeilingIsRefused : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (a : Act),
    t.code.maxAct < a.starts.length + a.ends.length + a.standsOn.length →
    judge t base s a ≠ .taken

/-- Law 50. "A setting above the cap is kept and not refused." The verdict on
an act that only sets limits does not read the base's cap: two records of the
base that differ, at the point the act is judged at, only in the cap give it
the same verdict. Claimed for `Table.v3`. -/
def aSettingAboveTheCapIsKept : Prop :=
  ∀ (base base' : BaseRecord) (s : State) (a : Act),
    (∀ st ∈ a.starts, st.kind = .limit) → a.ends = [] →
    { policyFor base s a with cap := none } = { policyFor base' s a with cap := none } →
    judge Table.v3 base s a = judge Table.v3 base' s a

/-- Laws 36, 50, 51 (**pending section L**: "finer counts … and what a limit
may count"). "The code holds no lifetime total for a lane"; "every
control that a verdict reads … belongs to one part". An act is refused in a
limit's name only by data: the limit that was set last in its own place, or
the base's cap at the point it is judged at, and the count that the judge
holds for it has passed that number. With neither set, no count refuses
anything, and a limit of another part refuses nothing here. Claimed for
`Table.v3`. -/
def theCodeHoldsNoLifetimeTotal : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .refused .limit →
    ∃ n, n < countFor Table.v3 s a + a.starts.length ∧
      (s.limitOf a.place = some n ∨ (policyFor base s a).cap = some n)

/-! ## The dual game and silence (laws 17, 18, 21; `LAWS.md` section L, "who
could then block every change") -/

/-- Laws 17, 18; section L. Who can block: in a monotone family, a set of
owners blocks every change exactly when it meets every winning set of owners.
A veto player is an owner who blocks alone. Claimed for every monotone
family. -/
def whoCanBlock : Prop :=
  ∀ (F : Family) (B : List Nat), F.Monotone →
    (F.blockers.wins B = true ↔
      ∀ S, F.wins S = true → (∀ o ∈ S, o ∈ F.owners) → ∃ o ∈ S, o ∈ B)

/-- Law 17; section L. For weights, who can block is one number: where the
owners can reach T, a set blocks exactly when its weight reaches the whole
weight less T, plus 1. Claimed for every weighted family that can reach its
T. -/
def theBlockersOfWeightsAreANumber : Prop :=
  ∀ (ws : List (Nat × Nat)) (T : Nat) (B : List Nat),
    T ≤ weightOf ws (ws.map (·.1)) →
    (Family.weighted ws T).blockers.wins B = decide (blockersT ws T ≤ weightOf ws B)

/-- Law 17; section L. The blockers of the blockers are the winning sets
again. Claimed for every weighted family. -/
def theBlockersOfTheBlockersAreTheWinners : Prop :=
  ∀ (ws : List (Nat × Nat)) (T : Nat) (S : List Nat),
    (Family.weighted ws T).blockers.blockers.wins S = (Family.weighted ws T).wins S

/-- Laws 18, 21. Vetoes are kept by a removal: in a monotone family, a set
that blocks every change still blocks after a removal by silence, as long as
one of its owners remains. So an owner who could block alone can still block
alone. Claimed for every monotone family. -/
def vetoesAreKeptByARemoval : Prop :=
  ∀ (F : Family) (out B : List Nat), F.Monotone → F.blockers.wins B = true →
    (∃ o ∈ B, o ∈ F.owners ∧ o ∉ out) →
    (F.silence out).blockers.wins B = true

/-- Law 21. Removing two sets one after the other is removing their union: the
owners who remain are the same, and the same sets win. The result does not
depend on the order. `severalAreRemovedInOneAct` shows that what may be
removed does. Claimed for every family. -/
def removingTwoSetsIsRemovingTheirUnion : Prop :=
  ∀ (F : Family) (out₁ out₂ S : List Nat),
    ((F.silence out₁).silence out₂).owners = (F.silence (out₁ ++ out₂)).owners ∧
    ((F.silence out₁).silence out₂).wins S = (F.silence (out₁ ++ out₂)).wins S

/-! ## Non-escalation (laws 17, 21, 22, 24, 32, 52, 53, 56)

No set of owners whose voices do not win, with any agents, runs or reactions
they lend to, gets an act that takes T taken, changes another person's key, or
puts off a removal by silence. It is said of every history of every line that
begins well, and of every sender: an agent, a run and a stored reaction are
senders like any other here, so whatever a set of owners lends to is
covered. -/

/-- Laws 17, 21, 22, 24, 32, 52, 53, 56 (**pending step 0: law 52**, **L24**,
**section L**, "the three defaults of law 53", and **P18**, as
`anActThatTakesTPassesInOneWay` is). Three parts.

1. An act that takes T is taken only on voices that their owners sent
   themselves: each voice it cites is live, agrees to this very act, was given
   under the owner state that is current, and is held by the person of a seat
   of that state, and the record holds a taken act that this person sent and
   that started it. And those owners win, or the act is a removal by silence
   and they reach the lower number. So a set of owners that does not win gets
   no such act taken, whoever sends for them.
2. Nobody adds a key for another person: an act that is taken and starts a key
   starts it for its own sender. Revoking another's key takes T, and is in the
   first part.
3. Nobody puts off a removal by silence: once an owner's time has run out,
   under any setting of the timer and at any point, it has still run out after
   any act that she did not send herself. Changing the timer's setting is an
   owner act, and is in the first part.

Claimed for `Table.v3`. -/
def nonEscalation : Prop :=
  inEveryLine (fun base l a =>
    l.answer Table.v3 base a = .judged .taken →
      (takesT l.state a = true →
        backedByTheirOwners l (judgingPoint Table.v3 l.state a) a) ∧
      (∀ st ∈ a.starts, st.kind = .key → st.holder = a.sender.who)) ∧
  (∀ (base : BaseRecord) (l : Line) (a : Act) (timer : Option Nat) (now : Stamp) (d : Nat),
    a.sender.who ≠ .person d →
    timedOut Table.v3 l.state.started timer now d = true →
    timedOut Table.v3 (l.step Table.v3 base a).state.started timer now d = true)

/-! ## Non-interference (laws 7, 13, 35, 36, 39, 40, 43, 45, 46)

One theorem: two histories that differ only in what others wrote into parts
that a person may not see give her the same reads and the same verdicts on her
own acts. Its parts are the six obligations that the laws carry, each a
statement of its own:

1. law 7, a clock for each part: `anActIsJudgedAtTheLaterOfItsStampAndItsPlace`
   and `aTakenActWritesOnlyAtItsOnePlace`;
2. law 13, a rule read through what the sender may see:
   `aRuleReadsItsPartThroughWhatTheSenderMaySee`;
3. law 39, `:replaces` needs see: `replacesNamesARowOfItsCellAndNeedsSee`;
4. laws 36, 40 and 43, numbers for each part and each root person:
   `theCodeHoldsNoLifetimeTotal`, `aReceiptIsReadByItsSenderAndTheOwners`,
   and `oneCountAppliesToEveryParty`, which the core breaks;
5. law 45, stored code writes where it read: `aReactionWritesWhereItsCauseSat`
   and `aReleaseIsAPersonsToAReaction`, in `Statements.lean`;
6. law 46, holds for each part: `readingBytesNeedsSee`,
   `bytesAreKeptOnlyForATakenUpload`, `verdictsIgnoreBytesAndIndexes`.

**The blanket form is false.** A writer who may not see a part is judged at
the later of her own stamp and the part's clock, and other people's writes
move that clock. Her receipt carries the point (law 40), and law 36 says that
the point she was judged at is hers to learn. That is the one thing let
through, and it is named in the statement: her verdict is the same *where the
later of her own stamp and the clock of her act's own place is the same*,
which by law 7 is the point she is judged at. The statement says it with the
law's words and not with the core's `judgingPoint`, so a core that judged her
at another point, the clock of another part among it, would break it.
`theWriterWhoCannotSee` and `herReceiptTellsThePartsClock` are the histories
in which the two points differ. -/

/-- Laws 7, 13, 35, 36, 39, 40, 43, 45, 46 (**pending P18**: the ids that her
act names are what it stands on, among others; **section L**, "finer counts",
for which rows are counted to her). Take two histories of one line
from a well-made state. Let them differ only in what others wrote into parts
that the person `p` may not see, and in the clocks of those parts
(`Line.alikeFor`): rows that are not counted to her, and holds on bytes that
are not hers. Then:

- she reads the same: the same rows and the same receipts, the same
  permissions, and for every part the same limit and the same rules that look
  only at the act;
- any act of her own, which carries no cause and names nothing that is hidden
  from her, gets the same answer from both lines, if the later of its own
  stamp and the clock of its own place is the same in both. For an act on a
  place she may see, on the fixed path among them, that always holds: the
  hypothesis keeps those clocks the same.

What the hypothesis keeps the same is more than she may see: every permission,
every rule, limit and setting, and the whole fixed path. So the statement says
what the content of a part she may not see cannot do; it does not say that her
verdict depends only on what she may see. The judge reads, for her act, the
rules of the part that read the part, her count there, and the chain of lends
above her permission, and no law says that she may learn them. Claimed for
`Table.v3`. -/
def nonInterference : Prop :=
  ∀ (base : BaseRecord) (s : State) (h₁ h₂ : List Act) (p : Nat),
    s.wellMade = true →
    Line.alikeFor p (run Table.v3 base s h₁) (run Table.v3 base s h₂) = true →
    (run Table.v3 base s h₁).seenBy p = (run Table.v3 base s h₂).seenBy p ∧
    (run Table.v3 base s h₁).rightsSeenBy (.person p) =
      (run Table.v3 base s h₂).rightsSeenBy (.person p) ∧
    (∀ pl, (run Table.v3 base s h₁).hersToLearn Table.v3 pl =
      (run Table.v3 base s h₂).hersToLearn Table.v3 pl) ∧
    ∀ a : Act, a.sender.who = .person p → a.cause = none →
      (run Table.v3 base s h₁).state.namesNothingHidden p a = true →
      (run Table.v3 base s h₂).state.namesNothingHidden p a = true →
      a.stamp.later (reachedOf (run Table.v3 base s h₁).state a.place) =
        a.stamp.later (reachedOf (run Table.v3 base s h₂).state a.place) →
      answerAfter Table.v3 base s h₁ a = answerAfter Table.v3 base s h₂ a

end Machine.Laws

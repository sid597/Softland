import Machine.LawsDefs

namespace Machine.Laws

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
        removesBySilence s.started s.sent (judgingPoint Table.v3 s a) a os)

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
    Backed a s.started s.sent s.ended (judgingPoint Table.v3 s a) (signInsFor Table.v3 base s a)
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
    Backed a s.started s.sent s.ended (judgingPoint Table.v3 s a) (signInsFor Table.v3 base s a)
      Table.v3 = true →
    a.starts.length + a.ends.length + a.standsOn.length ≤ Table.v3.code.maxAct →
    removesBySilence s.started s.sent (judgingPoint Table.v3 s a) a os →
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
    removesBySilence s.started s.sent (judgingPoint Table.v3 s a) a os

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
            (h ++ [a])).state.started (run Table.v3 base (State.lane seats T stateId laneId timer₀ signatures)
            (h ++ [a])).state.sent timer now p =
        timedOut Table.v3
          (run Table.v3 base (State.lane seats T stateId laneId timer₀ signatures)
            h).state.started (run Table.v3 base (State.lane seats T stateId laneId timer₀ signatures)
            h).state.sent timer now p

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
      timedOut Table.v3 (step Table.v3 base s a).1.started (step Table.v3 base s a).1.sent timer now p = false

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
        (Party.person seat.person, seat.person) ∈ ((policyFor base {} a).makers.map (·.2)))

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
         payload := .body (.owners { seats := [⟨j, p, 1⟩], T := 1, timer := timer, signatures := false }), slot := some (0, 0) }] →
    a.ends = [] → a.standsOn = [] → i ≠ j → i ≠ k → j ≠ k →
    a.sender.verifier ∈ (policyFor base {} a).ways →
    p ∈ (policyFor base {} a).signedIn →
    ((policyFor base {} a).lanesByRight = true →
      (Party.person p, p) ∈ ((policyFor base {} a).makers.map (·.2))) →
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

end Machine.Laws

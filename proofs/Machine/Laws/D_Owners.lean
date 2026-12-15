import Machine.LawsDefs

namespace Machine.Laws

/-! ## D. Owners — the fixed path (laws 16 to 23, 52, 53, 55) -/

/-- A well-made state stays well made. A helper for the statements below that
ask it of a state: the ids differ, each item has the shape its kind lasts by,
what hangs comes from an earlier ownership or permission, the owner states sit
in one slot, and the owner state says who owns.

**False of the frozen core** (break of stage 2, `b4a`): in the base, the owners
hand the global rules to D by T and she lends the hand to her own agent (laws
22, 24, 60): taken, and the lend hangs on a hand, which `hangsOnEarlier` does
not allow. The fix is `hangsOnEarlier`'s, for the next edition. Stated for
`Table.v3`. -/
def aWellMadeStateStaysWellMade : Prop :=
  ∀ s : State, s.wellMade = true →
    everyStateReached Table.v3 s (fun st => st.wellMade = true)

/-- A state that is reached: a run under `Table.v3` from a well-begun first
state (well made, no voice given yet) that has at most one "open". The
statements that a hand-made well-made state breaks are said of these (the
break of stage 2: `wellMade` does not say where a voice sits, who holds it, or
that there is one "open"). -/
def reachedLane (base : BaseRecord) (s : State) : Prop :=
  ∃ (s₀ : State) (h : List Act), s₀.wellBegun = true ∧
    (s₀.started.filter (fun it => it.kind == .lane)).length ≤ 1 ∧
    s = (run Table.v3 base s₀ h).state

/-- Law 16 (fourth pass, Q14). "Only a person is an owner. She must have
signed in first … In the base, and in a lane that has opted in to signatures,
she must hold a key when she is seated." An act that is taken and starts an ownership starts it for a person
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

/-- Law 17 (fourth pass, Q11 row 3). "The owner state holds the seats, T, the
silence timer's setting, whether signatures are on, how voices are counted,
law 53's three voice defaults and what stops a challenged owner's clock, each
as a value." An owner state that a taken act starts is the owner state after
it, every value as the act said it: the code adds, drops and fixes none.
Claimed for `Table.v3`. -/
def theOwnerStateIsWhatTheActSays : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (os' : OwnerState),
    judge Table.v3 base s a = .taken → statesOf a = [os'] →
    ∃ y, ownerState (step Table.v3 base s a).1.started = some (y, os')

/-- Laws 17, 21. "The owner act … names the owner state it was written against,
and is refused if that state has changed since. A challenge or an 'I am here'
does not change that state." Only an act that starts an owner state changes
the owner state, under every table. And under `Table.v3` an act that is taken
and changes it is the making of the lane, or an act that takes T and stands on
the owner state that was current. With `anActThatTakesTPassesInOneWay`, no
challenge, "I am here" or other act changes it without T. -/
def onlyAnOwnerActChangesTheOwnerState : Prop :=
  (∀ (t : Table) (base : BaseRecord) (s : State) (a : Act),
    (∀ st ∈ a.starts, st.kind ≠ .ownerState) →
    ownerState (step t base s a).1.started = ownerState s.started) ∧
  (∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ownerState (step Table.v3 base s a).1.started ≠ ownerState s.started →
    unmade s.started = true ∨
      (takesT s a = true ∧ ∃ x os, ownerState s.started = some (x, os) ∧ x ∈ a.standsOn))

/-- Laws 17, 20, 22, 47, 48, 52, 53 (the pending marks of run 2 are answered:
law 52's three rules by Q3, law 53's three defaults by Q11 and Q16, "stands on"
by Q1, law 59). "Two acts pass only when the voices behind them reach T";
"closing takes T"; "every act that takes T passes in one way … It is taken
only if the live voices that name it reach T, or the lower number of law 21
for a removal by silence." An act that takes T (`takesT`: the owner act and
the close; the erasing of another's bytes or vault entry; a change to a piece
of the base's policy with no hand of it, and the handing of a piece; the
revoking of another's key), or that ends an ownership, in a well-made state,
is taken only if it starts no voice of its own, and every voice it cites is
live, agrees to this act's place, starts and ends, was given under the owner
state that is current where voices die with their state (law 53's default),
hangs on an ownership that holds a seat of that state and is held by that
seat's person; and the owners behind the voices win, or the act is a removal
by silence (`removesBySilence`, said without the core's own check). Said of a
reached state. It leaves out only an act that changes a piece of the policy
on a lent hand of that piece (`takesT` reads only a hand itself, so it counts
that act as one that takes T: `standsOnHandOf`'s fault, for the next edition).
It adds the owners' leave for a new first key (law 56, Q14: by T), which
`takesT` leaves out. Claimed for
`Table.v3`. -/
def anActThatTakesTPassesInOneWay : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act),
    reachedLane base s → judge Table.v3 base s a = .taken →
    ¬ (∃ it ∈ stood a s.started, ∃ k, it.kind = .lent ∧ it.payload = .body (.piece k) ∧
        ((∃ st ∈ a.starts, st.kind = k) ∨
          ∃ e ∈ a.ends, ∃ y, find s.started e = some y ∧ y.kind = k)) →
    (takesT s a = true ∨ (∃ st ∈ a.starts, st.kind = .keyLeave) ∨
      ∃ e ∈ a.ends, ∃ it, find s.started e = some it ∧ it.kind = .ownership) →
    ∃ x os, ownerState s.started = some (x, os) ∧
      (∀ st ∈ a.starts, (bodyOf st).isSome = true) ∧
      (∀ v ∈ citedVoices a s.started,
        stands s.started s.ended v.id = true ∧ v.hangs = true ∧
        (∃ u, v.payload = .names (contentOf a) u ∧ (os.voiceDiesWithState = true → u = some x)) ∧
        ∃ seat ∈ os.seats, v.src = some seat.id ∧ v.holder = .person seat.person) ∧
      (os.family.wins (votersOf a s.started) = true ∨
        removesBySilence s.started s.sent (judgingPoint Table.v3 s a) a os)

/-- Law 53 (Q13). "A voice is used up by the one act it lets through, whoever
sends that act: once that act is taken, the voice counts for nothing more."
Once an act that starts or ends something is taken, no act with the same
content (what a voice agrees to: place, starts, ends) is taken after it, by
anyone, after any history. So the voices for it let nothing else through.
Claimed for `Table.v3`. -/
def aVoiceIsUsedUpByTheActItLetsThrough : Prop :=
  ∀ (base : BaseRecord) (s : State) (a b : Act) (h : List Act),
    s.wellMade = true → judge Table.v3 base s a = .taken → (a.starts ≠ [] ∨ a.ends ≠ []) →
    contentOf b = contentOf a →
    judge Table.v3 base (run Table.v3 base (step Table.v3 base s a).1 h).state b ≠ .taken

/-- Laws 21, 53 (the pending marks of run 2 are answered: law 53's three
defaults by Q11 and Q16, "stands on" by Q1). "A voice is an act of its own, by
one owner … A voice is kept with the owner state it was given under … it
cannot be lent" (the last a default, `voiceLent`). An act that is taken and
starts a voice does so in a line with an owner state; the voice hangs on a
live ownership and is held by that ownership's holder; it names the owner
state it is given under, which is an owner state of the line; and where the
owner state says a voice cannot be lent (the default), its sender is its
holder and stands on that ownership herself. So nobody gives another owner's
voice, and no agent, run or stored reaction gives one unless the lane chose
it. Said of a reached state (a prover found it false of a hand-made state
whose owner state reads as none). Claimed for `Table.v3`. -/
def aVoiceIsItsOwnersOwnAct : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act),
    reachedLane base s → judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .voice →
      ∃ x os, ownerState s.started = some (x, os) ∧ st.hangs = true ∧
      (∃ o ∈ s.started, st.src = some o.id ∧ o.kind = .ownership ∧ st.holder = o.holder ∧
        stands s.started s.ended o.id = true ∧
        (os.voiceLent = false → a.sender.who = o.holder ∧ o.id ∈ a.standsOn)) ∧
      ∃ c y, st.payload = .names c (some y) ∧ ∃ it ∈ s.started, it.id = y ∧ it.kind = .ownerState

/-- Law 53 (the pending mark of run 2 is answered by Q11 and Q16). "Its owner
can take it back before the act lands" and, by the default that a voice cannot
be lent, nobody else. Where the owner state says a voice cannot be lent, only
its holder ends a voice. That she can is `herVoiceIsTakenBack`. Claimed for
`Table.v3`. -/
def onlyItsOwnerTakesAVoiceBack : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (e : Id) (it : Item) (x : Id) (os : OwnerState),
    ownerState s.started = some (x, os) → os.voiceLent = false →
    judge Table.v3 base s a = .taken → e ∈ a.ends → find s.started e = some it →
    it.kind = .voice → it.holder = a.sender.who

/-- Law 53, the other half. "Its owner can take it back before the act lands."
Where the owner state says so (the default), a person's act on the fixed path
that only ends a live voice of hers, through a live sign-in way and signed
where signatures are on, is taken: in an open lane and a closed one, whatever
the rules and limits. Said of a reached state. Claimed for `Table.v3`. -/
def herVoiceIsTakenBack : Prop :=
  ∀ (base : BaseRecord) (s : State) (p : Nat) (v : Item) (a : Act) (x : Id) (os : OwnerState),
    reachedLane base s → ownerState s.started = some (x, os) → os.voiceTakenBack = true →
    find s.started v.id = some v → v.kind = .voice → v.place = .fixed → v.holder = .person p →
    stands s.started s.ended v.id = true →
    a.sender.who = .person p → a.place = .fixed → a.cause = none →
    a.starts = [] → a.ends = [v.id] → a.standsOn = [] →
    a.sender.verifier ∈ (policyFor base s a).ways →
    (signaturesOn Table.v3 s = true →
      ∃ k, a.sender.key = some k ∧ (p, k) ∈ (policyFor base s a).keys) →
    judge Table.v3 base s a = .taken

/-- What an owner act is, as law 17 says it: it starts one owner state `os'`,
held by its sender, into the owner state's slot, naming the state `x` it was
written against; besides that it starts only new ownerships (fresh ids, no
source, no slot) and ends only live ownerships; and it states the whole change
(`seatsAccount`: every seat is a live ownership it keeps or one it starts, and
every live ownership is a seat or is ended). Said of the act, not of `Backed`. -/
def anOwnerActAsSaid (s : State) (a : Act) (x : Id) (os' : OwnerState) : Prop :=
  statesOf a = [os'] ∧ (a.starts.filter (fun st => st.kind == .ownerState)).length = 1 ∧
  (∃ i, ({ id := i, kind := .ownerState, holder := a.sender.who,
           payload := .body (.owners os'), slot := some (0, 0), replaces := some x } : Start) ∈
        a.starts) ∧
  (∀ st ∈ a.starts, st.kind = .ownerState ∨
    (st.kind = .ownership ∧ st.payload = .body .none ∧ st.slot = none ∧ st.hangs = false ∧
      st.src = none ∧ st.replaces = none)) ∧
  (a.starts.map (·.id)).Nodup ∧ (∀ st ∈ a.starts, ∀ it ∈ s.started, it.id ≠ st.id) ∧
  a.ends.Nodup ∧
  (∀ e ∈ a.ends, ∃ it, find s.started e = some it ∧ it.kind = .ownership ∧
    stands s.started s.ended e = true) ∧
  seatsAccount a s.started s.ended os' = true

/-- The voices behind an act on the fixed path, as law 53 says them, and its
sender as laws 30 and 32 ask: a person who holds a seat of the owner state
`os` (id `x`), through a live sign-in way, signed where signatures are on;
the act stands on `x` and on voices only, each live, held by a seat's person,
hanging on that seat's ownership, and agreeing to this act's content under
`x`. Said without `Backed`. -/
def votedAsSaid (base : BaseRecord) (s : State) (a : Act) (x : Id) (os : OwnerState) : Prop :=
  a.place = .fixed ∧ a.cause = none ∧
  (∃ p, a.sender.who = .person p ∧ (∃ seat ∈ os.seats, seat.person = p) ∧
    (signaturesOn Table.v3 s = true →
      ∃ k, a.sender.key = some k ∧ (p, k) ∈ (policyFor base s a).keys)) ∧
  a.sender.verifier ∈ (policyFor base s a).ways ∧
  ∃ vs, a.standsOn = x :: vs ∧ (x :: vs).Nodup ∧
    ∀ v ∈ vs, ∃ it, find s.started v = some it ∧ it.kind = .voice ∧
      stands s.started s.ended v = true ∧ it.hangs = true ∧
      it.payload = .names (contentOf a) (some x) ∧
      ∃ seat ∈ os.seats, it.src = some seat.id ∧ it.holder = .person seat.person

/-- Law 18. "An owner act is judged by the state it leaves, in every lane
alike … Whether one owner's voice is needed for every change is the owners'
own choice of weights and T. The code holds no rule on it." (The pending mark
of run 2, whether starting an ownership needs the new owner's own voice, is
answered by this law's own words: the code holds no rule.) An owner act as law
17 says it (`anOwnerActAsSaid`), in a well-made line that is not closed, within
the ceiling, whose voices are as law 53 says them (`votedAsSaid`) and win
under the current owner state, is taken whenever the state it leaves meets
laws 17 and 18 and each owner it adds meets law 16. The code refuses it for
nothing else: no veto of one owner, no rule on whose voice is in. Laws 17 and
18 are said without the core's own check (`OwnerState.meetsLaws17And18`).
Claimed for `Table.v3`. -/
def anOwnerActIsJudgedByTheStateItLeaves : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (x : Id) (os os' : OwnerState),
    reachedLane base s → ownerState s.started = some (x, os) → openOf s ≠ .closed →
    a.starts.length + a.ends.length + a.standsOn.length ≤ Table.v3.code.maxAct →
    anOwnerActAsSaid s a x os' → votedAsSaid base s a x os →
    os.family.wins (votersOf a s.started) = true →
    os'.meetsLaws17And18 = true →
    (∀ st ∈ a.starts, st.kind = .ownership →
      ∃ p, st.holder = .person p ∧ p ∈ (policyFor base s a).signedIn ∧
        ((inBase Table.v3 s.started = true ∨ os'.signatures = true) →
          ∃ k, (p, k) ∈ (policyFor base s a).keys)) →
    judge Table.v3 base s a = .taken

/-- Law 19. "A lane limit applies only to ordinary writes into parts and to
the giving of permissions … Neither applies to anything else: the fixed path
…" An act that is refused in a limit's name sits on a part and starts a row or
a permission. (False of the core of run 2; edition 2 reaches only acts placed
in a part.)

**False of the frozen core** (break of stage 2, `b1`): with part 5's limit at
0, D's narrowing of her own permission to see alone, which only takes away
(law 26), is refused `.limit`: the table gives `narrowing` level 2. The fix is
the table's, for the next edition. Stated for `Table.v3`. -/
def aLimitAppliesOnlyToWritesAndGives : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .refused .limit →
    (∃ n, a.place = .part n) ∧
    ∃ st ∈ a.starts,
      st.kind = .row ∨ st.kind = .given ∨ st.kind = .lent ∨ st.kind = .release

/-- Laws 19, 55. "The making of a lane is judged by the base's policy
(law 55); nothing else on a fixed path is." Only an act that starts a lane's
"open", on a line that is not made yet, is refused in the name of the base's
policy on who may make a lane. And the verdict on any other act on the fixed
path does not move with what the policy says of caps, global rules and who
may make lanes: two bases that differ only there judge it alike, whatever the
name of a refusal. (The sign-in ways, keys and persons are law 19's own
exception: the sign-in check still applies.) Claimed for `Table.v3`. -/
def onlyTheMakingOfALaneIsJudgedByThePolicy : Prop :=
  (∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .refused .policy →
    unmade s.started = true ∧ ∃ st ∈ a.starts, st.kind = .lane) ∧
  (∀ (base base' : BaseRecord) (s : State) (a : Act),
    a.place = .fixed → ¬ (unmade s.started = true ∧ ∃ st ∈ a.starts, st.kind = .lane) →
    (∀ n, ∃ c g l, base'.at n =
      { base.at n with cap := c, globalRules := g, lanesByRight := l }) →
    judge Table.v3 base' s a = judge Table.v3 base s a)

/-- Laws 19, 20, 21 (L24 answered by the fourth pass of laws 22 and 52: a
hand is ended by its holder or one owner; L28 is the owners' own, law 52's
list: that the ending of a hand of the policy, and of a right to make lanes,
only takes away). "An act that only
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
closed after every history, under every table; and under `Table.v3` no act
opens it again: every "open" a closed lane that is reached ever holds is ended.
Claimed for every table, and for `Table.v3`. -/
def aClosedLaneStaysClosed : Prop :=
  (∀ (t : Table) (base : BaseRecord) (s : State) (h : List Act),
    openOf s = .closed → openOf (run t base s h).state = .closed) ∧
  (∀ (base : BaseRecord) (s : State) (h : List Act),
    reachedLane base s → openOf s = .closed →
    ∀ it ∈ (run Table.v3 base s h).state.started, it.kind = .lane →
      it.id ∈ (run Table.v3 base s h).state.ended)

/-- Laws 19, 20 (L23 answered by the fourth pass of law 20, with Q15). "A
closed lane … still takes acts that only take away … with the voices that an
erase by T needs. Removal by silence still works in it, and its owners may
still switch the silence timer on, by T; nothing else changes its owners."
What a closed lane does not take: an act that is taken in a closed, well-made
lane starts only challenges, "I am here"s and voices, and a voice only for an
act that only takes away, for a removal by silence, or for switching the timer
on; unless it is itself a removal by silence or switches the timer on. It ends
no "open", and no ownership unless it is a removal by silence. So it takes no
row, no new permission, no rule, limit or setting, and no other owner act, nor
a voice for one.

**False of the frozen core** (break of stage 2, `b7`): a closed lane takes a
voice for an act that ends the owner state (or a challenge, or an "I am
here"): `contentLevel` puts an end that nobody can make at level 0. The fix is
`contentLevel`'s, for the next edition. Stated for `Table.v3`. -/
def whatAClosedLaneTakes : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act),
    s.wellMade = true → openOf s = .closed → judge Table.v3 base s a = .taken →
    (∀ st ∈ a.starts, st.kind = .challenge ∨ st.kind = .here ∨
      (st.kind = .voice ∧ ∃ c u, st.payload = .names c u ∧
        ((c.starts = [] ∧ ∀ e ∈ c.ends, ∀ it, find s.started e = some it →
            it.kind.endsFreely = true) ∨
          silentShape s.started c = true ∨ timerOnShape s.started c = true)) ∨
      (st.kind = .ownerState ∧
        (isRemovalBySilence s (judgingPoint Table.v3 s a) a ∨
          timerOnShape s.started (contentOf a) = true))) ∧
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

/-- Laws 20, 21 (L23 answered by the fourth pass of law 20). "Once her time
has run out, an owner act may remove her, and any other owner whose time has
run out, without their voices"; "removal by silence still works in it". An
owner act as law 17 says it, whose voices are as law 53 says them, that is a
removal by silence and within the ceiling, is taken in an open lane and in a
closed one, in a well-made line, if the owner state it is written against
meets laws 17 and 18 and it leaves an owner. Said without `Backed`, so a core
that dropped the removal by silence from its check of T would break it.
Claimed for `Table.v3`. -/
def aRemovalBySilenceIsTaken : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (x : Id) (os os' : OwnerState),
    reachedLane base s → ownerState s.started = some (x, os) → os.meetsLaws17And18 = true →
    a.starts.length + a.ends.length + a.standsOn.length ≤ Table.v3.code.maxAct →
    anOwnerActAsSaid s a x os' → votedAsSaid base s a x os →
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

/-- Law 21 (L32 answered in the core of edition 2: a challenge reaches only
the ownership she holds now; "stands on" by Q1). "Any one owner may challenge
another. Nobody else may." An act that is taken and starts a challenge is sent
by someone who stands on a live ownership of her own, against another person,
who holds a seat of the current owner state. That she can is
`anOwnerMayChallengeAnother`. Claimed for `Table.v3`. -/
def onlyAnOwnerChallengesAnother : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .challenge →
      ownsLive s a ∧
      ∃ p, st.payload = .body (.person p) ∧ a.sender.who ≠ .person p ∧
        ∃ x os, ownerState s.started = some (x, os) ∧ ∃ seat ∈ os.seats, seat.person = p

/-- Law 21, the other half. "Any one owner may challenge another." While her
ownership stands and is a seat of the owner state, in a well-made line, a
challenge of hers against another person who holds a seat, through a live
sign-in way and signed where signatures are on, is taken: in an open lane and
a closed one, whatever the timer, the rules and the limits. Claimed for
`Table.v3`. -/
def anOwnerMayChallengeAnother : Prop :=
  ∀ (base : BaseRecord) (s : State) (p q : Nat) (o : Item) (a : Act) (i x : Id) (os : OwnerState),
    s.wellMade = true → ownerState s.started = some (x, os) →
    find s.started o.id = some o → o.kind = .ownership → o.holder = .person p →
    stands s.started s.ended o.id = true → (∃ seat ∈ os.seats, seat.person = q) → p ≠ q →
    (∀ it ∈ s.started, it.id ≠ i) →
    a.sender.who = .person p → a.place = .fixed → a.cause = none →
    a.starts = [{ id := i, kind := .challenge, holder := .person p, payload := .body (.person q) }] →
    a.ends = [] → a.standsOn = [o.id] →
    a.sender.verifier ∈ (policyFor base s a).ways →
    (signaturesOn Table.v3 s = true →
      ∃ k, a.sender.key = some k ∧ (p, k) ∈ (policyFor base s a).keys) →
    judge Table.v3 base s a = .taken

/-- Law 21 (L32 answered in the core of edition 2: a challenge reaches
only the ownership she holds now; its payload still names a person). "A challenge against an
owner already challenged changes nothing."
In a lane, once a challenge against an owner is open, no act of anybody else
changes when her time runs out, whatever the timer is set to: not a second
challenge, and nothing else. Said of every history of a lane from its first
state, where the owner state then holds law 53's default that a voice cannot
be lent (where a lane chose otherwise, a voice of hers sent by her agent stops
her clock: break `b8`). Claimed for `Table.v3`. -/
def aSecondChallengeChangesNothing : Prop :=
  ∀ (base : BaseRecord) (seats : List Seat) (T : Nat) (stateId laneId : Id)
    (timer₀ : Option Nat) (signatures : Bool) (h : List Act) (a : Act) (p : Nat),
    a.sender.who ≠ .person p →
    (ownerState (run Table.v3 base (State.lane seats T stateId laneId timer₀ signatures)
      h).state.started).all (fun y => !y.2.voiceLent) = true →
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

/-- Law 21 (Q4). "Any taken act of hers on the fixed path stops the clock: an
'I am here' …, a voice of hers, a challenge, an owner act or a close that she
sends, or the taking back of a voice of hers. This is the default of a setting
of the owner state." Where the owner state, before and after, holds that
default, and law 53's default that a voice cannot be lent (where a lane chose
otherwise, a voice of another's that she sends on a lend stops nothing of hers:
break `b9`), after a taken act of hers on the fixed path no challenge against her
is open: her time has not run out, whatever the timer and the point. And an
act on a part, hers or anyone's, taken or not, changes nothing of her clock.
What else does not stop it is the fifth part of `nonEscalation` (section T).
Said of a reached state.

**False of the frozen core** (D's fifth prover, `herAnswerStopsHerClock_false`):
her ending, on the fixed path, of a lend to her own agent is taken and does not
stop her clock; `stoppedBySent` counts a list of kinds, not every act of hers.
In `next-edition.md`. Stated for `Table.v3`. -/
def herAnswerStopsHerClock : Prop :=
  (∀ (base : BaseRecord) (s : State) (a : Act) (p : Nat) (x : Id) (os : OwnerState),
    reachedLane base s →
    ownerState s.started = some (x, os) → os.stops = FixedAct.all → os.voiceLent = false →
    (ownerState (step Table.v3 base s a).1.started).all (fun y => y.2.stops == FixedAct.all) = true →
    judge Table.v3 base s a = .taken → a.sender.who = .person p → a.place = .fixed →
    ∀ (timer : Option Nat) (now : Stamp),
      timedOut Table.v3 (step Table.v3 base s a).1.started (step Table.v3 base s a).1.sent timer now p = false) ∧
  (∀ (base : BaseRecord) (s : State) (a : Act) (p n : Nat), reachedLane base s → a.place = .part n →
    ∀ (timer : Option Nat) (now : Stamp),
      timedOut Table.v3 (step Table.v3 base s a).1.started (step Table.v3 base s a).1.sent timer now p =
        timedOut Table.v3 s.started s.sent timer now p)

/-- Laws 19, 21 (P18 answered by Q1: the act names the ownership it stands
on). "An 'I am here', which nothing can refuse while she is an owner"; "an
owner may send an 'I am here' whether the timer is on or off".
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
taken starts for `:system` an ownership, a permission (given, lent, release,
hand), a hold on bytes, a voice, a key, a right to make lanes or a vault entry;
and no act that `:system` sends starts a row. (False of the core of run 2;
edition 2 refuses a lend and a hand to `:system`.)

**False of the frozen core** (break of stage 2, `b2`): in the base, owner A
starts in her own record a right to make lanes held by `:system`: taken.
`payloadOk` asks nothing of a maker's holder. The fix is the core's, for the
next edition. Stated for `Table.v3`. -/
def systemOwnsNothingAndWritesNoFact : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    (∀ st ∈ a.starts,
      (st.kind = .ownership ∨ st.kind = .given ∨ st.kind = .lent ∨ st.kind = .release ∨
        st.kind = .hand ∨ st.kind = .hold ∨ st.kind = .voice ∨ st.kind = .key ∨
        st.kind = .maker ∨ st.kind = .vault) → st.holder ≠ .system) ∧
    (a.sender.who = .system → ∀ st ∈ a.starts, st.kind ≠ .row)

/-- Law 55 (step 0's mark answered by Q6; L28 is the owners' own, law 52's
list). "Who may make a lane is the base's policy, as data … The base's owners
can narrow it to persons who hold a right given in the base. A lane is born
with one owner: the person who made it, or the person whose agent made it …
The making act … lends nothing." An act that is taken and makes a lane starts
one owner state with one seat and no lend; the owner has signed in, as the
base holds it at the point the making act is judged at; she sent the act, or
it was sent by an agent whom the base holds as making lanes for her; and where
the base's policy says so, she holds the right to make lanes there.

**False of the frozen core** (break of stage 2): a base record that holds the
row `(:system, 4)` or `(person 2, 4)` lets `:system` or person 2 make a lane
whose owner is person 4; `mayMake` asks no agent. Not checked whether a base
that is reached holds such a row. Stated for `Table.v3`. -/
def whoMayMakeALaneIsThePolicys : Prop :=
  ∀ (base : BaseRecord) (a : Act), judge Table.v3 base {} a = .taken →
    (∃ os, statesOf a = [os] ∧ os.seats.length = 1) ∧
    (∀ st ∈ a.starts, st.kind ≠ .lent) ∧
    ∀ os ∈ statesOf a, ∀ seat ∈ os.seats,
      seat.person ∈ (policyFor base {} a).signedIn ∧
      (a.sender.who = .person seat.person ∨
        ∃ n, a.sender.who = .agent n ∧
          (Party.agent n, seat.person) ∈ ((policyFor base {} a).makers.map (·.2))) ∧
      ((policyFor base {} a).lanesByRight = true →
        (Party.person seat.person, seat.person) ∈ ((policyFor base {} a).makers.map (·.2)))

/-- Law 55. "By default any person who has signed in may." "The making act may
also say the lane's settings." A person who has signed in, through a live
sign-in way, makes a lane whose one owner she is, with any weight and T that
meet law 17, and any setting of the timer, signatures and the voice defaults:
on a line with nothing in it the act that starts its "open", her ownership and
the first owner state is taken. Where the lane is born with signatures on,
she holds a key and signs with it (law 16). Where the base's owners narrowed
it, she holds the right. Claimed for `Table.v3`. -/
def aPersonWhoHasSignedInMakesALane : Prop :=
  ∀ (base : BaseRecord) (a : Act) (p w : Nat) (i j k : Id) (os : OwnerState),
    os.seats = [⟨j, p, w⟩] → 1 ≤ os.T → os.T ≤ w →
    a.sender.who = .person p → a.place = .fixed → a.cause = none →
    a.starts =
      [{ id := i, kind := .lane, holder := .person p, payload := .body .none },
       { id := j, kind := .ownership, holder := .person p, payload := .body .none },
       { id := k, kind := .ownerState, holder := .person p,
         payload := .body (.owners os), slot := some (0, 0) }] →
    a.ends = [] → a.standsOn = [] → i ≠ j → i ≠ k → j ≠ k →
    a.sender.verifier ∈ (policyFor base {} a).ways →
    p ∈ (policyFor base {} a).signedIn →
    (os.signatures = true →
      ∃ key, a.sender.key = some key ∧ (p, key) ∈ (policyFor base {} a).keys) →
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

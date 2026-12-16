import Machine.LawsDefs
import Machine.NextAct

namespace Machine.Laws

/-! ## D. Owners — the fixed path (laws 16 to 23, 52, 53, 55)

Run 4 (stage 3, the mend). Every statement is said of `Table.v5`, the table of
the fifth pass (made ids on), or of the table as a parameter where it holds of
every table. A verdict is said of the next act at a reached line,
`nextActAt Table.v5 b l a` (`NextAct.lean`: the base with the act at its own
position, or a lane under the base's record as it then stands, laws 3, 5, 7);
a state is said with `Reached Table.v5 s` (`Reached.lean`). Run 3's local form
`reachedLane` gives way to them (K262). An act is read by the gate with its
made ids (`Table.v5.idsOf a`, law 54): where a statement speaks of the ids an
act starts, it says them of `Table.v5.idsOf a`. -/

/-- A well-made state stays well made: every state the machine reaches is well
made (the ids differ, each item has the shape its kind lasts by, what hangs
comes from an earlier ownership or permission, the owner states sit in one
slot, the owner state says who owns). Run 3 said it of every well-made state
and every history from it; a hand-made state broke it (K262). Run 3's break
`b4a` (a hand lent to her own agent, laws 22, 24, 60) is cause C2, mended in
edition 3 (`hangsOnEarlier`). It is `everyReachedStateIsWellMade Table.v5`. -/
def aWellMadeStateStaysWellMade : Prop :=
  ∀ s : State, Reached Table.v5 s → s.wellMade = true

/-- Law 16 (fourth pass, Q14). "Only a person is an owner. She must have
signed in first … In the base, and in a lane that has opted in to signatures,
she must hold a key when she is seated." The next act at a reached line, if
taken, starts an ownership only for a person who has signed in, as the base
holds it at the point the act is judged at; and in the base, or where an owner
state that the act says has signatures on, the base holds a key for her at
that point. The base's first owner is in what the deploy writes (law 23). -/
def onlyAPersonIsAnOwner : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    ∀ st ∈ a.starts, st.kind = .ownership →
      ∃ p, st.holder = .person p ∧ p ∈ (policyFor b l.state a).signedIn ∧
        ((inBase Table.v5 l.state.started = true ∨ ∃ os ∈ statesOf a, os.signatures = true) →
          ∃ k, (p, k) ∈ (policyFor b l.state a).keys)

/-- Law 17. "Each owner's voice has a weight of at least 1." In every owner
state of a reached state every weight is at least 1. Run 3's hypothesis on the
first state goes: the deploy's owner state meets laws 17 and 18 (`Deploy.ok`),
and a lane starts empty. Claimed for `Table.v5` and `Table.page`. -/
def everyWeightIsAtLeastOne : Prop :=
  ∀ t ∈ [Table.v5, Table.page], ∀ s : State, Reached t s →
    ∀ x os, ownerState s.started = some (x, os) → ∀ seat ∈ os.seats, 1 ≤ seat.weight

/-- Law 17. "The owner act, which states the whole change at once: each
ownership it keeps, ends or starts, by its id." In every reached state the
seats of the owner state are exactly the live ownerships, each held by the
seat's person. -/
def theOwnerStateSaysWhoOwns : Prop :=
  ∀ s : State, Reached Table.v5 s → s.ownersAsSaid = true

/-- Law 17 (fourth pass, Q11 row 3). "The owner state holds the seats, T, the
silence timer's setting, whether signatures are on, how voices are counted,
law 53's three voice defaults and what stops a challenged owner's clock, each
as a value." An owner state that the next act at a reached line starts, if the
act is taken, is the owner state after it, every value as the act said it: the
code adds, drops and fixes none. -/
def theOwnerStateIsWhatTheActSays : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (os' : OwnerState), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken → statesOf a = [os'] →
    ∃ y, ownerState (step Table.v5 b l.state a).1.started = some (y, os')

/-- Laws 17, 21. "The owner act … names the owner state it was written against,
and is refused if that state has changed since. A challenge or an 'I am here'
does not change that state." Only an act that starts an owner state changes
the owner state: said of every table and every state, since the law's "a
challenge or an 'I am here' does not change that state" is said of the act
alone, whatever state it meets. And at a reached line an act that is taken and
changes it is the making of the lane, or an act that takes T (`takesT`) and
stands on the owner state that was current. -/
def onlyAnOwnerActChangesTheOwnerState : Prop :=
  (∀ (t : Table) (base : BaseRecord) (s : State) (a : Act),
    (∀ st ∈ a.starts, st.kind ≠ .ownerState) →
    ownerState (step t base s a).1.started = ownerState s.started) ∧
  (∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    ownerState (step Table.v5 b l.state a).1.started ≠ ownerState l.state.started →
    unmade l.state.started = true ∨
      (takesT l.state a = true ∧ ∃ x os, ownerState l.state.started = some (x, os) ∧ x ∈ a.standsOn))

/-- Laws 17, 20, 22, 47, 48, 52, 53, 56 (law 52's three rules by Q3, law 53's
three defaults by Q11 and Q16, "stands on" by Q1, law 59, the owners' leave
for a new first key by Q14). "Two acts pass only when the voices behind them
reach T"; "closing takes T"; "every act that takes T passes in one way … It is
taken only if the live voices that name it reach T, or the lower number of law
21 for a removal by silence." The next act at a reached line that takes T
(`takesT`: the owner act and the close; the erasing of another's bytes or
vault entry; a change to a piece of the base's policy by one who stands on no
hand of it, a hand lent to her own agent read as its hand; the handing of a
piece; the revoking of another's key; the owners' leave for a new first key
and its ending), or that ends an ownership, is taken only if it starts no
voice of its own, and every voice it cites is live, agrees to this act's
place, starts and ends, was given under the owner state that is current where
voices die with their state (law 53's default), hangs on an ownership that
holds a seat of that state and is held by that seat's person; and the owners
behind the voices win, or the act is a removal by silence (`removesBySilence`,
said without the core's own check). K308: run 3's own clauses (the lent hand,
the key leave) are `takesT`'s now (edition 3, `LawsDefs`). -/
def anActThatTakesTPassesInOneWay : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    (takesT l.state a = true ∨
      ∃ e ∈ a.ends, ∃ it, find l.state.started e = some it ∧ it.kind = .ownership) →
    ∃ x os, ownerState l.state.started = some (x, os) ∧
      (∀ st ∈ a.starts, (bodyOf st).isSome = true) ∧
      (∀ v ∈ citedVoices a l.state.started,
        stands l.state.started l.state.ended v.id = true ∧ v.hangs = true ∧
        (∃ u, v.payload = .names (contentOf (Table.v5.idsOf a)) u ∧
          (os.voiceDiesWithState = true → u = some x)) ∧
        ∃ seat ∈ os.seats, v.src = some seat.id ∧ v.holder = .person seat.person) ∧
      (os.family.wins (votersOf a l.state.started) = true ∨
        removesBySilence l.state.started l.state.sent (judgingPoint Table.v5 l.state a) a os)

/-- The line after `a` and then `h`, each act at the same base record `b`
(laws 3, 5: a lane runs under the base's newest record). -/
def Line.after (b : BaseRecord) (l : Line) (h : List Act) : Line :=
  h.foldl (Line.step Table.v5 b) l

/-- Law 53 (Q13). "A voice is used up by the one act it lets through, whoever
sends that act: once that act is taken, the voice counts for nothing more."
Once the next act at a reached line is taken by the line and starts or ends
something, no later act at that line with the same content (what a voice
agrees to: place, starts, ends, as the gate reads them) is taken by the line,
by anyone, after any history at the line. So the voices for it let nothing
else through. "Taken" is the line's answer (`Line.answer`: the record is read
before the judge, laws 2, 54), not the judge's verdict alone: stage 3's break
(an act under an id the line already holds is judged taken but answered
`.used`, and the line does not move) is mended so (remend, run 4). -/
def aVoiceIsUsedUpByTheActItLetsThrough : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a c : Act) (h : List Act), nextActAt Table.v5 b l a →
    l.answer Table.v5 b a = .judged .taken → (a.starts ≠ [] ∨ a.ends ≠ []) →
    contentOf (Table.v5.idsOf c) = contentOf (Table.v5.idsOf a) →
    nextActAt Table.v5 b (Line.after b (l.step Table.v5 b a) h) c →
    (Line.after b (l.step Table.v5 b a) h).answer Table.v5 b c ≠ .judged .taken

/-- Laws 21, 53 (law 53's three defaults by Q11 and Q16, "stands on" by Q1).
"A voice is an act of its own, by one owner … A voice is kept with the owner
state it was given under … it cannot be lent" (the last a default,
`voiceLent`). The next act at a reached line that is taken and starts a voice
is an act of its own: the voice is all it starts, and it ends nothing (run 4,
after neon's break 8: without this a core that took a voice and an "I am
here" in one act kept the statement). It does so in a line with an owner
state; the voice hangs on a live ownership and
is held by that ownership's holder; it names the owner state it is given
under, which is an owner state of the line; and where the owner state says a
voice cannot be lent (the default), its sender is its holder and stands on
that ownership herself. -/
def aVoiceIsItsOwnersOwnAct : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    ∀ st ∈ a.starts, st.kind = .voice →
      a.starts = [st] ∧ a.ends = [] ∧
      ∃ x os, ownerState l.state.started = some (x, os) ∧ st.hangs = true ∧
      (∃ o ∈ l.state.started, st.src = some o.id ∧ o.kind = .ownership ∧ st.holder = o.holder ∧
        stands l.state.started l.state.ended o.id = true ∧
        (os.voiceLent = false → a.sender.who = o.holder ∧ o.id ∈ a.standsOn)) ∧
      ∃ c y, st.payload = .names c (some y) ∧
        ∃ it ∈ l.state.started, it.id = y ∧ it.kind = .ownerState

/-- Law 53 (Q11, Q16). "Its owner can take it back before the act lands" and,
by the default that a voice cannot be lent, nobody else. Where the owner state
says a voice cannot be lent, only its holder ends a voice, at a reached line.
That she can is `herVoiceIsTakenBack`. -/
def onlyItsOwnerTakesAVoiceBack : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (e : Id) (it : Item) (x : Id) (os : OwnerState),
    nextActAt Table.v5 b l a →
    ownerState l.state.started = some (x, os) → os.voiceLent = false →
    judge Table.v5 b l.state a = .taken → e ∈ a.ends → find l.state.started e = some it →
    it.kind = .voice → it.holder = a.sender.who

/-- Law 53, the other half. "Its owner can take it back before the act lands."
Where the owner state says so (the default), the next act at a reached line,
a person's act on the fixed path that only ends a live voice of hers, through
a live sign-in way and signed where signatures are on, is taken: in an open
lane and a closed one, whatever the rules and limits. -/
def herVoiceIsTakenBack : Prop :=
  ∀ (b : BaseRecord) (l : Line) (p : Nat) (v : Item) (a : Act) (x : Id) (os : OwnerState),
    nextActAt Table.v5 b l a →
    ownerState l.state.started = some (x, os) → os.voiceTakenBack = true →
    find l.state.started v.id = some v → v.kind = .voice → v.place = .fixed →
    v.holder = .person p → stands l.state.started l.state.ended v.id = true →
    a.sender.who = .person p → a.place = .fixed → a.cause = none →
    a.starts = [] → a.ends = [v.id] → a.standsOn = [] →
    a.sender.verifier ∈ (policyFor b l.state a).ways →
    (signaturesOn Table.v5 l.state = true →
      ∃ k, a.sender.key = some k ∧ (p, k) ∈ (policyFor b l.state a).keys) →
    judge Table.v5 b l.state a = .taken

/-- What an owner act is, as law 17 says it, of the act as the gate reads it
(`Table.v5.idsOf a`, law 54): it starts one owner state `os'`, held by its
sender, into the owner state's slot, naming the state `x` it was written
against; besides that it starts only new ownerships (no source, no slot) and
ends only live ownerships; and it states the whole change (`seatsAccount`:
every seat is a live ownership it keeps or one it starts, by its made id, and
every live ownership is a seat or is ended). Said of the act, not of
`Backed`. -/
def anOwnerActAsSaid (s : State) (a : Act) (x : Id) (os' : OwnerState) : Prop :=
  statesOf a = [os'] ∧ (a.starts.filter (fun st => st.kind == .ownerState)).length = 1 ∧
  (∃ i, ({ id := i, kind := .ownerState, holder := a.sender.who,
           payload := .body (.owners os'), slot := some (0, 0), replaces := some x } : Start) ∈
        a.starts) ∧
  (∀ st ∈ a.starts, st.kind = .ownerState ∨
    (st.kind = .ownership ∧ st.payload = .body .none ∧ st.slot = none ∧ st.hangs = false ∧
      st.src = none ∧ st.replaces = none)) ∧
  (∀ st ∈ (Table.v5.idsOf a).starts, ∀ it ∈ s.started, it.id ≠ st.id) ∧
  a.ends.Nodup ∧
  (∀ e ∈ a.ends, ∃ it, find s.started e = some it ∧ it.kind = .ownership ∧
    stands s.started s.ended e = true) ∧
  seatsAccount (Table.v5.idsOf a) s.started s.ended os' = true

/-- The voices behind an act on the fixed path, as law 53 says them, and its
sender as laws 30 and 32 ask: a person who holds a seat of the owner state
`os` (id `x`), through a live sign-in way, signed where signatures are on;
the act stands on `x` and on voices only, each live, held by a seat's person,
hanging on that seat's ownership, and agreeing to this act's content (as the
gate reads it) under `x`. Said without `Backed`. -/
def votedAsSaid (base : BaseRecord) (s : State) (a : Act) (x : Id) (os : OwnerState) : Prop :=
  a.place = .fixed ∧ a.cause = none ∧
  (∃ p, a.sender.who = .person p ∧ (∃ seat ∈ os.seats, seat.person = p) ∧
    (signaturesOn Table.v5 s = true →
      ∃ k, a.sender.key = some k ∧ (p, k) ∈ (policyFor base s a).keys)) ∧
  a.sender.verifier ∈ (policyFor base s a).ways ∧
  ∃ vs, a.standsOn = x :: vs ∧ (x :: vs).Nodup ∧
    ∀ v ∈ vs, ∃ it, find s.started v = some it ∧ it.kind = .voice ∧
      stands s.started s.ended v = true ∧ it.hangs = true ∧
      it.payload = .names (contentOf (Table.v5.idsOf a)) (some x) ∧
      ∃ seat ∈ os.seats, it.src = some seat.id ∧ it.holder = .person seat.person

/-- Law 18. "An owner act is judged by the state it leaves, in every lane
alike … Whether one owner's voice is needed for every change is the owners'
own choice of weights and T. The code holds no rule on it." The next act at a
reached line that is not closed, an owner act as law 17 says it
(`anOwnerActAsSaid`), within the ceiling, whose voices are as law 53 says
them (`votedAsSaid`) and win under the current owner state, is taken whenever
the state it leaves meets laws 17 and 18 and each owner it adds meets law 16.
The code refuses it for nothing else. And the other way (run 4, after neon's
break 1): the next act at a reached line that is taken leaves only such
states, so every owner state it starts has T of at least 1 (law 17), every
weight at least 1, owners who can reach T, and, with two or more owners, none
who reaches T alone (law 18), each person counted once. Without this half a
core that took an owner state of T 1 over two owners, or of T 99, kept the
statement. Laws 17 and 18 are said without the core's own check
(`lawfulState`), by `OwnerState.meetsLaws17And18` of `LawsDefs`. -/
def anOwnerActIsJudgedByTheStateItLeaves : Prop :=
  (∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    ∀ os' ∈ statesOf a, os'.meetsLaws17And18 = true) ∧
  ∀ (b : BaseRecord) (l : Line) (a : Act) (x : Id) (os os' : OwnerState),
    nextActAt Table.v5 b l a →
    ownerState l.state.started = some (x, os) → openOf l.state ≠ .closed →
    a.starts.length + a.ends.length + a.standsOn.length ≤ Table.v5.code.maxAct →
    anOwnerActAsSaid l.state a x os' → votedAsSaid b l.state a x os →
    os.family.wins (votersOf a l.state.started) = true →
    os'.meetsLaws17And18 = true →
    (∀ st ∈ a.starts, st.kind = .ownership →
      ∃ p, st.holder = .person p ∧ p ∈ (policyFor b l.state a).signedIn ∧
        ((inBase Table.v5 l.state.started = true ∨ os'.signatures = true) →
          ∃ k, (p, k) ∈ (policyFor b l.state a).keys)) →
    judge Table.v5 b l.state a = .taken

/-- Law 19. "A lane limit applies only to ordinary writes into parts and to
the giving of permissions … Neither applies to anything else: the fixed path
…" The next act at a reached line, if refused in a limit's name, sits on a
part and starts a row or a permission. Run 3's break `b1` (a narrowing to see
alone refused `.limit`) is cause C14, mended in edition 3. -/
def aLimitAppliesOnlyToWritesAndGives : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .refused .limit →
    (∃ n, a.place = .part n) ∧
    ∃ st ∈ a.starts,
      st.kind = .row ∨ st.kind = .given ∨ st.kind = .lent ∨ st.kind = .release

/-- Laws 19, 55. "The making of a lane is judged by the base's policy
(law 55); nothing else on a fixed path is." At a reached line, only an act
that starts a lane's "open", on a line that is not made yet, is refused in the
name of the base's policy on who may make a lane. And the verdict on any other
act on the fixed path does not move with what the policy says of caps, global
rules and who may make lanes: two base records that differ only there judge it
alike. The second half is said of every state: "nothing else … is [judged by
the policy]" speaks of what the verdict reads, whatever the state. (The
sign-in ways, keys and persons are law 19's own exception.) -/
def onlyTheMakingOfALaneIsJudgedByThePolicy : Prop :=
  (∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .refused .policy →
    unmade l.state.started = true ∧ ∃ st ∈ a.starts, st.kind = .lane) ∧
  (∀ (base base' : BaseRecord) (s : State) (a : Act),
    a.place = .fixed → ¬ (unmade s.started = true ∧ ∃ st ∈ a.starts, st.kind = .lane) →
    (∀ n, ∃ c g l, base'.at n =
      { base.at n with cap := c, globalRules := g, lanesByRight := l }) →
    judge Table.v5 base' s a = judge Table.v5 base s a)

/-- Laws 19, 20, 21 (L24 answered by the fourth pass of laws 22 and 52; L28 is
the owners' own, law 52's list). "An act that only takes away (the ending of a
permission, the erasing of bytes or of a vault entry, the revoking of a key)";
"an 'I am here', which nothing can refuse". An act that starts nothing but
"I am here"s, challenges, and voices for acts that only take away, and that
ends only permissions, releases, holds on bytes, voices, keys, hands, rights to
make lanes and vault entries, is at level 0, whatever point it is judged at.
Said of every state: the law names these acts by what they do ("only takes
away"), not by where they arrive. An end takes away only a thing that is
there, and a voice is for an act that takes something away: the end of an id
the state does not hold, and a voice for an act that starts and ends nothing,
do not only take away (law 20; the core's mend B12b). Stage 3's break (both
met the hypothesis and are at level 1) is mended so (remend, run 4). -/
def whatOnlyTakesAwayIsAtLevelZero : Prop :=
  ∀ (s : State) (now : Stamp) (a : Act),
    (∀ st ∈ a.starts, st.kind = .here ∨ st.kind = .challenge ∨
      (st.kind = .voice ∧ ∃ c u, st.payload = .names c u ∧ c.starts = [] ∧ c.ends ≠ [] ∧
        ∀ e ∈ c.ends, ∃ it, find s.started e = some it ∧ it.kind.endsFreely = true)) →
    (∀ e ∈ a.ends, ∃ it, find s.started e = some it ∧ it.kind.endsFreely = true) →
    a.level Table.v5 s.started = 0 ∧ levelAt Table.v5 s now a = 0

/-- Law 20. "The base never closes." Every reached line of the base is the
base: it holds no "open" and is not a lane waiting to be made. -/
def theBaseNeverCloses : Prop :=
  ∀ (b : BaseRecord) (l : Line), ReachedBase Table.v5 b l →
    isBase l.state.started = true ∧ unmade l.state.started = false

/-- Laws 17, 20. "The close, which closes the lane for good." A closed lane is
closed after every history, under every table, from every state ("for good"
is said of every history after the close, so of every state it leaves); and
at a reached closed lane no act opens it again: every "open" it ever holds,
after any history under its base record, is ended. -/
def aClosedLaneStaysClosed : Prop :=
  (∀ (t : Table) (base : BaseRecord) (s : State) (h : List Act),
    openOf s = .closed → openOf (run t base s h).state = .closed) ∧
  (∀ (b : BaseRecord) (l : Line) (h : List Act),
    ReachedLane Table.v5 b l → openOf l.state = .closed →
    ∀ it ∈ (run Table.v5 b l.state h).state.started, it.kind = .lane →
      it.id ∈ (run Table.v5 b l.state h).state.ended)

/-- Laws 19, 20 (L23 answered by the fourth pass of law 20, with Q15). "A
closed lane … still takes acts that only take away … with the voices that an
erase by T needs. Removal by silence still works in it, and its owners may
still switch the silence timer on, by T; nothing else changes its owners."
The next act at a reached closed line, if taken, starts only challenges,
"I am here"s and voices, and a voice only for an act that only takes away,
for a removal by silence, or for switching the timer on; unless it is itself
a removal by silence or switches the timer on. It ends no "open", and no
ownership unless it is a removal by silence. Run 3's break `b7` is cause C14,
mended in edition 3 (`contentLevel`). -/
def whatAClosedLaneTakes : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    openOf l.state = .closed → judge Table.v5 b l.state a = .taken →
    (∀ st ∈ a.starts, st.kind = .challenge ∨ st.kind = .here ∨
      (st.kind = .voice ∧ ∃ c u, st.payload = .names c u ∧
        ((c.starts = [] ∧ ∀ e ∈ c.ends, ∀ it, find l.state.started e = some it →
            it.kind.endsFreely = true) ∨
          silentShape l.state.started c = true ∨ timerOnShape l.state.started c = true)) ∨
      (st.kind = .ownerState ∧
        (isRemovalBySilence l.state (judgingPoint Table.v5 l.state a) a ∨
          timerOnShape l.state.started (contentOf a) = true))) ∧
    (∀ e ∈ a.ends, ∀ it, find l.state.started e = some it →
      it.kind ≠ .lane ∧
      (it.kind = .ownership → isRemovalBySilence l.state (judgingPoint Table.v5 l.state a) a))

/-- Law 20. "A closed lane stays readable." The next act at a reached line
that only closes a lane changes nobody's read: every person reads the rows she
read before. Of every table. -/
def aClosedLaneStaysReadable : Prop :=
  ∀ (t : Table) (b : BaseRecord) (l : Line) (a : Act) (p : Nat), nextActAt t b l a →
    a.starts = [] →
    (∀ e ∈ a.ends, (find l.state.started e).any (fun it => it.kind == .lane) = true) →
    ((l.step t b a).seenBy p).rows = (l.seenBy p).rows

/-- Laws 20, 21 (L23 answered by the fourth pass of law 20). "Once her time
has run out, an owner act may remove her, and any other owner whose time has
run out, without their voices"; "removal by silence still works in it". The
next act at a reached line, an owner act as law 17 says it, whose voices are
as law 53 says them, that is a removal by silence and within the ceiling, is
taken in an open lane and in a closed one, if the owner state it is written
against meets laws 17 and 18 and it leaves an owner. Said without `Backed`. -/
def aRemovalBySilenceIsTaken : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (x : Id) (os os' : OwnerState),
    nextActAt Table.v5 b l a →
    ownerState l.state.started = some (x, os) → os.meetsLaws17And18 = true →
    a.starts.length + a.ends.length + a.standsOn.length ≤ Table.v5.code.maxAct →
    anOwnerActAsSaid l.state a x os' → votedAsSaid b l.state a x os →
    removesBySilence l.state.started l.state.sent (judgingPoint Table.v5 l.state a) a os →
    (∃ seat ∈ os.seats, seat.id ∉ a.ends) →
    judge Table.v5 b l.state a = .taken

/-- Law 21. "It needs the lower of T and the weight of the owners who remain.
T becomes that same number, and it changes nothing else: no weight, no other
ownership, no setting." The next act at a reached line that is taken, starts
an owner state and rests on voices that do not win is a removal by silence
(`removesBySilence`). -/
def aRemovalWithoutTheVoicesRestsOnSilence : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (x : Id) (os : OwnerState),
    nextActAt Table.v5 b l a → judge Table.v5 b l.state a = .taken →
    ownerState l.state.started = some (x, os) → (startsState a).isSome = true →
    os.family.wins (votersOf a l.state.started) = false →
    removesBySilence l.state.started l.state.sent (judgingPoint Table.v5 l.state a) a os

/-- Law 21 (L32 answered in edition 2: a challenge reaches only the ownership
she holds now; "stands on" by Q1). "Any one owner may challenge another.
Nobody else may." The next act at a reached line that is taken and starts a
challenge is sent by someone who stands on a live ownership of her own,
against another person, who holds a seat of the current owner state. Run 3
found it false only at a hand-made state (the map: the statement; K262). That
she can is `anOwnerMayChallengeAnother`. -/
def onlyAnOwnerChallengesAnother : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    ∀ st ∈ a.starts, st.kind = .challenge →
      ownsLive l.state a ∧
      ∃ p, st.payload = .body (.person p) ∧ a.sender.who ≠ .person p ∧
        ∃ x os, ownerState l.state.started = some (x, os) ∧ ∃ seat ∈ os.seats, seat.person = p

/-- Law 21, the other half. "Any one owner may challenge another." At a
reached line, while her ownership stands, a challenge of hers against another
person who holds a seat, through a live sign-in way and signed where
signatures are on, whose made id is new to the line, is taken: in an open lane
and a closed one, whatever the timer, the rules and the limits. -/
def anOwnerMayChallengeAnother : Prop :=
  ∀ (b : BaseRecord) (l : Line) (p q : Nat) (o : Item) (a : Act) (i x : Id) (os : OwnerState),
    nextActAt Table.v5 b l a → ownerState l.state.started = some (x, os) →
    find l.state.started o.id = some o → o.kind = .ownership → o.holder = .person p →
    stands l.state.started l.state.ended o.id = true → (∃ seat ∈ os.seats, seat.person = q) →
    p ≠ q →
    (∀ it ∈ l.state.started, it.id ≠ itemId a.id 0) →
    a.sender.who = .person p → a.place = .fixed → a.cause = none →
    a.starts = [{ id := i, kind := .challenge, holder := .person p, payload := .body (.person q) }] →
    a.ends = [] → a.standsOn = [o.id] →
    a.sender.verifier ∈ (policyFor b l.state a).ways →
    (signaturesOn Table.v5 l.state = true →
      ∃ k, a.sender.key = some k ∧ (p, k) ∈ (policyFor b l.state a).keys) →
    judge Table.v5 b l.state a = .taken

/-- Law 21. "A challenge against an owner already challenged changes nothing."
At a reached line where a challenge against owner `p` is open, the next act,
a second challenge against her that starts nothing else and ends nothing, sent
by anyone but her, changes nothing of when her time runs out, whatever the
timer and the point. Run 3 said it of every act of another (an owner act by T
that changes her seat broke it: the map, "the statement"); here it is law 21's
sentence. "Already challenged" is read by her clock: at some point a timer
of 0 has run out (`timedOut`), so a challenge against her ownership is open
and no taken act of hers since has stopped it. Stage 3's break (an open
challenge item after the taking back of her voice, which stopped her clock,
so she was no longer "already challenged") is mended so (remend, run 4). -/
def aSecondChallengeChangesNothing : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (p : Nat) (st : Start),
    nextActAt Table.v5 b l a →
    (∃ now : Stamp, timedOut Table.v5 l.state.started l.state.sent (some 0) now p = true) →
    a.sender.who ≠ .person p →
    a.starts = [st] → st.kind = .challenge → st.payload = .body (.person p) → a.ends = [] →
    ∀ (timer : Option Nat) (now : Stamp),
      timedOut Table.v5 (step Table.v5 b l.state a).1.started (step Table.v5 b l.state a).1.sent
          timer now p =
        timedOut Table.v5 l.state.started l.state.sent timer now p

/-- Law 21 (Q4). "Any taken act of hers on the fixed path stops the clock: an
'I am here' …, a voice of hers, a challenge, an owner act or a close that she
sends, or the taking back of a voice of hers. This is the default of a setting
of the owner state." Where the owner state, before and after, holds that
default, and law 53's default that a voice cannot be lent, after the next act
at a reached line, taken, of hers, on the fixed path, her time has not run
out, whatever the timer and the point. And the next act on a part, hers or
anyone's, taken or not, changes nothing of her clock. Run 3's break (her
ending of a lend to her own agent did not stop it) is cause C15, mended in
edition 3 (`fixedActsOf`). -/
def herAnswerStopsHerClock : Prop :=
  (∀ (b : BaseRecord) (l : Line) (a : Act) (p : Nat) (x : Id) (os : OwnerState),
    nextActAt Table.v5 b l a →
    ownerState l.state.started = some (x, os) → os.stops = FixedAct.all → os.voiceLent = false →
    (ownerState (step Table.v5 b l.state a).1.started).all
      (fun y => y.2.stops == FixedAct.all) = true →
    judge Table.v5 b l.state a = .taken → a.sender.who = .person p → a.place = .fixed →
    ∀ (timer : Option Nat) (now : Stamp),
      timedOut Table.v5 (step Table.v5 b l.state a).1.started (step Table.v5 b l.state a).1.sent
        timer now p = false) ∧
  (∀ (b : BaseRecord) (l : Line) (a : Act) (p n : Nat), nextActAt Table.v5 b l a →
    a.place = .part n →
    ∀ (timer : Option Nat) (now : Stamp),
      timedOut Table.v5 (step Table.v5 b l.state a).1.started (step Table.v5 b l.state a).1.sent
          timer now p =
        timedOut Table.v5 l.state.started l.state.sent timer now p)

/-- Laws 19, 21 (P18 answered by Q1: the act names the ownership it stands
on). "An 'I am here', which nothing can refuse while she is an owner"; "an
owner may send an 'I am here' whether the timer is on or off". At a reached
line that is made, while her ownership stands, an "I am here" of hers whose
made id is new to the line, through a live sign-in way, signed with a key the
base holds for her where signatures are on, is taken: in an open lane and a
closed one, whatever the timer, the rules and the limits. -/
def anIAmHereIsTakenWhileSheOwns : Prop :=
  ∀ (b : BaseRecord) (l : Line) (p : Nat) (o : Item) (a : Act) (i : Id),
    nextActAt Table.v5 b l a → unmade l.state.started = false →
    find l.state.started o.id = some o → o.kind = .ownership → o.holder = .person p →
    stands l.state.started l.state.ended o.id = true →
    (∀ it ∈ l.state.started, it.id ≠ itemId a.id 0) →
    a.sender.who = .person p → a.place = .fixed → a.cause = none →
    a.starts = [{ id := i, kind := .here, holder := .person p, payload := .body .none }] →
    a.ends = [] → a.standsOn = [o.id] →
    a.sender.verifier ∈ (policyFor b l.state a).ways →
    (signaturesOn Table.v5 l.state = true →
      ∃ k, a.sender.key = some k ∧ (p, k) ∈ (policyFor b l.state a).keys) →
    judge Table.v5 b l.state a = .taken

/-- Laws 17, 21. "By T, a lane's owners may switch on a silence timer with a
set time." No set of owners gains by a shorter timer: the next act at a
reached line that changes the timer's setting is taken only on voices that
win under the owner state it replaces. -/
def noSetOfOwnersGainsByAShorterTimer : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (x : Id) (os os' : OwnerState),
    nextActAt Table.v5 b l a → judge Table.v5 b l.state a = .taken →
    ownerState l.state.started = some (x, os) → os' ∈ statesOf a → os'.timer ≠ os.timer →
    os.family.wins (votersOf a l.state.started) = true

/-- Law 23. "`:system` owns nothing and holds nothing; it is only the name the
software writes under, and it never writes a fact into a part." The next act
at a reached line, if taken, starts for `:system` no ownership, permission
(given, lent, release, hand), hold on bytes, voice, key, right to make lanes
or vault entry; and if `:system` sends it, it starts no row. Run 3's break
`b2` (a right to make lanes held by `:system`) is cause C6, mended in
edition 3. -/
def systemOwnsNothingAndWritesNoFact : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    (∀ st ∈ a.starts,
      (st.kind = .ownership ∨ st.kind = .given ∨ st.kind = .lent ∨ st.kind = .release ∨
        st.kind = .hand ∨ st.kind = .hold ∨ st.kind = .voice ∨ st.kind = .key ∨
        st.kind = .maker ∨ st.kind = .vault) → st.holder ≠ .system) ∧
    (a.sender.who = .system → ∀ st ∈ a.starts, st.kind ≠ .row)

/-- Law 55 (step 0's mark answered by Q6; L28 is the owners' own, law 52's
list). "Who may make a lane is the base's policy, as data … The base's owners
can narrow it to persons who hold a right given in the base. A lane is born
with one owner: the person who made it, or the person whose agent made it …
The making act … lends nothing." The next act at a reached line with nothing
in it, beside a base record the base's line reached, if taken, makes a lane
with one owner state with one seat and no lend; the owner has signed in, as
the base holds it at the point the act is judged at; she sent the act, or it
was sent by an agent the base holds as making lanes for her and keeps as hers
(law 60: "the person whose agent made it" reads that fact; run 4, after
neon's break 4: without it the core before fable's B3 kept the statement);
and where the
base's policy says so, she holds the right to make lanes there. Run 3 broke
it with a base record no base reaches (a row of `makers` held by `:system`:
the map, "the statement"); `nextActAt` gives a reached one. -/
def whoMayMakeALaneIsThePolicys : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a → l.state = {} →
    judge Table.v5 b l.state a = .taken →
    (∃ os, statesOf a = [os] ∧ os.seats.length = 1) ∧
    (∀ st ∈ a.starts, st.kind ≠ .lent) ∧
    ∀ os ∈ statesOf a, ∀ seat ∈ os.seats,
      seat.person ∈ (policyFor b l.state a).signedIn ∧
      (a.sender.who = .person seat.person ∨
        ∃ n, a.sender.who = .agent n ∧
          (Party.agent n, seat.person) ∈ ((policyFor b l.state a).makers.map (·.2)) ∧
          (n, seat.person) ∈ (policyFor b l.state a).agents) ∧
      ((policyFor b l.state a).lanesByRight = true →
        (Party.person seat.person, seat.person) ∈ ((policyFor b l.state a).makers.map (·.2)))

/-- Law 55. "By default any person who has signed in may." "The making act may
also say the lane's settings." A person who has signed in, through a live
sign-in way, makes a lane whose one owner she is, with any weight and T that
meet law 17, and any setting of the timer, signatures and the voice defaults:
at a reached lane with nothing in it, the act that starts its "open", her
ownership (its seat names the ownership's made id, law 54) and the first
owner state is taken. Where the lane is born with signatures on, she holds a
key and signs with it (law 16). Where the base's owners narrowed it, she
holds the right. -/
def aPersonWhoHasSignedInMakesALane : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (p w : Nat) (i j k : Id) (os : OwnerState),
    nextActAt Table.v5 b l a → l.state = {} →
    os.seats = [⟨itemId a.id 1, p, w⟩] → 1 ≤ os.T → os.T ≤ w →
    a.sender.who = .person p → a.place = .fixed → a.cause = none →
    a.starts =
      [{ id := i, kind := .lane, holder := .person p, payload := .body .none },
       { id := j, kind := .ownership, holder := .person p, payload := .body .none },
       { id := k, kind := .ownerState, holder := .person p,
         payload := .body (.owners os), slot := some (0, 0) }] →
    a.ends = [] → a.standsOn = [] →
    a.sender.verifier ∈ (policyFor b l.state a).ways →
    p ∈ (policyFor b l.state a).signedIn →
    (os.signatures = true →
      ∃ key, a.sender.key = some key ∧ (p, key) ∈ (policyFor b l.state a).keys) →
    ((policyFor b l.state a).lanesByRight = true →
      (Party.person p, p) ∈ ((policyFor b l.state a).makers.map (·.2))) →
    judge Table.v5 b l.state a = .taken

/-- Law 55. "A lane is born with one owner … nobody else can make it first."
A lane is made once: the next act at a reached line that is taken and starts a
lane's "open" does so on a line that is not made yet, starts one, and leaves
the lane open. -/
def aLaneIsMadeOnce : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    (∃ st ∈ a.starts, st.kind = .lane) →
    unmade l.state.started = true ∧
    (a.starts.filter (fun st => st.kind == .lane)).length = 1 ∧
    openOf (step Table.v5 b l.state a).1 = .open

end Machine.Laws

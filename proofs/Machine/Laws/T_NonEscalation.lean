import Machine.LawsDefs

namespace Machine.Laws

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
    timedOut Table.v3 l.state.started l.state.sent timer now d = true →
    timedOut Table.v3 (l.step Table.v3 base a).state.started (l.step Table.v3 base a).state.sent timer now d = true)

end Machine.Laws

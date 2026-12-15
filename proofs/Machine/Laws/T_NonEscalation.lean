import Machine.LawsDefs

namespace Machine.Laws

/-! ## Non-escalation (laws 17, 21, 22, 24, 32, 52, 53, 56)

No set of owners whose voices do not win, with any agents, runs or reactions
they lend to, gets an act that takes T taken, changes another person's key, or
puts off a removal by silence; and nobody passes on a right wider than the one
she holds now, or uses a hand of the policy that has ended. It is said of
every history of every line that begins well, and of every sender: an agent,
a run and a stored reaction are senders like any other here, so whatever a set
of owners lends to is covered. -/

/-- Law 53's three voice defaults, as the line's owner state holds them: a
voice dies with the owner state it was given under, its holder can take it
back, and it is not lent. A line with no owner state is at them. -/
def voicesAtTheirDefaults (s : State) : Bool :=
  (ownerState s.started).all (fun x =>
    x.2.voiceDiesWithState && x.2.voiceTakenBack && !x.2.voiceLent)

/-- The sender stands on a hand of the piece `k`, or on a lend of one (law 22:
a hand lent to her own agent), which she holds. -/
def standsOnPieceOf (s : State) (a : Act) (k : Kind) : Bool :=
  (stood a s.started).any (fun it =>
    (it.kind == .hand || it.kind == .lent) && it.payload == .body (.piece k))

/-- `takesT`, with a lent hand counted as the hand it is lent from: an act on a
piece that stands on a lent hand of it does not take T (law 22). `takesT` of
LawsDefs reads only `.hand`; see the report. -/
def takesTHere (s : State) (a : Act) : Bool :=
  (a.starts.any (fun st => st.kind == .ownerState) && !makes .v3 a s.started) ||
  a.starts.any (fun st =>
    st.kind == .hand || (isPiece .v3 st.kind && !standsOnPieceOf s a st.kind)) ||
  a.ends.any (fun e => (find s.started e).any (fun it =>
    it.kind == .lane ||
    ((it.kind == .hold || it.kind == .vault || it.kind == .key) && it.holder != a.sender.who) ||
    (isPiece .v3 it.kind && !standsOnPieceOf s a it.kind)))

/-- Laws 17, 21, 22, 24, 32, 52, 53, 56 (**pending step 0: law 52**, **L24**,
**section L** and **P18**, as `anActThatTakesTPassesInOneWay` is). Said where
the line's owner state holds law 53's three voice defaults
(`voicesAtTheirDefaults`): with a voice lent, an agent on a lend from her
ownership gives her voice and answers for her (law 53), and that case is not
said here. Five parts, each of a taken act.

1. An act that takes T (`takesTHere`) is taken only on voices that their owners sent
   themselves: each voice it cites is live, agrees to this very act, was given
   under the owner state that is current, and is held by the person of a seat
   of that state, and the record holds a taken act that this person sent and
   that started it. And those owners win, or the act is a removal by silence
   and they reach the lower number. The act carries nothing its content leaves
   out (a start that names a content, which no voice agreed to). Where the
   line asks a signature (law 32), the act that gave each voice it cites was
   signed with a key the base held for its sender at that act's point. So a
   set of owners that does not win gets no such act taken, whoever sends for
   them, and nobody gives a voice in an owner's name.
2. Nobody adds a key for another person: an act that is taken and starts a key
   starts it for its own sender, who is a person. Revoking another's key takes
   T, and is in the first part.
3. A hand of a piece of the policy (law 22) goes to a person; a hand lent
   (to her own agent) is lent from a live hand its sender holds. An act that
   stands on a hand or a lent hand, and so changes that piece without T,
   stands on a live one of that piece: a hand held by a person (its sender),
   or a lend of a live hand held by a person. Handing a piece takes T, and is
   in the first part.
4. Nobody passes on more than she holds (law 24): a give, or a lend of a
   right (a lent hand is part 3's), that is
   taken comes from a live item its sender holds, and gives no flag and covers
   nothing that her right there, as it stands now (narrowed and capped), does
   not; and to another person only if that right carries the right to give.
5. Nobody puts off a removal by silence: in every line reached from a
   well-begun state, once an owner's time has run out, under any setting of
   the timer and at any point, it has still run out after
   any act that starts no owner state and that she did not send herself, and
   after any act of hers that is refused or is not on the fixed path (Q4: a
   taken act of hers on the fixed path is what stops her clock). An act that
   starts an owner state (her removal by silence, or by T; a new seat; the
   timer or `stops` changed) is an owner act, and is in the first part.

Claimed for `Table.v3`. -/
def nonEscalation : Prop :=
  inEveryLine (fun base l a =>
    voicesAtTheirDefaults l.state = true →
    (l.answer Table.v3 base a = .judged .taken →
      (takesTHere l.state a = true →
        backedByTheirOwners l (judgingPoint Table.v3 l.state a) a ∧
        a.starts.all (fun st => (bodyOf st).isSome) = true ∧
        (∀ v ∈ citedVoices a l.state.started, ∀ j ∈ l.record, j.verdict = .taken →
          (∃ st ∈ j.act.starts, st.kind = .voice ∧ st.id = v.id) →
          mustSign Table.v3 j.act l.state.started = true →
          signed j.act (base.at j.point.base).toSignIns = true)) ∧
      (∀ st ∈ a.starts, st.kind = .key →
        st.holder = a.sender.who ∧ st.holder.isPerson = true) ∧
      ((∀ st ∈ a.starts, st.kind = .hand → st.holder.isPerson = true) ∧
       (∀ st ∈ a.starts, st.kind = .lent → ∀ k, st.payload = .body (.piece k) →
         ∃ g ∈ stood a l.state.started, g.kind = .hand ∧ g.payload = .body (.piece k) ∧
           st.src = some g.id ∧ stands l.state.started l.state.ended g.id = true) ∧
       ∀ k, standsOnPieceOf l.state a k = true →
         ∃ h ∈ stood a l.state.started, h.payload = .body (.piece k) ∧
           stands l.state.started l.state.ended h.id = true ∧
           ((h.kind = .hand ∧ h.holder.isPerson = true) ∨
            (h.kind = .lent ∧ ∃ g ∈ l.state.started, h.src = some g.id ∧ g.kind = .hand ∧
              g.payload = .body (.piece k) ∧ g.holder.isPerson = true ∧
              stands l.state.started l.state.ended g.id = true))) ∧
      (∀ st ∈ a.starts, (st.kind = .given ∨ (st.kind = .lent ∧ ∀ k, st.payload ≠ .body (.piece k))) →
        ∃ it q r, it ∈ l.state.started ∧ st.src = some it.id ∧ it.holder = a.sender.who ∧
          stands l.state.started l.state.ended it.id = true ∧
          rightNow l.state.started it a.place = some q ∧
          st.payload = .body (.right r) ∧ r.within q = true ∧
          (st.holder.isPerson = true → st.holder ≠ a.sender.who → q.give = true))) ∧
    ((∀ st ∈ a.starts, st.kind ≠ .ownerState) →
      ∀ (timer : Option Nat) (now : Stamp) (d : Nat),
      (a.sender.who ≠ .person d ∨ a.place ≠ .fixed ∨
        l.answer Table.v3 base a ≠ .judged .taken) →
      timedOut Table.v3 l.state.started l.state.sent timer now d = true →
      timedOut Table.v3 (l.step Table.v3 base a).state.started
        (l.step Table.v3 base a).state.sent timer now d = true))

end Machine.Laws

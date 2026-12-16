import Machine.LawsDefs
import Machine.Reached
import Machine.NextAct

namespace Machine.Laws

/-! ## Non-escalation (laws 17, 21, 22, 24, 32, 52, 53, 56)

No set of owners whose voices do not win, with any agents, runs or reactions
they lend to, gets an act that takes T taken, changes another person's key, or
puts off a removal by silence; and nobody passes on a right wider than the one
she holds now, or uses a hand of the policy that has ended. It is said of the
next act at every reached line (`nextActAt`, run 4, rule 4: a line the machine
reaches from what a deploy writes, at the base or at a lane), and of every
sender: an agent, a run and a stored reaction are senders like any other here,
so whatever a set of owners lends to is covered. Run 3 said it of every
history from any well-begun state, which let a begun state hold a hand for an
agent that no history starts (K314). **(Edition 4, D1, the sixth pass's road
(b), laws 16, 23, 56)** a reached line begins empty (`Whole.begin`), and the
base's first acts are judged like any other: the first owner's own key, seat
and owner state, sent by her at deploy; the first owner act takes no T
(`takesT`, D1), so it is outside part 1, and her first key is hers (part 2).
Claimed for `Table.v5`, the table of the fifth pass. -/

/-- Law 53's three voice defaults, as the line's owner state holds them: a
voice dies with the owner state it was given under, its holder can take it
back, and it is not lent. A line with no owner state is at them. -/
def voicesAtTheirDefaults (s : State) : Bool :=
  (ownerState s.started).all (fun x =>
    x.2.voiceDiesWithState && x.2.voiceTakenBack && !x.2.voiceLent)

/-- Laws 24 and 60: the start goes to the sender's own agent, as the base
keeps it: the sender is a person `p`, the start's holder an agent `n`, and the
base's record at the act's point holds `(n, p)` (`policyFor`'s `agents`). Law
60: "Until it is kept for an agent, a lend to that agent is a lend to someone
else's agent"; the id alone makes nothing hers. Run 4, stage 4, after neon
(break 9): `lendsHerMakerRight` read `n.person == p`, the id alone. -/
def toHerOwnAgent (b : BaseRecord) (s : State) (a : Act) (st : Start) : Bool :=
  match a.sender.who, st.holder with
  | .person p, .agent n => (policyFor b s a).agents.contains (n, p)
  | _, _ => false

/-- Laws 24, 55 and 60: a lend of a right to make lanes (a `.lent` whose
payload is `.body .none`) comes from a live `.maker` item that its sender
holds, and goes to her own agent as the base keeps it (`toHerOwnAgent`).
Run 4, stage 3, the second mend: the breaker's `BreakT.nonEscalation_false`
(`Reached.lean`'s `lendMaker` at the base after `giveMaker`, `hers`) showed
part 4 asking such a lend to be of a right on a part. Stage 4, after neon
(break 9): her own agent is the base's fact, not the agent's id. -/
def lendsHerMakerRight (b : BaseRecord) (s : State) (a : Act) (st : Start) : Bool :=
  s.started.any (fun m => st.src == some m.id && m.kind == .maker &&
    m.holder == a.sender.who && stands s.started s.ended m.id) &&
  toHerOwnAgent b s a st

/-- Laws 17, 21, 22, 24, 32, 52, 53, 55, 56 (**pending section L**; law 52's list
is answered by Q3, law 53's defaults by Q11 and Q16, L24 by Q16 (K022), and
what an act stands on, P18, by Q1 and law 59, as for
`anActThatTakesTPassesInOneWay`). Said of the next act at a reached line, where
the line's owner state holds law 53's three voice defaults
(`voicesAtTheirDefaults`): with a voice lent, an agent on a lend from her
ownership gives her voice and answers for her (law 53), and that case is not
said here. What takes T is `takesT` of `LawsDefs` (K308, K311): a lent hand is
read as the hand it is lent from (`standsOnHandOf`, law 22), and the owners'
leave for a new first key takes T (law 56). Five parts, each of a taken act.

1. An act that takes T is taken only on voices that their owners sent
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
   **(Run 5, K337, the map's restatement; law 53 at the sixth pass, 3rd line
   4)** The act is read as the record keeps it, `Table.v5.idsOf a`: inside
   what a voice agrees to, an act's own items are named by their place, so
   the voices name the content with the ids the gate makes, not the ids as
   sent (run 4's `T_NonEscalation2.…_false`). "Carries nothing its content
   leaves out" is said by kind: the act starts no voice of its own (as
   `tBacked` asks), where it was said by payload (`bodyOf`).
   **(Run 5, the second mend; the breaker's `Break5T.nonEscalation_false`,
   checked in Lean)** Whether the act takes T is read of the act as kept too,
   `takesT l.state (Table.v5.idsOf a)`, as the judge reads it: the first
   owner's seat act at deploy, its starts sent under ids other than the made
   ones, names its seat by the made id, so as sent `firstSeat` failed and the
   act fell in part 1 though the judge takes it with no voice (laws 16, 23).
   `takesT`'s `({} : SignIns).atDeploy s` and the judge's sign-ins agree on
   all `firstSeat` reads (`deployOpen`, `firstOwner`, both set from the state
   by `atDeploy`).
2. Nobody adds a key for another person: an act that is taken and starts a key
   starts it for its own sender, who is a person. Revoking another's key takes
   T, and is in the first part.
3. A hand of a piece of the policy (law 22) goes to a person; a hand lent
   (to her own agent) is lent from a live hand its sender holds. An act that
   stands on a hand or a lent hand (`standsOnHandOf`), and so changes that
   piece without T, stands on a live one of that piece: a hand held by a
   person, or a lend of a live hand held by a person. Handing a piece takes T,
   and is in the first part.
4. Nobody passes on more than she holds (law 24): a give, or a lend of a
   right (a lent hand is part 3's), that is taken comes from a live item its
   sender holds, and gives no flag and covers nothing that her right there, as
   it stands now (narrowed and capped), does not; and to anyone but herself
   and her own agents as the base keeps them (`toHerOwnAgent`, law 60) only if
   that right carries the right to give: another person, someone else's agent,
   an agent the base keeps for nobody, a stored reaction (law 24 lets "one's
   own agent or run" go without it; a stored reaction is neither, law 25). A
   lend of a right to make lanes (law 55) comes from a live maker right its
   sender holds, to her own agent as the base keeps it (`lendsHerMakerRight`).
   Run 4, stage 4, after neon (break 9): this part asked the right to give
   only of a start to a person, and read her own agent from the agent's id.
   **(Run 5, law 24 at the sixth pass, 3rd line 7; D6)** The item she gives
   or lends from is one she holds: her own, or, for a person, one everyone
   holds (`Item.heldBy`; a person may pass on a give to everyone that carries
   the right to give, checked in Lean, `LawsPairs.T6`). The right to give
   reaches named parties; a give to everyone comes only from an owner, from
   her own live ownership. A lend to everyone is not said: the law is silent
   on it (the cause map refuses it, its ledger row 1).
   **(Run 5, stage 4, after neon, W11, checked in Lean)** Two holes, each a
   judge that passed the statement: (a) person 4 gave herself, `hangs =
   false`, from a lend that carried no right to give, and the give outlived
   the lend: "Nobody raises her own standing" and "What a borrower passes on
   is lent from her borrow" (laws 24, 25), so a give, to herself as to
   anyone, comes from what does not hang and carries the right to give; (b)
   person 4, no owner, lent part 5 to everyone: a lend passes a right as a
   give does, so "the right to give reaches named parties" refuses it, and
   what goes to everyone comes from her own ownership, given or lent (as
   `onlyAnOwnerGivesToEveryone` reads law 24; the line above is taken back).
5. Nobody puts off a removal by silence: at every reached line, once an
   owner's time has run out, under any setting of the timer and at any point,
   it has still run out after the next act, if that act starts no owner state
   and she did not send it herself, or it is hers and is refused or is not on
   the fixed path (Q4: a taken act of hers on the fixed path is what stops her
   clock). An act that starts an owner state (her removal by silence, or by T;
   a new seat; the timer or `stops` changed) is an owner act, and is in the
   first part.

Claimed for `Table.v5`. -/
def nonEscalation : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    voicesAtTheirDefaults l.state = true →
    (l.answer Table.v5 b a = .judged .taken →
      (takesT l.state (Table.v5.idsOf a) = true →
        backedByTheirOwners l (judgingPoint Table.v5 l.state a) (Table.v5.idsOf a) ∧
        a.starts.all (fun st => st.kind != .voice) = true ∧
        (∀ v ∈ citedVoices a l.state.started, ∀ j ∈ l.record, j.verdict = .taken →
          (∃ st ∈ j.act.starts, st.kind = .voice ∧ st.id = v.id) →
          mustSign Table.v5 j.act l.state.started = true →
          signed j.act (b.at j.point.base).toSignIns = true)) ∧
      (∀ st ∈ a.starts, st.kind = .key →
        st.holder = a.sender.who ∧ st.holder.isPerson = true) ∧
      ((∀ st ∈ a.starts, st.kind = .hand → st.holder.isPerson = true) ∧
       (∀ st ∈ a.starts, st.kind = .lent → ∀ k, st.payload = .body (.piece k) →
         ∃ g ∈ stood a l.state.started, g.kind = .hand ∧ g.payload = .body (.piece k) ∧
           st.src = some g.id ∧ stands l.state.started l.state.ended g.id = true) ∧
       ∀ k, standsOnHandOf l.state a k = true →
         ∃ h ∈ stood a l.state.started, h.payload = .body (.piece k) ∧
           stands l.state.started l.state.ended h.id = true ∧
           ((h.kind = .hand ∧ h.holder.isPerson = true) ∨
            (h.kind = .lent ∧ ∃ g ∈ l.state.started, h.src = some g.id ∧ g.kind = .hand ∧
              g.payload = .body (.piece k) ∧ g.holder.isPerson = true ∧
              stands l.state.started l.state.ended g.id = true))) ∧
      (∀ st ∈ a.starts, (st.kind = .given ∨ (st.kind = .lent ∧ (∀ k, st.payload ≠ .body (.piece k)) ∧
          st.payload ≠ .body .none)) →
        ∃ it q r, it ∈ l.state.started ∧ st.src = some it.id ∧ it.heldBy a.sender.who = true ∧
          stands l.state.started l.state.ended it.id = true ∧
          rightNow l.state.started it a.place = some q ∧
          st.payload = .body (.right r) ∧ r.within q = true ∧
          (st.holder ≠ a.sender.who → toHerOwnAgent b l.state a st = false → q.give = true) ∧
          (st.kind = .given → it.hangs = false ∧ q.give = true) ∧
          (st.holder = .everyone → it.kind = .ownership ∧ it.holder = a.sender.who)) ∧
      (∀ st ∈ a.starts, st.kind = .lent → st.payload = .body .none →
        lendsHerMakerRight b l.state a st = true)) ∧
    ((∀ st ∈ a.starts, st.kind ≠ .ownerState) →
      ∀ (timer : Option Nat) (now : Stamp) (d : Nat),
      (a.sender.who ≠ .person d ∨ a.place ≠ .fixed ∨
        l.answer Table.v5 b a ≠ .judged .taken) →
      timedOut Table.v5 l.state.started l.state.sent timer now d = true →
      timedOut Table.v5 (l.step Table.v5 b a).state.started
        (l.step Table.v5 b a).state.sent timer now d = true)

end Machine.Laws

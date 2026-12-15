import Machine.LawsDefs

namespace Machine.Laws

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

end Machine.Laws

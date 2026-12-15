import Machine.LawsDefs

namespace Machine.Laws

/-! ## E. Permissions (laws 24 to 29, 50) -/

/-- Law 24. "Passing a right to another person needs the right to give it,
which a permission carries or not." An act that is taken and gives or lends a
right to a person comes from a right that its sender holds and that carries
the right to give. `noStartExceedsItsSource` says that the new right is no
wider; this says that the source may be passed on at all, as it stands now:
narrowed and capped up its chain (`rightNow`, laws 25, 26). A lend to an agent
(law 60) is not said here. Claimed for `Table.v3`. -/
def passingARightToAPersonNeedsTheRightToGive : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, (st.kind = .given ∨ st.kind = .lent) → st.holder.isPerson = true →
      ∃ it q, it ∈ s.started ∧ st.src = some it.id ∧ it.id ∈ a.standsOn ∧
        it.holder = a.sender.who ∧ stands s.started s.ended it.id = true ∧
        rightNow s.started it a.place = some q ∧ q.give = true

/-- Laws 16, 25. "Agents, runs and stored reactions only borrow." An act that
is taken gives a right, starts an ownership, hands a piece of the policy and
gives the right to make lanes only to a person; and what
it lends, a release among it, hangs on the id it comes from. So whatever an
agent, a run or a stored reaction holds falls with its source. Claimed for
`Table.v3`. -/
def agentsRunsAndReactionsOnlyBorrow : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts,
      ((st.kind = .given ∨ st.kind = .ownership ∨ st.kind = .hand ∨ st.kind = .maker) →
        st.holder.isPerson = true) ∧
      ((st.kind = .lent ∨ st.kind = .release) → st.hangs = true ∧ st.src.isSome = true)

/-- Law 28. "An owner sees, writes and can give on every part of her lane, and
sees every permission in it." While her ownership stands, in a well-made
state, it gives her see, write and the right to give on every part; she may
see every part; and she sees every permission of the line. That one owner
alone gives from her ownership is the table's default (law 52):
`Table.v3.ownerGive = .one`. A well-made state may hold a narrowing that names
an ownership, which no taken act starts (`payloadOk`), so that is ruled out
here. Claimed for every well-made state. -/
def anOwnerHoldsEveryPartOfHerLane : Prop :=
  Table.v3.ownerGive = .one ∧
  ∀ (l : Line) (o : Item) (p n : Nat),
    l.state.wellMade = true → o ∈ l.state.started → o.kind = .ownership →
    o.holder = .person p → stands l.state.started l.state.ended o.id = true →
    (∀ x ∈ l.state.started, x.kind = .narrowing → x.src ≠ some o.id) →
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
permission it was given from, which she names and which still stands; or by a
holder of something it hangs on, at any depth, which she names and which still
stands (a lender whose lend has ended ends nothing); or by someone who stands
on a live ownership of her own. That each of the four can is
`eachOfTheFourCanEndAPermission`. `nothingLentEndsItsSource` says less: it lets a giver end a give after
her own permission has ended. Claimed for `Table.v3`. -/
def aPermissionIsEndedByOneOfFour : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (e : Id) (it : Item),
    judge Table.v3 base s a = .taken → e ∈ a.ends → find s.started e = some it →
    it.kind.isRight = true →
    it.holder = a.sender.who ∨
    (it.kind = .given ∧ ∃ g x, it.src = some g ∧ g ∈ a.standsOn ∧ find s.started g = some x ∧
      x.holder = a.sender.who ∧ stands s.started s.ended g = true) ∨
    (∃ j ∈ ancestors s.started true (s.started.length + 1) e, j ∈ a.standsOn ∧
      stands s.started s.ended j = true ∧
      ∃ x, find s.started j = some x ∧ x.holder = a.sender.who) ∨
    ownsLive s a

/-- Law 28. "A permission can be ended by its holder, by its giver while the
permission she gave it from still stands, by a lender above it and, if it is an
ordinary one, by any one owner." The other half of
`aPermissionIsEndedByOneOfFour`: in a well-made state, an end of a give or a
lend sent by any of the four, standing on what makes her one of them, is
backed. What else the judge asks of the act (live, the refusers) is not this
law's. Claimed for `Table.v3`. -/
def eachOfTheFourCanEndAPermission : Prop :=
  ∀ (s : State) (a : Act) (sent : List Sent) (now : Stamp) (e : Id) (it : Item),
    s.wellMade = true → find s.started e = some it → (it.kind = .given ∨ it.kind = .lent) →
    (it.holder = a.sender.who ∨
      (it.kind = .given ∧ ∃ g x, it.src = some g ∧ g ∈ a.standsOn ∧
        find s.started g = some x ∧ x.holder = a.sender.who ∧
        stands s.started s.ended g = true) ∨
      (∃ j ∈ ancestors s.started true (s.started.length + 1) e, j ∈ a.standsOn ∧
        stands s.started s.ended j = true ∧
        ∃ x, find s.started j = some x ∧ x.holder = a.sender.who) ∨
      ownsLive s a) →
    endBacked Table.v3 a s.started sent s.ended now e = true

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
she holds something it hangs on, at any depth, which still stands; or she holds an ownership of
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
            stands l.state.started l.state.ended j = true ∧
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
ownership gives is `anOwnerHoldsEveryPartOfHerLane`. And the machine keeps it
so: a give or a lend sits on the part its right is on, in every state reached
from one where that holds. Claimed for every item, and for `Table.v3`. -/
def aPermissionIsOnOnePartAndGivesWhatItSays : Prop :=
  (∀ (s : State),
    (∀ it ∈ s.started, (it.kind = .given ∨ it.kind = .lent) →
      ∀ q, it.payload = .body (.right q) → it.place = .part q.part) →
    everyStateReached Table.v3 s (fun s' => ∀ it ∈ s'.started,
      (it.kind = .given ∨ it.kind = .lent) →
        ∀ q, it.payload = .body (.right q) → it.place = .part q.part)) ∧
  ∀ (it : Item) (pl : Place) (q : Right), it.kind ≠ .ownership →
    (rightOn it pl = some q ↔
      ((it.kind = .given ∨ it.kind = .lent) ∧ it.payload = .body (.right q) ∧
        pl = .part q.part))

/-- Law 26. "Every permission ... keeps the name of who gave it and the id of
the permission it was given from and, when it is lent, the id of the
permission it is lent from." A give or a lend that a taken act starts is kept
with its sender as giver; a give with the id it was given from, and no lent
from; a lend with the id it is lent from (what a lend keeps as given from is
not said: Q11 row 4). Claimed for `Table.v3`. -/
def aPermissionKeepsWhoGaveItAndWhatFrom : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, (st.kind = .given ∨ st.kind = .lent) →
      ∃ it ∈ (step Table.v3 base s a).1.started, it.id = st.id ∧
        it.giver = some a.sender.who ∧
        (st.kind = .given → it.givenFrom = st.src ∧ it.lentFrom = none) ∧
        (st.kind = .lent → it.lentFrom = st.src)

/-- Laws 25, 26 (Q11 row 5). "Narrowing is not ending: a narrowed permission
keeps its id, and what was lent from it stays, capped to what is left." A taken
act that narrows a give or a lend `i` once, which was not ended and which it
does not end, leaves `i` not ended, and every lend below `i` that was not
ended and that it does not end stays not ended; `i`, and every lend that hangs
on it at any depth, gives now no right the narrowing does not leave, in its
flags and in what it covers (law 29: a part narrowed to one exact act covers
that act alone); and no item gives, on any place, a flag or a cover it did not
give before the act (a narrowing never widens). **False on the frozen core**:
`narrowedTo` reads only the latest narrowing, so a later one widens back
(E_Permissions-break.md); and `Right.meet` keeps the first cover and drops the
narrowing's (check-neon-2.md row 43).
Claimed for `Table.v3`. -/
def aNarrowingKeepsTheIdAndCapsWhatWasLent : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (st : Start) (i : Id) (y : Item) (q : Right),
    judge Table.v3 base s a = .taken → st ∈ a.starts → st.kind = .narrowing →
    st.src = some i → st.payload = .body (.right q) → i ∉ s.ended → i ∉ a.ends →
    find s.started i = some y → (y.kind = .given ∨ y.kind = .lent) →
    (a.starts.filter (fun x => x.kind == .narrowing && x.src == some i)).length = 1 →
    i ∉ (step Table.v3 base s a).1.ended ∧
    (∀ x ∈ s.started, hangsUnder s.started x.id i = true → x.id ∉ s.ended → x.id ∉ a.ends →
      x.id ∉ (step Table.v3 base s a).1.ended) ∧
    (∀ x ∈ s.started, ∀ pl r r', rightNow s.started x pl = some r →
      rightNow (step Table.v3 base s a).1.started x pl = some r' →
        (r'.see = true → r.see = true) ∧ (r'.write = true → r.write = true) ∧
        (r'.give = true → r.give = true) ∧ r'.covers.within r.covers = true) ∧
    ∀ x ∈ (step Table.v3 base s a).1.started,
      (x.id = i ∨ hangsUnder (step Table.v3 base s a).1.started x.id i = true) →
      ∀ pl r, rightNow (step Table.v3 base s a).1.started x pl = some r →
        (r.see = true → q.see = true) ∧ (r.write = true → q.write = true) ∧
        (r.give = true → q.give = true) ∧ r.covers.within q.covers = true

/-- Laws 25, 29, 35. Who may see: a party may see a place exactly when she
holds a right that carries see on it and that still stands: an ownership or a
permission of her own, started and not ended, up its chain; that no narrowing
of it took see away ("capped to what is left", law 26: every narrowing, not
the latest); and capped by what each permission above it, as narrowed, still
gives there (law 25); and whose see covers the whole part, not one exact act
in it (law 29), nor was narrowed to one. It is what "may see" means in every statement here, so
it is said once. Claimed for every state. **False on the frozen core**:
`narrowedTo` reads only the latest narrowing (E_Permissions-break.md), and
`maySee` lets see on one exact act read the whole part (check-neon-2.md row 44). -/
def whoMaySee : Prop :=
  ∀ (s : State) (who : Party) (pl : Place),
    maySee s who pl = true ↔
      ∃ it ∈ s.started, it.holder = who ∧ stands s.started s.ended it.id = true ∧
        ∃ q, rightOn it pl = some q ∧ q.see = true ∧ q.covers = .part q.part ∧
          (∀ n ∈ s.started, n.kind = .narrowing → n.src = some it.id →
            ∀ x, n.payload = .body (.right x) → x.see = true ∧ x.covers = .part x.part) ∧
          ∀ j ∈ ancestors s.started true (s.started.length + 1) it.id, ∀ y,
            find s.started j = some y → ∀ yr, rightOn y pl = some yr →
              yr.see = true ∧
              ∀ n ∈ s.started, n.kind = .narrowing → n.src = some j →
                ∀ x, n.payload = .body (.right x) → x.see = true ∧ x.covers = .part x.part

/-- Law 29 (**pending P18**, for "and stands on"). "See and write are separate
rights, per part. What a permission covers is
one value: a part by default, and one exact act is one value of it." A row
that is taken comes from a live right that its sender holds and stands on, and
that carries write now (narrowed and capped) on the act's own part and covers
this act: the whole part, or this exact act. In a draft lane it may instead
come from the standing the base lends it there (laws 3, 55), which it names
(law 59). **False on the frozen core**: a draft write naming no id is taken
(`startBacked` reads `outside` without `standsOn`; check-neon-2.md row 45). See does not back a write, and a right on another
part backs nothing here. That a writer with no see reads nothing of the part
is `aPartIsServedWholeToThoseWhoMaySeeIt`. Claimed for `Table.v3`. -/
def aWriteNeedsTheRightToWrite : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .row →
      (∃ it q, it ∈ s.started ∧ st.src = some it.id ∧ it.id ∈ a.standsOn ∧
        it.holder = a.sender.who ∧ stands s.started s.ended it.id = true ∧
        rightNow s.started it a.place = some q ∧ q.write = true ∧ q.reaches a = true) ∨
      (∃ i, st.src = some i ∧ i ∈ a.standsOn ∧
        i ∈ draftStanding (base.at (judgingPoint Table.v3 s a).base) s a)

/-- Laws 50, 52 (**pending step 0: law 52**; **P18**, for "stands on"). "Any
one owner sets the lane's limits"; "by default one owner alone can write the
lane's settings and limits, set and lift stored rules". An act that is taken
and sets a rule, a limit or a setting is sent by someone who stands on a live
ownership of her own. Nobody who only holds a permission sets one. And one
owner is enough: the table's default for each of the three is one owner, not
T. Claimed for `Table.v3`, of every state a lane reaches from its empty line
(an arbitrary state may give an agent an ownership, which no history does). -/
def onlyAnOwnerSetsARuleALimitOrASetting : Prop :=
  ((Table.v3.entry .rule).startedBy = .oneOwner ∧ (Table.v3.entry .limit).startedBy = .oneOwner ∧
    (Table.v3.entry .setting).startedBy = .oneOwner) ∧
  ∀ (b₀ base : BaseRecord) (h : List Act) (a : Act),
    let s := (run Table.v3 b₀ {} h).state
    judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, (st.kind = .rule ∨ st.kind = .limit ∨ st.kind = .setting) →
      ownsLive s a

end Machine.Laws

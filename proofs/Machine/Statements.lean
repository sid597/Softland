import Machine.Core

/-!
# The statements of `MACHINE.md` §16

Each statement is a named `Prop`. None is proved here: another session proves
them. Above each: the laws, and the sentence of `MACHINE.md` it states.

Items 1 to 4 and item 9 are about the machine: they are claimed for
`Table.v3`, the laws of the third pass (`LAWS.md` as committed in `a1bb6a51`).
Items 5 to 8 are the checked clashes of the laws before the third pass and
stay stated against `Table.page`, as the record; `Machine/Pairs.lean` runs the
same history on `Table.v3` beside each. Item 10 is what the third pass adds.
`Machine/Pairs.lean` holds a test pair for each statement.

**Changed 15 December 2026 for the third pass.** Each of the 57 statements was
held against `Table.v3`. Above a statement that changed: **Restated**, with
what changed. `archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/statements.md` has a row
for each, the one that was retired among them.

**Pending** marks a statement that rests on a matter that is not decided, and
names it: a line of `LAWS.md` section L; a question of `PASS-3.md`, "After the
third pass" (P15, P16, L20 to L26); or a law that the check of the laws
against Sid's words failed ("step 0: law n", `run-2/check-laws-v3.md`).

A statement that is `∀ t ∈ [Table.v3, Table.page]` reads the table's entries
and is claimed for those two values only. A statement that is `∀ t` is claimed
for every table.
-/

namespace Machine

/-! ## What the statements are said over -/

/-- The verdict on `a` after the history `h`. -/
def verdictAfter (t : Table) (base : BaseRecord) (s : State) (h : List Act) (a : Act) :
    Verdict :=
  judge t base (run t base s h).state a

/-- What the line says to `a` after the history `h` (law 54). On a table that
does not read the record first it is `.judged` of `verdictAfter`. -/
def answerAfter (t : Table) (base : BaseRecord) (s : State) (h : List Act) (a : Act) :
    Answer :=
  (run t base s h).answer t base a

/-- What `Backed` is given of the base for `a`: its sign-in ways, keys and
longest chain of lends (**L1**: laws 3, 30, 32). -/
def signInsFor (t : Table) (base : BaseRecord) (s : State) (a : Act) : SignIns :=
  (base.at (if t.signInAtJudging then (judgingPoint t s a).base else a.stamp.base)).toSignIns

def threeOwners : List Seat := [⟨101, 1, 1⟩, ⟨102, 2, 1⟩, ⟨103, 3, 1⟩]

/-- A lane of three owners of weight 1 with T = 2: persons 1, 2, 3 with
ownerships 101, 102, 103; owner state 100; "open" 99. -/
def aLane (timer : Option Nat := none) (signatures : Bool := false) : State :=
  State.lane threeOwners 2 100 99 timer signatures

/-- A base of the same three owners. Sign-in way 7 is item 90 and way 8 is
item 89; person n holds key 10 + n; persons 1 to 4 have signed in. -/
def aBase : State :=
  State.base threeOwners 2 100 [(90, 7), (89, 8)] [(91, 1, 11), (92, 2, 12), (93, 3, 13)]
    [(94, 1), (95, 2), (96, 3), (97, 4)]

/-- That base as a lane reads it before any act of the base. -/
def aRecord : BaseRecord := [policyOf aBase]

/-- The same base under the third pass: the sign-in ways sit in the policy,
and each person's key and vault entry in her own record (law 56). A lane reads
of it what it reads of `aBase`. -/
def aBase3 : State :=
  State.base3 threeOwners 2 100 [(90, 7), (89, 8)] [(91, 1, 11), (92, 2, 12), (93, 3, 13)]
    [(94, 1), (95, 2), (96, 3), (97, 4)]

/-! ## 1. Shape -/

/-- Laws 2, 54 (**pending L25**). "A refused act uses up its id and changes
nothing else." (§1) Whatever the line says to an act that it does not take,
started, ended and reached stay as they were. The record gains that act with
its refusal if it was judged, and nothing if it was answered or got a word.

**Restated.** Before the third pass it said that the three components do not
change. Law 54 has the line keep a refused act's id, so the record is said
too. -/
def refusedChangesNothing : Prop :=
  ∀ (t : Table) (base : BaseRecord) (l : Line) (a : Act),
    l.answer t base a ≠ .judged .taken →
    (l.step t base a).state = l.state ∧
    ((l.step t base a).record = l.record ∨
      ∃ w, (l.step t base a).record =
        l.record ++ [⟨a, .refused w, judgingPoint t l.state a, actRoot a l.state.started⟩])

/-- Laws 1, 7. "Three things, each a fold of the taken acts, each only
growing." (§3) -/
def theStateOnlyGrows : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (a : Act),
    (∃ more, (step t base s a).1.started = s.started ++ more) ∧
    (∃ more, (step t base s a).1.ended = s.ended ++ more) ∧
    ∀ pl, (reachedOf s pl).le (reachedOf (step t base s a).1 pl)

/-- Laws 26, 27. "A taken act starts items, ends ids and moves its place's
clock" (§1): it ends the ids it names and no other. -/
def theGateEndsOnlyWhatIsNamed : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (a : Act),
    (step t base s a).2 = .taken → (step t base s a).1.ended = s.ended ++ a.ends

/-- Laws 13, 14, 46. "Verdicts are equal under any bytes map [or] index"
(§16.1): beside any bytes and any index fold, the line is the line that the
acts alone give. -/
def verdictsIgnoreBytesAndIndexes : Prop :=
  ∀ (ι : Type) (t : Table) (base : BaseRecord) (fold : ι → Judged → ι) (w : World ι)
    (h : List (Act × List Nat)),
    (World.run t base fold w h).line = (h.map (·.1)).foldl (Line.step t base) w.line

/-- Laws 3, 4. "Verdicts are equal under any … other lane" (§16.1): after
any interleaving, a lane's line is what its own acts alone give. -/
def lanesDoNotReadEachOther : Prop :=
  ∀ (t : Table) (base : BaseRecord) (st : Store) (h : List (Nat × Act)) (n : Nat),
    (Store.run t base st h).line n =
      (st.line n).map (fun l =>
        ((h.filter (fun x => x.1 == n)).map (·.2)).foldl (Line.step t base) l)

/-- Law 17. "At most one owner act lands per owner state. This holds by
shape." (§7) -/
def oneOwnerActPerOwnerState : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (h : List Act) (x : Id),
    ((run t base s h).record.filter (fun j =>
      j.verdict == .taken &&
        j.act.starts.any (fun st => st.kind == .ownerState && st.replaces == some x))).length ≤ 1

/-- Laws 26, 42. "It starts once … and its id is never used again" (§2); "an
id starts once" (§12). -/
def anIdStartsOnce : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (h : List Act),
    distinct (s.started.map (·.id)) = true →
    distinct ((run t base s h).state.started.map (·.id)) = true

/-! `aTakenActIsNotTakenAgain` stood here. It is **retired**: it was the form
of "an act id is used once" that the three components could hold. Law 54 says
more, and the line now keeps its act ids: `anActIdIsUsedOnce`,
`aRepeatIsAnsweredNotJudged` and `nobodyElseUsesHerIds` in item 10. As it was
written, for every table, it is also false of a table that reads the record
first: there an act that the three functions would take is not taken when its
id is used, so it is not in the line when it arrives again. -/

/-! ## 2. Silence -/

/-- Law 18, with law 17's "T of at least 1", said of a winning family: the
owners can reach T; nobody wins with no voice; with two or more owners, none
reaches T alone. -/
def Family.Lawful (F : Family) : Prop :=
  distinct F.owners = true ∧ F.wins F.owners = true ∧ F.wins [] = false ∧
  (2 ≤ F.owners.length → ∀ o ∈ F.owners, F.wins [o] = false)

/-- No two disjoint winning sets. -/
def Family.NoRace (F : Family) : Prop :=
  ∀ S S' : List Nat, F.wins S = true → F.wins S' = true → ∃ x, x ∈ S ∧ x ∈ S'

/-- Laws 18, 21. "Silence keeps law 18 for every number of owners" (§12),
for every winning family (§16.2), while an owner remains. -/
def silenceKeepsLaw18 : Prop :=
  ∀ (F : Family) (out : List Nat),
    F.Lawful → (∃ o, o ∈ F.owners ∧ o ∉ out) → (F.silence out).Lawful

/-- Law 21. "'No two disjoint winning sets' [is] kept for every winning
family." (§16.2) -/
def silenceKeepsNoRace : Prop :=
  ∀ (F : Family) (out : List Nat),
    F.NoRace → (∃ o, o ∈ F.owners ∧ o ∉ out) → (F.silence out).NoRace

/-- Laws 17, 21. "For weights of at least 1 this equals law 21's 'lower of T
and the weight of the owners who remain'." (§9) -/
def silenceIsThePagesRule : Prop :=
  ∀ (ws : List (Nat × Nat)) (T : Nat) (out S : List Nat),
    distinct (ws.map (·.1)) = true → (∀ w ∈ ws, 1 ≤ w.2) →
    ((Family.weighted ws T).silence out).wins S = (Family.pageRule ws T out).wins S

/-- Law 17. "Weights (5, 0, 1) with T = 6 show the floor of 1 cannot be
dropped." (§9) -/
def theFloorOfOneIsNeeded : Prop :=
  ((Family.weighted [(1, 5), (2, 0), (3, 1)] 6).silence [1]).wins [3] ≠
    (Family.pageRule [(1, 5), (2, 0), (3, 1)] 6 [1]).wins [3]

/-- Law 21. "Weights (2, 2, 2) with T = 5 show why law 21 lets several be
removed in one act." (§9) -/
def severalAreRemovedInOneAct : Prop :=
  ((Family.weighted [(1, 2), (2, 2), (3, 2)] 5).silence [3]).wins [1] = false ∧
  ((Family.weighted [(1, 2), (2, 2), (3, 2)] 5).silence [2, 3]).wins [1] = true

/-- Laws 17, 18. "A race at (1,1,1,1; 2)." (§16.2) -/
def aRaceAtFourOwnersOfOne : Prop :=
  ¬ (Family.weighted [(1, 1), (2, 1), (3, 1), (4, 1)] 2).NoRace

/-- Laws 17, 18. "… and none at (2,2,2; 3)." (§16.2) -/
def noRaceAtThreeOwnersOfTwo : Prop :=
  (Family.weighted [(1, 2), (2, 2), (3, 2)] 3).NoRace

/-- Two of founders 1, 2, 3 and two of investors 4, 5, 6. -/
def twoMajorities (S : List Nat) : Bool :=
  decide (2 ≤ ([1, 2, 3].filter S.contains).length) &&
    decide (2 ≤ ([4, 5, 6].filter S.contains).length)

/-- Law 17; `LAWS.md` section L, "one T cannot say it". "No single (weights,
T) gives 'a majority of founders and of investors'." (§16.2) -/
def noWeightsForTwoSeatKinds : Prop :=
  ¬ ∃ (ws : List (Nat × Nat)) (T : Nat),
    ∀ S : List Nat, (Family.weighted ws T).wins S = twoMajorities S

/-! ## 3. Grounding -/

/-- Laws 25, 27. "An end unseats exactly what was lent below it." (§16.3) -/
def anEndUnseatsExactlyWhatHangsOnIt : Prop :=
  ∀ (started : List Item) (ended : List Id) (x i : Id),
    chainLive started (ended ++ [x]) (started.length + 1) i =
      (chainLive started ended (started.length + 1) i &&
        !(i == x || hangsUnder started i x))

/-- A sound state stays sound. -/
def soundIsKept : Prop :=
  ∀ t ∈ [Table.v3, Table.page], ∀ (base : BaseRecord) (s : State) (a : Act),
    s.sound = true → (step t base s a).1.sound = true

/-- Law 26. "Ended is ended"; "re-giving revives nothing" (§16.3): an id
that does not stand never stands again. -/
def endedIsEnded : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (a : Act) (i : Id),
    s.sound = true → (find s.started i).any (fun it => it.slot.isNone) = true →
    stands s.started s.ended i = false →
    stands (step t base s a).1.started (step t base s a).1.ended i = false

/-- Laws 25, 26, 27. A taken act unseats only what it ends by name and what
hangs on that. -/
def onlyWhatHangsFalls : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (a : Act) (i : Id),
    (step t base s a).2 = .taken →
    (find s.started i).any (fun it => it.slot.isNone) = true →
    stands s.started s.ended i = true → i ∉ a.ends →
    (∀ e ∈ a.ends, hangsUnder s.started i e = false) →
    stands (step t base s a).1.started (step t base s a).1.ended i = true

/-- Law 27. "Removing an owner ends her ownership only: what she lent from
it falls, what she gave stands, and any other permission she holds stays." -/
def whatAnOwnerGaveStands : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (a : Act) (g : Item),
    (step t base s a).2 = .taken → (startsState a).isSome = true →
    g ∈ s.started → find s.started g.id = some g →
    g.kind = .given → g.hangs = false → g.slot = none →
    stands s.started s.ended g.id = true → g.id ∉ a.ends →
    stands (step t base s a).1.started (step t base s a).1.ended g.id = true

/-- A permission on a part: a given right, a lent one, or a release
(law 45). -/
def Kind.isRight : Kind → Bool
  | .given | .lent | .release => true
  | _ => false

/-- Laws 24, 25, 45. "No start exceeds its source" (§16.3): a right that is
started comes from a live right its sender holds, and is no wider.

**Restated.** A release (law 45) is counted with the given and the lent
rights: it is lent from a see on its source. -/
def noStartExceedsItsSource : Prop :=
  ∀ t ∈ [Table.v3, Table.page], ∀ (base : BaseRecord) (s : State) (a : Act),
    (step t base s a).2 = .taken →
    ∀ st ∈ a.starts, st.kind.isRight = true →
      ∃ (it : Item) (r q : Right),
        it ∈ s.started ∧ st.src = some it.id ∧ it.holder = a.sender.who ∧
        stands s.started s.ended it.id = true ∧
        st.payload = .body (.right r) ∧ rightOn it a.place = some q ∧ r.within q = true

/-- Laws 25, 26. "No give under a lend" (§16.3): a right started from a
source that hangs, hangs.

**Restated.** A release is counted, as above. -/
def noGiveUnderALend : Prop :=
  ∀ t ∈ [Table.v3, Table.page], ∀ (base : BaseRecord) (s : State) (a : Act),
    (step t base s a).2 = .taken →
    ∀ st ∈ a.starts, st.kind.isRight = true →
      ∀ it : Item, st.src = some it.id → find s.started it.id = some it →
        it.hangs = true → st.hangs = true

/-- Laws 25, 28. "Nothing lent ends its source" (§16.3): whoever ends a
right holds it, or holds an id it came from, or stands on her ownership. The
power never comes from below.

**Restated.** A release is counted, as above. -/
def nothingLentEndsItsSource : Prop :=
  ∀ t ∈ [Table.v3, Table.page], ∀ (base : BaseRecord) (s : State) (a : Act),
    (step t base s a).2 = .taken →
    ∀ e ∈ a.ends, ∀ it : Item, find s.started e = some it →
      it.kind.isRight = true →
      it.holder = a.sender.who ∨
      (∃ j ∈ ancestors s.started false (s.started.length + 1) e,
        (find s.started j).any (fun x => x.holder == a.sender.who) = true) ∨
      ownsNow a s.started = true

/-- The live rights of a state, without their ids. -/
def liveRights (s : State) : List (Party × Right) :=
  s.started.filterMap (fun it =>
    if it.kind.isRight && stands s.started s.ended it.id then
      (match it.payload with
       | .body (.right r) => some (it.holder, r)
       | _ => none)
    else none)

/-- A live right hangs on `x`. -/
def lentUnder (s : State) (x : Id) : Bool :=
  s.started.any (fun it =>
    it.kind.isRight && stands s.started s.ended it.id &&
      hangsUnder s.started it.id x &&
      (match it.payload with
       | .body (.right _) => true
       | _ => false))

/-- Law 26. "An end by one owner can be undone by another, up to id, exactly
when nothing was lent under it." (§12) Ending the given right `x` and giving
the same right again to the same holder brings back the live rights, up to
id, exactly when nothing was lent under `x`.

**Restated.** The live rights now count a release (law 45), which is lent as
any right is. Law 52 no longer gives "what another owner can undo" as its
reason, so this is a fact about law 26 alone. -/
def theCleanEnd : Prop :=
  ∀ t ∈ [Table.v3, Table.page], ∀ (base : BaseRecord) (s : State) (e g : Act)
    (x : Id) (it : Item) (st : Start),
    s.sound = true → find s.started x = some it → it.kind = .given →
    stands s.started s.ended x = true →
    e.starts = [] → e.ends = [x] →
    g.starts = [st] → g.ends = [] → st.kind = .given →
    st.holder = it.holder → st.payload = it.payload →
    (step t base s e).2 = .taken →
    (step t base (step t base s e).1 g).2 = .taken →
    ((liveRights (step t base (step t base s e).1 g).1).Perm (liveRights s) ↔
      lentUnder s x = false)

/-! ## 4. Floor -/

/-- Laws 19, 20, 21 (**pending L20**). "Must take. A rightful end, within the
ceilings, from a sender whose sign-in way is live, is taken in every state
and for every data setting." (§6) Said of every act of level 0 that starts or
ends something: no rule, no limit, no close and no policy refuses it.

**Restated.** It now asks that the act starts or ends something: an act that
does neither is refused on `Table.v3` (L20). `Live` is asked with the meaning
of "stale" that the table gives it, which is none where stale is a rule of the
part (law 39). -/
def mustTake : Prop :=
  ∀ t ∈ [Table.v3, Table.page], ∀ (base : BaseRecord) (s : State) (a : Act),
    liveWith t.staleInLive a s.started s.ended = true →
    Backed a s.started s.sent s.ended (judgingPoint t s a) (signInsFor t base s a) t = true →
    a.starts.length + a.ends.length + a.standsOn.length ≤ t.code.maxAct →
    (a.starts ≠ [] ∨ a.ends ≠ []) →
    a.level t s.started = 0 →
    judge t base s a = .taken

/-- Laws 19, 20. "The level-0 lemma. Ending an id at level 0 never turns a
refused act into a taken one, given all four: one line; a fixed judging
point; limits that count acts and not things held; a judging point that does
not depend on the sender's see." (§6) -/
def theLevelZeroLemma : Prop :=
  ∀ t ∈ [Table.v3, Table.page], ∀ (base : BaseRecord) (s : State) (e a : Act),
    s.sound = true → e.starts = [] → e.level t s.started = 0 →
    (step t base s e).2 = .taken →
    judgingPoint t (step t base s e).1 a = judgingPoint t s a →
    judge t base s a ≠ .taken →
    judge t base (step t base s e).1 a ≠ .taken

/-- The lemma without "one line". An end at level 0 in the base turns a
refused act of a lane into a taken one.

**Restated.** Before the third pass the end was one owner of the base ending a
sign-in way. That takes T now, and it changes the policy, so it is not at
level 0 (law 22). The end that does it under the third pass is the revoking of
a key (law 19: it only takes away). -/
def levelZeroNeedsOneLine : Prop :=
  ∃ (e : Act) (s : State) (h : List Act) (a : Act),
    e.starts = [] ∧ e.level Table.v3 aBase3.started = 0 ∧
    (runBase Table.v3 aBase3 [e]).1.verdicts = [.taken] ∧
    verdictAfter Table.v3 (runBase Table.v3 aBase3 []).2 s h a ≠ .taken ∧
    verdictAfter Table.v3 (runBase Table.v3 aBase3 [e]).2 s h a = .taken

/-- The lemma without "a fixed judging point": an end at level 0 moves a
clock, and a refused act is taken. -/
def levelZeroNeedsAFixedJudgingPoint : Prop :=
  ∃ (timer : Option Nat) (h : List Act) (e a : Act),
    e.starts = [] ∧
    e.level Table.v3 (run Table.v3 aRecord (aLane timer) h).state.started = 0 ∧
    verdictAfter Table.v3 aRecord (aLane timer) h e = .taken ∧
    verdictAfter Table.v3 aRecord (aLane timer) h a ≠ .taken ∧
    verdictAfter Table.v3 aRecord (aLane timer) (h ++ [e]) a = .taken

/-- The lemma without "limits that count acts and not things held": where a
limit counts what is held, an end at level 0 frees room, at the same judging
point. -/
def levelZeroNeedsLimitsThatCountActs : Prop :=
  ∃ (h : List Act) (e a : Act),
    e.starts = [] ∧
    e.level { Table.v3 with countHeld := true }
      (run { Table.v3 with countHeld := true } aRecord aLane h).state.started = 0 ∧
    verdictAfter { Table.v3 with countHeld := true } aRecord aLane h e = .taken ∧
    judgingPoint { Table.v3 with countHeld := true }
        (run { Table.v3 with countHeld := true } aRecord aLane (h ++ [e])).state a =
      judgingPoint { Table.v3 with countHeld := true }
        (run { Table.v3 with countHeld := true } aRecord aLane h).state a ∧
    verdictAfter { Table.v3 with countHeld := true } aRecord aLane h a ≠ .taken ∧
    verdictAfter { Table.v3 with countHeld := true } aRecord aLane (h ++ [e]) a = .taken

/-- The lemma without "a judging point that does not depend on the sender's
see" (**P1**, option B): where a writer who cannot see is judged at her own
stamp, ending her own see sheds the part's clock, though no clock moved. -/
def levelZeroNeedsAJudgingPointApartFromSee : Prop :=
  ∃ (base : BaseRecord) (h : List Act) (e a : Act),
    e.starts = [] ∧
    e.level { Table.v3 with blindAtOwnStamp := true }
      (run { Table.v3 with blindAtOwnStamp := true } base aLane h).state.started = 0 ∧
    verdictAfter { Table.v3 with blindAtOwnStamp := true } base aLane h e = .taken ∧
    reachedOf (run { Table.v3 with blindAtOwnStamp := true } base aLane (h ++ [e])).state
        a.place =
      reachedOf (run { Table.v3 with blindAtOwnStamp := true } base aLane h).state
        a.place ∧
    verdictAfter { Table.v3 with blindAtOwnStamp := true } base aLane h a ≠ .taken ∧
    verdictAfter { Table.v3 with blindAtOwnStamp := true } base aLane (h ++ [e]) a = .taken

/-! ## 5. The writer who cannot see (the laws before the third pass)

These stand as facts, on `Table.page` and on `Table.v3` alike
(`Machine/Pairs.lean` runs both). Before the third pass they were a clash of
laws 7 and 36. Law 36 now says that what judges a writer is hers to learn,
the point she was judged at among it, so they are no longer a finding against
the laws. -/

/-- A judge: the verdict on an act after a history of a lane. -/
abbrev Judge := BaseRecord → State → List Act → Act → Verdict

/-- It gives her the part's clock (law 7): it is the page's judge. -/
def Judge.atThePartsClock (J : Judge) : Prop :=
  ∀ base s h a, J base s h a = verdictAfter Table.page base s h a

/-- Her verdict depends only on her view (law 36): two histories that she
cannot tell apart, her receipts among what she reads (law 40), give her act
the same verdict. The view is taken per root person. -/
def Judge.byHerViewOnly (J : Judge) : Prop :=
  ∀ base s h₁ h₂ a p, a.sender.who = .person p →
    (run Table.page base s h₁).seenBy p = (run Table.page base s h₂).seenBy p →
    J base s h₁ a = J base s h₂ a

/-- Laws 7, 29, 36, 40. "No judge gives her the part's clock, her verdict,
and a verdict that depends only on her view." (§16.5) -/
def theWriterWhoCannotSee : Prop :=
  ¬ ∃ J : Judge, J.atThePartsClock ∧ J.byHerViewOnly

/-- Laws 36, 40. Her receipt tells her what her view did not: after two
histories she could not tell apart, she reads two different receipts. -/
def herReceiptTellsThePartsClock : Prop :=
  ∃ (base : BaseRecord) (h₁ h₂ : List Act) (a : Act) (p : Nat),
    a.sender.who = .person p ∧
    (run Table.page base aLane h₁).seenBy p = (run Table.page base aLane h₂).seenBy p ∧
    (run Table.page base aLane (h₁ ++ [a])).seenBy p ≠
      (run Table.page base aLane (h₂ ++ [a])).seenBy p

/-! ## 6. Authority seams (the laws before the third pass)

Each is a history that the laws before the third pass let through, kept on
`Table.page` as the record. `Machine/Pairs.lean` runs the same history on
`Table.v3`, where the law named here refuses it. -/

/-- Laws 22, 28. "Global rules changed below T through a handed part"
(§16.6): in the base, a global rule is changed and no voice was ever given.
Closed by laws 22 and 56 (answer 4). -/
def globalRulesChangeBelowT : Prop :=
  ∃ h : List Act,
    (∀ j ∈ (runBase Table.page aBase h).1.record, ∀ st ∈ j.act.starts, st.kind ≠ .voice) ∧
    ∃ j ∈ (runBase Table.page aBase h).1.record,
      j.verdict = .taken ∧ ∃ st ∈ j.act.starts, st.kind = .globalRule

/-- Laws 28, 32, 33. "Another's key written" (§16.6): in the base, a taken
act starts a key that its sender does not hold. Closed by law 56 (answer 4);
`onlyAPersonAddsHerKey` in item 10. -/
def anothersKeyIsWritten : Prop :=
  ∃ h : List Act, ∃ j ∈ (runBase Table.page aBase h).1.record,
    j.verdict = .taken ∧ ∃ st ∈ j.act.starts, st.kind = .key ∧ st.holder ≠ j.act.sender.who

/-- Laws 2, 17. "A voice for a close that survives a change of owner state"
(§16.6): a voice is given, an owner act is taken after it, and a close that
cites the voice is taken after that. Closed by law 53 (answer 1), by
default. -/
def aVoiceSurvivesAChangeOfOwners : Prop :=
  ∃ (h₁ h₂ h₃ : List Act) (v o c : Act),
    (∃ st ∈ v.starts, st.kind = .voice ∧ st.id ∈ c.standsOn) ∧
    (startsState o).isSome = true ∧ c.ends = [99] ∧
    verdictAfter Table.page aRecord aLane h₁ v = .taken ∧
    verdictAfter Table.page aRecord aLane (h₁ ++ [v] ++ h₂) o = .taken ∧
    verdictAfter Table.page aRecord aLane (h₁ ++ [v] ++ h₂ ++ [o] ++ h₃) c = .taken

/-- Laws 20, 47. "An erase by T in a closed lane" (§16.6): a closed lane
takes no voice, so another's bytes are erased there only by voices given
before the close. On `Table.v3` this is false, by law 20 (call 8, answer 12):
`aClosedLaneStillTakes` in item 10. -/
def noVoiceInAClosedLane : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act),
    openOf s = .closed → (∃ st ∈ a.starts, st.kind = .voice) →
    judge Table.page base s a ≠ .taken

/-- Laws 17, 18. "One person with two ownerships" (§16.6): a lane reaches an
owner state in which one person's ownerships reach T alone while another
person owns too. Closed by law 18 (list 3): `everyOwnerStateMeetsLaw18`. -/
def onePersonReachesTAlone : Prop :=
  ∃ (h : List Act) (x : Id) (os : OwnerState) (p : Nat),
    ownerState (run Table.page aRecord aLane h).state.started = some (x, os) ∧
    os.T ≤ ((os.seats.filter (fun s => s.person == p)).map (·.weight)).foldl (· + ·) 0 ∧
    ∃ s ∈ os.seats, s.person ≠ p

/-! ## 7. The base and doors

The first two are on `Table.page`, as the record. The others are on
`Table.v3`: they are what a door can still do under the third pass, and what
law 58's assumptions are for. -/

/-- Laws 3, 30. "The stale read inside the base" (§16.7): the base takes an
act that ends sign-in way 8, and after it takes an act sent through way 8.
Closed by law 7 (list 3). -/
def theBaseReadsItsOwnPast : Prop :=
  ∃ e a : Act, e.starts = [] ∧ e.ends = [89] ∧ a.sender.verifier = 8 ∧
    a.sender.who ≠ .system ∧
    (runBase Table.page aBase [e, a]).1.verdicts = [.taken, .taken]

/-- Law 7 (list 3) closes it: judged at its own position, the second act is
never taken. -/
def theBaseAtItsOwnPositionDoesNot : Prop :=
  ∀ e a : Act, e.starts = [] → e.ends = [89] → a.sender.verifier = 8 →
    a.sender.who ≠ .system →
    (runBase { Table.page with baseAtOwnPosition := true } aBase [e, a]).1.verdicts ≠
      [.taken, .taken]

/-- Laws 7, 32, 58. "The window in which a revoked key still passes" (§16.7):
the base's newest point holds no such key, and a voice signed with it is
taken, because its door stamped an older base point and the fixed path has not
moved past the change. Law 58 assumes that a door's base point is at most a
set distance behind; an "I am here" closes the window in its lane
(`anIAmHereClosesTheKeyWindow`). -/
def aRevokedKeyStillSigns : Prop :=
  ∃ (base : BaseRecord) (v : Act) (p k : Nat),
    v.sender.who = .person p ∧ v.sender.key = some k ∧
    (p, k) ∉ (base.at (base.length - 1)).keys ∧
    (∃ st ∈ v.starts, st.kind = .voice) ∧
    judge Table.v3 base (aLane (signatures := true)) v = .taken

/-- Signatures are on: in the base, and in a lane that opted in (law 32). A
lane that is not made yet has none. -/
def signaturesOn (t : Table) (s : State) : Bool :=
  inBase t s.started || (ownerState s.started).any (fun x => x.2.signatures)

/-- Law 32. What closes the window: where signatures are on, a voice signed
with a key that the base does not hold at the judging point is refused.

**Restated.** "Signatures are on" is now read for a line that may not be made
yet (law 55): such a line has none. -/
def aVoiceNeedsAKeyHeldAtTheJudgingPoint : Prop :=
  ∀ (base : BaseRecord) (s : State) (v : Act) (p k : Nat),
    v.sender.who = .person p → v.sender.key = some k →
    signaturesOn Table.v3 s = true →
    (∃ st ∈ v.starts, st.kind = .voice) →
    (p, k) ∉ (base.at (judgingPoint Table.v3 s v).base).keys →
    judge Table.v3 base s v ≠ .taken

/-- Laws 5, 21. "Capture by a time stamp ahead" (§16.7): with the timer on,
acts of owner 1 alone leave her the only owner. It does not say that a stamp
is ahead: `aStampAheadCapturesALane` does. -/
def captureByATimeStampAhead : Prop :=
  ∃ h : List Act, (∀ a ∈ h, a.sender.who = .person 1) ∧
    (ownerState (run Table.v3 aRecord (aLane (timer := some 10)) h).state.started).map
        (fun x => x.2.seats.map (·.person)) = some [1]

/-- Laws 21, 30 (**pending section L**: "the ending of a sign-in way").
"Removal below T by a revoked sign-in way and one challenger" (§16.7): after
the base ends sign-in way 8, a lane refuses an "I am here" of owner 2 and ends
with owner 1 alone, though law 30 says that ending a way ends no ownership by
itself.

**Restated.** Before the third pass one owner of the base ended the way. By
law 22 it now takes T: the base's history is every act taken, and the way is
gone from its newest point. -/
def removalBelowTByARevokedSignInWay : Prop :=
  ∃ (hb : List Act) (h : List Act),
    (runBase Table.v3 aBase3 hb).1.verdicts.all (· == .taken) = true ∧
    (runBase Table.v3 aBase3 hb).1.verdicts.length = hb.length ∧
    8 ∉ (policyOf (runBase Table.v3 aBase3 hb).1.state).ways ∧
    (∃ j ∈ (run Table.v3 (runBase Table.v3 aBase3 hb).2 (aLane (timer := some 10))
          h).record,
      j.act.sender.who = .person 2 ∧ (∃ st ∈ j.act.starts, st.kind = .here) ∧
        j.verdict = .refused .backed) ∧
    (ownerState (run Table.v3 (runBase Table.v3 aBase3 hb).2 (aLane (timer := some 10))
        h).state.started).map (fun x => x.2.seats.map (·.person)) = some [1]

/-! ## 8. Stale (the laws before the third pass)

On `Table.page`, where the meaning of "stale" is fixed in the code. They show
that three meanings differ, which is why law 39 now makes it a rule of the
part with a default (answer 3). `Machine/Pairs.lean` runs the same acts on
`Table.v3` with each meaning as a part's own rule. -/

/-- Law 39. "The three-act trace that separates the meanings of §7"
(§16.8): three acts on which "the named row is the latest" and "the
named row was not replaced" give different verdicts. -/
def staleLatestOrNotReplaced : Prop :=
  ∃ h : List Act, h.length = 3 ∧
    (run { Table.page with stale := .latest } aRecord aLane h).verdicts ≠
      (run { Table.page with stale := .notReplaced } aRecord aLane h).verdicts

/-- Law 39. Three acts on which "the named row is the
latest" and "the named row is the only live row" give different verdicts. -/
def staleLatestOrAllLive : Prop :=
  ∃ h : List Act, h.length = 3 ∧
    (run { Table.page with stale := .latest } aRecord aLane h).verdicts ≠
      (run { Table.page with stale := .allLive } aRecord aLane h).verdicts


/-! ## 9. After the mend of 15 December 2026

Added when items 1 to 8 had been proved and three holes in the core were
mended: a voice and a challenge could leave the fixed path, and a second owner
state in one act was not checked.

The first and the last five are strong forms: they say what the plain words of
four statements above said and their Lean did not. The others are what the
mend makes hold. -/

/-- Laws 7, 17, 32. An "I am here" closes "the window in which a revoked key
still passes" (§16.7). The base holds key `k` of person `p` at no point from
`n` on. Once the line has taken an "I am here" stamped at `n` or later, no
voice signed with that key is taken: whatever acts come between, and whatever
place and stamp the voice carries.

**Restated.** "Is taken" is now said of the line and not of the three
functions: by law 54 an "I am here" that the three functions would take is
not taken when its id is used. -/
def anIAmHereClosesTheKeyWindow : Prop :=
  ∀ (base : BaseRecord) (s : State) (h₁ h₂ : List Act) (c v : Act) (p k n : Nat),
    (∀ m, n ≤ m → (p, k) ∉ (base.at m).keys) →
    (∃ st ∈ c.starts, st.kind = .here) → n ≤ c.stamp.base →
    answerAfter Table.v3 base s h₁ c = .judged .taken →
    v.sender.who = .person p → v.sender.key = some k →
    (∃ st ∈ v.starts, st.kind = .voice) →
    signaturesOn Table.v3 (run Table.v3 base s (h₁ ++ [c] ++ h₂)).state = true →
    verdictAfter Table.v3 base s (h₁ ++ [c] ++ h₂) v ≠ .taken

/-- The kinds of the fixed path (law 17). -/
def Kind.onFixedPath : Kind → Bool
  | .ownership | .ownerState | .lane | .voice | .challenge | .here => true
  | _ => false

/-- Laws 7, 17, 21. An owner act, a voice, a challenge and an "I am here" are
taken only on the fixed path, and are judged at the later of their own stamp
and the fixed path's clock. So a challenge starts there too (law 21). -/
def theFixedPathIsNotTheSendersChoice : Prop :=
  ∀ t ∈ [Table.v3, Table.page], ∀ (base : BaseRecord) (s : State) (a : Act),
    (step t base s a).2 = .taken →
    (∃ st ∈ a.starts, st.kind.onFixedPath = true) →
    a.place = .fixed ∧ judgingPoint t s a = a.stamp.later (reachedOf s .fixed)

/-- Law 7 (**pending section L**: "where an act that takes T sits"). An act
that ends something sits where that thing sits: a close on the fixed path, the
end of a right on the right's part, an erase by T on the part of the bytes. -/
def anEndSitsWhereWhatItEndsSits : Prop :=
  ∀ t ∈ [Table.v3, Table.page], ∀ (base : BaseRecord) (s : State) (a : Act),
    (step t base s a).2 = .taken →
    ∀ e ∈ a.ends, ∀ it : Item, find s.started e = some it → a.place = it.place

/-- Law 17; §2 "Slot", "a place that holds one value at a time". An act adds
at most one item to a slot. -/
def anActAddsOneItemToASlot : Prop :=
  ∀ t ∈ [Table.v3, Table.page], ∀ (base : BaseRecord) (s : State) (a : Act)
    (k : Kind) (pl : Place) (sl : Nat × Nat),
    (slotItems (step t base s a).1.started k pl (some sl)).length ≤
      (slotItems s.started k pl (some sl)).length + 1

/-- `P` holds of every owner state that is reached from `s`: in a lane, beside
any base, and in the base itself. -/
def everyOwnerStateReached (t : Table) (s : State) (P : OwnerState → Prop) : Prop :=
  (∀ (base : BaseRecord) (h : List Act) (x : Id) (os : OwnerState),
    ownerState (run t base s h).state.started = some (x, os) → P os) ∧
  (∀ (h : List Act) (x : Id) (os : OwnerState),
    ownerState (runBase t s h).1.state.started = some (x, os) → P os)

/-- Law 17, "a number T of at least 1". T is at least 1 in every owner state
that is reached, if it is in the first. -/
def tIsAtLeastOneInEveryOwnerState : Prop :=
  ∀ t ∈ [Table.v3, Table.page], ∀ s : State,
    (∀ x os, ownerState s.started = some (x, os) → 1 ≤ os.T) →
    everyOwnerStateReached t s (fun os => 1 ≤ os.T)

/-- Law 18, in the form of `Family.Lawful`: in every owner state that is
reached the owners can reach T, nobody wins with no voice, and with two or more
ownerships none reaches T alone, if it is so in the first. And on `Table.v3`
owners are counted by person: in every owner state that is reached no person
holds two ownerships, if none does in the first.

**Restated.** The second half is new (law 18, list 3). With it "two or more
ownerships" is "two or more owners". On `Table.page` the second half is false:
`onePersonReachesTAlone`. -/
def everyOwnerStateMeetsLaw18 : Prop :=
  (∀ t ∈ [Table.v3, Table.page], ∀ s : State,
    (∀ x os, ownerState s.started = some (x, os) → os.family.Lawful) →
    everyOwnerStateReached t s (fun os => os.family.Lawful)) ∧
  (∀ s : State,
    (∀ x os, ownerState s.started = some (x, os) →
      distinct (os.seats.map (·.person)) = true) →
    everyOwnerStateReached Table.v3 s (fun os => distinct (os.seats.map (·.person)) = true))

/-- The owner states sit in one slot on the fixed path (§2 "Slot"), as in
every first state. -/
def oneOwnerSlot (s : State) : Bool :=
  s.started.all (fun it =>
    it.kind != .ownerState || (it.place == .fixed && it.slot == some (0, 0)))

/-- Law 17. "It names the owner state it was written against, and is refused
if that state has changed since." Every owner act that is taken, the making of
a lane apart, stands on the current owner state and names it as the one it
replaces, and no two owner acts that the line takes had the same one.

**Restated.** The act that makes a lane (law 55) says its first owner state
and has none to name, so the first half leaves it out. In the second half the
first act is one the line took (law 54), not one the three functions would
take. -/
def everyOwnerActHasItsOwnState : Prop :=
  ∀ t ∈ [Table.v3, Table.page], ∀ (base : BaseRecord) (s : State),
    oneOwnerSlot s = true →
    (∀ (h : List Act) (a : Act), (startsState a).isSome = true →
      makes t a (run t base s h).state.started = false →
      verdictAfter t base s h a = .taken →
      ∃ x os, ownerState (run t base s h).state.started = some (x, os) ∧ x ∈ a.standsOn ∧
        ∀ st ∈ a.starts, st.kind = .ownerState → st.replaces = some x) ∧
    (∀ (h₁ h₂ : List Act) (a b : Act), (startsState a).isSome = true →
      (startsState b).isSome = true → answerAfter t base s h₁ a = .judged .taken →
      verdictAfter t base s (h₁ ++ [a] ++ h₂) b = .taken →
      (ownerState (run t base s h₁).state.started).map (·.1) ≠
        (ownerState (run t base s (h₁ ++ [a] ++ h₂)).state.started).map (·.1))

/-- It never takes what the page's judge refuses, so nothing that the policy at
the part's clock refuses (laws 7, 9). -/
def Judge.neverLooser (J : Judge) : Prop :=
  ∀ base s h a, J base s h a = .taken → verdictAfter Table.page base s h a = .taken

/-- It takes what the page's judge takes wherever the part's clock is not past
the act's own stamp, so wherever the clock decides nothing. -/
def Judge.takesWhereTheClockIsNotAhead (J : Judge) : Prop :=
  ∀ base s h a, (reachedOf (run Table.page base s h).state a.place).le a.stamp →
    verdictAfter Table.page base s h a = .taken → J base s h a = .taken

/-- Laws 7, 36. "No judge" (§16.5), said of every judge and not only of the
page's own: none keeps the part's clock, takes what the clock does not touch,
and depends only on what the writer may see. By law 36 the point she was
judged at is hers to learn, so the laws no longer ask for such a judge. -/
def noJudgeForTheWriterWhoCannotSee : Prop :=
  ¬ ∃ J : Judge, J.neverLooser ∧ J.takesWhereTheClockIsNotAhead ∧ J.byHerViewOnly

/-- A history with the true time at which each act is judged. The machine does
not read it. -/
abbrev Timed := List (Nat × Act)

/-- The true time never goes back. -/
def Timed.inOrder (h : Timed) : Prop := (h.map (·.1)).Pairwise (· ≤ ·)

/-- Law 58's second assumption: the time each door stamped is within the set
distances of the true time, behind as well as ahead. -/
def Timed.within (h : Timed) (d : Door) : Prop :=
  ∀ x ∈ h, x.1 ≤ x.2.stamp.time + d.behind ∧ x.2.stamp.time ≤ x.1 + d.ahead

/-- In a lane whose silence timer is set to `set`, owner 1 is left alone by
acts that are all hers, in less true time than `set`. -/
def Timed.captures (h : Timed) (set : Nat) : Prop :=
  h.inOrder ∧ (∀ x ∈ h, x.2.sender.who = .person 1) ∧
  (∀ x ∈ h, ∀ y ∈ h, y.1 < x.1 + set) ∧
  (ownerState (run Table.v3 aRecord (aLane (timer := some set))
    (h.map (·.2))).state.started).map (fun x => x.2.seats.map (·.person)) = some [1]

/-- Laws 5, 21, 58. "Capture by a time stamp ahead" (§16.7), with the stamp
said to be ahead: the last act's alone is, and every other stamp is the true
time. It is what law 58's bound ahead is for. -/
def aStampAheadCapturesALane : Prop :=
  ∃ (h : Timed) (last : Nat × Act), Timed.captures (h ++ [last]) 10 ∧
    (∀ x ∈ h, x.2.stamp.time = x.1) ∧ last.1 < last.2.stamp.time

/-- Laws 5, 21, 58. No stamp has to be ahead: on a fixed path that has been
quiet, challenges stamped behind the true time do the same. It is what law
58's bound behind is for (answer 15). -/
def aStampBehindCapturesALane : Prop :=
  ∃ h : Timed, Timed.captures h 10 ∧ ∀ x ∈ h, x.2.stamp.time ≤ x.1

/-- An item that this start would leave, for `answers`, which reads its
holder, its kind and what it names. -/
def Start.asItem (st : Start) (pl : Place) : Item := { toStartOf := st, place := pl }

/-- Laws 21, 58 (**pending P16**, and **step 0: law 21** for which acts
answer). What law 58's two bounds give. Every stamp is within the two
distances of the true time. Then an owner act that ends an ownership with
voices that do not reach T follows a challenge against that owner by at least
the set time less the sum of the two distances, and the line took no answer
of hers in between: no "I am here", and no voice that answers under the
table.

**Restated.** Before the third pass it had one distance, behind, and no stamp
ahead. Law 58 bounds both sides (answers 14 and 15), so the margin is their
sum. "No answer of hers" now covers a voice, as law 21 has it; before it said
only an "I am here". -/
def silenceTakesTheSetTime : Prop :=
  ∀ t ∈ [Table.v3, Table.page], ∀ (base : BaseRecord) (seats : List Seat)
    (T : Nat) (stateId laneId : Id) (timer : Option Nat) (signatures : Bool)
    (d : Door) (h : Timed) (now : Nat) (a : Act) (x : Id) (os : OwnerState) (o : Id),
    let s := State.lane seats T stateId laneId timer signatures
    let s₁ := (run t base s (h.map (·.2))).state
    Timed.inOrder (h ++ [(now, a)]) → Timed.within (h ++ [(now, a)]) d →
    (startsState a).isSome = true → judge t base s₁ a = .taken →
    ownerState s₁.started = some (x, os) →
    os.family.wins (votersOf a s₁.started) = false →
    o ∈ a.ends →
    ∃ (seat : Seat) (set : Nat) (h₁ h₂ : Timed) (since : Nat) (c : Act),
      seat ∈ os.seats ∧ seat.id = o ∧ os.timer = some set ∧
      h = h₁ ++ [(since, c)] ++ h₂ ∧ since + set ≤ now + (d.behind + d.ahead) ∧
      answerAfter t base s (h₁.map (·.2)) c = .judged .taken ∧
      (∃ st ∈ c.starts, st.kind = .challenge ∧ st.payload = .body (.person seat.person)) ∧
      ∀ (h₃ h₄ : Timed) (y : Nat × Act), h₂ = h₃ ++ [y] ++ h₄ →
        answerAfter t base s ((h₁ ++ [(since, c)] ++ h₃).map (·.2)) y.2 = .judged .taken →
        ∀ st ∈ y.2.starts, answers t seat.person (st.asItem y.2.place) = false

/-- Laws 21, 58 (**pending P16**). Inside both of law 58's bounds, a timer set
at the sum of the two distances gives no time at all: every act is sent at one
true time, every stamp is within the distances, and owner 1 is left alone. -/
def aTimerAtTheSumRemovesAtOnce : Prop :=
  ∃ (d : Door) (h : Timed), Timed.within h d ∧ (∀ x ∈ h, ∀ y ∈ h, x.1 = y.1) ∧
    Timed.captures h (d.behind + d.ahead)

/-! ## 10. What the third pass adds (15 December 2026)

Stated when the core was brought in line with `LAWS.md` as committed in
`a1bb6a51`. Each is on `Table.v3`, or on every table that has the field it
names. -/

/-! ### The line keeps its act ids (law 54) -/

/-- Law 1. "A line only grows", said of the fourth thing the judge reads: the
record never loses an act. -/
def theRecordOnlyGrows : Prop :=
  ∀ (t : Table) (base : BaseRecord) (l : Line) (a : Act),
    ∃ more, (l.step t base a).record = l.record ++ more

/-- Law 54. "An id is used once in a line." Where the line reads its record
first, no two acts in the record carry one id that is its sender's own. -/
def anActIdIsUsedOnce : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (h : List Act), t.idsOnce = true →
    (((run t base s h).record.filter (fun j => j.act.idOk)).map (fun j => j.act.id)).Nodup

/-- Law 54. "The same act arriving again under it is answered and not judged
again, and another thing under it gets a word and changes nothing." -/
def aRepeatIsAnsweredNotJudged : Prop :=
  ∀ (t : Table) (base : BaseRecord) (l : Line) (a : Act) (j : Judged), t.idsOnce = true →
    a.idOk = true → l.held a.id = some j →
    l.step t base a = l ∧
    l.answer t base a = (if j.act.sent = a.sent then .again j.verdict else .used)

/-- Law 54. "The gate checks the sender's half, so nobody else can use her
ids." An act under an id that does not carry its own sender is refused, and
every id the line holds is held as before. -/
def nobodyElseUsesHerIds : Prop :=
  ∀ (t : Table) (base : BaseRecord) (l : Line) (a : Act), t.idsOnce = true →
    a.id.sender ≠ a.sender.who →
    l.answer t base a = .judged (.refused .code) ∧
    ∀ i, (l.step t base a).held i = l.held i

/-! ### The cause of a stored reaction's act (laws 42, 44, 45)

All four rest on what the core's stamp holds, which is a session's choice
until L26 is answered. -/

/-- The table of the third pass with law 44's number set to `n`. -/
def v3WithMaxCauses (n : Nat) : Table :=
  { Table.v3 with code := { Table.v3.code with maxCauses := n } }

/-- Law 42 (**pending L26**). "A person's own acts carry no cause part." An
act that is taken carries a cause exactly when a stored reaction sent it. -/
def onlyAReactionCarriesACause : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act),
    judge Table.v3 base s a = .taken → a.cause.isSome = a.sender.who.isReaction

/-- Laws 42, 54 (**pending L26**). "A second run does not fire it twice." The
line takes at most one act of one stored reaction for one cause. -/
def aCauseFiresAReactionOnce : Prop :=
  ∀ (base : BaseRecord) (s : State) (h : List Act) (r : Party) (x : ActId),
    ((run Table.v3 base s h).record.filter (fun j =>
      j.verdict == .taken && j.act.sender.who == r &&
        j.act.cause.any (fun c => c.act == x))).length ≤ 1

/-- Law 44 (**pending L26**, and **section L** for the number). "A chain of
causes has a maximum length." Whatever the number is, an act that the line
takes carries a chain no longer than it. And the chain is true to the line:
where the line holds the act that fired the reaction, that act was taken, it
sat where the stamp says, and its chain was one shorter. -/
def aChainOfCausesHasAMaximum : Prop :=
  ∀ (n : Nat) (base : BaseRecord) (s : State) (h : List Act) (a : Act),
    answerAfter (v3WithMaxCauses n) base s h a = .judged .taken →
    a.depth ≤ n ∧
    ∀ c k, a.cause = some c → (run (v3WithMaxCauses n) base s h).held c.act = some k →
      k.verdict = .taken ∧ c.place = some k.act.place ∧ a.depth = k.act.depth + 1

/-- Law 45 (**pending L26**). "Stored code run by the core writes only into
the part it read", unless it has a release. An act of a stored reaction that
the line takes sits where the act that fired it sat, in this line; or its
sender stands on a live release, which it holds. Where the line holds the act
that fired it, that release is from the part that act sat in. Where it does
not, the cause sits in another lane, and the release is one of this lane: no
gate can ask more of it (law 3). -/
def aReactionWritesWhereItsCauseSat : Prop :=
  ∀ (base : BaseRecord) (s : State) (h : List Act) (a : Act) (c : Cause),
    answerAfter Table.v3 base s h a = .judged .taken → a.cause = some c →
    (∃ k, (run Table.v3 base s h).held c.act = some k ∧ a.place = k.act.place) ∨
    ∃ it ∈ (run Table.v3 base s h).state.started,
      it.kind = .release ∧ it.holder = a.sender.who ∧ it.id ∈ a.standsOn ∧
      stands (run Table.v3 base s h).state.started (run Table.v3 base s h).state.ended it.id
        = true ∧
      ∀ k, (run Table.v3 base s h).held c.act = some k →
        ∃ p r, k.act.place = .part p ∧ it.payload = .body (.right r) ∧ r.part = p ∧
          r.see = true

/-- Law 45. "A release from a person who may see the source." A release that
is started is sent by a person, goes to a stored reaction, is lent, and names
a part with see. That the person holds a live see on that part is
`noStartExceedsItsSource`. -/
def aReleaseIsAPersonsToAReaction : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .release →
      a.sender.who.isPerson = true ∧ st.holder.isReaction = true ∧ st.hangs = true ∧
      ∃ r, st.payload = .body (.right r) ∧ r.see = true ∧ a.place = .part r.part

/-! ### Giving (law 24) -/

/-- Law 24. "Nobody raises her own standing." Nobody gives a permission to
herself. A give stands on its own (law 26): a copy that she gave herself would
outlive the permission she made it from, and the person who gave her that one
could no longer end it. That this is what "raises her own standing" asks is
this session's reading. -/
def nobodyGivesToHerself : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .given → st.holder ≠ a.sender.who

/-! ### An act that does nothing (L20) -/

/-- Law 7, "only a taken act moves them" (**pending L20**: no law says this).
An act that starts nothing and ends nothing is refused, so nobody moves a
place's clock without standing there. -/
def anActThatDoesNothingIsRefused : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act),
    a.starts = [] → a.ends = [] → judge Table.v3 base s a ≠ .taken

/-! ### A closed lane (law 20) -/

/-- Law 20 (**pending L23**). "Removal by silence still works in it; nothing
else changes its owners." In a closed lane an owner act is taken only if it
rests on silence. -/
def aClosedLaneKeepsItsOwnersButForSilence : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act),
    openOf s = .closed → (startsState a).isSome = true →
    judge Table.v3 base s a = .taken →
    restsOnSilence Table.v3 a s.started s.sent (judgingPoint Table.v3 s a) = true

/-- Law 20 (**pending L23**). What a closed lane still takes. In the lane of
three, after its close, every act of a history is taken, and among them are a
voice, a challenge, an owner act, and the end of a hold on bytes. -/
def aClosedLaneStillTakes : Prop :=
  ∃ (timer : Option Nat) (h₁ h₂ : List Act),
    openOf (run Table.v3 aRecord (aLane timer) h₁).state = .closed ∧
    (run Table.v3 aRecord (aLane timer) (h₁ ++ h₂)).verdicts.all (· == .taken) = true ∧
    (run Table.v3 aRecord (aLane timer) (h₁ ++ h₂)).verdicts.length = (h₁ ++ h₂).length ∧
    (∃ a ∈ h₂, ∃ st ∈ a.starts, st.kind = .voice) ∧
    (∃ a ∈ h₂, ∃ st ∈ a.starts, st.kind = .challenge) ∧
    (∃ a ∈ h₂, (startsState a).isSome = true) ∧
    (∃ a ∈ h₂, ∃ e ∈ a.ends,
      (find (run Table.v3 aRecord (aLane timer) h₁).state.started e).any
        (fun it => it.kind == .hold) = true)

/-! ### Making a lane (law 55) -/

/-- Law 55 (**pending step 0: law 55**, for a lane that an agent makes). "A
lane is born with one owner: the person who made it, or the person whose agent
made it." The one act that a line with nothing in it takes says one owner
state, of one seat; and its sender is that person, or the base holds her as
the person at the root of the sender's right to make lanes. -/
def aLaneIsBornWithOneOwner : Prop :=
  ∀ (base : BaseRecord) (a : Act), judge Table.v3 base {} a = .taken →
    ∃ os seat, statesOf a = [os] ∧ os.seats = [seat] ∧
      (a.sender.who = .person seat.person ∨
        (a.sender.who, seat.person) ∈
          ((base.at (judgingPoint Table.v3 {} a).base).makers.map (·.2)))

/-! ### The base's own kinds (laws 22, 52, 56)

Each is said of one act in any state. A kind that only the base holds starts
only in the base, so these are about the base's line. -/

/-- Law 56. "Only a person adds a key for herself." An act that is taken and
starts a key is sent by the person who holds it. -/
def onlyAPersonAddsHerKey : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .key →
      st.holder = a.sender.who ∧ ∃ p, a.sender.who = .person p

/-- Law 56 (**pending P15**). "Her first key by signing in, and any further
key signed by a key she already has", with "first" read as first ever. A
person who has ever had a key gets another only by an act signed with a key
that the base holds for her at the point the act is judged at. So once her
last key is revoked, she gets none. -/
def noKeyAfterTheLastIsRevoked : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (p : Nat),
    judge Table.v3 base s a = .taken →
    (∃ st ∈ a.starts, st.kind = .key ∧ st.holder = .person p) →
    (∃ it ∈ s.started, it.kind = .key ∧ it.holder = .person p) →
    ∃ k, a.sender.key = some k ∧ (p, k) ∈ (base.at (judgingPoint Table.v3 s a).base).keys

/-- Laws 22, 52 (**pending step 0: law 52**, and **L24** for the hand). "A
change to the base's policy takes T, unless by T the base's owners handed that
piece to someone." An act that is taken and starts a piece of the policy, or
ends one that sits in the policy, cites voices that win, or its sender stands
on a live hand of that piece, which she holds. -/
def aPolicyChangeTakesTOrAHand : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (k : Kind),
    judge Table.v3 base s a = .taken → isPiece Table.v3 k = true →
    ((∃ st ∈ a.starts, st.kind = k) ∨
      ∃ e ∈ a.ends, (find s.started e).any (fun it => it.kind == k && it.place == .policy)
        = true) →
    (∃ x os, ownerState s.started = some (x, os) ∧
      os.family.wins (votersOf a s.started) = true) ∨
    ∃ hd ∈ s.started,
      hd.kind = .hand ∧ hd.holder = a.sender.who ∧ hd.payload = .body (.piece k) ∧
      hd.id ∈ a.standsOn ∧ stands s.started s.ended hd.id = true

/-- Laws 52, 56 (**pending step 0: law 52**). "A key is revoked by its person,
or by the base's owners by T." An act that is taken and ends a key that sits
in a person's record is sent by the key's holder, or cites voices that win. -/
def aKeyIsRevokedByItsPersonOrByT : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (e : Id) (it : Item) (p : Nat),
    judge Table.v3 base s a = .taken → e ∈ a.ends →
    find s.started e = some it → it.kind = .key → it.place = .person p →
    it.holder = a.sender.who ∨
    ∃ x os, ownerState s.started = some (x, os) ∧
      os.family.wins (votersOf a s.started) = true

end Machine

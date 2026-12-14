import Machine.Core

/-!
# The statements of `MACHINE.md` §16, items 1 to 8

Each statement is a named `Prop`. None is proved here: a second session
proves them. Above each: the laws, and the sentence of `MACHINE.md` it
states. **Pending (P n)** or **(L n)** marks a statement that rests on an
open question of `PASS-3.md`; it is stated for the page as written.

Items 1 to 4 are about the machine. Items 5 to 8 are findings about the page
and are stated against `Table.page`. `Machine/Pairs.lean` holds a test pair
for each.

A statement that is `∀ t ∈ [Table.machine, Table.page]` reads the table's
entries and is claimed for those two values only. A statement that is
`∀ t` is claimed for every table.
-/

namespace Machine

/-! ## What the statements are said over -/

/-- The verdict on `a` after the history `h`. -/
def verdictAfter (t : Table) (base : BaseRecord) (s : State) (h : List Act) (a : Act) :
    Verdict :=
  judge t base (run t base s h).state a

/-- The sign-in ways and keys that `Backed` is given for `a` (**L1**). -/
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

/-! ## 1. Shape -/

/-- Law 2. "A refused act changes nothing." (§1) -/
def refusedChangesNothing : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (a : Act),
    (step t base s a).2 ≠ .taken → (step t base s a).1 = s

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

/-- Laws 2, 42 (**pending L18**). "An act id is used once" (§16.1), in the
form the three components can hold: an act that was taken, and started or
ended an id, is never taken again. The page's own form is not stated: see
`core-report.md`. -/
def aTakenActIsNotTakenAgain : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (h h' : List Act) (a : Act),
    (a.starts ≠ [] ∨ a.ends ≠ []) →
    verdictAfter t base s h a = .taken →
    verdictAfter t base s (h ++ [a] ++ h') a ≠ .taken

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
  ∀ t ∈ [Table.machine, Table.page], ∀ (base : BaseRecord) (s : State) (a : Act),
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

/-- Laws 24, 25. "No start exceeds its source" (§16.3): a right that is
started comes from a live right its sender holds, and is no wider. -/
def noStartExceedsItsSource : Prop :=
  ∀ t ∈ [Table.machine, Table.page], ∀ (base : BaseRecord) (s : State) (a : Act),
    (step t base s a).2 = .taken →
    ∀ st ∈ a.starts, (st.kind = .given ∨ st.kind = .lent) →
      ∃ (it : Item) (r q : Right),
        it ∈ s.started ∧ st.src = some it.id ∧ it.holder = a.sender.who ∧
        stands s.started s.ended it.id = true ∧
        st.payload = .body (.right r) ∧ rightOn it a.place = some q ∧ r.within q = true

/-- Laws 25, 26. "No give under a lend" (§16.3): a right started from a
source that hangs, hangs. -/
def noGiveUnderALend : Prop :=
  ∀ t ∈ [Table.machine, Table.page], ∀ (base : BaseRecord) (s : State) (a : Act),
    (step t base s a).2 = .taken →
    ∀ st ∈ a.starts, (st.kind = .given ∨ st.kind = .lent) →
      ∀ it : Item, st.src = some it.id → find s.started it.id = some it →
        it.hangs = true → st.hangs = true

/-- Laws 25, 28. "Nothing lent ends its source" (§16.3): whoever ends a
right holds it, or holds an id it came from, or stands on her ownership. The
power never comes from below. -/
def nothingLentEndsItsSource : Prop :=
  ∀ t ∈ [Table.machine, Table.page], ∀ (base : BaseRecord) (s : State) (a : Act),
    (step t base s a).2 = .taken →
    ∀ e ∈ a.ends, ∀ it : Item, find s.started e = some it →
      (it.kind = .given ∨ it.kind = .lent) →
      it.holder = a.sender.who ∨
      (∃ j ∈ ancestors s.started false (s.started.length + 1) e,
        (find s.started j).any (fun x => x.holder == a.sender.who) = true) ∨
      ownsNow a s.started = true

/-- The live rights of a state, without their ids. -/
def liveRights (s : State) : List (Party × Right) :=
  s.started.filterMap (fun it =>
    if (it.kind == .given || it.kind == .lent) && stands s.started s.ended it.id then
      (match it.payload with
       | .body (.right r) => some (it.holder, r)
       | _ => none)
    else none)

/-- A live right hangs on `x`. -/
def lentUnder (s : State) (x : Id) : Bool :=
  s.started.any (fun it =>
    (it.kind == .given || it.kind == .lent) && stands s.started s.ended it.id &&
      hangsUnder s.started it.id x &&
      (match it.payload with
       | .body (.right _) => true
       | _ => false))

/-- Laws 26, 52 (**pending L9**). "An end by one owner can be undone by
another, up to id, exactly when nothing was lent under it." (§12) Ending the
given right `x` and giving the same right again to the same holder brings
back the live rights, up to id, exactly when nothing was lent under `x`. -/
def theCleanEnd : Prop :=
  ∀ t ∈ [Table.machine, Table.page], ∀ (base : BaseRecord) (s : State) (e g : Act)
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

/-- Laws 19, 20, 21 (**pending L14**). "Must take. A rightful end, within the
ceilings, from a sender whose sign-in way is live, is taken in every state
and for every data setting." (§6) Said of every act of level 0: no rule, no
limit and no close refuses it. -/
def mustTake : Prop :=
  ∀ t ∈ [Table.machine, Table.page], ∀ (base : BaseRecord) (s : State) (a : Act),
    liveWith t.stale a s.started s.ended = true →
    Backed a s.started s.ended (judgingPoint t s a) (signInsFor t base s a) t = true →
    a.starts.length + a.ends.length + a.standsOn.length ≤ t.code.maxAct →
    a.level t s.started = 0 →
    judge t base s a = .taken

/-- Laws 19, 20. "The level-0 lemma. Ending an id at level 0 never turns a
refused act into a taken one, given all four: one line; a fixed judging
point; limits that count acts and not things held; a judging point that does
not depend on the sender's see." (§6) -/
def theLevelZeroLemma : Prop :=
  ∀ t ∈ [Table.machine, Table.page], ∀ (base : BaseRecord) (s : State) (e a : Act),
    s.sound = true → e.starts = [] → e.level t s.started = 0 →
    (step t base s e).2 = .taken →
    judgingPoint t (step t base s e).1 a = judgingPoint t s a →
    judge t base s a ≠ .taken →
    judge t base (step t base s e).1 a ≠ .taken

/-- The lemma without "one line" (**pending P7**: the page as written lets
one owner of the base end a sign-in way). An end at level 0 in the base turns
a refused act of a lane into a taken one. -/
def levelZeroNeedsOneLine : Prop :=
  ∃ (e : Act) (s : State) (h : List Act) (a : Act),
    e.starts = [] ∧ e.level Table.page aBase.started = 0 ∧
    (runBase Table.page aBase [e]).1.verdicts = [.taken] ∧
    verdictAfter Table.machine (runBase Table.page aBase []).2 s h a ≠ .taken ∧
    verdictAfter Table.machine (runBase Table.page aBase [e]).2 s h a = .taken

/-- The lemma without "a fixed judging point": an end at level 0 moves a
clock, and a refused act is taken. -/
def levelZeroNeedsAFixedJudgingPoint : Prop :=
  ∃ (timer : Option Nat) (h : List Act) (e a : Act),
    e.starts = [] ∧
    e.level Table.machine (run Table.machine aRecord (aLane timer) h).state.started = 0 ∧
    verdictAfter Table.machine aRecord (aLane timer) h e = .taken ∧
    verdictAfter Table.machine aRecord (aLane timer) h a ≠ .taken ∧
    verdictAfter Table.machine aRecord (aLane timer) (h ++ [e]) a = .taken

/-- The lemma without "limits that count acts and not things held": where a
limit counts what is held, an end at level 0 frees room, at the same judging
point. -/
def levelZeroNeedsLimitsThatCountActs : Prop :=
  ∃ (h : List Act) (e a : Act),
    e.starts = [] ∧
    e.level { Table.machine with countHeld := true }
      (run { Table.machine with countHeld := true } aRecord aLane h).state.started = 0 ∧
    verdictAfter { Table.machine with countHeld := true } aRecord aLane h e = .taken ∧
    judgingPoint { Table.machine with countHeld := true }
        (run { Table.machine with countHeld := true } aRecord aLane (h ++ [e])).state a =
      judgingPoint { Table.machine with countHeld := true }
        (run { Table.machine with countHeld := true } aRecord aLane h).state a ∧
    verdictAfter { Table.machine with countHeld := true } aRecord aLane h a ≠ .taken ∧
    verdictAfter { Table.machine with countHeld := true } aRecord aLane (h ++ [e]) a = .taken

/-- The lemma without "a judging point that does not depend on the sender's
see" (**P1**, option B): where a writer who cannot see is judged at her own
stamp, ending her own see sheds the part's clock, though no clock moved. -/
def levelZeroNeedsAJudgingPointApartFromSee : Prop :=
  ∃ (base : BaseRecord) (h : List Act) (e a : Act),
    e.starts = [] ∧
    e.level { Table.machine with blindAtOwnStamp := true }
      (run { Table.machine with blindAtOwnStamp := true } base aLane h).state.started = 0 ∧
    verdictAfter { Table.machine with blindAtOwnStamp := true } base aLane h e = .taken ∧
    reachedOf (run { Table.machine with blindAtOwnStamp := true } base aLane (h ++ [e])).state
        a.place =
      reachedOf (run { Table.machine with blindAtOwnStamp := true } base aLane h).state
        a.place ∧
    verdictAfter { Table.machine with blindAtOwnStamp := true } base aLane h a ≠ .taken ∧
    verdictAfter { Table.machine with blindAtOwnStamp := true } base aLane (h ++ [e]) a = .taken

/-! ## 5. The writer who cannot see (against the page as written) -/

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

/-- Laws 7, 29, 36, 40 (**pending P1**). "No judge gives her the part's
clock, her verdict, and a verdict that depends only on her view." (§16.5) -/
def theWriterWhoCannotSee : Prop :=
  ¬ ∃ J : Judge, J.atThePartsClock ∧ J.byHerViewOnly

/-- Laws 36, 40 (**pending P1**). Her receipt tells her what her view did
not: after two histories she could not tell apart, she reads two different
receipts. -/
def herReceiptTellsThePartsClock : Prop :=
  ∃ (base : BaseRecord) (h₁ h₂ : List Act) (a : Act) (p : Nat),
    a.sender.who = .person p ∧
    (run Table.page base aLane h₁).seenBy p = (run Table.page base aLane h₂).seenBy p ∧
    (run Table.page base aLane (h₁ ++ [a])).seenBy p ≠
      (run Table.page base aLane (h₂ ++ [a])).seenBy p

/-! ## 6. Authority seams (against the page as written) -/

/-- Laws 22, 28 (**pending P7**). "Global rules changed below T through a
handed part" (§16.6): in the base, a global rule is changed and no voice was
ever given. -/
def globalRulesChangeBelowT : Prop :=
  ∃ h : List Act,
    (∀ j ∈ (runBase Table.page aBase h).1.record, ∀ st ∈ j.act.starts, st.kind ≠ .voice) ∧
    ∃ j ∈ (runBase Table.page aBase h).1.record,
      j.verdict = .taken ∧ ∃ st ∈ j.act.starts, st.kind = .globalRule

/-- Laws 28, 32, 33 (**pending P7**). "Another's key written" (§16.6): in the
base, a taken act starts a key that its sender does not hold. -/
def anothersKeyIsWritten : Prop :=
  ∃ h : List Act, ∃ j ∈ (runBase Table.page aBase h).1.record,
    j.verdict = .taken ∧ ∃ st ∈ j.act.starts, st.kind = .key ∧ st.holder ≠ j.act.sender.who

/-- Laws 2, 17 (**pending P2**). "A voice for a close that survives a change
of owner state" (§16.6): a voice is given, an owner act is taken after it,
and a close that cites the voice is taken after that. -/
def aVoiceSurvivesAChangeOfOwners : Prop :=
  ∃ (h₁ h₂ h₃ : List Act) (v o c : Act),
    (∃ st ∈ v.starts, st.kind = .voice ∧ st.id ∈ c.standsOn) ∧
    (startsState o).isSome = true ∧ c.ends = [99] ∧
    verdictAfter Table.page aRecord aLane h₁ v = .taken ∧
    verdictAfter Table.page aRecord aLane (h₁ ++ [v] ++ h₂) o = .taken ∧
    verdictAfter Table.page aRecord aLane (h₁ ++ [v] ++ h₂ ++ [o] ++ h₃) c = .taken

/-- Laws 20, 47 (**pending P6**, with P2). "An erase by T in a closed lane"
(§16.6): a closed lane takes no voice, so another's bytes are erased there
only by voices given before the close. -/
def noVoiceInAClosedLane : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act),
    openOf s = .closed → (∃ st ∈ a.starts, st.kind = .voice) →
    judge Table.page base s a ≠ .taken

/-- Laws 17, 18 (**pending L4**). "One person with two ownerships" (§16.6):
a lane reaches an owner state in which one person's ownerships reach T alone
while another person owns too. -/
def onePersonReachesTAlone : Prop :=
  ∃ (h : List Act) (x : Id) (os : OwnerState) (p : Nat),
    ownerState (run Table.page aRecord aLane h).state.started = some (x, os) ∧
    os.T ≤ ((os.seats.filter (fun s => s.person == p)).map (·.weight)).foldl (· + ·) 0 ∧
    ∃ s ∈ os.seats, s.person ≠ p

/-! ## 7. The base and doors (against the page as written) -/

/-- Laws 3, 30 (**pending L2**, with P7). "The stale read inside the base"
(§16.7): the base takes an act that ends sign-in way 8, and after it takes an
act sent through way 8. -/
def theBaseReadsItsOwnPast : Prop :=
  ∃ e a : Act, e.starts = [] ∧ e.ends = [89] ∧ a.sender.verifier = 8 ∧
    a.sender.who ≠ .system ∧
    (runBase Table.page aBase [e, a]).1.verdicts = [.taken, .taken]

/-- **L2** closes it: judged at its own position, the second act is never
taken. -/
def theBaseAtItsOwnPositionDoesNot : Prop :=
  ∀ e a : Act, e.starts = [] → e.ends = [89] → a.sender.verifier = 8 →
    a.sender.who ≠ .system →
    (runBase { Table.page with baseAtOwnPosition := true } aBase [e, a]).1.verdicts ≠
      [.taken, .taken]

/-- Laws 7, 32 (**pending P3, P14**). "The window in which a revoked key
still passes" (§16.7): the base's newest point holds no such key, and a
voice signed with it is taken. This holds on the machine's table too. -/
def aRevokedKeyStillSigns : Prop :=
  ∃ (base : BaseRecord) (v : Act) (p k : Nat),
    v.sender.who = .person p ∧ v.sender.key = some k ∧
    (p, k) ∉ (base.at (base.length - 1)).keys ∧
    (∃ st ∈ v.starts, st.kind = .voice) ∧
    judge Table.machine base (aLane (signatures := true)) v = .taken

/-- Law 32. What closes the window: where signatures are on, a voice signed
with a key that the base does not hold at the judging point is refused. An
"I am here" with a newer stamp moves that point. -/
def aVoiceNeedsAKeyHeldAtTheJudgingPoint : Prop :=
  ∀ (base : BaseRecord) (s : State) (v : Act) (p k : Nat),
    v.sender.who = .person p → v.sender.key = some k →
    (isBase s.started || (ownerState s.started).any (fun x => x.2.signatures)) = true →
    (∃ st ∈ v.starts, st.kind = .voice) →
    (p, k) ∉ (base.at (judgingPoint Table.machine s v).base).keys →
    judge Table.machine base s v ≠ .taken

/-- Laws 5, 21 (**pending P14**). "Capture by a time stamp ahead" (§16.7):
with the timer on, acts of owner 1 alone leave her the only owner. This holds
on the machine's table too. -/
def captureByATimeStampAhead : Prop :=
  ∃ h : List Act, (∀ a ∈ h, a.sender.who = .person 1) ∧
    (ownerState (run Table.machine aRecord (aLane (timer := some 10)) h).state.started).map
        (fun x => x.2.seats.map (·.person)) = some [1]

/-- Laws 21, 30 (**pending P7, P14**). "Removal below T by a revoked sign-in
way and one challenger" (§16.7): after one act of the base that ends sign-in
way 8, a lane refuses an "I am here" of owner 2 and ends with owner 1 alone. -/
def removalBelowTByARevokedSignInWay : Prop :=
  ∃ (e : Act) (h : List Act),
    e.starts = [] ∧ e.ends = [89] ∧ (runBase Table.page aBase [e]).1.verdicts = [.taken] ∧
    (∃ j ∈ (run Table.machine (runBase Table.page aBase [e]).2 (aLane (timer := some 10))
          h).record,
      j.act.sender.who = .person 2 ∧ (∃ st ∈ j.act.starts, st.kind = .here) ∧
        j.verdict = .refused .backed) ∧
    (ownerState (run Table.machine (runBase Table.page aBase [e]).2 (aLane (timer := some 10))
        h).state.started).map (fun x => x.2.seats.map (·.person)) = some [1]

/-! ## 8. Stale (against the page as written) -/

/-- Law 39 (**pending P5**). "The three-act trace that separates the meanings
of §7" (§16.8): three acts on which "the named row is the latest" and "the
named row was not replaced" give different verdicts. -/
def staleLatestOrNotReplaced : Prop :=
  ∃ h : List Act, h.length = 3 ∧
    (run { Table.page with stale := .latest } aRecord aLane h).verdicts ≠
      (run { Table.page with stale := .notReplaced } aRecord aLane h).verdicts

/-- Law 39 (**pending P5**). Three acts on which "the named row is the
latest" and "the named row is the only live row" give different verdicts. -/
def staleLatestOrAllLive : Prop :=
  ∃ h : List Act, h.length = 3 ∧
    (run { Table.page with stale := .latest } aRecord aLane h).verdicts ≠
      (run { Table.page with stale := .allLive } aRecord aLane h).verdicts


/-! ## 9. After the mend of 15 December 2026

Added when items 1 to 8 had been proved and three holes in the core were
mended: a voice and a challenge could leave the fixed path, and a second owner
state in one act was not checked. Nothing above this line was changed.

The first and the last five are strong forms: they say what the plain words of
four statements above said and their Lean did not. The others are what the
mend makes hold. -/

/-- Signatures are on: in the base, and in a lane that opted in (law 32). -/
def signaturesOn (s : State) : Bool :=
  isBase s.started || (ownerState s.started).any (fun x => x.2.signatures)

/-- Laws 7, 17, 32. An "I am here" closes "the window in which a revoked key
still passes" (§16.7). The base holds key `k` of person `p` at no point from
`n` on. Once an "I am here" stamped at `n` or later is taken, no voice signed
with that key is taken: whatever acts come between, and whatever place and
stamp the voice carries. -/
def anIAmHereClosesTheKeyWindow : Prop :=
  ∀ (base : BaseRecord) (s : State) (h₁ h₂ : List Act) (c v : Act) (p k n : Nat),
    (∀ m, n ≤ m → (p, k) ∉ (base.at m).keys) →
    (∃ st ∈ c.starts, st.kind = .here) → n ≤ c.stamp.base →
    verdictAfter Table.machine base s h₁ c = .taken →
    v.sender.who = .person p → v.sender.key = some k →
    (∃ st ∈ v.starts, st.kind = .voice) →
    signaturesOn (run Table.machine base s (h₁ ++ [c] ++ h₂)).state = true →
    verdictAfter Table.machine base s (h₁ ++ [c] ++ h₂) v ≠ .taken

/-- The kinds of the fixed path (law 17). -/
def Kind.onFixedPath : Kind → Bool
  | .ownership | .ownerState | .lane | .voice | .challenge | .here => true
  | _ => false

/-- Laws 7, 17, 21. An owner act, a voice, a challenge and an "I am here" are
taken only on the fixed path, and are judged at the later of their own stamp
and the fixed path's clock. So a challenge starts there too (law 21). -/
def theFixedPathIsNotTheSendersChoice : Prop :=
  ∀ t ∈ [Table.machine, Table.page], ∀ (base : BaseRecord) (s : State) (a : Act),
    (step t base s a).2 = .taken →
    (∃ st ∈ a.starts, st.kind.onFixedPath = true) →
    a.place = .fixed ∧ judgingPoint t s a = a.stamp.later (reachedOf s .fixed)

/-- Law 7. An act that ends something sits where that thing sits: a close on
the fixed path, the end of a right on the right's part. -/
def anEndSitsWhereWhatItEndsSits : Prop :=
  ∀ t ∈ [Table.machine, Table.page], ∀ (base : BaseRecord) (s : State) (a : Act),
    (step t base s a).2 = .taken →
    ∀ e ∈ a.ends, ∀ it : Item, find s.started e = some it → a.place = it.place

/-- Law 17; §2 "Slot", "a place that holds one value at a time". An act adds
at most one item to a slot. -/
def anActAddsOneItemToASlot : Prop :=
  ∀ t ∈ [Table.machine, Table.page], ∀ (base : BaseRecord) (s : State) (a : Act)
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
  ∀ t ∈ [Table.machine, Table.page], ∀ s : State,
    (∀ x os, ownerState s.started = some (x, os) → 1 ≤ os.T) →
    everyOwnerStateReached t s (fun os => 1 ≤ os.T)

/-- Law 18, in the form of `Family.Lawful`: in every owner state that is
reached the owners can reach T, nobody wins with no voice, and with two or more
ownerships none reaches T alone, if it is so in the first. -/
def everyOwnerStateMeetsLaw18 : Prop :=
  ∀ t ∈ [Table.machine, Table.page], ∀ s : State,
    (∀ x os, ownerState s.started = some (x, os) → os.family.Lawful) →
    everyOwnerStateReached t s (fun os => os.family.Lawful)

/-- The owner states sit in one slot on the fixed path (§2 "Slot"), as in
every first state. -/
def oneOwnerSlot (s : State) : Bool :=
  s.started.all (fun it =>
    it.kind != .ownerState || (it.place == .fixed && it.slot == some (0, 0)))

/-- Law 17. "It names the owner state it was written against, and is refused
if that state has changed since." Every owner act that is taken stands on the
current owner state and names it as the one it replaces, and no two owner acts
that are taken had the same one. -/
def everyOwnerActHasItsOwnState : Prop :=
  ∀ t ∈ [Table.machine, Table.page], ∀ (base : BaseRecord) (s : State),
    oneOwnerSlot s = true →
    (∀ (h : List Act) (a : Act), (startsState a).isSome = true →
      verdictAfter t base s h a = .taken →
      ∃ x os, ownerState (run t base s h).state.started = some (x, os) ∧ x ∈ a.standsOn ∧
        ∀ st ∈ a.starts, st.kind = .ownerState → st.replaces = some x) ∧
    (∀ (h₁ h₂ : List Act) (a b : Act), (startsState a).isSome = true →
      (startsState b).isSome = true → verdictAfter t base s h₁ a = .taken →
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

/-- Laws 7, 36 (**pending P1**). "No judge" (§16.5), said of every judge and
not only of the page's own: none keeps the part's clock, takes what the clock
does not touch, and depends only on what the writer may see. -/
def noJudgeForTheWriterWhoCannotSee : Prop :=
  ¬ ∃ J : Judge, J.neverLooser ∧ J.takesWhereTheClockIsNotAhead ∧ J.byHerViewOnly

/-- A history with the true time at which each act is judged. The machine does
not read it. -/
abbrev Timed := List (Nat × Act)

/-- The true time never goes back. -/
def Timed.inOrder (h : Timed) : Prop := (h.map (·.1)).Pairwise (· ≤ ·)

/-- No stamp is ahead of the true time, and none is more than `d` behind it. -/
def Timed.near (h : Timed) (d : Nat) : Prop :=
  ∀ x ∈ h, x.2.stamp.time ≤ x.1 ∧ x.1 ≤ x.2.stamp.time + d

/-- In a lane whose silence timer is set to `set`, owner 1 is left alone by
acts that are all hers, in less true time than `set`. -/
def Timed.captures (h : Timed) (set : Nat) : Prop :=
  h.inOrder ∧ (∀ x ∈ h, x.2.sender.who = .person 1) ∧
  (∀ x ∈ h, ∀ y ∈ h, y.1 < x.1 + set) ∧
  (ownerState (run Table.machine aRecord (aLane (timer := some set))
    (h.map (·.2))).state.started).map (fun x => x.2.seats.map (·.person)) = some [1]

/-- Laws 5, 21 (**pending P14**). "Capture by a time stamp ahead" (§16.7), with
the stamp said to be ahead: the last act's alone is, and every other stamp is
the true time. -/
def aStampAheadCapturesALane : Prop :=
  ∃ (h : Timed) (last : Nat × Act), Timed.captures (h ++ [last]) 10 ∧
    (∀ x ∈ h, x.2.stamp.time = x.1) ∧ last.1 < last.2.stamp.time

/-- Laws 5, 21 (**pending P14**). No stamp has to be ahead: on a fixed path
that has been quiet, challenges stamped behind the true time do the same. -/
def aStampBehindCapturesALane : Prop :=
  ∃ h : Timed, Timed.captures h 10 ∧ ∀ x ∈ h, x.2.stamp.time ≤ x.1

/-- Laws 5, 21 (**pending P14**). What a bound on both sides gives. No stamp is
ahead of the true time and none is more than `d` behind. Then an owner act that
ends an ownership with voices that do not reach T follows a challenge against
that owner by at least the set time less `d`, and no "I am here" of hers was
taken in between. -/
def silenceTakesTheSetTime : Prop :=
  ∀ t ∈ [Table.machine, Table.page], ∀ (base : BaseRecord) (seats : List Seat)
    (T : Nat) (stateId laneId : Id) (timer : Option Nat) (signatures : Bool)
    (d : Nat) (h : Timed) (now : Nat) (a : Act) (x : Id) (os : OwnerState) (o : Id),
    let s := State.lane seats T stateId laneId timer signatures
    let s₁ := (run t base s (h.map (·.2))).state
    Timed.inOrder (h ++ [(now, a)]) → Timed.near (h ++ [(now, a)]) d →
    (startsState a).isSome = true → judge t base s₁ a = .taken →
    ownerState s₁.started = some (x, os) →
    os.family.wins (((a.standsOn.filterMap (find s₁.started)).filter
      (fun it => it.kind == .voice)).filterMap (·.src)) = false →
    o ∈ a.ends →
    ∃ (seat : Seat) (set : Nat) (h₁ h₂ : Timed) (since : Nat) (c : Act),
      seat ∈ os.seats ∧ seat.id = o ∧ os.timer = some set ∧
      h = h₁ ++ [(since, c)] ++ h₂ ∧ since + set ≤ now + d ∧
      verdictAfter t base s (h₁.map (·.2)) c = .taken ∧
      (∃ st ∈ c.starts, st.kind = .challenge ∧ st.payload = .body (.person seat.person)) ∧
      ∀ (h₃ h₄ : Timed) (y : Nat × Act), h₂ = h₃ ++ [y] ++ h₄ →
        verdictAfter t base s ((h₁ ++ [(since, c)] ++ h₃).map (·.2)) y.2 = .taken →
        ∀ st ∈ y.2.starts, ¬ (st.kind = .here ∧ st.holder = .person seat.person)

end Machine

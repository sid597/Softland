import Machine.LawsDefs
import Machine.Reached
import Machine.NextAct

namespace Machine.Laws

/-! ## B. Judging (laws 5 to 9, 54, 59)

Run 4 (rule 4, K262): every statement is said of reached lines
(`Machine/Reached.lean`), unless its comment names the words of its law that
speak of every act. Every statement is said of `Table.v5`, the table of the
fifth pass (`.v5` is not a restriction of `.v3`, so nothing of `.v3`
carries); a part that holds of every table takes the table as a parameter.
The next act at a reached line is `nextActAt` (`Machine/NextAct.lean`). Run
3's `BaseStart` and `isPolicyKind` give way to `ReachedBase` and
`Kind.readByPolicy` (`Reached.lean`). **Run 5 (edition 4, D1):** a reached
base begins empty and its first acts are judged (road (b)); no statement of
this section began from `State.base3`, so `ReachedBase`/`ReachedLane` carry
it unchanged. Changed in run 5: `theBaseJudgesAnActByItsNewestPolicy` (D10),
`anActComesThroughALiveSignInWay` (law 23, D1), `aTakenWriteIsWithinTheLimitInForce`
(D11, law 51), `aGlobalRuleLooksOnlyAtTheAct` and `anIdIsMadeForItsLane`
(D2), `aVerdictReadsHerStandingOnlyFromTheIdsItNames` (law 17, the try). -/

/-- Laws 3, 7, 30. "In the base, an act is judged at its own position in the
base's line." Whatever base point its door stamped, the next act of a reached
base is judged by the policy that the base holds when the act arrives, and by
nothing older: the base's line after it is what it would be if that policy
were the base's whole record and the act were stamped at its position.
`theBaseAtItsOwnPositionDoesNot` is one case of it. **(Run 5, D10, law 5:
"It stamps only a base point that exists")** the position is the newest point
that exists, `b.length - 1`, not `b.length`. Claimed for `Table.v5`. -/
def theBaseJudgesAnActByItsNewestPolicy : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), ReachedBase Table.v5 b l →
    (baseStep Table.v5 (l, b) a).1 =
      l.step Table.v5 [policyOf l.state] (a.atBasePoint (b.length - 1))

/-- Laws 9, 23, 30. "The base's policy reaches every lane, and a lane can lift
none of it"; "revoking it stops sign-ins through it from that point on". An act
that is taken at a reached line came through a sign-in way that the base holds
at the point the act is judged at. Only the door's own act of `:system` is its
act that signs a person in, which starts nothing but entries of the email
vault and ends nothing (law 23). A stored reaction's act signs in through no
way. That revoking a way ends no ownership and no permission (law 30) is
stated nowhere yet: a gap, named in the section's report.
**(Run 5, sixth pass, law 23; D1)** "Until the base's policy first holds a
sign-in way, her acts in the base carry a sign-in outcome that names the
deploy in place of a sign-in way … The gate takes that outcome only in the
base, only from the base's first owner, and only until its policy has ever
held a sign-in way." So a taken act came through a way of the base at its
judging point and does not name the deploy; or it names the deploy, at the
base, whose line has never started a sign-in way (an ended way is still
started), and its sender is the base's first owner: the holder of the first
item the base's line started, a key, or, in the empty base, the act is her
first key (one start, a key held by her, unsigned as any first key, law 32).
Claimed for `Table.v5`. **(Run 5, after neon, W3)** Neon (checked in Lean,
`WeakABEFG.lean`, `W3_B_SignInDeployReaction`): the stored reaction's case
did not ask that its outcome names no deploy, so a judge taking any stored
reaction's act that names the deploy passed. Law 23 takes that outcome "only
in the base, only from the base's first owner": a stored reaction's act is
let through only when it does not name the deploy. False on the frozen core
by the cause already in `R5/next-edition.md` ("prove F tier 1": `Backed`
reads `isReaction` before `deploy`; `Ed4.F_Identity.theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay_false`). -/
def anActComesThroughALiveSignInWay : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    ((a.sender.who.isReaction = true ∧ a.sender.deploy = false) ∨
      (a.sender.deploy = false ∧ a.sender.verifier ∈ (policyFor b l.state a).ways) ∨
      (a.sender.deploy = true ∧ l.state.line = .base ∧
        (∀ it ∈ l.state.started, it.kind ≠ .signInWay) ∧
        (l.state.firstOwner = some a.sender.who ∨
          (l.state.started = [] ∧ a.starts.length = 1 ∧
            ∀ st ∈ a.starts, st.kind = .key ∧ st.holder = a.sender.who)))) ∧
    (a.sender.who = .system → (∀ st ∈ a.starts, st.kind = .vault) ∧ a.ends = [])

/-- Laws 9, 13, 39. "The base's policy reaches every lane, and a lane can lift
none of it"; "a stored rule … judges only ordinary writes into its own part".
No rule objects to a row that is taken at a reached line. Not a rule that its
part stores and that was not replaced, run on what the sender may see; not the
code's default on a stale write, where the part stores no rule of its own on
one; and not a global rule of the base at the point the act is judged at,
which is given the act alone. Claimed for `Table.v5`. -/
def aTakenRowMeetsEveryRule : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    ∀ st ∈ a.starts, st.kind = .row →
      (∀ it ∈ l.state.started, ∀ r, it.kind = .rule → it.place = a.place →
        isLatest l.state.started it = true → it.payload = .body (.rule r) →
        r.objects true st (l.state.rowsFor a) = false) ∧
      ((∀ it ∈ l.state.started, ∀ r, it.kind = .rule → it.place = a.place →
          isLatest l.state.started it = true → it.payload = .body (.rule r) →
          r.isStale = false) →
        (Rule.stale .latest).objects true st (l.state.rowsFor a) = false) ∧
      (∀ r ∈ (policyFor b l.state a).globalRules, r.objects true st none = false)

/-- The person at the root of a right: the holder of the right at the top of
the chain of lends it hangs on (after neon, break 3). -/
def rootOfLend (started : List Item) : Nat → Id → Option Party
  | 0, _ => none
  | f + 1, i =>
    match find started i with
    | some it =>
      -- a lend hangs on what it was lent from: the root is the top of the chain
      if it.hangs then
        match it.src with
        | some j => rootOfLend started f j
        | none => none
      else
        match it.holder with
        | .person p => some (.person p)
        | _ => none
    | none => none

/-- The root person an act is counted to (law 43), read here without the
core's `actRoot` or the root the gate stamps: a person herself; an agent the
base's policy lists, the person whose agent it is (Q12, law 60), and an agent
it lists for nobody, the agent itself: never the person at the root of a lend
it uses (law 43: "for an agent she is the person whose agent it is (law 60),
not the person at the root of a lend it uses"; run 4's break, checked in Lean:
an agent kept for nobody, on person 1's lend, was counted to person 1); a run
or a stored reaction, the person at the root of its lend, the first right it
stands on and holds; failing that, itself. **(Run 5, after neon, W21)** Neon
(checked in Lean, `WeakExtra.lean`, `W21_B_LimitCrossPartDrain`): "its lend"
was read as the first right it stands on and holds, on any part, as the
core's `actRoot` reads it, so a stored reaction writing into part 5 from
owner 1's lend, naming first person 4's lend on part 6, was counted to person
4: owner 1's limit is passed by and person 4's is drained (law 44, "no shared
pool exists that one party can drain for the others"). Its lend is now one
on the part the act writes in. Among several of its lends on that part the
first named is taken: law 43 leaves that choice to section L ("finer counts
stay open"). -/
def countedTo (pol : Policy) (started : List Item) (a : Act) : Party :=
  let byLend : Party :=
    match ((a.standsOn.filterMap (find started)).filter
        (fun it => it.holder == a.sender.who && it.place == a.place)).head? with
    | some it => (rootOfLend started (started.length + 1) it.id).getD a.sender.who
    | none => a.sender.who
  match a.sender.who with
  | .person p => .person p
  | .agent n =>
    match pol.agents.find? (·.1 == n) with
    | some (_, p) => .person p
    | none => .agent n
  | _ => byLend

/-- The writes a limit counts, with a count of their own (F033): the rows and
permissions (given, lent, released) started in `pl` that still stand, and
counted to `root`. **(Run 5, D11, law 51: "The code holds no lifetime total
for a lane")** an ended permission is not counted, and a row counts while it
is a live row of its cell (law 39: a row taken with `:replaces` supersedes the
earlier rows of its cell; without it both are kept). An item a taken act of
the line started is counted to that act's root under the policy at the point
it was judged at (after neon, break 2); an item of the state the line started
from, to the root it carries. -/
def writesCountedTo (base : BaseRecord) (l : Line) (pl : Place) (root : Party) : Nat :=
  (l.state.started.filter (fun it =>
    it.place == pl &&
    (it.kind == .row || it.kind == .given || it.kind == .lent || it.kind == .release) &&
    (if it.kind == .row then
       (liveRows (slotItems l.state.started .row it.place it.slot)).any (·.id == it.id)
     else stands l.state.started l.state.ended it.id) &&
    (match l.record.find? (fun j => j.verdict == .taken && j.act.starts.any (·.id == it.id)) with
     | some j => countedTo (base.at j.point.base) l.state.started j.act == root
     | none => it.root == root))).length

/-- Laws 9, 19, 43, 50, 51 (**pending section L**: "finer counts"; the mark
that an ended write still counts is dropped, settled by law 51, "The code
holds no lifetime total for a lane", and D11). "A lane can lift none of it";
"the limit in force is the lower of the lane's limit and the base's cap at the
point the act is judged at". An act that a reached line takes and that starts
a row or a permission in a part keeps the count of its root person's standing
writes there, counted here from the line's record and not by the core's
`countFor`, plus the writes the act itself starts (law 19: rows and
permissions, not its other starts), within the base's cap at the point it is
judged at, whatever the lane's limit says, and within the limit that was set
last in its own place. Run 5 (D10, D11): the count reads what stands and the
act's counted starts; the stamp of a base act is a point that exists.
Claimed for `Table.v5`. **(Run 5, after neon, W21)** The words are kept;
`countedTo` now counts a run's or a stored reaction's act to the root of its
lend on the part it writes in (see there). Expected false on the frozen core
(neon, checked in Lean, `CoreBugs.lean` `Bug2_ActRootHijack` and
`WeakExtra.lean` `rxWriteP4First`): the core's `actRoot` reads the first
right named on any part, so reaction 3's row in part 5 from owner 1's lend,
naming person 4's part 6 lend first, is taken while owner 1 holds three
counted writes there under a limit of 1. -/
def aTakenWriteIsWithinTheLimitInForce : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    l.answer Table.v5 b a = .judged .taken →
    (∃ n, a.place = .part n) →
    (∃ st ∈ a.starts,
      st.kind = .row ∨ st.kind = .given ∨ st.kind = .lent ∨ st.kind = .release) →
    let pol := policyFor b l.state a
    let held := writesCountedTo b l a.place (countedTo pol l.state.started a)
    let own := (a.starts.filter (fun st => st.kind.counted)).length
    (∀ c, pol.cap = some c → held + own ≤ c) ∧
    (∀ m, l.state.limitOf a.place = some m → held + own ≤ m)

/-- Law 9. "A global rule judges rows only, and looks only at the act." A
global rule is taken at a reached line only into the base's policy, and only
one that looks at the act alone; and no act that starts no row is refused in a
rule's name. That a taken row meets every global rule given no rows is in
`aTakenRowMeetsEveryRule`. **(Run 5, D2)** "into the base's policy" is read
from the line, which now says it is the base (`l.state.line = .base`), not
from what it started (`inBase` read edition 3's way). Claimed for
`Table.v5`. **(Run 5, after neon, W4)** Neon (checked in Lean,
`WeakABEFG.lean`, `W4_B_GlobalRuleNonRow`): only a refusal in a rule's name
was held to a row, so a judge refusing a give in the code's name whenever
the policy holds a global rule passed. "Judges rows only": the global rules
the base holds change no verdict on an act that starts no row, whatever
they are. -/
def aGlobalRuleLooksOnlyAtTheAct : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    (judge Table.v5 b l.state a = .taken →
      ∀ st ∈ a.starts, st.kind = .globalRule →
        l.state.line = .base ∧ a.place = .policy ∧
          ∃ r, st.payload = .body (.rule r) ∧ r.actOnly = true) ∧
    (judge Table.v5 b l.state a = .refused .rule → ∃ st ∈ a.starts, st.kind = .row) ∧
    (∀ rs : List Rule, (∀ st ∈ a.starts, st.kind ≠ .row) →
      judge Table.v5 (b.map (fun p => { p with globalRules := rs })) l.state a =
        judge Table.v5 b l.state a)

/-- Laws 42, 54 (**pending L26**, what the cause that the core stamps holds,
and **L30**, a reaction that sends two acts for one cause). "An act's id is
made from its sender and a value she picks; for a stored reaction the value
comes from its cause"; "a person, an agent or a run sends an act with no
cause"; and (fifth pass) "each item that an act starts … has an id of its own:
one 16-byte hash of the act's id and the item's index in the act … and the
same act sent again gives the same ids". (1) An act that a reached line takes
carries its own sender in its id; a stored reaction's act has a cause and its
id is the id of the act that fired it; any other sender's act has no cause and
its id is a value she picked. (2) Its `k`-th start is kept in the line under
`itemId a.id k`, whatever id the act wrote for it: the act's own and the
index, and nothing else. (3) The same act sent again (equal as sent, law 54's
digest) gets the same item ids: this reads the gate alone, so it is said of
every act. The model has no hash: an id is what it was made from (`Id`, the
act's id and the index; `ActId`, the sender, the lane and the pick), so "one
hash", "opaque" and "never the two written side by side" are not in the model,
and neither is "16 bytes". A lane's id is the id of its making act's first
item (`itemId`, through (2)); an agent's is `F_Identity`'s. Claimed for
`Table.v5`. -/
def anIdComesFromItsSenderAndItsCause : Prop :=
  (∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    l.answer Table.v5 b a = .judged .taken →
    a.id.sender = a.sender.who ∧
    (a.sender.who.isReaction = false → a.cause = none ∧ ∃ ln n, a.id = .picked a.sender.who ln n) ∧
    (a.sender.who.isReaction = true → ∃ c, a.cause = some c ∧ a.id = .caused a.sender.who c.act) ∧
    ∀ k (st : Start), a.starts[k]? = some st →
      ∃ it ∈ (l.step Table.v5 b a).state.started,
        it.id = itemId a.id k ∧ it.kind = st.kind ∧ it.holder = st.holder ∧ it.place = a.place) ∧
  (∀ a a' : Act, a.sent = a'.sent →
    (Table.v5.idsOf a).starts.map (·.id) = (Table.v5.idsOf a').starts.map (·.id) ∧
    (Table.v5.idsOf a).starts.map (·.id) = (List.range a.starts.length).map (itemId a.id))

/-- Law 54. "The gate checks the sender's half, so nobody else can use her
ids"; "an id is used once in a line: the same act arriving again under it is
answered and not judged again, and another thing under it gets a word and
changes nothing". At a reached line: (1) when an act is answered again, or
gets the word that its id is used, the act that used the id first was sent by
the same sender (an act under another's id never uses that id up, after neon);
an act answered again gets the verdict kept for that id; and neither changes
the line. (2) The gate: an act whose id's sender half is not its sender is
refused, and uses no id: what the line holds under that id after it is what
it held before. (3) An id is used once: an act under its own id that the line
already holds under an id of its sender's own is answered again or gets the
word, and is not judged. (2) and (3) after neon's break 13 of run 4
(`R4/check-neon-3.md`): (1) alone said nothing of a line that judges every
act. Claimed for `Table.v5`. -/
def nobodyElseUsesHerIds : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    ((l.answer Table.v5 b a = .used ∨ ∃ v, l.answer Table.v5 b a = .again v) →
      (∃ j ∈ l.record, j.act.id = a.id ∧ j.act.sender.who = a.sender.who) ∧
      (∀ v, l.answer Table.v5 b a = .again v → ∃ j ∈ l.record, j.act.id = a.id ∧ j.verdict = v) ∧
      l.step Table.v5 b a = l) ∧
    (a.id.sender ≠ a.sender.who →
      (∃ w, l.answer Table.v5 b a = .judged (.refused w)) ∧
      (l.step Table.v5 b a).held a.id = l.held a.id) ∧
    (a.idOk = true → (∃ j ∈ l.record, j.act.id = a.id ∧ j.act.idOk = true) →
      (l.answer Table.v5 b a = .used ∨ ∃ v, l.answer Table.v5 b a = .again v))

/-- Law 54 (Q9; the arbiter of run 3, on K3). "It is 16 bytes: one hash of the
sender, the lane and the value she picks." **(Run 5, D2)** A reached line
says which line it is: a picked id that it takes carries its own lane's
number, and at the base the base's one fixed id of the code
(`Code.baseLane`; sitting 3, B, a default he let stand). Run 4's form (the
lane of every picked id taken before) follows from it. Claimed for
`Table.v5`. -/
def anIdIsMadeForItsLane : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    l.answer Table.v5 b a = .judged .taken →
    ∀ (w : Party) (ln n : Nat), a.id = .picked w ln n →
      (l.state.line = .base → ln = Table.v5.code.baseLane) ∧
      (∀ m, l.state.line = .lane m → ln = m)

/-- Laws 5, 7 (Q11 row 2). "A base point counts the base's taken acts that
changed its policy or a person's record." One more act at a reached base adds
a point exactly when it is judged, taken, and either sits in the base's policy
or a person's record or changes what the policy holds wherever it sits (a lend
of a right to make lanes on a part, law 55); the point it adds is the policy
after it. An act that adds no point leaves the policy as it was. Claimed for
`Table.v5`. -/
def aBasePointCountsTheActsThatChangeThePolicy : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), ReachedBase Table.v5 b l →
    let y := baseStep Table.v5 (l, b) a
    let changes := y.1.record.length = l.record.length + 1 ∧
      (y.1.record.getLast?.map (·.verdict)) = some .taken ∧
      ((a.place = .policy ∨ ∃ p, a.place = .person p) ∨ policyOf y.1.state ≠ policyOf l.state)
    (changes → y.2 = b ++ [policyOf y.1.state]) ∧
    (¬ changes → y.2 = b ∧ policyOf y.1.state = policyOf l.state)

/-- The kinds an act stands on that are a right she must hold (law 59): her
ownership, a permission given or lent to her, a release, a hand, and a right
to make lanes (law 55: "persons who hold a right given in the base"; the
arbiter of run 3). The owner state and the voices it counts are named too,
and are held by others. -/
def isHeldRight (k : Kind) : Bool :=
  k == .ownership || k == .given || k == .lent || k == .release || k == .hand ||
    k == .maker

/-- What an act may name as it stands (law 59): an item of hers, or one of
the two items of another's that the law lists: "the owner state it was
written against, and the voices it counts" (a voice counts for the act it
agrees to, the content it names). Any other item of another's is not hers.
After neon's break 6 of run 4. -/
def namesAsHers (a : Act) (it : Item) : Bool :=
  it.holder == a.sender.who || it.kind == .ownerState ||
    (it.kind == .voice &&
      (match it.payload with
       | .names c _ => c == contentOf (Table.v5.idsOf a)
       | _ => false))

/-- Law 59. "An act names the ids of what it stands on … and refuses an act
that names a right she does not hold … An act that names an item that is not
hers is refused in the same words as one that names an item that is not
there … A row is never something an act stands on." (1) An act that is taken
at a reached line names only ids that still stand, up their chain (or, in a
draft, the base's rights to make lanes it stands on, law 55), none of them a
row, and each right among them is held by its sender. A right to make lanes is
among the rights she must hold (the arbiter of run 3): in a draft the agent
stands "on its lend in the base" (law 55), which is its own, and
`draftStanding` reads only the makers that the agent holds. (2) The one
refusal (fifth pass): an act that names an id that is not there, and one that
names a right that is not hers, are both refused `.live`, the same words.
"Or none where it needs one" is said where each need is said, not here: a row
and a lend name the right they come from (`aWriteNeedsTheRightToWrite` in E,
`aLendToAnAgentNotHersNeedsTheRightToGive` in F), and an act that takes T
names the owner state and its voices (`onlyAnOwnerActChangesTheOwnerState`,
`votedAsSaid` in D).
After neon's break 6 of run 4 (`R4/check-neon-3.md`): (1) an id of the base
it stands on in a draft is one the lane has not started (C3); an item of the
lane it stands on is hers, or is one of the two that law 59 lets an act name
of another's (`namesAsHers`). (2) The one refusal is said of every item not
hers, not only of a right (another's limit, row, hold, key or vault, or a
voice of another's that it does not count, is answered as an id not there),
and of an id that no longer stands. (3) to (5) say the same of the other ids
an act names: what it ends, a start's source and what a start of another
kind than a row replaces: one she may not see (`seesItem`, as the core reads
it; that the core reads it from every right she holds is
`next-edition.md`'s B_Judging prove 1 line, not this statement's) is
answered as one not there. Claimed for `Table.v5`. -/
def anActStandsOnlyOnRightsSheHolds : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    (judge Table.v5 b l.state a = .taken →
      ∀ i ∈ a.standsOn,
        (find l.state.started i = none ∧
          i ∈ draftStanding (policyFor b l.state a) l.state a) ∨
        (stands l.state.started l.state.ended i = true ∧
          ∀ it, find l.state.started i = some it →
            it.kind ≠ .row ∧ namesAsHers a it = true)) ∧
    (∀ i ∈ a.standsOn,
      (stands l.state.started l.state.ended i = false ∧
        ¬ (find l.state.started i = none ∧
          i ∈ draftStanding (policyFor b l.state a) l.state a)) ∨
      (∃ it, find l.state.started i = some it ∧ namesAsHers a it = false) →
      judge Table.v5 b l.state a = .refused .live) ∧
    (∀ e ∈ a.ends,
      (e ∈ l.state.ended ∨
        ∀ it, find l.state.started e = some it → seesItem l.state a.sender.who it = false) →
      judge Table.v5 b l.state a = .refused .live) ∧
    (∀ st ∈ (Table.v5.idsOf a).starts, ∀ i, st.src = some i →
      (∀ st' ∈ (Table.v5.idsOf a).starts, st'.id ≠ i) →
      i ∉ draftStanding (policyFor b l.state a) l.state a →
      (∀ it, find l.state.started i = some it → seesItem l.state a.sender.who it = false) →
      judge Table.v5 b l.state a = .refused .live) ∧
    (∀ st ∈ (Table.v5.idsOf a).starts, ∀ i, st.kind ≠ .row → st.replaces = some i →
      (∀ it, find l.state.started i = some it → seesItem l.state a.sender.who it = false) →
      judge Table.v5 b l.state a = .refused .live)

/-- Law 59. "A verdict reads her standing from those ids and nowhere else."
(Run 3's pending mark, on whether a part's rule reads what she may see from
the ids or from every right she holds, is settled by law 59 and K252: her tool
names the right; law 13's seeing is read from the ids.) (Law 59's "or none
where it needs one" is not carried here: a judge that takes an act which
names nothing passes this statement. See `anActStandsOnlyOnRightsSheHolds`.)
False on the frozen core (breaker, checked in Lean): the history `hStand` of
`proofs/.lake/scratch/B_Judging/r4break.lean` (person 1 gives person 4 the
write of part 5, then writes row `R1`; person 4 ends `R1` naming only the
write: `.refused .live`), and the same with `giveSee` (a second give, of the
see, that her act does not name) before the end: `.refused .backed`; the
core's test of what an act ends reads `seesItem`, every right she holds
(`aVerdictReadsHerStandingOnlyFromTheIdsItNames_false`).
At a reached line, a right of hers that the act does not name changes no
verdict: starting one more ownership, permission or hand held by her, under a
new id that the act does not name, that is not one the gate makes for the
act's own starts, and that nothing hangs on, and counted to another root (so
that the count of law 43 is not what moves), leaves the verdict as it was. A
lend or release hangs on a right that is started (after neon).
**(Run 5)** Run 4's break is closed by D13 (`namesSee`), as the map says. A
second break, checked in Lean (`R5/tries/aVerdictReadsHerStandingOnlyFromTheIdsItNames.md`):
one more ownership of hers, no seat, makes an owner act on the fixed path
`.refused .backed`, since law 17 has an owner act account for every live
ownership of the lane ("every seat"), which a state reached by the machine
never holds unseated. That is law 17 reading the fixed path, not her standing:
an added ownership is taken here only for an act that starts no owner state
(law 17's "every seat" is asked only of an owner act).
**(Run 5, after the break)** Two breaks of the mend's form (breaker,
`R5/sections/B_Judging-break.md`): (1) checked in Lean
(`.lake/scratch/B_Judging/r5break.lean`): a give of hers placed on the fixed
path, where no reached state holds one, turns the base's first seat act from
`.taken` to `.refused .backed` (D1's `firstSeat` reads "nothing on its fixed
path"), so the added item now sits where the table says its kind sits; (2) by
hand: "not on the fixed path" left out every act on the fixed path, a voice or
a challenge among them, so the carve-out is now only an act that starts an
owner state. Claimed for `Table.v5`. **(Run 5, after neon, W5)** Neon
(checked in Lean, `WeakABEFG.lean`, `W5_B_UnnamedEveryone`): the added right
was one whose holder is her, so a right everyone holds (D6, law 24), which
a person stands on as hers, was never added: a judge letting her write,
naming nothing, while such a right of write exists passed. The added right is
now one she holds (`Item.heldBy`), as `passingARightToAPersonNeedsTheRightToGive`
reads it. -/
def aVerdictReadsHerStandingOnlyFromTheIdsItNames : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (it : Item), nextActAt Table.v5 b l a →
    it.heldBy a.sender.who = true →
    (it.kind = .ownership ∨ it.kind = .given ∨ it.kind = .lent ∨ it.kind = .release ∨
      it.kind = .hand) →
    (Table.v5.entry it.kind).sits.admits it.place = true →
    (it.kind = .ownership → ∀ st ∈ a.starts, st.kind ≠ .ownerState) →
    (it.hangs = true → ∃ x ∈ l.state.started, it.src = some x.id) →
    it.id ∉ l.state.started.map (·.id) → it.id ∉ l.state.ended → it.id ∉ a.named →
    it.id.act ≠ a.id →
    (∀ x ∈ l.state.started, x.src ≠ some it.id) →
    it.root ≠ actRoot a l.state.started (policyFor b l.state a).agents →
    judge Table.v5 b { l.state with started := l.state.started ++ [it] } a =
      judge Table.v5 b l.state a

end Machine.Laws

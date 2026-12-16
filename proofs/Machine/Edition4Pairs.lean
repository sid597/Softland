import Machine.LawsPairs.Fixtures

/-!
# The red guards of edition 4 (run 5, stage 1)

For each cause of the core's fourth edition: a check by evaluation that says
what the law asks, and its twin. Nothing here is a proof.

**Keys.** `R5/cause-map.md` was not on disk when this file was written, so
each guard is keyed by its ledger row (`kNNNRed`, `R3/ledger.md`), by the
answer of sitting 3 it comes from (`roadB…`: answer B; `line7…`: line 7;
`R5/sitting-3-answers.md`), or by the session's line it holds (`cover…`).
The mender maps them onto the map's ids.

- **The red guard** (`…Red`) is true only if the core does what the law asks.
  On edition 3 (`af839ec6`) it fails: by evaluation, or, where the law asks
  the core to hold a thing it has no place for, by not compiling. Such a
  guard is written against the smallest shape that would hold the thing, and
  the shape is in a comment marked `proposed shape`. The mend may change only
  the syntax of such a guard, never what it checks.
- **Its twin** (`…Twin`) is the nearest history the law lets through. It is
  true on edition 3 where it compiles, and stays true after the mend, so a
  core that refuses everything does not pass the red guard's row.
- A guard that passes on edition 3 is named `…Guard`, and its comment says
  why it is still held.

The laws are quoted from `proofs/LAWS.md` at its sixth pass. Only
`Machine.LawsPairs.Fixtures` is imported: every history is written here, so
that this file does not fall when the pair files fall at the mend.

The lane histories run on `Table.v3`, as `Edition3Pairs.lean` does, where
their ids are the numbers written; a history whose meaning needs the ids the
gate makes (the base's first acts; a cover of one exact act) runs on
`Table.v5`, with every id written as the gate makes it, so that the two
tables read the same ids.
-/

namespace Machine.Edition4Pairs

open Machine Machine.Pairs Machine.LawsPairs

/-! ## Helpers -/

/-- Every act was taken, and there was one. -/
def allTaken (vs : List Verdict) : Bool := !vs.isEmpty && vs.all (· == T)

/-- Every act but the last was taken, and the last was refused, in whatever
name. -/
def endsRefused (vs : List Verdict) : Bool :=
  !vs.isEmpty && vs.dropLast.all (· == T) && vs.getLast?.any (· != T)

/-- The id the gate makes for the `i`-th start of sender `s`'s act `n`
(law 54, `madeStarts`): the same under `Table.v3` and `Table.v5` when the
act is written with it. -/
def mk (s : Sender) (n : Nat) (i : Nat := 0) : Id := ⟨own s (Id.ofNat n), i⟩

/-- A narrowing of the right `src` (copied from `Edition3Pairs.lean`). -/
def xNarrow (id : Id) (s : Sender) (src : Id) (holder : Party) (r : Right) (on : List Id) : Act :=
  { id := own s id, sender := s, place := .part r.part,
    starts := [{ id := id, kind := .narrowing, holder := holder, payload := .body (.right r),
                 src := some src }],
    standsOn := on }

/-- The close of `lane3`, passed by A's and B's voices. -/
def closeH : List Act :=
  [voice 811 1 101 (close 41 (me 1) (some 100)) (some 100),
   voice 812 2 102 (close 41 (me 1) (some 100)) (some 100),
   close 41 (me 1) (some 100) [811, 812]]

/-! ## Road (b): the base's first acts (answer B; laws 16, 23, 31, 56)

Sid, 16 December (answer B, "road b"; his sixth line): the first owner sends
the base's first acts herself, at deploy: her first key, unsigned as any
first key is; then her seat and the base's first owner state, signed with
that key. Until the base's policy holds a sign-in way her acts in the base
carry a sign-in outcome that names the deploy in place of a sign-in way
(`:signed-in {:who <her> :verifier :deploy :at <base point>}`). It is a lock
that closes once: taken only in the base, only from the base's first owner,
and only until the base's policy has ever held a sign-in way. `:system`
sends nothing. The core no longer starts the base from a given state.

Edition 3 has no place for the deploy outcome: `Sender.verifier` is a number
that `Backed` looks up in the policy's ways. "Has ever held a sign-in way"
needs no new place: the base's record (`BaseRecord`) keeps the policy after
each of its points, and the judge is given it.

**proposed shape** (`Core.lean`, `Sender`):

```
structure Sender where
  who : Party
  verifier : Nat := 0
  signedAt : Nat := 0
  key : Option Nat := none
  /-- The sign-in outcome names the deploy in place of a sign-in way
  (answer B): taken only in the base, from its first owner, until the
  base's policy has ever held a sign-in way. -/
  deploy : Bool := false
```

Every guard below that sends with the deploy outcome goes through `dep`, so
on edition 3 they fail by not compiling (the field `deploy` is not there);
the mend may make the outcome a constructor of a verifier type in place of a
field, and then changes `dep` alone.

Also on edition 3, an empty state is no base: `unmade` holds of a line with
nothing on its fixed path, and with `lanesAreMade` (on in `Table.v3` and
`.v5`) `inBase` is false there, so the base's first act is judged as a lane
that is not made yet. -/

/-- **proposed shape**: her act at deploy, with the deploy outcome. -/
def dep (p : Nat) (key : Option Nat := none) : Sender :=
  { who := .person p, key := key, deploy := true }

/-- The base before any act: nothing, in a line that says it is the base
(edition 4's shape, D2: `State.line`). -/
def emptyBase : State := { line := .base }

/-- Person `p`'s key `k` in her own record, act `n` of sender `s`. -/
def keyAct (s : Sender) (p n k : Nat) : Act :=
  { id := own s (Id.ofNat n), sender := s, place := .person p,
    starts := [{ id := mk s n, kind := .key, holder := .person p, payload := .body (.num k) }] }

/-- Her seat (weight 1) as act 92 of person 1 makes it. -/
def seat1 : Seat := ⟨mk (me 1) 92, 1, 1⟩

/-- The base's first owner state: she alone, T = 1, signatures on. -/
def os1 : OwnerState := { seats := [seat1], T := 1, timer := none, signatures := true }

/-- The owner state's id, as act 92 of person 1 makes it. -/
def os1Id : Id := mk (me 1) 92 1

/-- Her seat and the base's first owner state, in one act of sender `s`. -/
def seatAct (s : Sender) : Act :=
  { id := own s (Id.ofNat 92), sender := s, place := .fixed,
    starts := [{ id := mk s 92, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := mk s 92 1, kind := .ownerState, holder := s.who,
                 payload := .body (.owners os1), slot := some (0, 0) }] }

/-- Her voice from her seat for `target`, act `n` of sender `s`. -/
def dVoice (s : Sender) (n : Nat) (target : Act) : Act :=
  { id := own s (Id.ofNat n), sender := s, place := .fixed,
    starts := [{ id := mk s n, kind := .voice, holder := s.who,
                 payload := .names (contentOf target) (some os1Id), src := some seat1.id,
                 hangs := true }],
    standsOn := [seat1.id] }

/-- The policy gains sign-in way 7. -/
def wayAct (s : Sender) (v : List Id) : Act :=
  { id := own s (Id.ofNat 665), sender := s, place := .policy,
    starts := [{ id := mk s 665, kind := .signInWay, holder := s.who, payload := .body (.num 7) }],
    standsOn := v }

/-- The policy loses sign-in way 7 again. -/
def noWayAct (s : Sender) (v : List Id) : Act :=
  { id := own s (Id.ofNat 704), sender := s, place := .policy, ends := [mk (me 1) 665],
    standsOn := v }

/-- Her voice `n`, then the act it is for, citing it. -/
def passD (s : Sender) (n : Nat) (act : List Id → Act) : List Act :=
  [dVoice s n (act []), act [mk s n]]

/-- The base's first two acts, by road (b). -/
def first2 : List Act := [keyAct (dep 1) 1 91 11, seatAct (dep 1 (some 11))]

def rb (h : List Act) : Line × BaseRecord := runBase .v5 emptyBase h
def rbv (h : List Act) : List Verdict := (rb h).1.verdicts

/-- The old start with the same content: her seat, the owner state, her key;
no sign-in way, nobody signed in. -/
def oldStart : State := State.base3 [seat1] 1 os1Id [] [(mk (me 1) 91, 1, 11)] []

/-- 0 (compiles on edition 3). The empty base is the base: with nothing in it
yet, the line where lanes are made by an act. Edition 3 reads it as a lane
that is not made yet (`unmade`, with `lanesAreMade`). -/
def roadB0Red : Bool :=
  inBase .v5 emptyBase.started emptyBase.line && inBase .v3 emptyBase.started emptyBase.line
#guard roadB0Red

/-- Twin of 0: the old start is the base, and a lane is not. -/
def roadB0Twin : Bool := inBase .v5 oldStart.started && !inBase .v5 lane3.started
#guard roadB0Twin

/-- 1. From the empty base her first key, unsigned, is taken; then her seat
and the first owner state, signed with that key; and the base reached so
reads as the old start: the same policy (no way, her key 11, nobody signed
in) and the same owner state. What differs, and is meant to: the owner
state's item is held by her and not by `:system` (law 23: `:system` holds
and sends nothing), and every id is one her acts made (law 54). -/
def roadB1Red : Bool :=
  rbv first2 == [T, T] &&
  policyOf (rb first2).1.state == policyOf oldStart &&
  (ownerState (rb first2).1.state.started).map (·.2) == some os1 &&
  (ownerState (rb first2).1.state.started).map (·.1) == some os1Id
#guard roadB1Red

/-- Twin of 1 (compiles on edition 3): from the old start with sign-in way 7
and her vault entry, her first key, unsigned and signed in through way 7, is
taken, and then a second key signed with it. -/
def oldWithWay : State := State.base3 [⟨101, 1, 1⟩] 1 100 [(90, 7)] [] [(94, 1)]
def roadB1Twin : Bool :=
  (runBase .v5 oldWithWay [keyAct (me 1) 1 91 11, keyAct (me 1 7 (some 11)) 1 93 12]).1.verdicts
    == [T, T]
#guard roadB1Twin

/-- 2. The deploy outcome is refused outside the base: in a lane whose base
holds no sign-in way, her row with it. -/
def roadB2Red : Bool :=
  verdicts .v5 [({} : Policy)] lane3 [{ rowIn 520 (me 1) 5 101 1 with sender := dep 1 }] != [T]
#guard roadB2Red

/-- Twin of 2: the same row, signed in through a live way, is taken. -/
def roadB2Twin : Bool := verdicts .v5 b0 lane3 [rowIn 520 (me 1) 5 101 1] == [T]
#guard roadB2Twin

/-- 3. It is refused from anyone but the base's first owner: from another
person (her own first key, at deploy, after the first owner's two acts), and
from the first owner's own agent. -/
def roadB3Red : Bool :=
  rbv (first2 ++ [keyAct (dep 2) 2 95 21]) == [T, T, R .backed] ||
  endsRefused (rbv (first2 ++ [keyAct (dep 2) 2 95 21]))
def roadB3bRed : Bool :=
  endsRefused (rbv (first2 ++
    [{ wayAct { who := .agent ⟨1, 9⟩, deploy := true } [] with
        starts := [{ id := mk { who := .agent ⟨1, 9⟩ } 665, kind := .signInWay,
                     holder := .agent ⟨1, 9⟩, payload := .body (.num 7) }] }]))
#guard roadB3Red
#guard roadB3bRed

/-- Twin of 3: once the base holds way 7, person 2 signs in through it and
her first key, unsigned, is taken. -/
def roadB3Twin : Bool :=
  (runBase .v5 oldWithWay [keyAct (me 2) 2 95 21]).1.verdicts == [T]
#guard roadB3Twin

/-- 4. It is refused once the base's policy has ever held a sign-in way, and
stays refused after that way is removed again. Her voice and the act that
adds way 7 go with the deploy outcome (taken); then her second key with it
is refused; after the way is removed (signed in through way 7), still
refused. -/
def withWay : List Act := first2 ++ passD (dep 1 (some 11)) 681 (wayAct (dep 1 (some 11)))
def wayGone : List Act :=
  withWay ++ passD (me 1 7 (some 11)) 682 (noWayAct (me 1 7 (some 11)))
def roadB4Red : Bool :=
  endsRefused (rbv (withWay ++ [keyAct (dep 1 (some 11)) 1 93 12])) &&
  endsRefused (rbv (wayGone ++ [keyAct (dep 1 (some 11)) 1 93 12])) &&
  (rb wayGone).2.getLast?.map (·.ways) == some []
#guard roadB4Red

/-- Twin of 4: the first owner's acts before any sign-in way, with the
deploy outcome, are taken (her voice and the act that adds way 7 among
them); and after the way is added, the same second key signed in through
way 7 is taken. -/
def roadB4Twin : Bool :=
  allTaken (rbv withWay) &&
  allTaken (rbv (withWay ++ [keyAct (me 1 7 (some 11)) 1 93 12]))
#guard roadB4Twin

/-- 5. `:system` sends nothing: at deploy, from the empty base, its seat and
owner state (as the old start held them, under `:system`) and a key for her
are refused. **Passes on edition 3** (seen by evaluation): the empty state is
an unmade lane there, and no sign-in way holds `:system`'s verifier 0. It is
still a guard: road (b) opens the empty base to the deploy outcome, and that
opening must not reach `:system`. -/
def roadB5Guard : Bool :=
  rbv [seatAct { who := .system }] != [T] &&
  rbv [keyAct { who := .system } 1 91 11] != [T]
#guard roadB5Guard

/-- 5, by road (b) (needs the proposed shape): `:system` with the deploy
outcome is refused too, and after the first owner's acts the base holds no
item of `:system`'s. -/
def roadB5Red : Bool :=
  rbv [seatAct { who := .system, deploy := true }] != [T] &&
  !(rb first2).1.state.started.any (·.holder == .system)
#guard roadB5Red

/-- Twin of 5: the same seat act from the first owner, after her key, is
taken (as in 1). -/
def roadB5Twin : Bool := rbv first2 == [T, T]
#guard roadB5Twin

/-! ## K318 (answer A). Law 47

"The writer of bytes that an agent uploads is the person whose agent it is."
Edition 3 (`writerOf`, C12) gives an agent's hold the person at the root of
its lend. Agent ⟨1, 9⟩ is person 1's in the base; person 4 holds write on
part 5 and lends it to the agent (a lend to someone else's agent, which her
right to give lets her make). -/

def bAg : BaseRecord := [{ pol0 with agents := [(⟨1, 9⟩, 1)] }]
def k318Lend : Act := lend 302 (me 4) 301 (.agent ⟨1, 9⟩) ⟨5, false, true, false⟩
def k318Up (w : Party) : Act := upload 520 521 (agent ⟨1, 9⟩) 5 302 w

-- Red: the hold names person 1 (whose agent it is) and is taken; naming
-- person 4 (the root of the lend) it is refused.
def k318Red : Bool :=
  verdicts .v3 bAg lane3 [g1, k318Lend, k318Up (.person 1)] == [T, T, T] &&
  endsRefused (verdicts .v3 bAg lane3 [g1, k318Lend, k318Up (.person 4)])
#guard k318Red

-- Twin: her own agent on her own lend: both readings name person 4.
def bAg4 : BaseRecord := [{ pol0 with agents := [(⟨4, 9⟩, 4)] }]
def k318Twin : Bool :=
  verdicts .v3 bAg4 lane3
    [g1, lend 302 (me 4) 301 (.agent ⟨4, 9⟩) ⟨5, false, true, false⟩,
     upload 520 521 (agent ⟨4, 9⟩) 5 302 (.person 4)] == [T, T, T]
#guard k318Twin

/-! ## K341 (line 6). Law 20

"A closed lane takes any voice. A voice by itself changes nothing: the act it
is for is what is judged when it lands." Edition 3 takes a voice in a closed
lane by `contentLevel` of what it is for. -/

def k341Row : Act := row 520 (me 1) 5 101 3

-- Red: after the close, A's voice for a row is taken.
def k341Red : Bool := (verdicts .v3 b0 lane3 (closeH ++ [voice 813 1 101 k341Row (some 100)])).getLast? == some T
#guard k341Red

-- Twin: the row itself is refused after the close; the voice for an "I am
-- here" is taken.
def k341Twin : Bool :=
  endsRefused (verdicts .v3 b0 lane3 (closeH ++ [k341Row])) &&
  allTaken (verdicts .v3 b0 lane3 (closeH ++ [voice 813 1 101 (here 814 1 101) (some 100)]))
#guard k341Twin

/-! ## K321 (line 6). Law 20

"A closed lane also takes the narrowing of a permission." -/

def k321Nar : Act := xNarrow 380 (me 4) 301 (.person 4) ⟨5, true, false, false⟩ [301]

-- Red: D narrows the right A gave her, after the close: taken.
def k321Red : Bool := allTaken (verdicts .v3 b0 lane3 ([g1] ++ closeH ++ [k321Nar]))
#guard k321Red

-- Twin: the narrowing before the close is taken; a give after it is refused.
def k321Twin : Bool :=
  allTaken (verdicts .v3 b0 lane3 [g1, k321Nar]) &&
  endsRefused (verdicts .v3 b0 lane3 ([g1] ++ closeH ++
    [give 310 (me 4) 301 (.person 2) ⟨5, true, false, false⟩]))
#guard k321Twin

/-! ## K348 (line 2). Law 39

"`:based-on` is per act, outside the content, and a map from an id to a whole
number." Edition 3 keeps a based-on per row, inside the row's start
(`Act.withBasedOn`).

**proposed shape** (`Core.lean`, `Act`): `basedOn : List (Id × Nat) := []`,
read by no verdict and left out of `contentOf`. Fails by not compiling. -/

def k348Row : Act := rowIn 520 (me 1) 5 101 1
def k348With : Act := { k348Row with basedOn := [(Id.ofNat 7, 41), (Id.ofNat 8, 0)] }

-- Red: the act with its based-on is taken, and says the same as without.
def k348Red : Bool :=
  verdicts .v3 b0 lane3 [k348With] == [T] && contentOf k348With == contentOf k348Row
#guard k348Red

-- Twin: the act without one is taken.
def k348Twin : Bool := verdicts .v3 b0 lane3 [k348Row] == [T]
#guard k348Twin

/-! ## Line 7. Law 24: giving to everyone

"Only an owner gives to everyone" until a permission can carry it. The core
has no party that is everyone.

**proposed shape** (`Core.lean`, `Party`): a constructor `everyone`, a holder
that every person reads as hers for what she may see (law 35). Fails by not
compiling. -/

-- Red: D, who holds give on part 5, gives see to everyone: refused; owner A
-- gives see to everyone: taken.
def line7Red : Bool :=
  endsRefused (verdicts .v3 b0 lane3 [g1, give 310 (me 4) 301 .everyone ⟨5, true, false, false⟩]) &&
  verdicts .v3 b0 lane3 [give 310 (me 1) 101 .everyone ⟨5, true, false, false⟩] == [T]
#guard line7Red

-- Twin: D gives see to a named person: taken (law 24: inviting named people
-- is apart from publishing to everyone).
def line7Twin : Bool :=
  verdicts .v3 b0 lane3 [g1, give 310 (me 4) 301 (.person 2) ⟨5, true, false, false⟩] == [T, T]
#guard line7Twin

/-! ## A cover of one exact act is used up (the session's line, 26 to 28 November, entry 1). Law 29

"Giving again after an end or a use is a new permission": a cover of one
exact act lets that act through once. Run on `Table.v5`, where two acts that
say the same under two act ids are one content (`Id.inAct`). -/

def coverId : Id := mk (me 1) 381
def coverRow (n : Nat) (src : Id := coverId) : Act :=
  { id := own (me 4) (Id.ofNat n), sender := me 4, place := .part 5,
    starts := [{ id := mk (me 4) n, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some src }],
    standsOn := [src] }
def xCover : Act :=
  { id := own (me 1) 381, sender := me 1, place := .part 5,
    starts := [{ id := coverId, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨Covers.exact 5 (contentOf (coverRow 501)).digest,
                                           false, true, false⟩),
                 src := some 101 }],
    standsOn := [101] }

-- Red: the cover lets the act through once; the same act again under
-- another id is refused.
def coverUsedRed : Bool := endsRefused (verdicts .v5 b0 lane3 [xCover, coverRow 501, coverRow 502])
#guard coverUsedRed

-- Twin: the act is taken once; and under a write on the whole part the same
-- act twice is taken (so the slot is not what refuses the second).
def gW : Act := give 301 (me 1) 101 (.person 4) ⟨5, false, true, false⟩
def coverUsedTwin : Bool :=
  verdicts .v5 b0 lane3 [xCover, coverRow 501] == [T, T] &&
  verdicts .v5 b0 lane3 [gW, coverRow 501 (mk (me 1) 301), coverRow 502 (mk (me 1) 301)] ==
    [T, T, T]
#guard coverUsedTwin

/-! ## K334. Laws 50, 51 (J's `theCodeHoldsNoLifetimeTotal_false`)

A limit counts what stands in the part, not a lifetime: limit 2 on part 5;
give, end, give, end, give: the third give is taken. Edition 3 counts what was
started and ended since (`countHeld := false`). -/

def k334Give (n : Nat) : Act := give (Id.ofNat n) (me 1) 101 (.person 4) ⟨5, true, false, false⟩
def k334End (n e : Nat) : Act := endOf (Id.ofNat n) (me 1) (.part 5) [Id.ofNat e] [101]

def k334Red : Bool :=
  allTaken (verdicts .v3 b0 lane3
    [limit2, k334Give 301, k334End 311 301, k334Give 302, k334End 312 302, k334Give 303])
#guard k334Red

-- Twin: three gives that all stand: the third is refused by the limit.
def k334Twin : Bool :=
  verdicts .v3 b0 lane3 [limit2, k334Give 301, k334Give 302, k334Give 303] ==
    [T, T, T, R .limit]
#guard k334Twin

/-! ## K338. Law 59 (B's `aVerdictReadsHerStandingOnlyFromTheIdsItNames_false`)

"An act that names an item that is not hers is refused in the same words as
one that names an item that is not there", read "from those ids and nowhere
else": a see she holds and the act does not name does not move the words of
its refusal. -/

def k338W : Act := give 305 (me 1) 101 (.person 4) ⟨5, false, true, false⟩
def k338S : Act := give 306 (me 1) 101 (.person 4) ⟨5, true, false, false⟩
def k338R1 : Act := rowIn 501 (me 1) 5 101 1
def k338End : Act := endOf 511 (me 4) (.part 5) [501] [305]

-- Red: with the see given before, D's end of A's row, naming only the
-- write, is refused `live`, as without it.
def k338Red : Bool := (verdicts .v3 b0 lane3 [k338W, k338S, k338R1, k338End]).getLast? == some (R .live)
#guard k338Red

-- Twin: without the see, refused `live`.
def k338Twin : Bool := verdicts .v3 b0 lane3 [k338W, k338R1, k338End] == [T, T, R .live]
#guard k338Twin

/-! ## K340. Laws 43, 44 (H's `oneCountAppliesToEveryParty_false`)

The limit counts rows and permissions, not every start of the act: under a
limit of 1, with nothing counted to her, D's upload (a row and its hold) is
taken. -/

def k340Lim : Act := control 340 (me 1) 101 5 .limit (.num 1)

def k340Red : Bool := allTaken (verdicts .v3 b0 lane3 [g1, k340Lim, upload 520 521 (me 4) 5 301])
#guard k340Red

-- Twin: under the same limit, her second row is refused by it.
def k340Twin : Bool :=
  verdicts .v3 b0 lane3 [g1, k340Lim, rowIn 520 (me 4) 5 301 1, rowIn 522 (me 4) 5 301 2] ==
    [T, T, T, R .limit]
#guard k340Twin

/-! ## Added by the mend (stage 1), on the runner's word

Each was written first in `proofs/.lake/scratch/mend5/Guards.lean` and seen
red on edition 3 (twins true) before the core changed: D7's voice (the map's
item 2), D10 (K344), D12 (K336), D14 (K349). -/

/-! ### D7, the voice (law 53): "A voice is used up by the one act it lets
through". One owner alone, T of 1, in the base; the act under the pick 660,
then the same content under the pick 661 on the same voice. -/

def m5Base : State := State.base3 [⟨101, 1, 1⟩] 1 100 [(90, 7)] [(91, 1, 11)] [(94, 1)]
def m5pid (v : Nat) : ActId := .picked (.person 1) 0 v
def m5Hand (v : Nat) (voices : List Id) : Act :=
  { id := m5pid v, sender := me 1, place := .policy,
    starts := [{ id := ⟨m5pid v, 0⟩, kind := .hand, holder := .person 4,
                 payload := .body (.piece .cap) }],
    standsOn := voices }
def m5Voice (n : Nat) (target : Act) : Act :=
  { id := m5pid n, sender := me 1 7 (some 11), place := .fixed,
    starts := [{ id := ⟨m5pid n, 0⟩, kind := .voice, holder := .person 1,
                 payload := .names (contentOf target) (some 100), src := some 101, hangs := true }],
    standsOn := [101] }
def m5VoiceHist : List Act :=
  [m5Voice 650 (m5Hand 660 []), m5Hand 660 [⟨m5pid 650, 0⟩], m5Hand 661 [⟨m5pid 650, 0⟩]]

def d7VoiceRed : Bool := endsRefused (runBase .v5 m5Base m5VoiceHist).1.verdicts
#guard d7VoiceRed
def d7VoiceTwin : Bool := allTaken (runBase .v5 m5Base (m5VoiceHist.take 2)).1.verdicts
#guard d7VoiceTwin

/-! ### D10 (law 5): "It stamps only a base point that exists". Two keys of
person 1, each a new point: kept at points 0 and 1. -/

def m5Key (n k : Nat) : Act :=
  { id := m5pid n, sender := me 1 7 (some 11), place := .person 1,
    starts := [{ id := ⟨m5pid n, 0⟩, kind := .key, holder := .person 1, payload := .body (.num k) }] }
def m5Keys : List Act := [m5Key 670 12, m5Key 671 13]

def d10Red : Bool :=
  allTaken (runBase .v5 m5Base m5Keys).1.verdicts &&
  (runBase .v5 m5Base m5Keys).1.record.map (·.point.base) == [0, 1]
#guard d10Red
def d10Twin : Bool := (runBase .v5 m5Base m5Keys).2.length == 3
#guard d10Twin

/-! ### D12 (law 40): an act's receipt is read "by its sender, the lane's
owners and, for an agent's act, the person whose agent it is, and by nobody
else". D lends write to a stored reaction, which writes; D does not read the
reaction's receipt. -/

def m5LendR : Act := lend 302 (me 4) 301 (.reaction 1) ⟨5, false, true, false⟩
def m5Cause : Act := row 520 (me 4) 5 301 1
def m5React : Act :=
  { id := .caused (.reaction 1) (own (me 4) 520), sender := reaction 1, place := .part 5,
    cause := some ⟨own (me 4) 520, some (.part 5), 1⟩,
    starts := [{ id := 530, kind := .row, holder := .reaction 1,
                 payload := .body (.row (.value 2)), slot := some (1, 2), src := some 302 }],
    standsOn := [302] }
def m5RLine : Line := run .v3 b0 lane3 [g1, m5LendR, m5Cause, m5React]

def d12Red : Bool :=
  allTaken m5RLine.verdicts &&
  !(m5RLine.seenBy 4).receipts.any (·.act.sender.who == .reaction 1) &&
  !(m5RLine.seenByParty (.person 4)).receipts.any (·.act.sender.who == .reaction 1)
#guard d12Red
def d12Twin : Bool :=
  (m5RLine.seenBy 1).receipts.any (·.act.sender.who == .reaction 1) &&
  (m5RLine.seenByParty (.reaction 1)).receipts.any (·.act.sender.who == .reaction 1) &&
  (m5RLine.seenBy 4).receipts.any (·.act.id == own (me 4) 520)
#guard d12Twin

/-! ### D14 (law 21): "Any taken act of hers on the fixed path stops the
clock": an agent's voice held by her is not an act of hers (the arbiter's
hand-made lane, voices lent). -/

def m5VlLane : State :=
  { started := threeOwners.map Item.ownership ++
      [{ id := 100, kind := .ownerState, holder := .system,
         payload := .body (.owners { seats := threeOwners, T := 2, timer := some 10,
                                     voiceLent := true }),
         slot := some (0, 0), place := .fixed },
       { id := 200, kind := .lane, holder := .system, payload := .body .none, place := .fixed },
       { id := 400, kind := .lent, holder := .agent 9, payload := .body .none,
         place := .fixed, src := some 101, hangs := true }] }
def m5AgentVoice : Act :=
  { id := own (agent 9) 811, sender := agent 9, place := .fixed,
    starts := [{ id := 811, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (close 41 (me 1) (some 100))) (some 100),
                 src := some 101, hangs := true }],
    standsOn := [400] }
def m5After : Line := run .v3 b0 m5VlLane [challenge 360 2 102 1, m5AgentVoice]
def m5Hers : Line := run .v3 b0 m5VlLane [challenge 360 2 102 1, here 361 1 101]

def d14Red : Bool :=
  allTaken m5After.verdicts &&
  timedOut .v3 m5After.state.started m5After.state.sent (some 10) { time := 20 } 1
#guard d14Red
def d14Twin : Bool :=
  allTaken m5Hers.verdicts &&
  !timedOut .v3 m5Hers.state.started m5Hers.state.sent (some 10) { time := 20 } 1
#guard d14Twin

end Machine.Edition4Pairs

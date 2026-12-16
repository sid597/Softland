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

/-! ## After the read

The breaks of the two reads of the mended core that were checked in Lean
(`R5/core-read-fable.md`, `R5/core-read-neon.md`), each held against its law
before the core changed (`R5/briefs/1-mend-after-read.md`), keyed
`read-<reader>-<n>`. Each reader's histories sit in a namespace of their own,
as in its scratch file (`proofs/.lake/scratch/read-fable5/Breaks.lean`,
`proofs/.lake/scratch/neon-read5/FailingGuards.lean`), so that the fixtures of
the two do not meet. Where a guard here says less than the reader's, the
mend-report's "After the read" gives the law it was held to. -/

namespace AfterRead.Fable
open Machine Machine.Pairs Machine.LawsPairs

def mk (s : Sender) (n : Nat) (i : Nat := 0) : Id := ⟨own s (Id.ofNat n), i⟩

/-! ### read-fable-1 (D7). Laws 24, 26, 29: a lend or a give made from a cover
of one exact act is not its use. -/

def bAg4 : BaseRecord := [{ pol0 with agents := [(⟨4, 9⟩, 4)] }]
def ag : Sender := agent ⟨4, 9⟩
def coverId : Id := mk (me 1) 381
def lendId : Id := mk (me 4) 302
def agRow (n : Nat) : Act :=
  { id := own ag (Id.ofNat n), sender := ag, place := .part 5,
    starts := [{ id := mk ag n, kind := .row, holder := ag.who,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some lendId }],
    standsOn := [lendId] }
def exactAg : Right := ⟨Covers.exact 5 (contentOf (agRow 501)).digest, false, true, false⟩
def partW : Right := ⟨5, false, true, false⟩
def coverAg (r : Right) : Act :=
  { id := own (me 1) 381, sender := me 1, place := .part 5,
    starts := [{ id := coverId, kind := .given, holder := .person 4, payload := .body (.right r),
                 src := some 101 }],
    standsOn := [101] }
def lendAg (r : Right) : Act :=
  { id := own (me 4) 302, sender := me 4, place := .part 5,
    starts := [{ id := lendId, kind := .lent, holder := .agent ⟨4, 9⟩,
                 payload := .body (.right r), src := some coverId, hangs := true }],
    standsOn := [coverId] }

-- Red: D lends her cover of her agent's one act to that agent; the agent's
-- act is taken.
def readFable1LendRed : Bool :=
  verdicts .v5 bAg4 lane3 [coverAg exactAg, lendAg exactAg, agRow 501] == [T, T, T]
#guard readFable1LendRed

-- Twin: under a write on the whole part the same three are taken, and the
-- lend ends nothing.
def readFable1LendTwin : Bool :=
  verdicts .v5 bAg4 lane3 [coverAg partW, lendAg partW, agRow 501] == [T, T, T] &&
  (run .v5 bAg4 lane3 [coverAg partW, lendAg partW]).state.ended == []
#guard readFable1LendTwin

def coverRow (n : Nat) (src : Id := coverId) : Act :=
  { id := own (me 4) (Id.ofNat n), sender := me 4, place := .part 5,
    starts := [{ id := mk (me 4) n, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some src }],
    standsOn := [src] }
def exact4 (g : Bool) : Right := ⟨Covers.exact 5 (contentOf (coverRow 501)).digest, false, true, g⟩
def giveOn : Act :=
  { id := own (me 4) 310, sender := me 4, place := .part 5,
    starts := [{ id := mk (me 4) 310, kind := .given, holder := .person 2,
                 payload := .body (.right (exact4 false)), src := some coverId }],
    standsOn := [coverId] }

-- Red: D gives her cover on, then does the one act it covers: taken.
def readFable1GiveRed : Bool :=
  verdicts .v5 b0 lane3 [coverAg (exact4 true), giveOn, coverRow 501] == [T, T, T]
#guard readFable1GiveRed

-- Twin: without the give her act is taken, and a second use is refused.
def readFable1GiveTwin : Bool :=
  verdicts .v5 b0 lane3 [coverAg (exact4 true), coverRow 501] == [T, T] &&
  verdicts .v5 b0 lane3 [coverAg (exact4 true), coverRow 501, coverRow 502] != [T, T, T]
#guard readFable1GiveTwin

/-! ### read-fable-2 (D9, K347). Law 23 and the map's D9: "a row's holder is
its sender". -/

def rowHeld (h : Party) (n : Nat := 520) : Act :=
  { id := own (me 1) (Id.ofNat n), sender := me 1, place := .part 5,
    starts := [{ id := mk (me 1) n, kind := .row, holder := h,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some 101 }],
    standsOn := [101] }
def coverRowSys : Act :=
  { coverRow 501 with starts := (coverRow 501).starts.map (fun st => { st with holder := .system }) }

-- Red: owner A's row held by `:system`, or by person 9, is refused; D's cover
-- of her own row does not let the same row held by `:system` through.
def readFable2Red : Bool :=
  verdicts .v5 b0 lane3 [rowHeld .system] != [T] &&
  verdicts .v5 b0 lane3 [rowHeld (.person 9)] != [T] &&
  verdicts .v5 b0 lane3 [coverAg (exact4 false), coverRowSys] != [T, T]
#guard readFable2Red

-- Twin: her row held by herself is taken; a row held by everyone is refused.
def readFable2Twin : Bool :=
  verdicts .v5 b0 lane3 [rowHeld (.person 1)] == [T] &&
  verdicts .v5 b0 lane3 [rowHeld .everyone] != [T]
#guard readFable2Twin

/-! ### read-fable-3 (D13). Law 59: one voice short of T does not let an act
name what its sender may not see. -/

def r1 : Act := rowIn 501 (me 1) 5 101 1
def hidEnd (e : Id) (on : List Id) : Act := endOf 511 (me 4) (.part 5) [e] on
def hidden : List Verdict :=
  verdicts .v3 b0 lane3 [r1, voice 811 1 101 (hidEnd 501 []) (some 100), hidEnd 501 [811]]
def missing : List Verdict :=
  verdicts .v3 b0 lane3 [r1, voice 811 1 101 (hidEnd 777 []) (some 100), hidEnd 777 [811]]

-- Red: the same words for the hidden row and for the id that is not there.
def readFable3Red : Bool := hidden.getLast? == missing.getLast?
#guard readFable3Red

-- Twin: without a voice both are refused `.live`.
def readFable3Twin : Bool :=
  verdicts .v3 b0 lane3 [r1, hidEnd 501 []] == [T, R .live] &&
  verdicts .v3 b0 lane3 [r1, hidEnd 777 []] == [T, R .live]
#guard readFable3Twin

/-! ### read-fable-4 (D6). Laws 25, 43, 44: a stored reaction only borrows, so
a give to everyone does not reach it, and nothing is counted to everyone. -/

def gEv : Act := give 310 (me 1) 101 .everyone ⟨5, true, true, false⟩
def cause1 : Act := row 520 (me 1) 5 101 1
def reactEv (r n c : Nat) : Act :=
  { id := .caused (.reaction r) (own (me 1) 520), sender := reaction r, place := .part 5,
    cause := some ⟨own (me 1) 520, some (.part 5), 1⟩,
    starts := [{ id := Id.ofNat n, kind := .row, holder := .reaction r,
                 payload := .body (.row (.value 2)), slot := some (1, c), src := some 310 }],
    standsOn := [310] }
def lEv (lim : List Act) : Line :=
  run .v3 b0 lane3 (lim ++ [gEv, cause1, reactEv 1 530 2, reactEv 2 531 3, reactEv 3 532 4])

-- Red: the reactions that stand on the give to everyone with no lend are
-- refused, and under a limit no act is counted to everyone.
def readFable4Red : Bool :=
  (lEv []).verdicts.take 2 == [T, T] &&
  !((lEv []).verdicts.drop 2).any (· == T) &&
  !(lEv [limit2]).record.any (·.root == .everyone)
#guard readFable4Red

-- Twin: a person's write under the give to everyone is taken and counted to
-- herself.
def readFable4Twin : Bool :=
  (run .v3 b0 lane3 [gEv, row 521 (me 2) 5 310 1]).verdicts == [T, T] &&
  (run .v3 b0 lane3 [gEv, row 521 (me 2) 5 310 1]).record.map (·.root) ==
    [.person 1, .person 2]
#guard readFable4Twin

end AfterRead.Fable

namespace AfterRead.Neon
open Machine

def T : Verdict := .taken
def R (w : Why) : Verdict := .refused w

def me (p : Nat) (v : Nat := 7) (k : Option Nat := none) : Sender :=
  { who := .person p, verifier := v, key := k }
def ag (p a : Nat) (v : Nat := 7) : Sender :=
  { who := .agent ⟨p, a⟩, verifier := v }
def rx (n : Nat) : Sender := { who := .reaction n }
def pid (who : Party) (lane v : Nat) : ActId := .picked who lane v
def mid (who : Party) (lane v : Nat) (idx : Nat := 0) : Id := ⟨pid who lane v, idx⟩

def pol0 : Policy :=
  { ways := [7],
    keys := [(1, 11), (2, 22), (3, 33), (4, 44)],
    signedIn := [1, 2, 3, 4],
    agents := [(⟨4, 9⟩, 4)] }
def b0 : BaseRecord := [pol0]
def lane3 : State :=
  { State.lane [⟨101, 1, 1⟩, ⟨102, 2, 1⟩, ⟨103, 3, 1⟩] 2 100 200 with line := .lane 5 }
def base2 : State :=
  { State.base3 [⟨101, 1, 1⟩, ⟨102, 2, 1⟩] 2 100 [(90, 7)]
      [(91, 1, 11), (92, 2, 22), (93, 4, 44)] [(94, 1), (95, 2), (96, 4)] with
    line := .base }

def giveAct (s : Sender) (ln v : Nat) (src : Id) (holder : Party) (r : Right) : Act :=
  let i := pid s.who ln v
  { id := i, sender := s, place := .part r.part,
    starts := [{ id := ⟨i, 0⟩, kind := .given, holder := holder, payload := .body (.right r),
                 src := some src }],
    standsOn := [src] }
def lendAct (s : Sender) (ln v : Nat) (src : Id) (holder : Party) (r : Right) : Act :=
  let i := pid s.who ln v
  { id := i, sender := s, place := .part r.part,
    starts := [{ id := ⟨i, 0⟩, kind := .lent, holder := holder, payload := .body (.right r),
                 src := some src, hangs := true }],
    standsOn := [src] }
def narrowAct (s : Sender) (ln v : Nat) (src : Id) (holder : Party) (r : Right)
    (on : List Id) : Act :=
  let i := pid s.who ln v
  { id := i, sender := s, place := .part r.part,
    starts := [{ id := ⟨i, 0⟩, kind := .narrowing, holder := holder, payload := .body (.right r),
                 src := some src }],
    standsOn := on }
def rowAct (s : Sender) (ln v part cell : Nat) (src : Id) (val : Nat := 1)
    (holder : Option Party := none) (extraOn : List Id := []) : Act :=
  let i := pid s.who ln v
  { id := i, sender := s, place := .part part,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := holder.getD s.who,
                 payload := .body (.row (.value val)), slot := some (1, cell), src := some src }],
    standsOn := extraOn ++ [src] }
def limAct (s : Sender) (ln v part n : Nat) (src : Id := 101) : Act :=
  let i := pid s.who ln v
  { id := i, sender := s, place := .part part,
    starts := [{ id := ⟨i, 0⟩, kind := .limit, holder := s.who,
                 payload := .body (.num n), slot := some (0, 0) }],
    standsOn := [src] }
def endAct (s : Sender) (ln v : Nat) (pl : Place) (es on : List Id) : Act :=
  { id := pid s.who ln v, sender := s, place := pl, ends := es, standsOn := on }
def voiceAct (s : Sender) (ln v : Nat) (seat osId : Id) (target : Act) : Act :=
  let i := pid s.who ln v
  { id := i, sender := s, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .voice, holder := s.who,
                 payload := .names (contentOf target) (some osId), src := some seat,
                 hangs := true }],
    standsOn := [seat] }
def handTo (s : Sender) (v : Nat) (holder : Party) (k : Kind) (vs : List Id := []) : Act :=
  let i := pid s.who 0 v
  { id := i, sender := s, place := .policy,
    starts := [{ id := ⟨i, 0⟩, kind := .hand, holder := holder, payload := .body (.piece k) }],
    standsOn := vs }

/-! ### read-neon-1 (B1, D9). Law 53: a voice agrees to "which act, with what
content"; the holder of a hand is what is agreed. A stranger's hand to herself
is not the owners' hand to Owner 1. -/
def d9Target := handTo (me 1) 500 (.person 1) .signInWay
def d9V1 := voiceAct (me 1 7 (some 11)) 0 501 101 100 d9Target
def d9V2 := voiceAct (me 2 7 (some 22)) 0 502 102 100 d9Target
def d9Steal := handTo (me 4) 503 (.person 4) .signInWay [mid (.person 1) 0 501, mid (.person 2) 0 502]
def readNeon5_d9_handHijack : Bool :=
  (runBase .v5 base2 [d9V1, d9V2, d9Steal]).1.verdicts.getLast? != some T
#guard readNeon5_d9_handHijack

/-! ### read-neon-2 (B2, D9). Law 53: "whoever sends that act". -/
def d9Hand4Target := handTo (me 1) 510 (.person 4) .cap
def d9HV1 := voiceAct (me 1 7 (some 11)) 0 511 101 100 d9Hand4Target
def d9HV2 := voiceAct (me 2 7 (some 22)) 0 512 102 100 d9Hand4Target
def d9Hand4By4 := handTo (me 4) 513 (.person 4) .cap [mid (.person 1) 0 511, mid (.person 2) 0 512]
def d9Add4 (s : Sender) (v : Nat) (vs : List Id := []) : Act :=
  let i := pid s.who 5 v
  let os' : OwnerState := { seats := [⟨101, 1, 1⟩, ⟨102, 2, 1⟩, ⟨103, 3, 1⟩, ⟨⟨i, 0⟩, 4, 1⟩], T := 2 }
  { id := i, sender := s, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .ownership, holder := .person 4, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownerState, holder := s.who,
                 payload := .body (.owners os'), slot := some (0, 0), replaces := some 100 }],
    standsOn := 100 :: vs }
def d9OaV1 := voiceAct (me 1) 5 521 101 100 (d9Add4 (me 1) 520)
def d9OaV2 := voiceAct (me 2) 5 522 102 100 (d9Add4 (me 1) 520)
def d9OaVs := [mid (.person 1) 5 521, mid (.person 2) 5 522]
def readNeon5_d9_recipientLockedOut : Bool :=
  (runBase .v5 base2 [d9HV1, d9HV2, d9Hand4By4]).1.verdicts == [T, T, T] &&
  (run .v5 b0 lane3 [d9OaV1, d9OaV2, d9Add4 (me 4) 523 d9OaVs]).verdicts == [T, T, T]
#guard readNeon5_d9_recipientLockedOut

-- Twin of 1 and 2: Owner 2 sends the hand the owners agreed to for person 4:
-- taken.
def readNeon12Twin : Bool :=
  (runBase .v5 base2 [d9HV1, d9HV2,
    handTo (me 2) 514 (.person 4) .cap [mid (.person 1) 0 511, mid (.person 2) 0 512]]).1.verdicts ==
    [T, T, T]
#guard readNeon12Twin

/-! ### read-neon-3 (B3, D9, K347). Law 23; the map's D9: "a row's holder is
its sender". -/
def d9Row9 := rowAct (me 1) 5 530 5 1 101 1 (some (.person 9))
def d9RowSys := rowAct (me 1) 5 531 5 2 101 1 (some .system)
def readNeon5_d9_k347RowHolder : Bool :=
  (run .v5 b0 lane3 [d9Row9]).verdicts != [T] &&
  (run .v5 b0 lane3 [d9RowSys]).verdicts != [T]
#guard readNeon5_d9_k347RowHolder

-- Twin: her row held by herself is taken.
def readNeon3Twin : Bool := (run .v5 b0 lane3 [rowAct (me 1) 5 532 5 3 101 1]).verdicts == [T]
#guard readNeon3Twin

/-! ### read-neon-4 (B4, D11). Laws 36, 39, 43: another's write into a cell,
which replaces nothing, does not move her count. -/
def atDep (k : Option Nat := none) : Sender := { who := .person 1, key := k, deploy := true }
def p1 (v : Nat) : ActId := .picked (.person 1) 0 v
def fk1 : Act :=
  { id := p1 1, sender := atDep, place := .person 1,
    starts := [{ id := ⟨p1 1, 0⟩, kind := .key, holder := .person 1, payload := .body (.num 11) }] }
def s1 : Act :=
  { id := p1 2, sender := atDep (some 11), place := .fixed,
    starts := [{ id := ⟨p1 2, 0⟩, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := ⟨p1 2, 1⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨⟨p1 2, 0⟩, 1, 1⟩], T := 1, signatures := true }),
                 slot := some (0, 0) }] }
def w7 (vs : List Id) : Act :=
  { id := p1 4, sender := atDep, place := .policy,
    starts := [{ id := ⟨p1 4, 0⟩, kind := .signInWay, holder := .person 1, payload := .body (.num 7) }],
    standsOn := vs }
def vw7 := voiceAct (atDep (some 11)) 0 3 ⟨p1 2, 0⟩ ⟨p1 2, 1⟩ (w7 [])
def door (p v : Nat) : Act :=
  let i : ActId := .picked .system 0 v
  { id := i, sender := { who := .system, verifier := 7 }, place := .person p,
    starts := [{ id := ⟨i, 0⟩, kind := .vault, holder := .person p, payload := .body .none }] }
def bReached : BaseRecord :=
  (runBase .v5 { line := .base } [fk1, s1, vw7, w7 [⟨p1 3, 0⟩], door 1 5, door 2 6, door 4 7]).2
def mkLane5 : Act :=
  let i := pid (.person 1) 5 10
  { id := i, sender := me 1, place := .fixed, stamp := { base := 5 },
    starts := [{ id := ⟨i, 0⟩, kind := .lane, holder := .person 1, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := ⟨i, 2⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨⟨i, 1⟩, 1, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }
def own1 : Id := mid (.person 1) 5 10 1
def niGive4 := { giveAct (me 1) 5 11 own1 (.person 4) ⟨5, false, true, false⟩ with stamp := { base := 5 } }
def niGive2 := { giveAct (me 1) 5 12 own1 (.person 2) ⟨5, false, true, false⟩ with stamp := { base := 5 } }
def niLim1 := { limAct (me 1) 5 13 5 1 own1 with stamp := { base := 5 } }
def niP4R1 := { rowAct (me 4) 5 14 5 1 (mid (.person 1) 5 11) 10 with stamp := { base := 5 } }
def niP2Hid := { rowAct (me 2) 5 15 5 1 (mid (.person 1) 5 12) 20 with stamp := { base := 5 } }
def niP4R2 := { rowAct (me 4) 5 16 5 2 (mid (.person 1) 5 11) 30 with stamp := { base := 5 } }
def readNeon5_d11_nonInterference : Bool :=
  (run .v5 bReached { line := .lane 5 } [mkLane5, niGive4, niGive2, niLim1, niP4R1, niP4R2]).verdicts.getLast? ==
  (run .v5 bReached { line := .lane 5 } [mkLane5, niGive4, niGive2, niLim1, niP4R1, niP2Hid, niP4R2]).verdicts.getLast?
#guard readNeon5_d11_nonInterference

-- Twin: without person 2's row, her second row is refused by the limit of 1.
def readNeon4Twin : Bool :=
  (run .v5 bReached { line := .lane 5 } [mkLane5, niGive4, niGive2, niLim1, niP4R1, niP4R2]).verdicts.getLast? ==
    some (R .limit)
#guard readNeon4Twin

/-! ### read-neon-5 (B5, D11). Laws 39, 50: without `:replaces` both writes are
kept, so both count. -/
def d11Give4 := giveAct (me 1) 5 590 101 (.person 4) ⟨5, false, true, false⟩
def d11G4Id := mid (.person 1) 5 590
def d11Lim2 := limAct (me 1) 5 600 5 2
def readNeon5_d11_unlimitedCellWrites : Bool :=
  (run .v5 b0 lane3
    [d11Give4, d11Lim2,
     rowAct (me 4) 5 601 5 1 d11G4Id 1,
     rowAct (me 4) 5 602 5 1 d11G4Id 2,
     rowAct (me 4) 5 603 5 1 d11G4Id 3]).verdicts.getLast? == some (R .limit)
#guard readNeon5_d11_unlimitedCellWrites

-- Twin: under the limit of 2, two rows in two cells are taken.
def readNeon5Twin : Bool :=
  (run .v5 b0 lane3
    [d11Give4, d11Lim2, rowAct (me 4) 5 601 5 1 d11G4Id 1,
     rowAct (me 4) 5 602 5 2 d11G4Id 2]).verdicts == [T, T, T, T]
#guard readNeon5Twin

/-! ### read-neon-6 (B6, D6). Law 25: an agent only borrows; law 28: her
giver ends and sees what she gave while what she gave it from stands. -/
def d6GiveAll := giveAct (me 1) 5 540 101 .everyone ⟨5, true, true, true⟩
def d6AllId := mid (.person 1) 5 540
def d6AgGive := giveAct (ag 4 9) 5 541 d6AllId (.person 2) ⟨5, false, true, false⟩
def readNeon5_d6_agentGiveFromEveryone : Bool :=
  (run .v5 b0 lane3 [d6GiveAll, d6AgGive]).verdicts.getLast? != some T
#guard readNeon5_d6_agentGiveFromEveryone

def d6P4Give := giveAct (me 4) 5 544 d6AllId (.person 2) ⟨5, true, false, false⟩
def d6P4GId := mid (.person 4) 5 544
def d6P4End := endAct (me 4) 5 545 (.part 5) [d6P4GId] [d6AllId]
def readNeon5_d6_giverFromEveryoneCannotEnd : Bool :=
  let l := run .v5 b0 lane3 [d6GiveAll, d6P4Give]
  l.verdicts != [T, T] ||
    ((l.step .v5 b0 d6P4End).verdicts.getLast? == some T &&
     (l.rightsSeenBy (.person 4)).any (·.id == d6P4GId))
#guard readNeon5_d6_giverFromEveryoneCannotEnd

-- Twin: a person gives on from the give to everyone: taken.
def readNeon6Twin : Bool := (run .v5 b0 lane3 [d6GiveAll, d6P4Give]).verdicts == [T, T]
#guard readNeon6Twin

/-! ### read-neon-7 (B7, D6). Laws 25, 43, 44: agents and stored reactions
stand only on what is lent to them; no shared pool. -/
def d6GiveW := giveAct (me 1) 5 550 101 .everyone ⟨5, false, true, false⟩
def d6WId := mid (.person 1) 5 550
def readNeon5_d6_agentWritesOnEveryone : Bool :=
  (run .v5 b0 lane3 [d6GiveW, rowAct (ag 4 9) 5 551 5 1 d6WId 1]).verdicts.getLast? != some T
#guard readNeon5_d6_agentWritesOnEveryone

def d6Lim1 := limAct (me 1) 5 552 5 1
def d6Give4 := giveAct (me 2) 5 554 102 (.person 4) ⟨5, false, true, true⟩
def d6G4Id := mid (.person 2) 5 554
def d6LendRx := lendAct (me 4) 5 555 d6G4Id (.reaction 1) ⟨5, false, true, false⟩
def d6LRxId := mid (.person 4) 5 555
def d6Cause3 := rowAct (me 3) 5 557 5 1 103 1
def d6RxDodge : Act :=
  let i : ActId := .caused (.reaction 1) (pid (.person 3) 5 557)
  { id := i, sender := rx 1, place := .part 5,
    cause := some ⟨pid (.person 3) 5 557, some (.part 5), 1⟩,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .reaction 1,
                 payload := .body (.row (.value 2)), slot := some (1, 2), src := some d6LRxId }],
    standsOn := [d6WId, d6LRxId] }
def readNeon5_d6_reactionLimitDodge : Bool :=
  (run .v5 b0 lane3 [d6GiveW, d6Give4, d6LendRx, d6Lim1, d6Cause3, d6RxDodge]).verdicts.getLast? ==
    some (R .limit)
#guard readNeon5_d6_reactionLimitDodge

def d6Rx1 : Act :=
  let i : ActId := .caused (.reaction 1) (pid (.person 3) 5 557)
  { id := i, sender := rx 1, place := .part 5,
    cause := some ⟨pid (.person 3) 5 557, some (.part 5), 1⟩,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .reaction 1,
                 payload := .body (.row (.value 2)), slot := some (1, 2), src := some d6WId }],
    standsOn := [d6WId] }
def d6Rx2 : Act :=
  let i : ActId := .caused (.reaction 2) (pid (.person 3) 5 557)
  { id := i, sender := rx 2, place := .part 5,
    cause := some ⟨pid (.person 3) 5 557, some (.part 5), 1⟩,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .reaction 2,
                 payload := .body (.row (.value 3)), slot := some (1, 3), src := some d6WId }],
    standsOn := [d6WId] }
def readNeon5_d6_reactionSharedPool : Bool :=
  (run .v5 b0 lane3 [d6GiveW, d6Lim1, d6Cause3, d6Rx1, d6Rx2]).verdicts.getLast? != some (R .limit)
#guard readNeon5_d6_reactionSharedPool

-- Twin: a person writes on the give to everyone: taken.
def readNeon7Twin : Bool :=
  (run .v5 b0 lane3 [d6GiveW, rowAct (me 4) 5 556 5 1 d6WId 1]).verdicts == [T, T]
#guard readNeon7Twin

/-! ### read-neon-8 (B8, D6). Laws 26, 28: a give to everyone can be narrowed
by its giver, and every person, its holder, sees it. -/
def d6Nar := narrowAct (me 1) 5 560 d6AllId .everyone ⟨5, true, false, false⟩ [101]
def readNeon5_d6_cannotNarrowEveryone : Bool :=
  let l := run .v5 b0 lane3 [d6GiveAll, d6Nar]
  l.verdicts == [T, T] && (l.rightsSeenBy (.person 4)).any (·.id == d6AllId)
#guard readNeon5_d6_cannotNarrowEveryone

-- Twin: its giver ends it: taken.
def readNeon8Twin : Bool :=
  (run .v5 b0 lane3 [d6GiveAll, endAct (me 1) 5 561 (.part 5) [d6AllId] [101]]).verdicts == [T, T]
#guard readNeon8Twin

/-! ### read-neon-9 (B9, D7). Laws 24, 26, 29: lending or narrowing a cover of
one exact act is not its use. -/
def d7Row (s : Sender) (v : Nat) (src : Id) : Act := rowAct s 5 v 5 1 src 42
def d7Digest (src : Id) : Digest := (contentOf (d7Row (me 4) 600 src)).digest
def d7ExId := mid (.person 1) 5 570
def d7LendId := mid (.person 4) 5 571
def d7GiveForAg := giveAct (me 1) 5 570 101 (.person 4) ⟨.exact 5 (d7Digest d7LendId), true, true, true⟩
def d7LendAg := lendAct (me 4) 5 571 d7ExId (.agent ⟨4, 9⟩) ⟨.exact 5 (d7Digest d7LendId), false, true, false⟩
def d7GiveSelf := giveAct (me 1) 5 570 101 (.person 4) ⟨.exact 5 (d7Digest d7ExId), true, true, true⟩
def d7NarSelf := narrowAct (me 4) 5 573 d7ExId (.person 4) ⟨.exact 5 (d7Digest d7ExId), false, true, false⟩ [d7ExId]
def readNeon5_d7_lendAndNarrowKillExactCover : Bool :=
  (run .v5 b0 lane3 [d7GiveForAg, d7LendAg, d7Row (ag 4 9) 572 d7LendId]).verdicts == [T, T, T] &&
  (run .v5 b0 lane3 [d7GiveSelf, d7NarSelf, d7Row (me 4) 574 d7ExId]).verdicts == [T, T, T]
#guard readNeon5_d7_lendAndNarrowKillExactCover

-- Twin: the cover lets its act through once.
def readNeon9Twin : Bool :=
  let vs := (run .v5 b0 lane3 [d7GiveSelf, d7Row (me 4) 574 d7ExId, d7Row (me 4) 575 d7ExId]).verdicts
  vs.take 2 == [T, T] && vs.getLast? != some T
#guard readNeon9Twin

/-! ### read-neon-10 (B10, D7). Laws 26, 29: a permission narrowed to one
exact act is a cover of that act, and is used with the lend below it. -/
def d7GiveP := giveAct (me 1) 5 580 101 (.person 4) ⟨5, false, true, true⟩
def d7PId := mid (.person 1) 5 580
def d7L1Id := mid (.person 4) 5 581
def d7L1 := lendAct (me 4) 5 581 d7PId (.agent ⟨4, 9⟩) ⟨.exact 5 (d7Digest d7L1Id), false, true, false⟩
def d7NarP := narrowAct (me 4) 5 583 d7PId (.person 4) ⟨.exact 5 (d7Digest d7L1Id), false, true, false⟩ [d7PId]
def readNeon5_d7_narrowedParentNotEnded : Bool :=
  (run .v5 b0 lane3 [d7GiveP, d7L1, d7NarP, d7Row (ag 4 9) 584 d7L1Id]).state.ended.contains d7PId
#guard readNeon5_d7_narrowedParentNotEnded

-- Twin: the lend itself is used.
def readNeon10Twin : Bool :=
  (run .v5 b0 lane3 [d7GiveP, d7L1, d7NarP, d7Row (ag 4 9) 584 d7L1Id]).state.ended.contains d7L1Id
#guard readNeon10Twin

/-! ### read-neon-11 (B11, D13). Law 59: a voice short of T, a dead voice and
an unrelated voice do not let an act name what its sender may not see. -/
def d13Upload : Act :=
  let i := pid (.person 1) 5 610
  { id := i, sender := me 1, place := .part 5,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1) (some 999)), slot := some (1, 1), src := some 101 },
               { id := ⟨i, 1⟩, kind := .hold, holder := .person 1,
                 payload := .body .none, src := some ⟨i, 0⟩ }],
    standsOn := [101] }
def d13HoldId := mid (.person 1) 5 610 1
def d13EndHold (vs : List Id := []) := endAct (me 4) 5 612 (.part 5) [d13HoldId] vs
def d13OneVoice := voiceAct (me 1) 5 611 101 100 (d13EndHold [])
def d13V1Id := mid (.person 1) 5 611
def readNeon5_d13_voiceLeaksHiddenItems : Bool :=
  (run .v5 b0 lane3 [d13Upload, d13OneVoice, d13EndHold [d13V1Id]]).verdicts.getLast? ==
  (run .v5 b0 lane3 [d13OneVoice, d13EndHold [d13V1Id]]).verdicts.getLast?
#guard readNeon5_d13_voiceLeaksHiddenItems

def d13Base1 : State := { State.lane [⟨101, 1, 1⟩] 1 100 200 with line := .lane 5 }
def d13Os1Act (vs : List Id := []) : Act :=
  let i := pid (.person 1) 5 615
  { id := i, sender := me 1, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨101, 1, 1⟩], T := 1, timer := some 10 }),
                 slot := some (0, 0), replaces := some 100 }],
    standsOn := 100 :: vs }
def d13VOs1 := voiceAct (me 1) 5 614 101 100 (d13Os1Act [])
def d13Os1 := d13Os1Act [mid (.person 1) 5 614]
def d13HV1 := voiceAct (me 1 7 (some 11)) 0 621 101 100 (handTo (me 2) 620 (.person 4) .cap)
def d13HV2 := voiceAct (me 2 7 (some 22)) 0 622 102 100 (handTo (me 2) 620 (.person 4) .cap)
def d13Hand4 := handTo (me 2) 620 (.person 4) .cap [mid (.person 1) 0 621, mid (.person 2) 0 622]
def d13UnrelV := voiceAct (me 1 7 (some 11)) 0 623 101 100 (handTo (me 1) 699 (.person 2) .lendMax)
def d13Probe := endAct (me 1) 0 624 .policy [mid (.person 2) 0 620] [mid (.person 1) 0 623]
def readNeon5_d13_deadAndUnrelatedVoiceLeak : Bool :=
  (run .v5 b0 d13Base1 [d13Upload, d13OneVoice, d13VOs1, d13Os1, d13EndHold [d13V1Id]]).verdicts.getLast? ==
    (run .v5 b0 d13Base1 [d13OneVoice, d13VOs1, d13Os1, d13EndHold [d13V1Id]]).verdicts.getLast? &&
  (runBase .v5 base2 [d13HV1, d13HV2, d13Hand4, d13UnrelV, d13Probe]).1.verdicts.getLast? ==
    (runBase .v5 base2 [d13UnrelV, d13Probe]).1.verdicts.getLast?
#guard readNeon5_d13_deadAndUnrelatedVoiceLeak

-- Twin: without a voice, her end of the hidden hold is refused `.live`.
def readNeon11Twin : Bool := (run .v5 b0 lane3 [d13Upload, d13EndHold []]).verdicts == [T, R .live]
#guard readNeon11Twin

/-! ### read-neon-12 (B12, D1, D2). Law 23 with the map's D1 and D2: no lane is
made in the base, and a line that says it is a lane is not the base. -/
def d1MakeInBase : Act :=
  let i := pid (.person 1) 0 700
  { id := i, sender := { who := .person 1, deploy := true }, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .lane, holder := .person 1, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := ⟨i, 2⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨⟨i, 1⟩, 1, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }
def d1LaneSt : Start := { id := mid (.person 1) 0 700 0, kind := .lane, holder := .person 1, payload := .body .none }
def readNeon5_d1d2_makingAndOpenOf : Bool :=
  !startBacked .v5 d1MakeInBase [] [] [] {} (({} : SignIns).atDeploy { line := .base }) d1LaneSt [] [] .base &&
  openOf { line := .lane 5 } != .base
#guard readNeon5_d1d2_makingAndOpenOf

-- Twin: the base is the base, and a made lane is open.
def readNeon12LineTwin : Bool := openOf { line := .base } == .base && openOf lane3 == .open
#guard readNeon12LineTwin

/-! ### Left to the next edition

read-neon-13 (B13, D1; laws 16, 23, 54), its line in `R5/next-edition.md`:
`LawsDefs.takesT` asks `firstSeat` of the act as sent, the judge of
`Table.v5` of `Table.v5.idsOf a`. Neon's guard asked the core's `firstSeat` to
take ids as sent, which the judge never gives it; this one asks that `takesT`
say what the judge does. Red, kept as `#guard !`. -/
def d1SeatRaw : Act :=
  let i := p1 2
  { id := i, sender := atDep (some 11), place := .fixed,
    starts := [{ id := 999, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := 998, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨⟨i, 0⟩, 1, 1⟩], T := 1, signatures := true }),
                 slot := some (0, 0) }] }
def readNeon13TakesTRed : Bool :=
  let s := (runBase .v5 { line := .base } [fk1]).1.state
  (runBase .v5 { line := .base } [fk1, d1SeatRaw]).1.verdicts == [T, T] && !takesT s d1SeatRaw
#guard !readNeon13TakesTRed

end AfterRead.Neon

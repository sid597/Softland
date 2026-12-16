import Machine.LawsPairs.Fixtures

/-!
# The red guards of edition 3 (run 4, stage 1)

For each fault of the core that run 3's ledger holds (`run-3/ledger.md`, the
core's rows, and K268, K308, K311 on `LawsDefs.lean`), one line of
`run-3/next-edition.md` that has no row (`ne32`), and three points of the
fifth pass (laws 54, 59, 60): a check by evaluation that says what the law
asks, and its twin. Nothing here is a proof.

- **The red guard** (`kNNNRed`) is true only if the core does what the law
  asks. On edition 2 (`d7a609cc`) it fails: by evaluation, or, where the law
  asks the core to hold a thing it has no place for, by not compiling. Such a
  guard is written against the smallest shape that would hold the thing, and
  the shape is in a comment marked `proposed shape`. The mend may change only
  the syntax of such a guard, never what it checks.
- **Its twin** (`kNNNTwin`) is the nearest history the law lets through. It
  is true on edition 2 and stays true after the mend, so a core that refuses
  everything does not pass the red guard's row.
- A row whose guard passes on edition 2 is named `kNNNGuard`, and its comment
  says why the row is still held.

A guard built on a state the machine did not reach (an item put into a
state by hand) says so in its comment. The laws are quoted as the ledger's
rows quote them, from `proofs/LAWS.md` at its fifth pass.

Only `Machine.LawsPairs.Fixtures` is imported: every history taken from a
proof or a pair file is copied here, so that this file does not fall when
those files fall at the mend.

This file is in `Machine.lean` (after the read), so `lake build Machine`
checks every guard; what edition 3 leaves out is checked in its last section.
-/

namespace Machine.Edition3Pairs

open Machine Machine.Pairs Machine.LawsPairs

/-! ## Helpers -/

/-- Every act was taken, and there was one. -/
def allTaken (vs : List Verdict) : Bool := !vs.isEmpty && vs.all (· == T)

/-- Every act but the last was taken, and the last was refused, in whatever
name. -/
def endsRefused (vs : List Verdict) : Bool :=
  !vs.isEmpty && vs.dropLast.all (· == T) && vs.getLast?.any (· != T)

/-- What the line says to `a` after the history `h`. -/
def xAfter (t : Table) (base : BaseRecord) (s : State) (h : List Act) (a : Act) : Answer :=
  (run t base s h).answer t base a

/-- Person `p` says that agent `n` is hers (law 60), sent by `s`, in the
record of `at_` (copied from `LawsPairs/F_Identity.lean`). -/
def agentIsHers (id : Id) (p : Nat) (n : AgentId) (s : Sender := me p) (at_ : Nat := p) : Act :=
  { id := own s id, sender := s, place := .person at_,
    starts := [{ id := id, kind := .agentOf, holder := .agent n, payload := .body .none }] }

instance (s : State) (a : Act) (x y : Policy) : Decidable (Policy.sameFor s a x y) := by
  unfold Policy.sameFor; exact inferInstance

/-- A narrowing of the right `src` to `r`, held by `holder`. -/
def xNarrow (id : Id) (s : Sender) (src : Id) (holder : Party) (r : Right) (on : List Id) : Act :=
  { id := own s id, sender := s, place := .part r.part,
    starts := [{ id := id, kind := .narrowing, holder := holder, payload := .body (.right r),
                 src := some src }],
    standsOn := on }

/-! ## K252. Laws 59, 13, 36

Law 59: what she stands on is read "from those ids and nowhere else". -/

/-- A gives D write only on part 5 (305); a rule reads the part; A gives D see
(306), which D's row does not name. -/
def x252WOnly : Act := give 305 (me 1) 101 (.person 4) ⟨5, false, true, false⟩
def x252Rule : Act := control 344 (me 1) 101 5 .rule (.rule (.rowsAtMost 9))
def x252See : Act := give 306 (me 1) 101 (.person 4) ⟨5, true, false, false⟩
def x252Row : Act := rowIn 572 (me 4) 5 305 1 3

-- Red: the see right she does not name does not change her verdict. On
-- edition 2 the rule refuses her without it and she is taken with it.
def k252Red : Bool :=
  xAfter .v3 b0 lane3 [x252Rule, x252WOnly, x252See] x252Row ==
    xAfter .v3 b0 lane3 [x252Rule, x252WOnly] x252Row
#guard k252Red

-- Twin: with no rule, her row on the write right she names is taken, the
-- unnamed see right beside it.
def k252Twin : Bool := verdicts .v3 b0 lane3 [x252WOnly, x252See, x252Row] == [T, T, T]
#guard k252Twin

/-! ## K255. Laws 40, 43, 60; Q12

Law 43: "one count applies to every party", and not the person at the root
of a lend (Q12); law 40: a refusal is read by its sender and the lane's
owners, "by nobody else". -/

def x255Cap : BaseRecord := [{ ways := [7], cap := some 2 }]
def x255CapAg : BaseRecord := [{ ways := [7], cap := some 2, agents := [(9, 4)] }]
/-- A gives D write and give on part 5, no see; D lends write to agent 9. -/
def x255Give : Act := give 301 (me 1) 101 (.person 4) ⟨5, false, true, true⟩
def x255Lend : Act := lend 302 (me 4) 301 (.agent 9) ⟨5, false, true, false⟩
def x255Run : Act := rowIn 501 (agent 9) 5 302 1 1
def x255D : Act := rowIn 502 (me 4) 5 301 2 1

-- Red: where the base keeps agent 9 for nobody, its row is not counted to D
-- (her own row is taken under the cap of 2) and its receipt is not hers.
def x255St : State := (run .v3 x255Cap lane3 [x255Give, x255Lend]).state
def k255Red : Bool :=
  verdicts .v3 x255Cap lane3 [x255Give, x255Lend, x255Run, x255D] == [T, T, T, T] &&
  xAfter .v3 x255Cap x255St [x255Run] x255D == .judged T &&
  !((run .v3 x255Cap lane3 [x255Give, x255Lend, x255Run]).seenBy 4).receipts.any
    (fun j => j.act.id == x255Run.id)
#guard k255Red

-- Twin: where the base keeps agent 9 as D's, its row is counted to her and
-- her own row is refused by the limit.
def k255Twin : Bool :=
  verdicts .v3 x255CapAg lane3 [x255Give, x255Lend, x255Run, x255D] == [T, T, T, R .limit] &&
  xAfter .v3 x255CapAg x255St [x255Run] x255D == .judged (R .limit)
#guard k255Twin

/-! ## K256. Laws 18, 21, 49

Law 18: "a person holds one ownership in a lane at a time". -/

def tCh : Table := { Table.v3 with challengesOwnership := true }

-- Guard (passes on edition 2): an owner act that seats A a second time is
-- refused, on the table that reads her clock by ownership too. Edition 2
-- already refuses it (`.code`, law 18 counted by person); K256's point is
-- that the bound on one act's work rests on this refusal (law 49), so the
-- guard holds it through the mend.
def k256Guard : Bool :=
  endsRefused ((verdicts .v3 b0 lane3 hTwice).take 3) &&
  endsRefused ((verdicts tCh b0 lane3 hTwice).take 3)
#guard k256Guard

-- Twin: seating a fourth person is taken on both tables.
def x256Add : List Act :=
  [voice 811 1 101 (addOwner 4 false []) (some 100), voice 812 2 102 (addOwner 4 false []) (some 100),
   addOwner 4 false [811, 812]]
def k256Twin : Bool :=
  verdicts .v3 b0 lane3 x256Add == [T, T, T] && verdicts tCh b0 lane3 x256Add == [T, T, T]
#guard k256Twin

/-! ## K263. Laws 26, 29, 54; Q9

Law 54 (Q9): the digest covers what she sent, without the door's stamps; it is
a hash, not the act's printed text. -/

/- proposed shape:
structure Digest where
  hash : Nat          -- the model's stand-in for the hash's bytes; no text
def Content.digest (c : Content) : Digest := ⟨…an injective encoding of `c`…⟩
-/
-- Red (fails by not compiling on edition 2): the digest is a hash, and two
-- contents that differ have two digests.
def k263Red : Bool :=
  (contentOf aRow).digest.code != (contentOf dRow).digest.code
#guard k263Red

-- Twin: one content, one digest; two contents, two digests.
def k263Twin : Bool :=
  (contentOf aRow).digest == (contentOf aRow).digest &&
  (contentOf aRow).digest != (contentOf dRow).digest
#guard k263Twin

/-! ## K264. Law 21; Q4

Law 21 (Q4): a taken act of hers on the fixed path stops a challenged owner's
clock; an item in a part does not. -/

-- Guard (passes on edition 2): B, challenged, writes a row into part 5; her
-- time still runs out. Edition 2 reads the clock through `answers` (here,
-- voice, challenge, owner state); no history was found where an item of those
-- four kinds stops it and no taken act of hers on the fixed path does, so
-- this row holds the half that can be shown: an item in a part does not.
def k264Guard : Bool := bIsOut [challenge 360 1 101 2, row 501 (me 2) 5 102 1] 20
#guard k264Guard

-- Twin: her "I am here" stops it; with nothing of hers it runs out.
def k264Twin : Bool :=
  !bIsOut [challenge 360 1 101 2, here 712 2 102] 20 && bIsOut [challenge 360 1 101 2] 20
#guard k264Twin

/-! ## K265. Law 29; Q11

Law 29 (Q11 row 4): a cover is one value, one exact act among them. -/

def xActA : Act := rowIn 501 (me 4) 5 301 1 1
def xActB : Act := rowIn 502 (me 4) 5 301 2 9
/-- A gives D see on the one exact act `xActA`. -/
def xGiveExactSee : Act :=
  { id := own (me 1) 381, sender := me 1, place := .part 5,
    starts := [{ id := 381, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨Covers.exact 5 (contentOf xActA).digest, true, false, false⟩),
                 src := some 101 }],
    standsOn := [101] }

-- Red: see on one exact act does not let her see the whole part.
def k265Red : Bool := !maySee (stateOf [xGiveExactSee]) (.person 4) (.part 5)
#guard k265Red

-- Twin: see on the part does; the exact give is taken.
def k265Twin : Bool :=
  maySee (stateOf [g4]) (.person 4) (.part 5) && verdicts .v3 b0 lane3 [xGiveExactSee] == [T]
#guard k265Twin

/-! ## K267. Laws 24, 28, 25

Law 28: "a lender above it" sees it only while she stands; law 25: a lend
"falls when a lender ends". -/

def x267Dead : List Act := [g1, g2, g3, endOf 311 (me 4) (.part 5) [302] [301]]

-- Red: after D ends her lend 302 to agent 9, agent 9 no longer sees 303, the
-- lend it made below it.
def k267Red : Bool := !((lineOf x267Dead).rightsSeenBy (.agent 9)).any (·.id == 303)
#guard k267Red

-- Twin: while 302 stands, agent 9 sees 303; the history is taken.
def k267Twin : Bool :=
  ((lineOf [g1, g2, g3]).rightsSeenBy (.agent 9)).any (·.id == 303) &&
  verdicts .v3 b0 lane3 x267Dead == [T, T, T, T]
#guard k267Twin

/-! ## K268 (LawsDefs). Laws 40, 43; Q12

`State.hides` reads the record's count (`it.root`): a row of an agent the
base keeps for nobody is not counted to the lender (Q12), so it is another's
write, hidden from her where she may not see. -/

def x268S : State := (run .v3 x255Cap lane3 [x255Give, x255Lend, x255Run]).state
def x268SAg : State := (run .v3 x255CapAg lane3 [x255Give, x255Lend, x255Run]).state

-- Red: agent 9's row, counted to nobody of D's, is hidden from D, who has no
-- see on part 5.
def k268Red : Bool := x268S.started.any (fun it => it.id == 501 && x268S.hides 4 it)
#guard k268Red

-- Twin: where the base keeps agent 9 as D's, the row is counted to her and is
-- not hidden from her.
def k268Twin : Bool := !x268SAg.started.any (fun it => it.id == 501 && x268SAg.hides 4 it)
#guard k268Twin

/-! ## K270. Laws 49, 51

Law 49: a ceiling on the work of one turn; law 51: no lifetime total. -/

-- Red: moved after the read to the last section, "Left out of edition 3"
-- (C22, left out by the map).

-- Twin: no lifetime total: twenty rows of A, one per turn, are all taken.
def k270Twin : Bool :=
  allTaken (verdicts .v3 b0 lane3 ((List.range 20).map fun i => rowIn (Id.ofNat (600 + i)) (me 1) 5 101 (i + 2)))
#guard k270Twin

/-! ## K271. Laws 46, 54

Law 46: a hold is made only by uploading the bytes the digest names. Law 54:
an id is used once. -/

/-- A's second act starts an item under the id 500 that `aRow` started. -/
def x271Again : Act := { rowIn 500 (me 1) 5 101 2 4 with id := own (me 1) 600 }

-- Guard (passes on edition 2): an act that starts an item under an id
-- already started is refused. Edition 2 checks this; the row's "the judge may
-- not check that ids are fresh" is held here so that the mend of item ids
-- (law 54, fifth pass) does not lose it.
def k271Guard : Bool := endsRefused (verdicts .v3 b0 lane3 [aRow, x271Again])
#guard k271Guard

-- Twin: under a fresh item id it is taken; the same act sent again is
-- answered with its verdict.
def k271Twin : Bool :=
  verdicts .v3 b0 lane3 [aRow, rowIn 600 (me 1) 5 101 2 4] == [T, T] &&
  (lineOf [aRow]).answer .v3 b0 aRow == .again T
#guard k271Twin

-- Red (b): moved after the read to the last section, "Left out of edition 3"
-- (C21, left out by the map).

-- Twin: the verdicts read no bytes; a refused upload keeps none.
def k271bTwin : Bool :=
  (world [1, 2, 3] [g1, up]).line.verdicts == [T, T] && (world [1, 2, 3] [up]).bytes == []
#guard k271bTwin

/-! ## K273. Laws 43, 44

Law 43: "one count applies to every party"; by K218's default a release is an
item started, and is counted. -/

-- Red: under a limit of 2, A's lend, her release, then a second lend: the
-- third counted thing is refused.
def k273Red : Bool :=
  verdicts .v3 b0 lane3 [limit2, install 330 7 5, release 332 (me 1) 101 7 5, install 331 8 5] ==
    [T, T, T, R .limit]
#guard k273Red

-- Twin: two lends under the limit of 2 are taken.
def k273Twin : Bool := verdicts .v3 b0 lane3 [limit2, install 330 7 5, install 331 8 5] == [T, T, T]
#guard k273Twin

/-! ## K275. Laws 3, 60

Law 3 (fifth pass): a verdict reads the base's record of whose agent an agent
is, so two policies that differ in it are not the same for her. -/

-- Edition 4 (D15, K335), turned by law 3 at the sixth pass: "for an agent,
-- whose agent it is" is read only of the agents the act names, so
-- `Policy.sameFor` takes the state and the act. Edition 3's red said that a
-- policy keeping agent 9 as D's is not the same for D as one keeping it for
-- nobody, whatever D's act; law 3 says so only of an act that names agent 9.

-- Red: a policy that keeps agent 9 as D's is not the same, for agent 9's row,
-- as one that keeps it for nobody.
def k275Red : Bool := !decide (Policy.sameFor x255St x255Run pol0 { pol0 with agents := [(9, 4)] })
#guard k275Red

-- Twin: the same two policies are the same for D's own row, which names no
-- agent; and a policy that differs only in another person's keys is the same
-- for it.
def k275Twin : Bool :=
  decide (Policy.sameFor x255St x255D pol0 { pol0 with agents := [(9, 4)] }) &&
  decide (Policy.sameFor x255St x255D pol0 { pol0 with keys := pol0.keys ++ [(1, 99)] })
#guard k275Twin

/-! ## K276. Laws 5, 23, 54, 59

Law 23: "`:system` holds nothing". -/

def x276Lend : Act := lend 390 (me 1) 101 .system ⟨5, false, true, false⟩
def x276Rel : Act :=
  { id := own (me 1) 391, sender := me 1, place := .part 5,
    starts := [{ id := 391, kind := .release, holder := .system,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some 101, hangs := true }],
    standsOn := [101] }

-- Guard (passes on edition 2): neither a lend nor a release held by
-- `:system` is taken (the fourth pass mended the lend). The row's other
-- halves: the hashed id and the lane's own id are K286's and law 54's guards;
-- a maker held by `:system` is K293 (b).
def k276Guard : Bool :=
  verdicts .v3 b0 lane3 [x276Lend] != [T] && verdicts .v3 b0 lane3 [x276Rel] != [T]
#guard k276Guard

-- Twin: the same release held by a reaction is taken.
def k276Twin : Bool := verdicts .v3 b0 lane3 [install 330 7 5, release 332 (me 1) 101 7 5] == [T, T]
#guard k276Twin

/-! ## K277. Laws 34-40

Law 36: "what judges a writer is hers to learn": the base's cap and global
rules judge her. Law 40: a refusal is read by its sender, an agent too. -/

/- proposed shape:
structure Learn where
  limit : Option Nat
  rules : List Rule
  cap : Option Nat
  globalRules : List Rule
def Line.hersToLearnAt (t : Table) (base : BaseRecord) (l : Line) (pl : Place) : Learn
-/
-- Red (fails by not compiling on edition 2): the base's cap and global rules
-- are hers to learn.
def x277Base : BaseRecord := [{ pol0 with cap := some 5, globalRules := [.valueAtMost 3] }]
def k277Red : Bool :=
  (Line.hersToLearnAt .v3 x277Base (lineOf []) (.part 5)).cap == some 5 &&
  (Line.hersToLearnAt .v3 x277Base (lineOf []) (.part 5)).globalRules == [Rule.valueAtMost 3]
#guard k277Red

-- Twin: the part's limit is hers to learn.
def k277Twin : Bool := (Line.hersToLearn .v3 (lineOf [limit2]) (.part 5)).1 == some 2
#guard k277Twin

/- proposed shape:
def Line.seenByParty (l : Line) (who : Party) : Seen   -- a read for any party
-/
/-- Agent 9 writes into part 6 on its write right on part 5: refused. -/
def x277Agent : Act := rowIn 503 (agent 9) 6 302 1 1
-- Red (fails by not compiling on edition 2): the agent reads its own refusal.
def k277bRed : Bool :=
  ((lineOf [g1, g2, x277Agent]).seenByParty (.agent 9)).receipts.any (·.act.id == x277Agent.id)
#guard k277bRed

-- Twin: the refusal is refused, and an owner reads it.
def k277bTwin : Bool :=
  endsRefused (verdicts .v3 b0 lane3 [g1, g2, x277Agent]) &&
  ((lineOf [g1, g2, x277Agent]).seenBy 1).receipts.any (·.act.id == x277Agent.id)
#guard k277bTwin

/-! ## K280. Laws 18, 53, 55

Law 53: a voice is an act of its own. -/

def x280Voice : Act :=
  let v := voice 811 1 101 (cl []) (some 100)
  { v with starts := v.starts ++ [{ id := 812, kind := .here, holder := .person 1,
                                     payload := .body .none }] }

-- Red: a voice act that also starts an "I am here" is refused.
def k280Red : Bool := verdicts .v3 b0 lane3 [x280Voice] != [T]
#guard k280Red

-- Twin: the voice and the "I am here", each an act of its own, are taken.
def k280Twin : Bool := verdicts .v3 b0 lane3 [voice 811 1 101 (cl []) (some 100), here 813 1 101] == [T, T]
#guard k280Twin

/-! ## K281. Laws 24, 25, 26; Q11

Law 25: a narrowing "only narrows"; law 26 (Q11 row 5): it keeps the id and is
capped to what is left. -/

-- Red: A narrows D's full right 301 to see only; D narrows it back to full;
-- D's row on 301 is not taken.
def k281Red : Bool :=
  (verdicts .v3 b0 lane3
    [g1, xNarrow 350 (me 1) 301 (.person 4) ⟨5, true, false, false⟩ [101],
     xNarrow 351 (me 4) 301 (.person 4) full [301], xActA]).getLast? != some T
#guard k281Red

-- Twin: D narrows her own full right to write only, and writes.
def k281Twin : Bool :=
  verdicts .v3 b0 lane3 [g1, xNarrow 351 (me 4) 301 (.person 4) ⟨5, false, true, false⟩ [301], xActA] ==
    [T, T, T]
#guard k281Twin

/-! ## K282. Law 39

Law 39: `:replaces` needs see; a blind `:replaces` is refused in one name,
whatever the cell holds. -/

-- Red: D, with write and no see, replaces A's row 500 and a row 999 that is
-- not there: one answer, and not taken.
def k282Red : Bool :=
  xAfter .v3 b0 lane3 [aRow, x252WOnly] (row 503 (me 4) 5 305 2 (some 500)) ==
    xAfter .v3 b0 lane3 [aRow, x252WOnly] (row 503 (me 4) 5 305 2 (some 999)) &&
  xAfter .v3 b0 lane3 [aRow, x252WOnly] (row 503 (me 4) 5 305 2 (some 500)) != .judged T
#guard k282Red

-- Twin: with see, D replaces A's row.
def k282Twin : Bool := verdicts .v3 b0 lane3 [aRow, g1, row 503 (me 4) 5 301 2 (some 500)] == [T, T, T]
#guard k282Twin

/-! ## K286. Laws 5, 54; Q9

Law 54 (Q9): the lane is in the hash of a picked id, and the gate checks it
against the lane the act lands in. -/

def x286r3 : Act := { rowIn 530 (me 1) 5 101 1 with id := .picked (.person 1) 3 530 }
def x286r7 : Act := { rowIn 531 (me 1) 5 101 2 with id := .picked (.person 1) 7 531 }

-- Red: two rows in one line, under ids made for lanes 3 and 7, are not both
-- taken.
def k286Red : Bool := !allTaken (verdicts .v3 b0 lane3 [x286r3, x286r7])
#guard k286Red

-- Twin: two rows under ids made for one lane, the lane of every fixture, are.
def k286Twin : Bool := verdicts .v3 b0 lane3 [rowIn 530 (me 1) 5 101 1, rowIn 531 (me 1) 5 101 2] == [T, T]
#guard k286Twin

/-! ## K287. Law 44

Law 44: "a chain of lends has a maximum". The state has a hand put in by hand
(not reached by a history). -/

def x287Hand : Item :=
  { id := 650, kind := .hand, holder := .person 1, payload := .body (.piece .cap),
    place := .policy, giver := some (.person 1) }
def x287S : State := { lane3 with started := lane3.started ++ [x287Hand] }
-- Run 4, last round (neon's B2b, laws 56, 57): the lend of a hand sits where
-- the hand sits, in the base's policy; the fixture placed it on `.part 5`.
def x287L : Act :=
  { id := own (me 1) 700, sender := me 1, place := .policy,
    starts := [{ id := 700, kind := .lent, holder := .agent 9, payload := .body (.piece .cap),
                 src := some 650, hangs := true }],
    standsOn := [650] }

-- Red: with the ceiling at 0, A's lend of her hand to her agent is refused.
def k287Red : Bool := judge .v3 [{ pol0 with agents := [(9, 1)], maxLends := some 0 }] x287S x287L != .taken
#guard k287Red

-- Twin: with the ceiling at 1, it is taken.
def k287Twin : Bool := judge .v3 [{ pol0 with agents := [(9, 1)], maxLends := some 1 }] x287S x287L == .taken
#guard k287Twin

/-! ## K289. Laws 16, 22, 25

Law 25: agents, runs and stored reactions only borrow. -/

def x289Maker (h : Party) : Act :=
  { id := own (me 1) 641, sender := me 1, place := .person 1,
    starts := [{ id := 641, kind := .maker, holder := h, payload := .body .none }],
    standsOn := [101] }

-- Red: a right to make lanes held by agent 9, started in the base, is refused.
def k289Red : Bool := judge .v3 [policyOf aBase3] aBase3 (x289Maker (.agent 9)) != .taken
#guard k289Red

-- Twin: held by A herself, it is taken.
def k289Twin : Bool := judge .v3 [policyOf aBase3] aBase3 (x289Maker (.person 1)) == .taken
#guard k289Twin

/-! ## K290. Laws 32, 56

Law 32: every act on a person's keys is signed, her first key apart. -/

def x290DropA : Act := { endOf 701 (me 1 7 (some 11)) (.person 1) [91] with id := own (me 1) 701 }
def x290Voices : List Act :=
  [voice 684 2 102 (revokeB []) (some 100) (some 12), voice 683 3 103 (revokeB []) (some 100) (some 13)]
def x290After (h : List Act) (a : Act) : Option Verdict :=
  (runBase .v3 aBase3 (h ++ [a.atBasePoint (runBase .v3 aBase3 h).2.length])).1.verdicts.getLast?

-- Red: A drops her own key, then sends the revoke of B's key unsigned: refused.
def k290Red : Bool := x290After (x290DropA :: x290Voices) (revokeB [684, 683]) != some T
#guard k290Red

-- Twin: with her key, signed, the revoke is taken.
def k290Twin : Bool :=
  x290After x290Voices { revokeB [684, 683] with sender := me 1 7 (some 11) } == some T
#guard k290Twin

/-! ## K291. Law 59

Law 59: an act stands only on rights she holds; an act that names a right she
does not hold is refused. -/

def x291Rel : Act := release 332 (me 2) 102 7 5
def x291Act : Act := { rowIn 530 (me 1) 5 101 2 with standsOn := [101, 332] }

-- Red: A's row that names B's release is refused.
def k291Red : Bool := (verdicts .v3 b0 lane3 [x291Rel, x291Act]).getLast? != some T
#guard k291Red

-- Twin: her row naming only her ownership is taken.
def k291Twin : Bool := verdicts .v3 b0 lane3 [x291Rel, rowIn 530 (me 1) 5 101 2] == [T, T]
#guard k291Twin

/-! ## K293. Laws 19, 20, 22, 23, 24

Law 19: "a limit applies only to writes and gives"; law 23: "`:system` holds
nothing"; law 20: "after close nothing else changes the owners"; laws 22 and 24
with K259: a hand lent to her own agent is lawful, so the base stays well
made. -/

def x293Lim : List Act := [g1, control 340 (me 1) 101 5 .limit (.num 0)]
def x293Nar : Act := xNarrow 380 (me 4) 301 (.person 4) ⟨5, true, false, false⟩ [301]

-- Red (a): under a limit of 0, D's narrowing of her own right is taken.
def k293aRed : Bool := (lineOf x293Lim).answer .v3 b0 x293Nar == .judged T
#guard k293aRed

-- Twin (a): her row is refused by the limit; with no limit the narrowing is
-- taken.
def k293aTwin : Bool :=
  (lineOf x293Lim).answer .v3 b0 xActA == .judged (R .limit) &&
  (lineOf [g1]).answer .v3 b0 x293Nar == .judged T
#guard k293aTwin

-- Red (b): an owner of the base cannot start a right to make lanes held by
-- `:system`.
def k293bRed : Bool := judge .v3 b0 aBase3 (x289Maker .system) != .taken
#guard k293bRed

-- Twin (b): held by her, it is taken.
def k293bTwin : Bool := judge .v3 b0 aBase3 (x289Maker (.person 1)) == .taken
#guard k293bTwin

def x293Closed : List Act :=
  [voice 351 1 101 (cl []) (some 100), voice 352 2 102 (cl []) (some 100), cl [351, 352]]
def x293VEnd : Act := voice 371 1 101 (endOf 372 (me 1) .fixed [100]) (some 100)

-- Red (c): a closed lane does not take a voice to end the owner state.
-- Edition 4 (D4), law 20 at its sixth pass: "A closed lane takes any voice";
-- the act it is for is judged when it lands.
def k293cRed : Bool := judge .v3 b0 (stateOf x293Closed) x293VEnd == .taken
#guard k293cRed

-- Twin (c): the lane closes, and before it closes it takes that voice.
def k293cTwin : Bool := verdicts .v3 b0 lane3 x293Closed == [T, T, T] && judge .v3 b0 lane3 x293VEnd == .taken
#guard k293cTwin

def x293BAg : BaseRecord := [{ pol0 with agents := [(9, 4)] }]
def x293LendHand : Act :=
  { id := own (me 4) 662, sender := me 4, place := .policy,
    starts := [{ id := 662, kind := .lent, holder := .agent 9,
                 payload := .body (.piece .globalRule), src := some 660, hangs := true }],
    standsOn := [660] }
def x293Hand : List Act := passBase (handTo 660 (.person 4) .globalRule)

-- Red (d): D lends her hand to her own agent: taken, and the base is well made.
def k293dRed : Bool :=
  allTaken (run .v3 x293BAg aBase3 (x293Hand ++ [x293LendHand])).verdicts &&
  (run .v3 x293BAg aBase3 (x293Hand ++ [x293LendHand])).state.wellMade
#guard k293dRed

-- Twin (d): the hand alone: taken, well made.
def k293dTwin : Bool :=
  allTaken (run .v3 x293BAg aBase3 x293Hand).verdicts && (run .v3 x293BAg aBase3 x293Hand).state.wellMade
#guard k293dTwin

/-! ## K294. Laws 24, 25

Law 25: a lend "falls when a lender ends". -/

/-- Agent 9 makes D's lane under the maker 77 (a draft lane); D lends it full
on part 5 as 77... -/
-- Run 4, last round (fable's B3, laws 55, 60): the base also keeps agent 9 as
-- person 4's, as a base that reached this maker row does.
def x294Base : BaseRecord := [{ pol0 with makers := [(77, .agent 9, 4)], agents := [(9, 4)] }]
def x294H : List Act :=
  [make 10 (agent 9) 4, lend 77 (me 4) 11 (.agent 9) full,
   lend 78 (agent 9) 77 (.person 3) full, endOf 79 (me 4) (.part 5) [77] [11]]

-- Red: after D ends 77, agent 9 neither lends from it again nor ends a lend
-- standing on it.
def k294Red : Bool :=
  xAfter .v3 x294Base {} x294H (lend 80 (agent 9) 77 (.person 3) full) != .judged T &&
  xAfter .v3 x294Base {} x294H (endOf 81 (agent 9) (.part 5) [78] [77]) != .judged T
#guard k294Red

-- Twin: the history is taken; before 77 ends, agent 9 lends from it again.
def k294Twin : Bool :=
  verdicts .v3 x294Base {} x294H == [T, T, T, T] &&
  xAfter .v3 x294Base {} (x294H.take 3) (lend 80 (agent 9) 77 (.person 3) full) == .judged T
#guard k294Twin

/-! ## K295. Laws 39, 44, 49

Law 39: `:replaces` needs see. -/

def x295Row (id : Id) (r : Option Id) : Act :=
  { id := own (agent 9) id, sender := agent 9, place := .part 5,
    starts := [{ id := id, kind := .row, holder := .agent 9,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some 77,
                 replaces := r }],
    standsOn := [77] }
def x295H : List Act :=
  [make 10 (agent 9) 4, control 20 (me 4) 11 5 .rule (.rule (.stale .never)), x295Row 500 none]

-- Red: in the draft lane, agent 9, which may not see part 5, does not replace
-- a row.
def k295Red : Bool := xAfter .v3 x294Base {} x295H (x295Row 501 (some 500)) != .judged T
#guard k295Red

-- Twin: it writes a row that names none.
def k295Twin : Bool := verdicts .v3 x294Base {} x295H == [T, T, T]
#guard k295Twin

/-! ## K296. Laws 18, 53; Q13

Q13, law 53: a voice is used up by the one act it lets through, so two voices
are two contents. -/

-- Red: two voices for one close, in one lane, are two contents.
def k296Red : Bool :=
  contentOf (voice 351 1 101 (cl []) (some 100)) != contentOf (voice 352 2 102 (cl []) (some 100))
#guard k296Red

-- Twin: the close that cites voices and the one that cites none are one
-- content: a voice agrees to the act, not to its citations.
def k296Twin : Bool := contentOf (cl []) == contentOf (cl [351, 352])
#guard k296Twin

/-! ## K305. Laws 46, 47, 59

Law 47: "the writer of bytes that an agent or a run uploaded is the person at
the root of its lend". -/

-- Run 4, last round (fable's B3, laws 55, 60): the base also keeps agent 1 as
-- person 1's, as a base that reached this maker row does.
def x305Base : BaseRecord :=
  [{ ways := [7], signedIn := [1], makers := [(777, .agent 1, 1)], agents := [(1, 1)] }]
def x305Make : Act :=
  { id := .picked (.agent 1) 0 1, sender := { who := .agent 1, verifier := 7 }, place := .fixed,
    starts := [{ id := 1, kind := .lane, holder := .system, payload := .body .none },
               { id := 2, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := 3, kind := .ownerState, holder := .agent 1,
                 payload := .body (.owners { seats := [⟨2, 1, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }
def x305S : State := (run .v3 x305Base {} [x305Make]).state
def x305Up (holder : Party) : Act :=
  { id := .picked (.agent 1) 0 2, sender := { who := .agent 1, verifier := 7 }, place := .part 0,
    starts := [{ id := 501, kind := .row, holder := .agent 1,
                 payload := .body (.row (.value 1) (some 99)), slot := some (1, 1), src := some 777 },
               { id := 502, kind := .hold, holder := holder, payload := .body .none, src := some 501 }],
    standsOn := [777] }

-- Red: in the draft lane, the agent's upload whose hold is the agent's own is
-- refused (the hold is person 1's, the root of 777).
def k305Red : Bool := judge .v3 x305Base x305S (x305Up (.agent 1)) != .taken
#guard k305Red

-- Twin: in a made lane, an agent's upload whose hold is D's is taken; the
-- draft lane is well made.
def k305Twin : Bool := verdicts .v3 b0 lane3 [g1, g2, agentUp (.person 4)] == [T, T, T] && x305S.wellMade
#guard k305Twin

/-! ## K306. Law 45

Law 45: "the release is lent, and ends when the see it was lent from ends". -/

def xExfil : List Act :=
  [{ id := own (me 1) 301, sender := me 1, place := .part 0,
     starts := [{ id := 301, kind := .given, holder := .person 4,
                  payload := .body (.right ⟨0, true, true, true⟩), src := some 101 }],
     standsOn := [101] },
   { id := own (me 4) 302, sender := me 4, place := .part 0,
     starts := [{ id := 302, kind := .release, holder := .reaction 1,
                  payload := .body (.right ⟨0, true, false, false⟩), src := some 301, hangs := true }],
     standsOn := [301] },
   { id := own (me 1) 303, sender := me 1, place := .part 1,
     starts := [{ id := 303, kind := .lent, holder := .reaction 1,
                  payload := .body (.right ⟨1, false, true, false⟩), src := some 101, hangs := true }],
     standsOn := [101] },
   { id := own (me 1) 304, sender := me 1, place := .part 0,
     starts := [{ id := 304, kind := .narrowing, holder := .person 4,
                  payload := .body (.right ⟨0, false, true, true⟩), src := some 301 }],
     standsOn := [101] },
   rowIn 500 (me 1) 0 101 1 42]
def xExfilAct : Act :=
  { id := .caused (.reaction 1) (rowIn 500 (me 1) 0 101 1 42).id,
    sender := { who := .reaction 1, verifier := 0 }, place := .part 1,
    starts := [{ id := 501, kind := .row, holder := .reaction 1,
                 payload := .body (.row (.value 42)), slot := some (1, 1), src := some 303 }],
    standsOn := [302, 303],
    cause := some { act := (rowIn 500 (me 1) 0 101 1 42).id, place := some (.part 0), depth := 1 } }

-- Red: after A narrows D's right to no see, the reaction's write on D's
-- release into part 1 is not taken.
def k306Red : Bool := (lineOf xExfil).answer .v3 b0 xExfilAct != .judged T
#guard k306Red

-- Twin: without the narrowing it is taken.
def k306Twin : Bool := (lineOf (xExfil.eraseIdx 3)).answer .v3 b0 xExfilAct == .judged T
#guard k306Twin

/-! ## K307. Laws 25, 26, 29, 59

Law 25: a narrowing "only narrows"; law 59: an act that names none where it
needs one is refused. -/

/-- A narrows 301 (D's full right on part 5) to the one exact act `xActA`. -/
def xNarrowToA : Act :=
  xNarrow 380 (me 1) 301 (.person 4) ⟨Covers.exact 5 (contentOf xActA).digest, true, true, false⟩ [101]

-- Red (a): after it, D's other row on 301 is not taken.
def k307Red : Bool := (verdicts .v3 b0 lane3 [g1, xNarrowToA, xActB]).getLast? != some T
#guard k307Red

-- Twin (a): the one act is taken.
def k307Twin : Bool := verdicts .v3 b0 lane3 [g1, xNarrowToA, xActA] == [T, T, T]
#guard k307Twin

def x307Write (on : List Id) : Act :=
  { id := .picked (.agent 1) 0 9, sender := { who := .agent 1, verifier := 7 }, place := .part 0,
    starts := [{ id := 990, kind := .row, holder := .agent 1,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some 777 }],
    standsOn := on }

-- Red (b): in a draft lane, a write that names nothing is not taken.
def k307bRed : Bool := judge .v3 x305Base x305S (x307Write []) != .taken
#guard k307bRed

-- Twin (b): naming its standing 777, it is.
def k307bTwin : Bool := judge .v3 x305Base x305S (x307Write [777]) == .taken
#guard k307bTwin

/-! ## K308 (LawsDefs). Laws 22, 56; Q14

Law 56 (Q14): the owners' leave for a new first key is by T, by default. -/

def xKey (p id : Nat) : Act :=
  { id := own (me p) (Id.ofNat id), sender := me p, place := .person p,
    starts := [{ id := Id.ofNat id, kind := .key, holder := .person p, payload := .body (.num 44) }] }

/-- The owners' leave for B (person 2) to add a new first key, on the voices
`v` (from fable's read, `R4/core-read-fable.md`). -/
def rLeave (v : List Id) : Act :=
  { id := own (me 1) 670, sender := me 1 7 (some 11), place := .person 2,
    starts := [{ id := 670, kind := .keyLeave, holder := .person 2, payload := .body .none }],
    standsOn := v }

/-- B ends her one key, signed by it. -/
def rDrop : Act := { dropKey with sender := me 2 7 (some 12) }

/-- A's and C's voices for an act of the base, then the act on them. -/
def rAc (act : List Id → Act) : List Act :=
  [voice 681 1 101 (act []) (some 100) (some 11),
   voice 683 3 103 (act []) (some 100) (some 13), act [681, 683]]

-- Red: the owners' leave for a new first key takes T. Changed after the read
-- (the runner's answer, Q14): both readers hold that law 56 with PASS-3 P15
-- gives D her first key ever by signing in, so the guard as first written
-- (`takesT aBase3 (xKey 4 690)`) asked T of her key and not of the owners'
-- leave.
def k308Red : Bool := takesT aBase3 (rLeave [])
#guard k308Red

-- Twin: D's first key ever takes no T and is taken; A's further key takes
-- none; B's new first key, on the leave, takes none.
def k308Twin : Bool :=
  !takesT aBase3 (xKey 4 690) && (runBase .v3 aBase3 [xKey 4 690]).1.verdicts == [T] &&
  !takesT aBase3 (xKey 1 691) &&
  !takesT (runBase .v3 aBase3 ([rDrop] ++ rAc rLeave)).1.state (addKey 655 2 22)
#guard k308Twin

/-! ## K309. Law 59

Law 59: a row is never stood on, and standing is read "from those ids and
nowhere else". -/

def x309Row777 : Act :=
  { id := .picked (.agent 1) 0 2, sender := { who := .agent 1, verifier := 7 }, place := .part 0,
    starts := [{ id := 777, kind := .row, holder := .agent 1,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some 777 }],
    standsOn := [777] }
def x309On777 : Act :=
  { id := .picked (.agent 1) 0 3, sender := { who := .agent 1, verifier := 7 }, place := .part 0,
    starts := [{ id := 778, kind := .row, holder := .agent 1,
                 payload := .body (.row (.value 2)), slot := some (1, 2), src := some 777 }],
    standsOn := [777] }

-- Red (a): in a draft lane, once a row under the id 777 is started, an act
-- standing on 777 does not stand on that row: refused, or the row is never
-- started.
def k309Red : Bool :=
  (run .v3 x305Base x305S [x309Row777, x309On777]).verdicts != [T, T]
#guard k309Red

-- Twin (a): standing on the maker 777 alone, it is taken.
def k309Twin : Bool := judge .v3 x305Base x305S x309On777 == .taken
#guard k309Twin

def x309Timer (vs : List Id) : Act :=
  ownerAct 650 (me 1) 100 { seats := threeOwners, T := 2, timer := some 10 } vs
def x309Voices : State :=
  (run .v3 b0 lane3 [voice 831 1 101 (x309Timer []) (some 100), voice 832 2 102 (x309Timer []) (some 100)]).state
-- Red (b): moved after the read to the last section, "Left out of edition 3"
-- (ledger row L1).

-- Twin (b): without it, the owner act is taken.
def k309bTwin : Bool := judge .v3 b0 x309Voices (x309Timer [831, 832]) == .taken
#guard k309bTwin

/-! ## K311 (LawsDefs). Law 22

Law 22 with K259: a hand lent to her own agent is lawful, and a lent hand is
read as its hand. -/

def x311Lend : Act :=
  { id := own (me 4) 671, sender := me 4, place := .policy,
    starts := [{ id := 671, kind := .lent, holder := .agent 9, payload := .body (.piece .globalRule),
                 src := some 660, hangs := true }],
    standsOn := [660] }
def x311H : List Act := x293Hand ++ [agentIsHers 670 4 9, x311Lend]
def x311S : State := (runBase .v3 aBase3 x311H).1.state

-- Red: agent 9's global rule on D's lent hand stands on a hand and takes no T.
def k311Red : Bool :=
  standsOnHandOf x311S (setRule 672 (agent 9) [671]) .globalRule &&
  !takesT x311S (setRule 672 (agent 9) [671])
#guard k311Red

-- Twin: the history is taken; D on her own hand takes no T; standing on
-- nothing, the rule takes T.
def k311Twin : Bool :=
  allTaken (base3 x311H) &&
  !takesT x311S (setRule 672 (me 4) [660]) && takesT x311S (setRule 672 (me 4) [])
#guard k311Twin

/-! ## K312. Laws 32, 54

Law 32: the signature and its key ride beside the act and sign its digest;
law 54: the digest covers what she sent, without the door's stamps. -/

def x312Key99 : Act := { hereA with sender := { hereA.sender with key := some 99 } }

-- Red: A's "I am here" sent again signed with another key is the same act:
-- answered again, not "another thing".
def k312Red : Bool := (run .v3 [pol0] lane3s [hereA]).answer .v3 [pol0] x312Key99 != .used
#guard k312Red

-- Twin: sent again as it was, it is answered with its verdict; another thing
-- under its id gets the word.
def k312Twin : Bool :=
  (run .v3 [pol0] lane3s [hereA]).answer .v3 [pol0] hereA == .again T &&
  (run .v3 [pol0] lane3s [hereA]).answer .v3 [pol0] { hereA with starts := [] } == .used
#guard k312Twin

/-! ## K313. Laws 40, 43, 55, 60

Law 60: an agent is one person's agent. -/

/-- Edition 3: agent 9 is person 1's (its id made from her, law 60); the
guards on ids run under `Table.v5`, the table of the fifth pass. -/
def x9 : AgentId := ⟨1, 9⟩
def base5 (h : List Act) : List Verdict := (runBase .v5 aBase3 h).1.verdicts
def xTwoClaims : List Act := [agentIsHers 670 1 x9, agentIsHers 672 2 x9 (me 2) 2]

-- Red: the base's policy never holds two persons for agent 9.
def k313Red : Bool :=
  ((runBase .v5 aBase3 xTwoClaims).2.getLast?.map (fun p => (p.agents.filter (·.1 == x9)).length)).getD 0 ≤ 1
#guard k313Red

-- Twin: one person keeps two agents of hers.
def k313Twin : Bool :=
  base5 [agentIsHers 670 1 x9, agentIsHers 671 1 ⟨1, 10⟩] == [T, T] &&
  ((runBase .v5 aBase3 [agentIsHers 670 1 x9, agentIsHers 671 1 ⟨1, 10⟩]).2.getLast?.map (·.agents.length)) == some 2
#guard k313Twin

/-! ## ne32 (next-edition line 32, no row). Law 21; Q4 (b)

Law 21 (Q4 b): any taken act of hers on the fixed path stops her clock. A
state the machine starts from (its own first state, an empty history). -/

def x32Own : Item := { id := 1, kind := .ownership, holder := .person 1, payload := .body .none, place := .fixed }
def x32St : Item :=
  { id := 2, kind := .ownerState, holder := .system, payload := .body (.owners { seats := [⟨1, 1, 1⟩], T := 1 }),
    slot := some (0, 0), place := .fixed }
def x32Lane : Item := { id := 3, kind := .lane, holder := .system, payload := .body .none, place := .fixed }
def x32Lent : Item :=
  { id := 4, kind := .lent, holder := .agent 9, payload := .body .none, place := .fixed, src := some 1, hangs := true }
def x32Ch : Item := { id := 5, kind := .challenge, holder := .person 2, payload := .body (.person 1), place := .fixed }
def x32S : State := { started := [x32Own, x32St, x32Lane, x32Lent, x32Ch] }
def x32Base : BaseRecord := [{ ways := [0], signedIn := [1, 2] }]
/-- Owner 1, challenged by 2, ends on the fixed path her lend to her agent. -/
def x32End : Act :=
  { id := .picked (.person 1) 0 0, sender := { who := .person 1 }, place := .fixed, ends := [4], standsOn := [1] }
def x32Here : Act :=
  { id := .picked (.person 1) 0 1, sender := { who := .person 1 }, place := .fixed,
    starts := [{ id := 6, kind := .here, holder := .person 1, payload := .body .none }], standsOn := [1] }
def x32Out (h : List Act) : Bool :=
  let l := run .v3 x32Base x32S h
  timedOut .v3 l.state.started l.state.sent (some 0) {} 1

-- Red: her taken ending of the lend stops her clock.
def ne32Red : Bool := verdicts .v3 x32Base x32S [x32End] == [T] && !x32Out [x32End]
#guard ne32Red

-- Twin: with nothing of hers her time runs out; her "I am here" stops it.
def ne32Twin : Bool := x32Out [] && verdicts .v3 x32Base x32S [x32Here] == [T] && !x32Out [x32Here]
#guard ne32Twin

/-! ## Fifth pass, law 60

"An agent's id is one 16-byte hash of its person and a value she picks"; a
record under an id not made from its sender is refused. -/

-- Red: a second person's record of agent 9 is refused.
def law60Red : Bool := endsRefused (base5 xTwoClaims)
#guard law60Red

-- Twin: two persons each record an agent of her own.
def law60Twin : Bool := base5 [agentIsHers 670 1 x9, agentIsHers 672 2 ⟨2, 10⟩ (me 2) 2] == [T, T]
#guard law60Twin

/-! ## Fifth pass, law 54

"Every started item's id is derived as an opaque 16-byte hash of (act-id,
index)": two items of two acts never share one, and the same act sent again
gives the same ids. -/

/-- B's row picks the item id 500, as A's `aRow` did. -/
def x54B : Act := rowIn 500 (me 2) 5 102 2 3

-- Red: both rows are taken, and no two items of the line share an id.
def stateOf5 (h : List Act) : State := (run .v5 b0 lane3 h).state
def law54Red : Bool :=
  verdicts .v5 b0 lane3 [aRow, x54B] == [T, T] &&
  ((stateOf5 [aRow, x54B]).started.map (·.id)).eraseDups.length ==
    ((stateOf5 [aRow, x54B]).started.map (·.id)).length
#guard law54Red

/- proposed shape:
def itemId (a : ActId) (i : Nat) : Id    -- the hash of an act's id and an index
-/
-- Red (fails by not compiling on edition 2): the item `aRow` starts has the
-- id made from its act's id and index 0; B's has another; `aRow` sent again
-- starts nothing new.
def law54bRed : Bool :=
  (stateOf5 [aRow]).started.any (·.id == itemId aRow.id 0) &&
  itemId aRow.id 0 != itemId x54B.id 0 &&
  stateOf5 [aRow, aRow] == stateOf5 [aRow]
#guard law54bRed

-- Twin: the same act sent again is answered and changes nothing; two acts that
-- pick two ids are taken.
def law54Twin : Bool :=
  (run .v5 b0 lane3 [aRow]).answer .v5 b0 aRow == .again T && stateOf5 [aRow, aRow] == stateOf5 [aRow] &&
  verdicts .v5 b0 lane3 [aRow, rowIn 600 (me 2) 5 102 2 3] == [T, T]
#guard law54Twin

/-! ## Fifth pass, law 59

"Refusals for 'not yours' and 'not found' read the same." -/

/-- A gives B write and see on part 5 (380): D may not see it. -/
def x59GiveB : Act := give 380 (me 1) 101 (.person 2) ⟨5, true, true, false⟩

-- Red: D's row on A's ownership, on B's right 380, and on 999 (not there):
-- one verdict, one word, not taken.
def law59Red : Bool :=
  xAfter .v3 b0 lane3 [x59GiveB] dRow == xAfter .v3 b0 lane3 [x59GiveB] (row 501 (me 4) 5 999 3) &&
  xAfter .v3 b0 lane3 [x59GiveB] (row 501 (me 4) 5 380 3) ==
    xAfter .v3 b0 lane3 [x59GiveB] (row 501 (me 4) 5 999 3) &&
  xAfter .v3 b0 lane3 [x59GiveB] dRow != .judged T
#guard law59Red

-- Twin: on her own right, her row is taken.
def law59Twin : Bool := verdicts .v3 b0 lane3 [x59GiveB, g1, row 501 (me 4) 5 301 3] == [T, T, T]
#guard law59Twin

/-! ## After the read (run 4, stage 1)

The breaks that the two readers of the mended core checked in Lean
(`R4/core-read-fable.md`, `R4/core-read-neon.md`), each with a guard and its
twin, keyed `read-<reader>-<n>` by the reader's own number. Fable's B1 and
neon's B1 are one break, and so are fable's B2 and neon's B11. A break left
open has its red guard in the last section. Fable's B4 and neon's B5 are
ledger row L1 and have no guard here; neon's B8c is held wrong (the mend
report says why); neon's B4b, the lemma that `.v5` takes only what `.v3`
takes, is dropped. -/

/-! ### read-fable-1, read-neon-1. Laws 2, 54, 55: a refused act sets no lane -/

/-- A stranger's row under an id of hers made for lane 9, on A's ownership. -/
def rJunk : Act :=
  { id := .picked (.person 66) 9 1, sender := me 66, place := .part 5,
    starts := [{ id := 900, kind := .row, holder := .person 66,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some 101 }],
    standsOn := [101] }

/-- An outsider's empty act under an id of hers made for lane 77. -/
def rOutsider : Act :=
  { id := .picked (.person 99) 77 1, sender := { who := .person 99, verifier := 0 },
    place := .part 5 }

def rARow9 : Act := { row 510 (me 1) 5 101 4 with id := .picked (.person 1) 9 510 }

-- Red: after a refused act, A's row and B's "I am here" are answered as
-- without it, and in a lane not yet made the maker's act is taken.
def readFable1Red : Bool :=
  (run .v3 b0 lane3 [rJunk]).answer .v3 b0 aRow == (run .v3 b0 lane3 []).answer .v3 b0 aRow &&
  (run .v3 b0 lane3 [rOutsider]).answer .v3 b0 (here 712 1 101) == .judged T &&
  (verdicts .v3 x305Base {} [rJunk, x305Make]).getLast? == some T
#guard readFable1Red

-- Twin: once the line has taken an act of lane 0, an id of lane 9 is refused
-- in the code's name.
def readFable1Twin : Bool :=
  verdicts .v3 b0 lane3 [aRow] == [T] && verdicts .v3 b0 lane3 [aRow, rARow9] == [T, R .code]
#guard readFable1Twin

/-! ### read-neon-10. Law 54: an act sent again is answered, a refused one too -/

-- Red: an act refused for its lane, sent again, is answered with its verdict
-- and not judged again.
def readNeon10Red : Bool :=
  (run .v3 b0 lane3 [x286r3, x286r7]).answer .v3 b0 x286r7 == .again (R .code) &&
  (run .v3 b0 lane3 [x286r3, x286r7, x286r7]).record.length == 2
#guard readNeon10Red

-- Twin: the act under the other lane is refused when it first comes; a
-- taken act sent again is answered.
def readNeon10Twin : Bool :=
  verdicts .v3 b0 lane3 [x286r3, x286r7] == [T, R .code] &&
  (run .v3 b0 lane3 [x286r3]).answer .v3 b0 x286r3 == .again T
#guard readNeon10Twin

/-! ### read-fable-2, read-neon-11. Laws 32, 56: an unsigned act starts one first key -/

def rBv (h : List Act) : List Verdict := (runBase .v3 aBase3 h).1.verdicts

def rTwoKeys (p a b : Nat) : Act :=
  { id := own (me p) (Id.ofNat a), sender := me p, place := .person p,
    starts := [{ id := Id.ofNat a, kind := .key, holder := .person p, payload := .body (.num 44) },
               { id := Id.ofNat b, kind := .key, holder := .person p, payload := .body (.num 45) }] }

-- Red: D, who holds no key, gets no two keys by one unsigned act; one leave
-- of the owners lets one key through, not two.
def readFable2Red : Bool :=
  rBv [rTwoKeys 4 650 651] != [T] &&
  (rBv ([rDrop] ++ rAc rLeave ++ [rTwoKeys 2 655 656])).getLast? != some T
#guard readFable2Red

-- Twin: her second key signed by her first is taken, unsigned it is not; B's
-- one key on the leave is taken.
def readFable2Twin : Bool :=
  rBv [addKey 650 4 44, addKey 651 4 45 (some 44)] == [T, T] &&
  rBv [addKey 650 4 44, addKey 651 4 45] == [T, R .backed] &&
  rBv ([rDrop] ++ rAc rLeave ++ [addKey 655 2 22]) == [T, T, T, T, T]
#guard readFable2Twin

/-! ### read-fable-3. Laws 55, 60: an agent makes a lane for the person the base keeps it for -/

def rMk4 : Act :=
  { id := own (me 1) 641, sender := me 1, place := .person 4,
    starts := [{ id := 641, kind := .maker, holder := .person 4, payload := .body .none }],
    standsOn := [101] }
def rLendM : Act :=
  { id := own (me 4) 672, sender := me 4, place := .person 4,
    starts := [{ id := 672, kind := .lent, holder := .agent 9, payload := .body .none,
                 src := some 641, hangs := true }],
    standsOn := [641] }
def rUnkeep : Act := endOf 673 (me 4) (.person 4) [670]
def rKept : Line × BaseRecord := runBase .v3 aBase3 [rMk4, agentIsHers 670 4 9, rLendM]
def rUnkept : Line × BaseRecord := runBase .v3 aBase3 [rMk4, agentIsHers 670 4 9, rLendM, rUnkeep]
def rMake9 (n : Nat) : Act :=
  { id := .picked (.agent 9) 0 1, sender := agent 9, place := .fixed, stamp := { base := n },
    starts := [{ id := 1, kind := .lane, holder := .system, payload := .body .none },
               { id := 2, kind := .ownership, holder := .person 4, payload := .body .none },
               { id := 3, kind := .ownerState, holder := .agent 9,
                 payload := .body (.owners { seats := [⟨2, 4, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }

-- Red: once person 4 has ended "agent 9 is hers", agent 9 makes no lane for
-- her.
def readFable3Red : Bool :=
  rUnkept.1.verdicts == [T, T, T, T] &&
  (rUnkept.2.getLast?.map (·.agents)) == some [] &&
  verdicts .v3 rUnkept.2 {} [rMake9 (rUnkept.2.length - 1)] != [T]
#guard readFable3Red

-- Twin: while the base keeps agent 9 as hers, it makes her lane.
def readFable3Twin : Bool := verdicts .v3 rKept.2 {} [rMake9 (rKept.2.length - 1)] == [T]
#guard readFable3Twin

/-! ### read-neon-2. Laws 7, 55, 57: a lend of a right to make lanes, or of a hand

Both are mended: (a) by the base point, (b) in the last round by where the
lend sits. -/

def rLendMakerPart5 : Act :=
  { id := own (me 4) 700, sender := me 4, place := .part 5,
    starts := [{ id := 700, kind := .lent, holder := .agent 9, payload := .body .none,
                 src := some 641, hangs := true }],
    standsOn := [641] }
def rRevokeMakerPart5 : Act := endOf 701 (me 4) (.part 5) [700] [641]
/-- Her lend in her record, where the right it lends sits (laws 56, 57). Neon's
history placed it on `.part 5`, which the last round refuses. -/
def rB2Kept : Line × BaseRecord :=
  runBase .v3 aBase3 [rMk4, agentIsHers 670 4 9, { rLendMakerPart5 with place := .person 4 },
    agentIsHers 675 1 10]
def rB2Run : Line × BaseRecord :=
  runBase .v3 aBase3 [rMk4, agentIsHers 670 4 9, rLendMakerPart5, agentIsHers 675 1 10,
    rRevokeMakerPart5]
def rAgentRow (n : Nat) : Act :=
  ({ id := own (agent 9) 501, sender := agent 9, place := .part 5,
     starts := [{ id := 501, kind := .row, holder := .agent 9,
                  payload := .body (.row (.value 1)), slot := some (1, 1), src := some 700 }],
     standsOn := [700] } : Act).atBasePoint n

-- Red (a): once her lend is ended, the base's newest point does not hold it,
-- and agent 9 does not both make a lane and write in it on that point.
def readNeon2aRed : Bool :=
  !(rB2Run.2.at rB2Run.2.length).makers.any (·.1 == 700) &&
  verdicts .v3 rB2Run.2 {}
    [(make 10 (agent 9) 4).atBasePoint rB2Run.2.length, rAgentRow rB2Run.2.length] != [T, T]
#guard readNeon2aRed

-- Twin (a): while it stands, the newest point holds it, and agent 9 makes the
-- lane and writes in it.
def readNeon2aTwin : Bool :=
  (rB2Kept.2.at rB2Kept.2.length).makers.any (·.1 == 700) &&
  verdicts .v3 rB2Kept.2 {}
    [(make 10 (agent 9) 4).atBasePoint rB2Kept.2.length, rAgentRow rB2Kept.2.length] == [T, T]
#guard readNeon2aTwin

def rB2bState : State := (runBase .v3 aBase3 (x293Hand ++ [agentIsHers 670 4 9])).1.state

-- Twin (b): D lends her hand to her agent in the base's policy.
def readNeon2bTwin : Bool := judge .v3 [policyOf rB2bState] rB2bState x311Lend == .taken
#guard readNeon2bTwin

-- Red (b): D's lend of her hand (which sits in the base's policy) does not
-- sit on part 5.
def readNeon2bRed : Bool :=
  judge .v3 [policyOf rB2bState] rB2bState { x311Lend with place := .part 5 } != .taken
#guard readNeon2bRed

/-! ### read-neon-3. Laws 53, 29 under `.v5`: a voice and an exact cover do not read the act's id -/

def rHandBy1 (vs : List Id) : Act :=
  { id := .picked (.person 1) 0 660, sender := me 1 7 (some 11), place := .policy,
    starts := [{ id := 660, kind := .hand, holder := .person 4,
                 payload := .body (.piece .globalRule) }],
    standsOn := vs }
def rHandBy2 (vs : List Id) : Act :=
  { rHandBy1 vs with id := .picked (.person 2) 0 660, sender := me 2 7 (some 12) }
def rHandV1 : Act := voice 681 1 101 (Table.v5.idsOf (rHandBy1 [])) (some 100) (some 11)
def rHandV2 : Act := voice 682 2 102 (Table.v5.idsOf (rHandBy1 [])) (some 100) (some 12)

def rUseExact (nonce : Nat) (v : Nat := 1) : Act :=
  let gId := itemId (own (me 1) 381) 0
  let r := rowIn 501 (me 4) 5 381 1 v
  { r with
    id := .picked (.person 4) 0 nonce,
    starts := r.starts.map (fun st => { st with src := some gId }),
    standsOn := [gId] }
def rGiveExact : Act :=
  { id := own (me 1) 381, sender := me 1, place := .part 5,
    starts := [{ id := 381, kind := .given, holder := .person 4,
                 payload := .body (.right
                   ⟨Covers.exact 5 (contentOf (Table.v5.idsOf (rUseExact 501))).digest,
                    false, true, false⟩),
                 src := some 101 }],
    standsOn := [101] }

-- Red: the voices given for A's hand act let it through sent by B; D's row
-- under the exact cover is taken under another id.
def readNeon3Red : Bool :=
  (runBase .v5 aBase3
    [rHandV1, rHandV2, rHandBy2 [itemId rHandV1.id 0, itemId rHandV2.id 0]]).1.verdicts ==
    [T, T, T] &&
  verdicts .v5 b0 lane3 [rGiveExact, rUseExact 999] == [T, T]
#guard readNeon3Red

-- Twin: sent by A it is taken; under the exact cover the one row is taken and
-- another row is not.
def readNeon3Twin : Bool :=
  (runBase .v5 aBase3
    [rHandV1, rHandV2, rHandBy1 [itemId rHandV1.id 0, itemId rHandV2.id 0]]).1.verdicts ==
    [T, T, T] &&
  verdicts .v5 b0 lane3 [rGiveExact, rUseExact 501] == [T, T] &&
  (verdicts .v5 b0 lane3 [rGiveExact, rUseExact 502 2]).getLast? != some T
#guard readNeon3Twin

/-! ### read-neon-4. Law 54 under `.v5`: the record holds the ids the state holds -/

def rLine5 : Line := run .v5 b0 lane3 [voice 811 1 101 (cl []) (some 100)]

-- Red: every voice the state started is one that a taken act of the record
-- starts, under the same id.
def readNeon4Red : Bool :=
  rLine5.state.started.all (fun v =>
    v.kind != .voice ||
      rLine5.record.any (fun j =>
        j.verdict == .taken && j.act.starts.any (fun st => st.kind == .voice && st.id == v.id)))
#guard readNeon4Red

-- Twin: the voice is taken under both tables, and sent again it is answered.
def readNeon4Twin : Bool :=
  rLine5.verdicts == [T] &&
  (run .v3 b0 lane3 [voice 811 1 101 (cl []) (some 100)]).verdicts == [T] &&
  rLine5.answer .v5 b0 (voice 811 1 101 (cl []) (some 100)) == .again T
#guard readNeon4Twin

/-! ### read-neon-6. Law 59: what a refusal says of an item she may not name -/

def rProbeRule (target : Id) : Act :=
  { id := own (me 4) 901, sender := me 4, place := .part 5,
    starts := [{ id := 901, kind := .rule, holder := .person 4,
                 payload := .body (.rule (.valueAtMost 1)), slot := some (0, 0),
                 replaces := some target }] }
def rHandBase : Line × BaseRecord := runBase .v3 aBase3 x293Hand
def rEndHand (target : Id) (p : Nat) : Act :=
  { id := own (me p) 702, sender := me p, place := .policy, ends := [target] }
def rVoiceA : Act := voice 811 1 101 (cl []) (some 100)
def rRowOnVoice (on : List Id) : Act := { rowIn 575 (me 4) 5 301 2 1 with standsOn := on }

-- Red (a): a rule she may not see, named as the one she replaces, is answered
-- as one that is not there.
def readNeon6aRed : Bool :=
  xAfter .v3 b0 lane3 [x252Rule] (rProbeRule 344) == xAfter .v3 b0 lane3 [x252Rule] (rProbeRule 999)
#guard readNeon6aRed

-- Red (b): an outsider who ends D's hand is answered as for an id not there.
def readNeon6bRed : Bool :=
  rHandBase.1.answer .v3 rHandBase.2 (rEndHand 660 5) ==
    rHandBase.1.answer .v3 rHandBase.2 (rEndHand 999 5)
#guard readNeon6bRed

-- Red (c): D's row that names A's voice, which it does not count, is refused,
-- in the words of an id that is not there.
def readNeon6cRed : Bool :=
  (verdicts .v3 b0 lane3 [g1, rVoiceA, rRowOnVoice [301, 811]]).getLast? != some T &&
  xAfter .v3 b0 lane3 [g1, rVoiceA] (rRowOnVoice [811]) ==
    xAfter .v3 b0 lane3 [g1, rVoiceA] (rRowOnVoice [999])
#guard readNeon6cRed

-- Twin: the outsider's refusal for the rule is not taken; D ends her own
-- hand; D's row on her right alone is taken.
def readNeon6Twin : Bool :=
  xAfter .v3 b0 lane3 [x252Rule] (rProbeRule 344) != .judged T &&
  rHandBase.1.answer .v3 rHandBase.2 (rEndHand 660 4) == .judged T &&
  verdicts .v3 b0 lane3 [g1, rVoiceA, rRowOnVoice [301]] == [T, T, T]
#guard readNeon6Twin

/-! ### read-neon-7. Laws 26, 35, 45: a release as it is narrowed, read whole -/

def rGiveD0 : Act :=
  { id := own (me 1) 301, sender := me 1, place := .part 0,
    starts := [{ id := 301, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨0, true, true, true⟩), src := some 101 }],
    standsOn := [101] }
def rRel (c : Covers) : Act :=
  { id := own (me 4) 302, sender := me 4, place := .part 0,
    starts := [{ id := 302, kind := .release, holder := .reaction 1,
                 payload := .body (.right ⟨c, true, false, false⟩), src := some 301, hangs := true }],
    standsOn := [301] }
def rLendR1 : Act :=
  { id := own (me 1) 303, sender := me 1, place := .part 1,
    starts := [{ id := 303, kind := .lent, holder := .reaction 1,
                 payload := .body (.right ⟨1, false, true, false⟩), src := some 101, hangs := true }],
    standsOn := [101] }
def rNarrowRel : Act := xNarrow 305 (me 1) 302 (.reaction 1) ⟨0, false, false, false⟩ [101]
def rExfilAct : Act :=
  { id := .caused (.reaction 1) (rowIn 500 (me 1) 0 101 1 42).id,
    sender := { who := .reaction 1, verifier := 0 }, place := .part 1,
    starts := [{ id := 501, kind := .row, holder := .reaction 1,
                 payload := .body (.row (.value 42)), slot := some (1, 1), src := some 303 }],
    standsOn := [302, 303],
    cause := some { act := (rowIn 500 (me 1) 0 101 1 42).id, place := some (.part 0), depth := 1 } }

-- Red: a release narrowed to nothing releases nothing; a release that covers
-- one exact act does not release the part.
def readNeon7Red : Bool :=
  (lineOf [rGiveD0, rRel 0, rLendR1, rNarrowRel, rowIn 500 (me 1) 0 101 1 42]).answer
    .v3 b0 rExfilAct != .judged T &&
  (lineOf [rGiveD0, rRel (Covers.exact 0 (contentOf aRow).digest), rLendR1,
    rowIn 500 (me 1) 0 101 1 42]).answer .v3 b0 rExfilAct != .judged T
#guard readNeon7Red

-- Twin: the release of the whole part, not narrowed, lets the write through.
def readNeon7Twin : Bool :=
  (lineOf [rGiveD0, rRel 0, rLendR1, rowIn 500 (me 1) 0 101 1 42]).answer
    .v3 b0 rExfilAct == .judged T
#guard readNeon7Twin

/-! ### read-neon-8. Law 21: what stops her clock -/

def rB8Lane (stops : List FixedAct) : State :=
  { started := threeOwners.map Item.ownership ++
      [{ id := 100, kind := .ownerState, holder := .system,
         payload := .body (.owners { seats := threeOwners, T := 2, timer := some 10, stops := stops }),
         slot := some (0, 0), place := .fixed },
       { id := 200, kind := .lane, holder := .system, payload := .body .none, place := .fixed }] }
def rNoChallenge : List FixedAct := [.here, .voice, .ownerAct, .close, .takeBack, .other]
def rB8Line (stops : List FixedAct) : Line :=
  run .v3 b0 (rB8Lane stops) [challenge 360 1 101 2, challenge 361 2 102 3]
def rBegun (answered : Bool) : State :=
  { started := threeOwners.map Item.ownership ++
      [{ id := 100, kind := .ownerState, holder := .system,
         payload := .body (.owners { seats := threeOwners, T := 2, timer := some 10 }),
         slot := some (0, 0), place := .fixed },
       { id := 200, kind := .lane, holder := .system, payload := .body .none, place := .fixed },
       { id := 360, kind := .challenge, holder := .person 1, payload := .body (.person 2),
         place := .fixed }] ++
      (if answered then
        [{ id := 712, kind := .here, holder := .person 2, payload := .body .none, place := .fixed }]
       else []) }

-- Red (a): where the setting leaves challenges out of what stops her clock,
-- B's challenge does not stop hers.
def readNeon8aRed : Bool :=
  timedOut .v3 (rB8Line rNoChallenge).state.started (rB8Line rNoChallenge).state.sent (some 10)
    { time := 20 } 2
#guard readNeon8aRed

-- Red (b): in a begun state that holds B's "I am here" after the challenge,
-- her time has not run out.
def readNeon8bRed : Bool :=
  (rBegun true).wellBegun && !timedOut .v3 (rBegun true).started [] (some 10) { time := 20 } 2
#guard readNeon8bRed

-- Twin: both challenges are taken; under the default setting B's challenge
-- stops her clock; with no answer her time runs out.
def readNeon8Twin : Bool :=
  (rB8Line rNoChallenge).verdicts == [T, T] &&
  !timedOut .v3 (rB8Line FixedAct.all).state.started (rB8Line FixedAct.all).state.sent (some 10)
    { time := 20 } 2 &&
  (rBegun false).wellBegun && timedOut .v3 (rBegun false).started [] (some 10) { time := 20 } 2
#guard readNeon8Twin

/-! ### read-neon-9. Law 3: two policies the same for an agent's act -/

-- Red: policies that differ in whose agent agent 9 is, or in an agent's
-- right to make lanes, are not the same for agent 9's act or agent 1's.
-- (Edition 4, D15: `Policy.sameFor` takes the state and the act, not the
-- persons; agent 1's write is read in a lane not yet made, where law 55 lets a
-- verdict read its lend in the base.)
def readNeon9Red : Bool :=
  !decide (Policy.sameFor x255St x255Run { ways := [7], cap := some 1 }
    { ways := [7], cap := some 1, agents := [(9, 4)] }) &&
  !decide (Policy.sameFor {} (x307Write [777])
    { ways := [7], signedIn := [1], makers := [(777, .agent 1, 1)] }
    { ways := [7], signedIn := [1], makers := [] })
#guard readNeon9Red

-- Twin: policies that differ only in another person's key are the same for
-- D's row.
def readNeon9Twin : Bool :=
  decide (Policy.sameFor x255St x255D { ways := [7], cap := some 1, keys := [(5, 1)] }
    { ways := [7], cap := some 1 })
#guard readNeon9Twin

/-! ### read-neon-12. Law 20: what a closed lane takes -/

def rVoiceEndMissing : Act := voice 371 1 101 (endOf 372 (me 1) .fixed [999]) (some 100)
def rVoiceEmpty : Act :=
  voice 373 1 101 { id := own (me 1) 374, sender := me 1, place := .fixed } (some 100)

-- Red: a closed lane takes no narrowing, and no voice for an end of an id
-- that is not there or for an act that does nothing.
-- Edition 4 (D4), law 20 at its sixth pass: a closed lane takes "the ending or
-- the narrowing of a permission" and any voice.
def readNeon12Red : Bool :=
  judge .v3 b0 (stateOf ([g1] ++ x293Closed)) x293Nar == .taken &&
  judge .v3 b0 (stateOf x293Closed) rVoiceEndMissing == .taken &&
  judge .v3 b0 (stateOf x293Closed) rVoiceEmpty == .taken
#guard readNeon12Red

-- Twin: in the open lane the narrowing is taken; the closed lane takes a
-- voice for an end that only takes away (k293cTwin's).
def readNeon12Twin : Bool :=
  judge .v3 b0 (stateOf [g1]) x293Nar == .taken &&
  judge .v3 b0 (stateOf ([g1] ++ x293Closed))
    (voice 376 1 101 (endOf 377 (me 1) (.part 5) [301]) (some 100)) == .taken
#guard readNeon12Twin

/-! ### read-neon-13. Law 57: a narrowing sits on the part of what it narrows -/

def rCrossNarrow (pl : Nat) : Act :=
  { id := own (me 1) 385, sender := me 1, place := .part pl,
    starts := [{ id := 385, kind := .narrowing, holder := .person 4,
                 payload := .body (.right ⟨5, false, false, false⟩), src := some 301 }],
    standsOn := [101] }

-- Red: placed on part 6, A's narrowing of D's right on part 5 is refused.
def readNeon13Red : Bool := (verdicts .v3 b0 lane3 [g1, rCrossNarrow 6]).getLast? != some T
#guard readNeon13Red

-- Twin: placed on part 5, it is taken.
def readNeon13Twin : Bool := verdicts .v3 b0 lane3 [g1, rCrossNarrow 5] == [T, T]
#guard readNeon13Twin

/-! ### read-neon-14. Law 55: a right to make lanes is one at its root -/

/-- A body-less lend of A's ownership of the base to agent 9 (put in by hand:
the gate lends a body-less lend only from a right to make lanes). -/
def rOwnLendBase : State :=
  { aBase3 with started := aBase3.started ++
      [{ id := 400, kind := .lent, holder := .agent 9, payload := .body .none,
         place := .fixed, src := some 101, hangs := true }] }

-- Red (a state not reached): it is no right to make lanes.
def readNeon14Red : Bool := !(policyOf rOwnLendBase).makers.any (·.1 == 400)
#guard readNeon14Red

-- Twin: D's lend of her right to make lanes to her agent is one.
def readNeon14Twin : Bool := (policyOf rKept.1.state).makers.any (·.1 == 672)
#guard readNeon14Twin

/-! ### read-neon-15. Laws 52, 56: ending the owners' leave takes T, as the table says -/

/-- A leave for D (put in by hand). -/
def rWithLeave : State :=
  { aBase3 with started := aBase3.started ++
      [{ id := 695, kind := .keyLeave, holder := .person 4, payload := .body .none,
         place := .person 4 }] }
def rEndLeave : Act := endOf 696 (me 1 7 (some 11)) (.person 4) [695] []

-- Red (a state not reached): ending the leave takes T.
def readNeon15Red : Bool := takesT rWithLeave rEndLeave
#guard readNeon15Red

-- Twin: B ending her own key takes none.
def readNeon15Twin : Bool := !takesT aBase3 rDrop
#guard readNeon15Twin

/-! ## Left out of edition 3

The red guards of what edition 3 leaves out, each with the line of
`R4/next-edition.md` that holds it. Each is checked as `#guard !name`, so
that the file builds and the fault stays in sight; a guard whose shape the
core does not have is checked as a term that does not elaborate. When a later
edition closes one, its check here fails, and the guard goes back to its row
as `#guard name`. -/

/-! ### K270 (C22). next-edition.md: "the code holds no ceiling on the work of one turn"

proposed shape:
```
structure Code where
  …
  turnMax : Nat := 16    -- law 49's ceiling on one turn, a value of the code
```
Red, as written: `def k270Red : Bool := ({} : Code).turnMax > 0`. -/
#check_failure (({} : Code).turnMax > 0 : Bool)

/-! ### K271b (C21). next-edition.md: "bytes are not held against their digest"

proposed shape:
```
def bytesDigest : List Nat → Nat     -- in the core, the digest that names bytes;
                                     -- `World.run` keeps the bytes of an upload
                                     -- only when it is the row's digest
```
Red, as written: `def k271bRed : Bool := bytesDigest [1, 2, 3] == 77 || (world [1, 2, 3] [g1, up]).bytes == []`. -/
#check_failure (bytesDigest [1, 2, 3] == 77 || (world [1, 2, 3] [g1, up]).bytes == [] : Bool)

/-! ### K309b (row L1). next-edition.md: "`seatsAccount` refuses an owner act for a live
ownership of hers that it does not name" -/

/-- An ownership of A's that her act does not name (put in by hand: no
history seats a person twice under `.v3`). -/
def x309Own : Item :=
  { id := 698, kind := .ownership, holder := .person 1, payload := .body .none, place := .fixed,
    root := .person 2 }

-- Red (b): an unnamed ownership of hers does not change her owner act's
-- verdict (a state not reached).
def k309bRed : Bool :=
  judge .v3 b0 { x309Voices with started := x309Voices.started ++ [x309Own] } (x309Timer [831, 832]) ==
    judge .v3 b0 x309Voices (x309Timer [831, 832])
#guard !k309bRed

end Machine.Edition3Pairs

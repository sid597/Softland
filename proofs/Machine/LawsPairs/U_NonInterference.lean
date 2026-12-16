import Machine.LawsDefs
import Machine.Pairs
import Machine.LawsPairs.Fixtures
import Machine.Laws.U_NonInterference
import Machine.LawsPairs.T_NonEscalation

namespace Machine.LawsPairs

open Machine.Pairs

/-! ## Non-interference -/

/-- A gives D write on part 5 and no see, and sets a limit of 3 there. -/
def hDark : List Act := [dWrite, control 340 (me 1) 101 5 .limit (.num 3)]

/-- The same, and then A and B write into part 5, and C uploads bytes there:
writes that D may not see. -/
def hDark₂ : List Act :=
  hDark ++ [aRow, rowIn 502 (me 2) 5 102 2, upload 400 401 (me 3) 5 103]

/-- D's row into part 5, on her write. -/
def dBlind (c : Nat) : Act := rowIn (Id.ofNat (520 + c)) (me 4) 5 372 c

-- nonInterference: the two histories differ only in what others wrote into a
-- part that D may not see
#guard lane3.wellMade
#guard (lineOf hDark₂).verdicts == [T, T, T, T, T]
#guard Line.alikeFor 4 (lineOf hDark) (lineOf hDark₂)
#guard (stateOf hDark₂).started.length == (stateOf hDark).started.length + 4
-- she reads the same
#guard (lineOf hDark).seenBy 4 == (lineOf hDark₂).seenBy 4
#guard (lineOf hDark).rightsSeenBy (.person 4) == (lineOf hDark₂).rightsSeenBy (.person 4)
#guard (lineOf hDark).hersToLearn .v3 (.part 5) == (lineOf hDark₂).hersToLearn .v3 (.part 5)
-- and her own acts get the same answers: three rows are taken and the fourth
-- is refused by the limit, which counts her rows and not theirs
#guard (stateOf hDark).namesNothingHidden 4 (dBlind 1) &&
  (stateOf hDark₂).namesNothingHidden 4 (dBlind 1)
#guard [hDark, hDark₂].map (fun h =>
  (verdicts .v3 b0 lane3 (h ++ [dBlind 1, dBlind 2, dBlind 3, dBlind 4])).drop h.length) ==
  [[T, T, T, R .limit], [T, T, T, R .limit]]
-- a rule that reads the part refuses her in both, whatever the part holds
#guard [hDark, hDark₂].map (fun h =>
  (verdicts .v3 b0 lane3
    ([control 341 (me 1) 101 5 .rule (.rule (.rowsAtMost 9))] ++ h ++ [dBlind 1])).getLast?) ==
  [some (R .rule), some (R .rule)]
-- after her own rows the two lines are still alike
#guard Line.alikeFor 4 (lineOf (hDark ++ [dBlind 1, dBlind 2]))
  (lineOf (hDark₂ ++ [dBlind 1, dBlind 2]))

/-- The same as `hDark`, and then a row of A's that came through a door which
stamped base point 1. -/
def hDark₃ : List Act := hDark ++ [rowIn 500 (me 1) 5 101 1 3 { base := 1 }]

/-- A base that holds sign-in way 8 at point 0 and no more from point 1. -/
def bWay : BaseRecord := [pol0, { pol0 with ways := [7] }]

/-- D's row into part 5, through way 8 and a door that stamped point 0. -/
def dBlind8 : Act := rowIn 521 (me 4 8) 5 372 1

/-- A gives D write on part 6 as well. -/
def dWrite6 : Act := give 373 (me 1) 101 (.person 4) ⟨6, false, true, false⟩

-- the one thing let through: the part's clock. The two histories are alike for
-- D. A's row, which she may not see, moved the part to point 1. Her own row is
-- then judged at two points, and gets two answers.
#guard Line.alikeFor 4 (run .v3 bWay lane3 hDark) (run .v3 bWay lane3 hDark₃)
#guard judgingPoint .v3 (run .v3 bWay lane3 hDark).state dBlind8 == {} &&
  judgingPoint .v3 (run .v3 bWay lane3 hDark₃).state dBlind8 == { base := 1 }
#guard answerAfter .v3 bWay lane3 hDark dBlind8 == .judged T
#guard answerAfter .v3 bWay lane3 hDark₃ dBlind8 == .judged (R .backed)
-- stamped with point 1 she is judged at one point, and gets one answer
#guard [hDark, hDark₃].map (fun h =>
  answerAfter .v3 bWay lane3 h { dBlind8 with stamp := { base := 1 } }) ==
  [.judged (R .backed), .judged (R .backed)]
-- the clock of one part is not let through to another: after A's row moved
-- part 5 to point 1, D's row into part 6 is judged at point 0 in both
-- histories, and gets one answer
#guard Line.alikeFor 4 (run .v3 bWay lane3 (hDark ++ [dWrite6]))
  (run .v3 bWay lane3 (hDark₃ ++ [dWrite6]))
#guard [hDark ++ [dWrite6], hDark₃ ++ [dWrite6]].map (fun h =>
  answerAfter .v3 bWay lane3 h (rowIn 532 (me 4 8) 6 373 1)) == [.judged T, .judged T]

-- two histories that differ in what she may see, or in what judges her, are
-- not alike: a row in a part she sees; a limit; a row of her own
#guard !Line.alikeFor 4 (lineOf [g1]) (lineOf [g1, aRow])
#guard !Line.alikeFor 4 (lineOf [dWrite]) (lineOf hDark)
#guard !Line.alikeFor 4 (lineOf hDark) (lineOf (hDark ++ [dBlind 1]))
-- an owner sees every part: nothing is hidden from A
#guard !Line.alikeFor 1 (lineOf hDark) (lineOf hDark₂)

-- Not a statement: what the hypotheses on her act leave out. The ids of items
-- are plain numbers. D names the id of A's row, in a part she may not see, as
-- something she stands on, while she writes on part 6: taken where the row is
-- there, refused where it is not.
/-- D's row into part 6, which also stands on the id 500. -/
def probe : Act := { rowIn 530 (me 4) 6 373 1 with standsOn := [373, 500] }
#guard !(stateOf (hDark ++ [aRow, dWrite6])).namesNothingHidden 4 probe
#guard Line.alikeFor 4 (lineOf (hDark ++ [dWrite6])) (lineOf (hDark ++ [aRow, dWrite6]))
#guard verdicts .v3 b0 lane3 (hDark ++ [dWrite6, probe]) == [T, T, T, R .live]
-- (fourth pass, law 59: a row is never something an act stands on)
#guard verdicts .v3 b0 lane3 (hDark ++ [aRow, dWrite6, probe]) == [T, T, T, T, R .live]
-- Not a statement: a person's act that carries a cause is refused in two
-- names: Backed's where the cause is true to the record, the code's where it
-- is not. So it tells her whether the act she names was taken, and where.
/-- D's row into part 6, carrying a cause that names A's row. -/
def probeCause : Act :=
  { rowIn 531 (me 4) 6 373 1 with
    id := .caused (.person 4) aRow.id, cause := some ⟨aRow.id, some (.part 5), 1⟩ }
-- (fourth pass, laws 36, 42: now refused in one name, Backed's)
#guard verdicts .v3 b0 lane3 (hDark ++ [dWrite6, probeCause]) == [T, T, T, R .backed]
#guard (verdicts .v3 b0 lane3 (hDark₂ ++ [dWrite6, probeCause])).getLast? == some (R .backed)

-- a borrower's rows are hidden from her lender (laws 40, 43; Q12): A gives D
-- write and give on part 5 and no see, with a limit of 3; D lends write to E,
-- who writes there. The record counts E's row to E, so the two histories
-- differ only in what is hidden from D, though `Line.alikeFor` (which reads
-- the root of the right a row came from) says they do not. D's own rows are
-- counted to her alone, with her lend: two taken, then refused, in both.
/-- A gives D write and give on part 5, sets a limit of 3, and D lends write to E. -/
def hLend : List Act :=
  [give 374 (me 1) 101 (.person 4) ⟨5, false, true, true⟩,
   control 342 (me 1) 101 5 .limit (.num 3),
   lend 375 (me 4) 374 (.person 5) ⟨5, false, true, false⟩]
/-- The same, and E writes a row on D's lend. -/
def hLend₂ : List Act := hLend ++ [rowIn 540 (me 5) 5 375 2]
/-- D's row into part 5, on her own right. -/
def dLender (c : Nat) : Act := rowIn (Id.ofNat (550 + c)) (me 4) 5 374 c
#guard (lineOf hLend₂).verdicts == [T, T, T, T]
#guard Line.alikeFor 4 (lineOf hLend) (lineOf hLend₂)
#guard Line.alikeFor 4 (lineOf hLend) (lineOf hLend₂)  -- edition 3: laws 40, 43 (K268, C12), was !
#guard (lineOf hLend).seenBy 4 == (lineOf hLend₂).seenBy 4
#guard (lineOf hLend).rightsSeenBy (.person 4) == (lineOf hLend₂).rightsSeenBy (.person 4)
#guard [hLend, hLend₂].map (fun h =>
  (verdicts .v3 b0 lane3 (h ++ [dLender 1, dLender 2, dLender 3, dLender 4])).drop h.length) ==
  [[T, T, R .limit, R .limit], [T, T, R .limit, R .limit]]
-- E is held at E's own count, not D's: after D's two rows E writes again
#guard (verdicts .v3 b0 lane3 (hLend₂ ++ [dLender 1, dLender 3, rowIn 541 (me 5) 5 375 4])).getLast?
  == some T

-- her act with a cause (law 45): it names nothing hidden, and gets one answer,
-- Backed's refusal, in both histories
#guard (stateOf (hDark ++ [dWrite6])).namesNothingHidden 4 probeCause &&
  (stateOf (hDark₂ ++ [dWrite6])).namesNothingHidden 4 probeCause
#guard [hDark ++ [dWrite6], hDark₂ ++ [dWrite6]].map (fun h => answerAfter .v3 b0 lane3 h probeCause)
  == [.judged (R .backed), .judged (R .backed)]

-- nonInterference is false on the frozen core (laws 36, 39), and
-- nonInterferenceForNamesNotHidden is silent on these two acts, which name a
-- hidden id. B1: D's new row in part 6 under the id of A's hidden row 500.
/-- D's row into part 6, started under the id 500. -/
def clash : Act := rowIn 500 (me 4) 6 373 1
#guard Line.alikeFor 4 (lineOf (hDark ++ [dWrite6])) (lineOf (hDark ++ [aRow, dWrite6]))
#guard answerAfter .v3 b0 lane3 (hDark ++ [dWrite6]) clash == .judged T
#guard answerAfter .v3 b0 lane3 (hDark ++ [aRow, dWrite6]) clash == .judged (R .live)
#guard !(stateOf (hDark ++ [aRow, dWrite6])).namesNothingHidden 4 clash
-- B2: a blind `:replaces` of 500 in part 5 is refused in two names
/-- D's row into part 5, replacing 500. -/
def blindReplaces : Act := row 522 (me 4) 5 372 1 (some 500)
#guard Line.alikeFor 4 (lineOf hDark) (lineOf (hDark ++ [aRow]))
#guard answerAfter .v3 b0 lane3 hDark blindReplaces == .judged (R .live)
#guard answerAfter .v3 b0 lane3 (hDark ++ [aRow]) blindReplaces == .judged (R .live)  -- edition 3: laws 39, 59, was R .backed
#guard !(stateOf (hDark ++ [aRow])).namesNothingHidden 4 blindReplaces
-- nonInterferenceForNamesNotHidden's pairs are those of nonInterference above
-- (hDark/hDark₂, hLend/hLend₂, probeCause), whose acts name nothing hidden.

-- The law's hiding (`Line.differOnlyInHiddenUnder`), on which both statements
-- now stand: the earlier pairs are admitted under it too.
#guard Line.differOnlyInHiddenUnder [] 4 (lineOf hDark) (lineOf hDark₂)
#guard Line.differOnlyInHiddenUnder [] 4 (lineOf hLend) (lineOf hLend₂)
#guard Line.differOnlyInHiddenUnder [] 4 (lineOf (hDark ++ [dWrite6])) (lineOf (hDark ++ [aRow, dWrite6]))
#guard Line.differOnlyInHiddenUnder [] 4 (lineOf hDark) (lineOf (hDark ++ [aRow]))
#guard !Line.differOnlyInHiddenUnder [] 4 (lineOf hDark) (lineOf (hDark ++ [dBlind 1]))
#guard !Line.differOnlyInHiddenUnder [] 1 (lineOf hDark) (lineOf hDark₂)

-- neon's break 2 (check-neon-2, laws 43, 60): D, write and give on part 5 and
-- no see, lends write to agent 9, which the base keeps for nobody; a cap of 2.
-- Agent 9's row is someone else's agent's (law 60), so hidden from D, and the
-- two histories are alike for her by the laws. The core counts the row to D:
-- her own row is taken in one and refused `.limit` in the other, and she reads
-- agent 9's receipt. A counterexample to both statements on the frozen core.
def uCap2 : BaseRecord := [{ ways := [7], cap := some 2 }]
def uGive4 : Act := give 301 (me 1) 101 (.person 4) ⟨5, false, true, true⟩
def uLend9 : Act := lend 302 (me 4) 301 (.agent 9) ⟨5, false, true, false⟩
def uRunRow : Act := rowIn 501 (agent 9) 5 302 1 1
def uDRow : Act := rowIn 502 (me 4) 5 301 2 1
def uState : State := (run .v3 uCap2 lane3 [uGive4, uLend9]).state
#guard (run .v3 uCap2 lane3 [uGive4, uLend9, uRunRow]).verdicts == [T, T, T]
#guard Line.differOnlyInHiddenUnder (uCap2.flatMap (·.agents)) 4
  (run .v3 uCap2 uState []) (run .v3 uCap2 uState [uRunRow])
-- edition 3: laws 40, 43, 60 (C12, K255, K310): agent 9, kept for nobody, is
-- someone else's agent; its row is not D's count and D reads no receipt of it
-- (the three guards below held `!`, `R .limit` and `!=`)
#guard Line.alikeFor 4 (run .v3 uCap2 uState []) (run .v3 uCap2 uState [uRunRow])
#guard answerAfter .v3 uCap2 uState [] uDRow == .judged T
#guard answerAfter .v3 uCap2 uState [uRunRow] uDRow == .judged T
#guard (run .v3 uCap2 uState [uRunRow]).seenBy 4 == (run .v3 uCap2 uState []).seenBy 4
-- where the base keeps agent 9 as D's own, its row is hers and not hidden
#guard !Line.differOnlyInHiddenUnder [(9, 4)] 4
  (run .v3 uCap2 uState []) (run .v3 uCap2 uState [uRunRow])

-- arbiter-1 ruling 9 (laws 25, 28): A gives B write and see on part 5. D is
-- none of the four for it and holds nothing lent from it: hidden from her, so
-- the two histories are alike for her, and she reads and gets the same.
def uGiveB : Act := give 380 (me 1) 101 (.person 2) ⟨5, true, true, false⟩
#guard (stateOf (hDark ++ [uGiveB])).started.any (fun it =>
  it.id == 380 && (stateOf (hDark ++ [uGiveB])).rightHiddenUnder [] 4 it)
#guard Line.differOnlyInHiddenUnder [] 4 (lineOf hDark) (lineOf (hDark ++ [uGiveB]))
#guard !Line.alikeFor 4 (lineOf hDark) (lineOf (hDark ++ [uGiveB]))
#guard (lineOf hDark).seenBy 4 == (lineOf (hDark ++ [uGiveB])).seenBy 4
#guard (lineOf hDark).rightsSeenBy (.person 4) == (lineOf (hDark ++ [uGiveB])).rightsSeenBy (.person 4)
#guard [hDark, hDark ++ [uGiveB]].map (fun h => answerAfter .v3 b0 lane3 h (dBlind 1)) ==
  [.judged T, .judged T]
-- not hidden: her own right, the right she gave (B's, to E), and one above a
-- lend of hers: A gives B write and give, B lends write to D
#guard !(stateOf hLend).started.any (fun it =>
  (it.id == 374 || it.id == 375) && (stateOf hLend).rightHiddenUnder [] 4 it)
def uGiveBG : Act := give 381 (me 1) 101 (.person 2) ⟨5, false, true, true⟩
def uLendBD : Act := lend 382 (me 2) 381 (.person 4) ⟨5, false, true, false⟩
#guard (lineOf [uGiveBG, uLendBD]).verdicts == [T, T]
#guard !(stateOf [uGiveBG, uLendBD]).started.any (fun it =>
  it.id == 381 && (stateOf [uGiveBG, uLendBD]).rightHiddenUnder [] 4 it)
#guard (stateOf [uGiveBG, uLendBD]).started.any (fun it =>
  it.id == 381 && (stateOf [uGiveBG, uLendBD]).rightHiddenUnder [] 5 it)

end Machine.LawsPairs

/-! ## Run 4: pairs on reached lines (rule 4, K262, K260; fifth pass)

Run 3's local `differOnlyInHiddenFor` and `namesNothingHiddenFrom` folded
back into LawsDefs' `Line.alikeFor` and `State.namesNothingHidden` (K268);
the guards above read those. Below, every history starts where a deploy
leaves the machine (`tD`, `Deploy.ok`) and runs at lane 5, each act finding
its base point: each line is a `ReachedLane` under the base's record `bOf h`,
`ok h` the Bool half of `ReachedWhole`. Under `Table.v5`. Person 1 owns the
lane (seat `S`) and gives person 4 all of part 5 (`G`); in `hA` she also
writes a row into part 6, which person 4 may not see; `hB` lacks that row. -/

namespace Machine.LawsPairs.U4

open Machine Machine.Laws

def pers (n : Nat) : Sender := { who := .person n, verifier := 7 }
def tD : Deploy :=
  { seats := [⟨101, 1, 1⟩], T := 1, stateId := 100, ways := [(90, 7)],
    keys := [(91, 1, 11)], persons := [(94, 1), (97, 4), (98, 5)] }
def aid (s : Sender) (v : Nat) : ActId := .picked s.who 0 v
def mid (s : Sender) (v : Nat) (i : Nat := 0) : Id := ⟨aid s v, i⟩
def mk (s : Sender) (v owner : Nat) : Act :=
  let i := aid s v
  { id := i, sender := s, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .lane, holder := .person owner, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownership, holder := .person owner, payload := .body .none },
               { id := ⟨i, 2⟩, kind := .ownerState, holder := s.who,
                 payload := .body (.owners { seats := [⟨⟨i, 1⟩, owner, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }
def S : Id := mid (pers 1) 10 1
def give (s : Sender) (v : Nat) (src : Id) (to : Party) (r : Right) : Act :=
  { id := aid s v, sender := s, place := .part r.part,
    starts := [{ id := mid s v, kind := .given, holder := to, payload := .body (.right r),
                 src := some src }], standsOn := [src] }
def row (s : Sender) (v part : Nat) (src : Id) : Act :=
  { id := aid s v, sender := s, place := .part part,
    starts := [{ id := mid s v, kind := .row, holder := s.who, payload := .body (.row (.value 1)),
                 slot := some (1, 1), src := some src }], standsOn := [src] }
def endA (s : Sender) (v : Nat) (pl : Place) (ends standsOn : List Id) : Act :=
  { id := aid s v, sender := s, place := pl, ends := ends, standsOn := standsOn }
def wOf (h : List Act) : Whole := Whole.run Table.v5 (Whole.begin tD [5]) (h.map (.lane 5))
def ok (h : List Act) : Bool :=
  tD.ok && Whole.pointsExist Table.v5 (Whole.begin tD [5]) (h.map (.lane 5))
def lineOf (h : List Act) : Line := ((wOf h).lanes.line 5).getD ⟨{}, []⟩
def bOf (h : List Act) : BaseRecord := (wOf h).base.2
def G : Id := mid (pers 1) 20
def hB : List Act := [mk (pers 1) 10 1, give (pers 1) 20 S (.person 4) ⟨5, true, true, true⟩]
def hA : List Act := hB ++ [row (pers 1) 50 6 S]
/-- The owner's hidden row in part 6. -/
def R6 : Id := mid (pers 1) 50
def answers (a : Act) : Answer × Answer :=
  ((lineOf hA).answer Table.v5 (bOf hA) a, (lineOf hB).answer Table.v5 (bOf hB) a)

-- the hypotheses hold together on two reached lines: both reached, one base
-- record, alike for person 4 by the laws, the same `sent` (K260)
#guard ok hA && ok hB && bOf hA == bOf hB &&
  (lineOf hA).verdicts == [.taken, .taken, .taken] &&
  Line.differOnlyInHiddenUnder ((bOf hA).flatMap (·.agents)) 4 (lineOf hA) (lineOf hB) &&
  (lineOf hA).state.sent == (lineOf hB).state.sent
-- and not for the owner, nor where the row is in part 5, which person 4 sees
#guard !Line.differOnlyInHiddenUnder [] 1 (lineOf hA) (lineOf hB) &&
  !Line.differOnlyInHiddenUnder [] 4 (lineOf (hB ++ [row (pers 1) 50 5 S])) (lineOf hB)
-- she reads the same
#guard (lineOf hA).seenBy 4 == (lineOf hB).seenBy 4 &&
  (lineOf hA).rightsSeenBy (.person 4) == (lineOf hB).rightsSeenBy (.person 4)
-- her row in part 5 on G is taken in both; her row in part 6 is refused in both,
-- in one name
#guard answers (row (pers 4) 80 5 G) == (.judged .taken, .judged .taken)
#guard answers (row (pers 4) 81 6 G) == (.judged (.refused .backed), .judged (.refused .backed))
-- the fifth pass (laws 54, 59): her end of the owner's hidden row names a
-- hidden id; it gets the same refusal where the row is and where it is not
#guard !(lineOf hA).state.namesNothingHiddenUnder [] 4 (endA (pers 4) 82 (.part 6) [R6] [G])
#guard answers (endA (pers 4) 82 (.part 6) [R6] [G]) ==
  (.judged (.refused .live), .judged (.refused .live))

/-! Run 4, stage 3, the second mend: the breaker's `sentDiffers`. The owner's
hidden row in part 6 is written before a taken act of the fixed path (`fx`,
the owner's voice). `sent` differs in `before` alone; the mended hypothesis
(`Sent.butBefore`) admits the pair, so the statements now speak of it. -/
def fx : Act := Machine.LawsPairs.T4.vote (Machine.LawsPairs.T4.shut [Machine.LawsPairs.T4.V])
def hSB : List Act := hB ++ [fx]
def hSA : List Act := hB ++ [row (pers 1) 50 6 S, fx]

#guard ok hSA && ok hSB && bOf hSA == bOf hSB &&
  (lineOf hSA).verdicts.all (· == .taken) && (lineOf hSB).verdicts.all (· == .taken) &&
  Line.differOnlyInHiddenUnder ((bOf hSA).flatMap (·.agents)) 4 (lineOf hSA) (lineOf hSB) &&
  (lineOf hSA).state.sent != (lineOf hSB).state.sent &&
  Sent.butBefore (lineOf hSA).state.sent == Sent.butBefore (lineOf hSB).state.sent

/-! Run 4, stage 4, after neon (breaks 19, 20): a lender above who has ended
is none of law 28's four (C11; law 25). Person 1 gives person 2 all of part 5;
2 lends it to 4, 4 to 5, 5 lends see to 6; then person 1 ends 2's lend to 4.
`dlWith` holds 5's lend to 6, `dlWithout` does not. Person 4 is a lender above
that lend whose own lend has ended: it is hidden from her, the two lines
differ only in it, and she reads the same permissions. Before the end she is
a live lender above it: the lines are not alike for her, and her reads differ. -/
def dlLend (s : Sender) (v : Nat) (src : Id) (to : Party) (r : Right) : Act :=
  { id := aid s v, sender := s, place := .part r.part,
    starts := [{ id := mid s v, kind := .lent, holder := to, payload := .body (.right r),
                 src := some src, hangs := true }], standsOn := [src] }
def dlL24 : Id := mid (pers 2) 91
def dlL56 : Id := mid (pers 5) 93
def dlUpTo45 : List Act :=
  [mk (pers 1) 10 1, give (pers 1) 90 S (.person 2) ⟨5, true, true, true⟩,
   dlLend (pers 2) 91 (mid (pers 1) 90) (.person 4) ⟨5, true, true, true⟩,
   dlLend (pers 4) 92 dlL24 (.person 5) ⟨5, true, true, true⟩]
def dl56 : Act := dlLend (pers 5) 93 (mid (pers 4) 92) (.person 6) ⟨5, true, false, false⟩
def dlEnd : Act := endA (pers 1) 94 (.part 5) [dlL24] [S]
def dlWith : List Act := dlUpTo45 ++ [dl56, dlEnd]
def dlWithout : List Act := dlUpTo45 ++ [dlEnd]

#guard ok dlWith && ok dlWithout && bOf dlWith == bOf dlWithout &&
  (lineOf dlWith).verdicts.all (· == .taken) && (lineOf dlWithout).verdicts.all (· == .taken) &&
  ((lineOf dlWith).state.started.find? (·.id == dlL56)).any
    (fun it => (lineOf dlWith).state.rightHiddenUnder [] 4 it) &&
  Line.differOnlyInHiddenUnder ((bOf dlWith).flatMap (·.agents)) 4 (lineOf dlWith) (lineOf dlWithout) &&
  Sent.butBefore (lineOf dlWith).state.sent == Sent.butBefore (lineOf dlWithout).state.sent &&
  (lineOf dlWith).rightsSeenBy (.person 4) == (lineOf dlWithout).rightsSeenBy (.person 4)
#guard !Line.differOnlyInHiddenUnder [] 4 (lineOf (dlUpTo45 ++ [dl56])) (lineOf dlUpTo45) &&
  (lineOf (dlUpTo45 ++ [dl56])).rightsSeenBy (.person 4) != (lineOf dlUpTo45).rightsSeenBy (.person 4)

end Machine.LawsPairs.U4

/-! ## Run 5: the hiding reads law 24 (D6), on the core's fourth edition

`T6`'s lane 5, from the empty machine and the base's first acts. The owner
gives everyone see and give on part 5 (taken; a person who is not an owner is
refused, `T6`). That give is held by person 4 and not hidden from her, and the
core shows it to her. Two reached lines that differ by the owner's give to
person 5 on part 6 meet every hypothesis for person 4 and give her the same
reads. The last guard is the core's (`R5/next-edition.md`, mend E (pilot)):
person 4 gives person 9 from a give to everyone with no see; that give is
hidden from person 7 by law 28, and the lines differ only in it, but the
core's `Line.rightsSeenBy` shows it to her, so both statements are false on
the frozen core by its giver branch. -/

namespace Machine.LawsPairs.U5

open Machine Machine.Laws Machine.ReachedExamples Machine.LawsPairs.T6

def agentsOf (h : List Act) : List (AgentId × Nat) := (bOf h).flatMap (·.agents)

def hEv : List Act := hE true
def hE6 : List Act := hEv ++ [giveT 1 22 S (.person 5) ⟨6, true, false, false⟩]

-- the give to everyone is taken, not hidden from person 4, and shown to her
#guard ok hEv && vs hEv == [.taken, .taken] &&
  (T6.run hEv).state.started.any (fun it => it.id == eid &&
    !(T6.run hEv).state.rightHiddenUnder (agentsOf hEv) 4 it) &&
  ((T6.run hEv).rightsSeenBy (.person 4)).any (·.id == eid)
-- the give to person 5 is hidden from her
#guard (T6.run hE6).state.started.any (fun it => it.id == lmid 1 22 &&
    (T6.run hE6).state.rightHiddenUnder (agentsOf hE6) 4 it)
-- the hypotheses hold together, on two reached lines of lane 5 under one base
-- record, and the reads agree
#guard ok hE6 && ok hEv && bOf hE6 == bOf hEv && vs hE6 == [.taken, .taken, .taken] &&
  Line.differOnlyInHiddenUnder (agentsOf hEv) 4 (T6.run hE6) (T6.run hEv) &&
  Sent.butBefore (T6.run hE6).state.sent == Sent.butBefore (T6.run hEv).state.sent &&
  (T6.run hE6).seenBy 4 == (T6.run hEv).seenBy 4 &&
  (T6.run hE6).rightsSeenBy (.person 4) == (T6.run hEv).rightsSeenBy (.person 4)

-- the core's: the giver is the one the line keeps (law 28), not every person
-- who holds what everyone holds
def hG : List Act := h0 ++ [gE ⟨5, false, false, true⟩]
def hG9 : List Act := hG ++ [giveT 4 31 eid (.person 9) ⟨5, false, false, true⟩]
#guard ok hG9 && ok hG && bOf hG9 == bOf hG && vs hG9 == [.taken, .taken, .taken] &&
  Line.differOnlyInHiddenUnder (agentsOf hG) 7 (T6.run hG9) (T6.run hG) &&
  Sent.butBefore (T6.run hG9).state.sent == Sent.butBefore (T6.run hG).state.sent &&
  (T6.run hG9).seenBy 7 == (T6.run hG).seenBy 7 &&
  (T6.run hG9).rightsSeenBy (.person 7) != (T6.run hG).rightsSeenBy (.person 7)

end Machine.LawsPairs.U5

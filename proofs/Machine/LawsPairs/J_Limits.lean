import Machine.LawsDefs
import Machine.Pairs
import Machine.LawsPairs.Fixtures
import Machine.Laws.J_Limits

namespace Machine.LawsPairs

open Machine.Pairs

/-! ## J. Limits -/

-- anActOverTheCeilingIsRefused: one start and 15 ids stood on are 16, the
-- ceiling; with 16 stood on the act is refused in the code's name
#guard verdicts .v3 b0 lane3 [{ aRow with standsOn := List.replicate 15 101 }] == [T]
#guard verdicts .v3 b0 lane3 [{ aRow with standsOn := List.replicate 16 101 }] == [R .code]

-- aSettingAboveTheCapIsKept, the table: one owner starts a limit, at level 1
#guard decide ((Table.v3.entry .limit).startedBy = .oneOwner)
#guard decide ((Table.v3.entry .limit).level = .is 1)

-- aSettingAboveTheCapIsKept, taken: a limit of 9 under a cap of 1, and under
-- a cap of 0, is taken by one owner and kept as 9; the cap is what holds
#guard verdicts .v3 bCap lane3 [bigLimit] == [T]
#guard verdicts .v3 [{ pol0 with cap := some 0 }] lane3 [bigLimit] == [T]
#guard (run .v3 bCap lane3 [bigLimit]).state.limitOf (.part 5) == some 9
#guard (run .v3 [{ pol0 with cap := some 0 }] lane3 [bigLimit]).state.limitOf (.part 5) == some 9
#guard (viewOf .v3 (run .v3 bCap lane3 [bigLimit]).state g1).limit == some 9
#guard verdicts .v3 bCap lane3 [bigLimit, g1, g4] == [T, T, R .limit]
-- the hypotheses hold together: only limits started, the last one's number is
-- 9, taken; a second limit takes the place of the first
#guard bigLimit.starts.all (·.kind == .limit) &&
  bigLimit.starts.getLast?.map (·.payload) == some (.body (.num 9))
#guard (run .v3 bCap lane3 [limit2, control 342 (me 1) 101 5 .limit (.num 9)]).state.limitOf (.part 5)
  == some 9
-- refused: D, who holds no ownership, sets the same limit; nothing is kept
def dLimit : Act := control 341 (me 4) 101 5 .limit (.num 9)
#guard (verdicts .v3 bCap lane3 [dLimit]).all (· != T)
#guard (run .v3 bCap lane3 [dLimit]).state.limitOf (.part 5) == none

-- aSettingAboveTheCapIsKept, kept until replaced: after the limit of 9, a
-- row and an act that starts nothing in part 5, and a limit of 0 in part 6,
-- leave 9 in part 5; a later limit of 2 in part 5 replaces it
def idle5 : Act := { aRow with id := own (me 1) 345, starts := [] }
#guard (run .v3 bCap (step .v3 bCap lane3 bigLimit).1
  [aRow, idle5, control 343 (me 1) 101 6 .limit (.num 0)]).state.limitOf (.part 5) == some 9
#guard (run .v3 bCap (step .v3 bCap lane3 bigLimit).1
  [control 344 (me 1) 101 5 .limit (.num 2)]).state.limitOf (.part 5) == some 2
-- aSettingAboveTheCapIsKept, taken: the witness for a cap c and a number n
-- above it is owner 1's limit in part 5 of lane3
def limitN (n : Nat) : Act := control 340 (me 1) 101 5 .limit (.num n)
def capC (c : Nat) : BaseRecord := [{ pol0 with cap := some c }]
#guard [(0, 1), (1, 9), (5, 100), (99, 100)].all (fun (c, n) =>
  judge .v3 (capC c) lane3 (limitN n) == .taken &&
    (policyFor (capC c) lane3 (limitN n)).cap == some c)
-- ownsLive, by evaluation: owner 1 stands on her live ownership 101
#guard lane3.started.any (fun o => o.kind == .ownership && o.holder == .person 1 &&
  (limitN 9).standsOn.contains o.id && stands lane3.started lane3.ended o.id)

-- theCodeHoldsNoLifetimeTotal: with no limit and no cap, twenty rows of one
-- person into one part are all taken; with a limit of 2 the third is refused
#guard (verdicts .v3 b0 lane3 ((List.range 20).map (fun c => rowIn (Id.ofNat (500 + c)) (me 1) 5 101 c))).all
  (· == T)
#guard verdicts .v3 b0 lane3 (limit2 :: (List.range 3).map (fun c =>
  rowIn (Id.ofNat (500 + c)) (me 1) 5 101 c)) == [T, T, T, R .limit]
-- the lower of the two is in force: a limit of 2 under a cap of 9 refuses the
-- third row; a limit of 9 under a cap of 1 refuses the second
#guard verdicts .v3 [{ pol0 with cap := some 9 }] lane3 (limit2 :: (List.range 3).map (fun c =>
  rowIn (Id.ofNat (500 + c)) (me 1) 5 101 c)) == [T, T, T, R .limit]
#guard verdicts .v3 bCap lane3 (bigLimit :: (List.range 2).map (fun c =>
  rowIn (Id.ofNat (500 + c)) (me 1) 5 101 c)) == [T, T, R .limit]
-- the limit is the one that was set last in the act's own place: a limit of 0
-- on part 6 refuses nothing in part 5, and a second limit on part 5 takes the
-- place of the first
#guard verdicts .v3 b0 lane3 [control 340 (me 1) 101 6 .limit (.num 0), aRow] == [T, T]
#guard (stateOf [limit2]).limitOf (.part 5) == some 2 &&
  (stateOf [limit2]).limitOf (.part 6) == none
-- the code's refusal reads no view: an act over the ceiling is refused in the
-- code's name under an empty view and under one with a count of 1000 and a
-- limit of 0; a row under that view is refused by the limit, not the code
def overCeiling : Act := { aRow with standsOn := List.replicate 16 101 }
def fullView : View := { rows := none, rules := [], limit := some 0, count := 1000 }
def emptyView : View := { rows := none, rules := [], limit := none, count := 0 }
#guard refuser overCeiling emptyView .open pol0 3 Table.v3.code == some .code
#guard refuser overCeiling fullView .open pol0 3 Table.v3.code == some .code
#guard refuser aRow fullView .open pol0 3 Table.v3.code == some .limit
#guard refuser aRow emptyView .open pol0 3 Table.v3.code == none

-- theCodeHoldsNoLifetimeTotal, no total by the judge: the witness for n is
-- n rows of person 1 into part 5 of lane3 under b0; run for 0, 3 and 40
def rowsN (n : Nat) : List Act := (List.range n).map (fun c => rowIn (Id.ofNat (500 + c)) (me 1) 5 101 c)
#guard lane3.limitOf (.part 5) == none && b0.all (·.cap == none)
#guard [0, 3, 40].all (fun n => verdicts .v3 b0 lane3 (rowsN n) == List.replicate n T)
-- the number in force is passed by what was started in the part: with a
-- limit of 2, two rows in part 5 and the third refused
#guard ((stateOf (limit2 :: rowsN 2)).started.filter (·.place == .part 5)).length == 3

end Machine.LawsPairs

/-! ## J, run 4: histories the machine runs from a deploy (`Reached.lean`)

Each statement: a taken and a refused history at lane 5, from a `Deploy.ok`
deploy, each with `ok t h` (deploy ok and `pointsExist`, the Bool half of
`ReachedWhole`), under `Table.v5` and `Table.v3`. The guards above are run
3's, on hand-made states, kept as older guards. -/

namespace Machine.LawsPairs.J4

open Machine

def pers (n : Nat) : Sender := { who := .person n, verifier := 7 }
/-- Person 1 with her key 11: the base's acts are signed (law 32). -/
def keyed : Sender := { who := .person 1, verifier := 7, key := some 11 }

def jD : Deploy :=
  { seats := [⟨101, 1, 1⟩], T := 1, stateId := 100, ways := [(90, 7)],
    keys := [(91, 1, 11)], persons := [(94, 1), (97, 4)] }

def aid (s : Sender) (v : Nat) : ActId := .picked s.who 0 v
def mid (s : Sender) (v : Nat) (i : Nat := 0) : Id := ⟨aid s v, i⟩

/-- The making of lane 5, one ownership for `owner` (law 55). -/
def mk (s : Sender) (v owner : Nat) (base : Nat := 0) : Act :=
  let i := aid s v
  { id := i, sender := s, place := .fixed, stamp := { base := base },
    starts := [{ id := ⟨i, 0⟩, kind := .lane, holder := .person owner, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownership, holder := .person owner, payload := .body .none },
               { id := ⟨i, 2⟩, kind := .ownerState, holder := s.who,
                 payload := .body (.owners { seats := [⟨⟨i, 1⟩, owner, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }
/-- Person 1's ownership of lane 5. -/
def S : Id := mid (pers 1) 10 1

/-- A limit of `n` on a part, standing on `seat`. -/
def lim (v part n : Nat) (s : Sender := pers 1) (seat : Id := S) (base : Nat := 0) : Act :=
  { id := aid s v, sender := s, place := .part part, stamp := { base := base },
    starts := [{ id := mid s v, kind := .limit, holder := s.who, payload := .body (.num n),
                 slot := some (0, 0) }], standsOn := [seat] }
/-- A row into cell (1, `cell`) of a part, standing on `src`. -/
def jRow (v part cell : Nat) (s : Sender := pers 1) (src : Id := S) (base : Nat := 0) : Act :=
  { id := aid s v, sender := s, place := .part part, stamp := { base := base },
    starts := [{ id := mid s v, kind := .row, holder := s.who, payload := .body (.row (.value 1)),
                 slot := some (1, cell), src := some src }], standsOn := [src] }
def see : Right := ⟨5, true, false, false⟩
def jGive (v : Nat) : Act :=
  { id := aid (pers 1) v, sender := pers 1, place := .part 5,
    starts := [{ id := mid (pers 1) v, kind := .given, holder := .person 4,
                 payload := .body (.right see), src := some S }], standsOn := [S] }
def jEnd (v : Nat) (e : Id) : Act :=
  { id := aid (pers 1) v, sender := pers 1, place := .part 5, ends := [e], standsOn := [S] }

/-- The base's cap, set by T: a voice of owner 1, then the act (law 22). -/
def capK (v c : Nat) (on : List Id) : Act :=
  { id := aid keyed v, sender := keyed, place := .policy,
    starts := [{ id := mid keyed v, kind := .cap, holder := .person 1, payload := .body (.num c),
                 slot := some (0, 0) }], standsOn := on }
def vCap (v c : Nat) : Act :=
  { id := aid keyed v, sender := keyed, place := .fixed,
    starts := [{ id := mid keyed v, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (capK 7 c [])) (some 100), src := some 101,
                 hangs := true }],
    standsOn := [101] }
def setCap (c : Nat) : List Arrival := [.base (vCap 6 c), .base (capK 7 c [mid keyed 6])]

def W (t : Table) (h : List Arrival) : Whole := Whole.run t (Whole.begin jD [5]) h
def ok (t : Table) (h : List Arrival) : Bool := jD.ok && Whole.pointsExist t (Whole.begin jD [5]) h
def lineOf (t : Table) (h : List Arrival) : Line := ((W t h).lanes.line 5).getD ⟨{}, []⟩
def vs (t : Table) (h : List Arrival) : List Verdict := (lineOf t h).verdicts
def lane (h : List Act) : List Arrival := h.map (.lane 5)
def tables : List Table := [Table.v5, Table.v3]
def T := Verdict.taken

def h0 : List Act := [mk (pers 1) 10 1]
#guard jD.ok
#guard tables.all fun t => ok t (lane h0) && vs t (lane h0) == [T]

-- anActOverTheCeilingIsRefused: a row standing on 15 ids is 16 things, the
-- ceiling, and is taken; on 16 it is refused in the code's name
#guard tables.all fun t =>
  let h := lane (h0 ++ [{ jRow 40 5 0 with standsOn := List.replicate 15 S }])
  ok t h && vs t h == [T, T]
#guard tables.all fun t =>
  let h := lane (h0 ++ [{ jRow 40 5 0 with standsOn := List.replicate 16 S }])
  ok t h && vs t h == [T, .refused .code]

-- aSettingAboveTheCapIsKept: the base takes a cap of 1 by T; in lane 5,
-- whose part 5 holds a row, owner 1 sets 9 and is taken, and 9 is kept; the
-- cap is what holds: the second row is refused by the limit
def hCap : List Arrival :=
  setCap 1 ++ lane [mk (pers 1) 10 1 (base := 1), jRow 21 5 0 (base := 1),
    lim 20 5 9 (base := 1), jRow 22 5 1 (base := 1)]
#guard tables.all fun t =>
  ok t hCap && (W t hCap).base.1.verdicts == [T, T] &&
    (W t hCap).base.2.map (·.cap) == [none, some 1] &&
    vs t hCap == [T, T, T, .refused .limit] &&
    (lineOf t hCap).state.limitOf (.part 5) == some 9
-- the hypotheses of the fifth point hold together on the reached line before
-- the limit: a row in part 5, owner 1 stands on her live ownership, the cap 1
#guard tables.all fun t =>
  let l := lineOf t (setCap 1 ++ lane [mk (pers 1) 10 1 (base := 1), jRow 21 5 0 (base := 1)])
  let a := lim 20 5 9 (base := 1)
  l.state.started.any (fun r => r.kind == .row && r.place == .part 5) &&
    l.state.started.any (fun o => o.kind == .ownership && o.holder == .person 1 &&
      a.standsOn.contains o.id && stands l.state.started l.state.ended o.id) &&
    (policyFor (W t (setCap 1)).base.2 l.state a).cap == some 1 &&
    Line.answer t (W t (setCap 1)).base.2 l a == .judged T
-- refused: person 4, who holds no ownership, sets the same limit; nothing kept
#guard tables.all fun t =>
  let h := lane (h0 ++ [lim 20 5 9 (pers 4) (mid (pers 4) 3)])
  ok t h && vs t h == [T, .refused .live] && (lineOf t h).state.limitOf (.part 5) == none
-- the number is not read: 9 and 0 under the cap of 1 get the same verdict
#guard tables.all fun t =>
  let l := lineOf t (setCap 1 ++ lane [mk (pers 1) 10 1 (base := 1)])
  judge t (W t (setCap 1)).base.2 l.state (lim 20 5 9 (base := 1)) ==
    judge t (W t (setCap 1)).base.2 l.state (lim 20 5 0 (base := 1))
-- kept until replaced: a row and a limit on part 6 leave 9; a limit of 2 on
-- part 5 replaces it
#guard tables.all fun t =>
  let h := lane (h0 ++ [lim 20 5 9, jRow 21 5 0, lim 23 6 0])
  ok t h && vs t h == [T, T, T, T] && (lineOf t h).state.limitOf (.part 5) == some 9
#guard tables.all fun t =>
  let h := lane (h0 ++ [lim 20 5 9, lim 23 5 2])
  ok t h && (lineOf t h).state.limitOf (.part 5) == some 2

-- theCodeHoldsNoLifetimeTotal, the fixed lane: with no limit and no cap,
-- thirty rows of person 1 into part 5 are all taken
def rows (n : Nat) : List Act := (List.range n).map (fun c => jRow (100 + c) 5 c)
#guard tables.all fun t =>
  ok t (lane h0) && (lineOf t (lane h0)).state.limitOf (.part 5) == none &&
    (W t (lane h0)).base.2.all (·.cap == none)
#guard tables.all fun t =>
  [0, 3, 30].all fun n =>
    ok t (lane (h0 ++ rows n)) && vs t (lane (h0 ++ rows n)) == [T] ++ List.replicate n T
-- refused by the limit: with a limit of 2 the third row is refused, and what
-- stands in part 5 (the limit and two rows) passes 2 with the act's own start
#guard tables.all fun t =>
  let h := lane (h0 ++ [lim 20 5 2] ++ rows 3)
  let l := lineOf t (lane (h0 ++ [lim 20 5 2] ++ rows 2))
  ok t h && vs t h == [T, T, T, T, .refused .limit] &&
    decide (2 < (l.state.started.filter (fun it =>
      it.place == .part 5 && !l.state.ended.contains it.id)).length + 1)

-- What the core does that the first point refuses (a line in
-- `R4/next-edition.md`): with a limit of 2, two gives each ended, the third
-- give is refused by the limit, though only the limit stands in part 5. The
-- core counts what was started and ended since: a lifetime count.
def hLife : List Act :=
  h0 ++ [lim 20 5 2, jGive 30, jEnd 31 (mid (pers 1) 30), jGive 32, jEnd 33 (mid (pers 1) 32)]
#guard tables.all fun t =>
  let l := lineOf t (lane hLife)
  ok t (lane (hLife ++ [jGive 34])) &&
    -- edition 4 (D11), law 51: "The code holds no lifetime total for a lane":
    -- the third give is under the limit, as nothing counted stands
    vs t (lane (hLife ++ [jGive 34])) == [T, T, T, T, T, T, T] &&
    (l.state.started.filter (fun it =>
      it.place == .part 5 && !l.state.ended.contains it.id)).length == 1

-- Stage 3's remend. aSettingAboveTheCapIsKept, point 3, after the break
-- (`break-number.lean`): lane 5 with owners 1 and 4 (T = 2); owner 4's voice
-- agrees to owner 1's limit of 9. The limit of 9 that names it is taken and
-- the same act with 0 is refused `live`: the number is read through the voice,
-- and the point now leaves that act out (it names a voice). Without the
-- voice, 9 and 0 are both taken by one owner of two.
def sid : Id := mid (pers 1) 10 2
def O4 : Id := mid (pers 1) 51 0
def sid2 : Id := mid (pers 1) 51 1
def addOwner (on : List Id) : Act :=
  let i := aid (pers 1) 51
  { id := i, sender := pers 1, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .ownership, holder := .person 4, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨S, 1, 1⟩, ⟨⟨i, 0⟩, 4, 1⟩], T := 2 }),
                 slot := some (0, 0), replaces := some sid }],
    standsOn := on }
def vAdd : Act :=
  { id := aid (pers 1) 50, sender := pers 1, place := .fixed,
    starts := [{ id := mid (pers 1) 50, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (addOwner [])) (some sid), src := some S,
                 hangs := true }],
    standsOn := [S] }
def v4 (n : Nat) : Act :=
  { id := aid (pers 4) 60, sender := pers 4, place := .fixed,
    starts := [{ id := mid (pers 4) 60, kind := .voice, holder := .person 4,
                 payload := .names (contentOf (lim 20 5 n)) (some sid2), src := some O4,
                 hangs := true }],
    standsOn := [O4] }
def hTwoOwners : List Arrival :=
  lane [mk (pers 1) 10 1, vAdd, addOwner [sid, mid (pers 1) 50], v4 9]
def a9 : Act := { lim 20 5 9 with standsOn := [S, mid (pers 4) 60] }
def withNum (f : Nat → Nat) (a : Act) : Act :=
  { a with starts := a.starts.map (fun st =>
      match st.payload with
      | .body (.num m) => { st with payload := .body (.num (f m)) }
      | _ => st) }
def namesNoVoice (s : State) (a : Act) : Bool :=
  a.standsOn.all (fun i => s.started.all (fun it => it.id != i || it.kind != .voice))
#guard tables.all fun t =>
  let l := lineOf t hTwoOwners
  let b := (W t hTwoOwners).base.2
  ok t hTwoOwners && vs t hTwoOwners == [T, T, T, T] &&
    -- the breaker's act: the number is read through the voice, and the act is
    -- outside point 3 now
    judge t b l.state a9 == T && judge t b l.state (withNum (fun _ => 0) a9) == .refused .live &&
    !namesNoVoice l.state a9 &&
    -- the act without the voice is inside point 3, and 9 and 0 are judged alike
    namesNoVoice l.state (lim 20 5 9) &&
    judge t b l.state (lim 20 5 9) == T &&
    judge t b l.state (withNum (fun _ => 0) (lim 20 5 9)) == T

-- theCodeHoldsNoLifetimeTotal, point 3, after the break (`mutant-total.lean`):
-- at the fixed lane, gives each ended by her next act are all taken, three
-- rounds here; the breaker's mutant (every give past the `N`th refused in the
-- code's name, ended or not) refuses the third give with `N = 2`, so it no
-- longer meets point 3.
def giveEnd (n : Nat) : List Act :=
  (List.range n).flatMap (fun k => [jGive (200 + 2 * k), jEnd (201 + 2 * k) (mid (pers 1) (200 + 2 * k))])
def judgeM (N : Nat) (t : Table) (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  if N ≤ (s.started.filter (fun it => it.kind == .given)).length &&
      a.starts.any (fun st => st.kind == .given) then .refused .code
  else judge t base s a
#guard tables.all fun t =>
  [0, 1, 3].all fun n =>
    ok t (lane (h0 ++ giveEnd n)) && vs t (lane (h0 ++ giveEnd n)) == [T] ++ List.replicate (2 * n) T
#guard tables.all fun t =>
  let l := lineOf t (lane (h0 ++ giveEnd 2))
  judge t (W t (lane (h0 ++ giveEnd 2))).base.2 l.state (jGive 204) == T &&
    judgeM 2 t (W t (lane (h0 ++ giveEnd 2))).base.2 l.state (jGive 204) == .refused .code

-- Run 5. aRaisedCeilingChangesNoVerdictUnderTheOld (law 49, sixth pass): the
-- ceiling raised from 16 to 20. A history whose acts are all within 16 runs
-- the same under both, line for line: taken, a row of 16 things; refused,
-- person 4's limit (she holds no ownership), in the same name under both.
def hWithin : List Act :=
  h0 ++ [{ jRow 40 5 0 with standsOn := List.replicate 15 S }, lim 20 5 9 (pers 4) (mid (pers 4) 3)]
def within16 (h : List Act) : Bool :=
  h.all fun a => decide (a.starts.length + a.ends.length + a.standsOn.length ≤ 16)
-- the hypotheses hold together on a reached line: the old ceiling is 16, at
-- most 20, and every act of the history is within it
#guard tables.all fun t =>
  t.code.maxAct == 16 && decide (t.code.maxAct ≤ 20) && within16 hWithin &&
    ok t (lane hWithin) && ok (Machine.Laws.withCeiling t 20) (lane hWithin)
#guard tables.all fun t =>
  vs t (lane hWithin) == [T, T, .refused .live] &&
    vs (Machine.Laws.withCeiling t 20) (lane hWithin) == [T, T, .refused .live] &&
    lineOf (Machine.Laws.withCeiling t 20) (lane hWithin) == lineOf t (lane hWithin)
-- one judge, at the reached line before the row: the same verdict under both
#guard tables.all fun t =>
  let l := lineOf t (lane h0)
  let b := (W t (lane h0)).base.2
  let a := { jRow 40 5 0 with standsOn := List.replicate 15 S }
  judge (Machine.Laws.withCeiling t 20) b l.state a == judge t b l.state a &&
    judge t b l.state a == T
-- part 1 leaves it out: a row of 17 things, over the old ceiling, is refused
-- in the code's name under 16 and taken under 20 (a raise lets more through).
-- Part 2, said of any history since the second mend, holds it: the edition's
-- record reads [T, .refused .code] under 16 and [T, T] under 20.
#guard tables.all fun t =>
  let h := lane (h0 ++ [{ jRow 40 5 0 with standsOn := List.replicate 16 S }])
  vs t h == [T, .refused .code] && vs (Machine.Laws.withCeiling t 20) h == [T, T]
-- the breaker's history (stage 3, `break-raise.lean`), caught by part 2 since
-- the second mend: owner 1 alone sets a limit of 0 on part 5 standing 16 times
-- on her seat (17 things, refused in the code's name under 16), then writes a
-- row into part 5 (2 things, within 16). Read under 20 the limit is taken and
-- the row the edition took is refused for the limit. Part 2's hypothesis (the
-- ceiling raised, 16 ≤ 20) holds and its two folds differ, so the mended part
-- 2 is false on the frozen core: its prover proves `_false`.
def bigLim : Act := { lim 20 5 0 with standsOn := List.replicate 16 S }
def hRaise : List Act := h0 ++ [bigLim, jRow 21 5 0]
#guard tables.all fun t =>
  t.code.maxAct == 16 && ok t (lane hRaise) && ok (Machine.Laws.withCeiling t 20) (lane hRaise) &&
    vs t (lane hRaise) == [T, .refused .code, T] &&
    vs (Machine.Laws.withCeiling t 20) (lane hRaise) == [T, T, .refused .limit]
-- as part 2 says it: from the reached line after `h0`, its folds of the two
-- acts under 16 and under 20
#guard tables.all fun t =>
  let l := lineOf t (lane h0)
  let b := (W t (lane h0)).base.2
  decide (t.code.maxAct ≤ 20) &&
    [bigLim, jRow 21 5 0].foldl (Line.step (Machine.Laws.withCeiling t 20) b) l !=
      [bigLim, jRow 21 5 0].foldl (Line.step t b) l
-- why it is never lowered: the row of 16 things that 16 took, read under a
-- ceiling lowered to 15, is refused in the code's name
#guard tables.all fun t =>
  let h := lane (h0 ++ [{ jRow 40 5 0 with standsOn := List.replicate 15 S }])
  vs t h == [T, T] && vs (Machine.Laws.withCeiling t 15) h == [T, .refused .code]

end Machine.LawsPairs.J4

/-! After neon (break 15, checked in Lean). aSettingAboveTheCapIsKept, part 5:
person 1 makes lane 5, and with her voice adds person 4 as an owner (two
seats, T = 2); she writes a row on part 5, then sets part 5's limit alone,
standing on her seat and naming no voice. The core takes it. This is the
lane part 5 now asks for; neon's `judgeM_J` (T asked for a limit in a lane of
two owners or more) refused this act `.backed` in neon's checked run, so it
can no longer give part 5's witness. -/
namespace Machine.LawsPairs.JAfterNeon

open Machine Machine.Laws Machine.ReachedExamples

def s1G : Id := seatOf (pers 1) 10
def os1G : Id := ⟨.picked (.person 1) 0 10, 2⟩
def addOwner4 : Act :=
  let i : ActId := .picked (.person 1) 0 61
  { id := i, sender := pers 1, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .ownership, holder := .person 4, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨s1G, 1, 1⟩, ⟨⟨i, 0⟩, 4, 1⟩], T := 2 }),
                 slot := some (0, 0), replaces := some os1G }],
    standsOn := [os1G, ⟨.picked (.person 1) 0 60, 0⟩] }
def voteAddOwner4 : Act :=
  let i : ActId := .picked (.person 1) 0 60
  { id := i, sender := pers 1, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (Table.v5.idsOf addOwner4)) (some os1G),
                 src := some s1G, hangs := true }],
    standsOn := [s1G] }
def rowP5 : Act :=
  let i : ActId := .picked (.person 1) 0 63
  { id := i, sender := pers 1, place := .part 5,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1) none), slot := some (1, 1), src := some s1G }],
    standsOn := [s1G] }
def oneOwnerSetsLim : Act :=
  let i : ActId := .picked (.person 1) 0 62
  { id := i, sender := pers 1, place := .part 5,
    starts := [{ id := ⟨i, 0⟩, kind := .limit, holder := .person 1,
                 payload := .body (.num 5), slot := some (0, 0) }],
    standsOn := [s1G] }
def hTwoOwn : List Arrival :=
  [.lane 5 (mk (pers 1) 10 1), .lane 5 voteAddOwner4, .lane 5 addOwner4, .lane 5 rowP5]
def bTwoOwn : BaseRecord := (wOf Table.v5 hTwoOwn).base.2
def lTwoOwn : Line := laneOf Table.v5 hTwoOwn

#guard ok Table.v5 hTwoOwn && allTaken lTwoOwn
-- two seats, T = 2: one owner alone is not T
#guard (ownerState lTwoOwn.state.started).map (fun x => (x.2.seats.length, x.2.T)) == some (2, 2)
-- the part holds a row; the act names no voice and only sets a limit
#guard lTwoOwn.state.started.any (fun r => r.kind == .row && r.place == .part 5)
#guard oneOwnerSetsLim.standsOn.all (fun i =>
  lTwoOwn.state.started.all (fun it => it.id != i || it.kind != .voice))
-- the core takes it
#guard judge Table.v5 bTwoOwn lTwoOwn.state oneOwnerSetsLim == .taken

end Machine.LawsPairs.JAfterNeon

import Machine.LawsPairs.Fixtures

/-!
# The red guards of the core (run 3, stage 1a)

For each fault of the core in `run-3/faults.md` (the heading "Core", and the
rows of "Not said" that are the core's): a check by evaluation that says what
the law asks, and its twin. Nothing here is a proof.

- **The red guard** (`fNNNRed`) is true only if the core does what the law
  asks. On the core as it stood on 15 December 2026 it fails: by evaluation,
  or, where the law asks the core to hold a thing it has no place for, by not
  compiling. Such a guard is written against the smallest shape that would
  hold the thing, and the shape is in a comment marked `proposed shape`.
- **Its twin** (`fNNNTwin`) is the nearest history that the law lets through.
  It is true on that core and stays true after the mend, so a core that
  refuses everything does not pass the red guard's row.
- A row whose guard passes on that core is named `fNNNGuard`, and its comment
  says why the row is still held.

Persons, lanes and helpers are those of `Machine/Pairs.lean` and
`Machine/LawsPairs/Fixtures.lean`. The laws are quoted from `proofs/LAWS.md`
at its fourth pass.

This file is not in `Machine.lean`: the runner adds it at the freeze.
-/

namespace Machine.Edition2Pairs

open Machine.Pairs Machine.LawsPairs

/-! ## Helpers -/

/-- Which acts of a history were taken. -/
def shape (vs : List Verdict) (want : List Bool) : Bool := vs.map (· == T) == want

/-- Every act was taken, and there was one. -/
def allTaken (vs : List Verdict) : Bool := !vs.isEmpty && vs.all (· == T)

/-- Every act but the last was taken, and the last was refused, in whatever
name. -/
def endsRefused (vs : List Verdict) : Bool :=
  vs.dropLast.all (· == T) && vs.getLast?.any (· != T)

/-! ## F001. Law 45 (3, 15, 41)

"Stored code run by the core writes only into the part it read, and only
inside its lane. … a write into another lane goes as an intent that a worker
with a right there performs (law 15)." -/

-- Red: a stored reaction's act whose cause sits in another lane (`fromAfar`)
-- is refused, release or not. Today a release of the lane it lands in lets it
-- through.
def f001Red : Bool :=
  shape (verdicts .v3 b0 lane3 [install 330 7 5, relA, fromAfar]) [true, true, false]
#guard f001Red

-- Twin: inside its lane it writes into the part of its cause, and with a
-- release from that part into another part.
def f001Twin : Bool :=
  verdicts .v3 b0 lane3 (hReact ++ [fired]) == [T, T, T] &&
  verdicts .v3 b0 lane3
    (hTwoParts ++ [release 332 (me 1) 101 7 5, react 543 7 aRow 6 331 1 [332]]) ==
    [T, T, T, T, T]
#guard f001Twin

/-! ## F002. Laws 21, 26

Law 21: "Any one owner may challenge another." Law 26: "Every permission, an
ownership among them, has its own id … Ended is ended: giving again is a new
permission with a new id, and nothing lent from the old one comes back." A
challenge is against one ownership; a removed and re-seated owner is a new
ownership, and an old challenge does not reach it. -/

def f002osAC : OwnerState := { seats := [⟨101, 1, 1⟩, ⟨103, 3, 1⟩], T := 2, timer := some 10, signatures := false }
def f002osACB : OwnerState := { seats := [⟨101, 1, 1⟩, ⟨103, 3, 1⟩, ⟨105, 2, 1⟩], T := 2, timer := some 10, signatures := false }
def f002osA : OwnerState := { seats := [⟨101, 1, 1⟩], T := 1, timer := some 10, signatures := false }
/-- By T, B's ownership 102 is ended. -/
def f002Out (v : List Id) : Act := ownerAct 330 (me 1) 100 f002osAC v [] [102]
/-- By T, B is seated again: a new ownership, 105. -/
def f002In (v : List Id) : Act := ownerAct 331 (me 1) 330 f002osACB v [⟨105, 2, 1⟩]
/-- At time 20, A alone removes C and B by silence. -/
def f002Silent (v : List Id) : Act :=
  ownerAct 332 (me 1) 331 f002osA v [] [103, 105] { time := 20 }
/-- A challenges B at time 0; B is removed and seated again; A challenges C;
`again` is what happens next; then the removal by silence of both. -/
def f002H (again : List Act) : List Act :=
  [challenge 360 1 101 2,
   voice 811 1 101 (f002Out []) (some 100), voice 813 3 103 (f002Out []) (some 100),
   f002Out [811, 813],
   voice 821 1 101 (f002In []) (some 330), voice 823 3 103 (f002In []) (some 330),
   f002In [821, 823],
   challenge 361 1 101 3] ++ again ++
  [voice 831 1 101 (f002Silent []) (some 331), f002Silent [831]]

-- Red: the challenge 360 was against B's ownership 102. Her ownership 105 was
-- never challenged, so her time has not run out and the removal is refused.
-- Today a challenge names a person, and the removal is taken.
def f002Red : Bool := (verdicts .v3 b0 lane3t (f002H [])).length == 10 &&
  endsRefused (verdicts .v3 b0 lane3t (f002H []))
#guard f002Red

def f002osABCD : OwnerState := { seats := threeOwners ++ [⟨104, 4, 1⟩], T := 3, timer := some 10, signatures := false }
def f002osAD : OwnerState := { seats := [⟨101, 1, 1⟩, ⟨104, 4, 1⟩], T := 2, timer := some 10, signatures := false }
/-- By T, D is seated and T is raised to 3. B's ownership 102 stays. -/
def f002AddD (v : List Id) : Act := ownerAct 333 (me 1) 100 f002osABCD v [⟨104, 4, 1⟩]
/-- At time 20, A and D remove B and C by silence: two voices, where T is 3. -/
def f002SilentBC (v : List Id) : Act :=
  ownerAct 334 (me 1) 333 f002osAD v [] [102, 103] { time := 20 }
/-- A challenges B; the seats change around her; A challenges C; both are
removed by silence. -/
def f002Stays : List Act :=
  [challenge 360 1 101 2,
   voice 811 1 101 (f002AddD []) (some 100), voice 813 3 103 (f002AddD []) (some 100),
   f002AddD [811, 813],
   challenge 361 1 101 3,
   voice 841 1 101 (f002SilentBC []) (some 333), voice 844 4 104 (f002SilentBC []) (some 333),
   f002SilentBC [841, 844]]

-- Twin: with a challenge against her after she is seated again, it is taken.
-- And a challenge stands while her ownership stands: when the seats change
-- around her (D is seated), her clock runs on and she is removed by silence.
def f002Twin : Bool := (verdicts .v3 b0 lane3t (f002H [challenge 362 1 101 2])).length == 11 &&
  allTaken (verdicts .v3 b0 lane3t (f002H [challenge 362 1 101 2])) &&
  (verdicts .v3 b0 lane3t f002Stays).length == 8 && allTaken (verdicts .v3 b0 lane3t f002Stays)
#guard f002Twin

/-! ## F003. Law 53

"A voice is kept with the owner state it was given under … A dead voice is
kept, not refused: it counts for nothing, and as a taken act of hers it still
stops her clock (law 21)." -/

/-- An owner act that says the state again: owner state 100 is replaced by
110. -/
def f003Keep (v : List Id) : Act := ownerAct 110 (me 1) 100 { seats := threeOwners, T := 2, timer := some 10, signatures := false } v
def f003Close (v : List Id) : Act := close 351 (me 1) none v
/-- A challenges B; then owner state 100 is replaced. -/
def f003H : List Act :=
  [challenge 360 1 101 2,
   voice 811 1 101 (f003Keep []) (some 100), voice 813 3 103 (f003Keep []) (some 100),
   f003Keep [811, 813]]
/-- B's voice for a close, given under owner state 100, which is replaced
when the voice lands. -/
def f003Stale : Act := voice 822 2 102 (f003Close []) (some 100)

-- Red: the stale voice is kept (taken); it stops B's clock; it counts for
-- nothing, so with A's live voice the close does not reach T. Today the gate
-- refuses the stale voice, and her clock runs on.
def f003Red : Bool :=
  allTaken (verdicts .v3 b0 lane3t (f003H ++ [f003Stale])) &&
  !bIsOut (f003H ++ [f003Stale]) 20 &&
  endsRefused (verdicts .v3 b0 lane3t
    (f003H ++ [f003Stale, voice 831 1 101 (f003Close []) (some 110), f003Close [822, 831]]))
#guard f003Red

-- Twin: her voice under the current owner state counts and stops her clock;
-- with no act of hers her time runs out.
def f003Twin : Bool :=
  allTaken (verdicts .v3 b0 lane3t
    (f003H ++ [voice 822 2 102 (f003Close []) (some 110),
               voice 831 1 101 (f003Close []) (some 110), f003Close [822, 831]])) &&
  !bIsOut (f003H ++ [voice 822 2 102 (f003Close []) (some 110)]) 20 &&
  bIsOut f003H 20
#guard f003Twin

/-! ## F004. Laws 17, 32, 33, 55

Law 17: "The fixed path is these two acts, … the making of the lane (law 55)
…". Law 32: "A key signature … is required for every act on the fixed path …
in lanes that opt in". Law 33: "Keys belong to a person". -/

/-- A base in which agent 9 may make a lane for A, who holds key 11. -/
-- run 4, last round (laws 55, 60): the base also keeps agent 9 as A's, as a
-- base that reached this maker row does
def f004Base : BaseRecord := [{ pol0 with makers := [(0, .agent 9, 1)], agents := [(9, 1)] }]

-- Passes today. In run 2 it was a session's reading ("a making act is signed
-- when the lane is born with signatures on"); the fourth pass says it. The
-- guard holds the mend to it: unsigned it is refused, and an agent cannot
-- sign, even with A's key in its hand.
def f004Guard : Bool :=
  endsRefused (verdicts .v3 b0 {} [make 10 (me 1) 1 true]) &&
  endsRefused (verdicts .v3 f004Base {} [make 10 { agent 9 with key := some 11 } 1 true])
#guard f004Guard

-- Twin: A signs and makes such a lane; the agent makes one with signatures
-- off.
def f004Twin : Bool :=
  verdicts .v3 b0 {} [make 10 (me 1 7 (some 11)) 1 true] == [T] &&
  verdicts .v3 f004Base {} [make 10 (agent 9) 1] == [T]
#guard f004Twin

/-! ## F005. Laws 43, 44

Law 43: "One count applies to every party". Law 44: "no shared pool exists
that one party can drain for the others." The judge counts a thing to the
same root it holds the act against, and the record counts to that root. -/

def f005LendW : Act := lend 320 (me 1) 101 (.person 4) ⟨5, false, true, false⟩
def f005GiveW : Act := give 320 (me 1) 101 (.person 4) ⟨5, false, true, false⟩
/-- D's rows into four cells of part 5, standing on 320. -/
def f005Four : List Act := [1, 2, 3, 4].map (fun c => rowIn (Id.ofNat (500 + c)) (me 4) 5 320 c)

-- Red: with a limit of 2, D writes on a right that A lent her. Her third and
-- fourth rows are refused, and A's own row after them is taken. Today all four
-- are taken (they are counted to A, and D is held against her own count of 0)
-- and A's row is refused.
def f005Red : Bool :=
  verdicts .v3 b0 lane3 ([limit2, f005LendW] ++ f005Four ++ [rowIn 600 (me 1) 5 101 9]) ==
    [T, T, T, T, R .limit, R .limit, T] &&
  (run .v3 b0 lane3 ([limit2, f005LendW] ++ f005Four)).countedTo (.person 4) (.part 5) == 2
#guard f005Red

-- Twin: the same on a right that A gave her.
def f005Twin : Bool :=
  verdicts .v3 b0 lane3 ([limit2, f005GiveW] ++ f005Four ++ [rowIn 600 (me 1) 5 101 9]) ==
    [T, T, T, T, R .limit, R .limit, T] &&
  (run .v3 b0 lane3 ([limit2, f005GiveW] ++ f005Four)).countedTo (.person 4) (.part 5) == 2
#guard f005Twin

/-! ## F006. Law 23

"`:system` owns nothing and holds nothing; it is only the name the software
writes under, and it never writes a fact into a part." -/

def f006LendSys : Act := lend 320 (me 1) 101 .system ⟨5, false, true, false⟩
/-- A row sent under `:system`, standing on that lend. -/
def f006SysRow : Act :=
  { id := .picked .system 0 1, sender := { who := .system }, place := .part 5,
    starts := [{ id := 500, kind := .row, holder := .system, payload := .body (.row (.value 1)),
                 slot := some (1, 1), src := some 320 }],
    standsOn := [320] }

-- Red: a right lent to `:system` is not taken, and no row is written under
-- it. Today both are taken.
def f006Red : Bool :=
  shape (verdicts .v3 b0 lane3 [f006LendSys, f006SysRow]) [false, false] &&
  (stateOf [f006LendSys, f006SysRow]).started == lane3.started
#guard f006Red

-- Twin: the same lend to an agent, and the agent's row.
def f006Twin : Bool :=
  verdicts .v3 b0 lane3
    [lend 320 (me 1) 101 (.agent 9) ⟨5, false, true, false⟩, rowIn 500 (agent 9) 5 320 1] ==
    [T, T]
#guard f006Twin

/-! ## F007 and F013. Laws 19, 55

Law 19: "A lane limit applies only to ordinary writes into parts and to the
giving of permissions … Neither applies to anything else: the fixed path, … The
making of a lane is judged by the base's policy (law 55); nothing else on a
fixed path is." -/

def f007Cap0 : BaseRecord := [{ pol0 with cap := some 0 }]
/-- A's voice for the give `g1`. -/
def f007Voice : Act := voice 811 1 101 g1 (some 100)

-- Red (F007): with the base's cap at 0, a voice that names a give is taken:
-- it is an act of the fixed path. Today it is refused in a limit's name.
def f007Red : Bool := verdicts .v3 f007Cap0 lane3 [f007Voice] == [T]
#guard f007Red

-- Twin: the give itself is refused by the cap; a voice for a close is taken.
def f007Twin : Bool :=
  verdicts .v3 f007Cap0 lane3 [g1] == [R .limit] &&
  verdicts .v3 f007Cap0 lane3 [voice 812 1 101 (cl []) (some 100)] == [T] &&
  verdicts .v3 b0 lane3 [f007Voice] == [T]
#guard f007Twin

-- Red (F013): the verdict on an act of the fixed path that makes no lane is
-- the same whatever the base's cap says. Today it differs.
def f013Red : Bool :=
  verdicts .v3 f007Cap0 lane3 [f007Voice] == verdicts .v3 b0 lane3 [f007Voice] &&
  verdicts .v3 b0 lane3 [control 340 (me 1) 101 5 .limit (.num 0), f007Voice] == [T, T]
#guard f013Red

-- Twin: the making of a lane is judged by the base's policy.
def f013Twin : Bool :=
  verdicts .v3 bNarrow {} [make 10 (me 4) 4] == [R .policy] &&
  verdicts .v3 bNarrow {} [make 10 (me 3) 3] == [T]
#guard f013Twin

/-! ## F008. Law 25

"Agents, runs and stored reactions only borrow." A hand of the policy is
given (law 22: "A hand is a permission on that piece, given by T"), so an
agent is given none. -/

-- Red: by T, a hand of the cap or of the global rules given to agent 9 or to
-- stored reaction 7 is refused. Today all four are taken.
def f008Red : Bool :=
  [Party.agent 9, Party.reaction 7].all (fun who =>
    [Kind.cap, Kind.globalRule].all (fun k =>
      shape (base3 (passBase (handTo 660 who k))) [true, true, false]))
#guard f008Red

-- Twin: the same hand to person D.
def f008Twin : Bool := base3 (passBase (handTo 660 (.person 4) .cap)) == [T, T, T]
#guard f008Twin

/-! ## F009. Laws 26, 28 (Q11 row 4)

Law 26: "Every permission, an ownership among them, has its own id, and keeps
the name of who gave it and the id of the permission it was given from and,
when it is lent, the id of the permission it is lent from." -/

-- proposed shape (today an item keeps one id, `src`, and the flag `hangs`,
-- and no name):
--   structure StartOf (β : Type) where
--     …
--     giver : Option Party := none     -- who gave or lent it; the gate writes it
--     givenFrom : Option Id := none    -- the permission it was given from
--     lentFrom : Option Id := none     -- the permission it is lent from
-- Red: fails today by not compiling. A gives D 301 from her ownership 101; D
-- lends agent 9 302 from 301. What a lend keeps as "given from" and a give as
-- "lent from" is not said by law 26, and is not asked here.
def f009Red : Bool :=
  let s := (stateOf [g1, g2]).started
  (find s 301).map (fun it => (it.giver, it.givenFrom)) ==
    some (some (Party.person 1), some 101) &&
  (find s 302).map (fun it => (it.giver, it.lentFrom)) ==
    some (some (Party.person 4), some 301)
#guard f009Red

-- Twin: D, who gave 306 from 301, ends it while 301 stands, and not after A
-- has ended 301 (law 28).
def f009Twin : Bool :=
  verdicts .v3 b0 lane3 [g1, g5, endOf 310 (me 4) (.part 5) [306] [301]] == [T, T, T] &&
  endsRefused (verdicts .v3 b0 lane3
    [g1, g5, endOf 309 (me 1) (.part 5) [301] [101], endOf 310 (me 4) (.part 5) [306]])
#guard f009Twin

/-! ## F010. Laws 17, 59 (7, 13, 35, 36, 39, 40, 43, 45, 46)

Law 59: "A row is never something an act stands on." -/

/-- A gives D write on part 6. She holds nothing on part 5. -/
def f010GiveD6 : Act := give 373 (me 1) 101 (.person 4) ⟨6, false, true, false⟩
/-- D's row into part 6, standing on her right and on `ids`. -/
def f010Probe (ids : List Id) : Act := { rowIn 502 (me 4) 6 373 1 with standsOn := 373 :: ids }

-- Red: D's row stands on 500, the id of A's row in part 5, which she may not
-- see. It is refused, and in the same name whether 500 is started or not.
-- Today it is taken when 500 is the latest row of its cell and refused when it
-- is not started: the verdict tells her.
-- And a row that she may see is no more something to stand on: her second
-- row into part 6, standing on her first, is refused. Today it is taken.
def f010Red : Bool :=
  let v₁ := (verdicts .v3 b0 lane3 [f010GiveD6, aRow, f010Probe [500]]).getLast?
  let v₂ := (verdicts .v3 b0 lane3 [f010GiveD6, f010Probe [500]]).getLast?
  v₁ == v₂ && v₁.any (· != T) &&
  endsRefused (verdicts .v3 b0 lane3
    [f010GiveD6, f010Probe [], { rowIn 503 (me 4) 6 373 2 with standsOn := [373, 502] }])
#guard f010Red

-- Twin: standing on her right alone, the row is taken in both.
def f010Twin : Bool :=
  verdicts .v3 b0 lane3 [f010GiveD6, aRow, f010Probe []] == [T, T, T] &&
  verdicts .v3 b0 lane3 [f010GiveD6, f010Probe []] == [T, T]
#guard f010Twin

/-! ## F011. Laws 40, 43

Law 43: "A lender learns nothing of a borrower's writes in a part she cannot
see." -/

def f011Cap2 : BaseRecord := [{ pol0 with cap := some 2 }]
/-- A gives D write and give on part 5, without see. -/
def f011Give : Act := give 372 (me 1) 101 (.person 4) ⟨5, false, true, true⟩
/-- D lends person 5 write on part 5. -/
def f011Lend : Act := lend 373 (me 4) 372 (.person 5) ⟨5, false, true, false⟩

-- Red: with a cap of 2, person 5 writes a row on D's lend, and D's own row is
-- still taken: his row is not counted to her. Today it uses up her count, and
-- the refusal tells her of a write in a part she cannot see.
-- And his rows are counted to him: his third is refused by the cap. Today he
-- writes without limit.
def f011Red : Bool :=
  verdicts .v3 f011Cap2 lane3
    [f011Give, f011Lend, rowIn 501 (me 5) 5 373 1, rowIn 502 (me 4) 5 372 2] == [T, T, T, T] &&
  verdicts .v3 f011Cap2 lane3
    ([f011Give, f011Lend] ++ [1, 2, 3].map (fun c => rowIn (Id.ofNat (500 + c)) (me 5) 5 373 c)) ==
    [T, T, T, T, R .limit]
#guard f011Red

-- Twin: without his write her row is taken, and her own second row is held
-- against her own count (her lend and her first row).
def f011Twin : Bool :=
  verdicts .v3 f011Cap2 lane3 [f011Give, f011Lend, rowIn 502 (me 4) 5 372 2] == [T, T, T] &&
  verdicts .v3 f011Cap2 lane3
    [f011Give, f011Lend, rowIn 502 (me 4) 5 372 2, rowIn 503 (me 4) 5 372 3] ==
    [T, T, T, R .limit]
#guard f011Twin

/-! ## F012. Law 23

"`:system` owns nothing and holds nothing". A hand of the global rules given
to `:system` is refused, and `:system` changes no global rule. -/

/-- A global rule set under `:system`, standing on the hand 660. -/
def f012SysRule : Act :=
  { id := .picked .system 0 1, sender := { who := .system }, place := .policy,
    starts := [{ id := 661, kind := .globalRule, holder := .system,
                 payload := .body (.rule (.valueAtMost 5)), slot := some (0, 0) }],
    standsOn := [660] }

-- Red: by T, the hand to `:system` is refused, and so is the rule; a hand of
-- another piece, the cap, is refused too. Today all are taken.
def f012Red : Bool :=
  shape (base3 (passBase (handTo 660 .system .globalRule) ++ [f012SysRule]))
    [true, true, false, false] &&
  shape (base3 (passBase (handTo 660 .system .cap))) [true, true, false]
#guard f012Red

-- Twin: the same hand to person D, who then sets a global rule.
def f012Twin : Bool :=
  base3 (passBase (handTo 660 (.person 4) .globalRule) ++ [setRule 661 (me 4) [660]]) ==
    [T, T, T, T]
#guard f012Twin

/-! ## F014. Laws 24, 60

Law 24: "Passing a right to another person needs the right to give it …;
lending what one holds to one's own agent or run (law 60) comes with holding
it." Law 60: "Whose agent an agent is is a fact of the base that only that
person sets … Until it is kept for an agent, a lend to that agent is a lend to
someone else's agent." -/

/-- A gives D see and write on part 5, without the right to give. -/
def f014Give : Act := give 372 (me 1) 101 (.person 4) ⟨5, true, true, false⟩
/-- D lends agent 9 write on part 5 from it. -/
def f014Lend : Act := lend 302 (me 4) 372 (.agent 9) ⟨5, false, true, false⟩

-- Red: the base keeps no fact for agent 9, so D's lend to it needs the right
-- to give, which she does not hold: refused. Today a lend to any agent passes
-- without it.
def f014Red : Bool := shape (verdicts .v3 b0 lane3 [f014Give, f014Lend]) [true, false]
#guard f014Red

-- Twin: D holds the right to give (`g1`) and lends to the agent (`g2`).
def f014Twin : Bool := verdicts .v3 b0 lane3 [g1, g2] == [T, T]
#guard f014Twin

-- proposed shape (the core keeps no record of whose an agent is):
--   inductive Kind … | agentOf   -- law 60: "agent n is hers", an item of her own
--                                -- record in the base; holder the agent; started
--                                -- and ended only by her
--   structure Policy … agents : List (Nat × Nat) := []
--                                -- (agent, the person whose agent it is), read at
--                                -- the judging point as her keys are
-- Red: fails today by not compiling. Where the base keeps "agent 9 is D's",
-- her lend to it comes with holding the right; where it is C's, it does not.
def f014Own : BaseRecord := [{ pol0 with agents := [(9, 4)] }]
def f014RedOwn : Bool :=
  verdicts .v3 f014Own lane3 [f014Give, f014Lend] == [T, T] &&
  shape (verdicts .v3 [{ pol0 with agents := [(9, 3)] }] lane3 [f014Give, f014Lend])
    [true, false]
#guard f014RedOwn

/-- Person `p` says in her own record that agent `n` is hers. -/
def f014Says (id : Id) (p : Nat) (n : AgentId) : Act :=
  { id := own (me p) id, sender := me p 7 (some (10 + p)), place := .person p,
    starts := [{ id := id, kind := .agentOf, holder := .agent n, payload := .body .none }] }
-- Red: fails today by not compiling. Only she sets it: in her own record it is
-- taken and the policy then reads it; in another's record it is refused.
def f014RedSet : Bool :=
  (runBase .v3 aBase3 [f014Says 670 1 9]).2.getLast?.map (·.agents) == some [(9, 1)] &&
  shape (base3 [{ f014Says 670 1 9 with place := .person 2 }]) [false]
#guard f014RedSet

/-! ## F008, its second half. Laws 22, 24, 25

Law 22: "A hand is a permission on that piece". Law 24: "lending what one
holds to one's own agent or run (law 60) comes with holding it." Law 25:
"Agents, runs and stored reactions only borrow." So an agent borrows a hand
from the person who holds it. -/

-- proposed shape: a lend whose payload is the piece, hanging on the hand, in
-- the policy; and law 60's fact (`f014Says`), since a hand carries no right to
-- give.
/-- D lends her hand of the cap, 660, to agent 9. -/
def f008LendHand : Act :=
  { id := own (me 4) 662, sender := me 4, place := .policy,
    starts := [{ id := 662, kind := .lent, holder := .agent 9, payload := .body (.piece .cap),
                 src := some 660, hangs := true }],
    standsOn := [660] }
/-- Agent 9 sets the cap, standing on that lend. -/
def f008AgentCap : Act :=
  { id := own (agent 9) 664, sender := agent 9, place := .policy,
    starts := [{ id := 664, kind := .cap, holder := .agent 9, payload := .body (.num 3),
                 slot := some (0, 0) }],
    standsOn := [662] }

-- Red: fails today by not compiling (`f014Says`). D adds a key, says agent 9
-- is hers, is handed the cap by T, lends the hand to her agent, and the agent
-- sets the cap.
def f008RedBorrow : Bool :=
  allTaken (base3 ([addKey 650 4 14, f014Says 671 4 9] ++
    passBase (handTo 660 (.person 4) .cap) ++ [f008LendHand, f008AgentCap]))
#guard f008RedBorrow
-- Its twin is `f008Twin`.

/-! ## F015. Law 45

"… needs a release from a person who may see the source … The release is
lent". Its holder is stored code. -/

-- Passes today: `payloadOk` asks both since the mend of 15 December; the row
-- came from a build's report. The guard holds the mend to it: an agent that
-- may see the source and write there sends no release, and an agent holds none.
def f015Guard : Bool :=
  endsRefused (verdicts .v3 b0 lane3
    [g1, lend 316 (me 4) 301 (.agent 9) ⟨5, true, true, false⟩,
     release 334 (agent 9) 316 7 5]) &&
  endsRefused (verdicts .v3 b0 lane3
    [{ relA with starts := relA.starts.map (fun st => { st with holder := .agent 9 }) }])
#guard f015Guard

-- Twin: A, who may see part 5, releases stored reaction 7 from it.
def f015Twin : Bool := verdicts .v3 b0 lane3 [relA] == [T]
#guard f015Twin

/-! ## F016. Law 44

"A chain of causes has a maximum length". The number is not said. -/

def f016Max (n : Nat) : Table := { Table.v3 with code := { Table.v3.code with maxCauses := n } }

/-- A third act of the chain: stored reaction 7 again, fired by `second`. -/
def f016Third : Act := react 544 7 second 5 330 3

-- Passes today: the core holds a maximum as a number of the code, and the row
-- is a build that holds none. The guard holds the mend to it: with the maximum
-- at 1, a chain of three acts of stored reactions is not taken whole. Which
-- of them is the first refused depends on how the length is counted, which no
-- law says: it is not asked.
def f016Guard : Bool :=
  !allTaken (verdicts (f016Max 1) b0 lane3 (hChain ++ [second, f016Third]))
#guard f016Guard

-- Twin: at the table's own number the three are taken.
def f016Twin : Bool :=
  (verdicts .v3 b0 lane3 (hChain ++ [second, f016Third])).length == 6 &&
  allTaken (verdicts .v3 b0 lane3 (hChain ++ [second, f016Third]))
#guard f016Twin

/-! ## F017. Law 59 (Q1)

"An act names the ids of what it stands on … A verdict reads her standing from
those ids and nowhere else, and refuses an act that names a right she does not
hold, or none where it needs one."

The core has the place for it (`Act.standsOn`), so the guard is by
evaluation. Two checks of `endBacked` read her standing from the whole state
and not from what the act names: the giver's (`giverById`) and the lender's
above (`lenderAbove`). -/

-- Red: D gave 306 from her permission 301, and ends it naming nothing:
-- refused. D, a lender above 303, ends it naming nothing: refused. Today both
-- are taken.
-- And naming another right of hers does not do: 373, her write on part 6, is
-- not what 306 was given from nor what 303 hangs under. Today both are taken.
def f017Red : Bool :=
  endsRefused (verdicts .v3 b0 lane3 [g1, g5, endOf 310 (me 4) (.part 5) [306]]) &&
  endsRefused (verdicts .v3 b0 lane3 [g1, g2, g3, endOf 310 (me 4) (.part 5) [303]]) &&
  endsRefused (verdicts .v3 b0 lane3
    [g1, g5, f010GiveD6, endOf 310 (me 4) (.part 5) [306] [373]]) &&
  endsRefused (verdicts .v3 b0 lane3
    [g1, g2, g3, f010GiveD6, endOf 310 (me 4) (.part 5) [303] [373]])
#guard f017Red

-- Twin: the same two acts naming 301, the permission she uses; and an act
-- that names a right she does not hold is refused.
def f017Twin : Bool :=
  verdicts .v3 b0 lane3 [g1, g5, endOf 310 (me 4) (.part 5) [306] [301]] == [T, T, T] &&
  verdicts .v3 b0 lane3 [g1, g2, g3, endOf 310 (me 4) (.part 5) [303] [301]] == [T, T, T, T] &&
  verdicts .v3 b0 lane3 [dRow] == [R .live]  -- edition 3: law 59 (fifth pass), was R .backed
#guard f017Twin

/-! ## F018. Laws 32, 36, 57 (Q2)

Law 57: "An act has one place: one part of its lane or the lane's fixed path,
and in the base also the base's policy or one person's keys." The core's
`Place` has the four. Law 32: "A key signature … is required … for every act
on a person's keys, her first key apart (law 56)." -/

-- Red: B revokes her own key with no signature: refused. Signed by A's key
-- 11, which is not a key of hers: refused. Today both are taken: only the
-- fixed path asks a signature.
def f018Red : Bool :=
  shape (base3 [dropKey]) [false] &&
  shape (base3 [{ dropKey with sender := me 2 7 (some 11) }]) [false]
#guard f018Red

-- Twin: signed by her key 12 it is taken; D's first key needs no signature,
-- and her second is signed by her first.
def f018Twin : Bool :=
  base3 [{ dropKey with sender := me 2 7 (some 12) }] == [T] &&
  base3 [addKey 650 4 44, addKey 651 4 45 (some 44)] == [T, T]
#guard f018Twin

/-! ## F019. Laws 22, 28, 52 (Q3)

Law 52: "The owner act, the close, a change to the base's policy, the handing
of a piece of it (law 22) and the revoking of another's key (law 56) take T,
in the code. For every other owner power this list is the default". -/

/-- The table of the third pass with the three powers written as one owner's:
a table is data, and what is in the code no table lifts. -/
def f019Loose : Table :=
  { Table.v3 with kinds := Table.v3.kinds.map (fun k =>
      if k.1 == .cap then (k.1, { k.2 with startedBy := .oneOwner })
      else if k.1 == .hand then (k.1, { k.2 with startedBy := .oneOwner })
      else if k.1 == .key then (k.1, { k.2 with endedBy := [.holder, .oneOwner] })
      else k) }
def f019Base (t : Table) (h : List Act) : List Verdict := (runBase t aBase3 h).1.verdicts

-- Red: under that table one owner alone still changes no cap, hands no piece
-- and revokes no key of another. Today the table decides, and all three are
-- taken.
def f019Red : Bool :=
  shape (f019Base f019Loose [setNum 664 .cap 3 [101]]) [false] &&
  shape (f019Base f019Loose [handTo 660 (.person 4) .cap [101]]) [false] &&
  shape (f019Base f019Loose [{ revokeB [101] with sender := me 1 7 (some 11) }]) [false]
#guard f019Red

-- Twin: by T the cap changes, and by T another's key is revoked (the act
-- carries its sender's key: whose key signs it is not asked); one owner alone
-- does not change the cap under the table of the third pass; giving a
-- permission stays a default that a table may raise to T.
def f019Twin : Bool :=
  (runBase .v3 aBase3 (passBase (setNum 664 .cap 3))).2.getLast?.map (·.cap) == some (some 3) &&
  base3 [voice 681 1 101 (revokeB []) (some 100) (some 11),
         voice 683 3 103 (revokeB []) (some 100) (some 13),
         { revokeB [681, 683] with sender := me 1 7 (some 11) }] == [T, T, T] &&
  base3 [setNum 664 .cap 3 [101]] == [R .backed] &&
  verdicts .v3 b0 lane3 [g1] == [T] && verdicts tGive b0 lane3 [g1] == [R .backed]
#guard f019Twin

/-! ## F020. Laws 17, 21 (Q4)

Law 21: "Any taken act of hers on the fixed path stops the clock: an 'I am
here', …, a voice of hers, a challenge, an owner act or a close that she
sends, or the taking back of a voice of hers. This is the default of a setting
of the owner state (law 17)." The setting is F024's; this is its default. -/

/-- A challenges B at time 0, with the timer at 10. -/
def f020Ch : Act := challenge 360 1 101 2
/-- An owner act that B sends, saying the state again. -/
def f020Keep (v : List Id) : Act := ownerAct 110 (me 2) 100 { seats := threeOwners, T := 2, timer := some 10, signatures := false } v

-- Red: B's time has not run out at 20 after a challenge of her own, after she
-- takes back a voice she gave before she was challenged (naming her
-- ownership, so that the guard does not say whether she must), after an owner
-- act that she sends, or after a close that she sends. Today none of the four
-- stops her clock.
def f020Red : Bool :=
  !bIsOut [f020Ch, challenge 361 2 102 3] 20 &&
  !bIsOut [voice 822 2 102 (cl []) (some 100), f020Ch,
           endOf 362 (me 2) .fixed [822] [102]] 20 &&
  !bIsOut [f020Ch, voice 811 1 101 (f020Keep []) (some 100),
           voice 813 3 103 (f020Keep []) (some 100), f020Keep [811, 813]] 20 &&
  !bIsOut [f020Ch, voice 811 1 101 (f003Close []) (some 100),
           voice 813 3 103 (f003Close []) (some 100), close 351 (me 2) none [811, 813]] 20
#guard f020Red

-- Twin: with no act of hers, with a row of hers in a part, and with an act of
-- hers that is refused (she challenges herself), her time runs out; an "I am
-- here" stops it; before the set time it has not run out.
def f020Twin : Bool :=
  bIsOut [f020Ch] 20 &&
  bIsOut [f020Ch, rowIn 502 (me 2) 5 102 2] 20 &&
  bIsOut [f020Ch, challenge 361 2 102 2] 20 &&
  !bIsOut [f020Ch, here 713 2 102] 20 && !bIsOut [f020Ch] 9
#guard f020Twin

/-! ## F021. Laws 3, 55 (Q6)

Law 55: "The making act … lends nothing. A lane that an agent makes is a
draft: while it is a draft, the agent stands in it on its lend in the base
(law 3), and that standing ends when the lend ends or the draft is taken
over." -/

-- proposed shape (today `Policy.makers` keeps who holds a right to make
-- lanes and the person at its root, and no id; by law 59 the agent's act names
-- the id of its lend in the base):
--   structure Policy … makers : List (Id × Party × Nat) := []
--                               -- the id of the right or lend in the base, its
--                               -- holder, the person at its root
/-- A base in which agent 9 holds the lend 77 of D's right to make lanes. -/
-- run 4, last round (laws 55, 60): the base also keeps agent 9 as D's, as a
-- base that reached this maker row does
def f021Base : BaseRecord := [{ pol0 with makers := [(77, .agent 9, 4)], agents := [(9, 4)] }]
/-- A row that agent `who` sends into part 5 of the lane, standing on
`stands`, stamped with a base point. -/
def f021Row (who : AgentId) (stands : List Id) (base : Nat) : Act :=
  { id := own (agent who) 500, sender := agent who, place := .part 5, stamp := { base := base },
    starts := [{ id := 500, kind := .row, holder := .agent who,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := stands.head? }],
    standsOn := stands }

-- Red: fails today by not compiling. Agent 9 makes a lane for D and writes in
-- it, naming its lend in the base. An agent that did not make the lane does
-- not, naming the same id; and agent 9 does not at a base point where the lend
-- has ended.
def f021Red : Bool :=
  verdicts .v3 f021Base {} [make 10 (agent 9) 4, f021Row 9 [77] 0] == [T, T] &&
  shape (verdicts .v3 f021Base {} [make 10 (agent 9) 4, f021Row 8 [77] 0]) [true, false] &&
  shape (verdicts .v3 (f021Base ++ [pol0]) {} [make 10 (agent 9) 4, f021Row 9 [77] 1])
    [true, false]
#guard f021Red

-- Twin: the lane's owner writes in it; the agent's row that names nothing is
-- refused (law 59: "or none where it needs one"); and the making act lends
-- nothing.
def f021Twin : Bool :=
  verdicts .v3 bAgent {} [make 10 (agent 9) 4, rowIn 500 (me 4) 5 11 1] == [T, T] &&
  shape (verdicts .v3 bAgent {} [make 10 (agent 9) 4, f021Row 9 [] 0]) [true, false] &&
  (run .v3 bAgent {} [make 10 (agent 9) 4]).state.started.map (·.kind) ==
    ([.lane, .ownership, .ownerState] : List Kind)
#guard f021Twin

/-! ## F022. Law 38 (Q11 row 1)

"A fact row has three states: value, hide, inherit. Hide and inherit are said
by a slot of their own, never by a missing value." -/

def f022Row (id : Id) (v : RowVal) : Act :=
  { id := own (me 1) id, sender := me 1, place := .part 5,
    starts := [{ id := id, kind := .row, holder := .person 1, payload := .body (.row v),
                 slot := some (1, 1), src := some 101 }],
    standsOn := [101] }

-- Passes today: the core's `RowVal` says the three states and has no missing
-- value. The stored form of the slot is a build's. The guard holds the mend to
-- it: both are taken and kept as said, and a read shows them apart.
def f022Guard : Bool :=
  verdicts .v3 b0 lane3 [f022Row 500 .hide, f022Row 501 .inherit] == [T, T] &&
  (stateOf [f022Row 500 .hide, f022Row 501 .inherit]).started.filterMap (fun it =>
    match it.payload with
    | .body (.row v _) => some v
    | _ => none) == ([.hide, .inherit] : List RowVal) &&
  (readLayers [.hide, .value 3]).shown == none &&
  (readLayers [.inherit, .value 3]).shown == some 3
#guard f022Guard

def f022Twin : Bool := verdicts .v3 b0 lane3 [f022Row 500 (.value 3)] == [T]
#guard f022Twin

/-! ## F023. Laws 5, 7 (Q11 row 2)

Law 7: "A base point counts the base's taken acts that changed its policy or
a person's record." -/

/-- How many points the base has after a history: its first, and one for each
act that made one. -/
def f023Points (h : List Act) : Nat := (runBase .v3 aBase3 h).2.length

-- Red: an "I am here" in the base is taken and makes no point; a refused act
-- makes none; two voices and the change of the cap they let through make one;
-- a new key makes one. A taken challenge makes none, and neither does a voice
-- given and taken back. Today every act that arrives makes a point.
def f023Red : Bool :=
  f023Points [challenge 360 1 101 2 {} (some 11)] == 1 &&
  f023Points [voice 681 1 101 (setNum 664 .cap 3 []) (some 100) (some 11),
              endOf 690 (me 1 7 (some 11)) .fixed [681] [101]] == 1 &&
  f023Points [here 653 2 102 {} 7 (some 12)] == 1 &&
  f023Points [setNum 664 .cap 3 [101]] == 1 &&
  f023Points (passBase (setNum 664 .cap 3)) == 2 &&
  f023Points [addKey 650 4 44] == 2
#guard f023Red

-- Twin: a change of the policy and a change of a person's record each make a
-- point, and the newest point reads the change.
def f023Twin : Bool :=
  f023Points [] == 1 && 1 < f023Points (passBase (setNum 664 .cap 3)) &&
  1 < f023Points [addKey 650 4 44] &&
  (runBase .v3 aBase3 (passBase (setNum 664 .cap 3))).2.getLast?.map (·.cap) == some (some 3)
#guard f023Twin

/-! ## F024. Laws 17, 20, 21, 53 (Q11 row 3)

Law 17: "The owner state holds the seats, T, the silence timer's setting,
whether signatures are on, how voices are counted (today's value: weights
against T), law 53's three voice defaults and what stops a challenged owner's
clock (law 21), each as a value." -/

-- proposed shape (today the last three are fields of the table, the same for
-- every lane):
--   inductive Counting | weights                   -- how voices are counted
--   inductive FixedAct | here | voice | challenge | ownerAct | close | takeBack
--   structure OwnerState where
--     seats : List Seat
--     T : Nat
--     timer : Option Nat := none
--     signatures : Bool := false
--     counting : Counting := .weights
--     voiceDiesWithState : Bool := true            -- law 53's three defaults
--     voiceTakenBack : Bool := true
--     voiceLent : Bool := false
--     stops : List FixedAct := [.here, .voice, .challenge, .ownerAct, .close, .takeBack]
--                         -- a value: which of her taken acts on the fixed path
--                         -- stop her clock; law 21's default is all of them
-- `counting` has one value today, so no guard can see it read.
/-- An owner state that says: a voice outlives its owner state, cannot be
taken back and can be lent, and only an "I am here" or a voice stops a
challenged owner's clock. -/
def f024Os : OwnerState :=
  { seats := threeOwners, T := 2, timer := some 10, voiceDiesWithState := false,
    voiceTakenBack := false, voiceLent := true, stops := [.here, .voice] }
/-- A's voice for the close, sent by agent 9 on a lend from her ownership. -/
def f024Lent (state : Id) : Act :=
  { voice 354 1 101 (close 351 (me 1) none []) (some state) with
    id := own (agent 9) 354, sender := agent 9, standsOn := [320] }
def f024LendA : Act := lend 320 (me 1) 101 (.agent 9) ⟨5, false, true, false⟩
def f024Set (id old : Id) (v : List Id) : Act := ownerAct id (me 1) old f024Os v
/-- By T the lane takes `f024Os` as state 110; A and B give voices for a
close under 110; by T state 110 is replaced by 120, which says the same. -/
def f024H : List Act :=
  [voice 811 1 101 (f024Set 110 100 []) (some 100),
   voice 812 2 102 (f024Set 110 100 []) (some 100), f024Set 110 100 [811, 812],
   voice 821 1 101 (f003Close []) (some 110), voice 822 2 102 (f003Close []) (some 110),
   voice 831 1 101 (f024Set 120 110 []) (some 110),
   voice 833 3 103 (f024Set 120 110 []) (some 110), f024Set 120 110 [831, 833]]

-- Red: fails today by not compiling. The lane's own values are read: the
-- close passes on the voices given under 110; B's own challenge does not stop
-- her clock; A's taking back of her voice 821 is refused; and A's voice sent
-- by her agent is taken.
def f024Red : Bool :=
  allTaken (verdicts .v3 b0 lane3t (f024H ++ [f003Close [821, 822]])) &&
  bIsOut (f024H ++ [challenge 360 1 101 2, challenge 361 2 102 3]) 20 &&
  (fun vs => vs.length == 9 && endsRefused vs)
    (verdicts .v3 b0 lane3t (f024H ++ [endOf 362 (me 1) .fixed [821] [101]])) &&
  allTaken (verdicts .v3 b0 lane3t (f024H ++ [f024LendA, f024Lent 120]))
#guard f024Red

-- Twin: under the defaults, voices given under a replaced owner state let
-- nothing through; her voice is taken back; and it is not lent.
def f024Twin : Bool :=
  (fun vs => vs.length == 6 && endsRefused vs) (verdicts .v3 b0 lane3t
    [voice 821 1 101 (f003Close []) (some 100), voice 822 2 102 (f003Close []) (some 100),
     voice 811 1 101 (f003Keep []) (some 100), voice 813 3 103 (f003Keep []) (some 100),
     f003Keep [811, 813], f003Close [821, 822]]) &&
  verdicts .v3 b0 lane3t
    [voice 821 1 101 (f003Close []) (some 100), endOf 362 (me 1) .fixed [821] [101]] == [T, T] &&
  shape (verdicts .v3 b0 lane3t [f024LendA, f024Lent 100]) [true, false]
#guard f024Twin

/-! ## F025. Laws 26, 29 (Q11 row 4)

Law 29: "What a permission covers is one value: a part by default, and one
exact act is one value of it." -/

-- proposed shape (today a right covers a part, a number):
--   inductive Covers | part (n : Nat) | act (c : Content)
--   structure Right where
--     covers : Covers
--     see : Bool := false
--     write : Bool := false
--     give : Bool := false
/-- The one act that D is let to send. -/
def f025Exact : Act := rowIn 502 (me 4) 5 372 2
/-- A gives D a permission that covers that act and nothing else. -/
def f025Give : Act :=
  { id := own (me 1) 372, sender := me 1, place := .part 5,
    starts := [{ id := 372, kind := .given, holder := .person 4,
                 payload := .body (.right { covers := .act (contentOf f025Exact), write := true }),
                 src := some 101 }],
    standsOn := [101] }

-- Red: fails today by not compiling. D's exact act is taken; another row on
-- the same permission is refused.
def f025Red : Bool :=
  verdicts .v3 b0 lane3 [f025Give, f025Exact] == [T, T] &&
  shape (verdicts .v3 b0 lane3 [f025Give, rowIn 503 (me 4) 5 372 3]) [true, false]
#guard f025Red

-- Twin: a permission that covers the part lets both rows through.
def f025Twin : Bool :=
  verdicts .v3 b0 lane3
    [give 372 (me 1) 101 (.person 4) ⟨5, false, true, false⟩, rowIn 502 (me 4) 5 372 2,
     rowIn 503 (me 4) 5 372 3] == [T, T, T]
#guard f025Twin

/-! ## F026. Laws 25, 26 (Q11 row 5)

Law 26: "Narrowing is not ending: a narrowed permission keeps its id, and what
was lent from it stays, capped to what is left (law 25)." -/

-- proposed shape (today a permission is ended and given again; nothing
-- narrows one):
--   inductive Kind … | narrowing   -- names the permission by `src` and says the
--                                  -- right that is left; sent by one who may end
--                                  -- the permission (law 28). The permission
--                                  -- keeps its id; `rightOn` reads the last
--                                  -- narrowing, and a lend is capped up its chain.
/-- D lends agent 9 see and write on part 5, from 301. -/
def f026Lend : Act := lend 302 (me 4) 301 (.agent 9) ⟨5, true, true, false⟩
/-- A narrowing of D's permission 301 to see alone, sent by `s`. -/
def f026NarrowBy (s : Sender) (stands : List Id) : Act :=
  { id := own s 380, sender := s, place := .part 5,
    starts := [{ id := 380, kind := .narrowing, holder := .person 4,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some 301 }],
    standsOn := stands }
/-- Owner A narrows it. -/
def f026Narrow : Act := f026NarrowBy (me 1) [101]

-- Red: fails today by not compiling. After the narrowing 301 and the lend 302
-- from it both stand. The lend is capped to what is left, not emptied: the
-- agent's write on 302 is refused, and it still sees part 5. D's own write on
-- 301 is refused. Only one who may end 301 narrows it (law 28): person 5, who
-- holds nothing, does not, and neither does the agent that borrows from it.
def f026Red : Bool :=
  allTaken (verdicts .v3 b0 lane3 [g1, f026Lend, f026Narrow]) &&
  live [g1, f026Lend, f026Narrow] 301 && live [g1, f026Lend, f026Narrow] 302 &&
  shape (verdicts .v3 b0 lane3 [g1, f026Lend, f026Narrow, rowIn 502 (agent 9) 5 302 2])
    [true, true, true, false] &&
  maySee (stateOf [g1, f026Lend, f026Narrow]) (.agent 9) (.part 5) &&
  shape (verdicts .v3 b0 lane3 [g1, f026Lend, f026Narrow, rowIn 503 (me 4) 5 301 3])
    [true, true, true, false] &&
  shape (verdicts .v3 b0 lane3 [g1, f026Lend, f026NarrowBy (me 5) []]) [true, true, false] &&
  shape (verdicts .v3 b0 lane3 [g1, f026Lend, f026NarrowBy (agent 9) [302]]) [true, true, false]
#guard f026Red

-- Twin: without the narrowing the agent writes on its lend and sees the part;
-- ending 301 stays the way to drop the lend.
def f026Twin : Bool :=
  verdicts .v3 b0 lane3 [g1, f026Lend, rowIn 502 (agent 9) 5 302 2] == [T, T, T] &&
  maySee (stateOf [g1, f026Lend]) (.agent 9) (.part 5) &&
  !live [g1, f026Lend, endOf 310 (me 1) (.part 5) [301] [101]] 302
#guard f026Twin

/-! ## F027. Laws 40, 43 (Q12)

Law 43: "For an agent she is the person whose agent it is (law 60), not the
person at the root of a lend it uses". Law 40: "A refused act is read by its
sender, the lane's owners and, for an agent's act, the person whose agent it
is (law 60)". -/

-- proposed shape: `Policy.agents` of F014 (law 60); `actRoot`, and so
-- `countFor` and `Judged.root`, read it for an agent.
/-- With a limit of 2, A lends agent 9 write on part 5, and the agent writes
three rows. -/
def f027H : List Act :=
  [limit2, lend 320 (me 1) 101 (.agent 9) ⟨5, false, true, false⟩] ++
    [1, 2, 3].map (fun c => rowIn (Id.ofNat (500 + c)) (agent 9) 5 320 c)

-- Red: fails today by not compiling (`f014Own`). Agent 9 is D's and borrows
-- from A. Its rows count to D: the third is refused, A's own row after them is
-- taken, and the record counts each act of the agent, the refused one among
-- them, to D.
def f027Red : Bool :=
  (run .v3 f014Own lane3 (f027H ++ [rowIn 600 (me 1) 5 101 9])).verdicts ==
    [T, T, T, T, R .limit, T] &&
  ((run .v3 f014Own lane3 f027H).record.filter (fun j => j.act.sender.who == .agent 9)).all
    (fun j => j.root == .person 4)
#guard f027Red

-- Twin: a person is held against her own count (F005's twin).
def f027Twin : Bool := f005Twin
#guard f027Twin

/-! ## F028. Law 53 (Q13)

"A voice is used up by the one act it lets through, whoever sends that act:
once that act is taken, the voice counts for nothing more." -/

/-- A and B give their voices for a close. -/
def f028H : List Act := [voice 841 1 101 (cl []) (some 100), voice 842 2 102 (cl []) (some 100)]

-- Passes today. A voice names the content of its act, and every act that
-- takes T starts or ends an id, which happens once in a line: no second act
-- can have the content. The guard holds the mend to it: D, who owns nothing,
-- sends the close on their voices; a second close on the same voices is
-- refused.
def f028Guard : Bool :=
  verdicts .v3 b0 lane3 (f028H ++ [close 351 (me 4) none [841, 842]]) == [T, T, T] &&
  endsRefused (verdicts .v3 b0 lane3
    (f028H ++ [close 351 (me 4) none [841, 842], close 352 (me 1) none [841, 842]]))
#guard f028Guard

-- Twin: one voice does not reach T.
def f028Twin : Bool :=
  verdicts .v3 b0 lane3 [voice 841 1 101 (cl []) (some 100), close 351 (me 4) none [841]] ==
    [T, R .backed]
#guard f028Twin

/-! ## F029. Laws 16, 56 (Q14)

Law 56: "A person who holds no key may add a new first key once the base's
owners allow it, by T; a key she set aside in advance needs nobody." -/

-- proposed shape (today a person whose every key is revoked adds none):
--   inductive Kind … | keyLeave   -- the owners' leave for one person to add a
--                                 -- new first key: an item of her record in
--                                 -- the base, started by T, used by the one
--                                 -- key it lets through
/-- B revokes her only key, signed by it (law 32, F018). -/
def f029Drop : Act := { dropKey with sender := me 2 7 (some 12) }
/-- The leave for B. It carries its sender's key: whose key signs an act by T
on a person's keys is not asked here. -/
def f029Leave (v : List Id) : Act :=
  { id := own (me 1) 670, sender := me 1 7 (some 11), place := .person 2,
    starts := [{ id := 670, kind := .keyLeave, holder := .person 2, payload := .body .none }],
    standsOn := v }
/-- In the base, A and C give their voices to `act`, signed, and it is sent. -/
def f029AC (act : List Id → Act) : List Act :=
  [voice 681 1 101 (act []) (some 100) (some 11),
   voice 683 3 103 (act []) (some 100) (some 13), act [681, 683]]

-- Red: fails today by not compiling. B revokes her only key; by T the owners
-- give her leave; she adds a new first key, unsigned. One owner alone gives no
-- leave. The leave lets one key through: when she has revoked that key too,
-- she adds no other on the same leave.
def f029Red : Bool :=
  base3 ([f029Drop] ++ f029AC f029Leave ++ [addKey 655 2 22]) == [T, T, T, T, T] &&
  shape (base3 [f029Drop, f029Leave [101], addKey 655 2 22]) [true, false, false] &&
  shape (base3 ([f029Drop] ++ f029AC f029Leave ++
      [addKey 655 2 22, endOf 701 (me 2 7 (some 22)) (.person 2) [655], addKey 656 2 23]))
    [true, true, true, true, true, true, false]
#guard f029Red

-- Twin: without leave she adds none; a person's first key ever needs nobody.
def f029Twin : Bool :=
  base3 [f029Drop, addKey 655 2 22] == [T, R .backed] && base3 [addKey 650 4 44] == [T]
#guard f029Twin

/-! ## F030. Law 20 (Q15)

"Removal by silence (law 21) still works in it, and its owners may still
switch the silence timer on, by T; nothing else changes its owners." -/

/-- By T the lane is closed. -/
def f030Shut : List Act :=
  [voice 841 1 101 (cl []) (some 100), voice 842 2 102 (cl []) (some 100), cl [841, 842]]
/-- An owner act that switches the silence timer on and changes nothing
else. -/
def f030TimerOn (v : List Id) : Act := ownerAct 372 (me 1) 100 { seats := threeOwners, T := 2, timer := some 10, signatures := false } v
/-- An owner act that switches the timer on and raises T. -/
def f030TimerAndT (v : List Id) : Act :=
  ownerAct 372 (me 1) 100 { seats := threeOwners, T := 3, timer := some 10, signatures := false } v
/-- A and B give their voices to `act`, and it is sent. -/
def f030Pass (act : List Id → Act) : List Act :=
  [voice 851 1 101 (act []) (some 100), voice 852 2 102 (act []) (some 100), act [851, 852]]

-- Red: in the closed lane the two voices and the owner act that switches the
-- timer on are taken. Today close refuses all three.
def f030Red : Bool :=
  (verdicts .v3 b0 lane3 (f030Shut ++ f030Pass f030TimerOn)).length == 6 &&
  allTaken (verdicts .v3 b0 lane3 (f030Shut ++ f030Pass f030TimerOn))
#guard f030Red

/-- An owner act that switches the timer on and signatures on. -/
def f030TimerAndSigns (v : List Id) : Act :=
  ownerAct 372 (me 1) 100 { seats := threeOwners, T := 2, timer := some 10, signatures := true } v
/-- An owner act that switches the timer off. -/
def f030TimerOff (v : List Id) : Act := ownerAct 372 (me 1) 100 { seats := threeOwners, T := 2, timer := none, signatures := false } v

-- Twin: in the open lane the same act is taken. "Nothing else changes its
-- owners": in the closed lane an owner act that raises T is refused, with the
-- timer or without; so is one that also switches signatures on; and so is one
-- that switches the timer off.
def f030Twin : Bool :=
  allTaken (verdicts .v3 b0 lane3 (f030Pass f030TimerOn)) &&
  -- edition 4 (D4), law 20: "A closed lane takes any voice": the two voices
  -- are taken, and the owner act they are for is refused
  shape (verdicts .v3 b0 lane3 (f030Shut ++ f030Pass (raiseT 110)))
    [true, true, true, true, true, false] &&
  shape (verdicts .v3 b0 lane3 (f030Shut ++ f030Pass f030TimerAndT))
    [true, true, true, true, true, false] &&
  shape (verdicts .v3 b0 lane3 (f030Shut ++ f030Pass f030TimerAndSigns))
    [true, true, true, true, true, false] &&
  shape (verdicts .v3 b0 lane3t (f030Shut ++ f030Pass f030TimerOff))
    [true, true, true, true, true, false]
#guard f030Twin

/-! ## F110 (not said; taken as the core's). Laws 35, 36, 40

Law 36: "Every lane-wide number is per part or hidden". A verdict says the
same word for an id that is hidden from her and an id that does not exist. -/

/-- D ends the id `i`, in the place `pl`. -/
def f110End (pl : Place) (i : Id) : Act := endOf 510 (me 4) pl [i] [373]
/-- A gives person 5 see on part 5. -/
def f110Hidden : Act := give 374 (me 1) 101 (.person 5) ⟨5, true, false, false⟩

-- Red: D holds write on part 6 alone. She ends 500, A's row in part 5, and
-- 999, which nothing started: both are refused in one name, whichever place
-- she says. Today the names differ (`live` for 999), so the verdict tells her
-- that 500 is started.
-- The same for 374, a permission that A gave person 5, which D may not see
-- (law 28).
def f110Red : Bool :=
  [Place.part 6, Place.part 5].all (fun pl => [500, 374].all (fun (i : Id) =>
    let v₁ := (verdicts .v3 b0 lane3 [f010GiveD6, aRow, f110Hidden, f110End pl i]).getLast?
    let v₂ := (verdicts .v3 b0 lane3 [f010GiveD6, aRow, f110Hidden, f110End pl 999]).getLast?
    v₁ == v₂ && v₁.any (· != T)))
#guard f110Red

-- Twin: she ends her own permission, which she may see. The act names it, so
-- that the twin does not say whether a holder must.
def f110Twin : Bool :=
  verdicts .v3 b0 lane3 [f010GiveD6, endOf 510 (me 4) (.part 6) [373] [373]] == [T, T]
#guard f110Twin

/-! ## F111 (not said; taken as the core's). Laws 36, 42

Law 42: "A person's own acts carry no cause part." "Only a stored reaction
carries a cause" is checked before the cause is held against the record. -/

/-- D's row into part 6 with a cause stamped on it: A's row 500 in part 5. -/
def f111Probe : Act :=
  { rowIn 502 (me 4) 6 373 1 with
    id := .caused (.person 4) aRow.id, cause := some ⟨aRow.id, some (.part 5), 1⟩ }

-- Red: it is refused in one name whether the line holds A's act or not. Today
-- it is refused in `Backed`'s name where the cause is true to the record and
-- in the code's where it is not, so the verdict tells her whether A's act was
-- taken, and where.
def f111Red : Bool :=
  let v₁ := (verdicts .v3 b0 lane3 [f010GiveD6, aRow, f111Probe]).getLast?
  let v₂ := (verdicts .v3 b0 lane3 [f010GiveD6, f111Probe]).getLast?
  v₁ == v₂ && v₁.any (· != T)
#guard f111Red

-- Twin: her row with no cause is taken in both; a stored reaction's act with
-- a cause that is true to the record is taken, and with one that is not it is
-- refused.
def f111Twin : Bool :=
  verdicts .v3 b0 lane3 [f010GiveD6, aRow, rowIn 502 (me 4) 6 373 1] == [T, T, T] &&
  verdicts .v3 b0 lane3 [f010GiveD6, rowIn 502 (me 4) 6 373 1] == [T, T] &&
  verdicts .v3 b0 lane3 (hReact ++ [fired]) == [T, T, T] &&
  verdicts .v3 b0 lane3 [install 330 7 5, fired] == [T, R .code]
#guard f111Twin

/-! ## F122, with the core's part of F118 and F034. Laws 54, 42 (Q9)

Law 54: "It is 16 bytes: one hash of the sender, the lane and the value she
picks." So two acts on two lanes never share an id, and two firings of one
stored reaction from two such causes get two ids. -/

-- proposed shape (today an id is a sender and a value, and the same sender
-- and value on two lanes are one id; `run-3/check-fusion.md` §1.3 has the
-- collision, checked in Lean):
--   inductive ActId where
--     | picked (sender : Party) (lane : Nat) (value : Nat)
--     | caused (sender : Party) (cause : ActId)
/-- The id of A's act of value 500 on the lane `lane`. -/
def f122Cause (lane : Nat) : ActId := .picked (.person 1) lane 500
/-- What the runner sends for stored reaction 7, fired by that act: a row
into part 5 of this lane. -/
def f122Fired (lane : Nat) (id : Id) : Act :=
  { id := .caused (.reaction 7) (f122Cause lane), sender := reaction 7, place := .part 5,
    starts := [{ id := id, kind := .row, holder := .reaction 7,
                 payload := .body (.row (.value 1)),
                 slot := some (2, (match id.act with
                                   | .picked _ _ v => v
                                   | _ => 0)), src := some 330 }],
    standsOn := [330, 333],
    cause := some ⟨f122Cause lane, none, 1⟩ }

-- Red: fails today by not compiling. The two causes have two ids, and the
-- two acts that the reaction sends are both judged: the second is not answered
-- as a repeat of the first. (Under F001 both are judged and refused.)
def f122Red : Bool :=
  f122Cause 0 != f122Cause 2 &&
  (match replies .v3 b0 lane3 [install 330 7 5, relA, f122Fired 0 540, f122Fired 2 541] with
   | [.judged _, .judged _, .judged _, .judged _] => true
   | _ => false)
#guard f122Red

-- Twin: in one lane an id is used once: the same act again is answered, and
-- another thing under it gets a word. The same holds of a stored reaction's
-- act, whose id comes from its cause.
def f122Twin : Bool :=
  replies .v3 b0 lane3 [aRow, aRow, aRow'] == [.judged T, .again T, .used] &&
  replies .v3 b0 lane3 (hReact ++ [fired, fired, { fired with ends := [330] }]) ==
    [.judged T, .judged T, .judged T, .again T, .used]
#guard f122Twin

end Machine.Edition2Pairs

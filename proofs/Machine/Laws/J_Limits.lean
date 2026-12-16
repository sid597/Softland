import Machine.LawsDefs
import Machine.Reached
import Machine.NextAct

namespace Machine.Laws

/-! ## J. Limits (laws 49 to 51)

Run 4: the statements are said of the next act at a reached line
(`nextActAt`, `NextAct.lean`) under `Table.v5`, except where law 49 or 51
speaks of the code itself, which reads only the act (said there). -/

/-- Law 49. "The code holds ceilings on one act." An act that starts, ends and
stands on more things than the code's ceiling is never taken, in any state and
for any data. The ceiling on one act is one number here. The law's ceiling on
one turn, and the flood that a door turns away, are outside a judge (K270's
core half, C22: left out).

Said of every state and every table (rule 4): "the code holds" a ceiling on
"one act", so the ceiling reads the act alone, before any state or data. What
an act stands on is the ids it names (law 59: a verdict reads her standing
"from those ids and nowhere else"), so they are counted; run 3's pending P18
mark is dropped, settled by law 59.

Run 5 (law 49 at the sixth pass, 3rd line 3): the law's first sentence did
not move, and this statement keeps its words. Its new sentences are said in
`aRaisedCeilingChangesNoVerdictUnderTheOld` below; "about a tenth of a
second" measures the door's work, which no judge holds. -/
def anActOverTheCeilingIsRefused : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (a : Act),
    t.code.maxAct < a.starts.length + a.ends.length + a.standsOn.length →
    judge t base s a ≠ .taken

/-- The table `t` with its ceiling on one act set to `k`, and nothing else of
it moved: the code of a later release that only raises (or lowers) the
ceiling. -/
def withCeiling (t : Table) (k : Nat) : Table :=
  { t with code := { t.code with maxAct := k } }

/-- Law 49, at the sixth pass (3rd line 3). "The ceilings on one act are set
so that the door's work on one thing is about a tenth of a second. A ceiling
is raised by a new release of the code, and is never lowered while an edition
that took more is read." The core holds one code for a table, so a release is
a second table that differs from the first only in its ceiling
(`withCeiling`). Two things:

1. raised, the ceiling changes no verdict on an act within the old one: an
   act that starts, ends and stands on at most the old ceiling's number of
   things gets, under any higher ceiling, the verdict it got, taken or refused
   and in the same name;
2. so an edition is read the same: from any line, any history folds under the
   raised ceiling to the same line, its state and its record of verdicts
   alike; so every act the edition took is taken when its record is read
   under the raised ceiling.

Run 5, the second mend (stage 3's break, checked in Lean,
`proofs/.lake/scratch/J_Limits/break-raise.lean`): part 2 was said only of a
history whose every act is within the old ceiling. The record of an edition
keeps an act it refused in the code's name (`Line.step` keeps every judged
act), so that hypothesis left out the very records the law protects: the
breaker's history `hRaise` (lane 5, owner 1 alone: a limit of 0 on part 5
standing 16 times on her seat, 17 things, then a row into part 5) reads
`[taken, refused .code, taken]` under 16 and `[taken, taken, refused .limit]`
under 20, so a row the edition took is refused when it is read. Part 2 now
holds of any history. **False on the frozen core** (breaker, checked in Lean;
history `hRaise`, `LawsPairs/J_Limits.lean`, J4), so its prover proves
`_false`; the core's half is the release a verdict reads (`Stamp.edition` is
read by no verdict), the line "mend J · law 49" in `R5/next-edition.md`.

"Never lowered" is a rule on releases, which no judge can hold: with
`anActOverTheCeilingIsRefused`, a lower ceiling refuses in the code's name an
act an earlier edition took (the pairs show one), which is why it is not
lowered while that edition is read. "About a tenth of a second" sets the
number from a measure of the door's work; the core holds no such measure, and
`Table.v5`'s 16 is a session's (a line in `R5/next-edition.md`).

Said of every table, state and line (rule 4): "the code" holds the ceiling and
"a new release of the code" raises it, so it reads the act alone, whatever
state or data a line holds. -/
def aRaisedCeilingChangesNoVerdictUnderTheOld : Prop :=
  (∀ (t : Table) (k : Nat) (base : BaseRecord) (s : State) (a : Act),
    t.code.maxAct ≤ k →
    a.starts.length + a.ends.length + a.standsOn.length ≤ t.code.maxAct →
    judge (withCeiling t k) base s a = judge t base s a) ∧
  (∀ (t : Table) (k : Nat) (base : BaseRecord) (l : Line) (h : List Act),
    t.code.maxAct ≤ k →
    h.foldl (Line.step (withCeiling t k) base) l = h.foldl (Line.step t base) l)

/-- Law 50. "Any one owner sets the lane's limits … A setting above the cap is
kept and not refused." Of the next act at a reached line, under `Table.v5`:

1. the table's data: a limit is started by one owner (law 52's default, not
   T) and sits at level 1, which the limits (levels 2 and 3) never reach;
2. not refused for the cap: the verdict on an act that only sets limits does
   not read the base's cap: a record of the base that differs, at the point
   the act is judged at, only in the cap gives it the same verdict;
3. not refused for its number: an act that names no voice gets the same
   verdict with any other numbers in its starts, so a number above the cap is
   judged as one below it. A voice it names agreed to one exact act (law 53),
   and the judge holds a voice of another against the act's content (law 59,
   "the voices it counts"), so through a voice the number is read, rightly:
   that act is left out here (stage 3's break, `break-number.lean`: owner 4's
   voice for 9 lets 9 through and answers 0 `live`);
4. kept until replaced: when such an act is taken at a reached lane, the
   limit read in its place is the number of its last start, whatever the cap
   (no clamping), and stays so through any later history that starts no limit
   in that place;
5. taken: for every cap `c` and every number `n` above it, there is a reached
   lane under a base whose record holds the cap `c`, whose part already holds
   a row, and whose owner state has at least two seats and asks at least two
   (so one owner is not T), in which one owner who stands on her live
   ownership, naming no voice, sets `n` as that part's limit alone, and is
   taken ("any one owner sets the lane's limits"). After neon (break 15,
   checked in Lean: `judgeM_J`, asking T for a limit in a lane of two owners
   or more, met all five parts, since a lane of one owner was a witness). -/
def aSettingAboveTheCapIsKept : Prop :=
  ((Table.v5.entry .limit).startedBy = .oneOwner ∧ (Table.v5.entry .limit).level = .is 1) ∧
  (∀ (b b' : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    (∀ st ∈ a.starts, st.kind = .limit) → a.ends = [] →
    { policyFor b l.state a with cap := none } = { policyFor b' l.state a with cap := none } →
    judge Table.v5 b l.state a = judge Table.v5 b' l.state a) ∧
  (∀ (b : BaseRecord) (l : Line) (a : Act) (f : Nat → Nat), nextActAt Table.v5 b l a →
    (∀ st ∈ a.starts, st.kind = .limit) → a.ends = [] →
    (∀ i ∈ a.standsOn, ∀ it ∈ l.state.started, it.id = i → it.kind ≠ .voice) →
    judge Table.v5 b l.state
        { a with starts := a.starts.map (fun st =>
            match st.payload with
            | .body (.num m) => { st with payload := .body (.num (f m)) }
            | _ => st) } =
      judge Table.v5 b l.state a) ∧
  (∀ (b : BaseRecord) (l : Line) (a : Act) (n : Nat) (h : List Act), ReachedLane Table.v5 b l →
    (∀ st ∈ a.starts, st.kind = .limit) →
    a.starts.getLast?.map (·.payload) = some (.body (.num n)) →
    Line.answer Table.v5 b l a = .judged .taken →
    (∀ a' ∈ h, a'.place = a.place → ∀ st ∈ a'.starts, st.kind ≠ .limit) →
    ((a :: h).foldl (Line.step Table.v5 b) l).state.limitOf a.place = some n) ∧
  (∀ (c n : Nat), c < n → ∃ (b : BaseRecord) (l : Line) (a : Act) (p : Nat),
    ReachedLane Table.v5 b l ∧ nextActAt Table.v5 b l a ∧
    (policyFor b l.state a).cap = some c ∧
    (∃ r ∈ l.state.started, r.kind = .row ∧ r.place = .part p) ∧
    (∃ i os, ownerState l.state.started = some (i, os) ∧ 2 ≤ os.seats.length ∧ 2 ≤ os.T) ∧
    (∀ i ∈ a.standsOn, ∀ it ∈ l.state.started, it.id = i → it.kind ≠ .voice) ∧
    ownsLive l.state a ∧ a.place = .part p ∧ a.ends = [] ∧
    a.starts.length = 1 ∧ (∀ st ∈ a.starts, st.kind = .limit) ∧
    a.starts.getLast?.map (·.payload) = some (.body (.num n)) ∧
    Line.answer Table.v5 b l a = .judged .taken)

/-- Laws 36, 50, 51 (**pending section L**: "finer counts … and what a limit
may count"). "The code holds no lifetime total for a lane"; "the limit in
force is the lower of the lane's limit and the base's cap at the point the
act is judged at". Three things:

1. of the next act at a reached line, under `Table.v5`: an act is refused in
   a limit's name only by data: a number `n` that is the limit set last in
   its own place or the base's cap at the point it is judged at, and is at
   most each of the two that is set; with neither set there is no `n`, and a
   limit of another part is not read. What is counted against `n` is left to
   section L, but it is no lifetime count (law 51, K270) and counts nothing
   outside the act's part (law 36): `n` is passed by the things that stand
   in that part now (started there and not ended) with the act's own starts.
   A thing started and ended since is not a witness. Said in the statement's
   own words, not by the core's `limitInForce` or `countFor`;
2. the code's own refusal reads nothing that the part holds: a refuser that
   objects in the code's name objects whatever the view (its rows, rules,
   limit and count). Said of every code and every view (rule 4): "the code
   holds no lifetime total" is said of the code, whatever any lane holds;
3. no total by the judge either: there is one reached lane, with no limit in
   a part and under a base with no cap, in which, for every `n`, `n` rows of
   one person into that part are all taken, and `n` gives of hers into that
   part, each ended by her next act, are all taken (`2 * n` verdicts). The
   lane is fixed before `n`, so no number read from it bounds the rows or the
   gives. The gives are there because a total held over things that end
   passes rows alone (stage 3's break, `mutant-total.lean`: a judge that
   refuses in the code's name every give past the `N`th, ended or not, kept
   the statement of rows only).

Run 5: run 4 proved this false of edition 3 (K334: `countHeld` counted what
was started and ended since). The cause map gives it to the core (D11: in
`Table.v5` a limit counts what stands), and the statement keeps its words.
The pending mark stays: section L still lists "what a limit may count" (law
43); the sixth pass names only the first list of fields' one word for it. -/
def theCodeHoldsNoLifetimeTotal : Prop :=
  (∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .refused .limit →
    ∃ n, (l.state.limitOf a.place = some n ∨ (policyFor b l.state a).cap = some n) ∧
      (∀ m, l.state.limitOf a.place = some m → n ≤ m) ∧
      (∀ m, (policyFor b l.state a).cap = some m → n ≤ m) ∧
      n < (l.state.started.filter (fun it =>
            it.place == a.place && !l.state.ended.contains it.id)).length + a.starts.length) ∧
  (∀ (a : Act) (v v' : View) (o : Open) (pol : Policy) (level : Nat) (c : Code),
    refuser a v o pol level c = some .code → refuser a v' o pol level c = some .code) ∧
  (∃ (b : BaseRecord) (l : Line) (p : Nat) (snd : Sender),
    ReachedLane Table.v5 b l ∧ l.state.limitOf (.part p) = none ∧ (∀ k, (b.at k).cap = none) ∧
    (∀ n : Nat, ∃ h : List Act, h.length = n ∧
      (∀ a ∈ h, a.place = .part p ∧ a.sender = snd ∧ a.starts.length = 1 ∧
        ∀ st ∈ a.starts, st.kind = .row) ∧
      (h.foldl (Line.step Table.v5 b) l).verdicts = l.verdicts ++ List.replicate n .taken) ∧
    (∀ n : Nat, ∃ ge : List (Act × Act), ge.length = n ∧
      (∀ g ∈ ge, g.1.place = .part p ∧ g.2.place = .part p ∧ g.1.sender = snd ∧
        g.2.sender = snd ∧ ∃ st, g.1.starts = [st] ∧ st.kind = .given ∧
          g.2.starts = [] ∧ g.2.ends = [st.id]) ∧
      ((ge.flatMap (fun g => [g.1, g.2])).foldl (Line.step Table.v5 b) l).verdicts =
        l.verdicts ++ List.replicate (2 * n) .taken))

end Machine.Laws

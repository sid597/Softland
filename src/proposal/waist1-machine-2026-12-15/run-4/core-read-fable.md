# Run 4, stage 1: the mended core, read by fable

Fable 5.2, 15 December 2026. Read: `git diff d7a609cc -- proofs/Machine/Core.lean proofs/Machine/LawsDefs.lean`
on the working tree at `e0e387c0` (1449 lines of diff), against `proofs/LAWS.md`
at its fifth pass. `R4/cause-map.md` and `R4/mend-report.md` were read after a
first view of the diff was formed. Nothing of the machine was written.

## At the top

- **Changes read: 24.** The 22 causes the mend closes (C1 to C20, C23, C24),
  and two changes the map does not number: owners counted by person
  (`OwnerState.family`, `votersOf`, `personsOf`) and the table `Table.v5`.
- **Breaks: 4.** Checked in Lean: **3** (B1, B2, B3). Worked by hand: **1**
  (B4).
- **By cause:** C1 one (B1), C8 one (B2), C3 one (B3), C5 one (B4).
- **Causes left standing:** C21 and C22, which the map leaves out. C1 stands
  in part: its item half and its agent half are closed only under
  `Table.v5`, and every other guard and statement runs under `Table.v3`,
  where an act still picks its item ids (K283's probe) and two persons can
  still keep one agent (K253). C1's lane half is closed by the check that
  B1 breaks.
- **No guard is passed by a special case.** No definition names an id, a
  person or a history of `Edition3Pairs.lean`. What comes nearest is said
  under C1: the four id rows pass under a table that no other row uses.
- **The runner's two points** are answered at the end: k308Red is the one
  wrong (and what it should check, checked in Lean); making the ids does what
  laws 54 and 59 ask, with four things that follow from it.

**What shows each claim.** "Checked in Lean" is a `#guard` or `#eval` of
`proofs/.lake/scratch/read-fable/Guards.lean` or `Guards3.lean`, run with
`lake env lean` from `proofs/`. The output of the two runs: `Guards.lean`
fails on exactly `b1Red`, `b1bRed`, `b2Red`, `b2bRed` and passes every twin,
`k308Red'`, `k308Twin'` and the three `.v5` guards; `Guards3.lean` fails on
`b3Red` and passes `b3Twin`; `V5V3.lean` passes its one guard. `Read.lean`
beside them holds the evaluations they were written from. Everything else
is by hand from the lines cited.

**Two slips of this reader against `COMMON.md`, rule 11.** `V5V3.lean` (six
lines, under the scratch folder the brief allows) was written by a shell
`printf`, not by the Write tool. The same command wrote a one-line file
`note.txt` in the session's scratchpad under `/tmp`, outside the repository;
it holds the words "scratch only" and was not removed, since no worker runs
`rm`.
Not run by this reader: `lake build`, `Edition3Pairs.lean` (the mender's
count of four red guards is taken from `mend-report.md`), edition 2.

## The breaks

| | Cause | Kind | Law | What the mended core does |
|---|---|---|---|---|
| **B1** | C1 (the lane) | opens a road | 2, 54, 55 | One refused act of a stranger, under her own id made for another lane, sets the line's lane; every later act of everyone is refused `.code`. In a lane not yet made, it stops the maker. |
| **B2** | C8 | off its law (less) | 56, 32 | One unsigned act that starts two keys is taken: for a person who never held a key, and on one leave of the owners. |
| **B3** | C3 | opens a road | 55, 60 | After she ends "agent 9 is hers", agent 9 still makes a lane whose owner she is. C3 lets the base's line reach the `makers` row that makes this so. |
| **B4** | C5 | off its law, by hand | 59 | Which refusal an act gets (`.live` or `.backed`) is read from standing the act does not name. |

### B1. The line's lane is the lane of the first act judged (checked in Lean)

Law 2: "A refused act changes nothing." Law 54: "nobody else can use her
ids." Law 55: "so nobody else can make it first."

`Line.laneOf` (`Core.lean:2301`) is `l.record.findSome? (fun j => if j.act.idOk then j.act.id.lane? else none)`:
the lane of the first act in the record whose id is its sender's own, taken
or refused. `Line.answer` then refuses `.code` every act whose picked id
holds another lane. The record keeps refused acts, so a refused act chooses
the lane.

History: `lane3` (owners A, B, C), no act yet. Person 66, who holds nothing,
sends a row under `.picked (.person 66) 9 1`, standing on A's ownership. It
is refused `.live` and the state is unchanged. A's row `aRow`, taken on its
own, is now refused `.code`, and so is every act under an id of lane 0, for
good. The same act sent first into an empty line refuses the maker's making
act `.code` (X44 in a new form).

Edition 2 took `aRow` after the stranger's act: it had no lane check. The
law refuses nothing here, so this is a road the mend opened.

What the mend could ask: the lane is a fact of the line, not of an act's
claim. In this model, with no lane number on a `Line`, the least change is
that `laneOf` reads taken acts only (a refused act then changes nothing);
the full one waits on "a lane's id made from its maker", which the map
leaves to `next-edition.md`.

### B2. Two keys in one unsigned act (checked in Lean)

Law 56: "her first key by signing in, and any further key signed by a key
she already has. A person who holds no key may add a new first key once the
base's owners allow it, by T". `Edition2Pairs.lean`, F029: "The leave lets
one key through".

`firstKey` (`Core.lean:1845`, new in C8) asks `a.starts.all (fun st => st.kind == .key && …)`
and `!holdsKey` of the state before the act; `.ownKey` (`:1814`) and
`leaveFor` (`:1590`) also read the state before the act, start by start. So
the second key of one act is judged as a first key.

- `bv [twoKeys 4 650 651] == [T]`, and the policy then holds `(4, 44)` and
  `(4, 45)`; in two acts the second is refused
  (`bv [addKey 650 4 44, addKey 651 4 45] == [T, R .backed]`, `Pairs.lean:1610`).
- On one leave given by T, B's unsigned act with two keys is taken.

Edition 2 took both too (its clause let off every sender with no key), so
this is not a road the mend opened: it is what C8's new definition still
leaves of its law. The least change: an unsigned act on keys starts one key
(`a.starts.length == 1` in `firstKey`).

### B3. An agent kept for nobody makes a lane for her (checked in Lean)

Law 55: "A lane is born with one owner: the person who made it, or the
person whose agent made it." Law 60: "'the person whose agent made it'
(law 55) read that fact. Until it is kept for an agent, a lend to that agent
is a lend to someone else's agent."

`mayMake` (`Core.lean:2013`) reads `pol.makers` and never `pol.agents`. C3
adds to `policyOf.makers` a row `(id, agent n, p)` for each lend of a right
to make lanes that stands (`:2398`), and the lend is checked against
`si.agents` only when it is made (`toOwnAgent`, `:1737`).

History, in the base under `.v3`: owner 1 gives person 4 a right to make
lanes; person 4 says agent 9 is hers; she lends the right to agent 9; she
ends "agent 9 is hers". All four are taken. The policy then holds
`makers = [(641, person 4, 4), (672, agent 9, 4)]` and `agents = []`. At
that point of the base, agent 9's making act for a lane whose one owner is
person 4 is taken.

In edition 2 no line of the base reached such a policy (the map, C3: "the
base as a line cannot hold the lend at all"). Now one does. The agent's
standing in a draft it already made is not claimed here: law 55 ends that
standing "when the lend ends or the draft is taken over", and the lend
stands. The least change: for an agent, `mayMake` also asks
`pol.agents.contains (n, s.person)`.

### B4. The word of a refusal reads standing she did not name (by hand)

Law 59: "A verdict reads her standing from those ids and nowhere else".

1. `namesHers` (`Core.lean:1107`) lets a start name a source `i` when
   `(find s.started i).any (seesItem s a.sender.who)`.
2. `seesItem` (`:1004`) is true first of all when
   `s.started.any (fun o => o.kind == .ownership && o.holder == who && !s.ended.contains o.id)`:
   any live ownership of hers in the state, named by the act or not. Its
   other clauses read her rights in the state the same way (`maySee`).
3. So for an act that names no ownership and whose start names another's
   permission as its source: an owner passes `namesHers`, reaches `Backed`
   and is refused `.backed`; one who is no owner is refused `.live`. The
   `hiddenIsMissing` test on `a.ends` (`:2221`) does the same.

Taken or refused is the same in both; only the word differs, and only for
one who may see the item, so nothing hidden is shown. It is the same reading
as ledger row L1 (k309bRed, an unnamed ownership), which the map leaves. Not
checked in Lean.

## One row per change

| Change | Verdict | The law's words, and what was read |
|---|---|---|
| **C1** lane in the id (`ActId.lane?`, `Line.laneOf`, `Line.answer`) | **broken: opens a road (B1)** | 54: "one hash of the sender, the lane and the value she picks". The check is right once the line has a lane; how the line gets it is B1. |
| **C1** item ids (`Id`, `itemId`, `madeStarts`, `Table.idsOf`, `madeIds`) | holds under `.v5`; left standing under `.v3` | 54: "one 16-byte hash of the act's id and the item's index in the act … the same act sent again gives the same ids." See the runner's second point. |
| **C1** agent ids (`AgentId`, `payloadOk .agentOf`) | holds under `.v5`; left standing under `.v3` | 60: "a record under an id not made from her is refused." `a.sender.who == .person n.person`, with `placed` holding the act to her own record. |
| **C2** `handOf`, lend of a hand under `lendMax`, `placed`, `hangsOnEarlier` | holds | 22: "A hand is a permission on that piece, given by T." 24: "lending what one holds to one's own agent or run … comes with holding it." 44. Read against rule 1: the lend's source is in `stood` (hers, named, standing); only a person lends it, only to an agent the base keeps as hers; an agent passes it to nobody; `stands` drops it when the hand ends. A lent hand outlives the end of "agent n is hers" (law 60: "apart from anything she lends"); edition 2 did the same. |
| **C3** `draftPairs`, `draftNamed`, `liveWith`'s outside clause, write and no see, the base's lend of a maker right, `policyOf.makers` | **broken: opens a road (B3)**; the rest holds | 55: "the agent stands in it on its lend in the base". Read against rule 1: an outside id counts only where the act names it and the lane has not started it; it gives `writeOk` and nothing in `stood`, so no give, lend, end or owner power; the two tests of `draftPairs` stay. No see is the map's row L2. Under `.v3` any writer of the draft who starts an item under the number of the base's lend ends the agent's standing (`find started i` is then some): k309Red accepts this, and `.v5` cannot reach it. |
| **C4** holder test in `liveWith`, `viewOf` by named see | holds | 59: "refuses an act that names a right she does not hold". The test lets through hers, an owner state and a voice; every act the table has stands on nothing else. |
| **C5** `namesHers` | **broken, by hand (B4)**; the leak it closes is closed | 59: "refused in the same words as one that names an item that is not there". For `standsOn`, `src`, `replaces` and `ends`, not found and not hers both answer `.live`. |
| **C6** `placed` without the fallback, `vault` and `maker` held by a person | holds | 23: "`:system` owns nothing and holds nothing". 25. |
| **C7** `:system` sends only the door's kinds, through a live way; `mustSign` | holds | 23, 30: "Revoking it stops sign-ins through it from that point on." The way a door act names is the way she signed in by (law 31). |
| **C8** `firstKey` | **broken: off its law (B2)** | 32: "for every act on a person's keys, her first key apart". One who holds no key can no longer end a key unsigned; that half holds. |
| **C9** `Covers.meet`, `Right.meet`, folded `narrowedTo`, `seesPart`, a narrowing of a standing permission | holds | 26: "a narrowed permission keeps its id, and what was lent from it stays, capped to what is left". 35: "A part is read whole." Each narrowing only lowers; covers that do not meet leave nothing. |
| **C10** `released` reads the lend's source | holds | 45: "The release is lent, and ends when the see it was lent from ends." |
| **C11** a lender above sees while she stands | holds | 28, 25: "falls when a lender ends". |
| **C12** `actRoot` in two jobs, `writerOf`, `State.hides` by `it.root` | holds | 43: "For an agent she is the person whose agent it is (law 60), not the person at the root of a lend it uses". 47. An agent kept for nobody is counted to itself, so a person with the right to give gets one more count per such agent she lends to (edition 2 counted them to her). K255 asks exactly this and law 43 does not refuse it; said here so that it is seen. |
| **C13** `Kind.counted` | holds | 19, 43; K218. |
| **C14** narrowing at level 0, the floor in `endLevel` | holds | 19, 20: "still takes acts that only take away: the ending of a permission and the erasing of bytes". A narrowing is neither of the two the law names; the mend reads the class. Ending a narrowing lifts nothing (`narrowedTo` does not read `ended`). |
| **C15** `Sent.acts`, `FixedAct.other`, `stoppedBySent`, `timedOut` | holds | 21: "Any taken act of hers on the fixed path stops the clock". Each pair is of the act's sender, a here, voice, challenge or owner state apart, whose holder `payloadOk` holds to the sender where the setting is on. A begun state's `sent` has no pairs, so items put in by hand stop no clock. |
| **C16** `Act.sent` drops the key, `Body.voiceFor`, `Content.code` | holds | 54: "The digest covers what she sent, without the door's stamps." 32: "it signs the act's digest". By hand: every part of the code is a tag with fields of fixed number or a length with its members, so no code starts another; `Counting` has one value, so its constant 0 loses nothing (`#print Counting`). One-to-one is not proved. |
| **C17** one seat for a person, of a begun state | holds | 18. |
| **C18** a voice is an act of its own | holds | 53. |
| **C19** `Policy.sameFor` holds the agents | holds | 3. |
| **C20** `Learn`, `Line.hersToLearnAt`, `Line.seenByParty` | holds | 36, 40. |
| **C23** `State.sound` asks `hangsOnEarlier` | holds | A stronger hypothesis for the statements, no verdict. |
| **C24** `takesT` holds `keyLeave` | holds | 56: "once the base's owners allow it, by T". See the runner's first point. |
| owners by person (`family`, `votersOf`, `personsOf`) | holds | 18: "Owners are counted by person". |
| `Table.v5` | holds as a table | Its comment's lemma ("An act it takes is one `Table.v3` takes"), which the mend report sends to stage 3 to be proved, is false as worded. Checked in Lean (`V5V3.lean`): B's row that writes the item id 500 after A's row 500 is taken under `.v5` and refused `.live` under `.v3`. The lemma needs "for an act that writes its made ids". |

## The runner's two points

### 1. k308Red: the guard is the one wrong

Law 56 has two sentences. "Her first key by signing in": P15 took B's
meaning of "first" (first ever) with C's road back, and Q14 answered it:
"A person who holds no key may add a new first key once the base's owners
allow it, by T". So:

- D in `aBase3` has signed in (vault entry 97) and never held a key. Her
  key is a first key ever: by signing in, no T. Two frozen guards already
  say so: `Pairs.lean:1609` (`base3 [addKey 650 4 44] == [T]`) and
  `Edition2Pairs.lean` f029Twin ("a person's first key ever needs nobody").
  k308Red asks the opposite of both.
- Where T is asked, it is asked of the owners' act, not of her key. P15, C:
  "one more kind of act for the base's owners". Her new first key is her own
  act, in her record, standing on the leave; no voice names it.
- K308 itself (ledger, `run-3/ledger.md:349`) says "`takesT` leaves out the
  owners' leave for a new first key". The guard read "the leave for a new
  first key" as "a first key".

What it should check (`Guards.lean`, both pass on the mended core; by hand,
`k308Red'` fails on edition 2, whose `takesT` had no `keyLeave` and for
which `isPiece` is false of a kind that sits in a person's record):

```lean
def leave (v : List Id) : Act :=
  { id := own (me 1) 670, sender := me 1 7 (some 11), place := .person 2,
    starts := [{ id := 670, kind := .keyLeave, holder := .person 2, payload := .body .none }],
    standsOn := v }

-- Red: the owners' leave for a new first key takes T.
def k308Red' : Bool := takesT aBase3 (leave [])

-- Twin: D's first key ever takes no T and is taken; A's further key takes
-- none; B's new first key on the leave takes none.
def k308Twin' : Bool :=
  !takesT aBase3 (xKey 4 690) && bv [xKey 4 690] == [T] && !takesT aBase3 (xKey 1 691) &&
  !takesT (runBase .v3 aBase3 ([drop] ++ ac leave)).1.state (addKey 655 2 22)
```

The mender's reading stands. What law 56 leaves of the core's key road is
B2, not k308.

### 2. Made ids: they do what laws 54 and 59 ask

Law 54 does not make an item's id something she sends: it "is" one hash of
the act's id and the index, and R2's word is "derived". A check would refuse
an act for a number the law gives it no way to pick; making gives each item
the one id the law allows, the same on a resend, and none that another can
take first. Law 59 is met as before: the act names what it stands on by
those ids, and not hers and not there both answer `.live`. Four things
follow, none a fault of the choice:

1. **The sent form.** The gate ignores the numbers an act writes for its
   own starts, and `.again` compares the made forms, so two sends that
   differ only in those numbers are one act while "the digest of what was
   sent" differs. Stage 6's act form should give a start no id field.
2. **The record keeps the act as received.** A reader of `j.act.starts`
   reads the written numbers: `Act.named` (`LawsDefs.lean:345`) does, and
   `State.hides` with it. Under `.v5` the statements must read `t.idsOf`.
3. **A voice names one act id (checked in Lean, `Guards.lean`).** An owner
   act states the owner state it starts by its id (law 17), and that id is
   now made from the act's id. Under `.v5`: with both voices the act is
   taken; sent first with one voice it is refused, sent again under its id
   it gets a word (`.used`), and under a new pick it is another content, so
   it is refused and both voices can let nothing through. Under `.v3` the
   same content under a new act id is taken on the same voices. Law 53 says
   a voice is used up by the act it lets through; here a refused owner act
   costs every voice given for it. This is laws 17, 53 and 54 together, not
   the mend: a line for the ledger.
4. **Two tables.** Laws 54 (items) and 60 (the agent's id) hold only under
   `.v5`; the 1340 older guards, the other 42 rows of `Edition3Pairs.lean`
   and the statements run under `.v3`. Which table the frozen core is held
   to, and the builds with it, is to be said at the freeze.

## Recorded (rule 3)

This reader: 24 changes read; 4 breaks, 3 checked in Lean and 1 by hand; by
cause C1 (B1), C8 (B2), C3 (B3), C5 (B4). B1 and B3 are roads the mend
opened; B2 and B4 are what a mended definition still leaves of its law. All
four are in the readers' diff. One person and her agents reach B2 and B3;
B1 needs a second sender; B4 changes no verdict.

## The Lean of each checked break

Whole files: `proofs/.lake/scratch/read-fable/Guards.lean` (B1, B2, k308,
the `.v5` evaluations) and `Guards3.lean` (B3). Each `…Red` fails on the
mended core; each twin passes.

```lean
import Machine.LawsPairs.Fixtures
open Machine Machine.Pairs Machine.LawsPairs

/-! B1. Laws 2, 54, 55 -/

def junk : Act :=
  { id := .picked (.person 66) 9 1, sender := me 66, place := .part 5,
    starts := [{ id := 900, kind := .row, holder := .person 66,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some 101 }],
    standsOn := [101] }
def xBase : BaseRecord := [{ ways := [7], signedIn := [1], makers := [(777, .agent 1, 1)] }]
def xMake : Act :=
  { id := .picked (.agent 1) 0 1, sender := { who := .agent 1, verifier := 7 }, place := .fixed,
    starts := [{ id := 1, kind := .lane, holder := .system, payload := .body .none },
               { id := 2, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := 3, kind := .ownerState, holder := .agent 1,
                 payload := .body (.owners { seats := [⟨2, 1, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }
def aRow9 : Act := { row 510 (me 1) 5 101 4 with id := .picked (.person 1) 9 510 }

-- Red (a): after a stranger's refused act, A's row is answered as without it.
def b1Red : Bool :=
  (run .v3 b0 lane3 [junk]).answer .v3 b0 aRow == (run .v3 b0 lane3 []).answer .v3 b0 aRow
#guard b1Red
-- Red (b): a stranger's refused act in a lane not yet made does not stop its maker.
def b1bRed : Bool := (verdicts .v3 xBase {} [junk, xMake]).getLast? == some T
#guard b1bRed
-- Twin: once the line has taken an act of lane 0, an id of lane 9 is refused `.code`.
def b1Twin : Bool :=
  verdicts .v3 b0 lane3 [aRow] == [T] && verdicts .v3 b0 lane3 [aRow, aRow9] == [T, R .code]
#guard b1Twin

/-! B2. Law 56 -/

def bv (h : List Act) : List Verdict := (runBase .v3 aBase3 h).1.verdicts
def twoKeys (p a b : Nat) : Act :=
  { id := own (me p) (Id.ofNat a), sender := me p, place := .person p,
    starts := [{ id := Id.ofNat a, kind := .key, holder := .person p, payload := .body (.num 44) },
               { id := Id.ofNat b, kind := .key, holder := .person p, payload := .body (.num 45) }] }
def drop : Act := { dropKey with sender := me 2 7 (some 12) }
def leave (v : List Id) : Act :=
  { id := own (me 1) 670, sender := me 1 7 (some 11), place := .person 2,
    starts := [{ id := 670, kind := .keyLeave, holder := .person 2, payload := .body .none }],
    standsOn := v }
def ac (act : List Id → Act) : List Act :=
  [voice 681 1 101 (act []) (some 100) (some 11),
   voice 683 3 103 (act []) (some 100) (some 13), act [681, 683]]

-- Red (a): D, who holds no key, does not get two keys by one unsigned act.
def b2Red : Bool := bv [twoKeys 4 650 651] != [T]
#guard b2Red
-- Red (b): one leave of the owners lets one key through, not two.
def b2bRed : Bool := (bv ([drop] ++ ac leave ++ [twoKeys 2 655 656])).getLast? != some T
#guard b2bRed
-- Twin.
def b2Twin : Bool :=
  bv [addKey 650 4 44, addKey 651 4 45 (some 44)] == [T, T] &&
  bv [addKey 650 4 44, addKey 651 4 45] == [T, R .backed] &&
  bv ([drop] ++ ac leave ++ [addKey 655 2 22]) == [T, T, T, T, T]
#guard b2Twin
```

```lean
import Machine.LawsPairs
open Machine Machine.Pairs Machine.LawsPairs

/-! B3. Laws 55, 60 -/

def mk4 : Act :=
  { id := own (me 1) 641, sender := me 1, place := .person 4,
    starts := [{ id := 641, kind := .maker, holder := .person 4, payload := .body .none }],
    standsOn := [101] }
def lendM : Act :=
  { id := own (me 4) 672, sender := me 4, place := .person 4,
    starts := [{ id := 672, kind := .lent, holder := .agent 9, payload := .body .none,
                 src := some 641, hangs := true }],
    standsOn := [641] }
def unkeep : Act := endOf 673 (me 4) (.person 4) [670]
def kept : Line × BaseRecord := runBase .v3 aBase3 [mk4, agentIsHers 670 4 9, lendM]
def unkept : Line × BaseRecord := runBase .v3 aBase3 [mk4, agentIsHers 670 4 9, lendM, unkeep]
def make9 (n : Nat) : Act :=
  { id := .picked (.agent 9) 0 1, sender := agent 9, place := .fixed, stamp := { base := n },
    starts := [{ id := 1, kind := .lane, holder := .system, payload := .body .none },
               { id := 2, kind := .ownership, holder := .person 4, payload := .body .none },
               { id := 3, kind := .ownerState, holder := .agent 9,
                 payload := .body (.owners { seats := [⟨2, 4, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }

-- Red: once person 4 has ended "agent 9 is hers", agent 9 makes no lane for her.
def b3Red : Bool :=
  unkept.1.verdicts == [T, T, T, T] &&
  (unkept.2.getLast?.map (·.agents)) == some [] &&
  verdicts .v3 unkept.2 {} [make9 (unkept.2.length - 1)] != [T]
#guard b3Red
-- Twin: while the base keeps agent 9 as hers, it makes the lane.
def b3Twin : Bool := verdicts .v3 kept.2 {} [make9 (kept.2.length - 1)] == [T]
#guard b3Twin
```

/-!
# The machine under the laws of Waist 1 — the core

`proofs/MACHINE.md`, sections 3 to 9, as computable Lean. Definitions only:
the statements are in `Machine/Statements.lean`, their test pairs in
`Machine/Pairs.lean`. No library is used.

Every line here is a session's. `proofs/LAWS.md` is the authority. Where a
definition follows a question of `proofs/PASS-3.md` the comment carries its
number, **(P n)** or **(L n)**, and the law that answers it if one does.
P15, P16 and L20 to L26 are not answered; "section L" names a matter that
`LAWS.md` lists as open; "step 0: law n" names a law that the check of the
laws against Sid's words failed (`run-2/check-laws-v3.md`).

A line is a growing list of acts. An act that arrives under an id the line
already holds is answered and not judged (law 54). Any other act is judged
once, at the later of its own stamp and what its place has reached. It is
taken when `Live`, `Backed` and `Allowed` hold. A taken act starts items, ends
ids and moves its place's clock. A refused act uses up its id and changes
nothing else. The rest is one table of kinds.

**Changed 15 December 2026 for the third pass of the laws** (`LAWS.md` as
committed in `a1bb6a51`, "v3"). `Table.v3` is the table of those laws and
names every field. `Table.page` is the value it was, the laws before the third
pass: every field added for the third pass is off unless a table names it.
-/

namespace Machine

/-! ## Stamps (§2) -/

/-- An id of an item. -/
abbrev Id := Nat

/-- A stamp: base point and rules edition; `time` is the door's time, read
only on the fixed path. -/
structure Stamp where
  base : Nat := 0
  edition : Nat := 0
  time : Nat := 0
deriving DecidableEq, Repr, Inhabited

/-- "Later of", coordinate by coordinate. -/
def Stamp.later (a b : Stamp) : Stamp :=
  ⟨max a.base b.base, max a.edition b.edition, max a.time b.time⟩

/-- `a` is at or before `b` in every coordinate. -/
def Stamp.le (a b : Stamp) : Prop :=
  a.base ≤ b.base ∧ a.edition ≤ b.edition ∧ a.time ≤ b.time

/-! ## Winning families (§2 "W", §9) -/

/-- A winning family: the owners who vote, and which sets of them win. The
voters of a lane are its ownership ids. -/
structure Family where
  owners : List Nat
  wins : List Nat → Bool

/-- The weight of the members of `S`, each counted once. -/
def weightOf (ws : List (Nat × Nat)) (S : List Nat) : Nat :=
  (ws.filter (fun w => S.contains w.1)).foldl (fun n w => n + w.2) 0

/-- The weighted instance (law 17): a set wins when its weights reach `T`. -/
def Family.weighted (ws : List (Nat × Nat)) (T : Nat) : Family :=
  ⟨ws.map (·.1), fun S => decide (T ≤ weightOf ws S)⟩

/-- Silence (§9): removing `out` leaves R. The winning sets are those of the
family that lie inside R, with R itself added. -/
def Family.silence (F : Family) (out : List Nat) : Family :=
  let R := F.owners.filter (fun o => !out.contains o)
  ⟨R, fun S => F.wins (S.filter R.contains) || R.all S.contains⟩

/-- Law 21's own rule for the same removal: the weights of those who remain,
against the lower of `T` and their total weight. -/
def Family.pageRule (ws : List (Nat × Nat)) (T : Nat) (out : List Nat) : Family :=
  let rest := ws.filter (fun w => !out.contains w.1)
  Family.weighted rest (min T (weightOf rest (rest.map (·.1))))

/-- The blockers of a winning family (the dual game): a set blocks when the
owners outside it cannot win. No check of the judge reads it. It is the math
of "who could then block every change" (`LAWS.md`, section L). -/
def Family.blockers (F : Family) : Family :=
  ⟨F.owners, fun B => !F.wins (F.owners.filter (fun o => !B.contains o))⟩

/-- The blockers of a weighted family, as a number: a set blocks when its
weight reaches the whole weight less `T`, plus 1. -/
def blockersT (ws : List (Nat × Nat)) (T : Nat) : Nat :=
  weightOf ws (ws.map (·.1)) - T + 1

/-! ## Parties, places, rights -/

/-- Who holds or sends. Outside agents and runs are `agent`; a stored
reaction, which the core's runner sends for (law 42), is `reaction`. All three
only borrow (law 25). `system` is the name the software writes under
(law 23). -/
inductive Party where
  | person (n : Nat)
  | agent (n : Nat)
  | system
  | reaction (n : Nat)
deriving DecidableEq, Repr, Inhabited

def Party.isReaction : Party → Bool
  | .reaction _ => true
  | _ => false

def Party.isPerson : Party → Bool
  | .person _ => true
  | _ => false

/-- A place. In a lane: a part, or the fixed path (laws 7, 57). In the base
also the policy and one person's record, which are kinds of their own and not
parts (law 56). Every act has one.

**L22, step 0: law 57.** Law 57 gives an act a part or the fixed path, law 56
says that the policy and a person's keys are not parts, and law 32 asks a key
signature on the base's fixed path, which a first key cannot have. The two
places of the base are this session's, until L22 is answered. -/
inductive Place where
  | part (n : Nat)
  | fixed
  | policy
  | person (p : Nat)
deriving DecidableEq, Repr, Inhabited

/-- The person whose record a place is. -/
def Place.owner? : Place → Option Party
  | .person p => some (.person p)
  | _ => none

/-- The digest of what an act says (law 54), as a permission that covers one
exact act holds it (law 29). The model has no hash: the digest is the content
written out flat (`Content.digest`), so it refers to none of the core's types
and two contents have one digest exactly when they are written alike. -/
structure Digest where
  flat : String
deriving DecidableEq, Repr

/-- What a permission covers (law 29): one value. A part by default; one exact
act is one value of it, held as the part the act sits in and the digest of
what it says. Whether the act's id is covered too is not said: here it is not
(the less pinned). -/
inductive Covers where
  | part (n : Nat)
  | exact (part : Nat) (digest : Digest)
deriving DecidableEq, Repr

instance : OfNat Covers n := ⟨.part n⟩
instance : Coe Nat Covers := ⟨.part⟩

/-- The part a cover lies in. -/
def Covers.partOf : Covers → Nat
  | .part n => n
  | .exact n _ => n

/-- `c` is no wider than `d`: the same part, and one exact act is within its
part and within itself. -/
def Covers.within : Covers → Covers → Bool
  | .part n, .part m => n == m
  | .exact n _, .part m => n == m
  | .exact n x, .exact m y => n == m && x == y
  | .part _, .exact _ _ => false

/-- A right on one part: see and write are separate (law 29); `give` is the
right to give it to a person (law 24). **Fourth pass, law 29**: what it covers
is one value, a part or one exact act in a part. -/
structure Right where
  covers : Covers
  see : Bool := false
  write : Bool := false
  give : Bool := false
deriving DecidableEq, Repr

/-- The part a right is on. -/
def Right.part (r : Right) : Nat := r.covers.partOf

/-- `r` is no wider than `s`. -/
def Right.within (r s : Right) : Bool :=
  r.part == s.part && (!r.see || s.see) && (!r.write || s.write) && (!r.give || s.give) &&
    r.covers.within s.covers

/-! ## Act ids (law 54) -/

/-- The id of an act: its sender, and a value. A person, an agent or a run
picks the value; for a stored reaction the value is the id of the act that
fired it (law 42), so one cause gives one act of one reaction. In the store
the id shows no sender and no position (law 54); here it is kept in two halves
so that the gate's check of the sender's half can be written. A lane's id is
the id of the act that made it (law 55).

**Fourth pass, law 54.** A picked id holds the lane too: "one hash of the
sender, the lane and the value she picks". Two acts on two lanes never share
an id, so neither do two firings of one stored reaction from two such causes.
A caused id takes its lane from its cause. -/
inductive ActId where
  | picked (sender : Party) (lane : Nat) (value : Nat)
  | caused (sender : Party) (cause : ActId)
deriving DecidableEq, Repr

instance : Inhabited ActId := ⟨.picked .system 0 0⟩

/-- The sender's half of an id. -/
def ActId.sender : ActId → Party
  | .picked s _ _ => s
  | .caused s _ => s

/-! ## Kinds, payloads, items (§3) -/

/-- The kinds of item: the rows of the table of §11. -/
inductive Kind where
  | row | given | lent | hold
  | rule | limit | setting
  | ownership | ownerState | lane
  | voice | challenge | here
  | globalRule | key | signInWay | cap | vault
  -- added for the third pass
  | release      -- law 45: lets a stored reaction write outside the part its cause sat in
  | hand         -- law 22: a piece of the base's policy, handed by T
  | lendMax      -- law 44: the longest chain of lends, a number of the base's policy
  | lanesBy      -- law 55: who may make a lane, a setting of the base's policy
  | maker        -- law 55: a person's right to make lanes, given in the base
  -- added for the fourth pass
  | agentOf      -- law 60: "agent n is hers", in her own record; its holder is the agent
  | keyLeave     -- law 56: the owners' leave for one person to add a new first key
  | narrowing    -- law 26: names a permission by `src` and says the right left of it
deriving DecidableEq, Repr

/-- A fact row has three states (law 38). -/
inductive RowVal where
  | value (n : Nat)
  | hide
  | inherit
deriving DecidableEq, Repr

/-- What "stale" means for a row that names another (law 39). `latest`: the
named row is the latest of its cell (the default). `notReplaced`: no row names
it yet. `allLive`: it is the only row since the last replacing write. `never`:
a row that names another is never stale. By law 39 the meaning is a rule of
the part, as data (**P5**, answer 3). -/
inductive Stale where
  | latest | notReplaced | allLive
  | never
deriving DecidableEq, Repr

/-- A stored rule can only refuse (law 13). `valueAtMost` looks only at the
act. `rowsAtMost` reads its part on every act. `bigRowsAtMost over n` reads
its part only on a row whose value is over `over`: it is the form that tells
answer 13 from call 4. `stale` is law 39's rule of a part. -/
inductive Rule where
  | valueAtMost (n : Nat)
  | rowsAtMost (n : Nat)
  | bigRowsAtMost (over n : Nat)
  | stale (m : Stale)
deriving DecidableEq, Repr

/-- One seat of an owner state: the ownership's id, its person, her weight. -/
structure Seat where
  id : Id
  person : Nat
  weight : Nat
deriving DecidableEq, Repr

/-- How an owner state counts voices (law 17). One value today: weights
against T. -/
inductive Counting where
  | weights
deriving DecidableEq, Repr

/-- A kind of taken act of hers on the fixed path (law 21). -/
inductive FixedAct where
  | here | voice | challenge | ownerAct | close | takeBack
deriving DecidableEq, Repr

/-- Law 21's default: every taken act of hers on the fixed path stops her
clock. -/
def FixedAct.all : List FixedAct := [.here, .voice, .challenge, .ownerAct, .close, .takeBack]

/-- The owner state, as an owner act states it whole (law 17). **Fourth pass,
law 17**: it also holds how voices are counted, law 53's three voice defaults
and what stops a challenged owner's clock (law 21), each as a value of the
lane, with the law's default. -/
structure OwnerState where
  seats : List Seat
  T : Nat
  timer : Option Nat := none
  signatures : Bool := false
  counting : Counting := .weights
  /-- Law 53: a voice is dead once the owner state it was given under is
  replaced. -/
  voiceDiesWithState : Bool := true
  /-- Law 53: its holder can take a voice back. -/
  voiceTakenBack : Bool := true
  /-- Law 53: a voice can be lent (sent by an agent on a lend from her
  ownership). -/
  voiceLent : Bool := false
  /-- Law 21: which of her taken acts on the fixed path stop her clock. -/
  stops : List FixedAct := FixedAct.all
deriving DecidableEq, Repr

/-- The winning family of an owner state, over its ownership ids. -/
def OwnerState.family (os : OwnerState) : Family :=
  Family.weighted (os.seats.map (fun s => (s.id, s.weight))) os.T

/-- What an item holds, a voice apart. -/
inductive Body where
  | none
  | right (r : Right)
  | row (v : RowVal) (digest : Option Nat := none) (basedOn : Option Id := none)
  | owners (os : OwnerState)
  | rule (r : Rule)
  | num (n : Nat)
  | person (p : Nat)
  | piece (k : Kind)
deriving DecidableEq, Repr

/-- An item as an act starts it: id, kind, holder, slot, payload, the id it
came from (`src`), whether it hangs on that id, and the item of its slot that
it names as the latest (`replaces`, §7). -/
structure StartOf (β : Type) where
  id : Id
  kind : Kind
  holder : Party
  payload : β
  slot : Option (Nat × Nat) := none
  src : Option Id := none
  hangs : Bool := false
  replaces : Option Id := none
deriving DecidableEq, Repr

/-- What a voice agrees to (law 53, §8): the act's place, what it starts and
what it ends. -/
structure Content where
  place : Place
  starts : List (StartOf Body)
  ends : List Id
deriving DecidableEq, Repr

/-- A payload: a body, or for a voice what it agrees to and, apart from that,
the owner state it is given under (law 53). -/
inductive Payload where
  | body (b : Body)
  | names (c : Content) (under : Option Id)
deriving DecidableEq, Repr

abbrev Start := StartOf Payload

/-- A started item: what the act said, with the act's place and the point it
was judged at. -/
structure Item extends StartOf Payload where
  place : Place
  stamp : Stamp := {}
  /-- Law 26 (fourth pass): who gave or lent a permission, the permission it
  was given from, and the one it is lent from. The gate writes them. What a
  lend keeps as "given from" is not said; here it keeps none. -/
  giver : Option Party := none
  givenFrom : Option Id := none
  lentFrom : Option Id := none
  /-- Law 43: the root person the act that started it is counted to. The gate
  writes it. -/
  root : Party := .system
deriving DecidableEq, Repr

/-- A taken act on the fixed path, as the clock reads it (law 21): who sent
it, what it ended, and how many items the line had started before it. What the
act started is in `started`. The kind of act is not kept: the clock draws it
when it reads. -/
structure Sent where
  who : Party
  ends : List Id
  before : Nat
deriving DecidableEq, Repr

/-- What the three functions read (§3), each a fold of the taken acts: the
three components and, since the fourth pass, `sent`, the taken acts on the
fixed path as the clock reads them (law 21). The record of the acts the line
has judged is in `Line`: the step reads it before any of the three functions,
and none of them reads it. -/
structure State where
  started : List Item := []
  ended : List Id := []
  reached : List (Place × Stamp) := []
  /-- **Fourth pass, law 21.** The taken acts on the fixed path, as the clock
  reads them: a fold of the taken acts, as the three above are. -/
  sent : List Sent := []
deriving DecidableEq, Repr

/-! ## An act (§4) -/

/-- The sender with her sign-in outcome (law 31), and the key she signs with
where the place asks. No check reads `signedAt`: §5 reads the base at the
judging point. -/
structure Sender where
  who : Party
  verifier : Nat := 0
  signedAt : Nat := 0
  key : Option Nat := none
deriving DecidableEq, Repr

/-- The cause that the core's runner stamps on an act it sends for a stored
reaction (laws 42, 44, 45): the id of the act that fired the reaction, the
place that act sat in, and how long the chain of causes is, this act counted.
`place` is `none` when the act that fired it sits in another lane.

**L26.** What the stamp holds is this session's choice. Where the cause is in
the same line the step checks the stamp against the record. Across lanes no
gate can (law 3), and the stamp is believed as a door's is. What is not
believed is the release: an act whose cause sits elsewhere has to stand on
one (`caused`). -/
structure Cause where
  act : ActId
  place : Option Place
  depth : Nat
deriving DecidableEq, Repr

structure Act where
  id : ActId
  sender : Sender
  place : Place
  stamp : Stamp := {}
  starts : List Start := []
  ends : List Id := []
  standsOn : List Id := []
  /-- A person, an agent or a run sends an act with no cause (law 42). -/
  cause : Option Cause := none
deriving DecidableEq, Repr

/-- The length of the chain of causes that ends at an act. -/
def Act.depth (a : Act) : Nat := (a.cause.map (·.depth)).getD 0

/-- What was sent: the act without what the door stamps on it (law 5). The
line keeps a digest of it beside the id (law 54); the model keeps it whole, so
two things under one id are the same thing exactly when these are equal. Which
fields the digest covers is not said by a law: here it leaves out the stamp
and the sign-in outcome, which the door adds. -/
def Act.sent (a : Act) : Act :=
  { a with stamp := {}, sender := { a.sender with verifier := 0, signedAt := 0 } }

/-- The id is the sender's own (law 54): its first half is who sent the act;
its value is one she picked or, for an act with a cause, that cause. -/
def Act.idOk (a : Act) : Bool :=
  a.id.sender == a.sender.who &&
    (match a.cause, a.id with
     | none, .picked _ _ _ => true
     | some c, .caused _ x => x == c.act
     | _, _ => false)

/-- The verdict, with the function or refuser that refused. `policy` is the
base's policy on the making of a lane (law 55). -/
inductive Why where
  | live | backed | code | close | limit | rule
  | policy
deriving DecidableEq, Repr

inductive Verdict where
  | taken
  | refused (why : Why)
deriving DecidableEq, Repr

/-- What a line says to an act that arrives (law 54). `judged`: the id is new
to the line, and the act is judged now, once. `again`: the same act under an
id the line holds; it is answered with the verdict that was kept and is not
judged. `used`: another thing under an id the line holds; it gets this word
and changes nothing. -/
inductive Answer where
  | judged (v : Verdict)
  | again (v : Verdict)
  | used
deriving DecidableEq, Repr

/-! ## The table of kinds (§11) — plain data -/

/-- Who backs the start of an item. -/
inductive Starter where
  | write            -- the sender's write on the part
  | give             -- the sender's right, with the right to give
  | lend             -- the sender's right
  | upload           -- the upload, with its row
  | oneOwner         -- any one owner
  | ownerAct         -- only inside an owner act
  | winning          -- W of the owner state
  | winningOrWrite   -- W, or a write on the part (law 22 read with law 28, before the third pass)
  | winningOrHanded  -- W, or whoever W handed that piece to (law 22)
  | herself          -- the owner herself
  | door             -- the door
  | nobody           -- not on the page
  | making           -- the making of a lane (law 55)
  | ownKey           -- the person herself, for her own key (law 56)
  | ownRecord        -- the person whose record the place is (law 60)
  | mayEnd           -- one who may end the permission it names (law 28)
deriving DecidableEq, Repr

/-- Who may end an item by name. -/
inductive Ender where
  | holder
  | giverByName      -- its giver, while she holds a right that covers it (law 28 before the third pass)
  | giverById        -- its giver, while the id she gave from is live (laws 26, 28)
  | lenderAbove
  | oneOwner
  | winning
  | ownerAct
  | handed           -- whoever W handed that piece of the policy to (law 22)
  | recordOwner      -- the person whose record it sits in (law 60)
deriving DecidableEq, Repr

/-- How long an item lasts. `untilReplaced` items sit in a slot. -/
inductive Lasts where
  | once | whileSource | untilReplaced | mark
deriving DecidableEq, Repr

/-- Whether a start into a slot names the item it found latest (§7).
`mustUnlessEmpty` is on no page: it is the core before the mend of 15
December, where a start into an empty slot named nothing. -/
inductive Naming where
  | must | may | never
  | mustUnlessEmpty
deriving DecidableEq, Repr

/-- Where a kind sits (§11): on the fixed path (law 17), on a part (law 34),
or in the base in the policy or in its holder's own record (law 56, **L22**).
`anywhere` is on no page: it is the core before the mend, where the sender
chose the place. -/
inductive Sits where
  | fixed | part
  | anywhere
  | policy | person
deriving DecidableEq, Repr

/-- Whether a kind that sits there may be started at this place. -/
def Sits.admits : Sits → Place → Bool
  | .fixed, .fixed => true
  | .part, .part _ => true
  | .anywhere, _ => true
  | .policy, .policy => true
  | .person, .person _ => true
  | _, _ => false

/-- A level, or for a voice "the level of the act it names". -/
inductive Lvl where
  | is (n : Nat)
  | named
deriving DecidableEq, Repr

/-- One row of the table. -/
structure Entry where
  startedBy : Starter := .nobody
  sits : Sits := .part
  level : Lvl := .is 3
  lasts : Lasts := .once
  naming : Naming := .never
  endedBy : List Ender := []
  endLevel : Nat := 0
  baseOnly : Bool := false
deriving DecidableEq, Repr

/-- How many owners an owner power takes (law 52): one alone, or voices that
reach T. A number of another size for each power is open (section L). -/
inductive Power where
  | one | T
deriving DecidableEq, Repr

/-- The code's constants (law 49), and how it counts owners (**L4**: law 18). -/
structure Code where
  maxAct : Nat := 16
  perPerson : Bool := true
  /-- An act starts at most one item into a slot, and every owner state it
  starts is checked. Off is on no page: it is the core before the mend of 15
  December, which checked the first owner state alone. -/
  eachStart : Bool := true
  /-- **L20.** An act that starts nothing and ends nothing is refused. No law
  says it; off, anyone who has signed in moves a place's clock. -/
  refuseEmpty : Bool := false
  /-- Law 13, answer 13 (**P10**). A rule reads its part through what the
  sender may see: it refuses her only on an act on which it reads the part.
  Off is call 4: a rule that reads its part refuses every sender who cannot
  see it. -/
  rulesBySee : Bool := false
  /-- Law 9, stated (**P13**). A global rule looks only at the act: it is
  given no rows, and the base stores none that reads a part. -/
  globalByAct : Bool := false
  /-- Law 44: the longest chain of causes. Read only where `Table.causes` is
  on. **Section L** leaves the number open ("the mechanisms for laws 43 and
  44"): the statements are said for every value of it, and the one in
  `Table.v3` is a session's. -/
  maxCauses : Nat := 0
deriving DecidableEq, Repr

/-- The table: one entry for each kind, and the readings of the laws that the
machine has to fix. `Table.v3` is the laws of the third pass; `Table.page` is
the laws before it.

Law 52's list is a column of this table and has no rule behind it: the entry
of a kind says `oneOwner` or `winning` for who starts it and who ends it, and
`ownerGive` holds the one power that is not the start or the end of a kind. -/
structure Table where
  kinds : List (Kind × Entry)
  code : Code := {}
  /-- Law 39 (**P5**). What "stale" means. Before the third pass it is a check
  of `Live`. With `staleIsARule` it is the default rule of a part, which the
  code holds only until stored rules run, and a part's own rule replaces
  it. -/
  stale : Stale := .latest
  /-- **P2.** Every T-act stands on the owner state, and its voices are signed
  where signatures are on. Off: only the owner act names the state, and only
  voices on the owner act and the close are signed (law 17's fixed path before
  the third pass). Law 53 ties a voice to its owner state by keeping the two
  together (`voiceKeepsState`), so `Table.v3` has this off. -/
  tActsOnState : Bool := true
  /-- **L1** (laws 3, 30, 32). Sign-in ways and keys are read at the judging
  point. Off: at the act's own base point. -/
  signInAtJudging : Bool := true
  /-- **L2** (law 7). The base judges its own acts at their own position. -/
  baseAtOwnPosition : Bool := true
  /-- **P4** (law 21). Any voice of hers answers a challenge. Off: only her
  voice on an owner act. -/
  anyVoiceAnswers : Bool := true
  /-- **L17** (law 47). The writer of uploaded bytes is the root person. -/
  holdOfRoot : Bool := true
  /-- **L6** (law 44). The code's ceiling on a chain of lends. The number in
  force is the lower of it and the number in the base's policy; with no
  ceiling there is no maximum. The ceiling in `Table.v3` is a session's. -/
  maxChain : Option Nat := some 8
  /-- Not on any page: limits count things held, not acts. A variant for the
  third hypothesis of the level-0 lemma (§6). -/
  countHeld : Bool := false
  /-- Not on any page: a writer who cannot see is judged at her own stamp
  (P1, option B). A variant for the fourth hypothesis of the level-0 lemma. -/
  blindAtOwnStamp : Bool := false
  -- Added for the third pass. Each is off in `Table.page`.
  /-- Law 54 (answer 8). The line reads its record of act ids before it
  judges: an act whose id is not its sender's own is refused, and an act under
  an id the line holds is answered and not judged. -/
  idsOnce : Bool := false
  /-- Laws 42, 44, 45 (**L26**). The cause that the core stamps is checked:
  only a stored reaction carries one, the chain is no longer than the maximum,
  and the act sits in the place of its cause unless it stands on a release. -/
  causes : Bool := false
  /-- Law 39 (answer 3). "Stale" is a refuser of rows in `Allowed`, at the
  reach of rules, and no longer a check of `Live`. -/
  staleIsARule : Bool := false
  /-- Law 20 (answer 12, **L23**). A closed lane takes a removal by silence,
  and the voices for one. -/
  closedTakesSilence : Bool := false
  /-- Law 55 (answer 6). A line with nothing on its fixed path is a lane that
  is not made yet: it takes a making act, which the base's policy judges. -/
  lanesAreMade : Bool := false
  /-- Law 32 (answers 1 and 2). Every act on the fixed path is signed where
  signatures are on, an "I am here" and a challenge among them. -/
  signFixed : Bool := false
  /-- Law 53. A voice is kept with the owner state it was given under, apart
  from what it agrees to: it names that state, and the gate refuses it unless
  that state is the current one. Off: the state is part of what the voice
  names (§8 before the third pass). -/
  voiceKeepsState : Bool := false
  /-- Law 53, the first of its three defaults: a voice is dead once the owner
  state it was given under is replaced. Read only with `voiceKeepsState`. The
  other two defaults are the voice's row in `kinds`: `endedBy` holds its
  holder (she can take it back), and `startedBy` is `herself` (it cannot be
  lent). All three may become settings of the owner state (section L). -/
  voiceDiesWithState : Bool := false
  /-- Law 52: giving a permission from an ownership. One owner alone by
  default. **Step 0: law 52** (law 28 says this as a rule). -/
  ownerGive : Power := .one
  /-- Law 24: "nobody raises her own standing". A give is to another party,
  never to its own sender. A give stands on its own (law 26), so a copy that
  she gave herself would outlive the permission she made it from, and the
  person who gave her that one could no longer end it (law 28). Off, as before
  the third pass, she may. -/
  noSelfGive : Bool := false
  /-- **P15.** Law 56 gives a person her first key by signing in. On: "first"
  means first ever, the stricter reading, taken until P15 is answered. Off:
  signing in gives a key whenever she holds none. -/
  firstKeyEver : Bool := false
  /-- **Step 0: law 21.** What was put to Sid: any taken act of hers on the
  fixed path answers a challenge. Off is the law as written: an "I am here" or
  a voice. On, her own challenge of another answers too (open in section L).
  An owner act or a close that she sends leaves no item of hers in the three
  components, so the model cannot count those. -/
  anyFixedActAnswers : Bool := false
  -- Added for the fourth pass. Each is off in `Table.page`.
  /-- Law 52: the owner act, the close, a change to the base's policy, the
  handing of a piece of it and the revoking of another's key take T in the
  code, whatever the table's row says. -/
  tInCode : Bool := false
  /-- Law 7: a base point counts the base's taken acts that changed its policy
  or a person's record. Off: every act of the base makes one. -/
  pointsOnChange : Bool := false
  /-- Law 21 with law 17: what stops a challenged owner's clock is the owner
  state's `stops`, and not `anyVoiceAnswers`/`anyFixedActAnswers`. -/
  stopsBySetting : Bool := false
  /-- Laws 21, 26: a challenge is against one ownership. Only what came after
  the start of her present ownership counts against her. -/
  challengesOwnership : Bool := false
  /-- Laws 35, 36, 40: an id she ends that she may not see is refused as an id
  that does not exist. -/
  hiddenIsMissing : Bool := false
  /-- Law 20: a closed lane takes an owner act that only switches the silence
  timer on, and the voices for one. -/
  closedTakesTimerOn : Bool := false
deriving DecidableEq, Repr

/-- The entry of a kind. A kind with no row is "not on the page". -/
def Table.entry (t : Table) (k : Kind) : Entry :=
  match t.kinds.find? (fun e => e.1 == k) with
  | some e => e.2
  | none => {}

/-- The meaning of "stale" that `Live` checks: none, where it is a rule of the
part (law 39). -/
def Table.staleInLive (t : Table) : Stale :=
  if t.staleIsARule then .never else t.stale

/-! ## Folds of the three (§3) -/

def find (started : List Item) (i : Id) : Option Item :=
  started.find? (fun it => it.id == i)

/-- The items of one slot, in order. -/
def slotItems (started : List Item) (k : Kind) (pl : Place) (sl : Option (Nat × Nat)) :
    List Item :=
  started.filter (fun it => it.kind == k && it.place == pl && it.slot == sl)

/-- A slot's value is its latest item (§7). -/
def isLatest (started : List Item) (it : Item) : Bool :=
  ((slotItems started it.kind it.place it.slot).getLast?.map (·.id)) == some it.id

/-- The rows of a cell since its last replacing write (§7). -/
def liveRows (rows : List Item) : List Item :=
  (rows.reverse.takeWhile (fun r => r.replaces.isNone)).reverse ++
    (match rows.reverse.find? (fun r => r.replaces.isSome) with
     | some r => [r]
     | none => [])

/-- The current owner state, with its id. -/
def ownerState (started : List Item) : Option (Id × OwnerState) :=
  match (started.filter (fun it => it.kind == .ownerState)).getLast? with
  | some it =>
    (match it.payload with
     | .body (.owners os) => some (it.id, os)
     | _ => none)
  | none => none

/-- The base is the line with no lane item: it has no "open" to end. -/
def isBase (started : List Item) : Bool :=
  !started.any (fun it => it.kind == .lane)

/-- A line with nothing on its fixed path: a lane that is not made yet
(law 55). The base is never one: whoever deploys names its first owner
(law 23). -/
def unmade (started : List Item) : Bool :=
  !started.any (fun it => it.kind == .lane || it.kind == .ownerState)

/-- The line is the base, where lanes are made by an act. -/
def inBase (t : Table) (started : List Item) : Bool :=
  isBase started && !(t.lanesAreMade && unmade started)

/-- An id's chain is live: it is started and not ended, and so is every id it
hangs on, up its chain. `fuel` bounds the walk. -/
def chainLive (started : List Item) (ended : List Id) : Nat → Id → Bool
  | 0, _ => false
  | fuel + 1, i =>
    match find started i with
    | none => false
    | some it =>
      !ended.contains i &&
        (!it.hangs ||
          (match it.src with
           | some j => chainLive started ended fuel j
           | none => false))

/-- What "started and not ended" means for an id an act stands on: a slot
item is live while it is the latest of its slot; any other while its chain
is live. -/
def stands (started : List Item) (ended : List Id) (i : Id) : Bool :=
  match find started i with
  | none => false
  | some it =>
    if it.slot.isSome then isLatest started it
    else chainLive started ended (started.length + 1) i

/-- The ids strictly above `i`: `hangOnly` follows only the ids it hangs on;
otherwise every id it came from. -/
def ancestors (started : List Item) (hangOnly : Bool) : Nat → Id → List Id
  | 0, _ => []
  | fuel + 1, i =>
    match find started i with
    | none => []
    | some it =>
      if hangOnly && !it.hangs then []
      else
        (match it.src with
         | some j => j :: ancestors started hangOnly fuel j
         | none => [])

/-- `i` hangs, through one lend or more, on `x`. -/
def hangsUnder (started : List Item) (i x : Id) : Bool :=
  (ancestors started true (started.length + 1) i).contains x

/-- The length of the chain of lends that ends at `i`. -/
def chainLength (started : List Item) (i : Id) : Nat :=
  (ancestors started true (started.length + 1) i).length

/-- The holder at the top of the chain of lends of `i` (§2 "root person"). -/
def rootHolder (started : List Item) : Nat → Id → Option Party
  | 0, _ => none
  | fuel + 1, i =>
    match find started i with
    | none => none
    | some it =>
      if it.hangs then
        (match it.src with
         | some j => rootHolder started fuel j
         | none => none)
      else some it.holder

/-- The right an item gives on a place. An ownership gives every right on
every part of its lane (law 28). No right reaches the fixed path, the base's
policy or a person's record (law 56). -/
def rightOn (it : Item) (pl : Place) : Option Right :=
  match pl with
  | .part p =>
    if it.kind == .ownership then some ⟨p, true, true, true⟩
    else if it.kind == .given || it.kind == .lent then
      (match it.payload with
       | .body (.right r) => if r.part == p then some r else none
       | _ => none)
    else none
  | _ => none

/-- The lower of two rights on one part. -/
def Right.meet (r s : Right) : Right :=
  { r with see := r.see && s.see, write := r.write && s.write, give := r.give && s.give }

/-- A permission as its latest narrowing leaves it (law 26). -/
def narrowedTo (started : List Item) (it : Item) (r : Right) : Right :=
  match (started.filter (fun n => n.kind == .narrowing && n.src == some it.id)).getLast? with
  | some n =>
    (match n.payload with
     | .body (.right x) => r.meet x
     | _ => r)
  | none => r

/-- The right an item gives on a place now: its own, as narrowed, and for a
lend capped to what is left of each permission above it (laws 25, 26). -/
def rightNow (started : List Item) (it : Item) (pl : Place) : Option Right :=
  (rightOn it pl).map (fun r =>
    (ancestors started true (started.length + 1) it.id).foldl (fun acc j =>
      match find started j with
      | some x =>
        (match rightOn x pl with
         | some xr => acc.meet (narrowedTo started x xr)
         | none => acc)
      | none => acc) (narrowedTo started it r))

/-- The rights the act stands on and its sender holds. -/
def stood (a : Act) (started : List Item) : List Item :=
  (a.standsOn.filterMap (find started)).filter (fun it => it.holder == a.sender.who)

/-- The root person an act is counted to (law 43): a person herself; a
borrower, the top of the chain of the first right she stands on. -/
def actRoot (a : Act) (started : List Item) (agents : List (Nat × Nat) := []) : Party :=
  match a.sender.who with
  | .person p => .person p
  -- law 43: for an agent, the person whose agent it is (law 60)
  | .agent n =>
    (match agents.find? (·.1 == n) with
     | some (_, p) => .person p
     | none =>
       (match (stood a started).head? with
        | some it => (rootHolder started (started.length + 1) it.id).getD (.agent n)
        | none => .agent n))
  | w =>
    (match (stood a started).head? with
     | some it => (rootHolder started (started.length + 1) it.id).getD w
     | none => w)

/-- She stands on a live ownership of her own. -/
def ownsNow (a : Act) (started : List Item) : Bool :=
  (stood a started).any (fun it => it.kind == .ownership)

/-- A party may see a place now: she holds a live right with see on it. -/
def maySee (s : State) (who : Party) (pl : Place) : Bool :=
  s.started.any (fun it =>
    it.holder == who && (rightNow s.started it pl).any (·.see) && stands s.started s.ended it.id)

/-- A party may see an item (laws 28, 35, 36): an owner sees all; a holder
her own; a row or hold where she may see its part; a permission as its giver
while what she gave from stands, or as a lender above it; a person's record,
that person. -/
def seesItem (s : State) (who : Party) (it : Item) : Bool :=
  s.started.any (fun o => o.kind == .ownership && o.holder == who && !s.ended.contains o.id) ||
  it.holder == who ||
  (if it.kind == .given || it.kind == .lent || it.kind == .release then
    (!it.hangs && it.src.any (fun g =>
      (find s.started g).any (fun x => x.holder == who) && stands s.started s.ended g)) ||
    (ancestors s.started true (s.started.length + 1) it.id).any (fun j =>
      (find s.started j).any (fun x => x.holder == who))
  else
    match it.place with
    | .part _ => maySee s who it.place
    | .person p => who == .person p
    | _ => true)

def distinct : List Nat → Bool
  | [] => true
  | x :: xs => !xs.contains x && distinct xs

/-- A state is sound: its ids differ, only started ids are ended, an item that
hangs names a started id, and neither it nor a right sits in a slot.
Decidable, and it mentions no judge. -/
def State.sound (s : State) : Bool :=
  distinct (s.started.map (·.id)) &&
  s.ended.all (s.started.map (·.id)).contains &&
  s.started.all (fun it =>
    (!it.hangs || (it.src.bind (find s.started)).isSome) &&
    (it.slot.isNone || !(it.hangs || it.kind == .given || it.kind == .lent)))

/-! ## Live (§5) — the act; started; ended -/

/-- "If it names an item of a slot": the item is of its own slot. An owner
state it names is still the latest. For a row the meaning of stale is `m`:
with `never` the row it names only has to be a row of its own cell (law 39's
first sentence), and whether the write is stale is asked in `Allowed`. -/
def namesOk (m : Stale) (started : List Item) (pl : Place) (st : Start) : Bool :=
  match st.replaces with
  | none => true
  | some x =>
    match find started x with
    | none => false
    | some it =>
      it.kind == st.kind && it.place == pl && it.slot == st.slot && it.slot.isSome &&
        (if st.kind == .row then
          (match m with
           | .latest => isLatest started it
           | .notReplaced =>
             !(slotItems started .row pl st.slot).any (fun r => r.replaces == some x)
           | .allLive => (liveRows (slotItems started .row pl st.slot)).map (·.id) == [x]
           | .never => true)
         else isLatest started it)

def liveWith (m : Stale) (a : Act) (started : List Item) (ended : List Id)
    (outside : List Id := []) : Bool :=
  let ids := started.map (·.id)
  -- each id it starts is new
  a.starts.all (fun st => !ids.contains st.id) && distinct (a.starts.map (·.id)) &&
  -- each id it ends by name is started and not ended
  a.ends.all (fun e => ids.contains e && !ended.contains e) &&
  -- each id it stands on is started and not ended, up its chain
  -- each id it stands on is not a row (law 59)
  -- (or it is an id of the base the sender stands on in a draft, law 55)
  a.standsOn.all (fun i =>
    outside.contains i || (stands started ended i && !(find started i).any (·.kind == .row))) &&
  -- if it names an item of a slot, the item is of that slot, and for an owner
  -- state it is still the latest
  a.starts.all (namesOk m started a.place)

/-- **Live.** Inputs: the act; started; ended. By law 39 it asks nothing of a
row about "stale". The step calls `liveWith` with the table's meaning, which
is `never` in `Table.v3`. -/
def Live (a : Act) (started : List Item) (ended : List Id) : Bool :=
  liveWith .never a started ended

/-! ## Backed (§5) — the act; started; ended; the judging point; the base's
sign-in ways, keys and longest chain of lends at it; the table -/

/-- What `Backed` is given of the base at a point: its sign-in ways, its keys,
and the longest chain of lends its policy sets (law 44). -/
structure SignIns where
  ways : List Nat := []
  keys : List (Nat × Nat) := []
  maxLends : Option Nat := none
  /-- Law 60: whose agent an agent is, a fact of the base that only that
  person sets: (agent, person). -/
  agents : List (Nat × Nat) := []
deriving DecidableEq, Repr, Inhabited

/-- Her key signs: the act carries a key that the base holds for her. Several
keys are one voice (law 33): any one of hers signs. -/
def signed (a : Act) (si : SignIns) : Bool :=
  match a.sender.who, a.sender.key with
  | .person p, some k => si.keys.contains (p, k)
  | _, _ => false

def bodyOf (st : Start) : Option (StartOf Body) :=
  match st.payload with
  | .body b => some { id := st.id, kind := st.kind, holder := st.holder, payload := b,
                      slot := st.slot, src := st.src, hangs := st.hangs,
                      replaces := st.replaces }
  | .names _ _ => none

/-- The content of an act (§8): what a voice for it agrees to. -/
def contentOf (a : Act) : Content :=
  ⟨a.place, a.starts.filterMap bodyOf, a.ends⟩

/-- The digest of a content (laws 29, 54): the content written out flat. -/
def Content.digest (c : Content) : Digest := ⟨toString (repr c)⟩

/-- The cover of one exact act (law 29), from what the act says: the part it
sits in and its digest. An act outside every part is covered by no right
(`rightOn`). -/
def Covers.act (c : Content) : Covers :=
  .exact (match c.place with | .part n => n | _ => 0) c.digest

/-- Law 29: a right reaches an act when the act is in what the right covers:
any act of its part, or the one exact act. -/
def Right.reaches (r : Right) (a : Act) : Bool :=
  match r.covers with
  | .part _ => true
  | .exact _ d => (contentOf a).digest == d

/-- An act sits where the table says (§11): each kind it starts sits at its
place, and what it ends sits there too. A kind of a person's record sits in
its holder's. The place is not the sender's to choose. -/
def placed (t : Table) (a : Act) (started : List Item) : Bool :=
  a.starts.all (fun st =>
    -- a lend sits where what it is lent from sits
    ((t.entry st.kind).sits.admits a.place ||
        (st.hangs && st.src.any (fun j => (find started j).any (·.place == a.place)))) &&
      ((t.entry st.kind).sits != .person ||
        a.place.owner? == some (if st.holder.isPerson then st.holder else a.sender.who))) &&
  a.ends.all (fun e => (find started e).any (fun it =>
    (t.entry it.kind).sits == .anywhere || it.place == a.place))

/-- The owner state an act proposes, if it is an owner act. -/
def startsState (a : Act) : Option OwnerState :=
  a.starts.findSome? (fun st =>
    if st.kind == .ownerState then
      (match st.payload with
       | .body (.owners os) => some os
       | _ => none)
    else none)

/-- Every owner state an act starts. -/
def statesOf (a : Act) : List OwnerState :=
  a.starts.filterMap (fun st =>
    if st.kind == .ownerState then
      (match st.payload with
       | .body (.owners os) => some os
       | _ => none)
    else none)

/-- An act starts at most one item into a slot. -/
def oncePerSlot (a : Act) : Bool :=
  decide (a.starts.filterMap (fun st => st.slot.map (fun sl => (st.kind, sl)))).Nodup

/-- An item of hers that answers a challenge (§9, law 21): an "I am here", or
a voice of hers. It answers by having been taken: ending it later does not
re-open the challenge. -/
def answers (t : Table) (p : Nat) (it : Item) (stops : List FixedAct := FixedAct.all) :
    Bool :=
  it.holder == .person p &&
    if t.stopsBySetting then
      (it.kind == .here && stops.contains .here) ||
      (it.kind == .voice && stops.contains .voice) ||
      (it.kind == .challenge && stops.contains .challenge) ||
      (it.kind == .ownerState && stops.contains .ownerAct)
    else
    (it.kind == .here ||
      (it.kind == .voice &&
        (t.anyVoiceAnswers ||
          (match it.payload with
           | .names c _ => c.starts.any (fun st => st.kind == .ownerState)
           | _ => false))) ||
      (t.anyFixedActAnswers && it.kind == .challenge))

/-- The challenges against `p` with no later answer of hers, by what stops
her clock. -/
def openChallengesBy (t : Table) (p : Nat) (stops : List FixedAct) : List Item → List Item
  | [] => []
  | it :: rest =>
    if it.kind == .challenge && it.payload == .body (.person p) &&
        !rest.any (fun x => answers t p x stops)
    then it :: openChallengesBy t p stops rest
    else openChallengesBy t p stops rest

/-- The challenges against `p` with no later answer of hers. -/
def openChallenges (t : Table) (p : Nat) (l : List Item) : List Item :=
  openChallengesBy t p FixedAct.all l

/-- Law 21: a taken act of hers on the fixed path that leaves no item of hers
stops her clock too: the taking back of a voice of hers, and a close that she
sends. They are read from the fold of the taken acts on the fixed path: an
act of hers, taken after the challenge, that ends a voice of hers or the
lane, where the owner state's `stops` holds that kind of act. -/
def stoppedBySent (started : List Item) (sent : List Sent) (stops : List FixedAct) (p : Nat)
    (ch : Item) : Bool :=
  let pos := started.findIdx (fun x => x.id == ch.id)
  sent.any (fun e =>
    e.who == .person p && pos < e.before &&
      e.ends.any (fun i => (find started i).any (fun it =>
        (stops.contains .takeBack && it.kind == .voice && it.holder == .person p) ||
        (stops.contains .close && it.kind == .lane))))

/-- Her time has run out: some open challenge started at least the set time
before now. A second challenge changes nothing (**L7**: law 21).

**P16.** Law 58 lets a door's time be a set distance behind and a set distance
ahead, so this can hold that much before the set time has truly passed. The
gate adds no margin: the law as written. -/
def timedOut (t : Table) (started : List Item) (sent : List Sent) (timer : Option Nat)
    (now : Stamp) (p : Nat) : Bool :=
  match timer with
  | none => false
  | some set =>
    let cur := ownerState started
    let stops := if t.stopsBySetting then (cur.map (·.2.stops)).getD FixedAct.all
                 else FixedAct.all
    -- a challenge is against her ownership: what came before its start does
    -- not reach it (laws 21, 26)
    let since := if t.challengesOwnership then
        (match cur.bind (fun x => (x.2.seats.find? (fun s => s.person == p)).map (·.id)) with
         | some o => started.dropWhile (fun it => it.id != o)
         | none => [])
      else started
    (openChallengesBy t p stops since).any (fun ch =>
      ch.stamp.time + set ≤ now.time &&
        !(t.stopsBySetting && stoppedBySent started sent stops p ch))

/-- A removal by silence (law 21): the act ends only ownerships whose time
has run out, and its new state changes nothing else: T becomes the lower of T
and the weight of those who remain. Its voices then need only win in the
reduced sets (§9). -/
def bySilence (t : Table) (a : Act) (started : List Item) (sent : List Sent) (now : Stamp)
    (os : OwnerState) (voters : List Id) : Bool :=
  match startsState a with
  | none => false
  | some os' =>
    let rest := os.seats.filter (fun s => !a.ends.contains s.id)
    !a.ends.isEmpty && a.starts.length == 1 &&
    a.ends.all (fun o =>
      os.seats.any (fun s => s.id == o && timedOut t started sent os.timer now s.person)) &&
    os' == { os with seats := rest,
                     T := min os.T ((rest.map (·.weight)).foldl (· + ·) 0) } &&
    (os.family.silence a.ends).wins voters

/-- The shape of a removal by silence, as a voice can name it: it ends
ownerships of the current owner state, starts one owner state and nothing
else, and that state changes nothing else. Whether their time has run out is
known only when the act lands. -/
def silentShape (started : List Item) (c : Content) : Bool :=
  match ownerState started, c.starts with
  | some (_, os), [st] =>
    let rest := os.seats.filter (fun s => !c.ends.contains s.id)
    !c.ends.isEmpty && c.ends.all (fun o => os.seats.any (fun s => s.id == o)) &&
    st.kind == .ownerState &&
    st.payload == .owners { os with seats := rest,
                                    T := min os.T ((rest.map (·.weight)).foldl (· + ·) 0) }
  | _, _ => false

/-- The shape of an owner act that only switches the silence timer on, as a
voice can name it (law 20). -/
def timerOnShape (started : List Item) (c : Content) : Bool :=
  match ownerState started, c.starts with
  | some (_, os), [st] =>
    os.timer.isNone && c.ends.isEmpty && st.kind == .ownerState &&
      (match st.payload with
       | .owners os' => os'.timer.isSome && os' == { os with timer := os'.timer }
       | _ => false)
  | _, _ => false

/-- The ownerships behind the voices an act cites. -/
def votersOf (a : Act) (started : List Item) : List Id :=
  ((a.standsOn.filterMap (find started)).filter (fun it => it.kind == .voice)).filterMap (·.src)

/-- A T-act (§8, law 53): every voice it cites is held by an owner of the
current owner state and agrees to this act's content, and the voices' holders
are a winning set, or one of the reduced sets for a removal by silence. An
owner act stands on the current owner state (law 17).

How a voice is tied to its owner state:
- with `voiceKeepsState` (law 53), by the state it was given under, which the
  gate checked when the voice landed; it counts only under that state where
  `voiceDiesWithState` is on;
- before the third pass, by the state the act stands on, which the voice
  names with the content. With **P2** (`tActsOnState`) every T-act has to
  stand on the state; without it only an owner act has to. -/
def tBacked (t : Table) (a : Act) (started : List Item) (sent : List Sent)
    (now : Stamp) : Bool :=
  match ownerState started with
  | none => false
  | some (sid, os) =>
    let onState := a.standsOn.contains sid
    let c := contentOf a
    let vs := (a.standsOn.filterMap (find started)).filter (fun it => it.kind == .voice)
    let voters := vs.filterMap (·.src)
    (onState || !(t.tActsOnState || (startsState a).isSome)) &&
    a.starts.all (fun st => (bodyOf st).isSome) &&
    vs.all (fun v =>
      (match v.payload with
       | .names c' under =>
         c' == c &&
           (if t.voiceKeepsState then
              !(t.voiceDiesWithState && os.voiceDiesWithState) || under == some sid
            else under == (if onState then some sid else none))
       | _ => false) &&
      v.src.any (fun o => os.seats.any (fun s => s.id == o))) &&
    (os.family.wins voters || bySilence t a started sent now os voters)

/-- An owner act states the whole change (law 17): every seat is a live
ownership it keeps or one it starts, and every live ownership is a seat or is
ended by it. -/
def seatsAccount (a : Act) (started : List Item) (ended : List Id) (os : OwnerState) :
    Bool :=
  let own := started.filter (fun it => it.kind == .ownership && !ended.contains it.id)
  os.seats.all (fun s =>
    (own.any (fun it => it.id == s.id && it.holder == .person s.person) &&
        !a.ends.contains s.id) ||
      a.starts.any (fun st =>
        st.kind == .ownership && st.id == s.id && st.holder == .person s.person)) &&
  own.all (fun it => os.seats.any (fun s => s.id == it.id) || a.ends.contains it.id) &&
  a.starts.all (fun st => st.kind != .ownership || os.seats.any (fun s => s.id == st.id)) &&
  distinct (os.seats.map (·.id))

/-- Whether a voice has to be signed, before the third pass: signatures are on
in the base and in a lane that opted in (law 32). Off **P2**, only for a voice
on an owner act or a close. With `signFixed` every act on the fixed path is
signed (`mustSign`), a voice among them. -/
def voiceSigned (t : Table) (started : List Item) (c : Content) : Bool :=
  (isBase started || ((ownerState started).any (fun x => x.2.signatures))) &&
    (t.tActsOnState ||
      c.starts.any (fun st => st.kind == .ownerState) ||
      c.ends.any (fun e => (find started e).any (fun it => it.kind == .lane)))

/-- This act makes a lane (law 55): the line is not made yet, and the act
starts its "open". -/
def makes (t : Table) (a : Act) (started : List Item) : Bool :=
  t.lanesAreMade && unmade started && a.starts.any (fun st => st.kind == .lane)

/-- Law 32: a key signature is required for every act on the fixed path, in
the base and in a lane that opted in. The door's own acts carry none. A making
act is signed when the lane is born with signatures on (a session's reading:
the law does not say). -/
def mustSign (t : Table) (a : Act) (started : List Item) : Bool :=
  t.signFixed && a.place == .fixed && a.sender.who != .system &&
    (if unmade started then (statesOf a).any (·.signatures)
     else isBase started || (ownerState started).any (fun x => x.2.signatures))

/-- The sender stands on a release from the part `src` (law 45): a lend of
kind `release` that she holds, made from a see on that part. It ends when the
see it was lent from ends, as every lend does. -/
def released (a : Act) (started : List Item) (src : Place) : Bool :=
  (stood a started).any (fun it =>
    it.kind == .release &&
      (match it.payload, src with
       | .body (.right r), .part p => r.part == p && r.see
       | _, _ => false))

/-- The sender stands on a release that she holds in this lane, from whatever
part. It is what the gate can ask of an act whose cause sits in another lane:
by law 3 it cannot read that lane, so it cannot ask that the release is from
the source. -/
def releasedHere (a : Act) (started : List Item) : Bool :=
  (stood a started).any (fun it => it.kind == .release)

/-- What the code asks of the cause that the core stamps (laws 42, 44, 45;
**L26**). An act with a cause is sent by a stored reaction, and by nobody
else. The chain of causes is no longer than the maximum. The act sits in the
place of its cause, or it stands on a live release: from that place, where the
cause sat in this lane; one that it holds in this lane, where the cause sat in
another. A person is never held back by this: her acts carry no cause.

Law 45's own release for a write to another lane is lent from a see on the
source, so it sits in the source's lane, where this gate cannot read it
(law 3) and the source's gate never judges the act. Laws 3 and 45 do not say
which gate checks it. Until they do, this gate asks for the one thing it can
read: a release in the lane the act lands in. -/
def caused (t : Table) (a : Act) (started : List Item) : Bool :=
  match a.cause with
  | none => !a.sender.who.isReaction
  | some c =>
    a.sender.who.isReaction && 1 ≤ c.depth && c.depth ≤ t.code.maxCauses &&
      (match c.place with
       -- law 45 (fourth pass): a cause in another lane is refused, release or
       -- not; a write into another lane goes as an intent
       | none => false
       | some pl => a.place == pl || released a started pl)

/-- The longest chain of lends in force (law 44): the lower of the code's
ceiling and the number in the base's policy. -/
def lendMax (ceiling policy : Option Nat) : Option Nat :=
  match ceiling, policy with
  | some c, some n => some (min c n)
  | some c, none => some c
  | none, _ => none

/-- A rule that looks only at the act (laws 9, 13). -/
def Rule.actOnly : Rule → Bool
  | .valueAtMost _ => true
  | _ => false

/-- A piece of the base's policy (law 22): a kind that sits in the policy,
the hand itself apart. -/
def isPiece (t : Table) (k : Kind) : Bool :=
  (t.entry k).sits == .policy && k != .hand

/-- Law 53's third default, as the owner state's value: the voice is sent by
one who borrows her ownership, standing on a lend from it. -/
def voiceLentBy (a : Act) (started : List Item) (st : Start) : Bool :=
  (ownerState started).any (·.2.voiceLent) &&
    (stood a started).any (fun l => l.kind == .lent && l.hangs && l.src == st.src)

/-- Law 52: the powers that take T in the code, whatever the table's row. -/
def codeStarter (t : Table) (k : Kind) (s : Starter) : Starter :=
  if !t.tInCode then s
  else if k == .ownerState || k == .hand then .winning
  else if isPiece t k then .winningOrHanded
  else s

def codeEnders (t : Table) (it : Item) (who : Party) : List Ender :=
  if !t.tInCode then (t.entry it.kind).endedBy
  else if it.kind == .key && it.holder != who then [.winning]
  else if it.kind == .lane then [.winning]
  else if isPiece t it.kind then [.winning, .handed]
  else (t.entry it.kind).endedBy

/-- Law 56: a live leave of the owners for person `p` to add a new first key,
not yet used by a key of hers started after it. -/
def leaveFor (started : List Item) (ended : List Id) (p : Nat) : Bool :=
  started.any (fun l => l.kind == .keyLeave && l.holder == .person p && !ended.contains l.id &&
    !(started.dropWhile (fun it => it.id != l.id)).any (fun it =>
      it.kind == .key && it.holder == .person p))

/-- What a start has to hold, by kind. -/
def payloadOk (t : Table) (a : Act) (started : List Item) (ended : List Id) (si : SignIns)
    (st : Start) : Bool :=
  match st.kind, st.payload with
  | .row, .body (.row _ _ _) => true
  -- law 23: `:system` holds nothing
  | .given, .body (.right _) => st.holder != .system
  | .lent, .body (.right _) => st.holder != .system
  -- law 22 with 24: a hand is lent as a piece, to one's own agent
  | .lent, .body (.piece _) => st.holder != .system
  -- law 26: a narrowing names a permission of the same holder
  | .narrowing, .body (.right _) =>
    (st.src.bind (find started)).any (fun it =>
      (it.kind == .given || it.kind == .lent || it.kind == .release) && it.holder == st.holder)
  -- law 45: a release comes from a person, who may see the source, and goes
  -- to a stored reaction
  | .release, .body (.right r) => r.see && a.sender.who.isPerson && st.holder.isReaction
  | .rule, .body (.rule _) => true
  | .globalRule, .body (.rule r) => !t.code.globalByAct || r.actOnly
  | .limit, .body (.num _) => true
  | .cap, .body (.num _) => true
  | .lendMax, .body (.num _) => true
  | .lanesBy, .body (.num _) => true
  | .setting, .body (.num _) => true
  | .key, .body (.num _) => true
  | .signInWay, .body (.num _) => true
  -- law 25: agents, runs and stored reactions only borrow; law 23: `:system`
  -- holds nothing. A hand is given to a person.
  | .hand, .body (.piece k) => isPiece t k && st.holder.isPerson
  | .agentOf, .body .none =>
    (match st.holder with
     | .agent _ => true
     | _ => false)
  | .keyLeave, _ => st.holder.isPerson
  -- where her owner act stops her clock (law 21) it is her own: its holder is
  -- its sender
  | .ownerState, .body (.owners os) =>
    seatsAccount a started ended os && (!t.stopsBySetting || st.holder == a.sender.who)
  | .challenge, .body (.person p) =>
    a.sender.who != .person p &&
      (ownerState started).any (fun x => x.2.seats.any (fun s => s.person == p)) &&
      (!(t.anyFixedActAnswers || t.stopsBySetting) || st.holder == a.sender.who)
  | .voice, .names c under =>
    (st.holder == a.sender.who || voiceLentBy a started st) &&
      (st.src.bind (find started)).any (fun it =>
        it.kind == .ownership && it.holder == st.holder &&
          (a.standsOn.contains it.id || voiceLentBy a started st)) &&
      -- law 53: a dead voice is kept, not refused; it names an owner state
      (!t.voiceKeepsState ||
        under.any (fun u => (find started u).any (fun x => x.kind == .ownerState))) &&
      (!voiceSigned t started c || signed a si)
  | .hold, _ => true
  | .ownership, _ => true
  | .lane, _ => true
  | .here, _ => st.holder == a.sender.who
  | .vault, _ => true
  | .maker, _ => true
  | _, _ => false

/-- "An end is sent by one of those the table lets end that id." -/
def endBacked (t : Table) (a : Act) (started : List Item) (sent : List Sent)
    (ended : List Id) (now : Stamp) (e : Id) : Bool :=
  match find started e with
  | none => false
  | some it =>
    (codeEnders t it a.sender.who).any (fun en =>
      match en with
      | .holder =>
        it.holder == a.sender.who &&
          (it.kind != .voice || (ownerState started).all (·.2.voiceTakenBack))
      -- law 59: her standing is read from the ids the act names
      | .giverById =>
        it.src.any (fun g =>
          a.standsOn.contains g &&
            (find started g).any (fun x => x.holder == a.sender.who) && stands started ended g)
      | .giverByName =>
        it.src.any (fun g => (find started g).any (fun x => x.holder == a.sender.who)) &&
          started.any (fun r =>
            r.holder == a.sender.who && stands started ended r.id &&
              (match it.payload with
               | .body (.right x) => (rightOn r (.part x.part)).any (fun s => x.within s)
               | _ => false))
      | .lenderAbove =>
        (ancestors started true (started.length + 1) e).any (fun j =>
          a.standsOn.contains j && (find started j).any (fun x => x.holder == a.sender.who))
      | .recordOwner => a.place.owner? == some a.sender.who && it.place == a.place
      | .oneOwner => ownsNow a started
      | .winning => tBacked t a started sent now
      | .ownerAct => (startsState a).any (fun os => !os.seats.any (fun s => s.id == e))
      | .handed =>
        (stood a started).any (fun h => h.kind == .hand && h.payload == .body (.piece it.kind)))

/-- "What she stands on covers what she does", for one start. -/
def startBacked (t : Table) (a : Act) (started : List Item) (sent : List Sent)
    (ended : List Id) (now : Stamp) (si : SignIns) (st : Start) (outside : List Id := []) : Bool :=
  let e := t.entry st.kind
  let mine := stood a started
  let srcItem := st.src.bind (fun i => mine.find? (fun it => it.id == i))
  let srcRight := srcItem.bind (fun it => rightNow started it a.place)
  -- in a draft an agent stands on its lend in the base (laws 3, 55)
  -- law 29: a right that covers one exact act lets only that act through
  let writeOk := srcRight.any (fun r => r.write && r.reaches a) || st.src.any outside.contains
  let seeOk := mine.any (fun it => (rightNow started it a.place).any (·.see)) ||
    !outside.isEmpty
  -- the first owner state of a lane, in its making act (law 55)
  let birth := makes t a started && st.kind == .ownerState && st.slot == some (0, 0)
  -- law 52: giving a permission from an ownership takes one owner, or T
  let ownerGives := fun (it : Item) =>
    it.kind != .ownership || t.ownerGive == .one || tBacked t a started sent now
  (!e.baseOnly || inBase t started) &&
  (match e.lasts with
   | .whileSource => st.hangs && st.src.isSome && st.slot.isNone
   | .untilReplaced => !st.hangs && st.slot.isSome
   | _ => !st.hangs && st.slot.isNone) &&
  (match e.naming with
   | .never => st.replaces.isNone
   | .must => st.replaces.isSome || birth
   | .mustUnlessEmpty =>
     st.replaces.isSome || (slotItems started st.kind a.place st.slot).isEmpty
   | .may => st.replaces.isNone || seeOk) &&
  payloadOk t a started ended si st &&
  (match codeStarter t st.kind e.startedBy with
   | .write => writeOk && a.sender.who != .system
   | .give =>
     (match st.holder, st.payload, srcItem, srcRight with
      | .person _, .body (.right r), some it, some s =>
        !it.hangs && s.give && r.within s && ownerGives it &&
          !(t.noSelfGive && st.holder == a.sender.who)
      | _, _, _, _ => false)
   | .lend =>
     -- Law 24 lets a holder lend to "one's own agent or run" without the right
     -- to give. No law says how a line knows whose an agent is, and the three
     -- components keep no such record, so a lend to any agent, run or stored
     -- reaction passes without it. The sentence of law 24 is not claimed.
     (match st.payload, srcItem, srcRight with
      | .body (.right r), some it, some s =>
        r.within s &&
          (match st.holder with
           | .person _ => s.give && ownerGives it
           -- law 24: to one's own agent (law 60) it comes with holding it;
           -- to anyone else's it needs the right to give
           | .agent n =>
             s.give || (match a.sender.who with
                        | .person p => si.agents.contains (n, p)
                        | _ => false)
           | .reaction _ => s.give
           | .system => false) &&
          (match lendMax t.maxChain si.maxLends with
           | some n => chainLength started it.id + 1 ≤ n
           | none => true)
      -- a hand carries no right to give: it is lent only to one's own agent
      -- (laws 22, 24, 60)
      | .body (.piece k), some it, _ =>
        (it.kind == .hand || it.kind == .lent) && it.payload == .body (.piece k) &&
          (match st.holder, a.sender.who with
           | .agent n, .person p => si.agents.contains (n, p)
           | _, _ => false)
      | _, _, _ => false)
   | .mayEnd => st.src.any (fun i => endBacked t a started sent ended now i)
   | .upload =>
     st.holder == (if t.holdOfRoot then actRoot a started else a.sender.who) &&
       st.src.any (fun r => a.starts.any (fun x =>
         x.kind == .row && x.id == r &&
           (match x.payload with
            | .body (.row _ (some _) _) => true
            | _ => false)))
   | .oneOwner => ownsNow a started
   | .ownerAct =>
     (startsState a).any (fun os =>
       os.seats.any (fun s => s.id == st.id && st.holder == .person s.person))
   | .winning => tBacked t a started sent now || birth
   | .winningOrWrite => tBacked t a started sent now || writeOk
   | .winningOrHanded =>
     -- W, or the holder of a hand of this piece of the policy (law 22, **L24**)
     tBacked t a started sent now ||
       mine.any (fun it =>
         (it.kind == .hand || it.kind == .lent) && it.payload == .body (.piece st.kind))
   | .herself => ownsNow a started || (st.kind == .voice && voiceLentBy a started st)
   | .ownRecord => a.place.owner? == some a.sender.who
   | .door => a.sender.who == .system
   | .nobody => false
   | .making =>
     -- a lane is born with one owner (law 55): the act starts one "open" and
     -- says one owner state, of one seat
     makes t a started && (a.starts.filter (fun x => x.kind == .lane)).length == 1 &&
       (match statesOf a with
        | [os] => os.seats.length == 1
        | _ => false)
   | .ownKey =>
     -- only a person adds a key for herself; her first by signing in, a
     -- further one signed by a key she already has (law 56; **P15**)
     (match st.holder with
      | .person p =>
        a.sender.who == .person p &&
          (signed a si ||
            !started.any (fun it =>
              it.kind == .key && it.holder == .person p &&
                (t.firstKeyEver || !ended.contains it.id)) ||
            -- a new first key, on the owners' leave (law 56)
            (!started.any (fun it =>
                it.kind == .key && it.holder == .person p && !ended.contains it.id) &&
              leaveFor started ended p))
      | _ => false))

/-- An act on a person's keys (law 32): in her record, it starts or ends a
key. -/
def onKeys (a : Act) (started : List Item) : Bool :=
  (match a.place with
   | .person _ => true
   | _ => false) &&
    (a.starts.any (·.kind == .key) || a.ends.any (fun e => (find started e).any (·.kind == .key)))

/-- The sender holds a live key: one who holds none cannot sign (her first
key apart, law 32). -/
def holdsKey (who : Party) (started : List Item) (ended : List Id) : Bool :=
  started.any (fun it => it.kind == .key && it.holder == who && who.isPerson &&
    !ended.contains it.id)

/-- **Backed.** Inputs: the act; started; ended; the judging point; the
base's sign-in ways, keys and longest chain of lends at it; the table. -/
def Backed (a : Act) (started : List Item) (sent : List Sent) (ended : List Id) (now : Stamp)
    (si : SignIns) (t : Table) (outside : List Id := []) : Bool :=
  -- the act sits where the table says
  placed t a started &&
  -- the sender is who the act says; the door and the core's runner sign in
  -- through no way
  (a.sender.who == .system || (t.causes && a.sender.who.isReaction) ||
    si.ways.contains a.sender.verifier) &&
  -- her key signs where the place asks (law 32)
  (!mustSign t a started || signed a si) &&
  -- every act on a person's keys is signed by a key of the sender's, her
  -- first key apart (law 32)
  (!(t.signFixed && onKeys a started && holdsKey a.sender.who started ended) || signed a si) &&
  -- the cause the core stamped (laws 42, 44, 45)
  (!t.causes || caused t a started) &&
  -- she holds each right she stands on
  (a.standsOn.filterMap (find started)).all (fun it =>
    !(it.kind == .ownership || it.kind == .given || it.kind == .lent) ||
      it.holder == a.sender.who) &&
  -- what she stands on covers what she does
  a.starts.all (fun st => startBacked t a started sent ended now si st outside) &&
  a.ends.all (endBacked t a started sent ended now)

/-! ## Allowed (§5, §6) — the act; the sender's view of its place; the lane's
"open"; the policy at the judging point with the base's record of the persons
the act names; the act's level; the code's constants -/

/-- What a verdict reads of the base at a point (laws 3, 9): its policy, and
its record of the persons. The policy holds the sign-in ways, the caps, the
global rules, the longest chain of lends (law 44) and who may make a lane
(law 55). Of a person it holds whether she has signed in, her keys, and any
right to make lanes. -/
structure Policy extends SignIns where
  signedIn : List Nat := []
  cap : Option Nat := none
  globalRules : List Rule := []
  /-- Law 55: off, any person who has signed in may make a lane; on, only a
  person who holds a right to, given in the base. -/
  lanesByRight : Bool := false
  /-- The rights to make lanes that the base holds: the id of the right or
  lend in the base, who holds it, and the person at the root of it. A
  person's own is `(id, person p, p)`; her agent's lend is `(id, agent n, p)`.
  By law 59 an agent's act in its draft names that id (law 55). -/
  makers : List (Id × Party × Nat) := []
deriving DecidableEq, Repr, Inhabited

/-- The lane's "open". The base has none and never closes (law 20). `unmade`
is a lane before its making act (law 55). -/
inductive Open where
  | base | open | closed
  | unmade
deriving DecidableEq, Repr

/-- What the refusers are given of the act's place, for this sender: its rows
when she may see it, and what judges her whether she sees or not: the part's
rules, its limit, and the count of her root person there (**L5**: law 43).

This is the judge's input, not what she may read. Of it law 36 makes hers to
learn the limit, the rules that look only at the act, and the point she was
judged at (`Line.hersToLearn`, and her receipt). Law 36 does not name the
count, nor the rules that read the part: that the judge holds them here says
nothing of who may learn them. -/
structure View where
  rows : Option (List Item) := none
  rules : List Rule := []
  limit : Option Nat := none
  count : Nat := 0
deriving DecidableEq, Repr

/-- The two forms of rule before the third pass, run on what the sender may
see: a rule that reads the part refuses a sender who cannot see it. Kept for
what was proved of it; the refuser runs `Rule.objects`, which agrees with it
on these two forms. -/
def Rule.refuses (r : Rule) (v : RowVal) (rows : Option (List Item)) : Bool :=
  match r with
  | .valueAtMost n =>
    (match v with
     | .value x => n < x
     | _ => false)
  | .rowsAtMost n =>
    (match rows with
     | some rs => n ≤ rs.length
     | none => true)
  | _ => false

/-- Whether a row that names `x` is stale under the meaning `m`, among the
rows `rs` of its part (law 39). -/
def staleUnder (m : Stale) (rs : List Item) (st : Start) (x : Id) : Bool :=
  let cell := rs.filter (fun r => r.slot == st.slot)
  match m with
  | .latest => (cell.getLast?.map (·.id)) != some x
  | .notReplaced => cell.any (fun r => r.replaces == some x)
  | .allLive => (liveRows cell).map (·.id) != [x]
  | .never => false

/-- Whether a rule reads its part on this row. -/
def Rule.reads (r : Rule) (st : Start) : Bool :=
  match r with
  | .valueAtMost _ => false
  | .rowsAtMost _ => true
  | .bigRowsAtMost over _ =>
    (match st.payload with
     | .body (.row (.value x) _ _) => over < x
     | _ => false)
  | .stale m => st.replaces.isSome && m != .never

/-- What a rule says of a row when it is given the rows of its part. -/
def Rule.says (r : Rule) (st : Start) (val : RowVal) (rs : List Item) : Bool :=
  match r with
  | .valueAtMost n =>
    (match val with
     | .value x => n < x
     | _ => false)
  | .rowsAtMost n => n ≤ rs.length
  | .bigRowsAtMost over n =>
    (match val with
     | .value x => over < x && n ≤ rs.length
     | _ => false)
  | .stale m =>
    (match st.replaces with
     | some x => staleUnder m rs st x
     | none => false)

/-- Whether a rule objects to a row, run on what the sender may see (law 13).
With her rows it says what it says. Without them a rule that looks only at the
act still runs. A rule that reads its part refuses her: on an act on which it
reads the part, with `bySee` (answer 13); on every act, without it (call 4). -/
def Rule.objects (bySee : Bool) (r : Rule) (st : Start) (rows : Option (List Item)) : Bool :=
  match st.payload with
  | .body (.row val _ _) =>
    (match rows with
     | some rs => r.says st val rs
     | none => if r.actOnly then r.says st val [] else !bySee || r.reads st)
  | _ => false

/-- Laws 17 and 18 on a proposed owner state, counted per person when the
code says so (**L4**: law 18). -/
def lawfulState (c : Code) (os : OwnerState) : Bool :=
  1 ≤ os.T && os.seats.all (fun s => 1 ≤ s.weight) &&
  os.T ≤ (os.seats.map (·.weight)).foldl (· + ·) 0 &&
  (os.seats.length < 2 || os.seats.all (fun s => s.weight < os.T)) &&
  (!c.perPerson || distinct (os.seats.map (·.person)))

/-- The lower of the lane's limit and the base's cap (**L13**: law 50). A
setting above the cap is kept; it is only not in force. -/
def limitInForce (limit cap : Option Nat) : Option Nat :=
  match limit, cap with
  | some x, some y => some (min x y)
  | some x, none => some x
  | none, y => y

/-- The base's policy on the making of a lane (law 55). The one owner the lane
is born with is its maker, or the person that the base holds at the root of
the maker's lend. Any person who has signed in may make one; where the base's
owners narrowed it, only a person who holds the right. No count of lanes is
read. -/
def mayMake (pol : Policy) (a : Act) : Bool :=
  (statesOf a).all (fun os => os.seats.all (fun s =>
    (a.sender.who == .person s.person ||
        (pol.makers.map (·.2)).contains (a.sender.who, s.person)) &&
      pol.signedIn.contains s.person &&
      (!pol.lanesByRight || (pol.makers.map (·.2)).contains (.person s.person, s.person))))

/-- The first refuser that reaches the act's level and objects (§6). -/
def refuser (a : Act) (v : View) (o : Open) (pol : Policy) (level : Nat) (c : Code) :
    Option Why :=
  let os := if c.eachStart then statesOf a else (startsState a).toList
  -- the code, at every level: ceilings (law 49); an act does something (L20);
  -- one item into a slot (§7); laws 17 and 18 on each proposed owner state;
  -- law 16 on each owner it adds
  if c.maxAct < a.starts.length + a.ends.length + a.standsOn.length then some .code
  else if c.refuseEmpty && a.starts.isEmpty && a.ends.isEmpty then some .code
  else if c.eachStart && !oncePerSlot a then some .code
  else if !os.all (lawfulState c) then some .code
  else if !a.starts.all (fun st =>
      st.kind != .ownership ||
        (match st.holder with
         | .person p =>
           pol.signedIn.contains p &&
             (!(o == .base || os.any (·.signatures)) || pol.keys.any (fun k => k.1 == p))
         | _ => false)) then some .code
  -- the base's policy judges the making of a lane, and nothing else on a
  -- fixed path (laws 19, 55)
  else if o == .unmade && a.starts.any (fun st => st.kind == .lane) && !mayMake pol a then
    some .policy
  -- close reaches levels 1 to 3
  else if o == .closed && 1 ≤ level then some .close
  -- limits reach levels 2 and 3
  -- limits reach levels 2 and 3, and only acts in a part (law 19)
  else if 2 ≤ level &&
      (match a.place with
       | .part _ => true
       | _ => false) &&
      (match limitInForce v.limit pol.cap with
       | some n => n < v.count + a.starts.length
       | none => false) then some .limit
  -- rules reach level 3: the part's rules, the rule on a stale write among
  -- them (law 39), and the base's global rules
  else if 3 ≤ level && a.starts.any (fun st =>
      st.kind == .row &&
        (v.rules.any (fun r => r.objects c.rulesBySee st v.rows) ||
          pol.globalRules.any (fun r =>
            r.objects c.rulesBySee st (if c.globalByAct then none else v.rows)))) then
    some .rule
  else none

/-- **Allowed.** No refuser that reaches the act's level objects. -/
def Allowed (a : Act) (v : View) (o : Open) (pol : Policy) (level : Nat) (c : Code) : Bool :=
  (refuser a v o pol level c).isNone

/-! ## Levels (§6) -/

def maxOf (ns : List Nat) : Nat := ns.foldl max 0

def endLevel (t : Table) (started : List Item) (e : Id) : Nat :=
  match find started e with
  | some it => (t.entry it.kind).endLevel
  | none => 0

/-- The level of the act a voice names. A voice for a removal by silence, by
its shape, is at level 0 where a closed lane takes one (law 20). -/
def contentLevel (t : Table) (started : List Item) (c : Content) : Nat :=
  if (t.closedTakesSilence && silentShape started c) ||
      (t.closedTakesTimerOn && timerOnShape started c) then 0
  else
    maxOf (c.starts.map (fun st =>
        match (t.entry st.kind).level with
        | .is n => n
        | .named => 1) ++ c.ends.map (endLevel t started))

/-- The level of an act: the highest level of what it starts and ends. -/
def Act.level (t : Table) (started : List Item) (a : Act) : Nat :=
  maxOf (a.starts.map (fun st =>
      match (t.entry st.kind).level, st.payload with
      | .is n, _ => n
      | .named, .names c _ => contentLevel t started c
      | .named, _ => 1) ++ a.ends.map (endLevel t started))

/-- An owner act that rests on silence (law 21), at the point it is judged
at. -/
def restsOnSilence (t : Table) (a : Act) (started : List Item) (sent : List Sent)
    (now : Stamp) : Bool :=
  match ownerState started with
  | some (_, os) => bySilence t a started sent now os (votersOf a started)
  | none => false

/-- The level the refusers are given. Where a closed lane takes a removal by
silence (law 20), an owner act that rests on silence is at level 0: close does
not reach it, and every other owner act stays at level 1. -/
def levelAt (t : Table) (s : State) (now : Stamp) (a : Act) : Nat :=
  if (t.closedTakesSilence && restsOnSilence t a s.started s.sent now) ||
      (t.closedTakesTimerOn && timerOnShape s.started (contentOf a)) then 0
  else a.level t s.started

/-! ## Step and run (§1) -/

def reachedOf (s : State) (pl : Place) : Stamp :=
  ((s.reached.find? (fun r => r.1 == pl)).map (·.2)).getD {}

/-- The judging point (§2): the later of the act's own stamp and what its
place has reached. -/
def judgingPoint (t : Table) (s : State) (a : Act) : Stamp :=
  if t.blindAtOwnStamp && a.place != .fixed && !maySee s a.sender.who a.place then a.stamp
  else a.stamp.later (reachedOf s a.place)

def numOf (it : Item) : Option Nat :=
  match it.payload with
  | .body (.num n) => some n
  | _ => none

def ruleOf (it : Item) : Option Rule :=
  match it.payload with
  | .body (.rule r) => some r
  | _ => none

def Rule.isStale : Rule → Bool
  | .stale _ => true
  | _ => false

/-- The count a limit is held against (**L5**: law 43): the rows and rights
started in the part by acts of the same root person. -/
def countFor (t : Table) (s : State) (a : Act) (agents : List (Nat × Nat) := []) : Nat :=
  let root := actRoot a s.started agents
  -- law 43: a thing is counted to the root its act was counted to
  (s.started.filter (fun it =>
    it.place == a.place && (it.kind == .row || it.kind == .given || it.kind == .lent) &&
    it.root == root &&
    (!t.countHeld || stands s.started s.ended it.id))).length

/-- The rules of a place: its latest stored rules and, where "stale" is a rule
of the part (law 39), the code's default for it unless the part stores its
own. -/
def rulesOf (t : Table) (s : State) (pl : Place) : List Rule :=
  let rs := (s.started.filter (fun it =>
    it.kind == .rule && it.place == pl && isLatest s.started it)).filterMap ruleOf
  if t.staleIsARule && !rs.any Rule.isStale then rs ++ [.stale t.stale] else rs

def viewOf (t : Table) (s : State) (a : Act) (agents : List (Nat × Nat) := []) : View :=
  { rows := if maySee s a.sender.who a.place then
              some (s.started.filter (fun it => it.kind == .row && it.place == a.place))
            else none,
    rules := rulesOf t s a.place,
    limit := (s.started.filter (fun it =>
      it.kind == .limit && it.place == a.place)).getLast?.bind numOf,
    count := countFor t s a agents }

def openOf (s : State) : Open :=
  match s.started.find? (fun it => it.kind == .lane) with
  | none => .base
  | some it => if s.ended.contains it.id then .closed else .open

/-- The lane's "open", as the refusers are given it: a lane that is not made
yet is neither the base nor open. -/
def openFor (t : Table) (s : State) : Open :=
  if t.lanesAreMade && unmade s.started then .unmade else openOf s

/-- The base as a line reads it: its policy after each of its points. A door
stamps only a base point that exists (law 5), so a later point reads the
newest. -/
abbrev BaseRecord := List Policy

def BaseRecord.at (b : BaseRecord) (n : Nat) : Policy :=
  b.getD (min n (b.length - 1)) {}

/-- Law 55: a lane that an agent made is a draft (for now never taken over).
In it the agent stands on its lend in the base (law 3): the ids of the base's
rights to make lanes that it holds, at the root of which is the lane's owner.
The making act's owner state is the agent's own (its holder is its
sender). -/
def draftStanding (pol : Policy) (s : State) (a : Act) : List Id :=
  match (s.started.filter (fun it => it.kind == .ownerState)).head?, ownerState s.started,
      a.sender.who with
  | some first, some (_, os), .agent n =>
    if first.holder == .agent n then
      (pol.makers.filter (fun m =>
        m.2.1 == .agent n && os.seats.any (fun seat => seat.person == m.2.2))).map (·.1)
    else []
  | _, _, _ => []

/-- The verdict of the three functions on an act in a state. An act that is
not backed because it sits in the wrong place is refused in the code's name:
`Backed` is asked, since it reads started and the table, and no data can lift
the check. -/
def judge (t : Table) (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  let now := judgingPoint t s a
  let pol := base.at now.base
  let si := (base.at (if t.signInAtJudging then now.base else a.stamp.base)).toSignIns
  let outside := if t.lanesAreMade then draftStanding pol s a else []
  if !liveWith t.staleInLive a s.started s.ended outside ||
      (t.hiddenIsMissing &&
        !a.ends.all (fun e => (find s.started e).all (seesItem s a.sender.who))) then
    .refused .live
  else if !Backed a s.started s.sent s.ended now si t outside then
    .refused (if placed t a s.started then .backed else .code)
  else
    match refuser a (viewOf t s a pol.agents) (openFor t s) pol (levelAt t s now a) t.code with
    | some w => .refused w
    | none => .taken

/-- A taken act starts items, ends ids and moves its place's clock. The clock
never goes back. -/
def isPermission (k : Kind) : Bool :=
  k == .given || k == .lent || k == .release || k == .hand

def State.take (s : State) (a : Act) (now : Stamp) (root : Party := actRoot a s.started) :
    State :=
  { started := s.started ++ a.starts.map (fun st =>
      { st with place := a.place, stamp := now, root := root,
                giver := if isPermission st.kind then some a.sender.who else none,
                givenFrom := if isPermission st.kind && !st.hangs then st.src else none,
                lentFrom := if isPermission st.kind && st.hangs then st.src else none }),
    ended := s.ended ++ a.ends,
    reached := (a.place, now.later (reachedOf s a.place)) ::
      s.reached.filter (fun r => r.1 != a.place),
    sent := if a.place == .fixed then s.sent ++ [⟨a.sender.who, a.ends, s.started.length⟩]
            else s.sent }

/-- The three functions and the three components: what one act does to a
state. The line's record is read in `Line.step`. -/
def step (t : Table) (base : BaseRecord) (s : State) (a : Act) : State × Verdict :=
  let v := judge t base s a
  let now := judgingPoint t s a
  (if v == .taken then s.take a now (actRoot a s.started (base.at now.base).agents) else s, v)

/-- One entry of the record: the act, its verdict, the point it was judged
at, and the root person it is counted to. The act stands for law 54's id and
digest: `act.id`, and `act.sent`. -/
structure Judged where
  act : Act
  verdict : Verdict
  point : Stamp
  root : Party
deriving DecidableEq, Repr

/-- A line: the state the three functions read, and the record (laws 1, 2,
54): every act the line has judged, taken or refused, with its verdict. None
of the three functions reads the record. Where `idsOnce` is on the step reads
it first. -/
structure Line where
  state : State
  record : List Judged := []
deriving DecidableEq, Repr

/-- The act the line holds under an id (law 54). An act whose id was not its
sender's own did not use that id: nobody else can use her ids. -/
def Line.held (l : Line) (i : ActId) : Option Judged :=
  l.record.find? (fun j => j.act.id == i && j.act.idOk)

/-- The cause the core stamped is true to this line's record (laws 42, 44;
**L26**). If the line holds the act that fired the reaction, that act was
taken, it sat where the stamp says, and its chain was one shorter. A cause the
line does not hold sits in another lane, and the stamp has to say so; it is
then believed, as a door's stamp is (law 3). -/
def Line.causeOk (l : Line) (a : Act) : Bool :=
  match a.cause with
  | none => true
  | some c =>
    (match l.held c.act with
     | some j =>
       j.verdict == .taken && c.place == some j.act.place && c.depth == j.act.depth + 1
     | none => c.place.isNone)

/-- What the line says to an act that arrives (law 54). The record is read
before any of the three functions:
- an act whose id is not its sender's own is refused in the code's name, and
  uses no id;
- an act under an id the line holds is not judged: the same act is answered
  with the kept verdict, another thing gets a word;
- an act whose cause is not true to the record is refused in the code's
  name;
- any other act is judged by the three functions. -/
def Line.answer (t : Table) (base : BaseRecord) (l : Line) (a : Act) : Answer :=
  if !t.idsOnce then .judged (judge t base l.state a)
  else if !a.idOk then .judged (.refused .code)
  else
    match l.held a.id with
    | some j => if j.act.sent == a.sent then .again j.verdict else .used
    | none =>
      -- only a stored reaction's cause is held against the record: a person's
      -- act with a cause is refused in one name, whatever the line holds
      if t.causes && a.sender.who.isReaction && !l.causeOk a then .judged (.refused .code)
      else .judged (judge t base l.state a)

/-- One act arrives. A judged act is kept in the record, taken or refused
(law 2); a taken one also changes the state. An act that is answered or gets
a word changes nothing. So a refused act changes one thing: its id is used
(**L25**). -/
def Line.step (t : Table) (base : BaseRecord) (l : Line) (a : Act) : Line :=
  match l.answer t base a with
  | .judged v =>
    let now := judgingPoint t l.state a
    let root := actRoot a l.state.started (base.at now.base).agents
    { state := if v == .taken then l.state.take a now root else l.state,
      record := l.record ++ [⟨a, v, now, root⟩] }
  | _ => l

def run (t : Table) (base : BaseRecord) (s : State) (h : List Act) : Line :=
  h.foldl (Line.step t base) ⟨s, []⟩

def Line.verdicts (l : Line) : List Verdict := l.record.map (·.verdict)

/-- What the line says to each act of a history, in order. -/
def replies (t : Table) (base : BaseRecord) (s : State) (h : List Act) : List Answer :=
  (h.foldl (fun (x : Line × List Answer) a =>
    (x.1.step t base a, x.2 ++ [x.1.answer t base a])) (⟨s, []⟩, [])).2

/-! ## The base as a line -/

/-- The policy a state of the base holds, and its record of the persons. -/
def policyOf (s : State) : Policy :=
  let liveOf := fun (k : Kind) =>
    s.started.filter (fun it => it.kind == k && !s.ended.contains it.id)
  { ways := (liveOf .signInWay).filterMap numOf,
    keys := (liveOf .key).filterMap (fun it =>
      match it.holder, numOf it with
      | .person p, some k => some (p, k)
      | _, _ => none),
    maxLends := (s.started.filter (fun it => it.kind == .lendMax)).getLast?.bind numOf,
    signedIn := (s.started.filter (fun it => it.kind == .vault)).filterMap (fun it =>
      match it.holder with
      | .person p => some p
      | _ => none),
    cap := (s.started.filter (fun it => it.kind == .cap)).getLast?.bind numOf,
    globalRules := (s.started.filter (fun it =>
      it.kind == .globalRule && isLatest s.started it)).filterMap ruleOf,
    lanesByRight :=
      ((s.started.filter (fun it => it.kind == .lanesBy)).getLast?.bind numOf).any (· != 0),
    agents := (liveOf .agentOf).filterMap (fun it =>
      match it.holder, it.place with
      | .agent n, .person p => some (n, p)
      | _, _ => none),
    makers := (liveOf .maker).filterMap (fun it =>
      match it.holder with
      | .person p => some (it.id, .person p, p)
      | _ => none) }

/-- One act of the base. It reads its own record. With **L2** (law 7) its
base point is its own position, so it reads the newest policy. -/
def baseStep (t : Table) (x : Line × BaseRecord) (a : Act) : Line × BaseRecord :=
  let a' := if t.baseAtOwnPosition then { a with stamp := { a.stamp with base := x.2.length } }
            else a
  let l := x.1.step t x.2 a'
  -- law 7: a point for a taken act that changed the policy or a person's record
  let changes := (match a'.place with
                  | .policy | .person _ => true
                  | _ => false) &&
    l.record.length == x.1.record.length + 1 && l.record.getLast?.any (·.verdict == .taken)
  (l, if !t.pointsOnChange || changes then x.2 ++ [policyOf l.state] else x.2)

def runBase (t : Table) (s : State) (h : List Act) : Line × BaseRecord :=
  h.foldl (baseStep t) (⟨s, []⟩, [policyOf s])

/-! ## What a party may see (§10) -/

/-- What a person may read of a line: the rows of the parts she may see now
(laws 35, 37) and the receipts of the acts counted to her; an owner reads
every receipt. A receipt carries the point she was judged at, which is hers
to learn (law 36).

Law 40 gives a refused act to "its sender and the lane's owners". Here the
receipt goes to the root person the act is counted to (law 43): for a person's
own act that is its sender; for an act of her agent, run or stored reaction it
is she, and not the agent, who reads it. That is the first session's choice,
kept: the statements of item 5 take a person's view with what her agents did.
It is wider than law 40's word. -/
structure Seen where
  rows : List Item
  receipts : List Judged
deriving DecidableEq, Repr

def Line.seenBy (l : Line) (p : Nat) : Seen :=
  let owner := l.state.started.any (fun it =>
    it.kind == .ownership && it.holder == .person p && !l.state.ended.contains it.id)
  { rows := l.state.started.filter (fun it =>
      it.kind == .row && maySee l.state (.person p) it.place),
    receipts := l.record.filter (fun j => owner || j.root == .person p) }

/-- What judges a writer and is hers to learn, whether she sees the part or not
(law 36): the part's limit, and its rules that look only at the act. The third
thing, the point she was judged at, is on her receipt (`Line.seenBy`). It
gives her no row, no rule that reads the part, and no count. -/
def Line.hersToLearn (t : Table) (l : Line) (pl : Place) : Option Nat × List Rule :=
  ((l.state.started.filter (fun it => it.kind == .limit && it.place == pl)).getLast?.bind numOf,
   (rulesOf t l.state pl).filter Rule.actOnly)

/-- The permissions a party may see (law 28): those she holds, those she gave
while the permission she gave from still stands, those lent below her, and,
as an owner, every ordinary one. The same four may end it. -/
def Line.rightsSeenBy (l : Line) (who : Party) : List Item :=
  let s := l.state
  let owner := s.started.any (fun it =>
    it.kind == .ownership && it.holder == who && !s.ended.contains it.id)
  s.started.filter (fun it =>
    (it.kind == .given || it.kind == .lent || it.kind == .release) &&
      (owner || it.holder == who ||
        (!it.hangs && it.src.any (fun g =>
          (find s.started g).any (fun x => x.holder == who) && stands s.started s.ended g)) ||
        (ancestors s.started true (s.started.length + 1) it.id).any (fun j =>
          (find s.started j).any (fun x => x.holder == who))))

/-! ## Beside the line: bytes and indexes

No type above this line mentions `Bytes`, and none mentions an index. -/

abbrev Bytes := List (Id × List Nat)

/-- A line with what sits beside it: the bytes of its holds, and an index of
any type folded over the record. -/
structure World (ι : Type) where
  line : Line
  bytes : Bytes := []
  index : ι

/-- One act with the bytes it uploads. A taken act's holds keep the bytes;
bytes for a refused act start no hold (law 46), and neither do bytes for an
act that is only answered; an ended hold's bytes are erased (law 47). -/
def World.step {ι : Type} (t : Table) (base : BaseRecord) (fold : ι → Judged → ι)
    (w : World ι) (x : Act × List Nat) : World ι :=
  let ans := w.line.answer t base x.1
  let l := w.line.step t base x.1
  let added := if ans == .judged .taken then
      (x.1.starts.filter (fun st => st.kind == .hold)).map (fun st => (st.id, x.2))
    else []
  { line := l,
    bytes := (w.bytes ++ added).filter (fun b => !l.state.ended.contains b.1),
    index := match ans, l.record.getLast? with
      | .judged _, some j => fold w.index j
      | _, _ => w.index }

def World.run {ι : Type} (t : Table) (base : BaseRecord) (fold : ι → Judged → ι)
    (w : World ι) (h : List (Act × List Nat)) : World ι :=
  h.foldl (World.step t base fold) w

/-- Reading bytes needs see on the part of the hold (law 46). -/
def World.read {ι : Type} (w : World ι) (who : Party) (hold : Id) : Option (List Nat) :=
  match find w.line.state.started hold with
  | some it =>
    if maySee w.line.state who it.place then (w.bytes.find? (fun b => b.1 == hold)).map (·.2)
    else none
  | none => none

/-! ## Several lanes -/

/-- Lanes by number. An act goes to one lane. A lane that is not made yet is
a line with nothing in it. -/
abbrev Store := List (Nat × Line)

def Store.line (st : Store) (n : Nat) : Option Line :=
  (st.find? (fun e => e.1 == n)).map (·.2)

def Store.step (t : Table) (base : BaseRecord) (st : Store) (x : Nat × Act) : Store :=
  st.map (fun e => if e.1 == x.1 then (e.1, e.2.step t base x.2) else e)

def Store.run (t : Table) (base : BaseRecord) (st : Store) (h : List (Nat × Act)) : Store :=
  h.foldl (Store.step t base) st

/-! ## The two table values -/

/-- The table of `LAWS.md` as committed in `a1bb6a51`, the third pass. Every
field is named. Where a law leaves a thing to data, the value here is that
law's default.

- **Law 52's column** (a default with no rule behind it; **step 0: law 52**).
  One owner alone: `rule`, `limit`, `setting`; the end of a `given` or `lent`
  right; `ownerGive`. T: the end of another's `hold`, `vault` entry or `key`;
  a change to a piece of the policy; a `hand`. The owner act and the close
  take T in the code.
- **Law 53's three defaults**: `voiceDiesWithState`; the voice's `endedBy`
  holds its holder; the voice's `startedBy` is `herself`.
- **Law 39's default**: `stale` is `latest`.
- **Law 21** (**step 0: law 21**): `anyFixedActAnswers` is off, the law as
  written.
- **Law 56** (**P15**): `firstKeyEver` is on, the stricter reading.
- **Law 44**: `maxChain` and `code.maxCauses` are 8. Both numbers are this
  session's. No law gives either (section L: "the mechanisms for laws 43 and
  44"), nothing is claimed for them, and the statements about a chain of
  causes are said for every value of the number.
- **Law 24**: `noSelfGive` is on: nobody gives to herself, which is this
  session's reading of "nobody raises her own standing". "One's own agent or
  run" is not checked: no record says whose an agent is.
- **Law 45**: a release is a lend from a person to a stored reaction. For a
  cause in another lane the gate asks for a release of its own lane, a
  stand-in (`caused`).
- **L22**: the policy's kinds sit in `policy`, and a key, a vault entry and a
  right to make lanes in their person's record. A vault entry stands here for
  "she has signed in" (law 16).
- **Law 55**: who gives a person the right to make lanes is not said. Here any
  one owner of the base does, as law 52 has it for a permission. -/
def Table.v3 : Table :=
  { kinds := [
      (.row, { startedBy := .write, sits := .part, level := .is 3, lasts := .untilReplaced,
               naming := .may }),
      (.given, { startedBy := .give, sits := .part, level := .is 2,
                 endedBy := [.holder, .giverById, .oneOwner] }),
      (.lent, { startedBy := .lend, sits := .part, level := .is 2, lasts := .whileSource,
                endedBy := [.holder, .lenderAbove, .oneOwner] }),
      (.release, { startedBy := .lend, sits := .part, level := .is 2, lasts := .whileSource,
                   endedBy := [.holder, .lenderAbove, .oneOwner] }),
      (.hold, { startedBy := .upload, sits := .part, level := .is 3, endedBy := [.holder,
                .winning] }),
      (.rule, { startedBy := .oneOwner, sits := .part, level := .is 1, lasts := .untilReplaced }),
      (.limit, { startedBy := .oneOwner, sits := .part, level := .is 1, lasts := .untilReplaced }),
      (.setting, { startedBy := .oneOwner, sits := .part, level := .is 1,
                   lasts := .untilReplaced }),
      (.ownership, { startedBy := .ownerAct, sits := .fixed, level := .is 1, endedBy := [.ownerAct],
                     endLevel := 1 }),
      (.ownerState, { startedBy := .winning, sits := .fixed, level := .is 1,
                      lasts := .untilReplaced,
                      naming := .must }),
      (.lane, { startedBy := .making, sits := .fixed, level := .is 1, endedBy := [.winning],
                endLevel := 1 }),
      (.voice, { startedBy := .herself, sits := .fixed, level := .named, lasts := .whileSource,
                 endedBy := [.holder] }),
      (.challenge, { startedBy := .oneOwner, sits := .fixed, level := .is 0, lasts := .mark }),
      (.here, { startedBy := .herself, sits := .fixed, level := .is 0, lasts := .mark }),
      (.globalRule, { startedBy := .winningOrHanded, sits := .policy, level := .is 1,
                      lasts := .untilReplaced,
                      baseOnly := true }),
      (.signInWay, { startedBy := .winningOrHanded, sits := .policy, level := .is 1,
                     endedBy := [.winning, .handed], endLevel := 1,
                     baseOnly := true }),
      (.cap, { startedBy := .winningOrHanded, sits := .policy, level := .is 1,
               lasts := .untilReplaced,
               baseOnly := true }),
      (.lendMax, { startedBy := .winningOrHanded, sits := .policy, level := .is 1,
                   lasts := .untilReplaced,
                   baseOnly := true }),
      (.lanesBy, { startedBy := .winningOrHanded, sits := .policy, level := .is 1,
                   lasts := .untilReplaced,
                   baseOnly := true }),
      (.hand, { startedBy := .winning, sits := .policy, level := .is 1,
                endedBy := [.holder, .oneOwner],
                baseOnly := true }),
      (.key, { startedBy := .ownKey, sits := .person, level := .is 1,
               endedBy := [.holder, .winning],
               baseOnly := true }),
      (.maker, { startedBy := .oneOwner, sits := .person, level := .is 1,
                 endedBy := [.holder, .oneOwner],
                 baseOnly := true }),
      (.vault, { startedBy := .door, sits := .person, level := .is 0,
                 endedBy := [.holder, .winning],
                 baseOnly := true }),
      (.agentOf, { startedBy := .ownRecord, sits := .person, level := .is 1,
                   endedBy := [.recordOwner], baseOnly := true }),
      (.narrowing, { startedBy := .mayEnd, sits := .part, level := .is 2 }),
      (.keyLeave, { startedBy := .winning, sits := .person, level := .is 1,
                    endedBy := [.winning], baseOnly := true })],
    code := { maxAct := 16, perPerson := true, eachStart := true, refuseEmpty := true,
              rulesBySee := true, globalByAct := true, maxCauses := 8 },
    stale := .latest,
    tActsOnState := false,
    signInAtJudging := true,
    baseAtOwnPosition := true,
    anyVoiceAnswers := true,
    holdOfRoot := true,
    maxChain := some 8,
    countHeld := false,
    blindAtOwnStamp := false,
    idsOnce := true,
    causes := true,
    staleIsARule := true,
    closedTakesSilence := true,
    lanesAreMade := true,
    signFixed := true,
    voiceKeepsState := true,
    voiceDiesWithState := true,
    ownerGive := .one,
    noSelfGive := true,
    firstKeyEver := true,
    anyFixedActAnswers := false,
    tInCode := true,
    pointsOnChange := true,
    stopsBySetting := true,
    challengesOwnership := true,
    hiddenIsMissing := true,
    closedTakesTimerOn := true }

/-- The page as written before the third pass: `LAWS.md` as committed in
`4f2c7972`, with none of the changes that `PASS-3.md` asked for. It is kept as
the record of those laws and of their checked clashes. Where that page is
silent the entry takes the reading under which the traces of `PASS-3.md` run,
and the comment names the question.

- **L3**: a give is ended by its giver "while her own still stands", by name.
- **P2, P6**: a voice is an act of the fixed path at level 1, so a closed
  lane takes none; only the owner act names the owner state.
- **P7**: an owner writes on every part of the base (law 28), the parts that
  hold global rules, keys, sign-in ways and caps among them.
- **L1, L2, L4, L6, L17, P4**: off.

The page does not say where a vault entry sits; it is on the fixed path here,
as in `State.base`, so that no reader of a part sees it. -/
def Table.page : Table :=
  { kinds := [
      (.row, { startedBy := .write, sits := .part, level := .is 3, lasts := .untilReplaced,
               naming := .may }),
      (.given, { startedBy := .give, sits := .part, level := .is 2,
                 endedBy := [.holder, .giverByName, .oneOwner] }),
      (.lent, { startedBy := .lend, sits := .part, level := .is 2, lasts := .whileSource,
                endedBy := [.holder, .lenderAbove, .oneOwner] }),
      (.hold, { startedBy := .upload, sits := .part, level := .is 3, endedBy := [.holder,
                .winning] }),
      (.rule, { startedBy := .oneOwner, sits := .part, level := .is 1, lasts := .untilReplaced }),
      (.limit, { startedBy := .oneOwner, sits := .part, level := .is 1, lasts := .untilReplaced }),
      (.setting, { startedBy := .oneOwner, sits := .part, level := .is 1,
                   lasts := .untilReplaced }),
      (.ownership, { startedBy := .ownerAct, sits := .fixed, level := .is 1, endedBy := [.ownerAct],
                     endLevel := 1 }),
      (.ownerState, { startedBy := .winning, sits := .fixed, level := .is 1,
                      lasts := .untilReplaced,
                      naming := .must }),
      (.lane, { startedBy := .nobody, sits := .fixed, level := .is 1, endedBy := [.winning],
                endLevel := 1 }),
      (.voice, { startedBy := .herself, sits := .fixed, level := .is 1, lasts := .whileSource,
                 endedBy := [.holder] }),
      (.challenge, { startedBy := .oneOwner, sits := .fixed, level := .is 1, lasts := .mark }),
      (.here, { startedBy := .herself, sits := .fixed, level := .is 0, lasts := .mark }),
      (.globalRule, { startedBy := .winningOrWrite, sits := .part, level := .is 1,
                      lasts := .untilReplaced,
                      baseOnly := true }),
      (.key, { startedBy := .write, sits := .part, level := .is 3, endedBy := [.holder, .oneOwner],
               baseOnly := true }),
      (.signInWay, { startedBy := .write, sits := .part, level := .is 3, endedBy := [.oneOwner],
                     baseOnly := true }),
      (.cap, { startedBy := .write, sits := .part, level := .is 3, lasts := .untilReplaced,
               baseOnly := true }),
      (.vault, { startedBy := .door, sits := .fixed, level := .is 0, endedBy := [.holder, .winning],
                 baseOnly := true })],
    code := { perPerson := false },
    tActsOnState := false,
    signInAtJudging := false,
    baseAtOwnPosition := false,
    anyVoiceAnswers := false,
    holdOfRoot := false,
    maxChain := none }

/-! ## A first state

Whoever deploys names the base's first owner (law 23), so the base begins
from a state that is given. By law 55 a lane begins from nothing, with its
making act; `State.lane` is a lane as it stands some time after that, with
the owners the statements need. Before the third pass nothing started a lane
(**P12**), and `State.lane` was its first state. -/

def Item.ownership (s : Seat) : Item :=
  { id := s.id, kind := .ownership, holder := .person s.person, payload := .body .none,
    place := .fixed }

/-- A lane: its ownerships, its owner state, and its "open". -/
def State.lane (seats : List Seat) (T : Nat) (stateId laneId : Id)
    (timer : Option Nat := none) (signatures : Bool := false) : State :=
  { started := seats.map Item.ownership ++
      [{ id := stateId, kind := .ownerState, holder := .system,
         payload := .body (.owners { seats := seats, T := T, timer := timer, signatures := signatures }), slot := some (0, 0),
         place := .fixed },
       { id := laneId, kind := .lane, holder := .system, payload := .body .none,
         place := .fixed }] }

/-- The base's first state as the page before the third pass has it: its
ownerships and owner state, and the policy it is deployed with. `ways` are
(id, sign-in way); `keys` are (id, person, key); `persons` are (id, person)
for those who have signed in. Sign-in ways sit in part 0 and keys in part 1.
The base has no "open". -/
def State.base (seats : List Seat) (T : Nat) (stateId : Id) (ways : List (Id × Nat))
    (keys : List (Id × Nat × Nat)) (persons : List (Id × Nat)) : State :=
  { started := seats.map Item.ownership ++
      [{ id := stateId, kind := .ownerState, holder := .system,
         payload := .body (.owners { seats := seats, T := T, timer := none, signatures := true }), slot := some (0, 0),
         place := .fixed }] ++
      ways.map (fun w => { id := w.1, kind := .signInWay, holder := .system,
                           payload := .body (.num w.2), place := .part 0 }) ++
      keys.map (fun k => { id := k.1, kind := .key, holder := .person k.2.1,
                           payload := .body (.num k.2.2), place := .part 1 }) ++
      persons.map (fun p => { id := p.1, kind := .vault, holder := .person p.2,
                              payload := .body .none, place := .fixed }) }

/-- The base's first state under the third pass: the same, with the sign-in
ways in the policy, and each person's key and vault entry in her own record
(law 56, **L22**). -/
def State.base3 (seats : List Seat) (T : Nat) (stateId : Id) (ways : List (Id × Nat))
    (keys : List (Id × Nat × Nat)) (persons : List (Id × Nat)) : State :=
  { started := seats.map Item.ownership ++
      [{ id := stateId, kind := .ownerState, holder := .system,
         payload := .body (.owners { seats := seats, T := T, timer := none, signatures := true }), slot := some (0, 0),
         place := .fixed }] ++
      ways.map (fun w => { id := w.1, kind := .signInWay, holder := .system,
                           payload := .body (.num w.2), place := .policy }) ++
      keys.map (fun k => { id := k.1, kind := .key, holder := .person k.2.1,
                           payload := .body (.num k.2.2), place := .person k.2.1 }) ++
      persons.map (fun p => { id := p.1, kind := .vault, holder := .person p.2,
                              payload := .body .none, place := .person p.2 }) }

/-! ## What the laws assume of a door (law 58)

No gate can check what a door stamps, so no verdict reads these numbers and
no table holds them. A statement about time or freshness carries them as a
hypothesis (`Machine/Statements.lean`). The numbers are data, and none is
chosen (section L). -/

/-- Law 58's distances. `behind` and `ahead`: how far the time a door stamps
may be from the time the act reaches the depot. `lag`: how far behind the
base's newest point the base point it stamps may be. -/
structure Door where
  behind : Nat
  ahead : Nat
  lag : Nat := 0
deriving DecidableEq, Repr

end Machine

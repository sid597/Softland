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

**Edition 3 (run 4, 15 December 2026).** The causes of `run-4/cause-map.md`
are mended here; a comment marked **(C n)** names the cause. An item's id is
the id of the act that starts it and its index (law 54, fifth pass), and an
agent's id is its person and a value (law 60). Both are made by the gate only
where `Table.madeIds` is on: `Table.v5`, the table of the fifth pass.
-/

namespace Machine

/-! ## Stamps (§2) -/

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
voters of a lane are its owners, counted by person (law 18). -/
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

/-- **(C1), law 60 (fifth pass).** An agent's id: "one 16-byte hash of its
person and a value she picks". The model has no hash: the id is what it was
made from. -/
structure AgentId where
  person : Nat
  value : Nat
deriving DecidableEq, Repr, Inhabited

/-- A number stands for an agent's id made from no person (person 0): the
agents of the histories written before the fifth pass. -/
instance : OfNat AgentId n := ⟨⟨0, n⟩⟩

/-- Who holds or sends. Outside agents and runs are `agent`; a stored
reaction, which the core's runner sends for (law 42), is `reaction`. All three
only borrow (law 25). `system` is the name the software writes under
(law 23). -/
inductive Party where
  | person (n : Nat)
  | agent (id : AgentId)
  | system
  | reaction (n : Nat)
  /-- **(D6, edition 4)** Law 24: everyone, as the holder of a give. It never
  sends, holds nothing but a give (and, **after the read**, its narrowings:
  law 26), and nothing is lent to it or from what it holds. What it holds
  reaches persons only: agents, runs and stored reactions only borrow (law 25,
  `Item.heldBy`). -/
  | everyone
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
exact act holds it (law 29). **(C16)** The model has no hash: the digest is a
list of numbers made from the content by one total function
(`Content.code`), written by recursion on the content, so that the kernel can
compute it and two contents have one digest exactly when they are alike. -/
structure Digest where
  code : List Nat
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

/-- **(C9)** The lower of two covers: the narrower one, where one lies within
the other; none where they do not meet. -/
def Covers.meet (c d : Covers) : Option Covers :=
  if c.within d then some c else if d.within c then some d else none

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

/-- **(C1)** The lane a picked id holds. A caused id takes its lane from its
cause, which may sit in another lane. -/
def ActId.lane? : ActId → Option Nat
  | .picked _ l _ => some l
  | .caused _ _ => none

/-- **(C1), law 54 (fifth pass).** An id of an item: the id of the act that
starts it and the item's index in the act. The model has no hash: the id is
what it was made from, so two ids made from different things differ. -/
structure Id where
  act : ActId
  index : Nat
deriving DecidableEq, Repr, Inhabited

/-- The id of the `i`-th item an act starts (law 54, fifth pass). -/
def itemId (a : ActId) (i : Nat) : Id := ⟨a, i⟩

/-- A number stands for an id that no act of the line made: the deploy's id of
that value, as a begun state's items and the histories written before the
fifth pass have them. -/
def Id.ofNat (n : Nat) : Id := ⟨.picked .system 0 n, 0⟩

instance : OfNat Id n := ⟨Id.ofNat n⟩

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
  -- added for the sixth pass (edition 4, D8; K217)
  | lanesPace     -- law 55: the door's pace of making lanes, a number of the base's policy
  | doorDistances -- law 58: the door's distances (behind, ahead, lag), data of the policy
deriving DecidableEq, Repr

/-- **(C13)** What a limit counts (laws 19, 43; K218's default, items
started): the rows and the permissions started in a part, a release among
them. One list, read by the count and by its statement. -/
def Kind.counted : Kind → Bool
  | .row | .given | .lent | .release => true
  | _ => false

/-- **(C14)** The things whose ending only takes away (law 19): a permission,
a release, a hold on bytes, a voice, a key, a hand of the policy, a right to
make lanes, a vault entry. -/
def Kind.endsFreely : Kind → Bool
  | .given | .lent | .release | .hold | .voice | .key | .hand | .maker | .vault => true
  | _ => false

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

/-- A kind of taken act of hers on the fixed path (law 21). **(C15)** `other`
is every taken act of hers on the fixed path: law 21's "any taken act of
hers". -/
inductive FixedAct where
  | here | voice | challenge | ownerAct | close | takeBack
  | other
deriving DecidableEq, Repr

/-- Law 21's default: every taken act of hers on the fixed path stops her
clock. -/
def FixedAct.all : List FixedAct := [.here, .voice, .challenge, .ownerAct, .close, .takeBack, .other]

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

/-- The winning family of an owner state, over its persons (law 18: "Owners
are counted by person"). -/
def OwnerState.family (os : OwnerState) : Family :=
  Family.weighted (os.seats.map (fun s => (s.person, s.weight))) os.T

/-- The persons of the seats that a list of ownership ids names. -/
def OwnerState.personsOf (os : OwnerState) (ids : List Id) : List Nat :=
  (os.seats.filter (fun s => ids.contains s.id)).map (·.person)

/-- What an item holds, a voice apart. **(C16)** `voiceFor`: a voice as an
act's content holds it, the digest of what it agrees to and the owner state it
is given under (law 53). -/
inductive Body where
  | none
  | right (r : Right)
  | row (v : RowVal) (digest : Option Nat := none)
  | owners (os : OwnerState)
  | rule (r : Rule)
  | num (n : Nat)
  | person (p : Nat)
  | piece (k : Kind)
  | voiceFor (d : Digest) (under : Option Id)
  /-- **(D8)** Law 58's three distances: behind, ahead, lag. -/
  | distances (behind ahead lag : Nat)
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
it, what it ended, how many items the line had started before it, and
**(C15)** what the act was: one pair for each here, voice, challenge or owner
act it started (the item's holder), each voice it took back (the voice's
holder), a close (the sender), and `other` for the act itself (the sender). -/
structure Sent where
  who : Party
  ends : List Id
  before : Nat
  acts : List (FixedAct × Party) := []
deriving DecidableEq, Repr

/-- **(D2, edition 4)** Which line a state is (law 54: "one hash of the
sender, the lane and the value she picks"): not said, the base, or lane `n`.
Not said is the default, for a state written by hand: it is read as edition 3
read every line (the base is the line with no "open"). A reached line says
which it is (`Reached.lean`). -/
inductive LineOf where
  | notSaid
  | base
  | lane (n : Nat)
deriving DecidableEq, Repr, Inhabited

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
  /-- **(D2)** Which line this is. The step keeps it. -/
  line : LineOf := .notSaid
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
  /-- **(D1, edition 4)** The sign-in outcome names the deploy in place of a
  sign-in way (laws 23, 31; answer B, road (b)). The gate takes it only in the
  base, from the base's first owner, until the base's line has ever started a
  sign-in way (`Backed`). -/
  deploy : Bool := false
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
  /-- **(D5, edition 4)** Law 39: `:based-on`, kept on every act, a map from an
  id to a whole number, outside what the act says (`contentOf`). No definition
  of the judge reads it. -/
  basedOn : List (Id × Nat) := []
deriving DecidableEq, Repr

/-- The length of the chain of causes that ends at an act. -/
def Act.depth (a : Act) : Nat := (a.cause.map (·.depth)).getD 0

/-- What was sent: the act without what the door stamps on it (law 5). The
line keeps a digest of it beside the id (law 54); the model keeps it whole, so
two things under one id are the same thing exactly when these are equal. Which
fields the digest covers is not said by a law: here it leaves out the stamp
and the sign-in outcome, which the door adds, and **(C16)** the key, which
rides beside the act and signs its digest (law 32). -/
def Act.sent (a : Act) : Act :=
  { a with stamp := {},
           sender := { a.sender with verifier := 0, signedAt := 0, key := none, deploy := false } }

/-- The id is the sender's own (law 54): its first half is who sent the act;
its value is one she picked or, for an act with a cause, that cause. -/
def Act.idOk (a : Act) : Bool :=
  a.id.sender == a.sender.who &&
    (match a.cause, a.id with
     | none, .picked _ _ _ => true
     | some c, .caused _ x => x == c.act
     | _, _ => false)

/-- The ids an act's items get where they are made (law 54, fifth pass): the
`i`-th has the id of the act and `i`. -/
def madeStarts (x : ActId) : Nat → List Start → List Start
  | _, [] => []
  | i, st :: rest => { st with id := ⟨x, i⟩ } :: madeStarts x (i + 1) rest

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

/-- A level. **(D4, edition 4)** A voice no longer takes the level of the act
it names: a closed lane takes any voice (law 20), so `named` left the table. -/
inductive Lvl where
  | is (n : Nat)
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
  /-- **(D2, edition 4)** The lane number the base's picked ids hold: one fixed
  id of the code (sitting 3, answer B). A reached machine has no lane of this
  number. -/
  baseLane : Nat := 0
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
  -- Added for the fifth pass (edition 3). Off in `Table.v3`, on in `Table.v5`.
  /-- **(C1)** Laws 54 and 60, fifth pass. Each item an act starts gets the id
  made from the act's id and its index, whatever number the act wrote, and an
  act names the items it starts by those ids; a person's record that an agent
  is hers is refused unless the agent's id is made from her. Off: the ids are
  the numbers the acts write, as before the fifth pass. -/
  madeIds : Bool := false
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

/-- **(C1)** The act as the gate reads it: where ids are made (law 54, fifth
pass), each item it starts has the id of the act and its index. -/
def Table.idsOf (t : Table) (a : Act) : Act :=
  if t.madeIds then { a with starts := madeStarts a.id 0 a.starts } else a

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
def isBase (started : List Item) (ln : LineOf := .notSaid) : Bool :=
  match ln with
  | .base => true
  | .lane _ => false
  | .notSaid => !started.any (fun it => it.kind == .lane)

/-- A line with nothing on its fixed path: a lane that is not made yet
(law 55). **(D1, D2)** The base is never one, also before its first owner
act (road (b)): a line that says it is the base is not unmade. A state that
does not say which line it is is read as edition 3 read it. -/
def unmade (started : List Item) (ln : LineOf := .notSaid) : Bool :=
  match ln with
  | .base => false
  | _ => !started.any (fun it => it.kind == .lane || it.kind == .ownerState)

/-- The line is the base, where lanes are made by an act. -/
def inBase (t : Table) (started : List Item) (ln : LineOf := .notSaid) : Bool :=
  isBase started ln && !(t.lanesAreMade && unmade started ln)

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

/-- **(C9)** The lower of two rights: the lower of what they cover, and of
each of see, write and give. Where the covers do not meet nothing is left. -/
def Right.meet (r s : Right) : Right :=
  match r.covers.meet s.covers with
  | some c => { covers := c, see := r.see && s.see, write := r.write && s.write,
                give := r.give && s.give }
  | none => { r with see := false, write := false, give := false }

/-- **(C9)** A permission as its narrowings leave it (laws 25, 26): each
narrowing only lowers it, so a later one never lifts an earlier one. -/
def narrowedTo (started : List Item) (it : Item) (r : Right) : Right :=
  (started.filter (fun n => n.kind == .narrowing && n.src == some it.id)).foldl
    (fun acc n => match n.payload with
                  | .body (.right x) => acc.meet x
                  | _ => acc) r

/-- **(C9)** See of a part (law 35: a part is read whole): a right on one
exact act is no see of its part. -/
def seesPart (r : Right) : Bool :=
  r.see && (match r.covers with
            | .part _ => true
            | _ => false)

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

/-- **(after the read: fable R4, neon B6, B7)** An item a party holds: her own
or, for a person, one everyone holds (law 24). Agents, runs and stored
reactions only borrow (law 25), so a give to everyone does not reach them,
and nothing is counted to everyone (laws 43, 44). -/
def Item.heldBy (it : Item) (who : Party) : Bool :=
  it.holder == who || (it.holder == .everyone && who.isPerson)

/-- The rights the act stands on and its sender holds, **(D6)** or, for a
person, everyone holds (law 24; `Item.heldBy`). -/
def stood (a : Act) (started : List Item) : List Item :=
  (a.standsOn.filterMap (find started)).filter (fun it => it.heldBy a.sender.who)

/-- **(C12)** The party an act is counted to (laws 40, 43): a person herself;
an agent, the person the base keeps it for (law 60), else the agent itself ("a
lend to someone else's agent"); a run or a stored reaction, the person at the
root of the first right it stands on. -/
def actRoot (a : Act) (started : List Item) (agents : List (AgentId × Nat) := []) : Party :=
  match a.sender.who with
  | .person p => .person p
  | .agent n =>
    (match agents.find? (·.1 == n) with
     | some (_, p) => .person p
     | none => .agent n)
  | w =>
    (match (stood a started).head? with
     | some it => (rootHolder started (started.length + 1) it.id).getD w
     | none => w)

/-- **(C12)** Law 47: the writer of a hold's bytes. A person herself; **(D3,
edition 4)** for an agent, the person the base keeps it for at the judging
point (law 60, `agents`, as `actRoot` reads her); for an agent the base keeps
for nobody, a run or a stored reaction, the person at the root of the lend
that the hold's row is written under, a lend in the base among them (`roots`,
C3). -/
def writerOf (a : Act) (started : List Item) (roots : List (Id × Nat))
    (row : Option Start) (agents : List (AgentId × Nat) := []) : Party :=
  let ofRoot := fun (w : Party) =>
    (match row.bind (·.src) with
     | some j =>
       (match find started j with
        | some it => (rootHolder started (started.length + 1) it.id).getD w
        | none => ((roots.find? (·.1 == j)).map (fun r => Party.person r.2)).getD w)
     | none => w)
  match a.sender.who with
  | .person p => .person p
  | .agent n =>
    (match agents.find? (·.1 == n) with
     | some (_, p) => .person p
     | none => ofRoot (.agent n))
  | w => ofRoot w

/-- She stands on a live ownership of her own. -/
def ownsNow (a : Act) (started : List Item) : Bool :=
  (stood a started).any (fun it => it.kind == .ownership)

/-- A party may see a place now: she holds a live right with see of it
(**C9**: see of the part). -/
def maySee (s : State) (who : Party) (pl : Place) : Bool :=
  s.started.any (fun it =>
    (it.holder == who || it.holder == .everyone) && (rightNow s.started it pl).any seesPart &&
      stands s.started s.ended it.id)

/-- A party may see an item (laws 28, 35, 36): an owner sees all; a holder
her own; a row or hold where she may see its part; a permission as its giver
while what she gave from stands, or **(C11)** as a lender above it while she
stands; a person's record, that person. -/
def seesItem (s : State) (who : Party) (it : Item) : Bool :=
  s.started.any (fun o => o.kind == .ownership && o.holder == who && !s.ended.contains o.id) ||
  it.holder == who || it.holder == .everyone ||
  (if it.kind == .given || it.kind == .lent || it.kind == .release then
    (!it.hangs && it.src.any (fun g =>
      (find s.started g).any (fun x => x.holder == who) && stands s.started s.ended g)) ||
    (ancestors s.started true (s.started.length + 1) it.id).any (fun j =>
      (find s.started j).any (fun x => x.holder == who) && stands s.started s.ended j)
  else
    match it.place with
    | .part _ => maySee s who it.place
    | .person p => who == .person p
    -- **(after the read, B6b)** a hand is seen by its holder and the base's
    -- owners, who may end it (law 22); law 28's four do not reach it
    | _ => it.kind != .hand)

def distinct {α : Type} [BEq α] : List α → Bool
  | [] => true
  | x :: xs => !xs.contains x && distinct xs

/-- Every item that hangs names an item that was started before it, and that
item is an ownership or a permission: a voice hangs on an ownership, and what
is lent on what it was lent from. **(C2)** A hand lent to one's own agent
hangs on its hand, and **(C3)** a right to make lanes lent to one's own agent
on that right. -/
def hangsOnEarlier : List Item → List (Id × Kind) → Bool
  | [], _ => true
  | it :: rest, seen =>
    (!it.hangs ||
      it.src.any (fun j => seen.any (fun x =>
        x.1 == j && (x.2 == .ownership || x.2 == .given || x.2 == .lent ||
          (x.2 == .hand && (match it.payload with
                            | .body (.piece _) => true
                            | _ => false)) ||
          (x.2 == .maker && it.payload == .body .none))))) &&
    hangsOnEarlier rest ((it.id, it.kind) :: seen)

/-- A state is sound: its ids differ, only started ids are ended, an item that
hangs names a started id, and neither it nor a right sits in a slot.
**(C23)** What hangs, hangs on an item started before it, so nothing hangs on
itself. Decidable, and it mentions no judge. -/
def State.sound (s : State) : Bool :=
  distinct (s.started.map (·.id)) &&
  s.ended.all (s.started.map (·.id)).contains &&
  s.started.all (fun it =>
    (!it.hangs || (it.src.bind (find s.started)).isSome) &&
    (it.slot.isNone || !(it.hangs || it.kind == .given || it.kind == .lent))) &&
  hangsOnEarlier s.started []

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
  -- each id it stands on is started and not ended, up its chain, and is not a
  -- row (law 59); **(C3)** or it is an id of the base that the sender stands on
  -- in a draft (law 55), which the lane has not started; **(C4)** an item of
  -- the lane that it stands on is hers, an owner state or a voice apart
  -- (law 59: "refuses an act that names a right she does not hold")
  a.standsOn.all (fun i =>
    (outside.contains i && (find started i).isNone) ||
    (stands started ended i && !(find started i).any (·.kind == .row) &&
      (find started i).all (fun it =>
        it.holder == a.sender.who || it.holder == .everyone || it.kind == .ownerState ||
          it.kind == .voice))) &&
  -- if it names an item of a slot, the item is of that slot, and for an owner
  -- state it is still the latest
  a.starts.all (namesOk m started a.place)

/-- **Live.** Inputs: the act; started; ended. By law 39 it asks nothing of a
row about "stale". The step calls `liveWith` with the table's meaning, which
is `never` in `Table.v3`. -/
def Live (a : Act) (started : List Item) (ended : List Id) : Bool :=
  liveWith .never a started ended

/-- **(D13, edition 4)** Law 59: "A verdict reads her standing from those ids
and nowhere else." Whether an act may name an item, read only from the ids it
names: an owner, if it stands on her ownership; her own item, by being its
holder (or everyone's, D6); a permission, as its giver or a lender above it
only by an id it stands on that still stands; a row or a hold, by a right it
stands on that sees the part (as `viewOf`); a person's record, that person; a
hand only as its holder. -/
def namesSee (s : State) (a : Act) (it : Item) : Bool :=
  let who := a.sender.who
  let mine := stood a s.started
  mine.any (fun o => o.kind == .ownership) ||
  -- **(after the read: fable R3, neon B11)** an act the owners' voices pass
  -- names what they agreed to: the judge reads that (`tBacked`), not a voice
  -- named here
  it.holder == who || it.holder == .everyone ||
  (if it.kind == .given || it.kind == .lent || it.kind == .release then
    (!it.hangs && it.src.any (fun g =>
      a.standsOn.contains g && (find s.started g).any (fun x => x.heldBy who) &&
        stands s.started s.ended g)) ||
    (ancestors s.started true (s.started.length + 1) it.id).any (fun j =>
      a.standsOn.contains j && (find s.started j).any (fun x => x.holder == who) &&
        stands s.started s.ended j)
  else
    match it.place with
    | .part _ => mine.any (fun x => (rightNow s.started x it.place).any seesPart)
    | .person p => who == .person p
    | _ => it.kind != .hand)

/-- **(C5)** Law 59: "An act that names an item that is not hers is refused in
the same words as one that names an item that is not there." Each id a start
names as its source is a start of the same act, an id of the base she stands
on in a draft, or an item she may see; a row that names the row it replaces
needs see of the part from the rights she names (law 39). The judge answers
the rest `.live`, as it answers an id that is not there. -/
def namesHers (s : State) (a : Act) (outside : List Id := []) : Bool :=
  let seePart := (stood a s.started).any (fun it => (rightNow s.started it a.place).any seesPart)
  a.starts.all (fun st =>
    st.src.all (fun i => a.starts.any (·.id == i) || outside.contains i ||
      (find s.started i).any (namesSee s a)) &&
    (st.kind != .row || st.replaces.isNone || seePart) &&
    -- **(after the read, B6a)** an item of a slot that a start replaces, a row
    -- apart (above, law 39), is one she may see (law 59)
    (st.kind == .row ||
      st.replaces.all (fun i => (find s.started i).any (namesSee s a))))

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
  agents : List (AgentId × Nat) := []
  /-- **(D1, edition 4)** The deploy's lock (law 23), which `judge` sets from
  the state it is given and never from the base's record: open in the base
  while the base's line has never started a sign-in way. Off in a lane and in
  a state that does not say which line it is. -/
  deployOpen : Bool := false
  /-- **(D1)** The base's first owner: the holder of the first item the base's
  line started, if that item is a key (`State.firstOwner`). -/
  firstOwner : Option Party := none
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

/-! ### The digest of a content (C16)

One total function from a content to a list of numbers. Each part is written
as a tag and its fields, and a list as its length and its members, so that no
code is the start of another and the whole is the content again. That it is
one-to-one is a theorem that this file does not prove. -/

def codeBool (b : Bool) : Nat := if b then 1 else 0

def codeOpt {α : Type} (f : α → List Nat) : Option α → List Nat
  | none => [0]
  | some x => 1 :: f x

def codeList {α : Type} (f : α → List Nat) (xs : List α) : List Nat :=
  xs.length :: xs.flatMap f

def Party.code : Party → List Nat
  | .person n => [0, n]
  | .agent i => [1, i.person, i.value]
  | .system => [2]
  | .reaction n => [3, n]
  | .everyone => [4]

def ActId.code : ActId → List Nat
  | .picked s l v => 0 :: s.code ++ [l, v]
  | .caused s c => 1 :: s.code ++ c.code

def Id.code (i : Id) : List Nat := i.act.code ++ [i.index]

def Place.code : Place → List Nat
  | .part n => [0, n]
  | .fixed => [1]
  | .policy => [2]
  | .person p => [3, p]

def Covers.code : Covers → List Nat
  | .part n => [0, n]
  | .exact n d => [1, n] ++ codeList (fun x => [x]) d.code

def Right.code (r : Right) : List Nat :=
  r.covers.code ++ [codeBool r.see, codeBool r.write, codeBool r.give]

def RowVal.code : RowVal → List Nat
  | .value n => [0, n]
  | .hide => [1]
  | .inherit => [2]

def Stale.code : Stale → Nat
  | .latest => 0 | .notReplaced => 1 | .allLive => 2 | .never => 3

def Rule.code : Rule → List Nat
  | .valueAtMost n => [0, n]
  | .rowsAtMost n => [1, n]
  | .bigRowsAtMost o n => [2, o, n]
  | .stale m => [3, m.code]

def Kind.code : Kind → Nat
  | .row => 0 | .given => 1 | .lent => 2 | .hold => 3 | .rule => 4 | .limit => 5
  | .setting => 6 | .ownership => 7 | .ownerState => 8 | .lane => 9 | .voice => 10
  | .challenge => 11 | .here => 12 | .globalRule => 13 | .key => 14 | .signInWay => 15
  | .cap => 16 | .vault => 17 | .release => 18 | .hand => 19 | .lendMax => 20
  | .lanesBy => 21 | .maker => 22 | .agentOf => 23 | .keyLeave => 24 | .narrowing => 25
  | .lanesPace => 26 | .doorDistances => 27

def FixedAct.code : FixedAct → Nat
  | .here => 0 | .voice => 1 | .challenge => 2 | .ownerAct => 3 | .close => 4
  | .takeBack => 5 | .other => 6

def Seat.code (s : Seat) : List Nat := s.id.code ++ [s.person, s.weight]

def OwnerState.code (os : OwnerState) : List Nat :=
  codeList Seat.code os.seats ++ [os.T] ++ codeOpt (fun x => [x]) os.timer ++
    [codeBool os.signatures, 0, codeBool os.voiceDiesWithState, codeBool os.voiceTakenBack,
     codeBool os.voiceLent] ++ codeList (fun f => [f.code]) os.stops

def Body.code : Body → List Nat
  | .none => [0]
  | .right r => 1 :: r.code
  | .row v d => 2 :: v.code ++ codeOpt (fun x => [x]) d
  | .owners os => 3 :: os.code
  | .rule r => 4 :: r.code
  | .num n => [5, n]
  | .person p => [6, p]
  | .piece k => [7, k.code]
  | .voiceFor d u => 8 :: codeList (fun x => [x]) d.code ++ codeOpt Id.code u
  | .distances b a l => [9, b, a, l]

def StartOf.code (st : StartOf Body) : List Nat :=
  st.id.code ++ [st.kind.code] ++ st.holder.code ++ st.payload.code ++
    codeOpt (fun x => [x.1, x.2]) st.slot ++ codeOpt Id.code st.src ++ [codeBool st.hangs] ++
    codeOpt Id.code st.replaces

def Content.code (c : Content) : List Nat :=
  c.place.code ++ codeList StartOf.code c.starts ++ codeList Id.code c.ends

/-- The digest of a content (laws 29, 54): its code. -/
def Content.digest (c : Content) : Digest := ⟨c.code⟩

/-- **(After the read, B3)** The act's own items as a voice and an exact cover
read them (laws 29, 53, 54): an id made from the act's id is named by its
index alone. The act's id holds its sender, and a voice agrees to an act
"whoever sends that act" (law 53); the item's id is made from the act's id
(law 54), so it says nothing more. Any other id is kept. -/
def ActId.inContent : ActId := .caused .system (.picked .system 0 0)

def Id.inAct (x : ActId) (i : Id) : Id :=
  if i.act == x then { i with act := ActId.inContent } else i

def Body.inAct (x : ActId) : Body → Body
  | .owners os => .owners { os with seats := os.seats.map (fun s => { s with id := Id.inAct x s.id }) }
  | b => b

def Start.inAct (x : ActId) (st : Start) : Start :=
  { st with id := Id.inAct x st.id, src := st.src.map (Id.inAct x),
            replaces := st.replaces.map (Id.inAct x),
            payload := (match st.payload with
                        | .body b => .body (Body.inAct x b)
                        | p => p) }

/-- **(C16)** A start as a voice's content holds it: a voice as the digest of
what it agrees to and the state it is given under (law 53). -/
def bodyAll (st : Start) : StartOf Body :=
  { id := st.id, kind := st.kind, holder := st.holder,
    payload := (match st.payload with
                | .body b => b
                | .names c u => .voiceFor c.digest u),
    slot := st.slot, src := st.src, hangs := st.hangs, replaces := st.replaces }

/-- **(after the read: neon B1, B2)** The kinds whose holder is what the act
gives or records for someone, and so part of what a voice agrees to (law 53):
a permission, its narrowing or release, a hand, an ownership, a key or a leave
for one, an agent's record, a vault entry, a right to make lanes, and a hold,
whose holder is its writer (law 47). -/
def Kind.namesItsHolder : Kind → Bool
  | .given | .lent | .narrowing | .release | .hand | .ownership | .key | .keyLeave
  | .agentOf | .vault | .maker | .hold => true
  | _ => false

/-- **(D9, edition 4)** The holder a content writes for a start held by the
act's own sender: one fixed placeholder, so that a voice agrees to an act
"whoever sends that act" (law 53). **(after the read)** Only where the holder
is the sender's own by its kind (a row, K347; an owner state; a control); a
holder the act names for someone is kept even when it is the sender
(`Kind.namesItsHolder`). -/
def Start.forContent (a : Act) (st : Start) : Start :=
  if st.holder == a.sender.who && !st.kind.namesItsHolder then { st with holder := .system }
  else st

/-- The content of an act (§8): what a voice for it agrees to. **(C16)** Every
start is kept, a voice among them, so two voice acts are two contents
(law 53: a voice is used up by the one act it lets through). **(D9)** A start
held by the act's sender is written with one placeholder holder; any other
holder is kept. **(D5)** `:based-on` is not in it (law 39). -/
def contentOf (a : Act) : Content :=
  ⟨a.place, a.starts.map (fun st => bodyAll (Start.inAct a.id (Start.forContent a st))), a.ends⟩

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
its holder's (**C6**: no fallback to the sender), "agent n is hers" apart,
whose holder is the agent and which sits in the sender's. The place is not the
sender's to choose. **(C2)** A lend or a release sits where what it is lent
from sits; no other start that hangs. -/
def placed (t : Table) (a : Act) (started : List Item) : Bool :=
  a.starts.all (fun st =>
    -- **(last round, neon's B2b)** a lend of a hand or of a right to make
    -- lanes, which are not rights on a part, sits only where what it lends
    -- sits: the base's policy, or her record (laws 56, 57)
    (if st.kind == .lent && (match st.payload with | .body (.right _) => false | _ => true) then
       st.src.any (fun j => (find started j).any (·.place == a.place))
     else
      ((t.entry st.kind).sits.admits a.place ||
        ((st.kind == .lent || st.kind == .release) && st.hangs &&
          st.src.any (fun j => (find started j).any (·.place == a.place))))) &&
      -- **(after the read, B13)** a narrowing sits where the permission it
      -- narrows sits (law 57)
      (st.kind != .narrowing || st.src.any (fun j => (find started j).any (·.place == a.place))) &&
      ((t.entry st.kind).sits != .person ||
        a.place.owner? == some (if st.kind == .agentOf then a.sender.who else st.holder))) &&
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
re-open the challenge. Read where the owner state's setting is off; with it
**(C15)** the clock reads the taken acts (`stoppedBySent`). -/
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
her clock. **(D14, edition 4)** `begun` says which items are read as answers
by their holder: the items a state began with, whose sender is not kept. -/
def openChallengesBy (t : Table) (p : Nat) (stops : List FixedAct) (begun : Item → Bool) :
    List Item → List Item
  | [] => []
  | it :: rest =>
    if it.kind == .challenge && it.payload == .body (.person p) &&
        !rest.any (fun x => begun x && answers t p x stops)
    then it :: openChallengesBy t p stops begun rest
    else openChallengesBy t p stops begun rest

/-- The challenges against `p` with no later answer of hers. -/
def openChallenges (t : Table) (p : Nat) (l : List Item) : List Item :=
  openChallengesBy t p FixedAct.all (fun _ => true) l

/-- **(C15)** Law 21: "Any taken act of hers on the fixed path stops the
clock", where the owner state's `stops` holds that kind of act. Read from the
fold of the taken acts on the fixed path: an act taken after the challenge
with a pair of hers whose kind `stops` holds. -/
def stoppedBySent (started : List Item) (sent : List Sent) (stops : List FixedAct) (p : Nat)
    (ch : Item) : Bool :=
  let pos := started.findIdx (fun x => x.id == ch.id)
  -- **(D14, edition 4)** an act of hers: its sender is she (law 21: "any taken
  -- act of hers"), of a kind `stops` holds; the item's holder is not read
  sent.any (fun e =>
    pos < e.before && e.who == .person p && e.acts.any (fun x => stops.contains x.1))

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
    if t.stopsBySetting then
      -- **(after the read, B8b)** an answer of hers that the state holds after
      -- the challenge stops it too: a begun state holds the acts taken before
      -- it began as items, with no `sent` (law 21). **(D14, edition 4)** only
      -- those: an item a taken act started is read by that act's sender in
      -- `sent`, never by its holder ("any taken act of hers", law 21)
      let first := (sent.head?.map (·.before)).getD started.length
      let begun := (started.take first).map (·.id)
      (openChallengesBy t p stops (fun x => begun.contains x.id) since).any
        (fun ch => ch.stamp.time + set ≤ now.time && !stoppedBySent started sent stops p ch)
    else
      (openChallengesBy t p stops (fun _ => true) since).any
        (fun ch => ch.stamp.time + set ≤ now.time)

/-- A removal by silence (law 21): the act ends only ownerships whose time
has run out, and its new state changes nothing else: T becomes the lower of T
and the weight of those who remain. Its voices then need only win in the
reduced sets (§9). `voters` are persons (law 18). -/
def bySilence (t : Table) (a : Act) (started : List Item) (sent : List Sent) (now : Stamp)
    (os : OwnerState) (voters : List Nat) : Bool :=
  match startsState a with
  | none => false
  | some os' =>
    let rest := os.seats.filter (fun s => !a.ends.contains s.id)
    !a.ends.isEmpty && a.starts.length == 1 &&
    a.ends.all (fun o =>
      os.seats.any (fun s => s.id == o && timedOut t started sent os.timer now s.person)) &&
    os' == { os with seats := rest,
                     T := min os.T ((rest.map (·.weight)).foldl (· + ·) 0) } &&
    (os.family.silence (os.personsOf a.ends)).wins voters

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

/-- The owners behind the voices an act cites, by person (law 18): the person
of the seat of the current owner state that each voice's ownership is. -/
def votersOf (a : Act) (started : List Item) : List Nat :=
  let seats := ((ownerState started).map (·.2.seats)).getD []
  ((a.standsOn.filterMap (find started)).filter (fun it => it.kind == .voice)).filterMap
    (fun v => v.src.bind (fun o => (seats.find? (fun s => s.id == o)).map (·.person)))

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
    let voters := os.personsOf (vs.filterMap (·.src))
    (onState || !(t.tActsOnState || (startsState a).isSome)) &&
    -- it starts no voice (**C16**: said by kind)
    a.starts.all (fun st => st.kind != .voice) &&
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
def voiceSigned (t : Table) (started : List Item) (c : Content) (ln : LineOf := .notSaid) :
    Bool :=
  (isBase started ln || ((ownerState started).any (fun x => x.2.signatures))) &&
    (t.tActsOnState ||
      -- **(D4, edition 4)** where every act on the fixed path is signed
      -- (`signFixed`, `mustSign`) the content a voice names is not read here
      (!t.signFixed &&
        (c.starts.any (fun st => st.kind == .ownerState) ||
          c.ends.any (fun e => (find started e).any (fun it => it.kind == .lane)))))

/-- This act makes a lane (law 55): the line is not made yet, and the act
starts its "open". -/
def makes (t : Table) (a : Act) (started : List Item) (ln : LineOf := .notSaid) : Bool :=
  t.lanesAreMade && unmade started ln && a.starts.any (fun st => st.kind == .lane)

/-- Law 32: a key signature is required for every act on the fixed path, in
the base and in a lane that opted in. A making act is signed when the lane is
born with signatures on (a session's reading: the law does not say).
**(C7)** `:system` is not let off: it sends only the door's kinds, none of
which sits on a fixed path. -/
def mustSign (t : Table) (a : Act) (started : List Item) (ln : LineOf := .notSaid) : Bool :=
  t.signFixed && a.place == .fixed &&
    (if unmade started ln then (statesOf a).any (·.signatures)
     else isBase started ln || (ownerState started).any (fun x => x.2.signatures))

/-- The sender stands on a release from the part `src` (law 45): a lend of
kind `release` that she holds, made from a see on that part. **(C10)** It is
read as the lend it is: it ends when the see it was lent from ends, so the
permission it hangs on must still see that part. -/
def released (a : Act) (started : List Item) (src : Place) : Bool :=
  (stood a started).any (fun it =>
    it.kind == .release &&
      (match it.payload, src with
       | .body (.right r), .part p =>
         -- **(after the read, B7)** as its narrowings leave it, and read whole
         -- (laws 26, 35)
         r.part == p && seesPart (narrowedTo started it r)
       | _, _ => false) &&
      it.src.any (fun j => (find started j).any (fun x => (rightNow started x src).any seesPart)))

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

/-- **(C2)** The piece of the base's policy that an item is a hand of
(law 22): a hand, or a lend of one to its holder's own agent (laws 24, 60).
Every reader of a hand reads it here. -/
def handOf (it : Item) : Option Kind :=
  if it.kind == .hand || (it.kind == .lent && it.hangs) then
    (match it.payload with
     | .body (.piece k) => some k
     | _ => none)
  else none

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
    (st : Start) (ln : LineOf := .notSaid) : Bool :=
  match st.kind, st.payload with
  -- **(after the read: fable R2, neon B3; K347)** a row's holder is its
  -- sender (the map's D9; law 23: `:system` holds nothing)
  | .row, .body (.row _ _) => st.holder == a.sender.who
  -- law 23: `:system` holds nothing
  | .given, .body (.right _) => st.holder != .system
  | .lent, .body (.right _) => st.holder != .system
  -- law 22 with 24: a hand is lent as a piece, to one's own agent
  | .lent, .body (.piece _) => st.holder != .system
  -- **(C3)** laws 55, 60: a right to make lanes is lent with no body, to
  -- one's own agent
  | .lent, .body .none => st.holder != .system
  -- law 26: a narrowing names a permission of the same holder, **(C9)** one
  -- that stands
  | .narrowing, .body (.right _) =>
    (st.src.bind (find started)).any (fun it =>
      (it.kind == .given || it.kind == .lent || it.kind == .release) && it.holder == st.holder &&
        stands started ended it.id)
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
  -- law 60 (fifth pass, **C1**): where ids are made, the agent's id is made
  -- from the person who records it
  | .agentOf, .body .none =>
    (match st.holder with
     | .agent n => !t.madeIds || a.sender.who == .person n.person
     | _ => false)
  | .keyLeave, .body _ => st.holder.isPerson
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
      (!voiceSigned t started c ln || signed a si)
  -- **(D9, edition 4)** each of these holds a body, never what a voice holds
  | .hold, .body _ => true
  | .ownership, .body _ => true
  | .lane, .body _ => true
  | .here, .body _ => st.holder == a.sender.who
  -- **(C6)** law 23: `:system` holds nothing; law 25: agents only borrow
  | .vault, .body _ => st.holder.isPerson
  | .maker, .body _ => st.holder.isPerson
  -- **(D8)** laws 55, 58: the door's pace and distances, data of the policy
  | .lanesPace, .body (.num _) => true
  | .doorDistances, .body (.distances _ _ _) => true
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
        -- **(after the read: neon B6)** given from what everyone holds, by a
        -- person (law 28)
        it.src.any (fun g =>
          a.standsOn.contains g &&
            (find started g).any (fun x => x.heldBy a.sender.who) && stands started ended g)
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
      -- **(C2)** a hand, or a hand lent to her own agent
      | .handed => (stood a started).any (fun h => handOf h == some it.kind))

/-- **(C3)** The ids of the base that a draft act stands on: those of its
standing that it names and the lane has not started. -/
def draftNamed (a : Act) (started : List Item) (outside : List Id) : List Id :=
  outside.filter (fun o => a.standsOn.contains o && (find started o).isNone)

/-- Law 47 with law 46: a hold names a row of the same act that carries a
digest of bytes. -/
def holdRow (a : Act) (st : Start) : Option Start :=
  st.src.bind (fun r => a.starts.find? (fun x =>
    x.kind == .row && x.id == r &&
      (match x.payload with
       | .body (.row _ (some _)) => true
       | _ => false)))

/-- **(D1, edition 4)** The base's first owner act (laws 16, 23, 56; answer B,
road (b)): with the deploy's lock open, at a line with nothing on its fixed
path, the base's first owner sends one act that ends nothing and starts one
ownership held by her and one owner state of that one seat. -/
def firstSeat (si : SignIns) (a : Act) (started : List Item) : Bool :=
  si.deployOpen && si.firstOwner == some a.sender.who &&
    !started.any (fun it => it.place == .fixed) && a.ends.isEmpty && a.starts.length == 2 &&
    (match a.starts.filter (fun x => x.kind == .ownership), statesOf a with
     | [o], [os] => o.holder == a.sender.who && os.seats.map (·.id) == [o.id]
     | _, _ => false)

/-- "What she stands on covers what she does", for one start. `outside` and
`roots` are a draft's standing in the base (C3): its ids, and each with the
person at its root. `ln` is which line it is (D2). -/
def startBacked (t : Table) (a : Act) (started : List Item) (sent : List Sent)
    (ended : List Id) (now : Stamp) (si : SignIns) (st : Start) (outside : List Id := [])
    (roots : List (Id × Nat) := []) (ln : LineOf := .notSaid) : Bool :=
  let e := t.entry st.kind
  let mine := stood a started
  let srcItem := st.src.bind (fun i => mine.find? (fun it => it.id == i))
  let srcRight := srcItem.bind (fun it => rightNow started it a.place)
  -- in a draft an agent stands on its lend in the base (laws 3, 55), **(C3)**
  -- only where the act names it: write, and no see
  -- law 29: a right that covers one exact act lets only that act through
  let writeOk := srcRight.any (fun r => r.write && r.reaches a) ||
    st.src.any (fun i => (draftNamed a started outside).contains i)
  let seeOk := mine.any (fun it => (rightNow started it a.place).any seesPart)
  -- the first owner state of a lane, in its making act (law 55); **(D1)** or
  -- the base's first owner state, in its first owner's act at deploy (laws 16,
  -- 23, 56)
  let birth := (makes t a started ln || firstSeat si a started) && st.kind == .ownerState &&
    st.slot == some (0, 0)
  -- law 52: giving a permission from an ownership takes one owner, or T
  let ownerGives := fun (it : Item) =>
    it.kind != .ownership || t.ownerGive == .one || tBacked t a started sent now
  -- law 44: the chain of lends it makes is no longer than the maximum
  let underMax := fun (it : Item) =>
    (match lendMax t.maxChain si.maxLends with
     | some n => chainLength started it.id + 1 ≤ n
     | none => true)
  -- laws 24, 60: one's own agent, as the base keeps it
  let toOwnAgent :=
    (match st.holder, a.sender.who with
     | .agent n, .person p => si.agents.contains (n, p)
     | _, _ => false)
  (!e.baseOnly || inBase t started ln) &&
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
  -- **(D6)** law 24: everyone holds a give, and nothing else; **(after the
  -- read: neon B8)** but a narrowing of it, which its giver makes (law 26)
  (st.holder != .everyone || st.kind == .given || st.kind == .narrowing) &&
  payloadOk t a started ended si st ln &&
  (match codeStarter t st.kind e.startedBy with
   | .write => writeOk && a.sender.who != .system
   | .give =>
     (match st.holder, st.payload, srcItem, srcRight with
      | .person _, .body (.right r), some it, some s =>
        !it.hangs && s.give && r.within s && ownerGives it &&
          !(t.noSelfGive && st.holder == a.sender.who)
      -- **(D6)** law 24: only an owner gives to everyone, from her own
      -- ownership; a right to give does not reach it
      | .everyone, .body (.right r), some it, some s =>
        it.kind == .ownership && it.holder == a.sender.who && s.give && r.within s &&
          ownerGives it
      | _, _, _, _ => false)
   | .lend =>
     (match st.payload, srcItem, srcRight with
      | .body (.right r), some it, some s =>
        -- **(D6)** nothing is lent from a right everyone holds (rule 1's
        -- first cause: its borrowers would share one root)
        it.holder != .everyone && r.within s &&
          (match st.holder with
           | .person _ => s.give && ownerGives it
           -- law 24: to one's own agent (law 60) it comes with holding it;
           -- to anyone else's it needs the right to give
           | .agent n =>
             s.give || (match a.sender.who with
                        | .person p => si.agents.contains (n, p)
                        | _ => false)
           | .reaction _ => s.give
           | .system => false
           -- **(D6)** nothing is lent to everyone
           | .everyone => false) &&
          underMax it
      -- **(C2)** a hand carries no right to give: it is lent only to one's own
      -- agent (laws 22, 24, 60), under law 44's maximum
      | .body (.piece k), some it, _ => handOf it == some k && toOwnAgent && underMax it
      -- **(C3)** a right to make lanes, or a lend of one, lent to one's own
      -- agent (laws 24, 55, 60), under law 44's maximum
      | .body .none, some it, _ =>
        (it.kind == .maker || (it.kind == .lent && it.payload == .body .none)) &&
          toOwnAgent && underMax it
      | _, _, _ => false)
   | .mayEnd => st.src.any (fun i => endBacked t a started sent ended now i)
   | .upload =>
     -- **(C12)** law 47: the hold is its writer's, the person at the root of
     -- the lend its row is written under
     (holdRow a st).isSome &&
       st.holder == (if t.holdOfRoot then writerOf a started roots (holdRow a st) si.agents
                     else a.sender.who)
   | .oneOwner => ownsNow a started
   | .ownerAct =>
     (startsState a).any (fun os =>
       os.seats.any (fun s => s.id == st.id && st.holder == .person s.person))
   | .winning => tBacked t a started sent now || birth
   | .winningOrWrite => tBacked t a started sent now || writeOk
   | .winningOrHanded =>
     -- W, or the holder of a hand of this piece of the policy (law 22, **L24**;
     -- **C2**: a hand lent to her own agent among them)
     tBacked t a started sent now || mine.any (fun it => handOf it == some st.kind)
   | .herself => ownsNow a started || (st.kind == .voice && voiceLentBy a started st)
   | .ownRecord => a.place.owner? == some a.sender.who
   | .door => a.sender.who == .system
   | .nobody => false
   | .making =>
     -- a lane is born with one owner (law 55): the act starts one "open" and
     -- says one owner state, of one seat
     -- (**after the read: neon B12**) in the line it is (D2)
     makes t a started ln && (a.starts.filter (fun x => x.kind == .lane)).length == 1 &&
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
            -- **(after the read, B2)** unsigned, she starts one key (law 56)
            ((a.starts.filter (fun x => x.kind == .key)).length == 1 &&
              (!started.any (fun it =>
                  it.kind == .key && it.holder == .person p &&
                    (t.firstKeyEver || !ended.contains it.id)) ||
                -- a new first key, on the owners' leave (law 56)
                (!started.any (fun it =>
                    it.kind == .key && it.holder == .person p && !ended.contains it.id) &&
                  leaveFor started ended p))))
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

/-- **(C8)** Law 32's one exception: she adds a key for herself, in her own
record, while she holds none (law 56). -/
def firstKey (a : Act) (started : List Item) (ended : List Id) : Bool :=
  -- **(after the read, B2)** one key: a second in the same act is a further
  -- key, and is signed (laws 32, 56)
  a.ends.isEmpty && a.starts.length == 1 &&
  a.starts.all (fun st => st.kind == .key && st.holder == a.sender.who) &&
  a.place.owner? == some a.sender.who && !holdsKey a.sender.who started ended

/-- **Backed.** Inputs: the act; started; ended; the judging point; the
base's sign-in ways, keys and longest chain of lends at it; the table. -/
def Backed (a : Act) (started : List Item) (sent : List Sent) (ended : List Id) (now : Stamp)
    (si : SignIns) (t : Table) (outside : List Id := []) (roots : List (Id × Nat) := [])
    (ln : LineOf := .notSaid) : Bool :=
  -- the act sits where the table says
  placed t a started &&
  -- **(D6)** everyone never sends (law 24)
  a.sender.who != .everyone &&
  -- **(C7)** law 23: `:system` is only the name the software writes under; it
  -- sends what the table gives the door, and nothing else
  (a.sender.who != .system ||
    (a.ends.isEmpty && a.standsOn.isEmpty &&
      a.starts.all (fun st => (t.entry st.kind).startedBy == .door))) &&
  -- the sender is who the act says, through a way that is live at the judging
  -- point (laws 30, 31); the core's runner signs in through none
  ((t.causes && a.sender.who.isReaction) ||
    -- **(D1, edition 4)** the deploy's outcome in place of a sign-in way
    -- (laws 23, 31): only while the lock is open; before the base has a first
    -- owner only her first key, then only from that first owner
    (if a.sender.deploy then
       si.deployOpen &&
         ((si.firstOwner.isNone && firstKey a started ended) ||
           si.firstOwner == some a.sender.who)
     else si.ways.contains a.sender.verifier)) &&
  -- her key signs where the place asks (law 32)
  (!mustSign t a started ln || signed a si) &&
  -- **(C8)** every act on a person's keys is signed by a key of the sender's,
  -- her first key apart (law 32)
  (!(t.signFixed && onKeys a started) || signed a si || firstKey a started ended) &&
  -- the cause the core stamped (laws 42, 44, 45)
  (!t.causes || caused t a started) &&
  -- **(C18)** law 53: a voice is an act of its own, which starts nothing else
  -- and ends nothing
  (!a.starts.any (·.kind == .voice) || (a.starts.length == 1 && a.ends.isEmpty)) &&
  -- what she stands on covers what she does (whose each id is, is `Live`'s:
  -- **C4**, **C5**)
  a.starts.all (fun st => startBacked t a started sent ended now si st outside roots ln) &&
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
  /-- **(D8, edition 4)** Law 55: the door's pace of making lanes. No verdict
  reads it. -/
  lanesPace : Option Nat := none
  /-- **(D8)** Law 58: the door's distances (behind, ahead, lag). No verdict
  reads them yet. -/
  distances : Option (Nat × Nat × Nat) := none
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
     | .body (.row (.value x) _) => over < x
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
  | .body (.row val _) =>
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
        ((pol.makers.map (·.2)).contains (a.sender.who, s.person) &&
          -- **(last round, fable's B3)** an agent makes a lane for the person
          -- the base keeps it for (laws 55, 60: "the person whose agent made
          -- it" reads that fact)
          (match a.sender.who with
           | .agent n => pol.agents.contains (n, s.person)
           | _ => true))) &&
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
           -- **(D1, edition 4)** law 16's one exception: the base's first owner,
           -- seated at deploy while the lock is open (law 23)
           (pol.signedIn.contains p || (pol.deployOpen && pol.firstOwner == some (.person p))) &&
             (!(o == .base || os.any (·.signatures)) || pol.keys.any (fun k => k.1 == p))
         | _ => false)) then some .code
  -- the base's policy judges the making of a lane, and nothing else on a
  -- fixed path (laws 19, 55)
  else if o == .unmade && a.starts.any (fun st => st.kind == .lane) && !mayMake pol a then
    some .policy
  -- close reaches levels 1 to 3
  else if o == .closed && 1 ≤ level then some .close
  -- limits reach levels 2 and 3, and only acts in a part (law 19)
  else if 2 ≤ level &&
      (match a.place with
       | .part _ => true
       | _ => false) &&
      (match limitInForce v.limit pol.cap with
       -- **(D11, edition 4)** law 19: the act's counted starts (`Kind.counted`)
       | some n => n < v.count + (a.starts.filter (fun st => st.kind.counted)).length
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

/-- The level of an end. **(C14)** The end of a thing whose ending does not
only take away (law 19) is at level 1 at least: it changes the owners or the
lane, so a closed lane does not take it (law 20). -/
def endLevel (t : Table) (started : List Item) (e : Id) : Nat :=
  match find started e with
  | some it =>
    if it.kind.endsFreely then (t.entry it.kind).endLevel
    else max 1 (t.entry it.kind).endLevel
  -- **(after the read, B12b)** the end of an id that is not there does not
  -- only take away (law 20)
  | none => 1

/-- The level of the act a voice names. A voice for a removal by silence, by
its shape, is at level 0 where a closed lane takes one (law 20). -/
def contentLevel (t : Table) (started : List Item) (c : Content) : Nat :=
  if (t.closedTakesSilence && silentShape started c) ||
      (t.closedTakesTimerOn && timerOnShape started c) then 0
  -- **(after the read, B12b)** an act that starts and ends nothing does not
  -- only take away (law 20)
  else if c.starts.isEmpty && c.ends.isEmpty then 1
  else
    maxOf (c.starts.map (fun st =>
        match (t.entry st.kind).level with
        | .is n => n) ++ c.ends.map (endLevel t started))

/-- The level of an act: the highest level of what it starts and ends.
**(D4, edition 4)** A voice is at its own level, 0 in `Table.v3` (law 20: "a
closed lane takes any voice"); `contentLevel` is no longer read by the judge. -/
def Act.level (t : Table) (started : List Item) (a : Act) : Nat :=
  maxOf (a.starts.map (fun st =>
      match (t.entry st.kind).level with
      | .is n => n) ++ a.ends.map (endLevel t started))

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

/-- The count a limit is held against (**L5**: law 43): the things counted
(**C13**: `Kind.counted`) started in the part by acts of the same root
person. -/
def countFor (t : Table) (s : State) (a : Act) (agents : List (AgentId × Nat) := []) : Nat :=
  let root := actRoot a s.started agents
  -- law 43: a thing is counted to the root its act was counted to
  (s.started.filter (fun it =>
    it.place == a.place && it.kind.counted &&
    it.root == root &&
    (!t.countHeld ||
      -- **(after the read: neon B4, B5)** a row counts while it is a live row
      -- of its cell: without `:replaces` both writes are kept (law 39), so
      -- another's write into the cell does not move her count (laws 36, 43)
      (if it.kind == .row then
         (liveRows (slotItems s.started .row it.place it.slot)).any (·.id == it.id)
       else stands s.started s.ended it.id)))).length

/-- The rules of a place: its latest stored rules and, where "stale" is a rule
of the part (law 39), the code's default for it unless the part stores its
own. -/
def rulesOf (t : Table) (s : State) (pl : Place) : List Rule :=
  let rs := (s.started.filter (fun it =>
    it.kind == .rule && it.place == pl && isLatest s.started it)).filterMap ruleOf
  if t.staleIsARule && !rs.any Rule.isStale then rs ++ [.stale t.stale] else rs

/-- What the refusers are given. **(C4)** The rows are given where a right
the act names sees the part (law 59: "from those ids and nowhere else";
law 13), the test that `startBacked` makes of see. -/
def viewOf (t : Table) (s : State) (a : Act) (agents : List (AgentId × Nat) := []) : View :=
  { rows := if (stood a s.started).any (fun it => (rightNow s.started it a.place).any seesPart)
            then some (s.started.filter (fun it => it.kind == .row && it.place == a.place))
            else none,
    rules := rulesOf t s a.place,
    limit := (s.started.filter (fun it =>
      it.kind == .limit && it.place == a.place)).getLast?.bind numOf,
    count := countFor t s a agents }

def openOf (s : State) : Open :=
  match s.line, s.started.find? (fun it => it.kind == .lane) with
  -- **(D2)** a line that says it is the base is the base
  | .base, _ => .base
  -- **(after the read: neon B12)** a line that says it is a lane and holds no
  -- "open" is a lane not made yet, not the base (D2)
  | .lane _, none => .unmade
  | _, none => .base
  | _, some it => if s.ended.contains it.id then .closed else .open

/-- The lane's "open", as the refusers are given it: a lane that is not made
yet is neither the base nor open. -/
def openFor (t : Table) (s : State) : Open :=
  if t.lanesAreMade && unmade s.started s.line then .unmade else openOf s

/-- The base as a line reads it: its policy after each of its points. A door
stamps only a base point that exists (law 5), so a later point reads the
newest. -/
abbrev BaseRecord := List Policy

def BaseRecord.at (b : BaseRecord) (n : Nat) : Policy :=
  b.getD (min n (b.length - 1)) {}

/-- **(C3)** Law 55: a lane that an agent made is a draft (for now never
taken over). In it the agent stands on its lend in the base (law 3): the ids
of the base's rights to make lanes that it holds, at the root of which is the
lane's owner, each with that person. The making act's owner state is the
agent's own (its holder is its sender). -/
def draftPairs (pol : Policy) (s : State) (a : Act) : List (Id × Nat) :=
  match (s.started.filter (fun it => it.kind == .ownerState)).head?, ownerState s.started,
      a.sender.who with
  | some first, some (_, os), .agent n =>
    if first.holder == .agent n then
      (pol.makers.filter (fun m =>
        m.2.1 == .agent n && os.seats.any (fun seat => seat.person == m.2.2))).map
        (fun m => (m.1, m.2.2))
    else []
  | _, _, _ => []

/-- **(D1, edition 4)** The deploy's lock (law 23), as the judge reads it from
the state it is given, never from the base's record: open while this line is
the base and has never started a sign-in way (`started` keeps an ended way). -/
def State.deployOpen (s : State) : Bool :=
  s.line == .base && !s.started.any (fun it => it.kind == .signInWay)

/-- **(D1)** The base's first owner: the holder of the first item the base's
line started, if that item is a key. -/
def State.firstOwner (s : State) : Option Party :=
  match s.line, s.started.head? with
  | .base, some it => if it.kind == .key then some it.holder else none
  | _, _ => none

def SignIns.atDeploy (si : SignIns) (s : State) : SignIns :=
  { si with deployOpen := s.deployOpen, firstOwner := s.firstOwner }

def Policy.atDeploy (p : Policy) (s : State) : Policy :=
  { p with deployOpen := s.deployOpen, firstOwner := s.firstOwner }

/-- The ids of a draft's standing in the base. -/
def draftStanding (pol : Policy) (s : State) (a : Act) : List Id :=
  (draftPairs pol s a).map (·.1)

/-- The verdict of the three functions on an act in a state. An act that is
not backed because it sits in the wrong place is refused in the code's name:
`Backed` is asked, since it reads started and the table, and no data can lift
the check. **(C5)** An id she may not name is answered as one that is not
there. -/
def judge (t : Table) (base : BaseRecord) (s : State) (a₀ : Act) : Verdict :=
  let a := t.idsOf a₀
  let now := judgingPoint t s a
  -- **(D1)** the deploy's lock and first owner, from the state it is given
  let pol := (base.at now.base).atDeploy s
  let si := (base.at (if t.signInAtJudging then now.base else a.stamp.base)).toSignIns.atDeploy s
  let roots := if t.lanesAreMade then draftPairs pol s a else []
  let outside := roots.map (·.1)
  -- **(after the read: fable R3, neon B11)** an act the owners' voices pass
  -- (`tBacked`; laws 52, 53: "whoever sends that act") names what they agreed
  -- to; any other names only what the ids it names let her (law 59)
  let voiced := tBacked t a s.started s.sent now
  if !liveWith t.staleInLive a s.started s.ended outside || (!voiced && !namesHers s a outside) ||
      -- **(last round, neon's B6c)** a voice of another that it names is one
      -- it counts: one that agrees to this act (law 59: "the voices it
      -- counts"); any other is answered as an id that is not there
      !a.standsOn.all (fun i => (find s.started i).all (fun it =>
        it.kind != .voice || it.holder == a.sender.who ||
          (match it.payload with
           | .names c _ => c == contentOf a
           | _ => false))) ||
      -- **(D13, edition 4)** what she may end is read from the ids it names
      -- (law 59)
      (t.hiddenIsMissing && !voiced &&
        !a.ends.all (fun e => (find s.started e).all (namesSee s a))) then
    .refused .live
  else if !Backed a s.started s.sent s.ended now si t outside roots s.line then
    .refused (if placed t a s.started then .backed else .code)
  else
    match refuser a (viewOf t s a pol.agents) (openFor t s) pol (levelAt t s now a) t.code with
    | some w => .refused w
    | none => .taken

/-- A taken act starts items, ends ids and moves its place's clock. The clock
never goes back. -/
def isPermission (k : Kind) : Bool :=
  k == .given || k == .lent || k == .release || k == .hand

/-- **(C15)** What a taken act on the fixed path was, as the clock reads it
(law 21). -/
def fixedActsOf (a : Act) (started : List Item) : List (FixedAct × Party) :=
  let named :=
    a.starts.filterMap (fun st =>
      if st.kind == .here then some (.here, st.holder)
      else if st.kind == .voice then some (.voice, st.holder)
      else if st.kind == .challenge then some (.challenge, st.holder)
      else if st.kind == .ownerState then some (.ownerAct, st.holder)
      else none) ++
    a.ends.filterMap (fun e => (find started e).bind (fun it =>
      if it.kind == .voice then some (.takeBack, it.holder)
      else if it.kind == .lane then some (.close, a.sender.who)
      else none))
  -- **(after the read, B8a)** an act of none of the kinds the setting names is
  -- `other`; an act of one of them is that kind alone, so a kind left out of
  -- `stops` leaves the act out (law 21)
  if named.isEmpty then [(.other, a.sender.who)] else named

/-- **(D7, edition 4)** What a taken act used, which it ends with it. Law 53:
"A voice is used up by the one act it lets through, whoever sends that act."
Law 29 with law 26 (the session's line of 26 to 28 November, entry 1): a
cover of one exact act lets that act through once. So: (a) each voice the act
stands on that agrees to it; (b) each right it stands on that a start names
as its source and whose right now covers one exact act, and each right above
it in its chain of lends whose own cover is that act. An id the act ends by
name, or one already ended, is not named again. -/
def usedBy (s : State) (a : Act) : List Id :=
  let voices := a.standsOn.filter (fun i => (find s.started i).any (fun it =>
    it.kind == .voice &&
      (match it.payload with
       | .names c _ => c == contentOf a
       | _ => false)))
  -- **(after the read: fable R1, neon B9, B10)** a cover is used by a start
  -- it backs as a write, in the act it reaches (law 29): a lend, a give or a
  -- narrowing made from it is not its use (laws 24, 26); a right above it is
  -- read as it stands now, narrowed (law 26)
  let writes := a.starts.filter (fun st => !isPermission st.kind && st.kind != .narrowing)
  let covers := ((writes.filterMap (·.src)).filter (fun i => a.standsOn.contains i)).flatMap
    (fun i =>
      match find s.started i with
      | some it =>
        (match rightNow s.started it a.place with
         | some r =>
           (match r.covers with
            | .exact _ _ =>
              if r.reaches a then
                i :: (ancestors s.started true (s.started.length + 1) i).filter (fun j =>
                  (find s.started j).any (fun x =>
                    (rightNow s.started x a.place).any (fun xr => xr.covers == r.covers)))
              else []
            | .part _ => [])
         | none => [])
      | none => [])
  ((voices ++ covers).filter (fun i => !a.ends.contains i && !s.ended.contains i)).foldl
    (fun acc i => if acc.contains i then acc else acc ++ [i]) []

def State.take (s : State) (a : Act) (now : Stamp) (root : Party := actRoot a s.started) :
    State :=
  { started := s.started ++ a.starts.map (fun st =>
      { st with place := a.place, stamp := now, root := root,
                giver := if isPermission st.kind then some a.sender.who else none,
                givenFrom := if isPermission st.kind && !st.hangs then st.src else none,
                lentFrom := if isPermission st.kind && st.hangs then st.src else none }),
    -- **(D7)** and what it used
    ended := s.ended ++ a.ends ++ usedBy s a,
    reached := (a.place, now.later (reachedOf s a.place)) ::
      s.reached.filter (fun r => r.1 != a.place),
    sent := if a.place == .fixed then
              s.sent ++ [{ who := a.sender.who, ends := a.ends, before := s.started.length,
                           acts := fixedActsOf a s.started }]
            else s.sent,
    line := s.line }

/-- The three functions and the three components: what one act does to a
state. The line's record is read in `Line.step`. -/
def step (t : Table) (base : BaseRecord) (s : State) (a : Act) : State × Verdict :=
  let v := judge t base s a
  let now := judgingPoint t s a
  (if v == .taken then s.take (t.idsOf a) now (actRoot a s.started (base.at now.base).agents)
   else s, v)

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

/-- **(C1)** The lane the line's picked ids hold (law 54): **(after the read,
B1)** that of the first act it took under a picked id. A refused act changes
nothing (law 2), so it sets no lane. -/
def Line.laneOf (l : Line) : Option Nat :=
  l.record.findSome? (fun j =>
    if j.act.idOk && j.verdict == .taken then j.act.id.lane? else none)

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
- **(C1)** an act whose picked id holds another lane than the line's ids is
  refused in the code's name (law 54: the lane is in the id; a caused id
  takes its lane from its cause and is not asked);
- an act under an id the line holds is not judged: the same act is answered
  with the kept verdict, another thing gets a word;
- an act whose cause is not true to the record is refused in the code's
  name;
- any other act is judged by the three functions. -/
def Line.answer (t : Table) (base : BaseRecord) (l : Line) (a : Act) : Answer :=
  if !t.idsOnce then .judged (judge t base l.state a)
  else if !a.idOk then .judged (.refused .code)
  else
    -- **(after the read, B10)** the record is read before the lane: an act
    -- under an id the line holds is answered, whatever its lane (law 54)
    match l.held a.id with
    | some j => if (t.idsOf j.act).sent == (t.idsOf a).sent then .again j.verdict else .used
    | none =>
      -- **(D2, edition 4)** a line that says which it is holds the lane in a
      -- picked id against its own number, the base's being one constant of
      -- the code (law 54); a line that does not say reads its first taken id
      if (match a.id.lane?, l.state.line, l.laneOf with
          | some x, .base, _ => x != t.code.baseLane
          | some x, .lane n, _ => x != n
          | some x, .notSaid, some y => x != y
          | _, _, _ => false) then .judged (.refused .code)
      -- only a stored reaction's cause is held against the record: a person's
      -- act with a cause is refused in one name, whatever the line holds
      else if t.causes && a.sender.who.isReaction && !l.causeOk a then .judged (.refused .code)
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
    { state := if v == .taken then l.state.take (t.idsOf a) now root else l.state,
      -- **(after the read, B4a)** the record keeps the act with the ids the
      -- state started (law 54): where ids are made, the made ones
      record := l.record ++ [⟨t.idsOf a, v, now, root⟩] }
  | _ => l

def run (t : Table) (base : BaseRecord) (s : State) (h : List Act) : Line :=
  h.foldl (Line.step t base) ⟨s, []⟩

def Line.verdicts (l : Line) : List Verdict := l.record.map (·.verdict)

/-- What the line says to each act of a history, in order. -/
def replies (t : Table) (base : BaseRecord) (s : State) (h : List Act) : List Answer :=
  (h.foldl (fun (x : Line × List Answer) a =>
    (x.1.step t base a, x.2 ++ [x.1.answer t base a])) (⟨s, []⟩, [])).2

/-! ## The base as a line -/

/-- The policy a state of the base holds, and its record of the persons.
**(C3)** A right to make lanes lent to one's own agent is kept while it
stands, with the person at its root. -/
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
    lanesPace := (s.started.filter (fun it => it.kind == .lanesPace)).getLast?.bind numOf,
    distances := (s.started.filter (fun it => it.kind == .doorDistances)).getLast?.bind
      (fun it => match it.payload with
                 | .body (.distances b a l) => some (b, a, l)
                 | _ => none),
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
      | _ => none) ++
      (s.started.filter (fun it => it.kind == .lent && it.payload == .body .none &&
          stands s.started s.ended it.id &&
          -- **(after the read, B14)** at the root of its chain, a right to make
          -- lanes (law 55)
          ((ancestors s.started true (s.started.length + 1) it.id).getLast?.bind
            (find s.started)).any (·.kind == .maker))).filterMap (fun it =>
        match it.holder, rootHolder s.started (s.started.length + 1) it.id with
        | .agent n, some (.person p) => some (it.id, .agent n, p)
        | _, _ => none) }

/-- One act of the base. It reads its own record. With **L2** (law 7) its
base point is its own position, so it reads the newest policy. -/
def baseStep (t : Table) (x : Line × BaseRecord) (a : Act) : Line × BaseRecord :=
  -- **(D10, edition 4)** law 5: stamped at the newest point that exists
  let a' := if t.baseAtOwnPosition then
              { a with stamp := { a.stamp with base := x.2.length - 1 } }
            else a
  let l := x.1.step t x.2 a'
  -- law 7: a point for a taken act that changed the policy or a person's record
  -- **(after the read, B2a)** or that changed what the policy holds, wherever
  -- it sits (a lend of a right to make lanes, or its end, on a part)
  let changes := ((match a'.place with
                   | .policy | .person _ => true
                   | _ => false) || policyOf l.state != policyOf x.1.state) &&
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
own act that is its sender; for an act of her agent (**C12**: an agent the
base keeps as hers), run or stored reaction it is she, and not the agent, who
reads it. -/
structure Seen where
  rows : List Item
  receipts : List Judged
deriving DecidableEq, Repr

def Line.seenBy (l : Line) (p : Nat) : Seen :=
  let owner := l.state.started.any (fun it =>
    it.kind == .ownership && it.holder == .person p && !l.state.ended.contains it.id)
  { rows := l.state.started.filter (fun it =>
      it.kind == .row && maySee l.state (.person p) it.place),
    -- **(D12, edition 4)** law 40: the acts she sent, an agent's acts counted
    -- to her (law 60), and every receipt for an owner; by nobody else
    receipts := l.record.filter (fun j =>
      owner || j.act.sender.who == .person p ||
        ((match j.act.sender.who with
          | .agent _ => true
          | _ => false) && j.root == .person p)) }

/-- **(C20)** Law 40: what any party may read of a line, an agent among them:
the rows of the parts it may see, and the receipts of the acts it sent or that
are counted to it; an owner reads every receipt. -/
def Line.seenByParty (l : Line) (who : Party) : Seen :=
  let owner := l.state.started.any (fun it =>
    it.kind == .ownership && it.holder == who && !l.state.ended.contains it.id)
  { rows := l.state.started.filter (fun it => it.kind == .row && maySee l.state who it.place),
    -- **(D12, edition 4)** law 40, as `Line.seenBy`
    receipts := l.record.filter (fun j =>
      owner || j.act.sender.who == who ||
        ((match j.act.sender.who with
          | .agent _ => true
          | _ => false) && j.root == who)) }

/-- What judges a writer and is hers to learn, whether she sees the part or not
(law 36): the part's limit, and its rules that look only at the act. The third
thing, the point she was judged at, is on her receipt (`Line.seenBy`). It
gives her no row, no rule that reads the part, and no count. -/
def Line.hersToLearn (t : Table) (l : Line) (pl : Place) : Option Nat × List Rule :=
  ((l.state.started.filter (fun it => it.kind == .limit && it.place == pl)).getLast?.bind numOf,
   (rulesOf t l.state pl).filter Rule.actOnly)

/-- **(C20)** What judges a writer and is hers to learn (law 36), the base's
part among it: the part's limit and its rules that look only at the act, and
the base's cap and global rules at its newest point. -/
structure Learn where
  limit : Option Nat
  rules : List Rule
  cap : Option Nat
  globalRules : List Rule
deriving DecidableEq, Repr

def Line.hersToLearnAt (t : Table) (base : BaseRecord) (l : Line) (pl : Place) : Learn :=
  let pol := base.at base.length
  { limit := (l.hersToLearn t pl).1, rules := (l.hersToLearn t pl).2,
    cap := pol.cap, globalRules := pol.globalRules }

/-- The permissions a party may see (law 28): those she holds, those she gave
while the permission she gave from still stands, those lent below her while
**(C11)** she stands, and, as an owner, every ordinary one. The same four may
end it. -/
def Line.rightsSeenBy (l : Line) (who : Party) : List Item :=
  let s := l.state
  let owner := s.started.any (fun it =>
    it.kind == .ownership && it.holder == who && !s.ended.contains it.id)
  s.started.filter (fun it =>
    (it.kind == .given || it.kind == .lent || it.kind == .release) &&
      -- **(after the read: neon B6, B8)** what everyone holds, a person holds
      -- (law 28: its holder and its giver see it)
      (owner || it.heldBy who ||
        (!it.hangs && it.src.any (fun g =>
          (find s.started g).any (fun x => x.heldBy who) && stands s.started s.ended g)) ||
        (ancestors s.started true (s.started.length + 1) it.id).any (fun j =>
          (find s.started j).any (fun x => x.holder == who) && stands s.started s.ended j)))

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
      ((t.idsOf x.1).starts.filter (fun st => st.kind == .hold)).map (fun st => (st.id, x.2))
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
  session's reading of "nobody raises her own standing".
- **Law 45**: a release is a lend from a person to a stored reaction. For a
  cause in another lane the gate asks for a release of its own lane, a
  stand-in (`caused`).
- **L22**: the policy's kinds sit in `policy`, and a key, a vault entry and a
  right to make lanes in their person's record. A vault entry stands here for
  "she has signed in" (law 16).
- **Law 55**: who gives a person the right to make lanes is not said. Here any
  one owner of the base does, as law 52 has it for a permission.
- **(C14)** Law 26: a narrowing is not an ending, and it only takes away
  (law 19): it is at level 0. -/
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
      -- **(D4, edition 4)** law 20: "A closed lane takes any voice": a voice is
      -- at level 0, and the act it is for is judged at its own level
      (.voice, { startedBy := .herself, sits := .fixed, level := .is 0, lasts := .whileSource,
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
      -- **(D4, edition 4)** law 20 (sixth pass): a closed lane takes "the
      -- ending or the narrowing of a permission": level 0, under no limit
      (.narrowing, { startedBy := .mayEnd, sits := .part, level := .is 0 }),
      (.keyLeave, { startedBy := .winning, sits := .person, level := .is 1,
                    endedBy := [.winning], baseOnly := true }),
      -- **(D8, edition 4)** laws 9, 55, 58 (K217): the door's pace of making
      -- lanes and its distances, numbers of the base's policy, as `cap`
      (.lanesPace, { startedBy := .winningOrHanded, sits := .policy, level := .is 1,
                     lasts := .untilReplaced, baseOnly := true }),
      (.doorDistances, { startedBy := .winningOrHanded, sits := .policy, level := .is 1,
                         lasts := .untilReplaced, baseOnly := true })],
    code := { maxAct := 16, perPerson := true, eachStart := true, refuseEmpty := true,
              rulesBySee := true, globalByAct := true, maxCauses := 8 },
    stale := .latest,
    tActsOnState := false,
    signInAtJudging := true,
    baseAtOwnPosition := true,
    anyVoiceAnswers := true,
    holdOfRoot := true,
    maxChain := some 8,
    -- **(D11, edition 4)** law 51: "The code holds no lifetime total for a
    -- lane": a limit counts what stands
    countHeld := true,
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

/-- **(C1)** The table of the fifth pass: the third pass's, with the ids that
the gate makes (laws 54, 60). Its statements on ids are claimed for it.
**(After the read)** It is not a restriction of `Table.v3`: an act that writes
an item id another act wrote is taken here and refused there (fable's
`V5V3.lean`, neon's B4b), so "an act it takes is one `Table.v3` takes" is
false as worded, and is dropped. -/
def Table.v5 : Table := { Table.v3 with madeIds := true }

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

/-!
# M0, the store's gate as built: ids, values, acts, rows, words

M0 says what the store's gate does at commit `f12eebfb` of `src-store`
(`git log -1 --format=%h -- src-store`), right or wrong. It is a model of the
code, not of any statement of the product.

This file holds the data: the ids, what a fact can hold, the act as the
door's declaration shapes it, the rows that the gate reads, and the gate's
words. The judgment is in `Softland.M0.Gate`; birth and "from inside" in
`Softland.M0.Machine`.

Paths below are relative to `src-store/softland/store/`.
-/

namespace Softland.M0

/-- An id: a keyword or a UUID (`act.clj:376`, the leaf `:id`). The names
that the code itself gives a meaning are their own constructors:
`:system` (`gate/first_act.clj:20-24`, `act.clj:349`), `:base`
(`gate/first_act.clj:26-28`), `:anyone` and `:anyone-signed-in` (`act.clj:332-335`),
and the three kinds of party read from a name, `:person.<x>`, `:agent.<x>`,
`:run.<x>` (`act.clj:337-354`). Every other keyword is `name n`, and every
UUID `uuid n`: bare names, which the gate compares and never looks into. -/
inductive Id where
  | system
  | base
  | anyone
  | anyoneSignedIn
  | person (n : Nat)
  | agent (n : Nat)
  | run (n : Nat)
  | name (n : Nat)
  | uuid (n : Nat)
  deriving DecidableEq, Hashable, Repr, Ord, Inhabited

/-- What a party is, read from its id (`act.clj:342-354`, `party-kind`). -/
inductive Kind where
  | person | agent | run | system | everyone
  deriving DecidableEq, Repr

/-- `party-kind` (`act.clj:342-354`): nil for an id that names no party. -/
def Id.kind : Id → Option Kind
  | .system => some .system
  | .anyone => some .everyone
  | .anyoneSignedIn => some .everyone
  | .person _ => some .person
  | .agent _ => some .agent
  | .run _ => some .run
  | _ => none

/-- `author-party?` (`act.clj:356-360`): a person, an agent, a run or the system. -/
def Id.author (x : Id) : Bool :=
  match x.kind with
  | some .person | some .agent | some .run | some .system => true
  | _ => false

/-- `holder-party?` (`act.clj:362-365`). -/
def Id.holder (x : Id) : Bool := x.kind.isSome

/-- `borrower?` (`act.clj:367-370`): an agent or a run. -/
def Id.borrower (x : Id) : Bool :=
  match x.kind with
  | some .agent | some .run => true
  | _ => false

/-- One of `everyone` (`act.clj:332-335`). -/
def Id.everyone (x : Id) : Bool := x == .anyone || x == .anyoneSignedIn

/-- A UUID (`act.clj:377`, the leaf `:uuid`). -/
def Id.isUuid : Id → Bool
  | .uuid _ => true
  | _ => false

/-- The key of a fact (`act.clj:98`, an id). The six store keys
(`door/declaration.clj:252-287`, `store-keys`) are their own constructors; every
other key is a plain key, a tool's own, of which the gate reads nothing but
whether it allows writing. A key of the store's namespace that is not one of
the six (`:store-key-not-known`) is left out of M0. -/
inductive Key where
  | depot
  | permission
  | whoMayReadActs
  | buildsOn
  | markedKeys
  | limits
  | plain (i : Id)
  deriving DecidableEq, Hashable, Repr, Ord, Inhabited

/-- `store-key?` (`door/declaration.clj:303-305`). -/
def Key.store : Key → Bool
  | .plain _ => false
  | _ => true

/-- `setting-keys` (`door/declaration.clj:295-296`): every store key but the permission's. -/
def Key.setting (k : Key) : Bool := k.store && k != .permission

/-- `second-write-settings` (`door/declaration.clj:298-301`). -/
def Key.secondWrite (k : Key) : Bool :=
  k == .whoMayReadActs || k == .buildsOn || k == .markedKeys || k == .limits

/-- The right to give (`door/declaration.clj:375`): a set of five words, absent
when empty. -/
structure GiveSet where
  see : Bool := false
  write : Bool := false
  give : Bool := false
  owner : Bool := false
  everyone : Bool := false
  deriving DecidableEq, Hashable, Repr, Ord, Inhabited

def GiveSet.isEmpty (g : GiveSet) : Bool :=
  !(g.see || g.write || g.give || g.owner || g.everyone)

/-- `set/subset?` of two sets of the right to give. -/
def GiveSet.sub (a b : GiveSet) : Bool :=
  (!a.see || b.see) && (!a.write || b.write) && (!a.give || b.give) &&
    (!a.owner || b.owner) && (!a.everyone || b.everyone)

def GiveSet.inter (a b : GiveSet) : GiveSet :=
  ⟨a.see && b.see, a.write && b.write, a.give && b.give, a.owner && b.owner,
    a.everyone && b.everyone⟩

def GiveSet.diff (a b : GiveSet) : GiveSet :=
  ⟨a.see && !b.see, a.write && !b.write, a.give && !b.give, a.owner && !b.owner,
    a.everyone && !b.everyone⟩

/-- What a permission allows (`door/declaration.clj:371-376`, `:allows`):
seeing, writing (whose one value is `:all`), the right to give, owning. -/
structure Allows where
  see : Bool := false
  write : Bool := false
  give : GiveSet := {}
  owner : Bool := false
  deriving DecidableEq, Hashable, Repr, Ord, Inhabited

/-- Allows nothing: `permission-value` refuses it (`door/declaration.clj:400`). -/
def Allows.isEmpty (a : Allows) : Bool := !(a.see || a.write || a.owner) && a.give.isEmpty

/-- `owner-allows` (`door/declaration.clj:381-386`). -/
def ownerAllows : Allows :=
  { see := true, write := true, give := ⟨true, true, true, true, true⟩, owner := true }

/-- `{:see true}`: what anyone at all may hold (`gate/decision.clj:548`). -/
def seeOnly : Allows := { see := true }

/-- What a permission covers (`door/declaration.clj:377-379`): a lane's default
group, or one exact act by its digest. The digest is a hash of the act
(`hexOf`, in `Softland.M0.Gate`), as the code's is a SHA-256 of it. -/
inductive Covers where
  | defaultGroup (lane : Id)
  | exactAct (hex : UInt64)
  deriving DecidableEq, Hashable, Repr, Ord, Inhabited

def Covers.isDefault : Covers → Bool
  | .defaultGroup _ => true
  | _ => false

/-- What a permission says (`door/declaration.clj:363-370`,
`:permission-value`): its holder, what it allows and covers, who gave it,
under which permission (a UUID), and what it is lent from (a UUID), each of
the last two absent or there. -/
structure Perm where
  holder : Id
  allows : Allows
  covers : Covers
  givenBy : Id
  under : Option Nat := none
  lentFrom : Option Nat := none
  deriving DecidableEq, Hashable, Repr, Ord, Inhabited

/-- `permission-value` gives non-nil (`door/declaration.clj:388-403`): the
holder is a holder party, the giver an author, the allows not empty, and
owning only with everything. -/
def Perm.wellFormed (p : Perm) : Bool :=
  p.holder.holder && p.givenBy.author && !p.allows.isEmpty &&
    (!p.allows.owner || p.allows == ownerAllows)

/-- `:depot-word` (`door/declaration.clj:351`). -/
inductive Depot where
  | streaming | microbatch
  deriving DecidableEq, Hashable, Repr, Ord, Inhabited

/-- `:who-may-read-acts-word` (`door/declaration.clj:352`). -/
inductive ReadWord where
  | members | everyone
  deriving DecidableEq, Hashable, Repr, Ord, Inhabited

/-- A lane's limits (`door/declaration.clj:355-362`). M0 keeps one of the six
numbers, `:facts`; the other five are at their defaults in every lane of M0,
and no act of M0 comes near them (`door/declaration.clj:68-73`). -/
structure Limits where
  facts : Option Nat := none
  deriving DecidableEq, Hashable, Repr, Ord, Inhabited

/-- What a fact can hold. The gate reads a permission, a depot word and a
lane's limits; the other three it never looks into, and they are opaque:
a list of lanes (builds-on), a set of keys (marked keys), and a tool's value. -/
inductive Val where
  | perm (p : Perm)
  | depot (d : Depot)
  | readWord (w : ReadWord)
  | limits (l : Limits)
  | lanes (n : Nat)
  | keySet (n : Nat)
  | plain (n : Nat)
  deriving DecidableEq, Hashable, Repr, Ord, Inhabited

/-- A fact (`act.clj:95-100`): an entity, a key, and a value or none (a
retract; under the permission key, an end). `:replaces` is left out of M0. -/
structure Fact where
  e : Id
  k : Key
  v : Option Val := none
  deriving DecidableEq, Hashable, Repr, Ord, Inhabited

/-- An act as the door's declaration shapes it (`door/declaration.clj:346-350`,
`:arrived-act`; `act.clj:83-90`): its act-id's UUID (the act-id is
`[lane uuid]`, and its lane is the act's), who sends it, its lane, the
permission that it names (a UUID) or none, and its facts. `:version` is 1;
`:based-on`, a label no gate reads, is empty; the door's time is a label no
rule reads. -/
structure Act where
  id : Nat
  who : Id
  lane : Id
  permission : Option Nat := none
  facts : List Fact
  deriving DecidableEq, Hashable, Repr, Inhabited

/-- The place of a fact (`record/rows.clj:53-57`, `place-key`): lane, entity, key. -/
structure Place where
  lane : Id
  e : Id
  k : Key
  deriving DecidableEq, Hashable, Repr, Ord, Inhabited

/-- What a place's row says, at the grain the gate reads it
(`record/rows.clj:96-129, 252-263`): a value (`fact-row` with a text); a row
with no value that a fact wrote (`ended?`: an end at a permission's place, a
retract elsewhere); or the use of a permission for one exact act (`used?`,
`use-row`). Who wrote it, under what, its stamp and its time are labels that
no check reads (`gate/decision.clj:37-39`), and M0 does not keep them. -/
inductive Row where
  | holds (v : Val)
  | cleared
  | used
  deriving DecidableEq, Hashable, Repr, Inhabited

/-- The rows that the gate reads, in the in-memory record's tables
(`record/in_memory.clj:9-29`): the facts by place; the owners of each lane
(`gate/decision.clj:69-76`, the `:owners` table); the order by holder
(`record/rows.clj:478-490`), as (lane, holder, permission); and the act-ids
that have an answer (`record/rows.clj:42-51`). Each list is sorted and holds
each entry once, so that equal records are equal values. -/
structure State where
  facts : List (Place × Row) := []
  owners : List (Id × Nat) := []
  byHolder : List (Id × Id × Nat) := []
  answered : List (Id × Nat) := []
  deriving DecidableEq, Hashable, Repr, Inhabited

/-- Every refusal word of the code: the gate's (`gate/decision.clj`), the
making act's (`gate/first_act.clj`), the declaration's
(`door/declaration.clj:405-466`, `act.clj:83-154`). Some cannot arise in M0,
whose acts are typed: each says so. -/
inductive Word where
  -- standing (`gate/decision.clj:286-315`)
  | laneBelongsToTheOtherGate
  | laneNotMade
  | onlyTheSystemWritesLimits
  | noPermission
  | permissionNeverGiven
  | permissionEnded
  | permissionUsedUp
  | whoNotThePermissionsHolder
  | actNotTheOnePermitted
  | permissionAboveEnded
  -- places (`gate/decision.clj:507-802`)
  | replacedFactNotCurrent
  | settingNotOnTheLane
  | permissionNotGivenByTheActsWho
  | permissionNotUnderTheActsOwn
  | permissionNotLentFromTheActsOwn
  | madeUnderALentPermissionIsLent
  | anAgentOrARunOnlyBorrows
  | anyoneOnlySees
  | anyoneSignedInOnlySeesAndWrites
  | permissionCoversMoreThanTheActsOwn
  | permissionGivesMoreThanItsGiverMay
  | permissionLentTooDeep
  | aChangeKeepsHolderGiverAndLender
  | changingWhatAPermissionCoversNotBuilt
  | changeChangesNothing
  | mayNotLowerThePermission
  | noPermissionToEnd
  | permissionAlreadyEnded
  | permissionAlreadyUsed
  | mayNotEndThePermission
  | aPermissionIdTakesOnePermission
  | storeKeyRetractNotBuilt
  | changingADepotNotDecided
  | storeKeyTakesOneWrite
  | onlyAnOwnerWritesASetting
  | permissionDoesNotAllowWriting
  | permissionLentFromOneTheActEnds
  | laneWouldHaveNoOwner
  | holderWouldHoldTooManyPermissions
  | tooHeavyToKeep
  -- the form of an act (`act.clj:83-154`)
  | unknownVersion
  | whoNotAParty
  | malformed
  | permissionNotAnId
  | emptyAct
  | unknownPart
  -- the declaration (`door/declaration.clj:349, 429-466`)
  | noDoorTime
  | limitsFactNotLimits
  | limitOverTheCeiling
  | limitBelowTheFloor
  | tooManyFacts
  | tooManyBasedOn
  | storeKeyNotKnown
  | depotFactNotADepotWord
  | permissionFactNotOnAnId
  | permissionFactNotAPermission
  | whoMayReadActsFactNotMembersOrEveryone
  | buildsOnFactNotAListOfLanes
  | buildsOnTooManyLanes
  | markedKeysFactNotASetOfKeys
  | tooManyMarkedKeys
  | markedKeyInTheStoresNamespace
  | placeNamedTwice
  | replacesOwnFact
  | idTooLong
  | tooManyFactsForTheStore
  | tooManyBasedOnForTheStore
  | buildsOnTooManyLanesForTheStore
  | tooManyMarkedKeysForTheStore
  | valueTooLargeForTheStore
  | actTooLargeForTheStore
  | valueTooLarge
  | actTooLarge
  | numberOrKeywordTooLong
  deriving DecidableEq, Hashable, Repr, Inhabited

/-- What the gate says of an act (`gate/walk.clj:247-266`, `outcome`): taken;
refused with its word; or, for an act-id that has an answer already, nothing
decided and nothing written (`:repeat`). -/
inductive Verdict where
  | passed
  | refused (w : Word)
  | repeat
  deriving DecidableEq, Hashable, Repr, Inhabited

end Softland.M0

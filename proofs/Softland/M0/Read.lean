import Softland.M0.Gate

/-!
# M0: who may see a lane

Store at `f12eebfb`.

Whether an asker may see a lane is decided in pure functions of the read
path, from the same rows as the gate (`read_path/lanes.clj:107-384`,
`rights-begin` to `standing`), and `record/in_memory.clj:78-86` (`may-see`)
drives them against a record. M0 models that one question, `:see`. The
read path's other two questions are left out: what an asker is in a read of
a lane's acts (`:acts`, then `read_path/acts.clj` with the lane's
who-may-read-acts setting), and what one holder holds (`[:held holder]`).

A read of facts asks `:see` of each lane of its stack; a lane that the asker
may not see is left out of the read (`read_path/lanes.clj:425-441`).

Paths are relative to `src-store/softland/store/`.
-/

namespace Softland.M0

/-- What `standing` says (`read_path/lanes.clj:374-384`). -/
inductive SeeWord where
  | yes | mayNotSee | notMade | tooManyPermissions
  deriving DecidableEq, Repr, Inhabited

/-- `held-by?` (`gate/chain.clj:53-64`) of an asker who may not be signed in. -/
def heldByAsker (holder : Id) : Option Id → Bool
  | none => holder == .anyone
  | some p => heldBy holder p

/-- The holder runs that a read of `:see` reads, in order
(`read_path/lanes.clj:109-135`, `holder-plan`): for one not signed in, anyone
at all; for a person, anyone at all, anyone signed in, then her own; for an
agent, a run or the system, its own alone. -/
def seePlan : Option Id → List Id
  | none => [.anyone]
  | some a =>
    if a.kind == some .person then [.anyone, .anyoneSignedIn, a]
    else if a.author then [a]
    else []

/-- `sees-under?` (`read_path/lanes.clj:155-163`): the permission is the asker's,
directly or through everyone, covers the lane's default group, and allows
seeing now. -/
def seesUnder (lane : Id) (asker : Option Id) (values : List Perm) : Bool :=
  match values with
  | [] => false
  | says :: _ => heldByAsker says.holder asker && says.covers == .defaultGroup lane &&
      (allowsNow values).see

/-- Whether the asker may see the lane (`read_path/lanes.clj:208-357`,
`advance-rights` and `rights-resume`; `standing`). Each run of the plan is
read from the order by holder; a run of more than 32 keys says
`:too-many-permissions`; the first permission that stands and lets her see
says yes; a chain cut at its depth, with nothing else that lets her see,
says `:too-many-permissions`. -/
def maySee (s : State) (lane : Id) (asker : Option Id) : SeeWord := _root_.Id.run do
  if !s.laneMade lane then return .notMade
  let mut cut := false
  for h in seePlan asker do
    let ids := (s.byHolder.filter (fun x => x.1 == lane && x.2.1 == h)).map (·.2.2)
    if maxHolderPermissions < ids.length then return .tooManyPermissions
    for id in ids do
      let (vs, whole) := climb s lane id
      if whole && seesUnder lane asker (vs.map (·.2)) then return .yes
      if !whole && maxLentDepth ≤ vs.length then cut := true
  return if cut then .tooManyPermissions else .mayNotSee

end Softland.M0

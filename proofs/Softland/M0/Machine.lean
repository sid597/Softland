import Softland.Machine
import Softland.M0.Gate

/-!
# M0 as a machine: birth, and what can be sent from inside

Store at `f12eebfb`; the runtime read at the same commit of the repository.

The gate checks no sender (`gate/decision.clj:158-161, 276-279`;
`gate/first_act.clj:5-8`): an act's `:who` is what the sending program said.
So what can be sent "from inside" is not the gate's to say. It is the
runtime's seam (`src-runtime/softland/runtime/seam.clj`), which stands
between a signed-in caller and the door. M0 keeps its two kinds apart, so
that a later step can count either or both:

* `insideSelf`: an act that a caller sends as herself, or as the run of her
  session. The seam refuses an act whose `:who` is anything else
  (`seam.clj:466-480`, `own-who?` and `act-fault`). Her act is otherwise
  whatever she writes: the seam checks nothing of its form
  (`seam.clj:979-990`, `call`).
* `insideBySystem`: an act that the runtime sends under the system's name at
  a caller's word, with the parts that she chooses: her own lane's making
  act at her first sign-in (`src-runtime/softland/runtime/sign_in.clj:97-118, 126-159`,
  `making-act`, `enter!`), and the making act of `:make-lane`
  (`seam.clj:762-825`, `making-of-a-lane`, `make-lane-now`). No other word of
  the seam sends an act under the system's name (`seam.clj:992-1002`,
  `send-as-system`, whose callers are these two and `setup!`).

Everything else under the system's name is outside: `setup!`
(`sign_in.clj:379-450`), which a deploy runs (`src-runtime/softland/runtime/main.clj:186-211`), and any act of a
program that reaches Rama's ports and names `:system`.
-/

namespace Softland.M0

/-! ## Birth -/

/-- The names of birth. The code derives each id from a text
(`sign_in.clj:63-70, 422-424`; `gate/first_act.clj:80-93`); M0 gives each a
bare name. -/
def basePermission : Nat := 0
/-- `first-anyone-id` of the base. -/
def baseAnyone : Nat := 1
/-- `give-perm-id` of the first person (`sign_in.clj:424`). -/
def firstPersonsBasePermission : Nat := 2
/-- The first person. -/
def firstPerson : Id := .person 1
/-- The act-ids of `setup-base-act` and `setup-give-act` (`sign_in.clj:422-423`). -/
def baseActId : Nat := 0
def giveActId : Nat := 1

/-- The base's making act, as `making-act` builds it for the base
(`sign_in.clj:97-118`): its depot, the system's owner permission, and seeing
to anyone at all. -/
def baseMakingAct : Act :=
  { id := baseActId, who := .system, lane := .base,
    facts := [
      { e := .base, k := .depot, v := some (.depot .microbatch) },
      { e := .uuid basePermission, k := .permission,
        v := some (.perm { holder := .system, allows := ownerAllows,
                           covers := .defaultGroup .base, givenBy := .system }) },
      { e := .uuid baseAnyone, k := .permission,
        v := some (.perm { holder := .anyone, allows := seeOnly,
                           covers := .defaultGroup .base, givenBy := .system,
                           under := some basePermission }) }] }

/-- What the first person holds in the base (`sign_in.clj:433-447`): seeing,
writing, and the right to give seeing, writing and the right to give; over
the base's default group; given by the system under its own permission;
standing on its own. No owning. -/
def firstPersonsBaseAllows : Allows :=
  { see := true, write := true, give := { see := true, write := true, give := true } }

/-- The system's give to the first person (`sign_in.clj:433-450`). -/
def firstPersonsGive : Act :=
  { id := giveActId, who := .system, lane := .base, permission := some basePermission,
    facts := [
      { e := .uuid firstPersonsBasePermission, k := .permission,
        v := some (.perm { holder := firstPerson, allows := firstPersonsBaseAllows,
                           covers := .defaultGroup .base, givenBy := .system,
                           under := some basePermission }) }] }

/-- `setup!` (`sign_in.clj:379-450`), the acts that the store is sent at a
deployment's first start: the base's making act, then the give to the first
person. The store's module writes nothing by itself: it has two depots, and
no topology appends to one. No limits act is sent. -/
def setupActs : List Act := [baseMakingAct, firstPersonsGive]

/-- The state after `setup!`. The first person's own lane is not made at
birth: the system makes it at her first sign-in, which is an act from
inside of the second kind (`ownLaneMaking`). -/
def birth : State := setupActs.foldl step {}

/-! ## From inside -/

/-- Who made each agent, as Auth keeps it (`seam.clj:807-819`, `auth/under`):
the person at the root of an agent, or none. The gate cannot tell it from
the agent's id. -/
structure Roots where
  rootOf : Nat → Option Nat

/-- An act that a caller sends as herself (`seam.clj:466-480`): its `:who` is a
person, an agent or a run. -/
def insideSelf (a : Act) : Bool :=
  match a.who.kind with
  | some .person | some .agent | some .run => true
  | _ => false

/-- The making act of a person's own lane at her first sign-in
(`sign_in.clj:97-118, 126-159`, `making-act` and `enter!` for a lane that is not the base): its depot
and her owner permission, given by the system. Auth makes the lane's id at
random, a UUID (`sign_in.clj:141`), and the permission's id is derived from it. -/
def ownLaneMaking (a : Act) : Bool :=
  a.who == .system && a.permission.isNone && a.lane.isUuid &&
    match a.facts with
    | [d, p] =>
      d == { e := a.lane, k := .depot, v := some (.depot .streaming) } &&
      p.k == .permission && p.e.isUuid &&
      (match p.perm with
       | some v => v.holder.kind == some .person && v.allows == ownerAllows &&
           v.covers == .defaultGroup a.lane && v.givenBy == .system &&
           v.under.isNone && v.lentFrom.isNone
       | none => false)
    | _ => false

/-- The settings that `:make-lane` may carry, each once and in this order
(`seam.clj:788-791`): builds-on, marked keys, limits; each on the lane. -/
def makeLaneSettings (lane : Id) : List Fact → Bool
  | [] => true
  | fs =>
    let keys := fs.map (·.k)
    (keys == [.buildsOn] || keys == [.markedKeys] || keys == [.limits] ||
      keys == [.buildsOn, .markedKeys] || keys == [.buildsOn, .limits] ||
      keys == [.markedKeys, .limits] || keys == [.buildsOn, .markedKeys, .limits]) &&
    fs.all (fun f => f.e == lane && f.v.isSome)

/-- The making act of `:make-lane` (`seam.clj:762-825`): said by an agent that
its person made (`make-lane-now`: not the person herself, and not an agent
that an agent made), it makes a lane whose id is derived from the root and
the word's UUID: its depot; the person's owner permission, given by the
system; a lend of seeing and writing to the agent that said it, under and
lent from her permission; and the settings that the word names. -/
def makeLaneMaking (r : Roots) (a : Act) : Bool :=
  a.who == .system && a.permission.isNone && a.lane.isUuid &&
    match a.facts with
    | d :: p :: l :: rest =>
      d == { e := a.lane, k := .depot, v := some (.depot .streaming) } &&
      p.k == .permission && p.e.isUuid && l.k == .permission && l.e.isUuid &&
      (match p.perm, l.perm, p.e.uuidNat with
       | some v, some w, some pid =>
         (match v.holder, w.holder with
          | .person n, .agent m => r.rootOf m == some n
          | _, _ => false) &&
         v.allows == ownerAllows && v.covers == .defaultGroup a.lane &&
         v.givenBy == .system && v.under.isNone && v.lentFrom.isNone &&
         w.allows == { see := true, write := true } && w.covers == .defaultGroup a.lane &&
         w.givenBy == .system && w.under == some pid && w.lentFrom == some pid
       | _, _, _ => false) &&
      makeLaneSettings a.lane rest
    | _ => false

/-- An act that the runtime sends under the system's name at a caller's word. -/
def insideBySystem (r : Roots) (a : Act) : Bool := ownLaneMaking a || makeLaneMaking r a

/-- From inside: either kind. -/
def inside (r : Roots) (a : Act) : Bool := insideSelf a || insideBySystem r a

/-- M0 as a machine. -/
def machine (r : Roots) : Machine State Act where
  step := step
  birth := birth
  inside := fun a => inside r a = true

instance (r : Roots) : DecidablePred (machine r).inside :=
  fun a => inferInstanceAs (Decidable (inside r a = true))

/-! ## The same machine with every act under a new act-id -/

/-- A state with no answer kept. -/
def State.forgetAnswers (s : State) : State := { s with answered := [] }

/-- M0 when every act is sent under an act-id that has no answer, as a maker
does who asks the door for a new one for each act (`door.clj:243-273`). Then
`judge` never reads the answers, and they can be forgotten: two histories
that leave the same rows are one state. The search and the sweep use this
machine; a repeat is shown on M0 itself, by a replay. -/
def freshMachine (r : Roots) : Machine State Act where
  step := fun s a => (step s a).forgetAnswers
  birth := birth.forgetAnswers
  inside := fun a => inside r a = true

instance (r : Roots) : DecidablePred (freshMachine r).inside :=
  fun a => inferInstanceAs (Decidable (inside r a = true))

end Softland.M0

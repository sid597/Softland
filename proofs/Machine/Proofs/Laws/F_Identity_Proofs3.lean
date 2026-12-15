import Machine.Laws.F_Identity
import Machine.LawsPairs.F_Identity

/-!
# F. Identity (`Machine/Laws/F_Identity.lean`), the second try

Against the frozen core d7a609cc. Two statements are false as written, each
on a first state that is placed (`placedStart`) but holds two items under
one id. `placedStart` asks where each item sits, not that ids are distinct;
`find` reads the first item of an id, and `ended` ends every item of it.
Both witnesses are reached states by `ReachedState`'s second arm (the base
from a placed start, run on the empty history, or on one act).

* `theBasesRecordIsItsLinesPolicy_false`: a permission in part 0 and person
  1's key share the id 91. Her act in part 0 ends the permission (it is what
  `find` reads), so the key is ended too: the policy changed, and law 7 adds
  no point for an act in a part.
* `anOwnerCountsOnce_false`: her ownership 101 and a voice of hers share the
  id 101. Her voice act stands on 101 and on a second voice 555 of the same
  ownership; it is taken. Dropping 101 as "the second voice" drops the
  ownership the act stands on (`find` reads the ownership), and the act is
  refused.

**Third try:** the two statements now ask a sound state (and
`ReachedState` asks soundness), so these witnesses no longer refute them;
the two negations and `sO_reached` are taken out, the witnesses kept. The
first statement is proved in `F_Identity_Proofs4.lean`.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.FIdentity3
open Machine Machine.Pairs Machine.LawsPairs

/-! ### Law 7 against the first part of `theBasesRecordIsItsLinesPolicy` -/

/-- A permission of person 1 in part 0, under the id of her key (91), first in
the line. -/
def dupGiven : Item :=
  { id := 91, kind := .given, holder := .person 1, payload := .body .none, place := .part 0 }

def sD : State := { aBase3 with started := dupGiven :: aBase3.started }

def endD : Act := { endOf 701 (me 1 7 (some 11)) (.part 0) [91] with id := own (me 1) 701 }

theorem sD_placed : Machine.Laws.placedStart sD = true := by decide +kernel

/-! ### Laws 17, 33 against the second part of `anOwnerCountsOnce` -/

def vItem (i : Id) : Item :=
  { id := i, kind := .voice, holder := .person 1,
    payload := .names (contentOf (raiseT 110 [])) (some 100), src := some 101, hangs := true,
    place := .fixed }

/-- `aBase3` with two voices of person 1 from her ownership 101: one under the
id 555, one under the id 101 that her ownership already has. -/
def sO : State := { aBase3 with started := aBase3.started ++ [vItem 555, vItem 101] }

def aO : Act := { voice 681 1 101 (raiseT 110 []) (some 100) (some 11) with standsOn := [101, 555] }

def bO : BaseRecord := [policyOf sO]

theorem sO_placed : Machine.Laws.placedStart sO = true := by decide +kernel

end Machine.Proofs.FIdentity3

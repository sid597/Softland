import Machine.Laws.F_Identity
import Machine.Proofs.Laws.F_Identity_Proofs3

/-!
# F. Identity (`Machine/Laws/F_Identity.lean`), the fourth try: `anOwnerCountsOnce`

Against the frozen core d7a609cc. The statement as mended after neon (the
*later* of two voices on one ownership is dropped, of a sound state) is false.

The later voice can do a second job besides weighing: it can be the source a
permission was given from. `endBacked`'s `.giverById` (Core:1393) lets an act
end a `given` when the act stands on the id the permission was given from and
its sender holds that id. So: `sX` is `aBase3` with two voices of person 1 from
her ownership 101 (ids 555 and 556) and a permission of person 2 in part 0,
id 557, given from 556. Person 1's act in part 0 that ends 557 standing on
[555, 556] is taken; dropping 556 (the later voice) leaves `.giverById` with
nothing to read (`.holder` and `.oneOwner` do not hold: 557 is person 2's, and
the act stands on no ownership), and the act is refused `.backed`.

`sX` is sound and placed (`placedStart` asks where items sit, not what they
hang from), so it is also a reached state by `ReachedState`'s second arm (the
base from a placed start, no act): asking a reached state does not mend it.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.FIdentity5
open Machine Machine.Pairs Machine.LawsPairs Machine.Proofs.FIdentity3

/-- A permission of person 2 in part 0, given from person 1's voice 556. -/
def xG : Item :=
  { id := 557, kind := .given, holder := .person 2,
    payload := .body (.right ⟨0, true, false, false⟩), src := some 556, place := .part 0 }

/-- `aBase3` with two voices of person 1 from her ownership 101, and `xG`. -/
def sX : State := { aBase3 with started := aBase3.started ++ [vItem 555, vItem 556, xG] }

/-- Person 1 ends 557 in part 0, standing on her two voices. -/
def aX : Act :=
  { endOf 701 (me 1 7 (some 11)) (.part 0) [557] with id := own (me 1) 701, standsOn := [555, 556] }

def bX : BaseRecord := [policyOf sX]

theorem sX_sound : sX.sound = true := by decide +kernel

theorem sX_placed : Machine.Laws.placedStart sX = true := by decide +kernel

theorem sX_reached : Machine.Laws.ReachedState sX :=
  ⟨sX_sound, .inr ⟨sX, [], sX_placed, rfl⟩⟩

theorem aX_taken : judge Table.v3 bX sX aX = .taken := by decide +kernel

theorem aX_dropped_refused :
    judge Table.v3 bX sX { aX with standsOn := aX.standsOn.filter (· ≠ 556) } =
      .refused .backed := by decide +kernel

/-- Laws 17, 33: the second conjunct of `anOwnerCountsOnce` is false. -/
theorem anOwnerCountsOnce_false : ¬ Machine.Laws.anOwnerCountsOnce := fun h => by
  have h2 := h.2 bX sX aX 555 556 (vItem 555) (vItem 556) sX_sound aX_taken
    (by decide) (by decide) (by decide) (by decide) (by decide +kernel) (by decide +kernel)
    rfl rfl rfl rfl rfl rfl
  rw [aX_dropped_refused] at h2
  cases h2

end Machine.Proofs.FIdentity5

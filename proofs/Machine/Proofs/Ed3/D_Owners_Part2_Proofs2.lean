import Machine.Contract
import Machine.Laws.D_Owners
import Machine.LawsPairs.D_Owners
import Machine.Proofs.Ed3.Reached_Proofs

/-!
# D_Owners, part 2 (law 20): tier 2, against the frozen core af839ec6

Run 4, stage 3, step 4, tier 2. See `R4/sections/D_Owners_Part2-prove2.md`.
Both statements given to this tier are false at a reached lane:

- `whatAClosedLaneTakes_false`: lane 5 of the pairs (`D4.hClose`), closed by
  both owners under `Table.v5`; then person 1 gives her voice, on her
  ownership, for an "I am here" act. `contentLevel` is the highest level of
  what the named act starts, and an "I am here" is at level 0, so the voice is
  at level 0, close does not reach it, and it is taken. The statement lets a
  closed lane take a voice only for an act that starts nothing and only takes
  away, a removal by silence, or the timer's start.
- `aClosedLaneStaysReadable_false`: the statement is said of every table. Under
  `tW`, `Table.v5` with the lend started by any owner (`.oneOwner`), owner 1
  lends person 5 see of part 5 hanging on the lane's "open"; she writes a row;
  the close ends the "open", the lend's chain is no longer live
  (`chainLive`), and person 5 reads one row before the close and none after.
-/

namespace Machine.Proofs.Ed3.D_Owners_Part22

open Machine Machine.Laws Machine.LawsPairs.D4

/-! ## `whatAClosedLaneTakes` -/

/-- Person 1's voice, on her ownership `S`, under the owner state `X1`, for an
"I am here" act of hers. -/
def aW : Act := vc 1 50 S (here 1 51 S) X1
def bC : BaseRecord := (wOf Table.v5 hClose).base.2
def lC : Line := lineOf Table.v5 hClose

theorem rC : ReachedLane Table.v5 bC lC :=
  ⟨wOf Table.v5 hClose, 5,
    ⟨dD, [5], hClose.map (.lane 5), by decide +kernel, by decide +kernel, rfl⟩, rfl,
    by decide +kernel⟩

/-- Law 20 (C14 as edition 3 mends it): false at a reached closed lane. -/
theorem whatAClosedLaneTakes_false : ¬ Machine.Laws.whatAClosedLaneTakes := fun h => by
  have h1 := (h bC lC aW (Or.inr ⟨rC, by decide +kernel⟩) (by decide +kernel)
    (by decide +kernel)).1
  have hst := h1 _ (List.mem_cons_self ..)
  rcases hst with hk | hk | ⟨-, c, u, hp, hc⟩ | ⟨hk, -⟩
  · exact absurd hk (by decide)
  · exact absurd hk (by decide)
  · have hp' : Payload.names (contentOf (here 1 51 S)) (some X1) = Payload.names c u := hp
    injection hp' with e1 e2
    subst e1
    rcases hc with ⟨hn, -⟩ | hs | ht
    · exact absurd hn (by simp [contentOf, here])
    · exact absurd hs (by decide +kernel)
    · exact absurd ht (by decide +kernel)
  · exact absurd hk (by decide)

/-! ## `aClosedLaneStaysReadable` -/

/-- `Table.v5` with the lend started by any owner. -/
def tW : Table :=
  { Table.v5 with
    kinds := (.lent, { startedBy := .oneOwner, sits := .part, level := .is 2,
                       lasts := .whileSource, endedBy := [.holder, .lenderAbove, .oneOwner] }) ::
      Table.v5.kinds }

/-- Owner 1 lends person 5 see of part 5, hanging on the lane's "open". -/
def lw : Act :=
  { id := aid (pers 1) 30, sender := pers 1, place := .part 5,
    starts := [{ id := mid (pers 1) 30, kind := .lent, holder := .person 5,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some LANE,
                 hangs := true }],
    standsOn := [S] }

def hR : List Act :=
  hO ++ [lw, row (pers 1) 45 S, vc 1 40 S (cl 41 X1 []) X1, vc 4 47 S4 (cl 41 X1 []) X1]
/-- The close, on both owners' voices. -/
def aR : Act := cl 41 X1 [mid (pers 1) 40, mid (pers 4) 47]
def bR : BaseRecord := (wOf tW hR).base.2
def lR : Line := lineOf tW hR

theorem rR : ReachedLane tW bR lR :=
  ⟨wOf tW hR, 5, ⟨dD, [5], hR.map (.lane 5), by decide +kernel, by decide +kernel, rfl⟩, rfl,
    by decide +kernel⟩

/-- Law 20, said of every table: false at a reached lane of `tW`. -/
theorem aClosedLaneStaysReadable_false : ¬ Machine.Laws.aClosedLaneStaysReadable := fun h => by
  have := h tW bR lR aR 5 (Or.inr ⟨rR, by decide +kernel⟩) rfl (by decide +kernel)
  exact absurd (congrArg List.length this) (by decide +kernel)

end Machine.Proofs.Ed3.D_Owners_Part22

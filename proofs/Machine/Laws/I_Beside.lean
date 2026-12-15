import Machine.LawsDefs

namespace Machine.Laws

/-! ## I. Beside the lines (laws 46 to 48) -/

/-- Law 46. "Reading the bytes needs see on the fact that names them." In a
world reached by acts from a line with no bytes beside it, whoever reads bytes
under an id reads the bytes kept under that id, under a live hold, which names a row of the line that
carries a digest, and she may see the part that row sits in; and one who may
see the hold's part reads bytes kept under it. Claimed for
`Table.v3`, from any line. -/
def readingBytesNeedsSee : Prop :=
  ∀ (ι : Type) (base : BaseRecord) (fold : ι → Judged → ι) (l : Line) (i : ι)
    (h : List (Act × List Nat)) (who : Party) (hold : Id) (b : List Nat),
    let w := World.run Table.v3 base fold ⟨l, [], i⟩ h
    (w.read who hold = some b →
    (hold, b) ∈ w.bytes ∧
    ∃ it, find w.line.state.started hold = some it ∧ it.kind = .hold ∧
      hold ∉ w.line.state.ended ∧
      ∃ r row, it.src = some r ∧ find w.line.state.started r = some row ∧
        row.kind = .row ∧ row.place = it.place ∧
        (∃ v d bo, row.payload = .body (.row v (some d) bo)) ∧
        maySee w.line.state who row.place = true) ∧
    -- and she who may see reads what is kept (neon 2, 72)
    (∀ it, find w.line.state.started hold = some it → maySee w.line.state who it.place = true →
      (hold, b) ∈ w.bytes → ∃ b', w.read who hold = some b')

/-- Laws 46, 47 (**false on the frozen core**, checked in Lean by the breaker:
an agent on two lends; which person "its lend" means waits on Q1 and Q5,
K079/K085; and false a second way, neon 2: in a draft lane, standing on a lend
in the base, an agent's hold is taken with the agent as holder). "A hold on bytes is per part and is made only by uploading
them: naming a digest gives nothing"; "the writer of bytes that an agent or a
run uploaded is the person at the root of its lend". In a well-made state, an
act that is taken and starts a hold starts, in the same act and so in the same
part, the row that names the bytes by their digest. The hold is held by the
sender if she is a person, and otherwise by the person at the top of the lend
the row is written under. Claimed for `Table.v3`. -/
def aHoldIsMadeOnlyByUploading : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), s.wellMade = true →
    judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .hold →
      ∃ row ∈ a.starts, row.kind = .row ∧ st.src = some row.id ∧
        (∃ v d b, row.payload = .body (.row v (some d) b)) ∧
        st.holder.isPerson = true ∧
        (a.sender.who.isPerson = true → st.holder = a.sender.who) ∧
        (a.sender.who.isPerson = false →
          ∃ r, row.src = some r ∧
            rootHolder s.started (s.started.length + 1) r = some st.holder)

/-- Law 46. "Naming a digest gives nothing"; "bytes uploaded for a refused act
start no hold". Bytes beside the line after an act sit under an id that is not
ended, and were there before it, or came with this act, which the line took,
under a hold it starts; under `Table.v3` that hold names a row of the same act
that carries a digest. And a taken act's hold, unless the act ends it, keeps
the bytes that came with it (neon 2, 73). Claimed for every table. -/
def bytesAreKeptOnlyForATakenUpload : Prop :=
  ∀ (ι : Type) (t : Table) (base : BaseRecord) (fold : ι → Judged → ι) (w : World ι)
    (x : Act × List Nat),
    (w.line.answer t base x.1 = .judged .taken → ∀ st ∈ x.1.starts, st.kind = .hold →
      st.id ∉ (World.step t base fold w x).line.state.ended →
      (st.id, x.2) ∈ (World.step t base fold w x).bytes) ∧
    ∀ b : Id × List Nat, b ∈ (World.step t base fold w x).bytes →
    b.1 ∉ (World.step t base fold w x).line.state.ended ∧
    (b ∈ w.bytes ∨
      (w.line.answer t base x.1 = .judged .taken ∧ b.2 = x.2 ∧
        ∃ st ∈ x.1.starts, st.kind = .hold ∧ st.id = b.1 ∧
          (t = Table.v3 →
            ∃ row ∈ x.1.starts, row.kind = .row ∧ st.src = some row.id ∧
              ∃ v d bo, row.payload = .body (.row v (some d) bo))))

/-- Law 47. "Erasing one hold never removes another, in another part or in
another lane", and an erased hold's bytes are gone. The bytes of a hold that
is not ended, and that no taken act ends by name, are still beside the line
after the act; and after a taken act that ends a hold, no bytes sit under it.
Claimed for every table; a lane is one world, so another lane is untouched. -/
def erasingOneHoldRemovesNoOther : Prop :=
  ∀ (ι : Type) (t : Table) (base : BaseRecord) (fold : ι → Judged → ι) (w : World ι)
    (x : Act × List Nat),
    (∀ b : Id × List Nat, b ∈ w.bytes → b.1 ∉ w.line.state.ended →
      (w.line.answer t base x.1 = .judged .taken → b.1 ∉ x.1.ends) →
      b ∈ (World.step t base fold w x).bytes) ∧
    (w.line.answer t base x.1 = .judged .taken →
      ∀ e ∈ x.1.ends, ∀ b ∈ (World.step t base fold w x).bytes, b.1 ≠ e)

/-- Laws 47, 48, 52 (law 52's default list; Q3 of sitting 2 kept erasing as a
default of the table, which `Table.v3` holds). "The writer can erase her own
bytes, and the lane's owners can erase anyone's by T"; "a person erases her
own entry in the vault, and the base's owners can erase another's by T". In a
well-made state, an act that is taken and ends a hold on bytes or a vault
entry is sent by its holder, or every voice it cites is live, agrees to this
act (under the current owner state, unless the owners let voices outlive it,
law 53) and is held by one of its owners, and the
owners behind them win. Claimed for `Table.v3`. -/
def bytesAndAVaultEntryAreErasedByTheirPersonOrByT : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (e : Id) (it : Item),
    s.wellMade = true →
    judge Table.v3 base s a = .taken → e ∈ a.ends → find s.started e = some it →
    (it.kind = .hold ∨ it.kind = .vault) →
    it.holder = a.sender.who ∨
    ∃ x os, ownerState s.started = some (x, os) ∧
      (∀ v ∈ citedVoices a s.started,
        stands s.started s.ended v.id = true ∧
        (∃ u, v.payload = .names (contentOf a) u ∧ (os.voiceDiesWithState = true → u = some x)) ∧
        ∃ seat ∈ os.seats, v.src = some seat.id ∧ v.holder = .person seat.person) ∧
      (∀ st ∈ a.starts, (bodyOf st).isSome = true) ∧
      os.family.wins (votersOf a s.started) = true

end Machine.Laws

import Machine.LawsDefs

namespace Machine.Laws

/-! ## I. Beside the lines (laws 46 to 48) -/

/-- Law 46. "Reading the bytes needs see on the fact that names them." A party
who reads the bytes of a hold may see the part that the hold sits in. Claimed
for every line with what sits beside it. -/
def readingBytesNeedsSee : Prop :=
  ∀ (ι : Type) (w : World ι) (who : Party) (hold : Id) (b : List Nat),
    w.read who hold = some b →
    ∃ it, find w.line.state.started hold = some it ∧
      maySee w.line.state who it.place = true

/-- Laws 46, 47. "A hold on bytes is per part and is made only by uploading
them: naming a digest gives nothing"; "the writer of bytes that an agent or a
run uploaded is the person at the root of its lend". An act that is taken and
starts a hold starts, in the same act and so in the same part, the row that
names the bytes by their digest; and the hold is held by the root person the
act is counted to. Claimed for `Table.v3`. -/
def aHoldIsMadeOnlyByUploading : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .hold →
      st.holder = actRoot a s.started ∧
      ∃ row ∈ a.starts, row.kind = .row ∧ st.src = some row.id ∧
        ∃ v d b, row.payload = .body (.row v (some d) b)

/-- Law 46. "Naming a digest gives nothing"; "bytes uploaded for a refused act
start no hold". Bytes are kept only for a hold that a taken act starts, with
the bytes that came with that act: whatever is beside the line after an act
was there before it, or came with this act, which the line took and which
started that hold. Claimed for every table. -/
def bytesAreKeptOnlyForATakenUpload : Prop :=
  ∀ (ι : Type) (t : Table) (base : BaseRecord) (fold : ι → Judged → ι) (w : World ι)
    (x : Act × List Nat) (b : Id × List Nat),
    b ∈ (World.step t base fold w x).bytes →
    b ∈ w.bytes ∨
      (w.line.answer t base x.1 = .judged .taken ∧ b.2 = x.2 ∧
        ∃ st ∈ x.1.starts, st.kind = .hold ∧ st.id = b.1)

/-- Law 47. "Erasing one hold never removes another, in another part or in
another lane." The bytes of a hold that is not ended, and that an act does not
end by name, are still beside the line after the act. Claimed for every
table. -/
def erasingOneHoldRemovesNoOther : Prop :=
  ∀ (ι : Type) (t : Table) (base : BaseRecord) (fold : ι → Judged → ι) (w : World ι)
    (x : Act × List Nat) (b : Id × List Nat),
    b ∈ w.bytes → b.1 ∉ w.line.state.ended → b.1 ∉ x.1.ends →
    b ∈ (World.step t base fold w x).bytes

/-- Laws 47, 48, 52 (**pending step 0: law 52**). "The writer can erase her
own bytes, and the lane's owners can erase anyone's by T"; "a person erases
her own entry in the vault, and the base's owners can erase another's by T".
An act that is taken and ends a hold on bytes or a vault entry is sent by its
holder, or cites voices that win. Claimed for `Table.v3`. -/
def bytesAndAVaultEntryAreErasedByTheirPersonOrByT : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (e : Id) (it : Item),
    judge Table.v3 base s a = .taken → e ∈ a.ends → find s.started e = some it →
    (it.kind = .hold ∨ it.kind = .vault) →
    it.holder = a.sender.who ∨
    ∃ x os, ownerState s.started = some (x, os) ∧
      os.family.wins (votersOf a s.started) = true

end Machine.Laws

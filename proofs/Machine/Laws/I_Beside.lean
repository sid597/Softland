import Machine.LawsDefs
import Machine.Reached
import Machine.NextAct

namespace Machine.Laws

/-! ## I. Beside the lines (laws 46 to 48)

Run 4 (rule 4, K262): a statement about a verdict is said of the next act at a
reached line (`nextActAt`, `Machine/NextAct.lean`). Run 5 (edition 4, D15,
K331): the three statements about the bytes beside a line are said of a
reached world (`ReachedWorld`, `Machine/Reached.lean`): a lane's line with the
bytes beside it, run by the world's step from the lane before any act and no
bytes, each act the next act at the line it arrives at; a step from one is
said of the next act at its line. Run 4 said them of every world, or of any
line with no bytes beside it, since `Reached.lean` then held no reached world.
Every statement is said of `Table.v5`, or of the table as a parameter where it
holds of every table. Where ids are made (`Table.v5`), the items an act starts
are read as the gate reads them, `t.idsOf a`. -/

/-- Law 46. "Reading the bytes needs see on the fact that names them." In a
reached world, whoever reads bytes under an id reads the bytes kept under that
id, under a live hold, which names a row of the line that carries a digest,
and she may see the part that row sits in; and one who may see the hold's
part reads bytes kept under it. Claimed for `Table.v5`. Run 5 (D15, K331):
said of a reached world, where run 4 said it of every line with no bytes
beside it and any history from it. -/
def readingBytesNeedsSee : Prop :=
  ∀ (ι : Type) (base : BaseRecord) (fold : ι → Judged → ι) (w : World ι)
    (who : Party) (hold : Id) (b : List Nat),
    ReachedWorld Table.v5 base fold w →
    (w.read who hold = some b →
    (hold, b) ∈ w.bytes ∧
    ∃ it, find w.line.state.started hold = some it ∧ it.kind = .hold ∧
      hold ∉ w.line.state.ended ∧
      ∃ r row, it.src = some r ∧ find w.line.state.started r = some row ∧
        row.kind = .row ∧ row.place = it.place ∧
        (∃ v d, row.payload = .body (.row v (some d))) ∧
        maySee w.line.state who row.place = true) ∧
    -- and she who may see reads what is kept (neon 2, 72)
    (∀ it, find w.line.state.started hold = some it → maySee w.line.state who it.place = true →
      (hold, b) ∈ w.bytes → ∃ b', w.read who hold = some b')

/-- The person the base keeps an agent for at a point (law 60), read from the
base's list of agents as the judge reads it; `none` for a sender that is not
an agent, or an agent the base keeps for nobody. -/
def keptFor (agents : List (AgentId × Nat)) : Party → Option Nat
  | .agent n => (agents.find? (·.1 == n)).map (·.2)
  | _ => none

/-- Laws 46, 47. "A hold on bytes is per part and is made only by uploading
them: naming a digest gives nothing"; "the writer of bytes that an agent
uploaded is the person whose agent it is (law 60); of bytes that a run
uploaded, the person at the root of its lend" (sixth pass, 3rd A, K318). The
next act at a reached line that is taken and starts a hold starts, in the same
act and so in the same part, the row that names the bytes by their digest (ids
as the gate makes them, `Table.v5.idsOf a`). The hold is held by a person: the
sender if she is a person; for an agent, the person the base keeps it for at
the point the act is judged at (law 60, `keptFor`); otherwise by the person at
the top of the lend the row is written under: in the lane, or, where the lane
has not started that lend, in the base, the lend that lets it make a lane (a
draft lane, law 55), whose person the base's record names. Run 5 (sixth pass,
law 47; D3): run 4 gave an agent's bytes to the root of its lend.

An agent the base keeps for nobody (**pending section L**): law 47 names no
person for it, and law 60 makes a lend to it a lend to someone else's agent;
the statement holds its bytes, as a run's, to the root of its lend (the map's
ledger line 3, `R5/cause-map.md` section 6).

Proved false at the end of run 3 (C12 of `R4/cause-map.md`: an agent on two
lends; neon's draft one is C3's; both mended in edition 3). Claimed for
`Table.v5`. -/
def aHoldIsMadeOnlyByUploading : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    let agents := (b.at (judgingPoint Table.v5 l.state a).base).agents
    ∀ st ∈ (Table.v5.idsOf a).starts, st.kind = .hold →
      ∃ row ∈ (Table.v5.idsOf a).starts, row.kind = .row ∧ st.src = some row.id ∧
        (∃ v d, row.payload = .body (.row v (some d))) ∧
        st.holder.isPerson = true ∧
        (a.sender.who.isPerson = true → st.holder = a.sender.who) ∧
        (∀ p, keptFor agents a.sender.who = some p → st.holder = .person p) ∧
        (a.sender.who.isPerson = false → keptFor agents a.sender.who = none →
          ∃ r, row.src = some r ∧
            (rootHolder l.state.started (l.state.started.length + 1) r = some st.holder ∨
              (find l.state.started r = none ∧
                ∃ p, (r, a.sender.who, p) ∈
                    (b.at (judgingPoint Table.v5 l.state a).base).makers ∧
                  st.holder = .person p)))

/-- Law 46. "Naming a digest gives nothing"; "bytes uploaded for a refused act
start no hold". After the next act at a reached world's line, bytes beside the
line sit under an id that is not ended, and were there before it, or came with
this act, which the line took, under a hold it starts (its id as the gate
makes it, `t.idsOf`); under `Table.v5` that hold names a row of the same act
that carries a digest. And a taken act's hold, unless the act ends it, keeps
the bytes that came with it (neon 2, 73). Said of every table: "bytes uploaded
for a refused act start no hold" and "naming a digest gives nothing" are said
of every upload, whatever the table. Run 5 (D15, K331): said of a reached
world and its next act, where run 4 said it of every world. -/
def bytesAreKeptOnlyForATakenUpload : Prop :=
  ∀ (ι : Type) (t : Table) (base : BaseRecord) (fold : ι → Judged → ι) (w : World ι)
    (x : Act × List Nat),
    ReachedWorld t base fold w → nextActAt t base w.line x.1 →
    (w.line.answer t base x.1 = .judged .taken → ∀ st ∈ (t.idsOf x.1).starts, st.kind = .hold →
      st.id ∉ (World.step t base fold w x).line.state.ended →
      (st.id, x.2) ∈ (World.step t base fold w x).bytes) ∧
    ∀ b : Id × List Nat, b ∈ (World.step t base fold w x).bytes →
    b.1 ∉ (World.step t base fold w x).line.state.ended ∧
    (b ∈ w.bytes ∨
      (w.line.answer t base x.1 = .judged .taken ∧ b.2 = x.2 ∧
        ∃ st ∈ (t.idsOf x.1).starts, st.kind = .hold ∧ st.id = b.1 ∧
          (t = Table.v5 →
            ∃ row ∈ (t.idsOf x.1).starts, row.kind = .row ∧ st.src = some row.id ∧
              ∃ v d, row.payload = .body (.row v (some d)))))

/-- Law 47. "Erasing one hold never removes another, in another part or in
another lane", and an erased hold's bytes are gone. At a reached world, the
bytes of a hold that is not ended, and that no taken act ends by name, are
still beside the line after the next act; and after a taken act that ends a
hold, no bytes sit under it. Said of every table: "never removes another" is
said of every erasure; a lane is one world, so another lane is untouched. Run
5 (D15, K331): said of a reached world and its next act, where run 4 said it
of every world. -/
def erasingOneHoldRemovesNoOther : Prop :=
  ∀ (ι : Type) (t : Table) (base : BaseRecord) (fold : ι → Judged → ι) (w : World ι)
    (x : Act × List Nat),
    ReachedWorld t base fold w → nextActAt t base w.line x.1 →
    (∀ b : Id × List Nat, b ∈ w.bytes → b.1 ∉ w.line.state.ended →
      (w.line.answer t base x.1 = .judged .taken → b.1 ∉ x.1.ends) →
      b ∈ (World.step t base fold w x).bytes) ∧
    (w.line.answer t base x.1 = .judged .taken →
      ∀ e ∈ x.1.ends, ∀ b ∈ (World.step t base fold w x).bytes, b.1 ≠ e)

/-- Laws 47, 48, 52 (law 52's default list; Q3 of sitting 2 kept erasing as a
default of the table, which `Table.v5` holds). "The writer can erase her own
bytes, and the lane's owners can erase anyone's by T"; "a person erases her
own entry in the vault, and the base's owners can erase another's by T". The
next act at a reached line (a lane for a hold, the base for a vault entry)
that is taken and ends a hold on bytes or a vault entry is sent by its holder,
or every voice it cites is live, agrees to this act as the gate reads it
(`Table.v5.idsOf a`; under the current owner state, unless the owners let
voices outlive it, law 53) and is held by one of its owners, and the owners
behind them win. Run 3's hypothesis that the state is well made is gone: a
reached state is. The holder of an agent's hold is its person (law 47, sixth
pass): the words are kept, and "her own bytes" reads that holder.

Proved false at the end of run 3 (C3 of `R4/cause-map.md`: an agent's draft
act on a base maker's id, mended in edition 3); the words are kept. Claimed
for `Table.v5`. -/
def bytesAndAVaultEntryAreErasedByTheirPersonOrByT : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (e : Id) (it : Item),
    nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken → e ∈ a.ends → find l.state.started e = some it →
    (it.kind = .hold ∨ it.kind = .vault) →
    it.holder = a.sender.who ∨
    ∃ x os, ownerState l.state.started = some (x, os) ∧
      (∀ v ∈ citedVoices a l.state.started,
        stands l.state.started l.state.ended v.id = true ∧
        (∃ u, v.payload = .names (contentOf (Table.v5.idsOf a)) u ∧
          (os.voiceDiesWithState = true → u = some x)) ∧
        ∃ seat ∈ os.seats, v.src = some seat.id ∧ v.holder = .person seat.person) ∧
      (∀ st ∈ a.starts, (bodyOf st).isSome = true) ∧
      os.family.wins (votersOf a l.state.started) = true

end Machine.Laws

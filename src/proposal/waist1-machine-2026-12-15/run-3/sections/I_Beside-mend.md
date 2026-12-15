# I_Beside: statements mended (stage 2)

Judge: `timeout 900 lake build Machine.Laws.I_Beside Machine.LawsPairs.I_Beside`: clean, every guard passes. Against the frozen core d7a609cc. All five names kept; no new statements.

| statement | law | row |
|---|---|---|
| `readingBytesNeedsSee` | 46 | **mended** (neon 79): now over a world reached from a line with no bytes, for `Table.v3`; a read gives bytes only under a live `.hold`, whose `src` names a `.row` with a digest in the same place, and `maySee` is on that row's place (the fact that names the bytes), not merely on the id read |
| `aHoldIsMadeOnlyByUploading` | 46, 47 | **mended** (neon 23, F066): `s.wellMade` added; the holder is the sender if a person, else `rootHolder` of the lend the row is written under (`row.src`), not `actRoot` (the first lend stood on); the holder is a person. The bytes side moved to the next statement |
| `bytesAreKeptOnlyForATakenUpload` | 46 | **mended** (neon 22, F065): kept bytes sit under an id not ended after the act; a new hold names a row of the same act carrying a digest (under `Table.v3`) |
| `erasingOneHoldRemovesNoOther` | 47 | **mended** (neon 21, F064): second half added, after a taken act every id it ends has no bytes beside the line, so a `World.step` that never erases fails it |
| `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` | 47, 48, 52 | **mended** (neon 3, F062, F063): `s.wellMade` added, which closes neon's fixed-path counterexample; the T branch now asks what `anActThatTakesTPassesInOneWay` (D) asks: each cited voice is live, names this act's content under the current state and sits in a seat, and the voters win. Pending mark on law 52 removed: Q3 (sitting 2) answered it, and erasing stays a default of the table, which v3 holds. Byte deletion is checked in `erasingOneHoldRemovesNoOther` |

Pairs added (LawsPairs/I_Beside.lean): the hold names row 400 in part 5; reading a row id gives nothing; an erased hold gives nothing even to its writer; `stateOf [g1]` and `stateOf [g1, g2]` and `stateOf [g1, up]` are well made, and `up` is taken there (the hypotheses hold together); lend 302's top holder is D; the hold is not ended after the upload; a refused erase removes no bytes.

## Neon wrong / not taken

- neon 3, "omits the positive capability" (the writer and the owners *can* erase): not a safety statement. The pairs show it (D erases her own; A and B by T; same for the vault). A liveness statement over every well-made state needs the act's signing and key checks spelled out. Left to the prover's stage, or to a new law statement if one is wanted.
- Law 48, "two stores can erase, nothing else can": cannot be stated. The core has no store besides the line and the vault.
- Law 46, "the digest is salted" and "the door may keep them for a set time": cannot be stated, as gate 1 found (the digest is a number, the door is outside the judge).

## What the core still needs (for the next edition)

- **The bytes against the digest.** `World.step` keeps `x.2` under the hold whatever the row's digest is: the judge never sees the bytes and the digest is a bare `Nat`. "The bytes match the digest" cannot be said until the digest is a function of the bytes.
- **The writer of an agent's bytes.** `startBacked`'s `.upload` uses `actRoot a started` with no `agents`, so it takes the first lend stood on, not the lend of the row (neon's `LoopholeActRootHead`). My `aHoldIsMadeOnlyByUploading` says what law 47 asks, so it is likely **false on this core** for an agent standing on two lends from different persons. Whether the root is the lend's or "the person whose agent it is" (law 60) is the K079/K085 question (Q1, Q5). If that answer is law 60's person, the last clause changes to that person.
- ~~Ids are not checked fresh~~: withdrawn, `liveWith` (Core.lean:943) checks it (the breaker).

## For the runner

Names kept, but the bodies changed, so these proofs will break: `Machine/Proofs/LawsCheck.lean`, `Machine/Proofs/Laws/EZFalse.lean` (it proves the old erase statement false; the new one adds `s.wellMade`), `Machine/Proofs/Laws/EZLimits.lean`; `Laws/U_NonInterference.lean` names them too. I did not build these; they are not mine to write.

## After the break (`I_Beside-break.md`)

- `erasingOneHoldRemovesNoOther`: **mended** as the breaker asks; the first half now asks `b.1 ∉ x.1.ends` only when the act is judged taken, so a refused erase that names a hold must keep its bytes.
- `readingBytesNeedsSee`: **mended**; the conclusion now starts with `(hold, b) ∈ w.bytes`.
- `aHoldIsMadeOnlyByUploading`: kept as law 47 says, and its docstring now carries **false on the frozen core** (the breaker's agent-on-two-lends case, checked in Lean); waits on Q1, Q5 (K079/K085).
- Ids: my note was wrong, and it is withdrawn above.
- No disagreement. Judge clean again.
- `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` (after the prover, I_Beside_Proofs2.lean): it said more than law 53 asks, so it now has D's condition: each voice names the content under some `u`, with `os.voiceDiesWithState = true → u = some x`. New pair: once the owners turn `voiceDiesWithState` off, an erase citing voices given under the old state is taken; with the default left on, the same erase is refused (`.backed`). Judge clean.

## After neon (`check-neon-2.md` §3, 72-75)

- 72 `readingBytesNeedsSee`, checked in Lean: **3, mended**. A store that keeps no bytes passed it vacuously. Added the converse: one who may see the hold's part reads the bytes kept under it. Pair: the agent's upload, read by D.
- 73 `bytesAreKeptOnlyForATakenUpload`, checked in Lean: **3, mended**. Added the positive half: a taken act's hold that the act does not end keeps `x.2`. Pair: `agentUp` keeps `[(411, [5])]`.
- 74 `aHoldIsMadeOnlyByUploading`, break 1: **1, already settled** (the agent on two lends, proved false). Break 2, the draft lane, where the hold is taken with the agent as holder: **2, a new falsity**. Marked in the doc, with a line in `next-edition.md`.
- 75 `bytesAndAVaultEntryAreErasedByTheirPersonOrByT`, worked by hand: two of its points taken, to match D: each voice is held by its seat's person, and every start has a body. Not taken: "nothing else can" (law 48), which has no second store in the core to state it against. "Safety only" was answered in the first round.
- Changed, for the prover: `readingBytesNeedsSee`, `bytesAreKeptOnlyForATakenUpload`, `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` (and the doc only of `aHoldIsMadeOnlyByUploading`). Judge clean.

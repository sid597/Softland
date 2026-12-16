# I_Beside, stage 3 break (run 5, edition 4, frozen 28c5f962)

Fable, 16 December 2026. I changed no file of the machine. Scratch:
`proofs/.lake/scratch/I_Beside/erasing_probe.lean`.

**Read:** `readingBytesNeedsSee`, `aHoldIsMadeOnlyByUploading` with its new
`keptFor`, `bytesAreKeptOnlyForATakenUpload`, `erasingOneHoldRemovesNoOther`
(four statements, one definition). Laws 46, 47 (`LAWS.md` 487-499), law 60
as law 47 cites it.

**Counts (rule 7):**

| | count | checked in Lean | by hand |
|---|---|---|---|
| holds | 4 | — | 4 (one try at a break run in Lean, which did not break) |
| the statement is weak | 0 | 0 | 0 |
| the core is wrong | 0 | 0 | 0 |
| settled by the map (not counted) | 2 | 0 | 2 |

Nothing goes back to the mender. One note for I's prover, under
`erasingOneHoldRemovesNoOther`.

## One row per name

| Name | Verdict | The way | Mark | Smallest case |
|---|---|---|---|---|
| `readingBytesNeedsSee` | holds | each conjunct against `World.read` and `World.step` (`Core.lean` 2881-2905); mutants of `World.read` | by hand | none. A read that served bytes of another hold, or to one who sees another part, breaks the first half; one that refused a party who may see breaks the second. The second half follows from `World.read` alone, with no use of "reached": it is the core's definition, so a changed core breaks it; it is not given by the statement's own definitions |
| `keptFor` | holds | the same `find?` on the same list as `actRoot` (1018-1021) | by hand | — |
| `aHoldIsMadeOnlyByUploading` | holds; its agent-kept-for-nobody clause is settled | the new clauses against law 47's sixth-pass words; `agents` read at the same point as the judge (`judgingPoint` reads place, sender, stamp, which `idsOf` leaves) | by hand; the core's side is the mender's four guards (`I5`: kept, the person's hold taken and the lender's refused; kept for nobody, the reverse) | none |
| `bytesAreKeptOnlyForATakenUpload` | holds | by `World.step`: bytes are added only when the answer is `.judged .taken`, under the made ids of the act's holds, with the act's bytes, then filtered by `ended` | by hand | none. An `.again` answer adds nothing, so a resend's bytes start no hold |
| `erasingOneHoldRemovesNoOther` | holds | a try through edition 4's D7, run in Lean: it did not break | by hand; the try's two outcomes checked in Lean | none; see below |

## The try at `erasingOneHoldRemovesNoOther` (did not break)

**The idea.** The statement is said of every table. Its first half says
bytes under an id that is not ended, and that a taken act does not end *by
name*, stay. Edition 4's D7 makes a taken act end more than it names:
`State.take` ends `usedBy s a` too (`Core.lean` 2593), the voices that agree
to it and the covers of one exact act. If a hold's bytes sat under an id
that `usedBy` returns, they would be erased by an act that names no hold.
`usedBy` looks an id up with `find`, the first item under it, so that needs
a hold sharing an id with an earlier voice or right: possible only where a
sender picks item ids (`Table.v3`).

**What Lean shows**
(`cd proofs && lake env lean .lake/scratch/I_Beside/erasing_probe.lean`:
exit 0, six guards pass).

- `Table.v3`: person 1 makes lane 5, gives her voice (id `X`) to a later
  act, then uploads with the hold written under `X`. The upload is refused
  `.live`, and no bytes are kept. `liveWith` asks "each id it starts is new"
  and that an act's own ids are distinct (`Core.lean` 1141), and `judge`
  asks `liveWith` under every table (2502).
- `Table.v5`: the gate makes the hold's id again (`⟨lid 60, 1⟩`). At the act
  the voice lets through, every hypothesis of the first half holds (`hyps`:
  the whole's points exist, each prefix of the world's run is the whole's
  lane line under the same base record, each act judged at a point of it,
  the answer `.judged .taken`, the bytes under a hold not ended and not
  named); the act ends the voice's id `X` (D7); the hold's bytes are still
  there.

**Worked by hand from that.** On a line run from the empty lane, under any
table, item ids are distinct (every start passed `liveWith`). `usedBy`
returns only ids whose item is a voice (`it.kind == .voice`) or gives a
right (`rightOn`: an ownership, a give, a lend). So it never returns a
hold's id, and the first half holds. The second half is the filter of
`World.step`.

**For I's prover (not a break).** Run 4's proof of the first half rested on
`ended = s.ended ++ a.ends`. On edition 4 that is false
(`R5/next-edition.md` line 32, D7), so the proof needs two facts it did not
need before: the ids of a line reached from empty are distinct, under every
table; and a hold's id is not in `usedBy`. Both are true by the reading
above; neither is proved.

## Settled (rule 6), not counted

1. **An agent the base keeps for nobody: its bytes go to the root of its
   lend** (`aHoldIsMadeOnlyByUploading`, last clause). Law 47 names no
   person for it, and the statement pins one. The map's section 6, ledger
   line 3 ("Its count goes to itself (C12), its bytes to the root of its
   lend (D3). Section L holds the open line"); the statement carries the
   pending mark. Worked by hand.
2. **"Naming a digest gives nothing" is said without the digest.** Both
   `aHoldIsMadeOnlyByUploading` and `bytesAreKeptOnlyForATakenUpload` ask
   that a hold comes with a row carrying *a* digest; neither ties it to the
   bytes, since `World.step` keeps whatever bytes came with the act. C21
   (K271), the map's section 5 and `R5/next-edition.md` line 8: it needs a
   model of a salted digest. Worked by hand.

## Smaller things seen, none a break

- `readingBytesNeedsSee`: the person an agent's hold is held by (law 47,
  sixth pass) may hold no see on the part; she can then erase her bytes
  (law 47) and not read them (law 46). Both laws say so.
- **Assumed, not checked:** that `payloadOk` asks of every taken act under
  `Table.v5`, one passed by the owners' voices among them, that a hold names
  a row of the same act with a digest. `readingBytesNeedsSee` and the
  `Table.v5` clause of `bytesAreKeptOnlyForATakenUpload` rest on it; the
  map's route 14 proves it for `aHoldIsMadeOnlyByUploading`.

## For Sid's page (rule 13)

| Claim | What shows it |
|---|---|
| under `Table.v3` a hold cannot be written under an id already there | `erasing_probe.lean`: `#guard (wld Table.v3 (pre tgLimit)).line.verdicts == [.taken, .taken, .refused .live]` |
| under `Table.v5` an act that uses a voice up leaves a hold's bytes | `erasing_probe.lean`: `#guard hyps Table.v5 tgLimit`, `#guard (after …).line.state.ended.contains X`, `#guard (after …).bytes == [(holdId Table.v5, [1, 2])]` |
| ids distinct on every reached line; `usedBy` never names a hold | worked by hand (`Core.lean` 1141, 2548-2576); not proved |

## Recorded (rule 7)

I, fable: weak 0 (0 in Lean), core wrong 0 (0 in Lean), settled by the map 2
(both by hand).

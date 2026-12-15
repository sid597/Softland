# I_Beside: stage 3, prove 2 (tier 2, opus)

Names given: aHoldIsMadeOnlyByUploading, bytesAndAVaultEntryAreErasedByTheirPersonOrByT. Neither is closed, so no `I_Beside_Proofs2.lean` is written (a file with nothing in it would only restate the earlier tier). The session's one file is `Ed3/H_Reactions_Proofs2.lean` (`H_Reactions-prove2.md`).

## Not closed (2)

- **bytesAndAVaultEntryAreErasedByTheirPersonOrByT**: not proved; looks true. Checked in Lean (scratch `proofs/.lake/scratch/I_Beside/probe2.lean`, `lake env lean`): the one way I saw to break it, law 53's third default (a voice sent by one who borrows the ownership, `voiceLentBy`), does not break it. Lane 5 made by person 1 with `voiceLent := true`, a lend of `S` to person 4, person 1's upload, person 4's voice naming the erasure: with the voice held by person 4 it is `refused .backed`; held by person 1 it is taken, and person 4's erasure of person 1's hold is then taken (`[taken ×5]` under `.v3` and `.v5`). `payloadOk`'s voice case asks `it.holder == st.holder` of the source ownership, so the voice is held by the seat's person and the statement holds there. Where a proof goes: `endBacked_iff` with `codeEnders` (hold and vault: `[.holder, .winning]`); `.holder` is the first disjunct; `.winning` is `tBacked`, which gives the owner state, each cited voice naming `contentOf` of the act as judged with its `under`, and its `src` a seat. Still needed: (1) an invariant of reached states that a voice is held by the holder of the ownership at its `src`, and that a seat's person holds the ownership of the seat's id (`wellMade`); (2) a cited voice stands (`liveWith`); (3) `bySilence` cannot end a hold or vault entry (it ends only seat ids; ids differ in a reached state); (4) `votersOf` equals `os.personsOf` of the voices' sources; (5) a start that is not a voice carries a body (`payloadOk`, and `tBacked` asks for no voice start).
- **aHoldIsMadeOnlyByUploading**: not advanced past prove 1. Stuck where prove 1 said: `st.holder.isPerson` for an agent, run or reaction sender needs an invariant of reached states that the top of every lend chain is a person's item, and that a draft's `roots` entries are the agent's makers (`draftPairs`); the base's `makers` clause needs `lanesAreMade`/`draftPairs` at the judging point. No counterexample sought at this tier.

## Recorded

- Rule 4: nothing proved false.
- Rule 5: no proof.
- Rule 2: no line added to `R4/next-edition.md` from I.

What shows each claim: the probe's output (verdicts above) from `lake env lean .lake/scratch/I_Beside/probe2.lean`; the rest is worked by hand from `Core.lean` (`endBacked` :1706, `tBacked` :1475, `bySilence` :1418, `payloadOk`'s voice case :1687).

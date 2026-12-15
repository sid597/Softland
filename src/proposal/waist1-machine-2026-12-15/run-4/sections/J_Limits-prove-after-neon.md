# J_Limits: prove after neon. Only: aSettingAboveTheCapIsKept

File: `proofs/Machine/Proofs/Ed3/J_Limits_Proofs3.lean` (namespace `Machine.Proofs.Ed3.J_Limits3`, imports tier 2's file and `LawsPairs.J_Limits`). LawsCheck imports it (one line added) and its J row is reworded.

Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed3.J_Limits_Proofs3`: "Build completed successfully (27 jobs)", first try. `timeout 1800 lake build Machine.Proofs.LawsCheck`: green (94 proved, 10 false, 17 stuck, of 121). No `sorry`, `native_decide` or axiom.

## Proved (a named piece, not the statement)

- `aSettingAboveTheCapIsKept_point5`, as mended after neon (the witness lane's owner state has two seats and asks two; the act names no voice). Contract: no (evaluation). Witness: J4's `mk (pers 1) 10 1` then neon's `voteAddOwner4`, `addOwner4`, `rowP5` (`LawsPairs.JAfterNeon`) in lane 5 under `jD`, then tier 2's base (`vHand 6`, the hand of the cap piece, `capH c`). Probed first with `#eval` (scratch `probe.lean`): the lane's four verdicts taken, owner state (2, 2), base length 3, `aH 9` answered `.judged .taken`. In the file: `answer_G` and `cap_G` by `rfl` with `c` and `n` free; `twoOwners_G`, `noVoice_G`, `row_G`, `owns_G`, `line5G`, `Deploy.ok` by `decide +kernel`. The act is tier 2's `aH n` (owner 1 alone sets the limit).

## Not closed (1), left out of the file

- **aSettingAboveTheCapIsKept**: point 3 (an act naming no voice is judged alike with any numbers in its starts) is still not begun, as tier 2 says: the judge carried through an act whose starts differ only in `.num` payloads (`idsOf`, `liveWith`, `Backed`'s `placed`/`mustSign`/`signed`/`onKeys`/`caused`/`startBacked`, `refuser`'s `statesOf`/`oncePerSlot`/`lawfulState`, `viewOf`, `levelAt`); the contract holds no congruence of the judge in the act. The after-neon brief named point 5 only; point 3 was the other half of why it was stuck. Points 1, 2, 4 are tier 1's.

## Recorded

- Rule 4: none proved false. Rule 5: point 5, contract no. Rule 2: no line added to `next-edition.md`.
- Scratch: `proofs/.lake/scratch/J_Limits/probe.lean`.

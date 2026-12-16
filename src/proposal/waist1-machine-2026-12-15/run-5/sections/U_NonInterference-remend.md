# U_NonInterference: the second mend (stage 3, step 3), on `Frozen: 28c5f962`

Breaks taken: none. The sentence that started this step names no break of U. The breaker's report (`U_NonInterference-break.md`) counts weak 0 and core-wrong 0. Its three breaks, all checked in Lean, share one cause (D6) and are settled by `next-edition.md` ("mend E (pilot)", "mend U"). By rule 6 they are not breaks to mend.

- `nonInterference`, `nonInterferenceForNamesNotHidden`: no text changed in this step. Both go to their prover as the first mend left them. That they are false on the frozen core is settled (D6): the prover proves them `_false` or lists them as the map says.
- For the arbiter: none.

Judge, from `proofs/`: `timeout 900 lake build Machine.Laws.T_NonEscalation Machine.LawsPairs.T_NonEscalation Machine.Laws.U_NonInterference Machine.LawsPairs.U_NonInterference` printed "Build completed successfully (23 jobs)". U's files were not written; `LawsPairs.U_NonInterference` was built again because the build had to rebuild T's modules.

Recorded (rule 7): of 0 checked breaks, 0 mended, 0 marked core, 0 to the arbiter.

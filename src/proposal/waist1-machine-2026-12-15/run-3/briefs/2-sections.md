# The thirteen sections: where each one's material is

Every section brief (`2-section-mend.md`, `2-section-break.md`,
`2-prove.md`) is run for one section, named in the sentence that starts the
session. `X` below is that section's file name.

| X | Laws (`proofs/LAWS.md` lines) | gate 1 (`R2/gate-1-report.md`, section 2) |
|---|---|---|
| `A_Record` | 1-4 (56-71) | A |
| `B_Judging` | 5-9, 54, 59 (72-128) | B |
| `C_StoredCode` | 6, 11-15 (129-148) | C |
| `D_Owners` | 16-23, 52, 53, 55 (149-281) | D |
| `E_Permissions` | 24-29, 50 (282-314) | E |
| `F_Identity` | 30-33, 56, 58, 60 (315-359) | F |
| `G_PartsReading` | 34-40 (360-400) | G |
| `H_Reactions` | 41-45 (401-428) | H |
| `I_Beside` | 46-48 (429-447) | I |
| `J_Limits` | 49-51 (448-470) | J |
| `S_DualSilence` | 17, 18, 21, and section L "who" (541-626) | grep the statement names |
| `T_NonEscalation` | 17, 21, 22, 24, 32, 52, 53, 56 | grep the statement names |
| `U_NonInterference` | 7, 13, 35, 36, 39, 40, 43, 45, 46 | grep the statement names |

For every section:

- the statements: `proofs/Machine/Laws/X.lean`; its pairs:
  `proofs/Machine/LawsPairs/X.lean`;
- neon's rows: `R2/check-neon.md` section 2a (lines 137-240) and section 3
  (lines 287-651), the rows whose statement is in `Laws/X.lean` (grep by
  name);
- the faults: `R3/faults.md`, the rows under "Statement" with this
  section's letter (the rows under "Statement, section not said" are law
  59's, which go to B, and law 60's, which go to F), and the rows of
  "Not said" that `R3/guards-report.md` gives to your section;
- the core: frozen at the commit named at the top of `R3/START.md`.
  `R3/core-digest.md` gives every definition of `Core.lean` and
  `LawsDefs.lean` with its line; read `Core.lean` only in the window you
  need. Never change `Core.lean` or `LawsDefs.lean`: a change the core
  still needs is written in your report for the next edition;
- reports go under `R3/sections/`.

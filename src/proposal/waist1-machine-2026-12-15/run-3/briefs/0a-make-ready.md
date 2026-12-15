# Stage 0a: make ready (sonnet, high)

Read `R3/briefs/COMMON.md` first. No judgment is asked of you: this is
mechanical work, checked by Lean.

## Goal

Check the tree, write the core's digest by script, and split the laws into
one file per section, so that thirteen later sessions can each work on one
section's file without touching another's.

## What exists

- `proofs/Machine/Core.lean` (1,999 lines), `proofs/Machine/LawsDefs.lean`
  (482 lines): the definitions.
- `proofs/Machine/Laws.lean` (1,487 lines, 99 statements, `namespace
  Machine.Laws`) and `proofs/Machine/LawsPairs.lean` (1,453 lines,
  `namespace Machine.LawsPairs`, a "Fixtures" section at lines 25-67). Both
  have thirteen sections marked `/-! ## ... -/`: A to J, then "The dual
  game and silence", "Non-escalation", "Non-interference".
- `proofs/Machine.lean` imports both; `proofs/Machine/Proofs/LawsCheck.lean`
  and `proofs/Machine/Proofs/Laws/*.lean` use the statements by name.

## The work

1. `git status --short` from the repository root: it should show only
   `proofs/Softland/M1/Scratch.lean`. Then from `proofs/`:
   `timeout 900 lake build Machine` and `timeout 900 lake build Fusion`.
   Note for each: green or not, and its time (`time`).
2. Write `R3/tools/digest.py` (python3, standard library) and run it to
   write `R3/core-digest.md`: for every `def`, `abbrev`, `structure`,
   `inductive`, `class`, `instance`, `opaque` of `Core.lean` and
   `LawsDefs.lean`, one entry: its name, the line it starts at, its
   signature (the text up to `:=`, `where` or the first constructor, on one
   line, at most 300 characters), and its `/-- ... -/` comment if it has
   one (at most 3 lines). Grouped by file, in file order. The runner runs
   it again after the core changes, so it takes no arguments and writes the
   same file each time.
3. Split. For each of the thirteen sections, one file under
   `proofs/Machine/Laws/` and one under `proofs/Machine/LawsPairs/`, named
   by section: `A_Record`, `B_Judging`, `C_StoredCode`, `D_Owners`,
   `E_Permissions`, `F_Identity`, `G_PartsReading`, `H_Reactions`,
   `I_Beside`, `J_Limits`, `S_DualSilence`, `T_NonEscalation`,
   `U_NonInterference` (`.lean`). The fixtures go in
   `proofs/Machine/LawsPairs/Fixtures.lean`.
   - Text is moved, not changed: same names, same namespaces (each file
     opens and closes the namespace of the file it came from), same
     comments. A file's own header (imports, `open`, `set_option`,
     `variable`) is repeated in each piece as it needs.
   - **No section file imports another section's file.** Each imports only
     what is below it (`Machine.LawsDefs`, `Machine.Core`, the fixtures,
     for a pairs file its own section's statements file if it uses them).
     A helper that one section defines and another uses moves, unchanged,
     to `proofs/Machine/Laws/Shared.lean` (or the fixtures file), which
     both import. This is what lets thirteen sessions build side by side.
   - `Laws.lean` and `LawsPairs.lean` become files of imports only, so
     that everything that imported them still builds.
4. From `proofs/`: `timeout 900 lake build Machine`, green. Count the
   statements before and after by the same script or `grep` (99 before;
   say how you counted) and check that `LawsCheck.lean` still builds.
   Also time `lake build Machine.Laws.A_Record` after touching that one
   file, and `lake env lean proofs/Machine/Laws/A_Record.lean` (run from
   `proofs/` with the path `Machine/Laws/A_Record.lean`).

## Files you may write

`R3/tools/digest.py`, `R3/core-digest.md`, `proofs/Machine/Laws.lean`,
`proofs/Machine/LawsPairs.lean`, new files under `proofs/Machine/Laws/` and
`proofs/Machine/LawsPairs/`, and `R3/stage-0a-report.md`. Nothing else.

## Done

`lake build Machine` green after the split with 99 statements, the digest
written, and `R3/stage-0a-report.md` (at most 40 lines): the two first
builds and their times, the statement count before and after and how, the
helpers moved to `Shared.lean` or the fixtures, the time of one section's
build and of one `lake env lean`.

## Budget

25 minutes, 40 tool rounds.

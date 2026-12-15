# Stage 0c: break the fusion's statements (opus, high)

Read `R3/briefs/COMMON.md` first. Your only job is to break. You prove
nothing and change no Lean file of the fusion.

## Goal

`proofs/Fusion/` (8 files, 16,322 lines, built by a Gemini session in run
2, green on the core of run 2) has been read by nobody. Find which of its
theorems say less than they seem to, three ways:

- **too weak:** it holds of a machine that does what the claim says must
  not happen, or its conclusion is one the definitions give for nothing;
- **empty:** its hypotheses cannot hold together, or hold only of a
  history so narrow that the claim says nothing of the store;
- **off target:** it proves something other than what its comment and
  `R2/fusion-report.md` say it proves.

## What exists

- `R2/check.md`: the brief a breaker had for the machine's statements in
  run 2. Take its method and its marks; the targets here are the fusion's
  theorems, not the machine's.
- `R2/fusion-report.md`: what the fusion claims. Section 3 lists the
  theorems in plain words, section 4 which are universal and which are
  examples, section 6 the preconditions (`SysReady`, `ValidInterleaving`).
- `R2/fusion.md`: the brief the fusion was built from.
- `proofs/Fusion/*.lean`. Read by declaration, not whole: `grep -n
  "^theorem\|^lemma\|^def\|^structure\|^inductive"`, then the windows you
  need. Start from the theorems section 3 calls the main ones.
- `R3/core-digest.md`, once stage 0a has written it; until then
  `grep -n "^def\|^structure\|^inductive\|^abbrev" proofs/Machine/Core.lean`.

## The judge

A claim is marked **checked in Lean** only when a file under
`proofs/.lake/scratch/fusion/` shows it (`lake env lean` on that file, from
`proofs/`: a witness that the hypotheses hold of a machine that breaks the
claim's intent, or a proof that they cannot hold together). Otherwise mark
it **worked by hand** and give the steps.

## Files you may write

`R3/check-fusion.md`, and scratch under `proofs/.lake/scratch/fusion/`.

## Done

`R3/check-fusion.md`: section 1, the broken theorems worst first, each
with its mark and its smallest case; section 2, one row for every main
theorem (broken / holds / not read); section 3, the Lean of each checked
claim. Count at the top.

## Budget

45 minutes, 60 tool rounds. Do not run `lake build Fusion` (another session
runs it now); use `lake env lean` on your scratch files only.

# Stage 3: D's six stuck owner statements (tier 1: opus, max; tier 2: fable, high, once)

Read `R4/briefs/COMMON.md`, then `R4/briefs/3-sections.md` ("D's six
stuck"). The sentence that started you says which:

| Line | You are | Budget | You prove | Your file | Your report |
|---|---|---|---|---|---|
| "Tier 1." | opus, max | 45 minutes, 50 tool rounds | the six | `D_Owners_Stuck.lean` | `R4/sections/D_Owners-stuck.md` |
| "Tier 2. Only: …" | fable, high, once | 30 minutes, 35 tool rounds | the names given | `D_Owners_Stuck2.lean` | `R4/sections/D_Owners-stuck2.md` |

Files in `proofs/Machine/Proofs/Ed3/`, namespace
`Machine.Proofs.Ed3.DStuck` (tier 2: `DStuck2`).

## Goal

Run 3 left six of D's owner statements stuck, five of them for want of a
full positive verdict: a proof that `judge` takes a given act, through
`liveWith`, every clause of `Backed`, `startBacked`, `endBacked`, `tBacked`,
`mustSign` and the refuser at level 0. Close them on the frozen core, or
find each one false.

## The six, and where each stuck

`anOwnerMayChallengeAnother`, `aPersonWhoHasSignedInMakesALane`,
`anOwnerActIsJudgedByTheStateItLeaves`, `aRemovalBySilenceIsTaken`,
`theOwnerStateSaysWhoOwns`, `aVoiceIsItsOwnersOwnAct`: the reason of each
is in `3-sections.md`, from `R3/lawscheck-report.md`; the tries in
`R3/sections/D_Owners-prove-3.md` to `-prove-6.md`.

## What exists

- The statements as stage 3's mender left them:
  `proofs/Machine/Laws/D_Owners.lean`, with `R4/sections/D_Owners-mend.md`
  and `-break.md`, `-remend.md`.
- **The contract:** `proofs/Machine/Contract.lean`,
  `R4/contract-report.md`. A full positive verdict is what its `judge`,
  `Backed` and `levelAt` lemmas are for; use them, and if one is missing,
  prove it in your file under a name the contract could take.
- The invariants of a reached state:
  `proofs/Machine/Proofs/Ed3/Reached_Proofs.lean` (`theOwnerStateSaysWhoOwns`
  needs one over every taken act).
- Run 3's attempts, of edition 2: `proofs/Machine/Proofs/Laws/D_Owners_Proofs3.lean`
  to `6`. What is known (rule 6): `R4/cause-map.md`, LawsCheck's list,
  `R4/next-edition.md`.

## The work, the judge, the files

As `R4/briefs/3-prove.md` says, with the file names above: a proof each, or
`<name>_false` with a line in `R4/next-edition.md`, or listed with where it
stuck. From `proofs/`:
`timeout 900 lake build Machine.Proofs.Ed3.D_Owners_Stuck` (tier 2:
`…Stuck2`). No `sorry`, no `native_decide`, no new `axiom`. Tier 2 does not
touch tier 1's file.

## Recorded

Rule 5: for each proof, contract yes or no; and the contract lemmas you
proved in your file that the contract lacked, by name.

## Reply

Your reply is checked against this schema:
`{done: string, left: string[], changed?: string[], checked?: string[]}`.
`done`: at most ten lines. `left`: each of the six not closed, by bare
name. `changed`, `checked`: empty.

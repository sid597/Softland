# D's six stuck owner statements, tier 1 (opus, max)

File: `proofs/Machine/Proofs/Ed3/D_Owners_Stuck.lean`, namespace `Machine.Proofs.Ed3.DStuck`. Frozen core af839ec6: `diff -q <(git show af839ec6:proofs/Machine/Core.lean) Machine/Core.lean` printed "SAME".

**The judge.** From `proofs/`: `timeout 900 lake build Machine.Proofs.Ed3.D_Owners_Stuck` printed "✔ [16/17] Built Machine.Proofs.Ed3.D_Owners_Stuck" and "Build completed successfully (17 jobs)", exit 0. `grep -nE "sorry|native_decide|^axiom| axiom "` on the file found nothing (exit 1). `lake env lean .lake/scratch/DStuck/Ax.lean` runs `#print axioms` on both theorems and has an `example` of each `Machine.Laws` statement taken from its theorem. Both theorems print `propext`, `Classical.choice` and `Quot.sound`, and nothing else.

## Proved (2), both through the contract
- **`anOwnerMayChallengeAnother`** (`anOwnerMayChallengeAnother_holds`). Contract: **yes**. It uses `judge_taken_iff`, `Backed_iff`, `levelAt_le`, `judgingPoint_idsOf` and `idsOf_*`.
  - The made act is `a` with one challenge whose id is `⟨a.id, 0⟩`.
  - **Live:** the id is new (the hypothesis), and the one id it stands on is `o`, which is found, stands, is hers and is no row.
  - **Backed:** all nine conjuncts of `Backed_iff` hold.
    - The challenge sits `.fixed`, and the sender is not `:system` and comes through a live way.
    - `mustSign` is the same as `signaturesOn .v5`, because a line with an owner state is made (`unmade_of_ownerState`).
    - The act is not on keys, `caused` holds with no cause, and it starts no voice.
    - `startBacked`: shape `.mark`, naming `.never`, the challenge case of `payloadOk`, and `.oneOwner` → `ownsNow` through `o`.
    - It ends nothing.
  - **Refusal none:** the act's level is 0. The challenge's row in `.v5` is `level := .is 0`, and `levelAt_le` carries that, so close, limits and rules do not reach it. The code's checks pass (two ids, no owner state, no ownership start).
  - `_hnext` is not used. It holds at every state that meets the other hypotheses: the base or a lane, open or closed.
- **`aPersonWhoHasSignedInMakesALane`** (`aPersonWhoHasSignedInMakesALane_holds`). Contract: **yes**. It uses the same lemmas and `idsOf_sender`, `_ends`, `_standsOn`, `_place`.
  - **Live:** three new made ids, distinct by index.
  - **Backed:**
    - `mustSign` reads `os.signatures` at an unmade line.
    - The lane is started by `.making`.
    - The ownership is started by `.ownerAct`: its seat is `⟨a.id, 1⟩`, the ownership's made id.
    - The owner state is started by birth, with `seatsAccount` at the empty line.
  - **Refusal none:**
    - `lawfulState` follows from 1 ≤ T ≤ w and one seat.
    - The ownership's holder is signed in, and holds a key where the state is born with signatures on.
    - `openFor .v5 {} = .unmade`, so `mayMake` decides, from the statement's `lanesByRight` hypothesis.
    - The place is fixed, and the act starts no row.
  - `_hnext` is not used. It holds for every base record.
  - By reading, not in Lean: a deploy writes the base's owner state (`Deploy.owners`, `Reached.lean`), so the empty state of `nextActAt` is a lane's and never the base's.

## Lemmas proved here that the contract lacks
- `unmade_of_ownerState`: a line with an owner state is made.
- `judge_pol`, `siOf_v5`, `polOf_v5`: under `.v5`, the policy and sign-ins that the judge reads are `LawsDefs`' `policyFor`. Its `.v3` judging point equals `.v5`'s, and `signInAtJudging` is on. The contract could take these for every table with `.v3`'s `blindAtOwnStamp`.
- Table facts by `rfl`, which are not contract lemmas: `v5_entry_{challenge,lane,ownership,ownerState}`, `v5_cs_*` (`codeStarter` under `tInCode`), and the flags the proofs read.

## Not closed (4): none begun in Lean (the budget went to the two above)
- **`anOwnerActIsJudgedByTheStateItLeaves`.** This file's pattern carries refusedLive, placed, the sign-in, `mustSign`, causes, voice and the refuser. `lawfulState` follows from `meetsLaws17And18`, and the key clause is the statement's own hypothesis. Three steps are left:
  - `startBacked` of the owner state by `.winning`, which needs `tBacked` from `votedAsSaid` and `wins`;
  - `endBacked` of each ended ownership (the `.ownerAct` ender);
  - the ownership starts by `.ownerAct`, from `seatsAccount` of the made act.
- **`aRemovalBySilenceIsTaken`.** The same three steps, plus `levelAt = 0` through `restsOnSilence` (`bySilence` from `removesBySilence`, then `levelAt_zero_iff`), so that a closed lane takes it.
- **`theOwnerStateSaysWhoOwns`.** This needs an invariant by `reached_of_step`, in two parts:
  - the deploy: `Deploy.ok_wellMade`, since `wellMade` holds `ownersAsSaid`;
  - each step: only an act that starts an owner state, with `seatsAccount` of its made ids, starts an ownership (`.ownerAct`, `.making`) or ends one (`endedBy := [.ownerAct]`).
- **`aVoiceIsItsOwnersOwnAct`.** This needs two facts at the line: the voice's source ownership stands (through `liveWith` on what it stands on, or the lent chain where `voiceLent` is on), and an owner state exists. `voiceKeepsState := true` in `Table.v3` (checked by reading `Core.lean`) makes the `under` id an owner-state item, so that road to falsity is closed.

Nothing was proved false, so no line went to `next-edition.md`.

Scratch: `proofs/.lake/scratch/DStuck/` (`S1.lean`, `S2.lean` hold the trials; `Ax.lean` the axiom check).

Recorded (rule 5): two proofs, both through the contract (yes, yes). The contract lacked these lemmas, now proved in the file: `unmade_of_ownerState`, `judge_pol`, `siOf_v5`, `polOf_v5`.

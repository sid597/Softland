# D_Owners part 1: prove, tier 2 (report)

File: `proofs/Machine/Proofs/Ed3/D_Owners_Part1_Proofs2.lean` (namespace `Machine.Proofs.Ed3.D_Owners_Part12`; the false proof in `….Close`). Frozen core `af839ec6`. Given: aWellMadeStateStaysWellMade, anActThatTakesTPassesInOneWay, herVoiceIsTakenBack.
Judge: `timeout 900 lake build Machine.Proofs.Ed3.D_Owners_Part1_Proofs2` from `proofs/`: "Build completed successfully (27 jobs)". `grep -nE "sorry|native_decide|^axiom"` finds only the header's words. `lake env lean .lake/scratch/D_Owners_Part1_2/ax.lean`: herVoiceIsTakenBack on `propext, Classical.choice, Quot.sound`; the false proof on `propext, Quot.sound`.

## Proved (1)

- herVoiceIsTakenBack: contract yes (`judge_taken_iff`, `refusedLive_eq_false_iff`, `Backed_iff`, `refuser_none_iff`, `everyItemHasItsShape_v5` for the voice's slot, so `stands` is its live chain). Run 3's proof (`Proofs/Laws/D_Owners_Proofs3.lean`) mended to edition 3: the act starts nothing, so `Table.v5.idsOf a = a`; `siOf` is `policyFor`'s (`signInAtJudging` on, `blindAtOwnStamp` off in both tables); the end of a voice is at level 0 (`endsFreely`), so close, limits and rules do not reach it.

## Proved false (1), at a reached lane (not an unreached state)

- anActThatTakesTPassesInOneWay: `Close.anActThatTakesTPassesInOneWay_false`, contract no (kernel evaluation, `decide +kernel`). Lane 5 of `LawsPairs.T4` (deploy `tD`, person 1 owns alone, T = 1), `h0 ++ [vote shutH]`, then `shutH`: the close of the lane on her voice, standing on `OS, V, S`, which also starts an "I am here" of hers whose payload is `.names`. Judged `.taken` (and the line's verdicts `[.taken, .taken, .taken]`), `takesT` true, and that start has no body, against the statement's `(bodyOf st).isSome`. Cause: new, beside C16 (`tBacked` says "no voice" by kind; `payloadOk` takes any payload on `.here`, `.hold`, `.ownership`, `.lane`, `.keyLeave`, `.vault`, `.maker`). Whether the statement (say it by kind) or the core (refuse `.names` off a voice) is mended is the arbiter's. Line added to `next-edition.md`. Shown by the build above; the witness first by `#eval` in `.lake/scratch/D_Owners_Part1_2/tw.lean` (without `S` in `standsOn` it is `.refused .backed`: an "I am here" needs her ownership, `starterOk` herself).
- Not tried: whether the statement holds once that conjunct is said by kind. The positive proof would need three invariants of a reached state not in the contract (distinct ids; each voice's source is an ownership of its holder; each seat of the current owner state is an ownership of that seat's person, from `seatsAccount`), and `takesT`'s cases matched to the enders and starters that require `.winning` (a piece's `.handed` against `standsOnHandOf`), plus `votersOf` against `os.personsOf` and `bySilence` against `removesBySilence` (`timedOut .v5` against `.v3`).

## Not closed (left out, no `sorry`)

- aWellMadeStateStaysWellMade: not begun. It needs `State.ownersAsSaid` of every reached state (theOwnerStateSaysWhoOwns, stuck in `3-D-stuck.md`) and what a taken act keeps of `State.sound`, `hangsOnEarlier`, `oneOwnerSlot` (`everyReachedStateIsWellMade` is listed as not proved in `contract-report.md`). No break found; none tried.

## Rule breaks

Two edits of scratch files through `sed -i` (`hv.lean`, `tw.lean` under `.lake/scratch/D_Owners_Part1_2/`), and the scratch folder made with `mkdir`; COMMON says Write or Edit only. The proof file, this report and the `next-edition.md` line went through Write and Edit.

# Section T (Non-escalation): the statement mended against the frozen core d7a609cc

Judge: `lake build Machine.Laws.T_NonEscalation Machine.LawsPairs.T_NonEscalation` clean
(15 jobs, every `#guard` passes). No proofs. One statement, name `nonEscalation` kept; it now has five parts (was three).

| Statement / part | Neon (check-neon.md:40, 377; F069) | Now |
|---|---|---|
| part 1, T acts backed by their owners | broken: smuggled `.names` starts (checked in Lean) | mended: an act that takes T has `a.starts.all (bodyOf ·).isSome`, so it carries nothing its content (which drops `.names` starts) leaves out. Pairs: `cl [351,352]` taken; `smuggled` (same `contentOf`, plus a voice start) refused. |
| part 1, law 32 | broken: no signature anywhere, so turning off `signFixed`/`voiceSigned` passes | mended: for each cited voice, the taken record act that started it is `signed` under `base.at j.point.base` whenever `mustSign Table.v3 j.act` holds on the current line. Pairs: `signedVoice` taken on `lane3s`, the same voice unsigned refused; an unsigned voice in the base refused. |
| part 2, keys | words say more (no `isPerson`) | mended: a taken key start is for its own sender, who is a person. Pairs: D adds her own key (taken), A adds one for D (refused), agent 9 adds one for itself (refused). |
| part 3 (new), law 22 hands | broken: `.hand` provenance/holder never checked (checked in Lean) | mended: a taken hand start goes to a person; a taken act that `standsOnHandOf` a piece stands on a hand of that piece that is live (`stands`) and held by a person, its sender. Provenance of a hand started in the history is part 1 (starting a hand takes T); a hand in the begun state is taken as begun. Pairs: D changes a global rule on her live hand (taken), not after she ended it (`R .live`); a hand to an agent refused. |
| part 4 (new), law 24 | broken: law 24 cited, not stated | mended: a taken give or lend comes from an item its sender holds, and its right is `within` her `rightNow` there (narrowed and capped). Pairs: D holding see+give passes see+give to C and see to agent 9 (taken); passing write is refused both ways. |
| part 5 (was 3), removal by silence | broken: her own part-write or refused act could stop her clock | mended to Q4's answer (b): her time still runs after any act not hers, and after any act of hers that is refused or not on the fixed path. Pairs: B's taken row in part 5 and B's refused close leave her out at 10; her "I am here" stops it (kept). |

Pending marks kept: step 0 (law 52), L24, section L, "the three defaults of law 53", P18.

## New statements

None; parts 3 and 4 are new conjuncts of `nonEscalation`. Law 24 is said once more here in non-escalation form (within, not only "has give"); E's `passingARightToAPersonNeedsTheRightToGive` is not imported, so the two files stay independent.

## Choices made here, for the breaker

- Part 1's signature clause reads `mustSign` on the *current* state for an earlier voice act: the voice is under the current owner state `x` (part 1), so its signatures flag is the one the voice was judged under. In a base, `isBase` does not change.
- Part 3 asks the hand to be held by a person; agents borrow only (law 16, E's `agentsRunsAndReactionsOnlyBorrow`). A lend of a hand is not a kind, so `stood` never yields one held by an agent today.
- Part 4 places the right at `a.place`, as E does; a give sits on the part its right is on (E's `aPermissionIsOnOnePartAndGivesWhatItSays`).

## What the core may still need (not checked by proof)

- `stood` finds items in `started` without asking that they stand; part 3 asks the hand be live. The core refuses an ended hand (`R .live`, pair above) through `Backed`'s "she holds each right she stands on"; the proof must go through that check.
- Q4 (b) says any taken fixed act of hers stops her clock; the core's `stoppedBySent` counts only acts that end a voice of hers or the lane, by the owner state's `stops`. Part 5 is true either way (it states only what does not stop it); what does stop it is `herAnswerStopsHerClock`'s (section S), and the default of `stops` may need to become "any fixed act of hers" in the next edition.
- Users of the name: `Machine/Laws.lean` and `Laws/D_Owners.lean` (mentions), and the run-2 proofs `Proofs/Laws/EZNonEscalation.lean` and `EZEscalation.lean`, whose proof of the old three parts no longer matches: they are stage 2b's (proving), not mended here.
- `Laws/D_Owners.lean:299` says "the third part of `nonEscalation`": that part is now the fifth (D's file, not written here).

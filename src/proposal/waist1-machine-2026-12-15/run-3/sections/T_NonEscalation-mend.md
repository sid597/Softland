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

Pending marks kept: step 0 (law 52), L24, section L, P18. Law 53's three defaults: now a hypothesis, see below.

## New statements

None; parts 3 and 4 are new conjuncts of `nonEscalation`. Law 24 is said once more here in non-escalation form (within, not only "has give"); E's `passingARightToAPersonNeedsTheRightToGive` is not imported, so the two files stay independent.

## Choices made here, for the breaker

- Part 1's signature clause reads `mustSign` on the *current* state for an earlier voice act: the voice is under the current owner state `x` (part 1), so its signatures flag is the one the voice was judged under. In a base, `isBase` does not change.
- Part 3 asks the hand to be held by a person; agents borrow only (law 16, E's `agentsRunsAndReactionsOnlyBorrow`). A lend of a hand is not a kind, so `stood` never yields one held by an agent today.
- Part 4 places the right at `a.place`, as E does; a give sits on the part its right is on (E's `aPermissionIsOnOnePartAndGivesWhatItSays`).

## What the core may still need (not checked by proof)

- `stood` finds items in `started` without asking that they stand; part 3 asks the hand be live. The core refuses an ended hand (`R .live`, pair above) through `Backed`'s "she holds each right she stands on"; the proof must go through that check.
- (Corrected after the break.) The core's clock does follow Q4 (b): `answers` reads her here, voice, challenge and owner-state items (by `stops`, default `FixedAct.all`), and `stoppedBySent` reads her take-backs and closes.
- Users of the name: `Machine/Laws.lean` and `Laws/D_Owners.lean` (mentions), and the run-2 proofs `Proofs/Laws/EZNonEscalation.lean` and `EZEscalation.lean`, whose proof of the old three parts no longer matches: they are stage 2b's (proving), not mended here.
- `Laws/D_Owners.lean:299` says "the third part of `nonEscalation`": that part is now the fifth (D's file, not written here).

## After the break (`T_NonEscalation-break.md`)

Judge clean again (15 jobs). The breaker's `breaks.lean` no longer checks against the mended statement: both theorems fail.

- `part5_false` (checked): **mended**. Part 5 now covers only acts that start no owner state. A removal, by silence or by T, a new seat, and a change to the timer or `stops` are all owner acts, so they fall under part 1. Pair: `removeBC` starts an owner state; B's row does not.
- `part1_false_where_voices_are_lent` (checked): **mended with the law's default as a hypothesis**. A new `voicesAtTheirDefaults` (voice dies with its state, can be taken back, is not lent) is assumed by parts 1 to 5. The lent case (an agent on a lend from her ownership gives her voice, and so answers for her) is **not stated**. Saying it needs `backedByTheirOwners` (LawsDefs) to accept a voice whose sender stood on a lend from the seat's ownership; that is for the next edition. Pairs: `lane3`, `lane3t` and `aBase3` are at the defaults; `lentOn lane3` is well begun and is not.
- Docstring: "the three defaults of law 53" is no longer a pending mark. It is the hypothesis now.
- By hand, part 4: **taken**. The source must stand, and passing to another person needs `q.give`. Pairs: D holding see with no give passes nothing; D passes nothing from a give A has ended.
- By hand, part 4 `release`/`maker`: left out. A release's right is on its source part, not `a.place`, so it would need a clause of its own. E covers `maker`.
- By hand, `keyLeave` and an ownership ended with no owner state: not taken here. Neither is in `takesT` (LawsDefs). The core refuses the bare ownership end. Starting a `keyLeave` is `.winning` in the table and belongs to section F/D's law 56 statement.

## After neon (`check-neon-2.md` row 115, section 3 item 77; judge clean, 15 jobs)

- Break 1, `not_nonEscalation_part4_lendHand` (checked): **3, mended**. It has the same cause as the prover's `nonEscalation_false`, but the fault is in the statement, not the core: law 22 lets a hand be lent to one's own agent. Part 4 now covers gives and lends of a right only. Part 3 now covers a lent hand: it hangs on a live hand that its sender holds.
- Break 2, `not_nonEscalation_part1_lentHandPolicy` (checked): **3, mended**. LawsDefs' `takesT` reads only `.hand`, so an agent's change made on a lent hand counted as taking T. Part 1 now uses `takesTHere`, which counts a lent hand as the hand it comes from. Part 3 asks that the lend and its hand both stand. Pairs: neon's history is taken, `takesT` is true and `takesTHere` is false; once D ends her hand, the agent's change is refused. Noted in `next-edition.md`.
- Break 3, `not_nonEscalation_part5_partVoice` (checked): **3, mended**. The case is an unreached state (an ownership at `.part 0`). Part 5 is now said inside `inEveryLine` (lines reached from a well-begun state, at the voice defaults), not of every `l`.
- By hand, left: the T act's own signature, `keyLeave` in `takesT`, part 3's hand provenance in the begun state, narrowing-widening (already in next-edition, E), and the second key's signature (F).
- Neon's three theorems no longer elaborate against the new shape. That shows the shape changed, not that the statement now holds.

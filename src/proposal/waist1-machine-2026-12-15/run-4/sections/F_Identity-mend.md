# F_Identity: the mend (run 4, stage 3, step 1)

Judge: `timeout 900 lake build Machine.Laws.F_Identity Machine.LawsPairs.F_Identity`
from `proofs/`: "Build completed successfully (19 jobs)" (run once, clean).
Files: `proofs/Machine/Laws/F_Identity.lean` (imports `Reached`, `NextAct`;
`ReachedState` and `placedStart` removed; one new definition, `carriesARight`),
`proofs/Machine/LawsPairs/F_Identity.lean` (older guards on `.v3` kept, one
guard that read `placedStart` cut to `aBase3.sound`; new namespace `F4`:
histories from a deploy, `ok` = the Bool half of `ReachedWhole`, under `Table.v5`).

## The statements (13; all now of `Table.v5`, none new)

| Statement | Change |
|---|---|
| everyActOnTheFixedPathIsSigned | changed: of `nextActAt Table.v5 b l a`; words kept (C7) |
| anActOnHerKeysIsSigned | changed: of `nextActAt`; words kept (C8) |
| anActOnAPartOrThePolicyIsUnsigned | changed: `ReachedState` gives way to `nextActAt` |
| severalKeysAreOneVoice | changed: was of every state, now of `nextActAt` |
| anOwnerCountsOnce | changed: second half of `nextActAt` (was `s.sound`); first half of every weighted family (law 17: "weight belongs to the owner" is said of the count) |
| aRevokedKeyStopsWorkingWithinTheDoorsLag | changed: of `nextActAt` (was every state) |
| theBasesRecordIsItsLinesPolicy | changed: conjunct 1 of `ReachedBase` (was `placedStart`+sound, `runBase`); conjunct 2 as `b <+: (baseStep v5 (l, b) a).2` at a reached base; conjuncts 3-5 of `Reached Table.v5 s` |
| everyKindSitsWhereTheTableSays | changed: of `nextActAt`; a lend sits where its source sits (new clause; `lent` left out of the on-a-part clause); pending mark dropped (laws 24, 57, 60; K259) |
| noRightReachesThePolicyOrAPersonsRecord | changed: second half of `nextActAt`, takes away only items that carry a right (`carriesARight`: given/lent with a right payload), so a lent hand stays; pending mark dropped (laws 22, 24, 60; K259). First half of every item (law 56: "law 28 does not reach them") |
| onlyAPersonAddsAKeyForHerself | changed: of `nextActAt` |
| onlyAPersonSaysWhoseAgentIsHers | changed: of `nextActAt` (was `s.sound`); fifth pass: the agent's id is `⟨p, v⟩`, made from the sender (law 60, R1) |
| anAgentIsOnePersonsAgent | changed: of `Reached Table.v5 s` (run 3's one-person start and history give way); adds `p = n.person` (R1) |
| aLendToAnAgentNotHersNeedsTheRightToGive | changed: of `nextActAt`; words kept; comment says the fact, not the id, makes an agent hers |

Said of every state (rule 4): only `anOwnerCountsOnce`'s first half (a
claim about `Family.weighted`, no state) and
`noRightReachesThePolicyOrAPersonsRecord`'s first half (`rightOn` of every
item), each with the law's words in its comment.

## The 39 in F (rule 6), by `R4/cause-map.md` lines 882-887

| Row | Statement | Map | Done |
|---|---|---|---|
| 25 | everyKindSitsWhereTheTableSays | the statement | said again: a lend sits where its source sits |
| 26 | anAgentIsOnePersonsAgent | C1 | words kept, of reached states under `.v5` |
| 27 | anOwnerCountsOnce | the statement | second half said of reached lines |
| 28 | anActOnHerKeysIsSigned | C8 | words kept |
| 29 | everyActOnTheFixedPathIsSigned | C7 | words kept |
| 30 | noRightReachesThePolicyOrAPersonsRecord | the statement | a lent hand is not a right (`carriesARight`) |

## Pairs (namespace `F4`, every guard passes in the judge's build)

Taken and refused histories under `Table.v5` for every statement but the
judge half of `anOwnerCountsOnce` (pure family guards only; a reached lane
with two voices of one owner was not built in this step's budget). Where a
refusal's reason was not pinned, the guard says `!= [.taken]`. Under `.v3`
two guards show run 3's fault: person 1's record of agent ⟨4, 9⟩ and a second
person's are taken there, refused under `.v5`.

## What the core still needs

Nothing new found in this step; no line added to `next-edition.md`.
Assumed, not checked in Lean: that each statement holds (no proofs here).

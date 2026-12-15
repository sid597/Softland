# Run 4, stage 1: the mend of the core, edition 3

Opus 5.5, 15 December 2026, 20:03 to about 20:35 IST. Edition 2 copies of `Core.lean`, `LawsDefs.lean` and `Edition3Pairs.lean` are in `proofs/.lake/scratch/mend/*.ed2.lean`; build logs `b1.txt` to `b11.txt`, `e3.txt` there.

**The judge.** `timeout 900 lake build Machine.Core Machine.LawsDefs Machine.Pairs Machine.Edition2Pairs Machine.LawsPairs`: "Build completed successfully (53 jobs)" (`b11.txt`). `lake env lean Machine/Edition3Pairs.lean`: exit 1, four guards red of 46, all 45 twins pass (`e3.txt`): k270Red (C22), k271bRed (C21), both left out by the map; k308Red and k309bRed, below. `Proofs/` was not built.

**The runner's two picks, as taken.** (1) `Id` is the map's structure `{act : ActId, index : Nat}`; both made-id checks sit behind `Table.madeIds`, off in `Table.v3`, on in `Table.v5 := { Table.v3 with madeIds := true }`; the id rows of `Edition3Pairs.lean` (k313, law60, law54, law54b, with their twins) run under `.v5`. (2) Older guards turned by a law of any pass are changed and named (40, below).

**A fork the runner should know (C1).** The map says the gate *checks* that the i-th start has the id `⟨a.id, i⟩`. Under a check, law54Red cannot pass: its history has two acts that both write item id 500 and asks that both are taken with distinct ids. Law 54's fifth-pass word is "derived". So under `madeIds` the gate *makes* the ids (`Table.idsOf`: each start gets `⟨a.id, i⟩` whatever number the act wrote). The act names its own items by those ids, the record keeps the act as received, and `.again` compares the made forms. The agent's id is *checked*, as law 60 says ("a record under an id not made from her is refused"). The lane check (`Line.answer`, a second lane in one line is refused `.code`) is on wherever `idsOnce` is, so it is on in `.v3`, as the map has it.

## Each cause (rule 1: closed or not, by id)

| Cause | Closed | Guards of edition 3 it turns | `_false` theorems its change is meant to turn (map) |
|---|---|---|---|
| C1 | yes (items and agents under `.v5`; lane in `.v3`) | k286, k313, law60, law54, law54b (k271Guard holds) | anIdIsMadeForItsLane, anAgentIsOnePersonsAgent (the latter under `.v5` only) |
| C2 | yes (`handOf`; lend of a hand under `lendMax`; `placed`; `hangsOnEarlier`) | k287, k293d, k311 | aChainOfLendsHasAMaximum, aWellMadeStateStaysWellMade |
| C3 | yes (`draftPairs`, `draftNamed`; no see; the base's lend of a maker right, checked below) | k294, k295, k307b, k309 | anActThatTakesTPassesInOneWay, bytesAndAVault…, aPermissionIsEndedByOneOfFour, passingARight…, aWriteNeedsTheRightToWrite, replacesNamesARow… |
| C4 | yes (holder test in `liveWith`; `viewOf` by named see) | k252, k291 | anActStandsOnlyOnRightsSheHolds, aVerdictReadsHerStanding… |
| C5 | yes (`namesHers`, on in every table) | k282, law59 | none |
| C6 | yes | k289, k293b | agentsRunsAndReactionsOnlyBorrow, systemOwnsNothing… |
| C7 | yes | (k276Guard holds) | everyActOnTheFixedPathIsSigned, anActComesThroughALiveSignInWay |
| C8 | yes (`firstKey`) | k290 | anActOnHerKeysIsSigned |
| C9 | yes (`Covers.meet`, `Right.meet`, folded `narrowedTo`, `seesPart`) | k265, k281, k307 | whoMaySee, aNarrowingKeepsTheId… |
| C10 | yes | k306 | storedCodeWritesOnlyWhereItsCauseSat |
| C11 | yes | k267 | aPermissionIsSeenByTheSameFour |
| C12 | yes (`actRoot` two jobs, `writerOf`; `State.hides` reads `it.root`) | k255, k268, k305 | aHoldIsMadeOnlyByUploading, nonInterference, nonInterferenceForNamesNotHidden |
| C13 | yes (`Kind.counted`) | k273 | oneCountAppliesToEveryParty, aTakenWriteIsWithinTheLimitInForce |
| C14 | yes (narrowing at level 0; `endLevel` floor) | k293a, k293c | aLimitAppliesOnlyToWritesAndGives, whatAClosedLaneTakes |
| C15 | yes (`Sent.acts`, `FixedAct.other`) | ne32 (k264Guard holds) | herAnswerStopsHerClock |
| C16 | yes (`Act.sent` drops the key; `Body.voiceFor`; `Digest.code` by a total `Content.code`) | k263, k296, k312 | aResendChangesNothing, aVoiceIsUsedUp… |
| C17 | yes (`State.wellMade`) | (k256Guard holds) | none |
| C18 | yes (in `Backed`) | k280 | none |
| C19 | yes (`Policy.sameFor`, per person) | k275 | none |
| C20 | yes (`Learn`, `Line.hersToLearnAt`, `Line.seenByParty`) | k277, k277b | none |
| C21, C22 | left out (map) | k271bRed, k270Red red | none |
| C23 | yes (`State.sound` asks `hangsOnEarlier`) | none | none |
| C24 | yes (`takesT` holds `keyLeave`) | none: k308Red stays red | none |

Closed: 22 of the 22 the map mends. Not one of the 39 `_false` theorems was run: they are in `Proofs/`, which the judge does not build. Two things the map asks are proofs the brief forbids: `Content.code` is one-to-one (C16), and "a history of `.v5` is one of `.v3`" (C1). Both go to stage 3.

**Left red.** k308Red: the guard asks that D's first-ever key takes T. Law 56 gives a first key by signing in (`firstKeyEver`, P15); the T is the owners' leave, which `takesT` now holds. Not closed, and not tried a second time: the change it asks reads the law against P15. k309bRed: row L1, which the map leaves. Both are in `next-edition.md`.

**Checked in Lean beyond the judge.** `proofs/.lake/scratch/map/MakerLend.lean`, run with `lake env lean`: the base now takes person 4's lend of her right to make lanes to agent 9 (`[taken, taken, taken]` for the body-less lend), and `policyOf.makers` holds `(641, person 4, 4)` and `(672, agent 9, 4)`.

## What the judge now reads that it did not

- `Id` (law 54): `{act : ActId, index : Nat}`, in place of `Nat`. Every `Item.id`, `Act.ends`, `Act.standsOn`, `src`, `replaces`. A number stands for `⟨.picked .system 0 n, 0⟩` (`Id.ofNat`, `OfNat`).
- `Party.agent` (law 60): holds an `AgentId {person, value}`. A number stands for `⟨0, n⟩`. `SignIns.agents` and `Policy.agents`: `List (AgentId × Nat)`.
- `Table.madeIds : Bool` (laws 54, 60, fifth pass). `Table.v5`.
- `State.sent`: each `Sent` gains `acts : List (FixedAct × Party)` (law 21). `FixedAct` gains `other`, and `FixedAct.all` holds it.
- `Item.payload`: `Body.voiceFor (d : Digest) (under : Option Id)`, a voice as content holds it (law 53).
- `Digest`: `code : List Nat` in place of `flat : String` (laws 29, 54).
- `Policy.makers`: also each standing lend of a right to make lanes to one's own agent, `(id, agent, person at its root)` (law 55).
- `Act`: no new field. Stage 6's act form: the act's own item ids are made, not chosen, under `.v5`, and an agent's id carries its person.

## Older guards changed, with the law that turned them (40)

- Law 59 (C4, C5: "not hers" is answered as "not there", `.live`, was `.backed`): `Pairs.lean` 184, 189, 239, 1196, 1209, 1314. `Edition2Pairs.lean` f017Twin. `LawsPairs/` B_Judging 34, 132; I_Beside 41; A_Record 23, 96, 217, 233; G_PartsReading 145; D_Owners 105.
- Laws 39 and 59 (a blind `:replaces`): `Pairs.lean` 972. G_PartsReading 73, 214, 340. U_NonInterference 160.
- Laws 43 and 60 (C12: an agent kept for nobody is counted to itself): `Pairs.lean` 664. B_Judging 66. H_Reactions 70, 73, 104, 118. G_PartsReading 322. U_NonInterference 189, 191, 192 (the map's). Laws 40 and 43 (K268): U_NonInterference 129.
- Law 43 with K218 (C13): H_Reactions 100. Law 45 (C10): H_Reactions 181 (the map's).
- Law 54, the lane (C1): B_Judging 166 (the map's). Laws 32 and 54 (C16): A_Record 243 (the map's). Law 53 (C16): T_NonEscalation 72.
- Law 22 with K259 (C2, K311): T_NonEscalation 165. Laws 25 and 28 (C11): E_Permissions 75. Laws 19 and 20 (C14, a `.page` level): `Pairs.lean` 607.

## Changes in `Laws/`, `LawsPairs/`, `Statements.lean` and `Pairs.lean` that the types forced (none to a hypothesis or a conclusion)

`Laws/`: the agent lists become `List (AgentId × Nat)`: U_NonInterference 78, 90, 108, 116, 124, 138; H_Reactions 28; G_PartsReading 78; C_StoredCode 131. F_Identity 161, 264 and 265, 277: an agent bound as `Nat` is bound as `AgentId`. `Statements.lean`: none.

`Pairs.lean`: `agent (n : AgentId)`. `own` takes an `Id` and reads its number. `react` slot, `make`'s ids `Id.ofNat (n+1)`/`(n+2)`, `bigRow`. Line 1095's `family.wins [101]` becomes `[1]`: the family is by person, per the map's scratch.

`LawsPairs/`: Fixtures `silent` (`os.personsOf a.ends`). J_Limits and H_Reactions `rowIn (Id.ofNat (500 + c))`. U `dBlind`, `dLender`. S_DualSilence `offVia`, and guards 76, 126 and 149, where seat 10n is person n. D_Owners `makeTimed`. F_Identity `agentIsHers`.

`Edition2Pairs.lean`: f005Four and lines 382 and 945 (`Id.ofNat`). `f014Says`, `f021Row` and `f122Fired`.

`Edition3Pairs.lean`: `agentIsHers (n : AgentId)`; k263Red `.hash` becomes `.code` (its proposed shape); k270Twin and `xKey` use `Id.ofNat`; the id rows run under `.v5`, agent 9 written `x9 := ⟨1, 9⟩` (made from person 1), with the helpers `base5` and `stateOf5`.

**Forced changes in number: 50.** Of these, 13 lines are in `Laws/`, 0 in `Statements.lean`, 7 in `Pairs.lean`, 16 in `LawsPairs/` (counting the 5-site and 2-site `rowIn` edits as one each) and 6 in `Edition2Pairs.lean`. The other 8 are in `Edition3Pairs.lean`: the helper, the shape, two `Id.ofNat` sites and four id rows.

## Choices of mine to check

`votersOf` gives persons, not ownership ids (`OwnerState.family` is by person, as in the map's scratch; `tBacked` and `bySilence` use `personsOf`). No coercion `Nat → Id` is in the core, so a statement that wrote `Nat` for an id fails to compile rather than quietly narrows; none did. C5's test and C14's floor are on in every table, `.page` too (that turned `Pairs.lean` 607). C7's `:system` must name a live way; no older guard turned on it. `Line.hersToLearnAt` reads the base at its newest point.

## What I would change next

1. Settle k308's reading of law 56, and row L1.
2. In stage 3: prove `Content.code` one-to-one and the `.v5`⇒`.v3` lemma. Restate for `.v5` the statements that say `s.take a` (`refusedChangesNothing` and its kin), since the state now takes `t.idsOf a`. Restate the statement helper `Laws.countedTo` (`Laws/B_Judging.lean:92`), which still counts an agent kept for nobody to the lend's root: B_Judging 66 shows it now disagrees with the core. Fold U's three local definitions back, as the map says.
3. C21, C22 and a lane's id made from its maker: `next-edition.md`.

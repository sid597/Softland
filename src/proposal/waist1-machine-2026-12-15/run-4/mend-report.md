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

## After the read

Opus 5.5, 15 December 2026, a fresh session on `R4/briefs/1-mend-after-read.md` and the runner's three answers. Logs in `proofs/.lake/scratch/mend/`: `after-read-0.txt` (the new guards on `e0e387c0`), `after-read-b3.txt` (the first try of B6c), `after-read-b4.txt` and `after-read-e4.txt` (the judge after the mend), `after-read-m1.txt` and `after-read-m2.txt` (the guard module and `lake build Machine`).

**The judge.** `timeout 900 lake build Machine.Core Machine.LawsDefs Machine.Pairs Machine.Edition2Pairs Machine.LawsPairs`: "Build completed successfully (53 jobs)" (`after-read-b4.txt`). `lake env lean Machine/Edition3Pairs.lean`: exit 0, no error (`after-read-e4.txt`): every guard and twin passes, the checks of the left-out section among them. Before the mend the same file failed on exactly the 18 new red guards and passed every new twin (`after-read-0.txt`; readNeon3Twin fell there only on a layout slip in its helper, fixed before the mend). No older guard or twin was changed.

**Taken.** Fable's B1, B2, B3 and neon's B1 to B15, all checked in Lean, but neon's B5 and fable's B4 (ledger row L1, not this stage's). Fable's B1 is neon's B1; fable's B2 is neon's B11. Each guard is in `Edition3Pairs.lean` under "After the read", keyed `read-<reader>-<n>`.

| Guard | Break | Law | Verdict | The change |
|---|---|---|---|---|
| read-fable-1 | fable B1 = neon B1 | 2, 54, 55 | mended | `Line.laneOf` reads the first act the line *took* under a picked id: a refused act changes nothing, so it sets no lane. |
| read-neon-10 | neon B10 | 54 | mended | `Line.answer` reads the record before the lane: an act refused for its lane, sent again, is answered `.again` and not judged again. |
| read-fable-2 | fable B2 = neon B11 | 32, 56 | mended | `firstKey` asks one start; `.ownKey`'s unsigned roads (a first key ever, a new first key on the leave) ask that the act starts one key. |
| read-fable-3 | fable B3 | 55, 60 | **left red** | Below. |
| read-neon-2a | neon B2a | 7 | mended | `baseStep` counts a point for a taken act that changed the policy (`policyOf` before and after), wherever it sits: a lend of a right to make lanes, and its end, on a part move the base point. |
| read-neon-2b | neon B2b, and B2a's placement | 57 | **left red** | Below. |
| read-neon-3 | neon B3a, B3b | 53, 29, under `.v5` | mended | `contentOf` names an id made from the act's own id by its index (`Start.inAct`, `Id.inAct`, `Body.inAct` for an owner state's seats, `ActId.inContent`). A voice lets the act through whoever sends it (law 53); an exact cover does not pin the act's id. Nothing changes under `.v3`, where no start's id is made from its act's. It also answers fable's point 3: an owner act refused under `.v5` and sent under a new id is the same content, and its voices still count. |
| read-neon-4 | neon B4a | 54, under `.v5` | mended | `Line.step` keeps `t.idsOf a` in the record, the act with the ids the state started; `backedByTheirOwners` reads them. Under `.v3` it is the act as sent. |
| none | neon B4b, fable's `V5V3.lean` | | **dropped** | The runner's answer 2: "an act `.v5` takes is one `.v3` takes" is false as worded, and `.v5` is not made a restriction of `.v3` to save it. `Table.v5`'s comment says so. Item 2 above ("prove … the `.v5`⇒`.v3` lemma") is void. |
| read-neon-6 (a) | neon B6a | 59 | mended | `namesHers`: an item of a slot that a start replaces (a row apart, which law 39 holds to see of the part) is one she may see; a hidden rule is answered `.live`. |
| read-neon-6 (b) | neon B6b | 59, 22 | mended | `seesItem`: a hand in the base's policy is seen by its holder and the base's owners, who may end it (law 22); law 28's four do not reach a hand. An outsider's end of D's hand is answered `.live`. |
| read-neon-6 (c) | neon B6c | 59 | **left red** | Below. |
| read-neon-7 | neon B7a, B7b | 26, 35, 45 | mended | `released` reads the release as its narrowings leave it, and asks `seesPart`. |
| read-neon-8 (a) | neon B8a | 21 | mended | `fixedActsOf` gives `other` only to an act of none of the kinds `stops` names. |
| read-neon-8 (b) | neon B8b | 21 | mended | `timedOut` with `stopsBySetting` also reads an answer of hers that the state holds after the challenge (`openChallengesBy`, edition 2's road): a begun state holds the acts before it as items, with no `sent`. In a reached state each such item came with its taken act. |
| none | neon B8c | 21 | **held wrong** | Law 21 lists "a voice of hers" apart from "a challenge, an owner act or a close that she sends": a voice of hers that her agent sends where `voiceLent` is on is still hers, and stops her clock. Edition 2 read it the same, by holder. For the arbiter. |
| read-neon-9 | neon B9 | 3 | mended | `Policy.sameFor` (`LawsDefs.lean`) also asks the same `agents` and the same agents' rows of `makers`, whole. The statement (`Laws/A_Record.lean:135`) gives it persons only, and none for an act on a part, so it cannot name the act's agent: it now asks of every agent what law 3 asks of the act's one. The narrow form needs the statement to pass the act. |
| read-neon-12 | neon B12a, B12b | 20, 26 | mended | `.narrowing` at level 1: under every limit (limits begin at 2) and refused in a closed lane, which law 20 lets take "the ending of a permission", and narrowing is not ending (law 26). `endLevel` of an id not there is 1, and so is the level of a content that starts and ends nothing. |
| read-neon-13 | neon B13 | 57 | mended | `placed`: a narrowing sits where the permission it narrows sits. |
| read-neon-14 | neon B14 | 55 | mended | `policyOf.makers` lists a body-less lend only when the root of its chain is a right to make lanes. The guard's state is put in by hand. |
| read-neon-15 | neon B15 | 52, 56 | mended | Held against `takesT` as the runner asked: `takesT` is the table's column, and `Table.v3` ends a `keyLeave` by T (`.winning`), so `takesT` now holds that end too. The guard's state is put in by hand. |
| K308 | runner's answer 1 | 56 with P15 | guard changed | `k308Red := takesT aBase3 (rLeave [])`, the owners' leave for a new first key; `k308Twin`: D's first key ever takes no T and is taken, A's further key takes none, B's key on the leave takes none. |

**Left red.** Each has its red guard in the last section of `Edition3Pairs.lean`, "Left out of edition 3", checked as `#guard !name`, and a line in `next-edition.md`.

- **read-fable-3** (laws 55, 60). The mend the law asks is in `mayMake`: for an agent, a seat's person is the one `pol.agents` keeps it for. That refuses `x305Make` on `x305Base`, a policy put in by hand that holds agent 1's maker row and no agent fact, and so turns k305Twin, k307bTwin and k309Twin, which this stage may not change. Dropping the row in `policyOf` instead would also end the agent's standing in a draft it made, which law 55 ends only "when the lend ends or the draft is taken over" (law 60: the fact "stands apart from anything she lends"). Tried once, by reading, and not built.
- **read-neon-2b** (law 57). `placed` admits a lend of a hand, or of a right to make lanes, on a part, since `.lent` sits `.part`, though what it lends sits in the base's policy or her record. The mend (such a lend sits where its source sits) turns k287Twin, whose history lends a hand of the policy at `.part 5`. Neon's B2a road, the revoked lend standing at the newest point, is closed by `baseStep` above.
- **read-neon-6c** (law 59). First try: `judge` answered `.live` to an act that names another's voice that does not agree to it. It turned three older guards, each an owner's T-act citing a voice for another act and expecting `R .backed`: `LawsPairs/T_NonEscalation.lean:36`, `G_PartsReading.lean:138`, `D_Owners.lean:88` (`after-read-b3.txt`). This stage may change only syntax in those files, so the check was taken out. `seesItem` reads the fixed path as seen by every party, so by the core's own reading of "hers" the word `.backed` shows nothing hidden; what is left is a row taken while it names a voice it does not count.
- **k270Red** (C22) and **k271bRed** (C21) name what the core does not have (`Code.turnMax`, `bytesDigest`), so neither can be a `def`: each is kept as its text and proposed shape, and checked with `#check_failure` as a term that does not elaborate. **k309bRed** (row L1): `#guard !k309bRed`.

**`Machine.lean`** imports `Machine.Edition3Pairs` (the runner's answer 3). `timeout 900 lake build Machine.Edition3Pairs`: "Build completed successfully (13 jobs)", the two `#check_failure` terms logged as info (`after-read-m1.txt`). `timeout 900 lake build Machine`: exit 1, on 14 modules of `Proofs/` and nothing else (`after-read-m2.txt`); the judge does not build `Proofs/`, and stage 3 proves again. Whether each of the 14 was already red on `e0e387c0` was not checked.

**Recorded (rule 3).** Fable: 3 checked breaks taken; 2 mended (B1, B2), 0 held wrong, 1 left (B3). Neon: 15 checked breaks, 14 taken (B5 is row L1). By break: 10 mended whole (B1, B3, B7, B9 to B15) and 4 in part: B2 (a mended, b left), B4 (a mended, b dropped), B6 (a and b mended, c left), B8 (a and b mended, c held wrong). By neon's guards, 23 taken: 19 mended, 2 left (B2b, B6c), 1 held wrong (B8c), 1 dropped (B4b). No new field of `State`, `Item`, `Policy` or `Act`. New definitions: `ActId.inContent`, `Id.inAct`, `Body.inAct`, `Start.inAct`. No forced change in `Laws/`, `LawsPairs/`, `Statements.lean` or `Pairs.lean`.

## Last round

The runner's message after `b4a4822d`: one more round for the three left red, under the opener's "a guard that a law now turns is changed and named". Logs in `proofs/.lake/scratch/mend/`: `last-b1.txt` to `last-b3.txt`, `last-e3.txt`.

- **read-fable-3, mended (laws 55, 60).** `mayMake`: an agent makes a lane only for a person `pol.agents` keeps it for ("the person whose agent made it" reads that fact). A base put in by hand with an agent's maker row and no agent fact gets the fact that a base which reached that row holds. This changes the fixture, not what any guard checks: `Pairs.lean` `bAgent` (`agents := [(9, 4)]`; its guards at 1548 and 1549 turned, `last-b1.txt`); `LawsPairs/E_Permissions.lean` `eDraftBase` (`[(1, 1)]`; 257 turned); `Edition2Pairs.lean` `f004Base` (`[(9, 1)]`; f004Twin turned) and `f021Base` (`[(9, 4)]`; f021Red turned) (`last-b2.txt`); `Edition3Pairs.lean` `x305Base` (`[(1, 1)]`, under k305, k307b, k309 and readFable1Red) and `x294Base` (`[(9, 4)]`). Those two were changed before the build, so whether their guards would have turned without it is not shown.
- **read-neon-2b, mended (laws 56, 57).** `placed`: a lend of a hand or of a right to make lanes (a `.lent` that carries no right on a part) sits only where what it lends sits. Law 56: the base's policy and a person's keys "are kinds of their own and not parts"; law 57: "each is judged at its own place". So k287Twin's lend of a hand at `.part 5` is a state the law forbids: its fixture `x287L` now sits at `.policy`, and k287Red checks the ceiling there and no longer the place. Neon's B2a history, a lend on `.part 5`, is now refused at once, so readNeon2aTwin's lend (`rB2Kept`) moved to her record.
- **read-neon-6c, mended (law 59).** `judge` answers `.live` to an act that names another's voice it does not count, one that does not agree to it ("the voices it counts"; "refused in the same words as one that names an item that is not there"). Three older guards turned by law 59 changed from `R .backed` to `R .live`, each named in place: `LawsPairs/T_NonEscalation.lean:37`, `G_PartsReading.lean:141`, `D_Owners.lean:88`. Each is an owner's T-act that cites a voice given for another act.
- The three red guards moved from "Left out of edition 3" back under "After the read" as `#guard name`. The left-out section holds k270Red, k271bRed (C22, C21) and k309bRed (row L1). A closing line is appended to `next-edition.md`.

**The judge.** `timeout 900 lake build Machine.Core Machine.LawsDefs Machine.Pairs Machine.Edition2Pairs Machine.LawsPairs Machine.Reached Machine.Edition3Pairs`: "Build completed successfully (57 jobs)" (`last-b3.txt`). `lake env lean Machine/Edition3Pairs.lean`: exit 0, no error (`last-e3.txt`).

**Recorded (rule 3), after the last round.** Fable: 3 taken, 3 mended. Neon: 14 taken; 12 mended whole (B1, B2, B3, B6, B7, B9 to B15), B4 in part (b dropped), B8 in part (c held wrong). By neon's guards: 21 mended, 1 held wrong (B8c), 1 dropped (B4b). Older guards changed: 3 (law 59). Fixtures changed: `bAgent`, `eDraftBase`, `f004Base`, `f021Base`, `x305Base`, `x294Base` (laws 55, 60), `x287L` (laws 56, 57). No new field.

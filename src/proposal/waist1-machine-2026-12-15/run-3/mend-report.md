# Stage 1c: the mend of the core, edition 2

The judge, from `proofs/`: `lake build Machine.Core Machine.LawsDefs Machine.Pairs Machine.LawsPairs` is clean (39 jobs), and so is `lake build Machine.Laws`. `lake env lean Machine/Edition2Pairs.lean`: every guard and twin passes except **`f020Red`** and **`f025Red`**, both named below. Base: guards at `07c76958`.

## What changed in the core, law by law (and the guard each turns)

- **54** `ActId.picked` takes the lane (`picked sender lane value`): `f122Red`.
- **45** a cause in another lane is refused, release or not (`caused`, `none => false`): `f001Red`.
- **21, 26** a challenge reaches only the ownership she holds now: only what came after the start of her present ownership counts (`timedOut`, flag `challengesOwnership`). The payload still names a person: `f002Red`.
- **53** a dead voice is kept: the gate asks only that `under` names an owner state; `tBacked` counts it only under its state where the lane says so: `f003Red`.
- **43, 44, 60** an item keeps `root`, the root its act was counted to, written by the gate; `countFor` counts by it; `actRoot` reads `agents` (law 60) for an agent, falling back to today's reading: `f005Red`, `f011Red`, `f027Red`.
- **23, 25** `:system` holds no given, lent or hand, and writes no row; a hand goes to a person only: `f006Red`, `f008Red`, `f012Red`.
- **19** limits reach only acts placed in a part: `f007Red`, `f013Red`.
- **26** `Item.giver`, `givenFrom`, `lentFrom`, written by the gate for a permission (given, lent, release, hand): `f009Red`.
- **59** a row in `standsOn` is refused as a missing id (`liveWith`); a giver (`giverById`) and a lender above (`lenderAbove`) must name the id they end from: `f010Red`, `f017Red`.
- **24, 60** `Kind.agentOf` (her record; started and ended only by her: `Starter.ownRecord`, `Ender.recordOwner`) and `SignIns.agents`, read from the base. A lend to an agent needs the right to give unless the base says the agent is the lender's; to a stored reaction it needs it too: `f014Red`, `f014RedOwn`, `f014RedSet`.
- **22, 24, 25** a hand is lent as a piece (`lent` with `.piece k`, hanging on the hand) only to one's own agent; the borrowed hand backs the piece. A lend now sits where what it is lent from sits (`placed`): `f008RedBorrow`.
- **32** an act on a person's keys (in her record, starting or ending a key) is signed by a key of the sender's, if the sender holds a live key (her first key apart): `f018Red`.
- **52** `tInCode`: an owner state and a hand take W, a piece of the policy W or its hand, the end of another's key W, the end of a lane W, whatever the table's row: `f019Red`.
- **7** `pointsOnChange`: the base makes a point only for a taken act placed in the policy or a person's record: `f023Red`.
- **17, 21, 53** `OwnerState` holds `counting`, `voiceDiesWithState`, `voiceTakenBack`, `voiceLent`, `stops : List FixedAct` (default all six). `answers` reads `stops` (flag `stopsBySetting`): a challenge and an owner act of hers now stop her clock. Under it a challenge's and an owner state's holder must be its sender. A voice may be sent by one who stands on a lend of her ownership where `voiceLent`: `f024Red`.
- **26, 28** `Kind.narrowing`: names a permission by `src`, sent by one who may end it (`Starter.mayEnd`); `rightNow` reads the latest narrowing and caps a lend up its chain: `f026Red`.
- **56** `Kind.keyLeave`, started by W in her record; `ownKey` lets one new first key through on a live leave not yet used by a later key: `f029Red`.
- **20** `closedTakesTimerOn`: in a closed lane an owner act that only switches the timer on, and its voices, are at level 0: `f030Red`.
- **35, 36, 40** `hiddenIsMissing`: an id she ends that she may not see (`seesItem`) is refused `live`, as one that does not exist: `f110Red`.
- **36, 42** only a stored reaction's cause is held against the record (`Line.answer`): `f111Red`.
- **3, 55** `Policy.makers : List (Id × Party × Nat)`; in a draft (the lane's first owner state held by the agent that made it) the agent stands on its lend's id in the base (`draftStanding`, read by `liveWith` and `Backed` as `outside`): `f021Red`.

Every new flag is off in `Table.page` and on in `Table.v3`.

## Guards of the older files that changed, and the law that turned them

- `Pairs.lean`: agent 9 ending 301, 314 (twice) now `R .live` (laws 28, 36); D's ends of 303, 314, 306 name what she ends from, plus one new pair that naming nothing is refused (law 59); the lends from 304 to agents 9 and 10 are refused (laws 24, 60); `endWay`'s points `[[7, 8], [7]]` and `recN` of 3 points with stamps 2, 1, 0 (law 7); `hOwnChallenge` on `.v3` ends refused (law 21); `fromAfar` refused twice (law 45); `revokeB [681, 683]` signed with key 11, and `dropKeyS` (signed with 12) in `rec1`, `hDrop`'s guards, `base3 [dropKey]` (now `dropKeyS`, plus `base3 [dropKey] == [R .backed]`), `noKeyAfterTheLastIsRevoked`, `firstAgain` and the second-key pair (law 32). `Pairs.lean:1603` turned as the writer said.
- `LawsPairs/B_Judging`: points 4 → 2, `atBasePoint 4` → 2 (law 7). `F_Identity`: `dropKeyS`, points 3 → 2, ways `[true, false]` (laws 7, 32). `A_Record`: `lateHere` stamped base 1 (was 3), ways `[[7, 8], [7]]` (law 7).
- `H_Reactions`: both "break" guards mended: D's rows on a lend counted to her (`[…, R .limit, R .limit, T]`, `countedTo` 2); the agent on two lenders counted to the first (laws 43, 44).
- `E_Permissions`: D's ends name 301; agent 9's and D's after `endG` are `R .live` (laws 59, 28, 36). `U_NonInterference`: the probe on a row `R .live` (law 59); `probeCause` `R .backed` (laws 36, 42).
- `D_Owners`: the cap-0 voice "break" now `[T, T]` (law 19); `lendSys`/`sysRow` "break" now `[R .backed, R .live]`, holder none (law 23).

## Forced changes (syntax, meaning kept)

- `OwnerState ⟨s, T, timer, sig⟩` literals became `{ seats := …, T := …, timer := …, signatures := … }` (an anonymous constructor needs every field): `Core` (3), `Pairs` (15), `Edition2Pairs` (11), `LawsPairs/D_Owners` (11), `Fixtures` (1), `Laws/D_Owners` (1).
- `.picked .system 1` → `.picked .system 0 1` (`Edition2Pairs` ×2, `LawsPairs/D_Owners`); `Pairs.own` picks lane 0; `Laws/B_Judging`: `∃ n, a.id = .picked … n` → `∃ l n, …`.
- `makers` triples: `Statements.lean:991` and `Laws/D_Owners` (×2) read `makers.map (·.2)`; `LawsDefs.lean:243` reads `m.2.2`; literals in `Pairs` (3), `A_Record`, `Edition2Pairs` (`f004Base`) take id 0, and `recN`'s guard id 641.

## Left red

- **`f020Red`** (laws 17, 21). Her challenge and her owner act now stop her clock (checked in `.lake/scratch/f020probe.lean`). The take-back of her voice and a close she sends leave nothing of hers in the three components, and `timedOut` reads only `started`. That is structural: the clock has to read her taken acts on the fixed path, which only the line's record holds. Not patched with a fake mark item. It goes to another session, with `FixedAct.takeBack`/`close` already in `stops`.
- **`f025Red`** (laws 26, 29). `Right.covers` with `Covers.act (c : Content)` is cyclic: `Content` holds `StartOf Body`, `Body` holds `Right`. It needs one mutual inductive block, or covers holding an act's id or digest in place of its content. I did not try it.

## What I would change next (not done)

- `timedOut` and `answers` reading the record (closes F020). Also: an owner act's item is held by its sender only by the new check, which is thin.
- F002 by position in `started` stands in for "a challenge names an ownership". The payload should name the ownership id.
- F009: what a lend keeps as `givenFrom` (none here) is open. `giver` duplicates the act's sender: decide whether `src`/`hangs` retire for `givenFrom`/`lentFrom`.
- F018: the signature is asked for acts that start or end a key in a person's record, not for every act in it (vault, `agentOf`, `keyLeave`); "her first key apart" is read as "the sender holds no live key" from `started`, while `signed` reads the base at the judging point.
- F014: whether lending to a stored reaction needs the right to give (now it does); one person per agent in `agents` is not enforced.
- `seesItem` (F110) is this session's reading of who may see an item, and is only consulted for ends.
- F021: a draft is recognised by its first owner state's holder; "taken over" is not modelled. `outside` ids share the number space with the lane's ids.
- `Table.voiceDiesWithState` is now ANDed with the lane's value, and `anyFixedActAnswers` is unread under `stopsBySetting`: retire both. `releasedHere` is unused.
- Six new flags in `Table`: whether to fold them into one table value per pass.

## The two items (stage 1d)

The judge, from `proofs/`: `lake build Machine.Core Machine.LawsDefs Machine.Pairs Machine.LawsPairs Machine.Laws` is clean (67 jobs), and `lake env lean Machine/Edition2Pairs.lean` prints nothing: `f020Red` and `f025Red` pass, with their twins, and no guard or twin that passed before fails. `Edition2Pairs.lean` is not changed at all. Base: the mend at `12b9a773`. Nothing is left red.

### `f020Red` (laws 17, 21): any taken act of hers stops her clock

- **What the core does now.** `State` has a fourth fold of the taken acts, `sent : List Sent`: for each taken act on the fixed path, who sent it, what it ended, and how many items the line had started before it (`State.take` writes it). `timedOut` reads it (`stoppedBySent`, under `stopsBySetting`): a challenge against her does not count when an act of hers, taken after it, ended a voice of hers (the taking back) or the lane (a close she sends), where the owner state's `stops` holds that kind. Her "I am here", voice, challenge and owner act stop it as before, by their items.
- **Turned from the mender's view.** The mender said the clock should read the line's record. It reads a fold in the state instead. Ground: the three functions read folds of the taken acts and never the record (§3), `judge` takes a `State`, and the laws are said of `judge` on any state. `sent` is the part of the record the clock needs (taken, on the fixed path), kept the way the other three components are. It is not a mark item: nothing is added to `started`.
- **Drawn at read.** `sent` keeps no kind of act. Whether an entry is a taking back or a close is drawn when the clock reads, from what the act ended, so the setting `stops` can change without the fold changing.
- **Not a default argument.** `sent` is a required argument beside `started` in `timedOut`, `bySilence`, `tBacked`, `endBacked`, `startBacked`, `Backed` and `restsOnSilence`. With a default of none, a statement of the form "`Backed` holds, so the act is taken" would have gone on compiling and become false (a removal by silence of an owner who took a voice back).
- **Tried to break it** (`proofs/.lake/scratch/twoitems-full.lean`): her taking back before the challenge does not stop the clock; A's taking back of A's voice and a close that A sends do not stop B's clock.
- **Left as it is, for the next edition.** (1) The four item kinds still stop the clock through `answers` and the holder-is-sender check the mender called thin; all six could be read from `sent` and that check retired. (2) A voice sent on a lend of her ownership (`voiceLent`) and taken back by the agent does not stop her clock: the sender is not her. No law says. (3) `sent` is written under every table and read only under `stopsBySetting`; no new flag. (4) `viewOf` shows nothing of `sent`; I did not check the other readers.

### `f025Red` (laws 26, 29): a permission that covers one exact act

- **The choice: the digest, not the id, not the whole content.** Law 29 says "one exact act". An id alone does not make it exact: the holder picks what she sends under it. The whole content is what made the types loop, and it is more than the law asks. Law 54 already has the line keep a digest beside the id. So `Covers` is `part n` or `exact part digest`, and `Right.covers : Covers`. The combined type definition was not tried.
- **What the digest is of.** The act's content as a voice agrees to it (`contentOf`: place, starts, ends), which is what the guard hands over. Not the act's id and not its sender: the law leaves open whether the id is covered too, and this pins less. It is used once only because ids are once (law 54).
- **The guard's text is unchanged.** `Covers.act (c : Content)` builds the cover from a content, so `covers := .act (contentOf f025Exact)` compiles as written. The "proposed shape" comment above it in `Edition2Pairs.lean` still says `act (c : Content)`; it was not mine to change.
- **The gate.** `writeOk` asks `Right.reaches`: a part cover reaches every act of its part, an exact cover only the act whose content has its digest. `Right.within` also asks `Covers.within`: an exact act is within its part and within itself, a part is not within an exact act. No flag: every right before this was a part cover, and those behave as before.
- **Tried to break it** (same scratch file): the same row under another item id, the exact act from another sender, and a lend of the whole part from the exact-act permission are each refused; the exact act sent twice is answered, not judged again.
- **This session's choices, open.** (1) `Digest` is the content written out flat (its `Repr` text): the model has no hash. It refers to none of the core's types, which is what breaks the loop, but equal digests cannot be proved to mean equal contents: a theorem can say "taken on an exact cover, so the digests are equal", no more. The next edition should give the digest a type the store's law names. (2) The cover carries the part beside the digest so that `Right.part` stays total (`rightOn`, the statements and `Pairs` read it); a cover whose part is not the act's place reaches nothing. (3) `see` on an exact cover still reads the whole part: the law does not say what see means for one act. (4) A narrowing keeps the cover; narrowing a part down to one exact act is not modelled.

### Forced changes (syntax, meaning kept)

- `Backed a S.started S.ended …` → `Backed a S.started S.sent S.ended …`: `Statements.lean` (1), `Laws/D_Owners` (2), `Pairs` (3), `LawsPairs/D_Owners` (2).
- `timedOut t E.started …` → `timedOut t E.started E.sent …`: `Laws/T_NonEscalation` (2), `Laws/D_Owners` (3), `LawsPairs/D_Owners` (1), `LawsPairs/Fixtures` (`bIsOut`, which is how `f020`'s guards read the clock).
- `removesBySilence` (`LawsDefs`) and `silent` (`LawsPairs/Fixtures`) take `sent` beside `started`, and so do their callers: `LawsDefs` (2), `Laws/D_Owners` (3), `LawsPairs/Fixtures` (2).
- `restsOnSilence … s.started s.sent …`: `Statements.lean` (1), `LawsPairs/D_Owners` (1).
- `Right.part` is now a function of `covers`, not a field; `⟨5, true, true, false⟩` and `⟨p, …⟩` still read as part covers (a numeral and a `Nat` coerce to `Covers`). No file outside the core changed for it.
- Not in the judge and not touched: `Machine/Proofs/`, which reads `timedOut` and `Backed` with the old arguments.

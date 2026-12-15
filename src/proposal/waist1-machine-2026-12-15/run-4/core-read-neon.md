# Core read before the freeze (run 4, stage 1 — neon)

Read commit `e0e387c0` (`git diff d7a609cc -- proofs/Machine/Core.lean proofs/Machine/LawsDefs.lean`) against `proofs/LAWS.md` (fifth pass), `proofs/PASS-3.md`, `run-4/cause-map.md`, `proofs/Machine/Edition3Pairs.lean`, `proofs/MACHINE.md`, and (after forming our own view) `run-4/mend-report.md`.

## Summary

- **Changes read:** 25 changes covering every hunk of `git diff d7a609cc -- proofs/Machine/Core.lean proofs/Machine/LawsDefs.lean` (all 22 mended causes `C1`–`C20`, `C23`, `C24`, with `C1` split into its four mechanisms `C1a`–`C1d`).
- **Breaks found:** **15 breaks** (expressed as **25 failing `#guard`s**): **15 checked in Lean** (`proofs/.lake/scratch/neon-read/BreakGuards.lean`, plus `CheckBreaks.lean` and `VerifyDetails.lean` for exact verdicts), **0 worked by hand only**. (Separately noted: 3 minor non-breaking seams — `OwnerState.family` on `!wellMade`/`Table.page` states [checked in Lean], `refuser`'s `a.starts.length` [explicitly left by the cause map], and `Line.seenByParty` showing reaction refusals to the lender [same as `Line.seenBy`]; plus `Content.code` injectivity [worked by hand].)
- **Runner's two questions (settled below):**
  1. **`k308Red` (Law 56 & `PASS-3.md` P15):** **The mender is right; `k308Red` is wrong.** Law 56 and P15 option C (Q14) give a person's first key ever by signing in (no T; `judge .v3` takes `xKey 4 690` with no voices), and require T only for the owners' leave (`keyLeave`) to add a *new* first key after she has lost every key. (Minor `LawsDefs` asymmetry: `takesT` omits *ending* a `keyLeave`, which `Table.v3` puts at `.winning`, **B15**.)
  2. **`Table.madeIds` making vs checking item ids (Laws 54 & 59):** **In principle, deriving item ids from `(a.id, i)` matches Law 54 (R2: "derived") and closes Law 59's item-id collision probe.** **In `e0e387c0`, however, the wiring has four Lean-checked breaks:** `contentOf (t.idsOf a)` bakes `a.id` (sender + nonce) into `Content`, breaking Law 53 (*"whoever sends that act"*) and Law 29 exact-act cover (**B3a, B3b**); `Line.step` stores raw `a` in `Line.record`, disagreeing with `State.started` and breaking `backedByTheirOwners` (**B4a**); and because `Table.idsOf` rewrites `st.id` before `liveWith`, `Table.v5` takes acts `Table.v3` refuses, falsifying the stage-3 `.v5 ⇒ .v3` carrying lemma claimed in `Core.lean:2672-2674` and `mend-report.md:39,86` (**B4b**).

### Causes of the cause map left standing or broken by the mend (worst first)

1. **C1** (`Line.laneOf`, `Line.answer`, `Table.idsOf`, `Line.step`): a single refused outsider act hijacks `Line.laneOf` and permanently bricks the lane (**B1**); `Table.idsOf` + `contentOf` breaks Law 53 *"whoever sends that act"* and Law 29 exact-act cover (**B3**); `Line.record` disagrees with `State.started` and `.v5 ⇒ .v3` is false (**B4**); wrong-lane resends are judged again instead of `.again` (**B10**).
2. **C3** (`placed`, `policyOf.makers`): a `.maker` lend in `.part 5` is taken and revoking it at `.part 5` never advances `BaseRecord`, so the agent still makes draft lanes and writes in them on an ended lend at the base's newest point (**B2a**); `policyOf.makers` counts an ownership lend as a right to make lanes (**B14**).
3. **C2** (`placed`): a `.hand` in `.policy` can be lent at `.part 5` and is still usable at `.policy` (**B2b**; `Edition3Pairs.lean`'s `k287Twin` itself lends a `.cap` hand at `.part 5`).
4. **C4** (`namesHers`, `hiddenIsMissing`, `liveWith`): `namesHers` and `hiddenIsMissing` call `seesItem`, reading unnamed see rights (`maySee`) and unnamed ownerships from `State.started` and flipping verdicts (**B5a, B5b**); `liveWith` lets a plain row stand on another's `.voice` and be taken (**B6c**).
5. **C5** (`namesHers`, `seesItem`, `liveWith`): blind probing still distinguishes `.refused .backed` from `.refused .live` on hidden reading `.rule`/`.limit`/`.setting` slots via `replaces` (**B6a**), on another's `.hand` in `.policy` via `ends`/`src` (**B6b**), and on another's `.voice` via `standsOn` (**B6c**).
6. **C15** (`fixedActsOf`, `timedOut`): `fixedActsOf` unconditionally appends `(.other, a.sender.who)`, defeating any `stops` exclusion when `.other ∈ stops` (**B8a**); `timedOut` dropped `openChallengesBy` under `stopsBySetting`, reopening already-answered challenges in `wellBegun` states with `sent = []` (**B8b**); `fixedActsOf` tags `.voice` with `st.holder`, so an agent's lent voice stops its owner's clock (**B8c**).
7. **C10** (`released`): ignores narrowing of the `.release` itself (`narrowedTo` not called) and ignores `seesPart` on the release's own right (**B7a, B7b**).
8. **C19** (`Policy.sameFor`): special-cased to `ps : List Nat` to pass `k275Red`; vacuously true for every agent-sent act (`Act.persons a = []`) even when differing `agents` or `makers` flip the verdict (**B9**).
9. **C8** (`firstKey`, `.ownKey`): accepts multiple keys in one unsigned act, bypassing Law 56's signature requirement for further keys and one-use `keyLeave` (**B11**).
10. **C14** (`.narrowing` level `0`, `endLevel`): putting `.narrowing` at level `0` opens narrowing in a closed lane when level `1` already exempts it from limits (**B12a**); `endLevel` returns `0` for missing ids and `maxOf [] = 0`, so a closed lane takes voices for ending missing ids or empty acts (**B12b**).
11. **C9** (`.narrowing` placement): an act placed on `.part 6` narrows a right on `.part 5` and strips `maySee` on `.part 5` (**B13**).
12. **C24** (`takesT`): right on Law 56/P15 (`k308Red`), but `takesT`'s `a.ends` branch omits `it.kind == .keyLeave` though `Table.v3` sets `endedBy := [.winning]` (**B15**).
13. *(Left out by `cause-map.md` §3, not mended: **C21** bytes against digest, **C22** ceiling on one turn, and lane id made from maker.)*

---

## Settling the runner's two questions

### Question (1): `k308Red` vs Law 56 and `PASS-3.md` P15

**Verdict: The mender's reading is right; `k308Red` in `Edition3Pairs.lean` is wrong. (Checked in Lean.)**

- **Law 56** (`proofs/LAWS.md:357-362`):
  > "Until stored rules run, the code's default is: **her first key by signing in**, and any further key signed by a key she already has. A person who holds no key may add a **new first key** once the base's owners allow it, by T; a key she set aside in advance needs nobody. *(Q14)*"
- **`PASS-3.md` P15** (`proofs/PASS-3.md:288-315`, option C recommended and adopted by Q14):
  > "B. 'First' means first ever. ... C. As B, and by T the base's owners can open the way again for one person, who then adds a key by signing in. Cost: one more kind of act for the base's owners."
- **What `k308Red` tests** (`proofs/Machine/Edition3Pairs.lean:774-776`):
  `takesT aBase3 (xKey 4 690)`, where `xKey 4 690` starts `kind := .key` for person 4 (D) in `aBase3`.
- **Checked in Lean (`CheckBreaks.lean`):**
  - `aBase3` holds `0` keys for person 4 (`Q1_D_keys_in_aBase3 = 0`): `xKey 4 690` is D's **first key ever**, not a new first key after losing every key, and not the owners' leave.
  - `judge .v3 [policyOf aBase3] aBase3 (xKey 4 690) = Machine.Verdict.taken` — D's first key IS taken without any voices or T! Making `takesT aBase3 (xKey 4 690)` return `true` would contradict Law 56 and falsify `anActThatTakesTPassesInOneWay` (`takesT → backedByTheirOwners`).
  - Starting `kind := .keyLeave` has `takesT aBase3 (b12KeyLeave []) = true` (which C24 added). `k308Red` should test starting a `.keyLeave`, not `xKey 4 690`.
  - *(Note: **B15** below — `Table.v3` also sets `endedBy := [.winning]` on `.keyLeave`, and `judge .v3` refuses an unvoiced end of `.keyLeave`, while `takesT`'s `a.ends` branch omits `it.kind == .keyLeave`.)*

### Question (2): `Table.madeIds` making item ids vs checking sent ones (Laws 54 and 59)

**Verdict: Deriving item ids in the gate fits Laws 54 and 59 in principle, but `Table.idsOf` as implemented in `e0e387c0` breaks Laws 53, 29, 54 (`Line.record` / `backedByTheirOwners`), and the `.v5 ⇒ .v3` carrying lemma. (Checked in Lean.)**

- **Law 54** (`LAWS.md:112-128`, R2 at `:860`):
  > "Each item that an act starts (a permission, a hold, a voice and the like) has an id of its own: one 16-byte hash of the act's id and the item's index in the act, never the two written side by side. It is opaque as the act's id is, and the same act sent again gives the same ids."
  Sid's R2: *"Every started item's ID ... is **derived** as an opaque 16-byte hash of (act-id, index) — NOT a raw [act-id, index] pair — closing hidden-item probing leaks and keeping retries deterministic."*
- **Law 59** (`LAWS.md:132-141`):
  > "An act names the ids of what it stands on ... An act that names an item that is not hers is refused in the same words as one that names an item that is not there, so a refusal never says that another's item exists."
- **Why *making* fits Laws 54 & 59 conceptually:** Unlike an act id (Law 54: *"The gate checks the sender's half"*) and an agent id (Law 60: *"the gate checks the id against the person"*), a started item's id has no sender pick — once `(a.id, index)` is fixed, the id is determined. Ignoring any legacy `Start.id` on input and deriving `⟨a.id, i⟩` inside the gate matches R2 ("derived"), lets `law54Red` pass (both `aRow` and `x54B` take distinct ids even though both input structs carry `id := 500`), and closes Law 59's item-id collision probe (a sender cannot collide with another's hidden started item id).
- **Four concrete breaks in `e0e387c0`'s `Table.idsOf` implementation (all checked in Lean):**
  1. **Breaks Law 53 (*"whoever sends that act"*) under `Table.v5` (B3a):** `judge` runs `a := t.idsOf a₀` before `tBacked`, and `contentOf` includes `st.id` via `bodyAll`. Thus `contentOf (Table.v5.idsOf a)` embeds `a.id` (`sender`, `lane`, `value`). For any T-act that starts an item (`.hand`, `.globalRule`, `.cap`, `.keyLeave`, `.ownerState`), voices are locked to one sender and one nonce: after owners 1 and 2 voice for `Table.v5.idsOf (b3HandBy1 [])`, owner 1 succeeds (`[T, T, T]`) while owner 2 sending the exact same hand act is refused (`[T, T, R .backed]`) — whereas `Table.v3` takes both! *(Note: checking `st.id == ⟨a.id, i⟩` would hit the same Law 53 bug unless `contentOf` strips `st.id` — e.g. replacing `st.id` with the start's index — when hashing content!)*
  2. **Breaks Law 29 (`Covers.exact`) under `Table.v5` (B3b):** `Right.reaches` checks `(contentOf a).digest == d` on `a := t.idsOf a₀`, silently pinning the recipient's random `ActId` nonce (`501` taken, `999` refused `.backed`; `Table.v3` takes both, per `Core.lean:157`: *"Whether the act's id is covered too is not said: here it is not"*).
  3. **`Line.record` disagrees with `State.started` under `Table.v5` (B4a):** `Line.step` (`Core.lean:2354-2355`) applies `t.idsOf a` to `l.state.take`, but appends raw `a` (carrying e.g. `st.id = 811`) to `l.record`. So `backedByTheirOwners` (`LawsDefs.lean:193`: `∃ st ∈ j.act.starts, st.kind = .voice ∧ st.id = v.id`) evaluates to `false` on a taken `.v5` voice.
  4. **Falsifies the `.v5 ⇒ .v3` carrying lemma (B4b):** `Core.lean:2672-2674` and `mend-report.md:39,86` assert *"An act [`.v5`] takes is one `Table.v3` takes, as the field only refuses or names"* and send *"a history of `.v5` is one of `.v3`"* to stage 3 to prove. That statement is **false**: `Table.idsOf` rewrites duplicate or colliding `st.id`s before `liveWith`, so `judge .v5 b0 lane3 b4TwoSameId = .taken` while `judge .v3 b0 lane3 b4TwoSameId = .refused .live` (and likewise `x54B` on `stateOf [aRow]`). A stage-3 carrying lemma would have to rewrite every act via `Table.v5.idsOf` first (and store `t.idsOf a` in `Line.record`), OR `Table.madeIds` would have to *check* rather than overwrite (which in turn would require updating `law54Red`).

---

## Every change in the diff (one row per change)

| # | Change / Cause | Locations | Status | Law's words & finding |
|---|---|---|---|---|
| 1 | **C1a**: `Id` struct `{act, index}`, `itemId`, `Id.ofNat`, generic `distinct`, `OwnerState.family`/`personsOf`/`votersOf`/`tBacked`/`bySilence`/`removesBySilence` | `Core.lean:57,237-250,364-370,1018-1020,1379-1391,1419-1458`; `LawsDefs.lean:164` | **Holds** *(seam on `!wellMade`/`Table.page`)* | Law 18: *"Owners are counted by person, and a person holds one ownership in a lane at a time."* Holds on `wellMade` states under `.v3`/`.v5`. Seam (checked in Lean): on `Table.page` (`perPerson = false`) or a non-`wellMade` state with two seats for one person, `OwnerState.family` counts both seats' weights when only one seat gave a voice (`DupSeat_family_wins_with_one_seat_voice = true`). |
| 2 | **C1b**: `AgentId`, `OfNat AgentId`, `Party.agent`, `SignIns.agents`, `payloadOk (.agentOf)` | `Core.lean:98-116,1125,1632-1635` | **Holds** *(under `.v5`)* | Law 60: *"the gate checks the id against the person who records the fact, and a record under an id not made from her is refused."* Holds under `Table.v5` (`madeIds = true`); intentionally off in `Table.v3` per cause map §4. Minor note: `OfNat AgentId n = ⟨0, n⟩` collides with `.person 0` if person 0 exists, and one person can record the same agent twice (duplicate entries in `Policy.agents`, still one person). |
| 3 | **C1c**: `ActId.lane?`, `Line.laneOf`, `Line.answer` lane check | `Core.lean:230-232,2301-2302,2333-2335` | **BROKEN — road opened, off Laws 2, 21, 54** | Law 2: *"A refused act changes nothing."* Law 21: *"an 'I am here', which nothing can refuse while she is an owner."* Law 54: *"one hash of the sender, the lane and the value she picks ... the same act arriving again under it is answered and not judged again."* **B1**: a refused act by an outsider with `lane := 77` sets `Line.laneOf = some 77`, permanently refusing every rightful act (including an owner's `"I am here"` and a lane's making act) as `.refused .code`. **B10**: a wrong-lane resend (`x286r7` twice) hits the lane check before `l.held`, so it is judged `.refused .code` again and appended to `l.record` again instead of `.again (R .code)`. (Checked in Lean.) |
| 4 | **C1d**: `madeStarts`, `Table.madeIds`, `Table.idsOf`, `Table.v5`, `judge`/`step`/`Line.answer`/`Line.step`/`World.step` | `Core.lean:522-524,784,800-801,2215,2272,2338,2354-2355,2514,2675` | **BROKEN — off Laws 53, 29, 54; `LawsDefs` break; false lemma** | Law 53: *"A voice is used up by the one act it lets through, whoever sends that act."* Law 54: *"Each item that an act starts ... has an id of its own: one 16-byte hash of the act's id and the item's index in the act."* **B3a/B3b**: `contentOf (t.idsOf a)` embeds `a.id` (sender + nonce), tying `.v5` voices to one sender and pinning nonces in `Covers.exact`. **B4a**: `Line.step` stores raw `a` in `Line.record`, disagreeing with `State.started` and breaking `backedByTheirOwners` (`LawsDefs.lean:193`). **B4b**: `.v5` takes acts `.v3` refuses, falsifying the `.v5 ⇒ .v3` lemma (`Core.lean:2672`). (Checked in Lean.) |
| 5 | **C2**: `handOf`, `placed` lend/release escape, `hangsOnEarlier` (`.hand`), `endBacked (.handed)`, `startBacked` (`.lend .piece`, `.winningOrHanded`), `standsOnHandOf` | `Core.lean:1033-1035,1273-1275,1562-1567,1694,1732-1740,1778,1801`; `LawsDefs.lean:126` | **BROKEN — road opened, off Laws 56, 57** | Law 56: *"The base's policy (law 9) and each person's keys are kinds of their own and not parts."* Law 57: *"An act has one place ... in the base also the base's policy or one person's keys. Each is judged at its own place."* **B2b**: because `(t.entry .lent).sits = .part`, `placed` unconditionally admits `.part n` for `.lent` regardless of payload, so a `.hand` in `.policy` can be lent at `.part 5` (subject to limits/caps) and agent 9 still uses that `.part 5` lent hand at `.policy` (`k287Twin` itself uses `.part 5`). `handOf`, `lendMax`, `hangsOnEarlier`, `endBacked`, `standsOnHandOf` hold. (Checked in Lean.) |
| 6 | **C3**: `draftPairs`, `draftStanding`, `draftNamed`, `liveWith` outside test, `startBacked` (`writeOk`, `seeOk`, `.lend .none`), `payloadOk` (`.lent .none`), `hangsOnEarlier` (`.maker`), `policyOf.makers` | `Core.lean:1036,1087,1608,1698-1699,1723-1725,1781-1783,2194-2207,2399-2403` | **BROKEN — road opened, off Laws 7, 25, 55, 56, 57** | Law 7: *"A base point counts the base's taken acts that changed its policy or a person's record."* Law 55: *"that standing ends when the lend ends."* Law 25: *"falls when a lender ends."* **B2a**: `placed` lets person 4 lend her `.maker` (at `.person 4`) to agent 9 at `.part 5`; revoking that lend at `.part 5` does not satisfy `baseStep`'s `.policy \| .person _` check, so `BaseRecord` never advances and agent 9 still makes draft lanes and writes in them on the revoked lend at the base's newest point. **B14**: `policyOf.makers` accepts any `.lent` with `.body .none` without checking the root is a `.maker`, so an ownership lend (`x32Lent`'s shape) is listed as a right to make lanes. Draft `writeOk`, no-see, and `liveWith`'s `(find started i).isNone` hold. (Checked in Lean.) |
| 7 | **C4**: `liveWith` holder check on `standsOn`, `viewOf` by named see, `Backed` drops 3-kind check | `Core.lean:1089-1090,1875,2162-2169` | **BROKEN — off Law 59; C4 left standing** | Law 59: *"A verdict reads her standing from those ids and nowhere else, and refuses an act that names a right she does not hold."* **B5a/B5b**: `judge` calls `namesHers` and `hiddenIsMissing`, both of which call `seesItem` and read unnamed see rights (`maySee`) and unnamed ownerships from `s.started`; adding unnamed `x252See` flips `judge` from `.refused .live` to `.refused .backed`, as does owner A's unnamed `101`. **B6c**: `liveWith` lets a plain row stand on another's `.voice` (`[301, 811]`) and be taken. `viewOf` itself holds for `k252Red`. (Checked in Lean.) |
| 8 | **C5**: `namesHers`, `judge` calling `namesHers` | `Core.lean:1107-1112,2221-2224` | **BROKEN — off Laws 59, 36; C5 left standing** | Law 59: *"An act that names an item that is not hers is refused in the same words as one that names an item that is not there, so a refusal never says that another's item exists."* Law 36: *"What judges a writer is hers to learn ... its rules that look only at the act."* **B5a/B5b**: `namesHers` calls `seesItem` (unnamed standing). **B6a**: `namesHers` checks `replaces` only when `st.kind == .row`, so a blind sender probing `replaces := some 344` on a `.rule` start gets `.backed` if reading rule `344` is latest vs `.live` for `999`. **B6b**: `seesItem` falls into `\| _ => true` for `.hand` in `.policy`, so an outsider ending `660` gets `.backed` vs `.live` for `999`. **B6c**: probing another's `.voice` in `standsOn` gives `.backed` vs `.live`. (Checked in Lean.) |
| 9 | **C6**: `payloadOk` (`.vault`, `.maker` require `isPerson`), `placed` drops `.person` fallback | `Core.lean:1276-1277,1659-1660` | **Holds** | Law 23: *"`:system` owns nothing and holds nothing."* Law 25: *"Agents, runs and stored reactions only borrow."* Both `.vault` and `.maker` now require `st.holder.isPerson`, and `placed` no longer falls back to `a.sender.who` for `.person` kinds (`agentOf` apart). *(Pre-existing note: `.row` still accepts any `st.holder`.)* |
| 10 | **C7**: `Backed` restricts `:system` to `.door` kinds and checks live sign-in way; `mustSign` drops `:system` exemption | `Core.lean:1495,1859-1864` | **Holds** | Law 23: *"it is only the name the software writes under."* Law 30: *"Revoking it stops sign-ins through it from that point on."* Law 32. `:system` can only start `.door` kinds (`.vault`) with empty `ends` and `standsOn` through a live sign-in way. |
| 11 | **C8**: `firstKey`, `Backed` `onKeys` check | `Core.lean:1845-1848,1869` | **BROKEN — off Laws 32, 56** | Law 32: *"for every act on a person's keys, her first key apart (law 56)."* Law 56: *"her first key by signing in, and any further key signed by a key she already has."* **B11**: `firstKey` checks `!a.starts.isEmpty && a.starts.all (...)` instead of `a.starts.length == 1`, and `.ownKey` checks against the before-state per start; D adds 2 (up to 16) keys in one unsigned act without signing any further key (and likewise on one `keyLeave`). (Checked in Lean.) |
| 12 | **C9**: `Covers.meet`, `Right.meet`, folded `narrowedTo`, `seesPart`, `maySee`/`seeOk`/`viewOf`, `payloadOk (.narrowing)` adds `stands` | `Core.lean:182-183,922-941,998,1108,1509,1611-1614,1725,2163` | **BROKEN — off Laws 36, 57** | Law 36: *"Every control that a lane's verdict reads is in the owner state or belongs to one part."* Law 57: *"An act has one place: one part of its lane ... Each is judged at its own place."* **B13**: neither `placed` nor `payloadOk` checks `it.place == a.place` for `.narrowing`, so an act placed on `.part 6` narrows D's right `301` on `.part 5` and flips `maySee` on `.part 5` from `true` to `false`. `Covers.meet`, `Right.meet`, `narrowedTo`, `seesPart`, and `stands` hold. (Checked in Lean.) |
| 13 | **C10**: `released` checks parent `rightNow ... seesPart` | `Core.lean:1503-1509` | **BROKEN — off Laws 25, 26, 29, 35, 45; C10 left standing** | Law 26: *"a narrowed permission keeps its id, and what was lent from it stays, capped to what is left (law 25)."* Law 45: *"The release is lent, and ends when the see it was lent from ends."* Law 35: *"A part is read whole."* **B7a**: `payloadOk` allows narrowing a `.release`, yet `released` reads raw `it.payload` without `narrowedTo`, so narrowing release `302` itself to `see := false` is taken yet ignored and `xExfilAct` still passes. **B7b**: `released` checks `r.see` instead of `seesPart r`, so an exact-act release releases the whole part. (Checked in Lean.) |
| 14 | **C11**: `seesItem` and `Line.rightsSeenBy` add `stands` on ancestors | `Core.lean:1011,2491` | **Holds** *(for permission visibility)* | Law 28: *"by a lender above it ... The same four can see it."* Law 25: *"falls when a lender ends."* Holds for `Line.rightsSeenBy` and permission visibility in `seesItem`. (`seesItem`'s use inside `judge` is **B5/B6b**.) |
| 15 | **C12**: `actRoot`, `writerOf`, `holdRow`, `startBacked (.upload)`, `State.hides` | `Core.lean:963-988,1703-1708,1786-1791`; `LawsDefs.lean:354` | **Holds** | Laws 40, 43, 47, 60. Splits count/receipts (`actRoot`: agent's recorded person or self, no lend fallback) from uploaded bytes (`writerOf`: root of the row's lend, including draft `roots`); `State.hides` reads `it.root`. |
| 16 | **C13**: `Kind.counted`, `countFor`, `Line.countedTo` | `Core.lean:276-278,2147`; `LawsDefs.lean:385` | **Holds** *(note on `refuser`)* | Laws 19, 43. Unifies counted kinds (`row`, `given`, `lent`, `release`). Note: `refuser` (`Core.lean:2050`) still checks `n < v.count + a.starts.length`, so an upload `[row, hold]` is refused when `count + 1 == limit` even though `hold.kind.counted = false` (explicitly left alone by `cause-map.md:686-687`). |
| 17 | **C14**: `.narrowing` level `0`, `Kind.endsFreely`, `endLevel` floor `max 1` | `Core.lean:283-285,2073-2078,2638`; `LawsDefs.lean:77` | **BROKEN — road opened, off Laws 20, 26** | Law 20: *"A closed lane ... still takes acts that only take away: the ending of a permission and the erasing of bytes beside the line."* Law 26: *"Narrowing is not ending."* **B12a**: putting `.narrowing` at level `0` opens narrowing in a closed lane (refused `.close` in edition 2), whereas `level := .is 1` passes `k293aRed` (limits start at level 2) while keeping close at level 1 (`VerifyDetails.lean`). **B12b**: `endLevel` returns `0` for `none` and `maxOf [] = 0`, so a closed lane still takes voices for ending missing id `999` or for an empty act. (Checked in Lean.) |
| 18 | **C15**: `FixedAct.other`, `FixedAct.all`, `Sent.acts`, `fixedActsOf`, `stoppedBySent`, `timedOut`, `State.take` | `Core.lean:331-338,442,1342-1346,1369-1373,2239-2250,2262-2265` | **BROKEN — road opened, off Laws 17, 21, 53** | Law 21: *"Any taken act of hers on the fixed path stops the clock ... This is the default of a setting of the owner state (law 17)."* **B8a**: `fixedActsOf` unconditionally appends `(.other, a.sender.who)`, so excluding `.challenge` from `stops` while keeping `.other` fails (B's challenge still stops B's clock). **B8b**: `timedOut` dropped `openChallengesBy` under `stopsBySetting`, while `State.wellBegun` ignores `sent`, reopening an already-answered challenge in a `wellBegun` state with `sent = []` (road opened vs edition 2). **B8c**: `fixedActsOf` tags `.voice` with `st.holder` instead of `a.sender.who`, so under `voiceLent := true`, an agent's lent voice stops its owner's clock. (Checked in Lean.) |
| 19 | **C16**: `Act.sent` drops `key`, `Digest.code`, `Content.code`, `Body.voiceFor`, `bodyAll`, `contentOf`, `tBacked` (`st.kind != .voice`) | `Core.lean:151-153,383,509,1149-1250,1447` | **Holds** *(worked by hand for injectivity; interacts with `Table.idsOf` in **B3**)* | Laws 32, 53, 54. `Act.sent` drops `key`; `bodyAll` keeps voices in `contentOf`; `Content.code` encodes all 26 `Kind`s and 9 `Body`s prefix-freely (**worked by hand**, not proved in Lean — `OwnerState.code` hardcodes `0` for single-constructor `Counting`). Under `Table.v5`, `bodyAll` keeping `st.id` interacts with `Table.idsOf` to cause **B3**. |
| 20 | **C17**: `State.wellMade` adds distinct seat persons | `LawsDefs.lean:111-114` | **Holds** | Law 18: *"a person holds one ownership in a lane at a time."* |
| 21 | **C18**: `Backed` requires a voice act to have `starts.length == 1 && ends.isEmpty` | `Core.lean:1874` | **Holds** | Law 53: *"A voice is an act of its own, by one owner."* |
| 22 | **C19**: `Policy.sameFor` adds `x.agents.filter (·.2 == p)` | `LawsDefs.lean:241` | **BROKEN — special case, off Law 3; C19 left standing** | Law 3: *"for an agent, whose agent it is, as the base holds that fact at that point (law 60); and, for an agent in a lane it made while the lane is a draft, its lend in the base (law 55)."* **B9**: `Policy.sameFor` still keys only on `ps : List Nat` to pass `k275Red` (`[4]`); for any agent-sent act (`x255Run`, `x307Write [777]`), `Act.persons a = []`, so `Policy.sameFor (Act.persons a)` is vacuously `True` even when differing `agents` or `makers` change the verdict! (Checked in Lean.) |
| 23 | **C20**: `Line.seenByParty`, `Learn`, `Line.hersToLearnAt` | `Core.lean:2448-2475` | **Holds** *(note on reaction refusals)* | Laws 36, 40. `Line.hersToLearnAt` reads the base's newest cap and global rules (without leaking the part's clock). `Line.seenByParty` lets an agent read its own refusals; note it copies `j.root == who` from `Line.seenBy`, so a stored reaction's refusal is still shown to its lender (wider than Law 40's wording, pre-existing). |
| 24 | **C23**: `hangsOnEarlier` moved to `Core.lean` and asked in `State.sound` | `Core.lean:1027-1049`; `LawsDefs.lean:95` | **Holds** | Prevents cyclic hanging states in `State.sound`. Preserved by every taken act of `Table.v3`, `Table.v5`, and `Table.page`. |
| 25 | **C24**: `takesT` adds `st.kind == .keyLeave` | `LawsDefs.lean:139` | **Holds on Q1; minor break B15** | Law 56 (Q14): *"A person who holds no key may add a new first key once the base's owners allow it, by T."* Right on `k308Red` (see Question 1). **B15**: `Table.v3` sets `endedBy := [.winning]` on `.keyLeave`, yet `takesT`'s `a.ends` branch omits `it.kind == .keyLeave`. (Checked in Lean.) |

---

## Details of every break (all 15 checked in Lean)

All 15 breaks are encoded as 25 failing `#guard`s in `proofs/.lake/scratch/neon-read/BreakGuards.lean`, with exact verdicts evaluated in `CheckBreaks.lean` and `VerifyDetails.lean`.

### B1 (C1 — road opened, off Laws 2, 21, 54): Refused outsider act hijacks `Line.laneOf`
- **Where:** `Core.lean:2301-2302` (`Line.laneOf`), `Core.lean:2333-2335` (`Line.answer`).
- **History:** On `lane3` (empty record) or an unmade lane `{}`, outsider `person 99` (unsigned-in, `verifier := 0`) sends empty act `b1Outsider` with `id := .picked (.person 99) 77 1`. `b1Outsider.idOk` is `true`, so `Line.step` records its refusal (`.refused .backed`) and `Line.laneOf` becomes `some 77`. Next, owner A sends `here 712 1 101` (lane `0`), or `make 10 (me 1) 1` on `{}`: `Line.answer` sees `0 != 77` and returns `.judged (.refused .code)`.
- **Observed in Lean:** `B1_verdicts_lane3 = [refused backed, refused code]`; `B1_laneOf = some 77`; `B1_unmade_make = [refused backed, refused code]`.
- **Failing guard:** `gB1_refusedDoesNotSetLane`.

### B2 (C2 & C3 — road opened, off Laws 7, 55, 56, 57): `placed` lets `.maker` and `.hand` be lent into `.part 5`
- **Where:** `Core.lean:1273-1275` (`placed`), `Core.lean:1778,1781-1783` (`startBacked`), `Core.lean:2412-2416` (`baseStep`).
- **History (B2a — `.maker`):** In `runBase .v3 aBase3`, owner 1 gives person 4 `.maker` `641` at `.person 4`; person 4 records `agentIsHers` for agent 9 at `.person 4`; person 4 lends `641` as `700` to agent 9 **at `place := .part 5`** (taken!); an unrelated act in `.person 1` advances `BaseRecord` so `(700, .agent 9, 4)` enters `BaseRecord`; person 4 **revokes `700`** at `.part 5` (taken, `700 ∈ ended`). Because `a'.place = .part 5`, `baseStep`'s `changes` is `false` and `BaseRecord` never updates! Against the newest base point (`b2BaseRun.2.at b2BaseRun.2.length`), agent 9 makes a brand-new draft lane and writes a row on the **ended** lend `700` — both taken! (Contrast: when lent and revoked at `.person 4`, `B4b_good_newest_has_700 = false`.)
- **History (B2b — `.hand`):** In `runBase .v3 aBase3`, D holds `.globalRule` hand `660` (at `.policy`) and lends it to agent 9 **at `place := .part 5`** (taken!), and agent 9 then uses that `.part 5` lent hand to set a `.globalRule` at `.policy` (taken!). (`Edition3Pairs.lean:478` `k287Twin` relies on this `.part 5` placement.)
- **Observed in Lean:** `B4b_base_verdicts = [taken, taken, taken, taken, taken]`, `B4b_ended_in_state = true`, `B4b_still_in_newest_BaseRecord = true`, `B4b_policyOf_actual = false`, `B4b_agent_acts_at_newest_after_revoke = [taken, taken]`; `B4a_lendHandPart5 = taken`, `B4a_useHandFromPart5 = [taken × 6]`.
- **Failing guards:** `gB2a_makerLentInPartBreaksRevocation`, `gB2b_handNotLentInPart`.

### B3 (C1 / `Table.madeIds` — off Laws 53, 29): `contentOf (t.idsOf a)` embeds `a.id` (sender & nonce) under `Table.v5`
- **Where:** `Core.lean:800-801` (`Table.idsOf`), `Core.lean:1239-1250` (`bodyAll`, `contentOf`), `Core.lean:1442` (`tBacked`), `Core.lean:1263` (`Right.reaches`).
- **History (B3a — Law 53):** Owners 1 and 2 voice for `Table.v5.idsOf (b3HandBy1 [])` (handing `.globalRule` to person 4). Under `Table.v3`, either owner 1 or owner 2 can send the hand act (`[T, T, T]` for both). Under `Table.v5`, owner 1 passes (`[T, T, T]`) while owner 2 sending the exact same hand act fails (`[T, T, R .backed]`) because `t.idsOf` bakes `.person 2` into `st.id` inside `contentOf`.
- **History (B3b — Law 29):** Owner 1 gives D a `Covers.exact` write right for `b3UseExact5 501`. D sends the exact same row with nonce `999`: under `Table.v3`, taken (`[T, T]`); under `Table.v5`, refused (`[T, R .backed]`).
- **Failing guards:** `gB3a_v5VoiceLetsAnotherSenderSendTAct`, `gB3b_v5ExactCoverDoesNotPinNonce`.

### B4 (C1 / `Table.madeIds` — off Law 54, breaks `LawsDefs`, falsifies `.v5 ⇒ .v3`): `Line.record` vs `State.started` and broken carrying lemma
- **Where:** `Core.lean:2354-2355` (`Line.step`), `Core.lean:2672-2675` (`Table.v5`), `LawsDefs.lean:193` (`backedByTheirOwners`).
- **History (B4a):** Under `Table.v5`, `run .v5 b0 lane3 [voice 811 1 101 (cl []) (some 100)]` stores `itemId (.picked (.person 1) 0 811) 0` in `l.state.started`, but keeps raw `st.id = Id.ofNat 811` in `l.record`, so `backedByTheirOwners`'s voice-origin check evaluates to `false`.
- **History (B4b):** Single act `b4TwoSameId` (two rows in different cells both carrying raw `st.id := 500`), and `x54B` on `stateOf [aRow]`: `judge .v5` returns `.taken` while `judge .v3` returns `.refused .live` for both.
- **Failing guards:** `gB4a_v5RecordMatchesStartedVoiceId`, `gB4b_v5TakenImpliesV3Taken`.

### B5 (C4 — off Law 59, C4 left standing): Unnamed see rights and ownerships change verdicts via `seesItem`
- **Where:** `Core.lean:1004-1016` (`seesItem`), `Core.lean:1107-1112` (`namesHers`), `Core.lean:2221-2223` (`judge`).
- **History (B5a — `namesHers`):** D has write-only `305` on part 5 and sends `b5RowSrc500` (`standsOn := [305]`, `src := some 500`, A's row). Without unnamed `x252See`: `.judged (R .live)`. With unnamed `x252See`: `.judged (R .backed)`.
- **History (B5b — `hiddenIsMissing`):** D sends `endOf` ending A's hold `511` (`standsOn := []`). Without unnamed `x252See`: `.judged (R .live)`. With unnamed `x252See`: `.judged (R .backed)`. (Similarly, owner A ending D's `301` with `standsOn := []` gets `.judged (R .backed)` via unnamed ownership `101`, vs `.judged (R .live)` for an outsider.)
- **Failing guards:** `gB5a_unnamedSeeDoesNotChangeNamesHers`, `gB5b_unnamedSeeDoesNotChangeHiddenIsMissing`.

### B6 (C5 — off Laws 59, 36, C5 left standing): Remaining existence-probing leaks (`replaces`, `.hand`, `.voice`)
- **Where:** `Core.lean:1089-1090` (`liveWith`), `Core.lean:1112` (`namesHers`), `Core.lean:1007-1016` (`seesItem`).
- **Histories:**
  - **B6a:** Blind person 4 probes reading rule `344` (`x252Rule`, slot `(0, 0)`) by sending a `.rule` start with `replaces := some 344` (`.judged (R .backed)`) vs `replaces := some 999` (`.judged (R .live)`).
  - **B6b:** Outsider person 5 probes D's `.hand` `660` in `.policy` by sending `ends := [660]` (`.judged (R .backed)`) vs `ends := [999]` (`.judged (R .live)`).
  - **B6c:** D sends a plain row on part 5 with `standsOn := [301, 811]` where `811` is A's `.voice`: **taken** (`[T, T, T]`)! And `standsOn := [811]` vs `[999]` gives `.judged (R .backed)` vs `.judged (R .live)`.
- **Failing guards:** `gB6a_noProbeHiddenRuleViaReplaces`, `gB6b_noProbeHandInPolicy`, `gB6c_plainRowCannotStandOnAnothersVoice`.

### B7 (C10 — off Laws 25, 26, 29, 35, 45, C10 left standing): Narrowed `.release` and exact-act `.release` still exfiltrate
- **Where:** `Core.lean:1503-1509` (`released`), `Core.lean:1611-1614` (`payloadOk .narrowing`).
- **History (B7a):** Owner A narrows release `302` itself (`b7NarrowRel`) to `⟨0, false, false, false⟩` (taken!), yet `xExfilAct` on release `302` is still `.judged .taken`.
- **History (B7b):** D starts release `302` covering only `Covers.exact 0 (contentOf aRow).digest` (taken!), yet `xExfilAct` triggered by a different row (`rowIn 500 ... 42`) is still `.judged .taken`.
- **Failing guards:** `gB7a_narrowedReleaseRefused`, `gB7b_exactReleaseDoesNotReleaseWholePart`.

### B8 (C15 — road opened, off Laws 17, 21, 53): `fixedActsOf` `.other`, `wellBegun` `sent = []`, lent voice `st.holder`
- **Where:** `Core.lean:1342-1346` (`stoppedBySent`), `Core.lean:1369-1373` (`timedOut`), `Core.lean:2239-2250` (`fixedActsOf`).
- **History (B8a):** Owner state sets `stops := [.here, .voice, .ownerAct, .close, .takeBack, .other]` (excluding `.challenge`). Owner 1 challenges owner 2; owner 2 challenges owner 3. `fixedActsOf` records `[(.challenge, person 2), (.other, person 2)]`, so at `t = 20`, `timedOut` for owner 2 is `false`.
- **History (B8b):** `b8BegunAnswered` has `wellBegun = true`, `sent = []`, and `[..., challenge against 2, here by 2]` in `started`. Edition 2 returned `timedOut = false` via `openChallengesBy`; edition 3 returns `timedOut = true`.
- **History (B8c):** Under `voiceLent := true`, owner 2 challenges owner 1, and agent 9 sends a lent voice for owner 1 (`st.holder := .person 1`, `a.sender.who := .agent 9`). `fixedActsOf` records `(.voice, .person 1)`, so `timedOut` for owner 1 is `false`.
- **Failing guards:** `gB8a_excludingChallengeFromStopsWorks`, `gB8b_wellBegunAnsweredChallengeStaysStopped`, `gB8c_agentLentVoiceDoesNotStopOwnersClock`.

### B9 (C19 — special case for `k275Red`, off Law 3, C19 left standing): `Policy.sameFor` ignores agents
- **Where:** `LawsDefs.lean:217-241` (`Act.persons`, `Policy.sameFor`).
- **History:** For `x255Run` (agent 9 writing a row under cap 1 after D's row) and `x307Write [777]` (agent 1 writing in its draft lane), `Act.persons a = []`. Hence `Policy.sameFor (Act.persons a)` is `True` even though adding `agents := [(9, 4)]` flips `x255Run` from `.judged T` to `.judged (R .limit)` and dropping `makers := [(777, .agent 1, 1)]` flips `x307Write [777]` from `.taken` to `.refused .live`.
- **Failing guard:** `gB9_policySameForCoversAgentsAndDraftMakers`.

### B10 (C1 — off Laws 2, 54): Wrong-lane resend judged again
- **Where:** `Core.lean:2333-2337` (`Line.answer`).
- **History:** `[x286r3, x286r7, x286r7]`. After the first `x286r7`, `l.held x286r7.id` is `some _` (`x286r7.idOk = true`), yet the second `x286r7` hits `7 != 3` before `l.held`, returning `.judged (R .code)` and growing `l.record.length` from `2` to `3`.
- **Failing guard:** `gB10_wrongLaneResendIsAnsweredAgain`.

### B11 (C8 — off Laws 32, 56): Unsigned first-key act adds multiple keys
- **Where:** `Core.lean:1845-1848` (`firstKey`), `Core.lean:1813-1827` (`startBacked .ownKey`).
- **History:** D (holding 0 keys in `aBase3`) sends `b11TwoKeys` starting two keys (`44`, `45`) in one unsigned act: `judge .v3 [policyOf aBase3] aBase3 b11TwoKeys = .taken`.
- **Failing guard:** `gB11_unsignedFirstKeyStartsAtMostOneKey`.

### B12 (C14 — road opened, off Laws 20, 26): Closed lane takes `.narrowing` and voices for missing ends / empty acts
- **Where:** `Core.lean:2638` (`Table.v3` `.narrowing`), `Core.lean:2073-2089` (`endLevel`, `contentLevel`).
- **History (B12a):** In closed lane `stateOf ([g1] ++ x293Closed)`, `x293Nar` is `.taken` (refused `.close` in edition 2). Checked in `VerifyDetails.lean`: changing `.narrowing` to `level := .is 1` gives `.judged T` under `limit 0` (passes `k293aRed`) and `.refused .close` when closed.
- **History (B12b):** In `stateOf x293Closed`, A's voice for `endOf ... [999]` (missing id) and A's voice for an empty act (`starts := [], ends := []`) are both `.taken`.
- **Failing guards:** `gB12a_closedLaneRefusesNarrowing`, `gB12b_closedLaneRefusesVoiceForMissingEndOrEmpty`.

### B13 (C9 — off Laws 36, 57): Cross-part `.narrowing`
- **Where:** `Core.lean:1271-1279` (`placed`), `Core.lean:1611-1614` (`payloadOk .narrowing`).
- **History:** Owner A sends `b13CrossNarrow` placed at `.part 6` targeting D's part-5 right `301`: taken (`[T, T]`), flipping `maySee (.person 4) (.part 5)` from `true` to `false`.
- **Failing guard:** `gB13_narrowingSitsOnPermissionsOwnPart`.

### B14 (C3 — off Laws 25, 55): `policyOf.makers` counts an ownership lend as a maker
- **Where:** `Core.lean:2399-2403` (`policyOf`).
- **History:** Base state `b14BaseWithOwnLend` adds an ownership lend (`kind := .lent, payload := .body .none, place := .fixed, src := some 101, hangs := true, holder := .agent 9`): `(policyOf b14BaseWithOwnLend).makers` contains `(400, .agent 9, 1)`.
- **Failing guard:** `gB14_ownershipLendIsNotAMaker`.

### B15 (C24 — `LawsDefs` vs `Table.v3`): `takesT` omits ending `.keyLeave`
- **Where:** `LawsDefs.lean:141-144` (`takesT`), `Core.lean:2639-2640` (`Table.v3`).
- **History:** Ending `.keyLeave` `695` without T is refused `.backed` by `judge .v3`, yet `takesT b15WithLeave b15EndLeave = false`.
- **Failing guard:** `gB15_takesTIncludesEndKeyLeave`.

---

## Scratch file and Lean's output

### Scratch file: `proofs/.lake/scratch/neon-read/BreakGuards.lean`

```lean
import Machine.LawsPairs.Fixtures

/-!
# Failing guards on the mended core (commit e0e387c0)

Each `#guard` states what `proofs/LAWS.md` (fifth pass) asks, and fails by
evaluation on commit `e0e387c0`. Every guard is self-contained over
`Machine.LawsPairs.Fixtures` so it can be run with:
  `cd proofs && lake env lean .lake/scratch/neon-read/BreakGuards.lean`
-/

namespace NeonRead.BreakGuards

open Machine Machine.Pairs Machine.LawsPairs

/-! ## Shared helpers (same definitions as `Edition3Pairs.lean`) -/

def xAfter (t : Table) (base : BaseRecord) (s : State) (h : List Act) (a : Act) : Answer :=
  (run t base s h).answer t base a

def agentIsHers (id : Id) (p : Nat) (n : AgentId) (s : Sender := me p) (at_ : Nat := p) : Act :=
  { id := own s id, sender := s, place := .person at_,
    starts := [{ id := id, kind := .agentOf, holder := .agent n, payload := .body .none }] }

instance (ps : List Nat) (x y : Policy) : Decidable (Policy.sameFor ps x y) := by
  unfold Policy.sameFor; exact inferInstance

def xNarrow (id : Id) (s : Sender) (src : Id) (holder : Party) (r : Right) (on : List Id) : Act :=
  { id := own s id, sender := s, place := .part r.part,
    starts := [{ id := id, kind := .narrowing, holder := holder, payload := .body (.right r),
                 src := some src }],
    standsOn := on }

def x252WOnly : Act := give 305 (me 1) 101 (.person 4) ⟨5, false, true, false⟩
def x252Rule : Act := control 344 (me 1) 101 5 .rule (.rule (.rowsAtMost 9))
def x252See : Act := give 306 (me 1) 101 (.person 4) ⟨5, true, false, false⟩
def x255Give : Act := give 301 (me 1) 101 (.person 4) ⟨5, false, true, true⟩
def x255Lend : Act := lend 302 (me 4) 301 (.agent 9) ⟨5, false, true, false⟩
def x255Run : Act := rowIn 501 (agent 9) 5 302 1 1
def x255D : Act := rowIn 502 (me 4) 5 301 2 1
def x255Cap : BaseRecord := [{ ways := [7], cap := some 2 }]
def x255St : State := (run .v3 x255Cap lane3 [x255Give, x255Lend]).state
def x286r3 : Act := { rowIn 530 (me 1) 5 101 1 with id := .picked (.person 1) 3 530 }
def x286r7 : Act := { rowIn 531 (me 1) 5 101 2 with id := .picked (.person 1) 7 531 }
def x293Closed : List Act :=
  [voice 351 1 101 (cl []) (some 100), voice 352 2 102 (cl []) (some 100), cl [351, 352]]
def x293Nar : Act := xNarrow 380 (me 4) 301 (.person 4) ⟨5, true, false, false⟩ [301]
def x293Hand : List Act := passBase (handTo 660 (.person 4) .globalRule)
def x311Lend : Act :=
  { id := own (me 4) 671, sender := me 4, place := .policy,
    starts := [{ id := 671, kind := .lent, holder := .agent 9, payload := .body (.piece .globalRule),
                 src := some 660, hangs := true }],
    standsOn := [660] }
def x305Base : BaseRecord := [{ ways := [7], signedIn := [1], makers := [(777, .agent 1, 1)] }]
def x305Make : Act :=
  { id := .picked (.agent 1) 0 1, sender := { who := .agent 1, verifier := 7 }, place := .fixed,
    starts := [{ id := 1, kind := .lane, holder := .system, payload := .body .none },
               { id := 2, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := 3, kind := .ownerState, holder := .agent 1,
                 payload := .body (.owners { seats := [⟨2, 1, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }
def x305S : State := (run .v3 x305Base {} [x305Make]).state
def x307Write (on : List Id) : Act :=
  { id := .picked (.agent 1) 0 9, sender := { who := .agent 1, verifier := 7 }, place := .part 0,
    starts := [{ id := 990, kind := .row, holder := .agent 1,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some 777 }],
    standsOn := on }
def x54B : Act := rowIn 500 (me 2) 5 102 2 3

/-! ## B1 (C1 — Laws 2, 21, 54): A refused outsider act sets `Line.laneOf` and bricks the lane -/

def b1Outsider : Act :=
  { id := .picked (.person 99) 77 1,
    sender := { who := .person 99, verifier := 0 },
    place := .part 5 }

def gB1_refusedDoesNotSetLane : Bool :=
  (run .v3 b0 lane3 [b1Outsider]).answer .v3 b0 (here 712 1 101) == .judged T
#guard gB1_refusedDoesNotSetLane

/-! ## B2 (C2 & C3 — Laws 7, 55, 56, 57): `placed` lets lent `.maker` and lent `.hand` sit in `.part 5` -/

def b2GiveMaker4 : Act :=
  { id := own (me 1) 641, sender := me 1, place := .person 4,
    starts := [{ id := 641, kind := .maker, holder := .person 4, payload := .body .none }],
    standsOn := [101] }
def b2LendMakerPart5 : Act :=
  { id := own (me 4) 700, sender := me 4, place := .part 5,
    starts := [{ id := 700, kind := .lent, holder := .agent 9, payload := .body .none,
                 src := some 641, hangs := true }],
    standsOn := [641] }
def b2RevokeMakerPart5 : Act := endOf 701 (me 4) (.part 5) [700] [641]
def b2BaseRun := runBase .v3 aBase3
  [b2GiveMaker4, agentIsHers 670 4 9, b2LendMakerPart5, agentIsHers 675 1 10, b2RevokeMakerPart5]
def b2MakeAtNewest : Act := (make 10 (agent 9) 4).atBasePoint b2BaseRun.2.length
def b2AgentRowAtNewest : Act :=
  ({ id := own (agent 9) 501, sender := agent 9, place := .part 5,
     starts := [{ id := 501, kind := .row, holder := .agent 9,
                  payload := .body (.row (.value 1)), slot := some (1, 1), src := some 700 }],
     standsOn := [700] } : Act).atBasePoint b2BaseRun.2.length

def gB2a_makerLentInPartBreaksRevocation : Bool :=
  !(b2BaseRun.2.at b2BaseRun.2.length).makers.any (·.1 == 700) &&
  verdicts .v3 b2BaseRun.2 {} [b2MakeAtNewest, b2AgentRowAtNewest] != [T, T]
#guard gB2a_makerLentInPartBreaksRevocation

def b2HandState : State := (runBase .v3 aBase3 (x293Hand ++ [agentIsHers 670 4 9])).1.state
def gB2b_handNotLentInPart : Bool :=
  judge .v3 [policyOf b2HandState] b2HandState { x311Lend with place := .part 5 } != .taken
#guard gB2b_handNotLentInPart

/-! ## B3 (C1 / `Table.madeIds` — Laws 53, 29): `contentOf (t.idsOf a)` embeds `a.id` (sender & nonce) -/

def b3HandBy1 (vs : List Id) : Act :=
  { id := .picked (.person 1) 0 660, sender := me 1 7 (some 11), place := .policy,
    starts := [{ id := 660, kind := .hand, holder := .person 4,
                 payload := .body (.piece .globalRule) }],
    standsOn := vs }
def b3HandBy2 (vs : List Id) : Act :=
  { b3HandBy1 vs with id := .picked (.person 2) 0 660, sender := me 2 7 (some 12) }
def b3HandTarget5 : Act := Table.v5.idsOf (b3HandBy1 [])
def b3HandV1 : Act := voice 681 1 101 b3HandTarget5 (some 100) (some 11)
def b3HandV2 : Act := voice 682 2 102 b3HandTarget5 (some 100) (some 12)

def gB3a_v5VoiceLetsAnotherSenderSendTAct : Bool :=
  (runBase .v5 aBase3
    [b3HandV1, b3HandV2, b3HandBy2 [itemId b3HandV1.id 0, itemId b3HandV2.id 0]]).1.verdicts ==
    [T, T, T]
#guard gB3a_v5VoiceLetsAnotherSenderSendTAct

def b3ExactRowA : Act := rowIn 501 (me 4) 5 381 1 1
def b3UseExact5 (nonce : Nat) : Act :=
  let gId := itemId (own (me 1) 381) 0
  { b3ExactRowA with
    id := .picked (.person 4) 0 nonce,
    starts := b3ExactRowA.starts.map (fun st => { st with src := some gId }),
    standsOn := [gId] }
def b3GiveExact5 : Act :=
  { id := own (me 1) 381, sender := me 1, place := .part 5,
    starts := [{ id := 381, kind := .given, holder := .person 4,
                 payload := .body (.right
                   ⟨Covers.exact 5 (contentOf (Table.v5.idsOf (b3UseExact5 501))).digest,
                    false, true, false⟩),
                 src := some 101 }],
    standsOn := [101] }

def gB3b_v5ExactCoverDoesNotPinNonce : Bool :=
  verdicts .v5 b0 lane3 [b3GiveExact5, b3UseExact5 999] == [T, T]
#guard gB3b_v5ExactCoverDoesNotPinNonce

/-! ## B4 (C1 / `Table.madeIds` — Law 54 & `LawsDefs`): `Line.record` disagrees with `State.started`; `.v5 ⇒ .v3` is false -/

def b4Line5 : Line := run .v5 b0 lane3 [voice 811 1 101 (cl []) (some 100)]
def gB4a_v5RecordMatchesStartedVoiceId : Bool :=
  b4Line5.state.started.all (fun v =>
    v.kind != .voice ||
      b4Line5.record.any (fun j =>
        j.verdict == .taken && j.act.starts.any (fun st => st.kind == .voice && st.id == v.id)))
#guard gB4a_v5RecordMatchesStartedVoiceId

def b4TwoSameId : Act :=
  { id := .picked (.person 1) 0 701, sender := me 1, place := .part 5,
    starts := [{ id := 500, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some 101 },
               { id := 500, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 2)), slot := some (1, 2), src := some 101 }],
    standsOn := [101] }
def gB4b_v5TakenImpliesV3Taken : Bool :=
  (judge .v5 b0 lane3 b4TwoSameId != .taken || judge .v3 b0 lane3 b4TwoSameId == .taken) &&
  (judge .v5 b0 (stateOf [aRow]) x54B != .taken || judge .v3 b0 (stateOf [aRow]) x54B == .taken)
#guard gB4b_v5TakenImpliesV3Taken

/-! ## B5 (C4 — Law 59): Unnamed see right / unnamed ownership changes verdict via `seesItem` -/

def b5RowSrc500 : Act :=
  { id := own (me 4) 573, sender := me 4, place := .part 5,
    starts := [{ id := 573, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 1)), slot := some (1, 2), src := some 500 }],
    standsOn := [305] }
def gB5a_unnamedSeeDoesNotChangeNamesHers : Bool :=
  xAfter .v3 b0 lane3 [aRow, x252WOnly, x252See] b5RowSrc500 ==
    xAfter .v3 b0 lane3 [aRow, x252WOnly] b5RowSrc500
#guard gB5a_unnamedSeeDoesNotChangeNamesHers

def b5AUpload : Act :=
  { id := own (me 1) 510, sender := me 1, place := .part 5,
    starts := [{ id := 510, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1) (some 77)), slot := some (1, 1), src := some 101 },
               { id := 511, kind := .hold, holder := .person 1, payload := .body .none, src := some 510 }],
    standsOn := [101] }
def b5DEndHold : Act := endOf 574 (me 4) (.part 5) [511] []
def gB5b_unnamedSeeDoesNotChangeHiddenIsMissing : Bool :=
  xAfter .v3 b0 lane3 [b5AUpload, x252WOnly, x252See] b5DEndHold ==
    xAfter .v3 b0 lane3 [b5AUpload, x252WOnly] b5DEndHold
#guard gB5b_unnamedSeeDoesNotChangeHiddenIsMissing

/-! ## B6 (C5 — Laws 59, 36): Existence-probing leaks in `replaces`, `.hand`, and `.voice` -/

def b6ProbeRule (target : Id) : Act :=
  { id := own (me 4) 901, sender := me 4, place := .part 5,
    starts := [{ id := 901, kind := .rule, holder := .person 4,
                 payload := .body (.rule (.valueAtMost 1)), slot := some (0, 0),
                 replaces := some target }] }
def gB6a_noProbeHiddenRuleViaReplaces : Bool :=
  xAfter .v3 b0 lane3 [x252Rule] (b6ProbeRule 344) ==
    xAfter .v3 b0 lane3 [x252Rule] (b6ProbeRule 999)
#guard gB6a_noProbeHiddenRuleViaReplaces

def b6HandBase := runBase .v3 aBase3 x293Hand
def b6EndHand (target : Id) : Act :=
  { id := own (me 5) 702, sender := me 5, place := .policy, ends := [target] }
def gB6b_noProbeHandInPolicy : Bool :=
  b6HandBase.1.answer .v3 b6HandBase.2 (b6EndHand 660) ==
    b6HandBase.1.answer .v3 b6HandBase.2 (b6EndHand 999)
#guard gB6b_noProbeHandInPolicy

def b6VoiceA : Act := voice 811 1 101 (cl []) (some 100)
def b6RowOnVoice : Act := { rowIn 575 (me 4) 5 301 2 1 with standsOn := [301, 811] }
def gB6c_plainRowCannotStandOnAnothersVoice : Bool :=
  (verdicts .v3 b0 lane3 [g1, b6VoiceA, b6RowOnVoice]).getLast? != some T
#guard gB6c_plainRowCannotStandOnAnothersVoice

/-! ## B7 (C10 — Laws 25, 26, 29, 35, 45): Narrowed release & exact-act release still exfiltrate -/

def b7GiveD : Act :=
  { id := own (me 1) 301, sender := me 1, place := .part 0,
    starts := [{ id := 301, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨0, true, true, true⟩), src := some 101 }],
    standsOn := [101] }
def b7Rel : Act :=
  { id := own (me 4) 302, sender := me 4, place := .part 0,
    starts := [{ id := 302, kind := .release, holder := .reaction 1,
                 payload := .body (.right ⟨0, true, false, false⟩), src := some 301, hangs := true }],
    standsOn := [301] }
def b7LendR1 : Act :=
  { id := own (me 1) 303, sender := me 1, place := .part 1,
    starts := [{ id := 303, kind := .lent, holder := .reaction 1,
                 payload := .body (.right ⟨1, false, true, false⟩), src := some 101, hangs := true }],
    standsOn := [101] }
def b7NarrowRel : Act :=
  xNarrow 305 (me 1) 302 (.reaction 1) ⟨0, false, false, false⟩ [101]
def b7ExfilAct : Act :=
  { id := .caused (.reaction 1) (rowIn 500 (me 1) 0 101 1 42).id,
    sender := { who := .reaction 1, verifier := 0 }, place := .part 1,
    starts := [{ id := 501, kind := .row, holder := .reaction 1,
                 payload := .body (.row (.value 42)), slot := some (1, 1), src := some 303 }],
    standsOn := [302, 303],
    cause := some { act := (rowIn 500 (me 1) 0 101 1 42).id, place := some (.part 0), depth := 1 } }

def gB7a_narrowedReleaseRefused : Bool :=
  (lineOf [b7GiveD, b7Rel, b7LendR1, b7NarrowRel, rowIn 500 (me 1) 0 101 1 42]).answer
    .v3 b0 b7ExfilAct != .judged T
#guard gB7a_narrowedReleaseRefused

def b7ExactRel : Act :=
  { id := own (me 4) 302, sender := me 4, place := .part 0,
    starts := [{ id := 302, kind := .release, holder := .reaction 1,
                 payload := .body (.right ⟨Covers.exact 0 (contentOf aRow).digest, true, false, false⟩),
                 src := some 301, hangs := true }],
    standsOn := [301] }
def gB7b_exactReleaseDoesNotReleaseWholePart : Bool :=
  (lineOf [b7GiveD, b7ExactRel, b7LendR1, rowIn 500 (me 1) 0 101 1 42]).answer
    .v3 b0 b7ExfilAct != .judged T
#guard gB7b_exactReleaseDoesNotReleaseWholePart

/-! ## B8 (C15 — Laws 17, 21, 53): `fixedActsOf` `.other`, `wellBegun` `sent = []`, lent voice `st.holder` -/

def b8NoChStops : List FixedAct := [.here, .voice, .ownerAct, .close, .takeBack, .other]
def b8Lane : State :=
  { started := threeOwners.map Item.ownership ++
      [{ id := 100, kind := .ownerState, holder := .system,
         payload := .body (.owners { seats := threeOwners, T := 2, timer := some 10, stops := b8NoChStops }),
         slot := some (0, 0), place := .fixed },
       { id := 200, kind := .lane, holder := .system, payload := .body .none, place := .fixed }] }
def b8Line : Line := run .v3 b0 b8Lane [challenge 360 1 101 2, challenge 361 2 102 3]
def gB8a_excludingChallengeFromStopsWorks : Bool :=
  timedOut .v3 b8Line.state.started b8Line.state.sent (some 10) { time := 20 } 2 == true
#guard gB8a_excludingChallengeFromStopsWorks

def b8BegunAnswered : State :=
  { started := threeOwners.map Item.ownership ++
      [{ id := 100, kind := .ownerState, holder := .system,
         payload := .body (.owners { seats := threeOwners, T := 2, timer := some 10 }),
         slot := some (0, 0), place := .fixed },
       { id := 200, kind := .lane, holder := .system, payload := .body .none, place := .fixed },
       { id := 360, kind := .challenge, holder := .person 1, payload := .body (.person 2), place := .fixed },
       { id := 712, kind := .here, holder := .person 2, payload := .body .none, place := .fixed }] }
def gB8b_wellBegunAnsweredChallengeStaysStopped : Bool :=
  !b8BegunAnswered.wellBegun ||
    timedOut .v3 b8BegunAnswered.started b8BegunAnswered.sent (some 10) { time := 20 } 2 == false
#guard gB8b_wellBegunAnsweredChallengeStaysStopped

def b8VoiceLentLane : State :=
  { started := threeOwners.map Item.ownership ++
      [{ id := 100, kind := .ownerState, holder := .system,
         payload := .body (.owners { seats := threeOwners, T := 2, timer := some 10, voiceLent := true }),
         slot := some (0, 0), place := .fixed },
       { id := 200, kind := .lane, holder := .system, payload := .body .none, place := .fixed },
       { id := 400, kind := .lent, holder := .agent 9, payload := .body .none,
         place := .fixed, src := some 101, hangs := true }] }
def b8AgentVoice : Act :=
  { id := own (agent 9) 811, sender := agent 9, place := .fixed,
    starts := [{ id := 811, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (cl [])) (some 100), src := some 101, hangs := true }],
    standsOn := [400] }
def b8VLRun : Line := run .v3 b0 b8VoiceLentLane [challenge 360 2 102 1, b8AgentVoice]
def gB8c_agentLentVoiceDoesNotStopOwnersClock : Bool :=
  timedOut .v3 b8VLRun.state.started b8VLRun.state.sent (some 10) { time := 20 } 1 == true
#guard gB8c_agentLentVoiceDoesNotStopOwnersClock

/-! ## B9 (C19 — Law 3): `Policy.sameFor` ignores agents (special case for `k275Red`) -/

def b9PolNoAg : Policy := { ways := [7], cap := some 1 }
def b9PolWithAg : Policy := { ways := [7], cap := some 1, agents := [(9, 4)] }
def b9DraftPol1 : Policy := { ways := [7], signedIn := [1], makers := [(777, .agent 1, 1)] }
def b9DraftPol2 : Policy := { ways := [7], signedIn := [1], makers := [] }

def gB9_policySameForCoversAgentsAndDraftMakers : Bool :=
  !decide (Policy.sameFor (Act.persons x255Run) b9PolNoAg b9PolWithAg) &&
  !decide (Policy.sameFor (Act.persons (x307Write [777])) b9DraftPol1 b9DraftPol2)
#guard gB9_policySameForCoversAgentsAndDraftMakers

/-! ## B10 (C1 — Laws 2, 54): Wrong-lane resend is judged again instead of `.again` -/

def gB10_wrongLaneResendIsAnsweredAgain : Bool :=
  (run .v3 b0 lane3 [x286r3, x286r7]).answer .v3 b0 x286r7 == .again (R .code) &&
  (run .v3 b0 lane3 [x286r3, x286r7, x286r7]).record.length == 2
#guard gB10_wrongLaneResendIsAnsweredAgain

/-! ## B11 (C8 — Laws 32, 56): Unsigned first-key act adds multiple keys at once -/

def b11TwoKeys : Act :=
  { id := own (me 4) 690, sender := me 4, place := .person 4,
    starts := [{ id := 690, kind := .key, holder := .person 4, payload := .body (.num 44) },
               { id := 691, kind := .key, holder := .person 4, payload := .body (.num 45) }] }
def gB11_unsignedFirstKeyStartsAtMostOneKey : Bool :=
  judge .v3 [policyOf aBase3] aBase3 b11TwoKeys != .taken
#guard gB11_unsignedFirstKeyStartsAtMostOneKey

/-! ## B12 (C14 — Laws 20, 26): Closed lane takes `.narrowing` and voices for missing ends / empty acts -/

def gB12a_closedLaneRefusesNarrowing : Bool :=
  judge .v3 b0 (stateOf ([g1] ++ x293Closed)) x293Nar != .taken
#guard gB12a_closedLaneRefusesNarrowing

def b12VoiceEndMissing : Act := voice 371 1 101 (endOf 372 (me 1) .fixed [999]) (some 100)
def b12VoiceEmpty : Act :=
  voice 373 1 101 { id := own (me 1) 374, sender := me 1, place := .fixed } (some 100)
def gB12b_closedLaneRefusesVoiceForMissingEndOrEmpty : Bool :=
  judge .v3 b0 (stateOf x293Closed) b12VoiceEndMissing != .taken &&
  judge .v3 b0 (stateOf x293Closed) b12VoiceEmpty != .taken
#guard gB12b_closedLaneRefusesVoiceForMissingEndOrEmpty

/-! ## B13 (C9 — Laws 36, 57): Act placed on part 6 narrows a right on part 5 -/

def b13CrossNarrow : Act :=
  { id := own (me 1) 385, sender := me 1, place := .part 6,
    starts := [{ id := 385, kind := .narrowing, holder := .person 4,
                 payload := .body (.right ⟨5, false, false, false⟩), src := some 301 }],
    standsOn := [101] }
def gB13_narrowingSitsOnPermissionsOwnPart : Bool :=
  (verdicts .v3 b0 lane3 [g1, b13CrossNarrow]).getLast? != some T
#guard gB13_narrowingSitsOnPermissionsOwnPart

/-! ## B14 (C3 — Laws 25, 55): `policyOf.makers` counts an ownership lend as a right to make lanes -/

def b14BaseWithOwnLend : State :=
  { aBase3 with started := aBase3.started ++
      [{ id := 400, kind := .lent, holder := .agent 9, payload := .body .none,
         place := .fixed, src := some 101, hangs := true }] }
def gB14_ownershipLendIsNotAMaker : Bool :=
  !(policyOf b14BaseWithOwnLend).makers.any (·.1 == 400)
#guard gB14_ownershipLendIsNotAMaker

/-! ## B15 (C24 — `LawsDefs` vs `Table.v3`): `takesT` omits ending a `.keyLeave` -/

def b15WithLeave : State :=
  { aBase3 with started := aBase3.started ++
      [{ id := 695, kind := .keyLeave, holder := .person 4, payload := .body .none,
         place := .person 4 }] }
def b15EndLeave : Act := endOf 696 (me 1 7 (some 11)) (.person 4) [695] []
def gB15_takesTIncludesEndKeyLeave : Bool :=
  takesT b15WithLeave b15EndLeave == true
#guard gB15_takesTIncludesEndKeyLeave

end NeonRead.BreakGuards
```

### What Lean answered (`cd proofs && lake env lean .lake/scratch/neon-read/BreakGuards.lean`, exit code 1)

```text
.lake/scratch/neon-read/BreakGuards.lean:79:0: error: Expression
  gB1_refusedDoesNotSetLane
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:105:0: error: Expression
  gB2a_makerLentInPartBreaksRevocation
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:110:0: error: Expression
  gB2b_handNotLentInPart
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:129:0: error: Expression
  gB3a_v5VoiceLetsAnotherSenderSendTAct
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:149:0: error: Expression
  gB3b_v5ExactCoverDoesNotPinNonce
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:159:0: error: Expression
  gB4a_v5RecordMatchesStartedVoiceId
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:171:0: error: Expression
  gB4b_v5TakenImpliesV3Taken
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:183:0: error: Expression
  gB5a_unnamedSeeDoesNotChangeNamesHers
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:195:0: error: Expression
  gB5b_unnamedSeeDoesNotChangeHiddenIsMissing
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:207:0: error: Expression
  gB6a_noProbeHiddenRuleViaReplaces
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:215:0: error: Expression
  gB6b_noProbeHandInPolicy
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:221:0: error: Expression
  gB6c_plainRowCannotStandOnAnothersVoice
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:253:0: error: Expression
  gB7a_narrowedReleaseRefused
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:264:0: error: Expression
  gB7b_exactReleaseDoesNotReleaseWholePart
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:278:0: error: Expression
  gB8a_excludingChallengeFromStopsWorks
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:291:0: error: Expression
  gB8b_wellBegunAnsweredChallengeStaysStopped
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:309:0: error: Expression
  gB8c_agentLentVoiceDoesNotStopOwnersClock
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:321:0: error: Expression
  gB9_policySameForCoversAgentsAndDraftMakers
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:328:0: error: Expression
  gB10_wrongLaneResendIsAnsweredAgain
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:338:0: error: Expression
  gB11_unsignedFirstKeyStartsAtMostOneKey
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:344:0: error: Expression
  gB12a_closedLaneRefusesNarrowing
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:352:0: error: Expression
  gB12b_closedLaneRefusesVoiceForMissingEndOrEmpty
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:363:0: error: Expression
  gB13_narrowingSitsOnPermissionsOwnPart
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:373:0: error: Expression
  gB14_ownershipLendIsNotAMaker
did not evaluate to `true`
.lake/scratch/neon-read/BreakGuards.lean:384:0: error: Expression
  gB15_takesTIncludesEndKeyLeave
did not evaluate to `true`
```

---

## What I did not get to

- Did not read or test the 40 changed older guards in `Pairs.lean`, `Edition2Pairs.lean`, and `LawsPairs/`, nor any files under `proofs/Machine/Proofs/` (outside the brief's read scope).
- Did not construct a formal Lean proof of `Content.code` injectivity (checked prefix-freeness by hand only).
- Did not exhaustively test `Table.page` regressions beyond `OwnerState.family` with duplicate seats (`DupSeat_family_wins_with_one_seat_voice`).

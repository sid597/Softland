# Run 5, stage 1: read of the mended core before the freeze (neon)

Read by Gemini 4 Neon (XHigh), 16 December 2026.

## Summary

- **Changes read:** `git diff af839ec6 3a9bda3b -- proofs/Machine/Core.lean proofs/Machine/LawsDefs.lean proofs/Machine/Reached.lean proofs/Machine/NextAct.lean` (4 files, +520 / -139 lines; 14 of the cause map's 15 causes, **D1 to D14**). Also read `proofs/LAWS.md` (sixth pass), `R5/cause-map.md`, `3a9bda3b:proofs/Machine/Edition4Pairs.lean`, and `R5/mend-report.md` (read only after forming an independent view and verifying breaks in Lean). Did **not** read the working tree of `Core.lean`, `LawsDefs.lean`, `Reached.lean`, or `NextAct.lean` (per the runner: D15 is being written beside this session).
- **Breaks found:** **14 distinct breaks** — **13 checked in Lean** (17 failing `#guard`s in `proofs/.lake/scratch/neon-read5/FailingGuards.lean`, all evaluated to `false` against the built `Machine.Core` of `3a9bda3b`; positive reproductions in `VerifyBreaks.lean` and `CheckD8AndExtra.lean` exit 0) and **1 worked by hand** (two missed sites in `3a9bda3b:proofs/Machine/LawsDefs.lean`, not imported because D15 was modifying `LawsDefs.lean` on disk).
- **Causes of the map left standing (worst first):**
  1. **D9 (`Start.forContent`, `payloadOk`):** K347 (`.row` holder) was never mended; `Start.forContent` erases `st.holder` whenever `st.holder == a.sender.who`, letting any stranger hijack a `.hand` (e.g. on `.signInWay`, then add a rogue sign-in way) and locking the intended recipient out of sending her own `.hand` or owner act; `payloadOk` also accepts `:system` as holder on rows, policy pieces, lane controls, and `.lane`.
  2. **D11 (`countHeld := true`):** `countFor` reads `stands`, which calls `isLatest` on `.row` slots; a hidden write by another writer into a cell of a part Person 4 cannot see drops Person 4's count from 1 to 0 and flips her verdict from `.refused .limit` to `.taken` (re-breaking both `nonInterference` and `nonInterferenceForNamesNotHidden` on a reached lane), and one writer can append unboundedly many conflicting rows into one cell under a limit of 2.
  3. **D6 (`Party.everyone`):** an agent or stored reaction can `.give` a permanent non-hanging right from `.everyone` (with `give := true`) and write directly on `.everyone` without borrowing; stored reactions share one `.everyone` limit pool and can dodge their lender's limit by prepending `.everyone`'s right in `standsOn`; a person giving from `.everyone` cannot end or see what she gave; nobody (not even the owner) can narrow `.everyone`; and `Line.rightsSeenBy` hides `.everyone` permissions from non-owners.
  4. **D7 (`usedBy`):** lending an exact-act cover immediately ends the parent and kills the lend at birth; narrowing an exact-act cover immediately ends it (breaking Law 26); and on lend ancestors `usedBy` checks `rightOn` instead of `rightNow`, leaving a part-wide permission narrowed to an exact act unended after its lend is used.
  5. **D13 (`namesSee`):** line 1171 returns `true` for every item in the line whenever `a.standsOn` contains any `.voice`, leaking existence of hidden holds, hands, and keys (`.refused .backed` vs `.refused .live`) through a single below-T voice, a dead voice (even at `T = 1`), or an owner's unrelated voice.
  6. **D1 & D2 (`startBacked`, `openOf`, `LawsDefs.takesT`):** `startBacked`'s `.making` arm omits `ln` (`makes t a started`), returning `true` for `.lane` on `{ line := .base }`; `openOf { line := .lane 5 }` returns `.base`; `LawsDefs.takesT` (at `3a9bda3b`) calls `firstSeat` on raw `a` rather than `Table.v5.idsOf a`, disagreeing with `judge .v5`. (The deploy lock itself — `State.deployOpen`, `State.firstOwner`, `Backed`, `mustSign`, `refuser` — holds against non-first-owners, lanes, `:system`, and post-sign-in-way reuse.)
  7. **D10 (`LawsDefs.inEveryLine`):** `LawsDefs.lean:213` (at `3a9bda3b`) still stamps `a.atBasePoint (runBase .v3 s h).2.length` instead of `.length - 1` (worked by hand).
  8. **D15:** not begun in `3a9bda3b` (being written in another session; unread).

---

## Row per change

| Cause | Status | Kinds of fault | Law (`proofs/LAWS.md`, sixth pass) | Summary |
|---|---|---|---|---|
| **D1** base's first acts & deploy lock (`Core.lean`, `Reached.lean`, `LawsDefs.lean`) | **Broken** (lock holds; 2 wiring faults) | Off its cause / off its law | Law 23 ("only in the base, only from the base's first owner, and only until its policy has ever held a sign-in way"), Law 16, Law 53, Law 54 | **Checked in Lean (B12, B13):** deploy lock itself blocks lanes, non-first-owners, `:system`, and post-way acts; **broken** at `Core.lean:1996` (`startBacked` `.making` calls `makes t a started` without `ln`, accepting `.lane` on `{ line := .base }`) and `LawsDefs.lean:141` (`takesT` calls `firstSeat` on raw `a`, returning `takesT = true` for a raw `Table.v5` `seatAct` that `judge .v5` takes without T). |
| **D2** `LineOf` / which line (`Core.lean`, `Reached.lean`) | **Broken** | Off its law / off its cause | Law 54 ("one hash of the sender, the lane and the value she picks") | **Checked in Lean (B12):** `Line.answer` and `Whole.empty` hold; **broken** at `Core.lean:1996` (`.making` drops `ln`) and `Core.lean:2395` (`openOf` matches `\| _, none => .base`, returning `.base` for `{ line := .lane n }`). |
| **D3** writer of an agent's bytes (`Core.lean:1025, 1977`) | **Holds** | — | Law 47 ("The writer of bytes that an agent uploaded is the person whose agent it is (law 60); of bytes that a run uploaded, the person at the root of its lend") | `writerOf` reads `si.agents` first for `.agent n` and falls back to `ofRoot` (including draft `roots`) when unregistered; `startBacked` `.upload` passes `si.agents`. (Note: under D6, an unregistered agent/reaction writing on `.everyone` produces `writerOf = .everyone`, which line 1929 refuses.) |
| **D4** closed lane takes any voice & narrowing (`Core.lean:650, 1633, 2314, 2931, 2966`) | **Holds** (blocked on `.everyone` by D6) | — | Law 20 ("A closed lane takes any voice: a voice by itself changes nothing, and the act it is for is what is judged when it lands"; "the ending or the narrowing of a permission") | `.voice` and `.narrowing` at level 0; `Lvl.named` removed; `voiceSigned` skips content read when `signFixed` is on (`mustSign` covers all fixed-path acts). Narrowing a `.everyone` permission fails because of D6 (B8). `contentLevel` remains unused in `Core.lean:2300`. |
| **D5** `:based-on` per act (`Core.lean:384, 527, 1317`, `LawsDefs.lean:403`) | **Holds** | — | Law 39 ("`:based-on` is kept on every act, and a read can give it back. It is a map from an id to a whole number and holds nothing else ... The code checks that form and holds it against nothing") | Moved from `Body.row` to `Act.basedOn : List (Id × Nat) := []`; kept in `Act.sent`, absent from `contentOf` and judge. (Model note: `c.maxAct` does not bound `basedOn.length`, and `List (Id × Nat)` does not enforce unique keys — same simplification as `os.seats` and `State.reached`.) |
| **D6** `Party.everyone` (`Core.lean:119, 999, 1050, 1059, 1145, 1172, 1929, 1940, 1949, 2049`) | **Broken** | Road opened / off its law / special case | Law 24 ("Nobody raises her own standing ... only an owner gives to everyone"), Law 25 ("Agents, runs and stored reactions only borrow. What a borrower passes on is lent from her borrow"), Law 26 ("Narrowing is not ending"), Law 28 ("can be ended by its holder, by its giver while the permission she gave it from still stands ... The same four can see it"), Law 43, Law 44 ("no shared pool exists that one party can drain for the others") | **Checked in Lean (B6, B7, B8):** `Edition4Pairs.line7Red` only tests giving `see` (`write := false, give := false`). With `give := true`, an agent/reaction creates a permanent `.given` right from `.everyone`, and a person giving from `.everyone` cannot end or see it. With `write := true`, agents and reactions write on `.everyone` without borrowing, reactions share one `.everyone` limit pool, and a reaction dodges its lender's limit by listing `.everyone` first in `standsOn`. Nobody (not even the owner) can narrow `.everyone`, and `Line.rightsSeenBy` omits `.everyone`. |
| **D7** `usedBy` for voices and exact-act covers (`Core.lean:2516, 2547`) | **Broken** | Off its law / special case | Law 26 ("Narrowing is not ending"), Law 25, Law 29, Law 53 ("A voice is used up by the one act it lets through, whoever sends that act") | **Checked in Lean (B9, B10):** voices are used up on take (broken separately by D9's `Start.forContent`). For exact-act covers, `Edition4Pairs.coverUsedRed` tests only an unlent, unnarrowed direct write: `usedBy` ends any `st.src` in `standsOn` with `rightNow = .exact`, so **lending** an exact cover kills the lend at birth and **narrowing** an exact cover ends it; on lend ancestors line 2532 reads `rightOn` instead of `rightNow`, leaving a part-wide permission narrowed to an exact act unended when its lend is used. |
| **D8** `lanesPace` and `doorDistances` (`Core.lean:276, 392, 1821, 2104, 2687, 2971`, `LawsDefs.lean:71`, `Reached.lean:146`) | **Holds** (0 guards in `Edition4Pairs`; shares `:system`-holder gap) | — | Law 9, Law 55 ("by a number in the base's policy"), Law 58 ("The distances are data") | **Checked in Lean (`CheckD8AndExtra.lean`):** both kinds sit in `.policy`, take T or a hand, populate `policyOf`, and reject mismatched payloads. Shares `payloadOk`'s omission of `st.holder != .system` (tracked under D9/B3). No guard in `Edition4Pairs.lean`. |
| **D9** `Start.forContent` & `payloadOk` (`Core.lean:1371, 1380, 1758, 1794, 1813`) | **Broken** | Road opened / off its law / cause left standing | Law 53 ("A voice ... says what she agrees to ... A voice is used up by the one act it lets through, whoever sends that act"), Law 22 ("handing of a piece of it takes T"), Law 23 ("`:system` owns nothing and holds nothing") | **Checked in Lean (B1, B2, B3):** (1) `Start.forContent` rewrites `st.holder` to `.system` for **every** kind when `st.holder == a.sender.who`: a stranger steals a `.hand` on `.signInWay` drafted by Owner 1 for herself and adds rogue sign-in way 99; (2) when drafted by Owner 1 for Person 4, Person 4 herself is refused `.live` on her own `.hand` and on an owner act adding her; (3) K347 was completely omitted (`payloadOk` line 1758 still has `\| .row, .body (.row _ _) => true`), accepting `.person 9` and `:system` as row holders (and policy/control/lane kinds also accept `:system`). `.names` rejection in `payloadOk` lines 1794, 1813-1819 holds. Zero guards in `Edition4Pairs.lean`. |
| **D10** base act stamped at `b.length - 1` (`Core.lean:2718`, `NextAct.lean:14`) | **Broken** (in `LawsDefs.lean:213` only) | Off its cause | Law 5 ("It stamps only a base point that exists"), Law 7 | `baseStep` and `NextAct.lean` hold. **Worked by hand (B14):** `LawsDefs.lean:213` (`inEveryLine`) still stamps `a.atBasePoint (runBase .v3 s h).2.length` instead of `.length - 1` (and `Reached.lean:126` comment still says `b.length`). |
| **D11** limit counts what stands & `Kind.counted` (`Core.lean:2266, 2986`) | **Broken** | Road opened / off its law / special case | Law 1 ("A line only grows"), Law 19, Law 35, Law 36, Law 39 ("Without `:replaces`, both writes are kept and the conflict is raised"), Law 43, Law 50, Law 51 | **Checked in Lean (B4, B5); worked by hand (B14):** `refuser` counting `st.kind.counted` holds. Setting `countHeld := true` makes `countFor` call `stands`, which calls `isLatest` on `.row` slots: (1) a hidden row by Person 2 in cell `(1, 1)` drops Person 4's count from 1 to 0, flipping Person 4's verdict on cell `(1, 2)` from `R .limit` to `T` on a reached lane (breaking non-interference!); (2) under limit 2, Person 4 appends 5 conflicting rows into cell `(1, 1)` (all taken). Also `LawsDefs.lean:395` (`Line.countedTo`) still counts lifetime starts (worked by hand). |
| **D12** who reads a receipt (`Core.lean:2758, 2772`) | **Holds** | — | Law 40 ("A refused act is read by its sender, the lane's owners and, for an agent's act, the person whose agent it is (law 60), and by nobody else") | `Line.seenBy` and `Line.seenByParty` restrict the `j.root` branch to `.agent _`, stopping lenders from reading a stored reaction's receipts while preserving owner, sender, and agent-owner access. (Its goal of turning section U's two `_false` theorems is undone by D11's B4.) |
| **D13** `namesSee` (`Core.lean:1164, 1196, 1201, 2475`) | **Broken** | Road opened / off its law / special case | Law 59 ("A verdict reads her standing from those ids and nowhere else ... An act that names an item that is not hers is refused in the same words as one that names an item that is not there, so a refusal never says that another's item exists") | **Checked in Lean (B11):** `Edition4Pairs.k338Red` tests only an act without voices. Line 1171 (`a.standsOn.any (fun i => (find s.started i).any (fun x => x.kind == .voice))`) grants global visibility whenever any voice is in `standsOn`, returning `.refused .backed` (exists) vs `.refused .live` (missing) to a non-owner citing one below-T voice or a dead voice (even at `T = 1`), and to an owner citing an unrelated voice without her ownership. |
| **D14** silence clock reads sender (`Core.lean:1466, 1488, 1518`) | **Holds** | — | Law 21 ("Any taken act of hers on the fixed path stops the clock") | `stoppedBySent` matches `e.who == .person p` (not item holder); `timedOut` limits holder-based fallback to items present before the first `sent` entry (`begun`). In any reached base or lane, no fixed-path item precedes the first `sent` entry, so `begun` never fires on fixed-path items. |
| **D15** shared definitions (`LawsDefs.lean`, `Reached.lean`) | **Not in `3a9bda3b`** | Cause left standing in `3a9bda3b` | Laws 3, 46–48, 59 | Not started in `3a9bda3b`; being written beside this session and unread per the runner. |

---

## Breaks in detail

### B1 (D9) — Stranger hijacks a `.hand` via `Start.forContent` and takes control of `.signInWay` [**Checked in Lean**]

- **Law:** Law 53 ("A voice is an act of its own, by one owner. It lands before the act it is for, and says what she agrees to: which act, with what content. ... A voice is used up by the one act it lets through, whoever sends that act"); Law 22 ("A change to the base's policy (law 9) takes T, in the code, unless by T the base's owners handed that piece to someone").
- **Where the Lean parts from the law (`Core.lean:1371-1380`):**
  ```lean
  def Start.forContent (a : Act) (st : Start) : Start :=
    if st.holder == a.sender.who then { st with holder := .system } else st
  ```
  `Start.forContent` strips `st.holder` on **every** start kind whenever `st.holder == a.sender.who`, not just on `.ownerState` (whose holder is fixed to `a.sender.who` for the silence clock). For a `.hand` (or `.keyLeave`, `.given`, `.lent`, `.maker`, `.vault`, `.key`), `st.holder` is the **recipient** — part of what the owners agreed to.
- **History (`readNeon5_d9_handHijack`):** In `base2` (Owners 1 & 2, `T = 2`), Owner 1 drafts `handTo (me 1) 500 (.person 1) .signInWay` (`sender = holder = .person 1`, so `Start.forContent` writes `holder := .system`). Owners 1 and 2 post voices `d9V1`, `d9V2`. Stranger Person 4 sends `handTo (me 4) 503 (.person 4) .signInWay [v1, v2]`: because `sender = holder = .person 4`, `Start.forContent` also writes `holder := .system`, so `contentOf` matches both voices. The act is **taken**, Person 4 holds the `.hand` on `.signInWay`, and in `CheckD8AndExtra.lean` (`b1EndToEnd`) Person 4 immediately adds rogue sign-in way `99` (`[T, T, T, T]`, `ways.contains 99 == true`).

### B2 (D9) — Intended recipient is locked out of sending the act agreed to for her [**Checked in Lean**]

- **Law:** Law 53 ("A voice is used up by the one act it lets through, whoever sends that act").
- **Where the Lean parts from the law (`Core.lean:1371-1380`):** The symmetric failure of `Start.forContent`: `contentOf a` still depends on `a.sender.who`. Whenever `target` is drafted with `sender ≠ holder` (for example Owner 1 drafting a `.hand` to Person 4, as in `Edition4Pairs.m5Hand`, or Owner 1 drafting an owner act adding Person 4), `contentOf target` keeps `holder := .person 4`. When **Person 4 herself** sends the exact same act, `st.holder == a.sender.who` fires and rewrites `holder` to `.system`, so her act's `contentOf` no longer matches the voices.
- **History (`readNeon5_d9_recipientLockedOut`):**
  - On `base2`, Owners 1 & 2 post voices for `handTo (me 1) 510 (.person 4) .cap`. Owner 2 sending it is **taken** (`[T, T, T]`), while Person 4 sending it is **refused `.live`** (`[T, T, R .live]`).
  - On `lane3`, Owners 1 & 2 post voices for `d9Add4 (me 1) 520` (adding Person 4 as an owner). Owner 2 sending it is **taken** (`[T, T, T]`), while Person 4 sending it is **refused `.live`** (`[T, T, R .live]`).

### B3 (D9) — K347 left standing (`.row` accepts any holder), and `:system` accepted as holder [**Checked in Lean**]

- **Law:** `cause-map.md` D9 ("`payloadOk` takes a row of any holder (`:1642`; **[Lean]**, item 3): a row's holder is its sender"); Law 23 ("`:system` owns nothing and holds nothing").
- **Where the Lean parts from the law (`Core.lean:1758, 1776-1784, 1815, 1821-1822`):**
  ```lean
  | .row, .body (.row _ _) => true
  ```
  K347 was never added to `payloadOk`. Person 1 can write a `.row` held by `.person 9` (which `seesItem` and `namesSee` then let Person 9 see without `see` on the part) or held by `.system`. Moreover, `.rule`, `.globalRule`, `.limit`, `.cap`, `.lendMax`, `.lanesBy`, `.setting`, `.signInWay`, `.lane`, `.lanesPace`, and `.doorDistances` never check `st.holder != .system`; combined with `Start.forContent`'s comment assuming "`:system` holds nothing (law 23), so no start held by anyone else is written so", Person 4 can land a `.signInWay` (or `.lanesPace`) held by `.system` under Owners 1 & 2's voices (verified in `VerifyBreaks.lean` `b3SysBase` and `CheckD8AndExtra.lean` `d8SysPace`).
- **History (`readNeon5_d9_k347RowHolder`):** Owner 1 writes a `.row` on part 5 with `holder := .person 9` and another with `holder := .system`: both are **taken** (`[T, T]`).

### B4 (D11) — `countHeld := true` breaks non-interference on a reached lane [**Checked in Lean**]

- **Law:** Law 35, Law 36, Law 40, Law 43 ("A lender learns nothing of a borrower's writes in a part she cannot see"), and section U (`nonInterference`, `nonInterferenceForNamesNotHidden`).
- **Where the Lean parts from the law (`Core.lean:2363-2369, 906-911, 2986`):**
  ```lean
  def countFor ... :=
    (s.started.filter (fun it =>
      it.place == a.place && it.kind.counted && it.root == root &&
      (!t.countHeld || stands s.started s.ended it.id))).length
  ```
  With `Table.v3.countHeld := true`, `countFor` filters every counted item through `stands`. For a `.row`, `it.slot.isSome` is `true`, so `stands` calls `isLatest s.started it` (`Core.lean:910`), which checks whether `it` is the single last row in its cell across **all** writers. Therefore, another writer appending a hidden row to cell `(1, 1)` turns `isLatest` on Person 4's row in cell `(1, 1)` from `true` to `false`, dropping Person 4's `countFor` from `1` to `0`.
- **History (`readNeon5_d11_nonInterference`):** Starting from `{ line := .base }` (`firstActs`, signing in persons 1, 2, 4) and `{ line := .lane 5 }`, Owner 1 makes lane 5, gives Person 4 and Person 2 `write` only (no `see`) on part 5, and sets `limit := 1` on part 5. Person 4 writes a row into cell `(1, 1)`.
  - Without Person 2's row: Person 4's row into cell `(1, 2)` gets **`.refused .limit`**.
  - After Person 2 writes a hidden row into cell `(1, 1)` (Person 4 cannot see part 5; `lPreA.seenBy 4 == lPreB.seenBy 4` verified in `CheckD8AndExtra.lean`): Person 4's row into cell `(1, 2)` is **`.taken`**.
  This directly re-breaks both `nonInterference` and `nonInterferenceForNamesNotHidden` that D12 was meant to turn.

### B5 (D11) — Unlimited conflicting writes into one cell under a limit of 2 [**Checked in Lean**]

- **Law:** Law 1 ("A line only grows. An act in a line is never erased"), Law 39 ("Without `:replaces`, both writes are kept and the conflict is raised"), Law 50.
- **Where the Lean parts from the law (`Core.lean:910, 2369, 2986`):** Because `stands` uses `isLatest` on `.row` items, at most **one** row in a cell is ever counted, even when every row in the cell is an unreplaced conflicting write (kept forever by Law 1 and live under `liveRows` by Law 39).
- **History (`readNeon5_d11_unlimitedCellWrites`):** Part 5 has `limit := 2`. Person 4 writes 3 (and in `VerifyBreaks.lean`, 5) unreplaced rows into cell `(1, 1)` in sequence: every write keeps `v.count = 1`, so `1 + 1 ≤ 2` holds forever and **all 5 are taken**. (With two writers ping-ponging into cell `(1, 1)`, the same happens under `limit := 1`.)

### B6 (D6) — Agents/reactions `.give` permanent rights from `.everyone`; persons giving from `.everyone` cannot end or see them [**Checked in Lean**]

- **Law:** Law 25 ("Agents, runs and stored reactions only borrow. What a borrower passes on is lent from her borrow"); Law 24 ("Nobody raises her own standing"); Law 28 ("A permission can be ended by its holder, by its giver while the permission she gave it from still stands ... The same four can see it").
- **Where the Lean parts from the law (`Core.lean:999-1001, 1934-1937, 1838-1840, 2812-2813`):**
  `stood` includes items with `it.holder == .everyone` for **every** sender, and `startBacked`'s `.give` `.person _` arm checks only `!it.hangs && s.give && r.within s && ownerGives it` — unlike `.lend` (line 1949), it does **not** exclude `it.holder == .everyone` and does not require the sender to be a person. When an owner gives a right with `give := true` to `.everyone`:
  1. An agent (or stored reaction) with **no lend at all** can `.give` a permanent, non-hanging `.given` permission to Person 2; when the owner ends `.everyone`'s permission, Person 2's `.given` permission still stands and writes rows (`VerifyBreaks.lean` B4: `[T, T, T, T]`).
  2. When Person 4 gives to Person 2 from `.everyone`, `endBacked` `.giverById` (`:1840`), `namesSee` (`:1175`), `seesItem` (`:1062`), and `Line.rightsSeenBy` (`:2813`) all check `x.holder == who`, which is `false` for `.everyone`: Person 4 is refused `.live` when ending what she gave, and `Line.rightsSeenBy` omits it while `.everyone` still stands.
- **Histories:** `readNeon5_d6_agentGiveFromEveryone`, `readNeon5_d6_giverFromEveryoneCannotEnd`.

### B7 (D6) — Agents and stored reactions write on `.everyone` without borrowing; shared reaction pool and limit evasion [**Checked in Lean**]

- **Law:** Law 25 ("Agents, runs and stored reactions only borrow"); Law 43 ("What a person's agents, runs and stored reactions do counts against her, per part ... for a run or a stored reaction, the person at the root of its lend"); Law 44 ("no shared pool exists that one party can drain for the others").
- **Where the Lean parts from the law (`Core.lean:999-1001, 1015-1016, 1145`):**
  Because `stood` and `liveWith` accept `it.holder == .everyone` for non-person senders:
  1. Agent `⟨4, 9⟩` with no lend writes directly into part 5 standing on `.everyone`'s write right (`readNeon5_d6_agentWritesOnEveryone`).
  2. For a stored reaction, `actRoot` (`:1015-1016`) takes `rootHolder` of `(stood a started).head?`. On `.everyone`'s right, `rootHolder` is `some .everyone`: `.reaction 1` writing on `.everyone` under `limit := 1` fills `.everyone`'s count and causes `.reaction 2` to be refused `.limit` (`readNeon5_d6_reactionSharedPool` — the exact shared pool `cause-map.md` section 6 item 1 aimed to forbid!).
  3. Worse, `.reaction 1` writing through Person 4's real lend `d6LRxId` (while Person 4 is at 1/1 under `limit := 1`) is refused `.limit` with `standsOn := [d6LRxId]`, but **taken** with `standsOn := [d6WId, d6LRxId]`, because `actRoot` reads `d6WId` first and charges `.everyone` instead of `.person 4` (`readNeon5_d6_reactionLimitDodge`).

### B8 (D6) — Nobody (not even an owner) can narrow a permission given to `.everyone`, and `Line.rightsSeenBy` hides it [**Checked in Lean**]

- **Law:** Law 20 ("the ending or the narrowing of a permission"), Law 26 ("Narrowing is not ending: a narrowed permission keeps its id"), Law 28.
- **Where the Lean parts from the law (`Core.lean:1771, 1929, 2811`):**
  - `payloadOk` (`:1771`) requires a `.narrowing` start to carry `it.holder == st.holder`, forcing `st.holder = .everyone` when narrowing a `.everyone` permission.
  - `startBacked` (`:1929`) requires `(st.holder != .everyone || st.kind == .given)`, which unconditionally rejects `st.kind == .narrowing` with `st.holder == .everyone`. Even the owner who gave the right gets `.refused .backed`.
  - `Line.rightsSeenBy` (`:2811`) was not updated with `|| it.holder == .everyone`, disagreeing with `seesItem` (`:1059`) and `namesSee` (`:1172`): a non-owner cannot read `.everyone`'s permission id from `rightsSeenBy` to name it in `standsOn` (Law 59).
- **History (`readNeon5_d6_cannotNarrowEveryone`):** Owner 1 gives `see+write+give` to `.everyone`, then tries to narrow it to `see` only (`[T, R .backed]`), and `rightsSeenBy (.person 4)` does not contain it.

### B9 (D7) — Lending or narrowing an exact-act cover immediately ends it [**Checked in Lean**]

- **Law:** Law 26 ("Narrowing is not ending: a narrowed permission keeps its id, and what was lent from it stays, capped to what is left (law 25)"); Law 25; Law 29.
- **Where the Lean parts from the law (`Core.lean:2522-2535`):**
  ```lean
  let covers := ((a.starts.filterMap (·.src)).filter (fun i => a.standsOn.contains i)).flatMap ...
  ```
  `usedBy` inspects **every** start's `src` that appears in `a.standsOn`, without checking that the start actually executed the covered act (e.g. `st.kind == .row` where `r.reaches a` was used).
  1. When Person 4 **lends** an exact-act cover `d7ExId` to her agent, `st.src = some d7ExId` is in `a.standsOn`, so `usedBy` ends `d7ExId` when the lend lands. Because the lend hangs on `d7ExId`, the lend is dead on arrival (`[T, T, R .live]`).
  2. When Person 4 **narrows** `d7ExId` (dropping `see`), `st.src = some d7ExId` is in `a.standsOn`, so `usedBy` ends `d7ExId` on the narrowing (`[T, T, R .live]`), directly violating Law 26 ("Narrowing is not ending").
- **History (`readNeon5_d7_lendAndNarrowKillExactCover`):** Both lending and narrowing an exact-act cover put `d7ExId` into `state.ended` before the covered act is ever executed.

### B10 (D7) — `usedBy` checks `rightOn` instead of `rightNow` on lend ancestors [**Checked in Lean**]

- **Law:** Law 25, Law 26, Law 29, and `cause-map.md` D7 ("each right above it in its chain of lends whose cover is that exact act").
- **Where the Lean parts from the law (`Core.lean:2530-2532`):**
  ```lean
  i :: (ancestors s.started true (s.started.length + 1) i).filter (fun j =>
    (find s.started j).any (fun x =>
      (rightOn x a.place).any (fun xr => xr.covers == r.covers)))
  ```
  Line 2532 calls `rightOn x a.place` (the unnarrowed original cover) instead of `rightNow s.started x a.place` (or `narrowedTo`).
- **History (`readNeon5_d7_narrowedParentNotEnded`):** Owner 1 gives Person 4 a part-wide right `d7PId`; Person 4 lends `d7L1` covering one exact act to her agent, then narrows `d7PId` itself to that exact act. When the agent executes the act using `d7L1`, `d7L1` is ended, while `d7PId` — whose `rightNow` is that exact cover — stays unended (`!ended.contains d7PId`), still counting against Person 4's limit and standing as an unspent exact cover.

### B11 (D13) — `namesSee` blindly trusts any `.voice` in `a.standsOn`, leaking hidden items [**Checked in Lean**]

- **Law:** Law 59 ("A verdict reads her standing from those ids and nowhere else ... An act that names an item that is not hers is refused in the same words as one that names an item that is not there, so a refusal never says that another's item exists").
- **Where the Lean parts from the law (`Core.lean:1171`):**
  ```lean
  a.standsOn.any (fun i => (find s.started i).any (fun x => x.kind == .voice)) ||
  ```
  `namesSee` grants visibility over **every** item in the state if `a.standsOn` contains any `.voice` item — without checking that the voices reach T (`tBacked`), that the voice is alive under the current owner state, or (for an owner's own voice, which `judge:2468` exempts from content matching) that the voice even agrees to `a`.
- **Histories:**
  1. `readNeon5_d13_voiceLeaksHiddenItems`: on `lane3` (`T = 2`), Owner 1 posts **one** voice `d13OneVoice` (weight 1 < T) agreeing to `d13EndHold`. Non-owner Person 4 (no `see` on part 5) sends `d13EndHold [d13V1Id]`: gets **`R .backed`** when Owner 1's hold exists vs **`R .live`** when it does not.
  2. `readNeon5_d13_deadAndUnrelatedVoiceLeak`:
     - Even with **`T = 1`** (`d13Base1`), once an owner act replaces `os0` with `os1` (keeping seat `101` live), `d13OneVoice` is a **dead voice** (`under = some 100 != os1`), yet still stands in `s.started`/`s.ended`: Person 4 probing with `[d13V1Id]` gets **`R .backed`** when the hold exists vs **`R .live`** when it does not.
     - On `base2`, Owner 1 (not naming her ownership `101`, naming only an **unrelated** voice `d13UnrelV` for `.lendMax`) probes whether Person 4 holds a `.hand` on `.cap`: gets **`R .backed`** when the hand exists vs **`R .live`** when it does not.

### B12 (D1 / D2) — `startBacked` `.making` omits `ln`; `openOf` returns `.base` for an empty `.lane n` [**Checked in Lean**]

- **Law:** `cause-map.md` D1 & D2 ("`inBase`, `openFor`, `makes`, `mustSign`, `voiceSigned` read which line it is (D2), not `isBase`/`unmade`: the base is unmade until act 2").
- **Where the Lean parts from the law (`Core.lean:1996, 2395`):**
  - Line 1996 (`startBacked` `.making`): `makes t a started && ...` omits `ln`, defaulting `ln := .notSaid`. On `{ line := .base }` (`started = []`), `unmade [] .notSaid` is `true`, so `startBacked` returns `true` for starting a `.lane` in the base (masked in `judge` on `.v3`/`.v5` only because the accompanying `.ownerState` start's `birth` does pass `ln`, and `firstSeat` requires `a.starts.length == 2`; breaks `startBacked` / `Contract.lean` `starterOk_making`).
  - Line 2395 (`openOf`): `| _, none => .base` matches `.lane n, none`, returning `.base` for `{ line := .lane 5 }` whenever `lanesAreMade` is off or `openOf` is called directly.
- **Check (`readNeon5_d1d2_makingAndOpenOf`):** Both fail on `3a9bda3b`.

### B13 (D1) — `LawsDefs.takesT` calls `firstSeat` on raw `a`, disagreeing with `judge .v5` [**Checked in Lean**]

- **Law:** Laws 16, 23, 53, 54 (`Table.v5` rewrites started item ids via `t.idsOf a₀` before judging).
- **Where the Lean parts from the law (`LawsDefs.lean:140-141` at `3a9bda3b`):**
  ```lean
  (a.starts.any (fun st => st.kind == .ownerState) && !makes .v3 a s.started s.line &&
    !firstSeat (({} : SignIns).atDeploy s) a s.started) ||
  ```
  `firstSeat` (`Core.lean:1880`) checks `os.seats.map (·.id) == [o.id]`, making it the only clause of `takesT` that inspects a start's `id`. Under `Table.v5`, `judge` runs `t.idsOf a₀` first (replacing `o.id` with `⟨a.id, 0⟩`), whereas `LawsDefs.takesT` runs `firstSeat` on raw `a`.
- **History (`readNeon5_d1_firstSeatRawIds`):** After `fk1`, Person 1 sends `d1SeatRaw` with placeholder `id := 999` on its `.ownership` start while `os.seats` carries the made id `⟨p1 2, 0⟩`. `runBase .v5 { line := .base } [fk1, d1SeatRaw]` returns **`[T, T]`** (taken without voices!), while `firstSeat (({} : SignIns).atDeploy s) d1SeatRaw s.started` evaluates to **`false`** (so `takesT s d1SeatRaw` evaluates to `true`).

### B14 (D10 & D11) — `LawsDefs.inEveryLine` still stamps `b.length` and `Line.countedTo` still counts lifetime starts [**Worked by hand**]

- **Evidence (from `git show 3a9bda3b:proofs/Machine/LawsDefs.lean`; not run in Lean because `LawsDefs.lean` is being edited on disk for D15):**
  1. `LawsDefs.lean:213`: `inEveryLine` still applies `a.atBasePoint (runBase .v3 s h).2.length` instead of `(runBase .v3 s h).2.length - 1`, disagreeing with D10's `baseStep` (`Core.lean:2719`) and `nextActAt` (`NextAct.lean:14`). (`Reached.lean:126` docstring also still says `b.length`.)
  2. `LawsDefs.lean:395-398`: `Line.countedTo` still sums every taken act's `Kind.counted` starts in `l.record` (a lifetime count), disagreeing with D11's `countHeld := true` (`Core.lean:2986`) once any permission is ended or row replaced.

---

## Scratch file and Lean output

All 17 failing `#guard`s were run from `proofs/` with `lake env lean .lake/scratch/neon-read5/FailingGuards.lean` against the built `Machine.Core` of `3a9bda3b` (importing `Machine.Core` only, so D15's working-tree files are never touched).

### `proofs/.lake/scratch/neon-read5/FailingGuards.lean`

```lean
import Machine.Core

/-!
Failing `#guard`s for the breaks found in edition 4 (`3a9bda3b`).
Every `#guard` here states what `proofs/LAWS.md` (sixth pass) requires
and FAILS on the mended `Machine.Core` as committed at `3a9bda3b`.
-/

namespace NeonRead5Guards

open Machine

def T : Verdict := .taken
def R (w : Why) : Verdict := .refused w

def me (p : Nat) (v : Nat := 7) (k : Option Nat := none) : Sender :=
  { who := .person p, verifier := v, key := k }

def ag (p a : Nat) (v : Nat := 7) : Sender :=
  { who := .agent ⟨p, a⟩, verifier := v }

def rx (n : Nat) : Sender := { who := .reaction n }
def pid (who : Party) (lane v : Nat) : ActId := .picked who lane v
def mid (who : Party) (lane v : Nat) (idx : Nat := 0) : Id := ⟨pid who lane v, idx⟩

def pol0 : Policy :=
  { ways := [7],
    keys := [(1, 11), (2, 22), (3, 33), (4, 44)],
    signedIn := [1, 2, 3, 4],
    agents := [(⟨4, 9⟩, 4)] }

def b0 : BaseRecord := [pol0]

def lane3 : State :=
  { State.lane [⟨101, 1, 1⟩, ⟨102, 2, 1⟩, ⟨103, 3, 1⟩] 2 100 200 with line := .lane 5 }

def base2 : State :=
  { State.base3 [⟨101, 1, 1⟩, ⟨102, 2, 1⟩] 2 100 [(90, 7)]
      [(91, 1, 11), (92, 2, 22), (93, 4, 44)] [(94, 1), (95, 2), (96, 4)] with
    line := .base }

def giveAct (s : Sender) (ln v : Nat) (src : Id) (holder : Party) (r : Right) : Act :=
  let i := pid s.who ln v
  { id := i, sender := s, place := .part r.part,
    starts := [{ id := ⟨i, 0⟩, kind := .given, holder := holder, payload := .body (.right r),
                 src := some src }],
    standsOn := [src] }

def lendAct (s : Sender) (ln v : Nat) (src : Id) (holder : Party) (r : Right) : Act :=
  let i := pid s.who ln v
  { id := i, sender := s, place := .part r.part,
    starts := [{ id := ⟨i, 0⟩, kind := .lent, holder := holder, payload := .body (.right r),
                 src := some src, hangs := true }],
    standsOn := [src] }

def narrowAct (s : Sender) (ln v : Nat) (src : Id) (holder : Party) (r : Right)
    (on : List Id) : Act :=
  let i := pid s.who ln v
  { id := i, sender := s, place := .part r.part,
    starts := [{ id := ⟨i, 0⟩, kind := .narrowing, holder := holder, payload := .body (.right r),
                 src := some src }],
    standsOn := on }

def rowAct (s : Sender) (ln v part cell : Nat) (src : Id) (val : Nat := 1)
    (holder : Option Party := none) (extraOn : List Id := []) : Act :=
  let i := pid s.who ln v
  { id := i, sender := s, place := .part part,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := holder.getD s.who,
                 payload := .body (.row (.value val)), slot := some (1, cell), src := some src }],
    standsOn := extraOn ++ [src] }

def limAct (s : Sender) (ln v part n : Nat) (src : Id := 101) : Act :=
  let i := pid s.who ln v
  { id := i, sender := s, place := .part part,
    starts := [{ id := ⟨i, 0⟩, kind := .limit, holder := s.who,
                 payload := .body (.num n), slot := some (0, 0) }],
    standsOn := [src] }

def endAct (s : Sender) (ln v : Nat) (pl : Place) (es on : List Id) : Act :=
  { id := pid s.who ln v, sender := s, place := pl, ends := es, standsOn := on }

def voiceAct (s : Sender) (ln v : Nat) (seat osId : Id) (target : Act) : Act :=
  let i := pid s.who ln v
  { id := i, sender := s, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .voice, holder := s.who,
                 payload := .names (contentOf target) (some osId), src := some seat,
                 hangs := true }],
    standsOn := [seat] }

def handTo (s : Sender) (v : Nat) (holder : Party) (k : Kind) (vs : List Id := []) : Act :=
  let i := pid s.who 0 v
  { id := i, sender := s, place := .policy,
    starts := [{ id := ⟨i, 0⟩, kind := .hand, holder := holder, payload := .body (.piece k) }],
    standsOn := vs }

/-! ## 1. D9 (Laws 22, 53): Stranger hijacks a `.hand` via `Start.forContent` -/
def d9Target := handTo (me 1) 500 (.person 1) .signInWay
def d9V1 := voiceAct (me 1 7 (some 11)) 0 501 101 100 d9Target
def d9V2 := voiceAct (me 2 7 (some 22)) 0 502 102 100 d9Target
def d9Steal := handTo (me 4) 503 (.person 4) .signInWay [mid (.person 1) 0 501, mid (.person 2) 0 502]
def readNeon5_d9_handHijack : Bool :=
  (runBase .v5 base2 [d9V1, d9V2, d9Steal]).1.verdicts.getLast? != some T
#guard readNeon5_d9_handHijack

/-! ## 2. D9 (Law 53): Recipient cannot send the act agreed to for her ("whoever sends that act") -/
def d9Hand4Target := handTo (me 1) 510 (.person 4) .cap
def d9HV1 := voiceAct (me 1 7 (some 11)) 0 511 101 100 d9Hand4Target
def d9HV2 := voiceAct (me 2 7 (some 22)) 0 512 102 100 d9Hand4Target
def d9Hand4By4 := handTo (me 4) 513 (.person 4) .cap [mid (.person 1) 0 511, mid (.person 2) 0 512]
def d9Add4 (s : Sender) (v : Nat) (vs : List Id := []) : Act :=
  let i := pid s.who 5 v
  let os' : OwnerState := { seats := [⟨101, 1, 1⟩, ⟨102, 2, 1⟩, ⟨103, 3, 1⟩, ⟨⟨i, 0⟩, 4, 1⟩], T := 2 }
  { id := i, sender := s, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .ownership, holder := .person 4, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownerState, holder := s.who,
                 payload := .body (.owners os'), slot := some (0, 0), replaces := some 100 }],
    standsOn := 100 :: vs }
def d9OaV1 := voiceAct (me 1) 5 521 101 100 (d9Add4 (me 1) 520)
def d9OaV2 := voiceAct (me 2) 5 522 102 100 (d9Add4 (me 1) 520)
def d9OaVs := [mid (.person 1) 5 521, mid (.person 2) 5 522]
def readNeon5_d9_recipientLockedOut : Bool :=
  (runBase .v5 base2 [d9HV1, d9HV2, d9Hand4By4]).1.verdicts == [T, T, T] &&
  (run .v5 b0 lane3 [d9OaV1, d9OaV2, d9Add4 (me 4) 523 d9OaVs]).verdicts == [T, T, T]
#guard readNeon5_d9_recipientLockedOut

/-! ## 3. D9 (K347 left standing, Law 23): `.row` takes any holder; policy/row kinds accept `:system` -/
def d9Row9 := rowAct (me 1) 5 530 5 1 101 1 (some (.person 9))
def d9RowSys := rowAct (me 1) 5 531 5 2 101 1 (some .system)
def readNeon5_d9_k347RowHolder : Bool :=
  (run .v5 b0 lane3 [d9Row9]).verdicts != [T] &&
  (run .v5 b0 lane3 [d9RowSys]).verdicts != [T]
#guard readNeon5_d9_k347RowHolder

/-! ## 4. D11 (Laws 35, 36, 40, 43, 50): `countHeld := true` breaks non-interference on a reached lane -/
def atDep (k : Option Nat := none) : Sender := { who := .person 1, key := k, deploy := true }
def p1 (v : Nat) : ActId := .picked (.person 1) 0 v
def fk1 : Act :=
  { id := p1 1, sender := atDep, place := .person 1,
    starts := [{ id := ⟨p1 1, 0⟩, kind := .key, holder := .person 1, payload := .body (.num 11) }] }
def s1 : Act :=
  { id := p1 2, sender := atDep (some 11), place := .fixed,
    starts := [{ id := ⟨p1 2, 0⟩, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := ⟨p1 2, 1⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨⟨p1 2, 0⟩, 1, 1⟩], T := 1, signatures := true }),
                 slot := some (0, 0) }] }
def w7 (vs : List Id) : Act :=
  { id := p1 4, sender := atDep, place := .policy,
    starts := [{ id := ⟨p1 4, 0⟩, kind := .signInWay, holder := .person 1, payload := .body (.num 7) }],
    standsOn := vs }
def vw7 := voiceAct (atDep (some 11)) 0 3 ⟨p1 2, 0⟩ ⟨p1 2, 1⟩ (w7 [])
def door (p v : Nat) : Act :=
  let i : ActId := .picked .system 0 v
  { id := i, sender := { who := .system, verifier := 7 }, place := .person p,
    starts := [{ id := ⟨i, 0⟩, kind := .vault, holder := .person p, payload := .body .none }] }
def bReached : BaseRecord :=
  (runBase .v5 { line := .base } [fk1, s1, vw7, w7 [⟨p1 3, 0⟩], door 1 5, door 2 6, door 4 7]).2
def mkLane5 : Act :=
  let i := pid (.person 1) 5 10
  { id := i, sender := me 1, place := .fixed, stamp := { base := 5 },
    starts := [{ id := ⟨i, 0⟩, kind := .lane, holder := .person 1, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := ⟨i, 2⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨⟨i, 1⟩, 1, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }
def own1 : Id := mid (.person 1) 5 10 1
def niGive4 := { giveAct (me 1) 5 11 own1 (.person 4) ⟨5, false, true, false⟩ with stamp := { base := 5 } }
def niGive2 := { giveAct (me 1) 5 12 own1 (.person 2) ⟨5, false, true, false⟩ with stamp := { base := 5 } }
def niLim1 := { limAct (me 1) 5 13 5 1 own1 with stamp := { base := 5 } }
def niP4R1 := { rowAct (me 4) 5 14 5 1 (mid (.person 1) 5 11) 10 with stamp := { base := 5 } }
def niP2Hid := { rowAct (me 2) 5 15 5 1 (mid (.person 1) 5 12) 20 with stamp := { base := 5 } }
def niP4R2 := { rowAct (me 4) 5 16 5 2 (mid (.person 1) 5 11) 30 with stamp := { base := 5 } }
def readNeon5_d11_nonInterference : Bool :=
  (run .v5 bReached { line := .lane 5 } [mkLane5, niGive4, niGive2, niLim1, niP4R1, niP4R2]).verdicts.getLast? ==
  (run .v5 bReached { line := .lane 5 } [mkLane5, niGive4, niGive2, niLim1, niP4R1, niP2Hid, niP4R2]).verdicts.getLast?
#guard readNeon5_d11_nonInterference

/-! ## 5. D11 (Laws 1, 39, 50): Unlimited conflicting writes into one cell under limit 2 -/
def d11Give4 := giveAct (me 1) 5 590 101 (.person 4) ⟨5, false, true, false⟩
def d11G4Id := mid (.person 1) 5 590
def d11Lim2 := limAct (me 1) 5 600 5 2
def readNeon5_d11_unlimitedCellWrites : Bool :=
  (run .v5 b0 lane3
    [d11Give4, d11Lim2,
     rowAct (me 4) 5 601 5 1 d11G4Id 1,
     rowAct (me 4) 5 602 5 1 d11G4Id 2,
     rowAct (me 4) 5 603 5 1 d11G4Id 3]).verdicts.getLast? == some (R .limit)
#guard readNeon5_d11_unlimitedCellWrites

/-! ## 6. D6 (Laws 24, 25, 26, 28): Agent `.give`s permanently from `.everyone`; person giving from `.everyone` cannot end/see it -/
def d6GiveAll := giveAct (me 1) 5 540 101 .everyone ⟨5, true, true, true⟩
def d6AllId := mid (.person 1) 5 540
def d6AgGive := giveAct (ag 4 9) 5 541 d6AllId (.person 2) ⟨5, false, true, false⟩
def readNeon5_d6_agentGiveFromEveryone : Bool :=
  (run .v5 b0 lane3 [d6GiveAll, d6AgGive]).verdicts.getLast? != some T
#guard readNeon5_d6_agentGiveFromEveryone

def d6P4Give := giveAct (me 4) 5 544 d6AllId (.person 2) ⟨5, true, false, false⟩
def d6P4GId := mid (.person 4) 5 544
def d6P4End := endAct (me 4) 5 545 (.part 5) [d6P4GId] [d6AllId]
def readNeon5_d6_giverFromEveryoneCannotEnd : Bool :=
  let l := run .v5 b0 lane3 [d6GiveAll, d6P4Give]
  l.verdicts != [T, T] ||
    ((l.step .v5 b0 d6P4End).verdicts.getLast? == some T &&
     (l.rightsSeenBy (.person 4)).any (·.id == d6P4GId))
#guard readNeon5_d6_giverFromEveryoneCannotEnd

/-! ## 7. D6 (Laws 25, 43, 44): Agents/reactions write on `.everyone` without borrowing; shared reaction pool & limit evasion -/
def d6GiveW := giveAct (me 1) 5 550 101 .everyone ⟨5, false, true, false⟩
def d6WId := mid (.person 1) 5 550
def readNeon5_d6_agentWritesOnEveryone : Bool :=
  (run .v5 b0 lane3 [d6GiveW, rowAct (ag 4 9) 5 551 5 1 d6WId 1]).verdicts.getLast? != some T
#guard readNeon5_d6_agentWritesOnEveryone

def d6Lim1 := limAct (me 1) 5 552 5 1
def d6Give4 := giveAct (me 2) 5 554 102 (.person 4) ⟨5, false, true, true⟩
def d6G4Id := mid (.person 2) 5 554
def d6LendRx := lendAct (me 4) 5 555 d6G4Id (.reaction 1) ⟨5, false, true, false⟩
def d6LRxId := mid (.person 4) 5 555
def d6Cause3 := rowAct (me 3) 5 557 5 1 103 1
def d6RxDodge : Act :=
  let i : ActId := .caused (.reaction 1) (pid (.person 3) 5 557)
  { id := i, sender := rx 1, place := .part 5,
    cause := some ⟨pid (.person 3) 5 557, some (.part 5), 1⟩,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .reaction 1,
                 payload := .body (.row (.value 2)), slot := some (1, 2), src := some d6LRxId }],
    standsOn := [d6WId, d6LRxId] }
def readNeon5_d6_reactionLimitDodge : Bool :=
  (run .v5 b0 lane3 [d6GiveW, d6Give4, d6LendRx, d6Lim1, d6Cause3, d6RxDodge]).verdicts.getLast? ==
    some (R .limit)
#guard readNeon5_d6_reactionLimitDodge

def d6Rx1 : Act :=
  let i : ActId := .caused (.reaction 1) (pid (.person 3) 5 557)
  { id := i, sender := rx 1, place := .part 5,
    cause := some ⟨pid (.person 3) 5 557, some (.part 5), 1⟩,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .reaction 1,
                 payload := .body (.row (.value 2)), slot := some (1, 2), src := some d6WId }],
    standsOn := [d6WId] }
def d6Rx2 : Act :=
  let i : ActId := .caused (.reaction 2) (pid (.person 3) 5 557)
  { id := i, sender := rx 2, place := .part 5,
    cause := some ⟨pid (.person 3) 5 557, some (.part 5), 1⟩,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .reaction 2,
                 payload := .body (.row (.value 3)), slot := some (1, 3), src := some d6WId }],
    standsOn := [d6WId] }
def readNeon5_d6_reactionSharedPool : Bool :=
  (run .v5 b0 lane3 [d6GiveW, d6Lim1, d6Cause3, d6Rx1, d6Rx2]).verdicts.getLast? != some (R .limit)
#guard readNeon5_d6_reactionSharedPool

/-! ## 8. D6 (Laws 20, 26, 28): Nobody (not even the owner!) can narrow `.everyone`, and `rightsSeenBy` hides it -/
def d6Nar := narrowAct (me 1) 5 560 d6AllId .everyone ⟨5, true, false, false⟩ [101]
def readNeon5_d6_cannotNarrowEveryone : Bool :=
  let l := run .v5 b0 lane3 [d6GiveAll, d6Nar]
  l.verdicts == [T, T] && (l.rightsSeenBy (.person 4)).any (·.id == d6AllId)
#guard readNeon5_d6_cannotNarrowEveryone

/-! ## 9. D7 (Laws 25, 26, 29): Lending or narrowing an exact-act cover immediately ENDS it -/
def d7Row (s : Sender) (v : Nat) (src : Id) : Act := rowAct s 5 v 5 1 src 42
def d7Digest (src : Id) : Digest := (contentOf (d7Row (me 4) 600 src)).digest
def d7ExId := mid (.person 1) 5 570
def d7LendId := mid (.person 4) 5 571
def d7GiveForAg := giveAct (me 1) 5 570 101 (.person 4) ⟨.exact 5 (d7Digest d7LendId), true, true, true⟩
def d7LendAg := lendAct (me 4) 5 571 d7ExId (.agent ⟨4, 9⟩) ⟨.exact 5 (d7Digest d7LendId), false, true, false⟩
def d7GiveSelf := giveAct (me 1) 5 570 101 (.person 4) ⟨.exact 5 (d7Digest d7ExId), true, true, true⟩
def d7NarSelf := narrowAct (me 4) 5 573 d7ExId (.person 4) ⟨.exact 5 (d7Digest d7ExId), false, true, false⟩ [d7ExId]
def readNeon5_d7_lendAndNarrowKillExactCover : Bool :=
  (run .v5 b0 lane3 [d7GiveForAg, d7LendAg, d7Row (ag 4 9) 572 d7LendId]).verdicts == [T, T, T] &&
  (run .v5 b0 lane3 [d7GiveSelf, d7NarSelf, d7Row (me 4) 574 d7ExId]).verdicts == [T, T, T]
#guard readNeon5_d7_lendAndNarrowKillExactCover

/-! ## 10. D7 (Laws 25, 26, 29): Part-wide right narrowed to exact act stays unended after its lend is used -/
def d7GiveP := giveAct (me 1) 5 580 101 (.person 4) ⟨5, false, true, true⟩
def d7PId := mid (.person 1) 5 580
def d7L1Id := mid (.person 4) 5 581
def d7L1 := lendAct (me 4) 5 581 d7PId (.agent ⟨4, 9⟩) ⟨.exact 5 (d7Digest d7L1Id), false, true, false⟩
def d7NarP := narrowAct (me 4) 5 583 d7PId (.person 4) ⟨.exact 5 (d7Digest d7L1Id), false, true, false⟩ [d7PId]
def readNeon5_d7_narrowedParentNotEnded : Bool :=
  (run .v5 b0 lane3 [d7GiveP, d7L1, d7NarP, d7Row (ag 4 9) 584 d7L1Id]).state.ended.contains d7PId
#guard readNeon5_d7_narrowedParentNotEnded

/-! ## 11. D13 (Law 59): `namesSee` accepts any voice in `standsOn`, leaking hidden items -/
def d13Upload : Act :=
  let i := pid (.person 1) 5 610
  { id := i, sender := me 1, place := .part 5,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1) (some 999)), slot := some (1, 1), src := some 101 },
               { id := ⟨i, 1⟩, kind := .hold, holder := .person 1,
                 payload := .body .none, src := some ⟨i, 0⟩ }],
    standsOn := [101] }
def d13HoldId := mid (.person 1) 5 610 1
def d13EndHold (vs : List Id := []) := endAct (me 4) 5 612 (.part 5) [d13HoldId] vs
def d13OneVoice := voiceAct (me 1) 5 611 101 100 (d13EndHold [])
def d13V1Id := mid (.person 1) 5 611
def readNeon5_d13_voiceLeaksHiddenItems : Bool :=
  (run .v5 b0 lane3 [d13Upload, d13OneVoice, d13EndHold [d13V1Id]]).verdicts.getLast? ==
  (run .v5 b0 lane3 [d13OneVoice, d13EndHold [d13V1Id]]).verdicts.getLast?
#guard readNeon5_d13_voiceLeaksHiddenItems

def d13Base1 : State := { State.lane [⟨101, 1, 1⟩] 1 100 200 with line := .lane 5 }
def d13Os1Act (vs : List Id := []) : Act :=
  let i := pid (.person 1) 5 615
  { id := i, sender := me 1, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨101, 1, 1⟩], T := 1, timer := some 10 }),
                 slot := some (0, 0), replaces := some 100 }],
    standsOn := 100 :: vs }
def d13VOs1 := voiceAct (me 1) 5 614 101 100 (d13Os1Act [])
def d13Os1 := d13Os1Act [mid (.person 1) 5 614]
def d13HV1 := voiceAct (me 1 7 (some 11)) 0 621 101 100 (handTo (me 2) 620 (.person 4) .cap)
def d13HV2 := voiceAct (me 2 7 (some 22)) 0 622 102 100 (handTo (me 2) 620 (.person 4) .cap)
def d13Hand4 := handTo (me 2) 620 (.person 4) .cap [mid (.person 1) 0 621, mid (.person 2) 0 622]
def d13UnrelV := voiceAct (me 1 7 (some 11)) 0 623 101 100 (handTo (me 1) 699 (.person 2) .lendMax)
def d13Probe := endAct (me 1) 0 624 .policy [mid (.person 2) 0 620] [mid (.person 1) 0 623]
def readNeon5_d13_deadAndUnrelatedVoiceLeak : Bool :=
  (run .v5 b0 d13Base1 [d13Upload, d13OneVoice, d13VOs1, d13Os1, d13EndHold [d13V1Id]]).verdicts.getLast? ==
    (run .v5 b0 d13Base1 [d13OneVoice, d13VOs1, d13Os1, d13EndHold [d13V1Id]]).verdicts.getLast? &&
  (runBase .v5 base2 [d13HV1, d13HV2, d13Hand4, d13UnrelV, d13Probe]).1.verdicts.getLast? ==
    (runBase .v5 base2 [d13UnrelV, d13Probe]).1.verdicts.getLast?
#guard readNeon5_d13_deadAndUnrelatedVoiceLeak

/-! ## 12. D1/D2: `startBacked` `.making` omits `ln`; `openOf` calls empty `.lane n` `.base` -/
def d1MakeInBase : Act :=
  let i := pid (.person 1) 0 700
  { id := i, sender := { who := .person 1, deploy := true }, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .lane, holder := .person 1, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := ⟨i, 2⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨⟨i, 1⟩, 1, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }
def d1LaneSt : Start := { id := mid (.person 1) 0 700 0, kind := .lane, holder := .person 1, payload := .body .none }
def readNeon5_d1d2_makingAndOpenOf : Bool :=
  !startBacked .v5 d1MakeInBase [] [] [] {} (({} : SignIns).atDeploy { line := .base }) d1LaneSt [] [] .base &&
  openOf { line := .lane 5 } != .base
#guard readNeon5_d1d2_makingAndOpenOf

/-! ## 13. D1 (`LawsDefs.takesT` at `3a9bda3b`): `firstSeat` fails on raw `Table.v5` act that `judge .v5` takes without T -/
def d1SeatRaw : Act :=
  let i := p1 2
  { id := i, sender := atDep (some 11), place := .fixed,
    starts := [{ id := 999, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := 998, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨⟨i, 0⟩, 1, 1⟩], T := 1, signatures := true }),
                 slot := some (0, 0) }] }
def readNeon5_d1_firstSeatRawIds : Bool :=
  let s := (runBase .v5 { line := .base } [fk1]).1.state
  (runBase .v5 { line := .base } [fk1, d1SeatRaw]).1.verdicts != [T, T] ||
  firstSeat (({} : SignIns).atDeploy s) d1SeatRaw s.started
#guard readNeon5_d1_firstSeatRawIds

end NeonRead5Guards
```

### Lean's output (`lake env lean .lake/scratch/neon-read5/FailingGuards.lean`, exit code 1)

```text
.lake/scratch/neon-read5/FailingGuards.lean:103:0: error: Expression
  readNeon5_d9_handHijack
did not evaluate to `true`
.lake/scratch/neon-read5/FailingGuards.lean:124:0: error: Expression
  readNeon5_d9_recipientLockedOut
did not evaluate to `true`
.lake/scratch/neon-read5/FailingGuards.lean:132:0: error: Expression
  readNeon5_d9_k347RowHolder
did not evaluate to `true`
.lake/scratch/neon-read5/FailingGuards.lean:175:0: error: Expression
  readNeon5_d11_nonInterference
did not evaluate to `true`
.lake/scratch/neon-read5/FailingGuards.lean:187:0: error: Expression
  readNeon5_d11_unlimitedCellWrites
did not evaluate to `true`
.lake/scratch/neon-read5/FailingGuards.lean:195:0: error: Expression
  readNeon5_d6_agentGiveFromEveryone
did not evaluate to `true`
.lake/scratch/neon-read5/FailingGuards.lean:205:0: error: Expression
  readNeon5_d6_giverFromEveryoneCannotEnd
did not evaluate to `true`
.lake/scratch/neon-read5/FailingGuards.lean:212:0: error: Expression
  readNeon5_d6_agentWritesOnEveryone
did not evaluate to `true`
.lake/scratch/neon-read5/FailingGuards.lean:230:0: error: Expression
  readNeon5_d6_reactionLimitDodge
did not evaluate to `true`
.lake/scratch/neon-read5/FailingGuards.lean:248:0: error: Expression
  readNeon5_d6_reactionSharedPool
did not evaluate to `true`
.lake/scratch/neon-read5/FailingGuards.lean:255:0: error: Expression
  readNeon5_d6_cannotNarrowEveryone
did not evaluate to `true`
.lake/scratch/neon-read5/FailingGuards.lean:269:0: error: Expression
  readNeon5_d7_lendAndNarrowKillExactCover
did not evaluate to `true`
.lake/scratch/neon-read5/FailingGuards.lean:279:0: error: Expression
  readNeon5_d7_narrowedParentNotEnded
did not evaluate to `true`
.lake/scratch/neon-read5/FailingGuards.lean:297:0: error: Expression
  readNeon5_d13_voiceLeaksHiddenItems
did not evaluate to `true`
.lake/scratch/neon-read5/FailingGuards.lean:319:0: error: Expression
  readNeon5_d13_deadAndUnrelatedVoiceLeak
did not evaluate to `true`
.lake/scratch/neon-read5/FailingGuards.lean:334:0: error: Expression
  readNeon5_d1d2_makingAndOpenOf
did not evaluate to `true`
.lake/scratch/neon-read5/FailingGuards.lean:348:0: error: Expression
  readNeon5_d1_firstSeatRawIds
did not evaluate to `true`
```

Additional scratch runs (both exited 0):
- `proofs/.lake/scratch/neon-read5/VerifyBreaks.lean`: confirms the exact buggy verdicts/states for B1–B13 (including `b3SysBase` landing a `:system`-held `.signInWay`, and `b4` showing Person 2 still writes after `.everyone` ends).
- `proofs/.lake/scratch/neon-read5/CheckD8AndExtra.lean`: confirms D8 (`lanesPace`, `doorDistances`) works end-to-end, confirms B1 end-to-end (Person 4 adds rogue sign-in way `99` via the stolen `.hand`), confirms B4 (`lPreA.seenBy 4 == lPreB.seenBy 4`) on a reached lane from `{ line := .base }`, and confirms B11 with a dead voice at `T = 1`.

---

## What I did not get to

- **D15** (`LawsDefs.lean` and `Reached.lean` working-tree edits): excluded by the runner because another session is writing D15 beside this read; neither the working-tree files nor the built `Machine.LawsDefs` / `Machine.Reached` `.olean`s were imported.
- **`Contract.lean` and `Proofs/`:** outside the brief's scope (not read).
- **Running `LawsDefs.inEveryLine` and `Line.countedTo` directly in Lean (B14):** inspected from `git show 3a9bda3b:proofs/Machine/LawsDefs.lean` and left marked **worked by hand** so we never read the working-tree `LawsDefs.lean`.
- **Exhaustive checking of `Table.page`:** all checks targeted `Table.v5` (and `Table.v3` by hand where identical).

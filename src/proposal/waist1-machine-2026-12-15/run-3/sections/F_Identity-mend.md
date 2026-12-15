# Stage 2, section F (Identity): the statements mended

Judge: `timeout 900 lake build Machine.Laws.F_Identity Machine.LawsPairs.F_Identity`, clean
(15 jobs). Frozen core d7a609cc; neither `Core.lean` nor `LawsDefs.lean` touched.

## One row per statement

| statement | laws | row |
|---|---|---|
| `everyActOnTheFixedPathIsSigned` | 21, 32, 53 | **mended** (neon 7, F051): the `a.sender.who ≠ .system` exemption is dropped. The law lets off only the door's own acts, and the door starts nothing on the fixed path. **False on the frozen core**, see below. |
| `anActOnHerKeysIsSigned` | 32 | **new** (F053, Q2): a taken act that starts or ends a key in a person's record carries a key the base holds for its sender, unless it is her first key (it ends no key, and she holds no live key). |
| `anActOnAPartOrThePolicyIsUnsigned` | 32 | **mended** (neon 53): now every act that is neither on the fixed path with signatures on (or making a lane born with them) nor on a person's keys gets one verdict whatever key it carries. Covers the fixed path of an unsigned lane and the record's non-key acts. Name kept. The old pending L22 is dropped: Q2 answered it. |
| `severalKeysAreOneVoice` | 33 | **unchanged; neon wrong for this one** (neon 54): it says that any of her keys signs. The double-weight machine neon describes is about weight, and it is now caught by `anOwnerCountsOnce`'s second conjunct. |
| `anOwnerCountsOnce` | 17, 33 | **mended** (neon 55/75): a judge conjunct is added. A taken act citing two voices on one ownership is still taken citing one of them. The shape changes to `A ∧ B`: the proof in `Proofs/Laws/EZIdentity.lean:57` needs `.1`. |
| `aRevokedKeyStopsWorkingWithinTheDoorsLag` | 32, 58 | unchanged (neon: holds up) |
| `theBasesRecordIsItsLinesPolicy` | 5, 30, 32, 56, 60 | **mended in part** (neon 76): a 4th conjunct is added. (n,p) is in `agents` exactly while p's record holds a live `agentOf` for agent n, and no lend enters it (law 60). **Neon wrong on the rest:** cap, global rules, maxLends, signedIn and makers are laws 9, 44, 48, 50 and 55, which belong to their own sections. Restating them here would only unfold `policyOf`. EZIdentity:99 needs a 4th part. |
| `everyKindSitsWhereTheTableSays` | 17, 34, 56, 57, 60 | **mended** (neon 12, F052). Kinds in the policy or a person's record, `agentOf` and `keyLeave` are started only `inBase`. `agentOf` and `keyLeave` sit in a person's record and `narrowing` on a part. The pending L22/step-0 marks are dropped (Q2 answered A). The L27 and L28 marks are kept. EZIdentity:142 needs new parts. |
| `noRightReachesThePolicyOrAPersonsRecord` | 28, 56 | **mended** (neon 41): a judge conjunct is added. A taken act in the policy or a person's record is still taken with every permission (given/lent) dropped from `standsOn`. Ownerships are not dropped, because one owner's power (law 52) stands on one: `giveMaker`. The shape changes to `A ∧ B` (EZIdentity:177 needs `.1`). |
| `onlyAPersonAddsAKeyForHerself` | 56 | **new** (F055, Q14): a started key is the sender's own, in her own record. Either it is signed by a key the base holds for her, or she has never held a key, or she holds the owners' unused leave. It reads `leaveFor` (the core's own check). |
| `onlyAPersonSaysWhoseAgentIsHers` | 60 | **new** (F068): starting an `agentOf` happens only in the sender's own record, and its holder is an agent. Ending one is done only by the person whose record holds it. |
| `aLendToAnAgentNotHersNeedsTheRightToGive` | 24, 60 | **new** (F068, F014/F071): a taken lend to agent n is checked when the base does not hold n as the sender's agent at the judging point, whether nothing is kept or n is kept as another's. Such a lend must lend a right and stand on a source whose `rightOn` gives `give`. |

Pairs: each mended or new statement has taken and refused histories in `LawsPairs/F_Identity.lean`, under "Run 3". For example: `agentIsHers` by A taken and by B refused; a lend without give refused under `b0` and under `agents := [(9,1)]`, and taken under `[(9,4)]`; B's revoking taken signed and refused unsigned; D's first key taken unsigned and A's further key refused unsigned.

## Not stated, and what the core still needs

- **Law 32 vs. the core (checked in Lean).** Where signatures are on, `:system` closes a lane unsigned and the close is taken. History: `verdicts .v3 b0 lane3s [voice 811 1 101 (cl []) (some 100) (some 11), voice 812 2 102 (cl []) (some 100) (some 12), { cl [811, 812] with sender := {who := .system}, id := own {who := .system} 350 }] = [T, T, T]`. The fix is to drop `a.sender.who != .system` from `mustSign` (Core:1233). That would also make `everyActOnTheFixedPathIsSigned` true.
- **Law 32 keys vs. the core (not checked).** `Backed` (Core:1554) lets off any sender who holds no live key. A keyless owner sending the T revoke of another person's key would then pass unsigned, but the law lets off only her first key. If a breaker finds such a history, `anActOnHerKeysIsSigned` is false, and the core's guard should read "starts her first key".
- **Q10 / F054, which the core cannot state.** `Sender.key` stands in for the signature. The core has no signature value, no scheme as a value of the key, and no check that the signature signs the act's digest. The next edition needs a signature field `(key, scheme, sig)` and a check against `Content.digest`/Q9's id digest.
- **Law 56, revocation: not stated** for lack of time. "A key is revoked by its person, or by the base's owners by T" has no statement here. `revokeB` and `dropKeyS` show it in pairs.
- **Law 60, a gap in the law:** nothing stops two persons each keeping that one agent is theirs (pair: `[agentIsHers 670 1 9, agentIsHers 672 2 9 (me 2) 2] = [T, T]`). The agent's side is not said. This is a question for the next pass, not a pick of mine.
- **Law 60, other sections:** "a person's agents" (law 43, `countFor`/`actRoot` agents) and "whose agent made it" (law 55, `draftStanding` / `makers`) read the fact. Their statements are in H and D.

## After the break (`F_Identity-break.md`, 5 checked in Lean)

1. `theBasesRecordIsItsLinesPolicy`: **mended**. The count `length = h.length + 1` is gone, since law 7 (`pointsOnChange`) adds a point only for a taken act that changed the policy or a record. It now says: the newest point is `policyOf` of the line, and the record of `h` is a prefix of the record of `h ++ [a]` (the breaker's "from that point on"). The conjuncts are now five. Pairs: a refused act adds no point, and a prefix guard.
2. `everyKindSitsWhereTheTableSays`: kept as the law's sentence, marked **false on the frozen core**, pending the question to Sid on a hand lent to one's own agent (a `lent` in the policy).
3. `noRightReachesThePolicyOrAPersonsRecord`: the second conjunct is kept and marked **false on the frozen core**, pending the same question.
4. `anActOnHerKeysIsSigned`: kept, marked **false on the frozen core**. The fix belongs in the core: the guard at Core:1554 should let off only an act that starts her first key.
5. `onlyAPersonSaysWhoseAgentIsHers`: **mended**. It now takes the hypothesis `s.sound = true` (one id, one item).

The by-hand breaks are not acted on, per the brief. The one I would take next is `aLendToAnAgentNotHersNeedsTheRightToGive`: its source should be stood on and held, and `give` read from `rightNow`.

## After the prover

`theBasesRecordIsItsLinesPolicy` (first conjunct, now `placedStart s →`) and `anActOnAPartOrThePolicyIsUnsigned` (now `ReachedState s →`) are restated: both were false only of states with an item out of place. The new definitions `placedStart` and `ReachedState` are in `Laws/F_Identity.lean`; `ReachedState` covers a lane from `{}` beside any base, or the base from a placed start. Pairs: `aBase3` is placed, a lane is made from `{}`, and a global rule set by T in the base gets one verdict with any key. The pairs file now imports `Machine.Laws.F_Identity`.

After the second prover: `theBasesRecordIsItsLinesPolicy` (first conjunct) now also needs `s.sound`, `anOwnerCountsOnce` (second conjunct) is of a sound state, and `ReachedState` now requires `s.sound` (one id, one item). Pairs: `aBase3` and the close's lane are sound before and after.

## After neon (`check-neon-2.md` §3, items 47-56; six checked in Lean)

- 47 `everyActOnTheFixedPathIsSigned`: **1, already settled**. It is proved false by the same `:system` cause (`mustSign`, Core:1233). Its doc is now marked false on the core.
- 49 `anOwnerCountsOnce`: **3, mended**. Neon's case drops a voice at the head of `standsOn`, and the head names whom the act is counted to (law 43), which is not law 33's matter. The conjunct now drops the *later* of the two voices (`idxOf v < idxOf v'`). Pair: `cl [811, 812, 811]` gets the same verdict as `cl [811, 812]`.
- 52 `everyKindSitsWhereTheTableSays`: break 1 is **1, settled** (a lent hand). Break 2, a maker held by an agent, is **2: new for this statement, the law's sentence**. Its doc is marked. The core's change is already in `next-edition.md` (E's prover, `payloadOk .maker`, law 22), so I did not add it twice.
- 54 `onlyAPersonAddsAKeyForHerself`: on (b), **3, mended**: the leave's disjunct now also asks that she hold no live key. On (a), **4, neon wrong**: the base-only check is in `everyKindSitsWhereTheTableSays` (a key is in a person's record, so `inBase`). On (c), it is safety only: the law's "only a person" is a safety claim, and the pairs show her first key taken. A liveness statement is left for the next pass.
- 55 `onlyAPersonSaysWhoseAgentIsHers`: **4, neon wrong**. `inBase` for `agentOf` is in `everyKindSitsWhereTheTableSays`. "Only that person sets" is a safety claim, and the pairs show it taken. Two persons claiming one agent is the gap in law 60 that I already reported, not a statement fault.
- 56 `aLendToAnAgentNotHersNeedsTheRightToGive`: **3, mended**. The source is now one she stands on (`it.id ∈ a.standsOn`) and holds, and `give` is read from `rightNow`, after narrowing and the lends above. Pairs: the lend stands on 301, and with `standsOn := []` it is not taken.
- Worked by hand (50, 51) are left as they are. Item 50 is covered for keys acts by `anActOnHerKeysIsSigned`. On item 51, the other policy fields belong to other sections, as I said before.

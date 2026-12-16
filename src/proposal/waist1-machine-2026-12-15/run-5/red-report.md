# Run 5, stage 1: red first (the guards of edition 4)

File: `proofs/Machine/Edition4Pairs.lean` (namespace `Machine.Edition4Pairs`, imports `Machine.LawsPairs.Fixtures` only; not added to `Machine.lean`).
`R5/cause-map.md` was not on disk at the start or the end of this step, so each guard is keyed by its ledger row (`kNNN`), by the answer of sitting 3 it comes from (`roadB…` = answer B; `line7…` = line 7), or by the session's line (`cover…`). The mender maps them onto the map's ids.
What shows it: one run, `timeout 900 lake env lean Machine/Edition4Pairs.lean` from `proofs/`, on edition 3 (the tree as it stands; diagnostic `#eval`s of each red history were run once in the same file and taken out again). Lane histories run on `Table.v3`; the base's first acts and the cover on `Table.v5`, with ids written as the gate makes them.

**How a "fails by not compiling" guard reads on edition 3.** Lean drops the unknown field and elaborates on, so a guard on `dep` (`deploy` dropped) or on `basedOn` evaluates against a sender or act without it: some then fail by evaluation as well, and three pass (`roadB2Red`, `roadB5Red`, `k348Red`) because the dropped field leaves a history that edition 3 refuses or says the same of anyway. Each counts as failing by not compiling; its evaluation means something only once the shape exists.

## Guards

| Cause (key) | Ledger / source | Law | Red guard (line) | On edition 3 | Twin (line) | Twin |
|---|---|---|---|---|---|---|
| Road (b) 0: the empty base is the base | answer B | 23, 55 | `roadB0Red` (175) | fails by evaluation (`unmade` + `lanesAreMade`: `inBase` is false) | `roadB0Twin` (179) | passes |
| Road (b) 1: key unsigned, then seat and owner state signed; same base as the old start | answer B | 16, 23, 31, 56 | `roadB1Red` (188) | fails by not compiling (`deploy`, proposed shape on `Sender`); and by evaluation `[R .backed, R .backed]` | `roadB1Twin` (199) | passes |
| Road (b) 2: deploy outcome refused in a lane | answer B, 6th line | 31 | `roadB2Red` (206) | fails by not compiling (passes with the field dropped) | `roadB2Twin` (211) | passes |
| Road (b) 3: refused from another person / her own agent | answer B, 6th line | 23, 31 | `roadB3Red` (217), `roadB3bRed` (220) | fail by not compiling and by evaluation | `roadB3Twin` (230) | passes |
| Road (b) 4: refused once a way was ever held, still after removal | answer B, 6th line | 31, 56 | `roadB4Red` (242) | fails by not compiling and by evaluation | `roadB4Twin` (252) | fails: needs the shape (her deploy acts before any way) |
| Road (b) 5: `:system` sends nothing | answer B | 23 | `roadB5Guard` (263); `roadB5Red` (271) | `roadB5Guard` **passes** (empty base is unmade, verifier 0 in no way); still a guard: road (b) opens the empty base and must not open it to `:system`. `roadB5Red` fails by not compiling | `roadB5Twin` (278) | fails: needs the shape (it is `first2`) |
| K318: an agent's bytes are its person's | ledger K318, answer A | 47 | `k318Red` (295) | fails by evaluation: writer 1 (whose agent it is) `R .backed`, writer 4 (root of the lend) taken | `k318Twin` (302) | passes |
| K341: a closed lane takes any voice | K341, line 6 | 20 | `k341Red` (317) | fails by evaluation: voice for a row after the close `R .close` | `k341Twin` (322) | passes (the row itself refused; a voice for "I am here" taken) |
| K321: a closed lane takes a narrowing | K321, line 6 | 20 | `k321Red` (334) | fails by evaluation: `R .close` | `k321Twin` (338) | passes |
| K348: `:based-on` per act, id to number, outside the content | K348, line 2 | 39 | `k348Red` (357) | fails by not compiling (`Act.basedOn : List (Id × Nat)`, proposed shape) | `k348Twin` (362) | passes |
| Giving to everyone: only an owner | line 7 | 24 | `line7Red` (376) | fails by not compiling (`Party.everyone`, proposed shape; "uses sorry") | `line7Twin` (383) | passes |
| A cover of one exact act is used up | session's line (26-28 Nov, entry 1) | 29 | `coverUsedRed` (409) | fails by evaluation: `[T, T, T]` (the same act again under another id is taken) | `coverUsedTwin` (415) | passes (also: under a write of the part the same act twice is taken, so the slot does not refuse it) |
| K334: a limit counts what stands, not a lifetime | K334, `J_Limits.theCodeHoldsNoLifetimeTotal_false` | 50, 51 | `k334Red` (430) | fails by evaluation: the third give `R .limit` | `k334Twin` (436) | passes |
| K338: refusal words read only the named ids | K338, `B_Judging.Break.…_false` | 59 | `k338Red` (455) | fails by evaluation: `R .backed` with the unnamed see, `R .live` without | `k338Twin` (459) | passes |
| K340: the limit counts rows and permissions, not every start | K340, `H_Reactions2.oneCountAppliesToEveryParty_false` | 43, 44 | `k340Red` (470) | fails by evaluation: the upload `R .limit` | `k340Twin` (474) | passes |

Count: 16 red guards and one held guard. Seen to fail by evaluation (and compiling): 8 (`roadB0Red`, `k318Red`, `k341Red`, `k321Red`, `coverUsedRed`, `k334Red`, `k338Red`, `k340Red`). Fail by not compiling (proposed shape): 8 road (b) and shape guards (`roadB1Red`, `roadB2Red`, `roadB3Red`, `roadB3bRed`, `roadB4Red`, `roadB5Red`, `k348Red`, `line7Red`), of which five also fail by evaluation with the field dropped. Passes today: `roadB5Guard`. Twins: 13 of 15 pass; `roadB4Twin` and `roadB5Twin` cannot run until the deploy shape exists (they are the first owner's deploy acts before any way).

Proposed shapes, each in a comment above its guard: `Sender.deploy : Bool := false` (or a verifier constructor; the mend then changes `dep` alone); `Act.basedOn : List (Id × Nat) := []`, read by no verdict and outside `contentOf`; `Party.everyone`. "Has ever held a sign-in way" needs no new place: `BaseRecord` keeps the policy at every point and the judge is given it. `roadB0Red` reads `inBase t started`; if the mend tells an empty base from an unmade lane by another input, only the call's syntax changes.

Road (b) 1, what differs from the old start (said in the guard): the owner-state item is held by her, not `:system` (law 23), and every id is one her acts made (law 54); the guard holds the same policy and the same owner state (`os1`, its id).

## Causes with no guard here, and why

- The statement's mend, no guard of the core (`R4/MORNING.md` section 4; `R3/ledger.md`): K337 (`T_NonEscalation2.nonEscalation_false`), K339 (`D_Owners_Part1.Voice…_false`), K342 (`D_Owners_Part22.aClosedLaneStaysReadable_false`), K341's statement (said again; the core's half is `k341Red`). K343 (`D_Owners_Part12.Close…_false`) is the statement's or the core's (`payloadOk` on a `.names` payload off a voice), the arbiter's: no guard, open.
- Core's, history named but not written in this step's budget: K336 (`U_NonInterference.nonInterference_false`, `U4.hB ++ [lendR, reactRow]`: needs a stored reaction's install, `LawsPairs/U_*`); K349 (`proofs/.lake/scratch/arbiter/Arbiter.lean`, a hand-made state, voices lent: `fixedActsOf` reads the holder); K344 (a base act's kept point `b.length`; `#eval` only, `.lake/scratch/B_Judging/p2base.lean`; the statement's or the core's, the arbiter's); K332 (the lane inside a picked id is the line's first, `Line.laneOf`).
- Carried in `Edition3Pairs.lean` and still red there, not copied: C21 bytes against their digest (`k271bRed`, shape `bytesDigest`, needs brief A's salted digest); C22 / sitting line 3 the code's ceilings (`k270Red`, `Code.turnMax`).
- No guard of a verdict possible: K217 (`Table.v3`/`.v5` lack the kinds `lanes-pace` and `door-distances`; a table entry, checked by F's sentence 7, not by a history); the `:based-on` form's 4,096 entries (the door's form check, line 2); K329 (no read of one exact act, law 29: a read, E's mend); `Reached.lean`'s `nextActAt` and reached world, `LawsDefs` `rowsFor` and `Policy.sameFor` (definitions statements use, not verdicts); K309b and K308 (ledger rows whose reading is Sid's or the runner's, `R4/next-edition.md`).

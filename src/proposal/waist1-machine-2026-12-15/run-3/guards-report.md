# Stage 1a: the red guards of the core

`proofs/Machine/Edition2Pairs.lean`, run once whole with `lake env lean Machine/Edition2Pairs.lean` (output kept in `proofs/.lake/scratch/edition2pairs.out`). Every twin passed on the first run and nothing was mended after it. For each red guard that fails by evaluation, what today's core says was printed clause by clause from a scratch copy (`proofs/.lake/scratch/e2probe.lean`): each fails for the reason in its comment, and every act before the guarded one is taken. "Not compiling" means the `proposed shape` in the comment above the guard is not in the core; where the missing thing is a field of a structure, Lean goes on without it and the `#guard` then also reports false. The number after a name is the line of its `#guard`.

| fault | law | guard | on today's core | twin |
|---|---|---|---|---|
| F001 | 45 | `f001Red` 56 | fails by evaluation: a reaction's act with its cause in another lane is taken on a release | `f001Twin` passes |
| F002 | 21, 26 | `f002Red` 101 | fails by evaluation: a challenge reaches the re-seated owner's new ownership, removal by silence taken | `f002Twin` passes |
| F003 | 53 | `f003Red` 135 | fails by evaluation: the stale voice is refused (`backed`) and her clock runs on | `f003Twin` passes |
| F004 | 17, 32, 33, 55 | `f004Guard` 163 | passes today: `mustSign` already asks it (in run 2 a session's reading, now the law's); an agent cannot sign, even carrying her key | `f004Twin` passes |
| F005 | 43, 44 | `f005Red` 191 | fails by evaluation: D's four rows on A's lend all taken (counted to A, held against D's 0), A's row refused | `f005Twin` passes |
| F006 | 23 | `f006Red` 218 | fails by evaluation: the lend to `:system` and its row are taken | `f006Twin` passes |
| F007 | 19 | `f007Red` 241 | fails by evaluation: a voice naming a give is refused `limit` under a cap of 0 | `f007Twin` passes |
| F008 | 25 | `f008Red` 273 | fails by evaluation: a hand given to an agent is taken. Borrowing a hand is not guarded: the core lends no hand, and the law's words here ask only the refusal | `f008Twin` passes |
| F009 | 26, 28 | `f009Red` 300 | not compiling (proposed shape: an item keeps `giver`, `givenFrom`, `lentFrom`) | `f009Twin` passes |
| F010 | 17, 59 | `f010Red` 327 | fails by evaluation: an act standing on a row of a part she cannot see is taken or refused `live` by whether the row exists | `f010Twin` passes |
| F011 | 40, 43 | `f011Red` 352 | fails by evaluation: a borrower's row uses up the lender's count in a part she cannot see | `f011Twin` passes |
| F012 | 23 | `f012Red` 380 | fails by evaluation: the hand to `:system` and its global rule are taken | `f012Twin` passes |
| F013 | 19, 55 | `f013Red` 255 | fails by evaluation: the verdict on a fixed-path act that makes no lane changes with the base's cap | `f013Twin` passes |
| F014 | 24, 60 | `f014Red` 405; `f014RedOwn` 425, `f014RedSet` 436 | first fails by evaluation (a lend to an agent with no fact kept passes without the right to give); the other two not compiling (proposed shape: `Kind.agentOf`, `Policy.agents`) | `f014Twin` passes |
| F015 | 45 | `f015Guard` 452 | passes today: `payloadOk` asks a person as sender and stored code as holder; the row came from a build's report | `f015Twin` passes |
| F016 | 44 | `f016Guard` 468 | passes today: the core holds a maximum as a number of the code (`maxCauses`); the row is build D holding none, and the number is still not said | `f016Twin` passes |
| F017 | 59 | `f017Red` 493 | fails by evaluation, not by shape: the core has `Act.standsOn`; `endBacked` reads the giver's and the lender-above's standing from the whole state, so an end that names nothing is taken | `f017Twin` passes |
| F018 | 32, 36, 57 | `f018Red` 513 | fails by evaluation: she revokes her own key unsigned and it is taken. `Place` already has the four kinds | `f018Twin` passes |
| F019 | 22, 28, 52 | `f019Red` 545 | fails by evaluation: under a table that writes the three powers as one owner's, one owner changes the cap, hands a piece and revokes another's key | `f019Twin` passes |
| F020 | 17, 21 | `f020Red` 576 | fails by evaluation: her own challenge, her taking back of a voice, an owner act she sends: none stops her clock | `f020Twin` passes |
| F021 | 3, 55 | `f021Red` 607 | fails by evaluation: the agent's row in the lane it made is refused `backed`. The act names nothing: `Policy.makers` keeps no id for the base lend, which law 59 will want named | `f021Twin` passes |
| F022 | 38 | `f022Guard` 644 | passes today: `RowVal` says value, hide, inherit and has no missing value; the stored form of the slot is a build's | `f022Twin` passes |
| F023 | 5, 7 | `f023Red` 666 | fails by evaluation: every act that reaches the base makes a base point, refused ones and "I am here" among them | `f023Twin` passes |
| F024 | 17, 20, 21, 53 | `f024Red` 718 | not compiling (proposed shape: `OwnerState` holds `counting`, the three voice defaults, `stops`) | `f024Twin` passes |
| F025 | 26, 29 | `f025Red` 756 | not compiling (proposed shape: `Right.covers`, a part or one exact act) | `f025Twin` passes |
| F026 | 25, 26 | `f026Red` 794 | not compiling (proposed shape: `Kind.narrowing`) | `f026Twin` passes |
| F027 | 40, 43 | `f027Red` 827 | not compiling (stands on F014's `Policy.agents`): count and refusals of an agent go to the person whose agent it is | `f027Twin` passes |
| F028 | 53 | `f028Guard` 850 | passes today: a voice names content, every T-act starts or ends an id once, so no second act can have it; a non-owner sends the close on their voices. If "used up" must be readable from the state, the core has no mark for it: not guarded | `f028Twin` passes |
| F029 | 16, 56 | `f029Red` 884 | not compiling (proposed shape: `Kind.keyLeave`, the owners' leave by T) | `f029Twin` passes |
| F030 | 20 | `f030Red` 914 | fails by evaluation: in a closed lane the voices and the owner act that only switches the timer on are refused | `f030Twin` passes |
| F110 | 35, 36, 40 | `f110Red` 943 | fails by evaluation: ending a hidden id says `code` or `backed`, a missing id says `live` | `f110Twin` passes |
| F111 | 36, 42 | `f111Red` 968 | fails by evaluation: a person's act with a cause says `backed` if the line holds the cause and `code` if not | `f111Twin` passes |
| F122 (+F118, F034) | 54, 42 | `f122Red` 1011 | not compiling (proposed shape: `ActId.picked` takes the lane). One guard for all three: the core's part of Q9 is that the lane is an input of the id; the 16 bytes and the hash are the store's form | `f122Twin` passes |

Not guarded, and why: in F017, "a refusal names the right she holds" (the record keeps the act with its `standsOn`, so nothing is missing to state) and whether a holder who ends her own permission must also name it; in F018, whose key signs a revocation by T (law 32 does not say).

## The rows of "Not said": whose each is

- F107 (law 49): a build's, the door's. The law puts the check before the depot and "what it turns away is not an act"; the core has no door, and its own ceiling (`maxAct`) stays.
- F108 (laws 2, 54): a build's. The core already answers a repeat with its kept refusal (`idsOnce`, pairs of law 54); the note says the builds drop the input.
- F109 (laws 13, 39): a statement's, section C (`aStoredRuleCanOnlyRefuse`). The core already holds "stale" as a part's rule that its own rule replaces; gate 1 §4 item 2 narrows the statement.
- F110 (laws 35, 36, 40): the core's. Which word a verdict says is the judge's own behaviour. Guarded above.
- F111 (laws 36, 42): the core's. The order of the two checks is `Line.answer`'s. Guarded above.
- F112 (law 37): a statement's, section G, and the page's words after it. It is a sentence about `readLayers`; no verdict reads layers.
- F113 (laws 34-40): build E's. The core has `:replaces` needing see and the stale rule; the source says no build wrote them.
- F114 (laws 2, 4): the builds' (D and level 2). The order they are held to is the core's `judge`: live, backed, then the refusers. Not checked here against `MACHINE.md`.
- F115 (law 55): a build's. The core judges the making act's shape (`Starter.making`).
- F116 (laws 22, 48, 55): a build's. The core has the vault entry, the hand and the right to make lanes, and their ends.
- F117: the statements', each section its own, in stage 2.
- F118 (law 54): the core's for one part (the lane is an input of the id: F122's guard); the bytes and the hash are a build's (the act form).
- F119 (law 32): a build's (the stored form). The core's `Sender.key` already rides beside the act and says which key; with one scheme no verdict reads the scheme.
- F120 (law 5): a build's. The core has no `:version` and no verdict reads one.
- F121 (laws 32, 36, 57): the builds' that carry a place. The core's `Place` has the four kinds (F018).

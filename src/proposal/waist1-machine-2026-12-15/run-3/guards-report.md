# Stages 1a and 1b: the red guards of the core, after the round of mending

`proofs/Machine/Edition2Pairs.lean`, 69 guards. Judge: `lake env lean Machine/Edition2Pairs.lean` once after the mend (output in `proofs/.lake/scratch/edition2pairs.out`): every red guard fails and every twin and every `Guard` passes. Each new clause of a red guard was printed from a scratch copy first (`proofs/.lake/scratch/e2probe2.lean`): it fails today for the reason in its comment. "Not compiling" means the `proposed shape` above the guard is not in the core (where it is a missing field, Lean goes on without it and the `#guard` reports false). The number is the line of the `#guard`. "Mended" says what changed after `guards-break.md`.

| fault | law | guard | on today's core | twin | mended |
|---|---|---|---|---|---|
| F001 | 45 | `f001Red` 56 | fails by evaluation: a reaction's act with its cause in another lane is taken on a release | `f001Twin` 65 passes | - |
| F002 | 21, 26 | `f002Red` 101 | fails by evaluation: an old challenge reaches the re-seated owner's new ownership | `f002Twin` 126 passes | twin: a challenge stands while her ownership stands, though the seats change around her |
| F003 | 53 | `f003Red` 155 | fails by evaluation: the stale voice is refused and her clock runs on | `f003Twin` 165 passes | - |
| F004 | 17, 32, 33, 55 | `f004Guard` 183 | passes today: `mustSign` already asks it | `f004Twin` 190 passes | - |
| F005 | 43, 44 | `f005Red` 211 | fails by evaluation: a borrower's rows are counted to the lender and held against her own 0 | `f005Twin` 218 passes | - |
| F006 | 23 | `f006Red` 238 | fails by evaluation: a lend to `:system` and its row are taken | `f006Twin` 245 passes | - |
| F007 | 19 | `f007Red` 261 | fails by evaluation: a voice naming a give is refused `limit` under a cap of 0 | `f007Twin` 268 passes | - |
| F008 | 25 (22, 24) | `f008Red` 295; `f008RedBorrow` 500 | first fails by evaluation: a hand of the cap or of the global rules to an agent or a stored reaction is taken; second not compiling (proposed shape: a lend of a hand, on law 60's fact) | `f008Twin` 299 passes | stored reactions and a second piece; the borrowed hand |
| F009 | 26, 28 | `f009Red` 323 | not compiling (proposed shape: `giver`, `givenFrom`, `lentFrom`) | `f009Twin` 331 passes | asks only what law 26 says of each: giver and given-from of a give, giver and lent-from of a lend |
| F010 | 17, 59 | `f010Red` 354 | fails by evaluation: an act standing on a row is taken, hidden row or her own | `f010Twin` 360 passes | a row she may see |
| F011 | 40, 43 | `f011Red` 384 | fails by evaluation: a borrower's row uses up the lender's count, and he writes without limit | `f011Twin` 393 passes | the borrower's own third row is refused by the cap |
| F012 | 23 | `f012Red` 413 | fails by evaluation: hands of the global rules and of the cap to `:system` are taken | `f012Twin` 419 passes | the cap |
| F013 | 19, 55 | `f013Red` 275 | fails by evaluation: a fixed-path act that makes no lane is judged by the base's cap | `f013Twin` 281 passes | - |
| F014 | 24, 60 | `f014Red` 438; `f014RedOwn` 458, `f014RedSet` 469 | first fails by evaluation; the others not compiling (proposed shape: `Kind.agentOf`, `Policy.agents`) | `f014Twin` 442 passes | - |
| F015 | 45 | `f015Guard` 517 | passes today: `payloadOk` asks a person as sender and stored code as holder | `f015Twin` 521 passes | the agent now holds see and write |
| F016 | 44 | `f016Guard` 539 | passes today: the core holds a maximum (`maxCauses`) | `f016Twin` 545 passes | no longer says how the length is counted: with a maximum of 1 a chain of three is not taken whole |
| F017 | 59 | `f017Red` 570 | fails by evaluation: an end as giver or as lender above is taken naming nothing, or naming another right of hers | `f017Twin` 578 passes | naming a right it was not given from |
| F018 | 32, 36, 57 | `f018Red` 593 | fails by evaluation: she revokes her key unsigned, or signed by another's key, and it is taken | `f018Twin` 600 passes | another person's key |
| F019 | 22, 28, 52 | `f019Red` 625 | fails by evaluation: a table that says "one owner" lets one owner change the cap, hand a piece, revoke another's key | `f019Twin` 638 passes | the revocation by T is in the twin; the acts on her keys carry their sender's key |
| F020 | 17, 21 | `f020Red` 665 | fails by evaluation: her challenge, her taking back of a voice, an owner act or a close she sends do not stop her clock | `f020Twin` 675 passes | the close; the taking back names her ownership |
| F021 | 3, 55 | `f021Red` 709 | not compiling (proposed shape: `Policy.makers` keeps the id of the lend in the base, and the agent's act names it) | `f021Twin` 719 passes | was by evaluation with an act that named nothing, which law 59 refuses |
| F022 | 38 | `f022Guard` 743 | passes today: `RowVal` has the three states | `f022Twin` 746 passes | - |
| F023 | 5, 7 | `f023Red` 769 | fails by evaluation: every act that reaches the base makes a base point | `f023Twin` 777 passes | a taken challenge and a voice taken back make none |
| F024 | 17, 20, 21, 53 | `f024Red` 834 | not compiling (proposed shape: `OwnerState` holds `counting`, the three voice defaults, `stops` as a list of kinds of act) | `f024Twin` 846 passes | all three voice values are read; `stops` is a value |
| F025 | 26, 29 | `f025Red` 875 | not compiling (proposed shape: `Right.covers`) | `f025Twin` 882 passes | - |
| F026 | 25, 26 | `f026Red` 922 | not compiling (proposed shape: `Kind.narrowing`) | `f026Twin` 930 passes | a lend with see and write is capped, not emptied; who may narrow |
| F027 | 40, 43 | `f027Red` 956 | not compiling (on F014's `Policy.agents`) | `f027Twin` 960 passes | - |
| F028 | 53 | `f028Guard` 979 | passes today: no second act can have a voice's content | `f028Twin` 985 passes | - |
| F029 | 16, 56 | `f029Red` 1020 | not compiling (proposed shape: `Kind.keyLeave`) | `f029Twin` 1025 passes | starts from a signed revocation; the leave lets one key through |
| F030 | 20 | `f030Red` 1050 | fails by evaluation: a closed lane refuses the owner act that only switches the timer on | `f030Twin` 1072 passes | twin: signatures on, and timer off, are refused in a closed lane |
| F110 | 35, 36, 40 | `f110Red` 1095 | fails by evaluation: ending a hidden id says `code` or `backed`, a missing id `live` | `f110Twin` 1101 passes | a hidden permission; the twin names what it ends |
| F111 | 36, 42 | `f111Red` 1121 | fails by evaluation: a person's act with a cause says `backed` or `code` by what the line holds | `f111Twin` 1131 passes | - |
| F122 (+F118, F034) | 54, 42 | `f122Red` 1164 | not compiling (proposed shape: `ActId.picked` takes the lane) | `f122Twin` 1173 passes | twin: a stored reaction's act sent again is answered, and another thing under its id gets a word |

## Open: the law leaves it, so no guard says it

F017: whether a holder who ends her own permission or voice must name her standing (every such act here now names one); and "a refusal names the right she holds", which is Q1's shown words and not in law 59. F018: whose key signs an act by T on a person's keys (those acts here carry their sender's key, which passes either way); B's own revocation names nothing, since law 59's list holds no key and her signature is her standing. F009: what a lend keeps as "given from". F016: the number, and how a chain's length is counted. F012: whether `:system` may send an act that voices by T let through. F024: `counting` has one value. F028: a mark in the state for a used-up voice. F030: changing the set time of a timer that is already on in a closed lane.

## Disagreements

- `f018Red` against `f029Red`/`f029Twin`: no clash in the laws, the mistake was mine in F029. Law 32 asks a signature "for every act on a person's keys, her first key apart", and law 56's "a key is revoked by its person" does not lift it, so unsigned `dropKey` is refused and `f018Red` stands. F029 now starts from her signed revocation. `Pairs.lean:1603` (`base3 [dropKey] == [T]`), and `rec1` and `hDrop` which use `dropKey`, must turn with the mend; they are not my files.
- `f028Guard`, second clause: the break says close 352 "has other content than 351". It has the same content (a place, no starts, ends 99); it is refused `live` because 99 is ended. The conclusion stands (the clause cannot fail) and the clause is left: no history exists in which "used up" shows in a verdict.
- Shape notes taken as notes for the mender, not as changes: one person per agent in `Policy.agents` (a map keyed by agent); literals `⟨5, …⟩` under `Right.covers`.

## The rows of "Not said": whose each is

- The core's: F110 and F111 (which word a verdict says, and the order of `Line.answer`'s checks, are the judge's own behaviour; guarded above); F118 in part (the lane is an input of the id: F122's guard; its bytes and hash are a build's).
- A build's: F107 (the door's: law 49 puts the check before the depot, the core has no door); F108 (the core already answers a repeat with its kept refusal); F113 (build E: the core has `:replaces` needing see and the stale rule); F114 (builds D and level 2; the order they are held to is `judge`'s: live, backed, the refusers; not checked against `MACHINE.md`); F115 (the core judges the making act's shape); F116 (the core has the vault entry, the hand, the right to make lanes and their ends); F119 (stored form: `Sender.key` already says which key, and with one scheme no verdict reads it); F120 (the core has no `:version`); F121 (the core's `Place` has the four kinds).
- A statement's: F109 (section C, `aStoredRuleCanOnlyRefuse`: gate 1 §4 item 2 narrows it); F112 (section G, and the page's words after it: a sentence about `readLayers`); F117 (each section its own, in stage 2).

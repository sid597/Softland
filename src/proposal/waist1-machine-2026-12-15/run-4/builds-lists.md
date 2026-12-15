# The builds' lists (run 4)

For each of B to F, and for the harness, the rows of `R3/ledger.md` it must
follow, **whatever the row's mark** (rule 8): run 3's list of faults took
only rows marked "fault", so E and F never saw the defaults that rows
marked "theirs" give them. "Line" is the row's line in `R3/ledger.md` (row
K*n* is at line 41 + *n*).

What a row asks of the build:

- **mend**: a fault of the build;
- **take**: a default the build takes, until it is data;
- **leave**: a point the build already holds, to keep as it is;
- **follow**: the core changes in edition 3 (a fault of the core, or an
  answer the core now holds), and the build's sentence will show it.

Read: every row of run 3 (K250 to K315) and every earlier row that names a
build (the build reports' rows K169 to K239, and K023, K030, K031, K032,
K056, K168, K241, K246). A row is put on a build by the build's files
(`proofs/compare/builds.edn` on `path2/conformance`) and the harness's
causes: B `gate/stands.clj` (standing, lends, narrowing, releases); C
`gate/voices.clj`, `silence.clj`, `signing_keys.clj` (owner acts, voices,
the clock, keys); D `record/judged.clj`, `gate/editions.clj`,
`gate/live.clj` (the record of ids, editions, `liveWith`); E
`read_path/cover.clj`, `fence.clj` (reads, receipts); F `gate/kinds.clj`,
`allowed.clj`, `intents.clj` (the table of kinds, levels, refusers, limits
and counts, rules, intents). That placing is this page's reading: a builder
who finds a row lands in another build's code says so in its report.

**Added by the runner, 20:10:** the harness's second round sorted the
differences on the new kinds of case (agents, draft lanes, narrowings) by
cause, in `R4/harness-now.md`, section "Round 2". Each build reads its rows
there as part of its list: new lines for B (11 draft cases, 2 guards) and F
(2 making cases), C's 3 guards, D's 591 under K309 (`draft-live`), and
what goes away at the freeze (E's 91 under C12; six `_false` histories
under C3). Its causes are worked by hand from the smallest cases against
edition 2, not checked in Lean.

## The harness (`path2/conformance`)

| Row | Line | Mark | What | Laws |
|---|---|---|---|---|
| K226 | 267 | theirs | **take**: a cell's rows are compared as a set; which row shows as newest is a read's default that can change | 39 |
| K254 | 295 | same as K226 | **take**: the same, for E's 563 | 39 |
| K225 | 266 | fault | **mend**, if the level-2 cause "order" is the order of checks: one order, the machine's, so a refusal carries one name (if it is a cell's row order, K226 takes it) | 2, 4 |
| K255 | 296 | fault | **mend** after the freeze: E is given whose agent an agent is from the base's record, never from the root of its lend (`agent-of-root` in `e.clj`) | 40, 43, 60 |
| K310 | 351 | same as K255 | **mend**: the receipts' half, with K255 | 40, 43, 60 |
| K253 | 294 | his, answered (R1) | **take**: a generated agent's record is made by its person, under an id made from her as the core models it; a second person's claim on it is among the cases | 54, 60 |
| K313 | 354 | fault | **follow**: of two claims on one agent, the second is refused | 40, 43, 55, 60 |
| K315 | 356 | same as K253 | **take**, with K253 | 60 |
| K249 | 290 | fault | **follow**: an act's id holds its lane, so two lanes never share one, in the case text on both sides | 54 |
| K269 | 310 | fault | **follow**: act ids as the frozen core models them | 54 |
| K283 | 324 | his, answered (R2) | **follow**: an item's id is made from its act's id and its index, on both sides | 26, 54, 59 |
| K233 | 274 | fault | **mend in part**: the base's record of whose agent an agent is enters the cases (stage 5, now); the base's other acts stay counted as not built | 9, 22, 44, 55, 60 |
| K234 | 275 | fault | **leave**, counted apart: the sign-in check is the store track's (briefs A and H) | 16, 30 |
| K235 | 276 | fault | **leave**, counted apart: the key signature is brief A's; A's sentence if `path2/act-door` holds it | 32 |
| K231 | 272 | fault | **leave**, counted apart: no build judges the making of a lane | 55 |
| K232 | 273 | fault | **leave**, counted apart: a vault entry, a change of the policy by its hand, the end of a hand or of a right to make lanes | 22, 48, 55 |
| K230 | 271 | later | **leave**, counted: no build wrote an upload | 46, 47 |
| K236 | 277 | fault | **leave**: D keeps no judging-point time in a part; the run prints the count | 7 |
| K237 | 278 | fault | **leave**: E has no function for a taken act's receipt | 40 |
| K238 | 279 | fault | **leave**, counted: F's refusers are asked only after Live and Backed | — |
| K177 | 218 | fault | **leave**: the harness holds B's readings of law 24 | 24 |
| K192 | 233 | fault | **leave**: the harness holds C's assumed inputs | 16 |
| K221 | 262 | same as K031 | **leave**: B and C are passed the ids an act names (law 59, Q1; run 3's `fd2ea315`) | 59 |

Read, on no list: K239 (later, nothing left).

## B (`path2/stands`)

| Row | Line | Mark | What | Laws |
|---|---|---|---|---|
| K222 | 263 | fault | **leave**: a lend to herself is taken, as the machine (B follows since `32b304ff`) | 24, 25 |
| K223 | 264 | fault | **leave**: passing an empty right needs the right to give, as the machine | 24 |
| K284 | 325 | same as K222 | **leave**: B's run-3 reading of law 24 against the machine is struck; K222 holds | 24 |
| K285 | 326 | same as K223 | **leave**: as K223 | 24 |
| K171 | 212 | fault | **follow**: "her own agent" is read from the base's record (law 60), never a default yes; the record is under an id made from her (R1) | 24, 60 |
| K245 | 286 | same as K171 | **follow**, with K171 | 24 |
| K175 | 216 | fault | **mend**, or say in the report that no sentence asks it: "the same four can see it" | 28 |
| K267 | 308 | fault | **follow**: a lender sees what she lent below her only while her own lend stands | 25, 28 |
| K172 | 213 | fault | **leave**: B asks that a release is sent by a person and held by stored code | 45 |
| K174 | 215 | same as K055 | **follow**: a narrowing keeps the id and caps what was lent from it (Q11 row 5) | 25, 26 |
| K281 | 322 | fault | **follow**: a later narrowing only narrows; a narrowing of an ended permission is refused | 25, 26 |
| K307 | 348 | fault | **follow**: a narrowing to one exact act narrows the cover (`Right.meet`); a draft write names the id it stands on | 25, 26, 29, 59 |
| K265 | 306 | fault | **follow**, where B answers see: see on one exact act is not see on the part | 29 |
| K252 | 293 | fault | **leave**: B reads standing only from the ids the act names (run 3); a see right a rule reads through is standing too | 59; Q1 |
| K283 | 324 | his, answered (R2) | **follow**: an act that names an item not hers is refused in the same words as one that names an item not there | 59 |
| K276 | 317 | fault | **follow**: `Backed` checks the holder for every kind; `:system` holds nothing, so a lend to it is refused | 5, 23, 59 |
| K291 | 332 | fault | **follow**: a release held by another and named by the sender is refused | 59 |
| K289 | 330 | fault | **follow**, if B judges a start's holder: a right to make lanes held by an agent is refused in the base | 25 |
| K287 | 328 | fault | **follow**: a hand lent as a piece meets the maximum of a chain of lends | 44 |
| K294 | 335 | fault | **follow**: in a draft lane, a lend from or an end standing on a right its lender has ended is refused (`.lenderAbove`; `liveWith` is D's) | 24, 25 |
| K295 | 336 | fault | **follow**: in a draft lane, `:replaces` needs see on the right named, not any standing outside | 39, 44 |
| K306 | 347 | fault | **follow**: a release ends when the see it was lent from ends | 45 |
| K259 | 300 | fault | **follow**: a lend of a hand to her own agent is taken and sits where the hand sits | 22, 24, 57, 60 |

Read, on no list: K169, K170 (later, the interpreters), K173 (later,
nothing left), K176 (same as K085: on F's list).

## C (`path2/voices`)

| Row | Line | Mark | What | Laws |
|---|---|---|---|---|
| K032 | 73 | fault | **leave**: a challenge is against one ownership, by its id | 21, 26 |
| K183 | 224 | fault | **leave**: a voice taken back after its act lands is refused | 53 |
| K229 | 270 | fault | **leave**: two "I am here"s or two challenges in one act, as the machine | 21, 53 |
| K185 | 226 | fault | **leave**: an act's content is its place, starts and ends; the owner state is kept apart | 53 |
| K189 | 230 | theirs | **take**: a voice is dead once the owner state it was given under is replaced, a value of the owner state | 53 |
| K179 | 220 | same as K063 | **take**: a voice cannot be lent, a value of the owner state | 53 |
| K178 | 219 | same as K001 | **follow**: any taken act of hers on the fixed path stops her clock (Q4; C's default since run 3) | 21 |
| K188 | 229 | same as K001 | **follow**, with K178 | 21 |
| K264 | 305 | fault | **follow**: an item in a part no longer stops the clock through `answers` | 21 |
| K182 | 223 | same as K021 | **follow**: in a closed lane the owners may still switch the timer on, by T (Q15) | 20 |
| K184 | 225 | same as K003 | **follow**: law 52's list as defaults (Q3) | 22, 52, 56 |
| K190 | 231 | same as K017 | **follow**: her time runs out after the set time plus the door's two distances (Q16) | 21, 58 |
| K191 | 232 | same as K016 | **follow**: the core's default for a new first key (Q14) | 56 |
| K181 | 222 | same as K020 | **follow**: a key act sits at her keys' place in the base (Q2) | 57 |
| K180 | 221 | fault (run 4's, brief H) | **leave**: `:base?` stays an input until the join | 20, 32 |
| K256 | 297 | fault | **follow**: a person holds one seat in a lane; a second is refused | 18 |
| K280 | 321 | fault | **follow**: a voice is an act of its own, with no other items | 53 |
| K296 | 337 | fault | **follow**: a voice is used up by the one act it lets through; starts with no body are in the content | 53; Q13 |
| K293 | 334 | fault | **follow**, C's half: a closed lane takes no voice that ends the owner state | 20 |
| K309 | 350 | fault | **follow**, C's half: an owner act's seats are read only from the ownership it names (`seatsAccount`) | 59 |
| K279 | 320 | same as K129 | **follow**: where signatures are on, `:system` is not exempt | 23, 32 |
| K290 | 331 | fault | **follow**: every act on another person's keys is signed, whoever sends it | 32 |

Read, on no list: K186, K187 (later, nothing left); K192 (the harness's).

## D (`path2/line-editions`)

| Row | Line | Mark | What | Laws |
|---|---|---|---|---|
| K023 | 64 | fault | **mend**, if the input is still there: a refused act uses up its id, and the input that turns it off goes | 2, 54 |
| K194 | 235 | same as K023 | **mend**, with K023 | 2, 54 |
| K168 | 209 | same as K023 | **leave**: the sender's half of an id is checked first | 54 |
| K030 | 71 | fault | **mend**: a gate that meets a rules edition it does not hold stops its line and does not refuse (run 3's D left it, F080: if again, say why) | 4, 6 |
| K198 | 239 | same as K030 | **mend**, with K030 | 4, 6 |
| K197 | 238 | fault | **mend** to the machine: a chain of causes has the machine's maximum, as a number; if the law backs D, list it with its words | 44 |
| K196 | 237 | same as K025 | **follow**: a write into another lane goes as an intent (Q7) | 3, 15, 45 |
| K199 | 240 | same as K005 | **follow**: the fixed path is a place with its own clock | 7, 57 |
| K200 | 241 | same as K038 | **follow**: a base point counts the base's taken acts that changed its policy or a person's record | 7 |
| K201 | 242 | same as K018 | **follow**: an act that starts nothing and ends nothing is refused for its form | 7 |
| K225 | 266 | fault | **leave**: D holds the machine's order of checks (run 3) | 2, 4 |
| K236 | 277 | fault | **leave**: D keeps no judging-point time in a part | 7 |
| K249 | 290 | fault | **follow**: an act's id holds its lane | 54 |
| K269 | 310 | fault | **follow**: act ids as the frozen core models them | 54 |
| K286 | 327 | fault | **follow**: the lane inside a picked id is checked against the lane the act lands in | 54 |
| K263 | 304 | fault | **follow**: the digest is of what she sent, without the door's stamps | 54 |
| K312 | 353 | fault | **follow**: the same act signed again with another key is the same act (answered `.again`) | 32, 54 |
| K271 | 312 | fault | **follow**: an id is used once (fresh); bytes against their digest where D reads them | 46, 54 |
| K283 | 324 | his, answered (R2) | **follow**: an item's id is made from its act's id and its index; the same act again gives the same ids | 54 |
| K294 | 335 | fault | **follow**: `liveWith` lets no draft-standing id skip `stands` | 24, 25 |
| K309 | 350 | fault | **follow**, D's half: `liveWith`'s draft branch; a row is never stood on | 59 |

Read, on no list: K193 (same as K024, later), K195 (later, nothing left).

## E (`path2/read-cover-fence`)

| Row | Line | Mark | What | Laws |
|---|---|---|---|---|
| K226 | 267 | theirs | **leave**: E's line order picks the newest row, a read's default; the harness compares a cell's rows as a set | 39 |
| K254 | 295 | same as K226 | **leave**: E's 563 need not wait | 39 |
| K203 | 244 | same as K092 (theirs) | **take**: a read stops at a layer she may not see | 37 |
| K204 | 245 | theirs | **take**: she is told where a read stopped | 37 |
| K205 | 246 | theirs | **take**: a writer who cannot see a part learns law 36's three things, not her count | 36 |
| K202 | 243 | later | **take**, until a rule says what it reads: `:reads-the-part?` tells the least | 36 |
| K206 | 247 | same as K093 | **follow**: an agent's refused act is read by the person whose agent it is (Q12; E since run 3) | 40 |
| K255 | 296 | fault | **follow**: with no record, an agent's refusal is read by its sender and the lane's owners only | 40, 60 |
| K310 | 351 | same as K255 | **follow**, with K255 | 40, 43, 60 |
| K253 | 294 | his, answered (R1) | **follow**: the person whose agent it is is the one its id is made from | 60 |
| K277 | 318 | fault | **follow**: a read for an agent; a receipt shows no hidden count and she can raise it; the base's cap and global rules are among what judges her | 36, 37, 40 |
| K209 | 250 | fault | **mend** what is E's of the gate's parts no build wrote: a receipt with no hidden count, that she can raise (the stale refusal is F's) | 37, 39, 40 |
| K265 | 306 | fault | **follow**: see on one exact act is not see on the part | 29 |
| K207 | 248 | fault | **leave**: law 37's sentence on a repeated layer, as narrowed; nothing to build | 37 |
| K208 | 249 | fault | **leave**: E's names lose "layer" at the join (brief H) | — |

Read, on no list: K278 (later: a stored reaction's receipt).

## F (`path2/allowed-intents`)

| Row | Line | Mark | What | Laws |
|---|---|---|---|---|
| K218 | 259 | theirs | **take**: a limit counts items started, the finest grain (stage 5, now) | 43, 44, 50 |
| K228 | 269 | same as K218 | **take**, with K218 | 43, 44, 50 |
| K258 | 299 | same as K228 | **take**: F's 80 follow the default and do not wait | 43, 44, 50 |
| K273 | 314 | fault | **follow**: a release is an item started, and is counted | 43, 44 |
| K176 | 217 | same as K085 | **follow**: an agent's count goes to the person whose agent it is (Q12) | 43 |
| K255 | 296 | fault | **follow**: with no record, an agent's count is its own, as a party | 43, 60 |
| K310 | 351 | same as K255 | **follow**, with K255: not counted to the lender | 43, 60 |
| K210 | 251 | fault | **mend**, if not there: a column for one owner's give, apart from the holder's `:give` | 22, 28, 52, 56 |
| K217 | 258 | fault | **mend**: the pace of making lanes and a door's distances have a kind in the table | 55, 58 |
| K211 | 252 | fault | **follow**: where a vault entry and "she has signed in" sit (Q2) | 48 |
| K215 | 256 | same as K034 | **follow**: where a right to make lanes sits (Q2) | 57 |
| K212 | 253 | fault | **leave**: a challenge at level 0 | 19 |
| K213 | 254 | fault | **leave**: a sign-in way is an item ended | 30 |
| K214 | 255 | fault | **leave**: a row lasts until replaced | 39 |
| K227 | 268 | fault | **leave**: end levels as the machine's | 19 |
| K220 | 261 | fault | **leave**: a removal by silence is told from the owner state's form | 20 |
| K056 | 97 | theirs | **leave**: which rows are intents is the part's; the default in `intents.clj` | 15 |
| K252 | 293 | fault | **follow**, where a rule's refuser reads what she may see: from the see right the act names | 13, 59 |
| K261 | 302 | fault | **follow**, the same reading for the stale refusal: see on the right she stands on | 39, 59 |
| K282 | 323 | fault | **follow**: a blind `:replaces` is refused whatever the cell holds | 39 |
| K293 | 334 | fault | **follow**, F's half: a narrowing is not held to a limit | 19 |
| K259 | 300 | fault | **follow**: a lend of a hand to her own agent sits in the policy; an act on a piece standing on it does not take T | 22, 57, 60 |
| K270 | 311 | fault | **follow**: a ceiling on one turn; no lifetime count before the refuser | 49, 51 |
| K289 | 330 | fault | **follow**, if F judges where a maker sits: a right to make lanes is held by a person only | 25 |

Read, on no list: K216, K219, K246 (later).

## Run 3's rows on no list

K250 (law 3's words), K251, K257, K260, K262, K266, K288, K308, K311, K314
(statements), K268, K275, K292 (core definitions no build reads), K272,
K305 (uploads, not built), K274 (later, the interpreters), K297 to K304 (the
fusion). Of the earlier rows that name a build: K241 (merging is his, at
deploy).

# The builds' lists (run 5, the core's fourth edition)

Run 4's `R4/builds-lists.md`, brought to run 5 (`R5/M-edition-4.md`). For
each of B to F, and for the harness, the rows of `R3/ledger.md` it must
follow, **whatever the row's mark** (rule 8). "Line" is the row's line in
`R3/ledger.md` (row K*n* is at line 41 + *n*, through K350 at 391); a point
with no ledger row gives its file and line instead.

**Rounds (change 4).** Each of B to F gets **two rounds** against the frozen
core of edition 4. What a third round would mend is a line on this page (or
in the build's report), not a round. A round of a build is made on its own
branch in its own worktree. Stage 5's order: the harness brought to the
frozen core, then change 7 (below, "The harness", last table), then each
build's two rounds, then the whole step.

What a row asks of the build:

- **mend**: a fault of the build;
- **take**: a default the build takes, until it is data;
- **leave**: a point the build already holds, to keep as it is (a row done
  or already so in run 4 stays "leave" unless edition 4 changes it);
- **follow**: the core changes in edition 4 (a fault of the core, or an
  answer the core now holds), and the build's sentence will show it.

Read: run 4's lists whole, with each row's state after run 4 (the build
reports' first tables on their branches; `R4/costs.md`, "Rule 8";
`R4/START.md` 21:31 to 22:41; `R5/V-report.md` and `R4/night/sign-in.md`
for C's and the harness's work since); run 4's rows K316 to K350 (ledger
lines 357 to 391); K217 (line 258); `R5/faults-before-act-1.md`;
`R5/sitting-3-answers.md`, "For the core's fourth edition" (line 393 on)
and "For brief H and for the callers" (line 435 on). A row is put on a
build by the build's files: B `gate/stands.clj` (standing, lends,
narrowing, releases); C `gate/voices.clj`, `silence.clj`,
`signing_keys.clj` (owner acts, voices, the clock, keys); D
`record/judged.clj`, `gate/editions.clj`, `gate/live.clj` (the record of
ids, editions, `liveWith`); E `read_path/cover.clj`, `fence.clj` (reads,
receipts); F `gate/kinds.clj`, `allowed.clj`, `intents.clj` (the table of
kinds, levels, refusers, limits and counts, rules, intents). That placing
is this page's reading: a builder who finds a row lands in another build's
code says so in its report.

Branch heads read for this page (16 December): B `fc587a88`, C `5a4b4dac`
(brief V's mend, after run 4), D `b980d645`, E `94b0777c`, F `e62193d3`,
the harness `aef61567` (N2's sign-in `889ffb2c`, V's run), A
`path2/act-door` `48550e64` (A2 part 1; `builds.edn` still pins A at
`945f0dda`).

## The harness (`path2/conformance`)

Run 4's rows, with their state after run 4 and the night:

| Row | Line | Mark | What | Laws |
|---|---|---|---|---|
| K226 | 267 | theirs | **leave**: a cell's rows are compared as a set; which row shows as newest is a read's default | 39 |
| K254 | 295 | same as K226 | **leave**: the same, for E's 563 | 39 |
| K225 | 266 | fault | **leave**: the harness's "order" mended in rounds 5 to 7 (0 left at `8302e449`) | 2, 4 |
| K255 | 296 | fault | **leave**: whose agent an agent is from the base's record; `e.clj` sets the root after the agents record (round 2), `root-of` by F's `count-root` (round 7) | 40, 43, 60 |
| K310 | 351 | same as K255 | **leave**, with K255 | 40, 43, 60 |
| K253 | 294 | his, answered (R1) | **mend** (change 7): a generated agent is made from its person (`a<p>_<n>`); the generator's `aN` goes (`R4/night/sign-in.md`, Task 5, "The agents"); a second person's claim is among the cases | 54, 60 |
| K313 | 354 | fault | **follow**: of two claims on one agent, the second is refused | 40, 43, 55, 60 |
| K315 | 356 | same as K253 | **mend**, with K253 | 60 |
| K249 | 290 | fault | **follow**: an act's id holds its lane; real once the builds are held under `.v5` through A's door | 54 |
| K269 | 310 | fault | **follow**: act ids as the frozen core models them, through A's door | 54 |
| K283 | 324 | his, answered (R2) | **follow**: an item's id is its act's id and its index, `<act>#<i>`, on both sides (change 7) | 26, 54, 59 |
| K233 | 274 | fault | **mend**: the base's first acts enter the cases (F1, below); the base's other acts not built stay counted | 9, 22, 44, 55, 60 |
| K234 | 275 | fault | **leave**: the sign-in is the harness's stand-in, `join/signed-in?` (`889ffb2c`); the store's check is brief H's (row "sign-in stand-in", below) | 16, 30 |
| K235 | 276 | fault | **leave**, counted apart: the key signature is brief A's; sentence 11 does not ask a signature against a key | 32 |
| K231 | 272 | fault | **leave**, counted apart: no build judges the making of a lane | 55 |
| K232 | 273 | fault | **leave**, counted apart: a vault entry, a change of the policy by its hand, the end of a hand or of a right to make lanes | 22, 48, 55 |
| K230 | 271 | later | **leave**, counted: no build writes an upload (319 + 77 in sentence 9 at `66888705`) | 46, 47 |
| K236 | 277 | fault | **leave**: D keeps no judging-point time in a part | 7 |
| K237 | 278 | fault | **leave**: E has no function for a taken act's receipt | 40 |
| K238 | 279 | fault | **leave**, counted: F's refusers are asked only after Live and Backed | — |
| K177 | 218 | fault | **leave**: the harness holds B's readings of law 24 | 24 |
| K192 | 233 | fault | **leave**: the harness holds C's assumed inputs | 16 |
| K221 | 262 | same as K031 | **leave**: B and C are passed the ids an act names | 59 |

Added for edition 4:

| Row | Line | Mark | What | Laws |
|---|---|---|---|---|
| K217 | 258 | fault | **follow**: edition 4's table gains the two kinds F holds (the door's pace of making lanes, the door's distances; `M-edition-4.md` stage 1); sentence 7 compares F's `:lanes-pace` and `:door-distances` with them, and passes or names the field | 55, 58 |
| K318 | 359 | his, answered (A) | **take**: when an upload is compared, the writer of an agent's bytes is its person; a run's bytes stay with the person at the root of its lend. Uploads stay counted, not compared, until a build writes one | 43, 47 |
| K332 | 373 | fault | **follow**: the lane inside an id is the lane the act arrives at; a case whose id was made for another lane (the same red brief H takes, `faults-before-act-1.md:26`) | 54 |
| K336 | 377 | fault | **follow**: a stored reaction's refused row is not read by the lender; the receipts' root in `e.clj` and `run-history` as edition 4's `Line.seenBy` | 40, 43 |
| K341 | 382 | fault | **follow**: a closed lane takes any voice (sitting 3, line 6); the act it is for is what is judged | 20, 21 |
| K344 | 385 | fault | **follow**: a base act's kept point names the state its verdict read; the harness's `policy-at` reads that point | 2, 7 |
| K346 | 387 | fault | **follow**: a content names an act's own items by index (`<act>#<i>`), as A's `door/ids.clj` `item-id` (act id and index) | 53, 54 |
| K347 | 388 | fault | **follow**: the generator draws a row held by its sender (or the machine refuses another holder) | 43, 53, 54 |
| K348 | 389 | fault | **follow**: case text and generator write `:based-on` once per act, outside the content, a map from an id to a whole number (sitting 3, line 2) | 39, 53, 54 |
| F1 | `R5/faults-before-act-1.md:30`; `sitting-3-answers.md:395` | (act 1) | **mend**: the base starts from its first acts, not a given state: her first key, unsigned; her seat and the base's first owner state, signed with that key; each with the deploy stamp. Compared where a build has the kind (C keys and owner acts, D placing, F's `:signed-in?`), the rest counted apart | 16, 23, 31, 56 |
| Deploy stamp | `sitting-3-answers.md:402`; `M-edition-4.md:37` | (act 1) | **mend**: `join/signed-in?` takes the deploy's outcome in place of a sign-in way only in the base, only from the first owner, only until the policy has ever held a way; `:system` sends nothing (the pol0 cases where `:system` sends go) | 16, 23, 31 |
| Sign-in stand-in | `faults-before-act-1.md:31`; `R4/night/sign-in.md:122` | (act 1) | **leave** until brief H is built: keep `join/signed-in?`; once H's step exists, ask H's check (its sentence 8) and drop the harness's own | 30, 31 |
| Voice on nothing | `R5/V-report.md:162`; `faults-before-act-1.md:29` | (act 1) | **mend**: the generator always draws a voice standing on her ownership (`gen.clj`, `:voice`); draw one naming nothing and one naming a replaced state (V's vvo1 to vvo3) so sentence 4 and 9 show C's third check | 53, 59 |
| Exact cover | `sitting-3-answers.md:409`; `faults-before-act-1.md:28` | (session's line) | **follow**: cases of a second act under one exact-act cover (another pick, the same content) | 26, 29 |
| Everyone | `sitting-3-answers.md:405` (line 7) | (session's line) | **follow**, if edition 4 gains a party that is everyone: draw a give to everyone by an owner and by a holder of give only | 24 |

Change 7 (`M-edition-4.md:125`): after the freeze the builds are held under
the table the statements are proved of (`Table.v5`, as edition 4 has it),
through A's door. What `R4/night/sign-in.md` (Task 5, lines 137 to 207)
says that takes:

| Row | Line | Mark | What | Laws |
|---|---|---|---|---|
| T1, the ids | `sign-in.md:175` | change 7 | **mend**: each act's starts get the door's ids; A makes an item's id from the act's id and its index (`door/ids.clj` `item-id`, a hash); the machine names the pair `<act>#<i>`; the harness maps one to the other by the pair, as sentence 11 does for act ids | 54 |
| T2, the names | `sign-in.md:181` | change 7 | **mend**: every later name of a made item is carried in the Clojure generator, as `toV5` does in Lean: `src`, `replaces`, stands, ends, an owner state's seats, a voice's content; the generator draws act ids and names `<act>#<i>`, not `:fresh` numbers; level 1 carries the act's own names too (its `v5Differs` `else` branch carries none) | 54, 59 |
| T3, the agents | `sign-in.md:187` | change 7 | **mend**, with K253: agents made from a person; `.v3` cases of an agent's start sent by another stop being drawn as lawful (Core 1676) | 60 |
| T4, the machine | `sign-in.md:191` | change 7 | **mend**: `Ask.lean` and `run` switch from `.v3` to edition 4's `.v5`; the `.v5`/`.v3` count (`MACHINE_V5`, `v5Differs`) is then not needed | — |
| T5, two processes | `sign-in.md:193` | change 7 | **mend**: A's `act.clj` is the new form and B to F load today's, so A runs in its own JVM (`a.clj`); the cases go through A first and come back with the made ids, which B to F then read. Moving B to F onto A's form is their builders' work, not the harness's | — |
| T6, string ids | `sign-in.md:199` | change 7 | **mend** or a line for each build: whether B to F take a string id everywhere they take a number today (sorting or arithmetic on ids); not read | — |
| T7, A's commit | `proofs/compare/builds.edn` on `path2/conformance` | change 7 | **mend**: `:A` is pinned at `945f0dda`; `path2/act-door` is at `48550e64` and A2's second part is still to come. Pin A at the commit the runner names, read with `git show path2/act-door:<path>`; the branch and its worktree are never changed | — |

Read, on no list: K239 (later, nothing left).

## B (`path2/stands`)

| Row | Line | Mark | What | Laws |
|---|---|---|---|---|
| K222 | 263 | fault | **leave**: a lend to herself is taken, as the machine (already so) | 24, 25 |
| K223 | 264 | fault | **leave**: passing an empty right needs the right to give (already so) | 24 |
| K284 | 325 | same as K222 | **leave**: as K222 | 24 |
| K285 | 326 | same as K223 | **leave**: as K223 | 24 |
| K171 | 212 | fault | **leave**: her own agent read from the base's record, `:own-agent?` (done) | 24, 60 |
| K245 | 286 | same as K171 | **leave**, with K171 | 24 |
| K175 | 216 | fault | **mend**, or say again that no sentence asks it: "the same four can see it" (not done in run 4: B has no "who may see this item") | 28 |
| K267 | 308 | fault | **mend**, with K175: a lender sees what she lent below her only while her own lend stands (not done in run 4) | 25, 28 |
| K172 | 213 | fault | **leave**: a release sent by a person and held by stored code (already so) | 45 |
| K174 | 215 | same as K055 | **leave**: a narrowing keeps the id and caps what was lent from it (done) | 25, 26 |
| K281 | 322 | fault | **leave**: a later narrowing only narrows (done) | 25, 26 |
| K307 | 348 | fault | **leave**: a narrowing to one exact act meets the cover; `may-write` (done, round 3) | 25, 26, 29, 59 |
| K265 | 306 | fault | **leave**: see on one exact act is not see on the part (done) | 29 |
| K252 | 293 | fault | **leave**: standing only from the ids the act names (done) | 59; Q1 |
| K283 | 324 | his, answered (R2) | **leave**: an item not hers refused in the same words as one not there (done) | 59 |
| K276 | 317 | fault | **leave**: `Backed` checks the holder; `:system` holds nothing (already so) | 5, 23, 59 |
| K291 | 332 | fault | **leave**: a release held by another and named is refused (done) | 59 |
| K289 | 330 | fault | **follow**, if B judges a start's holder: a right to make lanes held by an agent is refused (not B's kind in run 4) | 25 |
| K287 | 328 | fault | **follow**: a hand lent as a piece meets the maximum of a chain of lends (not B's kind in run 4) | 44 |
| K294 | 335 | fault | **follow**: in a draft lane, a lend from a right its lender has ended is refused (partly in run 4: `:names-what-does-not-stand`; `liveWith` is D's) | 24, 25 |
| K295 | 336 | fault | **follow**: in a draft lane, `:replaces` needs see on the right named (not B's kind in run 4) | 39, 44 |
| K306 | 347 | fault | **leave**: a release ends when the see it was lent from ends (already so) | 45 |
| K259 | 300 | fault | **leave**: a lend of a hand to her own agent is taken and sits where the hand sits (round 3, C2) | 22, 24, 57, 60 |
| K317 | 358 | same as K295 | **follow**, with K295: an agent's standing in its draft (a lend of a right to make lanes) carries no see; see comes by her lend to her own agent | 29, 39, 55, 59 |
| K328 | 369 | later | **leave**: a row naming another's voice is refused in the words of an id not there (round 3, "another's voice") | 59 |
| K338 | 379 | fault | **leave**: B reads standing only from the named ids; the refusal's word (`.live` against `.backed`) is D's Live (on D's list) | 59 |
| Exact cover | `sitting-3-answers.md:409`; `faults-before-act-1.md:28` | (session's line) | **mend**: a cover of one exact act is used up by the act it lets through; a second act under it (another pick) is refused. B holds `:exact` (`stands.clj:103` to `158`) and does not use it up. Which act used it is kept by the record (D), if B needs to read it | 26, 29 |
| Everyone | `sitting-3-answers.md:405` (line 7); `stands.clj:41` | (session's line) | **follow**: giving to everyone is apart from the right to give; until a permission can carry it, only an owner gives to everyone (`:anyone`, `:anyone-signed-in` holders) | 24 |

Read, on no list: K169, K170 (later, the interpreters), K173 (later,
nothing left), K176 (on F's list).

## C (`path2/voices`)

| Row | Line | Mark | What | Laws |
|---|---|---|---|---|
| K032 | 73 | fault | **leave**: a challenge is against one ownership, by its id; but see K319 | 21, 26 |
| K183 | 224 | fault | **leave**: a voice taken back after its act lands is refused | 53 |
| K229 | 270 | fault | **leave**: two "I am here"s or two challenges in one act are taken, as the core (round 3) | 21, 53 |
| K185 | 226 | fault | **leave**: an act's content is its place, starts and ends; the owner state apart | 53 |
| K189 | 230 | theirs | **take**: a voice is dead once the owner state it was given under is replaced (done) | 53 |
| K179 | 220 | same as K063 | **take**: a voice cannot be lent, a value of the owner state | 53 |
| K178 | 219 | same as K001 | **leave**: any taken act of hers on the fixed path stops her clock | 21 |
| K188 | 229 | same as K001 | **leave**, with K178 | 21 |
| K264 | 305 | fault | **leave**: an item in a part does not stop the clock through `answers` | 21 |
| K182 | 223 | same as K021 | **leave**: in a closed lane the owners may switch the timer on (done) | 20 |
| K184 | 225 | same as K003 | **leave**: law 52's list as defaults | 22, 52, 56 |
| K190 | 231 | same as K017 | **leave**: her time runs out after the set time plus the door's two distances | 21, 58 |
| K191 | 232 | same as K016 | **leave**: the core's default for a new first key | 56 |
| K181 | 222 | same as K020 | **leave**: a key act sits at her keys' place (done, round 2) | 57 |
| K180 | 221 | fault (brief H) | **leave**: `:base?` stays an input until the join | 20, 32 |
| K256 | 297 | fault | **leave**: one seat per person in a lane | 18 |
| K280 | 321 | fault | **leave**: a voice is an act of its own | 53 |
| K296 | 337 | fault | **leave**: a voice is used up by the one act it lets through | 53; Q13 |
| K293 | 334 | fault | **mend**, C's half turned by edition 4: a closed lane takes **any** voice (K341, sitting 3, line 6); run 4's "takes no voice that ends the owner state" goes | 20 |
| K309 | 350 | fault | **leave**, C's half: seats read from the ownership the act names (done); see K316 | 59 |
| K279 | 320 | same as K129 | **leave**: where signatures are on, `:system` is not exempt | 23, 32 |
| K290 | 331 | fault | **leave**: every act on another person's keys is signed by a key its sender holds now (done, round 2) | 32 |
| K316 | 357 | fault | **follow**: an owner act is refused for a live ownership of hers it does not account for (law 17, `seatsAccount` stays); K309's note holds for `liveWith` only | 17, 18, 59 |
| K319 | 360 | fault | **follow**: edition 4 says whether a challenge is against the person or her seat; if the person, a re-seat by T no longer clears an open challenge, and K032's "one ownership, by its id" is read again | 18, 21, 26 |
| K320 | 361 | same as K290 | **leave**: the owners' revoke is signed by a key of its sender's, as K290 | 32, 56 |
| K321 | 362 | fault | **follow**: a closed lane takes the narrowing of a permission (law 20 at the sixth pass) | 19, 20, 25, 26 |
| K324 | 365 | same as K346 | **follow**, with K346 | 53, 54 |
| K325 | 366 | fault | **leave**: a first-ever key by signing in; T only for the owners' leave (`:first-key-means :first-ever`) | 56 |
| K341 | 382 | fault | **mend**, with K293: the level of what a voice is for no longer decides what a closed lane takes (`voices.clj` `ends-only-take-away` and the timer-on test read the act, not the voice) | 20, 21 |
| K345 | 386 | fault | **leave**: closed by sitting 3, line 6; a voice gains no field | 2, 20, 53 |
| K346 | 387 | fault | **follow**: the content a voice agrees to names the act's own items by index (A2's N1) | 53, 54 |
| K347 | 388 | fault | **follow**: a row's holder in the content is its sender | 43, 53, 54 |
| K348 | 389 | fault | **follow**: `:based-on` is per act, outside the content a voice agrees to | 39, 53, 54 |
| K349 | 390 | fault | **follow**: law 21 reads the act's sender; under C's default (K179, no lent voice) nothing changes; if a voice is lent, her agent's voice does not stop her clock | 21, 43, 53, 60 |
| Voice on nothing | `R5/V-report.md:162`; `faults-before-act-1.md:29` | (act 1) | **mend**: `voice-checks` `:not-an-owner` reads her seat in the owner state the voice is given under (`counts-for`, `voices.clj:153`), not what the act stands on; the machine refuses a voice naming no ownership of hers (`herself`, `ownsNow`). Read law 53 (a voice under a replaced state is dead and taken, K189) against `herself` first; ask `stands-on-her-ownership?` as V did for "I am here" and a challenge | 53, 59 |
| F1, the base's first acts | `faults-before-act-1.md:30`; `sitting-3-answers.md:395` | (act 1) | **follow**: her first key, unsigned, at deploy; her seat and the base's first owner state, signed with it (road (b)); `:system` sends nothing | 16, 23, 31, 56 |
| Deploy stamp | `sitting-3-answers.md:402`; `signing_keys.clj:68` | (act 1) | **follow**: `:not-signed-in` takes the deploy's outcome in place of a sign-in way only in the base, only from the first owner, only until the policy has ever held a way | 16, 31 |

Read, on no list: K186, K187 (later, nothing left); K192 (the harness's);
K323 (later, nothing left: K178 holds).

## D (`path2/line-editions`)

| Row | Line | Mark | What | Laws |
|---|---|---|---|---|
| K023 | 64 | fault | **leave**: a refused act uses up its id; the input is gone (done, round 2) | 2, 54 |
| K194 | 235 | same as K023 | **leave**, with K023 | 2, 54 |
| K168 | 209 | same as K023 | **leave**: the sender's half of an id is checked first | 54 |
| K030 | 71 | fault | **leave**: an edition the gate does not hold stops the line, `[:stopped e]` (done, round 2) | 4, 6 |
| K198 | 239 | same as K030 | **leave**, with K030 | 4, 6 |
| K197 | 238 | fault | **leave**: `:max-causes` 8, a number (done, round 2) | 44 |
| K196 | 237 | same as K025 | **follow**: a write into another lane goes as an intent | 3, 15, 45 |
| K199 | 240 | same as K005 | **follow**: the fixed path is a place with its own clock | 7, 57 |
| K200 | 241 | same as K038 | **follow**: a base point counts the base's taken acts that changed its policy or a record | 7 |
| K201 | 242 | same as K018 | **follow**: an act that starts and ends nothing is refused for its form | 7 |
| K225 | 266 | fault | **leave**: the machine's order of checks | 2, 4 |
| K236 | 277 | fault | **leave**: no judging-point time in a part | 7 |
| K249 | 290 | fault | **follow**: an act's id holds its lane | 54 |
| K269 | 310 | fault | **follow**: act ids as the frozen core models them | 54 |
| K286 | 327 | fault | **follow**: the lane inside a picked id is checked against the lane the act lands in | 54 |
| K263 | 304 | fault | **follow**: the digest is of what she sent, without the door's stamps | 54 |
| K312 | 353 | fault | **follow**: the same act signed again with another key is the same act | 32, 54 |
| K271 | 312 | fault | **follow**: an id is used once; bytes against their digest where D reads them | 46, 54 |
| K283 | 324 | his, answered (R2) | **follow**: an item's id is its act's id and its index; the same act again gives the same ids | 54 |
| K294 | 335 | fault | **leave**: `liveWith` lets no draft-standing id skip `stands` (done, `:outside`) | 24, 25 |
| K309 | 350 | fault | **leave**, D's half: `liveWith`'s draft branch (done) | 59 |
| K327 | 368 | later | **leave**: a lend of a hand or of the right to make lanes sits only where its source sits (`placed?`, round 4) | 7, 22, 57 |
| K332 | 373 | fault | **follow**, with K286: the lane inside an id is the lane the act arrives at | 54 |
| K338 | 379 | fault | **follow**: Live's test of what an act ends reads only the rights the act names, so a see held and not named does not move `.live` to `.backed` (D's Live inputs, `:outside` and the named-see input of run 4's third round) | 59 |
| K344 | 385 | fault | **follow**: a base act's kept point names the state its verdict read, never a point that does not exist yet | 2, 7 |
| F1, the base's first acts | `faults-before-act-1.md:30`; `editions.clj:262` | (act 1) | **follow**: the base is no longer born with a given first owner state; its first acts are placed and judged (key, seat, owner state, with the deploy stamp) | 7, 16, 23 |

Read, on no list: K193 (same as K024, later), K195 (later, nothing left).

## E (`path2/read-cover-fence`)

| Row | Line | Mark | What | Laws |
|---|---|---|---|---|
| K226 | 267 | theirs | **leave**: E's line order picks the newest row; the harness compares as a set (left) | 39 |
| K254 | 295 | same as K226 | **leave** (left) | 39 |
| K203 | 244 | same as K092 (theirs) | **take**: a read stops at a layer she may not see (done) | 37 |
| K204 | 245 | theirs | **take**: she is told where a read stopped (done) | 37 |
| K205 | 246 | theirs | **take**: a writer who cannot see a part learns law 36's three things | 36 |
| K202 | 243 | later | **take**, until a rule says what it reads: `:reads-the-part?` tells the least | 36 |
| K206 | 247 | same as K093 | **leave**: an agent's refused act is read by its person | 40 |
| K255 | 296 | fault | **leave**: with no record, an agent's refusal is read by its sender and the owners only | 40, 60 |
| K310 | 351 | same as K255 | **leave**, with K255 | 40, 43, 60 |
| K253 | 294 | his, answered (R1) | **leave**: the person whose agent it is is the one its id is made from | 60 |
| K277 | 318 | fault | **leave**: a receipt with no hidden count, that she can raise (done) | 36, 37, 40 |
| K209 | 250 | fault | **leave**: E's part of the gate's parts no build wrote (done) | 37, 39, 40 |
| K265 | 306 | fault | **follow**: see on one exact act is not see on the part; see K329 | 29 |
| K207 | 248 | fault | **leave**: law 37's sentence on a repeated layer; nothing to build (left) | 37 |
| K208 | 249 | fault | **leave**: E's names lose "layer" at the join (brief H) (left) | — |
| K329 | 370 | fault | **follow**, likely a **mend**: edition 4 gains a read of one exact act, so a see that covers one exact act shows that act and its id; E's `cover.clj` holds no exact act today | 29, 54 |
| K336 | 377 | fault | **follow**: a stored reaction's refused row is read by its sender, the owners and an agent's person, not by the person at the root of the lend it stands on | 40, 43 |

Read, on no list: K278 (later: a stored reaction's receipt).

## F (`path2/allowed-intents`)

| Row | Line | Mark | What | Laws |
|---|---|---|---|---|
| K218 | 259 | theirs | **take**: a limit counts items started (done) | 43, 44, 50 |
| K228 | 269 | same as K218 | **take**, with K218 | 43, 44, 50 |
| K258 | 299 | same as K228 | **take**: F's 80 follow the default | 43, 44, 50 |
| K273 | 314 | fault | **leave**: a release is an item started, and counted (already so) | 43, 44 |
| K176 | 217 | same as K085 | **leave**: an agent's count goes to its person (already so) | 43 |
| K255 | 296 | fault | **leave**: with no record, an agent's count is its own | 43, 60 |
| K310 | 351 | same as K255 | **leave**: not counted to the lender | 43, 60 |
| K210 | 251 | fault | **leave**: `:owner-gives :one-owner`, a column apart from the holder's give (done) | 22, 28, 52, 56 |
| K217 | 258 | fault | **leave**: `:lanes-pace` and `:door-distances` in the policy (done in run 4). Edition 4's table gains them (`M-edition-4.md` stage 1), so sentence 7 should pass; if a field still differs, it is a name or a value, said in the report | 55, 58 |
| K211 | 252 | fault | **leave**: where a vault entry and "she has signed in" sit (already so) | 48 |
| K215 | 256 | same as K034 | **leave**: where a right to make lanes sits (already so) | 57 |
| K212 | 253 | fault | **leave**: a challenge at level 0 (left, as `Table.v3`) | 19 |
| K213 | 254 | fault | **leave**: a sign-in way is an item ended (left) | 30 |
| K214 | 255 | fault | **leave**: a row lasts until replaced (left) | 39 |
| K227 | 268 | fault | **leave**: end levels as the machine's (left) | 19 |
| K220 | 261 | fault | **leave**: a removal by silence told from the owner state's form (left) | 20 |
| K056 | 97 | theirs | **leave**: which rows are intents is the part's; the default in `intents.clj` | 15 |
| K252 | 293 | fault | **leave**: a rule's refuser reads what she may see from the named see (already so) | 13, 59 |
| K261 | 302 | fault | **leave**: the same for the stale refusal (already so) | 39, 59 |
| K282 | 323 | fault | **leave**: a blind `:replaces` is refused whatever the cell holds (done) | 39 |
| K293 | 334 | fault | **leave**, F's half: a narrowing is not held to a limit (done) | 19 |
| K259 | 300 | fault | **leave**: a lend of a hand to her own agent sits in the policy (already so) | 22, 57, 60 |
| K270 | 311 | fault | **leave**: a ceiling on one turn; no lifetime count before the refuser; `count-root` (round 3) | 49, 51 |
| K289 | 330 | fault | **leave**: an agent's making read through a lend of the right (done) | 25 |
| K321 | 362 | fault | **leave**: a narrowing only takes away (level 1, no limit); a closed lane's taking of it is C's | 19, 20 |
| K334 | 375 | fault | **mend**, in F's rounds against edition 4 (`faults-before-act-1.md:45`): a limit counts what stands now, not what was started in the part and ended since (law 51; the tables' `countHeld`) | 50, 51 |
| K340 | 381 | fault | **mend**, with K334: the limit's refuser counts only the kinds the count counts (`Kind.counted`: rows and permissions, law 19), not every start; an upload's hold is not counted | 19, 43, 44 |
| K348 | 389 | fault | **follow**: `:based-on` is per act, a map from an id to a whole number; the ceiling counts its entries, not starts that carry one (`allowed.clj:24`, `:121`) | 39, 53, 54 |
| F1, deploy stamp | `faults-before-act-1.md:30`; `sitting-3-answers.md:402`; `allowed.clj:57`, `:171` | (act 1) | **follow**: F takes `:signed-in?` as an input; the first owner's acts at deploy are signed in by the deploy stamp, under the lock that closes once (the harness passes it) | 16, 31 |

Read, on no list: K216, K219, K246 (later).

## Run 4's rows on no list

K322, K323, K326 (later, nothing left: mended before run 4's freeze; K323's
C15 holds in C's K178, K327 and K328 are on D's and B's lists as "leave");
K330, K331 (`Reached.lean`, the statements' frame); K333, K335 (`LawsDefs`,
the statements' shared definitions; F's K252 already reads the named see);
K337, K339, K342, K343 (statements, said again in edition 4; K343's core
half is the arbiter's, and A's form already refuses a payload not of its
kind); K350 (later: a read draws an ownership's giver from the act that
started it).

## Run 3's rows on no list

K250 (law 3's words), K251, K257, K260, K262, K266, K288, K308, K311, K314
(statements), K268, K275, K292 (core definitions no build reads), K272,
K305 (uploads, not built), K274 (later, the interpreters), K297 to K304 (the
fusion). Of the earlier rows that name a build: K241 (merging is his, at
deploy).

## Merged onto `path2/store`

`git -C /mnt/data/projects/Softland rev-parse --verify --quiet path2/store`
returned nothing and exit 1 on 16 December: **`path2/store` does not
exist** (the launcher makes it). So no `merge-base --is-ancestor` was run.
Each branch's head:

| Branch | Head |
|---|---|
| `path2/conformance` | `aef61567` |
| `path2/stands` | `fc587a88` |
| `path2/voices` | `5a4b4dac` |
| `path2/line-editions` | `b980d645` |
| `path2/read-cover-fence` | `94b0777c` |
| `path2/allowed-intents` | `e62193d3` |
| `path2/act-door` | `48550e64` |
| `fix/auth-before-first-act` | `e3f9f98e` |
| `fix/auth-and-deploy-readiness` | `fcffdef8` |
| `fix/store-confirmed-bugs` | `e2aec3b8` |

The runner checks again before stage 5, branch by branch, with `git -C
/mnt/data/projects/Softland merge-base --is-ancestor <branch> path2/store;
echo $?`: a round of a build is made on its own branch in its own worktree,
so a round's commits reach `path2/store` only when he merges them.

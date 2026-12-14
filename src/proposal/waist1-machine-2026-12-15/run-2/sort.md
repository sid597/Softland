# Run 2, step 1: every finding, sorted

Written 15 December 2026 by the main session of run 2. Every line is a
session's. Laws are those of `proofs/LAWS.md` as committed in `a1bb6a51`
("v3"). Nothing here changes that page.

**The four places a finding can go:**

- **page**: the machine page is wrong. `MACHINE.md` is mended, and
  [mend-list.md](mend-list.md) says what the Lean must change to follow.
- **law n**: `LAWS.md` v3 already answers it.
- **question**: the laws page has a new question. It is in
  `proofs/PASS-3.md`, under "After the third pass", as a choice (P15, P16)
  or a list line (L20 to L26).
- **store**: a matter for the store build. One line in
  [reconcile-inputs.md](reconcile-inputs.md).

A finding can go to more than one place.

## The findings of the opener, a to n

| | Finding | Goes to | Where it is placed |
|---|---|---|---|
| a | §14's test fired: Backed needs the judging point, Allowed needs the act's level, and "an act id is used once" needs the line's act ids | page; law 54; question L25; store | The first two were mended on the page in run 1 (§5's lists). The third is law 54 now: the line keeps its act ids, each with the digest and the verdict, and reads them before it judges. §3 gains that record and §14 says that its own test fired on the letter (mend-list 1). A refused act uses up its id, which touches the wording of law 2: L25. The store keeps the same record: reconcile-inputs 3 |
| b | The act of §4 carries no cause, though law 42 gives it one. Laws 44 and 45 could not be stated | page; question L26 | §4 gains a cause, stamped by the core's runner (mend-list 2). What the stamp holds, and that no gate can check it across lanes, is new: L26, marked [shape]. Laws 42, 44 and 45 are then stated in gate 1; law 44's number is pending on section L ("the mechanisms for laws 43 and 44") |
| c | An act that starts and ends nothing is taken from anyone signed in, and moves its part's clock | page; question L20 | No law speaks to it. The machine refuses it for its form (mend-list 3); the line for the laws page is L20 |
| d | The capture by a stamp ahead rides on an act that only takes away; a second capture works with a stamp behind | law 58; page; question P16 | Law 58 bounds every door stamp on both sides, a level-0 act's too (answers 14, 15). What is left for the machine: under those two bounds a removal by silence can still come early by their sum, and a timer set at or below that sum gives no time at all. `silenceTakesTheSetTime` is restated with both distances (mend-list 8). Whether the gate should add the margin itself is P16 |
| e | The core is 1,195 lines against an estimate of 330. The weight is in Backed | page; store | The estimate was a session's and was wrong; §16 already says so. "In symbols" has to show Backed whole, not squeezed, since that is where the machine is (mend-list 12). The gate's weight will sit in the same place: reconcile-inputs 14 |
| f | Today's act has no base point, no rules edition and no sign-in outcome; its id is a UUID the sender picks; two kinds of act arrive with no permission; `:based-on` can get an act refused for its form | law 5, 31, 54, 39; store | All four are today's store against v3: reconcile-inputs 1, 2, 3, 5, 6 |
| g | Two kinds of refused act could stall a gate (depth; time to refuse) | question L21; store | Law 49 holds ceilings on one act; it does not say that they bound the cost of refusing. L21. For the build: reconcile-inputs 7 |
| h | Reading a person from the base breaks what makes the second run give the same tables today | law 3, law 4, section K (answer 11); store | Each task holds the policy and each person's standing and keys by base point, and a verdict reads them at the judging point. reconcile-inputs 8. Law 4 across lanes, base and runner is a gate-1 statement and carbon's fusion |
| i | Deploy now needs a secret, `SOFTLAND_EMAIL_KEY` | store | reconcile-inputs 13, and a line in MORNING.md: setting it is Sid's |
| j | Seven clashes between the old laws, each with a checked history | laws, below | Six are closed by v3. The seventh is open in section L |
| k | Three holes mended: a place for each kind, one item per slot, every started owner state checked | page; question L22 | `MACHINE.md` §5, §6, §7 and §11 say what the mend does; nothing differs. Where an erase by T sits stays open (law 17, section L), so `anEndSitsWhereWhatItEndsSits` stays pending. One thing the check found: by laws 56 and 57 an act on a person's keys has no place at all. L22 |
| l | Four statements proved less than their plain words | page | Their words were corrected in run 1 and strong forms added. Every row of `statements.md` is read against its Lean twice in run 2: by mend-core as it holds each against v3 (mend-list 11), and by neon in `check.md`, which reads all rows, old and new |
| m | Math from neon, carbon and papers C and D that is not on the page | below | Each piece is placed in the next table |
| n | Law 56: once her last key is revoked no key is left to sign the next one | question P15 | A fork with a cost on each side, so it is a choice and not a default line. Until it is answered the Lean takes the stricter reading (mend-list 7) and marks the statement pending |

## Finding j: the clashes of `proofs-report.md` section 3, and what closes each

The report's table has eleven rows: seven it calls a clash and four it calls
a gap.

| Old laws | The history | Closed by | Left |
|---|---|---|---|
| 7 and 36 | A writer who cannot see gets two verdicts on two histories that look the same to her | Law 36 (stated, P1): what judges a writer is hers to learn, the point she was judged at among it | The two verdicts still happen. The law no longer forbids them |
| 28 and 22, 52 | One base owner gives write on the global rules; the holder changes one | Laws 56 and 22 (answer 4): the policy is not a part, so law 28 does not reach it; a change takes T unless handed by T | The hand itself has no row yet: mend-list 7, L24 |
| 28 and 32, 33 | One base owner writes another's key | Law 56 (answer 4): only a person adds a key for herself | P15 |
| 20 and 47 | No voice can be given after a close, so no erase by T | Law 20 (call 8, answer 12) with law 53: a closed lane takes an erase with the voices it needs | A lane whose timer was off at close and whose quorum is gone: section L |
| 32 and 3, 7 | A revoked key signs through a door that has not heard | Laws 32 and 7 (list 3): the key is read at the judging point. Law 58: the door's base point is at most a set distance behind. An "I am here" closes it in its lane | The window is as long as law 58's distance, which no gate can check |
| 30 and 3 | In the base, an act through an ended sign-in way is taken at its older stamp | Law 7 (list 3): the base judges an act at its own position | none |
| 21 and 30 | Ending a sign-in way lets one challenger remove the owners who signed in through it | **Not closed.** Section L, "open after the third pass". Law 22 narrows it: ending a way now takes T in the base | pending in gate 1 |
| 21 and 5 (gap) | A removal stamped one set time ahead | Law 58 (answers 14, 15) | P16 |
| 17 (gap) | A voice for a close survives a change of owners | Law 53 (answer 1): a voice is kept with the owner state it was given under and, by default, is dead once that state is replaced | The three defaults as settings: section L |
| 18 (gap) | One person holds two ownerships and reaches T alone | Law 18 (list 3): owners are counted by person, one ownership each | none |
| 39 (gap) | Three readings of "stale" | Law 39 (answer 3): a rule of the part, with "not the latest row of its cell" as the default | none |

## Finding m: the math, piece by piece

The index is the merging session's own list of 14 December (record
`«d389d8bf»`). The source passages are being copied into
[math-sources.md](math-sources.md).

| Piece | Goes to | Why there |
|---|---|---|
| The dual game: `W*`, `T* = w(O) − T + 1`, veto players, silence in dual form | the core (a definition, mend-list 10), "In symbols", and gate-1 statements | It is a few lines, and it is the whole math of section L's parked line "who could then block every change" |
| The metered evaluator `⟨c, σ⟩ ⇓ v` at cost (steps, bytes, depth), with its four roles | gate-1 statements for laws 11 and 12 over any set of operations with a cost bound; the four roles on the seeds page, marked forming | Laws 11 and 12 have no object in the machine. The exact operations are open in section L, so only what holds for every set of operations is stated; the rest is pending |
| Non-interference, one theorem with six obligations | gate 1, named in its brief | One of the two strongest theorems on the list |
| Replay under every interleaving of lanes, base and runner | gate 1 as the statement of law 4; `fusion.md` for its proof at the size of a store | Law 4 has no statement that lets the base move |
| Fusion: the fold machine equals a store with bounded tables | `fusion.md`, for carbon | It is where Rama enters (`MACHINE.md` §16, last line), and Lean judges it |
| Footprints `wr(g)`, `rd(g)`, `obs(φ)` and the frame lemma | `fusion.md` | Two acts with footprints that do not meet can be swapped; that is the lemma replay under interleaving needs |
| Non-escalation as a global invariant | gate 1, named in its brief | The other of the two strongest |
| Vetoes are kept; `S₁·(S₂·W) = (S₁ ∪ S₂)·W`; no gain from shortening the timer | gate-1 statements, beside item 2's | Cheap, and each is a law-21 fact the owner tool can lean on |
| The laws of the row monoid `(M, ▷, inherit)` | gate-1 statements for laws 37 and 38 | Law 38 has no statement yet |
| The conflict as a frontier; which resolvers commute with overlay | the seeds page, marked forming | Law 39 makes "which shows as newest" a default worked out at read. It is a read-side matter and no verdict reads it |
| Their seeds: fractional and time-bounded leases, encrypted parts, the map of information flow, proof-carrying editions | the seeds page, each marked seed | None is a law |
| Prime-implicant count, mechanism rank, proof coupling; the hold typed as a capability; the row-wise meet; the potential μ; names that used no theorem | dropped | The merging session dropped them on purpose (`«d389d8bf»`): the measures rank nothing the gate uses, μ holds only in a weak form, and the names applied no theorem. Nothing in run 1 called for one of them |

## Other findings of the reports, placed so that none is lost

| From | Finding | Goes to |
|---|---|---|
| core-report §6 | §11's "whoever W handed the part to" has no row that hands | page (mend-list 7); question L24 |
| core-report §6 | Anyone may send a T-act | Open in section L ("who may send an act that takes T once its voices are in"). Pending in gate 1 |
| core-report §7 | "One's own agent" (law 24) is not checked: no page records whose an agent is | Law 55 and law 47 read it as the person at the root of its lend. The Lean already has that fold. mend-list 6 |
| core-report §7 | "I am here" is unsigned on both tables | Laws 21 and 32 (answer 2): signed where signatures are on. mend-list 9 |
| core-report §7 | Two forms of stored rule, with no switch for P10 | Law 13 (answer 13) differs from call 4 only for a rule that reads its part on some acts. A third form is needed to show it. mend-list 9 |
| proofs-report §9 | A vault entry sits on the fixed path in the model; no law says where | Law 48 makes the vault a store of its own, and law 31 keeps an email out of every line. Erasing another's entry takes T, and where such an act sits is open (section L). Stays a session's choice, marked |
| proofs-report §9.1 | Law 17 and the mend disagreed on where an end by T sits | Law 17 as committed leaves it open. Pending |
| proofs-report §9.3 | An "I am here" does close the window of a revoked key | `LAWS.md` section L says so now. Stands |
| law 20, read for this sort | "Removal by silence still works" in a closed lane needs more than the removal: a challenge, an "I am here", and the voices for the removal | page (mend-list 5); question L23 |
| laws 36, 56, 57, 32, read for this sort | Law 36 says that every control a verdict reads is in the owner state or belongs to one part. The base's policy and a person's keys are read by verdicts and are neither. An act that adds a first key has no place: not a part, and on the fixed path of the base it would need a key signature | A clash between laws. question L22 [shape]; MORNING.md |
| audit-module-rama §3, item 13 | A different thing under a used act id gets no word today | Law 54. reconcile-inputs 3 |
| audit-module-rama §3, item 14 | No gate checks who sent a thing, and any sender can name `:system` | Law 23, law 54 (the gate checks the sender's half), 19 Nov. reconcile-inputs 4 |
| audit-module-rama §3, item 14 | A refused thing is kept as it arrived, secrets and all | Law 2 keeps it; law 40 says who reads it; law 46's bytes for a refused act start no hold. reconcile-inputs 12 |
| audit-module-rama §4.1 | Started, ended and reached are not tables today; a refused act raises the lane's last stamp | Law 7: only a taken act moves a clock. reconcile-inputs 9 |
| audit-module-rama §4.4 | A second run needs the same number of tasks; one rules edition in the code | Answer 9, law 6. reconcile-inputs 10, 11 |

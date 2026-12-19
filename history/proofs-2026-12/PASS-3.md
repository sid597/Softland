# Softland — Pass 3 of the laws of Waist 1: questions for Sid

Written 14 December 2026 by the session that wrote [MACHINE.md](MACHINE.md).
Every line is a session's. Nothing here changes [LAWS.md](LAWS.md) (commit
`4f2c7972`); that page changes only on Sid's word. Nothing was run: each trace
was worked by hand, and each was found by at least two of five sessions unless
marked.

**Answered 15 December 2026.** Sid answered all of it in one sitting. His
words, and what each answer changed, are in [LAWS.md](LAWS.md), "The third
pass". Each item below now carries a status line in italics. Several items
were put to him differently from how they stand here, and the status line says
how. The text under each status line is as it was written on 14 December.

**Not answered:** the last section, "After the third pass", added on
15 December by a later session: four choices (P15 to P18) and fourteen list
lines (L20 to L33). None of it has been put to Sid.

**Two parts, as in the second pass.** The **choices** are forks: each has a
trace, the options, what each costs, and this session's recommendation. The
**list** is lines with one evident fix and no choice to make.

**What to answer first.** A choice marked **[shape]** changes what an act or a
stored record carries, so it sits on the road to the first kept act. The
others change only how an act is judged and can follow.

## The choices

**P1. The writer who cannot see** (laws 7, 29, 36, 40)

*Status: stated to Sid as A, and not stopped (law 36).*

- Trace: the policy caps an act at 50 at base point b1 and at 10 at b2. Alice
  has write and no see on part p. She sends an act of size 20 through a door
  still at b1. It is taken if p's clock is at b1 and refused if someone's
  taken act moved it to b2. Her receipt tells her which.
- A. Keep laws 7 and 40. Say in law 36 that what judges a writer is hers to
  learn: the part's limits, its act-only rules, and the point she was judged
  at. Cost: a blind writer can learn that a taken act moved the part past a
  base change, and only while her door lags.
- B. Judge her at her own stamp. Cost: any writer can end her own see, which
  nothing can refuse, and so shed the part's clock; old editions then land
  after newer ones.
- C. Her receipt only acknowledges. Cost: law 40.
- Recommended: A.

**P2. T-acts and voices** [shape] (laws 2, 3, 7, 17, 32, 52)

*Status: answered A (answer 1; laws 17, 32, 53). That a voice dies with the
owner state, can be withdrawn and cannot be lent went in as defaults.*

- Trace 1: law 17's fixed path is the owner act and the close. Law 52 puts
  three more acts at T. As written, a voice on a change to the base's global
  rules is unsigned and names no owner state.
- Trace 2: owners A, B, C with weight 1 and T = 2. A gives a voice for a
  close. B and C pass an owner act that keeps A. A's old voice still counts.
- Trace 3: an act is judged once (law 2), so it cannot wait for voices.
- A. All five T-acts stand on the owner state. A voice is a separate act that
  lands first, names the act by its content, and is signed where signatures
  are on. A voice can be withdrawn by its owner and cannot be lent.
- B. Keep the page.
- Recommended: A.

**P3. "I am here"** [shape] (laws 21, 32)

*Status: answered A, and yes; a challenge is signed too (answer 2; laws 21,
32). On the mended Lean core an "I am here" closes the window of a revoked key
in its lane; law 58's bound on a door's lag closes it where no newer act
comes.*

- As written it is unsigned, even in a lane with signatures on. Whoever can
  sign in as her holds her seat, and a seat that can sign in but has lost its
  key is held for good and can never vote.
- A. Signed where signatures are on.
- B. Unsigned everywhere.
- Also: does it exist with the timer off? It is how one owner closes the
  window in which a revoked key still passes.
- Recommended: A, and yes.

**P4. Which acts answer a challenge** (law 21)

*Status: stated to Sid as "any taken act of hers on the fixed path", and not
stopped. Law 21 now says an "I am here" or any voice of hers. Whether her own
challenge of another counts is open (LAWS.md, section L).*

- The page names two: an "I am here", or her voice on an owner act.
- A. Those two only.
- B. Any voice of hers (on a close, an erase, a global rule).
- Recommended: B. Her own challenge of another owner never answers.

**P5. What "stale" means** [shape] (law 39)

*Status: answered after it was put again. None of A, B and C is fixed in the
code: what stale means is a rule of the part, with A as the default (answer 3;
law 39).*

- Trace: a cell holds r1. Bob writes r2 with no `:replaces`. Alice, who saw
  only r1, writes r3 with `:replaces r1`.
- A. A plain write supersedes nothing. A replacing write names the latest row
  of its cell, is refused if that is no longer the latest, and when taken
  supersedes every earlier row. Alice is refused. Cost: any plain write, a
  blind writer's included, makes a seer's replacing write fail until she reads
  again.
- B. A replacing write is refused only if the row it names was already
  replaced. Alice is taken beside r2.
- C. A replacing write names every live row of the cell. Cost: the set grows
  without bound under plain writes, and a part is read whole, so naming the
  latest already says the same.
- Recommended: A.

**P6. A closed lane's owners** (laws 20, 47)

*Status: answered B (answer 12; law 20). A lane whose timer was off at close
stays open (LAWS.md, section L).*

- Erasing another's bytes takes T and must still work after close.
- A. The owner set is frozen at close; voices on erases are still taken. Cost:
  when the quorum is gone, another's bytes can never be erased. The writer can
  always erase her own.
- B. Removal by silence still works after close.
- Recommended: A.

**P7. The base's own kinds** [shape] (laws 9, 22, 24, 28, 30, 32, 33)

*Status: answered, the proposal with B, and wider (answer 4; laws 22, 52, 56).
The whole policy changes by T unless handed by T. A question this page did not
ask was added: a further key is signed by a key she already has.*

- Trace: three base owners of weight 1, T = 2. One gives write on the
  global-rules part to a second account, which changes the rules. If keys sit
  in an ordinary part, one base owner writes another's key.
- Proposed: law 28's "every part" excludes the base's policy and keys. A key
  is written by its person. Handing the global-rules part, and changing
  sign-in ways and caps, take T.
- Open inside it: who else may revoke a person's key. A. nobody; B. the base's
  owners by T.
- Recommended: the proposal, with B.

**P8. Giving see** (laws 28, 37, 52)

*Status: folded into law 52's defaults. Giving see is one owner's by default,
and a number for each power stays open as data (the list, L9).*

- It cannot be undone (a holder can retell), and one owner may do it.
- A. Keep call 6; law 52 names disclosure as its exception.
- B. Giving see takes T.
- Recommended: A.

**P10. Rules and the sender's view** (law 13, call 4)

*Status: answered A (answer 13; law 13). It follows from P5's answer and turns
the letter of call 4.*

- A. A rule reads through what its sender may see; a read outside it refuses.
  This gives call 4, act-only rules, and the parked rule over the sender's own
  acts. It is more permissive than call 4's letter for a rule that reads only
  on some acts.
- B. Keep the letter: a reading rule refuses every sender who cannot see.
- Recommended: A.

**P11. One act, one part** [shape] (law 5)

*Status: answered, one act, one part (answer 5; law 57). The premise was
mended: law 5's "list of parts" meant the act's fields, and law 5 now says
"fields". A change across parts that lands whole or not at all stays open, as
a group of acts.*

- Law 5 speaks of "the act's list of parts"; laws 7, 13 and 45 say "its part".
- Recommended: one act, one place.

**P12. Who may create a lane** [shape]

*Status: answered, and not as recommended here (answer 6; law 55). Who may
make a lane is the base's policy, as data, with any signed-in person as the
default. A cap on lanes per person is the door's pacing, not a verdict. His
rulings of 2 December on lanes that an agent makes were taken in.*

- The page has no line. The first owner state must meet law 18.
- Recommended: any person who has signed in, under a cap in the base's policy,
  kept as data.

**P13. What a global rule may judge** (laws 9, 13, 19)

*Status: stated to Sid, and not stopped (law 9).*

- If one could refuse an end or a setting, base data would break the floor.
- Recommended: rows only, looking only at the act.

**P14. The door's contract** (laws 5, 8, 21, 49; section L)

*Status: answered yes, as four lines (answer 14; law 58). Only a door appends
to a depot, and "never drops" became "always leaves each person room", since
never dropping would open a flood of fake ends. "How far behind" a door's base
point may be is no longer parked. Law 58 also bounds a door's time behind as
well as ahead, which the Lean mend found it has to (answer 15).*

- Trace: owners A, B, C with weight 1, T = 2, timer on. A challenges B and C,
  and her removal arrives with a time stamp ahead of the set time. It needs
  the lower of 2 and 1. A owns the lane alone.
- Proposed lines: a bound on how far ahead a door's time may run; flood
  control never drops an act that only takes away or an "I am here". "How far
  behind" stays parked in section L.
- Recommended: add both.

*(There is no P9: it became L9.)*

## The list

*Status: answered whole, "yes to the list" (answer 7), as it was sorted for
him. Changed in the putting: L9 (law 52's list stands as the default, with no
reason), L11 (`:based-on` is not checked by the code, and a part's rule may
read it), L13 and L17 (two catches added), L15 (went in at answer 10, as
"every control that a verdict reads"), L18 (into law 54), L19 (the giver sees
a permission only while the one she gave it from stands).*

- **L1.** Laws 3, 30 and 32: "the act's base point" means the point the act is
  judged at, the later of law 7.
- **L2.** The base judges its own acts at their own position. Otherwise a key
  revoked in the base still verifies there.
- **L3.** Law 26 keeps the id of the permission a give came from, not only the
  giver's name. Law 28's "while her own still stands" reads that id.
- **L4.** Law 18 counts by person, and a person holds at most one ownership in
  a lane.
- **L5.** Law 43's count is kept per (person at the root of the lend chain,
  part).
- **L6.** Law 44 gains a maximum length for a chain of lends.
- **L7.** Law 21: a challenge against an owner already challenged changes
  nothing.
- **L9.** Law 52's reason is reworded. "What another owner can undo" fails for
  the lends under an ended permission and for giving see. The list of acts
  stays as it is.
- **L10.** Law 19 names the erasing of a vault entry among the acts that only
  take away.
- **L11.** Law 39: the conflict is raised to the part's readers only, and
  `:based-on` is kept without being checked.
- **L12.** Law 45's "ends when she loses that see" reads the see the release
  was lent from.
- **L13.** Law 50: the limit in force is the lower of the lane's limit and the
  base's cap at the judging point. A setting above the cap is not refused.
- **L14.** Laws 19–21: "nothing can refuse" is said of limits, stored rules
  and close. The code's ceilings and the sign-in check still apply.
- **L15.** Law 36: every control is in the owner state or belongs to one part,
  so each is judged by a clock the page already has.
- **L16.** Law 37's "at any past point" is gated by who may see now (law 35).
- **L17.** Laws 46–47: "the writer" of bytes an agent uploaded is the person
  at the root of its lend. Bytes uploaded for a refused act are not kept.
- **L18.** Law 42: an act id is used once in a line, and a stored reaction's
  act id comes from its cause.
- **L19.** Law 28: a permission can be seen by its holder, its giver and the
  lenders above it, as well as by owners.

Rule behind L3, L5, L12 and L17: end-power, release and falling follow the
id; count, weight and "the writer" follow the person.

## Not for this pass

*Status: the four calls of the first line were answered in the same sitting
(answers 8 to 11; LAWS.md, laws 3 and 54 and sections K and L). The other
lines stay open. LAWS.md's section L holds all but the last two.*

- Path-2 calls #1, #8 and the depot half of #9, and how the gate reaches one
  person's standing and keys. This work adds three needs for the act id: used
  once in a line, showing no lane position, and derived from the cause for a
  stored reaction.
- Waist 2; seat kinds; a number for each owner power.
- The stored form of the owner state (weights or winning sets) and of a
  permission (one edge or two).
- A base whose owners are all lost.
- What a limit may count; halting or skipping at a layer the reader cannot
  see; time read from the base point.

## After the third pass

Added 15 December 2026 by the main session of the second run on the machine.
Every line is a session's. **None of this is answered, and none of it has
been put to Sid.** It is what turned up when the machine page and the Lean
core were held against the laws of the third pass. Where each item comes
from is in
[sort.md](../src/proposal/waist1-machine-2026-12-15/run-2/sort.md). No trace
here was run: each was worked by hand. Before a sitting, each item is to be
held against the tests of the decision-sitting skill.

The numbers go on from the ones above. **[shape]** means as before: it
changes what an act or a stored record carries.

### Two choices

**P15. A person with no key left** (laws 19, 32, 56)

- Law 56's default gives her first key by signing in, and any further key
  signed by a key she already has. It does not say what "first" means once
  she has had a key and holds none.
- Trace 1, a stolen sign-in: Alice owns in the base and has one key. Mallory
  can sign in as Alice and does not have the key. Revoking a key only takes
  away (law 19), and by the letter of laws 17 and 32 it is unsigned. Mallory
  revokes Alice's key. If signing in then gives a first key again, Mallory
  adds her own and gives Alice's voice in the base.
- Trace 2, a lost key: Alice loses her only key. No key is left to sign the
  next one. If "first" means first ever, she is off the fixed path of the
  base and of every lane with signatures on, for good.
- A. Signing in gives a key whenever she holds none. Cost: trace 1. A key
  then protects nothing that a sign-in does not. Found later by running the
  Lean: under A the machine's floor breaks too. Revoking her last key only
  takes away, and it turns her refused act, an unsigned new key, into a
  taken one, which no act that only takes away may do (the mend's report,
  section 1).
- B. "First" means first ever. Cost: trace 2. Mallory's revocation in
  trace 1 does the same to Alice. She comes back only as a new person.
- C. As B, and by T the base's owners can open the way again for one person,
  who then adds a key by signing in. Cost: one more kind of act for the
  base's owners. In a base whose one owner loses her key, nobody can
  (LAWS.md, section L: "a base whose owners are all lost").
- This is only the code's default until stored rules run: law 56 leaves
  "what more that takes" to a rule of the base, as data.
- Recommended: C. Until it is answered the Lean takes B, the stricter.

**P16. The timer and the door's two distances** (laws 21, 58)

- Law 58 lets a door's time be a set distance behind and a set distance
  ahead. A removal by silence can then come early by the sum of the two.
- Trace: owners A, B, C with weight 1, T = 2, the timer set to 10. Every
  door's time is within 5 of the true time, as law 58 allows. The fixed path
  has been quiet. At true time 0, A challenges B and C through a door that
  is 5 behind: both challenges start at −5. A moment later she sends their
  removal through a door that is 5 ahead: it counts 5 as now. Ten have
  passed on the stamps and none in truth. B and C are removed with no time
  to answer.
- A. The gate adds the two distances to the set time: an owner's time has
  run out only when a challenge against her has been open for the set time
  and both distances. Then, on law 58's assumptions alone, nobody is removed
  before the set time has truly passed. Cost: a removal can come that much
  late, and the verdict reads the two distances, so they sit in the base's
  policy.
- B. The law stays. The owner tool shows the margin, and a timer at or below
  it is the owners' own risk. Cost: the trace.
- C. The code refuses a timer set at or below the sum. Cost: it holds only
  on the day the timer is set. The distances are data and can grow later.
- Recommended: A. Until it is answered the Lean follows the law as written
  (B) and states the margin.

### The list

- **L20.** An act that starts nothing and ends nothing is refused for its
  form. As the machine page stood, anyone who had signed in could send one
  to any place of any lane, and it moved that place's clock (law 7), with no
  standing there.
- **L21.** Law 49: the ceilings also bound what it costs to refuse an act.
  Depth and size are checked before anything that costs more, and a thing
  that breaks them is turned away at the door and is not an act. Today one
  refused act took 32 seconds to refuse, and a refused thing 600 sets deep
  is kept and cannot be written
  ([the module audit](../src/proposal/waist1-machine-2026-12-15/audit-module-rama.md),
  item 14).
- **L22.** [shape] Laws 32, 36, 56 and 57 clash on the base's own kinds.
  Law 57 gives an act one part or the fixed path. Law 56 says that the
  policy and a person's keys are not parts. On the base's fixed path every
  act needs a key signature (law 32), which the act that adds a first key
  cannot have. And law 36 says that every control a verdict reads is in the
  owner state or belongs to one part, while the policy and the keys are read
  by verdicts and are neither. The fix: in the base, an act's one place may
  also be the policy or one person's keys, each judged at the act's own
  position (law 7), and law 36's sentence speaks of a lane's controls.
- **L23.** Law 20: "removal by silence still works" in a closed lane means
  that close does not refuse a challenge, an "I am here", a voice for the
  removal, or the removal itself. Nothing else about the owners changes
  after close, the timer's setting included.
- **L24.** Law 22: a hand of a piece of the policy is a permission on that
  piece. It is given by T. It is ended by its holder or by any one of the
  base's owners, as law 28 ends a permission. Whether its holder may pass it
  on is said in the hand (law 24).
- **L25.** Laws 2 and 54: a refused act uses up its id. Law 2's "a refused
  act changes nothing" is then true of everything but the line's record of
  act ids: the same act sent again under that id is answered with its
  refusal and is not judged again.
- **L26.** [shape] Laws 42, 44 and 45: the cause that the core stamps holds
  the id of the act that fired the reaction, the place that act sat in, and
  the length of the chain of causes so far. Trace: a reaction in one lane
  writes into a second lane under a release, and a reaction there writes
  back. Neither gate reads the other lane (law 3), so neither can count the
  chain, and it runs for ever unless its length rides on the act. Inside one
  lane the gate checks the stamp against its own line. Across lanes it can
  only believe the core's runner, as it believes a door, so law 58 gains
  that line. The number, and the rest of the mechanism, wait for the
  interpreters (LAWS.md, section L).

### Added when the mend of the core and the builds returned

Later the same day. The Lean core was brought in line with the third pass
([the mend's report](../src/proposal/waist1-machine-2026-12-15/run-2/mend-core-report.md),
section 5) and five pieces of the store were built from the laws. These are
what they could not follow. Each trace was worked by hand unless it says
that it was run.

**P17. A release for a write into another lane** (laws 3, 45; L26)

- Law 45: writing to another lane needs a release from a person who may see
  the source, and the release ends when that see ends.
- Trace: a reaction reads part p of lane 1. Alice may see p, and releases it
  to write into lane 2. Its act lands in lane 2. The release and Alice's see
  are in lane 1's line. Lane 2's gate reads only lane 2's past (law 3), and
  lane 1's gate never judges the act. No gate can check that the release is
  live when the act lands.
- A. The core's runner checks the release in the source's lane before it
  sends, and the gate where the act lands believes the runner, as L26 has it
  believe the cause. Cost: one more thing believed and not checked; a
  release that ends between the check and the landing is not caught.
- B. The release sits in the lane where the act lands, and that gate checks
  it. Cost: that gate cannot check that whoever released may see the source,
  and cannot end the release when her see ends. Law 45's last sentence then
  does not hold across lanes.
- C. No release crosses lanes. A reaction writes only inside the lane it
  read; a write into another lane is an intent (law 15) that a party with
  standing there performs. Cost: narrower than law 45's words.
- In every option the reaction still needs a write right of its own in the
  lane where the act lands.
- Recommended: A. The Lean takes B, as the one thing a gate can read.

**The list, continued**

- **L27.** Laws 55 and 57 clash on the making act. Law 55, from Sid's ruling
  of 2 December, lets the making act lend to the agent that asked. A lend
  sits on a part and the making act on the fixed path, an act has one place
  (law 57), and the lane has no owner to lend from until the making act is
  taken. The fix that keeps his ruling: the making act is the one act that
  law 57 excepts. It sits on the fixed path and may start one lend, backed
  by the ownership it starts. Until then the Lean's making act lends
  nothing, and the new owner lends in a second act.
- **L28.** Law 55: the right to make lanes is given by one owner of the
  base, as any permission is (law 52), and a person lends it to her agent in
  the base, where the right sits. The law says neither who gives it nor
  where that lend sits. Narrowing who may make a lane is a change to the
  policy and takes T (law 22).
- **L29.** Laws 13 and 39: "once taken it supersedes every earlier row of
  that cell" stands inside law 39's default rule, but a stored rule can only
  refuse (law 13). The refusal is the rule's. Which rows a replacing write
  supersedes is worked out at read, as the same law says of which row shows
  as newest.
- **L30.** [shape] Law 42: the id of a stored reaction's act comes from its
  cause, so one reaction can send one act for one cause. A reaction that
  sends two needs a count in the value its id is made from.
- **L31.** Laws 4, 5 and 6: the door stamps only a rules edition that every
  gate holds, as it stamps only a base point that exists. A gate that meets
  an edition it does not hold stops its line and does not refuse: a refusal
  would be kept, and a second run under code that holds the edition would
  judge the act and give other tables. One of the builds refuses such an act
  today, and says that the other way may be right.

### Added when the harness returned

The harness ran the five built pieces of the store against the Lean machine
on the same histories
([its report](../src/proposal/waist1-machine-2026-12-15/run-2/builds/G-report.md),
on the branch `path2/conformance`). Where the two differ and no law says
which is right, it is here. Both were run.

**P18. What an act stands on** [shape] (laws 24 to 28; `MACHINE.md` §4, §5)

- The machine's act names the ids it stands on: a permission, her
  ownership, the owner state. A verdict reads her standing from those ids
  and nowhere else, and an act that names a right she does not hold is
  refused. Two of the builds read her standing from the line instead: what
  she holds on the part, her seat among the owners. No law says that an act
  names what it stands on. Today's act names one permission, or none.
- Run: of 30,000 generated questions, the two sides differed on 172 acts
  that had the standing and did not name it, and on 85 that named an id
  that was not hers while holding another that was.
- A. The act names every id it stands on, and the verdict reads only
  those. Cost: a sender has to know her ids before she writes, and an act
  that forgets one is refused though she has the standing. It gives a
  bounded read for each act, and the line says under which right each act
  was done, which matters when she holds one right of her own and one lent
  (laws 25, 43).
- B. The act names nothing, and the gate finds her standing in the line.
  Cost: a table of what each party holds on each part, read for every act;
  and when she holds two rights that cover the act, nothing says which one
  it was done under, so nothing says whether it falls with a lender or
  whose count it goes to.
- Recommended: A, as today's store does with its one permission.

**The list, continued**

- **L32.** Laws 21 and 26: a challenge is against one ownership, by its id.
  If she is removed and seated again, the new ownership is new (law 26) and
  an old challenge does not reach it. Law 21 says "an owner", and one of the
  builds and the Lean read it two ways.

### Added when the fusion returned

A second model proved in Lean that the fold machine equals a store of
point-keyed tables, and where it cannot be met with bounded work
([its report](../src/proposal/waist1-machine-2026-12-15/run-2/fusion-report.md),
section 7). Each of these is a checked theorem about the machine, not about
the store on `main`.

- **L33.** Law 49: the code's ceilings are on one act and one turn. Three
  things that an act of the smallest size has to read have no ceiling, so
  the work for one act grows without bound: the stored rules of one part
  (each in a slot of its own), the owners of one lane, and the dead lends a
  party still holds on a part after their source was ended. The first two
  need a ceiling in the code, or a number in the base's policy under one.
  The third goes away under P18's option A, if an act names the see it
  stands on as it names the write.

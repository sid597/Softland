# Softland — the machine under the laws of Waist 1

Written 14 December 2026 by the session that merged five independent readings
of [LAWS.md](LAWS.md) (commit `4f2c7972`).

**What is his and what is a session's.** Every line here is a session's.
Nothing on this page is Sid's decision. Nothing is proved and nothing was run:
the small counterexamples were worked by hand. `LAWS.md` stays the authority.
Where the machine needs the page to change, the line carries **(P n)** or
**(L n)** and the question is in [PASS-3.md](PASS-3.md).

**How it was made.** Four blind math papers on `LAWS.md`; five syntheses of
them (this session's and four others'); then three rounds in which the other
four sessions tried to break the merge. Only the first round was independent:
after it the sessions had read each other, so their agreement is weaker
evidence than its count suggests. Each round still found real breaks, the last
one in this session's own fix.

**Changed 15 December 2026 by the session that built the Lean core.**
`proofs/Machine/` now holds §3 to §9 as computable Lean, the statements of
§16 items 1 to 8, and a test pair for each, checked by evaluation. Where a
definition could not be written as this page said, the page was changed in the
same commit: §3, §4, §5, §6, §8, §9, §14 and §16.
[The report](../src/proposal/waist1-machine-2026-12-15/core-report.md) lists
each change and why.

**Proved later the same day, by another session:** all 46 statements, with one
change to the core.
[Its report](../src/proposal/waist1-machine-2026-12-15/proofs-report.md) also
holds three places where the core broke a clear law. They were mended the same
day: §11 has a column for where a kind sits, and §5, §6, §7, §13 and §16
changed with it. The mend was made against the laws as committed in
`4f2c7972`. The third pass of the laws, as committed, leaves open where an act
that takes T sits, other than the owner act and the close (`LAWS.md`,
section L), so §11's "an end sits where the thing it ends sits" stands.

**Pass 3 answered, 15 December 2026, by the session that sat with Sid.** He
answered every question of `PASS-3.md` ([LAWS.md](LAWS.md), "The third pass").
Each **(P n)** and **(L n)** mark below now names the law that holds the
answer. Four answers differ from what this page assumed:

- **Stale (P5)** is a rule of the part, with §7's meaning as its default. It
  is a refuser of rows in Allowed, and no longer a check of Live.
- **The act id (L18)** is used once in a line (law 54), so the judge reads the
  record of act ids. By §14's own test that is a fourth component.
- **The door (P14):** flood control does not "never drop" level-0 acts. Law 58
  says that the door's pacing always leaves each person room for them. Law 58
  bounds a door's time ahead only; the bound behind that §13 holds waits for
  Sid's word.
- **Law 52 (L9)** holds its list as a default, with no rationale. A number for
  each owner power stays open as data.

Only the marks and the lines named here were changed for the answers. None of
the answers is proved: the Lean core is of the laws before the third pass.

## 1. The machine in one paragraph

A line is a growing list of acts. Each act is judged once, at the later of its
own stamp and what its place has reached. It is taken when three things hold:
every id it touches is at the stage the act needs (**Live**), the sender and
the ids she stands on cover what the act does (**Backed**), and no refuser
that reaches the act's level objects (**Allowed**). A taken act starts items,
ends ids and moves its place's clock. A refused act changes nothing. All the
rest is one table of kinds.

## 2. Words

- **Line.** A lane or the base. The line is the record: every act with its
  verdict, in order (laws 1, 2). A receipt is a read of the line.
- **Item.** A thing with an id. It starts once and ends at most once, and its
  id is never used again. Example: a permission, an ownership, a row, a stored
  rule, a hold on bytes, a key, a voice, a challenge, the lane's "open".
- **Place.** A part, or the fixed path (law 7). Every act has one place
  **(P11: law 57)**.
- **Stamp.** (base point, rules edition); on the fixed path also the door's
  time. "Later of" is taken coordinate by coordinate.
- **Judging point.** The later of what the act's place has reached and the
  act's own stamp. In the base, its base point is the act's own position
  **(L2: law 7)**.
- **Slot.** A place that holds one value at a time: the lane's owner state, a
  cell `[part entity key]`, a rule, a limit, a setting.
- **W.** The winning sets of an owner state: the sets of owners whose weights
  reach T.
- **Root person.** The person at the top of a chain of lends. Agents, runs and
  stored reactions only borrow, so every chain ends at a person.

## 3. What the judge reads

Three things, each a fold of the taken acts, each only growing:

- **started** — the items in order: id, kind, holder, place and slot, payload,
  the id it came from, whether it hangs on that id, the item of its slot that
  it named as the latest (§7), and its stamp, which is the point its act was
  judged at;
- **ended** — a set of ids;
- **reached** — a stamp for each place.

These are folds of the three and add no information: the latest item of a
slot, the rows of a cell since its last replacing write, the open challenges,
the count for each (root person, part), whether an id's chain is live.

## 4. An act

Id, sender with her sign-in outcome (person, verifier, base point: law 31) and
the key she signs with where the kind asks, one place, stamp, the items it
starts, the ids it ends by name, the ids it stands on. No check reads the
sign-in outcome's own base point: §5 reads the base at the judging point.

## 5. The verdict

Three functions. Each has a closed list of inputs.

**Live** (the act; started; ended)

- Each id it starts is new.
- Each id it ends by name is started and not ended.
- Each id it stands on is started and not ended, and so is every id it hangs
  on, up its chain. A slot item it stands on is live while it is the latest of
  its slot.
- If it names the latest item of a slot, that item is still the latest.

**Backed** (the act; started; ended; the judging point; the base's sign-in
ways and keys at it; the table)

- The sender is who the act says: her sign-in way is live in the policy at the
  judging point **(L1: laws 3, 30, 32)**, and her key signs where the kind asks. The door's
  own acts, sent as `:system`, carry no sign-in.
- She holds each right she stands on.
- Each voice the act cites is live, is held by an owner in the owner state the
  act stands on, and names this act's content.
- The act sits where the table says: each kind it starts sits at its place,
  and each thing it ends sits there too (§11). The place is not the sender's
  to choose.
- What she stands on covers what she does:
  - a write stands on a write right for its part;
  - a started right is no wider than the id it comes from; giving to a person
    needs the right to give; it hangs if its source hangs; its chain of lends
    is no longer than the table's maximum **(L6: law 44; the number is
    data, under a ceiling in the code)**;
  - an end is sent by one of those the table lets end that id;
  - a one-owner act stands on a live ownership;
  - a T-act stands on the current owner state, and its voices' holders are a
    winning set of it. For a removal by silence they need only be one of the
    reduced sets (§9). A removal by silence is an owner act that ends only
    ownerships whose time has run out at the judging point and whose new
    state changes nothing else (law 21): T becomes the lower of T and the
    weight of those who remain.

**Allowed** (the act; its level; the sender's view of its place; the lane's
"open"; the policy at the judging point; the base's record of the persons the
act names; the code's constants)

- No refuser that reaches the act's level objects (§6). The level is a fold of
  the act, started and the table. The sender's view holds the part's rows when
  she may see it, and what judges her whether she sees or not: its rules, its
  limit, and the count of her root person there **(P1: law 36)**.

## 6. Refusers and levels

| Refuser | Reaches |
|---|---|
| The code: ceilings on any act (law 49); at most one item into a slot (§7); on every owner state an act starts, laws 16, 17 and 18 counted per person **(L4: law 18)**. Law 21's "changes nothing else" is in Backed (§5): only there is it known that an owner act rests on silence. The place (§11) is asked in Backed too, which reads started and the table; an act refused for its place is refused in the code's name | every level; fixed, not data |
| Close | 1–3 |
| Limits: the lower of the lane's limit and the base's cap **(L13: law 50)**, against the count of the root person in the part **(L5: law 43)** | 2–3 |
| Rules: the part's stored rules and the base's global rules **(P13: law 9)**, each run on what the sender may see **(P10: law 13)** | 3 |

| Level | An act that |
|---|---|
| 0 | only ends ids, or leaves a mark on the fixed path that nothing guards: an "I am here", a voice for a level-0 act |
| 1 | changes a control: a rule, a limit, a setting, the owner state, close, a challenge |
| 2 | starts a right |
| 3 | starts a row, with or without a hold on bytes |

- A rule or a limit is lifted by an act below its reach, so neither can block
  its own removal.
- **Must take.** A rightful end, within the ceilings, from a sender whose
  sign-in way is live, is taken in every state and for every data setting.
  "Nothing can refuse" (laws 19, 20, 21) is true of refusers, not of Backed.
- **The level-0 lemma.** Ending an id at level 0 never turns a refused act
  into a taken one, given all four: one line; a fixed judging point (any taken
  act can move a clock); limits that count acts and not things held; a judging
  point that does not depend on the sender's see. Ending an ownership fails it
  (silence widens what the others can do), which is why that needs an owner
  act.

## 7. Slots

A slot's value is its latest item. A start into a slot may name the item it
found latest, and is refused if that item is no longer the latest:

- the **owner state**: must name it (law 17), always, so an owner state never
  starts in a slot of its own. After one taken owner act the named state is no
  longer the latest, so at most one owner act lands per owner state. This holds
  by shape;
- a **row**: may name it, with `:replaces`, and needs see (law 39);
- a **rule, limit or setting**: never names it. The latest wins.

An act starts at most one item into a slot.

For rows **(P5: law 39, as the default rule of a part)**: a plain write supersedes nothing. A replacing write, once
taken, supersedes every earlier row of its cell. The conflict is the rows of a
cell since its last replacing write, when there is more than one. `:based-on`
is recorded and never read by the code's own checks; a part's rule may read it
**(L11: law 39)**.

Slot items never enter **ended**. That set holds only ids ended by name:
rights, holds, keys, voices, ownerships, the lane's "open".

## 8. T-acts and voices

The T-acts are the owner act, the close, erasing another's bytes, erasing
another's entry in the email vault, and a change to the base's global rules
(law 52). Each stands on the current owner state; the owner act also names it
as the state it replaces **(P2: law 53)**. By law 53 a voice keeps the owner
state it was given under apart from what it agrees to; that it dies with that
state, can be ended by her and cannot be lent are defaults.

A voice is an act of one owner. It has to be a separate act that lands first:
an act carries one signed-in person, and an act is judged once (law 2). It
starts an item that names the T-act's content (its place, what it starts and
ends, the owner state it stands on) and hangs on her ownership. It takes the level of the act it
names. She may end it. When the owner state is replaced, every act that stood
on it is dead, and so are the voices that named those acts.

## 9. Silence and answering

- **Silence.** Removing the timed-out owners leaves R. The new winning sets
  are those of W that lie inside R, with R itself added. For weights of at
  least 1 this equals law 21's "lower of T and the weight of the owners who
  remain". Weights (5, 0, 1) with T = 6 show the floor of 1 cannot be dropped.
  Weights (2, 2, 2) with T = 5 show why law 21 lets several be removed in one
  act.
- **Answering.** A challenge against her is open until a later "I am here" of
  hers or a later voice of hers **(P4: law 21)**. Her time has run out when some open
  challenge started at least the set time before now, where now is the later
  of the fixed path's clock and the act's stamp. A second challenge changes
  nothing **(L7: law 21)**. An answer counts once it is taken: ending the voice later
  does not open the challenge again. Without this the level-0 lemma fails.

## 10. Reading

A part is served to those with a live see now, at every hop (laws 35, 37). A
row is value, hide or inherit; layers compose as "the topmost row that is not
inherit". Which row of a cell shows as newest is a default worked out at read.
A conflict is shown to the part's readers only **(L11: law 39)**. No read is an input
of §5.

## 11. The table of kinds

This is the only domain parameter. Each entry is who backs the act, its level,
and where the kind sits.

**Sits** closes two holes: a voice with a revoked key, and a challenge, could
each be sent to a part that nobody uses and so escape the fixed path's clock.
It holds for starts and for ends: an end sits where the thing it ends sits. An
act that sits elsewhere is refused in the code's name.

| Kind | Sits | Started by · level | Lasts | Ended by · level |
|---|---|---|---|---|
| Row | its part | sender's write on the part · 3 | — | superseded by a replacing write (§7) |
| Right, given | the part it is on | sender's right, with the right to give · 2 | once | holder; giver while the id she gave from is live **(L3: laws 26, 28)**; any one owner · 0 |
| Right, lent (agent, run, reaction, release) | the part it is on | sender's right; for a release, her see on the source **(L12: law 45)** · 2 | while its source | holder; a lender above; any one owner · 0 |
| Hold on bytes | the part of its row | the upload, with its row · 3 | once | its writer **(L17: laws 46, 47)**; W for another's · 0 |
| Rule, limit, setting | the part it governs | any one owner · 1 | until replaced | setting or lifting is a new value · 1 |
| Ownership | fixed path | only inside an owner act | once | only inside an owner act |
| Owner state | fixed path | W of the state it names · 1 | until replaced | the next owner act; the reduced sets after silence |
| Lane | fixed path | a person or her agent, as the base's policy allows; one owner at birth **(P12: law 55)** | | close, by W · 1; never the base |
| Voice | fixed path | the owner, signed where signatures are on · the level of the act it names | while her ownership | herself · 0 |
| Challenge | fixed path | any one owner against another, signed where signatures are on (law 32) · 1 | until answered | derived (§9) |
| "I am here" | fixed path | the owner herself, signed where signatures are on, with the timer on or off **(P3: laws 21, 32)** · 0 | a mark | never |
| Global rule (base) | a part of the base on this page; by law 56 a kind of its own and not a part | W, or whoever W handed it to; handing takes W **(P7: law 22)** · 1 | until replaced | the same |
| Key (base) | a kind of its own, not a part (law 56); where it sits is not said | its person; a further key is signed by one she has **(P7: law 56)** | once | its person; W of the base · 0 |
| Sign-in way, cap (base) | a kind of its own, not a part (law 56); where it sits is not said | W, or whoever W handed it to **(P7: law 22)** · 1 | until replaced | the same |
| Vault entry | fixed path, so that no reader of a part sees it | the door | once | its person; W of the base for another's · 0 |

## 12. Shape, theorem, parameter

**By shape** (true for every table): laws 1, 2, 6, 7, 8, 9, 14, 15, 19, 25,
26; refuse-only in 13; removed law 10; the input laws 3 and 31; "no rule reads
an index", "no verdict reads through layers", "no verdict reads the bytes";
one owner act per owner state; a reaction fires once (an id starts once);
"falls with its lender" in 42 and 45; independence of holds in 47; law 50's
cap.

**Theorems** (need a proof): law 4 across interleavings; law 27; silence keeps
law 18 for every number of owners; the per-part clock is forced; the level-0
lemma; must take; nothing lent ends its source; an end by one owner can be
undone by another, up to id, exactly when nothing was lent under it.

**Parameters** (table entries or constants; the calls and locks live here):
16, 17, 18's second rule, 20, 21, 22, 23, 28, 29, 30–33, 38, 40, 43–44,
49–51, and 52. Law 52 is a column of the table, not a theorem: three
rationales were tried for it and each misses a different case **(L9: law 52
now holds the list as a default, with no rationale)**.

## 13. What the machine assumes of the door

Every statement about time, freshness or liveness holds only under three
things **(P14: law 58, which says them as four, with "only a door appends to a
depot" first; it changes the third, and does not yet hold the bound behind of
the second)**:

1. the base point a door stamps is at most a stated distance behind;
2. the time a door stamps is at most a stated distance ahead, and at most a
   stated distance behind (otherwise one owner and one early stamp remove every
   other owner of a timer lane; on a quiet fixed path, challenges stamped late
   do the same: `aStampAheadCapturesALane`, `aStampBehindCapturesALane`);
3. flood control never drops a level-0 act or an "I am here". Law 58 says
   instead that the door's pacing always leaves each person room for them:
   never dropping would let fake ends flood a line.

## 14. What would break it

The machine falls if a law's check needs a fourth function, an input outside
the lists of §5, or a fourth component in §3.

**What the Lean core found (15 December).** No fourth function was needed.
Two lists of §5 were short as first written, and are changed above:

- Backed needs the judging point itself. Silence asks whether a set time has
  run out "now", and the list held only the base's record at that point.
- Allowed needs the act's level. The level of an end is the level of the kind
  of the item it ends, which is read from started and the table, and neither
  was in the list.

One check needs a fourth component, and is not in the machine:

- "An act id is used once" **(L18: law 54)**. A refused act leaves no mark in the
  three components, and an act that only ends ids leaves none of its own id.
  What holds from the three: an item id starts once, and an act that was taken
  and started or ended an id is never taken again. Two taken acts can still
  carry one act id. Law 54 now asks that an act id is used once in a line, so
  the judge has to read the record of act ids: by this section's test, a
  fourth component.

Two more findings, both of them seams and not breaks of this section's test:

- An act that starts nothing and ends nothing is taken from anyone who has
  signed in, and moves the clock of its place. Nothing in §5 refuses it.
- Law 45, "stored code run by the core writes only into the part it read",
  cannot be stated: the act of §4 does not carry the part its cause read.

## 15. The measure

Fixed before any candidate is looked at:

- the interface: acts and reads in, verdicts and read results out;
- rows: each law stated on the interface, with must-take laws, frame laws
  (which acts may not change which views) and commutation laws (two acts in
  different places, neither naming an id the other starts or ends, swap with
  no change in verdicts or per-part reads). Each row has a bite pair;
- columns: today's setting; every table value; every finite winning family
  that meets law 18; rules that read the sender's own acts; the new owner's
  consent; a bound on door lag. A column is a family, not a list of cases.

Gate: no axioms beyond Lean's and nothing unproved; settings are plain data;
well-formedness is decidable and never mentions the judge; "never" laws and
level-0 "must take" laws hold for every raw setting, malformed included; each
bite pair passes and a mutant of the candidate fails it; every state component
and table field has two values that some column tells apart. Rows that touch
an open question of `PASS-3.md` are pending.

Measure: the set of certified cells (law, column), each one theorem for all
histories and all members of the column. One candidate is strictly better when
its set strictly contains the other's. Sets that do not nest are not ranked.
Each row also carries a readout: independent (a witness is shown), derived
(proved from the others) or unknown.

## 16. Lean plan

`proofs/` is a Lake project on Lean 4.36.0. `NOW.md` lists the trees already
there (`Softland/`, `Softland/M0`, `Softland/M1`, `sketch-2026-12-13/`); this
session opened none of them, and did not read `PATH2-BUILD-SPEC.md`, so where
the new files sit beside the planned `Softland/Path2/` is the build session's
to settle.

**Core, computable** (built 15 December: `proofs/Machine/Core.lean`, about
1,200 lines, a library of its own beside `Softland`). Stamps; winning families
with the weighted instance and the silence operation; items and the three
components; the table as data; Live, Backed, Allowed, step and run; views; a
bytes map that no judge type mentions. The page as written is one table value
(`Table.page`), the table of §11 another (`Table.machine`), and each repair is
a field of the table. `Machine/Statements.lean` states items 1 to 8 below and,
as item 9, what the mend of 15 December makes hold; `Machine/Pairs.lean` holds
a test pair for each, and `Machine/Proofs/` the proofs.

**Track A — waits on nothing.**

1. Shape: a refused act is the identity; the state only grows; verdicts are
   equal under any bytes map, index or other lane; one owner act per owner
   state; an item id starts once, and a taken act is not taken again ("an act
   id is used once" needs a fourth component: §14).
2. Silence: law 18 and "no two disjoint winning sets" are kept for every
   winning family; equality with the page's rule for weights of at least 1;
   the witnesses of §9; a race at (1,1,1,1; 2) and none at (2,2,2; 3); no
   single (weights, T) gives "a majority of founders and of investors".
3. Grounding: an end unseats exactly what was lent below it; re-giving revives
   nothing; law 27; no start exceeds its source; no give under a lend; nothing
   lent ends its source; the clean-end condition.
4. Floor: must take; the level-0 lemma with one counterexample for each
   dropped hypothesis.

**Track B — findings about the page.** The counterexamples run now; the
positive halves wait for `PASS-3.md`.

5. The writer who cannot see: no judge gives her the part's clock, her
   verdict, and a verdict that depends only on her view. The view is taken per
   root person.
6. Authority seams: global rules changed below T through a handed part;
   another's key written; a voice for a close that survives a change of owner
   state; an erase by T in a closed lane; one person with two ownerships.
7. The base and doors: the stale read inside the base; the window in which a
   revoked key still passes; capture by a time stamp ahead; removal below T by
   a revoked sign-in way and one challenger.
8. Stale: the three-act trace that separates the meanings of §7.

Then the harness for §15, and the refinement from this fold machine to a store
with bounded tables. That last step is where Rama enters.

## 17. Seeds

Each is a table value or a column, not more machine: seat kinds as stored
winning sets; a threshold for each owner power; a root of identity in the
policy with proofs on acts; time read from the base point (cost: a heartbeat
in the base, and one early time there moves every lane's timers); groups as
lenders (the one case where giver and lender would differ, so the stored
record may want two fields where the Lean core uses one edge and a bit); a
second base as a second coordinate of the stamp; a retention label beside the
audience label.

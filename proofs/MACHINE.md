# Softland — the machine under the laws of Waist 1

Written 14 December 2026 by the session that merged five independent readings
of [LAWS.md](LAWS.md) (commit `4f2c7972`).

**What is his and what is a session's.** Every line here is a session's.
Nothing on this page is Sid's decision. `LAWS.md` stays the authority. Where
the machine rests on something that is not decided, the line carries a mark
and the matter is in one of three places:

- **(P15), (P16), (L20) to (L26)**: a question of [PASS-3.md](PASS-3.md),
  "After the third pass". None is answered.
- **(section L)**: a line that `LAWS.md` lists as open.
- **(step 0: law n)**: a law that the check of the laws against Sid's words
  failed
  ([check-laws-v3.md](../src/proposal/waist1-machine-2026-12-15/run-2/check-laws-v3.md)).
  The machine follows the law as written.

**How it was made.** Four blind math papers on `LAWS.md`; five syntheses of
them (this session's and four others'); then three rounds in which the other
four sessions tried to break the merge. Only the first round was independent:
after it the sessions had read each other, so their agreement is weaker
evidence than its count suggests. Each round still found real breaks, the last
one in this session's own fix.

**Changed 15 December 2026 by the session that built the Lean core.**
`proofs/Machine/` holds §3 to §9 as computable Lean, the statements of §16,
and a test pair for each, checked by evaluation.
[The report](../src/proposal/waist1-machine-2026-12-15/core-report.md) lists
each place where the page was changed to follow a definition.

**Proved later the same day, by another session:** 57 statements, against the
laws as they stood before the third pass
([its report](../src/proposal/waist1-machine-2026-12-15/proofs-report.md)).
Three places where the core broke a clear law were mended the same day: §11
has a column for where a kind sits.

**Pass 3 answered, 15 December 2026.** Sid answered every question of
`PASS-3.md` ([LAWS.md](LAWS.md), "The third pass").

**Brought in line with the third pass, 15 December 2026, by the session that
mended the Lean core.** This page now describes the machine under `LAWS.md` as
committed in `a1bb6a51`, and follows `proofs/Machine/Core.lean` section by
section. In the Lean that machine is the table `Table.v3`. The laws before the
third pass are kept as a second table, `Table.page`, which is the value it
was: it is the record of those laws and of their checked clashes (§16, items
5 to 8). What changed, in one line each:

- the line keeps its act ids, and reads them before it judges (§3, §4, §5,
  §14);
- an act sent for a stored reaction carries its cause (§4, §5);
- an act that does nothing is refused (§6);
- "stale" is a rule of the part, in Allowed (§5, §6, §7);
- a closed lane takes a removal by silence (§6);
- a lane is made by an act, which the base's policy judges (§5, §6, §11);
- the base's policy and each person's keys are kinds of their own (§2, §11);
- every act on the fixed path is signed where signatures are on (§5);
- a voice is kept with its owner state, apart from what it agrees to (§8);
- §13 is law 58's four assumptions;
- the last section, "In symbols", is new.

[The report of this change](../src/proposal/waist1-machine-2026-12-15/run-2/mend-core-report.md)
says what was done for each item, what the machine could not follow, and
which questions it found. **Nothing of the third pass is proved.** The
statements were restated where the laws asked
([statements.md](../src/proposal/waist1-machine-2026-12-15/statements.md)),
each has a test pair that runs, and the proofs have to be found again.

## 1. The machine in one paragraph

A line is a growing list of acts. An act that arrives under an id the line
already holds is answered and not judged. Any other act is judged once, at the
later of its own stamp and what its place has reached. It is taken when three
things hold: every id it touches is at the stage the act needs (**Live**), the
sender and the ids she stands on cover what the act does (**Backed**), and no
refuser that reaches the act's level objects (**Allowed**). A taken act starts
items, ends ids and moves its place's clock. A refused act uses up its id and
changes nothing else **(L25)**. All the rest is one table of kinds.

## 2. Words

- **Line.** A lane or the base. The line is the record: every act with its
  verdict, in order (laws 1, 2). A receipt is a read of the line.
- **Item.** A thing with an id. It starts once and ends at most once, and its
  id is never used again. Example: a permission, an ownership, a row, a stored
  rule, a hold on bytes, a key, a voice, a challenge, the lane's "open".
- **Act id.** The id of an act: its sender, and a value she picks (law 54).
  It is not the id of an item. For an act that the core sends for a stored
  reaction, the value is the id of the act that fired it (law 42).
- **Place.** In a lane: a part, or the fixed path (laws 7, 57). In the base
  also the policy, and one person's record (her keys, her vault entry, her
  right to make lanes), which law 56 says are not parts. Every act has one
  place. The two places of the base are this session's **(L22; step 0:
  law 57)**.
- **Stamp.** (base point, rules edition); on the fixed path also the door's
  time. "Later of" is taken coordinate by coordinate.
- **Judging point.** The later of what the act's place has reached and the
  act's own stamp. In the base, its base point is the act's own position
  (law 7).
- **Slot.** A place that holds one value at a time: the lane's owner state, a
  cell `[part entity key]`, a rule, a limit, a setting, a number of the
  policy.
- **W.** The winning sets of an owner state: the sets of owners whose weights
  reach T. **W\*** is its blockers: the sets of owners without whom nobody
  wins (§9).
- **Root person.** The person at the top of a chain of lends. Agents, runs and
  stored reactions only borrow, so every chain ends at a person.
- **Cause.** What the core's runner stamps on an act it sends for a stored
  reaction (§4).
- **Release.** A lend from a person to a stored reaction, made from her see on
  a part, that lets the reaction write elsewhere what it read there (law 45).
- **Hand.** A piece of the base's policy that its owners, by T, let one party
  change (law 22).

## 3. What the judge reads

Four things, each only growing. Three are folds of the taken acts:

- **started** — the items in order: id, kind, holder, place and slot, payload,
  the id it came from, whether it hangs on that id, the item of its slot that
  it named (§7), and its stamp, which is the point its act was judged at;
- **ended** — a set of ids;
- **reached** — a stamp for each place.

The fourth is new with law 54:

- **the record** — every act the line has judged, taken or refused, with its
  verdict. It holds what law 54 asks: the act's id, the digest of what was
  sent, and the verdict. The Lean keeps the act itself in place of its digest.

The step reads the record before any of the three functions (§5). The three
functions read only started, ended and reached.

These are folds of the first three and add no information: the latest item of
a slot, the rows of a cell since its last replacing write, the open
challenges, the count for each (root person, part), whether an id's chain is
live, whether the line is a lane that is not made yet.

## 4. An act

- **Its id.** Two halves: the sender, and a value she picks (law 54). For an
  act with a cause the value is the id of the act that fired it, so one cause
  gives one act of one reaction (law 42). The store keeps the id so that it
  shows no sender; the Lean keeps the two halves so that the gate's check of
  the sender's half can be written. A lane's id is the id of the act that made
  it (law 55).
- **The sender**, with her sign-in outcome (person, verifier, base point:
  law 31) and the key she signs with where the place asks. No check reads the
  sign-in outcome's own base point: §5 reads the base at the judging point.
- **One place** (law 57).
- **The stamp.**
- **The items it starts, the ids it ends by name, the ids it stands on.**
- **A cause**, only when the core's runner sends the act for a stored
  reaction (law 42). The stamp holds three things: the id of the act that
  fired the reaction; the place that act sat in, or that it sat in another
  lane; and the length of the chain of causes, this act counted. What the
  stamp holds is this session's choice **(L26)**. A person's act, an agent's
  and a run's carry none.

**What was sent** is the act without what the door adds: the stamp and the
sign-in outcome. Two things under one id are the same act when what was sent
is equal. No law says which fields the digest covers; this is the session's
reading.

## 5. The verdict

**First, the record** (law 54). The step reads it before any function:

- An act whose id does not carry its own sender, or whose id does not come
  from its cause, is refused in the code's name. It uses no id, so nobody else
  can use her ids.
- An act under an id the line holds is not judged. The same act is answered
  with the verdict that was kept. Another thing gets a word of its own and
  changes nothing.
- An act whose cause is not true to the record is refused in the code's name.
  If the line holds the act that fired the reaction, that act was taken, it
  sat where the stamp says, and its chain was one shorter. If the line does
  not hold it, the stamp has to say that it sat in another lane, and is then
  believed, as a door's stamp is (law 3) **(L26)**.

**Then three functions.** Each has a closed list of inputs.

**Live** (the act; started; ended)

- Each id it starts is new.
- Each id it ends by name is started and not ended.
- Each id it stands on is started and not ended, and so is every id it hangs
  on, up its chain. A slot item it stands on is live while it is the latest of
  its slot.
- If it names an item of a slot, the item is of that slot. An owner state it
  names is still the latest. A row it names with `:replaces` only has to be a
  row of its own cell (law 39): whether the write is stale is asked in Allowed.

**Backed** (the act; started; ended; the judging point; the base's sign-in
ways, keys and longest chain of lends at it; the table)

- **The act sits where the table says**: each kind it starts sits at its
  place, and each thing it ends sits there too (§11). A kind of a person's
  record sits in its holder's. The place is not the sender's to choose.
- **The sender is who the act says**: her sign-in way is live in the policy at
  the judging point (laws 3, 30, 32). The door's own acts, sent as `:system`,
  and the acts the core sends for a stored reaction carry no sign-in.
- **Her key signs where the place asks**: on the fixed path, wherever
  signatures are on (law 32), which is in the base and in a lane that opted
  in. That is every voice, "I am here" and challenge, and the owner act and
  the close themselves. A making act is signed when the lane is born with
  signatures on; the law does not say, and this is the session's reading.
- **The cause** (laws 42, 44, 45) **(L26)**: only a stored reaction's act
  carries one, and each of them does; the chain is no longer than the maximum;
  the act sits in the place of its cause, or stands on a live release. Where
  the cause sat in this lane, the release is from that place. Where it sat in
  another lane, the release is one that the reaction holds in the lane the act
  lands in: this gate cannot read the other lane (law 3), so it cannot ask
  that the release is from the source. Law 45's own release for such a write
  is lent from a see on the source and sits in the source's lane. No gate that
  judges the act can read it. The release asked here is a stand-in until the
  laws say which gate checks it.
- **She holds each right she stands on.**
- **What she stands on covers what she does:**
  - a write stands on a write right for its part;
  - a started right is no wider than the id it comes from; giving to a person
    needs the right to give, and nobody gives to herself (law 24); it hangs if
    its source hangs; its chain of lends is no longer than the lower of the
    code's ceiling and the number in the base's policy (law 44). Law 24's
    "lending to one's own agent or run" is not checked: the machine keeps no
    record of whose an agent is, so a holder lends to any agent, run or stored
    reaction without the right to give;
  - giving from an ownership takes one owner, or T where the table says so
    (law 52) **(step 0: law 52)**;
  - a release is sent by a person, from her see on the part it is from, to a
    stored reaction (law 45);
  - an end is sent by one of those the table lets end that id;
  - a one-owner act stands on a live ownership;
  - a T-act: the voices it cites are held by owners of the current owner
    state, agree to this act's content and, by default, were given under that
    state (§8); their holders are a winning set of it. For a removal by
    silence they need only be one of the reduced sets (§9). A removal by
    silence is an owner act that ends only ownerships whose time has run out
    at the judging point and whose new state changes nothing else (law 21): T
    becomes the lower of T and the weight of those who remain. An owner act
    stands on the current owner state and names it (law 17);
  - a change to a piece of the base's policy is a T-act, or its sender stands
    on a hand of that piece (law 22) **(L24)**;
  - a key is added by its own person: her first by signing in, a further one
    signed by a key she already has (law 56). "First" is read as first ever
    **(P15)**;
  - the making of a lane: the line is not made yet, and the act starts one
    "open", one ownership, and one owner state of that one seat (law 55).

**Allowed** (the act; its level; what the refusers are given of its place for
this sender; the lane's "open"; the policy at the judging point; the base's
record of the persons the act names; the code's constants)

- No refuser that reaches the act's level objects (§6).
- The level is a fold of the act, started and the table, and of the judging
  point for one case: an owner act that rests on silence (§6).
- The lane's "open" is one of: open, closed, not made yet. The base has none.
- What the refusers are given of the place: the part's rows when she may see
  it; and, whether she sees or not, its rules, its limit, and the count of her
  root person there. This is the judge's input. Of it law 36 makes hers to
  learn the limit, the rules that look only at the act, and the point she was
  judged at. The count is not on law 36's list: that the judge holds it for
  her is this page's, and it says nothing of who may read it.

## 6. Refusers and levels

| Refuser | Reaches |
|---|---|
| The code: ceilings on any act (law 49); an act starts or ends something **(L20)**; at most one item into a slot (§7); on every owner state an act starts, laws 16, 17 and 18, counted per person (law 18). Law 21's "changes nothing else" is in Backed (§5): only there is it known that an owner act rests on silence. The place (§11) is asked in Backed too; an act refused for its place is refused in the code's name | every level; fixed, not data |
| The base's policy on who may make a lane (law 55) | the making of a lane, and nothing else on a fixed path (law 19) |
| Close | 1–3 |
| Limits: the lower of the lane's limit and the base's cap (law 50), against the count of the root person in the part (law 43). A setting above the cap is kept | 2–3 |
| Rules: the part's stored rules, the rule on a stale write among them (law 39), each run on what the sender may see (law 13); and the base's global rules, which are given the act alone (law 9) | 3 |

| Level | An act that |
|---|---|
| 0 | only ends ids (a permission, a release, a hold on bytes, a voice, a key, a hand, a right to make lanes, a vault entry), or leaves a mark on the fixed path that nothing guards: an "I am here", a challenge, a voice for a level-0 act or for a removal by silence. An owner act that rests on silence is at level 0 too |
| 1 | changes a control: a rule, a limit, a setting, the owner state, close, the making of a lane, a piece of the base's policy, a hand given, a key added, a right to make lanes given, the end of a sign-in way |
| 2 | starts a right: given, lent, or a release |
| 3 | starts a row, with or without a hold on bytes |

- **What close does not refuse** (law 20) **(L23)**. A closed lane takes acts
  that only take away, the voices for an erase by T and the erase, and removal
  by silence. For the last to work, close does not refuse a challenge, an "I
  am here", a voice for a removal by silence, or the removal itself. That is
  why a challenge is at level 0, a voice for an owner act that has the shape
  of a removal by silence is at level 0, and an owner act that rests on
  silence is at level 0. Every other owner act is at level 1: close refuses
  it, the timer's setting included. Open in section L and left alone: a closed
  lane whose timer was off at close and whose quorum is gone.
- **A rule that reads its part** (law 13). With her rows the rule says what it
  says. A sender who cannot see the part is refused only on an act on which
  the rule reads the part; on every other act the rule runs for her. A rule
  that looks only at the act runs for every sender.
- A rule or a limit is lifted by an act below its reach, so neither can block
  its own removal.
- **Must take.** A rightful act of level 0 that starts or ends something,
  within the ceilings, from a sender whose sign-in way is live, is taken in
  every state and for every data setting. "Nothing can refuse" (laws 19, 20,
  21) is true of refusers, not of Backed.
- **The level-0 lemma.** Ending an id at level 0 never turns a refused act
  into a taken one, given all four: one line; a fixed judging point (any taken
  act can move a clock); limits that count acts and not things held; a judging
  point that does not depend on the sender's see. Ending an ownership fails it
  (silence widens what the others can do), which is why that needs an owner
  act. For a key it holds because "her first key" is first ever: if signing in
  gave a key whenever she holds none, revoking her last key would let a
  refused act through **(P15)**.

## 7. Slots

A slot's value is its latest item. A start into a slot may name an item of
that slot:

- the **owner state**: must name the latest (law 17), always, so an owner
  state never starts in a slot of its own. After one taken owner act the named
  state is no longer the latest, so at most one owner act lands per owner
  state. This holds by shape. The one owner state that names nothing is a
  lane's first, in its making act;
- a **row**: may name one, with `:replaces`. It has to be a row of its own
  cell, and it needs see (law 39). Both are in the code;
- a **rule, limit, setting or number of the policy**: never names one. The
  latest wins.

An act starts at most one item into a slot.

**Stale** (law 39). Whether a write with `:replaces` is refused as stale is a
rule of its part, as data. The default: it is refused unless the row it names
is the latest of its cell. The code holds this default only until stored rules
run, and a part's own rule replaces it. The Lean has four values a part's rule
may take: the named row is the latest (the default); no row names it yet; it
is the only row since the last replacing write; never stale. The first three
give different verdicts on three acts (§16, item 8), which is why it is data.
It is a refuser in Allowed, at the reach of rules.

A plain write supersedes nothing. A replacing write, once taken, supersedes
every earlier row of its cell. The conflict is the rows of a cell since its
last replacing write, when there is more than one. `:based-on` is recorded and
never read by the code's own checks; a part's rule may read it (law 39).

Slot items never enter **ended**. That set holds only ids ended by name:
rights, holds, keys, voices, ownerships, the lane's "open".

## 8. T-acts and voices

**Which acts take T** is law 52's list. The owner act and the close take T in
the code. For every other owner power the list is a default with no rule
behind it **(step 0: law 52)**, and it is a column of the table (§11): by T,
erasing another's bytes or another's entry in the email vault, a change to the
base's policy or the handing of a piece of it, and the revoking of another's
key; by one owner alone, the lane's settings and limits, stored rules, the end
of an ordinary permission, and giving a permission. A number of another size
for each power is open (section L).

**Every act that takes T passes in one way** (law 53). A voice is an act of
one owner. It has to be a separate act that lands first: an act carries one
signed-in person, and an act is judged once (law 2). It hangs on her
ownership. It takes the level of the act it names.

**A voice holds two things, apart** (law 53): what it agrees to, which is the
act's place, what it starts and what it ends; and the owner state it is given
under. The voice says that state, and the gate refuses it unless that state is
the current one. This is the session's way of keeping the state with the
voice; the other is that the gate writes the state itself.

**Law 53's three defaults**, each as the table holds it. All three may become
settings of the owner state (section L):

- a voice is dead once the owner state it was given under is replaced: a field
  of the table;
- its owner can take it back before the act lands: the voice's row says its
  holder may end it;
- it cannot be lent: the voice's row says the owner herself starts it. No
  second value is built, since no page says what a lent voice is.

A T-act other than the owner act does not have to stand on the owner state:
its voices are tied to the state, not the act. The owner act stands on it and
names it as the state it replaces (law 17). Anyone may send a T-act once its
voices are in (section L).

## 9. Silence and answering

- **Silence.** Removing the timed-out owners leaves R. The new winning sets
  are those of W that lie inside R, with R itself added. For weights of at
  least 1 this equals law 21's "lower of T and the weight of the owners who
  remain". Weights (5, 0, 1) with T = 6 show the floor of 1 cannot be dropped.
  Weights (2, 2, 2) with T = 5 show why law 21 lets several be removed in one
  act.
- **Blockers.** Beside W the core defines W\*: a set of owners blocks when
  those outside it cannot win. For weights it is the sets whose weight reaches
  the whole weight less T, plus 1. No check of the judge reads it. It is the
  math of "who could then block every change" (section L).
- **Answering.** A challenge against her is open until a later "I am here" of
  hers or a later voice of hers (law 21). Whether her own challenge of another
  answers too is a field of the table, off as the law is written **(step 0:
  law 21)**. An owner act or a close that she sends leaves no item of hers, so
  the three components cannot count those. An answer counts once it is taken:
  ending the voice later does not open the challenge again. Without this the
  level-0 lemma fails.
- **Time.** Her time has run out when some open challenge started at least the
  set time before now, where now is the later of the fixed path's clock and
  the act's stamp. A second challenge changes nothing (law 21). The gate adds
  no margin for the door: under law 58's two distances a removal can come
  early by their sum, and a timer set at or below that sum gives no time
  **(P16)**.

## 10. Reading

A part is served to those with a live see now, at every hop (laws 35, 37). A
row is value, hide or inherit; layers compose as "the topmost row that is not
inherit". Which row of a cell shows as newest is a default worked out at read.
A conflict is shown to the part's readers only (law 39). No read is an input
of §5.

- **A receipt** carries the point the act was judged at. The machine gives it
  to the root person the act is counted to, and to the lane's owners. Law 40
  says "its sender": for an agent's act the machine gives it to the person
  behind the agent, which is wider than the law's word and is the first
  session's choice.
- **What is hers to learn** (law 36): the part's limit, its rules that look
  only at the act, and the point she was judged at. The Lean has a read for
  the first two; the third is on her receipt.
- **A permission** is seen by its holder, by its giver while the permission
  she gave it from stands, by a lender above it and, as an owner, by any one
  owner (law 28). The same four may end it.

## 11. The table of kinds

This is the only domain parameter. Each entry is who backs the act, its level,
and where the kind sits. The table below is `Table.v3`.

**Sits.** A kind sits on the fixed path, on a part, in the base's policy, or
in its holder's own record in the base. It holds for starts and for ends: an
end sits where the thing it ends sits. An act that sits elsewhere is refused
in the code's name. Where an act that takes T sits, other than the owner act
and the close, is open (section L): here an erase by T sits on the part of the
bytes.

| Kind | Sits | Started by · level | Lasts | Ended by · level |
|---|---|---|---|---|
| Row | its part | sender's write on the part · 3 | until replaced, in its cell | superseded by a replacing write (§7) |
| Right, given | the part it is on | sender's right, with the right to give; to another party; from an ownership, one owner **(step 0: law 52)** · 2 | once | holder; giver while the id she gave from is live (laws 26, 28); any one owner · 0 |
| Right, lent (agent, run, reaction, or a person) | the part it is on | sender's right; to a person, with the right to give · 2 | while its source | holder; a lender above; any one owner · 0 |
| Release | the part it is from | a person, from her see on that part, to a stored reaction (law 45) · 2 | while its source | holder; a lender above; any one owner · 0 |
| Hold on bytes | the part of its row | the upload, with its row; its holder is the root person (law 47) · 3 | once | its writer; W for another's · 0 |
| Rule, limit, setting | the part it governs | any one owner · 1 | until replaced | setting or lifting is a new value · 1 |
| Ownership | fixed path | only inside an owner act or the making act · 1 | once | only inside an owner act · 1 |
| Owner state | fixed path | W of the state it names; the first, its lane's making act · 1 | until replaced | the next owner act; the reduced sets after silence |
| Lane ("open") | fixed path | the making act: a person, or her agent, as the base's policy allows; one owner at birth (law 55) **(step 0: law 55)** · 1 | once | close, by W · 1; never the base |
| Voice | fixed path | the owner herself · the level of the act it names | while her ownership and, by default, while the owner state it was given under | herself · 0 |
| Challenge | fixed path | any one owner against another · 0 | until answered (§9) | never |
| "I am here" | fixed path | the owner herself, with the timer on or off (law 21) · 0 | a mark | never |
| Global rule, cap, longest chain of lends, who may make a lane (base) | the policy | W, or whoever W handed that piece to (law 22) · 1 | until replaced | a new value |
| Sign-in way (base) | the policy | W, or whoever W handed it to · 1 | once | W, or whoever W handed it to · 1 |
| Hand of a piece of the policy (base) | the policy | W · 1 | once | its holder; any one owner of the base **(L24)** · 0 |
| Key (base) | its person's record | the person herself: her first by signing in, a further one signed by a key she has (law 56) **(P15)** · 1 | once | its person; W of the base · 0 |
| Right to make lanes (base) | its person's record | any one owner of the base. Law 55 does not say who gives it · 1 | once | its holder; any one owner · 0 |
| Vault entry (base) | its person's record | the door | once | its person; W of the base for another's · 0 |

Every act on the fixed path is signed where signatures are on (§5). That is a
rule of the place, so it is not in the rows.

A vault entry stands in the model for "she has signed in" (law 16). Law 48's
vault is a store of its own beside the lines; that it sits in her record here
is the session's choice.

## 12. Shape, theorem, parameter

**By shape** (true for every table): laws 1, 2, 6, 7, 8, 9, 14, 15, 19, 25,
26; refuse-only in 13; removed law 10; the input laws 3 and 31; "no rule reads
an index", "no verdict reads through layers", "no verdict reads the bytes";
one owner act per owner state; "falls with its lender" in 42 and 45;
independence of holds in 47; law 50's cap.

**Theorems** (need a proof): law 4 across interleavings; law 27; silence keeps
law 18 for every number of owners; the per-part clock is forced; the level-0
lemma; must take; nothing lent ends its source; an end can be undone, up to
id, exactly when nothing was lent under it; an act id is used once (law 54); a
reaction fires once for a cause (law 42); a chain of causes has a maximum
(law 44).

**Parameters** (table entries, fields or constants; the calls, locks and
answers live here): 16, 17, 18's second rule, 20, 21, 22, 23, 28, 29, 30–33,
38, 40, 43–44, 49–51, and:

- law 52's list, a column of the table and not a theorem;
- law 53's three defaults (§8);
- law 39's default meaning of "stale", and a part's own rule;
- law 44's two numbers: the longest chain of lends, in the policy under a
  ceiling in the code, and the longest chain of causes. `Table.v3` has 8 for
  the ceiling and for the chain of causes. Both numbers are a session's;
  nothing is claimed for them, and the statements about a chain of causes are
  said for every number;
- law 55's who may make a lane, in the policy;
- law 21's answering acts **(step 0: law 21)**;
- law 56's reading of "first" **(P15)**.

## 13. What the machine assumes of the door

Law 58 assumes four things of a door. No gate can check what a door stamps, so
no verdict reads them and no table holds them. Each statement about time or
freshness carries the assumption it uses as a hypothesis, with the distances
as numbers (`Door` in the Lean). The distances are data, and none is chosen
(section L).

1. Only a door appends to a depot.
2. The time a door stamps is within a set distance of the time the act reaches
   the depot, behind as well as ahead. Without the bound ahead, one owner and
   one early stamp remove every other owner of a timer lane; without the bound
   behind, challenges stamped late on a quiet fixed path do the same
   (`aStampAheadCapturesALane`, `aStampBehindCapturesALane`). With both, a
   removal by silence comes early by at most their sum
   (`silenceTakesTheSetTime`), and a timer set at the sum gives no time
   (`aTimerAtTheSumRemovesAtOnce`) **(P16)**.
3. The base point a door stamps is at most a set distance behind. Until a door
   has heard of a change in the base, its acts are judged by the older policy
   and keys (`aRevokedKeyStillSigns`). An "I am here" closes that in its lane
   (`anIAmHereClosesTheKeyWindow`).
4. The door's pacing always leaves each person room for acts that only take
   away and for an "I am here".

Law 58 also says that no gate can check these. That clause was not put to Sid
**(step 0: law 58)**; nothing here is stated of it.

**The core's runner** is believed in the same way, for the cause it stamps on
an act whose cause sits in another lane **(L26)**.

## 14. What would break it

The machine falls if a law's check needs a fourth function, an input outside
the lists of §5, or a fourth component in §3.

**This section's own test fired.** Law 54 asks that an act id is used once in
a line. A refused act leaves no mark in started, ended or reached, and an act
that only ends ids leaves none of its own id. So the judge has to read the
record of act ids: a fourth component. On the letter of this section the
machine of three components fell.

**What still holds:**

- No fourth function was needed. Live, Backed and Allowed still read only
  started, ended and reached.
- The record is read once, by the step, before the three functions. It decides
  three things: whether the act's id is its sender's own, whether the id is
  already held, and whether a stamped cause is true to the line.
- A refused act changes the record and nothing else.

**The lists of §5 grew**, each by a fold of what the machine holds or by a
field of the base at the judging point:

- Backed needs the judging point itself (found by the first core), and of the
  base also the longest chain of lends (law 44).
- Allowed needs the act's level (found by the first core); the level of an
  owner act that rests on silence needs the judging point (law 20); the lane's
  "open" has a third value, not made yet (law 55).

**Seams that are left**, none of them a break of this section's test. Each is
in the report of the change:

- Law 45's release for a write to another lane cannot be read by any gate that
  judges the act (§5).
- An act refused because its cause is not true to the record still uses its
  id, so the true act for that cause then gets the word for a used id.
- One cause gives one act of one reaction. A reaction that should send two
  acts for one cause needs an index in the value of the id.
- Law 55 lets the making act lend to the agent that asked. A lend sits on a
  part and the making act on the fixed path (law 57), and the lane has no
  ownership to lend from until the act is taken. The Lean's making act lends
  nothing.
- A voice takes the level of the act it names, so a voice for an act of level
  2 or 3 is reached by limits though it sits on the fixed path (law 19).
- A give stands on its own (law 26), so a holder with the right to give can
  have another person give her a copy that her own giver cannot end. The
  machine refuses only the give to herself.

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
and table field has two values that some column tells apart. Rows that rest on
something that is not decided are pending.

Measure: the set of certified cells (law, column), each one theorem for all
histories and all members of the column. One candidate is strictly better when
its set strictly contains the other's. Sets that do not nest are not ranked.
Each row also carries a readout: independent (a witness is shown), derived
(proved from the others) or unknown.

Nothing of this section is built.

## 16. Lean plan

`proofs/` is a Lake project on Lean 4.36.0. The machine is a library of its
own, `Machine`, beside `Softland`.

**Core, computable** (`proofs/Machine/Core.lean`, about 2,000 lines).
Stamps; winning families with the weighted instance, the silence operation and
the blockers; act ids; items and the three components; an act with its cause;
the table as data; Live, Backed, Allowed; the line with its record, the answer
to an arrival, step and run; the base as a line; reads; a bytes map that no
judge type mentions. The weight is in Backed: who backs each kind of start and
end, voices and their content, removal by silence, the cause.

There are two table values. `Table.v3` is the laws of the third pass, and this
page describes it. `Table.page` is the laws before the third pass, unchanged:
every field added for the third pass is off in it. Where the third pass leaves
a thing to data or calls it a default, it is a field of the table or of the
policy.

`Machine/Statements.lean` states the items below; `Machine/Pairs.lean` holds a
test pair for each, 459 checks by evaluation; `Machine/Proofs/` holds the
proofs, which were written for the core before the third pass and have to be
found again.

**Track A — the machine.**

1. Shape: a refused act changes only the record; the state and the record only
   grow; verdicts are equal under any bytes map, index or other lane; one
   owner act per owner state; an item id starts once.
2. Silence: law 18 and "no two disjoint winning sets" are kept for every
   winning family; equality with the page's rule for weights of at least 1;
   the witnesses of §9; a race at (1,1,1,1; 2) and none at (2,2,2; 3); no
   single (weights, T) gives "a majority of founders and of investors".
3. Grounding: an end unseats exactly what was lent below it; re-giving revives
   nothing; law 27; no start exceeds its source; no give under a lend; nothing
   lent ends its source; the clean-end condition. A release is counted with
   the given and the lent.
4. Floor: must take; the level-0 lemma with one counterexample for each
   dropped hypothesis.

**Track B — the clashes of the laws before the third pass.** Kept on
`Table.page` as the record. Each has a test pair that runs the same history on
`Table.v3`.

5. The writer who cannot see: no judge gives her the part's clock, her
   verdict, and a verdict that depends only on her view. Law 36 now says that
   the point she was judged at is hers to learn.
6. Authority seams: global rules changed below T through a handed part
   (closed by laws 22 and 56); another's key written (law 56); a voice for a
   close that survives a change of owner state (law 53); no voice in a closed
   lane (law 20); one person with two ownerships (law 18).
7. The base and doors: the stale read inside the base (closed by law 7); the
   window in which a revoked key still passes, and capture by a time stamp
   ahead (what law 58 assumes of a door); removal below T by an ended sign-in
   way and one challenger (open: section L).
8. Stale: the three-act trace that separates the meanings of §7 (law 39 makes
   it a rule of the part).

**After the first mend, and the third pass.**

9. What the first mend makes hold: the fixed path is not the sender's choice;
   an end sits where what it ends sits; one item into a slot; every owner
   state that is reached meets laws 17 and 18, counted by person; every owner
   act has its own owner state; an "I am here" closes the window of a revoked
   key; what law 58's two bounds give a removal by silence, and what a timer
   at their sum gives.
10. What the third pass adds: the record only grows; an act id is used once; a
    repeat is answered and not judged; nobody else uses her ids; only a stored
    reaction's act carries a cause; a cause fires a reaction once; a chain of
    causes has a maximum; a reaction writes where its cause sat, or stands on
    a release; a release is a person's, to a stored reaction; nobody gives to
    herself; an act that does nothing is refused; a closed lane keeps its
    owners but for silence, and what it still takes; a lane is born with one
    owner; only a person adds her key; no key after the last is revoked; a
    change to the policy takes T or a hand; a key is revoked by its person or
    by T.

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

## 18. In symbols

The machine on one page of notation. It is a view of `Core.lean`, not a third
copy of the machine: each line names the definition it mirrors, and the Lean
is what holds. Everything is `Table.v3`. `a` is an act; `pₐ` its place, `cₐ`
its stamp; `π(n)` is what the base holds at point n; "mine" is the items in
`standsₐ` that the sender holds.

```
STATE     σ = (S, E, r)        S : list of items   started, in order      grows   State.started
                               E : list of ids     ended                  grows   State.ended
                               r : Place → C       reached                rises   State.reached, reachedOf
LINE      ℓ = (σ, ρ)           ρ : list of (act, verdict, point, root)    grows   Line, Judged
STAMPS    C = BasePt × Edition × Time          ⊔ = later of, by coordinate         Stamp, Stamp.later

IDS       id(a) = (sender, value)  or  (sender, id of the cause)                   ActId
          ok(a)   ⇔ sender(id a) = who(a) ∧ (a has cause c ⇔ id(a) = (who a, act c))   Act.idOk
          held(i) = the first (b, v) in ρ with id(b) = i and ok(b)                 Line.held
          sent(a) = a without its stamp and its sign-in outcome                    Act.sent

ARRIVAL   answer(ℓ, a) =                                                           Line.answer
            refused(code)      if ¬ok(a)
            again(v)           if held(id a) = (b, v) and sent(b) = sent(a)
            used               if held(id a) = (b, v) and sent(b) ≠ sent(a)
            refused(code)      if a has cause c and c is not true to ρ             Line.causeOk
            judge(σ, a)        otherwise
          c true to ρ ⇔ held(act c) = (b, taken) ∧ place(c) = p_b ∧ depth(c) = depth(b) + 1
                        or  held(act c) = none ∧ place(c) = "another lane"

JUDGED AT j(a) = cₐ ⊔ r(pₐ)       in the base: base point of cₐ = position of a     judgingPoint, baseStep
VERDICT   judge(σ, a) = taken ⇔ Live(a) ∧ Backed(a) ∧ Allowed(a)                   judge
STEP      judged and taken:    S ← S ⧺ startsₐ (at pₐ, stamped j(a))               State.take, Line.step
                               E ← E ⧺ endsₐ,   r(pₐ) ← j(a),   ρ ← ρ ⧺ (a, taken)
          judged and refused:  ρ ← ρ ⧺ (a, refused);  σ unchanged
          again, used:         ℓ unchanged

LIVE      live(i)   ⇔ i ∈ S ∧ i ∉ E ∧ (hangs(i) ⇒ live(from i))                    chainLive
          cur(s)    = the last item of S in slot s                                 isLatest
          stands(i) ⇔ if i is in a slot then i = cur(slot i) else live(i)          stands
          Live(a)   ⇔ the ids of startsₐ are new and differ                        liveWith, Live
                      ∧ ∀e ∈ endsₐ.  e ∈ S ∧ e ∉ E
                      ∧ ∀i ∈ standsₐ.  stands(i)
                      ∧ ∀x ∈ startsₐ that names y.  y is of x's kind, place and slot,   namesOk
                            and (x is a row  or  y = cur(slot y))

BACKED    Backed(a) ⇔ placed ∧ who ∧ signs ∧ caused ∧ holds                        Backed
                      ∧ ∀x ∈ startsₐ. start(x)  ∧  ∀e ∈ endsₐ. end(e)
  placed  each kind in startsₐ sits at pₐ: the fixed path · a part · the policy     placed, Sits.admits
            · its holder's record;   each e ∈ endsₐ sits at pₐ
  who     who(a) = system  or  who(a) is a stored reaction  or  wayₐ ∈ ways(π(j))
  signs   pₐ = fixed path ∧ signatures on  ⇒  (who a, keyₐ) ∈ keys(π(j))            mustSign, signed
            signatures on:  the base · a lane whose owner state says so
                            · a making act that says so
  caused  no cause  ⇒  who(a) is not a stored reaction                             caused
          cause c   ⇒  who(a) is a stored reaction ∧ 1 ≤ depth(c) ≤ max
                       ∧ ( pₐ = place(c)
                           or a stands on a release from place(c)                  released
                           or place(c) = "another lane" ∧ a stands on a release    releasedHere
                              that who(a) holds in this lane )
  holds   every ownership, given right and lent right in standsₐ is who(a)'s

  start(x)  the row of kind(x) in the table says who starts it, and              startBacked, payloadOk
            (base only) the line is the base;  (lasts) x hangs · sits in a slot · neither;
            (names) must · may, with see · never
     write            from(x) ∈ mine, with write on pₐ
     give             holder(x) a person, not who(a);  from(x) ∈ mine, not lent,
                      with give;  rights(x) ⊆ rights(from x);
                      from an ownership: one owner, or T(a)                         Table.ownerGive
     lend             from(x) ∈ mine;  rights(x) ⊆ rights(from x);  x hangs;
                      to a person: with give;
                      chain(from x) + 1 ≤ min(ceiling, maxLends(π(j)))              lendMax
                      a release:  who(a) a person, holder(x) a stored reaction,
                                  see ∈ rights(x)
     upload           holder(x) = root(a);  from(x) is a row with a digest,
                      started by a                                                  actRoot
     one owner        a stands on a live ownership of who(a)                        ownsNow
     owner act        x is a seat of the owner state that a says, held by its person
     W                T(a);   or x is the first owner state, in a making act        makes
     W or handed      T(a);   or mine holds a hand of kind(x)
     herself          a stands on a live ownership of who(a)
                      a voice:  holder(x) = who(a);  x hangs on that ownership;
                                under(x) = cur(owner state)
     door             who(a) = system
     making           the line is not made;  a starts one "open";                   unmade
                      a says one owner state, of one seat
     own key          holder(x) = who(a), a person;
                      a is signed by a key of hers  or  she never had a key

  end(e)    the row of kind(e) says who ends it                                    endBacked
     holder · giver, while the id she gave from stands · a lender above · one owner
     · W: T(a) · owner act: e is not a seat of the state a says
     · handed: mine holds a hand of kind(e)

  T(a)      s = cur(owner state),  V = the voices in standsₐ                        tBacked
            ∀v ∈ V.  agrees(v) = content(a) ∧ holder(v) owns in s ∧ under(v) = s
            ∧ (a says an owner state ⇒ s ∈ standsₐ)
            ∧ ( owners(V) ∈ W(s)   or   silent(a) )                                 votersOf
  silent(a) a ends only seats of s whose time has run out at j(a);                  bySilence
            a starts one owner state and nothing else:  s without them, T′ = min(T, w(rest));
            owners(V) ∈ W(s)↾rest
  content(a) = (pₐ, startsₐ, endsₐ)                                                 contentOf

ALLOWED   Allowed(a) ⇔ no refuser objects                                           refuser, Allowed
     code    every level   |a| ≤ the ceiling · a starts or ends something
                           · one start into a slot · each owner state it says is
                           lawful · each owner it adds has signed in, and holds
                           a key where signatures are on                            lawfulState
     policy  a making act  its one owner is who(a), or the person at the root of    mayMake
                           who(a)'s right to make lanes;  she has signed in;
                           where the policy says so, she holds the right
     close   lvl ≥ 1       the lane is closed                                       openFor
     limit   lvl ≥ 2       count(root a, pₐ) + |startsₐ| > min(limit(pₐ), cap(π(j)))   limitInForce, countFor
     rule    lvl = 3       a rule of pₐ objects to a row, run on what who(a)        Rule.objects, rulesOf
                           may see;  or a global rule does, on the act alone
     lvl(a)  = the highest level of what a starts and ends:                         Act.level, levelAt
               takes away, or a mark nothing guards 0 · control 1 · right 2 · row 3
               a voice: the level of what it agrees to                              contentLevel
               an owner act that rests on silence, and a voice for one: 0           restsOnSilence, silentShape
     stale   the default rule of a part: a row that names y is refused              staleUnder
             unless y = cur(its cell)

OWNERS    W ⊆ 𝒫(O)             weighted:  W = { V : w(V) ≥ T }                      Family, Family.weighted
          lawful:   T ≥ 1, w ≥ 1, w(O) ≥ T,  |O| ≥ 2 ⇒ ∀o. w(o) < T,                 lawfulState
                    one ownership for each person
          silence:  W↾R = { V : V ∩ R ∈ W } ∪ { V : R ⊆ V }                          Family.silence
                    weighted:  T′ = min(T, w(R))                                    Family.pageRule
          blockers: W* = { B : O∖B ∉ W }         weighted:  T* = w(O) − T + 1        Family.blockers, blockersT

CHALLENGE open(c, o) ⇔ no "I am here" of o and no voice of o was started after c    openChallenges, answers
          out(o)     ⇔ ∃c open against o.  time(c) + set ≤ time(j(a))               timedOut

BASE      π = one policy after each act of the base;  π(n) is the newest for n past its end   BaseRecord, policyOf
          policy = (ways, keys, maxLends, signedIn, cap, global rules, lanes by right, makers)   Policy

READS     rows(x)    = the rows of the parts x may see now                          Line.seenBy
          receipts(x)= the entries of ρ counted to x;  all of ρ for an owner
          learn(p)   = (limit(p), the rules of p that look only at the act)          Line.hersToLearn
          rights(x)  = held by x · given by x while its source stands                Line.rightsSeenBy
                       · lent below x · all, for an owner

DOOR      no gate reads these (law 58).  For the true time t(a) of an act:           Door
          t(a) − behind ≤ time(cₐ) ≤ t(a) + ahead        (Timed.within, in Statements.lean)
```

**Statements** (in `Statements.lean`; none is proved for the third pass yet):

```
ids         at most one entry of ρ for each id that carries its sender              anActIdIsUsedOnce
refused     answer(a) ≠ taken ⇒ σ unchanged, and ρ gains at most (a, refused)       refusedChangesNothing
replay      the line of run(h) is the same under any bytes and any index            verdictsIgnoreBytesAndIndexes
lanes       a lane's line is what its own acts give                                 lanesDoNotReadEachOther
must take   Live ∧ Backed ∧ within the ceiling ∧ a does something ∧ lvl(a) = 0 ⇒ taken   mustTake
level 0     e only ends, lvl(e) = 0, same j:  refused before e ⇒ refused after e    theLevelZeroLemma
linear      at most one taken owner act names a given owner state                   oneOwnerActPerOwnerState
silence     W lawful ⇒ W↾R lawful;   no two disjoint sets in W ⇒ none in W↾R        silenceKeepsLaw18, silenceKeepsNoRace
time        within the door's two distances, a removal by silence follows its       silenceTakesTheSetTime
            challenge by at least  set − (behind + ahead)
```

**What each name of known math gives for free.** A name is here only with the
fact it brings.

| Name | The fact |
|---|---|
| Join-semilattice (C, ⊔) | A place's clock is the join of the stamps of the acts taken there. It never goes back (`theStateOnlyGrows`), and it does not depend on the order in which they were taken. |
| Forest with a grow-only E | Live only shrinks as E grows. Nothing ended comes back (`endedIsEnded`), and nothing is written when a lender ends (`anEndUnseatsExactlyWhatHangsOnIt`). |
| Meet of refusers | Allowed is "no refuser objects". Adding a refuser never turns a refused act into a taken one. Removed law 10 falls out. |
| Fold | The line is a fold of the acts that arrive. A second run gives the same line, and the bytes cannot matter (`verdictsIgnoreBytesAndIndexes`). |
| Dual game | W\* says who can block every change: B blocks exactly when no winning set avoids it. For weights it is one number, T\* = w(O) − T + 1, and the blockers of the blockers are W again. A veto player is an owner who is in W\* alone. Test pairs check the number on three families and the second fact on one; neither is a statement yet. |

**Left out of this section, and why.** Each was in the draft of 14 December
and has no definition in `Core.lean` to mirror:

- the row monoid `x ▷ y` and `read(stack)`: layers are put together at read
  and no verdict reads through them, so the core has no layers. The Lean has
  only the three states of a row and the conflict of a cell (`liveRows`);
- "one view", that two histories a person cannot tell apart give her act the
  same verdict: it is false at the part's clock (`theWriterWhoCannotSee`,
  `noJudgeForTheWriterWhoCannotSee`), and law 36 no longer asks for it;
- "up-closed" for W: the Lean's family is any set of winning sets, and the
  statements about silence hold for every one. Only the weighted family is
  up-closed;
- the measure of §15: it is not built.

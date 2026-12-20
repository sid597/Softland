# Softland — the machine under the laws of Waist 1

Written 14 December 2026 by the session that merged five independent readings
of [LAWS.md](LAWS.md) (commit `4f2c7972`).

**What is his and what is a session's.** Every line here is a session's.
Nothing on this page is Sid's decision. `LAWS.md` stays the authority. Where
the machine rests on something that is not decided, the line carries a mark
and the matter is in one of three places:

- **(P15), (P16), (L20) to (L26)**: a question of [PASS-3.md](archive-2026-12-20:history/proofs-2026-12/PASS-3.md),
  "After the third pass". None is answered.
- **(section L)**: a line that `LAWS.md` lists as open.
- **(step 0: law n)**: a law that the check of the laws against Sid's words
  failed
  ([check-laws-v3.md](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-2/check-laws-v3.md)).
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
[The report](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/core-report.md) lists
each place where the page was changed to follow a definition.

**Proved later the same day, by another session:** 57 statements, against the
laws as they stood before the third pass
([its report](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/proofs-report.md)).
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

[The report of this change](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-2/mend-core-report.md)
says what was done for each item, what the machine could not follow, and
which questions it found. **Nothing of the third pass is proved.** The
statements were restated where the laws asked
([statements.md](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/statements.md)),
each has a test pair that runs, and the proofs have to be found again.

**Brought in line with the core's edition 2, 15 December 2026 (run 3, frozen
at `d7a609cc`).** The core was mended for the fourth pass of `LAWS.md` (laws
59 and 60 among it). The new behaviour sits behind six table flags, on in
`Table.v3` and off in `Table.page`, and in new fields of the owner state.
Only the passages that edition 2 made wrong were changed;
[the mend report](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-3/mend-report.md)
goes law by law. In one line each:

- a picked act id holds the lane (law 54);
- the state has a fourth fold, `sent`, which the clock reads (law 21; §3, §9,
  §14);
- what stops a challenged owner's clock, and law 53's three voice defaults,
  are values of the owner state (laws 17, 21, 53; §8, §9);
- the powers of law 52 that take T are fixed in the code (§8);
- an item keeps the root person its act was counted to, and who gave it and
  from what (laws 26, 43; §3, §5);
- whose agent an agent is is a fact of the base (law 60; §5, §11);
- an id stood on that is a row is refused, and an end names what it ends from
  (law 59; §5);
- a cause in another lane is refused (law 45; §5, §14);
- `:system` holds nothing (law 23); limits reach only acts in a part (law 19);
- a narrowing, a key leave and a right that covers one exact act (laws 26, 29,
  56; §5, §11);
- an act on a person's keys is signed (law 32); an id she may not see is ended
  as one that does not exist (laws 35, 36, 40);
- a closed lane takes an owner act that only switches the timer on (law 20);
- the base makes a point only for an act that changed its policy or a
  person's record (law 7).

Nothing of edition 2 is proved; the guards of `Machine/Edition2Pairs.lean`
pass.

**Brought in line with the core's edition 3, 15 December 2026 (run 4, frozen
at `af839ec6`).** The causes of
[the cause map](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-4/cause-map.md)
were mended; [the mend report](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-4/mend-report.md)
goes cause by cause. Only the passages that edition 3 made wrong were changed.
In one line each:

- an item's id is the id of the act that starts it and its index, and an
  agent's id carries its person; the gate makes both only in `Table.v5`
  (law 54, 60; §2, §4, §16);
- an act under a picked id of another lane than the line's is refused in the
  code's name (law 54; §5);
- what was sent leaves out the key; the record keeps the act with the ids the
  state started (laws 29, 54; §3, §4);
- an act names only what she may see, stands only on what is hers, and names
  no voice it does not count: else it is refused as if the id were not there
  (law 59; §5, §10);
- a narrowing is at level 1, sits with what it narrows, and what is left of a
  right is the meet of all its narrowings; see of a part needs a right on the
  part (laws 20, 26, 35; §5, §6, §11);
- the end of a thing whose ending does not only take away, or of an id not
  there, is at level 1 at least (law 20; §6);
- a kind of a person's record sits in its holder's, with no fallback; a lend
  of a hand or of a right to make lanes sits only where it comes from (laws 56,
  57; §5, §11);
- `:system` comes through a live sign-in way and sends only the door's kinds
  (law 23; §5);
- an agent the base keeps for nobody is counted to itself; a hold is held by
  the writer of its row (laws 43, 47; §2, §5, §10);
- any taken act of hers on the fixed path stops her clock, and `sent` keeps
  the kinds of each act (law 21; §3, §9);
- an agent makes a lane only for the person the base keeps it for, and a lend
  of a right to make lanes to one's own agent is in the policy (laws 55, 60;
  §18);
- the base makes a point for a taken act that changed what its policy holds,
  wherever it sits (law 7; §18);
- `Reached.lean` defines a reached state (§16).

Nothing of edition 3 is proved; the judge's build and the guards of
`Machine/Edition3Pairs.lean` pass.

**Brought in line with the core's edition 4, 16 December 2026 (run 5, frozen
at `28c5f962`).** The fifteen causes of
[the cause map](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-5/cause-map.md)
and the readers' sixteen checked breaks were mended;
[the mend report](archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-5/mend-report.md)
goes cause by cause. Only the passages that edition 4 made wrong were changed.
In one line each:

- the machine begins empty: the base's first acts are judged as any act, the
  deploy's outcome standing in for a sign-in way while the deploy's lock is
  open (laws 16, 23, 31, 56; §4, §5 "The base's first acts", §11, §16);
- a state says which line it is, and a picked id is held against that line's
  own number, the base's being one constant of the code (law 54; §3, §5);
- everyone holds a give, made by an owner from her own ownership, and its
  narrowings; a person stands on it and sees it, an agent, a run or a stored
  reaction stands on it not; everyone sends nothing, and nothing is lent to it
  or from what it holds (laws 24, 25, 26, 28; §2, §5, §10, §11);
- a voice and a narrowing are at level 0: a closed lane takes any voice and
  the narrowing of a permission (law 20; §6, §8, §11);
- a taken act ends what it used: each voice it stands on that agrees to it,
  and a right of one exact act that its write used, with the rights above it
  on that act (laws 26, 29, 53; §8, §18);
- `:based-on` is kept on the act, outside what it says (law 39; §4, §8);
- in an act's content a start held by its own sender is written with one
  placeholder holder, unless its kind names its holder (law 53; §8);
- a row's holder is its sender; the writer of an agent's bytes is the person
  the base keeps it for (laws 23, 47; §5, §11);
- the door's pace of making lanes and its distances are numbers of the base's
  policy that no verdict reads (laws 55, 58; §11, §13, §18);
- a limit counts what stands, a row while it is a live row of its cell, and
  the act adds its counted starts only (laws 19, 39, 43, 51; §5, §6, §18);
- what an act may name or end is read only from the ids it names; an act the
  owners' voices pass is not asked it (law 59; §5, §10, §18);
- her clock is stopped by a taken act she sent; an item counts as her answer
  only among those a state began with (law 21; §9);
- she reads the receipts of the acts she sent and of her agents' acts, an
  owner all (law 40; §10, §18);
- an act of the base is stamped at the newest point its record holds (law 5;
  §2, §18);
- `Policy.sameFor` and `State.rowsFor` take the state and the act (laws 3,
  59); `Reached.lean` begins from the empty machine; `Edition4Pairs.lean`
  holds the guards (§16).

Nothing of edition 4 is proved; at the freeze the judge's build and the 79
guards of `Machine/Edition4Pairs.lean` pass (the freeze's commit message; not
run for this page).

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
  Since edition 3 its id is the id of the act that starts it and its index in
  that act (law 54); the gate makes it so only in `Table.v5`, and in
  `Table.v3` the act names its ids.
- **Act id.** The id of an act: its sender, its lane and a value she picks
  (law 54).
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
  act's own stamp. In the base, its base point is, since edition 4, the
  newest point the base's record holds when the act arrives (laws 5, 7);
  edition 3 stamped one past it, which reads the same policy. The base makes a new point only for a taken act placed in its
  policy or in a person's record.
- **Slot.** A place that holds one value at a time: the lane's owner state, a
  cell `[part entity key]`, a rule, a limit, a setting, a number of the
  policy.
- **W.** The winning sets of an owner state: the sets of owners whose weights
  reach T. **W\*** is its blockers: the sets of owners without whom nobody
  wins (§9).
- **Root person.** The person at the top of a chain of lends. Agents, runs and
  stored reactions only borrow, so every chain ends at a person. For an agent
  it is the person the base records the agent as hers (law 60); where it
  records none, the agent itself (edition 3). In `Table.v5` an agent's id
  carries its person, and "agent n is hers" is refused from anyone else.
- **Everyone** (since edition 4, law 24). A holder of a give and of the
  narrowings of it, and of nothing else. It sends nothing, and nothing is lent
  to it or from what it holds. What it holds, every person holds; agents, runs
  and stored reactions only borrow, so they do not stand on it (law 25).
- **Cause.** What the core's runner stamps on an act it sends for a stored
  reaction (§4).
- **Release.** A lend from a person to a stored reaction, made from her see on
  a part, that lets the reaction write elsewhere what it read there (law 45).
- **Hand.** A piece of the base's policy that its owners, by T, let one party
  change (law 22).

## 3. What the judge reads

Five things, each only growing. Four are folds of the taken acts:

- **started** — the items in order: id, kind, holder, place and slot, payload,
  the id it came from, whether it hangs on that id, the item of its slot that
  it named (§7), and its stamp, which is the point its act was judged at.
  Since edition 2 the gate also writes the root person its act was counted to
  (law 43), and for a permission who gave or lent it and the id it was given
  or lent from (law 26);
- **ended** — a set of ids;
- **reached** — a stamp for each place;
- **sent** — for each taken act on the fixed path: its sender, the ids it
  ended, and how many items the line had started before it (law 21). The
  clock reads it (§9): a taking back of a voice and a close leave no item of
  hers. Since edition 3 it also keeps, for each act, the kinds of act it is
  and whose (`Sent.acts`): the voice's holder, the owner state's, the
  sender for a close or any other act.

The fifth is new with law 54:

- **the record** — every act the line has judged, taken or refused, with its
  verdict. It holds what law 54 asks: the act's id, the digest of what was
  sent, and the verdict. The Lean keeps the act itself in place of its digest,
  with the ids the state started (in `Table.v5`, the made ones).

Since edition 4 a state also says which line it is: the base, lane n, or not
said (law 54, `LineOf`). A reached line says it; not said is a state written
by hand, read as edition 3 read every line. The step keeps it. The deploy's
lock and the base's first owner are read from the state (§5, "The base's
first acts"); nothing new is stored.

The step reads the record before any of the three functions (§5). The three
functions read only started, ended, reached and sent, and the base at the
judging point.

These are folds of the first four and add no information: the latest item of
a slot, the rows of a cell since its last replacing write, the open
challenges, the count for each (root person, part), whether an id's chain is
live, what a permission gives now after its narrowings, whether the line is a
lane that is not made yet.

## 4. An act

- **Its id.** The sender, the lane, and a value she picks (law 54). For an
  act with a cause the value is the id of the act that fired it, so one cause
  gives one act of one reaction (law 42), and its lane is its cause's. The
  store keeps the id so that it shows no sender; the Lean keeps the parts so
  that the gate's check of
  the sender's half can be written. A lane's id is the id of the act that made
  it (law 55).
- **The sender**, with her sign-in outcome (person, verifier, base point:
  law 31) and the key she signs with where the place asks. No check reads the
  sign-in outcome's own base point: §5 reads the base at the judging point.
  Since edition 4 the outcome may name the deploy in place of a sign-in way
  (laws 23, 31); §5 takes it only in the base, while the deploy's lock is
  open.
- **One place** (law 57).
- **The stamp.**
- **The items it starts, the ids it ends by name, the ids it stands on.**
- **Its `:based-on`** (since edition 4, law 39): a map from an id to a whole
  number, kept on every act and outside what it says (§8). No check of the
  judge reads it; in edition 3 it was a field of a row.
- **A cause**, only when the core's runner sends the act for a stored
  reaction (law 42). The stamp holds three things: the id of the act that
  fired the reaction; the place that act sat in, or that it sat in another
  lane; and the length of the chain of causes, this act counted. What the
  stamp holds is this session's choice **(L26)**. A person's act, an agent's
  and a run's carry none.

**What was sent** is the act without what the door adds: the stamp, the
sign-in outcome and, since edition 3, the key it is signed with. Two things
under one id are the same act when what was sent is equal; in `Table.v5` they
are compared with the ids the gate makes. No law says which fields the digest covers; this is the session's
reading.

## 5. The verdict

**First, the record** (law 54). The step reads it before any function:

- An act whose id does not carry its own sender, or whose id does not come
  from its cause, is refused in the code's name. It uses no id, so nobody else
  can use her ids.
- An act under an id the line holds is not judged (asked before the lane).
  Since edition 3 an act under a picked id whose lane is not the lane of the
  first act the line took under a picked id is refused in the code's name
  (law 54). Since edition 4 a line that says which it is holds the lane of a
  picked id against its own number, the base's being one constant of the code
  (`Code.baseLane`); only a line that does not say reads its first taken id.
- Of an act under an id the line holds, the same act is answered
  with the verdict that was kept. Another thing gets a word of its own and
  changes nothing.
- An act of a stored reaction whose cause is not true to the record is
  refused in the code's name; only a stored reaction's cause is held against
  the record (laws 36, 42). If the line holds the act that fired the reaction, that act was taken, it
  sat where the stamp says, and its chain was one shorter. If the line does
  not hold it, the stamp has to say that it sat in another lane, and is then
  believed, as a door's stamp is (law 3) **(L26)**; Backed then refuses it
  (law 45).

**Then three functions.** Each has a closed list of inputs.

**Live** (the act; started; ended)

- Each id it starts is new.
- Each id it ends by name is started and not ended.
- Each id it stands on is started and not ended, and so is every id it hangs
  on, up its chain. A slot item it stands on is live while it is the latest of
  its slot. An id that is a row is refused as missing (law 59). Since edition
  3 each id it stands on is hers: she holds it (or, since edition 4,
  everyone does), an owner state or a voice apart. In a draft (a
  lane whose first owner state the agent that made it holds) the agent also
  stands on the ids of its lends in the base to make lanes (law 55), as the
  base's record holds them at the judging point (`draftPairs`).
- Since edition 3 (law 59): each id a start names as its source, and each
  slot item it replaces (a row apart, which law 39 asks of the part), is one
  she may see; and each voice of another that it names is one it counts. Else
  the act is refused as one that names an id that is not there.
- Each id it ends that she may not see is refused as one that does not exist
  (laws 35, 36, 40).
- Since edition 4 "she may see" in the two checks above is read only from
  the ids the act names (law 59, `namesSee`): an owner's item, if it stands on
  her ownership; her own item, or everyone's; a permission, as its giver or a
  lender above, only by an id it stands on that still stands; a row or a
  hold, by a right it stands on that sees the part; a person's record, that
  person's. An act that the owners' voices pass (§8) is asked neither check:
  it names what they agreed to (laws 52, 53).
- If it names an item of a slot, the item is of that slot. An owner state it
  names is still the latest. A row it names with `:replaces` only has to be a
  row of its own cell (law 39): whether the write is stale is asked in Allowed.

**Backed** (the act; started; sent; ended; the judging point; the base's
sign-in ways, keys, record of whose agent is whose and longest chain of lends
at it; the ids of a draft; the table)

- **The act sits where the table says**: each kind it starts sits at its
  place, and each thing it ends sits there too (§11). A kind of a person's
  record sits in its holder's; "agent n is hers", whose holder is the agent,
  sits in the sender's. A lend sits where what it is lent from sits; a lend of
  a hand or of a right to make lanes sits only there, and a narrowing sits
  where the permission it narrows sits (laws 56, 57). The place is not the
  sender's to choose.
- **The sender is who the act says**: her sign-in way is live in the policy at
  the judging point (laws 3, 30, 32). The acts the core sends for a stored
  reaction carry no sign-in. Since edition 3 `:system` comes through a live
  way too, and sends only the kinds the table gives the door, standing on
  nothing and ending nothing (law 23). Since edition 4 the deploy's outcome
  stands in for a way while the deploy's lock is open: before the base has a
  first owner, only for her first key; then only from her (laws 23, 31).
  Everyone never sends (law 24).
- **Her key signs where the place asks**: on the fixed path, wherever
  signatures are on (law 32), which is in the base and in a lane that opted
  in. That is every voice, "I am here" and challenge, and the owner act and
  the close themselves. A making act is signed when the lane is born with
  signatures on; the law does not say, and this is the session's reading. An
  act on a person's keys (in her record, starting or ending a key) is signed
  by a key of the sender's whenever she holds a live one: her first key apart
  (law 32), an act that starts that one key and nothing else.
- **The cause** (laws 42, 44, 45) **(L26)**: only a stored reaction's act
  carries one, and each of them does; the chain is no longer than the maximum;
  the act sits in the place of its cause, or stands on a live release from
  that place. An act whose cause sat in another lane is refused, release or
  not: law 45 has a write into another lane go as an intent.
- **She holds each right she stands on**, or, a person, one everyone holds
  (law 24, edition 4). What a right gives is what all its
  narrowings leave of it, each met with the rest (edition 3), and a lend is
  capped by what is left of each permission above it (laws 25, 26). A right
  on one exact act gives no see of its part (law 35).
- **A voice is an act of its own**: it starts nothing else and ends nothing
  (law 53, edition 3).
- **What she stands on covers what she does:**
  - a write stands on a write right for its part that reaches the act: a
    right covers a part, or one exact act of it by the digest of what the act
    says (law 29); `:system` writes nothing (law 23), and since edition 4 a
    row's holder is its sender;
  - a started right is no wider than the id it comes from; giving to a person
    needs the right to give, and nobody gives to herself (law 24); since
    edition 4 only an owner gives to everyone, from her own ownership, and
    everyone holds nothing else but the narrowings of that give; it hangs if
    its source hangs; its chain of lends is no longer than the lower of the
    code's ceiling and the number in the base's policy (law 44). A lend to
    her own agent, as the base records it (law 60), comes with holding the
    right; to another's agent or to a stored reaction it needs the right to
    give; to `:system` nothing is given or lent (law 23), and since edition 4
    nothing is lent to everyone or from what it holds. A hand goes to a
    person only, and is lent as a piece only to her own agent, under the
    longest chain of lends (laws 22, 24, 44);
  - giving from an ownership takes one owner, or T where the table says so
    (law 52) **(step 0: law 52)**;
  - a release is sent by a person, from her see on the part it is from, to a
    stored reaction (law 45);
  - an end is sent by one of those the table lets end that id. A giver or a
    lender above stands on the id she ends it from (law 59). A voice is taken
    back by its holder where the owner state lets it (law 53);
  - a narrowing names a permission by the id it narrows, holds the right left
    of it, and is sent by one who may end that permission (laws 26, 28);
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
    **(P15)**. One who holds no live key may add a new first key on a live
    leave of the base's owners (W) not yet used by a later key of hers;
  - "agent n is hers" sits in her record and is started and ended by her only
    (law 60);
  - the making of a lane: the line is not made yet, and the act starts one
    "open", one ownership, and one owner state of that one seat (law 55);
    since edition 4, not made in the line the state says it is. The base's
    first owner act has the same shape at deploy (below).

**Allowed** (the act; its level; what the refusers are given of its place for
this sender; the lane's "open"; the policy at the judging point; the base's
record of the persons the act names, and of whose agent is whose; the code's
constants)

- No refuser that reaches the act's level objects (§6).
- The level is a fold of the act, started and the table, and of the judging
  point for one case: an owner act that rests on silence (§6).
- The lane's "open" is one of: open, closed, not made yet. The base has none.
- What the refusers are given of the place: the part's rows when she may see
  it; and, whether she sees or not, its rules, its limit, and the count of her
  root person there: the rows and permissions, releases among them, whose
  item keeps that root (law 43; one list since edition 3, `Kind.counted`).
  Since edition 4 an item counts while it stands, a row while it is a live
  row of its cell (laws 39, 51), and the act adds only its counted starts
  (law 19). This is the judge's input. Of it law 36 makes hers to
  learn the limit, the rules that look only at the act, and the point she was
  judged at. The count is not on law 36's list: that the judge holds it for
  her is this page's, and it says nothing of who may read it.
- Since edition 4, law 16's one exception: the base's first owner passes as
  signed in while the deploy's lock is open (law 23).

**The base's first acts** (edition 4; answer B, road (b); laws 16, 23, 31,
56). The machine begins empty: the base is an empty line that says it is the
base, with one point of its record and no way, no key, nobody signed in; each
lane is an empty line that says its number (`Whole.empty`). Nothing reached
begins from a written state: a written deploy (`Whole.begin`) is kept for the
older pairs and is not reached. **The deploy's lock** is open while the base's
line has never started a sign-in way (an ended way still counts as started);
the judge reads it from the state, never from the base's record. The base's
first owner is the holder of the first item the line started, if that item is
a key. On `Reached.lean`'s example (`firstActs`) both tables take, in order:

1. her first key, sent by person 1 on the deploy's outcome, unsigned: there is
   no first owner yet, and it is her first key;
2. her ownership and the base's first owner state, of her one seat, sent by
   her on the deploy's outcome and signed with that key (`firstSeat`);
3. her voice for the act that adds a sign-in way, sent the same way, signed;
4. that act, on the voice: it adds way 7, and the lock closes;
5. and 6. the door's vault entries for persons 1 and 4, sent as `:system`
   through way 7.

The base then holds way 7, her key, and persons 1 and 4 signed in, and
`:system` holds no item; the record keeps the six at points 0, 1, 1, 1, 2, 3.

## 6. Refusers and levels

| Refuser | Reaches |
|---|---|
| The code: ceilings on any act (law 49); an act starts or ends something **(L20)**; at most one item into a slot (§7); on every owner state an act starts, laws 16, 17 and 18, counted per person (law 18). Law 21's "changes nothing else" is in Backed (§5): only there is it known that an owner act rests on silence. The place (§11) is asked in Backed too; an act refused for its place is refused in the code's name | every level; fixed, not data |
| The base's policy on who may make a lane (law 55) | the making of a lane, and nothing else on a fixed path (law 19) |
| Close | 1–3 |
| Limits: the lower of the lane's limit and the base's cap (law 50), against the count of the root person in the part (law 43), since edition 4 of what stands (law 51). A setting above the cap is kept | 2–3, and only acts in a part (law 19) |
| Rules: the part's stored rules, the rule on a stale write among them (law 39), each run on what the sender may see (law 13); and the base's global rules, which are given the act alone (law 9) | 3 |

| Level | An act that |
|---|---|
| 0 | only ends ids (a permission, a release, a hold on bytes, a voice, a key, a hand, a right to make lanes, a vault entry), or leaves a mark on the fixed path that nothing guards: an "I am here", a challenge, and since edition 4 any voice and a narrowing (law 20: a closed lane takes them). An owner act that rests on silence is at level 0 too, and so are an owner act that only switches the timer on and its voices (law 20) |
| 1 | changes a control: a rule, a limit, a setting, the owner state, close, the making of a lane, a piece of the base's policy, a hand given, a key added, a leave for a new first key, "agent n is hers", a right to make lanes given, the end of a sign-in way; since edition 4 the door's pace or distances; since edition 3 the end of a thing whose ending does not only take away, and the end of an id that is not there |
| 2 | starts a right: given, lent, or a release |
| 3 | starts a row, with or without a hold on bytes |

- **What close does not refuse** (law 20) **(L23)**. A closed lane takes acts
  that only take away, the voices for an erase by T and the erase, and removal
  by silence. For the last to work, close does not refuse a challenge, an "I
  am here", a voice for a removal by silence, or the removal itself. That is
  why a challenge is at level 0, a voice is at level 0 (since edition 4 every
  voice: a closed lane takes any voice, and the act it is for is judged at
  its own level), and an owner act that rests on
  silence is at level 0. A closed lane also takes an owner act that only
  switches the timer on, and its voices, so a lane whose timer was off at
  close can still reach silence (law 20). Every other owner act is at level
  1: close refuses it, any other change of the timer included.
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
  refused act through **(P15)**. Law 56's new first key comes only on a leave
  of the owners, which is itself at level 1. Since edition 4 `Table.v3`
  counts what stands (law 51), so the third of the four does not hold of it:
  ending a permission can free room under a limit (this page's reading, not
  checked in Lean).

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

**Which acts take T** is law 52's list. Since edition 2 the code holds it,
whatever the table's row says: the owner act, the close, a change to the
base's policy (or its sender holds a hand of that piece), the handing of a
piece, and the revoking of another's key. The rest is a column of the table
(§11): by T, erasing another's bytes or another's entry in the email vault;
by one owner alone, the lane's settings and limits, stored rules, the end of
an ordinary permission, and giving a permission. A number of another size
for each power is open (section L).

**Every act that takes T passes in one way** (law 53). A voice is an act of
one owner. It has to be a separate act that lands first: an act carries one
signed-in person, and an act is judged once (law 2). It hangs on her
ownership. Since edition 4 it is at level 0, and the act it lets through is
judged at its own level (law 20: a closed lane takes any voice). Once that act
is taken the voice is used up: the act ends each voice it stands on that
agrees to it (law 53, `usedBy`), and so each right of one exact act that a
write of it used, with each right above it on that act (laws 26, 29). Where the owner state says
a voice can be lent, an agent standing on a lend of her ownership may send it
for her.

**A voice holds two things, apart** (law 53): what it agrees to, which is the
act's place, what it starts and what it ends (since edition 4 a start held by
the act's own sender is written with one placeholder holder, "whoever sends
that act", unless its kind names its holder, and `:based-on` is not in it);
and the owner state it is given
under. The voice says that state, and the gate asks only that it names an
owner state: a voice that is dead is kept, not refused (law 53). A T-act
counts it only under the state it names, where the lane says a voice dies
with its state. This is the session's way of keeping the state with the
voice; the other is that the gate writes the state itself.

**Law 53's three defaults** are values of the owner state, each with the
law's default (law 17), so a lane changes them by an owner act:

- a voice is dead once the owner state it was given under is replaced
  (`voiceDiesWithState`, on);
- its owner can take it back before the act lands (`voiceTakenBack`, on);
- it cannot be lent (`voiceLent`, off). Lent, it is sent by one who stands
  on a lend of her ownership.

The owner state also holds how voices are counted (`counting`, one value
today: weights against T).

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
- **Answering.** A challenge against her is open until a later taken act of
  hers on the fixed path of a kind the owner state's `stops` holds (laws 17,
  21). The default holds all seven: an "I am here", a voice, a challenge of
  another, an owner act, a close, the taking back of a voice of hers, and,
  since edition 3, any other taken act of hers on the fixed path (law 21's
  "any taken act of hers"; `other` goes only to an act of none of the six
  kinds). The clock reads them from `sent` (§3), which keeps the kinds of
  each taken act and whose; since edition 4 an act of hers is one she sent,
  and its items' holder is not read. In a state begun with items and no
  `sent`, an answer of hers that the state began with, after the challenge,
  counts too; an item a taken act started is read by that act's sender, in
  `sent`. A voice sent for her on a lend, and taken
  back by the agent, does not stop it: the sender is not her. An answer counts
  once it is taken: ending the voice later does not open the challenge again.
  Without this the level-0 lemma fails.
- **Against her ownership.** A challenge reaches only the ownership she holds
  now: only what came after the start of her present ownership counts
  (laws 21, 26). The challenge still names a person, not the ownership's id.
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

- **A receipt** carries the point the act was judged at. Since edition 4 the
  machine gives it to its sender, to the person an agent's act is counted to,
  and to the lane's owners (law 40); a run's or a stored reaction's act goes
  to no person but the owners. Law 40
  says "its sender": for an agent's act the machine gives it to the person
  behind the agent (the one the base records as its person, law 60), which is
  wider than the law's word and is the first session's choice. An agent the
  base keeps for nobody is, since edition 3, counted to itself.
- **What is hers to learn** (law 36): the part's limit, its rules that look
  only at the act, and the point she was judged at. The Lean has a read for
  the first two and, since edition 3, for the base's cap and global rules at
  its newest point (`Line.hersToLearnAt`); the third is on her receipt.
- **A permission** is seen by its holder, by its giver while the permission
  she gave it from stands, by a lender above it while she stands and, as an
  owner, by any one owner (law 28). The same four may end it. A hand of the
  base's policy is seen by its holder and the base's owners (law 22). An id
  she may not see is, to an act that ends it or names it, an id that does not
  exist (laws 35, 36, 40, 59). Who may see an item in those checks is a
  session's reading: since edition 4 it is read only from the ids the act
  names (`namesSee`, §5). What everyone holds is seen by every person.

## 11. The table of kinds

This is the only domain parameter. Each entry is who backs the act, its level,
and where the kind sits. The table below is `Table.v3`.

**Sits.** A kind sits on the fixed path, on a part, in the base's policy, or
in its holder's own record in the base. It holds for starts and for ends: an
end sits where the thing it ends sits. A lend sits where what it is lent from
sits, so a hand lent as a piece sits in the policy. A right covers its part,
or one exact act of that part, held as the digest of what the act says
(law 29). An act that sits elsewhere is refused
in the code's name. Where an act that takes T sits, other than the owner act
and the close, is open (section L): here an erase by T sits on the part of the
bytes.

| Kind | Sits | Started by · level | Lasts | Ended by · level |
|---|---|---|---|---|
| Row | its part | sender's write on the part; its holder is its sender (edition 4) · 3 | until replaced, in its cell | superseded by a replacing write (§7) |
| Right, given | the part it is on | sender's right, with the right to give; to another person; from an ownership, one owner **(step 0: law 52)**; to everyone, only an owner from her own ownership (edition 4) · 2 | once | holder; giver, standing on the id she gave from while it is live (laws 26, 28, 59); any one owner · 0 |
| Right, lent (agent, run, reaction, or a person) | where what it is lent from sits | sender's right; to her own agent (law 60), without the right to give; to a person, another's agent or a reaction, with it; never to `:system` or everyone, nor from what everyone holds (edition 4) · 2 | while its source | holder; a lender above, standing on that id (law 59); any one owner · 0 |
| Narrowing (law 26) | where the permission it narrows sits | one who may end the permission it names, which stands; everyone may hold one of its give · 0 (edition 4: a closed lane takes it, law 20) | for good: what is left of the permission is the meet of all its narrowings | - |
| Release | the part it is from | a person, from her see on that part, to a stored reaction (law 45) · 2 | while its source | holder; a lender above; any one owner · 0 |
| Hold on bytes | the part of its row | the upload, with its row; its holder is its writer: a person herself; since edition 4, for an agent the base keeps for a person, that person; else the root person of the lend its row is written under (law 47) · 3 | once | its writer; W for another's · 0 |
| Rule, limit, setting | the part it governs | any one owner · 1 | until replaced | setting or lifting is a new value · 1 |
| Ownership | fixed path | only inside an owner act, the making act or, since edition 4, the base's first owner act · 1 | once | only inside an owner act · 1 |
| Owner state | fixed path | W of the state it names, held by its sender; the first, its lane's making act, or in the base its first owner's act at deploy (edition 4) · 1 | until replaced | the next owner act; the reduced sets after silence |
| Lane ("open") | fixed path | the making act: a person, or her agent, as the base's policy allows; one owner at birth (law 55) **(step 0: law 55)** · 1 | once | close, by W · 1; never the base |
| Voice | fixed path | the owner herself, or one on a lend of her ownership where the owner state lets a voice be lent · 0 (edition 4; it was the level of the act it names) | while her ownership and, where the owner state says so (the default), while the owner state it was given under | herself, where the owner state lets a voice be taken back · 0 |
| Challenge | fixed path | any one owner against another · 0 | until answered (§9) | never |
| "I am here" | fixed path | the owner herself, with the timer on or off (law 21) · 0 | a mark | never |
| Global rule, cap, longest chain of lends, who may make a lane; since edition 4 the door's pace of making lanes and its distances, which no verdict reads (laws 55, 58) (base) | the policy | W, or whoever W handed that piece to (law 22) · 1 | until replaced | a new value |
| Sign-in way (base) | the policy | W, or whoever W handed it to · 1 | once | W, or whoever W handed it to · 1 |
| Hand of a piece of the policy (base) | the policy | W, to a person; lent as a piece only to her own agent · 1 | once | its holder; any one owner of the base **(L24)** · 0 |
| Key (base) | its person's record | the person herself: her first by signing in (since edition 4 the base's first owner's on the deploy's outcome), a further one signed by a key she has, or a new first key on a leave of the owners (law 56) **(P15)** · 1 | once | its person; W of the base · 0 |
| Leave for a new first key (base) | its person's record | W of the base · 1 | until a key of hers uses it | W of the base |
| "Agent n is hers" (base) | the sender's record (its holder is the agent) | the person herself (law 60); in `Table.v5` only the person the agent's id is made from · 1 | once | herself |
| Right to make lanes (base) | its person's record | any one owner of the base. Law 55 does not say who gives it. Lent to her own agent, it sits in her record and the policy lists it (law 55) · 1 | once | its holder; any one owner · 0 |
| Vault entry (base) | its person's record | the door | once | its person; W of the base for another's · 0 |

Every act on the fixed path is signed where signatures are on (§5), and so is
every act on a person's keys by a sender who holds one. That is a rule of the
place, so it is not in the rows.

A vault entry stands in the model for "she has signed in" (law 16). Law 48's
vault is a store of its own beside the lines; that it sits in her record here
is the session's choice. Since edition 4 the base's first owner holds her seat
before any vault entry: law 16's exception is read from the deploy's lock and
her being the first owner, not from her record (§5).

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

- law 52's list: the powers the law names are in the code (§8), the rest a
  column of the table;
- law 53's three defaults, and law 21's acts that stop a challenged owner's
  clock: values of the owner state (§8, §9);
- law 39's default meaning of "stale", and a part's own rule;
- law 44's two numbers: the longest chain of lends, in the policy under a
  ceiling in the code, and the longest chain of causes. `Table.v3` has 8 for
  the ceiling and for the chain of causes. Both numbers are a session's;
  nothing is claimed for them, and the statements about a chain of causes are
  said for every number;
- law 55's who may make a lane, in the policy;
- law 56's reading of "first" **(P15)**, and the owners' leave for a new
  first key.

## 13. What the machine assumes of the door

Law 58 assumes four things of a door. No gate can check what a door stamps, so
no verdict reads them. Since edition 4 the base's policy holds the distances
as data (`doorDistances`, law 58), beside the door's pace of making lanes
(law 55); no verdict reads either. Each statement about time or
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

**It fired again in edition 2.** Law 21 has a close and the taking back of a
voice stop a challenged owner's clock. Neither leaves an item of hers. The
clock now reads `sent`, a fold of the taken acts on the fixed path kept as
the other three are, and Backed reads it through the clock. It was not put in
`started` as a mark item.

**What still holds:**

- No fourth function was needed. Live, Backed and Allowed read only folds of
  the taken acts (started, ended, reached and, since edition 2, sent) and the
  base at the judging point.
- The record is read once, by the step, before the three functions. It decides
  four things: whether the act's id is its sender's own, whether the id is
  already held, whether a picked id holds the line's lane (edition 3), and
  whether a stamped cause is true to the line.
- A refused act changes the record and nothing else.

**The lists of §5 grew**, each by a fold of what the machine holds or by a
field of the base at the judging point:

- Backed needs the judging point itself (found by the first core), and of the
  base also the longest chain of lends (law 44).
- Allowed needs the act's level (found by the first core); the level of an
  owner act that rests on silence needs the judging point (law 20); the lane's
  "open" has a third value, not made yet (law 55).
- Edition 2: Backed needs sent (law 21) and the base's record of whose agent
  is whose (law 60), which the count of Allowed reads too (law 43). Live and
  Backed take the ids an agent stands on in the base in its draft (law 55).
  The judge asks who may see an id that an act ends (laws 35, 36, 40).

**Seams that are left**, none of them a break of this section's test. Each is
in the report of the change:

- Law 45's release for a write to another lane cannot be read by any gate that
  judges the act. Edition 2 refuses such an act outright: the write goes as an
  intent, which the machine does not model (§5).
- An act refused because its cause is not true to the record still uses its
  id, so the true act for that cause then gets the word for a used id.
- One cause gives one act of one reaction. A reaction that should send two
  acts for one cause needs an index in the value of the id.
- Law 55 lets the making act lend to the agent that asked. A lend sits on a
  part and the making act on the fixed path (law 57), and the lane has no
  ownership to lend from until the act is taken. The Lean's making act lends
  nothing. Instead, in a draft the agent stands on its lend in the base
  (edition 2); a draft is known by its first owner state's holder, and its
  taking over is not modelled. The ids of the base share the number space
  with the lane's, but in `Table.v5`, where an item's id is made from its act's.
- A give stands on its own (law 26), so a holder with the right to give can
  have another person give her a copy that her own giver cannot end. The
  machine refuses only the give to herself. Edition 2 keeps who gave and what
  from (`giver`, `givenFrom`, `lentFrom`); whether `src` and `hangs` retire
  for them is open.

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

**Core, computable** (`proofs/Machine/Core.lean`, about 3,200 lines).
Stamps; winning families with the weighted instance, the silence operation and
the blockers; act ids; items and the three components; an act with its cause;
the table as data; Live, Backed, Allowed; the line with its record, the answer
to an arrival, step and run; the base as a line; reads; a bytes map that no
judge type mentions. The weight is in Backed: who backs each kind of start and
end, voices and their content, removal by silence, the cause.

There are two table values. `Table.v3` is the laws of the third pass with
edition 2's six flags on for the fourth pass (`tInCode`, `pointsOnChange`,
`stopsBySetting`, `challengesOwnership`, `hiddenIsMissing`,
`closedTakesTimerOn`), and this page describes it. Since edition 3 a third,
`Table.v5`, is `Table.v3` with `madeIds` on: the gate makes each item's id
from its act's id and index, checks that an agent's id carries the person who
records it, and compares a resend with the made ids (laws 54, 60, fifth
pass). An act `Table.v5` takes is not always one `Table.v3` takes; the core
does not claim it. `Machine/Reached.lean` defines a reached state (since edition 4
the whole machine from empty, the base's first acts judged as any act, §5), of which the
statements are said from run 4 on, for `Table.v3` and `Table.v5`.
`Machine/Edition3Pairs.lean` holds the guards of edition 3; every one passes
at `af839ec6`, but for three kept as left out (C21, C22, row L1).
`Machine/Edition4Pairs.lean` holds those of edition 4 and of the readers'
breaks after its mend; at `28c5f962`, 79 pass (the freeze's commit message).
`Machine/Contract.lean` and `Machine/NextAct.lean` are frozen with the core.
`Table.page` is the laws before the third pass, unchanged:
every field added for the third pass is off in it. Where the third pass leaves
a thing to data or calls it a default, it is a field of the table or of the
policy.

`Machine/Statements.lean` states the items below; `Machine/Pairs.lean` holds a
test pair for each, 459 checks by evaluation; `Machine/Proofs/` holds the
proofs, which were written for the core before the third pass and have to be
found again. `Machine/Edition2Pairs.lean` holds the guards of edition 2, a
red guard and a twin for each row it mends; every one passes at `d7a609cc`.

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
STATE     σ = (S, E, r, F)     S : list of items   started, in order      grows   State.started
                               E : list of ids     ended                  grows   State.ended
                               r : Place → C       reached                rises   State.reached, reachedOf
                               F : list of (who, ends, |S| before, kinds and      State.sent
                                   whose), the taken acts on the fixed path  grows   Sent.acts
LINE      ℓ = (σ, ρ)           ρ : list of (act, verdict, point, root)    grows   Line, Judged
STAMPS    C = BasePt × Edition × Time          ⊔ = later of, by coordinate         Stamp, Stamp.later

IDS       id(a) = (sender, lane, value)  or  (sender, id of the cause)             ActId
          ok(a)   ⇔ sender(id a) = who(a) ∧ (a has cause c ⇔ id(a) = (who a, act c))   Act.idOk
          held(i) = the first (b, v) in ρ with id(b) = i and ok(b)                 Line.held
          sent(a) = a without its stamp, its sign-in outcome and its key           Act.sent
          item id = (id of the act that starts it, index)                          Id, itemId
          ids(a)  = a with item ids made (Table.v5) · a as sent (Table.v3)         Table.idsOf
          lane(ℓ) = lane of the first b in ρ taken under a picked id               Line.laneOf

ARRIVAL   answer(ℓ, a) =                                                           Line.answer
            refused(code)      if ¬ok(a)
            again(v)           if held(id a) = (b, v) and sent(ids b) = sent(ids a)
            used               if held(id a) = (b, v) and sent(ids b) ≠ sent(ids a)
            refused(code)      if id(a) is picked and its lane ≠ lane(ℓ)
            refused(code)      if who(a) is a stored reaction, a has cause c,      Line.causeOk
                               and c is not true to ρ
            judge(σ, a)        otherwise
          c true to ρ ⇔ held(act c) = (b, taken) ∧ place(c) = p_b ∧ depth(c) = depth(b) + 1
                        or  held(act c) = none ∧ place(c) = "another lane"

JUDGED AT j(a) = cₐ ⊔ r(pₐ)       in the base: base point of cₐ = position of a − 1 (ed. 4)   judgingPoint, baseStep
VERDICT   judge(σ, a) = taken ⇔ Live(a) ∧ Backed(a) ∧ Allowed(a)                   judge
STEP      judged and taken:    S ← S ⧺ starts of ids(a) (at pₐ, stamped j(a))               State.take, Line.step
                               E ← E ⧺ endsₐ ⧺ used(a) (ed. 4),   r(pₐ) ← j(a),   ρ ← ρ ⧺ (ids a, taken)
                               each x of startsₐ keeps root(a), and for a permission
                               its giver and what it is given or lent from
                               pₐ = fixed path:  F ← F ⧺ (who a, endsₐ, |S| before)
          judged and refused:  ρ ← ρ ⧺ (a, refused);  σ unchanged
          again, used:         ℓ unchanged

LIVE      live(i)   ⇔ i ∈ S ∧ i ∉ E ∧ (hangs(i) ⇒ live(from i))                    chainLive
          cur(s)    = the last item of S in slot s                                 isLatest
          stands(i) ⇔ if i is in a slot then i = cur(slot i) else live(i)          stands
          Live(a)   ⇔ the ids of startsₐ are new and differ                        liveWith, Live
                      ∧ ∀e ∈ endsₐ.  e ∈ S ∧ e ∉ E
                      ∧ ∀i ∈ standsₐ.  stands(i) ∧ i is not a row
                            ∧ (who(a) or everyone holds i, or i is an owner state or a voice),
                            or i is an id of the base a draft stands on            draftStanding
                      ∧ ∀e ∈ endsₐ.  the ids a names let who(a) see e, unless T(a)  namesSee
                      ∧ each source and each replaced slot item (a row apart)     namesHers
                            a start names is one who(a) may see
                      ∧ each voice of another a names is one it counts
                      ∧ ∀x ∈ startsₐ that names y.  y is of x's kind, place and slot,   namesOk
                            and (x is a row  or  y = cur(slot y))

BACKED    Backed(a) ⇔ placed ∧ who ∧ signs ∧ caused ∧ holds                        Backed
                      ∧ ∀x ∈ startsₐ. start(x)  ∧  ∀e ∈ endsₐ. end(e)
  placed  each kind in startsₐ sits at pₐ: the fixed path · a part · the policy     placed, Sits.admits
            · its holder's record ("agent n is hers": the sender's);
            a lend or release may sit where what it is lent from sits; a lend of a
            hand or a right to make lanes, and a narrowing, sit only where their
            source sits;  each e ∈ endsₐ sits at pₐ
  who     who(a) is a stored reaction  or  wayₐ ∈ ways(π(j));
          or (ed. 4) a is on the deploy's outcome, the lock open: first key      deployOpen, firstOwner
          before a first owner, then only from her;  who(a) ≠ everyone
          who(a) = system ⇒ a starts only the door's kinds, stands on and ends nothing
  voice   a starts a voice ⇒ it starts that alone and ends nothing
  signs   pₐ = fixed path ∧ signatures on  ⇒  (who a, keyₐ) ∈ keys(π(j))            mustSign, signed
            signatures on:  the base · a lane whose owner state says so
                            · a making act that says so
          keys    a on a person's keys  ⇒  signed, or a starts one key of hers in    onKeys, firstKey
                  her record, ends nothing, and she holds no live key
  caused  no cause  ⇒  who(a) is not a stored reaction                             caused
          cause c   ⇒  who(a) is a stored reaction ∧ 1 ≤ depth(c) ≤ max
                       ∧ ( pₐ = place(c)
                           or a stands on a release from place(c) )                released
                       ∧ place(c) ≠ "another lane"
  holds   every ownership, given right and lent right in standsₐ is who(a)'s

  start(x)  the row of kind(x) in the table says who starts it, and              startBacked, payloadOk
            (base only) the line is the base;  (lasts) x hangs · sits in a slot · neither;
            (names) must · may, with see · never
     write            from(x) ∈ mine, with write on pₐ, as the meet of all its     rightNow, Right.meet
                      narrowings leaves it, reaching a;                            Right.reaches
                      who(a) ≠ system
     give             holder(x) a person, not who(a);  from(x) ∈ mine, not lent,
                      with give;  rights(x) ⊆ rights(from x);
                      from an ownership: one owner, or T(a)                         Table.ownerGive
     lend             from(x) ∈ mine;  rights(x) ⊆ rights(from x);  x hangs;
                      to a person, another's agent or a reaction: with give;
                      to her own agent (agents(π(j))): without;  to system: never;
                      chain(from x) + 1 ≤ min(ceiling, maxLends(π(j)))              lendMax
                      a release:  who(a) a person, holder(x) a stored reaction,
                                  see ∈ rights(x)
     upload           holder(x) = the writer: who(a) if a person, else the root     writerOf
                      of the lend its row is written under;  from(x) is a row
                      with a digest, started by a
     one owner        a stands on a live ownership of who(a)                        ownsNow
     owner act        x is a seat of the owner state that a says, held by its person
     W                T(a);   or x is the first owner state, in a making act        makes
     W or handed      T(a);   or mine holds a hand of kind(x)
     herself          a stands on a live ownership of who(a)
                      a voice:  holder(x) = who(a), or who(a) stands on a lend
                                of holder(x)'s ownership where the state lets a
                                voice be lent;  x hangs on that ownership;
                                under(x) names an owner state
     door             who(a) = system
     making           the line is not made;  a starts one "open";                   unmade
                      a says one owner state, of one seat
     own key          holder(x) = who(a), a person;
                      a is signed by a key of hers  or  she never had a key
                      or  she holds none ∧ a live leave of W for her is unused       leaveFor
     own record       pₐ = who(a)'s record                                          ownRecord
     may end          who(a) may end the permission x names (a narrowing)           mayEnd

  end(e)    the row of kind(e) says who ends it                                    endBacked
     holder (a voice: where the state lets it be taken back)
     · giver, standing on the id she gave from, while it stands
     · a lender above, standing on that id · one owner
     · W: T(a) · owner act: e is not a seat of the state a says
     · handed: mine holds a hand of kind(e) · record owner: pₐ is her record
     in the code (law 52): another's key, the lane: W;  a piece of the policy:   codeEnders
     W or handed

  T(a)      s = cur(owner state),  V = the voices in standsₐ                        tBacked
            ∀v ∈ V.  agrees(v) = content(a) ∧ holder(v) owns in s
                     ∧ (s says a voice dies with its state ⇒ under(v) = s)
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
                           who(a)'s right to make lanes, and for an agent the
                           person agents(π) keeps it for;  she has signed in;
                           where the policy says so, she holds the right
     close   lvl ≥ 1       the lane is closed                                       openFor
     limit   lvl ≥ 2,      count(root a, pₐ) + |counted startsₐ| > min(limit(pₐ), cap(π(j)))   limitInForce, countFor
             pₐ a part     count: the rows and permissions that stand (a row: live in its cell, ed. 4) whose kept root is      Kind.counted
                           root(a);  root(agent) = agents(π) of it, else itself     actRoot
     rule    lvl = 3       a rule of pₐ objects to a row, run on what who(a)        Rule.objects, rulesOf
                           may see;  or a global rule does, on the act alone
     lvl(a)  = the highest level of what a starts and ends:                         Act.level, levelAt
               takes away, a mark nothing guards, a voice, a narrowing 0 · control 1 ·
               right 2 · row 3;  the end of a kind not in endsFreely, or of an   endLevel
               id not there: at least 1
               (ed. 4: a voice no longer takes the level of what it agrees to)      contentLevel unread
               an owner act that rests on silence, and a voice for one: 0           restsOnSilence, silentShape
               an owner act that only switches the timer on, and a voice for one: 0   timerOnShape
     stale   the default rule of a part: a row that names y is refused              staleUnder
             unless y = cur(its cell)

OWNERS    W ⊆ 𝒫(O)             weighted:  W = { V : w(V) ≥ T }                      Family, Family.weighted
          lawful:   T ≥ 1, w ≥ 1, w(O) ≥ T,  |O| ≥ 2 ⇒ ∀o. w(o) < T,                 lawfulState
                    one ownership for each person
          silence:  W↾R = { V : V ∩ R ∈ W } ∪ { V : R ⊆ V }                          Family.silence
                    weighted:  T′ = min(T, w(R))                                    Family.pageRule
          blockers: W* = { B : O∖B ∉ W }         weighted:  T* = w(O) − T + 1        Family.blockers, blockersT

CHALLENGE stops(s) ⊆ {here, voice, challenge, owner act, close, take back, other},
          all by default
          open(c, o) ⇔ c started after o's present ownership, and no taken act     openChallengesBy, answers
                       of o after c of a kind in stops(s): an entry of F whose     stoppedBySent,
                       kinds name o with such a kind, or an item she holds          fixedActsOf
                       after c in a state begun without F
          out(o)     ⇔ ∃c open against o.  time(c) + set ≤ time(j(a))               timedOut

BASE      π = one policy after each act of the base;  π(n) is the newest for n past its end   BaseRecord, policyOf
          a new point only for a taken act in the policy or a person's record,   baseStep
          or one that changed what the policy holds, wherever it sits
          policy = (ways, keys, agents, maxLends, signedIn, cap, global rules,      Policy
                    lanes by right, makers as (id, holder, root person), lends
                    of a right to make lanes to one's own agent among them;
                    since ed. 4 the door's pace and distances, read by no verdict)

READS     rows(x)    = the rows of the parts x may see now                          Line.seenBy
          receipts(x)= the entries of ρ x sent, or of an agent counted to x (ed. 4);  all of ρ for an owner
          learn(p)   = (limit(p), the rules of p that look only at the act,        Line.hersToLearnAt
                        and the base's cap and global rules at its newest point)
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

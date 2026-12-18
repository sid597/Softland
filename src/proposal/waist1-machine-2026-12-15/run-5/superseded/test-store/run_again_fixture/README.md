# The run-again fixture — kept acts, and the tables that they gave

[Parent: store proofs](../README.md).

This folder holds one fixture: the records of both depots of acts of a store, and
the tables that the store's gates made of them. A later build must make the same
tables from the same records, also on a store with another number of tasks.

The folder holds data and no code. One proof reads it,
[`softland.store.run-again-proof`](../run_again_proof.clj), as resources of the
classpath. Its namespace docstring holds the form of each file, how a run of
bytes is told from a string, and what each check does; each file's head says the
same in short.

| File | What it holds | Who writes it |
|---|---|---|
| [acts.edn](acts.edn) | The records of the two depots of acts as they stood on a store of four tasks: for each depot, for each partition in order, its records in the partition's order, each as it was appended, with its act-id and the time on it. | `make-fixture`, below. Nothing else. |
| [tables.edn](tables.edn) | The tables that those records gave, in a form that names no task: for each gate and each of its seven tables, the rows as a sorted vector of `[key row]`. | The same run of `make-fixture`: the two files are one making, and neither is changed alone. |

## What the proof does with it, and what a pass shows

Two checks of the proof read the fixture. Each launches the store's module on a
fresh in-process cluster, with 4 tasks and then with 8, appends the records of
`acts.edn` to the two depots by hand, each as it is and with its own time, each
partition's records in their order, and holds the store's tables against
`tables.edn`, row by row. A pass shows that this build's gates give, for the
kept acts, the rows that the store gave which the fixture was made of: on the
number of tasks of the making, and on another. It does not show that those rows
are right. They are what the store of the making gave.

When a file is absent, both checks fail with "the fixture is not made: run
make-fixture".

## How it was made, and how it is made

This fixture was made on 13 December 2026. It is the nineteenth making. It
replaced the eighteenth, of 8 December 2026, for one rule of a gate changed on
purpose, on a prompt that Sid pasted and a session built, the rule a
session's and his to turn: a thing for a lane of the other gate is a stray
and has no answer, so the four such things of the hand, which each gate had
refused under its act-id, have no answer, no row of the line and no stamp.
The eighteenth replaced the seventeenth, of the same day, for how a gate weighs a decimal,
changed on purpose on Sid's go of 8 December 2026: in an act that the
declaration took, a decimal weighs the larger of its one text and the bytes of
its unscaled value, so the two kept acts that hold the decimal `1.50M` weigh a
byte less. The seventeenth replaced the sixteenth, of the same day, for how a
gate weighs an act, changed on purpose on Sid's decision of 8 December 2026:
an act that the declaration took weighs its one text and the zeros that the
text of its decimals strips, so the two kept acts that hold the decimal
`1.50M` weigh five bytes less. The sixteenth replaced the fifteenth, of 7 December 2026, for one rule of a gate
changed on purpose, on Sid's decision of 8 December 2026: only the system
writes a lane's limits, so the two limits that Fern wrote in her own lane in
the fifteenth are refused. The fifteenth
replaced the fourteenth, of the same day, for the store's ceiling and two
rules of a gate changed on purpose, on the calls that Sid said yes to in the
review of that day: the ceiling names 1,024 facts, so the fourteenth's limit
and act of 513 facts are no longer over it; and a making act is held to the
limits that it names, so the fourteenth's making act of Fern's lane, which
names 2 facts and holds three, is refused. The fourteenth replaced the
thirteenth, of 2 December 2026, for the bounds of an act
changed on purpose, on Sid's words that today's numbers are the default and
that a lane takes more: a lane's limits are a setting on the lane, under a
ceiling that the store holds, and no kept act of the thirteenth named them.
The thirteenth replaced the twelfth, of 28 November 2026, for the form of an
act and the rules of a permission changed on purpose, on Sid's decisions of
2 December 2026: an act has six parts, so a thing that carries `:session` or
`:because-of` is refused, and every kept act of the twelfth but two carried
a `:session`. The twelfth replaced the eleventh, of the same day, so that the
kept acts hold what the form of an act of 28 November 2026 changed: facts
under a key that is a UUID, and things that carry a part that left the
act. The eleventh replaced the
tenth for the form of an act, changed on purpose on Sid's
decisions of 28 November 2026 (`src-store/README.md`, "Decisions of 28 November
2026 — the form of an act"). The tenth was made on 28 November 2026 (27
November 2026 UTC), and replaced the ninth for the permission rules changed on purpose,
on Sid's decisions of 26 and 27 November 2026
(`src/proposal/permissions-2026-11-27/PERMISSIONS.md`, section 6;
`src/proposal/permissions-2026-11-27/BUILD.md`). The ninth was made on 25
November 2026, and replaced
the eighth for the name of the store's unit, which became `lane` on purpose, at
Sid's word of 25 November 2026: an act's digest and its weight hold the key's
name, so every answer changed. Fed the eighth making's records, the renamed store
gave the eighth's tables but for the digests, the weights, and what follows from a
yes that names an old digest. The first
three were made on 14 October 2026, the fourth and the fifth on 21 November,
and the sixth, the seventh and the eighth on 22 November. The
first two were made by the build "run again", in which both depots came to
place an act by its lane and the base's gate came to decide each act on the
lane's task in the depot's order: the first after the build's part B, the
second at the build's end, for two rules changed after the build's review
(`src/proposal/backend-on-rama-2026-10-02/run-again/RECEIPT.md`). The third
replaced the second for the rules that Sid's decisions of 14 October 2026
changed on purpose: order and time are kept apart, and order never uses the
time.

- the stamp of a decision, an accept or a refusal, is its lane's count of
  decisions: the lane's last stamp plus one, or 0. It holds no time, and an
  act's stamp is not raised above the stamps that the act carries;
- the time on a thing is a label beside the stamp: the answer holds it when
  the thing held a usable one, a refused thing too, and each row of a fact and
  of the facts by value holds the time of the act that wrote it;
- no rule reads the time or a stamp that an act carries: the rule that refused
  an act carrying a stamp more than 10 seconds ahead of its time is gone, with
  its word `:carried-stamp-too-far-ahead`;
- the time on an act and a carried stamp have no upper bound: each is any
  whole number not below zero.

The hand changed with the rules. Its things whose time is chosen are now an
act with no time, an act with a time an hour behind, an act that carries the
greatest long as a stamp, an act with a time in the year 3084, and two honest
acts behind it, the second based on the fact of the first.

No run held the store with these rules against the second making. What
follows is derived from the rules and the second making's `tables.edn`, not
run. Fed the second making's records, the store would give another value in
463 of its 475 rows: every answer (its stamp, or a `:time` that it did not
hold), every row of a fact and of the facts by value (`:time`, and the stamps
in it), and the last stamp of each lane but two. A key of the facts by value
holds the stamp of its key's marking, so none of those keys would be found.
Twelve rows would keep their value: the ten rows of strays, whose digests do
not hold a stamp, and the last stamps of the two lanes whose only decisions
are two refusals (`:base` in the streaming gate, `:alice` in the microbatch
gate), which a refusal already counted 0 and 1. The second making's act that
carried a stamp an hour ahead of its time was refused; it would be accepted,
and write a fact's row in each gate and a row of the facts by value in the
streaming gate.

The third making ran on 14 October 2026 at 14:48 IST. It wrote `acts.edn`,
104,788 bytes, 337 records (the streaming depot's four partitions 132, 0, 17
and 5; the microbatch depot's 7, 0, 176 and 0), and `tables.edn`, 90,418
bytes, 488 rows: in the streaming gate 142 answers, 61 facts, 25 facts by
value and 14 rows of the task's table; in the microbatch gate 169, 64, 6 and
7. The run of all seven proofs after it passed, the two checks of this
fixture among them. The receipt of the change says that the fixture was made
again, and why (`src/proposal/backend-on-rama-2026-10-02/order-and-time/RECEIPT.md`).

The fourth making ran on 21 November 2026, and replaced the third for three
rules of a permission that were changed on purpose, on Sid's decisions of 20
and 21 November 2026 (`src/proposal/runtime-2026-11-21/PROPOSAL.md`, entry 6):

- a permission ends: a permission fact with no value, by a holder above the
  permission or by its own, is taken, where it was refused
  `:ending-a-permission-not-decided`. What was given beneath it ends with it:
  an act is refused when a permission above its own no longer stands;
- a holder is given a permission again after an end, where a permission's
  place took one write;
- only the lane's first holder writes its setting, its list and its marks,
  where any holder who may act did.

The hand changed with the rules: in each gate it now sends a line of thirteen
things in which a permission ends and is given again, and the making holds the
word of each. The third making's records held no end, no second give and no
setting by a holder of a given permission, so the store with the new rules
gave the third making's tables from the third making's records: the proof
passed on the third making before this one replaced it. It was made again so
that the kept acts hold an end.

It wrote `acts.edn`, 113,640 bytes, 363 records (the streaming depot's four
partitions 145, 0, 17 and 5; the microbatch depot's 7, 0, 189 and 0), and
`tables.edn`, 98,347 bytes, 527 rows: in the streaming gate 155 answers, 66
facts, 28 facts by value and 14 rows of the task's table; in the microbatch
gate 182, 69, 6 and 7. The run of all seven proofs after it passed. The
receipt of the change says that the fixture was made again, and why
(`src/proposal/runtime-2026-11-21/BUILD-store-piece-1.md`).

The fifth making ran on 21 November 2026 at 23:13 IST, and replaced the
fourth for the rules of what a permission covers, which were added on purpose,
on Sid's decisions of 21 November 2026 that an act is the smallest thing a
permission covers and that a holder can hold more than one permission in a
lane (`src/proposal/runtime-2026-11-21/PROPOSAL.md`, entry 6;
`src/proposal/runtime-2026-11-21/store-piece-2/SPEC.md`):

- a permission says what it covers in a sixth slot of its id, one run or one
  act, and sits on what it covers under a key of its own,
  `:softland.store/run-permission` or `:softland.store/act-permission`, where
  the store refused both keys as unknown store keys;
- an act under a permission for a run is taken only in that run, and one
  under a permission for an act only when it is that act, by the uuid of its
  act-id and its digest;
- a permission for a run or for an act gives nothing, and a run ends no
  permission of its holder but its own.

The hand changed with the rules: in each gate it now sends a line of ten
things under permissions for one run and for one act, and the making holds the
word of each. The fourth making's records held no permission for a run or for
an act, so the store with the new rules gave the fourth making's tables from
the fourth making's records: the proof passed on the fourth making before this
one replaced it. It was made again so that the kept acts hold both.

It wrote `acts.edn`, 121,700 bytes, 383 records (the streaming depot's four
partitions 155, 0, 17 and 5; the microbatch depot's 7, 0, 199 and 0), and
`tables.edn`, 106,099 bytes, 559 rows: in the streaming gate 165 answers, 71
facts, 30 facts by value and 14 rows of the task's table; in the microbatch
gate 192, 74, 6 and 7. The run of all seven proofs after it passed. The
receipt of the change says that the fixture was made again, and why
(`src/proposal/runtime-2026-11-21/BUILD-store-piece-2.md`).

The sixth making ran on 22 November 2026 at 14:22 IST, and replaced the fifth
for the rules of a permission for one act, which were changed on purpose, for
the form of a yes for one act in the prompt that Sid pasted on 22 November
2026 as his go for the build, a session's form
(`src/proposal/runtime-2026-11-21/store-piece-2/SPEC.md`):

- a yes for one act sits on an id of its own, a uuid that its giver makes,
  and not on the uuid of its act's act-id; the act goes under any act-id of
  its maker's;
- the digest that a yes names is of the act as its maker made it, in its one
  form, without its act-id, its depot, its time and its permission, where it
  was of the thing as it arrived, with its act-id and its depot;
- the gate uses a yes up when it takes its act, writing its use at the yes's
  place, and an act under a used yes is refused; a yes's place takes one
  give.

The hand changed with the rules: in each gate it now sends a line of twelve
things under a permission for one run and under yeses for one act, the act
taken under a yes and sent again, and the making holds the word of each. The
fifth making's records hold the act of a permission for one act in the first
form, whose digest is of the thing with its act-id: under the new rules that
act is refused `:act-not-the-one-permitted`, in each gate. So the proof failed
on the fifth making before this one replaced it, at exactly those rows: of 559,
the answers of the two acts, now refusals, and their facts, and the one fact
by value, now unwritten, on each task of the base. It was made again for the
rules, and not to make the proof pass.

It wrote `acts.edn`, 123,504 bytes, 387 records (the streaming depot's four
partitions 157, 0, 17 and 5; the microbatch depot's 7, 0, 201 and 0), and
`tables.edn`, 106,629 bytes, 563 rows: in the streaming gate 167 answers, 71
facts, 30 facts by value and 14 rows of the task's table; in the microbatch
gate 194, 74, 6 and 7. The receipt of the change says that the fixture was
made again, and why
(`src/proposal/runtime-2026-11-21/BUILD-store-piece-2-repair.md`).

The seventh making ran on 22 November 2026 at 15:07 IST, and replaced the
sixth for two changes made on purpose, in piece 3 of the store's line
(`src/proposal/runtime-2026-11-21/store-piece-3/SPEC.md`):

- each gate keeps each lane's line: for each decision a line row under its
  stamp, the thing again under the same key when it weighs no more than its
  bound, and a row by the who that the thing names, in what the gate keeps
  for a task. Three tables more, of which the sixth making holds none;
- who may read a lane's acts whole is the eighth store key,
  `:softland.store/who-may-read-acts`, a setting that the lane's first
  holder writes, where the store refused the key as an unknown store key.

The hand changed with the second: in each gate it now sends a line of seven
things that write the setting and are refused for it, and the making holds the
word of each, and that each answer of each gate has its line row with the
same uuid, word, time and digest. On the sixth making the proof failed only
at the rows of the three new tables, which the sixth making does not hold:
every row of the four tables before them was the same, and the first module
and the run again agreed on every row, the line's too. It was made again for
the line and the key, and not to make the proof pass.

It wrote `acts.edn`, 127,741 bytes, 401 records (the streaming depot's four
partitions 164, 0, 17 and 5; the microbatch depot's 7, 0, 208 and 0), and
`tables.edn`, 343,535 bytes, 1,706 rows: in the streaming gate 174 answers, 73
facts, 30 facts by value, 174 line rows, 174 things and 188 rows of the task's
table; in the microbatch gate 201, 76, 6, 201, 201 and 208. The file is three
times the sixth's: it holds each thing again, as its line does. The receipt of
the change says that the fixture was made again, and why
(`src/proposal/runtime-2026-11-21/BUILD-store-piece-3.md`).

The eighth making ran on 22 November 2026 at 22:19 IST, and replaced the
seventh for one change made on purpose, in the second repair of piece 2
(`src/proposal/runtime-2026-11-21/BUILD-store-piece-2-second-repair.md`):

- the use of a yes for one act, the end at the yes's place that the accept of
  its act writes, names the act that used it and no fact of it: its row holds
  no `:by-index`, where it held the count of the act's facts, an index past
  its last fact, which named no fact that the act holds.

On the seventh making the proof failed only at those rows: of 1,706, the four
rows of a yes's use, two in the streaming gate and two in the base's facts on
each task, each differing in `:by-index` alone; the run again and the run
after failures agreed on every row. It was made again for the row's form, and
not to make the proof pass.

It wrote `acts.edn`, 127,741 bytes, 401 records (the streaming depot's four
partitions 164, 0, 17 and 5; the microbatch depot's 7, 0, 208 and 0), and
`tables.edn`, 343,483 bytes, 1,706 rows, the seventh's counts in every table:
in the streaming gate 174 answers, 73 facts, 30 facts by value, 174 line rows,
174 things and 188 rows of the task's table; in the microbatch gate 201, 76,
6, 201, 201 and 208. The run of the proof on it passed, 48 checks.

The tenth making ran on 28 November 2026 at 02:40 IST (27 November 2026 UTC),
and replaced the ninth for the rules of permissions and party ids changed on
purpose, on Sid's decisions of 26 and 27 November 2026
(`src/proposal/permissions-2026-11-27/PERMISSIONS.md`, section 6;
`src/proposal/permissions-2026-11-27/BUILD.md` and `CONTRACT.md`):

- a party's id in the store says what kind of party it is (`:person.<id>`,
  `:agent.<id>`, `:run.<id>`, or `:system`), while `:anyone` and
  `:anyone-signed-in` hold permissions and never act;
- a permission sits at a uuid of its own under the single store key
  `:softland.store/permission` (replacing `:softland.store/run-permission`,
  `:softland.store/act-permission` and `:softland.store/who-may-see`), its
  value is a map holding `:holder`, `:allows`, `:covers`, `:given-by` and
  optional `:session`, `:under` and `:lent-from`, and an act names the uuid of
  the permission it acts under (or omits `:permission` on a making act or an
  act that only ends its author's own permissions);
- a permission's id takes one permission for good, so re-giving after an end
  uses a new uuid, an owner is a permission with `:owner true` tracked in the
  task table's `:owners` set, and each gate keeps a seventh table,
  `permissions-by-holder` (copied across tasks in the microbatch gate).

Checks 1 (`StoreAgain`) and 4 (after planned failures) passed with 0 differing
rows across all seven tables of both gates before `make-fixture` ran. It wrote
`acts.edn`, 138,237 bytes, 401 records (the streaming depot's four partitions
164, 0, 17 and 5; the microbatch depot's 7, 0, 208 and 0), and `tables.edn`,
365,263 bytes, 1,739 rows: in the streaming gate 174 answers, 75 facts, 30
facts by value, 13 permissions by holder, 174 line rows, 174 things and 196
rows of the task's table; in the microbatch gate 201, 78, 6, 7, 201, 201 and
209. The run of the proof on it passed, 48 checks.

The eleventh making ran on 28 November 2026 at 16:52 IST, and replaced the
tenth for the form of an act, changed on purpose on Sid's decisions of 28
November 2026 (`src-store/README.md`, "Decisions of 28 November 2026 — the
form of an act", entries 1 to 3), by the change that brought the store to
that form:

- an act-id is `[lane uuid]` and names no depot, and a thing as it arrives
  is the maker's act with `:act-id` and `:door-time` added, with no
  `:depot`. A lane's depot is the lane's own fact. The stray word
  `:act-id-of-the-other-gate` is gone: an act-id with a depot word in it is
  `:act-id-malformed`;
- `:subjects` and `:claimed-when` are no parts of an act;
- a fact's key may be a UUID as well as a keyword. The hand sent no such
  key then, so the eleventh making held none.

The hand changed with the rules: in each gate the two strays under an act-id
of the other gate are now two strays under an act-id with a depot word in it,
the malformed act-id of two slots is now one with a depot word in the place of
its uuid, and the act with each optional part carries neither part that left.
Not run, and derived from the form: the tenth making's records each hold an
act-id of three slots, so the store of this change keeps each as a stray, and
none gives the tenth's rows.

It was made twice that day. The first making (commit `4ad925e5`) sent the
base's stray of the old form under the act-id `[:base uuid]`, which is well
formed, so the base took it as an act sent twice, with an answer of its own
and the stamp of every later act of the base one higher. The proof was mended
to send it under `[:base :microbatch uuid]`, and the fixture made again with
the command below. Before that mend, a second making on the first's tree was
held against the first with the uuids, the times and the digests taken out:
the records were the same, record for record, and so were the rows but for
their places in tables sorted by uuid text. So two makings differ in what the
paragraph below says they differ in, and in nothing else.

It wrote `acts.edn`, 124,708 bytes, 399 records (the streaming depot's four
partitions 163, 0, 17 and 5; the microbatch depot's 5, 0, 209 and 0), and
`tables.edn`, 352,648 bytes, 1,737 rows: in the streaming gate 174 answers,
75 facts, 30 facts by value, 13 permissions by holder, 174 line rows, 174
things and 195 rows of the task's table; in the microbatch gate 201, 78, 6, 7,
201, 201 and 208. Against the tenth: two records fewer, in each gate the one
case of the stray word that went, and in each gate one row fewer of the task's
table, that word's under the strays. The run of the proof on it passed, 48
checks.

The twelfth making ran on 28 November 2026 at 17:56 IST, with the same rules
as the eleventh, and replaced it so that the kept acts hold the change: the
eleventh held no fact under a key that is a UUID and no thing that carries a
part that left the act, so that its tables stood said nothing of a second run
of either. The hand changed: at its end, in each gate, a mark of a key that is
a UUID and under it a first write, its replace, the retract of that and a fact
that stays, each accepted; and by the hand three things that carry `:depot`,
`:subjects` and `:claimed-when`, each refused `:unknown-part`. The making
holds the word of each, that the fact that stays holds its value and the
retracted place none, and that the facts by value hold one row under the key.

It wrote `acts.edn`, 129,947 bytes, 415 records (the streaming depot's four
partitions 171, 0, 17 and 5; the microbatch depot's 5, 0, 217 and 0), and
`tables.edn`, 367,526 bytes, 1,807 rows: in the streaming gate 182 answers,
77 facts, 31 facts by value, 13 permissions by holder, 182 line rows, 182
things and 203 rows of the task's table; in the microbatch gate 209, 80, 7, 7,
209, 209 and 216. Against the eleventh: eight records more in each gate, and
in each gate eight answers, line rows and things more, two facts more (the
place that was retracted and the one that stays), one row of the facts by
value more and eight rows more of the task's table. The run of the proof on it
passed, 49 checks: one more than on the eleventh, check 1's hold of the
words of these things in both modules.

The thirteenth making ran on 2 December 2026 at 17:11 IST, and replaced the
twelfth for the form of an act and the rules of a permission changed on
purpose, on Sid's decisions of 2 December 2026: an act has six parts;
`:session` and `:because-of` leave; a run is the who; the system's making
act for a person may hold one lend and the lane's two settings
(`src-store/softland/store/README.md`, its opening section;
`softland.store.gate.first-act/making-act?`):

- an act is `:version :who :lane :permission :based-on :facts`, and a thing
  that carries `:session` or `:because-of` is refused `:unknown-part`. The
  word `:no-session` is gone;
- a permission says no sitting: a value that carries `:session` is no
  permission, and its give is refused `:permission-fact-not-a-permission`.
  The word `:permission-for-another-sitting` is gone. A give for one run is
  a give whose holder is the run, `:run.<id>`, lent from its giver's own,
  and the run is the who of its acts;
- the system's making act of a person's lane may hold one lend to an agent
  or a run, of seeing, writing or both, lent from the lane's first
  permission, and the lane's settings `:softland.store/builds-on` and
  `:softland.store/marked-keys`.

The hand changed with the rules. No act that it means to be taken carries
`:session` or `:because-of`, and the act with each optional part holds what
it is based on and no longer what it is because of. In each gate the line
under a permission for one run is now a line under a give to the run
`:run.run-i`, lent from the holder's own: the run's act under it is
taken; an act of another run, `:run.run-j`, under it is refused
`:who-not-the-permissions-holder`, where an act in another sitting was
refused `:permission-for-another-sitting`; the run's give of seeing to Ivy,
a person, under it is refused `:permission-gives-more-than-its-giver-may`,
where Ivy's give under her permission for a run was refused
`:permission-covers-more-than-the-acts-own`; and after the holder ends the
give the run's act is refused `:permission-ended`. The yeses for one act
are as before. The thing that each gate's declaration refuses was an act
with no session, refused `:no-session`; it is now a give whose value says a
sitting, refused `:permission-fact-not-a-permission`. Beside the three
things of the twelfth making that carry a part that left the act, each gate
gets two more, with `:session` and with `:because-of`, each refused
`:unknown-part`. And at the hand's end, in the streaming gate, the system
makes Dana's lane `:dana` with a lend of seeing and writing to the agent
`:agent.scribe`, `[:base]` as what it builds on and `#{:topic}` as its marked
keys, and the agent writes a fact under `:topic` under the lend: each is
accepted. The making holds the word of each of these things, and that the
facts by value hold one row under `:topic` since the stamp of the making act.

On the twelfth making the proof failed in checks 2 and 3 alone: the naming
rule, check 1 on the new hand and check 4 passed, 44 checks of 50. Of the
twelfth making's acts, all but the two with no session carry `:session`:
this build refuses each `:unknown-part`, or `:unknown-version` for the act
of another version, the making act of every lane among them, so no lane is
made and the two acts with no session are refused `:lane-not-made`. Of
1,807 rows, 986 differed, the same with 4 tasks and with 8. In the
streaming gate 177 of 182 answers and 177 line rows differed in their word
alone, and none of the 77 facts, 31 facts by value and 13 permissions by
holder was written, nor the 8 rows of the task's table that hold a lane's
owners; in the microbatch gate 204 of 209 answers and 204 line rows in
their word, none of the 80 facts, 7 facts by value and 7 permissions by
holder, and the one row of the base's owners. Five answers in each gate
kept their word, each a refusal for what the thing carries: one
`:unknown-version` and four `:unknown-part`. The things, the stamp of every
answer and line row, the rows by who, the last stamps and the strays were
the same. Each task's copy of the microbatch gate's three copied tables
differed at each of their 94 rows (376 rows with 4 tasks, 752 with 8), and
placement at 892 of 1,705 rows. It was made again for the rules, and not to
make the proof pass.

It wrote `acts.edn`, 122,481 bytes, 421 records (the streaming depot's four
partitions 175, 0, 17 and 5; the microbatch depot's 5, 0, 219 and 0), and
`tables.edn`, 365,715 bytes, 1,842 rows: in the streaming gate 186 answers,
83 facts, 32 facts by value, 15 permissions by holder, 186 line rows, 186
things and 209 rows of the task's table; in the microbatch gate 211, 80, 7,
7, 211, 211 and 218. Against the twelfth: four records more in the streaming
gate, the two things with `:session` and `:because-of` and the two acts of
Dana's lane, and two more in the microbatch gate, the two things; in the
streaming gate four answers, line rows and things more, six facts more (the
five of the making act and the agent's), one row of the facts by value
more, two permissions by holder more (Dana's and the agent's) and six rows
more of the task's table (Dana's lane's last stamp and its owners, and four
rows by who); in the microbatch gate two answers, line rows, things and
rows by who more. `acts.edn` is smaller for six records more: no kept act
carries `:session`, but the two that are refused `:unknown-part` for it, and
no give says it, but the two that are refused
`:permission-fact-not-a-permission` for it. The run of the proof on it
passed, 50 checks: one more than on the twelfth, check 1's hold of the words
of the two acts of Dana's lane in both modules.

The fourteenth making ran on 7 December 2026 at 12:53 UTC, on a cloud
machine of 4 cores, and replaced the thirteenth for the bounds of an act,
changed on purpose by the build of a lane's limits, on Sid's words that
today's numbers are the default and that a lane takes more, as a setting on
the lane that its owners write (quoted in the brief of that build,
7 December 2026; `default-limits`, `ceiling` and `floor` in
`softland.store.door.declaration`):

- a lane's limits are a setting on the lane's own entity,
  `:softland.store/limits`: a map that names some of six numbers, each within
  the store's floor and ceiling, written by an owner of the lane (by the
  system alone since the sixteenth making), and written
  again. A gate holds each act to the limits that the lane's line holds
  before it, and to `default-limits`, the numbers of every lane before, for
  each that they do not name: a lane with no such fact takes and refuses
  what it did, with the same word but for an act over the store's ceiling;
- an act over the store's ceiling is refused in every lane with the store's
  word for that bound, `:too-many-facts-for-the-store` and the others, before
  a gate reads a row of its lane. A limits fact over the ceiling is refused
  `:limit-over-the-ceiling`, one under the floor `:limit-below-the-floor`,
  and one that is no such map `:limits-fact-not-limits`;
- a value can be inside 256 collections, where it could be inside 32
  (`softland.store.act/max-depth`);
- the system's making act for a person may hold the lane's limits.

The hand changed with the rules: at its end, in each gate, a line in which a
lane's limits change (`limits-change-in-the-line!`). In the streaming gate
the system makes Fern's lane `:fern` with limits of 2 facts: three facts are
refused `:too-many-facts` and two taken; her limits of 3 facts and 33 marked
keys are taken, and then three facts and a mark of 33 keys; her limits
written again as `{}`, which names no number, are taken, three facts are
taken, and a mark of another 33 keys is refused `:too-many-marked-keys`; a
limit of 513 facts is refused `:limit-over-the-ceiling`, and an act of 513
facts `:too-many-facts-for-the-store`. In one batch of the base the system
writes the base's limits as 2 facts, three facts by Alice are refused
`:too-many-facts` and two taken, the system writes 3 facts, three by Alice
are taken, Alice's own limits are refused `:only-an-owner-writes-a-setting`
(`:only-the-system-writes-limits` since the sixteenth making),
the system writes `{}`, and three by Alice are taken. The making holds the
word of each.

No record of the thirteenth making names a lane's limits, and none is over
the store's ceiling. Fed its records, the store with the new rules gave its
tables, with 4 tasks and with 8: the proof passed on it, 51 checks of 51,
before this one replaced it, check 1's hold of the new line's words in both
modules among them. It was made again so that the kept acts hold a lane
whose limits change in the middle of its line, in each gate, and a making
act that names limits, and not to make the proof pass.

It wrote `acts.edn`, 147,733 bytes, 440 records (the streaming depot's four
partitions 175, 0, 17 and 16; the microbatch depot's 5, 0, 227 and 0), and
`tables.edn`, 405,757 bytes, 1,942 rows: in the streaming gate 197 answers,
95 facts, 32 facts by value, 16 permissions by holder, 197 line rows, 197
things and 222 rows of the task's table; in the microbatch gate 219, 89, 7,
7, 219, 219 and 226. Against the thirteenth: eleven records more in the
streaming gate, the things of Fern's line, and eight more in the microbatch
gate, those of the base's; in the streaming gate eleven answers, line rows
and things more, twelve facts more (the making act's three, the lane's depot,
Fern's permission and her limits; her eight facts; and her marked keys), one
permission by holder more (Fern's) and thirteen rows more of the task's table
(Fern's lane's last stamp and its owners, and eleven rows by who); in the
microbatch gate eight answers, line rows, things and rows by who more, and
nine facts more (the base's limits and Alice's eight). The facts by value
are as they were: no fact of the new lines is under a key that a lane
marks. Of the 25,252 bytes that `acts.edn` grew and the 40,042 that
`tables.edn` grew, 19,274 in each are the 513 facts of the act over the
store's ceiling, in its record and in the streaming gate's things. The run
of the proof on it passed, 51 checks of 51.

The fifteenth making ran on 7 December 2026 at 23:16 UTC, on a cloud
machine of 4 cores, and replaced the fourteenth for the store's ceiling and
two rules of a gate, changed on purpose by the build that followed the
review of that day, on the calls that Sid said yes to in it (listed in that
build's brief; `ceiling` and `with-texts` in
`softland.store.door.declaration`, `making-act?` and `limits-at-making` in
`softland.store.gate.first-act`, the stages of `softland.store.gate.walk`):

- the store's ceiling names 1,024 facts, 4,096 entries of based-on and
  values of 1 MiB, where it named 512, 1,024 and 64 KiB; its act of 18 MiB,
  its 1,024 lanes built on and its 512 marked keys are as they were;
- a number or a keyword inside a value is held to 65,536 characters in
  every lane, `:number-or-keyword-too-long`;
- any making act may name the lane's settings, a person's for her own lane
  too (its limits, since the sixteenth making, only when the system makes
  it), and is held to the limits that it names, each default where it names
  none;
- a sender's standing is decided before the lane's limits.

The hand changed with the rules. In Fern's line the system's making act
names 3 facts where it named 2, as many as it holds, so it is taken at the
bound of the limits that it names; four facts are refused where three were,
and then two are taken; her limits name 4 facts and 33 marked keys where
they named 3 and 33, and four facts are taken under them where three were;
and the limit and the act over the ceiling name 1,025 facts where they
named 513. Each thing of the line gets the word that it got in the
fourteenth.

Fed the fourteenth making's records, the store with the new rules gave its
tables but for 36 rows, with 4 tasks and with 8 alike, all of Fern's lane
in the streaming gate: her making act, which names 2 facts and holds three,
is refused `:too-many-facts`, and each of her ten things after it
`:lane-not-made`, so 11 answers and 11 line rows say another word, and her
twelve facts, her permission by holder and the lane's owners in the task's
table are not written. The limit and the act of 513 facts, under the new
ceiling, reached the gate and found no lane. Check 1 failed on Fern's line
alone, for the same reason; 46 checks of 51 passed. Every other row of the
1,942 held. It was made again so that the kept acts hold Fern's line under
the rules as they are, and not to make the proof pass.

No kept act holds a token over its bound, a person's making act that names
settings, or a thing whose sender has no standing in a lane with limits of
its own: the hand did not grow for them, and their checks are in
`softland.store.pure-proof`, `softland.wire.pure-proof` and
`softland.runtime.command-proof`.

It wrote `acts.edn`, 167,308 bytes, 440 records (the streaming depot's four
partitions 175, 0, 17 and 16; the microbatch depot's 5, 0, 227 and 0), and
`tables.edn`, 425,549 bytes, 1,943 rows: in the streaming gate 197 answers,
96 facts, 32 facts by value, 16 permissions by holder, 197 line rows, 197
things and 222 rows of the task's table; in the microbatch gate 219, 89, 7,
7, 219, 219 and 226. Against the fourteenth: as many records, and one fact
more in the streaming gate, the fourth of the four facts that Fern's limits
of 4 take. Of the 19,575 bytes that `acts.edn` grew and the 19,792 that
`tables.edn` grew, 19,506 in each are the 512 facts more of the act over
the store's ceiling, in its record and in the streaming gate's things. The
run of the proof on it passed, 51 checks of 51.

The sixteenth making ran on 8 December 2026 at 07:37 UTC, on Sid's desktop
(x86_64, 24 cores, OpenJDK 21.0.13.1), and replaced the fifteenth for one rule
of a gate, changed on purpose on Sid's decision of 8 December 2026
(`src-store/README.md`, "Decisions of 8 December 2026 — only the system
writes a lane's limits"; `fact-fault` and `standing` in
`softland.store.gate.decision`, `making-act?` in
`softland.store.gate.first-act`):

- only the system writes a lane's limits. In a made lane a limits fact in an
  act whose `:who` is not `:system` is refused
  `:only-the-system-writes-limits`, the lane's owner's and an act's under a
  yes for exactly that act among them, where an owner's was taken. The other
  settings that take a second write keep `:only-an-owner-writes-a-setting`;
- the system's act whose one fact writes the lane's limits has standing in a
  made lane with no permission, as the system holds none in a lane that a
  person made or that it made for her. Beside any other fact it is
  `:no-permission`;
- a making act carries limits only when the system makes it: a person's
  making act that carries them is refused `:only-the-system-writes-limits`,
  and the lane is not made.

The hand changed with the rule. In Fern's line the two limits that she wrote,
4 facts and 33 marked keys and then none, are the system's acts, naming no
permission. After the four facts under the first, Fern's own limits of 2
facts, within the floor and the ceiling, are refused
`:only-the-system-writes-limits`, and the mark of 33 keys after them is
taken, which the limits of 2 facts, had they stood, would have refused. Her
limit one over the ceiling stays hers, and is refused `:limit-over-the-ceiling`
by the declaration as before. In the base Alice's own limits are refused
`:only-the-system-writes-limits`, where they were refused
`:only-an-owner-writes-a-setting`; the system writes the base's limits under
its permission there, as before. Each other thing of the line gets the word
that it got in the fifteenth.

Fed the fifteenth making's records, the store with the new rule gave its
tables but for 16 rows of 1,943, with 4 tasks and with 8 alike (run on the
same machine, before the hand changed). In the streaming gate, all of Fern's
lane: her two limits acts are refused `:only-the-system-writes-limits`, so
the lane stays at the 3 facts that the making act names, her four facts
under the first are refused `:too-many-facts`, and her mark of 33 keys
`:too-many-marked-keys`, at the default of 32. So 4 answers and 4 line rows
say another word; 5 rows of the facts are not written, her four facts and
her marked keys; and the row of her limits holds the making act's
`{:facts 3}`, written by the system at stamp 0, where it held her `{}` of
stamp 6. In the microbatch gate, 1 answer and 1 line row: Alice's own limits,
`:only-the-system-writes-limits`. The things, the facts by value, the
permissions by holder and the task's table were the same. Check 1 failed on
its hold of the words of the line of limits, for the same reason, while the
first module and the run again agreed on every row; 46 checks of 51 passed.
It was made again for the rule, and not to make the proof pass.

No kept act holds a person's making act that carries limits, an act under a
yes for exactly a limits act, or the system's limits act beside another
fact: the hand did not grow for them, and their checks are in
`softland.store.pure-proof` and `softland.store.module-proof`.

It wrote `acts.edn`, 167,440 bytes, 441 records (the streaming depot's four
partitions 175, 0, 17 and 17; the microbatch depot's 5, 0, 227 and 0), and
`tables.edn`, 426,151 bytes, 1,947 rows: in the streaming gate 198 answers,
96 facts, 32 facts by value, 16 permissions by holder, 198 line rows, 198
things and 223 rows of the task's table; in the microbatch gate 219, 89, 7,
7, 219, 219 and 226. Against the fifteenth: one record more in the streaming
gate, Fern's own limits of 2 facts; in the streaming gate one answer, one
line row and one thing more, and one row more of the task's table, her row by
who; as many facts, the row of Fern's limits now the system's. `acts.edn`
grew 132 bytes and `tables.edn` 602. The run of the proof on it passed, 51
checks of 51.

The seventeenth making ran on 8 December 2026 at 08:46 UTC, on Sid's desktop
(x86_64, 24 cores, OpenJDK 21.0.13.1), and replaced the sixteenth for how a
gate weighs an act and one rule of a gate, changed on purpose on Sid's
decision of 8 December 2026 (`src-store/README.md`, "Decisions of 8 December
2026 — every act that a gate takes is kept whole"; `weighed` in
`softland.store.door.digest`, `not-kept-whole` in
`softland.store.gate.decision`):

- in an act that the declaration took, a decimal weighs its one text and the
  trailing zeros that its text strips, a byte each, where it weighed its text
  and its unscaled digits;
- a gate refuses `:too-heavy-to-keep` an act that every other check took and
  that it could not keep whole, over `max-kept-weight`, now 39 MiB.

The hand did not change: no kept act comes near the bound, and an act over it
would weigh more than the two files together. Fed the sixteenth making's
records, the store with the new rules gave its tables but for 2 rows of
1,947, with 4 tasks and with 8 alike (run on the same machine, before the
making): the line rows of the two kept acts that hold the decimal `1.50M`,
Alice's act at stamp 2 of her lane in the streaming gate and her act at
stamp 8 of the base, weigh 586 and 584 bytes where they weighed 591 and 589.
Every answer, every word and every other row was the same; 47 checks of 51
passed, and the four that failed held those two rows, with 4 tasks and with
8. It was made again for the rule, and not to make the proof pass.

It wrote `acts.edn`, 167,440 bytes, and `tables.edn`, 426,151 bytes, the same
441 records and 1,947 rows as the sixteenth, under new act-ids and times. The
run of the proof on it passed, 51 checks of 51.

The eighteenth making ran on 8 December 2026 at 18:17 UTC, on Sid's desktop
(x86_64, 24 cores, OpenJDK 21.0.13.1), and replaced the seventeenth for how a
gate weighs a decimal and the number of what it keeps whole, changed on
purpose on Sid's go of 8 December 2026 (`src-store/README.md`, "Decisions of
8 December 2026 — a decimal weighs what it holds, and which acts a gate
promises to keep"; `weighed` in `softland.store.door.digest`,
`max-kept-weight` in `softland.store.gate.decision`):

- in an act that the declaration took, a decimal weighs the larger of its one
  text and the bytes of its unscaled value, read from the length of its bits,
  where it weighed its one text and a byte for each trailing zero that the
  text strips. So `1.50M` weighs the four bytes of `1.5M`, where it weighed
  five;
- `max-kept-weight` is 32 MiB, where it was 39 MiB.

The hand did not change: no kept act comes near either number. Fed the
seventeenth making's records, the store with the new weighing gave its tables
but for 2 rows of 1,947, with 4 tasks and with 8 alike (run on the same
machine, before the making): the line rows of the two kept acts that hold the
decimal `1.50M`, Alice's act at stamp 2 of her lane in the streaming gate and
her act at stamp 8 of the base, weigh 585 and 583 bytes where they weighed 586
and 584. Every answer, every word and every other row was the same; 47 checks
of 51 passed, and the four that failed held those two rows, with 4 tasks and
with 8. It was made again for the rule, and not to make the proof pass.

It wrote `acts.edn`, 167,440 bytes, and `tables.edn`, 426,151 bytes, the same
441 records and 1,947 rows as the seventeenth, under new act-ids and times.
The run of the proof on it passed, 51 checks of 51.

The nineteenth making ran on 13 December 2026 at 14:53 UTC, on Sid's desktop
(x86_64, 24 cores, OpenJDK 21.0.13.1), and replaced the eighteenth for one rule
of a gate changed on purpose (`src-store/README.md`, "Mends of 13 December
2026", entry 4; `begin` in `softland.store.gate.walk`). The rule is a
session's, built from a prompt that Sid pasted, and his to turn:

- a thing for a lane of the other gate is a stray, `:lane-of-the-other-gate`:
  the gate keeps its digest under that word and nothing under the lane's
  keys, where it refused the thing `:lane-belongs-to-the-other-gate` under
  its act-id, with a row of the line, the thing kept, a row by who and a
  count of stamps of its own for that lane.

The other three mends of that day change no row of the kept acts: the order of
two checks, a holder's run, and a number as it arrived.

Fed the eighteenth making's records, the store with the new rule gave its
tables but for 20 rows of 1,947, with 4 tasks and with 8 alike (run on the same
machine, before the making): of the four things that the hand sends for a lane
of the other gate, two for the base on the streaming depot and two for Alice's
lane on the microbatch depot, each gate held no answer, no row of the line, no
thing and no row by who, 16 rows; no last stamp for that lane, 2 rows; and it
held the two digests under `:lane-of-the-other-gate`, 2 rows more. Every other
answer, word and row was the same; 43 checks of 51 passed, and the eight that
failed held those rows, with 4 tasks and with 8. It was made again for the
rule, and not to make the proof pass.

The hand changed in two places, and sends the same things. It sends one stray
of each of the four words that are read from a thing alone, where it sent one
for each word of the store's list, which now has a fifth: the fifth is the
gate's own, of the four things above. And what the making is held to says of
those four that they have no answer and that each gate keeps two strays of
the fifth word. The naming rule leaves a thing for a lane of the other gate
out, as it leaves each stray out, reading the lane's id.

It wrote `acts.edn`, 167,440 bytes, and `tables.edn`, 423,216 bytes: the same
441 records as the eighteenth, under new act-ids and times, and 1,931 rows, 16
fewer. The run of the proof on it passed, 51 checks of 51.

From the repository root, behind the lock of this machine's cluster runs:

```sh
clojure -M:store-module -m softland.store.run-again-proof make-fixture
```

It launches the store with four tasks, plays the proof's hand with the fixture's
numbers, waits for rest, reads each depot partition's records and every table,
and writes the two files here. It writes nothing when the store does not hold
what the fixture is for, or when a file's text does not read back as its value.
A folder named behind `make-fixture` gets the files in place of this one; that
is how a second making is held against the first. A making gives other uuids and
other times, and so other digests and other labels of time, than the one before:
the two files of two makings are not the same text.

A run of the proof never writes here.

## When it may be made again

The rule is a session's text, which Sid pasted into his prompt of 13 October
2026 as his decision 6. The record shows that he did not type it:

> A change in what a gate accepts is a new version of the act. The old version's
> rules stay in the code. This starts with the first real record. Until then the
> fixture is made again only when a rule is changed on purpose, and the receipt
> says so. In this build it means the rule on the page and the fixture; the code
> still knows one version.

So the fixture is not made again to make a failing proof pass.

## When the proof fails on the fixture

The store changed what it gives for kept acts. The proof's lines that begin
`DIFFERENT` name the first rows, each with its gate, its table and its key. It
is one of two things:

- a fault: the build changed an answer, a row or a stamp and did not mean to.
  The build is repaired, and the fixture stays as it is;
- a rule that was changed on purpose. Then the receipt of the build that
  changed it says which rule, and that the fixture was made again for it.

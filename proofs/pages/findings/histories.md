# Findings — histories on the store as built

RUN 1, 10 December 2026. Each finding is a short history of acts on M0, the
Lean model of the store's gate at `src-store` commit `f12eebfb`
([m0.md](../m0.md)). "Shown" means the history was replayed through the gate's
own Clojure and through M0 and both gave the same verdict and the same rows at
every act. To see one again, from the repository's root:

```sh
proofs/compare/run replay proofs/compare/histories/<file>
```

Each asks one thing of Sid: is this wrong? The position is the session's.
None of these changes the store: a rule of the store is his alone, and a mend
is a later run's.

"From inside" is what a signed-in person or her agent can cause through the
runtime, with no deploy ([m0.md](../m0.md), section 4).

### X40 · against S11@1 S50@1 S57@1 S60@1 · answered (D2)

> After gate A, 11 December 2026: answered (D2). A3: wrong. S50 at v2.

**The first person leaves, and the base can never be changed from inside
again.** Shown: `h6-first-person-leaves-the-base.txt`.

1. At the first start the system owns the base, and the first person holds
   seeing, writing and giving in it.
2. She ends her own permission. One act, from inside. Accepted: the rule that
   keeps an owner counts the system.
3. She writes in the base: refused, `permission-ended`. A second person
   writes: refused, `permission-does-not-allow-writing`.

After step 2 no person or agent holds writing in the base, and only the
system could give it again, which nothing inside can make it do. If she had
given writing to others first, they keep it; if not, the base is closed for
good.

- Position: wrong. It breaks S50, and with it S11.

### X41 · against S12@1 S58@1 S60@1 · answered (D2)

> After gate A, 11 December 2026: answered (D2). A4: wrong as it happens today. S72.

**A person hands her own lane to the system and cannot get it back.** Shown:
`h1b-system-left-owner-of-her-lane.txt`. The search found it by itself, one
act after her first sign-in.

1. She signs in, and the system makes her lane with her as its owner.
2. She gives the system an owner's permission in her lane, and ends her own.
   Both accepted.
3. She writes in her own lane: refused.

Nobody inside can act as the system, so nobody inside owns her lane again,
and what she had lent to her agent falls.

- Position: wrong as it stands. She chose it, but there is no way back from
  inside, and the same two acts are open to anyone she makes an owner (X43).
  The rule that keeps an owner should not count a party that nobody inside
  can act as.

### X42 · against S32@1 S48@1 S59@1 · answered (D2)

> After gate A, 11 December 2026: answered (D2). A5: wrong. S74.

**Her agent, lent an owner's permission, ends her own.** Shown:
`h2-agent-ends-its-owner.txt`; and alone, refused:
`h2b-agent-ends-its-owner-alone.txt`.

1. She makes a second person an owner of her lane.
2. She lends her agent an owner's permission.
3. The agent, under what she lent it, ends her own permission. Accepted,
   because another owner stands.
4. The agent's permission falls with hers. She has nothing left in her own
   lane; the second person holds it alone.

With no other owner, step 3 is refused (`lane-would-have-no-owner`).

- Position: wrong. The agent did nothing she could not have done herself, so
  S48 as worded is not broken. What is broken is what S32 means: the agent
  held it on her behalf and used it against her. A sentence that would hold
  it: nothing that is lent can be used to end what it is lent from.

### X43 · against S44@1 S50@1 S60@1 · answered (D2)

> After gate A, 11 December 2026: answered (D2). A4: step 3 is wrong (S72, S73); step 2 is read with the number of S44.

**One owner takes the lane, then closes it for good.** Shown:
`h7-one-owner-takes-the-lane.txt`.

1. She makes a second person an owner of her lane.
2. The second person ends her permission. Accepted.
3. The second person gives the system an owner's permission and ends her own.
   Accepted. Nobody inside holds anything in the lane now.

Step 2 is the rule "one owner may end another, the first included", which the
store's documents give as flagged and kept on 28 November. Step 3 is X41, done
by someone else.

- Position: step 2 is S44 at work and is a product question: among the
  maintainers of the ground, may one remove all the others by herself? Step 3
  is wrong.

### X44 · against S13@2 · open

> After gate A, 11 December 2026: open. S13 must hold (D3), and this history breaks it: for the mend. Read again against the new wordings named above; it stands as written.

**Someone else makes her lane first.** Shown on the gate:
`h4-a-lane-made-by-another.txt`. Not shown: that the id which sign-in keeps
for her lane can be known to another.

1. Before her first sign-in, a second person sends the making act of the lane
   kept for her, with herself as owner. Accepted: any party can make any lane
   that is not made.
2. Her sign-in's making act is refused, `no-permission`.

Read from the same rule and not run: a person can make any number of lanes as
herself, past the runtime's guard on the word that makes lanes (only her own
agent may say it, ten a minute).

- Position: the first act of a lane is judged only by what it brings (X13),
  so whoever is first has it. Wrong for a lane that is kept for someone.

### X45 · against S1@1 S3@1 S22@1 · open

**A visitor sees the base, and an agent does not.** Shown: the sweep asked
who may see each lane in every state it reached (108,045 questions, the gate
and M0 the same).

The base is open to anyone at all. One who is not signed in sees it. An agent
does not, until its person lends it seeing there: what "everyone" holds is
held by every person, never by an agent, a run or the system.

- Position: it follows from S59 (an agent only borrows). Whether the ground
  that "everyone stands on" leaves agents out until each is lent to is his to
  say. S22 has agents carrying the road between layers.

### X46 · against S61@2 · open

> After gate A, 11 December 2026: open. Read again against the new wordings named above; it stands as written.

**An agent chooses its new lane's limits.** Read from the runtime's code, not
run (`seam.clj:788-791`, by M0's builder). The word that makes a lane takes
the limits its caller names, within the floor and the ceiling. No word
changes a made lane's limits. So limits are chosen once, by an agent, and
then by nobody inside.

- Position: a note for S61, not a break.

### X47 · against no statement · open

**The old server's seam.** Read, not run
(`src-server/softland/server/seam.clj:503-507`, by M0's builder). It adds
`:session` to every act it sends, and the gate refuses an act with that part
(`unknown-part`). If that server still sends, every act of it is refused.
Outside this work; told to Sid in the report.

## From holding M0 to each sentence

The run of all 65 sentences against M0 is in
[6-m0-against-the-forms.md](../6-m0-against-the-forms.md), one row each: 40
broken, 12 stand, 10 empty on M0, 3 not checked. Many of the 40 are broken
by the way a sentence was written or by how M0 was read into the questions
(that page, "Where the reading of the brief met the code"), and say nothing
about the product. The findings below are the ones that do. Rests on:
M0@f12eebfb.

### X48 · against S10@1 S11@1 S57@1 · answered (D2)

> After gate A, 11 December 2026: answered (D2). A1: all three must hold.

**The wall, as a run shows it.** In the base, from the first start, by
histories from inside:

| Change of the base | From inside? |
|---|---|
| a plain fact | yes, one act: the first person writes |
| giving seeing, writing, the right to give | yes, one act each |
| making an owner | no, within 3 acts (84,694 and 140,415 states) |
| what it builds on, its marked keys, who may read its acts | no, within 3 acts |
| the limits | no, within 3 acts |
| ending the first person's permission, by another | no, within 3 acts |

"No, within 3 acts" is how far the search went, not a proof; the reason in
each case is one line of the gate (a setting needs an owner, and the base's
only owner is the system; only the system writes limits, and no word of the
runtime sends them).

- Position: this is X1 made exact. S11 is three statements, and the store
  has the first.

### X49 · against S44@2 · open

> After gate A, 11 December 2026: open. S44 must hold (D3), and this breaks it: for the mend. Read again against the new wordings named above; it stands as written.

**Nobody inside can remove the first person from the base.** Shown by the
search: within 3 acts of the others (9,428 and 13,993 states) nothing ends
her permission. Only she, the system that gave it, or an owner can, and the
base's only owner is the system. A second person to whom she gave the right
to give cannot end her.

- Position: wrong, if S44 is a statement. It is the other side of X40: she
  can leave by herself, and nobody can make her.

### X50 · against S37@1 · open

> After gate A, 11 December 2026: open. Not covered. S37 must hold (D3); whether a removal is a case of it waits on him.

**What a removed owner gave stays.** Shown:
`f6-what-she-gave-after-another-ends-her.txt`. She makes a second person an
owner of her lane and gives a third party seeing and writing. The second
person ends her permission. The third party still writes in the lane, under a
permission that came from someone who now holds nothing there.

- Position: this is the back door of S37, on the store as built. His words
  are "re checked and presented or revoked": at a removal, what the removed
  one gave is put before those who remain, to keep or to end.

### X51 · against S34@2 · open

> After gate A, 11 December 2026: open. Read again against the new wordings named above; it stands as written.

**She can tell that a lane she may not see is made.** Shown:
`f5a-she-makes-a-lane-not-made.txt` and `f5b-she-makes-a-lane-another-made.txt`.
Her making act for a lane's id is accepted when nobody has made it, and
refused `no-permission` when another has, though she may see nothing of that
lane before or after.

- Position: small, since an id is a random UUID she would have to know. But
  S34 has to say what it guards: what a layer holds, or also that it is
  there. His.

### X52 · against S26@2 S67@1 · open

> After gate A, 11 December 2026: open. Not covered. S26 must hold (D3); the mend takes "she can say 'as beneath' again" as its reading. Read again against the new wordings named above; it stands as written.

**Once she has written at a thing, she cannot go back to the ground's.**
Shown on the gate's rows: a retract leaves "nothing here" at the place for
good, and no act removes a row. By the store's documents a read takes the
nearest layer that says anything, a retract too. So "use her own or the
system's" (S26) is a choice she can make once for each thing. This is X74,
confirmed.

- Position: wrong for S26. Either a saying "as beneath" is added, or S26 says
  the choice is made once.

### X53 · against S30@1 S57@2 · open

> After gate A, 11 December 2026: open. Read again against the new wordings named above; it stands as written.

**Every chain ends at the system's name, not at a person.** Proved in Lean
for the first start (`not_tiesBackToAPerson`), and shown at a sign-in: a
person's owner permission in her own lane is given by the system, and so is
the first person's in the base.

- Position: S30 and his "1. system" for the top of the base's chain (7 Oct)
  do not agree as worded. S30 should name the root: what the first start and
  a sign-in give comes from whoever deploys, and everything after ties back
  to a person (X76).

### X54 · against S14@1 S15@1 S33@1 S52@2 · open

> After gate A, 11 December 2026: open. Read again against the new wordings named above; it stands as written.

**The store has no act that is an ask or a reply, and shows a refused act to
nobody.** Ten of the road's sentences are empty on M0: they hold only
because there is nothing for them to be about. `CanAlwaysAsk` and
`RefusedIsRaised` fail outright (proved: `not_canAlwaysAsk_both`,
`not_refusedIsRaised`). A refused act is kept, which stands; nothing puts it
before the place it was for.

- Position: the road (S14 to S23, S51 to S56) is new building. Nothing in
  the store has to be undone for it.

### X55 · against S45@1 S63@1 · open

**A part of a lane cannot be given.** Shown: `f1-she-makes-her-own-lane.txt`
and the search. A give of writing covers every plain thing of the lane. The
one narrower grant, the yes for one exact act, is narrower than a thing: one
act, its one value, once. So the store holds neither S45 nor S63 as the
forms write them (X70): rights go by the whole lane for plain things, and by
the kind of thing for settings and limits.

- Position: S45 is the statement; the grain between a lane and one act is
  what is missing.

### X56 · against S64@1 · open

**A person can make her own lane herself, resting on the base.** Shown:
`f1-she-makes-her-own-lane.txt`, `f2-her-lane-made-resting-on-the-base.txt`.
The gate lets any person make a lane that is not made, and the making act can
say what the lane builds on. That a new person's lane rests on nothing (X4)
is what the runtime's sign-in sends, not a rule of the gate.

- Position: good news for S1. "A new layer rests on the ground" can be the
  default of the making act, with no rule of the store changed.

### X57 · against F3@1 · open

**What an agent can make the runtime do depends on a fact that the record
does not hold.** Shown by the renaming check: the word that makes a lane is
from inside when one agent says it and not when another does, because the
runtime asks Auth which person made the agent. The first person is likewise
named by the setup, not by the record.

- Position: known and listed as open in the store's documents ("Nothing at
  the store ties that agent to the person; the runtime does"). It is truth
  outside the log, and F3's "few names" grows by it.

### X58 · against no statement · open

**What stands on the store as built.** Each of these held on every step or
state the search reached, or is proved:

- Each change in a lane is by a sender who might make it, judged before
  (`OnlyWithStanding`; 19.9 and 26.4 million steps, to depth 2).
- A standing is gained only from a sender who held it (`GivenByAHolder`, to
  depth 2, with "may see a lane not made" read as "may make it").
- An act changes only its own lane, and acts of two lanes come out the same
  in either order (`ActsChangeOnlyTheirLayer` to depth 2, `SameInAnyOrder`
  to depth 1).
- A refused act changes nothing but its answer (`refusedChangesNothing`,
  proved).
- Only the system's acts change limits; only an owner's change a setting
  (`OnlyKindChanges`, `OnlyWith`, to depth 1 and 2).
- No act sent as oneself is under the system's name
  (`insideIsPeopleAgentsRuns_self`, proved). The runtime does send two kinds
  of act under that name at a caller's word: her own lane at her first
  sign-in, and the word that makes a lane.
- What the software decides by is fixed by the code (`decidedByIsFixed`,
  proved). That is S65, and it is why S11's third part fails.

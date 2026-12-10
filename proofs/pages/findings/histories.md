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

### X40 · against S11@1 S50@1 S57@1 S60@1 · open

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

### X41 · against S12@1 S58@1 S60@1 · open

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

### X42 · against S32@1 S48@1 S59@1 · open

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

### X43 · against S44@1 S50@1 S60@1 · open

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

### X44 · against S13@1 · open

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

### X46 · against S61@1 · open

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

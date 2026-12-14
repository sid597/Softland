# Softland — Pass 3 of the laws of Waist 1: questions for Sid

Written 14 December 2026 by the session that wrote [MACHINE.md](MACHINE.md).
Every line is a session's. Nothing here changes [LAWS.md](LAWS.md) (commit
`4f2c7972`); that page changes only on Sid's word. Nothing was run: each trace
was worked by hand, and each was found by at least two of five sessions unless
marked.

**Two parts, as in the second pass.** The **choices** are forks: each has a
trace, the options, what each costs, and this session's recommendation. The
**list** is lines with one evident fix and no choice to make.

**What to answer first.** A choice marked **[shape]** changes what an act or a
stored record carries, so it sits on the road to the first kept act. The
others change only how an act is judged and can follow.

## The choices

**P1. The writer who cannot see** (laws 7, 29, 36, 40)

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

- As written it is unsigned, even in a lane with signatures on. Whoever can
  sign in as her holds her seat, and a seat that can sign in but has lost its
  key is held for good and can never vote.
- A. Signed where signatures are on.
- B. Unsigned everywhere.
- Also: does it exist with the timer off? It is how one owner closes the
  window in which a revoked key still passes.
- Recommended: A, and yes.

**P4. Which acts answer a challenge** (law 21)

- The page names two: an "I am here", or her voice on an owner act.
- A. Those two only.
- B. Any voice of hers (on a close, an erase, a global rule).
- Recommended: B. Her own challenge of another owner never answers.

**P5. What "stale" means** [shape] (law 39)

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

- Erasing another's bytes takes T and must still work after close.
- A. The owner set is frozen at close; voices on erases are still taken. Cost:
  when the quorum is gone, another's bytes can never be erased. The writer can
  always erase her own.
- B. Removal by silence still works after close.
- Recommended: A.

**P7. The base's own kinds** [shape] (laws 9, 22, 24, 28, 30, 32, 33)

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

- It cannot be undone (a holder can retell), and one owner may do it.
- A. Keep call 6; law 52 names disclosure as its exception.
- B. Giving see takes T.
- Recommended: A.

**P10. Rules and the sender's view** (law 13, call 4)

- A. A rule reads through what its sender may see; a read outside it refuses.
  This gives call 4, act-only rules, and the parked rule over the sender's own
  acts. It is more permissive than call 4's letter for a rule that reads only
  on some acts.
- B. Keep the letter: a reading rule refuses every sender who cannot see.
- Recommended: A.

**P11. One act, one part** [shape] (law 5)

- Law 5 speaks of "the act's list of parts"; laws 7, 13 and 45 say "its part".
- Recommended: one act, one place.

**P12. Who may create a lane** [shape]

- The page has no line. The first owner state must meet law 18.
- Recommended: any person who has signed in, under a cap in the base's policy,
  kept as data.

**P13. What a global rule may judge** (laws 9, 13, 19)

- If one could refuse an end or a setting, base data would break the floor.
- Recommended: rows only, looking only at the act.

**P14. The door's contract** (laws 5, 8, 21, 49; section L)

- Trace: owners A, B, C with weight 1, T = 2, timer on. A challenges B and C,
  and her removal arrives with a time stamp ahead of the set time. It needs
  the lower of 2 and 1. A owns the lane alone.
- Proposed lines: a bound on how far ahead a door's time may run; flood
  control never drops an act that only takes away or an "I am here". "How far
  behind" stays parked in section L.
- Recommended: add both.

*(There is no P9: it became L9.)*

## The list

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

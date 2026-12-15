# Arbiter 1: the menders against neon, settled from the law

Page: `arbiter-1-page.md`. Laws read: 9, 16, 17, 21, 40, 42 to 46, 53 to 56,
59, 60, the fourth pass, and, to test the U mender's "needs a law", 24 to 29
and 37. The core is frozen at `d7a609cc` and was not touched.

| # | Section | Verdict | Lean changed |
|---|---|---|---|
| 1 | B, the lane inside a picked id | the breaker is right | new statement, new pair |
| 2 | B, a maker right | the breaker is right | `isHeldRight` (statement changed) |
| 3 | B, "or none where it needs one" | both are wrong | two docstrings |
| 4 | D, `onlyAPersonIsAnOwner` | the writer is right | none |
| 5 | D, `theOwnerStateIsWhatTheActSays` | the writer is right | none |
| 6 | D, `aSecondChallengeChangesNothing`, break 2 | the writer is right | none |
| 7 | F, `onlyAPersonSaysWhoseAgentIsHers` | both are wrong | new statement, new pairs, one docstring |
| 8 | F, `onlyAPersonAddsAKeyForHerself`, point (a) | the writer is right | none |
| 9 | U, `nonInterference`, break 3 | the writer is right on four points; on others' rights both are wrong | **none: not done, see below** |

## 1. B, the lane inside a picked id: the breaker is right

Law 54: "It is 16 bytes: one hash of the sender, the lane and the value she
picks." An id made for another lane is not that hash, and
`anIdComesFromItsSenderAndItsCause` leaves the lane free (`∃ ln n`). The
mender's ground, that a Line has no lane number, is true of the core and does
not stop the statement: the acts one line takes are in one lane, so their
picked ids carry one lane, and that can be said.

Check: new statement `anIdIsMadeForItsLane` in `Laws/B_Judging.lean` (any two
acts taken in one run carry the same lane in their picked ids). False on the
frozen core, by the new pair in `LawsPairs/B_Judging.lean`: two rows of A in
`lane3`, ids made for lanes 3 and 7, both taken. The cause is already line 21
of `next-edition.md`. Once a line knows its lane's number the statement is to
be said of that number.

## 2. B, a maker right: the breaker is right

Law 59: a verdict "refuses an act that names a right she does not hold". Law
55 calls the right to make lanes "a right given in the base" that persons
"hold", and of a draft says the agent "stands in it on its lend in the base":
its own lend, not its person's right. The core agrees with the law here:
`draftStanding` (Core.lean:1871) reads only the makers whose holder is the
agent. So nothing in law 55 exempts a maker right from law 59.

Check: `isHeldRight` now includes `.maker`, and the docstring of
`anActStandsOnlyOnRightsSheHolds` says so. **The statement is changed** (it
grew), so its proof of falsity must be redone; the three known breaks still
break it.

## 3. B, "or none where it needs one": both are wrong

Law 59: a verdict "refuses an act that names a right she does not hold, or
none where it needs one". The mender is wrong that
`aVerdictReadsHerStandingOnlyFromTheIdsItNames` carries it: that statement
says an unnamed right changes no verdict, and a judge that takes an act which
names nothing passes it. Neon is wrong that it is missing: which right an act
needs is said by the law of each kind of act, and the statements of those laws
ask for the named id (`aWriteNeedsTheRightToWrite` in E, with `it.id ∈
a.standsOn`; `aLendToAnAgentNotHersNeedsTheRightToGive` in F;
`onlyAnOwnerActChangesTheOwnerState` and `votedAsSaid` in D).

Check: no statement changed. The two docstrings in `Laws/B_Judging.lean` now
say where the clause is carried and that the reading statement does not carry
it.

## 4. D, `onlyAPersonIsAnOwner`: the writer is right

Law 16: "In the base, and in a lane that has opted in to signatures, she must
hold a key when she is seated." The fourth pass says "when she is seated" was
drawn from Q14, under which a person may come to hold no key and add a new
first one. So the key is asked at the act that seats her, not for as long as
she sits, and an opt-in that keeps a seat seats nobody. The statement checks
each ownership an act starts, which is that. If an opt-in is to ask a key of
every owner already seated, that is a new line of law 16, and Sid's.

## 5. D, `theOwnerStateIsWhatTheActSays`: the writer is right

Law 17: "The owner state holds the seats, T, the silence timer's setting, …
law 53's three voice defaults and what stops a challenged owner's clock, each
as a value." The statement says the stored state is every value as the act
said it, which is that sentence. That such an act is taken is said by
`anOwnerActIsJudgedByTheStateItLeaves`, for any `os'` that meets laws 17 and
18 (checked: it puts no condition on the voice defaults or on `stops`). That
the judge honours each value is laws 21 and 53's to say, in their own
statements; neon's breaks of those (22, 23, 32) are not on this page.

## 6. D, `aSecondChallengeChangesNothing`, break 2: the writer is right

Law 21: "The fixed path's clock only moves forward, by taken acts … a removal
counts the later of the two as now." A second challenge is a taken act ("Any
one owner may challenge another"; and as "a challenge … that she sends" it
stops its sender's own clock), so it moves the clock like any other. "Changes
nothing" is therefore said of the challenged owner's time, which is what the
statement holds the same for every `now`. Neon's removal is taken because the
line's clock reached 100, as the law says it should.

## 7. F, `onlyAPersonSaysWhoseAgentIsHers`: both are wrong

Neon is wrong on two of its three points. "A fact of the base" (law 60) is
said once, in `everyKindSitsWhereTheTableSays`; and "only that person sets" is
a claim about who, with no "may" in the law to state a taking from. The mender
is wrong that two persons keeping one agent is only a gap in the law. Laws 40
and 43 read "the person whose agent it is", law 55 "the person whose agent
made it", law 60 "whose agent an agent is": each reads one person, and with
two the count of law 43 and the one owner of law 55 have no answer.

Check: new statement `anAgentIsOnePersonsAgent` in `Laws/F_Identity.lean`:
from a sound state whose policy holds one person for an agent, every state a
run of the base reaches does too. False on the frozen core, by the pairs in
`LawsPairs/F_Identity.lean` (both claims taken, the policy holds `(9, 1)` and
`(9, 2)`). It is said of what the policy holds, so it pins no way of getting
there.

**Sid's, and pinned by neither side:** how a claim on an agent is made good
(the agent's side), and what a second person's claim gets. The laws do not
say. If he would rather an agent could be kept by several persons, laws 40, 43
and 55 change and this statement goes.

## 8. F, `onlyAPersonAddsAKeyForHerself`, point (a): the writer is right

Laws 56 and 57: "each person's keys are kinds of their own and not parts";
"in the base also the base's policy or one person's keys". That sentence has
its statement, `everyKindSitsWhereTheTableSays`, whose sixth conjunct asks
`inBase` of every key start. The statement in question says another sentence,
"Only a person adds a key for herself". One note for the runner, not a ruling:
the carrying statement is proved false on the frozen core for two other
causes, so nothing proved carries the base-only clause until the next edition.

## 9. U, `nonInterference`, break 3

**The writer is right** on four of the five points.

- Receipts: law 36 lets through "the point she was judged at", and since the
  mend the hypothesis holds law 40's receipts while the core's `seenBy` is
  concluded. A leak into an earlier verdict of hers is caught by the same
  statement at the shorter histories.
- Limits and act-only rules: law 36, "its limits, its rules that look only at
  the act", are hers to learn.
- Reactions and bytes: laws 45 and 46 have their own statements; the reader
  here is a person.

**On others' rights both are wrong.** The mender says hiding them "needs a law
on which rights above and beside hers may differ". There is one. Law 28: a
permission can be ended "by its holder, by its giver …, by a lender above it
and … by any one owner. The same four can see it." Law 25: what is lent "is
capped by what its lenders hold now", the one way a right she cannot see may
still judge her. Neon's line, "in blind parts", is not the law's either: the
four are, whatever the part. What the law asks: a permission of which she is
none of the four, and from which no right of hers is lent, changes nothing she
reads and no answer she gets.

**Not done.** I did not change the U statements. The 25 minutes were spent,
and the change needs `rightsSeenBy` and the lend chain's definitions, which I
did not read; it would change both U statements, their pairs and their two
proofs of falsity. This ruling is the brief for a U mender. Until then the
statement keeps every right the same in its hypothesis and so claims nothing
of them, as its docstring says.

## The judge

From `proofs/`: `lake build Machine.Laws.B_Judging Machine.LawsPairs.B_Judging
Machine.Laws.F_Identity Machine.LawsPairs.F_Identity`: clean (19 jobs), every
`#guard` holds. D and U were not edited, so their judge was not run. I did not
build the whole of `Machine`: the proofs that stand on the changed statement
are the prover's.

## For the runner

- **Changed statement:** `anActStandsOnlyOnRightsSheHolds` (through
  `isHeldRight`). Its proof of falsity is to be redone.
- **New statements, unproved, both false on the frozen core by their pairs:**
  `anIdIsMadeForItsLane` (B) and `anAgentIsOnePersonsAgent` (F). Each needs a
  prover and a row in `LawsCheck.lean` (118 becomes 120).
- **`next-edition.md`** (not mine to write): one new line, that the base's
  policy holds two persons for one agent (laws 40, 43, 55, 60), with the open
  question above beside it. The lane's line is already there (line 21).
- **A U mender** for the rights point of disagreement 9.
- **For Sid:** the open choice of disagreement 7. Two smaller notes are his
  only if he wants them: an opt-in asking keys of seated owners (4), and
  splitting the base-only clause out so it can be proved now (8).
